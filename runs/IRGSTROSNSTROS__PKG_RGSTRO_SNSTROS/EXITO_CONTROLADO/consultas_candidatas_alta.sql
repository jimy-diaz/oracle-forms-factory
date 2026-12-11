-- Candidatas para un alta que registre: rama "retirada sin estudio" (la de 11648823, 7309894, 10427617). SOLO LECTURA.
-- Reconstruida el 2026-12-09 a partir de las tablas que lee el paquete (PRC_CARGAR_RIESGO_VIGENTE,
-- PRC_CARGAR_FECHA_RETIRO, PRC_CARGAR_ESTUDIO_SOLICITUD) y validada: devuelve las 9 candidatas del documento
-- CANDIDATOS_EXITO_CONTROLADO.md (seccion 4), mas otras nuevas.
-- Criterio, en el orden en que el paquete decide la rama:
--   1. Novedad de retiro (REN_TPO_NVDAD = '02') del amparo basico '01', ramo 12, en el rango de fechas.   (RN-116-A, PRC_CARGAR_FECHA_RETIRO)
--   2. Sin riesgo vigente (RSGOS_VGNTES): si lo hubiera seguiria la rama de vigentes y fallaria con 1022 RN-NEW-90 (D-8).
--   3. Sin estudio (SLCTDES_ESTDIOS): si lo hubiera exigiria direccion (REQUIERE_DIRECCION = S).
--   4. Sin avisos ni deuda previos: de lo contrario el alta da 1102 RN-025 (mora ya registrada) o conflictos.
-- Despues de esta consulta, confirma cada candidata con el bloque 1 de ../PRUEBAS_SQL_TRAZA.sql (mora = hoy - 10):
-- debe dar codigo 0. Aun no se filtran los casos con aprobados repetidos (D-7), que la consulta del paquete detecta.
SELECT n.ren_nmro_item solicitud, TO_CHAR(n.ren_fcha_nvdad, 'YYYY-MM-DD') retiro, n.ren_nmro_plza poliza, n.ren_clse_plza clase,
       (SELECT COUNT(*) FROM rsgos_rcbos r WHERE r.rir_nmro_item = n.ren_nmro_item) riesgos_recibos,
       (SELECT COUNT(*) FROM rsgos_rcbos_nits t WHERE t.rrn_nmro_item = n.ren_nmro_item) nits
  FROM rsgos_rcbos_nvdad n
 WHERE n.ren_cdgo_ampro = '01'
   AND n.ren_tpo_nvdad = '02'
   AND n.ren_ram_cdgo = '12'
   AND n.ren_fcha_nvdad BETWEEN DATE '2026-10-01' AND DATE '2026-11-30'
   AND NOT EXISTS (SELECT 1 FROM rsgos_vgntes v WHERE v.rvi_nmro_item = n.ren_nmro_item)
   AND NOT EXISTS (SELECT 1 FROM slctdes_estdios e WHERE e.ses_nmro = n.ren_nmro_item)
   AND NOT EXISTS (SELECT 1 FROM avsos_snstros a WHERE a.sna_nmro_item = n.ren_nmro_item)
   AND NOT EXISTS (SELECT 1 FROM ddas_vgntes_arrndmntos d WHERE d.dva_nmro_slctud = n.ren_nmro_item)
 ORDER BY n.ren_fcha_nvdad DESC
 FETCH FIRST 40 ROWS ONLY;
