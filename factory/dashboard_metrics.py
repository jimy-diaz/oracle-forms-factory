"""Medidas de una corrida para el tablero, calculadas de sus artefactos (sin LLM)."""
import json
import re
from collections import Counter
from pathlib import Path

from factory.gates import GATE_ARTIFACTS, is_gate_valid
from factory.quality_metrics import quality_metrics

RECALL_RE = re.compile(r"alcance:\s*(\d+).*?aplica al paquete:\s*(\d+)\s*\((\d+)%\)", re.DOTALL)
FINDINGS_RE = re.compile(r"Hallazgos:\s*(\d+)")
PENDING_RE = re.compile(r"--\s*PENDIENTE:")
IMPLICIT_KIND = "regla_implicita"


def _read_json(path: Path) -> object | None:
    """Contenido JSON de un archivo, o None si no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _pct(part: int, total: int) -> int | None:
    """Porcentaje entero, o None si no hay total."""
    return round(100 * part / total) if total else None


def _gate(run_dir: Path, gate: str) -> dict:
    """Estado de un gate: aprobado alguna vez, vigente, quién y cuándo."""
    record = _read_json(run_dir / f"{gate}.approved.json")
    if not record:
        return {"aprobado": False, "vigente": False, "por": "", "fecha": ""}
    return {"aprobado": True, "vigente": is_gate_valid(run_dir, gate), "por": record.get("aprobado_por", ""), "fecha": str(record.get("fecha_utc", ""))[:10]}


def _rules(run_dir: Path) -> dict:
    """Conteos del catálogo de reglas."""
    rules = _read_json(run_dir / "rules.json") or []
    applicable = [rule for rule in rules if rule.get("aplica_a_paquete")]
    return {
        "total": len(rules), "aplican": len(applicable), "pct_aplican": _pct(len(applicable), len(rules)),
        "modo": dict(Counter(rule.get("modo_aplicacion") for rule in rules)),
        "confianza": dict(Counter(rule.get("confianza") for rule in applicable)),
    }


def _recall(run_dir: Path) -> dict:
    """Cobertura del catálogo RN del documento, leída de recall.md."""
    path = run_dir / "recall.md"
    match = RECALL_RE.search(path.read_text(encoding="utf-8")) if path.exists() else None
    if not match:
        return {"total": None, "cubiertos": None, "pct": None}
    return {"total": int(match.group(1)), "cubiertos": int(match.group(2)), "pct": int(match.group(3))}


def _design(run_dir: Path) -> dict:
    """Tamaño del diseño."""
    design = _read_json(run_dir / "design.json")
    if not design:
        return {"existe": False}
    procedures = design.get("procedimientos", [])
    return {
        "existe": True, "procedimientos": len(procedures), "codigos": len(design.get("codigos", [])),
        "publicas": sum(1 for proc in procedures if proc.get("visibilidad") == "publico"),
        "abiertas": len(design.get("decisiones_abiertas", [])),
    }


def _code(run_dir: Path) -> dict:
    """Paquete generado, hallazgos de verify y comentarios pendientes."""
    bodies = sorted((run_dir / "output").glob("*.pkb"))
    report = run_dir / "report.md"
    match = FINDINGS_RE.search(report.read_text(encoding="utf-8")) if report.exists() else None
    body = bodies[0].read_text(encoding="utf-8", errors="replace") if bodies else ""
    return {
        "generado": bool(bodies), "kb_cuerpo": round(len(body.encode("utf-8")) / 1024) if bodies else 0,
        "hallazgos": int(match.group(1)) if match else None, "pendientes": len(PENDING_RE.findall(body)),
    }


def _objects(run_dir: Path) -> dict:
    """Objetos de base de datos encontrados, analizados y con resumen de negocio."""
    data = _read_json(run_dir / "objetos_bd.json")
    if not data:
        return {"existe": False}
    analyzed, skipped = len(data.get("objetos", {})), len(data.get("no_analizados", []))
    summaries = _read_json(run_dir / "objetos_bd_resumen.json")
    return {
        "existe": True, "encontrados": analyzed + skipped, "analizados": analyzed, "no_analizados": skipped,
        "pct_analizados": _pct(analyzed, analyzed + skipped),
        "con_resumen": len(summaries) if summaries is not None else None,
        "pct_resumen": _pct(len(summaries), analyzed) if summaries is not None else None,
    }


def _questions(questions: list[dict]) -> dict:
    """Conteos de preguntas. Las reglas implícitas se cuentan aparte para no tapar las decisiones."""
    explicit = [q for q in questions if q["tipo"] != IMPLICIT_KIND]
    implicit = [q for q in questions if q["tipo"] == IMPLICIT_KIND]
    answered = sum(1 for q in explicit if q["estado"] in ("respondida", "descartada"))
    return {
        "explicitas": len(explicit), "abiertas": sum(1 for q in explicit if q["estado"] == "abierta"),
        "respondidas": answered, "pct_respondidas": _pct(answered, len(explicit)),
        "por_responsable": dict(Counter(q["responsable"] for q in explicit if q["estado"] == "abierta")),
        "implicitas": len(implicit), "implicitas_abiertas": sum(1 for q in implicit if q["estado"] == "abierta"),
        "implicitas_cubiertas": sum(1 for q in implicit if q["estado"] == "cubierta"),
    }


def compute_run_metrics(run_dir: Path, questions: list[dict]) -> dict:
    """Todas las medidas de una corrida."""
    forma, _, package = run_dir.name.partition("__")
    return {
        "nombre": run_dir.name, "forma": forma, "paquete": package,
        "gates": {gate: _gate(run_dir, gate) for gate in GATE_ARTIFACTS},
        "reglas": _rules(run_dir), "recall": _recall(run_dir), "diseno": _design(run_dir),
        "codigo": _code(run_dir), "objetos": _objects(run_dir), "preguntas": _questions(questions),
        "calidad": quality_metrics(run_dir),
    }
