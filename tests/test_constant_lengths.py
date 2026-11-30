"""Pruebas del control "Longitud de constantes": literales que no caben en su VARCHAR2(n)."""
import unittest

from factory.constant_lengths import check_constant_lengths, evaluate_literal


def check(declaration: str) -> tuple[list[str], list[str]]:
    return check_constant_lengths("", f"  {declaration}\n")


class TestEvaluateLiteral(unittest.TestCase):
    def test_given_escaped_quotes_when_evaluating_then_unescaped(self) -> None:
        self.assertEqual(evaluate_literal("'it''s'"), "it's")

    def test_given_concatenation_when_evaluating_then_joined(self) -> None:
        self.assertEqual(evaluate_literal("'AB' || 'CD' ||\n 'E'"), "ABCDE")

    def test_given_alternative_quoting_when_evaluating_then_inner_text(self) -> None:
        self.assertEqual(evaluate_literal("q'[it's]'"), "it's")

    def test_given_expression_that_is_not_only_literals_when_evaluating_then_none(self) -> None:
        for text in ("'A' || C_OTRA", "TO_CHAR(1)", "C_OTRA", "'A' 'B'", ""):
            self.assertIsNone(evaluate_literal(text), text)


class TestConstantLengths(unittest.TestCase):
    def test_given_literal_longer_than_declared_when_checking_then_finding(self) -> None:
        findings, unverifiable = check("C_X CONSTANT VARCHAR2(3) := 'ABCD';")
        self.assertEqual(unverifiable, [])
        self.assertEqual(findings, ["C_X: el literal mide 4 bytes y se declara VARCHAR2(3)"])

    def test_given_literal_that_fits_when_checking_then_clean(self) -> None:
        self.assertEqual(check("C_X CONSTANT VARCHAR2(4) := 'ABCD';"), ([], []))

    def test_given_escaped_quote_when_checking_then_counts_one_character(self) -> None:
        self.assertEqual(check("C_X CONSTANT VARCHAR2(4) := 'AB''C';"), ([], []))
        self.assertTrue(check("C_X CONSTANT VARCHAR2(3) := 'AB''C';")[0])

    def test_given_accented_text_when_byte_semantics_then_counts_bytes(self) -> None:
        self.assertTrue(check("C_X CONSTANT VARCHAR2(4) := 'AÑOS';")[0])      # 5 bytes en UTF-8
        self.assertTrue(check("C_X CONSTANT VARCHAR2(4 BYTE) := 'AÑOS';")[0])

    def test_given_char_semantics_when_accented_text_then_counts_characters(self) -> None:
        self.assertEqual(check("C_X CONSTANT VARCHAR2(4 CHAR) := 'AÑOS';"), ([], []))
        self.assertEqual(check("C_X CONSTANT NVARCHAR2(4) := 'AÑOS';"), ([], []))
        self.assertEqual(check("C_X CONSTANT VARCHAR2(3 CHAR) := 'ABCD';")[0], ["C_X: el literal mide 4 caracteres y se declara VARCHAR2(3 CHAR)"])

    def test_given_concatenated_literals_when_checking_then_sum_is_compared(self) -> None:
        self.assertTrue(check("C_X CONSTANT VARCHAR2(5) := 'ABC' || 'DEF';")[0])
        self.assertEqual(check("C_X CONSTANT VARCHAR2(6) := 'ABC' || 'DEF';"), ([], []))

    def test_given_semicolon_inside_literal_when_checking_then_whole_literal_is_measured(self) -> None:
        self.assertTrue(check("C_X CONSTANT VARCHAR2(3) := 'A;B;C;D';")[0])

    def test_given_multiline_value_when_checking_then_measured(self) -> None:
        self.assertTrue(check("C_X CONSTANT VARCHAR2(5) :=\n      'ABC' ||\n      'DEF';")[0])

    def test_given_char_type_when_checking_then_also_checked(self) -> None:
        self.assertTrue(check("C_X CONSTANT CHAR(2) := 'ABC';")[0])

    def test_given_value_that_is_not_a_literal_when_checking_then_not_verifiable(self) -> None:
        findings, unverifiable = check("C_X CONSTANT VARCHAR2(3) := C_OTRA || 'A';")
        self.assertEqual(findings, [])
        self.assertEqual(len(unverifiable), 1)
        self.assertIn("C_X", unverifiable[0])
        self.assertIn("VARCHAR2(3)", unverifiable[0])

    def test_given_null_or_no_initial_value_when_checking_then_nothing_to_report(self) -> None:
        self.assertEqual(check("C_X VARCHAR2(3) := NULL;"), ([], []))
        self.assertEqual(check("C_X VARCHAR2(3);"), ([], []))

    def test_given_commented_out_constant_when_checking_then_ignored(self) -> None:
        self.assertEqual(check_constant_lengths("", "  -- C_X CONSTANT VARCHAR2(1) := 'ABCDEF';\n  /* C_Y VARCHAR2(1) := 'ZZZ'; */\n"), ([], []))

    def test_given_spec_and_body_when_checking_then_both_are_read(self) -> None:
        findings, _ = check_constant_lengths("  C_A CONSTANT VARCHAR2(1) := 'AB';\n", "  C_B CONSTANT VARCHAR2(1) := 'CD';\n")
        self.assertEqual(sorted(item.split(":")[0] for item in findings), ["C_A", "C_B"])


class TestVariablesAndRecordDefaults(unittest.TestCase):
    """Variables locales y campos de RECORD con valor inicial: se miden si es literal y no ensucian el reporte si es una expresión."""

    def test_given_variable_initialised_with_expression_when_checking_then_not_reported(self) -> None:
        self.assertEqual(check("V_X VARCHAR2(2) := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);"), ([], []))
        self.assertEqual(check("V_X VARCHAR2(2) := TO_CHAR(P_CTX.FECHA, 'DD');"), ([], []))

    def test_given_constant_initialised_with_expression_when_checking_then_reported(self) -> None:
        self.assertEqual(len(check("C_X CONSTANT VARCHAR2(2) := UPPER(C_OTRA);")[1]), 1)

    def test_given_record_field_defaults_when_checking_then_each_field_is_measured_separately(self) -> None:
        record = "  TYPE T_E IS RECORD (\n    P_GENERA VARCHAR2(1) := 'N', P_ADICIONALES VARCHAR2(1) := 'SI',\n    P_RETIRO VARCHAR2(2) := 'NO'\n  );\n"
        findings, unverifiable = check_constant_lengths("", record)
        self.assertEqual(unverifiable, [])
        self.assertEqual(findings, ["P_ADICIONALES: el literal mide 2 bytes y se declara VARCHAR2(1)"])

    def test_given_default_with_parentheses_and_commas_when_checking_then_not_cut_in_the_middle(self) -> None:
        findings, unverifiable = check("C_X CONSTANT VARCHAR2(5) := SUBSTR('ABCDEFGH', 1, 3);")
        self.assertEqual(findings, [])
        self.assertEqual(len(unverifiable), 1)

if __name__ == "__main__":
    unittest.main()
