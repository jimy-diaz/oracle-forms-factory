"""Pruebas del control de tamaño de campos y variables contra las columnas reales."""
import unittest

from factory.field_sizes import (
    check_field_sizes, find_narrowing_copies, fix_private_record_fields, parse_declared, record_fields,
)

SIZES = {
    "VLRES_PRDCTO": {
        "VPR_TPO_VLOR": {"tipo": "VARCHAR2", "longitud": 1, "precision": None, "escala": None},
        "VPR_DSCRPCION": {"tipo": "VARCHAR2", "longitud": 50, "precision": None, "escala": None},
        "VPR_VLOR_BSE": {"tipo": "VARCHAR2", "longitud": 4, "precision": None, "escala": None},
        "VPR_RAM_CDGO": {"tipo": "VARCHAR2", "longitud": 2, "precision": None, "escala": None},
    },
    "AVSOS": {
        "AVS_VLOR": {"tipo": "NUMBER", "longitud": 22, "precision": 14, "escala": 2},
        "AVS_RAM": {"tipo": "VARCHAR2", "longitud": 2, "precision": None, "escala": None},
    },
}
BODY = """
  TYPE T_CONTEXTO IS RECORD (
    CNC_TPO_VLOR  VARCHAR2(1),
    CNC_DSCRPCION VARCHAR2(200),
    CNC_VLOR_BSE  VARCHAR2(2),
    AVS_VALOR     NUMBER(10,2),
    AVS_RAM       AVSOS.AVS_RAM%TYPE
  );

  PROCEDURE PRC_CARGAR(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    SELECT VPR_TPO_VLOR, VPR_DSCRPCION, VPR_VLOR_BSE
      INTO P_CTX.CNC_TPO_VLOR, P_CTX.CNC_DSCRPCION, P_CTX.CNC_VLOR_BSE
      FROM VLRES_PRDCTO
     WHERE VPR_RAM_CDGO = '12';
  END PRC_CARGAR;

  PROCEDURE PRC_OTRO(P_CTX IN OUT T_CONTEXTO) IS
    V_RAMO VARCHAR2(1);
    V_TEXTO VARCHAR2(10);
  BEGIN
    SELECT NVL(A.AVS_RAM, 'X'), A.AVS_VLOR, P.VPR_DSCRPCION
      INTO V_RAMO, P_CTX.AVS_VALOR, V_TEXTO
      FROM AVSOS A
     INNER JOIN VLRES_PRDCTO P ON P.VPR_RAM_CDGO = A.AVS_RAM
     WHERE 1 = 1;
    SELECT AVS_RAM INTO P_CTX.AVS_RAM FROM AVSOS WHERE ROWNUM = 1;
    SELECT COUNT(*) INTO V_RAMO FROM AVSOS;
  END PRC_OTRO;
"""


class TestFieldSizes(unittest.TestCase):
    def test_given_declarations_when_parsing_then_reads_size_and_scale(self) -> None:
        self.assertEqual(parse_declared("VARCHAR2(4 BYTE)").size, 4)
        self.assertEqual(parse_declared("NUMBER(10,2)").scale, 2)
        self.assertIsNone(parse_declared("AVSOS.AVS_RAM%TYPE"))
        self.assertIsNone(parse_declared("DATE"))

    def test_given_record_when_parsing_then_skips_type_anchored_fields(self) -> None:
        fields = record_fields(BODY)["T_CONTEXTO"]
        self.assertIn("CNC_VLOR_BSE", fields)
        self.assertNotIn("AVS_RAM", fields)

    def test_given_short_record_field_when_checking_then_finding(self) -> None:
        findings, _ = check_field_sizes("", BODY, SIZES)
        self.assertTrue(any("CNC_VLOR_BSE VARCHAR2(2) recibe VARCHAR2(4)" in item for item in findings), findings)
        self.assertFalse(any("CNC_TPO_VLOR" in item or "CNC_DSCRPCION" in item for item in findings))

    def test_given_short_local_variables_with_aliases_when_checking_then_findings(self) -> None:
        findings, _ = check_field_sizes("", BODY, SIZES)
        self.assertTrue(any("PRC_OTRO: V_RAMO VARCHAR2(1) recibe VARCHAR2(2) (AVSOS.AVS_RAM)" in item for item in findings), findings)
        self.assertTrue(any("V_TEXTO VARCHAR2(10) recibe VARCHAR2(50)" in item for item in findings), findings)

    def test_given_small_number_when_checking_then_warning_not_finding(self) -> None:
        findings, warnings = check_field_sizes("", BODY, SIZES)
        self.assertTrue(any("AVS_VALOR NUMBER(10,2) recibe NUMBER(14,2)" in item for item in warnings), warnings)
        self.assertFalse(any("AVS_VALOR" in item for item in findings))

    def test_given_expressions_and_type_anchors_when_checking_then_ignored(self) -> None:
        findings, warnings = check_field_sizes("", BODY, SIZES)
        self.assertFalse(any("COUNT" in item or "P_CTX.AVS_RAM" in item for item in findings + warnings))

    def test_given_column_fixed_by_equality_filter_when_checking_then_warning(self) -> None:
        body = BODY.replace("WHERE VPR_RAM_CDGO = '12';", "WHERE VPR_RAM_CDGO = '12' AND VPR_VLOR_BSE = 'RM';")
        findings, warnings = check_field_sizes("", body, SIZES)
        self.assertFalse(any("CNC_VLOR_BSE" in item for item in findings))
        self.assertTrue(any("CNC_VLOR_BSE" in item and "filtro" in item for item in warnings))

    def test_given_same_field_in_two_records_when_checking_then_uses_variable_record(self) -> None:
        body = BODY.replace("CNC_VLOR_BSE  VARCHAR2(2),", "CNC_VLOR_BSE  VLRES_PRDCTO.VPR_VLOR_BSE%TYPE,")
        spec = "  TYPE T_PUBLICO IS RECORD (\n    CNC_VLOR_BSE VARCHAR2(2)\n  );\n"
        findings, _ = check_field_sizes(spec, body, SIZES)
        self.assertFalse(any("CNC_VLOR_BSE" in item for item in findings), findings)

    def test_given_join_on_column_when_checking_then_still_finding(self) -> None:
        body = BODY.replace("WHERE VPR_RAM_CDGO = '12';", "WHERE VPR_RAM_CDGO = '12' AND X.Y = VPR_VLOR_BSE AND VPR_VLOR_BSE = X.Z;")
        findings, _ = check_field_sizes("", body, SIZES)
        self.assertTrue(any("CNC_VLOR_BSE" in item for item in findings), findings)

    def test_given_short_private_field_when_fixing_then_anchored_to_column(self) -> None:
        fixed, changes = fix_private_record_fields("", BODY, SIZES)
        self.assertIn("CNC_VLOR_BSE  VLRES_PRDCTO.VPR_VLOR_BSE%TYPE,", fixed)
        self.assertEqual([(c["record"], c["campo"]) for c in changes], [("T_CONTEXTO", "CNC_VLOR_BSE")])
        self.assertFalse(any("CNC_VLOR_BSE" in item for item in check_field_sizes("", fixed, SIZES)[0]))

    def test_given_local_variable_or_number_when_fixing_then_untouched(self) -> None:
        fixed, _ = fix_private_record_fields("", BODY, SIZES)
        self.assertIn("V_RAMO VARCHAR2(1);", fixed)
        self.assertIn("AVS_VALOR     NUMBER(10,2)", fixed)

    def test_given_public_record_when_fixing_then_untouched(self) -> None:
        spec = "  TYPE T_CONTEXTO IS RECORD (\n    CNC_VLOR_BSE VARCHAR2(2)\n  );\n"
        body = BODY.replace("  TYPE T_CONTEXTO IS RECORD (\n    CNC_TPO_VLOR  VARCHAR2(1),\n    CNC_DSCRPCION VARCHAR2(200),\n    CNC_VLOR_BSE  VARCHAR2(2),\n    AVS_VALOR     NUMBER(10,2),\n    AVS_RAM       AVSOS.AVS_RAM%TYPE\n  );\n", "")
        fixed, changes = fix_private_record_fields(spec, body, SIZES)
        self.assertEqual(changes, [])
        self.assertEqual(fixed, body)

    def test_given_widened_field_copied_to_short_public_field_when_checking_then_reported(self) -> None:
        spec = "  TYPE T_INFO IS RECORD (\n    DSC VARCHAR2(10)\n  );\n"
        body = ("  TYPE T_CTX IS RECORD (\n    DSC VLRES_PRDCTO.VPR_DSCRPCION%TYPE\n  );\n"
                "  PROCEDURE PRC_X(P_CTX IN T_CTX, P_INFO OUT T_INFO) IS\n  BEGIN\n    P_INFO.DSC := P_CTX.DSC;\n  END PRC_X;\n")
        self.assertTrue(find_narrowing_copies(spec, body, SIZES))
        guarded = body.replace("P_INFO.DSC := P_CTX.DSC;", "P_INFO.DSC := SUBSTR(P_CTX.DSC, 1, 10);")
        self.assertEqual(find_narrowing_copies(spec, guarded, SIZES), [])

    def test_given_fixed_field_when_checking_then_clean(self) -> None:
        fixed = BODY.replace("CNC_VLOR_BSE  VARCHAR2(2)", "CNC_VLOR_BSE  VARCHAR2(4)")
        findings, _ = check_field_sizes("", fixed, SIZES)
        self.assertFalse(any("CNC_VLOR_BSE" in item for item in findings))


if __name__ == "__main__":
    unittest.main()
