"""Pruebas de la clasificación de la fase trazabilidad (sin archivos de corrida)."""
import unittest

from factory.traceability_phase import (
    CUBIERTA, DESCARTADA, FUERA, HERMANO, IMPLEMENTADA, PANTALLA, REGLA_SIN_TABLA, SIN_CUBRIR, SIN_PROCEDIMIENTO, USADA,
    PackageUsage, _table_category, classify_units, package_usage,
)


def rule(rn: str, applies: bool, origin: str = "U1", tables: list[str] | None = None) -> dict:
    return {"id": rn, "rn_propuesto": rn, "aplica_a_paquete": applies, "origen": origin, "tablas": tables or [], "motivo": "pantalla"}


def context(**overrides: object) -> dict:
    base = {"package_tables": PackageUsage({}, set()), "covering": {}, "sibling_tables": set(),
            "units_in_scope": {"U1", "U2"}, "units_applying": {"U1"}, "procs_by_rule": {"RN-1": ["PRC_A"]}}
    base.update(overrides)
    return base


class TestTables(unittest.TestCase):
    def test_given_table_in_package_code_when_classifying_then_used(self) -> None:
        usage, _ = package_usage("BEGIN UPDATE ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD SET X = 1; END;")
        self.assertEqual(_table_category("CARPETA_UBICACION", {}, [], context(package_tables=usage)), USADA)

    def test_given_sequence_only_mentioned_when_classifying_then_used(self) -> None:
        usage, _ = package_usage("BEGIN INSERT INTO T (ID) VALUES (SEQ_NC_IND.NEXTVAL); END;")
        self.assertEqual(_table_category("SEQ_NC_IND", {}, [], context(package_tables=usage)), USADA)

    def test_given_table_only_in_comment_when_classifying_then_not_used(self) -> None:
        usage, _ = package_usage("BEGIN -- PRSNAS\n NULL; END;")
        self.assertNotEqual(_table_category("PRSNAS", {"escriben": ["U1"]}, [], context(package_tables=usage)), USADA)

    def test_given_routine_that_writes_table_when_classifying_then_covered(self) -> None:
        self.assertEqual(_table_category("T", {"escriben": ["U1"]}, [], context(covering={"T": ["PKG.PRC"]})), CUBIERTA)

    def test_given_sibling_uses_table_when_classifying_then_sibling(self) -> None:
        self.assertEqual(_table_category("T", {"escriben": ["U9"]}, [], context(sibling_tables={"T"})), HERMANO)

    def test_given_writer_with_applicable_rules_when_classifying_then_gap(self) -> None:
        self.assertEqual(_table_category("T", {"escriben": ["U1"]}, [], context()), SIN_CUBRIR)

    def test_given_rule_without_procedure_when_classifying_then_gap(self) -> None:
        self.assertEqual(_table_category("T", {}, [rule("RN-9", True, tables=["T"])], context()), SIN_CUBRIR)

    def test_given_implemented_rule_without_table_when_classifying_then_light_review(self) -> None:
        self.assertEqual(_table_category("T", {}, [rule("RN-1", True, tables=["T"])], context()), REGLA_SIN_TABLA)

    def test_given_writer_in_scope_with_only_discarded_rules_when_classifying_then_discarded(self) -> None:
        self.assertEqual(_table_category("T", {"escriben": ["U2"]}, [], context()), DESCARTADA)

    def test_given_writer_out_of_scope_when_classifying_then_out_of_scope(self) -> None:
        self.assertEqual(_table_category("T", {"escriben": ["OTRA"]}, [], context()), FUERA)

    def test_given_lov_only_when_classifying_then_screen(self) -> None:
        self.assertEqual(_table_category("T", {"record_groups": ["RG"]}, [], context()), PANTALLA)


class TestUnits(unittest.TestCase):
    def test_given_units_when_classifying_then_categories(self) -> None:
        rules = {"U1": [rule("RN-1", True)], "U2": [rule("RN-2", False, "U2")], "U3": [rule("RN-3", True, "U3")]}
        rows = {r["unidad"]: r for r in classify_units(["U1", "U2", "U3"], rules, {"RN-1": ["PRC_A"]})}
        self.assertEqual(rows["U1"]["categoria"], IMPLEMENTADA)
        self.assertEqual(rows["U1"]["procedimientos"], ["PRC_A"])
        self.assertEqual(rows["U2"]["categoria"], DESCARTADA)
        self.assertEqual(rows["U2"]["motivos_descarte"], ["pantalla"])
        self.assertEqual(rows["U3"]["categoria"], SIN_PROCEDIMIENTO)


if __name__ == "__main__":
    unittest.main()
