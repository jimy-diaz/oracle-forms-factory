-- Verificacion de las 3 altas con COMMIT de las ramas corregidas (DEV, mora 2026-11-23). SOLO LECTURA.
-- Solicitudes: 969696963 (nunca asegurada, 01 digitado), 11209572 (RE01 digitado), 11178721 (retirada con estudio). Linea base 2026-12-03 15:37:32.

-- 1. Avisos creados y su estado.
SELECT sna_nmro_item solicitud, sna_nmro_snstro siniestro, sna_estdo_snstro estado, sna_estdo_pgo pago, sna_vlor_avsdo avisado, sna_vlor_cnsttdo constituido
  FROM avsos_snstros
 WHERE sna_nmro_item IN (969696963, 11209572, 11178721) AND sna_fcha_snstro = DATE '2026-11-23'
 ORDER BY sna_nmro_snstro;

-- 2. Conceptos: el digitado guarda el total = mensual x periodos (DA-33). Esperado: 969696963 01 = 1.000.000; 11209572 RE01 = 2.000.000.
SELECT a.sna_nmro_item solicitud, v.vsn_nmro_snstro siniestro, v.vsn_cncpto_vlor concepto, v.vsn_prdos periodos, v.vsn_vlor_avsdo avisado, v.vsn_vlor_cnsttdo constituido
  FROM vlres_snstros v
 INNER JOIN avsos_snstros a ON a.sna_nmro_snstro = v.vsn_nmro_snstro AND a.sna_ram_cdgo = v.vsn_ram_cdgo
 WHERE a.sna_nmro_item IN (969696963, 11209572, 11178721) AND a.sna_fcha_snstro = DATE '2026-11-23'
 ORDER BY 2, 3;

-- 3. Amparo fijado en el alta con conceptos digitados (DA-34). Esperado: 01 en las 3.
SELECT ams_nmro_item solicitud, ams_nmro_snstro siniestro, ams_cdgo_ampro amparo, ams_cdgo_causa causa, ams_vlor_avsdo avisado
  FROM ampros_snstros
 WHERE ams_nmro_item IN (969696963, 11209572, 11178721) AND ams_fcha_mra = DATE '2026-11-23';

-- 4. Sin liquidacion para el canon digitado sin periodos (DA-35). Esperado: 0 filas.
SELECT COUNT(*) liquidaciones FROM lqdcnes_dtlle WHERE lqt_nmro_slctud IN (969696963, 11209572, 11178721) AND lqt_fcha_mra = DATE '2026-11-23';

-- 5. Filas por tabla y solicitud.
SELECT 'DDAS_VGNTES_ARRNDMNTOS' tabla, dva_nmro_slctud solicitud, COUNT(*) filas FROM ddas_vgntes_arrndmntos
 WHERE dva_nmro_slctud IN (969696963, 11209572, 11178721) AND dva_fcha_mra = DATE '2026-11-23' GROUP BY dva_nmro_slctud
UNION ALL SELECT 'VLRES_DDAS', vld_nmro_slctud, COUNT(*) FROM vlres_ddas
 WHERE vld_nmro_slctud IN (969696963, 11209572, 11178721) AND vld_fcha_mra = DATE '2026-11-23' GROUP BY vld_nmro_slctud
UNION ALL SELECT 'DDAS_ARRNDTRIOS', dar_nmro_slctud, COUNT(*) FROM ddas_arrndtrios
 WHERE dar_nmro_slctud IN (969696963, 11209572, 11178721) AND dar_fcha_mra = DATE '2026-11-23' GROUP BY dar_nmro_slctud
UNION ALL SELECT 'SNSTROS_NUEVOS', snv_nmro_item, COUNT(*) FROM snstros_nuevos
 WHERE snv_nmro_item IN (969696963, 11209572, 11178721) AND snv_fcha_mra = DATE '2026-11-23' GROUP BY snv_nmro_item
UNION ALL SELECT 'SLCTDES_ENVIAR_AREAS (desde la base)', sea_nmro_slctud, COUNT(*) FROM slctdes_enviar_areas
 WHERE sea_nmro_slctud IN (969696963, 11209572, 11178721) GROUP BY sea_nmro_slctud
UNION ALL SELECT 'DIRECCIONES (total, comparar con la base)', di_solicitud, COUNT(*) FROM direcciones
 WHERE di_solicitud IN (969696963, 11209572, 11178721) GROUP BY di_solicitud
ORDER BY 1, 2;

-- 6. Remota: deuda del cliente.
SELECT numero_obligacion solicitud, numero_siniestro siniestro, secuencia_deuda, estado_siniestro, estado_pago
  FROM deudas_clientes
 WHERE numero_obligacion IN (969696963, 11209572, 11178721) AND fecha_inicio_siniestro = DATE '2026-11-23';

-- 7. Cobranza por siniestro (fila "DATOS ALISTAMIENTO" de la transaccion y la distribucion).
SELECT siniestro_cod_sin siniestro, COUNT(*) filas, SUM(CASE WHEN funcion = 'DATOS ALISTAMIENTO' THEN 1 ELSE 0 END) alistamiento,
       SUM(CASE WHEN funcion = 'EXITOSO' THEN 1 ELSE 0 END) exitoso
  FROM co532_aud_dist
 WHERE siniestro_cod_sin IN (SELECT sna_nmro_snstro FROM avsos_snstros WHERE sna_nmro_item IN (969696963, 11209572, 11178721) AND sna_fcha_snstro = DATE '2026-11-23')
 GROUP BY siniestro_cod_sin ORDER BY 1;

-- 8. Consecutivo del ramo.
SELECT nms_ultmo_snstro_asgndo FROM nmrcion_snstros WHERE nms_ram_cdgo = '12';

-- 9. Linea de tiempo: quien escribio el aviso y la deuda, y a que hora.
SELECT a.sna_nmro_snstro siniestro, a.sna_nmro_item solicitud, a.sna_usrio usuario_aviso, TO_CHAR(a.sna_fcha_mdfccion, 'HH24:MI:SS') hora_aviso,
       d.dva_usrio usuario_deuda, TO_CHAR(d.dva_fcha_mdfccion, 'HH24:MI:SS') hora_deuda
  FROM avsos_snstros a
 INNER JOIN ddas_vgntes_arrndmntos d ON d.dva_nmro_slctud = a.sna_nmro_item AND d.dva_fcha_mra = a.sna_fcha_snstro
 WHERE a.sna_nmro_item IN (969696963, 11209572, 11178721) AND a.sna_fcha_snstro = DATE '2026-11-23'
 ORDER BY a.sna_nmro_snstro;

-- 10. Errores de sincronizacion con cobranza desde la linea base (ORA-04092 solo aparece al actualizar un aviso ya creado).
SELECT COUNT(*) errores FROM co532_aud_integr_siniestro_sai WHERE fecha_replica >= TIMESTAMP '2026-12-03 15:37:32';
