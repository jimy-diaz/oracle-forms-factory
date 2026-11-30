"""Pruebas de la comparación contra la línea base y verificación de las corridas reales."""
import contextlib
import io
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))

import baseline  # noqa: E402


def sample(**changes: object) -> dict:
    """Línea base mínima para las pruebas."""
    data = {
        "reglas_total": 2, "reglas_aplican": ["R-1", "R-2"], "rn_documento": ["RN-001"],
        "procedimientos": ["PRC_A", "PRC_B"], "operaciones_publicas": ["PRC_A"], "referencias_diseno": ["RN-001"],
        "decisiones_abiertas": 1, "hallazgos_verify": 0, "gate1_vigente": True, "gate2_vigente": True,
    }
    return {**data, **changes}


class CompareTests(unittest.TestCase):
    """Qué cuenta como regresión y qué solo como aviso."""

    def test_identical_has_no_findings(self) -> None:
        self.assertEqual(baseline.compare(sample(), sample()), ([], []))

    def test_lost_rule_is_a_regression(self) -> None:
        regressions, _ = baseline.compare(sample(), sample(reglas_aplican=["R-1"]))
        self.assertEqual(len(regressions), 1)
        self.assertIn("R-2", regressions[0])

    def test_lost_procedure_and_public_operation_are_regressions(self) -> None:
        regressions, _ = baseline.compare(sample(), sample(procedimientos=["PRC_B"], operaciones_publicas=[]))
        self.assertEqual(len(regressions), 2)

    def test_more_verify_findings_is_a_regression(self) -> None:
        regressions, _ = baseline.compare(sample(), sample(hallazgos_verify=2))
        self.assertIn("0 -> 2", regressions[0])

    def test_missing_report_is_a_regression_when_baseline_had_one(self) -> None:
        regressions, _ = baseline.compare(sample(), sample(hallazgos_verify=None))
        self.assertEqual(len(regressions), 1)

    def test_additions_and_invalid_gates_are_only_notes(self) -> None:
        regressions, notes = baseline.compare(sample(), sample(procedimientos=["PRC_A", "PRC_B", "PRC_C"], gate2_vigente=False))
        self.assertEqual(regressions, [])
        self.assertEqual(len(notes), 2)


class RedesignTests(unittest.TestCase):
    """Con un diseno regenerado (hash distinto) los nombres no se comparan; lo demas se sigue exigiendo."""

    def test_redesign_does_not_compare_names(self) -> None:
        base = sample(design_sha256="aaa")
        current = sample(design_sha256="bbb", procedimientos=["PRC_X"], operaciones_publicas=["PRC_X"])
        regressions, notes = baseline.compare(base, current)
        self.assertEqual(regressions, [])
        self.assertTrue(any("design.json cambi" in note for note in notes))

    def test_redesign_still_fails_on_lost_rules_references_and_findings(self) -> None:
        base = sample(design_sha256="aaa")
        current = sample(design_sha256="bbb", reglas_aplican=["R-1"], referencias_diseno=[], hallazgos_verify=3)
        regressions, _ = baseline.compare(base, current)
        self.assertEqual(len(regressions), 3)

    def test_same_hash_stays_strict(self) -> None:
        base = sample(design_sha256="aaa")
        regressions, _ = baseline.compare(base, sample(design_sha256="aaa", procedimientos=["PRC_B"]))
        self.assertEqual(len(regressions), 1)

    def test_legacy_baseline_without_hash_stays_strict(self) -> None:
        regressions, _ = baseline.compare(sample(), sample(design_sha256="bbb", procedimientos=["PRC_B"]))
        self.assertEqual(len(regressions), 1)


class MissingRunsTests(unittest.TestCase):
    """Un checkout sin runs/ no debe terminar con excepción: informa que no hay nada que comparar."""

    def test_given_no_runs_folder_when_checking_then_reports_and_succeeds(self) -> None:
        with tempfile.TemporaryDirectory() as folder, mock.patch.object(baseline, "RUNS_DIR", Path(folder) / "runs"), \
                mock.patch.object(baseline, "BASELINES_DIR", Path(folder) / "baselines"), contextlib.redirect_stdout(io.StringIO()) as out:
            self.assertEqual(baseline.cmd_check(None), 0)
            self.assertEqual(baseline.cmd_snapshot(None), 0)
            self.assertIn("No hay corridas", out.getvalue())
            self.assertFalse((Path(folder) / "baselines").exists())

    def test_given_no_runs_folder_when_naming_a_run_then_still_fails(self) -> None:
        with tempfile.TemporaryDirectory() as folder, mock.patch.object(baseline, "RUNS_DIR", Path(folder) / "runs"):
            with self.assertRaises(SystemExit):
                baseline.cmd_check("INEXISTENTE")

class RealRunsTests(unittest.TestCase):
    """Las corridas locales no deben regresar respecto a su línea base (se omite si no hay corridas)."""

    def test_runs_match_their_baselines(self) -> None:
        if not baseline.RUNS_DIR.is_dir() or not baseline.BASELINES_DIR.is_dir():
            self.skipTest("no hay corridas o líneas base en este equipo")
        for run in baseline._selected_runs(None):
            saved = baseline._load(baseline.BASELINES_DIR / f"{run.name}.json")
            if saved is None:
                continue
            with self.subTest(run=run.name):
                regressions, _ = baseline.compare(saved, baseline.snapshot_run(run))
                self.assertEqual(regressions, [])


if __name__ == "__main__":
    unittest.main()
