"""Genera la coleccion de Postman de `PKG_RGSTRO_SNSTROS_API` (capa escalar para el adapter SAI) a partir de las pruebas.

Cada request sale de un caso de `escenario_pruebas.json` que ya corrio en `pruebas_ejecutadas.json`, asi que la coleccion
prueba los mismos datos y los mismos codigos que la fase `ejecutar_pruebas`. La plantilla (autenticacion, cabeceras, v2 y v3)
se toma de la coleccion `PKG_NVDDES_SLCTDES` del adapter, que solo se lee.

Uso:
    python tools/generar_postman_api.py [--salida CARPETA] [--con-cabecera-caso]
`--con-cabecera-caso` agrega el id del caso en la cabecera `X-Caso` y solo sirve para validar con el simulador
(`tools/simulador_adapter.py`); no se entrega.
"""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RUN_DIR = ROOT / "runs" / "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
ADAPTER_DIR = Path(r"c:\Proyectos\Bolivar-SAI-apis\comunes-adapter-sai-ms\postmanCollections")
TEMPLATE = "PKG_NVDDES_SLCTDES.postman_collection.json"
PACKAGE = "PKG_RGSTRO_SNSTROS_API"
COLLECTION_NAME = "PKG_RGSTRO_SNSTROS_API - Registro de siniestros"
DATE_TOKEN = re.compile(r"^HOY(?:([+-])(\d{1,4}))?$")
HELPERS_CUT = "// Salidas nuevas de PRC_EJECUTAR_NOVEDAD"

# (parametro de la API en minuscula, campo de T_ENTRADA, tipo)
OPERATIONS: dict[str, dict] = {
    "PRC_CONSULTAR_SOLICITUD": {
        "folder": "1. PRC_CONSULTAR_SOLICITUD_API (solo lectura)",
        "inputs": [("p_usuario", "P_USUARIO", "usuario"), ("p_nmro_slctud", "P_NMRO_SLCTUD", "numero"),
                   ("p_cdgo_sucursal", "P_CDGO_SUCURSAL", "numero"), ("p_cdgo_compania", "P_CDGO_COMPANIA", "numero"),
                   ("p_fcha_aviso", "P_FCHA_AVISO", "fecha"), ("p_fcha_mra", "P_FCHA_MRA", "fecha")]},
    "PRC_REGISTRAR_SINIESTRO": {
        "folder": "2. PRC_REGISTRAR_SINIESTRO_API (rechazos, sin escritura)",
        "inputs": [("p_usuario", "P_USUARIO", "usuario"), ("p_nmro_slctud", "P_NMRO_SLCTUD", "numero"),
                   ("p_cdgo_sucursal", "P_CDGO_SUCURSAL", "numero"), ("p_cdgo_compania", "P_CDGO_COMPANIA", "numero"),
                   ("p_rol_usuario", "P_ROL_USUARIO", "texto"), ("p_fcha_aviso", "P_FCHA_AVISO", "fecha"),
                   ("p_fcha_mra", "P_FCHA_MRA", "fecha"), ("p_nmro_snstro", "P_NMRO_SNSTRO", "numero"),
                   ("p_ram_cdgo", "P_RAM_CDGO", "texto"), ("p_cdgo_ampro", "P_CDGO_AMPRO", "texto"),
                   ("p_cdgo_causa", "P_CDGO_CAUSA", "texto"), ("p_vlor_slvmnto_rcbro", "P_VLOR_SLVMNTO_RCBRO", "numero"),
                   ("p_direccion_inmueble", "P_DIRECCION_INMUEBLE", "texto"), ("p_dias_dsfse", "P_DIAS_DSFSE", "numero"),
                   ("p_vlor_dsfse", "P_VLOR_DSFSE", "numero"), ("p_conceptos", "P_CONCEPTOS", "conceptos"),
                   ("p_confirmar", "P_CONFIRMAR", "confirmar")]},
    "PRC_ANULAR_SINIESTRO": {
        "folder": "3. PRC_ANULAR_SINIESTRO_API (rechazos, sin escritura)",
        "inputs": [("p_usuario", "P_USUARIO", "usuario"), ("p_nmro_slctud", "P_NMRO_SLCTUD", "numero"),
                   ("p_fcha_mra", "P_FCHA_MRA", "fecha"), ("p_nmro_snstro", "P_NMRO_SNSTRO", "numero"),
                   ("p_ram_cdgo", "P_RAM_CDGO", "texto"), ("p_confirmar", "P_CONFIRMAR", "confirmar")]},
    "PRC_BORRAR_CONCEPTO": {
        "folder": "4. PRC_BORRAR_CONCEPTO_API (rechazos, sin escritura)",
        "inputs": [("p_usuario", "P_USUARIO", "usuario"), ("p_nmro_slctud", "P_NMRO_SLCTUD", "numero"),
                   ("p_fcha_mra", "P_FCHA_MRA", "fecha"), ("p_nmro_snstro", "P_NMRO_SNSTRO", "numero"),
                   ("p_ram_cdgo", "P_RAM_CDGO", "texto"), ("p_cdgo_ampro", "P_CDGO_AMPRO", "texto"),
                   ("p_cncpto_vlor", "P_CNCPTO_VLOR", "texto"), ("p_confirmar", "P_CONFIRMAR", "confirmar")]},
}
CONCEPT_FIELDS = ("CNCPTO_VLOR", "PRDOS", "VLOR_AVSDO", "VLOR_CNSTTDO", "FCHA_DSDE", "FCHA_HSTA")
# Orden de los campos de cada lista de salida (debe coincidir con el comentario de PKG_RGSTRO_SNSTROS_API)
LIST_FIELDS: dict[str, tuple[str, list[str]]] = {
    "AVISOS": ("P_AVISOS", ["NMRO_SNSTRO", "RAM_CDGO", "NMRO_PLZA", "CLSE_PLZA", "FCHA_SNSTRO", "FCHA_AVSO", "FCHA_PGO", "PRDO",
                            "CAUSA", "ESTDO_SNSTRO", "ESTDO_PGO", "VLOR_AVSDO", "VLOR_CNSTTDO"]),
    "RIESGOS": ("P_RIESGOS", ["NMRO_PLZA", "CLSE_PLZA", "RAM_CDGO", "CDGO_AMPRO", "VLOR_ASGRDO_FLTNTE", "FCHA_DSDE_ACTUAL",
                              "FCHA_HSTA_ACTUAL", "ORIGEN"]),
    "CONCEPTOS": ("P_CONCEPTOS_OUT", ["CNCPTO_VLOR", "DSCRPCION", "TPO_VLOR", "CDGO_AMPRO", "PRDOS", "VLOR_AVSDO", "VLOR_CNSTTDO",
                                     "VLOR_AVSDO_MENSUAL", "VLOR_CNSTTDO_MENSUAL", "ASGRDO", "FCHA_DSDE1", "FCHA_HSTA1", "DIAS1",
                                     "VLOR1", "FCHA_DSDE2", "FCHA_HSTA2", "DIAS2", "VLOR2", "ORIGEN"]),
    "ARRENDATARIOS": ("P_ARRENDATARIOS", ["TPO_IDNTFCCION", "NMRO_IDNTFCCION", "NMBRE", "TPO_NIT", "ORIGEN"]),
    "ADVERTENCIAS": ("P_ADVERTENCIAS", ["CODIGO", "MENSAJE", "REGLA"]),
}
# Campos escalares de la consulta cuyo nombre de salida no es P_<campo>
SCALAR_RENAMES = {"FCHA_AVISO": "P_FCHA_AVISO_OUT", "FCHA_MRA": "P_FCHA_MRA_OUT"}

HELPERS_EXTRA = r"""
function fechaRelativa(dias) {
  var d = new Date();
  d.setDate(d.getDate() + dias);
  return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2);
}
function registros(texto) { return isEmpty(texto) ? [] : String(texto).split(';'); }
function campoRegistro(texto, registro, posicion) {
  var r = registros(texto)[registro - 1];
  return r === undefined ? undefined : String(r).split('|')[posicion - 1];
}
function comparar(descripcion, valor, operador, esperado) {
  pm.test(descripcion, function () {
    if (operador === 'igual') { pm.expect(String(valor)).to.eql(String(esperado)); }
    else if (operador === 'minimo') { pm.expect(Number(valor)).to.be.at.least(Number(esperado)); }
    else if (operador === 'maximo') { pm.expect(Number(valor)).to.be.at.most(Number(esperado)); }
    else if (operador === 'no_nulo') { pm.expect(isEmpty(valor)).to.eql(false); }
    else if (operador === 'nulo') { pm.expect(isEmpty(valor)).to.eql(true); }
  });
}
function expectCampo(salida, operador, esperado) {
  comparar(salida + ' ' + operador + (esperado === undefined ? '' : ' ' + esperado), readOut().out[salida], operador, esperado);
}
function expectConteo(salida, operador, esperado) {
  comparar('registros de ' + salida + ' ' + operador + ' ' + esperado, registros(readOut().out[salida]).length, operador, esperado);
}
function expectCampoLista(salida, registro, posicion, nombre, operador, esperado) {
  comparar(salida + '(' + registro + ').' + nombre + ' ' + operador + (esperado === undefined ? '' : ' ' + esperado),
    campoRegistro(readOut().out[salida], registro, posicion), operador, esperado);
}
function expectAdvertencia(codigo) {
  var codigos = registros(readOut().out.P_ADVERTENCIAS).map(function (r) { return String(r).split('|')[0]; });
  pm.test('advertencia ' + codigo + ' informada', function () { pm.expect(codigos).to.include(String(codigo)); });
}
function expectRegla(regla) {
  pm.test('P_REGLA = ' + regla, function () { pm.expect(readOut().out.P_REGLA).to.eql(regla); });
}
"""


def read_json(path: Path) -> object:
    """Lee un archivo JSON en UTF-8."""
    return json.loads(path.read_text(encoding="utf-8"))


def date_variable(token: str) -> str:
    """Nombre de la variable de Postman para HOY, HOY+5 u HOY-10 (hoy, hoyMas5, hoyMenos10)."""
    match = DATE_TOKEN.match(token)
    if not match:
        raise ValueError(f"fecha relativa invalida: {token}")
    sign, days = match.groups()
    if not days or int(days) == 0:
        return "hoy"
    return f"hoy{'Mas' if sign == '+' else 'Menos'}{int(days)}"


def date_offset(token: str) -> int:
    """Desplazamiento en dias de HOY, HOY+5 u HOY-10."""
    match = DATE_TOKEN.match(token)
    sign, days = match.groups() if match else (None, None)
    return 0 if not days else (int(days) if sign == "+" else -int(days))


def render_date(value: str | None) -> str | None:
    """Fecha de entrada como texto de la API: literal AAAA-MM-DD o variable de Postman."""
    if value is None:
        return None
    return f"{{{{{date_variable(value)}}}}}" if DATE_TOKEN.match(value) else value


def render_concepts(concepts: list[dict]) -> str | None:
    """Conceptos como texto `concepto|periodos|avisado|constituido|desde|hasta;...` (None si no hay)."""
    if not concepts:
        return None
    records = []
    for concept in concepts:
        fields = [concept.get(name) for name in CONCEPT_FIELDS]
        fields[4], fields[5] = render_date(fields[4]), render_date(fields[5])
        records.append("|".join("" if field is None else str(field) for field in fields))
    return ";".join(records)


def render_value(kind: str, value: object) -> object:
    """Valor JSON del parametro segun su tipo: numero, texto, fecha, conceptos, usuario o confirmacion."""
    if kind == "confirmar":
        return "N"
    if kind == "usuario":
        return None if value is None else "{{usuario}}"
    if kind == "fecha":
        return render_date(value)
    if kind == "conceptos":
        return render_concepts(value or [])
    return value


def build_parameters(operation: str, base: dict, case: dict) -> dict:
    """Parametros de la API de un caso: entrada base mas los cambios del caso, mas los conceptos."""
    merged = {**base, **case.get("entrada", {}), "P_CONFIRMAR": "N"}
    if case.get("conceptos"):
        merged["P_CONCEPTOS"] = case["conceptos"]
    return {name: render_value(kind, merged.get(field)) for name, field, kind in OPERATIONS[operation]["inputs"]}


def output_name(field: str) -> str:
    """Nombre de la salida escalar de la consulta para un campo de T_CONSULTA_SOLICITUD."""
    return SCALAR_RENAMES.get(field, f"P_{field}")


def js_value(value: object) -> str:
    """Valor esperado como expresion JavaScript: fechas relativas con `fechaRelativa(n)`."""
    if isinstance(value, str) and DATE_TOKEN.match(value):
        return f"fechaRelativa({date_offset(value)})"
    return json.dumps(value)


def check_lines(check: dict) -> list[str]:
    """Pruebas de Postman para una comprobacion de `escenario_pruebas.json`."""
    field = check["campo"]
    operator = next(op for op in ("igual", "no_nulo", "nulo", "minimo", "maximo") if op in check)
    expected = js_value(check[operator]) if operator in ("igual", "minimo", "maximo") else "undefined"
    nested = re.match(r"^(\w+)\((\d+)\)\.(\w+)$", field)
    if nested:
        list_name, record, name = nested.groups()
        output, names = LIST_FIELDS[list_name]
        return [f"expectCampoLista({json.dumps(output)}, {record}, {names.index(name) + 1}, {json.dumps(name)}, "
                f"{json.dumps(operator)}, {expected});"]
    if field in LIST_FIELDS:
        return [f"expectConteo({json.dumps(LIST_FIELDS[field][0])}, {json.dumps(operator)}, {expected});"]
    return [f"expectCampo({json.dumps(output_name(field))}, {json.dumps(operator)}, {expected});"]


def test_lines(result: dict, checks: list[dict]) -> list[str]:
    """Script de la pestana Tests: codigo y estado, regla, advertencia esperada y comprobaciones de salida."""
    code = result["obtenido"]
    lines = ["eval(pm.collectionVariables.get('helpers'));", f"expectCase({code}, {json.dumps('OK' if code == 0 else 'ERROR')});"]
    if result.get("regla_obtenida"):
        lines.append(f"expectRegla({json.dumps(result['regla_obtenida'])});")
    if result["esperado"] >= 5000 and code == 0:
        lines.append(f"expectAdvertencia({result['esperado']});")
    for check in checks:
        lines += check_lines(check)
    return lines


def skip_script(name: str) -> dict:
    """Pre-request que omite la request fuera de DEV: sus datos son de desarrollo."""
    exec_lines = ["if (pm.environment.get('channelOperation') !== 'DEVELOP') {",
                  f"  console.warn('Se omite {name}: usa datos de DEV.');",
                  "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }", "}"]
    return {"listen": "prerequest", "script": {"type": "text/javascript", "exec": exec_lines}}


def request_name(result: dict) -> str:
    """Nombre legible de la request: id del caso, regla, codigo esperado y mensaje obtenido."""
    rule = result.get("regla") or "-"
    message = (result.get("mensaje") or "").strip()[:60]
    return f"{result['caso']} | {rule} | {result['obtenido']} | {message}".rstrip(" |")


def build_request(operation: str, result: dict, case: dict, base: dict, with_case_header: bool) -> dict:
    """Request v3 de un caso ejecutado."""
    body = {"owner": "{{owner}}", "package": "{{packageName}}", "procedure": f"{operation}_API",
            "parameters": build_parameters(operation, base, case), "useCache": False}
    name = request_name(result)
    headers = [{"key": "Content-Type", "value": "application/json"}]
    if with_case_header:
        headers.append({"key": "X-Caso", "value": result["caso"]})
    description = (case.get("datos") or case.get("nota") or "").strip()
    return {"name": name, "event": [skip_script(name), {"listen": "test", "script": {"type": "text/javascript",
            "exec": test_lines(result, case.get("comprobar", []))}}],
            "request": {"method": "POST", "header": headers, "body": {"mode": "raw", "raw": json.dumps(body, indent=2, ensure_ascii=False),
                        "options": {"raw": {"language": "json"}}}, "url": "{{baseUrl}}{{adapterPathV3}}", "description": description}}


def date_prerequest(offsets: set[int]) -> list[str]:
    """Lineas que fijan las variables hoy, hoyMasN y hoyMenosN antes de cada request."""
    lines = ["// Fechas relativas de los casos (HOY, HOY+5, HOY-10): se calculan con la fecha local.",
             "function fechaTexto(dias) { var d = new Date(); d.setDate(d.getDate() + dias);",
             "  return d.getFullYear() + '-' + ('0' + (d.getMonth() + 1)).slice(-2) + '-' + ('0' + d.getDate()).slice(-2); }"]
    for offset in sorted(offsets | {0}):
        name = "hoy" if offset == 0 else f"hoy{'Mas' if offset > 0 else 'Menos'}{abs(offset)}"
        lines.append(f"pm.variables.set('{name}', fechaTexto({offset}));")
    return lines + [""]


def collect_offsets(cases: list[dict]) -> set[int]:
    """Desplazamientos de fechas relativas usados por los casos (entrada, conceptos y comprobaciones)."""
    return set(map(date_offset, re.findall(r"HOY(?:[+-]\d{1,4})?", json.dumps(cases))))


def smoke_requests(base: dict, consult_case: dict, with_case_header: bool = False) -> list[dict]:
    """Prueba de humo y plantillas v2 y v3 de la carpeta de guia, con la consulta de solo lectura del caso base."""
    params = build_parameters("PRC_CONSULTAR_SOLICITUD", base, consult_case)
    v3 = {"owner": "{{owner}}", "package": "{{packageName}}", "procedure": "PRC_CONSULTAR_SOLICITUD_API", "parameters": params,
          "useCache": False}
    v2_params = {key: (None if value is None else str(value)) for key, value in params.items()}
    v2 = {"pOwner": "{{owner}}", "pPackage": "{{packageName}}", "pProcedure": "PRC_CONSULTAR_SOLICITUD_API",
          "pParameters": json.dumps({"Parameters": v2_params}, ensure_ascii=False)}
    smoke_test = ["eval(pm.collectionVariables.get('helpers'));", "var r = readOut();",
                  "pm.test('HTTP 200 del adapter', function () { pm.response.to.have.status(200); });",
                  "if (!isV3()) { pm.test('resultado del ejecutor = 0', function () { pm.expect(r.body.resultado).to.eql(0); }); }",
                  "pm.test('la respuesta trae P_CODIGO', function () { pm.expect(r.out).to.have.property('P_CODIGO'); });",
                  "console.log('adapter=' + (pm.environment.get('adapterVersion') || 'v3') + ' P_CODIGO=' + r.out.P_CODIGO + ' P_MENSAJE=' + r.out.P_MENSAJE);"]
    json_header = [{"key": "Content-Type", "value": "application/json"}]
    if with_case_header:
        json_header.append({"key": "X-Caso", "value": "TC-OP-PRC_CONSULTAR_SOLICITUD"})

    def item(name: str, body: dict, url: str, description: str, tests: list[str] | None) -> dict:
        built = {"name": name, "request": {"method": "POST", "header": json_header, "url": url, "description": description,
                 "body": {"mode": "raw", "raw": json.dumps(body, indent=2, ensure_ascii=False), "options": {"raw": {"language": "json"}}}}}
        if tests:
            built["event"] = [{"listen": "test", "script": {"type": "text/javascript", "exec": tests}}]
        return built

    return [item("Prueba de humo (token + conectividad)", v3, "{{baseUrl}}{{adapterPathV3}}",
                 "Consulta de solo lectura con la solicitud de prueba de DEV. Pasa si HTTP 200 y la respuesta trae P_CODIGO, "
                 "sea 0 u otro codigo de negocio. ADAP0001: falta el permiso EXECUTE del usuario del adapter sobre el paquete (v3).",
                 smoke_test),
            item("Plantilla consulta v2 (pParameters como string)", v2, "{{baseUrl}}{{adapterPath}}",
                 "Formato v2: pParameters es un STRING con JSON escapado. Siempre se envia en v2.", None),
            item("Plantilla consulta v3 (parameters como objeto)", v3, "{{baseUrl}}{{adapterPathV3}}",
                 "Contrato v3: parameters es un objeto JSON. Siempre se envia en v3.", None)]


def build_collection(with_case_header: bool) -> tuple[dict, list[dict]]:
    """Arma la coleccion completa y devuelve tambien el resumen de casos por carpeta."""
    scenario = read_json(RUN_DIR / "escenario_pruebas.json")
    results = {row["caso"]: row for row in read_json(RUN_DIR / "pruebas_ejecutadas.json")}
    cases = {case["id"]: case for case in scenario["casos"]}
    template = read_json(ADAPTER_DIR / TEMPLATE)
    folders = {op: [] for op in OPERATIONS}
    for case_id, result in results.items():
        folders[result["operacion"]].append(build_request(result["operacion"], result, cases[case_id], scenario["entrada"], with_case_header))
    summary = [{"operacion": op, "carpeta": spec["folder"], "casos": len(folders[op])} for op, spec in OPERATIONS.items()]
    smoke = smoke_requests(scenario["entrada"], cases["TC-OP-PRC_CONSULTAR_SOLICITUD"], with_case_header)
    items = [{"name": "0. Guía", "description": build_guide(summary), "item": smoke}]
    items += [{"name": spec["folder"], "description": folder_description(op), "item": folders[op]} for op, spec in OPERATIONS.items()]
    prerequest = template["event"][0]
    script = date_prerequest(collect_offsets(list(cases.values()))) + prerequest["script"]["exec"]
    helpers = template["variable"][0]["value"].split(HELPERS_CUT)[0] + HELPERS_EXTRA
    variables = [{"key": "helpers", "value": helpers}] + [v for v in template["variable"] if v["key"] != "helpers"]
    collection = {"info": {"name": COLLECTION_NAME, "description": collection_description(summary), "schema": template["info"]["schema"]},
                  "auth": template["auth"], "event": [{"listen": "prerequest", "script": {"type": "text/javascript", "exec": script}}],
                  "variable": variables, "item": items}
    return collection, summary


def folder_description(operation: str) -> str:
    """Descripcion de una carpeta de procedimiento."""
    write = OPERATIONS[operation]["folder"]
    if operation == "PRC_CONSULTAR_SOLICITUD":
        return f"{write}. Solo lectura: no escribe ni confirma. Los casos salen de `escenario_pruebas.json` y usan datos de DEV."
    return (f"{write}. Todos los casos esperan un **rechazo** de validacion y se envian con `p_confirmar = \"N\"`. "
            "Cada alta lleva un concepto inexistente (`ZZ`) como segunda barrera para que ninguna regla defectuosa llegue a escribir. "
            "No agregue casos de exito sin leer la seccion 9 de la guia.")


def collection_description(summary: list[dict]) -> str:
    """Descripcion de la coleccion con la tabla de carpetas."""
    rows = "\n".join(f"| {item['carpeta']} | {item['casos']} | {'No' if item['operacion'] == 'PRC_CONSULTAR_SOLICITUD' else 'No (solo rechazos)'} |"
                     for item in summary)
    return ("# PKG_RGSTRO_SNSTROS_API - Registro de siniestros\n\nPruebas del paquete `ADMSISA.PKG_RGSTRO_SNSTROS_API`, capa escalar "
            "de `PKG_RGSTRO_SNSTROS`, a traves del adapter SAI (`comunes-adapter-sai-ms`).\n\n**Si es la primera vez que usa el adapter, "
            "abra la carpeta `0. Guía`.**\n\n| Carpeta | Casos | Escribe en BD |\n|---|---:|---|\n| 0. Guía | 3 | No |\n" + rows +
            "\n\nLos datos son de DEV: fuera de DEV las requests se omiten solas.")


def codes_table() -> str:
    """Tabla de codigos de resultado del diseno (codigo, constante, categoria, HTTP y significado)."""
    design = read_json(RUN_DIR / "design.json")
    rows = ["| Código | Constante | Categoría | HTTP | Significado |", "|---:|---|---|---:|---|"]
    rows += [f"| {c['codigo']} | `{c['constante']}` | {c['categoria']} | {c['http']} | {c['descripcion']} |"
             for c in sorted(design["codigos"], key=lambda item: item["codigo"])]
    return "\n".join(rows)


def folders_table(summary: list[dict]) -> str:
    """Tabla de carpetas de la coleccion con su cantidad de casos."""
    rows = ["| Carpeta | Casos | Escribe en BD |", "|---|---:|---|", "| 0. Guía | 3 | No |"]
    for item in summary:
        writes = "No" if item["operacion"] == "PRC_CONSULTAR_SOLICITUD" else "No: solo casos de rechazo, con `p_confirmar = \"N\"`"
        rows.append(f"| {item['carpeta']} | {item['casos']} | {writes} |")
    return "\n".join(rows)


def build_guide(summary: list[dict]) -> str:
    """Guia de la carpeta 0: se lee de `guia_postman_api.md`, junto a este generador, y se completan sus tablas."""
    text = Path(__file__).with_name("guia_postman_api.md").read_text(encoding="utf-8")
    return text.replace("{{TABLA_CODIGOS}}", codes_table()).replace("{{TABLA_CARPETAS}}", folders_table(summary))


def environment(name: str, operation: str) -> dict:
    """Environment de Postman para DEV o STAGE."""
    dev = name == "DEV"
    values = [("baseUrl", "https://4tldca0v35.execute-api.us-east-1.amazonaws.com/dev" if dev else
               "https://oyfs497h3h-vpce-0744be6dd75daec35.execute-api.us-east-1.amazonaws.com/stage", "default"),
              ("adapterPath", "/ejecutor_sai/api/v2/database/adapter", "default"),
              ("adapterPathV3", "/ejecutor_sai/api/v3/database/adapter", "default"), ("adapterVersion", "v3", "default"),
              ("tokenUrl", "", "default"), ("scope", "ServerTechnicalCognito/TechnicalApiScope", "default"),
              ("channel", "SAI", "default"), ("channelOperation", operation, "default"),
              ("clientId", "734qis31ulsqt3cbvlep49c120" if dev else "", "default"), ("clientSecret", "", "secret"),
              ("owner", "ADMSISA", "default"), ("packageName", PACKAGE, "default"), ("usuario", "POSTMAN_QA", "default")]
    return {"id": f"rgstro-snstros-api-env-{name.lower()}", "name": f"{PACKAGE} - {name}", "_postman_variable_scope": "environment",
            "values": [{"key": key, "value": value, "type": kind, "enabled": True} for key, value, kind in values]}


SUCCESS_GUARD = ["if (pm.environment.get('channelOperation') !== 'DEVELOP' || pm.environment.get('habilitarEscritura') !== 'SI') {",
                 "  console.warn('Se omite {name}: escribe en la base. Solo en DEV y con habilitarEscritura = SI en el environment.');",
                 "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }", "}"]
SUCCESS_SETUP = ["// Fija una sola vez, para toda la corrida, las fechas del caso: el aviso es hoy y la mora, diez dias antes.",
                 "// Lee hoy y hoyMenos10 que calcula el script de la coleccion: sus funciones no se ven desde el script de la request.",
                 "if (!pm.collectionVariables.get('avisoExito')) { pm.collectionVariables.set('avisoExito', pm.variables.get('hoy')); }",
                 "if (!pm.collectionVariables.get('moraExito')) { pm.collectionVariables.set('moraExito', pm.variables.get('hoyMenos10')); }"]


def success_request(name: str, procedure: str, params: dict, tests: list[str], writes: bool, description: str) -> dict:
    """Request del caso de exito controlado: las que escriben llevan la guarda habilitarEscritura."""
    guard = [line.replace("{name}", name) for line in SUCCESS_GUARD] if writes else []
    body = {"owner": "{{owner}}", "package": "{{packageName}}", "procedure": procedure, "parameters": params, "useCache": False}
    return {"name": name, "event": [{"listen": "prerequest", "script": {"type": "text/javascript", "exec": SUCCESS_SETUP + guard}},
                                    {"listen": "test", "script": {"type": "text/javascript", "exec": ["eval(pm.collectionVariables.get('helpers'));"] + tests}}],
            "request": {"method": "POST", "header": [{"key": "Content-Type", "value": "application/json"}], "url": "{{baseUrl}}{{adapterPathV3}}",
                        "body": {"mode": "raw", "raw": numeric_variables(json.dumps(body, indent=2, ensure_ascii=False)),
                                 "options": {"raw": {"language": "json"}}}, "description": description}}


def numeric_variables(raw: str) -> str:
    """Las variables de solicitud, sucursal y siniestro van sin comillas: son NUMBER para el adapter."""
    for name in ("solicitudExito", "sucursalExito", "siniestroExito"):
        raw = raw.replace(f'"{{{{{name}}}}}"', f"{{{{{name}}}}}")
    return raw


def build_success_collection() -> dict:
    """Coleccion aparte del caso de exito controlado: alta, verificacion, borrado de un concepto y anulacion, todo con p_confirmar S."""
    template = read_json(ADAPTER_DIR / TEMPLATE)
    common = {"p_usuario": "{{usuarioExito}}", "p_nmro_slctud": "{{solicitudExito}}"}
    alta = {**common, "p_cdgo_sucursal": "{{sucursalExito}}", "p_cdgo_compania": 40, "p_rol_usuario": None, "p_fcha_aviso": "{{avisoExito}}",
            "p_fcha_mra": "{{moraExito}}", "p_nmro_snstro": None, "p_ram_cdgo": None, "p_cdgo_ampro": None, "p_cdgo_causa": None,
            "p_vlor_slvmnto_rcbro": None, "p_direccion_inmueble": "DIRECCION DE PRUEBA QA EXITO CONTROLADO", "p_dias_dsfse": None,
            "p_vlor_dsfse": None, "p_conceptos": None, "p_confirmar": "S"}
    consulta = {**common, "p_cdgo_sucursal": "{{sucursalExito}}", "p_cdgo_compania": 40, "p_fcha_aviso": "{{avisoExito}}", "p_fcha_mra": "{{moraExito}}"}
    base = {**common, "p_fcha_mra": "{{moraExito}}", "p_nmro_snstro": "{{siniestroExito}}", "p_ram_cdgo": "12"}
    items = [
        success_request("E1 | Alta del siniestro (ESCRIBE, confirma)", "PRC_REGISTRAR_SINIESTRO_API", alta,
                        ["expectCase(0, 'OK');", "var salida = readOut().out;",
                         "pm.test('devuelve el numero de siniestro', function () { pm.expect(isEmpty(salida.P_NMRO_SNSTRO_OUT)).to.eql(false); });",
                         "pm.collectionVariables.set('siniestroExito', String(salida.P_NMRO_SNSTRO_OUT));",
                         "console.log('Siniestro creado: ' + salida.P_NMRO_SNSTRO_OUT + ' mora ' + salida.P_FCHA_MRA_OUT + ' advertencias ' + salida.P_ADVERTENCIAS);"],
                        True, "Alta con carga automatica de conceptos y p_confirmar S: el paquete hace COMMIT. Guarda el siniestro en siniestroExito."),
        success_request("E2 | Consulta posterior (solo lectura): la mora ya existe", "PRC_CONSULTAR_SOLICITUD_API", consulta,
                        ["expectCase(1102, 'ERROR');", "expectRegla('RN-012');"], False,
                        "Despues del alta, consultar la misma mora debe responder 1102 (el siniestro ya fue ingresado)."),
        success_request("E3 | Borrar el concepto {{conceptoBorrarExito}} (ESCRIBE, confirma)", "PRC_BORRAR_CONCEPTO_API",
                        {**base, "p_cdgo_ampro": "01", "p_cncpto_vlor": "{{conceptoBorrarExito}}", "p_confirmar": "S"}, ["expectCase(0, 'OK');"], True,
                        "El siniestro queda con el otro concepto (RE01 en solicitudes retiradas); la liquidacion limpia lo del concepto borrado."),
        success_request("E4 | Anular el siniestro (ESCRIBE, confirma)", "PRC_ANULAR_SINIESTRO_API", {**base, "p_confirmar": "S"},
                        ["expectCase(0, 'OK');"], True, "Cierra el caso: aviso en estado 06 y pago 02, deuda anulada, cobranza y liquidaciones anuladas."),
    ]
    variables = [{"key": "helpers", "value": template["variable"][0]["value"].split(HELPERS_CUT)[0] + HELPERS_EXTRA},
                 {"key": "accessToken", "value": ""}, {"key": "tokenExp", "value": "0"}, {"key": "tokenScope", "value": ""},
                 {"key": "usuarioExito", "value": "QA_EXITO_CTRL"}, {"key": "solicitudExito", "value": "11648823"},
                 {"key": "sucursalExito", "value": "6811"}, {"key": "conceptoBorrarExito", "value": "RE02"},
                 {"key": "avisoExito", "value": ""}, {"key": "moraExito", "value": ""}, {"key": "siniestroExito", "value": ""}]
    script = date_prerequest({0, -10}) + template["event"][0]["script"]["exec"]
    description = ("# Caso de exito controlado (ESCRIBE en DEV)\n\nAlta, consulta, borrado de un concepto y anulacion de un siniestro de prueba sobre la "
                   "solicitud 11648823 (sucursal 6811, retirada, conceptos RE01 y RE02; ensayo con ROLLBACK en 0 el 2026-12-02). **Todas las requests con ESCRIBE hacen COMMIT.** Se omiten salvo en DEV y con la variable de environment "
                   "`habilitarEscritura = SI`. Antes de correrla: plan en `EXITO_CONTROLADO/PLAN_CASO_EXITO_CONTROLADO.md`, ensayo con ROLLBACK aprobado y "
                   "linea base tomada.")
    return {"info": {"name": f"{PACKAGE} - Exito controlado (ESCRIBE)", "description": description, "schema": template["info"]["schema"]},
            "auth": template["auth"], "event": [{"listen": "prerequest", "script": {"type": "text/javascript", "exec": script}}],
            "variable": variables, "item": items}


LOTE_COMMIT = [(11712225, 6811, "2 arrendatarios, 1 concepto; advierte 5003"), (11520574, 814, "3 arrendatarios, 2 conceptos; advierte 5003"),
               (4616379, 6612, "6 arrendatarios, 1 concepto"), (923872, 2501, "3 arrendatarios, 1 concepto"),
               (6589366, 513, "2 arrendatarios, 1 concepto")]
LOTE_AVISO, LOTE_MORA = "2026-12-03", "2026-11-23"


def lote_request(position: int, solicitud: int, sucursal: int, perfil: str, extra: dict | None = None) -> dict:
    """Alta con COMMIT de una solicitud del lote: valores fijos, guarda de escritura y salto si la solicitud ya tiene siniestro guardado.

    `extra` reemplaza parametros del alta (por ejemplo p_conceptos digitados)."""
    name = f"L{position} | Alta {solicitud} suc. {sucursal} (ESCRIBE, confirma)"
    variable = f"siniestroLote{solicitud}"
    params = {"p_usuario": "{{usuarioExito}}", "p_nmro_slctud": solicitud, "p_cdgo_sucursal": sucursal, "p_cdgo_compania": 40, "p_rol_usuario": None,
              "p_fcha_aviso": "{{avisoLote}}", "p_fcha_mra": "{{moraLote}}", "p_nmro_snstro": None, "p_ram_cdgo": None, "p_cdgo_ampro": None,
              "p_cdgo_causa": None, "p_vlor_slvmnto_rcbro": None, "p_direccion_inmueble": "DIRECCION DE PRUEBA QA EXITO CONTROLADO",
              "p_dias_dsfse": None, "p_vlor_dsfse": None, "p_conceptos": None, "p_confirmar": "S", **(extra or {})}
    skip = [f"if (pm.collectionVariables.get('{variable}')) {{",
            f"  console.warn('Se omite {name}: ya tiene el siniestro ' + pm.collectionVariables.get('{variable}') + '. Vacie {variable} solo si el alta no se confirmo.');",
            "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }", "}"]
    tests = ["expectCase(0, 'OK');", "var salida = readOut().out;",
             "pm.test('devuelve el numero de siniestro', function () { pm.expect(isEmpty(salida.P_NMRO_SNSTRO_OUT)).to.eql(false); });",
             f"pm.collectionVariables.set('{variable}', String(salida.P_NMRO_SNSTRO_OUT));",
             f"console.log('LOTE {solicitud}: siniestro ' + salida.P_NMRO_SNSTRO_OUT + ', advertencias ' + salida.P_ADVERTENCIAS + ', hora ' + (readOut().fecha_inicio || ''));"]
    guard = [line.replace("{name}", name) for line in SUCCESS_GUARD]
    body = {"owner": "{{owner}}", "package": "{{packageName}}", "procedure": "PRC_REGISTRAR_SINIESTRO_API", "parameters": params, "useCache": False}
    return {"name": name, "event": [{"listen": "prerequest", "script": {"type": "text/javascript", "exec": guard + skip}},
                                    {"listen": "test", "script": {"type": "text/javascript", "exec": ["eval(pm.collectionVariables.get('helpers'));"] + tests}}],
            "request": {"method": "POST", "header": [{"key": "Content-Type", "value": "application/json"}], "url": "{{baseUrl}}{{adapterPathV3}}",
                        "body": {"mode": "raw", "raw": json.dumps(body, indent=2, ensure_ascii=False), "options": {"raw": {"language": "json"}}},
                        "description": f"Alta con carga automatica de conceptos y p_confirmar S (COMMIT). {perfil}. Resultado esperado: codigo 0, 'Siniestro registrado'."}}


def build_lote_commit_collection(lote: dict | None = None) -> dict:
    """Coleccion de altas con COMMIT: una request por solicitud, fechas fijas de la linea base.

    Sin `lote` genera el lote de 5 altas del 2026-12-03. Con `lote` (JSON de --lote-commit-json) usa sus claves nombre, descripcion, aviso,
    mora y altas (lista de {solicitud, sucursal, perfil, parametros})."""
    base = build_success_collection()
    if lote is None:
        altas = [{"solicitud": s, "sucursal": suc, "perfil": perfil} for s, suc, perfil in LOTE_COMMIT]
        aviso, mora, title = LOTE_AVISO, LOTE_MORA, "Lote 5 altas con COMMIT (ESCRIBE)"
        description = ("# Lote de 5 altas con COMMIT (ESCRIBE en DEV)\n\nSolicitudes retiradas, sin estudio, ramo 12, compania 40, poliza colectiva, con novedad de retiro 02 del "
                       f"amparo 01 y sin deuda para la mora {LOTE_MORA}. Linea base tomada el 2026-12-03 10:13:55. Plan: `EXITO_CONTROLADO/LOTE_COMMIT/PLAN_5_ALTAS_COMMIT.md`.")
    else:
        altas, aviso, mora, title, description = lote["altas"], lote["aviso"], lote["mora"], lote["nombre"], lote["descripcion"]
    description += (f"\n\nFechas fijas (`avisoLote` {aviso}, `moraLote` {mora}): no se recalculan. **Cada request hace COMMIT**, incluso en las tablas remotas. "
                    "Se omiten salvo en DEV y con `habilitarEscritura = SI` en el environment, y una solicitud con siniestro guardado no se repite. Corre una por una y en orden.")
    variables = [v for v in base["variable"] if v["key"] in ("helpers", "accessToken", "tokenExp", "tokenScope", "usuarioExito")]
    variables += [{"key": "avisoLote", "value": aviso}, {"key": "moraLote", "value": mora}]
    variables += [{"key": f"siniestroLote{alta['solicitud']}", "value": ""} for alta in altas]
    items = [lote_request(index, alta["solicitud"], alta["sucursal"], alta.get("perfil", ""), alta.get("parametros"))
             for index, alta in enumerate(altas, 1)]
    return {"info": {"name": f"{PACKAGE} - {title}", "description": description, "schema": base["info"]["schema"]},
            "auth": base["auth"], "event": base["event"], "variable": variables, "item": items}


OPERATION_MESSAGES = {"PRC_BORRAR_CONCEPTO_API": "Concepto borrado", "PRC_ANULAR_SINIESTRO_API": "El siniestro ha sido anulado"}


def operation_request(position: int, step: dict) -> dict:
    """Request con COMMIT de borrar concepto o anular sobre un siniestro existente, con guarda de escritura y salto anti-repeticion.

    Args:
        position: numero de la request (O1, O2...).
        step: dict con operacion, solicitud, siniestro, mora, perfil y parametros extra.
    Returns:
        Item de Postman.
    """
    operation = step["operacion"]
    if operation not in OPERATION_MESSAGES:
        raise SystemExit(f"Operacion no admitida en el lote de operaciones: {operation}")
    name = f"O{position} | {operation.replace('PRC_', '').replace('_API', '')} {step['siniestro']} (ESCRIBE, confirma)"
    variable = f"hecho{operation.split('_')[1].title()}{step['siniestro']}"
    params = {"p_usuario": "{{usuarioExito}}", "p_nmro_slctud": step["solicitud"], "p_fcha_mra": step["mora"],
              "p_nmro_snstro": step["siniestro"], "p_ram_cdgo": "12", **step.get("parametros", {}), "p_confirmar": "S"}
    skip = [f"if (pm.collectionVariables.get('{variable}')) {{",
            f"  console.warn('Se omite {name}: ya se confirmo. Vacie {variable} solo si la operacion no se confirmo.');",
            "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }", "}"]
    tests = ["expectCase(0, 'OK');", "var salida = readOut().out;",
             f"pm.collectionVariables.set('{variable}', 'S');",
             f"console.log('{name}: ' + salida.P_MENSAJE + ', hora ' + (readOut().fecha_inicio || ''));"]
    guard = [line.replace("{name}", name) for line in SUCCESS_GUARD]
    body = {"owner": "{{owner}}", "package": "{{packageName}}", "procedure": operation, "parameters": params, "useCache": False}
    return {"name": name, "event": [{"listen": "prerequest", "script": {"type": "text/javascript", "exec": guard + skip}},
                                    {"listen": "test", "script": {"type": "text/javascript", "exec": ["eval(pm.collectionVariables.get('helpers'));"] + tests}}],
            "request": {"method": "POST", "header": [{"key": "Content-Type", "value": "application/json"}], "url": "{{baseUrl}}{{adapterPathV3}}",
                        "body": {"mode": "raw", "raw": json.dumps(body, indent=2, ensure_ascii=False), "options": {"raw": {"language": "json"}}},
                        "description": f"{step.get('perfil', '')} p_confirmar S (COMMIT). Resultado esperado: codigo 0, '{OPERATION_MESSAGES[operation]}'."}}


def build_operations_commit_collection(lote: dict) -> dict:
    """Coleccion con COMMIT de borrados de concepto y anulaciones sobre siniestros existentes (JSON de --operaciones-commit-json).

    El JSON trae archivo, nombre, descripcion y operaciones (lista de {operacion, solicitud, siniestro, mora, perfil, parametros})."""
    base = build_success_collection()
    description = lote["descripcion"] + ("\n\n**Cada request hace COMMIT.** Se omiten salvo en DEV y con `habilitarEscritura = SI` en el environment, "
                                         "y una operacion ya confirmada no se repite. Corre una por una y en orden.")
    variables = [v for v in base["variable"] if v["key"] in ("helpers", "accessToken", "tokenExp", "tokenScope", "usuarioExito")]
    variables += [{"key": f"hecho{s['operacion'].split('_')[1].title()}{s['siniestro']}", "value": ""} for s in lote["operaciones"]]
    items = [operation_request(index, step) for index, step in enumerate(lote["operaciones"], 1)]
    return {"info": {"name": f"{PACKAGE} - {lote['nombre']}", "description": description, "schema": base["info"]["schema"]},
            "auth": base["auth"], "event": base["event"], "variable": variables, "item": items}


def main() -> None:
    """Escribe la coleccion y los dos environments en la carpeta de salida."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--salida", default=str(RUN_DIR / "postman"), help="Carpeta de salida")
    parser.add_argument("--con-cabecera-caso", action="store_true", help="Agrega X-Caso (solo para el simulador)")
    parser.add_argument("--exito-controlado", action="store_true", help="Genera solo la coleccion aparte del caso de exito controlado (escribe)")
    parser.add_argument("--lote-commit", action="store_true", help="Genera la coleccion del lote de 5 altas con COMMIT (escribe)")
    parser.add_argument("--lote-commit-json", type=Path, help="Genera la coleccion de altas con COMMIT descrita en este JSON (escribe)")
    parser.add_argument("--operaciones-commit-json", type=Path,
                        help="Genera la coleccion de borrados de concepto y anulaciones con COMMIT descrita en este JSON (escribe)")
    args = parser.parse_args()
    out = Path(args.salida)
    out.mkdir(parents=True, exist_ok=True)
    if args.operaciones_commit_json:
        lote = json.loads(args.operaciones_commit_json.read_text(encoding="utf-8"))
        target = out / f"{PACKAGE}.{lote['archivo']}.postman_collection.json"
        target.write_text(json.dumps(build_operations_commit_collection(lote), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"-> {target}")
        return
    if args.lote_commit or args.lote_commit_json:
        lote = json.loads(args.lote_commit_json.read_text(encoding="utf-8")) if args.lote_commit_json else None
        suffix = lote["archivo"] if lote else "lote_commit"
        target = out / f"{PACKAGE}.{suffix}.postman_collection.json"
        target.write_text(json.dumps(build_lote_commit_collection(lote), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"-> {target}")
        return
    if args.exito_controlado:
        target = out / f"{PACKAGE}.exito_controlado.postman_collection.json"
        target.write_text(json.dumps(build_success_collection(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"-> {target}")
        return
    collection, summary = build_collection(args.con_cabecera_caso)
    (out / f"{PACKAGE}.postman_collection.json").write_text(json.dumps(collection, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    for name, operation in (("DEV", "DEVELOP"), ("STAGE", "STAGE")):
        (out / f"{PACKAGE}.{name}.postman_environment.json").write_text(
            json.dumps(environment(name, operation), indent=4, ensure_ascii=False) + "\n", encoding="utf-8")
    for item in summary:
        print(f"{item['casos']:3d}  {item['carpeta']}")
    print(f"-> {out}")


if __name__ == "__main__":
    main()
