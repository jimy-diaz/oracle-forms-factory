"""Pruebas de las semillas de contexto de la fase locate: qué coincide, qué no, y el error cuando nada coincide."""
import contextlib
import io
import json
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from factory.config import RunParams, SemillasContexto
from factory.context_builder import SeedError, pack_from_units, seed_coverage, select_seeds, write_seed_report
from factory.form_indexer import KIND_BLOCK_TRIGGER, KIND_FORM_TRIGGER, KIND_ITEM_TRIGGER, KIND_PROGRAM_UNIT, Unit


def unit(kind: str, name: str, block: str | None = None, item: str | None = None, body: str = "NULL;") -> Unit:
    return Unit(kind=kind, name=name, block=block, item=item, unit_type=None, line_start=1, line_end=2, body=body)


UNITS = [
    unit(KIND_FORM_TRIGGER, "KEY-COMMIT"),
    unit(KIND_BLOCK_TRIGGER, "WHEN-NEW-RECORD-INSTANCE", block="SES"),
    unit(KIND_ITEM_TRIGGER, "WHEN-BUTTON-PRESSED", block="TOOLBAR", item="ANULAR"),
    unit(KIND_PROGRAM_UNIT, "PRC_LOCAL"),
]
SEEDS = SemillasContexto(bloques=frozenset({"SES", "NO_EXISTE"}), triggers_forma=frozenset({"KEY-COMMIT", "POST-FORM"}), items=frozenset({("TOOLBAR", "ANULAR"), ("TOOLBAR", "OTRO")}))


class TestSeedCoverage(unittest.TestCase):
    def test_given_partial_matches_when_covering_then_separates_matched_and_missing(self) -> None:
        coverage = seed_coverage(UNITS, SEEDS)
        self.assertEqual(coverage["bloques"], {"coinciden": ["SES"], "sin_coincidencia": ["NO_EXISTE"]})
        self.assertEqual(coverage["triggers_forma"], {"coinciden": ["KEY-COMMIT"], "sin_coincidencia": ["POST-FORM"]})
        self.assertEqual(coverage["items"], {"coinciden": ["TOOLBAR.ANULAR"], "sin_coincidencia": ["TOOLBAR.OTRO"]})

    def test_given_form_when_covering_then_lists_what_the_form_has(self) -> None:
        available = seed_coverage(UNITS, SEEDS)["disponibles"]
        self.assertEqual(available["triggers_forma"], ["KEY-COMMIT"])
        self.assertEqual(available["bloques"], ["SES", "TOOLBAR"])

    def test_given_matching_seeds_when_selecting_then_units_are_found(self) -> None:
        self.assertEqual([u.name for u in select_seeds(UNITS, SEEDS)], ["KEY-COMMIT", "WHEN-NEW-RECORD-INSTANCE", "WHEN-BUTTON-PRESSED"])


class TestPack(unittest.TestCase):
    def params(self, seeds: SemillasContexto) -> RunParams:
        params = RunParams(forma="F", alcance=("AC",), paquete="PKG_X")
        patcher = mock.patch.object(RunParams, "semillas", new_callable=mock.PropertyMock, return_value=seeds)
        patcher.start()
        self.addCleanup(patcher.stop)
        return params

    def test_given_no_matching_seed_when_building_pack_then_stops_with_guidance(self) -> None:
        params = self.params(SemillasContexto(bloques=frozenset({"OTRO"}), triggers_forma=frozenset({"POST-FORM"})))
        with self.assertRaises(SeedError) as caught:
            pack_from_units(params, UNITS)
        message = str(caught.exception)
        self.assertIn("OTRO", message)
        self.assertIn("SES", message)             # lo que la forma sí tiene
        self.assertIn("KEY-COMMIT", message)
        self.assertIn("SEMILLAS_POR_FORMA", message)

    def test_given_some_matching_seeds_when_building_pack_then_includes_them(self) -> None:
        pack = pack_from_units(self.params(SEEDS), UNITS)
        self.assertIn("KEY-COMMIT", [u.name for u in pack])

    def test_given_seed_error_when_catching_value_error_then_orchestrator_reports_it(self) -> None:
        self.assertTrue(issubclass(SeedError, ValueError))


class TestSeedReport(unittest.TestCase):
    def test_given_unmatched_seeds_when_writing_report_then_json_and_warning(self) -> None:
        params = RunParams(forma="F", alcance=("AC",), paquete="PKG_X")
        with tempfile.TemporaryDirectory() as folder, mock.patch.object(RunParams, "semillas", new_callable=mock.PropertyMock, return_value=SEEDS):
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                target = write_seed_report(params, UNITS, Path(folder))
            data = json.loads(target.read_text(encoding="utf-8"))
        self.assertEqual(data["forma"], "F")
        self.assertEqual(data["bloques"]["sin_coincidencia"], ["NO_EXISTE"])
        self.assertIn("NO_EXISTE", out.getvalue())

    def test_given_all_seeds_matched_when_writing_report_then_no_warning(self) -> None:
        params = RunParams(forma="F", alcance=("AC",), paquete="PKG_X")
        seeds = SemillasContexto(bloques=frozenset({"SES"}), triggers_forma=frozenset({"KEY-COMMIT"}))
        with tempfile.TemporaryDirectory() as folder, mock.patch.object(RunParams, "semillas", new_callable=mock.PropertyMock, return_value=seeds):
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                write_seed_report(params, UNITS, Path(folder))
        self.assertEqual(out.getvalue(), "")


if __name__ == "__main__":
    unittest.main()
