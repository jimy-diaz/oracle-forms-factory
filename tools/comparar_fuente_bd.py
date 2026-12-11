"""Compara el cuerpo de un paquete en la base con una copia en disco (solo lectura), y la copia con otra.

Sirve antes de `--reemplazar`: confirma que el fuente de la base es el que se respaldo, de modo que la recompilacion solo lleva el cambio aprobado.
Uso:
    python -X utf8 tools/comparar_fuente_bd.py PAQUETE respaldo.pkb nuevo.pkb
Se ignoran los espacios al final de linea, la "/" final y la primera linea (cabecera CREATE OR REPLACE).
"""
import difflib
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings  # noqa: E402


def normalized(text: str) -> list[str]:
    """Lineas sin espacios finales ni lineas vacias al final, sin la cabecera."""
    lines = [line.rstrip() for line in text.replace("\r\n", "\n").split("\n")]
    while lines and lines[-1].strip() in ("", "/"):  # la "/" final del archivo es de SQL*Plus, ALL_SOURCE no la guarda
        lines.pop()
    return lines[1:]


def database_body(package: str) -> str:
    """Cuerpo del paquete segun ALL_SOURCE."""
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        cursor.execute("SELECT text FROM all_source WHERE owner = 'ADMSISA' AND name = :n AND type = 'PACKAGE BODY' ORDER BY line", n=package)
        return "".join(row[0] for row in cursor.fetchall())


def main() -> int:
    """Informa si la base coincide con el respaldo y que lineas cambia el archivo nuevo."""
    package, backup, new = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
    database = normalized(database_body(package))
    previous = normalized(backup.read_text(encoding="utf-8", newline=""))
    current = normalized(new.read_text(encoding="utf-8", newline=""))
    print(f"base == respaldo: {database == previous} ({len(database)} y {len(previous)} lineas)")
    diff = [line for line in difflib.unified_diff(previous, current, lineterm="", n=0) if not line.startswith(("---", "+++", "@@"))]
    print(f"lineas que cambia el archivo nuevo: {len(diff)}")
    print("\n".join(diff))
    return 0 if database == previous else 1


if __name__ == "__main__":
    sys.exit(main())
