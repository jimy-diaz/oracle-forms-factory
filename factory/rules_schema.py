"""Validación determinística de los archivos JSON que producen los agentes."""
import json
from pathlib import Path

TIPOS_REGLA = frozenset(
    {
        "precondicion", "validacion_campo", "calculo", "estado", "persistencia",
        "integracion", "seguridad", "auditoria", "ui",
    }
)
CONFIANZA = frozenset({"alta", "media", "baja"})
CAMPOS_RAW = (
    "id", "doc_rn", "novedades", "tipo", "descripcion", "condicion", "mensaje",
    "origen", "fuente", "tablas", "en_catalogo_doc", "vigente", "confianza",
)
PREFIJOS_FUENTE = ("fmt:", "doc:", "req:")
MODOS_APLICACION = frozenset({"directa", "adaptada", "descartada"})
CAMPOS_CLASIFICADOS = CAMPOS_RAW + (
    "modo_aplicacion", "aplica_a_paquete", "regla_api", "motivo", "rn_propuesto", "orden",
)


def load_json_list(path: Path) -> list[dict]:
    """Lee un JSON que debe ser una lista de objetos.

    Raises:
        ValueError: si el archivo no existe, no es JSON válido o no es una lista.
    """
    if not path.exists():
        raise ValueError(f"No existe el archivo esperado: {path.name}")
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        raise ValueError(f"{path.name} no es JSON válido: {error}") from error
    if not isinstance(data, list) or not all(isinstance(item, dict) for item in data):
        raise ValueError(f"{path.name} debe ser una lista de objetos")
    return data


def validate_rules(rules: list[dict], required: tuple[str, ...], novedades: tuple[str, ...]) -> list[str]:
    """Valida campos obligatorios, enumeraciones e ids únicos.

    Returns:
        Lista de errores; vacía si todo es válido.
    """
    errors: list[str] = []
    seen_ids: set[str] = set()
    for position, rule in enumerate(rules):
        label = rule.get("id", f"#{position}")
        errors += [f"{label}: falta el campo '{k}'" for k in required if k not in rule]
        errors += _validate_values(label, rule, novedades)
        if label in seen_ids:
            errors.append(f"{label}: id duplicado")
        seen_ids.add(label)
    return errors


def _validate_values(label: str, rule: dict, novedades: tuple[str, ...]) -> list[str]:
    """Valida los valores enumerados de una regla."""
    errors: list[str] = []
    if rule.get("tipo") not in TIPOS_REGLA:
        errors.append(f"{label}: tipo inválido '{rule.get('tipo')}'")
    if rule.get("confianza") not in CONFIANZA:
        errors.append(f"{label}: confianza inválida '{rule.get('confianza')}'")
    if not str(rule.get("fuente", "")).startswith(PREFIJOS_FUENTE):
        errors.append(f"{label}: fuente debe iniciar con {', '.join(PREFIJOS_FUENTE)}")
    declared = rule.get("novedades")
    if not isinstance(declared, list) or not declared or not set(declared) <= set(novedades):
        errors.append(f"{label}: novedades debe ser una lista no vacía dentro de {list(novedades)}")
    return errors


def _duplicate_rn(rules: list[dict]) -> list[str]:
    """Etiquetas rn_propuesto repetidas entre reglas que aplican (el diseño y los briefs las usan como llave)."""
    tags = [str(rule.get("rn_propuesto")) for rule in rules if rule.get("aplica_a_paquete")]
    repeated = sorted({tag for tag in tags if tags.count(tag) > 1})
    return [
        f"rn_propuesto repetido '{tag}': agrega un sufijo distinto a cada regla (p.ej. {tag}-A, {tag}-B)"
        for tag in repeated
    ]


def validate_classification(rules: list[dict]) -> list[str]:
    """Valida la coherencia de modo_aplicacion, aplica_a_paquete y regla_api, y la unicidad de rn_propuesto."""
    errors: list[str] = _duplicate_rn(rules)
    for rule in rules:
        label, mode = rule.get("id"), rule.get("modo_aplicacion")
        if mode not in MODOS_APLICACION:
            errors.append(f"{label}: modo_aplicacion inválido '{mode}'")
            continue
        if rule.get("aplica_a_paquete") != (mode != "descartada"):
            errors.append(f"{label}: aplica_a_paquete no es coherente con modo_aplicacion '{mode}'")
        if mode == "adaptada" and not str(rule.get("regla_api") or "").strip():
            errors.append(f"{label}: una regla adaptada requiere regla_api")
    return errors


def validate_classified_covers_raw(raw: list[dict], classified: list[dict]) -> list[str]:
    """Verifica que toda regla cruda aparezca en la salida clasificada."""
    raw_ids = {rule.get("id") for rule in raw}
    classified_ids = {rule.get("id") for rule in classified}
    return [f"{missing}: no fue clasificada" for missing in sorted(raw_ids - classified_ids)]


DELTA_FIELDS = ("modo_aplicacion", "aplica_a_paquete", "regla_api", "motivo", "rn_propuesto", "orden")


def delta_errors(raw: list[dict], delta: list[dict]) -> list[str]:
    """Campos nuevos completos, un registro por regla de entrada y sin ids inventados."""
    errors = [f"{item.get('id', '?')}: falta el campo '{key}'" for item in delta for key in DELTA_FIELDS if key not in item]
    raw_ids, delta_ids = [r["id"] for r in raw], [d.get("id") for d in delta]
    errors += [f"{rule_id}: no fue clasificada" for rule_id in raw_ids if rule_id not in delta_ids]
    errors += [f"{rule_id}: id desconocido" for rule_id in dict.fromkeys(delta_ids) if rule_id not in raw_ids]
    errors += [f"{rule_id}: clasificada más de una vez" for rule_id in dict.fromkeys(delta_ids) if delta_ids.count(rule_id) > 1]
    return errors


def merge_classification(raw: list[dict], delta: list[dict]) -> list[dict]:
    """Une cada regla cruda (sin tocarla) con su clasificación, conservando el orden de rules_raw."""
    by_id = {item["id"]: item for item in delta}
    return [{**rule, **{key: by_id[rule["id"]][key] for key in DELTA_FIELDS}} for rule in raw]
