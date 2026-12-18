"""Lee de ALL_SOURCE (solo lectura) el codigo de una rutina dentro de un paquete de la base.

Uso:
    python -X utf8 tools/leer_rutina_bd.py PKG_OPERACION FUN_DIVISION_DIRECCION [FUN_DESTINO_SOLICITUD ...]
Imprime desde la linea que declara la rutina hasta su END. Sirve para confirmar que hace una rutina externa
antes de buscar datos o de proponer un cambio (por ejemplo D-25 y D-38).
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings  # noqa: E402

MAX_LINES = 400


def read_body(package: str) -> list:
    """Lineas del cuerpo del paquete en ADMSISA."""
    with connect(connection_settings()) as conn:
        cur = conn.cursor()
        cur.execute("SELECT line, text FROM all_source WHERE owner = 'ADMSISA' AND name = :n "
                    "AND type = 'PACKAGE BODY' ORDER BY line", n=package.upper())
        return cur.fetchall()


def print_routine(lines: list, routine: str) -> None:
    """Imprime la rutina pedida o avisa si no esta."""
    start = re.compile(rf"\s*(FUNCTION|PROCEDURE)\s+{re.escape(routine)}\b", re.I)
    end = re.compile(rf"\s*END\s+{re.escape(routine)}\b", re.I)
    index = next((i for i, (_, text) in enumerate(lines) if start.match(text)), None)
    if index is None:
        print(f"== {routine}: no encontrada")
        return
    print(f"== {routine}")
    for number, text in lines[index:index + MAX_LINES]:
        print(number, text.rstrip())
        if end.match(text):
            break


def main() -> int:
    if len(sys.argv) < 3:
        print(__doc__)
        return 2
    lines = read_body(sys.argv[1])
    for routine in sys.argv[2:]:
        print_routine(lines, routine)
    return 0


if __name__ == "__main__":
    sys.exit(main())
