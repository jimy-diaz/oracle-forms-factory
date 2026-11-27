"""Pruebas de la selección de objetos, la cascada y los controles de objetos_bd con un repositorio sintético."""
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.db_sources import DbSources  # noqa: E402
from factory.objects_checks import _duplicated_by_trigger, _hidden_commits  # noqa: E402
from factory.objects_phase import _Builder, find_standalone_calls, _names_regex  # noqa: E402
from factory.objects_query import design_writes, effects, resolve_call, triggers_on  # noqa: E402

TRIGGERS = {
    "TRG_A": "CREATE OR REPLACE TRIGGER TRG_A AFTER UPDATE ON T1 FOR EACH ROW\nBEGIN INSERT INTO T2 (X) VALUES (1); END;",
    "TRG_B": "CREATE OR REPLACE TRIGGER TRG_B AFTER INSERT ON T2 FOR EACH ROW\nBEGIN UPDATE T1 SET X = 1; END;",
    "TRG_C": "CREATE OR REPLACE TRIGGER TRG_C AFTER DELETE ON T1 FOR EACH ROW\nBEGIN NULL; END;",
}
PACKAGE = """CREATE OR REPLACE PACKAGE BODY PKG_Z IS
  PROCEDURE PUBLICA(P NUMBER) IS
  BEGIN
    PRIVADA(P);
    PKG_OTRO.REMOTA(P);
  END PUBLICA;
  PROCEDURE PRIVADA(P NUMBER) IS
  BEGIN
    ROLLBACK;
  END PRIVADA;
END PKG_Z;
"""
OTHER = """CREATE OR REPLACE PACKAGE BODY PKG_OTRO IS
  PROCEDURE REMOTA(P NUMBER) IS
  BEGIN
    COMMIT;
  END REMOTA;
END PKG_OTRO;
"""
SPEC = "CREATE OR REPLACE PACKAGE PKG_Z IS\n PROCEDURE PUBLICA(P NUMBER);\nEND PKG_Z;\n"


def make_repository(root: Path) -> None:
    """Escribe un repositorio mínimo con triggers y paquetes."""
    for name, text in TRIGGERS.items():
        (root / "Triggers").mkdir(parents=True, exist_ok=True)
        (root / "Triggers" / f"{name}.trg").write_text(text, encoding="utf-8")
    (root / "Packages").mkdir(exist_ok=True)
    (root / "Packages" / "PKG_Z.pkb").write_text(PACKAGE, encoding="utf-8")
    (root / "Packages" / "PKG_Z.pks").write_text(SPEC, encoding="utf-8")
    (root / "Packages" / "PKG_OTRO.pkb").write_text(OTHER, encoding="utf-8")
    (root / "Tablas" / "DDL").mkdir(parents=True, exist_ok=True)
    for table in ("T1", "T2"):
        (root / "Tablas" / "DDL" / f"{table}.sql").write_text("", encoding="utf-8")


class BuilderTests(unittest.TestCase):
    """Recorrido de objetos desde las semillas."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name)
        make_repository(self.root)

    def build(self, depth: int = 2, dictionary: dict | None = None) -> _Builder:
        builder = _Builder(DbSources(self.root), dictionary or {}, {}, depth)
        builder.seed_triggers({"T1": {"UPDATE"}})
        builder.seed_routines([("PKG_Z.PUBLICA", "prueba")], "forma")
        builder.run()
        return builder

    def test_cascade_follows_triggers_and_stops_on_cycle(self) -> None:
        builder = self.build()
        triggers = {k for k in builder.objects if k.startswith("TRIGGER:")}
        self.assertEqual(triggers, {"TRIGGER:TRG_A", "TRIGGER:TRG_B"})
        self.assertEqual(builder.objects["TRIGGER:TRG_B"]["nivel"], 1)

    def test_trigger_not_fired_by_operation_is_ignored(self) -> None:
        self.assertNotIn("TRIGGER:TRG_C", self.build().objects)

    def test_depth_cuts_the_cascade(self) -> None:
        builder = self.build(depth=0)
        self.assertNotIn("TRIGGER:TRG_B", builder.objects)
        self.assertIn({"objeto": "TRIGGER:TRG_B", "motivo": "profundidad", "origen": "trigger TRG_A -> INSERT T2"},
                      [{k: v for k, v in s.items()} for s in builder.skipped])

    def test_routine_closure_includes_private_and_external_calls(self) -> None:
        objects = self.build().objects
        self.assertIn("ROUTINE:PKG_Z.PRIVADA#1", objects)
        self.assertIn("ROUTINE:PKG_OTRO.REMOTA#1", objects)
        self.assertEqual(objects["ROUTINE:PKG_Z.PUBLICA#1"]["visibilidad"], "publica")
        self.assertEqual(objects["ROUTINE:PKG_Z.PRIVADA#1"]["visibilidad"], "privada")

    def test_disabled_trigger_is_listed_not_analyzed(self) -> None:
        dictionary = {"tablas": {"T1": "X"}, "triggers_bd": {"T1": [{"nombre": "TRG_A", "evento": "UPDATE", "tipo": "AFTER EACH ROW", "estado": "DISABLED"}]}}
        builder = self.build(dictionary=dictionary)
        self.assertNotIn("TRIGGER:TRG_A", builder.objects)
        self.assertIn("DISABLED", [s["motivo"] for s in builder.skipped])

    def test_missing_source_is_pending(self) -> None:
        builder = _Builder(DbSources(self.root), {}, {}, 2)
        builder.seed_routines([("PKG_NO_EXISTE.X", "prueba")], "forma")
        builder.run()
        self.assertEqual([s["motivo"] for s in builder.skipped], ["sin_fuente"])


class QueryAndChecksTests(unittest.TestCase):
    """Efectos acumulados y controles sobre un resultado ya construido."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        root = Path(self._tmp.name)
        make_repository(root)
        builder = _Builder(DbSources(root), {}, {}, 2)
        builder.seed_triggers({"T1": {"UPDATE"}})
        builder.seed_routines([("PKG_Z.PUBLICA", "diseño")], "diseño")
        builder.design_seeds = ["PKG_Z.PUBLICA"]
        builder.run()
        self.data = {
            "objetos": builder.objects, "no_analizados": builder.skipped, "semillas_diseno": builder.design_seeds,
            "cascada": builder._cascade(), "escrituras_forma": {"T1": ["UPDATE"]},
        }

    def test_effects_report_hidden_commit_path(self) -> None:
        result = effects(self.data, resolve_call(self.data, "PKG_Z.PUBLICA"))
        kinds = {(item["tipo"], item["objeto"].split(":")[1].split("#")[0]) for item in result["confirma"]}
        self.assertEqual(kinds, {("ROLLBACK", "PKG_Z.PRIVADA"), ("COMMIT", "PKG_OTRO.REMOTA")})

    def test_hidden_commit_warning_unless_design_mentions_routine(self) -> None:
        entries = resolve_call(self.data, "PKG_Z.PUBLICA")
        self.assertEqual(len(_hidden_commits(self.data, entries, {"transaccion": "sin mención"})), 1)
        self.assertEqual(_hidden_commits(self.data, entries, {"transaccion": "PKG_Z.PUBLICA confirma por su cuenta"}), [])

    def test_triggers_on_filters_by_operation(self) -> None:
        self.assertEqual(triggers_on(self.data, "T1", {"UPDATE"}), ["TRIGGER:TRG_A"])
        self.assertEqual(triggers_on(self.data, "T2", {"DELETE"}), [])

    def test_duplicate_write_through_trigger(self) -> None:
        writes = {"T1": {"operaciones": ["UPDATE"], "reglas": ["R-1"]}, "T2": {"operaciones": ["INSERT"], "reglas": ["R-2"]}}
        findings = _duplicated_by_trigger(self.data, writes)
        self.assertEqual(len(findings), 2)  # TRG_A (T1) escribe T2 y TRG_B (T2) escribe T1
        self.assertTrue(all("OBJ-01" in item for item in findings))

    def test_design_writes_from_rule_text_and_persistence_type(self) -> None:
        rules = [
            {"id": "R-1", "aplica_a_paquete": True, "condicion": "INSERT INTO T1 (A) VALUES (1)", "tablas": ["T1", "T9"]},
            {"id": "R-2", "aplica_a_paquete": True, "tipo": "persistencia", "condicion": "", "tablas": ["T2"]},
            {"id": "R-3", "aplica_a_paquete": False, "condicion": "DELETE FROM T3", "tablas": ["T3"]},
        ]
        writes = design_writes(rules, {})
        self.assertEqual(writes["T1"], {"operaciones": ["INSERT"], "reglas": ["R-1"]})
        self.assertEqual(writes["T2"]["operaciones"], ["INSERT", "UPDATE"])
        self.assertNotIn("T3", writes)
        self.assertNotIn("T9", writes)


class StandaloneCallTests(unittest.TestCase):
    """Detección de llamadas a rutinas sueltas sin confundirlas con tablas o variables."""

    def test_call_statement_and_function_call_but_not_table_or_cursor(self) -> None:
        pattern = _names_regex(["ACT_TASA", "CERTIFICADOS", "TASAS", "SOLICITUD"])
        text = "BEGIN ACT_TASA; X := CERTIFICADOS(1); FOR R IN (SELECT * FROM SOLICITUD) LOOP NULL; END LOOP; END; CURSOR TASAS(A NUMBER) IS"
        self.assertEqual(find_standalone_calls(pattern, text), ["ACT_TASA", "CERTIFICADOS"])


if __name__ == "__main__":
    unittest.main()
