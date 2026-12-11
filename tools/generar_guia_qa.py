"""Genera la guia QA de una corrida: un HTML autonomo y los archivos para publicarla en Google Apps Script.

La guia solo muestra fragmentos PL/SQL de referencia; nunca ejecuta nada ni se conecta a la base.
Todo sale de los artefactos de la corrida (design, rules, casos, escenario y pruebas ejecutadas), sin LLM.

Uso:
    python -X utf8 tools/generar_guia_qa.py [--corrida IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS]
"""
import argparse
import base64
import hashlib
import hmac
import json
import os
import re
import secrets
import shutil
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
STYLE_DIR = ROOT / ".kiro" / "skills" / "estilo-bolivar-html" / "assets"
STYLE_FILES = ("fuentes.css", "tokens.css", "componentes.css", "tablero.css")
TEMPLATE = ROOT / "tools" / "guia_qa" / "plantilla.html"
APPS_SCRIPT_CODE = ROOT / "tools" / "guia_qa" / "Code.gs"
LOGO_FILE = ROOT / "tools" / "guia_qa" / "logo.png"
DEPLOY_DOC = ROOT / "tools" / "guia_qa" / "DESPLIEGUE.md"
OWNER = "ADMSISA"
QA_USER = "QA_EXITO_CTRL"
SENSITIVE_FIELDS = {"P_NMRO_SLCTUD": "SOL", "P_NMRO_SNSTRO": "SNS"}
ALIASES = (("IRGSTROSNSTROS", "FORMA_ORIGEN"), ("PKG_RGSTRO_SNSTROS", "PAQUETE_QA"), (OWNER, "ESQUEMA_DEV"))
ROWLIMIT = 50
PRIVATE_CORE = ("PRC_CONSULTAR_SOLICITUD", "PRC_REGISTRAR_SINIESTRO", "PRC_ANULAR_SINIESTRO", "PRC_BORRAR_CONCEPTO")
CASE_ID_RULE = re.compile(r"^TC-(RN-.+?)-\d+(?:-C\d+)?$")
OPERATION_LEVEL = {
    "PRC_CONSULTAR_SOLICITUD": "lectura",
    "PRC_REGISTRAR_SINIESTRO": "ensayo",
    "PRC_ANULAR_SINIESTRO": "ensayo",
    "PRC_BORRAR_CONCEPTO": "ensayo",
}
TEMPLATE_FIELDS = {
    "PRC_CONSULTAR_SOLICITUD": ("P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA", "P_FCHA_AVISO"),
    "PRC_REGISTRAR_SINIESTRO": ("P_NMRO_SLCTUD", "P_CDGO_SUCURSAL", "P_CDGO_COMPANIA", "P_FCHA_AVISO", "P_FCHA_MRA"),
    "PRC_ANULAR_SINIESTRO": ("P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO"),
    "PRC_BORRAR_CONCEPTO": ("P_NMRO_SLCTUD", "P_FCHA_MRA", "P_NMRO_SNSTRO", "P_RAM_CDGO", "P_CDGO_AMPRO", "P_CNCPTO_VLOR"),
}


def load_json(path: Path) -> object:
    """Lee un JSON UTF-8.

    Args:
        path: ruta del archivo.
    Returns:
        El objeto leido.
    """
    return json.loads(path.read_text(encoding="utf-8"))


def sql_literal(name: str, value: object, types: dict[str, str]) -> str:
    """Convierte un valor del escenario en literal PL/SQL segun el tipo del campo de entrada.

    Args:
        name: nombre del campo T_ENTRADA.
        value: valor del escenario ('HOY', 'HOY-10', fecha ISO, numero o texto).
        types: tipo declarado de cada campo.
    Returns:
        Texto listo para el lado derecho de una asignacion.
    """
    if types.get(name, "").startswith("DATE"):
        text = str(value)
        match = re.fullmatch(r"HOY(?:([+-])(\d+))?", text)
        if match:
            return "TRUNC(SYSDATE)" + (f" {match.group(1)} {match.group(2)}" if match.group(1) else "")
        return f"DATE '{text}'"
    if isinstance(value, (int, float)):
        return str(value)
    return "'" + str(value).replace("'", "''") + "'"


def concept_lines(concepts: list[dict]) -> list[str]:
    """Asignaciones de P_CONCEPTOS (arreglo asociativo) para un caso con conceptos digitados."""
    lines = []
    for index, concept in enumerate(concepts, start=1):
        for key, value in concept.items():
            literal = f"'{value}'" if isinstance(value, str) and key != "FCHA_DSDE" and key != "FCHA_HSTA" else value
            if key in ("FCHA_DSDE", "FCHA_HSTA"):
                literal = f"DATE '{value}'"
            lines.append(f"  V_ENT.P_CONCEPTOS({index}).{key} := {literal};")
    return lines


def call_lines(operation: str) -> tuple[list[str], list[str]]:
    """Declaraciones y llamada de la operacion publica, siempre con P_CONFIRMAR => FALSE."""
    pkg = f"{OWNER}.PKG_RGSTRO_SNSTROS"
    if operation == "PRC_CONSULTAR_SOLICITUD":
        return ([f"  V_CON {pkg}.T_CONSULTA_SOLICITUD;"],
                [f"  {pkg}.{operation}(V_ENT, V_CON, V_RES);"])
    if operation == "PRC_REGISTRAR_SINIESTRO":
        return ([f"  V_SAL {pkg}.T_SALIDA_REGISTRO;"],
                [f"  {pkg}.{operation}(V_ENT, FALSE, V_SAL, V_RES);"])
    return ([], [f"  {pkg}.{operation}(V_ENT, FALSE, V_RES);"])


def result_lines(operation: str) -> list[str]:
    """Impresion del resultado; la consulta agrega los datos principales y las advertencias."""
    lines = ["  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA",
             "                       || ' mensaje=' || V_RES.MENSAJE);"]
    if operation == "PRC_REGISTRAR_SINIESTRO":
        lines.insert(1, "                       || ' siniestro=' || V_SAL.NMRO_SNSTRO")
    if operation == "PRC_CONSULTAR_SOLICITUD":
        lines += ["  DBMS_OUTPUT.PUT_LINE('poliza=' || V_CON.NMRO_PLZA || ' tipo=' || V_CON.TIPO_POLIZA || ' mora=' || V_CON.FCHA_MRA",
                  "                       || ' periodos=' || V_CON.PERIODOS || ' requiere_direccion=' || V_CON.REQUIERE_DIRECCION);"]
    return lines


def build_case_sql(operation: str, entry: dict, concepts: list[dict], expected: dict, types: dict[str, str],
                   order: list[str], is_template: bool) -> str:
    """Bloque PL/SQL de un caso. Con is_template deja los valores por definir marcados con COMPLETAR.

    Args:
        operation: operacion publica que ejecuta.
        entry: campos de T_ENTRADA ya combinados (None = omitido a proposito).
        concepts: conceptos digitados, si el caso los usa.
        expected: codigo y constante esperados.
        types: tipo declarado de cada campo de entrada.
        order: orden de campos de design.json.
        is_template: True cuando el caso aun no tiene datos reales.
    Returns:
        Texto del bloque, terminado en ROLLBACK.
    """
    decl, call = call_lines(operation)
    body = [f"  V_ENT.P_USUARIO := '{QA_USER}';"]
    fields = TEMPLATE_FIELDS[operation] if is_template else tuple(k for k in order if k in entry)
    for name in fields:
        if name == "P_USUARIO":
            continue
        if is_template and name not in entry:
            body.append(f"  V_ENT.{name} := NULL; -- COMPLETAR: ver la condicion del caso")
        elif entry.get(name) is not None:
            body.append(f"  V_ENT.{name} := {sql_literal(name, entry[name], types)};")
        elif name in entry:
            body.append(f"  -- {name} omitido a proposito en este caso")
    body += concept_lines(concepts)
    expected_text = f"codigo={expected.get('codigo')} ({expected.get('constante')})"
    lines = ["SET SERVEROUTPUT ON SIZE UNLIMITED", "DECLARE", f"  V_ENT {OWNER}.PKG_RGSTRO_SNSTROS.T_ENTRADA;",
             f"  V_RES {OWNER}.PKG_RGSTRO_SNSTROS.T_RESULTADO;", *decl, "BEGIN", *body, *call, *result_lines(operation),
             f"  -- ESPERADO: {expected_text}", "  ROLLBACK;", "END;", "/"]
    return "\n".join(lines)


def split_sql_blocks(path: Path) -> tuple[str, list[dict]]:
    """Separa un archivo de pruebas en el comentario inicial y sus bloques numerados.

    Args:
        path: PRUEBAS_SQL_TRAZA.sql o PRUEBAS_SQL_COMMIT.sql.
    Returns:
        (comentario inicial sin lineas de herramientas internas, lista de bloques con titulo, operacion, notas y sql).
    """
    parts = re.split(r"^-- =+\s*$", path.read_text(encoding="utf-8"), flags=re.M)
    prelude = re.sub(r"/\*|\*/", "", parts[0])
    prelude = "\n".join(line for line in prelude.splitlines() if "tools/" not in line and "python -X" not in line).strip()
    blocks = []
    for header, code in zip(parts[1::2], parts[2::2]):
        notes = [re.sub(r"^--\s?", "", ln).strip() for ln in header.strip().splitlines()]
        notes = [ln for ln in notes if "tools/" not in ln and "python -X" not in ln]
        title = re.sub(r"^\d+\.\s*", "", notes[0]) if notes else path.name
        sql = "\n".join(["SET SERVEROUTPUT ON SIZE UNLIMITED", "SET DEFINE OFF", code.strip()])
        operation = next(iter(re.findall(r"PRC_[A-Z_]+", title)), None)
        blocks.append({"titulo": title, "operacion": operation, "notas": "\n".join(notes[1:]).strip(), "sql": sql})
    return prelude, blocks


def reachable(procs: dict[str, dict], name: str, seen: set[str]) -> set[str]:
    """Procedimientos alcanzables desde `name` por el grafo llama_a."""
    if name in seen or name not in procs:
        return seen
    seen.add(name)
    for callee in procs[name]["llama_a"]:
        reachable(procs, callee, seen)
    return seen


def short_text(text: str, limit: int) -> str:
    """Resume un texto sin cortar palabras: usa la primera oracion si cabe y, si no, corta en la ultima palabra completa.

    Args:
        text: texto original.
        limit: largo maximo en caracteres, sin contar los puntos suspensivos.
    Returns:
        El texto completo si cabe; si no, un resumen terminado en puntos suspensivos.
    """
    clean = " ".join(text.split())
    first = re.split(r"(?<=\.)\s", clean, maxsplit=1)[0].rstrip(".")
    if len(clean) <= limit:
        return clean
    if len(first) <= limit:
        return first + "…"
    return clean[:limit].rsplit(" ", 1)[0].rstrip(",;:( ") + "…"


def rule_key(rule: dict) -> str:
    """Identificador RN visible de una regla del catalogo."""
    return rule.get("rn_propuesto") or rule.get("doc_rn") or rule["id"]


def case_rule(case_id: str, derived: dict) -> str | None:
    """RN de un caso: la del caso derivado o la que sale de su identificador."""
    if case_id in derived and derived[case_id].get("regla"):
        return derived[case_id]["regla"]
    match = CASE_ID_RULE.match(case_id)
    return match.group(1) if match else None


def build_cases(run: Path, design: dict, titles: dict, rules_by_id: dict) -> list[dict]:
    """Une los casos derivados (312) con los ejecutados (50) y genera el bloque de cada uno."""
    derived = {c["id"]: c for c in load_json(run / "casos_prueba.json")["casos"]}
    scenario = load_json(run / "escenario_pruebas.json")
    executed = {c["caso"]: c for c in load_json(run / "pruebas_ejecutadas.json")}
    scenario_cases = {c["id"]: c for c in scenario["casos"]}
    types = {e["nombre"]: e["tipo"] for e in design["entrada"]}
    order = [e["nombre"] for e in design["entrada"]]
    cases = []
    for case_id in list(derived) + [i for i in scenario_cases if i not in derived]:
        cases.append(_build_case(case_id, derived.get(case_id), scenario_cases.get(case_id), executed.get(case_id),
                                 scenario["entrada"], types, order, titles, rules_by_id, derived))
    evidence_file = run / "evidencias_exito.json"
    evidence = load_json(evidence_file)["casos"] if evidence_file.exists() else {}
    for case in cases:
        proof = evidence.get(case["id"]) if case["estado"] == "plantilla" else None
        case["via"], case["evidencia"] = (proof.get("via", "commit"), proof["evidencia"]) if proof else ("", "")
        if proof:
            case["estado"], case["resultado"] = "ejecutado", "OK"
    reasons_file = run / "motivos_no_ejecutables.json"
    reasons = load_json(reasons_file)["casos"] if reasons_file.exists() else {}
    for case in cases:
        reason = reasons.get(case["id"]) if case["estado"] == "plantilla" else None
        case["motivo"] = reason["motivo"] if reason else ""
        case["categoria"] = reason["etiqueta"] if reason else ""
    return cases


def _build_case(case_id: str, derived_case: dict | None, scen: dict | None, run_result: dict | None, base_entry: dict,
                types: dict, order: list, titles: dict, rules_by_id: dict, derived: dict) -> dict:
    """Ficha de un caso para la guia."""
    rule = case_rule(case_id, derived) or (scen or {}).get("regla")
    catalog = (derived_case or {}).get("regla_catalogo")
    ops = (derived_case or {}).get("operaciones") or ([run_result["operacion"]] if run_result else [])
    operation = "PRC_CONSULTAR_SOLICITUD" if "PRC_CONSULTAR_SOLICITUD" in ops else (ops[0] if ops else None)
    expected = (derived_case or {}).get("esperado") or (scen or {}).get("esperado") or {}
    if run_result and not expected.get("codigo") and expected.get("codigo") != 0:
        expected = {"codigo": run_result["esperado"], "constante": run_result.get("constante")}
    if run_result:
        expected = {"codigo": run_result["esperado"], "constante": run_result.get("constante")}
    entry = {**base_entry, **(scen or {}).get("entrada", {})} if scen else {}
    sql = build_case_sql(operation, entry, (scen or {}).get("conceptos", []), expected, types, order, scen is None) if operation else ""
    title = titles.get(rule) or titles.get(catalog) or (derived_case or {}).get("descripcion") or (scen or {}).get("nota") or case_id
    return {
        "id": case_id, "regla": rule, "titulo": short_text(title, 140), "tipo": (derived_case or {}).get("tipo_caso") or (scen or {}).get("tipo"),
        "operacion": operation, "operaciones": ops, "prioridad": (derived_case or {}).get("prioridad"), "esperado": expected,
        "estado": case_state(run_result),
        "resultado": (run_result or {}).get("resultado"), "obtenido": (run_result or {}).get("obtenido"),
        "regla_obtenida": (run_result or {}).get("regla_obtenida"), "datos": (scen or {}).get("datos") or (scen or {}).get("nota") or "",
        "descripcion": (derived_case or {}).get("descripcion") or "", "tecnico": (derived_case or {}).get("precondicion") or "",
        "efecto_bd": (derived_case or {}).get("efecto_en_bd") or [], "mensaje": (run_result or {}).get("mensaje") or "",
        "comprobar": [{"campo": c["campo"], "esperado": c["esperado"]} for c in (run_result or {}).get("comprobaciones", [])],
        "sql": sql, "solicitud": str(entry["P_NMRO_SLCTUD"]) if entry.get("P_NMRO_SLCTUD") else None,
        "consultas": [],
    }


def case_state(run_result: dict | None) -> str:
    """Estado del caso en la guía: `ejecutado` solo si se corrió y dio lo esperado; `falla` si se corrió y no."""
    if not run_result:
        return "plantilla"
    return "ejecutado" if run_result.get("resultado") == "OK" else "falla"


def build_rules(rules: list[dict], titles: dict, cases: list[dict], procs: dict) -> list[dict]:
    """Reglas aplicables con su titulo, procedimientos, operaciones y casos."""
    cases_by_rule: dict[str, list[dict]] = {}
    for case in cases:
        cases_by_rule.setdefault(case["regla"], []).append(case)
    procs_by_rule: dict[str, list[str]] = {}
    for proc in procs.values():
        for rn in proc["reglas"]:
            procs_by_rule.setdefault(rn, []).append(proc["nombre"])
    out = []
    for rule in (r for r in rules if r.get("aplica_a_paquete")):
        rn = rule_key(rule)
        mine = cases_by_rule.get(rn, [])
        verified = any(c["estado"] == "ejecutado" for c in mine)
        out.append({
            "rn": rn, "id": rule["id"], "titulo": titles.get(rn) or titles.get(rule["id"]) or short_text(rule["descripcion"], 110), "tipo": rule.get("tipo"),
            "modo": rule.get("modo_aplicacion"), "descripcion": rule["descripcion"], "regla_api": rule.get("regla_api") or "",
            "mensaje": rule.get("mensaje") or "", "tablas": rule.get("tablas") or [], "origen": rule.get("origen") or "",
            "condicion": rule.get("condicion") or "", "procedimientos": procs_by_rule.get(rn, []),
            "casos": [c["id"] for c in mine], "estado": "verificada" if verified else ("con_caso" if mine else "sin_caso"),
        })
    return out


def build_procs(design: dict, cases: list[dict]) -> list[dict]:
    """Procedimientos del diseno con quien los llama, las operaciones que los alcanzan y sus casos."""
    procs = {p["nombre"]: p for p in design["procedimientos"]}
    callers: dict[str, list[str]] = {}
    for proc in procs.values():
        for callee in proc["llama_a"]:
            callers.setdefault(callee, []).append(proc["nombre"])
    ops_of: dict[str, list[str]] = {}
    for op in PRIVATE_CORE:
        for name in reachable(procs, op, set()):
            ops_of.setdefault(name, []).append(op)
    cases_by_rule: dict[str, list[str]] = {}
    for case in cases:
        cases_by_rule.setdefault(case["regla"], []).append(case["id"])
    out = []
    for proc in procs.values():
        case_ids = sorted({cid for rn in proc["reglas"] for cid in cases_by_rule.get(rn, [])})
        out.append({**{k: proc[k] for k in ("nombre", "tipo", "visibilidad", "descripcion", "parametros", "reglas", "llama_a")},
                    "llamado_por": sorted(callers.get(proc["nombre"], [])), "operaciones": ops_of.get(proc["nombre"], []),
                    "casos": case_ids})
    return out


def build_operations(design: dict, procs: list[dict], rules: list[dict], cases: list[dict]) -> list[dict]:
    """Las cuatro operaciones publicas con su alcance."""
    by_name = {p["nombre"]: p for p in procs}
    rn_by_proc = {p["nombre"]: p["reglas"] for p in procs}
    out = []
    for op in PRIVATE_CORE:
        reach = reachable({p["nombre"]: p for p in procs}, op, set())
        rule_set = sorted({rn for name in reach for rn in rn_by_proc[name]})
        mine = [c["id"] for c in cases if op in c["operaciones"]]
        out.append({"nombre": op, "descripcion": by_name[op]["descripcion"], "parametros": by_name[op]["parametros"],
                    "nivel": OPERATION_LEVEL[op], "procedimientos": len(reach), "reglas": rule_set, "casos": mine})
    return out


def build_codes(design: dict, cases: list[dict]) -> list[dict]:
    """Codigos de resultado con los casos que los esperan."""
    by_code: dict[int, list[str]] = {}
    for case in cases:
        by_code.setdefault(case["esperado"].get("codigo"), []).append(case["id"])
    return [{**c, "casos": by_code.get(c["codigo"], [])} for c in design["codigos"]]


def build_payload(run: Path) -> dict:
    """Todos los datos de la guia."""
    design = load_json(run / "design.json")
    rules_raw = load_json(run / "rules.json")
    titles = load_json(run / "reglas_titulos.json")
    cases = build_cases(run, design, titles, {r["id"]: r for r in rules_raw})
    procs = build_procs(design, cases)
    rules = build_rules(rules_raw, titles, cases, {p["nombre"]: p for p in procs})
    prelude, trace_blocks = split_sql_blocks(run / "PRUEBAS_SQL_TRAZA.sql")
    commit_prelude, commit_blocks = split_sql_blocks(run / "PRUEBAS_SQL_COMMIT.sql")
    tables = table_columns(run)
    add_queries(cases, tables)
    classification_file = run / "classification.json"
    discarded = 0
    if classification_file.exists():
        classification = load_json(classification_file)
        discarded = sum(not item.get("aplica_a_paquete", True) for item in classification)
    payload = {
        "generado": date.today().isoformat(), "corrida": run.name, "forma": "IRGSTROSNSTROS", "paquete": "PKG_RGSTRO_SNSTROS",
        "perfil": "interno", "logo": load_logo(), "propietario": OWNER, "limite_filas": ROWLIMIT,
        "entrada": design["entrada"], "operaciones": build_operations(design, procs, rules, cases), "procedimientos": procs,
        "reglas": rules, "casos": cases, "codigos": build_codes(design, cases),
        "migracion": {"reglas_descartadas": discarded},
        "salidas": build_output_types(design), "preguntas": build_questions(run),
        "diccionario": [{"tabla": t, "columnas": cols, "clave": key_column(cols)} for t, cols in sorted(tables.items())],
        "referencia": {"traza": {"intro": prelude, "bloques": trace_blocks}, "commit": {"intro": commit_prelude, "bloques": commit_blocks}},
    }
    payload["tecnico"] = build_technical(run, payload)
    return payload


def mask_payload(run: Path, payload: dict) -> dict:
    """Version compartible: tokens en vez de numeros de solicitud y alias en vez de nombres internos.

    El mapa token -> valor real se guarda en guia_qa/privado/ (fuera de git) para quien deba revertirlo.
    """
    private = run / "guia_qa" / "privado"
    masker = Masker(load_key(private), sensitive_values(run))
    masked = masker.apply(payload)
    masked["perfil"] = "compartible"
    (private / "mapa_tokens.json").write_text(json.dumps(masker.map, indent=1), encoding="utf-8")
    return masked


def table_columns(run: Path) -> dict[str, list[str]]:
    """Columnas de cada tabla del diccionario de la corrida (sin la marca ! de NOT NULL)."""
    path = run / "db_dictionary.json"
    if not path.exists():
        return {}
    tables = load_json(path)["tablas"]
    return {name: [c.rstrip("!") for c in cols.split(",") if c] for name, cols in tables.items()}


def key_column(columns: list[str]) -> str | None:
    """Columna que guarda el numero de solicitud, si la tabla la tiene."""
    return next((c for c in columns if "NMRO_SLCTUD" in c), None)


def select_sql(table: str, column: str, value: str) -> str:
    """SELECT de solo lectura acotado a ROWLIMIT filas."""
    return f"SELECT *\n  FROM {OWNER}.{table}\n WHERE {column} = {value}\n   AND ROWNUM <= {ROWLIMIT};"


def add_queries(cases: list[dict], tables: dict[str, list[str]]) -> None:
    """Agrega a cada caso consultas SELECT para que QA revise los datos de la solicitud por su cuenta."""
    fallback = ("ARRNDTRIOS", "DDAS_VGNTES_ARRNDMNTOS", "DDAS_PLZAS")
    for case in cases:
        value = case["solicitud"] or "&SOLICITUD"
        candidates = list(dict.fromkeys([*case["efecto_bd"], *fallback]))
        names = [n for n in candidates if key_column(tables.get(n, []))][:4]
        for name in names:
            column = key_column(tables[name])
            sql = select_sql(name, column, value)
            if not case["solicitud"]:
                sql = "SET DEFINE ON\n-- El cliente SQL te pedira el numero de solicitud (&SOLICITUD)\n" + sql
            case["consultas"].append({"tabla": name, "titulo": f"Datos en {name}", "sql": sql})


def build_questions(run: Path) -> list[dict]:
    """Preguntas abiertas de negocio y arquitectura de la corrida."""
    path = run / "preguntas_negocio.json"
    if not path.exists():
        return []
    keys = ("id", "ref", "tipo", "titulo", "pregunta", "propuesta", "reglas", "responsable", "prioridad", "estado", "respuesta")
    return [{k: q.get(k, "") for k in keys} for q in load_json(path)["preguntas"]]


def build_output_types(design: dict) -> dict[str, dict]:
    """Records de salida que interesan al probador, por nombre."""
    wanted = ("T_RESULTADO", "T_SALIDA_REGISTRO", "T_CONSULTA_SOLICITUD")
    return {t["nombre"]: {"descripcion": t.get("descripcion", ""), "campos": t.get("campos", [])} for t in design["tipos"] if t["nombre"] in wanted}


def build_technical(run: Path, payload: dict) -> dict:
    """Datos de seguimiento integral. No incluye servidor, base ni credenciales."""
    compiled = load_json(run / "compilacion.json") if (run / "compilacion.json").exists() else {}
    states = {k: {"estado": v.get("estado"), "ddl": v.get("ddl")} for k, v in compiled.get("estado_actual", {}).items()}
    executed = [c for c in payload["casos"] if c["estado"] != "plantilla"]
    gates = {g: (run / f"{g}.approved.json").exists() for g in ("gate1", "gate2")}
    digest = hashlib.sha256(json.dumps(payload["casos"], sort_keys=True, ensure_ascii=False).encode()).hexdigest()[:12]
    return {"ambiente": "DEV", "compilacion": states, "gates": gates, "huella_casos": digest,
            "casos_total": len(payload["casos"]), "casos_ejecutados": len(executed),
            "casos_con_falla": sum(c["estado"] == "falla" for c in payload["casos"]),
            "esquemas": {"guia": 2}}


def load_logo() -> str | None:
    """Logo institucional como data URI, si el archivo esta en tools/guia_qa/logo.png."""
    if not LOGO_FILE.exists():
        return None
    return "data:image/png;base64," + base64.b64encode(LOGO_FILE.read_bytes()).decode()


def load_key(private: Path) -> bytes:
    """Clave HMAC: variable GUIA_QA_CLAVE o archivo local privado (se crea una vez)."""
    env = os.environ.get("GUIA_QA_CLAVE")
    if env:
        return env.encode()
    private.mkdir(parents=True, exist_ok=True)
    key_file = private / "clave.txt"
    if not key_file.exists():
        key_file.write_text(secrets.token_hex(32), encoding="utf-8")
    return key_file.read_text(encoding="utf-8").strip().encode()


class Masker:
    """Reemplaza numeros de solicitud y siniestro por tokens estables (HMAC) y oculta nombres internos."""

    def __init__(self, key: bytes, values: dict[str, str]) -> None:
        self.key, self.values, self.map = key, values, {}
        alternatives = "|".join(re.escape(v) for v in sorted(values, key=len, reverse=True))
        self.known = re.compile(rf"(?<![\d.])(?:{alternatives})(?!\d)") if values else None
        self.generic = re.compile(r"(?i)(solicitud(?:es)?\s+(?:n[uú]mero\s+)?)(\d{5,})")
        self.insured = re.compile(r"(?i)(asegurado\s+)[\d.]{5,}")
        self.infra = ((re.compile(r"\b[A-Z][A-Z0-9_]*\.WORLD\b"), "ENLACE_BD"), (re.compile(r"\b\d{1,3}(?:\.\d{1,3}){3}\b"), "HOST"))

    def token(self, value: str, prefix: str) -> str:
        """Token determinista: el mismo numero da siempre el mismo token."""
        tok = f"{prefix}-" + hmac.new(self.key, value.encode(), hashlib.sha256).hexdigest()[:6].upper()
        self.map[tok] = value
        return tok

    def text(self, value: str) -> str:
        """Enmascara un texto."""
        if self.known:
            value = self.known.sub(lambda m: self.token(m.group(0), self.values[m.group(0)]), value)
        value = self.generic.sub(lambda m: m.group(1) + self.token(m.group(2), "SOL"), value)
        value = self.insured.sub(lambda m: m.group(1) + "***", value)
        for pattern, alias in self.infra:
            value = pattern.sub(alias, value)
        for real, alias in ALIASES:
            value = value.replace(real, alias)
        return value

    def apply(self, node: object) -> object:
        """Recorre el payload y enmascara cada texto y cada entero sensible."""
        if isinstance(node, str):
            return self.text(node)
        if isinstance(node, bool):
            return node
        if isinstance(node, int) and str(node) in self.values:
            return self.token(str(node), self.values[str(node)])
        if isinstance(node, list):
            return [self.apply(x) for x in node]
        if isinstance(node, dict):
            return {k: self.apply(v) for k, v in node.items()}
        return node


def sensitive_values(run: Path) -> dict[str, str]:
    """Numeros de solicitud y siniestro usados por el escenario, con el prefijo de su token."""
    scenario = load_json(run / "escenario_pruebas.json")
    found: dict[str, str] = {}
    for entry in [scenario["entrada"], *(c.get("entrada", {}) for c in scenario["casos"])]:
        for field, prefix in SENSITIVE_FIELDS.items():
            if entry.get(field) and len(str(entry[field])) >= 5:  # evita enmascarar valores triviales como 1
                found[str(entry[field])] = prefix
    return found


def load_style() -> str:
    """CSS corporativo de la skill estilo-bolivar-html (sin el de markdown, que esta guia no usa)."""
    return "\n".join((STYLE_DIR / name).read_text(encoding="utf-8") for name in STYLE_FILES)


def embed(payload: dict, apps_script: bool) -> str:
    """JSON listo para ir dentro de <script>; escapa `</` y, para Apps Script, `<?` (inicio de scriptlet)."""
    text = json.dumps(payload, ensure_ascii=False).replace("</", "<\\/")
    return text.replace("<?", "\\u003c?") if apps_script else text


def write_outputs(run: Path, payload: dict, folder: str = "guia_qa") -> list[Path]:
    """Escribe el HTML autonomo, el JSON, la carpeta de Apps Script y la guia de despliegue."""
    out = run / folder
    (out / "appsscript").mkdir(parents=True, exist_ok=True)
    if DEPLOY_DOC.exists():
        shutil.copyfile(DEPLOY_DOC, out / "DESPLIEGUE.md")
    template = TEMPLATE.read_text(encoding="utf-8").replace("__ESTILO__", load_style())
    if "<?" in template:
        raise ValueError("La plantilla no puede contener '<?': Apps Script lo toma como scriptlet")
    standalone = out / "GUIA_QA.html"
    standalone.write_text(template.replace("__DATOS__", f'<script id="data" type="application/json">{embed(payload, False)}</script>'),
                          encoding="utf-8")
    (out / "GUIA_QA.json").write_text(json.dumps(payload, ensure_ascii=False, indent=1), encoding="utf-8")
    index = out / "appsscript" / "Index.html"
    index.write_text(template.replace("__DATOS__", "<?!= include('Datos'); ?>"), encoding="utf-8")
    data_file = out / "appsscript" / "Datos.html"
    data_file.write_text(f'<script id="data" type="application/json">{embed(payload, True)}</script>', encoding="utf-8")
    code = out / "appsscript" / "Code.gs"
    code.write_text(APPS_SCRIPT_CODE.read_text(encoding="utf-8"), encoding="utf-8")
    manifest = out / "appsscript" / "appsscript.json"
    manifest.write_text(json.dumps({"timeZone": "America/Bogota", "exceptionLogging": "STACKDRIVER", "runtimeVersion": "V8",
                                    "webapp": {"executeAs": "USER_ACCESSING", "access": "DOMAIN"}}, indent=2), encoding="utf-8")
    return [standalone, index, data_file, code, manifest]


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--perfil", choices=("interno", "compartible"), default="interno",
                        help="compartible: tokens en lugar de solicitudes y alias en lugar de paquete/forma/esquema (carpeta guia_qa_compartible)")
    args = parser.parse_args()
    run = ROOT / "runs" / args.corrida
    payload = build_payload(run)
    if args.perfil == "compartible":
        files = write_outputs(run, mask_payload(run, payload), "guia_qa_compartible")
    else:
        files = write_outputs(run, payload)
    states = {}
    for case in payload["casos"]:
        states[case["estado"]] = states.get(case["estado"], 0) + 1
    print(f"[guia_qa] {len(payload['procedimientos'])} procedimientos, {len(payload['reglas'])} reglas, {len(payload['casos'])} casos {states}")
    for path in files:
        print(f"[guia_qa] {path.relative_to(ROOT)} ({path.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
