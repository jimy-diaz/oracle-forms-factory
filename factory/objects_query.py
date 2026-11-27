"""Consultas de solo lectura sobre objetos_bd.json: resolución de llamadas, cascada y efectos acumulados."""
from collections import deque

from factory.plsql_facts import WRITE_PATTERNS, mask_code, table_name


def resolve_call(data: dict, destination: str) -> list[str]:
    """Claves de los objetos que corresponden a una llamada `PAQUETE.RUTINA` o `RUTINA` (todas las sobrecargas)."""
    prefix = f"ROUTINE:{destination.upper()}#"
    return [key for key in data["objetos"] if key.startswith(prefix)]


def triggers_on(data: dict, table: str, operations: set[str] | None = None) -> list[str]:
    """Claves de los triggers analizados de una tabla que se disparan con alguna de las operaciones (o con cualquiera)."""
    keys = []
    for key, record in data["objetos"].items():
        if record["tipo"] != "trigger" or record["tabla"] != table:
            continue
        events = set(record["eventos"])
        wanted = effective_events(operations) if operations else set()
        if not operations or not events or events & wanted:
            keys.append(key)
    return sorted(keys)


def effective_events(operations: set[str]) -> set[str]:
    """Eventos que provoca un conjunto de operaciones (MERGE puede insertar, actualizar y borrar)."""
    events = set(operations) - {"MERGE"}
    return events | ({"INSERT", "UPDATE", "DELETE"} if "MERGE" in operations else set())


def successors(data: dict, key: str) -> list[str]:
    """Objetos a los que llega `key`: rutinas que llama y triggers que disparan sus escrituras."""
    record = data["objetos"][key]
    found: list[str] = []
    for call in record.get("llamadas", []):
        found += resolve_call(data, call["destino"])
    by_table: dict[str, set[str]] = {}
    for op in record["escrituras"]:
        by_table.setdefault(op["tabla"], set()).add(op["operacion"])
    for table, operations in by_table.items():
        found += triggers_on(data, table, operations)
    return sorted(set(found) - {key})


def reachable(data: dict, start: list[str]) -> dict[str, list[str]]:
    """Objetos alcanzables desde las claves dadas, con la ruta de llamadas que lleva a cada uno."""
    paths: dict[str, list[str]] = {key: [key] for key in start if key in data["objetos"]}
    queue = deque(paths)
    while queue:
        current = queue.popleft()
        for nxt in successors(data, current):
            if nxt not in paths:
                paths[nxt] = [*paths[current], nxt]
                queue.append(nxt)
    return paths


def effects(data: dict, start: list[str]) -> dict:
    """Escrituras, confirmaciones y errores acumulados de todo lo que alcanzan los objetos `start`.

    Returns:
        {"escribe": {tabla: operaciones}, "confirma": [...], "errores": [...]}; cada elemento de `confirma` y
        `errores` lleva `objeto`, la `ruta` de llamadas desde el origen y la línea.
    """
    writes: dict[str, set[str]] = {}
    commits: list[dict] = []
    errors: list[dict] = []
    for key, path in reachable(data, start).items():
        record = data["objetos"][key]
        for op in record["escrituras"]:
            writes.setdefault(op["tabla"], set()).add(op["operacion"])
        if not record.get("autonoma"):
            commits += [
                {"tipo": t["tipo"], "linea": t["linea"], "objeto": key, "ruta": path}
                for t in record["transacciones"] if t["tipo"] in ("COMMIT", "ROLLBACK")
            ]
        errors += [{**e, "objeto": key, "ruta": path} for e in record["errores"]]
    return {"escribe": {t: sorted(ops) for t, ops in sorted(writes.items())}, "confirma": commits, "errores": errors}


def label(key: str) -> str:
    """Nombre legible de una clave de objeto (`TRIGGER:X` → `X`, `ROUTINE:P.R#2` → `P.R`)."""
    return key.split(":", 1)[1].split("#")[0]


def entry_points(data: dict) -> list[str]:
    """Rutinas de nivel 0 (las que invoca la forma o el diseño directamente)."""
    return sorted(k for k, r in data["objetos"].items() if r["tipo"] != "trigger" and r["nivel"] == 0)


def design_writes(rules: list[dict], design: dict) -> dict[str, dict]:
    """Tablas que escribe el diseño según las reglas que implementan sus procedimientos.

    Una regla escribe una tabla si su texto contiene `INSERT INTO`, `UPDATE ... SET`, `DELETE FROM` o `MERGE INTO`
    sobre ella, o si es de tipo `persistencia` y la lista en `tablas`.

    Returns:
        {tabla: {"operaciones": [...], "reglas": [...]}}.
    """
    implemented = {rule_id for proc in design.get("procedimientos", []) for rule_id in proc.get("reglas", [])}
    result: dict[str, dict] = {}
    for rule in rules:
        keys = {rule["id"], rule.get("rn_propuesto"), rule.get("doc_rn")}
        if not rule.get("aplica_a_paquete") or (implemented and not keys & implemented):
            continue
        for table, operations in _rule_writes(rule).items():
            entry = result.setdefault(table, {"operaciones": set(), "reglas": []})
            entry["operaciones"] |= operations
            entry["reglas"].append(rule["id"])
    return {t: {"operaciones": sorted(e["operaciones"]), "reglas": sorted(set(e["reglas"]))} for t, e in sorted(result.items())}


def _rule_writes(rule: dict) -> dict[str, set[str]]:
    """Operaciones de escritura por tabla que declara una regla."""
    text = mask_code(" ".join(str(rule.get(key) or "") for key in ("condicion", "regla_api", "descripcion")))[1]
    writes: dict[str, set[str]] = {}
    for operation, pattern in WRITE_PATTERNS:
        for match in pattern.finditer(text):
            writes.setdefault(table_name(match.group(1)), set()).add(operation)
    if not writes and rule.get("tipo") == "persistencia":
        writes = {table.upper(): {"INSERT", "UPDATE"} for table in rule.get("tablas", [])}
    return writes
