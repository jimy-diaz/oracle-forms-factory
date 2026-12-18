-- SEMILLAS DE DATOS DE PRUEBA EN DEV (2026-12-17). Las ejecuta la persona con rol de DBA en DEV (10.1.2.76), nunca la fabrica
-- (reglas compilacion-solo-objetos-nuevos y modificar-solo-lo-que-se-compila). La fabrica no ejecuto ninguna de estas sentencias.
--
-- Cada semilla trae: comprobacion previa, sentencia, comprobacion posterior, reversa y los triggers que dispara.
-- Revisado contra DEV el 2026-12-17 (solo lectura): columnas, llaves primarias y foraneas, triggers habilitados y el estado actual de las filas.
-- NO revisado: el efecto de ejecutar cada UPDATE. Por eso cada semilla se corre dentro de una transaccion y NO se hace COMMIT hasta que la
-- comprobacion posterior y el conteo de filas autonomas den lo indicado. Si algo no coincide, ROLLBACK y avisar a la fabrica.
--
-- Las tres semillas tocan datos de siniestros PROPIOS de la fabrica (creados con COMMIT por la campana altas_vigentes):
--   2026101519 (solicitud 12402741, sucursal 7610): semillas 1, 2 y 3.
-- Ningun dato de otra persona se modifica.
--
-- Despues de cada semilla, avisa a la fabrica con el numero de la semilla: ella ensaya con ROLLBACK, mide y registra el caso.
-- =====================================================================================================================================
-- SEMILLA 1. TC-RN-220-C-1 (liquidacion): aviso con estado de descripcion distinto de nulo y de 'A'.
--   Por que: en RN-220-C la rama "el desde se adelanta un mes" exige SNA_DSCRPCION_ESTDO != 'A'. Con NULL la comparacion no es verdadera
--   (igual en la forma y en el paquete), asi que ningun siniestro propio la toma. 'VIGENTE' es uno de los valores que ya usa DEV
--   (2.511 avisos del ramo 12); sin restriccion CHECK en la columna (VARCHAR2(250), nula).
--   Triggers de AVSOS_SNSTROS que se disparan en un UPDATE (todos habilitados): TRG_VALDA_VLD, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO,
--   AUT_ESTDOS (auditoria de estados), TRG_AVSOS_SNSTROS_CRM, TRG_NVDES_MVNTOS_RESERVA, CO532_TR_SINCRONIZA_SINIESTRO (sincroniza hacia CO532).
--   Lee sus fuentes antes de confirmar; el ultimo deja una fila en CO532_AUD_INTEGR_SINIESTRO_SAI si falla la replica.
-- =====================================================================================================================================
-- 1.a Comprobacion previa: debe devolver 2026101519, 01, NULL.
SELECT SNA_NMRO_SNSTRO, SNA_ESTDO_SNSTRO, SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = 2026101519 AND SNA_RAM_CDGO = '12';
-- Conteos antes (anotalos): filas autonomas de hoy y de la tabla de distribucion.
SELECT (SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI) AS aud_integr, (SELECT COUNT(*) FROM CO532_AUD_DIST) AS aud_dist FROM DUAL;
-- 1.b Semilla (1 fila).
UPDATE AVSOS_SNSTROS SET SNA_DSCRPCION_ESTDO = 'VIGENTE'
 WHERE SNA_NMRO_SNSTRO = 2026101519 AND SNA_RAM_CDGO = '12' AND SNA_DSCRPCION_ESTDO IS NULL;
-- Debe decir "1 fila actualizada".
-- 1.c Comprobacion posterior: debe devolver VIGENTE, y los conteos de 1.a no deben haber subido mas de 1 en cada tabla.
SELECT SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = 2026101519 AND SNA_RAM_CDGO = '12';
SELECT (SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI) AS aud_integr, (SELECT COUNT(*) FROM CO532_AUD_DIST) AS aud_dist FROM DUAL;
-- COMMIT;   -- solo si todo coincide; si no, ROLLBACK;
-- 1.d Reversa (cuando la fabrica avise que termino):
-- UPDATE AVSOS_SNSTROS SET SNA_DSCRPCION_ESTDO = NULL
--  WHERE SNA_NMRO_SNSTRO = 2026101519 AND SNA_RAM_CDGO = '12' AND SNA_DSCRPCION_ESTDO = 'VIGENTE';
-- COMMIT;
-- Que hace la fabrica con la semilla: ensaya PRC_GENERAR_LIQUIDACION con ROLLBACK (tools/ensayar_liquidacion.py, caso ENS nuevo) con hasta1 menor
--   que desde1 + 1 mes y mide dias y desde de la fila escrita contra FU_RESTA_MES30 (2026-11-01: 0 dias con mensaje "La Fecha Mayor es Menor").
--
-- RESULTADO 2026-12-17: semilla 1 EJECUTADA CON COMMIT, pero NO SIRVE para RN-220-C.
--   * Conteos de CO532_AUD_INTEGR_SINIESTRO_SAI y CO532_AUD_DIST sin cambio: es lo correcto. CO532_TR_SINCRONIZA_SINIESTRO solo se dispara
--     con cambios de fechas, valores o estados (SNA_DSCRPCION_ESTDO no esta en su lista de columnas).
--   * Ensayo ENS-GENERAR-08 con ROLLBACK: codigo 0, pero 16 dias y desde 2026-10-30 (sin adelantar). El siniestro 2026101519 tiene
--     VSN_PRDOS = 2 y PRC_CALCULAR_DIAS_PERIODO toma primero la rama RN-220-A (dos periodos); RN-220-C solo se alcanza con VSN_PRDOS <> 2.
--     Error de la fabrica al elegir el siniestro de la semilla.
--   => Ejecuta la reversa 1.d y luego la semilla 1-bis.

-- =====================================================================================================================================
-- SEMILLA 1-bis. TC-RN-220-C-1 sobre el siniestro propio 2026101518 (solicitud 12313540, sucursal 6612, tarifa M, VSN_PRDOS = 1, mora 2026-10-30).
--   Siniestro creado por la fabrica; solo lo usa la campana CS-41, ya terminada. Mismos triggers que la semilla 1; tampoco dispara
--   CO532_TR_SINCRONIZA_SINIESTRO, asi que los conteos de CO532_AUD_* no deben cambiar.
-- =====================================================================================================================================
-- 1b.a Comprobacion previa: debe devolver 2026101518, 01, NULL; y la segunda, 1 fila con VSN_PRDOS = 1.
SELECT SNA_NMRO_SNSTRO, SNA_ESTDO_SNSTRO, SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = 2026101518 AND SNA_RAM_CDGO = '12';
SELECT VSN_CNCPTO_VLOR, VSN_PRDOS FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = 2026101518 AND VSN_RAM_CDGO = '12';
-- 1b.b Semilla (1 fila).
UPDATE AVSOS_SNSTROS SET SNA_DSCRPCION_ESTDO = 'VIGENTE'
 WHERE SNA_NMRO_SNSTRO = 2026101518 AND SNA_RAM_CDGO = '12' AND SNA_DSCRPCION_ESTDO IS NULL;
-- 1b.c Comprobacion posterior: debe devolver VIGENTE.
SELECT SNA_DSCRPCION_ESTDO FROM AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = 2026101518 AND SNA_RAM_CDGO = '12';
-- COMMIT;
-- 1b.d Reversa (cuando la fabrica avise que termino):
-- UPDATE AVSOS_SNSTROS SET SNA_DSCRPCION_ESTDO = NULL
--  WHERE SNA_NMRO_SNSTRO = 2026101518 AND SNA_RAM_CDGO = '12' AND SNA_DSCRPCION_ESTDO = 'VIGENTE';
-- COMMIT;
-- Que hace la fabrica: python -X utf8 tools/ensayar_liquidacion.py --casos ENS-GENERAR-08 --confirmar-ensayo
--   Esperado: codigo 0 y fila de LQDCNES_DTLLE con 0 dias (desde adelantado a 2026-11-30, hasta 2026-11-15).
-- RESULTADO 2026-12-17: reversa 1.d y semilla 1-bis aplicadas con COMMIT (comprobado desde otra sesion: 2026101519 NULL, 2026101518 VIGENTE).
--   Ensayo ENS-GENERAR-08: codigo 0, fila nueva con 0 dias, estado inicial restablecido tras el ROLLBACK. TC-RN-220-C-1 ejecutado.
--   Pendiente: reversa 1b.d cuando ya no se necesite el dato.

-- =====================================================================================================================================
-- SEMILLA 2. TC-RN-219-A-1 (liquidacion): deuda con fecha de desocupacion dentro del periodo.
--   Por que: RN-219-A recorta la fecha hasta a DVA_FCHA_DSCPCION cuando la excede. Ninguna deuda de los siniestros propios la tiene.
--   Deuda de la solicitud 12402741, mora 2026-10-30 (liquidacion de canon del 2026-10-30 al 2026-12-29): se pone 2026-11-15, dentro del periodo.
--   Tabla DDAS_VGNTES_ARRNDMNTOS (PK DVA_NMRO_SLCTUD + DVA_FCHA_MRA). Trigger AUT_ESTDOS_DVA: solo audita cambios de estado; este UPDATE no
--   cambia DVA_ESTDO. DVA_FCHA_DSCPCION admite nulos.
--   Efecto colateral conocido: la consulta de la solicitud la mostrara como desocupada (PUEDE_DESOCUPAR / FCHA_DSCPCION), lo que no afecta a otros casos
--   porque esa solicitud no se usa en la suite de PKG_RGSTRO_SNSTROS.
-- =====================================================================================================================================
-- 2.a Comprobacion previa: debe devolver 2026-10-30, 01, NULL.
SELECT TO_CHAR(DVA_FCHA_MRA, 'YYYY-MM-DD'), DVA_ESTDO, TO_CHAR(DVA_FCHA_DSCPCION, 'YYYY-MM-DD')
  FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = 12402741 AND DVA_FCHA_MRA = DATE '2026-10-30';
-- 2.b Semilla (1 fila).
UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_DSCPCION = DATE '2026-11-15'
 WHERE DVA_NMRO_SLCTUD = 12402741 AND DVA_FCHA_MRA = DATE '2026-10-30' AND DVA_FCHA_DSCPCION IS NULL;
-- 2.c Comprobacion posterior: debe devolver 2026-11-15 y estado 01 sin cambio.
SELECT TO_CHAR(DVA_FCHA_DSCPCION, 'YYYY-MM-DD'), DVA_ESTDO FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = 12402741 AND DVA_FCHA_MRA = DATE '2026-10-30';
-- COMMIT;
-- 2.d Reversa:
-- UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_DSCPCION = NULL
--  WHERE DVA_NMRO_SLCTUD = 12402741 AND DVA_FCHA_MRA = DATE '2026-10-30' AND DVA_FCHA_DSCPCION = DATE '2026-11-15';
-- COMMIT;
-- Que hace la fabrica: ensaya con ROLLBACK PRC_GENERAR_LIQUIDACION / PRC_CAMBIAR_LIQUIDACION sobre ese siniestro con hasta1 mayor que 2026-11-15 y
--   comprueba que la fila escrita queda con hasta = 2026-11-15 (y, al cambiar, dias recalculados con FU_RESTA_MES30).
-- RESULTADO 2026-12-17: semilla 2 aplicada con COMMIT (comprobado desde otra sesion: DVA_FCHA_DSCPCION 2026-11-15, estado 01).
--   Ensayo ENS-GENERAR-09 (generar, hasta1 2026-12-29): codigo 0, fila nueva con hasta 2026-11-15 y valor diario 92.666,67 (2.780.000 / 30);
--   estado inicial restablecido tras el ROLLBACK. TC-RN-219-A-1 ejecutado. Pendiente: reversa 2.d cuando ya no se necesite el dato.

-- =====================================================================================================================================
-- SEMILLA 3. TC-RN-NEW-96-1 y TC-RN-NEW-98-1 (registro): deuda con pagos previos para repartir.
--   Por que: FU_ACTUALIZA_DEUDA suma VLD_VLOR_PGDO_AFNZDO como total ya pagado/afianzado y lo reparte concepto por concepto hasta el valor de cada
--   uno. Las 9.061 filas de los ultimos 170 dias con pagado mayor que 0 pertenecen a avisos de otras personas. VLRES_DDAS no se puede sembrar
--   "sin aviso": su llave foranea VLD_AMS_FK exige un amparo de siniestro existente. Lo que se prueba es una MODIFICACION del siniestro propio.
--   Siniestro 2026101519: VLRES_DDAS tiene el concepto 01 (constituido 2.780.000) y el 02 (920.000), ambos con pagado 0.
--   Se pone 3.000.000 de pagado en el 01. Reparto esperado por el codigo de la forma: 01 recibe su valor y el sobrante pasa al 02 (220.000
--   si el "valor" del concepto es su constituido); la fabrica mide el resultado real contra esa regla, no contra el paquete.
--   Triggers de VLRES_DDAS en un UPDATE: B_VLRES_DDAS (copia la fila anterior a VLRES_DDAS_IMG con operacion 'A'; sin validaciones) y
--   TRG_VLRES_DDAS_CRM (sincronizacion CRM: leer su fuente por si escribe fuera de ADMSISA).
-- =====================================================================================================================================
-- 3.a Comprobacion previa: debe devolver 2 filas (01 y 02) con pagado 0.
SELECT VLD_CNCPTO_VLOR, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO FROM VLRES_DDAS
 WHERE VLD_NMRO_SLCTUD = 12402741 AND VLD_FCHA_MRA = DATE '2026-10-30' AND VLD_NMRO_SNSTRO = 2026101519 ORDER BY VLD_CNCPTO_VLOR;
-- 3.b Semilla (1 fila).
UPDATE VLRES_DDAS SET VLD_VLOR_PGDO_AFNZDO = 3000000
 WHERE VLD_NMRO_SLCTUD = 12402741 AND VLD_FCHA_MRA = DATE '2026-10-30' AND VLD_NMRO_SNSTRO = 2026101519
   AND VLD_CNCPTO_VLOR = '01' AND VLD_VLOR_PGDO_AFNZDO = 0;
-- 3.c Comprobacion posterior: 01 con 3.000.000 y 02 con 0; VLRES_DDAS_IMG con 1 fila nueva de este siniestro.
SELECT VLD_CNCPTO_VLOR, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO FROM VLRES_DDAS
 WHERE VLD_NMRO_SLCTUD = 12402741 AND VLD_FCHA_MRA = DATE '2026-10-30' AND VLD_NMRO_SNSTRO = 2026101519 ORDER BY VLD_CNCPTO_VLOR;
-- COMMIT;
-- 3.d Reversa:
-- UPDATE VLRES_DDAS SET VLD_VLOR_PGDO_AFNZDO = 0
--  WHERE VLD_NMRO_SLCTUD = 12402741 AND VLD_FCHA_MRA = DATE '2026-10-30' AND VLD_NMRO_SNSTRO = 2026101519
--    AND VLD_CNCPTO_VLOR = '01' AND VLD_VLOR_PGDO_AFNZDO = 3000000;
-- COMMIT;
-- Que hace la fabrica: ensaya con ROLLBACK una modificacion de 2026101519 (tools/medir_modificar_desfase.py) y compara el reparto de VLRES_DDAS
--   antes y despues contra la regla de FU_ACTUALIZA_DEUDA (RN-NEW-96 borra los conceptos sin recibo y suma lo pagado; RN-NEW-98 reparte).
-- RESULTADO 2026-12-17: semilla 3 aplicada con COMMIT (comprobado desde otra sesion: 01 con 3.000.000 pagado, 02 con 0; VLRES_DDAS_IMG con 1 fila
--   de este siniestro). Ensayo de modificacion con ROLLBACK (EXITO_CONTROLADO/SEMILLA3_2026-12-17/modificar_reparto.json): codigo 0; despues,
--   01 = 2.780.000 constituido y 2.780.000 pagado, 02 = 1.600.000 constituido y 220.000 pagado (el sobrante). Otra sesion ve el estado inicial y no
--   hubo bitacoras autonomas. TC-RN-NEW-96-1 y TC-RN-NEW-98-1 ejecutados. Pendiente: reversa 3.d cuando ya no se necesite el dato.

-- =====================================================================================================================================
-- SEMILLA 4. TC-RN-067-1 (consulta): usuario de prueba con permiso de desocupacion.
--   Ya esta escrita y revisada: runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/BORRADOR_usuario_prueba_IDSCPCION.sql
--   (usuario QA_DESOCUPACION con el rol 78). Ejecutala tal cual; despues avisa a la fabrica, que corre:
--   python -X utf8 tools/barrer_consulta.py --extra --reanudar --usuario QA_DESOCUPACION --grupos desocupada
--   y arma el caso. Reversa: la seccion final de ese mismo archivo.
-- RESULTADO 2026-12-17: semilla 4 aplicada con COMMIT (permiso '1' comprobado desde otra sesion). TC-RN-067-1 ejecutado con la solicitud
--   12402741, que da 5017 gracias a la fecha de desocupacion de la semilla 2. No revertir la semilla 2 ni la 4 mientras se quiera conservar el caso.

-- =====================================================================================================================================
-- OPCIONAL. Limpieza de las 9 filas autonomas que dejaron los ensayos de la fabrica del 2026-12-17 sobre siniestros propios.
--   Llevan el numero de un siniestro propio, no de uno real; no afectan a nadie. Ids y siniestros:
--   1658677 a 1658679 (2026101519), 1658680 a 1658683 (2026101524), 1658684 (2026101518, campana CS-41), 1658685 (2026101525, campana CS-42).
--   Las filas 1658659 a 1658676 son de las campanas de los dias anteriores y no se incluyen.
-- =====================================================================================================================================
-- L.a Conteo previo: debe devolver 9.
SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI
 WHERE ID_INT_SIN_SAI BETWEEN 1658677 AND 1658685 AND SINIESTRO_SAI IN (2026101518, 2026101519, 2026101524, 2026101525);
-- L.b Borrado (9 filas), solo si L.a dio 9:
-- DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI
--  WHERE ID_INT_SIN_SAI BETWEEN 1658677 AND 1658685 AND SINIESTRO_SAI IN (2026101518, 2026101519, 2026101524, 2026101525);
-- COMMIT;

-- =====================================================================================================================================
-- OLA 5, SEGUNDA TANDA (diseñada el 2026-12-17). Antes de diseñar se probaron con ensayo de alta con ROLLBACK, sin semilla:
--   TC-RN-032-1 (1031, valores en cero) y TC-RN-NEW-90-1 (1022, concepto digitado con estado de cuenta distinto de R): los dos salieron
--   con datos de DEV y ya cuentan como ejecutados. No necesitan semilla.
-- =====================================================================================================================================

-- =====================================================================================================================================
-- SEMILLA 5. TC-RN-NEW-10-1 (registro, consulta): concepto de recuperacion guardado con constituido mayor que 0 y 2 periodos.
--   Por que: PRC_CARGAR_CONCEPTOS_CONSULTA divide avisado y constituido por VSN_PRDOS, salvo en recuperacion (VPR_TPO_VLOR = R), donde el
--   constituido mensual es el total sin dividir (POST-QUERY de VSN en la forma). Todos los RE01 propios tienen constituido 0, asi que
--   dividir o no da lo mismo y el caso no prueba nada.
--   Siniestro propio 2026101497 (solicitud 11209572, sucursal 0513, mora 2026-11-23, deuda vigente 01): un solo concepto RE01 con 2 periodos,
--   avisado 2.000.000 y constituido 0. No lo usa ningun escenario, ensayo ni campana.
--   Se pone constituido 600.000. Esperado de la forma: VLOR_CNSTTDO_MENSUAL = 600.000 (sin dividir); dividido daria 300.000.
--   Triggers de VLRES_SNSTROS en un UPDATE (fuentes leidas): TR_VLDAR_VLRES (solo rechaza negativos), TRG_HSTRCO_VLRES (copia la fila
--   anterior a HSTRCO_VLRES_SNSTROS con operacion 'A') y TRG_VLRES_SNSTROS_CRM (cola local MIG_MOVIMIENTOS_CRM, estado 'P').
--   No dispara CO532_TR_SINCRONIZA_SINIESTRO (es de AVSOS_SNSTROS): los conteos de CO532_AUD_* no deben cambiar.
-- =====================================================================================================================================
-- 5.a Comprobacion previa: debe devolver RE01, 2, 2000000, 0.
SELECT VSN_CNCPTO_VLOR, VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO FROM VLRES_SNSTROS
 WHERE VSN_NMRO_SNSTRO = 2026101497 AND VSN_RAM_CDGO = '12' AND VSN_CDGO_AMPRO = '01';
-- 5.b Semilla (1 fila).
UPDATE VLRES_SNSTROS SET VSN_VLOR_CNSTTDO = 600000
 WHERE VSN_NMRO_SNSTRO = 2026101497 AND VSN_RAM_CDGO = '12' AND VSN_CDGO_AMPRO = '01' AND VSN_CNCPTO_VLOR = 'RE01' AND VSN_VLOR_CNSTTDO = 0;
-- 5.c Comprobacion posterior: RE01 con 600000; HSTRCO_VLRES_SNSTROS con 1 fila nueva de este siniestro.
SELECT VSN_CNCPTO_VLOR, VSN_VLOR_CNSTTDO FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = 2026101497 AND VSN_RAM_CDGO = '12';
-- COMMIT;
-- 5.d Reversa:
-- UPDATE VLRES_SNSTROS SET VSN_VLOR_CNSTTDO = 0
--  WHERE VSN_NMRO_SNSTRO = 2026101497 AND VSN_RAM_CDGO = '12' AND VSN_CDGO_AMPRO = '01' AND VSN_CNCPTO_VLOR = 'RE01' AND VSN_VLOR_CNSTTDO = 600000;
-- COMMIT;
-- Que hace la fabrica: agrega TC-RN-NEW-10-1 al escenario de consulta (solicitud 11209572, sucursal 513, sin mora: la consulta toma la mora de la
--   deuda vigente por DA-37) con comprobar CONCEPTOS(n).CNCPTO_VLOR = RE01 y VLOR_CNSTTDO_MENSUAL = 600000, y corre ejecutar_pruebas.
-- RESULTADO 2026-12-17: semilla 5 aplicada con COMMIT (comprobado desde otra sesion: RE01 con 600000). TC-RN-NEW-10-1 en el escenario:
--   1 aviso, CONCEPTOS(1) = RE01, constituido mensual 600.000 (sin dividir) y avisado mensual 1.000.000 (dividido); suite 103 de 103 OK.
--   Pendiente: reversa 5.d cuando ya no se necesite el dato (con ella el caso vuelve a no probar nada).

-- =====================================================================================================================================
-- SEMILLA 6. TC-RN-NEW-36-1 (registro, alta): liquidacion pagada de otra mora que cubre la mora nueva (doble reporte, 1101).
--   Por que: PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO marca el siniestro doble si existe una liquidacion en estado 03 de otra mora, con
--   concepto S, origen distinto de N y E, del amparo 01, cuyo rango cubre la mora nueva; RN-031 rechaza con 1101 antes de escribir.
--   Antes corre RN-027-A (PRC_VALIDAR_PAGO_ANTERIOR), que excluye los origenes V, E, N, A y R: con origen G rechazaria primero con 1104.
--   Por eso se usa una liquidacion de origen A, que solo cuenta para RN-NEW-36.
--   Siniestro propio 2026101525 (solicitud 7855897, sucursal 6612, mora 2026-10-20), usado solo por la campana CS-42, ya terminada.
--   Liquidacion 04 / 122026 / serie 3: origen A, concepto 01, desde 2026-11-20, hasta 2026-12-19, estado 01. Se pasa a estado 03 (pagada).
--   Alta que hara la fabrica (ensayo con ROLLBACK): solicitud 7855897, mora 2026-12-01 (dentro del rango y distinta de 2026-10-20).
--   Esperado: 1101 RN-031, sin escrituras. Si sale otro codigo antes, la fabrica lo diagnostica y avisa antes de pedir otra cosa.
--   Triggers de LQDCNES_DTLLE en un UPDATE (fuentes leidas):
--     TRG_VALIDA_FECHA: solo valida el hasta cuando la mora es dia 01 (aqui es 20); no aplica.
--     TR_AUD_ACTLZCION: valida hasta <= fin de mes de SYSDATE + 3 meses (2026-12-19 cumple); copia la fila a LQDCNES_DTLLE_BK y
--       LQDCNES_DTLLE_IMG; el correo y ADTRIAS solo salen si el estado nuevo es 02 (aqui es 03).
--     TRG_LQDCNES_DTLLE_SNSTROS_RN (estado nuevo 03): cola local MIG_MOVIMIENTOS_CRM, estado 'I'; ignora sus errores.
--     TRG_LQDCNES_DTLLE_CRM: cola local MIG_MOVIMIENTOS_CRM, estado 'P'.
--   No toca VLRES_LQDCION, asi que TRI_ACT_DDAS y TRI_ACT_LIQUI no se disparan. No dispara CO532_TR_SINCRONIZA_SINIESTRO.
--   Efecto conocido: el siniestro 2026101525 queda con una liquidacion "pagada" que no se pago. Revierte con 6.d al terminar.
-- =====================================================================================================================================
-- 6.a Comprobacion previa: debe devolver 1 fila: 2026-10-20, 2026-11-20, 2026-12-19, 01, A.
SELECT TO_CHAR(L.LQT_FCHA_MRA,'YYYY-MM-DD'), TO_CHAR(L.LQT_FCHA_DSDE,'YYYY-MM-DD'), TO_CHAR(L.LQT_FCHA_HSTA,'YYYY-MM-DD'), L.LQT_ESTDO_LQDCION, V.VLQ_ORGEN
  FROM LQDCNES_DTLLE L
 INNER JOIN VLRES_LQDCION V ON V.VLQ_NMRO_SLCTUD = L.LQT_NMRO_SLCTUD AND V.VLQ_TPO_LQDCION = L.LQT_TPO_LQDCION
                           AND V.VLQ_PRDO = L.LQT_PRDO AND V.VLQ_SERIE = L.LQT_SERIE
 WHERE L.LQT_NMRO_SLCTUD = 7855897 AND L.LQT_TPO_LQDCION = '04' AND L.LQT_PRDO = '122026' AND L.LQT_SERIE = 3;
-- 6.b Semilla (1 fila).
UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION = '03'
 WHERE LQT_NMRO_SLCTUD = 7855897 AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = '122026' AND LQT_SERIE = 3 AND LQT_ESTDO_LQDCION = '01';
-- 6.c Comprobacion posterior: estado 03; series 1 y 2 siguen en 01.
SELECT LQT_SERIE, LQT_ESTDO_LQDCION FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = 7855897 AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = '122026' ORDER BY 1;
-- COMMIT;
-- 6.d Reversa:
-- UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION = '01'
--  WHERE LQT_NMRO_SLCTUD = 7855897 AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = '122026' AND LQT_SERIE = 3 AND LQT_ESTDO_LQDCION = '03';
-- COMMIT;
-- Que hace la fabrica: python -X utf8 tools/probar_altas_lote.py --lote <lote con 7855897, sucursal 6612, esperado 1101> --mora 2026-12-01 --confirmar-ensayo
-- RESULTADO 2026-12-17: semilla 6 aplicada con COMMIT (comprobado desde otra sesion: serie 3 en 03, series 1 y 2 en 01). Ensayo de alta con
--   ROLLBACK (INFORME_LOTE_20261217T162052.md): 1101 RN-031, sin siniestro creado, sin filas autonomas, todo restaurado. TC-RN-NEW-36-1 ejecutado.
--   Pendiente: reversa 6.d cuando ya no se necesite el dato.

-- =====================================================================================================================================
-- NO SE SIEMBRAN (quedan para decision; no hay borrador SQL):
--   * TC-RN-123-1 (1023): necesita dos avisos vigentes de la misma solicitud y mora. Ningun par propio existe; crearlo es un INSERT de un aviso
--     con amparos y valores (varias tablas y CO532_TR_SINCRONIZA_SINIESTRO), no un UPDATE.
--   * Parametria compartida, afecta a todo DEV mientras dure: TC-RN-219-B-1 (tarifa U en TRFA_AMPROS_PRDCTO, trigger T_TRFAS_AMPRO),
--     TC-RN-081-1 / TC-RN-263-B-1 / TC-RN-NEW-07-1 (amparo adicional 04 o 05 no vigente en AMPROS_PRDCTO, trigger CO532_TR_AMP_PRD_SINC_VAR
--     que sincroniza hacia CO532) y TC-RN-NEW-06-1 / TC-RN-NEW-22-1 / TC-RN-NEW-12-2 (poliza sin forma de giro). Si se quieren, se hacen
--     en una ventana acordada con el equipo y el DBA, con la fabrica lista para ensayar en ese momento.
--   * TC-RN-213-1 y TC-RN-224-1: los triggers de LQDCNES_DTLLE (TRG_VALIDA_FECHA, TR_AUD_ACTLZCION) rechazan las fechas que harian falta.
-- =====================================================================================================================================

-- =====================================================================================================================================
-- REEMPLAZADA por PEDIDOS_DESBLOQUEO/LIMPIEZA_autonomas_2026-12-18.sql (bloque B, 5 filas: se sumo 1658703 del ensayo de DA-46). No ejecutes esta seccion.
-- OPCIONAL. Limpieza de las 4 filas autonomas que dejaron los ensayos de la fabrica del 2026-12-18 (regresion de DA-44, D-42).
--   Un ensayo de modificacion con ROLLBACK (tools/medir_modificar_desfase.py) y tres trazas (tools/trazar_ensayo_api.py) sobre el siniestro
--   PROPIO 2026101524 (solicitud 12389545). CO532_TR_SINCRONIZA_SINIESTRO deja la fila en una transaccion autonoma, que el ROLLBACK no deshace.
--   Ids 1658699 a 1658702. Son las unicas filas con id mayor que 1658685 (comprobado el 2026-12-18 desde otra sesion). CO532_AUD_DIST: 0 filas hoy.
-- =====================================================================================================================================
-- L2.a Conteo previo: debe devolver 4.
SELECT COUNT(*) FROM CO532_AUD_INTEGR_SINIESTRO_SAI WHERE ID_INT_SIN_SAI BETWEEN 1658699 AND 1658702 AND SINIESTRO_SAI = 2026101524;
-- L2.b Borrado (4 filas), solo si L2.a dio 4:
-- DELETE FROM CO532_AUD_INTEGR_SINIESTRO_SAI WHERE ID_INT_SIN_SAI BETWEEN 1658699 AND 1658702 AND SINIESTRO_SAI = 2026101524;
-- COMMIT;
