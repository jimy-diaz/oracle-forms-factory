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
      V_MSG := 'El usuario es obligatorio.';
    ELSIF V_E.P_NMRO_SLCTUD IS NULL OR V_E.P_NMRO_SLCTUD <= 0 THEN
      V_MSG := 'El numero de solicitud es obligatorio y debe ser positivo.';
    ELSIF V_E.P_NMRO_SNSTRO IS NULL OR V_E.P_NMRO_SNSTRO <= 0 THEN
      V_MSG := 'El numero de siniestro es obligatorio y debe ser positivo.';
    ELSIF TRIM(V_E.P_RAM_CDGO) IS NULL THEN
      V_MSG := 'El ramo es obligatorio.';
    ELSIF V_E.P_FCHA_MRA IS NULL THEN
      V_MSG := 'La fecha de mora es obligatoria.';
    END IF;

    -- Amparo y concepto (no aplican al validar cuota)
    IF V_MSG IS NULL AND V_OP <> C_OP_VALIDAR_CUOTA THEN
      IF TRIM(V_E.P_CDGO_AMPRO) IS NULL THEN
        V_MSG := 'El codigo de amparo es obligatorio.';
      ELSIF TRIM(V_E.P_CNCPTO_VLOR) IS NULL THEN
        V_MSG := 'El concepto de valor es obligatorio.';
      ELSIF V_OP = C_OP_GENERAR_LIQUIDACION
        AND TRIM(V_E.P_CNCPTO_VLOR) NOT IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA) THEN
        V_MSG := 'Solo se liquidan los conceptos ' || C_CNF_CNCPTO_CANON || ' y ' || C_CNF_CNCPTO_CUOTA || '.';
      END IF;
    END IF;

    -- Valores segun la operacion
    IF V_MSG IS NULL THEN
      IF V_OP IN (C_OP_GENERAR_LIQUIDACION, C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO, C_OP_VALIDAR_EDICION)
         AND (V_E.P_VLOR_AVSDO IS NULL OR V_E.P_VLOR_AVSDO < 0) THEN
        V_MSG := 'El valor avisado es obligatorio y no puede ser negativo.';
      ELSIF V_OP IN (C_OP_CAMBIAR_LIQUIDACION, C_OP_CAMBIAR_SEGURO)
         AND (V_E.P_VLOR_AVSDO_PREVIO IS NULL OR V_E.P_VLOR_AVSDO_PREVIO < 0) THEN
        V_MSG := 'El valor avisado previo es obligatorio y no puede ser negativo.';
      ELSIF V_OP = C_OP_CAMBIAR_SEGURO
         AND (TRIM(V_E.P_ADICIONALES) IS NULL OR TRIM(V_E.P_ADICIONALES) NOT IN (C_SI, C_NO)) THEN
        V_MSG := 'El indicador de adicionales es obligatorio y debe ser S o N.';
      END IF;
    END IF;

    -- Indicadores opcionales: si vienen, deben ser S o N
    IF V_MSG IS NULL
       AND (TRIM(V_E.P_GENERA) NOT IN (C_SI, C_NO) OR TRIM(V_E.P_RETIRO) NOT IN (C_SI, C_NO)
            OR TRIM(V_E.P_CAMBIO_FECHA) NOT IN (C_SI, C_NO) OR TRIM(V_E.P_VLDO) NOT IN (C_SI, C_NO)) THEN
      V_MSG := 'Los indicadores de genera, retiro, cambio de fecha y validado deben ser S o N.';
    END IF;

    -- Periodos de la liquidacion
    IF V_MSG IS NULL AND V_OP = C_OP_GENERAR_LIQUIDACION THEN
      V_P1_COMPLETO := V_E.P_FCHA_DSDE1 IS NOT NULL AND V_E.P_FCHA_HSTA1 IS NOT NULL
                       AND V_E.P_VLOR1 IS NOT NULL AND V_E.P_DIAS1 IS NOT NULL;
      V_P2_COMPLETO := V_E.P_FCHA_DSDE2 IS NOT NULL AND V_E.P_FCHA_HSTA2 IS NOT NULL
                       AND V_E.P_VLOR2 IS NOT NULL AND V_E.P_DIAS2 IS NOT NULL;
      V_P1_ALGUNO   := V_E.P_FCHA_DSDE1 IS NOT NULL OR V_E.P_FCHA_HSTA1 IS NOT NULL
                       OR V_E.P_VLOR1 IS NOT NULL OR V_E.P_DIAS1 IS NOT NULL;
      V_P2_ALGUNO   := V_E.P_FCHA_DSDE2 IS NOT NULL OR V_E.P_FCHA_HSTA2 IS NOT NULL
                       OR V_E.P_VLOR2 IS NOT NULL OR V_E.P_DIAS2 IS NOT NULL;
      IF NOT (V_P1_COMPLETO OR V_P2_COMPLETO) THEN
        V_MSG := 'Debe informar al menos un periodo completo (desde, hasta, valor y dias).';
      ELSIF (V_P1_ALGUNO AND NOT V_P1_COMPLETO) OR (V_P2_ALGUNO AND NOT V_P2_COMPLETO) THEN
        V_MSG := 'Un periodo informado esta incompleto.';
      ELSIF (V_P1_COMPLETO AND (V_E.P_FCHA_HSTA1 < V_E.P_FCHA_DSDE1 OR V_E.P_VLOR1 < 0 OR V_E.P_DIAS1 < 0))
         OR (V_P2_COMPLETO AND (V_E.P_FCHA_HSTA2 < V_E.P_FCHA_DSDE2 OR V_E.P_VLOR2 < 0 OR V_E.P_DIAS2 < 0)) THEN
        V_MSG := 'Un periodo tiene fechas, valor o dias invalidos.';
      END IF;
    END IF;

    IF V_MSG IS NOT NULL THEN
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, V_MSG, NULL, P_RES);
    ELSE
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
      PRC_SET_ERROR(C_ERR_AVISO_NO_ENCONTRADO,
                    'No existe aviso para la solicitud, el siniestro y el ramo.', NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      RETURN;
    END IF;

    SELECT VPR_TPO_VLOR, VPR_DSCRPCION, VPR_VLOR_BSE
      INTO P_CTX.CNC_TPO_VLOR, P_CTX.CNC_DSCRPCION, P_CTX.CNC_VLOR_BSE
      FROM VLRES_PRDCTO
     WHERE VPR_RAM_CDGO = P_CTX.AVS_RAM_CDGO
       AND VPR_CDGO     = P_CTX.ENTRADA.P_CNCPTO_VLOR;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG('RN-093 concepto sin tipo ' || P_CTX.ENTRADA.P_CNCPTO_VLOR);
      P_CTX.CNC_TPO_VLOR  := NULL;
      P_CTX.CNC_DSCRPCION := NULL;
      P_CTX.CNC_VLOR_BSE  := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
        P_CTX.SVE_AMP_VLOR_AVSDO   := NULL;
        P_CTX.SVE_AMP_VLOR_CNSTTDO := NULL;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      P_CTX.VLOR_ASEGURADO_VIGENTE := 0;
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      P_CTX.FCHA_DSCPCION := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      PRC_LOG('Poliza del aviso no encontrada ' || P_CTX.AVS_NMRO_PLZA);
      PRC_SET_ERROR(C_ERR_INTERNO, C_MSG_INTERNO, NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      P_CTX.TPO_TSA := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      PRC_SET_ERROR(C_ERR_ENTRADA_INVALIDA, 'El amparo no existe para el ramo.', NULL, P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_CARGAR_TIPO_AMPARO;

  /* Carga el destino del inmueble y la division politica de la solicitud. Reimplementa
     FUN_DESTINO_SOLICITUD y FUN_DIVISION_DIRECCION, que no existen en la base. Sin fila deja el dato nulo.
     Reglas: ninguna (precondicion comun).
     Origen: FUN_DESTINO_SOLICITUD y FUN_DIVISION_DIRECCION de la forma de registro.
     @param P_CTX contexto; se llenan DESTINO_INMUEBLE y DIVISION_POLITICA (IN OUT)
     @param P_RES resultado: error mapeado u OK (OUT) */
  PROCEDURE PRC_CARGAR_DESTINO_DIVISION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    BEGIN
      SELECT SES_DSTNO_INMBLE
        INTO P_CTX.DESTINO_INMUEBLE
        FROM SLCTDES_ESTDIOS
       WHERE SES_NMRO = P_CTX.ENTRADA.P_NMRO_SLCTUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.DESTINO_INMUEBLE := NULL;
    END;

    -- PENDIENTE: tipo de direccion (DI_TPO_DRCCION) sin definir, ver D-25; con varias filas devuelve error
    BEGIN
      SELECT DI_DIVPOL_CODIGO
        INTO P_CTX.DIVISION_POLITICA
        FROM DIRECCIONES
       WHERE DI_SOLICITUD = P_CTX.ENTRADA.P_NMRO_SLCTUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.DIVISION_POLITICA := NULL;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
    WHEN OTHERS THEN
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
      V_FECHA_PAGO := PKG_SINIESTROS.FUN_FCHA_PAGO(P_CTX.AVS_NMRO_PLZA, P_CTX.AVS_CLSE_PLZA,
                                                   P_CTX.AVS_RAM_CDGO, V_PERIODO);
    EXCEPTION
      WHEN OTHERS THEN
        -- La forma tambien capturaba cualquier excepcion de la funcion externa
        IF SQLCODE = C_ORA_CONEXION THEN
          PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
        ELSE
          PRC_LOG('FUN_FCHA_PAGO ' || SQLCODE || ' ' || SQLERRM);
          PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_DISPONIBLE,
                        'Error en la consulta de la fecha de pago.', 'RN-NEW-12', P_RES);
        END IF;
        RETURN;
    END;

    IF V_FECHA_PAGO IS NULL THEN
      PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'No se encontro fecha de pago.', 'RN-NEW-12', P_RES);
      RETURN;
    END IF;
    P_CTX.FCHA_PGO := V_FECHA_PAGO;
    P_CTX.SNA_PRDO := V_PERIODO;
  END PRC_CARGAR_FECHA_PAGO;

