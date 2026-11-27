"""Pruebas del ensamblado del cuerpo: las declaraciones sueltas suben antes del primer procedimiento."""
import unittest
import warnings

from factory.body_assembly import hoist_declarations, late_declarations

SECTION_1 = """  C_BASE CONSTANT VARCHAR2(1) := 'A';

  /*
   * Traza.
   */
  PROCEDURE PRC_LOG(P_X IN VARCHAR2) IS
  BEGIN
    NULL;
  END PRC_LOG;"""

SECTION_2 = """  /*
   * Primero.
   */
  PROCEDURE PRC_UNO IS
    C_LOCAL CONSTANT VARCHAR2(1) := 'L';
  BEGIN
    NULL;
  END PRC_UNO;

  -- Constantes de la seccion 2
  C_DOS CONSTANT VARCHAR2(2) := '02';
  G_ACUM NUMBER := 0;

  PROCEDURE PRC_DOS IS
  BEGIN
    NULL;
  END PRC_DOS;"""


class TestBodyAssembly(unittest.TestCase):
    def test_given_constants_after_procedures_when_hoisting_then_none_remain_late(self) -> None:
        joined = SECTION_1 + "\n\n" + SECTION_2
        self.assertEqual(late_declarations(joined), ["C_DOS", "G_ACUM"])
        result = hoist_declarations({1: SECTION_1, 2: SECTION_2})
        text = "\n\n".join(result[k] for k in sorted(result))
        self.assertEqual(late_declarations(text), [])
        self.assertLess(text.index("C_DOS"), text.index("PROCEDURE PRC_LOG"))
        self.assertLess(text.index("-- Constantes de la seccion 2"), text.index("C_DOS"))

    def test_given_local_constant_when_hoisting_then_stays_inside_procedure(self) -> None:
        result = hoist_declarations({1: SECTION_1, 2: SECTION_2})
        self.assertIn("C_LOCAL", result[2])
        self.assertNotIn("C_LOCAL", result[1])

    def test_given_same_declaration_twice_when_hoisting_then_kept_once(self) -> None:
        section = SECTION_2.replace("C_DOS CONSTANT VARCHAR2(2) := '02';", "C_BASE CONSTANT VARCHAR2(1) := 'A';")
        text = "\n".join(hoist_declarations({1: SECTION_1, 2: section}).values())
        self.assertEqual(text.count("C_BASE CONSTANT"), 1)

    def test_given_conflicting_declaration_when_hoisting_then_first_wins_and_warns(self) -> None:
        section = SECTION_2.replace("C_DOS CONSTANT VARCHAR2(2) := '02';", "C_BASE CONSTANT VARCHAR2(1) := 'B';")
        with warnings.catch_warnings(record=True) as caught:
            warnings.simplefilter("always")
            result = hoist_declarations({1: SECTION_1, 2: section})
        self.assertIn("'A'", result[1])
        self.assertNotIn("'B'", result[1] + result[2])
        self.assertTrue(any("C_BASE" in str(item.message) for item in caught))

    def test_given_body_without_late_declarations_when_hoisting_then_unchanged(self) -> None:
        section = "  PROCEDURE PRC_X IS\n  BEGIN\n    NULL;\n  END PRC_X;"
        self.assertEqual(hoist_declarations({1: SECTION_1, 2: section}), {1: SECTION_1, 2: section})


if __name__ == "__main__":
    unittest.main()
