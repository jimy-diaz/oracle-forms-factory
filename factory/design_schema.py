"""Validación determinística de design.json contra el catálogo de reglas aprobado."""
import json
import re
from pathlib import Path

CATEGORIAS_CODIGO = frozenset(
    {"OK", "VALIDACION", "NO_ENCONTRADO", "CONFLICTO", "NOTIFICACION", "DEPENDENCIA", "INTERNO"}
)
CLAVES_DISENO = (
    "entrada", "constantes", "codigos", "procedimientos", "transaccion", "decisiones_abiertas",
)
PROC_NAME_RE = re.compile(r"^(PRC|FUN)_[A-Z0-9_]+$")
CONST_NAME_RE = re.compile(r"^C_[A-Z0-9_]+$")
TYPE_NAME_RE = re.compile(r"^T_[A-Z0-9_]+$")
SECCION_PUBLICA = 7
# Granularidad: calibrada con las versiones 1 y 2 del diseño (todas con máximo 3 sentencias SQL por procedimiento y
# hasta 6 reglas en el más grande), que dieron procedimientos de ~30 líneas de mediana. La sección 6 y 7 orquestan.
SECCIONES_ORQUESTACION = (6, 7)
MAX_REGLAS_POR_PROCEDIMIENTO = 5
MAX_SENTENCIAS_SQL = 3


def load_json_object(path: Path) -> dict:
    """Lee un JSON que debe ser un objeto.

    Raises:
        ValueError: si el archivo no existe, no es JSON válido o no es un objeto.
    """
    if not path.exists():
        raise ValueError(f"No existe el archivo esperado: {path.name}")
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as error:
        raise ValueError(f"{path.name} no es JSON válido: {error}") from error
    if not isinstance(data, dict):
        raise ValueError(f"{path.name} debe ser un objeto JSON")
    return data


def validate_design(design: dict, rules: list[dict]) -> list[str]:
    """Valida estructura, unicidad, llamadas y cobertura de reglas.

    Args:
        design: contenido de design.json.
        rules: contenido de rules.json (catálogo aprobado).
    Returns:
        Lista de errores; vacía si el diseño es válido.
    """
    missing = [f"falta la clave '{key}'" for key in CLAVES_DISENO if key not in design]
    if missing:
        return missing
    applicable = {r["rn_propuesto"] for r in rules if r["aplica_a_paquete"]}
    externals = _declared_externals(design)
    return (
        _validate_codes(design["codigos"], applicable)
        + _validate_constants(design["constantes"])
        + _validate_types(design.get("tipos", []))
        + _validate_externals(design.get("dependencias_externas", []), applicable)
        + _validate_procedures(design["procedimientos"], applicable, externals)
        + _validate_coverage(design["procedimientos"], applicable)
    )


def _declared_externals(design: dict) -> set[str]:
    """Llamadas a otros paquetes declaradas en el diseño, como PAQUETE.PROCEDIMIENTO en mayúsculas."""
    return {
        f"{dep.get('paquete', '')}.{dep.get('procedimiento', '')}".upper()
        for dep in design.get("dependencias_externas", [])
        if isinstance(dep, dict)
    }


def _validate_types(types: list[dict]) -> list[str]:
    """Tipos adicionales del paquete (records y colecciones): nombres únicos y definición completa."""
    names = [t.get("nombre") for t in types]
    errors = [f"tipo repetido: {d}" for d in _duplicates(names)]
    for item in types:
        name, kind = item.get("nombre"), item.get("tipo")
        if not TYPE_NAME_RE.match(str(name)):
            errors.append(f"nombre de tipo inválido: {name}")
        if kind == "RECORD" and not item.get("campos"):
            errors.append(f"{name}: un RECORD necesita 'campos' con nombre y tipo")
        elif kind == "TABLE" and not item.get("elemento"):
            errors.append(f"{name}: una colección TABLE necesita 'elemento'")
        elif kind not in ("RECORD", "TABLE"):
            errors.append(f"{name}: tipo debe ser RECORD o TABLE, no '{kind}'")
    return errors


def _validate_externals(dependencies: list[dict], applicable: set[str]) -> list[str]:
    """Llamadas a otros paquetes: cada una con paquete, procedimiento y reglas existentes."""
    errors: list[str] = []
    for dep in dependencies:
        label = f"{dep.get('paquete')}.{dep.get('procedimiento')}"
        if not dep.get("paquete") or not dep.get("procedimiento"):
            errors.append(f"dependencia externa sin paquete o procedimiento: {label}")
        errors += [f"{label}: regla desconocida {rn}" for rn in dep.get("reglas", []) if rn not in applicable]
    return errors


def _duplicates(values: list) -> list:
    """Valores repetidos de una lista, sin repetir el aviso."""
    return sorted({value for value in values if values.count(value) > 1}, key=str)


def _validate_codes(codes: list[dict], applicable: set[str]) -> list[str]:
    """Códigos únicos, constantes bien nombradas, categorías válidas, reglas existentes."""
    errors = [f"código repetido: {d}" for d in _duplicates([c.get("codigo") for c in codes])]
    errors += [f"constante de código repetida: {d}" for d in _duplicates([c.get("constante") for c in codes])]
    for code in codes:
        label = code.get("constante")
        if not CONST_NAME_RE.match(str(label)):
            errors.append(f"constante de código inválida: {label}")
        if code.get("categoria") not in CATEGORIAS_CODIGO:
            errors.append(f"{label}: categoría inválida '{code.get('categoria')}'")
        errors += [f"{label}: regla desconocida {rn}" for rn in code.get("reglas", []) if rn not in applicable]
    return errors


def _validate_constants(constants: list[dict]) -> list[str]:
    """Nombres de constantes válidos y únicos."""
    names = [c.get("nombre") for c in constants]
    errors = [f"constante repetida: {d}" for d in _duplicates(names)]
    return errors + [f"nombre de constante inválido: {n}" for n in names if not CONST_NAME_RE.match(str(n))]


def _validate_procedures(procedures: list[dict], applicable: set[str], externals: set[str]) -> list[str]:
    """Nombres, secciones, reglas existentes y llamadas hacia secciones iguales o menores."""
    by_name = {p.get("nombre"): p for p in procedures}
    errors = [f"procedimiento repetido: {d}" for d in _duplicates([p.get("nombre") for p in procedures])]
    for proc in procedures:
        errors += _validate_procedure(proc, by_name, applicable, externals)
    return errors


def _validate_procedure(proc: dict, by_name: dict[str, dict], applicable: set[str], externals: set[str]) -> list[str]:
    """Validaciones de un procedimiento individual."""
    name, section = proc.get("nombre"), proc.get("seccion")
    errors: list[str] = []
    if not PROC_NAME_RE.match(str(name)):
        errors.append(f"nombre de procedimiento inválido: {name}")
    if not isinstance(section, int) or not 1 <= section <= SECCION_PUBLICA:
        return errors + [f"{name}: sección inválida '{section}'"]
    if (proc.get("visibilidad") == "publico") != (section == SECCION_PUBLICA):
        errors.append(f"{name}: solo la sección {SECCION_PUBLICA} es pública")
    errors += [f"{name}: regla desconocida {rn}" for rn in proc.get("reglas", []) if rn not in applicable]
    errors += _validate_granularity(proc, section)
    for callee in proc.get("llama_a", []):
        if str(callee).upper() in externals:
            continue
        target = by_name.get(callee)
        if target is None:
            errors.append(f"{name}: llama a '{callee}' que no está definido")
        elif isinstance(target.get("seccion"), int) and target["seccion"] > section:
            errors.append(f"{name} (sección {section}) llama a {callee} (sección {target['seccion']})")
    return errors


def _validate_granularity(proc: dict, section: int) -> list[str]:
    """Límite de reglas y de sentencias SQL por procedimiento, para que el diseño sea estable y legible."""
    name, statements = proc.get("nombre"), proc.get("sentencias_sql")
    errors: list[str] = []
    valid_count = isinstance(statements, int) and not isinstance(statements, bool)
    if not valid_count or not 0 <= statements <= MAX_SENTENCIAS_SQL:
        errors.append(
            f"{name}: sentencias_sql debe ser un entero entre 0 y {MAX_SENTENCIAS_SQL}; "
            "si necesita más, divídelo en procedimientos por responsabilidad (cargar, validar, calcular, insertar)"
        )
    rule_count = len(proc.get("reglas", []))
    if section not in SECCIONES_ORQUESTACION and rule_count > MAX_REGLAS_POR_PROCEDIMIENTO:
        errors.append(
            f"{name}: implementa {rule_count} reglas (máximo {MAX_REGLAS_POR_PROCEDIMIENTO}); "
            "divídelo en procedimientos más pequeños, cada uno con una responsabilidad"
        )
    return errors


def _validate_coverage(procedures: list[dict], applicable: set[str]) -> list[str]:
    """Toda regla que aplica debe estar en al menos un procedimiento."""
    covered = {rn for proc in procedures for rn in proc.get("reglas", [])}
    return [f"{rn}: regla que aplica pero ningún procedimiento la implementa" for rn in sorted(applicable - covered)]
