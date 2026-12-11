"""Cobertura de reglas de PKG_RGSTRO_SNSTROS: que reglas alcanza el alta y cuales tienen caso de prueba.

Solo lectura sobre design.json, rules.json y escenario_pruebas.json. Distingue:
  - aplicables: reglas con aplica_a_paquete en el catalogo;
  - alcanzadas por el alta: reglas de los procedimientos que PRC_ORQ_REGISTRAR puede llamar (no prueba que se hayan ejecutado en una rama dada);
  - con caso de prueba: reglas citadas por algun caso de escenario_pruebas.json.
Uso: python -X utf8 tools/cobertura_reglas_alta.py
"""
import json
import sys
from pathlib import Path

RUN = Path(__file__).resolve().parent.parent / "runs" / "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
OUT = RUN / "EXITO_CONTROLADO" / "COBERTURA_REGLAS_ALTA.json"


def reach(procs: dict, name: str, seen: set[str]) -> None:
    """Marca los procedimientos alcanzables desde `name`."""
    if name in seen or name not in procs:
        return
    seen.add(name)
    for callee in procs[name]["llama_a"]:
        reach(procs, callee, seen)


def main() -> int:
    """Calcula y escribe la cobertura."""
    design = json.loads((RUN / "design.json").read_text(encoding="utf-8"))
    rules = json.loads((RUN / "rules.json").read_text(encoding="utf-8"))
    executed = json.loads((RUN / "pruebas_ejecutadas.json").read_text(encoding="utf-8"))
    procs = {p["nombre"]: p for p in design["procedimientos"]}
    applicable = {r.get("rn_propuesto") or r.get("doc_rn") for r in rules if r.get("aplica_a_paquete")}
    applicable.discard(None)
    seen: set[str] = set()
    reach(procs, "PRC_ORQ_REGISTRAR", seen)
    reached = {rn for name in seen for rn in procs[name]["reglas"]}
    tested = {case["regla"] for case in executed if case.get("regla") and case.get("resultado") == "OK"}
    result = {"aplicables": len(applicable), "alcanzadas_por_el_alta": len(reached & applicable), "con_caso_de_prueba": len(tested & applicable),
              "alta_y_con_caso": len(reached & tested & applicable), "alta_sin_caso": sorted(reached & applicable - tested),
              "fuera_del_alta": sorted(applicable - reached), "fuera_del_alta_sin_caso": sorted(applicable - reached - tested)}
    OUT.write_text(json.dumps(result, indent=1, ensure_ascii=False), encoding="utf-8")
    print({k: (v if isinstance(v, int) else len(v)) for k, v in result.items()})
    return 0


if __name__ == "__main__":
    sys.exit(main())
