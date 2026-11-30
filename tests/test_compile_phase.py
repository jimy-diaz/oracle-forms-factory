"""Pruebas de la regla de objetos nuevos de la fase compilar (sin conexión a la base)."""
import subprocess
import sys
import unittest
from pathlib import Path

from factory.compile_phase import CompileError, check_may_write, check_only_package_ddl

ROOT = Path(__file__).resolve().parent.parent
SPEC = "CREATE OR REPLACE PACKAGE ADMSISA.PKG_X AS\n  PROCEDURE P;\nEND PKG_X;"
BODY = "CREATE OR REPLACE PACKAGE BODY ADMSISA.PKG_X AS\n  PROCEDURE P IS BEGIN NULL; END P;\nEND PKG_X;"
STATES = {"PACKAGE": {"estado": "VALID", "ddl": "2026-11-25 10:00:00"}, "PACKAGE BODY": {"estado": "VALID", "ddl": "2026-11-25 10:05:00"}}
CREATED = {"ADMSISA.PKG_X": {"ddl": {"PACKAGE": "2026-11-25 10:00:00", "PACKAGE BODY": "2026-11-25 10:05:00"}}}


class TestOnlyPackageDdl(unittest.TestCase):
    def test_given_expected_package_when_checking_then_accepts(self) -> None:
        check_only_package_ddl(SPEC, "ADMSISA", "PKG_X", body=False)
        check_only_package_ddl(BODY, "ADMSISA", "PKG_X", body=True)

    def test_given_other_package_name_when_checking_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_only_package_ddl(SPEC.replace("PKG_X", "PKG_OTRO"), "ADMSISA", "PKG_X", body=False)

    def test_given_other_owner_when_checking_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_only_package_ddl(SPEC.replace("ADMSISA", "OTRO"), "ADMSISA", "PKG_X", body=False)

    def test_given_extra_ddl_when_checking_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_only_package_ddl(SPEC + "\nDROP TABLE T", "ADMSISA", "PKG_X", body=False)

    def test_given_spec_file_when_expecting_body_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_only_package_ddl(SPEC, "ADMSISA", "PKG_X", body=True)


class TestMayWrite(unittest.TestCase):
    def test_given_new_name_when_checking_then_allows(self) -> None:
        check_may_write("ADMSISA", "PKG_X", {}, [], {}, replace=False)

    def test_given_existing_foreign_package_when_checking_then_rejects_even_with_replace(self) -> None:
        with self.assertRaises(CompileError):
            check_may_write("ADMSISA", "PKG_X", STATES, [], {}, replace=True)

    def test_given_other_object_type_with_same_name_when_checking_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_may_write("ADMSISA", "PKG_X", {}, ["SYNONYM"], {}, replace=False)

    def test_given_own_package_without_replace_when_checking_then_rejects(self) -> None:
        with self.assertRaises(CompileError):
            check_may_write("ADMSISA", "PKG_X", STATES, [], CREATED, replace=False)

    def test_given_own_unchanged_package_with_replace_when_checking_then_allows(self) -> None:
        check_may_write("ADMSISA", "PKG_X", STATES, [], CREATED, replace=True)

    def test_given_own_package_changed_by_someone_else_when_checking_then_rejects(self) -> None:
        changed = {**STATES, "PACKAGE BODY": {"estado": "VALID", "ddl": "2026-11-25 11:00:00"}}
        with self.assertRaises(CompileError):
            check_may_write("ADMSISA", "PKG_X", changed, [], CREATED, replace=True)


class TestOptionalDriver(unittest.TestCase):
    """El orquestador y la fase compilar se importan sin `oracledb`; solo conectar exige el driver."""

    BLOCK_DRIVER = "import sys; sys.modules['oracledb'] = None; "

    def run_python(self, code: str) -> subprocess.CompletedProcess:
        return subprocess.run([sys.executable, "-c", self.BLOCK_DRIVER + code], cwd=ROOT, capture_output=True, text=True, timeout=60)

    def test_given_no_driver_when_importing_orchestrator_then_works(self) -> None:
        result = self.run_python("import orchestrator, factory.compile_phase")
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_given_no_driver_when_connecting_then_explains_how_to_install(self) -> None:
        code = ("from factory.compile_phase import CompileError, connect\n"
                "try:\n    connect({})\nexcept CompileError as error:\n    print(error)\n")
        result = self.run_python(code)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("requirements-oracle.txt", result.stdout)


if __name__ == "__main__":
    unittest.main()
