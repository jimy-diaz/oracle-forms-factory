"""Pruebas de los documentos de reglas: títulos cortos, anclas, trazabilidad y coherencia entre el resumen y el detalle."""
import re
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.rule_titles import TITLE_MAX, load_overrides, rule_label, rule_title, short_title, slugify  # noqa: E402
from factory.rules_detail_doc import decision_references, render_rules_detail, trace_references  # noqa: E402
from factory.rules_doc import render_rules_summary  # noqa: E402

LINK_RE = re.compile(r"\]\(DETALLE_REGLAS\.md#([a-z0-9-]+)\)")


def make_rule(label: str, order: int, **extra: object) -> dict:
    """Regla clasificada mínima."""
    base = {
        "id": f"R-{order:03d}", "rn_propuesto": label, "orden": order, "aplica_a_paquete": True, "modo_aplicacion": "directa",
        "tipo": "validacion_campo", "confianza": "alta", "descripcion": f"Regla {label}. Segunda frase.", "condicion": "A = 1",
        "mensaje": None, "origen": "TRIGGER (X)", "fuente": "fmt:L1-L2", "tablas": ["PLZAS"], "novedades": ["F1"], "motivo": "Porque sí",
        "regla_api": None, "vigente": True,
    }
    return {**base, **extra}


class ShortTitleTest(unittest.TestCase):
    def test_takes_first_sentence_without_final_period(self) -> None:
        self.assertEqual(short_title("Valida la póliza. Si no existe rechaza la solicitud."), "Valida la póliza")

    def test_does_not_cut_inside_abbreviation_followed_by_lowercase(self) -> None:
        self.assertEqual(short_title("Usa tablas, p.ej. PLZAS y CRTFCDOS, para validar."), "Usa tablas, p.ej. PLZAS y CRTFCDOS, para validar")

    def test_long_sentence_is_cut_at_a_comma_and_marked(self) -> None:
        text = "Al validar el valor avisado se consulta el tipo del concepto en la tabla del producto para el ramo del aviso, y si no existe muestra un error"
        title = short_title(text)
        self.assertLessEqual(len(title), TITLE_MAX)
        self.assertTrue(title.endswith("…"))
        self.assertNotIn(",…", title)

    def test_cut_never_leaves_an_open_parenthesis(self) -> None:
        text = "Se carga la dirección de riesgo (DIV_PLTCA, SES_DRCCION, ESTRTO, NOM_CDAD, DI_AREA, OTRA_COLUMNA_LARGA, OTRA_COLUMNA_MAS_LARGA) desde la tabla vigente"
        self.assertEqual(short_title(text), "Se carga la dirección de riesgo…")

    def test_long_sentence_without_separators_is_cut_at_a_space(self) -> None:
        title = short_title("palabra " * 40)
        self.assertLessEqual(len(title), TITLE_MAX)
        self.assertTrue(title.endswith("palabra…"))

    def test_empty_description_gives_empty_title(self) -> None:
        self.assertEqual(short_title(None), "")
        self.assertEqual(short_title("   "), "")


class LabelAndSlugTest(unittest.TestCase):
    def test_slug_matches_the_dashboard_rule(self) -> None:
        self.assertEqual(slugify("RN-NEW-06"), "rn-new-06")
        self.assertEqual(slugify("RN-043-SES · Valida dirección"), "rn-043-ses-valida-direccion")
        self.assertEqual(slugify("Estandarización"), "estandarizacion")

    def test_discarded_rule_uses_its_id_because_its_rn_repeats(self) -> None:
        applicable = make_rule("RN-044", 1)
        discarded = make_rule("RN-044", 2, aplica_a_paquete=False, modo_aplicacion="descartada")
        self.assertEqual(rule_label(applicable), "RN-044")
        self.assertEqual(rule_label(discarded), "R-002")

    def test_override_wins_over_description(self) -> None:
        rule = make_rule("RN-001", 1)
        self.assertEqual(rule_title(rule, {"RN-001": "Título a mano"}), "Título a mano")
        self.assertEqual(rule_title(rule, {}), "Regla RN-001")

    def test_invalid_overrides_file_is_rejected(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            (Path(folder) / "reglas_titulos.json").write_text('["no es un objeto"]', encoding="utf-8")
            with self.assertRaises(ValueError):
                load_overrides(Path(folder))


class TraceTest(unittest.TestCase):
    def test_decisions_are_mapped_to_the_rules_they_cite(self) -> None:
        text = "### DA-08: cliente restringido (D-08)\n- Se rechaza RN-NEW-22 y RN-001.\n\n### DA-09: cobro\n- Se omite RN-NEW-83 y RN-NEW-22.\n"
        refs = decision_references(text)
        self.assertEqual(refs["RN-NEW-22"], ["DA-08: cliente restringido (D-08)", "DA-09: cobro"])
        self.assertEqual(refs["RN-001"], ["DA-08: cliente restringido (D-08)"])

    def test_trace_collects_design_and_decisions(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            run = Path(folder)
            (run / "design.json").write_text(
                '{"procedimientos": [{"nombre": "PRC_A", "reglas": ["RN-001"]}], '
                '"decisiones_abiertas": [{"id": "D-01", "pregunta": "¿Qué hacer?", "reglas": ["RN-001"]}]}', encoding="utf-8")
            (run / "decisiones_aprobador.md").write_text("### DA-01: algo\nCita RN-001.\n", encoding="utf-8")
            trace = trace_references(run)["RN-001"]
        self.assertEqual(trace["procedimientos"], ["PRC_A"])
        self.assertEqual(trace["preguntas"], ["D-01: ¿Qué hacer?"])
        self.assertEqual(trace["decisiones"], ["DA-01: algo"])

    def test_trace_without_files_is_empty(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            self.assertEqual(trace_references(Path(folder)), {})


class DocumentsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.rules = [
            make_rule("RN-001", 1, novedades=["F1"]),
            make_rule("RN-002", 2, novedades=["F2", "F3"], modo_aplicacion="adaptada", regla_api="En la API se rechaza. Más texto.", confianza="media"),
            make_rule("RN-NEW-03", 3, novedades=["F2"], condicion="SELECT 1\nFROM DUAL"),
            make_rule("RN-002", 4, aplica_a_paquete=False, modo_aplicacion="descartada", novedades=["F1"], motivo="Es de pantalla."),
        ]
        scope = ("F1", "F2", "F3")
        self.summary = render_rules_summary("FORMA", "PKG_X", scope, "vigente", self.rules, ["DA-01: algo"], {})
        self.detail = render_rules_detail("FORMA", "PKG_X", scope, self.rules, {}, {"RN-001": {"procedimientos": ["PRC_A"], "preguntas": [], "decisiones": []}})

    def test_summary_lists_every_rule_with_title_and_link(self) -> None:
        self.assertIn("[RN-001](DETALLE_REGLAS.md#rn-001) | Regla RN-001 |", self.summary)
        self.assertIn("## 2. Reglas que aplican", self.summary)
        self.assertIn("### F2 (2)", self.summary)

    def test_summary_shows_secondary_scopes(self) -> None:
        row = next(line for line in self.summary.splitlines() if line.startswith("| [RN-002]"))
        self.assertTrue(row.rstrip(" |").endswith("F3"))

    def test_every_summary_link_points_to_a_card_in_the_detail(self) -> None:
        headings = {slugify(match.group(1)) for match in re.finditer(r"(?m)^### (.+)$", self.detail)}
        for anchor in LINK_RE.findall(self.summary):
            self.assertTrue(any(h == anchor or h.startswith(anchor + "-") for h in headings), anchor)

    def test_repeated_rn_of_a_discarded_rule_does_not_collide(self) -> None:
        self.assertIn("(DETALLE_REGLAS.md#r-004)", self.summary)
        self.assertEqual(self.detail.count("### RN-002 ·"), 1)
        self.assertIn("### R-004 ·", self.detail)

    def test_detail_has_condition_block_and_trace(self) -> None:
        self.assertIn("```sql\nSELECT 1\nFROM DUAL\n```", self.detail)
        self.assertIn("**Se implementa en:** `PRC_A`", self.detail)
        self.assertIn("**En la API:** En la API se rechaza.", self.detail)

    def test_adapted_section_shows_one_sentence_of_the_api_rule(self) -> None:
        self.assertIn("En la API se rechaza", self.summary)
        self.assertNotIn("Más texto", self.summary)


if __name__ == "__main__":
    unittest.main()
