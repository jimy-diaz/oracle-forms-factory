"""Fases tablero y resumen: HTML con todas las corridas y RESUMEN_CORRIDA.md por corrida (sin LLM)."""
import json
from datetime import date
from pathlib import Path

from factory.config import RUNS_ROOT, RunParams
from factory.dashboard_detail import documents, run_detail
from factory.dashboard_docs import embed_documents
from factory.dashboard_html import render_dashboard
from factory.dashboard_metrics import compute_run_metrics
from factory.dashboard_objects import objects_payload
from factory.questions_doc import render_questions_doc
from factory.questions_registry import QUESTIONS_FILE, build_registry, load_answers
from factory.run_summary_doc import SUMMARY_FILE, render_run_summary

DASHBOARD_FILE = "TABLERO.html"
# Fallas de lectura de los artefactos de una corrida (JSON inválido o con otra forma, archivo ilegible): se aíslan por corrida.
RUN_READ_ERRORS = (OSError, ValueError, KeyError, TypeError, AttributeError, IndexError)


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
    """Todas las corridas de `runs_root`; las que no se pueden leer van en `corridas_con_error`, sin detener el resto.

    Una carpeta `runs_root` inexistente se trata como sin corridas.
    """
    runs: list[dict] = []
    failed: list[dict] = []
    candidates = sorted(path for path in runs_root.iterdir() if _is_run(path)) if runs_root.is_dir() else []
    for path in candidates:
        try:
            runs.append(build_run_payload(path))
        except RUN_READ_ERRORS as error:
            failed.append({"nombre": path.name, "error": f"{type(error).__name__}: {error}"})
    return {"generado": date.today().isoformat(), "corridas": runs, "corridas_con_error": failed}


def run_summary(params: RunParams) -> Path:
    """Fase resumen: escribe RESUMEN_CORRIDA.md (y PREGUNTAS_NEGOCIO.md) de la corrida.

    Returns:
        Ruta de RESUMEN_CORRIDA.md.
    """
    build_run_payload(params.run_dir)
    return params.run_dir / SUMMARY_FILE


def build_dashboard(runs_root: Path) -> Path:
    """Escribe TABLERO.html en `runs_root` y, por cada corrida legible, preguntas_negocio.json y RESUMEN_CORRIDA.md.

    Crea `runs_root` si no existe, para que el tablero salga también sin corridas. Una corrida ilegible se informa en el
    tablero y por la salida de error; no impide generar las demás.

    Returns:
        Ruta del HTML.
    """
    runs_root.mkdir(parents=True, exist_ok=True)
    payload = build_payload(runs_root)
    for run in payload["corridas"]:
        target = runs_root / run["nombre"] / QUESTIONS_FILE
        data = {"generado": payload["generado"], "corrida": run["nombre"], "preguntas": run["preguntas"]}
        target.write_text(json.dumps(data, indent=1, ensure_ascii=False), encoding="utf-8")
    for item in payload["corridas_con_error"]:
        print(f"[tablero] corrida {item['nombre']} no se pudo leer: {item['error']}")
    target = runs_root / DASHBOARD_FILE
    target.write_text(render_dashboard(payload), encoding="utf-8")
    return target


def run_dashboard(params: RunParams) -> Path:
    """Fase tablero con los parámetros de una corrida; solo se usa para ubicar la carpeta `runs/`.

    Returns:
        Ruta del HTML.
    """
    return build_dashboard(params.run_dir.parent)


def run_dashboard_all() -> Path:
    """Fase tablero sin parámetros de corrida: usa la carpeta `runs/` de la fábrica."""
    return build_dashboard(RUNS_ROOT)
