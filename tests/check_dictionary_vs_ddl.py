"""Compara las columnas de un diccionario (db_dictionary.json o diccionario_resultados*.json) con los DDL del repositorio de la base.

Uso:
    python tests/check_dictionary_vs_ddl.py <corrida> [--archivo diccionario_resultados_extra.json]

Sirve para detectar erratas al copiar a mano los resultados del MCP y para medir cuánto se ha alejado la base del
repositorio. Cada diferencia se clasifica: `errata probable` (el nombre difiere en un carácter de una columna del DDL, o
cambia la marca NOT NULL de una columna que sí coincide) o `diferencia real` (columna que solo está de un lado).
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from factory.config import DB_REPO_ROOT  # noqa: E402

COLUMN_LINE_RE = re.compile(r"^\s{2}([A-Z][A-Z0-9_$#]*)\s+(?:\"?[A-Z]+\"?[\w(),. ]*?)(\s+NOT NULL)?,?\s*$", re.IGNORECASE)
CREATE_RE = re.compile(r"CREATE\s+(?:GLOBAL\s+TEMPORARY\s+)?TABLE\s+(?:\w+\.)?(\w+)", re.IGNORECASE)
SKIP_PREFIXES = ("CONSTRAINT", "PRIMARY", "FOREIGN", "UNIQUE", "CHECK")


def ddl_columns(path: Path) -> dict[str, bool] | None:
    """Columnas (nombre -> es NOT NULL) del CREATE TABLE de un archivo DDL; None si no hay CREATE TABLE."""
    text = path.read_text(encoding="utf-8", errors="replace")
    match = CREATE_RE.search(text)
    if not match:
        return None
    body = text[match.end():].split("\n")
    columns: dict[str, bool] = {}
    started = False
    for line in body:
        if not started:
            started = line.strip() == "("
            continue
        if line.startswith(")") or line.strip().upper().startswith(("TABLESPACE", "PCTUSED", "LOGGING")):
            break
        found = COLUMN_LINE_RE.match(line)
        if found and not found.group(1).upper().startswith(SKIP_PREFIXES):
            columns[found.group(1).upper()] = bool(found.group(2))
    return columns


def dictionary_tables(path: Path) -> dict[str, dict[str, bool]]:
    """Tablas y columnas de un archivo de diccionario o de resultados crudos del MCP."""
    data = json.loads(path.read_text(encoding="utf-8"))
    if "tablas" in data:
        raw = data["tablas"]
    else:
        raw = {row["TABLE_NAME"]: row["COLS"] for row in data.get("columnas", [])}
    return {table: {item.rstrip("!"): item.endswith("!") for item in cols.split(",")} for table, cols in raw.items()}


def classify(table: str, dictionary: dict[str, bool], ddl: dict[str, bool]) -> list[str]:
    """Diferencias de una tabla, cada una marcada como errata probable o diferencia real."""
    findings: list[str] = []
    only_dictionary, only_ddl = sorted(set(dictionary) - set(ddl)), sorted(set(ddl) - set(dictionary))
    for name in only_dictionary:
        near = difflib.get_close_matches(name, only_ddl, n=1, cutoff=0.85)
        kind = f"errata probable (¿{near[0]}?)" if near else "diferencia real (solo en la base)"
        findings.append(f"{table}.{name}: {kind}")
    for name in only_ddl:
        if not difflib.get_close_matches(name, only_dictionary, n=1, cutoff=0.85):
            findings.append(f"{table}.{name}: diferencia real (solo en el DDL del repositorio)")
    findings += [f"{table}.{name}: aviso, NOT NULL distinto (puede ser clave primaria declarada aparte)" for name in sorted(set(dictionary) & set(ddl)) if dictionary[name] != ddl[name]]
    return findings


def main(argv: list[str]) -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description="Compara un diccionario con los DDL del repositorio")
    parser.add_argument("corrida", help="Carpeta de la corrida bajo runs/ o ruta completa")
    parser.add_argument("--archivo", default="db_dictionary.json")
    args = parser.parse_args(argv)
    run = Path(args.corrida) if Path(args.corrida).is_dir() else ROOT / "runs" / args.corrida
    tables = dictionary_tables(run / args.archivo)
    ddl_dir = DB_REPO_ROOT / "Tablas"
    compared, missing, findings = 0, [], []
    for table, columns in sorted(tables.items()):
        path = ddl_dir / f"{table}.sql"
        ddl = ddl_columns(path) if path.exists() else None
        if not ddl:
            missing.append(table)
            continue
        compared += 1
        findings += classify(table, columns, ddl)
    typos = [item for item in findings if "errata" in item]
    notices = [item for item in findings if ": aviso" in item]
    real = [item for item in findings if item not in typos and item not in notices]
    print(f"Tablas en el diccionario: {len(tables)}. Comparadas con DDL: {compared}. Sin DDL legible: {len(missing)}.")
    print(f"Diferencias: {len(findings)} (erratas probables: {len(typos)}, diferencias reales: {len(real)}, avisos de NOT NULL: {len(notices)})")
    for item in findings[:60]:
        print(f"  {item}")
    if missing:
        print(f"Sin DDL: {', '.join(missing[:20])}{' ...' if len(missing) > 20 else ''}")
    return 1 if typos else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
