"""Fase 0 (Localizar): arma el paquete de contexto que recibirán los agentes."""
import json
import re
from pathlib import Path

from factory.config import PERFIL_FUNCIONALIDADES, RunParams, SemillasContexto
from factory.doc_sections import section_from
from factory.form_indexer import KIND_FORM_TRIGGER, KIND_ITEM_TRIGGER, KIND_PROGRAM_UNIT, Unit, index_fmt
from factory.perfil_funcionalidades import write_functionality_excerpts

LINE_COMMENT_RE = re.compile(r"--[^\n]*")
BLOCK_COMMENT_RE = re.compile(r"/\*.*?\*/", re.DOTALL)
SAFE_NAME_RE = re.compile(r"[^A-Za-z0-9_]+")

# Encabezados de la documentación que describen reglas comunes y las novedades.
DOC_SECTION_PATTERNS = (
    r"^### 1\.2\.1",
    r"^### Precondiciones Comunes",
    r"^### Tabla de Restricciones por Tipo",
    r"^### F3: ",
    r"^### F8: ",
    r"^### F14|^## F14",
    r"^### F15|^## F15",
    r"^# PARTE 3",
)


def strip_comments(source: str) -> str:
    """Quita comentarios PL/SQL para no seguir llamadas que están desactivadas."""
    return LINE_COMMENT_RE.sub("", BLOCK_COMMENT_RE.sub("", source))


def select_seeds(units: list[Unit], seeds: SemillasContexto) -> list[Unit]:
    """Selecciona las unidades de partida: triggers de forma, de bloques y de items semilla."""
    return [
        unit
        for unit in units
        if (unit.kind == KIND_FORM_TRIGGER and unit.name in seeds.triggers_forma)
        or (unit.kind != KIND_PROGRAM_UNIT and unit.block in seeds.bloques)
        or (unit.kind == KIND_ITEM_TRIGGER and (unit.block, unit.item) in seeds.items)
    ]


def expand_call_graph(seeds: list[Unit], units: list[Unit]) -> list[Unit]:
    """Agrega, de forma transitiva, los program units invocados por las semillas."""
    program_units = {u.name.upper(): u for u in units if u.kind == KIND_PROGRAM_UNIT}
    pack = list(seeds)
    seen = {id(u) for u in pack}
    pending = list(seeds)
    while pending:
        current = pending.pop()
        code = strip_comments(current.body).upper()
        for name, unit in program_units.items():
            if id(unit) not in seen and re.search(rf"\b{re.escape(name)}\b", code):
                seen.add(id(unit))
                pack.append(unit)
                pending.append(unit)
    return pack


class SeedError(ValueError):
    """Ninguna semilla de contexto coincide con la forma: el paquete de contexto saldría vacío."""


def seed_coverage(units: list[Unit], seeds: SemillasContexto) -> dict:
    """Qué semillas coinciden con la forma y cuáles no, junto con lo que la forma sí tiene (para orientar la corrección)."""
    form_triggers = {unit.name for unit in units if unit.kind == KIND_FORM_TRIGGER}
    blocks = {unit.block for unit in units if unit.kind != KIND_PROGRAM_UNIT and unit.block}
    items = {(unit.block, unit.item) for unit in units if unit.kind == KIND_ITEM_TRIGGER}
    wanted = {"triggers_forma": set(seeds.triggers_forma), "bloques": set(seeds.bloques), "items": {f"{b}.{i}" for b, i in seeds.items}}
    present = {"triggers_forma": form_triggers, "bloques": blocks, "items": {f"{b}.{i}" for b, i in items}}
    return {
        **{kind: {"coinciden": sorted(wanted[kind] & present[kind]), "sin_coincidencia": sorted(wanted[kind] - present[kind])} for kind in wanted},
        "disponibles": {"triggers_forma": sorted(form_triggers), "bloques": sorted(blocks)},
    }


def pack_from_units(params: RunParams, units: list[Unit]) -> list[Unit]:
    """Paquete de contexto (semillas + cierre de llamadas).

    Raises:
        SeedError: si ninguna semilla coincide, con las semillas esperadas y lo que la forma tiene.
    """
    seeds = select_seeds(units, params.semillas)
    if not seeds:
        coverage = seed_coverage(units, params.semillas)
        raise SeedError(
            f"Ninguna semilla de contexto coincide con {params.fmt_path.name}. Esperadas: bloques={sorted(params.semillas.bloques)}, "
            f"triggers de forma={sorted(params.semillas.triggers_forma)}. La forma tiene bloques={coverage['disponibles']['bloques']} y "
            f"triggers de forma={coverage['disponibles']['triggers_forma']}. Define las semillas de la forma en SEMILLAS_POR_FORMA (factory/config.py)."
        )
    return expand_call_graph(seeds, units)


def build_pack(params: RunParams) -> list[Unit]:
    """Devuelve el paquete de contexto (semillas + cierre de llamadas) de la forma."""
    return pack_from_units(params, index_fmt(params.fmt_path))


def unit_filename(position: int, unit: Unit) -> str:
    """Nombre de archivo estable para una unidad dentro del paquete de contexto."""
    parts = [unit.kind, unit.block or "", unit.item or "", unit.name]
    slug = "__".join(SAFE_NAME_RE.sub("_", part) for part in parts if part)
    return f"{position:03d}_{slug}.pl"


def write_pack(pack: list[Unit], target_dir: Path, fmt_name: str) -> list[tuple[str, Unit]]:
    """Escribe cada unidad en un archivo con su origen en la cabecera."""
    target_dir.mkdir(parents=True, exist_ok=True)
    written: list[tuple[str, Unit]] = []
    for position, unit in enumerate(pack, start=1):
        filename = unit_filename(position, unit)
        header = f"-- fuente: {fmt_name} L{unit.line_start}-L{unit.line_end} | {unit.label}\n"
        (target_dir / filename).write_text(header + unit.body + "\n", encoding="utf-8")
        written.append((filename, unit))
    return written


def extract_doc_sections(doc_path: Path) -> str:
    """Extrae de la documentación solo las secciones relevantes (por encabezado)."""
    lines = doc_path.read_text(encoding="utf-8").splitlines()
    chunks: list[str] = []
    for pattern in DOC_SECTION_PATTERNS:
        start = next((i for i, line in enumerate(lines) if re.match(pattern, line)), None)
        if start is not None:
            chunks.append(section_from(lines, start))
    return "\n\n".join(chunks)


def render_index(params: RunParams, written: list[tuple[str, Unit]]) -> str:
    """Genera pack_index.md: tabla de unidades del paquete de contexto."""
    rows = [
        f"| {name} | {unit.kind} | {unit.label} | L{unit.line_start}-L{unit.line_end} |"
        for name, unit in written
    ]
    scope_label = "Funcionalidades" if params.perfil == PERFIL_FUNCIONALIDADES else "Novedades"
    header = (
        f"# Paquete de contexto: {params.forma}\n\n"
        f"{scope_label} en alcance: {', '.join(params.alcance)}\n\n"
        "| Archivo | Tipo | Unidad | Líneas en .fmt |\n|---|---|---|---|\n"
    )
    return header + "\n".join(rows) + "\n"


def run_locate(params: RunParams) -> Path:
    """Ejecuta la fase 0: indexa la forma y escribe el paquete de contexto.

    Returns:
        Ruta de la carpeta 'sources' de la corrida.
    """
    sources_dir = params.run_dir / "sources"
    units = index_fmt(params.fmt_path)
    written = write_pack(pack_from_units(params, units), sources_dir / "pack", params.fmt_path.name)
    write_seed_report(params, units, sources_dir)
    (sources_dir / "pack_index.md").write_text(render_index(params, written), encoding="utf-8")
    if params.perfil == PERFIL_FUNCIONALIDADES:
        write_functionality_excerpts(params, sources_dir)
    else:
        (sources_dir / "doc_excerpt.md").write_text(extract_doc_sections(params.doc_path), encoding="utf-8")
    copy_requirement(params)
    return sources_dir


def write_seed_report(params: RunParams, units: list[Unit], sources_dir: Path) -> Path:
    """Escribe `semillas.json` con las semillas que coincidieron y las que no, y avisa de las que no."""
    coverage = seed_coverage(units, params.semillas)
    target = sources_dir / "semillas.json"
    target.write_text(json.dumps({"forma": params.forma, **coverage}, indent=1, ensure_ascii=False), encoding="utf-8")
    missing = {kind: coverage[kind]["sin_coincidencia"] for kind in ("triggers_forma", "bloques", "items") if coverage[kind]["sin_coincidencia"]}
    if missing:
        print(f"[locate] semillas sin coincidencia en {params.fmt_path.name}: {missing} (detalle en {target})")
    return target


def copy_requirement(params: RunParams) -> None:
    """Copia el requerimiento a la corrida (o elimina uno anterior si ya no se indica)."""
    if params.requerimiento is None:
        params.requerimiento_copy.unlink(missing_ok=True)
        return
    text = params.requerimiento.read_text(encoding="utf-8")
    params.requerimiento_copy.write_text(text, encoding="utf-8")
