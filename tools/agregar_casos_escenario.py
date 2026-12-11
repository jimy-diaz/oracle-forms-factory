"""Agrega un lote de casos (JSON) a escenario_pruebas.json de una corrida, con copia previa y sin duplicar.

El lote es un JSON con una lista `casos` en el mismo formato del escenario (ver el docstring de factory/test_scenario.py).
Antes de escribir comprueba que cada caso tenga `id`, que el id no esté ya en el escenario y, si el caso no existe en
casos_prueba.json, que traiga `operacion` y `esperado`. Un caso que ejecuta una operación que escribe debe esperar un
rechazo y traer la segunda barrera si es del registro (un concepto inexistente, ver la skill factory-rule-tests).

Uso: python -X utf8 tools/agregar_casos_escenario.py <lote.json> [--corrida NOMBRE] [--aplicar] [--reemplazar]
Sin --aplicar solo valida. Con --reemplazar sustituye los casos que ya existan con el mismo id.
"""
import argparse
import json
import shutil
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
REGISTER = "PRC_REGISTRAR_SINIESTRO"
BARRIER_CONCEPT = "ZZ"


def load(path: Path) -> dict:
    """Lee un JSON UTF-8; acepta el BOM que agrega Set-Content de PowerShell."""
    return json.loads(path.read_text(encoding="utf-8-sig"))


def check_lot(lot: list[dict], scenario: dict, catalog: dict[str, dict], replace: bool) -> list[str]:
    """Problemas del lote; una lista vacía significa que se puede agregar."""
    problems, known, seen = [], {item["id"] for item in scenario["casos"]}, set()
    for case in lot:
        case_id = case.get("id")
        if not case_id:
            problems.append("un caso no trae id")
            continue
        if case_id in seen:
            problems.append(f"{case_id}: repetido en el lote")
        seen.add(case_id)
        if case_id in known and not replace:
            problems.append(f"{case_id}: ya está en el escenario (usa --reemplazar)")
        base = catalog.get(case_id)
        if base is None and not (case.get("operacion") and case.get("esperado")):
            problems.append(f"{case_id}: no está en casos_prueba.json y no trae operacion y esperado")
        operation = case.get("operacion") or (base or {}).get("operaciones", [""])[0]
        expected = (case.get("esperado") or (base or {}).get("esperado") or {}).get("codigo")
        if operation in scenario.get("operaciones_con_rollback", []):
            if expected == 0:
                problems.append(f"{case_id}: {operation} con esperado 0 escribiría; no se agrega")
            if operation == REGISTER and not any(c.get("CNCPTO_VLOR") == BARRIER_CONCEPT for c in case.get("conceptos", [])):
                problems.append(f"{case_id}: el registro necesita la segunda barrera (concepto {BARRIER_CONCEPT})")
        if not case.get("datos"):
            problems.append(f"{case_id}: falta `datos` (de dónde sale cada valor)")
    return problems


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("lote")
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--aplicar", action="store_true")
    parser.add_argument("--reemplazar", action="store_true")
    parser.add_argument("--quitar", help="ids a retirar del escenario, separados por coma (se aplica antes de agregar)")
    args = parser.parse_args()
    run_dir = ROOT / "runs" / args.corrida
    target = run_dir / "escenario_pruebas.json"
    scenario = load(target)
    catalog = {case["id"]: case for case in load(run_dir / "casos_prueba.json")["casos"]}
    lot = load(Path(args.lote))["casos"]
    removed = set(args.quitar.split(",")) if args.quitar else set()
    missing = removed - {item["id"] for item in scenario["casos"]}
    if missing:
        raise SystemExit(f"[lote] no están en el escenario: {sorted(missing)}")
    scenario["casos"] = [item for item in scenario["casos"] if item["id"] not in removed]
    problems = check_lot(lot, scenario, catalog, args.reemplazar)
    for problem in problems:
        print(f"[lote] {problem}")
    if problems:
        raise SystemExit(f"[lote] {len(problems)} problemas: no se escribe nada")
    print(f"[lote] {len(lot)} casos válidos; se retiran {len(removed)}")
    if not args.aplicar:
        return
    shutil.copy2(target, target.with_name(f"escenario_pruebas.json.bak_{datetime.now():%Y%m%dT%H%M%S}"))
    ids = {case["id"] for case in lot}
    scenario["casos"] = [item for item in scenario["casos"] if item["id"] not in ids] + lot
    target.write_text(json.dumps(scenario, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"[lote] agregados a {target.name}; copia previa guardada")


if __name__ == "__main__":
    main()
