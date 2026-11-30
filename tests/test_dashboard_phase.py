"""Pruebas de resiliencia del tablero: sin corridas, con una corrida dañada y sin parámetros de corrida."""
import contextlib
import io
import json
import re
import tempfile
import unittest
from pathlib import Path
from unittest import mock

import orchestrator
from factory import dashboard_phase
from factory.dashboard_phase import DASHBOARD_FILE, build_dashboard, build_payload


def embedded_data(html: str) -> dict:
    """Datos JSON que el tablero embebe para su JavaScript."""
    match = re.search(r'<script id="data" type="application/json">(.*?)</script>', html, re.S)
    return json.loads(match.group(1).replace("<\\/", "</"))


def make_run(root: Path, name: str, rules_text: str = "{}") -> Path:
    run = root / name
    run.mkdir(parents=True)
    (run / "rules.json").write_text(rules_text, encoding="utf-8")
    return run


def fake_payload(run_dir: Path) -> dict:
    """Payload mínimo de una corrida legible; evita reconstruir una corrida completa."""
    return {"nombre": run_dir.name, "preguntas": [], "metricas": {}, "respuestas": {}, "objetos": [], "detalle": {}}


class TestPayload(unittest.TestCase):
    def setUp(self) -> None:
        self.folder = tempfile.TemporaryDirectory()
        self.addCleanup(self.folder.cleanup)
        self.root = Path(self.folder.name) / "runs"

    def test_given_missing_runs_folder_when_building_then_no_runs(self) -> None:
        payload = build_payload(self.root)
        self.assertEqual((payload["corridas"], payload["corridas_con_error"]), ([], []))

    def test_given_empty_runs_folder_when_building_dashboard_then_valid_html_without_runs(self) -> None:
        self.root.mkdir()
        target = build_dashboard(self.root)
        self.assertEqual(target, self.root / DASHBOARD_FILE)
        data = embedded_data(target.read_text(encoding="utf-8"))
        self.assertEqual((data["corridas"], data["corridas_con_error"]), ([], []))

    def test_given_missing_runs_folder_when_building_dashboard_then_creates_it(self) -> None:
        target = build_dashboard(self.root)
        self.assertTrue(target.is_file())

    def test_given_one_unreadable_run_when_building_then_others_are_kept(self) -> None:
        make_run(self.root, "AAA__GOOD")
        make_run(self.root, "BBB__BAD")
        make_run(self.root, "CCC__GOOD")

        def build(run_dir: Path) -> dict:
            if run_dir.name == "BBB__BAD":
                raise ValueError("JSON invalido")
            return fake_payload(run_dir)

        with mock.patch.object(dashboard_phase, "build_run_payload", side_effect=build):
            payload = build_payload(self.root)
        self.assertEqual([run["nombre"] for run in payload["corridas"]], ["AAA__GOOD", "CCC__GOOD"])
        self.assertEqual([item["nombre"] for item in payload["corridas_con_error"]], ["BBB__BAD"])
        self.assertIn("ValueError", payload["corridas_con_error"][0]["error"])

    def test_given_corrupt_json_in_a_real_run_when_building_then_reported_not_raised(self) -> None:
        make_run(self.root, "AAA__BAD", rules_text="{no es json")
        payload = build_payload(self.root)
        self.assertEqual(payload["corridas"], [])
        self.assertEqual([item["nombre"] for item in payload["corridas_con_error"]], ["AAA__BAD"])

    def test_given_unreadable_run_when_building_dashboard_then_html_lists_it_and_stdout_reports_it(self) -> None:
        make_run(self.root, "AAA__GOOD")
        make_run(self.root, "BBB__BAD")

        def build(run_dir: Path) -> dict:
            if run_dir.name == "BBB__BAD":
                raise KeyError("campo")
            return fake_payload(run_dir)

        out = io.StringIO()
        with mock.patch.object(dashboard_phase, "build_run_payload", side_effect=build), contextlib.redirect_stdout(out):
            target = build_dashboard(self.root)
        data = embedded_data(target.read_text(encoding="utf-8"))
        self.assertEqual([run["nombre"] for run in data["corridas"]], ["AAA__GOOD"])
        self.assertEqual(data["corridas_con_error"][0]["nombre"], "BBB__BAD")
        self.assertIn("BBB__BAD", out.getvalue())
        self.assertTrue((self.root / "AAA__GOOD" / "preguntas_negocio.json").is_file())
        self.assertFalse((self.root / "BBB__BAD" / "preguntas_negocio.json").exists())

    def test_given_error_text_with_script_tag_when_rendering_then_cannot_close_the_script(self) -> None:
        make_run(self.root, "AAA__BAD")
        with mock.patch.object(dashboard_phase, "build_run_payload", side_effect=ValueError("</script><b>x")):
            html = build_dashboard(self.root).read_text(encoding="utf-8")
        self.assertEqual(html.count("</script>"), 2)  # el bloque de datos y el de código; el texto del error no agrega otro

    def test_given_unexpected_error_type_when_building_then_not_hidden(self) -> None:
        make_run(self.root, "AAA__BUG")
        with mock.patch.object(dashboard_phase, "build_run_payload", side_effect=RuntimeError("bug propio")):
            with self.assertRaises(RuntimeError):
                build_payload(self.root)


class TestCommandLine(unittest.TestCase):
    def test_given_dashboard_phase_without_run_arguments_when_parsing_then_accepted(self) -> None:
        args = orchestrator.parse_args(["--fase", "tablero"])
        self.assertEqual((args.fase, args.forma, args.paquete), ("tablero", None, None))

    def test_given_other_phase_without_run_arguments_when_parsing_then_rejected(self) -> None:
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            orchestrator.parse_args(["--fase", "verify"])

    def test_given_dashboard_phase_with_partial_arguments_when_parsing_then_rejected(self) -> None:
        with contextlib.redirect_stderr(io.StringIO()), self.assertRaises(SystemExit):
            orchestrator.parse_args(["--fase", "tablero", "--forma", "X"])

    def test_given_dashboard_phase_without_run_arguments_when_running_then_builds_for_all_runs(self) -> None:
        with mock.patch.object(orchestrator, "run_dashboard_all", return_value=Path("runs/TABLERO.html")) as build, \
                contextlib.redirect_stdout(io.StringIO()):
            self.assertEqual(orchestrator.main(["--fase", "tablero"]), 0)
        build.assert_called_once_with()


if __name__ == "__main__":
    unittest.main()
