"""Escenario de datos de las pruebas y ejecución en desarrollo de los casos por regla, siempre con ROLLBACK.

`escenario_pruebas.json` (en la corrida) dice con qué solicitud real de desarrollo se prueba, qué operaciones se pueden
ejecutar y qué casos por regla se corren. Reglas de seguridad:

- Las consultas (`operaciones_solo_lectura`) corren su camino feliz y los casos que liste el escenario.
- Las operaciones que escriben solo corren si están en `operaciones_con_rollback`, siempre con `P_CONFIRMAR => FALSE`, y solo
  en casos que esperan un rechazo (código distinto de 0): la validación corta antes de escribir.
- Cada caso termina con ROLLBACK. Antes y después de la corrida se cuentan las filas de `vigilancia_escritura` con el
  usuario del escenario, desde otra conexión: si cambian, algo confirmó por su cuenta y la fase falla.

Formato:
    {"entrada": {"P_USUARIO": "UTPLSQL", "P_SOLICITUD": 123, ...},
     "operaciones_solo_lectura": ["PRC_CONSULTAR_SOLICITUD"],
     "operaciones_con_rollback": ["PRC_REGISTRAR_SINIESTRO"],
     "vigilancia_escritura": [{"tabla": "AVSOS_SNSTROS", "columna": "SNA_USRIO"}],
     "casos": [{"id": "TC-RN-015-1", "entrada": {"P_CDGO_SUCURSAL": 513}, "datos": "cómo se eligieron"},
               {"id": "TC-HALLAZGO-01", "operacion": "PRC_CONSULTAR_SOLICITUD", "regla": "RN-029-B",
                "esperado": {"codigo": 1011}, "entrada": {...}, "conceptos": [{"CNCPTO_VLOR": "01", "PRDOS": 1}]},
               {"id": "TC-OP-PRC_CONSULTAR_SOLICITUD", "comprobar": [{"campo": "NMRO_PLZA", "igual": 1836},
                {"campo": "FCHA_MRA", "igual": "HOY-30"}, {"campo": "CONCEPTOS", "minimo": 1},
                {"campo": "RIESGOS(1).ORIGEN", "igual": "V"}, {"campo": "PERIODOS", "no_nulo": true}]}],
     "datos": {...documentación libre...}}

Las fechas de la entrada aceptan AAAA-MM-DD o HOY, HOY-30, HOY+5 (relativas a TRUNC(SYSDATE)).

`comprobar` revisa la salida principal de la operación (el OUT que no es T_RESULTADO): `CAMPO`, una lista (su tamaño) o
`LISTA(n).CAMPO`, con `igual`, `no_nulo`, `nulo`, `minimo` o `maximo`. Un caso con comprobaciones pasa solo si el código es
el esperado y todas se cumplen. Los nombres se validan contra la especificación del paquete antes de conectarse.
"""
import json
import re
from pathlib import Path

from factory.compile_phase import CompileError, connect, connection_settings
from factory.config import RunParams

SCENARIO_FILE = "escenario_pruebas.json"
RESULT_FILE = "pruebas_ejecutadas.json"
REPORT_FILE = "PRUEBAS_EJECUTADAS.md"
READ_ONLY_PREFIX = "PRC_CONSULTAR"
DATE_RE = re.compile(r"^\d{4}-\d{2}-\d{2}$")
RELATIVE_DATE_RE = re.compile(r"^HOY(?:([+-])(\d{1,4}))?$")
IDENTIFIER_RE = re.compile(r"^[A-Z][A-Z0-9_]{0,29}$")
PARAM_RE = re.compile(r"^(\w+)\s+(IN OUT|IN|OUT)\s+([\w.]+(?:\([\d, ]+\))?)(?:\s+DEFAULT\s+.+)?$", re.IGNORECASE)
RECORD_RE = re.compile(r"TYPE\s+(\w+)\s+IS\s+RECORD\s*\((.*?)\);", re.IGNORECASE | re.DOTALL)
TABLE_RE = re.compile(r"TYPE\s+(\w+)\s+IS\s+TABLE\s+OF\s+(\w+)", re.IGNORECASE)
FIELD_PATH_RE = re.compile(r"^([A-Z][A-Z0-9_]{0,29})(?:\((\d{1,4})\)\.([A-Z][A-Z0-9_]{0,29}))?$")
CONCEPT_FIELDS = {"CNCPTO_VLOR": "VARCHAR2", "PRDOS": "NUMBER", "VLOR_AVSDO": "NUMBER", "VLOR_CNSTTDO": "NUMBER",
                  "FCHA_DSDE": "DATE", "FCHA_HSTA": "DATE"}
NOTIFICATION = "NOTIFICACION"


def load_scenario(run_dir: Path, design: dict) -> dict | None:
    """Lee y valida el escenario; None si la corrida no tiene.

    Raises:
        ValueError: si usa un campo de entrada que el diseño no define, marca como solo lectura una operación que no lo es,
            pide ejecutar con rollback una operación desconocida o un caso que escribe sin esperar un rechazo.
    """
    path = run_dir / SCENARIO_FILE
    if not path.exists():
        return None
    scenario = json.loads(path.read_text(encoding="utf-8"))
    known = {field["nombre"] for field in design["entrada"]}
    scenario["_tipos"] = {field["nombre"]: str(field.get("tipo", "")).upper() for field in design["entrada"]}
    _check_fields(scenario.get("entrada", {}), known, "entrada")
    public = {p["nombre"]: p for p in design["procedimientos"] if p["visibilidad"] != "privado"}
    read_only = {name for name, p in public.items() if is_read_only(p)}
    bad = [op for op in scenario.get("operaciones_solo_lectura", []) if op not in read_only]
    if bad:
        raise ValueError(
            f"{SCENARIO_FILE}: solo se pueden marcar operaciones públicas de solo lectura "
            f"({READ_ONLY_PREFIX}* o con 'solo lectura' / 'No escribe' en su descripción del diseño): {bad}"
        )
    unknown_ops = [op for op in scenario.get("operaciones_con_rollback", []) if op not in public]
    if unknown_ops:
        raise ValueError(f"{SCENARIO_FILE}: operaciones_con_rollback que no son públicas en el diseño: {unknown_ops}")
    _check_watch(scenario.get("vigilancia_escritura", []))
    for case in scenario.get("casos", []):
        _check_fields(case.get("entrada", {}), known, f"caso {case.get('id')}")
        for concept in case.get("conceptos", []):
            _check_fields(concept, set(CONCEPT_FIELDS), f"conceptos del caso {case.get('id')}")
    return scenario


def _check_fields(values: dict, known: set[str], where: str) -> None:
    """Rechaza campos que el diseño no define."""
    unknown = sorted(set(values) - known)
    if unknown:
        raise ValueError(f"{SCENARIO_FILE}: campos que el diseño no define en {where}: {unknown}")


def _check_watch(watch: list[dict]) -> None:
    """Los nombres de tabla y columna vigilados van en el SQL: solo se aceptan identificadores Oracle simples."""
    for item in watch:
        if not (IDENTIFIER_RE.match(str(item.get("tabla", ""))) and IDENTIFIER_RE.match(str(item.get("columna", "")))):
            raise ValueError(f"{SCENARIO_FILE}: vigilancia_escritura con identificador inválido: {item}")


def is_read_only(procedure: dict) -> bool:
    """True si el diseño declara que la operación no escribe: nombre PRC_CONSULTAR_* o descripción con 'solo lectura' o 'No escribe'."""
    description = str(procedure.get("descripcion", "")).lower()
    return procedure["nombre"].startswith(READ_ONLY_PREFIX) or "solo lectura" in description or "no escribe" in description


def call_declaration(params: list[str], package: str) -> tuple[list[str], list[str]]:
    """Variables locales y argumentos de la llamada según la firma.

    Omite los parámetros IN con DEFAULT, salvo P_CONFIRMAR, que siempre va en FALSE: la prueba nunca confirma.
    """
    declarations, arguments = [], []
    for raw in params:
        match = PARAM_RE.match(raw.strip())
        if not match:
            continue
        name, direction, kind = match.group(1), match.group(2).upper(), match.group(3)
        has_default = "DEFAULT" in raw.upper()
        if name == "P_ENTRADA":
            arguments.append("P_ENTRADA => l_entrada")
        elif name == "P_CONFIRMAR":
            arguments.append("P_CONFIRMAR => FALSE")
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


def entrada_assignments(scenario: dict, overrides: dict | None = None) -> list[str]:
    """Asignaciones `l_entrada.CAMPO := valor;` de la entrada base del escenario con los cambios del caso."""
    types = scenario.get("_tipos", {})
    values = {**scenario.get("entrada", {}), **(overrides or {})}
    return [f"l_entrada.{name} := {_typed_literal(value, types.get(name, ''))};" for name, value in values.items()]


def concept_assignments(concepts: list[dict]) -> list[str]:
    """Asignaciones de `l_entrada.P_CONCEPTOS(i)` para los conceptos del caso."""
    lines = []
    for index, concept in enumerate(concepts, start=1):
        lines += [f"l_entrada.P_CONCEPTOS({index}).{name} := {_typed_literal(value, CONCEPT_FIELDS[name])};"
                  for name, value in concept.items()]
    return lines


def _typed_literal(value: object, declared_type: str) -> str:
    """Literal PL/SQL; en un campo DATE acepta AAAA-MM-DD (TO_DATE, sin depender del NLS) o HOY[+-n]."""
    if declared_type.startswith("DATE") and isinstance(value, str):
        if DATE_RE.match(value):
            return f"TO_DATE('{value}', 'YYYY-MM-DD')"
        relative = RELATIVE_DATE_RE.match(value)
        if relative:
            offset = f" {relative.group(1)} {int(relative.group(2))}" if relative.group(1) else ""
            return f"TRUNC(SYSDATE){offset}"
    return sql_literal(value)


def is_enabled(case: dict, scenario: dict | None) -> bool:
    """True si el caso es un camino feliz de una operación de solo lectura del escenario."""
    return bool(scenario) and case["tipo_caso"] == "camino_feliz" and case["operaciones"][0] in scenario.get("operaciones_solo_lectura", [])


def records_with_warnings(spec_text: str) -> set[str]:
    """Tipos RECORD de la especificación que tienen un campo ADVERTENCIAS."""
    return {name.upper() for name, body in RECORD_RE.findall(spec_text) if re.search(r"\bADVERTENCIAS\b", body, re.IGNORECASE)}


def spec_types(spec_text: str) -> dict:
    """Tipos de la especificación: {"records": {TIPO: {CAMPO: tipo}}, "tablas": {TIPO_LISTA: TIPO_ELEMENTO}} (en mayúsculas)."""
    records = {}
    for name, body in RECORD_RE.findall(spec_text):
        fields = {}
        for raw in re.sub(r"--[^\n]*", "", body).split(","):
            parts = raw.split()
            if len(parts) >= 2:
                fields[parts[0].upper()] = parts[1].upper()
        records[name.upper()] = fields
    tables = {name.upper(): element.upper() for name, element in TABLE_RE.findall(spec_text)}
    return {"records": records, "tablas": tables}


def output_variable(declarations: list[str], package: str) -> tuple[str, str] | None:
    """Variable y tipo de la salida principal de la operación (el OUT que no es T_RESULTADO)."""
    for declaration in declarations:
        variable, kind = declaration.rstrip(";").split(" ", 1)
        kind = kind.upper().removeprefix(f"{package.upper()}.")
        if kind != "T_RESULTADO":
            return variable, kind
    return None


def field_expression(variable: str, record: str, path: str, types: dict) -> str:
    """Expresión PL/SQL que devuelve como texto el campo pedido de la salida.

    `CAMPO` da el valor (fechas en AAAA-MM-DD); una lista da su COUNT; `LISTA(n).CAMPO` da el campo del elemento n, o
    NULL si la lista tiene menos de n elementos.

    Raises:
        ValueError: si la ruta no es válida o el campo no existe en el tipo de la especificación.
    """
    match = FIELD_PATH_RE.match(path.upper())
    if not match:
        raise ValueError(f"{SCENARIO_FILE}: ruta de campo inválida en comprobar: {path}")
    field, index, subfield = match.groups()
    kind = types["records"].get(record, {}).get(field)
    if kind is None:
        raise ValueError(f"{SCENARIO_FILE}: {record} no tiene el campo {field}")
    target = f"{variable}.{field}"
    if index is None:
        return f"TO_CHAR({target}.COUNT)" if kind in types["tablas"] else _as_text(target, kind)
    element = types["tablas"].get(kind)
    sub_kind = types["records"].get(element or "", {}).get(subfield or "")
    if element is None or sub_kind is None:
        raise ValueError(f"{SCENARIO_FILE}: {field} no es una lista con el campo {subfield}")
    return f"CASE WHEN {target}.COUNT >= {int(index)} THEN {_as_text(f'{target}({int(index)}).{subfield}', sub_kind)} END"


def _as_text(expression: str, kind: str) -> str:
    """Texto de un valor escalar: las fechas en AAAA-MM-DD."""
    return f"TO_CHAR({expression}, 'YYYY-MM-DD')" if kind.startswith("DATE") else f"TO_CHAR({expression})"


def check_output(checks: list[dict], values: dict[str, str | None], today: str) -> list[dict]:
    """Compara cada comprobación con el valor obtenido. Devuelve una fila por comprobación con `ok`.

    Cada comprobación trae `campo` y una de: `igual` (valor; fechas AAAA-MM-DD o HOY±n), `no_nulo`, `nulo`,
    `minimo` o `maximo` (numéricos, también sobre el tamaño de una lista).
    """
    rows = []
    for check in checks:
        obtained = values.get(check["campo"].upper())
        if "igual" in check:
            wanted = _resolve_relative(check["igual"], today)
            ok = obtained is not None and _same(obtained, wanted)
            expected = f"= {wanted}"
        elif check.get("no_nulo"):
            ok, expected = obtained is not None, "no nulo"
            obtained = "(con valor)" if ok else None  # el valor no se guarda: puede ser un dato personal
        elif check.get("nulo"):
            ok, expected = obtained is None, "nulo"
        elif "minimo" in check:
            ok, expected = _number(obtained) is not None and _number(obtained) >= check["minimo"], f">= {check['minimo']}"
        elif "maximo" in check:
            ok, expected = _number(obtained) is not None and _number(obtained) <= check["maximo"], f"<= {check['maximo']}"
        else:
            raise ValueError(f"{SCENARIO_FILE}: comprobación sin condición: {check}")
        rows.append({"campo": check["campo"], "esperado": expected, "obtenido": obtained, "ok": ok})
    return rows


def _resolve_relative(value: object, today: str) -> object:
    """HOY±n a fecha AAAA-MM-DD con la fecha de la base; cualquier otro valor queda igual."""
    match = RELATIVE_DATE_RE.match(value) if isinstance(value, str) else None
    if not match:
        return value
    from datetime import date, timedelta

    offset = int(match.group(2) or 0) * (-1 if match.group(1) == "-" else 1)
    return (date.fromisoformat(today) + timedelta(days=offset)).isoformat()


def _number(value: str | None) -> float | None:
    """Número de un texto devuelto por TO_CHAR (acepta coma o punto decimal); None si no es numérico."""
    try:
        return float(str(value).replace(",", "."))
    except (TypeError, ValueError):
        return None


def _same(obtained: str, wanted: object) -> bool:
    """Igualdad numérica si ambos son números; si no, como texto."""
    if isinstance(wanted, (int, float)) and not isinstance(wanted, bool):
        return _number(obtained) == float(wanted)
    return obtained == str(wanted)


def build_block(package: str, operation: dict, scenario: dict, case: dict | None = None,
                warning_records: set[str] | None = None, types: dict | None = None) -> str:
    """Bloque anónimo que invoca la operación con la entrada del escenario y devuelve código y mensaje.

    Con `case`, aplica sus cambios de entrada y conceptos. Con `warning_records`, también devuelve la regla, los códigos de
    las advertencias (separados por coma) y la traza de PRC_LOG (CLIENT_INFO). Con `types` y `comprobar` en el caso,
    devuelve en :salida los campos pedidos (una línea CAMPO=valor; valor vacío es NULL) y en :hoy la fecha de la base.
    """
    declarations, arguments = call_declaration(operation["parametros"], package)
    case = case or {}
    lines = ["DECLARE", f"  l_entrada {package}.T_ENTRADA;", *[f"  {line}" for line in declarations], "  l_avisos VARCHAR2(4000);", "  l_campos_prueba VARCHAR2(4000);",
             "BEGIN", *[f"  {line}" for line in entrada_assignments(scenario, case.get("entrada"))],
             *[f"  {line}" for line in concept_assignments(case.get("conceptos", []))]]
    if warning_records is None:
        lines += [f"  {package}.{operation['nombre']}({', '.join(arguments)});"]
    else:
        lines += ["  DBMS_APPLICATION_INFO.SET_CLIENT_INFO(NULL);", f"  {package}.{operation['nombre']}({', '.join(arguments)});",
                  *_warning_lines(declarations, package, warning_records),
                  "  :regla := l_resultado.REGLA;", "  :avisos := l_avisos;",
                  "  :traza := SUBSTR(SYS_CONTEXT('USERENV', 'CLIENT_INFO'), 1, 200);"]
    if types is not None and case.get("comprobar"):
        lines += _output_lines(declarations, package, case["comprobar"], types, operation["nombre"])
    lines += ["  :codigo := l_resultado.CODIGO;", "  :mensaje := SUBSTR(l_resultado.MENSAJE, 1, 200);", "END;"]
    return "\n".join(lines)


def _output_lines(declarations: list[str], package: str, checks: list[dict], types: dict, operation: str) -> list[str]:
    """Líneas que arman :salida con los campos de las comprobaciones y devuelven :hoy.

    Raises:
        ValueError: si la operación no tiene una salida aparte de T_RESULTADO o un campo no existe.
    """
    output = output_variable(declarations, package)
    if output is None:
        raise ValueError(f"{SCENARIO_FILE}: {operation} no tiene una salida que comprobar")
    variable, record = output
    lines = ["  :hoy := TO_CHAR(TRUNC(SYSDATE), 'YYYY-MM-DD');"]
    for path in dict.fromkeys(check["campo"].upper() for check in checks):
        lines.append(f"  l_campos_prueba := l_campos_prueba || '{path}=' || {field_expression(variable, record, path, types)} || CHR(10);")
    return [*lines, "  :salida := l_campos_prueba;"]


def parse_output(text: str | None) -> dict[str, str | None]:
    """Valores de :salida (CAMPO=valor por línea); un valor vacío es NULL."""
    values = {}
    for line in (text or "").splitlines():
        name, _, value = line.partition("=")
        if name:
            values[name] = value or None
    return values


def _warning_lines(declarations: list[str], package: str, warning_records: set[str]) -> list[str]:
    """Recorre la lista ADVERTENCIAS de las salidas que la tienen y acumula sus códigos en l_avisos."""
    lines = []
    for declaration in declarations:
        variable, kind = declaration.rstrip(";").split(" ", 1)
        if kind.upper().removeprefix(f"{package.upper()}.") in warning_records:
            lines += [f"  FOR i IN 1 .. {variable}.ADVERTENCIAS.COUNT LOOP",
                      f"    l_avisos := l_avisos || ',' || {variable}.ADVERTENCIAS(i).CODIGO;", "  END LOOP;"]
    return lines


def resolve_cases(scenario: dict, catalog: list[dict], operations: dict[str, dict]) -> list[dict]:
    """Casos a ejecutar: los caminos felices de solo lectura y los casos del escenario, con su operación y esperado.

    Raises:
        ValueError: si un caso no existe en el catálogo y no trae operación y esperado, usa una operación no habilitada o
            pide ejecutar una operación que escribe sin esperar un rechazo.
    """
    by_id = {case["id"]: case for case in catalog}
    resolved = [{**case, "operacion": case["operaciones"][0], "entrada": {}, "conceptos": [], "datos": ""}
                for case in catalog if is_enabled(case, scenario)]
    enabled = {case["id"]: case for case in resolved}
    for item in scenario.get("casos", []):
        if item["id"] in enabled:  # camino feliz ya habilitado: el escenario solo agrega entrada y comprobaciones
            enabled[item["id"]].update(entrada=item.get("entrada", {}), comprobar=item.get("comprobar", []),
                                       datos=item.get("datos", ""))
            continue
        base = by_id.get(item["id"])
        if base is None and not (item.get("operacion") and item.get("esperado")):
            raise ValueError(f"{SCENARIO_FILE}: el caso {item['id']} no está en casos_prueba.json y no trae operacion y esperado")
        case = {**(base or {"tipo_caso": item.get("tipo", "caracterizacion"), "regla": item.get("regla", ""), "descripcion": item.get("nota", "")}),
                **{key: item[key] for key in ("operacion", "esperado", "regla") if key in item}}
        case.update(id=item["id"], entrada=item.get("entrada", {}), conceptos=item.get("conceptos", []),
                    datos=item.get("datos", ""), nota=item.get("nota", ""), comprobar=item.get("comprobar", []))
        case.setdefault("operacion", (base or {}).get("operaciones", [""])[0])
        _check_executable(case, scenario, operations)
        resolved.append(case)
    return resolved


def _check_executable(case: dict, scenario: dict, operations: dict[str, dict]) -> None:
    """Una operación que escribe solo se ejecuta si está habilitada con rollback y el caso espera un rechazo."""
    name = case["operacion"]
    if name not in operations:
        raise ValueError(f"{SCENARIO_FILE}: el caso {case['id']} usa una operación que no existe en el diseño: {name}")
    if name in scenario.get("operaciones_solo_lectura", []):
        return
    if name not in scenario.get("operaciones_con_rollback", []):
        raise ValueError(f"{SCENARIO_FILE}: el caso {case['id']} usa {name}, que no está en operaciones_solo_lectura "
                         "ni en operaciones_con_rollback")
    if case["esperado"].get("codigo") == 0:
        raise ValueError(f"{SCENARIO_FILE}: el caso {case['id']} ejecutaría {name} hasta escribir (esperado 0): "
                         "las operaciones que escriben solo se prueban en casos que esperan un rechazo")


def evaluate(expected: dict, code: int | None, warnings: list[int]) -> str:
    """OK si el código coincide; en una notificación también vale que el código esté entre las advertencias."""
    wanted = expected.get("codigo")
    if code == wanted or (expected.get("categoria") == NOTIFICATION and wanted in warnings):
        return "OK"
    return "FALLA"


def count_watched(cursor, watch: list[dict], user: str) -> dict[str, int]:
    """Filas de cada tabla vigilada con el usuario de la prueba (identificadores validados en load_scenario)."""
    counts = {}
    for item in watch:
        cursor.execute(f"SELECT COUNT(*) FROM {item['tabla']} WHERE {item['columna']} = :usuario", usuario=user)
        counts[item["tabla"]] = cursor.fetchone()[0]
    return counts


def run_case(cursor, package: str, operation: dict, scenario: dict, case: dict, warning_records: set[str],
             types: dict | None = None) -> dict:
    """Ejecuta un caso y devuelve su fila de resultado (el ROLLBACK lo hace el llamador).

    El caso pasa si el código es el esperado y, cuando trae `comprobar`, si se cumplen todas las comprobaciones de la salida.
    """
    import oracledb  # importación tardía: el resto del módulo se prueba sin el cliente Oracle

    checks = case.get("comprobar", [])
    names = ("mensaje", "regla", "avisos", "traza", *(("salida", "hoy") if checks else ()))
    outputs = {name: cursor.var(str, 4000) for name in names}
    code = cursor.var(int)
    row = {"caso": case["id"], "regla": case.get("regla", ""), "operacion": case["operacion"], "tipo": case.get("tipo_caso", ""),
           "esperado": case["esperado"].get("codigo"), "constante": case["esperado"].get("constante", ""), "datos": case.get("datos", "")}
    try:
        cursor.execute(build_block(package, operation, scenario, case, warning_records, types), codigo=code, **outputs)
    except oracledb.DatabaseError as error:  # un error de Oracle en un caso no detiene los demás
        return {**row, "obtenido": None, "resultado": "ERROR", "mensaje": str(error).splitlines()[0][:200]}
    warnings = [int(item) for item in (outputs["avisos"].getvalue() or "").split(",") if item]
    result = evaluate(case["esperado"], code.getvalue(), warnings)
    checked = []
    if checks:
        checked = check_output(checks, parse_output(outputs["salida"].getvalue()), outputs["hoy"].getvalue())
        if result == "OK" and not all(item["ok"] for item in checked):
            result = "FALLA"
    return {**row, "obtenido": code.getvalue(), "regla_obtenida": outputs["regla"].getvalue(), "advertencias": warnings,
            "mensaje": outputs["mensaje"].getvalue(), "traza": outputs["traza"].getvalue(), "comprobaciones": checked,
            "resultado": result}


def render_report(package: str, rows: list[dict], watch_before: dict, watch_after: dict) -> str:
    """Informe en Markdown de la ejecución: resumen, vigilancia de escritura y una fila por caso."""
    totals = {status: sum(1 for row in rows if row["resultado"] == status) for status in ("OK", "FALLA", "ERROR")}
    lines = [f"# Pruebas ejecutadas en desarrollo: {package}", "",
             "Generado por la fase `ejecutar_pruebas`. Cada caso termina con ROLLBACK y las operaciones que escriben se "
             "llaman con `P_CONFIRMAR => FALSE`. No se edita a mano.", "",
             f"- Casos: {len(rows)}. OK: {totals['OK']}. FALLA: {totals['FALLA']}. ERROR: {totals['ERROR']}.",
             f"- Filas del usuario de prueba antes: {watch_before or 'sin vigilancia'}; después: {watch_after or 'sin vigilancia'}.",
             "", "| Caso | Regla | Operación | Esperado | Obtenido | Advertencias | Resultado | Mensaje |", "|---|---|---|---|---|---|---|---|"]
    for row in rows:
        message = str(row.get("mensaje") or "").replace("|", "/")[:90]
        lines.append(f"| {row['caso']} | {row['regla']} | {row['operacion']} | {row['esperado']} | {row['obtenido']} | "
                     f"{','.join(map(str, row.get('advertencias', [])))} | {row['resultado']} | {message} |")
    checked = [row for row in rows if row.get("comprobaciones")]
    if checked:
        lines += ["", "## Comprobaciones de la salida", "", "| Caso | Campo | Esperado | Obtenido | Resultado |", "|---|---|---|---|---|"]
        for row in checked:
            lines += [f"| {row['caso']} | {item['campo']} | {item['esperado']} | {item['obtenido']} | {'OK' if item['ok'] else 'FALLA'} |"
                      for item in row["comprobaciones"]]
    return "\n".join(lines) + "\n"


def run_scenario_phase(params: RunParams) -> Path:
    """Fase ejecutar_pruebas: corre en dev los casos habilitados por el escenario y compara el código esperado.

    Raises:
        CompileError: si falta el escenario o los casos, o si la vigilancia detecta filas confirmadas por la prueba.
    """
    design = json.loads((params.run_dir / "design.json").read_text(encoding="utf-8"))
    scenario = load_scenario(params.run_dir, design)
    cases_path = params.run_dir / "casos_prueba.json"
    if not scenario or not cases_path.exists():
        raise CompileError(f"Faltan {SCENARIO_FILE} o casos_prueba.json (ejecuta la fase pruebas)")
    operations = {p["nombre"]: p for p in design["procedimientos"] if p["visibilidad"] != "privado"}
    cases = resolve_cases(scenario, json.loads(cases_path.read_text(encoding="utf-8"))["casos"], operations)
    spec_path = params.run_dir / "output" / f"{params.paquete}.pks"
    spec_text = spec_path.read_text(encoding="utf-8") if spec_path.exists() else ""
    warning_records, types = records_with_warnings(spec_text), spec_types(spec_text)
    for case in cases:  # una ruta de campo inválida se rechaza antes de conectarse
        if case.get("comprobar"):
            build_block(params.paquete, operations[case["operacion"]], scenario, case, warning_records, types)
    watch, user = scenario.get("vigilancia_escritura", []), scenario.get("entrada", {}).get("P_USUARIO", "")
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        before = count_watched(cursor, watch, user)
        rows = []
        for case in cases:
            rows.append(run_case(cursor, params.paquete, operations[case["operacion"]], scenario, case, warning_records, types))
            connection.rollback()  # nunca se confirma nada
    with connect(connection_settings()) as connection:  # otra sesión: solo ve lo que alguien confirmó
        after = count_watched(connection.cursor(), watch, user)
    target = params.run_dir / RESULT_FILE
    target.write_text(json.dumps(rows, indent=1, ensure_ascii=False), encoding="utf-8")
    (params.run_dir / REPORT_FILE).write_text(render_report(params.paquete, rows, before, after), encoding="utf-8")
    for row in rows:
        print(f"{row['resultado']:5} {row['caso']}: esperado {row['esperado']}, obtenido {row['obtenido']} ({row['mensaje']})")
    if before != after:
        raise CompileError(f"La vigilancia detectó filas confirmadas por la prueba: antes {before}, después {after}. Avisa al DBA")
    return target
