"""Pruebas de la fase titulos: elementos, plan incremental, validación de la salida y ejecución con un agente simulado."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory import titles_phase  # noqa: E402
from factory.agent_runner import AgentError  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.titles_phase import (  # noqa: E402
    batch_size_for, batches_of, collect_items, fingerprint, normalize_title, plan_titles, run_titulos, validate_titles,
)

RULES = [
    {"id": "RN-001", "rn_propuesto": "RN-NEW-01", "aplica_a_paquete": True, "descripcion": "Regla uno.", "condicion": "A = 1"},
    {"id": "RN-002", "aplica_a_paquete": False, "descripcion": "Regla descartada.", "condicion": ""},
]
SUMMARY = {
    "TRIGGER:TRG_A": {
        "descripcion": "Valida.", "efecto_en_forma": "Rechaza",
        "reglas_implicitas": [{"descripcion": "Implícita.", "condicion": "B = 2", "tablas": ["T"], "fuente": "L1-L2"}],
    },
}


def fake_agent(call: object, validate: object) -> None:
    """Agente simulado: escribe 'Título <clave>' para cada elemento del lote y comprueba que la validación lo acepta."""
    target = call.target
    items = json.loads(target.with_name(target.name.replace(".out.", ".in.")).read_text(encoding="utf-8"))
    target.write_text(json.dumps({item["clave"]: f"Título {item['clave']}" for item in items}, ensure_ascii=False), encoding="utf-8")
    assert validate() == []


class TitlesPhaseTests(unittest.TestCase):
    """Fase completa sobre una carpeta temporal."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        for patcher in (
            mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir),
            mock.patch.object(titles_phase, "_refresh_documents"),
        ):
            patcher.start()
            self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")
        self.write("rules.json", RULES)
        self.write("objetos_bd_resumen.json", SUMMARY)

    def write(self, name: str, data: object) -> None:
        (self.run_dir / name).write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")

    def read(self, name: str) -> dict:
        return json.loads((self.run_dir / name).read_text(encoding="utf-8"))

    def test_items_cover_rules_implicit_rules_and_objects(self) -> None:
        items = collect_items(self.run_dir)
        self.assertEqual([(i["clave"], i["tipo"]) for i in items], [("RN-NEW-01", "regla"), ("RN-002", "regla"), ("OBJ-001", "implicita"), ("TRG_A", "objeto")])

    def test_repeated_keys_keep_the_first(self) -> None:
        self.write("objetos_bd_resumen.json", {"ROUTINE:P.F#1": SUMMARY["TRIGGER:TRG_A"], "ROUTINE:P.F#2": SUMMARY["TRIGGER:TRG_A"]})
        self.assertEqual([i["clave"] for i in collect_items(self.run_dir) if i["tipo"] == "objeto"], ["P.F"])

    def test_plan_requests_new_and_changed_but_keeps_manual_edits(self) -> None:
        items = collect_items(self.run_dir)
        titles = {"RN-NEW-01": "A mano", "RN-002": "Viejo", "OBJ-001": "Igual", "TRG_A": "Sin registro"}
        meta = {
            "RN-NEW-01": {"huella": "otra", "titulo": "Del agente"},
            "RN-002": {"huella": "otra", "titulo": "Viejo"},
            "OBJ-001": {"huella": fingerprint(items[2]), "titulo": "Igual"},
        }
        pending, kept = plan_titles(items, titles, meta, force=False)
        self.assertEqual([i["clave"] for i in pending], ["RN-002"])
        self.assertEqual(kept["RN-NEW-01"]["titulo"], "Del agente")
        self.assertEqual(kept["TRG_A"], {"huella": fingerprint(items[3]), "titulo": "Sin registro"})

    def test_force_requests_everything(self) -> None:
        items = collect_items(self.run_dir)
        pending, kept = plan_titles(items, {i["clave"]: "x" for i in items}, {}, force=True)
        self.assertEqual((len(pending), kept), (4, {}))

    def test_batches_group_by_kind_and_size(self) -> None:
        pending = [{"clave": f"R{n}", "tipo": "regla"} for n in range(5)] + [{"clave": "O", "tipo": "objeto"}]
        with mock.patch.object(titles_phase, "BATCH_MIN", 1), mock.patch.object(titles_phase, "BATCH_MAX", 2):
            self.assertEqual([[i["clave"] for i in b] for b in batches_of(pending, workers=1)], [["R0", "R1"], ["R2", "R3"], ["R4"], ["O"]])

    def test_batch_size_spreads_the_work_between_workers_within_limits(self) -> None:
        self.assertEqual(batch_size_for(1000, 12), 40)
        self.assertEqual(batch_size_for(240, 12), 20)
        self.assertEqual(batch_size_for(360, 12), 30)
        self.assertEqual(batch_size_for(3, 12), 20)

    def test_validation_catches_missing_extra_long_and_repeated(self) -> None:
        errors = validate_titles({"A": "x" * 101, "B": "Igual", "C": "Igual", "Z": "extra"}, ["A", "B", "C", "D"])
        text = " ".join(errors)
        for expected in ("D: falta", "Z: clave", "A: el título debe tener", "Título repetido"):
            self.assertIn(expected, text)
        self.assertEqual(validate_titles({"A": "Uno"}, ["A"]), [])
        self.assertEqual(validate_titles({"A": "x" * 100}, ["A"]), [])
        self.assertTrue(validate_titles(["no", "objeto"], ["A"]))

    def test_normalize_title(self) -> None:
        self.assertEqual(normalize_title("  Con   espacios.  "), "Con espacios")

    def test_run_writes_titles_and_is_incremental(self) -> None:
        with mock.patch.object(titles_phase, "run_with_validation", side_effect=fake_agent) as agent:
            run_titulos(self.params)
            self.assertEqual(agent.call_count, 3)
            self.assertEqual(self.read("reglas_titulos.json")["TRG_A"], "Título TRG_A")
            self.assertFalse((self.run_dir / "titulos_lotes").exists())
            run_titulos(self.params)
            self.assertEqual(agent.call_count, 3)

    def test_changed_description_is_retitled_and_manual_edit_survives(self) -> None:
        with mock.patch.object(titles_phase, "run_with_validation", side_effect=fake_agent) as agent:
            run_titulos(self.params)
            titles = self.read("reglas_titulos.json")
            titles["RN-NEW-01"] = "Editado a mano"
            self.write("reglas_titulos.json", titles)
            self.write("rules.json", [{**RULES[0], "descripcion": "Cambió"}, {**RULES[1], "descripcion": "Otra"}])
            run_titulos(self.params)
            self.assertEqual(agent.call_count, 4)
        final = self.read("reglas_titulos.json")
        self.assertEqual(final["RN-NEW-01"], "Editado a mano")
        self.assertEqual(final["RN-002"], "Título RN-002")

    def test_failed_batch_keeps_the_valid_ones(self) -> None:
        def flaky(call: object, validate: object) -> None:
            source = json.loads(call.target.with_name(call.target.name.replace(".out.", ".in.")).read_text(encoding="utf-8"))
            if source[0]["tipo"] == "implicita":
                raise AgentError("sin salida")
            fake_agent(call, validate)

        with mock.patch.object(titles_phase, "run_with_validation", side_effect=flaky):
            with self.assertRaises(AgentError):
                run_titulos(self.params)
        saved = self.read("reglas_titulos.json")
        self.assertIn("RN-NEW-01", saved)
        self.assertNotIn("OBJ-001", saved)

    def test_nothing_to_title_is_an_error(self) -> None:
        (self.run_dir / "rules.json").unlink()
        (self.run_dir / "objetos_bd_resumen.json").unlink()
        with self.assertRaises(FileNotFoundError):
            run_titulos(self.params)


if __name__ == "__main__":
    unittest.main()
