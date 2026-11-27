"""Diagnóstico puntual: qué dice el diseño de AMPRS sobre CLIENTE_RESTRINGIDO y AMPROS_SNSTROS, y qué detecta verify
sobre el cuerpo original generado (ensamblado de output/parts) frente al cuerpo corregido a mano."""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import RunParams  # noqa: E402
from factory.db_check import check_database, load_dictionary  # noqa: E402
from factory.generate_guard import assembled_body, section_numbers  # noqa: E402
from factory.verify_phase import _code_only  # noqa: E402

RUN = Path(__file__).resolve().parent.parent / "runs" / "ORGSNVDDES__PKG_NVDDES_AMPRS"

design = json.loads((RUN / "design.json").read_text(encoding="utf-8"))
for proc in design["procedimientos"]:
    text = json.dumps(proc, ensure_ascii=False)
    if "CLIENTE_RESTRINGIDO" in text or "AMPROS_SNSTROS" in text:
        print(f"{proc['nombre']} (sección {proc['seccion']}): {proc['descripcion']}")
        print(f"   llama_a: {proc['llama_a']}")
for item in design.get("decisiones_abiertas", []):
    if "CLIENTE_RESTRINGIDO" in json.dumps(item, ensure_ascii=False):
        print(f"decisión {item['id']}: {item['pregunta'][:200]}")

dictionary = load_dictionary(RUN / "db_dictionary.json")
params = RunParams(forma="ORGSNVDDES", alcance=("F1",), paquete="PKG_NVDDES_AMPRS")
original = assembled_body(params, section_numbers(params))
print("verify sobre el cuerpo original generado:")
for item in check_database(_code_only(original).upper(), dictionary):
    if not item.startswith("AVISO"):
        print("  ", item)
current = (RUN / "output" / "PKG_NVDDES_AMPRS.pkb").read_text(encoding="utf-8")
print("verify sobre el cuerpo corregido:", [i for i in check_database(_code_only(current).upper(), dictionary) if not i.startswith("AVISO")])
