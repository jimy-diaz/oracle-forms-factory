"""Pruebas del diccionario incremental: fusión de resultados, tablas pendientes y tablas remotas por DB link."""
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.briefs import _database_block  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.db_check import check_database, load_dictionary  # noqa: E402
from factory.db_dictionary import (  # noqa: E402
    EXTRA_QUERIES_FILE, EXTRA_RESULTS_FILE, assemble, build_missing_queries, merge_results, missing_tables, preserve_existing,
    results_from_dictionary, reusable_rows, run_dictionary,
)

BASE = {
    "columnas": [{"TABLE_NAME": "T_UNO", "COLS": "A_ID!,A_VALOR"}],
    "triggers": [{"TABLE_NAME": "T_UNO", "TRIGGER_NAME": "TRG_1", "TRIGGERING_EVENT": "INSERT", "TRIGGER_TYPE": "BEFORE EACH ROW", "STATUS": "ENABLED"}],
    "argumentos": [{"PACKAGE_NAME": "PKG", "OBJECT_NAME": "RUT", "OVERLOAD": "0", "NARGS": 2, "RET": None, "ARGS": "P_A IN NUMBER, P_B IN NUMBER"}],
    "secuencias": [{"SEQUENCE_NAME": "SEQ_1"}],
}
EXTRA = {
    "columnas": [{"TABLE_NAME": "T_DOS", "COLS": "B_ID!,B_TEXTO"}],
    "triggers": [{"TABLE_NAME": "T_DOS", "TRIGGER_NAME": "TRG_2", "TRIGGERING_EVENT": "UPDATE", "TRIGGER_TYPE": "AFTER EACH ROW", "STATUS": "DISABLED"}],
    "sinonimos": [{"OWNER": "PUBLIC", "SYNONYM_NAME": "T_REMOTA", "TABLE_OWNER": "ADMSISA", "TABLE_NAME": "T_REMOTA", "DB_LINK": "OTRA_BD.WORLD"}],
}


class MergeTests(unittest.TestCase):
    """La fusión agrega lo nuevo, reemplaza lo repetido y es idempotente."""

    def test_adds_new_rows_and_keeps_the_old_ones(self) -> None:
        merged = merge_results(BASE, EXTRA)
        self.assertEqual({row["TABLE_NAME"] for row in merged["columnas"]}, {"T_UNO", "T_DOS"})
        self.assertEqual(len(merged["triggers"]), 2)
        self.assertEqual(len(merged["sinonimos"]), 1)
        self.assertEqual(merged["secuencias"], BASE["secuencias"])

    def test_merging_twice_changes_nothing(self) -> None:
        once = merge_results(BASE, EXTRA)
        self.assertEqual(merge_results(once, EXTRA), once)

    def test_newer_row_replaces_the_same_table(self) -> None:
        newer = {"columnas": [{"TABLE_NAME": "T_UNO", "COLS": "A_ID!,A_VALOR,A_NUEVA"}]}
        merged = merge_results(BASE, newer)
        self.assertEqual([row["COLS"] for row in merged["columnas"]], ["A_ID!,A_VALOR,A_NUEVA"])

    def test_argument_rows_without_key_are_deduplicated_by_content(self) -> None:
        merged = merge_results(BASE, {"argumentos": [BASE["argumentos"][0], {**BASE["argumentos"][0], "OVERLOAD": "1"}]})
        self.assertEqual(len(merged["argumentos"]), 2)

    def test_inputs_are_not_modified(self) -> None:
        snapshot = json.dumps(BASE, sort_keys=True)
        merge_results(BASE, EXTRA)
        self.assertEqual(json.dumps(BASE, sort_keys=True), snapshot)


class AssembleTests(unittest.TestCase):
    """Las tablas por DB link quedan registradas aparte y sin columnas."""

    def test_remote_synonym_is_recorded_with_its_target(self) -> None:
        dictionary = assemble(merge_results(BASE, EXTRA))
        self.assertEqual(dictionary["remotas"], {"T_REMOTA": "ADMSISA.T_REMOTA@OTRA_BD.WORLD"})
        self.assertNotIn("T_REMOTA", dictionary["tablas"])

    def test_a_local_table_is_never_marked_remote(self) -> None:
        both = merge_results(BASE, {"sinonimos": [{"OWNER": "PUBLIC", "SYNONYM_NAME": "T_UNO", "TABLE_OWNER": "ADMSISA", "TABLE_NAME": "T_UNO", "DB_LINK": "X.WORLD"}]})
        self.assertNotIn("remotas", assemble(both))

    def test_local_synonym_without_link_is_ignored(self) -> None:
        local = {"sinonimos": [{"OWNER": "PUBLIC", "SYNONYM_NAME": "T_X", "TABLE_OWNER": "ADMSISA", "TABLE_NAME": "T_X", "DB_LINK": None}]}
        self.assertNotIn("remotas", assemble(merge_results(BASE, local)))

    def test_remote_synonym_without_owner_gives_a_well_formed_target(self) -> None:
        row = {"OWNER": "PUBLIC", "SYNONYM_NAME": "T_SIN_DUENO", "TABLE_OWNER": None, "TABLE_NAME": "T_SIN_DUENO", "DB_LINK": "TRON.WORLD"}
        self.assertEqual(assemble({"sinonimos": [row]})["remotas"], {"T_SIN_DUENO": "T_SIN_DUENO@TRON.WORLD"})


class RunDictionaryTests(unittest.TestCase):
    """La fase aplica el archivo extra y deja las consultas de lo que aún falta."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")
        (self.run_dir / "diccionario_resultados.json").write_text(json.dumps(BASE), encoding="utf-8")

    def write_pending(self, *tables: str) -> None:
        (self.run_dir / "objetos_bd_pendientes.json").write_text(json.dumps({"tablas_sin_diccionario": list(tables)}), encoding="utf-8")

    def read(self, name: str) -> object:
        return json.loads((self.run_dir / name).read_text(encoding="utf-8"))

    def test_pending_tables_produce_delta_queries_only_for_them(self) -> None:
        self.write_pending("T_DOS", "T_REMOTA", "T_UNO")
        with mock.patch("sys.stderr"):
            run_dictionary(self.params)
        queries = self.read(EXTRA_QUERIES_FILE)
        sql = " ".join(query["sql"] for query in queries)
        self.assertIn("T_DOS", sql)
        self.assertNotIn("'T_UNO'", sql)
        self.assertEqual({query["tipo"] for query in queries}, {"columnas", "triggers", "sinonimos"})

    def test_applying_the_extra_results_resolves_everything(self) -> None:
        self.write_pending("T_DOS", "T_REMOTA")
        (self.run_dir / EXTRA_RESULTS_FILE).write_text(json.dumps(EXTRA), encoding="utf-8")
        run_dictionary(self.params)
        dictionary = self.read("db_dictionary.json")
        self.assertEqual(sorted(dictionary["tablas"]), ["T_DOS", "T_UNO"])
        self.assertEqual(list(dictionary["remotas"]), ["T_REMOTA"])
        self.assertEqual(sorted(dictionary["triggers_bd"]), ["T_DOS", "T_UNO"])
        self.assertEqual(self.read(EXTRA_QUERIES_FILE), [])

    def test_running_again_gives_the_same_dictionary(self) -> None:
        self.write_pending("T_DOS", "T_REMOTA")
        (self.run_dir / EXTRA_RESULTS_FILE).write_text(json.dumps(EXTRA), encoding="utf-8")
        run_dictionary(self.params)
        first = (self.run_dir / "db_dictionary.json").read_text(encoding="utf-8")
        run_dictionary(self.params)
        self.assertEqual((self.run_dir / "db_dictionary.json").read_text(encoding="utf-8"), first)

    def test_missing_tables_ignores_what_is_remote_or_already_known(self) -> None:
        self.write_pending("T_UNO", "T_REMOTA", "T_NUEVA")
        dictionary = assemble(merge_results(BASE, EXTRA))
        self.assertEqual(missing_tables(self.run_dir, [], dictionary), {"T_NUEVA"})

    def test_missing_tables_uses_the_structured_tables_of_applying_rules(self) -> None:
        rules = [
            {"aplica_a_paquete": True, "tablas": ["t_otra"], "condicion": "FROM PALABRA_SUELTA"},
            {"aplica_a_paquete": False, "tablas": ["T_DESCARTADA"]},
        ]
        self.assertEqual(missing_tables(self.run_dir, rules, assemble(BASE)), {"T_OTRA"})

    def test_a_known_sequence_is_not_a_missing_table(self) -> None:
        rules = [{"aplica_a_paquete": True, "tablas": ["SEQ_1", "T_OTRA"]}]
        self.assertEqual(missing_tables(self.run_dir, rules, assemble(BASE)), {"T_OTRA"})

    def test_delta_queries_include_synonyms_for_the_missing_tables(self) -> None:
        queries = build_missing_queries({"T_A", "T_B"})
        self.assertEqual([query["tipo"] for query in queries], ["columnas", "triggers", "sinonimos"])


SOURCE = {
    "columnas": [
        {"TABLE_NAME": "T_UNO", "COLS": "A_ID!,A_VALOR,A_NUEVA"},
        {"TABLE_NAME": "T_TRES", "COLS": "C_ID!"},
        {"TABLE_NAME": "T_CUATRO", "COLS": "D_ID!"},
    ],
    "triggers": [
        {"TABLE_NAME": "T_TRES", "TRIGGER_NAME": "TRG_3", "TRIGGERING_EVENT": "INSERT", "TRIGGER_TYPE": "BEFORE EACH ROW", "STATUS": "ENABLED"},
        {"TABLE_NAME": "T_CUATRO", "TRIGGER_NAME": "TRG_4", "TRIGGERING_EVENT": "UPDATE", "TRIGGER_TYPE": "AFTER EACH ROW", "STATUS": "ENABLED"},
    ],
    "sinonimos": [
        {"OWNER": "PUBLIC", "SYNONYM_NAME": "T_REMOTA", "TABLE_OWNER": "ADMSISA", "TABLE_NAME": "T_REMOTA", "DB_LINK": "OTRA_BD.WORLD"},
        {"OWNER": "PUBLIC", "SYNONYM_NAME": "T_LOCAL", "TABLE_OWNER": "ADMSISA", "TABLE_NAME": "T_LOCAL", "DB_LINK": None},
    ],
}


class ReuseTests(unittest.TestCase):
    """Las filas que otra corrida del mismo esquema ya consultó se reutilizan solo para lo que falta."""

    def test_columns_and_triggers_come_only_for_the_requested_tables(self) -> None:
        rows = reusable_rows(SOURCE, {"T_TRES", "T_REMOTA", "T_NO_EXISTE"}, {"T_TRES", "T_REMOTA", "T_NO_EXISTE"})
        self.assertEqual([row["TABLE_NAME"] for row in rows["columnas"]], ["T_TRES"])
        self.assertEqual([row["TRIGGER_NAME"] for row in rows["triggers"]], ["TRG_3"])

    def test_only_remote_synonyms_are_reused(self) -> None:
        rows = reusable_rows(SOURCE, {"T_REMOTA", "T_LOCAL"}, {"T_REMOTA", "T_LOCAL"})
        self.assertEqual([row["SYNONYM_NAME"] for row in rows["sinonimos"]], ["T_REMOTA"])

    def test_triggers_are_not_reused_if_the_source_never_queried_them(self) -> None:
        source = {"columnas": SOURCE["columnas"]}
        self.assertNotIn("triggers", reusable_rows(source, {"T_TRES"}, {"T_TRES"}))

    def test_trigger_tables_can_differ_from_column_tables(self) -> None:
        rows = reusable_rows(SOURCE, {"T_TRES"}, {"T_TRES", "T_CUATRO"})
        self.assertEqual([row["TABLE_NAME"] for row in rows["columnas"]], ["T_TRES"])
        self.assertEqual(sorted(row["TRIGGER_NAME"] for row in rows["triggers"]), ["TRG_3", "TRG_4"])


class LegacyDictionaryTests(unittest.TestCase):
    """Una corrida con diccionario armado a mano (sin resultados crudos) no pierde sus entradas."""

    LEGACY = {
        "origen": "armado a mano", "fecha": "2026-11-13", "tablas": {"T_UNO": "A_ID!,A_VALOR"},
        "rutinas": {"PKG.RUT": [2]}, "firmas": {"PKG.RUT": "(P_A IN NUMBER, P_B IN NUMBER)"}, "secuencias": ["SEQ_1"],
    }

    def test_results_round_trip_keeps_tables_sequences_and_triggers(self) -> None:
        dictionary = assemble(merge_results(BASE, EXTRA))
        again = assemble(results_from_dictionary(dictionary))
        self.assertEqual(again["tablas"], dictionary["tablas"])
        self.assertEqual(again["secuencias"], dictionary["secuencias"])
        self.assertEqual(again["triggers_bd"], dictionary["triggers_bd"])

    def test_preserve_existing_keeps_routines_origin_and_date(self) -> None:
        new = assemble(results_from_dictionary(self.LEGACY))
        merged = preserve_existing(new, self.LEGACY)
        self.assertEqual(merged["rutinas"], {"PKG.RUT": [2]})
        self.assertEqual(merged["firmas"], self.LEGACY["firmas"])
        self.assertEqual((merged["origen"], merged["fecha"]), ("armado a mano", "2026-11-13"))

    def test_new_results_win_over_old_entries_of_the_same_table(self) -> None:
        new = assemble({"columnas": [{"TABLE_NAME": "T_UNO", "COLS": "A_ID!,A_VALOR,A_NUEVA"}]})
        self.assertEqual(preserve_existing(new, self.LEGACY)["tablas"]["T_UNO"], "A_ID!,A_VALOR,A_NUEVA")


class RunWithReuseTests(unittest.TestCase):
    """La fase aplica la reutilización y el arranque desde un diccionario heredado, y registra el origen."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name)
        (self.root / "runs" / "ORIGEN").mkdir(parents=True)
        (self.root / "runs" / "ORIGEN" / "diccionario_resultados.json").write_text(json.dumps(SOURCE), encoding="utf-8")
        self.run_dir = self.root / "runs" / "DESTINO"
        self.run_dir.mkdir()
        for target in (mock.patch("factory.db_dictionary.FACTORY_ROOT", self.root),
                       mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)):
            target.start()
            self.addCleanup(target.stop)

    def params(self, reuse: str = "ORIGEN") -> RunParams:
        return RunParams(forma="F", alcance=("F1",), paquete="PKG_X", reusar_diccionario=reuse)

    def write_legacy(self) -> None:
        (self.run_dir / "db_dictionary.json").write_text(json.dumps(LegacyDictionaryTests.LEGACY), encoding="utf-8")
        (self.run_dir / "objetos_bd_pendientes.json").write_text(
            json.dumps({"tablas_sin_diccionario": ["T_TRES", "T_REMOTA", "T_FALTA"]}), encoding="utf-8")

    def read(self, name: str) -> object:
        return json.loads((self.run_dir / name).read_text(encoding="utf-8"))

    def test_legacy_dictionary_is_extended_without_losing_its_routines(self) -> None:
        self.write_legacy()
        with mock.patch("sys.stderr"):
            run_dictionary(self.params())
        dictionary = self.read("db_dictionary.json")
        self.assertEqual(sorted(dictionary["tablas"]), ["T_TRES", "T_UNO"])
        self.assertEqual(dictionary["rutinas"], {"PKG.RUT": [2]})
        self.assertEqual(list(dictionary["remotas"]), ["T_REMOTA"])
        self.assertEqual(dictionary["origen"], "armado a mano")

    def test_only_what_the_source_does_not_have_is_left_to_query(self) -> None:
        self.write_legacy()
        with mock.patch("sys.stderr"):
            run_dictionary(self.params())
        sql = " ".join(query["sql"] for query in self.read("diccionario_consultas_extra.json"))
        self.assertIn("T_FALTA", sql)
        self.assertNotIn("'T_TRES'", sql)
        self.assertNotIn("'T_REMOTA'", sql)

    def test_the_origin_of_reused_tables_is_recorded(self) -> None:
        self.write_legacy()
        with mock.patch("sys.stderr"):
            run_dictionary(self.params())
        self.assertEqual(self.read("diccionario_reutilizado.json"), {"ORIGEN": ["T_REMOTA", "T_TRES"]})

    def test_without_the_option_nothing_is_reused(self) -> None:
        self.write_legacy()
        with mock.patch("sys.stderr"):
            run_dictionary(self.params(reuse=""))
        self.assertEqual(sorted(self.read("db_dictionary.json")["tablas"]), ["T_UNO"])
        self.assertFalse((self.run_dir / "diccionario_reutilizado.json").exists())

    def test_a_source_run_without_results_is_an_error(self) -> None:
        self.write_legacy()
        with self.assertRaisesRegex(ValueError, "no tiene diccionario_resultados.json"):
            run_dictionary(self.params(reuse="NO_EXISTE"))

    def test_running_again_gives_the_same_files(self) -> None:
        self.write_legacy()
        with mock.patch("sys.stderr"):
            run_dictionary(self.params())
            first = [(self.run_dir / name).read_text(encoding="utf-8") for name in ("db_dictionary.json", "diccionario_resultados.json")]
            run_dictionary(self.params())
        second = [(self.run_dir / name).read_text(encoding="utf-8") for name in ("db_dictionary.json", "diccionario_resultados.json")]
        self.assertEqual(first, second)


class RemoteTableUsageTests(unittest.TestCase):
    """verify y el brief tratan las tablas remotas como un caso aparte, no como una tabla desconocida."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        (self.run_dir / "db_dictionary.json").write_text(json.dumps(assemble(merge_results(BASE, EXTRA))), encoding="utf-8")

    def test_verify_warns_about_a_remote_table_without_blocking(self) -> None:
        dictionary = load_dictionary(self.run_dir / "db_dictionary.json")
        findings = check_database("INSERT INTO T_REMOTA (X) VALUES (1);", dictionary)
        remote = [item for item in findings if "T_REMOTA" in item and "tabla remota" in item]
        self.assertEqual(len(remote), 1)
        self.assertTrue(remote[0].startswith("AVISO"))
        self.assertFalse([item for item in findings if "no incluida en el diccionario" in item])

    def test_brief_flags_the_remote_table_and_forbids_inventing_columns(self) -> None:
        with mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir):
            params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")
            text = "\n".join(_database_block(params, "escribe T_REMOTA y lee T_UNO"))
        self.assertIn("T_REMOTA: TABLA REMOTA (ADMSISA.T_REMOTA@OTRA_BD.WORLD)", text)
        self.assertIn("T_UNO: A_ID!", text)


if __name__ == "__main__":
    unittest.main()
