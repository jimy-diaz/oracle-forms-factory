/*
  Pruebas directas de PKG_LQDCN_SNSTROS (solo DEV, esquema ADMSISA). Una seccion por operacion publica.

  Diferencia con PRUEBAS_SQL_TRAZA.sql de PKG_RGSTRO_SNSTROS: el cuerpo de este paquete NO tiene trazas [TRZ]
  (no se instrumento). La verificacion sale de tres lineas que imprime cada bloque:
    RESULTADO [caso] codigo=C esperado=E regla=R => OK | FALLA   codigo que devolvio la operacion contra el esperado
    ANTES / DESPUES / BORRADO / GENERADO  filas por tabla (VLRES_LQDCION, LQDCNES_DTLLE, LQDCNES, AMNTOS_SNSTROS,
                                          VLRES_SNSTROS) leidas en la misma sesion, antes del ROLLBACK
    FILA ...                              contenido de las filas de liquidacion despues de cada paso
  Un caso con esperado = INFO es exploratorio: no hay un valor garantizado, se revisa a mano.

  Todas las escrituras usan P_CONFIRMAR => FALSE y terminan en ROLLBACK. NUNCA se ejecuta aqui un camino que llegue a
  PKG_OPERACION.PRC_NOVEDADES (cambio de seguro con aumento): esa rutina hace COMMIT y ROLLBACK propios (D-16) y
  dejaria el cambio confirmado. Por eso el bloque 6 solo tiene ramas que terminan antes de escribir.

  Primera ejecucion de escrituras: segun ESTADO.md, las operaciones que escriben de este paquete nunca se han corrido en
  DEV (solo la de solo lectura). Los triggers de AMNTOS_SNSTROS (AUD_AMNTOS_SNSTROS, TRG_AMNTOS_SNSTROS_CRM) y los de
  VLRES_SNSTROS pueden dejar filas autonomas como pasa con CO532_AUD_DIST en registro. Despues de los bloques 2 a 5
  revisa las bitacoras y el CRM (ver EXITO_CONTROLADO del paquete de registro). Corre primero los bloques 1 y 7, que no
  escriben, y despues uno por uno los demas.

  Que valida cada bloque (reglas del catalogo rules.md):
    1  PRC_GENERAR_LIQUIDACION, rechazos sin escritura   RN-222 (1015), RN-223 (1016), entrada (1001, 1002)
    2  PRC_GENERAR_LIQUIDACION, reproducir liquidacion   RN-218-A, RN-219-A (valor diario = avisado / 30), RN-220, RN-225,
                                                          RN-215 (borra y vuelve a generar la liquidacion guardada)
    3  PRC_CAMBIAR_LIQUIDACION                           RN-NEW-18, RN-227-A/B/C/D, RN-228-A/B, RN-216-A, RN-222 (cambiar)
    4  PRC_BORRAR_LIQUIDACION_CONCEPTO                   RN-229-A/B/C/D/E/F
    5  PRC_VALIDAR_CUOTA                                 RN-211, RN-NEW-14
    6  PRC_CAMBIAR_SEGURO (ramas sin escritura)          RN-NEW-02, RN-099, RN-205, RN-098, RN-097, RN-095
    7  PRC_VALIDAR_EDICION_CONCEPTO (solo lectura)       RN-093, RN-094, RN-NEW-06

  Sin cobertura en este archivo: RN-206 a RN-210-B, RN-NEW-07 a RN-NEW-11 y RN-NEW-12 con fecha de pago (todas pasan por
  PRC_NOVEDADES o PRC_VALIDA_MANUAL con escritura confirmada), RN-213 y RN-214-A/B/C (correccion de liquidaciones, solo
  con aviso A y sin mensaje de novedad), RN-224 (bisiesto), RN-NEW-20 (retiro). Se verifican por revision de codigo o en
  un ambiente aislado.

  Datos reales de DEV, consultados con solo lectura el 2026-12-09 (ramo 12, amparo 01):
    6341511  / 2026101484  mora 2026-10-01  conceptos 01 (1.900.711) y 02 (653.000), 1 periodo, aviso sin A,
                           liquidacion guardada periodo 112026, 2026-11-01 a 2026-11-30, valor diario 63.357,03 y 21.766,67
    10001690 / 2026099972  mora 2026-10-01  concepto 01 (total 1.885.642, 2 periodos), aviso A
    11520574 / 2026101491  concepto RE01 (recuperacion R, total 4.834.600, 2 periodos)
    5093632  / 2026101468  mora 2026-10-01  aumento de canon 2026-11-01 sin aumento de cuota el mismo dia
    11737828 / 2026095775  mora 2026-09-01  aumentos de canon y de cuota completos
    11911099 / 2026101439  concepto 01 y concepto base RM01 con VSN_LQDCION = 02
    2689315  / 2006012467  amparo 09, concepto 23 (gas, tipo S sin concepto base)

  Se corre un bloque sin abrir un cliente SQL:
    python -X utf8 tools/ejecutar_bloque_traza.py --run IRGSTROSNSTROS__PKG_LQDCN_SNSTROS --bloque 7
    python -X utf8 tools/ejecutar_bloque_traza.py --run IRGSTROSNSTROS__PKG_LQDCN_SNSTROS --bloque 2 --set V_SOLICITUD=6341511
*/
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF

-- ===========================================================================
-- 1. PRC_GENERAR_LIQUIDACION: rechazos que ocurren antes de escribir (sin filas nuevas)
--    1001 = entrada invalida (no lleva regla), 1002 = aviso inexistente.
--    1015 (RN-222): con avisado 0 el valor a liquidar queda en 0 y no se genera la liquidacion.
--    1016 (RN-223): periodo de 3 meses (90 dias) con liquidacion de mas de 60 dias.
--    Si la tarifa del amparo no es M ni U, 1015 y 1016 pueden no darse: ver D-32 y DA-22 en design.md.
-- ===========================================================================
DECLARE
  V_SOLICITUD NUMBER := 6341511;
  V_SINIESTRO NUMBER := 2026101484;
  V_MORA      DATE   := DATE '2026-10-01';
  V_ENT       ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC       ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES       ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO           := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD       := V_SOLICITUD;
    V_ENT.P_NMRO_SNSTRO       := V_SINIESTRO;
    V_ENT.P_RAM_CDGO          := '12';
    V_ENT.P_FCHA_MRA          := V_MORA;
    V_ENT.P_CDGO_AMPRO        := '01';
    V_ENT.P_CNCPTO_VLOR       := '01';
    V_ENT.P_VLOR_AVSDO        := 1900711;
    V_ENT.P_VLOR_AVSDO_PREVIO := 1900711;
    V_ENT.P_FCHA_DSDE1        := DATE '2026-11-01';
    V_ENT.P_FCHA_HSTA1        := DATE '2026-11-30';
    V_ENT.P_VLOR1             := 1900711;
    V_ENT.P_DIAS1             := 30;
  END BASE;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER, P_REGLA VARCHAR2) IS
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(V_ENT, FALSE, V_RES);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' (esperada ' || P_REGLA || ') => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
    ROLLBACK;
  END EJECUTAR;
BEGIN
  BASE; V_ENT.P_USUARIO := NULL;
  EJECUTAR('sin usuario', 1001, '-');

  BASE; V_ENT.P_CNCPTO_VLOR := '03';
  EJECUTAR('concepto 03 no se liquida', 1001, '-');

  BASE; V_ENT.P_FCHA_DSDE1 := NULL; V_ENT.P_FCHA_HSTA1 := NULL; V_ENT.P_VLOR1 := NULL; V_ENT.P_DIAS1 := NULL;
  EJECUTAR('sin ningun periodo', 1001, '-');

  BASE; V_ENT.P_DIAS1 := NULL;
  EJECUTAR('periodo 1 incompleto', 1001, '-');

  BASE; V_ENT.P_FCHA_HSTA1 := DATE '2026-10-01';
  EJECUTAR('hasta menor que desde', 1001, '-');

  BASE; V_ENT.P_RETIRO := 'X';
  EJECUTAR('indicador de retiro invalido', 1001, '-');

  BASE; V_ENT.P_NMRO_SNSTRO := 999999999;
  EJECUTAR('aviso inexistente', 1002, '-');

  BASE; V_ENT.P_VLOR_AVSDO := 0;
  EJECUTAR('RN-222 avisado en cero', 1015, 'RN-222');

  BASE; V_ENT.P_FCHA_DSDE1 := DATE '2026-10-01'; V_ENT.P_FCHA_HSTA1 := DATE '2026-12-31'; V_ENT.P_DIAS1 := 90;
  EJECUTAR('RN-223 mas de 60 dias', 1016, 'RN-223');
END;
/

-- ===========================================================================
-- 2. PRC_GENERAR_LIQUIDACION: reproducir la liquidacion guardada (escribe; ROLLBACK)
--    Para cada concepto (01 y 02): borra la liquidacion del periodo vigente con PRC_BORRAR_LIQUIDACION_CONCEPTO y la
--    vuelve a generar con los mismos periodos. La forma guardo el VALOR DIARIO (avisado / 30, RN-219-A):
--    63.357,03 para el 01 y 21.766,67 para el 02. El control "valor diario" cuenta las filas de VLRES_LQDCION con
--    VLQ_VLOR_ORGNAL = avisado / 30. Si da FALLA y el valor guardado es el avisado completo, es el defecto probable de
--    PRC_INSERTAR_LIQUIDACION: pasa MENOR_VLOR1 (mensual) a INSERTA_CONCEPTO_LIQUIDACION y deja sin usar VLOR_DIARIO1,
--    que PRC_APLICAR_TARIFA_PERIODO si calcula. Es la primera escritura del paquete en DEV: confirmalo aqui antes de
--    corregirlo. El periodo (VLQ_PRDO) sale de PKG_SINIESTROS.FUN_FCHA_PAGO y puede ser distinto del guardado (112026).
-- ===========================================================================
DECLARE
  V_SOLICITUD NUMBER := 6341511;
  V_SINIESTRO NUMBER := 2026101484;
  V_MORA      DATE   := DATE '2026-10-01';
  V_AVISADO01 NUMBER := 1900711;
  V_AVISADO02 NUMBER := 653000;
  V_ENT       ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC       ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES       ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_CNC VARCHAR2, P_AVISADO NUMBER) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO           := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD       := V_SOLICITUD;
    V_ENT.P_NMRO_SNSTRO       := V_SINIESTRO;
    V_ENT.P_RAM_CDGO          := '12';
    V_ENT.P_FCHA_MRA          := V_MORA;
    V_ENT.P_CDGO_AMPRO        := '01';
    V_ENT.P_CNCPTO_VLOR       := P_CNC;
    V_ENT.P_VLOR_AVSDO        := P_AVISADO;
    V_ENT.P_VLOR_AVSDO_PREVIO := P_AVISADO;
  END BASE;

  PROCEDURE VER(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
  END VER;

  FUNCTION SNAP(P_CNC VARCHAR2) RETURN VARCHAR2 IS
    V_A NUMBER; V_B NUMBER; V_C NUMBER; V_D NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_A FROM ADMSISA.VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = V_SOLICITUD AND VLQ_CNCPTO_VLOR = P_CNC;
    SELECT COUNT(*) INTO V_B FROM ADMSISA.LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = V_SOLICITUD AND LQT_NMRO_SNSTRO = V_SINIESTRO;
    SELECT COUNT(*) INTO V_C FROM ADMSISA.LQDCNES WHERE LQD_NMRO_SLCTUD = V_SOLICITUD;
    SELECT COUNT(*) INTO V_D FROM ADMSISA.AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = V_SINIESTRO AND AMN_SLCTUD = V_SOLICITUD AND AMN_CNCPTO = P_CNC;
    RETURN 'VLRES_LQDCION=' || V_A || ' LQDCNES_DTLLE=' || V_B || ' LQDCNES=' || V_C || ' AMNTOS_SNSTROS=' || V_D;
  END SNAP;

  PROCEDURE LISTAR(P_CNC VARCHAR2) IS
  BEGIN
    FOR R IN (SELECT VLQ_PRDO, VLQ_SERIE, VLQ_VLOR, VLQ_VLOR_ORGNAL, VLQ_ORGEN
                FROM ADMSISA.VLRES_LQDCION
               WHERE VLQ_NMRO_SLCTUD = V_SOLICITUD AND VLQ_CNCPTO_VLOR = P_CNC
               ORDER BY VLQ_PRDO, VLQ_SERIE) LOOP
      DBMS_OUTPUT.PUT_LINE('    FILA VLRES_LQDCION prdo=' || R.VLQ_PRDO || ' serie=' || R.VLQ_SERIE || ' valor=' || R.VLQ_VLOR
                           || ' original=' || R.VLQ_VLOR_ORGNAL || ' origen=' || R.VLQ_ORGEN);
    END LOOP;
    FOR R IN (SELECT LQT_PRDO, LQT_SERIE, LQT_FCHA_DSDE, LQT_FCHA_HSTA, LQT_ESTDO_LQDCION
                FROM ADMSISA.LQDCNES_DTLLE
               WHERE LQT_NMRO_SLCTUD = V_SOLICITUD AND LQT_NMRO_SNSTRO = V_SINIESTRO
               ORDER BY LQT_PRDO, LQT_SERIE) LOOP
      DBMS_OUTPUT.PUT_LINE('    FILA LQDCNES_DTLLE prdo=' || R.LQT_PRDO || ' serie=' || R.LQT_SERIE || ' desde=' || R.LQT_FCHA_DSDE
                           || ' hasta=' || R.LQT_FCHA_HSTA || ' estado=' || R.LQT_ESTDO_LQDCION);
    END LOOP;
  END LISTAR;

  PROCEDURE CICLO(P_CNC VARCHAR2, P_AVISADO NUMBER) IS
    V_N NUMBER;
  BEGIN
    DBMS_OUTPUT.PUT_LINE('--- concepto ' || P_CNC || ', avisado mensual ' || P_AVISADO);
    DBMS_OUTPUT.PUT_LINE('ANTES    ' || SNAP(P_CNC));
    LISTAR(P_CNC);

    BASE(P_CNC, P_AVISADO);
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(V_ENT, FALSE, V_RES);
    VER('borrar ' || P_CNC, 0);
    DBMS_OUTPUT.PUT_LINE('BORRADO  ' || SNAP(P_CNC));

    BASE(P_CNC, P_AVISADO);
    V_ENT.P_FCHA_DSDE1 := DATE '2026-11-01';
    V_ENT.P_FCHA_HSTA1 := DATE '2026-11-30';
    V_ENT.P_VLOR1      := P_AVISADO;
    V_ENT.P_DIAS1      := 30;
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(V_ENT, FALSE, V_RES);
    VER('generar ' || P_CNC, 0);
    DBMS_OUTPUT.PUT_LINE('GENERADO ' || SNAP(P_CNC));
    LISTAR(P_CNC);

    SELECT COUNT(*) INTO V_N FROM ADMSISA.VLRES_LQDCION
     WHERE VLQ_NMRO_SLCTUD = V_SOLICITUD AND VLQ_CNCPTO_VLOR = P_CNC
       AND ABS(VLQ_VLOR_ORGNAL - P_AVISADO / 30) < 0.01;
    DBMS_OUTPUT.PUT_LINE('RESULTADO [valor diario ' || P_CNC || '] filas con original = avisado/30 (' || ROUND(P_AVISADO / 30, 2)
                         || '): ' || V_N || ' => ' || CASE WHEN V_N > 0 THEN 'OK' ELSE 'FALLA' END);
    ROLLBACK;
  END CICLO;
BEGIN
  CICLO('01', V_AVISADO01);
  CICLO('02', V_AVISADO02);
END;
/

-- ===========================================================================
-- 3. PRC_CAMBIAR_LIQUIDACION (escribe; ROLLBACK)
--    a) concepto distinto de 01 y 02: termina en 0 sin hacer nada.
--    b) avisado igual al previo: termina en 0 sin hacer nada (RN-NEW-18). El conteo de filas no cambia.
--    c) previo nulo: 1001. d) aviso inexistente: 1002.
--    e) aviso sin A (2026101484): con avisado distinto del previo genera con la rama de PR_ENVIA_LIQUIDACION (D-36).
--    f) aviso A (2026099972): rama de PR_CAMBIA_LIQUIDACION: borra pendientes, detalle y cabecera (RN-227-A/B/C),
--       fuerza el periodo 1 al avisado por periodos (RN-227-D) y vuelve a insertar. Exploratorio: se revisan las filas.
--    Los periodos que registro envia no se conocen aqui: se usan los de la liquidacion guardada de cada aviso.
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2, P_AVISADO NUMBER, P_PREVIO NUMBER) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO           := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD       := P_SOL;
    V_ENT.P_NMRO_SNSTRO       := P_SIN;
    V_ENT.P_RAM_CDGO          := '12';
    V_ENT.P_FCHA_MRA          := DATE '2026-10-01';
    V_ENT.P_CDGO_AMPRO        := '01';
    V_ENT.P_CNCPTO_VLOR       := P_CNC;
    V_ENT.P_VLOR_AVSDO        := P_AVISADO;
    V_ENT.P_VLOR_AVSDO_PREVIO := P_PREVIO;
    V_ENT.P_FCHA_DSDE1        := DATE '2026-11-01';
    V_ENT.P_FCHA_HSTA1        := DATE '2026-11-30';
    V_ENT.P_VLOR1             := P_AVISADO;
    V_ENT.P_DIAS1             := 30;
  END BASE;

  FUNCTION SNAP(P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2) RETURN VARCHAR2 IS
    V_A NUMBER; V_B NUMBER; V_C NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_A FROM ADMSISA.VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = P_SOL AND VLQ_CNCPTO_VLOR = P_CNC;
    SELECT COUNT(*) INTO V_B FROM ADMSISA.LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = P_SOL AND LQT_NMRO_SNSTRO = P_SIN;
    SELECT COUNT(*) INTO V_C FROM ADMSISA.LQDCNES WHERE LQD_NMRO_SLCTUD = P_SOL;
    RETURN 'VLRES_LQDCION=' || V_A || ' LQDCNES_DTLLE=' || V_B || ' LQDCNES=' || V_C;
  END SNAP;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER, P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2,
                     P_IGUAL BOOLEAN DEFAULT FALSE) IS
    V_ANTES   VARCHAR2(200) := SNAP(P_SOL, P_SIN, P_CNC);
    V_DESPUES VARCHAR2(200);
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(V_ENT, FALSE, V_RES);
    V_DESPUES := SNAP(P_SOL, P_SIN, P_CNC);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || NVL(TO_CHAR(P_ESPERADO), 'INFO')
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' => '
                         || CASE WHEN P_ESPERADO IS NULL THEN 'INFO'
                                 WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
    DBMS_OUTPUT.PUT_LINE('    ANTES   ' || V_ANTES);
    DBMS_OUTPUT.PUT_LINE('    DESPUES ' || V_DESPUES);
    IF P_IGUAL THEN
      DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || ' sin escritura] => ' || CASE WHEN V_ANTES = V_DESPUES THEN 'OK' ELSE 'FALLA' END);
    END IF;
    ROLLBACK;
  END EJECUTAR;
BEGIN
  BASE(6341511, 2026101484, '03', 2000000, 1900711);
  EJECUTAR('concepto 03 no hace nada', 0, 6341511, 2026101484, '03', TRUE);

  BASE(6341511, 2026101484, '01', 1900711, 1900711);
  EJECUTAR('avisado igual al previo no hace nada', 0, 6341511, 2026101484, '01', TRUE);

  BASE(6341511, 2026101484, '01', 2000000, NULL);
  EJECUTAR('previo nulo', 1001, 6341511, 2026101484, '01');

  BASE(6341511, 999999999, '01', 2000000, 1900711);
  EJECUTAR('aviso inexistente', 1002, 6341511, 999999999, '01');

  BASE(6341511, 2026101484, '01', 2000000, 1900711);
  EJECUTAR('aviso sin A: genera (D-36)', NULL, 6341511, 2026101484, '01');

  BASE(10001690, 2026099972, '01', 942821, 1885642);
  EJECUTAR('aviso A: cambia (RN-227)', NULL, 10001690, 2026099972, '01');

  BASE(10001690, 2026099972, '01', 0, 1885642);
  EJECUTAR('aviso A: avisado 0 no genera (RN-222 cambiar)', NULL, 10001690, 2026099972, '01');
END;
/

-- ===========================================================================
-- 4. PRC_BORRAR_LIQUIDACION_CONCEPTO (escribe; ROLLBACK)
--    Orden de borrado: aumentos (RN-229-D), valores pendientes (RN-229-C/E), detalle y cabecera (RN-229-F) y concepto
--    base de recuperacion (RN-229-B). El borrado de valores usa el periodo de FUN_FCHA_PAGO: si no coincide con el de la
--    liquidacion guardada, esas tablas no cambian y solo se ve el borrado de aumentos.
--    a) 1001 sin amparo. b) 1002 aviso inexistente.
--    c) concepto 01 de 2026101484. d) concepto 02 de 2026101484.
--    e) concepto 01 de 2026101439: ademas borra el concepto base RM01 (VSN_LQDCION = 02): VLRES_SNSTROS baja de 1 a 0.
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO     := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD := P_SOL;
    V_ENT.P_NMRO_SNSTRO := P_SIN;
    V_ENT.P_RAM_CDGO    := '12';
    V_ENT.P_FCHA_MRA    := DATE '2026-10-01';
    V_ENT.P_CDGO_AMPRO  := '01';
    V_ENT.P_CNCPTO_VLOR := P_CNC;
  END BASE;

  FUNCTION SNAP(P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2) RETURN VARCHAR2 IS
    V_A NUMBER; V_B NUMBER; V_C NUMBER; V_D NUMBER; V_E NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_A FROM ADMSISA.VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = P_SOL AND VLQ_CNCPTO_VLOR = P_CNC;
    SELECT COUNT(*) INTO V_B FROM ADMSISA.LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = P_SOL AND LQT_NMRO_SNSTRO = P_SIN;
    SELECT COUNT(*) INTO V_C FROM ADMSISA.LQDCNES WHERE LQD_NMRO_SLCTUD = P_SOL;
    SELECT COUNT(*) INTO V_D FROM ADMSISA.AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = P_SIN AND AMN_SLCTUD = P_SOL AND AMN_CNCPTO = P_CNC;
    SELECT COUNT(*) INTO V_E FROM ADMSISA.VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = P_SIN AND VSN_LQDCION = '02' AND VSN_CNCPTO_VLOR IN ('RM01', 'RM02');
    RETURN 'VLRES_LQDCION=' || V_A || ' LQDCNES_DTLLE=' || V_B || ' LQDCNES=' || V_C || ' AMNTOS_SNSTROS=' || V_D
           || ' VLRES_SNSTROS_BASE=' || V_E;
  END SNAP;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER, P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2) IS
    V_ANTES VARCHAR2(300) := SNAP(P_SOL, P_SIN, P_CNC);
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(V_ENT, FALSE, V_RES);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
    DBMS_OUTPUT.PUT_LINE('    ANTES   ' || V_ANTES);
    DBMS_OUTPUT.PUT_LINE('    DESPUES ' || SNAP(P_SOL, P_SIN, P_CNC));
    ROLLBACK;
  END EJECUTAR;
BEGIN
  BASE(6341511, 2026101484, '01'); V_ENT.P_CDGO_AMPRO := NULL;
  EJECUTAR('sin amparo', 1001, 6341511, 2026101484, '01');

  BASE(6341511, 999999999, '01');
  EJECUTAR('aviso inexistente', 1002, 6341511, 999999999, '01');

  BASE(6341511, 2026101484, '01');
  EJECUTAR('RN-229 concepto 01', 0, 6341511, 2026101484, '01');

  BASE(6341511, 2026101484, '02');
  EJECUTAR('RN-229 concepto 02', 0, 6341511, 2026101484, '02');

  BASE(11911099, 2026101439, '01');
  EJECUTAR('RN-229-B concepto base RM01', 0, 11911099, 2026101439, '01');
END;
/

-- ===========================================================================
-- 5. PRC_VALIDAR_CUOTA (escribe; ROLLBACK)
--    Cada aumento de canon (01) debe tener el aumento de cuota (02) del mismo dia (RN-211). Sin el, lo inserta con ceros.
--    a) 1001 sin mora. b) 1002 aviso inexistente.
--    c) 2026095775 ya tiene los dos aumentos: codigo 0 y AMNTOS_SNSTROS 02 no cambia.
--    d) 2026101468 tiene el aumento 01 de 2026-11-01 sin 02: codigo 0 y el conteo de 02 sube de 0 a 1.
--    e) 2026101468 dos veces seguidas en la misma sesion: la segunda no inserta (queda en 1).
--    El caso de dos aumentos 02 el mismo dia (1012) no tiene datos en DEV.
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_SOL NUMBER, P_SIN NUMBER, P_MORA DATE) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO     := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD := P_SOL;
    V_ENT.P_NMRO_SNSTRO := P_SIN;
    V_ENT.P_RAM_CDGO    := '12';
    V_ENT.P_FCHA_MRA    := P_MORA;
  END BASE;

  FUNCTION CUOTAS(P_SOL NUMBER, P_SIN NUMBER) RETURN NUMBER IS
    V_N NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_N FROM ADMSISA.AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = P_SIN AND AMN_SLCTUD = P_SOL AND AMN_CNCPTO = '02';
    RETURN V_N;
  END CUOTAS;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER, P_SOL NUMBER, P_SIN NUMBER, P_DELTA NUMBER) IS
    V_ANTES NUMBER := CUOTAS(P_SOL, P_SIN);
    V_DESP  NUMBER;
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(V_ENT, FALSE, V_RES);
    V_DESP := CUOTAS(P_SOL, P_SIN);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || ' aumentos 02] antes=' || V_ANTES || ' despues=' || V_DESP
                         || ' variacion esperada=' || P_DELTA || ' => '
                         || CASE WHEN V_DESP - V_ANTES = P_DELTA THEN 'OK' ELSE 'FALLA' END);
  END EJECUTAR;
BEGIN
  BASE(5093632, 2026101468, NULL);
  EJECUTAR('sin mora', 1001, 5093632, 2026101468, 0);

  BASE(5093632, 999999999, DATE '2026-10-01');
  EJECUTAR('aviso inexistente', 1002, 5093632, 999999999, 0);
  ROLLBACK;

  BASE(11737828, 2026095775, DATE '2026-09-01');
  EJECUTAR('RN-211 aumentos completos', 0, 11737828, 2026095775, 0);
  ROLLBACK;

  BASE(5093632, 2026101468, DATE '2026-10-01');
  EJECUTAR('RN-211 falta el aumento 02', 0, 5093632, 2026101468, 1);

  BASE(5093632, 2026101468, DATE '2026-10-01');
  EJECUTAR('RN-211 segunda vez no inserta', 0, 5093632, 2026101468, 0);
  ROLLBACK;
END;
/

-- ===========================================================================
-- 6. PRC_CAMBIAR_SEGURO: solo ramas que terminan ANTES de PRC_NOVEDADES (no escriben)
--    La rama completa (aumento al seguro, RN-206 a RN-210-B, RN-096 y la actualizacion de VLRES_SNSTROS y acumulados) llama
--    a PKG_OPERACION.PRC_NOVEDADES, que hace COMMIT propio: no se ensaya aqui. Se deja para un ambiente aislado.
--    a) 1001 sin P_ADICIONALES. b) P_GENERA = S: termina en 0 sin hacer nada (RN-NEW-02).
--    c) avisado igual al previo: 0 sin hacer nada. d) RN-099: recuperacion RE01 en cero, 1003.
--    e) RN-205: avisado 0 en el concepto 01, 1007. f) RN-098: concepto 23 (tipo S, sin base) con avisado sobre el
--       constituido y el asegurado, 1006 (con la notificacion 1101 de RN-097 antes del rechazo).
--    Cada caso imprime VSN_VLOR_AVSDO antes y despues para comprobar que nada se escribio.
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_SOL NUMBER, P_SIN NUMBER, P_AMP VARCHAR2, P_CNC VARCHAR2, P_AVISADO NUMBER, P_PREVIO NUMBER) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO           := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD       := P_SOL;
    V_ENT.P_NMRO_SNSTRO       := P_SIN;
    V_ENT.P_RAM_CDGO          := '12';
    V_ENT.P_FCHA_MRA          := DATE '2026-10-01';
    V_ENT.P_CDGO_AMPRO        := P_AMP;
    V_ENT.P_CNCPTO_VLOR       := P_CNC;
    V_ENT.P_VLOR_AVSDO        := P_AVISADO;
    V_ENT.P_VLOR_AVSDO_PREVIO := P_PREVIO;
    V_ENT.P_ADICIONALES       := 'N';
  END BASE;

  FUNCTION AVISADO(P_SIN NUMBER, P_AMP VARCHAR2, P_CNC VARCHAR2) RETURN VARCHAR2 IS
    V_N NUMBER;
  BEGIN
    SELECT VSN_VLOR_AVSDO INTO V_N FROM ADMSISA.VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = P_SIN AND VSN_RAM_CDGO = '12' AND VSN_CDGO_AMPRO = P_AMP AND VSN_CNCPTO_VLOR = P_CNC;
    RETURN TO_CHAR(V_N);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'sin fila';
  END AVISADO;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER) IS
    V_ANTES VARCHAR2(40) := AVISADO(V_ENT.P_NMRO_SNSTRO, V_ENT.P_CDGO_AMPRO, V_ENT.P_CNCPTO_VLOR);
    V_DESP  VARCHAR2(40);
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(V_ENT, FALSE, V_RES);
    V_DESP := AVISADO(V_ENT.P_NMRO_SNSTRO, V_ENT.P_CDGO_AMPRO, V_ENT.P_CNCPTO_VLOR);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || ' sin escritura] VSN_VLOR_AVSDO antes=' || V_ANTES || ' despues=' || V_DESP
                         || ' => ' || CASE WHEN V_ANTES = V_DESP THEN 'OK' ELSE 'FALLA' END);
    ROLLBACK;
  END EJECUTAR;
BEGIN
  BASE(6341511, 2026101484, '01', '01', 2000000, 1900711); V_ENT.P_ADICIONALES := NULL;
  EJECUTAR('sin P_ADICIONALES', 1001);

  BASE(6341511, 2026101484, '01', '01', 2000000, 1900711); V_ENT.P_GENERA := 'S';
  EJECUTAR('RN-NEW-02 carga automatica no hace nada', 0);

  BASE(6341511, 2026101484, '01', '01', 1900711, 1900711);
  EJECUTAR('RN-NEW-02 avisado igual al previo', 0);

  BASE(11520574, 2026101491, '01', 'RE01', 0, 4834600);
  EJECUTAR('RN-099 recuperacion en cero', 1003);

  BASE(6341511, 2026101484, '01', '01', 0, 1900711);
  EJECUTAR('RN-205 avisado en cero', 1007);

  BASE(2689315, 2006012467, '09', '23', 30000, 9666);
  EJECUTAR('RN-098 sin concepto de recuperacion mensual', 1006);
END;
/

-- ===========================================================================
-- 7. PRC_VALIDAR_EDICION_CONCEPTO (solo lectura)
--    El avisado nuevo se multiplica por los periodos del concepto y se compara con VSN_VLOR_AVSDO.
--    Concepto de siniestro (S) con valor distinto: 1004 (RN-094). Otro tipo con valor distinto: 1005 (RN-NEW-06).
--    Valor igual, concepto sin fila (RN-093: tambien sin tipo) o concepto no registrado: 0.
--    a) 1001 sin usuario. b) 1001 avisado negativo. c) 1002 aviso inexistente.
--    d) 03 no registrado en 2026101484: 0.     e) concepto 99 sin tipo ni fila: 0.
--    f) 01 con el mismo avisado: 0.            g) 01 con avisado distinto: 1004.
--    h) 02 con avisado distinto: 1004.         i) RE01 (recuperacion, 2 periodos) con el mismo avisado: 0.
--    j) RE01 con avisado distinto: 1005.
-- ===========================================================================
DECLARE
  V_ENT ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_VAC ADMSISA.PKG_LQDCN_SNSTROS.T_ENTRADA;
  V_RES ADMSISA.PKG_LQDCN_SNSTROS.T_RESULTADO;

  PROCEDURE BASE(P_SOL NUMBER, P_SIN NUMBER, P_CNC VARCHAR2, P_AVISADO NUMBER) IS
  BEGIN
    V_ENT := V_VAC;
    V_ENT.P_USUARIO     := 'QA_LQDCN';
    V_ENT.P_NMRO_SLCTUD := P_SOL;
    V_ENT.P_NMRO_SNSTRO := P_SIN;
    V_ENT.P_RAM_CDGO    := '12';
    V_ENT.P_FCHA_MRA    := DATE '2026-10-01';
    V_ENT.P_CDGO_AMPRO  := '01';
    V_ENT.P_CNCPTO_VLOR := P_CNC;
    V_ENT.P_VLOR_AVSDO  := P_AVISADO;
  END BASE;

  PROCEDURE EJECUTAR(P_CASO VARCHAR2, P_ESPERADO PLS_INTEGER, P_REGLA VARCHAR2) IS
  BEGIN
    ADMSISA.PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(V_ENT, V_RES);
    DBMS_OUTPUT.PUT_LINE('RESULTADO [' || P_CASO || '] codigo=' || V_RES.CODIGO || ' esperado=' || P_ESPERADO
                         || ' regla=' || NVL(V_RES.REGLA, '-') || ' (esperada ' || P_REGLA || ') => '
                         || CASE WHEN V_RES.CODIGO = P_ESPERADO THEN 'OK' ELSE 'FALLA' END);
    DBMS_OUTPUT.PUT_LINE('    mensaje=' || V_RES.MENSAJE);
  END EJECUTAR;
BEGIN
  BASE(6341511, 2026101484, '01', 1900711); V_ENT.P_USUARIO := NULL;
  EJECUTAR('sin usuario', 1001, '-');

  BASE(6341511, 2026101484, '01', -1);
  EJECUTAR('avisado negativo', 1001, '-');

  BASE(6341511, 999999999, '01', 1900711);
  EJECUTAR('aviso inexistente', 1002, '-');

  BASE(6341511, 2026101484, '03', 100000);
  EJECUTAR('RN-093 concepto 03 no registrado', 0, '-');

  BASE(6341511, 2026101484, '99', 100000);
  EJECUTAR('RN-093 concepto 99 sin tipo', 0, '-');

  BASE(6341511, 2026101484, '01', 1900711);
  EJECUTAR('mismo avisado en el concepto 01', 0, '-');

  BASE(6341511, 2026101484, '01', 2000000);
  EJECUTAR('RN-094 concepto 01 con otro avisado', 1004, 'RN-094');

  BASE(6341511, 2026101484, '02', 700000);
  EJECUTAR('RN-094 concepto 02 con otro avisado', 1004, 'RN-094');

  BASE(11520574, 2026101491, 'RE01', 2417300);
  EJECUTAR('mismo avisado en RE01 (4.834.600 / 2)', 0, '-');

  BASE(11520574, 2026101491, 'RE01', 3000000);
  EJECUTAR('RN-NEW-06 RE01 con otro avisado', 1005, 'RN-NEW-06');
END;
/
