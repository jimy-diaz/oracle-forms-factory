"""Trazabilidad del caso de exito controlado de PKG_RGSTRO_SNSTROS_API (solo desarrollo).

Captura el estado de las tablas que toca el registro (directas, por triggers y remotas) y compara antes y despues.
Etapas:
  base      Solo lectura. Estado actual de la solicitud candidata (y, con --siniestro, de ese siniestro).
  ensayo    Corre el alta con p_confirmar = N en una sesion, captura lo que quedo escrito (sesion propia y una segunda
            sesion), hace ROLLBACK y comprueba que todo volvio al estado inicial. Exige --confirmar-ensayo.
  verificar Solo lectura. Estado despues de una ejecucion real: compara contra la base guardada y la consulta con
            Flashback (AS OF TIMESTAMP) cuando se indica --desde.
Los datos personales (identificaciones, nombres, direcciones) se enmascaran. Los informes quedan en
runs/<corrida>/EXITO_CONTROLADO/.

Uso:
    python tools/trazar_exito_controlado.py base [--solicitud N] [--mora AAAA-MM-DD]
    python tools/trazar_exito_controlado.py ensayo --confirmar-ensayo
    python tools/trazar_exito_controlado.py verificar --siniestro N --etiqueta alta [--desde 'AAAA-MM-DD HH24:MI:SS']
"""
import argparse
import json
import re
import sys
from dataclasses import dataclass
from datetime import date, datetime, timedelta
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
import generar_postman_api as gen  # noqa: E402
import probar_api_delgada as api  # noqa: E402
from factory.compile_phase import CompileError, connect, connection_settings  # noqa: E402

OUT_DIR = gen.RUN_DIR / "EXITO_CONTROLADO"
CANDIDATE = {"solicitud": 11673381, "sucursal": 2501, "compania": 40, "ramo": "12", "poliza": 1372}
TEST_USER = "QA_EXITO_CTRL"
ADDRESS = "DIRECCION DE PRUEBA QA EXITO CONTROLADO"
MASK_WORDS = ("NMBRE", "NOMBRE_PER", "NOMBRE_DEUDOR", "IDNTFCCION", "ID_DEUDOR", "ID_RESPONSABLE", "ID_PER", "ID_AGENTE", "DIRECCION", "DI_DIRECCION", "TLFNO",
              "TELEFONO", "EMAIL", "NMROID", "CBRDOR", "NIT")
BIND = re.compile(r":(\w+)")


@dataclass(frozen=True)
class Trace:
    """Una tabla a capturar: filtro con binds (:sol, :mora, :sin, :ram, :t0), si es remota o grande y por que se mira."""
    table: str
    where: str
    note: str
    needs_sin: bool = False
    remote: bool = False
    limit: int = 60
    autonomous: bool = False  # bitacora escrita en transaccion autonoma: sobrevive al ROLLBACK, se informa aparte


DEUDA = "SELECT SECUENCIA_DEUDA FROM DEUDAS_CLIENTES WHERE NUMERO_OBLIGACION = :sol AND FECHA_INICIO_SINIESTRO = :mora"
TRACES = [
    Trace("DDAS_VGNTES_ARRNDMNTOS", "DVA_NMRO_SLCTUD = :sol AND DVA_FCHA_MRA = :mora", "Deuda vigente del arrendamiento (insert)"),
    Trace("AVSOS_SNSTROS", "SNA_NMRO_ITEM = :sol AND SNA_FCHA_SNSTRO = :mora", "Aviso de siniestro (insert)"),
    Trace("AMPROS_SNSTROS", "AMS_NMRO_ITEM = :sol AND AMS_FCHA_MRA = :mora", "Amparo afectado (insert)"),
    Trace("VLRES_SNSTROS", "VSN_NMRO_SNSTRO = :sin AND VSN_RAM_CDGO = :ram", "Valores por concepto (insert)", needs_sin=True),
    Trace("AMNTOS_SNSTROS", "AMN_NMRO_SNSTRO = :sin AND AMN_RAM_CDGO = :ram", "Aumentos (solo si hay cambio de valor)", needs_sin=True),
    Trace("VLRES_DDAS", "VLD_NMRO_SLCTUD = :sol AND VLD_FCHA_MRA = :mora", "Valores de la deuda (insert)"),
    Trace("DDAS_ARRNDTRIOS", "DAR_NMRO_SLCTUD = :sol AND DAR_FCHA_MRA = :mora", "Arrendatarios de la deuda (insert)"),
    Trace("DIRECCIONES", "DI_SOLICITUD = :sol", "Direcciones de la solicitud (insert de la direccion de riesgo)"),
    Trace("SLCTDES_ENVIAR_AREAS", "SEA_NMRO_SLCTUD = :sol", "Solicitud de archivo al area 14 (insert)"),
    Trace("SNSTROS_NUEVOS", "SNV_NMRO_ITEM = :sol AND SNV_FCHA_MRA = :mora", "Cola de siniestros nuevos (insert)"),
    Trace("LQDCNES", "LQD_NMRO_SLCTUD = :sol", "Liquidaciones de indemnizacion (PKG_LQDCN_SNSTROS)"),
    Trace("LQDCNES_DTLLE", "LQT_NMRO_SLCTUD = :sol AND LQT_FCHA_MRA = :mora", "Detalle de liquidaciones (PKG_LQDCN_SNSTROS)"),
    Trace("VLRES_LQDCION", "VLQ_NMRO_SLCTUD = :sol", "Valores de liquidacion (PKG_LQDCN_SNSTROS)"),
    Trace("MVNTOS_RSRVA", "MRE_NMRO_ITEM = :sol AND MRE_FCHA_MRA = :mora", "Reserva del siniestro (PKG_CNTROL_RESERVA, polizas tipo C)"),
    Trace("DTLLE_MVNTOS_RSRVA", "DMR_COD_RSRVA IN (SELECT MRE_CDGO_RSRVA FROM MVNTOS_RSRVA WHERE MRE_NMRO_ITEM = :sol "
          "AND MRE_FCHA_MRA = :mora)", "Detalle de la reserva"),
    Trace("INTRFAZ_CNTBLE", "INC_DCMNTO = TO_CHAR(:sin) AND INC_FCHA_MDFCCION >= TRUNC(:t0)", "Asientos contables de la reserva (RSV y RSP)",
          needs_sin=True),
    Trace("NMRCION_SNSTROS", "NMS_RAM_CDGO = :ram", "Consecutivo de siniestros del ramo (update)"),
    Trace("LMTES_IND_RSGOS", "LIR_NMRO_ITEM = :sol", "Control de limites de indemnizacion (trigger TRG_LIMITE_SNSTRO)"),
    Trace("ESTDOS_SNSTROS", "ESN_NMRO_SLCTUD = :sol AND ESN_FCHA_SNSTRO = :mora", "Historia de estados del siniestro (trigger AUT_ESTDOS)"),
    Trace("ESTDOS_DDAS_VGNTES", "EDV_NMRO_SLCTUD = :sol AND EDV_FCHA_MRA = :mora", "Historia de estados de la deuda (trigger AUT_ESTDOS_DVA)"),
    Trace("HSTRCO_VLRES_SNSTROS", "HVS_NMRO_SNSTRO = :sin", "Historico de valores (trigger TRG_HSTRCO_VLRES)", needs_sin=True),
    Trace("DDAS_PLZAS", "DDP_NMRO_SLCTUD = :sol AND DDP_FCHA_MRA = :mora", "Deuda a nivel de poliza (trigger TRI_ACT_DDAS)"),
    Trace("MIG_AVSOS_SNSTROS", "SNA_NMRO_SNSTRO = :sin", "Cola de migracion al CRM: aviso", needs_sin=True),
    Trace("MIG_AMPROS_SNSTROS", "AMS_NMRO_SNSTRO = :sin", "Cola de migracion al CRM: amparo", needs_sin=True),
    Trace("MIG_VLRES_SNSTROS", "VSN_NMRO_SNSTRO = :sin", "Cola de migracion al CRM: valores", needs_sin=True),
    Trace("MIG_VLRES_DDAS", "VLD_NMRO_SLCTUD = :sol AND VLD_NMRO_SNSTRO = :sin", "Cola de migracion al CRM: valores de deuda", needs_sin=True),
    Trace("MIG_DDAS_ARRNDTRIOS", "DAR_NMRO_SLCTUD = :sol AND DAR_FCHA_MRA = :mora", "Cola de migracion al CRM: arrendatarios"),
    Trace("MIG_LQDCNES", "LQD_NMRO_SLCTUD = :sol", "Cola de migracion al CRM: liquidaciones"),
    Trace("MIG_LQDCNES_DTLLE", "LQT_NMRO_SLCTUD = :sol", "Cola de migracion al CRM: detalle de liquidaciones"),
    Trace("MIG_VLRES_LQDCION", "VLQ_NMRO_SLCTUD = :sol", "Cola de migracion al CRM: valores de liquidacion"),
    Trace("AMNTOS_SNSTROS_BK", "AMN_SLCTUD = :sol AND AMN_FCHA_MRA = :mora", "Respaldo de aumentos (trigger AUD_AMNTOS_SNSTROS)"),
    Trace("LQDCNES_BK", "LQD_NMRO_SLCTUD = :sol", "Respaldo de liquidaciones (trigger TR_LQD_FCHA)"),
    Trace("LQDCNES_DTLLE_BK", "LQT_NMRO_SLCTUD = :sol AND LQT_FCHA_MRA = :mora", "Respaldo del detalle de liquidaciones"),
    Trace("LQDCNES_DTLLE_IMG", "LQT_NMRO_SLCTUD = :sol AND LQT_FCHA_MRA = :mora", "Imagen del detalle (trigger TR_AUD_ACTLZCION)"),
    Trace("VLRES_DDAS_IMG", "VLD_NMRO_SLCTUD = :sol AND VLD_FCHA_MRA = :mora", "Imagen de valores de deuda (trigger B_VLRES_DDAS)"),
    Trace("VLRES_LQDCION_BK", "VLQ_NMRO_SLCTUD = :sol", "Respaldo de valores de liquidacion"),
    Trace("VLRES_LQDCION_IMG", "VLQ_NMRO_SLCTUD = :sol", "Imagen de valores de liquidacion (borrados)"),
    Trace("DIRECCIONES_HIS", "HDI_SOLICITUD = :sol", "Historia de direcciones (trigger TRG_DIRECCIONES)"),
    Trace("INCONSISTENCIAS_DEUDAS", "SOLICITUD = :sol AND FECHA_MORA = :mora", "Inconsistencias de deuda que registran los triggers"),
    Trace("SSPNSNES_SNSTROS", "SSN_NMRO_SNSTRO = :sin", "Suspensiones del siniestro (trigger TR_AUD_ACTLZCION)", needs_sin=True),
    # Por fecha y no por siniestro: si el alta falla no hay numero, y la bitacora igual queda confirmada
    Trace("CO532_AUD_DIST", "FECHA >= :t0", "AUTONOMA: bitacora de CO532_PK_INTEGRACION_SAI (trigger CO532_TR_SINCRONIZA_SINIESTRO "
          "en el UPDATE del aviso); incluye otros usuarios del ambiente", autonomous=True),
    Trace("CO532_AUD_INTEGR_SINIESTRO_SAI", "FECHA_REPLICA >= :t0", "AUTONOMA: bitacora de errores de replicacion "
          "(CO532_PK_INTEGRACION_SAI.PR_REGISTRAR_AUD_SINIESTRO); incluye otros usuarios", autonomous=True),
    Trace("DEUDAS_CLIENTES", "NUMERO_OBLIGACION = :sol AND FECHA_INICIO_SINIESTRO = :mora", "REMOTA (PSAI_PSAIJ): deuda del cliente "
          "(trigger TR_DEUDAS_CLIENTES)", remote=True),
    Trace("DEUDORES", f"SECUENCIA_DEUDA IN ({DEUDA})", "REMOTA (PSAI_PSAIJ): deudores (trigger TRG_DEUDOR_DEUDAS)", remote=True),
    Trace("OBLIGACIONES_ALISTAMIENTO", f"SECUENCIA_DEUDA IN ({DEUDA})", "REMOTA (PSAI_PSAIJ): alistamiento juridico", remote=True),
    Trace("CARPETA_UBICACION", "NUMERO_ALISTAMIENTO IN (SELECT NUMERO_ALISTAMIENTO FROM OBLIGACIONES_ALISTAMIENTO "
          f"WHERE SECUENCIA_DEUDA IN ({DEUDA}))", "REMOTA (PSAI_PSAIJ): carpeta de ubicacion (update de RN-155)", remote=True),
]
CRM_QUERY = ("SELECT nombre_tabla, operacion, estado, COUNT(*) n FROM MIG_MOVIMIENTOS_CRM WHERE fecha_insert >= :t0 "
             "GROUP BY nombre_tabla, operacion, estado ORDER BY 1, 2, 3")


def is_masked(column: str) -> bool:
    """True si la columna puede traer datos personales."""
    return any(word in column.upper() for word in MASK_WORDS)


def run_query(cursor, sql: str, binds: dict) -> tuple[list[str], list[tuple]]:
    """Ejecuta un SELECT con los binds que usa y devuelve columnas y filas como texto, con datos personales enmascarados."""
    without_literals = re.sub(r"'[^']*'", "''", sql)  # el formato 'HH24:MI:SS' no contiene binds
    used = {name: binds[name] for name in set(BIND.findall(without_literals))}
    cursor.execute(sql, used)
    columns = [column[0] for column in cursor.description]
    rows = [tuple("***" if is_masked(column) and value is not None else ("" if value is None else str(value))
                  for column, value in zip(columns, row)) for row in cursor.fetchall()]
    return columns, rows


def capture(cursor, binds: dict, flashback: str | None = None) -> dict:
    """Estado de todas las tablas rastreadas. Con `flashback` lee cada tabla AS OF TIMESTAMP (estado anterior)."""
    result = {}
    for trace in TRACES:
        if trace.needs_sin and binds.get("sin") is None:
            result[trace.table] = {"omitida": "falta el numero de siniestro"}
            continue
        source = f"{trace.table} AS OF TIMESTAMP TO_TIMESTAMP(:flash, 'YYYY-MM-DD HH24:MI:SS')" if flashback else trace.table
        sql = f"SELECT * FROM {source} WHERE {trace.where} FETCH FIRST {trace.limit} ROWS ONLY"
        try:
            columns, rows = run_query(cursor, sql, {**binds, "flash": flashback})
            result[trace.table] = {"columnas": columns, "filas": rows}
        except Exception as error:  # una tabla que falla no debe tapar a las demas: se informa en el reporte
            cursor.connection.rollback()
            result[trace.table] = {"error": str(error)[:160]}
    columns, rows = run_query(cursor, CRM_QUERY, binds)
    result["MIG_MOVIMIENTOS_CRM (resumen desde t0, incluye otros usuarios del ambiente)"] = {"columnas": columns, "filas": rows}
    return result


def diff(before: dict, after: dict) -> dict:
    """Filas que aparecen solo despues (nuevas o modificadas) y solo antes (borradas o modificadas), por tabla."""
    changes = {}
    for table, data in after.items():
        previous = before.get(table, {})
        if "filas" not in data or ("filas" not in previous and "omitida" not in previous):
            changes[table] = {"estado": data.get("omitida") or data.get("error") or previous.get("error")}
            continue
        previous_rows = previous.get("filas", [])  # una tabla omitida antes (sin siniestro) se toma como vacia
        added = [row for row in data["filas"] if row not in previous_rows]
        removed = [row for row in previous_rows if row not in data["filas"]]
        changes[table] = {"columnas": data["columnas"], "nuevas_o_modificadas": added, "borradas_o_previas": removed,
                          "antes": len(previous_rows), "despues": len(data["filas"])}
    return changes


AUTONOMOUS_TABLES = {trace.table for trace in TRACES if trace.autonomous}


def leaked_tables(changes: dict) -> list[str]:
    """Tablas no autonomas con filas nuevas vistas desde otra sesion (la cola MIG_MOVIMIENTOS_CRM incluye a otros usuarios)."""
    return [table for table, change in changes.items() if change.get("nuevas_o_modificadas")
            and "MIG_MOV" not in table and table not in AUTONOMOUS_TABLES]


def autonomous_rows(changes: dict) -> dict[str, int]:
    """Filas nuevas de las bitacoras autonomas desde t0."""
    return {table: len(changes[table]["nuevas_o_modificadas"]) for table in AUTONOMOUS_TABLES
            if changes.get(table, {}).get("nuevas_o_modificadas")}


def render(title: str, changes: dict, binds: dict, extra: list[str]) -> str:
    """Informe en Markdown: una seccion por tabla con las filas que cambiaron."""
    lines = [f"# {title}", "", f"Generado {datetime.now().isoformat(timespec='seconds')} contra desarrollo. Datos personales enmascarados.", "",
             f"Binds: solicitud {binds['sol']}, mora {binds['mora'].date()}, siniestro {binds.get('sin')}, ramo {binds['ram']}, desde {binds['t0']}.", ""]
    lines += extra + ["", "| Tabla | Antes | Despues | Nuevas o modificadas | Borradas o previas |", "|---|---:|---:|---:|---:|"]
    for table, change in changes.items():
        if "nuevas_o_modificadas" in change:
            lines.append(f"| {table} | {change['antes']} | {change['despues']} | {len(change['nuevas_o_modificadas'])} | {len(change['borradas_o_previas'])} |")
        else:
            lines.append(f"| {table} | - | - | {change['estado']} | |")
    for table, change in changes.items():
        if change.get("nuevas_o_modificadas") or change.get("borradas_o_previas"):
            lines += ["", f"## {table}", "", f"Columnas: {', '.join(change['columnas'])}"]
            lines += [f"- NUEVA o modificada: {' | '.join(row)}" for row in change["nuevas_o_modificadas"]]
            lines += [f"- BORRADA o previa: {' | '.join(row)}" for row in change["borradas_o_previas"]]
    return "\n".join(lines) + "\n"


def make_binds(args: argparse.Namespace, cursor) -> dict:
    """Binds del caso: solicitud, mora, siniestro, ramo y marca de tiempo inicial de la base."""
    cursor.execute("SELECT SYSDATE FROM DUAL")
    now = cursor.fetchone()[0]
    mora = datetime.strptime(args.mora, "%Y-%m-%d") if args.mora else datetime.combine(date.today() - timedelta(days=10), datetime.min.time())
    return {"sol": args.solicitud, "mora": mora, "sin": args.siniestro, "ram": CANDIDATE["ramo"], "t0": args.desde and
            datetime.strptime(args.desde, "%Y-%m-%d %H:%M:%S") or now}


def save(name: str, payload: object, text: str | None = None) -> None:
    """Guarda JSON y, si se da, el informe Markdown en la carpeta del caso."""
    OUT_DIR.mkdir(exist_ok=True)
    (OUT_DIR / f"{name}.json").write_text(json.dumps(payload, indent=1, ensure_ascii=False), encoding="utf-8")
    if text:
        (OUT_DIR / f"{name}.md").write_text(text, encoding="utf-8")


def stage_base(args: argparse.Namespace) -> int:
    """Estado actual, solo lectura."""
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        binds = make_binds(args, cursor)
        state = capture(cursor, binds)
        connection.rollback()
    save(f"base_{args.solicitud}", {"binds": {k: str(v) for k, v in binds.items()}, "estado": state})
    for table, data in state.items():
        print(f"{table[:44]:44} " + (f"{len(data['filas']):3d} filas" if "filas" in data else str(data.get("omitida") or data.get("error"))))
    return 0


def alta_parameters(binds: dict, sucursal: int) -> dict:
    """Parametros del alta de exito controlado: carga automatica de conceptos, p_confirmar N."""
    return {"p_usuario": TEST_USER, "p_nmro_slctud": binds["sol"], "p_cdgo_sucursal": sucursal,
            "p_cdgo_compania": CANDIDATE["compania"], "p_rol_usuario": None, "p_fcha_aviso": date.today().isoformat(),
            "p_fcha_mra": binds["mora"].date().isoformat(), "p_nmro_snstro": None, "p_ram_cdgo": None, "p_cdgo_ampro": None,
            "p_cdgo_causa": None, "p_vlor_slvmnto_rcbro": None, "p_direccion_inmueble": ADDRESS, "p_dias_dsfse": None,
            "p_vlor_dsfse": None, "p_conceptos": None, "p_confirmar": "N"}


def stage_rehearsal(args: argparse.Namespace) -> int:
    """Ensayo: alta sin confirmar, captura en la sesion y desde otra, ROLLBACK y verificacion de que todo volvio al inicio."""
    if not args.confirmar_ensayo:
        raise CompileError("El ensayo escribe (y deshace) en desarrollo: repite con --confirmar-ensayo")
    settings = connection_settings()
    with connect(settings) as session, connect(settings) as observer:
        cursor, other = session.cursor(), observer.cursor()
        binds = make_binds(args, cursor)
        before = capture(cursor, binds)
        for table in ("AVSOS_SNSTROS", "DDAS_VGNTES_ARRNDMNTOS"):
            if "filas" not in before[table] or before[table]["filas"]:
                raise CompileError(f"{table}: no se pudo leer o la solicitud ya tiene filas con esa mora; elige otra mora o solicitud")
        out = api.call(cursor, "PRC_REGISTRAR_SINIESTRO_API", alta_parameters(binds, args.sucursal))
        code, siniestro = out["P_CODIGO"], out["P_NMRO_SNSTRO_OUT"]
        summary = [f"Resultado del alta: codigo {code}, estado {out['P_ESTADO']}, regla {out['P_REGLA']}, mensaje: {out['P_MENSAJE']}",
                   f"Siniestro asignado: {siniestro}. Advertencias: {out['P_ADVERTENCIAS']}"]
        binds["sin"] = siniestro
        inside = capture(cursor, binds)
        elsewhere = capture(other, binds)
        session.rollback()
        after_rollback = capture(other, binds)
    changes_inside = diff(before, inside)
    seen_elsewhere, seen_after = diff(before, elsewhere), diff(before, after_rollback)
    uncommitted = not leaked_tables(seen_elsewhere)
    restored = not leaked_tables(seen_after)
    summary += [f"Segunda sesion antes del ROLLBACK ve filas nuevas: {'NO (nada se confirmo)' if uncommitted else 'SI: ALGO SE CONFIRMO, AVISAR AL DBA: ' + ', '.join(leaked_tables(seen_elsewhere))}",
                f"Despues del ROLLBACK el estado vuelve al inicial: {'SI' if restored else 'NO: REVISAR ' + ', '.join(leaked_tables(seen_after))}",
                "Bitacoras autonomas confirmadas (no se deshacen; limpieza del DBA): "
                + (", ".join(f"{t} {n} filas" for t, n in autonomous_rows(seen_after).items()) or "ninguna")]
    save(f"ensayo_alta_{args.solicitud}", {"resultado": summary, "cambios": changes_inside, "vistos_desde_otra_sesion": seen_elsewhere,
                                            "despues_del_rollback": seen_after},
         render("Ensayo del alta (con ROLLBACK)", changes_inside, binds, summary))
    print("\n".join(summary))
    return 0 if code == 0 and uncommitted and restored else 1


def stage_verify(args: argparse.Namespace) -> int:
    """Estado despues de una ejecucion real, comparado con el estado anterior leido con Flashback."""
    if not args.desde:
        raise CompileError("verificar necesita --desde 'AAAA-MM-DD HH24:MI:SS' (momento anterior a la ejecucion)")
    with connect(connection_settings()) as connection:
        cursor = connection.cursor()
        binds = make_binds(args, cursor)
        now = capture(cursor, binds)
        previous = capture(cursor, binds, flashback=args.desde)
        connection.rollback()
    # Flashback no cruza el DB link (ORA-01031): las remotas se comparan con la linea base guardada por `base`
    base_file = OUT_DIR / f"base_{args.solicitud}.json"
    base_state = json.loads(base_file.read_text(encoding="utf-8"))["estado"] if base_file.exists() else {}
    for trace in TRACES:
        if trace.remote and "filas" in base_state.get(trace.table, {}):
            # JSON devuelve listas; la captura, tuplas: sin convertir, toda fila igual se veria como cambiada
            previous[trace.table] = {**base_state[trace.table], "filas": [tuple(row) for row in base_state[trace.table]["filas"]]}
    changes = diff(previous, now)
    save(f"verificar_{args.etiqueta}", {"cambios": changes}, render(f"Verificacion {args.etiqueta}: antes (Flashback) y ahora", changes, binds, []))
    print(f"Informe: {OUT_DIR / ('verificar_' + args.etiqueta + '.md')}")
    return 0


def stage_sql(args: argparse.Namespace) -> int:
    """Escribe `trazabilidad.sql`: las mismas consultas de solo lectura, para correrlas a mano en un cliente SQL."""
    lines = ["-- Trazabilidad del caso de exito controlado de PKG_RGSTRO_SNSTROS_API. SOLO LECTURA.",
             "-- Binds: :sol (solicitud), :mora (DATE), :sin (siniestro, tras el alta), :ram ('12'), :t0 (TIMESTAMP anterior a la ejecucion).",
             "-- Para ver el estado ANTERIOR de una tabla (Flashback) agregue despues del nombre de la tabla:",
             "--   AS OF TIMESTAMP :t0     (funciona mientras haya undo; no para las tablas remotas si el enlace no lo permite)",
             "-- Las columnas con datos personales (identificaciones, nombres, direcciones) no las muestre en capturas ni informes.", ""]
    for trace in TRACES:
        lines += [f"-- {trace.table}: {trace.note}" + (" [necesita :sin]" if trace.needs_sin else ""),
                  f"SELECT * FROM {trace.table} WHERE {trace.where} FETCH FIRST {trace.limit} ROWS ONLY;", ""]
    lines += ["-- Cola de migracion al CRM (incluye lo que escriban otros usuarios del ambiente)", CRM_QUERY + ";", ""]
    OUT_DIR.mkdir(exist_ok=True)
    (OUT_DIR / "trazabilidad.sql").write_text("\n".join(lines), encoding="utf-8")
    print(f"-> {OUT_DIR / 'trazabilidad.sql'} ({len(TRACES) + 1} consultas)")
    return 0


def main() -> int:
    """Punto de entrada."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("etapa", choices=("base", "ensayo", "verificar", "sql"))
    parser.add_argument("--solicitud", type=int, default=CANDIDATE["solicitud"])
    parser.add_argument("--sucursal", type=int, default=CANDIDATE["sucursal"])
    parser.add_argument("--mora", help="AAAA-MM-DD; por defecto hoy menos 10 dias")
    parser.add_argument("--siniestro", type=int)
    parser.add_argument("--desde", help="AAAA-MM-DD HH24:MI:SS: momento inicial (verificar) y filtro de las tablas grandes")
    parser.add_argument("--etiqueta", default="etapa")
    parser.add_argument("--confirmar-ensayo", action="store_true")
    args = parser.parse_args()
    if connection_settings()["host"] != api.DEV_HOST:
        raise CompileError(f"Solo desarrollo ({api.DEV_HOST})")
    return {"base": stage_base, "ensayo": stage_rehearsal, "verificar": stage_verify, "sql": stage_sql}[args.etapa](args)


if __name__ == "__main__":
    sys.exit(main())
