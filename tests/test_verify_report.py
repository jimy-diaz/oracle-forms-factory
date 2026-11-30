"""Pruebas del reporte de verify: sección "No verificable", ediciones manuales y separación de avisos del diccionario."""
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from factory.config import RunParams
from factory.db_check import NOT_VERIFIABLE
from factory.verify_phase import _check_database, _manual_edit_notes, _render_report

DESIGN = {"procedimientos": [{"nombre": "PRC_A"}]}


class VerifyReportTests(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("AC",), paquete="PKG_X")

    def test_given_unverifiable_items_when_rendering_then_section_row_and_not_counted_as_findings(self) -> None:
        text = _render_report(self.params, DESIGN, {"Estructura": []}, [], ["B: algo", "A: otro", "A: otro"], [])
        self.assertIn("Hallazgos: 0.", text)
        self.assertIn("| No verificable | 2 | NO VERIFICADO", text)
        section = text.split("## No verificable")[1]
        self.assertIn("no cuenta como aprobado", section)
        self.assertEqual(section.count("- A: otro"), 1)
        self.assertLess(section.index("- A: otro"), section.index("- B: algo"))

    def test_given_nothing_unverifiable_when_rendering_then_no_section_and_no_row(self) -> None:
        text = _render_report(self.params, DESIGN, {"Estructura": []}, [], [], [])
        self.assertNotIn("No verificable", text)

    def test_given_default_arguments_when_rendering_then_old_calls_still_work(self) -> None:
        self.assertIn("Hallazgos: 1.", _render_report(self.params, DESIGN, {"Estructura": ["x"]}, []))

    def test_given_manual_notes_when_rendering_then_section_does_not_block(self) -> None:
        text = _render_report(self.params, DESIGN, {"Estructura": []}, [], [], ["PKG_X.pkb tiene correcciones hechas a mano"])
        self.assertIn("## Ediciones manuales (no bloquean)", text)
        self.assertIn("Hallazgos: 0.", text)

    def test_given_dictionary_with_unknown_package_call_when_checking_then_goes_to_unverifiable_not_errors(self) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps({"tablas": {}, "rutinas": {}}), encoding="utf-8")
        errors, warnings, unverifiable = _check_database(self.params, "BEGIN PKG_AJENO.PRC_X(1); END;")
        self.assertEqual((errors, warnings), ([], []))
        self.assertEqual(len(unverifiable), 1)
        self.assertFalse(unverifiable[0].startswith(NOT_VERIFIABLE))
        self.assertIn("PKG_AJENO.PRC_X", unverifiable[0])

    def test_given_call_to_own_package_when_checking_then_not_reported(self) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps({"tablas": {}, "rutinas": {}}), encoding="utf-8")
        self.assertEqual(_check_database(self.params, "BEGIN PKG_X.PRC_A(1); END;")[2], [])

    def test_given_missing_dictionary_when_checking_then_warning_and_no_errors(self) -> None:
        errors, warnings, unverifiable = _check_database(self.params, "BEGIN NULL; END;")
        self.assertIsNone(errors)
        self.assertIn("NO verificada", warnings[0])
        self.assertEqual(unverifiable, [])

    def test_given_edited_body_when_building_notes_then_mentions_diff_and_design(self) -> None:
        report = {"archivos": ["PKG_X.pkb"], "diff": Path("output/correcciones_manuales.diff"), "agregadas": 4, "quitadas": 2, "spec_sin_registro": False}
        with mock.patch("factory.verify_phase.manual_edit_report", return_value=report):
            notes, unverifiable = _manual_edit_notes(self.params)
        self.assertIn("4 líneas agregadas y 2 quitadas", notes[0])
        self.assertIn("correcciones_manuales.diff", notes[-1])
        self.assertIn("generate", notes[-1])
        self.assertEqual(unverifiable, [])

    def test_given_no_generation_record_when_building_notes_then_spec_is_unverifiable(self) -> None:
        report = {"archivos": [], "diff": None, "agregadas": 0, "quitadas": 0, "spec_sin_registro": True}
        with mock.patch("factory.verify_phase.manual_edit_report", return_value=report):
            notes, unverifiable = _manual_edit_notes(self.params)
        self.assertEqual(notes, [])
        self.assertIn(".pks", unverifiable[0])


if __name__ == "__main__":
    unittest.main()
