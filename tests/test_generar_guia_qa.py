"""Perfiles por paquete de tools/generar_guia_qa.py (sin base de datos)."""
import importlib.util
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
_spec = importlib.util.spec_from_file_location("generar_guia_qa", ROOT / "tools" / "generar_guia_qa.py")
guia = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(guia)

LIQUIDACION = "PKG_LQDCN_SNSTROS"


class TestProfiles(unittest.TestCase):
    def test_given_liquidation_run_when_choosing_profile_then_six_operations(self) -> None:
        profile = guia.profile_for(Path("runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"))
        self.assertEqual(len(profile["operaciones"]), 6)
        self.assertEqual(guia.run_names(Path("runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS")), ("IRGSTROSNSTROS", LIQUIDACION))

    def test_given_unknown_package_when_choosing_profile_then_stops(self) -> None:
        with self.assertRaises(SystemExit):
            guia.profile_for(Path("runs/OTRA__PKG_DESCONOCIDO"))

    def test_given_read_only_operation_when_building_call_then_no_confirm_argument(self) -> None:
        _, call = guia.call_lines("PRC_VALIDAR_EDICION_CONCEPTO", LIQUIDACION)
        self.assertEqual(call, ["  ADMSISA.PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(V_ENT, V_RES);"])

    def test_given_writing_operation_when_building_call_then_confirm_false(self) -> None:
        _, call = guia.call_lines("PRC_GENERAR_LIQUIDACION", LIQUIDACION)
        self.assertIn("(V_ENT, FALSE, V_RES)", call[0])

    def test_given_registry_operations_when_building_call_then_signatures_unchanged(self) -> None:
        decl, call = guia.call_lines("PRC_CONSULTAR_SOLICITUD")
        self.assertEqual(call, ["  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(V_ENT, V_CON, V_RES);"])
        self.assertEqual(decl, ["  V_CON ADMSISA.PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;"])
        _, call = guia.call_lines("PRC_REGISTRAR_SINIESTRO")
        self.assertEqual(call, ["  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, FALSE, V_SAL, V_RES);"])

    def test_given_template_case_when_building_sql_then_uses_package_fields(self) -> None:
        sql = guia.build_case_sql("PRC_VALIDAR_CUOTA", {}, [], {"codigo": 1012, "constante": "C_ERR_CUOTA_AUMENTO"},
                                  {}, [], True, LIQUIDACION)
        self.assertIn("V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;", sql)
        self.assertIn("V_ENT.P_NMRO_SNSTRO := NULL; -- COMPLETAR", sql)
        self.assertNotIn("P_CDGO_SUCURSAL", sql)

    def test_given_spec_record_when_parsing_then_fields_with_comment(self) -> None:
        spec = "TYPE T_RESULTADO IS RECORD (\n  CODIGO PLS_INTEGER, -- 0 = OK\n  MENSAJE VARCHAR2(500) -- texto\n);"
        fields = guia.spec_records(spec)["T_RESULTADO"]
        self.assertEqual([f["nombre"] for f in fields], ["CODIGO", "MENSAJE"])
        self.assertEqual(fields[1]["tipo"], "VARCHAR2(500)")
        self.assertEqual(fields[0]["descripcion"], "0 = OK")

    def test_given_form_when_listing_runs_then_registry_and_liquidation_in_profile_order(self) -> None:
        names = [guia.run_names(run)[1] for run in guia.form_runs("IRGSTROSNSTROS")]
        self.assertEqual(names, ["PKG_RGSTRO_SNSTROS", LIQUIDACION])

    def test_given_form_without_profiled_runs_when_listing_then_stops(self) -> None:
        with self.assertRaises(SystemExit):
            guia.form_runs("FORMA_QUE_NO_EXISTE")

    def test_given_shared_form_guide_when_masking_then_each_package_keeps_its_own_alias(self) -> None:
        masker = guia.Masker(b"k", {}, (("PKG_RGSTRO_SNSTROS", "PAQUETE_1"), (LIQUIDACION, "PAQUETE_2")))
        self.assertEqual(masker.text("PKG_RGSTRO_SNSTROS llama a PKG_LQDCN_SNSTROS"), "PAQUETE_1 llama a PAQUETE_2")

    def test_given_registry_profile_when_reading_old_marks_then_only_registry_inherits(self) -> None:
        self.assertTrue(guia.PROFILES["PKG_RGSTRO_SNSTROS"].get("marcas_antiguas"))
        self.assertFalse(guia.PROFILES[LIQUIDACION].get("marcas_antiguas", False))

    def test_given_liquidation_run_when_masking_then_sibling_package_hidden(self) -> None:
        aliases = dict(guia.aliases_for(Path("runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS")))
        self.assertEqual(aliases[LIQUIDACION], "PAQUETE_QA")
        self.assertEqual(aliases["PKG_RGSTRO_SNSTROS"], "PAQUETE_HERMANO")


if __name__ == "__main__":
    unittest.main()
