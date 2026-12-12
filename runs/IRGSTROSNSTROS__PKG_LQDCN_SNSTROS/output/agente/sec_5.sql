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
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
        PRC_LOG('AUD_BRRDO detalle cambio ' || SQLERRM);
    END;

    BEGIN
      DELETE FROM LQDCNES
       WHERE LQD_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQD_TPO_LQDCION = C_CNF_TPO_LQDCION
         AND LQD_PRDO        = P_CTX.SNA_PRDO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_LOG('AUD_BRRDO cabecera cambio ' || SQLERRM);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
        PRC_LOG('AUD_BRRDO detalle concepto ' || SQLERRM);
    END;

    BEGIN
      DELETE FROM LQDCNES
       WHERE LQD_NMRO_SLCTUD = P_CTX.ENTRADA.P_NMRO_SLCTUD
         AND LQD_TPO_LQDCION = C_CNF_TPO_LQDCION
         AND LQD_PRDO        = P_CTX.SNA_PRDO;
    EXCEPTION
      WHEN E_AUD_BRRDO THEN
        PRC_LOG('AUD_BRRDO cabecera concepto ' || SQLERRM);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
        V_VLOR_BSE := NULL;
    END;

    IF V_VLOR_BSE IS NULL THEN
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
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
        V_LIQUIDAR := P_CTX.LIQUIDAR1;
        V_VLOR     := P_CTX.MENOR_VLOR1;
        V_DESDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HASTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
        V_DIAS     := P_CTX.ENTRADA.P_DIAS1;
      ELSE
        V_LIQUIDAR := P_CTX.LIQUIDAR2;
        V_VLOR     := P_CTX.MENOR_VLOR2;
        V_DESDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HASTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
        V_DIAS     := P_CTX.ENTRADA.P_DIAS2;
      END IF;

      IF V_LIQUIDAR AND NVL(V_VLOR, 0) > 0 THEN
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
          PRC_LOG('INSERTA_CONCEPTO_LIQUIDACION periodo ' || V_PERIODO || ': ' || V_MENSAJE);
          PRC_SET_ERROR(C_ERR_LIQUIDACION_NO_REALIZADA,
                        'No se realizo la liquidacion.', 'RN-225', P_RES);
          EXIT;
        END IF;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
      PRC_LOG('Liquidacion adicional: ' || V_MENSAJE);
      PRC_SET_ERROR(C_ERR_CORRECCION_LIQUIDACIONES,
                    'Error cambiando la liquidacion actual.', 'RN-214-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
      PRC_SET_ERROR(C_ERR_ACTUALIZAR_VALOR_ORIGINAL,
                    'No se pudo actualizar el valor original en la liquidacion anterior.',
                    'RN-214-C', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
        V_DIAS := FU_RESTA_MES30(R_LIQ.LQT_FCHA_HSTA, R_LIQ.LQT_FCHA_DSDE, V_MENSAJE);
        IF V_MENSAJE IS NOT NULL THEN
          PRC_LOG('FU_RESTA_MES30: ' || V_MENSAJE);
          PRC_SET_ERROR(C_ERR_CALCULO_DIAS,
                        'Error calculando los dias de la liquidacion.', 'RN-214-A', P_RES);
          EXIT;
        END IF;

        PRC_VALIDAR_FECHA_DESDE_MORA(R_LIQ.LQT_FCHA_DSDE, R_LIQ.LQT_FCHA_MRA, P_RES);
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

        PRC_INSERTAR_LIQUIDACION_ADICIONAL(P_CTX, V_LIQ, V_DIFERENCIA, V_DIAS, P_RES);
        EXIT WHEN FUN_ES_ERROR(P_RES.CODIGO);

        PRC_ACTUALIZAR_VALOR_ORIGINAL(V_LIQ, V_DIFERENCIA, P_RES);
        EXIT WHEN FUN_ES_ERROR(P_RES.CODIGO);
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
      PRC_LOG('Dos aumentos de cuota el mismo dia, solicitud ' || P_CTX.ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CUOTA_AUMENTO,
                    'Error creando el registro de cuota.', 'RN-211', P_RES);
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF P_RES.CODIGO = C_ERR_INTERNO THEN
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
      PRC_LOG('INSERTAR_AUDITORIA: ' || V_MENSAJE);
      PRC_SET_ERROR(C_ERR_INTERNO, C_MSG_INTERNO, 'RN-208-B', P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_AUDITAR_LIMITE_NOVEDAD;

