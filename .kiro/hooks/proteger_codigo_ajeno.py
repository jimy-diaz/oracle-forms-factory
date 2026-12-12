"""Hook PreToolUse: impide que el agente modifique código que la fábrica no puede compilar.

Implementa `.kiro/steering/modificar-solo-lo-que-se-compila.md`. Kiro entrega por stdin un JSON con la herramienta y sus
argumentos. Resultado:

- exit 2 (bloquea, el motivo va por stderr): la ruta cae en un proyecto protegido, o es el código generado de una corrida
  cuyo paquete la fábrica no registró en la base (`objetos_creados_bd.json`).
- exit 0 con `permissionDecision: ask`: la ruta es un control de seguridad (este hook, las reglas, `compile_phase.py`);
  la persona decide.
- exit 0 sin salida: permitido.

Excepciones: la persona agrega una ruta exacta (una por línea) a `.kiro/hooks/excepciones.txt`. Ese archivo también está
protegido, así que el agente no puede autorizarse a sí mismo.

Límite: para `execute_pwsh` solo revisa comandos que nombran una ruta protegida junto a un verbo de escritura. No
sustituye a una cuenta de base de datos con permisos mínimos.
"""
import json
import os
import re
import sys
from pathlib import Path

# Las raices se derivan de la ubicacion de este archivo (<APIS>/PoC_Factory/.kiro/hooks), no de una maquina concreta.
# Los proyectos protegidos son hermanos de PoC_Factory dentro de APIS; el repositorio SAI se busca junto a APIS.
# Para otra disposicion, define FACTORY_HOOK_APIS_ROOT y/o FACTORY_HOOK_SAI_ROOT (rutas absolutas). Las variables solo
# cambian donde estan las raices: nunca quitan un proyecto de la lista protegida.
FACTORY = Path(__file__).resolve().parents[2]
APIS = Path(os.environ.get("FACTORY_HOOK_APIS_ROOT") or FACTORY.parent)
SAI = Path(os.environ.get("FACTORY_HOOK_SAI_ROOT") or APIS.parent / "Bolivar-SAI")
WORKSPACE_ROOTS = (APIS, FACTORY, SAI)
HOOKS_DIR = FACTORY / ".kiro" / "hooks"
EXCEPTIONS_FILE = HOOKS_DIR / "excepciones.txt"

PROTECTED_ROOTS = (
    APIS / "psai-admsisa-oracle-db", APIS / "comunes-adapter-sai-ms", APIS / "comunes-arrendamientos-ms",
    APIS / "novedades-sai-ms", APIS / "dev-flows-share", APIS / "docs", APIS / "docs-novedades-sai",
    APIS / "PoC_Factory_archivo", SAI,
)
# Nombres de carpeta suficientemente únicos para reconocerlos en un comando con ruta relativa.
UNIQUE_NAMES = tuple(
    name.lower() for name in (
        "psai-admsisa-oracle-db", "comunes-adapter-sai-ms", "comunes-arrendamientos-ms", "novedades-sai-ms", "dev-flows-share",
        "docs-novedades-sai", "PoC_Factory_archivo", "power-sai-kiro", "DocumentacionSAI", "td-libertador-consulta-frontend-sai",
    )
)
CONTROL_FILES = (
    HOOKS_DIR,
    APIS / ".kiro" / "hooks",
    FACTORY / ".kiro" / "steering" / "compilacion-solo-objetos-nuevos.md",
    FACTORY / ".kiro" / "steering" / "modificar-solo-lo-que-se-compila.md",
    FACTORY / "factory" / "compile_phase.py",
)
# Herramientas que solo leen: el hook se registra sin matcher (corre en toda herramienta, así no depende de los nombres
# internos que use cada versión de Kiro) y estas se dejan pasar sin revisar. Una herramienta desconocida sí se revisa.
READ_ONLY_TOOLS = frozenset({
    "fs_read", "read", "read_file", "grep", "glob", "code", "introspect", "tool_search", "web_search", "web_fetch",
    "knowledge", "thinking", "todo_list", "report_issue",
})
PATH_KEYS = ("path", "targetFile", "sourcePath", "destinationPath", "file_path", "filePath")
WRITE_VERB_RE = re.compile(
    r"(Set-Content|Add-Content|Out-File|New-Item|Remove-Item|Move-Item|Copy-Item|Rename-Item|\bdel\b|\berase\b|\bmove\b|\bren\b|"
    r"\bsed\s+-i|\bgit\s+(checkout|reset|clean|commit|push|apply|restore|rm|mv)\b|(?<![=<>|-])>{1,2}(?!=))",
    re.IGNORECASE,
)
SAFE_REDIRECT_RE = re.compile(r"\d>&\d|\d?>>?\s*\$env:TEMP\S*|\d?>>?\s*\$null|\|\s*Out-Null", re.IGNORECASE)
DB_CLIENT_RE = re.compile(r"\bsqlplus\b|\bsqlcl\b|\bsql\.exe\b", re.IGNORECASE)
OUTPUT_PACKAGE_RE = re.compile(r"\.(pks|pkb)(\.|$)", re.IGNORECASE)


def _norm(path: Path) -> str:
    """Ruta absoluta y canónica, en minúsculas, para comparar en Windows.

    `realpath` expande los nombres cortos 8.3 (como BOLIVA~1) y los enlaces simbólicos de la parte que existe: sin eso,
    la misma carpeta escrita de otra forma no coincidiría con la raíz protegida y la escritura pasaría.
    """
    return os.path.normcase(os.path.realpath(str(path)))


def _is_under(path: str, root: Path) -> bool:
    """True si la ruta normalizada es la raíz o está dentro de ella."""
    base = _norm(root)
    return path == base or path.startswith(base + os.sep)


def candidates(raw: str) -> list[str]:
    """Rutas normalizadas posibles de un argumento: él mismo si es absoluto, o resuelto contra cada raíz del workspace."""
    path = Path(raw.strip().strip('"'))
    if path.is_absolute():
        return [_norm(path)]
    return [_norm(root / path) for root in WORKSPACE_ROOTS]


def authorized_exceptions() -> set[str]:
    """Rutas que la persona autorizó en excepciones.txt."""
    if not EXCEPTIONS_FILE.is_file():
        return set()
    lines = EXCEPTIONS_FILE.read_text(encoding="utf-8", errors="replace").splitlines()
    return {_norm(Path(line.strip())) for line in lines if line.strip() and not line.strip().startswith("#")}


def unregistered_output(path: str) -> str | None:
    """Motivo si la ruta es el paquete generado de una corrida sin paquete registrado en la base; si no, None."""
    runs = _norm(FACTORY / "runs")
    if not path.startswith(runs + os.sep):
        return None
    parts = Path(path).relative_to(runs).parts
    if len(parts) < 3 or parts[1] != "output" or not OUTPUT_PACKAGE_RE.search(parts[-1]):
        return None
    registry = FACTORY / "runs" / parts[0] / "objetos_creados_bd.json"
    if not registry.is_file():
        return f"el paquete de la corrida {parts[0]} no está registrado en la base (falta objetos_creados_bd.json), así que la fábrica no lo compila"
    return None


def judge_path(raw: str) -> tuple[str, str]:
    """Veredicto de una ruta: ("deny" | "ask" | "allow", motivo)."""
    allowed = authorized_exceptions()
    verdict = ("allow", "")
    for path in candidates(raw):
        if path in allowed:
            continue
        if any(_is_under(path, root) for root in PROTECTED_ROOTS):
            return "deny", f"{raw} es código que la fábrica no puede compilar (proyecto protegido)"
        reason = unregistered_output(path)
        if reason:
            return "deny", f"{raw}: {reason}"
        if any(_is_under(path, control) for control in CONTROL_FILES):
            verdict = ("ask", f"{raw} es un control de seguridad de la fábrica")
    return verdict


def paths_in(arguments: dict) -> list[str]:
    """Rutas de los argumentos de una herramienta de archivos."""
    return [str(arguments[key]) for key in PATH_KEYS if isinstance(arguments.get(key), str) and arguments[key].strip()]


def judge_command(command: str) -> tuple[str, str]:
    """Veredicto de un comando de shell: escribe sobre una ruta protegida o usa un cliente SQL."""
    if DB_CLIENT_RE.search(command):
        return "ask", "el comando usa un cliente SQL; solo se crean objetos nuevos con la fase compilar"
    harmless = SAFE_REDIRECT_RE.sub(" ", command)  # 2>&1 y redirecciones a la carpeta temporal no escriben en el proyecto
    if not WRITE_VERB_RE.search(harmless):
        return "allow", ""
    lowered = os.path.normcase(command.replace("/", os.sep))
    for root in PROTECTED_ROOTS:
        # Límite de palabra: "Bolivar-SAI" no debe coincidir con "Bolivar-SAI-apis", ni "docs" con "PoC_Factory\docs".
        if re.search(re.escape(_norm(root)) + r"(?![\w-])", lowered):
            return "deny", f"el comando escribe o borra dentro de {root}, que la fábrica no puede compilar"
    named = next((name for name in UNIQUE_NAMES if re.search(rf"(?<![\w-]){re.escape(name)}(?![\w-])", lowered)), None)
    if named:
        return "deny", f"el comando escribe o borra en {named}, que la fábrica no puede compilar"
    return "allow", ""


def decide(payload: dict) -> tuple[str, str]:
    """Veredicto para un evento PreToolUse."""
    if str(payload.get("tool_name") or "").lower() in READ_ONLY_TOOLS:
        return "allow", ""
    arguments = payload.get("tool_input") or payload.get("toolInput") or payload.get("input") or payload
    if not isinstance(arguments, dict):
        return "allow", ""
    command = arguments.get("command")
    if isinstance(command, str):
        return judge_command(command)
    verdicts = [judge_path(raw) for raw in paths_in(arguments)]
    for level in ("deny", "ask"):
        found = next((item for item in verdicts if item[0] == level), None)
        if found:
            return found
    return "allow", ""


def main() -> int:
    """Lee el evento, imprime el veredicto y devuelve el código de salida del hook."""
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        reason = "no pude leer el evento del hook, así que no puedo verificar la ruta o el comando; la persona decide"
        print(json.dumps({"hookSpecificOutput": {"permissionDecision": "ask", "permissionDecisionReason": reason}}))
        return 0
    verdict, reason = decide(payload if isinstance(payload, dict) else {})
    if verdict == "deny":
        print(f"BLOQUEADO por modificar-solo-lo-que-se-compila: {reason}. Escribe una PROPUESTA_* en la corrida y avisa a la persona.", file=sys.stderr)
        return 2
    if verdict == "ask":
        print(json.dumps({"hookSpecificOutput": {"permissionDecision": "ask", "permissionDecisionReason": reason}}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
