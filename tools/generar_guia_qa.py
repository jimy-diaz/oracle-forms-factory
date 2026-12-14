"""Genera la guia QA de una forma: un HTML autonomo y los archivos para publicarla en Google Apps Script.

La guia muestra todos los paquetes de la forma (hoy PKG_RGSTRO_SNSTROS y PKG_LQDCN_SNSTROS) con un selector de paquete.
Solo muestra fragmentos PL/SQL de referencia; nunca ejecuta nada ni se conecta a la base.
Todo sale de los artefactos de cada corrida (design, rules, casos, escenario y pruebas ejecutadas), sin LLM.
Lo que no sale de los artefactos (nivel de cada operacion, campos obligatorios, avisos) esta en tools/guia_qa_paquetes.py.

Uso:
    python -X utf8 tools/generar_guia_qa.py [--corrida IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS]

La guia se escribe en la carpeta de la corrida indicada (por defecto la principal, la de registro).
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
sys.path.insert(0, str(Path(__file__).resolve().parent))

from guia_qa_paquetes import CORRIDA_PRINCIPAL, EXPLICACION_FORMA, FORMA, PAQUETES  # noqa: E402

DEFAULT_RUN = CORRIDA_PRINCIPAL
STYLE_DIR = ROOT / ".kiro" / "skills" / "estilo-bolivar-html" / "assets"
STYLE_FILES = ("fuentes.css", "tokens.css", "componentes.css", "tablero.css")
TEMPLATE = ROOT / "tools" / "guia_qa" / "plantilla.html"
APPS_SCRIPT_CODE = ROOT / "tools" / "guia_qa" / "Code.gs"
LOGO_FILE = ROOT / "tools" / "guia_qa" / "logo.png"
DEPLOY_DOC = ROOT / "tools" / "guia_qa" / "DESPLIEGUE.md"
OWNER = "ADMSISA"
QA_USER = "QA_EXITO_CTRL"
SENSITIVE_FIELDS = {"P_NMRO_SLCTUD": "SOL", "P_NMRO_SNSTRO": "SNS"}
ALIASES = (("IRGSTROSNSTROS", "FORMA_ORIGEN"), *((c["paquete"], c["alias"]) for c in PAQUETES), (OWNER, "ESQUEMA_DEV"))
ROWLIMIT = 50
CASE_ID_RULE = re.compile(r"^TC-(RN-.+?)-\d+(?:-C\d+)?$")
PARAM = re.compile(r"^(\w+)\s+(IN OUT|IN|OUT)\s+(\w+)")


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


def parse_params(parameters: list[str]) -> list[tuple[str, str, str]]:
    """Separa los parametros de una firma del diseño ('P_X IN TIPO [DEFAULT ...]') en (nombre, modo, tipo)."""
    parsed = []
    for text in parameters:
        match = PARAM.match(text.strip())
        if not match:
            raise ValueError(f"Parametro con formato no reconocido: {text!r}")
        parsed.append(match.groups())
    return parsed


def call_lines(cfg: dict, operation: str, parameters: list[str]) -> tuple[list[str], list[str]]:
    """Declaraciones y llamada de la operacion publica, siempre con P_CONFIRMAR => FALSE.

    Los argumentos siguen el orden de la firma del diseño: P_ENTRADA es V_ENT, P_RESULTADO es V_RES y cualquier otra
    salida es una variable V_<tres letras> del tipo declarado (V_CON, V_SAL).
    """
    pkg = f"{OWNER}.{cfg['paquete']}"
    declarations, arguments = [], []
    for name, mode, type_name in parse_params(parameters):
        if name == "P_ENTRADA":
            arguments.append("V_ENT")
        elif name == "P_CONFIRMAR":
            arguments.append("FALSE")
        elif name == "P_RESULTADO":
            arguments.append("V_RES")
        else:
            variable = "V_" + name[2:5]
            declarations.append(f"  {variable} {pkg}.{type_name};")
            arguments.append(variable)
    return declarations, [f"  {pkg}.{operation}({', '.join(arguments)});"]


def result_lines(cfg: dict, operation: str) -> list[str]:
    """Impresion del resultado; algunas operaciones agregan datos de su salida (ver imprime_* en la configuracion)."""
    lines = ["  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA",
             "                       || ' mensaje=' || V_RES.MENSAJE);"]
    if operation in cfg["imprime_resultado"]:
        lines.insert(1, cfg["imprime_resultado"][operation])
    return lines + list(cfg["imprime_extra"].get(operation, ()))


def build_case_sql(cfg: dict, operation: str, parameters: list[str], entry: dict, concepts: list[dict], expected: dict,
                   types: dict[str, str], order: list[str], is_template: bool) -> str:
    """Bloque PL/SQL de un caso. Con is_template deja los valores por definir marcados con COMPLETAR.

    Args:
        cfg: configuracion del paquete (guia_qa_paquetes).
        operation: operacion publica que ejecuta.
        parameters: firma de la operacion segun design.json.
        entry: campos de T_ENTRADA ya combinados (None = omitido a proposito).
        concepts: conceptos digitados, si el caso los usa.
        expected: codigo y constante esperados.
        types: tipo declarado de cada campo de entrada.
        order: orden de campos de design.json.
        is_template: True cuando el caso aun no tiene datos reales.
    Returns:
        Texto del bloque, terminado en ROLLBACK.
    """
    decl, call = call_lines(cfg, operation, parameters)
    body = [f"  V_ENT.P_USUARIO := '{QA_USER}';"]
    fields = cfg["operaciones"][operation]["plantilla"] if is_template else tuple(k for k in order if k in entry)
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
    lines = ["SET SERVEROUTPUT ON SIZE UNLIMITED", "DECLARE", f"  V_ENT {OWNER}.{cfg['paquete']}.T_ENTRADA;",
             f"  V_RES {OWNER}.{cfg['paquete']}.T_RESULTADO;", *decl, "BEGIN", *body, *call, *result_lines(cfg, operation),
             f"  -- ESPERADO: {expected_text}", "  ROLLBACK;", "END;", "/"]
    return "\n".join(lines)


def split_sql_blocks(path: Path) -> tuple[str, list[dict]]:
    """Separa un archivo de pruebas en el comentario inicial y sus bloques numerados.

    Args:
        path: PRUEBAS_SQL_TRAZA.sql o PRUEBAS_SQL_COMMIT.sql.
    Returns:
        (comentario inicial sin lineas de herramientas internas, lista de bloques con titulo, operacion, notas y sql).
    """
    if not path.exists():
        return "", []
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


def read_only_scenario(scenario: dict, operation: str | None, run_result: dict | None) -> dict | None:
    """Caso de una operacion de solo lectura que se corrio con el escenario base del archivo (sin lista `casos`).

    El escenario base (`entrada`) es el dato real con que se ejecuto esa operacion, y solo se usa si la operacion figura en
    `operaciones_solo_lectura` y existe su resultado en pruebas_ejecutadas.json. Si no, el caso sigue siendo plantilla.
    """
    if not run_result or operation not in scenario.get("operaciones_solo_lectura", []):
        return None
    info = scenario.get("datos") or {}
    parts = [f"{label} {info[key]}" for label, key in (("ramo", "ramo"), ("amparo", "amparo"), ("mora", "mora")) if info.get(key)]
    if info.get("concepto"):
        parts.append("concepto " + str(info["concepto"]))
    return {"entrada": {}, "datos": "Solicitud real de DEV: " + ", ".join(parts) if parts else ""}


def build_cases(cfg: dict, run: Path, design: dict, titles: dict, rules_by_id: dict) -> list[dict]:
    """Une los casos derivados con los ejecutados y genera el bloque de cada uno."""
    derived = {c["id"]: c for c in load_json(run / "casos_prueba.json")["casos"]}
    scenario = load_json(run / "escenario_pruebas.json")
    executed = {c["caso"]: c for c in load_json(run / "pruebas_ejecutadas.json")}
    scenario_cases = {c["id"]: c for c in scenario.get("casos", [])}
    signatures = {p["nombre"]: p["parametros"] for p in design["procedimientos"]}
    types = {e["nombre"]: e["tipo"] for e in design["entrada"]}
    order = [e["nombre"] for e in design["entrada"]]
    cases = []
    for case_id in list(derived) + [i for i in scenario_cases if i not in derived]:
        cases.append(_build_case(cfg, case_id, derived.get(case_id), scenario_cases.get(case_id), executed.get(case_id),
                                 scenario, signatures, types, order, titles, derived))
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


def _build_case(cfg: dict, case_id: str, derived_case: dict | None, scen: dict | None, run_result: dict | None, scenario: dict,
                signatures: dict, types: dict, order: list, titles: dict, derived: dict) -> dict:
    """Ficha de un caso para la guia."""
    base_entry = scenario["entrada"]
    rule = case_rule(case_id, derived) or (scen or {}).get("regla")
    catalog = (derived_case or {}).get("regla_catalogo")
    ops = (derived_case or {}).get("operaciones") or ([run_result["operacion"]] if run_result else [])
    preferred = cfg["op_preferida"]
    operation = preferred if preferred and preferred in ops else (ops[0] if ops else None)
    scen = scen or read_only_scenario(scenario, operation, run_result)
    expected = (derived_case or {}).get("esperado") or (scen or {}).get("esperado") or {}
    if run_result and not expected.get("codigo") and expected.get("codigo") != 0:
        expected = {"codigo": run_result["esperado"], "constante": run_result.get("constante")}
    if run_result:
        expected = {"codigo": run_result["esperado"], "constante": run_result.get("constante")}
    entry = {**base_entry, **(scen or {}).get("entrada", {})} if scen else {}
    sql = (build_case_sql(cfg, operation, signatures[operation], entry, (scen or {}).get("conceptos", []), expected, types, order,
                          scen is None) if operation else "")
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


def check_config(cfg: dict, design: dict) -> None:
    """Falla si la configuracion del paquete no coincide con su diseño (operaciones, campos y tipos de salida).

    Evita publicar una guia con campos obligatorios o salidas que el paquete no tiene.
    """
    public = [p["nombre"] for p in design["procedimientos"] if p["visibilidad"] == "publico"]
    if sorted(public) != sorted(cfg["operaciones"]):
        raise ValueError(f"{cfg['paquete']}: operaciones publicas del diseno {sorted(public)} distintas de la configuracion "
                         f"{sorted(cfg['operaciones'])}")
    fields = {e["nombre"] for e in design["entrada"]}
    for name, op in cfg["operaciones"].items():
        unknown = (set(op["requiere"]) | set(op["plantilla"])) - fields
        if unknown:
            raise ValueError(f"{cfg['paquete']}.{name}: campos que no existen en T_ENTRADA: {sorted(unknown)}")


def build_procs(cfg: dict, design: dict, cases: list[dict]) -> list[dict]:
    """Procedimientos del diseno con quien los llama, las operaciones que los alcanzan y sus casos."""
    procs = {p["nombre"]: p for p in design["procedimientos"]}
    callers: dict[str, list[str]] = {}
    for proc in procs.values():
        for callee in proc["llama_a"]:
            callers.setdefault(callee, []).append(proc["nombre"])
    ops_of: dict[str, list[str]] = {}
    for op in cfg["operaciones"]:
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


def build_operations(cfg: dict, procs: list[dict], cases: list[dict]) -> list[dict]:
    """Las operaciones publicas del paquete con su alcance, nivel de riesgo, campos obligatorios, salidas y avisos."""
    by_name = {p["nombre"]: p for p in procs}
    rn_by_proc = {p["nombre"]: p["reglas"] for p in procs}
    out = []
    for op, meta in cfg["operaciones"].items():
        reach = reachable({p["nombre"]: p for p in procs}, op, set())
        rule_set = sorted({rn for name in reach for rn in rn_by_proc[name]})
        mine = [c["id"] for c in cases if op in c["operaciones"]]
        out.append({"nombre": op, "descripcion": by_name[op]["descripcion"], "parametros": by_name[op]["parametros"],
                    "nivel": meta["nivel"], "corto": meta["corto"], "requiere": list(meta["requiere"]), "salidas": list(meta["salidas"]),
                    "avisos": [{"tipo": kind, "texto": text} for kind, text in meta["avisos"]],
                    "procedimientos": len(reach), "reglas": rule_set, "casos": mine})
    return out


def build_codes(design: dict, cases: list[dict]) -> list[dict]:
    """Codigos de resultado con los casos que los esperan."""
    by_code: dict[int, list[str]] = {}
    for case in cases:
        by_code.setdefault(case["esperado"].get("codigo"), []).append(case["id"])
    return [{**c, "casos": by_code.get(c["codigo"], [])} for c in design["codigos"]]


def build_payload(cfg: dict, run: Path) -> dict:
    """Datos de un paquete de la guia (la parte comun de la forma va en build_bundle)."""
    design = load_json(run / "design.json")
    check_config(cfg, design)
    rules_raw = load_json(run / "rules.json")
    titles = load_json(run / "reglas_titulos.json")
    cases = build_cases(cfg, run, design, titles, {r["id"]: r for r in rules_raw})
    procs = build_procs(cfg, design, cases)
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
        "corrida_origen": run.name, "paquete": cfg["paquete"], "etiqueta": cfg["etiqueta"], "titulo": cfg["titulo"],
        "funcionalidades": cfg["funcionalidades"], "rol": cfg["rol"],
        "entrada": design["entrada"], "operaciones": build_operations(cfg, procs, cases), "procedimientos": procs,
        "reglas": rules, "casos": cases, "codigos": build_codes(design, cases),
        "migracion": {"reglas_descartadas": discarded},
        "salidas": build_output_types(cfg, run, design), "preguntas": build_questions(run),
        "diccionario": [{"tabla": t, "columnas": cols, "clave": key_column(cols)} for t, cols in sorted(tables.items())],
        "referencia": {"traza": {"intro": prelude, "bloques": trace_blocks}, "commit": {"intro": commit_prelude, "bloques": commit_blocks}},
        "lectura": [{"linea": line, "significado": meaning} for line, meaning in cfg["lectura"]],
        "datos_notas": list(cfg["datos_notas"]), "cuidados": list(cfg["cuidados"]),
    }
    payload["tecnico"] = build_technical(run, payload)
    return payload


def build_bundle() -> dict:
    """Guia de la forma: datos comunes y un bloque de datos por paquete, en el orden de la configuracion."""
    packages = [build_payload(cfg, ROOT / "runs" / cfg["corrida"]) for cfg in PAQUETES]
    common = {"generado": date.today().isoformat(), "forma": FORMA, "corrida": CORRIDA_PRINCIPAL, "perfil": "interno",
              "logo": load_logo(), "propietario": OWNER, "limite_filas": ROWLIMIT, "explicacion": EXPLICACION_FORMA}
    return {"comun": common, "paquetes": packages}


def mask_payload(run: Path, bundle: dict) -> dict:
    """Version compartible: tokens en vez de numeros de solicitud y alias en vez de nombres internos.

    El mapa token -> valor real se guarda en guia_qa/privado/ de la corrida principal (fuera de git) para quien deba revertirlo.
    """
    private = run / "guia_qa" / "privado"
    values: dict[str, str] = {}
    for cfg in PAQUETES:
        values.update(sensitive_values(ROOT / "runs" / cfg["corrida"]))
    masker = Masker(load_key(private), values)
    masked = masker.apply(bundle)
    masked["comun"]["perfil"] = "compartible"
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


def parse_spec_record(spec: str, name: str) -> dict | None:
    """Record `name` de una especificacion de paquete (.pks): su comentario y sus campos (nombre y tipo).

    Se usa cuando design.json no trae la seccion `tipos` (el paquete de liquidacion no la tiene).
    """
    match = re.search(rf"(?:/\*\s*(?P<doc>(?:(?!\*/).)*?)\s*\*/\s*)?TYPE\s+{name}\s+IS\s+RECORD\s*\((?P<body>.*?)\n\s*\);", spec, re.S | re.I)
    if not match:
        return None
    fields = []
    for line in match.group("body").splitlines():
        code = line.split("--", 1)[0].strip().rstrip(",")
        parts = re.match(r"(\w+)\s+(.+?)(?:\s*:=.*)?$", code)
        if parts:
            fields.append({"nombre": parts.group(1), "tipo": parts.group(2).strip()})
    return {"descripcion": " ".join((match.group("doc") or "").split()), "campos": fields}


def build_output_types(cfg: dict, run: Path, design: dict) -> dict[str, dict]:
    """Records de salida que interesan al probador, por nombre (del diseño y, si faltan, de la especificacion compilada)."""
    wanted = cfg["tipos_salida"]
    found = {t["nombre"]: {"descripcion": t.get("descripcion", ""), "campos": t.get("campos", [])}
             for t in design.get("tipos", []) if t["nombre"] in wanted}
    spec_file = run / "output" / f"{cfg['paquete']}.pks"
    if spec_file.exists():
        spec = spec_file.read_text(encoding="utf-8")
        for name in wanted:
            record = None if name in found else parse_spec_record(spec, name)
            if record:
                found[name] = record
    missing = [name for name in wanted if name not in found]
    if missing:
        raise ValueError(f"{cfg['paquete']}: no se encontro la definicion de {missing} en design.json ni en la especificacion")
    return found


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
        if isinstance(node, (list, tuple)):
            return [self.apply(x) for x in node]
        if isinstance(node, dict):
            return {k: self.apply(v) for k, v in node.items()}
        return node


def sensitive_values(run: Path) -> dict[str, str]:
    """Numeros de solicitud y siniestro del escenario y de la cabecera de las pruebas, con el prefijo de su token."""
    scenario = load_json(run / "escenario_pruebas.json")
    found: dict[str, str] = {}
    for entry in [scenario["entrada"], *(c.get("entrada", {}) for c in scenario.get("casos", []))]:
        for field, prefix in SENSITIVE_FIELDS.items():
            if entry.get(field) and len(str(entry[field])) >= 5:  # evita enmascarar valores triviales como 1
                found[str(entry[field])] = prefix
    trace_file = run / "PRUEBAS_SQL_TRAZA.sql"
    if trace_file.exists():  # la cabecera lista pares "solicitud / siniestro" reales, uno por linea
        for request, claim in re.findall(r"^\s*(\d{6,})\s*/\s*(\d{6,})\b", trace_file.read_text(encoding="utf-8"), re.M):
            found[request], found[claim] = "SOL", "SNS"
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
    parser.add_argument("--corrida", default=DEFAULT_RUN, help="corrida donde se escribe la guia (la de la forma completa)")
    parser.add_argument("--perfil", choices=("interno", "compartible"), default="interno",
                        help="compartible: tokens en lugar de solicitudes y alias en lugar de paquete/forma/esquema (carpeta guia_qa_compartible)")
    args = parser.parse_args()
    if args.corrida not in {cfg["corrida"] for cfg in PAQUETES}:
        parser.error(f"La corrida {args.corrida} no figura en tools/guia_qa_paquetes.py")
    run = ROOT / "runs" / args.corrida
    bundle = build_bundle()
    if args.perfil == "compartible":
        files = write_outputs(run, mask_payload(run, bundle), "guia_qa_compartible")
    else:
        files = write_outputs(run, bundle)
    for payload in bundle["paquetes"]:
        states = {}
        for case in payload["casos"]:
            states[case["estado"]] = states.get(case["estado"], 0) + 1
        print(f"[guia_qa] {payload['paquete']}: {len(payload['procedimientos'])} procedimientos, {len(payload['reglas'])} reglas, "
              f"{len(payload['casos'])} casos {states}")
    for path in files:
        print(f"[guia_qa] {path.relative_to(ROOT)} ({path.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
