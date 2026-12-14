"""Lógica sin base de datos de tools/referencia_historica.py: familias, selección, comparación e informe."""
import importlib.util
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("referencia_historica", ROOT / "tools" / "referencia_historica.py")
ref = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(ref)


def _traits(**overrides: object) -> dict:
    """Rasgos de un aviso colectivo vigente de 1 periodo, con los cambios pedidos."""
    base = {"tipo_poliza": "C", "riesgo_vigente": 1, "desde_vigente": "2025-01-01", "mora": "2026-10-01", "max_periodos": 1,
            "conceptos_recuperacion": 0, "dias_desfase": None, "avisos_posteriores": 0}
    return {**base, **overrides}


def _reference() -> dict:
    """Referencia con canon (01) de 2 periodos y recuperación (RE01) de 1."""
    return {"siniestro": 1, "familia": "recuperacion", "mora": "2026-09-01", "modificado_despues": False,
            "aviso": {"avisado": 4317000.0, "constituido": 2878000.0},
            "conceptos": [{"concepto": "01", "periodos": 2, "avisado": 2878000.0, "constituido": 2878000.0,
                           "desde": "2026-10-01", "hasta": "2026-11-30"},
                          {"concepto": "RE01", "periodos": 1, "avisado": 1439000.0, "constituido": 0.0,
                           "desde": "2026-09-01", "hasta": "2026-09-30"}]}


def _values(**overrides: str) -> dict:
    """Salida del paquete que coincide con _reference()."""
    values = {"FCHA_MRA": "2026-09-01", "CONCEPTOS": "2",
              "CONCEPTOS(1).CNCPTO_VLOR": "01", "CONCEPTOS(1).PRDOS": "2", "CONCEPTOS(1).VLOR_AVSDO": "2878000",
              "CONCEPTOS(1).VLOR_CNSTTDO": "2878000", "CONCEPTOS(1).FCHA_DSDE1": "2026-10-01", "CONCEPTOS(1).FCHA_HSTA1": "2026-10-31",
              "CONCEPTOS(1).FCHA_HSTA2": "2026-11-30",
              "CONCEPTOS(2).CNCPTO_VLOR": "RE01", "CONCEPTOS(2).PRDOS": "1", "CONCEPTOS(2).VLOR_AVSDO": "1439000",
              "CONCEPTOS(2).VLOR_CNSTTDO": "0", "CONCEPTOS(2).FCHA_DSDE1": "2026-09-01", "CONCEPTOS(2).FCHA_HSTA1": "2026-09-30"}
    return {**values, **overrides}


class TestFamilies(unittest.TestCase):
    def test_given_desfase_and_more_traits_when_classifying_then_desfase_wins(self) -> None:
        self.assertEqual(ref.family_of(_traits(dias_desfase=15, max_periodos=3, riesgo_vigente=0)), "desfase")

    def test_given_each_trait_when_classifying_then_family_matches(self) -> None:
        self.assertEqual(ref.family_of(_traits(max_periodos=3)), "recorte")
        self.assertEqual(ref.family_of(_traits(riesgo_vigente=0)), "retirada")
        self.assertEqual(ref.family_of(_traits(desde_vigente="2026-10-15")), "mora_anterior_vigencia")
        self.assertEqual(ref.family_of(_traits(tipo_poliza="I")), "individual")
        self.assertEqual(ref.family_of(_traits(conceptos_recuperacion=2)), "recuperacion")
        self.assertEqual(ref.family_of(_traits(max_periodos=2)), "vigente_2_periodos")
        self.assertEqual(ref.family_of(_traits()), "vigente_1_periodo")

    def test_given_rows_when_picking_then_limits_per_family_and_skips_later_notices(self) -> None:
        rows = [_traits(), _traits(), _traits(avisos_posteriores=1), _traits(max_periodos=None), _traits(max_periodos=2)]
        picked = ref.pick_by_family(rows, per_family=1)
        self.assertEqual([item["familia"] for item in picked], ["vigente_1_periodo", "vigente_2_periodos"])


class TestCompare(unittest.TestCase):
    def test_given_matching_output_when_comparing_then_coincide(self) -> None:
        result = ref.compare_reference(_reference(), 0, _values())
        self.assertEqual(result["estado"], "coincide", result["diferencias"])

    def test_given_rejection_code_when_comparing_then_no_reproducible(self) -> None:
        result = ref.compare_reference(_reference(), 1102, {})
        self.assertEqual((result["estado"], result["codigo"]), ("no_reproducible", 1102))

    def test_given_other_periods_and_value_when_comparing_then_lists_each_difference(self) -> None:
        result = ref.compare_reference(_reference(), 0, _values(**{"CONCEPTOS(1).PRDOS": "3", "CONCEPTOS(1).VLOR_AVSDO": "4317000"}))
        fields = {(diff["concepto"], diff["campo"]) for diff in result["diferencias"]}
        self.assertEqual(result["estado"], "difiere")
        self.assertIn(("01", "PRDOS"), fields)
        self.assertIn(("01", "VLOR_AVSDO"), fields)
        self.assertIn(("(aviso)", "SUMA_VLOR_AVSDO"), fields)

    def test_given_rounding_under_one_peso_when_comparing_then_coincide(self) -> None:
        result = ref.compare_reference(_reference(), 0, _values(**{"CONCEPTOS(1).VLOR_AVSDO": "2878000,4"}))
        self.assertEqual(result["estado"], "coincide", result["diferencias"])

    def test_given_missing_and_extra_concept_when_comparing_then_both_reported(self) -> None:
        result = ref.compare_reference(_reference(), 0, _values(**{"CONCEPTOS(2).CNCPTO_VLOR": "02"}))
        fields = {(diff["concepto"], diff["forma"], diff["paquete"]) for diff in result["diferencias"]}
        self.assertIn(("RE01", "presente", "ausente"), fields)
        self.assertIn(("02", "ausente", "presente"), fields)


class TestHelpers(unittest.TestCase):
    def test_given_pair_text_when_parsing_then_returns_claim_and_target(self) -> None:
        self.assertEqual(ref.parse_pair("2026101482=9000001"), (2026101482, {"solicitud": 9000001}))
        self.assertEqual(ref.parse_pair("2026101482=9000001:2501:40"),
                         (2026101482, {"solicitud": 9000001, "sucursal": 2501, "compania": 40}))

    def test_given_bad_pair_when_parsing_then_raises(self) -> None:
        for text in ("x=1", "1=", "1=2:3", "1=2:a:3"):
            with self.assertRaises(ValueError, msg=text):
                ref.parse_pair(text)

    def test_given_concepts_touched_days_later_when_checking_then_modified(self) -> None:
        concepts = [{"modificado": "2026-11-17"}, {"modificado": "2026-11-25"}]
        self.assertTrue(ref.modified_after_entry(concepts, None))
        self.assertFalse(ref.modified_after_entry([{"modificado": "2026-11-17"}], {"modificado": "2026-11-18"}))

    def test_given_comparisons_when_rendering_then_report_counts_by_family(self) -> None:
        rows = [{"siniestro": 1, "familia": "recuperacion", "solicitud_probada": 9, "modificado_despues": True,
                 "resultado": ref.compare_reference(_reference(), 0, _values(**{"CONCEPTOS(1).PRDOS": "3"}))},
                {"siniestro": 2, "familia": "retirada", "solicitud_probada": 8, "modificado_despues": False,
                 "resultado": ref.compare_reference(_reference(), 1102, {})}]
        report = ref.render_report(rows, "2026-12-14")
        self.assertIn("| recuperacion | 0 | 1 | 0 |", report)
        self.assertIn("| retirada | 0 | 0 | 1 |", report)
        self.assertIn("1102: 1", report)
        self.assertIn("| 1 | 9 | recuperacion | sí | 01 | PRDOS | 2 | 3 |", report)


if __name__ == "__main__":
    unittest.main()
