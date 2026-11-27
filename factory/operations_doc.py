"""Documento OPERACIONES_BD.md: dónde y cómo la forma escribe en la base de datos (sin LLM)."""
from datetime import date

from factory.form_db_scan import BlockInfo, UnitScan, reachable_operations, table_usage
from factory.md_tables import table

KIND_LABELS = {
    "form_trigger": "Trigger de forma",
    "block_trigger": "Trigger de bloque",
    "item_trigger": "Trigger de item",
    "program_unit": "Program unit",
}
WRITE_OPERATIONS = ("INSERT", "UPDATE", "DELETE", "MERGE")
DML_TRIGGERS = frozenset({
    "ON-INSERT", "ON-UPDATE", "ON-DELETE", "PRE-INSERT", "PRE-UPDATE", "PRE-DELETE",
    "POST-INSERT", "POST-UPDATE", "POST-DELETE", "ON-LOCK",
})
LIMITATIONS = (
    "- Las líneas son aproximadas (±2) respecto al `.fmt` limpio.\n"
    "- Solo se detecta SQL escrito en el código de la forma. Lo que hacen por dentro los paquetes y rutinas de la base "
    "(sección 6) y los triggers de base de datos (inventario de tablas y triggers) no es visible desde aquí.\n"
    "- El SQL dinámico (sección 7) se lista, pero sus tablas no se pueden resolver sin ejecutar la forma.\n"
    "- Las llamadas entre unidades se detectan por nombre; un nombre de program unit usado como variable puede dar un falso enlace.\n"
    "- Una tabla puede aparecer por un alias, cursor o vista: confirmar contra el diccionario de la base."
)

LIMITATIONS_WITH_OBJECTS = LIMITATIONS.replace(
    "Lo que hacen por dentro los paquetes y rutinas de la base "
    "(sección 6) y los triggers de base de datos (inventario de tablas y triggers) no es visible desde aquí.",
    "Lo que hacen por dentro los paquetes, las rutinas y los triggers de la base está en `OBJETOS_BD.md` (sección 8 resume la cascada).",
)


def render_operations(
    forma: str, scans: list[UnitScan], blocks: list[BlockInfo], groups: list[tuple[str, str]], dictionary: dict,
    objects: dict | None = None,
) -> str:
    """Documento markdown completo de operaciones sobre base de datos de una forma."""
    usage = table_usage(scans, blocks, groups)
    sections = [
        _header(forma, scans, usage),
        _matrix(usage),
        _write_detail(scans),
        _by_trigger(scans),
        _transactions(scans),
        _implicit_dml(scans, blocks),
        _external_calls(scans, dictionary),
        _dynamic_sql(scans),
        *([_cascade(objects), f"## 9. Limitaciones\n\n{LIMITATIONS_WITH_OBJECTS}"] if objects else [f"## 8. Limitaciones\n\n{LIMITATIONS}"]),
    ]
    return "\n\n".join(sections) + "\n"


def _header(forma: str, scans: list[UnitScan], usage: dict[str, dict]) -> str:
    """Encabezado y medidas generales."""
    written = [t for t, u in usage.items() if u["escriben"]]
    writers = [s for s in scans if any(op.operation in WRITE_OPERATIONS for op in s.operations)]
    return (
        f"# Operaciones sobre base de datos: {forma}\n\n"
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}  \n"
        "**Origen:** análisis estático del `.fmt` (sin LLM). Complementa `INVENTARIO_TABLAS_TRIGGERS.md`.\n\n"
        + table(("Medida", "Valor"), [
            ["Unidades de código analizadas", len(scans)],
            ["Unidades con INSERT/UPDATE/DELETE/MERGE directo", len(writers)],
            ["Tablas escritas por código", len(written)],
            ["Tablas solo leídas", len(usage) - len(written)],
            ["Unidades con control transaccional", sum(1 for s in scans if s.transactions)],
        ])
    )


def _matrix(usage: dict[str, dict]) -> str:
    """Matriz tabla x operación."""
    rows = [
        [f"`{name}`", *[item["ops"].get(op, 0) or "" for op in (*WRITE_OPERATIONS, "SELECT")], len(item["escriben"]), sorted(item["bloques"])]
        for name, item in usage.items()
    ]
    columns = ("Tabla", *WRITE_OPERATIONS, "SELECT", "Unidades que escriben", "Bloque base")
    intro = "Conteo de sentencias en el código de la forma. Los bloques base hacen DML implícito (sección 5).\n\n"
    return "## 1. Matriz tabla x operación\n\n" + intro + table(columns, rows)


def _write_detail(scans: list[UnitScan]) -> str:
    """Cada sentencia de escritura con su unidad y línea."""
    rows = [
        [f"`{op.table}`", op.operation, f"`{scan.unit.label}`", KIND_LABELS[scan.unit.kind], op.line, f"`{op.snippet}`"]
        for scan in scans for op in scan.operations if op.operation in WRITE_OPERATIONS
    ]
    rows.sort(key=lambda row: (row[0], row[1], row[4]))
    return "## 2. Detalle de sentencias de escritura\n\n" + table(("Tabla", "Operación", "Unidad", "Tipo", "Línea", "Sentencia"), rows)


def _by_trigger(scans: list[UnitScan]) -> str:
    """Escrituras que dispara cada trigger, directas o por las program units que invoca."""
    rows = []
    for scan in (s for s in scans if s.unit.kind != "program_unit"):
        reached = [(op, via) for op, via in reachable_operations(scans, scan) if op.operation in WRITE_OPERATIONS]
        if reached:
            summary = sorted({f"{op.operation} {op.table}" for op, _ in reached})
            via = sorted({v for _, v in reached if v != scan.unit.name})
            rows.append([f"`{scan.unit.label}`", KIND_LABELS[scan.unit.kind], summary, via])
    text = "## 3. Escrituras por trigger (incluye program units invocadas)\n\n"
    return text + table(("Trigger", "Tipo", "Escribe", "A través de"), rows)


def _transactions(scans: list[UnitScan]) -> str:
    """Builtins y sentencias de control de transacción o DML implícito por registro."""
    rows = [
        [f"`{scan.unit.label}`", name, line]
        for scan in scans for name, line in scan.transactions
    ]
    text = "## 4. Control transaccional\n\nCOMMIT, ROLLBACK, COMMIT_FORM, POST y builtins de registro (`INSERT_RECORD`, `DELETE_RECORD`...).\n\n"
    return text + table(("Unidad", "Instrucción", "Línea"), rows)


def _implicit_dml(scans: list[UnitScan], blocks: list[BlockInfo]) -> str:
    """DML implícito de los bloques de base de datos (se ejecuta en COMMIT_FORM / POST)."""
    overrides: dict[str, list[str]] = {}
    for scan in scans:
        if scan.unit.kind == "block_trigger" and scan.unit.name.upper() in DML_TRIGGERS:
            overrides.setdefault(scan.unit.block or "", []).append(scan.unit.name)
    rows = [
        [f"`{b.name}`", f"`{b.table}`", b.properties.get("insertar"), b.properties.get("actualizar"),
         b.properties.get("eliminar"), b.properties.get("where"), overrides.get(b.name)]
        for b in blocks if b.table
    ]
    text = (
        "## 5. DML implícito de bloques\n\nLos bloques con tabla base insertan, actualizan o borran al ejecutar COMMIT_FORM o POST "
        "según los permisos del bloque. Los triggers `ON-*` / `PRE-*` / `POST-*` del bloque reemplazan o complementan ese DML.\n\n"
    )
    return text + table(("Bloque", "Tabla base", "Insertar", "Actualizar", "Eliminar", "WHERE", "Triggers DML del bloque"), rows)


def _external_calls(scans: list[UnitScan], dictionary: dict) -> str:
    """Rutinas de la base invocadas desde la forma, con su firma si está en el diccionario."""
    calls: dict[str, set[str]] = {}
    for scan in scans:
        for name, _ in scan.external_calls:
            calls.setdefault(name, set()).add(scan.unit.label)
    signatures = dictionary.get("firmas", {})
    rows = [[f"`{name}`", sorted(units), signatures.get(name)] for name, units in sorted(calls.items())]
    text = "## 6. Llamadas a paquetes y rutinas de la base\n\nPueden escribir en la base; su código no se analiza aquí.\n\n"
    return text + table(("Rutina", "Unidades que la llaman", "Firma (diccionario)"), rows)


def _dynamic_sql(scans: list[UnitScan]) -> str:
    """Uso de SQL dinámico."""
    rows = [[f"`{scan.unit.label}`", name, line] for scan in scans for name, line in scan.dynamic_sql]
    return "## 7. SQL dinámico\n\n" + table(("Unidad", "Mecanismo", "Línea"), rows)


def _cascade(objects: dict) -> str:
    """Efectos en cascada: qué triggers de base de datos dispara cada escritura de la forma (de objetos_bd.json)."""
    rows = [
        [f"`{edge['tabla']}`", edge["operaciones"], [f"`{key.split(':', 1)[1]}`" for key in edge["disparan"]],
         sorted({op["tabla"] for key in edge["disparan"] for op in objects["objetos"][key]["escrituras"]})]
        for edge in objects["cascada"] if edge["origen"] == "forma"
    ]
    text = (
        "## 8. Efectos en cascada de los triggers de base de datos\n\nEscrituras de la forma que disparan triggers, y las tablas "
        "que esos triggers escriben a su vez (detalle y niveles siguientes en `OBJETOS_BD.md`).\n\n"
    )
    return text + table(("Tabla escrita por la forma", "Operaciones", "Triggers que se disparan", "Tablas que esos triggers escriben"), rows)
