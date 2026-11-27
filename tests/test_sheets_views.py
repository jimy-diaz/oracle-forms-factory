"""Pruebas de las vistas Resumen y Completo de las reglas para hojas de cálculo."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.sheets_views import FULL_HEADERS, SUMMARY_HEADERS, build_views, load_views, neutralize  # noqa: E402


def make_rule(label: str, order: int, **extra: object) -> dict:
    """Regla clasificada mínima."""
    base = {
        "id": f"R-{order:03d}", "rn_propuesto": label, "orden": order, "aplica_a_paquete": True, "modo_aplicacion": "directa",
        "tipo": "validacion_campo", "confianza": "alta", "descripcion": f"Regla {label}. Segunda frase.", "condicion": "A = 1",
        "origen": "TRIGGER (X)", "fuente": "fmt:L1-L2", "tablas": ["PLZAS", "CRTFCDOS"], "novedades": ["F1", "F2"],
        "motivo": "", "regla_api": None, "vigente": True, "en_catalogo_doc": False,
    }
    return {**base, **extra}


class BuildViewsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.rules = [
            make_rule("RN-002", 2),
            make_rule("RN-001", 1),
            make_rule("RN-X", 3, aplica_a_paquete=False, motivo="Es de pantalla", id="R-003"),
        ]
        self.summary, self.full = build_views(self.rules, {})

    def test_summary_has_only_applicable_rules_and_full_has_all(self) -> None:
        self.assertEqual(len(self.summary.rows), 2)
        self.assertEqual(len(self.full.rows), 3)

    def test_rows_are_ordered_by_orden(self) -> None:
        self.assertEqual([row[0] for row in self.summary.rows], ["RN-001", "RN-002"])

    def test_discarded_rule_appears_only_in_full_with_reason_and_label_by_id(self) -> None:
        discarded = self.full.rows[2]
        self.assertEqual(discarded[0], "R-003")
        self.assertEqual(discarded[FULL_HEADERS.index("Aplica")], "No")
        self.assertEqual(discarded[FULL_HEADERS.index("Motivo de descarte")], "Es de pantalla")

    def test_lists_are_flattened_to_text(self) -> None:
        row = self.summary.rows[0]
        self.assertEqual(row[SUMMARY_HEADERS.index("Funcionalidades")], "F1, F2")
        self.assertEqual(row[SUMMARY_HEADERS.index("Tablas")], "PLZAS, CRTFCDOS")

    def test_every_row_matches_its_headers(self) -> None:
        for table in (self.summary, self.full):
            self.assertTrue(all(len(row) == len(table.headers) for row in table.rows))

    def test_booleans_are_shown_as_si_no(self) -> None:
        row = self.full.rows[0]
        self.assertEqual(row[FULL_HEADERS.index("Vigente")], "Sí")
        self.assertEqual(row[FULL_HEADERS.index("En catálogo")], "No")


class TitleTest(unittest.TestCase):
    def test_title_comes_from_the_first_sentence_of_the_description(self) -> None:
        summary, _ = build_views([make_rule("RN-001", 1)], {})
        self.assertEqual(summary.rows[0][1], "Regla RN-001")

    def test_hand_written_title_wins(self) -> None:
        summary, _ = build_views([make_rule("RN-001", 1)], {"RN-001": "Título del equipo"})
        self.assertEqual(summary.rows[0][1], "Título del equipo")

    def test_rule_without_description_gets_an_empty_title(self) -> None:
        summary, _ = build_views([make_rule("RN-001", 1, descripcion="")], {})
        self.assertEqual(summary.rows[0][1], "")


class NeutralizeTest(unittest.TestCase):
    def test_formula_prefixes_are_escaped(self) -> None:
        for dangerous in ("=cmd|' /C calc'!A0", "+1+1", "-2+3", "@SUM(A1)"):
            self.assertEqual(neutralize(dangerous), f"'{dangerous}")

    def test_normal_text_is_kept(self) -> None:
        self.assertEqual(neutralize("  Valida la póliza "), "Valida la póliza")

    def test_none_becomes_empty(self) -> None:
        self.assertEqual(neutralize(None), "")

    def test_formula_inside_a_list_is_escaped_after_joining(self) -> None:
        self.assertEqual(neutralize(["=A1", "B"]), "'=A1, B")

    def test_malicious_description_is_escaped_in_the_view(self) -> None:
        _, full = build_views([make_rule("RN-001", 1, descripcion="=HYPERLINK(\"http://x\")")], {})
        self.assertTrue(full.rows[0][FULL_HEADERS.index("Descripción")].startswith("'="))


class LoadViewsTest(unittest.TestCase):
    def test_reads_rules_and_hand_written_titles_from_the_run(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run_dir = Path(tmp)
            (run_dir / "rules.json").write_text(json.dumps([make_rule("RN-001", 1)]), encoding="utf-8")
            (run_dir / "reglas_titulos.json").write_text(json.dumps({"RN-001": "Mi título"}), encoding="utf-8")
            summary, full = load_views(run_dir)
        self.assertEqual(summary.rows[0][1], "Mi título")
        self.assertEqual(len(full.rows), 1)

    def test_missing_rules_raises_a_clear_error(self) -> None:
        with tempfile.TemporaryDirectory() as tmp, self.assertRaises(FileNotFoundError) as caught:
            load_views(Path(tmp))
        self.assertIn("extract y classify", str(caught.exception))


if __name__ == "__main__":
    unittest.main()
