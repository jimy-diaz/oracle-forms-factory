"""El inventario de la fábrica (docs/INVENTARIO_FABRICA.md) se genera del código y debe estar al día."""
import importlib.util
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("inventario_fabrica", ROOT / "tools" / "inventario_fabrica.py")
inventario = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(inventario)


class TestInventory(unittest.TestCase):
    def test_given_code_when_rendering_then_committed_inventory_matches(self) -> None:
        current = inventario.TARGET.read_text(encoding="utf-8") if inventario.TARGET.exists() else ""
        self.assertEqual(current, inventario.render(), "Ejecuta: python -X utf8 tools/inventario_fabrica.py")

    def test_given_agent_phases_when_rendering_then_each_phase_names_its_agent(self) -> None:
        by_phase = {row["fase"]: set(row["agentes"]) for row in inventario.phases()}
        self.assertEqual(by_phase["generate"], {"factory-generate"})
        self.assertEqual(by_phase["classify"], {"factory-classify"})
        self.assertEqual(by_phase["verify"], set())
        self.assertEqual(by_phase["compilar"], set())

    def test_given_every_agent_when_rendering_then_some_phase_uses_it(self) -> None:
        used = set().union(*(set(row["agentes"]) for row in inventario.phases()))
        declared = {row["nombre"] for row in inventario.agents()}
        self.assertEqual(declared - used, set(), "agentes declarados en .kiro/agents que ninguna fase invoca")


if __name__ == "__main__":
    unittest.main()
