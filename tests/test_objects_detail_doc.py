"""Pruebas del resumen y la ficha por objeto de los documentos de objetos de base de datos."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.objects_detail_doc import numbered_rules, object_anchor, render_objects_detail  # noqa: E402
from factory.objects_doc import render_objects  # noqa: E402
from factory.objects_summary_phase import _proposals  # noqa: E402
from factory.rule_titles import slugify  # noqa: E402


def record(kind: str, **changes: object) -> dict:
    """Registro mínimo de un objeto de objetos_bd.json."""
    base = {
        "tipo": kind, "nombre": "X", "paquete": "", "tabla": "T1", "momento": "BEFORE", "eventos": ["UPDATE"], "columnas_de": [], "por_fila": True,
        "cuando": "", "estado": "ENABLED", "nivel": 0, "aridad": 0, "autonoma": False, "visibilidad": "publica", "limites": "",
        "escrituras": [{"operacion": "INSERT", "tabla": "T2"}], "lecturas": [], "llamadas": [], "transacciones": [], "errores": [],
        "columnas_nuevas_asignadas": [], "usa_user": False, "fuente": {"archivo": "Triggers/X.trg", "linea_inicio": 1, "linea_fin": 9, "origen": "repo", "modificado": "-"},
    }
    return {**base, **changes}


def sample_data() -> dict:
    """Corrida con un trigger, una rutina y un objeto de resumen que ya no está en el análisis."""
    return {
        "forma": "FORMA", "generado": "hoy", "repositorio": "repo", "profundidad": 2, "no_analizados": [], "escrituras_forma": [], "cascada": [],
        "objetos": {"TRIGGER:TRG_A": record("trigger", nombre="TRG_A"), "ROUTINE:PKG.RUT": record("routine", nombre="RUT", paquete="PKG", tabla=None)},
    }


def summary(*rules: str) -> dict:
    """Resumen del agente con una regla implícita por texto."""
    return {
        "descripcion": "Valida el estado. Luego audita.", "efecto_en_forma": "Rechaza con -20001",
        "reglas_implicitas": [{"descripcion": text, "condicion": "A = 1", "tablas": ["T2"], "fuente": "L1-L2"} for text in rules],
    }


class ObjectsDetailTests(unittest.TestCase):
    """Numeración, enlaces y títulos de los documentos de objetos."""

    def setUp(self) -> None:
        self.summaries = {"TRIGGER:TRG_A": summary("Regla uno.", "Regla dos."), "ROUTINE:PKG.RUT": summary("Regla tres."), "TRIGGER:VIEJO": summary("Regla vieja.")}

    def test_rule_ids_follow_the_order_of_the_proposals_file(self) -> None:
        proposals = _proposals(sample_data() | {"objetos": {k: record("trigger") for k in self.summaries}}, self.summaries)
        self.assertEqual([item["id"] for item in numbered_rules(self.summaries)], [p["id"] for p in proposals])
        self.assertEqual(proposals[0]["id"], "OBJ-001")

    def test_summary_links_every_object_and_rule_to_its_card(self) -> None:
        text = render_objects(sample_data(), self.summaries)
        self.assertIn("## 8. Resumen funcional de los objetos", text)
        self.assertIn("## 9. Reglas implícitas propuestas", text)
        self.assertIn("(DETALLE_OBJETOS_BD.md#trg-a)", text)
        self.assertIn("(DETALLE_OBJETOS_BD.md#obj-004)", text)
        self.assertIn("## 10. Limitaciones", text)

    def test_summary_without_agent_keeps_the_old_numbering(self) -> None:
        text = render_objects(sample_data(), None)
        self.assertNotIn("Reglas implícitas propuestas", text)
        self.assertIn("## 8. Limitaciones", text)

    def test_detail_has_one_card_per_object_and_rule(self) -> None:
        text = render_objects_detail(sample_data(), self.summaries)
        for heading in ("### TRG_A", "### PKG.RUT", "### VIEJO", "#### OBJ-002 · Regla uno", "#### OBJ-004 · Regla vieja"):
            self.assertIn(heading, text)
        self.assertIn("Fuera del análisis actual", text)
        self.assertIn("**Escribe:** `INSERT T2`", text)

    def test_title_override_replaces_the_derived_one(self) -> None:
        text = render_objects(sample_data(), self.summaries, {"OBJ-002": "Título a mano", "TRG_A": "Trigger a mano"})
        self.assertIn("Título a mano", text)
        self.assertIn("Trigger a mano", text)

    def test_detail_without_summary_only_has_facts(self) -> None:
        text = render_objects_detail(sample_data(), None)
        self.assertIn("Aún no se ejecutó `objetos_resumen`", text)
        self.assertNotIn("Qué hace", text)

    def test_anchor_matches_the_heading_slug_prefix(self) -> None:
        self.assertTrue(slugify("TRG_A").startswith(object_anchor("TRIGGER:TRG_A")))
        self.assertEqual(object_anchor("ROUTINE:PKG.RUT#2"), "pkg-rut")


if __name__ == "__main__":
    unittest.main()
