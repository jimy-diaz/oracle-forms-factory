"""Lectura de las tablas de la documentación de la forma que describen qué campos persiste cada novedad."""
import re

EDITABLE_MARK = "✏"
BLOCK_HEADING_RE = re.compile(r"^#{3,5}\s+Campos del Bloque\s+(\w+)\s*$")
BLOCK_TABLES_HEADING_RE = re.compile(r"^#{3,5}\s+1\.2\.1\b")


def _cells(line: str) -> list[str]:
    """Celdas de una fila de tabla markdown."""
    return [cell.strip() for cell in line.strip().strip("|").split("|")]


def _table_rows(lines: list[str], start: int) -> list[list[str]]:
    """Filas (sin la línea separadora) de la tabla que empieza en la línea 'start'."""
    rows: list[list[str]] = []
    for line in lines[start:]:
        if not line.strip().startswith("|"):
            break
        if not set(line.strip()) <= set("|-: "):
            rows.append(_cells(line))
    return rows


def _next_table_start(lines: list[str], from_index: int) -> int | None:
    """Índice de la primera línea de tabla posterior a 'from_index'."""
    return next((i for i in range(from_index, len(lines)) if lines[i].strip().startswith("|")), None)


def updatable_base_tables(doc_text: str) -> dict[str, str]:
    """Mapa bloque -> tabla base para los bloques que permiten UPDATE (sección 1.2.1)."""
    lines = doc_text.splitlines()
    heading = next((i for i, line in enumerate(lines) if BLOCK_TABLES_HEADING_RE.match(line)), None)
    start = _next_table_start(lines, heading) if heading is not None else None
    if start is None:
        return {}
    result: dict[str, str] = {}
    for row in _table_rows(lines, start)[1:]:
        permissions = row[2].upper() if len(row) > 2 else ""
        if re.search(r"(?<!NO )\bUPD\b", permissions):
            result[row[0].upper()] = row[1].upper()
    return result


def editable_database_columns(doc_text: str, novedades: tuple[str, ...]) -> dict[str, dict[str, set[str]]]:
    """Columnas que la forma deja editar para las novedades dadas, agrupadas por tabla.

    Un campo cuenta como columna persistida si su nombre empieza con el nombre del bloque seguido de '_'
    (p.ej. ses_cnon_arrndmnto en el bloque SES); los campos temporales (TMP_, LIQ_) no se persisten.

    Returns:
        Mapa tabla -> {columna: novedades en las que es editable}.
    """
    lines = doc_text.splitlines()
    base_tables = updatable_base_tables(doc_text)
    result: dict[str, dict[str, set[str]]] = {}
    for index, line in enumerate(lines):
        heading = BLOCK_HEADING_RE.match(line)
        start = _next_table_start(lines, index) if heading else None
        block = heading.group(1).upper() if heading else ""
        if start is None or block not in base_tables:
            continue
        rows = _table_rows(lines, start)
        columns = _novedad_columns(rows[0])
        for row in rows[1:]:
            field = row[0].upper()
            if not field.startswith(f"{block}_"):
                continue
            editable = {code for code in novedades if code in columns and EDITABLE_MARK in row[columns[code]]}
            if editable:
                result.setdefault(base_tables[block], {}).setdefault(field, set()).update(editable)
    return result


def _novedad_columns(header: list[str]) -> dict[str, int]:
    """Mapa código de novedad -> índice de columna (una columna puede agrupar varios códigos con '/')."""
    mapping: dict[str, int] = {}
    for position, cell in enumerate(header[1:], start=1):
        for code in re.split(r"[/,\s]+", cell.upper()):
            if code:
                mapping[code] = position
    return mapping
