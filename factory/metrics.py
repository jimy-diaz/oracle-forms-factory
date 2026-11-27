"""Métricas de corrida: duración por fase y llamadas a herramientas de los agentes."""
import json
import re
import threading
import time
from collections.abc import Callable
from datetime import datetime, timezone
from pathlib import Path

TOOL_LINE_RE = re.compile(r"^\[tool\] (?!status)")
METRICS_FILE = "metrics.json"
CALLS_FILE = "calls.jsonl"
_CALLS_LOCK = threading.Lock()


def count_tool_calls(log_dir: Path, since: float) -> int:
    """Llamadas a herramientas en los logs modificados desde 'since' (epoch)."""
    total = 0
    for log in log_dir.glob("*.log"):
        if log.stat().st_mtime >= since:
            lines = log.read_text(encoding="utf-8", errors="replace").splitlines()
            total += sum(1 for line in lines if TOOL_LINE_RE.match(line))
    return total


def record_agent_call(log_path: Path, agent: str, seconds: float, result: str) -> None:
    """Agrega una invocación del CLI a logs/calls.jsonl (una línea por invocación, reintentos incluidos).

    Args:
        log_path: log de la invocación; su carpeta recibe calls.jsonl.
        agent: nombre del agente invocado.
        seconds: duración de la invocación.
        result: 'ok', 'transitorio' o 'error'.
    """
    text = log_path.read_text(encoding="utf-8", errors="replace") if log_path.exists() else ""
    entry = {
        "log": log_path.name,
        "agente": agent,
        "resultado": result,
        "segundos": round(seconds, 1),
        "llamadas_herramientas": sum(1 for line in text.splitlines() if TOOL_LINE_RE.match(line)),
        "bytes_log": len(text.encode("utf-8")),
        "epoch": time.time(),
    }
    with _CALLS_LOCK:
        with (log_path.parent / CALLS_FILE).open("a", encoding="utf-8") as calls:
            calls.write(json.dumps(entry, ensure_ascii=False) + "\n")


def agent_call_stats(log_dir: Path, since: float) -> dict[str, int]:
    """Invocaciones al CLI desde 'since' y cuántas fueron reintentos (misma salida invocada más de una vez)."""
    path = log_dir / CALLS_FILE
    if not path.exists():
        return {"llamadas_agente": 0, "reintentos": 0}
    entries = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    recent = [entry for entry in entries if entry["epoch"] >= since]
    return {"llamadas_agente": len(recent), "reintentos": len(recent) - len({entry["log"] for entry in recent})}


def measure_phase(run_dir: Path, phase: str, action: Callable[[], object]) -> object:
    """Ejecuta una fase y registra duración, llamadas a herramientas, invocaciones al agente y reintentos en metrics.json."""
    started = time.time()
    status = "ok"
    try:
        return action()
    except Exception:
        status = "error"
        raise
    finally:
        record = {
            "fase": phase,
            "estado": status,
            "segundos": round(time.time() - started, 1),
            "llamadas_herramientas": count_tool_calls(run_dir / "logs", started),
            **agent_call_stats(run_dir / "logs", started),
            "fecha_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        }
        _append(run_dir / METRICS_FILE, record)


def _append(path: Path, record: dict) -> None:
    """Agrega un registro al historial de métricas."""
    history = json.loads(path.read_text(encoding="utf-8")) if path.exists() else []
    history.append(record)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(history, indent=2, ensure_ascii=False), encoding="utf-8")
