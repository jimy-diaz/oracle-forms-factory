"""Prueba de consistencia sin riesgo de la consulta de PKG_RGSTRO_SNSTROS (opción 3).

`PRC_CONSULTAR_SOLICITUD` no se puede ejecutar en una transacción de solo lectura porque `PK_TERCEROS.F_NOMBRES` llega
por DB link a `PKG_API` y esa rutina escribe. Esta herramienta reproduce, en un bloque anónimo, los pasos de la consulta
que no dependen del nombre del tercero, con el mismo SQL y las mismas funciones externas que usa el paquete generado, y
compara el resultado con el aviso que ya existe en la base.

Protecciones:
- La sesión abre `SET TRANSACTION READ ONLY`: si alguna función externa escribe, falla con ORA-01456 y se informa.
- Termina con ROLLBACK. No crea ni modifica objetos. No imprime credenciales ni identificaciones de personas.

Uso: python tools/consistencia_consulta_rgstro.py [--colectivas N] [--individuales N] [--salida RUTA.json]
"""
import argparse
import json
import sys
from collections import Counter
from datetime import date, datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from factory.compile_phase import connect, connection_settings  # noqa: E402

SUCURSAL_POR_DEFECTO = 2501
COMPANIA_POR_DEFECTO = 40

MUESTRA_SQL = """
SELECT * FROM (
  SELECT a.SNA_NMRO_ITEM, a.SNA_NMRO_SNSTRO, a.SNA_NMRO_PLZA, a.SNA_CLSE_PLZA, a.SNA_RAM_CDGO,
         a.SNA_FCHA_SNSTRO, a.SNA_FCHA_AVSO, p.POL_TPOPLZA, p.POL_SUC_CDGO, p.POL_SUC_CIA_CDGO,
         ROW_NUMBER() OVER (PARTITION BY p.POL_TPOPLZA ORDER BY a.SNA_FCHA_AVSO DESC) rn
    FROM AVSOS_SNSTROS a
    JOIN AMPROS_SNSTROS m ON m.AMS_NMRO_SNSTRO = a.SNA_NMRO_SNSTRO AND m.AMS_RAM_CDGO = a.SNA_RAM_CDGO
                         AND m.AMS_CDGO_AMPRO = '01'
    JOIN PLZAS p ON p.POL_NMRO_PLZA = a.SNA_NMRO_PLZA AND p.POL_CDGO_CLSE = a.SNA_CLSE_PLZA
                AND p.POL_RAM_CDGO = a.SNA_RAM_CDGO
   WHERE a.SNA_RAM_CDGO = '12' AND a.SNA_ESTDO_SNSTRO <> '06'
     AND a.SNA_FCHA_AVSO >= DATE '2026-11-01'
     AND p.POL_TPOPLZA IN ('C', 'I'))
 WHERE (POL_TPOPLZA = 'C' AND rn <= :colectivas) OR (POL_TPOPLZA = 'I' AND rn <= :individuales)
"""

# Reproduce los pasos de PRC_ORQ_CONSULTAR_CABECERA, PRC_ORQ_CONSULTAR_FECHAS y la carga del riesgo vigente,
# sin PK_TERCEROS.F_NOMBRES. La fecha de referencia es la fecha de aviso real (simula el día del registro).
BLOQUE = """
DECLARE
  c_ramo   CONSTANT VARCHAR2(2) := '12';
  v_sol    NUMBER := :solicitud;
  v_sn     NUMBER := :siniestro;
  v_mora   DATE   := :mora;
  v_aviso  DATE   := TRUNC(:aviso);
  v_plza   NUMBER; v_clse VARCHAR2(2); v_ram VARCHAR2(2); v_simon NUMBER;
  v_tipo   VARCHAR2(1); v_estado VARCHAR2(1); v_hsta_act DATE;
  v_cuenta NUMBER; v_fecha DATE; v_prdo VARCHAR2(6); v_msg VARCHAR2(400); v_dias NUMBER;
  v_txt    VARCHAR2(400); v_x VARCHAR2(10); v_y VARCHAR2(10); v_z VARCHAR2(10);
  v_dsde_cobro DATE; v_hsta_cobro DATE; v_base DATE;
  FUNCTION ora RETURN VARCHAR2 IS BEGIN RETURN SUBSTR(REPLACE(SQLERRM, CHR(10), ' '), 1, 160); END;
BEGIN
  -- Arrendatario principal (IBUSCA_ARRENDATARIO sin nombre)
  SELECT COUNT(*) INTO v_cuenta FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = v_sol;
  IF v_cuenta = 0 THEN
    SELECT COUNT(*) INTO v_cuenta FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = v_sol;
  END IF;
  :arrendatario := CASE WHEN v_cuenta > 0 THEN 'OK' ELSE 'RECHAZO 1003 RN-073' END;

  -- Poliza de la solicitud (IBUSCA_POLIZA sin nombre) y reconciliacion por cesion
  BEGIN
    SELECT POL_NMRO_PLZA, POL_CDGO_CLSE, POL_RAM_CDGO, POL_POLIZA_SIMON
      INTO v_plza, v_clse, v_ram, v_simon
      FROM RSGOS_VGNTES, PLZAS
     WHERE RVI_NMRO_PLZA = POL_NMRO_PLZA AND RVI_CLSE_PLZA = POL_CDGO_CLSE AND RVI_RAM_CDGO = POL_RAM_CDGO
       AND RVI_NMRO_ITEM = v_sol AND ROWNUM = 1;
    :origen_poliza := 'RIESGO_VIGENTE';
  EXCEPTION WHEN NO_DATA_FOUND THEN
    BEGIN
      SELECT POL_NMRO_PLZA, POL_CDGO_CLSE, POL_RAM_CDGO, POL_POLIZA_SIMON
        INTO v_plza, v_clse, v_ram, v_simon
        FROM PLZAS, RSGOS_RCBOS
       WHERE RIR_NMRO_PLZA = POL_NMRO_PLZA AND RIR_CLSE_PLZA = POL_CDGO_CLSE AND RIR_RAM_CDGO = POL_RAM_CDGO
         AND RIR_NMRO_ITEM = v_sol
         AND RIR_FCHA_MDFCCION = (SELECT MAX(RIR_FCHA_MDFCCION) FROM RSGOS_RCBOS WHERE RIR_NMRO_ITEM = v_sol)
         AND ROWNUM = 1;
      :origen_poliza := 'RECIBOS';
    EXCEPTION WHEN NO_DATA_FOUND THEN
      :origen_poliza := 'ESTUDIO';
      v_clse := '00'; v_ram := c_ramo;
      SELECT MAX(E.SES_NMRO_PLZA) INTO v_plza FROM SLCTDES_ESTDIOS E WHERE E.SES_NMRO = v_sol;
    END;
  END;
  :poliza := v_plza;

  -- Datos de la poliza con sucursal y compania (RN-015)
  BEGIN
    SELECT POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_ACTUAL
      INTO v_tipo, v_estado, v_hsta_act
      FROM PLZAS
     WHERE POL_NMRO_PLZA = v_plza AND POL_CDGO_CLSE = v_clse AND POL_RAM_CDGO = v_ram
       AND POL_SUC_CDGO = :sucursal AND POL_SUC_CIA_CDGO = :compania;
    :rn015 := 'OK';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN :rn015 := 'RECHAZO 1004';
    WHEN TOO_MANY_ROWS THEN :rn015 := 'RECHAZO 3003';
  END;
  :tipo := v_tipo;

  -- Poliza individual vigente a la mora y con primas pagadas (RN-016, RN-017)
  :rn016 := 'NO_APLICA'; :rn017 := 'NO_APLICA';
  IF v_tipo = 'I' THEN
    :rn016 := CASE WHEN v_hsta_act <= v_mora THEN 'RECHAZO 1005' ELSE 'OK' END;
    IF v_simon IS NOT NULL THEN
      BEGIN
        v_x := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(v_simon);
        :rn017 := CASE WHEN v_x = 'N' THEN 'RECHAZO 1006' ELSE 'OK' END;
      EXCEPTION WHEN OTHERS THEN :rn017 := 'ERROR ' || ora;
      END;
    END IF;
  END IF;

  -- Poliza SIMON provisoria o anulada (RN-028)
  :rn028 := 'NO_APLICA';
  IF v_simon IS NOT NULL THEN
    BEGIN
      SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA(3, 37, 486, v_simon, v_x, v_y, v_z);
      :rn028 := CASE WHEN v_x = 'S' THEN 'RECHAZO 1008' WHEN v_z = 'S' THEN 'RECHAZO 1009' ELSE 'OK' END;
    EXCEPTION WHEN OTHERS THEN :rn028 := 'ERROR ' || ora;
    END;
  END IF;

  -- Marcas de desempleo (no bloquean)
  BEGIN
    v_x := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(v_sol);
    :desempleo := 'OK ' || v_x;
  EXCEPTION WHEN OTHERS THEN :desempleo := 'ERROR ' || ora;
  END;

  -- Fecha de pago (RN-NEW-22, RN-030), con la poliza del aviso
  BEGIN
    v_fecha := PKG_SINIESTROS.FUN_FCHA_PAGO(v_plza, v_clse, v_ram, v_prdo);
    :fecha_pago := v_fecha;
    :prdo_pago := v_prdo;
    :rn030 := CASE WHEN v_fecha IS NULL THEN 'RECHAZO 1015' ELSE 'OK' END;
  EXCEPTION WHEN OTHERS THEN :rn030 := 'ERROR ' || ora;
  END;

  -- Rango de cobro y mora propuesta (RN-NEW-23, RN-NEW-24)
  v_hsta_cobro := LAST_DAY(v_aviso);
  v_base := v_hsta_cobro - 31;
  v_dsde_cobro := v_base - TO_NUMBER(TO_CHAR(v_base, 'DD')) + 1;
  :mora_propuesta := v_dsde_cobro;

  -- Vigencia de cobro en individuales (RN-029)
  :rn029 := 'NO_APLICA';
  IF v_tipo = 'I' THEN
    SELECT MAX(POL_FCHA_HSTA_INCIAL) INTO v_fecha FROM PLZAS
     WHERE POL_NMRO_PLZA = v_plza AND POL_CDGO_CLSE = v_clse AND POL_RAM_CDGO = v_ram;
    :rn029 := CASE WHEN TO_CHAR(v_hsta_cobro, 'MMYYYY') = TO_CHAR(v_fecha, 'MMYYYY') THEN 'RECHAZO 1011 A'
                   WHEN TRUNC(v_hsta_cobro) < TRUNC(v_fecha) THEN 'RECHAZO 1011 B' ELSE 'OK' END;
  END IF;

  -- Rango de la mora respecto del dia del aviso (RN-022, RN-023, RN-024)
  :rn022 := CASE WHEN v_mora < v_aviso - 180 THEN 'RECHAZO 1012' ELSE 'OK' END;
  :rn023 := CASE WHEN v_mora > v_aviso THEN 'RECHAZO 1013' ELSE 'OK' END;
  BEGIN
    v_fecha := TRUNC(FUN_FCHA_INGRSO(v_sol, v_plza, v_clse, c_ramo, '01'));
    :rn024 := CASE WHEN TRUNC(v_mora) < v_fecha THEN 'RECHAZO 1014' ELSE 'OK' END;
  EXCEPTION WHEN OTHERS THEN :rn024 := 'ERROR ' || ora;
  END;

  -- Mora unica (RN-025, RN-026), excluyendo el propio aviso
  SELECT COUNT(*) INTO v_cuenta FROM AVSOS_SNSTROS
   WHERE SNA_NMRO_ITEM = v_sol AND SNA_FCHA_SNSTRO = v_mora AND SNA_NMRO_SNSTRO <> v_sn;
  :rn025 := CASE WHEN v_cuenta > 0 THEN 'RECHAZO 1102' ELSE 'OK' END;
  SELECT MAX(A.SNA_FCHA_SNSTRO) INTO v_fecha FROM AVSOS_SNSTROS A
    JOIN AMPROS_SNSTROS M ON A.SNA_NMRO_SNSTRO = M.AMS_NMRO_SNSTRO
   WHERE A.SNA_NMRO_ITEM = v_sol AND M.AMS_CDGO_AMPRO = '01' AND A.SNA_NMRO_SNSTRO <> v_sn
     AND A.SNA_FCHA_AVSO < :aviso;
  :rn026 := CASE WHEN v_mora <= v_fecha THEN 'RECHAZO 1103' ELSE 'OK' END;

  -- Rango ya pagado (RN-027-A): ultima coincidencia
  v_x := 'N';
  FOR r IN (SELECT L.LQT_FCHA_DSDE, L.LQT_FCHA_HSTA, V.VLQ_VLOR
              FROM LQDCNES_DTLLE L
              JOIN VLRES_LQDCION V ON V.VLQ_NMRO_SLCTUD = L.LQT_NMRO_SLCTUD AND V.VLQ_TPO_LQDCION = L.LQT_TPO_LQDCION
                                  AND V.VLQ_PRDO = L.LQT_PRDO AND V.VLQ_SERIE = L.LQT_SERIE
             WHERE L.LQT_NMRO_SLCTUD = v_sol AND L.LQT_FCHA_MRA < v_mora AND L.LQT_ESTDO_LQDCION = '03'
               AND V.VLQ_ORGEN NOT IN ('V', 'E', 'N', 'A', 'R')
             ORDER BY L.LQT_FCHA_DSDE) LOOP
    IF TRUNC(v_mora) BETWEEN TRUNC(r.LQT_FCHA_DSDE) AND TRUNC(r.LQT_FCHA_HSTA) THEN
      v_x := CASE WHEN r.VLQ_VLOR <= 0 THEN 'N' ELSE 'S' END;
    END IF;
  END LOOP;
  :rn027 := CASE WHEN v_x = 'S' THEN 'RECHAZO 1104' ELSE 'OK' END;

  -- Periodo contable y periodos (RN-NEW-80, RN-NEW-81, DA-11)
  BEGIN
    v_prdo := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(v_plza, v_clse, v_ram);
    :prdo_contable := v_prdo;
    IF v_prdo IS NOT NULL THEN
      v_dias := FU_RESTA_MES30(LAST_DAY(TO_DATE('01' || v_prdo, 'DDMMYYYY')), v_mora, v_msg);
      :periodos_round := CASE WHEN v_msg IS NULL THEN ROUND(v_dias / 30) END;
      :periodos_trunc := CASE WHEN v_msg IS NULL THEN TRUNC(v_dias / 30) END;
    END IF;
  EXCEPTION WHEN OTHERS THEN :prdo_contable := 'ERROR ' || ora;
  END;

  -- Valores del riesgo vigente del amparo basico (carga automatica, PRC_CARGAR_PERIODO_VIGENTE)
  SELECT MAX(CASE WHEN RVL_CNCPTO_VLOR = '01' THEN RVL_VLOR END), MAX(CASE WHEN RVL_CNCPTO_VLOR = '02' THEN RVL_VLOR END)
    INTO :rvl_01, :rvl_02
    FROM RSGOS_VGNTES_AVLOR
   WHERE RVL_NMRO_ITEM = v_sol AND RVL_NMRO_PLZA = v_plza AND RVL_CLSE_PLZA = v_clse AND RVL_RAM_CDGO = v_ram
     AND RVL_CDGO_AMPRO = '01';
EXCEPTION WHEN OTHERS THEN
  :fallo := ora;
END;
"""

REAL_SQL = """
SELECT MAX(CASE WHEN VSN_CNCPTO_VLOR = '01' THEN VSN_PRDOS END),
       MAX(CASE WHEN VSN_CNCPTO_VLOR = '01' THEN VSN_VLOR_AVSDO / NULLIF(VSN_PRDOS, 0) END),
       MAX(CASE WHEN VSN_CNCPTO_VLOR = '02' THEN VSN_VLOR_AVSDO / NULLIF(VSN_PRDOS, 0) END),
       MAX((SELECT MAX(SNV_FCHA_PGO) FROM SNSTROS_NUEVOS WHERE SNV_NMRO_SNSTRO = :sn))
  FROM VLRES_SNSTROS
 WHERE VSN_NMRO_SNSTRO = :sn AND VSN_RAM_CDGO = '12' AND VSN_CDGO_AMPRO = '01'
"""

TEXTO = ("arrendatario", "origen_poliza", "rn015", "tipo", "rn016", "rn017", "rn028", "desempleo", "prdo_pago",
         "rn030", "rn029", "rn022", "rn023", "rn024", "rn025", "rn026", "rn027", "prdo_contable", "fallo")
NUMERO = ("poliza", "periodos_round", "periodos_trunc", "rvl_01", "rvl_02")
FECHA = ("fecha_pago", "mora_propuesta")


def _fecha(valor: datetime | None) -> str | None:
    """Fecha ISO o None."""
    return valor.date().isoformat() if valor else None


def evaluar(cursor, fila: tuple) -> dict:
    """Ejecuta el bloque para un aviso real y lo compara con lo que quedó registrado."""
    sol, sn, plza, _clse, _ram, mora, aviso, tipo, suc, cia, _rn = fila
    salidas = {n: cursor.var(str) for n in TEXTO}
    salidas.update({n: cursor.var(float) for n in NUMERO})
    salidas.update({n: cursor.var(datetime) for n in FECHA})
    cursor.execute(BLOQUE, solicitud=sol, siniestro=sn, mora=mora, aviso=aviso,
                   sucursal=suc or SUCURSAL_POR_DEFECTO, compania=cia or COMPANIA_POR_DEFECTO, **salidas)
    r = {n: v.getvalue() for n, v in salidas.items()}
    cursor.execute(REAL_SQL, sn=sn)
    prdos_real, mensual01, mensual02, fpago_real = cursor.fetchone()
    return {
        "solicitud": sol, "siniestro": sn, "tipo_poliza": tipo,
        "mora_real": _fecha(mora), "aviso_real": _fecha(aviso),
        "poliza_real": plza, "poliza_resuelta": int(r["poliza"]) if r["poliza"] else None,
        "mora_propuesta": _fecha(r["mora_propuesta"]),
        "fecha_pago_real": _fecha(fpago_real), "fecha_pago_hoy": _fecha(r["fecha_pago"]),
        "periodos_real": prdos_real, "periodos_round_hoy": r["periodos_round"], "periodos_trunc_hoy": r["periodos_trunc"],
        "canon_mensual_real": mensual01, "canon_riesgo_hoy": r["rvl_01"],
        "cuota_mensual_real": mensual02, "cuota_riesgo_hoy": r["rvl_02"],
        **{n: r[n] for n in TEXTO if n not in ("tipo",)},
    }


def resumir(casos: list[dict]) -> dict:
    """Cuenta resultados por regla y las coincidencias contra lo registrado."""
    reglas = ("arrendatario", "rn015", "rn016", "rn017", "rn028", "rn030", "rn029", "rn022", "rn023", "rn024",
              "rn025", "rn026", "rn027", "desempleo")
    resumen = {regla: dict(Counter((c[regla] or "NULO").split(" ")[0] + (" " + c[regla].split(" ")[1]
                                   if c[regla] and c[regla].startswith("RECHAZO") else "") for c in casos))
               for regla in reglas}

    def igual(a, b, tolerancia: float = 0.5) -> bool | None:
        if a is None or b is None:
            return None
        return abs(float(a) - float(b)) <= tolerancia

    comparaciones = {
        "poliza_resuelta_igual_a_la_del_aviso": Counter(igual(c["poliza_real"], c["poliza_resuelta"]) for c in casos),
        "mora_propuesta_igual_a_la_real": Counter(c["mora_propuesta"] == c["mora_real"] for c in casos),
        "fecha_pago_hoy_igual_a_la_registrada": Counter(None if not c["fecha_pago_real"] else c["fecha_pago_hoy"] == c["fecha_pago_real"] for c in casos),
        "periodos_round_igual_al_real": Counter(igual(c["periodos_real"], c["periodos_round_hoy"]) for c in casos),
        "periodos_trunc_igual_al_real": Counter(igual(c["periodos_real"], c["periodos_trunc_hoy"]) for c in casos),
        "canon_riesgo_igual_al_mensual_real": Counter(igual(c["canon_mensual_real"], c["canon_riesgo_hoy"], 1) for c in casos),
        "cuota_riesgo_igual_a_la_mensual_real": Counter(igual(c["cuota_mensual_real"], c["cuota_riesgo_hoy"], 1) for c in casos),
        "fallo_del_bloque": Counter(bool(c["fallo"]) for c in casos),
    }
    return {"reglas": resumen, "comparaciones": {k: {str(x): n for x, n in v.items()} for k, v in comparaciones.items()}}


def main() -> None:
    """Toma la muestra, evalúa cada aviso en solo lectura y guarda el detalle y el resumen en JSON."""
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--colectivas", type=int, default=150)
    parser.add_argument("--individuales", type=int, default=40)
    parser.add_argument("--salida", type=Path, required=True)
    args = parser.parse_args()
    with connect(connection_settings()) as conexion:
        cursor = conexion.cursor()
        cursor.execute("SET TRANSACTION READ ONLY")
        cursor.execute(MUESTRA_SQL, colectivas=args.colectivas, individuales=args.individuales)
        muestra = cursor.fetchall()
        casos = [evaluar(cursor, fila) for fila in muestra]
        conexion.rollback()
    resultado = {"fecha": date.today().isoformat(), "muestra": len(casos), "resumen": resumir(casos), "casos": casos}
    args.salida.parent.mkdir(parents=True, exist_ok=True)
    args.salida.write_text(json.dumps(resultado, ensure_ascii=False, indent=2, default=str), encoding="utf-8")
    print(json.dumps(resultado["resumen"], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
