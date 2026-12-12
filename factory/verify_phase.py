"""Fase 5 (Verificar): comprobaciones determinísticas sobre el código generado (sin LLM)."""
import json
import re
from datetime import datetime, timezone
from pathlib import Path

from factory.body_assembly import late_declarations
from factory.briefs import sibling_packages
from factory.constant_lengths import check_constant_lengths
from factory.field_sizes import SIZES_FILE, check_field_sizes, find_narrowing_copies, find_unverifiable_fetches, load_sizes
from factory.config import PERFIL_FUNCIONALIDADES, RunParams
from factory.db_check import NOT_VERIFIABLE, check_database, load_dictionary
from factory.db_probe import probe_findings
from factory.design_schema import load_json_object
from factory.doc_tables import editable_database_columns
from factory.form_indexer import KIND_PROGRAM_UNIT, index_fmt
from factory.gates import file_sha256
from factory.generate_guard import manual_edit_report
from factory.generate_phase import body_path, spec_path
from factory.objects_checks import check_objects
from factory.plsql_scan import Definition, block_text, count_sql_statements, find_definitions, rn_tags
from factory.rules_schema import load_json_list

SELECT_STAR_RE = re.compile(r"(?i)\bSELECT\s+\*")
WHEN_OTHERS_NULL_RE = re.compile(r"(?is)WHEN\s+OTHERS\s+THEN\s+NULL\s*;")
DYNAMIC_SQL_CONCAT_RE = re.compile(r"(?is)EXECUTE\s+IMMEDIATE\s+[^;]*\|\|")
COMMIT_RE = re.compile(r"(?i)\bCOMMIT\s*;")
FILE_REPORT = "report.md"
FILE_VERIFY = "verify.json"
DICTIONARY_FILE = "db_dictionary.json"
MAX_PROCEDURE_LINES = 60
SQL_STATEMENT_TOLERANCE = 1
WRITE_STATEMENT_RE = re.compile(
    r"\b(INSERT)\s+INTO\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)|\b(UPDATE)\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)\s+SET\b"
    r"|\b(DELETE)\s+(?:(?:FROM|DE)\s+)?(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)|\b(MERGE)\s+INTO\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]*)"
)


def run_verify(params: RunParams) -> Path:
    """Fase 5: verifica trazabilidad, estructura y estilo y escribe report.md.

    Raises:
        ValueError: si hay hallazgos que bloquean (el reporte se escribe igualmente).
    """
    spec, body = _read_outputs(params)
    design = load_json_object(params.run_dir / "design.json")
    rules = load_json_list(params.run_dir / "rules.json")
    sizes = load_sizes(params.run_dir)
    size_findings, size_warnings = check_field_sizes(spec, body, sizes) if sizes is not None else ([], [])
    if sizes is not None:
        size_findings = size_findings + [f"Copia a un campo más corto: {item}" for item in find_narrowing_copies(spec, body, sizes)]
    if sizes is None:
        size_warnings = [f"Tamaño de campos NO verificado: falta {SIZES_FILE} (ejecuta la fase tamanos)"]
    constant_findings, unverifiable = check_constant_lengths(spec, body)
    unverifiable = [f"Longitud de constantes: {item}" for item in unverifiable]
    if sizes is not None:
        unverifiable += [f"Tama{chr(241)}o de campos: {item}" for item in find_unverifiable_fetches(body)]
    findings = {
        "Estructura": _check_structure(design, spec, body),
        "Dependencias": _check_dependencies(params, body),
        "Cobertura de escritura": _write_coverage(params, rules, body),
        "Campos de contexto y entrada": _check_record_fields(spec, body),
        "Trazabilidad": _check_traceability(design, rules, body),
        "Granularidad": _check_granularity(design, body),
        "Orden de definición": _check_order(design, body),
        "Longitud de constantes": constant_findings,
        "Orden de declaración": [f"{name} se declara después del primer procedimiento (Oracle exige declarar antes)" for name in late_declarations(body)],
        "Tamaño de campos": size_findings,
        "Transacción": _check_commits(design, body),
        "Estilo y seguridad": _check_style(design, body),
    }
    if params.perfil == PERFIL_FUNCIONALIDADES:
        findings["Llamadas a paquetes hermanos"] = check_sibling_calls(params, body)
    database_errors, database_warnings, database_unverifiable = _check_database(params, body)
    unverifiable += database_unverifiable
    if database_errors is not None:
        findings["Existencia en base de datos"] = database_errors
    object_errors, object_warnings = check_objects(params, design, rules, body, updated_columns)
    if object_errors:
        findings["Objetos de base de datos"] = object_errors
    probe_errors, probe_warnings = probe_findings(params)
    if probe_errors is not None:
        findings["Sondeo de consultas en la base"] = probe_errors
    database_warnings += probe_warnings + object_warnings + [f"Tamaño de campos (aviso): {item}" for item in size_warnings if "NO verificado" not in item]
    database_warnings += [item for item in size_warnings if "NO verificado" in item]
    manual_notes, manual_unverifiable = _manual_edit_notes(params)
    unverifiable += manual_unverifiable
    report = params.run_dir / FILE_REPORT
    report.write_text(
        _render_report(params, design, findings, _length_warnings(body) + database_warnings, unverifiable, manual_notes), encoding="utf-8"
    )
    blocking = sum(len(items) for items in findings.values())
    write_verify_record(params, findings)
    if blocking:
        raise ValueError(f"Verificación con {blocking} hallazgos; ver {report}")
    return report


def write_verify_record(params: RunParams, findings: dict[str, list[str]]) -> Path:
    """Escribe verify.json: hallazgos por comprobación atados al hash del .pks y el .pkb verificados.

    La fase compilar lo lee para negarse a escribir en la base un paquete sin verificar, con hallazgos o cambiado
    después de verificarlo.
    """
    record = {
        "fecha_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "pks_sha256": file_sha256(spec_path(params)), "pkb_sha256": file_sha256(body_path(params)),
        "hallazgos": sum(len(items) for items in findings.values()),
        "por_comprobacion": {name: len(items) for name, items in findings.items() if items},
    }
    target = params.run_dir / FILE_VERIFY
    target.write_text(json.dumps(record, indent=2, ensure_ascii=False), encoding="utf-8")
    return target


def _read_outputs(params: RunParams) -> tuple[str, str]:
    """Lee la especificación y el cuerpo generados."""
    for path in (spec_path(params), body_path(params)):
        if not path.exists():
            raise ValueError(f"No existe {path.name}; ejecuta antes la fase generate")
    return spec_path(params).read_text(encoding="utf-8"), body_path(params).read_text(encoding="utf-8")


def _check_structure(design: dict, spec: str, body: str) -> list[str]:
    """Cada procedimiento del diseño se define una vez, cerrado, y lo público está en la especificación."""
    defs = find_definitions(body)
    names = [d.name for d in defs]
    findings: list[str] = []
    for proc in design["procedimientos"]:
        name = proc["nombre"]
        count = names.count(name)
        if count != 1:
            findings.append(f"{name}: definido {count} veces en el cuerpo (se esperaba 1)")
        if proc["visibilidad"] == "publico" and name not in {d.name for d in find_definitions(spec)}:
            findings.append(f"{name}: público pero no está en la especificación")
    expected = {proc["nombre"] for proc in design["procedimientos"]}
    findings += [f"{d.name}: está en el cuerpo pero no en el diseño" for d in defs if d.name not in expected]
    findings += [f"{d.name}: no termina con 'END {d.name};'" for d in defs if d.end == -1]
    for const in [c["constante"] for c in design["codigos"]] + [c["nombre"] for c in design["constantes"]]:
        if const.upper() not in spec.upper():
            findings.append(f"{const}: no está declarada en la especificación")
    return findings


def _check_dependencies(params: RunParams, body: str) -> list[str]:
    """No se usan program units internos de la forma ni DBMS_OUTPUT (no existen o no sirven en la base)."""
    code = _code_only(body).upper()
    defined = {d.name for d in find_definitions(body)}
    form_units = {u.name.upper() for u in index_fmt(params.fmt_path) if u.kind == KIND_PROGRAM_UNIT}
    findings = [
        f"{name}: program unit interno de la forma usado como si fuera un objeto de base de datos"
        for name in sorted(form_units - defined)
        if re.search(rf"\b{re.escape(name)}\s*[.(]", code)
    ]
    if "DBMS_OUTPUT" in code:
        findings.append("DBMS_OUTPUT: la trazabilidad debe usar DBMS_APPLICATION_INFO")
    return findings


def _record_fields(text: str, record: str) -> set[str]:
    """Campos de un RECORD declarado con 'TYPE <record> IS RECORD ( ... );'."""
    match = re.search(rf"(?is)TYPE\s+{record}\s+IS\s+RECORD\s*\((.*?)\)\s*;", text)
    if not match:
        return set()
    names = re.findall(r"(?m)^\s*([A-Z][A-Z0-9_$]*)\s+\S", match.group(1).upper())
    return {name for name in names if name not in {"TYPE"}}


def _check_record_fields(spec: str, body: str) -> list[str]:
    """Todo campo usado de T_CONTEXTO y T_ENTRADA debe existir (equivale a un error de compilación)."""
    code = _code_only(body).upper()
    context_fields = _record_fields(_code_only(body), "T_CONTEXTO")
    entry_fields = _record_fields(_code_only(spec), "T_ENTRADA")
    findings: list[str] = []
    if not context_fields:
        findings.append("No se pudo leer T_CONTEXTO del cuerpo")
    for field in sorted(set(re.findall(r"\b\w*CTX\.([A-Z][A-Z0-9_$]*)", code)) - context_fields - {"ENTRADA"}):
        findings.append(f"T_CONTEXTO no tiene el campo {field}")
    entry_used = set(re.findall(r"\b\w*CTX\.ENTRADA\.([A-Z][A-Z0-9_$]*)", code))
    entry_used |= set(re.findall(r"\bP_ENTRADA\.([A-Z][A-Z0-9_$]*)", code))
    findings += [f"T_ENTRADA no tiene el campo {field}" for field in sorted(entry_used - entry_fields)] if entry_fields else []
    return findings


def updated_columns(code: str, table: str) -> set[str]:
    """Columnas asignadas en el SET de los UPDATE de una tabla (nivel superior, sin condiciones de CASE)."""
    pattern = rf"(?is)\bUPDATE\s+(?:[A-Z0-9_$]+\.)?{re.escape(table)}\s+(?:(?!SET\b)[A-Z]\w*\s+)?SET\s+(.*?)(?:\bWHERE\b|;)"
    columns: set[str] = set()
    for clause in re.findall(pattern, code):
        clause = _strip_case_blocks(clause)
        for assignment in _split_top_level(clause):
            left = assignment.split("=", 1)[0].strip().split(".")[-1]
            if re.fullmatch(r"[A-Z][A-Z0-9_$]*", left.upper()):
                columns.add(left.upper())
    return columns


def _strip_case_blocks(text: str) -> str:
    """Reemplaza los CASE ... END (incluso anidados) por un marcador para no confundir sus comparaciones."""
    inner = re.compile(r"(?is)\bCASE\b(?:(?!\bCASE\b).)*?\bEND\b")
    previous = None
    while previous != text:
        previous, text = text, inner.sub("0", text)
    return text


def _split_top_level(text: str) -> list[str]:
    """Divide por comas que no están dentro de paréntesis."""
    parts, depth, current = [], 0, []
    for char in text:
        depth += (char == "(") - (char == ")")
        if char == "," and depth == 0:
            parts.append("".join(current))
            current = []
        else:
            current.append(char)
    return parts + ["".join(current)]


def _write_coverage(params: RunParams, rules: list[dict], body: str) -> list[str]:
    """Cobertura de escritura según el perfil: columnas editables por novedad, o sentencias que piden las reglas."""
    if params.perfil == PERFIL_FUNCIONALIDADES:
        return check_rule_write_coverage(rules, body)
    return check_write_coverage(params.doc_path.read_text(encoding="utf-8"), params.alcance, body)


def check_rule_write_coverage(rules: list[dict], body: str) -> list[str]:
    """Cada INSERT, UPDATE, DELETE o MERGE que una regla de persistencia que aplica nombra debe existir en el cuerpo.

    Una regla `adaptada` se lee por su regla_api (la condición original puede describir lo que hace otro paquete).
    """
    code = _code_only(body).upper()
    findings: list[str] = []
    for rule in rules:
        if not rule["aplica_a_paquete"] or rule["tipo"] != "persistencia":
            continue
        text = (rule["regla_api"] if rule["modo_aplicacion"] == "adaptada" else rule["condicion"]) or ""
        pairs = {
            (match.group(1) or match.group(3) or match.group(5) or match.group(7),
             match.group(2) or match.group(4) or match.group(6) or match.group(8))
            for match in WRITE_STATEMENT_RE.finditer(text.upper())
        }
        for operation, table in sorted(pairs):
            if not _has_statement(code, operation, table):
                findings.append(f"{rule['rn_propuesto']}: la regla pide {operation} sobre {table} y el cuerpo no la escribe")
    return findings


def _has_statement(code: str, operation: str, table: str) -> bool:
    """True si el código contiene la sentencia de escritura sobre la tabla."""
    verb = {"INSERT": r"INSERT\s+INTO", "UPDATE": r"UPDATE", "DELETE": r"DELETE\s+(?:FROM\s+)?", "MERGE": r"MERGE\s+INTO"}[operation]
    return bool(re.search(rf"\b{verb}\s*(?:ADMSISA\.)?{re.escape(table)}\b", code))


def check_sibling_calls(params: RunParams, body: str) -> list[str]:
    """Las llamadas a paquetes hermanos deben usar operaciones públicas de su diseño, con parámetros que existan."""
    code = _code_only(body).upper()
    findings: list[str] = []
    for sibling in sibling_packages(params):
        path = params.run_dir.parent / f"{params.forma}__{sibling}" / "design.json"
        if not path.exists():
            findings.append(f"{sibling}: no existe su design.json para contrastar las llamadas")
            continue
        public = {p["nombre"]: p for p in load_json_object(path)["procedimientos"] if p["visibilidad"] == "publico"}
        for match in re.finditer(rf"\b{re.escape(sibling)}\.([A-Z][A-Z0-9_$]*)\s*\(", code):
            findings += _sibling_call_findings(sibling, match.group(1), _arguments_at(code, match.end() - 1), public)
    return findings


def _sibling_call_findings(sibling: str, name: str, arguments: list[str], public: dict[str, dict]) -> list[str]:
    """Hallazgos de una llamada a una operación de un paquete hermano."""
    if name not in public:
        return [f"{sibling}.{name}: no es una operación pública del diseño de {sibling}"]
    declared = [parameter.split()[0] for parameter in public[name]["parametros"]]
    named = [argument.split("=>")[0].strip() for argument in arguments if "=>" in argument]
    findings = [f"{sibling}.{name}: el parámetro {item} no existe (declara {declared})" for item in named if item not in declared]
    if len(arguments) > len(declared):
        findings.append(f"{sibling}.{name}: {len(arguments)} argumentos y el diseño declara {len(declared)}")
    return findings


def _arguments_at(code: str, open_index: int) -> list[str]:
    """Argumentos (separados por comas de nivel superior) de la llamada cuyo paréntesis abre en open_index."""
    depth, start, parts = 0, open_index + 1, []
    for index in range(open_index, len(code)):
        char = code[index]
        depth += (char == "(") - (char == ")")
        if depth == 0:
            parts.append(code[start:index])
            break
        if char == "," and depth == 1:
            parts.append(code[start:index])
            start = index + 1
    return [part.strip() for part in parts if part.strip()]


def check_write_coverage(doc_text: str, novedades: tuple[str, ...], body: str) -> list[str]:
    """Toda columna que la forma deja editar para las novedades debe escribirse en un UPDATE de su tabla.

    La forma guarda esos campos con el commit implícito del bloque, sin código visible; si el paquete no los
    escribe, la novedad no produce su efecto principal (p.ej. AC sin cambiar el canon).
    """
    code = _code_only(body).upper()
    findings: list[str] = []
    for table, columns in editable_database_columns(doc_text, novedades).items():
        written = updated_columns(code, table)
        for column, editable_in in sorted(columns.items()):
            if column not in written:
                findings.append(
                    f"{table}.{column}: editable en {','.join(sorted(editable_in))} según la forma, "
                    "pero ningún UPDATE la escribe"
                )
    return findings


def _check_traceability(design: dict, rules: list[dict], body: str) -> list[str]:
    """Cada regla que aplica aparece en el bloque del procedimiento que el diseño le asignó."""
    findings: list[str] = []
    by_name = {d.name: d for d in find_definitions(body)}
    for proc in design["procedimientos"]:
        definition = by_name.get(proc["nombre"])
        if definition is None:
            continue
        present = rn_tags(block_text(body, definition))
        findings += [f"{proc['nombre']}: no cita {rn}" for rn in proc["reglas"] if rn not in present]
    applicable = {r["rn_propuesto"] for r in rules if r["aplica_a_paquete"]}
    findings += [f"{rn}: no aparece en ningún lugar del cuerpo" for rn in sorted(applicable - rn_tags(body))]
    return findings


def _check_granularity(design: dict, body: str) -> list[str]:
    """Las sentencias SQL reales de un procedimiento no pueden superar en más de 1 lo que el diseño declaró."""
    by_name = {d.name: d for d in find_definitions(body)}
    findings: list[str] = []
    for proc in design["procedimientos"]:
        definition = by_name.get(proc["nombre"])
        declared = proc.get("sentencias_sql")
        if definition is None or not isinstance(declared, int):
            continue
        actual = count_sql_statements(_code_only(block_text(body, definition)))
        if actual > declared + SQL_STATEMENT_TOLERANCE:
            findings.append(
                f"{proc['nombre']}: hace {actual} sentencias SQL y el diseño declara {declared} "
                f"(tolerancia {SQL_STATEMENT_TOLERANCE}); rediseñar con --fase design --forzar"
            )
    return findings


def _check_order(design: dict, body: str) -> list[str]:
    """Un procedimiento privado debe definirse antes de quien lo llama (PL/SQL no admite uso adelantado)."""
    position = {d.name: d.start for d in find_definitions(body)}
    findings: list[str] = []
    for proc in design["procedimientos"]:
        for callee in proc["llama_a"]:
            if callee in position and proc["nombre"] in position and position[callee] > position[proc["nombre"]]:
                findings.append(f"{proc['nombre']} usa {callee} antes de que esté definido")
    return findings


def _check_commits(design: dict, body: str) -> list[str]:
    """COMMIT solo en la operación pública de ejecución; los privados no confirman."""
    allowed = {p["nombre"] for p in design["procedimientos"] if p["seccion"] >= 6}
    findings: list[str] = []
    for definition in find_definitions(body):
        if definition.name not in allowed and COMMIT_RE.search(_code_only(block_text(body, definition))):
            findings.append(f"{definition.name}: hace COMMIT fuera de las secciones 6 y 7")
    return findings


def _check_style(design: dict, body: str) -> list[str]:
    """Reglas de estilo y seguridad de las convenciones."""
    findings: list[str] = []
    for definition in find_definitions(body):
        block = block_text(body, definition)
        code = _code_only(block)
        if SELECT_STAR_RE.search(code):
            findings.append(f"{definition.name}: usa SELECT *")
        if DYNAMIC_SQL_CONCAT_RE.search(code):
            findings.append(f"{definition.name}: SQL dinámico con concatenación")
        if WHEN_OTHERS_NULL_RE.search(code) and definition.name != "PRC_LOG":
            findings.append(f"{definition.name}: WHEN OTHERS THEN NULL fuera de PRC_LOG")
        findings += _missing_doc(definition, block, design)
    return findings


def _missing_doc(definition: Definition, block: str, design: dict) -> list[str]:
    """Los procedimientos con reglas deben documentar Origen y parámetros."""
    proc = next((p for p in design["procedimientos"] if p["nombre"] == definition.name), None)
    if proc is None or not proc["reglas"]:
        return []
    missing = [tag for tag in ("Origen:", "@param") if tag not in block]
    return [f"{definition.name}: falta '{tag}' en su comentario" for tag in missing]


def _code_only(text: str) -> str:
    """Quita comentarios y literales de cadena para no dar falsos positivos."""
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.DOTALL)
    text = re.sub(r"--[^\n]*", "", text)
    return re.sub(r"'(?:[^']|'')*'", "''", text)


def _check_database(params: RunParams, body: str) -> tuple[list[str] | None, list[str], list[str]]:
    """Contraste con el diccionario de la base (db_dictionary.json).

    Returns:
        (errores o None si no hay diccionario, avisos, comprobaciones no verificables).
    """
    path = params.run_dir / DICTIONARY_FILE
    if not path.exists():
        return None, [f"Existencia en base de datos NO verificada: falta {DICTIONARY_FILE} (se obtiene con el MCP de Oracle)"], []
    skip = frozenset({params.paquete, *sibling_packages(params)})  # estos paquetes se contrastan por otro camino
    findings = check_database(_code_only(body).upper(), load_dictionary(path), skip)
    errors = [f for f in findings if not f.startswith(("AVISO", NOT_VERIFIABLE))]
    return errors, [f for f in findings if f.startswith("AVISO")], [f.removeprefix(NOT_VERIFIABLE) for f in findings if f.startswith(NOT_VERIFIABLE)]


def _manual_edit_notes(params: RunParams) -> tuple[list[str], list[str]]:
    """Ediciones manuales de output/ para el reporte: (notas informativas, comprobaciones no verificables)."""
    report = manual_edit_report(params)
    notes = []
    for name in report["archivos"]:
        counts = f": {report['agregadas']} líneas agregadas y {report['quitadas']} quitadas respecto de lo generado" if name.endswith(".pkb") and report["diff"] else ""
        notes.append(f"{name} tiene correcciones hechas a mano{counts}")
    if notes:
        where = f" El diff está en {report['diff']}." if report["diff"] else ""
        notes.append(f"Esas correcciones no están en el diseño ni en las partes de output/parts: `generate` las perdería.{where} Llévalas al diseño o a decisiones_aprobador.md, o confirma con --sobrescribir-manual (se respalda antes)")
    unverifiable = ["Ediciones manuales del .pks: falta output/generado.json, así que no se puede saber si se editó"] if report["spec_sin_registro"] else []
    return notes, unverifiable

def _length_warnings(body: str) -> list[str]:
    """Advertencias (no bloquean): procedimientos más largos que el máximo orientativo de las convenciones."""
    return [
        f"{d.name}: {lines} líneas (orientativo: máximo {MAX_PROCEDURE_LINES})"
        for d in find_definitions(body)
        if d.end != -1 and (lines := body[d.start : d.end].count("\n") + 1) > MAX_PROCEDURE_LINES
    ]


def _compilation_status(params: RunParams) -> str:
    """Resultado de la última fase `compilar` (compilacion.json); sin archivo o sin compilación, NO VERIFICADA."""
    path = params.run_dir / "compilacion.json"
    if not path.exists():
        return "NO VERIFICADA (ejecuta la fase compilar)"
    result = json.loads(path.read_text(encoding="utf-8"))
    if result.get("modo") != "compilar":
        return "NO VERIFICADA (la última ejecución de compilar solo verificó)"
    state = "VALID" if result.get("compila") else f"INVALID, {len(result.get('errores', []))} errores"
    return f"{state} ({result.get('fecha', '')[:10]}, host {result.get('host')})"


def _render_report(params: RunParams, design: dict, findings: dict[str, list[str]], warnings: list[str],
                   unverifiable: list[str] | None = None, manual_notes: list[str] | None = None) -> str:
    """Genera el reporte en markdown."""
    unverifiable = sorted(set(unverifiable or []))  # la fila y la sección cuentan lo mismo
    total = sum(len(items) for items in findings.values())
    lines = [
        f"# Reporte de verificación: {params.paquete}\n",
        f"Procedimientos en el diseño: {len(design['procedimientos'])}. Hallazgos: {total}.\n",
        "| Comprobación | Hallazgos | Estado |", "|---|---|---|",
    ]
    lines += [f"| {name} | {len(items)} | {'OK' if not items else 'FALLA'} |" for name, items in findings.items()]
    if unverifiable:
        lines += [f"| No verificable | {len(unverifiable)} | NO VERIFICADO (ver sección al final) |"]
    lines += [f"| Compilación en Oracle | - | {_compilation_status(params)} |", ""]
    if warnings:
        lines += ["## Advertencias (no bloquean)\n"] + [f"- {item}" for item in warnings] + [""]
    for name, items in findings.items():
        if items:
            lines += [f"## {name}\n"] + [f"- {item}" for item in items] + [""]
    if manual_notes:
        lines += ["## Ediciones manuales (no bloquean)\n"] + [f"- {item}" for item in manual_notes] + [""]
    if unverifiable:
        lines += ["## No verificable\n", "El análisis no pudo comprobar esto; no cuenta como aprobado.\n"] + [f"- {item}" for item in unverifiable] + [""]
    return "\n".join(lines) + "\n"
