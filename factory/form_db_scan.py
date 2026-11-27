"""Escaneo determinístico de las operaciones sobre base de datos de una forma Oracle Forms (sin LLM).

Lee las unidades de código del .fmt (triggers y program units), los bloques de datos y los record groups.
"""
import re
from dataclasses import dataclass, field
from pathlib import Path

from factory.form_indexer import SECTION_RE, Unit, index_fmt
from factory.plsql_facts import (  # noqa: F401  (se reexportan para los módulos de documentación)
    DYNAMIC_RE, EXTERNAL_CALL_RE, NOT_PACKAGES, NOT_TABLES, READ_RE, DbOperation, mask_text, scan_operations, table_name,
)

TRANSACTION_RE = re.compile(
    r"(?i)\b(COMMIT_FORM|ISSUE_ROLLBACK|ROLLBACK_FORM|ROLLBACK|COMMIT|POST|INSERT_RECORD|UPDATE_RECORD|"
    r"DELETE_RECORD|CREATE_RECORD|LOCK_RECORD)\b(?=\s*(?:;|\())"
)
DO_KEY_RE = re.compile(r"(?i)\bDO_KEY\s*\(\s*'(COMMIT_FORM|ENTER_QUERY|EXECUTE_QUERY|DELETE_RECORD|CREATE_RECORD)'")
BLOCK_PROPERTY_RE = re.compile(r"^ {3}[*^o] (\S.*?)(?:\s{2,}(.*))?$")
RECORD_GROUP_NAME_RE = re.compile(r"^ {3}[*^o] Name\s{2,}(\S.*?)\s*$")
BLOCK_PROPERTIES = {
    "Database Data Block": "es_bloque_bd",
    "Query Data Source Type": "tipo_origen",
    "Query Data Source Name": "tabla_consulta",
    "WHERE Clause": "where",
    "Insert Allowed": "insertar",
    "Update Allowed": "actualizar",
    "Delete Allowed": "eliminar",
    "DML Data Target Name": "tabla_dml",
}


@dataclass
class UnitScan:
    """Resultado del escaneo de una unidad de código."""

    unit: Unit
    operations: list[DbOperation] = field(default_factory=list)
    transactions: list[tuple[str, int]] = field(default_factory=list)
    external_calls: list[tuple[str, int]] = field(default_factory=list)
    dynamic_sql: list[tuple[str, int]] = field(default_factory=list)
    unit_calls: set[str] = field(default_factory=set)


@dataclass(frozen=True)
class BlockInfo:
    """Bloque de datos de la forma con su origen y permisos DML."""

    name: str
    properties: dict[str, str]

    @property
    def table(self) -> str:
        """Tabla base del bloque (destino DML o fuente de consulta); vacío si no es de base de datos."""
        return (self.properties.get("tabla_dml") or self.properties.get("tabla_consulta") or "").upper()


def _line_of(unit: Unit, text: str, position: int) -> int:
    """Línea aproximada del .fmt de una posición del cuerpo de la unidad."""
    return unit.line_start + text.count("\n", 0, position)


def _scan_markers(unit: Unit, no_comments: str, masked: str, scan: UnitScan) -> None:
    """Transacciones, llamadas externas y SQL dinámico de una unidad."""
    for match in TRANSACTION_RE.finditer(masked):
        scan.transactions.append((match.group(1).upper(), _line_of(unit, masked, match.start())))
    for match in DO_KEY_RE.finditer(no_comments):
        scan.transactions.append((f"DO_KEY({match.group(1).upper()})", _line_of(unit, no_comments, match.start())))
    for match in DYNAMIC_RE.finditer(masked):
        scan.dynamic_sql.append((re.sub(r"\s+", " ", match.group(1).upper()), _line_of(unit, masked, match.start())))
    for match in EXTERNAL_CALL_RE.finditer(masked.upper()):
        if match.group(1) not in NOT_PACKAGES and not match.group(1).endswith("$"):
            scan.external_calls.append((f"{match.group(1)}.{match.group(2)}", _line_of(unit, masked, match.start())))


def scan_units(units: list[Unit]) -> list[UnitScan]:
    """Escanea todas las unidades y resuelve a qué program units llama cada una."""
    names = sorted({u.name.upper() for u in units if u.kind == "program_unit" and len(u.name) >= 3}, key=len, reverse=True)
    calls_re = re.compile(r"(?<![:\w.])(" + "|".join(re.escape(n) for n in names) + r")\b", re.I) if names else None
    scans: list[UnitScan] = []
    for unit in units:
        no_comments, masked = mask_text(unit.body)
        scan = UnitScan(unit, scan_operations(unit.line_start, no_comments, masked))
        _scan_markers(unit, no_comments, masked, scan)
        if calls_re:
            scan.unit_calls = {n.upper() for n in calls_re.findall(masked)} - {unit.name.upper()}
        scans.append(scan)
    return scans


def reachable_operations(scans: list[UnitScan], start: UnitScan) -> list[tuple[DbOperation, str]]:
    """Operaciones directas de 'start' y las alcanzables por llamadas a program units, con la unidad que las hace."""
    by_name: dict[str, list[UnitScan]] = {}
    for scan in scans:
        if scan.unit.kind == "program_unit":
            by_name.setdefault(scan.unit.name.upper(), []).append(scan)
    result = [(op, start.unit.name) for op in start.operations]
    seen: set[str] = set()
    pending = sorted(start.unit_calls)
    while pending:
        name = pending.pop()
        if name in seen:
            continue
        seen.add(name)
        for callee in by_name.get(name, []):
            result += [(op, callee.unit.name) for op in callee.operations]
            pending += sorted(callee.unit_calls - seen)
    return result


def parse_blocks(fmt_path: Path) -> list[BlockInfo]:
    """Bloques de datos de la forma con su tabla base y permisos de inserción, actualización y borrado."""
    blocks: list[BlockInfo] = []
    in_blocks, name, props = False, "", {}
    for line in fmt_path.read_text(encoding="utf-8", errors="replace").splitlines():
        section = SECTION_RE.match(line)
        if section and not section.group(2).strip():
            in_blocks = section.group(1).strip() == "Blocks"
            continue
        match = BLOCK_PROPERTY_RE.match(line) if in_blocks else None
        if not match:
            continue
        label, value = match.group(1), (match.group(2) or "").strip()
        if label == "Name":
            if name:
                blocks.append(BlockInfo(name, props))
            name, props = value, {}
        elif label in BLOCK_PROPERTIES:
            props[BLOCK_PROPERTIES[label]] = value
    if name:
        blocks.append(BlockInfo(name, props))
    return blocks


def parse_record_groups(fmt_path: Path) -> list[tuple[str, str]]:
    """Record groups de tipo consulta como (nombre, SQL), que alimentan las listas de valores."""
    groups: list[tuple[str, str]] = []
    in_section, name, query, collecting = False, "", [], False
    for line in fmt_path.read_text(encoding="utf-8", errors="replace").splitlines():
        section = SECTION_RE.match(line)
        if section and not section.group(2).strip():
            in_section = section.group(1).strip() == "Record Groups"
        if not in_section:
            continue
        match = RECORD_GROUP_NAME_RE.match(line)
        if collecting and (BLOCK_PROPERTY_RE.match(line) or re.match(r"^\s+-{10}\s*$", line)):
            groups.append((name, " ".join(" ".join(query).split())))
            collecting, query = False, []
        if match:
            name = match.group(1)
        if collecting:
            query.append(line.strip())
        elif line.startswith("   * Record Group Query"):
            collecting, query = True, [line.split("Record Group Query", 1)[1].strip()]
    if collecting:
        groups.append((name, " ".join(" ".join(query).split())))
    return groups


def table_usage(
    scans: list[UnitScan], blocks: list[BlockInfo], groups: list[tuple[str, str]]
) -> dict[str, dict]:
    """Uso de cada tabla: conteo por operación, unidades que escriben o leen, bloques base y record groups."""
    usage: dict[str, dict] = {}

    def entry(table: str) -> dict:
        return usage.setdefault(table, {
            "ops": {}, "escriben": set(), "leen": set(), "bloques": set(), "record_groups": set(),
        })

    for scan in scans:
        for op in scan.operations:
            item = entry(op.table)
            item["ops"][op.operation] = item["ops"].get(op.operation, 0) + 1
            item["leen" if op.operation == "SELECT" else "escriben"].add(scan.unit.label)
    for block in (b for b in blocks if b.table):
        entry(block.table)["bloques"].add(block.name)
    for name, sql in groups:
        for match in READ_RE.finditer(mask_text(sql)[1]):
            if table_name(match.group(1)) not in NOT_TABLES:
                entry(table_name(match.group(1)))["record_groups"].add(name)
    return dict(sorted(usage.items()))


def scan_form(fmt_path: Path) -> tuple[list[UnitScan], list[BlockInfo], list[tuple[str, str]]]:
    """Escaneo completo de una forma: unidades, bloques y record groups."""
    return scan_units(index_fmt(fmt_path)), parse_blocks(fmt_path), parse_record_groups(fmt_path)
