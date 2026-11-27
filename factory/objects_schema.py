"""Validación de la salida del agente `factory-objects` contra los hechos de objetos_bd.json."""
import json
import re
from pathlib import Path

SUMMARY_FIELDS = frozenset({"objeto", "descripcion", "efecto_en_forma", "reglas_implicitas"})
RULE_FIELDS = frozenset({"descripcion", "condicion", "tablas", "fuente"})
LINES_RE = re.compile(r"^L(\d+)-L(\d+)$")
MAX_TEXT = 700


def load_summary_list(path: Path) -> list[dict]:
    """Lista JSON escrita por el agente.

    Raises:
        ValueError: si el archivo no existe, no es JSON o no es una lista de objetos.
    """
    if not path.exists():
        raise ValueError(f"El agente no escribió {path.name}")
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        raise ValueError(f"{path.name} no es JSON válido: {error}") from error
    if not isinstance(data, list) or not all(isinstance(item, dict) for item in data):
        raise ValueError(f"{path.name} debe ser una lista de objetos")
    return data


def object_tables(record: dict) -> set[str]:
    """Tablas que el objeto toca según sus hechos (escrituras, lecturas y la tabla del trigger)."""
    tables = {op["tabla"] for op in record["escrituras"]} | {op["tabla"] for op in record["lecturas"]}
    return tables | ({record["tabla"]} if record.get("tabla") else set())


def validate_summary(items: list[dict], expected_keys: list[str], objects: dict[str, dict]) -> list[str]:
    """Errores de una salida del agente: objetos faltantes o repetidos, campos, tablas y líneas fuera de los hechos.

    Args:
        items: lista que escribió el agente.
        expected_keys: claves del lote, en orden.
        objects: objetos de objetos_bd.json por clave.
    """
    keys = [str(item.get("objeto")) for item in items]
    errors = [f"{key}: falta en la salida" for key in expected_keys if key not in keys]
    errors += [f"{key}: no pertenece al lote o está repetido" for key in dict.fromkeys(keys) if key not in expected_keys or keys.count(key) > 1]
    for item in items:
        key = str(item.get("objeto"))
        if key in objects:
            errors += _validate_item(item, key, objects[key])
    return errors


def _validate_item(item: dict, key: str, record: dict) -> list[str]:
    """Errores de un objeto de la salida."""
    errors = [f"{key}: campo '{name}' no permitido" for name in item if name not in SUMMARY_FIELDS]
    errors += [f"{key}: falta '{name}'" for name in SUMMARY_FIELDS if name not in item]
    for name in ("descripcion", "efecto_en_forma"):
        value = item.get(name)
        if not isinstance(value, str) or not value.strip() or len(value) > MAX_TEXT:
            errors.append(f"{key}: '{name}' debe ser texto de 1 a {MAX_TEXT} caracteres")
    rules = item.get("reglas_implicitas")
    if not isinstance(rules, list):
        return [*errors, f"{key}: 'reglas_implicitas' debe ser una lista"]
    for position, rule in enumerate(rules, start=1):
        errors += _validate_rule(rule, f"{key} regla {position}", record)
    return errors


def _validate_rule(rule: object, label: str, record: dict) -> list[str]:
    """Errores de una regla implícita: campos, tablas conocidas y rango de líneas dentro del objeto."""
    if not isinstance(rule, dict):
        return [f"{label}: debe ser un objeto"]
    errors = [f"{label}: campo '{name}' no permitido" for name in rule if name not in RULE_FIELDS]
    errors += [f"{label}: falta '{name}'" for name in RULE_FIELDS if name not in rule]
    for name in ("descripcion", "condicion"):
        if not isinstance(rule.get(name), str) or not rule[name].strip():
            errors.append(f"{label}: '{name}' debe ser texto")
    tables = rule.get("tablas")
    if not isinstance(tables, list) or not all(isinstance(t, str) for t in tables):
        errors.append(f"{label}: 'tablas' debe ser una lista de nombres")
    else:
        unknown = sorted({t.upper() for t in tables} - object_tables(record))
        errors += [f"{label}: la tabla {name} no figura en los hechos del objeto" for name in unknown]
    errors += _validate_lines(rule.get("fuente"), label, record)
    return errors


def _validate_lines(value: object, label: str, record: dict) -> list[str]:
    """El rango `L<a>-L<b>` debe estar dentro de las líneas del objeto."""
    match = LINES_RE.match(str(value or ""))
    if not match:
        return [f"{label}: 'fuente' debe tener el formato L<inicio>-L<fin>"]
    first, last = int(match.group(1)), int(match.group(2))
    low, high = record["fuente"]["linea_inicio"], record["fuente"]["linea_fin"]
    if first > last or first < low or last > high:
        return [f"{label}: 'fuente' L{first}-L{last} queda fuera de las líneas del objeto (L{low}-L{high})"]
    return []
