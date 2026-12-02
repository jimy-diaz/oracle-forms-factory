"""Compara por procedimiento las variantes de la prueba A/B de briefs (A = sección existente, A2 = brief completo de nuevo,
B = brief compacto). La variación A frente a A2 es el ruido propio del agente; B frente a A es el efecto del recorte más
ese ruido.

Uso: python tools/ab_comparar.py validacion_ab_2026-11-30
"""
import json
import re
import sys
from pathlib import Path

base = Path(sys.argv[1])
variants = {name: json.loads((base / name / "ab_resultado.json").read_text(encoding="utf-8")) for name in ("A", "A2", "B")}
procs = sorted(variants["A"]["por_procedimiento"])


def distance(left: dict, right: dict) -> int:
    """Diferencia absoluta de decisiones y sentencias SQL entre dos versiones del mismo procedimiento."""
    return abs(left["decisiones"] - right["decisiones"]) + abs(left["sql"] - right["sql"])


print("Totales:")
for name, result in variants.items():
    print(f"  {name:2}: brief {result['brief_kb']} KB, {result['lineas_codigo']} líneas, {result['sql']} SQL, "
          f"{result['decisiones']} decisiones, {result['pendientes']} PENDIENTE, verify {result['hallazgos_verify']} {result['controles_con_falla']}")
noise = effect = 0
print("\nProcedimientos con diferencias (líneas / SQL / decisiones):")
for proc in procs:
    rows = {name: variants[name]["por_procedimiento"].get(proc) for name in variants}
    if any(row is None for row in rows.values()):
        print(f"  {proc}: falta en {[n for n, r in rows.items() if r is None]}")
        continue
    a_a2, a_b = distance(rows["A"], rows["A2"]), distance(rows["A"], rows["B"])
    noise += a_a2
    effect += a_b
    if a_a2 or a_b:
        cells = "  ".join(f"{n}={r['lineas']}/{r['sql']}/{r['decisiones']}" for n, r in rows.items())
        print(f"  {proc:45} {cells}   |A-A2|={a_a2} |A-B|={a_b}")
print(f"\nDiferencia acumulada (SQL + decisiones): A frente a A2 = {noise}; A frente a B = {effect}")
for name in variants:
    text = (base / name / "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS" / "output" / "parts" / "sec_2.sql").read_text(encoding="utf-8")
    pending = [re.sub(r"\s+", " ", m).strip()[:150] for m in re.findall(r"--\s*PENDIENTE[^\n]*", text)]
    print(f"\n{name} PENDIENTE:", *(f"\n  - {p}" for p in pending) if pending else [" ninguno"])
