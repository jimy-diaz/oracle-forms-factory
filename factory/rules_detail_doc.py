"""DETALLE_REGLAS.md: una ficha por regla, con su trazabilidad (sin LLM).

Complementa a REGLAS_CONSOLIDADAS.md, que es el resumen. Cada ficha cruza la regla con lo que ya existe en la corrida:
el procedimiento del diseño que la implementa, las preguntas abiertas del diseño que la citan y las decisiones del
aprobador que la mencionan.
"""
import json
import re
from pathlib import Path

from factory.rule_titles import rule_label, rule_title, slugify

DETAIL_DOC = "DETALLE_REGLAS.md"
SUMMARY_DOC = "REGLAS_CONSOLIDADAS.md"
RULE_REF_RE = re.compile(r"RN-[A-Z0-9]+(?:-[A-Z0-9]+)*")
DECISION_HEADING_RE = re.compile(r"(?m)^### (.+)$")
QUESTION_TITLE_MAX = 90
NO_SCOPE = "Sin alcance"


def decision_references(text: str) -> dict[str, list[str]]:
    """Reglas que cita cada decisión del aprobador: etiqueta de regla -> títulos de decisión, en orden de aparición."""
    references: dict[str, list[str]] = {}
    parts = DECISION_HEADING_RE.split(text)
    for title, body in zip(parts[1::2], parts[2::2]):
        for label in dict.fromkeys(RULE_REF_RE.findall(f"{title}\n{body}")):
            references.setdefault(label, []).append(title.strip())
    return references


def trace_references(run_dir: Path) -> dict[str, dict[str, list[str]]]:
    """Por etiqueta de regla: procedimientos del diseño, preguntas abiertas del diseño y decisiones del aprobador."""
    trace: dict[str, dict[str, list[str]]] = {}

    def add(label: str, kind: str, value: str) -> None:
        values = trace.setdefault(label, {"procedimientos": [], "preguntas": [], "decisiones": []})[kind]
        if value not in values:
            values.append(value)

    design_path = run_dir / "design.json"
    if design_path.exists():
        design = json.loads(design_path.read_text(encoding="utf-8"))
        for procedure in design.get("procedimientos", []):
            for label in procedure.get("reglas", []):
                add(label, "procedimientos", procedure["nombre"])
        for question in design.get("decisiones_abiertas", []):
            title = re.sub(r"\s+", " ", question["pregunta"])[:QUESTION_TITLE_MAX].rstrip()
            for label in question.get("reglas") or []:
                add(label, "preguntas", f"{question['id']}: {title}")
    decisions_path = run_dir / "decisiones_aprobador.md"
    if decisions_path.exists():
        for label, titles in decision_references(decisions_path.read_text(encoding="utf-8")).items():
            for title in titles:
                add(label, "decisiones", title)
    return trace


def _code_block(condition: object) -> str:
    """Condición en un bloque de código, conservando sus saltos de línea."""
    text = str(condition or "").strip().replace("```", "'''")
    return f"```sql\n{text}\n```" if text else ""


def _line(label: str, value: object) -> str:
    """Línea `**Etiqueta:** valor`, o vacío si no hay valor."""
    if isinstance(value, (list, tuple)):
        value = ", ".join(str(item) for item in value)
    return f"**{label}:** {value}" if str(value or "").strip() else ""


def _list_line(label: str, items: list[str], code: bool) -> str:
    """Línea con una lista de elementos, en formato de código o de texto."""
    return _line(label, ", ".join(f"`{item}`" for item in items) if code else "; ".join(items)) if items else ""


def _card(rule: dict, overrides: dict[str, str], trace: dict[str, dict[str, list[str]]]) -> str:
    """Ficha de una regla: encabezado, texto, condición y trazabilidad, separados por una línea en blanco."""
    label = rule_label(rule)
    refs = trace.get(label, {})
    meta = " · ".join(part for part in (
        f"`{rule.get('tipo')}`", f"`{rule.get('modo_aplicacion')}`", f"confianza {rule.get('confianza')}",
        ", ".join(rule.get("novedades") or []), "no vigente" if rule.get("vigente") is False else "",
    ) if part)
    adapted = rule.get("regla_api") if rule.get("modo_aplicacion") == "adaptada" else ""
    source = " · ".join(part for part in (str(rule.get("origen") or ""), f"`{rule['fuente']}`" if rule.get("fuente") else "") if part)
    text = [_line("Descripción", rule.get("descripcion")), _line("En la API", adapted), _line("Por qué se clasificó así", rule.get("motivo"))]
    code = _code_block(rule.get("condicion"))
    facts = [
        _line("Mensaje al usuario", rule.get("mensaje")), _line("Origen en la forma", source),
        _list_line("Tablas", [str(name) for name in rule.get("tablas") or []], True),
        _list_line("Se implementa en", refs.get("procedimientos", []), True),
        _list_line("Preguntas abiertas", refs.get("preguntas", []), False),
        _list_line("Decisiones del aprobador", refs.get("decisiones", []), False),
    ]
    blocks = [
        f"### {label} · {rule_title(rule, overrides)}", meta, "\n".join(line for line in text if line),
        f"**Condición en la forma:**\n{code}" if code else "", "\n".join(line for line in facts if line),
    ]
    return "\n\n".join(block for block in blocks if block)

def _group_by_scope(rules: list[dict], scope_order: tuple[str, ...]) -> list[tuple[str, list[dict]]]:
    """Reglas agrupadas por su primera funcionalidad o novedad, en el orden del alcance de la corrida."""
    groups: dict[str, list[dict]] = {}
    for rule in rules:
        groups.setdefault((rule.get("novedades") or [NO_SCOPE])[0], []).append(rule)
    ordered = [scope for scope in scope_order if scope in groups] + [scope for scope in groups if scope not in scope_order]
    return [(scope, groups[scope]) for scope in ordered]


def render_rules_detail(
    forma: str, paquete: str, scope_order: tuple[str, ...], rules: list[dict], overrides: dict[str, str],
    trace: dict[str, dict[str, list[str]]],
) -> str:
    """Documento con una ficha por regla: primero las que aplican, agrupadas por alcance, y al final las descartadas."""
    ordered = sorted(rules, key=lambda rule: rule.get("orden", 0))
    applicable = [rule for rule in ordered if rule.get("aplica_a_paquete")]
    discarded = [rule for rule in ordered if not rule.get("aplica_a_paquete")]
    lines = [
        f"# Detalle de las reglas de negocio: {forma}\n",
        f"**Paquete objetivo:** `{paquete}`  \n**Reglas:** {len(applicable)} aplican y {len(discarded)} descartadas  \n"
        f"**Resumen:** [{SUMMARY_DOC}]({SUMMARY_DOC})\n",
        "> Una ficha por regla, con la condición tal como está en la forma y lo que la conecta con el diseño, las preguntas abiertas "
        "y las decisiones del aprobador. Las reglas se listan primero por funcionalidad (o novedad) y las descartadas al final.\n",
    ]
    for scope, group in _group_by_scope(applicable, scope_order):
        lines.append(f"## {scope} ({len(group)})\n")
        lines += [_card(rule, overrides, trace) + "\n" for rule in group]
    if discarded:
        lines.append(f"## Descartadas ({len(discarded)})\n")
        lines += [_card(rule, overrides, trace) + "\n" for rule in discarded]
    return "\n".join(lines)


def anchor(rule: dict) -> str:
    """Ancla de la ficha de una regla dentro de DETALLE_REGLAS.md."""
    return slugify(rule_label(rule))
