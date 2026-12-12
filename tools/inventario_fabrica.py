"""Inventario de la fábrica: fases, agentes de Kiro, skills, steering, hooks y herramientas de tools/.

Se genera del código y la configuración, no se escribe a mano:

    python -X utf8 tools/inventario_fabrica.py            # escribe docs/INVENTARIO_FABRICA.md
    python -X utf8 tools/inventario_fabrica.py --check    # falla (código 1) si el documento está desactualizado

tests/test_inventario_fabrica.py comprueba que el documento versionado coincide con lo que genera este script.
"""
import argparse
import ast
import inspect
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

import orchestrator  # noqa: E402

TARGET = ROOT / "docs" / "INVENTARIO_FABRICA.md"
AGENT_NAME_RE = re.compile(r"[\"'](factory-[a-z-]+)[\"']")
FRONTMATTER_RE = re.compile(r"\A---\n(.*?)\n---\n", re.DOTALL)
RUN_NAME_RE = re.compile(r"[A-Z][A-Z_]+__PKG_[A-Z_]+|PKG_RGSTRO_SNSTROS|PKG_LQDCN_SNSTROS|PKG_NVDDES_[A-Z]+")
DB_RE = re.compile(r"\boracledb\b|SAI_ORACLE_")


def _cell(text: str) -> str:
    """Texto apto para una celda de tabla markdown."""
    return " ".join(str(text).split()).replace("|", "\\|")


def _first_sentence(text: str) -> str:
    """Primera oración de un texto (hasta el primer punto seguido de espacio)."""
    text = " ".join(text.split())
    end = text.find(". ")
    return text if end == -1 else text[: end + 1]


def _call_graph() -> tuple[dict[str, set[str]], dict[str, set[str]]]:
    """Grafo de funciones de factory/ calificadas por módulo ("modulo.funcion").

    Returns:
        (agentes que usa cada función, funciones que referencia). Un agente cuenta si su nombre está escrito en la
        función o en una constante del módulo que la función usa (p.ej. AGENT = "factory-generate"). Una referencia se
        resuelve contra las funciones del mismo módulo o las importadas con `from factory.<modulo> import`.
    """
    agents: dict[str, set[str]] = {}
    refs: dict[str, set[str]] = {}
    for path in sorted((ROOT / "factory").glob("*.py")):
        module, source = path.stem, path.read_text(encoding="utf-8")
        tree = ast.parse(source)
        constants = {
            target.id: node.value.value for node in tree.body if isinstance(node, ast.Assign) and isinstance(node.value, ast.Constant)
            for target in node.targets if isinstance(target, ast.Name) and AGENT_NAME_RE.fullmatch(repr(node.value.value))
        }
        scope = {node.name: f"{module}.{node.name}" for node in tree.body if isinstance(node, ast.FunctionDef)}
        for node in tree.body:
            if isinstance(node, ast.ImportFrom) and (node.module or "").startswith("factory."):
                scope.update({alias.asname or alias.name: f"{node.module.removeprefix('factory.')}.{alias.name}" for alias in node.names})
        for node in ast.walk(tree):
            if not isinstance(node, ast.FunctionDef):
                continue
            names = {sub.id for sub in ast.walk(node) if isinstance(sub, ast.Name)}
            key = f"{module}.{node.name}"
            found = set(AGENT_NAME_RE.findall(ast.get_source_segment(source, node) or ""))
            agents.setdefault(key, set()).update(found | {constants[name] for name in names & constants.keys()})
            refs.setdefault(key, set()).update(scope[name] for name in names if name in scope)
    return agents, refs


def _phase_agents(function: str, graph: tuple[dict, dict]) -> set[str]:
    """Agentes alcanzables desde una función ("modulo.funcion") siguiendo sus referencias dentro de factory/."""
    agents, refs = graph
    found: set[str] = set()
    pending, seen = [function], set()
    while pending:
        name = pending.pop()
        if name in seen or name not in refs:
            continue
        seen.add(name)
        found |= agents.get(name, set())
        pending.extend(refs[name])
    return found


def phases() -> list[dict]:
    """Fases del orquestador con su función, módulo, agentes que invoca y si toca la base."""
    kinds = {name: "secuencia" for name in orchestrator.FASES_SECUENCIA}
    kinds |= {name: "suelta" for name in orchestrator.FASES_SUELTAS}
    graph = _call_graph()
    rows = []
    for name, action in orchestrator.ACCIONES.items():
        module = action.__module__.removeprefix("factory.")
        source = inspect.getsource(sys.modules[action.__module__])
        rows.append({
            "fase": name, "tipo": kinds.get(name, "?"), "funcion": f"{module}.{action.__name__}",
            "agentes": sorted(_phase_agents(f"{module}.{action.__name__}", graph)), "base": bool(DB_RE.search(source)),
            "doc": _first_sentence(inspect.getdoc(action) or ""),
        })
    rows += [{"fase": name, "tipo": "gate", "funcion": "gates.approve_gate", "agentes": [], "base": False,
              "doc": f"Aprobación humana de {gate}, atada al hash del artefacto."} for name, gate in orchestrator.FASES_APROBACION.items()]
    return rows


def agents() -> list[dict]:
    """Agentes de .kiro/agents con su prompt, herramientas y hooks."""
    rows = []
    for path in sorted((ROOT / ".kiro" / "agents").glob("*.json")):
        config = json.loads(path.read_text(encoding="utf-8"))
        prompt = (path.parent / config.get("prompt", "").removeprefix("file://")).resolve()
        rows.append({
            "nombre": config.get("name", path.stem), "descripcion": config.get("description", ""),
            "prompt": prompt.relative_to(ROOT).as_posix() if prompt.is_file() else "(no existe)",
            "lineas_prompt": len(prompt.read_text(encoding="utf-8").splitlines()) if prompt.is_file() else 0,
            "herramientas": ", ".join(config.get("tools", [])),
            "hooks": ", ".join(f"{h.get('trigger')}:{h.get('name')}" for h in config.get("hooks", []) if isinstance(h, dict)),
        })
    return rows


def _frontmatter(path: Path) -> dict[str, str]:
    """Campos de primer nivel del frontmatter YAML de un markdown (sin dependencias externas)."""
    match = FRONTMATTER_RE.match(path.read_text(encoding="utf-8").replace("\r\n", "\n"))
    if not match:
        return {}
    pairs = (line.split(":", 1) for line in match.group(1).splitlines() if ":" in line and not line.startswith(" "))
    return {key.strip(): value.strip() for key, value in pairs}


def skills() -> list[dict]:
    """Skills de .kiro/skills."""
    return [{"nombre": meta.get("name", path.parent.name), "uso": _first_sentence(meta.get("description", "")),
             "disparadores": meta.get("triggers", "")}
            for path in sorted((ROOT / ".kiro" / "skills").glob("*/SKILL.md")) for meta in [_frontmatter(path)]]


def steering() -> list[dict]:
    """Reglas de .kiro/steering."""
    return [{"archivo": path.name, "inclusion": meta.get("inclusion", ""), "uso": _first_sentence(meta.get("description", ""))}
            for path in sorted((ROOT / ".kiro" / "steering").glob("*.md")) for meta in [_frontmatter(path)]]


def hooks() -> list[dict]:
    """Hooks registrados en .kiro/hooks/*.json."""
    rows = []
    for path in sorted((ROOT / ".kiro" / "hooks").glob("*.json")):
        for hook in json.loads(path.read_text(encoding="utf-8")).get("hooks", []):
            rows.append({"archivo": path.name, "nombre": hook.get("name", ""), "disparador": hook.get("trigger", ""),
                         "matcher": hook.get("matcher") or "(todas)", "comando": hook.get("action", {}).get("command", "")})
    return rows


def tools() -> list[dict]:
    """Scripts de tools/: propósito, si recibe argumentos, si toca la base, si tiene prueba y si fija una corrida."""
    test_text = "\n".join(path.read_text(encoding="utf-8") for path in sorted((ROOT / "tests").glob("test_*.py")))
    rows = []
    for path in sorted((ROOT / "tools").glob("*.py")):
        source = path.read_text(encoding="utf-8")
        doc = ast.get_docstring(ast.parse(source)) or ""
        rows.append({
            "script": path.name, "uso": _first_sentence(doc.split("\n\n")[0]) or "(sin docstring)",
            "argumentos": "argparse" in source, "base": bool(DB_RE.search(source)),
            "prueba": path.stem in test_text, "corrida_fija": sorted(set(RUN_NAME_RE.findall(source.replace(doc, "") if doc else source)))[:2],
        })
    return rows


def _table(headers: tuple[str, ...], rows: list[list]) -> str:
    """Tabla markdown."""
    lines = ["| " + " | ".join(headers) + " |", "|" + "---|" * len(headers)]
    lines += ["| " + " | ".join(_cell(value) for value in row) + " |" for row in rows]
    return "\n".join(lines)


def _yes(value: bool) -> str:
    return "sí" if value else "no"


def render() -> str:
    """Documento completo del inventario."""
    phase_rows, agent_rows, tool_rows = phases(), agents(), tools()
    fixed = [row for row in tool_rows if row["corrida_fija"]]
    parts = [
        "# Inventario de la fábrica",
        "> Generado por `python -X utf8 tools/inventario_fabrica.py`. No se edita a mano: la prueba "
        "`tests/test_inventario_fabrica.py` falla si queda desactualizado.",
        f"Fases: {len(phase_rows)} · Agentes: {len(agent_rows)} · Skills: {len(skills())} · Steering: {len(steering())} · "
        f"Hooks: {len(hooks())} · Scripts en tools/: {len(tool_rows)} ({sum(r['prueba'] for r in tool_rows)} con prueba, "
        f"{len(fixed)} con una corrida o paquete escrito en el código).",
        "## Fases (`python orchestrator.py --fase <fase>`)",
        "Agente vacío = fase determinista (solo código). \"Base\" = se conecta a Oracle.",
        _table(("Fase", "Tipo", "Función", "Agentes", "Base", "Qué hace"),
               [[f"`{r['fase']}`", r["tipo"], f"`{r['funcion']}`", ", ".join(r["agentes"]) or "-", _yes(r["base"]), r["doc"]] for r in phase_rows]),
        "## Agentes de Kiro (`.kiro/agents/`)",
        "Se invocan con `kiro-cli chat --no-interactive --agent <nombre>` desde `factory/agent_runner.py`. No se comunican "
        "entre sí: cada uno lee y escribe archivos de `runs/<corrida>/` y Python valida la salida antes de la fase siguiente.",
        _table(("Agente", "Prompt", "Líneas", "Herramientas", "Hooks", "Descripción"),
               [[f"`{r['nombre']}`", f"`{r['prompt']}`", r["lineas_prompt"], r["herramientas"], r["hooks"] or "-", r["descripcion"]] for r in agent_rows]),
        "## Skills (`.kiro/skills/`)",
        "Las usa una persona en una sesión interactiva de Kiro; los agentes de la fábrica no las necesitan para su fase.",
        _table(("Skill", "Para qué", "Disparadores"), [[f"`{r['nombre']}`", r["uso"], r["disparadores"]] for r in skills()]),
        "## Steering (`.kiro/steering/`)",
        _table(("Archivo", "Inclusión", "Para qué"), [[f"`{r['archivo']}`", r["inclusion"], r["uso"]] for r in steering()]),
        "## Hooks registrados (`.kiro/hooks/*.json` y campo `hooks` de cada agente)",
        _table(("Archivo", "Hook", "Disparador", "Matcher", "Comando"),
               [[f"`{r['archivo']}`", r["nombre"], r["disparador"], r["matcher"], f"`{r['comando']}`"] for r in hooks()]),
        "## Herramientas (`tools/`)",
        "\"Corrida fija\" = el script nombra una corrida o un paquete concreto: candidato a recibirlo por argumento o a archivarse.",
        _table(("Script", "Argumentos", "Base", "Prueba", "Corrida fija", "Uso"),
               [[f"`{r['script']}`", _yes(r["argumentos"]), _yes(r["base"]), _yes(r["prueba"]), ", ".join(r["corrida_fija"]) or "-", r["uso"]]
                for r in tool_rows]),
    ]
    return "\n\n".join(parts) + "\n"


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--check", action="store_true", help="No escribe: falla si docs/INVENTARIO_FABRICA.md está desactualizado")
    args = parser.parse_args(argv)
    text = render()
    if args.check:
        current = TARGET.read_text(encoding="utf-8") if TARGET.exists() else ""
        if current != text:
            print(f"{TARGET.relative_to(ROOT)} desactualizado: ejecuta python -X utf8 tools/inventario_fabrica.py", file=sys.stderr)
            return 1
        print("Inventario al día")
        return 0
    TARGET.write_text(text, encoding="utf-8", newline="\n")
    print(f"-> {TARGET}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
