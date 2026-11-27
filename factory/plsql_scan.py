"""Análisis léxico mínimo de PL/SQL para verificar la salida de los agentes (sin compilar)."""
import re
from dataclasses import dataclass

DEFINITION_RE = re.compile(r"(?im)^\s*(?:PROCEDURE|FUNCTION)\s+([A-Z][A-Z0-9_$]*)")
RN_TAG_RE = re.compile(r"RN-[A-Z0-9]+(?:-[A-Z0-9]+)*")


@dataclass(frozen=True)
class Definition:
    """Procedimiento o función encontrado en un texto PL/SQL.

    Attributes:
        name: nombre en mayúsculas.
        start: posición donde empieza la definición.
        span_start: posición donde empieza su bloque (incluye el comentario previo).
        end: posición después de su 'END <nombre>;' o -1 si no está cerrado.
    """

    name: str
    start: int
    span_start: int
    end: int


def find_definitions(text: str) -> list[Definition]:
    """Devuelve las definiciones en orden de aparición, con su bloque y cierre."""
    definitions: list[Definition] = []
    previous_end = 0
    for match in DEFINITION_RE.finditer(text):
        name = match.group(1).upper()
        end = _find_end(text, name, match.end())
        definitions.append(Definition(name, match.start(), previous_end, end))
        if end != -1:
            previous_end = end
    return definitions


def _find_end(text: str, name: str, from_pos: int) -> int:
    """Posición posterior a 'END <name>;' o -1 si no existe."""
    closing = re.compile(rf"(?i)\bEND\s+{re.escape(name)}\s*;")
    match = closing.search(text, from_pos)
    return match.end() if match else -1


def block_text(text: str, definition: Definition) -> str:
    """Texto completo del bloque de una definición (comentario previo incluido)."""
    end = definition.end if definition.end != -1 else len(text)
    return text[definition.span_start : end]


def rn_tags(text: str) -> set[str]:
    """Etiquetas RN-xx presentes en un texto."""
    return set(RN_TAG_RE.findall(text))


STATEMENT_START_RE = re.compile(
    r"(?:;|\bBEGIN|\bTHEN|\bELSE|\bLOOP|\bIS|\bAS|\bEXCEPTION|\bFOR \w+ IN \() (SELECT|INSERT|UPDATE|DELETE|MERGE)\b"
)


def count_sql_statements(code_without_comments_or_strings: str) -> int:
    """Cuenta sentencias SQL de nivel superior (no subconsultas) en un bloque PL/SQL.

    Una sentencia es SELECT, INSERT, UPDATE, DELETE o MERGE que inicia una instrucción o el cursor de un FOR.
    El texto debe venir sin comentarios ni literales de cadena.
    """
    normalized = re.sub(r"\s+", " ", code_without_comments_or_strings.upper())
    normalized = re.sub(r"WHEN (?:NOT )?MATCHED THEN", "WHEN MATCHED", normalized)
    return len(STATEMENT_START_RE.findall(normalized))
