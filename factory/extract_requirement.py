"""Extracción de reglas desde un requerimiento (documento de especificación) y fusión con las de la forma."""
import re
from pathlib import Path

from factory.agent_runner import AgentCall, run_with_validation
from factory.config import FACTORY_ROOT, RunParams
from factory.rules_schema import CAMPOS_RAW, load_json_list, validate_rules
from factory.step_cache import StepCache, digest_of

REQ_FILE = "rules_raw_req.json"
FORM_INDEX_FILE = "forma_rules_index.md"
AGENT_PROMPT = FACTORY_ROOT / "agents" / "extract_req.md"
CODE_ROW_RE = re.compile(r"(?m)^\|\s*(\d{4})\s*\|")
INDEX_DESCRIPTION_CHARS = 170


def write_form_index(params: RunParams, form_rules: list[dict]) -> Path:
    """Índice breve de las reglas ya extraídas de la forma, para que el extractor del requerimiento no las duplique."""
    lines = ["# Reglas ya extraídas de la forma (no las repitas; si el requerimiento las cambia, usa REEMPLAZA <id>)\n"]
    for rule in form_rules:
        lines.append(
            f"- {rule['id']} [{rule['tipo']}] {str(rule['descripcion'])[:INDEX_DESCRIPTION_CHARS]}"
            f" | cond: {str(rule['condicion'])[:90]}"
        )
    target = params.run_dir / FORM_INDEX_FILE
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return target


def requirement_codes(text: str) -> set[str]:
    """Códigos de resultado que el requerimiento lista como primera columna de una tabla."""
    return set(CODE_ROW_RE.findall(text))


def code_coverage_errors(params: RunParams, rules: list[dict]) -> list[str]:
    """Todo código de resultado del requerimiento debe aparecer en alguna regla (condición, mensaje o descripción)."""
    codes = requirement_codes(params.requerimiento_copy.read_text(encoding="utf-8"))
    text = " ".join(f"{r.get('condicion', '')} {r.get('mensaje', '')} {r.get('descripcion', '')}" for r in rules)
    return [
        f"Ninguna regla menciona el código de resultado {code} que lista el requerimiento; "
        "agrégalo a la condición de la regla que lo produce (p.ej. '=> codigo 1017')"
        for code in sorted(codes)
        if code not in text
    ]


def _request_prompt(params: RunParams) -> str:
    """Instrucción corta para el extractor del requerimiento."""
    run_dir = params.run_dir
    return (
        f"Novedades en alcance: {', '.join(params.alcance)}. Paquete objetivo: {params.paquete}.\n"
        f"Requerimiento (léelo COMPLETO, por tramos con offset hasta el final): {params.requerimiento_copy}\n"
        f"Reglas ya extraídas de la forma (no las repitas): {run_dir / FORM_INDEX_FILE}\n"
        f"El código de la forma está en {run_dir / 'sources' / 'pack'} (índice: {run_dir / 'sources' / 'pack_index.md'}) "
        f"y el .fmt completo en {params.fmt_path}; consúltalos solo para contrastar una regla.\n"
        f"Escribe el resultado en {run_dir / REQ_FILE}."
    )


def run_extract_requirement(params: RunParams, form_rules: list[dict]) -> Path:
    """Extrae las reglas del requerimiento (llamada aparte del agente) y devuelve la ruta del JSON.

    Raises:
        AgentError: si la salida no cumple el esquema o no cubre los códigos del requerimiento.
    """
    output = params.run_dir / REQ_FILE
    index = write_form_index(params, form_rules)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    digest = digest_of(AGENT_PROMPT, params.requerimiento_copy, index)
    if cache.is_fresh("extract_req", digest, [output]):
        return output
    output.unlink(missing_ok=True)
    form_ids = {rule["id"] for rule in form_rules}

    def validate() -> list[str]:
        try:
            rules = load_json_list(output)
        except ValueError as error:
            return [str(error)]
        errors = validate_rules(rules, CAMPOS_RAW, params.alcance)
        errors += [f"{r['id']}: id ya usado por una regla de la forma" for r in rules if r.get("id") in form_ids]
        return errors or code_coverage_errors(params, form_rules + rules)

    call = AgentCall("factory-extract-req", _request_prompt(params), params.run_dir / "logs" / "extract_req.log", output)
    run_with_validation(call, validate)
    cache.record("extract_req", digest)
    return output


def merge_raw(form_rules: list[dict], requirement_rules: list[dict]) -> list[dict]:
    """Une las reglas de la forma y las del requerimiento sin modificarlas."""
    return form_rules + requirement_rules
