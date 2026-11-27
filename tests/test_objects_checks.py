"""Pruebas del control OBJ-08 (la transacción del paquete llega a otra base de datos por DB link)."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory import objects_checks  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.objects_checks import _remote_tables, _remote_writes, _start_points  # noqa: E402

REMOTE = {"DEUDAS_CLIENTES": "ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD"}


def trigger(table: str, writes: tuple[str, ...] = (), links: tuple[str, ...] = ()) -> dict:
    """Trigger mínimo: se dispara con INSERT sobre `table` y escribe las tablas `writes`."""
    return {
        "tipo": "trigger", "nombre": "T", "tabla": table, "eventos": ["INSERT"], "llamadas": [],
        "escrituras": [{"operacion": "UPDATE", "tabla": name} for name in writes], "db_links": list(links),
    }


def routine(writes: tuple[str, ...] = (), links: tuple[str, ...] = ()) -> dict:
    """Rutina mínima de nivel 0."""
    return {
        "tipo": "rutina", "nombre": "R", "llamadas": [], "nivel": 0,
        "escrituras": [{"operacion": "UPDATE", "tabla": name} for name in writes], "db_links": list(links),
    }


def run(data_objects: dict, writes: dict, design: dict | None = None, remote: dict | None = None) -> list[str]:
    """Ejecuta el control con los objetos dados; `start` son los triggers de las tablas que el diseño escribe."""
    data = {"objetos": data_objects}
    start = sorted(key for key, record in data_objects.items() if record["tipo"] == "trigger" and record["tabla"] in writes)
    start += sorted(key for key, record in data_objects.items() if record["tipo"] != "trigger")
    return _remote_writes(REMOTE if remote is None else remote, data, writes, start, design or {"transaccion": "COMMIT al final."})


class RemoteWritesTests(unittest.TestCase):
    """Qué se avisa y qué no."""

    def test_trigger_fired_by_the_design_that_writes_a_remote_table_is_reported(self) -> None:
        findings = run({"TRIGGER:TRG_A": trigger("T_LOCAL", writes=("DEUDAS_CLIENTES",))}, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": ["R-1"]}})
        self.assertEqual(len(findings), 1)
        self.assertTrue(findings[0].startswith("OBJ-08 escritura_remota"))
        self.assertIn("DEUDAS_CLIENTES -> ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD por TRG_A", findings[0])

    def test_no_remote_tables_in_the_dictionary_means_no_finding(self) -> None:
        objects = {"TRIGGER:TRG_A": trigger("T_LOCAL", writes=("DEUDAS_CLIENTES",))}
        self.assertEqual(run(objects, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": []}}, remote={}), [])

    def test_a_trigger_the_design_does_not_fire_is_not_reported(self) -> None:
        objects = {"TRIGGER:TRG_A": trigger("OTRA_TABLA", writes=("DEUDAS_CLIENTES",))}
        self.assertEqual(run(objects, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": []}}), [])

    def test_the_design_writing_a_remote_table_directly_is_reported(self) -> None:
        findings = run({}, {"DEUDAS_CLIENTES": {"operaciones": ["UPDATE"], "reglas": ["R-2"]}})
        self.assertEqual(len(findings), 1)
        self.assertIn("por el diseño", findings[0])

    def test_a_routine_that_declares_a_db_link_without_a_known_remote_table_is_reported_by_link(self) -> None:
        findings = run({"ROUTINE:PKG.R#1": routine(writes=("T_LOCAL",), links=("OTRA_BD.WORLD",))}, {})
        self.assertEqual(len(findings), 1)
        self.assertIn("enlace OTRA_BD.WORLD por PKG.R", findings[0])

    def test_an_object_with_a_remote_write_and_a_link_is_reported_once_by_table(self) -> None:
        findings = run({"ROUTINE:PKG.R#1": routine(writes=("DEUDAS_CLIENTES",), links=("PSAI_PSAIJ.WORLD",))}, {})
        self.assertEqual(len(findings), 1)
        self.assertIn("DEUDAS_CLIENTES ->", findings[0])
        self.assertNotIn("enlace PSAI_PSAIJ.WORLD", findings[0])

    def test_the_design_transaction_naming_the_table_silences_the_warning(self) -> None:
        design = {"transaccion": "El COMMIT confirma tambien DEUDAS_CLIENTES en la otra base (DA-30)."}
        objects = {"TRIGGER:TRG_A": trigger("T_LOCAL", writes=("DEUDAS_CLIENTES",))}
        self.assertEqual(run(objects, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": []}}, design), [])

    def test_naming_one_table_does_not_silence_the_other(self) -> None:
        remote = {**REMOTE, "DEUDORES": "ADMSISA.DEUDORES@PSAI_PSAIJ.WORLD"}
        design = {"transaccion": "Se confirma DEUDAS_CLIENTES en la otra base."}
        objects = {"TRIGGER:TRG_A": trigger("T_LOCAL", writes=("DEUDAS_CLIENTES", "DEUDORES"))}
        findings = run(objects, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": []}}, design, remote)
        self.assertEqual(len(findings), 1)
        self.assertIn("DEUDORES ->", findings[0])
        self.assertNotIn("DEUDAS_CLIENTES ->", findings[0])

    def test_many_writers_are_summarized(self) -> None:
        objects = {f"TRIGGER:TRG_{n}": trigger("T_LOCAL", writes=("DEUDAS_CLIENTES",)) for n in range(6)}
        findings = run(objects, {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": []}})
        self.assertIn("y 3 más", findings[0])

    def test_it_is_a_warning_and_not_blocking_by_default(self) -> None:
        self.assertNotIn("OBJ-08", objects_checks.BLOCKING)


class StartPointsTests(unittest.TestCase):
    """Regresión: los triggers que disparan las escrituras del diseño deben entrar al cálculo de lo alcanzable."""

    OBJECTS = {
        "TRIGGER:TRG_INS": trigger("T_LOCAL"),
        "TRIGGER:TRG_OTRA": trigger("OTRA_TABLA"),
        "ROUTINE:PKG.R#1": routine(),
    }

    def test_triggers_fired_by_a_design_write_are_included_with_the_entry_points(self) -> None:
        writes = {"T_LOCAL": {"operaciones": ["INSERT"], "reglas": ["R-1"]}}
        start = _start_points({"objetos": self.OBJECTS}, writes, ["ROUTINE:PKG.R#1"])
        self.assertEqual(start, ["ROUTINE:PKG.R#1", "TRIGGER:TRG_INS"])

    def test_a_trigger_for_another_operation_is_not_fired(self) -> None:
        writes = {"T_LOCAL": {"operaciones": ["DELETE"], "reglas": ["R-1"]}}
        self.assertEqual(_start_points({"objetos": self.OBJECTS}, writes, []), [])

    def test_without_design_writes_only_the_entry_points_remain(self) -> None:
        self.assertEqual(_start_points({"objetos": self.OBJECTS}, {}, ["ROUTINE:PKG.R#1"]), ["ROUTINE:PKG.R#1"])


class RemoteTablesFileTests(unittest.TestCase):
    """Lectura del diccionario de la corrida."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")

    def test_without_a_dictionary_there_are_no_remote_tables(self) -> None:
        self.assertEqual(_remote_tables(self.params), {})

    def test_remote_tables_come_from_the_dictionary(self) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps({"tablas": {}, "remotas": REMOTE}), encoding="utf-8")
        self.assertEqual(_remote_tables(self.params), REMOTE)

    def test_an_old_dictionary_without_remotas_gives_no_remote_tables(self) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps({"tablas": {}}), encoding="utf-8")
        self.assertEqual(_remote_tables(self.params), {})


if __name__ == "__main__":
    unittest.main()
