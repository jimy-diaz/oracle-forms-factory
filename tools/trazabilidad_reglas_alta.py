"""Trazabilidad de reglas del alta de PKG_RGSTRO_SNSTROS: de la entrada al siniestro generado.

Solo lectura sobre los artefactos de la corrida (design.json, rules.json y el .pkb). Para cada paso directo de
PRC_ORQ_REGISTRAR lista los procedimientos que alcanza, las reglas que implementan, el codigo de rechazo asociado a cada regla
y las sentencias DML (INSERT/UPDATE/DELETE/MERGE) que contiene el cuerpo, o sea el CRUD declarado por el paquete.

Uso:
    python -X utf8 tools/trazabilidad_reglas_alta.py
Escribe runs/<corrida>/EXITO_CONTROLADO/TRAZABILIDAD_REGLAS_ALTA.md y CRUD_PAQUETE_ALTA.json.
"""
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

RUN = Path(__file__).resolve().parent.parent / "runs" / "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
OUT = RUN / "EXITO_CONTROLADO"
ROOT_PROC = "PRC_ORQ_REGISTRAR"
DML = re.compile(r"\b((?i:INSERT\s+INTO|UPDATE|DELETE\s+FROM|MERGE\s+INTO))\s+([A-Z][A-Z0-9_\.@]+)\b")  # tabla en mayusculas: descarta texto libre
UNIT = re.compile(r"^\s*(?:PROCEDURE|FUNCTION)\s+([A-Z0-9_]+)", re.IGNORECASE | re.MULTILINE)


def load_json(name: str) -> object:
    """Lee un artefacto JSON de la corrida."""
    return json.loads((RUN / name).read_text(encoding="utf-8"))


def dml_by_unit(body: str) -> dict[str, list[str]]:
    """DML por procedimiento o funcion del cuerpo: {unidad: ['INSERT AVSOS_SNSTROS', ...]}."""
    units = list(UNIT.finditer(body))
    result: dict[str, list[str]] = defaultdict(list)
    for index, unit in enumerate(units):
        end = units[index + 1].start() if index + 1 < len(units) else len(body)
        text = re.sub(r"--[^\n]*", "", body[unit.end():end])
        for verb, table in DML.findall(text):
            op = verb.split()[0].upper()
            if table.upper() not in {"SET", "DUAL"}:
                result[unit.group(1).upper()].append(f"{op} {table.upper()}")
    return {name: sorted(set(ops)) for name, ops in result.items()}


def reach(procs: dict, name: str, seen: set[str]) -> list[str]:
    """Procedimientos alcanzados desde `name` en primer orden de visita (solo los del diseno)."""
    if name in seen or name not in procs:
        return []
    seen.add(name)
    order = [name]
    for callee in procs[name]["llama_a"]:
        order += reach(procs, callee, seen)
    return order


def main() -> int:
    """Genera el documento y el JSON de CRUD."""
    design, rules = load_json("design.json"), load_json("rules.json")
    procs = {p["nombre"]: p for p in design["procedimientos"]}
    by_rn = {}
    for rule in rules:
        for key in (rule.get("rn_propuesto"), rule.get("doc_rn")):
            if key:
                by_rn.setdefault(key, rule)
    codes: dict[str, list[str]] = defaultdict(list)
    for item in design["codigos"]:
        for rn in item["reglas"]:
            codes[rn].append(f"{item['codigo']} {item['constante']}")
    crud = dml_by_unit((RUN / "output" / "PKG_RGSTRO_SNSTROS.pkb").read_text(encoding="utf-8", errors="replace"))
    seen: set[str] = set()
    lines = ["# Trazabilidad de reglas del alta: de la entrada al siniestro generado", "",
             f"Generado desde `design.json`, `rules.json` y `output/PKG_RGSTRO_SNSTROS.pkb`. Raiz: `{ROOT_PROC}`. "
             "Cada procedimiento aparece una sola vez, en el primer paso que lo alcanza.", ""]
    summary: dict[str, dict] = {}
    for step, child in enumerate(procs[ROOT_PROC]["llama_a"], 1):
        members = reach(procs, child, seen)
        if not members:
            continue
        lines += [f"## Paso {step}: `{child}`", "", procs[child]["descripcion"], "",
                  "| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |", "|---|---|---|---|"]
        for member in members:
            rns = procs[member]["reglas"]
            rejects = sorted({c for rn in rns for c in codes.get(rn, [])})
            ops = crud.get(member, [])
            lines.append(f"| `{member}` | {', '.join(rns)} | {'; '.join(rejects)} | {'; '.join(ops)} |")
            for op in ops:
                summary.setdefault(op, {"procedimientos": [], "reglas": set()})
                summary[op]["procedimientos"].append(member)
                summary[op]["reglas"].update(rns)
        lines.append("")
        used = sorted({rn for m in members for rn in procs[m]["reglas"]})
        lines += ["Reglas del paso:", ""]
        for rn in used:
            rule = by_rn.get(rn)
            text = (rule["descripcion"] if rule else "(sin texto en rules.json)").replace("|", "/")
            lines.append(f"- **{rn}**: {text[:230]}")
        lines.append("")
    lines += ["## CRUD declarado por el paquete (por tabla)", "", "| Operación y tabla | Procedimientos | Reglas |", "|---|---|---|"]
    for op, data in sorted(summary.items(), key=lambda kv: kv[0].split()[1]):
        lines.append(f"| {op} | {', '.join(sorted(set(data['procedimientos'])))} | {', '.join(sorted(data['reglas']))} |")
    lines += ["", "Lo que el cuerpo del paquete no muestra: el consecutivo `NMRCION_SNSTROS` (funcion `F_NMRCION_SNSTROS`), las colas `MIG_*`, "
              "`ESTDOS_*`, `HSTRCO_VLRES_SNSTROS`, las remotas `DEUDAS_CLIENTES`, `DEUDORES` y `OBLIGACIONES_ALISTAMIENTO` y la bitacora "
              "autonoma `CO532_AUD_DIST` las escriben funciones externas y triggers. Estan medidas en `trazabilidad.sql` y en los ensayos del lote."]
    (OUT / "TRAZABILIDAD_REGLAS_ALTA.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    (OUT / "CRUD_PAQUETE_ALTA.json").write_text(json.dumps({op: {"procedimientos": sorted(set(d["procedimientos"])), "reglas": sorted(d["reglas"])}
                                                          for op, d in summary.items()}, indent=1, ensure_ascii=False), encoding="utf-8")
    print(f"Pasos: {len(procs[ROOT_PROC]['llama_a'])}, procedimientos alcanzados: {len(seen)}, DML distintos: {len(summary)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
