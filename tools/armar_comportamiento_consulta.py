"""Arma casos de comportamiento (resultado 0) de PRC_CONSULTAR_SOLICITUD con un valor esperado que sale de un SELECT.

Cada especificación define qué se consulta en las tablas (el oráculo) y qué campos de la salida se comparan. Una solicitud
solo se acepta cuando la salida del paquete coincide con el oráculo; si no coincide en ninguna se informa como discrepancia,
porque puede ser un defecto del paquete. El esperado nunca se copia de la salida.

Solo lectura (SELECT y la consulta, `ROLLBACK` en cada llamada). No imprime identificaciones ni nombres de personas.

Uso: python -X utf8 tools/armar_comportamiento_consulta.py [--corrida NOMBRE] [--aplicar] [--candidatos N]
Sin --aplicar escribe `propuesta_comportamiento_consulta.json`. Con --aplicar guarda copia de `escenario_pruebas.json` y agrega.
"""
import argparse
import json
import shutil
import sys
from dataclasses import dataclass
from datetime import date
from pathlib import Path
from typing import Callable

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(Path(__file__).resolve().parent))

from factory.compile_phase import connect, connection_settings  # noqa: E402
from factory.test_scenario import check_output  # noqa: E402
from perfilar_consulta import Consulta  # noqa: E402

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
OPERATION = "PRC_CONSULTAR_SOLICITUD"
POLICY_JOIN = ("p.POL_NMRO_PLZA = v.RVI_NMRO_PLZA AND p.POL_CDGO_CLSE = v.RVI_CLSE_PLZA AND p.POL_RAM_CDGO = v.RVI_RAM_CDGO")


def one(cursor, sql: str, **binds) -> tuple | None:
    """Primera fila de un SELECT o None."""
    cursor.execute(sql, **binds)
    return cursor.fetchone()


def oracle_policy(cursor, solicitud: int) -> dict | None:
    """Póliza, clase, ramo, tipo, póliza SIMON y tipo de documento de la persona del riesgo vigente."""
    row = one(cursor, f"""SELECT v.RVI_NMRO_PLZA, v.RVI_CLSE_PLZA, v.RVI_RAM_CDGO, p.POL_TPOPLZA, p.POL_POLIZA_SIMON,
        v.RVI_PRS_TPO_IDNTFCCION FROM RSGOS_VGNTES v JOIN PLZAS p ON {POLICY_JOIN} WHERE v.RVI_NMRO_ITEM = :s
        FETCH FIRST 1 ROWS ONLY""", s=solicitud)
    if not row:
        return None
    return dict(zip(("plza", "clse", "ram", "tipo", "simon", "prs_tpo"), row))


def oracle_current_tenants(cursor, solicitud: int) -> dict | None:
    """Cantidad de arrendatarios del riesgo vigente."""
    row = one(cursor, """SELECT COUNT(*) FROM RSGOS_VGNTES_NITS n WHERE n.RVN_NMRO_ITEM = :s AND EXISTS (SELECT 1 FROM RSGOS_VGNTES v
        WHERE v.RVI_NMRO_ITEM = n.RVN_NMRO_ITEM AND v.RVI_NMRO_PLZA = n.RVN_NMRO_PLZA AND v.RVI_CLSE_PLZA = n.RVN_CLSE_PLZA
        AND v.RVI_RAM_CDGO = n.RVN_RAM_CDGO)""", s=solicitud)
    return {"n": row[0]} if row and row[0] > 0 else None


def oracle_retired_tenants(cursor, solicitud: int) -> dict | None:
    """Arrendatarios de la última modificación de una solicitud sin riesgo vigente, y cuántas modificaciones hay."""
    if one(cursor, "SELECT 1 FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :s AND ROWNUM = 1", s=solicitud):
        return None
    latest = one(cursor, """SELECT COUNT(*) FROM RSGOS_RCBOS_NITS n WHERE n.RRN_NMRO_ITEM = :s AND n.RRN_FCHA_MDFCCION =
        (SELECT MAX(RRN_FCHA_MDFCCION) FROM RSGOS_RCBOS_NITS WHERE RRN_NMRO_ITEM = :s)""", s=solicitud)
    changes = one(cursor, "SELECT COUNT(DISTINCT RRN_FCHA_MDFCCION) FROM RSGOS_RCBOS_NITS WHERE RRN_NMRO_ITEM = :s", s=solicitud)
    return {"n": latest[0], "modificaciones": changes[0]} if latest and latest[0] > 0 else None


def oracle_debt(cursor, solicitud: int) -> dict | None:
    """Mora de la deuda vigente más reciente y si hay una deuda anulada con mora posterior."""
    row = one(cursor, """SELECT TO_CHAR(MAX(CASE WHEN DVA_ESTDO = '01' THEN DVA_FCHA_MRA END), 'YYYY-MM-DD'),
        TO_CHAR(MAX(DVA_FCHA_MRA), 'YYYY-MM-DD') FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :s""", s=solicitud)
    return {"mora": row[0], "anulada_posterior": row[1] != row[0]} if row and row[0] else None


def oracle_notices(cursor, solicitud: int) -> dict | None:
    """Avisos de la mora de la deuda vigente con estado de pago 00 o 03, su suma avisada y si hay otros estados."""
    debt = oracle_debt(cursor, solicitud)
    if not debt:
        return None
    row = one(cursor, """SELECT COUNT(CASE WHEN SNA_ESTDO_PGO IN ('00', '03') THEN 1 END),
        NVL(SUM(CASE WHEN SNA_ESTDO_PGO IN ('00', '03') THEN SNA_VLOR_AVSDO END), 0), COUNT(CASE WHEN SNA_ESTDO_PGO NOT IN ('00', '03') THEN 1 END)
        FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :s AND SNA_FCHA_SNSTRO = TO_DATE(:m, 'YYYY-MM-DD')""", s=solicitud, m=debt["mora"])
    return {"n": row[0], "suma": row[1], "excluidos": row[2]} if row and row[0] > 0 else None


@dataclass
class Spec:
    """Un caso de comportamiento: qué oráculo usar, qué comprobar y qué descripción dejar en `datos`."""

    case_id: str
    oracle: Callable
    checks: Callable[[dict], list[dict] | None]
    note: str
    prefer: Callable[[dict], bool] = lambda oracle: True


def eq(path: str, value) -> dict:
    """Comprobación de igualdad; un número entero va como número."""
    return {"campo": path, "igual": value}


def policy_checks(*paths: str) -> Callable[[dict], list[dict] | None]:
    """Comprobaciones de póliza a partir del oráculo, con las rutas pedidas."""
    def build(o: dict) -> list[dict] | None:
        table = {"NMRO_PLZA": eq("NMRO_PLZA", int(o["plza"])), "CLSE_PLZA": eq("CLSE_PLZA", o["clse"]), "RAM_CDGO": eq("RAM_CDGO", o["ram"]),
                 "TIPO_POLIZA": eq("TIPO_POLIZA", o["tipo"]), "PRS_TPO": eq("PRS_TPO_IDNTFCCION", o["prs_tpo"]),
                 "PRS_NMRO": {"campo": "PRS_NMRO_IDNTFCCION", "no_nulo": True}, "PRS_NMBRE": {"campo": "PRS_NMBRE", "no_nulo": True}}
        if "POLIZA_SIMON" in paths:
            if o["simon"] is None:
                return None
            table["POLIZA_SIMON"] = eq("POLIZA_SIMON", int(o["simon"]))
        return [table[path] for path in paths]
    return build


def tenant_checks(origin: str) -> Callable[[dict], list[dict] | None]:
    """Cantidad y origen de los arrendatarios."""
    return lambda o: [eq("ARRENDATARIOS", o["n"]), eq("ARRENDATARIOS(1).ORIGEN", origin)]


SPECS = [
    Spec("TC-RN-NEW-14-1", oracle_policy, policy_checks("NMRO_PLZA", "CLSE_PLZA", "RAM_CDGO", "TIPO_POLIZA"),
         "póliza, clase y ramo del riesgo vigente (RSGOS_VGNTES) y tipo de PLZAS"),
    Spec("TC-RN-NEW-16-1", oracle_policy, policy_checks("PRS_TPO", "PRS_NMRO", "CLSE_PLZA", "RAM_CDGO"),
         "persona, clase y ramo del riesgo vigente"),
    Spec("TC-RN-NEW-28-1", oracle_policy, policy_checks("POLIZA_SIMON", "NMRO_PLZA"), "póliza SIMON de PLZAS para la póliza resuelta"),
    Spec("TC-RN-NEW-01-1", oracle_policy, policy_checks("PRS_TPO", "PRS_NMRO", "PRS_NMBRE"), "tipo de documento del arrendatario principal"),
    Spec("TC-RN-051-A-1", oracle_current_tenants, tenant_checks("V"), "arrendatarios de RSGOS_VGNTES_NITS del riesgo vigente"),
    Spec("TC-RN-051-B-1", oracle_retired_tenants, tenant_checks("R"), "arrendatarios de RSGOS_RCBOS_NITS sin riesgo vigente"),
    Spec("TC-RN-052-1", oracle_retired_tenants, tenant_checks("R"), "arrendatarios de la última modificación de RSGOS_RCBOS_NITS",
         prefer=lambda o: o["modificaciones"] > 1),
    Spec("TC-RN-072-1", oracle_notices, lambda o: [eq("AVISOS", o["n"])], "avisos de la mora con estado de pago 00 o 03",
         prefer=lambda o: o["excluidos"] > 0),
    Spec("TC-RN-NEW-13-1", oracle_notices, lambda o: [eq("AVISOS", o["n"]), eq("SUM_VLOR_AVSDO", int(o["suma"]))],
         "suma de SNA_VLOR_AVSDO de los avisos de la mora"),
    Spec("TC-RN-071-1", oracle_debt, lambda o: [eq("FCHA_MRA", o["mora"])], "mora de la deuda vigente más reciente (estado 01)",
         prefer=lambda o: o["anulada_posterior"]),
    Spec("TC-RN-270-1", oracle_debt, lambda o: [eq("FCHA_MRA", o["mora"])], "mora de la deuda vigente que se carga sin mora informada"),
]


def sweep_candidates(run_dir: Path, limit: int) -> list[dict]:
    """Filas del barrido con código 0, fecha de aviso y sin mora informada, una por solicitud."""
    rows = [json.loads(line) for line in (run_dir / "barrido_consulta.jsonl").read_text(encoding="utf-8").splitlines() if line.strip()]
    seen, out = set(), []
    for row in rows:
        if row["obtenido"] == 0 and row["variante"] == "base" and "P_FCHA_MRA" not in row["entrada"] and row["solicitud"] not in seen:
            seen.add(row["solicitud"])
            out.append(row)
    return out[:limit]


def find_case(spec: Spec, cursor, consulta: Consulta, candidates: list[dict]) -> tuple[dict | None, int, int]:
    """(caso armado, candidatos con oráculo, candidatos que no coincidieron). Prefiere los que cumplen `prefer`."""
    usable, mismatches, found = 0, 0, []
    for row in candidates:
        oracle = spec.oracle(cursor, row["solicitud"])
        checks = spec.checks(oracle) if oracle else None
        if not checks:
            continue
        usable += 1
        code, _warnings, values = consulta.run(row["entrada"], [item["campo"] for item in checks])
        report = check_output(checks, values, date.today().isoformat())
        if code == 0 and all(item["ok"] for item in report):
            found.append((spec.prefer(oracle), row, checks))
            if found[-1][0]:
                break
        else:
            mismatches += 1
    if not found:
        return None, usable, mismatches
    _, row, checks = sorted(found, key=lambda item: not item[0])[0]
    entry = {key: value for key, value in row["entrada"].items() if key != "P_USUARIO"}
    datos = (f"Solicitud {row['solicitud']} (sucursal {entry['P_CDGO_SUCURSAL']}): el valor esperado sale de un SELECT a las tablas, "
             f"{spec.note}; no de la salida del paquete (barrido del {date.today().isoformat()})")
    return {"id": spec.case_id, "operacion": OPERATION, "entrada": entry, "datos": datos, "comprobar": checks}, usable, mismatches


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--aplicar", action="store_true")
    parser.add_argument("--candidatos", type=int, default=60)
    args = parser.parse_args()
    run_dir = ROOT / "runs" / args.corrida
    known = {item["id"] for item in json.loads((run_dir / "escenario_pruebas.json").read_text(encoding="utf-8"))["casos"]}
    built, pending = [], []
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        consulta = Consulta(args.corrida, cursor)
        candidates = sweep_candidates(run_dir, args.candidatos)
        for spec in (item for item in SPECS if item.case_id not in known):
            case, usable, mismatches = find_case(spec, cursor, consulta, candidates)
            connection.rollback()
            if case:
                built.append(case)
                print(f"[comportamiento] {spec.case_id}: armado con la solicitud {case['entrada']['P_NMRO_SLCTUD']}")
            else:
                pending.append({"id": spec.case_id, "candidatos_con_oraculo": usable, "discrepancias": mismatches})
                print(f"[comportamiento] {spec.case_id}: sin caso ({usable} candidatos con oráculo, {mismatches} no coincidieron)")
    (run_dir / "propuesta_comportamiento_consulta.json").write_text(
        json.dumps({"casos": built, "pendientes": pending}, ensure_ascii=False, indent=1), encoding="utf-8")
    if args.aplicar and built:
        target = run_dir / "escenario_pruebas.json"
        shutil.copy2(target, target.with_name(f"escenario_pruebas.json.bak_{date.today():%Y%m%d}_comportamiento"))
        scenario = json.loads(target.read_text(encoding="utf-8"))
        scenario["casos"].extend(built)
        target.write_text(json.dumps(scenario, ensure_ascii=False, indent=1), encoding="utf-8")
        print(f"[comportamiento] {len(built)} casos agregados a {target.name}")


if __name__ == "__main__":
    main()
