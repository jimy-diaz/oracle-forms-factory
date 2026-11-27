"""Documentos de reglas de la corrida (sin LLM): REGLAS_CONSOLIDADAS.md (resumen) y DETALLE_REGLAS.md (una ficha por regla)."""
import json
import re
from collections import Counter
from datetime import date
from pathlib import Path

from factory.config import RunParams
from factory.gates import is_gate_valid
from factory.md_tables import table
from factory.rule_titles import TITLES_FILE, load_overrides, rule_label, rule_title, short_title
from factory.rules_detail_doc import DETAIL_DOC, NO_SCOPE, anchor, render_rules_detail, trace_references
from factory.rules_schema import load_json_list

RULES_DOC = "REGLAS_CONSOLIDADAS.md"
ALSO_IN_SHOWN = 3
API_CHANGE_MAX = 150
REASON_MAX = 120
SUMMARY_COLUMNS = ("RN", "Regla", "Tipo", "Modo", "Conf.", "También en")


def run_rules_doc(params: RunParams) -> Path:
    """Escribe REGLAS_CONSOLIDADAS.md (resumen) y DETALLE_REGLAS.md (fichas) con las reglas clasificadas de la corrida.

    Args:
        params: parámetros de la corrida.
    Returns:
        Ruta del resumen.
    Raises:
        ValueError: si aún no existe rules.json (ejecutar extract y classify) o reglas_titulos.json es inválido.
    """
    rules = sorted(load_json_list(params.run_dir / "rules.json"), key=lambda rule: rule.get("orden", 0))
    overrides = load_overrides(params.run_dir)
    summary = render_rules_summary(
        params.forma, params.paquete, params.alcance, _gate_status(params), rules, _decision_titles(params.decisions_path), overrides,
    )
    detail = render_rules_detail(params.forma, params.paquete, params.alcance, rules, overrides, trace_references(params.run_dir))
    (params.run_dir / DETAIL_DOC).write_text(detail, encoding="utf-8")
    target = params.run_dir / RULES_DOC
    target.write_text(summary, encoding="utf-8")
    return target


def _gate_status(params: RunParams) -> str:
    """Estado del Gate 1 (aprobación humana del catálogo)."""
    approval = params.run_dir / "gate1.approved.json"
    if not approval.exists():
        return "pendiente de aprobación (Gate 1)"
    record = json.loads(approval.read_text(encoding="utf-8"))
    state = "vigente" if is_gate_valid(params.run_dir, "gate1") else "VENCIDA: rules.json cambió después de aprobarse"
    return f"aprobado por {record['aprobado_por']} el {record['fecha_utc'][:10]} ({state})"


def _decision_titles(path: Path) -> list[str]:
    """Títulos de las decisiones del aprobador."""
    return re.findall(r"(?m)^### (.+)$", path.read_text(encoding="utf-8")) if path.exists() else []


def _link(rule: dict) -> str:
    """Enlace a la ficha de la regla en DETALLE_REGLAS.md."""
    return f"[{rule_label(rule)}]({DETAIL_DOC}#{anchor(rule)})"


def render_rules_summary(
    forma: str, paquete: str, scope_order: tuple[str, ...], gate_status: str, rules: list[dict], decisions: list[str],
    overrides: dict[str, str],
) -> str:
    """Resumen de las reglas: conteos, la lista de las que aplican con su título, y los cortes por tipo de revisión.

    Args:
        forma: nombre de la forma.
        paquete: paquete objetivo.
        scope_order: alcance de la corrida, para ordenar los grupos.
        gate_status: texto del estado del Gate 1.
        rules: reglas clasificadas, en el orden en que se muestran.
        decisions: títulos de las decisiones del aprobador.
        overrides: títulos escritos a mano.
    """
    applicable = [rule for rule in rules if rule.get("aplica_a_paquete")]
    discarded = [rule for rule in rules if not rule.get("aplica_a_paquete")]
    sections = [
        _header(forma, paquete, scope_order, gate_status, rules, applicable),
        _counts(rules, applicable),
        _by_scope(scope_order, applicable, overrides),
        _adapted(applicable, overrides),
        _discarded(discarded, overrides),
        _to_review(rules, overrides),
        _by_table(applicable),
        _by_origin(applicable),
        _decisions(decisions),
    ]
    return "\n\n".join(sections) + "\n"


def _header(forma: str, paquete: str, scope_order: tuple[str, ...], gate_status: str, rules: list[dict], applicable: list[dict]) -> str:
    """Encabezado del documento."""
    return (
        f"# Reglas de negocio consolidadas: {forma}\n\n"
        f"**Paquete objetivo:** `{paquete}`  \n"
        f"**Alcance:** {', '.join(scope_order)}  \n"
        f"**Reglas:** {len(rules)} ({len(applicable)} aplican, {len(rules) - len(applicable)} descartadas)  \n"
        f"**Catálogo:** {gate_status}  \n"
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}\n\n"
        f"> Resumen de las reglas extraídas del código y la documentación de la forma, con un título corto por regla "
        f"(la primera frase de su descripción; se puede reemplazar en `{TITLES_FILE}`). "
        f"Cada RN enlaza a su ficha en [{DETAIL_DOC}]({DETAIL_DOC}), con la descripción completa, la condición, el origen en la forma "
        f"y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador."
    )


def _counts(rules: list[dict], applicable: list[dict]) -> str:
    """Conteos por modo, tipo, confianza y origen."""
    def counts(items: list[dict], key: str) -> str:
        return ", ".join(f"{name}: {n}" for name, n in sorted(Counter(str(i.get(key)) for i in items).items()))

    from_requirement = sum(1 for rule in applicable if str(rule.get("fuente", "")).startswith("req:"))
    rows = [
        ["Modo de aplicación (todas)", counts(rules, "modo_aplicacion")],
        ["Tipo (las que aplican)", counts(applicable, "tipo")],
        ["Confianza (las que aplican)", counts(applicable, "confianza")],
        ["Origen (las que aplican)", f"forma: {len(applicable) - from_requirement}, requerimiento: {from_requirement}"],
        ["Documentadas en el catálogo de la forma", sum(1 for rule in rules if rule.get("en_catalogo_doc"))],
    ]
    return "## 1. Resumen\n\n" + table(("Medida", "Valor"), rows)


def _by_scope(scope_order: tuple[str, ...], applicable: list[dict], overrides: dict[str, str]) -> str:
    """Reglas que aplican, agrupadas por su primera funcionalidad o novedad, con el título de cada una."""
    groups: dict[str, list[dict]] = {}
    for rule in applicable:
        groups.setdefault((rule.get("novedades") or [NO_SCOPE])[0], []).append(rule)
    ordered = [scope for scope in scope_order if scope in groups] + [scope for scope in groups if scope not in scope_order]
    lines = ["## 2. Reglas que aplican\n"]
    for scope in ordered:
        rows = [
            [_link(rule), rule_title(rule, overrides), rule.get("tipo"), rule.get("modo_aplicacion"), rule.get("confianza"),
             _also_in((rule.get("novedades") or [])[1:])]
            for rule in groups[scope]
        ]
        lines.append(f"### {scope} ({len(rows)})\n\n" + table(SUMMARY_COLUMNS, rows) + "\n")
    return "\n".join(lines)


def _also_in(scopes: list[str]) -> str:
    """Otras funcionalidades de la regla: las primeras ALSO_IN_SHOWN y cuántas más hay."""
    extra = len(scopes) - ALSO_IN_SHOWN
    return ", ".join(scopes[:ALSO_IN_SHOWN]) + (f" (+{extra})" if extra > 0 else "")

def _adapted(applicable: list[dict], overrides: dict[str, str]) -> str:
    """Reglas adaptadas: cómo cambian para la API respecto a la forma, en una frase."""
    rows = [
        [_link(rule), rule_title(rule, overrides), short_title(rule.get("regla_api", ""), API_CHANGE_MAX)]
        for rule in applicable if rule.get("modo_aplicacion") == "adaptada"
    ]
    return "## 3. Reglas adaptadas (forma frente a API)\n\n" + table(("RN", "Regla", "Cómo cambia en la API"), rows)


def _discarded(discarded: list[dict], overrides: dict[str, str]) -> str:
    """Reglas que no pasan al paquete y por qué."""
    rows = [[_link(rule), rule_title(rule, overrides), short_title(rule.get("motivo", ""), REASON_MAX)] for rule in discarded]
    return f"## 4. Reglas descartadas ({len(discarded)})\n\n" + table(("Id", "Regla", "Motivo"), rows)


def _to_review(rules: list[dict], overrides: dict[str, str]) -> str:
    """Reglas con confianza media o baja, o marcadas como no vigentes (solo las que aplican)."""
    rows = [
        [_link(rule), rule.get("confianza"), "No" if rule.get("vigente") is False else "Sí", rule_title(rule, overrides)]
        for rule in rules if rule.get("aplica_a_paquete") and (rule.get("confianza") != "alta" or rule.get("vigente") is False)
    ]
    return "## 5. Reglas por revisar (confianza media o baja, o no vigentes)\n\n" + table(("RN", "Confianza", "Vigente", "Regla"), rows)


def _by_table(applicable: list[dict]) -> str:
    """Tabla -> reglas que la usan."""
    usage: dict[str, list[str]] = {}
    for rule in applicable:
        for name in rule.get("tablas") or []:
            usage.setdefault(str(name).upper(), []).append(_link(rule))
    rows = [[f"`{name}`", len(items), ", ".join(items)] for name, items in sorted(usage.items())]
    return "## 6. Reglas por tabla\n\n" + table(("Tabla", "Reglas", "RN"), rows)


def _by_origin(applicable: list[dict]) -> str:
    """Trigger o unidad de la forma -> reglas, para trazar cada regla al código."""
    usage: dict[str, list[str]] = {}
    for rule in applicable:
        for origin in str(rule.get("origen") or "-").split(" | "):
            usage.setdefault(origin.strip(), []).append(_link(rule))
    rows = [[f"`{origin}`", len(items), ", ".join(items)] for origin, items in sorted(usage.items())]
    return "## 7. Reglas por unidad de código de la forma\n\n" + table(("Origen", "Reglas", "RN"), rows)


def _decisions(titles: list[str]) -> str:
    """Títulos de las decisiones del aprobador."""
    body = "\n".join(f"- {title}" for title in titles) or "Sin decisiones registradas."
    return f"## 8. Decisiones del aprobador\n\n{body}"
