"""Pruebas de la campaña con COMMIT: definición, colección newman, reporte, comparación y el flujo completo sobre una base falsa."""
import copy
import importlib.util
import json
import shutil
import subprocess
import tempfile
import unittest
from contextlib import contextmanager
from datetime import date
from pathlib import Path
from unittest import mock

from factory.campaign import (
    MissingOutput, build_collection, case_parameters, chain_binds, chains, commit_only_tables, compare_counts, evidence_entries,
    expectation_findings, invariant_applies, invariant_holds, merge_reports, prediction_case_id, read_newman_report,
    rehearsal_vs_commit, render_report, resolve, validate_campaign, warning_codes,
)

ROOT = Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("campana_tool", ROOT / "tools" / "campana.py")
campana = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(campana)
RGSTRO_CAMPAIGN = ROOT / "runs" / "IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS" / "campanas" / "ciclo_siniestro" / "campana.json"
TEMPLATE = {"info": {"schema": "s"}, "auth": {"type": "noauth"}, "event": [{"listen": "prerequest", "script": {"exec": ["var a = 1;"]}}],
            "variable": [{"key": "helpers", "value": "function expectCase(c) {} function readOut() { return {out: {}}; } "
                                                      "function isEmpty(v) { return !v; } function expectAdvertencia(c) {}"},
                         {"key": "otra", "value": "x"}]}


def alta(case_id: str, rama: str) -> dict:
    chain = case_id[0]
    return {"id": case_id, "rama": rama, "operacion": "PRC_ALTA_API",
            "parametros": {"p_sol": "#{{sol_" + chain + "}}", "p_mora": "{{mora_" + chain + "}}"},
            "binds": {"sol": "#{{sol_" + chain + "}}", "mora": "@{{mora_" + chain + "}}"}, "binds_salida": {"sin": "P_SIN"},
            "esperado": {"codigo": 0, "advertencias": [5020]}}


def step(case_id: str, parent: str, operation: str) -> dict:
    return {"id": case_id, "rama": parent and "x", "operacion": operation, "depende_de": parent,
            "parametros": {"p_sin": "#{{caso:" + parent[0] + "1.P_SIN}}"}, "esperado": {"codigo": 0}}


def sample_campaign() -> dict:
    """10 casos en 3 ramas: 3 cadenas alta -> borrar -> anular y una alta suelta."""
    cases = []
    for chain, rama in zip("ABC", ("r1", "r2", "r3")):
        cases += [alta(f"{chain}1", rama), step(f"{chain}2", f"{chain}1", "PRC_BORRAR_API"), step(f"{chain}3", f"{chain}2", "PRC_ANULAR_API")]
        cases[-2]["rama"] = cases[-1]["rama"] = rama
    cases.append(alta("D1", "r1"))
    variables = {"usuario": "QA"}
    for index, chain in enumerate("ABCD"):
        variables[f"sol_{chain}"] = str(100 + index)
        variables[f"mora_{chain}"] = "2026-11-23"
    return {
        "nombre": "prueba", "esquema": "ADMSISA", "paquete_api": "PKG_X_API", "host_desarrollo": "10.1.2.76",
        "parametro_confirmar": {"nombre": "p_confirmar", "ensayo": "N", "commit": "S"}, "variables": variables, "casos": cases,
        "tablas": [{"tabla": "AVISOS", "where": "SOL = :sol"}, {"tabla": "VALORES", "where": "SIN = :sin"},
                   {"tabla": "CONSECUTIVO", "where": "1 = 1", "comparar": False},
                   {"tabla": "BITACORA", "where": "FECHA >= :t0", "autonoma": True}],
        "invariantes": [{"nombre": "un_aviso", "sql": "SELECT COUNT(*) FROM AVISOS WHERE SOL = :sol", "esperado": {"op": "=", "valor": 1},
                         "requiere_exito": ["PRC_ALTA_API"]}],
    }


class ValidationTest(unittest.TestCase):
    def test_given_sample_when_validating_then_valid(self) -> None:
        self.assertEqual(validate_campaign(sample_campaign()), [])

    def test_given_rgstro_campaign_when_validating_then_valid_or_only_pending_values_remain(self) -> None:
        campaign = json.loads(RGSTRO_CAMPAIGN.read_text(encoding="utf-8"))
        errors = validate_campaign(campaign)
        self.assertTrue(all("POR_DEFINIR" in error for error in errors), errors)
        self.assertGreaterEqual(len(campaign["casos"]), 10)

    def test_given_bad_optional_fields_when_validating_then_reported(self) -> None:
        campaign = sample_campaign()
        campaign["casos"][2]["esperado_ensayo"] = {"codigo": "x"}
        campaign["casos"][2]["espera_segundos"] = 5000
        campaign["casos"][5]["espera_segundos"] = 30
        campaign["casos"][8]["espera_despues_de"] = "D1"
        campaign["casos"][8]["espera_segundos"] = 30
        campaign["casos"][1]["solo_commit_tablas"] = "AVISOS"
        errors = " | ".join(validate_campaign(campaign))
        for text in ("esperado_ensayo.codigo", "espera_segundos debe ser", "van juntos", "debe ser un caso anterior de su cadena", "solo_commit_tablas"):
            self.assertIn(text, errors)

    def test_given_case_without_a_parameter_of_its_operation_when_validating_then_rejected(self) -> None:
        campaign = sample_campaign()
        campaign["casos"][3]["parametros"].pop("p_mora")
        errors = " | ".join(validate_campaign(campaign))
        self.assertIn("no manda los mismos parametros que A1", errors)
        self.assertIn("faltan ['p_mora']", errors)
        campaign = sample_campaign()
        campaign["casos"][3]["parametros"]["p_mora"] = None
        self.assertEqual(validate_campaign(campaign), [])

    def test_given_valid_wait_and_rehearsal_expectation_when_validating_then_valid(self) -> None:
        campaign = sample_campaign()
        campaign["casos"][2].update({"esperado_ensayo": {"codigo": 1301}, "espera_despues_de": "A1", "espera_segundos": 60,
                                     "solo_commit_tablas": ["VALORES"], "catalogo": ["TC-X"]})
        self.assertEqual(validate_campaign(campaign), [])

    def test_given_few_cases_or_branches_when_validating_then_rejected(self) -> None:
        campaign = sample_campaign()
        campaign["casos"] = campaign["casos"][:9]
        self.assertTrue(any("mínimo es 10" in e for e in validate_campaign(campaign)))
        campaign = sample_campaign()
        for case in campaign["casos"]:
            case["rama"] = "unica"
        self.assertTrue(any("ramas" in e for e in validate_campaign(campaign)))

    def test_given_minimum_below_floor_when_validating_then_floor_applies(self) -> None:
        campaign = sample_campaign()
        campaign["minimo_casos"] = 2
        campaign["casos"] = campaign["casos"][:9]
        self.assertTrue(any("mínimo es 10" in e for e in validate_campaign(campaign)))

    def test_given_bad_references_when_validating_then_reported(self) -> None:
        campaign = sample_campaign()
        campaign["casos"][1]["parametros"]["p_otro"] = "{{caso:B1.P_SIN}}"  # B1 no está en la cadena de A2
        campaign["casos"][2]["depende_de"] = "Z9"
        campaign["casos"][3]["parametros"]["p_x"] = "{{no_existe}}"
        campaign["casos"][4]["parametros"]["p_confirmar"] = "S"
        errors = "\n".join(validate_campaign(campaign))
        for text in ("usa la salida de B1", "depende_de Z9", "variable no_existe", "no pongas p_confirmar"):
            self.assertIn(text, errors)

    def test_given_unsafe_sql_or_missing_binds_when_validating_then_rejected(self) -> None:
        campaign = sample_campaign()
        campaign["tablas"].append({"tabla": "T", "where": "1 = 1; DELETE FROM T"})
        campaign["tablas"].append({"tabla": "U", "where": "X = :desconocido"})
        campaign["invariantes"].append({"nombre": "malo", "sql": "UPDATE T SET X = 1", "esperado": {"op": "=", "valor": 0}})
        errors = "\n".join(validate_campaign(campaign))
        self.assertIn("tabla T: el filtro where", errors)
        self.assertIn("desconocido", errors)
        self.assertIn("invariante malo", errors)

    def test_given_rehearsal_value_equal_to_commit_when_validating_then_rejected(self) -> None:
        campaign = sample_campaign()
        campaign["parametro_confirmar"]["ensayo"] = "s"
        self.assertTrue(any("el ensayo no puede confirmar" in e for e in validate_campaign(campaign)))

    def test_given_literal_with_keyword_when_validating_then_allowed(self) -> None:
        campaign = sample_campaign()
        campaign["tablas"].append({"tabla": "T", "where": "ESTADO = 'DELETE; UPDATE'"})
        self.assertEqual(validate_campaign(campaign), [])


class ResolutionTest(unittest.TestCase):
    def test_given_campaign_when_grouping_then_chains_follow_dependencies(self) -> None:
        self.assertEqual([[c["id"] for c in chain] for chain in chains(sample_campaign())],
                         [["A1", "A2", "A3"], ["B1", "B2", "B3"], ["C1", "C2", "C3"], ["D1"]])

    def test_given_prefixes_when_resolving_then_types_follow(self) -> None:
        outputs, variables = {"A1": {"P_SIN": 77}}, {"sol": "123", "mora": "2026-11-23"}
        self.assertEqual(resolve("#{{sol}}", outputs, variables), 123)
        self.assertEqual(resolve("@{{mora}}", outputs, variables), date(2026, 11, 23))
        self.assertEqual(resolve("{{caso:A1.P_SIN}}", outputs, variables), "77")
        self.assertEqual(resolve(None, outputs, variables), None)
        with self.assertRaises(MissingOutput):
            resolve("#{{caso:B1.P_SIN}}", outputs, variables)

    def test_given_mode_when_building_parameters_then_confirmation_set(self) -> None:
        campaign = sample_campaign()
        self.assertEqual(case_parameters(campaign, campaign["casos"][0], {}, "ensayo"), {"p_sol": 100, "p_mora": "2026-11-23", "p_confirmar": "N"})
        self.assertEqual(case_parameters(campaign, campaign["casos"][0], {}, "commit")["p_confirmar"], "S")

    def test_given_outputs_when_building_binds_then_missing_outputs_skipped(self) -> None:
        campaign = sample_campaign()
        chain = chains(campaign)[0]
        self.assertEqual(chain_binds(campaign, chain, {}), {"sol": 100, "mora": date(2026, 11, 23)})
        self.assertEqual(chain_binds(campaign, chain, {"A1": {"P_SIN": 5}})["sin"], 5)


class CollectionTest(unittest.TestCase):
    def setUp(self) -> None:
        self.campaign = sample_campaign()
        self.collection = build_collection(self.campaign, TEMPLATE)

    def item(self, case_id: str) -> dict:
        return next(item for item in self.collection["item"] if item["name"].startswith(case_id + " | "))

    def test_given_campaign_when_building_then_one_request_per_case_with_commit(self) -> None:
        self.assertEqual(len(self.collection["item"]), 10)
        raw = self.item("A2")["request"]["body"]["raw"]
        self.assertIn('"p_confirmar": "S"', raw)
        self.assertIn('"p_sin": {{out_A1_P_SIN}}', raw)  # numérico: sin comillas, la plantilla lo vuelve número
        self.assertIn('"p_mora": "{{camp_mora_A}}"', self.item("A1")["request"]["body"]["raw"])

    def test_given_request_when_building_then_guards_dev_repeat_and_dependency(self) -> None:
        guard = "\n".join(self.item("A2")["event"][0]["script"]["exec"])
        self.assertIn("habilitarEscritura", guard)
        self.assertIn("channelOperation", guard)
        self.assertIn("hecho_A2", guard)
        self.assertIn("out_A1_P_SIN", guard)

    def test_given_request_when_building_then_tests_expectations_and_saves_outputs(self) -> None:
        tests = "\n".join(self.item("A1")["event"][1]["script"]["exec"])
        self.assertIn("expectCase(0);", tests)
        self.assertIn('expectAdvertencia("5020");', tests)
        self.assertIn("out_A1_P_SIN", tests)
        self.assertIn("hecho_A1", tests)

    def test_given_template_when_building_then_only_known_variables_kept(self) -> None:
        keys = [variable["key"] for variable in self.collection["variable"]]
        self.assertIn("helpers", keys)
        self.assertNotIn("otra", keys)
        self.assertIn("camp_sol_A", keys)

    def test_given_collection_when_checking_scripts_with_node_then_valid(self) -> None:
        if shutil.which("node") is None:
            self.skipTest("node no está instalado")
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "c.json"
            path.write_text(json.dumps(self.collection), encoding="utf-8")
            script = ("const c=require(process.argv[1]); for (const it of c.item) { for (const e of it.event) { new Function(e.script.exec.join('\\n')); } "
                      "JSON.parse(it.request.body.raw.replace(/:\\s*\\{\\{\\w+\\}\\}/g, ': 1').replace(/\\{\\{\\w+\\}\\}/g, 'x')); }")
            result = subprocess.run(["node", "-e", script, str(path)], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)


def execution(name: str, body: dict | None, failed: list[str] | None = None, code: int = 200) -> dict:
    response = None if body is None else {"code": code, "stream": {"type": "Buffer", "data": list(json.dumps(body).encode())}}
    return {"item": {"name": name}, "response": response, "assertions": [{"assertion": a, "error": {"message": "x"}} for a in failed or []]}


class ReportTest(unittest.TestCase):
    def test_given_newman_report_when_reading_then_outputs_by_case(self) -> None:
        report = {"run": {"executions": [
            execution("A1 | r1 | PRC_ALTA_API", {"P_CODIGO": 0, "datos": {"p_sin": 9}}),
            execution("A2 | r1 | PRC_BORRAR_API", {"respuesta": {"P_CODIGO": "1031", "P_REGLA": "RN-1"}}, ["P_CODIGO = 0"]),
            execution("A3 | r1 | PRC_ANULAR_API", None),
            execution("ZZ | otra", {"P_CODIGO": 0}),
        ]}}
        result = read_newman_report(report, ["A1", "A2", "A3"])
        self.assertEqual(result["A1"]["salidas"], {"P_CODIGO": 0, "P_SIN": 9})
        self.assertEqual(result["A2"]["salidas"]["P_CODIGO"], "1031")
        self.assertEqual(result["A2"]["aserciones_fallidas"], ["P_CODIGO = 0"])
        self.assertNotIn("A3", result)

    def test_given_two_reports_when_merging_then_later_execution_wins(self) -> None:
        first = {"run": {"executions": [execution("A1 | r", {"P_CODIGO": 9})]}}
        second = {"run": {"executions": [execution("A1 | r", {"P_CODIGO": 0}), execution("A2 | r", None)]}}
        self.assertEqual(merge_reports([first, second], ["A1", "A2"])["A1"]["salidas"]["P_CODIGO"], 0)

    def test_given_results_when_comparing_then_findings(self) -> None:
        case = {"id": "A1", "esperado": {"codigo": 0, "advertencias": [5020], "mensaje": "ok"}}
        self.assertEqual(expectation_findings(case, {"P_CODIGO": "0", "P_ADVERTENCIAS": "5020|x|", "P_MENSAJE": "ok"}, "COMMIT"), [])
        findings = expectation_findings(case, {"P_CODIGO": 1031, "P_ADVERTENCIAS": "", "P_MENSAJE": "no"}, "COMMIT")
        self.assertEqual(len(findings), 3)
        self.assertEqual(expectation_findings(case, None, "COMMIT"), ["A1 (COMMIT): no se ejecutó"])
        self.assertEqual(warning_codes("5001|a|;5020|b|"), ["5001", "5020"])

    def test_given_rehearsal_and_commit_when_comparing_then_differences(self) -> None:
        case = {"id": "A1"}
        same = {"P_CODIGO": 0, "P_REGLA": None, "P_ADVERTENCIAS": "5020|x|"}
        self.assertEqual(rehearsal_vs_commit(case, same, {**same, "P_CODIGO": "0", "P_REGLA": ""}), [])
        self.assertEqual(len(rehearsal_vs_commit(case, same, {"P_CODIGO": 9999, "P_REGLA": None, "P_ADVERTENCIAS": ""})), 2)

    def test_given_counts_when_comparing_then_only_comparable_tables(self) -> None:
        tables = sample_campaign()["tablas"]
        predicted = {"AVISOS": [1, 0], "VALORES": [2, 0], "CONSECUTIVO": [1, 1], "BITACORA": [1, 0]}
        observed = {"AVISOS": (1, 0), "VALORES": (3, 0), "CONSECUTIVO": (5, 5), "BITACORA": (9, 0)}
        self.assertEqual(compare_counts(predicted, observed, tables), [{"tabla": "VALORES", "ensayo": [2, 0], "commit": [3, 0]}])

    def test_given_invariant_when_evaluating_then_operator_and_applicability(self) -> None:
        invariant = {"esperado": {"op": ">=", "valor": 1}, "requiere_exito": ["PRC_ALTA_API"]}
        self.assertTrue(invariant_holds(invariant, 2))
        self.assertFalse(invariant_holds(invariant, 0))
        self.assertFalse(invariant_applies(invariant, {"PRC_BORRAR_API"}))
        self.assertTrue(invariant_applies(invariant, {"PRC_ALTA_API", "PRC_BORRAR_API"}))


class RehearsalDifferenceTest(unittest.TestCase):
    def anular(self) -> dict:
        case = step("A3", "A2", "PRC_ANULAR_API")
        case.update({"esperado_ensayo": {"codigo": 1301}, "espera_despues_de": "A1", "espera_segundos": 60, "solo_commit_tablas": ["VALORES"]})
        return case

    def test_given_rehearsal_expectation_when_checking_then_stage_decides_expected_code(self) -> None:
        case = self.anular()
        self.assertEqual(expectation_findings(case, {"P_CODIGO": 1301}, "ensayo"), [])
        self.assertTrue(expectation_findings(case, {"P_CODIGO": 1301}, "COMMIT"))
        self.assertTrue(expectation_findings(case, {"P_CODIGO": 0}, "ensayo"))

    def test_given_rehearsal_expectation_when_comparing_with_commit_then_not_a_finding(self) -> None:
        self.assertEqual(rehearsal_vs_commit(self.anular(), {"P_CODIGO": 1301, "P_REGLA": "RN-234-C"}, {"P_CODIGO": 0}), [])

    def test_given_commit_only_tables_when_comparing_counts_then_skipped(self) -> None:
        tables = [{"tabla": "VALORES"}, {"tabla": "AVISOS"}]
        self.assertTrue(compare_counts({"VALORES": (1, 0), "AVISOS": (1, 0)}, {"VALORES": (2, 0), "AVISOS": (1, 0)}, tables))
        self.assertEqual(compare_counts({"VALORES": (1, 0), "AVISOS": (1, 0)}, {"VALORES": (2, 0), "AVISOS": (1, 0)}, tables, {"VALORES"}), [])

    def test_given_chain_ending_in_rehearsal_difference_when_predicting_then_last_predictable_case(self) -> None:
        executed = [alta("A1", "r1"), step("A2", "A1", "PRC_BORRAR_API"), self.anular()]
        self.assertEqual(prediction_case_id(executed), "A2")
        self.assertEqual(commit_only_tables(executed), {"VALORES"})
        self.assertEqual(prediction_case_id(executed[:1]), "A1")

    def test_given_wait_when_building_collection_then_request_waits_from_anchor_confirmation(self) -> None:
        campaign = sample_campaign()
        campaign["casos"][2].update({"espera_despues_de": "A1", "espera_segundos": 90})
        items = {item["name"].split(" | ")[0]: item for item in build_collection(campaign, TEMPLATE)["item"]}
        script = "\n".join(items["A3"]["event"][0]["script"]["exec"])
        self.assertIn("hecho_A1", script)
        self.assertIn("90 * 1000", script)
        self.assertIn("setTimeout", script)
        self.assertNotIn("setTimeout", "\n".join(items["B3"]["event"][0]["script"]["exec"]))


class EvidenceTest(unittest.TestCase):
    def verification(self, findings: list, code: object = 0) -> dict:
        return {"hallazgos": findings, "casos": [{"id": "A1", "commit": code}, {"id": "A2", "commit": 0}]}

    def campaign(self) -> dict:
        campaign = sample_campaign()
        campaign["casos"][0]["catalogo"] = ["TC-NUEVO", "TC-VIEJO"]
        campaign["casos"][1]["catalogo"] = ["TC-OTRO"]
        return campaign

    def test_given_no_findings_when_registering_then_new_catalog_cases_only(self) -> None:
        entries = evidence_entries(self.campaign(), self.verification([]), {"TC-VIEJO"}, "2026-12-16")
        self.assertEqual(sorted(entries), ["TC-NUEVO", "TC-OTRO"])
        self.assertEqual(entries["TC-NUEVO"]["via"], "commit")
        self.assertNotIn("100", json.dumps(entries))

    def test_given_any_finding_when_registering_then_nothing(self) -> None:
        finding = [{"severidad": "revisar", "tipo": "invariante", "detalle": "x"}]
        self.assertEqual(evidence_entries(self.campaign(), self.verification(finding), set(), "2026-12-16"), {})

    def test_given_unexpected_code_when_registering_then_case_skipped(self) -> None:
        entries = evidence_entries(self.campaign(), self.verification([], code=1022), set(), "2026-12-16")
        self.assertEqual(sorted(entries), ["TC-OTRO"])


class ScrubTest(unittest.TestCase):
    def test_given_report_with_secrets_when_scrubbing_then_removed(self) -> None:
        report = {"environment": {"values": [{"key": "clientSecret", "value": "s3cr3t"}]}, "globals": {},
                  "collection": {"variable": [{"key": "accessToken", "value": "tok"}, {"key": "camp_sol_A", "value": "1"}]},
                  "run": {"executions": [{"request": {"header": [{"key": "Authorization", "value": "tok"}]}}]}}
        text = json.dumps(campana.scrub_report(report))
        self.assertNotIn("s3cr3t", text)
        self.assertNotIn("tok", text)
        self.assertIn('"camp_sol_A", "value": "1"', text)


class StaleStateTest(unittest.TestCase):
    def test_given_previous_state_when_regenerating_collection_then_state_archived(self) -> None:
        # Given: el estado exportado por newman de una corrida anterior (correr-campana.ps1 lo prefiere a la colección)
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            (folder / campana.STATE_FILE).write_text('{"viejo": true}', encoding="utf-8")
            # When
            with mock.patch("builtins.print"):
                campana._archive_stale_state(folder)
            # Then: ya no está con el nombre que usa el script, pero se conserva su contenido
            self.assertFalse((folder / campana.STATE_FILE).exists())
            archived = list(folder.glob("estado_coleccion_*.json"))
            self.assertEqual(len(archived), 1)
            self.assertEqual(archived[0].read_text(encoding="utf-8"), '{"viejo": true}')


# ------------------------------------------------------------------ base falsa en memoria


class FakeDb:
    """Tablas en memoria con transacciones por sesión: lo pendiente solo lo ve su sesión hasta el COMMIT."""

    def __init__(self, defect: bool = False) -> None:
        self.committed = {"AVISOS": [], "VALORES": [], "CONSECUTIVO": [("0",)], "BITACORA": []}
        self.defect = defect  # con COMMIT el alta escribe un valor de más: la verificación debe detectarlo
        self.next_sin = 900

    def write(self, session: "FakeSession", procedure: str, params: dict) -> dict:
        tables = session.view()
        if procedure == "PRC_ALTA_API":
            self.next_sin += 1
            sin, sol = str(self.next_sin), str(params["p_sol"])
            tables["AVISOS"].append((sol, sin, "VIGENTE"))
            tables["VALORES"] += [(sin, "RE01"), (sin, "RE02")]
            if self.defect and params["p_confirmar"] == "S":
                tables["VALORES"].append((sin, "EXTRA"))
            tables["CONSECUTIVO"] = [(str(self.next_sin),)]
            self.committed["BITACORA"].append((sin,))  # autónoma: se confirma aunque haya ROLLBACK
            result = {"P_CODIGO": 0, "P_SIN": int(sin), "P_ADVERTENCIAS": "5020|x|", "P_MENSAJE": "ok"}
        elif procedure == "PRC_BORRAR_API":
            sin = str(params["p_sin"])
            tables["VALORES"] = [row for row in tables["VALORES"] if row != (sin, "RE02")]
            result = {"P_CODIGO": 0, "P_MENSAJE": "Concepto borrado"}
        else:
            sin = str(params["p_sin"])
            tables["AVISOS"] = [(r[0], r[1], "ANULADO") if r[1] == sin else r for r in tables["AVISOS"]]
            result = {"P_CODIGO": 0, "P_MENSAJE": "anulado"}
        session.pending = tables
        if params["p_confirmar"] == "S":
            session.commit()
        return {"P_REGLA": None, "P_ADVERTENCIAS": "", **result}

    def rows(self, session: "FakeSession", table: str, binds: dict) -> list[tuple]:
        data = session.view()[table]
        if table == "AVISOS":
            return [(r[0], r[1], r[2]) for r in data if r[0] == str(binds["sol"])]
        if table == "VALORES":
            return [r for r in data if r[0] == str(binds["sin"])]
        return list(data)


class FakeSession:
    def __init__(self, db: FakeDb) -> None:
        self.db, self.pending = db, None

    def view(self) -> dict:
        return copy.deepcopy(self.pending if self.pending is not None else self.db.committed)

    def commit(self) -> None:
        autonomous = self.db.committed["BITACORA"]
        self.db.committed = {**self.pending, "BITACORA": autonomous}
        self.pending = None

    def rollback(self) -> None:
        self.pending = None

    def cursor(self) -> "FakeSession":
        return self

    def execute(self, sql: str, binds: dict) -> None:
        self.last = sum(1 for row in self.db.committed["AVISOS"] if row[0] == str(binds.get("sol")))

    def fetchone(self) -> tuple:
        return (self.last,)

    def __enter__(self) -> "FakeSession":
        return self

    def __exit__(self, *exc) -> None:
        self.pending = None


class FlowTest(unittest.TestCase):
    """Ensayo, línea base, COMMIT (simulado como lo haría newman) y verificación, con la base falsa."""

    def run_flow(self, defect: bool) -> tuple[int, dict]:
        db = FakeDb(defect)
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        folder = Path(tmp.name) / "runs" / "X__PKG" / "campanas" / "prueba"
        folder.mkdir(parents=True)
        campaign = {**sample_campaign(), "_dir": str(folder)}

        def fake_capture(cursor, campaign, binds):
            state = {}
            for table in campaign["tablas"]:
                needed = {"AVISOS": "sol", "VALORES": "sin", "BITACORA": "t0"}.get(table["tabla"])
                state[table["tabla"]] = ({"omitida": "x"} if needed and needed not in binds
                                         else {"columnas": ["C"], "filas": [list(r) for r in db.rows(cursor, table["tabla"], binds)]})
            return state

        patches = [mock.patch.object(campana, "connection_settings", return_value={"host": "10.1.2.76"}),
                   mock.patch.object(campana, "connect", side_effect=lambda settings: FakeSession(db)),
                   mock.patch.object(campana, "capture", side_effect=fake_capture),
                   mock.patch.object(campana, "call_api", side_effect=lambda cur, o, p, proc, params: db.write(cur, proc, params)),
                   mock.patch.object(campana, "client_info", return_value="")]
        for patch in patches:
            patch.start()
            self.addCleanup(patch.stop)
        args = mock.Mock(confirmar_ensayo=True, reporte=[])
        with mock.patch("builtins.print"):
            self.assertEqual(campana.stage_rehearsal(campaign, args), 0)
            self.assertEqual(db.committed["AVISOS"], [], "el ensayo no debe dejar nada confirmado")
            campana.stage_baseline(campaign, args)
        # COMMIT como lo haría newman: en orden, con las salidas de los pasos anteriores
        session, outputs, executions = FakeSession(db), {}, []
        for chain in chains(campaign):
            for case in chain:
                result = db.write(session, case["operacion"], case_parameters(campaign, case, outputs, "commit"))
                outputs[case["id"]] = result
                executions.append(execution(f"{case['id']} | {case['rama']}", result))
        (folder / "reporte.json").write_text(json.dumps({"run": {"executions": executions}}), encoding="utf-8")
        args.reporte = ["reporte.json"]
        with mock.patch("builtins.print"):
            code = campana.stage_verify(campaign, args)
        return code, json.loads((folder / "verificacion.json").read_text(encoding="utf-8"))

    def test_given_package_that_commits_what_it_rehearsed_when_verifying_then_no_defects(self) -> None:
        code, verification = self.run_flow(defect=False)
        self.assertEqual(code, 0, verification["hallazgos"])
        self.assertEqual([row["commit"] for row in verification["casos"]], [0] * 10)
        self.assertEqual(verification["autonomas"], {"BITACORA": 4})

    def test_given_package_that_writes_more_on_commit_when_verifying_then_defect_per_chain(self) -> None:
        code, verification = self.run_flow(defect=True)
        self.assertEqual(code, 1)
        writes = [f for f in verification["hallazgos"] if f["tipo"] == "escritura"]
        self.assertEqual(len(writes), 4)
        self.assertTrue(all("VALORES" in f["detalle"] for f in writes))
        report = render_report(sample_campaign(), verification)
        self.assertIn("4 posibles defectos", report)


if __name__ == "__main__":
    unittest.main()
