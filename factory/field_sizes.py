"""Tamaño de los campos y variables PL/SQL contra el tamaño real de las columnas que reciben.

Un `SELECT columna INTO variable` donde la variable es `VARCHAR2(n)` y la columna mide más compila sin error, pero falla
con ORA-06502 en cuanto llega un dato largo. Le pasó a `T_CONTEXTO.CNC_VLOR_BSE` en `PKG_LQDCN_SNSTROS` (`VARCHAR2(2)`
contra `VLRES_PRDCTO.VPR_VLOR_BSE` de 4) y a ninguno de los controles anteriores se le escapaba otra cosa.

Dos partes:
- Fase `tamanos`: lee de `ALL_TAB_COLUMNS` (solo `SELECT`, con variables de enlace) tipo y longitud de las columnas de las
  tablas de `db_dictionary.json` y los guarda en `db_tamanos.json`. El diccionario no guarda tamaños.
- `check_field_sizes`: lo usa `verify`. Empareja cada `SELECT ... INTO ...` del cuerpo, posición por posición, y compara el
  tamaño declarado del destino (campo de un `RECORD` o variable local) con el de la columna.

Es un análisis léxico: solo empareja elementos que son una columna (o `NVL`, `TRIM`, `UPPER`, `LOWER`, `MAX`, `MIN` de una
columna), y destinos declarados como `VARCHAR2(n)`/`CHAR(n)`/`NUMBER(p[,s])`. Los destinos `%TYPE` no se revisan porque
ya toman el tamaño de la columna. Revisa también `FETCH cursor INTO` cuando el cursor se declara en el mismo código con `CURSOR c [(...)] IS SELECT ...`; no revisa REF CURSOR, `BULK COLLECT` ni asignaciones `:=`.
"""
import json
import re
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import NamedTuple
from factory.config import SCHEMA, RunParams
from factory.plsql_facts import mask_code
from factory.plsql_scan import find_definitions

SIZES_FILE = "db_tamanos.json"
DICTIONARY_FILE = "db_dictionary.json"
CHUNK = 200
RECORD_RE = re.compile(r"\bTYPE\s+(\w+)\s+IS\s+RECORD\s*\((.*?)\)\s*;", re.IGNORECASE | re.DOTALL)
FIELD_RE = re.compile(r"^\s*(\w+)\s+([A-Za-z0-9_$#.%]+(?:\s*\(\s*\d+(?:\s*,\s*-?\d+)?(?:\s+(?:BYTE|CHAR))?\s*\))?)", re.IGNORECASE)
LOCAL_RE = re.compile(r"^\s{2,}(\w+)\s+(?:CONSTANT\s+)?((?:VARCHAR2|CHAR|NUMBER)\s*\(\s*\d+(?:\s*,\s*-?\d+)?(?:\s+(?:BYTE|CHAR))?\s*\))", re.IGNORECASE | re.MULTILINE)
SIZED_TYPE_RE = re.compile(r"^(VARCHAR2|CHAR|NUMBER)\s*\(\s*(\d+)(?:\s*,\s*(-?\d+))?", re.IGNORECASE)
SELECT_INTO_RE = re.compile(r"\bSELECT\b(?:\s+DISTINCT\b)?([^;]*?)\bINTO\b([^;]*?)\bFROM\b(.*?)(?=\bWHERE\b|\bGROUP\b|\bORDER\b|\bUNION\b|\bCONNECT\b|;)", re.IGNORECASE | re.DOTALL)
CURSOR_RE = re.compile(r"\bCURSOR\s+(\w+)\s*(?:\((?:[^()]|\([^()]*\))*\))?\s*IS\s+SELECT\b(?:\s+DISTINCT\b)?([^;]*?)\bFROM\b(.*?)(?=\bWHERE\b|\bGROUP\b|\bORDER\b|\bUNION\b|\bCONNECT\b|;)", re.IGNORECASE | re.DOTALL)
FETCH_INTO_RE = re.compile(r"\bFETCH\s+(\w+)\s+INTO\b([^;]*);", re.IGNORECASE | re.DOTALL)
FETCH_BULK_RE = re.compile(r"\bFETCH\s+(\w+)\s+BULK\s+COLLECT\s+INTO\b", re.IGNORECASE)
COLUMN_ITEM_RE = re.compile(r"^(?:(\w+)\.)?(\w+)$")
WRAPPER_RE = re.compile(r"^(?:NVL|TRIM|UPPER|LOWER|MAX|MIN|LTRIM|RTRIM)\s*\(\s*(?:(\w+)\.)?(\w+)\s*(?:,.*)?\)$", re.IGNORECASE | re.DOTALL)
TARGET_RE = re.compile(r"^(?:(\w+)\.)?(\w+)$")
FROM_TABLE_RE = re.compile(r"(?:^|,|\bJOIN\b)\s*(?:\w+\.)?(\w+)(?:\s+(?!ON\b|INNER\b|LEFT\b|RIGHT\b|FULL\b|JOIN\b|CROSS\b|WHERE\b)(\w+))?", re.IGNORECASE)
KEYWORDS = frozenset({"DUAL", "SELECT", "ON", "AND", "OR"})


@dataclass(frozen=True)
class Declared:
    """Tipo declarado de un destino PL/SQL."""

    kind: str
    size: int
    scale: int | None


def parse_declared(text: str) -> Declared | None:
    """Tipo con tamaño (`VARCHAR2(4)`, `NUMBER(10,2)`); None para `%TYPE`, sin tamaño u otros tipos."""
    match = SIZED_TYPE_RE.match(text.strip())
    if not match:
        return None
    return Declared(match.group(1).upper(), int(match.group(2)), int(match.group(3)) if match.group(3) else None)


def _split_top_level(text: str) -> list[str]:
    """Separa por comas que no estén dentro de paréntesis."""
    parts, depth, current = [], 0, []
    for char in text:
        if char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
        if char == "," and depth == 0:
            parts.append("".join(current).strip())
            current = []
        else:
            current.append(char)
    parts.append("".join(current).strip())
    return [part for part in parts if part]


def all_record_fields(code: str) -> dict[str, dict[str, Declared | None]]:
    """Todos los campos de cada `TYPE ... IS RECORD`; los que no tienen tamaño (`%TYPE`, `DATE`...) quedan en None."""
    records: dict[str, dict[str, Declared | None]] = {}
    for match in RECORD_RE.finditer(code):
        fields: dict[str, Declared | None] = {}
        for item in _split_top_level(match.group(2)):
            field = FIELD_RE.match(item)
            if field:
                fields[field.group(1).upper()] = parse_declared(field.group(2))
        records[match.group(1).upper()] = fields
    return records


def record_fields(code: str) -> dict[str, dict[str, Declared]]:
    """Campos con tamaño de cada `TYPE ... IS RECORD` del código (spec y cuerpo)."""
    return {name: {f: d for f, d in fields.items() if d} for name, fields in all_record_fields(code).items()}


def _field_lookup(records: dict[str, dict[str, Declared | None]]) -> dict[str, Declared]:
    """Campo -> tipo cuando el nombre no es ambiguo: igual declaración en todos los records que lo tienen y con tamaño."""
    seen: dict[str, set[Declared | None]] = {}
    for fields in records.values():
        for name, declared in fields.items():
            seen.setdefault(name, set()).add(declared)
    return {name: next(iter(kinds)) for name, kinds in seen.items() if len(kinds) == 1 and None not in kinds}


def _variable_records(scope: str, records: dict[str, dict]) -> dict[str, str]:
    """Variable o parámetro -> tipo RECORD, según las declaraciones del procedimiento (`P_CTX IN OUT T_CONTEXTO`)."""
    names = "|".join(re.escape(name) for name in records) or r"(?!x)x"
    pattern = re.compile(rf"\b(\w+)\s+(?:IN\s+OUT\s+|IN\s+|OUT\s+)?(?:NOCOPY\s+)?(?:\w+\.)?({names})\b(?!\s*\.)", re.IGNORECASE)
    return {var.upper(): kind.upper() for var, kind in pattern.findall(scope)}


def _target_declared(target: re.Match[str], records: dict, by_name: dict[str, Declared], variables: dict[str, str],
                     locals_: dict[str, Declared | None]) -> Declared | None:
    """Tipo declarado del destino: campo del record de la variable si se conoce su tipo; si no, por nombre de campo."""
    name = target.group(2).upper()
    if not target.group(1):
        return locals_.get(name)
    record = variables.get(target.group(1).upper())
    if record and record in records:
        return records[record].get(name)
    return by_name.get(name)


def _column_of(item: str) -> tuple[str | None, str] | None:
    """(alias, columna) de un elemento del SELECT, o None si es una expresión."""
    item = " ".join(item.split())
    for pattern in (COLUMN_ITEM_RE, WRAPPER_RE):
        match = pattern.match(item)
        if match:
            return (match.group(1).upper() if match.group(1) else None), match.group(2).upper()
    return None


def _from_tables(text: str) -> dict[str, str]:
    """Alias (o nombre) -> tabla del FROM, sin las condiciones ON."""
    clean = re.sub(r"\bON\b.*?(?=\bJOIN\b|\bINNER\b|\bLEFT\b|\bRIGHT\b|\bFULL\b|$)", " ", text, flags=re.IGNORECASE | re.DOTALL)
    tables: dict[str, str] = {}
    for match in FROM_TABLE_RE.finditer(clean.strip()):
        table = match.group(1).upper()
        if table in KEYWORDS:
            continue
        tables[table] = table
        if match.group(2):
            tables[match.group(2).upper()] = table
    return tables


def _resolve_column(alias: str | None, column: str, tables: dict[str, str], sizes: dict[str, dict]) -> tuple[str, dict] | None:
    """Tabla y tamaño de una columna del SELECT; None si no se puede atribuir a una sola tabla con tamaño conocido."""
    candidates = [tables[alias]] if alias and alias in tables else sorted(set(tables.values()))
    found = [(table, sizes[table][column]) for table in candidates if column in sizes.get(table, {})]
    return found[0] if len(found) == 1 else None


def _compare(declared: Declared, column: dict) -> str | None:
    """Motivo si el destino es más chico que la columna; None si cabe o no se puede comparar."""
    data_type = str(column.get("tipo", "")).upper()
    if declared.kind in ("VARCHAR2", "CHAR") and data_type in ("VARCHAR2", "CHAR", "NVARCHAR2", "NCHAR"):
        length = column.get("longitud")
        if length and declared.size < int(length):
            return f"{declared.kind}({declared.size}) recibe {data_type}({length})"
    if declared.kind == "NUMBER" and data_type == "NUMBER":
        precision, scale = column.get("precision"), column.get("escala") or 0
        if precision is None:
            return f"NUMBER({declared.size}) recibe NUMBER sin precisión"
        integer_digits = declared.size - (declared.scale or 0)
        if integer_digits < int(precision) - int(scale):
            return f"NUMBER({declared.size}{',' + str(declared.scale) if declared.scale is not None else ''}) recibe NUMBER({precision},{scale})"
    return None


def _fixed_by_filter(code: str, start: int, column: str) -> bool:
    """True si la sentencia (hasta su `;`) compara la columna por igualdad: el valor queda acotado por el filtro."""
    end = code.find(";", start)
    statement = code[start:end if end != -1 else len(code)]
    # `COL = constante o variable` acota el valor; `COL = OTRA.COLUMNA` es un join y no lo acota.
    return bool(re.search(rf"\b(?:\w+\.)?{re.escape(column)}\s*=(?!\s*\w+\.\w)", statement, re.IGNORECASE))


def _target_record(target: re.Match[str], records: dict, variables: dict[str, str]) -> str | None:
    """Tipo RECORD al que pertenece el campo destino (`P_CTX.CAMPO`), o None si es una variable local o no se sabe."""
    if not target.group(1):
        return None
    name = target.group(2).upper()
    record = variables.get(target.group(1).upper())
    if record in records:
        return record
    owners = [kind for kind, fields in records.items() if name in fields]
    return owners[0] if len(owners) == 1 else None


class IntoSite(NamedTuple):
    """Sentencia que copia columnas a destinos PL/SQL: un `SELECT ... INTO` o un `FETCH cursor INTO`."""

    start: int          # posición de la sentencia, para saber en qué procedimiento está
    filter_start: int   # dónde empieza el SELECT cuyo WHERE acota los valores
    items: str          # lista de columnas del SELECT
    targets: str        # lista de destinos del INTO
    from_text: str      # cláusula FROM del SELECT
    note: str           # aclaración para el mensaje (por ejemplo, el cursor del FETCH)


def _pick_cursor(candidates: list[re.Match[str]], position: int, definitions: list, length: int) -> re.Match[str] | None:
    """Declaración del cursor que usa un FETCH: la del mismo procedimiento o la única del cuerpo; None si hay duda."""
    owner = next((d for d in definitions if d.start <= position <= (d.end if d.end != -1 else length)), None)
    if owner:
        within = [c for c in candidates if owner.start <= c.start() <= (owner.end if owner.end != -1 else length)]
        if len(within) == 1:
            return within[0]
        if within:
            return None
    return candidates[0] if len(candidates) == 1 else None


def _cursor_declarations(masked: str) -> dict[str, list[re.Match[str]]]:
    """Declaraciones `CURSOR nombre [(...)] IS SELECT ...` por nombre (puede haber varias con el mismo nombre)."""
    cursors: dict[str, list[re.Match[str]]] = {}
    for declaration in CURSOR_RE.finditer(masked):
        cursors.setdefault(declaration.group(1).upper(), []).append(declaration)
    return cursors


def find_unverifiable_fetches(body: str) -> list[str]:
    """`FETCH` que el control de tamaños no puede comparar, para informarlos como "no verificable" y no darlos por buenos.

    Motivos: `BULK COLLECT`, cursor que no se declara en este código (REF CURSOR, otro paquete o nombre repetido) y
    cantidad de destinos distinta de la de columnas (un solo record, o `SELECT *`).
    """
    _, masked = mask_code(body)
    definitions = find_definitions(masked)
    cursors = _cursor_declarations(masked)
    notes: set[str] = set()

    def where(position: int) -> str:
        owner = next((d for d in definitions if d.start <= position <= (d.end if d.end != -1 else len(masked))), None)
        return owner.name if owner else "(cuerpo)"

    for bulk in FETCH_BULK_RE.finditer(masked):
        notes.add(f"{where(bulk.start())}: FETCH {bulk.group(1)} BULK COLLECT INTO; no se comparan colecciones")
    for fetch in FETCH_INTO_RE.finditer(masked):
        cursor = _pick_cursor(cursors.get(fetch.group(1).upper(), []), fetch.start(), definitions, len(masked))
        if not cursor:
            notes.add(f"{where(fetch.start())}: FETCH {fetch.group(1)} INTO; el cursor no se declara con CURSOR ... IS SELECT en este código (REF CURSOR, otro paquete o nombre repetido)")
        elif len(_split_top_level(cursor.group(2))) != len(_split_top_level(fetch.group(2))):
            notes.add(f"{where(fetch.start())}: FETCH {fetch.group(1)} INTO; la cantidad de destinos difiere de la de columnas (un record o SELECT *)")
    return sorted(notes)


def _into_sites(masked: str, definitions: list) -> list[IntoSite]:
    """`SELECT ... INTO` y `FETCH cursor INTO` analizables.

    Un FETCH solo se analiza si el cursor se declara en el mismo código con `CURSOR nombre [(...)] IS SELECT ...`. No se
    analizan REF CURSOR (`OPEN ... FOR`), `BULK COLLECT` ni cursores declarados en otro paquete.
    """
    sites = [IntoSite(m.start(), m.start(), m.group(1), m.group(2), m.group(3), "") for m in SELECT_INTO_RE.finditer(masked)]
    cursors = _cursor_declarations(masked)
    for fetch in FETCH_INTO_RE.finditer(masked):
        cursor = _pick_cursor(cursors.get(fetch.group(1).upper(), []), fetch.start(), definitions, len(masked))
        if cursor:
            sites.append(IntoSite(fetch.start(), cursor.start(), cursor.group(2), fetch.group(2), cursor.group(3), f", vía FETCH {fetch.group(1)}"))
    return sites


def find_mismatches(spec: str, body: str, sizes: dict[str, dict]) -> list[dict]:
    """Destinos de `SELECT ... INTO` más chicos que su columna, con los datos necesarios para informarlos o corregirlos.

    Returns:
        Una entrada por destino: `texto`, `gravedad` ("hallazgo" o "aviso"), `record` (o None si es variable local),
        `campo`, `tabla`, `columna` y `longitud` de la columna.
    """
    _, masked_spec = mask_code(spec)
    _, masked = mask_code(body)
    records = all_record_fields(masked_spec + "\n" + masked)
    fields = _field_lookup(records)
    mismatches: list[dict] = []
    definitions = find_definitions(masked)
    for site in _into_sites(masked, definitions):
        owner = next((d for d in definitions if d.start <= site.start <= (d.end if d.end != -1 else len(masked))), None)
        scope = masked[owner.start:owner.end] if owner else ""
        locals_ = {name.upper(): parse_declared(kind) for name, kind in LOCAL_RE.findall(scope)}
        variables = _variable_records(scope, records)
        items, targets = _split_top_level(site.items), _split_top_level(site.targets)
        if len(items) != len(targets):
            continue
        tables = _from_tables(site.from_text)
        for item, target in zip(items, targets):
            column = _column_of(item)
            target_match = TARGET_RE.match(target.strip())
            if not column or not target_match:
                continue
            declared = _target_declared(target_match, records, fields, variables, locals_)
            resolved = _resolve_column(column[0], column[1], tables, sizes)
            if not declared or not resolved:
                continue
            reason = _compare(declared, resolved[1])
            if not reason:
                continue
            where = owner.name if owner else "(cuerpo)"
            text = f"{where}: {target.strip()} {reason} ({resolved[0]}.{column[1]}){site.note}"
            fixed = _fixed_by_filter(masked, site.filter_start, column[1])
            if fixed:
                text += "; la consulta fija la columna con '=', así que el valor cabe si el filtro cabe"
            mismatches.append({
                "texto": text, "gravedad": "aviso" if fixed or declared.kind == "NUMBER" else "hallazgo",
                "record": _target_record(target_match, records, variables), "campo": target_match.group(2).upper(),
                "tabla": resolved[0], "columna": column[1], "longitud": resolved[1].get("longitud") or 0,
            })
    return mismatches


def check_field_sizes(spec: str, body: str, sizes: dict[str, dict]) -> tuple[list[str], list[str]]:
    """Destinos de `SELECT ... INTO` más chicos que su columna.

    Args:
        spec: especificación del paquete.
        body: cuerpo del paquete.
        sizes: contenido de `db_tamanos.json` (tabla -> columna -> tipo y longitud).

    Returns:
        (hallazgos de texto, que fallan con ORA-06502 en cuanto llega un dato largo; avisos de números, que fallan solo si
        el dato excede la precisión declarada).
    """
    mismatches = find_mismatches(spec, body, sizes)
    findings = {m["texto"] for m in mismatches if m["gravedad"] == "hallazgo"}
    warnings = {m["texto"] for m in mismatches if m["gravedad"] == "aviso"}
    return sorted(findings), sorted(warnings)


ANCHOR_RE = re.compile(r"^(\w+)\.(\w+)%TYPE$", re.IGNORECASE)
COPY_RE = re.compile(r"\b(\w+)\.(\w+)\s*:=\s*(\w+)\.(\w+)\s*;", re.IGNORECASE)


def _raw_record_types(code: str) -> dict[str, dict[str, str]]:
    """Texto del tipo de cada campo de cada record (`VARCHAR2(100)`, `TABLA.COL%TYPE`...)."""
    records: dict[str, dict[str, str]] = {}
    for match in RECORD_RE.finditer(code):
        fields = {}
        for item in _split_top_level(match.group(2)):
            field = FIELD_RE.match(item)
            if field:
                fields[field.group(1).upper()] = field.group(2).strip().upper()
        records[match.group(1).upper()] = fields
    return records


def _text_length(raw: str, sizes: dict[str, dict]) -> int | None:
    """Longitud de un tipo de texto: la declarada o la de la columna si es `%TYPE`; None si no es texto o no se sabe."""
    declared = parse_declared(raw)
    if declared:
        return declared.size if declared.kind in ("VARCHAR2", "CHAR") else None
    anchor = ANCHOR_RE.match(raw)
    column = sizes.get(anchor.group(1), {}).get(anchor.group(2)) if anchor else None
    return int(column["longitud"]) if column and column.get("longitud") and str(column.get("tipo")).upper() in ("VARCHAR2", "CHAR") else None


def find_narrowing_copies(spec: str, body: str, sizes: dict[str, dict]) -> list[str]:
    """Copias `DESTINO.CAMPO := ORIGEN.CAMPO;` de un campo de texto más largo a uno más corto (ORA-06502 con datos largos).

    Pasa cuando un campo privado se declaró con `%TYPE` de una columna larga y se copia a un tipo público más corto.
    Una copia envuelta en `SUBSTR` no coincide con el patrón y no se informa.
    """
    _, masked_spec = mask_code(spec)
    _, masked = mask_code(body)
    records = _raw_record_types(masked_spec + "\n" + masked)
    definitions = find_definitions(masked)
    findings = set()
    for match in COPY_RE.finditer(masked):
        owner = next((d for d in definitions if d.start <= match.start() <= (d.end if d.end != -1 else len(masked))), None)
        scope = masked[owner.start:owner.end] if owner else ""
        variables = _variable_records(scope, records)
        target_record, source_record = variables.get(match.group(1).upper()), variables.get(match.group(3).upper())
        target_raw = records.get(target_record, {}).get(match.group(2).upper())
        source_raw = records.get(source_record, {}).get(match.group(4).upper())
        target_len = _text_length(target_raw, sizes) if target_raw else None
        source_len = _text_length(source_raw, sizes) if source_raw else None
        if target_len and source_len and target_len < source_len:
            where = owner.name if owner else "(cuerpo)"
            findings.add(f"{where}: {match.group(1)}.{match.group(2)} ({target_len}) recibe {match.group(3)}.{match.group(4)} ({source_len}); usa SUBSTR o amplía el destino")
    return sorted(findings)


def _record_span(body: str, record: str) -> tuple[int, int] | None:
    """Posiciones de inicio y fin de la declaración `TYPE <record> IS RECORD (...);` en el cuerpo."""
    match = re.search(rf"\bTYPE\s+{re.escape(record)}\s+IS\s+RECORD\s*\(.*?\)\s*;", body, re.IGNORECASE | re.DOTALL)
    return (match.start(), match.end()) if match else None


def fix_private_record_fields(spec: str, body: str, sizes: dict[str, dict]) -> tuple[str, list[dict]]:
    """Declara con `TABLA.COLUMNA%TYPE` los campos de records privados del cuerpo más cortos que la columna que reciben.

    Solo toca campos de texto (hallazgos) de un `TYPE ... IS RECORD` declarado en el cuerpo, como `T_CONTEXTO`. Los tipos
    públicos de la especificación son contrato del diseño aprobado: no se cambian y siguen saliendo en `verify`. Si un campo
    recibe varias columnas, toma la más larga.

    Returns:
        El cuerpo corregido y la lista de cambios (`record`, `campo`, `antes`, `despues`).
    """
    _, masked_spec = mask_code(spec)
    public = set(all_record_fields(masked_spec))
    chosen: dict[tuple[str, str], dict] = {}
    for item in find_mismatches(spec, body, sizes):
        if item["gravedad"] != "hallazgo" or not item["record"] or item["record"] in public:
            continue
        key = (item["record"], item["campo"])
        if key not in chosen or item["longitud"] > chosen[key]["longitud"]:
            chosen[key] = item
    changes: list[dict] = []
    for (record, field_name), item in sorted(chosen.items()):
        span = _record_span(body, record)
        if not span:
            continue
        block = body[span[0]:span[1]]
        pattern = re.compile(rf"^(\s*{re.escape(field_name)}\s+)((?:VARCHAR2|CHAR)\s*\(\s*\d+(?:\s+(?:BYTE|CHAR))?\s*\))", re.IGNORECASE | re.MULTILINE)
        found = pattern.search(block)
        if not found:
            continue
        anchored = f"{item['tabla']}.{item['columna']}%TYPE"
        block = block[:found.start(2)] + anchored + block[found.end(2):]
        body = body[:span[0]] + block + body[span[1]:]
        changes.append({"record": record, "campo": field_name, "antes": found.group(2), "despues": anchored})
    return body, changes


def load_sizes(run_dir: Path) -> dict[str, dict] | None:
    """Tamaños guardados por la fase `tamanos`; None si no existen."""
    path = run_dir / SIZES_FILE
    return json.loads(path.read_text(encoding="utf-8"))["tablas"] if path.exists() else None


def _tables_of(run_dir: Path) -> list[str]:
    """Tablas locales del diccionario de la corrida (las remotas no se consultan por el enlace)."""
    dictionary = json.loads((run_dir / DICTIONARY_FILE).read_text(encoding="utf-8"))
    remote = set(dictionary.get("remotas", {}))
    return sorted(set(dictionary.get("tablas", {})) - remote)


def run_sizes(params: RunParams) -> Path:
    """Fase tamanos: lee tipo y longitud de las columnas de las tablas del diccionario y escribe db_tamanos.json.

    Solo ejecuta `SELECT` sobre `ALL_TAB_COLUMNS`, con variables de enlace. Usa la misma conexión que la fase compilar.
    """
    from factory.compile_phase import connect, connection_settings  # import tardío: las pruebas no necesitan oracledb

    tables = _tables_of(params.run_dir)
    result: dict[str, dict] = {}
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        for start in range(0, len(tables), CHUNK):
            chunk = tables[start:start + CHUNK]
            binds = {f"t{i}": name for i, name in enumerate(chunk)}
            cursor.execute(
                "SELECT table_name, column_name, data_type, char_length, data_precision, data_scale FROM all_tab_columns "
                f"WHERE owner = :owner AND table_name IN ({', '.join(':' + key for key in binds)})", owner=SCHEMA, **binds)
            for table, column, data_type, length, precision, scale in cursor.fetchall():
                result.setdefault(table, {})[column] = {"tipo": data_type, "longitud": length or None, "precision": precision, "escala": scale}
        connection.rollback()
    payload = {"generado": datetime.now(timezone.utc).isoformat(timespec="seconds"), "esquema": SCHEMA, "tablas": result,
               "sin_columnas": sorted(set(tables) - set(result))}
    target = params.run_dir / SIZES_FILE
    target.write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    print(f"{len(result)} tablas con tamaños; sin columnas: {payload['sin_columnas'] or 'ninguna'}")
    return target
