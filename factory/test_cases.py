"""Fase pruebas: casos de prueba derivados de las reglas aprobadas y del diseño (sin LLM).

Une `rules.json` (qué debe cumplirse), `design.json` (qué procedimiento implementa cada regla, qué código de
resultado devuelve y cuál operación pública la alcanza) y produce:

- `casos_prueba.json` y `CASOS_PRUEBA.md`: un caso por (regla, código de resultado) y un caso de camino feliz por
  operación pública. Cada caso trae operación, precondición (la condición de la regla), resultado esperado y prioridad.
- `output/pruebas/<PAQUETE>_TEST.pks` y `.pkb`: esqueleto utPLSQL con un `--%test` por caso. Los datos de arranque
  (solicitud, póliza, amparo) dependen del ambiente de desarrollo, así que cada prueba nace `--%disabled` hasta que
  alguien complete el escenario; no se generan pruebas verdes sin datos.
"""
import json
import re
from collections import defaultdict
from datetime import date
from pathlib import Path

from factory.config import RunParams
from factory.test_scenario import call_declaration, entrada_assignments, is_enabled, load_scenario

CASES_FILE = "casos_prueba.json"
CASES_DOC = "CASOS_PRUEBA.md"
ADJUSTMENTS_FILE = "ajustes_catalogo.json"
TESTS_DIR = "pruebas"
HIGH_PRIORITY_TYPES = frozenset({"persistencia", "calculo", "integracion", "seguridad"})
IDENT_RE = re.compile(r"[^A-Za-z0-9_]")


def _load(run_dir: Path, name: str) -> object:
    """Lee un JSON de la corrida."""
    return json.loads((run_dir / name).read_text(encoding="utf-8"))


def reachable_procedures(procedures: list[dict]) -> dict[str, set[str]]:
    """Procedimientos alcanzables (incluido él mismo) desde cada operación pública, siguiendo `llama_a`.

    Args:
        procedures: `procedimientos` de design.json.

    Returns:
        Operación pública -> conjunto de nombres de procedimiento.
    """
    calls = {p["nombre"]: p.get("llama_a") or [] for p in procedures}
    result: dict[str, set[str]] = {}
    for proc in procedures:
        if proc["visibilidad"] == "privado":
            continue
        seen: set[str] = set()
        pending = [proc["nombre"]]
        while pending:
            name = pending.pop()
            if name not in seen:
                seen.add(name)
                pending.extend(calls.get(name, []))
        result[proc["nombre"]] = seen
    return result


def operations_by_rule(procedures: list[dict]) -> dict[str, list[str]]:
    """Operaciones públicas desde las que se ejecuta cada regla (por el procedimiento que la implementa)."""
    reach = reachable_procedures(procedures)
    implementers: dict[str, set[str]] = defaultdict(set)
    for proc in procedures:
        for rule in proc.get("reglas") or []:
            implementers[rule].add(proc["nombre"])
    return {
        rule: sorted(op for op, names in reach.items() if names & procs)
        for rule, procs in implementers.items()
    }


def codes_by_rule(codes: list[dict]) -> dict[str, list[dict]]:
    """Códigos de resultado de error que cada regla puede devolver."""
    result: dict[str, list[dict]] = defaultdict(list)
    for code in codes:
        if code["categoria"] == "OK":
            continue
        for rule in code.get("reglas") or []:
            result[rule].append(code)
    return result


def _priority(rule: dict, code: dict | None) -> str:
    """Alta para escrituras, cálculos, integraciones y seguridad; media para el resto con código; baja sin él."""
    if rule.get("tipo") in HIGH_PRIORITY_TYPES:
        return "alta"
    return "media" if code else "baja"


def _case_for_rule(rule: dict, ops: list[str], code: dict | None, number: int) -> dict:
    """Caso de una regla: negativo si hay código de error, de comportamiento si no."""
    rn = rule["rn_propuesto"] or rule.get("doc_rn") or rule["id"]
    return {
        "id": f"TC-{rn}-{number}",
        "regla": rn,
        "regla_catalogo": rule["id"],
        "tipo_caso": "negativo" if code else "comportamiento",
        "operaciones": ops,
        "precondicion": rule.get("condicion") or rule["descripcion"],
        "esperado": {
            "codigo": code["codigo"] if code else 0,
            "constante": code["constante"] if code else "C_OK",
            "categoria": code["categoria"] if code else "OK",
            "http": code["http"] if code else 200,
        },
        "efecto_en_bd": rule.get("tablas") or [],
        "prioridad": _priority(rule, code),
        "descripcion": rule["descripcion"],
    }


def build_rule_cases(rules: list[dict], design: dict) -> list[dict]:
    """Casos por regla aplicable: uno por código de resultado, o uno de comportamiento si no tiene código."""
    ops_of = operations_by_rule(design["procedimientos"])
    codes_of = codes_by_rule(design["codigos"])
    cases: list[dict] = []
    for rule in rules:
        rn = rule.get("rn_propuesto") or rule.get("doc_rn")
        if not rule.get("aplica_a_paquete") or not rn:
            continue
        ops = ops_of.get(rn, [])
        for number, code in enumerate(codes_of.get(rn) or [None], start=1):
            cases.append(_case_for_rule(rule, ops, code, number))
    return cases


def build_happy_path_cases(design: dict) -> list[dict]:
    """Un caso de camino feliz por operación pública."""
    return [
        {
            "id": f"TC-OP-{proc['nombre']}", "regla": None, "regla_catalogo": None, "tipo_caso": "camino_feliz",
            "operaciones": [proc["nombre"]], "precondicion": "Entrada válida y solicitud en estado que permite la operación.",
            "esperado": {"codigo": 0, "constante": "C_OK", "categoria": "OK", "http": 200},
            "efecto_en_bd": [], "prioridad": "alta", "descripcion": proc["descripcion"],
        }
        for proc in design["procedimientos"] if proc["visibilidad"] != "privado"
    ]


def apply_catalog_adjustments(run_dir: Path, cases: list[dict]) -> list[dict]:
    """Aplica `ajustes_catalogo.json`: cambia el resultado esperado de casos por decisión de la persona aprobadora.

    El archivo evita editar `design.json` (que invalida el Gate 2) y sobrevive a regenerar `casos_prueba.json`. Cada
    caso ajustado conserva el esperado anterior y la decisión en `reclasificado`.

    Args:
        run_dir: carpeta de la corrida.
        cases: casos derivados de las reglas y el diseño.

    Returns:
        Los mismos casos, con el esperado ajustado donde el archivo lo indica.

    Raises:
        ValueError: si el archivo nombra un caso que ya no existe o le falta un campo.
    """
    path = run_dir / ADJUSTMENTS_FILE
    if not path.exists():
        return cases
    adjustments = json.loads(path.read_text(encoding="utf-8"))["casos"]
    by_id = {case["id"]: case for case in cases}
    for case_id, adjustment in adjustments.items():
        if case_id not in by_id:
            raise ValueError(f"{ADJUSTMENTS_FILE}: el caso {case_id} ya no existe en el catálogo")
        missing = {"codigo", "constante", "categoria", "http", "da", "motivo"} - set(adjustment)
        if missing:
            raise ValueError(f"{ADJUSTMENTS_FILE}: al caso {case_id} le faltan {sorted(missing)}")
        case = by_id[case_id]
        case["reclasificado"] = {"antes": case["esperado"], "da": adjustment["da"], "motivo": adjustment["motivo"]}
        case["esperado"] = {key: adjustment[key] for key in ("codigo", "constante", "categoria", "http")}
    return cases


def build_cases(run_dir: Path) -> list[dict]:
    """Todos los casos de la corrida, ordenados por prioridad y regla."""
    rules = _load(run_dir, "rules.json")
    design = _load(run_dir, "design.json")
    cases = apply_catalog_adjustments(run_dir, build_happy_path_cases(design) + build_rule_cases(rules, design))
    order = {"alta": 0, "media": 1, "baja": 2}
    return sorted(cases, key=lambda case: (order[case["prioridad"]], case["id"]))


def _coverage(cases: list[dict], rules: list[dict]) -> dict:
    """Reglas aplicables sin caso y casos sin operación pública que los ejecute."""
    covered = {case["regla"] for case in cases if case["regla"]}
    applicable = {r.get("rn_propuesto") or r.get("doc_rn") for r in rules if r.get("aplica_a_paquete")} - {None}
    return {
        "reglas_aplicables": len(applicable),
        "reglas_con_caso": len(applicable & covered),
        "reglas_sin_caso": sorted(applicable - covered),
        "casos_sin_operacion": sorted(case["id"] for case in cases if not case["operaciones"]),
    }


def render_cases_doc(run_name: str, cases: list[dict], coverage: dict) -> str:
    """CASOS_PRUEBA.md: resumen, cobertura y una tabla por prioridad."""
    lines = [f"# Casos de prueba derivados de las reglas: {run_name}", "",
             f"Generado el {date.today().isoformat()} por la fase `pruebas`. {len(cases)} casos; "
             f"{coverage['reglas_con_caso']} de {coverage['reglas_aplicables']} reglas aplicables tienen caso.", ""]
    if coverage["casos_sin_operacion"]:
        lines += [f"Casos sin operación pública que los ejecute (revisar el diseño): {', '.join(coverage['casos_sin_operacion'])}", ""]
    for level in ("alta", "media", "baja"):
        subset = [case for case in cases if case["prioridad"] == level]
        if not subset:
            continue
        lines += [f"## Prioridad {level} ({len(subset)})", "", "| Caso | Tipo | Operaciones | Esperado | Precondición |", "|---|---|---|---|---|"]
        for case in subset:
            ops = ", ".join(case["operaciones"]) or "-"
            exp = f"{case['esperado']['constante']} ({case['esperado']['codigo']})"
            pre = str(case["precondicion"]).replace("|", "/").replace("\n", " ")[:140]
            lines.append(f"| {case['id']} | {case['tipo_caso']} | {ops} | {exp} | {pre} |")
        lines.append("")
    return "\n".join(lines)


def representative_operation(case: dict) -> str | None:
    """Operación sobre la que se prueba el caso: la primera que escribe; una consulta solo si no hay otra."""
    ops = case["operaciones"]
    return next((op for op in ops if not op.startswith("PRC_CONSULTAR")), ops[0] if ops else None)


def _test_procedure(case: dict, operation: dict, package: str, number: int, enabled: bool) -> tuple[str, str]:
    """Declaración y cuerpo de la prueba de un caso sobre una operación (nombre corto: límite de 30 caracteres).

    Una prueba habilitada tiene escenario de datos y es de solo lectura; el resto nace `--%disabled`.
    """
    name = f"t_{number:04d}"
    title = IDENT_RE.sub(" ", f"{case['id']} en {operation['nombre']}, {case['tipo_caso']}: {case['descripcion'][:80]}")
    reason = f"  --%disabled(Falta el escenario de datos: {case['id']})\n"
    spec = f"  --%test({title})\n{'' if enabled else reason}  PROCEDURE {name};\n"
    declarations, arguments = call_declaration(operation["parametros"], package)
    result_var = "l_resultado"
    body = [f"  PROCEDURE {name} IS", "    l_entrada " + f"{package}.T_ENTRADA := f_entrada_base;"]
    body += [f"    {line}" for line in declarations]
    pending = f"    -- PENDIENTE: preparar datos que cumplan: {str(case['precondicion'])[:150]}".replace("\n", " ")
    body += ["  BEGIN"] + ([] if enabled else [pending])
    body.append(f"    {package}.{operation['nombre']}({', '.join(arguments)});")
    body.append(f"    ut.expect({result_var}.codigo).to_equal({package}.{case['esperado']['constante']});")
    body += ["  END;", ""]
    return spec, "\n".join(body)


def _base_entry_function(package: str, scenario: dict | None) -> str:
    """Función `f_entrada_base`: la entrada del escenario, o la mínima con un PENDIENTE si no hay escenario."""
    if scenario:
        assignments = [f"    {line}" for line in entrada_assignments(scenario)]
    else:
        assignments = ["    l_entrada.P_USUARIO := 'UTPLSQL';", "    l_entrada.P_CODIGO_MODULO := '2';",
                       "    -- PENDIENTE: P_SOLICITUD, P_AMPARO y demas campos de un escenario valido (escenario_pruebas.json)."]
    lines = [f"  FUNCTION f_entrada_base RETURN {package}.T_ENTRADA IS", f"    l_entrada {package}.T_ENTRADA;", "  BEGIN",
             *assignments, "    RETURN l_entrada;", "  END;", "", ""]
    return "\n".join(lines)


def render_utplsql(package: str, cases: list[dict], procedures: list[dict], scenario: dict | None = None) -> tuple[str, str]:
    """Especificación y cuerpo del paquete utPLSQL con un `--%test` por caso y operación pública.

    Args:
        package: paquete probado.
        cases: casos de `build_cases`.
        procedures: `procedimientos` del diseño.
        scenario: escenario de datos; habilita los caminos felices de las operaciones de solo lectura que declara.
    """
    by_name = {proc["nombre"]: proc for proc in procedures}
    test_package = f"{package}_TEST"
    specs, bodies = [], []
    for case in cases:
        op_name = representative_operation(case)
        if op_name:
            spec, body = _test_procedure(case, by_name[op_name], package, len(specs) + 1, is_enabled(case, scenario))
            specs.append(spec)
            bodies.append(body)
    header = f"CREATE OR REPLACE PACKAGE {test_package} AS\n  --%suite(Pruebas derivadas de las reglas de {package})\n\n"
    base = _base_entry_function(package, scenario)
    spec_text = header + "\n".join(specs) + f"\nEND {test_package};\n/\n"
    body_text = f"CREATE OR REPLACE PACKAGE BODY {test_package} AS\n\n{base}" + "\n".join(bodies) + f"\nEND {test_package};\n/\n"
    return spec_text, body_text


def run_tests_phase(params: RunParams) -> Path:
    """Fase pruebas: escribe casos_prueba.json, CASOS_PRUEBA.md y el esqueleto utPLSQL en output/pruebas/."""
    run_dir = params.run_dir
    cases = build_cases(run_dir)
    rules = _load(run_dir, "rules.json")
    design = _load(run_dir, "design.json")
    coverage = _coverage(cases, rules)
    payload = {"generado": date.today().isoformat(), "corrida": run_dir.name, "cobertura": coverage, "casos": cases}
    target = run_dir / CASES_FILE
    target.write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    (run_dir / CASES_DOC).write_text(render_cases_doc(run_dir.name, cases, coverage), encoding="utf-8")
    scenario = load_scenario(run_dir, design)
    spec, body = render_utplsql(params.paquete, cases, design["procedimientos"], scenario)
    out = run_dir / "output" / TESTS_DIR
    out.mkdir(parents=True, exist_ok=True)
    (out / f"{params.paquete}_TEST.pks").write_text(spec, encoding="utf-8")
    (out / f"{params.paquete}_TEST.pkb").write_text(body, encoding="utf-8")
    return target
