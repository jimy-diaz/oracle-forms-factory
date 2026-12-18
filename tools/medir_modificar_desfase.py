"""Mide con ROLLBACK la modificación de los días de desfase de un siniestro propio con riesgo vigente (solo desarrollo).

Lee, dentro de la misma sesión y antes y después de la llamada, los valores del aviso, del amparo y de los conceptos, y los
da junto al oráculo de `RSGOS_VGNTES_AVLOR` (valor de desfase = días / 30 x (canon + cuota)). Sirve para RN-077 (los conceptos de
recuperación se recalculan solo si cambian los días) y RN-NEW-85 (el desfase se suma una sola vez al avisado). También lee la deuda
por concepto de `VLRES_DDAS` (constituido y pagado por el afianzado) para RN-NEW-96 y RN-NEW-98 (reparto de lo ya pagado).
No imprime credenciales ni datos personales. El ensayo deja una fila autónoma en `CO532_AUD_INTEGR_SINIESTRO_SAI`.

Uso:
    python -X utf8 tools/medir_modificar_desfase.py --solicitud N --siniestro S --sucursal X --mora AAAA-MM-DD --dias-desfase 60 --confirmar-ensayo
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import ensayar_operacion_api as ensayo  # noqa: E402
import medir_alta_vigente as medir  # noqa: E402
import probar_api_delgada as api  # noqa: E402
import trazar_exito_controlado as trz  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

OPERATION = "PRC_REGISTRAR_SINIESTRO_API"


def stored_values(cursor, solicitud: int, siniestro: int) -> dict:
    """Aviso, amparo y conceptos del siniestro, y los días y el valor de desfase de la deuda, tal como están en la sesión."""
    binds = {"s": solicitud, "n": siniestro}
    return {
        "aviso": medir.rows(cursor, "SELECT SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :s AND SNA_NMRO_SNSTRO = :n", binds),
        "amparo": medir.rows(cursor, "SELECT AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO FROM AMPROS_SNSTROS WHERE AMS_NMRO_SNSTRO = :n AND AMS_CDGO_AMPRO = '01'", {"n": siniestro}),
        "conceptos": medir.rows(cursor, "SELECT VSN_CNCPTO_VLOR, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_PRDOS FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :n ORDER BY 1", {"n": siniestro}),
        "desfase": medir.rows(cursor, "SELECT DVA_DIAS_DSFSE, DVA_VLOR_DSFSE FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :s ORDER BY DVA_FCHA_MDFCCION DESC FETCH FIRST 1 ROWS ONLY", {"s": solicitud}),
        "deuda": medir.rows(cursor, "SELECT VLD_CNCPTO_VLOR, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :s AND VLD_NMRO_SNSTRO = :n ORDER BY 1", binds),
    }


def current_concepts(concepts: list[tuple], monthly_notice: int | None = None, monthly_constituted: int | None = None) -> str:
    """P_CONCEPTOS con los conceptos que el siniestro ya tiene (sin recuperación), en valores mensuales: concepto|periodos|avisado|constituido||.

    Args:
        concepts: (concepto, avisado total, constituido total, periodos) del siniestro.
        monthly_notice: avisado mensual nuevo del primer concepto; sin él se mandan los valores actuales.
    Returns:
        Los conceptos separados por ';'.
    """
    kept = [item for item in concepts if not item[0].startswith("RE") and item[3]]
    items = [f"{code}|{int(periods)}|{monthly_notice if monthly_notice and index == 0 else int(avisado / periods)}|{monthly_constituted if monthly_constituted and index == 0 else int(constituido / periods)}||"
             for index, (code, avisado, constituido, periods) in enumerate(kept)]
    return ";".join(items)


def measure(args: argparse.Namespace) -> dict:
    """Modificación con ROLLBACK: valores antes, después, oráculo y estado tras el ROLLBACK desde otra sesión."""
    settings = connection_settings()
    if settings["host"] != medir.DEV_HOST:
        raise CompileError(f"Solo desarrollo ({medir.DEV_HOST})")
    with connect(settings) as session, connect(settings) as observer:
        cursor, other = session.cursor(), observer.cursor()
        namespace = argparse.Namespace(solicitud=args.solicitud, mora=args.mora, siniestro=args.siniestro, desde=None)
        binds = trz.make_binds(namespace, cursor)
        before_tables = trz.capture(cursor, binds)
        before = stored_values(cursor, args.solicitud, args.siniestro)
        oracle = medir.oracle_values(cursor, args.solicitud)
        call_args = argparse.Namespace(operacion=OPERATION, solicitud=args.solicitud, siniestro=args.siniestro, sucursal=args.sucursal)
        notice_date = medir.scalar(cursor, "SELECT TO_CHAR(SNA_FCHA_AVSO, 'YYYY-MM-DD') FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = :n",
                                   {"n": args.siniestro})
        parameters = {**ensayo.base_parameters(call_args, args.mora), "p_dias_dsfse": args.dias_desfase, "p_fcha_aviso": notice_date,
                      "p_cdgo_ampro": "01", "p_conceptos": current_concepts(before["conceptos"], args.avisado_mensual, args.constituido_mensual), "p_confirmar": "N"}
        out = api.call(cursor, OPERATION, parameters)
        client_info = (medir.scalar(cursor, "SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL", {}) or "")[:200]
        after = stored_values(cursor, args.solicitud, args.siniestro) if out["P_CODIGO"] == 0 else {}
        session.rollback()
        restored = trz.capture(other, binds)
    return {"solicitud": args.solicitud, "siniestro": args.siniestro, "mora": args.mora, "dias_desfase": args.dias_desfase,
            "codigo": out["P_CODIGO"], "regla": out["P_REGLA"], "mensaje": out.get("P_MENSAJE"), "advertencias": out["P_ADVERTENCIAS"], "client_info": client_info,
            "oraculo": oracle, "antes": before, "despues": after,
            "no_restauradas_tras_rollback": trz.leaked_tables(trz.diff(before_tables, restored)),
            "bitacoras_autonomas": trz.autonomous_rows(trz.diff(before_tables, restored))}


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--solicitud", type=int, required=True)
    parser.add_argument("--siniestro", type=int, required=True)
    parser.add_argument("--sucursal", type=int, required=True)
    parser.add_argument("--mora", required=True, help="AAAA-MM-DD")
    parser.add_argument("--dias-desfase", type=int, help="p_dias_dsfse; sin este parametro la modificacion no toca el desfase")
    parser.add_argument("--avisado-mensual", type=int, help="avisado mensual nuevo del primer concepto (por omisión se mandan los valores actuales)")
    parser.add_argument("--constituido-mensual", type=int, help="constituido mensual nuevo del primer concepto")
    parser.add_argument("--salida", type=Path)
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe y deshace en desarrollo y deja una fila autónoma: repite con --confirmar-ensayo")
    text = json.dumps(measure(args), ensure_ascii=False, indent=1, default=str)
    if args.salida:
        args.salida.write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
