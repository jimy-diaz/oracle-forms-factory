"""Títulos cortos de las reglas para los documentos de reglas (sin LLM).

Las reglas del catálogo no tienen título: su descripción mide una mediana de 300 caracteres. Aquí se saca el título
de la primera frase de la descripción. Un título mejor se puede escribir a mano en `reglas_titulos.json` de la corrida
(`{"RN-001": "Con módulo 3 se deshabilitan novedades"}`): vive aparte de `rules.json` para no invalidar el Gate 1.
"""
import json
import re
import unicodedata
from pathlib import Path

TITLES_FILE = "reglas_titulos.json"
TITLE_MAX = 110
TITLE_MIN_CUT = 45
TITLE_FALLBACK_CUT = 20
SENTENCE_END_RE = re.compile(r"(?<=[.!?])\s+(?=[A-ZÁÉÍÓÚÑ¿¡\"'(`])")
ABBREVIATION_END_RE = re.compile(r"(?i)(?:^|\W)(?:p\.ej|etc|ej|ing|sr|sra|dr|nro|vs)\.$")
SOFT_BREAKS = (", ", "; ", ": ", " - ", " (", ") ")


def slugify(text: str) -> str:
    """Identificador de ancla: sin acentos, en minúsculas y con guiones. Debe coincidir con `slugify` del tablero."""
    plain = unicodedata.normalize("NFD", text).encode("ascii", "ignore").decode("ascii").lower()
    return re.sub(r"[^a-z0-9]+", "-", plain).strip("-")


def _first_sentence(text: str) -> str:
    """Primera frase del texto; un punto tras una abreviatura (p.ej., etc., Ing.) no cierra la frase."""
    for match in SENTENCE_END_RE.finditer(text):
        if not ABBREVIATION_END_RE.search(text[: match.start()]):
            return text[: match.start()]
    return text

def short_title(description: str, limit: int = TITLE_MAX) -> str:
    """Primera frase de la descripción, de como máximo `limit` caracteres.

    Si la frase es más larga, se corta en la última coma, punto y coma o dos puntos que deje al menos TITLE_MIN_CUT
    caracteres; sin ninguno, en el último espacio. El texto cortado termina en puntos suspensivos.

    Args:
        description: descripción completa de la regla.
        limit: largo máximo del título.
    Returns:
        El título, sin punto final. Vacío si la descripción está vacía.
    """
    text = re.sub(r"\s+", " ", str(description or "")).strip()
    if not text:
        return ""
    sentence = _first_sentence(text).rstrip(".")
    if len(sentence) <= limit:
        return sentence
    window = sentence[: limit - 1]
    cut = _best_cut(window)
    return window[:cut].rstrip(" ,;:-(") + "…"


def _is_balanced(prefix: str) -> bool:
    """True si el texto no deja paréntesis ni comillas simples abiertos."""
    return prefix.count("(") == prefix.count(")") and prefix.count("'") % 2 == 0


def _best_cut(window: str) -> int:
    """Posición donde cortar: el último separador blando que no deje algo abierto y deje al menos TITLE_MIN_CUT caracteres
    (o TITLE_FALLBACK_CUT si no hay otro).

    Si no hay ninguno, el último espacio; si tampoco, el final de la ventana.
    """
    positions = sorted((m.start() + (1 if mark == ") " else 0) for mark in SOFT_BREAKS for m in re.finditer(re.escape(mark), window)), reverse=True)
    for minimum in (TITLE_MIN_CUT, TITLE_FALLBACK_CUT):
        for position in positions:
            if position >= minimum and _is_balanced(window[:position]):
                return position
    space = window.rfind(" ")
    return space if space > 0 else len(window)

def load_overrides(run_dir: Path) -> dict[str, str]:
    """Títulos escritos a mano en `reglas_titulos.json` (etiqueta de la regla -> título); vacío si no existe.

    Raises:
        ValueError: si el archivo no es un objeto de textos.
    """
    path = run_dir / TITLES_FILE
    if not path.exists():
        return {}
    data = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(data, dict) or not all(isinstance(value, str) for value in data.values()):
        raise ValueError(f"{TITLES_FILE} debe ser un objeto {{etiqueta: título}}")
    return data


def rule_label(rule: dict) -> str:
    """Etiqueta con la que se muestra una regla: el RN propuesto si aplica, y su id si no (los descartados repiten RN)."""
    return str(rule.get("rn_propuesto") or rule.get("id")) if rule.get("aplica_a_paquete") else str(rule.get("id"))


def rule_title(rule: dict, overrides: dict[str, str]) -> str:
    """Título de una regla: el escrito a mano si existe y, si no, el sacado de la descripción."""
    return overrides.get(rule_label(rule)) or short_title(rule.get("descripcion", ""))
