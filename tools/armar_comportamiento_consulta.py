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


def oracle_first_notice(cursor, solicitud: int) -> dict | None:
    """Primer aviso de la mora de la deuda vigente (mismo orden que la consulta) y el significado de sus estados en CG_REF_CODES."""
    debt = oracle_debt(cursor, solicitud)
    if not debt:
        return None
    row = one(cursor, """SELECT a.SNA_ESTDO_SNSTRO, a.SNA_ESTDO_PGO,
        (SELECT SUBSTR(r.RV_MEANING, 1, 100) FROM CG_REF_CODES r WHERE r.RV_DOMAIN = 'ESTADO_SINIESTRO' AND r.RV_LOW_VALUE = a.SNA_ESTDO_SNSTRO AND ROWNUM = 1),
        (SELECT SUBSTR(r.RV_MEANING, 1, 100) FROM CG_REF_CODES r WHERE r.RV_DOMAIN = 'ESTADO_SINIESPAGO' AND r.RV_LOW_VALUE = a.SNA_ESTDO_PGO AND ROWNUM = 1)
        FROM AVSOS_SNSTROS a WHERE a.SNA_NMRO_ITEM = :s AND a.SNA_FCHA_SNSTRO = TO_DATE(:m, 'YYYY-MM-DD') AND a.SNA_ESTDO_PGO IN ('00', '03')
        ORDER BY a.SNA_RAM_CDGO, a.SNA_NMRO_SNSTRO FETCH FIRST 1 ROWS ONLY""", s=solicitud, m=debt["mora"])
    return dict(zip(("estado", "pago", "sig_estado", "sig_pago"), row)) if row else None


def oracle_first_concept(cursor, solicitud: int) -> dict | None:
    """Primer concepto guardado de los avisos de la mora (mismo orden que la consulta), su tipo de valor y su total por periodos."""
    debt = oracle_debt(cursor, solicitud)
    if not debt:
        return None
    row = one(cursor, """SELECT v.VSN_CNCPTO_VLOR, v.VSN_PRDOS, v.VSN_VLOR_AVSDO, v.VSN_VLOR_CNSTTDO, p.VPR_TPO_VLOR
        FROM VLRES_SNSTROS v INNER JOIN AVSOS_SNSTROS a ON a.SNA_NMRO_SNSTRO = v.VSN_NMRO_SNSTRO AND a.SNA_RAM_CDGO = v.VSN_RAM_CDGO
        INNER JOIN VLRES_PRDCTO p ON p.VPR_RAM_CDGO = v.VSN_RAM_CDGO AND p.VPR_CDGO = v.VSN_CNCPTO_VLOR
        WHERE a.SNA_NMRO_ITEM = :s AND a.SNA_FCHA_SNSTRO = TO_DATE(:m, 'YYYY-MM-DD') AND a.SNA_ESTDO_PGO IN ('00', '03')
        ORDER BY v.VSN_RAM_CDGO, v.VSN_NMRO_SNSTRO, v.VSN_CDGO_AMPRO, v.VSN_CNCPTO_VLOR FETCH FIRST 1 ROWS ONLY""", s=solicitud, m=debt["mora"])
    return dict(zip(("concepto", "prdos", "avisado", "constituido", "tipo"), row)) if row and row[1] else None


def oracle_notice_policy(cursor, solicitud: int) -> dict | None:
    """Llaves de póliza del primer aviso de la mora de la deuda vigente y póliza del riesgo vigente (RSGOS_VGNTES)."""
    debt = oracle_debt(cursor, solicitud)
    if not debt:
        return None
    row = one(cursor, """SELECT a.SNA_NMRO_PLZA, a.SNA_CLSE_PLZA, a.SNA_RAM_CDGO, v.RVI_NMRO_PLZA
        FROM AVSOS_SNSTROS a JOIN RSGOS_VGNTES v ON v.RVI_NMRO_ITEM = a.SNA_NMRO_ITEM
        WHERE a.SNA_NMRO_ITEM = :s AND a.SNA_FCHA_SNSTRO = TO_DATE(:m, 'YYYY-MM-DD') AND a.SNA_ESTDO_PGO IN ('00', '03')
        ORDER BY a.SNA_RAM_CDGO, a.SNA_NMRO_SNSTRO FETCH FIRST 1 ROWS ONLY""", s=solicitud, m=debt["mora"])
    return dict(zip(("plza", "clse", "ram", "plza_vigente"), row)) if row else None


def oracle_first_insured(cursor, solicitud: int) -> dict | None:
    """Primer concepto guardado de los avisos de la mora y su valor asegurado en RSGOS_VGNTES_AVLOR (lo que busca F_VALORES_ASEGURADOS)."""
    debt = oracle_debt(cursor, solicitud)
    if not debt:
        return None
    row = one(cursor, """SELECT v.VSN_CNCPTO_VLOR, l.RVL_VLOR FROM VLRES_SNSTROS v
        INNER JOIN AVSOS_SNSTROS a ON a.SNA_NMRO_SNSTRO = v.VSN_NMRO_SNSTRO AND a.SNA_RAM_CDGO = v.VSN_RAM_CDGO
        INNER JOIN RSGOS_VGNTES_AVLOR l ON l.RVL_NMRO_ITEM = a.SNA_NMRO_ITEM AND l.RVL_NMRO_PLZA = a.SNA_NMRO_PLZA AND l.RVL_CLSE_PLZA = '00'
            AND l.RVL_RAM_CDGO = v.VSN_RAM_CDGO AND l.RVL_CDGO_AMPRO = v.VSN_CDGO_AMPRO AND l.RVL_CNCPTO_VLOR = v.VSN_CNCPTO_VLOR
        WHERE a.SNA_NMRO_ITEM = :s AND a.SNA_FCHA_SNSTRO = TO_DATE(:m, 'YYYY-MM-DD') AND a.SNA_ESTDO_PGO IN ('00', '03')
        ORDER BY v.VSN_RAM_CDGO, v.VSN_NMRO_SNSTRO, v.VSN_CDGO_AMPRO, v.VSN_CNCPTO_VLOR FETCH FIRST 1 ROWS ONLY""", s=solicitud, m=debt["mora"])
    return {"concepto": row[0], "asegurado": row[1]} if row and row[1] is not None else None


def oracle_vigente_values(cursor, solicitud: int) -> dict | None:
    """Conceptos del amparo básico 01 en RSGOS_VGNTES_AVLOR ordenados por concepto (de 1 a 4), para una solicitud sin avisos ni recibos anteriores."""
    if one(cursor, "SELECT 1 FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :s AND ROWNUM = 1", s=solicitud):
        return None
    cursor.execute("""SELECT RVL_CNCPTO_VLOR, RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :s AND RVL_CDGO_AMPRO = '01'
        AND RVL_CLSE_PLZA = '00' ORDER BY RVL_CNCPTO_VLOR""", s=solicitud)
    rows = cursor.fetchall()
    return {"conceptos": [(code, value) for code, value in rows]} if 0 < len(rows) <= 4 else None


def vigente_values_checks(o: dict) -> list[dict] | None:
    """RN-NEW-69: un concepto por cada valor del riesgo vigente, en orden de concepto, con asegurado y avisado mensual iguales a RVL_VLOR."""
    if any(_whole(value) is None for _code, value in o["conceptos"]):
        return None
    checks = [eq("CONCEPTOS", len(o["conceptos"]))]
    for index, (code, value) in enumerate(o["conceptos"], start=1):
        checks += [eq(f"CONCEPTOS({index}).CNCPTO_VLOR", code), eq(f"CONCEPTOS({index}).ASGRDO", _whole(value)),
                   eq(f"CONCEPTOS({index}).VLOR_AVSDO_MENSUAL", _whole(value))]
    return checks


def oracle_basic_coverage(cursor, solicitud: int) -> dict | None:
    """Amparo básico (APR_TPO_AMPRO = 'B') del riesgo vigente de la solicitud, solo si hay exactamente uno con valor entero."""
    cursor.execute("""SELECT a.RVA_CDGO_AMPRO, a.RVA_VLOR_ASGRDO_FLTNTE FROM RSGOS_VGNTES_AMPRO a
        INNER JOIN AMPROS_PRDCTO p ON p.APR_CDGO_AMPRO = a.RVA_CDGO_AMPRO AND p.APR_RAM_CDGO = a.RVA_RAM_CDGO
        WHERE a.RVA_NMRO_ITEM = :s AND p.APR_TPO_AMPRO = 'B'""", s=solicitud)
    rows = cursor.fetchall()
    if len(rows) != 1 or _whole(rows[0][1]) is None:
        return None
    return {"amparo": rows[0][0], "faltante": rows[0][1]}
def basic_coverage_checks(o: dict) -> list[dict] | None:
    """RN-NEW-67: el riesgo vigente devuelto trae el amparo básico y su valor asegurado faltante de RSGOS_VGNTES_AMPRO."""
    return [eq("RIESGOS(1).CDGO_AMPRO", o["amparo"]), eq("RIESGOS(1).VLOR_ASGRDO_FLTNTE", _whole(o["faltante"]))]
def oracle_vigente(cursor, solicitud: int) -> dict | None:
    """Solicitud con riesgo vigente: sin amparo adicional la consulta carga riesgos y conceptos."""
    return {"vigente": True} if one(cursor, "SELECT 1 FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :s AND ROWNUM = 1", s=solicitud) else None


def _whole(value: float) -> int | None:
    """Entero si el valor no tiene decimales (se compara como número exacto); None si los tiene."""
    return int(value) if value is not None and float(value).is_integer() else None


def monthly_checks(o: dict) -> list[dict] | None:
    """RN-NEW-09: el mensual avisado es el total entre los periodos (fórmula del POST-QUERY de VSN); solo conceptos no de recuperación."""
    monthly = _whole(o["avisado"] / o["prdos"])
    if o["tipo"] == "R" or o["prdos"] < 2 or monthly is None:
        return None
    return [eq("CONCEPTOS(1).CNCPTO_VLOR", o["concepto"]), eq("CONCEPTOS(1).PRDOS", int(o["prdos"])),
            eq("CONCEPTOS(1).VLOR_AVSDO_MENSUAL", monthly)]


def recovery_checks(o: dict) -> list[dict] | None:
    """RN-NEW-10: en recuperación el constituido mensual es el total sin dividir; solo prueba algo con constituido y periodos mayores."""
    if o["tipo"] != "R" or o["prdos"] < 2 or not o["constituido"] or _whole(o["constituido"]) is None:
        return None
    return [eq("CONCEPTOS(1).CNCPTO_VLOR", o["concepto"]), eq("CONCEPTOS(1).VLOR_CNSTTDO_MENSUAL", _whole(o["constituido"]))]


@dataclass
class Spec:
    """Un caso de comportamiento: qué oráculo usar, qué comprobar y qué descripción dejar en `datos`."""

    case_id: str
    oracle: Callable
    checks: Callable[[dict], list[dict] | None]
    note: str
    prefer: Callable[[dict], bool] = lambda oracle: True
    entry_extra: dict | None = None
    control: tuple[str, ...] = ()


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
    Spec("TC-RN-075-A-1", oracle_first_notice,
         lambda o: [eq("AVISOS(1).ESTDO_SNSTRO", o["estado"]), eq("AVISOS(1).SIGNIFICADO_ESTDO_SNSTRO", o["sig_estado"])] if o["sig_estado"] else None,
         "significado del estado del siniestro en CG_REF_CODES, dominio ESTADO_SINIESTRO"),
    Spec("TC-RN-075-B-1", oracle_first_notice,
         lambda o: [eq("AVISOS(1).ESTDO_PGO", o["pago"]), eq("AVISOS(1).SIGNIFICADO_ESTDO_PGO", o["sig_pago"])] if o["sig_pago"] else None,
         "significado del estado de pago en CG_REF_CODES, dominio ESTADO_SINIESPAGO"),
    Spec("TC-RN-NEW-09-1", oracle_first_concept, monthly_checks,
         "VLRES_SNSTROS del aviso guardado: el mensual avisado es VSN_VLOR_AVSDO / VSN_PRDOS (POST-QUERY de VSN en la forma)"),
    Spec("TC-RN-NEW-05-1", oracle_notice_policy,
         lambda o: [eq("NMRO_PLZA", int(o["plza"])), eq("CLSE_PLZA", o["clse"]), eq("RAM_CDGO", o["ram"])] if o["plza"] == o["plza_vigente"] else None,
         "llaves de póliza y ramo del aviso guardado (AVSOS_SNSTROS), que el POST-QUERY de SNA copia a la deuda"),
    Spec("TC-RN-NEW-11-1", oracle_first_insured, lambda o: [eq("CONCEPTOS(1).CNCPTO_VLOR", o["concepto"]), eq("CONCEPTOS(1).ASGRDO", _whole(o["asegurado"]))]
         if _whole(o["asegurado"]) is not None else None,
         "valor asegurado del primer concepto en RSGOS_VGNTES_AVLOR (RVL_VLOR), que es lo que busca F_VALORES_ASEGURADOS"),
    Spec("TC-RN-NEW-69-1", oracle_vigente_values, vigente_values_checks,
         "un concepto por cada fila de RSGOS_VGNTES_AVLOR del amparo 01, ordenados por concepto; el asegurado y el avisado mensual son RVL_VLOR (Mantis 25237)"),
    Spec("TC-RN-NEW-67-1", oracle_basic_coverage, basic_coverage_checks,
         "amparo básico del riesgo vigente (APR_TPO_AMPRO = 'B') y su RVA_VLOR_ASGRDO_FLTNTE; solo comprueba lo que la consulta "
         "devuelve en RIESGOS, no los campos internos SNA_/AMS_VLOR_*"),
    Spec("TC-RN-082-1", oracle_vigente, lambda o: [eq("CONCEPTOS", 0), eq("RIESGOS", 0)],
         "con amparo adicional 04 la consulta no carga riesgos ni conceptos; control: sin amparo la misma solicitud carga riesgos y conceptos",
         entry_extra={"P_CDGO_AMPRO": "04"}, control=("CONCEPTOS", "RIESGOS")),
    Spec("TC-RN-110-1", oracle_vigente, lambda o: [eq("CONCEPTOS", 0), eq("RIESGOS", 0)],
         "con amparo adicional 05 no se carga ningún riesgo ni concepto automático; control: sin amparo la misma solicitud los carga",
         entry_extra={"P_CDGO_AMPRO": "05"}, control=("CONCEPTOS", "RIESGOS")),
    Spec("TC-RN-NEW-10-1", oracle_first_concept, recovery_checks,
         "VLRES_SNSTROS del aviso guardado: en recuperación (VPR_TPO_VLOR R) el constituido mensual es VSN_VLOR_CNSTTDO sin dividir"),
]


def explicit_candidates(text: str) -> list[dict]:
    """Candidatos de `--solicitudes SOLICITUD:SUCURSAL,...` con la entrada de la variante base del barrido (aviso de hoy, sin mora).

    Raises:
        SystemExit: si un elemento no tiene el formato SOLICITUD:SUCURSAL con números.
    """
    out = []
    for item in text.split(","):
        solicitud, _, sucursal = item.strip().partition(":")
        if not (solicitud.isdigit() and sucursal.isdigit()):
            raise SystemExit(f"--solicitudes inválido: {item} (formato SOLICITUD:SUCURSAL)")
        out.append({"solicitud": int(solicitud), "entrada": {"P_NMRO_SLCTUD": int(solicitud), "P_CDGO_SUCURSAL": int(sucursal),
                                                           "P_CDGO_COMPANIA": 40, "P_FCHA_AVISO": "HOY"}})
    return out


def sweep_candidates(run_dir: Path, limit: int) -> list[dict]:
    """Filas del barrido con código 0, fecha de aviso y sin mora informada, una por solicitud."""
    rows = [json.loads(line) for line in (run_dir / "barrido_consulta.jsonl").read_text(encoding="utf-8").splitlines() if line.strip()]
    seen, out = set(), []
    for row in rows:
        if row["obtenido"] == 0 and row["variante"] == "base" and "P_FCHA_MRA" not in row["entrada"] and row["solicitud"] not in seen:
            seen.add(row["solicitud"])
            out.append(row)
    return out[:limit]


def control_loads(consulta: Consulta, entry: dict, fields: tuple[str, ...]) -> bool:
    """Control: la misma solicitud, sin el amparo adicional, devuelve cantidades mayores que 0 en los campos dados."""
    code, _warnings, values = consulta.run(entry, list(fields))
    return code == 0 and all(str(values.get(field, "0")).isdigit() and int(values[field]) > 0 for field in fields)


def find_case(spec: Spec, cursor, consulta: Consulta, candidates: list[dict]) -> tuple[dict | None, int, int]:
    """(caso armado, candidatos con oráculo, candidatos que no coincidieron). Prefiere los que cumplen `prefer`."""
    usable, mismatches, found = 0, 0, []
    for row in candidates:
        oracle = spec.oracle(cursor, row["solicitud"])
        checks = spec.checks(oracle) if oracle else None
        if not checks:
            continue
        usable += 1
        entry_in = {**row["entrada"], **(spec.entry_extra or {})}
        code, _warnings, values = consulta.run(entry_in, [item["campo"] for item in checks])
        report = check_output(checks, values, date.today().isoformat())
        if spec.control and not control_loads(consulta, row["entrada"], spec.control):
            continue
        if code == 0 and all(item["ok"] for item in report):
            found.append((spec.prefer(oracle), row, checks))
            if found[-1][0]:
                break
        else:
            mismatches += 1
    if not found:
        return None, usable, mismatches
    _, row, checks = sorted(found, key=lambda item: not item[0])[0]
    entry = {key: value for key, value in {**row["entrada"], **(spec.entry_extra or {})}.items() if key != "P_USUARIO"}
    datos = (f"Solicitud {row['solicitud']} (sucursal {entry['P_CDGO_SUCURSAL']}): el valor esperado sale de un SELECT a las tablas, "
             f"{spec.note}; no de la salida del paquete (barrido del {date.today().isoformat()})")
    return {"id": spec.case_id, "operacion": OPERATION, "entrada": entry, "datos": datos, "comprobar": checks}, usable, mismatches


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--aplicar", action="store_true")
    parser.add_argument("--candidatos", type=int, default=60)
    parser.add_argument("--solicitudes", help="SOLICITUD:SUCURSAL separados por coma; se prueban antes que las del barrido")
    parser.add_argument("--casos", help="solo estos casos, separados por coma (por ejemplo TC-RN-075-A-1,TC-RN-NEW-09-1)")
    args = parser.parse_args()
    only = set(args.casos.split(",")) if args.casos else None
    run_dir = ROOT / "runs" / args.corrida
    known = {item["id"] for item in json.loads((run_dir / "escenario_pruebas.json").read_text(encoding="utf-8"))["casos"]}
    built, pending = [], []
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        consulta = Consulta(args.corrida, cursor)
        candidates = (explicit_candidates(args.solicitudes) if args.solicitudes else []) + sweep_candidates(run_dir, args.candidatos)
        for spec in (item for item in SPECS if item.case_id not in known and (only is None or item.case_id in only)):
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
