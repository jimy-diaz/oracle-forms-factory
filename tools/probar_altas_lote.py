"""Ensayo en lote de altas de PKG_RGSTRO_SNSTROS_API (solo desarrollo, siempre con ROLLBACK).

Por cada solicitud corre el alta con p_confirmar = N, mide las filas que la operacion escribe en la sesion (CRUD por tabla),
confirma desde una segunda sesion que nada quedo confirmado, hace ROLLBACK y verifica que todo volvio al estado inicial.
Si el alta rechaza, lee CLIENT_INFO antes del ROLLBACK (PRC_LOG deja ahi el SQLCODE y el error) para ubicar la regla o el defecto.
Deja un log append-only (JSONL) y un informe Markdown en runs/<corrida>/EXITO_CONTROLADO/LOTE_ALTAS/.

Uso:
    python -X utf8 tools/probar_altas_lote.py --lote lote.json --confirmar-ensayo
El archivo del lote es una lista JSON de {"solicitud": N, "sucursal": S, "perfil": "texto"}.
"""
import argparse
import json
import sys
from datetime import datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import probar_api_delgada as api  # noqa: E402
import trazar_exito_controlado as trz  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

LOTE_DIR = trz.OUT_DIR / "LOTE_ALTAS"
LOG_FILE = LOTE_DIR / "log_pruebas_altas.jsonl"
WRITE_VERBS = {"nuevas": "INSERT o UPDATE (filas nuevas o modificadas)", "borradas": "DELETE o fila previa modificada"}


def client_info(cursor) -> str:
    """Texto que PRC_LOG deja en CLIENT_INFO de la sesion (SQLCODE y primeros caracteres del error)."""
    cursor.execute("SELECT SYS_CONTEXT('USERENV','CLIENT_INFO') FROM DUAL")
    return cursor.fetchone()[0] or ""


def crud_summary(changes: dict) -> dict[str, dict[str, int]]:
    """Filas nuevas/modificadas y borradas por tabla, sin la cola general del CRM."""
    return {table: {"nuevas_o_modificadas": len(change["nuevas_o_modificadas"]), "borradas_o_previas": len(change["borradas_o_previas"])}
            for table, change in changes.items() if (change.get("nuevas_o_modificadas") or change.get("borradas_o_previas"))
            and "MIG_MOV" not in table}


def rehearse(settings: dict, item: dict, mora: str | None) -> dict:
    """Un ensayo completo con ROLLBACK. Devuelve el registro para el log."""
    started = datetime.now().isoformat(timespec="seconds")
    with connect(settings) as session, connect(settings) as observer:
        cursor, other = session.cursor(), observer.cursor()
        args = argparse.Namespace(solicitud=item["solicitud"], mora=mora, siniestro=None, desde=None)
        binds = trz.make_binds(args, cursor)
        before = trz.capture(cursor, binds)
        guarded = ("AVSOS_SNSTROS",) if item.get("permitir_deuda_previa") else ("AVSOS_SNSTROS", "DDAS_VGNTES_ARRNDMNTOS")  # RN-013: la deuda sin aviso es el dato
        if any(before[t].get("filas") for t in guarded if "filas" in before[t]):
            return {"solicitud": item["solicitud"], "inicio": started, "resultado": "OMITIDA", "motivo": "ya tiene aviso o deuda para esa mora"}
        parameters = {**trz.alta_parameters(binds, item["sucursal"]), **item.get("parametros", {})}
        out = api.call(cursor, "PRC_REGISTRAR_SINIESTRO_API", parameters)
        info = client_info(cursor)
        binds["sin"] = out["P_NMRO_SNSTRO_OUT"]
        inside, elsewhere = trz.capture(cursor, binds), trz.capture(other, binds)
        session.rollback()
        restored = trz.capture(other, binds)
    seen_elsewhere, seen_after = trz.diff(before, elsewhere), trz.diff(before, restored)
    return {"solicitud": item["solicitud"], "sucursal": item["sucursal"], "perfil": item.get("perfil"), "inicio": started,
            "fin": datetime.now().isoformat(timespec="seconds"), "mora": binds["mora"].date().isoformat(),
            "rama": item.get("rama"), "parametros_distintos": item.get("parametros", {}), "codigo_esperado": item.get("esperado"),
            "coincide_con_lo_esperado": None if item.get("esperado") is None else out["P_CODIGO"] == item["esperado"],
            "resultado": "EXITO" if out["P_CODIGO"] == 0 else "RECHAZO", "codigo": out["P_CODIGO"], "regla": out["P_REGLA"],
            "mensaje": out["P_MENSAJE"], "advertencias": out["P_ADVERTENCIAS"], "siniestro_asignado": out["P_NMRO_SNSTRO_OUT"],
            "client_info": info[:200], "crud_en_sesion": crud_summary(trz.diff(before, inside)),
            "segunda_sesion_vio_filas": trz.leaked_tables(seen_elsewhere), "no_restauradas_tras_rollback": trz.leaked_tables(seen_after),
            "bitacoras_autonomas": trz.autonomous_rows(seen_after)}


def append_log(record: dict) -> None:
    """Agrega una linea al log JSONL (no se reescribe)."""
    LOTE_DIR.mkdir(exist_ok=True)
    with LOG_FILE.open("a", encoding="utf-8") as handle:
        handle.write(json.dumps(record, ensure_ascii=False) + "\n")


def report(records: list[dict], stamp: str) -> Path:
    """Informe Markdown del lote: resumen por solicitud y CRUD por tabla de las exitosas."""
    lines = [f"# Lote de ensayos de alta ({stamp})", "", "Todo con `p_confirmar N` y ROLLBACK, en DEV. Datos personales no se muestran.", "",
             "| Solicitud | Suc. | Rama y perfil | Resultado | Código | Esperado | Regla | Mensaje | Siniestro (deshecho) | Segunda sesión vio filas | Tras ROLLBACK | Filas autónomas |",
             "|---|---|---|---|---:|---|---|---|---|---|---|---|"]
    for r in records:
        expected = {None: "descubrir", True: "sí", False: "NO"}[r.get("coincide_con_lo_esperado")] + (
            f" ({r['codigo_esperado']})" if r.get("codigo_esperado") is not None else "")
        lines.append(f"| {r['solicitud']} | {r.get('sucursal', '')} | {r.get('rama') or ''}: {r.get('perfil', '')} | {r['resultado']} | {r.get('codigo', '')} | {expected} | {r.get('regla') or ''} | "
                     f"{r.get('mensaje') or r.get('motivo', '')} | {r.get('siniestro_asignado') or ''} | {', '.join(r.get('segunda_sesion_vio_filas', [])) or 'no'} | "
                     f"{', '.join(r.get('no_restauradas_tras_rollback', [])) or 'restaurado'} | {sum(r.get('bitacoras_autonomas', {}).values())} |")
    for r in records:
        lines += ["", f"## {r['solicitud']}: {r['resultado']}", "", f"- CLIENT_INFO: `{r.get('client_info', '')}`", f"- Advertencias: {r.get('advertencias')}"]
        for table, n in r.get("crud_en_sesion", {}).items():
            lines.append(f"- {table}: {n['nuevas_o_modificadas']} nuevas o modificadas, {n['borradas_o_previas']} borradas o previas")
    path = LOTE_DIR / f"INFORME_LOTE_{stamp}.md"
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return path


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--lote", required=True, type=Path)
    parser.add_argument("--mora", help="AAAA-MM-DD; por defecto hoy menos 10 dias")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe (y deshace) en desarrollo: repite con --confirmar-ensayo")
    settings = connection_settings()
    if settings["host"] != api.DEV_HOST:
        raise CompileError(f"Solo desarrollo ({api.DEV_HOST})")
    stamp = datetime.now().strftime("%Y%m%dT%H%M%S")
    records = []
    for item in json.loads(args.lote.read_text(encoding="utf-8")):
        try:
            record = rehearse(settings, item, args.mora)
        except Exception as error:  # un fallo de conexion o de datos de una solicitud no debe detener el lote
            record = {"solicitud": item["solicitud"], "sucursal": item["sucursal"], "perfil": item.get("perfil"), "resultado": "ERROR_HERRAMIENTA",
                      "motivo": str(error)[:300]}
        record["lote"] = stamp
        append_log(record)
        records.append(record)
        print(f"{record['solicitud']}: {record['resultado']} {record.get('codigo', '')} {record.get('regla') or ''} {record.get('client_info', '')[:80]}")
    print(f"Informe: {report(records, stamp)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
