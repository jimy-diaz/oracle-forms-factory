"""Prueba de solo lectura de PRC_CONSULTAR_SOLICITUD sobre solicitudes reales de desarrollo.

Sirve para elegir el escenario de datos del camino feliz: invoca la operación pública (que no escribe), imprime el código
de resultado y nunca confirma: termina con ROLLBACK y cierra la sesión. No ejecuta operaciones que escriban.

Uso: python tools/probar_consulta.py PKG_NVDDES_AMPRS 2355447103 2354832100 ...
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.compile_phase import connect, connection_settings  # noqa: E402

BLOCK = """
DECLARE
  l_entrada {pkg}.T_ENTRADA;
  l_info    {pkg}.T_SOLICITUD_INFO;
  l_res     {pkg}.T_RESULTADO;
BEGIN
  l_entrada.P_USUARIO := 'UTPLSQL';
  l_entrada.P_SOLICITUD := :solicitud;
  l_entrada.P_CODIGO_MODULO := '2';
  l_entrada.P_NOVEDAD := :novedad;
  {pkg}.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_SOLICITUD => l_info, P_RESULTADO => l_res);
  :codigo := l_res.CODIGO;
  :estado := l_res.ESTADO;
  :regla := l_res.REGLA;
  :mensaje := SUBSTR(l_res.MENSAJE, 1, 200);
  :poliza := l_info.POLIZA;
  :estado_poliza := l_info.ESTADO_POLIZA;
END;
"""


VALUES_BLOCK = """
DECLARE
  l_entrada {pkg}.T_ENTRADA;
  l_valores {pkg}.T_LISTA_VALORES;
  l_res     {pkg}.T_RESULTADO;
BEGIN
  l_entrada.P_USUARIO := 'UTPLSQL';
  l_entrada.P_SOLICITUD := :solicitud;
  l_entrada.P_CODIGO_MODULO := '2';
  l_entrada.P_NOVEDAD := :novedad;
  l_entrada.P_AMPARO := :amparo;
  {pkg}.PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA => l_entrada, P_VALORES => l_valores, P_RESULTADO => l_res);
  :codigo := l_res.CODIGO;
  :regla := l_res.REGLA;
  :mensaje := SUBSTR(l_res.MENSAJE, 1, 200);
  :cantidad := l_valores.COUNT;
END;
"""


def probe_values(package: str, request: int, novelty: str, coverage: str) -> None:
    """Invoca la consulta de valores de un amparo e imprime código y cantidad de conceptos; termina con ROLLBACK."""
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        code, count = cursor.var(int), cursor.var(int)
        rule, message = cursor.var(str), cursor.var(str)
        cursor.execute(VALUES_BLOCK.format(pkg=package), solicitud=request, novedad=novelty, amparo=coverage,
                       codigo=code, regla=rule, mensaje=message, cantidad=count)
        print("valores", request, novelty, coverage, code.getvalue(), rule.getvalue(), count.getvalue(), (message.getvalue() or "")[:90])
        connection.rollback()


def probe(package: str, requests: list[int], novelty: str) -> None:
    """Invoca la consulta para cada solicitud e imprime el resultado; siempre termina con ROLLBACK."""
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        for number in requests:
            out = {name: cursor.var(str) for name in ("estado", "regla", "mensaje", "estado_poliza")}
            code, policy = cursor.var(int), cursor.var(int)
            cursor.execute(BLOCK.format(pkg=package), solicitud=number, novedad=novelty, codigo=code, poliza=policy, **out)
            print(number, code.getvalue(), out["estado"].getvalue(), out["regla"].getvalue(), policy.getvalue(),
                  out["estado_poliza"].getvalue(), (out["mensaje"].getvalue() or "")[:90])
        connection.rollback()


if __name__ == "__main__":
    probe(sys.argv[1], [int(item) for item in sys.argv[2:]], "01")
    if len(sys.argv) > 2:
        for novelty_code in ("01", "03", "04"):
            probe_values(sys.argv[1], int(sys.argv[2]), novelty_code, "01")
