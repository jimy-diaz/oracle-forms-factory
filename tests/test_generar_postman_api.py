"""Pruebas del generador de la coleccion de Postman de PKG_RGSTRO_SNSTROS_API y de su simulador."""
import sys
import unittest
from datetime import date, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import generar_postman_api as gen  # noqa: E402
import simulador_adapter as sim  # noqa: E402


class FechasTests(unittest.TestCase):
    """Fechas relativas de los casos."""

    def test_variable_de_fecha_relativa(self) -> None:
        self.assertEqual(gen.date_variable("HOY"), "hoy")
        self.assertEqual(gen.date_variable("HOY+5"), "hoyMas5")
        self.assertEqual(gen.date_variable("HOY-10"), "hoyMenos10")

    def test_desplazamiento_en_dias(self) -> None:
        self.assertEqual([gen.date_offset(t) for t in ("HOY", "HOY+5", "HOY-10")], [0, 5, -10])

    def test_fecha_literal_no_se_convierte(self) -> None:
        self.assertEqual(gen.render_date("2026-10-01"), "2026-10-01")
        self.assertEqual(gen.render_date("HOY-10"), "{{hoyMenos10}}")
        self.assertIsNone(gen.render_date(None))


class ParametrosTests(unittest.TestCase):
    """Traduccion de la entrada de un caso a parametros escalares de la API."""

    def test_conceptos_como_texto(self) -> None:
        concepts = [{"CNCPTO_VLOR": "01", "PRDOS": 0, "VLOR_AVSDO": 100, "VLOR_CNSTTDO": 100, "FCHA_DSDE": "HOY+5"},
                    {"CNCPTO_VLOR": "ZZ", "PRDOS": 1}]
        self.assertEqual(gen.render_concepts(concepts), "01|0|100|100|{{hoyMas5}}|;ZZ|1||||")
        self.assertIsNone(gen.render_concepts([]))

    def test_confirmar_siempre_n(self) -> None:
        params = gen.build_parameters("PRC_ANULAR_SINIESTRO", {"P_USUARIO": "X", "P_NMRO_SLCTUD": 1}, {"entrada": {"P_CONFIRMAR": "S"}})
        self.assertEqual(params["p_confirmar"], "N")

    def test_usuario_nulo_se_conserva(self) -> None:
        params = gen.build_parameters("PRC_CONSULTAR_SOLICITUD", {"P_USUARIO": "X"}, {"entrada": {"P_USUARIO": None}})
        self.assertIsNone(params["p_usuario"])

    def test_los_parametros_siguen_el_orden_de_la_firma(self) -> None:
        params = gen.build_parameters("PRC_BORRAR_CONCEPTO", {}, {})
        self.assertEqual(list(params), [name for name, _, _ in gen.OPERATIONS["PRC_BORRAR_CONCEPTO"]["inputs"]])


class ComprobacionesTests(unittest.TestCase):
    """Pruebas de Postman generadas desde las comprobaciones del escenario."""

    def test_campo_escalar_con_nombre_de_salida(self) -> None:
        self.assertEqual(gen.check_lines({"campo": "FCHA_AVISO", "igual": "HOY"}),
                         ['expectCampo("P_FCHA_AVISO_OUT", "igual", fechaRelativa(0));'])

    def test_conteo_de_lista(self) -> None:
        self.assertEqual(gen.check_lines({"campo": "CONCEPTOS", "minimo": 1}),
                         ['expectConteo("P_CONCEPTOS_OUT", "minimo", 1);'])

    def test_campo_de_un_registro_usa_su_posicion(self) -> None:
        line = gen.check_lines({"campo": "RIESGOS(1).VLOR_ASGRDO_FLTNTE", "igual": 2553711})[0]
        self.assertEqual(line, 'expectCampoLista("P_RIESGOS", 1, 5, "VLOR_ASGRDO_FLTNTE", "igual", 2553711);')

    def test_estado_y_advertencia_esperada(self) -> None:
        result = {"obtenido": 0, "esperado": 5002, "regla_obtenida": None}
        lines = gen.test_lines(result, [])
        self.assertIn('expectCase(0, "OK");', lines)
        self.assertIn("expectAdvertencia(5002);", lines)


class SimuladorTests(unittest.TestCase):
    """El simulador arma las salidas que piden las comprobaciones."""

    def test_lista_con_campo_en_su_posicion(self) -> None:
        out: dict = {}
        lists: dict = {}
        sim.apply_check(out, lists, {"campo": "RIESGOS", "igual": 2})
        sim.apply_check(out, lists, {"campo": "RIESGOS(1).ORIGEN", "igual": "V"})
        records = sim.serialize("RIESGOS", lists["RIESGOS"]).split(";")
        self.assertEqual(len(records), 2)
        self.assertEqual(records[0].split("|")[7], "V")

    def test_fecha_relativa_se_resuelve_con_la_fecha_local(self) -> None:
        self.assertEqual(sim.resolve("HOY-10"), (date.today() - timedelta(days=10)).isoformat())


if __name__ == "__main__":
    unittest.main()
