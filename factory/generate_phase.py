"""Fase 4 (Generar): especificación y secciones del cuerpo en paralelo; el código ensambla.

Al ensamblar, los campos de texto de los records privados del cuerpo (`T_CONTEXTO`) que reciben una columna más larga
se declaran con `TABLA.COLUMNA%TYPE` (`factory/field_sizes.py`). Los cambios quedan en `output/ajustes_tamano.json`.
"""
import json
import shutil
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from factory.agent_runner import AgentCall, AgentError, run_with_validation
from factory.briefs import load_rules, write_section_brief, write_spec_brief
from factory.config import FACTORY_ROOT, MAX_PARALELO, SCHEMA, RunParams
from factory.design_schema import load_json_object
from factory.field_sizes import SIZES_FILE, fix_private_record_fields, load_sizes
from factory.gates import is_gate_valid
from factory.generate_guard import assembled_body, guard_manual_edits, record_generated
from factory.plsql_scan import find_definitions
from factory.step_cache import StepCache, digest_of

AGENT = "factory-generate"
AGENT_PROMPT = FACTORY_ROOT / "agents" / "generate.md"
FIRST_SECTION = 1
SIZE_ADJUSTMENTS_FILE = "ajustes_tamano.json"
AGENT_COPY_DIR = "agente"  # copia intacta de lo que escribió el agente: base de la métrica de corrección manual


def output_dir(params: RunParams) -> Path:
    """Carpeta con el código generado."""
    return params.run_dir / "output"


def spec_path(params: RunParams) -> Path:
    """Ruta de la especificación generada."""
    return output_dir(params) / f"{params.paquete}.pks"


def body_path(params: RunParams) -> Path:
    """Ruta del cuerpo ensamblado."""
    return output_dir(params) / f"{params.paquete}.pkb"


def section_path(params: RunParams, section: int) -> Path:
    """Ruta de la parte del cuerpo para una sección."""
    return output_dir(params) / "parts" / f"sec_{section}.sql"


def run_generate(params: RunParams) -> Path:
    """Fase 4: genera .pks y .pkb. Exige los Gates 1 y 2 vigentes.

    Orden: (especificación ∥ sección 1) y luego (secciones restantes en paralelo). Las secciones
    cuyo brief no cambió se reutilizan de la caché.

    Raises:
        ValueError: si algún gate no está vigente.
        AgentError: si alguna llamada falla; las demás terminan y quedan en caché.
    """
    for gate in ("gate1", "gate2"):
        if not is_gate_valid(params.run_dir, gate):
            raise ValueError(f"{gate} no vigente: aprueba el artefacto antes de generar")
    guard_manual_edits(params)
    design = load_json_object(params.run_dir / "design.json")
    rules = load_rules(params)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    sections = sorted({proc["seccion"] for proc in design["procedimientos"]})
    first = [lambda: _generate_spec(params, design, cache), lambda: _generate_section(params, design, rules, FIRST_SECTION, cache)]
    rest = [_section_task(params, design, rules, number, cache) for number in sections if number != FIRST_SECTION]
    _run_parallel(first)
    _run_parallel(rest)
    target = _assemble_body(params, sections)
    record_generated(params)
    return target


def _section_task(params: RunParams, design: dict, rules: list[dict], section: int, cache: StepCache) -> Callable[[], None]:
    """Tarea diferida para generar una sección."""
    return lambda: _generate_section(params, design, rules, section, cache)


def _run_parallel(tasks: list[Callable[[], None]]) -> None:
    """Ejecuta las tareas en paralelo; espera a todas y relanza el primer error."""
    with ThreadPoolExecutor(max_workers=MAX_PARALELO) as pool:
        futures = [pool.submit(task) for task in tasks]
    errors = [future.exception() for future in futures if future.exception()]
    if errors:
        raise AgentError(f"{len(errors)} tarea(s) fallaron; la primera: {errors[0]}")


def _generate_spec(params: RunParams, design: dict, cache: StepCache) -> None:
    """Genera la especificación y valida su contenido."""
    target = spec_path(params)
    brief = write_spec_brief(params, design)
    digest = digest_of(brief, AGENT_PROMPT)
    if cache.is_fresh("spec", digest, [target]):
        return
    target.unlink(missing_ok=True)
    required = [c["constante"] for c in design["codigos"]] + [c["nombre"] for c in design["constantes"]]
    required += [p["nombre"] for p in design["procedimientos"] if p["visibilidad"] == "publico"]
    required += ["T_ENTRADA", "T_RESULTADO"]

    def validate() -> list[str]:
        text = target.read_text(encoding="utf-8") if target.exists() else ""
        if not text:
            return [f"No existe o está vacío {target.name}"]
        return [f"Falta en la especificación: {name}" for name in required if name.upper() not in text.upper()]

    prompt = (
        f"Paquete: {SCHEMA}.{params.paquete}. Lee SOLO este brief (autocontenido): {brief}\n"
        f"Genera la ESPECIFICACION (.pks) y escríbela en {target}."
    )
    run_with_validation(AgentCall(AGENT, prompt, params.run_dir / "logs" / "generate_spec.log", target), validate)
    keep_agent_output(params, target)
    cache.record("spec", digest)


def _generate_section(params: RunParams, design: dict, rules: list[dict], section: int, cache: StepCache) -> None:
    """Genera una sección del cuerpo y valida que defina todo lo pedido."""
    target = section_path(params, section)
    brief = write_section_brief(params, design, rules, section)
    dependencies = _dependencies(params, section)
    digest = digest_of(brief, AGENT_PROMPT, *dependencies)
    step = f"sec_{section}"
    if cache.is_fresh(step, digest, [target]):
        return
    target.unlink(missing_ok=True)
    expected = [p["nombre"] for p in design["procedimientos"] if p["seccion"] == section]

    def validate() -> list[str]:
        text = target.read_text(encoding="utf-8") if target.exists() else ""
        defined = {d.name: d for d in find_definitions(text)}
        errors = [f"No está definido: {name}" for name in expected if name not in defined]
        errors += [
            f"Sobra {name}: no está en el diseño; elimínalo e incorpora su lógica dentro de quien lo usa"
            for name in defined
            if name not in expected
        ]
        return errors + [f"{n} no termina con 'END {n};'" for n, d in defined.items() if d.end == -1]

    log = params.run_dir / "logs" / f"generate_sec_{section}.log"
    run_with_validation(AgentCall(AGENT, _section_prompt(params, section, brief, target), log, target), validate)
    keep_agent_output(params, target)
    cache.record(step, digest)


def keep_agent_output(params: RunParams, target: Path) -> Path:
    """Copia a output/agente/ el archivo que el agente acaba de escribir y validar.

    Esa copia no se edita: `factory/quality_metrics.py` la compara con las partes y el cuerpo actuales para medir cuánto
    código se corrigió a mano (incluidas las correcciones aprobadas que se aplican a las partes).
    """
    copy = output_dir(params) / AGENT_COPY_DIR / target.name
    copy.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(target, copy)
    return copy


def _dependencies(params: RunParams, section: int) -> list[Path]:
    """Archivos de los que depende una sección además de su brief (la sección 1 no depende de nadie)."""
    if section == FIRST_SECTION:
        return []
    return [spec_path(params), section_path(params, FIRST_SECTION)]


def _section_prompt(params: RunParams, section: int, brief: Path, target: Path) -> str:
    """Instrucción corta para una sección."""
    reads = f"Lee SOLO este brief (autocontenido): {brief}\n"
    if section != FIRST_SECTION:
        reads += (
            f"Además lee la especificación {spec_path(params)} y la sección 1 {section_path(params, FIRST_SECTION)} "
            f"(contiene T_CONTEXTO y las utilidades; no la modifiques ni agregues campos).\n"
        )
    return (
        f"Paquete: {SCHEMA}.{params.paquete}.\n{reads}"
        f"Genera la SECCION {section} del cuerpo con los procedimientos del brief y escríbela en {target}."
    )


def _assemble_body(params: RunParams, sections: list[int]) -> Path:
    """Une las secciones en el .pkb con su cabecera y cierre, y ajusta los campos privados más cortos que su columna."""
    target = body_path(params)
    body = assembled_body(params, sections)
    sizes = load_sizes(params.run_dir)
    report = output_dir(params) / SIZE_ADJUSTMENTS_FILE
    if sizes is None:
        print(f"[generate] Aviso: sin {SIZES_FILE} no se ajustan los tamaños de T_CONTEXTO (ejecuta la fase tamanos y regenera)")
        report.unlink(missing_ok=True)
    else:
        body, changes = fix_private_record_fields(spec_path(params).read_text(encoding="utf-8"), body, sizes)
        report.write_text(json.dumps(changes, indent=1, ensure_ascii=False), encoding="utf-8")
        for change in changes:
            print(f"[generate] {change['record']}.{change['campo']}: {change['antes']} -> {change['despues']}")
    target.write_text(body, encoding="utf-8")
    return target
