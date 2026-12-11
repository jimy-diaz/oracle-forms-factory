"""Pruebas de las funciones puras de tools/probar_api_delgada.py (sin conectar a la base)."""
import sys
import unittest
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import probar_api_delgada as api  # noqa: E402


class VariablesTests(unittest.TestCase):
    """Variables de la coleccion que la prueba reemplaza antes de llamar a la base."""

    def test_variable_de_fecha(self) -> None:
        self.assertEqual(api.day_variable("hoy"), date.today().isoformat())
        self.assertEqual(api.day_variable("hoyMenos10"), (date.today() - timedelta(days=10)).isoformat())
        self.assertEqual(api.day_variable("hoyMas5"), (date.today() + timedelta(days=5)).isoformat())
        self.assertIsNone(api.day_variable("usuario"))

    def test_relleno_de_usuario_y_fechas_dentro_de_un_texto(self) -> None:
        self.assertEqual(api.fill("{{usuario}}"), api.TEST_USER)
        self.assertEqual(api.fill("01|1|1|1|{{hoyMas5}}|"), f"01|1|1|1|{(date.today() + timedelta(days=5)).isoformat()}|")
        self.assertEqual(api.fill("{{otra}}"), "{{otra}}")
        self.assertEqual(api.fill(25), 25)


class ListasTests(unittest.TestCase):
    """Lectura de las listas de salida con el mismo formato que usa la coleccion."""

    def test_registros_y_campos(self) -> None:
        text = "a|b|c;d|e|f"
        self.assertEqual(len(api.records(text)), 2)
        self.assertEqual(api.field_of(text, 2, 3), "f")
        self.assertIsNone(api.field_of(text, 3, 1))
        self.assertEqual(api.records(None), [])

    def test_comprobaciones_con_operadores(self) -> None:
        self.assertTrue(api.evaluate(1836, {"igual": 1836}, 1836))
        self.assertTrue(api.evaluate("2", {"minimo": 1}, 1))
        self.assertFalse(api.evaluate(None, {"minimo": 1}, 1))
        self.assertTrue(api.evaluate("", {"nulo": True}, None))
        self.assertTrue(api.evaluate("x", {"no_nulo": True}, None))

    def test_los_enteros_se_normalizan(self) -> None:
        self.assertEqual(api.normalize(1004.0), 1004)
        self.assertEqual(api.normalize(1.5), 1.5)


if __name__ == "__main__":
    unittest.main()
