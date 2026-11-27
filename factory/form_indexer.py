"""Indexa un archivo .fmt de Oracle Forms en unidades de código (triggers y program units)."""
import re
from dataclasses import dataclass
from pathlib import Path

DELIMITER_RE = re.compile(r"^\s+-{10}\s*$")
NAME_RE = re.compile(r"^( +)[*^o] Name\s{2,}(\S.*?)\s*$")
TEXT_RE = re.compile(r"^( +)[*^o] (Trigger Text|Program Unit Text)\s*$")
UNIT_TYPE_RE = re.compile(r"^\s+[*^o] Program Unit Type\s{2,}(\S.*?)\s*$")
SECTION_RE = re.compile(r"^ \* (.+?)\s{2,}(.*)$")
SUB_RE = re.compile(r"^   [*^o] (Items|Triggers|Relations)\s*$")

KIND_FORM_TRIGGER = "form_trigger"
KIND_BLOCK_TRIGGER = "block_trigger"
KIND_ITEM_TRIGGER = "item_trigger"
KIND_PROGRAM_UNIT = "program_unit"


@dataclass(frozen=True)
class Unit:
    """Unidad de código PL/SQL extraída de la forma.

    Attributes:
        kind: form_trigger | block_trigger | item_trigger | program_unit.
        name: nombre del trigger o program unit.
        block: bloque al que pertenece (None si es de nivel forma).
        item: item al que pertenece (solo item_trigger).
        unit_type: Procedure/Function/Package Spec/Package Body (solo program_unit).
        line_start: línea (1-based) donde empieza el cuerpo.
        line_end: línea (1-based) donde termina el cuerpo.
        body: texto PL/SQL.
    """

    kind: str
    name: str
    block: str | None
    item: str | None
    unit_type: str | None
    line_start: int
    line_end: int
    body: str

    @property
    def label(self) -> str:
        """Etiqueta legible, p.ej. 'WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO)'."""
        scope = ".".join(part for part in (self.block, self.item) if part)
        return f"{self.name} ({scope})" if scope else self.name


class _ParserState:
    """Estado mutable del recorrido línea a línea del .fmt."""

    def __init__(self) -> None:
        self.section = ""
        self.sub = ""
        self.block: str | None = None
        self.item: str | None = None
        self.last_name: tuple[int, str] | None = None


def index_fmt(fmt_path: Path) -> list[Unit]:
    """Recorre el .fmt y devuelve todas las unidades de código encontradas.

    Args:
        fmt_path: ruta del archivo .fmt limpio.
    Returns:
        Lista de unidades en el orden en que aparecen en el archivo.
    """
    lines = fmt_path.read_text(encoding="utf-8", errors="replace").splitlines()
    state = _ParserState()
    units: list[Unit] = []
    for idx, line in enumerate(lines):
        _track_structure(state, line)
        text_match = TEXT_RE.match(line)
        if text_match and state.last_name:
            units.append(_build_unit(state, lines, idx, len(text_match.group(1))))
    return units


def _track_structure(state: _ParserState, line: str) -> None:
    """Actualiza sección, bloque e item actuales según la línea leída."""
    section = SECTION_RE.match(line)
    if section and not section.group(2).strip():
        state.section, state.sub = section.group(1).strip(), ""
        return
    sub = SUB_RE.match(line)
    if sub:
        state.sub = sub.group(1)
        return
    name = NAME_RE.match(line)
    if not name:
        return
    indent, value = len(name.group(1)), name.group(2)
    state.last_name = (indent, value)
    if state.section == "Blocks" and indent == 3:
        state.block, state.item, state.sub = value, None, ""
    elif state.section == "Blocks" and indent == 5 and state.sub == "Items":
        state.item = value


def _build_unit(state: _ParserState, lines: list[str], text_idx: int, indent: int) -> Unit:
    """Construye la unidad cuyo texto comienza después de la línea text_idx."""
    kind = _resolve_kind(state, indent)
    body_start = text_idx + 1
    body_end, unit_type = _find_body_end(lines, body_start)
    body = "\n".join(lines[body_start:body_end]).strip("\n")
    return Unit(
        kind=kind,
        name=state.last_name[1],
        block=state.block if kind in (KIND_BLOCK_TRIGGER, KIND_ITEM_TRIGGER) else None,
        item=state.item if kind == KIND_ITEM_TRIGGER else None,
        unit_type=unit_type,
        line_start=body_start + 1,
        line_end=body_end,
        body=body,
    )


def _resolve_kind(state: _ParserState, indent: int) -> str:
    """Determina el tipo de unidad según la sección y la indentación del nombre."""
    if state.section == "Program Units":
        return KIND_PROGRAM_UNIT
    if state.section == "Blocks":
        return KIND_ITEM_TRIGGER if indent >= 7 else KIND_BLOCK_TRIGGER
    return KIND_FORM_TRIGGER


def _find_body_end(lines: list[str], start: int) -> tuple[int, str | None]:
    """Busca el fin del cuerpo: delimitador '----------' o línea 'Program Unit Type'."""
    for idx in range(start, len(lines)):
        unit_type = UNIT_TYPE_RE.match(lines[idx])
        if unit_type:
            return idx, unit_type.group(1)
        if DELIMITER_RE.match(lines[idx]):
            return idx, None
    return len(lines), None
