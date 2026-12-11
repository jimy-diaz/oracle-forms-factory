"""Aplica reemplazos exactos a varios archivos de una corrida (correcciones aprobadas DA-xx).

Lee un JSON con una lista de objetos {"archivo": ruta, "viejo": texto, "nuevo": texto}. Antes de escribir nada
comprueba que cada texto viejo aparece exactamente una vez en su archivo (despues de aplicar los reemplazos
anteriores del mismo archivo). Si alguno falla, no escribe ningun archivo. Conserva los finales de linea
(lee y escribe con newline=""): en el texto del JSON usa "\n" y la herramienta lo adapta a CRLF si el archivo lo usa.

Uso:
    python tools/aplicar_reemplazos.py reemplazos.json            # aplica
    python tools/aplicar_reemplazos.py reemplazos.json --revisar  # solo comprueba
"""
import argparse
import json
import sys
from pathlib import Path


class ReplacementError(Exception):
    """Un texto viejo no aparece exactamente una vez."""


def adapt_newlines(text: str, content: str) -> str:
    """Convierte los saltos de linea del texto al estilo del archivo (CRLF o LF)."""
    return text.replace("\r\n", "\n").replace("\n", "\r\n") if "\r\n" in content else text


def plan(replacements: list[dict], base: Path) -> dict[Path, str]:
    """Calcula el contenido final de cada archivo o falla sin escribir nada."""
    contents: dict[Path, str] = {}
    for number, item in enumerate(replacements, start=1):
        path = (base / item["archivo"]).resolve()
        if path not in contents:
            with path.open(encoding="utf-8", newline="") as handle:
                contents[path] = handle.read()
        old, new = adapt_newlines(item["viejo"], contents[path]), adapt_newlines(item["nuevo"], contents[path])
        count = contents[path].count(old)
        if count != 1:
            raise ReplacementError(f"Reemplazo {number} ({item['archivo']}): el texto viejo aparece {count} veces")
        contents[path] = contents[path].replace(old, new)
    return contents


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("reemplazos", type=Path)
    parser.add_argument("--base", type=Path, default=Path.cwd(), help="Carpeta contra la que se resuelven las rutas")
    parser.add_argument("--revisar", action="store_true", help="Solo comprueba; no escribe")
    args = parser.parse_args()
    replacements = json.loads(args.reemplazos.read_text(encoding="utf-8"))
    try:
        contents = plan(replacements, args.base)
    except ReplacementError as error:
        print(f"ERROR: {error}. No se escribio ningun archivo.")
        return 1
    for path, content in contents.items():
        if not args.revisar:
            with path.open("w", encoding="utf-8", newline="") as handle:
                handle.write(content)
        print(f"{'revisado' if args.revisar else 'escrito '} {path}")
    print(f"{len(replacements)} reemplazos {'comprobados' if args.revisar else 'aplicados'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
