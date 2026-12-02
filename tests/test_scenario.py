"""Pruebas del escenario de datos: validación, literales y habilitación de los caminos felices de solo lectura."""
import json
import tempfile
import unittest
from pathlib import Path

from factory.test_cases import render_utplsql
from factory.test_scenario import (build_block, call_declaration, check_output, concept_assignments, entrada_assignments, evaluate,
                                   field_expression, is_enabled, is_read_only, load_scenario, parse_output, records_with_warnings,
                                   resolve_cases, spec_types, sql_literal)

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
SPEC = """
  TYPE T_ITEM IS RECORD (ORIGEN VARCHAR2(1), VALOR NUMBER);
  TYPE T_LISTA IS TABLE OF T_ITEM INDEX BY PLS_INTEGER;
  TYPE T_INFO IS RECORD (
    PLZA   NUMBER,       -- poliza
    FCHA   DATE,
    ITEMS  T_LISTA
  );
"""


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

    def test_given_confirm_parameter_when_declaring_then_always_false(self) -> None:
        _, arguments = call_declaration(DESIGN["procedimientos"][1]["parametros"], "PKG")
        self.assertIn("P_CONFIRMAR => FALSE", arguments)

    def test_given_relative_date_when_assigning_then_uses_trunc_sysdate(self) -> None:
        scenario = {"entrada": {"P_FCHA_MRA": "HOY-200", "P_FCHA_AVISO": "HOY"}, "_tipos": {"P_FCHA_MRA": "DATE", "P_FCHA_AVISO": "DATE"}}
        self.assertEqual(entrada_assignments(scenario),
                         ["l_entrada.P_FCHA_MRA := TRUNC(SYSDATE) - 200;", "l_entrada.P_FCHA_AVISO := TRUNC(SYSDATE);"])

    def test_given_case_overrides_when_assigning_then_case_wins(self) -> None:
        self.assertEqual(entrada_assignments(SCENARIO, {"P_SOLICITUD": 9}), ["l_entrada.P_USUARIO := 'U''1';", "l_entrada.P_SOLICITUD := 9;"])

    def test_given_concepts_when_assigning_then_indexes_from_one(self) -> None:
        self.assertEqual(concept_assignments([{"CNCPTO_VLOR": "01", "FCHA_DSDE": "2026-01-01"}]),
                         ["l_entrada.P_CONCEPTOS(1).CNCPTO_VLOR := '01';",
                          "l_entrada.P_CONCEPTOS(1).FCHA_DSDE := TO_DATE('2026-01-01', 'YYYY-MM-DD');"])

    def test_given_writing_case_expecting_success_when_resolving_then_rejects(self) -> None:
        scenario = {**SCENARIO, "operaciones_con_rollback": ["PRC_INGRESAR"],
                    "casos": [{"id": "TC-X", "operacion": "PRC_INGRESAR", "esperado": {"codigo": 0}}]}
        operations = {p["nombre"]: p for p in DESIGN["procedimientos"]}
        with self.assertRaises(ValueError):
            resolve_cases(scenario, [], operations)

    def test_given_writing_case_without_rollback_permission_when_resolving_then_rejects(self) -> None:
        scenario = {**SCENARIO, "casos": [{"id": "TC-X", "operacion": "PRC_INGRESAR", "esperado": {"codigo": 1001}}]}
        operations = {p["nombre"]: p for p in DESIGN["procedimientos"]}
        with self.assertRaises(ValueError):
            resolve_cases(scenario, [], operations)

    def test_given_catalog_case_with_overrides_when_resolving_then_keeps_expected_and_adds_input(self) -> None:
        catalog = [_case("PRC_CONSULTAR_X"), {**_case("PRC_CONSULTAR_X", "negativo"), "id": "TC-RN-1", "regla": "RN-1",
                                              "esperado": {"codigo": 1004}}]
        scenario = {**SCENARIO, "casos": [{"id": "TC-RN-1", "entrada": {"P_SOLICITUD": 1}}]}
        operations = {p["nombre"]: p for p in DESIGN["procedimientos"]}
        resolved = resolve_cases(scenario, catalog, operations)
        self.assertEqual([c["id"] for c in resolved], ["TC-OP-PRC_CONSULTAR_X", "TC-RN-1"])
        self.assertEqual((resolved[1]["esperado"]["codigo"], resolved[1]["entrada"]), (1004, {"P_SOLICITUD": 1}))

    def test_given_notification_when_evaluating_then_accepts_code_in_warnings(self) -> None:
        self.assertEqual(evaluate({"codigo": 5004, "categoria": "NOTIFICACION"}, 0, [5001, 5004]), "OK")
        self.assertEqual(evaluate({"codigo": 1004, "categoria": "VALIDACION"}, 0, [1004]), "FALLA")

    def test_given_spec_when_finding_warning_records_then_only_records_with_the_field(self) -> None:
        spec = "TYPE T_A IS RECORD (X NUMBER, ADVERTENCIAS T_L);\n TYPE T_B IS RECORD (Y NUMBER);"
        self.assertEqual(records_with_warnings(spec), {"T_A"})

    def test_given_bad_watch_identifier_when_loading_then_rejects(self) -> None:
        bad = {**SCENARIO, "vigilancia_escritura": [{"tabla": "T; DROP TABLE X", "columna": "C"}]}
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "escenario_pruebas.json").write_text(json.dumps(bad), encoding="utf-8")
            with self.assertRaises(ValueError):
                load_scenario(Path(folder), DESIGN)

    def test_given_case_and_warnings_when_building_block_then_reads_warnings_and_trace(self) -> None:
        operation = {"nombre": "PRC_CONSULTAR_X", "parametros": DESIGN["procedimientos"][0]["parametros"]}
        block = build_block("PKG", operation, SCENARIO, {"entrada": {"P_SOLICITUD": 3}}, {"T_INFO"})
        self.assertIn("l_entrada.P_SOLICITUD := 3;", block)
        self.assertIn("l_info.ADVERTENCIAS(i).CODIGO", block)
        self.assertIn(":traza :=", block)

    def test_given_spec_when_parsing_types_then_reads_records_and_lists(self) -> None:
        types = spec_types(SPEC)
        self.assertEqual(types["records"]["T_INFO"]["FCHA"], "DATE")
        self.assertEqual(types["tablas"]["T_LISTA"], "T_ITEM")

    def test_given_paths_when_building_expressions_then_formats_dates_counts_and_elements(self) -> None:
        types = spec_types(SPEC)
        self.assertEqual(field_expression("l_info", "T_INFO", "FCHA", types), "TO_CHAR(l_info.FCHA, 'YYYY-MM-DD')")
        self.assertEqual(field_expression("l_info", "T_INFO", "ITEMS", types), "TO_CHAR(l_info.ITEMS.COUNT)")
        self.assertEqual(field_expression("l_info", "T_INFO", "ITEMS(2).ORIGEN", types),
                         "CASE WHEN l_info.ITEMS.COUNT >= 2 THEN TO_CHAR(l_info.ITEMS(2).ORIGEN) END")

    def test_given_unknown_or_unsafe_path_when_building_expression_then_rejects(self) -> None:
        types = spec_types(SPEC)
        for path in ("NO_EXISTE", "ITEMS(1).NO_EXISTE", "FCHA; DROP", "PLZA(1).X"):
            with self.subTest(path=path), self.assertRaises(ValueError):
                field_expression("l_info", "T_INFO", path, types)

    def test_given_checks_when_comparing_then_resolves_relative_dates_numbers_and_hides_values(self) -> None:
        values = {"FCHA": "2026-11-21", "PLZA": "1836", "ITEMS": "2", "NOMBRE": "Persona"}
        checks = [{"campo": "FCHA", "igual": "HOY-10"}, {"campo": "PLZA", "igual": 1836}, {"campo": "ITEMS", "minimo": 3},
                  {"campo": "NOMBRE", "no_nulo": True}, {"campo": "OTRO", "nulo": True}]
        rows = check_output(checks, values, "2026-12-01")
        self.assertEqual([row["ok"] for row in rows], [True, True, False, True, True])
        self.assertEqual(rows[3]["obtenido"], "(con valor)")

    def test_given_output_text_when_parsing_then_empty_value_is_null(self) -> None:
        self.assertEqual(parse_output("A=1\nB=\n"), {"A": "1", "B": None})

    def test_given_case_with_checks_when_building_block_then_collects_fields_in_local_variable(self) -> None:
        operation = {"nombre": "PRC_CONSULTAR_X", "parametros": DESIGN["procedimientos"][0]["parametros"]}
        case = {"comprobar": [{"campo": "PLZA", "igual": 1}, {"campo": "PLZA", "no_nulo": True}]}
        block = build_block("PKG", operation, SCENARIO, case, set(), spec_types(SPEC))
        self.assertEqual(block.count("'PLZA=' ||"), 1)
        self.assertIn(":salida := l_campos_prueba;", block)
        self.assertIn(":hoy :=", block)

    def test_given_happy_path_in_scenario_when_resolving_then_adds_input_and_checks(self) -> None:
        scenario = {**SCENARIO, "casos": [{"id": "TC-OP-PRC_CONSULTAR_X", "entrada": {"P_SOLICITUD": 2},
                                           "comprobar": [{"campo": "PLZA", "no_nulo": True}]}]}
        operations = {p["nombre"]: p for p in DESIGN["procedimientos"]}
        resolved = resolve_cases(scenario, [_case("PRC_CONSULTAR_X")], operations)
        self.assertEqual(len(resolved), 1)
        self.assertEqual((resolved[0]["entrada"], len(resolved[0]["comprobar"])), ({"P_SOLICITUD": 2}, 1))

    def test_given_scenario_when_rendering_utplsql_then_only_read_only_test_is_enabled(self) -> None:
        cases = [_case("PRC_CONSULTAR_X"), _case("PRC_INGRESAR")]
        spec, body = render_utplsql("PKG", cases, DESIGN["procedimientos"], SCENARIO)
        self.assertEqual(spec.count("--%disabled"), 1)
        self.assertIn("l_entrada.P_SOLICITUD := 7;", body)


if __name__ == "__main__":
    unittest.main()
