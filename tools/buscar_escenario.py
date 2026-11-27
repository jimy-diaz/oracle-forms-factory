"""Busca en desarrollo una entrada que dé el resultado esperado en una operación de solo lectura.

Ejecuta la operación con cada candidato de un archivo JSON (lista de objetos con campos de T_ENTRADA), imprime el código y
el mensaje, y termina siempre con ROLLBACK. Solo opera sobre operaciones que el diseño declara de solo lectura.

Uso: python tools/buscar_escenario.py <corrida> <PAQUETE> <OPERACION> candidatos.json
"""
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.compile_phase import connect, connection_settings  # noqa: E402
from factory.test_scenario import build_block, is_read_only  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"


def search(run: str, package: str, operation_name: str, candidates: list[dict]) -> None:
    """Prueba cada candidato sobre la operación; nunca confirma."""
    design = json.loads((RUNS / run / "design.json").read_text(encoding="utf-8"))
    operation = next(p for p in design["procedimientos"] if p["nombre"] == operation_name and p["visibilidad"] != "privado")
    if not is_read_only(operation):
        raise SystemExit(f"{operation_name} no está declarada de solo lectura en el diseño: no se ejecuta")
    types = {field["nombre"]: str(field["tipo"]).upper() for field in design["entrada"]}
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        for entry in candidates:
            code, message, trace = cursor.var(int), cursor.var(str), cursor.var(str)
            head, _, _ = build_block(package, operation, {"entrada": entry, "_tipos": types}).rpartition("END;")
            block = head + "  :traza := SYS_CONTEXT('USERENV', 'CLIENT_INFO');\nEND;"  # la traza de PRC_LOG queda en CLIENT_INFO
            cursor.execute(block, codigo=code, mensaje=message, traza=trace)
            print(code.getvalue(), entry.get("P_NMRO_SLCTUD"), entry.get("P_CNCPTO_VLOR"), (message.getvalue() or "")[:80],
                  "| traza:", trace.getvalue())
        connection.rollback()


if __name__ == "__main__":
    search(sys.argv[1], sys.argv[2], sys.argv[3], json.loads(Path(sys.argv[4]).read_text(encoding="utf-8")))
