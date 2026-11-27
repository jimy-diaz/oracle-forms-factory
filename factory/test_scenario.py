"""Escenario de datos de las pruebas y ejecución de solo lectura de los casos de camino feliz.

`escenario_pruebas.json` (en la corrida) dice con qué solicitud real de desarrollo se prueba y qué operaciones son seguras
de ejecutar. Solo se ejecutan operaciones de consulta (`PRC_CONSULTAR_*`): no escriben, y la sesión termina siempre con
ROLLBACK. Las operaciones que escriben (ingreso, retiro, devolución...) quedan deshabilitadas: modificarían datos de
desarrollo, y algunas confirman por su cuenta o escriben por DB link; eso requiere una decisión y un ambiente aparte.

Formato:
    {"entrada": {"P_USUARIO": "UTPLSQL", "P_SOLICITUD": 123, ...},
     "operaciones_solo_lectura": ["PRC_CONSULTAR_SOLICITUD"], "datos": {...documentación libre...}}
"""
import json
import re
from pathlib import Path

from factory.compile_phase import CompileError, connect, connection_settings
from factory.config import RunParams

SCENARIO_FILE = "escenario_pruebas.json"
RESULT_FILE = "pruebas_ejecutadas.json"
READ_ONLY_PREFIX = "PRC_CONSULTAR"
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
PARAM_RE = re.compile(r"^(\w+)\s+(IN OUT|IN|OUT)\s+([\w.]+(?:\([\d, ]+\))?)(?:\s+DEFAULT\s+.+)?$", re.IGNORECASE)


def load_scenario(run_dir: Path, design: dict) -> dict | None:
    """Lee y valida el escenario; None si la corrida no tiene.

    Raises:
        ValueError: si usa un campo de entrada que el diseño no define, o marca como solo lectura una operación que no es
            una consulta pública del diseño.
    """
    path = run_dir / SCENARIO_FILE
    if not path.exists():
        return None
    scenario = json.loads(path.read_text(encoding="utf-8"))
    known = {field["nombre"] for field in design["entrada"]}
    scenario["_tipos"] = {field["nombre"]: str(field.get("tipo", "")).upper() for field in design["entrada"]}
    unknown = sorted(set(scenario.get("entrada", {})) - known)
    if unknown:
        raise ValueError(f"{SCENARIO_FILE}: campos de entrada que el diseño no define: {unknown}")
    read_only = {p["nombre"] for p in design["procedimientos"] if p["visibilidad"] != "privado" and is_read_only(p)}
    bad = [op for op in scenario.get("operaciones_solo_lectura", []) if op not in read_only]
    if bad:
        raise ValueError(
            f"{SCENARIO_FILE}: solo se pueden marcar operaciones públicas de solo lectura "
            f"({READ_ONLY_PREFIX}* o con 'solo lectura' / 'No escribe' en su descripción del diseño): {bad}"
        )
    return scenario


def is_read_only(procedure: dict) -> bool:
    """True si el diseño declara que la operación no escribe: nombre PRC_CONSULTAR_* o descripción con 'solo lectura' o 'No escribe'."""
    description = str(procedure.get("descripcion", "")).lower()
    return procedure["nombre"].startswith(READ_ONLY_PREFIX) or "solo lectura" in description or "no escribe" in description


def call_declaration(params: list[str], package: str) -> tuple[list[str], list[str]]:
    """Variables locales y argumentos de la llamada de una operación, según su firma (omite los parámetros IN con DEFAULT)."""
    declarations, arguments = [], []
    for raw in params:
        match = PARAM_RE.match(raw.strip())
        if not match:
            continue
        name, direction, kind = match.group(1), match.group(2).upper(), match.group(3)
        has_default = "DEFAULT" in raw.upper()
        if name == "P_ENTRADA":
            arguments.append("P_ENTRADA => l_entrada")
        elif direction != "IN" or not has_default:
            declarations.append(f"l_{name[2:].lower()} {package + '.' if kind.upper().startswith('T_') else ''}{kind};")
            arguments.append(f"{name} => l_{name[2:].lower()}")
    return declarations, arguments


def sql_literal(value: object) -> str:
    """Literal PL/SQL de un valor del escenario."""
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "TRUE" if value else "FALSE"
    if isinstance(value, (int, float)):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def entrada_assignments(scenario: dict) -> list[str]:
    """Asignaciones `l_entrada.CAMPO := valor;` del escenario (el campo sin el prefijo P_ no existe: se usa el nombre completo)."""
    types = scenario.get("_tipos", {})
    return [f"l_entrada.{name} := {_typed_literal(value, types.get(name, ''))};" for name, value in scenario.get("entrada", {}).items()]


def _typed_literal(value: object, declared_type: str) -> str:
    """Literal PL/SQL; una fecha ISO (AAAA-MM-DD) de un campo DATE se convierte con TO_DATE para no depender del NLS."""
    if declared_type.startswith("DATE") and isinstance(value, str) and DATE_RE.match(value):
        return f"TO_DATE('{value}', 'YYYY-MM-DD')"
    return sql_literal(value)


def is_enabled(case: dict, scenario: dict | None) -> bool:
    """True si el caso es un camino feliz de una operación de solo lectura del escenario."""
    return bool(scenario) and case["tipo_caso"] == "camino_feliz" and case["operaciones"][0] in scenario.get("operaciones_solo_lectura", [])


def build_block(package: str, operation: dict, scenario: dict) -> str:
    """Bloque anónimo que invoca la operación con la entrada del escenario y devuelve código y mensaje."""
    declarations, arguments = call_declaration(operation["parametros"], package)
    lines = ["DECLARE", f"  l_entrada {package}.T_ENTRADA;", *[f"  {line}" for line in declarations], "BEGIN",
             *[f"  {line}" for line in entrada_assignments(scenario)],
             f"  {package}.{operation['nombre']}({', '.join(arguments)});",
             "  :codigo := l_resultado.CODIGO;", "  :mensaje := SUBSTR(l_resultado.MENSAJE, 1, 200);", "END;"]
    return "\n".join(lines)


def run_scenario_phase(params: RunParams) -> Path:
    """Fase ejecutar_pruebas: corre en dev los casos de camino feliz de solo lectura y compara el código esperado.

    Raises:
        CompileError: si falta el escenario o los casos (ejecuta `pruebas` y crea `escenario_pruebas.json`).
    """
    design = json.loads((params.run_dir / "design.json").read_text(encoding="utf-8"))
    scenario = load_scenario(params.run_dir, design)
    cases_path = params.run_dir / "casos_prueba.json"
    if not scenario or not cases_path.exists():
        raise CompileError(f"Faltan {SCENARIO_FILE} o casos_prueba.json (ejecuta la fase pruebas)")
    cases = [c for c in json.loads(cases_path.read_text(encoding="utf-8"))["casos"] if is_enabled(c, scenario)]
    operations = {p["nombre"]: p for p in design["procedimientos"]}
    results = []
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        for case in cases:
            code, message = cursor.var(int), cursor.var(str)
            cursor.execute(build_block(params.paquete, operations[case["operaciones"][0]], scenario), codigo=code, mensaje=message)
            expected = case["esperado"]["codigo"]
            results.append({"caso": case["id"], "esperado": expected, "obtenido": code.getvalue(), "mensaje": message.getvalue(),
                            "resultado": "OK" if code.getvalue() == expected else "FALLA"})
        connection.rollback()  # nunca se confirma nada
    target = params.run_dir / RESULT_FILE
    target.write_text(json.dumps(results, indent=1, ensure_ascii=False), encoding="utf-8")
    for row in results:
        print(f"{row['resultado']:5} {row['caso']}: esperado {row['esperado']}, obtenido {row['obtenido']} ({row['mensaje']})")
    return target
