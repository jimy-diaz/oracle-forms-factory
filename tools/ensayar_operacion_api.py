"""Ensaya con ROLLBACK una operación de la API delgada sobre un siniestro existente (solo desarrollo).

Sirve para anular, borrar un concepto o modificar un siniestro sin confirmar nada: corre la operación con
`p_confirmar = N`, mide las filas que cambian en la sesión, confirma desde una segunda sesión que nada quedó
visible, hace ROLLBACK y comprueba que todo volvió al estado inicial. Muestra el código, la regla, las advertencias
y el `CLIENT_INFO` de la sesión. No imprime credenciales ni datos personales.

Uso:
    python -X utf8 tools/ensayar_operacion_api.py --operacion PRC_ANULAR_SINIESTRO_API --solicitud 5063598 \\
        --siniestro 2026101508 --mora 2026-12-01 --confirmar-ensayo
    python -X utf8 tools/ensayar_operacion_api.py --operacion PRC_BORRAR_CONCEPTO_API --solicitud 11647355 \\
        --siniestro 2026101507 --mora 2026-12-01 --parametros '{"p_cdgo_ampro":"01","p_cncpto_vlor":"RE01"}' --confirmar-ensayo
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

ALLOWED = ("PRC_ANULAR_SINIESTRO_API", "PRC_BORRAR_CONCEPTO_API", "PRC_REGISTRAR_SINIESTRO_API")


def base_parameters(args: argparse.Namespace, mora: str) -> dict:
    """Parámetros comunes de anular y borrar concepto, o de una modificación.

    Args:
        args: argumentos de la línea de comandos.
        mora: fecha de mora AAAA-MM-DD.
    Returns:
        Diccionario de parámetros en minúscula, con `p_confirmar` en N.
    """
    common = {"p_usuario": trz.TEST_USER, "p_nmro_slctud": args.solicitud, "p_fcha_mra": mora,
              "p_nmro_snstro": args.siniestro, "p_ram_cdgo": "12", "p_confirmar": "N"}
    if args.operacion == "PRC_REGISTRAR_SINIESTRO_API":
        return {**trz.alta_parameters({"sol": args.solicitud, "mora": _as_date(mora)}, args.sucursal), **common}
    return common


def _as_date(text: str):
    """Fecha AAAA-MM-DD como datetime, igual que `make_binds`."""
    from datetime import datetime
    return datetime.strptime(text, "%Y-%m-%d")


def rehearse(args: argparse.Namespace) -> dict:
    """Un ensayo completo con ROLLBACK. Devuelve el registro con el resultado y el CRUD por tabla."""
    settings = connection_settings()
    if settings["host"] != api.DEV_HOST:
        raise CompileError(f"Solo desarrollo ({api.DEV_HOST})")
    with connect(settings) as session, connect(settings) as observer:
        cursor, other = session.cursor(), observer.cursor()
        ns = argparse.Namespace(solicitud=args.solicitud, mora=args.mora, siniestro=args.siniestro, desde=None)
        binds = trz.make_binds(ns, cursor)
        before = trz.capture(cursor, binds)
        parameters = {**base_parameters(args, args.mora), **json.loads(args.parametros or "{}")}
        parameters["p_confirmar"] = "N"
        out = api.call(cursor, args.operacion, parameters)
        info = cursor.execute("SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL").fetchone()[0] or ""
        inside, elsewhere = trz.capture(cursor, binds), trz.capture(other, binds)
        session.rollback()
        restored = trz.capture(other, binds)
    changes = trz.diff(before, inside)
    return {"operacion": args.operacion, "solicitud": args.solicitud, "siniestro": args.siniestro, "codigo": out.get("P_CODIGO"),
            "regla": out.get("P_REGLA"), "mensaje": out.get("P_MENSAJE"), "advertencias": out.get("P_ADVERTENCIAS"),
            "client_info": info[:200], "crud": {t: {"nuevas_o_modificadas": len(c["nuevas_o_modificadas"]), "borradas_o_previas": len(c["borradas_o_previas"])}
                                                 for t, c in changes.items() if (c.get("nuevas_o_modificadas") or c.get("borradas_o_previas")) and "MIG_MOV" not in t},
            "segunda_sesion_vio_filas": trz.leaked_tables(trz.diff(before, elsewhere)),
            "no_restauradas_tras_rollback": trz.leaked_tables(trz.diff(before, restored)),
            "bitacoras_autonomas": trz.autonomous_rows(trz.diff(before, restored))}


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--operacion", required=True, choices=ALLOWED)
    parser.add_argument("--solicitud", required=True, type=int)
    parser.add_argument("--siniestro", required=True, type=int)
    parser.add_argument("--mora", required=True, help="AAAA-MM-DD")
    parser.add_argument("--sucursal", type=int, help="solo para una modificación por PRC_REGISTRAR_SINIESTRO_API")
    parser.add_argument("--parametros", help="JSON con parámetros extra o distintos, en minúscula")
    parser.add_argument("--salida", type=Path, help="archivo JSON donde guardar el resultado (además de imprimirlo)")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe (y deshace) en desarrollo: repite con --confirmar-ensayo")
    text = json.dumps(rehearse(args), ensure_ascii=False, indent=1)
    if args.salida:
        args.salida.write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
