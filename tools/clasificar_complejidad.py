"""Clasifica los casos en plantilla de un paquete por complejidad de ejecución (de menor a mayor).

Solo lee artefactos de la corrida; escribe `CLASIFICACION_COMPLEJIDAD.md` y `.json` en ella.
Uso: python -X utf8 tools/clasificar_complejidad.py --run runs/<corrida> [--run ...]
"""
import argparse
import json
from collections import Counter, defaultdict
from pathlib import Path

NIVELES = {
    1: ("N1 · Consulta con rechazo o aviso", "Solo lectura: barrido de PRC_CONSULTAR_SOLICITUD y armador de escenario."),
    2: ("N2 · Consulta con resultado 0 y oráculo SQL", "Solo lectura: Spec con SELECT como oráculo."),
    3: ("N3 · Escritura con rechazo de validación", "Operación que escribe pero rechaza antes: ROLLBACK, barrera ZZ, dato elegido uno a uno."),
    4: ("N4 · Éxito con escritura (COMMIT)", "Ensayo con ROLLBACK, luego newman con COMMIT controlado en DEV."),
    5: ("N5 · Requiere referencia o revisión humana", "Cálculo sin esperado independiente, lógica de pantalla, rutina externa."),
    6: ("N6 · No automatizable en DEV", "Falla de base, rutina vacía, inalcanzable o bloqueado por un defecto."),
}


def level_of(case: dict, reason: dict | None) -> int:
    """Nivel de complejidad (1 a 6) según operación, código esperado y motivo vigente."""
    category = (reason or {}).get("categoria", "sin_motivo")
    ops = case.get("operaciones") or []
    code = (case.get("esperado") or {}).get("codigo", 0)
    reads = "PRC_CONSULTAR_SOLICITUD" in ops
    if category in {"falla_de_base", "rutina_vacia", "inalcanzable", "defecto"}:
        return 6
    if category in {"calculo", "pantalla", "integracion_externa"}:
        return 5
    if category in {"exito_escritura", "riesgo_commit"}:
        return 4
    if reads:
        return 2 if code == 0 else 1
    return 4 if code == 0 else 3


def classify(run: Path) -> dict:
    """Devuelve los casos en plantilla agrupados por nivel."""
    load = lambda name: json.loads((run / name).read_text(encoding="utf-8"))  # noqa: E731
    derived = {c["id"]: c for c in load("casos_prueba.json")["casos"]}
    done = {c["caso"] for c in load("pruebas_ejecutadas.json")}
    evidence_file = run / "evidencias_exito.json"
    done |= set(json.loads(evidence_file.read_text(encoding="utf-8"))["casos"]) if evidence_file.exists() else set()
    reasons = load("motivos_no_ejecutables.json")["casos"]
    checks_file = run / "verificaciones_codigo.json"
    checked = set(json.loads(checks_file.read_text(encoding="utf-8"))["casos"]) if checks_file.exists() else set()
    not_applicable_file = run / "no_aplica_api.json"
    not_applicable = (set(json.loads(not_applicable_file.read_text(encoding="utf-8"))["casos"]) if not_applicable_file.exists()
                      else set())
    out: dict[int, list[dict]] = defaultdict(list)
    for case_id, case in derived.items():
        if case_id in done or case_id in checked or case_id in not_applicable:
            continue
        reason = reasons.get(case_id)
        level = level_of(case, reason)
        out[level].append({"id": case_id, "regla": case.get("regla"), "esperado": (case.get("esperado") or {}).get("codigo"),
                           "operaciones": case.get("operaciones"), "motivo_categoria": (reason or {}).get("categoria", "sin_motivo"),
                           "motivo": (reason or {}).get("motivo", "")})
    return {"corrida": run.name, "ejecutados": len(done), "verificados_codigo": len(checked - done), "total": len(derived),
            "no_aplica_api": len(not_applicable - done - checked), "niveles": dict(sorted(out.items()))}


def write_report(run: Path, result: dict) -> None:
    """Escribe el informe en markdown y json dentro de la corrida."""
    (run / "CLASIFICACION_COMPLEJIDAD.json").write_text(json.dumps(result, ensure_ascii=False, indent=1), encoding="utf-8")
    lines = [f"# Casos pendientes por complejidad: {result['corrida']}", "",
             f"Ejecutados: {result['ejecutados']} de {result['total']}; verificados por código (no cuentan como ejecutados): "
             f"{result.get('verificados_codigo', 0)}; no aplican a la API (DA-47, fuera del total): {result.get('no_aplica_api', 0)}. "
             "Documento generado por `tools/clasificar_complejidad.py`.", ""]
    for level, items in result["niveles"].items():
        title, how = NIVELES[level]
        cats = Counter(i["motivo_categoria"] for i in items)
        lines += [f"## {title} ({len(items)})", "", how, "", "Motivos vigentes: " + ", ".join(f"{k} {v}" for k, v in cats.most_common()), ""]
        lines += [f"- `{i['id']}` (esperado {i['esperado']}): {i['motivo'][:140]}" for i in items]
        lines.append("")
    (run / "CLASIFICACION_COMPLEJIDAD.md").write_text("\n".join(lines), encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--run", action="append", required=True)
    for run_arg in parser.parse_args().run:
        run = Path(run_arg)
        result = classify(run)
        write_report(run, result)
        print(run.name, {level: len(items) for level, items in result["niveles"].items()})


if __name__ == "__main__":
    main()
