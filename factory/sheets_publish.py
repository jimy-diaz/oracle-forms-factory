"""Publicación de las vistas de reglas en Google Sheets con OAuth del usuario (etapa 2 de la fase hojas).

Cada publicación crea una hoja nueva en el Drive de la persona que se autentica; no actualiza hojas anteriores ni la
comparte (eso lo hace la persona). Seguridad:
- alcance mínimo `drive.file`: la fábrica solo ve los archivos que ella misma crea;
- el secreto del cliente OAuth y el token viven fuera del repositorio (variables de entorno) y nunca se imprimen;
- los valores se escriben con `RAW`, así que ninguna celda se interpreta como fórmula;
- los errores de la API se informan solo con el código HTTP, sin el cuerpo de la respuesta.
Las librerías de Google se importan al usarlas, para que el resto de la fábrica no las necesite.
"""
import os
from pathlib import Path

from factory.config import FACTORY_ROOT
from factory.sheets_views import SheetTable

SCOPES = ("https://www.googleapis.com/auth/drive.file",)
CLIENT_SECRET_ENV = "SAI_GOOGLE_CLIENT_SECRET"
TOKEN_ENV = "SAI_GOOGLE_TOKEN"
DEFAULT_TOKEN_PATH = Path.home() / ".sai_factory" / "google_token.json"
HTTP_TIMEOUT_SECONDS = 60


class SheetsError(Exception):
    """Error de la publicación en Google Sheets."""


class CredencialesNoConfiguradas(SheetsError):
    """Faltan o son inválidas las credenciales OAuth para publicar."""


class ErrorApiSheets(SheetsError):
    """La API de Google respondió con error o no se pudo alcanzar."""


def _outside_repo(path: Path, variable: str) -> Path:
    """Valida que un archivo de credenciales no esté dentro del repositorio (podría versionarse por error)."""
    resolved = path.expanduser().resolve()
    if resolved == FACTORY_ROOT or FACTORY_ROOT in resolved.parents:
        raise CredencialesNoConfiguradas(f"{variable} apunta dentro del repositorio; usa una ruta fuera de {FACTORY_ROOT.name}/")
    return resolved


def credential_paths() -> tuple[Path, Path]:
    """Rutas del secreto del cliente OAuth y del token del usuario, tomadas del entorno.

    Returns:
        (secreto del cliente, token). El token usa `~/.sai_factory/google_token.json` si no se define SAI_GOOGLE_TOKEN.
    Raises:
        CredencialesNoConfiguradas: si falta SAI_GOOGLE_CLIENT_SECRET, el archivo no existe o alguna ruta está dentro del repo.
    """
    secret = os.environ.get(CLIENT_SECRET_ENV, "").strip()
    if not secret:
        raise CredencialesNoConfiguradas(f"Define {CLIENT_SECRET_ENV} con la ruta del JSON del cliente OAuth (ver README)")
    secret_path = _outside_repo(Path(secret), CLIENT_SECRET_ENV)
    if not secret_path.is_file():
        raise CredencialesNoConfiguradas(f"No existe el archivo indicado en {CLIENT_SECRET_ENV}")
    token_path = _outside_repo(Path(os.environ.get(TOKEN_ENV, "").strip() or DEFAULT_TOKEN_PATH), TOKEN_ENV)
    return secret_path, token_path


def _save_token(token_path: Path, credentials) -> None:
    """Guarda el token del usuario, con permisos restringidos donde el sistema los soporta."""
    token_path.parent.mkdir(parents=True, exist_ok=True)
    token_path.write_text(credentials.to_json(), encoding="utf-8")
    try:
        token_path.chmod(0o600)
    except OSError:
        pass


def load_credentials(secret_path: Path, token_path: Path):
    """Credenciales del usuario: reutiliza el token guardado, lo renueva o abre el navegador para que la persona autorice.

    Args:
        secret_path: JSON del cliente OAuth (aplicación de escritorio).
        token_path: dónde se guarda el token del usuario.
    Returns:
        Credenciales válidas.
    Raises:
        CredencialesNoConfiguradas: si el JSON del cliente no es válido.
    """
    from google.auth.exceptions import RefreshError
    from google.auth.transport.requests import Request
    from google.oauth2.credentials import Credentials
    from google_auth_oauthlib.flow import InstalledAppFlow

    credentials = Credentials.from_authorized_user_file(str(token_path), list(SCOPES)) if token_path.is_file() else None
    if credentials and credentials.valid:
        return credentials
    if credentials and credentials.expired and credentials.refresh_token:
        try:
            credentials.refresh(Request())
            _save_token(token_path, credentials)
            return credentials
        except RefreshError:
            credentials = None
    try:
        flow = InstalledAppFlow.from_client_secrets_file(str(secret_path), list(SCOPES))
    except (ValueError, KeyError) as error:
        raise CredencialesNoConfiguradas(f"El archivo de {CLIENT_SECRET_ENV} no es un cliente OAuth de escritorio válido") from error
    credentials = flow.run_local_server(port=0)
    _save_token(token_path, credentials)
    return credentials


def build_service(credentials):
    """Cliente de la API de Sheets con tiempo de espera acotado."""
    import google_auth_httplib2
    import httplib2
    from googleapiclient.discovery import build

    http = google_auth_httplib2.AuthorizedHttp(credentials, http=httplib2.Http(timeout=HTTP_TIMEOUT_SECONDS))
    return build("sheets", "v4", http=http, cache_discovery=False)


def _create_request(title: str, tables: tuple[SheetTable, ...]) -> dict:
    """Cuerpo de `spreadsheets.create`: una pestaña por vista, con la fila de encabezado congelada."""
    return {
        "properties": {"title": title},
        "sheets": [{"properties": {"title": table.name, "gridProperties": {"frozenRowCount": 1}}} for table in tables],
    }


def _values_request(tables: tuple[SheetTable, ...]) -> dict:
    """Cuerpo de `values.batchUpdate`: encabezados y filas de cada pestaña, escritos como texto (`RAW`)."""
    return {
        "valueInputOption": "RAW",
        "data": [{"range": f"'{table.name}'!A1", "values": [list(table.headers), *table.rows]} for table in tables],
    }


def _format_requests(sheet_ids: dict[str, int]) -> list[dict]:
    """Encabezado en negritas y filtro automático en cada pestaña."""
    requests: list[dict] = []
    for sheet_id in sheet_ids.values():
        header = {"sheetId": sheet_id, "startRowIndex": 0, "endRowIndex": 1}
        requests.append({"repeatCell": {
            "range": header, "cell": {"userEnteredFormat": {"textFormat": {"bold": True}}}, "fields": "userEnteredFormat.textFormat.bold",
        }})
        requests.append({"setBasicFilter": {"filter": {"range": {"sheetId": sheet_id}}}})
    return requests


def publish_tables(service, title: str, tables: tuple[SheetTable, ...]) -> str:
    """Crea la hoja de cálculo con las vistas y devuelve su URL.

    Args:
        service: cliente de la API de Sheets (`spreadsheets()`).
        title: título de la hoja de cálculo nueva.
        tables: vistas, una pestaña cada una.
    Returns:
        URL de la hoja creada.
    Raises:
        ErrorApiSheets: si la API responde con error o no se alcanza.
    """
    from googleapiclient.errors import HttpError

    spreadsheets = service.spreadsheets()
    try:
        created = spreadsheets.create(body=_create_request(title, tables), fields="spreadsheetId,spreadsheetUrl,sheets.properties").execute()
        spreadsheet_id = created["spreadsheetId"]
        spreadsheets.values().batchUpdate(spreadsheetId=spreadsheet_id, body=_values_request(tables)).execute()
        sheet_ids = {sheet["properties"]["title"]: sheet["properties"]["sheetId"] for sheet in created["sheets"]}
        spreadsheets.batchUpdate(spreadsheetId=spreadsheet_id, body={"requests": _format_requests(sheet_ids)}).execute()
    except HttpError as error:
        raise ErrorApiSheets(f"La API de Google Sheets respondió con error HTTP {error.resp.status}") from error
    except OSError as error:
        raise ErrorApiSheets("No se pudo comunicar con la API de Google Sheets (red o tiempo de espera)") from error
    return str(created["spreadsheetUrl"])


def publish_to_sheets(title: str, tables: tuple[SheetTable, ...]) -> str:
    """Autentica al usuario, crea la hoja con las vistas y devuelve su URL.

    Args:
        title: título de la hoja de cálculo nueva.
        tables: vistas, una pestaña cada una.
    Returns:
        URL de la hoja creada.
    Raises:
        CredencialesNoConfiguradas: si faltan las credenciales OAuth.
        ErrorApiSheets: si la API responde con error o no se alcanza.
    """
    secret_path, token_path = credential_paths()
    return publish_tables(build_service(load_credentials(secret_path, token_path)), title, tables)
