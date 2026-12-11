-- Trazabilidad del lote de 5 altas con COMMIT (DEV, mora 2026-11-23). SOLO LECTURA.
-- Solicitudes: 11520574, 4616379, 923872, 11712225, 6589366. Linea base (T0) tomada el 2026-12-03 10:13:55: base_<solicitud>.json.
-- Reemplace :t0 por TIMESTAMP '2026-12-03 10:13:55' para las consultas con Flashback. No muestre columnas con datos personales.

-- 0. Estado previo a la limpieza y a las altas: las 10 filas autonomas de los ensayos (deben seguir ahi hasta que la persona las limpie).
SELECT COUNT(*) filas_ensayo FROM co532_aud_dist
 WHERE siniestro_cod_sin = 2026101490 AND cod_aud BETWEEN 223539069 AND 223539078
   AND funcion = 'DATOS ALISTAMIENTO' AND paso = 99 AND hist_distr_cod_his_dis = -1;               -- 10 antes de limpiar, 0 despues

-- 1. Siniestro que recibio cada solicitud (CREATE del aviso).
SELECT sna_nmro_item solicitud, sna_nmro_snstro siniestro, sna_estdo_snstro estado, sna_estdo_pgo pago, sna_vlor_avsdo avisado,
       sna_usrio usuario, TO_CHAR(sna_fcha_mdfccion,'YYYY-MM-DD HH24:MI:SS') modificado
  FROM avsos_snstros
 WHERE sna_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366) AND sna_fcha_snstro = DATE '2026-11-23'
 ORDER BY sna_nmro_snstro;

-- 2. CREATE por tabla y por solicitud (esperado: 1 deuda, 1 aviso, 1 amparo, N conceptos, N valores de deuda, N arrendatarios, 1 cola de nuevos).
SELECT 'DDAS_VGNTES_ARRNDMNTOS' tabla, dva_nmro_slctud solicitud, COUNT(*) filas FROM ddas_vgntes_arrndmntos
 WHERE dva_nmro_slctud IN (11520574, 4616379, 923872, 11712225, 6589366) AND dva_fcha_mra = DATE '2026-11-23' GROUP BY dva_nmro_slctud
UNION ALL SELECT 'AMPROS_SNSTROS', ams_nmro_item, COUNT(*) FROM ampros_snstros
 WHERE ams_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366) AND ams_fcha_mra = DATE '2026-11-23' GROUP BY ams_nmro_item
UNION ALL SELECT 'VLRES_DDAS', vld_nmro_slctud, COUNT(*) FROM vlres_ddas
 WHERE vld_nmro_slctud IN (11520574, 4616379, 923872, 11712225, 6589366) AND vld_fcha_mra = DATE '2026-11-23' GROUP BY vld_nmro_slctud
UNION ALL SELECT 'DDAS_ARRNDTRIOS', dar_nmro_slctud, COUNT(*) FROM ddas_arrndtrios
 WHERE dar_nmro_slctud IN (11520574, 4616379, 923872, 11712225, 6589366) AND dar_fcha_mra = DATE '2026-11-23' GROUP BY dar_nmro_slctud
UNION ALL SELECT 'SNSTROS_NUEVOS', snv_nmro_item, COUNT(*) FROM snstros_nuevos
 WHERE snv_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366) AND snv_fcha_mra = DATE '2026-11-23' GROUP BY snv_nmro_item
UNION ALL SELECT 'MVNTOS_RSRVA (esperado 0)', mre_nmro_item, COUNT(*) FROM mvntos_rsrva
 WHERE mre_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366) AND mre_fcha_mra = DATE '2026-11-23' GROUP BY mre_nmro_item
ORDER BY 1, 2;

-- 3. CREATE de los conceptos por siniestro (reemplace los numeros por los de la consulta 1).
SELECT vsn_nmro_snstro siniestro, vsn_cncpto_vlor concepto, vsn_vlor_avsdo avisado, vsn_vlor_cnsttdo constituido
  FROM vlres_snstros
 WHERE vsn_ram_cdgo = '12' AND vsn_nmro_snstro IN (SELECT sna_nmro_snstro FROM avsos_snstros
        WHERE sna_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366) AND sna_fcha_snstro = DATE '2026-11-23')
 ORDER BY 1, 2;

-- 4. UPDATE del consecutivo del ramo: sube en 5 respecto de 2026101489 (si nadie mas dio altas).
SELECT nms_ultmo_snstro_asgndo FROM nmrcion_snstros WHERE nms_ram_cdgo = '12';

-- 5. Colas del CRM por siniestro (MIG_*: no usar MIG_MOVIMIENTOS_CRM, trae movimientos de otros procesos).
SELECT 'MIG_AVSOS_SNSTROS' tabla, sna_nmro_snstro siniestro, COUNT(*) filas FROM mig_avsos_snstros
 WHERE sna_nmro_snstro IN (SELECT sna_nmro_snstro FROM avsos_snstros WHERE sna_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366)
        AND sna_fcha_snstro = DATE '2026-11-23') GROUP BY sna_nmro_snstro
UNION ALL SELECT 'MIG_AMPROS_SNSTROS', ams_nmro_snstro, COUNT(*) FROM mig_ampros_snstros
 WHERE ams_nmro_snstro IN (SELECT sna_nmro_snstro FROM avsos_snstros WHERE sna_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366)
        AND sna_fcha_snstro = DATE '2026-11-23') GROUP BY ams_nmro_snstro
UNION ALL SELECT 'MIG_VLRES_SNSTROS', vsn_nmro_snstro, COUNT(*) FROM mig_vlres_snstros
 WHERE vsn_nmro_snstro IN (SELECT sna_nmro_snstro FROM avsos_snstros WHERE sna_nmro_item IN (11520574, 4616379, 923872, 11712225, 6589366)
        AND sna_fcha_snstro = DATE '2026-11-23') GROUP BY vsn_nmro_snstro
ORDER BY 1, 2;

-- 6. Remotas (PSAI_PSAIJ): deuda del cliente por solicitud. Sin Flashback; compare con base_<solicitud>.json.
SELECT numero_obligacion solicitud, numero_siniestro siniestro, secuencia_deuda, estado_siniestro, estado_pago, ultima_mora
  FROM deudas_clientes
 WHERE numero_obligacion IN (11520574, 4616379, 923872, 11712225, 6589366) AND fecha_inicio_siniestro = DATE '2026-11-23'
 ORDER BY numero_siniestro;
SELECT d.numero_obligacion solicitud, COUNT(r.secuencia_deuda) deudores
  FROM deudas_clientes d INNER JOIN deudores r ON r.secuencia_deuda = d.secuencia_deuda
 WHERE d.numero_obligacion IN (11520574, 4616379, 923872, 11712225, 6589366) AND d.fecha_inicio_siniestro = DATE '2026-11-23'
 GROUP BY d.numero_obligacion;                                                                       -- debe igualar los arrendatarios de la consulta 2

-- 7. Bitacora autonoma de cobranza: 1 fila "DATOS ALISTAMIENTO" por alta dentro de la transaccion y la distribucion minutos despues.
SELECT siniestro_cod_sin siniestro, funcion, paso, COUNT(*) filas, MIN(cod_aud) desde_cod, MAX(cod_aud) hasta_cod,
       TO_CHAR(MIN(fecha),'HH24:MI:SS') primera, TO_CHAR(MAX(fecha),'HH24:MI:SS') ultima
  FROM co532_aud_dist
 WHERE fecha >= TIMESTAMP '2026-12-03 10:13:55' AND siniestro_cod_sin BETWEEN 2026101490 AND 2026101494
 GROUP BY siniestro_cod_sin, funcion, paso ORDER BY 1, MIN(cod_aud);
SELECT COUNT(*) errores_sincronizacion FROM co532_aud_integr_siniestro_sai WHERE fecha_replica >= TIMESTAMP '2026-12-03 10:13:55';

-- 8. Quien escribio y cuando (linea de tiempo del COMMIT por solicitud).
SELECT dva_nmro_slctud solicitud, dva_usrio usuario, TO_CHAR(dva_fcha_mdfccion,'HH24:MI:SS') hora
  FROM ddas_vgntes_arrndmntos
 WHERE dva_nmro_slctud IN (11520574, 4616379, 923872, 11712225, 6589366) AND dva_fcha_mra = DATE '2026-11-23'
 ORDER BY dva_fcha_mdfccion;
