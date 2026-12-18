CREATE OR REPLACE PACKAGE BODY ADMSISA.PKG_RGSTRO_SNSTROS AS

  G_ENTRADA_LIQUIDACION PKG_LQDCN_SNSTROS.T_ENTRADA;

  G_TRAZA BOOLEAN := TRUE; -- apagar con FALSE para silenciar las trazas de depuracion

  /* ==========================================================================
     SECCION 1: tipo de contexto y utilidades de resultado y log
     ========================================================================== */

  /* Concepto de valor en trabajo: lo recibido en la entrada mas lo calculado y lo leido de la base. */
  TYPE T_CONCEPTO_CTX IS RECORD (
    CNCPTO_VLOR            VARCHAR2(4),
    DSCRPCION              VARCHAR2(100),
    TPO_VLOR               VARCHAR2(1),
    ESTDO_CNTA             VARCHAR2(1),
    PRDOS                  NUMBER,
    DRV_VLOR_AVSDO         NUMBER        := 0,
    DRV_VLOR_CNSTTDO       NUMBER        := 0,
    DRV_ASGRDO             NUMBER        := 0,
    VSN_VLOR_AVSDO         NUMBER        := 0,
    VSN_VLOR_CNSTTDO       NUMBER        := 0,
    VSN_FCHA_DSDE          DATE,
    VSN_FCHA_HSTA          DATE,
    FCHA_DSDE1             DATE,
    FCHA_HSTA1             DATE,
    DIAS1                  NUMBER,
    VLOR1                  NUMBER,
    FCHA_DSDE2             DATE,
    FCHA_HSTA2             DATE,
    DIAS2                  NUMBER,
    VLOR2                  NUMBER,
    VLOR_AVSDO_PREVIO      NUMBER,
    VLOR_CNSTTDO_PREVIO    NUMBER,
    PRDOS_PREVIO           NUMBER,
    VLOR_BSE               VARCHAR2(4),
    VLOR_DEUDA             NUMBER        := 0,
    VLOR_PGDO_AFIANZADO    NUMBER        := 0,
    EXISTE                 VARCHAR2(1)   := 'N',
    CAMBIO_AVSDO           VARCHAR2(1)   := 'N',
    ORIGEN                 VARCHAR2(1)
  );

  TYPE T_LISTA_CONCEPTOS_CTX IS TABLE OF T_CONCEPTO_CTX INDEX BY PLS_INTEGER;

  /* Contexto de una operacion: entrada, datos de ambiente, banderas, acumulados y datos a persistir. */
  TYPE T_CONTEXTO IS RECORD (
    -- Entrada y notificaciones
    ENTRADA                    T_ENTRADA,
    ADVERTENCIAS               T_LISTA_ADVERTENCIAS,
    MODO                       VARCHAR2(1),
    -- Banderas de estado de la operacion (A alta, M modificacion, D amparo adicional en MODO)
    RETIRADA                   VARCHAR2(1)   := 'N',
    GENERA                     VARCHAR2(1)   := 'N',
    YA_GENERO                  VARCHAR2(1)   := 'N',
    AMBOS                      VARCHAR2(1)   := 'N',
    ADICIONALES                VARCHAR2(1)   := 'N',
    SNSTRO_DOBLE               VARCHAR2(1)   := 'N',
    POLDESEMPLEO               VARCHAR2(1)   := 'N',
    MODO_MIXTO                 VARCHAR2(1)   := 'N',
    AVISO_AUMENTO              VARCHAR2(1)   := 'N',
    VLDO                       VARCHAR2(1)   := 'N',
    FRACCIONADO                VARCHAR2(1)   := 'N',
    ESTUDIADA                  VARCHAR2(1)   := 'N',
    SIN_SEGURO                 VARCHAR2(1)   := 'N',
    REQUIERE_DIRECCION         VARCHAR2(1)   := 'N',
    PUEDE_DESOCUPAR            VARCHAR2(1)   := 'N',
    EXISTE_AVISO               VARCHAR2(1)   := 'N',
    EXISTE_DEUDA               VARCHAR2(1)   := 'N',
    CAMBIO_MORA                VARCHAR2(1)   := 'N',
    CAMBIO_DIAS_DSFSE          VARCHAR2(1)   := 'N',
    DESFASE_ACTIVO             VARCHAR2(1)   := 'N',
    HAY_RIESGO_VIGENTE         VARCHAR2(1)   := 'N',
    HAY_RIESGO_RECIBOS         VARCHAR2(1)   := 'N',
    HAY_AJUSTE_CANON           VARCHAR2(1)   := 'N',
    HAY_AJUSTE_CUOTA           VARCHAR2(1)   := 'N',
    DEUDA_CREADA               VARCHAR2(1)   := 'N',
    AVISO_CREADO               VARCHAR2(1)   := 'N',
    -- Persona titular de la solicitud
    PRS_TPO_IDNTFCCION         VARCHAR2(2),
    PRS_NMRO_IDNTFCCION        NUMBER,
    PRS_NMBRE                  VARCHAR2(200),
    TPO_NIT_REFERENCIA         VARCHAR2(1),
    NMRO_SLCTUD_ARR            NUMBER,
    -- Poliza
    NMRO_PLZA                  NUMBER,
    CLSE_PLZA                  VARCHAR2(2),
    RAM_CDGO                   VARCHAR2(2),
    POLIZA_SIMON               NUMBER,
    TIPO_POLIZA                VARCHAR2(1),
    MARCA_POLIZA               VARCHAR2(1),
    POL_ESTDO                  VARCHAR2(2),
    POL_FCHA_DSDE              DATE,
    POL_FCHA_HSTA              DATE,
    POL_PROVISORIA             VARCHAR2(1)   := 'N',
    POL_ANULADA                VARCHAR2(1)   := 'N',
    SIMON_FCHA_DSDE            DATE,
    SIMON_FCHA_HSTA            DATE,
    PRDO_CARENCIA              VARCHAR2(2),
    DSM_NMRO_PLZA              NUMBER,
    DSM_CLSE_PLZA              VARCHAR2(2),
    DSM_RAM_CDGO               VARCHAR2(2),
    NMRO_CRTFCDO               NUMBER,
    TPO_TSA                    VARCHAR2(1),
    -- Fechas y periodos
    FCHA_AVISO                 DATE,
    FCHA_MRA                   DATE,
    ANT_FCHA_MRA               DATE,
    FCHA_MRA_ULTIMO_SNSTRO     DATE,
    FCHA_DSDE_COBRO            DATE,
    FCHA_HSTA_COBRO            DATE,
    FCHA_PGO                   DATE,
    PRDO_PGO                   VARCHAR2(6),
    PRDO                       VARCHAR2(10),
    PERIODOS                   NUMBER,
    FCHA_RETIRO                DATE,
    FCHA_AUMENTO_RIESGO        DATE,
    FCHA_INGRESO               DATE,
    FCHA_DSCPCION              DATE,
    FCHA_DSDE_PERIODO1         DATE,
    FCHA_VNCMNTO_LIMITE        DATE,
    FCHA_DSDE_LQDCION          DATE,
    -- Riesgo vigente (RSGOS_VGNTES) y riesgo de recibos (RSGOS_RCBOS)
    RV_FCHA_DSDE               DATE,
    RV_FCHA_HSTA               DATE,
    RR_NMRO_CRTFCDO            NUMBER,
    RR_FCHA_DSDE_ACTUAL        DATE,
    RR_FCHA_HSTA_ACTUAL        DATE,
    RR_FCHA_MDFCCION           DATE,
    VLOR_ASGRDO_FLTNTE         NUMBER,
    -- Deuda (DDAS_VGNTES_ARRNDMNTOS)
    DVA_ESTDO                  VARCHAR2(2),
    DVA_DIAS_DSFSE             NUMBER        := 0,
    DVA_VLOR_DSFSE             NUMBER        := 0,
    ANT_DIAS_DSFSE             NUMBER        := 0,
    ANT_VLOR_DSFSE             NUMBER        := 0,
    DVA_REPORTADO              VARCHAR2(1),
    DVA_USRIO                  VARCHAR2(30),
    DVA_FCHA_CRCION            DATE,
    -- Aviso (AVSOS_SNSTROS)
    SNA_NMRO_SNSTRO            NUMBER,
    SNA_RAM_CDGO               VARCHAR2(2),
    SNA_NMRO_PLZA              NUMBER,
    SNA_CLSE_PLZA              VARCHAR2(2),
    SNA_FCHA_AVSO              DATE,
    SNA_CAUSA_SNSTRO           VARCHAR2(2),
    SNA_ESTDO_SNSTRO           VARCHAR2(2),
    SNA_ESTDO_PGO              VARCHAR2(2),
    SNA_TPO_CBRNZA             VARCHAR2(1),
    SNA_DSCRPCION_ESTDO        AVSOS_SNSTROS.SNA_DSCRPCION_ESTDO%TYPE,
    SNA_MARCA_POLIZA           VARCHAR2(1),
    SNA_MARCA_OPERA_SNSTRO     VARCHAR2(1),
    SNA_NMRO_CRTFCDO           NUMBER,
    SNA_POLIZA_SIMON           NUMBER,
    SNA_VLOR_AVSDO             NUMBER        := 0,
    SNA_VLOR_CNSTTDO           NUMBER        := 0,
    SNA_VLOR_SLVMNTO_RCBRO     NUMBER        := 0,
    SNA_FCHA_ULTMO_PGO         DATE,
    SNA_CBRDOR                 VARCHAR2(30),
    SNA_USRIO                  VARCHAR2(30),
    SNA_FCHA_CRCION            DATE,
    SNA_FCHA_MDFCCION          DATE,
    -- Amparo (AMPROS_SNSTROS)
    AMS_CDGO_AMPRO             VARCHAR2(2),
    AMS_DSCRPCION              VARCHAR2(100),
    AMS_TPO_AMPRO              VARCHAR2(1),
    AMS_ESTDO                  VARCHAR2(2),
    AMS_CAUSA_SNSTRO           VARCHAR2(2),
    AMS_VLOR_AVSDO             NUMBER        := 0,
    AMS_VLOR_CNSTTDO           NUMBER        := 0,
    AMS_VLOR_PGDO              NUMBER        := 0,
    AMS_EXISTE                 VARCHAR2(1)   := 'N',
    AMS_USRIO                  VARCHAR2(30),
    AMS_FCHA_CRCION            DATE,
    -- Significados de estado (CG_REF_CODES)
    SGNFCDO_ESTDO_SNSTRO       VARCHAR2(100),
    SGNFCDO_ESTDO_PGO          VARCHAR2(100),
    SGNFCDO_ESTDO_AMPRO        VARCHAR2(100),
    DSCRPCION_CAUSA            VARCHAR2(100),
    -- Conceptos de valor del amparo
    CONCEPTOS                  T_LISTA_CONCEPTOS_CTX,
    IDX_CONCEPTO               PLS_INTEGER   := 0,
    CONCEPTO_BORRADO           VARCHAR2(4),
    CONCEPTOS_RESTANTES        NUMBER        := 0,
    HAY_CONCEPTO_CANON         VARCHAR2(1)   := 'N',
    -- Acumulados de sumarios (SUM_* valor actual, SVE_* valor guardado antes del cambio)
    SUM_SNA_VLOR_AVSDO         NUMBER        := 0,
    SUM_SNA_VLOR_CNSTTDO       NUMBER        := 0,
    SUM_AMS_VLOR_AVSDO         NUMBER        := 0,
    SUM_AMS_VLOR_CNSTTDO       NUMBER        := 0,
    SVE_SNA_VLOR_AVSDO         NUMBER        := 0,
    SVE_SNA_VLOR_CNSTTDO       NUMBER        := 0,
    SVE_AMS_VLOR_AVSDO         NUMBER        := 0,
    SVE_AMS_VLOR_CNSTTDO       NUMBER        := 0,
    SVE_VSN_VLOR_AVSDO         NUMBER        := 0,
    SVE_VSN_VLOR_CNSTTDO       NUMBER        := 0,
    -- Ajuste de canon y cuota, reserva y limite
    AJUSTE_CANON_DIF           NUMBER        := 0,
    AJUSTE_CUOTA_DIF           NUMBER        := 0,
    VLOR_RESERVA               NUMBER        := 0,
    MSG_OBJECION               VARCHAR2(500),
    MSG_RESERVA                VARCHAR2(500),
    -- Arrendatarios y direccion
    ARRENDATARIOS              T_LISTA_ARRENDATARIOS,
    ARRENDATARIOS_INSERTADOS   NUMBER        := 0,
    DIRECCION_ESTUDIO          VARCHAR2(200),
    -- Salidas de las operaciones de consulta y registro
    CONSULTA                   T_CONSULTA_SOLICITUD,
    SALIDA                     T_SALIDA_REGISTRO
  );

  /*
   * Deja el resultado en OK con un mensaje.
   * Origen: convencion de resultado del paquete (sin origen en la forma).
   * @param P_MENSAJE mensaje de exito para el consumidor
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_SET_OK(P_MENSAJE IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    P_RES.CODIGO    := C_OK;
    P_RES.ESTADO    := 'OK';
    P_RES.CATEGORIA := 'OK';
    P_RES.MENSAJE   := SUBSTR(P_MENSAJE, 1, 500);
    P_RES.REGLA     := NULL;
  END PRC_SET_OK;

  /*
   * Deriva la categoria del codigo de resultado.
   * Origen: convencion de resultado del paquete (sin origen en la forma).
   * @param P_CODIGO codigo de resultado
   * @return categoria: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA o INTERNO
   */
  FUNCTION FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    IF P_CODIGO = C_OK THEN
      RETURN 'OK';
    ELSIF P_CODIGO IN (C_ERR_ARRENDATARIO_NO_EXISTE, C_ERR_AMPARO_NO_EXISTE, C_ERR_CONCEPTO_NO_EXISTE,
                       C_ERR_CAUSA_NO_EXISTE, C_ERR_FECHA_RETIRO_NO_ENCONTRADA, C_ERR_RAMO_NO_EXISTE,
                       C_ERR_SINIESTRO_NO_EXISTE, C_ERR_FECHA_AUMENTO_RIESGO, C_ERR_PARAMETRO_CIUDAD,
                       C_ERR_DEUDA_NO_GENERADA, C_ERR_CONSULTA_PERIODO) THEN
      RETURN 'NO_ENCONTRADO';
    ELSIF P_CODIGO BETWEEN C_ERR_SINIESTRO_DOBLE AND C_ERR_ERROR_BD_USUARIO THEN
      RETURN 'CONFLICTO';
    ELSIF P_CODIGO = C_ERR_CONCEPTO_YA_REGISTRADO THEN
      RETURN 'CONFLICTO';
    ELSIF P_CODIGO BETWEEN 1001 AND 1399 THEN
      RETURN 'VALIDACION';
    ELSIF P_CODIGO BETWEEN 2000 AND 2999 THEN
      RETURN 'DEPENDENCIA';
    ELSIF P_CODIGO BETWEEN 5000 AND 5999 THEN
      RETURN 'NOTIFICACION';
    END IF;
    RETURN 'INTERNO';
  END FUN_CATEGORIA;

  /*
   * Trazabilidad de la operacion. El detalle tecnico solo va al log, nunca al consumidor.
   * Origen: convencion de trazabilidad del paquete (sin origen en la forma).
   * @param P_EVENTO  nombre corto del evento
   * @param P_DETALLE detalle tecnico del evento
   */
  PROCEDURE PRC_LOG(P_EVENTO IN VARCHAR2, P_DETALLE IN VARCHAR2) IS
  BEGIN
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(SUBSTRB(P_EVENTO || ': ' || P_DETALLE, 1, 64));
  EXCEPTION
    WHEN OTHERS THEN
      NULL; -- la trazabilidad nunca debe romper la operacion
  END PRC_LOG;

  /*
   * Traza de depuracion por DBMS_OUTPUT. Es opcional: no cambia el resultado y nunca propaga errores.
   * Se ve con SET SERVEROUTPUT ON SIZE UNLIMITED (SQL*Plus) o DBMS_OUTPUT habilitado en el cliente.
   * Origen: ayuda de pruebas en desarrollo (sin origen en la forma)
   * @param P_TEXTO texto de la traza
   */
  PROCEDURE PRC_TRZ(P_TEXTO IN VARCHAR2) IS
  BEGIN
    IF G_TRAZA THEN
      DBMS_OUTPUT.PUT_LINE('[TRZ] ' || SUBSTR(P_TEXTO, 1, 500));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      NULL; -- la traza nunca debe romper la operacion
  END PRC_TRZ;

  /*
   * Deja el resultado con codigo, categoria derivada, mensaje saneado y regla.
   * Un mensaje con texto del servidor (ORA-) se reemplaza por uno generico.
   * Origen: convencion de resultado del paquete (sin origen en la forma).
   * @param P_CODIGO  codigo de resultado distinto de OK
   * @param P_MENSAJE mensaje para el consumidor
   * @param P_REGLA   etiqueta RN-xx que origina el resultado
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_SET_ERROR(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2, P_REGLA IN VARCHAR2,
                          P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(500) := SUBSTR(TRIM(P_MENSAJE), 1, 500);
  BEGIN
    PRC_TRZ('*** RECHAZO codigo=' || P_CODIGO || ' regla=' || P_REGLA || ' mensaje=' || SUBSTR(P_MENSAJE, 1, 150));
    IF V_MENSAJE IS NULL OR INSTR(UPPER(V_MENSAJE), 'ORA-') > 0 THEN
      PRC_TRZ('[PRC_SET_ERROR] rama IF V_MENSAJE IS NULL OR INSTR(UPPER(V_MENSAJE), ''ORA-'') > 0');
      PRC_LOG('SET_ERROR', P_CODIGO || ' ' || P_REGLA);
      V_MENSAJE := 'No fue posible completar la operacion';
    END IF;
    P_RES.CODIGO    := P_CODIGO;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_CODIGO);
    P_RES.ESTADO    := CASE WHEN P_RES.CATEGORIA = 'NOTIFICACION' THEN 'NOTIFICACION' ELSE 'ERROR' END;
    P_RES.MENSAJE   := V_MENSAJE;
    P_RES.REGLA     := SUBSTR(P_REGLA, 1, 20);
  END PRC_SET_ERROR;

  /*
   * Agrega una notificacion a la lista del contexto. La operacion continua.
   * Origen: convencion de notificaciones del paquete (sin origen en la forma).
   * @param P_CODIGO  codigo de notificacion C_NTF_*
   * @param P_MENSAJE mensaje de la notificacion
   * @param P_CTX     contexto con la lista de advertencias
   */
  PROCEDURE PRC_AGREGAR_ADVERTENCIA(P_CODIGO IN PLS_INTEGER, P_MENSAJE IN VARCHAR2,
                                    P_CTX IN OUT T_CONTEXTO) IS
    V_ADVERTENCIA T_ADVERTENCIA;
  BEGIN
    PRC_TRZ('*** ADVERTENCIA codigo=' || P_CODIGO || ' mensaje=' || SUBSTR(P_MENSAJE, 1, 150));
    V_ADVERTENCIA.CODIGO  := P_CODIGO;
    V_ADVERTENCIA.MENSAJE := SUBSTR(P_MENSAJE, 1, 500);
    V_ADVERTENCIA.REGLA   := NULL;
    P_CTX.ADVERTENCIAS(P_CTX.ADVERTENCIAS.COUNT + 1) := V_ADVERTENCIA;
  END PRC_AGREGAR_ADVERTENCIA;

  /*
   * RN-082
   * Un amparo es adicional si su codigo esta entre 02 y 05. Reemplaza GLOBAL.ADICIONALES.
   * Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO)
   * @param P_CDGO_AMPRO codigo del amparo
   * @return TRUE si el amparo es adicional
   */
  FUNCTION FUN_ES_AMPARO_ADICIONAL(P_CDGO_AMPRO IN VARCHAR2) RETURN BOOLEAN IS
  BEGIN
    IF P_CDGO_AMPRO IN (C_AMPARO_NO_VIGENTE_02, C_AMPARO_NO_VIGENTE_03,
                        C_AMPARO_ADICIONAL_04, C_AMPARO_ADICIONAL_05) THEN
      RETURN TRUE;
    END IF;
    RETURN FALSE;
  END FUN_ES_AMPARO_ADICIONAL;

  /*
   * RN-NEW-62
   * Inicia el contexto: modo generacion, solicitud tratada como retirada y acumulados de sumarios en cero.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que se inicia
   */
  PROCEDURE PRC_INICIALIZAR_CONTEXTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_VACIO T_CONTEXTO;
  BEGIN
    P_CTX := V_VACIO;
    P_CTX.ENTRADA              := P_ENTRADA;
    P_CTX.RETIRADA             := 'S';
    P_CTX.GENERA               := 'S';
    P_CTX.YA_GENERO            := 'S';
    P_CTX.AMBOS                := 'N';
    P_CTX.ADICIONALES          := CASE WHEN FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO)
                                       THEN 'S' ELSE 'N' END;
    P_CTX.SUM_SNA_VLOR_AVSDO   := 0;
    P_CTX.SUM_SNA_VLOR_CNSTTDO := 0;
    P_CTX.SUM_AMS_VLOR_AVSDO   := 0;
    P_CTX.SUM_AMS_VLOR_CNSTTDO := 0;
  END PRC_INICIALIZAR_CONTEXTO;

  /*
   * RN-254-A, RN-254-B, RN-254-C, RN-256-A
   * Traduce ORA-00001 por constraint (SNA_PK, AMS_PK, VSN_PK, otra) y ORA-02290 a codigo de resultado.
   * El texto del servidor solo se registra en el log.
   * Origen: CGTE$CHECK_CONSTRAINT_VIO
   * @param P_SQLERRM texto del error Oracle
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_PK_DUPLICADA(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
    V_ERROR VARCHAR2(2000) := UPPER(P_SQLERRM);
  BEGIN
    PRC_LOG('PK_DUPLICADA', SUBSTR(P_SQLERRM, 1, 40));
    IF INSTR(V_ERROR, 'ORA-00001') > 0 AND INSTR(V_ERROR, '.SNA_PK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_PK_DUPLICADA RN-254-A, RN-254-B, RN-254-C, RN-256-A] rama IF INSTR(V_ERROR, ''ORA-00001'') > 0 AND INSTR(V_ERROR, ''.SNA_PK)'') > 0');
      PRC_SET_ERROR(C_ERR_SINIESTRO_YA_EXISTE,
                    'Existe un Registro para el mismo Siniestro y Ramo', 'RN-254-A', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-00001') > 0 AND INSTR(V_ERROR, '.AMS_PK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_PK_DUPLICADA RN-254-A, RN-254-B, RN-254-C, RN-256-A] rama ELSIF INSTR(V_ERROR, ''ORA-00001'') > 0 AND INSTR(V_ERROR, ''.AMS_PK)'') > 0');
      PRC_SET_ERROR(C_ERR_REGISTRO_DUPLICADO,
                    'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro',
                    'RN-254-B', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-00001') > 0 AND INSTR(V_ERROR, '.VSN_PK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_PK_DUPLICADA RN-254-A, RN-254-B, RN-254-C, RN-256-A] rama ELSIF INSTR(V_ERROR, ''ORA-00001'') > 0 AND INSTR(V_ERROR, ''.VSN_PK)'') > 0');
      PRC_SET_ERROR(C_ERR_REGISTRO_DUPLICADO,
                    'Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto',
                    'RN-254-C', P_RES);
    ELSE
      PRC_TRZ('[PRC_MAPEAR_PK_DUPLICADA RN-254-A, RN-254-B, RN-254-C, RN-256-A] rama ELSE de IF INSTR(V_ERROR, ''ORA-00001'') > 0 AND INSTR(V_ERROR, ''.SNA_PK)'') > 0');
      PRC_SET_ERROR(C_ERR_REGISTRO_DUPLICADO,
                    'El registro viola una restriccion de integridad de los datos', 'RN-256-A', P_RES);
    END IF;
  END PRC_MAPEAR_PK_DUPLICADA;

  /*
   * RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E
   * Traduce ORA-02292 de SAL_SNA_FK, PES_SNA_FK, OBS_SNA_FK, LQS_SNA_FK y CND_SNA_FK.
   * Si la constraint no es de este grupo deja el resultado sin cambios.
   * Origen: ON-ERROR (SNA)
   * @param P_SQLERRM texto del error Oracle
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_FK_AVISO_HIJOS_1(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
    V_ERROR VARCHAR2(2000) := UPPER(P_SQLERRM);
  BEGIN
    IF INSTR(V_ERROR, '.SAL_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_1 RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E] rama IF INSTR(V_ERROR, ''.SAL_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra', 'RN-252-A', P_RES);
    ELSIF INSTR(V_ERROR, '.PES_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_1 RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E] rama ELSIF INSTR(V_ERROR, ''.PES_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Pagos Efectuados Siniestros',
                    'RN-252-B', P_RES);
    ELSIF INSTR(V_ERROR, '.OBS_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_1 RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E] rama ELSIF INSTR(V_ERROR, ''.OBS_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros',
                    'RN-252-C', P_RES);
    ELSIF INSTR(V_ERROR, '.LQS_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_1 RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E] rama ELSIF INSTR(V_ERROR, ''.LQS_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros',
                    'RN-252-D', P_RES);
    ELSIF INSTR(V_ERROR, '.CND_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_1 RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E] rama ELSIF INSTR(V_ERROR, ''.CND_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Contratos por Devolver',
                    'RN-252-E', P_RES);
    END IF;
  END PRC_MAPEAR_FK_AVISO_HIJOS_1;

  /*
   * RN-252-F, RN-252-G, RN-250
   * Traduce ORA-02292 de AMS_SNA_FK y AJS_SNA_FK y ORA-02291 de SNA_RMO_FK.
   * Si la constraint no es de este grupo deja el resultado sin cambios.
   * Origen: ON-ERROR (SNA)
   * @param P_SQLERRM texto del error Oracle
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
    V_ERROR VARCHAR2(2000) := UPPER(P_SQLERRM);
  BEGIN
    IF INSTR(V_ERROR, 'ORA-02292') > 0 AND INSTR(V_ERROR, '.AMS_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_2 RN-252-F, RN-252-G, RN-250] rama IF INSTR(V_ERROR, ''ORA-02292'') > 0 AND INSTR(V_ERROR, ''.AMS_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros',
                    'RN-252-F', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-02292') > 0 AND INSTR(V_ERROR, '.AJS_SNA_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_2 RN-252-F, RN-252-G, RN-250] rama ELSIF INSTR(V_ERROR, ''ORA-02292'') > 0 AND INSTR(V_ERROR, ''.AJS_SNA_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros',
                    'RN-252-G', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-02291') > 0 AND INSTR(V_ERROR, '.SNA_RMO_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AVISO_HIJOS_2 RN-252-F, RN-252-G, RN-250] rama ELSIF INSTR(V_ERROR, ''ORA-02291'') > 0 AND INSTR(V_ERROR, ''.SNA_RMO_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_RAMO_NO_EXISTE, 'Este Ramo no Existe', 'RN-250', P_RES);
    END IF;
  END PRC_MAPEAR_FK_AVISO_HIJOS_2;

  /*
   * RN-107-A, RN-107-B, RN-107-C, RN-107-D
   * Traduce ORA-02292 de VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK.
   * Si la constraint no es de este grupo deja el resultado sin cambios.
   * Origen: ON-ERROR (AMS)
   * @param P_SQLERRM texto del error Oracle
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_FK_AMPARO_HIJOS(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
    V_ERROR VARCHAR2(2000) := UPPER(P_SQLERRM);
  BEGIN
    IF INSTR(V_ERROR, '.VSN_AMS_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AMPARO_HIJOS RN-107-A, RN-107-B, RN-107-C, RN-107-D] rama IF INSTR(V_ERROR, ''.VSN_AMS_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros',
                    'RN-107-A', P_RES);
    ELSIF INSTR(V_ERROR, '.VPE_AMS_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AMPARO_HIJOS RN-107-A, RN-107-B, RN-107-C, RN-107-D] rama ELSIF INSTR(V_ERROR, ''.VPE_AMS_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Pagos Efectuados',
                    'RN-107-B', P_RES);
    ELSIF INSTR(V_ERROR, '.VLD_AMS_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AMPARO_HIJOS RN-107-A, RN-107-B, RN-107-C, RN-107-D] rama ELSIF INSTR(V_ERROR, ''.VLD_AMS_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Deudas',
                    'RN-107-C', P_RES);
    ELSIF INSTR(V_ERROR, '.VAJ_AMS_FK)') > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_FK_AMPARO_HIJOS RN-107-A, RN-107-B, RN-107-C, RN-107-D] rama ELSIF INSTR(V_ERROR, ''.VAJ_AMS_FK)'') > 0');
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Ajustados',
                    'RN-107-D', P_RES);
    END IF;
  END PRC_MAPEAR_FK_AMPARO_HIJOS;

  /*
   * RN-256-B
   * Errores ORA-20000 a ORA-20999 de triggers y rutinas: se devuelven como error de negocio
   * con su primer mensaje saneado (sin el prefijo ORA-). El texto completo solo va al log.
   * Origen: CGTE$CHECK_CONSTRAINT_VIO
   * @param P_SQLERRM texto del error Oracle
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_ERROR_USUARIO_BD(P_SQLERRM IN VARCHAR2, P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(2000) := P_SQLERRM;
    V_POS     PLS_INTEGER;
  BEGIN
    PRC_LOG('ERROR_USUARIO_BD', SUBSTR(P_SQLERRM, 1, 40));
    V_POS := INSTR(V_MENSAJE, 'ORA-20');
    IF V_POS > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_ERROR_USUARIO_BD RN-256-B] rama IF V_POS > 0');
      V_MENSAJE := SUBSTR(V_MENSAJE, V_POS + 11);
    END IF;
    V_POS := INSTR(V_MENSAJE, CHR(10));
    IF V_POS > 0 THEN
      PRC_TRZ('[PRC_MAPEAR_ERROR_USUARIO_BD RN-256-B] rama IF V_POS > 0');
      V_MENSAJE := SUBSTR(V_MENSAJE, 1, V_POS - 1);
    END IF;
    V_MENSAJE := TRIM(V_MENSAJE);
    IF V_MENSAJE IS NULL THEN
      PRC_TRZ('[PRC_MAPEAR_ERROR_USUARIO_BD RN-256-B] rama IF V_MENSAJE IS NULL');
      PRC_SET_ERROR(C_ERR_ERROR_BD_USUARIO, NULL, 'RN-256-B', P_RES);
    ELSE
      PRC_TRZ('[PRC_MAPEAR_ERROR_USUARIO_BD RN-256-B] rama ELSE de IF V_MENSAJE IS NULL');
      PRC_SET_ERROR(C_ERR_ERROR_BD_USUARIO, 'Error: ' || SUBSTR(V_MENSAJE, 1, 450), 'RN-256-B', P_RES);
    END IF;
  END PRC_MAPEAR_ERROR_USUARIO_BD;

  /*
   * Despacha una excepcion Oracle al mapeo por familia. -3114 va a dependencia y el resto
   * a error interno generico. El detalle tecnico solo va al log.
   * Origen: convencion de resultado del paquete (sin origen en la forma).
   * @param P_SQLCODE codigo SQLCODE de la excepcion
   * @param P_SQLERRM texto SQLERRM de la excepcion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER, P_SQLERRM IN VARCHAR2,
                                 P_RES IN OUT T_RESULTADO) IS
    V_CODIGO PLS_INTEGER := ABS(P_SQLCODE);
  BEGIN
    PRC_TRZ('*** EXCEPCION sqlcode=' || P_SQLCODE || ' ' || SUBSTR(P_SQLERRM, 1, 150));
    P_RES.CODIGO := C_OK;
    IF V_CODIGO IN (1, 2290) THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama IF V_CODIGO IN (1, 2290)');
      PRC_MAPEAR_PK_DUPLICADA(P_SQLERRM, P_RES);
    ELSIF V_CODIGO = 2292 THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSIF V_CODIGO = 2292');
      PRC_MAPEAR_FK_AVISO_HIJOS_1(P_SQLERRM, P_RES);
      IF P_RES.CODIGO = C_OK THEN
        PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama IF P_RES.CODIGO = C_OK');
        PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM, P_RES);
      END IF;
      IF P_RES.CODIGO = C_OK THEN
        PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama IF P_RES.CODIGO = C_OK');
        PRC_MAPEAR_FK_AMPARO_HIJOS(P_SQLERRM, P_RES);
      END IF;
    ELSIF V_CODIGO = 2291 THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSIF V_CODIGO = 2291');
      PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM, P_RES);
    ELSIF V_CODIGO BETWEEN 20000 AND 20999 THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSIF V_CODIGO BETWEEN 20000 AND 20999');
      PRC_MAPEAR_ERROR_USUARIO_BD(P_SQLERRM, P_RES);
    ELSIF V_CODIGO = 3114 THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSIF V_CODIGO = 3114');
      PRC_LOG('CONEXION', SUBSTR(P_SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_DEP_CONEXION, 'Servicio no disponible, intente de nuevo', NULL, P_RES);
    END IF;
    IF P_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama IF P_RES.CODIGO = C_OK');
      PRC_LOG('EXCEPCION', P_SQLCODE || ' ' || SUBSTR(P_SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_INTERNO, 'Error interno al procesar la solicitud', NULL, P_RES);
    END IF;
  END PRC_MAPEAR_EXCEPCION;

  /* ==========================================================================
     SECCION 2: carga de datos y precondiciones comunes
     ========================================================================== */

  /*
   * RN-073, RN-014, RN-NEW-01
   * Carga la persona titular de la solicitud. Sin arrendatario la solicitud no ha sido estudiada y se rechaza.
   * Origen: IBUSCA_ARRENDATARIO (POST-QUERY DVA, FU_VALIDA_SOLICITUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe PRS_TPO_IDNTFCCION, PRS_NMRO_IDNTFCCION y PRS_NMBRE
   * @param P_RES     resultado que se actualiza si la solicitud no fue estudiada
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION  VARCHAR2(2);
    V_NMRO_IDNTFCCION NUMBER;
    V_NMBRE           VARCHAR2(200);
    V_RESUL           BOOLEAN;
  BEGIN
    PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] ANTES   IBUSCA_ARRENDATARIO');
    IBUSCA_ARRENDATARIO(P_ENTRADA.P_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL);
    PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] DESPUES IBUSCA_ARRENDATARIO' || ' encontrado=' || CASE WHEN V_RESUL THEN 'S' ELSE 'N' END);
    IF V_RESUL THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] rama IF V_RESUL');
      P_CTX.PRS_TPO_IDNTFCCION  := V_TPO_IDNTFCCION;
      P_CTX.PRS_NMRO_IDNTFCCION := V_NMRO_IDNTFCCION;
      P_CTX.PRS_NMBRE           := V_NMBRE;
    ELSE
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] rama ELSE de IF V_RESUL');
      P_CTX.PRS_TPO_IDNTFCCION  := NULL;
      P_CTX.PRS_NMRO_IDNTFCCION := NULL;
      P_CTX.PRS_NMBRE           := NULL;
      PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud no ha sido Estudiada', 'RN-073', P_RES);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('ARRENDATARIO', 'sin datos ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud no ha sido Estudiada', 'RN-014', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('ARRENDATARIO', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_SOLICITUD_INVALIDA, 'La Solicitud Es Invalida', 'RN-014', P_RES);
  END PRC_CARGAR_ARRENDATARIO_PRINCIPAL;

  /*
   * RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17
   * Resuelve la poliza con IBUSCA_POLIZA. Si no resuelve toma la poliza de SLCTDES_ESTDIOS con la clase y el
   * ramo de configuracion y la persona de ARRNDTRIOS. Sin fila o con error se rechaza.
   * Origen: IBUSCA_POLIZA (POST-QUERY DVA), FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe poliza, clase, ramo (NMRO_PLZA, SNA_*) y persona titular
   * @param P_RES     resultado que se actualiza si no existe el arrendatario
   */
  PROCEDURE PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION  VARCHAR2(2);
    V_NMRO_IDNTFCCION NUMBER;
    V_NMBRE           VARCHAR2(200);
    V_RESUL           BOOLEAN;
    V_NMRO_PLZA       NUMBER;
    V_CLSE_PLZA       VARCHAR2(2);
    V_RAM_CDGO        VARCHAR2(2);
    V_POLIZA_SIMON    NUMBER;
  BEGIN
    PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] ANTES   IBUSCA_POLIZA');
    IBUSCA_POLIZA(P_ENTRADA.P_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL,
                  V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO, V_POLIZA_SIMON);
    PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] DESPUES IBUSCA_POLIZA' || ' encontrado=' || CASE WHEN V_RESUL THEN 'S' ELSE 'N' END);
    IF V_RESUL THEN
      PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] rama IF V_RESUL');
      P_CTX.PRS_TPO_IDNTFCCION  := V_TPO_IDNTFCCION;
      P_CTX.PRS_NMRO_IDNTFCCION := V_NMRO_IDNTFCCION;
      P_CTX.PRS_NMBRE           := V_NMBRE;
      P_CTX.NMRO_PLZA           := V_NMRO_PLZA;
      P_CTX.CLSE_PLZA           := V_CLSE_PLZA;
      P_CTX.RAM_CDGO            := V_RAM_CDGO;
    ELSE
      PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] rama ELSE de IF V_RESUL');
      SELECT A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION), 1, 200),
             E.SES_NMRO_PLZA
        INTO P_CTX.PRS_NMRO_IDNTFCCION, P_CTX.PRS_TPO_IDNTFCCION, P_CTX.PRS_NMBRE, P_CTX.NMRO_PLZA
        FROM ARRNDTRIOS A
       INNER JOIN SLCTDES_ESTDIOS E ON E.SES_NMRO = A.ARR_NMRO_SLCTUD
       WHERE A.ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD;
      P_CTX.CLSE_PLZA := C_CNF_CLASE_POLIZA;
      P_CTX.RAM_CDGO  := C_CNF_RAMO;
    END IF;
    P_CTX.SNA_NMRO_PLZA := P_CTX.NMRO_PLZA;
    P_CTX.SNA_CLSE_PLZA := P_CTX.CLSE_PLZA;
    P_CTX.SNA_RAM_CDGO  := P_CTX.RAM_CDGO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_ARRENDATARIO_NO_EXISTE, 'El arrendatario no existe.', 'RN-NEW-17', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('POLIZA_SOLICITUD', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error obteniendo el arrendatario', 'RN-NEW-17', P_RES);
  END PRC_CARGAR_POLIZA_SOLICITUD;

  /*
   * RN-015
   * Lee PLZAS por poliza, clase, ramo, sucursal y compania de la entrada. Carga tipo, estado, vigencia inicial
   * (POL_FCHA_DSDE), vigencia final inicial (POL_FCHA_HSTA) y poliza SIMON. Otra sucursal rechaza.
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion (sucursal y compania)
   * @param P_CTX     contexto con la poliza resuelta; recibe los datos de PLZAS
   * @param P_RES     resultado que se actualiza si la poliza no es de la sucursal
   */
  PROCEDURE PRC_CARGAR_DATOS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
  BEGIN
    -- PENDIENTE: T_CONTEXTO no tiene campo para POL_FCHA_HSTA_ACTUAL (vigencia actual hasta de PLZAS)
    SELECT POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_POLIZA_SIMON
      INTO P_CTX.TIPO_POLIZA, P_CTX.POL_ESTDO, P_CTX.POL_FCHA_HSTA, P_CTX.POL_FCHA_DSDE, P_CTX.POLIZA_SIMON
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
       AND POL_RAM_CDGO = P_CTX.RAM_CDGO
       AND POL_SUC_CDGO = P_ENTRADA.P_CDGO_SUCURSAL
       AND POL_SUC_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA;
    P_CTX.SNA_POLIZA_SIMON := P_CTX.POLIZA_SIMON;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_DATOS_POLIZA RN-015] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_POLIZA_OTRA_SUCURSAL,
                    'No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal',
                    'RN-015', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_DATOS_POLIZA RN-015] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('DATOS_POLIZA', 'varias filas ' || P_CTX.NMRO_PLZA);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la poliza', 'RN-015', P_RES);
  END PRC_CARGAR_DATOS_POLIZA;

  /*
   * RN-NEW-27, RN-NEW-28
   * Reconciliacion tras cesion: si la poliza de RSGOS_VGNTES difiere de la resuelta se usa esa. Luego lee
   * POL_POLIZA_SIMON de PLZAS. Sin fila no hace nada.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; se actualizan NMRO_PLZA, SNA_NMRO_PLZA y SNA_POLIZA_SIMON
   * @param P_RES     resultado que se actualiza si hay mas de un riesgo vigente
   */
  PROCEDURE PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_POLIZA NUMBER;
  BEGIN
    BEGIN
      SELECT RVI_NMRO_PLZA
        INTO V_POLIZA
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_RECONCILIAR_POLIZA_CESION RN-NEW-27, RN-NEW-28] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        RETURN;
    END;
    IF V_POLIZA != P_CTX.NMRO_PLZA THEN
      PRC_TRZ('[PRC_RECONCILIAR_POLIZA_CESION RN-NEW-27, RN-NEW-28] rama IF V_POLIZA != P_CTX.NMRO_PLZA');
      P_CTX.NMRO_PLZA     := V_POLIZA;
      P_CTX.SNA_NMRO_PLZA := V_POLIZA;
    END IF;
    BEGIN
      SELECT POL_POLIZA_SIMON
        INTO P_CTX.SNA_POLIZA_SIMON
        FROM PLZAS
       WHERE POL_NMRO_PLZA = V_POLIZA
         AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
         AND POL_RAM_CDGO = P_CTX.RAM_CDGO;
      P_CTX.POLIZA_SIMON := P_CTX.SNA_POLIZA_SIMON;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_RECONCILIAR_POLIZA_CESION RN-NEW-27, RN-NEW-28] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        NULL; -- sin poliza en PLZAS se conserva la poliza SIMON ya cargada
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_RECONCILIAR_POLIZA_CESION RN-NEW-27, RN-NEW-28] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('CESION', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la poliza', 'RN-NEW-27', P_RES);
  END PRC_RECONCILIAR_POLIZA_CESION;

  /*
   * RN-018, RN-019, RN-020-A, RN-020-B
   * Marcas de desempleo: poliza vigente (MARCA_POLIZA = D), periodo de carencia y poliza de desempleo del
   * arrendatario de referencia (P, si no I). Informa sin bloquear; un error deja POLDESEMPLEO en N.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe POLDESEMPLEO, PRDO_CARENCIA, MARCA_POLIZA y la vigencia SIMON
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION    VARCHAR2(3);
    V_NMRO_IDNTFCCION   NUMBER;
    V_MNRO_PLZA_SMON    NUMBER;
    V_FCHA_INCIO_VGNCIA DATE;
    V_FCHA_FNAL_VGNCIA  DATE;
    V_ESTDO_PLZA_SMON   VARCHAR2(50);
    V_ESTDO_CRNCIA      VARCHAR2(50);
    V_ESTDO_VGNTE       VARCHAR2(50) := 'N';
    V_MNSJE             VARCHAR2(500);
  BEGIN
    P_CTX.POLDESEMPLEO       := 'N';
    P_CTX.PRDO_CARENCIA      := NULL;
    P_CTX.MARCA_POLIZA       := NULL;
    P_CTX.TPO_NIT_REFERENCIA := NULL;
    BEGIN
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] ANTES PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE');
      IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_ENTRADA.P_NMRO_SLCTUD) = 'S' THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_ENTRADA.P_NMRO_SLCTUD) = ''S''');
        P_CTX.MARCA_POLIZA     := C_MARCA_DESEMPLEO;
        P_CTX.SNA_MARCA_POLIZA := C_MARCA_DESEMPLEO;
        PRC_AGREGAR_ADVERTENCIA(C_NTF_POLIZA_DESEMPLEO, 'LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO', P_CTX);
      END IF;
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] DESPUES PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE (resultado ya evaluado en el IF)');
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] ANTES PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA');
      IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_ENTRADA.P_NMRO_SLCTUD) = 'S' THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_ENTRADA.P_NMRO_SLCTUD) = ''S''');
        P_CTX.PRDO_CARENCIA := 'SI';
        PRC_AGREGAR_ADVERTENCIA(C_NTF_PERIODO_CARENCIA,
                                'LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA', P_CTX);
      END IF;
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] DESPUES PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA (resultado ya evaluado en el IF)');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF SQLCODE = -3114 THEN
          PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama IF SQLCODE = -3114');
          RAISE;
        END IF;
        PRC_LOG('MARCAS_DESEMPLEO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
    END;
    BEGIN
      SELECT ARR_TPO_IDNTFCCION, ARR_NMRO_IDNTFCCION
        INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
        FROM ARRNDTRIOS
       WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND ARR_TPO_ARRNDTRIO = C_TPO_NIT_PRINCIPAL;
      P_CTX.TPO_NIT_REFERENCIA := C_TPO_NIT_PRINCIPAL;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        BEGIN
          SELECT ARR_TPO_IDNTFCCION, ARR_NMRO_IDNTFCCION
            INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
            FROM ARRNDTRIOS
           WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
             AND ARR_TPO_ARRNDTRIO = C_TPO_NIT_INQUILINO;
          P_CTX.TPO_NIT_REFERENCIA := C_TPO_NIT_INQUILINO;
        EXCEPTION
          WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
            V_TPO_IDNTFCCION  := NULL;
            V_NMRO_IDNTFCCION := NULL;
        END;
      WHEN TOO_MANY_ROWS THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_TPO_IDNTFCCION  := NULL;
        V_NMRO_IDNTFCCION := NULL;
    END;
    IF V_TPO_IDNTFCCION IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama IF V_TPO_IDNTFCCION IS NULL');
      RETURN;
    END IF;
    BEGIN
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] ANTES   PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO');
      PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(C_CNF_DESEMPLEO_COMPANIA, C_CNF_DESEMPLEO_SECCION,
          C_CNF_DESEMPLEO_RAMO, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, P_ENTRADA.P_NMRO_SLCTUD,
          V_MNRO_PLZA_SMON, V_FCHA_INCIO_VGNCIA, V_FCHA_FNAL_VGNCIA, V_ESTDO_PLZA_SMON,
          V_ESTDO_CRNCIA, V_ESTDO_VGNTE, V_MNSJE);
      PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] DESPUES PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO' || ' poliza_simon=' || V_MNRO_PLZA_SMON || ' vigente=' || V_ESTDO_VGNTE || ' carencia=' || V_ESTDO_CRNCIA);
      P_CTX.POLDESEMPLEO   := SUBSTR(NVL(V_ESTDO_VGNTE, 'N'), 1, 1);
      P_CTX.DSM_NMRO_PLZA  := V_MNRO_PLZA_SMON;
      P_CTX.SIMON_FCHA_DSDE := V_FCHA_INCIO_VGNCIA;
      P_CTX.SIMON_FCHA_HSTA := V_FCHA_FNAL_VGNCIA;
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF SQLCODE = -3114 THEN
          PRC_TRZ('[PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B] rama IF SQLCODE = -3114');
          RAISE;
        END IF;
        PRC_LOG('POLIZA_DESEMPLEO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        P_CTX.POLDESEMPLEO := 'N';
    END;
  END PRC_CARGAR_MARCAS_DESEMPLEO;

  /*
   * RN-232, RN-NEW-30
   * Lee el aviso por SNA_PK (siniestro y ramo) verificando que sea de la solicitud, y la deuda vigente por
   * la mora almacenada (ANT_FCHA_MRA). La poliza se toma del aviso. Sin aviso rechaza.
   * Origen: ANULAR_SINIESTRO, PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion (P_NMRO_SNSTRO y P_RAM_CDGO)
   * @param P_CTX     contexto que recibe el aviso, la poliza y la deuda existentes
   * @param P_RES     resultado que se actualiza si el siniestro no existe
   */
  PROCEDURE PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO,
           SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_TPO_CBRNZA, SNA_DSCRPCION_ESTDO, SNA_MARCA_POLIZA,
           SNA_MARCA_OPERA_SNSTRO, SNA_NMRO_CRTFCDO, SNA_POLIZA_SIMON, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO,
           SNA_VLOR_SLVMNTO_RCBRO, SNA_FCHA_ULTMO_PGO, SNA_USRIO, SNA_FCHA_MDFCCION
      INTO P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA, P_CTX.ANT_FCHA_MRA, P_CTX.SNA_FCHA_AVSO,
           P_CTX.SNA_CAUSA_SNSTRO, P_CTX.SNA_ESTDO_SNSTRO, P_CTX.SNA_ESTDO_PGO, P_CTX.SNA_TPO_CBRNZA,
           P_CTX.SNA_DSCRPCION_ESTDO, P_CTX.SNA_MARCA_POLIZA, P_CTX.SNA_MARCA_OPERA_SNSTRO,
           P_CTX.SNA_NMRO_CRTFCDO, P_CTX.SNA_POLIZA_SIMON, P_CTX.SNA_VLOR_AVSDO, P_CTX.SNA_VLOR_CNSTTDO,
           P_CTX.SNA_VLOR_SLVMNTO_RCBRO, P_CTX.SNA_FCHA_ULTMO_PGO, P_CTX.SNA_USRIO, P_CTX.SNA_FCHA_MDFCCION
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO = P_ENTRADA.P_RAM_CDGO
       AND SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    P_CTX.EXISTE_AVISO    := 'S';
    P_CTX.SNA_NMRO_SNSTRO := P_ENTRADA.P_NMRO_SNSTRO;
    P_CTX.SNA_RAM_CDGO    := P_ENTRADA.P_RAM_CDGO;
    P_CTX.NMRO_PLZA       := P_CTX.SNA_NMRO_PLZA;
    P_CTX.CLSE_PLZA       := P_CTX.SNA_CLSE_PLZA;
    P_CTX.RAM_CDGO        := P_ENTRADA.P_RAM_CDGO;
    P_CTX.POLIZA_SIMON    := P_CTX.SNA_POLIZA_SIMON;
    P_CTX.AVISO_AUMENTO   := CASE WHEN P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN 'S' ELSE 'N' END;
    BEGIN
      SELECT DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DVA_USRIO
        INTO P_CTX.DVA_ESTDO, P_CTX.ANT_DIAS_DSFSE, P_CTX.ANT_VLOR_DSFSE, P_CTX.FCHA_DSCPCION,
             P_CTX.DVA_REPORTADO, P_CTX.DVA_USRIO
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_FCHA_MRA = P_CTX.ANT_FCHA_MRA
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE;
      P_CTX.EXISTE_DEUDA   := 'S';
      P_CTX.DVA_DIAS_DSFSE := P_CTX.ANT_DIAS_DSFSE;
      P_CTX.DVA_VLOR_DSFSE := P_CTX.ANT_VLOR_DSFSE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.EXISTE_DEUDA := 'N';
    END;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe.', 'RN-232', P_RES);
  END PRC_CARGAR_AVISO_EXISTENTE;

  /*
   * RN-NEW-80, RN-NEW-81
   * TRAER_PERIODOS: periodo contable de la poliza (MMYYYY) y numero de periodos entre la mora y el ultimo dia
   * de ese periodo, PERIODOS = ROUND(DIAS / 30) con FU_RESTA_MES30. Sin periodo o con mensaje devuelve 0.
   * Deja el periodo contable consultado en PRDO (V_PRDO). Un error en la consulta del periodo rechaza.
   * Origen: TRAER_PERIODOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza y FCHA_MRA; recibe PERIODOS y PRDO
   * @param P_RES     resultado que se actualiza si falla la consulta del periodo
   */
  PROCEDURE PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_PERIODO      VARCHAR2(6);
    V_FECHA_FINAL  DATE;
    V_DIAS         NUMBER;
    V_MENSAJE      VARCHAR2(100);
  BEGIN
    P_CTX.PERIODOS := 0;
    P_CTX.PRDO     := NULL;
    BEGIN
      PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] ANTES   PKG_SINIESTROS.FUN_CONSULTA_PERIODO');
      V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_CTX.NMRO_PLZA, P_CTX.CLSE_PLZA, P_CTX.RAM_CDGO);
      PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] DESPUES PKG_SINIESTROS.FUN_CONSULTA_PERIODO' || ' periodo=' || V_PERIODO);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF SQLCODE = -3114 THEN
          PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] rama IF SQLCODE = -3114');
          RAISE;
        END IF;
        PRC_LOG('PERIODO_CONTABLE', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        PRC_SET_ERROR(C_ERR_CONSULTA_PERIODO, 'Error en la consulta del periodo..', 'RN-NEW-81', P_RES);
        RETURN;
    END;
    IF V_PERIODO IS NULL OR P_CTX.FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] rama IF V_PERIODO IS NULL OR P_CTX.FCHA_MRA IS NULL');
      RETURN;
    END IF;
    P_CTX.PRDO    := V_PERIODO;
    V_FECHA_FINAL := LAST_DAY(TO_DATE('01' || V_PERIODO, 'DDMMYYYY'));
    PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] ANTES   FU_RESTA_MES30');
    V_DIAS        := FU_RESTA_MES30(V_FECHA_FINAL, P_CTX.FCHA_MRA, V_MENSAJE);
    PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] DESPUES FU_RESTA_MES30' || ' dias=' || TO_CHAR(V_DIAS));
    IF V_MENSAJE IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81] rama IF V_MENSAJE IS NULL');
      P_CTX.PERIODOS := ROUND(V_DIAS / C_DIAS_MES_COMERCIAL);
    END IF;
  END PRC_CARGAR_PERIODO_CONTABLE;

  /*
   * RN-NEW-22, RN-030, RN-NEW-06
   * Fecha de pago y periodo con PKG_SINIESTROS.FUN_FCHA_PAGO para la poliza del aviso. Un error de la funcion
   * o una fecha nula rechaza; con fecha nula se limpian aviso, mora, fecha de pago y periodo.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO), POST-QUERY (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con SNA_NMRO_PLZA, SNA_CLSE_PLZA y SNA_RAM_CDGO; recibe FCHA_PGO y PRDO_PGO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha de pago
   */
  PROCEDURE PRC_CARGAR_FECHA_PAGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
    V_PERIODO VARCHAR2(6);
  BEGIN
    BEGIN
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06] ANTES   PKG_SINIESTROS.FUN_FCHA_PAGO');
      P_CTX.FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA,
                                                     P_CTX.SNA_RAM_CDGO, V_PERIODO);
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06] DESPUES PKG_SINIESTROS.FUN_FCHA_PAGO' || ' fecha_pago=' || TO_CHAR(P_CTX.FCHA_PGO, 'YYYY-MM-DD'));
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF SQLCODE = -3114 THEN
          PRC_TRZ('[PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06] rama IF SQLCODE = -3114');
          RAISE;
        END IF;
        PRC_LOG('FECHA_PAGO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'Error en la consulta de la fecha de pago.',
                      'RN-NEW-22', P_RES);
        RETURN;
    END;
    P_CTX.PRDO_PGO := V_PERIODO;
    IF P_CTX.FCHA_PGO IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06] rama IF P_CTX.FCHA_PGO IS NULL');
      P_CTX.FCHA_AVISO := NULL;
      P_CTX.FCHA_MRA   := NULL;
      P_CTX.PRDO_PGO   := NULL;
      PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'No encontro fecha de pago.', 'RN-030', P_RES);
    END IF;
  END PRC_CARGAR_FECHA_PAGO;

  /*
   * RN-115
   * Lee el riesgo vigente de la solicitud (RSGOS_VGNTES). Sin fila advierte que la solicitud esta retirada y
   * busca el riesgo de recibos vigente a la mora (maxima RIR_FCHA_MDFCCION).
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; recibe RV_*, RR_*, RETIRADA y las banderas de riesgo
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VIGENTES IS
      SELECT RVI_NMRO_CRTFCDO, RVI_FCHA_DSDE_ACTUAL, RVI_FCHA_HSTA_ACTUAL, RVI_VLOR_ASGRDO_FLTNTE
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       ORDER BY RVI_FCHA_DSDE_ACTUAL DESC;
    CURSOR C_RECIBOS(P_LIMITE DATE) IS
      SELECT RIR_NMRO_CRTFCDO, RIR_FCHA_DSDE_ACTUAL, RIR_FCHA_HSTA_ACTUAL, RIR_FCHA_MDFCCION,
             RIR_VLOR_ASGRDO_FLTNTE
        FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RIR_FCHA_DSDE_ACTUAL < P_LIMITE
         AND RIR_FCHA_MDFCCION = (SELECT MAX(R2.RIR_FCHA_MDFCCION)
                                    FROM RSGOS_RCBOS R2
                                   WHERE R2.RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                                     AND R2.RIR_FCHA_DSDE_ACTUAL < P_LIMITE)
       ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
    V_VIGENTE C_VIGENTES%ROWTYPE;
    V_RECIBO  C_RECIBOS%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_VIGENTES;
    FETCH C_VIGENTES INTO V_VIGENTE;
    V_HALLADO := C_VIGENTES%FOUND;
    CLOSE C_VIGENTES;
    IF V_HALLADO THEN
      PRC_TRZ('[PRC_CARGAR_RIESGO_VIGENTE RN-115] rama IF V_HALLADO');
      P_CTX.HAY_RIESGO_VIGENTE := 'S';
      P_CTX.RETIRADA           := 'N';
      P_CTX.NMRO_CRTFCDO       := V_VIGENTE.RVI_NMRO_CRTFCDO;
      P_CTX.RV_FCHA_DSDE       := V_VIGENTE.RVI_FCHA_DSDE_ACTUAL;
      P_CTX.RV_FCHA_HSTA       := V_VIGENTE.RVI_FCHA_HSTA_ACTUAL;
      P_CTX.VLOR_ASGRDO_FLTNTE := V_VIGENTE.RVI_VLOR_ASGRDO_FLTNTE;
      RETURN;
    END IF;
    P_CTX.HAY_RIESGO_VIGENTE := 'N';
    P_CTX.RETIRADA           := 'S';
    PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_RETIRADA, 'La solicitud se encuentra retirada.', P_CTX);
    IF P_CTX.FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_RIESGO_VIGENTE RN-115] rama IF P_CTX.FCHA_MRA IS NULL');
      RETURN;
    END IF;
    OPEN C_RECIBOS(TRUNC(P_CTX.FCHA_MRA) + 1);
    FETCH C_RECIBOS INTO V_RECIBO;
    V_HALLADO := C_RECIBOS%FOUND;
    CLOSE C_RECIBOS;
    IF V_HALLADO THEN
      PRC_TRZ('[PRC_CARGAR_RIESGO_VIGENTE RN-115] rama IF V_HALLADO');
      P_CTX.HAY_RIESGO_RECIBOS := 'S';
      P_CTX.RR_NMRO_CRTFCDO    := V_RECIBO.RIR_NMRO_CRTFCDO;
      P_CTX.RR_FCHA_DSDE_ACTUAL := V_RECIBO.RIR_FCHA_DSDE_ACTUAL;
      P_CTX.RR_FCHA_HSTA_ACTUAL := V_RECIBO.RIR_FCHA_HSTA_ACTUAL;
      P_CTX.RR_FCHA_MDFCCION   := V_RECIBO.RIR_FCHA_MDFCCION;
      P_CTX.VLOR_ASGRDO_FLTNTE := V_RECIBO.RIR_VLOR_ASGRDO_FLTNTE;
    ELSE
      PRC_TRZ('[PRC_CARGAR_RIESGO_VIGENTE RN-115] rama ELSE de IF V_HALLADO');
      P_CTX.HAY_RIESGO_RECIBOS := 'N';
    END IF;
  END PRC_CARGAR_RIESGO_VIGENTE;

  /*
   * RN-134
   * Fecha de aumento del valor asegurado del amparo basico en RSGOS_VGNTES_AMPRO. Cualquier error, incluido no
   * encontrarla o varias filas, rechaza.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; recibe FCHA_AUMENTO_RIESGO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha
   */
  PROCEDURE PRC_CARGAR_FECHA_AUMENTO_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT RVA_FCHA_DSDE_ACTUAL
      INTO P_CTX.FCHA_AUMENTO_RIESGO
      FROM RSGOS_VGNTES_AMPRO
     WHERE RVA_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND RVA_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND RVA_RAM_CDGO = P_CTX.RAM_CDGO
       AND RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND RVA_CDGO_AMPRO = C_AMPARO_BASICO;
  EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_FECHA_AUMENTO_RIESGO RN-134] rama EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('AUMENTO_RIESGO', 'sin fecha ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_FECHA_AUMENTO_RIESGO, 'Error buscando la fecha de aumento del riesgo',
                    'RN-134', P_RES);
  END PRC_CARGAR_FECHA_AUMENTO_RIESGO;

  /*
   * RN-116-A, RN-116-B
   * Fecha de retiro: REN_FCHA_NVDAD de la novedad 02 del amparo 01 del certificado del riesgo de recibos.
   * Sin fila o con otro error rechaza.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza y RR_NMRO_CRTFCDO; recibe FCHA_RETIRO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha de retiro
   */
  PROCEDURE PRC_CARGAR_FECHA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
    C_TPO_NVDAD_RETIRO CONSTANT VARCHAR2(2) := '02'; -- REN_TPO_NVDAD de la novedad de retiro
  BEGIN
    SELECT REN_FCHA_NVDAD
      INTO P_CTX.FCHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = C_AMPARO_BASICO
       AND REN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND REN_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND REN_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND REN_RAM_CDGO = P_CTX.RAM_CDGO
       AND REN_TPO_NVDAD = C_TPO_NVDAD_RETIRO
       AND REN_NMRO_CRTFCDO = P_CTX.RR_NMRO_CRTFCDO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_FECHA_RETIRO RN-116-A, RN-116-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_FECHA_RETIRO_NO_ENCONTRADA, 'No se encontro la fecha de retiro del riesgo',
                    'RN-116-A', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_FECHA_RETIRO RN-116-A, RN-116-B] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('FECHA_RETIRO', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error al consultar la fecha de retiro del riesgo',
                    'RN-116-B', P_RES);
  END PRC_CARGAR_FECHA_RETIRO;

  /*
   * RN-118, RN-NEW-65, RN-NEW-25
   * BUSCA_ESTUDIO: SLCTDES_ESTDIOS con ARRNDTRIOS. Con fila y sin seguro toma poliza, clase y ramo del estudio,
   * marca la direccion como requerida y advierte. Sin fila rechaza (nunca estudiada); si la poliza ya estaba
   * resuelta solo advierte que la solicitud no existe en estudios (RN-NEW-25).
   * Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES), WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe poliza, ESTUDIADA, SIN_SEGURO y REQUIERE_DIRECCION
   * @param P_RES     resultado que se actualiza si la solicitud nunca se estudio
   */
  PROCEDURE PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    CURSOR C_ESTUDIO IS
      SELECT E.SES_NMRO_PLZA, E.SES_CLSE_PLZA, E.SES_RAM_CDGO
        FROM SLCTDES_ESTDIOS E
       WHERE E.SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
         AND EXISTS (SELECT 1
                       FROM ARRNDTRIOS A
                      WHERE A.ARR_NMRO_SLCTUD = E.SES_NMRO);
    V_ESTUDIO C_ESTUDIO%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_ESTUDIO;
    FETCH C_ESTUDIO INTO V_ESTUDIO;
    V_HALLADO := C_ESTUDIO%FOUND;
    CLOSE C_ESTUDIO;
    IF NOT V_HALLADO THEN
      PRC_TRZ('[PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25] rama IF NOT V_HALLADO');
      IF P_CTX.NMRO_PLZA IS NULL THEN
        PRC_TRZ('[PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25] rama IF P_CTX.NMRO_PLZA IS NULL');
        PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud nunca se ha estudiado', 'RN-118', P_RES);
      ELSE
        PRC_TRZ('[PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25] rama ELSE de IF P_CTX.NMRO_PLZA IS NULL');
        PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_SIN_ESTUDIO, 'La solicitud digitada no existe.', P_CTX);
      END IF;
      RETURN;
    END IF;
    P_CTX.ESTUDIADA          := 'S';
    P_CTX.SIN_SEGURO         := 'S';
    P_CTX.REQUIERE_DIRECCION := 'S';
    P_CTX.NMRO_PLZA          := V_ESTUDIO.SES_NMRO_PLZA;
    P_CTX.CLSE_PLZA          := V_ESTUDIO.SES_CLSE_PLZA;
    P_CTX.RAM_CDGO           := V_ESTUDIO.SES_RAM_CDGO;
    P_CTX.SNA_NMRO_PLZA      := V_ESTUDIO.SES_NMRO_PLZA;
    P_CTX.SNA_CLSE_PLZA      := V_ESTUDIO.SES_CLSE_PLZA;
    P_CTX.SNA_RAM_CDGO       := V_ESTUDIO.SES_RAM_CDGO;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_NO_EN_SEGURO,
                            'La Solicitud No esta en el Seguro, pero fue Estudiada', P_CTX);
  END PRC_CARGAR_ESTUDIO_SOLICITUD;

  /*
   * RN-NEW-25
   * Cabecera: la poliza ya viene de IBUSCA_POLIZA o del estudio. Como WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO), no
   * marca la solicitud como fuera del seguro ni exige direccion: eso lo hace BUSCA_ESTUDIO solo cuando no hay
   * riesgo vigente ni de recibos a la mora (DA-30, D-7). Esa misma decision se toma aqui (como PR_BUSCAR_RSGOS_VGNTES):
   * sin poliza, o con mora informada y sin riesgo vigente ni de recibos a la mora, usa la carga completa del estudio.
   * En otro caso, sin estudio solo advierte.
   * Origen: WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO), PR_BUSCAR_RSGOS_VGNTES (decision de BUSCA_ESTUDIO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza resuelta; recibe la advertencia si no hay estudio
   * @param P_RES     resultado que se actualiza si no hay poliza ni estudio
   */
  PROCEDURE PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_MRA DATE := TRUNC(NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA));
    V_HAY NUMBER;
  BEGIN
    IF P_CTX.NMRO_PLZA IS NULL THEN
      PRC_TRZ('[PRC_VERIFICAR_ESTUDIO_CABECERA RN-NEW-25] rama IF P_CTX.NMRO_PLZA IS NULL');
      PRC_TRZ('ANTES   PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25');
      PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF V_MRA IS NOT NULL THEN
      PRC_TRZ('[PRC_VERIFICAR_ESTUDIO_CABECERA RN-NEW-25] rama IF V_MRA IS NOT NULL');
      SELECT COUNT(*)
        INTO V_HAY
        FROM DUAL
       WHERE EXISTS (SELECT 1 FROM RSGOS_VGNTES V WHERE V.RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD)
          OR EXISTS (SELECT 1
                       FROM RSGOS_RCBOS R
                      WHERE R.RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                        AND R.RIR_FCHA_DSDE_ACTUAL < V_MRA + 1);
      IF V_HAY = 0 THEN
        PRC_TRZ('[PRC_VERIFICAR_ESTUDIO_CABECERA RN-NEW-25] rama IF V_HAY = 0');
        PRC_TRZ('ANTES   PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25');
        PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    SELECT COUNT(*)
      INTO V_HAY
      FROM SLCTDES_ESTDIOS E
     WHERE E.SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
       AND EXISTS (SELECT 1
                     FROM ARRNDTRIOS A
                    WHERE A.ARR_NMRO_SLCTUD = E.SES_NMRO)
       AND ROWNUM = 1;
    IF V_HAY = 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_ESTUDIO_CABECERA RN-NEW-25] rama IF V_HAY = 0');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_SIN_ESTUDIO, 'La solicitud digitada no existe.', P_CTX);
    END IF;
  END PRC_VERIFICAR_ESTUDIO_CABECERA;

  /*
   * RN-NEW-08
   * Tipo de tarifa (TAP_TPO_TSA) del amparo, ramo, sucursal y compania de la entrada. Sin fila asume U y advierte.
   * Origen: PR_TIPO_DE_PRIMA
   * @param P_ENTRADA entrada de la operacion (amparo, sucursal y compania)
   * @param P_CTX     contexto con el ramo; recibe TPO_TSA
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_TARIFA(P_AMPARO VARCHAR2) IS
      SELECT TAP_TPO_TSA
        FROM TRFA_AMPROS_PRDCTO
       WHERE TAP_CDGO_AMPRO = P_AMPARO
         AND TAP_RAM_CDGO = P_CTX.RAM_CDGO
         AND TAP_SUC_CDGO = P_ENTRADA.P_CDGO_SUCURSAL
         AND TAP_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA
       ORDER BY TAP_TPO_PLZA;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_TARIFA(NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO));
    FETCH C_TARIFA INTO P_CTX.TPO_TSA;
    V_HALLADO := C_TARIFA%FOUND;
    CLOSE C_TARIFA;
    IF NOT V_HALLADO THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_TARIFA_AMPARO RN-NEW-08] rama IF NOT V_HALLADO');
      P_CTX.TPO_TSA := C_TPO_TARIFA_DEFECTO;
      PRC_AGREGAR_ADVERTENCIA(C_NTF_TARIFA_NO_EXISTE, 'La Tarifa No Existe', P_CTX);
    END IF;
  END PRC_CARGAR_TIPO_TARIFA_AMPARO;

  /*
   * RN-075-A, RN-075-B, RN-075-C
   * Significado del estado del siniestro, del estado de pago y del estado del amparo en CG_REF_CODES. Si el
   * codigo no existe el significado queda NULL.
   * Origen: POST-QUERY (SNA) y POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con los estados; recibe SGNFCDO_ESTDO_SNSTRO, SGNFCDO_ESTDO_PGO y SGNFCDO_ESTDO_AMPRO
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    C_DOMINIO_ESTADO_SNSTRO CONSTANT VARCHAR2(20) := 'ESTADO_SINIESTRO';
    C_DOMINIO_ESTADO_PAGO   CONSTANT VARCHAR2(20) := 'ESTADO_SINIESPAGO';
  BEGIN
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_SNSTRO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
         AND RV_LOW_VALUE = P_CTX.SNA_ESTDO_SNSTRO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_SIGNIFICADOS_ESTADO RN-075-A, RN-075-B, RN-075-C] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.SGNFCDO_ESTDO_SNSTRO := NULL;
    END;
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_PGO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_PAGO
         AND RV_LOW_VALUE = P_CTX.SNA_ESTDO_PGO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_SIGNIFICADOS_ESTADO RN-075-A, RN-075-B, RN-075-C] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.SGNFCDO_ESTDO_PGO := NULL;
    END;
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_AMPRO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
         AND RV_LOW_VALUE = P_CTX.AMS_ESTDO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_SIGNIFICADOS_ESTADO RN-075-A, RN-075-B, RN-075-C] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.SGNFCDO_ESTDO_AMPRO := NULL;
    END;
  END PRC_CARGAR_SIGNIFICADOS_ESTADO;

  /*
   * RN-270, RN-071
   * Deuda de la solicitud recibida con DVA_ESTDO = 01 (la anulada no aparece). Con P_FCHA_MRA se filtra por esa
   * mora; sin ella se toma la mas reciente. Sin deuda no es error: EXISTE_DEUDA queda en N.
   * Origen: PRE-QUERY (DVA), Query WHERE del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe la deuda, la mora y FCHA_DSCPCION
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    CURSOR C_DEUDA IS
      SELECT DVA_FCHA_MRA, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_ESTDO
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE
         AND (P_ENTRADA.P_FCHA_MRA IS NULL OR DVA_FCHA_MRA = P_ENTRADA.P_FCHA_MRA)
       ORDER BY DVA_FCHA_MRA DESC;
    V_DEUDA   C_DEUDA%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_DEUDA;
    FETCH C_DEUDA INTO V_DEUDA;
    V_HALLADO := C_DEUDA%FOUND;
    CLOSE C_DEUDA;
    IF NOT V_HALLADO THEN
      PRC_TRZ('[PRC_CARGAR_DEUDA_CONSULTA RN-270, RN-071] rama IF NOT V_HALLADO');
      P_CTX.EXISTE_DEUDA := 'N';
      RETURN;
    END IF;
    P_CTX.EXISTE_DEUDA   := 'S';
    P_CTX.ANT_FCHA_MRA   := V_DEUDA.DVA_FCHA_MRA;
    P_CTX.FCHA_MRA       := NVL(P_CTX.FCHA_MRA, V_DEUDA.DVA_FCHA_MRA);
    P_CTX.DVA_DIAS_DSFSE := V_DEUDA.DVA_DIAS_DSFSE;
    P_CTX.DVA_VLOR_DSFSE := V_DEUDA.DVA_VLOR_DSFSE;
    P_CTX.ANT_DIAS_DSFSE := V_DEUDA.DVA_DIAS_DSFSE;
    P_CTX.ANT_VLOR_DSFSE := V_DEUDA.DVA_VLOR_DSFSE;
    P_CTX.FCHA_DSCPCION  := V_DEUDA.DVA_FCHA_DSCPCION;
    P_CTX.DVA_ESTDO      := V_DEUDA.DVA_ESTDO;
  END PRC_CARGAR_DEUDA_CONSULTA;

  /*
   * RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13
   * Avisos de la deuda con estado de pago 00 o 03, ordenados por ramo y siniestro. Los avisos posteriores al
   * primero heredan su fecha de aviso, la poliza del aviso pasa al contexto, la fecha de pago se recalcula por
   * aviso y se suman avisado y constituido por solicitud y mora.
   * Origen: POST-QUERY (SNA), PRE-QUERY (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; recibe CONSULTA.AVISOS y los sumarios SUM_SNA_*
   * @param P_RES     resultado que se actualiza si falla la fecha de pago de un aviso
   */
  PROCEDURE PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    C_DOMINIO_ESTADO_SNSTRO CONSTANT VARCHAR2(20) := 'ESTADO_SINIESTRO';
    C_DOMINIO_ESTADO_PAGO   CONSTANT VARCHAR2(20) := 'ESTADO_SINIESPAGO';
    CURSOR C_AVISOS(P_MORA DATE) IS
      SELECT A.SNA_NMRO_SNSTRO, A.SNA_RAM_CDGO, A.SNA_NMRO_PLZA, A.SNA_CLSE_PLZA, A.SNA_FCHA_SNSTRO,
             A.SNA_FCHA_AVSO, A.SNA_CAUSA_SNSTRO, A.SNA_ESTDO_SNSTRO, A.SNA_ESTDO_PGO,
             A.SNA_VLOR_AVSDO, A.SNA_VLOR_CNSTTDO,
             (SELECT SUBSTR(C.CAS_DSCRPCION, 1, 100)
                FROM CAUSAS_SNSTRO C
               WHERE C.CAS_CDGO_CAUSA = A.SNA_CAUSA_SNSTRO
                 AND C.CAS_RAM_CDGO = A.SNA_RAM_CDGO) AS DSCRPCION_CAUSA,
             (SELECT SUBSTR(R.RV_MEANING, 1, 100)
                FROM CG_REF_CODES R
               WHERE R.RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
                 AND R.RV_LOW_VALUE = A.SNA_ESTDO_SNSTRO
                 AND ROWNUM = 1) AS SGNFCDO_SNSTRO,
             (SELECT SUBSTR(R.RV_MEANING, 1, 100)
                FROM CG_REF_CODES R
               WHERE R.RV_DOMAIN = C_DOMINIO_ESTADO_PAGO
                 AND R.RV_LOW_VALUE = A.SNA_ESTDO_PGO
                 AND ROWNUM = 1) AS SGNFCDO_PGO
        FROM AVSOS_SNSTROS A
       WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_MORA
         AND A.SNA_ESTDO_PGO IN (C_ESTDO_PGO_INICIAL, C_ESTDO_PGO_OBJETADO)
       ORDER BY A.SNA_RAM_CDGO, A.SNA_NMRO_SNSTRO;
    V_AVISO  T_AVISO_CONSULTA;
    V_INDICE PLS_INTEGER := 0;
  BEGIN
    IF P_CTX.FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_AVISOS_CONSULTA RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13] rama IF P_CTX.FCHA_MRA IS NULL');
      RETURN;
    END IF;
    FOR V_FILA IN C_AVISOS(P_CTX.FCHA_MRA) LOOP
      V_INDICE := V_INDICE + 1;
      IF P_CTX.FCHA_AVISO IS NULL THEN
        PRC_TRZ('[PRC_CARGAR_AVISOS_CONSULTA RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13] rama IF P_CTX.FCHA_AVISO IS NULL');
        P_CTX.FCHA_AVISO := V_FILA.SNA_FCHA_AVSO;
      END IF;
      P_CTX.NMRO_PLZA := V_FILA.SNA_NMRO_PLZA;
      P_CTX.CLSE_PLZA := V_FILA.SNA_CLSE_PLZA;
      P_CTX.RAM_CDGO  := V_FILA.SNA_RAM_CDGO;
      P_CTX.SNA_NMRO_PLZA := V_FILA.SNA_NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := V_FILA.SNA_CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := V_FILA.SNA_RAM_CDGO;
      PRC_TRZ('ANTES   PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06');
      PRC_CARGAR_FECHA_PAGO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_CARGAR_AVISOS_CONSULTA RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
        RETURN;
      END IF;
      V_AVISO.NMRO_SNSTRO              := V_FILA.SNA_NMRO_SNSTRO;
      V_AVISO.RAM_CDGO                 := V_FILA.SNA_RAM_CDGO;
      V_AVISO.NMRO_PLZA                := V_FILA.SNA_NMRO_PLZA;
      V_AVISO.CLSE_PLZA                := V_FILA.SNA_CLSE_PLZA;
      V_AVISO.FCHA_SNSTRO              := V_FILA.SNA_FCHA_SNSTRO;
      V_AVISO.FCHA_AVSO                := P_CTX.FCHA_AVISO;
      V_AVISO.FCHA_PGO                 := P_CTX.FCHA_PGO;
      V_AVISO.PRDO                     := P_CTX.PRDO_PGO;
      V_AVISO.CAUSA                    := V_FILA.SNA_CAUSA_SNSTRO;
      V_AVISO.DSCRPCION_CAUSA          := V_FILA.DSCRPCION_CAUSA;
      V_AVISO.ESTDO_SNSTRO             := V_FILA.SNA_ESTDO_SNSTRO;
      V_AVISO.SIGNIFICADO_ESTDO_SNSTRO := V_FILA.SGNFCDO_SNSTRO;
      V_AVISO.ESTDO_PGO                := V_FILA.SNA_ESTDO_PGO;
      V_AVISO.SIGNIFICADO_ESTDO_PGO    := V_FILA.SGNFCDO_PGO;
      V_AVISO.VLOR_AVSDO               := V_FILA.SNA_VLOR_AVSDO;
      V_AVISO.VLOR_CNSTTDO             := V_FILA.SNA_VLOR_CNSTTDO;
      P_CTX.CONSULTA.AVISOS(V_INDICE)  := V_AVISO;
    END LOOP;
    SELECT NVL(SUM(SNA_VLOR_AVSDO), 0), NVL(SUM(SNA_VLOR_CNSTTDO), 0)
      INTO P_CTX.SUM_SNA_VLOR_AVSDO, P_CTX.SUM_SNA_VLOR_CNSTTDO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    P_CTX.CONSULTA.SUM_VLOR_AVSDO   := P_CTX.SUM_SNA_VLOR_AVSDO;
    P_CTX.CONSULTA.SUM_VLOR_CNSTTDO := P_CTX.SUM_SNA_VLOR_CNSTTDO;
  END PRC_CARGAR_AVISOS_CONSULTA;

  /*
   * RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12
   * Arrendatarios de la solicitud, solo lectura. Con riesgo vigente en RSGOS_VGNTES se devuelven los vigentes
   * (origen V); si no, los de la fila mas reciente de RSGOS_RCBOS_NITS ordenados por RRN_TPO_NIT DESC (origen R).
   * El nombre sale de PK_TERCEROS.F_NOMBRES.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS), POST-QUERY (ARR_VIG) y (ARR_RET)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; recibe ARRENDATARIOS y CONSULTA.ARRENDATARIOS
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VIGENTES IS
      SELECT RVN_PRS_TPO_IDNTFCCION AS TPO_IDNTFCCION, RVN_PRS_NMRO_IDNTFCCION AS NMRO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION), 1, 200) AS NMBRE,
             RVN_TPO_NIT AS TPO_NIT
        FROM RSGOS_VGNTES_NITS
       WHERE RVN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVN_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND RVN_CLSE_PLZA = P_CTX.CLSE_PLZA
         AND RVN_RAM_CDGO = P_CTX.RAM_CDGO;
    CURSOR C_RETIRADOS IS
      SELECT RRN_TPO_IDNTFCCION AS TPO_IDNTFCCION, RRN_NMRO_IDNTFCCION AS NMRO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(RRN_NMRO_IDNTFCCION, RRN_TPO_IDNTFCCION), 1, 200) AS NMBRE,
             RRN_TPO_NIT AS TPO_NIT
        FROM RSGOS_RCBOS_NITS
       WHERE RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RRN_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND RRN_CLSE_PLZA = P_CTX.CLSE_PLZA
         AND RRN_RAM_CDGO = P_CTX.RAM_CDGO
         AND RRN_FCHA_MDFCCION = (SELECT MAX(N2.RRN_FCHA_MDFCCION)
                                    FROM RSGOS_RCBOS_NITS N2
                                   WHERE N2.RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                                     AND N2.RRN_NMRO_PLZA = P_CTX.NMRO_PLZA
                                     AND N2.RRN_CLSE_PLZA = P_CTX.CLSE_PLZA
                                     AND N2.RRN_RAM_CDGO = P_CTX.RAM_CDGO)
       ORDER BY RRN_TPO_NIT DESC;
    V_ARRENDATARIO T_ARRENDATARIO_CONSULTA;
    V_EXISTE       NUMBER;
    V_INDICE       PLS_INTEGER := 0;
  BEGIN
    P_CTX.ARRENDATARIOS.DELETE;
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND RVI_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND RVI_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND RVI_RAM_CDGO = P_CTX.RAM_CDGO
       AND ROWNUM = 1;
    IF V_EXISTE > 0 THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIOS_CONSULTA RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12] rama IF V_EXISTE > 0');
      V_ARRENDATARIO.ORIGEN := 'V';
      FOR V_FILA IN C_VIGENTES LOOP
        V_INDICE := V_INDICE + 1;
        V_ARRENDATARIO.TPO_IDNTFCCION  := V_FILA.TPO_IDNTFCCION;
        V_ARRENDATARIO.NMRO_IDNTFCCION := V_FILA.NMRO_IDNTFCCION;
        V_ARRENDATARIO.NMBRE           := V_FILA.NMBRE;
        V_ARRENDATARIO.TPO_NIT         := V_FILA.TPO_NIT;
        P_CTX.ARRENDATARIOS(V_INDICE)  := V_ARRENDATARIO;
      END LOOP;
    ELSE
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIOS_CONSULTA RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12] rama ELSE de IF V_EXISTE > 0');
      V_ARRENDATARIO.ORIGEN := 'R';
      FOR V_FILA IN C_RETIRADOS LOOP
        V_INDICE := V_INDICE + 1;
        V_ARRENDATARIO.TPO_IDNTFCCION  := V_FILA.TPO_IDNTFCCION;
        V_ARRENDATARIO.NMRO_IDNTFCCION := V_FILA.NMRO_IDNTFCCION;
        V_ARRENDATARIO.NMBRE           := V_FILA.NMBRE;
        V_ARRENDATARIO.TPO_NIT         := V_FILA.TPO_NIT;
        P_CTX.ARRENDATARIOS(V_INDICE)  := V_ARRENDATARIO;
      END LOOP;
    END IF;
    P_CTX.CONSULTA.ARRENDATARIOS := P_CTX.ARRENDATARIOS;
    PRC_LOG('ARRENDATARIOS', V_ARRENDATARIO.ORIGEN || ' ' || V_INDICE);
  END PRC_CARGAR_ARRENDATARIOS_CONSULTA;

  /*
   * RN-NEW-53
   * Direccion de estudio (tipo E) de la solicitud cuando no se informa la del inmueble. Sin fila advierte.
   * Origen: WHEN-NEW-BLOCK-INSTANCE (DRC)
   * @param P_ENTRADA entrada de la operacion (P_DIRECCION_INMUEBLE)
   * @param P_CTX     contexto que recibe DIRECCION_ESTUDIO
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_ENTRADA.P_DIRECCION_INMUEBLE IS NOT NULL THEN
      PRC_TRZ('[PRC_CARGAR_DIRECCION_ESTUDIO RN-NEW-53] rama IF P_ENTRADA.P_DIRECCION_INMUEBLE IS NOT NULL');
      RETURN;
    END IF;
    SELECT SUBSTR(DI_DIRECCION, 1, 200)
      INTO P_CTX.DIRECCION_ESTUDIO
      FROM DIRECCIONES
     WHERE DI_SOLICITUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DI_TPO_DRCCION = C_TPO_DIRECCION_ESTUDIO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_DIRECCION_ESTUDIO RN-NEW-53] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      P_CTX.DIRECCION_ESTUDIO := NULL;
      PRC_AGREGAR_ADVERTENCIA(C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA,
                              'No se encontro direccion de estudio', P_CTX);
  END PRC_CARGAR_DIRECCION_ESTUDIO;

  /*
   * RN-074, RN-NEW-18
   * Advierte si la solicitud tiene cambios de arrendatarios en RSGOS_SGMNTO y si el contrato ya fue revisado
   * en DTLLE_DCMNTOS_SNSTRO. No bloquea.
   * Origen: PR_CONSULTA_RSGOS_SGMNTO, WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe las advertencias
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
    V_EXISTE NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM RSGOS_SGMNTO
     WHERE RSG_SLCTD = P_ENTRADA.P_NMRO_SLCTUD
       AND ROWNUM = 1;
    IF V_EXISTE > 0 THEN
      PRC_TRZ('[PRC_CARGAR_CAMBIOS_ARRENDATARIOS RN-074, RN-NEW-18] rama IF V_EXISTE > 0');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_CAMBIO_ARRENDATARIOS,
          'La solicitud ha tenido cambios en los arrendatarios en el modulo de operacion. Verifique', P_CTX);
    END IF;
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM DTLLE_DCMNTOS_SNSTRO
     WHERE DDS_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    IF V_EXISTE > 0 THEN
      PRC_TRZ('[PRC_CARGAR_CAMBIOS_ARRENDATARIOS RN-074, RN-NEW-18] rama IF V_EXISTE > 0');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_CONTRATO_REVISADO, 'El contrato ya fue revisado y aprobado', P_CTX);
    END IF;
  END PRC_CARGAR_CAMBIOS_ARRENDATARIOS;

  /*
   * RN-NEW-21
   * Advierte si existe un aviso de la solicitud con estado de siniestro 09 y estado de pago 03, con la fecha de
   * aviso maxima. No bloquea.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe la advertencia
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_FECHA DATE;
  BEGIN
    SELECT MAX(SNA_FCHA_AVSO)
      INTO V_FECHA
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_OBJETADO
       AND SNA_ESTDO_PGO = C_ESTDO_PGO_OBJETADO;
    IF V_FECHA IS NOT NULL THEN
      PRC_TRZ('[PRC_CARGAR_AVISO_OBJETADO RN-NEW-21] rama IF V_FECHA IS NOT NULL');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_OBJETADO_EXISTENTE,
          'Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso '
          || TO_CHAR(V_FECHA, 'DD/MM/YYYY'), P_CTX);
    END IF;
  END PRC_CARGAR_AVISO_OBJETADO;

  /*
   * RN-NEW-09, RN-NEW-10, RN-NEW-11
   * Conceptos de valor de los avisos de la deuda (origen E). El valor mensual es el total dividido por
   * VSN_PRDOS cuando los periodos son mayores que cero; en conceptos de recuperacion (R) el constituido mensual
   * es el total sin dividir. El asegurado sale de F_VALORES_ASEGURADOS.
   * Origen: POST-QUERY (VSN), BUSCAR_ASEGURADO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; agrega los conceptos a CONSULTA.CONCEPTOS
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_CONCEPTOS(P_MORA DATE) IS
      SELECT V.VSN_CNCPTO_VLOR, V.VSN_CDGO_AMPRO, V.VSN_RAM_CDGO, V.VSN_PRDOS, V.VSN_VLOR_AVSDO,
             V.VSN_VLOR_CNSTTDO, V.VSN_FCHA_DSDE, V.VSN_FCHA_HSTA, A.SNA_NMRO_PLZA,
             SUBSTR(P.VPR_DSCRPCION, 1, 100) AS VPR_DSCRPCION, P.VPR_TPO_VLOR
        FROM VLRES_SNSTROS V
       INNER JOIN AVSOS_SNSTROS A
          ON A.SNA_NMRO_SNSTRO = V.VSN_NMRO_SNSTRO
         AND A.SNA_RAM_CDGO = V.VSN_RAM_CDGO
       INNER JOIN VLRES_PRDCTO P
          ON P.VPR_RAM_CDGO = V.VSN_RAM_CDGO
         AND P.VPR_CDGO = V.VSN_CNCPTO_VLOR
       WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_MORA
         AND A.SNA_ESTDO_PGO IN (C_ESTDO_PGO_INICIAL, C_ESTDO_PGO_OBJETADO)
       ORDER BY V.VSN_RAM_CDGO, V.VSN_NMRO_SNSTRO, V.VSN_CDGO_AMPRO, V.VSN_CNCPTO_VLOR;
    V_CONCEPTO T_CONCEPTO_CONSULTA;
    V_VACIO    T_CONCEPTO_CONSULTA;
    V_ASEGURADO VARCHAR2(240);
    V_INDICE   PLS_INTEGER := P_CTX.CONSULTA.CONCEPTOS.COUNT;
  BEGIN
    IF P_CTX.FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_CONCEPTOS_CONSULTA RN-NEW-09, RN-NEW-10, RN-NEW-11] rama IF P_CTX.FCHA_MRA IS NULL');
      RETURN;
    END IF;
    FOR V_FILA IN C_CONCEPTOS(P_CTX.FCHA_MRA) LOOP
      V_INDICE := V_INDICE + 1;
      V_CONCEPTO := V_VACIO;
      V_CONCEPTO.CNCPTO_VLOR  := V_FILA.VSN_CNCPTO_VLOR;
      V_CONCEPTO.DSCRPCION    := V_FILA.VPR_DSCRPCION;
      V_CONCEPTO.TPO_VLOR     := V_FILA.VPR_TPO_VLOR;
      V_CONCEPTO.CDGO_AMPRO   := V_FILA.VSN_CDGO_AMPRO;
      V_CONCEPTO.PRDOS        := V_FILA.VSN_PRDOS;
      V_CONCEPTO.VLOR_AVSDO   := V_FILA.VSN_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO := V_FILA.VSN_VLOR_CNSTTDO;
      V_CONCEPTO.FCHA_DSDE1   := V_FILA.VSN_FCHA_DSDE;
      V_CONCEPTO.FCHA_HSTA1   := V_FILA.VSN_FCHA_HSTA;
      V_CONCEPTO.ORIGEN       := 'E';
      IF NVL(V_FILA.VSN_PRDOS, 0) > 0 THEN
        PRC_TRZ('[PRC_CARGAR_CONCEPTOS_CONSULTA RN-NEW-09, RN-NEW-10, RN-NEW-11] rama IF NVL(V_FILA.VSN_PRDOS, 0) > 0');
        V_CONCEPTO.VLOR_AVSDO_MENSUAL   := V_FILA.VSN_VLOR_AVSDO / V_FILA.VSN_PRDOS;
        V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := V_FILA.VSN_VLOR_CNSTTDO / V_FILA.VSN_PRDOS;
      END IF;
      IF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        PRC_TRZ('[PRC_CARGAR_CONCEPTOS_CONSULTA RN-NEW-09, RN-NEW-10, RN-NEW-11] rama IF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION');
        V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := V_FILA.VSN_VLOR_CNSTTDO;
      END IF;
      BEGIN
        V_CONCEPTO.ASGRDO := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, V_FILA.SNA_NMRO_PLZA,
                                                  V_FILA.VSN_CDGO_AMPRO, V_FILA.VSN_RAM_CDGO,
                                                  V_FILA.VSN_CNCPTO_VLOR, V_ASEGURADO);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_CARGAR_CONCEPTOS_CONSULTA RN-NEW-09, RN-NEW-10, RN-NEW-11] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          V_CONCEPTO.ASGRDO := NULL;
      END;
      P_CTX.CONSULTA.CONCEPTOS(V_INDICE) := V_CONCEPTO;
    END LOOP;
  END PRC_CARGAR_CONCEPTOS_CONSULTA;

  /* ==========================================================================
     SECCION 3: validaciones de campo y calculos
     ========================================================================== */

  /* Entrada de PKG_LQDCN_SNSTROS armada por PRC_ARMAR_ENTRADA_LIQUIDACION (estado privado de sesion). */
  /*
   * Obligatorios, tipos y rangos de la consulta.
   * Origen: convencion de contrato publico (sin origen en la forma).
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_CONSULTA] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL OR P_ENTRADA.P_CDGO_COMPANIA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_CONSULTA] rama IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL O...');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe informar usuario, solicitud, sucursal y compania', NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SLCTUD <= 0 OR P_ENTRADA.P_NMRO_SLCTUD <> TRUNC(P_ENTRADA.P_NMRO_SLCTUD) THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_CONSULTA] rama IF P_ENTRADA.P_NMRO_SLCTUD <= 0 OR P_ENTRADA.P_NMRO_SLCTUD <> TRUNC(P_ENTRADA.P_NMRO_SLCTUD)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'El numero de solicitud debe ser un entero mayor que cero', NULL, P_RES);
      RETURN;
    END IF;
    P_CTX.MODO       := NULL;
    P_CTX.FCHA_AVISO := P_ENTRADA.P_FCHA_AVISO;
    P_CTX.FCHA_MRA   := P_ENTRADA.P_FCHA_MRA;
  END PRC_VALIDAR_ENTRADA_CONSULTA;

  /*
   * Obligatorios del alta, modificacion o amparo adicional. Deduce el modo: A alta, M modificacion,
   * D amparo adicional (DA-19).
   * Origen: convencion de contrato publico (sin origen en la forma).
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_REGISTRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_ADICIONAL BOOLEAN := FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO);
    V_INDICE    PLS_INTEGER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL OR P_ENTRADA.P_CDGO_COMPANIA IS NULL
       OR P_ENTRADA.P_FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL O...');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe informar usuario, solicitud, sucursal, compania y fecha de mora', NULL, P_RES);
      RETURN;
    END IF;
    IF NVL(P_ENTRADA.P_VLOR_SLVMNTO_RCBRO, 0) < 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) < 0
       OR NVL(P_ENTRADA.P_VLOR_DSFSE, 0) < 0 THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF NVL(P_ENTRADA.P_VLOR_SLVMNTO_RCBRO, 0) < 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) < 0 OR NVL(P_ENTRADA.P_VLOR_DS...');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'Los valores y dias informados no pueden ser negativos',
                    NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_CDGO_AMPRO IS NOT NULL AND P_ENTRADA.P_CDGO_AMPRO <> C_AMPARO_BASICO
       AND NOT V_ADICIONAL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF P_ENTRADA.P_CDGO_AMPRO IS NOT NULL AND P_ENTRADA.P_CDGO_AMPRO <> C_AMPARO_BASICO AND NOT V_ADICIONAL');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'El codigo de amparo informado no es valido', NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF P_ENTRADA.P_NMRO_SNSTRO IS NULL');
      P_CTX.MODO := 'A';
    ELSIF V_ADICIONAL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama ELSIF V_ADICIONAL');
      P_CTX.MODO := 'D';
    ELSE
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama ELSE de IF P_ENTRADA.P_NMRO_SNSTRO IS NULL');
      P_CTX.MODO := 'M';
    END IF;
    IF (P_CTX.MODO = 'A' AND (V_ADICIONAL OR P_ENTRADA.P_FCHA_AVISO IS NULL))
       OR (P_CTX.MODO <> 'A' AND P_ENTRADA.P_RAM_CDGO IS NULL)
       OR (P_CTX.MODO = 'D' AND (P_ENTRADA.P_FCHA_AVISO IS NULL OR P_ENTRADA.P_CONCEPTOS.COUNT = 0)) THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF (P_CTX.MODO = ''A'' AND (V_ADICIONAL OR P_ENTRADA.P_FCHA_AVISO IS NULL)) OR (P_CTX.MODO <> ''A'' AND P_ENTRADA....');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Faltan datos del aviso: fecha de aviso, siniestro, ramo o conceptos del amparo',
                    NULL, P_RES);
      RETURN;
    END IF;
    V_INDICE := P_ENTRADA.P_CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_ENTRADA.P_CONCEPTOS(V_INDICE).CNCPTO_VLOR IS NULL
         OR NVL(P_ENTRADA.P_CONCEPTOS(V_INDICE).VLOR_AVSDO, 0) < 0
         OR NVL(P_ENTRADA.P_CONCEPTOS(V_INDICE).VLOR_CNSTTDO, 0) < 0 THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF P_ENTRADA.P_CONCEPTOS(V_INDICE).CNCPTO_VLOR IS NULL OR NVL(P_ENTRADA.P_CONCEPTOS(V_INDICE).VLOR_AVSDO, 0) <...');
        PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                      'Cada concepto debe tener codigo y valores no negativos', NULL, P_RES);
        RETURN;
      END IF;
      V_INDICE := P_ENTRADA.P_CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    P_CTX.ADICIONALES := CASE WHEN V_ADICIONAL THEN 'S' ELSE 'N' END;
    P_CTX.FCHA_AVISO  := P_ENTRADA.P_FCHA_AVISO;
    P_CTX.FCHA_MRA    := P_ENTRADA.P_FCHA_MRA;
    IF P_CTX.MODO <> 'A' THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_REGISTRO] rama IF P_CTX.MODO <> ''A''');
      P_CTX.SNA_NMRO_SNSTRO := P_ENTRADA.P_NMRO_SNSTRO;
      P_CTX.SNA_RAM_CDGO    := P_ENTRADA.P_RAM_CDGO;
    END IF;
  END PRC_VALIDAR_ENTRADA_REGISTRO;

  /*
   * RN-046
   * La anulacion exige solicitud, mora y siniestro cargados.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_ANULACION RN-046] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_FCHA_MRA IS NULL
       OR P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_ANULACION RN-046] rama IF P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_FCHA_MRA IS NULL OR P_ENTRADA.P_NMRO_SNSTRO IS NULL');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe escoger primero el siniestro que desea anular.', 'RN-046', P_RES);
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_RAM_CDGO IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_ANULACION RN-046] rama IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_RAM_CDGO IS NULL');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'Debe informar usuario y ramo', NULL, P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_MRA        := P_ENTRADA.P_FCHA_MRA;
    P_CTX.SNA_NMRO_SNSTRO := P_ENTRADA.P_NMRO_SNSTRO;
    P_CTX.SNA_RAM_CDGO    := P_ENTRADA.P_RAM_CDGO;
  END PRC_VALIDAR_ENTRADA_ANULACION;

  /*
   * Borrar concepto exige siniestro, ramo, amparo, concepto, solicitud y mora.
   * Origen: convencion de contrato publico (sin origen en la forma).
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_BORRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_BORRADO] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_FCHA_MRA IS NULL OR P_ENTRADA.P_NMRO_SNSTRO IS NULL
       OR P_ENTRADA.P_RAM_CDGO IS NULL OR P_ENTRADA.P_CDGO_AMPRO IS NULL
       OR P_ENTRADA.P_CNCPTO_VLOR IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA_BORRADO] rama IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_FCHA_MRA IS NULL OR P_E...');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe informar usuario, solicitud, mora, siniestro, ramo, amparo y concepto',
                    NULL, P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_MRA        := P_ENTRADA.P_FCHA_MRA;
    P_CTX.SNA_NMRO_SNSTRO := P_ENTRADA.P_NMRO_SNSTRO;
    P_CTX.SNA_RAM_CDGO    := P_ENTRADA.P_RAM_CDGO;
    P_CTX.AMS_CDGO_AMPRO  := P_ENTRADA.P_CDGO_AMPRO;
    P_CTX.CONCEPTO_BORRADO := P_ENTRADA.P_CNCPTO_VLOR;
  END PRC_VALIDAR_ENTRADA_BORRADO;

  /*
   * RN-011, RN-012
   * La solicitud debe existir y, en el alta, no debe tener aviso con la misma mora.
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_SOLICITUD RN-011, RN-012] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM ARRNDTRIOS
     WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND ROWNUM = 1;
    IF V_CUENTA = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_SOLICITUD RN-011, RN-012] rama IF V_CUENTA = 0');
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM SLCTDES_ESTDIOS
       WHERE SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
         AND ROWNUM = 1;
    END IF;
    IF V_CUENTA = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_SOLICITUD RN-011, RN-012] rama IF V_CUENTA = 0');
      PRC_SET_ERROR(C_ERR_SOLICITUD_INVALIDA, 'La Solicitud Es Invalida', 'RN-011', P_RES);
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' AND V_MORA IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_SOLICITUD RN-011, RN-012] rama IF P_CTX.MODO = ''A'' AND V_MORA IS NOT NULL');
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND SNA_FCHA_SNSTRO = V_MORA;
      IF V_CUENTA > 0 THEN
        PRC_TRZ('[PRC_VALIDAR_SOLICITUD RN-011, RN-012] rama IF V_CUENTA > 0');
        PRC_SET_ERROR(C_ERR_SINIESTRO_YA_EXISTE,
                      'Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: '
                      || TO_CHAR(V_MORA, 'DD/MM/YYYY'), 'RN-012', P_RES);
      END IF;
    END IF;
  END PRC_VALIDAR_SOLICITUD;

  /*
   * RN-016, RN-017, RN-NEW-15
   * Poliza individual: vigente a la mora y primas pagadas (FUN_VALIDA_PAGO_PLZA distinto de N).
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_POLIZA_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_MORA      DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_HASTA     DATE;
    V_PAGO      VARCHAR2(1);
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.TIPO_POLIZA IS NULL
       OR P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.TIPO_POLIZA IS NULL OR P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_INDIVIDUAL');
      RETURN;
    END IF;
    BEGIN
      SELECT POL_FCHA_HSTA_ACTUAL
        INTO V_HASTA
        FROM PLZAS
       WHERE POL_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
         AND POL_RAM_CDGO = P_CTX.RAM_CDGO
         AND POL_SUC_CDGO = P_ENTRADA.P_CDGO_SUCURSAL
         AND POL_SUC_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_POLIZA_OTRA_SUCURSAL,
                      'No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal',
                      'RN-016', P_RES);
        RETURN;
    END;
    IF V_MORA IS NOT NULL AND V_HASTA <= V_MORA THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama IF V_MORA IS NOT NULL AND V_HASTA <= V_MORA');
      PRC_SET_ERROR(C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE,
                    'La poliza Individual no se encuentra vigente. No se pueden registrar siniestros.',
                    'RN-016', P_RES);
      RETURN;
    END IF;
    IF P_CTX.POLIZA_SIMON IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama IF P_CTX.POLIZA_SIMON IS NULL');
      RETURN;
    END IF;
    BEGIN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] ANTES   PKG_OPERACION.FUN_VALIDA_PAGO_PLZA');
      V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_CTX.POLIZA_SIMON);
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] DESPUES PKG_OPERACION.FUN_VALIDA_PAGO_PLZA' || ' pago=' || V_PAGO);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('PAGO_POLIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_DEP_PAGO_POLIZA,
                      'Error consultando el saldo de la poliza Individual.', 'RN-NEW-15', P_RES);
        RETURN;
    END;
    IF V_PAGO = 'N' THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15] rama IF V_PAGO = ''N''');
      PRC_SET_ERROR(C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO,
                    'No se puede registrar el siniestro, pertenece a una poliza individual que no ha cancelado la totalidad de las primas.',
                    'RN-017', P_RES);
    END IF;
  END PRC_VALIDAR_POLIZA_INDIVIDUAL;

  /*
   * RN-028-A, RN-028-B, RN-NEW-29
   * Con poliza SIMON: ni provisoria ni anulada; el error de consulta es bloqueante.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_POLIZA_NO_PROVISORIA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
    -- PENDIENTE: confirmar nombre y firma de SIM_PCK_NOVEDADES_LIBERTADOR (D-10) y mover 3/37/486 a la especificacion
    C_CIA_PROVISORIA     CONSTANT NUMBER := 3;
    C_SECCION_PROVISORIA CONSTANT NUMBER := 37;
    C_RAMO_PROVISORIA    CONSTANT NUMBER := 486;
    V_PROVISORIA VARCHAR2(3);
    V_TERMOK     VARCHAR2(3);
    V_ANUPOL     VARCHAR2(3);
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.POLIZA_SIMON IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_NO_PROVISORIA RN-028-A, RN-028-B, RN-NEW-29] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.POLIZA_SIMON IS NULL');
      RETURN;
    END IF;
    BEGIN
      SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA(C_CIA_PROVISORIA, C_SECCION_PROVISORIA,
          C_RAMO_PROVISORIA, P_CTX.POLIZA_SIMON, V_PROVISORIA, V_TERMOK, V_ANUPOL);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_POLIZA_NO_PROVISORIA RN-028-A, RN-028-B, RN-NEW-29] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('POLIZA_PROVISORIA', SQLCODE);
        PRC_SET_ERROR(C_ERR_DEP_POLIZA_PROVISORIA,
                      'Error consultando si la poliza es Provisoria', 'RN-NEW-29', P_RES);
        RETURN;
    END;
    P_CTX.POL_PROVISORIA := CASE WHEN V_PROVISORIA = 'S' THEN 'S' ELSE 'N' END;
    P_CTX.POL_ANULADA    := CASE WHEN V_ANUPOL = 'S' THEN 'S' ELSE 'N' END;
    IF P_CTX.POL_PROVISORIA = 'S' THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_NO_PROVISORIA RN-028-A, RN-028-B, RN-NEW-29] rama IF P_CTX.POL_PROVISORIA = ''S''');
      PRC_SET_ERROR(C_ERR_POLIZA_PROVISORIA,
                    'La Poliza esta provisoria no puede ingresar el siniestro. Verifique con Emision',
                    'RN-028-A', P_RES);
    ELSIF P_CTX.POL_ANULADA = 'S' THEN
      PRC_TRZ('[PRC_VALIDAR_POLIZA_NO_PROVISORIA RN-028-A, RN-028-B, RN-NEW-29] rama ELSIF P_CTX.POL_ANULADA = ''S''');
      PRC_SET_ERROR(C_ERR_POLIZA_ANULADA,
                    'La Poliza esta Anulada no puede ingresar el siniestro. Verifique con Emision',
                    'RN-028-B', P_RES);
    END IF;
  END PRC_VALIDAR_POLIZA_NO_PROVISORIA;

  /*
   * RN-021
   * La fecha de aviso no puede ser futura (se rechaza; decision D-02).
   * Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_FECHA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
    V_AVISO DATE := NVL(P_CTX.FCHA_AVISO, P_ENTRADA.P_FCHA_AVISO);
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_AVISO RN-021] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF V_AVISO IS NOT NULL AND TRUNC(V_AVISO) > TRUNC(SYSDATE) THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_AVISO RN-021] rama IF V_AVISO IS NOT NULL AND TRUNC(V_AVISO) > TRUNC(SYSDATE)');
      PRC_SET_ERROR(C_ERR_FECHA_AVISO_FUTURA,
                    'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual', 'RN-021', P_RES);
    END IF;
  END PRC_VALIDAR_FECHA_AVISO;


  /*
   * RN-NEW-23, RN-NEW-24, RN-270
   * Rango de cobro: HSTA = ultimo dia del mes de aviso, DSDE = primer dia del mes anterior. En la consulta sin
   * mora toma la de la deuda vigente (DA-37); si sigue nula propone DSDE. En amparo adicional no hay rango y la mora del aviso se conserva (D-04).
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_RANGO_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_AVISO DATE := NVL(P_CTX.FCHA_AVISO, P_ENTRADA.P_FCHA_AVISO);
    V_BASE  DATE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_AVISO IS NULL THEN
      PRC_TRZ('[PRC_CALCULAR_RANGO_COBRO RN-NEW-23, RN-NEW-24, RN-270] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_AVISO IS NULL');
      RETURN;
    END IF;
    IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      PRC_TRZ('[PRC_CALCULAR_RANGO_COBRO RN-NEW-23, RN-NEW-24, RN-270] rama IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO)');
      -- PENDIENTE: RN-NEW-23/24 piden mora = aviso; DA-19 prohibe cambiar la mora del aviso existente (D-04)
      P_CTX.FCHA_MRA := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
      RETURN;
    END IF;
    P_CTX.FCHA_HSTA_COBRO := LAST_DAY(V_AVISO);
    V_BASE := P_CTX.FCHA_HSTA_COBRO - 31;
    P_CTX.FCHA_DSDE_COBRO := V_BASE - TO_NUMBER(TO_CHAR(V_BASE, 'DD')) + 1;
    IF P_CTX.FCHA_MRA IS NULL AND P_CTX.MODO IS NULL THEN
      PRC_TRZ('[PRC_CALCULAR_RANGO_COBRO RN-NEW-23, RN-NEW-24, RN-270] rama IF P_CTX.FCHA_MRA IS NULL AND P_CTX.MODO IS NULL');
      -- Consulta sin mora: como el bloque DVA de la forma, la mora es la de la deuda vigente mas reciente;
      -- el inicio del cobro solo se propone si no hay deuda (DA-37, D-22).
      SELECT MAX(DVA_FCHA_MRA)
        INTO P_CTX.FCHA_MRA
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE;
    END IF;
    IF P_CTX.FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_CALCULAR_RANGO_COBRO RN-NEW-23, RN-NEW-24, RN-270] rama IF P_CTX.FCHA_MRA IS NULL');
      P_CTX.FCHA_MRA := P_CTX.FCHA_DSDE_COBRO;
    END IF;
  END PRC_CALCULAR_RANGO_COBRO;

  /*
   * RN-029-A, RN-029-B
   * Poliza individual: el mes de HSTA no coincide con el fin de vigencia y HSTA no es anterior a la vigencia final.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                  P_RES IN OUT T_RESULTADO) IS
    V_VIGENCIA_FINAL DATE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.FCHA_HSTA_COBRO IS NULL
       OR NVL(P_CTX.TIPO_POLIZA, ' ') <> C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL RN-029-A, RN-029-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.FCHA_HSTA_COBRO IS NULL OR NVL(P_CTX.TIPO_POLIZA, '' '') <> C_TPO_PO...');
      RETURN;
    END IF;
    BEGIN
      SELECT POL_FCHA_HSTA_INCIAL
        INTO V_VIGENCIA_FINAL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
         AND POL_RAM_CDGO = P_CTX.RAM_CDGO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL RN-029-A, RN-029-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        RETURN;
    END;
    IF TO_CHAR(P_CTX.FCHA_HSTA_COBRO, 'MMYYYY') = TO_CHAR(V_VIGENCIA_FINAL, 'MMYYYY') THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL RN-029-A, RN-029-B] rama IF TO_CHAR(P_CTX.FCHA_HSTA_COBRO, ''MMYYYY'') = TO_CHAR(V_VIGENCIA_FINAL, ''MMYYYY'')');
      PRC_SET_ERROR(C_ERR_FECHA_VIGENCIA_INDIVIDUAL,
                    'La fecha de terminacion de la vigencia de la poliza es : '
                    || TO_CHAR(V_VIGENCIA_FINAL, 'DD/MM/YYYY'), 'RN-029-A', P_RES);
    ELSIF TRUNC(P_CTX.FCHA_HSTA_COBRO) < TRUNC(V_VIGENCIA_FINAL) THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL RN-029-A, RN-029-B] rama ELSIF TRUNC(P_CTX.FCHA_HSTA_COBRO) < TRUNC(V_VIGENCIA_FINAL)');
      PRC_SET_ERROR(C_ERR_FECHA_VIGENCIA_INDIVIDUAL,
                    'La fecha de terminacion de la vigencia de la poliza es : '
                    || TO_CHAR(V_VIGENCIA_FINAL, 'DD/MM/YYYY'), 'RN-029-B', P_RES);
    END IF;
  END PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL;

  /*
   * RN-022, RN-023, RN-024
   * Mora no anterior a 180 dias, no posterior al aviso y no anterior al ingreso al seguro (amparo 01).
   * La mora de un aviso existente no se revalida en amparo adicional (D-04).
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) / KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_RANGO_FECHA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_MORA  DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_AVISO DATE := NVL(P_CTX.FCHA_AVISO, P_ENTRADA.P_FCHA_AVISO);
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_MORA IS NULL OR P_CTX.MODO = 'D' THEN
      PRC_TRZ('[PRC_VALIDAR_RANGO_FECHA_MORA RN-022, RN-023, RN-024] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_MORA IS NULL OR P_CTX.MODO = ''D''');
      RETURN;
    END IF;
    IF V_MORA < SYSDATE - C_DIAS_MORA_MAXIMOS THEN
      PRC_TRZ('[PRC_VALIDAR_RANGO_FECHA_MORA RN-022, RN-023, RN-024] rama IF V_MORA < SYSDATE - C_DIAS_MORA_MAXIMOS');
      PRC_SET_ERROR(C_ERR_MORA_MUY_ANTIGUA, 'La Fecha de Mora no Puede ser menor a 6 meses',
                    'RN-022', P_RES);
      RETURN;
    END IF;
    IF V_AVISO IS NOT NULL AND V_MORA > V_AVISO THEN
      PRC_TRZ('[PRC_VALIDAR_RANGO_FECHA_MORA RN-022, RN-023, RN-024] rama IF V_AVISO IS NOT NULL AND V_MORA > V_AVISO');
      PRC_SET_ERROR(C_ERR_MORA_MAYOR_AVISO,
                    'La Fecha de Mora no Puede ser Mayor a la Fecha de Aviso', 'RN-023', P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA,
                                                P_CTX.CLSE_PLZA, C_CNF_RAMO, C_AMPARO_BASICO));
    PRC_LOG('FCHA_INGRESO', TO_CHAR(P_CTX.FCHA_INGRESO, 'YYYYMMDD'));
    IF TRUNC(V_MORA) < P_CTX.FCHA_INGRESO THEN
      PRC_TRZ('[PRC_VALIDAR_RANGO_FECHA_MORA RN-022, RN-023, RN-024] rama IF TRUNC(V_MORA) < P_CTX.FCHA_INGRESO');
      PRC_SET_ERROR(C_ERR_MORA_ANTERIOR_INGRESO,
                    'La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro',
                    'RN-024', P_RES);
    END IF;
  END PRC_VALIDAR_RANGO_FECHA_MORA;

  /*
   * RN-025, RN-026
   * Alta: sin aviso previo con solicitud y mora; mora posterior a la del ultimo siniestro con amparo 01.
   * Origen: KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_MORA_UNICA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                   P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' OR V_MORA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_MORA_UNICA RN-025, RN-026] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A'' OR V_MORA IS NULL');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = V_MORA;
    IF V_CUENTA > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_MORA_UNICA RN-025, RN-026] rama IF V_CUENTA > 0');
      PRC_SET_ERROR(C_ERR_SINIESTRO_YA_EXISTE,
                    'El siniestro ya ha sido ingresado. Existe el numero de la solicitud y la fecha de mora creados.',
                    'RN-025', P_RES);
      RETURN;
    END IF;
    SELECT MAX(A.SNA_FCHA_SNSTRO)
      INTO P_CTX.FCHA_MRA_ULTIMO_SNSTRO
      FROM AVSOS_SNSTROS A
     INNER JOIN AMPROS_SNSTROS M ON A.SNA_NMRO_SNSTRO = M.AMS_NMRO_SNSTRO
     WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND M.AMS_CDGO_AMPRO = C_AMPARO_BASICO;
    IF V_MORA <= P_CTX.FCHA_MRA_ULTIMO_SNSTRO THEN
      PRC_TRZ('[PRC_VALIDAR_MORA_UNICA RN-025, RN-026] rama IF V_MORA <= P_CTX.FCHA_MRA_ULTIMO_SNSTRO');
      PRC_SET_ERROR(C_ERR_MORA_MAS_RECIENTE,
                    'Existe un siniestro con fecha de mora mas reciente '
                    || TO_CHAR(P_CTX.FCHA_MRA_ULTIMO_SNSTRO, 'DD/MM/YYYY')
                    || '. No se puede grabar este siniestro.', 'RN-026', P_RES);
    END IF;
  END PRC_VALIDAR_MORA_UNICA;

  /*
   * RN-027-A, RN-027-B
   * La mora no cae en un rango ya liquidado en estado 03 (cuenta la ultima coincidencia).
   * Origen: PR_VALIDA_PAGO_ANTERIOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_PAGO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_MORA DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_ESTA VARCHAR2(1) := 'N';
    CURSOR C_LIQUIDACIONES IS
      SELECT L.LQT_FCHA_DSDE, L.LQT_FCHA_HSTA, V.VLQ_VLOR
        FROM LQDCNES_DTLLE L
       INNER JOIN VLRES_LQDCION V ON V.VLQ_NMRO_SLCTUD = L.LQT_NMRO_SLCTUD
                                 AND V.VLQ_TPO_LQDCION = L.LQT_TPO_LQDCION
                                 AND V.VLQ_PRDO = L.LQT_PRDO
                                 AND V.VLQ_SERIE = L.LQT_SERIE
       WHERE L.LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND L.LQT_FCHA_MRA < V_MORA
         AND L.LQT_ESTDO_LQDCION = C_ESTDO_LQDCION_PAGADA
         AND V.VLQ_ORGEN NOT IN ('V', 'E', 'N', 'A', 'R')
       ORDER BY L.LQT_FCHA_DSDE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' OR V_MORA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_PAGO_ANTERIOR RN-027-A, RN-027-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A'' OR V_MORA IS NULL');
      RETURN;
    END IF;
    FOR R_LIQ IN C_LIQUIDACIONES LOOP
      IF TRUNC(V_MORA) BETWEEN TRUNC(R_LIQ.LQT_FCHA_DSDE) AND TRUNC(R_LIQ.LQT_FCHA_HSTA) THEN
        PRC_TRZ('[PRC_VALIDAR_PAGO_ANTERIOR RN-027-A, RN-027-B] rama IF TRUNC(V_MORA) BETWEEN TRUNC(R_LIQ.LQT_FCHA_DSDE) AND TRUNC(R_LIQ.LQT_FCHA_HSTA)');
        V_ESTA := CASE WHEN R_LIQ.VLQ_VLOR <= 0 THEN 'N' ELSE 'S' END;
      END IF;
    END LOOP;
    IF V_ESTA = 'S' THEN
      PRC_TRZ('[PRC_VALIDAR_PAGO_ANTERIOR RN-027-A, RN-027-B] rama IF V_ESTA = ''S''');
      PRC_SET_ERROR(C_ERR_RANGO_YA_PAGADO,
                    'El rango de la fecha ya ha sido pagado en otro siniestro', 'RN-027-A', P_RES);
    END IF;
  END PRC_VALIDAR_PAGO_ANTERIOR;

  /*
   * RN-NEW-33, RN-NEW-34
   * Reinicia SNSTRO_DOBLE, advierte misma mora y rechaza recuperacion en cero (concepto en curso).
   * Origen: VERIFICAR_SIN_ANTERIOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_MISMA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_MORA        DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_CONCEPTO    T_CONCEPTO_CTX;
    V_EXISTE_SIN  NUMBER := 0;
    V_EXISTE_RECUP NUMBER := 0;
    V_YA_AVISADO  BOOLEAN := FALSE;
  BEGIN
    P_CTX.SNSTRO_DOBLE := 'N';
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_MORA IS NULL OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR V_MORA IS NULL OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    SELECT COUNT(1)
      INTO V_EXISTE_SIN
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND TRUNC(SNA_FCHA_SNSTRO) = TRUNC(V_MORA);
    SELECT COUNT(1)
      INTO V_EXISTE_RECUP
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = V_CONCEPTO.CNCPTO_VLOR
       AND VPR_ESTDO_CNTA <> 'S';
    IF P_CTX.MODO = 'A' AND V_EXISTE_SIN > 0 AND V_EXISTE_RECUP = 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34] rama IF P_CTX.MODO = ''A'' AND V_EXISTE_SIN > 0 AND V_EXISTE_RECUP = 0');
      -- Se evalua una vez por concepto (DA-36): el aviso se agrega una sola vez.
      FOR V_I IN 1 .. P_CTX.ADVERTENCIAS.COUNT LOOP
        IF P_CTX.ADVERTENCIAS(V_I).CODIGO = C_NTF_MISMA_MORA THEN
          PRC_TRZ('[PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34] rama IF P_CTX.ADVERTENCIAS(V_I).CODIGO = C_NTF_MISMA_MORA');
          V_YA_AVISADO := TRUE;
        END IF;
      END LOOP;
      IF NOT V_YA_AVISADO THEN
        PRC_TRZ('[PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34] rama IF NOT V_YA_AVISADO');
        PRC_AGREGAR_ADVERTENCIA(C_NTF_MISMA_MORA, '1.Existe un siniestro con la misma fecha de mora.', P_CTX);
      END IF;
    END IF;
    IF V_EXISTE_RECUP > 0 AND NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) = 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34] rama IF V_EXISTE_RECUP > 0 AND NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) = 0');
      PRC_SET_ERROR(C_ERR_RECUPERACION_EN_CERO, 'No puede ingresar la recuperacion en cero',
                    'RN-NEW-34', P_RES);
    END IF;
  END PRC_VERIFICAR_MISMA_MORA;

  /*
   * RN-NEW-35
   * Marca SNSTRO_DOBLE si el aviso del mes anterior tiene mas de 1 periodo en el amparo 01 tipo S.
   * Origen: VERIFICAR_SIN_ANTERIOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                     P_RES IN OUT T_RESULTADO) IS
    V_MORA      DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_SINIESTRO AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
    V_PERIODOS  NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' OR V_MORA IS NULL THEN
      PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR RN-NEW-35] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A'' OR V_MORA IS NULL');
      RETURN;
    END IF;
    BEGIN
      SELECT SNA_NMRO_SNSTRO
        INTO V_SINIESTRO
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(SNA_FCHA_SNSTRO) = TRUNC(ADD_MONTHS(V_MORA, -1))
         AND SNA_ESTDO_SNSTRO NOT IN ('04', '06');
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR RN-NEW-35] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        RETURN;
      WHEN TOO_MANY_ROWS THEN
        PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR RN-NEW-35] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA,
                      'Error consultando si el siniestro esta reportado doblemente.', 'RN-NEW-35', P_RES);
        RETURN;
    END;
    SELECT MAX(V.VSN_PRDOS)
      INTO V_PERIODOS
      FROM VLRES_SNSTROS V
     INNER JOIN VLRES_PRDCTO P ON V.VSN_CNCPTO_VLOR = P.VPR_CDGO
     WHERE V.VSN_NMRO_SNSTRO = V_SINIESTRO
       AND V.VSN_CDGO_AMPRO = C_AMPARO_BASICO
       AND P.VPR_TPO_VLOR = C_TPO_VLOR_SINIESTRO;
    IF V_PERIODOS > 1 THEN
      PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR RN-NEW-35] rama IF V_PERIODOS > 1');
      P_CTX.SNSTRO_DOBLE := 'S';
    END IF;
  END PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR;

  /*
   * RN-NEW-36
   * Marca SNSTRO_DOBLE si hay liquidacion 03 de otra mora, concepto S, origen distinto de N y E, que cubre la mora.
   * Origen: VERIFICAR_SIN_ANTERIOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                  P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' OR V_MORA IS NULL THEN
      PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO RN-NEW-36] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A'' OR V_MORA IS NULL');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM LQDCNES_DTLLE L
     INNER JOIN VLRES_LQDCION V ON V.VLQ_NMRO_SLCTUD = L.LQT_NMRO_SLCTUD
                               AND V.VLQ_TPO_LQDCION = L.LQT_TPO_LQDCION
                               AND V.VLQ_PRDO = L.LQT_PRDO
                               AND V.VLQ_SERIE = L.LQT_SERIE
     INNER JOIN VLRES_PRDCTO P ON V.VLQ_CNCPTO_VLOR = P.VPR_CDGO
     INNER JOIN AMPROS_SNSTROS M ON L.LQT_NMRO_SNSTRO = M.AMS_NMRO_SNSTRO
                                AND M.AMS_RAM_CDGO = L.LQT_RAM_CDGO
     WHERE L.LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND L.LQT_FCHA_MRA <> V_MORA
       AND L.LQT_ESTDO_LQDCION = C_ESTDO_LQDCION_PAGADA
       AND P.VPR_TPO_VLOR = C_TPO_VLOR_SINIESTRO
       AND V.VLQ_ORGEN NOT IN ('N', 'E')
       AND M.AMS_CDGO_AMPRO = C_AMPARO_BASICO
       AND V_MORA BETWEEN L.LQT_FCHA_DSDE AND L.LQT_FCHA_HSTA;
    IF V_CUENTA > 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO RN-NEW-36] rama IF V_CUENTA > 0');
      P_CTX.SNSTRO_DOBLE := 'S';
    END IF;
  END PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO;

  /*
   * RN-031
   * Si SNSTRO_DOBLE = S rechaza antes de escribir deuda, aviso, amparos o valores.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_RECHAZAR_DOBLE_REPORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.SNSTRO_DOBLE = 'S' THEN
      PRC_TRZ('[PRC_RECHAZAR_DOBLE_REPORTE RN-031] rama IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.SNSTRO_DOBLE = ''S''');
      PRC_SET_ERROR(C_ERR_SINIESTRO_DOBLE, 'El siniestro esta siendo doblemente reportado',
                    'RN-031', P_RES);
    END IF;
  END PRC_RECHAZAR_DOBLE_REPORTE;

  /*
   * RN-263-A, RN-081, RN-263-B, RN-NEW-07
   * Amparo 02 y 03 no vigentes; el amparo debe existir en AMPROS_PRDCTO con estado V. Nulo = amparo basico.
   * Origen: CGFK$CHK_AMS_AMS_APR_FK
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_AMPARO VARCHAR2(2) := NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO);
    V_RAMO   VARCHAR2(2) := NVL(P_ENTRADA.P_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_AMPARO_ENTRADA RN-263-A, RN-081, RN-263-B, RN-NEW-07] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF V_AMPARO IN (C_AMPARO_NO_VIGENTE_02, C_AMPARO_NO_VIGENTE_03) THEN
      PRC_TRZ('[PRC_VALIDAR_AMPARO_ENTRADA RN-263-A, RN-081, RN-263-B, RN-NEW-07] rama IF V_AMPARO IN (C_AMPARO_NO_VIGENTE_02, C_AMPARO_NO_VIGENTE_03)');
      PRC_SET_ERROR(C_ERR_AMPARO_NO_VIGENTE,
                    'Este amparo no se encuentra vigente para generar siniestro', 'RN-263-A', P_RES);
      RETURN;
    END IF;
    BEGIN
      SELECT APR_TPO_AMPRO, APR_DSCRPCION
        INTO P_CTX.AMS_TPO_AMPRO, P_CTX.AMS_DSCRPCION
        FROM AMPROS_PRDCTO
       WHERE APR_CDGO_AMPRO = V_AMPARO
         AND APR_RAM_CDGO = V_RAMO
         AND APR_ESTDO_AMPRO = C_ESTDO_AMPARO_PRODUCTO_VIGENTE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_AMPARO_ENTRADA RN-263-A, RN-081, RN-263-B, RN-NEW-07] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_AMPARO_NO_EXISTE, 'El Amparo no Existe', 'RN-263-B', P_RES);
        RETURN;
    END;
    P_CTX.AMS_CDGO_AMPRO := V_AMPARO;
  END PRC_VALIDAR_AMPARO_ENTRADA;

  /*
   * RN-069
   * Amparos adicionales: el aviso ya tiene el amparo 01 y la deuda tiene fecha de desocupacion.
   * Origen: WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_RAMO   VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, P_ENTRADA.P_RAM_CDGO);
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      PRC_TRZ('[PRC_VALIDAR_AMPARO_ADICIONAL RN-069] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO)');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM AMPROS_SNSTROS
     WHERE AMS_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND AMS_RAM_CDGO = V_RAMO
       AND AMS_CDGO_AMPRO = C_AMPARO_BASICO;
    IF V_CUENTA = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_AMPARO_ADICIONAL RN-069] rama IF V_CUENTA = 0');
      PRC_SET_ERROR(C_ERR_AVISO_SIN_AMPARO_BASICO,
                    'El aviso no tiene el amparo basico. Registrelo antes de agregar un amparo adicional',
                    'RN-069', P_RES);
      RETURN;
    END IF;
    BEGIN
      SELECT DVA_FCHA_DSCPCION
        INTO P_CTX.FCHA_DSCPCION
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_FCHA_MRA = V_MORA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_AMPARO_ADICIONAL RN-069] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.FCHA_DSCPCION := NULL;
    END;
    IF P_CTX.FCHA_DSCPCION IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_AMPARO_ADICIONAL RN-069] rama IF P_CTX.FCHA_DSCPCION IS NULL');
      PRC_SET_ERROR(C_ERR_INMUEBLE_NO_DESOCUPADO,
                    'El Inmueble debe estar Desocupado para Recibir este Amparo', 'RN-069', P_RES);
    END IF;
  END PRC_VALIDAR_AMPARO_ADICIONAL;

  /*
   * RN-034, RN-262-A, RN-262-B, RN-NEW-03
   * Causa por defecto 01; debe existir en CAUSAS_SNSTRO para el ramo (rechaza en registro, advierte en consulta).
   * Origen: CGFK$CHK_SNA_SNA_CAS_FK
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_CAUSA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                              P_RES IN OUT T_RESULTADO) IS
    V_CAUSA VARCHAR2(2);
    V_RAMO  VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    V_CAUSA := NVL(P_ENTRADA.P_CDGO_CAUSA, NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO));
    IF P_CTX.MODO IS NULL AND P_ENTRADA.P_CDGO_CAUSA IS NULL AND P_CTX.SNA_CAUSA_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama IF P_CTX.MODO IS NULL AND P_ENTRADA.P_CDGO_CAUSA IS NULL AND P_CTX.SNA_CAUSA_SNSTRO IS NULL');
      RETURN;
    END IF;
    BEGIN
      SELECT CAS_DSCRPCION
        INTO P_CTX.DSCRPCION_CAUSA
        FROM CAUSAS_SNSTRO
       WHERE CAS_CDGO_CAUSA = V_CAUSA
         AND CAS_RAM_CDGO = V_RAMO;
      IF P_CTX.MODO IS NOT NULL THEN
        PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama IF P_CTX.MODO IS NOT NULL');
        P_CTX.SNA_CAUSA_SNSTRO := V_CAUSA;
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.DSCRPCION_CAUSA := NULL;
        IF P_CTX.MODO IS NULL THEN
          PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama IF P_CTX.MODO IS NULL');
          PRC_AGREGAR_ADVERTENCIA(C_NTF_CAUSA_NO_EXISTE,
                                  'La causa no tiene descripcion para el ramo', P_CTX);
        ELSE
          PRC_TRZ('[PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03] rama ELSE de IF P_CTX.MODO IS NULL');
          PRC_SET_ERROR(C_ERR_CAUSA_NO_EXISTE, 'La Causa No Existe para el Ramo', 'RN-262-B', P_RES);
        END IF;
    END;
  END PRC_VALIDAR_CAUSA;

  /*
   * RN-032
   * No se crea aviso con avisado y constituido ambos en cero.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_VALORES_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.MODO = 'A'
       AND NVL(P_CTX.SNA_VLOR_AVSDO, 0) = 0 AND NVL(P_CTX.SNA_VLOR_CNSTTDO, 0) = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_VALORES_AVISO RN-032] rama IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.MODO = ''A'' AND NVL(P_CTX.SNA_VLOR_AVSDO, 0) = 0 AND NVL(P_CTX.SNA_...');
      PRC_SET_ERROR(C_ERR_VALORES_EN_CERO, 'No Puede Crear un Siniestro con Valores en Cero',
                    'RN-032', P_RES);
    END IF;
  END PRC_VALIDAR_VALORES_AVISO;

  /*
   * RN-236
   * Solicitud estudiada y sin seguro exige direccion del inmueble en el alta.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_DIRECCION_INMUEBLE RN-236] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.ESTUDIADA = 'S' AND P_CTX.SIN_SEGURO = 'S' THEN
      PRC_TRZ('[PRC_VALIDAR_DIRECCION_INMUEBLE RN-236] rama IF P_CTX.ESTUDIADA = ''S'' AND P_CTX.SIN_SEGURO = ''S''');
      P_CTX.REQUIERE_DIRECCION := 'S';
    END IF;
    IF P_CTX.MODO = 'A' AND P_CTX.REQUIERE_DIRECCION = 'S'
       AND TRIM(P_ENTRADA.P_DIRECCION_INMUEBLE) IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_DIRECCION_INMUEBLE RN-236] rama IF P_CTX.MODO = ''A'' AND P_CTX.REQUIERE_DIRECCION = ''S'' AND TRIM(P_ENTRADA.P_DIRECCION_INMUEBLE) IS NULL');
      PRC_SET_ERROR(C_ERR_DIRECCION_INMUEBLE, 'La direccion del inmueble no ha sido ingresada.',
                    'RN-236', P_RES);
    END IF;
  END PRC_VALIDAR_DIRECCION_INMUEBLE;

  /*
   * RN-067, RN-068
   * Calcula PUEDE_DESOCUPAR: N si ya desocupado o sin permiso IDSCPCION; notifica sin rechazar (DA-19).
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_DESOCUPACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_DESOCUPACION RN-067, RN-068] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    P_CTX.PUEDE_DESOCUPAR := 'S';
    IF FUN_PERMISO_USUARIO(P_ENTRADA.P_USUARIO, C_FORMA_DESOCUPACION) = 'N' THEN
      PRC_TRZ('[PRC_VALIDAR_DESOCUPACION RN-067, RN-068] rama IF FUN_PERMISO_USUARIO(P_ENTRADA.P_USUARIO, C_FORMA_DESOCUPACION) = ''N''');
      P_CTX.PUEDE_DESOCUPAR := 'N';
      PRC_AGREGAR_ADVERTENCIA(C_NTF_SIN_PERMISO_DESOCUPAR,
                              'No existe permiso asignados para esta opcion', P_CTX);
    ELSIF P_CTX.FCHA_DSCPCION IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_DESOCUPACION RN-067, RN-068] rama ELSIF P_CTX.FCHA_DSCPCION IS NOT NULL');
      P_CTX.PUEDE_DESOCUPAR := 'N';
      PRC_AGREGAR_ADVERTENCIA(C_NTF_INMUEBLE_DESOCUPADO, 'El Inmueble Ya Fue Desocupado', P_CTX);
    END IF;
  END PRC_VALIDAR_DESOCUPACION;

  /*
   * RN-121, RN-NEW-90, RN-122
   * El concepto en curso existe en VLRES_PRDCTO, esta permitido para ramo y amparo (VLRES_AMPRO_PRDCTO)
   * y se clasifica quien provee los valores. Origen: PR_DESCRIBE_CONCEPTO / LOV CGFK$VSN_CNCPTO_VLOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_CONCEPTO_PRODUCTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
    V_RAMO     VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
    V_AMPARO   VARCHAR2(2) := NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO);
    V_CUENTA   NUMBER;
    V_DIGITADO VARCHAR2(1) := 'N';
    V_IDX_ENT  PLS_INTEGER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_PRODUCTO RN-121, RN-NEW-90, RN-122] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    BEGIN
      SELECT VPR_DSCRPCION, VPR_VLOR_BSE, VPR_TPO_VLOR, VPR_ESTDO_CNTA
        INTO V_CONCEPTO.DSCRPCION, V_CONCEPTO.VLOR_BSE, V_CONCEPTO.TPO_VLOR, V_CONCEPTO.ESTDO_CNTA
        FROM VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = V_RAMO
         AND VPR_CDGO = V_CONCEPTO.CNCPTO_VLOR;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_CONCEPTO_PRODUCTO RN-121, RN-NEW-90, RN-122] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El Concepto No Existe', 'RN-121', P_RES);
        RETURN;
    END;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM VLRES_AMPRO_PRDCTO A
     INNER JOIN VLRES_PRDCTO P ON P.VPR_CDGO = A.VAR_CNCPTO_VLOR AND P.VPR_RAM_CDGO = A.VAR_RAM_CDGO
     WHERE A.VAR_RAM_CDGO = V_RAMO
       AND A.VAR_CDGO_AMPRO = V_AMPARO
       AND A.VAR_CNCPTO_VLOR = V_CONCEPTO.CNCPTO_VLOR
       AND P.VPR_CDGO <> P.VPR_VLOR_BASE;
    -- RN-NEW-90: el filtro de estado de cuenta R es el de la lista de valores de la forma (Validate from List = Yes),
    -- que solo valida lo que se digita. Los conceptos que carga el seguro vigente (01 y 02, estado S) no pasan por
    -- ella, asi que el filtro aplica solo a los conceptos que llegan en la entrada (DA-38, D-8).
    V_IDX_ENT := P_ENTRADA.P_CONCEPTOS.FIRST;
    WHILE V_IDX_ENT IS NOT NULL LOOP
      IF P_ENTRADA.P_CONCEPTOS(V_IDX_ENT).CNCPTO_VLOR = V_CONCEPTO.CNCPTO_VLOR THEN
        PRC_TRZ('[PRC_VALIDAR_CONCEPTO_PRODUCTO RN-121, RN-NEW-90, RN-122] rama IF P_ENTRADA.P_CONCEPTOS(V_IDX_ENT).CNCPTO_VLOR = V_CONCEPTO.CNCPTO_VLOR');
        V_DIGITADO := 'S';
      END IF;
      V_IDX_ENT := P_ENTRADA.P_CONCEPTOS.NEXT(V_IDX_ENT);
    END LOOP;
    IF V_CUENTA = 0
       OR (V_DIGITADO = 'S' AND P_CTX.RETIRADA <> 'S' AND NVL(V_CONCEPTO.ESTDO_CNTA, ' ') <> 'R') THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_PRODUCTO RN-121, RN-NEW-90, RN-122] rama IF V_CUENTA = 0 OR (V_DIGITADO = ''S'' AND P_CTX.RETIRADA <> ''S'' AND NVL(V_CONCEPTO.ESTDO_CNTA, '' '') <> ''R'')');
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE,
                    'El concepto no esta permitido para el ramo y el amparo', 'RN-NEW-90', P_RES);
      RETURN;
    END IF;
    -- PENDIENTE: RN-122 el constituido de conceptos S lo provee la carga del seguro (secciones 2 y 6)
    P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO) := V_CONCEPTO;
  END PRC_VALIDAR_CONCEPTO_PRODUCTO;

  /*
   * RN-083, RN-084
   * Replica la forma: con poliza que tiene numero SIMON no se admiten conceptos de estado de cuenta R;
   * la rama de desempleo solo evalua EXISTE cuando se asigno en la rama anterior.
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                     P_RES IN OUT T_RESULTADO) IS
    V_EXISTE_P NUMBER;
    V_EXISTE   NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA RN-083, RN-084] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_EXISTE_P
      FROM PLZAS
     WHERE POL_NMRO_PLZA = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA)
       AND NVL(POL_POLIZA_SIMON, 0) = 0;
    IF V_EXISTE_P = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA RN-083, RN-084] rama IF V_EXISTE_P = 0');
      SELECT COUNT(1)
        INTO V_EXISTE
        FROM VLRES_PRDCTO
       WHERE VPR_CDGO = P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO).CNCPTO_VLOR
         AND VPR_ESTDO_CNTA = 'R';
      IF V_EXISTE > 0 THEN
        PRC_TRZ('[PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA RN-083, RN-084] rama IF V_EXISTE > 0');
        PRC_SET_ERROR(C_ERR_RECUPERACION_POLIZA_NO_SIMON,
                      'La poliza fue expedida en SIMON, no le puede ingresar conceptos de recuperacion',
                      'RN-083', P_RES);
        RETURN;
      END IF;
    END IF;
    IF P_CTX.MARCA_POLIZA = C_MARCA_DESEMPLEO AND NVL(V_EXISTE, 0) > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA RN-083, RN-084] rama IF P_CTX.MARCA_POLIZA = C_MARCA_DESEMPLEO AND NVL(V_EXISTE, 0) > 0');
      PRC_SET_ERROR(C_ERR_RECUPERACION_DESEMPLEO,
                    'La Solicitud tiene poliza de Desempleo, no le puede ingresar conceptos de recuperacion',
                    'RN-084', P_RES);
    END IF;
  END PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA;

  /*
   * RN-123
   * El concepto no esta en otro aviso vigente de la misma solicitud y mora (estados 03, 04, 06 excluidos).
   * Origen: PR_BUSCA_CONCEPTO_SNSTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_CONCEPTO_NO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_RAMO   VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_NO_REGISTRADO RN-123] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM AVSOS_SNSTROS A
     INNER JOIN VLRES_SNSTROS V ON V.VSN_NMRO_SNSTRO = A.SNA_NMRO_SNSTRO
     WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND A.SNA_FCHA_SNSTRO = V_MORA
       AND A.SNA_ESTDO_SNSTRO NOT IN ('03', '04', '06')
       AND A.SNA_NMRO_SNSTRO <> NVL(P_CTX.SNA_NMRO_SNSTRO, -1)
       AND V.VSN_CNCPTO_VLOR = P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO).CNCPTO_VLOR
       AND V.VSN_CDGO_AMPRO = NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO)
       AND V.VSN_RAM_CDGO = V_RAMO;
    IF V_CUENTA > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTO_NO_REGISTRADO RN-123] rama IF V_CUENTA > 0');
      PRC_SET_ERROR(C_ERR_CONCEPTO_YA_REGISTRADO,
                    'El Concepto ya fue Registrado en otro Siniestro', 'RN-123', P_RES);
    END IF;
  END PRC_VALIDAR_CONCEPTO_NO_REGISTRADO;

  /*
   * RN-088, RN-089, RN-090, RN-091-A, RN-091-B
   * Fechas desde y hasta del concepto segun estado de cuenta S u otro (requiere PRC_VALIDAR_CONCEPTO_PRODUCTO antes).
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) / (VSN.VSN_FCHA_HSTA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_FECHAS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
    V_MORA     DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_ES_S     BOOLEAN;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    V_ES_S := NVL(V_CONCEPTO.ESTDO_CNTA, ' ') = 'S';
    IF V_CONCEPTO.VSN_FCHA_DSDE IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama IF V_CONCEPTO.VSN_FCHA_DSDE IS NOT NULL');
      IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) <> TRUNC(V_MORA) THEN
        PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) <> TRUNC(V_MORA)');
        PRC_SET_ERROR(C_ERR_FECHA_DESDE_CONCEPTO,
                      'La fecha desde no puede ser diferente a la fecha mora', 'RN-088', P_RES);
        RETURN;
      ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) > TRUNC(SYSDATE) THEN
        PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) > TRUNC(SYSDATE)');
        PRC_SET_ERROR(C_ERR_FECHA_DESDE_CONCEPTO,
                      'La fecha desde no puede ser mayor a la fecha actual', 'RN-089', P_RES);
        RETURN;
      END IF;
    END IF;
    IF V_CONCEPTO.VSN_FCHA_HSTA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama IF V_CONCEPTO.VSN_FCHA_HSTA IS NULL');
      RETURN;
    END IF;
    IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > ADD_MONTHS(TRUNC(V_MORA), V_CONCEPTO.PRDOS) - 1 THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > ADD_MONTHS(TRUNC(V_MORA), V_CONCEPTO.PRDOS) - 1');
      PRC_SET_ERROR(C_ERR_FECHA_HASTA_CONCEPTO,
                    'La fecha hasta no puede ser mayor a la mora mas los periodos', 'RN-090', P_RES);
    ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > TRUNC(SYSDATE) THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > TRUNC(SYSDATE)');
      PRC_SET_ERROR(C_ERR_FECHA_HASTA_CONCEPTO,
                    'La fecha hasta no puede ser mayor a la fecha actual', 'RN-091-A', P_RES);
    ELSIF V_CONCEPTO.VSN_FCHA_HSTA < V_CONCEPTO.VSN_FCHA_DSDE THEN
      PRC_TRZ('[PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B] rama ELSIF V_CONCEPTO.VSN_FCHA_HSTA < V_CONCEPTO.VSN_FCHA_DSDE');
      PRC_SET_ERROR(C_ERR_FECHA_HASTA_CONCEPTO,
                    'La fecha hasta no puede ser menor a la fecha desde', 'RN-091-B', P_RES);
    END IF;
  END PRC_VALIDAR_FECHAS_CONCEPTO;

  /*
   * RN-NEW-103, RN-086
   * VSN_PRDOS mayor que 0 antes de cualquier division; advierte cambio de periodos del canon en retiro.
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_PERIODOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_PERIODOS_CONCEPTO RN-NEW-103, RN-086] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0 THEN
      PRC_TRZ('[PRC_VALIDAR_PERIODOS_CONCEPTO RN-NEW-103, RN-086] rama IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0');
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'El numero de periodos debe ser mayor que cero',
                    'RN-NEW-103', P_RES);
      RETURN;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR = C_CONCEPTO_CANON AND V_CONCEPTO.PRDOS <> C_PERIODOS_DEFECTO
       AND P_CTX.CAMBIO_MORA = 'N' AND P_CTX.RETIRADA = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_PERIODOS_CONCEPTO RN-NEW-103, RN-086] rama IF V_CONCEPTO.CNCPTO_VLOR = C_CONCEPTO_CANON AND V_CONCEPTO.PRDOS <> C_PERIODOS_DEFECTO AND P_CTX.CAMBIO_MORA ...');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_CAMBIO_PERIODOS_RETIRO,
                              'No puede cambiar los periodos. El sistema ha detectado un retiro del seguro.',
                              P_CTX);
    END IF;
  END PRC_VALIDAR_PERIODOS_CONCEPTO;

  /*
   * RN-172
   * Concepto S con avisado mensual > constituido en aviso normal exige VPR_VLOR_BSE.
   * Origen: POST-UPDATE (VSN) | POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_RECUPERACION_MENSUAL_BASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                  P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_RECUPERACION_MENSUAL_BASE RN-172] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.DRV_VLOR_AVSDO > V_CONCEPTO.DRV_VLOR_CNSTTDO AND P_CTX.SNA_DSCRPCION_ESTDO IS NULL
       AND V_CONCEPTO.VLOR_BSE IS NULL AND V_CONCEPTO.TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
      PRC_TRZ('[PRC_VALIDAR_RECUPERACION_MENSUAL_BASE RN-172] rama IF V_CONCEPTO.DRV_VLOR_AVSDO > V_CONCEPTO.DRV_VLOR_CNSTTDO AND P_CTX.SNA_DSCRPCION_ESTDO IS NULL AND V_CONCEPT...');
      PRC_SET_ERROR(C_ERR_SIN_RECUPERACION_MENSUAL,
                    'No Existe el Concepto de Recuperacion Mensual para ' || V_CONCEPTO.DSCRPCION,
                    'RN-172', P_RES);
    END IF;
  END PRC_VALIDAR_RECUPERACION_MENSUAL_BASE;

  /*
   * RN-085, RN-092-A, RN-092-B, RN-171
   * Totales = mensual x periodos (concepto distinto de 01); constituido de R = avisado / periodos;
   * con aviso A solo queda el valor inicial. Los conceptos RE01 y RE02 traen su valor fijo del desfase.
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) / PRE-UPDATE (VSN) / PRE-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_TOTALES_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
    V_BASE     VLRES_PRDCTO.VPR_VLOR_BSE%TYPE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    -- Concepto digitado en la entrada: sus totales salen del valor mensual por los periodos (DA-33, D-13).
    -- El registro de contexto inicia VSN_* en 0, asi que un concepto digitado se reconoce porque trae valor mensual
    -- y ningun total. Los que carga el paquete ya traen sus totales y no se tocan.
    IF NVL(V_CONCEPTO.VSN_VLOR_AVSDO, 0) = 0 AND NVL(V_CONCEPTO.VSN_VLOR_CNSTTDO, 0) = 0
       AND (NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) <> 0 OR NVL(V_CONCEPTO.DRV_VLOR_CNSTTDO, 0) <> 0)
       AND NVL(V_CONCEPTO.PRDOS, 0) > 0 THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF NVL(V_CONCEPTO.VSN_VLOR_AVSDO, 0) = 0 AND NVL(V_CONCEPTO.VSN_VLOR_CNSTTDO, 0) = 0 AND (NVL(V_CONCEPTO.DRV_V...');
      V_CONCEPTO.VSN_VLOR_AVSDO   := NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) * V_CONCEPTO.PRDOS;
      V_CONCEPTO.VSN_VLOR_CNSTTDO := NVL(V_CONCEPTO.DRV_VLOR_CNSTTDO, 0) * V_CONCEPTO.PRDOS;
      P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO) := V_CONCEPTO;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_RECUP_CANON, C_CONCEPTO_RECUP_CUOTA) THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_RECUP_CANON, C_CONCEPTO_RECUP_CUOTA)');
      RETURN;
    END IF;
    IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0 THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0');
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'El numero de periodos debe ser mayor que cero',
                    'RN-NEW-103', P_RES);
      RETURN;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR <> C_CONCEPTO_CANON
       OR (V_CONCEPTO.EXISTE = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO) THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.CNCPTO_VLOR <> C_CONCEPTO_CANON OR (V_CONCEPTO.EXISTE = ''S'' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DS...');
      -- PENDIENTE: el total del canon 01 en aviso normal lo provee la carga (secciones 2 y 6)
      V_CONCEPTO.VSN_VLOR_AVSDO   := V_CONCEPTO.DRV_VLOR_AVSDO * V_CONCEPTO.PRDOS;
      V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.DRV_VLOR_CNSTTDO * V_CONCEPTO.PRDOS;
      -- Con aviso A el PRE-UPDATE de VSN (RN-092-B) deja el constituido igual al avisado: solo queda el valor inicial,
      -- no el constituido digitado. Aplica a los conceptos 01 y 02; los demas conservan su calculo (DA-44, D-42).
      IF V_CONCEPTO.EXISTE = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO
         AND V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
        PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.EXISTE = ''S'' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO AND V_CONCEPTO.CNCPTO_VLOR IN (...');
        V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.DRV_VLOR_AVSDO * V_CONCEPTO.PRDOS;
      END IF;
    END IF;
    IF V_CONCEPTO.TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.TPO_VLOR = C_TPO_VLOR_RECUPERACION');
      IF V_CONCEPTO.EXISTE = 'S' THEN
        PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama IF V_CONCEPTO.EXISTE = ''S''');
        V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.VSN_VLOR_AVSDO / V_CONCEPTO.PRDOS;
      ELSE
        PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama ELSE de IF V_CONCEPTO.EXISTE = ''S''');
        BEGIN
          SELECT VPR_VLOR_BSE
            INTO V_BASE
            FROM VLRES_PRDCTO
           WHERE VPR_VLOR_BSE = V_CONCEPTO.CNCPTO_VLOR;
          V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.VSN_VLOR_AVSDO / V_CONCEPTO.PRDOS;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
            NULL; -- sin concepto base no se recalcula el constituido (RN-092-A)
          WHEN TOO_MANY_ROWS THEN
            PRC_TRZ('[PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
            PRC_LOG('CAPTURA_CONCEPTO', V_CONCEPTO.CNCPTO_VLOR);
        END;
      END IF;
    END IF;
    P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO) := V_CONCEPTO;
  END PRC_CALCULAR_TOTALES_CONCEPTO;

  /*
   * RN-NEW-89
   * Acumulados de amparo, aviso y deuda desde los conceptos recibidos (sin valores previos de pantalla).
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_ACUMULADOS_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    V_INDICE   PLS_INTEGER;
    V_AVISADO  NUMBER := 0;
    V_CONSTITUIDO NUMBER := 0;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_CALCULAR_ACUMULADOS_CONCEPTOS RN-NEW-89] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      V_AVISADO     := V_AVISADO + NVL(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO, 0);
      V_CONSTITUIDO := V_CONSTITUIDO + NVL(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO, 0);
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    P_CTX.AMS_VLOR_AVSDO       := V_AVISADO;
    P_CTX.AMS_VLOR_CNSTTDO     := V_CONSTITUIDO;
    P_CTX.SNA_VLOR_AVSDO       := V_AVISADO;
    P_CTX.SNA_VLOR_CNSTTDO     := V_CONSTITUIDO;
    P_CTX.SUM_AMS_VLOR_AVSDO   := V_AVISADO;
    P_CTX.SUM_AMS_VLOR_CNSTTDO := V_CONSTITUIDO;
    P_CTX.SUM_SNA_VLOR_AVSDO   := V_AVISADO;
    P_CTX.SUM_SNA_VLOR_CNSTTDO := V_CONSTITUIDO;
  END PRC_CALCULAR_ACUMULADOS_CONCEPTOS;

  /*
   * RN-181, RN-182
   * No se borra el concepto de un siniestro objetado ni si existe en recibo de caja I, M o T.
   * Origen: KEY-DELREC (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_BORRADO_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_OBJETADO NUMBER;
    V_EXISTE   NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_BORRADO_CONCEPTO RN-181, RN-182] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_OBJETADO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = P_ENTRADA.P_FCHA_MRA
       AND SNA_ESTDO_PGO = C_ESTDO_PGO_OBJETADO;
    SELECT COUNT(1)
      INTO V_EXISTE
      FROM ESTADO_CTA_RCBOS E
     INNER JOIN PRDCTO_RCDO R ON E.EST_CDGO_CNCPTO = R.PRC_CNCPTO_RCDO
     INNER JOIN VLRES_PRDCTO P ON P.VPR_CDGO = R.PRC_CNCPTO_VLOR
     WHERE E.EST_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND E.EST_FCHA_MRA = P_ENTRADA.P_FCHA_MRA
       AND R.PRC_CNCPTO_VLOR = P_ENTRADA.P_CNCPTO_VLOR
       AND E.EST_ESTDO_RCBO IN ('I', 'M', 'T');
    IF V_OBJETADO > 0 AND V_EXISTE > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_BORRADO_CONCEPTO RN-181, RN-182] rama IF V_OBJETADO > 0 AND V_EXISTE > 0');
      PRC_SET_ERROR(C_ERR_SINIESTRO_OBJETADO,
                    'El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja..',
                    'RN-181', P_RES);
    ELSIF V_OBJETADO > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_BORRADO_CONCEPTO RN-181, RN-182] rama ELSIF V_OBJETADO > 0');
      PRC_SET_ERROR(C_ERR_SINIESTRO_OBJETADO,
                    'El siniestro se encuentra Objetado, no puede borrar el concepto.', 'RN-181', P_RES);
    ELSIF V_EXISTE > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_BORRADO_CONCEPTO RN-181, RN-182] rama ELSIF V_EXISTE > 0');
      PRC_SET_ERROR(C_ERR_CONCEPTO_EN_RECIBO,
                    'Existe un recibo de Caja o liquidacion para este concepto..', 'RN-182', P_RES);
    END IF;
  END PRC_VALIDAR_BORRADO_CONCEPTO;

  /*
   * RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045
   * No se anula con abonos del inquilino, pagos a inmobiliaria o estado de siniestro 02.
   * Origen: ANULAR_SINIESTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_PAGOS_ANULACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_VALOR  NUMBER;
    V_AGENCIA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    BEGIN
      SELECT SUM(E.EST_VLOR_AFNZDO)
        INTO V_VALOR
        FROM ESTADO_CTA_RCBOS E
       INNER JOIN VLRES_PRDCTO P ON E.EST_CDGO_CNCPTO = P.VPR_CDGO
       WHERE E.EST_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND E.EST_FCHA_MRA = P_ENTRADA.P_FCHA_MRA
         AND E.EST_ESTDO_RCBO <> 'A'
         AND P.VPR_ESTDO_CNTA IN ('S', 'R');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('PAGOS_INQUILINO', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_PAGOS_INQUILINO, 'Error consultando los pagos efectuados',
                      'RN-NEW-47', P_RES);
        RETURN;
    END;
    IF V_VALOR > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama IF V_VALOR > 0');
      PRC_SET_ERROR(C_ERR_ABONOS_INQUILINO,
                    'El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.',
                    'RN-043', P_RES);
      RETURN;
    END IF;
    BEGIN
      SELECT NVL(SUM(EST_VLOR_CIA), 0)
        INTO V_AGENCIA
        FROM V_ABRESTDCUENTASTT
       WHERE EST_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND EST_FCHA_MRA = P_ENTRADA.P_FCHA_MRA
         AND EST_CRTRIO_CNSLTA = 'S'
         AND EST_ESTADO LIKE 'PAGADO%';
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('PAGOS_INMOBILIARIA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_PAGOS_INMOBILIARIA,
                      'Error consultando los pagos a la inmobiliaria.', 'RN-NEW-48', P_RES);
        RETURN;
    END;
    IF V_AGENCIA > 0 THEN
      PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama IF V_AGENCIA > 0');
      PRC_SET_ERROR(C_ERR_PAGOS_INMOBILIARIA,
                    'Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.',
                    'RN-044', P_RES);
      RETURN;
    END IF;
    BEGIN
      SELECT SNA_ESTDO_SNSTRO
        INTO P_CTX.SNA_ESTDO_SNSTRO
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
         AND SNA_RAM_CDGO = P_ENTRADA.P_RAM_CDGO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe.', NULL, P_RES);
        RETURN;
    END;
    IF P_CTX.SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_PAGOS_EFECTUADOS THEN
      PRC_TRZ('[PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045] rama IF P_CTX.SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_PAGOS_EFECTUADOS');
      PRC_SET_ERROR(C_ERR_PAGOS_EFECTUADOS,
                    'Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.',
                    'RN-045', P_RES);
    END IF;
  END PRC_VALIDAR_PAGOS_ANULACION;

  /*
   * RN-078-A, RN-076, RN-077
   * Valor de desfase = (dias/30) x (asegurado 01 + 02); exige valor avisado basico; detecta cambio de dias.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) / (DVA.DVA_VLOR_DSFSE)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_DESFASE_MANUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_RAMO   VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
    V_ASEG   VARCHAR2(2);
    V_CANON  NUMBER;
    V_CUOTA  NUMBER;
    V_CUENTA NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    P_CTX.DVA_DIAS_DSFSE := NVL(P_ENTRADA.P_DIAS_DSFSE, P_CTX.ANT_DIAS_DSFSE);
    P_CTX.DVA_VLOR_DSFSE := NVL(P_ENTRADA.P_VLOR_DSFSE, P_CTX.ANT_VLOR_DSFSE);
    IF P_ENTRADA.P_DIAS_DSFSE IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077] rama IF P_ENTRADA.P_DIAS_DSFSE IS NOT NULL');
      V_CANON := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA, C_AMPARO_BASICO,
                                      V_RAMO, C_CONCEPTO_CANON, V_ASEG);
      V_CUOTA := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA, C_AMPARO_BASICO,
                                      V_RAMO, C_CONCEPTO_CUOTA, V_ASEG);
      IF P_ENTRADA.P_VLOR_DSFSE IS NULL THEN
        PRC_TRZ('[PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077] rama IF P_ENTRADA.P_VLOR_DSFSE IS NULL');
        P_CTX.DVA_VLOR_DSFSE := (P_CTX.DVA_DIAS_DSFSE / C_DIAS_MES_COMERCIAL)
                                * (NVL(V_CANON, 0) + NVL(V_CUOTA, 0));
      END IF;
    END IF;
    IF P_CTX.DVA_VLOR_DSFSE <> P_CTX.ANT_VLOR_DSFSE THEN
      PRC_TRZ('[PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077] rama IF P_CTX.DVA_VLOR_DSFSE <> P_CTX.ANT_VLOR_DSFSE');
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVL_CNCPTO_VLOR = C_CONCEPTO_CANON
         AND RVL_CDGO_AMPRO = C_AMPARO_BASICO
         AND RVL_RAM_CDGO = V_RAMO;
      IF V_CUENTA = 0 THEN
        PRC_TRZ('[PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077] rama IF V_CUENTA = 0');
        P_CTX.DVA_DIAS_DSFSE := P_CTX.ANT_DIAS_DSFSE;
        PRC_SET_ERROR(C_ERR_SIN_VALOR_AVISADO_BASICO,
                      'El Siniestro No Tiene el Valor Avisado para el Amparo Basico', 'RN-078-A', P_RES);
        RETURN;
      END IF;
    END IF;
    P_CTX.CAMBIO_DIAS_DSFSE := CASE WHEN P_CTX.DVA_DIAS_DSFSE <> P_CTX.ANT_DIAS_DSFSE THEN 'S' ELSE 'N' END;
    P_CTX.DESFASE_ACTIVO    := CASE WHEN P_CTX.DVA_DIAS_DSFSE <> 0 OR P_CTX.DVA_VLOR_DSFSE <> 0
                                    THEN 'S' ELSE 'N' END;
  END PRC_VALIDAR_DESFASE_MANUAL;

  /*
   * RN-NEW-84
   * Ajusta acumulados de avisado: suma el desfase; si cambio, resta el previo (valor contra valor, DA-09).
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_ACUMULADOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_AJUSTE NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_CALCULAR_ACUMULADOS_DESFASE RN-NEW-84] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.ANT_DIAS_DSFSE = 0 THEN
      PRC_TRZ('[PRC_CALCULAR_ACUMULADOS_DESFASE RN-NEW-84] rama IF P_CTX.ANT_DIAS_DSFSE = 0');
      V_AJUSTE := P_CTX.DVA_VLOR_DSFSE;
    ELSIF P_CTX.ANT_VLOR_DSFSE <> P_CTX.DVA_VLOR_DSFSE THEN
      PRC_TRZ('[PRC_CALCULAR_ACUMULADOS_DESFASE RN-NEW-84] rama ELSIF P_CTX.ANT_VLOR_DSFSE <> P_CTX.DVA_VLOR_DSFSE');
      V_AJUSTE := P_CTX.DVA_VLOR_DSFSE
                  - ((P_CTX.ANT_DIAS_DSFSE / C_DIAS_MES_COMERCIAL) * P_CTX.ANT_VLOR_DSFSE);
    ELSE
      PRC_TRZ('[PRC_CALCULAR_ACUMULADOS_DESFASE RN-NEW-84] rama ELSE de IF P_CTX.ANT_DIAS_DSFSE = 0');
      RETURN;
    END IF;
    P_CTX.AMS_VLOR_AVSDO     := NVL(P_CTX.AMS_VLOR_AVSDO, 0) + V_AJUSTE;
    P_CTX.SNA_VLOR_AVSDO     := NVL(P_CTX.SNA_VLOR_AVSDO, 0) + V_AJUSTE;
    P_CTX.SUM_SNA_VLOR_AVSDO := NVL(P_CTX.SUM_SNA_VLOR_AVSDO, 0) + V_AJUSTE;
  END PRC_CALCULAR_ACUMULADOS_DESFASE;

  /*
   * RN-146, RN-140, RN-141
   * Fecha de aviso del aviso igual a la recibida; en poliza SIMON el dia de mora coincide con el de vigencia inicial.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_COHERENCIA_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_MORA  DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_DESDE DATE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.MODO IN ('A', 'M') AND P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL
       AND TRUNC(P_CTX.SNA_FCHA_AVSO) <> TRUNC(P_ENTRADA.P_FCHA_AVISO) THEN
      PRC_TRZ('[PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141] rama IF P_CTX.MODO IN (''A'', ''M'') AND P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL AND TRU...');
      PRC_SET_ERROR(C_ERR_FECHA_AVISO_DIFERENTE,
                    'La fecha de aviso siniestro es diferente a la fecha de aviso', 'RN-146', P_RES);
      RETURN;
    END IF;
    IF P_CTX.POLIZA_SIMON IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141] rama IF P_CTX.POLIZA_SIMON IS NULL');
      RETURN;
    END IF;
    BEGIN
      SELECT POL_FCHA_DSDE_INCIAL
        INTO V_DESDE
        FROM PLZAS
       WHERE POL_NMRO_PLZA = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA);
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        PRC_TRZ('[PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141] rama EXCEPTION WHEN NO_DATA_FOUND OR TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('CONSULTA_POLIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la Poliza', 'RN-141', P_RES);
        RETURN;
    END;
    IF TO_CHAR(V_MORA, 'DD') <> TO_CHAR(V_DESDE, 'DD') THEN
      PRC_TRZ('[PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141] rama IF TO_CHAR(V_MORA, ''DD'') <> TO_CHAR(V_DESDE, ''DD'')');
      PRC_SET_ERROR(C_ERR_DIA_MORA_DIFERENTE_VIGENCIA,
                    'El dia de la fecha mora es diferente al dia de la fecha de vigencia de la poliza. '
                    || TO_CHAR(V_DESDE, 'DD/MM/YYYY') || '  Verifique y cambie la fecha mora',
                    'RN-140', P_RES);
    END IF;
  END PRC_VALIDAR_COHERENCIA_FECHAS;

  /*
   * RN-147
   * Mantis 68851: con conceptos S, VLDO = N y poliza individual, MIN(LQT_FCHA_DSDE) igual a la mora.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_FECHA_DESDE_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
    V_MORA   DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_CUENTA NUMBER := 0;
    V_INDICE PLS_INTEGER;
    V_DESDE  DATE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.VLDO <> 'N'
       OR NVL(P_CTX.TIPO_POLIZA, ' ') <> C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.VLDO <> ''N'' OR NVL(P_CTX.TIPO_POLIZA, '' '') <> C_TPO_POLIZA_INDIVIDUAL');
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF NVL(P_CTX.CONCEPTOS(V_INDICE).ESTDO_CNTA, ' ') = 'S' THEN
        PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147] rama IF NVL(P_CTX.CONCEPTOS(V_INDICE).ESTDO_CNTA, '' '') = ''S''');
        V_CUENTA := V_CUENTA + 1;
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    IF V_CUENTA = 0 AND P_CTX.SNA_NMRO_SNSTRO IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147] rama IF V_CUENTA = 0 AND P_CTX.SNA_NMRO_SNSTRO IS NOT NULL');
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM VLRES_SNSTROS V
       INNER JOIN VLRES_PRDCTO P ON V.VSN_CNCPTO_VLOR = P.VPR_CDGO
       WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND P.VPR_ESTDO_CNTA = 'S';
    END IF;
    IF V_CUENTA = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147] rama IF V_CUENTA = 0');
      RETURN;
    END IF;
    SELECT MIN(LQT_FCHA_DSDE)
      INTO V_DESDE
      FROM LQDCNES_DTLLE
     WHERE LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND LQT_FCHA_MRA = V_MORA;
    IF V_DESDE <> V_MORA THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147] rama IF V_DESDE <> V_MORA');
      PRC_SET_ERROR(C_ERR_FECHA_DESDE_LIQUIDACION,
                    'La fecha desde de la liquidacion es : ' || TO_CHAR(V_DESDE, 'DD/MM/YYYY')
                    || ' y es diferente a la fecha de mora..Si cambio la fecha de mora de enter para confirmarla',
                    'RN-147', P_RES);
    END IF;
  END PRC_VALIDAR_FECHA_DESDE_LIQUIDACION;

  /*
   * RN-037-A, RN-037-B
   * SNA_MARCA_POLIZA y SNA_MARCA_OPERA_SNSTRO con FUN_TIENE_FECHA_SINIDES y mas de 6 meses redondeados.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
    V_AVISO DATE := NVL(P_CTX.FCHA_AVISO, P_ENTRADA.P_FCHA_AVISO);
    V_FECHA DATE;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' THEN
      PRC_TRZ('[PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A''');
      RETURN;
    END IF;
    P_CTX.SNA_MARCA_POLIZA      := P_CTX.MARCA_POLIZA;
    P_CTX.SNA_MARCA_OPERA_SNSTRO := 'N';
    IF P_CTX.SNA_MARCA_POLIZA = C_MARCA_DESEMPLEO AND P_CTX.PRDO_CARENCIA = 'SI' THEN
      PRC_TRZ('[PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B] rama IF P_CTX.SNA_MARCA_POLIZA = C_MARCA_DESEMPLEO AND P_CTX.PRDO_CARENCIA = ''SI''');
      PRC_TRZ('[PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B] ANTES   PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES');
      V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_ENTRADA.P_NMRO_SLCTUD);
      PRC_TRZ('[PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B] DESPUES PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES' || ' fecha=' || TO_CHAR(V_FECHA, 'YYYY-MM-DD'));
      IF V_FECHA IS NULL
         OR ROUND(MONTHS_BETWEEN(V_AVISO, V_FECHA), 0) > C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO THEN
        PRC_TRZ('[PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B] rama IF V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(V_AVISO, V_FECHA), 0) > C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO');
        P_CTX.SNA_MARCA_OPERA_SNSTRO := 'S';
      END IF;
    END IF;
  END PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO;

  /*
   * RN-036
   * SNA_DSCRPCION_ESTDO = A si VLOR1 y VLOR2 de un concepto 01 o 02 son no nulos, distintos y distintos de cero.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_MARCAR_AVISO_AUMENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_INDICE PLS_INTEGER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_MARCAR_AVISO_AUMENTO RN-036] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' THEN
      PRC_TRZ('[PRC_MARCAR_AVISO_AUMENTO RN-036] rama IF P_CTX.MODO = ''A''');
      P_CTX.SNA_DSCRPCION_ESTDO := NULL;
      V_INDICE := P_CTX.CONCEPTOS.FIRST;
      WHILE V_INDICE IS NOT NULL LOOP
        IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 IS NOT NULL AND P_CTX.CONCEPTOS(V_INDICE).VLOR2 IS NOT NULL
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 <> P_CTX.CONCEPTOS(V_INDICE).VLOR2
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 <> 0 AND P_CTX.CONCEPTOS(V_INDICE).VLOR2 <> 0 THEN
          PRC_TRZ('[PRC_MARCAR_AVISO_AUMENTO RN-036] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) AND P_CTX.CONCEPTOS(V_INDICE)...');
          P_CTX.SNA_DSCRPCION_ESTDO := C_DSCRPCION_AUMENTO;
        END IF;
        V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
      END LOOP;
    END IF;
    P_CTX.AVISO_AUMENTO := CASE WHEN P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN 'S' ELSE 'N' END;
  END PRC_MARCAR_AVISO_AUMENTO;

  /*
   * RN-NEW-104
   * El siniestro debe quedar con al menos un concepto (DA-07): al borrar cuenta los que restan en VLRES_SNSTROS;
   * al registrar suma los recibidos y los guardados.
   * Origen: VALIDAR_DEUDA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_GUARDADOS NUMBER := 0;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTOS_MINIMOS RN-NEW-104] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.SNA_NMRO_SNSTRO IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTOS_MINIMOS RN-NEW-104] rama IF P_CTX.SNA_NMRO_SNSTRO IS NOT NULL');
      SELECT COUNT(1)
        INTO V_GUARDADOS
        FROM VLRES_SNSTROS
       WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND NOT (VSN_CNCPTO_VLOR = NVL(P_CTX.CONCEPTO_BORRADO, ' ')
                  AND VSN_CDGO_AMPRO = NVL(P_CTX.AMS_CDGO_AMPRO, ' '));
    END IF;
    P_CTX.CONCEPTOS_RESTANTES := V_GUARDADOS
                                 + CASE WHEN P_CTX.CONCEPTO_BORRADO IS NULL THEN P_CTX.CONCEPTOS.COUNT ELSE 0 END;
    IF P_CTX.CONCEPTOS_RESTANTES = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_CONCEPTOS_MINIMOS RN-NEW-104] rama IF P_CTX.CONCEPTOS_RESTANTES = 0');
      PRC_SET_ERROR(C_ERR_SIN_CONCEPTOS,
                    'No puede borrar todos los conceptos del siniestro. Verifique', 'RN-NEW-104', P_RES);
    END IF;
  END PRC_VALIDAR_CONCEPTOS_MINIMOS;

  /*
   * RN-033, RN-204
   * Numero de siniestro por ramo con F_NMRCION_SNSTROS si el aviso no lo tiene.
   * Origen: ACT_CONSEC
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
    V_RAMO VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.SNA_NMRO_SNSTRO IS NOT NULL THEN
      PRC_TRZ('[PRC_ASIGNAR_CONSECUTIVO RN-033, RN-204] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.SNA_NMRO_SNSTRO IS NOT NULL');
      RETURN;
    END IF;
    BEGIN
      P_CTX.SNA_NMRO_SNSTRO := F_NMRCION_SNSTROS(V_RAMO);
      P_CTX.SNA_RAM_CDGO    := V_RAMO;
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_ASIGNAR_CONSECUTIVO RN-033, RN-204] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('CONSECUTIVO', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSECUTIVO_SINIESTRO, 'Error en el consecutivo del siniestro..',
                      'RN-033', P_RES);
    END;
  END PRC_ASIGNAR_CONSECUTIVO;

  /*
   * RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45
   * Defaults del aviso nuevo: estados 01 y 00, tipo de cobranza C, herencia de solicitud, mora y poliza; cobrador NULL.
   * En modificacion solo toma el salvamento o recobro informado. Pagado y gastos en cero los fija la persistencia.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_PREPARAR_DATOS_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_AVISO RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.MODO = 'M' AND P_ENTRADA.P_VLOR_SLVMNTO_RCBRO IS NOT NULL THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_AVISO RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45] rama IF P_CTX.MODO = ''M'' AND P_ENTRADA.P_VLOR_SLVMNTO_RCBRO IS NOT NULL');
      P_CTX.SNA_VLOR_SLVMNTO_RCBRO := P_ENTRADA.P_VLOR_SLVMNTO_RCBRO;
    END IF;
    IF P_CTX.MODO <> 'A' THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_AVISO RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45] rama IF P_CTX.MODO <> ''A''');
      RETURN;
    END IF;
    P_CTX.SNA_ESTDO_SNSTRO       := C_ESTDO_SNSTRO_INICIAL;
    P_CTX.SNA_ESTDO_PGO          := C_ESTDO_PGO_INICIAL;
    P_CTX.SNA_TPO_CBRNZA         := C_TPO_CBRNZA_INICIAL;
    P_CTX.SNA_VLOR_SLVMNTO_RCBRO := NVL(P_ENTRADA.P_VLOR_SLVMNTO_RCBRO, 0);
    P_CTX.SNA_FCHA_AVSO          := NVL(P_CTX.FCHA_AVISO, P_ENTRADA.P_FCHA_AVISO);
    P_CTX.SNA_POLIZA_SIMON       := P_CTX.POLIZA_SIMON;
    P_CTX.SNA_CBRDOR             := NULL;
    IF P_CTX.NMRO_PLZA IS NOT NULL THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_AVISO RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45] rama IF P_CTX.NMRO_PLZA IS NOT NULL');
      P_CTX.SNA_NMRO_PLZA := P_CTX.NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := P_CTX.CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := P_CTX.RAM_CDGO;
    END IF;
  END PRC_PREPARAR_DATOS_AVISO;

  /*
   * RN-NEW-43, RN-NEW-44
   * Certificado con BUSCAR_CERTIFICADO (alta); usuario de entrada y SYSDATE; ultimo pago NULL.
   * Origen: PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_PREPARAR_AUDITORIA_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_CERTIFICADO NUMBER;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_PREPARAR_AUDITORIA_AVISO RN-NEW-43, RN-NEW-44] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' THEN
      PRC_TRZ('[PRC_PREPARAR_AUDITORIA_AVISO RN-NEW-43, RN-NEW-44] rama IF P_CTX.MODO = ''A''');
      PRC_TRZ('[PRC_PREPARAR_AUDITORIA_AVISO RN-NEW-43, RN-NEW-44] ANTES   BUSCAR_CERTIFICADO');
      BUSCAR_CERTIFICADO(NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA),
                         TO_NUMBER(NVL(P_CTX.SNA_CLSE_PLZA, P_CTX.CLSE_PLZA)),
                         TO_NUMBER(NVL(P_CTX.SNA_RAM_CDGO, P_CTX.RAM_CDGO)), V_CERTIFICADO);
      PRC_TRZ('[PRC_PREPARAR_AUDITORIA_AVISO RN-NEW-43, RN-NEW-44] DESPUES BUSCAR_CERTIFICADO');
      PRC_LOG('CERTIFICADO', V_CERTIFICADO);
      P_CTX.SNA_NMRO_CRTFCDO := V_CERTIFICADO;
      P_CTX.SNA_FCHA_ULTMO_PGO := NULL;
    END IF;
    P_CTX.SNA_USRIO         := P_ENTRADA.P_USUARIO;
    P_CTX.SNA_FCHA_MDFCCION := SYSDATE;
  END PRC_PREPARAR_AUDITORIA_AVISO;

  /*
   * RN-269-A, RN-269-B
   * Defaults de la deuda nueva: estado 01, desocupacion NULL (DA-03), reportado N; usuario de entrada y SYSDATE.
   * La fecha de modificacion se guarda en DVA_FCHA_CRCION del contexto.
   * Origen: PRE-INSERT (DVA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_PREPARAR_DATOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'A' THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_DEUDA RN-269-A, RN-269-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''A''');
      RETURN;
    END IF;
    P_CTX.DVA_ESTDO       := C_ESTDO_DEUDA_VIGENTE;
    P_CTX.FCHA_DSCPCION   := NULL;
    P_CTX.DVA_REPORTADO   := 'N';
    P_CTX.DVA_USRIO       := P_ENTRADA.P_USUARIO;
    P_CTX.DVA_FCHA_CRCION := SYSDATE;
  END PRC_PREPARAR_DATOS_DEUDA;

  /*
   * RN-100, RN-101, RN-102-A, RN-102-B
   * El amparo nuevo hereda la causa del aviso; pagado 0 y estado 02; auditoria con usuario de entrada.
   * La clave del aviso la toma la persistencia de SNA_*.
   * Origen: PRE-INSERT (AMS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_PREPARAR_DATOS_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.AMS_EXISTE = 'S' THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_AMPARO RN-100, RN-101, RN-102-A, RN-102-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.AMS_EXISTE = ''S''');
      RETURN;
    END IF;
    P_CTX.AMS_CAUSA_SNSTRO := NVL(P_CTX.AMS_CAUSA_SNSTRO, P_CTX.SNA_CAUSA_SNSTRO);
    P_CTX.AMS_VLOR_PGDO    := 0;
    P_CTX.AMS_ESTDO        := C_ESTDO_AMPARO_INICIAL;
    P_CTX.AMS_USRIO        := P_ENTRADA.P_USUARIO;
    P_CTX.AMS_FCHA_CRCION  := SYSDATE;
  END PRC_PREPARAR_DATOS_AMPARO;

  /*
   * RN-NEW-92
   * Datos del concepto guardado: marca EXISTE y toma los valores previos de VLRES_SNSTROS; CAMBIO_AVSDO = S si
   * el total avisado calculado cambia. Los defaults liquidacion C_LQDCION_VALOR, estado C_ESTDO_VALOR_INICIAL,
   * fecha de reporte = SNA_FCHA_AVSO y usuario de entrada los aplica la persistencia (T_CONCEPTO_CTX no los guarda).
   * Origen: PRE-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)
       OR P_CTX.SNA_NMRO_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) OR P_CTX.SNA_NMRO_SNSTRO ...');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    BEGIN
      SELECT VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_PRDOS
        INTO V_CONCEPTO.VLOR_AVSDO_PREVIO, V_CONCEPTO.VLOR_CNSTTDO_PREVIO, V_CONCEPTO.PRDOS_PREVIO
        FROM VLRES_SNSTROS
       WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VSN_RAM_CDGO = NVL(P_CTX.SNA_RAM_CDGO, C_CNF_RAMO)
         AND VSN_CDGO_AMPRO = NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO)
         AND VSN_CNCPTO_VLOR = V_CONCEPTO.CNCPTO_VLOR;
      V_CONCEPTO.EXISTE := 'S';
      V_CONCEPTO.CAMBIO_AVSDO := CASE WHEN NVL(V_CONCEPTO.VSN_VLOR_AVSDO, 0) <> V_CONCEPTO.VLOR_AVSDO_PREVIO
                                      THEN 'S' ELSE 'N' END;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_CONCEPTO.EXISTE       := 'N';
        V_CONCEPTO.CAMBIO_AVSDO := 'N';
    END;
    P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO) := V_CONCEPTO;
  END PRC_PREPARAR_DATOS_CONCEPTO;

  /*
   * RN-NEW-57, RN-NEW-54
   * NRO_SOL: solicitud del arrendatario titular en ARRNDTRIOS con estado A o V segun principal; el error es bloqueante.
   * Origen: NRO_SOL
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                       P_RES IN OUT T_RESULTADO) IS
    V_PRINCIPAL NUMBER;
  BEGIN
    P_CTX.NMRO_SLCTUD_ARR := NULL;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.PRS_NMRO_IDNTFCCION IS NULL THEN
      PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.PRS_NMRO_IDNTFCCION IS NULL');
      RETURN;
    END IF;
    BEGIN
      BEGIN
        SELECT ARR_SES_NMRO
          INTO V_PRINCIPAL
          FROM ARRNDTRIOS
         WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          PRC_LOG('NRO_SOL', 'sin arrendatario principal');
      END;
      IF V_PRINCIPAL <> P_ENTRADA.P_NMRO_SLCTUD THEN
        PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama IF V_PRINCIPAL <> P_ENTRADA.P_NMRO_SLCTUD');
        SELECT ARR_NMRO_SLCTUD
          INTO P_CTX.NMRO_SLCTUD_ARR
          FROM ARRNDTRIOS
         WHERE ARR_NMRO_IDNTFCCION = P_CTX.PRS_NMRO_IDNTFCCION
           AND ARR_TPO_IDNTFCCION = P_CTX.PRS_TPO_IDNTFCCION
           AND ARR_SES_NMRO = V_PRINCIPAL
           AND ARR_ESTDO = 'A';
      ELSE
        PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama ELSE de IF V_PRINCIPAL <> P_ENTRADA.P_NMRO_SLCTUD');
        SELECT ARR_NMRO_SLCTUD
          INTO P_CTX.NMRO_SLCTUD_ARR
          FROM ARRNDTRIOS
         WHERE ARR_NMRO_IDNTFCCION = P_CTX.PRS_NMRO_IDNTFCCION
           AND ARR_TPO_IDNTFCCION = P_CTX.PRS_TPO_IDNTFCCION
           AND ARR_SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
           AND ARR_ESTDO = 'V';
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.NMRO_SLCTUD_ARR := NULL;
        PRC_LOG('NRO_SOL', 'sin arrendatario');
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('NRO_SOL', SQLCODE);
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_ARRENDATARIOS,
                      'Error consultando el ultimo numero radicado', 'RN-NEW-54', P_RES);
    END;
  END PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO;

  /*
   * Arma PKG_LQDCN_SNSTROS.T_ENTRADA en G_ENTRADA_LIQUIDACION: datos del aviso y banderas siempre; concepto,
   * avisado mensual, avisado previo y periodos solo si hay concepto en curso. Se limpia al empezar para que una
   * llamada sin concepto (validar cuota) no herede datos de la anterior (DA-30, D-9).
   * Origen: convencion de invocacion a liquidacion (DA-01)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_VACIA    PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_CONCEPTO T_CONCEPTO_CTX;
  BEGIN
    G_ENTRADA_LIQUIDACION := V_VACIA;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ARMAR_ENTRADA_LIQUIDACION] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    G_ENTRADA_LIQUIDACION.P_USUARIO      := P_ENTRADA.P_USUARIO;
    G_ENTRADA_LIQUIDACION.P_NMRO_SLCTUD  := P_ENTRADA.P_NMRO_SLCTUD;
    G_ENTRADA_LIQUIDACION.P_NMRO_SNSTRO  := P_CTX.SNA_NMRO_SNSTRO;
    G_ENTRADA_LIQUIDACION.P_RAM_CDGO     := NVL(P_CTX.SNA_RAM_CDGO, C_CNF_RAMO);
    G_ENTRADA_LIQUIDACION.P_FCHA_MRA     := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    G_ENTRADA_LIQUIDACION.P_CDGO_AMPRO   := NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO);
    G_ENTRADA_LIQUIDACION.P_GENERA       := NVL(P_CTX.GENERA, 'N');
    G_ENTRADA_LIQUIDACION.P_ADICIONALES  := NVL(P_CTX.ADICIONALES, 'N');
    -- RETIRADA 'R' es el retiro con recuperacion: para liquidacion tambien es retiro (GLOBAL.RETIRO = 'S')
    G_ENTRADA_LIQUIDACION.P_RETIRO       := CASE WHEN P_CTX.RETIRADA IN ('S', 'R') THEN 'S' ELSE 'N' END;
    G_ENTRADA_LIQUIDACION.P_CAMBIO_FECHA := NVL(P_CTX.CAMBIO_MORA, 'N');
    G_ENTRADA_LIQUIDACION.P_VLDO         := NVL(P_CTX.VLDO, 'N');
    IF NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_ARMAR_ENTRADA_LIQUIDACION] rama IF NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      -- Borrado de concepto: el concepto viene en CONCEPTO_BORRADO, no en la lista (DA-32, D-12)
      G_ENTRADA_LIQUIDACION.P_CNCPTO_VLOR := P_CTX.CONCEPTO_BORRADO;
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    G_ENTRADA_LIQUIDACION.P_CNCPTO_VLOR       := V_CONCEPTO.CNCPTO_VLOR;
    G_ENTRADA_LIQUIDACION.P_VLOR_AVSDO        := V_CONCEPTO.DRV_VLOR_AVSDO;
    G_ENTRADA_LIQUIDACION.P_VLOR_AVSDO_PREVIO := V_CONCEPTO.VLOR_AVSDO_PREVIO;
    G_ENTRADA_LIQUIDACION.P_FCHA_DSDE1        := V_CONCEPTO.FCHA_DSDE1;
    G_ENTRADA_LIQUIDACION.P_FCHA_HSTA1        := V_CONCEPTO.FCHA_HSTA1;
    G_ENTRADA_LIQUIDACION.P_VLOR1             := V_CONCEPTO.VLOR1;
    G_ENTRADA_LIQUIDACION.P_DIAS1             := V_CONCEPTO.DIAS1;
    -- Liquidacion toma un periodo con algun dato como informado y lo exige completo: el periodo 2 sin fecha desde
    -- (la carga del vigente lo deja con dias y valor en cero) no se envia (DA-39, D-23).
    IF V_CONCEPTO.FCHA_DSDE2 IS NOT NULL THEN
      PRC_TRZ('[PRC_ARMAR_ENTRADA_LIQUIDACION] rama IF V_CONCEPTO.FCHA_DSDE2 IS NOT NULL');
      G_ENTRADA_LIQUIDACION.P_FCHA_DSDE2      := V_CONCEPTO.FCHA_DSDE2;
      G_ENTRADA_LIQUIDACION.P_FCHA_HSTA2      := V_CONCEPTO.FCHA_HSTA2;
      G_ENTRADA_LIQUIDACION.P_VLOR2           := V_CONCEPTO.VLOR2;
      G_ENTRADA_LIQUIDACION.P_DIAS2           := V_CONCEPTO.DIAS2;
    END IF;
  END PRC_ARMAR_ENTRADA_LIQUIDACION;

  /*
   * DA-19
   * Si el concepto existe con avisado distinto, invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO (solo lectura)
   * y rechaza si rechaza. Aplica solo en modificacion y no al cambio de seguro por aumento de los conceptos 01 y 02.
   * Origen: convencion de invocacion a liquidacion (DA-19)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                    P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO   T_CONCEPTO_CTX;
    V_RES_LIQ    PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> 'M'
       OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO) THEN
      PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR P_CTX.MODO <> ''M'' OR NOT P_CTX.CONCEPTOS.EXISTS(P_CTX.IDX_CONCEPTO)');
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.EXISTE <> 'S' OR V_CONCEPTO.CAMBIO_AVSDO <> 'S'
       OR (P_CTX.AVISO_AUMENTO = 'S' AND V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)) THEN
      PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] rama IF V_CONCEPTO.EXISTE <> ''S'' OR V_CONCEPTO.CAMBIO_AVSDO <> ''S'' OR (P_CTX.AVISO_AUMENTO = ''S'' AND V_CONCEPTO.CNC...');
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ARMAR_ENTRADA_LIQUIDACION');
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ARMAR_ENTRADA_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] ANTES   PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO');
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(G_ENTRADA_LIQUIDACION, V_RES_LIQ);
    PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] DESPUES PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO');
    IF V_RES_LIQ.CODIGO <> 0 THEN
      PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] rama IF V_RES_LIQ.CODIGO <> 0');
      PRC_LOG('EDICION_CONCEPTO', V_RES_LIQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, V_RES_LIQ.MENSAJE, V_RES_LIQ.REGLA, P_RES);
    END IF;
  END PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO;

  /*
   * RN-160, RN-161
   * Vencimiento del limite de cobertura (HIST_LIMITES_COB_INDEM tipo C, ultimo); error o ausencia dejan NULL.
   * Origen: KEY-COMMIT (tramo limites de cobertura)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_VENCIMIENTO_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    P_CTX.FCHA_VNCMNTO_LIMITE := NULL;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_CALCULAR_VENCIMIENTO_LIMITE RN-160, RN-161] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    BEGIN
      SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD, HL.HST_NMRO_PLZA, C_CNF_CLASE_POLIZA,
                                                C_CNF_RAMO, C_AMPARO_BASICO), HL.HST_LIMITE_MESES))
        INTO P_CTX.FCHA_VNCMNTO_LIMITE
        FROM HIST_LIMITES_COB_INDEM HL
       WHERE HL.HST_TIPO_LIMITE = 'C'
         AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT)
                                  FROM HIST_LIMITES_COB_INDEM HL1
                                 WHERE HL1.HST_TIPO_LIMITE = 'C'
                                   AND NVL(HL1.HST_LIMITE_MESES, 0) <> 0
                                   AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD
                                   AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA
                                   AND HL1.HST_SOLICITUD = P_ENTRADA.P_NMRO_SLCTUD);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CALCULAR_VENCIMIENTO_LIMITE RN-160, RN-161] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.FCHA_VNCMNTO_LIMITE := NULL;
        PRC_LOG('LIMITE_COBERTURA', SQLCODE);
    END;
  END PRC_CALCULAR_VENCIMIENTO_LIMITE;

  /*
   * RN-NEW-101
   * VALIDA_SEGURO_INDEMNIZA: SUM(AMN_VLOR) contra RVL_VLOR para canon y cuota; decide si hay ajuste.
   * Origen: VALIDA_SEGURO_INDEMNIZA / KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_MORA          DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_SEGURO_CANON  NUMBER;
    V_SINIES_CANON  NUMBER;
    V_SEGURO_CUOTA  NUMBER;
    V_SINIES_CUOTA  NUMBER;
  BEGIN
    P_CTX.HAY_AJUSTE_CANON := 'N';
    P_CTX.HAY_AJUSTE_CUOTA := 'N';
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    BEGIN
      BEGIN
        SELECT SUM(M.AMN_VLOR), R.RVL_VLOR
          INTO V_SINIES_CANON, V_SEGURO_CANON
          FROM AVSOS_SNSTROS A
         INNER JOIN AMNTOS_SNSTROS M ON A.SNA_NMRO_SNSTRO = M.AMN_NMRO_SNSTRO
         INNER JOIN RSGOS_VGNTES_AVLOR R ON R.RVL_NMRO_ITEM = A.SNA_NMRO_ITEM
                                        AND M.AMN_CNCPTO = R.RVL_CNCPTO_VLOR
         WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
           AND A.SNA_FCHA_SNSTRO = V_MORA
           AND R.RVL_CNCPTO_VLOR = C_CONCEPTO_CANON
         GROUP BY R.RVL_VLOR;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          V_SEGURO_CANON := 0;
          V_SINIES_CANON := 0;
      END;
      BEGIN
        SELECT SUM(M.AMN_VLOR), R.RVL_VLOR
          INTO V_SINIES_CUOTA, V_SEGURO_CUOTA
          FROM AVSOS_SNSTROS A
         INNER JOIN AMNTOS_SNSTROS M ON A.SNA_NMRO_SNSTRO = M.AMN_NMRO_SNSTRO
         INNER JOIN RSGOS_VGNTES_AVLOR R ON R.RVL_NMRO_ITEM = A.SNA_NMRO_ITEM
                                        AND M.AMN_CNCPTO = R.RVL_CNCPTO_VLOR
         WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
           AND A.SNA_FCHA_SNSTRO = V_MORA
           AND R.RVL_CNCPTO_VLOR = C_CONCEPTO_CUOTA
         GROUP BY R.RVL_VLOR;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          V_SEGURO_CUOTA := 0;
          V_SINIES_CUOTA := 0;
      END;
    EXCEPTION
      WHEN TOO_MANY_ROWS THEN
        PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('SEGURO_INDEMNIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO,
                      'Error consultando los valores del seguro e indemnizaciones.', 'RN-NEW-101', P_RES);
        RETURN;
    END;
    IF V_SINIES_CANON > 0 AND V_SEGURO_CANON > 0 AND V_SINIES_CANON <> V_SEGURO_CANON THEN
      PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama IF V_SINIES_CANON > 0 AND V_SEGURO_CANON > 0 AND V_SINIES_CANON <> V_SEGURO_CANON');
      P_CTX.AJUSTE_CANON_DIF := V_SEGURO_CANON - V_SINIES_CANON;
      P_CTX.HAY_AJUSTE_CANON := 'S';
    END IF;
    IF V_SINIES_CUOTA > 0 AND V_SINIES_CUOTA <> V_SEGURO_CUOTA THEN
      PRC_TRZ('[PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101] rama IF V_SINIES_CUOTA > 0 AND V_SINIES_CUOTA <> V_SEGURO_CUOTA');
      P_CTX.AJUSTE_CUOTA_DIF := V_SEGURO_CUOTA - V_SINIES_CUOTA;
      P_CTX.HAY_AJUSTE_CUOTA := 'S';
    END IF;
  END PRC_CALCULAR_AJUSTE_CANON_CUOTA;

  /*
   * RN-NEW-97, RN-NEW-98
   * Valor de deuda por concepto y reparto secuencial de lo pagado afianzado previo (orden tipo desc, concepto).
   * Origen: FU_ACTUALIZA_DEUDA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_DEUDA_POR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    TYPE T_INDICES IS TABLE OF PLS_INTEGER INDEX BY PLS_INTEGER;
    V_ORDEN   T_INDICES;
    V_INDICE  PLS_INTEGER;
    V_POS     PLS_INTEGER;
    V_TOTAL   NUMBER;
    V_VALOR   NUMBER;
    V_AMPARO  VARCHAR2(2) := NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO);
    V_MORA    DATE := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
    V_PREVIO  PLS_INTEGER;
    V_TPO_A   VARCHAR2(1);
    V_TPO_B   VARCHAR2(1);
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    SELECT NVL(SUM(VLD_VLOR_PGDO_AFNZDO), 0)
      INTO V_TOTAL
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND VLD_FCHA_MRA = V_MORA;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      V_POS := V_ORDEN.COUNT + 1;
      LOOP
        EXIT WHEN V_POS <= 1;
        V_PREVIO := V_ORDEN(V_POS - 1);
        V_TPO_A  := NVL(P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR, ' ');
        V_TPO_B  := NVL(P_CTX.CONCEPTOS(V_PREVIO).TPO_VLOR, ' ');
        EXIT WHEN NOT (V_TPO_A > V_TPO_B
                       OR (V_TPO_A = V_TPO_B
                           AND P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR < P_CTX.CONCEPTOS(V_PREVIO).CNCPTO_VLOR));
        V_ORDEN(V_POS) := V_PREVIO;
        V_POS := V_POS - 1;
      END LOOP;
      V_ORDEN(V_POS) := V_INDICE;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    FOR V_I IN 1 .. V_ORDEN.COUNT LOOP
      V_INDICE := V_ORDEN(V_I);
      IF NVL(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO, 0) <> 0 THEN
        PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama IF NVL(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO, 0) <> 0');
        IF V_AMPARO <> C_AMPARO_BASICO THEN
          PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama IF V_AMPARO <> C_AMPARO_BASICO');
          V_VALOR := LEAST(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO, P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO);
        ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
          PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION');
          V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
        ELSE
          PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama ELSE de IF V_AMPARO <> C_AMPARO_BASICO');
          V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO;
        END IF;
      ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION');
        V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      ELSE
        PRC_TRZ('[PRC_CALCULAR_DEUDA_POR_CONCEPTO RN-NEW-97, RN-NEW-98] rama ELSE de IF NVL(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO, 0) <> 0');
        V_VALOR := 0;
      END IF;
      P_CTX.CONCEPTOS(V_INDICE).VLOR_DEUDA := V_VALOR;
      P_CTX.CONCEPTOS(V_INDICE).VLOR_PGDO_AFIANZADO := CASE WHEN V_TOTAL > 0 THEN LEAST(V_TOTAL, V_VALOR) ELSE 0 END;
      V_TOTAL := V_TOTAL - P_CTX.CONCEPTOS(V_INDICE).VLOR_PGDO_AFIANZADO;
    END LOOP;
  END PRC_CALCULAR_DEUDA_POR_CONCEPTO;

  /*
   * RN-164, RN-165, RN-166
   * Solo polizas tipo C; reserva = suma de asegurado de conceptos 01 y 02; la persistencia la registra si es distinta de cero.
   * Origen: KEY-COMMIT (tramo reservas MABO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
    V_INDICE PLS_INTEGER;
  BEGIN
    P_CTX.VLOR_RESERVA := 0;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NVL(P_CTX.TIPO_POLIZA, ' ') <> C_TPO_POLIZA_RESERVA THEN
      PRC_TRZ('[PRC_CALCULAR_RESERVA RN-164, RN-165, RN-166] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NVL(P_CTX.TIPO_POLIZA, '' '') <> C_TPO_POLIZA_RESERVA');
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
        PRC_TRZ('[PRC_CALCULAR_RESERVA RN-164, RN-165, RN-166] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)');
        P_CTX.VLOR_RESERVA := P_CTX.VLOR_RESERVA + NVL(P_CTX.CONCEPTOS(V_INDICE).DRV_ASGRDO, 0);
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_CALCULAR_RESERVA;

  /*
   * RN-079-A, RN-200, RN-201, RN-NEW-85
   * CALCULAR_DESFASE: por concepto 01 y 02 del riesgo vigente agrega RE01 o RE02 con valor (dias/30) x RVL_VLOR
   * y periodos = dias/30, y suma el valor a los acumulados de avisado sin restar el previo.
   * Origen: CALCULAR_DESFASE
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_CALCULAR_CONCEPTOS_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_CONCEPTO T_CONCEPTO_CTX;
    V_VACIO    T_CONCEPTO_CTX;
    V_VALOR    NUMBER;
    V_RAMO     VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, NVL(P_CTX.RAM_CDGO, C_CNF_RAMO));
    CURSOR C_ASEGURADOS IS
      SELECT RVL_CNCPTO_VLOR, RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVL_CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)
         AND RVL_CDGO_AMPRO = C_AMPARO_BASICO
         AND RVL_RAM_CDGO = V_RAMO;
  BEGIN
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NVL(P_CTX.DVA_DIAS_DSFSE, 0) <= 0 THEN
      PRC_TRZ('[PRC_CALCULAR_CONCEPTOS_DESFASE RN-079-A, RN-200, RN-201, RN-NEW-85] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK OR NVL(P_CTX.DVA_DIAS_DSFSE, 0) <= 0');
      RETURN;
    END IF;
    FOR R_ASEGURADO IN C_ASEGURADOS LOOP
      V_VALOR := (P_CTX.DVA_DIAS_DSFSE / C_DIAS_MES_COMERCIAL) * R_ASEGURADO.RVL_VLOR;
      V_CONCEPTO := V_VACIO;
      V_CONCEPTO.CNCPTO_VLOR      := CASE WHEN R_ASEGURADO.RVL_CNCPTO_VLOR = C_CONCEPTO_CANON
                                          THEN C_CONCEPTO_RECUP_CANON ELSE C_CONCEPTO_RECUP_CUOTA END;
      V_CONCEPTO.TPO_VLOR         := C_TPO_VLOR_RECUPERACION;
      V_CONCEPTO.PRDOS            := P_CTX.DVA_DIAS_DSFSE / C_DIAS_MES_COMERCIAL;
      V_CONCEPTO.DRV_VLOR_AVSDO   := R_ASEGURADO.RVL_VLOR;
      V_CONCEPTO.DRV_VLOR_CNSTTDO := 0;
      V_CONCEPTO.VSN_VLOR_AVSDO   := V_VALOR;
      V_CONCEPTO.VSN_VLOR_CNSTTDO := 0;
      P_CTX.CONCEPTOS(NVL(P_CTX.CONCEPTOS.LAST, 0) + 1) := V_CONCEPTO;
      P_CTX.AMS_VLOR_AVSDO     := NVL(P_CTX.AMS_VLOR_AVSDO, 0) + V_VALOR;
      P_CTX.SNA_VLOR_AVSDO     := NVL(P_CTX.SNA_VLOR_AVSDO, 0) + V_VALOR;
      P_CTX.SUM_SNA_VLOR_AVSDO := NVL(P_CTX.SUM_SNA_VLOR_AVSDO, 0) + V_VALOR;
    END LOOP;
  END PRC_CALCULAR_CONCEPTOS_DESFASE;

  /* ==========================================================================
     SECCION 4: reglas que dependen de un discriminador (fuente de riesgo,
     tipo de tarifa, siniestro fraccionado, fuente de arrendatarios).
     Convencion de los cargadores de periodo (PRC_CARGAR_PERIODO_*): reciben el
     numero de periodos en P_CTX.PERIODOS y la fecha desde en
     P_CTX.FCHA_DSDE_PERIODO1; quien los invoca guarda y restaura P_CTX.PERIODOS.
     El amparo basico encontrado se marca con P_CTX.AMS_TPO_AMPRO = 'B'.
     ========================================================================== */

  /*
   * RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A
   * RIESGO_PERIODO_ACTUAL: carga el amparo basico B del riesgo vigente y sus valores por concepto,
   * con el periodo 1 calculado y el periodo 2 vacio. Defaults: causa 01, estado del amparo 02.
   * Origen: RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto (PERIODOS y FCHA_DSDE_PERIODO1 son parametros de la carga)
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_PRDOS     NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_FCHA_DSDE DATE   := P_CTX.FCHA_DSDE_PERIODO1;
    V_NMRO_PLZA RSGOS_VGNTES.RVI_NMRO_PLZA%TYPE;
    V_CLSE_PLZA RSGOS_VGNTES.RVI_CLSE_PLZA%TYPE;
    V_RAM_CDGO  RSGOS_VGNTES.RVI_RAM_CDGO%TYPE;
    V_CONCEPTOS T_LISTA_CONCEPTOS_CTX;
    V_VACIO     T_CONCEPTO_CTX;
    V_NUEVO     T_CONCEPTO_CTX;
    CURSOR C_AMPARO IS
      SELECT A.RVA_CDGO_AMPRO, A.RVA_VLOR_ASGRDO_FLTNTE, B.APR_DSCRPCION
        FROM RSGOS_VGNTES_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RVA_RAM_CDGO
         AND B.APR_CDGO_AMPRO = A.RVA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RVA_RAM_CDGO = V_RAM_CDGO
         AND A.RVA_NMRO_PLZA = V_NMRO_PLZA
         AND A.RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.RVA_CLSE_PLZA = V_CLSE_PLZA
         AND TRUNC(A.RVA_FCHA_DSDE_ACTUAL) <= TRUNC(V_FCHA_DSDE);
    CURSOR C_VALOR(P_CDGO_AMPRO VARCHAR2) IS
      SELECT RVL_CNCPTO_VLOR, RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_RAM_CDGO = V_RAM_CDGO
         AND RVL_NMRO_PLZA = V_NMRO_PLZA
         AND RVL_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVL_CLSE_PLZA = V_CLSE_PLZA
         AND RVL_CDGO_AMPRO = P_CDGO_AMPRO
       ORDER BY RVL_CNCPTO_VLOR;
  BEGIN
    P_CTX.AMS_TPO_AMPRO := NULL;
    BEGIN
      SELECT RVI_NMRO_PLZA, RVI_CLSE_PLZA, RVI_RAM_CDGO
        INTO V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO,
                      'No se encontro el riesgo vigente de la solicitud', 'RN-NEW-67', P_RES);
        RETURN;
    END;
    IF P_CTX.EXISTE_AVISO <> 'S' THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A] rama IF P_CTX.EXISTE_AVISO <> ''S''');
      P_CTX.NMRO_PLZA     := V_NMRO_PLZA;
      P_CTX.CLSE_PLZA     := V_CLSE_PLZA;
      P_CTX.RAM_CDGO      := V_RAM_CDGO;
      P_CTX.SNA_NMRO_PLZA := V_NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := V_CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := V_RAM_CDGO;
    END IF;
    FOR R_AMPARO IN C_AMPARO LOOP
      P_CTX.SNA_VLOR_AVSDO     := R_AMPARO.RVA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.SNA_VLOR_CNSTTDO   := R_AMPARO.RVA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.AMS_VLOR_AVSDO     := R_AMPARO.RVA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.AMS_VLOR_CNSTTDO   := R_AMPARO.RVA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.SVE_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SVE_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SUM_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SUM_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SNA_CAUSA_SNSTRO   := NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO);
      P_CTX.SNA_FCHA_AVSO      := NVL(P_CTX.SNA_FCHA_AVSO, P_CTX.FCHA_AVISO);
      P_CTX.AMS_ESTDO          := NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL);
      P_CTX.AMS_CDGO_AMPRO     := R_AMPARO.RVA_CDGO_AMPRO;
      P_CTX.AMS_DSCRPCION      := R_AMPARO.APR_DSCRPCION;
      P_CTX.AMS_TPO_AMPRO      := C_TPO_AMPARO_BASICO;
    END LOOP;
    P_CTX.SVE_AMS_VLOR_AVSDO   := P_CTX.AMS_VLOR_AVSDO;
    P_CTX.SVE_AMS_VLOR_CNSTTDO := P_CTX.AMS_VLOR_CNSTTDO;
    FOR R_VALOR IN C_VALOR(P_CTX.AMS_CDGO_AMPRO) LOOP
      V_NUEVO := V_VACIO;
      V_NUEVO.CNCPTO_VLOR      := R_VALOR.RVL_CNCPTO_VLOR;
      V_NUEVO.PRDOS            := V_PRDOS;
      V_NUEVO.DRV_ASGRDO       := R_VALOR.RVL_VLOR;
      V_NUEVO.DRV_VLOR_AVSDO   := R_VALOR.RVL_VLOR;
      V_NUEVO.DRV_VLOR_CNSTTDO := R_VALOR.RVL_VLOR;
      V_NUEVO.VSN_VLOR_AVSDO   := V_NUEVO.DRV_VLOR_AVSDO * V_PRDOS;
      V_NUEVO.VSN_VLOR_CNSTTDO := V_NUEVO.DRV_VLOR_CNSTTDO * V_PRDOS;
      V_NUEVO.FCHA_DSDE1       := V_FCHA_DSDE;
      V_NUEVO.FCHA_HSTA1       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
      V_NUEVO.DIAS1            := V_PRDOS * C_DIAS_MES_COMERCIAL;
      V_NUEVO.VLOR1            := V_NUEVO.DRV_VLOR_CNSTTDO;
      V_NUEVO.FCHA_DSDE2       := NULL;
      V_NUEVO.FCHA_HSTA2       := NULL;
      V_NUEVO.DIAS2            := 0;
      V_NUEVO.VLOR2            := 0;
      V_NUEVO.ORIGEN           := 'V';
      V_CONCEPTOS(V_CONCEPTOS.COUNT + 1) := V_NUEVO;
      P_CTX.SVE_VSN_VLOR_AVSDO   := V_NUEVO.VSN_VLOR_AVSDO;
      P_CTX.SVE_VSN_VLOR_CNSTTDO := V_NUEVO.VSN_VLOR_CNSTTDO;
    END LOOP;
    IF V_CONCEPTOS.COUNT > 0 THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A] rama IF V_CONCEPTOS.COUNT > 0');
      P_CTX.CONCEPTOS := V_CONCEPTOS;
    END IF;
  END PRC_CARGAR_PERIODO_VIGENTE;

  /*
   * RN-NEW-70, RN-120-B, RN-NEW-79
   * RIESGO_PERIODO_ANTERIOR: carga el amparo basico y los valores del riesgo de recibos vigente a la fecha.
   * Si el concepto ya esta cargado (modo mixto) promedia ponderado por periodos y llena el periodo 2.
   * Con P_CTX.CAMBIO_MORA = 'S' aplica la variante del cambio de mora (RN-NEW-79).
   * Origen: RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES, PR_BUSCAR_RSGOS_VGNTES_DIF_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto (PERIODOS y FCHA_DSDE_PERIODO1 son parametros de la carga)
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_PRDOS     NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_FCHA_DSDE DATE   := P_CTX.FCHA_DSDE_PERIODO1;
    V_CRTFCDO   RSGOS_RCBOS.RIR_NMRO_CRTFCDO%TYPE;
    V_NMRO_PLZA RSGOS_RCBOS.RIR_NMRO_PLZA%TYPE;
    V_CLSE_PLZA RSGOS_RCBOS.RIR_CLSE_PLZA%TYPE;
    V_RAM_CDGO  RSGOS_RCBOS.RIR_RAM_CDGO%TYPE;
    V_CDGO_AMPRO RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO%TYPE;
    V_VACIO     T_CONCEPTO_CTX;
    V_NUEVO     T_CONCEPTO_CTX;
    V_INDICE    PLS_INTEGER;
    V_TOTAL     NUMBER;
    V_VARIANTE  BOOLEAN := (P_CTX.CAMBIO_MORA = 'S');
    CURSOR C_AMPARO IS
      SELECT A.RRA_CDGO_AMPRO, A.RRA_VLOR_ASGRDO_FLTNTE, B.APR_DSCRPCION
        FROM RSGOS_RCBOS_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RRA_RAM_CDGO
         AND B.APR_CDGO_AMPRO = A.RRA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RRA_NMRO_CRTFCDO = V_CRTFCDO
         AND A.RRA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.RRA_NMRO_PLZA = V_NMRO_PLZA
         AND A.RRA_CLSE_PLZA = V_CLSE_PLZA
         AND A.RRA_RAM_CDGO = V_RAM_CDGO;
    CURSOR C_VALOR IS
      SELECT RAV_CNCPTO_VLOR, RAV_VLOR
        FROM RSGOS_RCBOS_AVLOR
       WHERE RAV_CDGO_AMPRO = V_CDGO_AMPRO
         AND RAV_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RAV_NMRO_CRTFCDO = V_CRTFCDO
         AND RAV_NMRO_PLZA = V_NMRO_PLZA
         AND RAV_CLSE_PLZA = V_CLSE_PLZA
         AND RAV_RAM_CDGO = V_RAM_CDGO
       ORDER BY RAV_CNCPTO_VLOR;
  BEGIN
    P_CTX.AMS_TPO_AMPRO := NULL;
    BEGIN
      SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
        INTO V_CRTFCDO, V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO
        FROM (SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
                FROM RSGOS_RCBOS
               WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                 AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_FCHA_DSDE)
               ORDER BY RIR_FCHA_MDFCCION DESC, RIR_FCHA_DSDE_ACTUAL DESC)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.HAY_RIESGO_RECIBOS := 'N';
        RETURN;
    END;
    P_CTX.HAY_RIESGO_RECIBOS := 'S';
    P_CTX.RR_NMRO_CRTFCDO    := V_CRTFCDO;
    IF P_CTX.EXISTE_AVISO <> 'S' AND P_CTX.NMRO_PLZA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama IF P_CTX.EXISTE_AVISO <> ''S'' AND P_CTX.NMRO_PLZA IS NULL');
      P_CTX.NMRO_PLZA     := V_NMRO_PLZA;
      P_CTX.CLSE_PLZA     := V_CLSE_PLZA;
      P_CTX.RAM_CDGO      := V_RAM_CDGO;
      P_CTX.SNA_NMRO_PLZA := V_NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := V_CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := V_RAM_CDGO;
    END IF;
    FOR R_AMPARO IN C_AMPARO LOOP
      IF V_VARIANTE AND P_CTX.RETIRADA = 'S' THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama IF V_VARIANTE AND P_CTX.RETIRADA = ''S''');
        P_CTX.SNA_VLOR_AVSDO   := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE;
        P_CTX.SNA_VLOR_CNSTTDO := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE;
        P_CTX.AMS_VLOR_AVSDO   := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE;
        P_CTX.AMS_VLOR_CNSTTDO := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE;
      ELSIF V_VARIANTE AND NVL(P_CTX.AMS_CDGO_AMPRO, ' ') <> R_AMPARO.RRA_CDGO_AMPRO THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama ELSIF V_VARIANTE AND NVL(P_CTX.AMS_CDGO_AMPRO, '' '') <> R_AMPARO.RRA_CDGO_AMPRO');
        P_CTX.SNA_VLOR_AVSDO   := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.SNA_VLOR_CNSTTDO := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.AMS_VLOR_AVSDO   := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.AMS_VLOR_CNSTTDO := R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      ELSE
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama ELSE de IF V_VARIANTE AND P_CTX.RETIRADA = ''S''');
        P_CTX.SNA_VLOR_AVSDO   := NVL(P_CTX.SNA_VLOR_AVSDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.SNA_VLOR_CNSTTDO := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.AMS_VLOR_AVSDO   := NVL(P_CTX.AMS_VLOR_AVSDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
        P_CTX.AMS_VLOR_CNSTTDO := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      END IF;
      P_CTX.SVE_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SVE_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SUM_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SUM_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SNA_CAUSA_SNSTRO := NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO);
      P_CTX.SNA_FCHA_AVSO    := NVL(P_CTX.SNA_FCHA_AVSO, P_CTX.FCHA_AVISO);
      P_CTX.AMS_ESTDO        := NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL);
      P_CTX.AMS_CDGO_AMPRO   := R_AMPARO.RRA_CDGO_AMPRO;
      P_CTX.AMS_DSCRPCION    := R_AMPARO.APR_DSCRPCION;
      P_CTX.AMS_TPO_AMPRO    := C_TPO_AMPARO_BASICO;
      V_CDGO_AMPRO           := R_AMPARO.RRA_CDGO_AMPRO;
    END LOOP;
    P_CTX.SVE_AMS_VLOR_AVSDO   := P_CTX.AMS_VLOR_AVSDO;
    P_CTX.SVE_AMS_VLOR_CNSTTDO := P_CTX.AMS_VLOR_CNSTTDO;
    FOR R_VALOR IN C_VALOR LOOP
      V_INDICE := NULL;
      FOR I IN 1 .. P_CTX.CONCEPTOS.COUNT LOOP
        IF P_CTX.CONCEPTOS(I).CNCPTO_VLOR = R_VALOR.RAV_CNCPTO_VLOR THEN
          PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama IF P_CTX.CONCEPTOS(I).CNCPTO_VLOR = R_VALOR.RAV_CNCPTO_VLOR');
          V_INDICE := I;
          EXIT;
        END IF;
      END LOOP;
      IF V_INDICE IS NULL THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama IF V_INDICE IS NULL');
        V_NUEVO := V_VACIO;
        V_NUEVO.CNCPTO_VLOR      := R_VALOR.RAV_CNCPTO_VLOR;
        V_NUEVO.PRDOS            := V_PRDOS;
        V_NUEVO.DRV_ASGRDO       := R_VALOR.RAV_VLOR;
        V_NUEVO.DRV_VLOR_AVSDO   := R_VALOR.RAV_VLOR;
        V_NUEVO.DRV_VLOR_CNSTTDO := R_VALOR.RAV_VLOR;
        V_NUEVO.VSN_VLOR_AVSDO   := R_VALOR.RAV_VLOR * V_PRDOS;
        V_NUEVO.VSN_VLOR_CNSTTDO := R_VALOR.RAV_VLOR * V_PRDOS;
        V_NUEVO.FCHA_DSDE2       := V_FCHA_DSDE;
        V_NUEVO.FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
        V_NUEVO.DIAS2            := V_PRDOS * C_DIAS_MES_COMERCIAL;
        V_NUEVO.VLOR2            := R_VALOR.RAV_VLOR;
        V_NUEVO.ORIGEN           := 'R';
        V_INDICE := P_CTX.CONCEPTOS.COUNT + 1;
        P_CTX.CONCEPTOS(V_INDICE) := V_NUEVO;
      ELSIF V_VARIANTE AND P_CTX.RETIRADA = 'S' THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama ELSIF V_VARIANTE AND P_CTX.RETIRADA = ''S''');
        P_CTX.CONCEPTOS(V_INDICE).PRDOS            := 1;
        P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO   := R_VALOR.RAV_VLOR;
        P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO := R_VALOR.RAV_VLOR;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO   := R_VALOR.RAV_VLOR;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO := R_VALOR.RAV_VLOR;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2       := V_FCHA_DSDE;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, 1) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2            := V_PRDOS * C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).VLOR2            := R_VALOR.RAV_VLOR;
      ELSE
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama ELSE de IF V_INDICE IS NULL');
        V_TOTAL := NVL(P_CTX.CONCEPTOS(V_INDICE).PRDOS, 0) + V_PRDOS;
        IF V_TOTAL > 0 THEN
          PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79] rama IF V_TOTAL > 0');
          P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO := (R_VALOR.RAV_VLOR * V_PRDOS
              + P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO * NVL(P_CTX.CONCEPTOS(V_INDICE).PRDOS, 0)) / V_TOTAL;
          P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO := (R_VALOR.RAV_VLOR * V_PRDOS
              + P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO * NVL(P_CTX.CONCEPTOS(V_INDICE).PRDOS, 0)) / V_TOTAL;
        END IF;
        P_CTX.CONCEPTOS(V_INDICE).PRDOS            := V_TOTAL;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO   := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO + R_VALOR.RAV_VLOR * V_PRDOS;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO + R_VALOR.RAV_VLOR * V_PRDOS;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2       := V_FCHA_DSDE;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2            := V_PRDOS * C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).VLOR2            := R_VALOR.RAV_VLOR;
      END IF;
      P_CTX.SVE_VSN_VLOR_AVSDO   := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      P_CTX.SVE_VSN_VLOR_CNSTTDO := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO;
    END LOOP;
  END PRC_CARGAR_PERIODO_RECIBOS;

  /*
   * RN-NEW-71
   * RIESGO_PERIODO_ANTERIOR_R: variante de recuperacion. El concepto es VPR_VLOR_RCPRCION, los constituidos
   * quedan en 0 y solo se acumula el valor avisado.
   * Origen: RIESGO_PERIODO_ANTERIOR_R (PR_BUSCAR_RSGOS_VGNTES)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto (PERIODOS y FCHA_DSDE_PERIODO1 son parametros de la carga)
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                    P_RES IN OUT T_RESULTADO) IS
    V_PRDOS     NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_FCHA_DSDE DATE   := P_CTX.FCHA_DSDE_PERIODO1;
    V_CRTFCDO   RSGOS_RCBOS.RIR_NMRO_CRTFCDO%TYPE;
    V_NMRO_PLZA RSGOS_RCBOS.RIR_NMRO_PLZA%TYPE;
    V_CLSE_PLZA RSGOS_RCBOS.RIR_CLSE_PLZA%TYPE;
    V_RAM_CDGO  RSGOS_RCBOS.RIR_RAM_CDGO%TYPE;
    V_CDGO_AMPRO RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO%TYPE;
    V_VACIO     T_CONCEPTO_CTX;
    V_NUEVO     T_CONCEPTO_CTX;
    V_INDICE    PLS_INTEGER;
    V_TOTAL     NUMBER;
    CURSOR C_AMPARO IS
      SELECT A.RRA_CDGO_AMPRO, A.RRA_VLOR_ASGRDO_FLTNTE, B.APR_DSCRPCION
        FROM RSGOS_RCBOS_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RRA_RAM_CDGO
         AND B.APR_CDGO_AMPRO = A.RRA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RRA_NMRO_CRTFCDO = V_CRTFCDO
         AND A.RRA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.RRA_NMRO_PLZA = V_NMRO_PLZA
         AND A.RRA_CLSE_PLZA = V_CLSE_PLZA
         AND A.RRA_RAM_CDGO = V_RAM_CDGO;
    CURSOR C_VALOR IS
      SELECT A.RAV_VLOR, B.VPR_VLOR_RCPRCION
        FROM RSGOS_RCBOS_AVLOR A
       INNER JOIN VLRES_PRDCTO B
          ON B.VPR_RAM_CDGO = A.RAV_RAM_CDGO
         AND B.VPR_CDGO = A.RAV_CNCPTO_VLOR
       WHERE A.RAV_CDGO_AMPRO = V_CDGO_AMPRO
         AND A.RAV_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.RAV_NMRO_CRTFCDO = V_CRTFCDO
         AND A.RAV_NMRO_PLZA = V_NMRO_PLZA
         AND A.RAV_CLSE_PLZA = V_CLSE_PLZA
         AND A.RAV_RAM_CDGO = V_RAM_CDGO
       ORDER BY A.RAV_CNCPTO_VLOR;
  BEGIN
    P_CTX.AMS_TPO_AMPRO := NULL;
    BEGIN
      SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
        INTO V_CRTFCDO, V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO
        FROM (SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
                FROM RSGOS_RCBOS
               WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                 AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_FCHA_DSDE)
               ORDER BY RIR_FCHA_MDFCCION DESC, RIR_FCHA_DSDE_ACTUAL DESC)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.HAY_RIESGO_RECIBOS := 'N';
        RETURN;
    END;
    P_CTX.HAY_RIESGO_RECIBOS := 'S';
    P_CTX.RR_NMRO_CRTFCDO    := V_CRTFCDO;
    IF P_CTX.EXISTE_AVISO <> 'S' AND P_CTX.NMRO_PLZA IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama IF P_CTX.EXISTE_AVISO <> ''S'' AND P_CTX.NMRO_PLZA IS NULL');
      P_CTX.NMRO_PLZA     := V_NMRO_PLZA;
      P_CTX.CLSE_PLZA     := V_CLSE_PLZA;
      P_CTX.RAM_CDGO      := V_RAM_CDGO;
      P_CTX.SNA_NMRO_PLZA := V_NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := V_CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := V_RAM_CDGO;
    END IF;
    FOR R_AMPARO IN C_AMPARO LOOP
      P_CTX.SNA_VLOR_AVSDO   := NVL(P_CTX.SNA_VLOR_AVSDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.SNA_VLOR_CNSTTDO := 0;
      P_CTX.AMS_VLOR_AVSDO   := NVL(P_CTX.AMS_VLOR_AVSDO, 0) + R_AMPARO.RRA_VLOR_ASGRDO_FLTNTE * V_PRDOS;
      P_CTX.AMS_VLOR_CNSTTDO := 0;
      P_CTX.SVE_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SVE_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SUM_SNA_VLOR_AVSDO   := P_CTX.SNA_VLOR_AVSDO;
      P_CTX.SUM_SNA_VLOR_CNSTTDO := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SNA_CAUSA_SNSTRO := NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO);
      P_CTX.SNA_FCHA_AVSO    := NVL(P_CTX.SNA_FCHA_AVSO, P_CTX.FCHA_AVISO);
      P_CTX.AMS_ESTDO        := NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL);
      P_CTX.AMS_CDGO_AMPRO   := R_AMPARO.RRA_CDGO_AMPRO;
      P_CTX.AMS_DSCRPCION    := R_AMPARO.APR_DSCRPCION;
      P_CTX.AMS_TPO_AMPRO    := C_TPO_AMPARO_BASICO;
      V_CDGO_AMPRO           := R_AMPARO.RRA_CDGO_AMPRO;
    END LOOP;
    P_CTX.SVE_AMS_VLOR_AVSDO   := P_CTX.AMS_VLOR_AVSDO;
    P_CTX.SVE_AMS_VLOR_CNSTTDO := P_CTX.AMS_VLOR_CNSTTDO;
    FOR R_VALOR IN C_VALOR LOOP
      IF R_VALOR.VPR_VLOR_RCPRCION IS NULL THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama IF R_VALOR.VPR_VLOR_RCPRCION IS NULL');
        PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE,
                      'El concepto no tiene concepto de recuperacion asociado', 'RN-NEW-71', P_RES);
        RETURN;
      END IF;
      V_INDICE := NULL;
      FOR I IN 1 .. P_CTX.CONCEPTOS.COUNT LOOP
        IF P_CTX.CONCEPTOS(I).CNCPTO_VLOR = R_VALOR.VPR_VLOR_RCPRCION THEN
          PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama IF P_CTX.CONCEPTOS(I).CNCPTO_VLOR = R_VALOR.VPR_VLOR_RCPRCION');
          V_INDICE := I;
          EXIT;
        END IF;
      END LOOP;
      IF V_INDICE IS NULL THEN
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama IF V_INDICE IS NULL');
        V_NUEVO := V_VACIO;
        V_NUEVO.CNCPTO_VLOR      := R_VALOR.VPR_VLOR_RCPRCION;
        V_NUEVO.PRDOS            := V_PRDOS;
        V_NUEVO.DRV_VLOR_AVSDO   := R_VALOR.RAV_VLOR;
        V_NUEVO.DRV_VLOR_CNSTTDO := 0;
        V_NUEVO.VSN_VLOR_AVSDO   := R_VALOR.RAV_VLOR * V_PRDOS;
        V_NUEVO.VSN_VLOR_CNSTTDO := 0;
        V_NUEVO.FCHA_DSDE2       := V_FCHA_DSDE;
        V_NUEVO.FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
        V_NUEVO.DIAS2            := V_PRDOS * C_DIAS_MES_COMERCIAL;
        V_NUEVO.VLOR2            := 0;
        V_NUEVO.ORIGEN           := 'R';
        V_INDICE := P_CTX.CONCEPTOS.COUNT + 1;
        P_CTX.CONCEPTOS(V_INDICE) := V_NUEVO;
      ELSE
        PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama ELSE de IF V_INDICE IS NULL');
        V_TOTAL := NVL(P_CTX.CONCEPTOS(V_INDICE).PRDOS, 0) + V_PRDOS;
        IF V_TOTAL > 0 THEN
          PRC_TRZ('[PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71] rama IF V_TOTAL > 0');
          P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO := (R_VALOR.RAV_VLOR * V_PRDOS
              + P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO * NVL(P_CTX.CONCEPTOS(V_INDICE).PRDOS, 0)) / V_TOTAL;
        END IF;
        P_CTX.CONCEPTOS(V_INDICE).PRDOS            := V_TOTAL;
        P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO := 0;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO   := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO + R_VALOR.RAV_VLOR * V_PRDOS;
        P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO := 0;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2       := V_FCHA_DSDE;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2            := V_PRDOS * C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).VLOR2            := R_VALOR.RAV_VLOR;
      END IF;
      P_CTX.SVE_VSN_VLOR_AVSDO   := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      P_CTX.SVE_VSN_VLOR_CNSTTDO := 0;
    END LOOP;
  END PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION;

  /*
   * RN-114, RN-NEW-63, RN-NEW-64
   * Mora anterior a la vigencia actual y sin recibo a la mora. Si el mes siguiente esta en el vigente se
   * interpreta como retiro (periodos - 1 del vigente). Si no, se busca recibo del mes siguiente. Si tampoco
   * existe, se toma la poliza del riesgo vigente y se verifica el estudio de la solicitud.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                        P_RES IN OUT T_RESULTADO) IS
    V_PERIODOS  NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_SIGUIENTE DATE   := TRUNC(P_CTX.FCHA_MRA + 31, 'MM');
    V_HAY       NUMBER;
    V_ORIGEN    VARCHAR2(1);
    V_NMRO_PLZA RSGOS_VGNTES.RVI_NMRO_PLZA%TYPE;
    V_CLSE_PLZA RSGOS_VGNTES.RVI_CLSE_PLZA%TYPE;
    V_RAM_CDGO  RSGOS_VGNTES.RVI_RAM_CDGO%TYPE;
  BEGIN
    IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      P_CTX.CAMBIO_MORA := 'N';
      P_CTX.RETIRADA    := 'S';
      V_ORIGEN := 'V';
    ELSE
      PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama ELSE de IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      SELECT COUNT(*) INTO V_HAY
        FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_SIGUIENTE)
         AND ROWNUM = 1;
      IF V_HAY > 0 THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama IF V_HAY > 0');
        V_ORIGEN := 'R';
      END IF;
    END IF;
    IF V_ORIGEN IS NOT NULL THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama IF V_ORIGEN IS NOT NULL');
      P_CTX.PERIODOS           := V_PERIODOS - 1;
      P_CTX.FCHA_DSDE_PERIODO1 := V_SIGUIENTE;
      IF V_ORIGEN = 'V' THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama IF V_ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A');
        PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSE
        PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama ELSE de IF V_ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79');
        PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_RECIBOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
      P_CTX.PERIODOS := V_PERIODOS;
      RETURN;
    END IF;
    BEGIN
      SELECT RVI_NMRO_PLZA, RVI_CLSE_PLZA, RVI_RAM_CDGO
        INTO V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO,
                      'No se encontro el riesgo vigente de la solicitud', 'RN-NEW-64', P_RES);
        RETURN;
    END;
    P_CTX.NMRO_PLZA := V_NMRO_PLZA;
    P_CTX.CLSE_PLZA := V_CLSE_PLZA;
    P_CTX.RAM_CDGO  := V_RAM_CDGO;
    PRC_TRZ('ANTES   PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25');
    PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO;

  /*
   * RN-111, RN-112, RN-113-A, RN-113-B
   * Con riesgo vigente: si la mora es mayor o igual a la vigencia carga el vigente; sin amparo basico marca
   * aviso con aumento (A) y reparte vigente y recibos. Con mora anterior: modo mixto, todo de recibos, o
   * mora sin recibo.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RESOLVER_CARGA_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    TYPE T_CARGA IS RECORD (ORIGEN VARCHAR2(1), FECHA DATE, PRDOS NUMBER);
    TYPE T_CARGAS IS TABLE OF T_CARGA INDEX BY PLS_INTEGER;
    V_PLAN      T_CARGAS;
    V_PERIODOS  NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_SIGUIENTE DATE   := TRUNC(P_CTX.FCHA_MRA + 31, 'MM');
    V_HAY_AMP   NUMBER;
    V_HAY_RCB   NUMBER;
    V_MIXTO     BOOLEAN := FALSE;
  BEGIN
    SELECT COUNT(*) INTO V_HAY_RCB
      FROM RSGOS_RCBOS
     WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(P_CTX.FCHA_MRA)
       AND ROWNUM = 1;
    IF TRUNC(P_CTX.FCHA_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF TRUNC(P_CTX.FCHA_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      SELECT COUNT(*) INTO V_HAY_AMP
        FROM RSGOS_VGNTES_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RVA_RAM_CDGO AND B.APR_CDGO_AMPRO = A.RVA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(A.RVA_FCHA_DSDE_ACTUAL) <= TRUNC(P_CTX.FCHA_MRA)
         AND ROWNUM = 1;
      IF V_HAY_AMP > 0 THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF V_HAY_AMP > 0');
        V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA; V_PLAN(1).PRDOS := V_PERIODOS;
      ELSE
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama ELSE de IF V_HAY_AMP > 0');
        P_CTX.SNA_DSCRPCION_ESTDO := C_DSCRPCION_AUMENTO;
        IF V_HAY_RCB > 0 THEN
          PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF V_HAY_RCB > 0');
          V_MIXTO := TRUE;
          V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := V_SIGUIENTE; V_PLAN(1).PRDOS := V_PERIODOS - 1;
        END IF;
      END IF;
    ELSIF V_HAY_RCB > 0 THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama ELSIF V_HAY_RCB > 0');
      IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
        V_MIXTO := TRUE;
        P_CTX.SNA_DSCRPCION_ESTDO := C_DSCRPCION_AUMENTO;
        V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := V_SIGUIENTE; V_PLAN(1).PRDOS := V_PERIODOS - 1;
      ELSE
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama ELSE de IF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
        V_PLAN(1).ORIGEN := 'R'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA; V_PLAN(1).PRDOS := V_PERIODOS;
      END IF;
    ELSE
      PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama ELSE de IF TRUNC(P_CTX.FCHA_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      PRC_TRZ('ANTES   PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO RN-114, RN-NEW-63, RN-NEW-64');
      PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF V_MIXTO THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF V_MIXTO');
      V_PLAN(2).ORIGEN := 'R'; V_PLAN(2).FECHA := P_CTX.FCHA_MRA; V_PLAN(2).PRDOS := 1;
      P_CTX.AMBOS      := 'S';
      P_CTX.MODO_MIXTO := 'S';
    END IF;
    FOR I IN 1 .. V_PLAN.COUNT LOOP
      P_CTX.PERIODOS           := V_PLAN(I).PRDOS;
      P_CTX.FCHA_DSDE_PERIODO1 := V_PLAN(I).FECHA;
      IF V_PLAN(I).ORIGEN = 'V' THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama IF V_PLAN(I).ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A');
        PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSE
        PRC_TRZ('[PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B] rama ELSE de IF V_PLAN(I).ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79');
        PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_RECIBOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
      P_CTX.PERIODOS := V_PERIODOS;
      EXIT WHEN NVL(P_RES.CODIGO, C_OK) <> C_OK;
    END LOOP;
  END PRC_RESOLVER_CARGA_VIGENTE;

  /*
   * RN-117-A, RN-117-B
   * Retiro: los periodos salen del calculo sobre la fecha de retiro. Con un periodo carga desde recibos; con mas
   * de uno pasa a recuperacion, VSN_PRDOS = 2 y desfase del concepto 01.
   * Hallazgo: tras la carga de recuperacion los constituidos quedan en 0 y el concepto es el de recuperacion;
   * la comparacion con el concepto 01 se conserva como en la forma.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RESOLVER_CARGA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_MRA       DATE   := P_CTX.FCHA_MRA;
    V_PERIODOS  NUMBER := P_CTX.PERIODOS;
    V_PRDO      VARCHAR2(10) := P_CTX.PRDO;
    V_NUM       NUMBER;
    V_PER       NUMBER := C_MAX_PERIODOS_INDEMNIZABLES;
    V_DESFASE   NUMBER;
    V_INDICE    PLS_INTEGER;
  BEGIN
    PRC_TRZ('ANTES   PRC_CARGAR_FECHA_RETIRO RN-116-A, RN-116-B');
    PRC_CARGAR_FECHA_RETIRO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_FECHA_RETIRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    -- PENDIENTE: confirmar que PRC_CARGAR_PERIODO_CONTABLE (seccion 2) toma P_CTX.FCHA_MRA como fecha base
    P_CTX.FCHA_MRA := P_CTX.FCHA_RETIRO;
    PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    V_NUM := P_CTX.PERIODOS;
    P_CTX.FCHA_MRA := V_MRA;
    P_CTX.PERIODOS := V_PERIODOS;
    P_CTX.PRDO     := V_PRDO;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    P_CTX.CAMBIO_MORA := 'N';
    P_CTX.RETIRADA    := 'S';
    P_CTX.FCHA_DSDE_PERIODO1 := V_MRA;
    IF V_NUM = 1 THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF V_NUM = 1');
      P_CTX.PERIODOS := V_NUM;
      PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79');
      PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_RECIBOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      P_CTX.PERIODOS := V_PERIODOS;
      RETURN;
    END IF;
    P_CTX.RETIRADA := 'R';
    P_CTX.PERIODOS := V_PER;
    PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION RN-NEW-71');
    PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    P_CTX.PERIODOS := V_PERIODOS;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      P_CTX.CONCEPTOS(V_INDICE).PRDOS := V_PER;
      IF NVL(V_NUM, 0) > 0 THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF NVL(V_NUM, 0) > 0');
        V_DESFASE := (P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO / V_NUM) * V_PER;
      ELSE
        PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama ELSE de IF NVL(V_NUM, 0) > 0');
        V_DESFASE := 0;
      END IF;
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON');
        P_CTX.DVA_VLOR_DSFSE := (P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO / V_PER) * V_PER;
        P_CTX.DVA_DIAS_DSFSE := V_PER * C_DIAS_MES_COMERCIAL;
        P_CTX.DESFASE_ACTIVO := 'S';
      END IF;
      P_CTX.AMS_VLOR_AVSDO     := NVL(P_CTX.AMS_VLOR_AVSDO, 0) + V_DESFASE;
      P_CTX.SNA_VLOR_AVSDO     := NVL(P_CTX.SNA_VLOR_AVSDO, 0) + V_DESFASE;
      P_CTX.SUM_SNA_VLOR_AVSDO := NVL(P_CTX.SUM_SNA_VLOR_AVSDO, 0) + V_DESFASE;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_RESOLVER_CARGA_RETIRO;

  /*
   * RN-119
   * Si la mora es anterior al inicio del primer periodo y no es modo mixto, la mora pasa al inicio del periodo.
   * Solo aplica a amparo no adicional.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_AJUSTAR_MORA_A_PERIODO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_PRIMERO PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
  BEGIN
    IF P_CTX.ADICIONALES = 'N' AND V_PRIMERO IS NOT NULL
       AND P_CTX.FCHA_MRA < P_CTX.CONCEPTOS(V_PRIMERO).FCHA_DSDE1
       AND P_CTX.AMBOS = 'N' THEN
      PRC_TRZ('[PRC_AJUSTAR_MORA_A_PERIODO RN-119] rama IF P_CTX.ADICIONALES = ''N'' AND V_PRIMERO IS NOT NULL AND P_CTX.FCHA_MRA < P_CTX.CONCEPTOS(V_PRIMERO).FCHA_DSDE...');
      P_CTX.FCHA_MRA := P_CTX.CONCEPTOS(V_PRIMERO).FCHA_DSDE1;
    END IF;
  END PRC_AJUSTAR_MORA_A_PERIODO;

  /*
   * RN-NEW-82, RN-NEW-83, RN-NEW-66
   * Polizas individuales: consulta la vigencia en SIMON a la fecha de mora y recorta a un periodo (mes de la
   * mora) cuando el hasta del periodo 1 supera la vigencia final.
   * Hallazgo: la forma lee VIGENCIA_FINAL y asigna FCHA_HSTA_ACTUAL; aqui se usa SIMON_FCHA_HSTA.
   * Origen: UP_VLDAR_RGSTRO_SNSTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                  P_RES IN OUT T_RESULTADO) IS
    V_PLZA_SMON PLZAS.POL_POLIZA_SIMON%TYPE;
    V_INDICE    PLS_INTEGER;
  BEGIN
    P_CTX.VLDO := 'N';
    IF P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL RN-NEW-82, RN-NEW-83, RN-NEW-66] rama IF P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_INDIVIDUAL');
      RETURN;
    END IF;
    -- PENDIENTE: D-10, confirmar nombre y firma de SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR
    V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(
                     IP_NUM_POL1 => NVL(P_CTX.SNA_POLIZA_SIMON, P_CTX.POLIZA_SIMON),
                     IP_FECSINI  => P_CTX.FCHA_MRA);
    BEGIN
      SELECT A.FECHA_INICIO_VIGENCIA, A.FECHA_FINAL_VIGENCIA
        INTO P_CTX.SIMON_FCHA_DSDE, P_CTX.SIMON_FCHA_HSTA
        FROM POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD A
       WHERE A.POLIZA_SIMON = V_PLZA_SMON
         AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA)
                              FROM POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD B
                             WHERE B.POLIZA_SIMON = A.POLIZA_SIMON);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL RN-NEW-82, RN-NEW-83, RN-NEW-66] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_SET_ERROR(C_ERR_POLIZA_OTRA_SUCURSAL,
                      'No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal',
                      'RN-NEW-82', P_RES);
        RETURN;
    END;
    IF V_PLZA_SMON IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL RN-NEW-82, RN-NEW-83, RN-NEW-66] rama IF V_PLZA_SMON IS NULL');
      RETURN;
    END IF;
    P_CTX.SNA_POLIZA_SIMON := V_PLZA_SMON;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    IF V_INDICE IS NOT NULL
       AND P_CTX.FCHA_MRA > P_CTX.SIMON_FCHA_DSDE
       AND P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 > P_CTX.SIMON_FCHA_HSTA THEN
      PRC_TRZ('[PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL RN-NEW-82, RN-NEW-83, RN-NEW-66] rama IF V_INDICE IS NOT NULL AND P_CTX.FCHA_MRA > P_CTX.SIMON_FCHA_DSDE AND P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 > ...');
      P_CTX.VLDO := 'S';
      PRC_LOG('VIGENCIA_SIMON', 'recorte a un periodo');
      WHILE V_INDICE IS NOT NULL LOOP
        P_CTX.CONCEPTOS(V_INDICE).PRDOS      := 1;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1 := P_CTX.FCHA_MRA;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(P_CTX.FCHA_MRA, 1) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS1      := (P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1
                                                 - P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1) + 1;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := NULL;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := NULL;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2      := 0;
        V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
      END LOOP;
    END IF;
  END PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL;

  /*
   * RN-126-A, RN-126-B
   * CONCEPTO_PERIODO_ACTUAL y CONCEPTO_PERIODO_ANTERIOR: periodo 1 (origen V, vigente) o periodo 2 (origen R,
   * recibos) del concepto P_CTX.IDX_CONCEPTO. Dias = periodos x 30 si la tarifa es M, 1 en otro caso.
   * Entrada: ORIGEN del concepto, P_CTX.PERIODOS y P_CTX.FCHA_DSDE_PERIODO1.
   * Origen: PR_VALIDA_CONCEPTO (CONCEPTO_PERIODO_ACTUAL, CONCEPTO_PERIODO_ANTERIOR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                 P_RES IN OUT T_RESULTADO) IS
    V_IDX       PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_PRDOS     NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_FCHA_DSDE DATE   := P_CTX.FCHA_DSDE_PERIODO1;
    V_AMPARO    VARCHAR2(2) := NVL(P_CTX.AMS_CDGO_AMPRO, C_AMPARO_BASICO);
    V_VLOR      NUMBER;
    V_DIAS      NUMBER;
    V_TOTAL     NUMBER;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no esta cargado', 'RN-126-A', P_RES);
      RETURN;
    END IF;
    V_DIAS := CASE WHEN P_CTX.TPO_TSA = C_TPO_TARIFA_MENSUAL THEN V_PRDOS * C_DIAS_MES_COMERCIAL ELSE 1 END;
    P_CTX.SVE_VSN_VLOR_CNSTTDO := 0;
    IF P_CTX.CONCEPTOS(V_IDX).ORIGEN = 'V' THEN
      PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama IF P_CTX.CONCEPTOS(V_IDX).ORIGEN = ''V''');
      BEGIN
        SELECT RVL_VLOR INTO V_VLOR
          FROM RSGOS_VGNTES_AVLOR
         WHERE RVL_RAM_CDGO = P_CTX.SNA_RAM_CDGO
           AND RVL_NMRO_PLZA = P_CTX.SNA_NMRO_PLZA
           AND RVL_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
           AND RVL_CLSE_PLZA = P_CTX.SNA_CLSE_PLZA
           AND RVL_CDGO_AMPRO = V_AMPARO
           AND RVL_CNCPTO_VLOR = P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          RETURN;
        WHEN TOO_MANY_ROWS THEN
          PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO, 'Valores del seguro duplicados', 'RN-126-A', P_RES);
          RETURN;
      END;
      P_CTX.CONCEPTOS(V_IDX).PRDOS            := V_PRDOS;
      P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO := V_VLOR;
      P_CTX.CONCEPTOS(V_IDX).DRV_ASGRDO       := V_VLOR;
      P_CTX.CONCEPTOS(V_IDX).VSN_VLOR_CNSTTDO := V_VLOR * V_PRDOS;
      P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE1       := V_FCHA_DSDE;
      P_CTX.CONCEPTOS(V_IDX).FCHA_HSTA1       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
      P_CTX.CONCEPTOS(V_IDX).DIAS1            := V_DIAS;
      P_CTX.CONCEPTOS(V_IDX).VLOR1            := V_VLOR;
    ELSIF P_CTX.CONCEPTOS(V_IDX).ORIGEN = 'R' THEN
      PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama ELSIF P_CTX.CONCEPTOS(V_IDX).ORIGEN = ''R''');
      BEGIN
        SELECT A.RAV_VLOR INTO V_VLOR
          FROM RSGOS_RCBOS_AVLOR A
         WHERE A.RAV_CDGO_AMPRO = V_AMPARO
           AND A.RAV_CNCPTO_VLOR = P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR
           AND A.RAV_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
           AND (A.RAV_NMRO_CRTFCDO, A.RAV_NMRO_PLZA, A.RAV_CLSE_PLZA, A.RAV_RAM_CDGO) IN
               (SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
                  FROM (SELECT RIR_NMRO_CRTFCDO, RIR_NMRO_PLZA, RIR_CLSE_PLZA, RIR_RAM_CDGO
                          FROM RSGOS_RCBOS
                         WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                           AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_FCHA_DSDE)
                         ORDER BY RIR_FCHA_MDFCCION DESC, RIR_FCHA_DSDE_ACTUAL DESC)
                 WHERE ROWNUM = 1);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          RETURN;
        WHEN TOO_MANY_ROWS THEN
          PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO, 'Valores del seguro duplicados', 'RN-126-B', P_RES);
          RETURN;
      END;
      V_TOTAL := NVL(P_CTX.CONCEPTOS(V_IDX).PRDOS, 0) + V_PRDOS;
      IF V_TOTAL > 0 THEN
        PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama IF V_TOTAL > 0');
        P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO :=
          (NVL(P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO, 0) * NVL(P_CTX.CONCEPTOS(V_IDX).PRDOS, 0)
           + V_VLOR * V_PRDOS) / V_TOTAL;
      END IF;
      P_CTX.CONCEPTOS(V_IDX).PRDOS            := V_TOTAL;
      P_CTX.CONCEPTOS(V_IDX).VSN_VLOR_CNSTTDO := NVL(P_CTX.CONCEPTOS(V_IDX).VSN_VLOR_CNSTTDO, 0) + V_VLOR * V_PRDOS;
      P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE2       := V_FCHA_DSDE;
      P_CTX.CONCEPTOS(V_IDX).FCHA_HSTA2       := ADD_MONTHS(V_FCHA_DSDE, V_PRDOS) - 1;
      P_CTX.CONCEPTOS(V_IDX).DIAS2            := V_DIAS;
      P_CTX.CONCEPTOS(V_IDX).VLOR2            := V_VLOR;
    ELSE
      PRC_TRZ('[PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B] rama ELSE de IF P_CTX.CONCEPTOS(V_IDX).ORIGEN = ''V''');
      PRC_SET_ERROR(C_ERR_INTERNO, 'Origen de periodo no reconocido', 'RN-126-A', P_RES);
    END IF;
  END PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO;

  /*
   * RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75
   * PR_VALIDA_CONCEPTO: recalcula un concepto manual segun riesgo vigente o recibos y tarifa M u otra.
   * Advierte si el seguro no estaba vigente en la mora (no aborta).
   * Origen: PR_VALIDA_CONCEPTO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto (IDX_CONCEPTO indica el concepto)
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    TYPE T_CARGA IS RECORD (ORIGEN VARCHAR2(1), FECHA DATE, PRDOS NUMBER);
    TYPE T_CARGAS IS TABLE OF T_CARGA INDEX BY PLS_INTEGER;
    V_PLAN      T_CARGAS;
    V_IDX       PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_PERIODOS  NUMBER := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    V_MENSUAL   BOOLEAN := (P_CTX.TPO_TSA = C_TPO_TARIFA_MENSUAL);
    V_SIGUIENTE DATE   := TRUNC(P_CTX.FCHA_MRA + 31, 'MM');
    V_HAY_MRA   NUMBER;
    V_HAY_SIG   NUMBER;
    V_UNO       NUMBER := 1;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no esta cargado', 'RN-NEW-72', P_RES);
      RETURN;
    END IF;
    P_CTX.SVE_VSN_VLOR_CNSTTDO := 0;
    SELECT COUNT(*) INTO V_HAY_MRA FROM RSGOS_RCBOS
     WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(P_CTX.FCHA_MRA) AND ROWNUM = 1;
    SELECT COUNT(*) INTO V_HAY_SIG FROM RSGOS_RCBOS
     WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_SIGUIENTE) AND ROWNUM = 1;
    IF P_CTX.HAY_RIESGO_VIGENTE <> 'S' THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF P_CTX.HAY_RIESGO_VIGENTE <> ''S''');
      IF V_HAY_MRA > 0 THEN
        PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF V_HAY_MRA > 0');
        V_PLAN(1).ORIGEN := 'R'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA; V_PLAN(1).PRDOS := P_CTX.CONCEPTOS(V_IDX).PRDOS;
      END IF;
    ELSIF TRUNC(P_CTX.FCHA_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSIF TRUNC(P_CTX.FCHA_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA;
      V_PLAN(1).PRDOS  := CASE WHEN V_MENSUAL THEN V_PERIODOS ELSE V_UNO END;
    ELSIF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSIF TRUNC(V_SIGUIENTE) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      IF V_MENSUAL THEN
        PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF V_MENSUAL');
        V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := V_SIGUIENTE; V_PLAN(1).PRDOS := V_PERIODOS - 1;
        IF V_HAY_MRA > 0 THEN
          PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF V_HAY_MRA > 0');
          V_PLAN(2).ORIGEN := 'R'; V_PLAN(2).FECHA := P_CTX.FCHA_MRA; V_PLAN(2).PRDOS := V_UNO;
        END IF;
      ELSE
        PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSE de IF V_MENSUAL');
        V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA; V_PLAN(1).PRDOS := V_UNO;
      END IF;
    ELSIF V_HAY_MRA > 0 THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSIF V_HAY_MRA > 0');
      V_PLAN(1).ORIGEN := 'R'; V_PLAN(1).FECHA := P_CTX.FCHA_MRA;
      V_PLAN(1).PRDOS  := CASE WHEN V_MENSUAL THEN V_PERIODOS ELSE V_UNO END;
    ELSIF V_HAY_SIG > 0 THEN
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSIF V_HAY_SIG > 0');
      IF V_MENSUAL THEN
        PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama IF V_MENSUAL');
        V_PLAN(1).ORIGEN := 'R'; V_PLAN(1).FECHA := V_SIGUIENTE; V_PLAN(1).PRDOS := V_PERIODOS - 1;
      END IF;
    ELSE
      PRC_TRZ('[PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75] rama ELSE de IF P_CTX.HAY_RIESGO_VIGENTE <> ''S''');
      PRC_AGREGAR_ADVERTENCIA(C_NTF_SEGURO_NO_VIGENTE_MORA,
                              'El seguro no esta Vigente en la Fecha de Mora', P_CTX);
    END IF;
    FOR I IN 1 .. V_PLAN.COUNT LOOP
      P_CTX.PERIODOS           := V_PLAN(I).PRDOS;
      P_CTX.FCHA_DSDE_PERIODO1 := V_PLAN(I).FECHA;
      P_CTX.CONCEPTOS(V_IDX).ORIGEN := V_PLAN(I).ORIGEN;
      PRC_TRZ('ANTES   PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO RN-126-A, RN-126-B');
      PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      P_CTX.PERIODOS := V_PERIODOS;
      EXIT WHEN NVL(P_RES.CODIGO, C_OK) <> C_OK;
    END LOOP;
  END PRC_RECALCULAR_CONCEPTO_UNICO;

  /*
   * RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79
   * PR_BUSCAR_RSGOS_VGNTES_DIF_MRA: en el cambio de mora los periodos salen del calculo sobre la mora (solo
   * amparo no adicional). Reparte vigente y recibos segun la mora, la vigencia actual y el amparo basico; sin
   * riesgo vigente carga recibos (retirada) o verifica el estudio. Usa la variante de cargadores del cambio de mora.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RECARGAR_POR_CAMBIO_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    TYPE T_CARGA IS RECORD (ORIGEN VARCHAR2(1), FECHA DATE, PRDOS NUMBER);
    TYPE T_CARGAS IS TABLE OF T_CARGA INDEX BY PLS_INTEGER;
    V_PLAN      T_CARGAS;
    V_MRA       DATE;
    V_PERIODOS  NUMBER;
    V_PRDO      VARCHAR2(10);
    V_GLOBAL    NUMBER;
    V_NUM       NUMBER;
    V_SIGUIENTE DATE;
    V_HAY_AMP   NUMBER;
    V_HAY_RCB   NUMBER;
  BEGIN
    P_CTX.GENERA     := 'S';
    P_CTX.YA_GENERO  := 'S';
    P_CTX.RETIRADA   := 'N';
    P_CTX.CAMBIO_MORA := 'S';
    P_CTX.AMS_VLOR_AVSDO := 0;   P_CTX.AMS_VLOR_CNSTTDO := 0;
    P_CTX.SNA_VLOR_AVSDO := 0;   P_CTX.SNA_VLOR_CNSTTDO := 0;
    P_CTX.SUM_SNA_VLOR_AVSDO := 0; P_CTX.SUM_SNA_VLOR_CNSTTDO := 0;
    IF P_CTX.ADICIONALES <> 'N' THEN
      PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF P_CTX.ADICIONALES <> ''N''');
      RETURN;
    END IF;
    V_GLOBAL := NVL(P_CTX.PERIODOS, C_PERIODOS_DEFECTO);
    -- PENDIENTE: confirmar que PRC_CARGAR_PERIODO_CONTABLE (seccion 2) toma P_CTX.FCHA_MRA como fecha base
    PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
      RETURN;
    END IF;
    V_MRA      := P_CTX.FCHA_MRA;
    V_PERIODOS := P_CTX.PERIODOS;
    V_PRDO     := P_CTX.PRDO;
    P_CTX.CONCEPTOS.DELETE;
    SELECT COUNT(*) INTO V_HAY_RCB FROM RSGOS_RCBOS
     WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(V_MRA) AND ROWNUM = 1;
    IF P_CTX.HAY_RIESGO_VIGENTE <> 'S' THEN
      PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF P_CTX.HAY_RIESGO_VIGENTE <> ''S''');
      IF V_HAY_RCB > 0 THEN
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_HAY_RCB > 0');
        P_CTX.RETIRADA := 'S';
        V_PLAN(1).ORIGEN := 'R'; V_PLAN(1).FECHA := V_MRA; V_PLAN(1).PRDOS := V_PERIODOS;
      ELSE
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama ELSE de IF V_HAY_RCB > 0');
        PRC_TRZ('ANTES   PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25');
        PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    ELSIF TRUNC(V_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE) THEN
      PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama ELSIF TRUNC(V_MRA) >= TRUNC(P_CTX.RV_FCHA_DSDE)');
      V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := V_MRA; V_PLAN(1).PRDOS := V_PERIODOS;
      SELECT COUNT(*) INTO V_HAY_AMP
        FROM RSGOS_VGNTES_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RVA_RAM_CDGO AND B.APR_CDGO_AMPRO = A.RVA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(A.RVA_FCHA_DSDE_ACTUAL) <= TRUNC(V_MRA) AND ROWNUM = 1;
      IF V_HAY_AMP = 0 AND V_HAY_RCB > 0 THEN
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_HAY_AMP = 0 AND V_HAY_RCB > 0');
        V_SIGUIENTE := ADD_MONTHS(V_MRA, 1);
        P_CTX.FCHA_MRA := V_SIGUIENTE;
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
        PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        V_NUM := P_CTX.PERIODOS;
        P_CTX.FCHA_MRA := V_MRA; P_CTX.PERIODOS := V_PERIODOS; P_CTX.PRDO := V_PRDO;
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
          RETURN;
        END IF;
        IF V_NUM = 2 THEN
          PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_NUM = 2');
          V_SIGUIENTE := ADD_MONTHS(V_SIGUIENTE, 1);
          V_NUM := 1;
        END IF;
        V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := V_SIGUIENTE; V_PLAN(1).PRDOS := V_NUM;
        V_PLAN(2).ORIGEN := 'R'; V_PLAN(2).FECHA := V_MRA; V_PLAN(2).PRDOS := 1;
        P_CTX.DESFASE_ACTIVO := 'N';
      END IF;
    ELSE
      PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama ELSE de IF P_CTX.HAY_RIESGO_VIGENTE <> ''S''');
      P_CTX.FCHA_MRA := P_CTX.RV_FCHA_DSDE;
      PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
      PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      V_NUM := P_CTX.PERIODOS;
      P_CTX.FCHA_MRA := V_MRA; P_CTX.PERIODOS := V_PERIODOS; P_CTX.PRDO := V_PRDO;
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
        RETURN;
      END IF;
      V_PLAN(1).ORIGEN := 'V'; V_PLAN(1).FECHA := P_CTX.RV_FCHA_DSDE; V_PLAN(1).PRDOS := V_NUM;
      SELECT COUNT(*) INTO V_HAY_AMP
        FROM RSGOS_VGNTES_AMPRO A
       INNER JOIN AMPROS_PRDCTO B
          ON B.APR_RAM_CDGO = A.RVA_RAM_CDGO AND B.APR_CDGO_AMPRO = A.RVA_CDGO_AMPRO
       WHERE B.APR_TPO_AMPRO = C_TPO_AMPARO_BASICO
         AND A.RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(A.RVA_FCHA_DSDE_ACTUAL) <= TRUNC(P_CTX.RV_FCHA_DSDE) AND ROWNUM = 1;
      SELECT COUNT(*) INTO V_HAY_RCB FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= TRUNC(P_CTX.RV_FCHA_DSDE) AND ROWNUM = 1;
      IF V_HAY_AMP = 0 THEN
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_HAY_AMP = 0');
        PRC_TRZ('ANTES   PRC_CARGAR_FECHA_AUMENTO_RIESGO RN-134');
        PRC_CARGAR_FECHA_AUMENTO_RIESGO(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_FECHA_AUMENTO_RIESGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF NVL(P_RES.CODIGO, C_OK) <> C_OK');
          RETURN;
        END IF;
        IF V_HAY_RCB > 0 THEN
          PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_HAY_RCB > 0');
          V_PLAN(1).FECHA := P_CTX.FCHA_AUMENTO_RIESGO;
          V_PLAN(1).PRDOS := V_GLOBAL - 1;
          V_PLAN(2).ORIGEN := 'R'; V_PLAN(2).FECHA := P_CTX.RV_FCHA_DSDE; V_PLAN(2).PRDOS := 1;
          P_CTX.DESFASE_ACTIVO := 'N';
          P_CTX.FCHA_MRA := P_CTX.RV_FCHA_DSDE;
        END IF;
      END IF;
    END IF;
    FOR I IN 1 .. V_PLAN.COUNT LOOP
      P_CTX.PERIODOS           := V_PLAN(I).PRDOS;
      P_CTX.FCHA_DSDE_PERIODO1 := V_PLAN(I).FECHA;
      IF V_PLAN(I).ORIGEN = 'V' THEN
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama IF V_PLAN(I).ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_VIGENTE RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A');
        PRC_CARGAR_PERIODO_VIGENTE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSE
        PRC_TRZ('[PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79] rama ELSE de IF V_PLAN(I).ORIGEN = ''V''');
        PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_RECIBOS RN-NEW-70, RN-120-B, RN-NEW-79');
        PRC_CARGAR_PERIODO_RECIBOS(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_RECIBOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
      P_CTX.PERIODOS := V_PERIODOS;
      EXIT WHEN NVL(P_RES.CODIGO, C_OK) <> C_OK;
    END LOOP;
  END PRC_RECARGAR_POR_CAMBIO_MORA;

  /*
   * RN-087
   * Cambio de mora con un periodo, VLDO N y mora desde el dia 15 del mes anterior con dia distinto de 01:
   * el primer mes es de 30 dias y el segundo queda vacio (fraccionados que pagan un solo mes).
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_AJUSTAR_PRIMER_MES_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    V_CORTE  DATE := TRUNC(ADD_MONTHS(SYSDATE, -1), 'MM') + (C_DIA_CORTE_FRACCIONADO - 1);
    V_INDICE PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
  BEGIN
    IF P_CTX.CAMBIO_MORA <> 'S' OR P_CTX.VLDO <> 'N'
       OR P_CTX.FCHA_MRA < V_CORTE OR TO_CHAR(P_CTX.FCHA_MRA, 'DD') = '01' THEN
      PRC_TRZ('[PRC_AJUSTAR_PRIMER_MES_FRACCIONADO RN-087] rama IF P_CTX.CAMBIO_MORA <> ''S'' OR P_CTX.VLDO <> ''N'' OR P_CTX.FCHA_MRA < V_CORTE OR TO_CHAR(P_CTX.FCHA_MRA, ''DD'') ...');
      RETURN;
    END IF;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.CONCEPTOS(V_INDICE).PRDOS = 1 THEN
        PRC_TRZ('[PRC_AJUSTAR_PRIMER_MES_FRACCIONADO RN-087] rama IF P_CTX.CONCEPTOS(V_INDICE).PRDOS = 1');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1 := P_CTX.FCHA_MRA;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(P_CTX.FCHA_MRA, 1) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS1      := C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := NULL;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := NULL;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2      := 0;
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_AJUSTAR_PRIMER_MES_FRACCIONADO;

  /*
   * RN-128-C
   * Ajuste de acumulados del recorte fraccionado para el concepto P_CTX.IDX_CONCEPTO, segun la marca de
   * aumento A (nulo se trata como sin aumento). Es el mismo codigo para las dos ramas del fraccionado.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto (IDX_CONCEPTO indica el concepto)
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_AJUSTAR_ACUMULADOS_RECORTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
  BEGIN
    IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, ' ') <> C_DSCRPCION_AUMENTO THEN
      PRC_TRZ('[PRC_AJUSTAR_ACUMULADOS_RECORTE RN-128-C] rama IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, '' '') <> C_DSCRPCION_AUMENTO');
      P_CTX.CONCEPTOS(V_IDX).VSN_VLOR_CNSTTDO := P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_IDX).PRDOS;
      P_CTX.AMS_VLOR_CNSTTDO     := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0)
                                    - (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * (P_CTX.PERIODOS - C_MAX_PERIODOS_INDEMNIZABLES));
      P_CTX.SNA_VLOR_CNSTTDO     := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0)
                                    - (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * (P_CTX.PERIODOS - C_MAX_PERIODOS_INDEMNIZABLES));
      P_CTX.SUM_SNA_VLOR_CNSTTDO := NVL(P_CTX.SUM_SNA_VLOR_CNSTTDO, 0)
                                    - (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * (P_CTX.PERIODOS - C_MAX_PERIODOS_INDEMNIZABLES));
    ELSE
      PRC_TRZ('[PRC_AJUSTAR_ACUMULADOS_RECORTE RN-128-C] rama ELSE de IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, '' '') <> C_DSCRPCION_AUMENTO');
      IF P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR = C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_AJUSTAR_ACUMULADOS_RECORTE RN-128-C] rama IF P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR = C_CONCEPTO_CANON');
        P_CTX.AMS_VLOR_CNSTTDO     := 0;
        P_CTX.SNA_VLOR_CNSTTDO     := 0;
        P_CTX.SUM_SNA_VLOR_CNSTTDO := 0;
      END IF;
      P_CTX.CONCEPTOS(V_IDX).VSN_VLOR_CNSTTDO := P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_IDX).PRDOS;
      P_CTX.AMS_VLOR_CNSTTDO     := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0)
                                    + (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_IDX).PRDOS);
      P_CTX.SNA_VLOR_CNSTTDO     := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0)
                                    + (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_IDX).PRDOS);
      P_CTX.SUM_SNA_VLOR_CNSTTDO := NVL(P_CTX.SUM_SNA_VLOR_CNSTTDO, 0)
                                    + (P_CTX.CONCEPTOS(V_IDX).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_IDX).PRDOS);
    END IF;
    P_CTX.AMS_VLOR_AVSDO     := P_CTX.AMS_VLOR_CNSTTDO;
    P_CTX.SNA_VLOR_AVSDO     := P_CTX.SNA_VLOR_CNSTTDO;
    P_CTX.SUM_SNA_VLOR_AVSDO := P_CTX.SUM_SNA_VLOR_CNSTTDO;
  END PRC_AJUSTAR_ACUMULADOS_RECORTE;

  /*
   * RN-128-B
   * Fraccionado con vencimiento a 2 meses en o despues del dia 15 del mes siguiente: un periodo de 30 dias
   * si PERIODOS = 2, o dos periodos de 60 dias. Deja vacio el periodo 2 y ajusta los acumulados.
   * La validacion del periodo contable (RN-132) la hace PRC_DECIDIR_RECORTE_PERIODOS.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RECORTAR_FRACCIONADO_CIERRE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_INDICE  PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
    V_PREVIO  PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_PRDOS   NUMBER;
  BEGIN
    V_PRDOS := CASE WHEN P_CTX.PERIODOS = C_MAX_PERIODOS_INDEMNIZABLES THEN 1
                    ELSE C_MAX_PERIODOS_INDEMNIZABLES END;
    WHILE V_INDICE IS NOT NULL LOOP
      P_CTX.CONCEPTOS(V_INDICE).PRDOS      := V_PRDOS;
      P_CTX.CONCEPTOS(V_INDICE).DIAS1      := V_PRDOS * C_DIAS_MES_COMERCIAL;
      P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1, V_PRDOS) - 1;
      P_CTX.CONCEPTOS(V_INDICE).DIAS2      := 0;
      P_CTX.CONCEPTOS(V_INDICE).VLOR2      := 0;
      P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := NULL;
      P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := NULL;
      P_CTX.IDX_CONCEPTO := V_INDICE;
      PRC_TRZ('ANTES   PRC_AJUSTAR_ACUMULADOS_RECORTE RN-128-C');
      PRC_AJUSTAR_ACUMULADOS_RECORTE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_AJUSTAR_ACUMULADOS_RECORTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    P_CTX.IDX_CONCEPTO := V_PREVIO;
  END PRC_RECORTAR_FRACCIONADO_CIERRE;

  /*
   * RN-128-D, RN-130, RN-131, RN-133
   * Fraccionado con vencimiento anterior al dia 15: dos periodos de 60 dias, o 30 + 30 con aumento A. Ajusta
   * acumulados, calcula el desfase del concepto 01, reubica el periodo 1 y corrige el bisiesto.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RECORTAR_FRACCIONADO_ANTERIOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    V_INDICE PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
    V_PREVIO PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_MES2   DATE := ADD_MONTHS(SYSDATE, -2);
    V_REF    DATE;
  BEGIN
    V_REF := TRUNC(V_MES2, 'MM')
             + LEAST(TO_NUMBER(TO_CHAR(P_CTX.FCHA_MRA, 'DD')), TO_NUMBER(TO_CHAR(LAST_DAY(V_MES2), 'DD'))) - 1;
    WHILE V_INDICE IS NOT NULL LOOP
      P_CTX.CONCEPTOS(V_INDICE).PRDOS := C_MAX_PERIODOS_INDEMNIZABLES;
      IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, ' ') <> C_DSCRPCION_AUMENTO THEN
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, '' '') <> C_DSCRPCION_AUMENTO');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1, 2) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS1      := 2 * C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2      := 0;
        P_CTX.CONCEPTOS(V_INDICE).VLOR2      := 0;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := NULL;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := NULL;
      ELSE
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama ELSE de IF NVL(P_CTX.SNA_DSCRPCION_ESTDO, '' '') <> C_DSCRPCION_AUMENTO');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1 := P_CTX.FCHA_MRA;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(P_CTX.FCHA_MRA, 1) - 1;
        P_CTX.CONCEPTOS(V_INDICE).DIAS1      := C_DIAS_MES_COMERCIAL;
        P_CTX.CONCEPTOS(V_INDICE).DIAS2      := C_DIAS_MES_COMERCIAL;
      END IF;
      IF P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 IS NOT NULL THEN
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 IS NOT NULL');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 + 1;
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2, 1) - 1;
        IF TO_CHAR(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2, 'MM') = '02'
           AND F_ESBISIESTO(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2) = 'S' THEN
          PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF TO_CHAR(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2, ''MM'') = ''02'' AND F_ESBISIESTO(P_CTX.CONCEPTOS(V_INDICE).FCHA_...');
          P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 + 1;
        END IF;
      END IF;
      P_CTX.IDX_CONCEPTO := V_INDICE;
      PRC_TRZ('ANTES   PRC_AJUSTAR_ACUMULADOS_RECORTE RN-128-C');
      PRC_AJUSTAR_ACUMULADOS_RECORTE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_AJUSTAR_ACUMULADOS_RECORTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON AND P_CTX.FCHA_MRA < V_REF THEN
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON AND P_CTX.FCHA_MRA < V_REF');
        P_CTX.DVA_VLOR_DSFSE := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO
                                * (P_CTX.PERIODOS - P_CTX.CONCEPTOS(V_INDICE).PRDOS - 1);
        P_CTX.DVA_DIAS_DSFSE := ((P_CTX.PERIODOS - P_CTX.CONCEPTOS(V_INDICE).PRDOS) * C_DIAS_MES_COMERCIAL)
                                - C_DIAS_MES_COMERCIAL;
      ELSIF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama ELSIF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON');
        P_CTX.DVA_VLOR_DSFSE := 0;
        P_CTX.DVA_DIAS_DSFSE := 0;
      END IF;
      P_CTX.CONCEPTOS(V_INDICE).DIAS1 := P_CTX.CONCEPTOS(V_INDICE).DIAS1 - NVL(P_CTX.DVA_DIAS_DSFSE, 0);
      IF P_CTX.FCHA_MRA <= V_REF THEN
        PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF P_CTX.FCHA_MRA <= V_REF');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1 := V_REF;
        IF P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 IS NOT NULL THEN
          PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 IS NOT NULL');
          P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2 := ADD_MONTHS(V_REF, 1);
          P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2, 1) - 1;
          IF TO_CHAR(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2, 'MM') = '02'
             AND F_ESBISIESTO(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2) = 'S' THEN
            PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama IF TO_CHAR(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2, ''MM'') = ''02'' AND F_ESBISIESTO(P_CTX.CONCEPTOS(V_INDICE).FCHA_...');
            P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 + 1;
          END IF;
          P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(V_REF, 1) - 1;
        ELSE
          PRC_TRZ('[PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133] rama ELSE de IF P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 IS NOT NULL');
          P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1 := ADD_MONTHS(V_REF, 2) - 1;
        END IF;
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    P_CTX.IDX_CONCEPTO := V_PREVIO;
  END PRC_RECORTAR_FRACCIONADO_ANTERIOR;

  /*
   * RN-128-E, RN-128-F
   * No fraccionado (mora dia 1) con mas de 2 periodos: recorte a 2 periodos por concepto, ajuste de acumulados
   * y desfase del concepto 01. A diferencia del fraccionado no resta un periodo ni 30 dias.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_RECORTAR_NO_FRACCIONADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_INDICE  PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
    V_DESFASE NUMBER;
    V_BASE    NUMBER;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      P_CTX.CONCEPTOS(V_INDICE).PRDOS := C_MAX_PERIODOS_INDEMNIZABLES;
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON');
        P_CTX.AMS_VLOR_CNSTTDO     := 0;
        P_CTX.SNA_VLOR_CNSTTDO     := 0;
        P_CTX.SUM_SNA_VLOR_CNSTTDO := 0;
      END IF;
      V_BASE := CASE WHEN P_CTX.SNA_DSCRPCION_ESTDO IS NULL
                     THEN P_CTX.CONCEPTOS(V_INDICE).DRV_ASGRDO
                     ELSE P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO END;
      P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO * P_CTX.CONCEPTOS(V_INDICE).PRDOS;
      P_CTX.AMS_VLOR_CNSTTDO     := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0) + (V_BASE * P_CTX.CONCEPTOS(V_INDICE).PRDOS);
      P_CTX.SNA_VLOR_CNSTTDO     := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0) + (V_BASE * P_CTX.CONCEPTOS(V_INDICE).PRDOS);
      P_CTX.SUM_SNA_VLOR_CNSTTDO := NVL(P_CTX.SUM_SNA_VLOR_CNSTTDO, 0) + (V_BASE * P_CTX.CONCEPTOS(V_INDICE).PRDOS);
      V_DESFASE := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO * (P_CTX.PERIODOS - P_CTX.CONCEPTOS(V_INDICE).PRDOS);
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR <> C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR <> C_CONCEPTO_CANON');
        V_DESFASE := 0;
      END IF;
      P_CTX.AMS_VLOR_AVSDO     := P_CTX.AMS_VLOR_CNSTTDO;
      P_CTX.SNA_VLOR_AVSDO     := P_CTX.SNA_VLOR_CNSTTDO;
      P_CTX.SUM_SNA_VLOR_AVSDO := P_CTX.SUM_SNA_VLOR_CNSTTDO;
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON THEN
        PRC_TRZ('[PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F] rama IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR = C_CONCEPTO_CANON');
        P_CTX.DVA_VLOR_DSFSE := V_DESFASE;
        P_CTX.DVA_DIAS_DSFSE := (P_CTX.PERIODOS - P_CTX.CONCEPTOS(V_INDICE).PRDOS) * C_DIAS_MES_COMERCIAL;
      END IF;
      P_CTX.CONCEPTOS(V_INDICE).DIAS1 := P_CTX.CONCEPTOS(V_INDICE).DIAS1 - NVL(P_CTX.DVA_DIAS_DSFSE, 0);
      IF NVL(P_CTX.CONCEPTOS(V_INDICE).DIAS2, 0) <> 0 THEN
        PRC_TRZ('[PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F] rama IF NVL(P_CTX.CONCEPTOS(V_INDICE).DIAS2, 0) <> 0');
        P_CTX.CONCEPTOS(V_INDICE).DIAS2 := P_CTX.CONCEPTOS(V_INDICE).DIAS2 - C_DIAS_MES_COMERCIAL;
      END IF;
      P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1, -2) + 1;
      IF P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 IS NOT NULL THEN
        PRC_TRZ('[PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F] rama IF P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 IS NOT NULL');
        P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2 := ADD_MONTHS(P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2, -1);
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_RECORTAR_NO_FRACCIONADO;

  /*
   * RN-128-A, RN-129, RN-132
   * Maximo de 2 periodos indemnizables. Fraccionado (dia de mora distinto de 1) o no fraccionado; las
   * solicitudes del rango configurado con el rol configurado se exceptuan. Con PERIODOS mayor a 2 en el
   * cierre se exige que el periodo contable sea posterior al mes actual.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_DECIDIR_RECORTE_PERIODOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_EXCEPCION BOOLEAN := (P_ENTRADA.P_NMRO_SLCTUD BETWEEN C_CNF_SOLICITUD_EXCEPCION_DESDE
                                                           AND C_CNF_SOLICITUD_EXCEPCION_HASTA
                            AND P_ENTRADA.P_ROL_USUARIO = C_CNF_ROL_EXCEPCION);
    V_PRIMERO   PLS_INTEGER := P_CTX.CONCEPTOS.FIRST;
    V_LIMITE    DATE := TO_DATE('15' || TO_CHAR(LAST_DAY(SYSDATE) + 1, 'MMYYYY'), 'DDMMYYYY');
    V_PRDO      NUMBER;
  BEGIN
    IF P_CTX.ADICIONALES <> 'N' OR V_PRIMERO IS NULL THEN
      PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF P_CTX.ADICIONALES <> ''N'' OR V_PRIMERO IS NULL');
      RETURN;
    END IF;
    IF P_CTX.PERIODOS >= C_MAX_PERIODOS_INDEMNIZABLES AND TO_NUMBER(TO_CHAR(P_CTX.FCHA_MRA, 'DD')) <> 1 THEN
      PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF P_CTX.PERIODOS >= C_MAX_PERIODOS_INDEMNIZABLES AND TO_NUMBER(TO_CHAR(P_CTX.FCHA_MRA, ''DD'')) <> 1');
      P_CTX.FRACCIONADO := 'S';
      IF V_EXCEPCION THEN
        PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF V_EXCEPCION');
        RETURN;
      END IF;
      IF ADD_MONTHS(P_CTX.FCHA_MRA, 2) >= V_LIMITE THEN
        PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF ADD_MONTHS(P_CTX.FCHA_MRA, 2) >= V_LIMITE');
        IF P_CTX.PERIODOS > C_MAX_PERIODOS_INDEMNIZABLES THEN
          PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF P_CTX.PERIODOS > C_MAX_PERIODOS_INDEMNIZABLES');
          V_PRDO := TO_NUMBER(SUBSTR(P_CTX.PRDO, 3, 4) || SUBSTR(P_CTX.PRDO, 1, 2));
          IF NVL(V_PRDO, 0) <= TO_NUMBER(TO_CHAR(SYSDATE, 'YYYYMM')) THEN
            PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF NVL(V_PRDO, 0) <= TO_NUMBER(TO_CHAR(SYSDATE, ''YYYYMM''))');
            PRC_SET_ERROR(C_ERR_PERIODOS_FRACCIONADO,
                          'Consulte al administrador del sistema # Periodos: ' || P_CTX.PERIODOS || ' '
                          || TO_CHAR(P_CTX.CONCEPTOS(V_PRIMERO).FCHA_DSDE1, 'DD/MM/YYYY'),
                          'RN-132', P_RES);
            RETURN;
          END IF;
        END IF;
        PRC_TRZ('ANTES   PRC_RECORTAR_FRACCIONADO_CIERRE RN-128-B');
        PRC_RECORTAR_FRACCIONADO_CIERRE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RECORTAR_FRACCIONADO_CIERRE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSE
        PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama ELSE de IF ADD_MONTHS(P_CTX.FCHA_MRA, 2) >= V_LIMITE');
        PRC_TRZ('ANTES   PRC_RECORTAR_FRACCIONADO_ANTERIOR RN-128-D, RN-130, RN-131, RN-133');
        PRC_RECORTAR_FRACCIONADO_ANTERIOR(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RECORTAR_FRACCIONADO_ANTERIOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
    ELSIF P_CTX.PERIODOS > 1 THEN
      PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama ELSIF P_CTX.PERIODOS > 1');
      P_CTX.FRACCIONADO := 'N';
      IF NOT V_EXCEPCION AND P_CTX.PERIODOS > C_MAX_PERIODOS_INDEMNIZABLES THEN
        PRC_TRZ('[PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132] rama IF NOT V_EXCEPCION AND P_CTX.PERIODOS > C_MAX_PERIODOS_INDEMNIZABLES');
        PRC_TRZ('ANTES   PRC_RECORTAR_NO_FRACCIONADO RN-128-E, RN-128-F');
        PRC_RECORTAR_NO_FRACCIONADO(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RECORTAR_NO_FRACCIONADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
    END IF;
  END PRC_DECIDIR_RECORTE_PERIODOS;

  /*
   * RN-NEW-56
   * Prioridad de fuentes de arrendatarios: riesgo vigente; si no hay, riesgo de recibos del certificado mas
   * reciente; y aprobados si la solicitud no tiene seguro y fue estudiada. Llena P_CTX.ARRENDATARIOS
   * (ORIGEN V vigente, R recibos, A aprobados).
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIOS_FUENTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
    V_NMRO_PLZA NUMBER      := NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA);
    V_CLSE_PLZA VARCHAR2(2) := NVL(P_CTX.SNA_CLSE_PLZA, P_CTX.CLSE_PLZA);
    V_RAM_CDGO  VARCHAR2(2) := NVL(P_CTX.SNA_RAM_CDGO, P_CTX.RAM_CDGO);
    V_ARR       T_ARRENDATARIO_CONSULTA;
  BEGIN
    P_CTX.ARRENDATARIOS.DELETE;
    P_CTX.ARRENDATARIOS_INSERTADOS := 0;
    FOR R IN (SELECT RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION, RVN_TPO_NIT
                FROM RSGOS_VGNTES_NITS
               WHERE RVN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                 AND RVN_NMRO_PLZA = V_NMRO_PLZA
                 AND RVN_CLSE_PLZA = V_CLSE_PLZA
                 AND RVN_RAM_CDGO = V_RAM_CDGO) LOOP
      V_ARR.NMRO_IDNTFCCION := R.RVN_PRS_NMRO_IDNTFCCION;
      V_ARR.TPO_IDNTFCCION  := R.RVN_PRS_TPO_IDNTFCCION;
      V_ARR.TPO_NIT         := R.RVN_TPO_NIT;
      V_ARR.ORIGEN          := 'V';
      P_CTX.ARRENDATARIOS(P_CTX.ARRENDATARIOS.COUNT + 1) := V_ARR;
    END LOOP;
    IF P_CTX.ARRENDATARIOS.COUNT = 0 THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIOS_FUENTES RN-NEW-56] rama IF P_CTX.ARRENDATARIOS.COUNT = 0');
      FOR R IN (SELECT N.RRN_NMRO_IDNTFCCION, N.RRN_TPO_IDNTFCCION, N.RRN_TPO_NIT
                  FROM RSGOS_RCBOS_NITS N
                 INNER JOIN CRTFCDOS C
                    ON C.CER_NMRO_CRTFCDO = N.RRN_NMRO_CRTFCDO
                   AND C.CER_NMRO_PLZA = N.RRN_NMRO_PLZA
                   AND C.CER_CLSE_PLZA = N.RRN_CLSE_PLZA
                   AND C.CER_RAM_CDGO = N.RRN_RAM_CDGO
                 WHERE N.RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                   AND N.RRN_NMRO_PLZA = V_NMRO_PLZA
                   AND N.RRN_CLSE_PLZA = V_CLSE_PLZA
                   AND N.RRN_RAM_CDGO = V_RAM_CDGO
                   AND C.CER_FCHA_DSDE_ACTUAL =
                       (SELECT MAX(C2.CER_FCHA_DSDE_ACTUAL)
                          FROM RSGOS_RCBOS_NITS N2
                         INNER JOIN CRTFCDOS C2
                            ON C2.CER_NMRO_CRTFCDO = N2.RRN_NMRO_CRTFCDO
                           AND C2.CER_NMRO_PLZA = N2.RRN_NMRO_PLZA
                           AND C2.CER_CLSE_PLZA = N2.RRN_CLSE_PLZA
                           AND C2.CER_RAM_CDGO = N2.RRN_RAM_CDGO
                         WHERE N2.RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                           AND N2.RRN_NMRO_PLZA = V_NMRO_PLZA
                           AND N2.RRN_CLSE_PLZA = V_CLSE_PLZA
                           AND N2.RRN_RAM_CDGO = V_RAM_CDGO)) LOOP
        V_ARR.NMRO_IDNTFCCION := R.RRN_NMRO_IDNTFCCION;
        V_ARR.TPO_IDNTFCCION  := R.RRN_TPO_IDNTFCCION;
        V_ARR.TPO_NIT         := R.RRN_TPO_NIT;
        V_ARR.ORIGEN          := 'R';
        P_CTX.ARRENDATARIOS(P_CTX.ARRENDATARIOS.COUNT + 1) := V_ARR;
      END LOOP;
    END IF;
    IF P_CTX.REQUIERE_DIRECCION = 'S' THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIOS_FUENTES RN-NEW-56] rama IF P_CTX.REQUIERE_DIRECCION = ''S''');
      FOR R IN (SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
                  FROM ARRENDATARIOS_APROBADOS
                 WHERE ARR_SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD) LOOP
        V_ARR.NMRO_IDNTFCCION := R.ARR_NMRO_IDNTFCCION;
        V_ARR.TPO_IDNTFCCION  := R.ARR_TPO_IDNTFCCION;
        V_ARR.TPO_NIT         := R.ARR_TPO_ARRNDTRIO;
        V_ARR.ORIGEN          := 'A';
        P_CTX.ARRENDATARIOS(P_CTX.ARRENDATARIOS.COUNT + 1) := V_ARR;
      END LOOP;
    END IF;
    P_CTX.ARRENDATARIOS_INSERTADOS := P_CTX.ARRENDATARIOS.COUNT;
    PRC_LOG('ARRENDATARIOS_FUENTES', 'cargados ' || P_CTX.ARRENDATARIOS_INSERTADOS);
  END PRC_CARGAR_ARRENDATARIOS_FUENTES;

  /*
   * RN-239-A
   * Si ninguna fuente aporto arrendatarios, usa ARRNDTRIOS por ARR_SES_NMRO (origen F). Esta fuente no
   * verifica clientes restringidos.
   * Origen: GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIOS_FALLBACK(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    V_ARR T_ARRENDATARIO_CONSULTA;
  BEGIN
    IF NVL(P_CTX.ARRENDATARIOS_INSERTADOS, 0) > 0 THEN
      PRC_TRZ('[PRC_CARGAR_ARRENDATARIOS_FALLBACK RN-239-A] rama IF NVL(P_CTX.ARRENDATARIOS_INSERTADOS, 0) > 0');
      RETURN;
    END IF;
    FOR R IN (SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
                FROM ARRNDTRIOS
               WHERE ARR_SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD) LOOP
      V_ARR.NMRO_IDNTFCCION := R.ARR_NMRO_IDNTFCCION;
      V_ARR.TPO_IDNTFCCION  := R.ARR_TPO_IDNTFCCION;
      V_ARR.TPO_NIT         := R.ARR_TPO_ARRNDTRIO;
      V_ARR.ORIGEN          := 'F';
      P_CTX.ARRENDATARIOS(P_CTX.ARRENDATARIOS.COUNT + 1) := V_ARR;
    END LOOP;
    P_CTX.ARRENDATARIOS_INSERTADOS := P_CTX.ARRENDATARIOS.COUNT;
    PRC_LOG('ARRENDATARIOS_FALLBACK', 'cargados ' || P_CTX.ARRENDATARIOS_INSERTADOS);
  END PRC_CARGAR_ARRENDATARIOS_FALLBACK;

  /*
   * RN-235-A, RN-235-B, RN-235-C
   * Verifica con PK_TERCEROS.CLIENTE_RESTRINGIDO cada arrendatario de las fuentes V, R y A. Si ESTA = 1 agrega
   * una advertencia y continua. La fuente F (fallback) no se verifica.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado de la operacion
   */
  PROCEDURE PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                  P_RES IN OUT T_RESULTADO) IS
    -- PENDIENTE: el codigo de modulo (P_CODIGO_MODULO de la forma) no esta en T_ENTRADA ni en las constantes
    V_MODULO    VARCHAR2(10) := NULL;
    V_OPERACION CONSTANT VARCHAR2(2) := 'AS';
    V_INSERTAR  CONSTANT VARCHAR2(1) := 'S';
    V_ESTA      VARCHAR2(1);
    V_TIPO_RES  VARCHAR2(20);
    V_MENSAJE   VARCHAR2(1000);
    V_INDICE    PLS_INTEGER := P_CTX.ARRENDATARIOS.FIRST;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.ARRENDATARIOS(V_INDICE).ORIGEN IN ('V', 'R', 'A') THEN
        PRC_TRZ('[PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE RN-235-A, RN-235-B, RN-235-C] rama IF P_CTX.ARRENDATARIOS(V_INDICE).ORIGEN IN (''V'', ''R'', ''A'')');
        V_ESTA    := '0';
        V_MENSAJE := NULL;
        PRC_TRZ('[PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE RN-235-A, RN-235-B, RN-235-C] ANTES   PK_TERCEROS.CLIENTE_RESTRINGIDO');
        PK_TERCEROS.CLIENTE_RESTRINGIDO(
          P_TIPO_IDEN      => P_CTX.ARRENDATARIOS(V_INDICE).TPO_IDNTFCCION,
          P_IDENT          => P_CTX.ARRENDATARIOS(V_INDICE).NMRO_IDNTFCCION,
          P_ESTA           => V_ESTA,
          P_TIPO_RES       => V_TIPO_RES,
          P_MENSAJE_MOTIVO => V_MENSAJE,
          P_MODULO         => V_MODULO,
          P_OPERACION      => V_OPERACION,
          P_INSERTAR       => V_INSERTAR);
        PRC_TRZ('[PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE RN-235-A, RN-235-B, RN-235-C] DESPUES PK_TERCEROS.CLIENTE_RESTRINGIDO' || ' restringido=' || V_ESTA);
        IF V_ESTA = '1' THEN
          PRC_TRZ('[PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE RN-235-A, RN-235-B, RN-235-C] rama IF V_ESTA = ''1''');
          PRC_LOG('CLIENTE_RESTRINGIDO', 'fuente ' || P_CTX.ARRENDATARIOS(V_INDICE).ORIGEN);
          PRC_AGREGAR_ADVERTENCIA(C_NTF_CLIENTE_RESTRINGIDO,
                                  NVL(V_MENSAJE, 'El arrendatario se encuentra restringido'), P_CTX);
        END IF;
      END IF;
      V_INDICE := P_CTX.ARRENDATARIOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE;

  /* ==========================================================================
     SECCION 5: persistencia (ningun procedimiento hace COMMIT ni ROLLBACK)
     ========================================================================== */

  /*
   * RN-013
   * Borra la cabecera de la deuda vigente de la mora cuando no tiene aviso asociado.
   * Se ejecuta en persistencia, no en validacion.
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    DELETE FROM DDAS_VGNTES_ARRNDMNTOS D
     WHERE D.DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND D.DVA_FCHA_MRA    = P_CTX.FCHA_MRA
       AND D.DVA_ESTDO       = C_ESTDO_DEUDA_VIGENTE
       AND NOT EXISTS (SELECT 1
                         FROM AVSOS_SNSTROS A
                        WHERE A.SNA_NMRO_ITEM   = D.DVA_NMRO_SLCTUD
                          AND A.SNA_FCHA_SNSTRO = D.DVA_FCHA_MRA);
    IF SQL%ROWCOUNT > 0 THEN
      PRC_TRZ('[PRC_ELIMINAR_DEUDA_HUERFANA RN-013] rama IF SQL%ROWCOUNT > 0');
      P_CTX.EXISTE_DEUDA := 'N';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ELIMINAR_DEUDA_HUERFANA RN-013] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ELIMINAR_DEUDA_HUERFANA;

  /*
   * RN-NEW-37
   * Inserta la cabecera de la deuda con estado 01, desfase en 0, reportado a cobranza N y usuario de entrada.
   * La fecha de desocupacion queda nula: la escribe otra forma (DA-03). Las columnas nulas no se listan.
   * Origen: Commit implicito del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                               P_RES IN OUT T_RESULTADO) IS
    V_NO CONSTANT VARCHAR2(1) := 'N';
  BEGIN
    INSERT INTO DDAS_VGNTES_ARRNDMNTOS
      (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE,
       DVA_RPRTDO_CBRNZA, DVA_USRIO, DVA_FCHA_MDFCCION)
    VALUES
      (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, C_ESTDO_DEUDA_VIGENTE, 0, 0,
       V_NO, P_ENTRADA.P_USUARIO, SYSDATE);
    P_CTX.EXISTE_DEUDA  := 'S';
    P_CTX.DEUDA_CREADA  := 'S';
    P_CTX.DVA_ESTDO     := C_ESTDO_DEUDA_VIGENTE;
    P_CTX.DVA_REPORTADO := V_NO;
    P_CTX.DVA_USRIO     := P_ENTRADA.P_USUARIO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_DEUDA RN-NEW-37] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_DEUDA;

  /*
   * RN-NEW-38, RN-268
   * Actualiza la fecha de mora de la deuda ubicando la fila por la mora anterior (D-15).
   * Advierte la actualizacion. No hace nada si la mora no cambio.
   * Origen: Commit implicito del bloque DVA, POST-UPDATE (DVA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.ANT_FCHA_MRA IS NULL OR P_CTX.ANT_FCHA_MRA = P_CTX.FCHA_MRA THEN
      PRC_TRZ('[PRC_ACTUALIZAR_DEUDA_MORA RN-NEW-38, RN-268] rama IF P_CTX.ANT_FCHA_MRA IS NULL OR P_CTX.ANT_FCHA_MRA = P_CTX.FCHA_MRA');
      RETURN;
    END IF;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_ACTUALIZA_MORA, 'VA A ACTUALIZAR LA FECHA DE MORA', P_CTX);
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_FCHA_MRA = P_CTX.FCHA_MRA
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.ANT_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_DEUDA_MORA RN-NEW-38, RN-268] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_VALORES, 'No se encontro la deuda para actualizar la fecha de mora',
                    'RN-NEW-38', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_DEUDA_MORA RN-NEW-38, RN-268] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_DEUDA_MORA;

  /*
   * RN-NEW-87
   * Actualiza los dias y el valor de desfase de la deuda por la clave solicitud y mora.
   * Origen: Commit implicito del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_DIAS_DSFSE = NVL(P_CTX.DVA_DIAS_DSFSE, 0),
           DVA_VLOR_DSFSE = NVL(P_CTX.DVA_VLOR_DSFSE, 0)
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_DESFASE_DEUDA RN-NEW-87] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo guardar el desfase de la deuda',
                    'RN-NEW-87', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_DESFASE_DEUDA RN-NEW-87] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_DESFASE_DEUDA;

  /*
   * RN-NEW-51, RN-NEW-46
   * Inserta el aviso del siniestro con lista de columnas. Una llave duplicada se traduce por constraint;
   * cualquier otro error devuelve un mensaje generico y el detalle solo va al log.
   * Origen: Commit implicito del bloque SNA, PRE-INSERT (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                               P_RES IN OUT T_RESULTADO) IS
  BEGIN
    INSERT INTO AVSOS_SNSTROS
      (SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO,
       SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_VLOR_GSTOS,
       SNA_VLOR_SLVMNTO_RCBRO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_FCHA_ESTDO, SNA_DSCRPCION_ESTDO,
       SNA_TPO_CBRNZA, SNA_NMRO_CRTFCDO, SNA_USRIO, SNA_FCHA_MDFCCION, SNA_MARCA_POLIZA,
       SNA_MARCA_OPERA_SNSTRO, SNA_POLIZA_SIMON)
    VALUES
      (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.SNA_CLSE_PLZA, P_CTX.SNA_NMRO_PLZA,
       P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_CTX.SNA_FCHA_AVSO,
       NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO), NVL(P_CTX.SNA_VLOR_AVSDO, 0),
       NVL(P_CTX.SNA_VLOR_CNSTTDO, 0), 0, 0, NVL(P_CTX.SNA_VLOR_SLVMNTO_RCBRO, 0),
       NVL(P_CTX.SNA_ESTDO_SNSTRO, C_ESTDO_SNSTRO_INICIAL), NVL(P_CTX.SNA_ESTDO_PGO, C_ESTDO_PGO_INICIAL),
       P_CTX.SNA_FCHA_AVSO, P_CTX.SNA_DSCRPCION_ESTDO, NVL(P_CTX.SNA_TPO_CBRNZA, C_TPO_CBRNZA_INICIAL),
       NVL(P_CTX.SNA_NMRO_CRTFCDO, P_CTX.NMRO_CRTFCDO), P_ENTRADA.P_USUARIO, SYSDATE,
       P_CTX.SNA_MARCA_POLIZA, P_CTX.SNA_MARCA_OPERA_SNSTRO, P_CTX.SNA_POLIZA_SIMON);
    P_CTX.EXISTE_AVISO := 'S';
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      PRC_TRZ('[PRC_INSERTAR_AVISO RN-NEW-51, RN-NEW-46] rama EXCEPTION WHEN DUP_VAL_ON_INDEX' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_AVISO RN-NEW-51, RN-NEW-46] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('INSERTAR_AVISO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error al registrar el aviso del siniestro',
                    'RN-NEW-46', P_RES);
  END PRC_INSERTAR_AVISO;

  /*
   * RN-NEW-52
   * Modifica el aviso por SNA_PK. Solo cambia fecha de aviso, causa, valores, salvamento o recobro,
   * poliza SIMON y fecha de modificacion: la poliza y el ramo no se tocan (DA-04).
   * Origen: Commit implicito del bloque SNA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AVISO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AVSOS_SNSTROS
       SET SNA_FCHA_AVSO          = P_CTX.SNA_FCHA_AVSO,
           SNA_CAUSA_SNSTRO       = NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO),
           SNA_VLOR_AVSDO         = NVL(P_CTX.SNA_VLOR_AVSDO, 0),
           SNA_VLOR_CNSTTDO       = NVL(P_CTX.SNA_VLOR_CNSTTDO, 0),
           SNA_VLOR_SLVMNTO_RCBRO = NVL(P_CTX.SNA_VLOR_SLVMNTO_RCBRO, 0),
           SNA_POLIZA_SIMON       = P_CTX.SNA_POLIZA_SIMON,
           SNA_FCHA_MDFCCION      = SYSDATE
     WHERE SNA_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AVISO RN-NEW-52] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe', 'RN-NEW-52', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AVISO RN-NEW-52] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AVISO;

  /*
   * RN-NEW-59
   * Inserta el amparo del siniestro. No lleva columnas de poliza (DA-02) y fija AMS_VLOR_PGDO en 0.
   * Origen: Commit implicito del bloque AMS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                P_RES IN OUT T_RESULTADO) IS
  BEGIN
    INSERT INTO AMPROS_SNSTROS
      (AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_NMRO_CRTFCDO, AMS_CDGO_CAUSA, AMS_NMRO_ITEM, AMS_USRIO,
       AMS_FCHA_MDFCCION, AMS_FCHA_MRA, AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO,
       AMS_VLOR_PGDO, AMS_ESTDO)
    VALUES
      (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, NVL(P_CTX.SNA_NMRO_CRTFCDO, P_CTX.NMRO_CRTFCDO),
       NVL(P_CTX.AMS_CAUSA_SNSTRO, NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO)),
       P_ENTRADA.P_NMRO_SLCTUD, P_ENTRADA.P_USUARIO, SYSDATE, P_CTX.FCHA_MRA, P_CTX.AMS_CDGO_AMPRO,
       NVL(P_CTX.AMS_VLOR_AVSDO, 0), NVL(P_CTX.AMS_VLOR_CNSTTDO, 0), 0,
       NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL));
    P_CTX.AMS_EXISTE := 'S';
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_AMPARO RN-NEW-59] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AMPARO;

  /*
   * RN-NEW-60
   * Actualiza valor avisado, valor constituido y estado del amparo por siniestro, ramo y amparo.
   * Origen: Commit implicito del bloque AMS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AMPROS_SNSTROS
       SET AMS_VLOR_AVSDO   = NVL(P_CTX.AMS_VLOR_AVSDO, 0),
           AMS_VLOR_CNSTTDO = NVL(P_CTX.AMS_VLOR_CNSTTDO, 0),
           AMS_ESTDO        = NVL(P_CTX.AMS_ESTDO, C_ESTDO_AMPARO_INICIAL)
     WHERE AMS_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMS_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMS_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AMPARO RN-NEW-60] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_AMPARO_NO_EXISTE, 'El amparo no existe en el siniestro', 'RN-NEW-60', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AMPARO RN-NEW-60] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AMPARO;

  /*
   * RN-NEW-93
   * Inserta el concepto de valor actual del contexto con lista de columnas y totales del concepto.
   * VSN_FCHA_DSDE y VSN_FCHA_HSTA no se escriben hasta que el aprobador lo confirme (D-09).
   * Origen: Commit implicito del bloque VSN
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_INSERTAR_CONCEPTO_VALOR RN-NEW-93] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-93', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    INSERT INTO VLRES_SNSTROS
      (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_PRDOS,
       VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION)
    VALUES
      (V_CON.CNCPTO_VLOR, P_CTX.SNA_NMRO_SNSTRO, P_CTX.AMS_CDGO_AMPRO, P_CTX.SNA_RAM_CDGO,
       C_LQDCION_VALOR, V_CON.PRDOS, NVL(V_CON.VSN_VLOR_AVSDO, 0), NVL(V_CON.VSN_VLOR_CNSTTDO, 0),
       P_CTX.SNA_FCHA_AVSO, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO, SYSDATE);
    P_CTX.CONCEPTOS(V_IDX).EXISTE := 'S';
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_CONCEPTO_VALOR RN-NEW-93] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_CONCEPTO_VALOR;

  /*
   * RN-NEW-94
   * Actualiza periodos, valor avisado, valor constituido y fecha de modificacion del concepto actual.
   * Origen: Commit implicito del bloque VSN
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_ACTUALIZAR_CONCEPTO_VALOR RN-NEW-94] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-94', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    UPDATE VLRES_SNSTROS
       SET VSN_PRDOS         = V_CON.PRDOS,
           VSN_VLOR_AVSDO    = NVL(V_CON.VSN_VLOR_AVSDO, 0),
           VSN_VLOR_CNSTTDO  = NVL(V_CON.VSN_VLOR_CNSTTDO, 0),
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND VSN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = V_CON.CNCPTO_VLOR;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_CONCEPTO_VALOR RN-NEW-94] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no existe en el siniestro', 'RN-NEW-94', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_CONCEPTO_VALOR RN-NEW-94] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_CONCEPTO_VALOR;

  /*
   * RN-NEW-95
   * Borra la fila del concepto en VLRES_SNSTROS por ramo, amparo, siniestro y concepto de la entrada.
   * Origen: Commit implicito del bloque VSN, KEY-DELREC (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    DELETE FROM VLRES_SNSTROS
     WHERE VSN_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
       AND VSN_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO
       AND VSN_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = P_ENTRADA.P_CNCPTO_VLOR;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ELIMINAR_CONCEPTO_VALOR RN-NEW-95] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_CONCEPTO_NO_EXISTE, 'El concepto no existe en el siniestro', 'RN-NEW-95', P_RES);
      RETURN;
    END IF;
    P_CTX.CONCEPTO_BORRADO := P_ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ELIMINAR_CONCEPTO_VALOR RN-NEW-95] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ELIMINAR_CONCEPTO_VALOR;

  /*
   * RN-183-A
   * Borra la deuda del concepto con FU_BORRA_CONCEPTO_DEUDA (si devuelve FALSE rechaza). Con RE01 reinicia
   * el desfase de la deuda. Resta avisado y constituido del concepto en el amparo y en el aviso.
   * Los valores previos se leen de VLRES_SNSTROS si la fila existe; si no, se usan los salvados en SVE_*.
   * Origen: KEY-DELREC (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
    V_AVSDO   NUMBER;
    V_CNSTTDO NUMBER;
  BEGIN
    BEGIN
      SELECT VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO
        INTO V_AVSDO, V_CNSTTDO
        FROM VLRES_SNSTROS
       WHERE VSN_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
         AND VSN_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO
         AND VSN_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = P_ENTRADA.P_CNCPTO_VLOR;
      P_CTX.SVE_VSN_VLOR_AVSDO   := V_AVSDO;
      P_CTX.SVE_VSN_VLOR_CNSTTDO := V_CNSTTDO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('BORRAR_CONCEPTO', 'fila ya borrada, se usan los valores salvados');
    END;
    PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] ANTES FU_BORRA_CONCEPTO_DEUDA');
    IF NOT FU_BORRA_CONCEPTO_DEUDA(P_ENTRADA.P_RAM_CDGO, P_ENTRADA.P_CDGO_AMPRO, P_ENTRADA.P_NMRO_SNSTRO,
                                   P_ENTRADA.P_NMRO_SLCTUD, P_ENTRADA.P_CNCPTO_VLOR) THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] rama IF NOT FU_BORRA_CONCEPTO_DEUDA(P_ENTRADA.P_RAM_CDGO, P_ENTRADA.P_CDGO_AMPRO, P_ENTRADA.P_NMRO_SNSTRO, P_ENTRAD...');
      PRC_SET_ERROR(C_ERR_BORRAR_DEUDA_CONCEPTO, 'No se Pudo Borrar la Deuda', 'RN-183-A', P_RES);
      RETURN;
    END IF;
    PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] DESPUES FU_BORRA_CONCEPTO_DEUDA (resultado ya evaluado en el IF)');
    IF P_ENTRADA.P_CNCPTO_VLOR = C_CONCEPTO_RECUP_CANON THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] rama IF P_ENTRADA.P_CNCPTO_VLOR = C_CONCEPTO_RECUP_CANON');
      UPDATE DDAS_VGNTES_ARRNDMNTOS
         SET DVA_DIAS_DSFSE = 0,
             DVA_VLOR_DSFSE = 0
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
      P_CTX.DVA_DIAS_DSFSE := 0;
      P_CTX.DVA_VLOR_DSFSE := 0;
    END IF;
    UPDATE AMPROS_SNSTROS
       SET AMS_VLOR_AVSDO   = AMS_VLOR_AVSDO - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0),
           AMS_VLOR_CNSTTDO = AMS_VLOR_CNSTTDO - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0)
     WHERE AMS_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND AMS_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO
       AND AMS_CDGO_AMPRO  = P_ENTRADA.P_CDGO_AMPRO;
    UPDATE AVSOS_SNSTROS
       SET SNA_VLOR_AVSDO   = SNA_VLOR_AVSDO - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0),
           SNA_VLOR_CNSTTDO = SNA_VLOR_CNSTTDO - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0)
     WHERE SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
    P_CTX.AMS_VLOR_AVSDO   := NVL(P_CTX.AMS_VLOR_AVSDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0);
    P_CTX.AMS_VLOR_CNSTTDO := NVL(P_CTX.AMS_VLOR_CNSTTDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0);
    P_CTX.SNA_VLOR_AVSDO   := NVL(P_CTX.SNA_VLOR_AVSDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_AVSDO, 0);
    P_CTX.SNA_VLOR_CNSTTDO := NVL(P_CTX.SNA_VLOR_CNSTTDO, 0) - NVL(P_CTX.SVE_VSN_VLOR_CNSTTDO, 0);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES;

  /*
   * RN-041, RN-234-A, RN-234-B
   * Anulacion logica: el aviso pasa a estado 06 y pago 02; la deuda pasa a estado 04 con usuario y fecha.
   * Si un UPDATE no afecta filas se corta con error.
   * Origen: ON-DELETE (SNA), ANULAR_SINIESTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE AVSOS_SNSTROS
       SET SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_ANULADO,
           SNA_ESTDO_PGO    = C_ESTDO_PGO_ANULADO
     WHERE SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_NMRO_PLZA   = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA)
       AND SNA_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ANULAR_AVISO_Y_DEUDA RN-041, RN-234-A, RN-234-B] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular el siniestro', 'RN-234-A', P_RES);
      RETURN;
    END IF;
    P_CTX.SNA_ESTDO_SNSTRO := C_ESTDO_SNSTRO_ANULADO;
    P_CTX.SNA_ESTDO_PGO    := C_ESTDO_PGO_ANULADO;
    UPDATE DDAS_VGNTES_ARRNDMNTOS
       SET DVA_ESTDO         = C_ESTDO_DEUDA_ANULADA,
           DVA_USRIO         = P_ENTRADA.P_USUARIO,
           DVA_FCHA_MDFCCION = SYSDATE
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ANULAR_AVISO_Y_DEUDA RN-041, RN-234-A, RN-234-B] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular la deuda', 'RN-234-B', P_RES);
      RETURN;
    END IF;
    P_CTX.DVA_ESTDO := C_ESTDO_DEUDA_ANULADA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ANULAR_AVISO_Y_DEUDA RN-041, RN-234-A, RN-234-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ANULAR_AVISO_Y_DEUDA;

  /*
   * RN-234-C, RN-234-D, RN-047
   * Anulacion en cascada: el caso de cobranza pasa a 03 y las liquidaciones del siniestro a 02.
   * Sin fila de cobranza se corta con error; las liquidaciones no validan filas afectadas.
   * Los pasos previos se deshacen con el ROLLBACK de la operacion.
   * Origen: ANULAR_SINIESTRO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                P_RES IN OUT T_RESULTADO) IS
  BEGIN
    UPDATE CASOS_CBRNZA
       SET CSC_ESTDO_CBRANZA = C_ESTDO_COBRANZA_ANULADA,
           CSC_USRIO         = P_ENTRADA.P_USUARIO,
           CSC_FCHA_MDFCCION = SYSDATE
     WHERE CSC_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND CSC_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES RN-234-C, RN-234-D, RN-047] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_ANULACION_FALLIDA, 'Error al anular el caso en cobranza', 'RN-234-C', P_RES);
      RETURN;
    END IF;
    UPDATE LQDCNES_DTLLE
       SET LQT_ESTDO_LQDCION = C_ESTDO_LQDCION_ANULADA,
           LQT_USER          = P_ENTRADA.P_USUARIO,
           LQT_FCHA_MDFCCION = SYSDATE
     WHERE LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND LQT_FCHA_MRA    = P_ENTRADA.P_FCHA_MRA
       AND LQT_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND LQT_RAM_CDGO    = P_ENTRADA.P_RAM_CDGO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES RN-234-C, RN-234-D, RN-047] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES;

  /*
   * RN-078-B, RN-202
   * Upsert del concepto RE01 del amparo 01: avisado = DVA_VLOR_DSFSE y periodos = dias/30 sin redondeo,
   * tanto en el UPDATE como en el INSERT (D-14). Asigna el consecutivo si el siniestro aun no lo tiene.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE), INSERTAR_RECUPERACION
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_PRDOS NUMBER := NVL(P_CTX.DVA_DIAS_DSFSE, 0) / C_DIAS_MES_COMERCIAL;
  BEGIN
    IF P_CTX.SNA_NMRO_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202] rama IF P_CTX.SNA_NMRO_SNSTRO IS NULL');
      PRC_TRZ('ANTES   PRC_ASIGNAR_CONSECUTIVO RN-033, RN-204');
      PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ASIGNAR_CONSECUTIVO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF P_RES.CODIGO <> C_OK THEN
        PRC_TRZ('[PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202] rama IF P_RES.CODIGO <> C_OK');
        RETURN;
      END IF;
    END IF;
    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO    = NVL(P_CTX.DVA_VLOR_DSFSE, 0),
           VSN_PRDOS         = V_PRDOS,
           VSN_USRIO         = P_ENTRADA.P_USUARIO,
           VSN_FCHA_MDFCCION = SYSDATE
     WHERE VSN_CNCPTO_VLOR = C_CONCEPTO_RECUP_CANON
       AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CDGO_AMPRO  = C_AMPARO_BASICO
       AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202] rama IF SQL%ROWCOUNT = 0');
      INSERT INTO VLRES_SNSTROS
        (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
         VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
      VALUES
        (C_CONCEPTO_RECUP_CANON, P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, P_CTX.SNA_RAM_CDGO,
         C_LQDCION_VALOR, NVL(P_CTX.DVA_VLOR_DSFSE, 0), 0, SYSDATE, C_ESTDO_VALOR_INICIAL,
         P_ENTRADA.P_USUARIO, SYSDATE, V_PRDOS);
      IF SQL%ROWCOUNT = 0 THEN
        PRC_TRZ('[PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202] rama IF SQL%ROWCOUNT = 0');
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                      'RN-078-B', P_RES);
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RE01_DESDE_DESFASE;

  /*
   * RN-079-B
   * Upsert de RE01 y RE02 en VLRES_SNSTROS del amparo 01: valor avisado = (dias/30) * valor del canon o la cuota
   * del riesgo vigente y periodos = dias/30. UPDATE y, si no hay fila, INSERT con la fila completa.
   * Origen: CALCULAR_DESFASE
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    CURSOR C_BASE IS
      SELECT R.RVL_CNCPTO_VLOR, R.RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR R
       WHERE R.RVL_NMRO_ITEM    = P_ENTRADA.P_NMRO_SLCTUD
         AND R.RVL_CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)
         AND R.RVL_CDGO_AMPRO   = C_AMPARO_BASICO
         AND R.RVL_RAM_CDGO     = P_CTX.SNA_RAM_CDGO;
    V_PRDOS NUMBER := NVL(P_CTX.DVA_DIAS_DSFSE, 0) / C_DIAS_MES_COMERCIAL;
    V_VALOR NUMBER;
    V_REC   VARCHAR2(4);
  BEGIN
    FOR V_FILA IN C_BASE LOOP
      V_REC   := CASE V_FILA.RVL_CNCPTO_VLOR WHEN C_CONCEPTO_CANON THEN C_CONCEPTO_RECUP_CANON
                                             ELSE C_CONCEPTO_RECUP_CUOTA END;
      V_VALOR := V_PRDOS * V_FILA.RVL_VLOR;
      UPDATE VLRES_SNSTROS
         SET VSN_VLOR_AVSDO    = V_VALOR,
             VSN_PRDOS         = V_PRDOS,
             VSN_USRIO         = P_ENTRADA.P_USUARIO,
             VSN_FCHA_MDFCCION = SYSDATE
       WHERE VSN_CNCPTO_VLOR = V_REC
         AND VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VSN_CDGO_AMPRO  = C_AMPARO_BASICO
         AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO;
      IF SQL%ROWCOUNT = 0 THEN
        PRC_TRZ('[PRC_UPSERT_RECUPERACION_CONCEPTOS RN-079-B] rama IF SQL%ROWCOUNT = 0');
        INSERT INTO VLRES_SNSTROS
          (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
           VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
        VALUES
          (V_REC, P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, P_CTX.SNA_RAM_CDGO, C_LQDCION_VALOR, V_VALOR,
           0, SYSDATE, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO, SYSDATE, V_PRDOS);
        IF SQL%ROWCOUNT = 0 THEN
          PRC_TRZ('[PRC_UPSERT_RECUPERACION_CONCEPTOS RN-079-B] rama IF SQL%ROWCOUNT = 0');
          PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                        'RN-079-B', P_RES);
          RETURN;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_CONCEPTOS RN-079-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RECUPERACION_CONCEPTOS;

  /*
   * RN-080
   * Refleja RE01 y RE02 del siniestro en VLRES_DDAS para que el recibo de caja los despliegue.
   * UPDATE por solicitud, mora, concepto, siniestro y amparo 01; si no hay fila inserta con origen G y pagos 0.
   * Origen: CALCULAR_DESFASE
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    CURSOR C_REC IS
      SELECT V.VSN_CNCPTO_VLOR, V.VSN_VLOR_AVSDO
        FROM VLRES_SNSTROS V
       WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND V.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND V.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
         AND V.VSN_CNCPTO_VLOR IN (C_CONCEPTO_RECUP_CANON, C_CONCEPTO_RECUP_CUOTA);
  BEGIN
    FOR V_FILA IN C_REC LOOP
      UPDATE VLRES_DDAS
         SET VLD_VLOR_CNSTTDO  = V_FILA.VSN_VLOR_AVSDO,
             VLD_USRIO         = P_ENTRADA.P_USUARIO,
             VLD_FCHA_MDFCCION = SYSDATE
       WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND VLD_CNCPTO_VLOR = V_FILA.VSN_CNCPTO_VLOR
         AND VLD_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VLD_CDGO_AMPRO  = C_AMPARO_BASICO;
      IF SQL%ROWCOUNT = 0 THEN
        PRC_TRZ('[PRC_REFLEJAR_RECUPERACION_EN_DEUDA RN-080] rama IF SQL%ROWCOUNT = 0');
        INSERT INTO VLRES_DDAS
          (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
           VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
           VLD_ORGEN, VLD_NMRO_PGOS)
        VALUES
          (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_CTX.SNA_RAM_CDGO, V_FILA.VSN_CNCPTO_VLOR,
           P_CTX.SNA_NMRO_SNSTRO, C_AMPARO_BASICO, 0, V_FILA.VSN_VLOR_AVSDO, 0, P_ENTRADA.P_USUARIO,
           SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_RECUPERACION);
        IF SQL%ROWCOUNT = 0 THEN
          PRC_TRZ('[PRC_REFLEJAR_RECUPERACION_EN_DEUDA RN-080] rama IF SQL%ROWCOUNT = 0');
          PRC_SET_ERROR(C_ERR_PERSISTENCIA_DESFASE, 'No se pudo ingresar el valor por recuperacion.',
                        'RN-080', P_RES);
          RETURN;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_REFLEJAR_RECUPERACION_EN_DEUDA RN-080] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_REFLEJAR_RECUPERACION_EN_DEUDA;

  /*
   * RN-148, RN-149
   * Inserta en AMNTOS_SNSTROS el ajuste del canon (01) y de la cuota (02) del ramo de configuracion,
   * amparo 01, cuando la validacion marco diferencia. La fecha del aumento es la mora a las 09:08:06.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_FECHA DATE;
    V_OBS_CANON CONSTANT VARCHAR2(200) :=
      'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.';
    V_OBS_CUOTA CONSTANT VARCHAR2(200) :=
      'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.';
  BEGIN
    IF P_CTX.HAY_AJUSTE_CANON <> 'S' AND P_CTX.HAY_AJUSTE_CUOTA <> 'S' THEN
      PRC_TRZ('[PRC_INSERTAR_AJUSTE_CANON_CUOTA RN-148, RN-149] rama IF P_CTX.HAY_AJUSTE_CANON <> ''S'' AND P_CTX.HAY_AJUSTE_CUOTA <> ''S''');
      RETURN;
    END IF;
    V_FECHA := TO_DATE(TO_CHAR(P_CTX.FCHA_MRA, 'DD/MM/YYYY') || ' 09:08:06', 'DD/MM/YYYY HH24:MI:SS');
    IF P_CTX.HAY_AJUSTE_CANON = 'S' THEN
      PRC_TRZ('[PRC_INSERTAR_AJUSTE_CANON_CUOTA RN-148, RN-149] rama IF P_CTX.HAY_AJUSTE_CANON = ''S''');
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR,
         AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, C_CNF_RAMO, C_AMPARO_BASICO, V_FECHA, C_CONCEPTO_CANON,
         P_CTX.AJUSTE_CANON_DIF, 0, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_ENTRADA.P_USUARIO,
         V_FECHA, V_OBS_CANON);
    END IF;
    IF P_CTX.HAY_AJUSTE_CUOTA = 'S' THEN
      PRC_TRZ('[PRC_INSERTAR_AJUSTE_CANON_CUOTA RN-148, RN-149] rama IF P_CTX.HAY_AJUSTE_CUOTA = ''S''');
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR,
         AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, C_CNF_RAMO, C_AMPARO_BASICO, V_FECHA, C_CONCEPTO_CUOTA,
         P_CTX.AJUSTE_CUOTA_DIF, 0, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, P_ENTRADA.P_USUARIO,
         V_FECHA, V_OBS_CUOTA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_AJUSTE_CANON_CUOTA RN-148, RN-149] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AJUSTE_CANON_CUOTA;

  /*
   * RN-154
   * Si se inserto ajuste de canon o de cuota, suma a VLD_VLOR_CNSTTDO del concepto 01 o 02 la diferencia
   * multiplicada por los periodos del concepto en VLRES_SNSTROS.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.HAY_AJUSTE_CANON = 'S' THEN
      PRC_TRZ('[PRC_AJUSTAR_DEUDA_CANON_CUOTA RN-154] rama IF P_CTX.HAY_AJUSTE_CANON = ''S''');
      UPDATE VLRES_DDAS D
         SET D.VLD_VLOR_CNSTTDO = D.VLD_VLOR_CNSTTDO
                                + (NVL(P_CTX.AJUSTE_CANON_DIF, 0)
                                   * NVL((SELECT S.VSN_PRDOS
                                            FROM VLRES_SNSTROS S
                                           WHERE S.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
                                             AND S.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
                                             AND S.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
                                             AND S.VSN_CNCPTO_VLOR = C_CONCEPTO_CANON), 0))
       WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND D.VLD_CNCPTO_VLOR = C_CONCEPTO_CANON;
    END IF;
    IF P_CTX.HAY_AJUSTE_CUOTA = 'S' THEN
      PRC_TRZ('[PRC_AJUSTAR_DEUDA_CANON_CUOTA RN-154] rama IF P_CTX.HAY_AJUSTE_CUOTA = ''S''');
      UPDATE VLRES_DDAS D
         SET D.VLD_VLOR_CNSTTDO = D.VLD_VLOR_CNSTTDO
                                + (NVL(P_CTX.AJUSTE_CUOTA_DIF, 0)
                                   * NVL((SELECT S.VSN_PRDOS
                                            FROM VLRES_SNSTROS S
                                           WHERE S.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
                                             AND S.VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
                                             AND S.VSN_CDGO_AMPRO  = C_AMPARO_BASICO
                                             AND S.VSN_CNCPTO_VLOR = C_CONCEPTO_CUOTA), 0))
       WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
         AND D.VLD_CNCPTO_VLOR = C_CONCEPTO_CUOTA;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_AJUSTAR_DEUDA_CANON_CUOTA RN-154] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_AJUSTAR_DEUDA_CANON_CUOTA;

  /*
   * RN-NEW-96, RN-NEW-99
   * Reconstruye la deuda de valores (FU_ACTUALIZA_DEUDA): suma lo pagado por el afianzado, borra de VLRES_DDAS
   * los conceptos sin recibo (cuyo estado de cuenta no es D) y hace upsert por concepto del siniestro.
   * El valor de la deuda de cada concepto sigue las reglas de la forma (D-17). Usa el usuario de entrada.
   * Origen: FU_ACTUALIZA_DEUDA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VALORES IS
      SELECT V.VSN_NMRO_SNSTRO, V.VSN_CNCPTO_VLOR, V.VSN_CDGO_AMPRO, V.VSN_RAM_CDGO,
             V.VSN_VLOR_CNSTTDO, V.VSN_VLOR_AVSDO, P.VPR_TPO_VLOR
        FROM AVSOS_SNSTROS A
       INNER JOIN VLRES_SNSTROS V ON V.VSN_NMRO_SNSTRO = A.SNA_NMRO_SNSTRO
       INNER JOIN VLRES_PRDCTO P ON P.VPR_RAM_CDGO = V.VSN_RAM_CDGO AND P.VPR_CDGO = V.VSN_CNCPTO_VLOR
       WHERE A.SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA
         AND NOT EXISTS (SELECT 1
                           FROM ESTADO_CTA_RCBOS E
                          INNER JOIN PRDCTO_RCDO R ON R.PRC_CNCPTO_RCDO = E.EST_CDGO_CNCPTO
                          WHERE E.EST_SLCTUD    = A.SNA_NMRO_ITEM
                            AND E.EST_FCHA_MRA  = A.SNA_FCHA_SNSTRO
                            AND R.PRC_CNCPTO_VLOR = V.VSN_CNCPTO_VLOR)
       ORDER BY P.VPR_TPO_VLOR DESC, V.VSN_CNCPTO_VLOR;
    V_ESTDO_CNTA_D CONSTANT VARCHAR2(1) := 'D';
    V_TOTAL_PGDO   NUMBER := 0;
    V_VALOR        NUMBER;
    V_PGDO         NUMBER;
  BEGIN
    SELECT NVL(SUM(VLD_VLOR_PGDO_AFNZDO), 0)
      INTO V_TOTAL_PGDO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA;
    DELETE FROM VLRES_DDAS D
     WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
       AND D.VLD_CNCPTO_VLOR NOT IN (SELECT P.VPR_CDGO FROM VLRES_PRDCTO P
                                      WHERE P.VPR_ESTDO_CNTA = V_ESTDO_CNTA_D)
       AND NOT EXISTS (SELECT 1
                         FROM ESTADO_CTA_RCBOS E
                        INNER JOIN PRDCTO_RCDO R ON R.PRC_CNCPTO_RCDO = E.EST_CDGO_CNCPTO
                        WHERE E.EST_SLCTUD    = D.VLD_NMRO_SLCTUD
                          AND E.EST_FCHA_MRA  = D.VLD_FCHA_MRA
                          AND R.PRC_CNCPTO_VLOR = D.VLD_CNCPTO_VLOR);
    FOR V_FILA IN C_VALORES LOOP
      IF V_FILA.VSN_VLOR_CNSTTDO <> 0 THEN
        PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama IF V_FILA.VSN_VLOR_CNSTTDO <> 0');
        IF V_FILA.VSN_CDGO_AMPRO <> C_AMPARO_BASICO THEN
          PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama IF V_FILA.VSN_CDGO_AMPRO <> C_AMPARO_BASICO');
          V_VALOR := LEAST(V_FILA.VSN_VLOR_AVSDO, V_FILA.VSN_VLOR_CNSTTDO);
        ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
          PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION');
          V_VALOR := V_FILA.VSN_VLOR_AVSDO;
        ELSE
          PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama ELSE de IF V_FILA.VSN_CDGO_AMPRO <> C_AMPARO_BASICO');
          V_VALOR := V_FILA.VSN_VLOR_CNSTTDO;
        END IF;
      ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama ELSIF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION');
        V_VALOR := V_FILA.VSN_VLOR_AVSDO;
      ELSE
        PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama ELSE de IF V_FILA.VSN_VLOR_CNSTTDO <> 0');
        V_VALOR := 0;
      END IF;
      V_PGDO := LEAST(V_TOTAL_PGDO, V_VALOR);
      V_TOTAL_PGDO := V_TOTAL_PGDO - V_PGDO;
      IF V_VALOR > 0 THEN
        PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama IF V_VALOR > 0');
        UPDATE VLRES_DDAS
           SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + V_VALOR
         WHERE VLD_RAM_CDGO    = V_FILA.VSN_RAM_CDGO
           AND VLD_CDGO_AMPRO  = V_FILA.VSN_CDGO_AMPRO
           AND VLD_NMRO_SNSTRO = V_FILA.VSN_NMRO_SNSTRO
           AND VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
           AND VLD_CNCPTO_VLOR = V_FILA.VSN_CNCPTO_VLOR;
        IF SQL%ROWCOUNT = 0 THEN
          PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama IF SQL%ROWCOUNT = 0');
          INSERT INTO VLRES_DDAS
            (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
             VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
             VLD_ORGEN, VLD_NMRO_PGOS)
          VALUES
            (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_FILA.VSN_RAM_CDGO, V_FILA.VSN_CNCPTO_VLOR,
             V_FILA.VSN_NMRO_SNSTRO, V_FILA.VSN_CDGO_AMPRO, 0, V_VALOR, V_PGDO, P_ENTRADA.P_USUARIO,
             SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_CONCEPTO);
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_RECONSTRUIR_DEUDA_VALORES;

  /*
   * RN-NEW-100, RN-152, RN-151
   * Tras reconstruir la deuda debe existir al menos una fila en VLRES_DDAS de la solicitud y la mora
   * de la operacion (parametros, no items de pantalla).
   * Origen: FU_ACTUALIZA_DEUDA, KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_NUMERO NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND VLD_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF NVL(V_NUMERO, 0) = 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_DEUDA_GENERADA RN-NEW-100, RN-152, RN-151] rama IF NVL(V_NUMERO, 0) = 0');
      PRC_SET_ERROR(C_ERR_DEUDA_NO_GENERADA,
                    'No se creo la deuda del siniestro. Consulte al administrador del sistema.',
                    'RN-152', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_VERIFICAR_DEUDA_GENERADA RN-NEW-100, RN-152, RN-151] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_VERIFICAR_DEUDA_GENERADA;

  /*
   * RN-150
   * Tras persistir, la cabecera de la deuda y el aviso deben existir. Si falta alguno rechaza
   * con un mensaje sin texto del servidor.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    V_DEUDA NUMBER;
    V_AVISO NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_DEUDA
      FROM DDAS_VGNTES_ARRNDMNTOS
     WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.FCHA_MRA;
    SELECT COUNT(*)
      INTO V_AVISO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    IF V_DEUDA = 0 OR V_AVISO = 0 THEN
      PRC_TRZ('[PRC_VERIFICAR_AVISO_CREADO RN-150] rama IF V_DEUDA = 0 OR V_AVISO = 0');
      P_CTX.AVISO_CREADO := 'N';
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error creando el aviso del siniestro.', 'RN-150', P_RES);
    ELSE
      PRC_TRZ('[PRC_VERIFICAR_AVISO_CREADO RN-150] rama ELSE de IF V_DEUDA = 0 OR V_AVISO = 0');
      P_CTX.AVISO_CREADO := 'S';
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_VERIFICAR_AVISO_CREADO RN-150] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_VERIFICAR_AVISO_CREADO;

  /*
   * RN-178
   * Todo concepto del siniestro en VLRES_SNSTROS debe tener fila en VLRES_DDAS (solicitud, mora y concepto).
   * Si falta se inserta: valor constituido si el estado de cuenta del producto es S, avisado en los demas;
   * pagos en 0, origen G y VLD_NMRO_PGOS = 2.
   * Origen: POST-INSERT (VSN), KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                                 P_RES IN OUT T_RESULTADO) IS
    V_ESTDO_CNTA_S CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    INSERT INTO VLRES_DDAS
      (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO,
       VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION,
       VLD_ORGEN, VLD_NMRO_PGOS)
    SELECT P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V.VSN_RAM_CDGO, V.VSN_CNCPTO_VLOR, V.VSN_NMRO_SNSTRO,
           V.VSN_CDGO_AMPRO, 0,
           CASE WHEN EXISTS (SELECT 1 FROM VLRES_PRDCTO P
                              WHERE P.VPR_CDGO = V.VSN_CNCPTO_VLOR
                                AND P.VPR_ESTDO_CNTA = V_ESTDO_CNTA_S)
                THEN V.VSN_VLOR_CNSTTDO ELSE V.VSN_VLOR_AVSDO END,
           0, P_ENTRADA.P_USUARIO, SYSDATE, C_ORIGEN_DEUDA_GENERADA, C_NMRO_PGOS_FALTANTE
      FROM VLRES_SNSTROS V
     WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND NOT EXISTS (SELECT 1 FROM VLRES_DDAS D
                        WHERE D.VLD_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
                          AND D.VLD_FCHA_MRA    = P_CTX.FCHA_MRA
                          AND D.VLD_CNCPTO_VLOR = V.VSN_CNCPTO_VLOR);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_VALORES_DEUDA_FALTANTES RN-178] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_VALORES_DEUDA_FALTANTES;

  /*
   * RN-173-A, RN-173-B
   * Recuperacion mensual de un concepto tipo S con avisado mayor al constituido en aviso normal:
   * upsert del concepto base (VPR_VLOR_BSE) con liquidacion 02 y AMN_VLOR_FRA del aumento del concepto.
   * Si el concepto ya existia hace UPDATE y, si no hay fila, INSERT; si es nuevo hace INSERT directo.
   * Origen: POST-UPDATE (VSN), POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON   T_CONCEPTO_CTX;
    V_DIF   NUMBER;
    V_FILAS PLS_INTEGER := 0;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-173-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.TPO_VLOR <> C_TPO_VLOR_SINIESTRO OR NVL(V_CON.DRV_VLOR_AVSDO, 0) <= NVL(V_CON.DRV_VLOR_CNSTTDO, 0)
       OR P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO IS NOT NULL THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama IF V_CON.TPO_VLOR <> C_TPO_VLOR_SINIESTRO OR NVL(V_CON.DRV_VLOR_AVSDO, 0) <= NVL(V_CON.DRV_VLOR_CNSTTDO, 0) OR...');
      RETURN;
    END IF;
    IF V_CON.VLOR_BSE IS NULL THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama IF V_CON.VLOR_BSE IS NULL');
      PRC_SET_ERROR(C_ERR_SIN_RECUPERACION_MENSUAL,
                    'No Existe el Concepto de Recuperacion Mensual para ' || V_CON.DSCRPCION, 'RN-173-A', P_RES);
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama ELSIF NVL(V_CON.PRDOS, 0) <= 0');
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-173-B', P_RES);
      RETURN;
    END IF;
    V_DIF := NVL(V_CON.VSN_VLOR_AVSDO, 0) - NVL(V_CON.VSN_VLOR_CNSTTDO, 0);
    IF V_CON.EXISTE = 'S' THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama IF V_CON.EXISTE = ''S''');
      UPDATE VLRES_SNSTROS
         SET VSN_VLOR_AVSDO   = V_DIF,
             VSN_VLOR_CNSTTDO = V_DIF
       WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = V_CON.VLOR_BSE
         AND VSN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
         AND VSN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND VSN_LQDCION     = C_LQDCION_VALOR;
      V_FILAS := SQL%ROWCOUNT;
    END IF;
    IF V_FILAS = 0 THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama IF V_FILAS = 0');
      INSERT INTO VLRES_SNSTROS
        (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO,
         VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
      VALUES
        (V_CON.VLOR_BSE, P_CTX.SNA_NMRO_SNSTRO, P_CTX.AMS_CDGO_AMPRO, P_CTX.SNA_RAM_CDGO, C_LQDCION_VALOR,
         V_DIF, V_DIF / V_CON.PRDOS, P_CTX.SNA_FCHA_AVSO, C_ESTDO_VALOR_INICIAL, P_ENTRADA.P_USUARIO,
         SYSDATE, V_CON.PRDOS);
    END IF;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR_FRA = V_DIF / V_CON.PRDOS
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_UPSERT_RECUPERACION_MENSUAL;

  /*
   * RN-174-A, RN-175
   * Los conceptos 01 y 02 se registran en AMNTOS_SNSTROS. Si hay dos valores distintos y distintos de cero
   * (VLOR1 y VLOR2) el aviso se marca de aumento y se inserta el aumento del mes 1 con VLOR2; con 2 periodos se
   * inserta tambien el mes 2 con VLOR1 - VLOR2. En otro caso se inserta una fila con constituido / periodos.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-174-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama IF V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)');
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama ELSIF NVL(V_CON.PRDOS, 0) <= 0');
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-175', P_RES);
      RETURN;
    END IF;
    IF V_CON.VLOR1 IS NOT NULL AND V_CON.VLOR2 IS NOT NULL AND V_CON.VLOR1 <> V_CON.VLOR2
       AND V_CON.VLOR1 <> 0 AND V_CON.VLOR2 <> 0 THEN
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama IF V_CON.VLOR1 IS NOT NULL AND V_CON.VLOR2 IS NOT NULL AND V_CON.VLOR1 <> V_CON.VLOR2 AND V_CON.VLOR1 <> 0 AND...');
      P_CTX.SNA_DSCRPCION_ESTDO := C_DSCRPCION_AUMENTO;
      P_CTX.AVISO_AUMENTO       := 'S';
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
         AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, P_CTX.FCHA_MRA,
         P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR, V_CON.VLOR2, 0,
         P_ENTRADA.P_USUARIO, P_CTX.FCHA_MRA);
      IF V_CON.PRDOS = C_MAX_PERIODOS_INDEMNIZABLES THEN
        PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama IF V_CON.PRDOS = C_MAX_PERIODOS_INDEMNIZABLES');
        INSERT INTO AMNTOS_SNSTROS
          (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
           AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
        VALUES
          (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, ADD_MONTHS(P_CTX.FCHA_MRA, 1),
           P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR, V_CON.VLOR1 - V_CON.VLOR2, 0,
           P_ENTRADA.P_USUARIO, ADD_MONTHS(P_CTX.FCHA_MRA, 1));
      END IF;
    ELSE
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama ELSE de IF V_CON.VLOR1 IS NOT NULL AND V_CON.VLOR2 IS NOT NULL AND V_CON.VLOR1 <> V_CON.VLOR2 AND V_CON.VLOR1 <> 0 AND...');
      INSERT INTO AMNTOS_SNSTROS
        (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA,
         AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
      VALUES
        (P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, P_CTX.AMS_CDGO_AMPRO, P_CTX.FCHA_MRA,
         P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_CON.CNCPTO_VLOR,
         NVL(V_CON.VSN_VLOR_CNSTTDO, 0) / V_CON.PRDOS, 0, P_ENTRADA.P_USUARIO, P_CTX.FCHA_MRA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_AUMENTOS_CONCEPTO;

  /*
   * RN-176-A, RN-176-B
   * Cambio de avisado de un concepto 01 o 02: AMN_VLOR del aumento inicial = menor entre avisado y constituido
   * dividido por los periodos. Con aviso de aumento (marca A) borra ademas el aumento del mes siguiente.
   * No verifica filas afectadas (replica la forma).
   * Origen: POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                               P_RES IN OUT T_RESULTADO) IS
    V_IDX PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON T_CONCEPTO_CTX;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-176-A', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CAMBIO_AVSDO <> 'S' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B] rama IF V_CON.CAMBIO_AVSDO <> ''S'' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)');
      RETURN;
    ELSIF NVL(V_CON.PRDOS, 0) <= 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B] rama ELSIF NVL(V_CON.PRDOS, 0) <= 0');
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'Los periodos deben ser mayores que cero', 'RN-176-B', P_RES);
      RETURN;
    END IF;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR = LEAST(NVL(V_CON.VSN_VLOR_AVSDO, 0), NVL(V_CON.VSN_VLOR_CNSTTDO, 0)) / V_CON.PRDOS
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
    IF P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B] rama IF P_CTX.AVISO_AUMENTO = ''S'' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO');
      DELETE FROM AMNTOS_SNSTROS
       WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
         AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
         AND AMN_FCHA_AMNTO  = ADD_MONTHS(P_CTX.FCHA_MRA, 1)
         AND AMN_CNCPTO      = V_CON.CNCPTO_VLOR;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO;

  /*
   * RN-177
   * Los conceptos RM01 y RM02 actualizan AMN_VLOR_FRA del aumento del canon (01) o de la cuota (02) en aviso normal.
   * Concepto existente: valor avisado. Concepto nuevo: avisado menos constituido.
   * Origen: POST-UPDATE (VSN), POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON   T_CONCEPTO_CTX;
    V_AUM   VARCHAR2(4);
    V_VALOR NUMBER;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_ACTUALIZAR_RECUPERACION_RM RN-177] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-177', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    V_AUM := CASE V_CON.CNCPTO_VLOR WHEN C_CONCEPTO_RECUP_MENSUAL_CANON THEN C_CONCEPTO_CANON
                                    WHEN C_CONCEPTO_RECUP_MENSUAL_CUOTA THEN C_CONCEPTO_CUOTA END;
    IF V_AUM IS NULL OR P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO IS NOT NULL THEN
      PRC_TRZ('[PRC_ACTUALIZAR_RECUPERACION_RM RN-177] rama IF V_AUM IS NULL OR P_CTX.AVISO_AUMENTO = ''S'' OR P_CTX.SNA_DSCRPCION_ESTDO IS NOT NULL');
      RETURN;
    END IF;
    V_VALOR := CASE WHEN V_CON.EXISTE = 'S' THEN NVL(V_CON.VSN_VLOR_AVSDO, 0)
                    ELSE NVL(V_CON.VSN_VLOR_AVSDO, 0) - NVL(V_CON.VSN_VLOR_CNSTTDO, 0) END;
    UPDATE AMNTOS_SNSTROS
       SET AMN_VLOR_FRA = V_VALOR
     WHERE AMN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.SNA_RAM_CDGO
       AND AMN_CDGO_AMPRO  = P_CTX.AMS_CDGO_AMPRO
       AND AMN_FCHA_AMNTO  = P_CTX.FCHA_MRA
       AND AMN_CNCPTO      = V_AUM;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_RECUPERACION_RM RN-177] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_RECUPERACION_RM;

  /*
   * RN-179, RN-180
   * Registra el siniestro nuevo en SNSTROS_NUEVOS (un duplicado se ignora). Si el siniestro ya no tiene
   * conceptos 01 en VLRES_SNSTROS marca el registro como tipo R (recuperacion).
   * Origen: POST-INSERT (VSN), POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_TIPO_NORMAL CONSTANT VARCHAR2(1) := 'S';
    V_TIPO_RECUP  CONSTANT VARCHAR2(1) := 'R';
    V_CONCEPTOS_01 NUMBER;
  BEGIN
    BEGIN
      INSERT INTO SNSTROS_NUEVOS
        (SNV_FCHA_PGO, SNA_NMRO_PLZA, SNV_NMRO_ITEM, SNV_FCHA_MRA, SNV_NMRO_SNSTRO, SNV_RAM_CDGO,
         SNV_CDGO_AMPRO, SNV_TIPO_SNSTRO, SNV_USRIO_CREACION, SNV_FCHA_CREACION)
      VALUES
        (P_CTX.FCHA_PGO, P_CTX.SNA_NMRO_PLZA, P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA,
         P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO, C_AMPARO_BASICO, V_TIPO_NORMAL,
         P_ENTRADA.P_USUARIO, SYSDATE);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        PRC_TRZ('[PRC_REGISTRAR_SINIESTRO_NUEVO RN-179, RN-180] rama EXCEPTION WHEN DUP_VAL_ON_INDEX' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('SNSTROS_NUEVOS', 'registro duplicado ignorado');
    END;
    SELECT COUNT(*)
      INTO V_CONCEPTOS_01
      FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = C_CONCEPTO_CANON;
    IF NVL(V_CONCEPTOS_01, 0) = 0 THEN
      PRC_TRZ('[PRC_REGISTRAR_SINIESTRO_NUEVO RN-179, RN-180] rama IF NVL(V_CONCEPTOS_01, 0) = 0');
      UPDATE SNSTROS_NUEVOS
         SET SNV_TIPO_SNSTRO = V_TIPO_RECUP
       WHERE SNV_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_REGISTRAR_SINIESTRO_NUEVO RN-179, RN-180] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_REGISTRAR_SINIESTRO_NUEVO;

  /*
   * RN-155-A, RN-155-B
   * Lee el responsable de cobro del aviso y el numero de alistamiento (tablas remotas) y actualiza
   * CARPETA_UBICACION con el usuario de entrada. Escribe en otra base dentro de la misma transaccion (D-06).
   * -- PENDIENTE: las columnas de las tablas remotas salen solo del codigo de la forma; un DBA debe confirmarlas.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_ID_RESPONSABLE   AVSOS_SNSTROS.SNA_NMROID_CBRDOR%TYPE;
    V_TIPO_RESPONSABLE AVSOS_SNSTROS.SNA_TPOID_CBRDOR%TYPE;
    V_ALISTAMIENTO     NUMBER;
  BEGIN
    SELECT A.SNA_NMROID_CBRDOR, A.SNA_TPOID_CBRDOR, OA.NUMERO_ALISTAMIENTO
      INTO V_ID_RESPONSABLE, V_TIPO_RESPONSABLE, V_ALISTAMIENTO
      FROM AVSOS_SNSTROS A
     INNER JOIN ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD DE
        ON DE.NUMERO_OBLIGACION = A.SNA_NMRO_ITEM
       AND DE.FECHA_INICIO_SINIESTRO = A.SNA_FCHA_SNSTRO
     INNER JOIN ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD OA
        ON DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA
     WHERE A.SNA_NMRO_ITEM   = P_ENTRADA.P_NMRO_SLCTUD
       AND A.SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    UPDATE ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD
       SET TIPO_ID_RESPONSABLE  = V_TIPO_RESPONSABLE,
           ID_RESPONSABLE       = V_ID_RESPONSABLE,
           USUARIO_MODIFICACION = P_ENTRADA.P_USUARIO,
           FECHA_MODIFICACION   = SYSDATE
     WHERE NUMERO_ALISTAMIENTO = V_ALISTAMIENTO;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_RESPONSABLE_COBRO_ACTUALIZADO, 'INFORMACION ACTUALIZADA', P_CTX);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_COPIAR_RESPONSABLE_COBRO RN-155-A, RN-155-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'No existe el siniestro', 'RN-155-A', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_COPIAR_RESPONSABLE_COBRO RN-155-A, RN-155-B] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('RESPONSABLE_COBRO', 'mas de un alistamiento para la deuda');
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error actualizando la ubicacion del siniestro',
                    'RN-155-B', P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_COPIAR_RESPONSABLE_COBRO RN-155-A, RN-155-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_COPIAR_RESPONSABLE_COBRO;

  /*
   * RN-237-A, RN-237-B, RN-238-A, RN-238-B
   * Lee la ciudad principal de PRMTROS e inserta la direccion de riesgo (tipo R) en DIRECCIONES con el primer
   * arrendatario principal; si no hay principal, con el primer inquilino. Principal usa los 6 primeros caracteres
   * de la referencia; inquilino usa la referencia completa. Un duplicado se ignora.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_TPO_NIT VARCHAR2(1);
    V_REGLA   VARCHAR2(10);
    V_REF     PRMTROS.PAR_RFRNCIA%TYPE;
    V_CODIGO  NUMBER;
    V_I       PLS_INTEGER;
  BEGIN
    IF P_CTX.REQUIERE_DIRECCION <> 'S' OR P_ENTRADA.P_DIRECCION_INMUEBLE IS NULL THEN
      PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama IF P_CTX.REQUIERE_DIRECCION <> ''S'' OR P_ENTRADA.P_DIRECCION_INMUEBLE IS NULL');
      RETURN;
    END IF;
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL AND V_TPO_NIT IS NULL LOOP
      IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_PRINCIPAL THEN
        PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_PRINCIPAL');
        V_TPO_NIT := C_TPO_NIT_PRINCIPAL;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL AND V_TPO_NIT IS NULL LOOP
      IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_INQUILINO THEN
        PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama IF P_CTX.ARRENDATARIOS(V_I).TPO_NIT = C_TPO_NIT_INQUILINO');
        V_TPO_NIT := C_TPO_NIT_INQUILINO;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    IF V_TPO_NIT IS NULL THEN
      PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama IF V_TPO_NIT IS NULL');
      RETURN;
    END IF;
    V_REGLA := CASE V_TPO_NIT WHEN C_TPO_NIT_PRINCIPAL THEN 'RN-237-A' ELSE 'RN-237-B' END;
    SELECT PAR_RFRNCIA
      INTO V_REF
      FROM PRMTROS
     WHERE PAR_MDLO         = C_PARAM_MODULO_CIUDAD
       AND PAR_CDGO         = C_PARAM_CODIGO_CIUDAD
       AND PAR_SUC_CDGO     = P_ENTRADA.P_CDGO_SUCURSAL
       AND PAR_SUC_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA;
    V_CODIGO := CASE V_TPO_NIT WHEN C_TPO_NIT_PRINCIPAL THEN TO_NUMBER(RTRIM(SUBSTR(V_REF, 1, 6)))
                               ELSE TO_NUMBER(V_REF) END;
    INSERT INTO DIRECCIONES
      (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION)
    VALUES
      (P_ENTRADA.P_NMRO_SLCTUD, C_TPO_DIRECCION_RIESGO, P_ENTRADA.P_DIRECCION_INMUEBLE, V_CODIGO,
       P_ENTRADA.P_USUARIO, SYSDATE);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_PARAMETRO_CIUDAD, 'No Se Encontro el Parametro de Ciudad Principal',
                    V_REGLA, P_RES);
    WHEN DUP_VAL_ON_INDEX THEN
      PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama EXCEPTION WHEN DUP_VAL_ON_INDEX' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('DIRECCION_RIESGO', 'direccion duplicada ignorada');
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_INSERTAR_DIRECCION_RIESGO;

  /*
   * RN-NEW-55, RN-239-B, RN-NEW-50
   * Asocia cada arrendatario del contexto a la deuda con INSERT en DDAS_ARRNDTRIOS (lista de columnas).
   * Si ningun arrendatario queda asociado, el siniestro no puede grabarse.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_I      PLS_INTEGER;
    V_NUMERO NUMBER;
    V_ARR    T_ARRENDATARIO_CONSULTA;
  BEGIN
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL LOOP
      V_ARR := P_CTX.ARRENDATARIOS(V_I);
      INSERT INTO DDAS_ARRNDTRIOS
        (DAR_NMRO_SLCTUD, DAR_FCHA_MRA, DAR_TPO_ARRNDTRIO, DAR_TPO_IDNTFCCION, DAR_NMRO_IDNTFCCION,
         DAR_NMRO_PLZA, DAR_CLSE_PLZA, DAR_RAM_CDGO)
      VALUES
        (P_ENTRADA.P_NMRO_SLCTUD, P_CTX.FCHA_MRA, V_ARR.TPO_NIT, V_ARR.TPO_IDNTFCCION,
         V_ARR.NMRO_IDNTFCCION, P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA, P_CTX.SNA_RAM_CDGO);
      IF SQL%ROWCOUNT = 0 THEN
        PRC_TRZ('[PRC_ASOCIAR_ARRENDATARIOS_DEUDA RN-NEW-55, RN-239-B, RN-NEW-50] rama IF SQL%ROWCOUNT = 0');
        PRC_SET_ERROR(C_ERR_PERSISTENCIA_ARRENDATARIOS, 'Error asociando los arrendatarios a la deuda',
                      'RN-NEW-55', P_RES);
        RETURN;
      END IF;
      P_CTX.ARRENDATARIOS_INSERTADOS := NVL(P_CTX.ARRENDATARIOS_INSERTADOS, 0) + 1;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
    SELECT COUNT(*)
      INTO V_NUMERO
      FROM DDAS_ARRNDTRIOS
     WHERE DAR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DAR_FCHA_MRA    = P_CTX.FCHA_MRA;
    IF NVL(V_NUMERO, 0) = 0 THEN
      PRC_TRZ('[PRC_ASOCIAR_ARRENDATARIOS_DEUDA RN-NEW-55, RN-239-B, RN-NEW-50] rama IF NVL(V_NUMERO, 0) = 0');
      PRC_SET_ERROR(C_ERR_SIN_ARRENDATARIOS_DEUDA,
                    'No inserto registros en la tabla deudas de arrendatarios. Verificar Cargue.',
                    'RN-239-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ASOCIAR_ARRENDATARIOS_DEUDA RN-NEW-55, RN-239-B, RN-NEW-50] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ASOCIAR_ARRENDATARIOS_DEUDA;

  /*
   * RN-240-A, RN-240-B, RN-240-C
   * Pide la solicitud a archivo (area 14) en SLCTDES_ENVIAR_AREAS por cada arrendatario. Para arrendatarios
   * vigentes y de retiro solo si el numero de solicitud del arrendatario no es nulo; para los demas
   * (aprobados) se inserta sin comprobarlo, como la forma. Un duplicado se ignora.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ORIGEN_VIGENTE CONSTANT VARCHAR2(1) := 'V';
    V_ORIGEN_RETIRO  CONSTANT VARCHAR2(1) := 'R';
    V_I   PLS_INTEGER;
    V_ARR T_ARRENDATARIO_CONSULTA;
  BEGIN
    V_I := P_CTX.ARRENDATARIOS.FIRST;
    WHILE V_I IS NOT NULL LOOP
      V_ARR := P_CTX.ARRENDATARIOS(V_I);
      IF P_CTX.NMRO_SLCTUD_ARR IS NOT NULL OR NVL(V_ARR.ORIGEN, 'X') NOT IN (V_ORIGEN_VIGENTE, V_ORIGEN_RETIRO) THEN
        PRC_TRZ('[PRC_SOLICITAR_ARCHIVO_SOLICITUD RN-240-A, RN-240-B, RN-240-C] rama IF P_CTX.NMRO_SLCTUD_ARR IS NOT NULL OR NVL(V_ARR.ORIGEN, ''X'') NOT IN (V_ORIGEN_VIGENTE, V_ORIGEN_RETIRO)');
        BEGIN
          INSERT INTO SLCTDES_ENVIAR_AREAS
            (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION)
          VALUES
            (C_AREA_ARCHIVO, P_ENTRADA.P_CDGO_COMPANIA, P_CTX.NMRO_SLCTUD_ARR, P_ENTRADA.P_USUARIO,
             P_ENTRADA.P_USUARIO, SYSDATE);
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            PRC_TRZ('[PRC_SOLICITAR_ARCHIVO_SOLICITUD RN-240-A, RN-240-B, RN-240-C] rama EXCEPTION WHEN DUP_VAL_ON_INDEX' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
            PRC_LOG('ARCHIVO_SOLICITUD', 'peticion duplicada ignorada');
        END;
      END IF;
      V_I := P_CTX.ARRENDATARIOS.NEXT(V_I);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_SOLICITAR_ARCHIVO_SOLICITUD RN-240-A, RN-240-B, RN-240-C] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('ARCHIVO_SOLICITUD', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_ARRENDATARIOS,
                    'Error al hacer la peticion de la solicitud a archivo.', 'RN-240-A', P_RES);
  END PRC_SOLICITAR_ARCHIVO_SOLICITUD;

  /*
   * RN-162, RN-163
   * Si el vencimiento del limite de cobertura es menor o igual a la mora agrega la advertencia y objeta el
   * siniestro con PKG_OBJETAR_SUBSANAR.PRC_OBJETAR. Un mensaje de salida no nulo rechaza la operacion.
   * Origen: KEY-COMMIT (limites de cobertura)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_OBJETAR_POR_LIMITE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                   P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(500);
  BEGIN
    IF P_CTX.FCHA_VNCMNTO_LIMITE IS NULL OR TRUNC(P_CTX.FCHA_VNCMNTO_LIMITE) > TRUNC(P_CTX.FCHA_MRA) THEN
      PRC_TRZ('[PRC_OBJETAR_POR_LIMITE RN-162, RN-163] rama IF P_CTX.FCHA_VNCMNTO_LIMITE IS NULL OR TRUNC(P_CTX.FCHA_VNCMNTO_LIMITE) > TRUNC(P_CTX.FCHA_MRA)');
      RETURN;
    END IF;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_OBJETACION_COBERTURA,
                            'El siniestro quedara Objetado por Cobertura de Indemnizacion..  '
                            || TO_CHAR(P_CTX.FCHA_VNCMNTO_LIMITE, 'DD/MM/YYYY'), P_CTX);
    PRC_TRZ('[PRC_OBJETAR_POR_LIMITE RN-162, RN-163] ANTES   PKG_OBJETAR_SUBSANAR.PRC_OBJETAR');
    PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.SNA_NMRO_SNSTRO, P_CTX.FCHA_MRA,
                                     C_AMPARO_BASICO, C_CNF_RAMO, P_CTX.SNA_ESTDO_SNSTRO, 0,
                                     C_PARAM_OBJECION_TIPO, C_PARAM_OBJECION_OBJETA, V_MENSAJE);
    PRC_TRZ('[PRC_OBJETAR_POR_LIMITE RN-162, RN-163] DESPUES PKG_OBJETAR_SUBSANAR.PRC_OBJETAR' || ' mensaje=' || SUBSTR(V_MENSAJE, 1, 150));
    IF V_MENSAJE IS NOT NULL THEN
      PRC_TRZ('[PRC_OBJETAR_POR_LIMITE RN-162, RN-163] rama IF V_MENSAJE IS NOT NULL');
      P_CTX.MSG_OBJECION := V_MENSAJE;
      PRC_LOG('OBJETAR', SUBSTR(V_MENSAJE, 1, 40));
      PRC_SET_ERROR(C_ERR_OBJECION, 'Error al Objetar el Siniestro.', 'RN-163', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_OBJETAR_POR_LIMITE RN-162, RN-163] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('OBJETAR', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_OBJECION, 'Error al Objetar el Siniestro.', 'RN-163', P_RES);
  END PRC_OBJETAR_POR_LIMITE;

  /*
   * RN-167
   * Para polizas que generan reserva (tipo C) con valor de reserva distinto de cero invoca
   * PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA. Un mensaje de salida rechaza la operacion. Esa rutina hace
   * ROLLBACK propio: este paso va al final de la operacion (D-07).
   * Origen: KEY-COMMIT (reservas)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INGRESAR_RESERVA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(500);
  BEGIN
    IF P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_RESERVA OR NVL(P_CTX.VLOR_RESERVA, 0) = 0 THEN
      PRC_TRZ('[PRC_INGRESAR_RESERVA RN-167] rama IF P_CTX.TIPO_POLIZA <> C_TPO_POLIZA_RESERVA OR NVL(P_CTX.VLOR_RESERVA, 0) = 0');
      RETURN;
    END IF;
    PRC_TRZ('[PRC_INGRESAR_RESERVA RN-167] ANTES   PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA');
    PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA(P_CTX.SNA_NMRO_SNSTRO, P_CTX.SNA_RAM_CDGO,
                                           P_CTX.VLOR_RESERVA, V_MENSAJE);
    PRC_TRZ('[PRC_INGRESAR_RESERVA RN-167] DESPUES PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA' || ' mensaje=' || SUBSTR(V_MENSAJE, 1, 150));
    IF V_MENSAJE IS NOT NULL THEN
      PRC_TRZ('[PRC_INGRESAR_RESERVA RN-167] rama IF V_MENSAJE IS NOT NULL');
      P_CTX.MSG_RESERVA := V_MENSAJE;
      PRC_LOG('RESERVA', SUBSTR(V_MENSAJE, 1, 40));
      PRC_SET_ERROR(C_ERR_RESERVA, 'Error al Ingresar Reserva del Siniestro. '
                    || SUBSTR(V_MENSAJE, 1, 300) || ' No Se Crea Siniestro.', 'RN-167', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INGRESAR_RESERVA RN-167] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('RESERVA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_RESERVA, 'Error al Ingresar Reserva del Siniestro. No Se Crea Siniestro.',
                    'RN-167', P_RES);
  END PRC_INGRESAR_RESERVA;

  /*
   * RN-174-B
   * Tras insertar un concepto 01 o 02 invoca la generacion de liquidacion del paquete de liquidacion,
   * dueno de esa logica (DA-01), con P_CONFIRMAR FALSE. Cualquier rechazo o error se devuelve generico.
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA; asignarlos cuando se publique su especificacion.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_IDX    PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-174-B', P_RES);
      RETURN;
    ELSIF P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama ELSIF P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)');
      RETURN;
    END IF;
    -- Como el POST-INSERT de VSN de la forma: solo se liquida un periodo con fecha desde y valor positivo.
    -- Un canon o cuota digitados sin periodos se registran sin liquidacion (DA-35, D-15).
    IF NOT ((P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE1 IS NOT NULL AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR1, 0) > 0)
            OR (P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE2 IS NOT NULL AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR2, 0) > 0)) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama IF NOT ((P_CTX.CONCEPTOS(V_IDX).FCHA_DSDE1 IS NOT NULL AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR1, 0) > 0) OR (P_CTX...');
      PRC_LOG('LIQ_ALTA', 'sin periodos: no se liquida ' || P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ARMAR_ENTRADA_LIQUIDACION');
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ARMAR_ENTRADA_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF P_RES.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama IF P_RES.CODIGO <> C_OK');
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] ANTES   PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION');
    PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                              P_RESULTADO => V_RES_LQ);
    PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] DESPUES PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama IF V_RES_LQ.CODIGO <> C_OK');
      PRC_LOG('LIQ_ALTA', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la generacion de la liquidacion', 'RN-174-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('LIQ_ALTA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la generacion de la liquidacion', 'RN-174-B', P_RES);
  END PRC_INVOCAR_LIQUIDACION_ALTA;

  /*
   * RN-NEW-91
   * Cambio de avisado de un concepto 01 o 02: con aviso de aumento invoca PRC_CAMBIAR_LIQUIDACION y luego
   * PRC_CAMBIAR_SEGURO (D-13); en otro caso invoca PRC_GENERAR_LIQUIDACION. Todas con P_CONFIRMAR FALSE.
   * Envia el valor avisado previo del concepto (D-19).
   * -- PENDIENTE: el brief no declara los demas campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: POST-UPDATE (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_IDX    PLS_INTEGER := P_CTX.IDX_CONCEPTO;
    V_CON    T_CONCEPTO_CTX;
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'No se informo el concepto de valor', 'RN-NEW-91', P_RES);
      RETURN;
    END IF;
    V_CON := P_CTX.CONCEPTOS(V_IDX);
    IF V_CON.CAMBIO_AVSDO <> 'S' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF V_CON.CAMBIO_AVSDO <> ''S'' OR V_CON.CNCPTO_VLOR NOT IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)');
      RETURN;
    END IF;
    -- Igual que en el alta (DA-35): sin un periodo con fecha desde y valor positivo no se liquida (DA-37, D-21).
    IF NOT ((V_CON.FCHA_DSDE1 IS NOT NULL AND NVL(V_CON.VLOR1, 0) > 0)
            OR (V_CON.FCHA_DSDE2 IS NOT NULL AND NVL(V_CON.VLOR2, 0) > 0)) THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF NOT ((V_CON.FCHA_DSDE1 IS NOT NULL AND NVL(V_CON.VLOR1, 0) > 0) OR (V_CON.FCHA_DSDE2 IS NOT NULL AND NVL(V_...');
      PRC_LOG('LIQ_CAMBIO', 'sin periodos: no se liquida ' || V_CON.CNCPTO_VLOR);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ARMAR_ENTRADA_LIQUIDACION');
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ARMAR_ENTRADA_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF P_RES.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF P_RES.CODIGO <> C_OK');
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    V_ENT_LQ.P_VLOR_AVSDO_PREVIO := V_CON.VLOR_AVSDO_PREVIO;
    IF P_CTX.AVISO_AUMENTO = 'S' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF P_CTX.AVISO_AUMENTO = ''S'' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO');
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] ANTES   PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION');
      PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                P_RESULTADO => V_RES_LQ);
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] DESPUES PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
      IF V_RES_LQ.CODIGO = C_OK THEN
        PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF V_RES_LQ.CODIGO = C_OK');
        PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] ANTES   PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO');
        PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                             P_RESULTADO => V_RES_LQ);
        PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] DESPUES PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
      END IF;
    ELSE
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama ELSE de IF P_CTX.AVISO_AUMENTO = ''S'' OR P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO');
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] ANTES   PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION');
      PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                P_RESULTADO => V_RES_LQ);
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] DESPUES PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
    END IF;
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama IF V_RES_LQ.CODIGO <> C_OK');
      PRC_LOG('LIQ_CAMBIO', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en el cambio de la liquidacion', 'RN-NEW-91', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('LIQ_CAMBIO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en el cambio de la liquidacion', 'RN-NEW-91', P_RES);
  END PRC_INVOCAR_LIQUIDACION_CAMBIO;

  /*
   * RN-NEW-102
   * Antes de generar la deuda invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA (P_CONFIRMAR FALSE).
   * VALIDA_CNCPTO_SIN no se invoca (DA-06).
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    PRC_TRZ('ANTES   PRC_ARMAR_ENTRADA_LIQUIDACION');
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ARMAR_ENTRADA_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF P_RES.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102] rama IF P_RES.CODIGO <> C_OK');
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PRC_TRZ('[PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102] ANTES   PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA');
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                        P_RESULTADO => V_RES_LQ);
    PRC_TRZ('[PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102] DESPUES PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102] rama IF V_RES_LQ.CODIGO <> C_OK');
      PRC_LOG('VALIDAR_CUOTA', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la validacion de la cuota', 'RN-NEW-102', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('VALIDAR_CUOTA', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error en la validacion de la cuota', 'RN-NEW-102', P_RES);
  END PRC_INVOCAR_VALIDAR_CUOTA;

  /*
   * RN-229
   * Despues de borrar la fila del concepto invoca PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO, que
   * limpia aumentos, liquidaciones y el concepto base de recuperacion (P_CONFIRMAR FALSE).
   * -- PENDIENTE: el brief no declara los campos de PKG_LQDCN_SNSTROS.T_ENTRADA.
   * Origen: POST-DELETE (VSN), PR_BORRA_VALOR
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ENT_LQ PKG_LQDCN_SNSTROS.T_ENTRADA;
    V_RES_LQ PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    PRC_TRZ('ANTES   PRC_ARMAR_ENTRADA_LIQUIDACION');
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ARMAR_ENTRADA_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF P_RES.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_BORRADO_LIQUIDACION RN-229] rama IF P_RES.CODIGO <> C_OK');
      RETURN;
    END IF;
    V_ENT_LQ := G_ENTRADA_LIQUIDACION; -- entrada armada (DA-30, D-9)
    PRC_TRZ('[PRC_INVOCAR_BORRADO_LIQUIDACION RN-229] ANTES   PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO');
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => V_ENT_LQ, P_CONFIRMAR => FALSE,
                                                      P_RESULTADO => V_RES_LQ);
    PRC_TRZ('[PRC_INVOCAR_BORRADO_LIQUIDACION RN-229] DESPUES PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO' || ' codigo=' || V_RES_LQ.CODIGO || ' regla=' || V_RES_LQ.REGLA || ' mensaje=' || SUBSTR(V_RES_LQ.MENSAJE, 1, 120));
    IF V_RES_LQ.CODIGO <> C_OK THEN
      PRC_TRZ('[PRC_INVOCAR_BORRADO_LIQUIDACION RN-229] rama IF V_RES_LQ.CODIGO <> C_OK');
      PRC_LOG('BORRADO_LIQ', 'rechazo ' || V_RES_LQ.CODIGO);
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error al borrar la liquidacion del concepto', 'RN-229', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INVOCAR_BORRADO_LIQUIDACION RN-229] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('BORRADO_LIQ', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_LIQUIDACION, 'Error al borrar la liquidacion del concepto', 'RN-229', P_RES);
  END PRC_INVOCAR_BORRADO_LIQUIDACION;

  /* ==========================================================================
     SECCION 6: orquestacion por operacion
     Convenciones: MODO del contexto = 'A' alta, 'M' modificacion, 'D' amparo adicional.
     Cada orquestador se detiene en el primer resultado distinto de OK.
     Ningun orquestador hace COMMIT ni ROLLBACK: lo decide la operacion publica.
     ========================================================================== */

  /*
   * RN-NEW-19
   * Consulta de cabecera: arrendatario, poliza, vigencia, desempleo y carencia, y validaciones de
   * solicitud y poliza. Una excepcion no controlada devuelve un error generico; el detalle solo va al log.
   * Conserva el MODO que traiga el contexto, porque el inicio del contexto lo limpia.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    -- El contexto lo inicia la operacion publica antes de validar la entrada; reiniciarlo aqui borraba
    -- la fecha de aviso y la mora informadas (correccion D-1 de las pruebas por regla, 2026-12-01).
    PRC_TRZ('ANTES   PRC_CARGAR_ARRENDATARIO_PRINCIPAL RN-073, RN-014, RN-NEW-01');
    PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_ARRENDATARIO_PRINCIPAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_CARGAR_ARRENDATARIO_PRINCIPAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_POLIZA_SOLICITUD RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17');
    PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_POLIZA_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_CARGAR_POLIZA_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_DATOS_POLIZA RN-015');
    PRC_CARGAR_DATOS_POLIZA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DATOS_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_CARGAR_DATOS_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_RECONCILIAR_POLIZA_CESION RN-NEW-27, RN-NEW-28');
    PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_RECONCILIAR_POLIZA_CESION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_RECONCILIAR_POLIZA_CESION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_SOLICITUD RN-011, RN-012');
    PRC_VALIDAR_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_VALIDAR_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_POLIZA_INDIVIDUAL RN-016, RN-017, RN-NEW-15');
    PRC_VALIDAR_POLIZA_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_POLIZA_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_VALIDAR_POLIZA_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_POLIZA_NO_PROVISORIA RN-028-A, RN-028-B, RN-NEW-29');
    PRC_VALIDAR_POLIZA_NO_PROVISORIA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_POLIZA_NO_PROVISORIA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_VALIDAR_POLIZA_NO_PROVISORIA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_MARCAS_DESEMPLEO RN-018, RN-019, RN-020-A, RN-020-B');
    PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_MARCAS_DESEMPLEO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_CARGAR_MARCAS_DESEMPLEO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_CAMBIOS_ARRENDATARIOS RN-074, RN-NEW-18');
    PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_CAMBIOS_ARRENDATARIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama RETURN: se corta el flujo tras PRC_CARGAR_CAMBIOS_ARRENDATARIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VERIFICAR_ESTUDIO_CABECERA RN-NEW-25');
    PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VERIFICAR_ESTUDIO_CABECERA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ORQ_CONSULTAR_CABECERA;

  /*
   * Consulta de fechas: fecha de aviso, rango de cobro, mora propuesta, fecha de pago, periodos y avisos objetados.
   * Las validaciones de la mora solo corren si se digito una mora y la operacion es una consulta, un alta
   * o una modificacion con cambio de mora (un aviso existente no se compara contra si mismo).
   * Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO), KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) y KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_VALIDA_MORA BOOLEAN := (P_ENTRADA.P_FCHA_MRA IS NOT NULL
                              AND (NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S'));
  BEGIN
    PRC_TRZ('ANTES   PRC_VALIDAR_FECHA_AVISO RN-021');
    PRC_VALIDAR_FECHA_AVISO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_FECHA_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_VALIDAR_FECHA_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_AVISO_OBJETADO RN-NEW-21');
    PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO_OBJETADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISO_OBJETADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_FECHA_PAGO RN-NEW-22, RN-030, RN-NEW-06');
    PRC_CARGAR_FECHA_PAGO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CALCULAR_RANGO_COBRO RN-NEW-23, RN-NEW-24, RN-270');
    PRC_CALCULAR_RANGO_COBRO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_RANGO_COBRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_CALCULAR_RANGO_COBRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL');
      PRC_TRZ('ANTES   PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL RN-029-A, RN-029-B');
      PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    IF V_VALIDA_MORA THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama IF V_VALIDA_MORA');
      PRC_TRZ('ANTES   PRC_VALIDAR_RANGO_FECHA_MORA RN-022, RN-023, RN-024');
      PRC_VALIDAR_RANGO_FECHA_MORA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_RANGO_FECHA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_VALIDAR_RANGO_FECHA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_MORA_UNICA RN-025, RN-026');
      PRC_VALIDAR_MORA_UNICA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_MORA_UNICA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_VALIDAR_MORA_UNICA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_PAGO_ANTERIOR RN-027-A, RN-027-B');
      PRC_VALIDAR_PAGO_ANTERIOR(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_PAGO_ANTERIOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CONSULTAR_FECHAS] rama RETURN: se corta el flujo tras PRC_VALIDAR_PAGO_ANTERIOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CONSULTAR_FECHAS;

  /*
   * Consulta de listados: deuda, avisos con significados, conceptos, arrendatarios,
   * direccion de estudio y bandera de desocupacion (no rechaza).
   * Origen: orquestacion de la consulta (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_LISTADOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_CARGAR_DEUDA_CONSULTA RN-270, RN-071');
    PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DEUDA_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_DEUDA_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_AVISOS_CONSULTA RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13');
    PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_SIGNIFICADOS_ESTADO RN-075-A, RN-075-B, RN-075-C');
    PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_SIGNIFICADOS_ESTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_SIGNIFICADOS_ESTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_TIPO_TARIFA_AMPARO RN-NEW-08');
    PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_TIPO_TARIFA_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_TIPO_TARIFA_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_CONCEPTOS_CONSULTA RN-NEW-09, RN-NEW-10, RN-NEW-11');
    PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_CONCEPTOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_CONCEPTOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_ARRENDATARIOS_CONSULTA RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12');
    PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_ARRENDATARIOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_ARRENDATARIOS_CONSULTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_DIRECCION_ESTUDIO RN-NEW-53');
    PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DIRECCION_ESTUDIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CONSULTAR_LISTADOS] rama RETURN: se corta el flujo tras PRC_CARGAR_DIRECCION_ESTUDIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_DESOCUPACION RN-067, RN-068');
    PRC_VALIDAR_DESOCUPACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_DESOCUPACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CONSULTAR_LISTADOS;

  /*
   * RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32
   * Decide la carga de conceptos. Con amparo adicional no se carga nada (RN-110). Con cambio de mora
   * se usa la recarga (RN-NEW-32). En el alta, el amparo basico sin conceptos usa la carga automatica
   * y con conceptos informados la captura manual (RN-NEW-88). La carga de riesgos vigentes se ejecuta
   * una sola vez en el alta (RN-NEW-26, RN-NEW-31). Luego aplica ajustes, recorte y vigencia SIMON.
   * Origen: PR_BUSCAR_RSGOS_VGNTES, KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) y KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_AUTOMATICA BOOLEAN;
  BEGIN
    IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO)');
      P_CTX.ADICIONALES := 'S';
      P_CTX.GENERA      := 'N';
      RETURN;
    END IF;
    P_CTX.ADICIONALES := 'N';
    IF P_CTX.CAMBIO_MORA = 'S' THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF P_CTX.CAMBIO_MORA = ''S''');
      P_CTX.GENERA := 'S';
      PRC_TRZ('ANTES   PRC_RECARGAR_POR_CAMBIO_MORA RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79');
      PRC_RECARGAR_POR_CAMBIO_MORA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_RECARGAR_POR_CAMBIO_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_RECARGAR_POR_CAMBIO_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    ELSE
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama ELSE de IF P_CTX.CAMBIO_MORA = ''S''');
      V_AUTOMATICA := (NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO) = C_AMPARO_BASICO
                       AND P_ENTRADA.P_CONCEPTOS.COUNT = 0);
      P_CTX.GENERA := CASE WHEN V_AUTOMATICA THEN 'S' ELSE 'N' END;
      -- una sola ejecucion de la carga de riesgos: la bandera YA_GENERO la protege
      P_CTX.YA_GENERO := 'N';
      PRC_TRZ('ANTES   PRC_CARGAR_RIESGO_VIGENTE RN-115');
      PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_RIESGO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_CARGAR_RIESGO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      P_CTX.YA_GENERO := 'S';
      IF NOT V_AUTOMATICA THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF NOT V_AUTOMATICA');
        -- Conceptos digitados: el amparo no lo fija la carga automatica; se fija y valida como en el
        -- amparo adicional (01 por defecto, vigente en AMPROS_PRDCTO) (DA-34, D-14)
        PRC_TRZ('ANTES   PRC_VALIDAR_AMPARO_ENTRADA RN-263-A, RN-081, RN-263-B, RN-NEW-07');
        PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_VALIDAR_AMPARO_ENTRADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF P_CTX.HAY_RIESGO_VIGENTE = 'S' THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF P_CTX.HAY_RIESGO_VIGENTE = ''S''');
        PRC_TRZ('ANTES   PRC_RESOLVER_CARGA_VIGENTE RN-111, RN-112, RN-113-A, RN-113-B');
        PRC_RESOLVER_CARGA_VIGENTE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RESOLVER_CARGA_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSIF P_CTX.HAY_RIESGO_RECIBOS = 'S' OR P_CTX.FCHA_MRA IS NULL THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama ELSIF P_CTX.HAY_RIESGO_RECIBOS = ''S'' OR P_CTX.FCHA_MRA IS NULL');
        PRC_TRZ('ANTES   PRC_RESOLVER_CARGA_RETIRO RN-117-A, RN-117-B');
        PRC_RESOLVER_CARGA_RETIRO(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RESOLVER_CARGA_RETIRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSIF NVL(P_CTX.ESTUDIADA, 'N') <> 'S' THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama ELSIF NVL(P_CTX.ESTUDIADA, ''N'') <> ''S''');
        -- Sin riesgo vigente ni de recibos a la mora: como BUSCA_ESTUDIO, no se busca fecha de retiro ni se
        -- cargan conceptos (se digitan); la solicitud estudiada exige direccion (DA-31, D-11)
        PRC_TRZ('ANTES   PRC_CARGAR_ESTUDIO_SOLICITUD RN-118, RN-NEW-65, RN-NEW-25');
        PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_CARGAR_ESTUDIO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_AJUSTAR_PRIMER_MES_FRACCIONADO RN-087');
    PRC_AJUSTAR_PRIMER_MES_FRACCIONADO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_AJUSTAR_PRIMER_MES_FRACCIONADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_AJUSTAR_PRIMER_MES_FRACCIONADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_AJUSTAR_MORA_A_PERIODO RN-119');
    PRC_AJUSTAR_MORA_A_PERIODO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_AJUSTAR_MORA_A_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_AJUSTAR_MORA_A_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_PERIODO_CONTABLE RN-NEW-80, RN-NEW-81');
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_CARGAR_PERIODO_CONTABLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_DECIDIR_RECORTE_PERIODOS RN-128-A, RN-129, RN-132');
    PRC_DECIDIR_RECORTE_PERIODOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_DECIDIR_RECORTE_PERIODOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_DECIDIR_RECORTE_PERIODOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL');
      PRC_TRZ('ANTES   PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL RN-NEW-82, RN-NEW-83, RN-NEW-66');
      PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama RETURN: se corta el flujo tras PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    IF P_CTX.CONCEPTOS.COUNT = 1 THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32] rama IF P_CTX.CONCEPTOS.COUNT = 1');
      P_CTX.IDX_CONCEPTO := P_CTX.CONCEPTOS.FIRST;
      PRC_TRZ('ANTES   PRC_RECALCULAR_CONCEPTO_UNICO RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75');
      PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_RECALCULAR_CONCEPTO_UNICO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_CARGAR_CONCEPTOS_ALTA;

  /*
   * Alta, validacion de cabecera sin escribir: solicitud, poliza, causa,
   * direccion del inmueble, coherencia de fechas y marcas de desempleo.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19');
    PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CONSULTAR_CABECERA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CABECERA_ALTA] rama RETURN: se corta el flujo tras PRC_ORQ_CONSULTAR_CABECERA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_CAUSA RN-034, RN-262-A, RN-262-B, RN-NEW-03');
    PRC_VALIDAR_CAUSA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_CAUSA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CABECERA_ALTA] rama RETURN: se corta el flujo tras PRC_VALIDAR_CAUSA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_DIRECCION_INMUEBLE RN-236');
    PRC_VALIDAR_DIRECCION_INMUEBLE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_DIRECCION_INMUEBLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CABECERA_ALTA] rama RETURN: se corta el flujo tras PRC_VALIDAR_DIRECCION_INMUEBLE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_COHERENCIA_FECHAS RN-146, RN-140, RN-141');
    PRC_VALIDAR_COHERENCIA_FECHAS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_COHERENCIA_FECHAS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CABECERA_ALTA] rama RETURN: se corta el flujo tras PRC_VALIDAR_COHERENCIA_FECHAS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO RN-037-A, RN-037-B');
    PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_CABECERA_ALTA;

  /*
   * RN-NEW-20
   * Alta, validacion de fechas antes de escribir. Ejecuta VERIFICAR_SIN_ANTERIOR (doble reporte) con la
   * solicitud y la mora: misma mora, mes anterior y liquidado; si hay doble reporte lo rechaza.
   * En una modificacion solo se verifica si cambio la mora.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CONSULTAR_FECHAS');
    PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CONSULTAR_FECHAS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama RETURN: se corta el flujo tras PRC_ORQ_CONSULTAR_FECHAS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S' THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama IF NVL(P_CTX.MODO, ''A'') = ''A'' OR P_CTX.CAMBIO_MORA = ''S''');
      PRC_TRZ('ANTES   PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34');
      PRC_VERIFICAR_MISMA_MORA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VERIFICAR_MISMA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama RETURN: se corta el flujo tras PRC_VERIFICAR_MISMA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR RN-NEW-35');
      PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama RETURN: se corta el flujo tras PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO RN-NEW-36');
      PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama RETURN: se corta el flujo tras PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF P_CTX.SNSTRO_DOBLE = 'S' THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama IF P_CTX.SNSTRO_DOBLE = ''S''');
        PRC_TRZ('ANTES   PRC_RECHAZAR_DOBLE_REPORTE RN-031');
        PRC_RECHAZAR_DOBLE_REPORTE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_RECHAZAR_DOBLE_REPORTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20] rama RETURN: se corta el flujo tras PRC_RECHAZAR_DOBLE_REPORTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_FECHA_DESDE_LIQUIDACION RN-147');
    PRC_VALIDAR_FECHA_DESDE_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_FECHA_DESDE_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_FECHAS_ALTA;

  /*
   * Valida y calcula cada concepto del amparo, la edicion directa de conceptos registrados,
   * el desfase y los acumulados. Si el contexto no trae conceptos, copia los de la entrada.
   * Los periodos se validan antes de cualquier calculo que divida por periodos.
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER;
    V_VACIO T_CONCEPTO_CTX;
    V_CNC   T_CONCEPTO_CTX;
  BEGIN
    IF P_CTX.CONCEPTOS.COUNT = 0 AND P_ENTRADA.P_CONCEPTOS.COUNT > 0 THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF P_CTX.CONCEPTOS.COUNT = 0 AND P_ENTRADA.P_CONCEPTOS.COUNT > 0');
      V_IDX := P_ENTRADA.P_CONCEPTOS.FIRST;
      WHILE V_IDX IS NOT NULL LOOP
        V_CNC := V_VACIO;
        V_CNC.CNCPTO_VLOR      := P_ENTRADA.P_CONCEPTOS(V_IDX).CNCPTO_VLOR;
        V_CNC.PRDOS            := P_ENTRADA.P_CONCEPTOS(V_IDX).PRDOS;
        V_CNC.DRV_VLOR_AVSDO   := NVL(P_ENTRADA.P_CONCEPTOS(V_IDX).VLOR_AVSDO, 0);
        V_CNC.DRV_VLOR_CNSTTDO := NVL(P_ENTRADA.P_CONCEPTOS(V_IDX).VLOR_CNSTTDO, 0);
        V_CNC.VSN_FCHA_DSDE    := P_ENTRADA.P_CONCEPTOS(V_IDX).FCHA_DSDE;
        V_CNC.VSN_FCHA_HSTA    := P_ENTRADA.P_CONCEPTOS(V_IDX).FCHA_HSTA;
        P_CTX.CONCEPTOS(P_CTX.CONCEPTOS.COUNT + 1) := V_CNC;
        V_IDX := P_ENTRADA.P_CONCEPTOS.NEXT(V_IDX);
      END LOOP;
    END IF;
    V_IDX := P_CTX.CONCEPTOS.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      P_CTX.IDX_CONCEPTO := V_IDX;
      PRC_TRZ('ANTES   PRC_VALIDAR_CONCEPTO_PRODUCTO RN-121, RN-NEW-90, RN-122');
      PRC_VALIDAR_CONCEPTO_PRODUCTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_CONCEPTO_PRODUCTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_CONCEPTO_PRODUCTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      -- RN-NEW-33 y RN-NEW-34 con el concepto en curso: en las fechas del alta aun no hay conceptos (DA-36, D-18).
      IF NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF NVL(P_CTX.MODO, ''A'') = ''A'' OR P_CTX.CAMBIO_MORA = ''S''');
        PRC_TRZ('ANTES   PRC_VERIFICAR_MISMA_MORA RN-NEW-33, RN-NEW-34');
        PRC_VERIFICAR_MISMA_MORA(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_VERIFICAR_MISMA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VERIFICAR_MISMA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA RN-083, RN-084');
      PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_CONCEPTO_NO_REGISTRADO RN-123');
      PRC_VALIDAR_CONCEPTO_NO_REGISTRADO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_CONCEPTO_NO_REGISTRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_CONCEPTO_NO_REGISTRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_FECHAS_CONCEPTO RN-088, RN-089, RN-090, RN-091-A, RN-091-B');
      PRC_VALIDAR_FECHAS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_FECHAS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_FECHAS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_PERIODOS_CONCEPTO RN-NEW-103, RN-086');
      PRC_VALIDAR_PERIODOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_PERIODOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_PERIODOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_VALIDAR_RECUPERACION_MENSUAL_BASE RN-172');
      PRC_VALIDAR_RECUPERACION_MENSUAL_BASE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_RECUPERACION_MENSUAL_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_RECUPERACION_MENSUAL_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      -- Los totales y la edicion de un concepto registrado leen EXISTE y CAMBIO_AVSDO, que marca PRC_PREPARAR_DATOS_CONCEPTO
      -- (solo lectura de VLRES_SNSTROS; sin siniestro no hace nada). Antes de los totales marca EXISTE; despues recalcula
      -- CAMBIO_AVSDO con el total ya calculado (DA-46, D-43).
      PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92');
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_CALCULAR_TOTALES_CONCEPTO RN-085, RN-092-A, RN-092-B, RN-171');
      PRC_CALCULAR_TOTALES_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CALCULAR_TOTALES_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_CALCULAR_TOTALES_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92');
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF NVL(P_CTX.MODO, 'A') = 'M' THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF NVL(P_CTX.MODO, ''A'') = ''M''');
        PRC_TRZ('ANTES   PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO');
        PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
      V_IDX := P_CTX.CONCEPTOS.NEXT(V_IDX);
    END LOOP;
    PRC_TRZ('ANTES   PRC_CALCULAR_ACUMULADOS_CONCEPTOS RN-NEW-89');
    PRC_CALCULAR_ACUMULADOS_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_ACUMULADOS_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_CALCULAR_ACUMULADOS_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_MARCAR_AVISO_AUMENTO RN-036');
    PRC_MARCAR_AVISO_AUMENTO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_MARCAR_AVISO_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_MARCAR_AVISO_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF NVL(P_CTX.MODO, 'A') <> 'D' THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF NVL(P_CTX.MODO, ''A'') <> ''D''');
      IF NVL(P_ENTRADA.P_VLOR_DSFSE, 0) <> 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) <> 0 THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF NVL(P_ENTRADA.P_VLOR_DSFSE, 0) <> 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) <> 0');
        PRC_TRZ('ANTES   PRC_VALIDAR_DESFASE_MANUAL RN-078-A, RN-076, RN-077');
        PRC_VALIDAR_DESFASE_MANUAL(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_VALIDAR_DESFASE_MANUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_DESFASE_MANUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
      IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) <> 0 THEN
        PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) <> 0');
        PRC_TRZ('ANTES   PRC_CALCULAR_ACUMULADOS_DESFASE RN-NEW-84');
        PRC_CALCULAR_ACUMULADOS_DESFASE(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_CALCULAR_ACUMULADOS_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_CALCULAR_ACUMULADOS_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_VALORES_AVISO RN-032');
    PRC_VALIDAR_VALORES_AVISO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_VALORES_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_VALIDAR_VALORES_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_CONCEPTOS_MINIMOS RN-NEW-104');
    PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_CONCEPTOS_MINIMOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_CONCEPTOS;

  /*
   * Modificacion de un aviso: valida la cabecera, carga el aviso, impide cambiar poliza y ramo,
   * detecta cambio de mora, valida fechas y valida conceptos. Con cambio de mora no valida los conceptos:
   * el orquestador de registro recarga los conceptos y los valida despues.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_MODIFICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CABECERA_ALTA');
    PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama RETURN: se corta el flujo tras PRC_ORQ_VALIDAR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30');
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    -- RN-146 con el aviso ya cargado: la coherencia de fechas de la cabecera corre antes y no lo ve (DA-36, D-16).
    IF P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL
       AND TRUNC(P_CTX.SNA_FCHA_AVSO) <> TRUNC(P_ENTRADA.P_FCHA_AVISO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama IF P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL AND TRUNC(P_CTX.SNA_FCHA_AVSO) <> TR...');
      PRC_SET_ERROR(C_ERR_FECHA_AVISO_DIFERENTE,
                    'La fecha de aviso siniestro es diferente a la fecha de aviso', 'RN-146', P_RES);
      RETURN;
    END IF;
    -- Amparo cuyos conceptos se editan; sin amparo en la entrada, el basico (DA-36, D-20).
    P_CTX.AMS_CDGO_AMPRO := NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO);
    -- RN-NEW-52: la poliza, la clase y el ramo del aviso no se actualizan (en la forma son Update Allowed = No);
    -- el UPDATE del aviso no los incluye, asi que no hay nada que rechazar (DA-37, D-17).
    P_CTX.GENERA := 'N';
    IF P_CTX.ANT_FCHA_MRA IS NOT NULL AND TRUNC(P_ENTRADA.P_FCHA_MRA) <> TRUNC(P_CTX.ANT_FCHA_MRA) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama IF P_CTX.ANT_FCHA_MRA IS NOT NULL AND TRUNC(P_ENTRADA.P_FCHA_MRA) <> TRUNC(P_CTX.ANT_FCHA_MRA)');
      -- RN-NEW-38: la mora de la deuda es la llave del aviso (SNA_DVA_FK, no diferible) y en la forma
      -- SNA_FCHA_SNSTRO no es actualizable: un siniestro registrado no cambia de mora (DA-37, D-19).
      PRC_SET_ERROR(C_ERR_CAMPOS_NO_MODIFICABLES,
                    'La fecha de mora de un siniestro registrado no se puede cambiar. Anule el siniestro y registrelo con la nueva fecha de mora',
                    'RN-NEW-38', P_RES);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20');
    PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_FECHAS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama RETURN: se corta el flujo tras PRC_ORQ_VALIDAR_FECHAS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.CAMBIO_MORA <> 'S' THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_MODIFICACION] rama IF P_CTX.CAMBIO_MORA <> ''S''');
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CONCEPTOS');
      PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_VALIDAR_MODIFICACION;

  /*
   * Amparo adicional 04 o 05: requisitos del aviso y la deuda, validacion del amparo y de sus
   * conceptos manuales. No carga conceptos automaticos y no toca mora ni deuda.
   * Los datos de poliza y aviso salen del aviso existente.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
  BEGIN
    P_CTX.ADICIONALES := 'S';
    P_CTX.GENERA      := 'N';
    PRC_TRZ('ANTES   PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30');
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_AMPARO_ADICIONAL] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_AMPARO_ENTRADA RN-263-A, RN-081, RN-263-B, RN-NEW-07');
    PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_AMPARO_ENTRADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_AMPARO_ADICIONAL] rama RETURN: se corta el flujo tras PRC_VALIDAR_AMPARO_ENTRADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_AMPARO_ADICIONAL RN-069');
    PRC_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_AMPARO_ADICIONAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_AMPARO_ADICIONAL] rama RETURN: se corta el flujo tras PRC_VALIDAR_AMPARO_ADICIONAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CONCEPTOS');
    PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_AMPARO_ADICIONAL;

  /*
   * RN-105-A, RN-105-B
   * Persiste la cabecera: consecutivo, deuda, aviso y amparo. Con amparo adicional (MODO D) solo
   * inserta el amparo, porque el aviso y la deuda ya existen. Despues de insertar el amparo, si hay
   * desfase activado, registra la recuperacion (RN-105-A). Cualquier error al insertar el amparo
   * incluida la recuperacion devuelve error generico y el llamador deshace la transaccion; el
   * detalle de SQLERRM solo se registra internamente (RN-105-B). No hace COMMIT ni ROLLBACK.
   * Origen: POST-INSERT (AMS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ES_ALTA   BOOLEAN := (NVL(P_CTX.MODO, 'A') <> 'D');
    V_EN_AMPARO BOOLEAN := FALSE;
  BEGIN
    IF V_ES_ALTA THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama IF V_ES_ALTA');
      PRC_TRZ('ANTES   PRC_ASIGNAR_CONSECUTIVO RN-033, RN-204');
      PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ASIGNAR_CONSECUTIVO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_ASIGNAR_CONSECUTIVO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_AVISO RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45');
      PRC_PREPARAR_DATOS_AVISO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_PREPARAR_AUDITORIA_AVISO RN-NEW-43, RN-NEW-44');
      PRC_PREPARAR_AUDITORIA_AVISO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_AUDITORIA_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_PREPARAR_AUDITORIA_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_DEUDA RN-269-A, RN-269-B');
      PRC_PREPARAR_DATOS_DEUDA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_AMPARO RN-100, RN-101, RN-102-A, RN-102-B');
    PRC_PREPARAR_DATOS_AMPARO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF V_ES_ALTA THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama IF V_ES_ALTA');
      PRC_TRZ('ANTES   PRC_ELIMINAR_DEUDA_HUERFANA RN-013');
      PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ELIMINAR_DEUDA_HUERFANA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_ELIMINAR_DEUDA_HUERFANA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_INSERTAR_DEUDA RN-NEW-37');
      PRC_INSERTAR_DEUDA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_INSERTAR_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_INSERTAR_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_INSERTAR_AVISO RN-NEW-51, RN-NEW-46');
      PRC_INSERTAR_AVISO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_INSERTAR_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_INSERTAR_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    V_EN_AMPARO := TRUE;
    PRC_TRZ('ANTES   PRC_INSERTAR_AMPARO RN-NEW-59');
    PRC_INSERTAR_AMPARO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INSERTAR_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama RETURN: se corta el flujo tras PRC_INSERTAR_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.DESFASE_ACTIVO = 'S' THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama IF P_CTX.DESFASE_ACTIVO = ''S''');
      PRC_TRZ('ANTES   PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202');
      PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_UPSERT_RE01_DESDE_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF V_EN_AMPARO AND P_RES.REGLA IS NULL THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B] rama IF V_EN_AMPARO AND P_RES.REGLA IS NULL');
        P_RES.REGLA := 'RN-105-B';
      END IF;
  END PRC_ORQ_PERSISTIR_CABECERA_ALTA;

  /*
   * Persiste cada concepto: inserta o actualiza el valor, los aumentos, la recuperacion mensual y
   * la liquidacion de los conceptos 01 y 02 (con el avisado previo). Despues actualiza el amparo y,
   * en el alta, registra el siniestro nuevo.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_IDX         PLS_INTEGER;
    V_LIQUIDABLE  BOOLEAN;
    V_CON_AUMENTO BOOLEAN;
  BEGIN
    V_IDX := P_CTX.CONCEPTOS.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      P_CTX.IDX_CONCEPTO := V_IDX;
      V_LIQUIDABLE  := P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA);
      V_CON_AUMENTO := (NVL(P_CTX.CONCEPTOS(V_IDX).VLOR1, 0) <> 0
                        AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR2, 0) <> 0
                        AND P_CTX.CONCEPTOS(V_IDX).VLOR1 <> P_CTX.CONCEPTOS(V_IDX).VLOR2);
      PRC_TRZ('ANTES   PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92');
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_PREPARAR_DATOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF P_CTX.CONCEPTOS(V_IDX).EXISTE = 'S' THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF P_CTX.CONCEPTOS(V_IDX).EXISTE = ''S''');
        PRC_TRZ('ANTES   PRC_ACTUALIZAR_CONCEPTO_VALOR RN-NEW-94');
        PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ACTUALIZAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
        IF V_LIQUIDABLE AND P_CTX.CONCEPTOS(V_IDX).CAMBIO_AVSDO = 'S' THEN
          PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF V_LIQUIDABLE AND P_CTX.CONCEPTOS(V_IDX).CAMBIO_AVSDO = ''S''');
          IF P_CTX.AVISO_AUMENTO = 'S' THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF P_CTX.AVISO_AUMENTO = ''S''');
            PRC_TRZ('ANTES   PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO RN-176-A, RN-176-B');
            PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA, P_CTX, P_RES);
            PRC_TRZ('DESPUES PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
              PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
              RETURN;
            END IF;
          END IF;
          PRC_TRZ('ANTES   PRC_ACTUALIZAR_RECUPERACION_RM RN-177');
          PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA, P_CTX, P_RES);
          PRC_TRZ('DESPUES PRC_ACTUALIZAR_RECUPERACION_RM' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_RECUPERACION_RM' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            RETURN;
          END IF;
          PRC_TRZ('ANTES   PRC_INVOCAR_LIQUIDACION_CAMBIO RN-NEW-91');
          PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA, P_CTX, P_RES);
          PRC_TRZ('DESPUES PRC_INVOCAR_LIQUIDACION_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_INVOCAR_LIQUIDACION_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            RETURN;
          END IF;
        END IF;
      ELSE
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama ELSE de IF P_CTX.CONCEPTOS(V_IDX).EXISTE = ''S''');
        PRC_TRZ('ANTES   PRC_INSERTAR_CONCEPTO_VALOR RN-NEW-93');
        PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_INSERTAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_INSERTAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
        IF V_LIQUIDABLE THEN
          PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF V_LIQUIDABLE');
          IF V_CON_AUMENTO THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF V_CON_AUMENTO');
            PRC_TRZ('ANTES   PRC_INSERTAR_AUMENTOS_CONCEPTO RN-174-A, RN-175');
            PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
            PRC_TRZ('DESPUES PRC_INSERTAR_AUMENTOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
              PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_INSERTAR_AUMENTOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
              RETURN;
            END IF;
          END IF;
          PRC_TRZ('ANTES   PRC_UPSERT_RECUPERACION_MENSUAL RN-173-A, RN-173-B');
          PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA, P_CTX, P_RES);
          PRC_TRZ('DESPUES PRC_UPSERT_RECUPERACION_MENSUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_UPSERT_RECUPERACION_MENSUAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            RETURN;
          END IF;
          PRC_TRZ('ANTES   PRC_INVOCAR_LIQUIDACION_ALTA RN-174-B');
          PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA, P_CTX, P_RES);
          PRC_TRZ('DESPUES PRC_INVOCAR_LIQUIDACION_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
            PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_INVOCAR_LIQUIDACION_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
            RETURN;
          END IF;
        END IF;
      END IF;
      V_IDX := P_CTX.CONCEPTOS.NEXT(V_IDX);
    END LOOP;
    PRC_TRZ('ANTES   PRC_ACTUALIZAR_AMPARO RN-NEW-60');
    PRC_ACTUALIZAR_AMPARO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ACTUALIZAR_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF NVL(P_CTX.MODO, 'A') = 'A' THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CONCEPTOS] rama IF NVL(P_CTX.MODO, ''A'') = ''A''');
      PRC_TRZ('ANTES   PRC_REGISTRAR_SINIESTRO_NUEVO RN-179, RN-180');
      PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_REGISTRAR_SINIESTRO_NUEVO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_PERSISTIR_CONCEPTOS;

  /*
   * RN-NEW-86
   * Si el valor de desfase de la deuda es distinto de 0 ejecuta CALCULAR_DESFASE: calcula los conceptos
   * RE01 y RE02, los guarda, los refleja en la deuda y persiste el desfase.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) = 0 THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86] rama IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) = 0');
      RETURN;
    END IF;
    -- La forma valida el valor de desfase (RN-078-B, RE01 = valor digitado) antes del POST-INSERT del concepto, donde
    -- CALCULAR_DESFASE (RN-079-B) deja el valor final: RE01 = dias/30 x canon cuando hay valores vigentes. Si no los hay
    -- (retirada), RE01 conserva el valor del desfase (DA-40, D-24).
    PRC_TRZ('ANTES   PRC_UPSERT_RE01_DESDE_DESFASE RN-078-B, RN-202');
    PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_UPSERT_RE01_DESDE_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86] rama RETURN: se corta el flujo tras PRC_UPSERT_RE01_DESDE_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CALCULAR_CONCEPTOS_DESFASE RN-079-A, RN-200, RN-201, RN-NEW-85');
    PRC_CALCULAR_CONCEPTOS_DESFASE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_CONCEPTOS_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86] rama RETURN: se corta el flujo tras PRC_CALCULAR_CONCEPTOS_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_UPSERT_RECUPERACION_CONCEPTOS RN-079-B');
    PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_UPSERT_RECUPERACION_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86] rama RETURN: se corta el flujo tras PRC_UPSERT_RECUPERACION_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_REFLEJAR_RECUPERACION_EN_DEUDA RN-080');
    PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_REFLEJAR_RECUPERACION_EN_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86] rama RETURN: se corta el flujo tras PRC_REFLEJAR_RECUPERACION_EN_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ACTUALIZAR_DESFASE_DEUDA RN-NEW-87');
    PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ACTUALIZAR_DESFASE_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_PERSISTIR_DESFASE;

  /*
   * GUARDAR_ARRENDATARIOS: resuelve la solicitud de arrendatarios, carga las fuentes por prioridad
   * (con respaldo si no hay), verifica restringidos, guarda la direccion de riesgo, asocia los
   * arrendatarios a la deuda y pide el archivo de la solicitud.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO RN-NEW-57, RN-NEW-54');
    PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_ARRENDATARIOS_FUENTES RN-NEW-56');
    PRC_CARGAR_ARRENDATARIOS_FUENTES(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_ARRENDATARIOS_FUENTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_CARGAR_ARRENDATARIOS_FUENTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.ARRENDATARIOS.COUNT = 0 THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama IF P_CTX.ARRENDATARIOS.COUNT = 0');
      PRC_TRZ('ANTES   PRC_CARGAR_ARRENDATARIOS_FALLBACK RN-239-A');
      PRC_CARGAR_ARRENDATARIOS_FALLBACK(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_ARRENDATARIOS_FALLBACK' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_CARGAR_ARRENDATARIOS_FALLBACK' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE RN-235-A, RN-235-B, RN-235-C');
    PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_INSERTAR_DIRECCION_RIESGO RN-237-A, RN-237-B, RN-238-A, RN-238-B');
    PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INSERTAR_DIRECCION_RIESGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_INSERTAR_DIRECCION_RIESGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ASOCIAR_ARRENDATARIOS_DEUDA RN-NEW-55, RN-239-B, RN-NEW-50');
    PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ASOCIAR_ARRENDATARIOS_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_ARRENDATARIOS] rama RETURN: se corta el flujo tras PRC_ASOCIAR_ARRENDATARIOS_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_SOLICITAR_ARCHIVO_SOLICITUD RN-240-A, RN-240-B, RN-240-C');
    PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_SOLICITAR_ARCHIVO_SOLICITUD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_PERSISTIR_ARRENDATARIOS;

  /*
   * Cierre de la deuda: VALIDAR_CUOTA en liquidacion, ajuste de canon y cuota, reconstruccion y
   * verificacion de la deuda, y valores faltantes. VALIDA_CNCPTO_SIN no se implementa (DA-06).
   * Origen: VALIDAR_CUOTA y generacion de la deuda de valores
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CERRAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
    V_HAY_AJUSTE BOOLEAN;
  BEGIN
    PRC_TRZ('ANTES   PRC_INVOCAR_VALIDAR_CUOTA RN-NEW-102');
    PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INVOCAR_VALIDAR_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_INVOCAR_VALIDAR_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CALCULAR_AJUSTE_CANON_CUOTA RN-NEW-101');
    PRC_CALCULAR_AJUSTE_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_AJUSTE_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_CALCULAR_AJUSTE_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    V_HAY_AJUSTE := (P_CTX.HAY_AJUSTE_CANON = 'S' OR P_CTX.HAY_AJUSTE_CUOTA = 'S');
    IF V_HAY_AJUSTE THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama IF V_HAY_AJUSTE');
      PRC_TRZ('ANTES   PRC_INSERTAR_AJUSTE_CANON_CUOTA RN-148, RN-149');
      PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_INSERTAR_AJUSTE_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_INSERTAR_AJUSTE_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_RECONSTRUIR_DEUDA_VALORES RN-NEW-96, RN-NEW-99');
    PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_RECONSTRUIR_DEUDA_VALORES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_RECONSTRUIR_DEUDA_VALORES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF V_HAY_AJUSTE THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama IF V_HAY_AJUSTE');
      PRC_TRZ('ANTES   PRC_AJUSTAR_DEUDA_CANON_CUOTA RN-154');
      PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_AJUSTAR_DEUDA_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_AJUSTAR_DEUDA_CANON_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_INSERTAR_VALORES_DEUDA_FALTANTES RN-178');
    PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INSERTAR_VALORES_DEUDA_FALTANTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_INSERTAR_VALORES_DEUDA_FALTANTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VERIFICAR_DEUDA_GENERADA RN-NEW-100, RN-152, RN-151');
    PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VERIFICAR_DEUDA_GENERADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_CERRAR_DEUDA] rama RETURN: se corta el flujo tras PRC_VERIFICAR_DEUDA_GENERADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VERIFICAR_AVISO_CREADO RN-150');
    PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VERIFICAR_AVISO_CREADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CERRAR_DEUDA;

  /*
   * Integraciones finales: responsable de cobro, objecion por limite y, al final, la reserva
   * (la rutina de reserva hace ROLLBACK propio, por eso va de ultima). La reserva solo se
   * calcula y se ingresa para la poliza que la genera.
   * Origen: integraciones posteriores al registro del siniestro
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_INTEGRACIONES_FINALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_COPIAR_RESPONSABLE_COBRO RN-155-A, RN-155-B');
    PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_COPIAR_RESPONSABLE_COBRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_INTEGRACIONES_FINALES] rama RETURN: se corta el flujo tras PRC_COPIAR_RESPONSABLE_COBRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CALCULAR_VENCIMIENTO_LIMITE RN-160, RN-161');
    PRC_CALCULAR_VENCIMIENTO_LIMITE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_VENCIMIENTO_LIMITE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_INTEGRACIONES_FINALES] rama RETURN: se corta el flujo tras PRC_CALCULAR_VENCIMIENTO_LIMITE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_OBJETAR_POR_LIMITE RN-162, RN-163');
    PRC_OBJETAR_POR_LIMITE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_OBJETAR_POR_LIMITE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_INTEGRACIONES_FINALES] rama RETURN: se corta el flujo tras PRC_OBJETAR_POR_LIMITE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_RESERVA THEN
      PRC_TRZ('[PRC_ORQ_INTEGRACIONES_FINALES] rama IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_RESERVA');
      PRC_TRZ('ANTES   PRC_CALCULAR_RESERVA RN-164, RN-165, RN-166');
      PRC_CALCULAR_RESERVA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CALCULAR_RESERVA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_INTEGRACIONES_FINALES] rama RETURN: se corta el flujo tras PRC_CALCULAR_RESERVA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_INGRESAR_RESERVA RN-167');
      PRC_INGRESAR_RESERVA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_INGRESAR_RESERVA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_INTEGRACIONES_FINALES;

  /*
   * Despacha alta, modificacion o amparo adicional. Toda la validacion va primero y despues la
   * persistencia. No hace COMMIT ni ROLLBACK: lo decide la operacion publica.
   * Modo A (sin numero de siniestro), D (con siniestro y amparo adicional) y M (con siniestro, amparo basico).
   * Al modificar con cambio de mora recarga los conceptos y los valida. Deja la salida en el contexto.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_REGISTRAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                              P_RES IN OUT T_RESULTADO) IS
    V_MODO VARCHAR2(1);
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_TRZ('ANTES   PRC_VALIDAR_ENTRADA_REGISTRO');
    PRC_VALIDAR_ENTRADA_REGISTRO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_ENTRADA_REGISTRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_VALIDAR_ENTRADA_REGISTRO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF P_ENTRADA.P_NMRO_SNSTRO IS NULL');
      V_MODO := 'A';
    ELSIF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama ELSIF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO)');
      V_MODO := 'D';
    ELSE
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama ELSE de IF P_ENTRADA.P_NMRO_SNSTRO IS NULL');
      V_MODO := 'M';
    END IF;
    P_CTX.MODO := V_MODO;
    -- Validacion completa, sin escribir
    IF V_MODO = 'A' THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF V_MODO = ''A''');
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CABECERA_ALTA');
      PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_VALIDAR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_FECHAS_ALTA RN-NEW-20');
      PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_FECHAS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_VALIDAR_FECHAS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32');
      PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CARGAR_CONCEPTOS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_CARGAR_CONCEPTOS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CONCEPTOS');
      PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    ELSIF V_MODO = 'M' THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama ELSIF V_MODO = ''M''');
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_MODIFICACION');
      PRC_ORQ_VALIDAR_MODIFICACION(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_MODIFICACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.CAMBIO_MORA = ''S''');
        PRC_TRZ('ANTES   PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32');
        PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ORQ_CARGAR_CONCEPTOS_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) = C_OK THEN
          PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF NVL(P_RES.CODIGO, C_OK) = C_OK');
          PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CONCEPTOS');
          PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
          PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        END IF;
      END IF;
    ELSE
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama ELSE de IF V_MODO = ''A''');
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_AMPARO_ADICIONAL');
      PRC_ORQ_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_AMPARO_ADICIONAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_VALIDAR_AMPARO_ADICIONAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    -- Persistencia, solo si toda la validacion fue OK
    IF V_MODO = 'M' THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF V_MODO = ''M''');
      PRC_TRZ('ANTES   PRC_ACTUALIZAR_AVISO RN-NEW-52');
      PRC_ACTUALIZAR_AVISO(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ACTUALIZAR_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF P_CTX.CAMBIO_MORA = ''S''');
        PRC_TRZ('ANTES   PRC_ACTUALIZAR_DEUDA_MORA RN-NEW-38, RN-268');
        PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ACTUALIZAR_DEUDA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ACTUALIZAR_DEUDA_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
    ELSE
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama ELSE de IF V_MODO = ''M''');
      PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_CABECERA_ALTA RN-105-A, RN-105-B');
      PRC_ORQ_PERSISTIR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_PERSISTIR_CABECERA_ALTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_CONCEPTOS');
    PRC_ORQ_PERSISTIR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_PERSISTIR_CONCEPTOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    -- El amparo adicional no toca desfase, arrendatarios, deuda ni integraciones finales
    IF V_MODO <> 'D' THEN
      PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF V_MODO <> ''D''');
      PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_DESFASE RN-NEW-86');
      PRC_ORQ_PERSISTIR_DESFASE(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_PERSISTIR_DESFASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      IF V_MODO = 'A' THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama IF V_MODO = ''A''');
        PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_ARRENDATARIOS');
        PRC_ORQ_PERSISTIR_ARRENDATARIOS(P_ENTRADA, P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_ARRENDATARIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
          PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_PERSISTIR_ARRENDATARIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
          RETURN;
        END IF;
      END IF;
      PRC_TRZ('ANTES   PRC_ORQ_CERRAR_DEUDA');
      PRC_ORQ_CERRAR_DEUDA(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CERRAR_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_CERRAR_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
      PRC_TRZ('ANTES   PRC_ORQ_INTEGRACIONES_FINALES');
      PRC_ORQ_INTEGRACIONES_FINALES(P_ENTRADA, P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_INTEGRACIONES_FINALES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        PRC_TRZ('[PRC_ORQ_REGISTRAR] rama RETURN: se corta el flujo tras PRC_ORQ_INTEGRACIONES_FINALES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        RETURN;
      END IF;
    END IF;
    P_CTX.SALIDA.NMRO_SNSTRO  := P_CTX.SNA_NMRO_SNSTRO;
    P_CTX.SALIDA.RAM_CDGO     := P_CTX.SNA_RAM_CDGO;
    P_CTX.SALIDA.FCHA_MRA     := P_CTX.FCHA_MRA;
    P_CTX.SALIDA.ADVERTENCIAS := P_CTX.ADVERTENCIAS;
  END PRC_ORQ_REGISTRAR;

  /*
   * RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61
   * Valida y propaga la anulacion logica: aviso en estado 06 y pago 02, deuda anulada, cobranza y
   * liquidaciones. No consulta permisos (RN-048, decision D-05): la autorizacion queda a cargo de la
   * capa que invoca la API. No se exponen borrado de aviso, amparo ni deuda: las guardas de borrado
   * (RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61) se cumplen por construccion.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_ANULAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                           P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_TRZ('ANTES   PRC_VALIDAR_ENTRADA_ANULACION RN-046');
    PRC_VALIDAR_ENTRADA_ANULACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_ENTRADA_ANULACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_ANULAR RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61] rama RETURN: se corta el flujo tras PRC_VALIDAR_ENTRADA_ANULACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30');
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_ANULAR RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_PAGOS_ANULACION RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045');
    PRC_VALIDAR_PAGOS_ANULACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_PAGOS_ANULACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_ANULAR RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61] rama RETURN: se corta el flujo tras PRC_VALIDAR_PAGOS_ANULACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ANULAR_AVISO_Y_DEUDA RN-041, RN-234-A, RN-234-B');
    PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ANULAR_AVISO_Y_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_ANULAR RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61] rama RETURN: se corta el flujo tras PRC_ANULAR_AVISO_Y_DEUDA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES RN-234-C, RN-234-D, RN-047');
    PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_ANULAR;

  /*
   * Borrar concepto: valida la entrada y el borrado, verifica que queden conceptos, borra la deuda
   * del concepto y ajusta totales, borra la fila de VLRES_SNSTROS y despues invoca a liquidacion (DA-19).
   * Origen: orquestacion del borrado de concepto (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_BORRAR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_TRZ('ANTES   PRC_VALIDAR_ENTRADA_BORRADO');
    PRC_VALIDAR_ENTRADA_BORRADO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_ENTRADA_BORRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_VALIDAR_ENTRADA_BORRADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_CARGAR_AVISO_EXISTENTE RN-232, RN-NEW-30');
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_CARGAR_AVISO_EXISTENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_BORRADO_CONCEPTO RN-181, RN-182');
    PRC_VALIDAR_BORRADO_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_BORRADO_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_VALIDAR_BORRADO_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_VALIDAR_CONCEPTOS_MINIMOS RN-NEW-104');
    PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_CONCEPTOS_MINIMOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_VALIDAR_CONCEPTOS_MINIMOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES RN-183-A');
    PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_ELIMINAR_CONCEPTO_VALOR RN-NEW-95');
    PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ELIMINAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama RETURN: se corta el flujo tras PRC_ELIMINAR_CONCEPTO_VALOR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      RETURN;
    END IF;
    PRC_TRZ('ANTES   PRC_INVOCAR_BORRADO_LIQUIDACION RN-229');
    PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INVOCAR_BORRADO_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_BORRAR_CONCEPTO;

  /*
   * Copia a la salida de la consulta los datos calculados en el contexto: titular, poliza, fechas,
   * periodos, banderas, el riesgo (vigente V o de recibos R) y los conceptos sugeridos (origen S),
   * que se agregan despues de los conceptos existentes (origen E). Corrige D-2 de las pruebas por regla.
   * Origen: operacion publica de consulta (sin origen directo en la forma)
   * @param P_CTX contexto de la operacion; recibe CONSULTA completa
   */
  PROCEDURE PRC_ARMAR_SALIDA_CONSULTA(P_CTX IN OUT T_CONTEXTO) IS
    V_RIESGO   T_RIESGO_CONSULTA;
    V_CONCEPTO T_CONCEPTO_CONSULTA;
    V_VACIO    T_CONCEPTO_CONSULTA;
    V_INDICE   PLS_INTEGER;
  BEGIN
    P_CTX.CONSULTA.PRS_TPO_IDNTFCCION  := P_CTX.PRS_TPO_IDNTFCCION;
    P_CTX.CONSULTA.PRS_NMRO_IDNTFCCION := P_CTX.PRS_NMRO_IDNTFCCION;
    P_CTX.CONSULTA.PRS_NMBRE           := P_CTX.PRS_NMBRE;
    P_CTX.CONSULTA.NMRO_PLZA           := P_CTX.NMRO_PLZA;
    P_CTX.CONSULTA.CLSE_PLZA           := P_CTX.CLSE_PLZA;
    P_CTX.CONSULTA.RAM_CDGO            := P_CTX.RAM_CDGO;
    P_CTX.CONSULTA.POLIZA_SIMON        := P_CTX.POLIZA_SIMON;
    P_CTX.CONSULTA.TIPO_POLIZA         := P_CTX.TIPO_POLIZA;
    P_CTX.CONSULTA.MARCA_POLIZA        := P_CTX.MARCA_POLIZA;
    P_CTX.CONSULTA.PRDO_CARENCIA       := P_CTX.PRDO_CARENCIA;
    P_CTX.CONSULTA.FCHA_AVISO          := P_CTX.FCHA_AVISO;
    P_CTX.CONSULTA.FCHA_MRA            := P_CTX.FCHA_MRA;
    P_CTX.CONSULTA.FCHA_DSDE_COBRO     := P_CTX.FCHA_DSDE_COBRO;
    P_CTX.CONSULTA.FCHA_HSTA_COBRO     := P_CTX.FCHA_HSTA_COBRO;
    P_CTX.CONSULTA.FCHA_PGO            := P_CTX.FCHA_PGO;
    P_CTX.CONSULTA.PRDO_PGO            := P_CTX.PRDO_PGO;
    P_CTX.CONSULTA.PERIODOS            := P_CTX.PERIODOS;
    P_CTX.CONSULTA.FCHA_DSCPCION       := P_CTX.FCHA_DSCPCION;
    P_CTX.CONSULTA.PUEDE_DESOCUPAR     := P_CTX.PUEDE_DESOCUPAR;
    P_CTX.CONSULTA.REQUIERE_DIRECCION  := P_CTX.REQUIERE_DIRECCION;
    P_CTX.CONSULTA.RIESGOS.DELETE;
    IF P_CTX.HAY_RIESGO_VIGENTE = 'S' OR P_CTX.HAY_RIESGO_RECIBOS = 'S' THEN
      PRC_TRZ('[PRC_ARMAR_SALIDA_CONSULTA] rama IF P_CTX.HAY_RIESGO_VIGENTE = ''S'' OR P_CTX.HAY_RIESGO_RECIBOS = ''S''');
      V_RIESGO.NMRO_PLZA          := P_CTX.NMRO_PLZA;
      V_RIESGO.CLSE_PLZA          := P_CTX.CLSE_PLZA;
      V_RIESGO.RAM_CDGO           := P_CTX.RAM_CDGO;
      V_RIESGO.CDGO_AMPRO         := C_AMPARO_BASICO;
      V_RIESGO.VLOR_ASGRDO_FLTNTE := P_CTX.VLOR_ASGRDO_FLTNTE;
      IF P_CTX.HAY_RIESGO_VIGENTE = 'S' THEN
        PRC_TRZ('[PRC_ARMAR_SALIDA_CONSULTA] rama IF P_CTX.HAY_RIESGO_VIGENTE = ''S''');
        V_RIESGO.FCHA_DSDE_ACTUAL := P_CTX.RV_FCHA_DSDE;
        V_RIESGO.FCHA_HSTA_ACTUAL := P_CTX.RV_FCHA_HSTA;
        V_RIESGO.ORIGEN           := 'V';
      ELSE
        PRC_TRZ('[PRC_ARMAR_SALIDA_CONSULTA] rama ELSE de IF P_CTX.HAY_RIESGO_VIGENTE = ''S''');
        V_RIESGO.FCHA_DSDE_ACTUAL := P_CTX.RR_FCHA_DSDE_ACTUAL;
        V_RIESGO.FCHA_HSTA_ACTUAL := P_CTX.RR_FCHA_HSTA_ACTUAL;
        V_RIESGO.ORIGEN           := 'R';
      END IF;
      P_CTX.CONSULTA.RIESGOS(1) := V_RIESGO;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := V_VACIO;
      V_CONCEPTO.CNCPTO_VLOR          := P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR;
      V_CONCEPTO.DSCRPCION            := P_CTX.CONCEPTOS(V_INDICE).DSCRPCION;
      V_CONCEPTO.TPO_VLOR             := P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR;
      V_CONCEPTO.CDGO_AMPRO           := C_AMPARO_BASICO;
      V_CONCEPTO.PRDOS                := P_CTX.CONCEPTOS(V_INDICE).PRDOS;
      V_CONCEPTO.VLOR_AVSDO           := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO         := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO;
      V_CONCEPTO.VLOR_AVSDO_MENSUAL   := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO;
      V_CONCEPTO.ASGRDO               := P_CTX.CONCEPTOS(V_INDICE).DRV_ASGRDO;
      V_CONCEPTO.FCHA_DSDE1           := P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1;
      V_CONCEPTO.FCHA_HSTA1           := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1;
      V_CONCEPTO.DIAS1                := P_CTX.CONCEPTOS(V_INDICE).DIAS1;
      V_CONCEPTO.VLOR1                := P_CTX.CONCEPTOS(V_INDICE).VLOR1;
      V_CONCEPTO.FCHA_DSDE2           := P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2;
      V_CONCEPTO.FCHA_HSTA2           := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2;
      V_CONCEPTO.DIAS2                := P_CTX.CONCEPTOS(V_INDICE).DIAS2;
      V_CONCEPTO.VLOR2                := P_CTX.CONCEPTOS(V_INDICE).VLOR2;
      V_CONCEPTO.ORIGEN               := 'S';
      P_CTX.CONSULTA.CONCEPTOS(P_CTX.CONSULTA.CONCEPTOS.COUNT + 1) := V_CONCEPTO;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_ARMAR_SALIDA_CONSULTA;

  /* ==========================================================================
     SECCION 7: API publica
     ========================================================================== */

  /*
   * Consulta de solo lectura de la solicitud. Valida la entrada, carga la cabecera, calcula fechas
   * y periodos, sugiere los conceptos y devuelve los listados (riesgos, avisos, arrendatarios).
   * No escribe ni hace COMMIT. Nunca propaga excepciones: devuelve T_RESULTADO.
   * Origen: operacion publica de consulta (sin origen directo en la forma)
   * @param P_ENTRADA   datos de entrada de la consulta
   * @param P_CONSULTA  datos de la solicitud consultada
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONSULTA  OUT T_CONSULTA_SOLICITUD,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_TRZ('=== INICIO PRC_CONSULTAR_SOLICITUD solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' ' || 'usuario=' || P_ENTRADA.P_USUARIO);
    PRC_SET_OK('Consulta realizada', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_TRZ('ANTES   PRC_VALIDAR_ENTRADA_CONSULTA');
    PRC_VALIDAR_ENTRADA_CONSULTA(P_ENTRADA, V_CTX, V_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_ENTRADA_CONSULTA' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama IF V_RES.CODIGO = C_OK');
      PRC_TRZ('ANTES   PRC_ORQ_CONSULTAR_CABECERA RN-NEW-19');
      PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA, V_CTX, V_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CONSULTAR_CABECERA' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama IF V_RES.CODIGO = C_OK');
      PRC_TRZ('ANTES   PRC_ORQ_CONSULTAR_FECHAS');
      PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA, V_CTX, V_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CONSULTAR_FECHAS' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama IF V_RES.CODIGO = C_OK');
      PRC_TRZ('ANTES   PRC_ORQ_CARGAR_CONCEPTOS_ALTA RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32');
      PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, V_CTX, V_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CARGAR_CONCEPTOS_ALTA' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama IF V_RES.CODIGO = C_OK');
      PRC_TRZ('ANTES   PRC_ORQ_CONSULTAR_LISTADOS');
      PRC_ORQ_CONSULTAR_LISTADOS(P_ENTRADA, V_CTX, V_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CONSULTAR_LISTADOS' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama IF V_RES.CODIGO = C_OK');
      PRC_SET_OK('Consulta realizada', V_RES);
    END IF;
    PRC_TRZ('ANTES   PRC_ARMAR_SALIDA_CONSULTA');
    PRC_ARMAR_SALIDA_CONSULTA(V_CTX);
    PRC_TRZ('DESPUES PRC_ARMAR_SALIDA_CONSULTA');
    P_CONSULTA := V_CTX.CONSULTA;
    P_CONSULTA.ADVERTENCIAS := V_CTX.ADVERTENCIAS;
    PRC_TRZ('=== FIN PRC_CONSULTAR_SOLICITUD codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CONSULTAR_SOLICITUD] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      PRC_TRZ('ANTES   PRC_ARMAR_SALIDA_CONSULTA');
      PRC_ARMAR_SALIDA_CONSULTA(V_CTX);
      PRC_TRZ('DESPUES PRC_ARMAR_SALIDA_CONSULTA');
      P_CONSULTA := V_CTX.CONSULTA;
      PRC_TRZ('=== FIN PRC_CONSULTAR_SOLICITUD codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
      P_RESULTADO := V_RES;
  END PRC_CONSULTAR_SOLICITUD;

  /*
   * RN-158
   * Alta o modificacion del aviso, o alta de un amparo adicional, en una sola transaccion.
   * La orquestacion valida todo antes de escribir. Con P_CONFIRMAR en TRUE hace un unico COMMIT
   * al final si el resultado es OK y ROLLBACK ante cualquier error. Con FALSE no confirma ni
   * deshace: el llamador decide. Nunca propaga excepciones.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA   datos de entrada del registro
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_SALIDA    siniestro registrado y advertencias
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_REGISTRAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_SALIDA    OUT T_SALIDA_REGISTRO,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_TRZ('=== INICIO PRC_REGISTRAR_SINIESTRO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    PRC_SET_OK('Siniestro registrado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_TRZ('ANTES   PRC_ORQ_REGISTRAR');
    PRC_ORQ_REGISTRAR(P_ENTRADA, V_CTX, V_RES);
    PRC_TRZ('DESPUES PRC_ORQ_REGISTRAR' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_REGISTRAR_SINIESTRO RN-158] rama IF V_RES.CODIGO = C_OK');
      PRC_SET_OK('Siniestro registrado', V_RES);
      P_SALIDA := V_CTX.SALIDA;
      P_SALIDA.ADVERTENCIAS := V_CTX.ADVERTENCIAS;
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_REGISTRAR_SINIESTRO RN-158] rama IF P_CONFIRMAR');
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      PRC_TRZ('[PRC_REGISTRAR_SINIESTRO RN-158] rama ELSIF P_CONFIRMAR');
      ROLLBACK;
    END IF;
    PRC_TRZ('=== FIN PRC_REGISTRAR_SINIESTRO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_REGISTRAR_SINIESTRO RN-158] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_REGISTRAR_SINIESTRO RN-158] rama IF P_CONFIRMAR');
        ROLLBACK;
        PRC_LOG('REGISTRAR_SINIESTRO', 'rollback ' || V_RES.CODIGO);
      END IF;
      PRC_TRZ('=== FIN PRC_REGISTRAR_SINIESTRO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
      P_RESULTADO := V_RES;
  END PRC_REGISTRAR_SINIESTRO;

  /*
   * RN-NEW-49
   * Anula el aviso (estado 06, pago 02) y la deuda. Confirma sin pedir confirmacion adicional y
   * devuelve 'El siniestro ha sido anulado'. No usa la fecha de pago. Con P_CONFIRMAR en TRUE hace
   * COMMIT si el resultado es OK y ROLLBACK ante error; con FALSE el llamador decide.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
   * @param P_ENTRADA   datos de entrada de la anulacion
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_ANULAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_TRZ('=== INICIO PRC_ANULAR_SINIESTRO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    PRC_SET_OK('El siniestro ha sido anulado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_TRZ('ANTES   PRC_ORQ_ANULAR RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61');
    PRC_ORQ_ANULAR(P_ENTRADA, V_CTX, V_RES);
    PRC_TRZ('DESPUES PRC_ORQ_ANULAR' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_ANULAR_SINIESTRO RN-NEW-49] rama IF V_RES.CODIGO = C_OK');
      PRC_SET_OK('El siniestro ha sido anulado', V_RES);
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_ANULAR_SINIESTRO RN-NEW-49] rama IF P_CONFIRMAR');
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      PRC_TRZ('[PRC_ANULAR_SINIESTRO RN-NEW-49] rama ELSIF P_CONFIRMAR');
      ROLLBACK;
    END IF;
    PRC_TRZ('=== FIN PRC_ANULAR_SINIESTRO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ANULAR_SINIESTRO RN-NEW-49] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_ANULAR_SINIESTRO RN-NEW-49] rama IF P_CONFIRMAR');
        ROLLBACK;
        PRC_LOG('ANULAR_SINIESTRO', 'rollback ' || V_RES.CODIGO);
      END IF;
      PRC_TRZ('=== FIN PRC_ANULAR_SINIESTRO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
      P_RESULTADO := V_RES;
  END PRC_ANULAR_SINIESTRO;

  /*
   * Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones.
   * Con P_CONFIRMAR en TRUE hace COMMIT si el resultado es OK y ROLLBACK ante error;
   * con FALSE el llamador decide.
   * Origen: operacion publica de borrado de concepto (sin origen directo en la forma)
   * @param P_ENTRADA   datos de entrada del borrado
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_BORRAR_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_TRZ('=== INICIO PRC_BORRAR_CONCEPTO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    PRC_SET_OK('Concepto borrado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_TRZ('ANTES   PRC_ORQ_BORRAR_CONCEPTO');
    PRC_ORQ_BORRAR_CONCEPTO(P_ENTRADA, V_CTX, V_RES);
    PRC_TRZ('DESPUES PRC_ORQ_BORRAR_CONCEPTO' || ' codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA);
    IF V_RES.CODIGO = C_OK THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO] rama IF V_RES.CODIGO = C_OK');
      PRC_SET_OK('Concepto borrado', V_RES);
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_BORRAR_CONCEPTO] rama IF P_CONFIRMAR');
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO] rama ELSIF P_CONFIRMAR');
      ROLLBACK;
    END IF;
    PRC_TRZ('=== FIN PRC_BORRAR_CONCEPTO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        PRC_TRZ('[PRC_BORRAR_CONCEPTO] rama IF P_CONFIRMAR');
        ROLLBACK;
        PRC_LOG('BORRAR_CONCEPTO', 'rollback ' || V_RES.CODIGO);
      END IF;
      PRC_TRZ('=== FIN PRC_BORRAR_CONCEPTO codigo=' || V_RES.CODIGO || ' regla=' || V_RES.REGLA || ' mensaje=' || SUBSTR(V_RES.MENSAJE, 1, 150));
      P_RESULTADO := V_RES;
  END PRC_BORRAR_CONCEPTO;
END PKG_RGSTRO_SNSTROS;
/
