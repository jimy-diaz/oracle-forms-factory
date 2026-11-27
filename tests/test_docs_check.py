"""Pruebas de docs_check: detección de documentos desactualizados y cifras de una corrida."""
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import docs_check  # noqa: E402


def make_run(root: Path) -> Path:
    """Corrida mínima con reglas, diseño y diccionario."""
    run = root / "FORMA1__PKG_X"
    run.mkdir()
    rules = [
        {"id": "R-1", "aplica_a_paquete": True, "novedades": ["F2", "F10"]},
        {"id": "R-2", "aplica_a_paquete": False, "novedades": ["F2", "F3"]},
    ]
    design = {"procedimientos": [{"nombre": "PRC_A", "visibilidad": "publico"}, {"nombre": "PRC_B", "visibilidad": "privado"}],
              "decisiones_abiertas": [{"id": "D-01"}]}
    dictionary = {"tablas": {"T1": "A!", "T2": "B!"}, "remotas": {"T3": {}}, "triggers_bd": {"T1": [{"nombre": "X"}, {"nombre": "Y"}]}}
    for name, data in (("rules.json", rules), ("design.json", design), ("db_dictionary.json", dictionary)):
        (run / name).write_text(json.dumps(data), encoding="utf-8")
    return run


def touch(path: Path, mtime: float) -> None:
    """Fija la fecha de modificación de un archivo."""
    os.utime(path, (mtime, mtime))


class RunParamsTests(unittest.TestCase):
    """Forma, alcance y paquete se derivan de la carpeta y de las reglas."""

    def test_params_come_from_folder_name_and_rules(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run = make_run(Path(tmp))
            self.assertEqual(docs_check.run_params(run), ("FORMA1", "F2,F3,F10", "PKG_X"))


class RunRowTests(unittest.TestCase):
    """Las cifras salen de los artefactos."""

    def test_row_counts_rules_design_and_dictionary(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            row = docs_check.run_row(make_run(Path(tmp)))
        self.assertIn("| 1 / 2 |", row)
        self.assertIn("| 2 / 1 / 1 |", row)
        self.assertIn("| 2 / 1 / 2 |", row)
        self.assertIn("sin aprobar", row)


class GeneratedDocsTests(unittest.TestCase):
    """Un documento más viejo que sus entradas se informa con su comando de regeneración."""

    def test_stale_document_reports_refresh_command(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run = make_run(Path(tmp))
            doc = run / "REGLAS_CONSOLIDADAS.md"
            doc.write_text("x", encoding="utf-8")
            touch(doc, 1_000_000)
            touch(run / "rules.json", 2_000_000)
            problems = docs_check.check_generated(run)
        self.assertEqual(len(problems), 1)
        self.assertIn("--fase reglas", problems[0])
        self.assertIn("--forma FORMA1 --alcance F2,F3,F10 --paquete PKG_X", problems[0])

    def test_fresh_or_missing_documents_are_not_reported(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            run = make_run(Path(tmp))
            doc = run / "REGLAS_CONSOLIDADAS.md"
            doc.write_text("x", encoding="utf-8")
            touch(doc, 3_000_000)
            touch(run / "rules.json", 2_000_000)
            self.assertEqual(docs_check.check_generated(run), [])


class StateBlockTests(unittest.TestCase):
    """El bloque de ESTADO.md se detecta y se compara con lo medido."""

    def test_split_state_finds_block(self) -> None:
        text = f"antes\n{docs_check.BEGIN}\nviejo\n{docs_check.END}\ndespués"
        before, block, after = docs_check._split_state(text)
        self.assertEqual(before, "antes\n")
        self.assertTrue(block.startswith(docs_check.BEGIN) and block.endswith(docs_check.END))
        self.assertEqual(after, "\ndespués")

    def test_missing_block_is_reported(self) -> None:
        self.assertEqual(len(docs_check.check_state_block("sin bloque")), 1)

    def test_outdated_block_is_reported(self) -> None:
        text = f"{docs_check.BEGIN}\nviejo\n{docs_check.END}"
        self.assertEqual(len(docs_check.check_state_block(text)), 1)


if __name__ == "__main__":
    unittest.main()
