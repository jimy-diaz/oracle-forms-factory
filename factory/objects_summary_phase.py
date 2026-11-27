"""Fase objetos_resumen: un agente explica en lenguaje de negocio qué hacen los triggers y rutinas analizados.

Es la etapa B de objetos_bd. Los hechos ya están extraídos; el agente solo redacta la descripción y propone reglas
implícitas, y cada afirmación se valida contra los hechos (tablas y líneas reales). Las reglas propuestas no entran
solas al catálogo: la persona aprobadora decide en el Gate 1.
"""
import json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from factory.agent_runner import AgentCall, AgentError, run_with_validation
from factory.config import DB_REPO_ROOT, FACTORY_ROOT, MAX_PARALELO, RunParams
from factory.db_sources import DbSources
from factory.objects_detail_doc import numbered_rules
from factory.objects_phase import OBJECTS_FILE, write_objects_docs
from factory.objects_query import label
from factory.objects_schema import load_summary_list, validate_summary
from factory.step_cache import StepCache, digest_of

SUMMARY_FILE = "objetos_bd_resumen.json"
PROPOSALS_FILE = "objetos_bd_reglas_propuestas.json"
EXCERPTS_DIR = "objetos_bd_codigo"
AGENT = "factory-objects"
AGENT_PROMPT = FACTORY_ROOT / "agents" / "objects.md"
BATCH_SIZE = 6


def run_objetos_resumen(params: RunParams) -> Path:
    """Genera el resumen funcional de los objetos de objetos_bd.json y vuelve a escribir OBJETOS_BD.md con él.

    Args:
        params: parámetros de la corrida.
    Returns:
        Ruta de objetos_bd_resumen.json.
    Raises:
        FileNotFoundError: si aún no se ejecutó la fase objetos_bd.
        AgentError: si algún lote no cumple la validación tras los reintentos.
    """
    path = params.run_dir / OBJECTS_FILE
    if not path.exists():
        raise FileNotFoundError(f"Falta {OBJECTS_FILE}; ejecuta antes --fase objetos_bd")
    data = json.loads(path.read_text(encoding="utf-8"))
    sources = DbSources.from_run(DB_REPO_ROOT, params.run_dir)
    batches = list(_batches(select_objects(data)))
    for number, keys in enumerate(batches, start=1):
        _write_batch(params, data, sources, number, keys)
    _run_batches(params, data, batches)
    summaries = _merge(params, batches)
    (params.run_dir / PROPOSALS_FILE).write_text(json.dumps(_proposals(data, summaries), indent=1, ensure_ascii=False), encoding="utf-8")
    write_objects_docs(params.run_dir, data, summaries)
    return params.run_dir / SUMMARY_FILE


def select_objects(data: dict) -> list[str]:
    """Objetos a explicar: todos los triggers analizados y las rutinas que invoca directamente la forma o el diseño."""
    keys = [k for k, r in data["objetos"].items() if r["tipo"] == "trigger" or (r["nivel"] == 0 and r.get("solicitada", True))]
    return sorted(keys, key=lambda k: (data["objetos"][k]["tipo"] != "trigger", data["objetos"][k].get("tabla") or "", k))


def _batches(keys: list[str]) -> list[list[str]]:
    """Divide la lista en lotes de BATCH_SIZE objetos."""
    return [keys[start : start + BATCH_SIZE] for start in range(0, len(keys), BATCH_SIZE)]


def _output(params: RunParams, number: int) -> Path:
    """Archivo JSON que escribe el agente para un lote."""
    return params.run_dir / EXCERPTS_DIR / f"resumen_b{number}.json"


def _brief(params: RunParams, number: int) -> Path:
    """Brief de un lote."""
    return params.briefs_dir / f"objetos_b{number}_brief.md"


def _excerpt_path(params: RunParams, key: str) -> Path:
    """Archivo con el código de un objeto."""
    safe = key.replace(":", "__").replace(".", "_").replace("#", "_")
    return params.run_dir / EXCERPTS_DIR / f"{safe}.sql"


def _write_batch(params: RunParams, data: dict, sources: DbSources, number: int, keys: list[str]) -> None:
    """Escribe el código de cada objeto del lote y el brief con sus hechos."""
    lines = [
        f"# Brief de objetos de base de datos: lote {number}\n",
        f"Explica cada objeto según tu prompt. Escribe el resultado en {_output(params, number)}.\n",
    ]
    for key in keys:
        record = data["objetos"][key]
        excerpt = _excerpt_path(params, key)
        excerpt.parent.mkdir(parents=True, exist_ok=True)
        excerpt.write_text(_numbered_code(record, sources), encoding="utf-8")
        lines += _object_facts(key, record, excerpt)
    path = _brief(params, number)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def _numbered_code(record: dict, sources: DbSources) -> str:
    """Código del objeto con el número de línea del archivo original al inicio de cada línea."""
    source = _source_text(record, sources)
    all_lines = source.splitlines()
    first = 1 if record["tipo"] == "trigger" else record["fuente"]["linea_inicio"]
    last = record["fuente"]["linea_fin"]
    body = [f"{number:>6}| {all_lines[number - 1]}" for number in range(first, min(last, len(all_lines)) + 1)]
    return "\n".join([f"-- {record['fuente']['archivo']}, líneas {first}-{last}", *body]) + "\n"


def _source_text(record: dict, sources: DbSources) -> str:
    """Texto del archivo fuente que contiene al objeto."""
    if record["tipo"] == "trigger":
        source = sources.trigger_source(record["nombre"])
    elif record["paquete"]:
        source = sources.package_body(record["paquete"])
    else:
        source = sources.routine_source(record["nombre"])
    return source.text if source else ""


def _object_facts(key: str, record: dict, excerpt: Path) -> list[str]:
    """Hechos de un objeto en formato de lista para el brief."""
    writes = sorted({f"{op['operacion']} {op['tabla']}" for op in record["escrituras"]})
    reads = sorted({op["tabla"] for op in record["lecturas"]})
    lines = [
        f"## {key}\n",
        f"- Código (con números de línea): {excerpt}",
        f"- Líneas del objeto: L{record['fuente']['linea_inicio']}-L{record['fuente']['linea_fin']}",
        f"- Escribe: {', '.join(writes) or '-'}",
        f"- Lee: {', '.join(reads) or '-'}",
        f"- Transacciones: {', '.join(sorted({t['tipo'] for t in record['transacciones']})) or '-'}",
        f"- Errores que lanza: {'; '.join(str(e['codigo']) + ' ' + e['mensaje'][:60] for e in record['errores']) or '-'}",
    ]
    if record["tipo"] == "trigger":
        lines += [
            f"- Trigger de {record['tabla']}: {record['momento']} {', '.join(record['eventos'])}"
            f"{' por fila' if record['por_fila'] else ''}; WHEN: {record['cuando'] or '-'}",
            f"- Columnas que sobrescribe: {', '.join(record['columnas_nuevas_asignadas']) or '-'}",
        ]
    else:
        lines.append(f"- Llama a: {', '.join(sorted({c['destino'] for c in record['llamadas']})) or '-'}")
    return [*lines, ""]


def _run_batches(params: RunParams, data: dict, batches: list[list[str]]) -> None:
    """Corre el agente por lote, en paralelo y con caché; falla si algún lote no queda válido."""
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    pending = [
        (number, keys) for number, keys in enumerate(batches, start=1)
        if not cache.is_fresh(f"objetos_resumen_b{number}", _digest(params, number, keys), [_output(params, number)])
    ]
    with ThreadPoolExecutor(max_workers=MAX_PARALELO) as pool:
        futures = {number: pool.submit(_run_batch, params, data, number, keys) for number, keys in pending}
    failed = {number: future.exception() for number, future in futures.items() if future.exception()}
    for number, keys in pending:
        if number not in failed:
            cache.record(f"objetos_resumen_b{number}", _digest(params, number, keys))
    if failed:
        first = min(failed)
        raise AgentError(f"{len(failed)} lote(s) fallaron; el primero, lote {first}: {failed[first]}")


def _digest(params: RunParams, number: int, keys: list[str]) -> str:
    """Huella de un lote: prompt del agente, brief y código de sus objetos."""
    return digest_of(AGENT_PROMPT, _brief(params, number), *[_excerpt_path(params, key) for key in keys])


def _run_batch(params: RunParams, data: dict, number: int, keys: list[str]) -> None:
    """Corre el agente de un lote y valida su salida contra los hechos."""
    output = _output(params, number)
    output.unlink(missing_ok=True)

    def validate() -> list[str]:
        try:
            items = load_summary_list(output)
        except ValueError as error:
            return [str(error)]
        return validate_summary(items, keys, data["objetos"])

    prompt = f"Lee COMPLETO el brief {_brief(params, number)} y los archivos de código que cita. Escribe el resultado en {output}."
    run_with_validation(AgentCall(AGENT, prompt, params.run_dir / "logs" / f"objetos_resumen_b{number}.log", output), validate)


def _merge(params: RunParams, batches: list[list[str]]) -> dict[str, dict]:
    """Une las salidas de los lotes en objetos_bd_resumen.json (objeto → resumen)."""
    merged: dict[str, dict] = {}
    for number in range(1, len(batches) + 1):
        for item in load_summary_list(_output(params, number)):
            merged[item["objeto"]] = {k: v for k, v in item.items() if k != "objeto"}
    (params.run_dir / SUMMARY_FILE).write_text(json.dumps(merged, indent=1, ensure_ascii=False), encoding="utf-8")
    return merged


def _proposals(data: dict, summaries: dict[str, dict]) -> list[dict]:
    """Reglas implícitas propuestas por el agente, con id propio y procedencia; la persona decide cuáles pasan al catálogo."""
    return [
        {"id": item["id"], "objeto": label(item["key"]), "archivo": data["objetos"][item["key"]]["fuente"]["archivo"], **item["rule"]}
        for item in numbered_rules(summaries)
    ]
