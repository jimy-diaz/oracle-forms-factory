"""Imprime, por corrida, el control "Tamaño de campos" del último report.md y cuántos avisos numéricos tiene.

Uso: python tools/resumen_tamanos.py
"""
from pathlib import Path

RUNS = Path(__file__).resolve().parent.parent / "runs"


def summarize(report: Path) -> None:
    """Muestra la fila del control, sus hallazgos y el número de avisos numéricos."""
    lines = report.read_text(encoding="utf-8").splitlines()
    print(f"=== {report.parent.name}")
    print("\n".join(line for line in lines if line.startswith("Procedimientos en el diseño") or line.startswith("| Tamaño de campos")))
    inside = False
    for line in lines:
        if line.startswith("## Tamaño de campos"):
            inside = True
            continue
        if inside and line.startswith("## "):
            break
        if inside and line.strip():
            print(line)
    numeric = [line for line in lines if "Tamaño de campos (aviso)" in line]
    print(f"avisos: {len(numeric)}")
    for line in numeric[:5]:
        print("  " + line)


if __name__ == "__main__":
    for path in sorted(RUNS.glob("*/report.md")):
        summarize(path)
