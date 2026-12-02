CREATE OR REPLACE PACKAGE BODY ADMSISA.PKG_NVDDES_SLCTDES AS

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

  /* ---------------------------------------------------------------------------
     SECCION 4: validaciones especificas por novedad (AC y TS)
     --------------------------------------------------------------------------- */

  /*
   * RN-AC-APR
   * AC: el ultimo resultado de estudio debe ser tipo '01' estricto (leido por PRC_VALIDAR_RESULTADO_PREVIO).
   * Si no existe resultado previo no duplica el error: lo cubre el codigo 1013.
   * Origen: requerimiento 4.2 (6)
   * @param P_CTX contexto con el tipo del ultimo resultado (TIPO_RESULTADO)
   * @param P_RES resultado; se llena con 1026 si el ultimo resultado no es aprobado
   */
  PROCEDURE PRC_VALIDAR_AC_APROBADO(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_CTX.TIPO_RESULTADO IS NOT NULL
       AND P_CTX.TIPO_RESULTADO <> C_TIPO_RESULTADO_APROBADO THEN
      PRC_SET_ERROR(P_RES, C_ERR_AC_NO_APROBADA, 'RN-AC-APR', C_NOVEDAD_AC);
    END IF;
  END PRC_VALIDAR_AC_APROBADO;

  /*
   * RN-RAD
   * AC y TS: la radicacion (SES_FCHA_INGRSO) no debe superar C_MESES_MAX_RADICACION meses.
   * El mensaje del codigo 1018 se ajusta a la novedad.
   * Origen: requerimiento 4.2 (6-bis) / 4.3 (7)
   * @param P_ENTRADA entrada con el tipo de novedad
   * @param P_CTX contexto con la fecha de ingreso de la solicitud
   * @param P_RES resultado; se llena con 1018 si la radicacion esta vencida
   */
  PROCEDURE PRC_VALIDAR_RADICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                   P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF TRUNC(P_CTX.FECHA_INGRESO) < ADD_MONTHS(TRUNC(SYSDATE), -C_MESES_MAX_RADICACION) THEN
      PRC_SET_ERROR(P_RES, C_ERR_RADICACION_VENCIDA, 'RN-RAD', P_ENTRADA.TIPO_NOVEDAD);
    END IF;
  END PRC_VALIDAR_RADICACION;

  /*
   * RN-NEW-11, RN-06, RN-NEW-07
   * AC: la poliza destino, si llega, debe ser la poliza actual (1004); el canon es obligatorio
   * y mayor a cero, sin autocorreccion en miles (1005).
   * Origen: requerimiento 4.2 (7) y (8) / 5.1 / 3.1.1
   * @param P_ENTRADA entrada con POLIZA_DESTINO y CANON
   * @param P_CTX contexto con la poliza actual de la solicitud
   * @param P_RES resultado; se llena con 1004 o 1005 si la validacion falla
   */
  PROCEDURE PRC_VALIDAR_AC_POLIZA_CANON(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_ENTRADA.POLIZA_DESTINO IS NOT NULL
       AND P_ENTRADA.POLIZA_DESTINO <> P_CTX.POLIZA_ACTUAL THEN
      PRC_SET_ERROR(P_RES, C_ERR_AC_CAMBIO_POLIZA, 'RN-NEW-11', C_NOVEDAD_AC);
    ELSIF P_ENTRADA.CANON IS NULL OR P_ENTRADA.CANON <= 0 THEN
      PRC_SET_ERROR(P_RES, C_ERR_CANON_OBLIGATORIO, 'RN-06', C_NOVEDAD_AC);
    END IF;
  END PRC_VALIDAR_AC_POLIZA_CANON;

  /*
   * RN-APR
   * TS: toma la ultima fecha de resultado (MAX(RET_FCHA_RSLTDO)) de los arrendatarios de la solicitud,
   * cruza los subcodigos de esa fecha con CDGOS_RSLTDS (sucursal del catalogo) y permite el traslado si hay
   * algun subcodigo tipo '01' o algun tipo '02' dentro de C_SUBCDGS_APLAZ_TS. Un subcodigo sin clasificar
   * en el catalogo no permite. Sin resultado no duplica el error: lo cubre el codigo 1013.
   * Origen: requerimiento 4.3 (6) / 4.4
   * @param P_CTX contexto con la solicitud
   * @param P_RES resultado; se llena con 1017 si el resultado no permite el traslado
   */
  PROCEDURE PRC_VALIDAR_TS_APROBACION(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_HAY_RESULTADO BOOLEAN := FALSE;
    V_PERMITE       BOOLEAN := FALSE;
  BEGIN
    FOR V_FILA IN (
      SELECT R.RET_CDGO_RSLTDO AS CODIGO, C.CRE_TPO_RSLTDO AS TIPO
        FROM RSLTDO_ESTDIO R
       INNER JOIN ARRNDTRIOS A ON A.ARR_NMRO_SLCTUD = R.RET_NMRO_SLCTUD
        LEFT JOIN CDGOS_RSLTDS C ON C.CRE_CDGO = R.RET_CDGO_RSLTDO
                                AND C.CRE_SUC_CDGO = C_SUCURSAL_CODIGOS_RESULTADO
       WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD
         AND R.RET_FCHA_RSLTDO = (SELECT MAX(R2.RET_FCHA_RSLTDO)
                                    FROM RSLTDO_ESTDIO R2
                                   INNER JOIN ARRNDTRIOS A2 ON A2.ARR_NMRO_SLCTUD = R2.RET_NMRO_SLCTUD
                                   WHERE A2.ARR_SES_NMRO = P_CTX.SOLICITUD)
    ) LOOP
      V_HAY_RESULTADO := TRUE;
      IF V_FILA.TIPO = C_TIPO_RESULTADO_APROBADO
         OR (V_FILA.TIPO = C_TIPO_RESULTADO_APLAZADO AND V_FILA.CODIGO MEMBER OF C_SUBCDGS_APLAZ_TS) THEN
        V_PERMITE := TRUE;
      END IF;
    END LOOP;

    IF V_HAY_RESULTADO AND NOT V_PERMITE THEN
      PRC_SET_ERROR(P_RES, C_ERR_TS_NO_APROBADA, 'RN-APR', C_NOVEDAD_TS);
    END IF;
  END PRC_VALIDAR_TS_APROBACION;

  /*
   * RN-TRA
   * TS: cuenta los traslados completados de la solicitud en AUDTRIAS_SLCTDES (novedad 'TS'),
   * sin contar los de poliza C_POLIZA_DEFAULT; si alcanza C_MAX_TRASLADOS se rechaza (supuesto D-07).
   * Origen: requerimiento 4.3 (8)
   * @param P_CTX contexto con la solicitud
   * @param P_RES resultado; se llena con 1019 si ya alcanzo el maximo de traslados
   */
  PROCEDURE PRC_VALIDAR_TS_TRASLADOS(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_TRASLADOS NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_TRASLADOS
      FROM AUDTRIAS_SLCTDES S
     WHERE S.SLC_NMRO_SLCTUD = P_CTX.SOLICITUD
       AND TRIM(S.SLC_NVDAD) = C_NOVEDAD_TS
       AND S.SLC_NMRO_PLZA <> C_POLIZA_DEFAULT;

    IF V_TRASLADOS >= C_MAX_TRASLADOS THEN
      PRC_SET_ERROR(P_RES, C_ERR_MAX_TRASLADOS, 'RN-TRA', C_NOVEDAD_TS);
    END IF;
  END PRC_VALIDAR_TS_TRASLADOS;

  /*
   * RN-016, RN-017, RN-NEW-07
   * TS: la poliza destino es obligatoria y debe existir en PLZAS por numero, clase y ramo (1007);
   * debe estar vigente, estado V o T (1008). Deja en el contexto tomador, estado y factura mensual del destino.
   * Origen: WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) (fmt:L2102-L2125)
   * @param P_ENTRADA entrada con POLIZA_DESTINO, CLASE y RAMO
   * @param P_CTX contexto; se llenan DESTINO_TOMADOR, DESTINO_ESTADO y DESTINO_FACTURA_MENSUAL
   * @param P_RES resultado; se llena con 1007 o 1008 si la validacion falla
   */
  PROCEDURE PRC_VALIDAR_TS_POLIZA_DESTINO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_NOMBRE_TOMADOR VARCHAR2(500);
  BEGIN
    IF P_ENTRADA.POLIZA_DESTINO IS NULL THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_DESTINO, 'RN-NEW-07', C_NOVEDAD_TS);
      RETURN;
    END IF;

    BEGIN
      SELECT PK_TERCEROS.F_NOMBRES(P.POL_PRS_NMRO_IDNTFCCION, P.POL_PRS_TPO_IDNTFCCION),
             P.POL_ESTADO_PLZA,
             NVL(P.POL_FCTRA_MNSUAL, 'N')
        INTO V_NOMBRE_TOMADOR, P_CTX.DESTINO_ESTADO, P_CTX.DESTINO_FACTURA_MENSUAL
        FROM PLZAS P
       WHERE P.POL_NMRO_PLZA = P_ENTRADA.POLIZA_DESTINO
         AND P.POL_CDGO_CLSE = P_ENTRADA.CLASE
         AND P.POL_RAM_CDGO  = P_ENTRADA.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_RES, C_ERR_POLIZA_DESTINO, 'RN-016', C_NOVEDAD_TS);
        RETURN;
    END;

    P_CTX.DESTINO_TOMADOR := SUBSTR(V_NOMBRE_TOMADOR, 1, 30);
    IF P_CTX.DESTINO_ESTADO NOT MEMBER OF C_ESTADOS_POLIZA_DESTINO THEN
      PRC_SET_ERROR(P_RES, C_ERR_POLIZA_DESTINO_NO_VIGENTE, 'RN-017', C_NOVEDAD_TS);
    END IF;
  END PRC_VALIDAR_TS_POLIZA_DESTINO;

  /*
   * RN-NEW-21
   * TS con DIRECCION: estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estandar NULL => 1014) y valida
   * la ciudad por CODIGO_CODAZZI en DIVISION_POLITICAS (ausente o inexistente => 1015, decision D-11).
   * Deja la direccion estandarizada en el contexto. Sin DIRECCION no valida ni modifica nada.
   * Origen: requerimiento 4.3 (13) / 8.2
   * @param P_ENTRADA entrada con DIRECCION y DIVPOL_CODIGO
   * @param P_CTX contexto; se llenan DIRECCION_ESTANDAR y DIRECCION_VALIDA
   * @param P_RES resultado; se llena con 1014 o 1015 si la validacion falla
   */
  PROCEDURE PRC_VALIDAR_TS_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_ESTANDAR  VARCHAR2(4000);
    V_MENSAJE   VARCHAR2(4000);
    V_CODIGO    NUMBER;
    V_CIUDADES  NUMBER := 0;
  BEGIN
    IF P_ENTRADA.DIRECCION IS NULL THEN
      RETURN;
    END IF;

    P_CTX.DIRECCION_VALIDA := FALSE;
    PK_TERCEROS.PRC_VALIDAR_DIRECCION(P_ENTRADA.DIRECCION, V_ESTANDAR, V_MENSAJE, V_CODIGO);
    IF V_ESTANDAR IS NULL OR LENGTH(V_ESTANDAR) > C_MAX_LONG_DESCRIPCION THEN
      PRC_SET_ERROR(P_RES, C_ERR_DIRECCION_FORMATO, 'RN-NEW-21', C_NOVEDAD_TS);
      RETURN;
    END IF;

    IF P_ENTRADA.DIVPOL_CODIGO IS NOT NULL THEN
      SELECT COUNT(*)
        INTO V_CIUDADES
        FROM DIVISION_POLITICAS D
       WHERE D.CODIGO_CODAZZI = P_ENTRADA.DIVPOL_CODIGO
         AND ROWNUM = 1;
    END IF;
    IF V_CIUDADES = 0 THEN
      PRC_SET_ERROR(P_RES, C_ERR_DIVPOL_INVALIDO, 'RN-NEW-21', C_NOVEDAD_TS);
      RETURN;
    END IF;

    P_CTX.DIRECCION_ESTANDAR := V_ESTANDAR;
    P_CTX.DIRECCION_VALIDA   := TRUE;
  END PRC_VALIDAR_TS_DIRECCION;

  /*
   * RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-22
   * Con los rechazos ya descartados, decide el aplazamiento: incremento > 20% (AC y TS: 1020), solo LMI > 0
   * (TS: 1021) o ambos (TS: 1025). Deja en el contexto el codigo, el resultado 02 y los subcodigos 190/191;
   * en TS agrega los subcodigos permitidos (ES_PERMITIDO = 'S') del resultado previo. Prevalece aunque el
   * indicador de grupo sea 'S' u origen 999. Sin aplazamiento no modifica nada.
   * Origen: requerimiento 4.2 (9) / 4.3 (11, 14) / 4.5.3
   * @param P_ENTRADA entrada con el tipo de novedad
   * @param P_CTX contexto; se llenan CODIGO_DECISION, ESTADO_DECISION, TIPO_RESULTADO_NUEVO,
   *              COPIAR_RESULTADO y SUBCODIGOS_NUEVOS
   * @param P_RES resultado; se llena con 1020, 1021 o 1025 si corresponde aplazar
   */
  PROCEDURE PRC_CONSOLIDAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_ES_TS    BOOLEAN := (P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS);
    V_SUPERA   BOOLEAN := NVL(P_CTX.SUPERA_INCREMENTO, FALSE);
    V_HAY_LMI  BOOLEAN := V_ES_TS AND NVL(P_CTX.LMI, 0) > 0;
    V_CODIGO   PLS_INTEGER;
    V_REGLA    VARCHAR2(30);
    V_VISTOS   T_TAB_NUMEROS;
    V_I        PLS_INTEGER;
  BEGIN
    IF NOT V_SUPERA AND NOT V_HAY_LMI THEN
      RETURN;
    END IF;

    IF V_SUPERA AND V_HAY_LMI THEN
      V_CODIGO := C_APLZ_INCREMENTO_LMI;
      V_REGLA  := 'RN-20-LMI';
    ELSIF V_SUPERA THEN
      V_CODIGO := C_APLZ_INCREMENTO_20;
      V_REGLA  := 'RN-20';
    ELSE
      V_CODIGO := C_APLZ_LMI;
      V_REGLA  := 'RN-LMI';
    END IF;

    P_CTX.CODIGO_DECISION      := V_CODIGO;
    P_CTX.ESTADO_DECISION      := 'APLAZADO';
    P_CTX.TIPO_RESULTADO_NUEVO := C_TIPO_RESULTADO_APLAZADO;
    P_CTX.COPIAR_RESULTADO     := FALSE;
    P_CTX.SUBCODIGOS_NUEVOS.DELETE;
    IF V_SUPERA THEN
      P_CTX.SUBCODIGOS_NUEVOS(P_CTX.SUBCODIGOS_NUEVOS.COUNT + 1) := C_SUBCDGO_INCREMENTO;
    END IF;
    IF V_HAY_LMI THEN
      P_CTX.SUBCODIGOS_NUEVOS(P_CTX.SUBCODIGOS_NUEVOS.COUNT + 1) := C_SUBCDGO_LMI;
    END IF;

    IF V_ES_TS THEN
      V_I := P_CTX.SUBCODIGOS_PREVIOS.FIRST;
      WHILE V_I IS NOT NULL LOOP
        IF P_CTX.SUBCODIGOS_PREVIOS(V_I).ES_PERMITIDO = 'S'
           AND NOT V_VISTOS.EXISTS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) THEN
          V_VISTOS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) := 1;
          P_CTX.SUBCODIGOS_NUEVOS(P_CTX.SUBCODIGOS_NUEVOS.COUNT + 1) := P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO;
        END IF;
        V_I := P_CTX.SUBCODIGOS_PREVIOS.NEXT(V_I);
      END LOOP;
    END IF;

    PRC_SET_ERROR(P_RES, V_CODIGO, V_REGLA, P_ENTRADA.TIPO_NOVEDAD);
    IF NOT V_ES_TS THEN
      P_RES.MENSAJE := 'El incremento de canon + administracion supera el ' || TO_CHAR(C_PORC_MAX_INCREMENTO)
        || '% (' || TO_CHAR(ROUND(P_CTX.PORC_INCREMENTO, 2), 'FM990D00', 'NLS_NUMERIC_CHARACTERS='',.''')
        || '%). La solicitud queda aplazada para reestudio por el area de analisis.';
    END IF;
  END PRC_CONSOLIDAR_APLAZAMIENTO;

  /*
   * RN-TS-GRP, RN-TS-OK, RN-NEW-22
   * Si el TS paso todas las validaciones decide el resultado: con MISMO_GRUPO_EMPRESARIAL = 'S' o poliza
   * origen C_POLIZA_DEFAULT conserva el resultado vigente (1031; APROBADO si es 01, APLAZADO si es 02, sin
   * subcodigo 189); en otro caso graba el resultado 02-189 mas los subcodigos permitidos (1024, APLAZADO,
   * categoria OK). Deja la decision en el contexto.
   * Origen: requerimiento 4.5.2 / 4.5.4 / 5.2
   * @param P_ENTRADA entrada con MISMO_GRUPO_EMPRESARIAL
   * @param P_CTX contexto; se llenan CODIGO_DECISION, ESTADO_DECISION, TIPO_RESULTADO_NUEVO,
   *              COPIAR_RESULTADO y SUBCODIGOS_NUEVOS
   */
  PROCEDURE PRC_DETERMINAR_RESULTADO_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_VISTOS T_TAB_NUMEROS;
    V_I      PLS_INTEGER;
  BEGIN
    P_CTX.SUBCODIGOS_NUEVOS.DELETE;

    IF NVL(P_ENTRADA.MISMO_GRUPO_EMPRESARIAL, 'N') = 'S' OR P_CTX.POLIZA_ACTUAL = C_POLIZA_DEFAULT THEN
      P_CTX.CODIGO_DECISION      := C_OK_TRASLADO_CONSERVA;
      P_CTX.ESTADO_DECISION      := CASE WHEN P_CTX.TIPO_RESULTADO = C_TIPO_RESULTADO_APROBADO
                                         THEN 'APROBADO' ELSE 'APLAZADO' END;
      P_CTX.TIPO_RESULTADO_NUEVO := P_CTX.TIPO_RESULTADO;
      P_CTX.COPIAR_RESULTADO     := TRUE;
      RETURN;
    END IF;

    P_CTX.CODIGO_DECISION      := C_APLZ_TRASLADO_EJECUTADO;
    P_CTX.ESTADO_DECISION      := 'APLAZADO';
    P_CTX.TIPO_RESULTADO_NUEVO := C_TIPO_RESULTADO_APLAZADO;
    P_CTX.COPIAR_RESULTADO     := FALSE;
    P_CTX.SUBCODIGOS_NUEVOS(1) := C_SUBCDGO_TRASLADO_OK;

    V_I := P_CTX.SUBCODIGOS_PREVIOS.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.SUBCODIGOS_PREVIOS(V_I).ES_PERMITIDO = 'S'
         AND NOT V_VISTOS.EXISTS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) THEN
        V_VISTOS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) := 1;
        P_CTX.SUBCODIGOS_NUEVOS(P_CTX.SUBCODIGOS_NUEVOS.COUNT + 1) := P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO;
      END IF;
      V_I := P_CTX.SUBCODIGOS_PREVIOS.NEXT(V_I);
    END LOOP;
  END PRC_DETERMINAR_RESULTADO_TS;

  /* ---------------------------------------------------------------------------
     SECCION 5: ejecucion y persistencia (sin COMMIT; la transaccion la cierra la orquestacion)
     --------------------------------------------------------------------------- */

  /*
   * RN-NEW-30, RN-NEW-23, RN-005, RN-NEW-24, RN-NEW-25
   * Un UPDATE de SLCTDES_ESTDIOS con canon, cuota, poliza destino (solo TS), analista, tipo de
   * solicitud (salvo PR/IN/IP/AJ), estudio y descuento acumulados, factura, deuda, UAR y auditoria.
   * No inserta auditoria (la hacen los triggers) ni hace COMMIT. Si no actualiza filas lanza
   * NO_DATA_FOUND para que la orquestacion lo convierta en 9999.
   * Origen: PRE-UPDATE (SES) (fmt:L1493-L1540) y commit implicito del bloque SES
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto con los valores calculados de la novedad
   */
  PROCEDURE PRC_ACTUALIZAR_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO) IS
    V_TIPO_SOLICITUD  SLCTDES_ESTDIOS.SES_TPO_SLCTUD%TYPE;
    V_POLIZA_DESTINO  NUMBER;
    V_DESCUENTO_SUMAR NUMBER;
  BEGIN
    IF P_CTX.TIPO_SOLICITUD MEMBER OF C_TIPOS_SIN_ESTUDIO THEN
      V_TIPO_SOLICITUD := P_CTX.TIPO_SOLICITUD;
    ELSE
      V_TIPO_SOLICITUD := P_ENTRADA.TIPO_NOVEDAD;
    END IF;

    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS THEN
      V_POLIZA_DESTINO := NVL(P_CTX.POLIZA_EFECTIVA, P_ENTRADA.POLIZA_DESTINO);
    END IF;

    IF P_CTX.TIPO_CONCEPTO = C_CONCEPTO_DESCUENTO THEN
      V_DESCUENTO_SUMAR := NVL(P_CTX.DESCUENTO, 0);
    END IF;

    UPDATE SLCTDES_ESTDIOS S
       SET S.SES_CNON_ARRNDMNTO  = NVL(P_CTX.CANON_NUEVO, S.SES_CNON_ARRNDMNTO),
           S.SES_CTA_ADMNSTRCION = NVL(P_CTX.CUOTA_NUEVA, S.SES_CTA_ADMNSTRCION),
           S.SES_NMRO_PLZA       = NVL(V_POLIZA_DESTINO, S.SES_NMRO_PLZA),
           S.SES_CDGO_ANLSTA     = NVL(P_CTX.ANALISTA_NUEVO, S.SES_CDGO_ANLSTA),
           S.SES_TPO_SLCTUD      = V_TIPO_SOLICITUD,
           S.SES_VLR_ESTDIO      = S.SES_VLR_ESTDIO + NVL(P_CTX.ESTUDIO_NOVEDAD, 0),
           S.SES_VLOR_DESCTO     = CASE WHEN V_DESCUENTO_SUMAR IS NULL THEN S.SES_VLOR_DESCTO
                                        ELSE NVL(S.SES_VLOR_DESCTO, 0) + V_DESCUENTO_SUMAR END,
           S.SES_VLOR_FCTRA      = NVL(P_CTX.VLOR_FCTRA_NUEVO, S.SES_VLOR_FCTRA),
           S.SES_DEUDA           = NVL(P_CTX.DEUDA_NUEVA, S.SES_DEUDA),
           S.SES_UAR             = NVL(P_CTX.UAR_NUEVO, S.SES_UAR),
           S.SES_USRIO_DESC      = NVL(P_CTX.USRIO_DESC_NUEVO, S.SES_USRIO_DESC),
           S.SES_USRIO           = P_ENTRADA.USUARIO,
           S.SES_FCHA_ACTLZCION  = SYSDATE
     WHERE S.SES_NMRO = P_ENTRADA.SOLICITUD;

    IF SQL%ROWCOUNT = 0 THEN
      RAISE NO_DATA_FOUND;
    END IF;
  END PRC_ACTUALIZAR_SOLICITUD;

  /*
   * RN-NEW-31
   * TS con direccion valida: MERGE en DIRECCIONES (tipo inmueble) con la direccion estandarizada,
   * el codigo de division politica y el telefono; el trigger de DIRECCIONES graba el historial.
   * Sin direccion valida o sin DIVPOL_CODIGO no hace nada.
   * Origen: REQ 3.1 / 3.3.2 (requerimiento)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto con la direccion estandarizada
   */
  PROCEDURE PRC_ACTUALIZAR_DIRECCION(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO) IS
    C_TIPO_DIRECCION_INMUEBLE CONSTANT VARCHAR2(1) := 'E';
  BEGIN
    IF P_ENTRADA.TIPO_NOVEDAD <> C_NOVEDAD_TS
       OR P_CTX.DIRECCION_VALIDA IS NULL
       OR NOT P_CTX.DIRECCION_VALIDA
       OR P_ENTRADA.DIVPOL_CODIGO IS NULL THEN
      RETURN;
    END IF;

    MERGE INTO DIRECCIONES D
    USING (SELECT P_ENTRADA.SOLICITUD AS SOLICITUD FROM DUAL) O
       ON (D.DI_SOLICITUD = O.SOLICITUD AND D.DI_TPO_DRCCION = C_TIPO_DIRECCION_INMUEBLE)
     WHEN MATCHED THEN UPDATE
          SET D.DI_DIRECCION      = P_CTX.DIRECCION_ESTANDAR,
              D.DI_DIVPOL_CODIGO  = P_ENTRADA.DIVPOL_CODIGO,
              D.DI_TLFNO          = NVL(P_ENTRADA.TELEFONO, D.DI_TLFNO),
              D.DI_USRIO          = P_ENTRADA.USUARIO,
              D.DI_FCHA_MDFCCION  = SYSDATE
     WHEN NOT MATCHED THEN INSERT
          (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO,
           DI_USRIO, DI_FCHA_MDFCCION, DI_TLFNO)
          VALUES
          (O.SOLICITUD, C_TIPO_DIRECCION_INMUEBLE, P_CTX.DIRECCION_ESTANDAR, P_ENTRADA.DIVPOL_CODIGO,
           P_ENTRADA.USUARIO, SYSDATE, P_ENTRADA.TELEFONO);
  END PRC_ACTUALIZAR_DIRECCION;

  /*
   * RN-NEW-32, RN-NEW-33, RN-NEW-35
   * Reestudio por arrendatario vigente: marca SES_TPO_SLCTUD = 'RE' (salvo PR/IN/IP/AJ) e inserta el
   * resultado provisional 'P' en RSLTDOS_ARRNDTRIOS con el tipo de estudio de la novedad y el punto
   * de atencion. Fallo o cero filas insertadas => 9999 sin exponer SQLERRM (solo al log).
   * Origen: DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448) y KEY-COMMIT (fmt:L361-L829)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto con el analista y el tipo de solicitud original
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_REGISTRAR_REESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
    C_ARR_VIGENTE CONSTANT VARCHAR2(1) := 'V';
    V_FECHA       DATE := SYSDATE;
    V_ANALISTA    VARCHAR2(30) := NVL(P_CTX.ANALISTA_NUEVO, P_CTX.ANALISTA_ACTUAL);
  BEGIN
    IF NOT (P_CTX.TIPO_SOLICITUD MEMBER OF C_TIPOS_SIN_ESTUDIO) THEN
      UPDATE SLCTDES_ESTDIOS S
         SET S.SES_TPO_SLCTUD = C_TIPO_SOLICITUD_REESTUDIO
       WHERE S.SES_NMRO = P_ENTRADA.SOLICITUD;
    END IF;

    INSERT INTO RSLTDOS_ARRNDTRIOS
      (REA_NMRO_SLCTUD, REA_FCHA_RSLTDO, REA_TPO_ESTDIO, REA_TPO_RSLTDO, REA_FCHA_ENTRGA,
       REA_CDGO_ANLSTA, REA_USRIO, REA_FCHA_ACTLZCION, REA_PUNTO_ATENCION)
    SELECT A.ARR_NMRO_SLCTUD, V_FECHA, P_ENTRADA.TIPO_NOVEDAD, C_MARCA_PROVISIONAL, SYSDATE,
           V_ANALISTA, P_ENTRADA.USUARIO, SYSDATE,
           NVL(P_ENTRADA.PUNTO_ATENCION, C_PUNTO_ATENCION_DEFAULT)
      FROM ARRNDTRIOS A
     WHERE A.ARR_SES_NMRO = P_ENTRADA.SOLICITUD
       AND A.ARR_ESTDO    = C_ARR_VIGENTE;

    IF SQL%ROWCOUNT = 0 THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-35', 'reestudio sin filas');
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-35', P_ENTRADA.TIPO_NOVEDAD);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-35', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-35', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_REGISTRAR_REESTUDIO;

  /*
   * RN-NEW-38, RN-NEW-32
   * Marca el resultado provisional de cada arrendatario vigente como 'D' con analista '999',
   * cerrando la solicitud. Si no hay provisionales lanza NO_DATA_FOUND (la orquestacion lo
   * convierte en 9999).
   * Origen: REQ 9.3 / 5.2 (requerimiento)
   * @param P_CTX contexto con la solicitud
   * @param P_ENTRADA datos de la novedad (usuario)
   */
  PROCEDURE PRC_MARCAR_RESULTADO_DEFINITIVO(P_CTX IN T_CONTEXTO, P_ENTRADA IN T_ENTRADA) IS
    C_ARR_VIGENTE CONSTANT VARCHAR2(1) := 'V';
  BEGIN
    UPDATE RSLTDOS_ARRNDTRIOS R
       SET R.REA_TPO_RSLTDO     = C_MARCA_DEFINITIVO,
           R.REA_CDGO_ANLSTA    = C_ANALISTA_DEFINITIVO,
           R.REA_USRIO          = P_ENTRADA.USUARIO,
           R.REA_FCHA_ACTLZCION = SYSDATE
     WHERE R.REA_TPO_RSLTDO = C_MARCA_PROVISIONAL
       AND R.REA_NMRO_SLCTUD IN (SELECT A.ARR_NMRO_SLCTUD
                                   FROM ARRNDTRIOS A
                                  WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD
                                    AND A.ARR_ESTDO    = C_ARR_VIGENTE);

    IF SQL%ROWCOUNT = 0 THEN
      RAISE NO_DATA_FOUND;
    END IF;
  END PRC_MARCAR_RESULTADO_DEFINITIVO;

  /*
   * RN-NEW-32
   * Elimina el resultado anterior (RSLTDO_ESTDIO) de los arrendatarios vigentes. El resultado
   * anterior ya fue cargado al contexto por la seccion 3, antes de llamar a este procedimiento.
   * Origen: REQ 5.2 / 7.3 (requerimiento)
   * @param P_CTX contexto con la solicitud
   */
  PROCEDURE PRC_ELIMINAR_RESULTADO_ANTERIOR(P_CTX IN T_CONTEXTO) IS
    C_ARR_VIGENTE CONSTANT VARCHAR2(1) := 'V';
  BEGIN
    DELETE FROM RSLTDO_ESTDIO R
     WHERE R.RET_NMRO_SLCTUD IN (SELECT A.ARR_NMRO_SLCTUD
                                   FROM ARRNDTRIOS A
                                  WHERE A.ARR_SES_NMRO = P_CTX.SOLICITUD
                                    AND A.ARR_ESTDO    = C_ARR_VIGENTE);
  END PRC_ELIMINAR_RESULTADO_ANTERIOR;

  /*
   * RN-NEW-36, RN-NEW-37, RN-TS-OK, RN-TS-GRP, RN-NEW-32
   * Inserta por arrendatario vigente el resultado definitivo y sus subcodigos en RSLTDO_ESTDIO:
   * AC y 1031 copian exactamente los subcodigos del ultimo resultado; los aplazamientos y el 1024
   * insertan los subcodigos nuevos (189/190/191) mas los permitidos previos, sin duplicar. Un
   * arrendatario sin resultado previo usa el del arrendatario principal. Sin filas => 9999.
   * Origen: REQ 3.3.1 / 4.5 / 5.2 (requerimiento)
   * @param P_CTX contexto con subcodigos nuevos, previos y tipo de resultado
   * @param P_ENTRADA datos de la novedad
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_INSERTAR_RESULTADO_NUEVO(P_CTX IN T_CONTEXTO, P_ENTRADA IN T_ENTRADA,
                                         P_RES IN OUT T_RESULTADO) IS
    TYPE T_CONJUNTO IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    C_ARR_VIGENTE   CONSTANT VARCHAR2(1) := 'V';
    C_ARR_PRINCIPAL CONSTANT VARCHAR2(1) := 'P';
    C_PERMITIDO     CONSTANT VARCHAR2(1) := 'S';
    V_CIA           VARCHAR2(2) := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);
    V_COPIA_EXACTA  BOOLEAN := FALSE;
    V_PRINCIPAL     NUMBER;
    V_FECHA         DATE;
    V_INSERTADOS    PLS_INTEGER := 0;
    V_USADOS        T_CONJUNTO;
    V_INDICE        PLS_INTEGER;
    V_I             PLS_INTEGER;
    V_PEND          T_TAB_SUBCODIGOS_ARR;
    V_FILA          T_SUBCODIGO_ARR;
    V_ORIGEN        NUMBER;
    V_TIENE_PROPIOS BOOLEAN;
    E_SIN_RESULTADO EXCEPTION;
  BEGIN
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC OR P_CTX.COPIAR_RESULTADO THEN
      V_COPIA_EXACTA := TRUE;
    END IF;

    BEGIN
      SELECT A.ARR_NMRO_SLCTUD INTO V_PRINCIPAL
        FROM ARRNDTRIOS A
       WHERE A.ARR_SES_NMRO      = P_ENTRADA.SOLICITUD
         AND A.ARR_TPO_ARRNDTRIO = C_ARR_PRINCIPAL
         AND A.ARR_ESTDO         = C_ARR_VIGENTE
       ORDER BY A.ARR_NMRO_SLCTUD
       FETCH FIRST 1 ROW ONLY;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_PRINCIPAL := NULL;
    END;

    FOR R_ARR IN (SELECT A.ARR_NMRO_SLCTUD
                    FROM ARRNDTRIOS A
                   WHERE A.ARR_SES_NMRO = P_ENTRADA.SOLICITUD
                     AND A.ARR_ESTDO    = C_ARR_VIGENTE
                   ORDER BY A.ARR_NMRO_SLCTUD) LOOP
      SELECT MAX(R.REA_FCHA_RSLTDO) INTO V_FECHA
        FROM RSLTDOS_ARRNDTRIOS R
       WHERE R.REA_NMRO_SLCTUD = R_ARR.ARR_NMRO_SLCTUD
         AND R.REA_TPO_RSLTDO  = C_MARCA_DEFINITIVO;
      IF V_FECHA IS NULL THEN
        RAISE E_SIN_RESULTADO;
      END IF;

      V_USADOS.DELETE;
      V_PEND.DELETE;
      V_ORIGEN := R_ARR.ARR_NMRO_SLCTUD;

      IF V_COPIA_EXACTA THEN
        V_TIENE_PROPIOS := FALSE;
        V_I := P_CTX.SUBCODIGOS_PREVIOS.FIRST;
        WHILE V_I IS NOT NULL AND NOT V_TIENE_PROPIOS LOOP
          V_TIENE_PROPIOS := P_CTX.SUBCODIGOS_PREVIOS(V_I).ARRENDATARIO = R_ARR.ARR_NMRO_SLCTUD;
          V_I := P_CTX.SUBCODIGOS_PREVIOS.NEXT(V_I);
        END LOOP;
        IF NOT V_TIENE_PROPIOS THEN
          V_ORIGEN := V_PRINCIPAL;
        END IF;
      ELSE
        V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.FIRST;
        WHILE V_INDICE IS NOT NULL LOOP
          IF NOT V_USADOS.EXISTS(P_CTX.SUBCODIGOS_NUEVOS(V_INDICE)) THEN
            V_FILA.ARRENDATARIO := R_ARR.ARR_NMRO_SLCTUD;
            V_FILA.SUBCODIGO    := P_CTX.SUBCODIGOS_NUEVOS(V_INDICE);
            V_FILA.OBSERVACION  := NULL;
            V_FILA.ES_PERMITIDO := NULL;
            V_PEND(V_PEND.COUNT + 1) := V_FILA;
            V_USADOS(V_FILA.SUBCODIGO) := TRUE;
          END IF;
          V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.NEXT(V_INDICE);
        END LOOP;
      END IF;

      V_I := P_CTX.SUBCODIGOS_PREVIOS.FIRST;
      WHILE V_I IS NOT NULL LOOP
        IF P_CTX.SUBCODIGOS_PREVIOS(V_I).ARRENDATARIO = V_ORIGEN
           AND (V_COPIA_EXACTA OR P_CTX.SUBCODIGOS_PREVIOS(V_I).ES_PERMITIDO = C_PERMITIDO)
           AND NOT V_USADOS.EXISTS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) THEN
          V_PEND(V_PEND.COUNT + 1) := P_CTX.SUBCODIGOS_PREVIOS(V_I);
          V_USADOS(P_CTX.SUBCODIGOS_PREVIOS(V_I).SUBCODIGO) := TRUE;
        END IF;
        V_I := P_CTX.SUBCODIGOS_PREVIOS.NEXT(V_I);
      END LOOP;

      V_INDICE := V_PEND.FIRST;
      WHILE V_INDICE IS NOT NULL LOOP
        INSERT INTO RSLTDO_ESTDIO
          (RET_NMRO_SLCTUD, RET_FCHA_RSLTDO, RET_CDGO_RSLTDO, RET_SUC_RSLTDO, RET_SUC_CIA_CDGO,
           RET_OBSRVCION, RET_USRIO, RET_FCHA_ACTLZCION)
        VALUES
          (R_ARR.ARR_NMRO_SLCTUD, V_FECHA, V_PEND(V_INDICE).SUBCODIGO, C_SUCURSAL_CODIGOS_RESULTADO,
           V_CIA, V_PEND(V_INDICE).OBSERVACION, P_ENTRADA.USUARIO, SYSDATE);
        V_INSERTADOS := V_INSERTADOS + 1;
        V_INDICE := V_PEND.NEXT(V_INDICE);
      END LOOP;
    END LOOP;

    IF V_INSERTADOS = 0 THEN
      RAISE E_SIN_RESULTADO;
    END IF;
    PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-36',
            'tipo=' || P_CTX.TIPO_RESULTADO_NUEVO || ' filas=' || TO_CHAR(V_INSERTADOS));
  EXCEPTION
    WHEN E_SIN_RESULTADO THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-32', 'sin cabecera o sin subcodigos');
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-32', P_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-32', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-32', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_INSERTAR_RESULTADO_NUEVO;

  /*
   * RN-01
   * Solo con cobro: valida la conexion con Tronador consultando VALIDA_CONTRON (DB link).
   * ORA-03114 o cualquier falla de la consulta => 2001. El llamador lo invoca solo si hay cobro.
   * Origen: REQ 8.1 / 5.1 (requerimiento) y KEY-COMMIT (fmt:L361-L829)
   * @param P_RES resultado; se llena con 2001 si Tronador no responde
   */
  PROCEDURE PRC_VALIDAR_TRONADOR(P_RES IN OUT T_RESULTADO) IS
    V_SALIDA VARCHAR2(100);
  BEGIN
    SELECT TO_CHAR(V.SALIDA) INTO V_SALIDA
      FROM VALIDA_CONTRON V
     WHERE ROWNUM = 1;
  EXCEPTION
    WHEN NO_CONEXION OR NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, 'RN-01', NULL);
    WHEN OTHERS THEN
      PRC_LOG(G_CORRELACION_ID, 'RN-01', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, 'RN-01', NULL);
  END PRC_VALIDAR_TRONADOR;

  /*
   * RN-NEW-40, RN-NEW-41
   * Solo con cobro: lee la secuencia (RV_MEANING de CG_REF_CODES, dominio SECUENCIA, llave
   * sucursal || compania, RV_HIGH_VALUE nulo), borra RCBOS_CJA_NRCION del usuario y la sucursal
   * y obtiene el numero con NUMERACIONR.TRAE_SECUENCIA('Recibo Caja'). Sin secuencia o con fallo
   * => 3001. Sin SQL dinamico ni NEXTVAL. Si ya hay numero en el contexto no hace nada.
   * Origen: POST-QUERY (SES) (fmt:L1704-L1833)
   * @param P_ENTRADA datos de la novedad (sucursal, compania)
   * @param P_CTX contexto; se llenan NUMERO_RECIBO, NUMERO_LIQUIDACION y SECUENCIA_RECIBO
   * @param P_RES resultado; se llena con 3001 si falla
   */
  PROCEDURE PRC_OBTENER_NUMERACION_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_SUCURSAL  VARCHAR2(5) := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    V_CIA       VARCHAR2(2) := NVL(P_ENTRADA.CIA, C_CIA_DEFAULT);
    V_SECUENCIA CG_REF_CODES.RV_MEANING%TYPE;
    V_NUMERO    NUMBER;
    E_NUMERACION EXCEPTION;
  BEGIN
    IF NVL(P_CTX.NUMERO_RECIBO, 0) > 0 THEN
      RETURN;
    END IF;

    SELECT C.RV_MEANING INTO V_SECUENCIA
      FROM CG_REF_CODES C
     WHERE C.RV_DOMAIN     = C_DOMINIO_SECUENCIA
       AND C.RV_LOW_VALUE  = V_SUCURSAL || V_CIA
       AND C.RV_HIGH_VALUE IS NULL;
    IF V_SECUENCIA IS NULL THEN
      RAISE E_NUMERACION;
    END IF;

    DELETE FROM RCBOS_CJA_NRCION N
     WHERE N.RCN_SUC_CDGO = V_SUCURSAL
       AND N.RCN_USRIO    = USER;

    NUMERACIONR.TRAE_SECUENCIA(V_CIA, V_SUCURSAL, C_DOCUMENTO_RECIBO_CAJA, V_SECUENCIA, V_NUMERO);
    IF NVL(V_NUMERO, 0) <= 0 THEN
      RAISE E_NUMERACION;
    END IF;

    P_CTX.NUMERO_RECIBO      := V_NUMERO;
    P_CTX.NUMERO_LIQUIDACION := V_NUMERO;
    P_CTX.SECUENCIA_RECIBO   := SUBSTR(V_SECUENCIA, 1, 30);
  EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS OR E_NUMERACION THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-40', 'sin secuencia o numero invalido');
      PRC_SET_ERROR(P_RES, C_ERR_RECIBO_INCONSISTENTE, 'RN-NEW-40', P_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-41', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_RECIBO_INCONSISTENTE, 'RN-NEW-41', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_OBTENER_NUMERACION_RECIBO;

  /*
   * RN-NEW-44
   * Obtiene la identificacion del arrendatario principal (ARRNDTRIOS) y la division politica
   * (DIRECCIONES, tipo inmueble y luego residencia) e inserta el encabezado en RCBOS_CJA
   * (tipo R, estado T, compania INVESA). Deja en el contexto la identificacion, el texto de pago,
   * el codigo de cobro y la referencia que usan los procedimientos siguientes del recibo.
   * Falla de lectura o de insercion => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (oficina, sucursal, compania)
   * @param P_CTX contexto; se llenan los datos del tercero y del pago
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_INSERTAR_ENCABEZADO_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    C_ARR_VIGENTE   CONSTANT VARCHAR2(1) := 'V';
    C_ARR_PRINCIPAL CONSTANT VARCHAR2(1) := 'P';
    C_DIR_INMUEBLE  CONSTANT VARCHAR2(1) := 'E';
    C_DIR_RESIDENCIA CONSTANT VARCHAR2(1) := 'R';
    V_CIA_INVSA     VARCHAR2(2) := NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT);
    V_SUCURSAL      VARCHAR2(5) := NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT);
    V_IDENTIFICACION       ARRNDTRIOS.ARR_NMRO_IDNTFCCION%TYPE;
    V_TIPO_IDENTIFICACION  ARRNDTRIOS.ARR_TPO_IDNTFCCION%TYPE;
    V_DIVISION      NUMBER;
  BEGIN
    SELECT A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION
      INTO V_IDENTIFICACION, V_TIPO_IDENTIFICACION
      FROM ARRNDTRIOS A
     WHERE A.ARR_SES_NMRO      = P_ENTRADA.SOLICITUD
       AND A.ARR_TPO_ARRNDTRIO = C_ARR_PRINCIPAL
       AND A.ARR_ESTDO         = C_ARR_VIGENTE
     ORDER BY A.ARR_NMRO_SLCTUD
     FETCH FIRST 1 ROW ONLY;

    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS AND P_CTX.DIRECCION_VALIDA
       AND P_ENTRADA.DIVPOL_CODIGO IS NOT NULL THEN
      V_DIVISION := P_ENTRADA.DIVPOL_CODIGO;
    ELSE
      SELECT D.DI_DIVPOL_CODIGO INTO V_DIVISION
        FROM DIRECCIONES D
       WHERE D.DI_SOLICITUD  = P_ENTRADA.SOLICITUD
         AND D.DI_TPO_DRCCION IN (C_DIR_INMUEBLE, C_DIR_RESIDENCIA)
       ORDER BY CASE D.DI_TPO_DRCCION WHEN C_DIR_INMUEBLE THEN 1 ELSE 2 END
       FETCH FIRST 1 ROW ONLY;
    END IF;

    P_CTX.ARR_IDENTIFICACION      := TO_CHAR(V_IDENTIFICACION);
    P_CTX.ARR_TIPO_IDENTIFICACION := V_TIPO_IDENTIFICACION;
    P_CTX.ARR_DIVPOL              := V_DIVISION;
    P_CTX.TEXTO_PAGO              := 'Pago estudio de solicitud No. ' || TO_CHAR(P_ENTRADA.SOLICITUD);
    P_CTX.CODIGO_COBRO            := C_CODIGO_COBRO_ESTUDIO;
    P_CTX.REFERENCIA_PAGO         := RPAD(TO_CHAR(P_ENTRADA.SOLICITUD), 10, ' ')
                                     || TO_CHAR(P_CTX.FECHA_INGRESO, 'DD/MM/YYYY')
                                     || TO_CHAR(NVL(P_CTX.POLIZA_EFECTIVA, P_CTX.POLIZA_ACTUAL));

    INSERT INTO RCBOS_CJA
      (RCC_NMRO_RCBO, RCC_CIA_CDGO, RCC_TPO_RCBO, RCC_OFI_CDGO, RCC_NMRO_IDNTFCCION,
       RCC_TPO_IDNTFCCION, RCC_ESTDO_RCBO, RCC_FCHA_RCBO, RCC_VLOR_RCBO, RCC_USRIO,
       RCC_FCHA_MDFCCION, RCC_TXTO, RCC_SUC_CDGO, RCC_CIA_CDGO_TES, RCC_DIV_CDGO)
    VALUES
      (P_CTX.NUMERO_RECIBO, V_CIA_INVSA, C_TIPO_RECIBO, P_ENTRADA.OFICINA, P_CTX.ARR_IDENTIFICACION,
       P_CTX.ARR_TIPO_IDENTIFICACION, C_ESTADO_RECIBO_TRAMITADO, SYSDATE, P_CTX.LIQUIDACION,
       P_ENTRADA.USUARIO, SYSDATE, P_CTX.TEXTO_PAGO, V_SUCURSAL, V_CIA_INVSA, P_CTX.ARR_DIVPOL);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-44', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-44', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_INSERTAR_ENCABEZADO_RECIBO;

  /*
   * RN-NEW-45, RN-NEW-77
   * Arma la descripcion 'Solicitud : n' + direccion del inmueble + 'ADMINISTRADO POR : ' + nombre
   * del tomador (PK_TERCEROS.F_NOMBRES; si falla queda NULL y no bloquea), la trunca a 200 y crea
   * el documento en Tronador con PK_INTER_TESO_SAI_INT.NUEVO_DOCU. ORA-03114 => 2001; otra falla => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (compania, agencia y concepto de tesoreria)
   * @param P_CTX contexto con el numero de recibo, el tercero y el texto de pago
   * @param P_RES resultado; se llena con 2001 o 9999 si falla
   */
  PROCEDURE PRC_REGISTRAR_DOCUMENTO_TRONADOR(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
    C_DIR_INMUEBLE CONSTANT VARCHAR2(1) := 'E';
    V_POLIZA       NUMBER := NVL(P_CTX.POLIZA_EFECTIVA, P_CTX.POLIZA_ACTUAL);
    V_DIRECCION    DIRECCIONES.DI_DIRECCION%TYPE;
    V_NOMBRE       VARCHAR2(200);
    V_DESCRIPCION  VARCHAR2(1000);
  BEGIN
    BEGIN
      SELECT D.DI_DIRECCION INTO V_DIRECCION
        FROM DIRECCIONES D
       WHERE D.DI_SOLICITUD   = P_ENTRADA.SOLICITUD
         AND D.DI_TPO_DRCCION = C_DIR_INMUEBLE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_DIRECCION := NULL;
    END;

    BEGIN
      SELECT SUBSTR(PK_TERCEROS.F_NOMBRES(P.POL_PRS_NMRO_IDNTFCCION, P.POL_PRS_TPO_IDNTFCCION), 1, 100)
        INTO V_NOMBRE
        FROM PLZAS P
       WHERE P.POL_NMRO_PLZA = V_POLIZA
         AND P.POL_CDGO_CLSE = NVL(P_ENTRADA.CLASE, C_CLASE_DEFAULT)
         AND P.POL_RAM_CDGO  = NVL(P_ENTRADA.RAMO, C_RAMO_DEFAULT);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-77', 'nombre tomador no disponible');
        V_NOMBRE := NULL;
    END;

    V_DESCRIPCION := SUBSTR('Solicitud : ' || TO_CHAR(P_ENTRADA.SOLICITUD) || CHR(10) || CHR(10)
                            || 'DIRECCION INMUEBLE : ' || V_DIRECCION || CHR(10) || CHR(10)
                            || 'ADMINISTRADO POR : ' || V_NOMBRE, 1, C_MAX_LONG_DESCRIPCION);

    PK_INTER_TESO_SAI_INT.NUEVO_DOCU(TO_CHAR(P_CTX.NUMERO_RECIBO), P_ENTRADA.CIA_TRO,
        C_TIPO_DOCUMENTO_TRONADOR, TO_NUMBER(P_CTX.ARR_IDENTIFICACION), P_CTX.ARR_TIPO_IDENTIFICACION,
        NVL(P_ENTRADA.ACTIVIDAD, C_ACTIVIDAD_DEFAULT), P_CTX.LIQUIDACION, P_ENTRADA.CON_TESO,
        P_ENTRADA.AGENCIA_TRO, V_DESCRIPCION, P_CTX.TEXTO_PAGO, TO_CHAR(V_POLIZA), LOWER(USER));
  EXCEPTION
    WHEN NO_CONEXION THEN
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, 'RN-NEW-45', P_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-45', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-45', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_REGISTRAR_DOCUMENTO_TRONADOR;

  /*
   * RN-NEW-46
   * Inserta el detalle del recibo en DTLLES_RCBOS_CJA (origen R, tipo de referencia 01, codigo de
   * cobro 70, valor pagado = liquidacion). Falla de insercion => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (compania INVESA, usuario)
   * @param P_CTX contexto con numero de recibo, referencia, codigo de cobro y liquidacion
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_INSERTAR_DETALLE_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    C_ORIGEN_RECIBO     CONSTANT VARCHAR2(1) := 'R';
    C_TIPO_REFERENCIA   CONSTANT VARCHAR2(2) := '01';
  BEGIN
    INSERT INTO DTLLES_RCBOS_CJA
      (DRC_RFRNCIA, DRC_NMRO_RCBO, DRC_CDGO_CIA, DRC_TPO_RCBO, DRC_ORGEN_RCDO,
       DRC_TPO_RFRNCIA, DRC_CDGO_RCDO, DRC_VLOR_PGDO, DRC_USRIO, DRC_FCHA_MDFCCION)
    VALUES
      (P_CTX.REFERENCIA_PAGO, P_CTX.NUMERO_RECIBO, NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT),
       C_TIPO_RECIBO, C_ORIGEN_RECIBO, C_TIPO_REFERENCIA, P_CTX.CODIGO_COBRO, P_CTX.LIQUIDACION,
       P_ENTRADA.USUARIO, SYSDATE);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-46', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-46', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_INSERTAR_DETALLE_RECIBO;

  /*
   * RN-NEW-47, RN-NEW-48
   * Lee la descripcion del concepto en CNCPTOS_RCDOS, inserta en CNCPTOS_DTLLE_RCBOS el concepto
   * base PSE y el IVAS e informa a tesoreria con TOTAL_CONCEPTO y DET_CONCEPTO. Si el IVA del
   * recibo es 0 => 3001 (sin insertar). ORA-03114 => 2001; otra falla => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (compania INVESA, usuario)
   * @param P_CTX contexto con los valores base e IVA del recibo calculados en la seccion 3
   * @param P_RES resultado; se llena con 3001, 2001 o 9999 si falla
   */
  PROCEDURE PRC_INSERTAR_CONCEPTOS_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    C_ORIGEN_RECIBO CONSTANT VARCHAR2(1) := 'R';
    C_TIPO_CONCEPTO CONSTANT VARCHAR2(1) := 'P';
    V_CIA_INVSA     VARCHAR2(2) := NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT);
    V_ETAPA         VARCHAR2(30) := 'RN-NEW-47';
    V_CONCEPTO      VARCHAR2(4);
    V_VALOR         NUMBER;
    V_DESCRIPCION   VARCHAR2(160);
  BEGIN
    IF NVL(P_CTX.VALOR_IVA_RECIBO, 0) = 0 THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-48', 'iva del recibo en cero');
      PRC_SET_ERROR(P_RES, C_ERR_RECIBO_INCONSISTENTE, 'RN-NEW-48', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;

    -- Iteracion 1: concepto base PSE (RN-NEW-47); iteracion 2: concepto IVAS (RN-NEW-48)
    FOR V_PASO IN 1 .. 2 LOOP
      IF V_PASO = 1 THEN
        V_CONCEPTO := C_CONCEPTO_ESTUDIO;
        V_VALOR    := NVL(P_CTX.VALOR_BASE_RECIBO, 0);
      ELSE
        V_ETAPA    := 'RN-NEW-48';
        V_CONCEPTO := C_CONCEPTO_IVA_RECIBO;
        V_VALOR    := P_CTX.VALOR_IVA_RECIBO;
      END IF;

      BEGIN
        SELECT SUBSTR(CR.CNR_DSCRPCION, 1, 160) INTO V_DESCRIPCION
          FROM CNCPTOS_RCDOS CR
         WHERE CR.CNR_CDGO     = V_CONCEPTO
           AND CR.CNR_CDGO_CIA = V_CIA_INVSA
         FETCH FIRST 1 ROW ONLY;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_DESCRIPCION := V_CONCEPTO;
      END;

      INSERT INTO CNCPTOS_DTLLE_RCBOS
        (CDR_RFRNCIA, CDR_NMRO_RCBO, CDR_CDGO_CIA, CDR_TPO_RCBO, CDR_ORGEN_RCDO, CDR_CDGO_RCDO,
         CDR_CDGO_CNCPTO, CDR_TPO_RCDO, CDR_VLOR, CDR_USRIO, CDR_FCHA_MDFCCION,
         CDR_FCHA_DSDE, CDR_FCHA_HSTA)
      VALUES
        (P_CTX.REFERENCIA_PAGO, P_CTX.NUMERO_RECIBO, V_CIA_INVSA, C_TIPO_RECIBO, C_ORIGEN_RECIBO,
         P_CTX.CODIGO_COBRO, V_CONCEPTO, C_TIPO_CONCEPTO, V_VALOR, P_ENTRADA.USUARIO, SYSDATE,
         NULL, NULL);

      IF V_PASO = 1 THEN
        PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO(P_CTX.NUMERO_RECIBO, V_CONCEPTO, V_DESCRIPCION, V_VALOR);
      ELSE
        PK_INTER_TESO_SAI_INT.DET_CONCEPTO(P_CTX.NUMERO_RECIBO, C_CONCEPTO_ESTUDIO, V_CONCEPTO,
            V_DESCRIPCION, V_VALOR);
      END IF;
    END LOOP;
  EXCEPTION
    WHEN NO_CONEXION THEN
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, V_ETAPA, P_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, V_ETAPA, SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, V_ETAPA, P_ENTRADA.TIPO_NOVEDAD);
  END PRC_INSERTAR_CONCEPTOS_RECIBO;

  /*
   * RN-NEW-49
   * Inserta la relacion en RLCION_RCBOS_CJA (compania 40, estado P) y cierra la liquidacion en
   * Tronador con PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION. ORA-03114 => 2001; otra falla => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (compania, compania Tronador, usuario)
   * @param P_CTX contexto con numero de recibo, liquidacion e identificacion del tercero
   * @param P_RES resultado; se llena con 2001 o 9999 si falla
   */
  PROCEDURE PRC_RELACIONAR_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
    C_ESTADO_PENDIENTE CONSTANT VARCHAR2(1) := 'P';
    V_FECHA            DATE := SYSDATE;
  BEGIN
    INSERT INTO RLCION_RCBOS_CJA
      (RLR_CDGO_CIA, RLR_NMRO_RCBO_INVESA, RLR_NMRO_RCBO, RLR_FCHA_RCBOS, RLR_VLOR_RCBO,
       RLR_VLOR_RCBO_INVESA, RLR_PRCTJE_HNRRIOS, RLR_NMRO_FCTRA, RLR_USRIO, RLR_FCHA_ACTLZCION,
       RLR_DDA_HON, RLR_NMRO_IDNTFCCION, RLR_TPO_IDNTFCCION)
    VALUES
      (NVL(P_ENTRADA.CIA, C_CIA_DEFAULT), P_CTX.NUMERO_RECIBO, 0, V_FECHA, 0,
       P_CTX.LIQUIDACION, 0, 0, P_ENTRADA.USUARIO, SYSDATE,
       C_ESTADO_PENDIENTE, P_CTX.ARR_IDENTIFICACION, P_CTX.ARR_TIPO_IDENTIFICACION);

    PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION(P_CTX.NUMERO_RECIBO, P_ENTRADA.CIA_TRO,
        C_TIPO_DOCUMENTO_TRONADOR, TO_CHAR(V_FECHA, 'YYYYMMDD HH24:MI:SS'));
  EXCEPTION
    WHEN NO_CONEXION THEN
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, 'RN-NEW-49', P_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-49', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-49', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_RELACIONAR_RECIBO;

  /*
   * RN-044
   * Concepto MPV con descuento > 0 y >= umbral de PRMTRS_FCTRCN (0 si falla la lectura): inserta
   * en NOTAS_CREDITO_CREAR con estado 'P' (secuencia SEQ_NC_IND). Solo aplica cuando hay recibo.
   * Falla de insercion => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad (usuario, sucursal)
   * @param P_CTX contexto con concepto, descuento, estudio y numero de recibo
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_REGISTRAR_NOTA_CREDITO(P_ENTRADA IN T_ENTRADA, P_CTX IN T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    C_ESTADO_PENDIENTE CONSTANT VARCHAR2(1) := 'P';
    V_UMBRAL           NUMBER := 0;
  BEGIN
    IF NVL(P_CTX.NUMERO_RECIBO, 0) <= 0 OR NVL(P_CTX.TIPO_CONCEPTO, ' ') <> C_CONCEPTO_MPV
       OR NVL(P_CTX.DESCUENTO, 0) <= 0 THEN
      RETURN;
    END IF;

    BEGIN
      SELECT NVL(P.DAT_NUM, 0) INTO V_UMBRAL
        FROM PRMTRS_FCTRCN P
       WHERE P.COD_CIA = C_PARAM_FCTRCN_CIA
         AND P.CODIGO  = C_PARAM_FCTRCN_CODIGO;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        V_UMBRAL := 0;
    END;

    IF P_CTX.DESCUENTO < V_UMBRAL THEN
      RETURN;
    END IF;

    INSERT INTO NOTAS_CREDITO_CREAR
      (SECUENCIA, SOLICITUD, LIQUIDACION, VALOR_ESTUDIO, MAYOR_VALOR_PAGADO, FECHA_RADICACION,
       USUARIO_CREACION, FECHA_CREACION, ESTADO, FACTURA_DIAN, FACTURA_SAI, SUCURSAL,
       NOTA_CREDITO_CREADA, FECHA_CREACION_NOTA)
    VALUES
      (SEQ_NC_IND.NEXTVAL, P_ENTRADA.SOLICITUD, P_CTX.NUMERO_RECIBO,
       NVL(P_CTX.ESTUDIO_ACUMULADO, 0) + NVL(P_CTX.ESTUDIO_NOVEDAD, 0), P_CTX.DESCUENTO,
       P_CTX.FECHA_INGRESO, P_ENTRADA.USUARIO, SYSDATE, C_ESTADO_PENDIENTE, NULL, NULL,
       NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT), NULL, NULL);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-044', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-044', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_REGISTRAR_NOTA_CREDITO;

  /*
   * RN-NEW-50, RN-NEW-51, RN-NEW-52
   * Reconsulta PLZAS de la poliza efectiva (destino en TS) y refresca el indicador de factura
   * mensual del contexto. Si es de factura mensual inserta en FCTRCION_SLCTDES y
   * RELACION_FACTURAS_RCBOS: con valores base + IVA si hay recibo, o en cero si la liquidacion
   * es cero. Con liquidacion positiva y sin recibo (tipo IN) no inserta. Falla => 9999.
   * Origen: ABR_INSERTA_RCBO (fmt:L8441-L8962) y KEY-COMMIT (fmt:L361-L829)
   * @param P_ENTRADA datos de la novedad (clase, ramo, sucursal, compania, usuario)
   * @param P_CTX contexto; se refresca FACTURA_MENSUAL o DESTINO_FACTURA_MENSUAL
   * @param P_RES resultado; se llena con 9999 si falla
   */
  PROCEDURE PRC_REGISTRAR_FACTURACION_MENSUAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    C_SI          CONSTANT VARCHAR2(1) := 'S';
    C_NO          CONSTANT VARCHAR2(1) := 'N';
    V_POLIZA      NUMBER := NVL(P_CTX.POLIZA_EFECTIVA, P_CTX.POLIZA_ACTUAL);
    V_RECIBO      NUMBER := NVL(P_CTX.NUMERO_RECIBO, 0);
    V_MENSUAL     VARCHAR2(1);
    V_CONSULTADO  VARCHAR2(1);
    V_BASE        NUMBER := 0;
    V_IVA         NUMBER := 0;
    V_PAGADO      VARCHAR2(1) := C_SI;
  BEGIN
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS THEN
      V_MENSUAL := NVL(P_CTX.DESTINO_FACTURA_MENSUAL, C_NO);
    ELSE
      V_MENSUAL := NVL(P_CTX.FACTURA_MENSUAL, C_NO);
    END IF;

    BEGIN
      SELECT NVL(P.POL_FCTRA_MNSUAL, C_NO) INTO V_CONSULTADO
        FROM PLZAS P
       WHERE P.POL_NMRO_PLZA = V_POLIZA
         AND P.POL_CDGO_CLSE = NVL(P_ENTRADA.CLASE, C_CLASE_DEFAULT)
         AND P.POL_RAM_CDGO  = NVL(P_ENTRADA.RAMO, C_RAMO_DEFAULT);
      V_MENSUAL := V_CONSULTADO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-50', 'poliza no hallada, se conserva indicador');
    END;

    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS THEN
      P_CTX.DESTINO_FACTURA_MENSUAL := V_MENSUAL;
    ELSE
      P_CTX.FACTURA_MENSUAL := V_MENSUAL;
    END IF;

    IF V_MENSUAL <> C_SI THEN
      RETURN;
    ELSIF V_RECIBO > 0 THEN
      V_BASE   := NVL(P_CTX.VALOR_BASE_RECIBO, 0);
      V_IVA    := NVL(P_CTX.VALOR_IVA_RECIBO, 0);
      V_PAGADO := C_NO;
    ELSIF NVL(P_CTX.LIQUIDACION, 0) > 0 THEN
      RETURN;
    END IF;

    INSERT INTO FCTRCION_SLCTDES
      (FCS_SLCTUD, FCS_PLZA, FCS_LQDCION, FCS_NMRO_FCTRA, FCS_SUC_FCTRA, FCS_VLOR_FCTRDO,
       FCS_FCHA_FCTRCION, FCS_PGDO, FCS_VLOR_PGDO, FCS_FCHA_PGO, FCS_RCBO, FCS_VLOR_ESTDIO,
       FCS_VLOR_IVA, FCS_USRIO, FCS_FCHA_MDFCCION)
    VALUES
      (P_ENTRADA.SOLICITUD, V_POLIZA, V_RECIBO, 0, NULL, V_BASE + V_IVA,
       NULL, V_PAGADO, 0, NULL, 0, V_BASE,
       V_IVA, P_ENTRADA.USUARIO, SYSDATE);

    INSERT INTO RELACION_FACTURAS_RCBOS
      (RFR_SECUENCIA, RFR_NRO_FACTURA, RFR_CODIGO_CIA, RFR_SUCURSAL, RFR_NRO_RECIBO,
       RFR_NRO_POLIZA, RFR_FECHA_COBRO, RFR_VALOR_FACTURA, RFR_USUARIO, RFR_FCHA_MODIFICACION)
    VALUES
      (SEQ_REL_FCTRAS_RCBOS.NEXTVAL, 0, NVL(P_ENTRADA.CIA_INVSA, C_CIA_INVSA_DEFAULT),
       NVL(P_ENTRADA.SUCURSAL, C_SUCURSAL_DEFAULT), V_RECIBO,
       V_POLIZA, SYSDATE, V_BASE + V_IVA, P_ENTRADA.USUARIO, SYSDATE);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(P_ENTRADA.CORRELACION_ID, 'RN-NEW-51', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-51', P_ENTRADA.TIPO_NOVEDAD);
  END PRC_REGISTRAR_FACTURACION_MENSUAL;

  /*
   * RN-NEW-53
   * Con poliza efectiva de factura mensual y recibo, cuenta las filas reales del recibo en
   * FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguna => 9999.
   * Origen: KEY-COMMIT (fmt:L361-L829)
   * @param P_CTX contexto con el numero de recibo y el indicador de factura mensual
   * @param P_RES resultado; se llena con 9999 si falta alguna fila
   */
  PROCEDURE PRC_VERIFICAR_FACTURACION_MENSUAL(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    C_SI            CONSTANT VARCHAR2(1) := 'S';
    V_MENSUAL       VARCHAR2(1);
    V_FACTURAS      PLS_INTEGER;
    V_RELACIONES    PLS_INTEGER;
  BEGIN
    IF NVL(P_CTX.NUMERO_RECIBO, 0) <= 0 THEN
      RETURN;
    END IF;

    IF P_CTX.POLIZA_EFECTIVA IS NOT NULL AND P_CTX.POLIZA_EFECTIVA <> P_CTX.POLIZA_ACTUAL THEN
      V_MENSUAL := P_CTX.DESTINO_FACTURA_MENSUAL;
    ELSE
      V_MENSUAL := P_CTX.FACTURA_MENSUAL;
    END IF;
    IF NVL(V_MENSUAL, 'N') <> C_SI THEN
      RETURN;
    END IF;

    SELECT COUNT(*) INTO V_FACTURAS
      FROM FCTRCION_SLCTDES F
     WHERE F.FCS_LQDCION = P_CTX.NUMERO_RECIBO;
    SELECT COUNT(*) INTO V_RELACIONES
      FROM RELACION_FACTURAS_RCBOS R
     WHERE R.RFR_NRO_RECIBO = P_CTX.NUMERO_RECIBO;

    IF V_FACTURAS = 0 OR V_RELACIONES = 0 THEN
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-53', 'falta factura mensual del recibo');
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-53', NULL);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-53', SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-53', NULL);
  END PRC_VERIFICAR_FACTURACION_MENSUAL;

  /*
   * RN-NEW-54
   * Verifica con COUNT (filas reales, no MAX) que el recibo exista en RCBOS_CJA y tenga detalle en
   * DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno => 3001.
   * Sin numero de recibo en el contexto no hace nada.
   * Origen: KEY-COMMIT (fmt:L361-L829)
   * @param P_CTX contexto con el numero de recibo
   * @param P_RES resultado; se llena con 3001 si el recibo esta incompleto
   */
  PROCEDURE PRC_VERIFICAR_RECIBO(P_CTX IN T_CONTEXTO, P_RES IN OUT T_RESULTADO) IS
    V_ENCABEZADOS PLS_INTEGER;
    V_DETALLES    PLS_INTEGER;
    V_CONCEPTOS   PLS_INTEGER;
  BEGIN
    IF NVL(P_CTX.NUMERO_RECIBO, 0) <= 0 THEN
      RETURN;
    END IF;

    SELECT COUNT(*) INTO V_ENCABEZADOS
      FROM RCBOS_CJA R
     WHERE R.RCC_NMRO_RCBO = P_CTX.NUMERO_RECIBO;
    SELECT COUNT(*) INTO V_DETALLES
      FROM DTLLES_RCBOS_CJA D
     WHERE D.DRC_NMRO_RCBO = P_CTX.NUMERO_RECIBO;
    SELECT COUNT(*) INTO V_CONCEPTOS
      FROM CNCPTOS_DTLLE_RCBOS C
     WHERE C.CDR_NMRO_RCBO = P_CTX.NUMERO_RECIBO;

    IF V_ENCABEZADOS = 0 OR V_DETALLES = 0 OR V_CONCEPTOS = 0 THEN
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-54', 'recibo incompleto');
      PRC_SET_ERROR(P_RES, C_ERR_RECIBO_INCONSISTENTE, 'RN-NEW-54', NULL);
    END IF;
  END PRC_VERIFICAR_RECIBO;

  /* ---------------------------------------------------------------------------
     SECCION 6: orquestacion por novedad
     --------------------------------------------------------------------------- */

  /*
   * RN-NEW-01
   * Validacion especifica de AC en orden: estudio aprobado (1026), radicacion (1018), poliza y canon
   * (1004/1005), defaults de operacion, incremento, estudio de la novedad (1011/9999), descuento y
   * liquidacion (1009). El primer rechazo corta. El aplazamiento por incremento solo se marca aqui
   * y se resuelve en el orquestador tras la validacion completa (D-01).
   * Origen: requerimiento 4.1 / 4.2
   * @param P_ENTRADA datos de la novedad (se completan defaults de operacion)
   * @param P_CTX contexto de trabajo de la novedad
   * @param P_RES resultado; queda con el codigo del primer rechazo
   */
  PROCEDURE PRC_VALIDAR_AC(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                           P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_VALIDAR_AC_APROBADO(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_RADICACION(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_AC_POLIZA_CANON(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_APLICAR_DEFAULTS_OPERACION(P_ENTRADA, P_CTX);
    PRC_CALCULAR_INCREMENTO(P_CTX);
    PRC_CALCULAR_ESTUDIO_NOVEDAD(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_RESOLVER_DESCUENTO(P_ENTRADA, P_CTX);
    PRC_CALCULAR_LIQUIDACION(P_CTX, P_RES);
  END PRC_VALIDAR_AC;

  /*
   * RN-NEW-01, RN-NEW-22
   * Validacion especifica de TS en orden: aprobacion (1017), radicacion (1018), traslados (1019),
   * poliza destino (1007/1008), defaults, incremento marcado, estudio (1011/9999), descuento,
   * liquidacion (1009) y direccion (1014/1015). El primer rechazo corta y prevalece sobre
   * cualquier aplazamiento (RN-NEW-22).
   * Origen: requerimiento 4.1 / 4.3 / 4.5.3
   * @param P_ENTRADA datos de la novedad (se completan defaults de operacion)
   * @param P_CTX contexto de trabajo de la novedad
   * @param P_RES resultado; queda con el codigo del primer rechazo
   */
  PROCEDURE PRC_VALIDAR_TS(P_ENTRADA IN OUT T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                           P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_VALIDAR_TS_APROBACION(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_RADICACION(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_TS_TRASLADOS(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_TS_POLIZA_DESTINO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_APLICAR_DEFAULTS_OPERACION(P_ENTRADA, P_CTX);
    PRC_CALCULAR_INCREMENTO(P_CTX);
    PRC_CALCULAR_ESTUDIO_NOVEDAD(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_RESOLVER_DESCUENTO(P_ENTRADA, P_CTX);
    PRC_CALCULAR_LIQUIDACION(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_TS_DIRECCION(P_ENTRADA, P_CTX, P_RES);
  END PRC_VALIDAR_TS;

  /*
   * RN-NEW-39, RN-NEW-43, RN-NEW-55, RN-NEW-50
   * Orquesta la ruta de cobro solo si la liquidacion es >= 1 y el tipo de solicitud no es IN:
   * Tronador, conceptos, numeracion, encabezado, documento, detalle, conceptos, relacion, nota
   * credito y verificacion. Deja numero de liquidacion y de recibo iguales en el resultado.
   * No hace COMMIT; ante falla el rollback lo hace el orquestador.
   * Origen: KEY-COMMIT (fmt:L361-L829) y ABR_INSERTA_RCBO (fmt:L8441-L8962)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto de trabajo; recibe numero de recibo y de liquidacion
   * @param P_RES resultado; recibe NUMERO_LIQUIDACION y NUMERO_RECIBO o el codigo de falla
   */
  PROCEDURE PRC_GENERAR_RECIBO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                               P_RES IN OUT T_RESULTADO) IS
    V_NUMERO NUMBER;
  BEGIN
    IF NVL(P_CTX.LIQUIDACION, 0) < 1 OR P_CTX.TIPO_SOLICITUD = C_TIPO_SOLICITUD_INDUCCION THEN
      RETURN;
    END IF;
    PRC_VALIDAR_TRONADOR(P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_CONCEPTOS_RECIBO(P_ENTRADA, P_CTX);
    PRC_OBTENER_NUMERACION_RECIBO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_INSERTAR_ENCABEZADO_RECIBO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_REGISTRAR_DOCUMENTO_TRONADOR(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_INSERTAR_DETALLE_RECIBO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_INSERTAR_CONCEPTOS_RECIBO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_RELACIONAR_RECIBO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_REGISTRAR_NOTA_CREDITO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_RECIBO(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    -- PENDIENTE: confirmar el nombre de la columna de factura mensual de PLZAS; el refresco de
    -- P_CTX.FACTURA_MENSUAL para la poliza efectiva (RN-NEW-50) lo resuelve la seccion 5
    V_NUMERO := COALESCE(P_CTX.NUMERO_RECIBO, P_CTX.NUMERO_LIQUIDACION);
    P_CTX.NUMERO_RECIBO      := V_NUMERO;
    P_CTX.NUMERO_LIQUIDACION := V_NUMERO;
    P_RES.NUMERO_RECIBO      := V_NUMERO;
    P_RES.NUMERO_LIQUIDACION := V_NUMERO;
  END PRC_GENERAR_RECIBO;

  /*
   * RN-NEW-32, RN-NEW-33, RN-NEW-36, RN-NEW-38
   * Patron de resultado definitivo por arrendatario: carga los subcodigos previos, registra el
   * reestudio (provisional 'P'), marca el resultado como 'D', elimina el resultado anterior e
   * inserta el nuevo. El tipo, los subcodigos y la copia del vigente salen de P_CTX. Sin COMMIT.
   * Origen: requerimiento 5.2 / 7.3 y DAR_RESULTADO_PROVISIONAL (fmt:L7412-L7448)
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto con TIPO_RESULTADO_NUEVO, SUBCODIGOS_NUEVOS y COPIAR_RESULTADO
   * @param P_RES resultado; recibe el codigo de falla si algun paso rechaza
   */
  PROCEDURE PRC_REGISTRAR_RESULTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_CARGAR_RESULTADO_ANTERIOR(P_CTX);
    PRC_REGISTRAR_REESTUDIO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_MARCAR_RESULTADO_DEFINITIVO(P_CTX, P_ENTRADA);
    PRC_ELIMINAR_RESULTADO_ANTERIOR(P_CTX);
    PRC_INSERTAR_RESULTADO_NUEVO(P_CTX, P_ENTRADA, P_RES);
  END PRC_REGISTRAR_RESULTADO;

  /*
   * RN-NEW-36, RN-NEW-56
   * Persistencia de AC: reasigna analista, calcula campos, registra resultado definitivo 01
   * conservando los subcodigos previos, actualiza la solicitud, genera recibo si hay cobro y
   * registra la facturacion mensual. Sin COMMIT.
   * Origen: requerimiento 3.3.1 / 4.2 / 9.7
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto de trabajo de la novedad
   * @param P_RES resultado; en exito codigo 0, estado OK y valores de liquidacion
   */
  PROCEDURE PRC_EJECUTAR_AC(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_REASIGNAR_ANALISTA(P_ENTRADA, P_CTX);
    PRC_CALCULAR_CAMPOS_SOLICITUD(P_ENTRADA, P_CTX);
    P_CTX.TIPO_RESULTADO_NUEVO := C_TIPO_RESULTADO_APROBADO;
    P_CTX.COPIAR_RESULTADO     := TRUE;
    P_CTX.SUBCODIGOS_NUEVOS.DELETE;
    PRC_REGISTRAR_RESULTADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ACTUALIZAR_SOLICITUD(P_ENTRADA, P_CTX);
    IF NVL(P_CTX.HAY_COBRO, FALSE) THEN
      PRC_GENERAR_RECIBO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_REGISTRAR_FACTURACION_MENSUAL(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_FACTURACION_MENSUAL(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    P_RES.VALOR_LIQUIDACION := P_CTX.LIQUIDACION;
    P_RES.VALOR_ESTUDIO     := P_CTX.ESTUDIO_NOVEDAD;
    P_RES.VALOR_DESCUENTO   := P_CTX.DESCUENTO;
    P_RES.TIPO_CONCEPTO     := P_CTX.TIPO_CONCEPTO;
    PRC_SET_OK(P_RES, C_OK, 'OK', 'RN-NEW-36');
  END PRC_EJECUTAR_AC;

  /*
   * RN-TS-OK, RN-TS-GRP, RN-NEW-56
   * Persistencia de TS (1024 o 1031): reasigna analista, calcula campos, registra el resultado
   * (02-189 en 1024; copia del vigente en 1031), actualiza la solicitud con la poliza destino,
   * genera recibo si hay cobro, registra facturacion mensual y actualiza la direccion. Sin COMMIT.
   * Origen: requerimiento 3.3.2 / 4.3 / 4.5.2 / 4.5.4
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto de trabajo; CODIGO_DECISION trae 1024 o 1031
   * @param P_RES resultado; en exito codigo 1024 o 1031 y valores de liquidacion
   */
  PROCEDURE PRC_EJECUTAR_TS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                            P_RES IN OUT T_RESULTADO) IS
    V_ESTADO VARCHAR2(10);
    V_REGLA  VARCHAR2(30);
    V_INDICE PLS_INTEGER;
    V_EXISTE BOOLEAN := FALSE;
  BEGIN
    IF NVL(P_CTX.CODIGO_DECISION, -1) NOT IN (C_APLZ_TRASLADO_EJECUTADO, C_OK_TRASLADO_CONSERVA) THEN
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-TS-OK', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;
    PRC_REASIGNAR_ANALISTA(P_ENTRADA, P_CTX);
    PRC_CALCULAR_CAMPOS_SOLICITUD(P_ENTRADA, P_CTX);
    IF P_CTX.CODIGO_DECISION = C_APLZ_TRASLADO_EJECUTADO THEN
      P_CTX.TIPO_RESULTADO_NUEVO := C_TIPO_RESULTADO_APLAZADO;
      P_CTX.COPIAR_RESULTADO     := FALSE;
      V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.FIRST;
      WHILE V_INDICE IS NOT NULL AND NOT V_EXISTE LOOP
        IF P_CTX.SUBCODIGOS_NUEVOS(V_INDICE) = C_SUBCDGO_TRASLADO_OK THEN V_EXISTE := TRUE; END IF;
        V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.NEXT(V_INDICE);
      END LOOP;
      IF NOT V_EXISTE THEN
        P_CTX.SUBCODIGOS_NUEVOS(NVL(P_CTX.SUBCODIGOS_NUEVOS.LAST, 0) + 1) := C_SUBCDGO_TRASLADO_OK;
      END IF;
      V_ESTADO := 'APLAZADO';
      V_REGLA  := 'RN-TS-OK';
    ELSE
      P_CTX.TIPO_RESULTADO_NUEVO := NVL(P_CTX.TIPO_RESULTADO_NUEVO, P_CTX.TIPO_RESULTADO);
      P_CTX.COPIAR_RESULTADO     := TRUE;
      V_ESTADO := CASE WHEN P_CTX.TIPO_RESULTADO_NUEVO = C_TIPO_RESULTADO_APROBADO
                       THEN 'APROBADO' ELSE 'APLAZADO' END;
      V_REGLA  := 'RN-TS-GRP';
    END IF;
    PRC_REGISTRAR_RESULTADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ACTUALIZAR_SOLICITUD(P_ENTRADA, P_CTX);
    IF NVL(P_CTX.HAY_COBRO, FALSE) THEN
      PRC_GENERAR_RECIBO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_REGISTRAR_FACTURACION_MENSUAL(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_FACTURACION_MENSUAL(P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ACTUALIZAR_DIRECCION(P_ENTRADA, P_CTX);
    P_RES.VALOR_LIQUIDACION := P_CTX.LIQUIDACION;
    P_RES.VALOR_ESTUDIO     := P_CTX.ESTUDIO_NOVEDAD;
    P_RES.VALOR_DESCUENTO   := P_CTX.DESCUENTO;
    P_RES.TIPO_CONCEPTO     := P_CTX.TIPO_CONCEPTO;
    PRC_SET_OK(P_RES, P_CTX.CODIGO_DECISION, V_ESTADO, V_REGLA);
  END PRC_EJECUTAR_TS;

  /*
   * RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-56, RN-NEW-38
   * Aplazamiento 1020/1021/1025: no ejecuta la novedad; registra el resultado definitivo 02 con
   * 190 y/o 191 (los permitidos previos los conserva el registro del resultado), hace COMMIT
   * interno del resultado y devuelve el codigo con la liquidacion en NULL.
   * Origen: requerimiento 4.2 (9) / 4.3 (14) / 5.2
   * @param P_ENTRADA datos de la novedad
   * @param P_CTX contexto de trabajo; CODIGO_DECISION trae 1020, 1021 o 1025
   * @param P_RES resultado; queda con el codigo de aplazamiento, estado APLAZADO
   */
  PROCEDURE PRC_EJECUTAR_APLAZAMIENTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_REGLA        VARCHAR2(30);
    V_INDICE       PLS_INTEGER;
    V_FALTA_INCR   BOOLEAN := P_CTX.CODIGO_DECISION IN (C_APLZ_INCREMENTO_20, C_APLZ_INCREMENTO_LMI);
    V_FALTA_LMI    BOOLEAN := P_CTX.CODIGO_DECISION IN (C_APLZ_LMI, C_APLZ_INCREMENTO_LMI);
  BEGIN
    P_RES.CODIGO := C_OK;
    P_CTX.TIPO_RESULTADO_NUEVO := C_TIPO_RESULTADO_APLAZADO;
    P_CTX.COPIAR_RESULTADO     := FALSE;
    -- Descarta del pendiente por agregar los subcodigos que ya estan en la lista
    V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.SUBCODIGOS_NUEVOS(V_INDICE) = C_SUBCDGO_INCREMENTO THEN V_FALTA_INCR := FALSE; END IF;
      IF P_CTX.SUBCODIGOS_NUEVOS(V_INDICE) = C_SUBCDGO_LMI THEN V_FALTA_LMI := FALSE; END IF;
      V_INDICE := P_CTX.SUBCODIGOS_NUEVOS.NEXT(V_INDICE);
    END LOOP;
    IF V_FALTA_INCR THEN
      P_CTX.SUBCODIGOS_NUEVOS(NVL(P_CTX.SUBCODIGOS_NUEVOS.LAST, 0) + 1) := C_SUBCDGO_INCREMENTO;
    END IF;
    IF V_FALTA_LMI THEN
      P_CTX.SUBCODIGOS_NUEVOS(NVL(P_CTX.SUBCODIGOS_NUEVOS.LAST, 0) + 1) := C_SUBCDGO_LMI;
    END IF;
    PRC_REGISTRAR_RESULTADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    COMMIT; -- el aplazamiento consolida el resultado y un rollback posterior no lo revierte
    V_REGLA := CASE
      WHEN P_CTX.CODIGO_DECISION = C_APLZ_LMI THEN 'RN-LMI'
      WHEN P_CTX.CODIGO_DECISION = C_APLZ_INCREMENTO_LMI THEN 'RN-20-LMI'
      WHEN P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC THEN 'RN-20-AC'
      ELSE 'RN-20-TS' END;
    PRC_SET_ERROR(P_RES, P_CTX.CODIGO_DECISION, V_REGLA, P_ENTRADA.TIPO_NOVEDAD);
    IF P_CTX.PORC_INCREMENTO IS NOT NULL
       AND P_CTX.CODIGO_DECISION IN (C_APLZ_INCREMENTO_20, C_APLZ_INCREMENTO_LMI) THEN
      P_RES.MENSAJE := SUBSTR(P_RES.MENSAJE || ' Incremento calculado: '
        || TO_CHAR(ROUND(P_CTX.PORC_INCREMENTO, 2), 'FM990D00', 'NLS_NUMERIC_CHARACTERS='',.''')
        || '%.', 1, 500);
    END IF;
  END PRC_EJECUTAR_APLAZAMIENTO;

  /*
   * RN-NEW-01, RN-NEW-22, RN-NEW-56, RN-NEW-57, RN-NEW-62
   * Orquestador: ambiente, solicitud, asegurabilidad, poliza especial de origen (TS), resultado
   * previo, poliza vigente, validacion especifica, arrendatarios, aplazamientos, decision 1031/1024
   * y ejecucion. Un unico COMMIT al final si el resultado es exitoso; ROLLBACK en otro caso. La
   * auditoria, la deuda y la sincronizacion los generan los triggers de BD, no el paquete.
   * Origen: requerimiento 4.1 / 5.3.3 y KEY-COMMIT (fmt:L361-L829)
   * @param P_ENTRADA datos de la novedad (se completan los datos de ambiente)
   * @param P_RES resultado de la operacion
   */
  PROCEDURE PRC_PROCESAR_NOVEDAD(P_ENTRADA IN OUT T_ENTRADA, P_RES IN OUT T_RESULTADO) IS
    V_CTX T_CONTEXTO;
  BEGIN
    IF NVL(P_ENTRADA.TIPO_NOVEDAD, '?') NOT IN (C_NOVEDAD_AC, C_NOVEDAD_TS) THEN
      PRC_SET_ERROR(P_RES, C_ERR_PARAMETRO_INVALIDO, 'RN-NEW-01', P_ENTRADA.TIPO_NOVEDAD);
      RETURN;
    END IF;
    PRC_RESOLVER_PARAMETROS_AMBIENTE(P_ENTRADA, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_SOLICITUD(P_ENTRADA, V_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_ASEGURABILIDAD(V_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_TS THEN
      PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN(V_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_VALIDAR_RESULTADO_PREVIO(V_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_POLIZA_VIGENTE(P_ENTRADA, V_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC THEN
      PRC_VALIDAR_AC(P_ENTRADA, V_CTX, P_RES);
    ELSE
      PRC_VALIDAR_TS(P_ENTRADA, V_CTX, P_RES);
    END IF;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_ARRENDATARIOS(V_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC THEN
      IF NVL(V_CTX.SUPERA_INCREMENTO, FALSE) THEN
        V_CTX.CODIGO_DECISION := C_APLZ_INCREMENTO_20;
      END IF;
    ELSE
      PRC_CONSOLIDAR_APLAZAMIENTO(P_ENTRADA, V_CTX, P_RES);
    END IF;
    IF NVL(V_CTX.CODIGO_DECISION, -1) IN (C_APLZ_INCREMENTO_20, C_APLZ_LMI, C_APLZ_INCREMENTO_LMI) THEN
      PRC_EJECUTAR_APLAZAMIENTO(P_ENTRADA, V_CTX, P_RES);
      RETURN;
    END IF;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_ENTRADA.TIPO_NOVEDAD = C_NOVEDAD_AC THEN
      PRC_EJECUTAR_AC(P_ENTRADA, V_CTX, P_RES);
    ELSE
      PRC_DETERMINAR_RESULTADO_TS(P_ENTRADA, V_CTX);
      PRC_EJECUTAR_TS(P_ENTRADA, V_CTX, P_RES);
    END IF;
    IF FUN_CATEGORIA(P_RES.CODIGO) = 'OK' THEN
      COMMIT;
    ELSE
      ROLLBACK;
    END IF;
  END PRC_PROCESAR_NOVEDAD;

  /*
   * RN-NEW-56, RN-NEW-58, RN-NEW-59, RN-01
   * Blindaje transaccional comun: fija el tipo de novedad, invoca PRC_PROCESAR_NOVEDAD y ante
   * cualquier excepcion hace ROLLBACK y devuelve 9999 (o 2001 si es ORA-03114) con mensaje
   * saneado; el detalle tecnico solo va a la traza interna. Nunca propaga excepciones.
   * Origen: requerimiento 1 / 5.3.1 / 8.1 y KEY-COMMIT (fmt:L361-L829)
   * @param P_ENTRADA datos de la novedad
   * @param P_TIPO_FORZADO tipo de novedad a forzar (AC o TS); NULL conserva el de la entrada
   * @param P_RES resultado de la operacion
   */
  PROCEDURE PRC_EJECUTAR_BLINDADO(P_ENTRADA IN T_ENTRADA, P_TIPO_FORZADO IN VARCHAR2,
                                  P_RES OUT T_RESULTADO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
    V_VACIO   T_RESULTADO;
  BEGIN
    P_RES := V_VACIO;
    P_RES.CODIGO := C_OK;
    G_CORRELACION_ID := P_ENTRADA.CORRELACION_ID;
    IF P_TIPO_FORZADO IS NOT NULL THEN
      V_ENTRADA.TIPO_NOVEDAD := P_TIPO_FORZADO;
    END IF;
    PRC_PROCESAR_NOVEDAD(V_ENTRADA, P_RES);
  EXCEPTION
    WHEN NO_CONEXION THEN
      ROLLBACK;
      PRC_LOG(G_CORRELACION_ID, 'RN-01', 'sqlcode=' || TO_CHAR(SQLCODE));
      PRC_SET_ERROR(P_RES, C_ERR_TRONADOR_NO_DISPONIBLE, 'RN-01', V_ENTRADA.TIPO_NOVEDAD);
    WHEN OTHERS THEN
      ROLLBACK;
      PRC_LOG(G_CORRELACION_ID, 'RN-NEW-59', 'sqlcode=' || TO_CHAR(SQLCODE) || ' ' || SUBSTR(SQLERRM, 1, 40));
      PRC_SET_ERROR(P_RES, C_ERR_INTERNO, 'RN-NEW-59', V_ENTRADA.TIPO_NOVEDAD);
  END PRC_EJECUTAR_BLINDADO;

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
END PKG_NVDDES_SLCTDES;
/
