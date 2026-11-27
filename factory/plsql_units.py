"""Análisis léxico de objetos PL/SQL de la base de datos: triggers, cuerpos de paquete y rutinas sueltas (sin LLM).

No compila ni resuelve alcance de variables: reconoce estructura (encabezados, límites de rutina) y hechos por sentencia.
"""
import re
from dataclasses import dataclass, field

from factory.plsql_facts import mask_code

TOKEN_RE = re.compile(r"[A-Za-z_][A-Za-z0-9_$#]*|[();,.]")
ROUTINE_KINDS = ("PROCEDURE", "FUNCTION")
CLOSERS = ("IF", "LOOP", "CASE")
OPENERS = ("BEGIN", "IF", "LOOP", "CASE")

TRIGGER_RE = re.compile(
    r"(?is)\bCREATE\s+(?:OR\s+REPLACE\s+)?(?:(?:NON)?EDITIONABLE\s+)?TRIGGER\s+(?:\"?([\w$#]+)\"?\.)?\"?([\w$#]+)\"?\s+"
    r"(BEFORE|AFTER|INSTEAD\s+OF|FOR)\b(.*?)\bON\s+(?:NESTED\s+TABLE\s+\w+\s+OF\s+)?(?:\"?([\w$#]+)\"?\.)?\"?([\w$#]+)\"?"
)
TRIGGER_BODY_RE = re.compile(r"(?i)\b(DECLARE|BEGIN|CALL|COMPOUND)\b")
FOR_EACH_ROW_RE = re.compile(r"(?i)\bFOR\s+EACH\s+ROW\b")
FOLLOWS_RE = re.compile(r"(?i)\bFOLLOWS\s+((?:\w+\.)?\w+(?:\s*,\s*(?:\w+\.)?\w+)*)")
WHEN_RE = re.compile(r"(?i)\bWHEN\s*\(")
UPDATE_OF_RE = re.compile(r"(?i)^UPDATE\s+OF\s+(.+)$")
NEW_ASSIGN_RE = re.compile(r"(?i):NEW\.(\w+)\s*:=")
NEW_REF_RE = re.compile(r"(?i):NEW\.(\w+)")
OLD_REF_RE = re.compile(r"(?i):OLD\.(\w+)")
UPDATING_COLUMN_RE = re.compile(r"(?i)\bUPDATING\s*\(\s*'(\w+)'\s*\)")
EVENT_FLAG_RE = re.compile(r"(?i)\b(INSERTING|UPDATING|DELETING)\b")
USER_RE = re.compile(r"(?i)(?<![\w.:$])(USER|SESSION_USER)(?![\w$])")
USERENV_RE = re.compile(r"(?i)\bSYS_CONTEXT\s*\(\s*'USERENV'")
ERROR_RE = re.compile(r"(?i)\bRAISE_APPLICATION_ERROR\s*\(\s*(-\s*\d+)\s*,\s*('(?:[^']|'')*')?")
SEQUENCE_RE = re.compile(r"(?i)\b([A-Z][A-Z0-9_$#]*)\.(NEXTVAL|CURRVAL)\b")
DB_LINK_RE = re.compile(r"(?i)\b[A-Z][A-Z0-9_$#]*@([A-Z][A-Z0-9_$#.]*)")
SYSTEM_PACKAGE_RE = re.compile(r"(?i)\b(DBMS_[A-Z0-9_]+|UTL_[A-Z0-9_]+)\b")
AUTONOMOUS_RE = re.compile(r"(?i)\bPRAGMA\s+AUTONOMOUS_TRANSACTION\b")
WRAPPED_RE = re.compile(r"(?i)\bWRAPPED\b\s*\n")
DB_TRANSACTION_RE = re.compile(r"(?i)\b(COMMIT|ROLLBACK|SAVEPOINT)\b(\s+(?:WORK|TO\s+(?:SAVEPOINT\s+)?\w+|\w+))?\s*;")
DEPENDENCY_LINE_RE = re.compile(r"^--\s+([A-Z0-9_$#.]+)\s+\(([^)]+)\)\s*$")


@dataclass(frozen=True)
class Subprogram:
    """Procedimiento o función de nivel de paquete (o una rutina suelta).

    Attributes:
        name: nombre en mayúsculas.
        kind: PROCEDURE o FUNCTION.
        ordinal: posición entre las sobrecargas del mismo nombre (desde 1).
        arity: cantidad de parámetros.
        line_start: línea (1-based) del archivo donde empieza.
        line_end: línea donde termina.
        text: texto original de la rutina.
        bounded: False si el final no se pudo determinar y se usó un recorte aproximado.
    """

    name: str
    kind: str
    ordinal: int
    arity: int
    line_start: int
    line_end: int
    text: str
    bounded: bool = True


@dataclass(frozen=True)
class TriggerInfo:
    """Encabezado y cuerpo de un trigger de base de datos.

    Attributes:
        name: nombre sin esquema.
        table: tabla (o None si es un trigger de esquema o de base de datos).
        timing: BEFORE, AFTER, INSTEAD OF o COMPOUND.
        events: eventos (INSERT, UPDATE, DELETE o DDL).
        update_columns: columnas de `UPDATE OF`, vacío si el UPDATE no se limita a columnas.
        for_each_row: True si se dispara por fila.
        when: condición de la cláusula WHEN, sin paréntesis externos.
        follows: triggers a los que sigue (FOLLOWS).
        body: texto del cuerpo, desde DECLARE o BEGIN.
        body_line: línea del archivo donde empieza el cuerpo.
    """

    name: str
    table: str | None
    timing: str
    events: tuple[str, ...]
    update_columns: tuple[str, ...] = ()
    for_each_row: bool = False
    when: str | None = None
    follows: tuple[str, ...] = ()
    body: str = ""
    body_line: int = 1


@dataclass
class UnitFacts:
    """Hechos de cualquier unidad PL/SQL que no son DML (el DML lo da `plsql_facts.scan_operations`)."""

    transactions: list[dict] = field(default_factory=list)
    errors: list[dict] = field(default_factory=list)
    sequences: list[str] = field(default_factory=list)
    db_links: list[str] = field(default_factory=list)
    system_packages: list[str] = field(default_factory=list)
    autonomous: bool = False


def _tokens(masked: str) -> list[tuple[str, int, int]]:
    """Tokens (texto en mayúsculas, inicio, fin) de un texto sin comentarios ni literales."""
    return [(m.group().upper(), m.start(), m.end()) for m in TOKEN_RE.finditer(masked)]


def _routine_header(tokens: list[tuple[str, int, int]], index: int) -> tuple[str, int, int, str] | None:
    """Encabezado que empieza en tokens[index] (PROCEDURE o FUNCTION).

    Returns:
        (nombre, aridad, índice del token que cierra el encabezado, terminador `;` o `IS`), o None si no es un encabezado.
    """
    if index + 1 >= len(tokens) or tokens[index + 1][0] in ("IS", "AS", "(", ")", ";", ",", "."):
        return None
    name_index = index + 1
    while name_index + 2 < len(tokens) and tokens[name_index + 1][0] == ".":
        name_index += 2
    depth, commas, has_params = 0, 0, False
    for k in range(name_index + 1, len(tokens)):
        token = tokens[k][0]
        if token == "(":
            depth += 1
            has_params = has_params or depth == 1
        elif token == ")":
            depth -= 1
        elif depth == 1 and token == ",":
            commas += 1
        elif depth == 0 and token in (";", "IS", "AS"):
            return tokens[name_index][0], (commas + 1 if has_params else 0), k, "IS" if token in ("IS", "AS") else ";"
    return None


def declared_routines(spec_text: str) -> list[tuple[str, int, str]]:
    """Rutinas declaradas en una especificación de paquete como (nombre, aridad, tipo)."""
    tokens = _tokens(mask_code(spec_text)[1])
    found: list[tuple[str, int, str]] = []
    for index, (token, _, _) in enumerate(tokens):
        if token in ROUTINE_KINDS:
            header = _routine_header(tokens, index)
            if header:
                found.append((header[0], header[1], token))
    return found


def split_package_body(text: str, line_start: int = 1) -> list[Subprogram]:
    """Divide el cuerpo de un paquete en sus subprogramas de nivel de paquete.

    Lleva una pila de bloques (BEGIN, IF, LOOP, CASE) para encontrar el final de cada rutina. Las rutinas anidadas se
    incluyen dentro de su rutina contenedora. Las declaraciones adelantadas se ignoran.

    Args:
        text: cuerpo del paquete (archivo .pkb).
        line_start: línea del archivo donde empieza el texto.
    Returns:
        Subprogramas en orden de aparición. Los que no cerraron se devuelven con `bounded=False`.
    """
    masked = mask_code(text)[1]
    tokens = _tokens(masked)
    spans: list[dict] = []
    stack: list[str] = []
    current: dict | None = None
    open_subs = 0
    index = 0
    while index < len(tokens):
        token, start, _ = tokens[index]
        previous = tokens[index - 1][0] if index else ""
        if token in ROUTINE_KINDS and not stack and previous != "END":
            header = _routine_header(tokens, index)
            if header and header[3] == "IS":
                name, arity, end_index, _ = header
                if current is None:
                    current = {"name": name, "kind": token, "arity": arity, "start": start}
                open_subs += 1
                after = tokens[end_index + 1][0] if end_index + 1 < len(tokens) else ""
                if after in ("LANGUAGE", "EXTERNAL"):
                    semicolon = next((k for k in range(end_index, len(tokens)) if tokens[k][0] == ";"), end_index)
                    open_subs -= 1
                    if open_subs == 0 and current:
                        spans.append({**current, "end": tokens[semicolon][2], "bounded": True})
                        current = None
                index = end_index + 1
                continue
            index = header[2] + 1 if header else index + 1
            continue
        if token == "BEGIN" or (token in ("IF", "LOOP", "CASE") and previous != "END"):
            stack.append(token)
        elif token == "END":
            following = tokens[index + 1][0] if index + 1 < len(tokens) else ""
            if following in CLOSERS:
                _pop(stack, following)
            else:
                closed = stack.pop() if stack else None
                if closed == "BEGIN" and not stack and open_subs:
                    open_subs -= 1
                    if open_subs == 0 and current:
                        semicolon = next((k for k in range(index, len(tokens)) if tokens[k][0] == ";"), index)
                        spans.append({**current, "end": tokens[semicolon][2], "bounded": True})
                        current = None
        index += 1
    if current:
        spans.append({**current, "end": len(text), "bounded": False})
    return _to_subprograms(text, masked, spans, line_start)


def _pop(stack: list[str], kind: str) -> None:
    """Cierra el bloque más reciente del tipo dado; tolera estructuras mal anidadas."""
    for position in range(len(stack) - 1, -1, -1):
        if stack[position] == kind:
            del stack[position:]
            return


def _to_subprograms(text: str, masked: str, spans: list[dict], line_start: int) -> list[Subprogram]:
    """Convierte los límites en `Subprogram`, numerando las sobrecargas."""
    seen: dict[str, int] = {}
    result: list[Subprogram] = []
    for span in spans:
        seen[span["name"]] = seen.get(span["name"], 0) + 1
        first = line_start + masked.count("\n", 0, span["start"])
        last = line_start + masked.count("\n", 0, span["end"])
        result.append(Subprogram(
            span["name"], span["kind"], seen[span["name"]], span["arity"], first, last,
            text[span["start"] : span["end"]], span["bounded"],
        ))
    return result


def standalone_routine(text: str) -> Subprogram | None:
    """Procedimiento o función suelta de un archivo `.prc` o `.fnc`; None si no se reconoce el encabezado."""
    masked = mask_code(text)[1]
    tokens = _tokens(masked)
    for index, (token, start, _) in enumerate(tokens):
        if token in ROUTINE_KINDS and index and tokens[index - 1][0] in ("REPLACE", "CREATE", "EDITIONABLE", "NONEDITIONABLE"):
            header = _routine_header(tokens, index)
            if not header:
                return None
            name = header[0].split(".")[-1]
            return Subprogram(name, token, 1, header[1], 1, text.count("\n") + 1, text[start:])
    return None


def routine_arity_matches(subprogram: Subprogram, arities: list[int]) -> bool:
    """True si la aridad de la rutina está entre las que informa el diccionario (o si no hay datos)."""
    return not arities or subprogram.arity in arities


def parse_trigger(text: str) -> TriggerInfo | None:
    """Lee el encabezado de un `CREATE TRIGGER` y separa su cuerpo; None si el texto no es un trigger."""
    masked = mask_code(text)[1]
    match = TRIGGER_RE.search(masked)
    if not match:
        return None
    timing = re.sub(r"\s+", " ", match.group(3).upper())
    timing = "COMPOUND" if timing == "FOR" else timing
    table = match.group(6).upper() if match.group(6).upper() not in ("SCHEMA", "DATABASE") or match.group(5) else None
    body_match = TRIGGER_BODY_RE.search(masked, match.end())
    body_start = body_match.start() if body_match else len(text)
    header_rest = masked[match.end() : body_start]
    events, columns = _parse_events(match.group(4))
    follows = FOLLOWS_RE.search(header_rest)
    return TriggerInfo(
        name=match.group(2).upper(),
        table=table,
        timing=timing,
        events=events,
        update_columns=columns,
        for_each_row=bool(FOR_EACH_ROW_RE.search(header_rest)),
        when=_when_clause(text, masked, match.end(), body_start),
        follows=tuple(re.split(r"\s*,\s*", follows.group(1).upper().replace(" ", ""))) if follows else (),
        body=text[body_start:],
        body_line=1 + masked.count("\n", 0, body_start),
    )


def _parse_events(raw: str) -> tuple[tuple[str, ...], tuple[str, ...]]:
    """Eventos de un trigger y columnas de `UPDATE OF`."""
    events: list[str] = []
    columns: list[str] = []
    for part in re.split(r"(?i)\bOR\b", raw):
        chunk = re.sub(r"\s+", " ", part.strip().upper())
        if not chunk:
            continue
        update_of = UPDATE_OF_RE.match(chunk)
        if update_of:
            columns += [col.strip() for col in update_of.group(1).split(",") if col.strip()]
            events.append("UPDATE")
        else:
            events.append(chunk)
    return tuple(events), tuple(columns)


def _when_clause(text: str, masked: str, start: int, end: int) -> str | None:
    """Condición de la cláusula WHEN (con paréntesis balanceados) en el encabezado de un trigger."""
    match = WHEN_RE.search(masked, start, end)
    if not match:
        return None
    depth, position = 1, match.end()
    while position < end and depth:
        depth += {"(": 1, ")": -1}.get(masked[position], 0)
        position += 1
    return re.sub(r"\s+", " ", text[match.end() : position - 1]).strip() or None


def trigger_column_facts(body: str) -> dict:
    """Columnas y condiciones de evento que usa el cuerpo de un trigger."""
    no_comments, masked = mask_code(body)
    assigned = sorted({c.upper() for c in NEW_ASSIGN_RE.findall(masked)})
    return {
        "columnas_nuevas_asignadas": assigned,
        "usa_new": sorted({c.upper() for c in NEW_REF_RE.findall(masked)}),
        "usa_old": sorted({c.upper() for c in OLD_REF_RE.findall(masked)}),
        "condiciones_evento": sorted({f.upper() for f in EVENT_FLAG_RE.findall(masked)}),
        "columnas_updating": sorted({c.upper() for c in UPDATING_COLUMN_RE.findall(no_comments)}),
        "usa_user": bool(USER_RE.search(masked) or USERENV_RE.search(no_comments)),
    }


def unit_facts(text: str, line_start: int = 1) -> UnitFacts:
    """Transacciones, errores, secuencias, enlaces y paquetes de sistema de un texto PL/SQL."""
    no_comments, masked = mask_code(text)
    facts = UnitFacts(autonomous=bool(AUTONOMOUS_RE.search(masked)))
    for match in DB_TRANSACTION_RE.finditer(masked):
        facts.transactions.append(_transaction(match, masked, line_start))
    for match in ERROR_RE.finditer(no_comments):
        message = (match.group(2) or "").strip("'").replace("''", "'")
        facts.errors.append({
            "codigo": int(match.group(1).replace(" ", "")), "mensaje": message,
            "linea": line_start + no_comments.count("\n", 0, match.start()),
        })
    facts.sequences = sorted({f"{s.upper()}.{k.upper()}" for s, k in SEQUENCE_RE.findall(masked)})
    facts.db_links = sorted({link.upper() for link in DB_LINK_RE.findall(masked)})
    facts.system_packages = sorted({p.upper() for p in SYSTEM_PACKAGE_RE.findall(masked)})
    return facts


def _transaction(match: re.Match[str], masked: str, line_start: int) -> dict:
    """Una sentencia COMMIT, ROLLBACK o SAVEPOINT con su tipo y línea."""
    word = match.group(1).upper()
    rest = re.sub(r"\s+", " ", (match.group(2) or "").strip().upper())
    kind = "ROLLBACK_PARCIAL" if word == "ROLLBACK" and rest.startswith("TO") else word
    return {"tipo": kind, "linea": line_start + masked.count("\n", 0, match.start())}


def dependencies_header(text: str) -> list[tuple[str, str]]:
    """Objetos del encabezado `-- Dependencies:` que traen los archivos del repositorio, como (nombre, tipo)."""
    found: list[tuple[str, str]] = []
    reading = False
    for line in text.splitlines()[:300]:
        if "Dependencies:" in line:
            reading = True
            continue
        if not reading:
            continue
        match = DEPENDENCY_LINE_RE.match(line.strip())
        if match:
            found.append((match.group(1).upper(), match.group(2)))
        elif not line.strip().startswith("--"):
            break
    return found


def is_wrapped(text: str) -> bool:
    """True si el código fuente está cifrado (`WRAPPED`)."""
    return bool(WRAPPED_RE.search(text[:2000]))
