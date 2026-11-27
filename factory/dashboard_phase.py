"""Fases tablero y resumen: HTML con todas las corridas y RESUMEN_CORRIDA.md por corrida (sin LLM)."""
import json
from datetime import date
from pathlib import Path

from factory.config import RunParams
from factory.dashboard_detail import documents, run_detail
from factory.dashboard_docs import embed_documents
from factory.dashboard_html import render_dashboard
from factory.dashboard_metrics import compute_run_metrics
from factory.dashboard_objects import objects_payload
from factory.questions_doc import render_questions_doc
from factory.questions_registry import QUESTIONS_FILE, build_registry, load_answers
from factory.run_summary_doc import SUMMARY_FILE, render_run_summary

DASHBOARD_FILE = "TABLERO.html"


def _is_run(path: Path) -> bool:
    """Una carpeta es una corrida si tiene catálogo de reglas o diseño."""
    return path.is_dir() and "__" in path.name and ((path / "rules.json").exists() or (path / "design.json").exists())


def build_run_payload(run_dir: Path) -> dict:
    """Medidas, detalle, preguntas y objetos de una corrida; deja escritos sus documentos de preguntas y de resumen."""
    questions = build_registry(run_dir)
    (run_dir / "PREGUNTAS_NEGOCIO.md").write_text(render_questions_doc(run_dir.name, questions), encoding="utf-8")
    run = {
        "nombre": run_dir.name, "metricas": compute_run_metrics(run_dir, questions), "preguntas": questions,
        "respuestas": load_answers(run_dir), "objetos": objects_payload(run_dir), "detalle": run_detail(run_dir),
    }
    (run_dir / SUMMARY_FILE).write_text(render_run_summary(run), encoding="utf-8")
    run["detalle"]["documentos"] = embed_documents(run_dir, documents(run_dir))
    return run


def build_payload(runs_root: Path) -> dict:
    """Todas las corridas de `runs_root`."""
    runs = [build_run_payload(path) for path in sorted(runs_root.iterdir()) if _is_run(path)]
    return {"generado": date.today().isoformat(), "corridas": runs}


def run_summary(params: RunParams) -> Path:
    """Fase resumen: escribe RESUMEN_CORRIDA.md (y PREGUNTAS_NEGOCIO.md) de la corrida.

    Returns:
        Ruta de RESUMEN_CORRIDA.md.
    """
    build_run_payload(params.run_dir)
    return params.run_dir / SUMMARY_FILE


def run_dashboard(params: RunParams) -> Path:
    """Escribe TABLERO.html en la carpeta `runs/` y, por cada corrida, preguntas_negocio.json y RESUMEN_CORRIDA.md.

    Args:
        params: parámetros de cualquier corrida; solo se usa para ubicar la carpeta `runs/`.
    Returns:
        Ruta del HTML.
    """
    runs_root = params.run_dir.parent
    payload = build_payload(runs_root)
    for run in payload["corridas"]:
        target = runs_root / run["nombre"] / QUESTIONS_FILE
        data = {"generado": payload["generado"], "corrida": run["nombre"], "preguntas": run["preguntas"]}
        target.write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
    target = runs_root / DASHBOARD_FILE
    target.write_text(render_dashboard(payload), encoding="utf-8")
    return target
