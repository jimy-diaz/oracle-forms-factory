"""Mide cuánta lógica tiene cada procedimiento de un .pkb, sin comentarios ni líneas vacías.

Por procedimiento cuenta: líneas de código, sentencias SQL (SELECT, INSERT, UPDATE, DELETE, MERGE), decisiones (IF,
ELSIF, CASE, WHEN de excepción, LOOP) y llamadas a otros paquetes. Marca como "vacío" el que solo tiene NULL, RETURN o
una asignación, y como "PENDIENTE" el que contiene un comentario `-- PENDIENTE`.

Uso: python tools/medir_logica.py runs/<corrida>/output/<PAQUETE>.pkb [cantidad_a_listar]
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.plsql_facts import mask_code  # noqa: E402
from factory.plsql_scan import find_definitions  # noqa: E402

SQL_RE = re.compile(r"\b(SELECT|INSERT|UPDATE|DELETE|MERGE)\b", re.IGNORECASE)
# No cuenta los cierres (END IF, END LOOP, END CASE) ni WHEN de MERGE.
DECISION_RE = re.compile(r"(?<!END )\b(IF|ELSIF|CASE|LOOP)\b|\bWHEN\b(?!\s+(?:MATCHED|NOT\s+MATCHED))", re.IGNORECASE)
CALL_RE = re.compile(r"\b(?:ADMSISA\.)?([A-Z][A-Z0-9_]*)\.(PRC|FUN|PR|FU)_?\w*\s*\(", re.IGNORECASE)
TRIVIAL_RE = re.compile(r"^(NULL|RETURN[^;]*|[\w.]+\s*:=\s*[^;]+);$", re.IGNORECASE)


def measure(text: str) -> list[dict]:
    """Métricas de cada procedimiento o función del cuerpo."""
    _, masked = mask_code(text)
    rows = []
    for definition in find_definitions(masked):
        end = definition.end if definition.end != -1 else len(masked)
        block = masked[definition.start:end]
        original = text[definition.span_start:end]
        body = block.split("BEGIN", 1)[1] if "BEGIN" in block.upper() else ""
        lines = [line.strip() for line in block.splitlines() if line.strip()]
        statements = [s.strip() for s in re.split(r";", body) if s.strip() and not re.match(r"^END\b", s.strip(), re.IGNORECASE)]
        rows.append({
            "nombre": definition.name,
            "lineas": len(lines),
            "sql": len(SQL_RE.findall(block)),
            "decisiones": len(DECISION_RE.findall(body)),
            "llamadas_externas": sorted({m.group(1).upper() for m in CALL_RE.finditer(block)} - {"P_CTX", "P_ENTRADA", "P_RES"}),
            "vacio": not SQL_RE.search(block) and not DECISION_RE.search(body)
            and len(statements) <= 1 and all(TRIVIAL_RE.match(s + ";") for s in statements),
            "pendiente": "-- PENDIENTE" in original.upper(),
        })
    return rows


def main() -> None:
    """Imprime el resumen y los procedimientos con más lógica."""
    path = Path(sys.argv[1])
    top = int(sys.argv[2]) if len(sys.argv) > 2 else 12
    rows = measure(path.read_text(encoding="utf-8", errors="replace"))
    print(f"== {path.name}: {len(rows)} procedimientos, {sum(r['lineas'] for r in rows)} líneas de código, "
          f"{sum(r['sql'] for r in rows)} sentencias SQL, {sum(r['decisiones'] for r in rows)} decisiones")
    print(f"   vacíos (solo NULL/RETURN/una asignación): {sum(r['vacio'] for r in rows)}; con -- PENDIENTE: {sum(r['pendiente'] for r in rows)}")
    print(f"   sin SQL ni decisiones: {sum(1 for r in rows if not r['sql'] and not r['decisiones'])}")
    print("   Con más lógica (decisiones + 2 x SQL):")
    for row in sorted(rows, key=lambda r: -(r["decisiones"] + 2 * r["sql"]))[:top]:
        calls = f" llama a {', '.join(row['llamadas_externas'])}" if row["llamadas_externas"] else ""
        print(f"   - {row['nombre']}: {row['lineas']} líneas, {row['sql']} SQL, {row['decisiones']} decisiones{calls}")
    empty = [r["nombre"] for r in rows if r["vacio"]]
    if empty:
        print(f"   Vacíos: {', '.join(empty[:20])}{' ...' if len(empty) > 20 else ''}")


if __name__ == "__main__":
    main()
