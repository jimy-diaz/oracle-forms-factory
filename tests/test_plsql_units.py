"""Pruebas del análisis léxico de triggers, cuerpos de paquete y rutinas sueltas."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.plsql_facts import mask_code, scan_operations  # noqa: E402
from factory.plsql_units import (  # noqa: E402
    declared_routines, dependencies_header, parse_trigger, split_package_body, standalone_routine, trigger_column_facts, unit_facts,
)

TRIGGER = """--
-- TRG_X  (Trigger)
--
--  Dependencies:
--   TABLA_A (Table)
--   DBMS_STANDARD (Package)
--
CREATE OR REPLACE TRIGGER ADMSISA.TRG_X
  BEFORE INSERT OR UPDATE OF COL1, COL2 OR DELETE ON ADMSISA."TABLA_A"
  REFERENCING OLD AS OLD NEW AS NEW
  FOR EACH ROW
  FOLLOWS TRG_Y
  WHEN (NEW.ESTADO = 'A' AND (OLD.X IS NULL))
DECLARE
  V NUMBER;
BEGIN
  :NEW.FECHA := SYSDATE;
  :NEW.USUARIO := USER;
  IF UPDATING('COL1') THEN
    INSERT INTO TABLA_B (A) VALUES (:OLD.COL1);
  END IF;
  RAISE_APPLICATION_ERROR(-20101, 'Error al insertar TABLA_B');
END;
"""

PACKAGE_BODY = """CREATE OR REPLACE PACKAGE BODY PKG_T IS
  PROCEDURE FWD(P NUMBER);
  FUNCTION F_UNO(P IN NUMBER, Q IN VARCHAR2 DEFAULT NVL('a', 'b')) RETURN NUMBER IS
    X NUMBER;
    PROCEDURE INNER IS
    BEGIN
      NULL;
    END INNER;
  BEGIN
    INNER;
    FOR I IN 1 .. 3 LOOP
      IF I = 2 THEN
        X := CASE WHEN I > 1 THEN 1 ELSE 0 END;
      END IF;
    END LOOP;
    RETURN X; -- END de mentira
  END F_UNO;

  PROCEDURE FWD(P NUMBER) IS
    TXT VARCHAR2(50) := 'BEGIN y END ; no cuentan';
  BEGIN
    COMMIT;
  END;

  FUNCTION F_UNO(P IN NUMBER) RETURN NUMBER IS BEGIN RETURN 1; END F_UNO;
BEGIN
  NULL;
END PKG_T;
"""


class MaskTests(unittest.TestCase):
    """Enmascarado de comentarios y literales."""

    def test_q_quoted_literal_and_comment_markers_inside_strings(self) -> None:
        text = "x := q'[it's -- ok]'; -- c\n y := 'a--b'; /* z */ w"
        no_comments, masked = mask_code(text)
        self.assertIn("q'[it's -- ok]'", no_comments)
        self.assertNotIn("--", masked)
        self.assertEqual(len(masked), len(text))
        self.assertEqual(masked.count("\n"), text.count("\n"))

    def test_scan_operations_reports_writes_and_reads(self) -> None:
        text = "BEGIN INSERT INTO A (X) VALUES (1); UPDATE B SET Y = 1; DELETE FROM C; SELECT 1 INTO V FROM D; END;"
        no_comments, masked = mask_code(text)
        found = {(op.operation, op.table) for op in scan_operations(1, no_comments, masked)}
        self.assertEqual(found, {("INSERT", "A"), ("UPDATE", "B"), ("DELETE", "C"), ("SELECT", "D")})


class TriggerTests(unittest.TestCase):
    """Encabezado y hechos de un trigger."""

    def test_header(self) -> None:
        info = parse_trigger(TRIGGER)
        self.assertIsNotNone(info)
        self.assertEqual((info.name, info.table, info.timing), ("TRG_X", "TABLA_A", "BEFORE"))
        self.assertEqual(info.events, ("INSERT", "UPDATE", "DELETE"))
        self.assertEqual(info.update_columns, ("COL1", "COL2"))
        self.assertTrue(info.for_each_row)
        self.assertEqual(info.follows, ("TRG_Y",))
        self.assertEqual(info.when, "NEW.ESTADO = 'A' AND (OLD.X IS NULL)")
        self.assertTrue(info.body.startswith("DECLARE"))

    def test_after_delete_without_schema_and_dollar_name(self) -> None:
        info = parse_trigger('CREATE OR REPLACE TRIGGER ADMSISA."TMP$$_AUD0" AFTER DELETE ON "T_PART"\nBEGIN NULL; END;')
        self.assertEqual((info.name, info.table, info.timing, info.events), ("TMP$$_AUD0", "T_PART", "AFTER", ("DELETE",)))

    def test_not_a_trigger(self) -> None:
        self.assertIsNone(parse_trigger("CREATE OR REPLACE PROCEDURE P IS BEGIN NULL; END;"))

    def test_column_and_error_facts(self) -> None:
        info = parse_trigger(TRIGGER)
        columns = trigger_column_facts(info.body)
        self.assertEqual(columns["columnas_nuevas_asignadas"], ["FECHA", "USUARIO"])
        self.assertEqual(columns["columnas_updating"], ["COL1"])
        self.assertTrue(columns["usa_user"])
        facts = unit_facts(info.body)
        self.assertEqual([e["codigo"] for e in facts.errors], [-20101])
        self.assertEqual(facts.errors[0]["mensaje"], "Error al insertar TABLA_B")

    def test_dependencies_header(self) -> None:
        self.assertEqual(dependencies_header(TRIGGER), [("TABLA_A", "Table"), ("DBMS_STANDARD", "Package")])


class PackageTests(unittest.TestCase):
    """Corte de un cuerpo de paquete por rutina."""

    def test_split_handles_overloads_nested_and_forward_declarations(self) -> None:
        subs = split_package_body(PACKAGE_BODY)
        self.assertEqual([(s.name, s.ordinal, s.arity, s.bounded) for s in subs], [("F_UNO", 1, 2, True), ("FWD", 1, 1, True), ("F_UNO", 2, 1, True)])
        self.assertIn("INNER", subs[0].text)
        self.assertTrue(subs[0].text.rstrip().endswith("END F_UNO;"))
        self.assertTrue(subs[1].text.rstrip().endswith("END;"))

    def test_commit_belongs_to_its_routine(self) -> None:
        subs = split_package_body(PACKAGE_BODY)
        self.assertEqual([len(unit_facts(s.text).transactions) for s in subs], [0, 1, 0])

    def test_unclosed_routine_is_not_bounded(self) -> None:
        subs = split_package_body("PACKAGE BODY P IS PROCEDURE A IS BEGIN IF X THEN NULL;")
        self.assertEqual([(s.name, s.bounded) for s in subs], [("A", False)])

    def test_declared_routines_from_spec(self) -> None:
        spec = "CREATE PACKAGE P IS\n PROCEDURE A(X NUMBER, Y VARCHAR2);\n FUNCTION B RETURN NUMBER;\nEND P;"
        self.assertEqual(declared_routines(spec), [("A", 2, "PROCEDURE"), ("B", 0, "FUNCTION")])

    def test_standalone_routine_with_schema(self) -> None:
        routine = standalone_routine("CREATE OR REPLACE PROCEDURE ADMSISA.ACT_X(P NUMBER) IS BEGIN NULL; END;")
        self.assertEqual((routine.name, routine.arity), ("ACT_X", 1))


if __name__ == "__main__":
    unittest.main()
