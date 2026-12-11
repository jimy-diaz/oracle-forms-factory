"""Barrido de PRC_CONSULTAR_SOLICITUD en desarrollo para encontrar datos de prueba por código de resultado.

Arma un conjunto de solicitudes reales con SELECT (vigentes, retiradas, estudiadas, con aviso, de pólizas con otro estado) y
ejecuta la consulta con variantes de fecha y sucursal. Guarda en `barrido_consulta.jsonl` de la corrida qué código, regla,
advertencias y traza dio cada combinación, para elegir después el dato de cada caso sin adivinar.

Protecciones: solo SELECT y la operación de consulta (la fase la declara de solo lectura); cada llamada termina en ROLLBACK;
no se crea ni se modifica nada. No imprime credenciales ni datos de personas.

Uso: python -X utf8 tools/barrer_consulta.py [--corrida NOMBRE] [--por-grupo N] [--reanudar]
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.compile_phase import connect, connection_settings  # noqa: E402
from factory.test_scenario import is_read_only, records_with_warnings, run_case, spec_types  # noqa: E402

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
PACKAGE = "PKG_RGSTRO_SNSTROS"
OPERATION = "PRC_CONSULTAR_SOLICITUD"
USER = "UTPLSQL"
OUTPUT_FILE = "barrido_consulta.jsonl"
WRONG_BRANCH = 513

VARIANTS = {
    "base": {"P_FCHA_AVISO": "HOY"},
    "mora_10": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": "HOY-10"},
    "mora_200": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": "HOY-200"},
    "sin_aviso": {},
}

POLICY_JOIN = "p.POL_NMRO_PLZA = {a}.{n} AND p.POL_CDGO_CLSE = {a}.{c} AND p.POL_RAM_CDGO = {a}.{r}"
GROUPS = {
    "vigente_colectiva": """SELECT v.RVI_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM RSGOS_VGNTES v
        JOIN PLZAS p ON {join} WHERE p.POL_TPOPLZA = 'C' AND v.RVI_FCHA_DSDE_ACTUAL >= ADD_MONTHS(TRUNC(SYSDATE), -24)
        ORDER BY v.RVI_FCHA_MDFCCION DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="v", n="RVI_NMRO_PLZA", c="RVI_CLSE_PLZA", r="RVI_RAM_CDGO")),
    "vigente_individual": """SELECT v.RVI_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM RSGOS_VGNTES v
        JOIN PLZAS p ON {join} WHERE p.POL_TPOPLZA = 'I' AND v.RVI_FCHA_DSDE_ACTUAL >= ADD_MONTHS(TRUNC(SYSDATE), -24)
        ORDER BY v.RVI_FCHA_MDFCCION DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="v", n="RVI_NMRO_PLZA", c="RVI_CLSE_PLZA", r="RVI_RAM_CDGO")),
    "vigente_antigua": """SELECT v.RVI_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM RSGOS_VGNTES v
        JOIN PLZAS p ON {join} WHERE v.RVI_FCHA_DSDE_ACTUAL < DATE '2015-01-01'
        ORDER BY v.RVI_NMRO_ITEM FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="v", n="RVI_NMRO_PLZA", c="RVI_CLSE_PLZA", r="RVI_RAM_CDGO")),
    "retirada": """SELECT n.REN_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM RSGOS_RCBOS_NVDAD n
        JOIN PLZAS p ON {join} WHERE n.REN_CDGO_AMPRO = '01' AND n.REN_TPO_NVDAD = '02' AND n.REN_RAM_CDGO = '12'
        AND NOT EXISTS (SELECT 1 FROM RSGOS_VGNTES v WHERE v.RVI_NMRO_ITEM = n.REN_NMRO_ITEM)
        ORDER BY n.REN_FCHA_NVDAD DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="n", n="REN_NMRO_PLZA", c="REN_CLSE_PLZA", r="REN_RAM_CDGO")),
    "estudiada_fuera": """SELECT e.SES_NMRO, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM SLCTDES_ESTDIOS e
        JOIN PLZAS p ON {join} WHERE NOT EXISTS (SELECT 1 FROM RSGOS_VGNTES v WHERE v.RVI_NMRO_ITEM = e.SES_NMRO)
        ORDER BY e.SES_FCHA_ACTLZCION DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="e", n="SES_NMRO_PLZA", c="SES_CLSE_PLZA", r="SES_RAM_CDGO")),
    "con_aviso": """SELECT a.SNA_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM AVSOS_SNSTROS a
        JOIN PLZAS p ON {join} WHERE a.SNA_ESTDO_SNSTRO <> '06' AND a.SNA_RAM_CDGO = '12'
        ORDER BY a.SNA_FCHA_AVSO DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="a", n="SNA_NMRO_PLZA", c="SNA_CLSE_PLZA", r="SNA_RAM_CDGO")),
    "poliza_no_normal": """SELECT v.RVI_NMRO_ITEM, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO FROM RSGOS_VGNTES v
        JOIN PLZAS p ON {join} WHERE p.POL_ESTADO_PLZA NOT IN ('V', 'A')
        ORDER BY v.RVI_FCHA_MDFCCION DESC FETCH FIRST :n ROWS ONLY""".format(
        join=POLICY_JOIN.format(a="v", n="RVI_NMRO_PLZA", c="RVI_CLSE_PLZA", r="RVI_RAM_CDGO")),
}


WIDE_VARIANTS = {
    "mora_60": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": "HOY-60"},
    "mora_120": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": "HOY-120"},
    "mora_170": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": "HOY-170"},
}


def _join(alias: str, plza: str, clse: str, ram: str) -> str:
    """Condición de unión con PLZAS por número, clase y ramo."""
    return POLICY_JOIN.format(a=alias, n=plza, c=clse, r=ram)


VIGENTE_JOIN = _join("v", "RVI_NMRO_PLZA", "RVI_CLSE_PLZA", "RVI_RAM_CDGO")
PICK = "SELECT {key}, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO{extra} FROM {source} "
GIRO_SIN_FECHA = ("""WHERE EXISTS (SELECT 1 FROM FORMAS_GIRO g WHERE g.FGR_FRMA_GIRO = p.POL_FRMA_GIRO) AND NOT EXISTS (SELECT 1 FROM FORMAS_GIRO g
        JOIN FCHAS_PGO f ON f.FPG_ORDEN_FCHA = g.FGR_ORDEN_FCHA WHERE g.FGR_FRMA_GIRO = p.POL_FRMA_GIRO AND f.FPG_ESTDO = 'V') """)
EXTRA_GROUPS = {
    "vigente_sin_arrendatario": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE NOT EXISTS (SELECT 1 FROM ARRNDTRIOS a WHERE a.ARR_NMRO_SLCTUD = v.RVI_NMRO_ITEM)
        AND NOT EXISTS (SELECT 1 FROM SLCTDES_ESTDIOS e WHERE e.SES_NMRO = v.RVI_NMRO_ITEM)
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "estudio_sin_arrendatario": PICK.format(key="e.SES_NMRO", extra="", source="SLCTDES_ESTDIOS e JOIN PLZAS p ON "
                                            + _join("e", "SES_NMRO_PLZA", "SES_CLSE_PLZA", "SES_RAM_CDGO"))
        + """WHERE NOT EXISTS (SELECT 1 FROM ARRNDTRIOS a WHERE a.ARR_NMRO_SLCTUD = e.SES_NMRO)
        ORDER BY ORA_HASH(e.SES_NMRO) FETCH FIRST :n ROWS ONLY""",
    "retirada_sin_estudio": PICK.format(key="n.REN_NMRO_ITEM", extra="", source="RSGOS_RCBOS_NVDAD n JOIN PLZAS p ON "
                                        + _join("n", "REN_NMRO_PLZA", "REN_CLSE_PLZA", "REN_RAM_CDGO"))
        + """WHERE n.REN_TPO_NVDAD = '02' AND NOT EXISTS (SELECT 1 FROM SLCTDES_ESTDIOS e WHERE e.SES_NMRO = n.REN_NMRO_ITEM)
        AND NOT EXISTS (SELECT 1 FROM RSGOS_VGNTES v WHERE v.RVI_NMRO_ITEM = n.REN_NMRO_ITEM)
        ORDER BY ORA_HASH(n.REN_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "aviso_objetado": PICK.format(key="a.SNA_NMRO_ITEM", extra="", source="AVSOS_SNSTROS a JOIN PLZAS p ON "
                                  + _join("a", "SNA_NMRO_PLZA", "SNA_CLSE_PLZA", "SNA_RAM_CDGO"))
        + "WHERE a.SNA_ESTDO_SNSTRO = '09' AND a.SNA_ESTDO_PGO = '03' ORDER BY a.SNA_FCHA_AVSO DESC FETCH FIRST :n ROWS ONLY",
    "sin_tarifa": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE NOT EXISTS (SELECT 1 FROM TRFA_AMPROS_PRDCTO t WHERE t.TAP_CDGO_AMPRO = '01' AND t.TAP_RAM_CDGO = p.POL_RAM_CDGO
        AND t.TAP_SUC_CDGO = p.POL_SUC_CDGO AND t.TAP_CIA_CDGO = p.POL_SUC_CIA_CDGO)
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "desocupada": PICK.format(key="d.DVA_NMRO_SLCTUD", extra=", d.DVA_FCHA_MRA", source="DDAS_VGNTES_ARRNDMNTOS d JOIN RSGOS_VGNTES v ON "
                              "v.RVI_NMRO_ITEM = d.DVA_NMRO_SLCTUD JOIN PLZAS p ON " + VIGENTE_JOIN)
        + "WHERE d.DVA_FCHA_DSCPCION IS NOT NULL ORDER BY d.DVA_FCHA_MRA DESC FETCH FIRST :n ROWS ONLY",
    "pagado_anterior": PICK.format(key="l.LQT_NMRO_SLCTUD", extra=", GREATEST(l.LQT_FCHA_DSDE, TRUNC(SYSDATE) - 170)",
                                   source="LQDCNES_DTLLE l JOIN VLRES_LQDCION q ON q.VLQ_NMRO_SLCTUD = l.LQT_NMRO_SLCTUD AND "
                                   "q.VLQ_TPO_LQDCION = l.LQT_TPO_LQDCION AND q.VLQ_PRDO = l.LQT_PRDO AND q.VLQ_SERIE = l.LQT_SERIE "
                                   "JOIN RSGOS_VGNTES v ON v.RVI_NMRO_ITEM = l.LQT_NMRO_SLCTUD JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE l.LQT_ESTDO_LQDCION = '03' AND q.VLQ_VLOR > 0 AND q.VLQ_ORGEN NOT IN ('V', 'E', 'N', 'A', 'R')
        AND l.LQT_FCHA_HSTA >= TRUNC(SYSDATE) - 170 AND l.LQT_FCHA_DSDE <= TRUNC(SYSDATE) - 5
        AND l.LQT_FCHA_MRA < GREATEST(l.LQT_FCHA_DSDE, TRUNC(SYSDATE) - 170)
        ORDER BY l.LQT_FCHA_HSTA DESC FETCH FIRST :n ROWS ONLY""",
    "poliza_simon": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + "WHERE p.POL_POLIZA_SIMON IS NOT NULL ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY",
    # Tercera ola: dirigidos a reglas que la primera y la segunda ola no alcanzaron (ver la skill factory-rule-tests).
    "vigente_sin_persona": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE NOT EXISTS (SELECT 1 FROM PRSNAS s WHERE s.PRS_TPO_IDNTFCCION = v.RVI_PRS_TPO_IDNTFCCION
        AND s.PRS_NMRO_IDNTFCCION = v.RVI_PRS_NMRO_IDNTFCCION) ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "individual_sin_simon": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE p.POL_TPOPLZA = 'I' AND p.POL_POLIZA_SIMON IS NULL AND p.POL_FCHA_HSTA_INCIAL BETWEEN TRUNC(SYSDATE) - 30
        AND TRUNC(SYSDATE) + 120 ORDER BY p.POL_FCHA_HSTA_INCIAL FETCH FIRST :n ROWS ONLY""",
    "individual_con_simon": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE p.POL_TPOPLZA = 'I' AND EXISTS (SELECT 1 FROM POLIZAS_SIMON s WHERE s.POLIZA_SIMON = p.POL_POLIZA_SIMON)
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "giro_no_parametrizado": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE NOT EXISTS (SELECT 1 FROM FORMAS_GIRO g WHERE g.FGR_FRMA_GIRO = p.POL_FRMA_GIRO)
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "giro_sin_fecha_vigente": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE EXISTS (SELECT 1 FROM FORMAS_GIRO g WHERE g.FGR_FRMA_GIRO = p.POL_FRMA_GIRO) AND NOT EXISTS (SELECT 1 FROM FORMAS_GIRO g
        JOIN FCHAS_PGO f ON f.FPG_ORDEN_FCHA = g.FGR_ORDEN_FCHA WHERE g.FGR_FRMA_GIRO = p.POL_FRMA_GIRO AND f.FPG_ESTDO = 'V')
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "vigente_sin_tarifa_amparo": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE p.POL_RAM_CDGO = '12' AND EXISTS (SELECT 1 FROM AMPROS_PRDCTO a WHERE a.APR_RAM_CDGO = p.POL_RAM_CDGO
        AND a.APR_CDGO_AMPRO IN ('10', '12', '02', '03') AND NOT EXISTS (SELECT 1 FROM TRFA_AMPROS_PRDCTO t WHERE t.TAP_CDGO_AMPRO = a.APR_CDGO_AMPRO
        AND t.TAP_RAM_CDGO = p.POL_RAM_CDGO AND t.TAP_SUC_CDGO = p.POL_SUC_CDGO AND t.TAP_CIA_CDGO = p.POL_SUC_CIA_CDGO))
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM, 999, 3) FETCH FIRST :n ROWS ONLY""",
    "arrendatario_sesion_ajena": PICK.format(key="a.ARR_NMRO_SLCTUD", extra="", source="ARRNDTRIOS a JOIN SLCTDES_ESTDIOS e ON e.SES_NMRO = a.ARR_NMRO_SLCTUD JOIN PLZAS p ON "
                                             + _join("e", "SES_NMRO_PLZA", "SES_CLSE_PLZA", "SES_RAM_CDGO"))
        + """WHERE a.ARR_SES_NMRO <> a.ARR_NMRO_SLCTUD AND NOT EXISTS (SELECT 1 FROM RSGOS_VGNTES v WHERE v.RVI_NMRO_ITEM = a.ARR_NMRO_SLCTUD)
        AND (SELECT COUNT(*) FROM ARRNDTRIOS x WHERE x.ARR_NMRO_SLCTUD = a.ARR_NMRO_SLCTUD) = 1
        AND NOT EXISTS (SELECT 1 FROM ARRNDTRIOS y WHERE y.ARR_NMRO_SLCTUD = a.ARR_SES_NMRO AND y.ARR_SES_NMRO = a.ARR_SES_NMRO)
        ORDER BY ORA_HASH(a.ARR_NMRO_SLCTUD) FETCH FIRST :n ROWS ONLY""",
    "giro_sin_fecha_poliza": "SELECT * FROM (" + " UNION ALL ".join(
        PICK.format(key=key, extra="", source=f"{table} JOIN PLZAS p ON {join}") + GIRO_SIN_FECHA
        for key, table, join in (
            ("v.RVI_NMRO_ITEM", "RSGOS_VGNTES v", VIGENTE_JOIN),
            ("a.SNA_NMRO_ITEM", "AVSOS_SNSTROS a", _join("a", "SNA_NMRO_PLZA", "SNA_CLSE_PLZA", "SNA_RAM_CDGO")),
            ("n.REN_NMRO_ITEM", "RSGOS_RCBOS_NVDAD n", _join("n", "REN_NMRO_PLZA", "REN_CLSE_PLZA", "REN_RAM_CDGO")),
            ("e.SES_NMRO", "SLCTDES_ESTDIOS e", _join("e", "SES_NMRO_PLZA", "SES_CLSE_PLZA", "SES_RAM_CDGO")))) + ") FETCH FIRST :n ROWS ONLY",
    "individual_fin_cercano": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE p.POL_TPOPLZA = 'I' AND p.POL_FCHA_HSTA_INCIAL BETWEEN TRUNC(SYSDATE) - 30 AND TRUNC(SYSDATE) + 120
        AND EXISTS (SELECT 1 FROM POLIZAS_SIMON s WHERE s.POLIZA_SIMON = p.POL_POLIZA_SIMON)
        ORDER BY p.POL_FCHA_HSTA_INCIAL FETCH FIRST :n ROWS ONLY""",
    "vigente_reciente_sin_recibos": PICK.format(key="v.RVI_NMRO_ITEM", extra=", GREATEST(v.RVI_FCHA_DSDE_ACTUAL - 40, TRUNC(SYSDATE) - 170)",
                                                source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + """WHERE v.RVI_FCHA_DSDE_ACTUAL >= TRUNC(SYSDATE) - 150 AND NOT EXISTS (SELECT 1 FROM RSGOS_RCBOS r WHERE r.RIR_NMRO_ITEM = v.RVI_NMRO_ITEM)
        ORDER BY ORA_HASH(v.RVI_NMRO_ITEM, 999, 11) FETCH FIRST :n ROWS ONLY""",
    "retirada_sin_recibos": PICK.format(key="n.REN_NMRO_ITEM", extra="", source="RSGOS_RCBOS_NVDAD n JOIN PLZAS p ON "
                                        + _join("n", "REN_NMRO_PLZA", "REN_CLSE_PLZA", "REN_RAM_CDGO"))
        + """WHERE n.REN_TPO_NVDAD = '02' AND n.REN_CDGO_AMPRO = '01' AND NOT EXISTS (SELECT 1 FROM RSGOS_VGNTES v WHERE v.RVI_NMRO_ITEM = n.REN_NMRO_ITEM)
        AND NOT EXISTS (SELECT 1 FROM RSGOS_RCBOS r WHERE r.RIR_NMRO_ITEM = n.REN_NMRO_ITEM)
        ORDER BY ORA_HASH(n.REN_NMRO_ITEM) FETCH FIRST :n ROWS ONLY""",
    "vigente_mezcla": PICK.format(key="v.RVI_NMRO_ITEM", extra="", source="RSGOS_VGNTES v JOIN PLZAS p ON " + VIGENTE_JOIN)
        + "WHERE v.RVI_NMRO_ITEM > 0 ORDER BY ORA_HASH(v.RVI_NMRO_ITEM, 999, 7) FETCH FIRST :n ROWS ONLY",
}


def collect_pool(cursor, per_group: int, only: list[str] | None, groups: dict[str, str]) -> list[dict]:
    """Solicitudes del barrido, sin repetir, con su grupo de origen, sucursal y compañía de la póliza.

    Si la consulta de un grupo trae una cuarta columna (fecha de mora), se prueba además con esa mora fija.
    """
    pool, seen = [], set()
    for group, sql in groups.items():
        if only and group not in only:
            continue
        try:
            cursor.execute(sql, n=per_group)
        except Exception as error:  # noqa: BLE001  un grupo mal armado no debe detener el resto
            print(f"[barrido] grupo {group} omitido: {str(error).splitlines()[0][:120]}")
            continue
        for solicitud, branch, company, *rest in cursor.fetchall():
            if solicitud not in seen:
                seen.add(solicitud)
                item = {"grupo": group, "solicitud": int(solicitud), "sucursal": int(branch), "compania": int(company)}
                if rest and rest[0] is not None:
                    item["mora_fija"] = rest[0].strftime("%Y-%m-%d")
                pool.append(item)
    if not only or "inexistente" in only:
        pool.append({"grupo": "inexistente", "solicitud": 1, "sucursal": 2501, "compania": 40})
    return pool


AMPARO_VARIANTS = {f"amparo_{code}": {"P_FCHA_AVISO": "HOY", "P_CDGO_AMPRO": code} for code in ("10", "12", "02", "03")}


def attempts(item: dict, wide: bool, amparos: bool = False, only: list[str] | None = None,
             days: list[int] | None = None) -> list[tuple[str, dict]]:
    """Variantes de entrada para una solicitud: las de fecha con su sucursal, una con sucursal ajena y, si se pide, más moras.

    Args:
        item: solicitud del grupo, con sucursal y compañía.
        wide: agrega moras de 60, 120 y 170 días.
        amparos: agrega los amparos que pueden no tener tarifa.
        only: si viene, deja solo las variantes con esos nombres.
        days: moras adicionales (días antes de hoy), con el nombre `mora_<n>`.
    """
    base = {"P_NMRO_SLCTUD": item["solicitud"], "P_CDGO_SUCURSAL": item["sucursal"], "P_CDGO_COMPANIA": item["compania"]}
    variants = {**VARIANTS, **(WIDE_VARIANTS if wide else {}), **(AMPARO_VARIANTS if amparos else {})}
    variants.update({f"mora_{n}": {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": f"HOY-{n}"} for n in (days or [])})
    if item.get("mora_fija"):
        variants["mora_dato"] = {"P_FCHA_AVISO": "HOY", "P_FCHA_MRA": item["mora_fija"]}
    other = WRONG_BRANCH if item["sucursal"] != WRONG_BRANCH else 2501
    variants["sucursal_ajena"] = {"P_FCHA_AVISO": "HOY", "P_CDGO_SUCURSAL": other}
    return [(name, {**base, **dates}) for name, dates in variants.items() if not only or name in only]


def done_keys(path: Path) -> set[tuple[int, str]]:
    """Combinaciones ya barridas, para reanudar sin repetir."""
    if not path.exists():
        return set()
    rows = (json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip())
    return {(row["solicitud"], row["variante"]) for row in rows}


def sweep(run: str, per_group: int, resume: bool, only: list[str] | None, wide: bool, extra: bool,
          amparos: bool = False, user: str = USER, variants: list[str] | None = None, days: list[int] | None = None) -> None:
    """Ejecuta el barrido y escribe una línea JSON por combinación."""
    run_dir = ROOT / "runs" / run
    design = json.loads((run_dir / "design.json").read_text(encoding="utf-8"))
    operation = next(p for p in design["procedimientos"] if p["nombre"] == OPERATION and p["visibilidad"] != "privado")
    if not is_read_only(operation):
        raise SystemExit(f"{OPERATION} no está declarada de solo lectura: no se ejecuta")
    types = {field["nombre"]: str(field["tipo"]).upper() for field in design["entrada"]}
    spec = (run_dir / "output" / f"{PACKAGE}.pks").read_text(encoding="utf-8")
    warning_records, spec_kinds = records_with_warnings(spec), spec_types(spec)
    scenario = {"entrada": {"P_USUARIO": user}, "_tipos": types}
    target = run_dir / OUTPUT_FILE
    skip = done_keys(target) if resume else set()
    if not resume and target.exists():
        target.unlink()
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        pool = collect_pool(cursor, per_group, only, {**GROUPS, **(EXTRA_GROUPS if extra else {})})
        connection.rollback()
        print(f"[barrido] {len(pool)} solicitudes; se escribe en {target.name}")
        with target.open("a", encoding="utf-8") as out:
            for index, item in enumerate(pool, start=1):
                for variant, entry in attempts(item, wide, amparos, variants, days):
                    if (item["solicitud"], variant) in skip:
                        continue
                    case = {"id": f"BARRIDO-{item['solicitud']}-{variant}", "operacion": OPERATION, "entrada": entry,
                            "esperado": {"codigo": None}, "conceptos": []}
                    row = run_case(cursor, PACKAGE, operation, scenario, case, warning_records, spec_kinds)
                    connection.rollback()  # nunca se confirma nada
                    keep = {key: row.get(key) for key in ("obtenido", "regla_obtenida", "advertencias", "mensaje", "traza")}
                    out.write(json.dumps({**item, "variante": variant, "usuario": user, "entrada": entry, **keep},
                                         ensure_ascii=False) + "\n")
                    out.flush()
                print(f"[barrido] {index}/{len(pool)} {item['grupo']} {item['solicitud']}", flush=True)


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--por-grupo", type=int, default=12)
    parser.add_argument("--reanudar", action="store_true", help="no repite lo ya barrido y agrega al archivo")
    parser.add_argument("--grupos", help="lista de grupos separados por coma (por defecto, todos)")
    parser.add_argument("--moras-extra", action="store_true", help="agrega moras de 60, 120 y 170 días")
    parser.add_argument("--extra", action="store_true", help="incluye los grupos de la segunda ola")
    parser.add_argument("--amparos", action="store_true", help="prueba también los amparos 04 a 08 (tarifa inexistente, RN-NEW-08)")
    parser.add_argument("--usuario", default=USER, help="usuario de la prueba; uno con permiso de desocupación permite llegar a 5017")
    parser.add_argument("--variantes", help="solo estas variantes, separadas por coma (por ejemplo base,mora_10)")
    parser.add_argument("--moras-dias", help="moras adicionales en días antes de hoy, separadas por coma (por ejemplo 15,30,45)")
    args = parser.parse_args()
    only = args.grupos.split(",") if args.grupos else None
    variants = args.variantes.split(",") if args.variantes else None
    days = [int(item) for item in args.moras_dias.split(",")] if args.moras_dias else None
    sweep(args.corrida, args.por_grupo, args.reanudar, only, args.moras_extra, args.extra, args.amparos, args.usuario, variants, days)


if __name__ == "__main__":
    main()
