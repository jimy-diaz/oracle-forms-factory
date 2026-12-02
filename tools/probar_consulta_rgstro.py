"""Prueba de solo lectura de PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD sobre solicitudes reales de desarrollo.

Protecciones: la sesión abre `SET TRANSACTION READ ONLY` (cualquier escritura falla con ORA-01456), no se confirma nada y
termina con ROLLBACK. No imprime credenciales. Solo ejecuta la operación pública de consulta.

Uso: python tools/probar_consulta_rgstro.py SOLICITUD:SUCURSAL:COMPANIA[:AAAA-MM-DD] ...
  El cuarto campo es la fecha de mora opcional que se envía a la consulta.
"""
import sys
from dataclasses import dataclass
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.compile_phase import connect, connection_settings  # noqa: E402

PACKAGE = "ADMSISA.PKG_RGSTRO_SNSTROS"

BLOCK = """
DECLARE
  l_entrada {pkg}.T_ENTRADA;
  l_consulta {pkg}.T_CONSULTA_SOLICITUD;
  l_res {pkg}.T_RESULTADO;
  l_texto VARCHAR2(4000);
  l_adv VARCHAR2(1000);
  i PLS_INTEGER;
BEGIN
  l_entrada.P_USUARIO := 'UTPLSQL';
  l_entrada.P_NMRO_SLCTUD := :solicitud;
  l_entrada.P_CDGO_SUCURSAL := :sucursal;
  l_entrada.P_CDGO_COMPANIA := :compania;
  l_entrada.P_FCHA_AVISO := TRUNC(SYSDATE);
  l_entrada.P_FCHA_MRA := :mora;
  {pkg}.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_res);
  :codigo := l_res.CODIGO;
  :estado := l_res.ESTADO;
  :regla := l_res.REGLA;
  :mensaje := SUBSTR(l_res.MENSAJE, 1, 200);
  :tipo := l_consulta.TIPO_POLIZA;
  :simon := l_consulta.POLIZA_SIMON;
  :mora_sug := l_consulta.FCHA_MRA;
  :periodos := l_consulta.PERIODOS;
  :avisos := l_consulta.AVISOS.COUNT;
  :riesgos := l_consulta.RIESGOS.COUNT;
  i := l_consulta.CONCEPTOS.FIRST;
  WHILE i IS NOT NULL LOOP
    l_texto := SUBSTR(l_texto || l_consulta.CONCEPTOS(i).CNCPTO_VLOR || '/p' || l_consulta.CONCEPTOS(i).PRDOS
               || '/av' || l_consulta.CONCEPTOS(i).VLOR_AVSDO || '/cn' || l_consulta.CONCEPTOS(i).VLOR_CNSTTDO || ' ', 1, 4000);
    i := l_consulta.CONCEPTOS.NEXT(i);
  END LOOP;
  :conceptos := l_texto;
  i := l_consulta.ADVERTENCIAS.FIRST;
  WHILE i IS NOT NULL LOOP
    l_adv := SUBSTR(l_adv || l_consulta.ADVERTENCIAS(i).CODIGO || ' ', 1, 1000);
    i := l_consulta.ADVERTENCIAS.NEXT(i);
  END LOOP;
  :advertencias := l_adv;
  :traza := SYS_CONTEXT('USERENV', 'CLIENT_INFO');
END;
"""


@dataclass(frozen=True)
class Caso:
    """Solicitud a consultar con la sucursal, la compañía y la mora opcional que se envían."""

    solicitud: int
    sucursal: int
    compania: int
    mora: date | None


def parse_caso(texto: str) -> Caso:
    """Convierte `SOLICITUD:SUCURSAL:COMPANIA[:AAAA-MM-DD]` en un caso validado.

    Args:
        texto: argumento de línea de comandos.

    Returns:
        El caso con tipos numéricos y la mora como fecha.

    Raises:
        ValueError: si el formato no tiene 3 o 4 campos o algún valor no es numérico o fecha ISO.
    """
    partes = texto.split(":")
    if len(partes) not in (3, 4):
        raise ValueError(f"Formato inválido: {texto!r}")
    mora = date.fromisoformat(partes[3]) if len(partes) == 4 else None
    return Caso(int(partes[0]), int(partes[1]), int(partes[2]), mora)


def consultar(caso: Caso, cursor) -> dict[str, object]:
    """Invoca la consulta para un caso y devuelve las salidas como diccionario."""
    nombres = ("estado", "regla", "mensaje", "tipo", "conceptos", "advertencias", "traza")
    salidas = {nombre: cursor.var(str) for nombre in nombres}
    numericas = {nombre: cursor.var(int) for nombre in ("codigo", "simon", "periodos", "avisos", "riesgos")}
    mora_sugerida = cursor.var(date)
    cursor.execute(BLOCK.format(pkg=PACKAGE), solicitud=caso.solicitud, sucursal=caso.sucursal,
                   compania=caso.compania, mora=caso.mora, mora_sug=mora_sugerida, **salidas, **numericas)
    resultado = {nombre: var.getvalue() for nombre, var in {**salidas, **numericas}.items()}
    resultado["mora_sug"] = mora_sugerida.getvalue()
    return resultado


def main(argumentos: list[str]) -> None:
    """Ejecuta los casos en una sola sesión de solo lectura y termina con ROLLBACK."""
    casos = [parse_caso(item) for item in argumentos]
    with connect(connection_settings()) as conexion:
        cursor = conexion.cursor()
        cursor.execute("SET TRANSACTION READ ONLY")
        for caso in casos:
            try:
                r = consultar(caso, cursor)
            except Exception as error:  # el driver lanza tipos propios; se informa y se sigue con el caso siguiente
                print(caso.solicitud, "ERROR_DRIVER", str(error).splitlines()[0][:160])
                continue
            print(f"{caso.solicitud} cod={r['codigo']} {r['estado']} regla={r['regla']} tipo={r['tipo']} simon={r['simon']} "
                  f"mora_sug={r['mora_sug']} periodos={r['periodos']} avisos={r['avisos']} riesgos={r['riesgos']}")
            print(f"    mensaje={(r['mensaje'] or '')[:120]}")
            print(f"    conceptos={r['conceptos']}")
            print(f"    advertencias={r['advertencias']}")
            print(f"    traza={r['traza']}")
        conexion.rollback()


if __name__ == "__main__":
    main(sys.argv[1:])
