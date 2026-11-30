"""Pruebas de la protección de correcciones manuales de output/ frente a un nuevo generate."""
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import RunParams  # noqa: E402
from factory.generate_guard import (  # noqa: E402
    DIFF_FILE, RECORD_FILE, assembled_body, guard_manual_edits, manual_edit_report, manual_edits, record_generated, section_numbers, write_diff,
)
from factory.generate_phase import _assemble_body  # noqa: E402


class GenerateGuardTests(unittest.TestCase):
    """Detección de ediciones manuales con y sin registro de la última generación."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")
        self.out = self.run_dir / "output"
        (self.out / "parts").mkdir(parents=True)
        for number, text in ((1, "  PROCEDURE PRC_A IS BEGIN NULL; END PRC_A;\n"), (2, "  PROCEDURE PRC_B IS BEGIN NULL; END PRC_B;\n")):
            (self.out / "parts" / f"sec_{number}.sql").write_text(text, encoding="utf-8")
        (self.out / "PKG_X.pks").write_text("CREATE OR REPLACE PACKAGE ADMSISA.PKG_X AS\nEND PKG_X;\n/\n", encoding="utf-8")
        _assemble_body(self.params, [1, 2])

    def edit_body(self) -> None:
        body = self.out / "PKG_X.pkb"
        body.write_text(body.read_text(encoding="utf-8").replace("PRC_B IS BEGIN NULL;", "PRC_B IS BEGIN V := 1;"), encoding="utf-8")

    def test_the_guard_assembly_matches_what_generate_writes(self) -> None:
        self.assertEqual((self.out / "PKG_X.pkb").read_text(encoding="utf-8"), assembled_body(self.params, [1, 2]))

    def test_sections_are_found_in_numeric_order(self) -> None:
        (self.out / "parts" / "sec_10.sql").write_text("x", encoding="utf-8")
        self.assertEqual(section_numbers(self.params), [1, 2, 10])

    def test_no_edits_without_record_when_the_body_is_what_the_parts_give(self) -> None:
        self.assertEqual(manual_edits(self.params), [])

    def test_edit_is_detected_without_record_by_comparing_with_the_parts(self) -> None:
        self.edit_body()
        self.assertEqual(manual_edits(self.params), ["PKG_X.pkb"])

    def test_with_record_an_untouched_output_has_no_edits(self) -> None:
        record_generated(self.params)
        self.assertEqual(manual_edits(self.params), [])

    def test_with_record_edits_to_the_body_and_the_spec_are_both_detected(self) -> None:
        record_generated(self.params)
        self.edit_body()
        (self.out / "PKG_X.pks").write_text("CREATE OR REPLACE PACKAGE ADMSISA.PKG_X AS\n-- manual\nEND PKG_X;\n/\n", encoding="utf-8")
        self.assertEqual(sorted(manual_edits(self.params)), ["PKG_X.pkb", "PKG_X.pks"])

    def test_without_parts_or_record_nothing_can_be_known(self) -> None:
        for part in (self.out / "parts").glob("*.sql"):
            part.unlink()
        self.edit_body()
        self.assertEqual(manual_edits(self.params), [])

    def test_a_fresh_package_with_no_output_has_no_edits(self) -> None:
        for path in self.out.rglob("*"):
            if path.is_file():
                path.unlink()
        self.assertEqual(manual_edits(self.params), [])

    def test_the_diff_shows_only_the_manual_change(self) -> None:
        self.edit_body()
        diff = write_diff(self.params).read_text(encoding="utf-8")
        self.assertIn("-  PROCEDURE PRC_B IS BEGIN NULL; END PRC_B;", diff)
        self.assertIn("+  PROCEDURE PRC_B IS BEGIN V := 1; END PRC_B;", diff)
        changed = [line for line in diff.splitlines() if line[:1] in "+-" and line[:3] not in ("+++", "---")]
        self.assertEqual(len(changed), 2)

    def test_guard_refuses_to_overwrite_manual_edits_by_default(self) -> None:
        self.edit_body()
        with self.assertRaisesRegex(ValueError, "correcciones hechas a mano"):
            guard_manual_edits(self.params)
        self.assertTrue((self.out / DIFF_FILE).exists())
        self.assertEqual([p.name for p in self.out.glob("respaldo_manual_*")], [])

    def test_guard_with_confirmation_backs_up_the_edited_files(self) -> None:
        self.edit_body()
        confirmed = RunParams(forma="F", alcance=("F1",), paquete="PKG_X", sobrescribir_manual=True)
        with mock.patch("builtins.print"):
            guard_manual_edits(confirmed)
        backups = list(self.out.glob("respaldo_manual_*"))
        self.assertEqual(len(backups), 1)
        self.assertIn("V := 1", (backups[0] / "PKG_X.pkb").read_text(encoding="utf-8"))

    def test_guard_does_nothing_without_edits(self) -> None:
        guard_manual_edits(self.params)
        self.assertEqual([p.name for p in self.out.glob("respaldo_manual_*")], [])

    def test_the_record_is_written_with_both_hashes(self) -> None:
        import json

        record = json.loads(record_generated(self.params).read_text(encoding="utf-8"))
        self.assertEqual(set(record), {"fecha_utc", "pks_sha256", "pkb_sha256"})
        self.assertEqual(record_generated(self.params).name, RECORD_FILE)


    def test_report_without_edits_has_no_files_and_no_diff(self) -> None:
        record_generated(self.params)
        report = manual_edit_report(self.params)
        self.assertEqual((report["archivos"], report["diff"], report["agregadas"], report["quitadas"]), ([], None, 0, 0))
        self.assertFalse(report["spec_sin_registro"])

    def test_report_with_edited_body_counts_changed_lines_and_writes_the_diff(self) -> None:
        record_generated(self.params)
        self.edit_body()
        report = manual_edit_report(self.params)
        self.assertEqual(report["archivos"], ["PKG_X.pkb"])
        self.assertEqual(report["diff"], self.out / DIFF_FILE)
        self.assertEqual((report["agregadas"], report["quitadas"]), (1, 1))
        self.assertTrue(report["diff"].is_file())

    def test_report_without_record_flags_that_the_spec_cannot_be_checked(self) -> None:
        (self.out / RECORD_FILE).unlink(missing_ok=True)
        self.assertTrue(manual_edit_report(self.params)["spec_sin_registro"])

if __name__ == "__main__":
    unittest.main()
