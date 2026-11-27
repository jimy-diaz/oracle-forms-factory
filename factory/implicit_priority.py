"""Priorización de las reglas implícitas de la base (sin LLM).

`objetos_resumen` propone cientos de reglas implícitas (552 en AMPRS). Revisarlas una por una no es viable, así que
cada una recibe un puntaje a partir de hechos medidos en `objetos_bd.json`, `db_dictionary.json` y `design.json`:
si el objeto escribe lo que el paquete escribe, si cruza un DB link, si hace COMMIT o ROLLBACK, si el diseño ya lo
menciona, etc. El puntaje solo ordena el trabajo de la persona; no cambia el catálogo.
"""
import json
import re
from pathlib import Path

PRIORITY_HIGH_MIN = 8
PRIORITY_MEDIUM_MIN = 4
TRANSACTION_RE = re.compile(r"\b(COMMIT|ROLLBACK)\b", re.IGNORECASE)
USER_RE = re.compile(r"\b(USER|AUTONOMOUS_TRANSACTION)\b", re.IGNORECASE)

# Motivo -> puntos. Cada motivo suma una sola vez por regla.
WEIGHTS = {
    "escribe_tabla_del_paquete": 3,
    "tabla_remota": 3,
    "commit_o_rollback": 3,
    "objeto_invalido": 2,
    "mencionado_en_diseno": 2,
    "dispara_trigger_de_cascada": 2,
    "lanza_error": 1,
    "usa_user_o_autonoma": 2,
}
REASON_TEXT = {
    "escribe_tabla_del_paquete": "Escribe una tabla que el paquete también escribe",
    "tabla_remota": "Toca una tabla de otra base (DB link)",
    "commit_o_rollback": "Hace COMMIT o ROLLBACK",
    "objeto_invalido": "El objeto está INVALID en la base",
    "mencionado_en_diseno": "El diseño ya menciona al objeto",
    "dispara_trigger_de_cascada": "Su escritura dispara triggers en cascada",
    "lanza_error": "Puede rechazar la operación con RAISE_APPLICATION_ERROR",
    "usa_user_o_autonoma": "Usa USER o transacción autónoma",
}


def _display_name(obj: dict) -> str:
    """Nombre como lo escribe `objetos_resumen`: PAQUETE.RUTINA o solo el nombre."""
    return f"{obj['paquete']}.{obj['nombre']}" if obj.get("paquete") else str(obj["nombre"])


def load_context(run_dir: Path) -> dict | None:
    """Datos de la corrida que alimentan el puntaje; None si falta `objetos_bd.json`."""
    path = run_dir / "objetos_bd.json"
    if not path.exists():
        return None
    objects = json.loads(path.read_text(encoding="utf-8"))
    dictionary_path = run_dir / "db_dictionary.json"
    remote = set(json.loads(dictionary_path.read_text(encoding="utf-8")).get("remotas", {})) if dictionary_path.exists() else set()
    design_path = run_dir / "design.json"
    design_text = design_path.read_text(encoding="utf-8").upper() if design_path.exists() else ""
    by_name: dict[str, dict] = {}
    for key, obj in objects["objetos"].items():
        by_name.setdefault(_display_name(obj).upper(), obj)
        by_name.setdefault(str(obj["nombre"]).upper(), obj)
        by_name.setdefault(key.split(":", 1)[-1].split("#")[0].upper(), obj)
    triggering = {edge["origen"].split(":", 1)[-1].split("#")[0].upper() for edge in objects["cascada"] if edge.get("disparan")}
    return {
        "objetos": by_name, "escritas_forma": set(objects["escrituras_forma"]), "remotas": remote,
        "diseno": design_text, "con_cascada": triggering,
    }


def _object_reasons(obj: dict, name: str, context: dict) -> set[str]:
    """Motivos que salen del objeto mismo."""
    reasons: set[str] = set()
    written = {w["tabla"] for w in obj.get("escrituras") or []}
    read = {r["tabla"] for r in obj.get("lecturas") or []}
    if written & context["escritas_forma"]:
        reasons.add("escribe_tabla_del_paquete")
    if (written | read) & context["remotas"] or obj.get("db_links"):
        reasons.add("tabla_remota")
    if obj.get("transacciones"):
        reasons.add("commit_o_rollback")
    if obj.get("estado") == "INVALID":
        reasons.add("objeto_invalido")
    if obj.get("errores"):
        reasons.add("lanza_error")
    if obj.get("autonoma"):
        reasons.add("usa_user_o_autonoma")
    if name in context["con_cascada"]:
        reasons.add("dispara_trigger_de_cascada")
    return reasons


def score_rule(rule: dict, context: dict) -> tuple[int, list[str]]:
    """Puntaje y motivos de una regla implícita.

    Args:
        rule: propuesta de `objetos_bd_reglas_propuestas.json` (objeto, descripcion, condicion, tablas).
        context: salida de `load_context`.

    Returns:
        Puntaje y lista de motivos en lenguaje de negocio.
    """
    name = str(rule.get("objeto") or "").upper()
    obj = context["objetos"].get(name) or context["objetos"].get(name.split(".")[-1])
    reasons = _object_reasons(obj, name, context) if obj else set()
    tables = set(rule.get("tablas") or [])
    if tables & context["escritas_forma"]:
        reasons.add("escribe_tabla_del_paquete")
    if tables & context["remotas"]:
        reasons.add("tabla_remota")
    text = f"{rule.get('descripcion') or ''} {rule.get('condicion') or ''}"
    if TRANSACTION_RE.search(text):
        reasons.add("commit_o_rollback")
    if USER_RE.search(text):
        reasons.add("usa_user_o_autonoma")
    if name and name.split(".")[-1] in context["diseno"]:
        reasons.add("mencionado_en_diseno")
    return sum(WEIGHTS[r] for r in reasons), [REASON_TEXT[r] for r in sorted(reasons, key=lambda r: -WEIGHTS[r])]


def priority_of(score: int) -> str:
    """Prioridad a partir del puntaje."""
    if score >= PRIORITY_HIGH_MIN:
        return "alta"
    return "media" if score >= PRIORITY_MEDIUM_MIN else "baja"


def render_priority_doc(run_name: str, rows: list[dict]) -> str:
    """PRIORIZACION_REGLAS_IMPLICITAS.md: resumen por prioridad y la lista ordenada por puntaje."""
    counts = {level: sum(1 for r in rows if r["prioridad"] == level) for level in ("alta", "media", "baja")}
    lines = [
        f"# Priorización de reglas implícitas: {run_name}", "",
        f"{len(rows)} reglas: {counts['alta']} alta, {counts['media']} media, {counts['baja']} baja. "
        "El puntaje suma motivos medidos (escritura de tablas del paquete, DB link, COMMIT, estado del objeto, "
        "mención en el diseño) y solo ordena la revisión. Las reglas ya cubiertas por el catálogo no se listan.", "",
        "| Regla | Objeto | Puntaje | Prioridad | Motivos |", "|---|---|---|---|---|",
    ]
    for row in rows:
        lines.append(f"| {row['id']} | {row['objeto']} | {row['puntaje']} | {row['prioridad']} | {'; '.join(row['motivos']) or '-'} |")
    return "\n".join(lines) + "\n"
