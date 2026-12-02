  /* ---------------------------------------------------------------------------
     SECCION 7: API publica
     --------------------------------------------------------------------------- */

  /*
   * RN-NEW-65, RN-NEW-59
   * API publica de ampliacion de canon: fuerza TIPO_NOVEDAD = AC y delega en el orquestador blindado.
   * Nunca propaga excepciones: ante cualquier error inesperado hace ROLLBACK y devuelve 9999.
   * Origen: requerimiento 2 (req:requerimiento.md:L64)
   * @param P_ENTRADA datos de la novedad
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_AMPLIACION_CANON(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  ) IS
  BEGIN
    G_CORRELACION_ID := P_ENTRADA.CORRELACION_ID;
    PRC_EJECUTAR_BLINDADO(P_ENTRADA, C_NOVEDAD_AC, P_RESULTADO);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-59', SQLERRM);
      PRC_SET_ERROR(P_RESULTADO, C_ERR_INTERNO, 'RN-NEW-59', C_NOVEDAD_AC);
  END PRC_AMPLIACION_CANON;

  /*
   * RN-NEW-66, RN-NEW-59
   * API publica de traslado de poliza: fuerza TIPO_NOVEDAD = TS y delega en el orquestador blindado.
   * Nunca propaga excepciones: ante cualquier error inesperado hace ROLLBACK y devuelve 9999.
   * Origen: requerimiento 2 (req:requerimiento.md:L65)
   * @param P_ENTRADA datos de la novedad
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_TRASLADO(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  ) IS
  BEGIN
    G_CORRELACION_ID := P_ENTRADA.CORRELACION_ID;
    PRC_EJECUTAR_BLINDADO(P_ENTRADA, C_NOVEDAD_TS, P_RESULTADO);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-59', SQLERRM);
      PRC_SET_ERROR(P_RESULTADO, C_ERR_INTERNO, 'RN-NEW-59', C_NOVEDAD_TS);
  END PRC_TRASLADO;

  /*
   * RN-NEW-67, RN-NEW-70, RN-NEW-08, RN-NEW-69, RN-NEW-59
   * API publica para REST: enruta a AC o TS segun TIPO_NOVEDAD (otro valor o nulo => 1012) y
   * desarma T_RESULTADO en parametros escalares OUT (contrato JSON de salida). El consumidor
   * debe enrutar por P_CATEGORIA. Nunca propaga excepciones: ante error inesperado hace ROLLBACK y devuelve 9999.
   * Origen: requerimiento 2 y 12 (req:requerimiento.md:L66, L1245)
   * @param P_ENTRADA datos de la novedad
   * @param P_CODIGO codigo de resultado
   * @param P_ESTADO estado del resultado
   * @param P_CATEGORIA categoria del resultado
   * @param P_MENSAJE mensaje saneado para el consumidor
   * @param P_REGLA regla que origina el resultado
   * @param P_NUMERO_LIQUIDACION numero de liquidacion generada
   * @param P_NUMERO_RECIBO numero de recibo generado
   * @param P_VALOR_LIQUIDACION valor de la liquidacion
   * @param P_VALOR_ESTUDIO valor del estudio
   * @param P_VALOR_DESCUENTO valor del descuento aplicado
   * @param P_TIPO_CONCEPTO tipo de concepto aplicado
   */
  PROCEDURE PRC_EJECUTAR_NOVEDAD(
    P_ENTRADA            IN  T_ENTRADA,
    P_CODIGO             OUT PLS_INTEGER,
    P_ESTADO             OUT VARCHAR2,
    P_CATEGORIA          OUT VARCHAR2,
    P_MENSAJE            OUT VARCHAR2,
    P_REGLA              OUT VARCHAR2,
    P_NUMERO_LIQUIDACION OUT NUMBER,
    P_NUMERO_RECIBO      OUT NUMBER,
    P_VALOR_LIQUIDACION  OUT NUMBER,
    P_VALOR_ESTUDIO      OUT NUMBER,
    P_VALOR_DESCUENTO    OUT NUMBER,
    P_TIPO_CONCEPTO      OUT VARCHAR2
  ) IS
    V_RES  T_RESULTADO;
    V_TIPO VARCHAR2(3);
  BEGIN
    G_CORRELACION_ID := P_ENTRADA.CORRELACION_ID;
    V_TIPO := UPPER(TRIM(P_ENTRADA.TIPO_NOVEDAD));
    BEGIN
      IF V_TIPO IN (C_NOVEDAD_AC, C_NOVEDAD_TS) THEN
        PRC_EJECUTAR_BLINDADO(P_ENTRADA, V_TIPO, V_RES);
      ELSE
        PRC_SET_ERROR(V_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-08', NULL);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        ROLLBACK;
        PRC_LOG(G_CORRELACION_ID, 'RN-NEW-59', SQLERRM);
        PRC_SET_ERROR(V_RES, C_ERR_INTERNO, 'RN-NEW-59', V_TIPO);
    END;
    P_CODIGO             := V_RES.CODIGO;
    P_ESTADO             := V_RES.ESTADO;
    P_CATEGORIA          := V_RES.CATEGORIA;
    P_MENSAJE            := V_RES.MENSAJE;
    P_REGLA              := V_RES.REGLA;
    P_NUMERO_LIQUIDACION := V_RES.NUMERO_LIQUIDACION;
    P_NUMERO_RECIBO      := V_RES.NUMERO_RECIBO;
    P_VALOR_LIQUIDACION  := V_RES.VALOR_LIQUIDACION;
    P_VALOR_ESTUDIO      := V_RES.VALOR_ESTUDIO;
    P_VALOR_DESCUENTO    := V_RES.VALOR_DESCUENTO;
    P_TIPO_CONCEPTO      := V_RES.TIPO_CONCEPTO;
  END PRC_EJECUTAR_NOVEDAD;

  /*
   * RN-NEW-71, RN-NEW-76
   * API publica de solo lectura: valida la poliza y obtiene el nombre de la inmobiliaria (tomador de
   * poliza colectiva). No escribe en BD ni hace COMMIT/ROLLBACK. Exito => 0; cualquier excepcion => 9999.
   * Origen: requerimiento 2, 8.2 y 11 (req:requerimiento.md:L67, L1174)
   * @param P_POLIZA numero de poliza a consultar
   * @param P_CODIGO codigo de resultado
   * @param P_ESTADO estado del resultado
   * @param P_CATEGORIA categoria del resultado
   * @param P_MENSAJE mensaje saneado para el consumidor
   * @param P_INMOBILIARIA nombre de la inmobiliaria
   */
  PROCEDURE PRC_CONSULTAR_INMOBILIARIA(
    P_POLIZA       IN  NUMBER,
    P_CODIGO       OUT NUMBER,
    P_ESTADO       OUT VARCHAR2,
    P_CATEGORIA    OUT VARCHAR2,
    P_MENSAJE      OUT VARCHAR2,
    P_INMOBILIARIA OUT VARCHAR2
  ) IS
    V_RES     T_RESULTADO;
    V_TOMADOR T_TOMADOR;
  BEGIN
    G_CORRELACION_ID := NULL;
    P_INMOBILIARIA := NULL;
    V_RES.CODIGO := C_OK;
    PRC_VALIDAR_POLIZA_INMOBILIARIA(P_POLIZA, V_TOMADOR, V_RES);
    IF V_RES.CODIGO = C_OK THEN
      PRC_OBTENER_NOMBRE_INMOBILIARIA(V_TOMADOR, P_INMOBILIARIA, V_RES);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_SET_OK(V_RES, C_OK, 'OK', 'RN-NEW-71');
      V_RES.MENSAJE := 'Consulta ejecutada correctamente.';
    ELSE
      P_INMOBILIARIA := NULL;
    END IF;
    P_CODIGO    := V_RES.CODIGO;
    P_ESTADO    := V_RES.ESTADO;
    P_CATEGORIA := V_RES.CATEGORIA;
    P_MENSAJE   := V_RES.MENSAJE;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-76', SQLERRM);
      PRC_SET_ERROR(V_RES, C_ERR_INTERNO, 'RN-NEW-76', NULL);
      P_INMOBILIARIA := NULL;
      P_CODIGO       := V_RES.CODIGO;
      P_ESTADO       := V_RES.ESTADO;
      P_CATEGORIA    := V_RES.CATEGORIA;
      P_MENSAJE      := 'Error interno consultando la inmobiliaria.';
  END PRC_CONSULTAR_INMOBILIARIA;
