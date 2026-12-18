  /* ==========================================================================
     SECCION 3: validaciones de campo y calculos
     ========================================================================== */

  /* Entrada de PKG_LQDCN_SNSTROS armada por PRC_ARMAR_ENTRADA_LIQUIDACION (estado privado de sesion). */
  G_ENTRADA_LIQUIDACION PKG_LQDCN_SNSTROS.T_ENTRADA;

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
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL OR P_ENTRADA.P_CDGO_COMPANIA IS NULL THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe informar usuario, solicitud, sucursal y compania', NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SLCTUD <= 0 OR P_ENTRADA.P_NMRO_SLCTUD <> TRUNC(P_ENTRADA.P_NMRO_SLCTUD) THEN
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
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_CDGO_SUCURSAL IS NULL OR P_ENTRADA.P_CDGO_COMPANIA IS NULL
       OR P_ENTRADA.P_FCHA_MRA IS NULL THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe informar usuario, solicitud, sucursal, compania y fecha de mora', NULL, P_RES);
      RETURN;
    END IF;
    IF NVL(P_ENTRADA.P_VLOR_SLVMNTO_RCBRO, 0) < 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) < 0
       OR NVL(P_ENTRADA.P_VLOR_DSFSE, 0) < 0 THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'Los valores y dias informados no pueden ser negativos',
                    NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_CDGO_AMPRO IS NOT NULL AND P_ENTRADA.P_CDGO_AMPRO <> C_AMPARO_BASICO
       AND NOT V_ADICIONAL THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'El codigo de amparo informado no es valido', NULL, P_RES);
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      P_CTX.MODO := 'A';
    ELSIF V_ADICIONAL THEN
      P_CTX.MODO := 'D';
    ELSE
      P_CTX.MODO := 'M';
    END IF;
    IF (P_CTX.MODO = 'A' AND (V_ADICIONAL OR P_ENTRADA.P_FCHA_AVISO IS NULL))
       OR (P_CTX.MODO <> 'A' AND P_ENTRADA.P_RAM_CDGO IS NULL)
       OR (P_CTX.MODO = 'D' AND (P_ENTRADA.P_FCHA_AVISO IS NULL OR P_ENTRADA.P_CONCEPTOS.COUNT = 0)) THEN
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
      RETURN;
    END IF;
    IF P_ENTRADA.P_NMRO_SLCTUD IS NULL OR P_ENTRADA.P_FCHA_MRA IS NULL
       OR P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA,
                    'Debe escoger primero el siniestro que desea anular.', 'RN-046', P_RES);
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_RAM_CDGO IS NULL THEN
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
      RETURN;
    END IF;
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL OR P_ENTRADA.P_NMRO_SLCTUD IS NULL
       OR P_ENTRADA.P_FCHA_MRA IS NULL OR P_ENTRADA.P_NMRO_SNSTRO IS NULL
       OR P_ENTRADA.P_RAM_CDGO IS NULL OR P_ENTRADA.P_CDGO_AMPRO IS NULL
       OR P_ENTRADA.P_CNCPTO_VLOR IS NULL THEN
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
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM ARRNDTRIOS
     WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND ROWNUM = 1;
    IF V_CUENTA = 0 THEN
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM SLCTDES_ESTDIOS
       WHERE SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
         AND ROWNUM = 1;
    END IF;
    IF V_CUENTA = 0 THEN
      PRC_SET_ERROR(C_ERR_SOLICITUD_INVALIDA, 'La Solicitud Es Invalida', 'RN-011', P_RES);
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' AND V_MORA IS NOT NULL THEN
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND SNA_FCHA_SNSTRO = V_MORA;
      IF V_CUENTA > 0 THEN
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
        PRC_SET_ERROR(C_ERR_POLIZA_OTRA_SUCURSAL,
                      'No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal',
                      'RN-016', P_RES);
        RETURN;
    END;
    IF V_MORA IS NOT NULL AND V_HASTA <= V_MORA THEN
      PRC_SET_ERROR(C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE,
                    'La poliza Individual no se encuentra vigente. No se pueden registrar siniestros.',
                    'RN-016', P_RES);
      RETURN;
    END IF;
    IF P_CTX.POLIZA_SIMON IS NULL THEN
      RETURN;
    END IF;
    BEGIN
      V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(P_CTX.POLIZA_SIMON);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_LOG('PAGO_POLIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_DEP_PAGO_POLIZA,
                      'Error consultando el saldo de la poliza Individual.', 'RN-NEW-15', P_RES);
        RETURN;
    END;
    IF V_PAGO = 'N' THEN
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
      RETURN;
    END IF;
    BEGIN
      SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA(C_CIA_PROVISORIA, C_SECCION_PROVISORIA,
          C_RAMO_PROVISORIA, P_CTX.POLIZA_SIMON, V_PROVISORIA, V_TERMOK, V_ANUPOL);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_LOG('POLIZA_PROVISORIA', SQLCODE);
        PRC_SET_ERROR(C_ERR_DEP_POLIZA_PROVISORIA,
                      'Error consultando si la poliza es Provisoria', 'RN-NEW-29', P_RES);
        RETURN;
    END;
    P_CTX.POL_PROVISORIA := CASE WHEN V_PROVISORIA = 'S' THEN 'S' ELSE 'N' END;
    P_CTX.POL_ANULADA    := CASE WHEN V_ANUPOL = 'S' THEN 'S' ELSE 'N' END;
    IF P_CTX.POL_PROVISORIA = 'S' THEN
      PRC_SET_ERROR(C_ERR_POLIZA_PROVISORIA,
                    'La Poliza esta provisoria no puede ingresar el siniestro. Verifique con Emision',
                    'RN-028-A', P_RES);
    ELSIF P_CTX.POL_ANULADA = 'S' THEN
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
      RETURN;
    END IF;
    IF V_AVISO IS NOT NULL AND TRUNC(V_AVISO) > TRUNC(SYSDATE) THEN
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
      RETURN;
    END IF;
    IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      -- PENDIENTE: RN-NEW-23/24 piden mora = aviso; DA-19 prohibe cambiar la mora del aviso existente (D-04)
      P_CTX.FCHA_MRA := NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA);
      RETURN;
    END IF;
    P_CTX.FCHA_HSTA_COBRO := LAST_DAY(V_AVISO);
    V_BASE := P_CTX.FCHA_HSTA_COBRO - 31;
    P_CTX.FCHA_DSDE_COBRO := V_BASE - TO_NUMBER(TO_CHAR(V_BASE, 'DD')) + 1;
    IF P_CTX.FCHA_MRA IS NULL AND P_CTX.MODO IS NULL THEN
      -- Consulta sin mora: como el bloque DVA de la forma, la mora es la de la deuda vigente mas reciente;
      -- el inicio del cobro solo se propone si no hay deuda (DA-37, D-22).
      SELECT MAX(DVA_FCHA_MRA)
        INTO P_CTX.FCHA_MRA
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE;
    END IF;
    IF P_CTX.FCHA_MRA IS NULL THEN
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
        RETURN;
    END;
    IF TO_CHAR(P_CTX.FCHA_HSTA_COBRO, 'MMYYYY') = TO_CHAR(V_VIGENCIA_FINAL, 'MMYYYY') THEN
      PRC_SET_ERROR(C_ERR_FECHA_VIGENCIA_INDIVIDUAL,
                    'La fecha de terminacion de la vigencia de la poliza es : '
                    || TO_CHAR(V_VIGENCIA_FINAL, 'DD/MM/YYYY'), 'RN-029-A', P_RES);
    ELSIF TRUNC(P_CTX.FCHA_HSTA_COBRO) < TRUNC(V_VIGENCIA_FINAL) THEN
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
      RETURN;
    END IF;
    IF V_MORA < SYSDATE - C_DIAS_MORA_MAXIMOS THEN
      PRC_SET_ERROR(C_ERR_MORA_MUY_ANTIGUA, 'La Fecha de Mora no Puede ser menor a 6 meses',
                    'RN-022', P_RES);
      RETURN;
    END IF;
    IF V_AVISO IS NOT NULL AND V_MORA > V_AVISO THEN
      PRC_SET_ERROR(C_ERR_MORA_MAYOR_AVISO,
                    'La Fecha de Mora no Puede ser Mayor a la Fecha de Aviso', 'RN-023', P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA,
                                                P_CTX.CLSE_PLZA, C_CNF_RAMO, C_AMPARO_BASICO));
    PRC_LOG('FCHA_INGRESO', TO_CHAR(P_CTX.FCHA_INGRESO, 'YYYYMMDD'));
    IF TRUNC(V_MORA) < P_CTX.FCHA_INGRESO THEN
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
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = V_MORA;
    IF V_CUENTA > 0 THEN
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
      RETURN;
    END IF;
    FOR R_LIQ IN C_LIQUIDACIONES LOOP
      IF TRUNC(V_MORA) BETWEEN TRUNC(R_LIQ.LQT_FCHA_DSDE) AND TRUNC(R_LIQ.LQT_FCHA_HSTA) THEN
        V_ESTA := CASE WHEN R_LIQ.VLQ_VLOR <= 0 THEN 'N' ELSE 'S' END;
      END IF;
    END LOOP;
    IF V_ESTA = 'S' THEN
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
      -- Se evalua una vez por concepto (DA-36): el aviso se agrega una sola vez.
      FOR V_I IN 1 .. P_CTX.ADVERTENCIAS.COUNT LOOP
        IF P_CTX.ADVERTENCIAS(V_I).CODIGO = C_NTF_MISMA_MORA THEN
          V_YA_AVISADO := TRUE;
        END IF;
      END LOOP;
      IF NOT V_YA_AVISADO THEN
        PRC_AGREGAR_ADVERTENCIA(C_NTF_MISMA_MORA, '1.Existe un siniestro con la misma fecha de mora.', P_CTX);
      END IF;
    END IF;
    IF V_EXISTE_RECUP > 0 AND NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) = 0 THEN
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
        RETURN;
      WHEN TOO_MANY_ROWS THEN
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
      RETURN;
    END IF;
    IF V_AMPARO IN (C_AMPARO_NO_VIGENTE_02, C_AMPARO_NO_VIGENTE_03) THEN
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
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_CUENTA
      FROM AMPROS_SNSTROS
     WHERE AMS_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND AMS_RAM_CDGO = V_RAMO
       AND AMS_CDGO_AMPRO = C_AMPARO_BASICO;
    IF V_CUENTA = 0 THEN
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
        P_CTX.FCHA_DSCPCION := NULL;
    END;
    IF P_CTX.FCHA_DSCPCION IS NULL THEN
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
      RETURN;
    END IF;
    V_CAUSA := NVL(P_ENTRADA.P_CDGO_CAUSA, NVL(P_CTX.SNA_CAUSA_SNSTRO, C_CAUSA_DEFECTO));
    IF P_CTX.MODO IS NULL AND P_ENTRADA.P_CDGO_CAUSA IS NULL AND P_CTX.SNA_CAUSA_SNSTRO IS NULL THEN
      RETURN;
    END IF;
    BEGIN
      SELECT CAS_DSCRPCION
        INTO P_CTX.DSCRPCION_CAUSA
        FROM CAUSAS_SNSTRO
       WHERE CAS_CDGO_CAUSA = V_CAUSA
         AND CAS_RAM_CDGO = V_RAMO;
      IF P_CTX.MODO IS NOT NULL THEN
        P_CTX.SNA_CAUSA_SNSTRO := V_CAUSA;
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.DSCRPCION_CAUSA := NULL;
        IF P_CTX.MODO IS NULL THEN
          PRC_AGREGAR_ADVERTENCIA(C_NTF_CAUSA_NO_EXISTE,
                                  'La causa no tiene descripcion para el ramo', P_CTX);
        ELSE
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
      RETURN;
    END IF;
    IF P_CTX.ESTUDIADA = 'S' AND P_CTX.SIN_SEGURO = 'S' THEN
      P_CTX.REQUIERE_DIRECCION := 'S';
    END IF;
    IF P_CTX.MODO = 'A' AND P_CTX.REQUIERE_DIRECCION = 'S'
       AND TRIM(P_ENTRADA.P_DIRECCION_INMUEBLE) IS NULL THEN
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
      RETURN;
    END IF;
    P_CTX.PUEDE_DESOCUPAR := 'S';
    IF FUN_PERMISO_USUARIO(P_ENTRADA.P_USUARIO, C_FORMA_DESOCUPACION) = 'N' THEN
      P_CTX.PUEDE_DESOCUPAR := 'N';
      PRC_AGREGAR_ADVERTENCIA(C_NTF_SIN_PERMISO_DESOCUPAR,
                              'No existe permiso asignados para esta opcion', P_CTX);
    ELSIF P_CTX.FCHA_DSCPCION IS NOT NULL THEN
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
        V_DIGITADO := 'S';
      END IF;
      V_IDX_ENT := P_ENTRADA.P_CONCEPTOS.NEXT(V_IDX_ENT);
    END LOOP;
    IF V_CUENTA = 0
       OR (V_DIGITADO = 'S' AND P_CTX.RETIRADA <> 'S' AND NVL(V_CONCEPTO.ESTDO_CNTA, ' ') <> 'R') THEN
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
      RETURN;
    END IF;
    SELECT COUNT(1)
      INTO V_EXISTE_P
      FROM PLZAS
     WHERE POL_NMRO_PLZA = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA)
       AND NVL(POL_POLIZA_SIMON, 0) = 0;
    IF V_EXISTE_P = 0 THEN
      SELECT COUNT(1)
        INTO V_EXISTE
        FROM VLRES_PRDCTO
       WHERE VPR_CDGO = P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO).CNCPTO_VLOR
         AND VPR_ESTDO_CNTA = 'R';
      IF V_EXISTE > 0 THEN
        PRC_SET_ERROR(C_ERR_RECUPERACION_POLIZA_NO_SIMON,
                      'La poliza fue expedida en SIMON, no le puede ingresar conceptos de recuperacion',
                      'RN-083', P_RES);
        RETURN;
      END IF;
    END IF;
    IF P_CTX.MARCA_POLIZA = C_MARCA_DESEMPLEO AND NVL(V_EXISTE, 0) > 0 THEN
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
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    V_ES_S := NVL(V_CONCEPTO.ESTDO_CNTA, ' ') = 'S';
    IF V_CONCEPTO.VSN_FCHA_DSDE IS NOT NULL THEN
      IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) <> TRUNC(V_MORA) THEN
        PRC_SET_ERROR(C_ERR_FECHA_DESDE_CONCEPTO,
                      'La fecha desde no puede ser diferente a la fecha mora', 'RN-088', P_RES);
        RETURN;
      ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_DSDE) > TRUNC(SYSDATE) THEN
        PRC_SET_ERROR(C_ERR_FECHA_DESDE_CONCEPTO,
                      'La fecha desde no puede ser mayor a la fecha actual', 'RN-089', P_RES);
        RETURN;
      END IF;
    END IF;
    IF V_CONCEPTO.VSN_FCHA_HSTA IS NULL THEN
      RETURN;
    END IF;
    IF V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > ADD_MONTHS(TRUNC(V_MORA), V_CONCEPTO.PRDOS) - 1 THEN
      PRC_SET_ERROR(C_ERR_FECHA_HASTA_CONCEPTO,
                    'La fecha hasta no puede ser mayor a la mora mas los periodos', 'RN-090', P_RES);
    ELSIF NOT V_ES_S AND TRUNC(V_CONCEPTO.VSN_FCHA_HSTA) > TRUNC(SYSDATE) THEN
      PRC_SET_ERROR(C_ERR_FECHA_HASTA_CONCEPTO,
                    'La fecha hasta no puede ser mayor a la fecha actual', 'RN-091-A', P_RES);
    ELSIF V_CONCEPTO.VSN_FCHA_HSTA < V_CONCEPTO.VSN_FCHA_DSDE THEN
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
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0 THEN
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'El numero de periodos debe ser mayor que cero',
                    'RN-NEW-103', P_RES);
      RETURN;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR = C_CONCEPTO_CANON AND V_CONCEPTO.PRDOS <> C_PERIODOS_DEFECTO
       AND P_CTX.CAMBIO_MORA = 'N' AND P_CTX.RETIRADA = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO IS NULL THEN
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
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.DRV_VLOR_AVSDO > V_CONCEPTO.DRV_VLOR_CNSTTDO AND P_CTX.SNA_DSCRPCION_ESTDO IS NULL
       AND V_CONCEPTO.VLOR_BSE IS NULL AND V_CONCEPTO.TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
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
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    -- Concepto digitado en la entrada: sus totales salen del valor mensual por los periodos (DA-33, D-13).
    -- El registro de contexto inicia VSN_* en 0, asi que un concepto digitado se reconoce porque trae valor mensual
    -- y ningun total. Los que carga el paquete ya traen sus totales y no se tocan.
    IF NVL(V_CONCEPTO.VSN_VLOR_AVSDO, 0) = 0 AND NVL(V_CONCEPTO.VSN_VLOR_CNSTTDO, 0) = 0
       AND (NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) <> 0 OR NVL(V_CONCEPTO.DRV_VLOR_CNSTTDO, 0) <> 0)
       AND NVL(V_CONCEPTO.PRDOS, 0) > 0 THEN
      V_CONCEPTO.VSN_VLOR_AVSDO   := NVL(V_CONCEPTO.DRV_VLOR_AVSDO, 0) * V_CONCEPTO.PRDOS;
      V_CONCEPTO.VSN_VLOR_CNSTTDO := NVL(V_CONCEPTO.DRV_VLOR_CNSTTDO, 0) * V_CONCEPTO.PRDOS;
      P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO) := V_CONCEPTO;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_RECUP_CANON, C_CONCEPTO_RECUP_CUOTA) THEN
      RETURN;
    END IF;
    IF V_CONCEPTO.PRDOS IS NULL OR V_CONCEPTO.PRDOS <= 0 THEN
      PRC_SET_ERROR(C_ERR_PERIODOS_INVALIDOS, 'El numero de periodos debe ser mayor que cero',
                    'RN-NEW-103', P_RES);
      RETURN;
    END IF;
    IF V_CONCEPTO.CNCPTO_VLOR <> C_CONCEPTO_CANON
       OR (V_CONCEPTO.EXISTE = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO) THEN
      -- PENDIENTE: el total del canon 01 en aviso normal lo provee la carga (secciones 2 y 6)
      V_CONCEPTO.VSN_VLOR_AVSDO   := V_CONCEPTO.DRV_VLOR_AVSDO * V_CONCEPTO.PRDOS;
      V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.DRV_VLOR_CNSTTDO * V_CONCEPTO.PRDOS;
      -- Con aviso A el PRE-UPDATE de VSN (RN-092-B) deja el constituido igual al avisado: solo queda el valor inicial,
      -- no el constituido digitado. Aplica a los conceptos 01 y 02; los demas conservan su calculo (DA-44, D-42).
      IF V_CONCEPTO.EXISTE = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO
         AND V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
        V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.DRV_VLOR_AVSDO * V_CONCEPTO.PRDOS;
      END IF;
    END IF;
    IF V_CONCEPTO.TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
      IF V_CONCEPTO.EXISTE = 'S' THEN
        V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.VSN_VLOR_AVSDO / V_CONCEPTO.PRDOS;
      ELSE
        BEGIN
          SELECT VPR_VLOR_BSE
            INTO V_BASE
            FROM VLRES_PRDCTO
           WHERE VPR_VLOR_BSE = V_CONCEPTO.CNCPTO_VLOR;
          V_CONCEPTO.VSN_VLOR_CNSTTDO := V_CONCEPTO.VSN_VLOR_AVSDO / V_CONCEPTO.PRDOS;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            NULL; -- sin concepto base no se recalcula el constituido (RN-092-A)
          WHEN TOO_MANY_ROWS THEN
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
      PRC_SET_ERROR(C_ERR_SINIESTRO_OBJETADO,
                    'El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja..',
                    'RN-181', P_RES);
    ELSIF V_OBJETADO > 0 THEN
      PRC_SET_ERROR(C_ERR_SINIESTRO_OBJETADO,
                    'El siniestro se encuentra Objetado, no puede borrar el concepto.', 'RN-181', P_RES);
    ELSIF V_EXISTE > 0 THEN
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
        PRC_LOG('PAGOS_INQUILINO', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_PAGOS_INQUILINO, 'Error consultando los pagos efectuados',
                      'RN-NEW-47', P_RES);
        RETURN;
    END;
    IF V_VALOR > 0 THEN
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
        PRC_LOG('PAGOS_INMOBILIARIA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_PAGOS_INMOBILIARIA,
                      'Error consultando los pagos a la inmobiliaria.', 'RN-NEW-48', P_RES);
        RETURN;
    END;
    IF V_AGENCIA > 0 THEN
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
        PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe.', NULL, P_RES);
        RETURN;
    END;
    IF P_CTX.SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_PAGOS_EFECTUADOS THEN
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
      RETURN;
    END IF;
    P_CTX.DVA_DIAS_DSFSE := NVL(P_ENTRADA.P_DIAS_DSFSE, P_CTX.ANT_DIAS_DSFSE);
    P_CTX.DVA_VLOR_DSFSE := NVL(P_ENTRADA.P_VLOR_DSFSE, P_CTX.ANT_VLOR_DSFSE);
    IF P_ENTRADA.P_DIAS_DSFSE IS NOT NULL THEN
      V_CANON := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA, C_AMPARO_BASICO,
                                      V_RAMO, C_CONCEPTO_CANON, V_ASEG);
      V_CUOTA := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, P_CTX.NMRO_PLZA, C_AMPARO_BASICO,
                                      V_RAMO, C_CONCEPTO_CUOTA, V_ASEG);
      IF P_ENTRADA.P_VLOR_DSFSE IS NULL THEN
        P_CTX.DVA_VLOR_DSFSE := (P_CTX.DVA_DIAS_DSFSE / C_DIAS_MES_COMERCIAL)
                                * (NVL(V_CANON, 0) + NVL(V_CUOTA, 0));
      END IF;
    END IF;
    IF P_CTX.DVA_VLOR_DSFSE <> P_CTX.ANT_VLOR_DSFSE THEN
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVL_CNCPTO_VLOR = C_CONCEPTO_CANON
         AND RVL_CDGO_AMPRO = C_AMPARO_BASICO
         AND RVL_RAM_CDGO = V_RAMO;
      IF V_CUENTA = 0 THEN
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
      RETURN;
    END IF;
    IF P_CTX.ANT_DIAS_DSFSE = 0 THEN
      V_AJUSTE := P_CTX.DVA_VLOR_DSFSE;
    ELSIF P_CTX.ANT_VLOR_DSFSE <> P_CTX.DVA_VLOR_DSFSE THEN
      V_AJUSTE := P_CTX.DVA_VLOR_DSFSE
                  - ((P_CTX.ANT_DIAS_DSFSE / C_DIAS_MES_COMERCIAL) * P_CTX.ANT_VLOR_DSFSE);
    ELSE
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
      RETURN;
    END IF;
    IF P_CTX.MODO IN ('A', 'M') AND P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL
       AND TRUNC(P_CTX.SNA_FCHA_AVSO) <> TRUNC(P_ENTRADA.P_FCHA_AVISO) THEN
      PRC_SET_ERROR(C_ERR_FECHA_AVISO_DIFERENTE,
                    'La fecha de aviso siniestro es diferente a la fecha de aviso', 'RN-146', P_RES);
      RETURN;
    END IF;
    IF P_CTX.POLIZA_SIMON IS NULL THEN
      RETURN;
    END IF;
    BEGIN
      SELECT POL_FCHA_DSDE_INCIAL
        INTO V_DESDE
        FROM PLZAS
       WHERE POL_NMRO_PLZA = NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA);
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        PRC_LOG('CONSULTA_POLIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la Poliza', 'RN-141', P_RES);
        RETURN;
    END;
    IF TO_CHAR(V_MORA, 'DD') <> TO_CHAR(V_DESDE, 'DD') THEN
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
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF NVL(P_CTX.CONCEPTOS(V_INDICE).ESTDO_CNTA, ' ') = 'S' THEN
        V_CUENTA := V_CUENTA + 1;
      END IF;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
    IF V_CUENTA = 0 AND P_CTX.SNA_NMRO_SNSTRO IS NOT NULL THEN
      SELECT COUNT(1)
        INTO V_CUENTA
        FROM VLRES_SNSTROS V
       INNER JOIN VLRES_PRDCTO P ON V.VSN_CNCPTO_VLOR = P.VPR_CDGO
       WHERE V.VSN_NMRO_SNSTRO = P_CTX.SNA_NMRO_SNSTRO
         AND P.VPR_ESTDO_CNTA = 'S';
    END IF;
    IF V_CUENTA = 0 THEN
      RETURN;
    END IF;
    SELECT MIN(LQT_FCHA_DSDE)
      INTO V_DESDE
      FROM LQDCNES_DTLLE
     WHERE LQT_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
       AND LQT_FCHA_MRA = V_MORA;
    IF V_DESDE <> V_MORA THEN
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
      RETURN;
    END IF;
    P_CTX.SNA_MARCA_POLIZA      := P_CTX.MARCA_POLIZA;
    P_CTX.SNA_MARCA_OPERA_SNSTRO := 'N';
    IF P_CTX.SNA_MARCA_POLIZA = C_MARCA_DESEMPLEO AND P_CTX.PRDO_CARENCIA = 'SI' THEN
      V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(P_ENTRADA.P_NMRO_SLCTUD);
      IF V_FECHA IS NULL
         OR ROUND(MONTHS_BETWEEN(V_AVISO, V_FECHA), 0) > C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO THEN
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
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' THEN
      P_CTX.SNA_DSCRPCION_ESTDO := NULL;
      V_INDICE := P_CTX.CONCEPTOS.FIRST;
      WHILE V_INDICE IS NOT NULL LOOP
        IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 IS NOT NULL AND P_CTX.CONCEPTOS(V_INDICE).VLOR2 IS NOT NULL
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 <> P_CTX.CONCEPTOS(V_INDICE).VLOR2
           AND P_CTX.CONCEPTOS(V_INDICE).VLOR1 <> 0 AND P_CTX.CONCEPTOS(V_INDICE).VLOR2 <> 0 THEN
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
      RETURN;
    END IF;
    IF P_CTX.SNA_NMRO_SNSTRO IS NOT NULL THEN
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
      RETURN;
    END IF;
    BEGIN
      P_CTX.SNA_NMRO_SNSTRO := F_NMRCION_SNSTROS(V_RAMO);
      P_CTX.SNA_RAM_CDGO    := V_RAMO;
    EXCEPTION
      WHEN OTHERS THEN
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
      RETURN;
    END IF;
    IF P_CTX.MODO = 'M' AND P_ENTRADA.P_VLOR_SLVMNTO_RCBRO IS NOT NULL THEN
      P_CTX.SNA_VLOR_SLVMNTO_RCBRO := P_ENTRADA.P_VLOR_SLVMNTO_RCBRO;
    END IF;
    IF P_CTX.MODO <> 'A' THEN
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
      RETURN;
    END IF;
    IF P_CTX.MODO = 'A' THEN
      BUSCAR_CERTIFICADO(NVL(P_CTX.SNA_NMRO_PLZA, P_CTX.NMRO_PLZA),
                         TO_NUMBER(NVL(P_CTX.SNA_CLSE_PLZA, P_CTX.CLSE_PLZA)),
                         TO_NUMBER(NVL(P_CTX.SNA_RAM_CDGO, P_CTX.RAM_CDGO)), V_CERTIFICADO);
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
          PRC_LOG('NRO_SOL', 'sin arrendatario principal');
      END;
      IF V_PRINCIPAL <> P_ENTRADA.P_NMRO_SLCTUD THEN
        SELECT ARR_NMRO_SLCTUD
          INTO P_CTX.NMRO_SLCTUD_ARR
          FROM ARRNDTRIOS
         WHERE ARR_NMRO_IDNTFCCION = P_CTX.PRS_NMRO_IDNTFCCION
           AND ARR_TPO_IDNTFCCION = P_CTX.PRS_TPO_IDNTFCCION
           AND ARR_SES_NMRO = V_PRINCIPAL
           AND ARR_ESTDO = 'A';
      ELSE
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
        P_CTX.NMRO_SLCTUD_ARR := NULL;
        PRC_LOG('NRO_SOL', 'sin arrendatario');
      WHEN OTHERS THEN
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
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.CONCEPTOS(P_CTX.IDX_CONCEPTO);
    IF V_CONCEPTO.EXISTE <> 'S' OR V_CONCEPTO.CAMBIO_AVSDO <> 'S'
       OR (P_CTX.AVISO_AUMENTO = 'S' AND V_CONCEPTO.CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA)) THEN
      RETURN;
    END IF;
    PRC_ARMAR_ENTRADA_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(G_ENTRADA_LIQUIDACION, V_RES_LIQ);
    IF V_RES_LIQ.CODIGO <> 0 THEN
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
          V_SEGURO_CUOTA := 0;
          V_SINIES_CUOTA := 0;
      END;
    EXCEPTION
      WHEN TOO_MANY_ROWS THEN
        PRC_LOG('SEGURO_INDEMNIZA', SQLCODE);
        PRC_SET_ERROR(C_ERR_CONSULTA_VALORES_SEGURO,
                      'Error consultando los valores del seguro e indemnizaciones.', 'RN-NEW-101', P_RES);
        RETURN;
    END;
    IF V_SINIES_CANON > 0 AND V_SEGURO_CANON > 0 AND V_SINIES_CANON <> V_SEGURO_CANON THEN
      P_CTX.AJUSTE_CANON_DIF := V_SEGURO_CANON - V_SINIES_CANON;
      P_CTX.HAY_AJUSTE_CANON := 'S';
    END IF;
    IF V_SINIES_CUOTA > 0 AND V_SINIES_CUOTA <> V_SEGURO_CUOTA THEN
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
        IF V_AMPARO <> C_AMPARO_BASICO THEN
          V_VALOR := LEAST(P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO, P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO);
        ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
          V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
        ELSE
          V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO;
        END IF;
      ELSIF P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        V_VALOR := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      ELSE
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
      RETURN;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA) THEN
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

