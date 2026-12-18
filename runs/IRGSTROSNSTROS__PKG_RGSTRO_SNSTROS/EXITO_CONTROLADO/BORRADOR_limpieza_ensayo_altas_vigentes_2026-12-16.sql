-- BORRADOR para el DBA. NO lo ejecuta la fabrica.
-- Limpieza de las filas autonomas del ENSAYO con ROLLBACK de la campana altas_vigentes (2026-12-16, 11:34 a 11:38), en DEV (10.1.2.76, ADMSISA).
-- Las escribe CO532_PK_INTEGRACION_SAI y el trigger CO532_TR_SINCRONIZA_SINIESTRO en transaccion autonoma, por eso el ROLLBACK no las deshizo.
-- Cada seccion: paso 1 cuenta (debe dar el numero indicado), paso 2 borra (debe informar el mismo numero; si no, ROLLBACK), paso 3 COMMIT.
--
-- ATENCION: el siniestro 2026101517 lo uso primero el ensayo (se deshizo) y despues el alta real A1 de las 11:45:40.
-- Por eso se borra por COD_AUD / ID exactos y por hora (antes de las 11:40), nunca solo por siniestro.
--
-- NO TOCAR (legitimas de la corrida real con newman, 11:45 a 11:52):
--   * CO532_AUD_DIST: COD_AUD 223539918 a 223539923 (DATOS ALISTAMIENTO de los 6 siniestros 2026101517 a 2026101522),
--     223539924 y 223540079 a 223540081 (trigger CO532_TR_SINCRONIZA_SINIESTRO) y las filas de la distribucion de cobranza.
--   * CO532_AUD_INTEGR_SINIESTRO_SAI: ID 1658644 a 1658647.

-- ====================================================================================================================================
-- 0. COMPROBACION PREVIA (solo lectura). Debe devolver 6 avisos reales (2026101517 a 2026101522).
-- ====================================================================================================================================
SELECT COUNT(*) AS avisos_reales FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO BETWEEN 2026101517 AND 2026101522;

-- ====================================================================================================================================
-- 1. CO532_AUD_DIST: 6 filas del ensayo (siniestro 2026101517, 11:34:39 a 11:37:43)
-- ====================================================================================================================================
-- Paso 1: debe devolver 6.
SELECT COUNT(*)
  FROM CO532_AUD_DIST
 WHERE COD_AUD IN (223539908, 223539909, 223539910, 223539911, 223539914, 223539916)
   AND SINIESTRO_COD_SIN = 2026101517
   AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
   AND FECHA >= TO_DATE('2026-12-16 11:30:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA <  TO_DATE('2026-12-16 11:40:00', 'YYYY-MM-DD HH24:MI:SS');
-- Paso 2: debe informar "6 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_DIST
--  WHERE COD_AUD IN (223539908, 223539909, 223539910, 223539911, 223539914, 223539916)
--    AND SINIESTRO_COD_SIN = 2026101517
--    AND FUNCION = 'DATOS ALISTAMIENTO' AND PASO = 99 AND HIST_DISTR_COD_HIS_DIS = -1
--    AND FECHA >= TO_DATE('2026-12-16 11:30:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA <  TO_DATE('2026-12-16 11:40:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- ====================================================================================================================================
-- 2. CO532_AUD_INTEGR_SINIESTRO_SAI: 4 filas del ensayo (siniestro 2026101517, 11:36:21 a 11:37:51)
-- ====================================================================================================================================
-- Paso 1: debe devolver 4.
SELECT COUNT(*)
  FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI BETWEEN 1658640 AND 1658643
   AND SINIESTRO_SAI = 2026101517
   AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
   AND FECHA_REPLICA >= TO_DATE('2026-12-16 11:30:00', 'YYYY-MM-DD HH24:MI:SS')
   AND FECHA_REPLICA <  TO_DATE('2026-12-16 11:40:00', 'YYYY-MM-DD HH24:MI:SS');
-- Paso 2: debe informar "4 rows deleted"; si no, ROLLBACK.
-- DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI
--  WHERE ID_INT_SIN_SAI BETWEEN 1658640 AND 1658643
--    AND SINIESTRO_SAI = 2026101517
--    AND PROCESO = 'actualizar_siniestros' AND SQL_CODE = -4092
--    AND FECHA_REPLICA >= TO_DATE('2026-12-16 11:30:00', 'YYYY-MM-DD HH24:MI:SS')
--    AND FECHA_REPLICA <  TO_DATE('2026-12-16 11:40:00', 'YYYY-MM-DD HH24:MI:SS');
-- COMMIT;

-- ====================================================================================================================================
-- 3. COMPROBACION FINAL (solo lectura)
-- ====================================================================================================================================
-- Debe devolver 0 y 0: no quedan filas del ensayo.
SELECT (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE SINIESTRO_COD_SIN = 2026101517 AND FUNCION = 'DATOS ALISTAMIENTO'
           AND FECHA < TO_DATE('2026-12-16 11:40:00', 'YYYY-MM-DD HH24:MI:SS')
           AND FECHA >= TO_DATE('2026-12-16 11:30:00', 'YYYY-MM-DD HH24:MI:SS')) AS aud_dist_ensayo,
       (SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI
         WHERE ID_INT_SIN_SAI BETWEEN 1658640 AND 1658643) AS integr_ensayo
  FROM DUAL;
-- Debe seguir devolviendo 6 y 4: las filas reales de la corrida con newman no se tocaron
-- (6 DATOS ALISTAMIENTO de las 11:45 y 4 de integracion, ID 1658644 a 1658647).
SELECT (SELECT COUNT(*) FROM CO532_AUD_DIST
         WHERE COD_AUD BETWEEN 223539918 AND 223539923 AND FUNCION = 'DATOS ALISTAMIENTO') AS reales_alistamiento,
       (SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI
         WHERE ID_INT_SIN_SAI BETWEEN 1658644 AND 1658647) AS reales_integracion
  FROM DUAL;
