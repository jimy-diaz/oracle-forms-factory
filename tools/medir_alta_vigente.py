"""Mide, con ROLLBACK, lo que escribe el alta de una solicitud con riesgo vigente y lo compara con el oráculo de cada regla.

Corre `PRC_REGISTRAR_SINIESTRO_API` con p_confirmar N en una sesión, lee en esa misma sesión las filas que escribió
(solo valores no personales: importes, códigos y conteos) y las compara con lo que dicen las tablas de origen
(`RSGOS_VGNTES_AVLOR`, `PLZAS`, `RSGOS_VGNTES`). Después hace ROLLBACK y comprueba desde otra sesión que no quedó nada.
Solo desarrollo. Cada alta que llega al UPDATE del aviso deja 1 fila en `CO532_AUD_DIST` (bitácora autónoma).

Uso:
    python -X utf8 tools/medir_alta_vigente.py --solicitud 11622156 --sucursal 6811 --mora 2026-10-30 --confirmar-ensayo
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import probar_api_delgada as api  # noqa: E402
import trazar_exito_controlado as trz  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

DEV_HOST = "10.1.2.76"
CANON, CUOTA = "01", "02"


def scalar(cursor, sql: str, binds: dict) -> object:
    """Primer valor de una consulta de solo lectura."""
    cursor.execute(sql, binds)
    row = cursor.fetchone()
    return row[0] if row else None


def rows(cursor, sql: str, binds: dict) -> list[tuple]:
    """Filas de una consulta de solo lectura."""
    cursor.execute(sql, binds)
    return cursor.fetchall()


def oracle_values(cursor, solicitud: int) -> dict:
    """Lo que dicen las tablas de origen: póliza, tipo de póliza y valores asegurados vigentes de canon y cuota."""
    policy = rows(cursor, "SELECT RVI_NMRO_PLZA, RVI_CLSE_PLZA, RVI_RAM_CDGO FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :s AND ROWNUM = 1",
                  {"s": solicitud})[0]
    kind = scalar(cursor, "SELECT POL_TPOPLZA FROM PLZAS WHERE POL_NMRO_PLZA = :p AND POL_CDGO_CLSE = :c AND POL_RAM_CDGO = :r",
                  {"p": policy[0], "c": policy[1], "r": policy[2]})
    tariff = scalar(cursor, "SELECT T.TAP_TPO_TSA FROM TRFA_AMPROS_PRDCTO T INNER JOIN PLZAS P ON P.POL_SUC_CDGO = T.TAP_SUC_CDGO "
                            "AND P.POL_SUC_CIA_CDGO = T.TAP_CIA_CDGO AND P.POL_TPOPLZA = T.TAP_TPO_PLZA "
                            "WHERE P.POL_NMRO_PLZA = :p AND P.POL_CDGO_CLSE = :c AND P.POL_RAM_CDGO = :r "
                            "AND T.TAP_RAM_CDGO = :r AND T.TAP_CDGO_AMPRO = '01'",
                            {"p": policy[0], "c": policy[1], "r": policy[2]})
    insured = {code: value for code, value in rows(
        cursor, "SELECT RVL_CNCPTO_VLOR, RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :s AND RVL_CDGO_AMPRO = '01' "
                "AND RVL_CNCPTO_VLOR IN ('01','02')", {"s": solicitud})}
    nits = scalar(cursor, "SELECT COUNT(*) FROM RSGOS_VGNTES_NITS WHERE RVN_NMRO_ITEM = :s", {"s": solicitud})
    daily = {code: round(value / 30, 2) for code, value in insured.items()} if tariff == "M" else {}
    return {"tipo_poliza": kind, "tarifa": tariff, "asegurado": insured, "liquidacion_diaria_esperada": daily,
            "suma_canon_cuota": sum(insured.values()), "nits_vigentes": nits}


def written_values(cursor, solicitud: int, siniestro: int) -> dict:
    """Importes que el alta escribió en la sesión (reserva, valores del siniestro y liquidación)."""
    binds = {"s": solicitud, "n": siniestro}
    return {
        "reserva": rows(cursor, "SELECT MRE_VLOR_RSRVA, MRE_VLOR_CNON, MRE_VLOR_ADMON, MRE_MSES_RSRVA FROM MVNTOS_RSRVA WHERE MRE_NMRO_SNSTRO = :n AND MRE_NMRO_ITEM = :s", binds),
        "detalle_reserva": rows(cursor, "SELECT D.DMR_VAL_CONT_RSRVA FROM DTLLE_MVNTOS_RSRVA D INNER JOIN MVNTOS_RSRVA M ON M.MRE_CDGO_RSRVA = D.DMR_COD_RSRVA "
                                        "WHERE M.MRE_NMRO_SNSTRO = :n AND M.MRE_NMRO_ITEM = :s", binds),
        "valores_siniestro": rows(cursor, "SELECT VSN_CNCPTO_VLOR, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_PRDOS, VSN_LQDCION, VSN_ESTDO FROM VLRES_SNSTROS "
                                          "WHERE VSN_NMRO_SNSTRO = :n ORDER BY 1", {"n": siniestro}),
        "deuda": rows(cursor, "SELECT DVA_DIAS_DSFSE, DVA_VLOR_DSFSE FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :s AND DVA_USRIO IS NOT NULL ORDER BY DVA_FCHA_MDFCCION DESC", {"s": solicitud}),
        "aviso": rows(cursor, "SELECT SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :s AND SNA_NMRO_SNSTRO = :n", binds),
        "arrendatarios_deuda": scalar(cursor, "SELECT COUNT(*) FROM DDAS_ARRNDTRIOS WHERE DAR_NMRO_SLCTUD = :s", {"s": solicitud}),
        "limite": rows(cursor, "SELECT LIR_LMTE_INDMNZCION FROM LMTES_IND_RSGOS WHERE LIR_NMRO_ITEM = :s", {"s": solicitud}),
        # Con tarifa M el valor de la liquidación es diario (asegurado / 30, RN-219-A, D-41).
        "liquidacion": rows(cursor, "SELECT V.VLQ_CNCPTO_VLOR, V.VLQ_VLOR, V.VLQ_VLOR_ORGNAL, D.LQT_NMRO_DIAS, TO_CHAR(D.LQT_FCHA_DSDE, 'YYYY-MM-DD'), "
                                    "TO_CHAR(D.LQT_FCHA_HSTA, 'YYYY-MM-DD') FROM VLRES_LQDCION V INNER JOIN LQDCNES_DTLLE D "
                                    "ON D.LQT_NMRO_SLCTUD = V.VLQ_NMRO_SLCTUD AND D.LQT_TPO_LQDCION = V.VLQ_TPO_LQDCION AND D.LQT_PRDO = V.VLQ_PRDO "
                                    "AND D.LQT_SERIE = V.VLQ_SERIE AND D.LQT_RAM_CDGO = V.VLQ_RAM_CDGO "
                                    "WHERE D.LQT_NMRO_SNSTRO = :n AND V.VLQ_CDGO_AMPRO = '01' ORDER BY 1, 5", {"n": siniestro}),
    }


def measure(settings: dict, solicitud: int, sucursal: int, mora: str, desfase_days: int | None = None) -> dict:
    """Alta con ROLLBACK, lectura dentro de la sesión y comprobación desde otra sesión."""
    with connect(settings) as session, connect(settings) as observer:
        cursor, other = session.cursor(), observer.cursor()
        args = argparse.Namespace(solicitud=solicitud, mora=mora, siniestro=None, desde=None)
        binds = trz.make_binds(args, cursor)
        before = trz.capture(cursor, binds)
        oracle = oracle_values(cursor, solicitud)
        parameters = trz.alta_parameters(binds, sucursal)
        if desfase_days is not None:
            parameters["p_dias_dsfse"] = desfase_days
        out = api.call(cursor, "PRC_REGISTRAR_SINIESTRO_API", parameters)
        siniestro = out["P_NMRO_SNSTRO_OUT"]
        written = written_values(cursor, solicitud, siniestro) if out["P_CODIGO"] == 0 else {}
        session.rollback()
        binds["sin"] = siniestro
        left = trz.leaked_tables(trz.diff(before, trz.capture(other, binds)))
    return {"solicitud": solicitud, "mora": mora, "codigo": out["P_CODIGO"], "regla": out["P_REGLA"], "advertencias": out["P_ADVERTENCIAS"],
            "oraculo": oracle, "escrito": written, "quedo_tras_rollback": left}


def main() -> int:
    """Mide una alta y escribe el resultado como JSON."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--solicitud", type=int, required=True)
    parser.add_argument("--sucursal", type=int, required=True)
    parser.add_argument("--mora", required=True, help="AAAA-MM-DD")
    parser.add_argument("--dias-desfase", type=int, help="p_dias_dsfse: dias de desfase digitados (multiplo de 30)")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe y deshace en desarrollo y deja una fila autónoma: repite con --confirmar-ensayo")
    settings = connection_settings()
    if settings["host"] != DEV_HOST:
        raise CompileError(f"Solo desarrollo ({DEV_HOST})")
    result = measure(settings, args.solicitud, args.sucursal, args.mora, args.dias_desfase)
    print(json.dumps(result, ensure_ascii=False, indent=1, default=str))
    return 0


if __name__ == "__main__":
    sys.exit(main())
