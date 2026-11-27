"""PREGUNTAS_NEGOCIO.md: las preguntas abiertas agrupadas por responsable, listas para enviar (sin LLM)."""
from datetime import date

OWNER_TITLES = (("negocio", "Negocio"), ("arquitectura", "Arquitectura"), ("dba", "DBA"), ("otros", "Otros"))
PRIORITY_ORDER = {"alta": 0, "media": 1, "baja": 2}
IMPLICIT_KIND = "regla_implicita"


def render_questions_doc(run_name: str, questions: list[dict]) -> str:
    """Documento con las preguntas abiertas (sin las reglas implícitas, que se resumen en un conteo)."""
    open_questions = [q for q in questions if q["estado"] == "abierta"]
    explicit = [q for q in open_questions if q["tipo"] != IMPLICIT_KIND]
    implicit = len(open_questions) - len(explicit)
    lines = [
        f"# Preguntas abiertas: {run_name}\n",
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}  ",
        f"**Preguntas abiertas:** {len(explicit)}. Reglas implícitas de triggers por confirmar: {implicit} (ver el tablero).\n",
        "> Responsable y prioridad son una sugerencia por palabras clave; se corrigen en el tablero.\n",
    ]
    for owner, title in OWNER_TITLES:
        group = sorted((q for q in explicit if q["responsable"] == owner), key=lambda q: (PRIORITY_ORDER[q["prioridad"]], q["ref"]))
        if not group:
            continue
        lines.append(f"## {title} ({len(group)})\n")
        lines += [_item(question) for question in group]
    return "\n".join(lines) + "\n"


def _item(question: dict) -> str:
    """Una pregunta en formato de lista."""
    rules = f" Reglas: {', '.join(question['reglas'])}." if question["reglas"] else ""
    proposal = f"\n  - Propuesta: {question['propuesta']}" if question["propuesta"] else ""
    return (
        f"- **{question['ref']}** [{question['prioridad']}] {question['pregunta']}{proposal}\n"
        f"  - Origen: {question['origen']}.{rules}  \n  - Respuesta: ______________________\n"
    )
