"""Pruebas de la regla de objetos nuevos de la fase compilar (sin conexión a la base)."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from factory.compile_phase import CompileError, check_may_write, check_only_package_ddl, check_verified
from factory.gates import file_sha256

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


class TestVerifiedBeforeCompile(unittest.TestCase):
    """La fase compilar solo escribe en la base el paquete que pasó verify sin hallazgos (o con hallazgos aceptados)."""

    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.run = Path(self.tmp.name)
        self.spec, self.body = self.run / "PKG_X.pks", self.run / "PKG_X.pkb"
        self.spec.write_text(SPEC, encoding="utf-8")
        self.body.write_text(BODY, encoding="utf-8")

    def tearDown(self) -> None:
        self.tmp.cleanup()

    def record(self, findings: int) -> None:
        data = {"pks_sha256": file_sha256(self.spec), "pkb_sha256": file_sha256(self.body), "hallazgos": findings, "fecha_utc": "x"}
        (self.run / "verify.json").write_text(json.dumps(data), encoding="utf-8")

    def test_given_no_verify_when_compiling_then_rejects(self) -> None:
        with self.assertRaisesRegex(CompileError, "verify"):
            check_verified(self.run, self.spec, self.body, "")

    def test_given_clean_verify_when_compiling_then_accepts(self) -> None:
        self.record(0)
        self.assertEqual(check_verified(self.run, self.spec, self.body, "")["hallazgos_verify"], 0)

    def test_given_body_changed_after_verify_when_compiling_then_rejects(self) -> None:
        self.record(0)
        self.body.write_text(BODY + "\n-- cambio", encoding="utf-8")
        with self.assertRaisesRegex(CompileError, "cambiaron"):
            check_verified(self.run, self.spec, self.body, "")

    def test_given_findings_without_reason_when_compiling_then_rejects(self) -> None:
        self.record(3)
        with self.assertRaisesRegex(CompileError, "aceptar-hallazgos"):
            check_verified(self.run, self.spec, self.body, "")

    def test_given_findings_with_reason_when_compiling_then_records_reason(self) -> None:
        self.record(3)
        summary = check_verified(self.run, self.spec, self.body, "granularidad aceptada por DA-07")
        self.assertEqual(summary["hallazgos_aceptados"], "granularidad aceptada por DA-07")


if __name__ == "__main__":
    unittest.main()
