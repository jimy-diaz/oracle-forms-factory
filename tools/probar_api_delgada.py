"""Prueba en desarrollo la capa delgada `PKG_RGSTRO_SNSTROS_API` con los mismos casos de las pruebas por regla.

Para cada caso de `pruebas_ejecutadas.json` arma los parametros escalares igual que la coleccion de Postman, llama a la
operacion `*_API` con un bloque PL/SQL y compara el codigo y las comprobaciones de salida (campos y listas) con lo que dio el
paquete original. Cada caso termina con ROLLBACK, `p_confirmar` siempre va en `N` y una segunda sesion cuenta antes y despues
las filas del usuario de prueba en las tablas vigiladas por el escenario. Solo corre contra el host de desarrollo.
No usa el adapter: prueba la capa delgada y el formato de las listas, no el contrato v3.

Uso:
    python tools/probar_api_delgada.py [--caso ID] [--salida ARCHIVO.json]
"""
import argparse
import json
import re
import sys
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import generar_postman_api as gen  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

DEV_HOST = "10.1.2.76"
TEST_USER = "UTPLSQL"
PACKAGE = gen.PACKAGE
PLACEHOLDER = re.compile(r"\{\{(\w+)\}\}")
OPERATORS = ("igual", "no_nulo", "nulo", "minimo", "maximo")


def day_variable(name: str) -> str | None:
    """Fecha ISO de las variables hoy, hoyMasN y hoyMenosN de la coleccion; None si el nombre no es de fecha."""
    match = re.fullmatch(r"hoy(?:(Mas|Menos)(\d+))?", name)
    if not match:
        return None
    sign, days = match.groups()
    offset = 0 if not days else (int(days) if sign == "Mas" else -int(days))
    return (date.today() + timedelta(days=offset)).isoformat()


def fill(value: object) -> object:
    """Reemplaza {{usuario}} y las variables de fecha dentro de un valor de la coleccion."""
    if not isinstance(value, str):
        return value

    def replace(match: re.Match) -> str:
        name = match.group(1)
        return TEST_USER if name == "usuario" else (day_variable(name) or match.group(0))

    return PLACEHOLDER.sub(replace, value)


def load_arguments(cursor, procedure: str) -> list[tuple[str, str, str]]:
    """Parametros del procedimiento, en orden, desde el diccionario: (nombre, IN u OUT, tipo)."""
    cursor.execute("SELECT argument_name, in_out, data_type FROM all_arguments WHERE owner = 'ADMSISA' AND package_name = :p "
                   "AND object_name = :o AND argument_name IS NOT NULL ORDER BY position", p=PACKAGE, o=procedure)
    return [(name, in_out, data_type) for name, in_out, data_type in cursor.fetchall()]


def call(cursor, procedure: str, params: dict) -> dict:
    """Ejecuta `PKG_RGSTRO_SNSTROS_API.<procedure>` con binds por nombre y devuelve las salidas en mayuscula."""
    import oracledb
    arguments = load_arguments(cursor, procedure)
    binds, outputs = {}, {}
    for name, in_out, data_type in arguments:
        key = name.lower()
        if in_out == "IN":
            binds[key] = fill(params.get(key))
        else:
            outputs[name] = binds[key] = cursor.var(oracledb.NUMBER if data_type == "NUMBER" else oracledb.STRING, 4000)
    placeholders = ", ".join(f":{name.lower()}" for name, _, _ in arguments)
    cursor.execute(f"BEGIN ADMSISA.{PACKAGE}.{procedure}({placeholders}); END;", binds)
    return {name: normalize(var.getvalue()) for name, var in outputs.items()}


def normalize(value: object) -> object:
    """Los NUMBER enteros vuelven como int para compararlos como texto igual que Postman."""
    if isinstance(value, float) and value.is_integer():
        return int(value)
    return value


def records(text: object) -> list[str]:
    """Registros de una lista de salida (separados por `;`)."""
    return [] if text in (None, "") else str(text).split(";")


def field_of(text: object, record: int, position: int) -> str | None:
    """Campo `position` (desde 1) del registro `record` (desde 1) de una lista de salida."""
    items = records(text)
    return str(items[record - 1]).split("|")[position - 1] if record <= len(items) else None


def evaluate(value: object, check: dict, expected: object) -> bool:
    """Aplica el operador de una comprobacion al valor obtenido."""
    operator = next(op for op in OPERATORS if op in check)
    empty = value in (None, "")
    if operator == "nulo":
        return empty
    if operator == "no_nulo":
        return not empty
    if operator == "igual":
        return str(value) == str(expected)
    return not empty and (float(value) >= float(expected) if operator == "minimo" else float(value) <= float(expected))


def run_check(out: dict, check: dict) -> tuple[bool, str]:
    """Evalua una comprobacion del escenario sobre las salidas de la API; devuelve (cumple, descripcion sin datos personales)."""
    field = check["campo"]
    operator = next(op for op in OPERATORS if op in check)
    expected = resolve_expected(check[operator]) if operator in ("igual", "minimo", "maximo") else None
    nested = re.match(r"^(\w+)\((\d+)\)\.(\w+)$", field)
    if nested:
        name, record, item = nested.groups()
        output, names = gen.LIST_FIELDS[name]
        value = field_of(out.get(output), int(record), names.index(item) + 1)
    elif field in gen.LIST_FIELDS:
        value = len(records(out.get(gen.LIST_FIELDS[field][0])))
    else:
        value = out.get(gen.output_name(field))
    return evaluate(value, check, expected), f"{field} {operator}"


def resolve_expected(value: object) -> object:
    """Valor esperado de una comprobacion: las fechas relativas HOY, HOY+5 u HOY-10 pasan a fecha ISO."""
    if isinstance(value, str) and gen.DATE_TOKEN.match(value):
        return (date.today() + timedelta(days=gen.date_offset(value))).isoformat()
    return value


def run_case(cursor, result: dict, case: dict, base: dict) -> dict:
    """Ejecuta un caso por la API y compara codigo, advertencia esperada y comprobaciones."""
    operation = result["operacion"]
    out = call(cursor, f"{operation}_API", gen.build_parameters(operation, base, case))
    failures = []
    if out.get("P_CODIGO") != result["obtenido"]:
        failures.append(f"codigo {out.get('P_CODIGO')} (se esperaba {result['obtenido']})")
    if result["esperado"] >= 5000 and result["obtenido"] == 0:
        codes = [str(item).split("|")[0] for item in records(out.get("P_ADVERTENCIAS"))]
        if str(result["esperado"]) not in codes:
            failures.append(f"falta la advertencia {result['esperado']}")
    for check in case.get("comprobar", []):
        passed, description = run_check(out, check)
        if not passed:
            failures.append(f"comprobacion {description}")
    return {"caso": result["caso"], "operacion": operation, "codigo_obtenido": out.get("P_CODIGO"), "codigo_esperado": result["obtenido"],
            "resultado": "OK" if not failures else "FALLA", "fallas": failures,
            "listas_truncadas": out.get("P_LISTAS_TRUNCADAS")}


BASE_CONSULTA = {"p_usuario": "{{usuario}}", "p_nmro_slctud": 6341511, "p_cdgo_sucursal": 2501, "p_cdgo_compania": 40,
                 "p_fcha_aviso": "{{hoy}}", "p_fcha_mra": None}
BASE_REGISTRO = {**BASE_CONSULTA, "p_confirmar": "N"}
# Casos propios de la capa: entradas mal formadas que ella misma rechaza con 1001 antes de llamar al paquete original.
LAYER_CASES = [
    ("CAPA-FECHA", "PRC_CONSULTAR_SOLICITUD_API", {**BASE_CONSULTA, "p_fcha_aviso": "02/12/2026"}, "P_FCHA_AVISO"),
    ("CAPA-USUARIO-LARGO", "PRC_CONSULTAR_SOLICITUD_API", {**BASE_CONSULTA, "p_usuario": "U" * 31}, "P_USUARIO"),
    ("CAPA-CONFIRMAR", "PRC_REGISTRAR_SINIESTRO_API", {**BASE_REGISTRO, "p_confirmar": "X", "p_fcha_mra": "{{hoyMenos10}}"}, "P_CONFIRMAR"),
    ("CAPA-CONCEPTO-NUMERO", "PRC_REGISTRAR_SINIESTRO_API",
     {**BASE_REGISTRO, "p_fcha_mra": "{{hoyMenos10}}", "p_conceptos": "01|abc|1|1||"}, "periodos del concepto"),
    ("CAPA-CONCEPTO-CODIGO-LARGO", "PRC_REGISTRAR_SINIESTRO_API",
     {**BASE_REGISTRO, "p_fcha_mra": "{{hoyMenos10}}", "p_conceptos": "ABCDE|1|1|1||"}, "concepto"),
    ("CAPA-CONCEPTO-FECHA", "PRC_REGISTRAR_SINIESTRO_API",
     {**BASE_REGISTRO, "p_fcha_mra": "{{hoyMenos10}}", "p_conceptos": "01|1|1|1|31-12-2026|"}, "fecha desde del concepto"),
]


def run_layer_cases(cursor) -> list[dict]:
    """Casos propios de la capa delgada: deben dar 1001 y nombrar el campo defectuoso en el mensaje."""
    rows = []
    for name, procedure, params, fragment in LAYER_CASES:
        out = call(cursor, procedure, params)
        failures = []
        if out.get("P_CODIGO") != 1001:
            failures.append(f"codigo {out.get('P_CODIGO')} (se esperaba 1001)")
        if fragment.lower() not in str(out.get("P_MENSAJE", "")).lower():
            failures.append(f"el mensaje no nombra '{fragment}'")
        rows.append({"caso": name, "operacion": procedure, "codigo_obtenido": out.get("P_CODIGO"), "codigo_esperado": 1001,
                     "resultado": "OK" if not failures else "FALLA", "fallas": failures, "listas_truncadas": out.get("P_LISTAS_TRUNCADAS")})
        cursor.connection.rollback()
    return rows


def count_watched(cursor, watch: list[dict]) -> dict[str, int]:
    """Filas del usuario de prueba en las tablas vigiladas del escenario."""
    counts = {}
    for item in watch:
        cursor.execute(f"SELECT COUNT(*) FROM {item['tabla']} WHERE {item['columna']} = :u", u=TEST_USER)
        counts[item["tabla"]] = cursor.fetchone()[0]
    return counts


def main() -> int:
    """Corre los casos contra desarrollo y devuelve 0 si todos pasan y la vigilancia no cambia."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--caso", help="Corre solo este caso")
    parser.add_argument("--salida", default=str(gen.RUN_DIR / "pruebas_api_delgada.json"))
    args = parser.parse_args()
    settings = connection_settings()
    if settings["host"] != DEV_HOST:
        raise CompileError(f"Solo se corre contra desarrollo ({DEV_HOST}), no contra {settings['host']}")
    scenario = gen.read_json(gen.RUN_DIR / "escenario_pruebas.json")
    results = [row for row in gen.read_json(gen.RUN_DIR / "pruebas_ejecutadas.json") if not args.caso or row["caso"] == args.caso]
    cases = {case["id"]: case for case in scenario["casos"]}
    rows = []
    with connect(settings) as connection:
        cursor = connection.cursor()
        before = count_watched(cursor, scenario.get("vigilancia_escritura", []))
        for result in results:
            rows.append(run_case(cursor, result, cases[result["caso"]], scenario["entrada"]))
            connection.rollback()
        if not args.caso:
            rows += run_layer_cases(cursor)
    with connect(settings) as connection:
        after = count_watched(connection.cursor(), scenario.get("vigilancia_escritura", []))
    Path(args.salida).write_text(json.dumps({"vigilancia_antes": before, "vigilancia_despues": after, "casos": rows}, indent=1, ensure_ascii=False),
                                 encoding="utf-8")
    for row in rows:
        print(f"{row['resultado']:5} {row['caso']}: codigo {row['codigo_obtenido']}" + (f" | {'; '.join(row['fallas'])}" if row["fallas"] else ""))
    failed = [row for row in rows if row["resultado"] != "OK"]
    print(f"Casos: {len(rows)}. OK: {len(rows) - len(failed)}. FALLA: {len(failed)}. Vigilancia antes {before}, despues {after}")
    return 1 if failed or before != after else 0


if __name__ == "__main__":
    sys.exit(main())
