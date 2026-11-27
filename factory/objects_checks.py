"""Controles de `verify` contra los objetos de base de datos (objetos_bd.json): triggers y rutinas que el diseño toca.

Todos son de solo lectura y no usan LLM. Por defecto son avisos; para convertir un control en hallazgo que bloquea,
agrega su código a `BLOCKING`.
"""
import json
from collections.abc import Callable

from factory.config import RunParams
from factory.db_dictionary import DICTIONARY_FILE
from factory.objects_phase import OBJECTS_FILE
from factory.objects_query import design_writes, effects, label, reachable, resolve_call, triggers_on

BLOCKING: frozenset[str] = frozenset()
MAX_LISTED = 8
MAX_WRITERS = 3
NOT_RUN = "Objetos de base de datos NO verificados: falta objetos_bd.json (ejecuta --fase objetos_bd)"


def check_objects(
    params: RunParams, design: dict, rules: list[dict], body: str, updated_columns: Callable[[str, str], set[str]],
) -> tuple[list[str], list[str]]:
    """Ejecuta los controles OBJ-00 a OBJ-08.

    Args:
        params: parámetros de la corrida.
        design: diseño aprobado.
        rules: catálogo de reglas.
        body: cuerpo del paquete generado.
        updated_columns: función `(código, tabla) -> columnas que un UPDATE asigna`, la misma que usa `verify`.
    Returns:
        (hallazgos que bloquean, avisos).
    """
    path = params.run_dir / OBJECTS_FILE
    if not path.exists():
        return [], [NOT_RUN]
    data = json.loads(path.read_text(encoding="utf-8"))
    writes = design_writes(rules, design)
    entries = _design_entry_points(data)
    start = _start_points(data, writes, entries)
    findings = [
        *_missing_design_calls(data, design),
        *_duplicated_by_trigger(data, writes),
        *_hidden_commits(data, entries, design),
        *_overwritten_columns(data, writes, body, updated_columns),
        *_unmapped_errors(data, start, body),
        *_invalid_objects(data, start),
        *_user_auditing(data, writes),
        *_stale_sources(data),
        *_remote_writes(_remote_tables(params), data, writes, start, design),
    ]
    blocking = [item for item in findings if item.split(" ", 1)[0] in BLOCKING]
    return blocking, [item for item in findings if item not in blocking]


def _start_points(data: dict, writes: dict[str, dict], entries: list[str]) -> list[str]:
    """Desde dónde se calcula todo lo alcanzable: las rutinas que llama el diseño y los triggers que disparan sus escrituras.

    Args:
        data: contenido de objetos_bd.json.
        writes: tablas que escribe el diseño, como las devuelve `design_writes` ({tabla: {"operaciones": [...], "reglas": [...]}}).
        entries: rutinas de nivel 0 que llama el diseño.
    """
    fired = {key for table, info in writes.items() for key in triggers_on(data, table, set(info["operaciones"]))}
    return sorted(set(entries) | fired)


def _design_entry_points(data: dict) -> list[str]:
    """Rutinas que el análisis marcó como llamadas por el diseño."""
    return sorted(k for k, r in data["objetos"].items() if r["tipo"] != "trigger" and r["nivel"] == 0 and r["origen"].startswith("diseño"))


def _remote_tables(params: RunParams) -> dict[str, str]:
    """Tablas que el diccionario marca como remotas (sinónimo por DB link): nombre -> destino. Vacío si no hay diccionario."""
    path = params.run_dir / DICTIONARY_FILE
    return json.loads(path.read_text(encoding="utf-8")).get("remotas", {}) if path.exists() else {}


def _remote_writes(remote: dict[str, str], data: dict, writes: dict[str, dict], start: list[str], design: dict) -> list[str]:
    """OBJ-08: lo que el diseño escribe, o lo que sus triggers y rutinas escriben, vive en otra base de datos (DB link).

    La transacción del paquete abarca entonces dos bases: el COMMIT confirma en ambas y una falla del enlace puede hacer
    fallar una operación que el diseño trata como local. No avisa por lo que la sección de transacción del diseño ya nombra.
    Se consideran tablas remotas las del diccionario y los objetos que declaran un DB link en su código.
    """
    found: dict[str, set[str]] = {}
    for table in writes:
        if table in remote:
            found.setdefault(table, set()).add("el diseño")
    for key in reachable(data, start):
        record = data["objetos"][key]
        remote_written = {op["tabla"] for op in record["escrituras"] if op["tabla"] in remote}
        for table in remote_written:
            found.setdefault(table, set()).add(label(key))
        if not remote_written:
            for link in record.get("db_links") or []:
                found.setdefault(link, set()).add(label(key))
    transaction = str(design.get("transaccion", "")).upper()
    pending = {name: who for name, who in found.items() if name.upper() not in transaction}
    if not pending:
        return []
    items = [f"{_target(name, remote)} por {_short(sorted(who), MAX_WRITERS)}" for name, who in sorted(pending.items())]
    return [
        f"OBJ-08 escritura_remota: la transacción llega a otra base de datos por DB link ({_short(items)}); el COMMIT confirma en ambas "
        "y una falla del enlace puede hacer fallar la operación. Confirma el comportamiento con el DBA y nombra la tabla remota en la sección de transacción del diseño"
    ]


def _target(name: str, remote: dict[str, str]) -> str:
    """Descripción de una tabla remota con su destino, o del enlace si solo se conoce el enlace."""
    return f"{name} -> {remote[name]}" if name in remote else f"enlace {name}"


def _short(items: list[str], limit: int = MAX_LISTED) -> str:
    """Lista corta para un mensaje."""
    shown = ", ".join(items[:limit])
    return shown + (f" y {len(items) - limit} más" if len(items) > limit else "")


def _missing_design_calls(data: dict, design: dict) -> list[str]:
    """OBJ-00: rutinas externas del diseño que objetos_bd.json no analizó (se generó antes del diseño)."""
    names = {c.upper() for p in design.get("procedimientos", []) for c in p.get("llama_a", []) if "." in str(c)}
    missing = sorted(n for n in names if not resolve_call(data, n) and not any(s["objeto"].startswith(f"ROUTINE:{n}") for s in data["no_analizados"]))
    if not missing:
        return []
    return [f"OBJ-00 sin_analizar: el diseño llama a {_short(missing)} y objetos_bd.json no las incluye; vuelve a ejecutar --fase objetos_bd"]


def _duplicated_by_trigger(data: dict, writes: dict[str, dict]) -> list[str]:
    """OBJ-01: el diseño escribe una tabla que un trigger de otra tabla escrita por el diseño también escribe."""
    findings: list[str] = []
    for table, info in writes.items():
        for key in triggers_on(data, table, set(info["operaciones"])):
            fired_writes = {op["tabla"] for op in data["objetos"][key]["escrituras"]}
            for target in sorted((fired_writes & set(writes)) - {table}):
                findings.append(
                    f"OBJ-01 duplica_trigger: el diseño escribe {target} (reglas {_short(writes[target]['reglas'])}) y el trigger "
                    f"{label(key)} de {table} también la escribe; confirma que no se duplica el registro"
                )
    return findings


def _hidden_commits(data: dict, entries: list[str], design: dict) -> list[str]:
    """OBJ-02: rutinas externas alcanzables con COMMIT o ROLLBACK que la sección de transacción del diseño no nombra."""
    transaction = str(design.get("transaccion", "")).upper()
    findings: list[str] = []
    for key in entries:
        commits = effects(data, [key])["confirma"]
        name = label(key)
        if commits and name not in transaction and name.split(".")[-1] not in transaction:
            where = commits[0]
            findings.append(
                f"OBJ-02 commit_oculto: {name} confirma o deshace la transacción ({where['tipo']} en {label(where['objeto'])} "
                f"L{where['linea']}) y la sección de transacción del diseño no la menciona"
            )
    return findings


def _overwritten_columns(data: dict, writes: dict[str, dict], body: str, updated_columns: Callable[[str, str], set[str]]) -> list[str]:
    """OBJ-03: columnas que el paquete asigna en un UPDATE y que un trigger BEFORE de la tabla reasigna."""
    findings: list[str] = []
    for table, info in writes.items():
        if "UPDATE" not in info["operaciones"]:
            continue
        mine = updated_columns(body, table)
        for key in triggers_on(data, table, {"UPDATE"}):
            record = data["objetos"][key]
            overwritten = sorted(mine & set(record["columnas_nuevas_asignadas"])) if record["momento"] == "BEFORE" else []
            if overwritten:
                findings.append(f"OBJ-03 columna_sobrescrita: el trigger {label(key)} reasigna {', '.join(overwritten)} de {table}, que el paquete también actualiza")
    return findings


def _unmapped_errors(data: dict, start: list[str], body: str) -> list[str]:
    """OBJ-04: errores de aplicación de la base que el paquete no contempla (ni por código ni por SQLCODE)."""
    if not start:
        return []
    upper = body.upper()
    handles_any = "SQLCODE" in upper or "EXCEPTION_INIT" in upper
    seen: dict[int, str] = {}
    for error in effects(data, start)["errores"]:
        seen.setdefault(error["codigo"], label(error["objeto"]))
    missing = {code: obj for code, obj in seen.items() if str(code) not in upper and not handles_any}
    if not missing:
        return []
    items = [f"{code} ({obj})" for code, obj in sorted(missing.items())]
    return [f"OBJ-04 error_no_mapeado: la base puede lanzar {_short(items)} y el paquete no usa SQLCODE ni esos códigos"]


def _invalid_objects(data: dict, start: list[str]) -> list[str]:
    """OBJ-05: objetos alcanzables que figuran INVALID en la base."""
    invalid = sorted(label(k) for k in reachable(data, start) if data["objetos"][k]["estado"] == "INVALID")
    return [f"OBJ-05 objeto_invalido: {_short(invalid)} figuran INVALID en la base"] if invalid else []


def _user_auditing(data: dict, writes: dict[str, dict]) -> list[str]:
    """OBJ-06: triggers de tablas que el diseño escribe y que registran USER (la cuenta de conexión, no la persona)."""
    found = sorted({
        f"{label(key)} ({table})" for table, info in writes.items() for key in triggers_on(data, table, set(info["operaciones"]))
        if data["objetos"][key]["usa_user"]
    })
    return [f"OBJ-06 usa_user: {_short(found)} registran USER o SYS_CONTEXT('USERENV'); la auditoría llevará la cuenta de conexión"] if found else []


def _stale_sources(data: dict) -> list[str]:
    """OBJ-07: objetos cuya fecha de DDL en la base es posterior a la del archivo del repositorio."""
    stale = sorted(
        label(k) for k, r in data["objetos"].items()
        if r.get("fecha_ddl") and r["fuente"]["modificado"] and r["fecha_ddl"] > r["fuente"]["modificado"][:19]
    )
    return [
        f"OBJ-07 fuente_desactualizada: {_short(stale)} tienen en la base una fecha DDL posterior al último commit de su archivo; "
        "pueden ser cambios reales o solo recompilaciones. Compara con oracle-sai::get_source antes de confiar en su análisis"
    ] if stale else []
