"""Resúmenes autocontenidos (briefs) que reciben los agentes para no explorar archivos por su cuenta."""
import json
import re
from dataclasses import dataclass
from pathlib import Path

from factory.brief_snippets import Citation, Snippet, brief_mode, build_snippet, read_fmt_lines, rule_citations
from factory.config import FACTORY_ROOT, PERFIL_FUNCIONALIDADES, SCHEMA, RunParams
from factory.objects_doc import render_effects_brief
from factory.objects_phase import OBJECTS_FILE
from factory.objects_query import design_writes

CONVENTIONS_PATH = FACTORY_ROOT / "agents" / "package_conventions.md"
CONVENTIONS_FUNCIONALIDADES_PATH = FACTORY_ROOT / "agents" / "package_conventions_funcionalidades.md"
SIBLINGS_FILE = "paquetes_hermanos.json"
FUENTE_RANGE_RE = re.compile(r"fmt:L(\d+)-L(\d+)")
PACK_HEADER_RE = re.compile(r"^-- fuente: \S+ L(\d+)-L(\d+) \| (.+)$")
MOTIVO_MAX_CHARS = 400
# Librerías internas de la forma que el paquete no debe invocar; su lógica se describe en las decisiones.
FUENTES_EXCLUIDAS = frozenset({"IMPUESTOS"})
DICTIONARY_FILE = "db_dictionary.json"


@dataclass(frozen=True)
class PackUnit:
    """Unidad de código de la forma escrita en sources/pack."""

    line_start: int
    line_end: int
    label: str
    text: str
    file_name: str = ""


def load_pack(params: RunParams) -> list[PackUnit]:
    """Lee las unidades de código que dejó la fase locate."""
    units: list[PackUnit] = []
    for path in sorted((params.run_dir / "sources" / "pack").glob("*.pl")):
        text = path.read_text(encoding="utf-8")
        match = PACK_HEADER_RE.match(text.splitlines()[0])
        if match:
            units.append(PackUnit(int(match.group(1)), int(match.group(2)), match.group(3), text, path.name))
    return units


def conventions_path(params: RunParams) -> Path:
    """Convenciones del equipo según el perfil de la corrida."""
    return CONVENTIONS_FUNCIONALIDADES_PATH if params.perfil == PERFIL_FUNCIONALIDADES else CONVENTIONS_PATH


def sibling_packages(params: RunParams) -> list[str]:
    """Paquetes hermanos (de la misma forma) cuyas operaciones públicas invoca este paquete; vacío si no hay archivo."""
    path = params.run_dir / SIBLINGS_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else []


def _siblings_block(params: RunParams) -> list[str]:
    """Firmas públicas de los paquetes hermanos ya diseñados, para invocarlas sin reimplementarlas.

    Raises:
        ValueError: si un paquete hermano todavía no tiene design.json.
    """
    lines: list[str] = []
    for sibling in sibling_packages(params):
        path = params.run_dir.parent / f"{params.forma}__{sibling}" / "design.json"
        if not path.exists():
            raise ValueError(f"Diseña primero el paquete hermano {sibling}: no existe {path}")
        design = json.loads(path.read_text(encoding="utf-8"))
        public = [p for p in design["procedimientos"] if p["visibilidad"] == "publico"]
        lines += [f"### Paquete hermano {sibling} (ya diseñado; se invoca, no se reimplementa)\n"]
        lines += [f"- {sibling}.{format_signature(p)}: {p['descripcion']}" for p in public]
        lines += [f"- Tipos públicos del paquete hermano: {', '.join(t['nombre'] for t in design.get('tipos', [])) or '-'}"]
        lines += [f"\nCampos de {sibling}.T_ENTRADA (los que debes llenar al invocarlo; cada campo dice en qué operaciones se usa):"]
        lines += [
            f"- {e['nombre']} {e['tipo']} obligatorio={e['obligatorio']}: {e['descripcion']}" for e in design["entrada"]
        ]
        lines += [""]
    return (["## Paquetes hermanos\n", *lines]) if lines else []


def read_decisions(params: RunParams) -> str:
    """Texto de las decisiones del aprobador, o vacío si no existen."""
    path = params.decisions_path
    return path.read_text(encoding="utf-8").strip() if path.exists() else ""


def _decisions_block(params: RunParams) -> list[str]:
    """Bloque de decisiones del aprobador para incluir en un brief."""
    text = read_decisions(params)
    if not text:
        return []
    return ["## Decisiones del aprobador (PREVALECEN sobre el catálogo y las propuestas)\n", text, ""]


def format_rule(rule: dict) -> str:
    """Una regla del catálogo en formato compacto de varias líneas."""
    body = rule["regla_api"] if rule["modo_aplicacion"] == "adaptada" else rule["condicion"]
    tables = ", ".join(rule["tablas"]) or "-"
    return (
        f"### {rule['rn_propuesto']} ({rule['modo_aplicacion']}, {rule['tipo']}, {','.join(rule['novedades'])})\n"
        f"- Descripción: {rule['descripcion']}\n"
        f"- Regla: {body}\n"
        f"- Mensaje: {rule['mensaje'] or '-'}\n"
        f"- Tablas: {tables}\n"
        f"- Origen: {rule['origen']} ({rule['fuente']})\n"
        f"- Nota del clasificador: {rule['motivo'][:MOTIVO_MAX_CHARS]}\n"
    )


def format_signature(proc: dict) -> str:
    """Firma compacta de un procedimiento del diseño."""
    return f"{proc['nombre']}({', '.join(proc['parametros'])})"


def _applicable_rules(rules: list[dict]) -> list[dict]:
    """Reglas que aplican, en el orden de ejecución del catálogo."""
    return sorted((r for r in rules if r["aplica_a_paquete"]), key=lambda r: r["orden"])


def write_design_brief(params: RunParams, rules: list[dict]) -> Path:
    """Brief del diseñador: catálogo aprobado en un solo archivo, sin explorar JSON ni código."""
    applicable = _applicable_rules(rules)
    scope_label = "Funcionalidades" if params.perfil == PERFIL_FUNCIONALIDADES else "Novedades"
    lines = [
        f"# Brief de diseño: {params.paquete}\n",
        f"{scope_label}: {', '.join(params.alcance)}. Reglas que aplican: {len(applicable)}.\n",
        *_decisions_block(params),
        *_siblings_block(params),
        "## Convenciones del equipo\n", conventions_path(params).read_text(encoding="utf-8"), "",
        *_database_block(params, _rules_text(applicable) + " " + _dictionary_names(params)),
        *_effects_block(params, applicable),
        "## Catálogo aprobado (orden de ejecución)\n",
        *[format_rule(rule) for rule in applicable],
        f"Código fuente de la forma (solo para aclarar un detalle puntual): {params.run_dir / 'sources' / 'pack_index.md'}",
    ]
    return _write(params, "design_brief.md", lines)


def write_spec_brief(params: RunParams, design: dict) -> Path:
    """Brief de la especificación: entrada, constantes, códigos y firmas públicas."""
    public = [p for p in design["procedimientos"] if p["visibilidad"] == "publico"]
    lines = [
        f"# Brief de especificación: {SCHEMA}.{params.paquete}\n",
        *_decisions_block(params),
        "## Convenciones del equipo\n", conventions_path(params).read_text(encoding="utf-8"), "",
        *_types_block(design),
        *_external_block(design),
        "## Campos de T_ENTRADA\n",
        *[f"- {e['nombre']} {e['tipo']} obligatorio={e['obligatorio']} default={e['default']}: {e['descripcion']}"
          for e in design["entrada"]],
        "\n## Constantes\n",
        *[f"- {c['nombre']} {c['tipo']} := {c['valor']}  -- {c['descripcion']}" for c in design["constantes"]],
        "\n## Códigos de resultado (PLS_INTEGER)\n",
        *[f"- {c['constante']} := {c['codigo']}  -- {c['categoria']}, HTTP {c['http']}: {c['descripcion']}"
          for c in design["codigos"]],
        "\n## Operaciones públicas (firmas)\n",
        *[f"- {format_signature(p)}: {p['descripcion']}" for p in public],
        f"\n## Transacción\n{design['transaccion']}",
    ]
    return _write(params, "spec_brief.md", lines)


def write_section_brief(params: RunParams, design: dict, rules: list[dict], section: int) -> Path:
    """Brief de una sección del cuerpo: todo lo que el agente necesita sin explorar el disco."""
    procs = [p for p in design["procedimientos"] if p["seccion"] == section]
    by_rn = {r["rn_propuesto"]: r for r in rules if r["aplica_a_paquete"]}
    rule_ids = sorted({rn for proc in procs for rn in proc["reglas"]})
    section_rules = [by_rn[rn] for rn in rule_ids if rn in by_rn]
    snippets = _source_snippets(params, section_rules)
    lines = [
        f"# Brief de la sección {section}: {SCHEMA}.{params.paquete}\n",
        *_decisions_block(params),
        "## Convenciones del equipo\n", conventions_path(params).read_text(encoding="utf-8"), "",
        *_types_block(design),
        *_external_block(design),
        "## Procedimientos a generar en esta sección\n",
        *[_proc_detail(p) for p in procs],
        "## Firmas de procedimientos de secciones anteriores y de esta (para llamarlos)\n",
        *[f"- [sección {p['seccion']}] {format_signature(p)}" for p in design["procedimientos"] if p["seccion"] <= section],
        *_section_one_context(design, section),
        "\n## Constantes y códigos disponibles (ya declarados en la especificación)\n",
        *[f"- {c['nombre']} {c['tipo']} := {c['valor']}" for c in design["constantes"]],
        *[f"- {c['constante']} := {c['codigo']} ({c['categoria']})" for c in design["codigos"]],
        "\n## Campos de T_ENTRADA (ya declarados en la especificación)\n",
        *[f"- {e['nombre']} {e['tipo']}" for e in design["entrada"]],
        "\n## Decisiones aceptadas que afectan a esta sección\n",
        *_relevant_decisions(design, rule_ids),
        "\n## Reglas a implementar\n",
        *[format_rule(rule) for rule in section_rules],
        "## Código fuente de la forma citado por las reglas\n",
        *snippets,
    ]
    lines += _database_block(params, "\n".join(lines))
    return _write(params, f"sec_{section}_brief.md", lines)


def _types_block(design: dict) -> list[str]:
    """Tipos adicionales del diseño (records y colecciones) que la especificación declara antes de T_ENTRADA."""
    types = design.get("tipos", [])
    if not types:
        return []
    lines = ["## Tipos públicos adicionales (declarar en la especificación, antes de T_ENTRADA, en este orden)\n"]
    for item in types:
        if item["tipo"] == "RECORD":
            fields = ", ".join(f"{c['nombre']} {c['tipo']}" for c in item["campos"])
            lines.append(f"- {item['nombre']} RECORD({fields}): {item.get('descripcion', '')}")
        else:
            lines.append(f"- {item['nombre']} TABLE OF {item['elemento']} INDEX BY PLS_INTEGER: {item.get('descripcion', '')}")
    return lines + [""]


def _external_block(design: dict) -> list[str]:
    """Llamadas a otros paquetes que el diseño declara; se invocan tal cual, sin reimplementarlas."""
    dependencies = design.get("dependencias_externas", [])
    if not dependencies:
        return []
    lines = ["## Llamadas a otros paquetes (existen o los genera otra corrida; invócalas con estos nombres)\n"]
    lines += [
        f"- {d['paquete']}.{d['procedimiento']}({d.get('firma', '')}): {d.get('descripcion', '')}" for d in dependencies
    ]
    return lines + [""]


def _database_block(params: RunParams, text_of_section: str) -> list[str]:
    """Columnas y firmas reales de la base para los objetos que menciona la sección (si hay diccionario)."""
    path = params.run_dir / DICTIONARY_FILE
    if not path.exists():
        return []
    raw = json.loads(path.read_text(encoding="utf-8"))
    upper = text_of_section.upper()
    tables = [name for name in raw["tablas"] if re.search(rf"\b{re.escape(name)}\b", upper)]
    remote = {name: target for name, target in raw.get("remotas", {}).items() if re.search(rf"\b{re.escape(name)}\b", upper)}
    routines = [name for name in raw.get("firmas", {}) if name.split(".")[-1] in upper]
    if not tables and not routines and not remote:
        return []
    lines = [
        "\n## Base de datos real (ADMSISA): usa EXACTAMENTE estos nombres\n",
        "Un nombre que no esté aquí no existe. No inventes columnas ni dejes `PENDIENTE` por nombres: están abajo. "
        "`!` indica NOT NULL.\n",
    ]
    lines += [f"- {name}: {raw['tablas'][name].replace(',', ', ')}" for name in tables]
    lines += [
        f"- {name}: TABLA REMOTA ({target}); sus columnas no se conocen y no debes inventarlas. Una escritura en ella es parte de otra base de datos"
        for name, target in remote.items()
    ]
    lines += [f"- {name}{raw['firmas'][name]}" for name in routines]
    sequences = [s for s in raw.get("secuencias", []) if s in upper]
    return lines + ([f"- Secuencias: {', '.join(sequences)}"] if sequences else [])


def _proc_detail(proc: dict) -> str:
    """Detalle de un procedimiento a generar."""
    return (
        f"### {format_signature(proc)}\n"
        f"- Tipo: {proc['tipo']}. Visibilidad: {proc['visibilidad']}.\n"
        f"- Descripción: {proc['descripcion']}\n"
        f"- Reglas: {', '.join(proc['reglas']) or '-'}\n"
        f"- Llama a: {', '.join(proc['llama_a']) or '-'}\n"
    )


def _section_one_context(design: dict, section: int) -> list[str]:
    """La sección 1 declara T_CONTEXTO: necesita ver todo lo que usarán las demás."""
    if section != 1:
        return []
    others = [p for p in design["procedimientos"] if p["seccion"] > 1]
    return [
        "\n## Procedimientos de las demás secciones (para decidir los campos de T_CONTEXTO)\n",
        "Declara en T_CONTEXTO todos los campos que estos procedimientos necesitan leer o escribir:",
        *[f"- [sección {p['seccion']}] {p['nombre']}: {p['descripcion']}" for p in others],
        "Las demás secciones se generan EN PARALELO con la tuya y no pueden agregar campos: no omitas ninguno.",
    ]


def _relevant_decisions(design: dict, rule_ids: list[str]) -> list[str]:
    """Decisiones abiertas del diseño que tocan reglas de la sección."""
    wanted = set(rule_ids)
    return [
        f"- {d['id']}: {d['pregunta']} PROPUESTA ACEPTADA: {d['propuesta']}"
        for d in design["decisiones_abiertas"]
        if wanted & set(d.get("reglas", []))
    ]


def cited_units(params: RunParams, section_rules: list[dict]) -> list[tuple[PackUnit, list[Citation]]]:
    """Unidades de código de la forma que se solapan con las fuentes citadas por las reglas, con las citas de cada regla."""
    pack = load_pack(params)
    selected: dict[str, tuple[PackUnit, list[Citation]]] = {}
    for rule in section_rules:
        ranges = [(int(start), int(end)) for start, end in FUENTE_RANGE_RE.findall(rule["fuente"])]
        for citation in rule_citations(rule, ranges):
            for unit in pack:
                overlaps = unit.line_start <= citation.end and unit.line_end >= citation.start
                if overlaps and unit.label not in FUENTES_EXCLUIDAS:
                    selected.setdefault(unit.label, (unit, []))[1].append(citation)
    return list(selected.values())


def source_snippets(params: RunParams, section_rules: list[dict], mode: str | None = None) -> list[Snippet]:
    """Código citado por las reglas de la sección, completo o recortado según el modo (`SAI_BRIEF_CODIGO`)."""
    mode = mode or brief_mode()
    fmt_lines = read_fmt_lines(params.fmt_path) if mode == "compacto" else None
    return [
        build_snippet(unit.label, unit.text, unit.file_name, (unit.line_start, unit.line_end), cited, fmt_lines, mode)
        for unit, cited in cited_units(params, section_rules)
    ]


def _source_snippets(params: RunParams, section_rules: list[dict]) -> list[str]:
    """Bloques de código para el brief; con recorte, avisa dónde leer lo omitido."""
    snippets = source_snippets(params, section_rules)
    if not snippets:
        return ["(ninguno)"]
    note = []
    if any(not s.complete for s in snippets):
        note = ["De las unidades largas se incluyen la cabecera y las líneas citadas por las reglas con su contexto. "
                "Lo omitido está marcado con `-- ...` y el archivo de `sources/pack/` donde leerlo si una regla lo necesita.\n"]
    return note + [f"```plsql\n{s.text}\n```\n" for s in snippets]


def _write(params: RunParams, name: str, lines: list[str]) -> Path:
    """Escribe un brief en la carpeta de briefs de la corrida."""
    params.briefs_dir.mkdir(parents=True, exist_ok=True)
    target = params.briefs_dir / name
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return target


def load_rules(params: RunParams) -> list[dict]:
    """Catálogo clasificado de la corrida."""
    return json.loads((params.run_dir / "rules.json").read_text(encoding="utf-8"))


def _rules_text(rules: list[dict]) -> str:
    """Texto de las reglas (condición, regla de API, descripción y tablas) para buscar objetos de la base que mencionan."""
    return " ".join(
        " ".join([str(rule.get("condicion") or ""), str(rule.get("regla_api") or ""), str(rule.get("descripcion") or ""), " ".join(rule.get("tablas", []))])
        for rule in rules
    )


def _effects_block(params: RunParams, rules: list[dict]) -> list[str]:
    """Efectos de los triggers y rutinas existentes de la base sobre las tablas que escriben las reglas (si hay objetos_bd.json)."""
    path = params.run_dir / OBJECTS_FILE
    if not path.exists():
        return []
    data = json.loads(path.read_text(encoding="utf-8"))
    return render_effects_brief(data, design_writes(rules, {}))


def _dictionary_names(params: RunParams) -> str:
    """Todas las tablas y rutinas del diccionario, para que el diseñador vea los objetos reales aunque las reglas no los nombren.

    Las reglas describen lo que hace la forma; el diseño puede necesitar otras tablas (por ejemplo la del aviso).
    Sin esto, el diseñador inventa columnas que no ha visto.
    """
    path = params.run_dir / DICTIONARY_FILE
    if not path.exists():
        return ""
    raw = json.loads(path.read_text(encoding="utf-8"))
    return " ".join([*raw.get("tablas", {}), *(name.split(".")[-1] for name in raw.get("firmas", {}))]).upper()
