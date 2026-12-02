  /* ---------------------------------------------------------------------------
     SECCION 3: validaciones de campo y calculos
     --------------------------------------------------------------------------- */

  /*
   * RN-NEW-05, RN-006, RN-008, RN-009
   * Defaults de operacion con la solicitud cargada. El canon llega completo (sin x1000); en TS un
   * canon 0 o NULL conserva el vigente. La cuota NULL es 0, la negativa conserva la vigente y 0 es valido.
   * Origen: WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) y (SES.SES_CTA_ADMNSTRCION) (fmt:L2471-L2546)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto con la solicitud cargada; se llenan canon y cuota nuevos y las referencias vigentes
   */
  PROCEDURE PRC_APLICAR_DEFAULTS_OPERACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    P_CTX.CANON_REFERENCIA := P_CTX.CANON_ACTUAL;
    P_CTX.CUOTA_REFERENCIA := NVL(P_CTX.CUOTA_ACTUAL, 0);

    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS AND NVL(P_ENTRADA.CANON, 0) = 0 THEN
      P_CTX.CANON_NUEVO := P_CTX.CANON_ACTUAL;
    ELSE
      P_CTX.CANON_NUEVO := P_ENTRADA.CANON;
    END IF;

    IF P_ENTRADA.CUOTA_ADMON IS NULL THEN
      P_CTX.CUOTA_NUEVA := 0;
    ELSIF P_ENTRADA.CUOTA_ADMON < 0 THEN
      P_CTX.CUOTA_NUEVA := NVL(P_CTX.CUOTA_ACTUAL, 0);
    ELSE
      P_CTX.CUOTA_NUEVA := P_ENTRADA.CUOTA_ADMON;
    END IF;
  END PRC_APLICAR_DEFAULTS_OPERACION;

  /*
   * RN-20-TS
   * Calcula el porcentaje de incremento de (canon + cuota) nuevos contra los vigentes y marca en el
   * contexto si supera el maximo permitido. No rechaza: la decision de aplazar se toma al final.
   * Origen: REQ 4.3 (11, 14) / 4.5.4
   * @param P_CTX contexto con canon y cuota nuevos y vigentes; se llenan PORC_INCREMENTO y SUPERA_INCREMENTO
   */
  PROCEDURE PRC_CALCULAR_INCREMENTO(P_CTX IN OUT T_CONTEXTO) IS
    V_TOTAL_VIGENTE NUMBER := NVL(P_CTX.CANON_REFERENCIA, 0) + NVL(P_CTX.CUOTA_REFERENCIA, 0);
    V_TOTAL_NUEVO   NUMBER := NVL(P_CTX.CANON_NUEVO, 0) + NVL(P_CTX.CUOTA_NUEVA, 0);
  BEGIN
    IF V_TOTAL_VIGENTE > 0 THEN
      P_CTX.PORC_INCREMENTO   := ROUND((V_TOTAL_NUEVO - V_TOTAL_VIGENTE) / V_TOTAL_VIGENTE * 100, 2);
      P_CTX.SUPERA_INCREMENTO := V_TOTAL_NUEVO > V_TOTAL_VIGENTE * (1 + C_PORC_MAX_INCREMENTO / 100);
    ELSE
      P_CTX.PORC_INCREMENTO   := 0;
      P_CTX.SUPERA_INCREMENTO := FALSE;
    END IF;
  END PRC_CALCULAR_INCREMENTO;

  /*
   * RN-038, RN-NEW-13
   * Base del estudio: canon + cuota si cuota/canon >= 0.5, si no el canon (protegido contra canon 0).
   * Si el tipo de solicitud es IN, IP, PR o AJ no se calcula: estudio de la novedad en 0 y se marca omitido.
   * Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
   * @param P_CTX contexto con canon y cuota nuevos; se llenan BASE_ESTUDIO, ESTUDIO_OMITIDO y, si se omite, ESTUDIO_NOVEDAD
   */
  PROCEDURE PRC_CALCULAR_BASE_ESTUDIO(P_CTX IN OUT T_CONTEXTO) IS
    V_CANON NUMBER := NVL(P_CTX.CANON_NUEVO, 0);
    V_CUOTA NUMBER := NVL(P_CTX.CUOTA_NUEVA, 0);
  BEGIN
    IF P_CTX.TIPO_SOLICITUD MEMBER OF C_TIPOS_SIN_ESTUDIO THEN
      P_CTX.ESTUDIO_OMITIDO := TRUE;
      P_CTX.BASE_ESTUDIO    := 0;
      P_CTX.ESTUDIO_TOTAL   := 0;
      P_CTX.ESTUDIO_NOVEDAD := 0;
      RETURN;
    END IF;

    P_CTX.ESTUDIO_OMITIDO := FALSE;
    IF V_CANON > 0 AND V_CUOTA / V_CANON >= C_RELACION_CUOTA_CANON THEN
      P_CTX.BASE_ESTUDIO := V_CUOTA + V_CANON;
    ELSE
      P_CTX.BASE_ESTUDIO := V_CANON;
    END IF;
  END PRC_CALCULAR_BASE_ESTUDIO;

  /*
   * RN-39-TAR, RN-NEW-14, RN-NEW-64
   * Lee el indicador y el valor o porcentaje de la tarifa en VLRES_ESTDIO_INVSA por sucursal,
   * compania y rango de la base. Sin rango => 1011. Las tarifas viven en datos, no en codigo.
   * Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
   * @param P_ENTRADA datos de la novedad (sucursal y compania)
   * @param P_CTX contexto con BASE_ESTUDIO; se llenan INDICADOR_TARIFA y VALOR_TARIFA
   * @param P_RES resultado; se llena con error si no existe tarifa para la base
   */
  PROCEDURE PRC_CARGAR_TARIFA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_SUCURSAL VARCHAR2(5) := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    V_CIA      VARCHAR2(2) := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);
  BEGIN
    SELECT V.VEI_INDCDOR_VLOR_PRCNTJE,
           V.VEI_VLOR_PRCNTJE_ESTDIO
      INTO P_CTX.INDICADOR_TARIFA,
           P_CTX.VALOR_TARIFA
      FROM VLRES_ESTDIO_INVSA V
     WHERE V.VEI_SUC_CDGO = V_SUCURSAL
       AND V.VEI_SUC_CIA_CDGO = V_CIA
       AND P_CTX.BASE_ESTUDIO BETWEEN V.VEI_RNGO_DSDE AND V.VEI_RNGO_HSTA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_SIN_TARIFA_ESTUDIO, 'RN-NEW-14', P_ENTRADA.TIPO_NOVEDAD);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-39-TAR', 'rangos de tarifa superpuestos');
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-39-TAR', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_CARGAR_TARIFA_ESTUDIO;

  /*
   * RN-39-IVA, RN-NEW-60
   * Lee la tasa de IVA del estudio como IMP_TASA / IMP_CADA del impuesto IVA asociado al concepto PSE,
   * para la compania INVESA, con region '0000' o la sucursal (prevalece la regional). No usa IMPUESTOS.*.
   * Sin IVA configurado => 9999.
   * Origen: REQ 4.2 (10b) / 10.2 (equivale a GenControl('PSE','42') de la forma)
   * @param P_ENTRADA datos de la novedad (sucursal y compania INVESA)
   * @param P_CTX contexto; se llena IVA_ESTUDIO como fraccion (p.ej. 0.19)
   * @param P_RES resultado; se llena con error interno si no hay IVA configurado
   */
  PROCEDURE PRC_CARGAR_IVA_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                   P_RES IN OUT T_RESULTADO) IS
    V_SUCURSAL   VARCHAR2(5) := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    V_CIA_INVSA  VARCHAR2(2) := NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT);
  BEGIN
    SELECT I.IMP_TASA / I.IMP_CADA
      INTO P_CTX.IVA_ESTUDIO
      FROM IMPSTOS I
     INNER JOIN CNCPTOS_IMPSTOS CI ON CI.CNI_CDGO_IMP = I.IMP_CDGO
     INNER JOIN CNCPTOS_RCDOS CR ON CR.CNR_CDGO = CI.CNI_CDGO
     WHERE CI.CNI_CDGO = C_CONCEPTO_ESTUDIO
       AND CI.CNI_CDGO_IMP = C_IMPUESTO_IVA
       AND CR.CNR_CDGO_CIA = V_CIA_INVSA
       AND I.IMP_CADA > 0
       AND I.IMP_REGION IN (C_REGION_NACIONAL, V_SUCURSAL)
     ORDER BY CASE WHEN I.IMP_REGION = V_SUCURSAL THEN 0 ELSE 1 END
     FETCH FIRST 1 ROW ONLY;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-39', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_CARGAR_IVA_ESTUDIO;

  /*
   * RN-039
   * Estudio total: con indicador 'S' es el porcentaje sobre la base mas su IVA; si no, el valor fijo.
   * Origen: CALCULAR_ESTUDIOS (fmt:L9393-L9528)
   * @param P_CTX contexto con BASE_ESTUDIO, INDICADOR_TARIFA, VALOR_TARIFA e IVA_ESTUDIO; se llena ESTUDIO_TOTAL
   */
  PROCEDURE PRC_CALCULAR_ESTUDIO_TOTAL(P_CTX IN OUT T_CONTEXTO) IS
    V_PORCENTAJE NUMBER;
  BEGIN
    IF P_CTX.INDICADOR_TARIFA = 'S' THEN
      V_PORCENTAJE := P_CTX.BASE_ESTUDIO * (P_CTX.VALOR_TARIFA / 100);
      P_CTX.ESTUDIO_TOTAL := ROUND(V_PORCENTAJE, 0) + ROUND(V_PORCENTAJE * P_CTX.IVA_ESTUDIO, 0);
    ELSE
      P_CTX.ESTUDIO_TOTAL := P_CTX.VALOR_TARIFA;
    END IF;
  END PRC_CALCULAR_ESTUDIO_TOTAL;

  /*
   * RN-40, RN-NEW-15
   * Cadena de calculo del estudio: base, tarifa, IVA, total y estudio de la novedad = total menos el
   * estudio acumulado de la solicitud. Diferencias de 1 a 10 valen 0; diferencias menores o iguales a 0 valen 0.
   * Origen: REQ 10.3 / CALCULAR_ESTUDIOS (fmt:L9393-L9528)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto; se llena ESTUDIO_NOVEDAD
   * @param P_RES resultado; queda con error si falla la tarifa o el IVA
   */
  PROCEDURE PRC_CALCULAR_ESTUDIO_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    V_DIFERENCIA NUMBER;
  BEGIN
    PRC_CALCULAR_BASE_ESTUDIO(P_CTX);
    IF P_CTX.ESTUDIO_OMITIDO THEN
      RETURN;
    END IF;

    PRC_CARGAR_TARIFA_ESTUDIO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      RETURN;
    END IF;

    PRC_CARGAR_IVA_ESTUDIO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
      RETURN;
    END IF;

    PRC_CALCULAR_ESTUDIO_TOTAL(P_CTX);
    V_DIFERENCIA := P_CTX.ESTUDIO_TOTAL - NVL(P_CTX.ESTUDIO_ACUMULADO, 0);
    IF V_DIFERENCIA > C_TOLERANCIA_ESTUDIO THEN
      P_CTX.ESTUDIO_NOVEDAD := V_DIFERENCIA;
    ELSE
      P_CTX.ESTUDIO_NOVEDAD := 0;
    END IF;
  END PRC_CALCULAR_ESTUDIO_NOVEDAD;

  /*
   * RN-NEW-06, RN-NEW-17, RN-NEW-18, RN-NEW-61, RN-NEW-63
   * Resuelve concepto y descuento segun el interruptor C_DESCONTAR_LIQUIDACION. Con 'S' el concepto es
   * DES y el descuento es el estudio de la novedad (se ignora lo enviado). Con 'N' el descuento NULL o
   * menor o igual a 0 se normaliza a 0 y un concepto distinto de DES, VPM o MPV queda NULL.
   * El descuento efectivo para persistir solo cuenta si el concepto es DES (ver PRC_CALCULAR_CAMPOS_SOLICITUD).
   * Origen: REQ 10.4 / 9.2 / KEY-COMMIT (fmt:L361-L829)
   * @param P_ENTRADA datos de la novedad (valor de descuento y tipo de concepto del consumidor)
   * @param P_CTX contexto con ESTUDIO_NOVEDAD; se llenan TIPO_CONCEPTO y DESCUENTO
   */
  PROCEDURE PRC_RESOLVER_DESCUENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF C_DESCONTAR_LIQUIDACION = 'S' THEN
      P_CTX.TIPO_CONCEPTO := C_CONCEPTO_DESCUENTO;
      P_CTX.DESCUENTO     := NVL(P_CTX.ESTUDIO_NOVEDAD, 0);
      RETURN;
    END IF;

    IF NVL(P_ENTRADA.VALOR_DESCUENTO, 0) <= 0 THEN
      P_CTX.DESCUENTO := 0;
    ELSE
      P_CTX.DESCUENTO := P_ENTRADA.VALOR_DESCUENTO;
    END IF;

    IF P_ENTRADA.TIPO_CONCEPTO IN (C_CONCEPTO_DESCUENTO, C_CONCEPTO_VPM, C_CONCEPTO_MPV) THEN
      P_CTX.TIPO_CONCEPTO := P_ENTRADA.TIPO_CONCEPTO;
    ELSE
      P_CTX.TIPO_CONCEPTO := NULL;
    END IF;
  END PRC_RESOLVER_DESCUENTO;

  /*
   * RN-041-VPM, RN-041-MPV, RN-041-OTRO, RN-41
   * Liquidacion segun el concepto: VPM y DES estudio menos descuento, MPV estudio mas descuento, otro
   * concepto el estudio. Una liquidacion negativa se rechaza con 1009. Con liquidacion mayor a 0 hay cobro.
   * No calcula retenciones ni LISTINSR (D-21).
   * Origen: SUMATOTAL (fmt:L9797-L9834) y REQ 4.2 (11) / 13.2
   * @param P_CTX contexto con ESTUDIO_NOVEDAD, DESCUENTO y TIPO_CONCEPTO; se llenan LIQUIDACION y HAY_COBRO
   * @param P_RES resultado; queda con error 1009 si la liquidacion es negativa
   */
  PROCEDURE PRC_CALCULAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_ESTUDIO   NUMBER := NVL(P_CTX.ESTUDIO_NOVEDAD, 0);
    V_DESCUENTO NUMBER := NVL(P_CTX.DESCUENTO, 0);
  BEGIN
    P_CTX.LIQUIDACION := CASE P_CTX.TIPO_CONCEPTO
      WHEN C_CONCEPTO_VPM        THEN V_ESTUDIO - V_DESCUENTO
      WHEN C_CONCEPTO_DESCUENTO  THEN V_ESTUDIO - V_DESCUENTO
      WHEN C_CONCEPTO_MPV        THEN V_ESTUDIO + V_DESCUENTO
      ELSE V_ESTUDIO
    END;

    IF P_CTX.LIQUIDACION < 0 THEN
      P_CTX.HAY_COBRO := FALSE;
      PRC_SET_ERROR(P_RES, C_ERR_LIQUIDACION_NEGATIVA, 'RN-41', NULL);
      RETURN;
    END IF;

    P_CTX.HAY_COBRO := P_CTX.LIQUIDACION > 0;
  END PRC_CALCULAR_LIQUIDACION;

  /*
   * RN-NEW-20, RN-NEW-34
   * Exige que la solicitud tenga arrendatarios y que todos tengan tipo de arrendatario, para poder
   * generar el resultado por arrendatario. Si no => 1010.
   * Origen: REQ 5.3.1 escenario 9 y DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
   * @param P_CTX contexto con SOLICITUD
   * @param P_RES resultado; queda con error 1010 si no hay arrendatarios o alguno no tiene tipo
   */
  PROCEDURE PRC_VALIDAR_ARRENDATARIOS(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_TOTAL     PLS_INTEGER;
    V_CON_TIPO  PLS_INTEGER;
  BEGIN
    -- PENDIENTE: confirmar con negocio el valor de ARR_ESTDO que identifica a un arrendatario vigente
    SELECT COUNT(*),
           COUNT(A.ARR_TPO_ARRNDTRIO)
      INTO V_TOTAL,
           V_CON_TIPO
      FROM ARRNDTRIOS A
     WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD;

    IF V_TOTAL = 0 OR V_CON_TIPO < V_TOTAL THEN
      PRC_SET_ERROR(P_RES, C_ERR_SIN_ARRENDATARIOS, 'RN-NEW-20', NULL);
    END IF;
  END PRC_VALIDAR_ARRENDATARIOS;

  /*
   * RN-NEW-16, RN-NEW-77
   * Obtiene el analista con ASIGNAR_ANALISTA_UNIDAD (solicitud, unidad, canon nuevo, sucursal, compania) y lo
   * deja en el contexto si difiere del actual. La unidad se deriva del analista actual (ANLSTAS y UNDDES).
   * Cualquier fallo no bloquea: se conserva el analista actual.
   * Origen: WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) (fmt:L2471-L2502)
   * @param P_ENTRADA datos de la novedad (sucursal, compania y correlacion)
   * @param P_CTX contexto con ANALISTA_ACTUAL y CANON_NUEVO; se llena ANALISTA_NUEVO
   */
  PROCEDURE PRC_REASIGNAR_ANALISTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_SUCURSAL  VARCHAR2(5) := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    V_CIA       VARCHAR2(2) := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);
    V_UNIDAD    VARCHAR2(30);
    V_ANALISTA  VARCHAR2(30);
  BEGIN
    P_CTX.ANALISTA_NUEVO := P_CTX.ANALISTA_ACTUAL;

    SELECT TO_CHAR(U.UNI_CDGO)
      INTO V_UNIDAD
      FROM ANLSTAS A
     INNER JOIN UNDDES U ON U.UNI_CDGO = A.ANA_CDGO_UNDAD
                        AND U.UNI_SUC_CDGO = A.ANA_SUC_CDGO
                        AND U.UNI_SUC_CIA_CDGO = A.ANA_SUC_CIA_CDGO
     WHERE A.ANA_CDGO = P_CTX.ANALISTA_ACTUAL
       AND A.ANA_SUC_CDGO = V_SUCURSAL
       AND A.ANA_SUC_CIA_CDGO = V_CIA;

    V_ANALISTA := ASIGNAR_ANALISTA_UNIDAD(P_CTX.SOLICITUD, V_UNIDAD, P_CTX.CANON_NUEVO, V_SUCURSAL, V_CIA);
    IF V_ANALISTA IS NOT NULL AND V_ANALISTA <> NVL(P_CTX.ANALISTA_ACTUAL, ' ') THEN
      P_CTX.ANALISTA_NUEVO := V_ANALISTA;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-16', 'sin unidad del analista');
    WHEN OTHERS THEN
      -- RN-NEW-77: la reasignacion del analista nunca bloquea la novedad
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-16', 'fallo asignando analista ' || TO_CHAR(SQLCODE));
  END PRC_REASIGNAR_ANALISTA;

  /*
   * RN-NEW-26, RN-NEW-27, RN-045, RN-NEW-28, RN-NEW-29
   * Calcula en el contexto los valores a persistir en la solicitud: SES_VLOR_FCTRA en 0 si estudio menos
   * descuento es positivo, historial de SES_DEUDA con prefijo del tipo de novedad (RPAD 4) y 'N' si
   * estudio - descuento - pagado es 0, SES_UAR nulo en 'N' y SES_USRIO_DESC si concepto DES y descuento mayor a 1.
   * VLOR_FCTRA_NUEVO NULL significa conservar el valor actual.
   * Origen: PRE-UPDATE (SES) (fmt:L1493-L1540) y REQ 10.5
   * @param P_ENTRADA datos de la novedad (tipo de novedad y usuario)
   * @param P_CTX contexto con estudio, descuento y valores actuales; se llenan los campos *_NUEVO
   */
  PROCEDURE PRC_CALCULAR_CAMPOS_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_DESCUENTO_EFECTIVO NUMBER := 0;
    V_PREFIJO            VARCHAR2(4) := RPAD(P_ENTRADA.TIPO_NOVEDAD, 4, ' ');
    V_ESTUDIO_TOTAL      NUMBER;
    V_DESCUENTO_TOTAL    NUMBER;
  BEGIN
    IF P_CTX.TIPO_CONCEPTO = C_CONCEPTO_DESCUENTO THEN
      V_DESCUENTO_EFECTIVO := NVL(P_CTX.DESCUENTO, 0);
    END IF;

    IF NVL(P_CTX.ESTUDIO_NOVEDAD, 0) - V_DESCUENTO_EFECTIVO > 0 THEN
      P_CTX.VLOR_FCTRA_NUEVO := 0;
    ELSE
      P_CTX.VLOR_FCTRA_NUEVO := NULL;
    END IF;

    IF P_CTX.DEUDA_ACTUAL IN ('N', 'S') THEN
      P_CTX.DEUDA_NUEVA := V_PREFIJO;
    ELSE
      P_CTX.DEUDA_NUEVA := SUBSTR(V_PREFIJO || P_CTX.DEUDA_ACTUAL, 1, 4000);
    END IF;

    V_ESTUDIO_TOTAL   := NVL(P_CTX.ESTUDIO_ACUMULADO, 0) + NVL(P_CTX.ESTUDIO_NOVEDAD, 0);
    V_DESCUENTO_TOTAL := NVL(P_CTX.DESCUENTO_ACUMULADO, 0) + V_DESCUENTO_EFECTIVO;
    IF V_ESTUDIO_TOTAL - V_DESCUENTO_TOTAL - NVL(P_CTX.PAGADO, 0) = 0 THEN
      P_CTX.DEUDA_NUEVA := 'N';
    END IF;

    P_CTX.UAR_NUEVO := NVL(P_CTX.UAR_ACTUAL, 'N');

    IF P_CTX.TIPO_CONCEPTO = C_CONCEPTO_DESCUENTO AND V_DESCUENTO_EFECTIVO > 1 THEN
      P_CTX.USRIO_DESC_NUEVO := P_ENTRADA.USUARIO;
    ELSE
      P_CTX.USRIO_DESC_NUEVO := NULL;
    END IF;
  END PRC_CALCULAR_CAMPOS_SOLICITUD;

  /*
   * RN-NEW-19, RN-NEW-42, RN-NEW-47, RN-NEW-48, RN-NEW-60
   * Solo con cobro: arma el texto del recibo, el codigo de cobro 70, la referencia y divide el valor en
   * base PSE = ROUND(valor / (1 + IVA/100)) e IVAS = valor - base, con el IVA de PKG_OPERACION.FUN_VALOR_IVA.
   * Las retenciones no se calculan (D-21).
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (no se usan campos propios; se conserva por contrato del diseno)
   * @param P_CTX contexto con LIQUIDACION y HAY_COBRO; se llenan TEXTO_PAGO, CODIGO_COBRO, REFERENCIA_PAGO,
   *              IVA_RECIBO, VALOR_BASE_RECIBO y VALOR_IVA_RECIBO
   */
  PROCEDURE PRC_CALCULAR_CONCEPTOS_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF NOT P_CTX.HAY_COBRO THEN
      P_CTX.VALOR_BASE_RECIBO := 0;
      P_CTX.VALOR_IVA_RECIBO  := 0;
      RETURN;
    END IF;

    P_CTX.TEXTO_PAGO      := 'Pago estudio de solicitud No. ' || TO_CHAR(P_CTX.SOLICITUD);
    P_CTX.CODIGO_COBRO    := C_CODIGO_COBRO_ESTUDIO;
    P_CTX.REFERENCIA_PAGO := RPAD(TO_CHAR(P_CTX.SOLICITUD), 10, ' ')
                             || TO_CHAR(P_CTX.FECHA_INGRESO, 'DD/MM/YYYY')
                             || TO_CHAR(NVL(P_CTX.POLIZA_EFECTIVA, P_CTX.POLIZA_ACTUAL));

    P_CTX.IVA_RECIBO        := PKG_OPERACION.FUN_VALOR_IVA;
    P_CTX.VALOR_BASE_RECIBO := ROUND(P_CTX.LIQUIDACION / (1 + P_CTX.IVA_RECIBO / 100), 0);
    P_CTX.VALOR_IVA_RECIBO  := P_CTX.LIQUIDACION - P_CTX.VALOR_BASE_RECIBO;
  END PRC_CALCULAR_CONCEPTOS_RECIBO;

  /*
   * RN-NEW-37, RN-NEW-36, RN-TS-GRP
   * Antes de eliminar el resultado anterior, carga en el contexto por arrendatario todos los subcodigos de su
   * ultimo resultado con su observacion. Marca ES_PERMITIDO = 'S' en los subcodigos 02 de la lista permitida
   * (18, 59, 121, 122) y 'N' en los demas, para copiar en AC (01), en 1020/1021/1025/1024 (permitidos) y en 1031 (todo).
   * Origen: REQ 4.5.1 / 4.5.2 / 5.2
   * @param P_CTX contexto con SOLICITUD; se llena SUBCODIGOS_PREVIOS
   */
  PROCEDURE PRC_CARGAR_RESULTADO_ANTERIOR(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE    PLS_INTEGER := 0;
    V_PERMITIDO VARCHAR2(1);
  BEGIN
    P_CTX.SUBCODIGOS_PREVIOS.DELETE;

    FOR V_FILA IN (
      SELECT A.ARR_NMRO_SLCTUD AS ARRENDATARIO,
             R.RET_CDGO_RSLTDO AS SUBCODIGO,
             R.RET_OBSRVCION   AS OBSERVACION,
             C.CRE_TPO_RSLTDO  AS TIPO_SUBCODIGO
        FROM ARRNDTRIOS A
       INNER JOIN RSLTDO_ESTDIO R ON R.RET_NMRO_SLCTUD = A.ARR_NMRO_SLCTUD
        LEFT JOIN CDGOS_RSLTDS C ON C.CRE_CDGO = R.RET_CDGO_RSLTDO
                                AND C.CRE_SUC_CDGO = R.RET_SUC_RSLTDO
                                AND C.CRE_SUC_CIA_CDGO = R.RET_SUC_CIA_CDGO
       WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD
         AND R.RET_FCHA_RSLTDO = (SELECT MAX(M.RET_FCHA_RSLTDO)
                                    FROM RSLTDO_ESTDIO M
                                   WHERE M.RET_NMRO_SLCTUD = A.ARR_NMRO_SLCTUD)
       ORDER BY A.ARR_NMRO_SLCTUD, R.RET_CDGO_RSLTDO
    ) LOOP
      IF V_FILA.TIPO_SUBCODIGO = C_TIPO_RESULTADO_APLAZADO
         AND V_FILA.SUBCODIGO MEMBER OF C_SUBCDGS_APLAZ_TS THEN
        V_PERMITIDO := 'S';
      ELSE
        V_PERMITIDO := 'N';
      END IF;

      V_INDICE := V_INDICE + 1;
      P_CTX.SUBCODIGOS_PREVIOS(V_INDICE).ARRENDATARIO := V_FILA.ARRENDATARIO;
      P_CTX.SUBCODIGOS_PREVIOS(V_INDICE).SUBCODIGO    := V_FILA.SUBCODIGO;
      P_CTX.SUBCODIGOS_PREVIOS(V_INDICE).OBSERVACION  := V_FILA.OBSERVACION;
      P_CTX.SUBCODIGOS_PREVIOS(V_INDICE).ES_PERMITIDO := V_PERMITIDO;
    END LOOP;
  END PRC_CARGAR_RESULTADO_ANTERIOR;

  /*
   * RN-NEW-75, RN-NEW-76
   * Consulta de inmobiliaria: nombre del tomador por V_JURIDICOS.RAZON_SOCIAL; si no esta, por
   * PK_TERCEROS.F_NOMBRES. Sin nombre => 1029; exito => 0; cualquier excepcion (incluye ORA-01456 de
   * F_NOMBRES en sesion de solo lectura) => 9999 con mensaje saneado.
   * Origen: REQ 8.2 / 11
   * @param P_TOMADOR tomador de la poliza colectiva (tipo y numero de identificacion)
   * @param P_INMOBILIARIA nombre de la inmobiliaria; NULL si no se encuentra
   * @param P_RES resultado de la consulta
   */
  PROCEDURE PRC_OBTENER_NOMBRE_INMOBILIARIA(P_TOMADOR IN T_TOMADOR, P_INMOBILIARIA OUT VARCHAR2,
                                            P_RES IN OUT T_RESULTADO) IS
    V_NOMBRE VARCHAR2(500);
  BEGIN
    P_INMOBILIARIA := NULL;

    -- PENDIENTE: T_TOMADOR debe declarar TIPO_IDENTIFICACION (VARCHAR2) y NUMERO_IDENTIFICACION (NUMBER)
    BEGIN
      SELECT J.RAZON_SOCIAL
        INTO V_NOMBRE
        FROM V_JURIDICOS J
       WHERE J.NUMERO_DOCUMENTO = P_TOMADOR.NUMERO_IDENTIFICACION
         AND J.TIPO_DOCUMENTO = P_TOMADOR.TIPO_IDENTIFICACION
       FETCH FIRST 1 ROW ONLY;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_NOMBRE := PK_TERCEROS.F_NOMBRES(P_TOMADOR.NUMERO_IDENTIFICACION, P_TOMADOR.TIPO_IDENTIFICACION);
    END;

    IF TRIM(V_NOMBRE) IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_SIN_INMOBILIARIA, 'RN-NEW-75', NULL);
      P_RES.MENSAJE := 'La poliza no tiene una inmobiliaria con nombre registrado.';
      RETURN;
    END IF;

    P_INMOBILIARIA := TRIM(V_NOMBRE);
    PRC_SET_OK(P_RES, C_OK, 'OK', 'RN-NEW-76');
    P_RES.MENSAJE := 'Consulta ejecutada correctamente.';
  EXCEPTION
    WHEN OTHERS THEN
      -- RN-NEW-76: toda excepcion de la consulta (incluye ORA-01456) se devuelve como error interno saneado
      P_INMOBILIARIA := NULL;
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-76', 'fallo consultando inmobiliaria ' || TO_CHAR(SQLCODE));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-76', NULL);
      P_RES.MENSAJE := 'Error interno consultando la inmobiliaria.';
  END PRC_OBTENER_NOMBRE_INMOBILIARIA;

