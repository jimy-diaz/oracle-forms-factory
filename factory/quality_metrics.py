"""Medidas de calidad y costo de una corrida, calculadas de sus artefactos (sin LLM ni base de datos).

- Corrección manual: cuánto del cuerpo final no es lo que generó el agente (`output/correcciones_manuales.diff`, que
  escribe verify) y qué procedimientos se tocaron a mano. Es el indicador principal de calidad de la generación.
- Costo de agentes: invocaciones del CLI por agente y resultado, y minutos (`logs/calls.jsonl`).
- Pruebas ejecutadas: casos OK y FALLA de `pruebas_ejecutadas.json`.
"""
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

DIFF_FILE = Path("output") / "correcciones_manuales.diff"
CALLS_FILE = Path("logs") / "calls.jsonl"
TESTS_FILE = "pruebas_ejecutadas.json"
HUNK_RE = re.compile(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@")
UNIT_RE = re.compile(r"^\s*(?:PROCEDURE|FUNCTION)\s+([A-Za-z_][\w$#]*)", re.IGNORECASE)
OUTSIDE_UNIT = "(fuera de procedimientos)"
# Clases de línea agregada a mano. La traza la inyecta tools/instrumentar_traza.py: no es corrección de lógica.
# La guarda de error es un patrón repetido: candidato a hacerse cumplir en verify o a generarse por código.
TRACE_RE = re.compile(r"^\s*PRC_TRZ\s*\(", re.IGNORECASE)
GUARD_RE = re.compile(r"^\s*(IF\s+NVL\(\s*\w+\.CODIGO\s*,\s*C_OK\s*\)\s*<>\s*C_OK\s+THEN|RETURN;|END IF;)\s*$", re.IGNORECASE)
LINE_CLASSES = ("traza", "guarda_error", "logica")


def _units_by_line(body_lines: list[str]) -> list[str]:
    """Para cada línea del cuerpo (base 1 en índice-1), el último PROCEDURE/FUNCTION declarado antes o en ella."""
    current, owners = OUTSIDE_UNIT, []
    for line in body_lines:
        match = UNIT_RE.match(line)
        if match:
            current = match.group(1).upper()
        owners.append(current)
    return owners


def classify_line(text: str) -> str:
    """Clase de una línea agregada a mano: 'traza', 'guarda_error' o 'logica'."""
    if TRACE_RE.match(text):
        return "traza"
    return "guarda_error" if GUARD_RE.match(text) else "logica"


def parse_diff(diff_text: str) -> list[dict]:
    """Bloques de un diff unificado: línea de inicio en el archivo nuevo y las líneas cambiadas dentro del bloque.

    Returns:
        Lista de {'inicio': int, 'agregadas': [(número de línea nuevo, clase)], 'quitadas': int}.
    """
    hunks: list[dict] = []
    new_line = 0
    for line in diff_text.splitlines():
        match = HUNK_RE.match(line)
        if match:
            new_line = int(match.group(1))
            hunks.append({"inicio": new_line, "agregadas": [], "quitadas": 0})
            continue
        if not hunks or line.startswith(("+++", "---")):
            continue
        if line.startswith("+"):
            hunks[-1]["agregadas"].append((new_line, classify_line(line[1:])))
            new_line += 1
        elif line.startswith("-"):
            hunks[-1]["quitadas"] += 1
        else:
            new_line += 1
    return hunks


def correction_metrics(run_dir: Path) -> dict:
    """Tasa de corrección manual del cuerpo y procedimientos corregidos a mano.

    Returns:
        {'existe': False} si no hay diff; si lo hay: bloques, líneas agregadas y quitadas, líneas del cuerpo final,
        líneas agregadas por clase (traza, guarda_error, logica), porcentaje del cuerpo final escrito a mano sin contar la
        traza, y los procedimientos corregidos (con sus líneas agregadas que no son traza).
    """
    diff_path = run_dir / DIFF_FILE
    bodies = sorted((run_dir / "output").glob("*.pkb"))
    if not diff_path.exists() or not bodies:
        return {"existe": False}
    body_lines = bodies[0].read_text(encoding="utf-8", errors="replace").splitlines()
    hunks = parse_diff(diff_path.read_text(encoding="utf-8", errors="replace"))
    owners = _units_by_line(body_lines)
    def owner_of(number: int) -> str:
        return owners[min(max(number, 1), len(owners)) - 1] if owners else OUTSIDE_UNIT

    touched: Counter = Counter()  # líneas que no son traza, por unidad
    classes: Counter = Counter()
    for hunk in hunks:
        for number, kind in hunk["agregadas"]:
            classes[kind] += 1
            if kind != "traza":
                touched[owner_of(number)] += 1
        if not hunk["agregadas"]:  # un bloque que solo quita líneas cuenta como unidad tocada, sin líneas agregadas
            touched.setdefault(owner_of(hunk["inicio"]), 0)
    added = sum(len(hunk["agregadas"]) for hunk in hunks)
    corrected = added - classes["traza"]
    removed = sum(hunk["quitadas"] for hunk in hunks)
    total_units = len({owner for owner in owners if owner != OUTSIDE_UNIT})
    touched_units = [name for name in touched if name != OUTSIDE_UNIT]
    return {
        "existe": True, "bloques": len(hunks), "agregadas": added, "quitadas": removed, "lineas_cuerpo": len(body_lines),
        "por_clase": {kind: classes.get(kind, 0) for kind in LINE_CLASSES},
        "pct_cuerpo_manual": round(100 * corrected / len(body_lines), 1) if body_lines else None,
        "unidades_cuerpo": total_units, "unidades_tocadas": len(touched_units),
        "pct_unidades_tocadas": round(100 * len(touched_units) / total_units) if total_units else None,
        "por_unidad": dict(touched.most_common()),
    }


def agent_cost_metrics(run_dir: Path) -> dict:
    """Invocaciones del CLI por agente (ok, transitorio, error) y minutos, de logs/calls.jsonl."""
    path = run_dir / CALLS_FILE
    if not path.exists():
        return {"existe": False}
    agents: dict[str, dict] = defaultdict(lambda: {"llamadas": 0, "ok": 0, "transitorio": 0, "error": 0, "minutos": 0.0})
    for line in path.read_text(encoding="utf-8").splitlines():
        if not line.strip():
            continue
        entry = json.loads(line)
        stats = agents[entry.get("agente", "?")]
        stats["llamadas"] += 1
        stats[entry.get("resultado", "error") if entry.get("resultado") in ("ok", "transitorio") else "error"] += 1
        stats["minutos"] += float(entry.get("segundos", 0)) / 60
    for stats in agents.values():
        stats["minutos"] = round(stats["minutos"], 1)
    calls = sum(s["llamadas"] for s in agents.values())
    wasted = sum(s["transitorio"] + s["error"] for s in agents.values())
    return {
        "existe": True, "llamadas": calls, "fallidas": wasted, "pct_fallidas": round(100 * wasted / calls) if calls else None,
        "minutos": round(sum(s["minutos"] for s in agents.values()), 1), "por_agente": dict(sorted(agents.items())),
    }


def executed_tests_metrics(run_dir: Path) -> dict:
    """Casos ejecutados en desarrollo y su resultado."""
    path = run_dir / TESTS_FILE
    if not path.exists():
        return {"existe": False}
    cases = json.loads(path.read_text(encoding="utf-8"))
    results = Counter(str(case.get("resultado", "?")) for case in cases)
    return {
        "existe": True, "casos": len(cases), "ok": results.get("OK", 0), "por_resultado": dict(results),
        "pct_ok": round(100 * results.get("OK", 0) / len(cases)) if cases else None,
    }


def quality_metrics(run_dir: Path) -> dict:
    """Todas las medidas de calidad y costo de una corrida."""
    return {
        "correccion_manual": correction_metrics(run_dir),
        "costo_agentes": agent_cost_metrics(run_dir),
        "pruebas": executed_tests_metrics(run_dir),
    }
