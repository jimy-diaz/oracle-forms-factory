"""Sincroniza los tokens y la tipografía del estilo Grupo Bolívar desde el frontend corporativo.

Copia `tokens.css` tal cual y genera `fuentes.css` con Roboto (latin 400, 500 y 700) embebida en base64, para que un
HTML de un solo archivo se vea igual sin conexión ni `node_modules`.

Uso:
    python sincronizar_estilo.py [--frontend RUTA]

La ruta por defecto es la variable de entorno SAI_FRONTEND o el proyecto td-libertador-consulta-frontend-sai.
"""
import argparse
import base64
import os
import shutil
import sys
from pathlib import Path

DEFAULT_FRONTEND = r"C:\Proyectos\Bolivar-SAI\td-libertador-consulta-frontend-sai"
ASSETS_DIR = Path(__file__).resolve().parent.parent / "assets"
FONT_WEIGHTS = (400, 500, 700)
FONT_FACE = (
    "@font-face {{ font-family: 'Roboto'; font-style: normal; font-weight: {weight}; font-display: swap;\n"
    "  src: url(data:font/woff2;base64,{data}) format('woff2'); }}\n"
)


def build_fonts_css(font_dir: Path) -> str:
    """CSS con las fuentes Roboto embebidas.

    Args:
        font_dir: carpeta `files` de `@fontsource/roboto`.
    Raises:
        FileNotFoundError: si falta alguno de los archivos woff2.
    """
    faces = []
    for weight in FONT_WEIGHTS:
        path = font_dir / f"roboto-latin-{weight}-normal.woff2"
        if not path.is_file():
            raise FileNotFoundError(f"No existe {path}; ejecuta npm install en el frontend")
        faces.append(FONT_FACE.format(weight=weight, data=base64.b64encode(path.read_bytes()).decode("ascii")))
    return "/* Roboto latin, embebida por sincronizar_estilo.py (no editar a mano) */\n" + "".join(faces)


def main(argv: list[str]) -> int:
    """Copia los tokens y genera las fuentes; devuelve el código de salida."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--frontend", default=os.environ.get("SAI_FRONTEND", DEFAULT_FRONTEND))
    frontend = Path(parser.parse_args(argv).frontend)
    tokens = frontend / "src" / "styles" / "tokens.css"
    font_dir = frontend / "node_modules" / "@fontsource" / "roboto" / "files"
    try:
        fonts = build_fonts_css(font_dir)
    except FileNotFoundError as error:
        print(f"[ERROR] {error}", file=sys.stderr)
        return 1
    if not tokens.is_file():
        print(f"[ERROR] No existe {tokens}", file=sys.stderr)
        return 1
    ASSETS_DIR.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(tokens, ASSETS_DIR / "tokens.css")
    (ASSETS_DIR / "fuentes.css").write_text(fonts, encoding="utf-8")
    print(f"tokens.css y fuentes.css actualizados desde {frontend}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
