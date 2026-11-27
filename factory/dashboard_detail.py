"""Detalle de una corrida para el tablero: reglas, inventario de la forma, etapas y documentos (sin LLM)."""
import json
import re
from collections import Counter
from pathlib import Path

from factory.config import FORMS_ROOT
from factory.form_db_scan import scan_form, table_usage
from factory.gates import is_gate_valid

WRITE_OPERATIONS = ("INSERT", "UPDATE", "DELETE", "MERGE")
DOCUMENTS = (
    ("REGLAS_CONSOLIDADAS.md", "Reglas consolidadas (resumen)"), ("DETALLE_REGLAS.md", "Detalle de las reglas de negocio"), ("rules.md", "Catálogo de reglas"), ("recall.md", "Cobertura del catálogo RN"),
    ("design.md", "Diseño del paquete"), ("decisiones_aprobador.md", "Decisiones del aprobador"), ("report.md", "Reporte de verificación"),
    ("DOCUMENTACION.md", "Documentación del paquete"), ("INVENTARIO_TABLAS_TRIGGERS.md", "Inventario de tablas y triggers"),
    ("OPERACIONES_BD.md", "Operaciones sobre base de datos"), ("OBJETOS_BD.md", "Triggers y rutinas de la base"), ("DETALLE_OBJETOS_BD.md", "Detalle de triggers y rutinas"),
    ("PREGUNTAS_NEGOCIO.md", "Preguntas abiertas"), ("comparison_v4.md", "Comparación con el paquete original"),
    ("RESUMEN_CORRIDA.md", "Resumen de la corrida (este detalle en markdown)"),
)
_INVENTORY_CACHE: dict[str, dict | None] = {}


def _read_json(path: Path) -> object | None:
    """Contenido JSON de un archivo, o None si no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _functionality_key(item: str) -> tuple[int, str]:
    """Orden natural: F2 antes de F10."""
    digits = re.sub(r"\D", "", item)
    return (int(digits) if digits else 0, item)


def rules_breakdown(run_dir: Path) -> dict:
    """Reglas de negocio por tipo, modo, confianza, origen, funcionalidad y tabla."""
    rules = _read_json(run_dir / "rules.json") or []
    applicable = [rule for rule in rules if rule.get("aplica_a_paquete")]
    by_scope: dict[str, list[int]] = {}
    for rule in rules:
        for item in (rule.get("novedades") or [])[:1]:
            counts = by_scope.setdefault(item, [0, 0])
            counts[0] += 1
            counts[1] += 1 if rule.get("aplica_a_paquete") else 0
    tables = Counter(str(name).upper() for rule in applicable for name in rule.get("tablas") or [])
    return {
        "por_tipo": dict(Counter(rule.get("tipo") for rule in applicable).most_common()),
        "por_modo": dict(Counter(rule.get("modo_aplicacion") for rule in rules)),
        "por_confianza": dict(Counter(rule.get("confianza") for rule in applicable)),
        "del_requerimiento": sum(1 for rule in applicable if str(rule.get("fuente", "")).startswith("req:")),
        "por_alcance": [{"id": key, "total": value[0], "aplican": value[1]} for key, value in sorted(by_scope.items(), key=lambda kv: _functionality_key(kv[0]))],
        "tablas_top": [{"tabla": name, "reglas": count} for name, count in tables.most_common(10)],
    }


def _inventory_rows(usage: dict, dictionary: dict) -> list[dict]:
    """Una fila por tabla que el código de la forma escribe, con sus triggers de base de datos."""
    triggers = dictionary.get("triggers_bd", {})
    rows = []
    for name, item in usage.items():
        if not any(op in item["ops"] for op in WRITE_OPERATIONS):
            continue
        enabled = sum(1 for t in triggers.get(name, []) if t.get("estado") == "ENABLED")
        rows.append({
            "tabla": name, "insert": item["ops"].get("INSERT", 0), "update": item["ops"].get("UPDATE", 0),
            "delete": item["ops"].get("DELETE", 0) + item["ops"].get("MERGE", 0), "select": item["ops"].get("SELECT", 0),
            "bloque": sorted(item["bloques"]), "triggers_bd": len(triggers.get(name, [])), "triggers_habilitados": enabled,
        })
    return sorted(rows, key=lambda row: -(row["insert"] + row["update"] + row["delete"]))


def inventory_summary(run_dir: Path) -> dict | None:
    """Resumen del inventario de la forma (tablas, triggers, operaciones); se calcula del .fmt y se reutiliza por forma."""
    forma = run_dir.name.partition("__")[0]
    fmt = FORMS_ROOT / "fmt" / f"{forma}_CLEAN.fmt"
    if forma not in _INVENTORY_CACHE:
        _INVENTORY_CACHE[forma] = _scan(fmt) if fmt.is_file() else None
    base = _INVENTORY_CACHE[forma]
    if base is None:
        return None
    dictionary = _read_json(run_dir / "db_dictionary.json") or {}
    db_triggers = [t for items in dictionary.get("triggers_bd", {}).values() for t in items]
    return {
        **base["resumen"], "tablas_escritas_detalle": _inventory_rows(base["usage"], dictionary),
        "columnas_en_diccionario": len(dictionary.get("tablas", {})), "triggers_bd": len(db_triggers),
        "triggers_bd_habilitados": sum(1 for t in db_triggers if t.get("estado") == "ENABLED"),
        "rutinas_en_diccionario": len(dictionary.get("rutinas", {})),
    }


def _scan(fmt: Path) -> dict:
    """Escaneo del .fmt: unidades, bloques, tablas y operaciones."""
    scans, blocks, groups = scan_form(fmt)
    usage = table_usage(scans, blocks, groups)
    ops = Counter(op.operation for scan in scans for op in scan.operations)
    triggers = [s for s in scans if s.unit.kind != "program_unit"]
    written = [name for name, item in usage.items() if any(op in item["ops"] for op in WRITE_OPERATIONS)]
    return {"usage": usage, "resumen": {
        "triggers_forma": len(triggers), "program_units": len(scans) - len(triggers), "tablas": len(usage),
        "tablas_escritas": len(written), "tablas_solo_lectura": len(usage) - len(written),
        "bloques_con_tabla": sum(1 for block in blocks if block.table), "listas_de_valores": len(groups),
        "operaciones": {op: ops.get(op, 0) for op in (*WRITE_OPERATIONS, "SELECT")},
        "unidades_con_transaccion": sum(1 for s in scans if s.transactions),
        "rutinas_externas": len({name for s in scans for name, _ in s.external_calls}),
    }}


def stages(run_dir: Path) -> list[dict]:
    """Etapas del flujo con su estado: ok, alerta o pendiente."""
    def has(*names: str) -> bool:
        return any((run_dir / name).exists() for name in names)

    def gate(name: str) -> tuple[str, str]:
        if not (run_dir / f"{name}.approved.json").exists():
            return "pendiente", "sin aprobar"
        return ("ok", "vigente") if is_gate_valid(run_dir, name) else ("alerta", "aprobado pero el archivo cambió")

    report = (run_dir / "report.md").read_text(encoding="utf-8") if (run_dir / "report.md").exists() else ""
    findings = re.search(r"Hallazgos:\s*(\d+)", report)
    verify = ("pendiente", "sin ejecutar") if not findings else (("ok", "0 hallazgos") if findings.group(1) == "0" else ("alerta", f"{findings.group(1)} hallazgos"))
    generated = bool(list((run_dir / "output").glob("*.pkb"))) if (run_dir / "output").exists() else False
    gate1, gate2 = gate("gate1"), gate("gate2")
    steps = [
        ("Extraer", ("ok", "") if has("rules_raw.json") else ("pendiente", "")), ("Clasificar", ("ok", "") if has("rules.json") else ("pendiente", "")),
        ("Gate 1", gate1), ("Diseñar", ("ok", "") if has("design.json") else ("pendiente", "")), ("Gate 2", gate2),
        ("Generar", ("ok", "") if generated else ("pendiente", "")), ("Verificar", verify),
        ("Objetos de BD", ("ok", "") if has("objetos_bd.json") else ("pendiente", "")),
        ("Resumen de objetos", ("ok", "") if has("objetos_bd_resumen.json") else ("pendiente", "")),
        ("Títulos de reglas", ("ok", "") if has("reglas_titulos.json") else ("pendiente", "")),
        ("Compilar en Oracle", ("pendiente", "sin esquema de desarrollo")),
    ]
    return [{"nombre": name, "estado": status, "detalle": detail} for name, (status, detail) in steps]


def documents(run_dir: Path) -> list[dict]:
    """Documentos generados que existen en la corrida, con su ruta relativa a `runs/`."""
    found = [{"titulo": title, "ruta": f"{run_dir.name}/{name}"} for name, title in DOCUMENTS if (run_dir / name).exists()]
    outputs = sorted((run_dir / "output").glob("*.pk[sb]")) if (run_dir / "output").exists() else []
    return found + [{"titulo": f"Código: {path.name}", "ruta": f"{run_dir.name}/output/{path.name}"} for path in outputs]


def public_operations(run_dir: Path) -> list[str]:
    """Operaciones públicas del diseño."""
    design = _read_json(run_dir / "design.json") or {}
    return [proc["nombre"] for proc in design.get("procedimientos", []) if proc.get("visibilidad") == "publico"]


def run_detail(run_dir: Path) -> dict:
    """Todo el detalle de una corrida."""
    return {
        "reglas": rules_breakdown(run_dir), "inventario": inventory_summary(run_dir), "etapas": stages(run_dir),
        "documentos": documents(run_dir), "operaciones_publicas": public_operations(run_dir),
    }
