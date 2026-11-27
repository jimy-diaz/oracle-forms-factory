"""Objetos de base de datos de una corrida en forma compacta para el tablero (sin LLM)."""
import json
from pathlib import Path


def _read(path: Path) -> object:
    """Contenido JSON de un archivo, o None si no existe."""
    return json.loads(path.read_text(encoding="utf-8")) if path.exists() else None


def _display_name(info: dict) -> str:
    """Nombre como lo escribe `objetos_resumen`: PAQUETE.RUTINA si la rutina es de un paquete."""
    package = info.get("paquete")
    return f"{package}.{info['nombre']}" if package else info["nombre"]


def _summary_for(summaries: dict, key: str, name: str) -> dict:
    """Resumen de negocio del objeto; las sobrecargas comparten el primero."""
    if key in summaries:
        return summaries[key]
    prefix = key.split("#")[0]
    return next((value for other, value in summaries.items() if other.split("#")[0] == prefix), {"nombre": name})


def _compact(key: str, info: dict, summary: dict) -> dict:
    """Los datos del objeto que el tablero muestra."""
    return {
        "nombre": _display_name(info), "clave": key, "tipo": "trigger" if info.get("tipo") == "trigger" else "rutina",
        "estado": info.get("estado"), "origen": info.get("origen"), "tabla": info.get("tabla"),
        "momento": " ".join(part for part in (info.get("momento"), "/".join(info.get("eventos") or [])) if part),
        "escribe": sorted({item["tabla"] for item in info.get("escrituras") or []}),
        "transacciones": sorted({item["tipo"] for item in info.get("transacciones") or []}),
        "autonoma": bool(info.get("autonoma")), "usa_user": bool(info.get("usa_user")), "errores": len(info.get("errores") or []),
        "descripcion": summary.get("descripcion", ""), "efecto": summary.get("efecto_en_forma", ""),
    }


def objects_payload(run_dir: Path) -> list[dict]:
    """Objetos analizados de la corrida, sin repetir sobrecargas; vacío si aún no corrió `objetos_bd`."""
    data = _read(run_dir / "objetos_bd.json")
    if not data:
        return []
    summaries = _read(run_dir / "objetos_bd_resumen.json") or {}
    objects: dict[str, dict] = {}
    for key, info in data.get("objetos", {}).items():
        compact = _compact(key, info, _summary_for(summaries, key, info["nombre"]))
        objects.setdefault(compact["nombre"], compact)
    return sorted(objects.values(), key=lambda item: (item["tipo"], item["nombre"]))
