"""Ensamblado del cuerpo: sube al inicio las declaraciones de nivel de paquete que las secciones 2 a 7 dejan sueltas.

En PL/SQL las constantes y variables de un cuerpo de paquete deben declararse antes del primer procedimiento o función.
Cada sección se genera por separado y a veces declara constantes propias entre sus procedimientos; al unirlas, esas
declaraciones quedan después de código y el cuerpo no compila (PLS-00103). Aquí se mueven, sin tocar nada más, al final
de las declaraciones de la sección 1 (justo antes de su primer procedimiento). Una declaración repetida con el mismo
texto se deja una sola vez; si el texto cambia, gana la primera y se avisa.
"""
import re
import warnings

from factory.plsql_scan import Definition, find_definitions

FIRST_SECTION = 1
DECLARATION_RE = re.compile(r"^  ([A-Z][A-Z0-9_]*)\s+(?:CONSTANT\s+)?[A-Za-z][A-Za-z0-9_().,%' ]*(?::=.*)?;\s*(?:--.*)?$")
NOT_DECLARATIONS = ("END", "RETURN", "PRAGMA", "NULL", "EXIT", "RAISE", "COMMIT", "ROLLBACK", "TYPE", "SUBTYPE", "CURSOR")
COMMENT_LINE_RE = re.compile(r"^  --")


def _line_starts(lines: list[str]) -> list[int]:
    """Posición del primer carácter de cada línea dentro del texto unido con saltos de línea."""
    starts, position = [], 0
    for line in lines:
        starts.append(position)
        position += len(line) + 1
    return starts


def _inside(definitions: list[Definition], position: int, text_length: int) -> bool:
    """True si la posición cae dentro de una definición (de su inicio a su cierre)."""
    return any(d.start <= position <= (d.end if d.end != -1 else text_length) for d in definitions)


def declaration_lines(text: str) -> list[int]:
    """Índices (desde 0) de las líneas que declaran una constante o variable fuera de todo procedimiento."""
    lines = text.split("\n")
    definitions = find_definitions(text)
    starts = _line_starts(lines)
    return [
        index for index, line in enumerate(lines)
        if (match := DECLARATION_RE.match(line)) and match.group(1) not in NOT_DECLARATIONS
        and not _inside(definitions, starts[index], len(text))
    ]


def late_declarations(text: str) -> list[str]:
    """Nombres declarados después del primer procedimiento o función de un cuerpo (no compilan en Oracle)."""
    definitions = find_definitions(text)
    if not definitions:
        return []
    lines = text.split("\n")
    first_line = text.count("\n", 0, definitions[0].start)
    return [DECLARATION_RE.match(lines[index]).group(1) for index in declaration_lines(text) if index > first_line]


def _blocks(lines: list[str], indexes: list[int]) -> list[tuple[int, int]]:
    """Grupos contiguos de declaraciones con los comentarios `--` que los preceden, como (inicio, fin) de líneas."""
    wanted = set(indexes)
    blocks: list[tuple[int, int]] = []
    for index in sorted(wanted):
        start = index
        while start > 0 and COMMENT_LINE_RE.match(lines[start - 1]):
            start -= 1
        if blocks and start <= blocks[-1][1] + 1:
            blocks[-1] = (blocks[-1][0], index)
        else:
            blocks.append((start, index))
    return blocks


def extract_declarations(text: str) -> tuple[str, list[str]]:
    """Quita de una sección sus declaraciones de nivel de paquete y las devuelve como líneas.

    Args:
        text: contenido de una sección (2 a 7).

    Returns:
        La sección sin esas declaraciones y las líneas quitadas (comentarios incluidos), en orden.
    """
    lines = text.split("\n")
    blocks = _blocks(lines, declaration_lines(text))
    removed: list[str] = []
    drop: set[int] = set()
    for start, end in blocks:
        removed += lines[start:end + 1] + [""]
        drop.update(range(start, end + 1))
        if end + 1 < len(lines) and lines[end + 1] == "":
            drop.add(end + 1)
    return "\n".join(line for index, line in enumerate(lines) if index not in drop), removed


def _identifier(line: str) -> str | None:
    """Nombre que declara una línea, o None si no es una declaración."""
    match = DECLARATION_RE.match(line)
    return match.group(1) if match else None


def _deduplicate(lines: list[str], known: dict[str, str]) -> list[str]:
    """Quita las declaraciones ya conocidas; avisa si repiten el nombre con otro texto."""
    kept = []
    for line in lines:
        name = _identifier(line)
        if name is None:
            kept.append(line)
        elif name not in known:
            known[name] = " ".join(line.split())
            kept.append(line)
        elif known[name] != " ".join(line.split()):
            warnings.warn(f"Declaración repetida con otro texto, se conserva la primera: {name}", stacklevel=2)
    return kept


def _insertion_line(text: str) -> int:
    """Línea (desde 0) de la sección 1 donde empiezan las definiciones, con su comentario previo."""
    definitions = find_definitions(text)
    if not definitions:
        return len(text.split("\n"))
    return text.count("\n", 0, definitions[0].span_start)


def hoist_declarations(sections: dict[int, str]) -> dict[int, str]:
    """Mueve las declaraciones sueltas de las secciones 2 a 7 al final de las declaraciones de la sección 1.

    Args:
        sections: número de sección -> texto.

    Returns:
        Las mismas secciones, con las declaraciones movidas.
    """
    result = dict(sections)
    first = result[FIRST_SECTION]
    first_lines = first.split("\n")
    known = {_identifier(first_lines[i]): " ".join(first_lines[i].split()) for i in declaration_lines(first)}
    moved: list[str] = []
    for number in sorted(n for n in result if n != FIRST_SECTION):
        result[number], removed = extract_declarations(result[number])
        moved += _deduplicate(removed, known)
    if any(line.strip() for line in moved):
        lines = first.split("\n")
        at = _insertion_line(first)
        result[FIRST_SECTION] = "\n".join(lines[:at] + moved + lines[at:])
    return result
