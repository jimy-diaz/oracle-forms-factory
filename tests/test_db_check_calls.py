"""Pruebas del control "Existencia en base de datos": rutinas calificadas y columnas con alias."""
import unittest

from factory.db_check import Dictionary, check_database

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
        self.assertFalse(any("PRC_GENERAR_LIQUIDACION" in item for item in check_database(code, DICTIONARY)))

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


if __name__ == "__main__":
    unittest.main()
