"""Pruebas de la clasificación por lotes con un agente simulado que escribe la clasificación de los ids de su lote."""
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory import agent_runner  # noqa: E402
from factory.agent_runner import AgentCall, AgentError  # noqa: E402
from factory.classify_lotes import BATCH_SIZE, BATCH_THRESHOLD, should_batch, split_batches  # noqa: E402
from factory.config import RunParams  # noqa: E402
from factory.phases import run_classify  # noqa: E402

BATCH_RE = re.compile(r"Eres el lote (\d+) de (\d+)")
OUTPUT_RE = re.compile(r"en (\S*classification_lote_\d+\.json)")
IDS_RE = re.compile(r"R-G\d+-\d+")
SHARED_TAG = "RN-900"


def raw_rule(rule_id: str, doc_rn: str | None) -> dict:
    """Regla cruda mínima y válida del perfil funcionalidades."""
    return {
        "id": rule_id, "doc_rn": doc_rn, "novedades": ["F1"], "tipo": "validacion_campo", "descripcion": f"Regla {rule_id}",
        "condicion": "x", "mensaje": "m", "origen": "o", "fuente": "fmt:UNIT", "tablas": [], "en_catalogo_doc": True,
        "vigente": True, "confianza": "alta",
    }


def make_catalog(size: int) -> list[dict]:
    """Catálogo de un solo grupo: la regla 1 y la regla del medio comparten doc_rn; las pares no tienen doc_rn."""
    rules = []
    for number in range(1, size + 1):
        doc_rn = SHARED_TAG if number in (1, size // 2 + 1) else (None if number % 2 == 0 else f"RN-{number:03d}")
        rules.append(raw_rule(f"R-G1-{number:03d}", doc_rn))
    return rules


class FakeClassifier:
    """Escribe, para el lote que indica el prompt, una clasificación por cada id; cada décima regla se descarta."""

    def __init__(self, fail_batch: int | None = None) -> None:
        self.calls: list[int] = []
        self.fail_batch = fail_batch
        self.raw_by_id: dict[str, dict] = {}

    def __call__(self, command: list[str], call: AgentCall) -> int:
        prompt = command[-1]
        number = int(BATCH_RE.search(prompt).group(1))
        self.calls.append(number)
        call.log_path.write_text("[tool] Write File\n", encoding="utf-8")
        if number == self.fail_batch:
            return 1
        ids = IDS_RE.findall(prompt.split("Clasifica SOLO", 1)[1].split("Escribe SOLO", 1)[0])
        items = [self.item(rule_id, number, position) for position, rule_id in enumerate(ids, start=1)]
        Path(OUTPUT_RE.search(prompt).group(1)).write_text(json.dumps(items), encoding="utf-8")
        return 0

    def item(self, rule_id: str, batch: int, position: int) -> dict:
        discarded = position % 10 == 0
        doc_rn = self.raw_by_id[rule_id]["doc_rn"]
        return {
            "id": rule_id, "modo_aplicacion": "descartada" if discarded else "directa", "aplica_a_paquete": not discarded,
            "regla_api": None, "motivo": "m", "orden": position,
            "rn_propuesto": doc_rn or f"RN-NEW-L{batch}-{position:02d}",
        }


class ClassifyBatchTests(unittest.TestCase):
    """División en lotes, unión determinista y caché."""

    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.run_dir = Path(self._tmp.name)
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)
        self.params = RunParams(forma="F", alcance=("F1",), paquete="PKG_X")
        self.raw = make_catalog(150)
        (self.run_dir / "sources").mkdir()
        (self.run_dir / "sources" / "doc_excerpt.md").write_text("doc", encoding="utf-8")
        (self.run_dir / "rules_raw.json").write_text(json.dumps(self.raw), encoding="utf-8")

    def classify(self, fake: FakeClassifier) -> None:
        fake.raw_by_id = {rule["id"]: rule for rule in self.raw}
        with mock.patch.object(agent_runner, "_run_to_log", fake):
            run_classify(self.params)

    def rules(self) -> list[dict]:
        return json.loads((self.run_dir / "rules.json").read_text(encoding="utf-8"))

    def test_split_keeps_every_rule_once_and_respects_the_size(self) -> None:
        batches = split_batches(self.raw)
        self.assertEqual([rule_id for batch in batches for rule_id in batch], [rule["id"] for rule in self.raw])
        self.assertTrue(all(len(batch) <= BATCH_SIZE for batch in batches))
        self.assertGreater(len(batches), 1)

    def test_groups_stay_together_when_they_fit(self) -> None:
        raw = [raw_rule(f"R-G{group}-{n:03d}", None) for group in (1, 2, 3) for n in range(1, 31)]
        self.assertEqual([len(batch) for batch in split_batches(raw)], [60, 30])

    def test_every_rule_is_classified_once_with_a_global_order(self) -> None:
        fake = FakeClassifier()
        self.classify(fake)
        rules = self.rules()
        self.assertEqual([rule["id"] for rule in rules], [rule["id"] for rule in self.raw])
        self.assertEqual(sorted(rule["orden"] for rule in rules), list(range(1, 151)))
        applying, skipped = [r for r in rules if r["aplica_a_paquete"]], [r for r in rules if not r["aplica_a_paquete"]]
        self.assertLess(max(r["orden"] for r in applying), min(r["orden"] for r in skipped))

    def test_new_tags_are_renumbered_and_collisions_get_a_suffix(self) -> None:
        self.classify(FakeClassifier())
        tags = [rule["rn_propuesto"] for rule in self.rules() if rule["aplica_a_paquete"]]
        self.assertEqual(len(tags), len(set(tags)))
        self.assertIn(f"{SHARED_TAG}-A", tags)
        self.assertIn(f"{SHARED_TAG}-B", tags)
        self.assertEqual([tag for tag in tags if tag.startswith("RN-NEW-")][:2], ["RN-NEW-01", "RN-NEW-02"])
        self.assertFalse([tag for tag in tags if "-L" in tag])

    def test_second_run_reuses_the_batches_and_gives_the_same_catalog(self) -> None:
        first = FakeClassifier()
        self.classify(first)
        before = (self.run_dir / "rules.json").read_text(encoding="utf-8")
        second = FakeClassifier()
        self.classify(second)
        self.assertEqual(second.calls, [])
        self.assertEqual((self.run_dir / "rules.json").read_text(encoding="utf-8"), before)

    def test_a_failed_batch_keeps_the_others_in_the_cache(self) -> None:
        with self.assertRaises(AgentError):
            self.classify(FakeClassifier(fail_batch=2))
        retry = FakeClassifier()
        self.classify(retry)
        self.assertEqual(retry.calls, [2])

    def test_small_catalogs_and_the_novedades_profile_do_not_use_batches(self) -> None:
        self.assertTrue(should_batch(self.params, self.raw))
        self.assertFalse(should_batch(self.params, make_catalog(BATCH_THRESHOLD)))
        novedades = RunParams(forma="F", alcance=("AC",), paquete="PKG_X")
        self.assertFalse(should_batch(novedades, self.raw))


if __name__ == "__main__":
    unittest.main()
