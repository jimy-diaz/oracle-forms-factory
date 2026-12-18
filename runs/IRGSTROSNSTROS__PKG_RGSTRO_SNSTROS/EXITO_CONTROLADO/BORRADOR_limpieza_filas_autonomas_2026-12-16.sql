-- BORRADOR para el DBA. NO lo ejecuta la fabrica.
-- Limpieza de las filas autonomas que dejaron los ensayos con ROLLBACK del 2026-12-16 en DEV (10.1.2.76, esquema ADMSISA).
-- Las escriben CO532_PK_INTEGRACION_SAI y el trigger CO532_TR_SINCRONIZA_SINIESTRO en transaccion autonoma, por eso el ROLLBACK
-- del ensayo no las deshace. Cada seccion: paso 1 cuenta (debe dar el numero indicado), paso 2 borra (debe informar el mismo numero;
-- si no, ROLLBACK), paso 3 COMMIT.
--
-- NO TOCAR (son legitimas, de operaciones reales con COMMIT):
--   * Siniestros reales de la campana con newman de hoy: 2026101512 a 2026101516 (altas de las 09:38 y anulaciones de las 09:44).
--     Sus filas en CO532_AUD_DIST (DATOS ALISTAMIENTO de las 09:38:43 a las 09:38:50, trigger CO532_TR_SINCRONIZA_SINIESTRO,
--     distribucion de cobranza de las 09:40 y de las 09:44) y en CO532_AUD_INTEGR_SINIESTRO_SAI (ID 1658632 a 1658638).
--   * Los siniestros 2026101509 a 2026101511 del 2026-12-14 y las filas ID 1658572 a 1658578 (no son de la fabrica).
--   * El numero 2026101512 se uso primero en los ensayos de la campana (se deshizo) y despues lo uso el alta real de las 09:38:43:
--     por eso la seccion 1 se limita por COD_AUD y por hora, no solo por siniestro.

-- ==================================================================================================================================
-- 0. COMPROBACION PREVIA (solo lectura): el siniestro 2026101517 no existe y los 5 reales si.
-- ==================================================================================================================================
-- Debe devolver 0 y 5.
SELECT (SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = 2026101517) AS avisos_2026101517,
       (SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO BETWEEN 2026101512 AND 2026101516) AS avisos_reales
  FROM DUAL;

-- ==================================================================================================================================
-- 1. ENSAYOS DE LA CAMPANA ciclo_siniestro (09:11 a 09:31), siniestro 2026101512 que luego uso el alta real. Todo con ROLLBACK.
--    Dos ensayos de 5 cadenas: 10 filas en CO532_AUD_DIST y 13 en CO532_AUD_INTEGR_SINIESTRO_SAI.
-- ==================================================================================================================================
-- 1.a Paso 1: debe devolver 10.
SELECT COUNT(*)
  FROM CO532_AUD_DIST
 WHERE COD_AUD BETWEEN 223539704 AND 223539725
   AND SINIESTRO_COD_SIN = 2026101512
   AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
   AND FECHA >= TO_DATE('2026-12-16 09:11:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA <  TO_DATE('2026-12-16 09:35:00', 'YYYY-MM-DD HH24:MI:SS');
-- 1.a Paso 2: debe informar "10 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_DIST
--  WHERE COD_AUD BETWEEN 223539704 AND 223539725
--    AND SINIESTRO_COD_SIN = 2026101512
--    AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
--    AND FECHA >= TO_DATE('2026-12-16 09:11:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA <  TO_DATE('2026-12-16 09:35:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- 1.b Paso 1: debe devolver 13.
SELECT COUNT(*)
  FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI BETWEEN 1658619 AND 1658631
   AND SINIESTRO_SAI = 2026101512
   AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
   AND FECHA_REPLICA >= TO_DATE('2026-12-16 09:11:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA_REPLICA <  TO_DATE('2026-12-16 09:35:00', 'YYYY-MM-DD HH24:MI:SS');
-- 1.b Paso 2: debe informar "13 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI
--  WHERE ID_INT_SIN_SAI BETWEEN 1658619 AND 1658631
--    AND SINIESTRO_SAI = 2026101512
--    AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
--    AND FECHA_REPLICA >= TO_DATE('2026-12-16 09:11:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA_REPLICA <  TO_DATE('2026-12-16 09:35:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- ==================================================================================================================================
-- 2. ENSAYOS DE ALTA DE LAS 10:22 A LAS 10:56 (semillas, D-8, D-23 y mediciones de alta con riesgo vigente), siniestro 2026101517,
--    que no existe. Todo con ROLLBACK. 9 filas en CO532_AUD_DIST y 1 en CO532_AUD_INTEGR_SINIESTRO_SAI.
-- ==================================================================================================================================
-- 2.a Paso 1: debe devolver 9.
SELECT COUNT(*)
  FROM CO532_AUD_DIST
 WHERE COD_AUD BETWEEN 223539897 AND 223539906
   AND SINIESTRO_COD_SIN = 2026101517
   AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
   AND FECHA >= TO_DATE('2026-12-16 10:20:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA <  TO_DATE('2026-12-16 11:00:00', 'YYYY-MM-DD HH24:MI:SS');
-- 2.a Paso 2: debe informar "9 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_DIST
--  WHERE COD_AUD BETWEEN 223539897 AND 223539906
--    AND SINIESTRO_COD_SIN = 2026101517
--    AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
--    AND FECHA >= TO_DATE('2026-12-16 10:20:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA <  TO_DATE('2026-12-16 11:00:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- 2.b Paso 1: debe devolver 1.
SELECT COUNT(*)
  FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI = 1658639
   AND SINIESTRO_SAI = 2026101517
   AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
   AND FECHA_REPLICA >= TO_DATE('2026-12-16 10:20:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA_REPLICA <  TO_DATE('2026-12-16 10:30:00', 'YYYY-MM-DD HH24:MI:SS');
-- 2.b Paso 2: debe informar "1 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI
--  WHERE ID_INT_SIN_SAI = 1658639
--    AND SINIESTRO_SAI = 2026101517
--    AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
--    AND FECHA_REPLICA >= TO_DATE('2026-12-16 10:20:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA_REPLICA <  TO_DATE('2026-12-16 10:30:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- ==================================================================================================================================
-- 3. PENDIENTE DE LA SECCION 14 DEL 2026-12-14 (ensayos de anulacion, OPCIONAL): 4 filas en CO532_AUD_INTEGR_SINIESTRO_SAI.
--    Se comprobo hoy que siguen ahi (ID 1658579 a 1658582). La seccion 13 ya esta limpia (0 filas).
--    El detalle y los DELETE estan en BORRADOR_limpieza_exito_controlado.sql, seccion 14.
-- ==================================================================================================================================

-- ==================================================================================================================================
-- 4. COMPROBACION FINAL (solo lectura)
-- ==================================================================================================================================
-- Debe devolver 0 y 0: no quedan filas de ensayo de hoy.
SELECT (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE SINIESTRO_COD_SIN = 2026101517) AS aud_dist_2026101517,
       (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE COD_AUD BETWEEN 223539704 AND 223539725 AND SINIESTRO_COD_SIN = 2026101512
           AND FECHA < TO_DATE('2026-12-16 09:35:00', 'YYYY-MM-DD HH24:MI:SS')) AS aud_dist_campana
  FROM DUAL;
-- Debe seguir devolviendo 5 y 7: las filas reales de 2026101512 a 2026101516 no se tocaron
-- (5 de DATOS ALISTAMIENTO del alta y 7 del trigger CO532_TR_SINCRONIZA_SINIESTRO a las 09:38 y 09:44).
SELECT (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE SINIESTRO_COD_SIN BETWEEN 2026101512 AND 2026101516 AND FUNCION = 'DATOS ALISTAMIENTO'
           AND FECHA >= TO_DATE('2026-12-16 09:38:00', 'YYYY-MM-DD HH24:MI:SS')
           AND FECHA <  TO_DATE('2026-12-16 09:39:00', 'YYYY-MM-DD HH24:MI:SS')) AS reales_alta,
       (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE SINIESTRO_COD_SIN BETWEEN 2026101512 AND 2026101516 AND FUNCION = 'CO532_TR_SINCRONIZA_SINIESTRO') AS reales_trigger
  FROM DUAL;
