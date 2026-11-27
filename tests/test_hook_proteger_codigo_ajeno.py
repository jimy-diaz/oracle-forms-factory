"""Pruebas del hook que protege el código que la fábrica no puede compilar."""
import importlib.util
import tempfile
import unittest
from pathlib import Path

HOOK_PATH = Path(__file__).resolve().parent.parent / ".kiro" / "hooks" / "proteger_codigo_ajeno.py"
SPEC = importlib.util.spec_from_file_location("proteger_codigo_ajeno", HOOK_PATH)
HOOK = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(HOOK)

APIS = r"C:\Proyectos\Bolivar-SAI-apis"
FACTORY = APIS + r"\PoC_Factory"
OWN_RUN = FACTORY + r"\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\output\PKG_NVDDES_AMPRS.pkb"
OTHER_RUN = FACTORY + r"\runs\ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES\output\PKG_NVDDES_SLCTDES.pkb"


def verdict(path: str) -> str:
    return HOOK.decide({"tool_name": "fs_write", "tool_input": {"path": path, "text": "x"}})[0]


def command_verdict(command: str) -> str:
    return HOOK.decide({"tool_name": "execute_pwsh", "tool_input": {"command": command}})[0]


class TestFilePaths(unittest.TestCase):
    def test_given_db_repository_when_writing_then_denied(self) -> None:
        self.assertEqual(verdict(APIS + r"\psai-admsisa-oracle-db\Base Datos\Packages\PKG_X.pkb"), "deny")

    def test_given_other_projects_when_writing_then_denied(self) -> None:
        for path in (APIS + r"\comunes-adapter-sai-ms\docs\X.sql", APIS + r"\novedades-sai-ms\a.java", r"C:\Proyectos\Bolivar-SAI\DocumentacionSAI\README.md",
                     r"C:\Proyectos\Bolivar-SAI\power-sai-kiro\kiro-registry.json", APIS + r"\dev-flows-share\x.md"):
            self.assertEqual(verdict(path), "deny", path)

    def test_given_sibling_folder_with_same_prefix_when_writing_then_allowed(self) -> None:
        self.assertEqual(verdict(r"C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\factory\x.py"), "allow")

    def test_given_factory_code_when_writing_then_allowed(self) -> None:
        for path in (FACTORY + r"\factory\test_cases.py", FACTORY + r"\tests\test_x.py", FACTORY + r"\docs\COMPILAR_EN_DEV.md", FACTORY + r"\ESTADO.md"):
            self.assertEqual(verdict(path), "allow", path)

    def test_given_registered_package_when_writing_then_allowed(self) -> None:
        self.assertEqual(verdict(OWN_RUN), "allow")

    def test_given_unregistered_package_when_writing_then_denied(self) -> None:
        self.assertEqual(verdict(OTHER_RUN), "deny")

    def test_given_security_controls_when_writing_then_asks(self) -> None:
        for path in (str(HOOK_PATH), FACTORY + r"\.kiro\steering\modificar-solo-lo-que-se-compila.md", FACTORY + r"\factory\compile_phase.py"):
            self.assertEqual(verdict(path), "ask", path)

    def test_given_relative_path_into_protected_project_when_writing_then_denied(self) -> None:
        self.assertEqual(verdict("comunes-adapter-sai-ms/docs/X.sql"), "deny")

    def test_given_path_with_dotdot_when_writing_then_resolved(self) -> None:
        self.assertEqual(verdict(FACTORY + r"\factory\..\..\novedades-sai-ms\x.java"), "deny")

    def test_given_authorized_exception_when_writing_then_allowed(self) -> None:
        target = APIS + r"\comunes-adapter-sai-ms\docs\X.sql"
        with tempfile.TemporaryDirectory() as folder:
            exceptions = Path(folder, "excepciones.txt")
            exceptions.write_text(f"# autorizado por la persona\n{target}\n", encoding="utf-8")
            original, HOOK.EXCEPTIONS_FILE = HOOK.EXCEPTIONS_FILE, exceptions
            try:
                self.assertEqual(verdict(target), "allow")
                self.assertEqual(verdict(APIS + r"\comunes-adapter-sai-ms\docs\OTRO.sql"), "deny")
            finally:
                HOOK.EXCEPTIONS_FILE = original

    def test_given_tool_with_source_and_destination_when_one_is_protected_then_denied(self) -> None:
        payload = {"tool_input": {"sourcePath": FACTORY + r"\factory\a.py", "destinationPath": APIS + r"\docs\a.py"}}
        self.assertEqual(HOOK.decide(payload)[0], "deny")


class TestCommands(unittest.TestCase):
    def test_given_write_into_protected_path_when_running_then_denied(self) -> None:
        self.assertEqual(command_verdict(r"Set-Content C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\x.sql 'a'"), "deny")
        self.assertEqual(command_verdict("Remove-Item ../novedades-sai-ms/build -Recurse"), "deny")

    def test_given_read_of_protected_path_when_running_then_allowed(self) -> None:
        self.assertEqual(command_verdict(r"Get-Content C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\a.sql"), "allow")

    def test_given_redirect_to_temp_when_running_then_allowed(self) -> None:
        self.assertEqual(command_verdict(r"python orchestrator.py --fase verify > $env:TEMP\v.txt 2>&1"), "allow")
        self.assertEqual(command_verdict(r"Select-String -Path C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\a.sql -Pattern x 2>&1"), "allow")

    def test_given_factory_commands_when_running_then_allowed(self) -> None:
        self.assertEqual(command_verdict("python -m unittest discover -s tests"), "allow")
        self.assertEqual(command_verdict(r"Set-Content C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\ESTADO.md 'x'"), "allow")

    def test_given_sql_client_when_running_then_asks(self) -> None:
        self.assertEqual(command_verdict("sqlplus admsisa@psai @script.sql"), "ask")

    def test_given_invalid_payload_when_deciding_then_allowed(self) -> None:
        self.assertEqual(HOOK.decide({})[0], "allow")


if __name__ == "__main__":
    unittest.main()
