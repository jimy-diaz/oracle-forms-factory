"""Diccionario de la base de datos de una corrida (db_dictionary.json) a partir del catálogo de reglas aprobado.

La fábrica no se conecta a la base: la fase `diccionario` escribe las consultas que se ejecutan con el MCP de Oracle
(solo lectura) y, cuando se guardan sus filas en diccionario_resultados.json, vuelve a correr y arma db_dictionary.json.
"""
import json
import re
import sys
from pathlib import Path

from factory.config import FACTORY_ROOT, SCHEMA, RunParams
from factory.rules_schema import load_json_list

QUERIES_FILE = "diccionario_consultas.json"
RESULTS_FILE = "diccionario_resultados.json"
EXTRA_QUERIES_FILE = "diccionario_consultas_extra.json"
EXTRA_RESULTS_FILE = "diccionario_resultados_extra.json"
REUSED_FILE = "diccionario_reutilizado.json"
# Campos que identifican una fila al fusionar resultados; los tipos sin clave (argumentos) se comparan por fila completa.
MERGE_KEYS = {
    "columnas": ("TABLE_NAME",),
    "triggers": ("TABLE_NAME", "TRIGGER_NAME"),
    "secuencias": ("SEQUENCE_NAME",),
    "sinonimos": ("OWNER", "SYNONYM_NAME"),
}
DICTIONARY_FILE = "db_dictionary.json"
INVENTORY_FILE = "inventario.json"
PENDING_OBJECTS_FILE = "objetos_bd_pendientes.json"
TABLE_REFERENCE_RE = re.compile(r"\b(?:FROM|JOIN|INTO|UPDATE|MERGE\s+INTO|DELETE\s+FROM)\s+(?:ADMSISA\.)?([A-Z][A-Z0-9_$]{3,})\b")
DOTTED_CALL_RE = re.compile(r"\b([A-Z][A-Z0-9_$]{3,})\.([A-Z][A-Z0-9_$]{2,})\s*\(")
CALL_RE = re.compile(r"\b([A-Z][A-Z0-9_$]{3,})\s*\(")
SEQUENCE_RE = re.compile(r"\b([A-Z][A-Z0-9_$]{3,})\.NEXTVAL\b")
NOT_OBJECTS = frozenset({
    "SELECT", "INSERT", "UPDATE", "DELETE", "VALUES", "WHERE", "FROM", "DUAL", "TABLE", "WHEN", "THEN", "ELSE", "NULL",
    "TRUNC", "ROUND", "LEAST", "GREATEST", "DECODE", "SUBSTR", "TO_DATE", "TO_CHAR", "TO_NUMBER", "ADD_MONTHS", "LAST_DAY",
    "COUNT", "SUM", "MAX", "MIN", "NVL", "EXISTS", "IN", "AND", "NOT", "SQLERRM", "SYSDATE", "USER", "LOWER", "UPPER", "TRIM",
})


def referenced_objects(rules: list[dict]) -> tuple[set[str], set[tuple[str, str]], set[str], set[str]]:
    """Tablas, rutinas de paquete (paquete, rutina), rutinas sueltas y secuencias que mencionan las reglas que aplican."""
    tables: set[str] = set()
    packaged: set[tuple[str, str]] = set()
    standalone: set[str] = set()
    sequences: set[str] = set()
    for rule in rules:
        if not rule["aplica_a_paquete"]:
            continue
        text = " ".join(str(rule.get(key) or "") for key in ("condicion", "regla_api", "descripcion")).upper()
        tables |= {name.upper() for name in rule.get("tablas", [])} | set(TABLE_REFERENCE_RE.findall(text))
        packaged |= set(DOTTED_CALL_RE.findall(text))
        standalone |= {name for name in CALL_RE.findall(text) if name not in NOT_OBJECTS}
        sequences |= set(SEQUENCE_RE.findall(text))
    tables = {name for name in tables if name not in NOT_OBJECTS and re.fullmatch(r"[A-Z][A-Z0-9_$]+", name)}
    standalone -= {package for package, _ in packaged}
    return tables, packaged, standalone, sequences


def read_inventory_tables(run_dir: Path) -> set[str]:
    """Tablas que detectaron las fases inventario y objetos_bd (vacío si aún no se ejecutaron)."""
    names: set[str] = set()
    path = run_dir / INVENTORY_FILE
    if path.exists():
        names |= set(json.loads(path.read_text(encoding="utf-8")).get("tablas", {}))
    pending = run_dir / PENDING_OBJECTS_FILE
    if pending.exists():
        names |= set(json.loads(pending.read_text(encoding="utf-8")).get("tablas_sin_diccionario", []))
    return {name for name in names if re.fullmatch(r"[A-Z][A-Z0-9_$]{2,}", name)}


def build_queries(rules: list[dict], extra_tables: set[str] | None = None) -> list[dict]:
    """Consultas de solo lectura del diccionario; cada una devuelve pocas filas para respetar el tope del MCP.

    Args:
        rules: catálogo de reglas (puede estar vacío si solo se documenta la forma).
        extra_tables: tablas adicionales a las de las reglas, p.ej. las del inventario de la forma.
    """
    tables, packaged, standalone, sequences = referenced_objects(rules)
    tables |= extra_tables or set()
    queries: list[dict] = []
    for chunk in _chunks(sorted(tables), 40):
        names = ", ".join(f"'{name}'" for name in chunk)
        queries.append({"tipo": "columnas", "sql": (
            "SELECT TABLE_NAME, LISTAGG(COLUMN_NAME || DECODE(NULLABLE, 'N', '!', ''), ',') "
            f"WITHIN GROUP (ORDER BY COLUMN_ID) COLS FROM ALL_TAB_COLUMNS WHERE OWNER = '{SCHEMA}' AND TABLE_NAME IN ({names}) "
            "GROUP BY TABLE_NAME"
        )})
    for chunk in _chunks(sorted(tables), 40):
        names = ", ".join(f"'{name}'" for name in chunk)
        queries.append({"tipo": "triggers", "sql": (
            "SELECT TABLE_NAME, TRIGGER_NAME, TRIGGERING_EVENT, TRIGGER_TYPE, STATUS FROM ALL_TRIGGERS "
            f"WHERE TABLE_OWNER = '{SCHEMA}' AND TABLE_NAME IN ({names}) ORDER BY TABLE_NAME, TRIGGER_NAME"
        )})
    by_package: dict[str, list[str]] = {}
    for package, routine in sorted(packaged):
        by_package.setdefault(package, []).append(routine)
    for chunk in _chunks(sorted(by_package.items()), 8):
        clauses = " OR ".join(
            f"(PACKAGE_NAME = '{package}' AND OBJECT_NAME IN ({', '.join(repr(r) for r in routines)}))" for package, routines in chunk
        )
        queries.append({"tipo": "argumentos", "sql": _arguments_sql(clauses)})
    for chunk in _chunks(sorted(standalone), 60):
        clauses = f"(PACKAGE_NAME IS NULL AND OBJECT_NAME IN ({', '.join(repr(name) for name in chunk)}))"
        queries.append({"tipo": "argumentos", "sql": _arguments_sql(clauses)})
    if sequences:
        names = ", ".join(repr(name) for name in sorted(sequences))
        queries.append({"tipo": "secuencias", "sql": (
            f"SELECT SEQUENCE_NAME FROM ALL_SEQUENCES WHERE SEQUENCE_OWNER = '{SCHEMA}' AND SEQUENCE_NAME IN ({names})"
        )})
    return queries


def _arguments_sql(clauses: str) -> str:
    """Consulta compacta de rutinas: una fila por sobrecarga con sus argumentos ya concatenados."""
    return (
        "SELECT PACKAGE_NAME, OBJECT_NAME, NVL(OVERLOAD, '0') OVERLOAD, COUNT(ARGUMENT_NAME) NARGS, "
        "MAX(DECODE(POSITION, 0, DATA_TYPE)) RET, "
        "LISTAGG(CASE WHEN ARGUMENT_NAME IS NOT NULL THEN ARGUMENT_NAME || ' ' || IN_OUT || ' ' || DATA_TYPE END, ', ') WITHIN GROUP (ORDER BY POSITION) ARGS "
        f"FROM ALL_ARGUMENTS WHERE OWNER = '{SCHEMA}' AND DATA_LEVEL = 0 AND ({clauses}) "
        "GROUP BY PACKAGE_NAME, OBJECT_NAME, NVL(OVERLOAD, '0') ORDER BY PACKAGE_NAME, OBJECT_NAME, OVERLOAD"
    )


def _chunks(items: list, size: int) -> list[list]:
    """Divide una lista en tramos de como máximo 'size' elementos."""
    return [items[start : start + size] for start in range(0, len(items), size)]


def run_dictionary(params: RunParams) -> Path:
    """Fase diccionario: escribe las consultas; si ya están los resultados, arma db_dictionary.json.

    Es incremental: si existe `diccionario_resultados_extra.json` (filas de consultas posteriores, p.ej. las tablas que
    `objetos_bd` dejó pendientes) se fusiona con los resultados, y `diccionario_consultas_extra.json` queda con las
    consultas de lo que aún falta (vacío si no falta nada). Con `reusar_diccionario` toma de otra corrida del mismo
    esquema las filas de las tablas que faltan, y no las vuelve a consultar. Si la corrida tiene un diccionario pero no
    resultados crudos (corridas anteriores a esta fase), parte de ese diccionario y conserva sus entradas.
    """
    run_dir = params.run_dir
    rules_path = run_dir / "rules.json"
    rules = load_json_list(rules_path) if rules_path.exists() else []
    results_path = run_dir / RESULTS_FILE
    dictionary_path = run_dir / DICTIONARY_FILE
    if not results_path.exists() and not dictionary_path.exists():
        target = run_dir / QUERIES_FILE
        queries = build_queries(rules, read_inventory_tables(run_dir))
        target.write_text(json.dumps(queries, indent=1, ensure_ascii=False), encoding="utf-8")
        return target
    existing = json.loads(dictionary_path.read_text(encoding="utf-8")) if dictionary_path.exists() else {}
    results = json.loads(results_path.read_text(encoding="utf-8")) if results_path.exists() else results_from_dictionary(existing)
    extra_path = run_dir / EXTRA_RESULTS_FILE
    if extra_path.exists():
        results = merge_results(results, json.loads(extra_path.read_text(encoding="utf-8")))
    if params.reusar_diccionario:
        results = _reuse_from_run(params, rules, results)
    results_path.write_text(json.dumps(results, indent=1, ensure_ascii=False), encoding="utf-8")
    dictionary = preserve_existing(assemble(results), existing)
    dictionary_path.write_text(json.dumps(dictionary, indent=1, ensure_ascii=False), encoding="utf-8")
    _write_missing_queries(run_dir, rules, dictionary)
    return dictionary_path


def _reuse_from_run(params: RunParams, rules: list[dict], results: dict) -> dict:
    """Agrega a los resultados las filas de las tablas que faltan que otra corrida del mismo esquema ya consultó."""
    source_path = FACTORY_ROOT / "runs" / params.reusar_diccionario / RESULTS_FILE
    if not source_path.is_file():
        raise ValueError(f"La corrida {params.reusar_diccionario} no tiene {RESULTS_FILE}")
    wanted = missing_tables(params.run_dir, rules, assemble(results))
    rows = reusable_rows(json.loads(source_path.read_text(encoding="utf-8")), wanted, wanted)
    found = sorted(row["TABLE_NAME"] for row in rows["columnas"]) + sorted(row["SYNONYM_NAME"] for row in rows["sinonimos"])
    _record_reuse(params.run_dir, params.reusar_diccionario, found)
    return merge_results(results, rows)


def _record_reuse(run_dir: Path, source: str, tables: list[str]) -> None:
    """Deja en diccionario_reutilizado.json de dónde salió cada tabla que no se consultó a la base en esta corrida."""
    path = run_dir / REUSED_FILE
    record = json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}
    record[source] = sorted(set(record.get(source, [])) | set(tables))
    path.write_text(json.dumps(record, indent=1, ensure_ascii=False), encoding="utf-8")


def reusable_rows(source: dict, column_tables: set[str], trigger_tables: set[str]) -> dict[str, list[dict]]:
    """Filas que otra corrida del mismo esquema ya consultó, para no volver a consultarlas ni copiarlas a mano.

    Args:
        source: resultados crudos de la otra corrida.
        column_tables: tablas de las que se toman columnas y sinónimos remotos.
        trigger_tables: tablas de las que se toman triggers, solo si la otra corrida los consultó (clave `triggers`)
            y conoce la tabla: sus triggers se consultaron junto con sus columnas.
    """
    known = {row["TABLE_NAME"] for row in source.get("columnas", [])}
    rows = {
        "columnas": [row for row in source.get("columnas", []) if row["TABLE_NAME"] in column_tables],
        "sinonimos": [row for row in source.get("sinonimos", []) if row["SYNONYM_NAME"] in column_tables and row.get("DB_LINK")],
    }
    if "triggers" in source:
        rows["triggers"] = [row for row in source["triggers"] if row["TABLE_NAME"] in trigger_tables & known]
    return rows


def results_from_dictionary(dictionary: dict) -> dict:
    """Resultados crudos equivalentes a un diccionario existente (columnas, secuencias y triggers; las rutinas se conservan aparte)."""
    results: dict[str, list[dict]] = {
        "columnas": [{"TABLE_NAME": table, "COLS": cols} for table, cols in dictionary.get("tablas", {}).items()],
        "secuencias": [{"SEQUENCE_NAME": name} for name in dictionary.get("secuencias", [])],
    }
    if "triggers_bd" in dictionary:
        results["triggers"] = [
            {"TABLE_NAME": table, "TRIGGER_NAME": item["nombre"], "TRIGGERING_EVENT": item["evento"], "TRIGGER_TYPE": item["tipo"], "STATUS": item["estado"]}
            for table, items in dictionary["triggers_bd"].items() for item in items
        ]
    return results


def preserve_existing(new: dict, old: dict) -> dict:
    """Conserva del diccionario anterior lo que los resultados crudos no traen (rutinas y firmas de un diccionario armado a mano, su origen y fecha)."""
    merged = {**new}
    for key in ("tablas", "rutinas", "firmas"):
        if old.get(key):
            merged[key] = {**old[key], **new.get(key, {})}
    if old.get("secuencias"):
        merged["secuencias"] = sorted(set(old["secuencias"]) | set(new.get("secuencias", [])))
    for key in ("origen", "fecha"):
        if key in old:
            merged[key] = old[key]
    return merged


def merge_results(base: dict, extra: dict) -> dict:
    """Une dos juegos de resultados crudos del MCP sin duplicar filas (repetir la fusión no cambia nada).

    Las filas con la misma identidad (tabla, trigger, secuencia o sinónimo) se reemplazan por la más nueva.
    """
    merged = {key: list(rows) for key, rows in base.items()}
    for key, rows in extra.items():
        fields = MERGE_KEYS.get(key)
        current = merged.setdefault(key, [])
        index = {_identity(row, fields): position for position, row in enumerate(current)}
        for row in rows:
            identity = _identity(row, fields)
            if identity in index:
                current[index[identity]] = row
            else:
                index[identity] = len(current)
                current.append(row)
    return merged


def _identity(row: dict, fields: tuple[str, ...] | None) -> tuple | str:
    """Identidad de una fila para fusionar: sus campos clave, o la fila completa si no hay clave."""
    return tuple(row.get(field) for field in fields) if fields else json.dumps(row, sort_keys=True)


def missing_tables(run_dir: Path, rules: list[dict], dictionary: dict) -> set[str]:
    """Tablas que el catálogo, el inventario o `objetos_bd` necesitan y el diccionario aún no resuelve (ni como tabla ni como remota).

    Del catálogo se toma el campo estructurado `tablas` de las reglas que aplican, no las palabras sueltas de su texto.
    """
    needed = read_inventory_tables(run_dir)
    needed |= {name.upper() for rule in rules if rule["aplica_a_paquete"] for name in rule.get("tablas", [])}
    needed = {name for name in needed if re.fullmatch(r"[A-Z][A-Z0-9_$]{2,}", name)}
    return needed - set(dictionary["tablas"]) - set(dictionary.get("remotas", {})) - set(dictionary.get("secuencias", []))


def build_missing_queries(tables: set[str]) -> list[dict]:
    """Consultas solo para las tablas que faltan: columnas, triggers y sinónimos (una tabla sin columnas puede ser un sinónimo por DB link)."""
    queries = build_queries([], tables)
    for chunk in _chunks(sorted(tables), 40):
        names = ", ".join(f"'{name}'" for name in chunk)
        queries.append({"tipo": "sinonimos", "sql": (
            f"SELECT OWNER, SYNONYM_NAME, TABLE_OWNER, TABLE_NAME, DB_LINK FROM ALL_SYNONYMS WHERE SYNONYM_NAME IN ({names})"
        )})
    return queries


def _write_missing_queries(run_dir: Path, rules: list[dict], dictionary: dict) -> None:
    """Escribe diccionario_consultas_extra.json con lo que falta y avisa si algo sigue sin resolverse."""
    missing = missing_tables(run_dir, rules, dictionary)
    queries = build_missing_queries(missing) if missing else []
    (run_dir / EXTRA_QUERIES_FILE).write_text(json.dumps(queries, indent=1, ensure_ascii=False), encoding="utf-8")
    if missing:
        print(f"[AVISO] {len(missing)} tablas sin resolver; consultas en {EXTRA_QUERIES_FILE}. "
              f"Guarda sus filas en {EXTRA_RESULTS_FILE} y repite --fase diccionario", file=sys.stderr)


def assemble(results: dict) -> dict:
    """Arma el diccionario con el formato que leen db_check y los briefs.

    Args:
        results: {"columnas": [{TABLE_NAME, COLS}], "argumentos": [filas de ALL_ARGUMENTS], "secuencias": [{SEQUENCE_NAME}],
            "triggers": [{TABLE_NAME, TRIGGER_NAME, TRIGGERING_EVENT, TRIGGER_TYPE, STATUS}]} (la clave "triggers" es opcional).
    """
    tables = {row["TABLE_NAME"]: row["COLS"] for row in results.get("columnas", [])}
    remote = {name: target for name, target in _remote_tables(results.get("sinonimos", [])).items() if name not in tables}
    compact = [row for row in results.get("argumentos", []) if "ARGS" in row]
    detailed = [row for row in results.get("argumentos", []) if "ARGS" not in row]
    overloads: dict[str, dict[str, list[dict]]] = {}
    for row in detailed:
        overloads.setdefault(_routine_name(row), {}).setdefault(str(row["OVERLOAD"]), []).append(row)
    routines = {name: sorted({_arity(rows) for rows in variants.values()}) for name, variants in overloads.items()}
    signatures = {name: " | ".join(_signature(rows) for rows in variants.values()) for name, variants in overloads.items()}
    for row in compact:
        name = _routine_name(row)
        routines[name] = sorted(set(routines.get(name, [])) | {int(row["NARGS"])})
        signature = f"({row['ARGS'] or ''})" + (f" RETURN {row['RET']}" if row.get("RET") else "")
        signatures[name] = f"{signatures[name]} | {signature}" if name in signatures else signature
    return {
        "origen": f"MCP oracle-sai (solo lectura), ALL_TAB_COLUMNS y ALL_ARGUMENTS, esquema {SCHEMA}",
        "formato_columnas": "NOMBRE! significa NOT NULL",
        "tablas": tables,
        "rutinas": routines,
        "firmas": signatures,
        "secuencias": sorted(row["SEQUENCE_NAME"] for row in results.get("secuencias", [])),
        **({"remotas": remote} if remote else {}),
        **({"triggers_bd": _group_triggers(results["triggers"])} if "triggers" in results else {}),
    }


def _remote_tables(rows: list[dict]) -> dict[str, str]:
    """Sinónimos por DB link: nombre -> destino (esquema.tabla@enlace). De esas tablas no se conocen las columnas."""
    return {
        row["SYNONYM_NAME"]: f"{row['TABLE_OWNER'] + '.' if row.get('TABLE_OWNER') else ''}{row['TABLE_NAME']}@{row['DB_LINK']}"
        for row in rows
        if row.get("DB_LINK")
    }


def _group_triggers(rows: list[dict]) -> dict[str, list[dict]]:
    """Triggers de base de datos por tabla."""
    grouped: dict[str, list[dict]] = {}
    for row in rows:
        grouped.setdefault(row["TABLE_NAME"], []).append({
            "nombre": row["TRIGGER_NAME"], "evento": row["TRIGGERING_EVENT"],
            "tipo": row["TRIGGER_TYPE"], "estado": row["STATUS"],
        })
    return grouped


def _routine_name(row: dict) -> str:
    """Nombre calificado de una rutina: PAQUETE.RUTINA o solo RUTINA si es suelta."""
    return f"{row['PACKAGE_NAME']}.{row['OBJECT_NAME']}" if row.get("PACKAGE_NAME") else row["OBJECT_NAME"]


def _arity(rows: list[dict]) -> int:
    """Cantidad de argumentos de una sobrecarga (sin el valor de retorno, que tiene posición 0 y nombre nulo)."""
    return sum(1 for row in rows if row.get("ARGUMENT_NAME"))


def _signature(rows: list[dict]) -> str:
    """Firma legible de una sobrecarga: argumentos con modo y tipo, y el tipo devuelto si es función."""
    arguments = [f"{row['ARGUMENT_NAME']} {row['IN_OUT']} {row['DATA_TYPE']}" for row in rows if row.get("ARGUMENT_NAME")]
    returned = next((row["DATA_TYPE"] for row in rows if not row.get("ARGUMENT_NAME")), None)
    return f"({', '.join(arguments)})" + (f" RETURN {returned}" if returned else "")
