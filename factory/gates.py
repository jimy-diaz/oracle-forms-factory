"""Compuertas humanas: la aprobación queda atada al hash del archivo aprobado."""
import hashlib
import json
from datetime import datetime, timezone
from pathlib import Path

# Gate -> artefacto que la persona aprueba.
GATE_ARTIFACTS = {"gate1": "rules.json", "gate2": "design.json"}


def file_sha256(path: Path) -> str:
    """Hash SHA-256 del contenido de un archivo."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _approval_path(run_dir: Path, gate: str) -> Path:
    """Ruta del registro de aprobación de un gate."""
    return run_dir / f"{gate}.approved.json"


def approve_gate(run_dir: Path, gate: str, approver: str, exceptions: str = "") -> Path:
    """Registra la aprobación de un gate por una persona.

    Args:
        run_dir: carpeta de la corrida.
        gate: 'gate1' (catálogo de reglas) o 'gate2' (diseño).
        approver: nombre de quien aprueba.
        exceptions: motivo por el que se aprueba pese a hallazgos de la verificación previa; queda en el registro.
    Raises:
        FileNotFoundError: si aún no existe el artefacto a aprobar.
    """
    artifact = run_dir / GATE_ARTIFACTS[gate]
    if not artifact.exists():
        raise FileNotFoundError(f"No existe {artifact.name}; ejecuta antes la fase que lo produce")
    record = {
        "aprobado_por": approver,
        "fecha_utc": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "artefacto": artifact.name,
        "sha256": file_sha256(artifact),
    }
    if exceptions:
        record["excepciones"] = exceptions
    target = _approval_path(run_dir, gate)
    target.write_text(json.dumps(record, indent=2, ensure_ascii=False), encoding="utf-8")
    return target


def is_gate_valid(run_dir: Path, gate: str) -> bool:
    """True si hay aprobación y el artefacto no cambió desde que se aprobó."""
    approval = _approval_path(run_dir, gate)
    artifact = run_dir / GATE_ARTIFACTS[gate]
    if not approval.exists() or not artifact.exists():
        return False
    record = json.loads(approval.read_text(encoding="utf-8"))
    return record.get("sha256") == file_sha256(artifact)
