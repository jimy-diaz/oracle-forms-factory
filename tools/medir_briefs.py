"""Compara, sin escribir nada ni llamar agentes, el código de la forma en los briefs de sección completos y compactos.

Por corrida y sección: tamaño del bloque de código en ambos modos, unidades recortadas y una verificación de cobertura:
toda línea del `.fmt` citada por una regla de la sección debe seguir en el texto compacto. También confirma que el
modo `completo` reproduce exactamente el bloque del brief que hay hoy en disco (no cambia nada para las corridas actuales).

Uso: python tools/medir_briefs.py
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.brief_snippets import WHOLE_UNIT_SHARE, map_to_fmt, read_fmt_lines  # noqa: E402
from factory.briefs import _source_snippets, cited_units, load_rules, source_snippets  # noqa: E402
from factory.config import RunParams  # noqa: E402

RUNS = Path(__file__).resolve().parent.parent / "runs"
CODE_SECTION_RE = re.compile(r"(?ms)^## Código fuente de la forma citado por las reglas\n(.*?)(?=^## |\Z)")


def params_of(run_dir: Path) -> RunParams:
    """Parámetros mínimos para leer una corrida (el alcance solo define el perfil)."""
    form, package = run_dir.name.split("__", 1)
    rules = json.loads((run_dir / "rules.json").read_text(encoding="utf-8"))
    functional = any(str(n).startswith("F") for r in rules for n in r.get("novedades", []))
    return RunParams(forma=form, alcance=("F1",) if functional else ("AC",), paquete=package)


def missing_cited_lines(params: RunParams, section_rules: list[dict], fmt_lines: list[str]) -> int:
    """Líneas citadas por las reglas que no quedan en el texto compacto."""
    compact = {s.label: s.text for s in source_snippets(params, section_rules, "compacto")}
    missing = 0
    for unit, cited in cited_units(params, section_rules):
        code = unit.text.splitlines()[1:]
        mapping = map_to_fmt(code, fmt_lines, unit.line_start, unit.line_end)
        if mapping is None:
            continue  # la unidad se incluye completa
        kept = compact[unit.label].splitlines()[1:]
        first, last = mapping[0], mapping[-1]
        for citation in cited:
            covered = min(citation.end, last) - max(citation.start, first) + 1
            if covered >= WHOLE_UNIT_SHARE * (last - first + 1):
                continue  # cita de la unidad entera: se ubica por anclas y, si no hay, la unidad va completa
            for index, line in enumerate(mapping):
                if citation.start <= line <= citation.end and code[index] not in kept:
                    missing += 1
    return missing


def measure(run_dir: Path) -> None:
    """Medición de una corrida."""
    design_path = run_dir / "design.json"
    if not design_path.exists() or not (run_dir / "sources" / "pack").is_dir():
        return
    params = params_of(run_dir)
    design = json.loads(design_path.read_text(encoding="utf-8"))
    rules = load_rules(params)
    by_rn = {r["rn_propuesto"]: r for r in rules if r["aplica_a_paquete"]}
    fmt_lines = read_fmt_lines(params.fmt_path)
    full_total = compact_total = cut_units = missing = 0
    identical = True
    for section in sorted({p["seccion"] for p in design["procedimientos"]}):
        procs = [p for p in design["procedimientos"] if p["seccion"] == section]
        section_rules = [by_rn[rn] for rn in sorted({rn for p in procs for rn in p["reglas"]}) if rn in by_rn]
        full = "\n".join(_source_snippets(params, section_rules))
        compact = source_snippets(params, section_rules, "compacto")
        full_total += len(full)
        compact_total += sum(len(s.text) for s in compact)
        cut_units += sum(1 for s in compact if not s.complete)
        if fmt_lines:
            missing += missing_cited_lines(params, section_rules, fmt_lines)
        brief = params.briefs_dir / f"sec_{section}_brief.md"
        if brief.exists():
            current = CODE_SECTION_RE.search(brief.read_text(encoding="utf-8"))
            identical &= bool(current) and current.group(1).strip() == full.strip()
    saved = 100 * (full_total - compact_total) // max(full_total, 1)
    print(f"{run_dir.name}: código en briefs {full_total // 1024} KB -> {compact_total // 1024} KB (-{saved} %), "
          f"unidades recortadas {cut_units}, líneas citadas perdidas {missing}, "
          f"modo completo igual al brief actual: {'sí' if identical else 'NO'}")


if __name__ == "__main__":
    for path in sorted(p for p in RUNS.iterdir() if p.is_dir()):
        measure(path)
