"""Conversión de markdown y armado del HTML de tools/generar_pdf_pruebas_qa.py (sin navegador ni base)."""
import importlib.util
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
_spec = importlib.util.spec_from_file_location("generar_pdf_pruebas_qa", ROOT / "tools" / "generar_pdf_pruebas_qa.py")
pdf = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(pdf)


class TestMarkdown(unittest.TestCase):
    def test_given_metadata_block_when_parsing_then_separates_known_keys(self) -> None:
        meta, body = pdf.parse_document("---\ntitulo: Liquidación\nestado: Borrador\notra: x\n---\n## 1. Hola\n")
        self.assertEqual(meta, {"titulo": "Liquidación", "estado": "Borrador"})
        self.assertEqual(body.strip(), "## 1. Hola")

    def test_given_supported_blocks_when_converting_then_html_elements(self) -> None:
        text = ("## 1. Cómo probar\n\nTexto con `código` y **negrita**.\n\n| A | B |\n|---|---|\n| 1 | 2 |\n\n"
                "- uno\n- dos\n\n```sql\nSELECT 1 FROM DUAL;\n```\n\n> [!PELIGRO] Cuidado\n> No confirmes.\n")
        headings: list = []
        html = pdf.markdown_to_html(text, headings, set())
        self.assertIn('<h2 id="1-como-probar">', html)
        self.assertIn("<code>código</code>", html)
        self.assertIn("<strong>negrita</strong>", html)
        self.assertIn("<th>A</th>", html)
        self.assertIn("<td>2</td>", html)
        self.assertIn("<li>dos</li>", html)
        self.assertIn('data-lang="sql"', html)
        self.assertIn('class="callout callout--peligro"', html)
        self.assertEqual(headings, [(2, "1. Cómo probar", "1-como-probar")])

    def test_given_html_in_text_when_converting_then_escaped(self) -> None:
        html = pdf.markdown_to_html("<script>alert(1)</script>", [], set())
        self.assertNotIn("<script>", html)
        self.assertIn("&lt;script&gt;", html)

    def test_given_repeated_heading_when_slugging_then_unique_ids(self) -> None:
        used: set = set()
        self.assertEqual(pdf.slug("Escenarios", used), "escenarios")
        self.assertEqual(pdf.slug("Escenarios", used), "escenarios-2")


class TestBuild(unittest.TestCase):
    def test_given_missing_chapter_when_building_then_pending_part_and_cover(self) -> None:
        chapters = [{"paquete": "PKG_A", "titulo": "Paquete A", "meta": {"estado": "Revisado", "revisado_por": "jidiaz",
                                                                        "fecha_revision": "2026-12-14"},
                     "cuerpo": "## 1. Uno\n\nTexto.\n", "existe": True},
                    {"paquete": "PKG_B", "titulo": "Paquete B", "meta": {}, "cuerpo": "", "existe": False}]
        html = pdf.build_html("FORMA_X", chapters, today="2026-12-14")
        self.assertIn("Forma FORMA_X", html)
        self.assertIn("Revisado por jidiaz el 2026-12-14", html)
        self.assertIn("Pendiente de redacción", html)
        self.assertIn("Mixto (ver cada parte)", html)
        self.assertIn('href="#1-uno"', html)


if __name__ == "__main__":
    unittest.main()
