"""Fase titulos: un agente escribe un título corto para cada regla, regla implícita y objeto de base de datos.

Los títulos viven en `reglas_titulos.json` de la corrida, aparte de `rules.json`, para no invalidar el Gate 1. La fase es
incremental: solo pide título a lo que no lo tiene o cuya descripción cambió, y respeta los títulos que la persona
editó a mano. `reglas_titulos.huellas.json` guarda, por elemento, la huella de lo que el agente leyó y el título que
escribió; si el título del archivo ya no coincide con el del agente, se considera editado a mano.
"""
import hashlib
import json
import shutil
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from factory.agent_runner import AgentCall, AgentError, run_with_validation
from factory.config import FACTORY_ROOT, RunParams
from factory.objects_detail_doc import numbered_rules
from factory.objects_phase import OBJECTS_FILE, write_objects_docs
from factory.objects_query import label
from factory.rule_titles import TITLES_FILE, load_overrides, rule_label
from factory.rules_doc import run_rules_doc

AGENT = "factory-titles"
AGENT_PROMPT = FACTORY_ROOT / "agents" / "titles.md"
META_FILE = "reglas_titulos.huellas.json"
BATCH_DIR = "titulos_lotes"
SUMMARY_FILE = "objetos_bd_resumen.json"
# Cada llamada al agente cuesta unos 12 s de arranque más ~0,5 s por título. En corridas chicas el lote ideal reparte el trabajo
# entre todos los hilos en una sola tanda (sin bajar de BATCH_MIN ni subir de BATCH_MAX). En corridas grandes el servicio limita el
# rendimiento total: medido con 417 títulos, 6 y 12 hilos tardan lo mismo (83 a 108 s), por eso PARALELO no pasa de 8.
BATCH_MIN = 20
BATCH_MAX = 40
PARALELO = 8
TITLE_PROMPT_MAX = 90
# El agente apunta a 90; hasta 100 se acepta, porque un reintento cuesta más que diez caracteres de más.
TITLE_MAX = 100
CONDITION_MAX = 300
KINDS = ("regla", "implicita", "objeto")


def collect_items(run_dir: Path) -> list[dict]:
    """Elementos que necesitan título: reglas de `rules.json` y, si existe el resumen de objetos, sus reglas implícitas y objetos.

    Args:
        run_dir: carpeta de la corrida.
    Returns:
        Lista de `{clave, tipo, descripcion, ...}` sin claves repetidas (gana la primera).
    """
    items: list[dict] = []
    rules_path = run_dir / "rules.json"
    for rule in json.loads(rules_path.read_text(encoding="utf-8")) if rules_path.exists() else []:
        items.append({"clave": rule_label(rule), "tipo": "regla", "descripcion": rule.get("descripcion", ""), "condicion": str(rule.get("condicion") or "")[:CONDITION_MAX]})
    summary_path = run_dir / SUMMARY_FILE
    summaries = json.loads(summary_path.read_text(encoding="utf-8")) if summary_path.exists() else {}
    for numbered in numbered_rules(summaries):
        rule = numbered["rule"]
        items.append({
            "clave": numbered["id"], "tipo": "implicita", "descripcion": rule["descripcion"], "condicion": str(rule["condicion"])[:CONDITION_MAX],
            "objeto": label(numbered["key"]),
        })
    for key, summary in sorted(summaries.items()):
        items.append({"clave": label(key), "tipo": "objeto", "descripcion": summary["descripcion"], "efecto": summary["efecto_en_forma"]})
    return _first_of_each(items)


def _first_of_each(items: list[dict]) -> list[dict]:
    """Los elementos sin repetir su clave, conservando el orden y el primero de cada clave."""
    seen: set[str] = set()
    unique = []
    for item in items:
        if item["clave"] not in seen:
            seen.add(item["clave"])
            unique.append(item)
    return unique


def fingerprint(item: dict) -> str:
    """Huella de lo que el agente lee de un elemento: si cambia, el título puede haber quedado desactualizado."""
    text = "|".join(str(item.get(field) or "") for field in ("tipo", "descripcion", "condicion", "efecto"))
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def plan_titles(items: list[dict], titles: dict[str, str], meta: dict[str, dict], force: bool) -> tuple[list[dict], dict[str, dict]]:
    """Separa lo que hay que pedir al agente de lo que ya tiene título.

    - Sin título (o con `force`): se pide.
    - Con título y la misma huella: se conserva.
    - Con título y otra huella: se pide de nuevo, salvo que el título se haya editado a mano.
    - Con título sin registro de huella (escrito antes de esta fase o a mano): se adopta con la huella actual.

    Args:
        items: elementos de `collect_items`.
        titles: contenido de reglas_titulos.json.
        meta: contenido de reglas_titulos.huellas.json.
        force: ignora lo existente y pide todo.
    Returns:
        Los elementos pendientes y el registro de huellas de los que se conservan.
    """
    pending: list[dict] = []
    kept: dict[str, dict] = {}
    for item in items:
        key, current = item["clave"], fingerprint(item)
        known = meta.get(key)
        if force or key not in titles:
            pending.append(item)
        elif known is None or known["huella"] == current or known["titulo"] != titles[key]:
            kept[key] = {"huella": current, "titulo": titles[key] if known is None else known["titulo"]}
        else:
            pending.append(item)
    return pending, kept


def batch_size_for(count: int, workers: int = PARALELO) -> int:
    """Tamaño de lote que reparte `count` elementos entre `workers` hilos, entre BATCH_MIN y BATCH_MAX."""
    return max(BATCH_MIN, min(BATCH_MAX, -(-count // workers)))


def batches_of(pending: list[dict], workers: int = PARALELO) -> list[list[dict]]:
    """Lotes del mismo tipo, en el orden regla, implícita y objeto, de un tamaño que mantiene ocupados a todos los hilos."""
    size = batch_size_for(len(pending), workers)
    batches: list[list[dict]] = []
    for kind in KINDS:
        group = [item for item in pending if item["tipo"] == kind]
        batches += [group[start : start + size] for start in range(0, len(group), size)]
    return batches


def validate_titles(written: object, keys: list[str]) -> list[str]:
    """Errores de la salida de un lote: JSON de claves exactas, textos de una línea de hasta TITLE_MAX caracteres y sin repetidos."""
    if not isinstance(written, dict):
        return ["La salida debe ser un objeto JSON {clave: título}"]
    errors = [f"{key}: falta el título" for key in keys if key not in written]
    errors += [f"{key}: clave que no pertenece al lote" for key in written if key not in keys]
    for key, text in written.items():
        if key not in keys:
            continue
        if not isinstance(text, str) or not text.strip():
            errors.append(f"{key}: el título debe ser un texto no vacío")
        elif len(text.strip()) > TITLE_MAX or "\n" in text:
            errors.append(f"{key}: el título debe tener una línea de hasta {TITLE_MAX} caracteres (tiene {len(text.strip())})")
    texts = [normalize_title(text) for key, text in written.items() if key in keys and isinstance(text, str)]
    errors += [f"Título repetido en el lote: {text}" for text in sorted({t for t in texts if texts.count(t) > 1})]
    return errors


def normalize_title(text: str) -> str:
    """Título en una línea, sin espacios sobrantes ni punto final."""
    return " ".join(text.split()).rstrip(".").strip()


def _batch_paths(params: RunParams, number: int) -> tuple[Path, Path]:
    """Archivos de entrada y de salida de un lote."""
    folder = params.run_dir / BATCH_DIR
    return folder / f"lote_{number:03d}.in.json", folder / f"lote_{number:03d}.out.json"


def _run_batch(params: RunParams, number: int, batch: list[dict]) -> None:
    """Escribe la entrada de un lote, corre el agente y valida su salida."""
    source, output = _batch_paths(params, number)
    source.parent.mkdir(parents=True, exist_ok=True)
    source.write_text(json.dumps(batch, ensure_ascii=False, indent=1), encoding="utf-8")
    output.unlink(missing_ok=True)
    keys = [item["clave"] for item in batch]

    def validate() -> list[str]:
        try:
            return validate_titles(json.loads(output.read_text(encoding="utf-8-sig")), keys)
        except (OSError, ValueError) as error:
            return [f"No se pudo leer {output.name}: {error}"]

    prompt = f"Lee COMPLETO el archivo {source}. Escribe el resultado en {output}."
    run_with_validation(AgentCall(AGENT, prompt, params.run_dir / "logs" / f"titulos_lote_{number:03d}.log", output), validate)


def _load_meta(run_dir: Path) -> dict[str, dict]:
    """Registro de huellas de la corrida; vacío si no existe."""
    path = run_dir / META_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def _write_json(path: Path, data: dict) -> None:
    """Escribe un objeto JSON ordenado por clave."""
    path.write_text(json.dumps(dict(sorted(data.items())), indent=1, ensure_ascii=False), encoding="utf-8")


def _merge(params: RunParams, batches: list[list[dict]], titles: dict[str, str], meta: dict[str, dict]) -> list[int]:
    """Incorpora las salidas válidas de los lotes a los títulos y a las huellas; devuelve los lotes sin salida válida."""
    missing: list[int] = []
    for number, batch in enumerate(batches, start=1):
        keys = [item["clave"] for item in batch]
        try:
            written = json.loads(_batch_paths(params, number)[1].read_text(encoding="utf-8-sig"))
        except (OSError, ValueError):
            written = None
        if validate_titles(written, keys):
            missing.append(number)
            continue
        for item in batch:
            titles[item["clave"]] = normalize_title(written[item["clave"]])
            meta[item["clave"]] = {"huella": fingerprint(item), "titulo": titles[item["clave"]]}
    return missing


def run_titulos(params: RunParams) -> Path:
    """Escribe `reglas_titulos.json` y vuelve a generar los documentos de reglas y de objetos con esos títulos.

    Args:
        params: parámetros de la corrida (`forzar` pide de nuevo todos los títulos, también los editados a mano).
    Returns:
        Ruta de reglas_titulos.json.
    Raises:
        FileNotFoundError: si la corrida no tiene `rules.json` ni `objetos_bd_resumen.json`.
        AgentError: si algún lote no cumple la validación tras los reintentos (los lotes válidos quedan guardados).
    """
    run_dir = params.run_dir
    items = collect_items(run_dir)
    if not items:
        raise FileNotFoundError("No hay nada que titular: ejecuta antes classify (rules.json) u objetos_resumen (objetos_bd_resumen.json)")
    titles, meta = load_overrides(run_dir), _load_meta(run_dir)
    pending, kept = plan_titles(items, titles, meta, params.forzar)
    meta = {**meta, **kept}
    batches = batches_of(pending)
    with ThreadPoolExecutor(max_workers=PARALELO) as pool:
        futures = [pool.submit(_run_batch, params, number, batch) for number, batch in enumerate(batches, start=1)]
    errors = [future.exception() for future in futures if future.exception()]
    failed = _merge(params, batches, titles, meta)
    _write_json(run_dir / TITLES_FILE, titles)
    _write_json(run_dir / META_FILE, meta)
    _refresh_documents(params)
    if failed:
        raise AgentError(f"{len(failed)} lote(s) sin títulos válidos (los demás quedaron guardados); el primero, lote {failed[0]}: {errors[0] if errors else 'salida inválida'}")
    shutil.rmtree(run_dir / BATCH_DIR, ignore_errors=True)
    return run_dir / TITLES_FILE


def _refresh_documents(params: RunParams) -> None:
    """Regenera, sin agentes, los documentos que muestran los títulos: reglas y objetos."""
    if (params.run_dir / "rules.json").exists():
        run_rules_doc(params)
    objects_path = params.run_dir / OBJECTS_FILE
    if objects_path.exists():
        summary_path = params.run_dir / SUMMARY_FILE
        write_objects_docs(
            params.run_dir, json.loads(objects_path.read_text(encoding="utf-8")),
            json.loads(summary_path.read_text(encoding="utf-8")) if summary_path.exists() else None,
        )
