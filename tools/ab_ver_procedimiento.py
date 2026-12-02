"""Muestra un procedimiento en las tres variantes A/B y las reglas que el diseño le asigna (revisión manual).

Uso: python tools/ab_ver_procedimiento.py validacion_ab_2026-11-30 PRC_NOMBRE
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.plsql_scan import find_definitions  # noqa: E402

base, name = Path(sys.argv[1]), sys.argv[2].upper()
run = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
design = json.loads((base / "A" / run / "design.json").read_text(encoding="utf-8"))
rules = {r["rn_propuesto"]: r for r in json.loads((base / "A" / run / "rules.json").read_text(encoding="utf-8")) if r["aplica_a_paquete"]}
proc = next(p for p in design["procedimientos"] if p["nombre"] == name)
print(f"DISEÑO: {proc['descripcion']}")
for rn in proc["reglas"]:
    rule = rules.get(rn, {})
    print(f"  {rn}: {str(rule.get('descripcion'))[:260]}")
for variant in ("A", "A2", "B"):
    text = (base / variant / run / "output" / "parts" / "sec_2.sql").read_text(encoding="utf-8")
    found = next(d for d in find_definitions(text) if d.name == name)
    print(f"\n===== {variant} =====")
    print(text[found.start:found.end])
