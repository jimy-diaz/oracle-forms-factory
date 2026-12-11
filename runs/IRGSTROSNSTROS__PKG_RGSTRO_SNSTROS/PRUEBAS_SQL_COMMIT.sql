/*
  Version con COMMIT de PRUEBAS_SQL_TRAZA.sql para PKG_RGSTRO_SNSTROS (solo DEV, esquema ADMSISA).
  Los bloques 1 a 3 escriben de verdad y el bloque 4 solo lee y compara contra el estado anterior.

  Seguro por defecto: cada bloque que escribe tiene V_AUTORIZO BOOLEAN := FALSE. Con FALSE el bloque es un ensayo
  (P_CONFIRMAR => FALSE y ROLLBACK, igual que PRUEBAS_SQL_TRAZA.sql). Con V_AUTORIZO := TRUE llama al paquete con
  P_CONFIRMAR => TRUE: el paquete hace COMMIT si el codigo es 0 y ROLLBACK si no. Quien confirma es la persona:
    python -X utf8 tools/ejecutar_bloque_traza.py --archivo PRUEBAS_SQL_COMMIT.sql --bloque 1 --set V_AUTORIZO=TRUE

  Orden recomendado para un ciclo completo: 1 alta, 4 verificar, 2 borrar un concepto, 4 verificar, 3 anular, 4 verificar.
  Cada bloque de escritura imprime al final la linea "PARA VERIFICAR" con los valores que recibe el bloque 4.

  Que deja un COMMIT (ver EXITO_CONTROLADO/LOTE_RAMAS/RESULTADO_COMMIT_RAMAS.md, seccion 3):
    alta     INSERT en DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS, AMPROS_SNSTROS, SNSTROS_NUEVOS, VLRES_SNSTROS (1 por concepto),
             VLRES_DDAS (1 por concepto) y DDAS_ARRNDTRIOS (1 por arrendatario); UPDATE de NMRCION_SNSTROS; colas MIG_* del
             CRM; en la rama nunca asegurada tambien DIRECCIONES y SLCTDES_ENVIAR_AREAS; tablas remotas por triggers
             (DEUDAS_CLIENTES, DEUDORES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION). No escribe reserva ni liquidacion.
    borrar   DELETE del concepto en VLRES_SNSTROS y VLRES_DDAS (queda imagen en HSTRCO_VLRES_SNSTROS y VLRES_DDAS_IMG con
             la fecha de la fila original, no la del borrado).
    anular   UPDATE del aviso a estado 06/02, filas nuevas en ESTDOS_SNSTROS y ESTDOS_DDAS_VGNTES. Dispara el ORA-04092
             benigno de CO532_TR_SINCRONIZA_SINIESTRO (informar al dueño de CO532).
  Despues de un alta confirmada no hay limpieza: el siniestro existe y la bitacora autonoma CO532_AUD_DIST es legitima. Un
  ENSAYO (V_AUTORIZO FALSE) si deja filas autonomas en CO532_AUD_DIST sin siniestro: limpiar con
  EXITO_CONTROLADO/BORRADOR_limpieza_exito_controlado.sql (la ejecuta la persona o el DBA, nunca la fabrica).
  Para devolver un siniestro de prueba no se borran filas: se anula (bloque 3).

  Los bloques 1 a 3 usan el usuario QA_EXITO_CTRL. El Flashback del bloque 4 solo llega hasta donde alcance el UNDO de DEV.
*/
SET SERVEROUTPUT ON SIZE UNLIMITED
SET DEFINE OFF

-- ===========================================================================
-- 1. PRC_REGISTRAR_SINIESTRO: alta con COMMIT
--    Candidatas de la rama "retirada sin estudio" ensayadas con codigo 0 y sin siniestro confirmado:
--    7309894 (sucursal 513) y 10427617 (sucursal 7610). Mas en EXITO_CONTROLADO/consultas_candidatas_alta.sql.
--    Si la solicitud ya tiene siniestro con esa mora el bloque se detiene antes de llamar al paquete (RN-025, 1102).
--    La mora por defecto es hoy menos 10 dias; cambiala con --set V_MORA="TRUNC(SYSDATE) - 12".
-- ===========================================================================
DECLARE
  V_AUTORIZO  BOOLEAN := FALSE;
  V_SOLICITUD NUMBER  := 7309894;
  V_SUCURSAL  NUMBER  := 513;
  V_MORA      DATE    := TRUNC(SYSDATE) - 10;
  V_ENT       ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_SAL       ADMSISA.PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
  V_RES       ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_T0        TIMESTAMP;
  V_N         NUMBER;

  FUNCTION CUENTA(P_TABLA VARCHAR2, P_SQL VARCHAR2) RETURN VARCHAR2 IS
    V_C NUMBER;
  BEGIN
    EXECUTE IMMEDIATE P_SQL INTO V_C USING V_SOLICITUD, V_MORA;
    RETURN RPAD(P_TABLA, 24) || V_C;
  EXCEPTION
    WHEN OTHERS THEN
      RETURN RPAD(P_TABLA, 24) || 'n/d ' || SUBSTR(SQLERRM, 1, 60);
  END CUENTA;
BEGIN
  SELECT COUNT(*) INTO V_N FROM ADMSISA.DDAS_VGNTES_ARRNDMNTOS
   WHERE DVA_NMRO_SLCTUD = V_SOLICITUD AND DVA_FCHA_MRA = V_MORA;
  IF V_N > 0 THEN
    DBMS_OUTPUT.PUT_LINE('*** DETENIDO: la solicitud ' || V_SOLICITUD || ' ya tiene ' || V_N || ' deuda(s) con mora '
                         || TO_CHAR(V_MORA, 'YYYY-MM-DD') || '. Cambia V_SOLICITUD o V_MORA.');
    RETURN;
  END IF;

  V_T0 := SYSTIMESTAMP;
  DBMS_OUTPUT.PUT_LINE('MODO ' || CASE WHEN V_AUTORIZO THEN 'COMMIT (P_CONFIRMAR TRUE)' ELSE 'ENSAYO (ROLLBACK)' END
                       || ' solicitud=' || V_SOLICITUD || ' sucursal=' || V_SUCURSAL || ' mora=' || TO_CHAR(V_MORA, 'YYYY-MM-DD')
                       || ' t0=' || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS.FF3'));

  V_ENT.P_USUARIO            := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD        := V_SOLICITUD;
  V_ENT.P_CDGO_SUCURSAL      := V_SUCURSAL;
  V_ENT.P_CDGO_COMPANIA      := 40;
  V_ENT.P_FCHA_AVISO         := TRUNC(SYSDATE);
  V_ENT.P_FCHA_MRA           := V_MORA;
  V_ENT.P_DIRECCION_INMUEBLE := 'DIRECCION DE PRUEBA QA';
  -- P_NMRO_SNSTRO nulo = alta; P_CONCEPTOS vacio = carga automatica de conceptos
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(V_ENT, V_AUTORIZO, V_SAL, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE || ' siniestro=' || V_SAL.NMRO_SNSTRO);

  IF V_RES.CODIGO = 0 THEN
    DBMS_OUTPUT.PUT_LINE('--- Filas vistas por esta sesion ' || CASE WHEN V_AUTORIZO THEN '(ya confirmadas)' ELSE '(antes del ROLLBACK)' END);
    DBMS_OUTPUT.PUT_LINE(CUENTA('DDAS_VGNTES_ARRNDMNTOS',
      'SELECT COUNT(*) FROM ddas_vgntes_arrndmntos WHERE dva_nmro_slctud = :1 AND dva_fcha_mra = :2'));
    DBMS_OUTPUT.PUT_LINE(CUENTA('VLRES_DDAS',
      'SELECT COUNT(*) FROM vlres_ddas WHERE vld_nmro_slctud = :1 AND vld_fcha_mra = :2'));
    DBMS_OUTPUT.PUT_LINE(CUENTA('DDAS_ARRNDTRIOS',
      'SELECT COUNT(*) FROM ddas_arrndtrios WHERE dar_nmro_slctud = :1 AND dar_fcha_mra = :2'));
    DBMS_OUTPUT.PUT_LINE(CUENTA('SNSTROS_NUEVOS',
      'SELECT COUNT(*) FROM snstros_nuevos WHERE snv_nmro_item = :1 AND snv_fcha_mra = :2'));
    DBMS_OUTPUT.PUT_LINE(CUENTA('MVNTOS_RSRVA (esperado 0)',
      'SELECT COUNT(*) FROM mvntos_rsrva WHERE mre_nmro_item = :1 AND mre_fcha_mra = :2'));
    DBMS_OUTPUT.PUT_LINE('PARA VERIFICAR: --bloque 4 --set V_SOLICITUD=' || V_SOLICITUD || ' --set V_SINIESTRO=' || V_SAL.NMRO_SNSTRO
                         || ' --set V_MORA="DATE ''' || TO_CHAR(V_MORA, 'YYYY-MM-DD') || '''" --set V_T0="TIMESTAMP '''
                         || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS') || '''"');
  END IF;

  IF NOT V_AUTORIZO OR V_RES.CODIGO <> 0 THEN
    ROLLBACK;
  END IF;
END;
/

-- ===========================================================================
-- 2. PRC_BORRAR_CONCEPTO con COMMIT
--    Por defecto: solicitud 11520574, siniestro 2026101491 (RE01 y RE02, estado 01). Borrar RE02 deja RE01 y debe dar 0.
--    Borrar el unico concepto que queda da 1036 y no escribe. Despues del COMMIT, el concepto ya no existe: para repetir,
--    usa otro concepto o siniestro (consulta antes con el bloque 4).
-- ===========================================================================
DECLARE
  V_AUTORIZO  BOOLEAN := FALSE;
  V_SOLICITUD NUMBER  := 11520574;
  V_SINIESTRO NUMBER  := 2026101491;
  V_MORA      DATE    := DATE '2026-11-23';
  V_ENT       ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES       ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_T0        TIMESTAMP;

  FUNCTION CONCEPTOS RETURN VARCHAR2 IS
    V_LISTA VARCHAR2(200);
  BEGIN
    FOR R IN (SELECT VSN_CNCPTO_VLOR, VSN_VLOR_AVSDO FROM ADMSISA.VLRES_SNSTROS
               WHERE VSN_NMRO_SNSTRO = V_SINIESTRO AND VSN_RAM_CDGO = '12' ORDER BY VSN_CNCPTO_VLOR) LOOP
      V_LISTA := V_LISTA || R.VSN_CNCPTO_VLOR || '=' || R.VSN_VLOR_AVSDO || ' ';
    END LOOP;
    RETURN NVL(V_LISTA, '(sin conceptos)');
  END CONCEPTOS;

  FUNCTION AVISADO RETURN VARCHAR2 IS
    V_N NUMBER;
  BEGIN
    SELECT SNA_VLOR_AVSDO INTO V_N FROM ADMSISA.AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = V_SINIESTRO AND SNA_RAM_CDGO = '12';
    RETURN TO_CHAR(V_N);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'sin aviso';
  END AVISADO;
BEGIN
  V_T0 := SYSTIMESTAMP;
  DBMS_OUTPUT.PUT_LINE('MODO ' || CASE WHEN V_AUTORIZO THEN 'COMMIT (P_CONFIRMAR TRUE)' ELSE 'ENSAYO (ROLLBACK)' END
                       || ' siniestro=' || V_SINIESTRO || ' t0=' || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS.FF3'));
  DBMS_OUTPUT.PUT_LINE('ANTES    conceptos: ' || CONCEPTOS || ' | avisado del siniestro: ' || AVISADO);

  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := V_SOLICITUD;
  V_ENT.P_FCHA_MRA    := V_MORA;
  V_ENT.P_NMRO_SNSTRO := V_SINIESTRO;
  V_ENT.P_RAM_CDGO    := '12';
  V_ENT.P_CDGO_AMPRO  := '01';
  V_ENT.P_CNCPTO_VLOR := 'RE02';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(V_ENT, V_AUTORIZO, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  DBMS_OUTPUT.PUT_LINE('DESPUES  conceptos: ' || CONCEPTOS || ' | avisado del siniestro: ' || AVISADO
                       || CASE WHEN V_AUTORIZO THEN ' (confirmado)' ELSE ' (antes del ROLLBACK)' END);
  DBMS_OUTPUT.PUT_LINE('PARA VERIFICAR: --bloque 4 --set V_SOLICITUD=' || V_SOLICITUD || ' --set V_SINIESTRO=' || V_SINIESTRO
                       || ' --set V_MORA="DATE ''' || TO_CHAR(V_MORA, 'YYYY-MM-DD') || '''" --set V_T0="TIMESTAMP '''
                       || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS') || '''"');

  IF NOT V_AUTORIZO OR V_RES.CODIGO <> 0 THEN
    ROLLBACK;
  END IF;
END;
/

-- ===========================================================================
-- 3. PRC_ANULAR_SINIESTRO con COMMIT
--    Por defecto: solicitud 923872, siniestro 2026101493 (estado 01). Rechazo esperado: 1107 si el siniestro ya tiene
--    pagos; 1201 si no existe. Con codigo 0 el aviso pasa a 06/02. Anular un siniestro ya anulado se rechaza: para
--    repetir, usa otro de la lista (2026101490 a 2026101498; las moras estan en LOTE_RAMAS/RESULTADO_COMMIT_RAMAS.md).
-- ===========================================================================
DECLARE
  V_AUTORIZO  BOOLEAN := FALSE;
  V_SOLICITUD NUMBER  := 923872;
  V_SINIESTRO NUMBER  := 2026101493;
  V_MORA      DATE    := DATE '2026-11-23';
  V_ENT       ADMSISA.PKG_RGSTRO_SNSTROS.T_ENTRADA;
  V_RES       ADMSISA.PKG_RGSTRO_SNSTROS.T_RESULTADO;
  V_T0        TIMESTAMP;

  FUNCTION ESTADO RETURN VARCHAR2 IS
    V_E VARCHAR2(10);
    V_P VARCHAR2(10);
  BEGIN
    SELECT SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO INTO V_E, V_P
      FROM ADMSISA.AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = V_SINIESTRO AND SNA_RAM_CDGO = '12';
    RETURN V_E || '/' || V_P;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RETURN 'sin aviso';
  END ESTADO;
BEGIN
  V_T0 := SYSTIMESTAMP;
  DBMS_OUTPUT.PUT_LINE('MODO ' || CASE WHEN V_AUTORIZO THEN 'COMMIT (P_CONFIRMAR TRUE)' ELSE 'ENSAYO (ROLLBACK)' END
                       || ' siniestro=' || V_SINIESTRO || ' t0=' || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS.FF3'));
  DBMS_OUTPUT.PUT_LINE('ANTES    estado del aviso (estado/pago): ' || ESTADO || ' (alta = 01/00, anulado = 06/02)');

  V_ENT.P_USUARIO     := 'QA_EXITO_CTRL';
  V_ENT.P_NMRO_SLCTUD := V_SOLICITUD;
  V_ENT.P_FCHA_MRA    := V_MORA;
  V_ENT.P_NMRO_SNSTRO := V_SINIESTRO;
  V_ENT.P_RAM_CDGO    := '12';
  ADMSISA.PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(V_ENT, V_AUTORIZO, V_RES);
  DBMS_OUTPUT.PUT_LINE('RESULTADO codigo=' || V_RES.CODIGO || ' estado=' || V_RES.ESTADO || ' regla=' || V_RES.REGLA
                       || ' mensaje=' || V_RES.MENSAJE);
  DBMS_OUTPUT.PUT_LINE('DESPUES  estado del aviso: ' || ESTADO
                       || CASE WHEN V_AUTORIZO THEN ' (confirmado)' ELSE ' (antes del ROLLBACK)' END);
  DBMS_OUTPUT.PUT_LINE('PARA VERIFICAR: --bloque 4 --set V_SOLICITUD=' || V_SOLICITUD || ' --set V_SINIESTRO=' || V_SINIESTRO
                       || ' --set V_MORA="DATE ''' || TO_CHAR(V_MORA, 'YYYY-MM-DD') || '''" --set V_T0="TIMESTAMP '''
                       || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS') || '''"');

  IF NOT V_AUTORIZO OR V_RES.CODIGO <> 0 THEN
    ROLLBACK;
  END IF;
END;
/

-- ===========================================================================
-- 4. VERIFICAR (solo lectura): filas de un siniestro ahora y antes de V_T0
--    Por cada tabla muestra el conteo con Flashback en V_T0 ("antes"), el conteo actual ("ahora") y la diferencia.
--    Si "antes" y "ahora" son iguales, lo escrito no esta confirmado (o el paso no escribio en esa tabla). Lee de una
--    sesion distinta a la que escribio, asi que solo ve lo confirmado.
--    V_T0 por defecto = hace 30 minutos. Usa la linea PARA VERIFICAR de cada bloque (trae su t0). Si V_T0 es mas antiguo que
--    el UNDO de DEV, "antes" sale n/d (ORA-08180) y solo sirve el conteo "ahora"; para un siniestro viejo compara con
--    EXITO_CONTROLADO/verificar_*.md.
--    Valores por defecto: el siniestro 2026101493 anulado o por anular.
--    Una tabla que no admita Flashback o sin permiso de lectura sale como n/d con su error.
-- ===========================================================================
DECLARE
  V_SOLICITUD NUMBER    := 923872;
  V_SINIESTRO NUMBER    := 2026101493;
  V_MORA      DATE      := DATE '2026-11-23';
  V_T0        TIMESTAMP := SYSTIMESTAMP - INTERVAL '30' MINUTE;
  V_RAMO      CONSTANT VARCHAR2(2) := '12';

  PROCEDURE LINEA(P_TABLA VARCHAR2, P_ANTES NUMBER, P_AHORA NUMBER, P_NOTA VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(P_TABLA, 26) || ' antes=' || LPAD(NVL(TO_CHAR(P_ANTES), 'n/d'), 3) || ' ahora=' || LPAD(P_AHORA, 3)
                         || ' dif=' || LPAD(NVL(TO_CHAR(P_AHORA - P_ANTES, 'S99'), 'n/d'), 4) || '  ' || P_NOTA);
  END LINEA;

  PROCEDURE NO_DISPONIBLE(P_TABLA VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(P_TABLA, 26) || ' n/d ' || SUBSTR(SQLERRM, 1, 70));
  END NO_DISPONIBLE;

  -- Tabla con filtro por solicitud y mora
  PROCEDURE POR_SOLICITUD(P_TABLA VARCHAR2, P_COL_SOL VARCHAR2, P_COL_MORA VARCHAR2, P_NOTA VARCHAR2) IS
    V_DONDE VARCHAR2(200) := ' WHERE ' || P_COL_SOL || ' = :s AND ' || P_COL_MORA || ' = :m';
    V_AHORA NUMBER;
    V_ANTES NUMBER;
  BEGIN
    EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || V_DONDE INTO V_AHORA USING V_SOLICITUD, V_MORA;
    BEGIN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || ' AS OF TIMESTAMP :t' || V_DONDE INTO V_ANTES
        USING V_T0, V_SOLICITUD, V_MORA;
    EXCEPTION
      WHEN OTHERS THEN
        V_ANTES := NULL; -- sin Flashback (ORA-08180 si V_T0 es muy antiguo): se muestra solo el conteo actual
    END;
    LINEA(P_TABLA, V_ANTES, V_AHORA, P_NOTA);
  EXCEPTION
    WHEN OTHERS THEN
      NO_DISPONIBLE(P_TABLA);
  END POR_SOLICITUD;

  -- Tabla con filtro por siniestro y ramo (P_COL_RAMO nulo: solo siniestro)
  PROCEDURE POR_SINIESTRO(P_TABLA VARCHAR2, P_COL_SIN VARCHAR2, P_COL_RAMO VARCHAR2, P_NOTA VARCHAR2) IS
    V_AHORA NUMBER;
    V_ANTES NUMBER;
  BEGIN
    IF P_COL_RAMO IS NULL THEN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || ' WHERE ' || P_COL_SIN || ' = :s' INTO V_AHORA USING V_SINIESTRO;
    ELSE
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || ' WHERE ' || P_COL_SIN || ' = :s AND ' || P_COL_RAMO || ' = :r'
        INTO V_AHORA USING V_SINIESTRO, V_RAMO;
    END IF;
    BEGIN
      IF P_COL_RAMO IS NULL THEN
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || ' AS OF TIMESTAMP :t WHERE ' || P_COL_SIN || ' = :s'
          INTO V_ANTES USING V_T0, V_SINIESTRO;
      ELSE
        EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM ' || P_TABLA || ' AS OF TIMESTAMP :t WHERE ' || P_COL_SIN || ' = :s AND '
          || P_COL_RAMO || ' = :r' INTO V_ANTES USING V_T0, V_SINIESTRO, V_RAMO;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        V_ANTES := NULL;
    END;
    LINEA(P_TABLA, V_ANTES, V_AHORA, P_NOTA);
  EXCEPTION
    WHEN OTHERS THEN
      NO_DISPONIBLE(P_TABLA);
  END POR_SINIESTRO;

  PROCEDURE ESTADO_AVISO IS
    V_ESTADO VARCHAR2(10);
    V_PAGO   VARCHAR2(10);
    V_AVSDO  NUMBER;
  BEGIN
    SELECT SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_VLOR_AVSDO INTO V_ESTADO, V_PAGO, V_AVSDO
      FROM ADMSISA.AVSOS_SNSTROS WHERE SNA_NMRO_SNSTRO = V_SINIESTRO AND SNA_RAM_CDGO = V_RAMO;
    DBMS_OUTPUT.PUT_LINE('AVISO ahora: estado/pago=' || V_ESTADO || '/' || V_PAGO || ' avisado=' || V_AVSDO
                         || '  (alta 01/00, anulado 06/02)');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.PUT_LINE('AVISO ahora: el siniestro ' || V_SINIESTRO || ' no existe o no esta confirmado');
  END ESTADO_AVISO;

  PROCEDURE CONSECUTIVO IS
    V_AHORA NUMBER;
    V_ANTES NUMBER;
  BEGIN
    SELECT NMS_ULTMO_SNSTRO_ASGNDO INTO V_AHORA FROM ADMSISA.NMRCION_SNSTROS WHERE NMS_RAM_CDGO = V_RAMO;
    BEGIN
      EXECUTE IMMEDIATE 'SELECT NMS_ULTMO_SNSTRO_ASGNDO FROM ADMSISA.NMRCION_SNSTROS AS OF TIMESTAMP :t WHERE NMS_RAM_CDGO = :r'
        INTO V_ANTES USING V_T0, V_RAMO;
    EXCEPTION
      WHEN OTHERS THEN
        V_ANTES := NULL;
    END;
    DBMS_OUTPUT.PUT_LINE('CONSECUTIVO del ramo ' || V_RAMO || ': antes=' || NVL(TO_CHAR(V_ANTES), 'n/d') || ' ahora=' || V_AHORA
                         || '  (sube 1 por cada alta confirmada)');
  EXCEPTION
    WHEN OTHERS THEN
      NO_DISPONIBLE('NMRCION_SNSTROS');
  END CONSECUTIVO;

  PROCEDURE HISTORIA IS
  BEGIN
    FOR R IN (SELECT HVS_OPRCION, COUNT(*) N FROM ADMSISA.HSTRCO_VLRES_SNSTROS
               WHERE HVS_NMRO_SNSTRO = V_SINIESTRO GROUP BY HVS_OPRCION ORDER BY HVS_OPRCION) LOOP
      DBMS_OUTPUT.PUT_LINE('HSTRCO_VLRES_SNSTROS operacion ' || R.HVS_OPRCION || ': ' || R.N || ' fila(s)  (I alta, U cambio, D borrado)');
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      NO_DISPONIBLE('HSTRCO_VLRES_SNSTROS');
  END HISTORIA;

  PROCEDURE BITACORA IS
    V_N   NUMBER;
    V_MIN NUMBER;
    V_MAX NUMBER;
  BEGIN
    SELECT COUNT(*), MIN(COD_AUD), MAX(COD_AUD) INTO V_N, V_MIN, V_MAX
      FROM ADMSISA.CO532_AUD_DIST WHERE TO_CHAR(SINIESTRO_COD_SIN) = TO_CHAR(V_SINIESTRO);
    DBMS_OUTPUT.PUT_LINE('CO532_AUD_DIST (autonoma, por siniestro): ' || V_N || ' fila(s), COD_AUD ' || V_MIN || ' a ' || V_MAX);
  EXCEPTION
    WHEN OTHERS THEN
      NO_DISPONIBLE('CO532_AUD_DIST');
  END BITACORA;
BEGIN
  DBMS_OUTPUT.PUT_LINE('VERIFICAR solicitud=' || V_SOLICITUD || ' siniestro=' || V_SINIESTRO || ' mora=' || TO_CHAR(V_MORA, 'YYYY-MM-DD')
                       || ' desde t0=' || TO_CHAR(V_T0, 'YYYY-MM-DD HH24:MI:SS'));
  ESTADO_AVISO;
  CONSECUTIVO;
  DBMS_OUTPUT.PUT_LINE('--- Alta: filas nuevas (esperado en una retirada sin estudio con RE01 y RE02: 1, 1, 1, 2, 2, arrendatarios, 1)');
  POR_SOLICITUD('DDAS_VGNTES_ARRNDMNTOS', 'DVA_NMRO_SLCTUD', 'DVA_FCHA_MRA', 'INSERT, 1 por deuda');
  POR_SINIESTRO('AVSOS_SNSTROS', 'SNA_NMRO_SNSTRO', 'SNA_RAM_CDGO', 'INSERT, luego UPDATE de la distribucion');
  POR_SINIESTRO('AMPROS_SNSTROS', 'AMS_NMRO_SNSTRO', 'AMS_RAM_CDGO', 'INSERT');
  POR_SINIESTRO('VLRES_SNSTROS', 'VSN_NMRO_SNSTRO', 'VSN_RAM_CDGO', 'INSERT, 1 por concepto; baja con un borrado');
  POR_SOLICITUD('VLRES_DDAS', 'VLD_NMRO_SLCTUD', 'VLD_FCHA_MRA', 'INSERT, 1 por concepto; baja con un borrado');
  POR_SOLICITUD('DDAS_ARRNDTRIOS', 'DAR_NMRO_SLCTUD', 'DAR_FCHA_MRA', 'INSERT, 1 por arrendatario');
  POR_SOLICITUD('SNSTROS_NUEVOS', 'SNV_NMRO_ITEM', 'SNV_FCHA_MRA', 'INSERT');
  POR_SOLICITUD('MVNTOS_RSRVA', 'MRE_NMRO_ITEM', 'MRE_FCHA_MRA', 'esperado 0: el alta no escribe reserva');
  DBMS_OUTPUT.PUT_LINE('--- Colas del CRM (trigger)');
  POR_SINIESTRO('MIG_AVSOS_SNSTROS', 'SNA_NMRO_SNSTRO', NULL, 'INSERT por trigger');
  POR_SINIESTRO('MIG_VLRES_SNSTROS', 'VSN_NMRO_SNSTRO', NULL, 'INSERT por trigger, 1 por concepto');
  DBMS_OUTPUT.PUT_LINE('--- Borrado y anulacion');
  HISTORIA;
  POR_SOLICITUD('VLRES_DDAS_IMG', 'VLD_NMRO_SLCTUD', 'VLD_FCHA_MRA', 'imagen de las filas borradas (VLD_OPRCION = D)');
  POR_SOLICITUD('ESTDOS_SNSTROS', 'ESN_NMRO_SLCTUD', 'ESN_FCHA_SNSTRO', '+1 por cada cambio de estado');
  POR_SOLICITUD('ESTDOS_DDAS_VGNTES', 'EDV_NMRO_SLCTUD', 'EDV_FCHA_MRA', 'historia de la deuda (01 a 04)');
  DBMS_OUTPUT.PUT_LINE('--- Bitacora');
  BITACORA;
END;
/
