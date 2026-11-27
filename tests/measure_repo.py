"""Medición manual de los analizadores sobre el repositorio real de la base (no es una prueba unitaria).

Uso: python tests/measure_repo.py
"""
import os
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import DB_REPO_ROOT  # noqa: E402
from factory.plsql_units import declared_routines, parse_trigger, split_package_body, standalone_routine  # noqa: E402


def read(path: Path) -> str:
    """Lee un archivo del repositorio tolerando bytes inválidos."""
    return path.read_text(encoding="utf-8", errors="replace")


def measure_triggers() -> None:
    """Triggers que el analizador no reconoce."""
    folder = DB_REPO_ROOT / "Triggers"
    bad = []
    files = sorted(folder.glob("*.trg"))
    for path in files:
        info = parse_trigger(read(path))
        if not info or not info.table or not info.events:
            bad.append((path.name, info))
    print(f"triggers: {len(files)}, no reconocidos: {len(bad)} {[b[0] for b in bad[:8]]}")


def measure_packages() -> None:
    """Paquetes cuyas rutinas declaradas no se encuentran todas en el cuerpo."""
    folder = DB_REPO_ROOT / "Packages"
    started, total, ok, fails = time.time(), 0, 0, []
    for body in sorted(folder.glob("*.pkb")):
        spec = body.with_suffix(".pks")
        if not spec.exists():
            continue
        total += 1
        found = {s.name for s in split_package_body(read(body)) if s.bounded}
        declared = {name for name, _, _ in declared_routines(read(spec))}
        if declared <= found:
            ok += 1
        else:
            fails.append((body.stem, len(declared), sorted(declared - found)[:3]))
    print(f"paquetes: {total}, completos: {ok} ({100 * ok // max(total, 1)} %), {time.time() - started:.1f} s")
    for item in fails[:15]:
        print("  falla:", item)


def measure_routines() -> None:
    """Procedimientos y funciones sueltos cuyo nombre no coincide con el archivo."""
    bad = total = 0
    for folder in ("Procedimientos", "Funciones"):
        for path in (DB_REPO_ROOT / folder).iterdir():
            total += 1
            routine = standalone_routine(read(path))
            if not routine or routine.name != path.stem.upper():
                bad += 1
                if bad <= 3:
                    print("  suelta no reconocida:", path.name, routine and routine.name)
    print(f"rutinas sueltas: {total}, no reconocidas: {bad}")


if __name__ == "__main__":
    measure_triggers()
    measure_packages()
    measure_routines()
    print(len(os.listdir(DB_REPO_ROOT / "Triggers")), "archivos de triggers")
