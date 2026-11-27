"""Compara dos clasificaciones (classification.json) de las mismas reglas crudas: la de referencia y la candidata.

Uso:
    python tests/compare_classification.py <corrida_referencia> <corrida_candidata> [--detalle N]

Sirve para validar un cambio en la fase classify (por ejemplo la clasificación por lotes) contra una clasificación
ya revisada por una persona. Mide acuerdo en `aplica_a_paquete` y `modo_aplicacion`, y lista los desacuerdos que
podrían perder una regla (la referencia la conserva y la candidata la descarta).
"""
import argparse
import json
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RUNS_DIR = ROOT / "runs"


def load(run: str) -> dict[str, dict]:
    """Clasificación de una corrida, por id de regla. Acepta el nombre de una corrida de runs/ o una ruta de carpeta."""
    folder = Path(run) if Path(run).is_dir() else RUNS_DIR / run
    path = folder / "classification.json"
    return {item["id"]: item for item in json.loads(path.read_text(encoding="utf-8"))}


def compare(reference: dict[str, dict], candidate: dict[str, dict]) -> dict:
    """Medidas de acuerdo entre dos clasificaciones."""
    shared = sorted(set(reference) & set(candidate))
    modes = Counter((reference[i]["modo_aplicacion"], candidate[i]["modo_aplicacion"]) for i in shared)
    applies = Counter((reference[i]["aplica_a_paquete"], candidate[i]["aplica_a_paquete"]) for i in shared)
    tags_same = sum(reference[i]["rn_propuesto"] == candidate[i]["rn_propuesto"] for i in shared if reference[i]["aplica_a_paquete"] and candidate[i]["aplica_a_paquete"])
    both_apply = sum(1 for i in shared if reference[i]["aplica_a_paquete"] and candidate[i]["aplica_a_paquete"])
    return {
        "reglas": len(shared), "solo_referencia": sorted(set(reference) - set(candidate)), "solo_candidata": sorted(set(candidate) - set(reference)),
        "modo": modes, "aplica": applies, "rn_igual": (tags_same, both_apply),
        "acuerdo_aplica": sum(n for (a, b), n in applies.items() if a == b) / max(len(shared), 1),
        "acuerdo_modo": sum(n for (a, b), n in modes.items() if a == b) / max(len(shared), 1),
        "perdidas": [i for i in shared if reference[i]["aplica_a_paquete"] and not candidate[i]["aplica_a_paquete"]],
        "nuevas": [i for i in shared if not reference[i]["aplica_a_paquete"] and candidate[i]["aplica_a_paquete"]],
    }


def report(result: dict, reference: dict[str, dict], candidate: dict[str, dict], detail: int) -> None:
    """Imprime el resumen y los primeros desacuerdos."""
    print(f"Reglas comparadas: {result['reglas']} (solo referencia: {len(result['solo_referencia'])}, solo candidata: {len(result['solo_candidata'])})")
    print(f"Acuerdo en aplica_a_paquete: {result['acuerdo_aplica']:.1%}   Acuerdo en modo_aplicacion: {result['acuerdo_modo']:.1%}")
    print(f"rn_propuesto igual en reglas que ambas aplican: {result['rn_igual'][0]} de {result['rn_igual'][1]}")
    print("Matriz de modo (referencia -> candidata):")
    for (old, new), count in sorted(result["modo"].items()):
        print(f"  {old:11} -> {new:11} {count}")
    for label, key in (("PERDIDAS (la referencia las aplica y la candidata las descarta)", "perdidas"), ("NUEVAS (la candidata las aplica y la referencia las descartó)", "nuevas")):
        print(f"{label}: {len(result[key])}")
        for rule_id in result[key][:detail]:
            print(f"  {rule_id}\n    ref : {reference[rule_id]['motivo'][:160]}\n    cand: {candidate[rule_id]['motivo'][:160]}")


def main(argv: list[str]) -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description="Compara dos clasificaciones")
    parser.add_argument("referencia")
    parser.add_argument("candidata")
    parser.add_argument("--detalle", type=int, default=10, help="Cuántos desacuerdos mostrar por categoría")
    args = parser.parse_args(argv)
    reference, candidate = load(args.referencia), load(args.candidata)
    report(compare(reference, candidate), reference, candidate, args.detalle)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
