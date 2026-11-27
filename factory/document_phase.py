"""Fase 6 (Documentar): genera la documentación del paquete a partir de los artefactos de la fábrica (sin LLM)."""
import json
import re
from datetime import date
from pathlib import Path

from factory.compare_packages import build_profile
from factory.config import SCHEMA, RunParams
from factory.md_tables import table as _table
from factory.plsql_scan import find_definitions

DOC_FILE = "DOCUMENTACION.md"
MAX_DIAGRAM_NODES = 40
DIAGRAM_DEPTH = 3
RULE_COLUMNS = ("RN", "Origen", "Modo", "Tipo", "Descripción", "Implementada en")


def run_document(params: RunParams, run_dir: Path | None = None) -> Path:
    """Escribe DOCUMENTACION.md en la carpeta de la corrida.

    Args:
        params: parámetros de la corrida.
        run_dir: carpeta de la corrida (por defecto la de params); permite documentar una copia.
    Raises:
        ValueError: si faltan el diseño, el catálogo o el código generado.
    """
    run_dir = run_dir or params.run_dir
    context = _load_context(params, run_dir)
    sections = [
        _header(params, context),
        _overview(params, context),
        _api(context),
        _parameters(context),
        _rules(context),
        _codes(context),
        _diagrams(context),
        _dependencies(params, context),
        _decisions(context),
        _verification(context),
    ]
    target = run_dir / DOC_FILE
    target.write_text("\n\n---\n\n".join(sections) + "\n", encoding="utf-8")
    return target


def _load_context(params: RunParams, run_dir: Path) -> dict:
    """Lee los artefactos de la corrida."""
    output = run_dir / "output"
    paths = {
        "design": run_dir / "design.json",
        "rules": run_dir / "rules.json",
        "spec": output / f"{params.paquete}.pks",
        "body": output / f"{params.paquete}.pkb",
    }
    missing = [path.name for path in paths.values() if not path.exists()]
    if missing:
        raise ValueError(f"Faltan artefactos para documentar: {', '.join(missing)}")
    dictionary = run_dir / "db_dictionary.json"
    decisions = run_dir / "decisiones_aprobador.md"
    report = run_dir / "report.md"
    return {
        "design": json.loads(paths["design"].read_text(encoding="utf-8")),
        "rules": json.loads(paths["rules"].read_text(encoding="utf-8")),
        "spec": paths["spec"].read_text(encoding="utf-8"),
        "body": paths["body"].read_text(encoding="utf-8"),
        "profile": build_profile(paths["spec"], paths["body"]),
        "dictionary": json.loads(dictionary.read_text(encoding="utf-8")) if dictionary.exists() else {},
        "decisions": decisions.read_text(encoding="utf-8") if decisions.exists() else "",
        "report": report.read_text(encoding="utf-8") if report.exists() else "",
    }


def _header(params: RunParams, context: dict) -> str:
    """Encabezado del documento."""
    return (
        f"# Documentación: {params.paquete}\n\n"
        f"**Paquete:** `{SCHEMA}.{params.paquete}`  \n"
        f"**Origen funcional:** forma Oracle Forms `{params.forma}`  \n"
        f"**Novedades:** {', '.join(params.alcance)}  \n"
        f"**Generado por la fábrica de reglas:** {date.today().isoformat()}\n\n"
        "> Documento generado automáticamente a partir del catálogo de reglas, el diseño, el código y el diccionario de la\n"
        "> base de datos. No reemplaza la revisión de negocio: los puntos pendientes están en la sección de decisiones."
    )


def _overview(params: RunParams, context: dict) -> str:
    """Visión general: conteos reales del paquete."""
    applicable = [r for r in context["rules"] if r["aplica_a_paquete"]]
    from_requirement = sum(1 for r in applicable if str(r["fuente"]).startswith("req:"))
    profile = context["profile"]
    return (
        "## 1. Visión general\n\n"
        f"El paquete valida y ejecuta las novedades {', '.join(params.alcance)} sobre solicitudes de estudio.\n\n"
        + _table(
            ("Medida", "Valor"),
            [
                ["Reglas que aplican", len(applicable)],
                ["  de la forma", len(applicable) - from_requirement],
                ["  del requerimiento", from_requirement],
                ["Procedimientos", len(context["design"]["procedimientos"])],
                ["Operaciones públicas", len(profile.public_procedures)],
                ["Códigos de resultado", len(context["design"]["codigos"])],
                ["Líneas del cuerpo", profile.lines],
                ["COMMIT en el cuerpo", profile.commits],
            ],
        )
    )


def _public_signatures(spec: str) -> list[tuple[str, str]]:
    """Procedimientos de la especificación con su lista de parámetros."""
    clean = re.sub(r"--[^\n]*", "", re.sub(r"/\*.*?\*/", "", spec, flags=re.DOTALL))
    return [(m.group(1), re.sub(r"\s+", " ", m.group(2)).strip()) for m in re.finditer(r"(?is)\bPROCEDURE\s+(\w+)\s*\((.*?)\)\s*;", clean)]


def _record_fields(spec: str, record: str) -> list[tuple[str, str, str]]:
    """Campos (nombre, tipo, comentario) de un RECORD de la especificación."""
    match = re.search(rf"(?is)TYPE\s+{record}\s+IS\s+RECORD\s*\((.*?)\)\s*;", spec)
    fields: list[tuple[str, str, str]] = []
    for line in (match.group(1) if match else "").splitlines():
        code, _, comment = line.partition("--")
        parts = code.strip().rstrip(",").split(None, 1)
        if len(parts) == 2:
            fields.append((parts[0], parts[1].strip(), comment.strip()))
    return fields


def _api(context: dict) -> str:
    """API pública y estructura de salida."""
    signatures = _public_signatures(context["spec"])
    lines = ["## 2. API pública\n", _table(("Procedimiento", "Parámetros"), [[f"`{n}`", f"`{p}`"] for n, p in signatures])]
    lines += ["\n### Estructura de salida `T_RESULTADO`\n"]
    lines.append(_table(("Campo", "Tipo", "Comentario"), [list(f) for f in _record_fields(context["spec"], "T_RESULTADO")]))
    return "\n".join(lines)


def _parameters(context: dict) -> str:
    """Parámetros de entrada con obligatoriedad y valor por defecto del diseño."""
    design = {item["nombre"].upper(): item for item in context["design"]["entrada"]}
    rows = []
    for name, type_, comment in _record_fields(context["spec"], "T_ENTRADA"):
        item = design.get(name.upper(), {})
        rows.append([f"`{name}`", f"`{type_}`", "Sí" if item.get("obligatorio") else "No", item.get("default"), item.get("descripcion") or comment])
    return "## 3. Parámetros de entrada (`T_ENTRADA`)\n\n" + _table(("Campo", "Tipo", "Obligatorio", "Por defecto", "Descripción"), rows)


def _implemented_in(context: dict) -> dict[str, list[str]]:
    """Mapa regla -> procedimientos que la implementan, según el diseño."""
    result: dict[str, list[str]] = {}
    for proc in context["design"]["procedimientos"]:
        for rule in proc["reglas"]:
            result.setdefault(rule, []).append(proc["nombre"])
    return result


def _rules(context: dict) -> str:
    """Inventario de reglas: de la forma frente a las del requerimiento, con su procedimiento."""
    implemented = _implemented_in(context)
    rows = []
    for rule in sorted((r for r in context["rules"] if r["aplica_a_paquete"]), key=lambda r: r["orden"]):
        origin = "Requerimiento" if str(rule["fuente"]).startswith("req:") else "Forma"
        description = rule["regla_api"] if rule["modo_aplicacion"] == "adaptada" else rule["descripcion"]
        rows.append([rule["rn_propuesto"], origin, rule["modo_aplicacion"], rule["tipo"], description, implemented.get(rule["rn_propuesto"])])
    discarded = [r for r in context["rules"] if not r["aplica_a_paquete"]]
    text = "## 4. Inventario de reglas\n\nOrigen: **Forma** = extraída del código o la documentación de la forma; **Requerimiento** = agregada por el documento de requerimiento.\n\n"
    text += _table(RULE_COLUMNS, rows)
    text += f"\n\n### Reglas descartadas ({len(discarded)})\n\n"
    return text + _table(("Id", "Descripción", "Motivo"), [[r["id"], r["descripcion"], r["motivo"]] for r in discarded])


def _codes(context: dict) -> str:
    """Catálogo de códigos de resultado."""
    rows = [[c["codigo"], c["constante"], c["categoria"], c["http"], c["reglas"], c["descripcion"]] for c in sorted(context["design"]["codigos"], key=lambda c: c["codigo"])]
    return "## 5. Códigos de resultado\n\n" + _table(("Código", "Constante", "Categoría", "HTTP", "Reglas", "Significado"), rows)


def _diagrams(context: dict) -> str:
    """Diagramas Mermaid del grafo de llamadas de cada operación pública."""
    procedures = {p["nombre"]: p for p in context["design"]["procedimientos"]}
    parts = ["## 6. Diagramas de funcionamiento\n"]
    for name, proc in procedures.items():
        if proc["visibilidad"] == "publico":
            parts.append(f"### `{name}`\n\n```mermaid\nflowchart TD\n{_edges(name, procedures)}\n```\n")
    return "\n".join(parts)


def _edges(root: str, procedures: dict[str, dict]) -> str:
    """Aristas llamador -> llamado hasta DIAGRAM_DEPTH niveles y MAX_DIAGRAM_NODES nodos."""
    seen, edges, frontier = {root}, [], [root]
    for _ in range(DIAGRAM_DEPTH):
        next_frontier: list[str] = []
        for caller in frontier:
            for callee in procedures.get(caller, {}).get("llama_a", []):
                if callee not in procedures or len(seen) >= MAX_DIAGRAM_NODES:
                    continue
                edges.append(f"    {caller} --> {callee}")
                if callee not in seen:
                    seen.add(callee)
                    next_frontier.append(callee)
        frontier = next_frontier
    return "\n".join(edges) or f"    {root}"


def _dependencies(params: RunParams, context: dict) -> str:
    """Tablas, rutinas y secuencias que usa el paquete, con firmas del diccionario de la base."""
    profile, dictionary = context["profile"], context["dictionary"]
    code = context["body"].upper()
    routines = [name for name in dictionary.get("firmas", {}) if name.split(".")[-1] in code]
    lines = ["## 7. Dependencias\n", f"**Tablas que escribe:** {', '.join(sorted(profile.writes)) or '-'}\n", f"**Tablas que lee:** {', '.join(sorted(profile.reads)) or '-'}\n"]
    lines.append(_table(("Rutina externa", "Firma"), [[f"`{n}`", f"`{dictionary['firmas'][n]}`"] for n in routines]))
    sequences = [s for s in dictionary.get("secuencias", []) if s in code]
    return "\n".join(lines) + f"\n\n**Secuencias:** {', '.join(sequences) or '-'}"


def _decisions(context: dict) -> str:
    """Decisiones del aprobador y decisiones abiertas del diseño."""
    titles = re.findall(r"(?m)^### (DA-\d+:.*)$", context["decisions"])
    text = "## 8. Decisiones y aspectos a tener en cuenta\n\n### Decisiones del aprobador\n\n" + "\n".join(f"- {t}" for t in titles)
    open_ = context["design"]["decisiones_abiertas"]
    text += f"\n\n### Decisiones abiertas del diseño ({len(open_)})\n\n"
    return text + _table(("Id", "Pregunta", "Propuesta", "Reglas"), [[d["id"], d["pregunta"], d["propuesta"], d.get("reglas")] for d in open_])


def _verification(context: dict) -> str:
    """Resumen de la verificación automática (tabla de report.md)."""
    rows = [line for line in context["report"].splitlines() if line.startswith("|")]
    return "## 9. Estado de verificación\n\n" + ("\n".join(rows) if rows else "Sin reporte de verificación.")
