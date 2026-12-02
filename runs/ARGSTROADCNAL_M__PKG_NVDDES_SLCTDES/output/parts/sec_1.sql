  /* ---------------------------------------------------------------------------
     SECCION 1: tipo de contexto, excepciones y utilidades de resultado y log
     --------------------------------------------------------------------------- */

  -- Excepcion de conexion perdida con Tronador (ORA-03114)
  NO_CONEXION EXCEPTION;
  PRAGMA EXCEPTION_INIT(NO_CONEXION, -3114);

  -- Lista indexada de numeros (subcodigos de resultado, arrendatarios)
  TYPE T_TAB_NUMEROS IS TABLE OF NUMBER INDEX BY PLS_INTEGER;

  -- Subcodigo de resultado de estudio de un arrendatario, con su observacion
  TYPE T_SUBCODIGO_ARR IS RECORD (
    ARRENDATARIO  NUMBER,
    SUBCODIGO     NUMBER,
    OBSERVACION   VARCHAR2(500),
    ES_PERMITIDO  VARCHAR2(1)
  );

  TYPE T_TAB_SUBCODIGOS_ARR IS TABLE OF T_SUBCODIGO_ARR INDEX BY PLS_INTEGER;

  /* Contexto de trabajo de una novedad: datos cargados de la solicitud, variables de calculo,
     decisiones y datos de persistencia. Se pasa entre las secciones 2 a 6. */
  TYPE T_CONTEXTO IS RECORD (
    -- Solicitud cargada (PRC_CARGAR_SOLICITUD)
    SOLICITUD              NUMBER,
    TIPO_SOLICITUD         VARCHAR2(3),
    POLIZA_ACTUAL          NUMBER,
    CANON_ACTUAL           NUMBER,
    CUOTA_ACTUAL           NUMBER,
    ESTUDIO_ACUMULADO      NUMBER,
    DESCUENTO_ACUMULADO    NUMBER,
    FECHA_INGRESO          DATE,
    LMI                    NUMBER,
    DEUDA_ACTUAL           VARCHAR2(4000),
    PAGADO                 NUMBER,
    ANALISTA_ACTUAL        VARCHAR2(30),
    UAR_ACTUAL             VARCHAR2(1),
    -- Variables de trabajo de la novedad
    TIPO_CONCEPTO          VARCHAR2(3),
    ESTUDIO_NOVEDAD        NUMBER,
    DESCUENTO              NUMBER,
    LIQUIDACION            NUMBER,
    CANON_REFERENCIA       NUMBER,
    CUOTA_REFERENCIA       NUMBER,
    CANON_NUEVO            NUMBER,
    CUOTA_NUEVA            NUMBER,
    POLIZA_EFECTIVA        NUMBER,
    HAY_COBRO              BOOLEAN,
    -- Poliza actual y destino
    ESTADO_POLIZA          VARCHAR2(1),
    FACTURA_MENSUAL        VARCHAR2(1),
    TOMADOR_POLIZA         VARCHAR2(30),
    TIPO_POLIZA            VARCHAR2(1),
    DESTINO_ESTADO         VARCHAR2(1),
    DESTINO_TOMADOR        VARCHAR2(30),
    DESTINO_FACTURA_MENSUAL VARCHAR2(1),
    -- Resultado de estudio vigente
    FECHA_RESULTADO        DATE,
    TIPO_RESULTADO         VARCHAR2(2),
    -- Incremento
    PORC_INCREMENTO        NUMBER,
    SUPERA_INCREMENTO      BOOLEAN,
    -- Calculo del estudio
    BASE_ESTUDIO           NUMBER,
    ESTUDIO_OMITIDO        BOOLEAN,
    INDICADOR_TARIFA       VARCHAR2(1),
    VALOR_TARIFA           NUMBER,
    IVA_ESTUDIO            NUMBER,
    ESTUDIO_TOTAL          NUMBER,
    -- Direccion estandarizada (TS)
    DIRECCION_ESTANDAR     VARCHAR2(200),
    DIRECCION_VALIDA       BOOLEAN,
    -- Analista y campos de la solicitud a persistir
    ANALISTA_NUEVO         VARCHAR2(30),
    VLOR_FCTRA_NUEVO       NUMBER,
    DEUDA_NUEVA            VARCHAR2(4000),
    UAR_NUEVO              VARCHAR2(1),
    USRIO_DESC_NUEVO       VARCHAR2(30),
    -- Arrendatario principal y recibo
    ARR_IDENTIFICACION     VARCHAR2(30),
    ARR_TIPO_IDENTIFICACION VARCHAR2(3),
    ARR_DIVPOL             NUMBER,
    TEXTO_PAGO             VARCHAR2(200),
    CODIGO_COBRO           VARCHAR2(2),
    REFERENCIA_PAGO        VARCHAR2(30),
    IVA_RECIBO             NUMBER,
    VALOR_BASE_RECIBO      NUMBER,
    VALOR_IVA_RECIBO       NUMBER,
    SECUENCIA_RECIBO       VARCHAR2(30),
    NUMERO_RECIBO          NUMBER,
    NUMERO_LIQUIDACION     NUMBER,
    UMBRAL_NOTA_CREDITO    NUMBER,
    -- Decision de resultado y aplazamiento
    CODIGO_DECISION        PLS_INTEGER,
    ESTADO_DECISION        VARCHAR2(10),
    TIPO_RESULTADO_NUEVO   VARCHAR2(2),
    COPIAR_RESULTADO       BOOLEAN,
    SUBCODIGOS_NUEVOS      T_TAB_NUMEROS,
    SUBCODIGOS_PREVIOS     T_TAB_SUBCODIGOS_ARR,
    -- Consulta de inmobiliaria
    NOMBRE_INMOBILIARIA    VARCHAR2(500)
  );

  -- Correlacion de la operacion en curso, usada por PRC_SET_ERROR para la traza
  G_CORRELACION_ID VARCHAR2(60);

  /*
   * RN-NEW-69
   * Deriva la categoria del resultado a partir del codigo. 1024 y 1031 son exitos (OK).
   * Origen: requerimiento 9.4 / 12 (mapeo categoria a HTTP)
   * @param P_CODIGO codigo de resultado del catalogo
   * @return categoria: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA o INTERNO
   */
  FUNCTION FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE
      WHEN P_CODIGO IN (C_OK, C_APLZ_TRASLADO_EJECUTADO, C_OK_TRASLADO_CONSERVA) THEN 'OK'
      WHEN P_CODIGO IN (C_ERR_SOLICITUD_NO_EXISTE, C_ERR_POLIZA_CONSULTA_NO_EXISTE,
                        C_ERR_SIN_INMOBILIARIA) THEN 'NO_ENCONTRADO'
      WHEN P_CODIGO IN (C_NTF_POLIZA_INMOBILIARIA, C_NTF_POLIZA_BROKER) THEN 'NOTIFICACION'
      WHEN P_CODIGO IN (C_ERR_PUNTO_ATENCION_NULO, C_ERR_AC_CAMBIO_POLIZA, C_ERR_CANON_OBLIGATORIO,
                        C_ERR_POLIZA_DESTINO, C_ERR_LIQUIDACION_NEGATIVA, C_ERR_PARAMETRO_INVALIDO,
                        C_ERR_DIRECCION_FORMATO, C_ERR_DIVPOL_INVALIDO,
                        C_ERR_POLIZA_NO_COLECTIVA) THEN 'VALIDACION'
      WHEN P_CODIGO IN (C_ERR_POLIZA_NO_VIGENTE, C_ERR_POLIZA_DESTINO_NO_VIGENTE, C_ERR_SIN_ARRENDATARIOS,
                        C_ERR_SIN_TARIFA_ESTUDIO, C_ERR_SIN_RESULTADO_PREVIO, C_ERR_TS_NO_APROBADA,
                        C_ERR_RADICACION_VENCIDA, C_ERR_MAX_TRASLADOS, C_APLZ_INCREMENTO_20,
                        C_APLZ_LMI, C_APLZ_INCREMENTO_LMI, C_ERR_AC_NO_APROBADA,
                        C_ERR_SOLICITUD_ASEGURADA) THEN 'CONFLICTO'
      WHEN P_CODIGO = C_ERR_TRONADOR_NO_DISPONIBLE THEN 'DEPENDENCIA'
      ELSE 'INTERNO'
    END;
  END FUN_CATEGORIA;

  /*
   * Devuelve el mensaje saneado del codigo de resultado, sin detalle tecnico.
   * El texto del codigo 1018 se ajusta a la novedad (ampliacion de canon o traslado).
   * Origen: requerimiento 9.4 (catalogo de mensajes al consumidor)
   * @param P_CODIGO codigo de resultado del catalogo
   * @param P_TIPO_NOVEDAD tipo de novedad (AC o TS); puede ser NULL
   * @return mensaje para el consumidor
   */
  FUNCTION FUN_MENSAJE_CODIGO(P_CODIGO IN PLS_INTEGER, P_TIPO_NOVEDAD IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE
      WHEN P_CODIGO = C_OK THEN 'Operacion exitosa.'
      WHEN P_CODIGO = C_ERR_SOLICITUD_NO_EXISTE THEN 'La solicitud no existe.'
      WHEN P_CODIGO = C_ERR_PUNTO_ATENCION_NULO THEN 'Debe indicar el punto de atencion.'
      WHEN P_CODIGO = C_ERR_POLIZA_NO_VIGENTE THEN 'No es posible modificar la solicitud: la poliza no se encuentra vigente.'
      WHEN P_CODIGO = C_ERR_AC_CAMBIO_POLIZA THEN 'La ampliacion de canon no permite cambiar la poliza de la solicitud.'
      WHEN P_CODIGO = C_ERR_CANON_OBLIGATORIO THEN 'Debe indicar un canon valido mayor a cero.'
      WHEN P_CODIGO = C_ERR_POLIZA_DESTINO THEN 'La poliza destino es obligatoria y debe existir.'
      WHEN P_CODIGO = C_ERR_POLIZA_DESTINO_NO_VIGENTE THEN 'La poliza destino no se encuentra vigente.'
      WHEN P_CODIGO = C_ERR_LIQUIDACION_NEGATIVA THEN 'La solicitud no tiene una liquidacion valida para generar esta novedad.'
      WHEN P_CODIGO = C_ERR_SIN_ARRENDATARIOS THEN 'La solicitud no tiene arrendatarios vigentes para generar el resultado.'
      WHEN P_CODIGO = C_ERR_SIN_TARIFA_ESTUDIO THEN 'No existe tarifa de estudio para el valor indicado.'
      WHEN P_CODIGO = C_ERR_PARAMETRO_INVALIDO THEN 'Alguno de los parametros enviados no es valido.'
      WHEN P_CODIGO = C_ERR_SIN_RESULTADO_PREVIO THEN 'La solicitud no tiene un resultado de estudio previo.'
      WHEN P_CODIGO = C_ERR_DIRECCION_FORMATO THEN 'La direccion no tiene un formato valido.'
      WHEN P_CODIGO = C_ERR_DIVPOL_INVALIDO THEN 'La ciudad indicada no es valida.'
      WHEN P_CODIGO = C_ERR_TS_NO_APROBADA THEN 'El traslado no es posible: la solicitud no tiene un estudio aprobado o aplazado permitido.'
      WHEN P_CODIGO = C_ERR_RADICACION_VENCIDA THEN
        CASE P_TIPO_NOVEDAD
          WHEN C_NOVEDAD_AC THEN 'La ampliacion de canon no es posible: la solicitud supera el plazo maximo desde su radicacion.'
          WHEN C_NOVEDAD_TS THEN 'El traslado no es posible: la solicitud supera el plazo maximo desde su radicacion.'
          ELSE 'La novedad no es posible: la solicitud supera el plazo maximo desde su radicacion.'
        END
      WHEN P_CODIGO = C_ERR_MAX_TRASLADOS THEN 'La solicitud alcanzo el numero maximo de traslados permitidos.'
      WHEN P_CODIGO = C_APLZ_INCREMENTO_20 THEN 'La novedad queda aplazada: el incremento supera el porcentaje maximo permitido.'
      WHEN P_CODIGO = C_APLZ_LMI THEN 'La novedad queda aplazada: pendiente de aceptacion del limite de indemnizacion por parte de la inmobiliaria.'
      WHEN P_CODIGO = C_NTF_POLIZA_INMOBILIARIA THEN 'La poliza de origen requiere notificacion a la inmobiliaria.'
      WHEN P_CODIGO = C_NTF_POLIZA_BROKER THEN 'La poliza de origen requiere notificacion al broker.'
      WHEN P_CODIGO = C_APLZ_TRASLADO_EJECUTADO THEN 'El traslado fue ejecutado y el resultado del estudio queda aplazado.'
      WHEN P_CODIGO = C_APLZ_INCREMENTO_LMI THEN 'La novedad queda aplazada: el incremento supera el maximo y esta pendiente el limite de indemnizacion.'
      WHEN P_CODIGO = C_ERR_AC_NO_APROBADA THEN 'La ampliacion de canon no es posible: el estudio previo no esta aprobado.'
      WHEN P_CODIGO = C_ERR_SOLICITUD_ASEGURADA THEN 'La solicitud ya se encuentra asegurada y no admite la novedad.'
      WHEN P_CODIGO = C_ERR_POLIZA_CONSULTA_NO_EXISTE THEN 'La poliza consultada no existe.'
      WHEN P_CODIGO = C_ERR_SIN_INMOBILIARIA THEN 'No se encontro la inmobiliaria de la poliza.'
      WHEN P_CODIGO = C_ERR_POLIZA_NO_COLECTIVA THEN 'La poliza consultada no es colectiva.'
      WHEN P_CODIGO = C_OK_TRASLADO_CONSERVA THEN 'El traslado fue ejecutado y se conserva el resultado del estudio vigente.'
      WHEN P_CODIGO = C_ERR_TRONADOR_NO_DISPONIBLE THEN 'En este momento no hay conexion con Tronador. Intente mas tarde.'
      WHEN P_CODIGO = C_ERR_RECIBO_INCONSISTENTE THEN 'No fue posible generar la liquidacion. Contacte al administrador.'
      ELSE 'Error interno. Contacte al administrador.'
    END;
  END FUN_MENSAJE_CODIGO;

  /*
   * RN-NEW-58
   * Registra la traza tecnica con DBMS_APPLICATION_INFO.SET_CLIENT_INFO (correlacion, etapa, detalle).
   * No incluye PII, no expone SQLERRM al consumidor y nunca lanza excepcion.
   * Origen: KEY-COMMIT (fmt:L361-L829)
   * @param P_CORRELACION_ID identificador de correlacion de la operacion
   * @param P_ETAPA regla o etapa que registra la traza
   * @param P_DETALLE detalle tecnico interno
   */
  PROCEDURE PRC_LOG(P_CORRELACION_ID IN VARCHAR2, P_ETAPA IN VARCHAR2, P_DETALLE IN VARCHAR2) IS
  BEGIN
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(
      SUBSTR(P_CORRELACION_ID || '|' || P_ETAPA || '|' || P_DETALLE, 1, 64));
  EXCEPTION
    WHEN OTHERS THEN
      NULL; -- la trazabilidad nunca debe interrumpir el flujo
  END PRC_LOG;

  /*
   * RN-NEW-68
   * Llena T_RESULTADO como exito conservando los campos de liquidacion ya calculados.
   * Origen: requerimiento 2 (estructura de salida)
   * @param P_RES resultado a llenar
   * @param P_CODIGO codigo de resultado (0, 1024 o 1031)
   * @param P_ESTADO estado del resultado (OK, APROBADO o APLAZADO)
   * @param P_REGLA regla que origina el resultado
   */
  PROCEDURE PRC_SET_OK(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER,
                       P_ESTADO IN VARCHAR2, P_REGLA IN VARCHAR2) IS
  BEGIN
    P_RES.CODIGO    := P_CODIGO;
    P_RES.ESTADO    := P_ESTADO;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_CODIGO);
    P_RES.MENSAJE   := FUN_MENSAJE_CODIGO(P_CODIGO, NULL);
    P_RES.REGLA     := P_REGLA;
  END PRC_SET_OK;

  /*
   * RN-NEW-68, RN-NEW-58
   * Llena T_RESULTADO con un rechazo, aplazamiento o notificacion. El estado es APLAZADO para
   * 1020/1021/1025 y ERROR en los demas casos; los campos de liquidacion quedan en NULL.
   * Origen: requerimiento 2 y KEY-COMMIT (fmt:L361-L829)
   * @param P_RES resultado a llenar
   * @param P_CODIGO codigo de resultado distinto de OK
   * @param P_REGLA regla que origina el resultado
   * @param P_TIPO_NOVEDAD tipo de novedad para ajustar el mensaje
   */
  PROCEDURE PRC_SET_ERROR(P_RES IN OUT T_RESULTADO, P_CODIGO IN PLS_INTEGER,
                          P_REGLA IN VARCHAR2, P_TIPO_NOVEDAD IN VARCHAR2) IS
  BEGIN
    P_RES.CODIGO    := P_CODIGO;
    P_RES.ESTADO    := CASE WHEN P_CODIGO IN (C_APLZ_INCREMENTO_20, C_APLZ_LMI, C_APLZ_INCREMENTO_LMI)
                            THEN 'APLAZADO' ELSE 'ERROR' END;
    P_RES.CATEGORIA := FUN_CATEGORIA(P_CODIGO);
    P_RES.MENSAJE   := FUN_MENSAJE_CODIGO(P_CODIGO, P_TIPO_NOVEDAD);
    P_RES.REGLA     := P_REGLA;
    P_RES.NUMERO_LIQUIDACION := NULL;
    P_RES.NUMERO_RECIBO      := NULL;
    P_RES.VALOR_LIQUIDACION  := NULL;
    P_RES.VALOR_ESTUDIO      := NULL;
    P_RES.VALOR_DESCUENTO    := NULL;
    P_RES.TIPO_CONCEPTO      := NULL;
    PRC_LOG(G_CORRELACION_ID, P_REGLA, 'codigo=' || TO_CHAR(P_CODIGO));
  END PRC_SET_ERROR;
