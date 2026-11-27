"""Documento OBJETOS_BD.md: qué hacen los triggers y las rutinas de la base que la forma dispara o invoca (sin LLM)."""
from factory.md_tables import table
from factory.objects_detail_doc import DETAIL_DOC, numbered_rules, object_anchor, object_title, rule_anchor, rule_title
from factory.objects_query import effects, entry_points, label, resolve_call, triggers_on

STATE_NOTES = (
    "`DESCONOCIDO`: el diccionario de la base no tiene datos de esa tabla; `NO_CONFIRMADO`: el trigger está en el "
    "repositorio pero no en `ALL_TRIGGERS`."
)
LIMITATIONS = (
    "- El análisis es léxico: no resuelve alcance de variables ni evalúa condiciones. Una escritura dentro de un `IF` "
    "aparece igual que una incondicional.\n"
    "- Un trigger `UPDATE OF <columnas>` se considera disparado por cualquier `UPDATE`; no se compara contra las columnas del `SET`.\n"
    "- El SQL dinámico se lista, pero sus tablas no se pueden resolver.\n"
    "- Las llamadas a rutinas sueltas se detectan por nombre; un nombre usado como variable puede dar un falso enlace.\n"
    "- El repositorio local es un volcado: confirma las fechas de modificación contra `ALL_OBJECTS` si importa."
)


def render_objects(data: dict, summaries: dict[str, dict] | None = None, overrides: dict[str, str] | None = None) -> str:
    """Documento markdown completo de los objetos de base de datos de una corrida.

    Args:
        data: contenido de objetos_bd.json.
        summaries: resumen funcional del agente por clave de objeto (objetos_bd_resumen.json), si se generó.
        overrides: títulos escritos a mano (`reglas_titulos.json`).
    """
    overrides = overrides or {}
    sections = [
        _header(data),
        _triggers(data),
        _cascade(data),
        _routines(data),
        _transactions(data),
        _errors(data),
        _skipped(data),
        _annex(data),
        *([_summaries(data, summaries, overrides), _implicit_rules(data, summaries, overrides)] if summaries else []),
        f"## {10 if summaries else 8}. Limitaciones\n\n{LIMITATIONS}",
    ]
    return "\n\n".join(sections) + "\n"


def _summaries(data: dict, summaries: dict[str, dict], overrides: dict[str, str]) -> str:
    """Resumen funcional: una fila por objeto con su título corto y las reglas implícitas que propone; el texto completo está en la ficha."""
    rules = numbered_rules(summaries)
    per_object = {key: sum(1 for item in rules if item["key"] == key) for key in summaries}
    rows = []
    for key in sorted(summaries, key=lambda k: (k not in data["objetos"], k.startswith("ROUTINE:"), k)):
        record = data["objetos"].get(key) or {"tipo": key.split(":")[0].lower()}
        where = record.get("tabla") if record["tipo"] == "trigger" else record.get("paquete")
        rows.append([
            f"[`{label(key)}`]({DETAIL_DOC}#{object_anchor(key)})", "trigger" if record["tipo"] == "trigger" else "rutina",
            where or ("fuera del análisis actual" if key not in data["objetos"] else "-"),
            object_title(key, summaries, overrides), per_object[key],
        ])
    return (
        "## 8. Resumen funcional de los objetos (agente `factory-objects`)\n\nRedactado por un agente a partir del código y validado contra los hechos "
        f"(tablas y líneas reales). Cada objeto enlaza a su ficha en [{DETAIL_DOC}]({DETAIL_DOC}), con el efecto en la forma, los hechos del análisis "
        "y sus reglas implícitas.\n\n" + table(("Objeto", "Tipo", "Tabla o paquete", "Qué hace", "Reglas implícitas"), rows)
    )


def _implicit_rules(data: dict, summaries: dict[str, dict], overrides: dict[str, str]) -> str:
    """Reglas implícitas propuestas, una fila por regla con su título corto y el enlace a su ficha."""
    rows = [
        [
            f"[{item['id']}]({DETAIL_DOC}#{rule_anchor(item['id'])})", rule_title(item["id"], item["rule"], overrides), f"`{label(item['key'])}`",
            [f"`{name}`" for name in item["rule"]["tablas"]], item["rule"]["fuente"],
        ]
        for item in numbered_rules(summaries)
    ]
    return (
        "## 9. Reglas implícitas propuestas\n\nSon propuestas: no están en el catálogo hasta que la persona aprobadora las acepte "
        "(`objetos_bd_reglas_propuestas.json`). La condición completa está en la ficha de cada regla.\n\n"
        + table(("Regla", "Qué dice", "Objeto", "Tablas", "Líneas"), rows)
    )

def _objects(data: dict, kind: str) -> list[tuple[str, dict]]:
    """Objetos de un tipo (`trigger` o rutinas) ordenados por clave."""
    return [(k, r) for k, r in data["objetos"].items() if (r["tipo"] == "trigger") == (kind == "trigger")]


def _header(data: dict) -> str:
    """Encabezado y medidas generales."""
    triggers, routines = _objects(data, "trigger"), _objects(data, "routine")
    skipped = data["no_analizados"]
    invalid = [r for _, r in data["objetos"].items() if r["estado"] == "INVALID"]
    return (
        f"# Objetos de base de datos: {data['forma']}\n\n"
        f"**Generado por la fábrica de reglas:** {data['generado']}  \n"
        f"**Origen:** repositorio de la base (`{data['repositorio']}`), análisis léxico sin LLM. Profundidad de la cascada: {data['profundidad']}.\n\n"
        + table(("Medida", "Valor"), [
            ["Triggers analizados", len(triggers)],
            ["Triggers deshabilitados (no analizados)", sum(1 for s in skipped if s["motivo"] == "DISABLED")],
            ["Rutinas analizadas (paquete y sueltas)", len(routines)],
            ["Objetos sin fuente disponible", sum(1 for s in skipped if s["motivo"] == "sin_fuente")],
            ["Objetos cortados por la profundidad", sum(1 for s in skipped if s["motivo"] == "profundidad")],
            ["Objetos INVALID", len(invalid)],
            ["Tablas que la forma escribe", len(data["escrituras_forma"])],
        ])
    )


def _triggers(data: dict) -> str:
    """Triggers de base de datos por tabla, con lo que escriben, sobrescriben y lanzan."""
    by_table: dict[str, list[dict]] = {}
    for _, record in _objects(data, "trigger"):
        by_table.setdefault(record["tabla"] or "(sin tabla)", []).append(record)
    parts = [f"## 1. Triggers de base de datos por tabla\n\n{STATE_NOTES}\n"]
    for name, records in sorted(by_table.items()):
        rows = [
            [
                f"`{r['nombre']}`", r["momento"], _events(r), "Sí" if r["por_fila"] else "No", r["cuando"], r["estado"],
                sorted({op["tabla"] for op in r["escrituras"]}), r["columnas_nuevas_asignadas"],
                [f"{e['codigo']}: {e['mensaje'][:60]}" for e in r["errores"]], "Sí" if r["usa_user"] else "No", r["nivel"],
            ]
            for r in sorted(records, key=lambda x: x["nombre"])
        ]
        parts.append(f"### `{name}`\n")
        parts.append(table(
            ("Trigger", "Momento", "Eventos", "Por fila", "WHEN", "Estado", "Escribe", "Sobrescribe", "Lanza error", "Usa USER", "Nivel"), rows,
        ))
    return "\n".join(parts) if by_table else parts[0] + "Ningún trigger analizado."


def _events(record: dict) -> str:
    """Eventos del trigger con las columnas de `UPDATE OF`."""
    text = ", ".join(record["eventos"])
    return f"{text} (UPDATE OF {', '.join(record['columnas_de'])})" if record["columnas_de"] else text


def _cascade(data: dict) -> str:
    """Qué dispara cada escritura, de la forma y de los objetos analizados."""
    rows = [
        [e["origen"] if e["origen"] == "forma" else f"`{label(e['origen'])}`", f"`{e['tabla']}`", e["operaciones"], [f"`{label(t)}`" for t in e["disparan"]]]
        for e in data["cascada"]
    ]
    text = "## 2. Cascada de escrituras\n\nCada fila es una escritura (de la forma o de un objeto analizado) que dispara triggers.\n\n"
    return text + table(("Origen", "Tabla", "Operaciones", "Triggers que se disparan"), rows)


def _routines(data: dict) -> str:
    """Rutinas invocadas con sus lecturas, escrituras, llamadas y transacciones."""
    rows = []
    for key, r in _objects(data, "routine"):
        name = f"{r['paquete']}.{r['nombre']}" if r["paquete"] else r["nombre"]
        rows.append([
            f"`{name}`", r["aridad"], r["estado"], r["visibilidad"], r["limites"],
            sorted({op["tabla"] for op in r["lecturas"]}), sorted({f"{op['operacion']} {op['tabla']}" for op in r["escrituras"]}),
            sorted({c["destino"] for c in r["llamadas"] if c["ambito"] != "interna"}),
            sorted({t["tipo"] for t in r["transacciones"]}) + (["(autónoma)"] if r["autonoma"] else []), r["nivel"],
        ])
    text = "## 3. Rutinas de paquetes y rutinas sueltas\n\nIncluye las rutinas del mismo paquete que alcanza la rutina invocada.\n\n"
    return text + table(
        ("Rutina", "Args", "Estado", "Visibilidad", "Límites", "Lee", "Escribe", "Llama a (otros objetos)", "Transacción", "Nivel"), rows,
    )


def _transactions(data: dict) -> str:
    """Quién confirma o deshace la transacción, con la ruta de llamadas desde la rutina invocada."""
    rows = []
    for key in entry_points(data):
        grouped: dict[tuple[str, str, tuple[str, ...]], list[int]] = {}
        for item in effects(data, [key])["confirma"]:
            grouped.setdefault((item["tipo"], item["objeto"], tuple(item["ruta"])), []).append(item["linea"])
        for (kind, where, route), lines in grouped.items():
            rows.append([
                f"`{label(key)}`", kind, f"`{label(where)}` L{', L'.join(str(n) for n in sorted(lines))}", " ? ".join(label(k) for k in route),
            ])
    text = (
        "## 4. Control transaccional de la base\n\nCOMMIT y ROLLBACK (no autónomos) alcanzables desde cada rutina que invoca la forma. "
        "Son la fuente de la sección de transacción del diseño.\n\n"
    )
    return text + table(("Rutina invocada", "Sentencia", "Dónde", "Ruta de llamadas"), rows)


def _errors(data: dict) -> str:
    """Errores de aplicación que lanzan los objetos analizados."""
    rows = []
    for key, record in data["objetos"].items():
        for error in record["errores"]:
            rows.append([f"`{label(key)}`", error["codigo"], error["mensaje"][:100], error["linea"]])
    text = "## 5. Errores que lanza la base (`RAISE_APPLICATION_ERROR`)\n\nEl paquete debe traducirlos a sus códigos de resultado.\n\n"
    return text + table(("Objeto", "Código", "Mensaje", "Línea"), sorted(rows, key=lambda r: (r[0], r[3])))


def _skipped(data: dict) -> str:
    """Objetos que no se analizaron y por qué."""
    rows = [[f"`{label(s['objeto'])}`", s["objeto"].split(":")[0].lower(), s["motivo"], s["origen"]] for s in data["no_analizados"]]
    text = (
        "## 6. Objetos no analizados\n\n`DISABLED`: no se dispara; `sin_fuente`: falta en el repositorio (ver `objetos_bd_consultas.json`); "
        "`profundidad`: usa `--profundidad` mayor para seguir la cascada.\n\n"
    )
    return text + table(("Objeto", "Tipo", "Motivo", "Origen"), rows)


def _annex(data: dict) -> str:
    """Archivo y rango de líneas de cada objeto."""
    rows = [
        [f"`{label(key)}`", f"`{r['fuente']['archivo']}`", f"{r['fuente']['linea_inicio']}-{r['fuente']['linea_fin']}", r["fuente"]["origen"], r["fuente"]["modificado"]]
        for key, r in data["objetos"].items()
    ]
    return "## 7. Anexo: fuentes\n\n" + table(("Objeto", "Archivo", "Líneas", "Origen", "Modificado"), rows)


def render_effects_brief(data: dict, writes: dict[str, dict]) -> list[str]:
    """Resumen para el diseñador: qué hace ya la base cuando el paquete escribe esas tablas o llama a esas rutinas.

    Args:
        data: contenido de objetos_bd.json.
        writes: tablas que escribe el diseño, como las devuelve `design_writes`.
    """
    triggers = _brief_triggers(data, writes)
    commits = _brief_transactions(data)
    if not triggers and not commits:
        return []
    lines = [
        "\n## Lo que ya hace la base de datos (triggers y rutinas existentes)\n",
        "Estos objetos se ejecutan solos o cuando los invocas. No repitas su trabajo ni escribas lo que ellos escriben; "
        "traduce a códigos de resultado los errores que lanzan.\n",
    ]
    if triggers:
        lines += ["### Triggers que se disparan con las escrituras del paquete\n", *triggers, ""]
    if commits:
        lines += ["### Rutinas externas que confirman o deshacen la transacción\n", *commits, ""]
    return lines


def _brief_triggers(data: dict, writes: dict[str, dict]) -> list[str]:
    """Una línea por trigger que se dispara con las escrituras del diseño."""
    lines = []
    for table, info in writes.items():
        for key in triggers_on(data, table, set(info["operaciones"])):
            record = data["objetos"][key]
            parts = [f"escribe {', '.join(sorted({op['tabla'] for op in record['escrituras']}))}" if record["escrituras"] else ""]
            parts.append(f"sobrescribe {', '.join(record['columnas_nuevas_asignadas'])}" if record["columnas_nuevas_asignadas"] else "")
            parts.append("lanza " + "; ".join(f"{e['codigo']} '{e['mensaje'][:50]}'" for e in record["errores"][:3]) if record["errores"] else "")
            parts.append("registra USER (no la persona)" if record["usa_user"] else "")
            detail = "; ".join(part for part in parts if part) or "sin escrituras ni errores"
            lines.append(f"- {table} ({', '.join(info['operaciones'])}) -> `{record['nombre']}` ({record['momento']} {', '.join(record['eventos'])}): {detail}")
    return lines


def _brief_transactions(data: dict) -> list[str]:
    """Una línea por rutina de las reglas que confirma o deshace la transacción por su cuenta."""
    lines = []
    for name in data.get("semillas_diseno", []):
        keys = resolve_call(data, name)
        found = effects(data, keys)["confirma"] if keys else []
        if found:
            kinds = sorted({item["tipo"] for item in found})
            lines.append(f"- `{name}`: {', '.join(kinds)} sin bandera (primera en {label(found[0]['objeto'])} L{found[0]['linea']})")
    return lines
