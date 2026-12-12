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
    AVS_DSCRPCION_ESTDO       VARCHAR2(1),
    AVS_VLOR_AVSDO            NUMBER,
    AVS_VLOR_CNSTTDO          NUMBER,

    -- Concepto del producto (PRC_CARGAR_TIPO_CONCEPTO)
    CNC_TPO_VLOR              VARCHAR2(1),
    CNC_DSCRPCION             VARCHAR2(200),
    CNC_VLOR_BSE              VARCHAR2(2),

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
    RCH_DSCRPCION             VARCHAR2(200),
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
      RETURN;
    END IF;

    V_INDICE := P_CTX.NOTIFICACIONES.FIRST;
    P_RES.CODIGO    := P_CTX.NOTIFICACIONES(V_INDICE).CODIGO;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_RES.CODIGO);
    P_RES.REGLA     := P_CTX.NOTIFICACIONES(V_INDICE).REGLA;

    WHILE V_INDICE IS NOT NULL LOOP
      IF V_MENSAJES IS NOT NULL THEN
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
    PRC_LOG('SQLCODE ' || P_SQLCODE || ' ' || P_SQLERRM);
    IF P_SQLCODE = C_ORA_CONEXION THEN
      PRC_SET_ERROR(C_ERR_CONEXION, C_MSG_CONEXION, NULL, P_RES);
    ELSIF P_SQLCODE BETWEEN C_ORA_TRIGGER_DESDE AND C_ORA_TRIGGER_BRRDO
       OR P_SQLCODE IN (C_ORA_TRIGGER_AUT_DVA, C_ORA_TRIGGER_AUT_ESTDO) THEN
      PRC_SET_ERROR(C_ERR_TRIGGER_BD, C_MSG_TRIGGER_BD, NULL, P_RES);
    ELSE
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
      RETURN;
    END IF;
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      ROLLBACK;
    ELSE
      COMMIT;
    END IF;
  END PRC_FINALIZAR_TRANSACCION;
