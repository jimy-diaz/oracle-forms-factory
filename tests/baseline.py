"""Línea base de calidad por corrida: congela lo que el análisis ya logró y detecta regresiones.

Uso:
    python tests/baseline.py snapshot [--run FORMA__PAQUETE]   # congela la línea base en tests/baselines/
    python tests/baseline.py check [--run FORMA__PAQUETE]      # compara las corridas actuales contra la línea base

Una optimización del pipeline no debe perder capacidad de análisis: `check` falla si desaparece
una regla que aplica, una referencia de regla en el diseño, un procedimiento o una operación pública,
o si aumentan los hallazgos de `verify`. Lo que se agrega solo se informa.
"""
import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.gates import file_sha256, is_gate_valid  # noqa: E402

RUNS_DIR = ROOT / "runs"
BASELINES_DIR = Path(__file__).resolve().parent / "baselines"
FINDINGS_RE = re.compile(r"Hallazgos:\s*(\d+)")
# Conjuntos que no pueden perder elementos, con su descripción para el informe.
SET_KEYS = {
    "reglas_aplican": "reglas que aplican al paquete",
    "rn_documento": "RN del documento cubiertas",
    "referencias_diseno": "referencias de regla usadas por el diseño",
    "procedimientos": "procedimientos del diseño",
    "operaciones_publicas": "operaciones públicas",
}
# Conjuntos que se identifican por nombre: un diseño regenerado por el agente los cambia aunque cubra lo mismo.
NAME_KEYS = frozenset({"procedimientos", "operaciones_publicas"})


def _load(path: Path) -> object | None:
    """Lee un JSON; None si el archivo no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _findings(run_dir: Path) -> int | None:
    """Hallazgos de verify según report.md; None si no hay reporte."""
    report = run_dir / "report.md"
    match = FINDINGS_RE.search(report.read_text(encoding="utf-8")) if report.exists() else None
    return int(match.group(1)) if match else None


def snapshot_run(run_dir: Path) -> dict:
    """Extrae de los artefactos de una corrida las medidas que definen su capacidad de análisis."""
    rules = _load(run_dir / "rules.json") or []
    design = _load(run_dir / "design.json") or {"procedimientos": [], "decisiones_abiertas": []}
    procedures = design["procedimientos"]
    applying = [rule for rule in rules if rule.get("aplica_a_paquete")]
    design_path = run_dir / "design.json"
    return {
        "reglas_total": len(rules),
        "design_sha256": file_sha256(design_path) if design_path.exists() else None,
        "reglas_aplican": sorted(rule["id"] for rule in applying),
        "rn_documento": sorted({rule["doc_rn"] for rule in rules if rule.get("doc_rn")}),
        "procedimientos": sorted(proc["nombre"] for proc in procedures),
        "operaciones_publicas": sorted(proc["nombre"] for proc in procedures if proc["visibilidad"] == "publico"),
        "referencias_diseno": sorted({ref for proc in procedures for ref in proc["reglas"]}),
        "decisiones_abiertas": len(design["decisiones_abiertas"]),
        "hallazgos_verify": _findings(run_dir),
        "gate1_vigente": is_gate_valid(run_dir, "gate1"),
        "gate2_vigente": is_gate_valid(run_dir, "gate2"),
    }


def compare(base: dict, current: dict) -> tuple[list[str], list[str]]:
    """Compara una corrida contra su línea base.

    Si `design.json` cambió desde que se congeló la línea base (un rediseño), los nombres de procedimientos y de operaciones
    públicas no se comparan: un diseño regenerado los cambia aunque cubra lo mismo. Lo que sí se exige siempre es no perder
    reglas, RN ni referencias de regla en el diseño, y no aumentar los hallazgos de `verify`.

    Returns:
        (regresiones, avisos). Las regresiones hacen fallar `check`.
    """
    regressions: list[str] = []
    notes: list[str] = []
    redesigned = bool(base.get("design_sha256")) and current.get("design_sha256") != base["design_sha256"]
    if redesigned:
        notes.append("design.json cambió desde la línea base: no se comparan nombres de procedimientos ni de operaciones públicas; ejecuta snapshot tras aprobar el diseño")
    for key, label in SET_KEYS.items():
        if redesigned and key in NAME_KEYS:
            notes.append(f"{label}: {len(base[key])} -> {len(current[key])}")
            continue
        lost = sorted(set(base[key]) - set(current[key]))
        added = sorted(set(current[key]) - set(base[key]))
        if lost:
            regressions.append(f"Se perdieron {len(lost)} {label}: {', '.join(lost[:8])}{' ...' if len(lost) > 8 else ''}")
        if added:
            notes.append(f"Se agregaron {len(added)} {label}")
    old, new = base["hallazgos_verify"], current["hallazgos_verify"]
    if old is not None and (new is None or new > old):
        regressions.append(f"Hallazgos de verify: {old} -> {new}")
    for gate in ("gate1_vigente", "gate2_vigente"):
        if base[gate] and not current[gate]:
            notes.append(f"{gate[:5]} ya no está vigente (hay que aprobar de nuevo)")
    return regressions, notes


def _selected_runs(name: str | None) -> list[Path]:
    """Corridas a procesar: la indicada o todas las de runs/."""
    if not name and not RUNS_DIR.is_dir():
        return []  # checkout sin corridas (runs/ no se versiona): no hay nada que congelar ni comparar
    runs = [RUNS_DIR / name] if name else sorted(path for path in RUNS_DIR.iterdir() if path.is_dir())
    missing = [run for run in runs if not run.is_dir()]
    if missing:
        raise SystemExit(f"No existe la corrida: {missing[0].name}")
    return runs


def cmd_snapshot(name: str | None) -> int:
    """Congela la línea base de las corridas seleccionadas."""
    runs = _selected_runs(name)
    if not runs:
        print("No hay corridas en runs/: no se congeló ninguna línea base.")
        return 0
    BASELINES_DIR.mkdir(exist_ok=True)
    for run in runs:
        data = snapshot_run(run)
        (BASELINES_DIR / f"{run.name}.json").write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
        print(f"{run.name}: {len(data['reglas_aplican'])} reglas aplican, {len(data['procedimientos'])} procedimientos, hallazgos={data['hallazgos_verify']}")
    return 0


def cmd_check(name: str | None) -> int:
    """Compara las corridas con su línea base; devuelve 1 si hay regresiones."""
    runs = _selected_runs(name)
    if not runs:
        print("No hay corridas en runs/: nada que comparar (esto no valida ninguna corrida).")
        return 0
    failed = False
    for run in runs:
        baseline = _load(BASELINES_DIR / f"{run.name}.json")
        if baseline is None:
            print(f"{run.name}: sin línea base (ejecuta snapshot)")
            continue
        regressions, notes = compare(baseline, snapshot_run(run))
        print(f"{run.name}: {'REGRESION' if regressions else 'OK'}")
        for line in regressions:
            print(f"  [FALLA] {line}")
        for line in notes:
            print(f"  [aviso] {line}")
        failed = failed or bool(regressions)
    return 1 if failed else 0


def main(argv: list[str]) -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description="Línea base de calidad de las corridas")
    parser.add_argument("command", choices=("snapshot", "check"))
    parser.add_argument("--run", help="Carpeta de la corrida, p.ej. ORGSNVDDES__PKG_NVDDES_AMPRS")
    args = parser.parse_args(argv)
    return cmd_snapshot(args.run) if args.command == "snapshot" else cmd_check(args.run)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
