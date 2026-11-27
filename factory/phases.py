"""Fases con agente: extraer (1) y clasificar (2) las reglas de negocio."""
import json
from pathlib import Path

from factory.agent_runner import AgentCall, run_with_validation
from factory.classify_lotes import WARNINGS_FILE, run_classify_batches, should_batch
from factory.config import FACTORY_ROOT, PERFIL_FUNCIONALIDADES, RunParams
from factory.doc_tables import editable_database_columns
from factory.extract_funcionalidades import run_extract_groups
from factory.extract_requirement import merge_raw, run_extract_requirement
from factory.step_cache import StepCache, digest_of
from factory.rules_schema import (
    CAMPOS_CLASIFICADOS,
    CAMPOS_RAW,
    delta_errors,
    load_json_list,
    merge_classification,
    validate_classification,
    validate_rules,
)

AGENTS_DIR = FACTORY_ROOT / "agents"
PROFILE_CLASSIFY_FILE = AGENTS_DIR / "perfil_funcionalidades.md"
RAW_FILE = "rules_raw.json"
RAW_FORM_FILE = "rules_raw_forma.json"
CLASSIFIED_FILE = "rules.json"
DELTA_FILE = "classification.json"
CATALOG_FILE = "rules.md"
ADJUSTMENTS_FILE = "ajustes_aprobador.json"


def _extract_prompt(params: RunParams) -> str:
    """Instrucción corta para el agente extractor; el detalle vive en su prompt."""
    run_dir = params.run_dir
    return (
        f"Forma: {params.forma}. Novedades en alcance: {', '.join(params.alcance)}.\n"
        f"Lee {run_dir / 'sources' / 'pack_index.md'}, {run_dir / 'sources' / 'doc_excerpt.md'} "
        f"y los archivos de {run_dir / 'sources' / 'pack'}. "
        f"El .fmt completo está en {params.fmt_path} (úsalo con grep si necesitas más contexto).\n"
        f"Escribe el resultado en {run_dir / RAW_FORM_FILE}."
    )


def _scope_label(params: RunParams) -> str:
    """Nombre del alcance según el perfil, para los prompts."""
    return "Funcionalidades" if params.perfil == PERFIL_FUNCIONALIDADES else "Novedades"


def _profile_hint(params: RunParams) -> str:
    """Línea del prompt que apunta al complemento del perfil, si el perfil tiene uno."""
    if params.perfil != PERFIL_FUNCIONALIDADES:
        return ""
    return f"Lee primero el complemento del perfil (prevalece sobre las novedades): {PROFILE_CLASSIFY_FILE}\n"


def _requirement_hint(params: RunParams) -> str:
    """Línea del prompt que apunta al requerimiento, si existe."""
    if params.requerimiento is None:
        return ""
    return f"Requerimiento a incorporar: {params.requerimiento_copy}\n"


def run_extract(params: RunParams) -> Path:
    """Fase 1: extrae reglas de la forma y, si hay requerimiento, de él; deja la unión en rules_raw.json.

    La extracción de la forma y la del requerimiento son llamadas independientes con su propia caché, así
    que agregar un requerimiento no obliga a repetir la extracción de la forma.

    Raises:
        AgentError: si alguna salida no cumple el esquema tras los reintentos.
    """
    form_path = _extract_form(params)
    form_rules = load_json_list(form_path)
    merged = form_rules
    if params.requerimiento is not None:
        requirement_path = run_extract_requirement(params, form_rules)
        merged = merge_raw(form_rules, load_json_list(requirement_path))
    target = params.run_dir / RAW_FILE
    target.write_text(json.dumps(merged, indent=2, ensure_ascii=False), encoding="utf-8")
    return target


def _extract_form(params: RunParams) -> Path:
    """Extrae las reglas del código y la documentación de la forma a rules_raw_forma.json."""
    output = params.run_dir / RAW_FORM_FILE
    if params.perfil == PERFIL_FUNCIONALIDADES:
        return run_extract_groups(params, output)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    digest = digest_of(AGENTS_DIR / "extract.md", *_source_files(params))
    if cache.is_fresh("extract", digest, [output]):
        return output
    output.unlink(missing_ok=True)

    def validate() -> list[str]:
        try:
            rules = load_json_list(output)
        except ValueError as error:
            return [str(error)]
        errors = validate_rules(rules, CAMPOS_RAW, params.alcance)
        return errors or implicit_persistence_errors(params, rules, require_applies=False)

    call = AgentCall("factory-extract", _extract_prompt(params), params.run_dir / "logs" / "extract.log", output)
    run_with_validation(call, validate)
    cache.record("extract", digest)
    return output


def implicit_persistence_errors(params: RunParams, rules: list[dict], require_applies: bool) -> list[str]:
    """Cada columna editable de la forma debe estar en una regla de persistencia (y aplicar al paquete).

    Args:
        params: parámetros de la corrida (documentación y novedades).
        rules: reglas extraídas o clasificadas.
        require_applies: si es True, la regla debe tener aplica_a_paquete (catálogo clasificado).
    """
    if params.perfil == PERFIL_FUNCIONALIDADES:
        return []
    doc_text = params.doc_path.read_text(encoding="utf-8")
    persistence = [
        rule for rule in rules
        if rule.get("tipo") == "persistencia" and (not require_applies or rule.get("aplica_a_paquete"))
    ]
    text = " ".join(f"{rule.get('condicion', '')} {rule.get('descripcion', '')}".upper() for rule in persistence)
    errors: list[str] = []
    for table, columns in editable_database_columns(doc_text, params.alcance).items():
        for column in sorted(columns):
            if column not in text:
                errors.append(
                    f"Falta una regla tipo 'persistencia' que escriba {table}.{column} "
                    f"(editable en {','.join(sorted(columns[column]))} según la forma)"
                )
    return errors


def _source_files(params: RunParams) -> list[Path]:
    """Archivos de entrada de la extracción de la forma: índice, documentación y paquete de código."""
    sources = params.run_dir / "sources"
    return [sources / "pack_index.md", sources / "doc_excerpt.md", *sorted((sources / "pack").glob("*.pl"))]


def _classify_context(params: RunParams) -> str:
    """Parte común del prompt del clasificador: alcance, perfil, archivos a leer y requerimiento."""
    run_dir = params.run_dir
    return (
        f"{_scope_label(params)} en alcance: {', '.join(params.alcance)}. Paquete objetivo: {params.paquete}.\n"
        f"{_profile_hint(params)}"
        f"Lee {run_dir / RAW_FILE} y la documentación {run_dir / 'sources' / 'doc_excerpt.md'} "
        f"completa (léela por tramos con offset hasta el final).\n"
        f"{_requirement_hint(params)}"
    )


def _classify_prompt(params: RunParams) -> str:
    """Instrucción corta para el agente clasificador."""
    return (
        f"{_classify_context(params)}"
        f"Escribe SOLO los campos nuevos de cada regla (ver tu formato de salida) en {params.run_dir / DELTA_FILE}."
    )


def run_classify(params: RunParams) -> Path:
    """Fase 2: el agente consolida y clasifica; el código genera rules.md.

    Con catálogos grandes del perfil funcionalidades la clasificación se reparte en lotes paralelos
    (`classify_lotes`). Una corrida que ya tiene la caché del clasificador único la conserva.

    Raises:
        AgentError: si la salida no cumple el esquema o pierde reglas.
    """
    raw = load_json_list(params.run_dir / RAW_FILE)
    output = params.run_dir / CLASSIFIED_FILE
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    requirement = [params.requerimiento_copy] if params.requerimiento_copy.exists() else []
    profile = [PROFILE_CLASSIFY_FILE] if params.perfil == PERFIL_FUNCIONALIDADES else []
    inputs = [AGENTS_DIR / "classify.md", params.run_dir / RAW_FILE, params.run_dir / "sources" / "doc_excerpt.md", *requirement, *profile]
    digest = digest_of(*inputs)
    if cache.is_fresh("classify", digest, [output]):
        write_final_rules(params)
        return render_catalog(params)
    delta_path = params.run_dir / DELTA_FILE
    if should_batch(params, raw):
        _write_warnings(params, run_classify_batches(params, raw, _classify_context(params), inputs, delta_path))
        write_final_rules(params)
        return render_catalog(params)
    output.unlink(missing_ok=True)
    delta_path.unlink(missing_ok=True)

    def validate() -> list[str]:
        try:
            delta = load_json_list(delta_path)
        except ValueError as error:
            return [str(error)]
        errors = delta_errors(raw, delta)
        if errors:
            return errors
        rules = merge_classification(raw, delta)
        errors = validate_rules(rules, CAMPOS_CLASIFICADOS, params.alcance)
        if errors:
            return errors
        return validate_classification(rules) + implicit_persistence_errors(params, rules, require_applies=True)

    call = AgentCall("factory-classify", _classify_prompt(params), params.run_dir / "logs" / "classify.log", delta_path)
    run_with_validation(call, validate)
    write_final_rules(params)
    cache.record("classify", digest)
    return render_catalog(params)


def _write_warnings(params: RunParams, warnings: list[str]) -> None:
    """Deja los avisos de la clasificación por lotes para la revisión del Gate 1 (y borra el archivo si ya no hay)."""
    target = params.run_dir / WARNINGS_FILE
    if warnings:
        target.write_text("# Avisos de la clasificación por lotes\n\n" + "\n".join(f"- {item}" for item in warnings) + "\n", encoding="utf-8")
    else:
        target.unlink(missing_ok=True)


def load_adjustments(params: RunParams) -> dict[str, dict]:
    """Ajustes de la persona aprobadora por id de regla (ajustes_aprobador.json); vacío si no hay archivo.

    Raises:
        ValueError: si el archivo no es un objeto de objetos.
    """
    path = params.run_dir / ADJUSTMENTS_FILE
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or not all(isinstance(fields, dict) for fields in data.values()):
        raise ValueError(f"{ADJUSTMENTS_FILE} debe ser un objeto {{id: {{campo: valor}}}}")
    return data


def apply_adjustments(rules: list[dict], adjustments: dict[str, dict]) -> list[dict]:
    """Aplica los ajustes del aprobador sobre las reglas clasificadas, sin cambiar ids ni orden de la lista.

    Raises:
        ValueError: si un ajuste nombra una regla inexistente o intenta cambiar el id.
    """
    unknown = sorted(set(adjustments) - {rule["id"] for rule in rules})
    forbidden = sorted(rule_id for rule_id, fields in adjustments.items() if "id" in fields)
    if unknown or forbidden:
        raise ValueError(f"Ajustes inválidos: ids inexistentes {unknown}, ids que intentan cambiar 'id' {forbidden}")
    return [{**rule, **adjustments.get(rule["id"], {})} for rule in rules]


def write_final_rules(params: RunParams) -> list[dict]:
    """Une reglas crudas, clasificación y ajustes del aprobador; valida el resultado y escribe rules.json.

    Raises:
        ValueError: si el resultado no cumple el esquema o la coherencia de la clasificación.
    """
    raw = load_json_list(params.run_dir / RAW_FILE)
    delta = load_json_list(params.run_dir / DELTA_FILE)
    rules = apply_adjustments(merge_classification(raw, delta), load_adjustments(params))
    errors = validate_rules(rules, CAMPOS_CLASIFICADOS, params.alcance) + validate_classification(rules)
    if errors:
        raise ValueError("Catálogo final inválido: " + "; ".join(errors[:10]))
    (params.run_dir / CLASSIFIED_FILE).write_text(json.dumps(rules, indent=2, ensure_ascii=False), encoding="utf-8")
    return rules


def render_catalog(params: RunParams) -> Path:
    """Genera rules.md (para revisión humana en el Gate 1) a partir de rules.json."""
    rules = json.loads((params.run_dir / CLASSIFIED_FILE).read_text(encoding="utf-8"))
    applies = sorted((r for r in rules if r["aplica_a_paquete"]), key=lambda r: r["orden"])
    skipped = [r for r in rules if not r["aplica_a_paquete"]]
    lines = [
        f"# Catálogo de reglas: {params.forma} -> {params.paquete}\n",
        f"Novedades: {', '.join(params.alcance)}. Reglas que aplican: {len(applies)}. Descartadas: {len(skipped)}.\n",
        "## Reglas que aplican al paquete\n",
        "| Orden | RN | Modo | Novedades | Tipo | Descripción | Condición / regla API | Mensaje | Origen | Conf. |",
        "|---|---|---|---|---|---|---|---|---|---|",
    ]
    lines += [_row(rule) for rule in applies]
    lines += ["\n## Descartadas\n", "| Id | Descripción | Motivo |", "|---|---|---|"]
    lines += [f"| {r['id']} | {_cell(r['descripcion'])} | {_cell(r['motivo'])} |" for r in skipped]
    target = params.run_dir / CATALOG_FILE
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return target


def _cell(value: object) -> str:
    """Escapa un valor para una celda de tabla markdown."""
    return str(value if value is not None else "-").replace("|", "\\|").replace("\n", " ")


def _row(rule: dict) -> str:
    """Fila markdown de una regla que aplica."""
    condition = rule["regla_api"] if rule["modo_aplicacion"] == "adaptada" else f"`{rule['condicion']}`"
    cells = [
        rule["orden"], rule["rn_propuesto"], rule["modo_aplicacion"], ",".join(rule["novedades"]),
        rule["tipo"], rule["descripcion"], condition, rule["mensaje"], rule["origen"], rule["confianza"],
    ]
    return "| " + " | ".join(_cell(cell) for cell in cells) + " |"
