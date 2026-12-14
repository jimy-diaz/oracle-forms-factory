"""Lógica sin base de datos de tools/armar_comportamiento_consulta.py (oráculos nuevos) y tools/clasificar_no_ejecutables.py."""
import importlib.util
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tools"))


def _load(name: str):
    """Carga un script de tools/ como módulo."""
    spec = importlib.util.spec_from_file_location(name, ROOT / "tools" / f"{name}.py")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


armar = _load("armar_comportamiento_consulta")
clasificar = _load("clasificar_no_ejecutables")


def _concept(**overrides: object) -> dict:
    """Concepto guardado: canon 01 de 2 periodos, tipo de valor normal."""
    return {"concepto": "01", "prdos": 2, "avisado": 3000000.0, "constituido": 3000000.0, "tipo": "S", **overrides}


class TestMonthlyChecks(unittest.TestCase):
    def test_given_two_periods_when_building_then_expects_total_divided(self) -> None:
        checks = armar.monthly_checks(_concept())
        self.assertIn({"campo": "CONCEPTOS(1).VLOR_AVSDO_MENSUAL", "igual": 1500000}, checks)
        self.assertIn({"campo": "CONCEPTOS(1).PRDOS", "igual": 2}, checks)

    def test_given_one_period_recovery_or_decimals_when_building_then_no_case(self) -> None:
        self.assertIsNone(armar.monthly_checks(_concept(prdos=1)))
        self.assertIsNone(armar.monthly_checks(_concept(tipo="R")))
        self.assertIsNone(armar.monthly_checks(_concept(avisado=1000001.0)))


class TestRecoveryChecks(unittest.TestCase):
    def test_given_recovery_with_constituted_when_building_then_expects_undivided(self) -> None:
        checks = armar.recovery_checks(_concept(concepto="RE01", tipo="R", constituido=2000000.0))
        self.assertIn({"campo": "CONCEPTOS(1).VLOR_CNSTTDO_MENSUAL", "igual": 2000000}, checks)

    def test_given_zero_constituted_when_building_then_no_case(self) -> None:
        self.assertIsNone(armar.recovery_checks(_concept(concepto="RE01", tipo="R", constituido=0.0)))


class TestExplicitCandidates(unittest.TestCase):
    def test_given_pairs_when_parsing_then_base_entry_without_mora(self) -> None:
        rows = armar.explicit_candidates("11242565:2501, 10214591:7610")
        self.assertEqual([row["solicitud"] for row in rows], [11242565, 10214591])
        self.assertEqual(rows[0]["entrada"], {"P_NMRO_SLCTUD": 11242565, "P_CDGO_SUCURSAL": 2501, "P_CDGO_COMPANIA": 40,
                                              "P_FCHA_AVISO": "HOY"})

    def test_given_bad_pair_when_parsing_then_exits(self) -> None:
        with self.assertRaises(SystemExit):
            armar.explicit_candidates("11242565")


class TestClassification(unittest.TestCase):
    def test_given_restricted_client_cases_when_classifying_then_unreachable(self) -> None:
        for case_id in ("TC-RN-235-A-1", "TC-RN-235-B-1", "TC-RN-235-C-1"):
            category, reason = clasificar.classify({"id": case_id, "esperado": {"codigo": 5015}, "tipo_caso": "negativo", "operaciones": []})
            self.assertEqual(category, "inalcanzable")
            self.assertIn("RSTDOS", reason)

    def test_given_screen_logic_case_when_classifying_then_pantalla(self) -> None:
        category, _ = clasificar.classify({"id": "TC-RN-NEW-26-1", "esperado": {"codigo": 0}, "tipo_caso": "comportamiento",
                                           "operaciones": ["PRC_CONSULTAR_SOLICITUD"]})
        self.assertEqual(category, "pantalla")

    def test_given_every_category_used_when_classifying_then_it_has_label(self) -> None:
        used = {category for profile in clasificar.PROFILES.values() for category, _ in profile["especificos"].values()}
        self.assertEqual(used - set(clasificar.CATEGORIES), set())

    def test_given_liquidation_run_when_choosing_profile_then_registry_motives_do_not_leak(self) -> None:
        profile = clasificar.profile_for(Path("runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"))
        case = {"id": "TC-RN-NEW-12-2", "esperado": {"codigo": 2002}, "tipo_caso": "negativo", "operaciones": ["PRC_BORRAR_LIQUIDACION_CONCEPTO"]}
        category, reason = clasificar.classify(case, profile)
        self.assertEqual(category, "sin_dato")
        self.assertIn("forma de giro", reason)
        registry_only = {"id": "TC-RN-NEW-19-1", "esperado": {"codigo": 0}, "tipo_caso": "comportamiento", "operaciones": ["PRC_GENERAR_LIQUIDACION"]}
        self.assertEqual(clasificar.classify(registry_only, profile)[0], "exito_escritura")

    def test_given_insurance_change_success_when_classifying_liquidation_then_foreign_commit(self) -> None:
        profile = clasificar.profile_for(Path("runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"))
        case = {"id": "TC-RN-096-1", "esperado": {"codigo": 0}, "tipo_caso": "comportamiento", "operaciones": ["PRC_CAMBIAR_SEGURO"]}
        self.assertEqual(clasificar.classify(case, profile)[0], "riesgo_commit")

    def test_given_unknown_run_when_choosing_profile_then_registry(self) -> None:
        self.assertIs(clasificar.profile_for(Path("runs/OTRA")), clasificar.PROFILES["PKG_RGSTRO_SNSTROS"])


if __name__ == "__main__":
    unittest.main()
