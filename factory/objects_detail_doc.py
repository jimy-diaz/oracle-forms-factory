"""DETALLE_OBJETOS_BD.md: una ficha por trigger o rutina de la base, con sus reglas implícitas (sin LLM).

Complementa a OBJETOS_BD.md, que es el resumen. Cada ficha junta lo que el análisis léxico encontró (tablas, errores,
transacciones, llamadas) con el texto del agente `factory-objects` (descripción, efecto en la forma, reglas implícitas).
"""
from factory.objects_query import label
from factory.rule_titles import short_title, slugify

DETAIL_DOC = "DETALLE_OBJETOS_BD.md"
SUMMARY_DOC = "OBJETOS_BD.md"
ERROR_TEXT_MAX = 80


def numbered_rules(summaries: dict[str, dict]) -> list[dict]:
    """Reglas implícitas con el id `OBJ-nnn` que reciben en `objetos_bd_reglas_propuestas.json` (orden por clave de objeto).

    Args:
        summaries: resumen del agente por clave de objeto.
    Returns:
        Lista de `{"id", "key", "rule"}`.
    """
    numbered: list[dict] = []
    for key, summary in sorted(summaries.items()):
        for rule in summary["reglas_implicitas"]:
            numbered.append({"id": f"OBJ-{len(numbered) + 1:03d}", "key": key, "rule": rule})
    return numbered


def object_anchor(key: str) -> str:
    """Ancla de la ficha de un objeto dentro de DETALLE_OBJETOS_BD.md."""
    return slugify(label(key))


def rule_anchor(rule_id: str) -> str:
    """Ancla de una regla implícita dentro de la ficha de su objeto."""
    return slugify(rule_id)


def object_title(key: str, summaries: dict[str, dict], overrides: dict[str, str]) -> str:
    """Título corto del objeto: el escrito a mano en `reglas_titulos.json` o la primera frase de su descripción."""
    summary = summaries.get(key)
    return overrides.get(label(key)) or (short_title(summary["descripcion"]) if summary else "")


def rule_title(rule_id: str, rule: dict, overrides: dict[str, str]) -> str:
    """Título corto de una regla implícita."""
    return overrides.get(rule_id) or short_title(rule["descripcion"])


def detailed_keys(data: dict) -> list[str]:
    """Objetos con ficha: los triggers analizados y las rutinas que invoca directamente la forma o el diseño."""
    keys = [k for k, r in data["objetos"].items() if r["tipo"] == "trigger" or (r["nivel"] == 0 and r.get("solicitada", True))]
    return sorted(keys, key=lambda k: (data["objetos"][k]["tipo"] != "trigger", data["objetos"][k].get("tabla") or "", k))


def _line(name: str, value: object) -> str:
    """Línea `**Nombre:** valor`, o vacío si no hay valor."""
    if isinstance(value, (list, tuple, set)):
        value = ", ".join(str(item) for item in value)
    return f"**{name}:** {value}" if str(value or "").strip() else ""


def _codes(items: object) -> str:
    """Elementos en formato de código, separados por coma."""
    return ", ".join(f"`{item}`" for item in sorted(items)) if items else ""


def _meta(record: dict) -> str:
    """Una línea con el tipo, el momento y el estado del objeto."""
    if record["tipo"] == "trigger":
        parts = [
            "trigger", f"tabla `{record.get('tabla')}`", f"{record.get('momento')} {', '.join(record.get('eventos') or [])}",
            "por fila" if record.get("por_fila") else "por sentencia", f"WHEN {record['cuando']}" if record.get("cuando") else "",
        ]
    else:
        parts = [
            "rutina", f"paquete `{record['paquete']}`" if record.get("paquete") else "rutina suelta", f"{record.get('aridad')} argumentos",
            "autónoma" if record.get("autonoma") else "",
        ]
    parts += [f"estado {record.get('estado')}", f"nivel {record.get('nivel')}"]
    return " · ".join(part for part in parts if part)


def _facts(record: dict) -> str:
    """Hechos del análisis léxico del objeto, uno por línea."""
    errors = [f"{e['codigo']}: {e['mensaje'][:ERROR_TEXT_MAX]}" for e in record.get("errores", [])]
    transactions = sorted({t["tipo"] for t in record.get("transacciones", [])})
    source = record["fuente"]
    lines = [
        _line("Escribe", _codes({f"{op['operacion']} {op['tabla']}" for op in record.get("escrituras", [])})),
        _line("Lee", _codes({op["tabla"] for op in record.get("lecturas", [])})),
        _line("Sobrescribe columnas", _codes(record.get("columnas_nuevas_asignadas"))),
        _line("Lanza error", "; ".join(errors)),
        _line("Transacción", ", ".join(transactions)),
        _line("Llama a", _codes({c["destino"] for c in record.get("llamadas", []) if c.get("ambito") != "interna"})),
        _line("Registra USER (no la persona)", "sí" if record.get("usa_user") else ""),
        _line("Fuente", f"`{source['archivo']}` L{source['linea_inicio']}-L{source['linea_fin']}"),
    ]
    return "\n".join(line for line in lines if line)


def _rules(rules: list[dict], overrides: dict[str, str]) -> str:
    """Reglas implícitas del objeto, cada una con su id, título, condición, tablas y líneas."""
    blocks = []
    for item in rules:
        rule = item["rule"]
        title = rule_title(item["id"], rule, overrides)
        blocks.append("\n".join(line for line in (
            f"#### {item['id']} · {title}", "" if rule["descripcion"].strip().rstrip(".") == title else rule["descripcion"],
            f"```sql\n{str(rule['condicion']).strip().replace('```', chr(39) * 3)}\n```" if str(rule.get("condicion") or "").strip() else "",
            _line("Tablas", _codes(rule.get("tablas"))), _line("Líneas", rule.get("fuente")),
        ) if line))
    return "\n\n".join(blocks)


def _card(key: str, data: dict, summary: dict | None, rules: list[dict], overrides: dict[str, str]) -> str:
    """Ficha de un objeto: encabezado, texto del agente, hechos del análisis y reglas implícitas.

    Un objeto que ya no está en `objetos_bd.json` (el resumen es de una corrida anterior) lleva solo el texto del agente.
    """
    record = data["objetos"].get(key)
    heading = f"### {label(key)}"
    text = "\n".join(line for line in (
        _line("Qué hace", summary["descripcion"]) if summary else "", _line("Efecto en la forma", summary["efecto_en_forma"]) if summary else "",
    ) if line)
    blocks = [heading, _meta(record) if record else "", text, _facts(record) if record else "", f"**Reglas implícitas ({len(rules)}):**\n\n{_rules(rules, overrides)}" if rules else ""]
    return "\n\n".join(block for block in blocks if block)


def render_objects_detail(data: dict, summaries: dict[str, dict] | None, overrides: dict[str, str] | None = None) -> str:
    """Documento con una ficha por objeto: primero los triggers por tabla y después las rutinas.

    Args:
        data: contenido de objetos_bd.json.
        summaries: resumen funcional del agente por clave de objeto, si se generó.
        overrides: títulos escritos a mano (`reglas_titulos.json`).
    """
    summaries, overrides = summaries or {}, overrides or {}
    rules_by_key: dict[str, list[dict]] = {}
    for item in numbered_rules(summaries):
        rules_by_key.setdefault(item["key"], []).append(item)
    keys = detailed_keys(data)
    lines = [
        f"# Detalle de los objetos de base de datos: {data['forma']}\n",
        f"**Objetos con ficha:** {len(keys)} · **Reglas implícitas propuestas:** {sum(len(v) for v in rules_by_key.values())}  \n"
        f"**Resumen:** [{SUMMARY_DOC}]({SUMMARY_DOC})\n",
        "> Una ficha por trigger o rutina que la forma dispara o invoca. Los hechos salen del análisis léxico del código de la base; "
        "la descripción y las reglas implícitas las redacta el agente `factory-objects` y son propuestas: no están en el catálogo "
        "hasta que la persona aprobadora las acepte.\n",
    ]
    if not summaries:
        lines.append("> Aún no se ejecutó `objetos_resumen`: las fichas solo traen los hechos del análisis.\n")
    triggers = [k for k in keys if data["objetos"][k]["tipo"] == "trigger"]
    stale = sorted(k for k in summaries if k not in data["objetos"])
    groups = (("Triggers", triggers), ("Rutinas", [k for k in keys if k not in triggers]), ("Fuera del análisis actual (resumen de una corrida anterior)", stale))
    for heading, group in groups:
        if not group:
            continue
        lines.append(f"## {heading} ({len(group)})\n")
        lines += [
            _card(k, data, summaries.get(k), rules_by_key.get(k, []), overrides) + "\n" for k in group
        ]
    return "\n".join(lines)
