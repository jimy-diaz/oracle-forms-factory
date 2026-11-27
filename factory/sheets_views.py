"""Vistas tabulares de las reglas de una corrida para compartirlas en una hoja de cálculo (sin LLM).

Dos vistas sobre `rules.json`: "Resumen" (solo las reglas que aplican, para negocio) y "Completo" (todas, con el motivo
de descarte, para el equipo técnico). Este módulo solo arma encabezados y filas; escribir el archivo o publicar en Google
Sheets es trabajo de `sheets_export` y `sheets_publish`.
"""
from dataclasses import dataclass
from pathlib import Path

from factory.rule_titles import load_overrides, rule_label, rule_title
from factory.rules_schema import load_json_list

SUMMARY_SHEET = "Resumen"
FULL_SHEET = "Completo"
SUMMARY_HEADERS = ("RN", "Título", "Funcionalidades", "Tipo", "Modo", "Confianza", "Origen", "Tablas")
FULL_HEADERS = (
    "RN", "Título", "Aplica", "Funcionalidades", "Tipo", "Modo", "Confianza", "Origen", "Tablas", "Descripción", "Condición",
    "Regla API", "Motivo de descarte", "Vigente", "Fuente", "En catálogo",
)
FORMULA_PREFIXES = ("=", "+", "-", "@", "\t", "\r")
YES, NO = "Sí", "No"


@dataclass(frozen=True)
class SheetTable:
    """Una pestaña: su nombre, sus encabezados y sus filas de texto."""

    name: str
    headers: tuple[str, ...]
    rows: list[list[str]]


def neutralize(value: object) -> str:
    """Texto seguro para una celda: una celda que empieza con `=`, `+`, `-` o `@` se interpretaría como fórmula.

    Args:
        value: valor de la regla (texto, lista, booleano o vacío).
    Returns:
        El valor como texto; las listas se unen con coma y un prefijo de fórmula se escapa con una comilla simple.
    """
    if isinstance(value, (list, tuple)):
        value = ", ".join(str(item) for item in value)
    text = "" if value is None else str(value).strip()
    return f"'{text}" if text.startswith(FORMULA_PREFIXES) else text


def _yes_no(value: object) -> str:
    """Sí/No para un campo booleano; vacío si la regla no lo trae."""
    return "" if value is None else (YES if value else NO)


def _summary_row(rule: dict, overrides: dict[str, str]) -> list[str]:
    """Fila de la vista Resumen."""
    cells = (
        rule_label(rule), rule_title(rule, overrides), rule.get("novedades"), rule.get("tipo"), rule.get("modo_aplicacion"),
        rule.get("confianza"), rule.get("origen"), rule.get("tablas"),
    )
    return [neutralize(cell) for cell in cells]


def _full_row(rule: dict, overrides: dict[str, str]) -> list[str]:
    """Fila de la vista Completo."""
    cells = (
        rule_label(rule), rule_title(rule, overrides), _yes_no(rule.get("aplica_a_paquete")), rule.get("novedades"), rule.get("tipo"),
        rule.get("modo_aplicacion"), rule.get("confianza"), rule.get("origen"), rule.get("tablas"), rule.get("descripcion"),
        rule.get("condicion"), rule.get("regla_api"), rule.get("motivo"), _yes_no(rule.get("vigente")), rule.get("fuente"),
        _yes_no(rule.get("en_catalogo_doc")),
    )
    return [neutralize(cell) for cell in cells]


def build_views(rules: list[dict], overrides: dict[str, str]) -> tuple[SheetTable, SheetTable]:
    """Arma las dos vistas a partir de las reglas clasificadas.

    Args:
        rules: reglas de `rules.json`.
        overrides: títulos escritos a mano (`reglas_titulos.json`).
    Returns:
        (Resumen, Completo). Resumen solo trae las reglas que aplican; Completo trae todas. Ambas van ordenadas por `orden`.
    """
    ordered = sorted(rules, key=lambda rule: rule.get("orden", 0))
    applicable = [rule for rule in ordered if rule.get("aplica_a_paquete")]
    summary = SheetTable(SUMMARY_SHEET, SUMMARY_HEADERS, [_summary_row(rule, overrides) for rule in applicable])
    full = SheetTable(FULL_SHEET, FULL_HEADERS, [_full_row(rule, overrides) for rule in ordered])
    return summary, full


def load_views(run_dir: Path) -> tuple[SheetTable, SheetTable]:
    """Lee `rules.json` y `reglas_titulos.json` de la corrida y arma las dos vistas.

    Args:
        run_dir: carpeta de la corrida.
    Returns:
        (Resumen, Completo).
    Raises:
        FileNotFoundError: si la corrida aún no tiene `rules.json` (ejecutar extract y classify).
        ValueError: si `rules.json` o `reglas_titulos.json` no tienen el formato esperado.
    """
    rules_path = run_dir / "rules.json"
    if not rules_path.exists():
        raise FileNotFoundError(f"No hay {rules_path}: ejecuta antes las fases extract y classify")
    return build_views(load_json_list(rules_path), load_overrides(run_dir))
