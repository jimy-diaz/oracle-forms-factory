"""Detecta documentos desactualizados y refresca el bloque de cifras medidas de ESTADO.md (sin LLM).

Uso:
    python tests/docs_check.py check     # informa lo desactualizado; devuelve 1 si hay problemas
    python tests/docs_check.py update    # reescribe el bloque de cifras de ESTADO.md

Qué revisa `check`:
  1. El bloque de cifras de ESTADO.md coincide con lo que miden los artefactos de las corridas.
  2. Cada documento generado es más nuevo que sus entradas (si no, imprime el comando que lo regenera).
  3. README.md menciona cada fase de `--fase` y cada módulo de `factory/`.
  4. CHANGELOG.md no es más viejo que el último cambio en `factory/` ni en `orchestrator.py`.
  5. Los documentos históricos conservan su encabezado "Documento histórico".
"""
import argparse
import json
import re
import sys
import unittest
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.gates import is_gate_valid  # noqa: E402

BEGIN = "<!-- BEGIN:cifras-medidas (generado por tests/docs_check.py update; no editar a mano) -->"
END = "<!-- END:cifras-medidas -->"
ANCHOR = "## Cómo refrescar"
HISTORIC_DOCS = ("PLAN_IRGSTROSNSTROS.md", "REVISION_GATE1_IRGSTROSNSTROS.md")
HISTORIC_MARK = "Documento histórico"
# Documento generado -> (fase que lo regenera, artefactos de los que depende).
GENERATED = {
    "rules.md": ("classify", ("rules.json",)),
    "REGLAS_CONSOLIDADAS.md": ("reglas", ("rules.json", "reglas_titulos.json")),
    "DETALLE_REGLAS.md": ("reglas", ("rules.json", "design.json", "decisiones_aprobador.md", "reglas_titulos.json")),
    "INVENTARIO_TABLAS_TRIGGERS.md": ("inventario", ("db_dictionary.json", "objetos_bd.json")),
    "OPERACIONES_BD.md": ("inventario", ("db_dictionary.json",)),
    "OBJETOS_BD.md": ("objetos_bd", ("objetos_bd.json", "objetos_bd_resumen.json", "reglas_titulos.json")),
    "DETALLE_OBJETOS_BD.md": ("objetos_bd", ("objetos_bd.json", "objetos_bd_resumen.json", "reglas_titulos.json")),
    "PREGUNTAS_NEGOCIO.md": ("preguntas", ("design.json", "objetos_bd.json", "rules.json")),
    "RESUMEN_CORRIDA.md": ("resumen", ("rules.json", "design.json", "objetos_bd.json", "report.md")),
}


def _json(path: Path) -> object | None:
    """Lee un JSON; None si el archivo no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def run_dirs() -> list[Path]:
    """Corridas existentes en runs/ (carpetas `forma__paquete`)."""
    runs = ROOT / "runs"
    return sorted(path for path in runs.iterdir() if path.is_dir() and "__" in path.name) if runs.is_dir() else []


def _gate_label(run: Path, gate: str) -> str:
    """Aprobador y fecha del gate, o 'sin aprobar'; marca 'invalido' si el artefacto cambió."""
    data = _json(run / f"{gate}.approved.json")
    if not data:
        return "sin aprobar"
    label = f"{data['aprobado_por']} {data['fecha_utc'][:10]}"
    return label if is_gate_valid(run, gate) else f"{label} (no vigente)"


def _report_findings(run: Path) -> str:
    """Hallazgos de verify según report.md, o '-' si no hay reporte."""
    report = run / "report.md"
    match = re.search(r"Hallazgos:\s*(\d+)", report.read_text(encoding="utf-8")) if report.exists() else None
    return match.group(1) if match else "-"


def _pending_comments(run: Path) -> str:
    """Cantidad de comentarios `-- PENDIENTE` en el .pkb generado, o '-' si no hay paquete."""
    bodies = sorted((run / "output").glob("*.pkb")) if (run / "output").is_dir() else []
    return str(bodies[0].read_text(encoding="utf-8", errors="replace").count("-- PENDIENTE")) if bodies else "-"


def run_row(run: Path) -> str:
    """Fila de la tabla de cifras de una corrida, calculada de sus artefactos."""
    rules = _json(run / "rules.json") or []
    design = _json(run / "design.json")
    dictionary = _json(run / "db_dictionary.json") or {}
    procs = design["procedimientos"] if design else []
    public = sum(1 for proc in procs if proc["visibilidad"] == "publico")
    design_cells = f"{len(procs)} / {public} / {len(design['decisiones_abiertas'])}" if design else "-"
    dictionary_cells = f"{len(dictionary.get('tablas', {}))} / {len(dictionary.get('remotas', {}))} / {sum(len(items) for items in dictionary.get('triggers_bd', {}).values())}" if dictionary else "-"
    applying = sum(1 for rule in rules if rule.get("aplica_a_paquete"))
    return (f"| `{run.name}` | {applying} / {len(rules)} | {_gate_label(run, 'gate1')} | {_gate_label(run, 'gate2')} | {design_cells} "
            f"| {_report_findings(run)} | {_pending_comments(run)} | {dictionary_cells} |")


def count_tests() -> int:
    """Cantidad de pruebas que descubre unittest en tests/."""
    suite = unittest.TestLoader().discover(str(ROOT / "tests"), pattern="test_*.py")
    return suite.countTestCases()


def render_block() -> str:
    """Bloque de cifras medidas (entre marcadores) para ESTADO.md."""
    header = ("| Corrida | Reglas aplican / total | Gate 1 | Gate 2 | Procedimientos / públicas / decisiones abiertas "
              "| Hallazgos verify | `-- PENDIENTE` | Diccionario: tablas / remotas / triggers |\n|---|---|---|---|---|---|---|---|")
    rows = "\n".join(run_row(run) for run in run_dirs())
    return (f"{BEGIN}\n## Cifras medidas (automático)\n\nPruebas descubiertas por `unittest`: **{count_tests()}**. "
            f"Fuente: artefactos de cada corrida; `-` = no existe el artefacto.\n\n{header}\n{rows}\n{END}")


def _split_state(text: str) -> tuple[str, str | None, str]:
    """Separa ESTADO.md en (antes, bloque actual o None, después)."""
    if BEGIN in text and END in text:
        before, rest = text.split(BEGIN, 1)
        block, after = rest.split(END, 1)
        return before, BEGIN + block + END, after
    return text, None, ""


def check_state_block(state_text: str) -> list[str]:
    """Problemas del bloque de cifras de ESTADO.md."""
    _, current, _ = _split_state(state_text)
    if current is None:
        return ["ESTADO.md no tiene el bloque de cifras medidas: ejecuta `python tests/docs_check.py update`"]
    return [] if current == render_block() else ["El bloque de cifras de ESTADO.md no coincide con los artefactos: ejecuta `python tests/docs_check.py update`"]


def run_params(run: Path) -> tuple[str, str, str]:
    """(forma, alcance, paquete) de una corrida: forma y paquete del nombre, alcance de la unión de `novedades` de sus reglas."""
    forma, paquete = run.name.split("__", 1)
    scopes: set[str] = set()
    for rule in _json(run / "rules.json") or []:
        scopes.update(rule.get("novedades", []))
    return forma, ",".join(sorted(scopes, key=lambda item: (len(item), item))), paquete


def _newest(paths: list[Path]) -> float:
    """Fecha de modificación más reciente; 0 si no hay archivos."""
    return max((path.stat().st_mtime for path in paths if path.exists()), default=0.0)


def check_generated(run: Path) -> list[str]:
    """Documentos generados más viejos que sus entradas, con el comando que los regenera."""
    problems: list[str] = []
    forma, scope, paquete = run_params(run)
    for doc, (phase, inputs) in GENERATED.items():
        target = run / doc
        if target.exists() and target.stat().st_mtime < _newest([run / name for name in inputs]):
            problems.append(f"{run.name}/{doc} está más viejo que {', '.join(inputs)}: python orchestrator.py --forma {forma} --alcance {scope} --paquete {paquete} --fase {phase}")
    return problems


def check_readme() -> list[str]:
    """Fases del orquestador y módulos de factory/ que el README no menciona."""
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    source = (ROOT / "orchestrator.py").read_text(encoding="utf-8")
    phases = set(re.findall(r'"([a-z][a-z_-]+)"', next(iter(re.findall(r"FASES_SUELTAS = \((.*?)\)", source, re.S)), "")))
    phases |= set(re.findall(r'^\s+"([a-z_-]+)": run_', source, re.M))
    modules = [path.stem for path in (ROOT / "factory").glob("*.py") if path.stem != "__init__"]
    missing = [f"fase `{name}`" for name in sorted(phases) if name not in readme]
    missing += [f"módulo `factory/{name}.py`" for name in sorted(modules) if name not in readme]
    return [f"README.md no menciona {item}" for item in missing]


def check_changelog() -> list[str]:
    """CHANGELOG más viejo que el último cambio de código."""
    code = _newest(list((ROOT / "factory").glob("*.py")) + [ROOT / "orchestrator.py"])
    if (ROOT / "CHANGELOG.md").stat().st_mtime < code:
        return ["CHANGELOG.md es más viejo que el último cambio en factory/ u orchestrator.py: revisa si falta una entrada en [No publicado]"]
    return []


def check_historic() -> list[str]:
    """Documentos históricos que perdieron su encabezado."""
    problems = []
    for name in HISTORIC_DOCS:
        path = ROOT / name
        if path.exists() and HISTORIC_MARK not in path.read_text(encoding="utf-8")[:400]:
            problems.append(f"{name} debe empezar con el encabezado '{HISTORIC_MARK}'")
    return problems


def collect_problems() -> list[str]:
    """Todos los problemas de documentación detectados."""
    state = (ROOT / "ESTADO.md").read_text(encoding="utf-8")
    problems = check_state_block(state)
    for run in run_dirs():
        problems += check_generated(run)
    return problems + check_readme() + check_changelog() + check_historic()


def cmd_update() -> int:
    """Reescribe el bloque de cifras; si no existe, lo inserta antes de '## Cómo refrescar' (o al final)."""
    path = ROOT / "ESTADO.md"
    text = path.read_text(encoding="utf-8")
    before, current, after = _split_state(text)
    block = render_block()
    if current is None:
        index = text.find(ANCHOR)
        before, after = (text[:index], "\n" + text[index:]) if index >= 0 else (text.rstrip() + "\n\n", "\n")
        new_text = before + block + "\n" + after
    else:
        new_text = before + block + after
    path.write_text(new_text, encoding="utf-8")
    print(f"ESTADO.md actualizado ({datetime.now(timezone.utc):%Y-%m-%d %H:%M} UTC)")
    return 0


def cmd_check() -> int:
    """Imprime los problemas; 1 si hay alguno."""
    problems = collect_problems()
    for problem in problems:
        print(f"[desactualizado] {problem}")
    print("Documentación al día" if not problems else f"{len(problems)} problema(s)")
    return 1 if problems else 0


def main(argv: list[str]) -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description="Documentación al día")
    parser.add_argument("command", choices=("check", "update"))
    args = parser.parse_args(argv)
    return cmd_check() if args.command == "check" else cmd_update()


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
