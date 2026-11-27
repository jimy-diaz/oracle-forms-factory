"""Extracción de reglas del perfil 'funcionalidades': una llamada de agente por grupo de funcionalidades."""
import json
import re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from factory.agent_runner import AgentCall, AgentError, run_with_validation
from factory.config import FACTORY_ROOT, MAX_PARALELO, RunParams
from factory.perfil_funcionalidades import catalog_rns, group_catalog_name, group_excerpt_name, groups_for
from factory.rules_schema import CAMPOS_RAW, load_json_list, validate_rules
from factory.step_cache import StepCache, digest_of

AGENT_PROMPT = FACTORY_ROOT / "agents" / "extract_func.md"
RN_TAG_RE = re.compile(r"RN-\d+")


def group_output(params: RunParams, position: int) -> Path:
    """Archivo JSON con las reglas del grupo número 'position' (base 1)."""
    return params.run_dir / f"rules_raw_forma_g{position}.json"


def rn_coverage_errors(group_text: str, rules: list[dict]) -> list[str]:
    """Todo RN del catálogo del grupo debe figurar en el doc_rn de alguna regla."""
    covered = set(RN_TAG_RE.findall(" ".join(str(rule.get("doc_rn") or "") for rule in rules)))
    return [
        f"{rn}: el catálogo del grupo lo lista y ninguna regla lo cubre (doc_rn); "
        "regístralo, con tipo 'ui' si es de pantalla"
        for rn in catalog_rns(group_text)
        if rn not in covered
    ]


def _prompt(params: RunParams, position: int, group: tuple[str, ...]) -> str:
    """Instrucción corta para el extractor de un grupo; el detalle vive en su prompt."""
    sources = params.run_dir / "sources"
    return (
        f"Forma: {params.forma}. Funcionalidades de esta llamada: {', '.join(group)}. "
        f"Alcance total del paquete: {', '.join(params.alcance)} (las que no son tuyas las extrae otra llamada).\n"
        f"Lee COMPLETO {sources / group_excerpt_name(position)}, {sources / group_catalog_name(position)} "
        f"y {sources / 'doc_excerpt.md'}; "
        f"índice de código: {sources / 'pack_index.md'}, unidades en {sources / 'pack'}. "
        f"El .fmt completo está en {params.fmt_path} (úsalo con grep si necesitas más contexto).\n"
        f"Prefijo de ids: R-G{position}-. Escribe el resultado en {group_output(params, position)}."
    )


def _digest(params: RunParams, position: int) -> str:
    """Huella de las entradas de un grupo: prompt del agente, documentación y código."""
    sources = params.run_dir / "sources"
    return digest_of(
        AGENT_PROMPT, sources / group_excerpt_name(position), sources / group_catalog_name(position),
        sources / "doc_excerpt.md", sources / "pack_index.md",
        *sorted((sources / "pack").glob("*.pl")),
    )


def _extract_group(params: RunParams, position: int, group: tuple[str, ...]) -> None:
    """Corre el agente de un grupo y valida su salida (esquema, ids con prefijo y cobertura del catálogo)."""
    output = group_output(params, position)
    output.unlink(missing_ok=True)
    group_text = (params.run_dir / "sources" / group_catalog_name(position)).read_text(encoding="utf-8")

    def validate() -> list[str]:
        try:
            rules = load_json_list(output)
        except ValueError as error:
            return [str(error)]
        errors = validate_rules(rules, CAMPOS_RAW, params.alcance)
        errors += [f"{r.get('id')}: el id debe iniciar con R-G{position}-" for r in rules if not str(r.get("id", "")).startswith(f"R-G{position}-")]
        return errors or rn_coverage_errors(group_text, rules)

    call = AgentCall("factory-extract-func", _prompt(params, position, group), params.run_dir / "logs" / f"extract_g{position}.log", output)
    run_with_validation(call, validate)


def run_extract_groups(params: RunParams, merged_path: Path) -> Path:
    """Extrae las reglas de todos los grupos en paralelo (con caché por grupo) y escribe la unión en merged_path.

    Raises:
        AgentError: si algún grupo no cumple el esquema o la cobertura tras los reintentos.
    """
    groups = groups_for(params)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    pending = [
        (position, group)
        for position, group in enumerate(groups, start=1)
        if not cache.is_fresh(f"extract_g{position}", _digest(params, position), [group_output(params, position)])
    ]
    with ThreadPoolExecutor(max_workers=MAX_PARALELO) as pool:
        futures = {position: pool.submit(_extract_group, params, position, group) for position, group in pending}
    failed = {position: future.exception() for position, future in futures.items() if future.exception()}
    for position, future in futures.items():
        if position not in failed:
            cache.record(f"extract_g{position}", _digest(params, position))
    if failed:
        first = min(failed)
        raise AgentError(f"{len(failed)} grupo(s) fallaron; el primero, G{first}: {failed[first]}")
    merged = [rule for position in range(1, len(groups) + 1) for rule in load_json_list(group_output(params, position))]
    merged_path.write_text(json.dumps(merged, indent=2, ensure_ascii=False), encoding="utf-8")
    return merged_path
