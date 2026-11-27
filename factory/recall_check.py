"""Mide qué reglas del paquete existente fueron recuperadas por la fábrica (solo PoC)."""
import json
import re
from pathlib import Path

from factory.config import PERFIL_FUNCIONALIDADES, RunParams
from factory.perfil_funcionalidades import catalog_rule_descriptions

RN_TAG_RE = re.compile(r"RN-(\d+(?:/\d+)*)(?:-([A-Z]+))?")
RN_NUMBER_RE = re.compile(r"RN-?0*(\d+)")


def read_reference_rules(pkb_path: Path) -> dict[int, str]:
    """Lee las etiquetas RN-xx del paquete existente.

    Returns:
        Mapa número de regla -> primera línea descriptiva encontrada en el paquete.
    """
    lines = pkb_path.read_text(encoding="utf-8", errors="replace").splitlines()
    reference: dict[int, str] = {}
    for idx, line in enumerate(lines):
        for match in RN_TAG_RE.finditer(line):
            description = _describe(lines, idx, match.group(0))
            for number in match.group(1).split("/"):
                reference.setdefault(int(number), description)
    return reference


def _describe(lines: list[str], idx: int, tag: str) -> str:
    """Une la línea de la etiqueta con hasta 2 líneas de comentario siguientes."""
    first = lines[idx].split(tag, 1)[1].lstrip(" :/0123456789-")
    parts = [first] + [_clean_comment(line) for line in lines[idx + 1 : idx + 3]]
    text = " ".join(part for part in parts if part).strip()
    return text[:160] or lines[idx].strip()


def _clean_comment(line: str) -> str:
    """Quita marcadores de comentario PL/SQL de una línea."""
    return line.strip().lstrip("*-/ ").strip()


def factory_rule_numbers(rules: list[dict]) -> dict[int, list[str]]:
    """Mapa número RN -> ids de reglas de la fábrica que aplican al paquete."""
    found: dict[int, list[str]] = {}
    for rule in rules:
        if not rule.get("aplica_a_paquete"):
            continue
        for tag in (rule.get("doc_rn"), rule.get("rn_propuesto")):
            number = RN_NUMBER_RE.search(tag or "")
            if number:
                found.setdefault(int(number.group(1)), []).append(rule["id"])
    return {number: list(dict.fromkeys(ids)) for number, ids in found.items()}


def build_report(reference: dict[int, str], found: dict[int, list[str]]) -> str:
    """Construye el reporte de recall en markdown."""
    covered = sorted(set(reference) & set(found))
    missing = sorted(set(reference) - set(found))
    extra = sorted(set(found) - set(reference))
    recall = len(covered) / len(reference) if reference else 0.0
    lines = [
        "# Reporte de recall (fábrica vs paquete existente)\n",
        f"- Reglas en el paquete existente: {len(reference)}",
        f"- Recuperadas por la fábrica: {len(covered)} ({recall:.0%})",
        f"- Faltantes: {len(missing)}",
        f"- Extra en la fábrica (no etiquetadas en el paquete): {len(extra)}\n",
        "> Aviso: el cruce es por número de RN. El paquete reutiliza números con otro",
        "> significado (p.ej. RN-20 = incremento > 20%), así que revisa cada fila a mano.\n",
        "## Faltantes (en el paquete, no en la fábrica)\n",
        "| RN | Descripción en el paquete |\n|---|---|",
    ]
    lines += [f"| RN-{n:02d} | {reference[n]} |" for n in missing]
    lines += ["\n## Recuperadas\n", "| RN | Paquete | Reglas de la fábrica |\n|---|---|---|"]
    lines += [f"| RN-{n:02d} | {reference[n]} | {', '.join(found[n])} |" for n in covered]
    lines += ["\n## Extra en la fábrica\n", "| RN | Reglas de la fábrica |\n|---|---|"]
    lines += [f"| RN-{n:02d} | {', '.join(found[n])} |" for n in extra]
    return "\n".join(lines) + "\n"


def build_catalog_report(reference: dict[int, str], rules: list[dict]) -> str:
    """Reporte de cobertura de las reglas del catálogo RN del documento (perfil funcionalidades, sin paquete guía).

    Args:
        reference: número de RN -> descripción, tomado del documento.
        rules: reglas clasificadas (todas, también las descartadas).
    """
    by_number: dict[int, list[dict]] = {}
    for rule in rules:
        for number in re.findall(r"RN-0*(\d+)", str(rule.get("doc_rn") or "")):
            by_number.setdefault(int(number), []).append(rule)
    applied = sorted(n for n in reference if any(r.get("aplica_a_paquete") for r in by_number.get(n, [])))
    discarded = sorted(n for n in reference if n in by_number and n not in applied)
    missing = sorted(n for n in reference if n not in by_number)
    extra = [r for r in rules if not r.get("doc_rn") and r.get("aplica_a_paquete")]
    lines = [
        "# Cobertura del catálogo RN del documento\n",
        f"- RN del documento en el alcance: {len(reference)}",
        f"- Con al menos una regla que aplica al paquete: {len(applied)} ({len(applied) / max(len(reference), 1):.0%})",
        f"- Solo con reglas descartadas: {len(discarded)}",
        f"- Sin ninguna regla: {len(missing)}",
        f"- Reglas del código que aplican y no están en el catálogo: {len(extra)}\n",
        "> El catálogo lo generó un modelo a partir del .fmt; un RN sin regla puede ser un error del documento.\n",
        "## Solo descartadas (revisar en el Gate 1)\n",
        "| RN | Descripción del documento | Reglas | Motivo |\n|---|---|---|---|",
    ]
    for number in discarded:
        ids = ", ".join(r["id"] for r in by_number[number])
        reasons = "; ".join(dict.fromkeys(str(r.get("motivo")) for r in by_number[number]))
        lines.append(f"| RN-{number:03d} | {reference[number]} | {ids} | {reasons} |")
    lines += ["\n## Sin ninguna regla\n", "| RN | Descripción del documento |\n|---|---|"]
    lines += [f"| RN-{number:03d} | {reference[number]} |" for number in missing]
    lines += ["\n## Reglas del código que el catálogo no lista\n", "| Regla | Descripción |\n|---|---|"]
    lines += [f"| {r['id']} | {r['descripcion']} |" for r in extra]
    return "\n".join(lines) + "\n"


def run_recall(params: RunParams) -> Path:
    """Ejecuta la comparación y escribe recall.md en la carpeta de la corrida."""
    rules = json.loads((params.run_dir / "rules.json").read_text(encoding="utf-8"))
    if params.perfil == PERFIL_FUNCIONALIDADES:
        report = build_catalog_report(catalog_rule_descriptions(params.run_dir / "sources"), rules)
    else:
        report = build_report(read_reference_rules(params.reference_pkb_path), factory_rule_numbers(rules))
    target = params.run_dir / "recall.md"
    target.write_text(report, encoding="utf-8")
    return target
