"""Recorte de secciones de la documentación funcional de una forma (markdown por encabezados)."""
import re

HEADING_RE = re.compile(r"^(#{1,6}) ")
CATALOG_HEADING = "# PARTE 3"


def section_from(lines: list[str], start: int) -> str:
    """Devuelve la sección que inicia en 'start' hasta el siguiente encabezado de igual o mayor nivel.

    Args:
        lines: líneas del documento.
        start: índice (base 0) del encabezado que abre la sección.
    Returns:
        El texto de la sección, precedido de un comentario con sus líneas (base 1) en el documento.
    """
    end = section_end(lines, start)
    header = f"<!-- doc L{start + 1}-L{end} -->"
    return header + "\n" + "\n".join(lines[start:end])


def section_end(lines: list[str], start: int) -> int:
    """Índice (exclusivo) donde termina la sección que inicia en 'start'."""
    if lines[start].startswith(CATALOG_HEADING):
        return len(lines)
    level = len(HEADING_RE.match(lines[start]).group(1))
    for idx in range(start + 1, len(lines)):
        heading = HEADING_RE.match(lines[idx])
        if heading and len(heading.group(1)) <= level:
            return idx
    return len(lines)
