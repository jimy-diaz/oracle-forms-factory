"""Caché de pasos: no se vuelve a llamar al agente si sus entradas no cambiaron."""
import hashlib
import json
import threading
from pathlib import Path


def digest_of(*parts: str | Path) -> str:
    """Hash estable del contenido de textos y archivos (en el orden dado)."""
    sha = hashlib.sha256()
    for part in parts:
        data = part.read_bytes() if isinstance(part, Path) else str(part).encode("utf-8")
        sha.update(hashlib.sha256(data).digest())
    return sha.hexdigest()


class StepCache:
    """Registro persistente de pasos completados, seguro para uso desde varios hilos."""

    def __init__(self, path: Path, enabled: bool = True) -> None:
        self._path = path
        self._enabled = enabled
        self._lock = threading.Lock()

    def _load(self) -> dict[str, str]:
        """Lee el registro; vacío si no existe."""
        if not self._path.exists():
            return {}
        return json.loads(self._path.read_text(encoding="utf-8"))

    def is_fresh(self, step: str, digest: str, outputs: list[Path]) -> bool:
        """True si el paso ya se hizo con las mismas entradas y sus salidas existen."""
        if not self._enabled or not all(path.exists() for path in outputs):
            return False
        with self._lock:
            return self._load().get(step) == digest

    def record(self, step: str, digest: str) -> None:
        """Anota que el paso terminó con estas entradas."""
        with self._lock:
            data = self._load()
            data[step] = digest
            self._path.parent.mkdir(parents=True, exist_ok=True)
            self._path.write_text(json.dumps(data, indent=2), encoding="utf-8")
