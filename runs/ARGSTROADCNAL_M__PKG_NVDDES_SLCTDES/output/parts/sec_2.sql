  /* ---------------------------------------------------------------------------
     SECCION 2: parametros de ambiente, carga de la solicitud y precondiciones comunes
     --------------------------------------------------------------------------- */

  -- Datos de la poliza colectiva necesarios para consultar a la inmobiliaria (tomador)
  TYPE T_TOMADOR IS RECORD (
    TIPO_POLIZA           VARCHAR2(1),
    TIPO_IDENTIFICACION   VARCHAR2(3),
    NUMERO_IDENTIFICACION NUMBER
  );

  /*
   * RN-NEW-02, RN-02, RN-NEW-08, RN-GRP, RN-NEW-07
   * Paso 0 parte A: valida tipo de novedad, solicitud, usuario, indicador de grupo empresarial y
   * DIVPOL con DIRECCION; aplica los defaults fijos de sucursal, punto de atencion, cia, cia INVESA,
   * ramo, clase y actividad. En AC el indicador de grupo se fuerza a 'N'.
   * Origen: REQ 3.1.1 A / 3.1.2 / 5.3.1 (requerimiento)
   * @param P_ENTRADA datos de la novedad; se completan los campos con default
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_APLICAR_DEFAULTS_FIJOS(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    G_CORRELACION_ID := P_ENTRADA.CORRELACION_ID;

    IF P_ENTRADA.TIPO_NOVEDAD IS NULL
       OR P_ENTRADA.TIPO_NOVEDAD NOT IN (C_NOVEDAD_AC, C_NOVEDAD_TS) THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-08', NULL);
      RETURN;
    END IF;

    IF P_ENTRADA.SOLICITUD IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_SOLICITUD_NO_EXISTE, 'RN-NEW-07', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;

    IF TRIM(P_ENTRADA.USUARIO) IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-07', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;

    P_ENTRADA.MISMO_GRUPO_EMPRESARIAL :=
      CASE WHEN P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC THEN 'N'
           ELSE NVL(P_ENTRADA.MISMO_GRUPO_EMPRESARIAL, 'N') END;
    IF P_ENTRADA.MISMO_GRUPO_EMPRESARIAL NOT IN ('S', 'N') THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-GRP', P_ENTRADA.TIPO_NOVEDAD);
      P_RES.MENSAJE := 'El indicador de mismo grupo empresarial debe ser S o N.';
      RETURN;
    END IF;

    IF TRIM(P_ENTRADA.DIRECCION) IS NOT NULL AND P_ENTRADA.DIVPOL_CODIGO IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_DIVPOL_INVALIDO, 'RN-NEW-07', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;

    P_ENTRADA.SUCURSAL       := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    P_ENTRADA.PUNTO_ATENCION := NVL(P_ENTRADA.PUNTO_ATENCION, C_PUNTO_ATENCION_DEFAULT);
    P_ENTRADA.CIA            := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);
    P_ENTRADA.CIA_INVSA      := NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT);
    P_ENTRADA.RAMO           := NVL(P_ENTRADA.RAMO, C_RAMO_DEFAULT);
    P_ENTRADA.CLASE          := NVL(P_ENTRADA.CLASE, C_CLASE_DEFAULT);
    P_ENTRADA.ACTIVIDAD      := NVL(P_ENTRADA.ACTIVIDAD, C_ACTIVIDAD_DEFAULT);

    -- Salvaguarda defensiva: punto de atencion con solo espacios
    IF TRIM(P_ENTRADA.PUNTO_ATENCION) IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_PUNTO_ATENCION_NULO, 'RN-02', P_ENTRADA.TIPO_NOVEDAD);
    END IF;
  END PRC_APLICAR_DEFAULTS_FIJOS;

  /*
   * RN-NEW-03
   * Paso 0 parte B: si CIA_TRO o AGENCIA_TRO llegan NULL los obtiene de CNVRSION_TRNDOR
   * (cia INVESA, sucursal, tipo RAR); sin fila se rechaza con 1012.
   * Origen: REQ 3.1.1 B / 5.1 (requerimiento)
   * @param P_ENTRADA datos de la novedad; se completan CIA_TRO y AGENCIA_TRO
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_DERIVAR_CONVERSION_TRONADOR(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO) IS
    V_CIA_TRONADOR     NUMBER;
    V_AGENCIA_TRONADOR NUMBER;
  BEGIN
    IF P_ENTRADA.CIA_TRO IS NOT NULL AND P_ENTRADA.AGENCIA_TRO IS NOT NULL THEN
      RETURN;
    END IF;

    SELECT C.CNT_CMPNIA_TRNDOR, C.CNT_AGNCIA_TRNDOR
      INTO V_CIA_TRONADOR, V_AGENCIA_TRONADOR
      FROM CNVRSION_TRNDOR C
     WHERE C.CNT_CMPNIA = P_ENTRADA.CIA_INVSA
       AND C.CNT_SCRSAL = P_ENTRADA.SUCURSAL
       AND C.CNT_CLSE_ASNTO = C_TIPO_CONVERSION_TRONADOR
       AND ROWNUM = 1;

    P_ENTRADA.CIA_TRO     := NVL(P_ENTRADA.CIA_TRO, V_CIA_TRONADOR);
    P_ENTRADA.AGENCIA_TRO := NVL(P_ENTRADA.AGENCIA_TRO, V_AGENCIA_TRONADOR);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-03', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_DERIVAR_CONVERSION_TRONADOR;

  /*
   * RN-NEW-04
   * Paso 0 parte C: deriva OFICINA y CIUDAD de PRMTROS (modulo 6, codigos 2 y 3, PAR_RFRNCIA, por
   * sucursal y compania) y CON_TESO de CG_REF_CODES (CONCEP_TESORERIA, RV_LOW_VALUE = cia INVESA,
   * RV_MEANING). Si no se encuentran quedan NULL y no se bloquea. Los valores enviados no se consultan.
   * Origen: REQ 3.1.1 B (requerimiento); PRE-FORM de la forma
   * @param P_ENTRADA datos de la novedad; se completan OFICINA, CIUDAD y CON_TESO
   */
  PROCEDURE PRC_DERIVAR_OFICINA_CIUDAD_TESO(P_ENTRADA IN OUT T_ENTRADA) IS
    V_REFERENCIA VARCHAR2(100);
  BEGIN
    IF P_ENTRADA.OFICINA IS NULL THEN
      BEGIN
        SELECT SUBSTR(TRIM(P.PAR_RFRNCIA), 1, 2)
          INTO P_ENTRADA.OFICINA
          FROM PRMTROS P
         WHERE P.PAR_MDLO = C_MODULO_PRMTROS
           AND P.PAR_CDGO = C_CODIGO_PRMTROS_OFICINA
           AND P.PAR_SUC_CDGO = P_ENTRADA.SUCURSAL
           AND P.PAR_SUC_CIA_CDGO = P_ENTRADA.CIA;
      EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
          P_ENTRADA.OFICINA := NULL;
      END;
    END IF;

    IF P_ENTRADA.CIUDAD IS NULL THEN
      BEGIN
        SELECT TRIM(P.PAR_RFRNCIA)
          INTO V_REFERENCIA
          FROM PRMTROS P
         WHERE P.PAR_MDLO = C_MODULO_PRMTROS
           AND P.PAR_CDGO = C_CODIGO_PRMTROS_CIUDAD
           AND P.PAR_SUC_CDGO = P_ENTRADA.SUCURSAL
           AND P.PAR_SUC_CIA_CDGO = P_ENTRADA.CIA;
        P_ENTRADA.CIUDAD := TO_NUMBER(V_REFERENCIA);
      EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS OR VALUE_ERROR THEN
          P_ENTRADA.CIUDAD := NULL;
      END;
    END IF;

    IF P_ENTRADA.CON_TESO IS NULL THEN
      BEGIN
        SELECT SUBSTR(R.RV_MEANING, 1, 10)
          INTO P_ENTRADA.CON_TESO
          FROM CG_REF_CODES R
         WHERE R.RV_DOMAIN = C_DOMINIO_CONCEP_TESORERIA
           AND R.RV_LOW_VALUE = P_ENTRADA.CIA_INVSA;
      EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
          P_ENTRADA.CON_TESO := NULL;
      END;
    END IF;
  END PRC_DERIVAR_OFICINA_CIUDAD_TESO;

  /*
   * Paso 0 del orquestador: encadena defaults fijos y derivaciones de ambiente; corta en el primer error.
   * Origen: REQ 3.1.1 (requerimiento)
   * @param P_ENTRADA datos de la novedad; se completan los campos de ambiente
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_RESOLVER_PARAMETROS_AMBIENTE(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_APLICAR_DEFAULTS_FIJOS(P_ENTRADA, P_RES);
    IF P_RES.CODIGO IS NOT NULL AND P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;

    PRC_DERIVAR_CONVERSION_TRONADOR(P_ENTRADA, P_RES);
    IF P_RES.CODIGO IS NOT NULL AND P_RES.CODIGO <> C_OK THEN
      RETURN;
    END IF;

    PRC_DERIVAR_OFICINA_CIUDAD_TESO(P_ENTRADA);
  END PRC_RESOLVER_PARAMETROS_AMBIENTE;

  /*
   * RN-NEW-09, RN-NEW-12
   * Paso 1: lee la solicitud (canon, cuota, poliza, tipo, estudio y descuento acumulados, fecha de
   * ingreso, LMI, deuda, pagado, analista) en T_CONTEXTO e inicializa las variables de trabajo:
   * concepto DES, estudio 0, descuento 0, canon y cuota de referencia redondeados.
   * Solicitud inexistente => 1001.
   * Origen: POST-QUERY (SES) (fmt:L1704-L1833); REQ 4.1 / 5.1
   * @param P_ENTRADA datos de la novedad (solicitud)
   * @param P_CTX contexto de trabajo que se llena
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_CARGAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    P_CTX.SOLICITUD := P_ENTRADA.SOLICITUD;

    SELECT S.SES_TPO_SLCTUD, S.SES_NMRO_PLZA,
           NVL(S.SES_CNON_ARRNDMNTO, 0), NVL(S.SES_CTA_ADMNSTRCION, 0),
           NVL(S.SES_VLR_ESTDIO, 0), NVL(S.SES_VLOR_DESCTO, 0),
           S.SES_FCHA_INGRSO, S.SES_LMTE_INDMNZCON, S.SES_DEUDA,
           S.SES_PGO_PGDO, S.SES_CDGO_ANLSTA, S.SES_UAR
      INTO P_CTX.TIPO_SOLICITUD, P_CTX.POLIZA_ACTUAL,
           P_CTX.CANON_ACTUAL, P_CTX.CUOTA_ACTUAL,
           P_CTX.ESTUDIO_ACUMULADO, P_CTX.DESCUENTO_ACUMULADO,
           P_CTX.FECHA_INGRESO, P_CTX.LMI, P_CTX.DEUDA_ACTUAL,
           P_CTX.PAGADO, P_CTX.ANALISTA_ACTUAL, P_CTX.UAR_ACTUAL
      FROM SLCTDES_ESTDIOS S
     WHERE S.SES_NMRO = P_ENTRADA.SOLICITUD;

    P_CTX.TIPO_CONCEPTO    := C_CONCEPTO_DESCUENTO;
    P_CTX.ESTUDIO_NOVEDAD  := 0;
    P_CTX.DESCUENTO        := 0;
    P_CTX.CANON_REFERENCIA := ROUND(P_CTX.CANON_ACTUAL, 0);
    P_CTX.CUOTA_REFERENCIA := ROUND(P_CTX.CUOTA_ACTUAL, 0);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_SOLICITUD_NO_EXISTE, 'RN-NEW-09', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_CARGAR_SOLICITUD;

  /*
   * RN-ASG
   * Paso 1-asg: si la solicitud existe en RSGOS_VGNTES (riesgo vigente) bloquea con 1027.
   * La clase y el ramo se toman de los defaults porque el procedimiento no recibe la entrada.
   * Origen: POST-QUERY (SES) (fmt:L1704-L1833); REQ 4.2 / 4.3 / 6
   * @param P_CTX contexto de trabajo con la solicitud cargada
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_VALIDAR_ASEGURABILIDAD(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_EXISTE NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM RSGOS_VGNTES R
     WHERE R.RVI_NMRO_ITEM = P_CTX.SOLICITUD
       AND R.RVI_CLSE_PLZA = C_CLASE_DEFAULT
       AND R.RVI_RAM_CDGO = C_RAMO_DEFAULT
       AND ROWNUM = 1;

    IF V_EXISTE > 0 THEN
      PRC_SET_ERROR(P_RES, C_ERR_SOLICITUD_ASEGURADA, 'RN-ASG', NULL);
    END IF;
  END PRC_VALIDAR_ASEGURABILIDAD;

  /*
   * RN-INM, RN-BRK
   * Paso 1-pol (solo TS, lo invoca la orquestacion de traslado): poliza origen 483 => 1022 y
   * brokers 1993/1994/1995 => 1023, como notificacion sin escribir.
   * Origen: REQ 4.3 (3) / 12 (requerimiento)
   * @param P_CTX contexto de trabajo con la poliza origen cargada
   * @param P_RES resultado; se llena solo si hay una notificacion
   */
  PROCEDURE PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.POLIZA_ACTUAL = C_POLIZA_INMOBILIARIA_483 THEN
      PRC_SET_ERROR(P_RES, C_NTF_POLIZA_INMOBILIARIA, 'RN-INM', C_NOVEDAD_TS);
    ELSIF P_CTX.POLIZA_ACTUAL IN (C_POLIZA_BROKER_1993, C_POLIZA_BROKER_1994, C_POLIZA_BROKER_1995) THEN
      PRC_SET_ERROR(P_RES, C_NTF_POLIZA_BROKER, 'RN-BRK', C_NOVEDAD_TS);
    END IF;
  END PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN;

  /*
   * RN-NEW-10
   * Paso 2: exige resultado de estudio previo en RSLTDO_ESTDIO (ultima fecha) de los arrendatarios de la
   * solicitud y deja en el contexto la fecha y el tipo del resultado vigente (si hay subcodigos de
   * tipo 02 en esa fecha, el tipo es 02). Sin resultado => 1013.
   * Origen: REQ 4.2 / 4.3 (requerimiento)
   * @param P_CTX contexto de trabajo; se completan FECHA_RESULTADO y TIPO_RESULTADO
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_VALIDAR_RESULTADO_PREVIO(P_CTX IN OUT T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT MAX(R.RET_FCHA_RSLTDO)
      INTO P_CTX.FECHA_RESULTADO
      FROM RSLTDO_ESTDIO R
     INNER JOIN ARRNDTRIOS A ON A.ARR_NMRO_SLCTUD = R.RET_NMRO_SLCTUD
     WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD;

    IF P_CTX.FECHA_RESULTADO IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_SIN_RESULTADO_PREVIO, 'RN-NEW-10', NULL);
      RETURN;
    END IF;

    SELECT MAX(C.CRE_TPO_RSLTDO)
      INTO P_CTX.TIPO_RESULTADO
      FROM RSLTDO_ESTDIO R
     INNER JOIN ARRNDTRIOS A ON A.ARR_NMRO_SLCTUD = R.RET_NMRO_SLCTUD
     INNER JOIN CDGOS_RSLTDS C ON C.CRE_CDGO = R.RET_CDGO_RSLTDO
                              AND C.CRE_SUC_CDGO = C_SUCURSAL_CODIGOS_RESULTADO
                              AND C.CRE_SUC_CIA_CDGO = R.RET_SUC_CIA_CDGO
     WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD
       AND R.RET_FCHA_RSLTDO = P_CTX.FECHA_RESULTADO;
  END PRC_VALIDAR_RESULTADO_PREVIO;

  /*
   * RN-003
   * Paso 3: la poliza actual (PLZAS por numero, clase y ramo de la entrada) debe estar en V, R o T;
   * deja en el contexto el estado, el tipo de poliza y la marca de factura mensual. Falla => 1003.
   * Origen: KEY-COMMIT (fmt:L361-L829); POST-QUERY (SES) (fmt:L1704-L1833)
   * @param P_ENTRADA datos de la novedad (clase y ramo)
   * @param P_CTX contexto de trabajo; se completan ESTADO_POLIZA, TIPO_POLIZA y FACTURA_MENSUAL
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_VALIDAR_POLIZA_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT P.POL_ESTADO_PLZA, P.POL_TPOPLZA, NVL(P.POL_FCTRA_MNSUAL, 'N')
      INTO P_CTX.ESTADO_POLIZA, P_CTX.TIPO_POLIZA, P_CTX.FACTURA_MENSUAL
      FROM PLZAS P
     WHERE P.POL_NMRO_PLZA = P_CTX.POLIZA_ACTUAL
       AND P.POL_CDGO_CLSE = P_ENTRADA.CLASE
       AND P.POL_RAM_CDGO = P_ENTRADA.RAMO;

    IF NOT (P_CTX.ESTADO_POLIZA MEMBER OF C_ESTADOS_POLIZA_ACTUAL) THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_NO_VIGENTE, 'RN-003', P_ENTRADA.TIPO_NOVEDAD);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_NO_VIGENTE, 'RN-003', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_VALIDAR_POLIZA_VIGENTE;

  /*
   * RN-NEW-72, RN-NEW-73, RN-NEW-74
   * Consulta de inmobiliaria: poliza no nula y > 0 (1012), existente en PLZAS por numero, clase y
   * ramo por defecto (1028) y colectiva POL_TPOPLZA = 'C' (1030); devuelve tipo y tomador de la poliza.
   * Origen: REQ 11 (requerimiento)
   * @param P_POLIZA numero de poliza a consultar
   * @param P_TOMADOR tipo de poliza y documento del tomador
   * @param P_RES resultado; se llena solo si hay un rechazo
   */
  PROCEDURE PRC_VALIDAR_POLIZA_INMOBILIARIA(P_POLIZA IN NUMBER, P_TOMADOR OUT T_TOMADOR,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_POLIZA IS NULL OR P_POLIZA <= 0 THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-72', NULL);
      P_RES.MENSAJE := 'El numero de poliza es obligatorio y debe ser mayor a cero.';
      RETURN;
    END IF;

    SELECT P.POL_TPOPLZA, P.POL_PRS_TPO_IDNTFCCION, P.POL_PRS_NMRO_IDNTFCCION
      INTO P_TOMADOR.TIPO_POLIZA, P_TOMADOR.TIPO_IDENTIFICACION, P_TOMADOR.NUMERO_IDENTIFICACION
      FROM PLZAS P
     WHERE P.POL_NMRO_PLZA = P_POLIZA
       AND P.POL_CDGO_CLSE = C_CLASE_DEFAULT
       AND P.POL_RAM_CDGO = C_RAMO_DEFAULT;

    IF P_TOMADOR.TIPO_POLIZA <> C_TIPO_POLIZA_COLECTIVA THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_NO_COLECTIVA, 'RN-NEW-74', NULL);
      P_RES.MENSAJE := 'La poliza no es colectiva; solo se consulta la inmobiliaria de polizas colectivas.';
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_CONSULTA_NO_EXISTE, 'RN-NEW-73', NULL);
      P_RES.MENSAJE := 'La poliza no existe.';
  END PRC_VALIDAR_POLIZA_INMOBILIARIA;

