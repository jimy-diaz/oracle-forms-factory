"""Sondeo de consultas del paquete generado contra la base real (vía el MCP de Oracle, solo lectura).

La fábrica no se conecta a la base: este módulo prepara las consultas de sondeo y evalúa los resultados que
una persona o un agente obtiene con el MCP. Detecta lo que el parseo no ve: consultas de parámetros que
devuelven 0 filas o más de una.
"""
import hashlib
import json
import re
from dataclasses import dataclass
from pathlib import Path

from factory.config import RunParams
from factory.plsql_scan import find_definitions

# Valores reales de ambiente (parámetros de la forma, documentación 1.3) para evaluar las consultas de parámetros.
KNOWN_BIND_VALUES = {"SUCURSAL": "'2501'", "COMPANIA": "'40'"}
PROBES_FILE = "probes.json"
RESULTS_FILE = "probe_results.json"
CONSTANT_RE = re.compile(r"(?im)^\s*(C_[A-Z0-9_]+)\s+CONSTANT\s+[^:]+:=\s*([^;]+);")
STATEMENT_RE = re.compile(
    r"(?is)(?:;|\bBEGIN|\bTHEN|\bELSE|\bLOOP|\bIS|\bAS|\bEXCEPTION|\bFOR\s+\w+\s+IN\s*\()\s*(SELECT\b.*?)(?=;|\)\s*LOOP)"
)
BIND_RE = re.compile(r"\b(?:P|V|R)_\w+(?:\.\w+)*")
SINGLE_ROW_MARKERS = re.compile(r"(?i)\b(ROWNUM|FETCH\s+FIRST|COUNT\s*\(|MAX\s*\(|MIN\s*\(|SUM\s*\(|AVG\s*\()")


@dataclass(frozen=True)
class Probe:
    """Una consulta del paquete lista para sondear.

    Attributes:
        id: identificador estable (p<n>).
        procedure: procedimiento donde vive.
        sql: consulta con constantes resueltas y variables en NULL, sin INTO.
        has_binds: True si usaba variables del programa (el sondeo solo valida el parseo).
        single_row: True si era SELECT INTO sin ROWNUM ni agregado (debe devolver exactamente una fila).
    """

    id: str
    procedure: str
    sql: str
    has_binds: bool
    single_row: bool

    def to_dict(self) -> dict:
        """Representación serializable."""
        return self.__dict__.copy()


def _without_comments(text: str) -> str:
    """Quita comentarios conservando los literales."""
    return re.sub(r"--[^\n]*", "", re.sub(r"/\*.*?\*/", "", text, flags=re.DOTALL))


def extract_probes(spec: str, body: str) -> list[Probe]:
    """Extrae las consultas SELECT del cuerpo y las prepara para sondear."""
    constants = {name.upper(): value.strip() for name, value in CONSTANT_RE.findall(spec + "\n" + body)}
    text = _without_comments(body)
    probes: list[Probe] = []
    for definition in find_definitions(text):
        block = text[definition.start : definition.end]
        for match in STATEMENT_RE.finditer(block):
            statement = match.group(1)
            if re.search(r"(?i)\bINSERT\s+INTO\b[^;]*$", block[: match.start(1)][-200:]):
                continue
            probes.append(_to_probe(f"p{len(probes) + 1}", definition.name, statement, constants))
    return probes


def _to_probe(probe_id: str, procedure: str, statement: str, constants: dict[str, str]) -> Probe:
    """Convierte una sentencia PL/SQL en una consulta ejecutable de solo lectura."""
    sql = re.sub(r"\s+", " ", statement).strip()
    single_row = bool(re.search(r"(?i)\bINTO\b", sql)) and not SINGLE_ROW_MARKERS.search(sql)
    sql = re.sub(r"(?is)\bINTO\b.*?\bFROM\b", "FROM", sql, count=1)
    sql = re.sub(r"(?i)\bFOR UPDATE\b.*$", "", sql)
    sql = re.sub(r"\bC_[A-Z0-9_]+\b", lambda m: constants.get(m.group(0).upper(), "NULL"), sql)
    unresolved = False

    def substitute(match: re.Match) -> str:
        """Sustituye una variable por un valor real conocido o por NULL (y la marca como no resuelta)."""
        nonlocal unresolved
        name = match.group(0).upper()
        if re.search(r"(?i)\b(?:FROM|JOIN)\s*$", match.string[: match.start()]):
            return match.group(0)
        for key, value in KNOWN_BIND_VALUES.items():
            if key in name:
                return value
        unresolved = True
        return "NULL"

    sql = BIND_RE.sub(substitute, sql).replace("%TYPE", "")
    return Probe(probe_id, procedure, sql, unresolved, single_row)


def probe_query(probes: list[Probe]) -> str:
    """Una sola consulta que sondea todas: filas de las que no usan variables y 0 filas (solo parseo) de las demás."""
    parts = []
    for probe in probes:
        where = " WHERE 1 = 0" if probe.has_binds else ""
        parts.append(f"SELECT '{probe.id}' AS ID, COUNT(*) AS N FROM ({probe.sql}){where}")
    return " UNION ALL ".join(parts)


def write_probes(run_dir: Path, probes: list[Probe]) -> Path:
    """Guarda la lista de sondeos y la consulta combinada."""
    target = run_dir / PROBES_FILE
    payload = {"consulta": probe_query(probes), "sondeos": [probe.to_dict() for probe in probes]}
    target.write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    return target


def _body_hash(run_dir: Path, package: str) -> str:
    """Hash del cuerpo generado, para saber a qué código corresponden los resultados del sondeo."""
    return hashlib.sha256((run_dir / "output" / f"{package}.pkb").read_bytes()).hexdigest()


def run_probe_export(params: RunParams) -> Path:
    """Fase sondeo: escribe probes.json con la consulta combinada y el hash del cuerpo."""
    output = params.run_dir / "output"
    spec = (output / f"{params.paquete}.pks").read_text(encoding="utf-8")
    body = (output / f"{params.paquete}.pkb").read_text(encoding="utf-8")
    probes = extract_probes(spec, body)
    target = write_probes(params.run_dir, probes)
    payload = json.loads(target.read_text(encoding="utf-8"))
    payload["cuerpo_sha256"] = _body_hash(params.run_dir, params.paquete)
    target.write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    return target


def probe_findings(params: RunParams) -> tuple[list[str] | None, list[str]]:
    """Hallazgos del sondeo para verify: (errores o None si no hay resultados, avisos)."""
    probes_path, results_path = params.run_dir / PROBES_FILE, params.run_dir / RESULTS_FILE
    if not probes_path.exists() or not results_path.exists():
        return None, ["Sondeo de consultas en la base NO ejecutado (fases sondeo y resultados del MCP)"]
    payload = json.loads(probes_path.read_text(encoding="utf-8"))
    if payload.get("cuerpo_sha256") != _body_hash(params.run_dir, params.paquete):
        return None, ["Sondeo de consultas desactualizado: el cuerpo cambió; repetir la fase sondeo"]
    rows = {item["ID"]: int(item["N"]) for item in json.loads(results_path.read_text(encoding="utf-8"))}
    return evaluate(payload["sondeos"], rows), []


def evaluate(probes: list[dict], rows: dict[str, int]) -> list[str]:
    """Hallazgos del sondeo: consultas sin variables con 0 filas, o SELECT INTO de una sola fila con más de una."""
    findings: list[str] = []
    for probe in probes:
        count = rows.get(probe["id"])
        if count is None:
            findings.append(f"{probe['procedure']} ({probe['id']}): sin resultado de sondeo")
        elif not probe["has_binds"] and count == 0:
            findings.append(f"{probe['procedure']} ({probe['id']}): consulta de parámetros sin variables devuelve 0 filas")
        elif not probe["has_binds"] and probe["single_row"] and count > 1:
            findings.append(f"{probe['procedure']} ({probe['id']}): SELECT INTO devuelve {count} filas (TOO_MANY_ROWS)")
    return findings
