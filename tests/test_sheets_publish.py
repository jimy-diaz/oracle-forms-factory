"""Pruebas de la publicación en Google Sheets: el cliente de Google va siempre simulado (sin red ni credenciales reales)."""
import contextlib
import io
import json
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

from googleapiclient.errors import HttpError

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory import sheets_export, sheets_publish  # noqa: E402
from factory.config import FACTORY_ROOT, RunParams  # noqa: E402
from factory.sheets_publish import CredencialesNoConfiguradas, ErrorApiSheets, credential_paths, publish_tables  # noqa: E402
from factory.sheets_views import SheetTable  # noqa: E402
from tests.test_sheets_views import make_rule  # noqa: E402

TABLES = (
    SheetTable("Resumen", ("RN", "Título"), [["RN-001", "Uno"]]),
    SheetTable("Completo", ("RN", "Título", "Aplica"), [["RN-001", "Uno", "Sí"], ["R-002", "Dos", "No"]]),
)
CREATED = {
    "spreadsheetId": "abc123", "spreadsheetUrl": "https://docs.google.com/spreadsheets/d/abc123/edit",
    "sheets": [{"properties": {"title": "Resumen", "sheetId": 10}}, {"properties": {"title": "Completo", "sheetId": 20}}],
}


def fake_service() -> mock.MagicMock:
    """Cliente de Sheets simulado cuyo `create` devuelve la hoja creada."""
    service = mock.MagicMock()
    service.spreadsheets.return_value.create.return_value.execute.return_value = CREATED
    return service


def http_error(status: int) -> HttpError:
    """Error HTTP de Google con un cuerpo que no debe filtrarse al usuario."""
    return HttpError(mock.Mock(status=status), b'{"error": "detalle-interno-secreto"}')


class PublishTablesTest(unittest.TestCase):
    def test_creates_one_sheet_per_view_and_returns_the_url(self) -> None:
        service = fake_service()
        url = publish_tables(service, "Reglas X 2026-11-26", TABLES)
        body = service.spreadsheets.return_value.create.call_args.kwargs["body"]
        self.assertEqual(url, CREATED["spreadsheetUrl"])
        self.assertEqual(body["properties"]["title"], "Reglas X 2026-11-26")
        self.assertEqual([sheet["properties"]["title"] for sheet in body["sheets"]], ["Resumen", "Completo"])

    def test_values_are_sent_raw_with_headers_and_rows(self) -> None:
        service = fake_service()
        publish_tables(service, "t", TABLES)
        body = service.spreadsheets.return_value.values.return_value.batchUpdate.call_args.kwargs["body"]
        self.assertEqual(body["valueInputOption"], "RAW")
        self.assertEqual(body["data"][1]["range"], "'Completo'!A1")
        self.assertEqual(body["data"][1]["values"], [["RN", "Título", "Aplica"], ["RN-001", "Uno", "Sí"], ["R-002", "Dos", "No"]])

    def test_header_is_formatted_on_every_sheet(self) -> None:
        service = fake_service()
        publish_tables(service, "t", TABLES)
        requests = service.spreadsheets.return_value.batchUpdate.call_args.kwargs["body"]["requests"]
        self.assertEqual([request["repeatCell"]["range"]["sheetId"] for request in requests if "repeatCell" in request], [10, 20])
        self.assertEqual(sum("setBasicFilter" in request for request in requests), 2)

    def test_http_error_reports_only_the_status_code(self) -> None:
        service = fake_service()
        service.spreadsheets.return_value.create.return_value.execute.side_effect = http_error(403)
        with self.assertRaises(ErrorApiSheets) as caught:
            publish_tables(service, "t", TABLES)
        self.assertIn("403", str(caught.exception))
        self.assertNotIn("detalle-interno-secreto", str(caught.exception))

    def test_network_failure_becomes_a_generic_api_error(self) -> None:
        service = fake_service()
        service.spreadsheets.return_value.values.return_value.batchUpdate.return_value.execute.side_effect = TimeoutError("host-interno")
        with self.assertRaises(ErrorApiSheets) as caught:
            publish_tables(service, "t", TABLES)
        self.assertNotIn("host-interno", str(caught.exception))


class CredentialPathsTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.secret = Path(self.tmp.name) / "client_secret.json"
        self.secret.write_text("{}", encoding="utf-8")

    def _env(self, **values: str) -> mock.patch.dict:
        return mock.patch.dict(os.environ, values, clear=False)

    def test_missing_client_secret_variable_gives_a_clear_error(self) -> None:
        with mock.patch.dict(os.environ, {}, clear=False):
            os.environ.pop(sheets_publish.CLIENT_SECRET_ENV, None)
            with self.assertRaises(CredencialesNoConfiguradas) as caught:
                credential_paths()
        self.assertIn(sheets_publish.CLIENT_SECRET_ENV, str(caught.exception))

    def test_nonexistent_secret_file_is_rejected(self) -> None:
        with self._env(SAI_GOOGLE_CLIENT_SECRET=str(Path(self.tmp.name) / "no_existe.json")), self.assertRaises(CredencialesNoConfiguradas):
            credential_paths()

    def test_secret_inside_the_repo_is_rejected(self) -> None:
        with self._env(SAI_GOOGLE_CLIENT_SECRET=str(FACTORY_ROOT / "README.md")), self.assertRaises(CredencialesNoConfiguradas) as caught:
            credential_paths()
        self.assertIn("dentro del repositorio", str(caught.exception))

    def test_token_inside_the_repo_is_rejected(self) -> None:
        with self._env(SAI_GOOGLE_CLIENT_SECRET=str(self.secret), SAI_GOOGLE_TOKEN=str(FACTORY_ROOT / "token.json")):
            with self.assertRaises(CredencialesNoConfiguradas):
                credential_paths()

    def test_valid_paths_are_returned_and_token_defaults_to_the_user_home(self) -> None:
        with self._env(SAI_GOOGLE_CLIENT_SECRET=str(self.secret)):
            os.environ.pop(sheets_publish.TOKEN_ENV, None)
            secret_path, token_path = credential_paths()
        self.assertEqual(secret_path, self.secret.resolve())
        self.assertEqual(token_path, sheets_publish.DEFAULT_TOKEN_PATH.resolve())


class PhaseIntegrationTest(unittest.TestCase):
    def setUp(self) -> None:
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.run_dir = Path(self.tmp.name) / "FORMA__PKG_X"
        self.run_dir.mkdir()
        (self.run_dir / "rules.json").write_text(json.dumps([make_rule("RN-001", 1)]), encoding="utf-8")
        patcher = mock.patch.object(RunParams, "run_dir", new_callable=mock.PropertyMock, return_value=self.run_dir)
        patcher.start()
        self.addCleanup(patcher.stop)

    def test_without_the_flag_google_is_never_called(self) -> None:
        with mock.patch.object(sheets_export, "publish_to_sheets") as publish:
            sheets_export.run_sheets_export(RunParams(forma="FORMA", alcance=("F1",), paquete="PKG_X"))
        publish.assert_not_called()

    def test_with_the_flag_it_publishes_both_views_and_prints_only_the_url(self) -> None:
        params = RunParams(forma="FORMA", alcance=("F1",), paquete="PKG_X", publicar_sheets=True)
        output = io.StringIO()
        with mock.patch.object(sheets_export, "publish_to_sheets", return_value=CREATED["spreadsheetUrl"]) as publish, contextlib.redirect_stdout(output):
            target = sheets_export.run_sheets_export(params)
        title, tables = publish.call_args.args
        self.assertTrue(title.startswith("Reglas PKG_X "))
        self.assertEqual([table.name for table in tables], ["Resumen", "Completo"])
        self.assertIn(CREATED["spreadsheetUrl"], output.getvalue())
        self.assertTrue(target.exists())

    def test_publishing_failure_keeps_the_xlsx_already_written(self) -> None:
        params = RunParams(forma="FORMA", alcance=("F1",), paquete="PKG_X", publicar_sheets=True)
        with mock.patch.object(sheets_export, "publish_to_sheets", side_effect=CredencialesNoConfiguradas("falta")):
            with self.assertRaises(CredencialesNoConfiguradas):
                sheets_export.run_sheets_export(params)
        self.assertEqual(len(list((self.run_dir / sheets_export.EXPORT_DIR).glob("*.xlsx"))), 1)


if __name__ == "__main__":
    unittest.main()
