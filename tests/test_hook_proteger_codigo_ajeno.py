"""Pruebas del hook que protege el código que la fábrica no puede compilar.

Las pruebas corren contra copias del hook en carpetas temporales con distintas disposiciones (nombres distintos, con
espacios) y contra el hook del checkout real, para comprobar que el bloqueo no depende de la máquina del autor.
"""
import contextlib
import ctypes
import importlib.util
import io
import json
import os
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest import mock

REAL_HOOK_PATH = Path(__file__).resolve().parent.parent / ".kiro" / "hooks" / "proteger_codigo_ajeno.py"
OWN_PACKAGE = "ORGSNVDDES__PKG_NVDDES_AMPRS"
OTHER_PACKAGE = "ARGSTROADCNAL_M__PKG_NVDDES_SLCTDES"
LAYOUTS = (("Bolivar-SAI-apis", "PoC_Factory"), ("otra carpeta", "fabrica copia"))


def load_hook(hook_path: Path):
    """Carga el módulo del hook desde la ruta indicada, como lo haría Kiro."""
    spec = importlib.util.spec_from_file_location("proteger_codigo_ajeno_" + str(abs(hash(str(hook_path)))), hook_path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


class HookCases:
    """Casos comunes; las subclases fijan HOOK, APIS y FACTORY."""

    HOOK = None
    APIS: Path
    FACTORY: Path

    def verdict(self, path: Path | str) -> str:
        return self.HOOK.decide({"tool_name": "fs_write", "tool_input": {"path": str(path), "text": "x"}})[0]

    def command_verdict(self, command: str) -> str:
        return self.HOOK.decide({"tool_name": "execute_pwsh", "tool_input": {"command": command}})[0]

    def test_given_read_only_tool_on_protected_path_when_deciding_then_allowed(self) -> None:
        protected = self.APIS / "psai-admsisa-oracle-db" / "Base Datos" / "Packages" / "PKG_X.pkb"
        for tool in ("fs_read", "read", "grep", "glob"):
            self.assertEqual(self.HOOK.decide({"tool_name": tool, "tool_input": {"path": str(protected)}})[0], "allow", tool)

    def test_given_unknown_tool_with_protected_path_when_deciding_then_denied(self) -> None:
        protected = self.APIS / "psai-admsisa-oracle-db" / "x.sql"
        self.assertEqual(self.HOOK.decide({"tool_name": "move_file", "tool_input": {"path": str(protected)}})[0], "deny")

    def test_given_short_8dot3_path_when_writing_then_denied(self) -> None:
        target = self.APIS / "psai-admsisa-oracle-db"
        if not target.is_dir() or os.name != "nt":
            self.skipTest("necesita la carpeta protegida en Windows")
        buffer = ctypes.create_unicode_buffer(1024)
        if not ctypes.windll.kernel32.GetShortPathNameW(str(target), buffer, 1024) or buffer.value == str(target):
            self.skipTest("el volumen no tiene nombres cortos 8.3")
        self.assertEqual(self.verdict(Path(buffer.value) / "x.sql"), "deny", buffer.value)

    def test_given_db_repository_when_writing_then_denied(self) -> None:
        self.assertEqual(self.verdict(self.APIS / "psai-admsisa-oracle-db" / "Base Datos" / "Packages" / "PKG_X.pkb"), "deny")

    def test_given_other_projects_when_writing_then_denied(self) -> None:
        sai = self.APIS.parent / "Bolivar-SAI"
        for path in (self.APIS / "comunes-adapter-sai-ms" / "docs" / "X.sql", self.APIS / "novedades-sai-ms" / "a.java",
                     sai / "DocumentacionSAI" / "README.md", sai / "power-sai-kiro" / "kiro-registry.json",
                     self.APIS / "dev-flows-share" / "x.md"):
            self.assertEqual(self.verdict(path), "deny", str(path))

    def test_given_factory_code_when_writing_then_allowed(self) -> None:
        for path in (self.FACTORY / "factory" / "test_cases.py", self.FACTORY / "tests" / "test_x.py",
                     self.FACTORY / "docs" / "COMPILAR_EN_DEV.md", self.FACTORY / "ESTADO.md"):
            self.assertEqual(self.verdict(path), "allow", str(path))

    def test_given_security_controls_when_writing_then_asks(self) -> None:
        controls = (self.FACTORY / ".kiro" / "hooks" / "proteger_codigo_ajeno.py",
                    self.FACTORY / ".kiro" / "steering" / "modificar-solo-lo-que-se-compila.md",
                    self.FACTORY / ".kiro" / "steering" / "compilacion-solo-objetos-nuevos.md",
                    self.FACTORY / "factory" / "compile_phase.py")
        for path in controls:
            self.assertEqual(self.verdict(path), "ask", str(path))

    def test_given_relative_path_into_protected_project_when_writing_then_denied(self) -> None:
        self.assertEqual(self.verdict("comunes-adapter-sai-ms/docs/X.sql"), "deny")

    def test_given_path_with_dotdot_when_writing_then_resolved(self) -> None:
        self.assertEqual(self.verdict(str(self.FACTORY / "factory") + "/../../novedades-sai-ms/x.java"), "deny")

    def test_given_tool_with_source_and_destination_when_one_is_protected_then_denied(self) -> None:
        payload = {"tool_input": {"sourcePath": str(self.FACTORY / "factory" / "a.py"), "destinationPath": str(self.APIS / "docs" / "a.py")}}
        self.assertEqual(self.HOOK.decide(payload)[0], "deny")

    def test_given_write_into_protected_path_when_running_then_denied(self) -> None:
        self.assertEqual(self.command_verdict(f"Set-Content {self.APIS / 'psai-admsisa-oracle-db' / 'x.sql'} 'a'"), "deny")
        self.assertEqual(self.command_verdict("Remove-Item ../novedades-sai-ms/build -Recurse"), "deny")

    def test_given_read_of_protected_path_when_running_then_allowed(self) -> None:
        self.assertEqual(self.command_verdict(f"Get-Content {self.APIS / 'psai-admsisa-oracle-db' / 'a.sql'}"), "allow")

    def test_given_redirect_to_temp_when_running_then_allowed(self) -> None:
        self.assertEqual(self.command_verdict(r"python orchestrator.py --fase verify > $env:TEMP\v.txt 2>&1"), "allow")
        self.assertEqual(self.command_verdict(f"Select-String -Path {self.APIS / 'psai-admsisa-oracle-db' / 'a.sql'} -Pattern x 2>&1"), "allow")

    def test_given_factory_commands_when_running_then_allowed(self) -> None:
        self.assertEqual(self.command_verdict("python -m unittest discover -s tests"), "allow")
        self.assertEqual(self.command_verdict(f"Set-Content {self.FACTORY / 'ESTADO.md'} 'x'"), "allow")

    def test_given_sql_client_when_running_then_asks(self) -> None:
        self.assertEqual(self.command_verdict("sqlplus admsisa@psai @script.sql"), "ask")

    def test_given_invalid_payload_when_deciding_then_allowed(self) -> None:
        self.assertEqual(self.HOOK.decide({})[0], "allow")


class TestRealCheckout(HookCases, unittest.TestCase):
    """El hook tal como está en este repositorio, sin importar dónde esté clonado."""

    @classmethod
    def setUpClass(cls) -> None:
        cls.HOOK = load_hook(REAL_HOOK_PATH)
        cls.FACTORY = REAL_HOOK_PATH.parents[2]
        cls.APIS = cls.FACTORY.parent

    def test_given_checkout_when_loading_then_roots_come_from_hook_location(self) -> None:
        self.assertEqual(self.HOOK.FACTORY, self.FACTORY)
        self.assertEqual(self.HOOK.APIS, self.APIS)


class TestRelocatedCheckouts(unittest.TestCase):
    """Copias del hook en otras carpetas: el veredicto debe ser el mismo."""

    def setUp(self) -> None:
        self.base = tempfile.TemporaryDirectory()
        self.addCleanup(self.base.cleanup)

    def make_checkout(self, layout: tuple[str, str]) -> tuple[Path, Path, Path]:
        apis = Path(self.base.name) / layout[0]
        factory = apis / layout[1]
        hook_dir = factory / ".kiro" / "hooks"
        hook_dir.mkdir(parents=True)
        shutil.copy(REAL_HOOK_PATH, hook_dir / REAL_HOOK_PATH.name)
        return apis, factory, hook_dir / REAL_HOOK_PATH.name

    def register_package(self, factory: Path, run: str) -> Path:
        run_dir = factory / "runs" / run
        (run_dir / "output").mkdir(parents=True)
        (run_dir / "objetos_creados_bd.json").write_text(json.dumps({}), encoding="utf-8")
        return run_dir / "output" / "PKG_X.pkb"

    def test_given_any_layout_when_judging_then_protected_projects_denied_and_controls_ask(self) -> None:
        for layout in LAYOUTS:
            apis, factory, hook_path = self.make_checkout(layout)
            hook = load_hook(hook_path)
            with self.subTest(layout=layout):
                self.assertEqual(hook.decide({"tool_input": {"path": str(apis / "psai-admsisa-oracle-db" / "x.sql")}})[0], "deny")
                self.assertEqual(hook.decide({"tool_input": {"path": str(apis.parent / "Bolivar-SAI" / "DocumentacionSAI" / "a.md")}})[0], "deny")
                self.assertEqual(hook.decide({"tool_input": {"path": str(hook_path)}})[0], "ask")
                self.assertEqual(hook.decide({"tool_input": {"path": str(factory / "factory" / "compile_phase.py")}})[0], "ask")
                self.assertEqual(hook.decide({"tool_input": {"path": str(factory / "ESTADO.md")}})[0], "allow")

    def test_given_registered_package_when_writing_then_allowed(self) -> None:
        apis, factory, hook_path = self.make_checkout(LAYOUTS[1])
        own = self.register_package(factory, OWN_PACKAGE)
        hook = load_hook(hook_path)
        self.assertEqual(hook.decide({"tool_input": {"path": str(own)}})[0], "allow")

    def test_given_unregistered_package_when_writing_then_denied(self) -> None:
        apis, factory, hook_path = self.make_checkout(LAYOUTS[1])
        other = factory / "runs" / OTHER_PACKAGE / "output" / "PKG_NVDDES_SLCTDES.pkb"
        hook = load_hook(hook_path)
        self.assertEqual(hook.decide({"tool_input": {"path": str(other)}})[0], "deny")

    def test_given_authorized_exception_when_writing_then_allowed_only_for_that_path(self) -> None:
        apis, factory, hook_path = self.make_checkout(LAYOUTS[0])
        hook = load_hook(hook_path)
        target = apis / "comunes-adapter-sai-ms" / "docs" / "X.sql"
        (hook_path.parent / "excepciones.txt").write_text(f"# autorizado por la persona\n{target}\n", encoding="utf-8")
        self.assertEqual(hook.decide({"tool_input": {"path": str(target)}})[0], "allow")
        self.assertEqual(hook.decide({"tool_input": {"path": str(target.with_name("OTRO.sql"))}})[0], "deny")

    def test_given_environment_overrides_when_loading_then_roots_move_but_protection_stays(self) -> None:
        apis, factory, hook_path = self.make_checkout(LAYOUTS[0])
        elsewhere = Path(self.base.name) / "alterno"
        env = {"FACTORY_HOOK_APIS_ROOT": str(elsewhere / "apis"), "FACTORY_HOOK_SAI_ROOT": str(elsewhere / "sai")}
        with mock.patch.dict(os.environ, env):
            hook = load_hook(hook_path)
        self.assertEqual(hook.decide({"tool_input": {"path": str(elsewhere / "apis" / "psai-admsisa-oracle-db" / "x.sql")}})[0], "deny")
        self.assertEqual(hook.decide({"tool_input": {"path": str(elsewhere / "sai" / "DocumentacionSAI" / "a.md")}})[0], "deny")


class TestFailClosed(unittest.TestCase):
    """Si el evento no se puede leer, el hook pregunta en lugar de permitir."""

    def run_main(self, stdin_text: str) -> tuple[int, str]:
        hook = load_hook(REAL_HOOK_PATH)
        out = io.StringIO()
        with mock.patch("sys.stdin", io.StringIO(stdin_text)), contextlib.redirect_stdout(out):
            code = hook.main()
        return code, out.getvalue()

    def test_given_unreadable_event_when_running_then_asks(self) -> None:
        for text in ("", "{no es json"):
            code, output = self.run_main(text)
            self.assertEqual(code, 0)
            self.assertEqual(json.loads(output)["hookSpecificOutput"]["permissionDecision"], "ask", repr(text))

    def test_given_harmless_event_when_running_then_silent(self) -> None:
        code, output = self.run_main(json.dumps({"tool_input": {"command": "python -m unittest"}}))
        self.assertEqual((code, output), (0, ""))


if __name__ == "__main__":
    unittest.main()
