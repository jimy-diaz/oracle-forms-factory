"""RESUMEN_CORRIDA.md: el detalle de una corrida (lo mismo que muestra el tablero) en un documento markdown (sin LLM)."""
from datetime import date

from factory.md_tables import table

SUMMARY_FILE = "RESUMEN_CORRIDA.md"
STATUS_MARK = {"ok": "OK", "alerta": "ALERTA", "pendiente": "pendiente"}
OWNERS = ("negocio", "arquitectura", "dba", "otros")
PRIORITIES = ("alta", "media", "baja")
IMPLICIT_KIND = "regla_implicita"


def _pct(value: int | None) -> str:
    """Porcentaje legible."""
    return "sin datos" if value is None else f"{value}%"


def _distribution(counts: dict, label: str) -> str:
    """Tabla de una distribución, ordenada de mayor a menor."""
    rows = [[key, value] for key, value in sorted(counts.items(), key=lambda item: -item[1]) if value]
    return table((label, "Reglas"), rows) if rows else "Sin datos."


def _header(run: dict) -> str:
    """Encabezado con compuertas y etapas."""
    metrics = run["metricas"]
    gates = []
    for number, gate in (("1", "gate1"), ("2", "gate2")):
        info = metrics["gates"][gate]
        state = "sin aprobar" if not info["aprobado"] else (f"vigente ({info['por']}, {info['fecha']})" if info["vigente"] else "NO vigente: el archivo cambió después de aprobarse")
        gates.append(f"- **Gate {number}:** {state}")
    stages = table(("Etapa", "Estado", "Detalle"), [[s["nombre"], STATUS_MARK[s["estado"]], s["detalle"]] for s in run["detalle"]["etapas"]])
    return (
        f"# {metrics['paquete']}\n\n**Forma:** `{metrics['forma']}`  \n**Corrida:** `{run['nombre']}`  \n"
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}\n\n" + "\n".join(gates) + f"\n\n## Flujo\n\n{stages}"
    )


def _rules(run: dict) -> str:
    """Reglas de negocio."""
    metrics, rules = run["metricas"], run["detalle"]["reglas"]
    recall = metrics["recall"]
    covered = "sin datos" if recall["pct"] is None else f"{recall['cubiertos']} de {recall['total']} ({recall['pct']}%)"
    head = table(("Medida", "Valor"), [
        ["Reglas en total", metrics["reglas"]["total"]], ["Aplican al paquete", metrics["reglas"]["aplican"]],
        ["Adaptadas a la API", rules["por_modo"].get("adaptada", 0)], ["Descartadas", rules["por_modo"].get("descartada", 0)],
        ["Catálogo RN del documento cubierto", covered], ["Vienen del requerimiento", rules["del_requerimiento"]],
    ])
    scope = ""
    if len(rules["por_alcance"]) > 1:
        rows = [[item["id"], item["total"], item["aplican"], item["total"] - item["aplican"]] for item in rules["por_alcance"]]
        scope = "\n\n### Por funcionalidad o novedad\n\n" + table(("Alcance", "Reglas", "Aplican", "Descartadas"), rows)
    tables = ""
    if rules["tablas_top"]:
        tables = "\n\n### Tablas con más reglas\n\n" + table(("Tabla", "Reglas"), [[t["tabla"], t["reglas"]] for t in rules["tablas_top"]])
    return (
        "## Reglas de negocio\n\nExtraídas del código y la documentación de la forma, ya clasificadas. "
        "Lista con un título por regla: [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md). Fichas completas: [DETALLE_REGLAS.md](DETALLE_REGLAS.md).\n\n" + head
        + "\n\n### Por tipo\n\n" + _distribution(rules["por_tipo"], "Tipo") + "\n\n### Por confianza\n\n" + _distribution(rules["por_confianza"], "Confianza")
        + "\n\n### Por modo de aplicación\n\n" + _distribution(rules["por_modo"], "Modo") + scope + tables
    )


def _triggers(run: dict) -> str:
    """Reglas de triggers y rutinas de la base de datos."""
    objects, metrics = run["objetos"], run["metricas"]["objetos"]
    if not metrics["existe"]:
        return "## Reglas de triggers y rutinas de la base de datos\n\nAún no se ejecutó la fase `objetos_bd` en esta corrida."
    implicit = [q for q in run["preguntas"] if q["tipo"] == IMPLICIT_KIND]
    def by_state(state: str) -> int:
        return sum(1 for q in implicit if q["estado"] == state)

    rows = [
        ["Objetos analizados", f"{metrics['analizados']} de {metrics['encontrados']} ({_pct(metrics['pct_analizados'])})"],
        ["Triggers", sum(1 for o in objects if o["tipo"] == "trigger")], ["Rutinas", sum(1 for o in objects if o["tipo"] == "rutina")],
        ["Con COMMIT o ROLLBACK", sum(1 for o in objects if o["transacciones"])], ["Registran USER", sum(1 for o in objects if o["usa_user"])],
        ["Transacción autónoma", sum(1 for o in objects if o["autonoma"])], ["Sin analizar (deshabilitados)", metrics["no_analizados"]],
        ["Con resumen de negocio", "sin ejecutar" if metrics["con_resumen"] is None else f"{metrics['con_resumen']} ({_pct(metrics['pct_resumen'])})"],
    ]
    text = "## Reglas de triggers y rutinas de la base de datos\n\nLo que hacen por dentro los triggers y rutinas que la forma dispara o invoca.\n\n" + table(("Medida", "Valor"), rows)
    if implicit:
        per_object: dict[str, int] = {}
        for question in implicit:
            per_object[question["origen"]] = per_object.get(question["origen"], 0) + 1
        top = sorted(per_object.items(), key=lambda item: -item[1])[:10]
        text += "\n\n### Reglas implícitas propuestas\n\n" + table(("Estado", "Reglas"), [
            ["Por confirmar", by_state("abierta")], ["Ya cubiertas por el catálogo", by_state("cubierta")],
            ["Confirmadas", by_state("respondida")], ["Descartadas", by_state("descartada")], ["Total", len(implicit)]])
        text += "\n\n### Objetos con más reglas implícitas\n\n" + table(("Objeto", "Reglas"), [[name, count] for name, count in top])
    return text


def _inventory(run: dict) -> str:
    """Inventario de la forma."""
    inventory = run["detalle"]["inventario"]
    if not inventory:
        return "## Inventario de la forma\n\nNo se encontró el `.fmt` de la forma para calcular el inventario."
    ops = inventory["operaciones"]
    rows = [
        ["Tablas referenciadas", inventory["tablas"]], ["Tablas que escribe el código", inventory["tablas_escritas"]], ["Tablas solo de lectura", inventory["tablas_solo_lectura"]],
        ["Triggers de la forma", inventory["triggers_forma"]], ["Program units", inventory["program_units"]], ["Bloques con tabla base", inventory["bloques_con_tabla"]],
        ["Listas de valores", inventory["listas_de_valores"]], ["Unidades con COMMIT o ROLLBACK", inventory["unidades_con_transaccion"]],
        ["Rutinas de paquetes que invoca", inventory["rutinas_externas"]],
        ["Triggers de base de datos habilitados", f"{inventory['triggers_bd_habilitados']} de {inventory['triggers_bd']}" if inventory["triggers_bd"] else "sin datos"],
        ["Tablas con columnas en el diccionario", inventory["columnas_en_diccionario"]],
    ]
    statements = table(("Sentencia", "Cantidad"), [["INSERT", ops["INSERT"]], ["UPDATE", ops["UPDATE"]], ["DELETE o MERGE", ops["DELETE"] + ops["MERGE"]], ["SELECT", ops["SELECT"]]])
    written = [
        [r["tabla"], r["insert"] or "", r["update"] or "", r["delete"] or "", r["select"] or "", ", ".join(r["bloque"]),
         f"{r['triggers_habilitados']} de {r['triggers_bd']}" if r["triggers_bd"] else ""]
        for r in inventory["tablas_escritas_detalle"]
    ]
    return (
        "## Inventario de la forma\n\nAnálisis estático del `.fmt` y diccionario de la base de datos.\n\n" + table(("Medida", "Valor"), rows)
        + "\n\n### Sentencias SQL en el código de la forma\n\n" + statements
        + f"\n\n### Tablas que escribe el código ({len(written)})\n\n" + table(("Tabla", "INSERT", "UPDATE", "DELETE", "SELECT", "Bloque base", "Triggers de BD habilitados"), written)
    )


def _design(run: dict) -> str:
    """Diseño y paquete generado."""
    metrics, operations = run["metricas"], run["detalle"]["operaciones_publicas"]
    design, code = metrics["diseno"], metrics["codigo"]
    if not design["existe"]:
        return "## Diseño y paquete generado\n\nAún no hay diseño."
    rows = [
        ["Procedimientos", design["procedimientos"]], ["Operaciones públicas", design["publicas"]], ["Códigos de resultado", design["codigos"]],
        ["Decisiones abiertas del diseño", design["abiertas"]], ["Cuerpo del paquete", f"{code['kb_cuerpo']} KB" if code["generado"] else "sin generar"],
        ["Hallazgos de verify", "sin reporte" if code["hallazgos"] is None else code["hallazgos"]], ["Comentarios PENDIENTE en el código", code["pendientes"] if code["generado"] else "-"],
    ]
    listing = "\n\n### Operaciones públicas\n\n" + "\n".join(f"- `{name}`" for name in operations) if operations else ""
    return "## Diseño y paquete generado\n\n" + table(("Medida", "Valor"), rows) + listing


def _quality(run: dict) -> str:
    """Corrección manual del cuerpo, costo de los agentes y pruebas ejecutadas."""
    quality = run["metricas"].get("calidad") or {}
    correction, cost, tests = (quality.get(key) or {} for key in ("correccion_manual", "costo_agentes", "pruebas"))
    rows: list[list] = []
    if correction.get("existe"):
        origin = correction["origen_agente"] if correction["completo"] else "sin copia de la salida del agente: solo se mide el .pkb"
        rows += [
            ["Código corregido a mano (sin traza ni formato)", f"{correction['pct_cuerpo_manual']} % ({correction['lineas_corregidas']} de {correction['lineas_cuerpo']} líneas)"],
            ["En las partes / solo en el .pkb", f"{correction['lineas_partes']} / {correction['lineas_cuerpo_editado']}"],
            ["Base de comparación", origin],
            ["Procedimientos corregidos a mano", f"{correction['unidades_tocadas']} de {correction['unidades_cuerpo']}"],
            ["Líneas de traza agregadas (no cuentan)", correction["lineas_traza"]],
        ]
    else:
        rows.append(["Código corregido a mano", "sin datos (generate guarda output/agente/; verify escribe output/correcciones_manuales.diff)"])
    if cost.get("existe"):
        rows.append(["Invocaciones a agentes (fallidas)", f"{cost['llamadas']} ({cost['fallidas']}, {_pct(cost['pct_fallidas'])})"])
        rows.append(["Minutos de agente", cost["minutos"]])
    if tests.get("existe"):
        rows.append(["Pruebas ejecutadas en DEV (OK)", f"{tests['casos']} ({tests['ok']}, {_pct(tests['pct_ok'])})"])
    top = [[name, lines] for name, lines in list(correction.get("por_unidad", {}).items())[:10]]
    detail = "\n\n### Procedimientos con más corrección manual\n\n" + table(("Unidad", "Líneas corregidas"), top) if top else ""
    return "## Calidad y costo\n\n" + table(("Medida", "Valor"), rows) + detail


def _questions(run: dict) -> str:
    """Preguntas abiertas por responsable y prioridad, y la lista de las de prioridad alta."""
    explicit = [q for q in run["preguntas"] if q["tipo"] != IMPLICIT_KIND]
    open_questions = [q for q in explicit if q["estado"] == "abierta"]
    if not explicit:
        return "## Preguntas abiertas\n\nEsta corrida no tiene preguntas registradas."
    def count(owner: str, priority: str) -> int:
        return sum(1 for q in open_questions if q["responsable"] == owner and q["prioridad"] == priority)

    rows = [[owner, *(count(owner, p) for p in PRIORITIES), sum(1 for q in open_questions if q["responsable"] == owner)] for owner in OWNERS]
    rows.append(["Total", *(sum(1 for q in open_questions if q["prioridad"] == p) for p in PRIORITIES), len(open_questions)])
    high = [[q["ref"], q["responsable"], q["pregunta"], q["propuesta"]] for q in open_questions if q["prioridad"] == "alta"]
    text = (
        f"## Preguntas abiertas\n\n{len(open_questions)} abiertas de {len(explicit)} (sin contar las reglas implícitas). "
        "Responsable y prioridad son una sugerencia por palabras clave.\n\n" + table(("Responsable", "Alta", "Media", "Baja", "Total"), rows)
    )
    return text + ("\n\n### Prioridad alta\n\n" + table(("Ref", "Responsable", "Pregunta", "Propuesta"), high) if high else "")


def _documents(run: dict) -> str:
    """Enlaces a los documentos de la corrida."""
    docs = run["detalle"]["documentos"]
    return "## Documentos\n\n" + "\n".join(f"- [{d['titulo']}]({d['ruta'].split('/', 1)[1]})" for d in docs if d["ruta"].split("/", 1)[1] != SUMMARY_FILE)


def render_run_summary(run: dict) -> str:
    """Documento markdown con el detalle de una corrida.

    Args:
        run: la corrida tal como la arma el tablero (`nombre`, `metricas`, `detalle`, `preguntas`, `objetos`).
    """
    sections = (_header(run), _rules(run), _triggers(run), _inventory(run), _design(run), _quality(run), _questions(run), _documents(run))
    return "\n\n".join(sections) + "\n"
