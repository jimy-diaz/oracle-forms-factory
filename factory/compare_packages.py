"""Compara el paquete generado con uno existente: API, tablas, dependencias, códigos y reglas."""
import re
from dataclasses import dataclass
from pathlib import Path

from factory.plsql_scan import find_definitions, rn_tags

WRITE_PATTERNS = (
    re.compile(r"(?i)\bINSERT\s+INTO\s+([A-Z][A-Z0-9_$.]*)"),
    re.compile(r"(?i)\bUPDATE\s+([A-Z][A-Z0-9_$.]*)\s+(?:[A-Z]\w*\s+)?SET\b"),
    re.compile(r"(?i)\bDELETE\s+(?:FROM\s+)?([A-Z][A-Z0-9_$.]*)"),
)
READ_PATTERN = re.compile(r"(?i)\b(?:FROM|JOIN)\s+([A-Z][A-Z0-9_$.]*)")
EXTERNAL_CALL_RE = re.compile(r"\b([A-Z][A-Z0-9_]*)\.([A-Z][A-Z0-9_]*)\s*\(")
CODE_CONSTANT_RE = re.compile(r"(?i)\b(C_[A-Z0-9_]+)\s+CONSTANT\s+PLS_INTEGER\s*:=\s*(\d+)")
NOT_TABLES = frozenset({"DUAL", "TABLE", "SET", "SELECT", "THE", "LOOP"})
NOT_PACKAGES = frozenset({"SQL", "P_CTX", "P_ENTRADA", "P_RES", "P_RESULTADO", "V_CTX", "R", "F"})


@dataclass(frozen=True)
class PackageProfile:
    """Perfil estructural de un paquete (especificación + cuerpo)."""

    procedures: set[str]
    public_procedures: set[str]
    writes: set[str]
    reads: set[str]
    external_calls: set[str]
    codes: dict[str, int]
    rules: set[str]
    commits: int
    lines: int


def code_only(text: str) -> str:
    """Quita comentarios y literales para analizar solo el código."""
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.DOTALL)
    text = re.sub(r"--[^\n]*", "", text)
    return re.sub(r"'(?:[^']|'')*'", "''", text)


def build_profile(spec_path: Path, body_path: Path) -> PackageProfile:
    """Construye el perfil de un paquete a partir de sus dos archivos."""
    spec = spec_path.read_text(encoding="utf-8", errors="replace")
    body = body_path.read_text(encoding="utf-8", errors="replace")
    code = code_only(body).upper()
    return PackageProfile(
        procedures={d.name for d in find_definitions(body)},
        public_procedures={d.name for d in find_definitions(spec)},
        writes={name.upper() for pattern in WRITE_PATTERNS for name in pattern.findall(code)} - NOT_TABLES,
        reads={name.upper() for name in READ_PATTERN.findall(code)} - NOT_TABLES,
        external_calls={f"{p}.{m}" for p, m in EXTERNAL_CALL_RE.findall(code) if p not in NOT_PACKAGES},
        codes={name.upper(): int(value) for name, value in CODE_CONSTANT_RE.findall(code_only(spec))},
        rules=rn_tags(body),
        commits=len(re.findall(r"(?i)\bCOMMIT\s*;", code)),
        lines=body.count("\n"),
    )


def _diff(title: str, generated: set[str], existing: set[str]) -> list[str]:
    """Sección markdown con coincidencias y diferencias entre dos conjuntos."""
    lines = [f"## {title}\n", f"- En ambos: {len(generated & existing)}"]
    lines.append(f"- Solo generado ({len(generated - existing)}): {', '.join(sorted(generated - existing)) or '-'}")
    lines.append(f"- Solo existente ({len(existing - generated)}): {', '.join(sorted(existing - generated)) or '-'}\n")
    return lines


def render_comparison(generated: PackageProfile, existing: PackageProfile) -> str:
    """Reporte markdown de la comparación."""
    lines = [
        "# Comparación: paquete generado vs existente\n",
        "| Métrica | Generado | Existente |", "|---|---|---|",
        f"| Líneas del cuerpo | {generated.lines} | {existing.lines} |",
        f"| Procedimientos | {len(generated.procedures)} | {len(existing.procedures)} |",
        f"| Públicos | {len(generated.public_procedures)} | {len(existing.public_procedures)} |",
        f"| Códigos de resultado | {len(generated.codes)} | {len(existing.codes)} |",
        f"| COMMIT | {generated.commits} | {existing.commits} |", "",
    ]
    lines += _diff("Operaciones públicas", generated.public_procedures, existing.public_procedures)
    lines += _diff("Tablas que escribe", generated.writes, existing.writes)
    lines += _diff("Tablas que lee", generated.reads, existing.reads)
    lines += _diff("Llamadas a otros paquetes", generated.external_calls, existing.external_calls)
    lines += _diff("Etiquetas de reglas", generated.rules, existing.rules)
    lines += _diff("Números de código de resultado", {str(v) for v in generated.codes.values()},
                   {str(v) for v in existing.codes.values()})
    return "\n".join(lines) + "\n"


def run_comparison(gen_spec: Path, gen_body: Path, ref_spec: Path, ref_body: Path, target: Path) -> Path:
    """Compara dos paquetes y escribe el reporte en 'target'."""
    report = render_comparison(build_profile(gen_spec, gen_body), build_profile(ref_spec, ref_body))
    target.write_text(report, encoding="utf-8")
    return target
