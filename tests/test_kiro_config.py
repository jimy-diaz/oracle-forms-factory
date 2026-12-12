"""Pruebas de la configuración de Kiro: agentes, hook de seguridad registrado y skills.

Cubre el cableado, no solo los scripts: un hook que existe pero no está registrado no protege nada. Las pruebas del
comportamiento del hook están en test_hook_proteger_codigo_ajeno.py.
"""
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AGENTS_DIR = ROOT / ".kiro" / "agents"
HOOKS_DIR = ROOT / ".kiro" / "hooks"
SKILLS_DIR = ROOT / ".kiro" / "skills"
HOOK_NAME = "proteger-codigo-ajeno"
HOOK_SCRIPT = ".kiro/hooks/proteger_codigo_ajeno.py"
FRONTMATTER_RE = re.compile(r"\A---\n(.*?)\n---\n", re.DOTALL)


def agent_configs() -> dict[str, dict]:
    """Configuraciones de los agentes de la fábrica por nombre de archivo."""
    return {path.name: json.loads(path.read_text(encoding="utf-8")) for path in sorted(AGENTS_DIR.glob("*.json"))}


def protection_hooks(hooks: list[dict]) -> list[dict]:
    """Entradas de hook que ejecutan el script de protección antes de cada herramienta."""
    return [
        hook for hook in hooks
        if hook.get("trigger") == "PreToolUse" and HOOK_SCRIPT in hook.get("action", {}).get("command", "")
        and hook.get("enabled", True) and not hook.get("matcher")
    ]


class TestAgents(unittest.TestCase):
    def test_given_agents_when_loading_then_there_are_factory_agents(self) -> None:
        self.assertGreaterEqual(len(agent_configs()), 9)

    def test_given_each_agent_when_reading_prompt_then_file_exists(self) -> None:
        for name, config in agent_configs().items():
            prompt = config.get("prompt", "")
            self.assertTrue(prompt.startswith("file://"), name)
            self.assertTrue((AGENTS_DIR / prompt.removeprefix("file://")).resolve().is_file(), f"{name}: {prompt}")

    def test_given_each_agent_when_reading_hooks_then_protection_runs_before_every_tool(self) -> None:
        for name, config in agent_configs().items():
            hooks = config.get("hooks")
            self.assertIsInstance(hooks, list, f"{name}: hooks debe ser una lista (formato V3)")
            self.assertEqual(len(protection_hooks(hooks)), 1, f"{name}: falta el hook {HOOK_NAME} sin matcher")

    def test_given_each_agent_when_reading_tools_then_no_shell(self) -> None:
        # Los agentes de la fábrica solo leen y escriben archivos: sin shell no pueden compilar ni correr SQL.
        for name, config in agent_configs().items():
            tools = {tool.lower() for tool in config.get("tools", []) + config.get("allowedTools", [])}
            self.assertFalse(tools & {"shell", "execute_bash", "execute_pwsh", "execute_cmd", "@builtin", "*"}, name)


class TestStandaloneHook(unittest.TestCase):
    def test_given_hooks_folder_when_reading_then_standalone_hook_registered(self) -> None:
        data = json.loads((HOOKS_DIR / f"{HOOK_NAME}.json").read_text(encoding="utf-8"))
        self.assertEqual(data.get("version"), "v1")
        self.assertEqual(len(protection_hooks(data.get("hooks", []))), 1)

    def test_given_registered_command_when_running_then_blocks_protected_write_and_allows_read(self) -> None:
        protected = str(ROOT.parent / "psai-admsisa-oracle-db" / "x.sql")
        script = ROOT / HOOK_SCRIPT

        def run(payload: dict) -> int:
            return subprocess.run([sys.executable, "-X", "utf8", str(script)], input=json.dumps(payload), text=True,
                                  capture_output=True, cwd=ROOT, check=False).returncode

        self.assertEqual(run({"hook_event_name": "PreToolUse", "tool_name": "fs_write", "tool_input": {"path": protected}}), 2)
        self.assertEqual(run({"hook_event_name": "PreToolUse", "tool_name": "fs_read", "tool_input": {"path": protected}}), 0)


class TestSkills(unittest.TestCase):
    def test_given_each_skill_when_reading_frontmatter_then_has_name_matching_folder_and_description(self) -> None:
        skills = sorted(SKILLS_DIR.glob("*/SKILL.md"))
        self.assertTrue(skills)
        for path in skills:
            match = FRONTMATTER_RE.match(path.read_text(encoding="utf-8").replace("\r\n", "\n"))
            self.assertIsNotNone(match, f"{path}: falta frontmatter YAML")
            fields = dict(line.split(":", 1) for line in match.group(1).splitlines() if ":" in line and not line.startswith(" "))
            self.assertEqual(fields.get("name", "").strip(), path.parent.name, str(path))
            self.assertTrue(fields.get("description", "").strip(), f"{path}: falta description")

    def test_given_each_skill_when_reading_then_referenced_repo_files_exist(self) -> None:
        # Una skill que apunta a un script o documento que ya no existe falla en silencio cuando Kiro la carga.
        reference_re = re.compile(r"`((?:tools|factory|docs|tests|agents)/[\w./-]+\.(?:py|md|js|gs|html|ps1))`")
        for path in sorted(SKILLS_DIR.glob("*/SKILL.md")):
            for ref in reference_re.findall(path.read_text(encoding="utf-8")):
                self.assertTrue((ROOT / ref).exists(), f"{path.parent.name}: referencia rota {ref}")


if __name__ == "__main__":
    unittest.main()
