"""Pruebas de las medidas de calidad y costo de una corrida."""
import json
import tempfile
import unittest
from pathlib import Path

from factory.quality_metrics import agent_cost_metrics, classify_line, correction_metrics, executed_tests_metrics, parse_diff

BODY = """CREATE OR REPLACE PACKAGE BODY X AS
  PROCEDURE PRC_A(P_RES IN OUT T_RES) IS
  BEGIN
    PRC_TRZ('ANTES');
    PRC_B(P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      RETURN;
    END IF;
  END PRC_A;
  FUNCTION FNC_C RETURN NUMBER IS
  BEGIN
    RETURN 2;
  END FNC_C;
END X;
"""
DIFF = """--- generado por el agente (output/parts)
+++ X.pkb actual
@@ -1,6 +1,9 @@
 CREATE OR REPLACE PACKAGE BODY X AS
   PROCEDURE PRC_A(P_RES IN OUT T_RES) IS
   BEGIN
+    PRC_TRZ('ANTES');
     PRC_B(P_RES);
+    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
+      RETURN;
+    END IF;
   END PRC_A;
@@ -8,3 +11,3 @@
   BEGIN
-    RETURN 1;
+    RETURN 2;
   END FNC_C;
"""


class QualityMetricsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.run = Path(self.tmp.name) / "F__X"
        (self.run / "output").mkdir(parents=True)
        (self.run / "logs").mkdir()

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def test_given_lines_when_classifying_then_trace_guard_and_logic(self) -> None:
        self.assertEqual(classify_line("    PRC_TRZ('x');"), "traza")
        self.assertEqual(classify_line("  IF NVL(V_RES.CODIGO, C_OK) <> C_OK THEN"), "guarda_error")
        self.assertEqual(classify_line("    V_X := 1;"), "logica")

    def test_given_diff_when_parsing_then_new_line_numbers_follow_hunk(self) -> None:
        hunks = parse_diff(DIFF)
        self.assertEqual([number for number, _ in hunks[0]["agregadas"]], [4, 6, 7, 8])
        self.assertEqual(hunks[1]["agregadas"], [(12, "logica")])
        self.assertEqual(hunks[1]["quitadas"], 1)

    def test_given_no_diff_when_measuring_then_not_present(self) -> None:
        self.assertEqual(correction_metrics(self.run), {"existe": False})

    def test_given_diff_when_measuring_then_trace_excluded_and_units_attributed(self) -> None:
        (self.run / "output" / "X.pkb").write_text(BODY, encoding="utf-8")
        (self.run / "output" / "correcciones_manuales.diff").write_text(DIFF, encoding="utf-8")
        result = correction_metrics(self.run)
        self.assertEqual(result["por_clase"], {"traza": 1, "guarda_error": 3, "logica": 1})
        self.assertEqual(result["por_unidad"], {"PRC_A": 3, "FNC_C": 1})
        self.assertEqual(result["unidades_cuerpo"], 2)
        self.assertEqual(result["unidades_tocadas"], 2)
        self.assertEqual(result["pct_cuerpo_manual"], round(100 * 4 / len(BODY.splitlines()), 1))

    def test_given_calls_when_measuring_cost_then_grouped_by_agent(self) -> None:
        entries = [
            {"agente": "factory-generate", "resultado": "ok", "segundos": 60},
            {"agente": "factory-generate", "resultado": "transitorio", "segundos": 30},
            {"agente": "factory-titles", "resultado": "error", "segundos": 30},
        ]
        (self.run / "logs" / "calls.jsonl").write_text("\n".join(json.dumps(e) for e in entries) + "\n", encoding="utf-8")
        result = agent_cost_metrics(self.run)
        self.assertEqual((result["llamadas"], result["fallidas"], result["pct_fallidas"], result["minutos"]), (3, 2, 67, 2.0))
        self.assertEqual(result["por_agente"]["factory-generate"]["transitorio"], 1)

    def test_given_executed_tests_when_measuring_then_ok_ratio(self) -> None:
        cases = [{"resultado": "OK"}, {"resultado": "OK"}, {"resultado": "FALLA"}]
        (self.run / "pruebas_ejecutadas.json").write_text(json.dumps(cases), encoding="utf-8")
        self.assertEqual(executed_tests_metrics(self.run)["pct_ok"], 67)


if __name__ == "__main__":
    unittest.main()
