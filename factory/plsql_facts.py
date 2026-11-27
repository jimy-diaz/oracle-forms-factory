"""Hechos de PL/SQL que se obtienen por análisis léxico (sin LLM): DML, lecturas, enmascarado de comentarios y cadenas.

Lo comparten el escaneo de la forma (`form_db_scan`) y el de objetos de base de datos (`objects_phase`).
"""
import re
from dataclasses import dataclass

NAME = r"([A-Z][A-Z0-9_$#.]*)"
INSERT_RE = re.compile(rf"(?i)\bINSERT\s+INTO\s+{NAME}")
UPDATE_RE = re.compile(rf"(?i)\bUPDATE\s+{NAME}\s+(?:[A-Z]\w*\s+)?SET\b")
DELETE_RE = re.compile(rf"(?i)\bDELETE\s+(?:FROM\s+)?{NAME}")
MERGE_RE = re.compile(rf"(?i)\bMERGE\s+INTO\s+{NAME}")
READ_RE = re.compile(rf"(?i)\b(?:FROM|JOIN)\s+{NAME}")
WRITE_PATTERNS = (("INSERT", INSERT_RE), ("UPDATE", UPDATE_RE), ("DELETE", DELETE_RE), ("MERGE", MERGE_RE))
DYNAMIC_RE = re.compile(r"(?i)\b(EXECUTE\s+IMMEDIATE|FORMS_DDL|DBMS_SQL\.\w+)")
EXTERNAL_CALL_RE = re.compile(r"(?<![:\w.])([A-Z][A-Z0-9_$]{2,})\.([A-Z][A-Z0-9_$]{2,})\s*\(")
NOT_PACKAGES = frozenset({
    "SYSTEM", "GLOBAL", "PARAMETER", "SQL", "DBMS_OUTPUT", "TEXT_IO", "FND", "CONTROL", "FORMS_DDL", "TOOL_ENV",
    "DBMS_SQL", "STANDARD", "SYSDATE",
})
NOT_TABLES = frozenset({"DUAL", "TABLE", "SET", "SELECT", "THE", "LOOP", "DELETE", "UPDATE", "INSERT", "WHERE", "ONLY"})
STRIP_RE = re.compile(r"--[^\n]*|/\*.*?\*/", re.DOTALL)
STRING_RE = re.compile(r"'(?:[^']|'')*'")
SNIPPET_LENGTH = 110


@dataclass(frozen=True)
class DbOperation:
    """Sentencia SQL o builtin de transacción encontrada en una unidad.

    Attributes:
        operation: INSERT, UPDATE, DELETE, MERGE o SELECT.
        table: tabla afectada (sin esquema).
        line: línea aproximada del archivo de origen.
        snippet: inicio de la sentencia, en una línea.
    """

    operation: str
    table: str
    line: int
    snippet: str


def _blank(match: re.Match[str]) -> str:
    """Reemplaza un fragmento por espacios, conservando los saltos de línea."""
    return re.sub(r"[^\n]", " ", match.group())


def mask_text(text: str) -> tuple[str, str]:
    """Devuelve (sin comentarios, sin comentarios ni literales) conservando posiciones y saltos de línea."""
    without_comments = STRIP_RE.sub(_blank, text)
    return without_comments, STRING_RE.sub(_blank, without_comments)


CODE_TOKEN_RE = re.compile(
    r"(?P<comment>--[^\n]*|/\*.*?\*/)"
    r"|(?P<string>[nN]?[qQ]'(?:\[.*?\]|\{.*?\}|\(.*?\)|<.*?>|(?P<d>[^\s\[{(<]).*?(?P=d))'|[nN]?'(?:[^']|'')*')",
    re.DOTALL,
)


def mask_code(text: str) -> tuple[str, str]:
    """Como `mask_text`, pero en una sola pasada y con soporte de literales `q'[...]'`.

    Evita que `--` o `/*` dentro de una cadena se tomen como comentario y que un apóstrofo dentro de `q'[...]'`
    desbalancee el resto del texto. Es el enmascarado que usa el análisis de objetos de base de datos.

    Returns:
        (sin comentarios, sin comentarios ni literales), con las mismas posiciones y saltos de línea que el original.
    """
    no_comments: list[str] = []
    masked: list[str] = []
    position = 0
    for match in CODE_TOKEN_RE.finditer(text):
        gap = text[position : match.start()]
        blank = re.sub(r"[^\n]", " ", match.group())
        no_comments.append(gap + (blank if match.lastgroup == "comment" else match.group()))
        masked.append(gap + blank)
        position = match.end()
    tail = text[position:]
    return "".join(no_comments) + tail, "".join(masked) + tail


def line_of(line_start: int, text: str, position: int) -> int:
    """Línea aproximada del archivo de origen de una posición dentro de un texto que empieza en 'line_start'."""
    return line_start + text.count("\n", 0, position)


def snippet(original: str, start: int) -> str:
    """Primeros caracteres de la sentencia que empieza en 'start', en una línea."""
    end = original.find(";", start)
    chunk = original[start : end if end != -1 else start + SNIPPET_LENGTH]
    return re.sub(r"\s+", " ", chunk).strip()[:SNIPPET_LENGTH]


def table_name(raw: str) -> str:
    """Nombre de tabla sin esquema, en mayúsculas."""
    return raw.upper().split(".")[-1]


def scan_operations(line_start: int, no_comments: str, masked: str) -> list[DbOperation]:
    """Sentencias de escritura y lecturas (FROM/JOIN) de un texto PL/SQL, ordenadas por línea.

    Args:
        line_start: línea del archivo donde empieza el texto.
        no_comments: texto sin comentarios (con literales, para los fragmentos).
        masked: texto sin comentarios ni literales (para buscar).
    """
    found: list[DbOperation] = []
    for operation, pattern in WRITE_PATTERNS:
        for match in pattern.finditer(masked):
            table = table_name(match.group(1))
            if table not in NOT_TABLES:
                found.append(DbOperation(operation, table, line_of(line_start, masked, match.start()), snippet(no_comments, match.start())))
    for match in READ_RE.finditer(masked):
        table = table_name(match.group(1))
        if table not in NOT_TABLES and not masked[: match.start()].rstrip().upper().endswith("DELETE"):
            found.append(DbOperation("SELECT", table, line_of(line_start, masked, match.start()), snippet(no_comments, match.start())))
    return sorted(found, key=lambda op: op.line)
