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
      P_CTX.EJECUTA_CAMBIO_SEGURO := TRUE;
    END IF;

    IF NOT P_CTX.EJECUTA_CAMBIO_SEGURO THEN
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_ADICIONALES = C_NO
       AND P_CTX.ENTRADA.P_VLOR_AVSDO < P_CTX.VLOR_ASEGURADO_VIGENTE THEN
      P_CTX.REQUIERE_AUMENTO := TRUE;
      PRC_AGREGAR_NOTIFICACION(C_NTF_ACTUALIZA_VALOR_MENOR,
                               'Actualizara el valor asegurado a un menor valor del que estaba.',
                               'RN-095', P_CTX);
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
      RETURN;
    END IF;
    IF NOT (P_CTX.ENTRADA.P_VLOR_AVSDO >= P_CTX.VLOR_ASEGURADO_VIGENTE) THEN
      RETURN;
    END IF;

    PRC_AGREGAR_NOTIFICACION(C_NTF_VALOR_MAYOR_ASEGURADO,
                             'El valor que esta ingresando es mayor al valor asegurado.',
                             'RN-097', P_CTX);

    V_CNSTTDO_MENSUAL := P_CTX.SVE_VLOR_CNSTTDO / NULLIF(P_CTX.SVE_PRDOS, 0);
    IF P_CTX.ENTRADA.P_VLOR_AVSDO > V_CNSTTDO_MENSUAL
       AND P_CTX.CNC_VLOR_BSE IS NULL
       AND P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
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
      RETURN;
    END IF;

    V_AVSDO_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
    IF P_CTX.SVE_VLOR_AVSDO IS NULL OR V_AVSDO_TOTAL = P_CTX.SVE_VLOR_AVSDO THEN
      RETURN;
    END IF;

    IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_SINIESTRO THEN
      PRC_SET_ERROR(C_ERR_CAMBIO_VLOR_SINIESTRO,
                    'El valor no se puede cambiar porque pertenece a un concepto de siniestro. '
                    || 'Los cambios deben hacerse por aumento de valor asegurado',
                    'RN-094', P_RES);
    ELSE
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
        PRC_AGREGAR_NOTIFICACION(C_NTF_RIESGO_NO_VIGENTE,
                                 'NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO', 'RN-NEW-05', P_CTX);
    END;

    IF V_DESDE IS NULL THEN
      RETURN;
    END IF;
    IF V_DESDE < P_CTX.ENTRADA.P_FCHA_MRA THEN
      V_DESDE := P_CTX.ENTRADA.P_FCHA_MRA;
    END IF;
    P_CTX.ENTRADA.P_FCHA_DSDE1 := V_DESDE;
    P_CTX.ENTRADA.P_FCHA_HSTA1 := ADD_MONTHS(V_DESDE, P_CTX.SVE_PRDOS) - 1;
  EXCEPTION
    WHEN E_CONEXION OR TOO_MANY_ROWS THEN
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
    P_CTX.PERIODO_SEGURO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_CTX.AVS_NMRO_PLZA,
                                                                P_CTX.AVS_CLSE_PLZA,
                                                                P_CTX.AVS_RAM_CDGO);
  EXCEPTION
    WHEN OTHERS THEN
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

    P_CTX.CERTIFICADO_AUMENTO := V_CERTIFICADO;
    P_CTX.RCH_CDGO            := TO_NUMBER(V_RECHAZO);
    P_CTX.MENSAJE_OPERACION   := SUBSTR(V_MENSAJE, 1, C_LONG_MENSAJE);
    P_CTX.MENSAJE_INFORMATIVO := SUBSTR(V_MENSAJE2, 1, C_LONG_MENSAJE);
  EXCEPTION
    WHEN VALUE_ERROR THEN
      PRC_LOG('PRC_VALIDA_MANUAL rechazo no numerico ' || V_RECHAZO);
      PRC_SET_ERROR(C_ERR_RECHAZO_NO_CATALOGADO,
                    'El codigo arrojado como error no existe. Consulte al administrador del sistema.',
                    'RN-207', P_RES);
    WHEN OTHERS THEN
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
      RETURN;
    END IF;

    SELECT RCN_TPO_CDGO, RCN_DSCRPCION
      INTO P_CTX.RCH_TPO_CDGO, P_CTX.RCH_DSCRPCION
      FROM RCHZOS_NVDDES
     WHERE RCN_CDGO     = P_CTX.RCH_CDGO
       AND RCN_RAM_CDGO = P_CTX.AVS_RAM_CDGO;

    IF P_CTX.RCH_TPO_CDGO = C_RECHAZO_ERROR THEN
      P_CTX.CAMBIO_SEGURO_FALLIDO := TRUE;
      PRC_SET_ERROR(C_ERR_AUMENTO_RECHAZADO,
                    'No se puede realizar el aumento al seguro. ' || P_CTX.RCH_DSCRPCION,
                    'RN-208-A', P_RES);
    ELSE
      P_CTX.RCH_NO_BLOQUEANTE := TRUE;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_RECHAZO_NO_CATALOGADO,
                    'El codigo arrojado como error no existe. Consulte al administrador del sistema.',
                    'RN-207', P_RES);
    WHEN E_CONEXION OR TOO_MANY_ROWS THEN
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
      P_CTX.ENTRADA.P_VLOR1 := P_CTX.ENTRADA.P_VLOR1 + P_CTX.ENTRADA.P_VLOR2;
      P_CTX.ENTRADA.P_VLOR2 := 0;

      IF P_CTX.MODO = C_MODO_GENERAR THEN
        P_CTX.ENTRADA.P_DIAS1 := NVL(P_CTX.ENTRADA.P_DIAS1, 0) + NVL(P_CTX.ENTRADA.P_DIAS2, 0);
        IF NVL(P_CTX.ENTRADA.P_VLDO, C_NO) = C_NO THEN
          IF TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD') = C_DIA_PRIMERO THEN
            P_CTX.ENTRADA.P_FCHA_DSDE1 := P_CTX.ENTRADA.P_FCHA_DSDE2;
          ELSIF P_CTX.ENTRADA.P_FCHA_DSDE1 <> P_CTX.ENTRADA.P_FCHA_DSDE2 THEN
            IF P_CTX.ENTRADA.P_FCHA_HSTA2 < P_CTX.ENTRADA.P_FCHA_DSDE1 THEN
              P_CTX.ENTRADA.P_FCHA_DSDE1 := P_CTX.ENTRADA.P_FCHA_DSDE2;
            ELSE
              P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA2;
            END IF;
          END IF;
        END IF;
      ELSE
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
      IF P_CTX.LIQUIDAR1 THEN
        P_CTX.MENOR_VLOR1 := LEAST(V_VLOR1, V_AVSDO);
      END IF;
      IF P_CTX.LIQUIDAR2 THEN
        P_CTX.MENOR_VLOR2 := LEAST(V_VLOR2, V_AVSDO);
      END IF;
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR1 THEN
      IF V_VLOR1 < V_AVSDO THEN
        P_CTX.MENOR_VLOR1 := V_VLOR1;
      ELSIF V_AMBOS THEN
        P_CTX.MENOR_VLOR1 := V_VLOR1;
      ELSE
        P_CTX.MENOR_VLOR1 := V_AVSDO;
      END IF;
    END IF;

    IF P_CTX.LIQUIDAR2 THEN
      IF V_VLOR2 < V_AVSDO THEN
        P_CTX.MENOR_VLOR2 := V_VLOR2;
      ELSIF NOT V_AMBOS THEN
        P_CTX.MENOR_VLOR2 := V_AVSDO;
      ELSIF P_CTX.MODO = C_MODO_GENERAR THEN
        P_CTX.MENOR_VLOR2 := GREATEST(V_VLOR1, V_VLOR2);
      ELSE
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
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR1
       AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA1, 'MM') = C_MES_FEBRERO
       AND F_ESBISIESTO(P_CTX.ENTRADA.P_FCHA_HSTA1) = C_SI THEN
      IF V_DIA_MORA = C_DIA_29 THEN
        P_CTX.ENTRADA.P_FCHA_HSTA1 := P_CTX.ENTRADA.P_FCHA_HSTA1 + 1;
      ELSIF V_DIA_MORA = C_DIA_30 THEN
        P_CTX.ENTRADA.P_DIAS1 := P_CTX.ENTRADA.P_DIAS1 + 1;
      END IF;
    END IF;

    IF P_CTX.LIQUIDAR2
       AND TO_CHAR(P_CTX.ENTRADA.P_FCHA_HSTA2, 'MM') = C_MES_FEBRERO
       AND F_ESBISIESTO(P_CTX.ENTRADA.P_FCHA_HSTA2) = C_SI
       AND V_DIA_MORA = C_DIA_29 THEN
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
      IF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_SET_ERROR(C_ERR_VALOR_LIQUIDAR_NO_POSITIVO, C_MSG_NO_POSITIVO, 'RN-222', P_RES);
        RETURN;
      END IF;
      P_CTX.LIQUIDAR1 := FALSE;
    ELSIF P_CTX.LIQUIDAR1 AND P_CTX.MODO = C_MODO_GENERAR
          AND P_CTX.ENTRADA.P_DIAS1 > C_MAX_DIAS_LIQUIDACION THEN
      PRC_SET_ERROR(C_ERR_MAXIMO_DIAS_LIQUIDACION, C_MSG_MAX_DIAS, 'RN-223', P_RES);
      RETURN;
    END IF;

    IF P_CTX.LIQUIDAR2 AND NVL(P_CTX.MENOR_VLOR2, 0) <= 0 THEN
      IF P_CTX.MODO = C_MODO_GENERAR THEN
        PRC_SET_ERROR(C_ERR_VALOR_LIQUIDAR_NO_POSITIVO, C_MSG_NO_POSITIVO, 'RN-222', P_RES);
        RETURN;
      END IF;
      P_CTX.LIQUIDAR2 := FALSE;
    ELSIF P_CTX.LIQUIDAR2 AND P_CTX.MODO = C_MODO_GENERAR
          AND P_CTX.ENTRADA.P_DIAS2 > C_MAX_DIAS_LIQUIDACION THEN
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
      RETURN;
    END IF;
    P_CTX.ENTRADA.P_VLOR1 := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
    P_CTX.ENTRADA.P_VLOR2 := 0;
    P_CTX.ENTRADA.P_DIAS1 := P_CTX.SVE_PRDOS * C_DIAS_MES_COMERCIAL;
  END PRC_FORZAR_PERIODO_CAMBIO;

