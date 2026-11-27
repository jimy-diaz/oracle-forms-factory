"""Pruebas de la validación de la salida del agente de resumen y de la preparación de sus lotes."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.config import RunParams  # noqa: E402
from factory.db_sources import DbSources  # noqa: E402
from factory.objects_phase import _Builder  # noqa: E402
from factory.objects_schema import validate_summary  # noqa: E402
from factory.objects_summary_phase import _batches, _proposals, _write_batch, select_objects  # noqa: E402
from test_objects_phase import make_repository  # noqa: E402


class SummaryTests(unittest.TestCase):
    """Validación contra hechos y preparación de lotes con el repositorio sintético."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name)
        make_repository(self.root)
        self.sources = DbSources(self.root)
        builder = _Builder(self.sources, {}, {}, 2)
        builder.seed_triggers({"T1": {"UPDATE"}})
        builder.seed_routines([("PKG_Z.PUBLICA", "forma")], "forma")
        builder.run()
        self.data = {"objetos": builder.objects}

    @staticmethod
    def item(key: str, **changes: object) -> dict:
        base = {
            "objeto": key, "descripcion": "Hace algo.", "efecto_en_forma": "Sin efecto visible para el usuario",
            "reglas_implicitas": [{"descripcion": "Escribe T2.", "condicion": "siempre", "tablas": ["T2"], "fuente": "L2-L2"}],
        }
        return {**base, **changes}

    def test_valid_output(self) -> None:
        errors = validate_summary([self.item("TRIGGER:TRG_A")], ["TRIGGER:TRG_A"], self.data["objetos"])
        self.assertEqual(errors, [])

    def test_missing_extra_and_repeated_objects(self) -> None:
        items = [self.item("TRIGGER:TRG_A"), self.item("TRIGGER:TRG_A"), self.item("TRIGGER:OTRO")]
        errors = validate_summary(items, ["TRIGGER:TRG_A", "TRIGGER:TRG_B"], self.data["objetos"])
        self.assertTrue(any("TRG_B: falta" in e for e in errors))
        self.assertTrue(any("TRG_A: no pertenece al lote o está repetido" in e for e in errors))
        self.assertTrue(any("OTRO" in e for e in errors))

    def test_table_and_lines_must_exist_in_the_facts(self) -> None:
        rule = {"descripcion": "x", "condicion": "y", "tablas": ["INVENTADA"], "fuente": "L1-L99"}
        errors = validate_summary([self.item("TRIGGER:TRG_A", reglas_implicitas=[rule])], ["TRIGGER:TRG_A"], self.data["objetos"])
        self.assertTrue(any("INVENTADA" in e for e in errors))
        self.assertTrue(any("fuera de las líneas" in e for e in errors))

    def test_extra_fields_and_empty_texts_are_rejected(self) -> None:
        errors = validate_summary([self.item("TRIGGER:TRG_A", descripcion=" ", extra=1)], ["TRIGGER:TRG_A"], self.data["objetos"])
        self.assertTrue(any("'extra' no permitido" in e for e in errors))
        self.assertTrue(any("'descripcion'" in e for e in errors))

    def test_selection_keeps_triggers_and_entry_routines(self) -> None:
        keys = select_objects(self.data)
        self.assertIn("TRIGGER:TRG_A", keys)
        self.assertIn("ROUTINE:PKG_Z.PUBLICA#1", keys)
        self.assertNotIn("ROUTINE:PKG_Z.PRIVADA#1", keys)
        self.assertEqual([len(b) for b in _batches([str(n) for n in range(13)])], [6, 6, 1])

    def test_batch_brief_and_numbered_code(self) -> None:
        params = RunParams(forma="FORMA_PRUEBA", alcance=("AC",), paquete="PKG_PRUEBA")
        params_dir = Path(self._tmp.name) / "run"
        object.__setattr__(params, "forma", "FORMA_PRUEBA")
        keys = ["TRIGGER:TRG_A"]
        # el lote escribe bajo FACTORY_ROOT/runs: se redirige con una subclase mínima
        class _Params(RunParams):
            @property
            def run_dir(self) -> Path:
                return params_dir

        local = _Params(forma="F", alcance=("AC",), paquete="P")
        _write_batch(local, self.data, self.sources, 1, keys)
        brief = (params_dir / "briefs" / "objetos_b1_brief.md").read_text(encoding="utf-8")
        self.assertIn("## TRIGGER:TRG_A", brief)
        self.assertIn("Escribe: INSERT T2", brief)
        code = next((params_dir / "objetos_bd_codigo").glob("TRIGGER__TRG_A.sql")).read_text(encoding="utf-8")
        self.assertIn("     2| BEGIN INSERT INTO T2", code)

    def test_proposals_get_ids_and_provenance(self) -> None:
        summaries = {"TRIGGER:TRG_A": {k: v for k, v in self.item("TRIGGER:TRG_A").items() if k != "objeto"}}
        proposals = _proposals(self.data, summaries)
        self.assertEqual((proposals[0]["id"], proposals[0]["objeto"], proposals[0]["archivo"]), ("OBJ-001", "TRG_A", "Triggers/TRG_A.trg"))


if __name__ == "__main__":
    unittest.main()
