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
    SNA_DSCRPCION_ESTDO        VARCHAR2(1),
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
    IF V_MENSAJE IS NULL OR INSTR(UPPER(V_MENSAJE), 'ORA-') > 0 THEN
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
      PRC_SET_ERROR(C_ERR_SINIESTRO_YA_EXISTE,
                    'Existe un Registro para el mismo Siniestro y Ramo', 'RN-254-A', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-00001') > 0 AND INSTR(V_ERROR, '.AMS_PK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_REGISTRO_DUPLICADO,
                    'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro',
                    'RN-254-B', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-00001') > 0 AND INSTR(V_ERROR, '.VSN_PK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_REGISTRO_DUPLICADO,
                    'Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto',
                    'RN-254-C', P_RES);
    ELSE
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
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra', 'RN-252-A', P_RES);
    ELSIF INSTR(V_ERROR, '.PES_SNA_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Pagos Efectuados Siniestros',
                    'RN-252-B', P_RES);
    ELSIF INSTR(V_ERROR, '.OBS_SNA_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros',
                    'RN-252-C', P_RES);
    ELSIF INSTR(V_ERROR, '.LQS_SNA_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros',
                    'RN-252-D', P_RES);
    ELSIF INSTR(V_ERROR, '.CND_SNA_FK)') > 0 THEN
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
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros',
                    'RN-252-F', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-02292') > 0 AND INSTR(V_ERROR, '.AJS_SNA_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros',
                    'RN-252-G', P_RES);
    ELSIF INSTR(V_ERROR, 'ORA-02291') > 0 AND INSTR(V_ERROR, '.SNA_RMO_FK)') > 0 THEN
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
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros',
                    'RN-107-A', P_RES);
    ELSIF INSTR(V_ERROR, '.VPE_AMS_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Pagos Efectuados',
                    'RN-107-B', P_RES);
    ELSIF INSTR(V_ERROR, '.VLD_AMS_FK)') > 0 THEN
      PRC_SET_ERROR(C_ERR_BORRADO_CON_HIJOS,
                    'No Puede borrar Amparos Siniestros mientras existan Valores Deudas',
                    'RN-107-C', P_RES);
    ELSIF INSTR(V_ERROR, '.VAJ_AMS_FK)') > 0 THEN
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
      V_MENSAJE := SUBSTR(V_MENSAJE, V_POS + 11);
    END IF;
    V_POS := INSTR(V_MENSAJE, CHR(10));
    IF V_POS > 0 THEN
      V_MENSAJE := SUBSTR(V_MENSAJE, 1, V_POS - 1);
    END IF;
    V_MENSAJE := TRIM(V_MENSAJE);
    IF V_MENSAJE IS NULL THEN
      PRC_SET_ERROR(C_ERR_ERROR_BD_USUARIO, NULL, 'RN-256-B', P_RES);
    ELSE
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
    P_RES.CODIGO := C_OK;
    IF V_CODIGO IN (1, 2290) THEN
      PRC_MAPEAR_PK_DUPLICADA(P_SQLERRM, P_RES);
    ELSIF V_CODIGO = 2292 THEN
      PRC_MAPEAR_FK_AVISO_HIJOS_1(P_SQLERRM, P_RES);
      IF P_RES.CODIGO = C_OK THEN
        PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM, P_RES);
      END IF;
      IF P_RES.CODIGO = C_OK THEN
        PRC_MAPEAR_FK_AMPARO_HIJOS(P_SQLERRM, P_RES);
      END IF;
    ELSIF V_CODIGO = 2291 THEN
      PRC_MAPEAR_FK_AVISO_HIJOS_2(P_SQLERRM, P_RES);
    ELSIF V_CODIGO BETWEEN 20000 AND 20999 THEN
      PRC_MAPEAR_ERROR_USUARIO_BD(P_SQLERRM, P_RES);
    ELSIF V_CODIGO = 3114 THEN
      PRC_LOG('CONEXION', SUBSTR(P_SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_DEP_CONEXION, 'Servicio no disponible, intente de nuevo', NULL, P_RES);
    END IF;
    IF P_RES.CODIGO = C_OK THEN
      PRC_LOG('EXCEPCION', P_SQLCODE || ' ' || SUBSTR(P_SQLERRM, 1, 40));
      PRC_SET_ERROR(C_ERR_INTERNO, 'Error interno al procesar la solicitud', NULL, P_RES);
    END IF;
  END PRC_MAPEAR_EXCEPCION;
