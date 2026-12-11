"""Arma casos de escenario_pruebas.json para PRC_CONSULTAR_SOLICITUD a partir del barrido (`barrido_consulta.jsonl`).

Para cada caso del catálogo que incluye la consulta y espera un rechazo o una notificación, busca en el barrido una
combinación que dé el código esperado, y en un rechazo también la regla que el catálogo asigna al caso. El esperado sale del
catálogo, nunca de lo que devolvió el paquete: el barrido solo propone datos. Los casos sin combinación se listan aparte.

Uso: python -X utf8 tools/armar_escenario_consulta.py [--corrida NOMBRE] [--aplicar]
Sin --aplicar solo escribe `propuesta_escenario_consulta.json`. Con --aplicar guarda una copia de `escenario_pruebas.json`
y agrega los casos nuevos.
"""
import argparse
import json
import shutil
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
OPERATION = "PRC_CONSULTAR_SOLICITUD"
NOTIFICATION = "NOTIFICACION"
BASE_USER = "UTPLSQL"
VARIANT_ORDER = ["base", "mora_10", "mora_60", "mora_120", "mora_170", "mora_200", "mora_dato", "amparo_04", "amparo_05",
                 "amparo_06", "amparo_07", "amparo_08", "sucursal_ajena", "sin_aviso"]
# No se arman: exigen que la base falle, escribir, o dependen de rutinas que en dev están vacías (ver la skill factory-rule-tests).
SKIPPED = {
    "TC-RN-018-1": "PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE es un esqueleto en dev: siempre devuelve N",
    "TC-RN-019-1": "FUN_TIENE_PERI_CARENCIA solo da S con filas en PD_DETALLE_POLIZAS y PD_COTIZACIONES, vacías en dev",
}
DB_FAILURE_CODES = {1112, 1111, 1114, 3005, 1205, 1202, 1301, 1307}


def load(path: Path) -> object:
    """Lee un JSON UTF-8."""
    return json.loads(path.read_text(encoding="utf-8"))


def load_sweep(path: Path) -> list[dict]:
    """Líneas del barrido, ordenadas para que la elección sea siempre la misma."""
    rows = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
    rank = {name: index for index, name in enumerate(VARIANT_ORDER)}
    return sorted(rows, key=lambda row: (rank.get(row["variante"], 99), row["solicitud"]))


def matches(case: dict, row: dict) -> bool:
    """True si la combinación del barrido produce lo que el catálogo espera para el caso."""
    expected = case["esperado"]
    code = expected["codigo"]
    if expected.get("categoria") == NOTIFICATION:
        return row["obtenido"] == 0 and code in (row["advertencias"] or []) and "P_FCHA_AVISO" in row["entrada"]
    return row["obtenido"] == code and row["regla_obtenida"] == case["regla"]


def entry_for_case(row: dict) -> dict:
    """Entrada del caso: la del barrido, con el usuario solo si no es el de la entrada base del escenario."""
    entry = dict(row["entrada"])
    if row.get("usuario") and row["usuario"] != BASE_USER:
        entry["P_USUARIO"] = row["usuario"]
    return entry


def build_case(case: dict, row: dict, today: str) -> dict:
    """Caso de escenario con su entrada, la descripción del dato y la comprobación de salida si es una notificación."""
    item = {"id": case["id"], "operacion": OPERATION, "entrada": entry_for_case(row),
            "datos": (f"Barrido de PRC_CONSULTAR_SOLICITUD del {today} (barrido_consulta.jsonl): solicitud {row['solicitud']}, "
                      f"grupo {row['grupo']}, sucursal {row['entrada']['P_CDGO_SUCURSAL']}, variante {row['variante']}; "
                      f"devolvió código {row['obtenido']}" + (f" regla {row['regla_obtenida']}" if row["regla_obtenida"] else "")
                      + (f" y advertencias {row['advertencias']}" if row["advertencias"] else ""))}
    if case["esperado"].get("categoria") == NOTIFICATION:
        item["comprobar"] = [{"campo": "FCHA_PGO", "no_nulo": True}]
    return item


def propose(run: str) -> tuple[list[dict], list[dict]]:
    """(casos armados, casos sin dato con su motivo)."""
    run_dir = ROOT / "runs" / run
    catalog = load(run_dir / "casos_prueba.json")["casos"]
    scenario = load(run_dir / "escenario_pruebas.json")
    known = {item["id"] for item in scenario["casos"]}
    rows, today = load_sweep(run_dir / "barrido_consulta.jsonl"), date.today().isoformat()
    built, missing = [], []
    for case in catalog:
        code = case["esperado"]["codigo"]
        if OPERATION not in case["operaciones"] or code == 0 or case["id"] in known:
            continue
        if case["id"] in SKIPPED:
            missing.append({"id": case["id"], "motivo": SKIPPED[case["id"]]})
        elif code in DB_FAILURE_CODES:
            missing.append({"id": case["id"], "motivo": f"el código {code} exige que falle la base o una operación que escribe"})
        else:
            row = next((candidate for candidate in rows if matches(case, candidate)), None)
            if row:
                built.append(build_case(case, row, today))
            else:
                missing.append({"id": case["id"], "motivo": f"el barrido no encontró una solicitud que dé {code} con la regla {case['regla']}"})
    return built, missing


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--aplicar", action="store_true")
    args = parser.parse_args()
    run_dir = ROOT / "runs" / args.corrida
    built, missing = propose(args.corrida)
    (run_dir / "propuesta_escenario_consulta.json").write_text(
        json.dumps({"casos": built, "sin_dato": missing}, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"[escenario] {len(built)} casos armados, {len(missing)} sin dato")
    for item in missing:
        print(f"  sin dato {item['id']}: {item['motivo']}")
    if args.aplicar and built:
        target = run_dir / "escenario_pruebas.json"
        shutil.copy2(target, target.with_name(f"escenario_pruebas.json.bak_{date.today():%Y%m%d}"))
        scenario = load(target)
        scenario["casos"].extend(built)
        target.write_text(json.dumps(scenario, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"[escenario] {len(built)} casos agregados a {target.name}")


if __name__ == "__main__":
    main()
