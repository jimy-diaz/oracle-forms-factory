"""Prueba el borrador de PKG_LQDCN_SNSTROS_API sin crearlo en la base (solo desarrollo, con ROLLBACK).

El cuerpo del borrador se envuelve en un bloque anonimo (sus subprogramas pasan a ser locales) y se llaman sus
procedimientos con datos de los ensayos de liquidacion. Asi se comprueba que compila y que traduce bien los
parametros antes de pedir que se compile el paquete. Cambiar seguro no se llama (llega a un COMMIT ajeno).

Uso:
    python -X utf8 tools/probar_borrador_api_lqdcn.py
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings  # noqa: E402

RUN = Path(__file__).resolve().parent.parent / "runs" / "IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"
BODY = RUN / "BORRADOR_PKG_LQDCN_SNSTROS_API.pkb"
DEV_HOST = "10.1.2.76"
OUT = ":cod := V_COD; :est := V_EST; :cat := V_CAT; :msg := SUBSTR(V_MSG, 1, 300); :reg := V_REG;"
BASE = "'UTPLSQL', 6341511, 2026101484, '12', '2026-10-01'"
CASES = [
    ("generar, un periodo (esperado 0)", 0,
     f"PRC_GENERAR_LIQUIDACION_API({BASE}, '01', '01', 100000, 'N', 'N', 'N', '2026-10-01', '2026-10-30', 100000, 30, "
     "NULL, NULL, NULL, NULL, 'N', V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("generar, avisado 0 (esperado 1015, RN-222)", 1015,
     f"PRC_GENERAR_LIQUIDACION_API({BASE}, '01', '01', 0, 'N', 'N', 'N', '2026-10-01', '2026-10-30', 100000, 30, "
     "NULL, NULL, NULL, NULL, NULL, V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("borrar concepto (esperado 0)", 0,
     f"PRC_BORRAR_LIQUIDACION_API({BASE}, '01', '01', 'N', V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("validar edicion, concepto S distinto (esperado 1004, RN-094)", 1004,
     f"PRC_VALIDAR_EDICION_API({BASE}, '01', '01', 100000, V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("fecha mal formada (esperado 1001)", 1001,
     "PRC_VALIDAR_CUOTA_API('UTPLSQL', 6341511, 2026101484, '12', '01/10/2026', 'N', V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("P_CONFIRMAR invalido (esperado 1001)", 1001,
     f"PRC_VALIDAR_CUOTA_API({BASE}, 'X', V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
    ("concepto de 5 caracteres (esperado 1001)", 1001,
     f"PRC_BORRAR_LIQUIDACION_API({BASE}, '01', 'ABCDE', 'N', V_COD, V_EST, V_CAT, V_MSG, V_REG);"),
]


def declarations() -> str:
    """Parte declarativa del cuerpo del borrador, sin la cabecera CREATE ni el END del paquete."""
    text = BODY.read_text(encoding="utf8")
    text = re.sub(r"^\s*CREATE OR REPLACE PACKAGE BODY\s+\S+\s+AS", "", text, count=1, flags=re.I)
    return re.sub(r"END\s+PKG_LQDCN_SNSTROS_API\s*;\s*/\s*$", "", text.strip(), flags=re.I)


def main() -> int:
    settings = connection_settings()
    if DEV_HOST not in " ".join(str(v) for v in settings.values()):
        raise SystemExit(f"Solo en {DEV_HOST}.")
    decls = declarations()
    failures = 0
    with connect(settings) as conn:
        cur = conn.cursor()
        for name, expected, call in CASES:
            block = ("DECLARE\n  V_COD NUMBER; V_EST VARCHAR2(10); V_CAT VARCHAR2(20); V_MSG VARCHAR2(500); "
                     f"V_REG VARCHAR2(30);\n{decls}\nBEGIN\n  {call}\n  {OUT}\nEND;")
            out = {k: cur.var(str) for k in ("est", "cat", "msg", "reg")}
            out["cod"] = cur.var(int)
            cur.execute(block, out)
            conn.rollback()
            code = out["cod"].getvalue()
            status = "OK" if code == expected else "FALLA"
            failures += status != "OK"
            print(f"{status} {name}: codigo={code} regla={out['reg'].getvalue()} mensaje={out['msg'].getvalue()}")
    print(f"{len(CASES) - failures} de {len(CASES)} OK")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
