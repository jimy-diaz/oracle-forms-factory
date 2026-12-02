"""Lista las tablas y unidades "Sin cubrir" de trazabilidad.json en cada corrida (revisión rápida)."""
import json
from pathlib import Path

RUNS = Path(__file__).resolve().parent.parent / "runs"
for path in sorted(RUNS.glob("*/trazabilidad.json")):
    data = json.loads(path.read_text(encoding="utf-8"))
    print(f"== {path.parent.name}")
    for row in data["tablas"]:
        if row["categoria"] in ("Sin cubrir", "Regla implementada sin usar la tabla"):
            print(f"  [{row['categoria']}]", end="")
            print(f"  {row['tabla']}: forma {row['operaciones_forma']}, escriben {row['unidades_que_escriben'][:3]}, aplican {row['reglas_que_aplican'][:4]}")
    for row in data["unidades"]:
        if row["categoria"] == "Aplica sin procedimiento":
            print(f"  unidad {row['unidad']}: aplican {row['reglas_que_aplican'][:4]}")
