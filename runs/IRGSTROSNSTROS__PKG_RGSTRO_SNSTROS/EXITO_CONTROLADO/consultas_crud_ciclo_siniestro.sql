-- Consultas para identificar las operaciones CRUD del ciclo de un siniestro de PKG_RGSTRO_SNSTROS (alta, borrar concepto, anular).
-- SOLO LECTURA. Binds: :sol (solicitud), :mora (DATE), :sin (siniestro), :ram ('12'), :t0 (TIMESTAMP anterior al paso).
-- Secciones A, B, C, D, F y la consulta de AS OF de E se ejecutaron en DEV el 2026-12-03 contra el siniestro 2026101488 (sin errores).
-- G, H e I no se corrieron literalmente: usan las mismas columnas que tools/trazar_exito_controlado.py. No muestre columnas con datos personales.
-- Nota: DIRECCIONES de la solicitud 11648823 tiene 1 fila que no escribio el alta (el paquete solo inserta con REQUIERE_DIRECCION = S).
-- Las columnas exactas por tabla y sus filtros estan en tools/trazar_exito_controlado.py (TRACES) y trazabilidad.sql.

-- A. CREATE: conteo de filas del siniestro por tabla (despues del alta). Esperado para una retirada sin estudio con RE01+RE02:
--    DDAS_VGNTES_ARRNDMNTOS 1, AVSOS_SNSTROS 1, AMPROS_SNSTROS 1, VLRES_SNSTROS 2, VLRES_DDAS 2, DDAS_ARRNDTRIOS = arrendatarios, SNSTROS_NUEVOS 1
SELECT 'DDAS_VGNTES_ARRNDMNTOS' tabla, COUNT(*) filas FROM ddas_vgntes_arrndmntos WHERE dva_nmro_slctud = :sol AND dva_fcha_mra = :mora
UNION ALL SELECT 'AVSOS_SNSTROS', COUNT(*) FROM avsos_snstros WHERE sna_nmro_snstro = :sin AND sna_ram_cdgo = :ram
UNION ALL SELECT 'AMPROS_SNSTROS', COUNT(*) FROM ampros_snstros WHERE ams_nmro_snstro = :sin AND ams_ram_cdgo = :ram
UNION ALL SELECT 'VLRES_SNSTROS', COUNT(*) FROM vlres_snstros WHERE vsn_nmro_snstro = :sin AND vsn_ram_cdgo = :ram
UNION ALL SELECT 'VLRES_DDAS', COUNT(*) FROM vlres_ddas WHERE vld_nmro_slctud = :sol AND vld_fcha_mra = :mora
UNION ALL SELECT 'DDAS_ARRNDTRIOS', COUNT(*) FROM ddas_arrndtrios WHERE dar_nmro_slctud = :sol AND dar_fcha_mra = :mora
UNION ALL SELECT 'SNSTROS_NUEVOS', COUNT(*) FROM snstros_nuevos WHERE snv_nmro_item = :sol AND snv_fcha_mra = :mora
UNION ALL SELECT 'DIRECCIONES', COUNT(*) FROM direcciones WHERE di_solicitud = :sol
UNION ALL SELECT 'MVNTOS_RSRVA', COUNT(*) FROM mvntos_rsrva WHERE mre_nmro_item = :sol AND mre_fcha_mra = :mora
UNION ALL SELECT 'MIG_AVSOS_SNSTROS', COUNT(*) FROM mig_avsos_snstros WHERE sna_nmro_snstro = :sin
UNION ALL SELECT 'MIG_VLRES_SNSTROS', COUNT(*) FROM mig_vlres_snstros WHERE vsn_nmro_snstro = :sin;

-- B. UPDATE de estado (anulacion) y su historia: el aviso y la deuda guardan el estado anterior en tablas de historia.
SELECT sna_estdo_snstro, sna_estdo_pgo, sna_fcha_estdo, sna_vlor_avsdo, sna_usrio, sna_fcha_mdfccion
  FROM avsos_snstros WHERE sna_nmro_snstro = :sin AND sna_ram_cdgo = :ram;                              -- 01/00 alta; 06/02 anulado
SELECT * FROM estdos_snstros WHERE esn_nmro_slctud = :sol AND esn_fcha_snstro = :mora;                  -- +1 fila por cada cambio de estado
SELECT * FROM estdos_ddas_vgntes WHERE edv_nmro_slctud = :sol AND edv_fcha_mra = :mora;                 -- historia de la deuda (01 -> 04)

-- C. DELETE de concepto: la fila desaparece de VLRES_SNSTROS y VLRES_DDAS y queda su imagen en las tablas de historia.
--    OJO: HVS_FCHA_MDFCCION y VLD_FCHA_MDFCCION conservan la fecha de la fila ORIGINAL (para 2026101488 es la del alta, 16:13:58),
--    no el momento del borrado. La hora del DELETE se ve en el UPDATE del aviso (SNA_VLOR_AVSDO baja) o en CO532_AUD_DIST.
SELECT hvs_oprcion, hvs_fcha_mdfccion, hvs_usrio FROM hstrco_vlres_snstros WHERE hvs_nmro_snstro = :sin;  -- HVS_OPRCION: I, U o D
SELECT vld_oprcion, vld_fcha_mdfccion FROM vlres_ddas_img WHERE vld_nmro_slctud = :sol AND vld_fcha_mra = :mora; -- VLD_OPRCION = D

-- D. Operacion que vio el CRM por cada tabla (I, U, D) desde el inicio del paso.
SELECT nombre_tabla, operacion, estado, COUNT(*) n FROM mig_movimientos_crm WHERE fecha_insert >= :t0
 GROUP BY nombre_tabla, operacion, estado ORDER BY 1, 2, 3;

-- E. Estado ANTERIOR de cualquier tabla local (Flashback) para separar INSERT de UPDATE: agregue AS OF TIMESTAMP :t0 al FROM.
--    Ejemplo: filas del aviso que existian antes del paso.
SELECT sna_nmro_snstro, sna_estdo_snstro FROM avsos_snstros AS OF TIMESTAMP :t0 WHERE sna_nmro_item = :sol AND sna_fcha_snstro = :mora;

-- F. Consecutivo del ramo (update de NMRCION_SNSTROS en el alta): el ultimo asignado sube en 1 con cada alta confirmada.
SELECT nms_ultmo_snstro_asgndo FROM nmrcion_snstros WHERE nms_ram_cdgo = :ram;

-- G. Bitacora autonoma: se confirma aunque haya ROLLBACK. Filtrar por fecha y rango de COD_AUD, no solo por siniestro.
SELECT cod_aud, fecha, siniestro_cod_sin, funcion, paso FROM co532_aud_dist WHERE fecha >= :t0 ORDER BY cod_aud;
SELECT * FROM co532_aud_integr_siniestro_sai WHERE fecha_replica >= :t0;                                -- ORA-04092 de la sincronizacion

-- H. Remotas (PSAI_PSAIJ): no admiten Flashback; compare contra base_<solicitud>.json (trazar_exito_controlado.py base / verificar).
SELECT secuencia_deuda, numero_siniestro, estado_siniestro, estado_pago, ultima_mora
  FROM deudas_clientes WHERE numero_obligacion = :sol AND fecha_inicio_siniestro = :mora;

-- I. Quien escribio (usuario y hora) en cada tabla del siniestro, para ordenar la linea de tiempo.
SELECT 'ddas_vgntes' origen, dva_usrio usuario, dva_fcha_mdfccion fecha FROM ddas_vgntes_arrndmntos WHERE dva_nmro_slctud = :sol AND dva_fcha_mra = :mora
UNION ALL SELECT 'ampros_snstros', ams_usrio, ams_fcha_mdfccion FROM ampros_snstros WHERE ams_nmro_snstro = :sin AND ams_ram_cdgo = :ram
ORDER BY 3;
