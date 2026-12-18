"""Reparte los casos en plantilla de la forma en olas de esfuerzo (de menor a mayor).

Parte de `CLASIFICACION_COMPLEJIDAD.json` de cada corrida (ver `clasificar_complejidad.py`) y
escribe `PLAN_OLAS_<FORMA>.md` en la raíz. Solo lee artefactos; no toca la base.
Uso: python -X utf8 tools/clasificar_olas.py --forma IRGSTROSNSTROS
"""
import argparse
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RUNS = {"RG": "PKG_RGSTRO_SNSTROS", "LQ": "PKG_LQDCN_SNSTROS"}

OLAS = {
    1: ("Ola 1 · Esfuerzo bajo", "El agente solo, con SELECT y consulta con ROLLBACK. Sin escritura ni terceros.",
        "armar_comportamiento_consulta.py (Spec con oráculo SELECT) y ejecutar_pruebas"),
    2: ("Ola 2 · Esfuerzo bajo-medio", "El agente solo: valores guardados con oráculo, o ensayo de éxito con ROLLBACK de a un caso.",
        "armar_comportamiento_consulta.py, ensayar_liquidacion.py, skill factory-exito-controlado"),
    3: ("Ola 3 · Esfuerzo medio", "Una búsqueda de datos dirigida desbloquea varios casos a la vez; puede pedir una decisión o una semilla.",
        "barrer_consulta.py --extra, medir_alta_vigente.py, trazar_caso.py"),
    4: ("Ola 4 · Esfuerzo alto", "Cálculo: exige un resultado de referencia independiente (la forma original) y a una persona con acceso a la forma.",
        "referencia_historica.py (método A/B), skill factory-referencia-calculo"),
    5: ("Ola 5 · Bloqueado por un tercero", "No hay dato en DEV: depende de DBA, dueño de una rutina o negocio. Se desbloquea con una petición, no con trabajo del agente.",
        "BORRADOR_*.sql para el DBA o PROPUESTA_*.md"),
    6: ("Ola 6 · No ejecutable en DEV", "Falla de base, rutina vacía, borrado físico, lógica de pantalla o dato personal. Se documenta el motivo; se revisa contra el código, no se ejecuta.",
        "Revisión de código; sin ejecución"),
}

# (corrida, caso) -> ola, para los casos donde el trabajo real difiere del nivel de la herramienta.
EXPLICIT: dict[tuple[str, str], int] = {}
EXPLICIT[("LQ", "TC-RN-093-1")] = 5  # cambiar seguro con COMMIT: lo autoriza la persona aprobadora
EXPLICIT[("LQ", "TC-RN-NEW-01-1")] = 5
EXPLICIT[("RG", "TC-RN-036-1")] = 3  # ensayo de alta en modo mixto con amparo básico a la mora
for case in ["TC-RN-213-1", "TC-RN-208-B-1", "TC-RN-219-A-1"]:
    EXPLICIT[("LQ", case)] = 5  # COMMIT autorizado por la persona o dato del DBA
EXPLICIT[("RG", "TC-RN-027-B-1")] = 5  # liquidación pagada de valor 0 sin aviso vigente: no existe
EXPLICIT[("RG", "TC-RN-NEW-27-1")] = 5  # ninguna solicitud de DEV toma la rama de cesión
EXPLICIT[("RG", "TC-RN-NEW-28-1")] = 5  # póliza SIMON nula en colectivas
EXPLICIT[("RG", "TC-RN-075-C-1")] = 6  # la salida no trae el amparo del aviso


def ola_of(short: str, item: dict, level: int) -> int:
    """Ola (1 a 6) de un caso en plantilla."""
    if (short, item["id"]) in EXPLICIT:
        return EXPLICIT[(short, item["id"])]
    category = item["motivo_categoria"]
    if category == "calculo":
        return 6 if item["motivo"].startswith("Cambio de mora") else 4
    if category in {"pantalla", "integracion_externa", "falla_de_base", "rutina_vacia", "inalcanzable", "defecto"}:
        return 6
    return 5


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--forma", default="IRGSTROSNSTROS")
    forma = parser.parse_args().forma
    plan: dict[int, list[tuple[str, dict]]] = {n: [] for n in OLAS}
    totals: dict[str, tuple[int, int]] = {}
    for short, package in RUNS.items():
        data = json.loads((ROOT / "runs" / f"{forma}__{package}" / "CLASIFICACION_COMPLEJIDAD.json").read_text(encoding="utf-8"))
        totals[short] = (data["ejecutados"], data.get("verificados_codigo", 0))
        for level, items in data["niveles"].items():
            for item in items:
                plan[ola_of(short, item, int(level))].append((short, item))
    done = sum(v[0] for v in totals.values())
    verified = sum(v[1] for v in totals.values())
    total = done + verified + sum(len(v) for v in plan.values())
    lines = [f"# Plan por olas de esfuerzo: {forma}", "",
             f"Generado por `tools/clasificar_olas.py`. Ejecutados {done} de {total}; verificados por lectura de código {verified} "
             f"(no cuentan como ejecutados); en plantilla {total - done - verified}.",
             "Las cifras de casos nuevos son una cota superior: un caso solo pasa a Ejecutado si corre en DEV con el esperado del catálogo.", "",
             "| Ola | Casos | RGSTRO | LQDCN | Acumulado si se completa |", "|---|---|---|---|---|"]
    running = done
    for n, (title, _, _) in OLAS.items():
        rg = sum(1 for s, _i in plan[n] if s == "RG")
        lq = len(plan[n]) - rg
        running += len(plan[n]) if n <= 5 else 0
        lines.append(f"| {title} | {len(plan[n])} | {rg} | {lq} | {running if n <= 5 else 'no aplica'} |")
    for n, (title, who, tools) in OLAS.items():
        lines += ["", f"## {title} ({len(plan[n])})", "", who, "", f"Herramientas: {tools}.", ""]
        cats = Counter(i["motivo_categoria"] for _s, i in plan[n])
        lines += ["Motivos: " + ", ".join(f"{k} {v}" for k, v in cats.most_common()), ""]
        for short, item in plan[n]:
            lines.append(f"- `{short}` `{item['id']}` (esperado {item['esperado']}): {item['motivo'][:150]}")
    (ROOT / f"PLAN_OLAS_{forma}.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print({n: len(v) for n, v in plan.items()})


if __name__ == "__main__":
    main()
