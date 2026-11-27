"""Pruebas del núcleo del pipeline con un agente simulado: reintentos, métricas, gates y caché.

El agente simulado reemplaza solo el lanzamiento del proceso (`_run_to_log`); todo lo demás
(limpieza del log, reintentos, retroalimentación, registro de invocaciones) corre de verdad.
"""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory import agent_runner  # noqa: E402
from factory.agent_runner import AgentCall, AgentError, run_with_validation  # noqa: E402
from factory.gates import approve_gate, is_gate_valid  # noqa: E402
from factory.metrics import agent_call_stats, measure_phase  # noqa: E402
from factory.step_cache import StepCache, digest_of  # noqa: E402

TOOL_LOG = "[tool] Read File\n[tool] status: Completed\n[tool] Write File\n"


class FakeAgent:
    """Reemplaza el proceso del CLI: cada invocación consume una respuesta (código de salida, texto de log, efecto)."""

    def __init__(self, *responses: tuple[int, str, str | None]) -> None:
        self.responses = list(responses)
        self.prompts: list[str] = []

    def __call__(self, command: list[str], call: AgentCall) -> int:
        code, log_text, written = self.responses.pop(0)
        self.prompts.append(command[-1])
        call.log_path.write_text(log_text, encoding="utf-8")
        if written is not None:
            (call.log_path.parent.parent / "salida.json").write_text(written, encoding="utf-8")
        return code


class AgentRunnerTests(unittest.TestCase):
    """Reintento con retroalimentación, fallos transitorios y registro de invocaciones."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        self.call = AgentCall("factory-test", "haz la tarea", self.run_dir / "logs" / "tarea.log")
        sleeper = mock.patch.object(agent_runner.time, "sleep")
        self.sleep = sleeper.start()
        self.addCleanup(sleeper.stop)

    def validate(self) -> list[str]:
        """Valida que salida.json exista y diga ok."""
        path = self.run_dir / "salida.json"
        if not path.exists() or json.loads(path.read_text(encoding="utf-8")).get("estado") != "ok":
            return ["salida.json debe tener estado ok"]
        return []

    def run_with(self, fake: FakeAgent) -> None:
        with mock.patch.object(agent_runner, "_run_to_log", fake):
            run_with_validation(self.call, self.validate)

    def test_valid_output_needs_one_call(self) -> None:
        fake = FakeAgent((0, TOOL_LOG, '{"estado": "ok"}'))
        self.run_with(fake)
        self.assertEqual(agent_call_stats(self.run_dir / "logs", 0), {"llamadas_agente": 1, "reintentos": 0})

    def test_invalid_output_retries_with_feedback(self) -> None:
        fake = FakeAgent((0, TOOL_LOG, '{"estado": "mal"}'), (0, TOOL_LOG, '{"estado": "ok"}'))
        self.run_with(fake)
        self.assertIn("salida.json debe tener estado ok", fake.prompts[1])
        self.assertEqual(agent_call_stats(self.run_dir / "logs", 0), {"llamadas_agente": 2, "reintentos": 1})

    def test_retry_asks_to_patch_the_existing_file(self) -> None:
        self.call = AgentCall("factory-test", "haz la tarea", self.run_dir / "logs" / "tarea.log", self.run_dir / "salida.json")
        fake = FakeAgent((0, TOOL_LOG, '{"estado": "mal"}'), (0, TOOL_LOG, '{"estado": "ok"}'))
        self.run_with(fake)
        self.assertNotIn("NO lo reescribas", fake.prompts[0])
        self.assertIn("NO lo reescribas", fake.prompts[1])
        self.assertIn(str(self.run_dir / "salida.json"), fake.prompts[1])

    def test_retry_does_not_ask_to_patch_when_the_file_is_missing(self) -> None:
        self.call = AgentCall("factory-test", "haz la tarea", self.run_dir / "logs" / "tarea.log", self.run_dir / "salida.json")
        fake = FakeAgent((0, TOOL_LOG, None), (0, TOOL_LOG, '{"estado": "ok"}'))
        self.run_with(fake)
        self.assertNotIn("NO lo reescribas", fake.prompts[1])

    def test_gives_up_after_configured_retries(self) -> None:
        bad = (0, TOOL_LOG, '{"estado": "mal"}')
        with self.assertRaises(AgentError):
            self.run_with(FakeAgent(bad, bad))

    def test_transient_network_failure_is_retried(self) -> None:
        fake = FakeAgent((1, "ServerConnectionResetError", None), (0, TOOL_LOG, '{"estado": "ok"}'))
        self.run_with(fake)
        entries = [json.loads(line) for line in (self.run_dir / "logs" / "calls.jsonl").read_text(encoding="utf-8").splitlines()]
        self.assertEqual([entry["resultado"] for entry in entries], ["transitorio", "ok"])

    def test_service_throttling_is_retried_with_a_growing_wait(self) -> None:
        throttled = (1, "Error: Auto is experiencing high traffic (code -32000): ModelThrottleError", None)
        fake = FakeAgent(throttled, throttled, (0, TOOL_LOG, '{"estado": "ok"}'))
        with mock.patch.object(agent_runner.time, "sleep") as sleep:
            self.run_with(fake)
        self.assertEqual([call.args[0] for call in sleep.call_args_list], [60, 120])
        entries = [json.loads(line) for line in (self.run_dir / "logs" / "calls.jsonl").read_text(encoding="utf-8").splitlines()]
        self.assertEqual([entry["resultado"] for entry in entries], ["transitorio", "transitorio", "ok"])

    def test_throttling_gives_up_after_the_transient_limit(self) -> None:
        throttled = (1, "ModelThrottleError", None)
        fake = FakeAgent(*[throttled] * (agent_runner.MAX_REINTENTOS_TRANSITORIOS + 1))
        with mock.patch.object(agent_runner.time, "sleep"), self.assertRaises(AgentError):
            self.run_with(fake)

    def test_expired_session_has_actionable_message(self) -> None:
        with self.assertRaisesRegex(AgentError, "kiro-cli login"):
            self.run_with(FakeAgent((1, "Not logged in", None)))

    def test_call_log_counts_tool_calls(self) -> None:
        self.run_with(FakeAgent((0, TOOL_LOG, '{"estado": "ok"}')))
        entry = json.loads((self.run_dir / "logs" / "calls.jsonl").read_text(encoding="utf-8").splitlines()[0])
        self.assertEqual(entry["llamadas_herramientas"], 2)

    def test_measure_phase_records_agent_stats(self) -> None:
        fake = FakeAgent((0, TOOL_LOG, '{"estado": "mal"}'), (0, TOOL_LOG, '{"estado": "ok"}'))
        measure_phase(self.run_dir, "extract", lambda: self.run_with(fake))
        record = json.loads((self.run_dir / "metrics.json").read_text(encoding="utf-8"))[0]
        self.assertEqual((record["estado"], record["llamadas_agente"], record["reintentos"]), ("ok", 2, 1))


class GateAndCacheTests(unittest.TestCase):
    """Un gate deja de ser vigente si cambia el artefacto; la caché depende de las entradas."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)

    def test_gate_is_invalidated_by_changes(self) -> None:
        (self.run_dir / "rules.json").write_text("[]", encoding="utf-8")
        approve_gate(self.run_dir, "gate1", "tester")
        self.assertTrue(is_gate_valid(self.run_dir, "gate1"))
        (self.run_dir / "rules.json").write_text('[{"id": "R-1"}]', encoding="utf-8")
        self.assertFalse(is_gate_valid(self.run_dir, "gate1"))

    def test_gate_requires_the_artifact(self) -> None:
        with self.assertRaises(FileNotFoundError):
            approve_gate(self.run_dir, "gate2", "tester")

    def test_cache_hits_only_with_same_inputs_and_outputs(self) -> None:
        output = self.run_dir / "out.txt"
        output.write_text("x", encoding="utf-8")
        cache = StepCache(self.run_dir / ".cache.json")
        digest = digest_of("brief v1")
        cache.record("paso", digest)
        self.assertTrue(cache.is_fresh("paso", digest, [output]))
        self.assertFalse(cache.is_fresh("paso", digest_of("brief v2"), [output]))
        output.unlink()
        self.assertFalse(cache.is_fresh("paso", digest, [output]))

    def test_disabled_cache_never_hits(self) -> None:
        cache = StepCache(self.run_dir / ".cache.json", enabled=False)
        cache.record("paso", "d")
        self.assertFalse(cache.is_fresh("paso", "d", []))


if __name__ == "__main__":
    unittest.main()
