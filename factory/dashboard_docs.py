"""Documentos de una corrida incrustados en el tablero para previsualizarlos y descargarlos sin servidor (sin LLM).

Un HTML abierto desde disco no puede leer otros archivos, así que el contenido viaja dentro del propio HTML,
comprimido (zlib) y en base64; el navegador lo descomprime con DecompressionStream.
"""
import base64
import zlib
from pathlib import Path

MAX_EMBED_BYTES = 3_000_000
MARKDOWN_SUFFIX = ".md"


def _pack(raw: bytes) -> str:
    """Contenido comprimido con zlib y codificado en base64."""
    return base64.b64encode(zlib.compress(raw, 9)).decode("ascii")


def embed_documents(run_dir: Path, documents: list[dict]) -> list[dict]:
    """Agrega a cada documento su nombre, tipo, tamaño y contenido incrustado.

    Args:
        run_dir: carpeta de la corrida.
        documents: lista con `titulo` y `ruta` (relativa a `runs/`, con el nombre de la corrida al inicio).
    Returns:
        Los mismos documentos con `nombre`, `tipo` (`md` o `codigo`), `bytes` y `contenido`. El contenido es None si el
        archivo supera MAX_EMBED_BYTES o no existe.
    """
    embedded = []
    for document in documents:
        path = run_dir / document["ruta"].split("/", 1)[1]
        raw = path.read_bytes() if path.is_file() else None
        embedded.append({
            **document, "nombre": path.name, "tipo": "md" if path.suffix == MARKDOWN_SUFFIX else "codigo",
            "bytes": len(raw) if raw is not None else 0,
            "contenido": _pack(raw) if raw is not None and len(raw) <= MAX_EMBED_BYTES else None,
        })
    return embedded
