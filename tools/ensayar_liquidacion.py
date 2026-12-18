"""Ensayo con ROLLBACK de operaciones de PKG_LQDCN_SNSTROS que esperan exito (solo desarrollo).

Corre la operacion con P_CONFIRMAR FALSE en una sesion, cuenta las filas de liquidacion de la solicitud antes y
despues de la llamada (misma sesion), hace ROLLBACK y comprueba que otra sesion ve el estado inicial.
PRC_CAMBIAR_SEGURO solo se acepta con P_GENERA = 'S' (termina OK sin escribir): sin eso llega a
PRC_NOVEDADES -> TASAS, que hace COMMIT, y el ROLLBACK no lo deshace.

Uso:
    python -X utf8 tools/ensayar_liquidacion.py --casos TC-ENS-01,TC-ENS-02 --confirmar-ensayo
Los casos salen de runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/ensayos_liquidacion.json.
El resultado queda en runs/.../ensayos_liquidacion_resultados.json.
"""
import argparse
import json
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from factory.compile_phase import connect, connection_settings  # noqa: E402

RUN = Path(__file__).resolve().parent.parent / "runs" / "IRGSTROSNSTROS__PKG_LQDCN_SNSTROS"
PACKAGE = "ADMSISA.PKG_LQDCN_SNSTROS"
ALLOWED_OPERATIONS = ("PRC_GENERAR_LIQUIDACION", "PRC_CAMBIAR_LIQUIDACION", "PRC_BORRAR_LIQUIDACION_CONCEPTO",
                      "PRC_VALIDAR_CUOTA")
TEXT_FIELDS = {"P_USUARIO", "P_RAM_CDGO", "P_CDGO_AMPRO", "P_CNCPTO_VLOR", "P_RETIRO", "P_CAMBIO_FECHA", "P_ADICIONALES", "P_GENERA"}
COUNT_TABLES = {"LQDCNES_DTLLE": "LQT_NMRO_SLCTUD", "VLRES_LQDCION": "VLQ_NMRO_SLCTUD", "AMNTOS_SNSTROS": "AMN_SLCTUD"}
ROW_COLUMNS = {
    "LQDCNES_DTLLE": {"tipo": "LQT_TPO_LQDCION", "periodo": "LQT_PRDO", "serie": "LQT_SERIE", "desde": "TO_CHAR(LQT_FCHA_DSDE,'YYYY-MM-DD')",
                      "hasta": "TO_CHAR(LQT_FCHA_HSTA,'YYYY-MM-DD')", "dias": "LQT_NMRO_DIAS", "estado": "LQT_ESTDO_LQDCION"},
    "VLRES_LQDCION": {"tipo": "VLQ_TPO_LQDCION", "periodo": "VLQ_PRDO", "serie": "VLQ_SERIE", "concepto": "VLQ_CNCPTO_VLOR", "valor": "VLQ_VLOR",
                      "original": "VLQ_VLOR_ORGNAL"},
    "AMNTOS_SNSTROS": {"fecha": "TO_CHAR(AMN_FCHA_AMNTO,'YYYY-MM-DD')", "concepto": "AMN_CNCPTO", "valor": "AMN_VLOR"},
}

def literal(name: str, value: object) -> str:
    """Devuelve el literal PL/SQL del campo segun su tipo. Los valores solo vienen del archivo de casos."""
    if value is None:
        return "NULL"
    if name.startswith("P_FCHA"):
        date.fromisoformat(str(value))
        return f"TO_DATE('{value}','YYYY-MM-DD')"
    if name in TEXT_FIELDS:
        return "'" + str(value).replace("'", "''") + "'"
    return str(int(value))


def build_block(operation: str, entry: dict) -> str:
    """Bloque anonimo que llama la operacion con P_CONFIRMAR FALSE y deja el resultado en variables de enlace."""
    sets = "\n".join(f"  V_ENT.{k} := {literal(k, v)};" for k, v in entry.items())
    return (f"DECLARE\n  V_ENT {PACKAGE}.T_ENTRADA;\n  V_RES {PACKAGE}.T_RESULTADO;\nBEGIN\n{sets}\n"
            f"  {PACKAGE}.{operation}(V_ENT, FALSE, V_RES);\n"
            "  :cod := V_RES.CODIGO; :reg := V_RES.REGLA; :msg := SUBSTR(V_RES.MENSAJE,1,300);\nEND;")


def count_rows(cursor: object, solicitud: int) -> dict:
    """Filas de liquidacion de la solicitud en la sesion del cursor."""
    result = {}
    for table, column in COUNT_TABLES.items():
        cursor.execute(f"SELECT COUNT(*) FROM ADMSISA.{table} WHERE {column} = :s", s=solicitud)
        result[table] = cursor.fetchone()[0]
    return result


def read_rows(cursor: object, solicitud: int) -> dict:
    """Filas (como texto) de las tablas de liquidacion de la solicitud en la sesion del cursor."""
    result = {}
    for table, column in COUNT_TABLES.items():
        columns = ", ".join(ROW_COLUMNS[table].values())
        cursor.execute(f"SELECT {columns} FROM ADMSISA.{table} WHERE {column} = :s", s=solicitud)
        result[table] = [dict(zip(ROW_COLUMNS[table], (str(v) for v in row))) for row in cursor.fetchall()]
    return result


def new_rows(before: dict, during: dict) -> dict:
    """Filas que aparecen durante la operacion y no estaban antes, por tabla."""
    return {t: [r for r in during[t] if r not in before[t]] for t in during}


def same_value(found: object, wanted: object) -> bool:
    """Compara como numero cuando el esperado es numerico (100000 = '100000.0') y como texto en otro caso."""
    if isinstance(wanted, (int, float)):
        try:
            return abs(float(found) - float(wanted)) < 0.005
        except (TypeError, ValueError):
            return False
    return found == str(wanted)


def check_expected(created: dict, expected_rows: list) -> list:
    """Cada fila esperada (tabla + valores) debe estar entre las filas nuevas. Devuelve las que faltan."""
    missing = []
    for item in expected_rows:
        if not any(all(same_value(row.get(k), v) for k, v in item["fila"].items())
                   for row in created.get(item["tabla"], [])):
            missing.append(item)
    return missing


def run_step(cursor: object, operation: str, entry: dict) -> dict:
    """Ejecuta una operacion en la sesion del cursor y devuelve sus variables de salida."""
    safe_change = operation == "PRC_CAMBIAR_SEGURO" and entry.get("P_GENERA") == "S"
    if operation not in ALLOWED_OPERATIONS and not safe_change:
        raise ValueError(f"Operacion no permitida en ensayo: {operation}")
    out = {"cod": cursor.var(int), "reg": cursor.var(str), "msg": cursor.var(str)}
    cursor.execute(build_block(operation, entry), out)
    return out


def run_case(case: dict) -> dict:
    """Ensaya un caso: ejecuta los pasos previos (misma sesion), lee, ejecuta la operacion, lee, ROLLBACK y
    comprueba desde otra sesion que todo volvio al estado inicial."""
    solicitud = int(case["entrada"]["P_NMRO_SLCTUD"])
    with connect(connection_settings()) as main, connect(connection_settings()) as observer:
        cur, obs = main.cursor(), observer.cursor()
        initial = count_rows(cur, solicitud)
        for step in case.get("previos", []):
            run_step(cur, step["operacion"], step["entrada"])
        before_rows = read_rows(cur, solicitud)
        before = count_rows(cur, solicitud)
        out = run_step(cur, case["operacion"], case["entrada"])
        during = count_rows(cur, solicitud)
        during_rows = read_rows(cur, solicitud)
        main.rollback()
        after_other = count_rows(obs, solicitud)
        after_same = count_rows(cur, solicitud)
    created = new_rows(before_rows, during_rows)
    removed = new_rows(during_rows, before_rows)
    missing = check_expected(created, case.get("filas_esperadas", []))
    missing += [{"quitada": m} for m in check_expected(removed, case.get("filas_quitadas_esperadas", []))]
    if case.get("sin_cambios") and (any(created.values()) or any(removed.values())):
        missing.append({"sin_cambios": "la operacion cambio filas"})
    code_ok = out["cod"].getvalue() == case["esperado"]
    return {"id": case["id"], "catalogo": case.get("catalogo", []), "operacion": case["operacion"],
            "esperado": case["esperado"], "codigo": out["cod"].getvalue(), "regla": out["reg"].getvalue(),
            "mensaje": out["msg"].getvalue(), "antes": before, "durante": during,
            "despues_otra_sesion": after_other, "despues_misma_sesion": after_same,
            "filas_nuevas": created, "filas_quitadas": removed, "filas_esperadas_faltantes": missing,
            "previos": [s["operacion"] for s in case.get("previos", [])],
            "volvio_al_estado_inicial": initial == after_same == after_other,
            "resultado": "OK" if code_ok and not missing and initial == after_same == after_other else "FALLA"}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--casos", required=True, help="ids separados por coma")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if not args.confirmar_ensayo:
        print("Falta --confirmar-ensayo. No se ejecuto nada.")
        return 2
    cases = {c["id"]: c for c in json.loads((RUN / "ensayos_liquidacion.json").read_text(encoding="utf8"))["casos"]}
    results_file = RUN / "ensayos_liquidacion_resultados.json"
    results = json.loads(results_file.read_text(encoding="utf8")) if results_file.exists() else {}
    for case_id in args.casos.split(","):
        results[case_id] = run_case(cases[case_id])
        print(json.dumps(results[case_id], ensure_ascii=False))
    results_file.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf8")
    register_evidence({i: results[i] for i in args.casos.split(",")}, cases)
    return 0


def register_evidence(results: dict, cases: dict) -> None:
    """Anota en evidencias_exito.json cada caso del catalogo cubierto por un ensayo OK (sin numeros de solicitud)."""
    file = RUN / "evidencias_exito.json"
    data = json.loads(file.read_text(encoding="utf8")) if file.exists() else {
        "descripcion": "Casos del catalogo verificados fuera de ejecutar_pruebas con un ensayo con ROLLBACK (via ensayo). "
                       "La guia QA los muestra como ejecutados con su etiqueta. Sin numeros de solicitud ni de siniestro: "
                       "el detalle esta en ensayos_liquidacion_resultados.json.", "casos": {}}
    for case_id, result in results.items():
        if result["resultado"] != "OK":
            continue
        for catalog_id in cases[case_id].get("catalogo", []):
            data["casos"][catalog_id] = {
                "fecha": date.today().isoformat(), "archivo": "ensayos_liquidacion_resultados.json", "via": "ensayo",
                "evidencia": f"Ensayo {case_id} con ROLLBACK en DEV: codigo {result['codigo']} como se esperaba; "
                             f"{cases[case_id]['razon']} Despues del ROLLBACK otra sesion ve el estado inicial."}
    file.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf8")


if __name__ == "__main__":
    sys.exit(main())

