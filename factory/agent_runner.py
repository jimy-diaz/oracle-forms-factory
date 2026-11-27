"""Ejecuta agentes de Kiro CLI en modo no interactivo y valida su salida."""
import re
import subprocess
import sys
import time
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path

from factory.config import AGENT_TIMEOUT_SECONDS, FACTORY_ROOT, MAX_REINTENTOS_AGENTE
from factory.metrics import record_agent_call

ANSI_RE = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
TRUSTED_TOOLS = "fs_read,fs_write,grep,glob"
TRANSIENT_MARKERS = ("ServerConnectionResetError", "ModelThrottleError")
NOT_LOGGED_IN_MARKER = "Not logged in"
MAX_REINTENTOS_TRANSITORIOS = 3
# Espera antes de reintentar un fallo transitorio: crece con cada intento (la limitación del servicio dura minutos, no segundos).
ESPERA_TRANSITORIO_SEGUNDOS = 60


class AgentError(Exception):
    """El agente falló o produjo una salida inválida."""


class TransientAgentError(AgentError):
    """Fallo de red del CLI que se resuelve reintentando."""


@dataclass(frozen=True)
class AgentCall:
    """Datos de una invocación a un agente.

    Attributes:
        agent: nombre del agente local (.kiro/agents/<agent>.json).
        prompt: instrucción corta que apunta a los archivos de la fase.
        log_path: archivo donde se guarda la salida del CLI.
        target: archivo que el agente escribe; si se indica, el reintento le pide corregirlo en el sitio y no reescribirlo.
    """

    agent: str
    prompt: str
    log_path: Path
    target: Path | None = None


def run_cli(call: AgentCall) -> None:
    """Invoca kiro-cli chat --no-interactive, guarda la salida en el log y registra la invocación en calls.jsonl.

    Raises:
        AgentError: si el CLI termina con error o excede el tiempo máximo.
    """
    started = time.monotonic()
    result = "ok"
    try:
        _execute_cli(call)
    except TransientAgentError:
        result = "transitorio"
        raise
    except AgentError:
        result = "error"
        raise
    finally:
        record_agent_call(call.log_path, call.agent, time.monotonic() - started, result)


def _execute_cli(call: AgentCall) -> None:
    """Lanza el CLI, limpia el log y traduce el código de salida en errores.

    Raises:
        AgentError: si el CLI termina con error o excede el tiempo máximo.
    """
    command = [
        "kiro-cli", "chat", "--no-interactive", "--agent", call.agent,
        f"--trust-tools={TRUSTED_TOOLS}", "--wrap", "never", call.prompt,
    ]
    call.log_path.parent.mkdir(parents=True, exist_ok=True)
    returncode = _run_to_log(command, call)
    output = call.log_path.read_bytes().decode("utf-8", errors="replace")
    call.log_path.write_text(ANSI_RE.sub("", output), encoding="utf-8")
    if returncode != 0 and any(marker in output for marker in TRANSIENT_MARKERS):
        raise TransientAgentError(f"{call.agent}: servicio o conexión interrumpidos; ver {call.log_path.name}")
    if returncode != 0:
        reason = "sesión de Kiro CLI vencida (ejecuta kiro-cli login)" if NOT_LOGGED_IN_MARKER in output else f"código {returncode}"
        raise AgentError(f"{call.agent} falló: {reason}; ver {call.log_path.name}")


def run_with_validation(call: AgentCall, validate: Callable[[], list[str]]) -> None:
    """Ejecuta el agente y reintenta con retroalimentación si la validación falla.

    Args:
        call: invocación del agente.
        validate: función que devuelve la lista de errores de la salida producida.
    Raises:
        AgentError: si tras los reintentos la salida sigue siendo inválida.
    """
    prompt = call.prompt
    errors: list[str] = []
    for _ in range(MAX_REINTENTOS_AGENTE + 1):
        _run_cli_resilient(AgentCall(call.agent, prompt, call.log_path, call.target))
        errors = validate()
        if not errors:
            return
        prompt = _retry_prompt(call, errors)
    raise AgentError("Salida inválida tras reintentos:\n" + "\n".join(errors[:30]))


def _retry_prompt(call: AgentCall, errors: list[str]) -> str:
    """Prompt del reintento: errores a corregir y, si el archivo existe, la orden de editarlo en el sitio."""
    feedback = "\n".join(f"- {error}" for error in errors[:30])
    patch = ""
    if call.target is not None and call.target.exists():
        patch = (
            f"\nEl archivo {call.target} ya contiene tu salida anterior. NO lo reescribas completo: "
            "edítalo y corrige solo lo señalado (reemplaza o agrega únicamente esos elementos) y deja el resto igual. "
            "Si el archivo está vacío o truncado, reescríbelo completo."
        )
    return f"{call.prompt}\n\nTu salida anterior tuvo estos errores, corrígela:\n{feedback}{patch}"


def _run_cli_resilient(call: AgentCall) -> None:
    """Ejecuta el CLI reintentando los fallos transitorios (red del CLI y limitación del servicio) con espera creciente."""
    for attempt in range(MAX_REINTENTOS_TRANSITORIOS + 1):
        try:
            run_cli(call)
            return
        except TransientAgentError:
            if attempt == MAX_REINTENTOS_TRANSITORIOS:
                raise
            time.sleep(ESPERA_TRANSITORIO_SEGUNDOS * (attempt + 1))


def _run_to_log(command: list[str], call: AgentCall) -> int:
    """Ejecuta el CLI escribiendo su salida en el log mientras corre; mata el árbol de procesos si excede el tiempo.

    Returns:
        Código de salida del proceso.
    Raises:
        AgentError: si excede AGENT_TIMEOUT_SECONDS.
    """
    with call.log_path.open("wb") as log:
        process = subprocess.Popen(command, cwd=FACTORY_ROOT, stdout=log, stderr=subprocess.STDOUT)
        try:
            return process.wait(timeout=AGENT_TIMEOUT_SECONDS)
        except subprocess.TimeoutExpired as error:
            _kill_process_tree(process)
            raise AgentError(f"{call.agent} excedió {AGENT_TIMEOUT_SECONDS}s; ver {call.log_path.name}") from error


def _kill_process_tree(process: subprocess.Popen) -> None:
    """Termina el proceso y sus hijos (en Windows subprocess.kill() deja huérfanos a los nietos)."""
    if sys.platform == "win32":
        subprocess.run(["taskkill", "/PID", str(process.pid), "/T", "/F"], capture_output=True, check=False)
    else:
        process.kill()
    process.wait()
