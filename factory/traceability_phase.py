"""Fase trazabilidad: qué objetos de la forma quedan en el paquete generado, cuáles se descartan y cuáles faltan (sin LLM).

Cruza lo que ya produjo la corrida:
- `inventario.json`: tablas que toca la forma y desde qué unidades;
- `sources/pack`: unidades de código de la forma (triggers y program units);
- `rules.json`: reglas por unidad (`origen`) y por tabla, con `aplica_a_paquete` y el motivo de descarte;
- `design.json`: qué procedimiento implementa cada regla;
- `objetos_bd.json`: triggers y rutinas de la base que la forma dispara o invoca;
- `output/<PAQUETE>.pkb`: tablas y rutinas que el paquete usa de verdad.

Cada objeto queda en una categoría. La que importa revisar es **Sin cubrir**: la forma lo usa en lógica que aplica y el
paquete no lo usa ni lo cubre una rutina de la base que el paquete invoca. Es un análisis léxico: orienta la revisión,
no la reemplaza.

Escribe `trazabilidad.json` y `TRAZABILIDAD.md` en la corrida. No cambia artefactos ni invalida gates.
"""
import json
import re
from collections import defaultdict
from datetime import date
from pathlib import Path

from factory.briefs import load_pack
from factory.config import RunParams
from factory.plsql_facts import mask_code, scan_operations

RESULT_FILE = "trazabilidad.json"
DOC_FILE = "TRAZABILIDAD.md"
USADA, CUBIERTA, HERMANO, DESCARTADA, PANTALLA, FUERA, SIN_CUBRIR, REVISAR = (
    "Usada por el paquete", "Cubierta por la base", "La usa el paquete hermano", "Descartada", "Solo pantalla",
    "Fuera del alcance", "Sin cubrir", "Sin reglas: revisar")
REGLA_SIN_TABLA = "Regla implementada sin usar la tabla"
IMPLEMENTADA, SIN_PROCEDIMIENTO, SIN_REGLAS, EN_HERMANO = (
    "Implementada", "Aplica sin procedimiento", "Sin reglas en esta corrida", "Reglas en el paquete hermano")
INVOCADA, NO_INVOCADA, SE_DISPARA, NO_SE_DISPARA = (
    "La invoca el paquete", "El paquete no la invoca", "La dispara también el paquete", "El paquete no la dispara")
MOTIVE_CHARS = 140


def _load(run_dir: Path, name: str, default: object) -> object:
    """JSON de la corrida, o el valor por defecto si no existe."""
    path = run_dir / name
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else default


IDENTIFIER_RE = re.compile(r"[A-Z][A-Z0-9_$#]*")


class PackageUsage(dict):
    """Operaciones del paquete por tabla; `in` también es verdadero si el nombre aparece en el código.

    `scan_operations` no ve todo: secuencias (`SEQ.NEXTVAL`), tablas por DB link (`TABLA@ENLACE`) o cursores. Una mención
    del nombre en el código (sin comentarios ni literales) basta para contarla como usada.
    """

    def __init__(self, operations: dict[str, set[str]], identifiers: set[str]) -> None:
        super().__init__(operations)
        self.identifiers = identifiers

    def __contains__(self, name: object) -> bool:
        return dict.__contains__(self, name) or name in self.identifiers


def package_usage(body: str) -> tuple[PackageUsage, str]:
    """Operaciones del paquete por tabla y el código sin comentarios ni literales (en mayúsculas)."""
    no_comments, masked = mask_code(body)
    usage: dict[str, set[str]] = defaultdict(set)
    for operation in scan_operations(1, no_comments, masked):
        usage[operation.table.upper()].add(operation.operation)
    code = masked.upper()
    return PackageUsage(usage, set(IDENTIFIER_RE.findall(code))), code


def _rn(rule: dict) -> str:
    """Identificador de la regla en el catálogo aprobado."""
    return rule.get("rn_propuesto") or rule.get("doc_rn") or rule["id"]


def _motive(rule: dict) -> str:
    """Motivo de descarte, corto."""
    return re.sub(r"\s+", " ", str(rule.get("motivo") or "")).strip()[:MOTIVE_CHARS]


def _rule_index(rules: list[dict]) -> tuple[dict[str, list[dict]], dict[str, list[dict]]]:
    """Reglas por tabla y por unidad de origen."""
    by_table: dict[str, list[dict]] = defaultdict(list)
    by_unit: dict[str, list[dict]] = defaultdict(list)
    for rule in rules:
        for table in rule.get("tablas") or []:
            by_table[table.upper()].append(rule)
        by_unit[str(rule.get("origen") or "").strip()].append(rule)
    return by_table, by_unit


def _invoked_routines(objects: dict, code: str) -> dict[str, dict]:
    """Rutinas de la base (de objetos_bd) cuyo nombre aparece llamado en el paquete."""
    invoked = {}
    for obj in objects.values():
        if obj["tipo"] == "trigger":
            continue
        name = f"{obj['paquete']}.{obj['nombre']}" if obj.get("paquete") else obj["nombre"]
        if re.search(rf"(?<![\w$#]){re.escape(name.upper())}\s*\(", code) or (
                not obj.get("paquete") and re.search(rf"\bADMSISA\.{re.escape(name.upper())}\s*\(", code)):
            invoked[name] = obj
    return invoked


def _table_category(table: str, info: dict, rules: list[dict], context: dict) -> str:
    """Categoría de una tabla según lo que hacen el paquete, la base, el paquete hermano y las unidades en alcance."""
    applies = [r for r in rules if r["aplica_a_paquete"]]
    writers = set(info.get("escriben") or [])
    if table in context["package_tables"]:
        return USADA
    if context["covering"].get(table):
        return CUBIERTA
    if table in context["sibling_tables"]:
        return HERMANO
    if writers & context["units_applying"]:
        return SIN_CUBRIR
    if applies:
        implemented = all(context["procs_by_rule"].get(_rn(r)) for r in applies)
        return REGLA_SIN_TABLA if implemented else SIN_CUBRIR
    if rules or writers & context["units_in_scope"]:
        return DESCARTADA
    if writers or info.get("leen"):
        return FUERA
    if info.get("bloques") or info.get("record_groups"):
        return PANTALLA
    return REVISAR


def classify_tables(inventory: dict, by_table: dict, context: dict) -> list[dict]:
    """Una fila por tabla de la forma (inventario) o de una regla que aplica.

    Args:
        inventory: tablas del inventario de la forma.
        by_table: reglas de esta corrida por tabla.
        context: `package_tables` (operaciones del paquete por tabla), `covering` (rutinas invocadas que la tocan),
            `sibling_tables` (tablas que usan los paquetes hermanos), `units_in_scope` y `units_applying` (unidades con
            reglas de esta corrida y con reglas que aplican).
    """
    names = set(inventory) | {t for t, rules in by_table.items() if any(r["aplica_a_paquete"] for r in rules)}
    rows = []
    for table in sorted(names):
        info = inventory.get(table, {})
        applies = [_rn(r) for r in by_table.get(table, []) if r["aplica_a_paquete"]]
        discarded = [r for r in by_table.get(table, []) if not r["aplica_a_paquete"]]
        writes = info.get("escriben") or []
        category = _table_category(table, info, by_table.get(table, []), context)
        covering = context["covering"]
        package_tables = context["package_tables"]
        rows.append({
            "tabla": table, "categoria": category, "operaciones_forma": sorted(info.get("operaciones", {})),
            "unidades_que_escriben": writes, "unidades_que_leen": info.get("leen") or [],
            "bloques_o_lov": sorted(set((info.get("bloques") or []) + (info.get("record_groups") or []))),
            "reglas_que_aplican": sorted(set(applies)), "reglas_descartadas": sorted({_rn(r) for r in discarded}),
            "operaciones_paquete": sorted(package_tables.get(table, [])), "cubierta_por": sorted(set(covering.get(table, []))),
        })
    return rows


def classify_units(units: list[str], by_unit: dict, procs_by_rule: dict, sibling_units: set[str] = frozenset()) -> list[dict]:
    """Una fila por unidad de código de la forma (trigger o program unit)."""
    rows = []
    for label in sorted(set(units) | {u for u in by_unit if u}):
        rules = by_unit.get(label, [])
        applies = [r for r in rules if r["aplica_a_paquete"]]
        procedures = sorted({p for r in applies for p in procs_by_rule.get(_rn(r), [])})
        if not rules:
            category = EN_HERMANO if label in sibling_units else SIN_REGLAS
        elif not applies:
            category = DESCARTADA
        elif procedures:
            category = IMPLEMENTADA
        else:
            category = SIN_PROCEDIMIENTO
        motives = sorted({_motive(r) for r in rules if not r["aplica_a_paquete"] and r.get("motivo")})
        rows.append({
            "unidad": label, "categoria": category, "reglas_que_aplican": sorted({_rn(r) for r in applies}),
            "reglas_descartadas": sorted({_rn(r) for r in rules if not r["aplica_a_paquete"]}),
            "procedimientos": procedures, "motivos_descarte": motives[:3],
        })
    return rows


def classify_db_objects(objects: dict, invoked: dict, package_tables: dict) -> list[dict]:
    """Rutinas que la forma invoca y triggers que la forma dispara, frente a lo que hace el paquete."""
    rows = []
    for obj in objects.values():
        if not str(obj.get("origen", "")).startswith("forma"):
            continue
        name = f"{obj['paquete']}.{obj['nombre']}" if obj.get("paquete") else obj["nombre"]
        if obj["tipo"] == "trigger":
            table = str(obj.get("tabla") or "").upper()
            fired = bool(set(obj.get("eventos") or []) & package_tables.get(table, set()))
            category = SE_DISPARA if fired else NO_SE_DISPARA
            detail = f"{table} ({', '.join(obj.get('eventos') or [])})"
        else:
            category = INVOCADA if name in invoked else NO_INVOCADA
            detail = obj["origen"].replace("forma:", "").strip()
        rows.append({"objeto": name, "tipo": obj["tipo"], "estado": obj.get("estado"), "categoria": category, "detalle": detail})
    return sorted(rows, key=lambda r: (r["tipo"], r["objeto"]))


def build_traceability(params: RunParams) -> dict:
    """Matriz completa de la corrida.

    Raises:
        FileNotFoundError: si la corrida no tiene `rules.json`, `design.json` o el `.pkb` generado.
    """
    run_dir = params.run_dir
    body_path = run_dir / "output" / f"{params.paquete}.pkb"
    for required in (run_dir / "rules.json", run_dir / "design.json", body_path):
        if not required.exists():
            raise FileNotFoundError(f"Falta {required.name}: la trazabilidad necesita reglas, diseño y paquete generado")
    rules = _load(run_dir, "rules.json", [])
    design = _load(run_dir, "design.json", {})
    inventory = {k.upper(): v for k, v in _load(run_dir, "inventario.json", {}).get("tablas", {}).items()}
    objects = _load(run_dir, "objetos_bd.json", {}).get("objetos", {})
    package_tables, code = package_usage(body_path.read_text(encoding="utf-8", errors="replace"))
    procs_by_rule: dict[str, list[str]] = defaultdict(list)
    for proc in design.get("procedimientos", []):
        for rn in proc.get("reglas") or []:
            procs_by_rule[rn].append(proc["nombre"])
    by_table, by_unit = _rule_index(rules)
    invoked = _invoked_routines(objects, code)
    covering: dict[str, list[str]] = defaultdict(list)
    for name, obj in invoked.items():
        for item in (obj.get("escrituras") or []) + (obj.get("lecturas") or []):
            covering[item["tabla"].upper()].append(name)
    siblings = sibling_runs(params)
    context = {
        "package_tables": package_tables, "covering": covering, "procs_by_rule": procs_by_rule,
        "sibling_tables": {t for run in siblings for t in run["tablas"]} | {t for run in siblings for t in run["identificadores"]},
        "units_in_scope": {u for u, rs in by_unit.items() if rs},
        "units_applying": {u for u, rs in by_unit.items() if any(r["aplica_a_paquete"] for r in rs)},
    }
    return {
        "generado": date.today().isoformat(), "corrida": run_dir.name,
        "paquetes_hermanos": [run["corrida"] for run in siblings],
        "tablas": classify_tables(inventory, by_table, context),
        "unidades": classify_units([u.label for u in load_pack(params)], by_unit, procs_by_rule,
                                   {u for run in siblings for u in run["unidades"]}),
        "objetos_bd": classify_db_objects(objects, invoked, package_tables),
    }


def sibling_runs(params: RunParams) -> list[dict]:
    """Otras corridas de la misma forma con paquete generado: tablas que usa su paquete y unidades con reglas suyas."""
    result = []
    for run_dir in sorted(params.run_dir.parent.glob(f"{params.forma}__*")):
        if run_dir == params.run_dir or not run_dir.is_dir():
            continue
        package = run_dir.name.split("__", 1)[1]
        body = run_dir / "output" / f"{package}.pkb"
        rules = _load(run_dir, "rules.json", [])
        if not body.exists():
            continue
        tables, _ = package_usage(body.read_text(encoding="utf-8", errors="replace"))
        result.append({"corrida": run_dir.name, "tablas": set(tables), "identificadores": tables.identifiers,
                       "unidades": {str(r.get("origen") or "").strip() for r in rules if r.get("aplica_a_paquete")}})
    return result


def _count(rows: list[dict]) -> str:
    """Conteo por categoría, en el orden en que aparecen."""
    counts: dict[str, int] = {}
    for row in rows:
        counts[row["categoria"]] = counts.get(row["categoria"], 0) + 1
    return ", ".join(f"{name}: {n}" for name, n in counts.items())


def _cells(values: list[str], limit: int = 6) -> str:
    """Lista corta para una celda de tabla markdown."""
    text = ", ".join(values[:limit]) + (f" y {len(values) - limit} más" if len(values) > limit else "")
    return text.replace("|", "/") or "-"


def render_doc(result: dict) -> str:
    """TRAZABILIDAD.md: primero lo que falta, después el detalle por tipo de objeto."""
    tables, units, objects = result["tablas"], result["unidades"], result["objetos_bd"]
    gaps_t = [r for r in tables if r["categoria"] == SIN_CUBRIR]
    gaps_u = [r for r in units if r["categoria"] == SIN_PROCEDIMIENTO]
    lines = [
        f"# Trazabilidad de objetos: {result['corrida']}", "",
        f"Generado el {result['generado']} por la fase `trazabilidad` (sin LLM). Cruza el inventario de la forma, las reglas, "
        "el diseño, los objetos de la base y el `.pkb` generado. Es léxico: orienta la revisión.", "",
        "## Resumen", "",
        f"- Tablas ({len(tables)}): {_count(tables)}", f"- Unidades de la forma ({len(units)}): {_count(units)}",
        f"- Rutinas y triggers de la base que usa la forma ({len(objects)}): {_count(objects)}",
        f"- Paquetes hermanos considerados: {', '.join(result.get('paquetes_hermanos') or []) or 'ninguno'}", "",
        "Categorías de tablas: *Usada por el paquete*; *Cubierta por la base* (la toca una rutina que el paquete invoca); "
        "*La usa el paquete hermano*; *Descartada* (solo la usan reglas descartadas o unidades en alcance sin reglas que "
        "apliquen); *Fuera del alcance* (la tocan unidades sin reglas en esta corrida); *Solo pantalla* (bloques o listas de "
        "valores); *Regla implementada sin usar la tabla*; *Sin cubrir* (la escribe una unidad con reglas que aplican, o la "
        "menciona una regla sin procedimiento, y nadie la cubre).", "",
        "## Lo que hay que revisar", "",
    ]
    if not gaps_t and not gaps_u:
        lines += ["No hay tablas sin cubrir ni unidades con reglas que aplican sin procedimiento.", ""]
    if gaps_t:
        lines += ["### Tablas sin cubrir", "", "La forma las usa en lógica que aplica y el paquete no las usa ni las cubre una rutina que invoca.", "",
                  "| Tabla | Operaciones en la forma | Unidades que escriben | Reglas que aplican |", "|---|---|---|---|"]
        lines += [f"| {r['tabla']} | {_cells(r['operaciones_forma'])} | {_cells(r['unidades_que_escriben'])} | {_cells(r['reglas_que_aplican'])} |" for r in gaps_t]
        lines.append("")
    if gaps_u:
        lines += ["### Unidades con reglas que aplican y sin procedimiento", "", "| Unidad | Reglas que aplican |", "|---|---|"]
        lines += [f"| {r['unidad']} | {_cells(r['reglas_que_aplican'])} |" for r in gaps_u]
        lines.append("")
    light = [r for r in tables if r["categoria"] == REGLA_SIN_TABLA]
    if light:
        lines += ["### Reglas implementadas sin usar la tabla que mencionan (revisión ligera)", "",
                  "La regla tiene procedimiento, pero el paquete no nombra la tabla. Suele ser correcto (por ejemplo, traducir el "
                  "error de una llave foránea o una guarda que el diseño cumple por construcción); conviene confirmarlo.", "",
                  "| Tabla | Reglas | Operaciones en la forma |", "|---|---|---|"]
        lines += [f"| {r['tabla']} | {_cells(r['reglas_que_aplican'])} | {_cells(r['operaciones_forma'])} |" for r in light]
        lines.append("")
    lines += ["## Tablas", "", "| Tabla | Categoría | Forma | Paquete | Cubierta por | Reglas que aplican | Reglas descartadas |",
              "|---|---|---|---|---|---|---|"]
    lines += [f"| {r['tabla']} | {r['categoria']} | {_cells(r['operaciones_forma'])} | {_cells(r['operaciones_paquete'])} | "
              f"{_cells(r['cubierta_por'], 3)} | {_cells(r['reglas_que_aplican'])} | {_cells(r['reglas_descartadas'])} |" for r in tables]
    lines += ["", "## Unidades de la forma", "", "| Unidad | Categoría | Procedimientos | Reglas que aplican | Descartadas: motivo |",
              "|---|---|---|---|---|"]
    lines += [f"| {r['unidad']} | {r['categoria']} | {_cells(r['procedimientos'], 4)} | {_cells(r['reglas_que_aplican'])} | "
              f"{_cells(r['motivos_descarte'], 1)} |" for r in units]
    lines += ["", "## Rutinas y triggers de la base que usa la forma", "", "| Objeto | Tipo | Estado | Categoría | Detalle |", "|---|---|---|---|---|"]
    lines += [f"| {r['objeto']} | {r['tipo']} | {r['estado'] or '-'} | {r['categoria']} | {r['detalle'][:90].replace('|', '/')} |" for r in objects]
    return "\n".join(lines) + "\n"


def run_traceability(params: RunParams) -> Path:
    """Fase trazabilidad: escribe trazabilidad.json y TRAZABILIDAD.md en la corrida."""
    result = build_traceability(params)
    target = params.run_dir / RESULT_FILE
    target.write_text(json.dumps(result, indent=1, ensure_ascii=False), encoding="utf-8")
    (params.run_dir / DOC_FILE).write_text(render_doc(result), encoding="utf-8")
    return target
