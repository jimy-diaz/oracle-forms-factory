"""Comprobación del paquete generado contra el diccionario de la base de datos (sin compilar).

El diccionario (db_dictionary.json) se obtiene con el MCP de Oracle en modo solo lectura: ALL_TAB_COLUMNS para las
tablas y ALL_ARGUMENTS para las rutinas. Este módulo no se conecta a la base.
"""
import difflib
import json
import re
from collections import Counter
from dataclasses import dataclass, field
from pathlib import Path
from typing import NamedTuple

RECORD_DECLARATION_RE = re.compile(r"(?is)\bTYPE\s+\w+\s+IS\s+RECORD\s*\(.*?\)\s*;")
IDENTIFIER_RE = re.compile(r"[A-Z][A-Z0-9_$]*")
INSERT_RE = re.compile(r"(?is)\bINSERT\s+INTO\s+(?:\w+\.)?(\w+)\s*(\()?")
ROUTINE_DECLARATION_RE = re.compile(r"\b(?:PROCEDURE|FUNCTION)\s+([A-Z][A-Z0-9_$]*)")
NEXTVAL_RE = re.compile(r"\b([A-Z][A-Z0-9_]*)\.NEXTVAL\b")
TABLE_REFERENCE_RE = re.compile(r"(?i)\b(?:FROM|JOIN|INTO|UPDATE)\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)\b")
SCHEMA = "ADMSISA"
DICTIONARY_NAME = "db_dictionary.json"
# Tabla seguida de un alias en FROM o JOIN: `FROM AMPROS_SNSTROS A`, `INNER JOIN VLRES_PRDCTO P ON ...`.
ALIASED_TABLE_RE = re.compile(r"\b(?:FROM|JOIN)\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)\s+([A-Z][A-Z0-9_$]*)\b")
ALIAS_KEYWORDS = frozenset({"ON", "WHERE", "INNER", "LEFT", "RIGHT", "FULL", "JOIN", "CROSS", "GROUP", "ORDER", "UNION", "SET",
                            "CONNECT", "START", "FOR", "INTO", "VALUES", "HAVING", "MINUS", "INTERSECT", "PARTITION", "AS"})
ALIASED_COLUMN_RE = re.compile(r"(?<![\w.])([A-Z][A-Z0-9_$]*)\.([A-Z][A-Z0-9_$]*)\b(?!\s*\()")
PREFIX_SHARE_MINIMUM = 0.8
NOT_VERIFIABLE = "NO VERIFICABLE: "  # prefijo de lo que el análisis no pudo comprobar; verify lo separa de los hallazgos
SIGNATURE_RETURN_RE = re.compile(r"\)\s*RETURN\s+.+$", re.DOTALL)
LITERAL_ARGUMENT_RE = re.compile(r"^(?:''|NULL|[-+]?\d+(?:\.\d+)?)$")  # `''` es un literal de texto ya enmascarado por `_code_only`
PACKAGE_CALL_RE = re.compile(r"(?:(?<![\w.])|(?<=ADMSISA\.))((?:PKG|PK)_[A-Z0-9_$]*)\.([A-Z][A-Z0-9_$]*)\s*\(")
REMOTE_CALL_RE = re.compile(r"(?<![\w.@])([A-Z][A-Z0-9_$]*(?:\.[A-Z][A-Z0-9_$]*)*)@([A-Z][A-Z0-9_$.]*)\s*\(")
NOT_TABLES = frozenset({"DUAL", "TABLE", "SET", "SELECT", "THE", "LOOP", "V_RECIBO", "VALUES"})


@dataclass(frozen=True)
class Dictionary:
    """Diccionario de la base: tablas con columnas (y si son NOT NULL), rutinas con sus aridades y secuencias."""

    tables: dict[str, dict[str, bool]]
    routines: dict[str, list[int]]
    sequences: frozenset[str]
    remote: dict[str, str] = field(default_factory=dict)
    signatures: dict[str, list[tuple["Param", ...]]] = field(default_factory=dict)

    @property
    def prefixes(self) -> dict[str, str]:
        """Prefijo de columnas -> tabla, solo para tablas cuyas columnas comparten prefijo."""
        result: dict[str, str] = {}
        for table, columns in self.tables.items():
            first = Counter(name.split("_")[0] for name in columns if "_" in name)
            if not first:
                continue
            prefix, count = first.most_common(1)[0]
            if count / len(columns) >= PREFIX_SHARE_MINIMUM:
                result.setdefault(prefix, table)
        return result

    @property
    def all_columns(self) -> set[str]:
        """Todas las columnas conocidas."""
        return {column for columns in self.tables.values() for column in columns}


class Param(NamedTuple):
    """Parámetro de una rutina según ALL_ARGUMENTS."""

    name: str
    mode: str       # IN, OUT o IN/OUT
    data_type: str


def parse_signatures(raw: dict[str, str]) -> dict[str, list[tuple[Param, ...]]]:
    """Convierte las firmas de `db_dictionary.json` ("(P_A IN NUMBER, P_B OUT DATE) RETURN X | (...)") en parámetros por sobrecarga."""
    result: dict[str, list[tuple[Param, ...]]] = {}
    for routine, text in raw.items():
        overloads = []
        for variant in text.split(" | "):
            inner = SIGNATURE_RETURN_RE.sub(")", variant.strip()).strip()
            inner = inner[1:-1] if inner.startswith("(") and inner.endswith(")") else inner
            tokens = [token.split(None, 2) for token in inner.split(", ") if token.strip()]
            overloads.append(tuple(Param(*token) for token in tokens if len(token) == 3))
        result[routine] = overloads
    return result


def load_dictionary(path: Path) -> Dictionary:
    """Lee db_dictionary.json."""
    raw = json.loads(path.read_text(encoding="utf-8"))
    tables = {
        table: {item.rstrip("!"): item.endswith("!") for item in columns.split(",")}
        for table, columns in raw["tablas"].items()
    }
    return Dictionary(tables, raw.get("rutinas", {}), frozenset(raw.get("secuencias", [])), raw.get("remotas", {}), parse_signatures(raw.get("firmas", {})))


def check_database(code: str, dictionary: Dictionary, skip_packages: frozenset[str] = frozenset()) -> list[str]:
    """Hallazgos del código (sin comentarios ni literales, en mayúsculas) contra el diccionario."""
    code = RECORD_DECLARATION_RE.sub("", code)
    return (
        _check_tables(code, dictionary)
        + _check_columns(code, dictionary)
        + _check_aliased_columns(code, dictionary)
        + _check_inserts(code, dictionary)
        + _check_routines(code, dictionary)
        + _check_signatures(code, dictionary)
        + _check_sequences(code, dictionary)
        + _unverifiable_calls(code, dictionary, skip_packages)
    )


def check_columns_in_text(text: str, dictionary: Dictionary, ignored: frozenset[str] = frozenset()) -> list[str]:
    """Columnas inexistentes mencionadas en un texto libre (p.ej. la descripción de un procedimiento del diseño).

    Args:
        text: texto a revisar; se compara en mayúsculas.
        dictionary: diccionario de la base.
        ignored: nombres que no son columnas aunque compartan prefijo (procedimientos y constantes del diseño).
    Returns:
        Un hallazgo por identificador, con sugerencia si hay una columna parecida.
    """
    return _check_columns(text.upper(), dictionary, frozenset(name.upper() for name in ignored))


def _check_tables(code: str, dictionary: Dictionary) -> list[str]:
    """Las tablas referenciadas deben estar en el diccionario (si no, no se pudo verificar)."""
    local = set(re.findall(r"\bTYPE\s+(\w+)", code)) | set(re.findall(r"\bCURSOR\s+(\w+)", code))
    names = {name.upper() for name in TABLE_REFERENCE_RE.findall(code)}
    unknown = sorted(n for n in names if n not in dictionary.tables and n not in dictionary.remote and n not in NOT_TABLES and n not in local and not n.startswith(("V_", "P_", "C_", "T_")))
    remote = sorted(n for n in names if n in dictionary.remote)
    return (
        [f"AVISO {name}: tabla no incluida en el diccionario (no se pudo verificar)" for name in unknown]
        + [f"AVISO {name}: tabla remota ({dictionary.remote[name]}); no se pueden verificar sus columnas" for name in remote]
    )


def _check_columns(code: str, dictionary: Dictionary, ignored: frozenset[str] = frozenset()) -> list[str]:
    """Todo identificador con prefijo de columna conocido debe ser una columna real (salvo los nombres en 'ignored')."""
    prefixes, known = dictionary.prefixes, dictionary.all_columns
    routine_names = set(ROUTINE_DECLARATION_RE.findall(code)) | {name.split(".")[-1] for name in dictionary.routines} | ignored
    findings: dict[str, str] = {}
    for match in IDENTIFIER_RE.finditer(code):
        token = match.group(0)
        prefix = token.split("_")[0]
        if "_" not in token or prefix not in prefixes or token in known or token in dictionary.tables or token in routine_names or token in dictionary.sequences:
            continue
        if _is_record_field(code, match.start()) or _is_qualified_call(code, match.start(), match.end()):
            continue
        findings.setdefault(token, _suggest(token, prefixes[prefix], dictionary))
    return [f"{token}: columna inexistente{hint}" for token, hint in sorted(findings.items())]


def _check_aliased_columns(code: str, dictionary: Dictionary) -> list[str]:
    """Columnas con alias (`A.COLUMNA`) que no existen en la tabla del alias, aunque su prefijo no sea el de ninguna tabla.

    El control por prefijo no ve `A.ASN_NMRO_SNSTRO` si `ASN_` no es prefijo de una tabla; aquí se resuelve el alias con
    el FROM o JOIN de la misma sentencia. Solo informa tablas locales del diccionario y alias que no sean ambiguos en la
    sentencia (el mismo alias para dos tablas distintas se omite).
    """
    findings: dict[str, str] = {}
    prefixes = dictionary.prefixes
    for statement in code.split(";"):
        aliases: dict[str, set[str]] = {}
        for table, alias in ALIASED_TABLE_RE.findall(statement):
            if alias not in ALIAS_KEYWORDS and table in dictionary.tables:
                aliases.setdefault(alias, set()).add(table)
        resolved = {alias: next(iter(tables)) for alias, tables in aliases.items() if len(tables) == 1}
        for alias, column in ALIASED_COLUMN_RE.findall(statement):
            table = resolved.get(alias)
            # Los prefijos de tabla conocidos ya los revisa _check_columns: aquí solo los que no coinciden con ninguno.
            if table and column not in dictionary.tables[table] and column.split("_")[0] not in prefixes:
                findings.setdefault(f"{table}.{column}", _suggest(column, table, dictionary))
    return [f"{name}: columna inexistente{hint}" for name, hint in sorted(findings.items())]


def _is_qualified_call(code: str, start: int, end: int) -> bool:
    """True si el identificador es una rutina de otro paquete (`PAQUETE.RUTINA(`): un nombre calificado seguido de paréntesis.

    Una columna con alias (`A.COLUMNA`) nunca va seguida de `(`. Evita que las rutinas de un paquete hermano que empiezan
    como el prefijo de una tabla (`PRC_` de `PRDCTO_RCDO`) se reporten como columnas inexistentes.
    """
    return start > 0 and code[start - 1] == "." and bool(re.match(r"\s*\(", code[end:end + 40]))


def _is_record_field(code: str, position: int) -> bool:
    """True si el identificador es campo de un record (P_CTX.X, V_REG.X, P_CTX.CONSULTA.X) y no columna con alias.

    Se mira el primer nombre de la cadena con puntos: en `P_CTX.CONSULTA.X` el campo es de un record anidado aunque
    `CONSULTA` no tenga prefijo de variable.
    """
    if position == 0 or code[position - 1] != ".":
        return False
    qualifier = re.search(r"([A-Z][A-Z0-9_$]*)((?:\.[A-Z][A-Z0-9_$]*)*)\s*$", code[: position - 1])
    if not qualifier:
        return False
    first = qualifier.group(1)
    return first.startswith(("P_", "V_")) or first.endswith("CTX")


def _suggest(token: str, table: str, dictionary: Dictionary) -> str:
    """Sugerencia de columna parecida en la tabla del prefijo."""
    matches = difflib.get_close_matches(token, dictionary.tables[table], n=2, cutoff=0.6)
    return f" en {table} (¿{' o '.join(matches)}?)" if matches else f" en {table}"


def _balanced(text: str, open_index: int) -> tuple[str, int]:
    """Contenido entre el paréntesis de apertura en 'open_index' y su cierre, y la posición posterior."""
    depth = 0
    for index in range(open_index, len(text)):
        depth += (text[index] == "(") - (text[index] == ")")
        if depth == 0:
            return text[open_index + 1 : index], index + 1
    return text[open_index + 1 :], len(text)


def _split_arguments(text: str) -> list[str]:
    """Divide por comas de nivel superior; texto vacío da lista vacía."""
    if not text.strip():
        return []
    parts, depth, current = [], 0, []
    for char in text:
        depth += (char == "(") - (char == ")")
        if char == "," and depth == 0:
            parts.append("".join(current))
            current = []
        else:
            current.append(char)
    return parts + ["".join(current)]


def _check_inserts(code: str, dictionary: Dictionary) -> list[str]:
    """Columnas válidas, NOT NULL presentes y cantidad de valores igual a la de columnas."""
    findings: list[str] = []
    for match in INSERT_RE.finditer(code):
        table = match.group(1)
        if table not in dictionary.tables:
            continue
        columns = dictionary.tables[table]
        if match.group(2):
            names, end = _balanced(code, match.end() - 1)
            listed = [c.strip() for c in names.split(",")]
            findings += _check_listed_insert(table, listed, columns, code[end:])
        else:
            findings += _check_positional_insert(table, columns, code[match.end() :])
    return findings


def _values_count(rest: str) -> int | None:
    """Cantidad de valores del primer VALUES ( ... ) de 'rest', o None si el insert usa SELECT."""
    head = re.match(r"\s*(VALUES|SELECT)\b", rest, re.IGNORECASE)
    if not head or head.group(1).upper() != "VALUES":
        return None
    start = rest.index("(", head.end())
    return len(_split_arguments(_balanced(rest, start)[0]))


def _check_listed_insert(table: str, listed: list[str], columns: dict[str, bool], rest: str) -> list[str]:
    """Insert con lista de columnas."""
    findings = [f"INSERT {table}: columna inexistente {name}" for name in listed if name not in columns]
    missing = sorted(name for name, not_null in columns.items() if not_null and name not in listed)
    if missing:
        findings.append(f"AVISO INSERT {table}: no incluye columnas NOT NULL {', '.join(missing)} (verificar si tienen DEFAULT o trigger)")
    count = _values_count(rest)
    if count is not None and count != len(listed):
        findings.append(f"INSERT {table}: {len(listed)} columnas y {count} valores")
    return findings


def _check_positional_insert(table: str, columns: dict[str, bool], rest: str) -> list[str]:
    """Insert posicional (sin lista de columnas): depende del orden real de la tabla."""
    count = _values_count(rest)
    if count is None:
        return [f"AVISO INSERT {table}: sin lista de columnas y sin VALUES (no verificable)"]
    note = "" if count == len(columns) else f" y la tabla tiene {len(columns)} columnas"
    state = "coincide en cantidad" if not note else f"{count} valores{note}"
    return [f"AVISO INSERT {table}: posicional (sin lista de columnas); {state}; el orden no es verificable"]


def _check_routines(code: str, dictionary: Dictionary) -> list[str]:
    """La cantidad de argumentos de cada llamada debe coincidir con alguna sobrecarga real."""
    findings: list[str] = []
    schema = re.escape(SCHEMA)
    for routine, arities in dictionary.routines.items():
        # Una rutina suelta se reconoce sola o calificada con el esquema (ADMSISA.RUTINA), no como rutina de un paquete.
        standalone = rf"(?:(?<![\w.])|(?<=\b{schema}\.)){re.escape(routine)}\b\s*(\()?"
        pattern = re.compile(standalone if "." not in routine else rf"\b{re.escape(routine)}\b\s*(\()?")
        for match in pattern.finditer(code):
            count = len(_split_arguments(_balanced(code, match.end() - 1)[0])) if match.group(1) else 0
            if count not in arities:
                findings.append(f"{routine}: llamada con {count} argumentos; la base declara {arities}")
    return findings


def _routine_pattern(routine: str) -> re.Pattern[str]:
    """Patrón de una llamada a la rutina; el grupo 1 es el paréntesis de apertura si lo hay."""
    schema = re.escape(SCHEMA)
    # Una rutina suelta se reconoce sola o calificada con el esquema (ADMSISA.RUTINA), no como rutina de un paquete.
    standalone = rf"(?:(?<![\w.])|(?<=\b{schema}\.)){re.escape(routine)}\b\s*(\()?"
    return re.compile(standalone if "." not in routine else rf"\b{re.escape(routine)}\b\s*(\()?")


def _check_signatures(code: str, dictionary: Dictionary) -> list[str]:
    """Nombres de parámetro inexistentes y literales pasados a parametros OUT / IN OUT, según la firma de la base.

    Solo compara llamadas cuya cantidad de argumentos coincide con alguna sobrecarga (la cantidad ya la informa
    `_check_routines`). No compara tipos de dato: Oracle convierte implícitamente muchos de ellos.
    """
    findings: list[str] = []
    for routine, overloads in dictionary.signatures.items():
        for match in _routine_pattern(routine).finditer(code):
            if not match.group(1):
                continue
            arguments = [argument.strip() for argument in _split_arguments(_balanced(code, match.end() - 1)[0])]
            candidates = [overload for overload in overloads if len(overload) == len(arguments)]
            if candidates:
                findings += _call_findings(routine, arguments, candidates)
    return sorted(set(findings))


def _call_findings(routine: str, arguments: list[str], candidates: list[tuple[Param, ...]]) -> list[str]:
    """Hallazgos de una llamada contra las sobrecargas posibles."""
    declared = sorted({param.name for overload in candidates for param in overload})
    findings: list[str] = []
    for index, argument in enumerate(arguments):
        name, arrow, value = argument.partition("=>")
        if arrow:
            name, expression = name.strip(), value.strip()
            if name not in declared:
                findings.append(f"{routine}: el parámetro {name} no existe (declara {declared})")
                continue
            modes = {param.mode for overload in candidates for param in overload if param.name == name}
        else:
            expression = argument
            modes = {overload[index].mode for overload in candidates}
            names = {overload[index].name for overload in candidates}
            name = names.pop() if len(names) == 1 else f"#{index + 1}"
        if modes and all("OUT" in mode for mode in modes) and LITERAL_ARGUMENT_RE.match(expression):
            findings.append(f"{routine}: el parámetro {name} es OUT o IN/OUT y recibe un literal ({expression}); debe ser una variable")
    return findings


def _unverifiable_calls(code: str, dictionary: Dictionary, skip_packages: frozenset[str]) -> list[str]:
    """Llamadas que el diccionario local no describe: rutinas de paquetes PKG_/PK_ sin firma y rutinas por DB link.

    `skip_packages` son los paquetes que se contrastan por otro camino (hermanos del diseño y el propio paquete). Una
    llamada sin parentesis (función sin argumentos) no se detecta.
    """
    notes: set[str] = set()
    for package, routine in PACKAGE_CALL_RE.findall(code):
        name = f"{package}.{routine}"
        if package not in skip_packages and name not in dictionary.routines:
            notes.add(f"{NOT_VERIFIABLE}{name}: sin firma en {DICTIONARY_NAME}; no se comprobaron cantidad, nombres ni modos de los argumentos")
    for routine, link in REMOTE_CALL_RE.findall(code):
        notes.add(f"{NOT_VERIFIABLE}{routine}@{link}: rutina por DB link; el diccionario local no la describe")
    return sorted(notes)


def _check_sequences(code: str, dictionary: Dictionary) -> list[str]:
    """Las secuencias usadas deben existir."""
    names = sorted(set(NEXTVAL_RE.findall(code)))
    return [f"{name}: secuencia no incluida en el diccionario" for name in names if name not in dictionary.sequences]
