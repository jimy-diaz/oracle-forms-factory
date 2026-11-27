"""Fase hojas: exporta las reglas de la corrida a un archivo .xlsx para importarlo a Google Sheets (sin LLM).

El libro lleva dos pestañas: "Resumen" (reglas que aplican, para negocio) y "Completo" (todas, para el equipo técnico).
Cada ejecución escribe un archivo nuevo con la fecha en `runs/<corrida>/exportacion/`; no pisa los anteriores de otro día.
No cambia `rules.json` ni invalida gates.
"""
from datetime import date
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Font
from openpyxl.utils import get_column_letter

from factory.config import RunParams
from factory.sheets_publish import publish_to_sheets
from factory.sheets_views import SheetTable, load_views

EXPORT_DIR = "exportacion"
COLUMN_WIDTH_MIN = 10
COLUMN_WIDTH_MAX = 60
SAMPLE_ROWS = 200


def export_path(params: RunParams, day: date | None = None) -> Path:
    """Ruta del archivo de la exportación: `exportacion/REGLAS_<paquete>_<AAAA-MM-DD>.xlsx` dentro de la corrida."""
    return params.run_dir / EXPORT_DIR / f"REGLAS_{params.paquete}_{(day or date.today()).isoformat()}.xlsx"


def _column_width(table: SheetTable, index: int) -> int:
    """Ancho de una columna según su encabezado y las primeras filas, entre COLUMN_WIDTH_MIN y COLUMN_WIDTH_MAX."""
    longest = max([len(table.headers[index]), *(len(row[index]) for row in table.rows[:SAMPLE_ROWS])])
    return max(COLUMN_WIDTH_MIN, min(longest + 2, COLUMN_WIDTH_MAX))


def _fill_sheet(sheet, table: SheetTable) -> None:
    """Escribe encabezado (en negritas, fila congelada, filtro) y filas; todo como texto para que ninguna celda sea una fórmula."""
    sheet.append(list(table.headers))
    for cell in sheet[1]:
        cell.font = Font(bold=True)
    for row in table.rows:
        sheet.append(row)
    for row in sheet.iter_rows(min_row=2):
        for cell in row:
            cell.data_type = "s"
    for index in range(len(table.headers)):
        sheet.column_dimensions[get_column_letter(index + 1)].width = _column_width(table, index)
    sheet.freeze_panes = "A2"
    sheet.auto_filter.ref = sheet.dimensions


def build_workbook(tables: tuple[SheetTable, ...]) -> Workbook:
    """Libro con una pestaña por vista, en el orden recibido."""
    workbook = Workbook()
    workbook.remove(workbook.active)
    for table in tables:
        _fill_sheet(workbook.create_sheet(table.name), table)
    return workbook


def run_sheets_export(params: RunParams) -> Path:
    """Fase hojas: escribe el .xlsx con las pestañas Resumen y Completo.

    Args:
        params: parámetros de la corrida.
    Returns:
        Ruta del archivo escrito.
    Raises:
        FileNotFoundError: si la corrida aún no tiene `rules.json`.
        ValueError: si `rules.json` o `reglas_titulos.json` no tienen el formato esperado.
        SheetsError: si se pidió publicar y faltan credenciales o la API de Google falla (el .xlsx ya quedó escrito).
    """
    tables = load_views(params.run_dir)
    target = export_path(params)
    target.parent.mkdir(parents=True, exist_ok=True)
    build_workbook(tables).save(target)
    if params.publicar_sheets:
        url = publish_to_sheets(f"Reglas {params.paquete} {date.today().isoformat()}", tables)
        print(f"[hojas] Hoja publicada en Google Sheets (compártela desde Drive): {url}")
    return target
