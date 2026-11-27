"""Fase classify por lotes (perfil funcionalidades con catálogos grandes): varios clasificadores en paralelo.

El tiempo de un clasificador crece más que proporcionalmente con el número de reglas (74 reglas: 141 s; 175: 331 s;
417: 1681 s), sobre todo por lo que tiene que escribir. Cada lote lee el catálogo crudo completo, para ver duplicados,
reemplazos y contradicciones entre reglas, pero solo escribe la clasificación de sus propias reglas. El código une
los lotes y resuelve de forma determinista lo que es global: `orden` y colisiones de `rn_propuesto`.
"""
import json
import math
import re
from collections.abc import Callable
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from factory.agent_runner import AgentCall, AgentError, run_with_validation
from factory.config import FACTORY_ROOT, MAX_PARALELO, PERFIL_FUNCIONALIDADES, RunParams
from factory.rules_schema import (
    CAMPOS_CLASIFICADOS, delta_errors, load_json_list, merge_classification, validate_classification, validate_rules,
)
from factory.step_cache import StepCache, digest_of

BATCH_PROMPT = FACTORY_ROOT / "agents" / "classify_lote.md"
BATCH_THRESHOLD = 120
BATCH_SIZE = 80
NEW_TAG_RE = re.compile(r"^RN-NEW-L\d+-\d+$")
REPLACES_RE = re.compile(r"REEMPLAZA\s+([A-Z]+-[A-Z0-9-]*\d)")
WARNINGS_FILE = "classification_avisos.md"


def should_batch(params: RunParams, raw: list[dict]) -> bool:
    """True si el catálogo es de funcionalidades y tan grande que conviene clasificarlo por lotes."""
    return params.perfil == PERFIL_FUNCIONALIDADES and len(raw) > BATCH_THRESHOLD


def split_batches(raw: list[dict]) -> list[list[str]]:
    """Ids por lote, en el orden del catálogo crudo.

    Las reglas consecutivas de un mismo grupo de extracción (prefijo del id, p.ej. 'R-G2-') se mantienen juntas; un grupo
    mayor que BATCH_SIZE se parte en trozos parejos, y los grupos pequeños se agrupan hasta llenar un lote.
    """
    groups: list[list[str]] = []
    previous = None
    for rule in raw:
        key = re.sub(r"\d+$", "", rule["id"])
        if key != previous:
            groups.append([])
            previous = key
        groups[-1].append(rule["id"])
    batches: list[list[str]] = []
    for piece in (part for group in groups for part in _even_pieces(group)):
        if batches and len(batches[-1]) + len(piece) <= BATCH_SIZE:
            batches[-1] += piece
        else:
            batches.append(list(piece))
    return batches


def _even_pieces(ids: list[str]) -> list[list[str]]:
    """Parte una lista en trozos de tamaño parejo y no mayor que BATCH_SIZE."""
    count = math.ceil(len(ids) / BATCH_SIZE)
    size = math.ceil(len(ids) / count)
    return [ids[start : start + size] for start in range(0, len(ids), size)]


def batch_output(params: RunParams, number: int) -> Path:
    """Archivo con la clasificación del lote número 'number' (base 1)."""
    return params.run_dir / f"classification_lote_{number}.json"


def _batch_prompt(context: str, number: int, total: int, ids: list[str], output: Path) -> str:
    """Instrucción del lote: contexto común, ids propios y archivo de salida."""
    return (
        f"{context}"
        f"Eres el lote {number} de {total}. Lee antes el complemento de lotes: {BATCH_PROMPT}\n"
        f"Clasifica SOLO estas {len(ids)} reglas (el resto lo clasifican otros lotes): {', '.join(ids)}.\n"
        f"Escribe SOLO los campos nuevos de esas reglas (ver tu formato de salida) en {output}."
    )


def _batch_errors(params: RunParams, raw: list[dict], number: int, ids: list[str], output: Path) -> list[str]:
    """Errores de la salida de un lote: ids exactos, campos completos, coherencia, orden entero y etiquetas nuevas del lote."""
    try:
        delta = load_json_list(output)
    except ValueError as error:
        return [str(error)]
    own = [rule for rule in raw if rule["id"] in set(ids)]
    errors = delta_errors(own, delta)
    if errors:
        return errors
    rules = merge_classification(own, delta)
    errors = validate_rules(rules, CAMPOS_CLASIFICADOS, params.alcance) + validate_classification(rules)
    errors += [f"{rule['id']}: orden debe ser un entero" for rule in rules if not isinstance(rule["orden"], int) or isinstance(rule["orden"], bool)]
    prefix = f"RN-NEW-L{number}-"
    errors += [
        f"{rule['id']}: no tiene doc_rn; su rn_propuesto debe ser {prefix}NN (por ejemplo {prefix}01), no '{rule['rn_propuesto']}'"
        for rule in rules
        if rule["aplica_a_paquete"] and not rule.get("doc_rn") and not str(rule["rn_propuesto"]).startswith(prefix)
    ]
    return errors


def _run_batch(
    params: RunParams, raw: list[dict], context: str, number: int, total: int, ids: list[str], digest: str, cache: StepCache,
) -> None:
    """Corre el clasificador de un lote y, si su salida es válida, la anota en la caché."""
    output = batch_output(params, number)
    output.unlink(missing_ok=True)
    call = AgentCall(
        "factory-classify", _batch_prompt(context, number, total, ids, output),
        params.run_dir / "logs" / f"classify_l{number}.log", output,
    )
    run_with_validation(call, lambda: _batch_errors(params, raw, number, ids, output))
    cache.record(f"classify_l{number}", digest)


def run_classify_batches(params: RunParams, raw: list[dict], context: str, inputs: list[Path], delta_path: Path) -> list[str]:
    """Clasifica por lotes en paralelo (con caché por lote) y escribe la unión en delta_path.

    Args:
        params: parámetros de la corrida.
        raw: reglas crudas (rules_raw.json).
        context: parte común del prompt (alcance, perfil, archivos a leer, requerimiento).
        inputs: archivos que determinan el resultado (prompts, reglas crudas, documentación).
        delta_path: classification.json.
    Returns:
        Avisos para la persona aprobadora (reemplazos que no quedaron aplicados).
    Raises:
        AgentError: si algún lote no cumple el esquema tras los reintentos.
    """
    batches = split_batches(raw)
    cache = StepCache(params.run_dir / ".cache.json", enabled=not params.forzar)
    digests = {n: digest_of(*inputs, BATCH_PROMPT, ",".join(ids)) for n, ids in enumerate(batches, start=1)}
    pending = [n for n in digests if not cache.is_fresh(f"classify_l{n}", digests[n], [batch_output(params, n)])]
    tasks = {n: lambda n=n: _run_batch(params, raw, context, n, len(batches), batches[n - 1], digests[n], cache) for n in pending}
    _run_parallel(tasks)
    return _reduce(params, raw, batches, delta_path)


def _run_parallel(tasks: dict[int, Callable[[], None]]) -> None:
    """Ejecuta los lotes en paralelo, espera a todos y relanza un resumen de los que fallaron."""
    with ThreadPoolExecutor(max_workers=MAX_PARALELO) as pool:
        futures = {number: pool.submit(task) for number, task in tasks.items()}
    failed = {number: future.exception() for number, future in futures.items() if future.exception()}
    if failed:
        first = min(failed)
        raise AgentError(f"{len(failed)} lote(s) de clasificación fallaron; el primero, L{first}: {failed[first]}")


def _reduce(params: RunParams, raw: list[dict], batches: list[list[str]], delta_path: Path) -> list[str]:
    """Une los lotes, resuelve `rn_propuesto` y `orden` globales y escribe classification.json."""
    deltas: dict[str, tuple[int, dict]] = {}
    for number in range(1, len(batches) + 1):
        for item in load_json_list(batch_output(params, number)):
            deltas[item["id"]] = (number, dict(item))
    merged = [deltas[rule["id"]] for rule in raw]
    _renumber_new_tags(merged)
    _suffix_collisions(merged)
    _assign_order(merged)
    delta_path.write_text(json.dumps([item for _, item in merged], indent=2, ensure_ascii=False), encoding="utf-8")
    return _replacement_warnings(raw, {item["id"]: item for _, item in merged})


def _renumber_new_tags(merged: list[tuple[int, dict]]) -> None:
    """Las reglas nuevas llegan como RN-NEW-L<lote>-NN; se renumeran en secuencia global RN-NEW-01, RN-NEW-02..."""
    counter = 0
    for _, item in merged:
        if item["aplica_a_paquete"] and NEW_TAG_RE.match(str(item["rn_propuesto"])):
            counter += 1
            item["rn_propuesto"] = f"RN-NEW-{counter:02d}"


def _suffix_collisions(merged: list[tuple[int, dict]]) -> None:
    """Si el mismo rn_propuesto llegó de lotes distintos, cada regla recibe un sufijo -A, -B... en el orden del catálogo."""
    owners: dict[str, list[dict]] = {}
    for _, item in merged:
        if item["aplica_a_paquete"]:
            owners.setdefault(str(item["rn_propuesto"]), []).append(item)
    for tag, items in owners.items():
        if len(items) > 1:
            for letter, item in zip("ABCDEFGHIJKLMNOPQRSTUVWXYZ", items, strict=False):
                item["rn_propuesto"] = f"{tag}-{letter}"


def _assign_order(merged: list[tuple[int, dict]]) -> None:
    """orden global: reglas que aplican por (lote, orden del lote), luego las que no aplican, en el mismo criterio."""
    ranked = sorted(merged, key=lambda pair: (not pair[1]["aplica_a_paquete"], pair[0], pair[1]["orden"]))
    for position, (_, item) in enumerate(ranked, start=1):
        item["orden"] = position


def _replacement_warnings(raw: list[dict], delta: dict[str, dict]) -> list[str]:
    """Reglas que dicen REEMPLAZA <id> cuya regla reemplazada sigue aplicando (puede ser un reemplazo parcial)."""
    warnings = []
    for rule in raw:
        for replaced in REPLACES_RE.findall(str(rule.get("descripcion", ""))):
            if replaced in delta and delta[replaced]["aplica_a_paquete"] and delta.get(rule["id"], {}).get("aplica_a_paquete"):
                warnings.append(f"{rule['id']} dice REEMPLAZA {replaced}, pero {replaced} sigue aplicando: confirma si el reemplazo es parcial")
    return warnings
