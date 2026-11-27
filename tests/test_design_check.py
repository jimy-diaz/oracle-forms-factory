"""Pruebas de la verificación previa al Gate 2 y de los requisitos de la fase design."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

import orchestrator  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.design_check import check_design, render_section  # noqa: E402
from factory.design_phase import _require_database_inputs  # noqa: E402
from factory.gates import GATE_ARTIFACTS  # noqa: E402

DICTIONARY = {"tablas": {"AVSOS_SNSTROS": "SNA_NMRO_ITEM!,SNA_USRIO,SNA_RAM_CDGO"}, "rutinas": {}, "secuencias": []}


def procedure(name: str, description: str, section: int = 2) -> dict:
    """Procedimiento mínimo del diseño."""
    return {
        "nombre": name, "tipo": "procedimiento", "visibilidad": "publico" if section == 7 else "privado", "seccion": section,
        "descripcion": description, "parametros": [], "reglas": [], "sentencias_sql": 0, "llama_a": [],
    }


def design_with(*procedures: dict) -> dict:
    """Diseño mínimo con los procedimientos dados."""
    return {"procedimientos": list(procedures), "decisiones_abiertas": [], "constantes": [], "codigos": [], "entrada": []}


class DesignCheckTests(unittest.TestCase):
    """Columnas inexistentes y avisos de transacción en el diseño."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        (self.run_dir / "db_dictionary.json").write_text(json.dumps(DICTIONARY), encoding="utf-8")

    def test_invented_column_is_a_finding(self) -> None:
        result = check_design(design_with(procedure("PRC_CARGAR_AVISO", "Lee SNA_PRDO del aviso.")), self.run_dir)
        self.assertTrue(result.verified)
        self.assertEqual(len(result.findings), 1)
        self.assertIn("SNA_PRDO", result.findings[0])

    def test_real_columns_and_design_names_are_not_findings(self) -> None:
        text = "Lee SNA_USRIO y SNA_NMRO_ITEM; usa la restricción SNA_RMO_FK y llama a PRC_OTRO."
        self.assertEqual(check_design(design_with(procedure("PRC_A", text)), self.run_dir).findings, [])

    def test_open_decision_text_is_checked(self) -> None:
        design = design_with(procedure("PRC_A", "Sin columnas."))
        design["decisiones_abiertas"] = [{"id": "D-01", "pregunta": "¿Se usa SNA_FCHA_PGO?", "propuesta": "Sí", "reglas": []}]
        findings = check_design(design, self.run_dir).findings
        self.assertEqual(len(findings), 1)
        self.assertIn("decisión D-01", findings[0])

    def test_without_dictionary_columns_are_not_verified(self) -> None:
        (self.run_dir / "db_dictionary.json").unlink()
        result = check_design(design_with(procedure("PRC_A", "Lee SNA_PRDO.")), self.run_dir)
        self.assertFalse(result.verified)
        self.assertIn("no verificadas", "\n".join(render_section(result)))

    def test_transaction_warning_only_when_affirmative_and_before_section_6(self) -> None:
        design = design_with(
            procedure("PRC_NIEGA", "Calcula y no hace COMMIT.", 5),
            procedure("PRC_SIN", "Escribe, sin COMMIT interno.", 5),
            procedure("PRC_AFIRMA", "Con P_CONFIRMAR hace COMMIT al final.", 1),
            procedure("PRC_ORQ", "Orquesta y hace COMMIT.", 7),
        )
        warnings = check_design(design, self.run_dir).warnings
        self.assertEqual(len(warnings), 1)
        self.assertIn("PRC_AFIRMA", warnings[0])


class RequirementsTests(unittest.TestCase):
    """El diseño exige diccionario y objetos_bd; el Gate 2 exige resolver los hallazgos."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)

    @staticmethod
    def params(**changes: object) -> RunParams:
        return RunParams(forma="F", alcance=("AC",), paquete="PKG_X", **changes)

    def test_design_requires_dictionary_and_objects(self) -> None:
        with self.assertRaisesRegex(ValueError, "db_dictionary.json, objetos_bd.json"):
            _require_database_inputs(self.params())

    def test_design_passes_with_both_files_or_with_flag(self) -> None:
        _require_database_inputs(self.params(sin_bd=True))
        for name in ("db_dictionary.json", "objetos_bd.json"):
            (self.run_dir / name).write_text("{}", encoding="utf-8")
        _require_database_inputs(self.params())

    def prepare_gate2(self, description: str) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps(DICTIONARY), encoding="utf-8")
        (self.run_dir / GATE_ARTIFACTS["gate2"]).write_text(json.dumps(design_with(procedure("PRC_A", description))), encoding="utf-8")

    def test_gate2_is_refused_with_findings(self) -> None:
        self.prepare_gate2("Lee SNA_PRDO.")
        with mock.patch("sys.stderr"):
            self.assertEqual(orchestrator._approve(self.params(), "gate2", "tester", ""), 1)
        self.assertFalse((self.run_dir / "gate2.approved.json").exists())

    def test_gate2_with_exception_records_the_reason(self) -> None:
        self.prepare_gate2("Lee SNA_PRDO.")
        with mock.patch("builtins.print"):
            self.assertEqual(orchestrator._approve(self.params(), "gate2", "tester", "columna de la vista, DA-30"), 0)
        record = json.loads((self.run_dir / "gate2.approved.json").read_text(encoding="utf-8"))
        self.assertEqual(record["excepciones"], "columna de la vista, DA-30")

    def test_clean_gate2_is_approved_without_exception(self) -> None:
        self.prepare_gate2("Lee SNA_USRIO.")
        with mock.patch("builtins.print"):
            self.assertEqual(orchestrator._approve(self.params(), "gate2", "tester", ""), 0)
        record = json.loads((self.run_dir / "gate2.approved.json").read_text(encoding="utf-8"))
        self.assertNotIn("excepciones", record)


if __name__ == "__main__":
    unittest.main()
