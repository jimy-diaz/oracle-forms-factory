"""Verificación previa al Gate 2: contrasta design.json con el diccionario de la base, sin LLM.

El diseño no trae SQL, solo descripciones. Un nombre de columna inventado en una descripción llega
intacto al código generado y se descubre en `verify`, después de `generate`. Aquí se detecta antes de
que la persona apruebe el diseño.
"""
import re
from dataclasses import dataclass, field
from pathlib import Path

from factory.db_check import check_columns_in_text, load_dictionary
from factory.db_dictionary import DICTIONARY_FILE

# Identificadores que se parecen a una columna sin serlo: nombres de rutina del diseño, restricciones y prefijos cortados.
RESERVED_PREFIXES = ("PRC_", "FUN_")
NOT_COLUMN_SUFFIXES = ("_FK", "_PK", "_UK", "_")
AFFIRMATIVE_TRANSACTION_RE = re.compile(r"(?i)(?<!no )(?<!sin )(?<!nunca )\bhace(?:n)?\s+(?:un\s+)?(?:COMMIT|ROLLBACK)\b")
FIRST_ORCHESTRATION_SECTION = 6


@dataclass
class DesignCheck:
    """Resultado de la verificación previa.

    Attributes:
        verified: False si no hay diccionario y la comprobación de columnas no se pudo hacer.
        findings: hallazgos que conviene resolver antes de aprobar (columnas inexistentes).
        warnings: avisos para revisar; no bloquean la aprobación.
    """

    verified: bool
    findings: list[str] = field(default_factory=list)
    warnings: list[str] = field(default_factory=list)


def check_design(design: dict, run_dir: Path) -> DesignCheck:
    """Revisa columnas inexistentes en las descripciones y decisiones, y COMMIT o ROLLBACK fuera de las secciones de orquestación.

    Args:
        design: contenido de design.json.
        run_dir: carpeta de la corrida (de ahí se lee db_dictionary.json).
    Returns:
        El resultado; las columnas solo se verifican si existe el diccionario.
    """
    warnings = _transaction_warnings(design)
    path = run_dir / DICTIONARY_FILE
    if not path.exists():
        return DesignCheck(verified=False, warnings=warnings)
    dictionary = load_dictionary(path)
    ignored = _design_names(design)
    findings = [
        f"{label}: {finding}"
        for label, text in _texts(design)
        for finding in check_columns_in_text(text, dictionary, ignored)
        if _is_column_candidate(finding.split(":", 1)[0])
    ]
    return DesignCheck(verified=True, findings=findings, warnings=warnings)


def _design_names(design: dict) -> frozenset[str]:
    """Nombres propios del diseño (procedimientos, constantes, códigos y tipos) que no son columnas."""
    names = {proc["nombre"] for proc in design["procedimientos"]}
    names |= {callee for proc in design["procedimientos"] for callee in proc.get("llama_a", [])}
    names |= {item["nombre"] for key in ("constantes", "tipos", "entrada") for item in design.get(key, [])}
    names |= {item["constante"] for item in design.get("codigos", [])}
    return frozenset(str(name) for name in names)


def _texts(design: dict) -> list[tuple[str, str]]:
    """Pares (etiqueta, texto) donde el diseño puede mencionar columnas."""
    texts = [(proc["nombre"], proc["descripcion"]) for proc in design["procedimientos"]]
    texts += [(f"decisión {item['id']}", f"{item['pregunta']} {item.get('propuesta', '')}") for item in design["decisiones_abiertas"]]
    return texts


def _is_column_candidate(token: str) -> bool:
    """False para nombres de rutina, restricciones y prefijos cortados, que no son columnas."""
    return not token.startswith(RESERVED_PREFIXES) and not token.endswith(NOT_COLUMN_SUFFIXES)


def _transaction_warnings(design: dict) -> list[str]:
    """Procedimientos de secciones anteriores a la 6 cuya descripción afirma hacer COMMIT o ROLLBACK."""
    return [
        f"{proc['nombre']} (sección {proc['seccion']}): su descripción dice que hace COMMIT o ROLLBACK; "
        f"`verify` solo lo admite desde la sección {FIRST_ORCHESTRATION_SECTION} (ignora esto si llama a una rutina externa que ya lo hace)"
        for proc in design["procedimientos"]
        if proc["seccion"] < FIRST_ORCHESTRATION_SECTION and AFFIRMATIVE_TRANSACTION_RE.search(proc["descripcion"])
    ]


def render_section(result: DesignCheck) -> list[str]:
    """Sección de design.md con el resultado de la verificación previa."""
    lines = ["## Verificación previa al Gate 2 (sin LLM)\n"]
    if not result.verified:
        lines.append("Columnas **no verificadas**: falta `db_dictionary.json` (ejecuta `--fase diccionario`).\n")
    elif not result.findings:
        lines.append("Sin columnas inexistentes en las descripciones ni en las decisiones.\n")
    else:
        lines += ["**Hallazgos**: corrígelos con `--fase design --forzar` o acéptalos al aprobar con `--aceptar-hallazgos`.\n"]
        lines += [f"- {item}" for item in result.findings] + [""]
    if result.warnings:
        lines += ["Avisos:\n", *[f"- {item}" for item in result.warnings], ""]
    return lines
