"""Recorte del código de la forma que se incluye en los briefs de sección (`generate`).

Antes se incluía la unidad completa (trigger o program unit) de cada línea citada por una regla; una sola cita en una
unidad de 600 líneas metía las 600. Aquí:

- Una unidad corta (hasta `SHORT_UNIT_LINES` líneas) se incluye completa, igual que antes.
- De una unidad larga se incluyen su cabecera (declaración y variables, hasta el primer `BEGIN`, con tope) y, por cada
  regla que la cita, sus líneas con `MARGIN` líneas antes y después:
  - si la regla cita un rango acotado (`fmt:L120-L135`), ese rango;
  - si cita la unidad entera (pasa cuando el extractor no acotó), las líneas donde aparecen los identificadores de su
    condición o el texto de su mensaje (anclas). Si no se encuentra ningún ancla, la unidad va completa.
- Los tramos que se tocan se unen y lo omitido se marca con `-- ... (N líneas omitidas: sources/pack/<archivo>)` para que
  el agente sepa dónde leer si lo necesita.

Las citas son números de línea del `.fmt`; el archivo de `sources/pack` no conserva las líneas vacías, así que cada línea
del pack se mapea a la del `.fmt` comparando su contenido en orden. Si no se puede (falta el `.fmt` o no coincide), la
unidad va completa.

El modo se elige con `SAI_BRIEF_CODIGO` (`completo` por defecto, `compacto`). Cambiarlo cambia el brief y, por la caché,
regenera las secciones la próxima vez que se ejecute `generate`.
"""
import os
import re
from dataclasses import dataclass, field
from pathlib import Path

SHORT_UNIT_LINES = 80
MARGIN = 15
HEADER_MAX_LINES = 40
WHOLE_UNIT_SHARE = 0.9          # una cita que cubre el 90 % de la unidad se trata como "la unidad entera"
COMMON_TOKEN_SHARE = 0.25       # un identificador que aparece en más del 25 % de las líneas no sirve de ancla
MESSAGE_ANCHOR_CHARS = 25
MODE_ENV = "SAI_BRIEF_CODIGO"
MODES = ("completo", "compacto")
BEGIN_RE = re.compile(r"^\s*BEGIN\b", re.IGNORECASE)
IDENTIFIER_RE = re.compile(r"[A-Z][A-Z0-9_$#]{4,}")
NOISE = frozenset({"PROPERTY_TRUE", "PROPERTY_FALSE", "ENABLED", "NOT", "NULL", "THEN", "ELSE", "BEGIN", "WHERE", "SELECT",
                   "FROM", "INSERT", "UPDATE", "DELETE", "VALUES", "RETURN", "MOSTRAR_MENSAJE", "PARAMETER", "GLOBAL",
                   "SYSDATE", "EXCEPTION", "OTHERS", "NO_DATA_FOUND", "TRUE", "FALSE", "COUNT", "TO_CHAR", "TO_DATE",
                   "TRUNC", "SUBSTR"})


@dataclass(frozen=True)
class Citation:
    """Una cita de una regla sobre el `.fmt`, con las anclas para ubicarla si abarca la unidad entera."""

    start: int
    end: int
    tokens: frozenset[str] = field(default_factory=frozenset)
    message: str = ""


@dataclass(frozen=True)
class Snippet:
    """Código de una unidad listo para el brief, con lo que se incluyó."""

    label: str
    text: str
    lines_total: int
    lines_kept: int
    complete: bool


def brief_mode() -> str:
    """Modo del recorte según la variable de entorno; un valor desconocido se rechaza."""
    mode = (os.environ.get(MODE_ENV) or "completo").strip().lower()
    if mode not in MODES:
        raise ValueError(f"{MODE_ENV} debe ser uno de {MODES}, no {mode!r}")
    return mode


def rule_citations(rule: dict, ranges: list[tuple[int, int]]) -> list[Citation]:
    """Citas de una regla con sus anclas: identificadores de la condición y el comienzo del mensaje."""
    text = f"{rule.get('condicion') or ''} {rule.get('regla_api') or ''}".upper()
    tokens = frozenset(t for t in IDENTIFIER_RE.findall(text) if t not in NOISE)
    message = re.sub(r"\s+", " ", str(rule.get("mensaje") or "")).strip()[:MESSAGE_ANCHOR_CHARS].upper()
    return [Citation(start, end, tokens, message) for start, end in ranges]


def map_to_fmt(code_lines: list[str], fmt_lines: list[str], start: int, end: int) -> list[int] | None:
    """Línea del `.fmt` (1-based) de cada línea de código del pack, comparando contenido en orden dentro del rango.

    Returns:
        Una línea del `.fmt` por cada línea de código, o None si alguna no se encuentra (no se recorta esa unidad).
    """
    mapping: list[int] = []
    cursor = max(start - 1, 0)
    limit = min(end + 2, len(fmt_lines))  # tolera el corrimiento de una o dos líneas del rango registrado
    for line in code_lines:
        wanted = line.strip()
        while cursor < limit and fmt_lines[cursor].strip() != wanted:
            cursor += 1
        if cursor >= limit:
            return None
        mapping.append(cursor + 1)
        cursor += 1
    return mapping


def _header_length(code_lines: list[str]) -> int:
    """Líneas de la cabecera de la unidad: hasta el primer BEGIN incluido, con tope."""
    for index, line in enumerate(code_lines[:HEADER_MAX_LINES]):
        if BEGIN_RE.match(line):
            return index + 1
    return min(len(code_lines), 5)


def _anchor_hits(code_lines: list[str], citation: Citation) -> list[int] | None:
    """Líneas de la unidad que contienen un ancla de la cita; None si la cita no tiene anclas útiles o no aparecen."""
    upper = [line.upper() for line in code_lines]
    limit = COMMON_TOKEN_SHARE * len(code_lines)
    useful = [t for t in citation.tokens if 0 < sum(1 for line in upper if t in line) <= limit]
    hits = [i for i, line in enumerate(upper) if any(t in line for t in useful)]
    if citation.message:
        hits += [i for i, line in enumerate(upper) if citation.message in re.sub(r"\s+", " ", line)]
    return sorted(set(hits)) or None


def kept_lines(code_lines: list[str], fmt_lines_of_code: list[int], citations: list[Citation]) -> set[int] | None:
    """Índices de las líneas a conservar, o None si alguna cita no se puede ubicar (la unidad va completa)."""
    keep = set(range(_header_length(code_lines)))
    first, last = fmt_lines_of_code[0], fmt_lines_of_code[-1]
    for citation in citations:
        covered = min(citation.end, last) - max(citation.start, first) + 1
        if covered >= WHOLE_UNIT_SHARE * (last - first + 1):
            hits = _anchor_hits(code_lines, citation)
            if hits is None:
                return None
        else:
            hits = [i for i, line in enumerate(fmt_lines_of_code) if citation.start <= line <= citation.end]
        for hit in hits:
            keep.update(range(max(0, hit - MARGIN), min(len(code_lines), hit + MARGIN + 1)))
    return keep


def render_kept(code_lines: list[str], keep: set[int], file_name: str) -> str:
    """Texto de las líneas conservadas, con un marcador por cada tramo omitido."""
    out, gap = [], 0
    for index, line in enumerate(code_lines):
        if index in keep:
            if gap:
                out.append(f"-- ... ({gap} líneas omitidas: sources/pack/{file_name})")
                gap = 0
            out.append(line)
        else:
            gap += 1
    if gap:
        out.append(f"-- ... ({gap} líneas omitidas: sources/pack/{file_name})")
    return "\n".join(out)


def build_snippet(label: str, text: str, file_name: str, unit_range: tuple[int, int], citations: list[Citation],
                  fmt_lines: list[str] | None, mode: str) -> Snippet:
    """Snippet de una unidad: completa si es corta, si el modo es `completo` o si no se puede recortar con seguridad."""
    header, *code_lines = text.splitlines()
    total = len(code_lines)
    if mode == "completo" or total <= SHORT_UNIT_LINES or not fmt_lines:
        return Snippet(label, text, total, total, True)
    mapping = map_to_fmt(code_lines, fmt_lines, *unit_range)
    keep = kept_lines(code_lines, mapping, citations) if mapping else None
    if keep is None or len(keep) >= total:
        return Snippet(label, text, total, total, True)
    return Snippet(label, f"{header}\n{render_kept(code_lines, keep, file_name)}", total, len(keep), False)


def read_fmt_lines(path: Path) -> list[str] | None:
    """Líneas del `.fmt` limpio de la forma; None si no existe."""
    return path.read_text(encoding="utf-8", errors="replace").splitlines() if path.is_file() else None
