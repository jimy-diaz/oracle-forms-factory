"""Siembra output/agente/ de una corrida vieja con una versión de git de sus partes, para medir la corrección manual.

`generate` guarda la salida intacta del agente en output/agente/ desde el 2026-12-12. Las corridas anteriores no la
tienen: esta herramienta toma las partes (`output/parts/sec_*.sql`) y la especificación de un commit y las copia ahí,
con un ORIGEN.txt que dice de qué commit salen. Si ese commit ya traía correcciones, la medida es una cota inferior.
No escribe si output/agente/ ya existe, salvo con --reemplazar.

Uso:
    python -X utf8 tools/sembrar_salida_agente.py --corrida IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS [--ref COMMIT] [--reemplazar]
Sin --ref usa el primer commit que versionó las partes de la corrida.
"""
import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def git(*args: str) -> bytes:
    """Salida de un comando git en el repositorio (falla si git falla)."""
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, check=True).stdout


def first_commit(path: str) -> str:
    """Primer commit que tocó una ruta."""
    commits = git("log", "--format=%h", "--reverse", "--", path).decode().split()
    if not commits:
        raise SystemExit(f"git no tiene historia de {path}")
    return commits[0]


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", required=True)
    parser.add_argument("--ref", default="", help="Commit del que salen las partes (por defecto, el primero que las versionó)")
    parser.add_argument("--reemplazar", action="store_true", help="Reescribe output/agente/ si ya existe")
    args = parser.parse_args(argv)
    run = f"runs/{args.corrida}"
    target = ROOT / run / "output" / "agente"
    if target.exists() and not args.reemplazar:
        raise SystemExit(f"{target} ya existe: usa --reemplazar si quieres sembrarlo otra vez")
    ref = args.ref or first_commit(f"{run}/output/parts")
    package = args.corrida.partition("__")[2]
    names = [name for name in git("ls-tree", "--name-only", ref, f"{run}/output/parts/").decode().splitlines() if name.endswith(".sql")]
    names += [f"{run}/output/{package}.pks"]
    target.mkdir(parents=True, exist_ok=True)
    for name in names:
        (target / Path(name).name).write_bytes(git("show", f"{ref}:{name}"))
    date = git("show", "-s", "--format=%ad", "--date=short", ref).decode().strip()
    (target / "ORIGEN.txt").write_text(f"git {ref} ({date}): cota inferior, no incluye correcciones anteriores a ese commit\n", encoding="utf-8")
    print(f"{len(names)} archivos de {ref} ({date}) -> {target}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
