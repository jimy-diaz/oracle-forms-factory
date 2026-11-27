"""Dependencias de una forma Oracle Forms con otras formas y con el proceso de novedades (sin LLM, solo lectura).

Lee el `.fmt` limpio de la forma y reporta:
- cada CALL_FORM / OPEN_FORM / NEW_FORM: botón o trigger que la lanza (con su etiqueta), permiso que valida, parámetros
  que pasa y variables GLOBAL que fija justo antes; y si la forma llamada tiene `.fmt` y documentación en el repositorio;
- las variables GLOBAL que la forma lee o escribe (el canal implícito con otras formas);
- las referencias a novedades: rutinas de novedades que invoca, tablas de novedades que toca y códigos de novedad.

Uso: python tools/dependencias_forma.py IRGSTROSNSTROS [salida.md]
"""
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import FORMS_ROOT  # noqa: E402

CALL_RE = re.compile(r"\b(CALL_FORM|OPEN_FORM|NEW_FORM)\s*\(\s*'([^']+)'", re.IGNORECASE)
NAME_RE = re.compile(r"^\s*\*\s+Name\s+(\S.*?)\s*$")
LABEL_RE = re.compile(r"^\s*\*\s+Label\s+(\S.*?)\s*$")
ITEM_TYPE_RE = re.compile(r"^\s*\*\s+Item Type\s+(\S.*?)\s*$")
PARAM_RE = re.compile(r"Add_Parameter\s*\(\s*\w+\s*,\s*'([^']+)'\s*,\s*\w+\s*,\s*([^)]+)\)", re.IGNORECASE)
# Escritura: asignación `:=`, `INTO :GLOBAL.X` o `DEFAULT_VALUE(.., 'GLOBAL.X')`. Los `CG$...` los genera Designer.
GLOBAL_SET_RE = re.compile(r":GLOBAL\.([\w$]+)\s*:=|\bINTO\s+:GLOBAL\.([\w$]+)|DEFAULT_VALUE\s*\([^,]*,\s*'GLOBAL\.([\w$]+)'", re.IGNORECASE)
GLOBAL_ANY_RE = re.compile(r"GLOBAL\.([\w$]+)", re.IGNORECASE)


def _global_writes(text: str) -> list[str]:
    """Nombres de GLOBAL que el texto escribe (cualquiera de las tres formas)."""
    return [next(g for g in match.groups() if g) for match in GLOBAL_SET_RE.finditer(text)]
PERMISO_RE = re.compile(r"FUN_PERMISO_USUARIO\s*\([^,]+,\s*'([^']+)'", re.IGNORECASE)
NOVEDAD_ROUTINE_RE = re.compile(r"\b((?:\w+\.)?\w*NOVEDAD\w*)\s*\(", re.IGNORECASE)
NOVEDAD_TABLE_RE = re.compile(r"\b(\w*NVDDES\w*|\w*NVDAD\w*)\b", re.IGNORECASE)
NOVEDAD_CODE_RE = re.compile(r"\b(\w*(?:TPO_NVDAD|NVDAD|NOVEDAD)\w*)\s*(?:=|IN|<>|!=)\s*\(?\s*('[^']{1,4}'(?:\s*,\s*'[^']{1,4}')*)", re.IGNORECASE)
TRIGGER_WINDOW = 120


def _context(lines: list[str], index: int) -> dict:
    """Item y trigger que contienen la línea: el último `* Name` de tipo trigger y el del item, con su etiqueta."""
    trigger = item = label = kind = None
    for back in range(index, max(-1, index - 4000), -1):
        line = lines[back]
        name = NAME_RE.match(line)
        if name and trigger is None and re.match(r"^[A-Z]+(-[A-Z]+)+$", name.group(1)):
            trigger = name.group(1)
            continue
        if trigger and name and item is None:
            item = name.group(1)
            for ahead in range(back + 1, min(len(lines), back + 15)):
                label = label or (LABEL_RE.match(lines[ahead]).group(1) if LABEL_RE.match(lines[ahead]) else None)
                kind = kind or (ITEM_TYPE_RE.match(lines[ahead]).group(1) if ITEM_TYPE_RE.match(lines[ahead]) else None)
            break
    return {"trigger": trigger, "item": item, "etiqueta": label, "tipo": kind}


def _block_text(lines: list[str], index: int) -> str:
    """Texto del trigger que contiene la llamada (hasta TRIGGER_WINDOW líneas antes y después)."""
    start = index
    while start > 0 and index - start < TRIGGER_WINDOW and "Trigger Text" not in lines[start]:
        start -= 1
    end = index
    while end < len(lines) - 1 and end - index < TRIGGER_WINDOW and not lines[end].strip().startswith("----------"):
        end += 1
    return "\n".join(lines[start:end])


def calls(lines: list[str]) -> list[dict]:
    """Llamadas a otras formas con su contexto."""
    result = []
    for index, line in enumerate(lines):
        for match in CALL_RE.finditer(line):
            block = _block_text(lines, index)
            before = block[: block.find(match.group(0))] if match.group(0) in block else block
            result.append({
                "linea": index + 1, "modo": match.group(1).upper(), "forma": match.group(2).upper(),
                **_context(lines, index),
                "permiso": (PERMISO_RE.search(block).group(1) if PERMISO_RE.search(block) else None),
                "parametros": [(p.strip(), v.strip()) for p, v in PARAM_RE.findall(block)],
                "globales": sorted(set(_global_writes(before)), key=str.upper),
            })
    return result


def form_files(form: str) -> tuple[bool, bool]:
    """(tiene .fmt limpio, tiene documentación) en el repositorio de formas."""
    return (FORMS_ROOT / "fmt" / f"{form}_CLEAN.fmt").is_file(), (FORMS_ROOT / "docs" / f"{form}_DOC.md").is_file()


def novedades(text: str) -> dict:
    """Rutinas, tablas y códigos de novedad mencionados en el código de la forma."""
    routines = Counter(m.group(1).upper() for m in NOVEDAD_ROUTINE_RE.finditer(text))
    tables = Counter(m.group(1).upper() for m in NOVEDAD_TABLE_RE.finditer(text))
    codes: dict[str, set[str]] = defaultdict(set)
    for match in NOVEDAD_CODE_RE.finditer(text):
        for code in re.findall(r"'([^']+)'", match.group(2)):
            codes[match.group(1).upper()].add(code)
    return {"rutinas": routines, "tablas": tables, "codigos": codes}


def render(form: str, lines: list[str]) -> str:
    """Reporte en markdown."""
    text = "\n".join(lines)
    found = calls(lines)
    out = [f"# Dependencias de {form}", "", f"Fuente: `{form}_CLEAN.fmt` ({len(lines)} líneas). Análisis léxico, sin LLM.", "",
           f"## Formas que llama ({len({c['forma'] for c in found})} distintas, {len(found)} llamadas)", "",
           "| Forma | Modo | Botón / item | Etiqueta | Trigger | Permiso | Parámetros | GLOBAL que fija | .fmt / doc en el repo | Línea |",
           "|---|---|---|---|---|---|---|---|---|---|"]
    for c in found:
        fmt, doc = form_files(c["forma"])
        params = ", ".join(p for p, _ in c["parametros"]) or "-"
        out.append(f"| {c['forma']} | {c['modo']} | {c['item'] or '-'} | {c['etiqueta'] or '-'} | {c['trigger'] or '-'} | "
                   f"{c['permiso'] or '-'} | {params} | {', '.join(c['globales']) or '-'} | {'sí' if fmt else 'no'} / {'sí' if doc else 'no'} | {c['linea']} |")
    globals_used = Counter(g.upper() for g in GLOBAL_ANY_RE.findall(text) if not g.upper().startswith("CG$"))
    globals_set = Counter(g.upper() for g in _global_writes(text))
    out += ["", "## Variables GLOBAL (canal compartido con otras formas)", "",
            "Una GLOBAL que la forma lee pero solo inicializa en nulo (`DEFAULT_VALUE`) la llena otra forma. Se omiten las "
            "`CG$...` que genera Designer.", "",
            "| GLOBAL | Usos | La escribe esta forma |", "|---|---|---|"]
    for name, count in globals_used.most_common():
        only_default = re.search(rf"DEFAULT_VALUE\s*\(\s*null\s*,\s*'GLOBAL\.{re.escape(name)}'", text, re.IGNORECASE) and \
            not re.search(rf":GLOBAL\.{re.escape(name)}\s*:=|INTO\s+:GLOBAL\.{re.escape(name)}\b", text, re.IGNORECASE)
        state = "**solo la inicializa en nulo: la llena otra forma**" if only_default else ("sí" if globals_set[name] else "**no: viene de otra forma**")
        out.append(f"| {name} | {count} | {state} |")
    out += ["", "## Segundo nivel: qué hacen las formas llamadas", "",
            "| Forma llamada | Formas que a su vez llama | Llamadas a rutinas de novedades | Códigos de novedad que compara |", "|---|---|---|---|"]
    for name in sorted({c["forma"] for c in found}):
        path = FORMS_ROOT / "fmt" / f"{name}_CLEAN.fmt"
        if not path.is_file():
            out.append(f"| {name} | sin .fmt en el repositorio | - | - |")
            continue
        sub = path.read_text(encoding="utf-8", errors="replace")
        sub_calls = sorted({m.group(2).upper() for m in CALL_RE.finditer(sub)})
        sub_nov = novedades(sub)
        routines = ", ".join(f"{r} ({n})" for r, n in sub_nov["rutinas"].most_common()) or "-"
        codes = "; ".join(f"{k}: {', '.join(sorted(v))}" for k, v in sorted(sub_nov["codigos"].items())) or "-"
        out.append(f"| {name} | {', '.join(sub_calls) or '-'} | {routines} | {codes} |")
    nov = novedades(text)
    out += ["", "## Novedades", "", "### Rutinas de novedades que invoca", "", "| Rutina | Llamadas |", "|---|---|"]
    out += [f"| {name} | {count} |" for name, count in nov["rutinas"].most_common()] or ["| - | - |"]
    out += ["", "### Tablas y columnas de novedades que menciona", "", "| Nombre | Menciones |", "|---|---|"]
    out += [f"| {name} | {count} |" for name, count in nov["tablas"].most_common(40)] or ["| - | - |"]
    out += ["", "### Códigos de novedad comparados en el código", "", "| Campo | Códigos |", "|---|---|"]
    out += [f"| {name} | {', '.join(sorted(codes))} |" for name, codes in sorted(nov["codigos"].items())] or ["| - | - |"]
    return "\n".join(out) + "\n"


def main() -> None:
    """Escribe el reporte en el archivo indicado o lo imprime."""
    form = sys.argv[1].upper()
    lines = (FORMS_ROOT / "fmt" / f"{form}_CLEAN.fmt").read_text(encoding="utf-8", errors="replace").splitlines()
    report = render(form, lines)
    if len(sys.argv) > 2:
        Path(sys.argv[2]).write_text(report, encoding="utf-8")
        print(f"-> {sys.argv[2]}")
    else:
        print(report)


if __name__ == "__main__":
    main()
