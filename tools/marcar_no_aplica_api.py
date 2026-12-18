"""Marca como "No aplica a la API" los casos en plantilla que no tienen un resultado observable en la API por diseño.

Por decisión de la persona aprobadora (DA-47, 2026-12-18), los casos de las categorías `pantalla`, `inalcanzable` e
`integracion_externa` de `motivos_no_ejecutables.json` salen del denominador de la guía: no cuentan como ejecutados ni
como pendientes, y su motivo queda visible. Lee `motivos_no_ejecutables.json`, `pruebas_ejecutadas.json`,
`evidencias_exito.json` y `verificaciones_codigo.json` de la corrida y escribe `no_aplica_api.json`. No toca la base.
Un caso que después se ejecuta o se verifica por código deja de figurar en el archivo la próxima vez que se corre.

Uso: python -X utf8 tools/marcar_no_aplica_api.py --run runs/<corrida> [--run ...] [--solo-informe]
"""
import argparse
import json
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TARGET_FILE = "no_aplica_api.json"
CATEGORIES = ("pantalla", "inalcanzable", "integracion_externa")
DECISION = "DA-47"


def load_json(path: Path) -> dict | list:
    """Lee un JSON de la corrida; vacío si no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def covered_cases(run: Path) -> set[str]:
    """Casos ejecutados con OK, con evidencia de éxito o verificados por código: nunca son 'No aplica'."""
    executed = load_json(run / "pruebas_ejecutadas.json") or []
    done = {row["caso"] for row in executed if row.get("resultado") == "OK"}
    done |= set((load_json(run / "evidencias_exito.json") or {}).get("casos", {}))
    done |= set((load_json(run / "verificaciones_codigo.json") or {}).get("casos", {}))
    return done


def build(run: Path) -> dict:
    """Contenido de `no_aplica_api.json` para una corrida.

    Args:
        run: carpeta de la corrida.

    Returns:
        Diccionario con la decisión, la fecha y los casos marcados con su categoría y motivo.
    """
    reasons = (load_json(run / "motivos_no_ejecutables.json") or {}).get("casos", {})
    done = covered_cases(run)
    cases = {case_id: {"categoria": reason["categoria"], "etiqueta": reason["etiqueta"], "motivo": reason["motivo"]}
             for case_id, reason in sorted(reasons.items()) if reason["categoria"] in CATEGORIES and case_id not in done}
    return {"descripcion": ("Casos sin resultado observable en la API por diseño (lógica de pantalla, inalcanzables desde las operaciones "
                            "públicas o resueltos por una rutina externa). No cuentan como ejecutados ni como pendientes: salen del "
                            "denominador de la guía. Lo escribe tools/marcar_no_aplica_api.py."),
            "da": DECISION, "fecha": date.today().isoformat(), "categorias": list(CATEGORIES), "casos": cases}


def main() -> None:
    """Escribe el archivo de cada corrida y muestra el conteo por categoría."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--run", action="append", required=True)
    parser.add_argument("--solo-informe", action="store_true", help="no escribe no_aplica_api.json")
    args = parser.parse_args()
    for run_arg in args.run:
        run = Path(run_arg) if Path(run_arg).is_absolute() else ROOT / run_arg
        result = build(run)
        if not args.solo_informe:
            (run / TARGET_FILE).write_text(json.dumps(result, ensure_ascii=False, indent=1), encoding="utf-8")
        counts: dict[str, int] = {}
        for case in result["casos"].values():
            counts[case["categoria"]] = counts.get(case["categoria"], 0) + 1
        print(f"{run.name}: {len(result['casos'])} casos no aplican a la API {counts}")


if __name__ == "__main__":
    main()
