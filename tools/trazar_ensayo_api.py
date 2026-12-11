"""Traza un ítem de lote de altas/modificaciones por la API delgada (solo desarrollo, siempre con ROLLBACK).

Hace lo mismo que `probar_altas_lote.py` para un solo ítem, pero activa DBMS_OUTPUT y muestra la traza `[TRZ]` del paquete,
el `CLIENT_INFO` de la sesión y el último error. Sirve para saber qué regla o qué sentencia detuvo un ensayo (por ejemplo
un código 9999 con ORA-xxxxx). No imprime credenciales ni datos personales.

Uso:
    python -X utf8 tools/trazar_ensayo_api.py --lote <lote.json> --indice 0 --confirmar-ensayo [--filtro TEXTO] [--ultimas N]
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

ERROR_MARKS = ("EXCEPCION", "SQLERRM", "ORA-", "RECHAZO", "rama EXCEPTION", "ADVERTENCIA")


def output_lines(cursor) -> list[str]:
    """Líneas pendientes de DBMS_OUTPUT de la sesión.

    Args:
        cursor: cursor de la sesión que ejecutó la operación.
    Returns:
        Las líneas en el orden en que se emitieron.
    """
    lines, line, status = [], cursor.var(str, 32767), cursor.var(int)
    while True:
        cursor.callproc("DBMS_OUTPUT.GET_LINE", (line, status))
        if status.getvalue() != 0:
            return lines
        lines.append(line.getvalue() or "")


def trace_item(item: dict, mora: str | None, text: str | None, last: int, output: Path | None = None) -> None:
    """Ejecuta el ítem con p_confirmar N, imprime la traza filtrada y deshace todo.

    Args:
        item: ítem del lote (`solicitud`, `sucursal`, `parametros`).
        mora: fecha de mora AAAA-MM-DD para armar la línea base; por defecto hoy menos 10 días.
        text: si viene, solo se muestran las líneas que lo contienen.
        last: cantidad de líneas finales de la traza que se muestran siempre.
        output: archivo de texto donde guardar el informe, además de imprimirlo.
    """
    settings = connection_settings()
    if settings["host"] != api.DEV_HOST:
        raise CompileError(f"Solo desarrollo ({api.DEV_HOST})")
    with connect(settings) as session:
        cursor = session.cursor()
        cursor.callproc("DBMS_OUTPUT.ENABLE", (None,))
        args = argparse.Namespace(solicitud=item["solicitud"], mora=mora, siniestro=None, desde=None)
        binds = trz.make_binds(args, cursor)
        parameters = {**trz.alta_parameters(binds, item["sucursal"]), **item.get("parametros", {})}
        out = api.call(cursor, "PRC_REGISTRAR_SINIESTRO_API", parameters)
        info = cursor.execute("SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL").fetchone()[0] or ""
        lines = output_lines(cursor)
        session.rollback()
    shown = [line for line in lines if (text.lower() in line.lower() if text else any(mark in line for mark in ERROR_MARKS))]
    report = [f"[traza] código {out['P_CODIGO']} regla {out['P_REGLA']}: {out['P_MENSAJE']}",
              f"[traza] advertencias: {out['P_ADVERTENCIAS']}", f"[traza] CLIENT_INFO: {info[:200]}",
              *(line[:400] for line in [*shown, "--- últimas líneas ---", *lines[-last:]])]
    if output:
        output.write_text("\n".join(report) + "\n", encoding="utf-8")
    print("\n".join(report))


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--lote", required=True, type=Path)
    parser.add_argument("--indice", type=int, default=0)
    parser.add_argument("--mora")
    parser.add_argument("--filtro")
    parser.add_argument("--ultimas", type=int, default=12)
    parser.add_argument("--salida", type=Path, help="archivo de texto donde guardar el informe")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe (y deshace) en desarrollo: repite con --confirmar-ensayo")
    items = json.loads(args.lote.read_text(encoding="utf-8"))
    trace_item(items[args.indice], args.mora, args.filtro, args.ultimas, args.salida)
    return 0


if __name__ == "__main__":
    sys.exit(main())
