"""Fase inventario: documenta tablas, triggers y operaciones sobre base de datos de la forma (sin LLM, sin catálogo de reglas)."""
import json
from pathlib import Path

from factory.config import RunParams
from factory.db_dictionary import DICTIONARY_FILE, INVENTORY_FILE
from factory.form_db_scan import scan_form, table_usage
from factory.inventory_doc import render_inventory
from factory.objects_phase import OBJECTS_FILE
from factory.operations_doc import render_operations

INVENTORY_DOC = "INVENTARIO_TABLAS_TRIGGERS.md"
OPERATIONS_DOC = "OPERACIONES_BD.md"


def run_inventory(params: RunParams) -> Path:
    """Escribe INVENTARIO_TABLAS_TRIGGERS.md, OPERACIONES_BD.md e inventario.json en la carpeta de la corrida.

    Si existe db_dictionary.json agrega columnas, firmas y triggers de base de datos.

    Args:
        params: parámetros de la corrida.
    Returns:
        Ruta del inventario de tablas y triggers.
    Raises:
        FileNotFoundError: si no existe el .fmt de la forma.
    """
    if not params.fmt_path.is_file():
        raise FileNotFoundError(f"No existe el .fmt de la forma: {params.fmt_path}")
    scans, blocks, groups = scan_form(params.fmt_path)
    dictionary = _load_dictionary(params.run_dir)
    objects = _load_objects(params.run_dir)
    params.run_dir.mkdir(parents=True, exist_ok=True)
    usage = table_usage(scans, blocks, groups)
    (params.run_dir / INVENTORY_FILE).write_text(json.dumps(_summary(params.forma, usage), indent=1, ensure_ascii=False), encoding="utf-8")
    (params.run_dir / OPERATIONS_DOC).write_text(render_operations(params.forma, scans, blocks, groups, dictionary, objects), encoding="utf-8")
    target = params.run_dir / INVENTORY_DOC
    target.write_text(render_inventory(params.forma, scans, blocks, groups, dictionary, objects), encoding="utf-8")
    return target


def _load_dictionary(run_dir: Path) -> dict:
    """Diccionario de la base de la corrida, o vacío si aún no existe."""
    path = run_dir / DICTIONARY_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else {}


def _load_objects(run_dir: Path) -> dict | None:
    """Análisis de objetos de la base (objetos_bd.json) si ya se ejecutó la fase objetos_bd."""
    path = run_dir / OBJECTS_FILE
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _summary(forma: str, usage: dict[str, dict]) -> dict:
    """Resumen serializable del uso de tablas."""
    return {
        "forma": forma,
        "tablas": {
            name: {
                "operaciones": item["ops"],
                "escriben": sorted(item["escriben"]),
                "leen": sorted(item["leen"]),
                "bloques": sorted(item["bloques"]),
                "record_groups": sorted(item["record_groups"]),
            }
            for name, item in usage.items()
        },
    }
