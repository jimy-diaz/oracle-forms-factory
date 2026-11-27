"""Pruebas del escenario de datos: validación, literales y habilitación de los caminos felices de solo lectura."""
import json
import tempfile
import unittest
from pathlib import Path

from factory.test_cases import render_utplsql
from factory.test_scenario import call_declaration, entrada_assignments, is_enabled, is_read_only, load_scenario, sql_literal

DESIGN = {
    "entrada": [{"nombre": "P_USUARIO"}, {"nombre": "P_SOLICITUD"}],
    "procedimientos": [
        {"nombre": "PRC_CONSULTAR_X", "visibilidad": "publico", "descripcion": "Consulta", "reglas": [], "llama_a": [],
         "parametros": ["P_ENTRADA IN T_ENTRADA", "P_INFO OUT T_INFO", "P_RESULTADO OUT T_RESULTADO"]},
        {"nombre": "PRC_INGRESAR", "visibilidad": "publico", "descripcion": "Ingreso", "reglas": [], "llama_a": [],
         "parametros": ["P_ENTRADA IN T_ENTRADA", "P_CONFIRMAR IN BOOLEAN DEFAULT TRUE", "P_RESULTADO OUT T_RESULTADO"]},
    ],
}
SCENARIO = {"entrada": {"P_USUARIO": "U'1", "P_SOLICITUD": 7}, "operaciones_solo_lectura": ["PRC_CONSULTAR_X"]}


def _case(operation: str, kind: str = "camino_feliz") -> dict:
    return {"id": f"TC-OP-{operation}", "tipo_caso": kind, "operaciones": [operation], "descripcion": "d", "precondicion": "p",
            "esperado": {"constante": "C_OK", "codigo": 0}}


class TestScenario(unittest.TestCase):
    def test_given_values_when_rendering_literals_then_escapes_quotes(self) -> None:
        self.assertEqual(sql_literal("U'1"), "'U''1'")
        self.assertEqual((sql_literal(7), sql_literal(None), sql_literal(True)), ("7", "NULL", "TRUE"))

    def test_given_scenario_when_assigning_then_one_line_per_field(self) -> None:
        self.assertEqual(entrada_assignments(SCENARIO), ["l_entrada.P_USUARIO := 'U''1';", "l_entrada.P_SOLICITUD := 7;"])

    def test_given_valid_scenario_when_loading_then_returns_it(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "escenario_pruebas.json").write_text(json.dumps(SCENARIO), encoding="utf-8")
            loaded = load_scenario(Path(folder), DESIGN)
            self.assertEqual({k: v for k, v in loaded.items() if k != "_tipos"}, SCENARIO)

    def test_given_no_file_when_loading_then_none(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            self.assertIsNone(load_scenario(Path(folder), DESIGN))

    def test_given_writing_operation_marked_read_only_when_loading_then_rejects(self) -> None:
        bad = {**SCENARIO, "operaciones_solo_lectura": ["PRC_INGRESAR"]}
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "escenario_pruebas.json").write_text(json.dumps(bad), encoding="utf-8")
            with self.assertRaises(ValueError):
                load_scenario(Path(folder), DESIGN)

    def test_given_operation_declared_read_only_in_design_when_checking_then_accepts_any_name(self) -> None:
        validator = {"nombre": "PRC_VALIDAR_EDICION", "visibilidad": "publico", "descripcion": "Operacion 6, solo lectura, sin COMMIT"}
        design = {**DESIGN, "procedimientos": [*DESIGN["procedimientos"], validator]}
        scenario = {**SCENARIO, "operaciones_solo_lectura": ["PRC_VALIDAR_EDICION"]}
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "escenario_pruebas.json").write_text(json.dumps(scenario), encoding="utf-8")
            self.assertEqual(load_scenario(Path(folder), design)["operaciones_solo_lectura"], ["PRC_VALIDAR_EDICION"])
        self.assertFalse(is_read_only(DESIGN["procedimientos"][1]))

    def test_given_date_field_when_assigning_then_uses_to_date(self) -> None:
        scenario = {"entrada": {"P_FCHA_MRA": "2026-10-01"}, "_tipos": {"P_FCHA_MRA": "DATE"}}
        self.assertEqual(entrada_assignments(scenario), ["l_entrada.P_FCHA_MRA := TO_DATE('2026-10-01', 'YYYY-MM-DD');"])

    def test_given_unknown_input_field_when_loading_then_rejects(self) -> None:
        bad = {**SCENARIO, "entrada": {"P_INVENTADO": 1}}
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "escenario_pruebas.json").write_text(json.dumps(bad), encoding="utf-8")
            with self.assertRaises(ValueError):
                load_scenario(Path(folder), DESIGN)

    def test_given_happy_path_when_checking_then_only_read_only_operations_enabled(self) -> None:
        self.assertTrue(is_enabled(_case("PRC_CONSULTAR_X"), SCENARIO))
        self.assertFalse(is_enabled(_case("PRC_INGRESAR"), SCENARIO))
        self.assertFalse(is_enabled(_case("PRC_CONSULTAR_X", "negativo"), SCENARIO))
        self.assertFalse(is_enabled(_case("PRC_CONSULTAR_X"), None))

    def test_given_signature_when_declaring_then_skips_default_in_parameters(self) -> None:
        declarations, arguments = call_declaration(DESIGN["procedimientos"][1]["parametros"], "PKG")
        self.assertEqual(declarations, ["l_resultado PKG.T_RESULTADO;"])
        self.assertNotIn("P_CONFIRMAR => l_confirmar", arguments)

    def test_given_scenario_when_rendering_utplsql_then_only_read_only_test_is_enabled(self) -> None:
        cases = [_case("PRC_CONSULTAR_X"), _case("PRC_INGRESAR")]
        spec, body = render_utplsql("PKG", cases, DESIGN["procedimientos"], SCENARIO)
        self.assertEqual(spec.count("--%disabled"), 1)
        self.assertIn("l_entrada.P_SOLICITUD := 7;", body)


if __name__ == "__main__":
    unittest.main()
