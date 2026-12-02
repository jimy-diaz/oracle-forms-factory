"""Pruebas del recorte del código de la forma en los briefs: nunca quita una línea citada y, si duda, deja la unidad entera."""
import unittest

from factory.brief_snippets import Citation, build_snippet, map_to_fmt, rule_citations

HEADER = "-- fuente: F_CLEAN.fmt L100-L299 | UNIDAD"


def unit(lines: int = 200) -> tuple[str, list[str]]:
    """Unidad de prueba: la línea i del código está en la línea 100 + i del .fmt; la 150 tiene un mensaje y un identificador."""
    code = ["DECLARE", "  V_X NUMBER;", "BEGIN"] + [f"  V_X := {i};" for i in range(3, lines)]
    if lines > 150:
        code[150] = "  MOSTRAR_MENSAJE('La poliza no existe en el sistema', 'E', TRUE); -- SES_NMRO_PLZA"
    fmt = [""] * 99 + code + [""] * 10
    return HEADER + "\n" + "\n".join(code), fmt


class TestBriefSnippets(unittest.TestCase):
    def test_given_full_mode_when_building_then_text_unchanged(self) -> None:
        text, fmt = unit()
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 299), [Citation(120, 125)], fmt, "completo")
        self.assertEqual(snippet.text, text)
        self.assertTrue(snippet.complete)

    def test_given_short_unit_when_compact_then_complete(self) -> None:
        text, fmt = unit(60)
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 159), [Citation(110, 112)], fmt, "compacto")
        self.assertTrue(snippet.complete)

    def test_given_bounded_citation_when_compact_then_header_range_and_marker(self) -> None:
        text, fmt = unit()
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 299), [Citation(200, 202)], fmt, "compacto")
        self.assertFalse(snippet.complete)
        self.assertIn("DECLARE", snippet.text)
        for i in range(99, 104):
            self.assertIn(f"V_X := {i};", snippet.text)
        self.assertNotIn("V_X := 40;", snippet.text)
        self.assertIn("líneas omitidas: sources/pack/u.pl", snippet.text)

    def test_given_whole_unit_citation_with_message_when_compact_then_keeps_anchor(self) -> None:
        text, fmt = unit()
        rule = {"condicion": "", "mensaje": "La poliza no existe en el sistema"}
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 299), rule_citations(rule, [(100, 299)]), fmt, "compacto")
        self.assertFalse(snippet.complete)
        self.assertIn("La poliza no existe", snippet.text)

    def test_given_whole_unit_citation_without_anchor_when_compact_then_complete(self) -> None:
        text, fmt = unit()
        rule = {"condicion": "ALGO_QUE_NO_ESTA", "mensaje": None}
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 299), rule_citations(rule, [(100, 299)]), fmt, "compacto")
        self.assertTrue(snippet.complete)

    def test_given_fmt_that_does_not_match_when_compact_then_complete(self) -> None:
        text, _ = unit()
        snippet = build_snippet("UNIDAD", text, "u.pl", (100, 299), [Citation(200, 202)], ["otra cosa"] * 400, "compacto")
        self.assertTrue(snippet.complete)

    def test_given_pack_without_blank_lines_when_mapping_then_follows_content(self) -> None:
        fmt = ["", "BEGIN", "", "  X := 1;", "", "END;"]
        self.assertEqual(map_to_fmt(["BEGIN", "  X := 1;", "END;"], fmt, 1, 6), [2, 4, 6])


if __name__ == "__main__":
    unittest.main()
