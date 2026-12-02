"""Prueba A/B del recorte de briefs: genera una sección en una copia de la corrida y la evalúa sin tocar la corrida real.

Pasos:
1. Copia la corrida (y las de su misma forma, para los paquetes hermanos) a `<destino>/`, si no está copiada.
2. Con `SAI_BRIEF_CODIGO=<modo>`, escribe el brief de la sección en la copia y la genera con el agente (sin caché).
3. Ensambla el `.pkb` de la copia con esa sección y las demás tal como están, y ejecuta `verify` sobre la copia.
4. Escribe `<destino>/ab_resultado.json` con el tamaño del brief, los hallazgos de `verify`, los `-- PENDIENTE` y la lógica
   medida de los procedimientos de la sección.

No escribe en `runs/` ni en la base de datos. Uso:
    python tools/ab_brief.py <CORRIDA> <ALCANCE> <SECCION> <completo|compacto> <destino>
"""
import json
import os
import re
import shutil
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import RunParams  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"


def copy_runs(run_name: str, destination: Path) -> Path:
    """Copia la corrida y sus hermanas de la misma forma (sin logs ni respaldos) y devuelve la ruta de la copia."""
    form = run_name.split("__", 1)[0]
    for source in RUNS.glob(f"{form}__*"):
        target = destination / source.name
        if not target.exists():
            shutil.copytree(source, target, ignore=shutil.ignore_patterns("logs", "respaldos_bd", "respaldo_manual_*"))
    return destination / run_name


def params_for(copy_dir: Path, scope: str) -> RunParams:
    """Parámetros de corrida que apuntan a la copia en lugar de `runs/`."""
    form, package = copy_dir.name.split("__", 1)

    class CopyParams(RunParams):
        @property
        def run_dir(self) -> Path:
            return copy_dir

    return CopyParams(forma=form, alcance=tuple(scope.split(",")), paquete=package)


def evaluate(params: RunParams, section: int, seconds: float, brief: Path) -> dict:
    """Mide la sección generada y el reporte de verify de la copia."""
    from factory.verify_phase import run_verify
    from tools.medir_logica import measure

    part = params.run_dir / "output" / "parts" / f"sec_{section}.sql"
    text = part.read_text(encoding="utf-8")
    try:
        run_verify(params)
    except ValueError:
        pass  # verify falla si hay hallazgos; el reporte queda escrito
    report = (params.run_dir / "report.md").read_text(encoding="utf-8")
    total = re.search(r"Hallazgos: (\d+)", report)
    failing = re.findall(r"^\| (.+?) \| (\d+) \| FALLA \|$", report, re.MULTILINE)
    rows = measure(text)
    return {
        "modo": os.environ.get("AB_MODO", os.environ.get("SAI_BRIEF_CODIGO", "completo")), "seccion": section, "segundos": round(seconds),
        "brief_kb": brief.stat().st_size // 1024, "seccion_kb": len(text) // 1024,
        "hallazgos_verify": int(total.group(1)) if total else None, "controles_con_falla": dict((n, int(c)) for n, c in failing),
        "pendientes": len(re.findall(r"--\s*PENDIENTE", text)),
        "procedimientos": len(rows), "lineas_codigo": sum(r["lineas"] for r in rows), "sql": sum(r["sql"] for r in rows),
        "decisiones": sum(r["decisiones"] for r in rows),
        "por_procedimiento": {r["nombre"]: {"lineas": r["lineas"], "sql": r["sql"], "decisiones": r["decisiones"]} for r in rows},
    }


def main() -> None:
    """Ejecuta la prueba para una sección y un modo."""
    run_name, scope, section, mode, destination = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4], Path(sys.argv[5])
    reuse = mode == "actual"  # evalúa la sección que ya existe (generada con el brief completo), sin llamar al agente
    os.environ["AB_MODO"] = mode
    os.environ["SAI_BRIEF_CODIGO"] = "completo" if reuse else mode
    from factory.briefs import load_rules, write_section_brief
    from factory.design_schema import load_json_object
    from factory.generate_phase import _assemble_body, _generate_section
    from factory.generate_guard import section_numbers
    from factory.step_cache import StepCache

    params = params_for(copy_runs(run_name, destination), scope)
    design = load_json_object(params.run_dir / "design.json")
    rules = load_rules(params)
    started = time.time()
    if not reuse:
        _generate_section(params, design, rules, section, StepCache(params.run_dir / ".cache.json", enabled=False))
    seconds = time.time() - started
    _assemble_body(params, section_numbers(params))
    brief = write_section_brief(params, design, rules, section)
    result = evaluate(params, section, seconds, brief)
    (destination / "ab_resultado.json").write_text(json.dumps(result, indent=1, ensure_ascii=False), encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k != "por_procedimiento"}, ensure_ascii=False))


if __name__ == "__main__":
    main()
