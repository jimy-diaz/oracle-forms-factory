"""Utilidades de markdown compartidas por las fases de documentación."""


def cell(value: object) -> str:
    """Escapa un valor para una celda de tabla."""
    if isinstance(value, (list, tuple, set, frozenset)):
        value = ", ".join(str(item) for item in value)
    return str(value if value not in (None, "") else "-").replace("|", "\\|").replace("\n", " ")


def table(columns: tuple[str, ...], rows: list[list[object]]) -> str:
    """Tabla markdown con las celdas escapadas.

    Args:
        columns: encabezados.
        rows: filas; cada una con tantos valores como encabezados.
    Returns:
        Texto de la tabla; si no hay filas, solo el encabezado.
    """
    header = "| " + " | ".join(columns) + " |\n|" + "---|" * len(columns)
    body = ["| " + " | ".join(cell(value) for value in row) + " |" for row in rows]
    return "\n".join([header, *body])
