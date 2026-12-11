/*
  Pruebas directas de PKG_RGSTRO_SNSTROS con trazas DBMS_OUTPUT (solo DEV, esquema ADMSISA).
  Requiere el cuerpo compilado con las trazas (output/PKG_RGSTRO_SNSTROS.pkb, ver CHANGELOG).

  Como leer la salida:
    [TRZ] === INICIO / === FIN      entrada y resultado de la operacion publica
    [TRZ] ANTES / DESPUES           llamada a un procedimiento: lleva las reglas RN que declara y el codigo/regla que dejo
    [TRZ] [PRC_X RN-..] rama ...    rama condicional tomada (IF, ELSIF, ELSE, EXCEPTION WHEN) dentro de ese procedimiento
    [TRZ] *** RECHAZO codigo regla  la validacion que rechazo (la regla de negocio que fallo)
    [TRZ] *** ADVERTENCIA           notificacion que no detiene la operacion

  Todas las escrituras usan P_CONFIRMAR => FALSE y terminan en ROLLBACK. Aun asi, la integracion CO532
  deja filas autonomas en CO532_AUD_DIST en cada alta ensayada (ver ESTADO.md): limpiar con
  EXITO_CONTROLADO/BORRADOR_limpieza_exito_controlado.sql, seccion de bitacoras.
*/
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF

-- ===========================================================================
-- 1. PRC_CONSULTAR_SOLICITUD (solo lectura)
--    Cambia V_SOLICITUD, V_SUCURSAL y V_MORA. Con V_MORA NULL propone la mora.
--    Solicitudes (sucursal): 11712225 (6811), 11520574 (814), 923872 (2501), todas con alta confirmada el 2026-12-03
--    con mora 2026-11-23; la consulta con esa mora debe rechazar con 1102 (RN-025: ya existe el siniestro con esa mora).
    Tambien se puede lanzar sin abrir un cliente SQL: python -X utf8 tools/ejecutar_bloque_traza.py --bloque 1 --set V_SOLICITUD=923872 --set V_SUCURSAL=2501
-- ===========================================================================
DECLARE
  V_SOLICITUD NUMBER := 11712225;
  V_SUCURSAL  NUMBER := 6811;
  V_MORA      DATE   := DATE '2026-11-23';
  V_ENT       ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_CON       ADMSISA.PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
  V_RES       ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_I         PLS_INTEGER;
BEGIN
  V_ENT.P_USUARIO       := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD   := V_SOLICITUD;
  V_ENT.P_CDGO_SUCURSAL := V_SUCURSAL;
  V_ENT.P_CDGO_COMPANIA := 40;
  V_ENT.P_FCHA_AVISO    := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA      := V_MORA;
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(V_ENT, V_CON, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  DBMS_OUTPUT.PUT_LINE('poliza=' || V_CON.NMRO_PLZA || ' tipo=' || V_CON.TIPO_POLIZA || ' mora=' || V_CON.FCHA_MRA
                       || ' fecha_pago=' || V_CON.FCHA_PGO || ' periodos=' || V_CON.PERIODOS
                       || ' requiere_direccion=' || V_CON.REQUIERE_DIRECCION);
  V_I := V_CON.CONCEPTOS.FIRST;
  WHILE V_I IS NOT NULL LOOP
    DBMS_OUTPUT.PUT_LINE('concepto ' || V_CON.CONCEPTOS(V_I).CNCPTO_VLOR || ' origen=' || V_CON.CONCEPTOS(V_I).ORIGEN
                         || ' avisado=' || V_CON.CONCEPTOS(V_I).VLOR_AVSDO);
    V_I := V_CON.CONCEPTOS.NEXT(V_I);
  END LOOP;
  V_I := V_CON.ADVERTENCIAS.FIRST;
  WHILE V_I IS NOT NULL LOOP
    DBMS_OUTPUT.PUT_LINE('advertencia ' || V_CON.ADVERTENCIAS(V_I).CODIGO || ' ' || V_CON.ADVERTENCIAS(V_I).MENSAJE);
    V_I := V_CON.ADVERTENCIAS.NEXT(V_I);
  END LOOP;
  ROLLBACK;
END;
/

-- ===========================================================================
-- 2. PRC_REGISTRAR_SINIESTRO (alta; ensayo con ROLLBACK)
--    a) Rechazo esperado: la solicitud ya tiene siniestro con esa mora (11712225 -> 2026101490): codigo 1102.
--    b) Exito esperado: una solicitud retirada sin estudio, sin siniestro con esa mora. Ensayadas antes con codigo 0
--       (mora = hoy - 10): 7309894 (suc 513), 10427617 (suc 7610), 11648823 (suc 6811, tiene un siniestro anulado).
--       Otras candidatas del mismo perfil, sin ensayar: 6423443 (6612), 11726312 (7610), 5698498, 11209572, 6064741,
--       5427468, 7038205, 11830024 (todas 513). Consulta antes con el bloque 1 para ver conceptos y advertencias.
-- ===========================================================================
DECLARE
  V_SOLICITUD NUMBER := 11712225;           -- a) 11712225   b) 7309894
  V_SUCURSAL  NUMBER := 6811;               -- a) 6811       b) 513
  V_MORA      DATE   := DATE '2026-11-23';  -- a) fija       b) TRUNC(SYSDATE) - 10
  V_ENT       ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_SAL       ADMSISA.PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
  V_RES       ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO            := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD        := V_SOLICITUD;
  V_ENT.P_CDGO_SUCURSAL      := V_SUCURSAL;
  V_ENT.P_CDGO_COMPANIA      := 40;
  V_ENT.P_FCHA_AVISO         := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA           := V_MORA;
  V_ENT.P_DIRECCION_INMUEBLE := 'DIRECCION DE PRUEBA QA';
  -- P_NMRO_SNSTRO nulo = alta; P_CONCEPTOS vacio = carga automatica de conceptos
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, FALSE, V_SAL, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE || ' siniestro=' || V_SAL.NMRO_SNSTRO);
  ROLLBACK;
END;
/

-- ===========================================================================
-- 3. PRC_ANULAR_SINIESTRO (ensayo con ROLLBACK)
--    Siniestros de evidencia en estado 01 (alta del 2026-12-03, mora 2026-11-23, ramo 12):
--      11712225 -> 2026101490    11520574 -> 2026101491    923872 -> 2026101493
--    Otros: 4616379 -> 2026101492, 6589366 -> 2026101494, 969696963 -> 2026101496, 11209572 -> 2026101497,
--    11178721 -> 2026101498 (las mora de estos ultimos estan en LOTE_RAMAS/RESULTADO_COMMIT_RAMAS.md).
--    Rechazo esperado: 1107 si el siniestro ya tiene pagos; 1201 si el siniestro no existe (usar uno inexistente).
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 923872;
  V_ENT.P_FCHA_MRA    := DATE '2026-11-23';
  V_ENT.P_NMRO_SNSTRO := 2026101493;
  V_ENT.P_RAM_CDGO    := '12';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/

-- ===========================================================================
-- 4. PRC_BORRAR_CONCEPTO (ensayo con ROLLBACK)
--    11520574 -> siniestro 2026101491 tiene RE01 y RE02: borrar RE02 deja RE01 y debe dar codigo 0.
--    Rechazos para probar reglas: borrar RE01 y RE02 en secuencia (el segundo da 1036, sin conceptos) o un
--    concepto inexistente (P_CNCPTO_VLOR = '03'), o un siniestro con un solo concepto (11712225 -> 2026101490, RE01).
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
BEGIN
  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := 11520574;
  V_ENT.P_FCHA_MRA    := DATE '2026-11-23';
  V_ENT.P_NMRO_SNSTRO := 2026101491;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_CDGO_AMPRO  := '01';
  V_ENT.P_CNCPTO_VLOR := 'RE02';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(V_ENT, FALSE, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  ROLLBACK;
END;
/
