"""Foto de solo lectura de un siniestro propio antes y despues de un caso de cambiar seguro (oraculo de las reglas).

Lee, para la solicitud y el siniestro: asegurado vigente por concepto (RSGOS_VGNTES_AVLOR), valores del riesgo
(RSGOS_VGNTES), novedades de aumento (RSGOS_RCBOS_NVDAD), valores del siniestro (VLRES_SNSTROS), amparo y aviso
(acumulados), deuda y el detalle de liquidacion del siniestro con sus valores. No guarda datos personales.
Uso:
    python -X utf8 tools/estado_cambio_seguro.py --solicitud 11622156 --siniestro 2026101517 --salida foto.json
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

DEV_HOST = "10.1.2.76"
QUERIES = {
    "asegurado_vigente": ("SELECT RVL_CNCPTO_VLOR, RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :s AND RVL_CDGO_AMPRO = '01' "
                          "ORDER BY 1", "s"),
    "riesgo_vigente": ("SELECT RVI_VLOR_ASGRDO_BIEN, RVI_VLOR_ASGRDO_TTAL, RVI_VLOR_PRMA_NTA, RVI_VLOR_PRMA_ANUAL FROM RSGOS_VGNTES "
                       "WHERE RVI_NMRO_ITEM = :s", "s"),
    "novedades": ("SELECT REN_TPO_NVDAD, REN_CDGO_AMPRO, TO_CHAR(REN_FCHA_NVDAD, 'YYYY-MM-DD HH24:MI:SS') FROM RSGOS_RCBOS_NVDAD "
                  "WHERE REN_NMRO_ITEM = :s ORDER BY 3", "s"),
    "valores_siniestro": ("SELECT VSN_CNCPTO_VLOR, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_PRDOS FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :n "
                          "ORDER BY 1", "n"),
    "amparo": ("SELECT AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO FROM AMPROS_SNSTROS WHERE AMS_NMRO_SNSTRO = :n", "n"),
    "aviso": ("SELECT SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = :n", "n"),
    "liquidacion": ("SELECT D.LQT_TPO_LQDCION, D.LQT_PRDO, D.LQT_SERIE, D.LQT_ESTDO_LQDCION, TO_CHAR(D.LQT_FCHA_DSDE, 'YYYY-MM-DD'), "
                    "TO_CHAR(D.LQT_FCHA_HSTA, 'YYYY-MM-DD') FROM LQDCNES_DTLLE D WHERE D.LQT_NMRO_SNSTRO = :n ORDER BY 2, 3", "n"),
    "valores_liquidacion": ("SELECT V.VLQ_CNCPTO_VLOR, V.VLQ_VLOR, V.VLQ_VLOR_ORGNAL, V.VLQ_ORGEN, V.VLQ_PRDO, V.VLQ_SERIE FROM VLRES_LQDCION V "
                            "WHERE V.VLQ_NMRO_SLCTUD = :s AND EXISTS (SELECT 1 FROM LQDCNES_DTLLE D WHERE D.LQT_NMRO_SLCTUD = V.VLQ_NMRO_SLCTUD "
                            "AND D.LQT_TPO_LQDCION = V.VLQ_TPO_LQDCION AND D.LQT_PRDO = V.VLQ_PRDO AND D.LQT_SERIE = V.VLQ_SERIE "
                            "AND D.LQT_NMRO_SNSTRO = :n) ORDER BY 5, 6, 1, 4", "sn"),
}


def snapshot(cursor, solicitud: int, siniestro: int) -> dict:
    """Valores no personales del siniestro y del riesgo vigente de la solicitud."""
    result = {}
    for name, (sql, kind) in QUERIES.items():
        binds = {"s": solicitud} if kind == "s" else {"n": siniestro} if kind == "n" else {"s": solicitud, "n": siniestro}
        try:
            cursor.execute(sql, binds)
            result[name] = [list(row) for row in cursor.fetchall()]
        except Exception as error:  # una columna puede no existir en DEV: se informa y se sigue con las demas
            result[name] = {"error": str(error).splitlines()[0][:120]}
    return result


def main() -> int:
    """Escribe la foto como JSON."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--solicitud", type=int, required=True)
    parser.add_argument("--siniestro", type=int, required=True)
    parser.add_argument("--salida", type=Path)
    args = parser.parse_args()
    settings = connection_settings()
    if settings["host"] != DEV_HOST:
        raise CompileError(f"Solo desarrollo ({DEV_HOST})")
    with connect(settings) as connection:
        data = snapshot(connection.cursor(), args.solicitud, args.siniestro)
        connection.rollback()
    text = json.dumps(data, ensure_ascii=False, indent=1, default=str)
    if args.salida:
        args.salida.write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
