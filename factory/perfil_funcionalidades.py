"""Perfil 'funcionalidades': el alcance son ids F<n> de la documentación y la extracción se parte por grupos."""
import re
from pathlib import Path

from factory.config import RunParams
from factory.doc_sections import HEADING_RE, section_end, section_from

FUNCTIONALITY_HEADING_RE = re.compile(r"^### (F\d+)\. ")
FUNCTIONALITY_REFERENCE_HEADING_RE = re.compile(r"^### .*?\b(F\d+(?:\s*,\s*F\d+)*)\)\s*$")
CATALOG_RN_ROW_RE = re.compile(r"(?m)^\|\s*(RN-\d+)\s*\|")
CATALOG_HEADING_RE = re.compile(r"^### 3\.1 ")
FUNCTIONALITY_ID_RE = re.compile(r"F\d+")
CATALOG_TABLE_HEADER = (
    "| ID | Categoría | Descripción | Condición PL/SQL | Mensaje de error | Trigger / Unidad origen | Func. |\n"
    "|----|-----------|-------------|------------------|------------------|-------------------------|-------|"
)
CATALOG_ROW_DESCRIPTION_RE = re.compile(r"^\|\s*RN-0*(\d+)\s*\|[^|]*\|\s*([^|]*?)\s*\|")
COMMON_HEADINGS = (
    r"^### 1\.1 ",
    r"^### 1\.3 ",
    r"^### 3\.3 ",
    r"^### 3\.4 ",
    r"^### 3\.6 ",
    r"^## APÉNDICE C",
    r"^## Observaciones consolidadas",
    r"^## Hallazgos e inconsistencias",
)
# Tope de líneas de documentación por llamada del extractor; agrupa funcionalidades contiguas sin pasarlo.
MAX_LINES_PER_GROUP = 1200
COMMON_EXCERPT = "doc_excerpt.md"


def group_excerpt_name(position: int) -> str:
    """Nombre del archivo con la documentación del grupo número 'position' (base 1)."""
    return f"doc_grupo_{position}.md"


def group_catalog_name(position: int) -> str:
    """Nombre del archivo con las filas del catálogo RN (sección 3.1) que le corresponden al grupo."""
    return f"catalogo_grupo_{position}.md"


def catalog_rows(lines: list[str]) -> list[tuple[str, list[str]]]:
    """Filas del catálogo general (sección 3.1) como (texto de la fila, funcionalidades de su última celda)."""
    start = next((i for i, line in enumerate(lines) if CATALOG_HEADING_RE.match(line)), None)
    if start is None:
        return []
    rows = []
    for line in lines[start : section_end(lines, start)]:
        if CATALOG_RN_ROW_RE.match(line):
            last_cell = line.rstrip().rstrip("|").rsplit("|", 1)[-1]
            rows.append((line, FUNCTIONALITY_ID_RE.findall(last_cell)))
    return rows


def assign_catalog_rows(
    rows: list[tuple[str, list[str]]], groups: list[tuple[str, ...]]
) -> list[list[str]]:
    """Reparte las filas del catálogo: cada una va al primer grupo que contiene alguna de sus funcionalidades.

    Las filas cuyas funcionalidades quedan todas fuera del alcance no se asignan.
    """
    assigned: list[list[str]] = [[] for _ in groups]
    for line, functionalities in rows:
        for position, group in enumerate(groups):
            if any(item in group for item in functionalities):
                assigned[position].append(line)
                break
    return assigned


def functionality_sections(lines: list[str]) -> dict[str, tuple[int, int]]:
    """Mapa id de funcionalidad -> (inicio, fin exclusivo) en líneas base 0, en el orden del documento.

    Además de `### F<n>. Nombre`, reconoce las secciones que el documento titula con sus ids entre paréntesis
    (p.ej. `### Validaciones comunes (F20, F21)`); varios ids pueden compartir la misma sección.
    """
    sections: dict[str, tuple[int, int]] = {}
    for index, line in enumerate(lines):
        match = FUNCTIONALITY_HEADING_RE.match(line)
        if match:
            sections[match.group(1)] = (index, section_end(lines, index))
            continue
        referenced = FUNCTIONALITY_REFERENCE_HEADING_RE.match(line)
        if referenced:
            for item in FUNCTIONALITY_ID_RE.findall(referenced.group(1)):
                sections.setdefault(item, (index, section_end(lines, index)))
    return sections


def valid_functionalities(doc_text: str) -> set[str]:
    """Ids de funcionalidad que documenta el archivo."""
    return set(functionality_sections(doc_text.splitlines()))


def split_groups(sections: dict[str, tuple[int, int]], scope: tuple[str, ...]) -> list[tuple[str, ...]]:
    """Agrupa las funcionalidades del alcance, contiguas por número, sin pasar MAX_LINES_PER_GROUP por grupo."""
    ordered = sorted(scope, key=lambda item: int(item[1:]))
    groups: list[list[str]] = []
    used = 0
    for item in ordered:
        start, end = sections[item]
        size = end - start
        if not groups or used + size > MAX_LINES_PER_GROUP:
            groups.append([])
            used = 0
        groups[-1].append(item)
        used += size
    return [tuple(group) for group in groups]


def groups_for(params: RunParams) -> list[tuple[str, ...]]:
    """Grupos de extracción de la corrida (ver split_groups)."""
    lines = params.doc_path.read_text(encoding="utf-8").splitlines()
    return split_groups(functionality_sections(lines), params.alcance)


def catalog_rns(text: str) -> list[str]:
    """Ids RN-nnn que aparecen como primera celda de una fila de tabla, sin repetirse y en orden."""
    return list(dict.fromkeys(CATALOG_RN_ROW_RE.findall(text)))


def catalog_rule_descriptions(sources_dir: Path) -> dict[int, str]:
    """Mapa número de RN -> descripción, leído de las filas de catálogo de los archivos de grupo."""
    descriptions: dict[int, str] = {}
    for group_file in sorted(sources_dir.glob("catalogo_grupo_*.md")):
        for line in group_file.read_text(encoding="utf-8").splitlines():
            row = CATALOG_ROW_DESCRIPTION_RE.match(line)
            if row:
                descriptions.setdefault(int(row.group(1)), row.group(2).strip()[:160].replace("|", "/"))
    return descriptions


def write_functionality_excerpts(params: RunParams, sources_dir: Path) -> None:
    """Escribe el contexto común (doc_excerpt.md) y un archivo de documentación por grupo de extracción.

    Raises:
        ValueError: si el alcance menciona una funcionalidad que el documento no tiene.
    """
    lines = params.doc_path.read_text(encoding="utf-8").splitlines()
    sections = functionality_sections(lines)
    unknown = sorted(set(params.alcance) - set(sections))
    if unknown:
        raise ValueError(f"Funcionalidades sin sección en {params.doc_path.name}: {unknown}")
    sources_dir.mkdir(parents=True, exist_ok=True)
    (sources_dir / COMMON_EXCERPT).write_text(_common_excerpt(lines), encoding="utf-8")
    for old in (*sources_dir.glob("doc_grupo_*.md"), *sources_dir.glob("catalogo_grupo_*.md")):
        old.unlink()
    groups = split_groups(sections, params.alcance)
    catalog = assign_catalog_rows(catalog_rows(lines), groups)
    for position, group in enumerate(groups, start=1):
        starts = sorted({sections[item][0] for item in group})
        body = "\n\n".join(section_from(lines, start) for start in starts)
        (sources_dir / group_excerpt_name(position)).write_text(body + "\n", encoding="utf-8")
        table = "\n".join([CATALOG_TABLE_HEADER, *catalog[position - 1]])
        (sources_dir / group_catalog_name(position)).write_text(table + "\n", encoding="utf-8")


def _common_excerpt(lines: list[str]) -> str:
    """Secciones del documento que dan contexto a cualquier funcionalidad: tablas, discriminadores y hallazgos."""
    chunks: list[str] = []
    for pattern in COMMON_HEADINGS:
        start = next((i for i, line in enumerate(lines) if re.match(pattern, line) and HEADING_RE.match(line)), None)
        if start is not None:
            chunks.append(section_from(lines, start))
    return "\n\n".join(chunks) + "\n"
