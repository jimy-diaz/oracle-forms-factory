"""Genera el PDF "Guía de pruebas QA" de una forma, con el estilo corporativo Bolívar.

El texto lo escribe un agente por paquete en `runs/<FORMA>__<PAQUETE>/GUIA_PRUEBAS_QA.md` (skill `factory-guia-pruebas-pdf`)
y lo revisa una persona. Esta herramienta no redacta nada: junta los capítulos de los paquetes de la forma en el orden de
PROFILES de `generar_guia_qa.py`, arma la portada, la ficha y el contenido, convierte el markdown a HTML y lo imprime a PDF
con Chrome o Edge sin ventana. No se conecta a la base.

El markdown admitido es un subconjunto fijo (ver `markdown_to_html`): encabezados #, ## y ###, párrafos, listas con - o 1.,
tablas con |, bloques ``` con lenguaje, avisos "> [!NOTA]", "> [!AVISO]" o "> [!PELIGRO]", **negrita** y `código`.
Cada archivo empieza con un bloque de metadatos entre líneas ---: titulo, estado, autor, revisado_por, fecha_revision.

Uso:
    python -X utf8 tools/generar_pdf_pruebas_qa.py --forma IRGSTROSNSTROS
    python -X utf8 tools/generar_pdf_pruebas_qa.py --forma IRGSTROSNSTROS --solo-html
"""
from __future__ import annotations

import argparse
import html
import os
import re
import subprocess
import sys
import tempfile
import unicodedata
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from generar_guia_qa import PROFILES, form_runs, run_names  # noqa: E402

DOC_FILE = "GUIA_PRUEBAS_QA.md"
STYLE_DIR = ROOT / ".kiro" / "skills" / "estilo-bolivar-html" / "assets"
STYLE_FILES = ("fuentes.css", "tokens.css")
BROWSERS = (
    Path(os.environ.get("ProgramFiles", r"C:\Program Files")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("ProgramFiles(x86)", r"C:\Program Files (x86)")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("LOCALAPPDATA", "")) / "Google/Chrome/Application/chrome.exe",
    Path(os.environ.get("ProgramFiles(x86)", r"C:\Program Files (x86)")) / "Microsoft/Edge/Application/msedge.exe",
)
CALLOUTS = {"NOTA": "nota", "AVISO": "aviso", "PELIGRO": "peligro"}
META_KEYS = ("titulo", "estado", "autor", "revisado_por", "fecha_revision")

PRINT_CSS = """
@page { size: A4; margin: 18mm 16mm 18mm 16mm; }
* { box-sizing: border-box; }
body { margin: 0; font-family: var(--sb-font-family, Roboto, Arial, sans-serif); color: #1f2933; font-size: 10.5pt; line-height: 1.55; }
.cover { height: 261mm; margin: -18mm -16mm 0; padding: 0 22mm; display: flex; flex-direction: column; justify-content: center;
  align-items: center; text-align: center; color: #fff; background: linear-gradient(160deg, #0b6b3a 0%, #138a45 55%, #2ea043 100%);
  -webkit-print-color-adjust: exact; print-color-adjust: exact; page-break-after: always; }
.cover__kicker { letter-spacing: .35em; font-size: 10pt; text-transform: uppercase; opacity: .9; }
.cover h1 { font-size: 30pt; margin: 6mm 0 3mm; line-height: 1.15; color: #fff; }
.cover__sub { font-size: 13pt; opacity: .95; max-width: 150mm; }
.cover__pill { margin: 8mm 0; padding: 2.5mm 12mm; border-radius: 999px; background: #fff; color: #0b6b3a; font-weight: 700; }
.cover__meta { margin-top: 4mm; width: 150mm; text-align: left; border: 1px solid rgba(255,255,255,.35); border-radius: 4mm;
  padding: 5mm 8mm; background: rgba(255,255,255,.08); display: grid; grid-template-columns: 38mm 1fr; gap: 1.5mm 4mm; font-size: 10pt; }
.cover__meta dt { opacity: .8; font-weight: 500; } .cover__meta dd { margin: 0; }
.toc { page-break-after: always; }
.toc ol { padding-left: 6mm; } .toc li { margin: 1.2mm 0; } .toc a { color: #138a45; text-decoration: none; }
.toc ol { list-style: none; } .toc ol ol { margin: 1mm 0 2mm; padding-left: 5mm; } .toc .toc__part { font-weight: 700; color: #0b6b3a; }
h1, h2, h3 { color: #0b6b3a; page-break-after: avoid; break-after: avoid; }
.part { page-break-before: always; }
.part > h1 { font-size: 20pt; margin: 0 0 2mm; }
.part__meta { color: #52606d; font-size: 9pt; margin-bottom: 6mm; }
h2 { font-size: 15pt; border-bottom: 2.5px solid #46b04a; padding-bottom: 1.5mm; margin: 8mm 0 3mm; }
h3 { font-size: 12pt; color: #138a45; margin: 5mm 0 2mm; }
p { margin: 2mm 0; } ul, ol { margin: 2mm 0; padding-left: 6mm; } li { margin: .8mm 0; }
code { font-family: Consolas, 'Courier New', monospace; font-size: 9pt; background: #eef2f0; padding: .2mm 1mm; border-radius: 1mm; }
pre { background: #f6f8f7; border: 1px solid #dde3e0; border-left: 4px solid #138a45; border-radius: 2mm; padding: 3mm 4mm;
  font-size: 8.5pt; line-height: 1.45; white-space: pre-wrap; overflow-wrap: anywhere; page-break-inside: avoid; }
pre code { background: none; padding: 0; font-size: inherit; }
table { width: 100%; border-collapse: collapse; margin: 3mm 0; font-size: 9pt; page-break-inside: auto; }
thead { display: table-header-group; }
th { background: #1b6e3a; color: #fff; text-align: left; padding: 2mm 2.5mm; font-weight: 500;
  -webkit-print-color-adjust: exact; print-color-adjust: exact; }
td { border-bottom: 1px solid #dde3e0; padding: 1.8mm 2.5mm; vertical-align: top; }
tr:nth-child(even) td { background: #f1f8f2; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
tr { page-break-inside: avoid; }
.callout { border-left: 4px solid #46b04a; background: #eef7ee; border-radius: 2mm; padding: 3mm 5mm; margin: 3mm 0;
  -webkit-print-color-adjust: exact; print-color-adjust: exact; page-break-inside: avoid; }
.callout--aviso { border-left-color: #c99a06; background: #fff8e1; }
.callout--peligro { border-left-color: #c62828; background: #fdecea; }
.callout__title { font-weight: 700; display: block; margin-bottom: 1mm; }
.pending { color: #8a6d00; }
.endnote { margin-top: 10mm; border-top: 1px solid #dde3e0; padding-top: 3mm; color: #52606d; font-size: 8.5pt; text-align: center; }
"""


def parse_document(text: str) -> tuple[dict[str, str], str]:
    """Separa el bloque de metadatos (entre líneas ---) del cuerpo.

    Args:
        text: contenido del markdown.
    Returns:
        (metadatos con las claves de META_KEYS que traiga, cuerpo sin el bloque).
    """
    meta: dict[str, str] = {}
    match = re.match(r"^---\s*\n(.*?)\n---\s*\n", text, re.DOTALL)
    if not match:
        return meta, text
    for line in match.group(1).splitlines():
        key, _, value = line.partition(":")
        if key.strip() in META_KEYS:
            meta[key.strip()] = value.strip()
    return meta, text[match.end():]


def inline(text: str) -> str:
    """Escapa HTML y aplica `código` y **negrita**."""
    parts = re.split(r"(`[^`]+`)", text)
    out = []
    for part in parts:
        if part.startswith("`") and part.endswith("`") and len(part) > 1:
            out.append(f"<code>{html.escape(part[1:-1])}</code>")
        else:
            out.append(re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", html.escape(part)))
    return "".join(out)


def slug(text: str, used: set[str]) -> str:
    """Identificador estable y único para enlazar un encabezado desde el contenido."""
    plain = unicodedata.normalize("NFD", text.lower()).encode("ascii", "ignore").decode()
    base = re.sub(r"[^a-z0-9]+", "-", plain).strip("-") or "seccion"
    candidate, index = base, 2
    while candidate in used:
        candidate, index = f"{base}-{index}", index + 1
    used.add(candidate)
    return candidate


def _table(lines: list[str]) -> str:
    """Tabla markdown con encabezado y separador."""
    rows = [[cell.strip() for cell in line.strip().strip("|").split("|")] for line in lines]
    head, body = rows[0], [r for r in rows[2:]]
    thead = "".join(f"<th>{inline(c)}</th>" for c in head)
    tbody = "".join("<tr>" + "".join(f"<td>{inline(c)}</td>" for c in row) + "</tr>" for row in body)
    return f"<table><thead><tr>{thead}</tr></thead><tbody>{tbody}</tbody></table>"


def _callout(lines: list[str]) -> str:
    """Aviso a partir de un bloque de citas; la primera línea puede llevar [!NOTA], [!AVISO] o [!PELIGRO]."""
    content = [re.sub(r"^>\s?", "", line) for line in lines]
    kind, title = "nota", ""
    match = re.match(r"^\[!(\w+)\]\s*(.*)$", content[0]) if content else None
    if match and match.group(1).upper() in CALLOUTS:
        kind, title, content = CALLOUTS[match.group(1).upper()], match.group(2), content[1:]
    body = " ".join(line.strip() for line in content if line.strip())
    head = f'<span class="callout__title">{inline(title)}</span>' if title else ""
    return f'<div class="callout callout--{kind}">{head}<p>{inline(body)}</p></div>'


def markdown_to_html(text: str, headings: list[tuple[int, str, str]], used: set[str]) -> str:
    """Convierte el subconjunto de markdown admitido a HTML.

    Args:
        text: cuerpo del documento.
        headings: lista donde se agregan (nivel, texto, id) de los encabezados # y ## para el contenido.
        used: ids ya usados en el documento completo.
    Returns:
        HTML del cuerpo.
    """
    lines = text.splitlines()
    out: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        if not stripped:
            i += 1
            continue
        if stripped.startswith("```"):
            language = stripped[3:].strip()
            block = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith("```"):
                block.append(lines[i])
                i += 1
            i += 1
            label = f' data-lang="{html.escape(language)}"' if language else ""
            out.append(f"<pre{label}><code>{html.escape(chr(10).join(block))}</code></pre>")
            continue
        heading = re.match(r"^(#{1,3})\s+(.*)$", stripped)
        if heading:
            level, title = len(heading.group(1)), heading.group(2).strip()
            anchor = slug(title, used)
            if level <= 2:
                headings.append((level, title, anchor))
            out.append(f'<h{level} id="{anchor}">{inline(title)}</h{level}>')
            i += 1
            continue
        if stripped.startswith(">"):
            block = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                block.append(lines[i].strip())
                i += 1
            out.append(_callout(block))
            continue
        if stripped.startswith("|"):
            block = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                block.append(lines[i])
                i += 1
            out.append(_table(block) if len(block) >= 2 else f"<p>{inline(block[0])}</p>")
            continue
        bullet = re.match(r"^(-|\d+\.)\s+(.*)$", stripped)
        if bullet:
            tag = "ol" if bullet.group(1)[0].isdigit() else "ul"
            items: list[str] = []
            while i < len(lines):
                current = re.match(r"^(-|\d+\.)\s+(.*)$", lines[i].strip())
                if current and ((tag == "ol") == current.group(1)[0].isdigit()):
                    items.append(current.group(2))
                elif lines[i].startswith("  ") and lines[i].strip() and items:
                    items[-1] += " " + lines[i].strip()
                else:
                    break
                i += 1
            out.append(f"<{tag}>" + "".join(f"<li>{inline(item)}</li>" for item in items) + f"</{tag}>")
            continue
        paragraph = []
        while i < len(lines) and lines[i].strip() and not re.match(r"^(#{1,3}\s|```|>|\||-\s|\d+\.\s)", lines[i].strip()):
            paragraph.append(lines[i].strip())
            i += 1
        out.append(f"<p>{inline(' '.join(paragraph))}</p>")
    return "\n".join(out)


def load_chapters(form: str) -> list[dict]:
    """Capítulo de cada paquete de la forma; si falta el markdown queda como pendiente de redacción."""
    chapters = []
    for run in form_runs(form):
        package = run_names(run)[1]
        path = run / DOC_FILE
        meta, body = parse_document(path.read_text(encoding="utf-8")) if path.exists() else ({}, "")
        chapters.append({"paquete": package, "titulo": meta.get("titulo") or PROFILES[package]["titulo"], "meta": meta,
                         "cuerpo": body, "existe": path.exists()})
    return chapters


def build_html(form: str, chapters: list[dict], today: str | None = None) -> str:
    """HTML imprimible: portada, ficha y contenido, y un capítulo por paquete."""
    today = today or date.today().isoformat()
    used: set[str] = set()
    parts_html, toc = [], []
    for number, chapter in enumerate(chapters, start=1):
        headings: list[tuple[int, str, str]] = []
        anchor = slug(f"parte-{number}-{chapter['paquete']}", used)
        title = f"Parte {number}. {chapter['titulo']}"
        if chapter["existe"]:
            body = markdown_to_html(chapter["cuerpo"], headings, used)
        else:
            body = (f'<p class="pending">Pendiente de redacción: falta <code>runs/{form}__{chapter["paquete"]}/{DOC_FILE}</code>. '
                    "Lo escribe el agente con la skill factory-guia-pruebas-pdf.</p>")
        meta = chapter["meta"]
        state = meta.get("estado") or ("Pendiente" if not chapter["existe"] else "Borrador")
        review = f" · Revisado por {meta['revisado_por']} el {meta.get('fecha_revision', '')}" if meta.get("revisado_por") else " · Sin revisar"
        parts_html.append(f'<section class="part"><h1 id="{anchor}">{inline(title)}</h1>'
                          f'<p class="part__meta"><code>{html.escape(chapter["paquete"])}</code> · Estado: {html.escape(state)}'
                          f"{html.escape(review)}</p>{body}</section>")
        sub = "".join(f'<li><a href="#{a}">{inline(t)}</a></li>' for level, t, a in headings if level == 2)
        toc.append(f'<li><a class="toc__part" href="#{anchor}">{inline(title)}</a>' + (f"<ol>{sub}</ol>" if sub else "") + "</li>")
    states = {c["meta"].get("estado") or ("Pendiente" if not c["existe"] else "Borrador") for c in chapters}
    state = states.pop() if len(states) == 1 else "Mixto (ver cada parte)"
    packages = ", ".join(c["paquete"] for c in chapters)
    descriptions = " · ".join(c["titulo"] for c in chapters)
    style = "\n".join((STYLE_DIR / name).read_text(encoding="utf-8") for name in STYLE_FILES if (STYLE_DIR / name).exists())
    cover = (f'<section class="cover"><div class="cover__kicker">Guía de pruebas QA</div><h1>Forma {html.escape(form)}</h1>'
             f'<div class="cover__sub">{html.escape(descriptions)}</div><div class="cover__pill">Ambiente DEV · {today}</div>'
             f'<dl class="cover__meta"><dt>Paquetes</dt><dd>{html.escape(packages)}</dd><dt>Audiencia</dt><dd>Equipo QA</dd>'
             f'<dt>Estado</dt><dd>{html.escape(state)}</dd><dt>Generado</dt><dd>{today}</dd>'
             "<dt>Contenido</dt><dd>Cómo preparar, ejecutar y verificar las pruebas de cada operación</dd></dl></section>")
    index = f'<section class="toc"><h2>Contenido</h2><ol>{"".join(toc)}</ol></section>'
    end = (f'<p class="endnote">Guía de pruebas QA · Forma {html.escape(form)} · {html.escape(packages)} · {today}. '
           "Redactada por un agente a partir de los artefactos de la fábrica; la revisa una persona antes de publicarla.</p>")
    return ("<!DOCTYPE html><html lang=\"es\"><head><meta charset=\"utf-8\">"
            f"<title>Guía de pruebas QA · {html.escape(form)}</title><style>{style}\n{PRINT_CSS}</style></head><body>"
            f"{cover}{index}{''.join(parts_html)}{end}</body></html>")


def find_browser() -> Path:
    """Chrome o Edge instalados (o la ruta de CHROME_PATH).

    Raises:
        SystemExit: si no encuentra ninguno.
    """
    custom = os.environ.get("CHROME_PATH")
    for candidate in ([Path(custom)] if custom else []) + list(BROWSERS):
        if candidate.is_file():
            return candidate
    raise SystemExit("[pdf_qa] no encontré Chrome ni Edge; usa --solo-html o fija CHROME_PATH")


def print_pdf(html_file: Path, pdf_file: Path) -> None:
    """Imprime el HTML a PDF con el navegador sin ventana, sin encabezado ni pie del navegador."""
    with tempfile.TemporaryDirectory() as profile:
        command = [str(find_browser()), "--headless=new", "--disable-gpu", f"--user-data-dir={profile}",
                   "--no-pdf-header-footer", "--virtual-time-budget=5000", f"--print-to-pdf={pdf_file}", html_file.resolve().as_uri()]
        subprocess.run(command, check=True, capture_output=True, timeout=180)
    if not pdf_file.exists() or pdf_file.stat().st_size == 0:
        raise SystemExit("[pdf_qa] el navegador no generó el PDF")


def main() -> None:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--forma", required=True)
    parser.add_argument("--solo-html", action="store_true", help="escribe el HTML imprimible sin generar el PDF")
    args = parser.parse_args()
    if not re.fullmatch(r"[A-Z0-9_]{1,30}", args.forma):
        raise SystemExit("[pdf_qa] --forma debe ser el nombre de la forma en mayúsculas (p. ej. IRGSTROSNSTROS)")
    chapters = load_chapters(args.forma)
    out = ROOT / "guias_qa" / args.forma
    out.mkdir(parents=True, exist_ok=True)
    html_file = out / f"GUIA_PRUEBAS_{args.forma}.html"
    html_file.write_text(build_html(args.forma, chapters), encoding="utf-8")
    for chapter in chapters:
        print(f"[pdf_qa] {chapter['paquete']}: {'con texto' if chapter['existe'] else 'pendiente de redacción'}"
              f" (estado {chapter['meta'].get('estado', '-')})")
    print(f"[pdf_qa] {html_file.relative_to(ROOT)}")
    if not args.solo_html:
        pdf_file = out / f"GUIA_PRUEBAS_{args.forma}.pdf"
        print_pdf(html_file, pdf_file)
        print(f"[pdf_qa] {pdf_file.relative_to(ROOT)} ({pdf_file.stat().st_size // 1024} KB)")


if __name__ == "__main__":
    main()
