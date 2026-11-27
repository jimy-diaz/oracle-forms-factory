"""Fase 3 (Diseñar): el agente diseña el paquete; el código valida y genera design.md."""
import json
import sys
from pathlib import Path

from factory.agent_runner import AgentCall, run_with_validation
from factory.briefs import write_design_brief
from factory.config import FACTORY_ROOT, PERFIL_FUNCIONALIDADES, RunParams
from factory.db_dictionary import DICTIONARY_FILE
from factory.design_check import check_design, render_section
from factory.design_schema import load_json_object, validate_design
from factory.gates import is_gate_valid
from factory.objects_phase import OBJECTS_FILE, PENDING_FILE
from factory.rules_schema import load_json_list
from factory.step_cache import StepCache, digest_of

DESIGN_FILE = "design.json"
DESIGN_DOC = "design.md"
AGENT_PROMPT = FACTORY_ROOT / "agents" / "design.md"
AGENT_PROMPT_FUNCIONALIDADES = FACTORY_ROOT / "agents" / "design_funcionalidades.md"


def _agent_for(params: RunParams) -> tuple[str, Path]:
    """Agente y prompt del diseñador según el perfil de la corrida."""
    if params.perfil == PERFIL_FUNCIONALIDADES:
        return "factory-design-func", AGENT_PROMPT_FUNCIONALIDADES
    return "factory-design", AGENT_PROMPT


def _design_prompt(params: RunParams, brief: Path) -> str:
    """Instrucción corta para el agente diseñador; el brief es autocontenido."""
    requirement = f"Requerimiento: {params.requerimiento_copy}\n" if params.requerimiento else ""
    scope_label = "Funcionalidades" if params.perfil == PERFIL_FUNCIONALIDADES else "Novedades"
    return (
        f"Paquete a diseñar: {params.paquete}. {scope_label}: {', '.join(params.alcance)}.\n"
        f"Lee SOLO este brief, que ya incluye el catálogo aprobado, las convenciones y las decisiones del aprobador: {brief}\n"
        f"{requirement}"
        f"Escribe el diseño en {params.run_dir / DESIGN_FILE}."
    )


def run_design(params: RunParams) -> Path:
    """Fase 3: diseña el paquete. Exige el Gate 1 vigente.

    Raises:
        ValueError: si el Gate 1 no está aprobado o rules.json cambió después de aprobarse.
        AgentError: si el diseño no pasa la validación tras los reintentos.
    """
    if not is_gate_valid(params.run_dir, "gate1"):
        raise ValueError("Gate 1 no vigente: aprueba rules.json con --fase aprobar antes de diseñar")
    rules = load_json_list(params.run_dir / "rules.json")
    output = params.run_dir / DESIGN_FILE
    if output.exists() and is_gate_valid(params.run_dir, "gate2") and not params.forzar:
        return render_design(params)
    _require_database_inputs(params)
    brief = write_design_brief(params, rules)
    agent, prompt_path = _agent_for(params)
    digest = digest_of(brief, prompt_path)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    if cache.is_fresh("design", digest, [output]):
        return render_design(params)
    output.unlink(missing_ok=True)

    def validate() -> list[str]:
        try:
            return validate_design(load_json_object(output), rules)
        except ValueError as error:
            return [str(error)]

    call = AgentCall(agent, _design_prompt(params, brief), params.run_dir / "logs" / "design.log", output)
    run_with_validation(call, validate)
    cache.record("design", digest)
    return render_design(params)


def _require_database_inputs(params: RunParams) -> None:
    """El diseñador necesita las columnas reales y los efectos de la base; sin ellos inventa nombres.

    Raises:
        ValueError: si faltan db_dictionary.json u objetos_bd.json y no se pidió --sin-bd.
    """
    if params.sin_bd:
        return
    missing = [name for name in (DICTIONARY_FILE, OBJECTS_FILE) if not (params.run_dir / name).exists()]
    if missing:
        raise ValueError(
            f"Faltan {', '.join(missing)}: sin ellos el diseño inventa nombres de columnas. "
            "Ejecuta --fase inventario, --fase diccionario (pasos 2 a 4 de la receta) y --fase objetos_bd, o usa --sin-bd para diseñar sin ellos"
        )
    pending_path = params.run_dir / PENDING_FILE
    pending = json.loads(pending_path.read_text(encoding="utf-8")).get("tablas_sin_diccionario", []) if pending_path.exists() else []
    if pending:
        print(f"[AVISO] {len(pending)} tablas de la cascada no están en el diccionario ({PENDING_FILE}); el diseño no verá sus triggers", file=sys.stderr)


def render_design(params: RunParams) -> Path:
    """Genera design.md (para revisión humana en el Gate 2) a partir de design.json."""
    design = json.loads((params.run_dir / DESIGN_FILE).read_text(encoding="utf-8"))
    lines = [f"# Diseño: {params.paquete}\n", f"Transacción: {design['transaccion']}\n"]
    lines += _table("Entrada (T_ENTRADA)", ("nombre", "tipo", "obligatorio", "default", "descripcion"), design["entrada"])
    if design.get("tipos"):
        lines += _table("Tipos adicionales", ("nombre", "tipo", "campos", "elemento", "descripcion"), _flatten_types(design["tipos"]))
    lines += _table("Constantes", ("nombre", "tipo", "valor", "descripcion"), design["constantes"])
    if design.get("dependencias_externas"):
        lines += _table(
            "Llamadas a otros paquetes", ("paquete", "procedimiento", "firma", "reglas", "descripcion"), design["dependencias_externas"]
        )
    lines += _table("Códigos de resultado", ("codigo", "constante", "categoria", "http", "reglas", "descripcion"), design["codigos"])
    lines += _table("Procedimientos", ("seccion", "nombre", "visibilidad", "reglas", "sentencias_sql", "llama_a", "descripcion"), _sorted(design))
    lines += _table("Decisiones abiertas (resolver en el Gate 2)", ("id", "pregunta", "propuesta", "reglas"), design["decisiones_abiertas"])
    lines += render_section(check_design(design, params.run_dir))
    target = params.run_dir / DESIGN_DOC
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return target


def _flatten_types(types: list[dict]) -> list[dict]:
    """Tipos adicionales con sus campos en una sola celda, para la tabla de design.md."""
    return [
        {**item, "campos": ", ".join(f"{c['nombre']} {c['tipo']}" for c in item.get("campos", []))}
        for item in types
    ]


def _sorted(design: dict) -> list[dict]:
    """Procedimientos ordenados por sección (privado a público)."""
    return sorted(design["procedimientos"], key=lambda proc: (proc["seccion"], proc["nombre"]))


def _table(title: str, columns: tuple[str, ...], rows: list[dict]) -> list[str]:
    """Tabla markdown con título."""
    lines = [f"## {title}\n", "| " + " | ".join(columns) + " |", "|" + "---|" * len(columns)]
    lines += ["| " + " | ".join(_cell(row.get(col)) for col in columns) + " |" for row in rows]
    return lines + [""]


def _cell(value: object) -> str:
    """Escapa un valor para una celda de tabla markdown."""
    if isinstance(value, list):
        value = ", ".join(str(item) for item in value)
    return str(value if value is not None else "-").replace("|", "\\|").replace("\n", " ")
