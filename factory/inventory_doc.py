"""Documento INVENTARIO_TABLAS_TRIGGERS.md: tablas, triggers de la forma, program units y triggers de base de datos."""
from datetime import date

from factory.form_db_scan import NOT_TABLES, READ_RE, BlockInfo, UnitScan, mask_text, table_usage
from factory.md_tables import table
from factory.operations_doc import KIND_LABELS, WRITE_OPERATIONS

MISSING_DICTIONARY = (
    "Sin diccionario de la base. Ejecuta `--fase diccionario`, corre las consultas con `oracle-sai::query`, "
    "guarda `diccionario_resultados.json` y vuelve a ejecutar `--fase inventario`."
)


def render_inventory(
    forma: str, scans: list[UnitScan], blocks: list[BlockInfo], groups: list[tuple[str, str]], dictionary: dict,
    objects: dict | None = None,
) -> str:
    """Documento markdown con el inventario de tablas y triggers de una forma."""
    usage = table_usage(scans, blocks, groups)
    sections = [
        _header(forma, scans, usage, dictionary),
        _tables(usage, dictionary),
        _table_detail(usage, dictionary),
        _form_triggers(scans),
        _program_units(scans),
        _db_triggers(dictionary, objects),
        _record_groups(groups),
    ]
    return "\n\n".join(sections) + "\n"


def _header(forma: str, scans: list[UnitScan], usage: dict[str, dict], dictionary: dict) -> str:
    """Encabezado y medidas generales."""
    triggers = [s for s in scans if s.unit.kind != "program_unit"]
    return (
        f"# Inventario de tablas y triggers: {forma}\n\n"
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}  \n"
        "**Origen:** análisis estático del `.fmt`; columnas y triggers de base de datos del diccionario "
        "(`db_dictionary.json`, MCP `oracle-sai`, solo lectura).\n\n"
        + table(("Medida", "Valor"), [
            ["Tablas referenciadas por la forma", len(usage)],
            ["Triggers de la forma", len(triggers)],
            ["Program units", len(scans) - len(triggers)],
            ["Tablas con columnas en el diccionario", sum(1 for t in usage if t in dictionary.get("tablas", {}))],
            ["Triggers de base de datos conocidos", sum(len(v) for v in dictionary.get("triggers_bd", {}).values())],
        ])
    )


def _origin(item: dict) -> str:
    """Resumen de cómo usa la forma una tabla."""
    parts = [f"{op} x{n}" for op, n in item["ops"].items()]
    parts += [f"bloque {b}" for b in sorted(item["bloques"])]
    parts += [f"LOV {g}" for g in sorted(item["record_groups"])]
    return "; ".join(parts)


def _tables(usage: dict[str, dict], dictionary: dict) -> str:
    """Tabla resumen del inventario."""
    columns_by_table = dictionary.get("tablas", {})
    triggers_bd = dictionary.get("triggers_bd", {})
    rows = []
    for name, item in usage.items():
        known = name in columns_by_table
        rows.append([
            f"`{name}`", _origin(item),
            "Sí" if any(op in item["ops"] for op in WRITE_OPERATIONS) else "No",
            len(columns_by_table[name].split(",")) if known else "?",
            len(triggers_bd.get(name, [])) if dictionary else "?",
            "" if known or not dictionary else "No aparece en ALL_TAB_COLUMNS (alias, cursor o sin permiso)",
        ])
    header = ("Tabla", "Uso en la forma", "Se escribe", "Columnas", "Triggers BD", "Observación")
    return "## 1. Tablas\n\n" + table(header, rows)


def _table_detail(usage: dict[str, dict], dictionary: dict) -> str:
    """Columnas de cada tabla; `!` marca NOT NULL."""
    columns_by_table = dictionary.get("tablas", {})
    if not columns_by_table:
        return f"## 2. Columnas por tabla\n\n{MISSING_DICTIONARY}"
    lines = ["## 2. Columnas por tabla\n", "Un `!` al final del nombre indica NOT NULL.\n"]
    for name in usage:
        if name in columns_by_table:
            lines.append(f"### `{name}`\n\n{columns_by_table[name].replace(',', ', ')}\n")
    return "\n".join(lines)


def _form_triggers(scans: list[UnitScan]) -> str:
    """Triggers de la forma con tablas y llamadas."""
    rows = []
    for scan in (s for s in scans if s.unit.kind != "program_unit"):
        unit = scan.unit
        writes = sorted({f"{op.operation} {op.table}" for op in scan.operations if op.operation in WRITE_OPERATIONS})
        reads = sorted({op.table for op in scan.operations if op.operation == "SELECT"})
        rows.append([
            KIND_LABELS[unit.kind], unit.block, unit.item, f"`{unit.name}`", unit.line_end - unit.line_start + 1,
            writes, reads, sorted(scan.unit_calls), sorted({name for name, _ in scan.external_calls}),
        ])
    header = ("Nivel", "Bloque", "Item", "Trigger", "Líneas", "Escribe", "Lee", "Program units que llama", "Rutinas BD que llama")
    return "## 3. Triggers de la forma\n\n" + table(header, rows)


def _program_units(scans: list[UnitScan]) -> str:
    """Program units con sus tablas y quién las llama."""
    callers: dict[str, set[str]] = {}
    for scan in scans:
        for called in scan.unit_calls:
            callers.setdefault(called, set()).add(scan.unit.label)
    rows = []
    for scan in (s for s in scans if s.unit.kind == "program_unit"):
        unit = scan.unit
        writes = sorted({f"{op.operation} {op.table}" for op in scan.operations if op.operation in WRITE_OPERATIONS})
        reads = sorted({op.table for op in scan.operations if op.operation == "SELECT"})
        rows.append([
            f"`{unit.name}`", unit.unit_type, unit.line_end - unit.line_start + 1, writes, reads,
            len(callers.get(unit.name.upper(), ())) or "sin llamadas",
        ])
    return "## 4. Program units\n\n" + table(("Nombre", "Tipo", "Líneas", "Escribe", "Lee", "Llamada desde (unidades)"), rows)


def _db_triggers(dictionary: dict, objects: dict | None = None) -> str:
    """Triggers de base de datos de las tablas del inventario (ALL_TRIGGERS), con su análisis si existe objetos_bd.json."""
    triggers = dictionary.get("triggers_bd")
    if triggers is None:
        return f"## 5. Triggers de base de datos\n\n{MISSING_DICTIONARY}"
    text = "## 5. Triggers de base de datos\n\nOrigen: `ALL_TRIGGERS`. Un trigger habilitado se dispara con las escrituras de la forma.\n\n"
    if objects is None:
        rows = [[f"`{name}`", f"`{t['nombre']}`", t["evento"], t["tipo"], t["estado"]] for name, items in sorted(triggers.items()) for t in items]
        return text + table(("Tabla", "Trigger", "Evento", "Tipo", "Estado"), rows)
    rows = []
    for name, items in sorted(triggers.items()):
        for t in items:
            record = objects["objetos"].get(f"TRIGGER:{t['nombre']}")
            analysis = _trigger_analysis(record)
            rows.append([f"`{name}`", f"`{t['nombre']}`", t["evento"], t["tipo"], t["estado"], *analysis])
    note = "Las tres últimas columnas salen de `objetos_bd.json` (ver `OBJETOS_BD.md`); `-` indica que el trigger no se analizó.\n\n"
    return text + note + table(("Tabla", "Trigger", "Evento", "Tipo", "Estado", "Escribe", "Sobrescribe", "Lanza error"), rows)


def _trigger_analysis(record: dict | None) -> list[object]:
    """Columnas de análisis de un trigger: tablas que escribe, columnas que sobrescribe y errores que lanza."""
    if record is None:
        return [None, None, None]
    return [
        sorted({op["tabla"] for op in record["escrituras"]}), record["columnas_nuevas_asignadas"],
        sorted({str(error["codigo"]) for error in record["errores"]}),
    ]


def _record_groups(groups: list[tuple[str, str]]) -> str:
    """Record groups de consulta que alimentan listas de valores."""
    rows = [[f"`{name}`", _tables_in(sql), f"`{sql[:200]}`"] for name, sql in groups]
    return "## 6. Record groups (listas de valores)\n\n" + table(("Record group", "Tablas", "SQL"), rows)


def _tables_in(sql: str) -> list[str]:
    """Tablas leídas por una consulta de record group."""
    names = {match.group(1).upper().split(".")[-1] for match in READ_RE.finditer(mask_text(sql)[1])}
    return sorted(names - NOT_TABLES)
