"""Pruebas de la fase hojas: el .xlsx con las pestañas Resumen y Completo."""
import json
import sys
import tempfile
import unittest
from datetime import date
from pathlib import Path
from unittest import mock

from openpyxl import load_workbook

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory import sheets_export  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.sheets_export import export_path, run_sheets_export  # noqa: E402
from tests.test_sheets_views import make_rule  # noqa: E402


class SheetsExportTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.run_dir = Path(self.tmp.name) / "FORMA__PKG_X"
        self.run_dir.mkdir()
        self.params = RunParams(forma="FORMA", alcance=("F1",), paquete="PKG_X")
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)

    def _write_rules(self, rules: list[dict]) -> None:
        (self.run_dir / "rules.json").write_text(json.dumps(rules), encoding="utf-8")

    def test_writes_a_workbook_with_both_sheets_and_the_right_counts(self) -> None:
        self._write_rules([make_rule("RN-001", 1), make_rule("RN-002", 2, aplica_a_paquete=False, id="R-002")])
        target = run_sheets_export(self.params)
        workbook = load_workbook(target)
        self.assertEqual(workbook.sheetnames, ["Resumen", "Completo"])
        self.assertEqual(workbook["Resumen"].max_row, 2)
        self.assertEqual(workbook["Completo"].max_row, 3)

    def test_file_is_named_with_package_and_date_inside_the_run(self) -> None:
        path = export_path(self.params, date(2026, 11, 26))
        self.assertEqual(path, self.run_dir / "exportacion" / "REGLAS_PKG_X_2026-11-26.xlsx")

    def test_header_is_frozen_filtered_and_bold(self) -> None:
        self._write_rules([make_rule("RN-001", 1)])
        sheet = load_workbook(run_sheets_export(self.params))["Completo"]
        self.assertEqual(sheet.freeze_panes, "A2")
        self.assertIsNotNone(sheet.auto_filter.ref)
        self.assertTrue(sheet["A1"].font.bold)

    def test_a_formula_like_description_is_stored_as_text_not_as_formula(self) -> None:
        self._write_rules([make_rule("RN-001", 1, descripcion="=SUM(1,2)")])
        sheet = load_workbook(run_sheets_export(self.params))["Completo"]
        cell = sheet.cell(row=2, column=10)
        self.assertEqual(cell.data_type, "s")
        self.assertTrue(str(cell.value).startswith("'="))

    def test_missing_rules_raises_file_not_found(self) -> None:
        with self.assertRaises(FileNotFoundError):
            run_sheets_export(self.params)

    def test_second_run_the_same_day_overwrites_the_same_file(self) -> None:
        self._write_rules([make_rule("RN-001", 1)])
        first, second = run_sheets_export(self.params), run_sheets_export(self.params)
        self.assertEqual(first, second)
        self.assertEqual(len(list((self.run_dir / sheets_export.EXPORT_DIR).glob("*.xlsx"))), 1)


if __name__ == "__main__":
    unittest.main()
