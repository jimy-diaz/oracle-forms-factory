"""Pruebas del control "Existencia en base de datos": rutinas calificadas y columnas con alias."""
import unittest

import json
import tempfile
from pathlib import Path

from factory.db_check import NOT_VERIFIABLE, Dictionary, check_database, load_dictionary, parse_signatures

DICTIONARY = Dictionary(
    tables={
        "PRDCTO_RCDO": {"PRC_CNCPTO_RCDO": True, "PRC_CNCPTO_VLOR": True, "PRC_RAM_CDGO": True},
        "AMPROS_SNSTROS": {"AMS_NMRO_SNSTRO": True, "AMS_CDGO_AMPRO": True},
        "AVSOS_SNSTROS": {"SNA_NMRO_SNSTRO": True, "SNA_NMRO_ITEM": True},
    },
    routines={"CLIENTE_RESTRINGIDO": [3], "PK_TERCEROS.CLIENTE_RESTRINGIDO": [8]},
    sequences=frozenset(),
)


class TestQualifiedCalls(unittest.TestCase):
    def test_given_sibling_package_call_when_checking_then_not_a_column(self) -> None:
        code = "BEGIN PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION (P_ENTRADA => L_E, P_RESULTADO => L_R); END;"
        self.assertFalse(any("PRC_GENERAR_LIQUIDACION" in item for item in check_database(code, DICTIONARY, frozenset({"PKG_LQDCN_SNSTROS"}))))

    def test_given_wrong_column_with_alias_when_checking_then_still_reported(self) -> None:
        code = "SELECT R.PRC_INVENTADA INTO V_X FROM PRDCTO_RCDO R;"
        self.assertTrue(any("PRC_INVENTADA" in item for item in check_database(code, DICTIONARY)))

    def test_given_unqualified_unknown_token_when_checking_then_still_reported(self) -> None:
        code = "SELECT PRC_INVENTADA INTO V_X FROM PRDCTO_RCDO;"
        self.assertTrue(any("PRC_INVENTADA" in item for item in check_database(code, DICTIONARY)))


class TestSchemaQualifiedRoutine(unittest.TestCase):
    def test_given_schema_qualified_call_with_wrong_arity_when_checking_then_reported(self) -> None:
        code = "BEGIN ADMSISA.CLIENTE_RESTRINGIDO(A, B, C, D, E, F, G, H); END;"
        self.assertTrue(any("CLIENTE_RESTRINGIDO: llamada con 8" in item for item in check_database(code, DICTIONARY)))

    def test_given_package_routine_with_right_arity_when_checking_then_clean(self) -> None:
        code = "BEGIN ADMSISA.PK_TERCEROS.CLIENTE_RESTRINGIDO(A, B, C, D, E, F, G, H); END;"
        self.assertFalse(any("CLIENTE_RESTRINGIDO" in item for item in check_database(code, DICTIONARY)))


class TestAliasedColumns(unittest.TestCase):
    def test_given_alias_with_unknown_prefix_column_when_checking_then_reported(self) -> None:
        code = ("SELECT COUNT(*) INTO V_N FROM AVSOS_SNSTROS S INNER JOIN AMPROS_SNSTROS A "
                "ON A.ASN_NMRO_SNSTRO = S.SNA_NMRO_SNSTRO WHERE A.ASN_CDGO_AMPRO = V_AMPARO;")
        findings = check_database(code, DICTIONARY)
        self.assertTrue(any("AMPROS_SNSTROS.ASN_NMRO_SNSTRO" in item for item in findings), findings)
        self.assertTrue(any("AMS_" in item for item in findings if "ASN_CDGO_AMPRO" in item))

    def test_given_correct_aliased_columns_when_checking_then_clean(self) -> None:
        code = ("SELECT COUNT(*) INTO V_N FROM AVSOS_SNSTROS S INNER JOIN AMPROS_SNSTROS A "
                "ON A.AMS_NMRO_SNSTRO = S.SNA_NMRO_SNSTRO WHERE A.AMS_CDGO_AMPRO = V_AMPARO;")
        self.assertEqual([i for i in check_database(code, DICTIONARY) if not i.startswith("AVISO")], [])

    def test_given_record_field_with_same_name_as_alias_when_checking_then_ignored(self) -> None:
        code = "BEGIN P_CTX.ASN_LO_QUE_SEA := 1; END;"
        self.assertEqual([i for i in check_database(code, DICTIONARY) if not i.startswith("AVISO")], [])

    def test_given_nested_record_field_with_table_prefix_when_checking_then_ignored(self) -> None:
        code = "BEGIN P_CTX.CONSULTA.PRC_INVENTADA := P_CTX.PRC_INVENTADA; END;"
        self.assertEqual([i for i in check_database(code, DICTIONARY) if not i.startswith("AVISO")], [])

    def test_given_aliased_column_with_table_prefix_when_checking_then_still_reported(self) -> None:
        code = "SELECT R.PRC_INVENTADA INTO V_X FROM PRDCTO_RCDO R WHERE R.PRC_RAM_CDGO = '12';"
        self.assertTrue(any("PRC_INVENTADA" in item for item in check_database(code, DICTIONARY)))

SIGNATURES = parse_signatures({
    "PKG_OPERACION.PRC_CALCULAR": "(P_SOLICITUD IN NUMBER, P_VALOR OUT NUMBER, P_MENSAJE IN/OUT VARCHAR2)",
    "PKG_OPERACION.FUN_BUSCAR": "(P_ID IN NUMBER) RETURN VARCHAR2 | (P_ID IN NUMBER, P_OUT OUT NUMBER) RETURN VARCHAR2 | (P_ID IN VARCHAR2, P_OUT IN NUMBER) RETURN VARCHAR2",
})
SIGNED = Dictionary(
    tables={}, sequences=frozenset(), signatures=SIGNATURES,
    routines={"PKG_OPERACION.PRC_CALCULAR": [3], "PKG_OPERACION.FUN_BUSCAR": [1, 2]},
)


class TestSignatureParsing(unittest.TestCase):
    def test_given_overloads_and_return_when_parsing_then_params_per_overload(self) -> None:
        overloads = SIGNATURES["PKG_OPERACION.FUN_BUSCAR"]
        self.assertEqual([len(overload) for overload in overloads], [1, 2, 2])
        self.assertEqual((overloads[1][1].name, overloads[1][1].mode, overloads[1][1].data_type), ("P_OUT", "OUT", "NUMBER"))

    def test_given_in_out_mode_and_multiword_type_when_parsing_then_kept(self) -> None:
        parsed = parse_signatures({"R": "(P_A IN/OUT PL/SQL RECORD, P_B IN TIMESTAMP WITH TIME ZONE)"})["R"][0]
        self.assertEqual([(p.name, p.mode, p.data_type) for p in parsed], [("P_A", "IN/OUT", "PL/SQL RECORD"), ("P_B", "IN", "TIMESTAMP WITH TIME ZONE")])

    def test_given_no_parameters_when_parsing_then_empty_overload(self) -> None:
        self.assertEqual(parse_signatures({"R": "() RETURN NUMBER"})["R"], [()])

    def test_given_dictionary_file_with_signatures_when_loading_then_available(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder, "db_dictionary.json")
            path.write_text(json.dumps({"tablas": {}, "rutinas": {"P.R": [1]}, "firmas": {"P.R": "(P_A IN NUMBER)"}}), encoding="utf-8")
            self.assertEqual(load_dictionary(path).signatures["P.R"][0][0].name, "P_A")

    def test_given_old_dictionary_without_signatures_when_loading_then_empty(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder, "db_dictionary.json")
            path.write_text(json.dumps({"tablas": {}}), encoding="utf-8")
            self.assertEqual(load_dictionary(path).signatures, {})


class TestSignatureChecks(unittest.TestCase):
    def findings(self, code: str) -> list[str]:
        return [item for item in check_database(code, SIGNED, frozenset({"PKG_OPERACION"})) if not item.startswith(NOT_VERIFIABLE)]

    def test_given_named_parameter_that_does_not_exist_when_checking_then_reported(self) -> None:
        code = "BEGIN PKG_OPERACION.PRC_CALCULAR(P_SOLICITUD => 1, P_VALR => V, P_MENSAJE => M); END;"
        self.assertTrue(any("P_VALR no existe" in item for item in self.findings(code)), self.findings(code))

    def test_given_valid_named_parameters_when_checking_then_clean(self) -> None:
        code = "BEGIN PKG_OPERACION.PRC_CALCULAR(P_SOLICITUD => 1, P_VALOR => V, P_MENSAJE => M); END;"
        self.assertEqual(self.findings(code), [])

    def test_given_literal_for_out_parameter_when_checking_then_reported(self) -> None:
        code = "BEGIN PKG_OPERACION.PRC_CALCULAR(1, 0, M); END;"
        self.assertTrue(any("P_VALOR es OUT" in item and "(0)" in item for item in self.findings(code)), self.findings(code))

    def test_given_literal_text_and_null_for_out_parameter_when_checking_then_reported(self) -> None:
        self.assertTrue(self.findings("BEGIN PKG_OPERACION.PRC_CALCULAR(1, V, ''); END;"))
        self.assertTrue(self.findings("BEGIN PKG_OPERACION.PRC_CALCULAR(P_SOLICITUD => 1, P_VALOR => NULL, P_MENSAJE => M); END;"))

    def test_given_literal_for_in_parameter_when_checking_then_clean(self) -> None:
        self.assertEqual(self.findings("BEGIN PKG_OPERACION.PRC_CALCULAR(1, V, M); END;"), [])

    def test_given_variable_for_out_parameter_when_checking_then_clean(self) -> None:
        self.assertEqual(self.findings("BEGIN PKG_OPERACION.PRC_CALCULAR(L_SOL, L_VALOR, L_MSG); END;"), [])

    def test_given_overloads_with_same_arity_and_different_modes_when_checking_then_not_reported(self) -> None:
        # con dos argumentos hay dos sobrecargas: P_OUT es OUT en una e IN en la otra, así que un literal puede ser válido
        self.assertEqual(self.findings("BEGIN X := PKG_OPERACION.FUN_BUSCAR('A', 5); END;"), [])

    def test_given_wrong_arity_when_checking_then_signature_check_stays_silent(self) -> None:
        code = "BEGIN PKG_OPERACION.PRC_CALCULAR(1, 0); END;"
        self.assertEqual([item for item in self.findings(code) if "es OUT" in item or "no existe" in item], [])


class TestUnverifiableCalls(unittest.TestCase):
    def notes(self, code: str, skip: frozenset[str] = frozenset()) -> list[str]:
        return [item for item in check_database(code, SIGNED, skip) if item.startswith(NOT_VERIFIABLE)]

    def test_given_package_call_without_signature_when_checking_then_not_verifiable(self) -> None:
        notes = self.notes("BEGIN PKG_DESCONOCIDO.PRC_X(1); END;")
        self.assertEqual(len(notes), 1)
        self.assertIn("PKG_DESCONOCIDO.PRC_X", notes[0])

    def test_given_known_routine_when_checking_then_nothing_to_report(self) -> None:
        self.assertEqual(self.notes("BEGIN PKG_OPERACION.PRC_CALCULAR(1, V, M); END;"), [])

    def test_given_skipped_package_when_checking_then_nothing_to_report(self) -> None:
        self.assertEqual(self.notes("BEGIN PKG_HERMANO.PRC_X(1); END;", frozenset({"PKG_HERMANO"})), [])

    def test_given_schema_qualified_call_when_checking_then_still_found(self) -> None:
        self.assertEqual(len(self.notes("BEGIN ADMSISA.PK_TERCEROS.PRC_Y(1); END;")), 1)

    def test_given_repeated_calls_when_checking_then_reported_once(self) -> None:
        self.assertEqual(len(self.notes("BEGIN PKG_D.P(1); PKG_D.P(2); END;")), 1)

    def test_given_call_through_db_link_when_checking_then_not_verifiable(self) -> None:
        notes = self.notes("BEGIN ADMSISA.PRC_REMOTO@PSAI_PSAIJ.WORLD(1); END;")
        self.assertTrue(any("DB link" in item and "PSAI_PSAIJ" in item for item in notes), notes)

    def test_given_record_field_call_when_checking_then_not_mistaken_for_a_package(self) -> None:
        self.assertEqual(self.notes("BEGIN V_LISTA.COUNT(); L_PKG.X(1); END;"), [])


if __name__ == "__main__":
    unittest.main()