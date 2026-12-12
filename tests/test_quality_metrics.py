"""Pruebas de las medidas de calidad y costo de una corrida."""
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

from factory.generate_phase import keep_agent_output
from factory.quality_metrics import agent_cost_metrics, changed_lines, correction_metrics, executed_tests_metrics, parse_diff

AGENT_PART = """  PROCEDURE PRC_A(P_RES IN OUT T_RES) IS
  BEGIN
    PRC_B(P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    V_X := 1;
  END PRC_A;
  FUNCTION FNC_C RETURN NUMBER IS
  BEGIN
    RETURN 1;
  END FNC_C;
"""
# Misma lógica con traza y la guarda partida en tres líneas, más una corrección real en FNC_C.
FINAL_PART = """  PROCEDURE PRC_A(P_RES IN OUT T_RES) IS
  BEGIN
    PRC_TRZ('ANTES PRC_B');
    PRC_B(P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('SALE');
      RETURN;
    END IF;
    v_x   :=   1;  -- comentario nuevo
  END PRC_A;
  FUNCTION FNC_C RETURN NUMBER IS
  BEGIN
    RETURN 2;
  END FNC_C;
"""


class ChangedLinesTest(unittest.TestCase):
    def test_given_only_trace_format_and_comments_when_comparing_then_no_change(self) -> None:
        old = AGENT_PART.splitlines()[:6]
        new = FINAL_PART.splitlines()[:10]
        self.assertEqual(changed_lines(old, new), (set(), 0))

    def test_given_real_change_when_comparing_then_only_that_line_counts(self) -> None:
        touched, removed = changed_lines(AGENT_PART.splitlines(), FINAL_PART.splitlines())
        self.assertEqual(touched, {13})
        self.assertEqual(removed, 1)

    def test_given_string_literal_change_when_comparing_then_counts(self) -> None:
        touched, _ = changed_lines(["V := 'Abc';"], ["V := 'ABC';"])
        self.assertEqual(touched, {1})


class CorrectionMetricsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.run = Path(self.tmp.name) / "F__PKG_X"
        for folder in ("output/parts", "output/agente", "logs"):
            (self.run / folder).mkdir(parents=True)

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def write(self, relative: str, text: str) -> None:
        (self.run / relative).write_text(text, encoding="utf-8")

    def test_given_no_body_when_measuring_then_not_present(self) -> None:
        self.assertEqual(correction_metrics(self.run), {"existe": False})

    def test_given_agent_copy_when_measuring_then_part_corrections_counted_by_unit(self) -> None:
        self.write("output/agente/sec_1.sql", AGENT_PART)
        self.write("output/parts/sec_1.sql", FINAL_PART)
        self.write("output/PKG_X.pkb", "CREATE OR REPLACE PACKAGE BODY X AS\n" + FINAL_PART + "END X;\n")
        result = correction_metrics(self.run)
        self.assertTrue(result["completo"])
        self.assertEqual(result["origen_agente"], "generate")
        self.assertEqual((result["lineas_partes"], result["lineas_cuerpo_editado"]), (1, 0))
        self.assertEqual(result["por_unidad"], {"FNC_C": 1})

    def test_given_only_body_diff_when_measuring_then_incomplete_and_trace_hunks_ignored(self) -> None:
        diff = ("--- generado\n+++ actual\n@@ -1,3 +1,5 @@\n BEGIN\n+  PRC_TRZ('x');\n-  IF A THEN RETURN; END IF;\n"
                "+  IF A THEN\n+    RETURN;\n+  END IF;\n END;\n")
        self.write("output/correcciones_manuales.diff", diff)
        self.write("output/PKG_X.pkb", "BEGIN\n  PRC_TRZ('x');\n  IF A THEN\n    RETURN;\n  END IF;\nEND;\n")
        result = correction_metrics(self.run)
        self.assertFalse(result["completo"])
        self.assertEqual((result["lineas_corregidas"], result["bloques_diff"], result["bloques_diff_reales"], result["lineas_traza"]), (0, 1, 0, 1))

    def test_given_diff_when_parsing_then_old_and_new_sides_kept(self) -> None:
        hunks = parse_diff("@@ -4,2 +5,2 @@\n a\n-b\n+c\n")
        self.assertEqual(hunks, [{"inicio": 5, "viejas": ["a", "b"], "nuevas": ["a", "c"], "traza": 0}])

    def test_given_generated_file_when_keeping_agent_output_then_copied_intact(self) -> None:
        params = SimpleNamespace(run_dir=self.run)
        target = self.run / "output" / "parts" / "sec_2.sql"
        target.write_bytes(b"PROCEDURE P IS BEGIN NULL; END P;\r\n")
        copy = keep_agent_output(params, target)
        self.assertEqual(copy, self.run / "output" / "agente" / "sec_2.sql")
        self.assertEqual(copy.read_bytes(), target.read_bytes())

    def test_given_calls_when_measuring_cost_then_grouped_by_agent(self) -> None:
        entries = [
            {"agente": "factory-generate", "resultado": "ok", "segundos": 60},
            {"agente": "factory-generate", "resultado": "transitorio", "segundos": 30},
            {"agente": "factory-titles", "resultado": "error", "segundos": 30},
        ]
        self.write("logs/calls.jsonl", "\n".join(json.dumps(e) for e in entries) + "\n")
        result = agent_cost_metrics(self.run)
        self.assertEqual((result["llamadas"], result["fallidas"], result["pct_fallidas"], result["minutos"]), (3, 2, 67, 2.0))
        self.assertEqual(result["por_agente"]["factory-generate"]["transitorio"], 1)

    def test_given_executed_tests_when_measuring_then_ok_ratio(self) -> None:
        self.write("pruebas_ejecutadas.json", json.dumps([{"resultado": "OK"}, {"resultado": "OK"}, {"resultado": "FALLA"}]))
        self.assertEqual(executed_tests_metrics(self.run)["pct_ok"], 67)


if __name__ == "__main__":
    unittest.main()
