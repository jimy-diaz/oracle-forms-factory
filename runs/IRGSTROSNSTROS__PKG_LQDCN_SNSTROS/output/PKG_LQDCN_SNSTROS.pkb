CREATE OR REPLACE PACKAGE BODY ADMSISA.PKG_LQDCN_SNSTROS AS

  G_TRAZA BOOLEAN := TRUE; -- apagar con FALSE para silenciar las trazas de depuracion

  /* ======================================================================
     SECCION 1: tipo de contexto y utilidades de resultado y log
     ====================================================================== */

  -- Modos de liquidacion que fija el orquestador en el contexto
  C_MODO_GENERAR          CONSTANT VARCHAR2(10) := 'GENERAR';
  C_MODO_CAMBIAR          CONSTANT VARCHAR2(10) := 'CAMBIAR';

  -- Categorias del resultado (FUN_CATEGORIA)
  C_CAT_OK                CONSTANT VARCHAR2(20) := 'OK';
  C_CAT_VALIDACION        CONSTANT VARCHAR2(20) := 'VALIDACION';
  C_CAT_NO_ENCONTRADO     CONSTANT VARCHAR2(20) := 'NO_ENCONTRADO';
  C_CAT_CONFLICTO         CONSTANT VARCHAR2(20) := 'CONFLICTO';
  C_CAT_NOTIFICACION      CONSTANT VARCHAR2(20) := 'NOTIFICACION';
  C_CAT_DEPENDENCIA       CONSTANT VARCHAR2(20) := 'DEPENDENCIA';
  C_CAT_INTERNO           CONSTANT VARCHAR2(20) := 'INTERNO';

  -- Limites de los rangos de codigos de resultado
  C_RANGO_NTF_DESDE       CONSTANT PLS_INTEGER := 1100;
  C_RANGO_NTF_HASTA       CONSTANT PLS_INTEGER := 1199;
  C_RANGO_DEPEND_DESDE    CONSTANT PLS_INTEGER := 2000;
  C_RANGO_DEPEND_HASTA    CONSTANT PLS_INTEGER := 2999;
  C_RANGO_INTERNO_DESDE   CONSTANT PLS_INTEGER := 3000;

  -- Errores de triggers de base de datos que se mapean a C_ERR_TRIGGER_BD
  C_ORA_TRIGGER_DESDE     CONSTANT PLS_INTEGER := -20506;
  C_ORA_TRIGGER_AUT_DVA   CONSTANT PLS_INTEGER := -20020;
  C_ORA_TRIGGER_AUT_ESTDO CONSTANT PLS_INTEGER := -20021;

  -- Longitudes y textos genericos
  C_LONG_MENSAJE          CONSTANT PLS_INTEGER := 500;
  C_LONG_CLIENT_INFO      CONSTANT PLS_INTEGER := 64;
  C_SEPARADOR_MENSAJES    CONSTANT VARCHAR2(3) := ' | ';
  C_MSG_CONEXION          CONSTANT VARCHAR2(100) := 'Servicio de base de datos no disponible. Intente de nuevo.';
  C_MSG_TRIGGER_BD        CONSTANT VARCHAR2(100) := 'La base de datos rechazo la operacion.';
  C_MSG_INTERNO           CONSTANT VARCHAR2(100) := 'Error interno al procesar la operacion.';

  /* Notificacion que no detiene la operacion (C_NTF_*). */
  TYPE T_NOTIFICACION IS RECORD (
    CODIGO   PLS_INTEGER,
    MENSAJE  VARCHAR2(500),
    REGLA    VARCHAR2(30)
  );

  TYPE T_LISTA_NOTIFICACIONES IS TABLE OF T_NOTIFICACION INDEX BY PLS_INTEGER;

  /* Contexto de una operacion: entrada (copia modificable), datos cargados de la base,
     calculos intermedios y marcas de decision. Todos los procedimientos posteriores lo reciben. */
  TYPE T_CONTEXTO IS RECORD (
    -- Operacion y entrada
    OPERACION                 VARCHAR2(30),
    MODO                      VARCHAR2(10),
    ENTRADA                   T_ENTRADA,
    NOTIFICACIONES            T_LISTA_NOTIFICACIONES,

    -- Aviso (PRC_CARGAR_AVISO)
    AVS_NMRO_PLZA             NUMBER,
    AVS_CLSE_PLZA             VARCHAR2(2),
    AVS_RAM_CDGO              VARCHAR2(2),
    AVS_NMRO_CRTFCDO          NUMBER,
    AVS_DSCRPCION_ESTDO       AVSOS_SNSTROS.SNA_DSCRPCION_ESTDO%TYPE,
    AVS_VLOR_AVSDO            NUMBER,
    AVS_VLOR_CNSTTDO          NUMBER,

    -- Concepto del producto (PRC_CARGAR_TIPO_CONCEPTO)
    CNC_TPO_VLOR              VARCHAR2(1),
    CNC_DSCRPCION             VARCHAR2(200),
    CNC_VLOR_BSE              VARCHAR2(4),

    -- Valores previos al cambio (PRC_CARGAR_VALORES_PREVIOS)
    CNC_REGISTRADO            BOOLEAN,
    SVE_PRDOS                 NUMBER,
    SVE_VLOR_AVSDO            NUMBER,
    SVE_VLOR_CNSTTDO          NUMBER,
    SVE_AMP_VLOR_AVSDO        NUMBER,
    SVE_AMP_VLOR_CNSTTDO      NUMBER,

    -- Asegurado vigente, desocupacion, poliza, tarifa y tipo de amparo
    VLOR_ASEGURADO_VIGENTE    NUMBER,
    FCHA_DSCPCION             DATE,
    POL_SUC_CDGO              VARCHAR2(10),
    POL_SUC_CIA_CDGO          VARCHAR2(10),
    POL_TPOPLZA               VARCHAR2(10),
    TPO_TSA                   VARCHAR2(1),
    TPO_AMPARO                VARCHAR2(10),
    DESTINO_INMUEBLE          VARCHAR2(10),
    DIVISION_POLITICA         NUMBER,

    -- Fecha de pago y periodos
    FCHA_PGO                  DATE,
    SNA_PRDO                  VARCHAR2(20),
    PERIODO_SEGURO            VARCHAR2(20),

    -- Totales y acumulados del avisado y del constituido
    AVSDO_TOTAL               NUMBER,
    CNSTTDO_TOTAL             NUMBER,
    ACUM_AMP_VLOR_AVSDO       NUMBER,
    ACUM_AMP_VLOR_CNSTTDO     NUMBER,
    ACUM_SNS_VLOR_AVSDO       NUMBER,
    ACUM_SNS_VLOR_CNSTTDO     NUMBER,
    ACUM_DVA_VLOR_AVSDO       NUMBER,
    ACUM_DVA_VLOR_CNSTTDO     NUMBER,

    -- Marcas de decision del cambio de seguro
    EJECUTA_CAMBIO_SEGURO     BOOLEAN,
    REQUIERE_AUMENTO          BOOLEAN,
    CAMBIO_SEGURO_FALLIDO     BOOLEAN,

    -- Aumento al seguro y novedad
    FCHA_NOVEDAD              DATE,
    CDGO_NOVEDAD              VARCHAR2(2),
    CERTIFICADO_AUMENTO       NUMBER,
    RCH_CDGO                  NUMBER,
    RCH_TPO_CDGO              VARCHAR2(1),
    RCH_DSCRPCION             RCHZOS_NVDDES.RCN_DSCRPCION%TYPE,
    RCH_NO_BLOQUEANTE         BOOLEAN,
    MENSAJE_OPERACION         VARCHAR2(500),
    MENSAJE_INFORMATIVO       VARCHAR2(500),
    MENSAJE_NOVEDAD           VARCHAR2(500),
    ENTRO                     NUMBER,

    -- Calculo de la liquidacion
    LIQUIDAR1                 BOOLEAN,
    LIQUIDAR2                 BOOLEAN,
    GENERA_LIQUIDACION        BOOLEAN,
    MENOR_VLOR1               NUMBER,
    MENOR_VLOR2               NUMBER,
    VLOR_DIARIO1              NUMBER,
    VLOR_DIARIO2              NUMBER,
    FCHA_DSDE_EVALUADA        DATE,

    -- Valores a guardar en VLRES_SNSTROS
    VLOR_AVSDO_PERSISTIR      NUMBER,
    VLOR_CNSTTDO_PERSISTIR    NUMBER
  );

  /* Retorna la categoria de un codigo de resultado.
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (catalogo de codigos).
     @param P_CODIGO codigo de resultado (0 = OK)
     @return OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA o INTERNO */
  FUNCTION FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    IF P_CODIGO IS NULL OR P_CODIGO = C_OK THEN
      RETURN C_CAT_OK;
    ELSIF P_CODIGO IN (C_ERR_AVISO_NO_ENCONTRADO, C_ERR_FECHA_PAGO_NO_ENCONTRADA) THEN
      RETURN C_CAT_NO_ENCONTRADO;
    ELSIF P_CODIGO IN (C_ERR_CAMBIO_VLOR_SINIESTRO, C_ERR_EDICION_CONCEPTO_REGISTRADO) THEN
      RETURN C_CAT_CONFLICTO;
    ELSIF P_CODIGO BETWEEN C_RANGO_NTF_DESDE AND C_RANGO_NTF_HASTA THEN
      RETURN C_CAT_NOTIFICACION;
    ELSIF P_CODIGO BETWEEN C_RANGO_DEPEND_DESDE AND C_RANGO_DEPEND_HASTA THEN
      RETURN C_CAT_DEPENDENCIA;
    ELSIF P_CODIGO >= C_RANGO_INTERNO_DESDE THEN
      RETURN C_CAT_INTERNO;
    END IF;
    RETURN C_CAT_VALIDACION;
  END FUN_CATEGORIA;

  /* Indica si un codigo de resultado es un error (distinto de OK y de las notificaciones).
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (catalogo de codigos).
     @param P_CODIGO codigo de resultado
     @return TRUE si el codigo es un error */
  FUNCTION FUN_ES_ERROR(P_CODIGO IN PLS_INTEGER) RETURN BOOLEAN IS
  BEGIN
    IF P_CODIGO IS NULL OR P_CODIGO = C_OK THEN
      RETURN FALSE;
    END IF;
    RETURN P_CODIGO NOT BETWEEN C_RANGO_NTF_DESDE AND C_RANGO_NTF_HASTA;
  END FUN_ES_ERROR;

  /* Deja el resultado en OK.
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (contrato publico).
     @param P_RES resultado que se llena (OUT) */
  PROCEDURE PRC_SET_OK(P_RES OUT T_RESULTADO) IS
  BEGIN
    P_RES.CODIGO    := C_OK;
    P_RES.ESTADO    := C_ESTADO_OK;
    P_RES.CATEGORIA := C_CAT_OK;
    P_RES.MENSAJE   := NULL;
    P_RES.REGLA     := NULL;
  END PRC_SET_OK;

  /* Traza el detalle tecnico con SET_CLIENT_INFO. El detalle no llega al consumidor.
     Reglas: ninguna (utilidad de log).
     Origen: convencion del equipo (trazabilidad).
     @param P_TEXTO detalle a trazar (se recorta al maximo de SET_CLIENT_INFO) */
  PROCEDURE PRC_LOG(P_TEXTO IN VARCHAR2) IS
  BEGIN
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(SUBSTRB(P_TEXTO, 1, C_LONG_CLIENT_INFO));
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

  /* Llena el resultado con un error saneado.
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (contrato publico).
     @param P_CODIGO codigo de error C_ERR_*
     @param P_MENSAJE mensaje para el consumidor
     @param P_REGLA etiqueta RN-xx que origina el error
     @param P_RES resultado que se llena (OUT) */
  PROCEDURE PRC_SET_ERROR(P_CODIGO  IN PLS_INTEGER,
                          P_MENSAJE IN VARCHAR2,
                          P_REGLA   IN VARCHAR2,
                          P_RES     OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('*** RECHAZO codigo=' || P_CODIGO || ' regla=' || P_REGLA || ' mensaje=' || SUBSTR(P_MENSAJE, 1, 150));
    P_RES.CODIGO    := P_CODIGO;
    P_RES.ESTADO    := C_ESTADO_ERROR;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_CODIGO);
    P_RES.MENSAJE   := SUBSTR(TRIM(REPLACE(REPLACE(P_MENSAJE, CHR(13), ' '), CHR(10), ' ')),
                              1, C_LONG_MENSAJE);
    P_RES.REGLA     := P_REGLA;
  END PRC_SET_ERROR;

  /* Crea el contexto copiando la entrada y dejando los datos cargados en nulo.
     Reglas: ninguna (utilidad de contexto).
     Origen: convencion del equipo (organizacion del cuerpo).
     @param P_ENTRADA entrada de la operacion
     @param P_OPERACION identificador de la operacion (C_OP_*)
     @param P_CTX contexto creado (OUT) */
  PROCEDURE PRC_INICIAR_CONTEXTO(P_ENTRADA   IN T_ENTRADA,
                                 P_OPERACION IN VARCHAR2,
                                 P_CTX       OUT T_CONTEXTO) IS
    V_VACIO T_CONTEXTO;
  BEGIN
    P_CTX := V_VACIO;
    P_CTX.OPERACION             := P_OPERACION;
    P_CTX.ENTRADA               := P_ENTRADA;
    P_CTX.CNC_REGISTRADO        := FALSE;
    P_CTX.EJECUTA_CAMBIO_SEGURO := FALSE;
    P_CTX.REQUIERE_AUMENTO      := FALSE;
    P_CTX.CAMBIO_SEGURO_FALLIDO := FALSE;
    P_CTX.RCH_NO_BLOQUEANTE     := FALSE;
    P_CTX.LIQUIDAR1             := FALSE;
    P_CTX.LIQUIDAR2             := FALSE;
    P_CTX.GENERA_LIQUIDACION    := FALSE;
  END PRC_INICIAR_CONTEXTO;

  /* Agrega una notificacion al contexto sin detener la operacion.
     Reglas: ninguna (utilidad de contexto).
     Origen: convencion del equipo (notificaciones).
     @param P_CODIGO codigo de notificacion C_NTF_*
     @param P_MENSAJE mensaje de la notificacion
     @param P_REGLA etiqueta RN-xx que origina la notificacion
     @param P_CTX contexto al que se agrega (IN OUT) */
  PROCEDURE PRC_AGREGAR_NOTIFICACION(P_CODIGO  IN PLS_INTEGER,
                                     P_MENSAJE IN VARCHAR2,
                                     P_REGLA   IN VARCHAR2,
                                     P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE PLS_INTEGER := P_CTX.NOTIFICACIONES.COUNT + 1;
  BEGIN
    P_CTX.NOTIFICACIONES(V_INDICE).CODIGO  := P_CODIGO;
    P_CTX.NOTIFICACIONES(V_INDICE).MENSAJE := SUBSTR(P_MENSAJE, 1, C_LONG_MENSAJE);
    P_CTX.NOTIFICACIONES(V_INDICE).REGLA   := P_REGLA;
  END PRC_AGREGAR_NOTIFICACION;

  /* Arma el resultado de una operacion exitosa: OK, o estado OK con la primera notificacion.
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (contrato publico).
     @param P_CTX contexto con las notificaciones acumuladas
     @param P_RES resultado final (OUT) */
  PROCEDURE PRC_CERRAR_RESULTADO(P_CTX IN T_CONTEXTO,
                                 P_RES OUT T_RESULTADO) IS
    V_MENSAJES VARCHAR2(4000);
    V_INDICE   PLS_INTEGER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF P_CTX.NOTIFICACIONES.COUNT = 0 THEN
      PRC_TRZ('[PRC_CERRAR_RESULTADO] rama IF P_CTX.NOTIFICACIONES.COUNT = 0');
      RETURN;
    END IF;

    V_INDICE := P_CTX.NOTIFICACIONES.FIRST;
    P_RES.CODIGO    := P_CTX.NOTIFICACIONES(V_INDICE).CODIGO;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_RES.CODIGO);
    P_RES.REGLA     := P_CTX.NOTIFICACIONES(V_INDICE).REGLA;

    WHILE V_INDICE IS NOT NULL LOOP
      IF V_MENSAJES IS NOT NULL THEN
        PRC_TRZ('[PRC_CERRAR_RESULTADO] rama IF V_MENSAJES IS NOT NULL');
        V_MENSAJES := V_MENSAJES || C_SEPARADOR_MENSAJES;
      END IF;
      V_MENSAJES := SUBSTR(V_MENSAJES || P_CTX.NOTIFICACIONES(V_INDICE).MENSAJE, 1, 4000);
      V_INDICE   := P_CTX.NOTIFICACIONES.NEXT(V_INDICE);
    END LOOP;
    P_RES.MENSAJE := SUBSTR(V_MENSAJES, 1, C_LONG_MENSAJE);
  END PRC_CERRAR_RESULTADO;

  /* Traduce una excepcion capturada por nombre a un codigo de resultado.
     El detalle tecnico va solo al log; el mensaje al consumidor es generico.
     Reglas: ninguna (utilidad de resultado).
     Origen: convencion del equipo (manejo de errores).
     @param P_SQLCODE SQLCODE de la excepcion
     @param P_SQLERRM SQLERRM de la excepcion
     @param P_RES resultado con el error (OUT) */
  PROCEDURE PRC_MAPEAR_EXCEPCION(P_SQLCODE IN PLS_INTEGER,
                                 P_SQLERRM IN VARCHAR2,
                                 P_RES     OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('*** EXCEPCION sqlcode=' || P_SQLCODE || ' ' || SUBSTR(P_SQLERRM, 1, 150));
    PRC_LOG('SQLCODE ' || P_SQLCODE || ' ' || P_SQLERRM);
    IF P_SQLCODE = C_ORA_CONEXION THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama IF P_SQLCODE = C_ORA_CONEXION');
      PRC_SET_ERROR(C_ERR_CONEXION, C_MSG_CONEXION, NULL, P_RES);
    ELSIF P_SQLCODE BETWEEN C_ORA_TRIGGER_DESDE AND C_ORA_TRIGGER_BRRDO
       OR P_SQLCODE IN (C_ORA_TRIGGER_AUT_DVA, C_ORA_TRIGGER_AUT_ESTDO) THEN
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSIF P_SQLCODE BETWEEN C_ORA_TRIGGER_DESDE AND C_ORA_TRIGGER_BRRDO OR P_SQLCODE IN (C_ORA_TRIGGER_AUT_DVA, C_ORA...');
      PRC_SET_ERROR(C_ERR_TRIGGER_BD, C_MSG_TRIGGER_BD, NULL, P_RES);
    ELSE
      PRC_TRZ('[PRC_MAPEAR_EXCEPCION] rama ELSE de IF P_SQLCODE = C_ORA_CONEXION');
      PRC_SET_ERROR(C_ERR_INTERNO, C_MSG_INTERNO, NULL, P_RES);
    END IF;
  END PRC_MAPEAR_EXCEPCION;

  /* Unica unidad que hace COMMIT o ROLLBACK (DA-21). Con P_CONFIRMAR FALSE no hace nada
     y decide el paquete de registro.
     Reglas: ninguna (utilidad de transaccion).
     Origen: convencion del equipo (transaccion), DA-21.
     @param P_CONFIRMAR TRUE para confirmar o revertir aqui
     @param P_RES resultado de la operacion; si es error se revierte */
  PROCEDURE PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR IN BOOLEAN,
                                      P_RES       IN T_RESULTADO) IS
  BEGIN
    IF NOT NVL(P_CONFIRMAR, FALSE) THEN
      PRC_TRZ('[PRC_FINALIZAR_TRANSACCION] rama IF NOT NVL(P_CONFIRMAR, FALSE)');
      RETURN;
    END IF;
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_FINALIZAR_TRANSACCION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      ROLLBACK;
    ELSE
      PRC_TRZ('[PRC_FINALIZAR_TRANSACCION] rama ELSE de IF FUN_ES_ERROR(P_RES.CODIGO)');
      COMMIT;
    END IF;
  END PRC_FINALIZAR_TRANSACCION;

  /* ======================================================================
     SECCION 2: carga de datos y precondiciones comunes
     ====================================================================== */

  /* Valida la entrada segun la operacion del contexto sin tocar la base.
     Revisa obligatorios, numeros, indicadores S/N, concepto y periodos. TRIM solo en la comparacion.
     Reglas: ninguna (validacion de entrada del contrato).
     Origen: convencion del equipo (validar toda entrada primero).
     @param P_CTX contexto con la operacion y la entrada
     @param P_RES resultado: C_ERR_ENTRADA_INVALIDA con el primer dato rechazado, u OK (OUT) */
  PROCEDURE PRC_VALIDAR_ENTRADA(P_CTX IN T_CONTEXTO,
                                P_RES OUT T_RESULTADO) IS
    V_E   T_ENTRADA := P_CTX.ENTRADA;
    V_OP  VARCHAR2(30) := P_CTX.OPERACION;
    V_MSG VARCHAR2(200);

    V_P1_COMPLETO BOOLEAN;
    V_P2_COMPLETO BOOLEAN;
    V_P1_ALGUNO   BOOLEAN;
    V_P2_ALGUNO   BOOLEAN;
  BEGIN
    -- Datos basicos
    IF TRIM(V_E.P_USUARIO) IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF TRIM(V_E.P_USUARIO) IS NULL');
      V_MSG := 'El usuario es obligatorio.';
    ELSIF V_E.P_NMRO_SLCTUD IS NULL OR V_E.P_NMRO_SLCTUD <= 0 THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_E.P_NMRO_SLCTUD IS NULL OR V_E.P_NMRO_SLCTUD <= 0');
      V_MSG := 'El numero de solicitud es obligatorio y debe ser positivo.';
    ELSIF V_E.P_NMRO_SNSTRO IS NULL OR V_E.P_NMRO_SNSTRO <= 0 THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_E.P_NMRO_SNSTRO IS NULL OR V_E.P_NMRO_SNSTRO <= 0');
      V_MSG := 'El numero de siniestro es obligatorio y debe ser positivo.';
    ELSIF TRIM(V_E.P_RAM_CDGO) IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF TRIM(V_E.P_RAM_CDGO) IS NULL');
      V_MSG := 'El ramo es obligatorio.';
    ELSIF V_E.P_FCHA_MRA IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_E.P_FCHA_MRA IS NULL');
      V_MSG := 'La fecha de mora es obligatoria.';
    END IF;

    -- Amparo y concepto (no aplican al validar cuota)
    IF V_MSG IS NULL AND V_OP <> C_OP_VALIDAR_CUOTA THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_MSG IS NULL AND V_OP <> C_OP_VALIDAR_CUOTA');
      IF TRIM(V_E.P_CDGO_AMPRO) IS NULL THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF TRIM(V_E.P_CDGO_AMPRO) IS NULL');
        V_MSG := 'El codigo de amparo es obligatorio.';
      ELSIF TRIM(V_E.P_CNCPTO_VLOR) IS NULL THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF TRIM(V_E.P_CNCPTO_VLOR) IS NULL');
        V_MSG := 'El concepto de valor es obligatorio.';
      ELSIF V_OP = C_OP_GENERAR_LIQUIDACION
        AND TRIM(V_E.P_CNCPTO_VLOR) NOT IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_OP = C_OP_GENERAR_LIQUIDACION AND TRIM(V_E.P_CNCPTO_VLOR) NOT IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA)');
        V_MSG := 'Solo se liquidan los conceptos ' || C_CNF_CNCPTO_CANON || ' y ' || C_CNF_CNCPTO_CUOTA || '.';
      END IF;
    END IF;

    -- Valores segun la operacion
    IF V_MSG IS NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_MSG IS NULL');
      IF V_OP IN (C_OP_GENERAR_LIQUIDACION, C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO, C_OP_VALIDAR_EDICION)
         AND (V_E.P_VLOR_AVSDO IS NULL OR V_E.P_VLOR_AVSDO < 0) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_OP IN (C_OP_GENERAR_LIQUIDACION, C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO, C_OP_VALIDAR_EDICION) AND...');
        V_MSG := 'El valor avisado es obligatorio y no puede ser negativo.';
      ELSIF V_OP IN (C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO)
         AND (V_E.P_VLOR_AVSDO_PREVIO IS NULL OR V_E.P_VLOR_AVSDO_PREVIO < 0) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_OP IN (C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO) AND (V_E.P_VLOR_AVSDO_PREVIO IS NULL OR V_E.P_VLOR_...');
        V_MSG := 'El valor avisado previo es obligatorio y no puede ser negativo.';
      ELSIF V_OP = C_OP_CAMBIAR_SEGURO
         AND (TRIM(V_E.P_ADICIONALES) IS NULL OR TRIM(V_E.P_ADICIONALES) NOT IN (C_SI, C_NO)) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF V_OP = C_OP_CAMBIAR_SEGURO AND (TRIM(V_E.P_ADICIONALES) IS NULL OR TRIM(V_E.P_ADICIONALES) NOT IN (C_SI, C_...');
        V_MSG := 'El indicador de adicionales es obligatorio y debe ser S o N.';
      END IF;
    END IF;

    -- Indicadores opcionales: si vienen, deben ser S o N
    IF V_MSG IS NULL
       AND (TRIM(V_E.P_GENERA) NOT IN (C_SI, C_NO) OR TRIM(V_E.P_RETIRO) NOT IN (C_SI, C_NO)
            OR TRIM(V_E.P_CAMBIO_FECHA) NOT IN (C_SI, C_NO) OR TRIM(V_E.P_VLDO) NOT IN (C_SI, C_NO)) THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_MSG IS NULL AND (TRIM(V_E.P_GENERA) NOT IN (C_SI, C_NO) OR TRIM(V_E.P_RETIRO) NOT IN (C_SI, C_NO) OR TRIM...');
      V_MSG := 'Los indicadores de genera, retiro, cambio de fecha y validado deben ser S o N.';
    END IF;

    -- Periodos de la liquidacion
    IF V_MSG IS NULL AND V_OP = C_OP_GENERAR_LIQUIDACION THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_MSG IS NULL AND V_OP = C_OP_GENERAR_LIQUIDACION');
      V_P1_COMPLETO := V_E.P_FCHA_DSDE1 IS NOT NULL AND V_E.P_FCHA_HSTA1 IS NOT NULL
                       AND V_E.P_VLOR1 IS NOT NULL AND V_E.P_DIAS1 IS NOT NULL;
      V_P2_COMPLETO := V_E.P_FCHA_DSDE2 IS NOT NULL AND V_E.P_FCHA_HSTA2 IS NOT NULL
                       AND V_E.P_VLOR2 IS NOT NULL AND V_E.P_DIAS2 IS NOT NULL;
      V_P1_ALGUNO   := V_E.P_FCHA_DSDE1 IS NOT NULL OR V_E.P_FCHA_HSTA1 IS NOT NULL
                       OR V_E.P_VLOR1 IS NOT NULL OR V_E.P_DIAS1 IS NOT NULL;
      V_P2_ALGUNO   := V_E.P_FCHA_DSDE2 IS NOT NULL OR V_E.P_FCHA_HSTA2 IS NOT NULL
                       OR V_E.P_VLOR2 IS NOT NULL OR V_E.P_DIAS2 IS NOT NULL;
      IF NOT (V_P1_COMPLETO OR V_P2_COMPLETO) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF NOT (V_P1_COMPLETO OR V_P2_COMPLETO)');
        V_MSG := 'Debe informar al menos un periodo completo (desde, hasta, valor y dias).';
      ELSIF (V_P1_ALGUNO AND NOT V_P1_COMPLETO) OR (V_P2_ALGUNO AND NOT V_P2_COMPLETO) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF (V_P1_ALGUNO AND NOT V_P1_COMPLETO) OR (V_P2_ALGUNO AND NOT V_P2_COMPLETO)');
        V_MSG := 'Un periodo informado esta incompleto.';
      ELSIF (V_P1_COMPLETO AND (V_E.P_FCHA_HSTA1 < V_E.P_FCHA_DSDE1 OR V_E.P_VLOR1 < 0 OR V_E.P_DIAS1 < 0))
         OR (V_P2_COMPLETO AND (V_E.P_FCHA_HSTA2 < V_E.P_FCHA_DSDE2 OR V_E.P_VLOR2 < 0 OR V_E.P_DIAS2 < 0)) THEN
        PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSIF (V_P1_COMPLETO AND (V_E.P_FCHA_HSTA1 < V_E.P_FCHA_DSDE1 OR V_E.P_VLOR1 < 0 OR V_E.P_DIAS1 < 0)) OR (V_P2_CO...');
        V_MSG := 'Un periodo tiene fechas, valor o dias invalidos.';
      END IF;
    END IF;

    IF V_MSG IS NOT NULL THEN
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama IF V_MSG IS NOT NULL');
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, V_MSG, NULL, P_RES);
    ELSE
      PRC_TRZ('[PRC_VALIDAR_ENTRADA] rama ELSE de IF V_MSG IS NOT NULL');
      PRC_SET_OK(P_RES);
    END IF;
  END PRC_VALIDAR_ENTRADA;

  /* Carga el aviso del siniestro. No lee SNA_PRDO ni SNA_FCHA_PGO (DA-20).
     Reglas: ninguna (precondicion comun).
     Origen: AVSOS_SNSTROS de la forma de registro, DA-23 (SNA_NMRO_ITEM es la solicitud).
     @param P_CTX contexto; se llenan los campos AVS_* (IN OUT)
     @param P_RES resultado: C_ERR_AVISO_NO_ENCONTRADO si no hay aviso, error mapeado, u OK (OUT) */
  PROCEDURE PRC_CARGAR_AVISO(P_CTX IN OUT T_CONTEXTO,
                             P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_RAM_CDGO, SNA_NMRO_CRTFCDO,
           SNA_DSCRPCION_ESTDO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO
      INTO P_CTX.AVS_NMRO_PLZA, P_CTX.AVS_CLSE_PLZA, P_CTX.AVS_RAM_CDGO, P_CTX.AVS_NMRO_CRTFCDO,
           P_CTX.AVS_DSCRPCION_ESTDO, P_CTX.AVS_VLOR_AVSDO, P_CTX.AVS_VLOR_CNSTTDO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM   = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND SNA_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_AVISO] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_AVISO_NO_ENCONTRADO,
                    'No existe aviso para la solicitud, el siniestro y el ramo.', NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_AVISO] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_AVISO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      -- Incluye la conexion perdida (-3114); el mapeo deja el detalle solo en el log
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_AVISO;

  /* Consulta el tipo, la descripcion y el concepto base de recuperacion del concepto de valor.
     Si el concepto no existe deja el tipo en nulo y no se aplican las reglas por tipo.
     VPR_VLOR_BSE (recuperacion mensual) es distinta de VPR_VLOR_BASE (H-13).
     Reglas: RN-093.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) de la forma de registro.
     @param P_CTX contexto; se llenan los campos CNC_TPO_VLOR, CNC_DSCRPCION y CNC_VLOR_BSE (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_TIPO_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.CNC_TPO_VLOR  := NULL;
    P_CTX.CNC_DSCRPCION := NULL;
    P_CTX.CNC_VLOR_BSE  := NULL;
    IF TRIM(P_CTX.ENTRADA.P_CNCPTO_VLOR) IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_CONCEPTO] rama IF TRIM(P_CTX.ENTRADA.P_CNCPTO_VLOR) IS NULL');
      RETURN;
    END IF;

    SELECT VPR_TPO_VLOR, VPR_DSCRPCION, VPR_VLOR_BSE
      INTO P_CTX.CNC_TPO_VLOR, P_CTX.CNC_DSCRPCION, P_CTX.CNC_VLOR_BSE
      FROM VLRES_PRDCTO
     WHERE VPR_RAM_CDGO = P_CTX.AVS_RAM_CDGO
       AND VPR_CDGO     = P_CTX.ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_CONCEPTO] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('RN-093 concepto sin tipo ' || P_CTX.ENTRADA.P_CNCPTO_VLOR);
      P_CTX.CNC_TPO_VLOR  := NULL;
      P_CTX.CNC_DSCRPCION := NULL;
      P_CTX.CNC_VLOR_BSE  := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_CONCEPTO] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_TIPO_CONCEPTO;

  /* Lee de la base los valores previos al cambio (SVE_*): fila del concepto en VLRES_SNSTROS y
     totales del amparo en AMPROS_SNSTROS. Sin fila del concepto, el concepto no esta registrado.
     Reglas: RN-NEW-01.
     Origen: PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO) de la forma de registro.
     @param P_CTX contexto; se llenan CNC_REGISTRADO y los campos SVE_* (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_VALORES_PREVIOS(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.CNC_REGISTRADO := FALSE;

    BEGIN
      SELECT VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO
        INTO P_CTX.SVE_PRDOS, P_CTX.SVE_VLOR_AVSDO, P_CTX.SVE_VLOR_CNSTTDO
        FROM VLRES_SNSTROS
       WHERE VSN_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
         AND VSN_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
         AND VSN_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
         AND VSN_CNCPTO_VLOR = P_CTX.ENTRADA.P_CNCPTO_VLOR;
      P_CTX.CNC_REGISTRADO := TRUE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_VALORES_PREVIOS] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.SVE_PRDOS       := NULL;
        P_CTX.SVE_VLOR_AVSDO  := NULL;
        P_CTX.SVE_VLOR_CNSTTDO := NULL;
    END;

    BEGIN
      SELECT AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO
        INTO P_CTX.SVE_AMP_VLOR_AVSDO, P_CTX.SVE_AMP_VLOR_CNSTTDO
        FROM AMPROS_SNSTROS
       WHERE AMS_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
         AND AMS_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
         AND AMS_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
         AND AMS_NMRO_ITEM   = P_CTX.ENTRADA.P_NMRO_SLCTUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CARGAR_VALORES_PREVIOS] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        P_CTX.SVE_AMP_VLOR_AVSDO   := NULL;
        P_CTX.SVE_AMP_VLOR_CNSTTDO := NULL;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_VALORES_PREVIOS] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_VALORES_PREVIOS] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_VALORES_PREVIOS;

  /* Carga el valor asegurado vigente del concepto. Sin fila vale 0.
     Reglas: RN-NEW-15.
     Origen: BUSCAR_ASEGURADO de la forma de registro.
     @param P_CTX contexto; se llena VLOR_ASEGURADO_VIGENTE (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_ASEGURADO_VIGENTE(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT RVL_VLOR
      INTO P_CTX.VLOR_ASEGURADO_VIGENTE
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND RVL_NMRO_ITEM   = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND RVL_NMRO_PLZA   = P_CTX.AVS_NMRO_PLZA
       AND RVL_CLSE_PLZA   = P_CTX.AVS_CLSE_PLZA
       AND RVL_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND RVL_CNCPTO_VLOR = P_CTX.ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_ASEGURADO_VIGENTE] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      P_CTX.VLOR_ASEGURADO_VIGENTE := 0;
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_ASEGURADO_VIGENTE] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_ASEGURADO_VIGENTE] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_ASEGURADO_VIGENTE;

  /* Carga la fecha de desocupacion de la solicitud. Puede ser nula: no se recorta la fecha hasta.
     Reglas: ninguna (precondicion comun).
     Origen: DDAS_VGNTES_ARRNDMNTOS de la forma de registro, DA-22.
     @param P_CTX contexto; se llena FCHA_DSCPCION (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_DESOCUPACION(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT DVA_FCHA_DSCPCION
      INTO P_CTX.FCHA_DSCPCION
      FROM DDAS_VGNTES_ARRNDMNTOS
     WHERE DVA_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND DVA_FCHA_MRA    = P_CTX.ENTRADA.P_FCHA_MRA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_DESOCUPACION] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      P_CTX.FCHA_DSCPCION := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_DESOCUPACION] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_DESOCUPACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_DESOCUPACION;

  /* Carga sucursal, compania y tipo de la poliza del aviso. Sirven a PRC_VALIDA_MANUAL,
     PRC_NOVEDADES y a la tarifa (D-24).
     Reglas: ninguna (precondicion comun).
     Origen: PLZAS de la forma de registro.
     @param P_CTX contexto; se llenan POL_SUC_CDGO, POL_SUC_CIA_CDGO y POL_TPOPLZA (IN OUT)
     @param P_RES resultado: C_ERR_INTERNO si la poliza del aviso no existe, error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_DATOS_POLIZA(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT POL_SUC_CDGO, POL_SUC_CIA_CDGO, POL_TPOPLZA
      INTO P_CTX.POL_SUC_CDGO, P_CTX.POL_SUC_CIA_CDGO, P_CTX.POL_TPOPLZA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.AVS_NMRO_PLZA
       AND POL_CDGO_CLSE = P_CTX.AVS_CLSE_PLZA
       AND POL_RAM_CDGO  = P_CTX.AVS_RAM_CDGO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_DATOS_POLIZA] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('Poliza del aviso no encontrada ' || P_CTX.AVS_NMRO_PLZA);
      PRC_SET_ERROR(C_ERR_INTERNO, C_MSG_INTERNO, NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_DATOS_POLIZA] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_DATOS_POLIZA] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_DATOS_POLIZA;

  /* Carga el tipo de tarifa del amparo con la llave de la poliza (DA-22). Sin fila deja la tarifa
     nula: no se calcula valor diario ni dias, como la forma cuando no es M ni U.
     Requiere PRC_CARGAR_DATOS_POLIZA ejecutado antes.
     Reglas: ninguna (precondicion comun).
     Origen: TRFA_AMPROS_PRDCTO de la forma de registro.
     @param P_CTX contexto; se llena TPO_TSA (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_TARIFA(P_CTX IN OUT T_CONTEXTO,
                              P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT TAP_TPO_TSA
      INTO P_CTX.TPO_TSA
      FROM TRFA_AMPROS_PRDCTO
     WHERE TAP_RAM_CDGO   = P_CTX.ENTRADA.P_RAM_CDGO
       AND TAP_CDGO_AMPRO = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND TAP_SUC_CDGO   = P_CTX.POL_SUC_CDGO
       AND TAP_CIA_CDGO   = P_CTX.POL_SUC_CIA_CDGO
       AND TAP_TPO_PLZA   = P_CTX.POL_TPOPLZA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_TARIFA] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      P_CTX.TPO_TSA := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_TARIFA] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_TARIFA] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_TARIFA;

  /* Carga el tipo de amparo que recibe PRC_VALIDA_MANUAL.
     Reglas: ninguna (precondicion comun).
     Origen: AMPROS_PRDCTO de la forma de registro, DA-22.
     @param P_CTX contexto; se llena TPO_AMPARO (IN OUT)
     @param P_RES resultado: C_ERR_ENTRADA_INVALIDA si el amparo no existe en el ramo, error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_TIPO_AMPARO(P_CTX IN OUT T_CONTEXTO,
                                   P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    SELECT APR_TPO_AMPRO
      INTO P_CTX.TPO_AMPARO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO   = P_CTX.ENTRADA.P_RAM_CDGO
       AND APR_CDGO_AMPRO = P_CTX.ENTRADA.P_CDGO_AMPRO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_AMPARO] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'El amparo no existe para el ramo.', NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_AMPARO] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_TIPO_AMPARO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_TIPO_AMPARO;

  /* Carga el destino del inmueble y la division politica de la solicitud con las mismas funciones que llama la forma
     (PR_CAMBIO_SEGURO): PKG_OPERACION.FUN_DESTINO_SOLICITUD (destino del estudio del arrendatario, Mantis 37877) y
     PKG_OPERACION.FUN_DIVISION_DIRECCION (direccion del inmueble, tipo R). Las dos lanzan -20501 si no hallan una
     sola fila; entonces la operacion se rechaza antes de Operacion, como fallaba la forma (DA-26, D-38 y D-39).
     Reglas: ninguna (precondicion comun).
     Origen: FUN_DESTINO_SOLICITUD y FUN_DIVISION_DIRECCION de PKG_OPERACION.
     @param P_CTX contexto; se llenan DESTINO_INMUEBLE y DIVISION_POLITICA (IN OUT)
     @param P_RES resultado: OK, C_ERR_VALIDA_MANUAL_NO_DISPONIBLE o error mapeado (OUT) */
  PROCEDURE PRC_CARGAR_DESTINO_DIVISION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
    E_DATO_OPERACION EXCEPTION;
    PRAGMA EXCEPTION_INIT(E_DATO_OPERACION, -20501);
  BEGIN
    PRC_SET_OK(P_RES);
    PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] ANTES   PKG_OPERACION.FUN_DESTINO_SOLICITUD');
    P_CTX.DESTINO_INMUEBLE  := PKG_OPERACION.FUN_DESTINO_SOLICITUD(P_CTX.ENTRADA.P_NMRO_SLCTUD);
    PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] DESPUES PKG_OPERACION.FUN_DESTINO_SOLICITUD');
    PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] ANTES   PKG_OPERACION.FUN_DIVISION_DIRECCION');
    P_CTX.DIVISION_POLITICA := PKG_OPERACION.FUN_DIVISION_DIRECCION(P_CTX.ENTRADA.P_NMRO_SLCTUD);
    PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] DESPUES PKG_OPERACION.FUN_DIVISION_DIRECCION');
  EXCEPTION
    WHEN E_DATO_OPERACION THEN
      PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] rama EXCEPTION WHEN E_DATO_OPERACION' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('DESTINO_DIVISION ' || SUBSTR(SQLERRM, 1, 120));
      PRC_SET_ERROR(C_ERR_VALIDA_MANUAL_NO_DISPONIBLE,
                    'No se encontro el destino o la direccion del inmueble de la solicitud.', NULL, P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CARGAR_DESTINO_DIVISION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_DESTINO_DIVISION;

  /* Obtiene la fecha de pago y el periodo con PKG_SINIESTROS.FUN_FCHA_PAGO. Una excepcion da
     C_ERR_FECHA_PAGO_NO_DISPONIBLE y una fecha nula C_ERR_FECHA_PAGO_NO_ENCONTRADA (DA-20, D-26).
     Reglas: RN-NEW-12.
     Origen: PR_CORREGIR_LIQ_AUMENTOS de la forma de registro.
     @param P_CTX contexto; se llenan FCHA_PGO y SNA_PRDO (IN OUT)
     @param P_RES resultado: error de dependencia, fecha no encontrada u OK (OUT) */
  PROCEDURE PRC_CARGAR_FECHA_PAGO(P_CTX IN OUT T_CONTEXTO,
                                  P_RES OUT T_RESULTADO) IS
    V_FECHA_PAGO DATE;
    V_PERIODO    VARCHAR2(20);
  BEGIN
    PRC_SET_OK(P_RES);
    BEGIN
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] ANTES   PKG_SINIESTROS.FUN_FCHA_PAGO');
      V_FECHA_PAGO := PKG_SINIESTROS.FUN_FCHA_PAGO(P_CTX.AVS_NMRO_PLZA, P_CTX.AVS_CLSE_PLZA,
                                                   P_CTX.AVS_RAM_CDGO, V_PERIODO);
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] DESPUES PKG_SINIESTROS.FUN_FCHA_PAGO' || ' fecha_pago=' || TO_CHAR(V_FECHA_PAGO, 'YYYY-MM-DD'));
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        -- La forma tambien capturaba cualquier excepcion de la funcion externa
        IF SQLCODE = C_ORA_CONEXION THEN
          PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] rama IF SQLCODE = C_ORA_CONEXION');
          PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
        ELSE
          PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] rama ELSE de IF SQLCODE = C_ORA_CONEXION');
          PRC_LOG('FUN_FCHA_PAGO ' || SQLCODE || ' ' || SQLERRM);
          PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_DISPONIBLE,
                        'Error en la consulta de la fecha de pago.', 'RN-NEW-12', P_RES);
        END IF;
        RETURN;
    END;

    IF V_FECHA_PAGO IS NULL THEN
      PRC_TRZ('[PRC_CARGAR_FECHA_PAGO] rama IF V_FECHA_PAGO IS NULL');
      PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'No se encontro fecha de pago.', 'RN-NEW-12', P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_PGO := V_FECHA_PAGO;
    P_CTX.SNA_PRDO := V_PERIODO;
  END PRC_CARGAR_FECHA_PAGO;

  /* ======================================================================
     SECCION 3: validaciones de campo y calculos
     ====================================================================== */

  /* Rechaza una recuperacion (R) con valor avisado nulo o en cero.
     Reglas: RN-099.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO). La misma validacion de VERIFICAR_SIN_ANTERIOR queda fuera.
     @param P_CTX contexto con la entrada y el tipo de concepto cargado
     @param P_RES OK, o C_ERR_RECUPERACION_EN_CERO */
  PROCEDURE PRC_VALIDAR_RECUPERACION_CERO(P_CTX IN T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IS NOT NULL
       AND P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_RECUPERACION
       AND NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_RECUPERACION_CERO] rama IF P_CTX.ENTRADA.P_CNCPTO_VLOR IS NOT NULL AND P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_RECUPERACION AND NVL(P_CTX.ENTR...');
      PRC_SET_ERROR(C_ERR_RECUPERACION_EN_CERO,
                    'No puede ingresar la recuperacion en cero',
                    'RN-099', P_RES);
      RETURN;
    END IF;
    PRC_SET_OK(P_RES);
  END PRC_VALIDAR_RECUPERACION_CERO;

  /* Marca si el cambio de seguro y los acumulados deben ejecutarse (solo con P_GENERA = N y avisado
     total distinto del previo) y si hace falta el aumento al seguro (avisado menor al asegurado vigente
     con P_ADICIONALES = N). En ese caso agrega la notificacion C_NTF_ACTUALIZA_VALOR_MENOR y no pregunta
     al usuario. Con P_ADICIONALES distinto de N no se hace nada.
     Reglas: RN-NEW-02, RN-095.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto; se llenan EJECUTA_CAMBIO_SEGURO, REQUIERE_AUMENTO y NOTIFICACIONES
     @param P_RES siempre OK */
  PROCEDURE PRC_EVALUAR_PRECONDICIONES_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                              P_RES OUT T_RESULTADO) IS
    V_AVSDO_TOTAL NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.EJECUTA_CAMBIO_SEGURO := FALSE;
    P_CTX.REQUIERE_AUMENTO      := FALSE;

    V_AVSDO_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
    IF NVL(P_CTX.ENTRADA.P_GENERA, C_NO) = C_NO
       AND V_AVSDO_TOTAL <> P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO THEN
      PRC_TRZ('[PRC_EVALUAR_PRECONDICIONES_CAMBIO] rama IF NVL(P_CTX.ENTRADA.P_GENERA, C_NO) = C_NO AND V_AVSDO_TOTAL <> P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO');
      P_CTX.EJECUTA_CAMBIO_SEGURO := TRUE;
    END IF;

    IF NOT P_CTX.EJECUTA_CAMBIO_SEGURO THEN
      PRC_TRZ('[PRC_EVALUAR_PRECONDICIONES_CAMBIO] rama IF NOT P_CTX.EJECUTA_CAMBIO_SEGURO');
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_ADICIONALES = C_NO
       AND P_CTX.ENTRADA.P_VLOR_AVSDO < P_CTX.VLOR_ASEGURADO_VIGENTE THEN
      PRC_TRZ('[PRC_EVALUAR_PRECONDICIONES_CAMBIO] rama IF P_CTX.ENTRADA.P_ADICIONALES = C_NO AND P_CTX.ENTRADA.P_VLOR_AVSDO < P_CTX.VLOR_ASEGURADO_VIGENTE');
      P_CTX.REQUIERE_AUMENTO := TRUE;
      PRC_TRZ('ANTES   PRC_AGREGAR_NOTIFICACION');
      PRC_AGREGAR_NOTIFICACION(C_NTF_ACTUALIZA_VALOR_MENOR,
                               'Actualizara el valor asegurado a un menor valor del que estaba.',
                               'RN-095', P_CTX);
      PRC_TRZ('DESPUES PRC_AGREGAR_NOTIFICACION');
    END IF;
  END PRC_EVALUAR_PRECONDICIONES_CAMBIO;

  /* Con avisado mayor o igual al asegurado vigente agrega la notificacion C_NTF_VALOR_MAYOR_ASEGURADO
     y, si ademas supera el constituido, el concepto es de siniestro (S) y VPR_VLOR_BSE es nulo, rechaza
     con C_ERR_SIN_CONCEPTO_RECUPERACION. Solo aplica cuando el cambio de seguro se ejecuta (RN-NEW-02).
     El constituido mensual se obtiene del constituido previo del concepto dividido entre sus periodos.
     Reglas: RN-097, RN-098 (D-27: sin condicion sobre SNA_DSCRPCION_ESTDO).
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto; se agrega la notificacion
     @param P_RES OK, o C_ERR_SIN_CONCEPTO_RECUPERACION */
  PROCEDURE PRC_EVALUAR_AVISADO_VS_ASEGURADO(P_CTX IN OUT T_CONTEXTO,
                                             P_RES OUT T_RESULTADO) IS
    V_CNSTTDO_MENSUAL NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NOT P_CTX.EJECUTA_CAMBIO_SEGURO THEN
      PRC_TRZ('[PRC_EVALUAR_AVISADO_VS_ASEGURADO] rama IF NOT P_CTX.EJECUTA_CAMBIO_SEGURO');
      RETURN;
    END IF;
    IF NOT (P_CTX.ENTRADA.P_VLOR_AVSDO >= P_CTX.VLOR_ASEGURADO_VIGENTE) THEN
      PRC_TRZ('[PRC_EVALUAR_AVISADO_VS_ASEGURADO] rama IF NOT (P_CTX.ENTRADA.P_VLOR_AVSDO >= P_CTX.VLOR_ASEGURADO_VIGENTE)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_AGREGAR_NOTIFICACION');
    PRC_AGREGAR_NOTIFICACION(C_NTF_VALOR_MAYOR_ASEGURADO,
                             'El valor que esta ingresando es mayor al valor asegurado.',
                             'RN-097', P_CTX);
    PRC_TRZ('DESPUES PRC_AGREGAR_NOTIFICACION');

    V_CNSTTDO_MENSUAL := P_CTX.SVE_VLOR_CNSTTDO / NULLIF(P_CTX.SVE_PRDOS, 0);
    IF P_CTX.ENTRADA.P_VLOR_AVSDO > V_CNSTTDO_MENSUAL
       AND P_CTX.CNC_VLOR_BSE IS NULL
       AND P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
      PRC_TRZ('[PRC_EVALUAR_AVISADO_VS_ASEGURADO] rama IF P_CTX.ENTRADA.P_VLOR_AVSDO > V_CNSTTDO_MENSUAL AND P_CTX.CNC_VLOR_BSE IS NULL AND P_CTX.CNC_TPO_VLOR = C_TP...');
      PRC_SET_ERROR(C_ERR_SIN_CONCEPTO_RECUPERACION,
                    'No Existe el Concepto de Recuperacion Mensual para ' || P_CTX.CNC_DSCRPCION,
                    'RN-098', P_RES);
    END IF;
  END PRC_EVALUAR_AVISADO_VS_ASEGURADO;

  /* Rechaza la edicion directa del valor avisado de un concepto ya registrado en VLRES_SNSTROS. Compara
     el avisado nuevo (por periodos) con el guardado: si el concepto es de siniestro (S) y difiere rechaza
     con C_ERR_CAMBIO_VLOR_SINIESTRO; si no, y difiere, con C_ERR_EDICION_CONCEPTO_REGISTRADO. Si no
     difiere o la fila no existe devuelve OK. Solo la invoca PRC_VALIDAR_EDICION_CONCEPTO (DA-19).
     Reglas: RN-094, RN-NEW-06.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto con los valores previos cargados
     @param P_RES OK, C_ERR_CAMBIO_VLOR_SINIESTRO o C_ERR_EDICION_CONCEPTO_REGISTRADO */
  PROCEDURE PRC_RECHAZAR_EDICION_CONCEPTO(P_CTX IN T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
    V_AVSDO_TOTAL NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NOT P_CTX.CNC_REGISTRADO THEN
      PRC_TRZ('[PRC_RECHAZAR_EDICION_CONCEPTO] rama IF NOT P_CTX.CNC_REGISTRADO');
      RETURN;
    END IF;

    V_AVSDO_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
    IF P_CTX.SVE_VLOR_AVSDO IS NULL OR V_AVSDO_TOTAL = P_CTX.SVE_VLOR_AVSDO THEN
      PRC_TRZ('[PRC_RECHAZAR_EDICION_CONCEPTO] rama IF P_CTX.SVE_VLOR_AVSDO IS NULL OR V_AVSDO_TOTAL = P_CTX.SVE_VLOR_AVSDO');
      RETURN;
    END IF;

    IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
      PRC_TRZ('[PRC_RECHAZAR_EDICION_CONCEPTO] rama IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO');
      PRC_SET_ERROR(C_ERR_CAMBIO_VLOR_SINIESTRO,
                    'El valor no se puede cambiar porque pertenece a un concepto de siniestro. '
                    || 'Los cambios deben hacerse por aumento de valor asegurado',
                    'RN-094', P_RES);
    ELSE
      PRC_TRZ('[PRC_RECHAZAR_EDICION_CONCEPTO] rama ELSE de IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO');
      PRC_SET_ERROR(C_ERR_EDICION_CONCEPTO_REGISTRADO,
                    'El valor avisado de un concepto ya registrado no se puede modificar',
                    'RN-NEW-06', P_RES);
    END IF;
  END PRC_RECHAZAR_EDICION_CONCEPTO;

  /* Rechaza si el valor avisado es cero antes de solicitar el aumento al seguro.
     Reglas: RN-205.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto con la entrada
     @param P_RES OK, o C_ERR_AVISADO_CERO */
  PROCEDURE PRC_VALIDAR_AVISADO_NO_CERO(P_CTX IN T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.ENTRADA.P_VLOR_AVSDO = 0 THEN
      PRC_TRZ('[PRC_VALIDAR_AVISADO_NO_CERO] rama IF P_CTX.ENTRADA.P_VLOR_AVSDO = 0');
      PRC_SET_ERROR(C_ERR_AVISADO_CERO, 'El Valor Avisado no puede ser cero.', 'RN-205', P_RES);
      RETURN;
    END IF;
    PRC_SET_OK(P_RES);
  END PRC_VALIDAR_AVISADO_NO_CERO;

  /* Calcula en el contexto el avisado total del concepto (mensual por periodos) y los acumulados de avisado
     del amparo, del siniestro y de la deuda: acumulado menos el previo mas el nuevo (RN-NEW-03). Con
     SNA_DSCRPCION_ESTDO = A recalcula igual los acumulados de constituido con el constituido total del
     contexto, o el previo si aun no se ha recalculado (RN-NEW-04, D-28). El acumulado de la deuda se calcula
     desde cero porque no hay valor cargado y no se escribe (D-29). El avisado previo del concepto viene de
     P_VLOR_AVSDO_PREVIO (DA-19).
     Reglas: RN-NEW-03, RN-NEW-04.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto; se llenan AVSDO_TOTAL y los ACUM_*
     @param P_RES siempre OK */
  PROCEDURE PRC_CALCULAR_TOTALES_AVISADO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
    V_PREVIO_AVSDO   NUMBER := NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0);
    V_PREVIO_CNSTTDO NUMBER := NVL(P_CTX.SVE_VLOR_CNSTTDO, 0);
    V_NUEVO_CNSTTDO  NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.AVSDO_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;

    P_CTX.ACUM_AMP_VLOR_AVSDO := NVL(P_CTX.SVE_AMP_VLOR_AVSDO, 0) - V_PREVIO_AVSDO + P_CTX.AVSDO_TOTAL;
    P_CTX.ACUM_SNS_VLOR_AVSDO := NVL(P_CTX.AVS_VLOR_AVSDO, 0)     - V_PREVIO_AVSDO + P_CTX.AVSDO_TOTAL;
    P_CTX.ACUM_DVA_VLOR_AVSDO := NVL(P_CTX.ACUM_DVA_VLOR_AVSDO, 0) - V_PREVIO_AVSDO + P_CTX.AVSDO_TOTAL;

    IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO THEN
      PRC_TRZ('[PRC_CALCULAR_TOTALES_AVISADO] rama IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO');
      V_NUEVO_CNSTTDO := NVL(P_CTX.CNSTTDO_TOTAL, V_PREVIO_CNSTTDO);
      P_CTX.ACUM_AMP_VLOR_CNSTTDO := NVL(P_CTX.SVE_AMP_VLOR_CNSTTDO, 0) - V_PREVIO_CNSTTDO + V_NUEVO_CNSTTDO;
      P_CTX.ACUM_SNS_VLOR_CNSTTDO := NVL(P_CTX.AVS_VLOR_CNSTTDO, 0)     - V_PREVIO_CNSTTDO + V_NUEVO_CNSTTDO;
      P_CTX.ACUM_DVA_VLOR_CNSTTDO := NVL(P_CTX.ACUM_DVA_VLOR_CNSTTDO, 0) - V_PREVIO_CNSTTDO + V_NUEVO_CNSTTDO;
    END IF;
  END PRC_CALCULAR_TOTALES_AVISADO;

  /* Si el avisado cambio, la fecha desde del periodo 1 es RVI_FCHA_DSDE_ACTUAL del riesgo vigente; si queda
     anterior a la mora se usa la mora. La fecha hasta es desde mas SVE_PRDOS meses menos 1 dia. Sin riesgo
     vigente agrega la notificacion C_NTF_RIESGO_NO_VIGENTE y continua con la fecha desde recibida.
     Reglas: RN-NEW-05.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto; se actualizan P_FCHA_DSDE1 y P_FCHA_HSTA1 de la entrada
     @param P_RES OK, o el error mapeado de la excepcion */
  PROCEDURE PRC_CALCULAR_FECHAS_PRIMER_MES(P_CTX IN OUT T_CONTEXTO,
                                           P_RES OUT T_RESULTADO) IS
    E_CONEXION EXCEPTION;
    PRAGMA EXCEPTION_INIT(E_CONEXION, -3114);
    V_DESDE DATE;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NOT (P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS <> P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO) THEN
      PRC_TRZ('[PRC_CALCULAR_FECHAS_PRIMER_MES] rama IF NOT (P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS <> P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO)');
      RETURN;
    END IF;

    V_DESDE := P_CTX.ENTRADA.P_FCHA_DSDE1;
    BEGIN
      SELECT RVI_FCHA_DSDE_ACTUAL
        INTO V_DESDE
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND RVI_NMRO_PLZA = P_CTX.AVS_NMRO_PLZA
         AND RVI_CLSE_PLZA = P_CTX.AVS_CLSE_PLZA
         AND RVI_RAM_CDGO  = P_CTX.AVS_RAM_CDGO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_CALCULAR_FECHAS_PRIMER_MES] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_TRZ('ANTES   PRC_AGREGAR_NOTIFICACION');
        PRC_AGREGAR_NOTIFICACION(C_NTF_RIESGO_NO_VIGENTE,
                                 'NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO', 'RN-NEW-05', P_CTX);
        PRC_TRZ('DESPUES PRC_AGREGAR_NOTIFICACION');
    END;

    IF V_DESDE IS NULL THEN
      PRC_TRZ('[PRC_CALCULAR_FECHAS_PRIMER_MES] rama IF V_DESDE IS NULL');
      RETURN;
    END IF;
    IF V_DESDE < P_CTX.ENTRADA.P_FCHA_MRA THEN
      PRC_TRZ('[PRC_CALCULAR_FECHAS_PRIMER_MES] rama IF V_DESDE < P_CTX.ENTRADA.P_FCHA_MRA');
      V_DESDE := P_CTX.ENTRADA.P_FCHA_MRA;
    END IF;
    P_CTX.ENTRADA.P_FCHA_DSDE1 := V_DESDE;
    P_CTX.ENTRADA.P_FCHA_HSTA1 := ADD_MONTHS(V_DESDE, P_CTX.SVE_PRDOS) - 1;
  EXCEPTION
    WHEN E_CONEXION OR TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_CALCULAR_FECHAS_PRIMER_MES] rama EXCEPTION WHEN E_CONEXION OR TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CALCULAR_FECHAS_PRIMER_MES;

  /* Calcula la fecha de la novedad de aumento como la fecha de mora a las 12:01:06 y fija el codigo de
     novedad de aumento en el contexto.
     Reglas: RN-206, RN-NEW-09.
     Origen: PR_CAMBIO_SEGURO, WHEN-NEW-FORM-INSTANCE.
     @param P_CTX contexto; se llenan FCHA_NOVEDAD y CDGO_NOVEDAD
     @param P_RES siempre OK */
  PROCEDURE PRC_PREPARAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.FCHA_NOVEDAD := TO_DATE(TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD/MM/YYYY') || C_HORA_NOVEDAD,
                                  C_FORMATO_FECHA_NOVEDAD);
    P_CTX.CDGO_NOVEDAD := C_CNF_NOVEDAD_AUMENTO;
  END PRC_PREPARAR_NOVEDAD_AUMENTO;

  /* Consulta el periodo con PKG_SINIESTROS.FUN_CONSULTA_PERIODO (poliza, clase y ramo del aviso) y lo guarda
     en el contexto. Cualquier excepcion rechaza con C_ERR_PERIODO_NO_DISPONIBLE; el detalle va al log.
     Reglas: RN-NEW-07.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto; se llena PERIODO_SEGURO
     @param P_RES OK, o C_ERR_PERIODO_NO_DISPONIBLE */
  PROCEDURE PRC_CONSULTAR_PERIODO_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    PRC_TRZ('[PRC_CONSULTAR_PERIODO_SEGURO] ANTES   PKG_SINIESTROS.FUN_CONSULTA_PERIODO');
    P_CTX.PERIODO_SEGURO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_CTX.AVS_NMRO_PLZA,
                                                                P_CTX.AVS_CLSE_PLZA,
                                                                P_CTX.AVS_RAM_CDGO);
    PRC_TRZ('[PRC_CONSULTAR_PERIODO_SEGURO] DESPUES PKG_SINIESTROS.FUN_CONSULTA_PERIODO' || ' periodo=' || P_CTX.PERIODO_SEGURO);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CONSULTAR_PERIODO_SEGURO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('FUN_CONSULTA_PERIODO ' || SQLCODE || ' ' || SQLERRM);
      PRC_SET_ERROR(C_ERR_PERIODO_NO_DISPONIBLE,
                    'Error en la consulta del periodo.', 'RN-NEW-07', P_RES);
  END PRC_CONSULTAR_PERIODO_SEGURO;

  /* Invoca PKG_OPERACION.PRC_VALIDA_MANUAL para validar el aumento en Operacion. Deja el codigo de rechazo,
     el certificado y los mensajes en el contexto. Una excepcion da C_ERR_VALIDA_MANUAL_NO_DISPONIBLE; un
     codigo de rechazo no numerico da C_ERR_RECHAZO_NO_CATALOGADO.
     Los argumentos van en el orden de la forma: el brief no entrega los nombres de los parametros.
     Reglas: RN-NEW-08.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto con aviso, poliza, tipo de amparo, destino y division cargados
     @param P_RES OK, o C_ERR_VALIDA_MANUAL_NO_DISPONIBLE / C_ERR_RECHAZO_NO_CATALOGADO */
  PROCEDURE PRC_VALIDAR_AUMENTO_OPERACION(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
    V_CERTIFICADO NUMBER := P_CTX.AVS_NMRO_CRTFCDO;
    V_RECHAZO     VARCHAR2(3);
    V_MENSAJE     VARCHAR2(2000);
    V_MENSAJE2    VARCHAR2(1000);
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.ENTRO := 0;

    PRC_TRZ('[PRC_VALIDAR_AUMENTO_OPERACION] ANTES   PKG_OPERACION.PRC_VALIDA_MANUAL');
    PKG_OPERACION.PRC_VALIDA_MANUAL(
      C_CNF_VM_AUTOMATICO,              -- automatico
      C_CNF_NOVEDAD_AUMENTO,            -- novedad
      P_CTX.ENTRADA.P_NMRO_SLCTUD,      -- solicitud
      P_CTX.AVS_NMRO_PLZA,              -- poliza
      P_CTX.AVS_CLSE_PLZA,              -- clase
      P_CTX.AVS_RAM_CDGO,               -- ramo
      P_CTX.ENTRADA.P_CDGO_AMPRO,       -- amparo
      P_CTX.FCHA_NOVEDAD,               -- fecha de aumento
      V_CERTIFICADO,                    -- certificado IN/OUT
      P_CTX.ENTRADA.P_CNCPTO_VLOR,      -- concepto
      P_CTX.ENTRADA.P_VLOR_AVSDO,       -- avisado
      P_CTX.POL_SUC_CIA_CDGO,           -- compania
      P_CTX.POL_SUC_CDGO,               -- sucursal
      P_CTX.TPO_AMPARO,                 -- tipo de amparo
      V_RECHAZO,                        -- rechazo OUT
      V_MENSAJE,                        -- mensaje IN/OUT
      C_CNF_MODULO,                     -- modulo
      P_CTX.ENTRADA.P_USUARIO,          -- usuario
      V_MENSAJE2,                       -- mensaje informativo IN/OUT
      C_CNF_VM_TTAL_ASGRADO,            -- total asegurado
      C_CNF_VM_NOVEDAD_WEB,             -- novedad web
      P_CTX.DESTINO_INMUEBLE,           -- destino del inmueble
      P_CTX.DIVISION_POLITICA,          -- division de politica
      C_CNF_VM_SIN_PRIMA,               -- sin prima
      NULL,                             -- IVA
      NULL);                            -- excepciones
    PRC_TRZ('[PRC_VALIDAR_AUMENTO_OPERACION] DESPUES PKG_OPERACION.PRC_VALIDA_MANUAL');

    P_CTX.CERTIFICADO_AUMENTO := V_CERTIFICADO;
    P_CTX.RCH_CDGO            := TO_NUMBER(V_RECHAZO);
    P_CTX.MENSAJE_OPERACION   := SUBSTR(V_MENSAJE, 1, C_LONG_MENSAJE);
    P_CTX.MENSAJE_INFORMATIVO := SUBSTR(V_MENSAJE2, 1, C_LONG_MENSAJE);
  EXCEPTION
    WHEN VALUE_ERROR THEN
      PRC_TRZ('[PRC_VALIDAR_AUMENTO_OPERACION] rama EXCEPTION WHEN VALUE_ERROR' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('PRC_VALIDA_MANUAL rechazo no numerico ' || V_RECHAZO);
      PRC_SET_ERROR(C_ERR_RECHAZO_NO_CATALOGADO,
                    'El codigo arrojado como error no existe. Consulte al administrador del sistema.',
                    'RN-207', P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_VALIDAR_AUMENTO_OPERACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('PRC_VALIDA_MANUAL ' || SQLCODE || ' ' || SQLERRM);
      PRC_SET_ERROR(C_ERR_VALIDA_MANUAL_NO_DISPONIBLE,
                    'No se pudo validar el aumento con Operacion.', 'RN-NEW-08', P_RES);
  END PRC_VALIDAR_AUMENTO_OPERACION;

  /* Si hay codigo de rechazo lo consulta en RCHZOS_NVDDES (ramo del aviso); si no existe rechaza con
     C_ERR_RECHAZO_NO_CATALOGADO. Si el tipo es E marca el cambio de seguro como fallido y devuelve
     C_ERR_AUMENTO_RECHAZADO; no se llama a PRC_NOVEDADES. Con otro tipo deja el rechazo como no bloqueante.
     Reglas: RN-207, RN-208-A (DA-05).
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto con RCH_CDGO; se llenan RCH_TPO_CDGO, RCH_DSCRPCION y las marcas
     @param P_RES OK, C_ERR_RECHAZO_NO_CATALOGADO o C_ERR_AUMENTO_RECHAZADO */
  PROCEDURE PRC_EVALUAR_RECHAZO_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
    E_CONEXION EXCEPTION;
    PRAGMA EXCEPTION_INIT(E_CONEXION, -3114);
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.RCH_NO_BLOQUEANTE := FALSE;
    IF P_CTX.RCH_CDGO IS NULL THEN
      PRC_TRZ('[PRC_EVALUAR_RECHAZO_AUMENTO] rama IF P_CTX.RCH_CDGO IS NULL');
      RETURN;
    END IF;

    SELECT RCN_TPO_CDGO, RCN_DSCRPCION
      INTO P_CTX.RCH_TPO_CDGO, P_CTX.RCH_DSCRPCION
      FROM RCHZOS_NVDDES
     WHERE RCN_CDGO     = P_CTX.RCH_CDGO
       AND RCN_RAM_CDGO = P_CTX.AVS_RAM_CDGO;

    IF P_CTX.RCH_TPO_CDGO = C_RECHAZO_ERROR THEN
      PRC_TRZ('[PRC_EVALUAR_RECHAZO_AUMENTO] rama IF P_CTX.RCH_TPO_CDGO = C_RECHAZO_ERROR');
      P_CTX.CAMBIO_SEGURO_FALLIDO := TRUE;
      PRC_SET_ERROR(C_ERR_AUMENTO_RECHAZADO,
                    'No se puede realizar el aumento al seguro. ' || P_CTX.RCH_DSCRPCION,
                    'RN-208-A', P_RES);
    ELSE
      PRC_TRZ('[PRC_EVALUAR_RECHAZO_AUMENTO] rama ELSE de IF P_CTX.RCH_TPO_CDGO = C_RECHAZO_ERROR');
      P_CTX.RCH_NO_BLOQUEANTE := TRUE;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_TRZ('[PRC_EVALUAR_RECHAZO_AUMENTO] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_SET_ERROR(C_ERR_RECHAZO_NO_CATALOGADO,
                    'El codigo arrojado como error no existe. Consulte al administrador del sistema.',
                    'RN-207', P_RES);
    WHEN E_CONEXION OR TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_EVALUAR_RECHAZO_AUMENTO] rama EXCEPTION WHEN E_CONEXION OR TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_EVALUAR_RECHAZO_AUMENTO;

  /* Solo si el cambio de seguro termino sin error iguala en el contexto el constituido y el asegurado al
     avisado, recalcula el constituido total (por periodos) y los acumulados de constituido del amparo, del
     siniestro y de la deuda. Si termino con error no iguala nada y conserva el error.
     Reglas: RN-096, RN-NEW-11 (DA-05; en la forma se igualaba siempre).
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto; se llenan VLOR_ASEGURADO_VIGENTE, CNSTTDO_TOTAL y los ACUM_*_CNSTTDO
     @param P_RES OK, o C_ERR_AUMENTO_RECHAZADO si el cambio de seguro fallo */
  PROCEDURE PRC_APLICAR_IGUALACION(P_CTX IN OUT T_CONTEXTO,
                                   P_RES OUT T_RESULTADO) IS
    V_PREVIO_CNSTTDO NUMBER := NVL(P_CTX.SVE_VLOR_CNSTTDO, 0);
  BEGIN
    IF P_CTX.CAMBIO_SEGURO_FALLIDO THEN
      PRC_TRZ('[PRC_APLICAR_IGUALACION] rama IF P_CTX.CAMBIO_SEGURO_FALLIDO');
      PRC_SET_ERROR(C_ERR_AUMENTO_RECHAZADO,
                    'No se puede realizar el aumento al seguro. ' || P_CTX.RCH_DSCRPCION,
                    'RN-NEW-11', P_RES);
      RETURN;
    END IF;

    PRC_SET_OK(P_RES);
    P_CTX.VLOR_ASEGURADO_VIGENTE := P_CTX.ENTRADA.P_VLOR_AVSDO;
    P_CTX.CNSTTDO_TOTAL          := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;

    P_CTX.ACUM_AMP_VLOR_CNSTTDO := NVL(P_CTX.SVE_AMP_VLOR_CNSTTDO, 0) - V_PREVIO_CNSTTDO + P_CTX.CNSTTDO_TOTAL;
    P_CTX.ACUM_SNS_VLOR_CNSTTDO := NVL(P_CTX.AVS_VLOR_CNSTTDO, 0)     - V_PREVIO_CNSTTDO + P_CTX.CNSTTDO_TOTAL;
    P_CTX.ACUM_DVA_VLOR_CNSTTDO := NVL(P_CTX.ACUM_DVA_VLOR_CNSTTDO, 0) - V_PREVIO_CNSTTDO + P_CTX.CNSTTDO_TOTAL;
  END PRC_APLICAR_IGUALACION;

  /* Rechaza con C_ERR_FECHA_DESDE_MENOR_MORA si la fecha desde evaluada es menor a la mora. Se usa con el
     desde del periodo 1 y del periodo 2 al cambiar liquidacion con neto positivo (RN-228-A, RN-228-B) y con
     el desde de cada liquidacion al corregir por aumento (RN-213). En generar no se aplica. El resultado
     lleva la regla RN-213 en todos los usos.
     Reglas: RN-213, RN-228-A, RN-228-B.
     Origen: PR_CORREGIR_LIQ_AUMENTOS, PR_CAMBIA_LIQUIDACION.
     @param P_FCHA_DSDE fecha desde evaluada
     @param P_FCHA_MRA fecha de mora
     @param P_RES OK, o C_ERR_FECHA_DESDE_MENOR_MORA */
  PROCEDURE PRC_VALIDAR_FECHA_DESDE_MORA(P_FCHA_DSDE IN DATE,
                                         P_FCHA_MRA  IN DATE,
                                         P_RES       OUT T_RESULTADO) IS
  BEGIN
    IF P_FCHA_DSDE < P_FCHA_MRA THEN
      PRC_TRZ('[PRC_VALIDAR_FECHA_DESDE_MORA] rama IF P_FCHA_DSDE < P_FCHA_MRA');
      PRC_SET_ERROR(C_ERR_FECHA_DESDE_MENOR_MORA,
                    'La fecha desde de la liquidacion es menor a la fecha mora.',
                    'RN-213', P_RES);
      RETURN;
    END IF;
    PRC_SET_OK(P_RES);
  END PRC_VALIDAR_FECHA_DESDE_MORA;

  /* Decide que periodos se liquidan: el periodo 1 con fecha desde y valor mayor que 0, el 2 igual. Si ambos
     valores son iguales los unifica: VLOR1 = VLOR1 + VLOR2, VLOR2 = 0. En modo generar suma tambien los dias
     y, con P_VLDO = N, reubica las fechas (RN-216-B). En modo cambiar solo se cumple con avisado 0 y
     HSTA1 := HSTA2. En ambos modos desde2 y hasta2 quedan nulos tras unificar. Las marcas de liquidacion
     se calculan despues de unificar.
     Reglas: RN-NEW-21, RN-216-A, RN-216-B.
     Origen: PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto; se actualizan los periodos de la entrada, LIQUIDAR1 y LIQUIDAR2
     @param P_RES siempre OK */
  PROCEDURE PRC_UNIFICAR_PERIODOS(P_CTX IN OUT T_CONTEXTO,
                                  P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    IF P_CTX.ENTRADA.P_VLOR1 = P_CTX.ENTRADA.P_VLOR2 THEN
      PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama IF P_CTX.ENTRADA.P_VLOR1 = P_CTX.ENTRADA.P_VLOR2');
      P_CTX.ENTRADA.P_VLOR1 := P_CTX.ENTRADA.P_VLOR1 + P_CTX.ENTRADA.P_VLOR2;
      P_CTX.ENTRADA.P_VLOR2 := 0;

      IF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama IF P_CTX.MODO = C_MODO_GENERAR');
        P_CTX.ENTRADA.P_DIAS1 := NVL(P_CTX.ENTRADA.P_DIAS1, 0) + NVL(P_CTX.ENTRADA.P_DIAS2, 0);
        IF NVL(P_CTX.ENTRADA.P_VLDO, C_NO) = C_NO THEN
          PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama IF NVL(P_CTX.ENTRADA.P_VLDO, C_NO) = C_NO');
          IF TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD') = C_DIA_PRIMERO THEN
            PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama IF TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, ''DD'') = C_DIA_PRIMERO');
            P_CTX.ENTRADA.P_FCHA_DSDE1 := P_CTX.ENTRADA.P_FCHA_DSDE2;
          ELSIF P_CTX.ENTRADA.P_FCHA_DSDE1 <> P_CTX.ENTRADA.P_FCHA_DSDE2 THEN
            PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama ELSIF P_CTX.ENTRADA.P_FCHA_DSDE1 <> P_CTX.ENTRADA.P_FCHA_DSDE2');
            IF P_CTX.ENTRADA.P_FCHA_HSTA2 < P_CTX.ENTRADA.P_FCHA_DSDE1 THEN
              PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama IF P_CTX.ENTRADA.P_FCHA_HSTA2 < P_CTX.ENTRADA.P_FCHA_DSDE1');
              P_CTX.ENTRADA.P_FCHA_DSDE1 := P_CTX.ENTRADA.P_FCHA_DSDE2;
            ELSE
              PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama ELSE de IF P_CTX.ENTRADA.P_FCHA_HSTA2 < P_CTX.ENTRADA.P_FCHA_DSDE1');
              P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA2;
            END IF;
          END IF;
        END IF;
      ELSE
        PRC_TRZ('[PRC_UNIFICAR_PERIODOS] rama ELSE de IF P_CTX.MODO = C_MODO_GENERAR');
        P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA2;
      END IF;

      P_CTX.ENTRADA.P_FCHA_DSDE2 := NULL;
      P_CTX.ENTRADA.P_FCHA_HSTA2 := NULL;
    END IF;

    P_CTX.LIQUIDAR1 := P_CTX.ENTRADA.P_FCHA_DSDE1 IS NOT NULL AND NVL(P_CTX.ENTRADA.P_VLOR1, 0) > 0;
    P_CTX.LIQUIDAR2 := P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL AND NVL(P_CTX.ENTRADA.P_VLOR2, 0) > 0;
  END PRC_UNIFICAR_PERIODOS;

  /* Siniestros fraccionados: si DIAS1 = 30, DIAS2 = 0, el rango real hasta1 - desde1 supera 30 dias y la
     mora es dia 01, resta un dia a hasta1.
     Reglas: RN-217.
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto; se puede actualizar P_FCHA_HSTA1 de la entrada
     @param P_RES siempre OK */
  PROCEDURE PRC_AJUSTAR_FRACCIONADO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    IF P_CTX.ENTRADA.P_DIAS1 = C_DIAS_MES_COMERCIAL
       AND NVL(P_CTX.ENTRADA.P_DIAS2, 0) = 0
       AND P_CTX.ENTRADA.P_FCHA_HSTA1 - P_CTX.ENTRADA.P_FCHA_DSDE1 > C_DIAS_MES_COMERCIAL
       AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD') = C_DIA_PRIMERO THEN
      PRC_TRZ('[PRC_AJUSTAR_FRACCIONADO] rama IF P_CTX.ENTRADA.P_DIAS1 = C_DIAS_MES_COMERCIAL AND NVL(P_CTX.ENTRADA.P_DIAS2, 0) = 0 AND P_CTX.ENTRADA.P_FCHA...');
      P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA1 - 1;
    END IF;
  END PRC_AJUSTAR_FRACCIONADO;

  /* Calcula MENOR_VLOR de cada periodo que se liquida. Con valores iguales (periodo unico) es el menor
     entre el valor del periodo y el avisado (RN-218-A). Con valores distintos aplica las reglas de
     fraccionados (RN-218-B): si el valor del periodo es mayor o igual al avisado y ambos valores son
     distintos de 0 toma el valor del periodo 1 (periodo 2 en modo generar: el mayor de los dos; en modo
     cambiar: VLOR1, D-30); si alguno es 0 toma el avisado; si es menor toma el valor del periodo.
     Reglas: RN-218-A, RN-218-B.
     Origen: PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto con LIQUIDAR1 y LIQUIDAR2; se llenan MENOR_VLOR1 y MENOR_VLOR2
     @param P_RES siempre OK */
  PROCEDURE PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX IN OUT T_CONTEXTO,
                                            P_RES OUT T_RESULTADO) IS
    V_AVSDO  NUMBER := P_CTX.ENTRADA.P_VLOR_AVSDO;
    V_VLOR1  NUMBER := P_CTX.ENTRADA.P_VLOR1;
    V_VLOR2  NUMBER := P_CTX.ENTRADA.P_VLOR2;
    V_AMBOS  BOOLEAN := V_VLOR1 <> 0 AND V_VLOR2 <> 0;
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.MENOR_VLOR1 := NULL;
    P_CTX.MENOR_VLOR2 := NULL;

    IF V_VLOR1 = V_VLOR2 THEN
      PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF V_VLOR1 = V_VLOR2');
      IF P_CTX.LIQUIDAR1 THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF P_CTX.LIQUIDAR1');
        P_CTX.MENOR_VLOR1 := LEAST(V_VLOR1, V_AVSDO);
      END IF;
      IF P_CTX.LIQUIDAR2 THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF P_CTX.LIQUIDAR2');
        P_CTX.MENOR_VLOR2 := LEAST(V_VLOR2, V_AVSDO);
      END IF;
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR1 THEN
      PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF P_CTX.LIQUIDAR1');
      IF V_VLOR1 < V_AVSDO THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF V_VLOR1 < V_AVSDO');
        P_CTX.MENOR_VLOR1 := V_VLOR1;
      ELSIF V_AMBOS THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama ELSIF V_AMBOS');
        P_CTX.MENOR_VLOR1 := V_VLOR1;
      ELSE
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama ELSE de IF V_VLOR1 < V_AVSDO');
        P_CTX.MENOR_VLOR1 := V_AVSDO;
      END IF;
    END IF;

    IF P_CTX.LIQUIDAR2 THEN
      PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF P_CTX.LIQUIDAR2');
      IF V_VLOR2 < V_AVSDO THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama IF V_VLOR2 < V_AVSDO');
        P_CTX.MENOR_VLOR2 := V_VLOR2;
      ELSIF NOT V_AMBOS THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama ELSIF NOT V_AMBOS');
        P_CTX.MENOR_VLOR2 := V_AVSDO;
      ELSIF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama ELSIF P_CTX.MODO = C_MODO_GENERAR');
        P_CTX.MENOR_VLOR2 := GREATEST(V_VLOR1, V_VLOR2);
      ELSE
        PRC_TRZ('[PRC_CALCULAR_VALOR_BASE_PERIODO] rama ELSE de IF V_VLOR2 < V_AVSDO');
        P_CTX.MENOR_VLOR2 := V_VLOR1;
      END IF;
    END IF;
  END PRC_CALCULAR_VALOR_BASE_PERIODO;

  /* Solo modo generar y periodos que se liquidan. Con F_ESBISIESTO(hasta) = S y hasta en febrero: periodo 1,
     mora dia 29 suma un dia a hasta1 y dia 30 suma un dia a DIAS1; periodo 2, mora dia 29 resta un dia a
     DIAS2.
     Reglas: RN-224.
     Origen: PR_ENVIA_LIQUIDACION (Mantis 42975).
     @param P_CTX contexto; se pueden actualizar P_FCHA_HSTA1, P_DIAS1 y P_DIAS2 de la entrada
     @param P_RES siempre OK */
  PROCEDURE PRC_AJUSTAR_BISIESTO(P_CTX IN OUT T_CONTEXTO,
                                 P_RES OUT T_RESULTADO) IS
    V_DIA_MORA VARCHAR2(2) := TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD');
  BEGIN
    PRC_SET_OK(P_RES);
    IF P_CTX.MODO <> C_MODO_GENERAR THEN
      PRC_TRZ('[PRC_AJUSTAR_BISIESTO] rama IF P_CTX.MODO <> C_MODO_GENERAR');
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR1
       AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA1, 'MM') = C_MES_FEBRERO
       AND F_ESBISIESTO(P_CTX.ENTRADA.P_FCHA_HSTA1) = C_SI THEN
      PRC_TRZ('[PRC_AJUSTAR_BISIESTO] rama IF P_CTX.LIQUIDAR1 AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA1, ''MM'') = C_MES_FEBRERO AND F_ESBISIESTO(P_CTX.ENTRAD...');
      IF V_DIA_MORA = C_DIA_29 THEN
        PRC_TRZ('[PRC_AJUSTAR_BISIESTO] rama IF V_DIA_MORA = C_DIA_29');
        P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA1 + 1;
      ELSIF V_DIA_MORA = C_DIA_30 THEN
        PRC_TRZ('[PRC_AJUSTAR_BISIESTO] rama ELSIF V_DIA_MORA = C_DIA_30');
        P_CTX.ENTRADA.P_DIAS1 := P_CTX.ENTRADA.P_DIAS1 + 1;
      END IF;
    END IF;

    IF P_CTX.LIQUIDAR2
       AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA2, 'MM') = C_MES_FEBRERO
       AND F_ESBISIESTO(P_CTX.ENTRADA.P_FCHA_HSTA2) = C_SI
       AND V_DIA_MORA = C_DIA_29 THEN
      PRC_TRZ('[PRC_AJUSTAR_BISIESTO] rama IF P_CTX.LIQUIDAR2 AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA2, ''MM'') = C_MES_FEBRERO AND F_ESBISIESTO(P_CTX.ENTRAD...');
      P_CTX.ENTRADA.P_DIAS2 := P_CTX.ENTRADA.P_DIAS2 - 1;
    END IF;
  END PRC_AJUSTAR_BISIESTO;

  /* En modo generar rechaza con C_ERR_VALOR_LIQUIDAR_NO_POSITIVO si MENOR_VLOR (sin deducible, DA-13) de un
     periodo que se liquida es menor o igual a 0 (RN-222) y con C_ERR_MAXIMO_DIAS_LIQUIDACION si los dias del
     periodo superan 60 (RN-223; D-31: en el periodo 2 se compara DIAS2). En modo cambiar no rechaza: un
     periodo con MENOR_VLOR <= 0 deja de liquidarse sin mensaje y no se validan los 60 dias. Al terminar
     GENERA_LIQUIDACION indica si queda algun periodo por liquidar.
     Reglas: RN-222, RN-223.
     Origen: PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto con MENOR_VLOR1/2; se actualizan LIQUIDAR1, LIQUIDAR2 y GENERA_LIQUIDACION
     @param P_RES OK, C_ERR_VALOR_LIQUIDAR_NO_POSITIVO o C_ERR_MAXIMO_DIAS_LIQUIDACION */
  PROCEDURE PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                            P_RES OUT T_RESULTADO) IS
    C_MSG_NO_POSITIVO CONSTANT VARCHAR2(200) :=
      'El valor de la reclamacion es menor que el valor del deducible minimo, '
      || 'por tanto no se generara liquidacion para este siniestro';
    C_MSG_MAX_DIAS    CONSTANT VARCHAR2(100) := 'Error va una liquidacion pagando mas de 60 dias';
  BEGIN
    PRC_SET_OK(P_RES);
    P_CTX.GENERA_LIQUIDACION := FALSE;

    IF P_CTX.LIQUIDAR1 AND NVL(P_CTX.MENOR_VLOR1, 0) <= 0 THEN
      PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama IF P_CTX.LIQUIDAR1 AND NVL(P_CTX.MENOR_VLOR1, 0) <= 0');
      IF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama IF P_CTX.MODO = C_MODO_GENERAR');
        PRC_SET_ERROR(C_ERR_VALOR_LIQUIDAR_NO_POSITIVO, C_MSG_NO_POSITIVO, 'RN-222', P_RES);
        RETURN;
      END IF;
      P_CTX.LIQUIDAR1 := FALSE;
    ELSIF P_CTX.LIQUIDAR1 AND P_CTX.MODO = C_MODO_GENERAR
          AND P_CTX.ENTRADA.P_DIAS1 > C_MAX_DIAS_LIQUIDACION THEN
      PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama ELSIF P_CTX.LIQUIDAR1 AND P_CTX.MODO = C_MODO_GENERAR AND P_CTX.ENTRADA.P_DIAS1 > C_MAX_DIAS_LIQUIDACION');
      PRC_SET_ERROR(C_ERR_MAXIMO_DIAS_LIQUIDACION, C_MSG_MAX_DIAS, 'RN-223', P_RES);
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR2 AND NVL(P_CTX.MENOR_VLOR2, 0) <= 0 THEN
      PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama IF P_CTX.LIQUIDAR2 AND NVL(P_CTX.MENOR_VLOR2, 0) <= 0');
      IF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama IF P_CTX.MODO = C_MODO_GENERAR');
        PRC_SET_ERROR(C_ERR_VALOR_LIQUIDAR_NO_POSITIVO, C_MSG_NO_POSITIVO, 'RN-222', P_RES);
        RETURN;
      END IF;
      P_CTX.LIQUIDAR2 := FALSE;
    ELSIF P_CTX.LIQUIDAR2 AND P_CTX.MODO = C_MODO_GENERAR
          AND P_CTX.ENTRADA.P_DIAS2 > C_MAX_DIAS_LIQUIDACION THEN
      PRC_TRZ('[PRC_VALIDAR_LIMITES_LIQUIDACION] rama ELSIF P_CTX.LIQUIDAR2 AND P_CTX.MODO = C_MODO_GENERAR AND P_CTX.ENTRADA.P_DIAS2 > C_MAX_DIAS_LIQUIDACION');
      PRC_SET_ERROR(C_ERR_MAXIMO_DIAS_LIQUIDACION, C_MSG_MAX_DIAS, 'RN-223', P_RES);
      RETURN;
    END IF;

    P_CTX.GENERA_LIQUIDACION := P_CTX.LIQUIDAR1 OR P_CTX.LIQUIDAR2;
  END PRC_VALIDAR_LIMITES_LIQUIDACION;

  /* Solo modo cambiar. Fuerza el periodo 1 al total del avisado: VLOR1 = avisado por SVE_PRDOS, VLOR2 = 0,
     DIAS1 = SVE_PRDOS por 30. Descarta lo calculado antes y debe correr antes de los calculos de periodo.
     Reglas: RN-227-D.
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto; se actualizan P_VLOR1, P_VLOR2 y P_DIAS1 de la entrada
     @param P_RES siempre OK */
  PROCEDURE PRC_FORZAR_PERIODO_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                      P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);
    IF P_CTX.MODO <> C_MODO_CAMBIAR THEN
      PRC_TRZ('[PRC_FORZAR_PERIODO_CAMBIO] rama IF P_CTX.MODO <> C_MODO_CAMBIAR');
      RETURN;
    END IF;
    P_CTX.ENTRADA.P_VLOR1 := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
    P_CTX.ENTRADA.P_VLOR2 := 0;
    P_CTX.ENTRADA.P_DIAS1 := P_CTX.SVE_PRDOS * C_DIAS_MES_COMERCIAL;
  END PRC_FORZAR_PERIODO_CAMBIO;

  /* ======================================================================
     SECCION 4: reglas que dependen de un discriminador (retiro, tarifa,
     aviso con aumento, tipo de concepto)
     ====================================================================== */

  /* Resuelve el periodo 2 de una solicitud retirada y fraccionada.
     RN-NEW-20: si no hay periodo 2 y la mora no es dia 01, el periodo 2 empieza en la mora y termina
     un dia antes de la fecha de retiro del seguro. Un error rechaza con C_ERR_FECHA_RETIRO.
     Origen: PR_ENVIA_LIQUIDACION (marca RE OJO DAP). Fraccionada se deduce de la mora distinta de dia 01.
     @param P_CTX contexto de la operacion (IN OUT): se llenan P_FCHA_DSDE2 y P_FCHA_HSTA2 de la entrada
     @param P_RES resultado: OK, o C_ERR_FECHA_RETIRO (OUT) */
  PROCEDURE PRC_RESOLVER_RETIRO_PERIODO2(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
    V_FCHA_RETIRO DATE;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) <> C_SI
       OR P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL
       OR TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD') = C_DIA_PRIMERO THEN
      PRC_TRZ('[PRC_RESOLVER_RETIRO_PERIODO2] rama IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) <> C_SI OR P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL OR TO_CHAR(P_CTX.ENTRAD...');
      RETURN;
    END IF;

    BEGIN
      V_FCHA_RETIRO := FECHA_RETIRO_SEG(P_CTX.ENTRADA.P_NMRO_SLCTUD,
                                        P_CTX.AVS_NMRO_PLZA,
                                        P_CTX.AVS_CLSE_PLZA,
                                        P_CTX.ENTRADA.P_RAM_CDGO,
                                        C_CNF_AMPARO_CANON);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_RESOLVER_RETIRO_PERIODO2] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('FECHA_RETIRO_SEG sin datos solicitud ' || P_CTX.ENTRADA.P_NMRO_SLCTUD);
        PRC_SET_ERROR(C_ERR_FECHA_RETIRO, 'Error al consultar la fecha de retiro del riesgo',
                      'RN-NEW-20', P_RES);
        RETURN;
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_RESOLVER_RETIRO_PERIODO2] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF SQLCODE = C_ORA_CONEXION THEN
          PRC_TRZ('[PRC_RESOLVER_RETIRO_PERIODO2] rama IF SQLCODE = C_ORA_CONEXION');
          RAISE;
        END IF;
        PRC_LOG('FECHA_RETIRO_SEG ' || SQLERRM);
        PRC_SET_ERROR(C_ERR_FECHA_RETIRO, 'Error al consultar la fecha de retiro del riesgo',
                      'RN-NEW-20', P_RES);
        RETURN;
    END;

    P_CTX.ENTRADA.P_FCHA_DSDE2 := P_CTX.ENTRADA.P_FCHA_MRA;
    P_CTX.ENTRADA.P_FCHA_HSTA2 := V_FCHA_RETIRO - 1;
  END PRC_RESOLVER_RETIRO_PERIODO2;

  /* Aplica la tarifa cargada a cada periodo que se liquida (LIQUIDAR1 y LIQUIDAR2).
     RN-219-A, tarifa M: valor diario = MENOR_VLOR / 30 y hasta limitada a la fecha de desocupacion.
     En modo cambiar, al recortar el hasta se recalculan los dias con FU_RESTA_MES30; en los demas casos
     los dias quedan en SVE_PRDOS por 30.
     RN-219-B, tarifa U: hasta = desde y valor = menor entre el valor del periodo y el avisado, sin dividir.
     Con D-32 cada periodo usa su propio desde y su propio valor. Otra tarifa no calcula nada.
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT): se ajustan VLOR_DIARIO1/2, MENOR_VLOR1/2 y fechas hasta y dias de la entrada
     @param P_RES resultado: siempre OK (OUT) */
  PROCEDURE PRC_APLICAR_TARIFA_PERIODO(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
    V_MENSAJE     VARCHAR2(500);
    V_RECORTADO   BOOLEAN;
    V_LIQUIDA     BOOLEAN;
    V_DSDE        DATE;
    V_HSTA        DATE;
    V_DIAS        NUMBER;
    V_VLOR        NUMBER;
    V_MENOR       NUMBER;
    V_VLOR_DIARIO NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.TPO_TSA, ' ') NOT IN (C_TPO_TSA_MENSUAL, C_TPO_TSA_UNICA) THEN
      PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF NVL(P_CTX.TPO_TSA, '' '') NOT IN (C_TPO_TSA_MENSUAL, C_TPO_TSA_UNICA)');
      RETURN;
    END IF;

    FOR V_PERIODO IN 1 .. 2 LOOP
      IF V_PERIODO = 1 THEN
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF V_PERIODO = 1');
        V_LIQUIDA := P_CTX.LIQUIDAR1;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
        V_DIAS    := P_CTX.ENTRADA.P_DIAS1;
        V_VLOR    := P_CTX.ENTRADA.P_VLOR1;
        V_MENOR   := P_CTX.MENOR_VLOR1;
      ELSE
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama ELSE de IF V_PERIODO = 1');
        V_LIQUIDA := P_CTX.LIQUIDAR2;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
        V_DIAS    := P_CTX.ENTRADA.P_DIAS2;
        V_VLOR    := P_CTX.ENTRADA.P_VLOR2;
        V_MENOR   := P_CTX.MENOR_VLOR2;
      END IF;

      CONTINUE WHEN NOT V_LIQUIDA;

      IF P_CTX.TPO_TSA = C_TPO_TSA_MENSUAL THEN
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF P_CTX.TPO_TSA = C_TPO_TSA_MENSUAL');
        V_VLOR_DIARIO := V_MENOR / C_DIAS_MES_COMERCIAL;
        V_RECORTADO   := P_CTX.FCHA_DSCPCION IS NOT NULL AND V_HSTA > P_CTX.FCHA_DSCPCION;
        IF V_RECORTADO THEN
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF V_RECORTADO');
          V_HSTA := P_CTX.FCHA_DSCPCION;
        END IF;
        IF P_CTX.MODO = C_MODO_CAMBIAR AND V_RECORTADO THEN
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF P_CTX.MODO = C_MODO_CAMBIAR AND V_RECORTADO');
          V_MENSAJE := NULL;
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] ANTES   FU_RESTA_MES30');
          V_DIAS    := FU_RESTA_MES30(V_HSTA, V_DSDE, V_MENSAJE);
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] DESPUES FU_RESTA_MES30' || ' dias=' || TO_CHAR(V_DIAS));
          IF V_MENSAJE IS NOT NULL THEN
            PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF V_MENSAJE IS NOT NULL');
            PRC_LOG('FU_RESTA_MES30 ' || V_MENSAJE);
          END IF;
        ELSIF P_CTX.SVE_PRDOS IS NOT NULL THEN
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama ELSIF P_CTX.SVE_PRDOS IS NOT NULL');
          V_DIAS := P_CTX.SVE_PRDOS * C_DIAS_MES_COMERCIAL;
        END IF;
      ELSE
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama ELSE de IF P_CTX.TPO_TSA = C_TPO_TSA_MENSUAL');
        IF V_VLOR >= P_CTX.ENTRADA.P_VLOR_AVSDO THEN
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF V_VLOR >= P_CTX.ENTRADA.P_VLOR_AVSDO');
          V_MENOR := P_CTX.ENTRADA.P_VLOR_AVSDO;
        ELSE
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama ELSE de IF V_VLOR >= P_CTX.ENTRADA.P_VLOR_AVSDO');
          V_MENOR := V_VLOR;
        END IF;
        V_VLOR_DIARIO := V_MENOR;
        V_HSTA        := V_DSDE;
      END IF;

      IF V_PERIODO = 1 THEN
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF V_PERIODO = 1');
        P_CTX.ENTRADA.P_FCHA_HSTA1 := V_HSTA;
        P_CTX.ENTRADA.P_DIAS1      := V_DIAS;
        P_CTX.MENOR_VLOR1          := V_MENOR;
        P_CTX.VLOR_DIARIO1         := V_VLOR_DIARIO;
        IF P_CTX.TPO_TSA = C_TPO_TSA_UNICA THEN
          PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama IF P_CTX.TPO_TSA = C_TPO_TSA_UNICA');
          P_CTX.FCHA_DSDE_EVALUADA := V_DSDE;
        END IF;
      ELSE
        PRC_TRZ('[PRC_APLICAR_TARIFA_PERIODO] rama ELSE de IF V_PERIODO = 1');
        P_CTX.ENTRADA.P_FCHA_HSTA2 := V_HSTA;
        P_CTX.ENTRADA.P_DIAS2      := V_DIAS;
        P_CTX.MENOR_VLOR2          := V_MENOR;
        P_CTX.VLOR_DIARIO2         := V_VLOR_DIARIO;
      END IF;
    END LOOP;
  END PRC_APLICAR_TARIFA_PERIODO;

  /* Calcula los dias de cada periodo que se liquida con base de mes de 30 (solo tarifa M).
     RN-220-A: con SVE_PRDOS = 2 el desde es el desde del periodo. RN-220-B: sin cambio de fecha y con retiro
     el desde es el del periodo. En esas dos rutas un mensaje de FU_RESTA_MES30 rechaza con C_ERR_CALCULO_DIAS
     y el llamador revierte la transaccion. RN-220-C: sin cambio de fecha y sin retiro el desde se adelanta
     un mes si el hasta es menor que desde + 1 mes y el aviso no es A; con cambio de fecha el desde es el del
     periodo; en estas rutas no se evalua el mensaje.
     El desde efectivo del periodo 1 queda en FCHA_DSDE_EVALUADA y el del periodo 2 en P_FCHA_DSDE2.
     -- PENDIENTE: T_CONTEXTO no tiene un campo para el desde efectivo del periodo 2.
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT): se llenan P_DIAS1/2 de la entrada y los desde efectivos
     @param P_RES resultado: OK, o C_ERR_CALCULO_DIAS (OUT) */
  PROCEDURE PRC_CALCULAR_DIAS_PERIODO(P_CTX IN OUT T_CONTEXTO,
                                      P_RES OUT T_RESULTADO) IS
    V_MENSAJE  VARCHAR2(500);
    V_LIQUIDA  BOOLEAN;
    V_EVALUA   BOOLEAN;
    V_DSDE     DATE;
    V_HSTA     DATE;
    V_DESDE    DATE;
    V_DIAS     NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.TPO_TSA, ' ') <> C_TPO_TSA_MENSUAL THEN
      PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF NVL(P_CTX.TPO_TSA, '' '') <> C_TPO_TSA_MENSUAL');
      RETURN;
    END IF;

    FOR V_PERIODO IN 1 .. 2 LOOP
      IF V_PERIODO = 1 THEN
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF V_PERIODO = 1');
        V_LIQUIDA := P_CTX.LIQUIDAR1;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
      ELSE
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama ELSE de IF V_PERIODO = 1');
        V_LIQUIDA := P_CTX.LIQUIDAR2;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
      END IF;

      CONTINUE WHEN NOT V_LIQUIDA;

      V_DESDE  := V_DSDE;
      V_EVALUA := FALSE;
      IF NVL(P_CTX.SVE_PRDOS, 0) = C_PRDOS_DOS THEN
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF NVL(P_CTX.SVE_PRDOS, 0) = C_PRDOS_DOS');
        V_EVALUA := TRUE;
      ELSIF NVL(P_CTX.ENTRADA.P_CAMBIO_FECHA, C_NO) = C_NO THEN
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama ELSIF NVL(P_CTX.ENTRADA.P_CAMBIO_FECHA, C_NO) = C_NO');
        IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) = C_SI THEN
          PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) = C_SI');
          V_EVALUA := TRUE;
        ELSIF V_HSTA < ADD_MONTHS(V_DSDE, 1)
              AND P_CTX.AVS_DSCRPCION_ESTDO <> C_AVISO_CON_AUMENTO THEN
          PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama ELSIF V_HSTA < ADD_MONTHS(V_DSDE, 1) AND P_CTX.AVS_DSCRPCION_ESTDO <> C_AVISO_CON_AUMENTO');
          V_DESDE := ADD_MONTHS(V_DSDE, 1);
        END IF;
      END IF;

      V_MENSAJE := NULL;
      PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] ANTES   FU_RESTA_MES30');
      V_DIAS    := FU_RESTA_MES30(V_HSTA, V_DESDE, V_MENSAJE);
      PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] DESPUES FU_RESTA_MES30' || ' dias=' || TO_CHAR(V_DIAS));

      IF V_PERIODO = 1 THEN
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF V_PERIODO = 1');
        P_CTX.ENTRADA.P_DIAS1    := V_DIAS;
        P_CTX.FCHA_DSDE_EVALUADA := V_DESDE;
      ELSE
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama ELSE de IF V_PERIODO = 1');
        P_CTX.ENTRADA.P_DIAS2      := V_DIAS;
        P_CTX.ENTRADA.P_FCHA_DSDE2 := V_DESDE;
      END IF;

      IF V_EVALUA AND V_MENSAJE IS NOT NULL THEN
        PRC_TRZ('[PRC_CALCULAR_DIAS_PERIODO] rama IF V_EVALUA AND V_MENSAJE IS NOT NULL');
        PRC_SET_ERROR(C_ERR_CALCULO_DIAS, V_MENSAJE, 'RN-220-A', P_RES);
        EXIT;
      END IF;
    END LOOP;
  END PRC_CALCULAR_DIAS_PERIODO;

  /* Registra la novedad de aumento con PKG_OPERACION.PRC_NOVEDADES.
     RN-209: con aviso A se envia el valor asegurado y en otro caso el constituido; el avisado es siempre
     P_VLOR_AVSDO. RN-NEW-10 y D-33: con rechazo no bloqueante el mensaje se anula antes de la llamada y
     despues se evalua; un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO. RN-210-A: sin rechazo una
     excepcion se registra en el log y continua; luego un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO.
     PRC_NOVEDADES hace COMMIT y ROLLBACK propios (D-16). Deja ENTRO en el contexto.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto de la operacion (IN OUT): se actualizan CERTIFICADO_AUMENTO, ENTRO y MENSAJE_NOVEDAD
     @param P_RES resultado: OK, o C_ERR_NOVEDAD_AUMENTO (OUT) */
  PROCEDURE PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
    V_MENSAJE      VARCHAR2(2000);
    V_VLOR_ENVIADO NUMBER;
    V_CDGO_NOVEDAD VARCHAR2(2);
    V_CERTIFICADO  NUMBER;
    V_ENTRO        NUMBER;
    V_REGLA        VARCHAR2(30);
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, ' ') = C_AVISO_CON_AUMENTO THEN
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, '' '') = C_AVISO_CON_AUMENTO');
      V_VLOR_ENVIADO := P_CTX.VLOR_ASEGURADO_VIGENTE;
    ELSE
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama ELSE de IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, '' '') = C_AVISO_CON_AUMENTO');
      -- Constituido mensual anterior del concepto (DRV_VLOR_CNSTTDO de la forma, RN-209). CNSTTDO_TOTAL aun no esta
      -- calculado aqui (lo fija PRC_APLICAR_IGUALACION despues) y es el total nuevo: PRC_NOVEDADES recibia VALOR_ANT
      -- nulo y fallaba con ORA-01407 en RSGOS_VGNTES (DA-27, D-40).
      V_VLOR_ENVIADO := P_CTX.SVE_VLOR_CNSTTDO / NULLIF(P_CTX.SVE_PRDOS, 0);
    END IF;
    V_CDGO_NOVEDAD := NVL(P_CTX.CDGO_NOVEDAD, C_CNF_NOVEDAD_AUMENTO);
    V_CERTIFICADO  := P_CTX.CERTIFICADO_AUMENTO;
    V_ENTRO        := P_CTX.ENTRO;
    V_MENSAJE      := NULL;

    IF P_CTX.RCH_NO_BLOQUEANTE THEN
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama IF P_CTX.RCH_NO_BLOQUEANTE');
      V_REGLA := 'RN-NEW-10';
    ELSE
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama ELSE de IF P_CTX.RCH_NO_BLOQUEANTE');
      V_REGLA := 'RN-210-A';
    END IF;

    BEGIN
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] ANTES   PKG_OPERACION.PRC_NOVEDADES');
      PKG_OPERACION.PRC_NOVEDADES(P_CTX.ENTRADA.P_NMRO_SLCTUD,
                                  P_CTX.AVS_NMRO_PLZA,
                                  P_CTX.AVS_CLSE_PLZA,
                                  P_CTX.ENTRADA.P_RAM_CDGO,
                                  P_CTX.POL_SUC_CDGO,
                                  P_CTX.POL_SUC_CIA_CDGO,
                                  P_CTX.FCHA_NOVEDAD,
                                  P_CTX.ENTRADA.P_CDGO_AMPRO,
                                  P_CTX.ENTRADA.P_CNCPTO_VLOR,
                                  V_VLOR_ENVIADO,
                                  V_CERTIFICADO,
                                  P_CTX.ENTRADA.P_VLOR_AVSDO,
                                  V_CDGO_NOVEDAD,
                                  V_ENTRO,
                                  C_CNF_MODULO,
                                  V_MENSAJE,
                                  P_CTX.ENTRADA.P_USUARIO,
                                  C_CNF_NV_CESION,
                                  C_CNF_NV_COBRAR,
                                  P_CTX.PERIODO_SEGURO,
                                  NULL,
                                  NULL,
                                  C_CNF_NV_NOVEDAD_WEB);
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] DESPUES PKG_OPERACION.PRC_NOVEDADES');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        IF P_CTX.RCH_NO_BLOQUEANTE OR SQLCODE = C_ORA_CONEXION THEN
          PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama IF P_CTX.RCH_NO_BLOQUEANTE OR SQLCODE = C_ORA_CONEXION');
          RAISE;
        END IF;
        PRC_LOG('PRC_NOVEDADES ' || SQLERRM);
    END;

    P_CTX.CERTIFICADO_AUMENTO := V_CERTIFICADO;
    P_CTX.ENTRO               := V_ENTRO;
    P_CTX.MENSAJE_NOVEDAD     := SUBSTR(V_MENSAJE, 1, C_LONG_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      PRC_TRZ('[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama IF V_MENSAJE IS NOT NULL');
      PRC_SET_ERROR(C_ERR_NOVEDAD_AUMENTO, V_MENSAJE, V_REGLA, P_RES);
    END IF;
  END PRC_REGISTRAR_NOVEDAD_AUMENTO;

  /* Calcula los valores que se guardan en VLRES_SNSTROS.
     RN-NEW-17 (calculo): con aviso A, avisado y constituido son el avisado digitado por SVE_PRDOS; si el
     concepto es de recuperacion (R) el constituido es avisado / SVE_PRDOS. Sin aviso A se conservan los
     totales calculados en el contexto.
     Origen: commit implicito del bloque VSN (PRE-UPDATE).
     @param P_CTX contexto de la operacion (IN OUT): se llenan VLOR_AVSDO_PERSISTIR y VLOR_CNSTTDO_PERSISTIR
     @param P_RES resultado: siempre OK (OUT) */
  PROCEDURE PRC_CALCULAR_VALORES_PERSISTIR(P_CTX IN OUT T_CONTEXTO,
                                           P_RES OUT T_RESULTADO) IS
    V_TOTAL NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, ' ') = C_AVISO_CON_AUMENTO THEN
      PRC_TRZ('[PRC_CALCULAR_VALORES_PERSISTIR] rama IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, '' '') = C_AVISO_CON_AUMENTO');
      V_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
      P_CTX.VLOR_AVSDO_PERSISTIR   := V_TOTAL;
      P_CTX.VLOR_CNSTTDO_PERSISTIR := V_TOTAL;
      IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_RECUPERACION AND NVL(P_CTX.SVE_PRDOS, 0) <> 0 THEN
        PRC_TRZ('[PRC_CALCULAR_VALORES_PERSISTIR] rama IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_RECUPERACION AND NVL(P_CTX.SVE_PRDOS, 0) <> 0');
        P_CTX.VLOR_CNSTTDO_PERSISTIR := P_CTX.VLOR_AVSDO_PERSISTIR / P_CTX.SVE_PRDOS;
      END IF;
    ELSE
      PRC_TRZ('[PRC_CALCULAR_VALORES_PERSISTIR] rama ELSE de IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, '' '') = C_AVISO_CON_AUMENTO');
      P_CTX.VLOR_AVSDO_PERSISTIR   := P_CTX.AVSDO_TOTAL;
      P_CTX.VLOR_CNSTTDO_PERSISTIR := P_CTX.CNSTTDO_TOTAL;
    END IF;
  END PRC_CALCULAR_VALORES_PERSISTIR;

  /* ======================================================================
     SECCION 5: persistencia (borrados, liquidaciones, aumentos, valores y auditoria)
     ====================================================================== */

  /* Borra los valores de liquidacion pendientes del concepto y periodo.
     Es el mismo borrado de PR_CAMBIA_LIQUIDACION, FU_BORRA_LIQ y PR_BORRA_VALOR (filtros
     identicos), por eso se ejecuta una sola vez. Todos los tipos de liquidacion.
     Reglas: RN-227-A, RN-229-C, RN-229-E.
     Origen: PR_CAMBIA_LIQUIDACION, PR_BORRA_VALOR, FU_BORRA_LIQ.
     @param P_CTX contexto con la entrada y el periodo de pago cargado (IN OUT)
     @param P_RES resultado: OK o C_ERR_BORRAR_LIQUIDACION (OUT) */
  PROCEDURE PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX IN OUT T_CONTEXTO,
                                              P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    DELETE FROM VLRES_LQDCION
     WHERE VLQ_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND VLQ_PRDO        = P_CTX.SNA_PRDO
       AND VLQ_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND VLQ_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND VLQ_CNCPTO_VLOR = P_CTX.ENTRADA.P_CNCPTO_VLOR
       AND EXISTS (SELECT 1
                     FROM LQDCNES_DTLLE
                    WHERE LQT_NMRO_SLCTUD   = VLQ_NMRO_SLCTUD
                      AND LQT_TPO_LQDCION   = VLQ_TPO_LQDCION
                      AND LQT_PRDO          = VLQ_PRDO
                      AND LQT_SERIE         = VLQ_SERIE
                      AND LQT_NMRO_SNSTRO   = P_CTX.ENTRADA.P_NMRO_SNSTRO
                      AND LQT_ESTDO_LQDCION = C_CNF_ESTDO_LQDCION_PNDTE);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_VALORES_LIQ_PENDIENTES] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_BORRAR_VALORES_LIQ_PENDIENTES] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_BORRAR_LIQUIDACION,
                      'Error borrando los valores de la liquidacion del concepto.',
                      'RN-227-A', P_RES);
      END IF;
  END PRC_BORRAR_VALORES_LIQ_PENDIENTES;

  /* Borra el detalle (por solicitud, periodo y siniestro) y la cabecera tipo C_CNF_TPO_LQDCION
     (por solicitud y periodo) al cambiar la liquidacion. No filtra estado ni tipo en el detalle.
     El error -20500 del trigger AUD_BRRDO se registra en el log y se continua (D-22); cualquier
     otro error rechaza con C_ERR_BORRAR_DETALLE_LIQUIDACION.
     Reglas: RN-227-B, RN-227-C.
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto con la entrada y el periodo de pago cargado (IN OUT)
     @param P_RES resultado: OK o C_ERR_BORRAR_DETALLE_LIQUIDACION (OUT) */
  PROCEDURE PRC_BORRAR_DETALLE_CABECERA_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                               P_RES OUT T_RESULTADO) IS
    E_AUD_BRRDO EXCEPTION;
    PRAGMA EXCEPTION_INIT(E_AUD_BRRDO, -20500); -- valor de C_ORA_TRIGGER_BRRDO (el pragma exige literal)
  BEGIN
    PRC_SET_OK(P_RES);

    BEGIN
      DELETE FROM LQDCNES_DTLLE
       WHERE LQT_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQT_PRDO        = P_CTX.SNA_PRDO
         AND LQT_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CAMBIO] rama EXCEPTION WHEN E_AUD_BRRDO' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('AUD_BRRDO detalle cambio ' || SQLERRM);
    END;

    BEGIN
      DELETE FROM LQDCNES
       WHERE LQD_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQD_TPO_LQDCION = C_CNF_TPO_LQDCION
         AND LQD_PRDO        = P_CTX.SNA_PRDO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CAMBIO] rama EXCEPTION WHEN E_AUD_BRRDO' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('AUD_BRRDO cabecera cambio ' || SQLERRM);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CAMBIO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CAMBIO] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_BORRAR_DETALLE_LIQUIDACION,
                      'Error borrando el detalle o la cabecera de la liquidacion.',
                      'RN-227-B', P_RES);
      END IF;
  END PRC_BORRAR_DETALLE_CABECERA_CAMBIO;

  /* Borra el detalle tipo C_CNF_TPO_LQDCION (por solicitud, periodo, siniestro y ramo, sin filtrar
     estado) y luego la cabecera tipo C_CNF_TPO_LQDCION al borrar la liquidacion de un concepto.
     Mismo tratamiento de errores que PRC_BORRAR_DETALLE_CABECERA_CAMBIO (D-22).
     Reglas: RN-229-F.
     Origen: FU_BORRA_LIQ.
     @param P_CTX contexto con la entrada y el periodo de pago cargado (IN OUT)
     @param P_RES resultado: OK o C_ERR_BORRAR_DETALLE_LIQUIDACION (OUT) */
  PROCEDURE PRC_BORRAR_DETALLE_CABECERA_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                                 P_RES OUT T_RESULTADO) IS
    E_AUD_BRRDO EXCEPTION;
    PRAGMA EXCEPTION_INIT(E_AUD_BRRDO, -20500); -- valor de C_ORA_TRIGGER_BRRDO (el pragma exige literal)
  BEGIN
    PRC_SET_OK(P_RES);

    BEGIN
      DELETE FROM LQDCNES_DTLLE
       WHERE LQT_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQT_TPO_LQDCION = C_CNF_TPO_LQDCION
         AND LQT_PRDO        = P_CTX.SNA_PRDO
         AND LQT_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
         AND LQT_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CONCEPTO] rama EXCEPTION WHEN E_AUD_BRRDO' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('AUD_BRRDO detalle concepto ' || SQLERRM);
    END;

    BEGIN
      DELETE FROM LQDCNES
       WHERE LQD_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQD_TPO_LQDCION = C_CNF_TPO_LQDCION
         AND LQD_PRDO        = P_CTX.SNA_PRDO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CONCEPTO] rama EXCEPTION WHEN E_AUD_BRRDO' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        PRC_LOG('AUD_BRRDO cabecera concepto ' || SQLERRM);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_BORRAR_DETALLE_CABECERA_CONCEPTO] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_BORRAR_DETALLE_LIQUIDACION,
                      'Error borrando el detalle o la cabecera de la liquidacion.',
                      'RN-229-F', P_RES);
      END IF;
  END PRC_BORRAR_DETALLE_CABECERA_CONCEPTO;

  /* Borra los aumentos del concepto para el ramo, siniestro y solicitud.
     Los triggers AUD_AMNTOS_SNSTROS y TRG_AMNTOS_SNSTROS_CRM escriben respaldo y migracion.
     Reglas: RN-229-D.
     Origen: FU_BORRA_AMNTOS (reimplementado, DA-24).
     @param P_CTX contexto con la entrada (IN OUT)
     @param P_RES resultado: OK o C_ERR_BORRAR_AUMENTOS (OUT) */
  PROCEDURE PRC_BORRAR_AUMENTOS_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    DELETE FROM AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND AMN_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND AMN_SLCTUD      = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND AMN_CNCPTO      = P_CTX.ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_AUMENTOS_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('BORRAR_AUMENTOS SQLCODE ' || SQLCODE || ' ' || SQLERRM);
      PRC_SET_ERROR(C_ERR_BORRAR_AUMENTOS,
                    'Error al borrar la tabla de aumentos del concepto.',
                    'RN-229-D', P_RES);
  END PRC_BORRAR_AUMENTOS_CONCEPTO;

  /* Borra el concepto base de recuperacion del siniestro. El concepto base (VPR_VLOR_BSE) se lee
     de VLRES_PRDCTO por codigo de concepto y ramo; no se lee la fila del concepto en
     VLRES_SNSTROS (DA-19). Si no hay concepto base no borra nada. El trigger TRG_HSTRCO_VLRES
     respalda la fila borrada.
     Reglas: RN-229-B.
     Origen: PR_BORRA_VALOR (reimplementado).
     @param P_CTX contexto con la entrada (IN OUT)
     @param P_RES resultado: OK o C_ERR_BORRAR_VALOR_BASE (OUT) */
  PROCEDURE PRC_BORRAR_VALOR_BASE(P_CTX IN OUT T_CONTEXTO,
                                  P_RES OUT T_RESULTADO) IS
    V_VLOR_BSE VLRES_PRDCTO.VPR_VLOR_BSE%TYPE;
  BEGIN
    PRC_SET_OK(P_RES);

    BEGIN
      SELECT VPR_VLOR_BSE
        INTO V_VLOR_BSE
        FROM VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = P_CTX.ENTRADA.P_RAM_CDGO
         AND VPR_CDGO     = P_CTX.ENTRADA.P_CNCPTO_VLOR;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_TRZ('[PRC_BORRAR_VALOR_BASE] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_VLOR_BSE := NULL;
    END;

    IF V_VLOR_BSE IS NULL THEN
      PRC_TRZ('[PRC_BORRAR_VALOR_BASE] rama IF V_VLOR_BSE IS NULL');
      RETURN;
    END IF;

    DELETE FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND VSN_CNCPTO_VLOR = V_VLOR_BSE
       AND VSN_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND VSN_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND VSN_LQDCION     = C_CNF_LQDCION_BASE_RCPRCION;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_BORRAR_VALOR_BASE] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_BORRAR_VALOR_BASE] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_BORRAR_VALOR_BASE,
                      'Error borrando el concepto base de recuperacion.',
                      'RN-229-B', P_RES);
      END IF;
  END PRC_BORRAR_VALOR_BASE;

  /* Registra la liquidacion de cada periodo marcado para liquidar y con valor neto positivo.
     Usa INSERTA_CONCEPTO_LIQUIDACION con origen C_CNF_ORGEN_GENERADA y el usuario de la entrada
     (DA-08). Un mensaje no nulo o una excepcion rechazan con C_ERR_LIQUIDACION_NO_REALIZADA.
     Los triggers de LQDCNES, LQDCNES_DTLLE y VLRES_LQDCION validan fechas y generan la deuda.
     Reglas: RN-225, RN-215.
     Origen: PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto con la entrada, el periodo, la fecha de pago y los periodos calculados (IN OUT)
     @param P_RES resultado: OK o C_ERR_LIQUIDACION_NO_REALIZADA (OUT) */
  PROCEDURE PRC_INSERTAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
    V_TPO_LQDCION LQDCNES_DTLLE.LQT_TPO_LQDCION%TYPE;
    V_MENSAJE     VARCHAR2(1000);
    V_LIQUIDAR    BOOLEAN;
    V_VLOR        NUMBER;
    V_DESDE       DATE;
    V_HASTA       DATE;
    V_DIAS        NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);

    FOR V_PERIODO IN 1 .. C_PRDOS_DOS LOOP
      -- PENDIENTE: el desde efectivo de cada periodo debe quedar en P_FCHA_DSDE1/P_FCHA_DSDE2 de la entrada (secciones 3 y 4)
      IF V_PERIODO = 1 THEN
        PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama IF V_PERIODO = 1');
        V_LIQUIDAR := P_CTX.LIQUIDAR1;
        -- Valor diario del periodo (MENOR_VLOR / 30 con tarifa M, RN-219-A), el que inserta la forma; sin
        -- tarifa M ni U no se calcula y se inserta MENOR_VLOR sin dividir, como la forma (DA-28, D-41).
        V_VLOR     := NVL(P_CTX.VLOR_DIARIO1, P_CTX.MENOR_VLOR1);
        V_DESDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HASTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
        V_DIAS     := P_CTX.ENTRADA.P_DIAS1;
      ELSE
        PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama ELSE de IF V_PERIODO = 1');
        V_LIQUIDAR := P_CTX.LIQUIDAR2;
        -- Valor diario del periodo (MENOR_VLOR / 30 con tarifa M, RN-219-A), el que inserta la forma; sin
        -- tarifa M ni U no se calcula y se inserta MENOR_VLOR sin dividir, como la forma (DA-28, D-41).
        V_VLOR     := NVL(P_CTX.VLOR_DIARIO2, P_CTX.MENOR_VLOR2);
        V_DESDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HASTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
        V_DIAS     := P_CTX.ENTRADA.P_DIAS2;
      END IF;

      IF V_LIQUIDAR AND NVL(V_VLOR, 0) > 0 THEN
        PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama IF V_LIQUIDAR AND NVL(V_VLOR, 0) > 0');
        V_TPO_LQDCION := C_CNF_TPO_LQDCION;
        V_MENSAJE     := NULL;
        INSERTA_CONCEPTO_LIQUIDACION(
          NMRO_SLCTUD  => P_CTX.ENTRADA.P_NMRO_SLCTUD,
          PRDO         => P_CTX.SNA_PRDO,
          SNSTRO       => P_CTX.ENTRADA.P_NMRO_SNSTRO,
          DSDE         => V_DESDE,
          HSTA         => V_HASTA,
          TPO_LQDCION  => V_TPO_LQDCION,
          USUARIO      => P_CTX.ENTRADA.P_USUARIO,
          DIAS         => V_DIAS,
          FCHA_MRA     => P_CTX.ENTRADA.P_FCHA_MRA,
          RAM_CDGO     => P_CTX.ENTRADA.P_RAM_CDGO,
          CDGO_AMPRO   => P_CTX.ENTRADA.P_CDGO_AMPRO,
          CNCPTO_VLOR  => P_CTX.ENTRADA.P_CNCPTO_VLOR,
          VLOR         => V_VLOR,
          VLOR_ORGNAL  => V_VLOR,
          ORGEN        => C_CNF_ORGEN_GENERADA,
          FCHA_PGO     => P_CTX.FCHA_PGO,
          MENSAJE      => V_MENSAJE);

        IF V_MENSAJE IS NOT NULL THEN
          PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama IF V_MENSAJE IS NOT NULL');
          PRC_LOG('INSERTA_CONCEPTO_LIQUIDACION periodo ' || V_PERIODO || ': ' || V_MENSAJE);
          PRC_SET_ERROR(C_ERR_LIQUIDACION_NO_REALIZADA,
                        'No se realizo la liquidacion.', 'RN-225', P_RES);
          EXIT;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_INSERTAR_LIQUIDACION] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_LIQUIDACION_NO_REALIZADA,
                      'No se realizo la liquidacion.', 'RN-225', P_RES);
      END IF;
  END PRC_INSERTAR_LIQUIDACION;

  /* Inserta la liquidacion adicional por la diferencia diaria de una liquidacion afectada.
     Solo el MENSAJE de la rutina decide el error (D-34: SQL%NOTFOUND no es confiable tras un
     procedimiento externo). Un mensaje o una excepcion rechazan con C_ERR_CORRECCION_LIQUIDACIONES.
     Reglas: RN-214-B.
     Origen: PR_CORREGIR_LIQ_AUMENTOS.
     NOTA: recibe la liquidacion afectada, la diferencia y los dias como parametros porque el
     contexto no tiene campos para la fila del cursor de PRC_CORREGIR_LIQUIDACIONES.
     @param P_CTX contexto con la entrada, el periodo y la fecha de pago (IN)
     @param P_LIQ detalle de la liquidacion afectada (IN)
     @param P_DIFERENCIA diferencia diaria a liquidar (IN)
     @param P_DIAS dias de la liquidacion calculados con FU_RESTA_MES30 (IN)
     @param P_RES resultado: OK o C_ERR_CORRECCION_LIQUIDACIONES (OUT) */
  PROCEDURE PRC_INSERTAR_LIQUIDACION_ADICIONAL(P_CTX        IN T_CONTEXTO,
                                               P_LIQ        IN LQDCNES_DTLLE%ROWTYPE,
                                               P_DIFERENCIA IN NUMBER,
                                               P_DIAS       IN NUMBER,
                                               P_RES        OUT T_RESULTADO) IS
    V_TPO_LQDCION LQDCNES_DTLLE.LQT_TPO_LQDCION%TYPE := P_LIQ.LQT_TPO_LQDCION;
    V_MENSAJE     VARCHAR2(1000);
  BEGIN
    PRC_SET_OK(P_RES);

    INSERTA_CONCEPTO_LIQUIDACION(
      NMRO_SLCTUD  => P_CTX.ENTRADA.P_NMRO_SLCTUD,
      PRDO         => P_CTX.SNA_PRDO,
      SNSTRO       => P_LIQ.LQT_NMRO_SNSTRO,
      DSDE         => P_LIQ.LQT_FCHA_DSDE,
      HSTA         => P_LIQ.LQT_FCHA_HSTA,
      TPO_LQDCION  => V_TPO_LQDCION,
      USUARIO      => P_CTX.ENTRADA.P_USUARIO,
      DIAS         => P_DIAS,
      FCHA_MRA     => P_LIQ.LQT_FCHA_MRA,
      RAM_CDGO     => P_CTX.ENTRADA.P_RAM_CDGO,
      CDGO_AMPRO   => C_CNF_AMPARO_CANON,
      CNCPTO_VLOR  => C_CNF_CNCPTO_CANON,
      VLOR         => P_DIFERENCIA,
      VLOR_ORGNAL  => 0,
      ORGEN        => C_CNF_ORGEN_ADICIONAL,
      FCHA_PGO     => P_CTX.FCHA_PGO,
      MENSAJE      => V_MENSAJE);

    IF V_MENSAJE IS NOT NULL THEN
      PRC_TRZ('[PRC_INSERTAR_LIQUIDACION_ADICIONAL] rama IF V_MENSAJE IS NOT NULL');
      PRC_LOG('Liquidacion adicional: ' || V_MENSAJE);
      PRC_SET_ERROR(C_ERR_CORRECCION_LIQUIDACIONES,
                    'Error cambiando la liquidacion actual.', 'RN-214-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_INSERTAR_LIQUIDACION_ADICIONAL] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_INSERTAR_LIQUIDACION_ADICIONAL] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_CORRECCION_LIQUIDACIONES,
                      'Error cambiando la liquidacion actual.', 'RN-214-B', P_RES);
      END IF;
  END PRC_INSERTAR_LIQUIDACION_ADICIONAL;

  /* Suma la diferencia a VLQ_VLOR_ORGNAL de la liquidacion anterior (mismo periodo, serie,
     ramo, amparo y concepto). Si no actualiza ninguna fila rechaza con
     C_ERR_ACTUALIZAR_VALOR_ORIGINAL y el bucle de correccion termina.
     Reglas: RN-214-C.
     Origen: PR_CORREGIR_LIQ_AUMENTOS.
     NOTA: recibe la liquidacion afectada y la diferencia como parametros por la misma razon que
     PRC_INSERTAR_LIQUIDACION_ADICIONAL.
     @param P_LIQ detalle de la liquidacion afectada (IN)
     @param P_DIFERENCIA diferencia diaria que se suma al valor original (IN)
     @param P_RES resultado: OK o C_ERR_ACTUALIZAR_VALOR_ORIGINAL (OUT) */
  PROCEDURE PRC_ACTUALIZAR_VALOR_ORIGINAL(P_LIQ        IN LQDCNES_DTLLE%ROWTYPE,
                                          P_DIFERENCIA IN NUMBER,
                                          P_RES        OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    UPDATE VLRES_LQDCION
       SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + P_DIFERENCIA
     WHERE VLQ_NMRO_SLCTUD = P_LIQ.LQT_NMRO_SLCTUD
       AND VLQ_TPO_LQDCION = P_LIQ.LQT_TPO_LQDCION
       AND VLQ_PRDO        = P_LIQ.LQT_PRDO
       AND VLQ_SERIE       = P_LIQ.LQT_SERIE
       AND VLQ_RAM_CDGO    = P_LIQ.LQT_RAM_CDGO
       AND VLQ_CDGO_AMPRO  = C_CNF_AMPARO_CANON
       AND VLQ_CNCPTO_VLOR = C_CNF_CNCPTO_CANON;

    IF SQL%ROWCOUNT = 0 THEN
      PRC_TRZ('[PRC_ACTUALIZAR_VALOR_ORIGINAL] rama IF SQL%ROWCOUNT = 0');
      PRC_SET_ERROR(C_ERR_ACTUALIZAR_VALOR_ORIGINAL,
                    'No se pudo actualizar el valor original en la liquidacion anterior.',
                    'RN-214-C', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_VALOR_ORIGINAL] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_ACTUALIZAR_VALOR_ORIGINAL] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_ACTUALIZAR_VALOR_ORIGINAL,
                      'No se pudo actualizar el valor original en la liquidacion anterior.',
                      'RN-214-C', P_RES);
      END IF;
  END PRC_ACTUALIZAR_VALOR_ORIGINAL;

  /* Corrige las liquidaciones de canon por el nuevo valor avisado. Recorre las liquidaciones de
     la solicitud con fecha hasta >= mora, amparo y concepto de canon y origen distinto de
     adicional. Por cada una valida la fecha desde contra la mora (RN-213), calcula la diferencia
     diaria (nuevo avisado / 30 menos VLQ_VLOR_ORGNAL) y, si es distinta de 0, calcula los dias con
     FU_RESTA_MES30, inserta la adicional y actualiza el valor original. Se detiene en el primer error.
     Reglas: RN-NEW-13, RN-214-A.
     Origen: PR_CORREGIR_LIQ_AUMENTOS (reimplementado).
     @param P_CTX contexto con la entrada (mora y nuevo avisado), el periodo y la fecha de pago (IN OUT)
     @param P_RES resultado: OK o el primer error del bucle (OUT) */
  PROCEDURE PRC_CORREGIR_LIQUIDACIONES(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
    CURSOR C_LIQUIDACIONES(P_SOLICITUD NUMBER, P_FCHA_MORA DATE) IS
      SELECT d.LQT_NMRO_SLCTUD, d.LQT_TPO_LQDCION, d.LQT_PRDO, d.LQT_SERIE,
             d.LQT_FCHA_DSDE, d.LQT_FCHA_HSTA, d.LQT_FCHA_MRA, d.LQT_NMRO_SNSTRO,
             d.LQT_RAM_CDGO, v.VLQ_VLOR_ORGNAL
        FROM LQDCNES_DTLLE d
       INNER JOIN VLRES_LQDCION v
          ON v.VLQ_NMRO_SLCTUD = d.LQT_NMRO_SLCTUD
         AND v.VLQ_TPO_LQDCION = d.LQT_TPO_LQDCION
         AND v.VLQ_PRDO        = d.LQT_PRDO
         AND v.VLQ_SERIE       = d.LQT_SERIE
         AND v.VLQ_RAM_CDGO    = d.LQT_RAM_CDGO
       WHERE d.LQT_NMRO_SLCTUD = P_SOLICITUD
         AND d.LQT_FCHA_HSTA  >= P_FCHA_MORA
         AND v.VLQ_CDGO_AMPRO  = C_CNF_AMPARO_CANON
         AND v.VLQ_CNCPTO_VLOR = C_CNF_CNCPTO_CANON
         AND v.VLQ_ORGEN      <> C_CNF_ORGEN_ADICIONAL;

    V_LIQ              LQDCNES_DTLLE%ROWTYPE;
    V_VALOR_DIARIO_NVO NUMBER;
    V_DIFERENCIA       NUMBER;
    V_DIAS             NUMBER;
    V_MENSAJE          VARCHAR2(1000);
  BEGIN
    PRC_SET_OK(P_RES);
    V_VALOR_DIARIO_NVO := P_CTX.ENTRADA.P_VLOR_AVSDO / C_DIAS_MES_COMERCIAL;

    FOR R_LIQ IN C_LIQUIDACIONES(P_CTX.ENTRADA.P_NMRO_SLCTUD, P_CTX.ENTRADA.P_FCHA_MRA) LOOP
      V_DIFERENCIA := V_VALOR_DIARIO_NVO - R_LIQ.VLQ_VLOR_ORGNAL;

      IF V_DIFERENCIA <> 0 THEN
        PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] rama IF V_DIFERENCIA <> 0');
        PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] ANTES   FU_RESTA_MES30');
        V_DIAS := FU_RESTA_MES30(R_LIQ.LQT_FCHA_HSTA, R_LIQ.LQT_FCHA_DSDE, V_MENSAJE);
        PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] DESPUES FU_RESTA_MES30' || ' dias=' || TO_CHAR(V_DIAS));
        IF V_MENSAJE IS NOT NULL THEN
          PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] rama IF V_MENSAJE IS NOT NULL');
          PRC_LOG('FU_RESTA_MES30: ' || V_MENSAJE);
          PRC_SET_ERROR(C_ERR_CALCULO_DIAS,
                        'Error calculando los dias de la liquidacion.', 'RN-214-A', P_RES);
          EXIT;
        END IF;

        PRC_TRZ('ANTES   PRC_VALIDAR_FECHA_DESDE_MORA');
        PRC_VALIDAR_FECHA_DESDE_MORA(R_LIQ.LQT_FCHA_DSDE, R_LIQ.LQT_FCHA_MRA, P_RES);
        PRC_TRZ('DESPUES PRC_VALIDAR_FECHA_DESDE_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        EXIT WHEN FUN_ES_ERROR(P_RES.CODIGO);

        V_LIQ.LQT_NMRO_SLCTUD := R_LIQ.LQT_NMRO_SLCTUD;
        V_LIQ.LQT_TPO_LQDCION := R_LIQ.LQT_TPO_LQDCION;
        V_LIQ.LQT_PRDO        := R_LIQ.LQT_PRDO;
        V_LIQ.LQT_SERIE       := R_LIQ.LQT_SERIE;
        V_LIQ.LQT_FCHA_DSDE   := R_LIQ.LQT_FCHA_DSDE;
        V_LIQ.LQT_FCHA_HSTA   := R_LIQ.LQT_FCHA_HSTA;
        V_LIQ.LQT_FCHA_MRA    := R_LIQ.LQT_FCHA_MRA;
        V_LIQ.LQT_NMRO_SNSTRO := R_LIQ.LQT_NMRO_SNSTRO;
        V_LIQ.LQT_RAM_CDGO    := R_LIQ.LQT_RAM_CDGO;

        PRC_TRZ('ANTES   PRC_INSERTAR_LIQUIDACION_ADICIONAL');
        PRC_INSERTAR_LIQUIDACION_ADICIONAL(P_CTX, V_LIQ, V_DIFERENCIA, V_DIAS, P_RES);
        PRC_TRZ('DESPUES PRC_INSERTAR_LIQUIDACION_ADICIONAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        EXIT WHEN FUN_ES_ERROR(P_RES.CODIGO);

        PRC_TRZ('ANTES   PRC_ACTUALIZAR_VALOR_ORIGINAL');
        PRC_ACTUALIZAR_VALOR_ORIGINAL(V_LIQ, V_DIFERENCIA, P_RES);
        PRC_TRZ('DESPUES PRC_ACTUALIZAR_VALOR_ORIGINAL' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
        EXIT WHEN FUN_ES_ERROR(P_RES.CODIGO);
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_CORREGIR_LIQUIDACIONES] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_CORRECCION_LIQUIDACIONES,
                      'Error cambiando la liquidacion actual.', 'RN-NEW-13', P_RES);
      END IF;
  END PRC_CORREGIR_LIQUIDACIONES;

  /* Asegura que cada aumento del concepto de canon tenga el aumento de cuota del mismo dia. Si no
     existe (NO_DATA_FOUND) lo inserta con valores 0, usuario de la entrada y observacion nula. Dos
     aumentos de cuota el mismo dia (TOO_MANY_ROWS) y cualquier otro error rechazan con
     C_ERR_CUOTA_AUMENTO. No inserta el concepto de canon de relleno (DA-06). El ramo y el amparo
     del aumento nuevo salen del aumento de canon, porque la operacion no recibe amparo.
     Reglas: RN-211.
     Origen: VALIDAR_CUOTA (reimplementado).
     @param P_CTX contexto con la entrada: solicitud, siniestro, mora y usuario (IN OUT)
     @param P_RES resultado: OK o C_ERR_CUOTA_AUMENTO (OUT) */
  PROCEDURE PRC_ASEGURAR_AUMENTO_CUOTA(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
    CURSOR C_AUMENTOS(P_SINIESTRO NUMBER, P_SOLICITUD NUMBER, P_FCHA_MORA DATE) IS
      SELECT AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO
        FROM AMNTOS_SNSTROS
       WHERE AMN_NMRO_SNSTRO = P_SINIESTRO
         AND AMN_SLCTUD      = P_SOLICITUD
         AND AMN_FCHA_MRA    = P_FCHA_MORA
         AND AMN_CNCPTO      = C_CNF_CNCPTO_CANON;

    V_VALOR AMNTOS_SNSTROS.AMN_VLOR%TYPE;
  BEGIN
    PRC_SET_OK(P_RES);

    FOR R_AUMENTO IN C_AUMENTOS(P_CTX.ENTRADA.P_NMRO_SNSTRO,
                                P_CTX.ENTRADA.P_NMRO_SLCTUD,
                                P_CTX.ENTRADA.P_FCHA_MRA) LOOP
      BEGIN
        SELECT AMN_VLOR
          INTO V_VALOR
          FROM AMNTOS_SNSTROS
         WHERE AMN_NMRO_SNSTRO       = P_CTX.ENTRADA.P_NMRO_SNSTRO
           AND AMN_SLCTUD            = P_CTX.ENTRADA.P_NMRO_SLCTUD
           AND AMN_FCHA_MRA          = P_CTX.ENTRADA.P_FCHA_MRA
           AND AMN_CNCPTO            = C_CNF_CNCPTO_CUOTA
           AND TRUNC(AMN_FCHA_AMNTO) = TRUNC(R_AUMENTO.AMN_FCHA_AMNTO);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          PRC_TRZ('[PRC_ASEGURAR_AUMENTO_CUOTA] rama EXCEPTION WHEN NO_DATA_FOUND' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
          INSERT INTO AMNTOS_SNSTROS
                 (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO,
                  AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA,
                  AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION)
          VALUES (P_CTX.ENTRADA.P_NMRO_SNSTRO, R_AUMENTO.AMN_RAM_CDGO, R_AUMENTO.AMN_CDGO_AMPRO,
                  R_AUMENTO.AMN_FCHA_AMNTO, C_CNF_CNCPTO_CUOTA, 0, 0,
                  P_CTX.ENTRADA.P_NMRO_SLCTUD, P_CTX.ENTRADA.P_FCHA_MRA,
                  P_CTX.ENTRADA.P_USUARIO, R_AUMENTO.AMN_FCHA_AMNTO, NULL);
      END;
    END LOOP;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_TRZ('[PRC_ASEGURAR_AUMENTO_CUOTA] rama EXCEPTION WHEN TOO_MANY_ROWS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_LOG('Dos aumentos de cuota el mismo dia, solicitud ' || P_CTX.ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CUOTA_AUMENTO,
                    'Error creando el registro de cuota.', 'RN-211', P_RES);
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ASEGURAR_AUMENTO_CUOTA] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
        PRC_TRZ('[PRC_ASEGURAR_AUMENTO_CUOTA] rama IF P_RES.CODIGO = C_ERR_INTERNO');
        PRC_SET_ERROR(C_ERR_CUOTA_AUMENTO,
                      'Error creando el registro de cuota.', 'RN-211', P_RES);
      END IF;
  END PRC_ASEGURAR_AUMENTO_CUOTA;

  /* Guarda el avisado y el constituido calculados del concepto en VLRES_SNSTROS. Los triggers
     TR_VLDAR_VLRES, TRG_HSTRCO_VLRES y TRG_VLRES_SNSTROS_CRM se ejecutan solos; sus errores
     -20500 se mapean a C_ERR_TRIGGER_BD (D-35). Si no existe la fila no actualiza nada.
     Reglas: RN-NEW-17.
     Origen: commit implicito del bloque VSN.
     @param P_CTX contexto con la entrada y los valores a persistir (IN OUT)
     @param P_RES resultado: OK o error mapeado (OUT) */
  PROCEDURE PRC_ACTUALIZAR_VALORES_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                            P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    UPDATE VLRES_SNSTROS
       SET VSN_VLOR_AVSDO   = P_CTX.VLOR_AVSDO_PERSISTIR,
           VSN_VLOR_CNSTTDO = P_CTX.VLOR_CNSTTDO_PERSISTIR
     WHERE VSN_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND VSN_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND VSN_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND VSN_CNCPTO_VLOR = P_CTX.ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_VALORES_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_VALORES_CONCEPTO;

  /* Guarda los acumulados de avisado en AMPROS_SNSTROS y AVSOS_SNSTROS. Los de constituido se
     guardan con aviso con aumento (RN-NEW-04) o cuando el cambio de seguro igualo el constituido
     (RN-096); en otro caso el constituido de las tablas queda igual. El total de la deuda se calcula
     pero no se guarda (D-29).
     Reglas: RN-NEW-03, RN-NEW-04, RN-096.
     Origen: WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO).
     @param P_CTX contexto con la entrada y los acumulados calculados (IN OUT)
     @param P_RES resultado: OK o error mapeado (OUT) */
  PROCEDURE PRC_ACTUALIZAR_ACUMULADOS(P_CTX IN OUT T_CONTEXTO,
                                      P_RES OUT T_RESULTADO) IS
    V_GUARDA_CNSTTDO BOOLEAN;
    V_AMP_CNSTTDO    NUMBER := NULL;
    V_SNS_CNSTTDO    NUMBER := NULL;
  BEGIN
    PRC_SET_OK(P_RES);

    V_GUARDA_CNSTTDO := (NVL(P_CTX.AVS_DSCRPCION_ESTDO, C_NO) = C_AVISO_CON_AUMENTO)
                        OR (P_CTX.EJECUTA_CAMBIO_SEGURO AND NOT P_CTX.CAMBIO_SEGURO_FALLIDO);
    IF V_GUARDA_CNSTTDO THEN
      PRC_TRZ('[PRC_ACTUALIZAR_ACUMULADOS] rama IF V_GUARDA_CNSTTDO');
      V_AMP_CNSTTDO := P_CTX.ACUM_AMP_VLOR_CNSTTDO;
      V_SNS_CNSTTDO := P_CTX.ACUM_SNS_VLOR_CNSTTDO;
    END IF;

    UPDATE AMPROS_SNSTROS
       SET AMS_VLOR_AVSDO   = P_CTX.ACUM_AMP_VLOR_AVSDO,
           AMS_VLOR_CNSTTDO = NVL(V_AMP_CNSTTDO, AMS_VLOR_CNSTTDO)
     WHERE AMS_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND AMS_CDGO_AMPRO  = P_CTX.ENTRADA.P_CDGO_AMPRO
       AND AMS_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO
       AND AMS_NMRO_ITEM   = P_CTX.ENTRADA.P_NMRO_SLCTUD;

    UPDATE AVSOS_SNSTROS
       SET SNA_VLOR_AVSDO   = P_CTX.ACUM_SNS_VLOR_AVSDO,
           SNA_VLOR_CNSTTDO = NVL(V_SNS_CNSTTDO, SNA_VLOR_CNSTTDO)
     WHERE SNA_NMRO_ITEM   = P_CTX.ENTRADA.P_NMRO_SLCTUD
       AND SNA_NMRO_SNSTRO = P_CTX.ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO    = P_CTX.ENTRADA.P_RAM_CDGO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_ACTUALIZAR_ACUMULADOS] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ACTUALIZAR_ACUMULADOS;

  /* Audita con INSERTAR_AUDITORIA el aumento que paso el limite. Solo actua en la rama de rechazo
     no bloqueante cuando PRC_NOVEDADES dejo ENTRO = 0; en otro caso termina OK sin hacer nada.
     Registra el campo RIVN_VLOR_DFRNCIA con el constituido previo mensual como valor anterior y el
     avisado como valor, con el usuario de la entrada (DA-08). Un mensaje de error de la rutina
     rechaza con C_ERR_INTERNO.
     Reglas: RN-208-B.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto con la entrada, el aviso y las marcas del rechazo (IN OUT)
     @param P_RES resultado: OK o C_ERR_INTERNO (OUT) */
  PROCEDURE PRC_AUDITAR_LIMITE_NOVEDAD(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
    V_MENSAJE VARCHAR2(1000);
  BEGIN
    PRC_SET_OK(P_RES);

    IF NOT (P_CTX.RCH_NO_BLOQUEANTE AND NVL(P_CTX.ENTRO, 0) = 0) THEN
      PRC_TRZ('[PRC_AUDITAR_LIMITE_NOVEDAD] rama IF NOT (P_CTX.RCH_NO_BLOQUEANTE AND NVL(P_CTX.ENTRO, 0) = 0)');
      RETURN;
    END IF;

    -- PENDIENTE: confirmar que el constituido mensual previo es SVE_VLOR_CNSTTDO / SVE_PRDOS (DRV_VLOR_CNSTTDO de la forma)
    INSERTAR_AUDITORIA(
      TABLA      => 'RSGOS_VGNTES_NVDDES',
      LLAVE1     => TO_CHAR(SYSDATE),
      LLAVE2     => P_CTX.ENTRADA.P_CDGO_AMPRO,
      LLAVE3     => P_CTX.ENTRADA.P_RAM_CDGO,
      LLAVE4     => TO_CHAR(P_CTX.ENTRADA.P_NMRO_SLCTUD),
      LLAVE5     => TO_CHAR(P_CTX.AVS_NMRO_PLZA),
      LLAVE6     => C_CNF_NOVEDAD_AUMENTO,
      LLAVE7     => NULL,
      LLAVE8     => NULL,
      LLAVE9     => NULL,
      LLAVE10    => NULL,
      CAMPO      => 'RIVN_VLOR_DFRNCIA',
      VALOR_ANT  => TO_CHAR(P_CTX.SVE_VLOR_CNSTTDO / NULLIF(P_CTX.SVE_PRDOS, 0)),
      VALOR      => TO_CHAR(P_CTX.ENTRADA.P_VLOR_AVSDO),
      MODULO     => C_CNF_MODULO,
      USUARIO    => P_CTX.ENTRADA.P_USUARIO,
      FECHA      => SYSDATE,
      RAZON      => C_MSG_PASA_LIMITE,
      MENSAJE    => V_MENSAJE);

    IF V_MENSAJE IS NOT NULL THEN
      PRC_TRZ('[PRC_AUDITAR_LIMITE_NOVEDAD] rama IF V_MENSAJE IS NOT NULL');
      PRC_LOG('INSERTAR_AUDITORIA: ' || V_MENSAJE);
      PRC_SET_ERROR(C_ERR_INTERNO, C_MSG_INTERNO, 'RN-208-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_AUDITAR_LIMITE_NOVEDAD] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_AUDITAR_LIMITE_NOVEDAD;

  /* ======================================================================
     SECCION 6: orquestacion por operacion
     ====================================================================== */

  /* Orquesta la carga comun: valida la entrada, lee el aviso y el tipo de concepto.
     Se detiene en el primer error. Sin concepto en la entrada (validar cuota) no lee el tipo.
     Reglas: ninguna (orquestacion).
     Origen: convencion del equipo (organizacion del cuerpo).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_CARGAR_BASE(P_CTX IN OUT T_CONTEXTO,
                                P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_VALIDAR_ENTRADA');
    PRC_VALIDAR_ENTRADA(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_ENTRADA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_BASE] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_AVISO');
    PRC_CARGAR_AVISO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_AVISO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_BASE] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IS NOT NULL THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_BASE] rama IF P_CTX.ENTRADA.P_CNCPTO_VLOR IS NOT NULL');
      PRC_TRZ('ANTES   PRC_CARGAR_TIPO_CONCEPTO');
      PRC_CARGAR_TIPO_CONCEPTO(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_CARGAR_TIPO_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_CARGAR_BASE;

  /* Orquesta la carga de datos de la liquidacion: valores previos, fecha de pago y periodo,
     fecha de desocupacion, datos de poliza y tarifa. No escribe.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION (carga de datos).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_CARGAR_VALORES_PREVIOS');
    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_VALORES_PREVIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PREPARAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_FECHA_PAGO');
    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PREPARAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_DESOCUPACION');
    PRC_CARGAR_DESOCUPACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DESOCUPACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PREPARAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_DATOS_POLIZA');
    PRC_CARGAR_DATOS_POLIZA(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DATOS_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PREPARAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_TARIFA');
    PRC_CARGAR_TARIFA(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_TARIFA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_PREPARAR_LIQUIDACION;

  /* Modo generar: calcula y valida sin escribir. Orden: periodo 2 por retiro, unificar periodos,
     ajuste de fraccionado, valor base, tarifa, dias, ajuste bisiesto y limites.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION (calculo y validacion).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del calculo (OUT) */
  PROCEDURE PRC_ORQ_CALCULAR_GENERAR(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_RESOLVER_RETIRO_PERIODO2');
    PRC_RESOLVER_RETIRO_PERIODO2(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_RESOLVER_RETIRO_PERIODO2' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_UNIFICAR_PERIODOS');
    PRC_UNIFICAR_PERIODOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_UNIFICAR_PERIODOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_AJUSTAR_FRACCIONADO');
    PRC_AJUSTAR_FRACCIONADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_AJUSTAR_FRACCIONADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_VALOR_BASE_PERIODO');
    PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_VALOR_BASE_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_APLICAR_TARIFA_PERIODO');
    PRC_APLICAR_TARIFA_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_APLICAR_TARIFA_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_DIAS_PERIODO');
    PRC_CALCULAR_DIAS_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_DIAS_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_AJUSTAR_BISIESTO');
    PRC_AJUSTAR_BISIESTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_AJUSTAR_BISIESTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_VALIDAR_LIMITES_LIQUIDACION');
    PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_LIMITES_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CALCULAR_GENERAR;

  /* Modo cambiar: calcula y valida sin escribir. Orden: fechas del primer mes, forzar periodo 1
     al total avisado, unificar periodos, valor base, tarifa, dias, limites (sin rechazo) y, con
     valor neto positivo, fecha desde de cada periodo contra la mora.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIA_LIQUIDACION (calculo y validacion).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del calculo (OUT) */
  PROCEDURE PRC_ORQ_CALCULAR_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_CALCULAR_FECHAS_PRIMER_MES');
    PRC_CALCULAR_FECHAS_PRIMER_MES(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_FECHAS_PRIMER_MES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_FORZAR_PERIODO_CAMBIO');
    PRC_FORZAR_PERIODO_CAMBIO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_FORZAR_PERIODO_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_UNIFICAR_PERIODOS');
    PRC_UNIFICAR_PERIODOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_UNIFICAR_PERIODOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_VALOR_BASE_PERIODO');
    PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_VALOR_BASE_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_APLICAR_TARIFA_PERIODO');
    PRC_APLICAR_TARIFA_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_APLICAR_TARIFA_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_DIAS_PERIODO');
    PRC_CALCULAR_DIAS_PERIODO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_DIAS_PERIODO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_VALIDAR_LIMITES_LIQUIDACION');
    PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_LIMITES_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    IF NVL(P_CTX.MENOR_VLOR1, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE1 IS NOT NULL THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF NVL(P_CTX.MENOR_VLOR1, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE1 IS NOT NULL');
      PRC_TRZ('ANTES   PRC_VALIDAR_FECHA_DESDE_MORA');
      PRC_VALIDAR_FECHA_DESDE_MORA(P_CTX.ENTRADA.P_FCHA_DSDE1, P_CTX.ENTRADA.P_FCHA_MRA, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_FECHA_DESDE_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;
    END IF;

    IF NVL(P_CTX.MENOR_VLOR2, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL THEN
      PRC_TRZ('[PRC_ORQ_CALCULAR_CAMBIO] rama IF NVL(P_CTX.MENOR_VLOR2, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL');
      PRC_TRZ('ANTES   PRC_VALIDAR_FECHA_DESDE_MORA');
      PRC_VALIDAR_FECHA_DESDE_MORA(P_CTX.ENTRADA.P_FCHA_DSDE2, P_CTX.ENTRADA.P_FCHA_MRA, P_RES);
      PRC_TRZ('DESPUES PRC_VALIDAR_FECHA_DESDE_MORA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_CALCULAR_CAMBIO;

  /* Persistencia de la liquidacion, solo si todo lo anterior fue OK. En modo cambiar borra
     primero valores pendientes, detalle y cabecera; en ambos modos inserta los periodos.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION (persistencia).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la persistencia (OUT) */
  PROCEDURE PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF P_CTX.MODO = C_MODO_CAMBIAR THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_LIQUIDACION] rama IF P_CTX.MODO = C_MODO_CAMBIAR');
      PRC_TRZ('ANTES   PRC_BORRAR_VALORES_LIQ_PENDIENTES');
      PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_BORRAR_VALORES_LIQ_PENDIENTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;

      PRC_TRZ('ANTES   PRC_BORRAR_DETALLE_CABECERA_CAMBIO');
      PRC_BORRAR_DETALLE_CABECERA_CAMBIO(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_BORRAR_DETALLE_CABECERA_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;
    END IF;

    PRC_TRZ('ANTES   PRC_INSERTAR_LIQUIDACION');
    PRC_INSERTAR_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_INSERTAR_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_PERSISTIR_LIQUIDACION;

  /* Con el contexto base cargado ejecuta la generacion: preparar datos, calcular y validar,
     persistir. Fija el modo del contexto en generar.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la generacion (OUT) */
  PROCEDURE PRC_ORQ_LIQUIDAR_GENERAR(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
  BEGIN
    P_CTX.MODO := C_MODO_GENERAR;

    PRC_TRZ('ANTES   PRC_ORQ_PREPARAR_LIQUIDACION');
    PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PREPARAR_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_LIQUIDAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_CALCULAR_GENERAR');
    PRC_ORQ_CALCULAR_GENERAR(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CALCULAR_GENERAR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_LIQUIDAR_GENERAR] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_LIQUIDACION');
    PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_LIQUIDAR_GENERAR;

  /* Con el contexto base cargado ejecuta el cambio de liquidacion: preparar datos, calcular y
     validar, persistir (borrar y reinsertar). Fija el modo del contexto en cambiar.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del cambio (OUT) */
  PROCEDURE PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    P_CTX.MODO := C_MODO_CAMBIAR;

    PRC_TRZ('ANTES   PRC_ORQ_PREPARAR_LIQUIDACION');
    PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PREPARAR_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_LIQUIDAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_CALCULAR_CAMBIO');
    PRC_ORQ_CALCULAR_CAMBIO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CALCULAR_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_LIQUIDAR_CAMBIO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_LIQUIDACION');
    PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_LIQUIDACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_LIQUIDAR_CAMBIO;

  /* Operacion 1. Carga base y, solo si el concepto es 01 o 02, genera la liquidacion con la rama
     de PR_ENVIA_LIQUIDACION; en el alta no se evalua SNA_DSCRPCION_ESTDO. Con otro concepto
     termina OK sin hacer nada.
     Reglas: RN-NEW-19
     Origen: POST-INSERT (VSN), PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_GENERAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_GENERAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA) THEN
      PRC_TRZ('[PRC_ORQ_GENERAR_LIQUIDACION] rama IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA)');
      PRC_TRZ('ANTES   PRC_ORQ_LIQUIDAR_GENERAR');
      PRC_ORQ_LIQUIDAR_GENERAR(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_LIQUIDAR_GENERAR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_GENERAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;
    END IF;

    PRC_TRZ('ANTES   PRC_CERRAR_RESULTADO');
    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CERRAR_RESULTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_GENERAR_LIQUIDACION;

  /* Operacion 2. Carga base y, solo si el concepto es 01 o 02 y el avisado difiere del previo,
     cambia la liquidacion: con aviso A usa la rama de PR_CAMBIA_LIQUIDACION; con otro estado
     genera con la rama de PR_ENVIA_LIQUIDACION (D-36). En otro caso termina OK sin hacer nada.
     Reglas: RN-NEW-18
     Origen: POST-UPDATE (VSN), PR_CAMBIA_LIQUIDACION, PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_CAMBIAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    -- P_VLOR_AVSDO es mensual y P_VLOR_AVSDO_PREVIO es total: se compara el total (mensual por los periodos del
    -- concepto), como el POST-UPDATE de VSN (RN-NEW-18). Sin fila del concepto se compara con un periodo (DA-45, D-37).
    PRC_TRZ('ANTES   PRC_CARGAR_VALORES_PREVIOS');
    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_VALORES_PREVIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;
    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA)
       AND NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) * NVL(P_CTX.SVE_PRDOS, 1) <> NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA) AND NVL(P_CTX.ENTRADA.P_VLOR_AVSDO,...');
      IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO THEN
        PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO');
        PRC_TRZ('ANTES   PRC_ORQ_LIQUIDAR_CAMBIO');
        PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ORQ_LIQUIDAR_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      ELSE
        PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama ELSE de IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO');
        PRC_TRZ('ANTES   PRC_ORQ_LIQUIDAR_GENERAR');
        PRC_ORQ_LIQUIDAR_GENERAR(P_CTX, P_RES);
        PRC_TRZ('DESPUES PRC_ORQ_LIQUIDAR_GENERAR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      END IF;
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_CAMBIAR_LIQUIDACION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;
    END IF;

    PRC_TRZ('ANTES   PRC_CERRAR_RESULTADO');
    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CERRAR_RESULTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CAMBIAR_LIQUIDACION;

  /* Operacion 3. Carga base y la fecha de pago (para el periodo) y borra en este orden: aumentos
     del concepto, valores de liquidacion pendientes, detalle y cabecera, concepto base de
     recuperacion. No lee la fila del concepto en VLRES_SNSTROS (DA-19). La condicion
     FU_BORRA_CONCEPTO_DEUDA = TRUE la evalua registro antes de invocar (DA-24).
     Reglas: RN-229-A
     Origen: KEY-DELREC (VSN), POST-DELETE (VSN), FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_BORRAR_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_FECHA_PAGO');
    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_BORRAR_AUMENTOS_CONCEPTO');
    PRC_BORRAR_AUMENTOS_CONCEPTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_BORRAR_AUMENTOS_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_BORRAR_VALORES_LIQ_PENDIENTES');
    PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_BORRAR_VALORES_LIQ_PENDIENTES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_BORRAR_DETALLE_CABECERA_CONCEPTO');
    PRC_BORRAR_DETALLE_CABECERA_CONCEPTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_BORRAR_DETALLE_CABECERA_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_BORRAR_VALOR_BASE');
    PRC_BORRAR_VALOR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_BORRAR_VALOR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_BORRAR_CONCEPTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CERRAR_RESULTADO');
    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CERRAR_RESULTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_BORRAR_CONCEPTO;

  /* Operacion 4. Carga base (sin concepto) y asegura el aumento 02 de cada 01. Registro la invoca
     antes de FU_ACTUALIZA_DEUDA y solo si VALIDAR_DVA devuelve N. VALIDA_CNCPTO_SIN no se
     invoca (DA-06).
     Reglas: RN-NEW-14
     Origen: KEY-COMMIT, VALIDAR_CUOTA.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_CUOTA(P_CTX IN OUT T_CONTEXTO,
                                  P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CUOTA] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ASEGURAR_AUMENTO_CUOTA');
    PRC_ASEGURAR_AUMENTO_CUOTA(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ASEGURAR_AUMENTO_CUOTA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CUOTA] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CERRAR_RESULTADO');
    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CERRAR_RESULTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_CUOTA;

  /* Operacion 6 (solo lectura). Carga base y valores del concepto registrado y ejecuta el
     rechazo de la edicion directa. No escribe.
     Reglas: ninguna (orquestacion; RN-094 y RN-NEW-06 viven en PRC_RECHAZAR_EDICION_CONCEPTO).
     Origen: validacion de edicion de concepto de la forma de registro.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES rechazo de la edicion o OK (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_EDICION(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_EDICION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_VALORES_PREVIOS');
    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_VALORES_PREVIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_EDICION] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_RECHAZAR_EDICION_CONCEPTO');
    PRC_RECHAZAR_EDICION_CONCEPTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_RECHAZAR_EDICION_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_EDICION;

  /* Orquesta la carga de los datos que necesita el aumento: datos de poliza, tipo de amparo,
     destino del inmueble y division de la direccion.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO (datos de PRC_VALIDA_MANUAL).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_CARGAR_DATOS_POLIZA');
    PRC_CARGAR_DATOS_POLIZA(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DATOS_POLIZA' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_DATOS_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_TIPO_AMPARO');
    PRC_CARGAR_TIPO_AMPARO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_TIPO_AMPARO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CARGAR_DATOS_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_DESTINO_DIVISION');
    PRC_CARGAR_DESTINO_DIVISION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_DESTINO_DIVISION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CARGAR_DATOS_AUMENTO;

  /* Solo con aviso A y sin mensaje de PRC_NOVEDADES: consulta la fecha de pago y corrige las
     liquidaciones por aumento. Un mensaje no nulo no corrige: la novedad ya fue rechazada.
     Reglas: RN-210-B
     Origen: PR_CAMBIO_SEGURO, PR_CORREGIR_LIQ_AUMENTOS.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la correccion (OUT) */
  PROCEDURE PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF P_CTX.MENSAJE_NOVEDAD IS NOT NULL
       OR NVL(P_CTX.AVS_DSCRPCION_ESTDO, C_NO) <> C_AVISO_CON_AUMENTO THEN
      PRC_TRZ('[PRC_ORQ_CORREGIR_LIQ_AUMENTO] rama IF P_CTX.MENSAJE_NOVEDAD IS NOT NULL OR NVL(P_CTX.AVS_DSCRPCION_ESTDO, C_NO) <> C_AVISO_CON_AUMENTO');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_FECHA_PAGO');
    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_FECHA_PAGO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CORREGIR_LIQ_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CORREGIR_LIQUIDACIONES');
    PRC_CORREGIR_LIQUIDACIONES(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CORREGIR_LIQUIDACIONES' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CORREGIR_LIQ_AUMENTO;

  /* Cambio de seguro por aumento. Valida todo lo posible antes de escribir: avisado no cero,
     fecha y novedad, periodo, datos del aumento, PRC_VALIDA_MANUAL y rechazo. Luego registra la
     novedad, audita el limite si el rechazo es no bloqueante y ENTRO = 0, y corrige
     liquidaciones cuando no hubo rechazo. No invoca PRC_RECHAZAR_EDICION_CONCEPTO (DA-19).
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del aumento (OUT) */
  PROCEDURE PRC_ORQ_APLICAR_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_TRZ('ANTES   PRC_VALIDAR_AVISADO_NO_CERO');
    PRC_VALIDAR_AVISADO_NO_CERO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_AVISADO_NO_CERO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_PREPARAR_NOVEDAD_AUMENTO');
    PRC_PREPARAR_NOVEDAD_AUMENTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_PREPARAR_NOVEDAD_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CONSULTAR_PERIODO_SEGURO');
    PRC_CONSULTAR_PERIODO_SEGURO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CONSULTAR_PERIODO_SEGURO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_DATOS_AUMENTO');
    PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_DATOS_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_VALIDAR_AUMENTO_OPERACION');
    PRC_VALIDAR_AUMENTO_OPERACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_AUMENTO_OPERACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_EVALUAR_RECHAZO_AUMENTO');
    PRC_EVALUAR_RECHAZO_AUMENTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_EVALUAR_RECHAZO_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_REGISTRAR_NOVEDAD_AUMENTO');
    PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_REGISTRAR_NOVEDAD_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    IF NVL(P_CTX.RCH_NO_BLOQUEANTE, FALSE) AND NVL(P_CTX.ENTRO, 0) = 0 THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF NVL(P_CTX.RCH_NO_BLOQUEANTE, FALSE) AND NVL(P_CTX.ENTRO, 0) = 0');
      PRC_TRZ('ANTES   PRC_AUDITAR_LIMITE_NOVEDAD');
      PRC_AUDITAR_LIMITE_NOVEDAD(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_AUDITAR_LIMITE_NOVEDAD' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        RETURN;
      END IF;
    END IF;

    IF P_CTX.RCH_CDGO IS NULL THEN
      PRC_TRZ('[PRC_ORQ_APLICAR_AUMENTO] rama IF P_CTX.RCH_CDGO IS NULL');
      PRC_TRZ('ANTES   PRC_ORQ_CORREGIR_LIQ_AUMENTO');
      PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_CORREGIR_LIQ_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    END IF;
  END PRC_ORQ_APLICAR_AUMENTO;

  /* Fase sin escritura propia de la operacion 5: carga base, valores previos y asegurado vigente;
     valida recuperacion en cero; evalua precondiciones, avisado contra asegurado y calcula los
     totales del avisado.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO (validaciones previas).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la validacion (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_TRZ('ANTES   PRC_ORQ_CARGAR_BASE');
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_CARGAR_BASE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_VALORES_PREVIOS');
    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_VALORES_PREVIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CARGAR_ASEGURADO_VIGENTE');
    PRC_CARGAR_ASEGURADO_VIGENTE(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_ASEGURADO_VIGENTE' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_VALIDAR_RECUPERACION_CERO');
    PRC_VALIDAR_RECUPERACION_CERO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_VALIDAR_RECUPERACION_CERO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_EVALUAR_PRECONDICIONES_CAMBIO');
    PRC_EVALUAR_PRECONDICIONES_CAMBIO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_EVALUAR_PRECONDICIONES_CAMBIO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_EVALUAR_AVISADO_VS_ASEGURADO');
    PRC_EVALUAR_AVISADO_VS_ASEGURADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_EVALUAR_AVISADO_VS_ASEGURADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_VALIDAR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_TOTALES_AVISADO');
    PRC_CALCULAR_TOTALES_AVISADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_TOTALES_AVISADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_VALIDAR_CAMBIO_SEGURO;

  /* Fase de persistencia de la operacion 5: ejecuta el aumento al seguro si hace falta, aplica
     la igualacion solo si termino sin error (DA-05), calcula los valores finales y los guarda
     junto con los acumulados.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO y persistencia de valores de la forma.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la persistencia (OUT) */
  PROCEDURE PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                            P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF NVL(P_CTX.EJECUTA_CAMBIO_SEGURO, FALSE) THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CAMBIO_SEGURO] rama IF NVL(P_CTX.EJECUTA_CAMBIO_SEGURO, FALSE)');
      PRC_TRZ('ANTES   PRC_ORQ_APLICAR_AUMENTO');
      PRC_ORQ_APLICAR_AUMENTO(P_CTX, P_RES);
      PRC_TRZ('DESPUES PRC_ORQ_APLICAR_AUMENTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        PRC_TRZ('[PRC_ORQ_PERSISTIR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
        P_CTX.CAMBIO_SEGURO_FALLIDO := TRUE;
        RETURN;
      END IF;
    END IF;

    PRC_TRZ('ANTES   PRC_APLICAR_IGUALACION');
    PRC_APLICAR_IGUALACION(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_APLICAR_IGUALACION' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CALCULAR_VALORES_PERSISTIR');
    PRC_CALCULAR_VALORES_PERSISTIR(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CALCULAR_VALORES_PERSISTIR' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ACTUALIZAR_VALORES_CONCEPTO');
    PRC_ACTUALIZAR_VALORES_CONCEPTO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ACTUALIZAR_VALORES_CONCEPTO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_PERSISTIR_CAMBIO_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ACTUALIZAR_ACUMULADOS');
    PRC_ACTUALIZAR_ACUMULADOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ACTUALIZAR_ACUMULADOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_PERSISTIR_CAMBIO_SEGURO;

  /* Operacion 5. Si las precondiciones (P_GENERA = N y avisado distinto del previo) no se cumplen
     termina OK sin hacer nada. En otro caso ejecuta la fase de validacion y despues la de
     persistencia.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO, PR_CORREGIR_LIQ_AUMENTOS.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_CAMBIAR_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                   P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF NVL(P_CTX.ENTRADA.P_GENERA, C_NO) <> C_NO THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_SEGURO] rama IF NVL(P_CTX.ENTRADA.P_GENERA, C_NO) <> C_NO');
      RETURN;
    END IF;
    -- El avisado total (mensual por los periodos del concepto) se compara con el total previo, como el
    -- WHEN-VALIDATE-ITEM de DRV_VLOR_AVSDO (RN-NEW-02). Sin fila del concepto se compara con un periodo (DA-45, D-37).
    PRC_TRZ('ANTES   PRC_CARGAR_VALORES_PREVIOS');
    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CARGAR_VALORES_PREVIOS' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;
    IF NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) * NVL(P_CTX.SVE_PRDOS, 1) = NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_SEGURO] rama IF NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) * NVL(P_CTX.SVE_PRDOS, 1) = NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CAMBIO_SEGURO');
    PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CAMBIO_SEGURO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_ORQ_PERSISTIR_CAMBIO_SEGURO');
    PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_ORQ_PERSISTIR_CAMBIO_SEGURO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      PRC_TRZ('[PRC_ORQ_CAMBIAR_SEGURO] rama IF FUN_ES_ERROR(P_RES.CODIGO)');
      RETURN;
    END IF;

    PRC_TRZ('ANTES   PRC_CERRAR_RESULTADO');
    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
    PRC_TRZ('DESPUES PRC_CERRAR_RESULTADO' || ' codigo=' || P_RES.CODIGO || ' regla=' || P_RES.REGLA);
  END PRC_ORQ_CAMBIAR_SEGURO;

  /* ======================================================================
     SECCION 7: API publica
     ====================================================================== */

  /* Genera la liquidacion de un concepto 01 o 02. Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_GENERAR_LIQUIDACION y sus llamados).
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_ENTRADA datos de la solicitud, el concepto y los periodos a liquidar
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_GENERAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_GENERAR_LIQUIDACION solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    BEGIN
      PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_GENERAR_LIQUIDACION, V_CTX);
      PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
      PRC_TRZ('ANTES   PRC_ORQ_GENERAR_LIQUIDACION');
      PRC_ORQ_GENERAR_LIQUIDACION(V_CTX, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_ORQ_GENERAR_LIQUIDACION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_GENERAR_LIQUIDACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_TRZ('ANTES   PRC_FINALIZAR_TRANSACCION');
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_FINALIZAR_TRANSACCION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_GENERAR_LIQUIDACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_GENERAR_LIQUIDACION;

  /* Cambia la liquidacion al cambiar el valor avisado. Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_CAMBIAR_LIQUIDACION y sus llamados).
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_ENTRADA datos de la solicitud, el concepto, el avisado nuevo y el previo
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_CAMBIAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_CAMBIAR_LIQUIDACION solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    BEGIN
      PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_CAMBIAR_LIQUIDACION, V_CTX);
      PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
      PRC_TRZ('ANTES   PRC_ORQ_CAMBIAR_LIQUIDACION');
      PRC_ORQ_CAMBIAR_LIQUIDACION(V_CTX, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_ORQ_CAMBIAR_LIQUIDACION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CAMBIAR_LIQUIDACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_TRZ('ANTES   PRC_FINALIZAR_TRANSACCION');
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_FINALIZAR_TRANSACCION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CAMBIAR_LIQUIDACION] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_CAMBIAR_LIQUIDACION;

  /* Borra aumentos y liquidaciones de un concepto. No lee la fila del concepto en VLRES_SNSTROS
     porque registro la invoca despues de borrarla (DA-19). Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_BORRAR_CONCEPTO y sus llamados).
     Origen: FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR.
     @param P_ENTRADA datos de la solicitud, el amparo y el concepto a borrar
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_BORRAR_LIQUIDACION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_BORRAR_LIQUIDACION_CONCEPTO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    BEGIN
      PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_BORRAR_LIQUIDACION, V_CTX);
      PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
      PRC_TRZ('ANTES   PRC_ORQ_BORRAR_CONCEPTO');
      PRC_ORQ_BORRAR_CONCEPTO(V_CTX, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_ORQ_BORRAR_CONCEPTO');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_BORRAR_LIQUIDACION_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_TRZ('ANTES   PRC_FINALIZAR_TRANSACCION');
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_FINALIZAR_TRANSACCION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_BORRAR_LIQUIDACION_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_BORRAR_LIQUIDACION_CONCEPTO;

  /* Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora.
     Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_VALIDAR_CUOTA y sus llamados).
     Origen: VALIDAR_CUOTA.
     @param P_ENTRADA datos de la solicitud, siniestro, ramo y fecha de mora
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_VALIDAR_CUOTA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_VALIDAR_CUOTA solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    BEGIN
      PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_VALIDAR_CUOTA, V_CTX);
      PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
      PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_CUOTA');
      PRC_ORQ_VALIDAR_CUOTA(V_CTX, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_CUOTA');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_CUOTA] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_TRZ('ANTES   PRC_FINALIZAR_TRANSACCION');
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_FINALIZAR_TRANSACCION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_VALIDAR_CUOTA] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_VALIDAR_CUOTA;

  /* Cambio de seguro por aumento del valor asegurado. Devuelve exito o error (DA-05) y no aplica
     el rechazo de edicion de concepto registrado (DA-19). Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_CAMBIAR_SEGURO y sus llamados).
     Origen: PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS.
     @param P_ENTRADA datos de la solicitud, el concepto, el avisado nuevo y el previo
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_CAMBIAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_CAMBIAR_SEGURO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' confirmar=' || CASE WHEN P_CONFIRMAR THEN 'S' ELSE 'N' END || 'usuario=' || P_ENTRADA.P_USUARIO);
    BEGIN
      PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_CAMBIAR_SEGURO, V_CTX);
      PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
      PRC_TRZ('ANTES   PRC_ORQ_CAMBIAR_SEGURO');
      PRC_ORQ_CAMBIAR_SEGURO(V_CTX, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_ORQ_CAMBIAR_SEGURO');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CAMBIAR_SEGURO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_TRZ('ANTES   PRC_FINALIZAR_TRANSACCION');
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
      PRC_TRZ('DESPUES PRC_FINALIZAR_TRANSACCION');
    EXCEPTION
      WHEN OTHERS THEN
        PRC_TRZ('[PRC_CAMBIAR_SEGURO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_CAMBIAR_SEGURO;

  /* Solo lectura, sin COMMIT ni ROLLBACK (DA-19). Devuelve el rechazo de edicion de un concepto
     ya registrado o OK. Nunca propaga excepciones.
     Reglas: ninguna propia (RN-094 y RN-NEW-06 viven en PRC_ORQ_VALIDAR_EDICION y sus llamados).
     Origen: validacion de edicion de concepto de la forma de registro.
     @param P_ENTRADA datos de la solicitud, el concepto y el valor avisado nuevo
     @param P_RESULTADO rechazo de RN-094 o RN-NEW-06, o OK (OUT) */
  PROCEDURE PRC_VALIDAR_EDICION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_TRZ('=== INICIO PRC_VALIDAR_EDICION_CONCEPTO solicitud=' || P_ENTRADA.P_NMRO_SLCTUD || ' mora=' || TO_CHAR(P_ENTRADA.P_FCHA_MRA, 'YYYY-MM-DD') || ' siniestro=' || P_ENTRADA.P_NMRO_SNSTRO || ' ramo=' || P_ENTRADA.P_RAM_CDGO || ' amparo=' || P_ENTRADA.P_CDGO_AMPRO || ' concepto=' || P_ENTRADA.P_CNCPTO_VLOR || ' ' || 'usuario=' || P_ENTRADA.P_USUARIO);
    PRC_TRZ('ANTES   PRC_INICIAR_CONTEXTO');
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_VALIDAR_EDICION, V_CTX);
    PRC_TRZ('DESPUES PRC_INICIAR_CONTEXTO');
    PRC_TRZ('ANTES   PRC_ORQ_VALIDAR_EDICION');
    PRC_ORQ_VALIDAR_EDICION(V_CTX, P_RESULTADO);
    PRC_TRZ('DESPUES PRC_ORQ_VALIDAR_EDICION');
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRZ('[PRC_VALIDAR_EDICION_CONCEPTO] rama EXCEPTION WHEN OTHERS' || ' sqlerrm=' || SUBSTR(SQLERRM, 1, 220));
      V_SQLCODE := SQLCODE;
      V_SQLERRM := SQLERRM;
      PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
  END PRC_VALIDAR_EDICION_CONCEPTO;
END PKG_LQDCN_SNSTROS;
/
