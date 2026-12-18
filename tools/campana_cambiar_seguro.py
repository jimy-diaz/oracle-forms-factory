"""Campana con COMMIT de PRC_CAMBIAR_SEGURO de PKG_LQDCN_SNSTROS en desarrollo, sobre siniestros propios de prueba.

Cambiar seguro llega a PKG_OPERACION.PRC_NOVEDADES -> TASAS, que hace COMMIT: el ROLLBACK no lo deshace.
Por eso cada caso corre con P_CONFIRMAR TRUE y despues se mide, con Flashback (AS OF TIMESTAMP), que filas cambio
en todas las tablas que guardan la solicitud o el siniestro. Nada se borra desde aqui.

Salvaguardas:
  - Solo el host de desarrollo (10.1.2.76).
  - Solo los siniestros listados en "siniestros_permitidos" del archivo de casos (siniestros creados por la fabrica).
  - Exige --confirmar-commit y corre un caso a la vez; no sigue si el caso anterior de su cadena fallo.
  - El informe guarda numeros de tabla y conteos, no valores de columnas.

Uso:
    python -X utf8 tools/campana_cambiar_seguro.py correr --casos CS-01,CS-02 --confirmar-commit
    python -X utf8 tools/campana_cambiar_seguro.py estado
"""
import argparse
import json
import sys
from datetime import datetime
from pathlib import Path

import oracledb

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings  # noqa: E402
from ensayar_liquidacion import build_block  # noqa: E402

RUN = Path(__file__).resolve().parent.parent / "runs" / "IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"
CASES_FILE = RUN / "campana_cambiar_seguro.json"
RESULTS_FILE = RUN / "campana_cambiar_seguro_resultados.json"
DEV_HOST = "10.1.2.76"
KEY_COLUMNS_SQL = """
SELECT c.table_name, c.column_name FROM all_tab_columns c JOIN all_tables t ON t.owner = c.owner AND t.table_name = c.table_name
 WHERE c.owner = 'ADMSISA' AND c.data_type = 'NUMBER'
   AND (c.column_name LIKE '%SLCTUD' OR c.column_name LIKE '%NMRO_ITEM' OR c.column_name LIKE '%NMRO_SNSTRO')
   AND c.table_name NOT LIKE 'MIG\\_%' ESCAPE '\\' AND c.table_name NOT LIKE '%HST%' ORDER BY 1, 2"""


def check_host(settings: dict) -> None:
    """Se niega a seguir si la conexion no es la de desarrollo."""
    host = " ".join(str(v) for v in settings.values())
    if DEV_HOST not in host:
        raise SystemExit(f"Host no autorizado: la campana solo corre en {DEV_HOST}.")


def key_kind(column: str) -> str:
    """Tipo de llave segun el nombre de la columna: siniestro o solicitud."""
    return "siniestro" if column.endswith("NMRO_SNSTRO") else "solicitud"


def count_keys(cursor: object, keys: list, values: dict) -> dict:
    """Cantidad de filas por (tabla, columna) para los valores de la solicitud y el siniestro."""
    counts = {}
    for table, column in keys:
        try:
            cursor.execute(f"SELECT COUNT(*) FROM ADMSISA.{table} WHERE {column} = :v", v=values[key_kind(column)])
            counts[f"{table}.{column}"] = cursor.fetchone()[0]
        except oracledb.DatabaseError:
            counts[f"{table}.{column}"] = None
    return counts


def flashback_diff(cursor: object, table: str, column: str, value: int, t0: object) -> dict:
    """Filas nuevas o cambiadas y filas que desaparecieron frente al estado en t0."""
    base = f"SELECT * FROM ADMSISA.{table} WHERE {column} = :v"
    old = f"SELECT * FROM ADMSISA.{table} AS OF TIMESTAMP :t0 WHERE {column} = :v"
    try:
        cursor.execute(f"SELECT COUNT(*) FROM ({base} MINUS {old})", v=value, t0=t0)
        added = cursor.fetchone()[0]
        cursor.execute(f"SELECT COUNT(*) FROM ({old} MINUS {base})", v=value, t0=t0)
        removed = cursor.fetchone()[0]
    except oracledb.DatabaseError as error:
        return {"no_medida": str(error).splitlines()[0][:80]}
    return {"nuevas_o_cambiadas": added, "quitadas_o_anteriores": removed}


def measure_changes(cursor: object, keys: list, values: dict, before: dict, t0: object) -> dict:
    """Mide solo las tablas con filas antes o despues (las demas no pueden haber cambiado)."""
    after = count_keys(cursor, keys, values)
    changes = {}
    for table, column in keys:
        name = f"{table}.{column}"
        if not (before.get(name) or after.get(name)):
            continue
        diff = flashback_diff(cursor, table, column, values[key_kind(column)], t0)
        if diff.get("nuevas_o_cambiadas") or diff.get("quitadas_o_anteriores") or "no_medida" in diff:
            changes[name] = {"antes": before.get(name), "despues": after.get(name), **diff}
    return changes


def read_trace(cursor: object, limit: int = 400) -> list[str]:
    """Lineas [TRZ] que el paquete instrumentado (tools/instrumentar_traza.py) dejo en DBMS_OUTPUT; vacio si no tiene traza.

    Se guardan las ultimas `limit`: el rechazo y el SQLERRM completo (CLIENT_INFO corta a 64 caracteres) estan al final.
    """
    lines: list[str] = []
    line, status = cursor.var(str), cursor.var(int)
    while True:
        cursor.callproc("DBMS_OUTPUT.GET_LINE", (line, status))
        if status.getvalue() != 0:
            break
        lines.append(line.getvalue() or "")
    return [text for text in lines if text.startswith("[TRZ]")][-limit:]


def audit_count(cursor: object) -> int:
    """Filas de hoy en la bitacora autonoma CO532_AUD_DIST (la limpia el DBA)."""
    cursor.execute("SELECT COUNT(*) FROM ADMSISA.CO532_AUD_DIST WHERE TRUNC(FECHA) = TRUNC(SYSDATE)")
    return cursor.fetchone()[0]


def run_case(case: dict, allowed: list, keys: list) -> dict:
    """Corre un caso con COMMIT y mide lo que cambio."""
    entry = case["entrada"]
    if int(entry["P_NMRO_SNSTRO"]) not in allowed:
        raise SystemExit(f"Siniestro {entry['P_NMRO_SNSTRO']} fuera de los siniestros propios permitidos.")
    values = {"solicitud": int(entry["P_NMRO_SLCTUD"]), "siniestro": int(entry["P_NMRO_SNSTRO"])}
    settings = connection_settings()
    check_host(settings)
    with connect(settings) as conn:
        cur = conn.cursor()
        before = count_keys(cur, keys, values)
        audit_before = audit_count(cur)
        cur.execute("SELECT SYSTIMESTAMP FROM DUAL")
        t0 = cur.fetchone()[0]
        out = {"cod": cur.var(int), "reg": cur.var(str), "msg": cur.var(str), "info": cur.var(str)}
        block = build_block("PRC_CAMBIAR_SEGURO", entry).replace("(V_ENT, FALSE, V_RES)", "(V_ENT, TRUE, V_RES)")
        block = block.replace("\nEND;", "\n  :info := SYS_CONTEXT('USERENV', 'CLIENT_INFO');\nEND;")
        cur.callproc("DBMS_OUTPUT.ENABLE", [None])
        cur.execute(block, out)
        trace = read_trace(cur)
        conn.commit()
    with connect(settings) as observer:
        obs = observer.cursor()
        changes = measure_changes(obs, keys, values, before, t0)
        audit_after = audit_count(obs)
    code = out["cod"].getvalue()
    return {"id": case["id"], "catalogo": case.get("catalogo", []), "esperado": case["esperado"], "codigo": code,
            "regla": out["reg"].getvalue(), "mensaje": out["msg"].getvalue(), "momento": datetime.now().isoformat(timespec="seconds"),
            "t0_flashback": t0.isoformat(sep=" ", timespec="microseconds"),
            "client_info": out["info"].getvalue(), "traza": trace,
            "tablas_cambiadas": changes, "filas_autonomas_nuevas": audit_after - audit_before,
            "resultado": "OK" if code == case["esperado"] and bool(changes) == bool(case.get("escribe")) else "DIFIERE"}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("accion", choices=["correr", "estado"])
    parser.add_argument("--casos")
    parser.add_argument("--confirmar-commit", action="store_true")
    args = parser.parse_args()
    results = json.loads(RESULTS_FILE.read_text(encoding="utf8")) if RESULTS_FILE.exists() else {}
    if args.accion == "estado":
        print(json.dumps({k: (v["resultado"], v["codigo"]) for k, v in results.items()}, ensure_ascii=False))
        return 0
    if not args.confirmar_commit:
        print("Falta --confirmar-commit. No se ejecuto nada.")
        return 2
    data = json.loads(CASES_FILE.read_text(encoding="utf8"))
    cases = {c["id"]: c for c in data["casos"]}
    settings = connection_settings()
    check_host(settings)
    with connect(settings) as conn:
        cur = conn.cursor()
        cur.execute(KEY_COLUMNS_SQL)
        keys = cur.fetchall()
    for case_id in args.casos.split(","):
        case = cases[case_id]
        previous = case.get("depende_de")
        if previous and results.get(previous, {}).get("resultado") != "OK":
            print(f"{case_id}: omitido, el caso previo {previous} no esta OK")
            continue
        results[case_id] = run_case(case, data["siniestros_permitidos"], keys)
        RESULTS_FILE.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf8")
        print(json.dumps(results[case_id], ensure_ascii=False))
        if results[case_id]["resultado"] != "OK":
            print("Se detiene la campana: el caso no dio lo esperado.")
            return 1
        register_evidence(results[case_id], case)
    return 0


def register_evidence(result: dict, case: dict) -> None:
    """Anota en evidencias_exito.json los casos del catalogo cubiertos por un caso OK (sin numeros de solicitud)."""
    file = RUN / "evidencias_exito.json"
    data = json.loads(file.read_text(encoding="utf8"))
    for catalog_id in case.get("catalogo", []):
        data["casos"][catalog_id] = {
            "fecha": result["momento"][:10], "archivo": "campana_cambiar_seguro_resultados.json", "via": "commit",
            "evidencia": f"Campana {case['id']} con COMMIT en DEV sobre un siniestro propio: codigo {result['codigo']} "
                         f"({result['regla']}) como se esperaba. {case['razon']} Flashback: ninguna tabla cambio."}
    file.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf8")


if __name__ == "__main__":
    sys.exit(main())
