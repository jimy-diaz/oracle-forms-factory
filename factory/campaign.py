"""Campaña de pruebas con COMMIT en desarrollo: definición, colección newman y comparación ensayo contra commit (sin base).

Una campaña es un JSON por corrida (`runs/<corrida>/campanas/<nombre>/campana.json`) con al menos 10 casos de al menos
3 ramas del flujo. Un caso llama a una operación de la capa escalar (`PKG_*_API`) y puede depender de otro anterior
(alta -> borrar concepto -> anular, sobre el mismo siniestro): los casos encadenados forman una cadena.

El método (diferencial):
1. `ensayo`: cada cadena corre en una sesión con el parámetro de confirmación en su valor de ensayo y ROLLBACK al final.
   Lo que la sesión escribió, tabla por tabla, es la predicción.
2. `linea-base` y `coleccion`: la persona corre la colección con newman y escribe con COMMIT.
3. `verificar`: lee el reporte de newman y la base (solo SELECT) y compara contra la predicción y contra las invariantes.
   Una diferencia es un posible defecto: el paquete no hace con COMMIT lo mismo que en el ensayo, o deja datos incoherentes.

Este módulo no se conecta a la base: lo usa `tools/campana.py`, que sí.

Sintaxis de valores en `parametros` y `binds`:
- literal JSON (número, texto, null): tal cual;
- "{{variable}}": variable de la campaña (`variables`), como texto;
- "{{caso:ID.SALIDA}}": salida de un caso anterior de la misma cadena, como texto;
- prefijo "#" ("#{{caso:C01.P_NMRO_SNSTRO_OUT}}", "#{{sol_A}}"): el valor resuelto se envía como número;
- prefijo "@" ("@{{mora_A}}", solo en binds): fecha AAAA-MM-DD que se pasa como DATE, sin depender del formato de la sesión.
"""
import json
import re
from collections import Counter
from datetime import date
from pathlib import Path

MIN_CASES = 10
MIN_BRANCHES = 3
PENDING = "POR_DEFINIR"
ID_RE = re.compile(r"^[A-Za-z0-9_-]+$")
IDENTIFIER_RE = re.compile(r"^[A-Z][A-Z0-9_$#]*$")
REF_RE = re.compile(r"\{\{caso:([A-Za-z0-9_-]+)\.([A-Z0-9_]+)\}\}")
VAR_RE = re.compile(r"\{\{(?!caso:)(\w+)\}\}")
BIND_RE = re.compile(r"(?<![:\w]):([a-z]\w*)")
NUMERIC_PREFIX = "#"
DATE_PREFIX = "@"
STANDARD_OUTPUTS = ("P_CODIGO", "P_ESTADO", "P_REGLA", "P_MENSAJE", "P_ADVERTENCIAS")
FORBIDDEN_SQL_RE = re.compile(
    r";|\b(INSERT|UPDATE|DELETE|MERGE|DROP|ALTER|CREATE|TRUNCATE|GRANT|REVOKE|BEGIN|DECLARE|EXECUTE|CALL|COMMIT|ROLLBACK|LOCK)\b",
    re.IGNORECASE,
)
OPERATORS = {"=": lambda a, b: a == b, ">=": lambda a, b: a >= b, "<=": lambda a, b: a <= b, ">": lambda a, b: a > b, "<": lambda a, b: a < b}
SEVERITIES = ("defecto", "revisar")
AUTOMATIC_BINDS = {"t0"}
MAX_WAIT_SECONDS = 900


class MissingOutput(KeyError):
    """Un caso usa la salida de otro que no corrió o no la devolvió."""


# ---------------------------------------------------------------- definición


def load_campaign(path: Path) -> dict:
    """Lee la campaña; `_dir` queda con su carpeta para resolver rutas relativas."""
    campaign = json.loads(path.read_text(encoding="utf-8"))
    campaign["_dir"] = str(path.parent)
    return campaign


def _walk_strings(value: object, where: str):
    """Pares (ruta, texto) de todos los textos dentro de un valor JSON."""
    if isinstance(value, str):
        yield where, value
    elif isinstance(value, dict):
        for key, item in value.items():
            yield from _walk_strings(item, f"{where}.{key}")
    elif isinstance(value, list):
        for index, item in enumerate(value):
            yield from _walk_strings(item, f"{where}[{index}]")


def unsafe_sql(sql: str) -> bool:
    """True si el texto no es una consulta de solo lectura (o un filtro WHERE de una)."""
    without_literals = re.sub(r"'(?:[^']|'')*'", "''", sql)
    return bool(FORBIDDEN_SQL_RE.search(without_literals))


def _ancestors(case: dict, by_id: dict[str, dict]) -> set[str]:
    """Ids de los casos de los que depende un caso, directa o indirectamente."""
    found: set[str] = set()
    current = case.get("depende_de")
    while current and current in by_id and current not in found:
        found.add(current)
        current = by_id[current].get("depende_de")
    return found


def validate_campaign(campaign: dict) -> list[str]:
    """Errores de la definición de la campaña; vacío si se puede ensayar."""
    errors: list[str] = []
    for key in ("nombre", "esquema", "paquete_api", "parametro_confirmar", "casos", "tablas"):
        if key not in campaign:
            errors.append(f"falta la clave '{key}'")
    if errors:
        return errors
    confirm = campaign["parametro_confirmar"]
    if not all(isinstance(confirm.get(key), str) and confirm.get(key) for key in ("nombre", "ensayo", "commit")):
        errors.append("parametro_confirmar necesita nombre, ensayo y commit (p.ej. p_confirmar, N, S)")
    elif confirm["ensayo"].strip().upper() == confirm["commit"].strip().upper():
        errors.append("parametro_confirmar: el valor de ensayo debe ser distinto del de commit (el ensayo no puede confirmar)")
    cases = campaign["casos"]
    minimum = max(MIN_CASES, int(campaign.get("minimo_casos", MIN_CASES)))
    if len(cases) < minimum:
        errors.append(f"la campaña tiene {len(cases)} casos; el mínimo es {minimum}")
    branches = {case.get("rama") for case in cases if case.get("rama")}
    min_branches = max(MIN_BRANCHES, int(campaign.get("minimo_ramas", MIN_BRANCHES)))
    if len(branches) < min_branches:
        errors.append(f"la campaña cubre {len(branches)} ramas; el mínimo es {min_branches} (un lote de una rama solo prueba esa rama)")
    variables = campaign.get("variables", {})
    by_id: dict[str, dict] = {}
    for position, case in enumerate(cases):
        errors += _case_errors(case, position, by_id, variables, confirm.get("nombre", ""))
        if isinstance(case.get("id"), str):
            by_id.setdefault(case["id"], case)
    errors += _parameter_set_errors(cases)
    for where, text in _walk_strings({"variables": variables, "casos": cases}, "campana"):
        if PENDING in text:
            errors.append(f"falta definir {where} (dice {PENDING})")
    available = set(AUTOMATIC_BINDS)
    for case in cases:
        available |= set(case.get("binds", {})) | set(case.get("binds_salida", {}))
    errors += _table_errors(campaign["tablas"], available)
    errors += _invariant_errors(campaign.get("invariantes", []), available)
    return errors


def _case_errors(case: dict, position: int, earlier: dict[str, dict], variables: dict, confirm_name: str) -> list[str]:
    """Errores de un caso: forma, dependencia, referencias y variables."""
    label = f"caso {case.get('id', position + 1)}"
    errors: list[str] = []
    case_id = case.get("id")
    if not isinstance(case_id, str) or not ID_RE.match(case_id):
        errors.append(f"{label}: id inválido (letras, números, _ o -)")
    elif case_id in earlier:
        errors.append(f"{label}: id repetido")
    if not isinstance(case.get("rama"), str) or not case.get("rama"):
        errors.append(f"{label}: falta la rama")
    if not isinstance(case.get("operacion"), str) or not IDENTIFIER_RE.match(case.get("operacion", "")):
        errors.append(f"{label}: operacion inválida")
    if not isinstance(case.get("parametros"), dict):
        errors.append(f"{label}: parametros debe ser un objeto")
    elif confirm_name and confirm_name in case["parametros"]:
        errors.append(f"{label}: no pongas {confirm_name}; la herramienta lo fija (ensayo o commit)")
    expected = case.get("esperado", {})
    if not isinstance(expected.get("codigo"), int):
        errors.append(f"{label}: esperado.codigo debe ser un entero")
    errors += _optional_field_errors(case, label)
    parent = case.get("depende_de")
    if parent is not None and parent not in earlier:
        errors.append(f"{label}: depende_de {parent} no es un caso anterior")
    allowed = _ancestors(case, earlier) | ({parent} if parent in earlier else set())
    wait_after = case.get("espera_despues_de")
    if wait_after is not None and wait_after not in allowed:
        errors.append(f"{label}: espera_despues_de {wait_after} debe ser un caso anterior de su cadena")
    for where, text in _walk_strings({"parametros": case.get("parametros", {}), "binds": case.get("binds", {})}, label):
        for ref_case, _ in REF_RE.findall(text):
            if ref_case not in allowed:
                errors.append(f"{where}: usa la salida de {ref_case}, que no está antes en su cadena (depende_de)")
        for name in VAR_RE.findall(text):
            if name not in variables:
                errors.append(f"{where}: la variable {name} no está en 'variables'")
    for bind, output in case.get("binds_salida", {}).items():
        if not isinstance(output, str) or not IDENTIFIER_RE.match(output):
            errors.append(f"{label}: binds_salida.{bind} debe nombrar una salida (p.ej. P_NMRO_SNSTRO_OUT)")
    return errors


def _parameter_set_errors(cases: list[dict]) -> list[str]:
    """Todos los casos de una operacion mandan las mismas claves de parametros.

    El ensayo llama al procedimiento con binds por nombre y un parametro ausente queda en su valor por defecto, pero el adapter
    rechaza la request con HTTP 400 (ADAP0004) si falta uno. Un caso sin una clave pasa el ensayo y falla con newman
    (campana altas_aumento, 2026-12-16): un valor vacio se manda como null, no se quita.
    """
    errors: list[str] = []
    reference: dict[str, tuple[str, set[str]]] = {}
    for case in cases:
        keys = set(case.get("parametros", {})) if isinstance(case.get("parametros"), dict) else set()
        operation = case.get("operacion", "")
        if operation not in reference:
            reference[operation] = (case.get("id", "?"), keys)
            continue
        first_id, first_keys = reference[operation]
        if keys != first_keys:
            missing, extra = sorted(first_keys - keys), sorted(keys - first_keys)
            errors.append(f"caso {case.get('id', '?')}: {operation} no manda los mismos parametros que {first_id}"
                          + (f"; faltan {missing}" if missing else "") + (f"; sobran {extra}" if extra else "")
                          + " (el adapter rechaza con ADAP0004 si falta uno: usa null)")
    return errors


def _optional_field_errors(case: dict, label: str) -> list[str]:
    """Errores de los campos opcionales de un caso: esperado_ensayo, espera, tablas solo de COMMIT y catálogo."""
    errors: list[str] = []
    rehearsal = case.get("esperado_ensayo")
    if rehearsal is not None and not isinstance(rehearsal.get("codigo"), int):
        errors.append(f"{label}: esperado_ensayo.codigo debe ser un entero")
    seconds = case.get("espera_segundos")
    if seconds is not None and not (isinstance(seconds, int) and 0 < seconds <= MAX_WAIT_SECONDS):
        errors.append(f"{label}: espera_segundos debe ser un entero entre 1 y {MAX_WAIT_SECONDS}")
    if (seconds is None) != (case.get("espera_despues_de") is None):
        errors.append(f"{label}: espera_segundos y espera_despues_de van juntos")
    for key in ("solo_commit_tablas", "catalogo"):
        value = case.get(key, [])
        if not isinstance(value, list) or not all(isinstance(item, str) and item for item in value):
            errors.append(f"{label}: {key} debe ser una lista de textos")
    return errors


def _table_errors(tables: list[dict], available: set[str]) -> list[str]:
    """Errores de las tablas a medir: nombre, filtro de solo lectura y binds que ningún caso da."""
    errors = []
    for table in tables:
        name = table.get("tabla", "")
        if not IDENTIFIER_RE.match(name):
            errors.append(f"tabla {name!r}: nombre inválido")
        where = table.get("where", "")
        if not where or unsafe_sql(where):
            errors.append(f"tabla {name}: el filtro where falta o no es de solo lectura")
        missing = set(BIND_RE.findall(where)) - available
        if missing:
            errors.append(f"tabla {name}: ningún caso da los binds {sorted(missing)}")
    return errors


def _invariant_errors(invariants: list[dict], available: set[str]) -> list[str]:
    """Errores de las invariantes: consulta de solo lectura, operador, severidad y binds."""
    errors = []
    for invariant in invariants:
        name = invariant.get("nombre", "?")
        sql = invariant.get("sql", "")
        if not re.match(r"^\s*(SELECT|WITH)\b", sql, re.IGNORECASE) or unsafe_sql(sql):
            errors.append(f"invariante {name}: debe ser una sola consulta SELECT")
        expected = invariant.get("esperado", {})
        if expected.get("op") not in OPERATORS or not isinstance(expected.get("valor"), int):
            errors.append(f"invariante {name}: esperado necesita op ({', '.join(OPERATORS)}) y valor entero")
        if invariant.get("severidad", "defecto") not in SEVERITIES:
            errors.append(f"invariante {name}: severidad debe ser {' o '.join(SEVERITIES)}")
        missing = set(BIND_RE.findall(sql)) - available
        if missing:
            errors.append(f"invariante {name}: ningún caso da los binds {sorted(missing)}")
    return errors


def chains(campaign: dict) -> list[list[dict]]:
    """Casos agrupados por cadena (la raíz y los que dependen de ella), en el orden de la campaña."""
    root_of: dict[str, str] = {}
    groups: dict[str, list[dict]] = {}
    for case in campaign["casos"]:
        parent = case.get("depende_de")
        root = root_of[parent] if parent in root_of else case["id"]
        root_of[case["id"]] = root
        groups.setdefault(root, []).append(case)
    return list(groups.values())


def referenced_outputs(campaign: dict) -> dict[str, set[str]]:
    """Salidas que otros casos usan, por caso, más las que la campaña pide guardar."""
    found: dict[str, set[str]] = {case["id"]: set(case.get("guardar_salidas", [])) for case in campaign["casos"]}
    for case in campaign["casos"]:
        found[case["id"]] |= set(case.get("binds_salida", {}).values())
        for _, text in _walk_strings({"p": case.get("parametros", {}), "b": case.get("binds", {})}, ""):
            for ref_case, output in REF_RE.findall(text):
                found.setdefault(ref_case, set()).add(output)
    return found


def kept_outputs(case_id: str, outputs: dict, references: dict[str, set[str]]) -> dict:
    """Salidas de un caso que se guardan: las estándar y las que otros usan (no se guardan listas con datos personales)."""
    keep = set(STANDARD_OUTPUTS) | references.get(case_id, set())
    return {name: value for name, value in outputs.items() if name in keep}


def resolve(value: object, outputs: dict[str, dict], variables: dict) -> object:
    """Valor de un parámetro o bind con sus variables y referencias resueltas (ver la sintaxis del módulo)."""
    if not isinstance(value, str):
        return value
    prefix = value[:1] if value[:1] in (NUMERIC_PREFIX, DATE_PREFIX) else ""
    text = value[len(prefix):]

    def reference(match: re.Match) -> str:
        case_id, name = match.groups()
        found = outputs.get(case_id, {}).get(name)
        if found is None or found == "":
            raise MissingOutput(f"{case_id}.{name}")
        return str(found)

    text = REF_RE.sub(reference, text)
    text = VAR_RE.sub(lambda match: str(variables[match.group(1)]), text)
    if prefix == DATE_PREFIX:
        return date.fromisoformat(text)
    if prefix == NUMERIC_PREFIX:
        number = float(text)
        return int(number) if number.is_integer() else number
    return text


def case_parameters(campaign: dict, case: dict, outputs: dict[str, dict], mode: str) -> dict:
    """Parámetros resueltos de un caso, con la confirmación en su valor de 'ensayo' o de 'commit'."""
    variables = campaign.get("variables", {})
    params = {name: resolve(value, outputs, variables) for name, value in case["parametros"].items()}
    confirm = campaign["parametro_confirmar"]
    params[confirm["nombre"]] = confirm[mode]
    return params


def chain_binds(campaign: dict, steps: list[dict], outputs: dict[str, dict]) -> dict:
    """Binds de las tablas para los pasos dados de una cadena: los de cada caso y los que salen de sus salidas."""
    variables = campaign.get("variables", {})
    binds: dict = {}
    for case in steps:
        for name, value in case.get("binds", {}).items():
            try:
                binds[name] = resolve(value, outputs, variables)
            except MissingOutput:  # la salida aún no existe (p.ej. el siniestro antes del alta): la tabla se omite
                continue
        for name, output in case.get("binds_salida", {}).items():
            value = outputs.get(case["id"], {}).get(output)
            if value not in (None, ""):
                binds[name] = value
    return binds


# ---------------------------------------------------------------- resultados


def warning_codes(text: object) -> list[str]:
    """Códigos de las advertencias en formato 'codigo|mensaje|;codigo|...'."""
    if text in (None, ""):
        return []
    return [record.split("|")[0].strip() for record in str(text).split(";") if record.strip()]


def _as_number(value: object) -> object:
    """Número si el valor lo es (el adapter puede devolver '0' o 0)."""
    try:
        number = float(str(value))
    except ValueError:
        return value
    return int(number) if number.is_integer() else number


def expectation_findings(case: dict, outputs: dict | None, stage: str) -> list[str]:
    """Diferencias entre lo que dio un caso y lo esperado (código, advertencias que deben estar, mensaje).

    En el ensayo se usa `esperado_ensayo` si el caso lo define: hay efectos que solo existen con COMMIT
    (p.ej. la fila de cobranza que crea un job después de confirmar el alta) y el ensayo no puede reproducirlos.
    """
    if outputs is None:
        return [f"{case['id']} ({stage}): no se ejecutó"]
    expected = case["esperado_ensayo"] if stage == "ensayo" and case.get("esperado_ensayo") else case["esperado"]
    findings = []
    code = _as_number(outputs.get("P_CODIGO"))
    if code != expected["codigo"]:
        detail = f"regla {outputs.get('P_REGLA')}, mensaje {outputs.get('P_MENSAJE')!r}"
        findings.append(f"{case['id']} ({stage}): código {code}, se esperaba {expected['codigo']} ({detail})")
    missing = [str(c) for c in expected.get("advertencias", []) if str(c) not in warning_codes(outputs.get("P_ADVERTENCIAS"))]
    if missing:
        findings.append(f"{case['id']} ({stage}): faltan las advertencias {', '.join(missing)}")
    if expected.get("mensaje") and outputs.get("P_MENSAJE") != expected["mensaje"]:
        findings.append(f"{case['id']} ({stage}): mensaje {outputs.get('P_MENSAJE')!r}, se esperaba {expected['mensaje']!r}")
    return findings


def rehearsal_vs_commit(case: dict, rehearsal: dict | None, commit: dict | None) -> list[str]:
    """Diferencias entre el ensayo y el commit del mismo caso: código, regla y conjunto de advertencias.

    Un caso con `esperado_ensayo` no se compara: se espera que el ensayo y el COMMIT difieran.
    """
    if rehearsal is None or commit is None or case.get("esperado_ensayo"):
        return []
    findings = []
    for name in ("P_CODIGO", "P_REGLA"):
        before, after = _as_number(rehearsal.get(name)), _as_number(commit.get(name))
        if (before or None) != (after or None):
            findings.append(f"{case['id']}: {name} {before} en el ensayo y {after} con COMMIT")
    before, after = set(warning_codes(rehearsal.get("P_ADVERTENCIAS"))), set(warning_codes(commit.get("P_ADVERTENCIAS")))
    if before != after:
        findings.append(f"{case['id']}: advertencias {sorted(before)} en el ensayo y {sorted(after)} con COMMIT")
    return findings


def change_counts(changes: dict) -> dict[str, tuple[int, int] | None]:
    """(filas nuevas o modificadas, filas borradas o previas) por tabla; None si la tabla no se pudo leer."""
    return {table: (len(change["nuevas_o_modificadas"]), len(change["borradas_o_previas"])) if "nuevas_o_modificadas" in change else None
            for table, change in changes.items()}


def prediction_case_id(chain_executed: list[dict]) -> str:
    """Último caso ejecutado cuya escritura el ensayo sí puede predecir (sin `esperado_ensayo`)."""
    for case in reversed(chain_executed):
        if not case.get("esperado_ensayo"):
            return case["id"]
    return chain_executed[-1]["id"]


def commit_only_tables(chain_executed: list[dict]) -> set[str]:
    """Tablas que los casos ejecutados escriben solo con COMMIT y que no se comparan con el ensayo."""
    return {table for case in chain_executed for table in case.get("solo_commit_tablas", [])}


def compare_counts(predicted: dict, observed: dict, tables: list[dict], skip: set[str] | None = None) -> list[dict]:
    """Tablas donde el COMMIT no escribió lo mismo que el ensayo (las autónomas, las marcadas comparar=false y `skip` no cuentan)."""
    differences = []
    for table in tables:
        name = table["tabla"]
        if table.get("autonoma") or table.get("comparar") is False or name in (skip or set()):
            continue
        before, after = predicted.get(name), observed.get(name)
        if before is None or after is None:
            if before != after:
                differences.append({"tabla": name, "ensayo": before, "commit": after, "nota": "no se pudo leer en uno de los dos"})
            continue
        if tuple(before) != tuple(after):
            differences.append({"tabla": name, "ensayo": list(before), "commit": list(after)})
    return differences


def invariant_holds(invariant: dict, value: int) -> bool:
    """True si el valor de la consulta cumple lo esperado."""
    expected = invariant["esperado"]
    return OPERATORS[expected["op"]](value, expected["valor"])


def invariant_applies(invariant: dict, succeeded: set[str]) -> bool:
    """Una invariante aplica si en la cadena tuvieron éxito con COMMIT todas las operaciones que exige."""
    return set(invariant.get("requiere_exito", [])) <= succeeded


# ---------------------------------------------------------------- newman


def flatten(value: object, into: dict | None = None) -> dict:
    """Hojas de un JSON con la clave en mayúsculas (igual que la función flat de la colección)."""
    into = {} if into is None else into
    if isinstance(value, list):
        for item in value:
            flatten(item, into)
    elif isinstance(value, dict):
        for key, item in value.items():
            if isinstance(item, (dict, list)):
                flatten(item, into)
            else:
                into[str(key).upper()] = item
    return into


def _response_body(response: dict) -> object:
    """Cuerpo JSON de la respuesta de una ejecución de newman (el stream llega como Buffer)."""
    stream = response.get("stream") or {}
    data = stream.get("data") if isinstance(stream, dict) else None
    raw = bytes(data).decode("utf-8", errors="replace") if isinstance(data, list) else str(response.get("body", ""))
    try:
        return json.loads(raw)
    except json.JSONDecodeError:
        return {}


def read_newman_report(report: dict, case_ids: list[str]) -> dict[str, dict]:
    """Resultado de cada caso en un reporte JSON de newman (`--reporters json`).

    Returns:
        Por id de caso: {'http': código HTTP o None, 'salidas': hojas de la respuesta, 'aserciones_fallidas': [...]}.
        Un caso que newman omitió (guardas) o que no tuvo respuesta no aparece.
    """
    results: dict[str, dict] = {}
    for execution in report.get("run", {}).get("executions", []):
        name = (execution.get("item") or {}).get("name", "")
        case_id = name.split(" | ", 1)[0].strip()
        response = execution.get("response")
        if case_id not in case_ids or not response:
            continue
        body = _response_body(response)
        source = body.get("respuesta") if isinstance(body, dict) and isinstance(body.get("respuesta"), (dict, list)) else body
        failed = [item.get("assertion", "") for item in execution.get("assertions", []) or [] if item.get("error")]
        results[case_id] = {"http": response.get("code"), "salidas": flatten(source), "aserciones_fallidas": failed}
    return results


def merge_reports(reports: list[dict], case_ids: list[str]) -> dict[str, dict]:
    """Une varios reportes de newman en orden: un caso ejecutado en un reporte posterior reemplaza al anterior."""
    merged: dict[str, dict] = {}
    for report in reports:
        merged.update(read_newman_report(report, case_ids))
    return merged


def _request_name(case: dict) -> str:
    """Nombre de la request: empieza con el id del caso, que es como se lee el reporte."""
    return f"{case['id']} | {case['rama']} | {case['operacion']} (ESCRIBE con COMMIT)"


def _placeholder(case_id: str, output: str) -> str:
    """Variable de la colección que guarda una salida de un caso."""
    return f"out_{case_id}_{output}".replace("-", "_")


def _collection_value(value: object, variables: dict) -> object:
    """Valor de un parámetro en la colección: referencias a variables de la colección; '#' las deja sin comillas."""
    if not isinstance(value, str):
        return value
    numeric = value.startswith(NUMERIC_PREFIX)
    text = value[1:] if value[:1] in (NUMERIC_PREFIX, DATE_PREFIX) else value
    # Primero las variables: la referencia sustituida también tiene forma {{nombre}} y no debe volverse variable.
    text = VAR_RE.sub(lambda m: "{{" + f"camp_{m.group(1)}" + "}}", text)
    text = REF_RE.sub(lambda m: "{{" + _placeholder(*m.groups()) + "}}", text)
    return f"@@NUM@@{text}@@NUM@@" if numeric else text


def build_collection(campaign: dict, template: dict) -> dict:
    """Colección de Postman/newman de la campaña, sobre la plantilla del adapter (token, cabeceras, v2/v3, helpers).

    Cada request:
    - se omite salvo en DEV (`channelOperation = DEVELOP`) y con `habilitarEscritura = SI` en el environment;
    - se omite si ya se confirmó (`hecho_<id>`), para no repetir una escritura al volver a correr;
    - se omite si falta la salida de un caso anterior de su cadena;
    - comprueba código, advertencias y mensaje esperados, y guarda las salidas que usan los casos siguientes.
    """
    references = referenced_outputs(campaign)
    variables = campaign.get("variables", {})
    confirm = campaign["parametro_confirmar"]
    items = []
    for case in campaign["casos"]:
        name = _request_name(case)
        params = {key: _collection_value(value, variables) for key, value in case["parametros"].items()}
        params[confirm["nombre"]] = confirm["commit"]
        body = {"owner": campaign["esquema"], "package": campaign["paquete_api"], "procedure": case["operacion"],
                "parameters": params, "useCache": False}
        raw = json.dumps(body, indent=2, ensure_ascii=False)
        raw = re.sub(r'"@@NUM@@(.*?)@@NUM@@"', r"\1", raw)  # '#': sin comillas; la plantilla lo vuelve número al enviar
        needed = sorted({_placeholder(*ref) for _, text in _walk_strings(case["parametros"], "") for ref in REF_RE.findall(text)})
        items.append({"name": name, "event": [
            {"listen": "prerequest", "script": {"type": "text/javascript", "exec": _guard_lines(case, name, needed)}},
            {"listen": "test", "script": {"type": "text/javascript", "exec": _test_lines(case, references.get(case["id"], set()))}},
        ], "request": {
            "method": "POST", "header": [{"key": "Content-Type", "value": "application/json"}], "url": "{{baseUrl}}{{adapterPathV3}}",
            "body": {"mode": "raw", "raw": raw, "options": {"raw": {"language": "json"}}},
            "description": case.get("descripcion", "") + f"\n\nEsperado: código {case['esperado']['codigo']}. ESCRIBE con COMMIT.",
        }})
    keep = ("helpers", "accessToken", "tokenExp", "tokenScope")
    collection_vars = [variable for variable in template.get("variable", []) if variable.get("key") in keep]
    collection_vars += [{"key": f"camp_{key}", "value": str(value)} for key, value in variables.items()]
    for case in campaign["casos"]:
        collection_vars.append({"key": f"hecho_{case['id']}".replace("-", "_"), "value": ""})
        collection_vars += [{"key": _placeholder(case["id"], output), "value": ""} for output in sorted(references.get(case["id"], set()))]
    description = (f"# Campaña {campaign['nombre']} (ESCRIBE con COMMIT en DEV)\n\n{campaign.get('descripcion', '')}\n\n"
                   "Generada por `tools/campana.py coleccion`. Cada request se omite salvo en DEV con `habilitarEscritura = SI`, "
                   "no se repite si ya se confirmó y se omite si falta la salida de un caso anterior de su cadena. "
                   "Corre en orden, con `correr-campana.ps1`, justo después de `tools/campana.py linea-base`.")
    return {"info": {"name": f"{campaign['paquete_api']} - Campaña {campaign['nombre']}", "description": description,
                     "schema": template.get("info", {}).get("schema", "https://schema.getpostman.com/json/collection/v2.1.0/collection.json")},
            "auth": template.get("auth", {"type": "noauth"}), "event": template.get("event", []), "variable": collection_vars, "item": items}


def _js(text: str) -> str:
    """Texto como literal de JavaScript."""
    return json.dumps(text, ensure_ascii=False)


def _guard_lines(case: dict, name: str, needed: list[str]) -> list[str]:
    """Guardas previas: solo DEV con escritura habilitada, no repetir lo confirmado y no correr sin las salidas previas."""
    done = f"hecho_{case['id']}".replace("-", "_")
    lines = [
        "if (pm.environment.get('channelOperation') !== 'DEVELOP' || pm.environment.get('habilitarEscritura') !== 'SI') {",
        f"  console.warn('Se omite ' + {_js(name)} + ': escribe con COMMIT. Solo en DEV y con habilitarEscritura = SI.');",
        "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }",
        "}",
        f"if (pm.collectionVariables.get('{done}')) {{",
        f"  console.warn('Se omite ' + {_js(name)} + ': ya se confirmó el ' + pm.collectionVariables.get('{done}') + '.');",
        "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }",
        "}",
    ]
    for variable in needed:
        lines += [
            f"if (!pm.collectionVariables.get('{variable}')) {{",
            f"  console.warn('Se omite ' + {_js(name)} + ': falta {variable} (el caso anterior de la cadena no terminó bien).');",
            "  if (pm.execution && pm.execution.skipRequest) { pm.execution.skipRequest(); }",
            "}",
        ]
    return lines + _wait_lines(case, name, needed)


def _wait_lines(case: dict, name: str, needed: list[str]) -> list[str]:
    """Espera hasta `espera_segundos` después de confirmado `espera_despues_de` (solo si la request va a correr).

    Sirve para efectos que crea un job después del COMMIT, como el caso de cobranza que necesita anular.
    Se calcula contra la hora de la confirmación, así que las esperas de varias cadenas no se suman.
    """
    if not case.get("espera_despues_de"):
        return []
    anchor = f"hecho_{case['espera_despues_de']}".replace("-", "_")
    done = f"hecho_{case['id']}".replace("-", "_")
    conditions = ["pm.environment.get('channelOperation') === 'DEVELOP'", "pm.environment.get('habilitarEscritura') === 'SI'",
                  f"!pm.collectionVariables.get('{done}')", f"!!pm.collectionVariables.get('{anchor}')"]
    conditions += [f"!!pm.collectionVariables.get('{variable}')" for variable in needed]
    return [
        f"if ({' && '.join(conditions)}) {{",
        f"  var faltan = Date.parse(pm.collectionVariables.get('{anchor}')) + {int(case['espera_segundos'])} * 1000 - Date.now();",
        "  if (faltan > 0) {",
        f"    console.log('Espera ' + Math.ceil(faltan / 1000) + ' s antes de ' + {_js(name)} + ': un job crea lo que necesita después del COMMIT.');",
        "    setTimeout(function () {}, faltan);",
        "  }",
        "}",
    ]


def _test_lines(case: dict, keep: set[str]) -> list[str]:
    """Comprobaciones de la respuesta y guardado de las salidas que usan los casos siguientes."""
    expected = case["esperado"]
    done = f"hecho_{case['id']}".replace("-", "_")
    lines = ["eval(pm.collectionVariables.get('helpers'));", f"expectCase({int(expected['codigo'])});", "var salida = readOut().out;"]
    lines += [f"expectAdvertencia({_js(str(code))});" for code in expected.get("advertencias", [])]
    if expected.get("mensaje"):
        lines.append(f"pm.test('P_MENSAJE esperado', function () {{ pm.expect(salida.P_MENSAJE).to.eql({_js(expected['mensaje'])}); }});")
    for output in sorted(keep):
        lines.append(f"pm.collectionVariables.set('{_placeholder(case['id'], output)}', isEmpty(salida.{output}) ? '' : String(salida.{output}));")
    lines += [
        f"if (Number(salida.P_CODIGO) === 0) {{ pm.collectionVariables.set('{done}', new Date().toISOString()); }}",
        f"console.log('CAMPANA ' + {_js(case['id'])} + ' P_CODIGO=' + salida.P_CODIGO + ' P_REGLA=' + salida.P_REGLA + ' P_ADVERTENCIAS=' + salida.P_ADVERTENCIAS);",
    ]
    return lines


# ---------------------------------------------------------------- informe


def _cell(value: object) -> str:
    """Texto apto para una celda de tabla markdown."""
    return " ".join(str("" if value is None else value).split()).replace("|", "\\|")


def render_report(campaign: dict, verification: dict) -> str:
    """HALLAZGOS.md de la verificación: resumen, resultado por caso, diferencias ensayo/commit e invariantes."""
    findings = verification["hallazgos"]
    counts = Counter(item["severidad"] for item in findings)
    header = (
        f"# Campaña {campaign['nombre']}: verificación\n\n"
        f"Fecha: {verification['fecha']}. Reportes de newman: {', '.join(verification['reportes'])}. "
        f"Ensayo: {verification['fecha_ensayo']}.\n\n"
        f"Hallazgos: {counts.get('defecto', 0)} posibles defectos y {counts.get('revisar', 0)} para revisar. "
        "Un posible defecto no se corrige aquí: se abre una propuesta `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx."
    )
    rows = ["| Caso | Rama | Operación | Esperado | Ensayo | COMMIT | Advertencias (COMMIT) |", "|---|---|---|---|---|---|---|"]
    rows += ["| " + " | ".join(_cell(row[key]) for key in ("id", "rama", "operacion", "esperado", "ensayo", "commit", "advertencias")) + " |"
             for row in verification["casos"]]
    items = [f"- **{item['severidad']}** · {item['tipo']}: {item['detalle']}"
             for item in sorted(findings, key=lambda f: (f["severidad"] != "defecto", f["tipo"]))]
    autonomous = [f"- {table}: {count} filas desde la línea base" for table, count in verification.get("autonomas", {}).items()]
    sections = [
        header,
        "## Casos\n\n" + "\n".join(rows),
        "## Hallazgos\n\n" + ("\n".join(items) or "Ninguno: el COMMIT escribió lo mismo que el ensayo y se cumplen las invariantes."),
        "## Bitácoras autónomas\n\nNo se comparan; las de ensayos van a la limpieza del DBA.\n\n" + ("\n".join(autonomous) or "- ninguna"),
    ]
    return "\n\n".join(sections) + "\n"


# ---------------------------------------------------------------- evidencia


def evidence_entries(campaign: dict, verification: dict, known: set[str], today: str) -> dict[str, dict]:
    """Entradas de `evidencias_exito.json` que deja una verificación sin hallazgos.

    Solo se registra si no hay ningún hallazgo (ni defecto ni para revisar) y solo los casos de catálogo (`catalogo` del caso)
    que su caso de campaña confirmó con el código esperado y que `known` aún no tiene. Sin números de solicitud ni de siniestro.
    """
    if verification["hallazgos"]:
        return {}
    committed = {row["id"]: row for row in verification["casos"]}
    entries: dict[str, dict] = {}
    for case in campaign["casos"]:
        row = committed.get(case["id"])
        if not row or str(row["commit"]) != str(case["esperado"]["codigo"]):
            continue
        for catalog_id in case.get("catalogo", []):
            if catalog_id in known or catalog_id in entries:
                continue
            entries[catalog_id] = {
                "fecha": today, "via": "commit", "archivo": f"campanas/{campaign['nombre']}/HALLAZGOS.md",
                "evidencia": (f"Campaña {campaign['nombre']} del {today}, caso {case['id']} ({case['operacion']}): ensayo con ROLLBACK y "
                              f"luego COMMIT en DEV con newman, código {row['commit']} como se esperaba, sin hallazgos al comparar tabla por "
                              "tabla y evaluar las invariantes."),
            }
    return entries
