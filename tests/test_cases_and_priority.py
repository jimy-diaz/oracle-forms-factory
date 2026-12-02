"""Pruebas de la fase pruebas (casos derivados de reglas) y de la priorización de reglas implícitas."""
import unittest

from factory.implicit_priority import priority_of, score_rule
from factory.test_cases import (
    build_rule_cases, codes_by_rule, operations_by_rule, reachable_procedures, render_utplsql, representative_operation,
)

PROCEDURES = [
    {"nombre": "PRC_VALIDAR", "visibilidad": "privado", "reglas": ["RN-1"], "llama_a": []},
    {"nombre": "PRC_INGRESAR", "visibilidad": "publico", "reglas": [], "llama_a": ["PRC_VALIDAR"],
     "descripcion": "Ingreso", "parametros": ["P_ENTRADA IN T_ENTRADA", "P_CONFIRMAR IN BOOLEAN DEFAULT TRUE", "P_RESULTADO OUT T_RESULTADO"]},
    {"nombre": "PRC_CONSULTAR_X", "visibilidad": "publico", "reglas": [], "llama_a": ["PRC_VALIDAR"],
     "descripcion": "Consulta", "parametros": ["P_ENTRADA IN T_ENTRADA", "P_RESULTADO OUT T_RESULTADO"]},
]
CODES = [
    {"codigo": 0, "constante": "C_OK", "categoria": "OK", "http": 200, "reglas": []},
    {"codigo": 1001, "constante": "C_ERR_X", "categoria": "VALIDACION", "http": 400, "reglas": ["RN-1"]},
]
RULES = [
    {"id": "R-1", "rn_propuesto": "RN-1", "doc_rn": None, "aplica_a_paquete": True, "tipo": "validacion_campo",
     "descripcion": "Debe existir X", "condicion": "X IS NULL", "tablas": []},
    {"id": "R-2", "rn_propuesto": "RN-2", "doc_rn": None, "aplica_a_paquete": False, "tipo": "estado", "descripcion": "Pantalla"},
]


class TestCases(unittest.TestCase):
    def test_given_public_operations_when_reaching_then_includes_private_callees(self) -> None:
        reach = reachable_procedures(PROCEDURES)
        self.assertEqual(reach["PRC_INGRESAR"], {"PRC_INGRESAR", "PRC_VALIDAR"})
        self.assertNotIn("PRC_VALIDAR", reach)

    def test_given_rule_in_private_when_mapping_then_all_public_callers_listed(self) -> None:
        self.assertEqual(operations_by_rule(PROCEDURES)["RN-1"], ["PRC_CONSULTAR_X", "PRC_INGRESAR"])

    def test_given_ok_code_when_grouping_then_skipped(self) -> None:
        self.assertEqual(list(codes_by_rule(CODES)), ["RN-1"])

    def test_given_rules_when_building_then_only_applicable_with_expected_code(self) -> None:
        cases = build_rule_cases(RULES, {"procedimientos": PROCEDURES, "codigos": CODES})
        self.assertEqual(len(cases), 1)
        self.assertEqual(cases[0]["esperado"]["constante"], "C_ERR_X")
        self.assertEqual(cases[0]["tipo_caso"], "negativo")

    def test_given_consult_and_write_ops_when_choosing_then_prefers_write(self) -> None:
        case = {"operaciones": ["PRC_CONSULTAR_X", "PRC_INGRESAR"]}
        self.assertEqual(representative_operation(case), "PRC_INGRESAR")

    def test_given_cases_when_rendering_then_tests_are_disabled_and_names_short(self) -> None:
        cases = build_rule_cases(RULES, {"procedimientos": PROCEDURES, "codigos": CODES})
        spec, body = render_utplsql("PKG_X", cases, PROCEDURES)
        self.assertIn("--%disabled", spec)
        self.assertIn("PROCEDURE t_0001;", spec)
        self.assertIn("PKG_X.PRC_INGRESAR(P_ENTRADA => l_entrada, P_CONFIRMAR => FALSE, P_RESULTADO => l_resultado);", body)
        self.assertNotIn("P_CONFIRMAR => TRUE", body)


class TestImplicitPriority(unittest.TestCase):
    CONTEXT = {
        "objetos": {"PKG.PRC": {"escrituras": [{"tabla": "T1"}], "lecturas": [], "transacciones": [{"tipo": "COMMIT"}],
                                "estado": "VALID", "errores": [], "db_links": [], "autonoma": False}},
        "escritas_forma": {"T1"}, "remotas": {"R1"}, "diseno": "PRC", "con_cascada": set(),
    }

    def test_given_writer_with_commit_when_scoring_then_high(self) -> None:
        score, reasons = score_rule({"objeto": "PKG.PRC", "descripcion": "x", "tablas": []}, self.CONTEXT)
        self.assertGreaterEqual(score, 8)
        self.assertEqual(priority_of(score), "alta")
        self.assertTrue(reasons)

    def test_given_unknown_object_when_scoring_then_low(self) -> None:
        score, _ = score_rule({"objeto": "OTRO", "descripcion": "x", "tablas": []}, self.CONTEXT)
        self.assertEqual(priority_of(score), "baja")

    def test_given_remote_table_in_rule_when_scoring_then_counts(self) -> None:
        score, _ = score_rule({"objeto": "OTRO", "descripcion": "x", "tablas": ["R1"]}, self.CONTEXT)
        self.assertEqual(score, 3)


if __name__ == "__main__":
    unittest.main()
