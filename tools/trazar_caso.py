"""Ejecuta un caso de escenario_pruebas.json con la traza [TRZ] del paquete y muestra las líneas que importan.

Sirve para diagnosticar un caso en FALLA sin abrir un cliente SQL: arma el mismo bloque que la fase ejecutar_pruebas
(P_CONFIRMAR => FALSE), activa DBMS_OUTPUT, ejecuta y hace ROLLBACK. Solo corre casos que ejecutar_pruebas aceptaría
(una operación que escribe solo si el caso espera un rechazo). No imprime credenciales.

Uso: python -X utf8 tools/trazar_caso.py <ID_CASO> [--corrida NOMBRE] [--filtro TEXTO] [--todo]
Sin --todo muestra las ramas, los rechazos y las advertencias; --filtro deja solo las líneas que contienen el texto.
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.compile_phase import connect, connection_settings  # noqa: E402
from factory.test_scenario import build_block, load_scenario, resolve_cases  # noqa: E402

DEFAULT_RUN = "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS"
PACKAGE = "PKG_RGSTRO_SNSTROS"
KEEP = ("rama", "RECHAZO", "ADVERTENCIA", "=== INICIO", "=== FIN", "DESPUES")


def output_lines(cursor) -> list[str]:
    """Líneas pendientes de DBMS_OUTPUT de la sesión."""
    lines, line, status = [], cursor.var(str, 32767), cursor.var(int)
    while True:
        cursor.callproc("DBMS_OUTPUT.GET_LINE", (line, status))
        if status.getvalue() != 0:
            return lines
        lines.append(line.getvalue() or "")


def trace(run: str, case_id: str, text: str | None, everything: bool) -> None:
    """Ejecuta el caso y muestra la traza filtrada."""
    run_dir = ROOT / "runs" / run
    design = json.loads((run_dir / "design.json").read_text(encoding="utf-8"))
    scenario = load_scenario(run_dir, design)
    operations = {p["nombre"]: p for p in design["procedimientos"] if p["visibilidad"] != "privado"}
    catalog = json.loads((run_dir / "casos_prueba.json").read_text(encoding="utf-8"))["casos"]
    case = next((item for item in resolve_cases(scenario, catalog, operations) if item["id"] == case_id), None)
    if case is None:
        raise SystemExit(f"{case_id} no está habilitado en el escenario")
    block = build_block(PACKAGE, operations[case["operacion"]], scenario, case)
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        cursor.callproc("DBMS_OUTPUT.ENABLE", (None,))
        code, message = cursor.var(int), cursor.var(str, 4000)
        cursor.execute(block, codigo=code, mensaje=message)
        lines = output_lines(cursor)
        connection.rollback()  # nunca se confirma nada
    print(f"[traza] {case_id} ({case['operacion']}): código {code.getvalue()}, esperado {case['esperado'].get('codigo')}: {message.getvalue()}")
    for line in lines:
        if text and text.lower() not in line.lower():
            continue
        if everything or text or any(key in line for key in KEEP):
            print(line[:300])


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("caso")
    parser.add_argument("--corrida", default=DEFAULT_RUN)
    parser.add_argument("--filtro")
    parser.add_argument("--todo", action="store_true")
    args = parser.parse_args()
    trace(args.corrida, args.caso, args.filtro, args.todo)


if __name__ == "__main__":
    main()
