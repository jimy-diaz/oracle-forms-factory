"""Protección de las correcciones manuales de `output/` frente a un nuevo `generate`.

`generate` siempre vuelve a ensamblar el `.pkb` desde `output/parts/`, aunque todas las secciones salgan de la caché; por eso
una corrección hecha a mano en el `.pkb` se perdía en silencio. Aquí se detecta y se exige confirmarlo.

Cómo se detecta una edición manual:
- Si existe `output/generado.json` (lo escribe `generate`), se compara el hash de cada archivo con el registrado.
- Si no existe (corridas anteriores a esta protección), el cuerpo se compara con lo que ensamblan las partes de `output/parts/`.
  La especificación (`.pks`) no tiene partes, así que en esas corridas no se puede saber si se editó.
"""
import difflib
import hashlib
import json
import re
import shutil
from datetime import datetime, timezone
from pathlib import Path

from factory.body_assembly import FIRST_SECTION, hoist_declarations
from factory.config import SCHEMA, RunParams

RECORD_FILE = "generado.json"
DIFF_FILE = "correcciones_manuales.diff"
SECTION_RE = re.compile(r"sec_(\d+)\.sql$")


def _output(params: RunParams) -> Path:
    """Carpeta con el código generado."""
    return params.run_dir / "output"


def section_numbers(params: RunParams) -> list[int]:
    """Números de las secciones que hay en output/parts/, en orden."""
    parts = _output(params) / "parts"
    found = (SECTION_RE.search(path.name) for path in parts.glob("sec_*.sql")) if parts.is_dir() else ()
    return sorted(int(match.group(1)) for match in found if match)


def assembled_body(params: RunParams, sections: list[int]) -> str:
    """Cuerpo del paquete tal como lo ensambla `generate` a partir de las secciones."""
    texts = {number: (_output(params) / "parts" / f"sec_{number}.sql").read_text(encoding="utf-8").strip("\n") for number in sections}
    parts = [text for _, text in sorted(hoist_declarations(texts).items())] if FIRST_SECTION in texts else list(texts.values())
    header = f"CREATE OR REPLACE PACKAGE BODY {SCHEMA}.{params.paquete} AS\n\n"
    footer = f"\nEND {params.paquete};\n/\n"
    return header + "\n\n".join(parts) + footer


def _sha256(path: Path) -> str:
    """Hash SHA-256 del contenido de un archivo."""
    return hashlib.sha256(path.read_bytes()).hexdigest()


def _read_record(params: RunParams) -> dict:
    """Registro de la última generación; vacío si no existe."""
    path = _output(params) / RECORD_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def record_generated(params: RunParams) -> Path:
    """Registra el hash de lo que acaba de generar `generate`, para detectar ediciones posteriores."""
    out = _output(params)
    record = {"fecha_utc": datetime.now(timezone.utc).isoformat(timespec="seconds")}
    for suffix, key in ((".pks", "pks_sha256"), (".pkb", "pkb_sha256")):
        record[key] = _sha256(out / f"{params.paquete}{suffix}")
    target = out / RECORD_FILE
    target.write_text(json.dumps(record, indent=1), encoding="utf-8")
    return target


def manual_edits(params: RunParams) -> list[str]:
    """Archivos de output/ que alguien editó a mano desde la última generación (vacío si no se puede saber o no hay)."""
    out = _output(params)
    body, spec = out / f"{params.paquete}.pkb", out / f"{params.paquete}.pks"
    record = _read_record(params)
    if record:
        return [path.name for path, key in ((spec, "pks_sha256"), (body, "pkb_sha256")) if path.exists() and _sha256(path) != record.get(key)]
    sections = section_numbers(params)
    if body.exists() and sections and body.read_text(encoding="utf-8") != assembled_body(params, sections):
        return [body.name]
    return []


def write_diff(params: RunParams) -> Path | None:
    """Escribe output/correcciones_manuales.diff: el cuerpo ensamblado de las partes contra el que hay en disco."""
    out = _output(params)
    body, sections = out / f"{params.paquete}.pkb", section_numbers(params)
    if not body.exists() or not sections:
        return None
    generated = assembled_body(params, sections).splitlines()
    edited = body.read_text(encoding="utf-8").splitlines()
    diff = difflib.unified_diff(generated, edited, fromfile="generado por el agente (output/parts)", tofile=f"{body.name} actual", lineterm="")
    target = out / DIFF_FILE
    target.write_text("\n".join(diff) + "\n", encoding="utf-8")
    return target


def manual_edit_report(params: RunParams) -> dict:
    """Resumen de las ediciones manuales de output/ para el reporte de verify.

    Escribe `correcciones_manuales.diff` si el cuerpo se editó y hay partes con qué compararlo.

    Returns:
        `archivos` (editados), `diff` (ruta o None), `agregadas` y `quitadas` (líneas del cuerpo respecto de lo generado) y
        `spec_sin_registro` (True si no hay `generado.json`, así que una edición del .pks no se puede detectar).
    """
    edited = manual_edits(params)
    diff = write_diff(params) if edited else None
    added = removed = 0
    if diff:
        for line in diff.read_text(encoding="utf-8").splitlines():
            added += line.startswith("+") and not line.startswith("+++")
            removed += line.startswith("-") and not line.startswith("---")
    return {"archivos": edited, "diff": diff, "agregadas": added, "quitadas": removed, "spec_sin_registro": not _read_record(params)}


def back_up(params: RunParams, files: list[str]) -> Path:
    """Copia los archivos editados a output/respaldo_manual_<fecha>/ antes de sobrescribirlos."""
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    target = _output(params) / f"respaldo_manual_{stamp}"
    target.mkdir(parents=True)
    for name in files:
        shutil.copy2(_output(params) / name, target / name)
    return target


def guard_manual_edits(params: RunParams) -> None:
    """Se niega a sobrescribir ediciones manuales de output/ salvo que se pida `--sobrescribir-manual`; con la opción, las respalda.

    Raises:
        ValueError: si hay ediciones manuales y no se confirmó sobrescribirlas.
    """
    edited = manual_edits(params)
    if not edited:
        return
    diff = write_diff(params)
    where = f"; el diff está en {diff}" if diff else ""
    if not params.sobrescribir_manual:
        raise ValueError(
            f"{', '.join(edited)} tiene correcciones hechas a mano y generate las perdería{where}. "
            "Pasa las correcciones al diseño o a las decisiones del aprobador, o confirma con --sobrescribir-manual (se respalda antes)"
        )
    print(f"[AVISO] Se sobrescriben correcciones manuales de {', '.join(edited)}; respaldo en {back_up(params, edited)}")
