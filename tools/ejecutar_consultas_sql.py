"""Ejecuta un archivo de consultas de SOLO LECTURA contra desarrollo y muestra o guarda los resultados.

Cada sentencia separada por ';' debe empezar por SELECT o WITH: cualquier otra se rechaza sin ejecutar nada. Los comentarios '--' se ignoran;
el texto del comentario que precede a cada sentencia se usa como titulo. Las columnas con datos personales se enmascaran.
Uso:
    python -X utf8 tools/ejecutar_consultas_sql.py consultas.sql [--salida resultado.md]
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import trazar_exito_controlado as trz  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

DEV_HOST = "10.1.2.76"


def statements(text: str) -> list[tuple[str, str]]:
    """(titulo, sentencia) por cada ';', con el primer comentario del bloque como titulo."""
    result = []
    for block in re.split(r";[ \t]*(?:\r?\n|$)", text):  # un ';' dentro de un comentario no corta la sentencia
        comments = re.findall(r"--\s*([^\n]*)", block)
        sql = re.sub(r"--[^\n]*", "", block).strip()
        if sql:
            result.append((comments[0] if comments else sql[:60], sql))
    return result


def main() -> int:
    """Valida que todo sea de lectura, ejecuta y escribe la tabla de cada consulta."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("archivo", type=Path)
    parser.add_argument("--salida", type=Path)
    args = parser.parse_args()
    items = statements(args.archivo.read_text(encoding="utf-8"))
    invalid = [title for title, sql in items if not re.match(r"(SELECT|WITH)\b", sql, re.IGNORECASE)]
    if invalid:
        raise CompileError(f"Solo se admiten SELECT o WITH; revise: {invalid}")
    settings = connection_settings()
    if settings["host"] != DEV_HOST:
        raise CompileError(f"Solo desarrollo ({DEV_HOST})")
    lines = [f"# Resultado de {args.archivo.name}", ""]
    with connect(settings) as connection:
        cursor = connection.cursor()
        for title, sql in items:
            columns, rows = trz.run_query(cursor, sql, {})
            lines += [f"## {title}", "", "| " + " | ".join(columns) + " |", "|" + "---|" * len(columns)]
            lines += ["| " + " | ".join(row) + " |" for row in rows] + [""]
        connection.rollback()
    text = "\n".join(lines) + "\n"
    if args.salida:
        args.salida.write_text(text, encoding="utf-8")
    print(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
