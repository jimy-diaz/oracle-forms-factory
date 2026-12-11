"""Ejecuta un bloque de PRUEBAS_SQL_TRAZA.sql contra DEV y muestra la salida de DBMS_OUTPUT.

Uso (desde PoC_Factory):
    python -X utf8 tools/ejecutar_bloque_traza.py --bloque 1 --set V_SOLICITUD=923872 --set V_SUCURSAL=2501
    python -X utf8 tools/ejecutar_bloque_traza.py --bloque 3 --solo-rechazos
    python -X utf8 tools/ejecutar_bloque_traza.py --run IRGSTROSNSTROS__PKG_LQDCN_SNSTROS --bloque 7

Los bloques terminan en ROLLBACK. `--set NOMBRE=EXPRESION` cambia el valor inicial de una variable del bloque
(por ejemplo `V_MORA="DATE '2026-11-23'"`). El bloque 1 es de solo lectura; los bloques 2 a 4 escriben y se deshacen.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ))

from factory.compile_phase import connect, connection_settings  # noqa: E402

CORRIDA_POR_DEFECTO = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
RE_NOMBRE = re.compile(r"^[A-Z_][A-Z0-9_]*$")


def leer_bloques(archivo: Path) -> list[str]:
    """Separa los bloques anonimos (DECLARE ... END; /) del archivo."""
    texto = archivo.read_text(encoding="utf-8")
    return [b.strip() for b in re.findall(r"(DECLARE\b.*?\nEND;)\s*\n/", texto, flags=re.S)]


def aplicar_valores(bloque: str, valores: list[str]) -> str:
    for asignacion in valores:
        nombre, _, expresion = asignacion.partition("=")
        if not RE_NOMBRE.match(nombre) or not expresion:
            raise SystemExit(f"--set invalido: {asignacion}")
        patron = re.compile(rf"(\b{nombre}\s+\w+\s*:=\s*)[^;]+;")
        if not patron.search(bloque):
            raise SystemExit(f"el bloque no declara {nombre}")
        bloque = patron.sub(lambda m: f"{m.group(1)}{expresion};", bloque, count=1)
    return bloque


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--run", default=CORRIDA_POR_DEFECTO, help="corrida cuyo PRUEBAS_SQL_TRAZA.sql se usa")
    parser.add_argument("--archivo", default="PRUEBAS_SQL_TRAZA.sql", help="archivo de la corrida (por ejemplo PRUEBAS_SQL_COMMIT.sql)")
    parser.add_argument("--bloque", type=int, required=True)
    parser.add_argument("--set", dest="valores", action="append", default=[])
    parser.add_argument("--solo-rechazos", action="store_true", help="muestra solo RESULTADO, RECHAZO e INICIO/FIN")
    argumentos = parser.parse_args()
    archivo = RAIZ / "runs" / argumentos.run / argumentos.archivo
    bloques = leer_bloques(archivo)
    if not 1 <= argumentos.bloque <= len(bloques):
        raise SystemExit(f"{archivo.name} tiene {len(bloques)} bloques; se pidio el {argumentos.bloque}")
    bloque = aplicar_valores(bloques[argumentos.bloque - 1], argumentos.valores)
    with connect(connection_settings()) as conexion:
        cursor = conexion.cursor()
        cursor.callproc("DBMS_OUTPUT.ENABLE", [None])
        cursor.execute(bloque)
        conexion.rollback()
        linea = cursor.var(str)
        estado = cursor.var(int)
        while True:
            cursor.callproc("DBMS_OUTPUT.GET_LINE", [linea, estado])
            if estado.getvalue():
                break
            texto = linea.getvalue() or ""
            if argumentos.solo_rechazos and not re.search(r"RESULTADO|\*\*\*|===", texto):
                continue
            print(texto)
    return 0


if __name__ == "__main__":
    sys.exit(main())
