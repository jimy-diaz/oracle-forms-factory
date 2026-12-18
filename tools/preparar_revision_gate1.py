"""Prepara la revisión del Gate 1 de una corrida: reúne hallazgos objetivos de rules.json.

No aprueba nada ni modifica rules.json. Escribe PREPARACION_GATE1.md en la corrida.
Uso: python -X utf8 tools/preparar_revision_gate1.py --run runs/<FORMA>__<PAQUETE>
"""
import argparse
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ESTADOS = ("'03'", "'04'", "'05'", "'06'", "'09'")
MOTIVO_DEBIL = 40
PALABRAS_HALLAZGO = ("hallazgo", "decisión pendiente", "decision pendiente", "pendiente de la persona", "defecto")


def cargar_reglas(run: Path) -> list[dict]:
    """Lee rules.json de la corrida y devuelve la lista de reglas."""
    return json.loads((run / "rules.json").read_text(encoding="utf-8"))


def texto_regla(regla: dict) -> str:
    """Concatena los campos de texto de una regla para buscar patrones."""
    campos = ("descripcion", "condicion", "mensaje", "motivo", "regla_api")
    return " ".join(str(regla.get(c) or "") for c in campos)


def descartes_debiles(reglas: list[dict]) -> list[str]:
    """Descartes con motivo corto o que citan una regla inexistente o que no aplica."""
    por_id = {r["id"]: r for r in reglas}
    salida = []
    for regla in reglas:
        if regla.get("modo_aplicacion") != "descartada":
            continue
        motivo = regla.get("motivo") or ""
        citadas = re.findall(r"R-[A-Z0-9]+-\d+", motivo)
        if len(motivo) < MOTIVO_DEBIL:
            salida.append(f"{regla['id']}: motivo corto ({motivo!r})")
        for cita in citadas:
            destino = por_id.get(cita)
            if destino is None:
                salida.append(f"{regla['id']}: cita {cita}, que no existe")
            elif not destino.get("aplica_a_paquete"):
                salida.append(f"{regla['id']}: cita {cita}, que tampoco aplica")
    return salida


def estados_usados(reglas: list[dict]) -> dict[str, list[str]]:
    """Códigos de estado entre comillas que aparecen en las reglas que aplican."""
    usados = defaultdict(list)
    for regla in reglas:
        if not regla.get("aplica_a_paquete"):
            continue
        for estado in ESTADOS:
            if estado in texto_regla(regla):
                usados[estado].append(regla["id"])
    return usados


def tablas_sin_operacion(run: Path, reglas: list[dict]) -> list[str]:
    """Tablas de reglas que aplican y no aparecen en OPERACIONES_BD.md."""
    ruta = run / "OPERACIONES_BD.md"
    if not ruta.exists():
        return ["(falta OPERACIONES_BD.md: ejecuta --fase inventario)"]
    texto = ruta.read_text(encoding="utf-8").upper()
    tablas = {t.upper() for r in reglas if r.get("aplica_a_paquete") for t in r.get("tablas") or []}
    return sorted(t for t in tablas if t not in texto)


def lineas_recall(run: Path) -> list[str]:
    """Primeras líneas de cifras de recall.md."""
    ruta = run / "recall.md"
    if not ruta.exists():
        return ["(falta recall.md: ejecuta --fase recall)"]
    return [l for l in ruta.read_text(encoding="utf-8").splitlines() if l.startswith("- ")][:5]


def ids(reglas: list[dict]) -> str:
    """Lista de ids separados por coma, o 'ninguna'."""
    return ", ".join(r["id"] for r in reglas) or "ninguna"


def duplicados(valores: list) -> list:
    """Valores que se repiten en la lista."""
    return [v for v, n in Counter(valores).items() if v is not None and n > 1]


def armar(run: Path) -> str:
    """Arma el documento de preparación del Gate 1."""
    reglas = cargar_reglas(run)
    aplican = [r for r in reglas if r.get("aplica_a_paquete")]
    descartadas = [r for r in reglas if r.get("modo_aplicacion") == "descartada"]
    baja = [r for r in reglas if r.get("confianza") == "baja"]
    fuera_cat = [r for r in aplican if r.get("en_catalogo_doc") is False]
    hallazgos = [r for r in reglas if any(p in texto_regla(r).lower() for p in PALABRAS_HALLAZGO)]
    ui_aplica = [r for r in aplican if r.get("tipo") == "ui"]
    sin_orden = [r for r in aplican if r.get("orden") is None]
    dup_orden = duplicados([r.get("orden") for r in aplican])
    dup_rn = duplicados([r.get("rn_propuesto") for r in reglas])
    modos = Counter(r.get("modo_aplicacion") for r in reglas)
    estados = estados_usados(reglas)
    diccionario = "sí" if (run / "db_dictionary.json").exists() else "NO (ejecuta --fase diccionario)"
    objetos = "sí" if (run / "OBJETOS_BD.md").exists() else "NO (ejecuta --fase objetos_bd)"
    out = [f"# Preparación de la revisión del Gate 1: {run.name}", "",
           "Generado por `tools/preparar_revision_gate1.py`. No aprueba nada.", "",
           "## Cifras", f"- Reglas: {len(reglas)}; aplican: {len(aplican)}; modos: {dict(modos)}",
           f"- Confianza baja: {len(baja)} ({ids(baja)})",
           f"- Aplican y no están en el catálogo del documento: {len(fuera_cat)}",
           f"- Aplican de tipo `ui`: {ids(ui_aplica)}",
           f"- Aplican sin `orden`: {ids(sin_orden)}; `orden` repetido: {dup_orden or 'ninguno'}",
           f"- `rn_propuesto` repetido: {dup_rn or 'ninguno'}",
           f"- Diccionario de BD: {diccionario}; OBJETOS_BD.md: {objetos}", "", "## Cobertura (recall.md)"]
    out += lineas_recall(run)
    out += ["", "## Hallazgos que la propia fábrica marcó (decidir: replicar o corregir)"]
    out += [f"- {r['id']}: {(r.get('motivo') or r.get('descripcion') or '')[:300]}" for r in hallazgos] or ["- ninguno"]
    out += ["", "## Códigos de estado usados por reglas que aplican"]
    out += [f"- {e}: {', '.join(v)}" for e, v in sorted(estados.items())] or ["- ninguno"]
    out += ["", "## Descartes con motivo débil o cita rota"]
    out += [f"- {d}" for d in descartes_debiles(reglas)] or ["- ninguno"]
    out += ["", "## Tablas de reglas que no aparecen en OPERACIONES_BD.md"]
    out += [f"- {t}" for t in tablas_sin_operacion(run, reglas)] or ["- ninguna"]
    out += ["", "## Reglas de baja confianza (revisar una por una)"]
    out += [f"- {r['id']} ({r.get('modo_aplicacion')}): {(r.get('descripcion') or '')[:200]}" for r in baja] or ["- ninguna"]
    return "\n".join(out) + "\n"


def main() -> None:
    """Punto de entrada: escribe PREPARACION_GATE1.md en la corrida."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run", required=True, type=Path)
    run = parser.parse_args().run
    destino = run / "PREPARACION_GATE1.md"
    destino.write_text(armar(run), encoding="utf-8")
    print(destino)


if __name__ == "__main__":
    main()
