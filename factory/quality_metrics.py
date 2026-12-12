"""Medidas de calidad y costo de una corrida, calculadas de sus artefactos (sin LLM ni base de datos).

- Corrección manual: cuánto código del paquete final no es lo que escribió el agente, comparado por tokens y sin contar
  la traza (`PRC_TRZ`), los comentarios ni el formato. Suma dos tramos:
    1. salida original del agente (`output/agente/`, que `generate` guarda desde el 2026-12-12) contra las partes y la
       especificación actuales: ahí caen las correcciones aprobadas que `tools/aplicar_reemplazos.py` aplica a las partes;
    2. partes ensambladas contra el `.pkb` (`output/correcciones_manuales.diff`, que escribe verify): ediciones solo del
       cuerpo.
  Es el indicador principal de calidad de la generación.
- Costo de agentes: invocaciones del CLI por agente y resultado, y minutos (`logs/calls.jsonl`).
- Pruebas ejecutadas: casos OK y FALLA de `pruebas_ejecutadas.json`.
"""
import json
import re
from collections import Counter, defaultdict
from difflib import SequenceMatcher
from pathlib import Path

DIFF_FILE = Path("output") / "correcciones_manuales.diff"
AGENT_DIR = Path("output") / "agente"
PARTS_DIR = Path("output") / "parts"
CALLS_FILE = Path("logs") / "calls.jsonl"
TESTS_FILE = "pruebas_ejecutadas.json"
ORIGIN_FILE = "ORIGEN.txt"  # en output/agente/: de dónde salió la copia si no la guardó generate (p.ej. una versión de git)
AGENT_SUFFIXES = (".sql", ".pks")
HUNK_RE = re.compile(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,(\d+))? @@")
UNIT_RE = re.compile(r"^\s*(?:PROCEDURE|FUNCTION)\s+([A-Za-z_][\w$#]*)", re.IGNORECASE)
OUTSIDE_UNIT = "(fuera de procedimientos)"
# La traza la inyecta tools/instrumentar_traza.py y reacomoda las líneas vecinas: no es corrección de lógica.
TRACE_RE = re.compile(r"^\s*PRC_TRZ\s*\(", re.IGNORECASE)
LITERAL_RE = re.compile(r"('(?:[^']|'')*')")
TOKEN_RE = re.compile(r"'(?:[^']|'')*'|[A-Za-z_][\w$#]*|\d+(?:\.\d+)?|<>|!=|:=|=>|\|\||<=|>=|\S")


def _strip_comment(line: str) -> str:
    """La línea sin su comentario `--` (respeta los literales entre comillas simples)."""
    quoted = False
    for index, char in enumerate(line):
        if char == "'":
            quoted = not quoted
        elif not quoted and line.startswith("--", index):
            return line[:index]
    return line


def _upper_outside_literals(code: str) -> str:
    """Mayúsculas en todo menos en los literales: PL/SQL no distingue mayúsculas, pero un texto sí cambia."""
    pieces = LITERAL_RE.split(code)
    return "".join(piece if piece.startswith("'") else piece.upper() for piece in pieces)


def _normalized(lines: list[str], first: int = 1) -> list[tuple[int, str]]:
    """Líneas con código (número, texto en mayúsculas con espacios colapsados), sin traza, comentarios ni líneas vacías."""
    result = []
    for number, line in enumerate(lines, first):
        if TRACE_RE.match(line):
            continue
        code = " ".join(_strip_comment(line).split())
        if code:
            result.append((number, _upper_outside_literals(code)))
    return result


def _tokens(lines: list[tuple[int, str]]) -> list[tuple[str, int]]:
    """Tokens de código con su número de línea."""
    return [(match.group(0), number) for number, code in lines for match in TOKEN_RE.finditer(code)]


def changed_lines(old_lines: list[str], new_lines: list[str], first_new: int = 1) -> tuple[set[int], int]:
    """Líneas del texto nuevo cuyo código difiere del viejo, comparando por tokens (el formato y la traza no cuentan).

    Primero alinea por líneas normalizadas; en cada tramo distinto compara los tokens, así que una sentencia partida en
    varias líneas sin cambiar su código no cuenta.

    Returns:
        (números de línea del texto nuevo con código cambiado o agregado, tokens quitados).
    """
    old, new = _normalized(old_lines), _normalized(new_lines, first_new)
    touched: set[int] = set()
    removed = 0
    outer = SequenceMatcher(None, [code for _, code in old], [code for _, code in new], autojunk=False)
    for tag, i1, i2, j1, j2 in outer.get_opcodes():
        if tag == "equal":
            continue
        before, after = _tokens(old[i1:i2]), _tokens(new[j1:j2])
        inner = SequenceMatcher(None, [t for t, _ in before], [t for t, _ in after], autojunk=False)
        for kind, k1, k2, m1, m2 in inner.get_opcodes():
            if kind == "equal":
                continue
            removed += k2 - k1
            if m2 > m1:
                touched.update(number for _, number in after[m1:m2])
            elif after:
                touched.add(after[min(m1, len(after) - 1)][1])
            elif new:  # el tramo nuevo no tiene código: se atribuye a la línea con código más cercana
                touched.add(new[min(j1, len(new) - 1)][0])
    return touched, removed


def _units_by_line(lines: list[str]) -> list[str]:
    """Para cada línea (índice = número - 1), el último PROCEDURE/FUNCTION declarado antes o en ella."""
    current, owners = OUTSIDE_UNIT, []
    for line in lines:
        match = UNIT_RE.match(line)
        if match:
            current = match.group(1).upper()
        owners.append(current)
    return owners


def parse_diff(diff_text: str) -> list[dict]:
    """Bloques de un diff unificado con sus líneas viejas y nuevas (contexto incluido) y la primera línea nueva.

    Returns:
        Lista de {'inicio': int, 'viejas': [str], 'nuevas': [str], 'traza': int (líneas PRC_TRZ agregadas)}.
    """
    hunks: list[dict] = []
    for line in diff_text.splitlines():
        match = HUNK_RE.match(line)
        if match:
            hunks.append({"inicio": int(match.group(1)), "viejas": [], "nuevas": [], "traza": 0})
            continue
        if not hunks or line.startswith(("+++", "---")):
            continue
        kind, text = line[:1], line[1:]
        if kind in (" ", ""):
            hunks[-1]["viejas"].append(text)
            hunks[-1]["nuevas"].append(text)
        elif kind == "-":
            hunks[-1]["viejas"].append(text)
        elif kind == "+":
            hunks[-1]["nuevas"].append(text)
            hunks[-1]["traza"] += bool(TRACE_RE.match(text))
    return hunks


def _attribute(lines: set[int], owners: list[str], counter: Counter) -> None:
    """Suma las líneas cambiadas a la unidad (procedimiento o función) que las contiene."""
    for number in lines:
        counter[owners[min(max(number, 1), len(owners)) - 1] if owners else OUTSIDE_UNIT] += 1


def _body_edits(run_dir: Path, owners: list[str]) -> dict:
    """Tramo 2: ediciones del .pkb respecto de las partes ensambladas, desde correcciones_manuales.diff."""
    path = run_dir / DIFF_FILE
    if not path.exists():
        return {"existe": False, "lineas": 0, "por_unidad": Counter(), "traza": 0, "bloques": 0, "bloques_reales": 0}
    hunks = parse_diff(path.read_text(encoding="utf-8", errors="replace"))
    units: Counter = Counter()
    total = real = 0
    for hunk in hunks:
        touched, removed = changed_lines(hunk["viejas"], hunk["nuevas"], hunk["inicio"])
        real += bool(touched or removed)
        total += len(touched)
        _attribute(touched, owners, units)
    return {"existe": True, "lineas": total, "por_unidad": units, "traza": sum(h["traza"] for h in hunks),
            "bloques": len(hunks), "bloques_reales": real}


def _part_edits(run_dir: Path) -> dict:
    """Tramo 1: partes y especificación actuales contra la salida original del agente (output/agente/)."""
    agent_dir = run_dir / AGENT_DIR
    if not agent_dir.is_dir() or not any(path.suffix in AGENT_SUFFIXES for path in agent_dir.iterdir()):
        return {"existe": False, "lineas": 0, "por_unidad": Counter(), "archivos": {}, "origen": ""}
    units: Counter = Counter()
    files: dict[str, int] = {}
    origin = agent_dir / ORIGIN_FILE
    for original in sorted(path for path in agent_dir.iterdir() if path.suffix in AGENT_SUFFIXES):
        current = run_dir / PARTS_DIR / original.name if original.suffix == ".sql" else run_dir / "output" / original.name
        if not current.exists():
            continue
        new_lines = current.read_text(encoding="utf-8", errors="replace").splitlines()
        touched, _ = changed_lines(original.read_text(encoding="utf-8", errors="replace").splitlines(), new_lines)
        files[original.name] = len(touched)
        _attribute(touched, _units_by_line(new_lines), units)
    return {"existe": True, "lineas": sum(files.values()), "por_unidad": units, "archivos": files,
            "origen": origin.read_text(encoding="utf-8").strip().splitlines()[0] if origin.exists() else "generate"}


def correction_metrics(run_dir: Path) -> dict:
    """Código del paquete final que no escribió el agente, por tramo y por procedimiento.

    Returns:
        {'existe': False} si no hay .pkb o no hay con qué comparar. Si no: líneas con código cambiado en cada tramo
        (`lineas_partes`, `lineas_cuerpo_editado`), su suma sobre las líneas del cuerpo final, unidades tocadas, las
        unidades más corregidas y las líneas de traza agregadas (informativo, no cuentan). `completo` es False si falta
        la salida original del agente: entonces solo se mide el cuerpo y las correcciones aprobadas en las partes no se ven.
    """
    bodies = sorted((run_dir / "output").glob("*.pkb"))
    if not bodies:
        return {"existe": False}
    body_lines = bodies[0].read_text(encoding="utf-8", errors="replace").splitlines()
    owners = _units_by_line(body_lines)
    parts, body = _part_edits(run_dir), _body_edits(run_dir, owners)
    if not parts["existe"] and not body["existe"]:
        return {"existe": False}
    units = parts["por_unidad"] + body["por_unidad"]
    total_units = len({owner for owner in owners if owner != OUTSIDE_UNIT})
    touched_units = [name for name in units if name != OUTSIDE_UNIT]
    lines = parts["lineas"] + body["lineas"]
    return {
        "existe": True, "completo": parts["existe"], "origen_agente": parts["origen"], "lineas_cuerpo": len(body_lines),
        "lineas_partes": parts["lineas"], "lineas_cuerpo_editado": body["lineas"], "lineas_corregidas": lines,
        "pct_cuerpo_manual": round(100 * lines / len(body_lines), 1) if body_lines else None,
        "bloques_diff": body["bloques"], "bloques_diff_reales": body["bloques_reales"], "lineas_traza": body["traza"],
        "unidades_cuerpo": total_units, "unidades_tocadas": len(touched_units),
        "pct_unidades_tocadas": round(100 * len(touched_units) / total_units) if total_units else None,
        "por_unidad": dict(units.most_common()), "por_archivo_agente": parts["archivos"],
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
        stats[entry.get("resultado") if entry.get("resultado") in ("ok", "transitorio") else "error"] += 1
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
