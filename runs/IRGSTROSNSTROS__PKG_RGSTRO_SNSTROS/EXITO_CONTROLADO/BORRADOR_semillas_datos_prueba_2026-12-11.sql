-- SEMILLAS DE DATOS DE PRUEBA EN DEV (2026-12-11). Las ejecuta la persona en DEV (10.1.2.76), nunca la fabrica
-- (regla compilacion-solo-objetos-nuevos). Cada semilla tiene comprobacion previa, INSERT acotado, comprobacion posterior y reversa.
-- Ninguna toca datos existentes: solo agregan filas nuevas, marcadas con el usuario QA_SEMILLA o con valores reconocibles.
--
-- ANTES DE EMPEZAR: ejecuta la seccion 12 de BORRADOR_limpieza_exito_controlado.sql (7 filas autonomas de los ensayos de hoy).
-- Despues de cada semilla, avisa a la fabrica: ensaya el alta con ROLLBACK, comprueba la regla y, si apruebas, prepara el COMMIT.
--
-- Revisado contra DEV el 2026-12-11: columnas NOT NULL, llaves, checks y triggers de cada tabla. Las dos solicitudes llegan a codigo 0
-- en un ensayo de alta SIN semilla (LOTE_ALTAS/lote_semillas_previo_2026-12-11.json), asi que cualquier cambio con la semilla es la regla.

-- =====================================================================================================================================
-- SEMILLA 1. RN-013: deuda vigente 01 sin aviso para la misma mora (caso TC-RN-013-1, comportamiento, esperado 0).
--   Solicitud 6064741 (retirada sin estudio, poliza colectiva 13510, sucursal 0513), mora 2026-12-01. Hoy no tiene avisos ni deudas.
--   Que se espera al ensayar el alta con esa mora: PRC_ELIMINAR_DEUDA_HUERFANA borra esta deuda (no tiene aviso) y el alta inserta la
--   suya; el ensayo debe mostrar DDAS_VGNTES_ARRNDMNTOS con 1 fila borrada y 1 nueva, y codigo 0. RN-012 y RN-025 solo miran avisos.
--   Tabla: DDAS_VGNTES_ARRNDMNTOS (PK DVA_NMRO_SLCTUD + DVA_FCHA_MRA; checks DVA_ESTDO en 01-04 y DVA_RPRTDO_CBRNZA en S/N).
--   Trigger AUT_ESTDOS_DVA: solo escribe auditoria si cambia el estado; en un INSERT no escribe nada.
-- =====================================================================================================================================

-- 1.a Comprobacion previa: debe devolver 0, 0.
SELECT (SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = 6064741) AS avisos,
       (SELECT COUNT(*) FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = 6064741) AS deudas
  FROM DUAL;

-- 1.b Semilla (1 fila).
INSERT INTO DDAS_VGNTES_ARRNDMNTOS (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_RPRTDO_CBRNZA,
                                    DVA_USRIO, DVA_FCHA_MDFCCION, DVA_ESTDO)
VALUES (6064741, DATE '2026-12-01', 0, 0, 'N', 'QA_SEMILLA', SYSDATE, '01');

-- 1.c Comprobacion posterior: debe devolver 1. Si no, ROLLBACK.
SELECT COUNT(*) FROM DDAS_VGNTES_ARRNDMNTOS
 WHERE DVA_NMRO_SLCTUD = 6064741 AND DVA_FCHA_MRA = DATE '2026-12-01' AND DVA_USRIO = 'QA_SEMILLA';

COMMIT;

-- 1.d Reversa (solo si la semilla sigue ahi y no se uso en un alta con COMMIT; un alta real la reemplaza por su propia deuda):
-- DELETE FROM DDAS_VGNTES_ARRNDMNTOS
--  WHERE DVA_NMRO_SLCTUD = 6064741 AND DVA_FCHA_MRA = DATE '2026-12-01' AND DVA_USRIO = 'QA_SEMILLA' AND DVA_ESTDO = '01'
--    AND NOT EXISTS (SELECT 1 FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = 6064741 AND SNA_FCHA_SNSTRO = DATE '2026-12-01');
-- COMMIT;

-- =====================================================================================================================================
-- SEMILLA 2. RN-160 y RN-162: limite de cobertura vencido a la fecha de mora (casos TC-RN-160-1 y TC-RN-162-1, aviso 5016).
--   Solicitud 10427617 (retirada sin estudio, poliza colectiva 10521, sucursal 7610, ingreso al seguro 2023-03-01), mora 2026-12-01.
--   Hoy no tiene filas en HIST_LIMITES_COB_INDEM: la traza del ensayo sin semilla muestra el vencimiento nulo y que no se objeta (RN-161).
--   Que se espera con la semilla: vencimiento = ingreso + 12 meses (2024-03-01), menor que la mora, asi que el alta se objeta por
--   limite y la respuesta trae el aviso 5016 (codigo 0).
--   Tabla: HIST_LIMITES_COB_INDEM (sin llave primaria ni foranea ni triggers; check HST_TIPO_LIMITE en C/I).
-- =====================================================================================================================================

-- 2.a Comprobacion previa: debe devolver 0, 0.
SELECT (SELECT COUNT(*) FROM HIST_LIMITES_COB_INDEM WHERE HST_SOLICITUD = 10427617) AS limites,
       (SELECT COUNT(*) FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = 10427617) AS avisos
  FROM DUAL;

-- 2.b Semilla (1 fila).
INSERT INTO HIST_LIMITES_COB_INDEM (HST_SOLICITUD, HST_NMRO_PLZA, HST_TIPO_LIMITE, HST_LIMITE_MESES, HST_FCHA_ACT)
VALUES (10427617, 10521, 'C', 12, SYSDATE);

-- 2.c Comprobacion posterior: debe devolver 1. Si no, ROLLBACK.
SELECT COUNT(*) FROM HIST_LIMITES_COB_INDEM
 WHERE HST_SOLICITUD = 10427617 AND HST_NMRO_PLZA = 10521 AND HST_TIPO_LIMITE = 'C' AND HST_LIMITE_MESES = 12;

COMMIT;

-- 2.d Reversa (cuando terminen las pruebas):
-- DELETE FROM HIST_LIMITES_COB_INDEM
--  WHERE HST_SOLICITUD = 10427617 AND HST_NMRO_PLZA = 10521 AND HST_TIPO_LIMITE = 'C' AND HST_LIMITE_MESES = 12
--    AND HST_FCHA_ACT >= DATE '2026-12-11';
-- COMMIT;

-- =====================================================================================================================================
-- LO QUE NO SE PUEDE SEMBRAR CON INSERT (anotado para no repetir la busqueda)
--   * 5015 cliente restringido (RN-235-A/B/C): PK_TERCEROS.CLIENTE_RESTRINGIDO consulta un servicio web externo
--     (PKG_WS_TERCEROS.PRC_CONSULTABLES_WRAPPER); no hay tabla que sembrar.
--   * RN-NEW-22/RN-NEW-06 poliza sin forma de giro: exigiria cambiar una poliza existente (UPDATE), no agregar filas.
--   * RN-123 dos avisos vigentes con la misma mora: exigiria insertar avisos a mano (consecutivo, amparo, valores); muy invasivo.
--   * RN-NEW-96/98 deuda con pagos previos: exigiria sembrar pagos y valores de deuda coherentes; se deja para una segunda tanda.
