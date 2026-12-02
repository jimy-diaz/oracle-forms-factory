  /* ======================================================================
     SECCION 4: reglas que dependen de un discriminador (novedad, amparo,
     tipo de rechazo). Solo validan: no escriben ni hacen COMMIT.
     Las validaciones manuales toman la novedad de P_CTX.NOVEDAD_ENVIADA
     (la que se envia a PKG_OPERACION.PRC_VALIDA_MANUAL) y el amparo de
     P_CTX.AMPARO; cuando una regla valida otro amparo u otra novedad,
     cambia esos campos y los restaura al terminar.
     ====================================================================== */

  /*
   * Valida la ventana de fecha del ingreso: el amparo no puede ser '02' ni '03'
   * y la fecha de cada concepto no puede ser anterior a SYSDATE menos 12 meses.
   * El concepto '02' con nuevo valor 0 se omite (no genera novedad).
   * RN-NEW-36: ingreso solo con fecha >= SYSDATE - 12 meses y amparo distinto de '02' y '03'.
   * RN-NEW-37: el concepto '02' con nuevo valor 0 se omite.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VENTANA_INGRESO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA  CONSTANT VARCHAR2(20) := 'RN-NEW-36';
    V_LIMITE DATE := ADD_MONTHS(SYSDATE, -C_CNF_MESES_VENTANA);
    V_INDICE PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_INGRESO_FUERA_VENTANA, C_REGLA);
      RETURN;
    END IF;
    V_INDICE := P_CTX.VALORES.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA
         AND NVL(P_CTX.VALORES(V_INDICE).NUEVO_VALOR, 0) = 0 THEN
        PRC_LOG('RN-NEW-37', 'concepto ' || C_CNF_CONCEPTO_CUOTA || ' en cero omitido');
      ELSIF P_CTX.VALORES(V_INDICE).FECHA_NOVEDAD < V_LIMITE THEN
        PRC_SET_ERROR(P_CTX, C_ERR_INGRESO_FUERA_VENTANA, C_REGLA);
        RETURN;
      END IF;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  END PRC_VALIDAR_VENTANA_INGRESO;

  /*
   * Valida el ingreso de una solicitud que ya tuvo retiro: solo desde el modulo
   * de Operacion; con retiro en la misma poliza y el mismo periodo rechaza; con
   * retiro en otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'.
   * Los periodos se comparan como fechas (primer dia del mes).
   * RN-NEW-25: ingreso de una solicitud retirada.
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada (P_CONFIRMA_REINGRESO_RETIRADA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(20) := 'RN-NEW-25';
    C_SI             CONSTANT VARCHAR2(1)  := 'S';
    V_FECHA_RETIRO   DATE;
    V_POLIZA_RETIRO  NUMBER;
  BEGIN
    IF NVL(P_CTX.MODULO, ' ') <> C_CNF_MODULO_OPERACION THEN
      PRC_SET_ERROR(P_CTX, C_ERR_MODULO_NO_PERMITIDO, C_REGLA);
      RETURN;
    END IF;
    SELECT N.REN_FCHA_NVDAD, N.REN_NMRO_PLZA
      INTO V_FECHA_RETIRO, V_POLIZA_RETIRO
      FROM (SELECT R.REN_FCHA_NVDAD, R.REN_NMRO_PLZA
              FROM RSGOS_RCBOS_NVDAD R
             WHERE R.REN_NMRO_ITEM  = P_CTX.SOLICITUD
               AND R.REN_RAM_CDGO   = P_CTX.RAMO
               AND R.REN_CLSE_PLZA  = P_CTX.CLASE_POLIZA
               AND R.REN_CDGO_AMPRO = P_CTX.AMPARO
               AND R.REN_TPO_NVDAD  = C_NOV_RETIRO
             ORDER BY R.REN_FCHA_NVDAD DESC) N
     WHERE ROWNUM = 1;
    IF V_POLIZA_RETIRO = P_CTX.POLIZA
       AND FUN_PRIMER_DIA_MES(V_FECHA_RETIRO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_MISMO_PERIODO, C_REGLA);
    ELSIF NVL(P_ENTRADA.P_CONFIRMA_REINGRESO_RETIRADA, 'N') <> C_SI THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_NO_CONFIRMADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin retiro previo');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_REINGRESO_RETIRADA;

  /*
   * Rechaza el ingreso si la solicitud ya esta asegurada por el amparo. Solo
   * aplica cuando el primer concepto es distinto de '02'.
   * RN-015: la solicitud no puede estar asegurada por el amparo que ingresa.
   * Origen: VALIDAR_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA  CONSTANT VARCHAR2(20) := 'RN-015';
    V_INDICE PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_TOTAL  PLS_INTEGER;
  BEGIN
    IF V_INDICE IS NULL THEN
      RETURN;
    END IF;
    IF P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_TOTAL
      FROM RSGOS_VGNTES_AMPRO
     WHERE RVA_NMRO_ITEM  = P_CTX.SOLICITUD
       AND RVA_CDGO_AMPRO = P_CTX.AMPARO
       AND ROWNUM = 1;
    IF V_TOTAL > 0 THEN
      P_CTX.COMPLEMENTO := 'Amparo: ' || P_CTX.AMPARO;
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_YA_ASEGURADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_AMPARO_YA_ASEGURADO;

  /*
   * Rechaza el ingreso de la cuota de administracion cuando la solicitud ya
   * tiene seguro, el amparo es '01', el concepto es '02' y la cuota ya esta
   * asegurada.
   * RN-007: la cuota de administracion ya esta asegurada (Mantis 55289).
   * Origen: PRC_VALIDA_FECHA de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE PLS_INTEGER := P_CTX.VALORES.FIRST;
  BEGIN
    IF V_INDICE IS NULL OR P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    IF P_CTX.TIENE_SEGURO
       AND P_CTX.TIENE_CUOTA
       AND P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CUOTA_YA_ASEGURADA, 'RN-007');
    END IF;
  END PRC_VALIDAR_CUOTA_ASEGURADA;

  /*
   * Modulo de Indemnizacion: busca el ultimo siniestro de la solicitud (obligatorio)
   * y rechaza el aumento si el estado de pago es '02' o '03' y el siniestro no
   * esta en estado '03'. No escribe: la correccion de la liquidacion va en la
   * persistencia.
   * RN-013: siniestro objetado o suspendido bloquea los aumentos.
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion (carga SINIESTRO, ESTADO_PAGO y ESTADO_SINIESTRO).
   */
  PROCEDURE PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA                CONSTANT VARCHAR2(20) := 'RN-013';
    C_PAGO_OBJETADO        CONSTANT VARCHAR2(2)  := '02';
    C_PAGO_SUSPENDIDO      CONSTANT VARCHAR2(2)  := '03';
    C_SINIESTRO_SUSPENDIDO CONSTANT VARCHAR2(2)  := '03';
  BEGIN
    IF NVL(P_CTX.MODULO, ' ') <> C_CNF_MODULO_INDEMNIZACION THEN
      RETURN;
    END IF;
    SELECT S.SNA_NMRO_SNSTRO, S.SNA_ESTDO_PGO, S.SNA_ESTDO_SNSTRO
      INTO P_CTX.SINIESTRO, P_CTX.ESTADO_PAGO, P_CTX.ESTADO_SINIESTRO
      FROM (SELECT A.SNA_NMRO_SNSTRO, A.SNA_ESTDO_PGO, A.SNA_ESTDO_SNSTRO
              FROM AVSOS_SNSTROS A
             WHERE A.SNA_NMRO_ITEM = P_CTX.SOLICITUD
               AND A.SNA_NMRO_PLZA = P_CTX.POLIZA
               AND A.SNA_CLSE_PLZA = P_CTX.CLASE_POLIZA
               AND A.SNA_RAM_CDGO  = P_CTX.RAMO
             ORDER BY A.SNA_NMRO_SNSTRO DESC) S
     WHERE ROWNUM = 1;
    IF P_CTX.ESTADO_PAGO IN (C_PAGO_OBJETADO, C_PAGO_SUSPENDIDO)
       AND NVL(P_CTX.ESTADO_SINIESTRO, ' ') <> C_SINIESTRO_SUSPENDIDO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_OBJETADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_NO_ENCONTRADO, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_SINIESTRO_INDEMNIZACION;

  /*
   * Valida estrato, area, ciudad y direccion de los datos enviados segun la
   * novedad: variante SES (ingreso), DRC (cambio de inmueble), DRC2
   * (modificacion de datos) y DIR (direccion de riesgo). En el ingreso la
   * direccion es opcional. La direccion estandarizada queda en DIRECCION_ESTANDAR.
   * Reglas: ninguna propia (cada validacion lleva su regla RN-040 a RN-043 con la variante).
   * Origen: INGRESO_SEGURO, CAMBIO_INMUEBLE, modificacion de datos e ingreso de direccion de la forma.
   * @param P_ENTRADA Datos de entrada (P_ESTRATO, P_AREA, P_CIUDAD, P_DIRECCION).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    V_VARIANTE  VARCHAR2(4);
    V_DIRECCION VARCHAR2(200) := P_ENTRADA.P_DIRECCION;
  BEGIN
    V_VARIANTE := CASE P_CTX.NOVEDAD
                    WHEN C_NOV_INGRESO         THEN 'SES'
                    WHEN C_NOV_CAMBIO_INMUEBLE THEN 'DRC'
                    WHEN C_NOV_MODIFICACION    THEN 'DRC2'
                    WHEN C_NOV_DIRECCION       THEN 'DIR'
                  END;
    IF V_VARIANTE IS NULL THEN
      RETURN;
    END IF;
    PRC_VALIDAR_ESTRATO(P_ENTRADA.P_ESTRATO, 'RN-040-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    PRC_VALIDAR_AREA(P_ENTRADA.P_AREA, 'RN-041-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    PRC_VALIDAR_CIUDAD(P_ENTRADA.P_CIUDAD, 'RN-042-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) OR (P_CTX.NOVEDAD = C_NOV_INGRESO AND V_DIRECCION IS NULL) THEN
      RETURN;
    END IF;
    PRC_ESTANDARIZAR_DIRECCION(V_DIRECCION, 'RN-043-' || V_VARIANTE, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.DIRECCION_ESTANDAR := V_DIRECCION;
    END IF;
  END PRC_VALIDAR_CAMPOS_DIRECCION;

  /*
   * Decide que hacer con el rechazo cargado en P_CTX.RECHAZO. Tipo 'E': rechaza
   * con la descripcion. Otro tipo: continua solo con P_CONFIRMA_CONTINUAR = 'S'
   * (ingreso con amparo 13 y rechazo 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_2;
   * otros rechazos del amparo 13 en el ingreso son error). En el retiro solo el
   * amparo de tipo 'B' pregunta (rechazar la novedad); los demas continuan.
   * Con P_RECHAZAR_NOVEDAD = 'S' marca REGISTRAR_RECHAZO. El mensaje usa el
   * prefijo de la novedad enviada (P_CTX.NOVEDAD_ENVIADA).
   * RN-NEW-39, RN-NEW-65, RN-NEW-54, RN-NEW-69, RN-NEW-70: manejo del rechazo.
   * Origen: INGRESO_SEGURO, AUMENTO_SEGURO, RETIRO_SEGURO y CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada (confirmaciones y P_RECHAZAR_NOVEDAD).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DECIDIR_RECHAZO(P_ENTRADA IN T_ENTRADA,
                                P_CTX     IN OUT T_CONTEXTO) IS
    C_SI                 CONSTANT VARCHAR2(1) := 'S';
    C_NO                 CONSTANT VARCHAR2(1) := 'N';
    C_TIPO_ERROR         CONSTANT VARCHAR2(1) := 'E';
    C_TIPO_AMPARO_BASICO CONSTANT VARCHAR2(1) := 'B';
    V_REGLA              VARCHAR2(20);
    V_ES_CP              BOOLEAN;
    V_ES_CP_DOBLE        BOOLEAN;
  BEGIN
    IF P_CTX.RECHAZO IS NULL THEN
      RETURN;
    END IF;
    PRC_CONSULTAR_RECHAZO(P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    V_REGLA := CASE P_CTX.NOVEDAD_ENVIADA
                 WHEN C_NOV_INGRESO         THEN 'RN-NEW-39'
                 WHEN C_NOV_AUMENTO         THEN 'RN-NEW-65'
                 WHEN C_NOV_CAMBIO_INMUEBLE THEN 'RN-NEW-69'
                 ELSE 'RN-NEW-54'
               END;
    P_CTX.COMPLEMENTO := FUN_PREFIJO_RECHAZO(P_CTX.NOVEDAD_ENVIADA) || ' ' || P_CTX.RECHAZO_DESCRIPCION;
    V_ES_CP := CASE WHEN P_CTX.NOVEDAD = C_NOV_INGRESO
                     AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN TRUE ELSE FALSE END;
    V_ES_CP_DOBLE := CASE WHEN V_ES_CP
                           AND P_CTX.RECHAZO IN (TO_CHAR(C_CNF_RECHAZO_CP_1), TO_CHAR(C_CNF_RECHAZO_CP_2))
                          THEN TRUE ELSE FALSE END;
    IF P_CTX.RECHAZO_TIPO = C_TIPO_ERROR THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_VALIDACION, V_REGLA);
    ELSIF V_ES_CP AND NOT V_ES_CP_DOBLE THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_VALIDACION, V_REGLA);
    ELSIF P_CTX.NOVEDAD = C_NOV_RETIRO THEN
      IF P_CTX.AMPARO_TIPO = C_TIPO_AMPARO_BASICO
         AND NVL(P_ENTRADA.P_RECHAZAR_NOVEDAD, C_NO) = C_SI THEN
        P_CTX.REGISTRAR_RECHAZO := TRUE;
      END IF;
    ELSIF NVL(P_ENTRADA.P_RECHAZAR_NOVEDAD, C_NO) = C_SI THEN
      P_CTX.REGISTRAR_RECHAZO := TRUE;
    ELSIF NVL(P_ENTRADA.P_CONFIRMA_CONTINUAR, C_NO) <> C_SI
          OR (V_ES_CP_DOBLE AND NVL(P_ENTRADA.P_CONFIRMA_CONTINUAR_2, C_NO) <> C_SI) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_NO_CONFIRMADO, V_REGLA);
    END IF;
  END PRC_DECIDIR_RECHAZO;

  /*
   * Ingreso: ejecuta la validacion manual una sola vez con el primer concepto
   * que no se omite (el '02' en cero se omite) y decide sobre el rechazo. Para
   * amparos distintos de '01' con valor vigente distinto de cero fuerza el
   * rechazo 21 (ya asegurado).
   * RN-NEW-37: rechazo 21 forzado en amparos distintos de '01' ya asegurados.
   * RN-NEW-38: PRC_VALIDA_MANUAL una sola vez (primer registro).
   * RN-NEW-39: decision sobre el rechazo.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_FORZAR   BOOLEAN;
  BEGIN
    WHILE V_INDICE IS NOT NULL
          AND P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA
          AND NVL(P_CTX.VALORES(V_INDICE).NUEVO_VALOR, 0) = 0 LOOP
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    IF V_INDICE IS NULL THEN
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.VALORES(V_INDICE);
    V_FORZAR := CASE WHEN P_CTX.AMPARO <> C_CNF_AMPARO_BASICO
                      AND NVL(V_CONCEPTO.VALOR_ACTUAL, 0) <> 0 THEN TRUE ELSE FALSE END;
    P_CTX.RECHAZO := NULL;
    IF V_FORZAR THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    END IF;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    IF V_FORZAR AND P_CTX.RECHAZO IS NULL THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    END IF;
    PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-38', SQLCODE);
  END PRC_VALIDAR_MANUAL_INGRESO;

  /*
   * Aumento: por cada concepto enviado ejecuta la validacion manual con la
   * fecha con hora actual. Si la fecha de la novedad es menor a la fecha de
   * ingreso fuerza el rechazo 5. Luego decide sobre el rechazo y termina al
   * primer error o rechazo a registrar.
   * RN-NEW-65: validacion manual del aumento y decision sobre el rechazo.
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_FECHA    DATE;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      V_FECHA    := V_CONCEPTO.FECHA_NOVEDAD;
      V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(V_FECHA);
      P_CTX.RECHAZO := NULL;
      PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        IF V_FECHA < P_CTX.FECHA_INGRESO THEN
          P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_FECHA_ANTERIOR);
        END IF;
        PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-65', SQLCODE);
  END PRC_VALIDAR_MANUAL_AUMENTO;

  /*
   * Cambio de inmueble con anexo de hogar: si el riesgo tiene un amparo con
   * tarificacion externa ejecuta la validacion manual con el concepto '26'
   * (novedad de ingreso). El rechazo devuelto se ignora porque el anexo de
   * hogar siempre se retira en el cambio de inmueble (GGM 26/08/2016).
   * RN-026-CI: validacion del anexo de hogar en el cambio de inmueble.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-026-CI';
    C_TARIFICACION_EXT   CONSTANT VARCHAR2(1)  := 'S';
    C_TIPO_ADICIONAL     CONSTANT VARCHAR2(1)  := 'A';
    V_VALOR              NUMBER;
    V_AMPARO_HOGAR       VARCHAR2(2);
    V_CONCEPTO           T_VALOR_CONCEPTO;
    V_AMPARO_ORIGINAL    VARCHAR2(2) := P_CTX.AMPARO;
    V_TIPO_ORIGINAL      VARCHAR2(1) := P_CTX.AMPARO_TIPO;
    V_ENVIADA_ORIGINAL   VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO
      INTO V_VALOR, V_AMPARO_HOGAR
      FROM RSGOS_VGNTES_AMPRO R
     INNER JOIN AMPROS_PRDCTO A ON A.APR_CDGO_AMPRO = R.RVA_CDGO_AMPRO
     WHERE R.RVA_NMRO_ITEM = P_CTX.SOLICITUD
       AND A.APR_RAM_CDGO = P_CTX.RAMO
       AND A.APR_TRFCION_EXTRNA = C_TARIFICACION_EXT;
    V_CONCEPTO.CONCEPTO     := C_CNF_CONCEPTO_ANEXO_HOGAR;
    V_CONCEPTO.VALOR_ACTUAL := V_VALOR;
    V_CONCEPTO.NUEVO_VALOR  := V_VALOR;
    V_CONCEPTO.FECHA_NOVEDAD := P_CTX.FECHA_NOVEDAD;
    IF P_CTX.VALORES.COUNT > 0 THEN
      V_CONCEPTO.FECHA_NOVEDAD := P_CTX.VALORES(P_CTX.VALORES.FIRST).FECHA_NOVEDAD;
    END IF;
    P_CTX.AMPARO          := V_AMPARO_HOGAR;
    P_CTX.AMPARO_TIPO     := C_TIPO_ADICIONAL;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
    P_CTX.RECHAZO         := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    P_CTX.AMPARO_TIPO     := V_TIPO_ORIGINAL;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
    P_CTX.RECHAZO         := NULL;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin anexo de hogar');
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_HOGAR, C_REGLA);
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.AMPARO_TIPO     := V_TIPO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_ANEXO_HOGAR_CAMBIO;

  /*
   * Cambio de inmueble: por cada concepto ejecuta la validacion manual con la
   * novedad de cambio (07) y decide sobre el rechazo (mensaje 'No se puede
   * realizar el cambio de inmueble.'). Termina al primer error o rechazo a registrar.
   * RN-NEW-69: validacion manual del cambio de inmueble y decision sobre el rechazo.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA IN T_ENTRADA,
                                      P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE           PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    P_CTX.NOVEDAD_ENVIADA := C_NOV_CAMBIO_INMUEBLE;
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      P_CTX.RECHAZO := NULL;
      PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-69', SQLCODE);
  END PRC_VALIDAR_MANUAL_CAMBIO;

  /*
   * Cambio de inmueble: por cada amparo adicional del ramo (tipo 'A', sin
   * tarificacion externa) ejecuta la validacion manual de retiro con su primer
   * concepto vigente y decide sobre el rechazo (mensaje 'No se puede realizar
   * el retiro al seguro.'). Termina al primer error o rechazo a registrar.
   * RN-NEW-70: validacion manual del retiro de los amparos adicionales.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA            CONSTANT VARCHAR2(20) := 'RN-NEW-70';
    C_TIPO_ADICIONAL   CONSTANT VARCHAR2(1)  := 'A';
    C_SIN_TARIFICACION CONSTANT VARCHAR2(1)  := 'N';
    CURSOR C_ADICIONALES(P_RAMO VARCHAR2) IS
      SELECT APR_CDGO_AMPRO
        FROM AMPROS_PRDCTO
       WHERE APR_RAM_CDGO = P_RAMO
         AND APR_TPO_AMPRO = C_TIPO_ADICIONAL
         AND NVL(APR_TRFCION_EXTRNA, C_SIN_TARIFICACION) = C_SIN_TARIFICACION
       ORDER BY APR_CDGO_AMPRO;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_AMPARO_ORIGINAL  VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    V_CONCEPTO.FECHA_NOVEDAD := P_CTX.FECHA_NOVEDAD;
    IF P_CTX.VALORES.COUNT > 0 THEN
      V_CONCEPTO.FECHA_NOVEDAD := P_CTX.VALORES(P_CTX.VALORES.FIRST).FECHA_NOVEDAD;
    END IF;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(V_CONCEPTO.FECHA_NOVEDAD);
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    FOR R_AMPARO IN C_ADICIONALES(P_CTX.RAMO) LOOP
      V_CONCEPTO.CONCEPTO := NULL;
      BEGIN
        SELECT V.RVL_CNCPTO_VLOR, V.RVL_VLOR
          INTO V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
          FROM (SELECT A.RVL_CNCPTO_VLOR, A.RVL_VLOR
                  FROM RSGOS_VGNTES_AVLOR A
                 INNER JOIN VLRES_PRDCTO P
                    ON P.VPR_RAM_CDGO = A.RVL_RAM_CDGO AND P.VPR_CDGO = A.RVL_CNCPTO_VLOR
                 WHERE A.RVL_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                   AND A.RVL_RAM_CDGO   = P_CTX.RAMO
                   AND A.RVL_NMRO_ITEM  = P_CTX.SOLICITUD
                   AND A.RVL_NMRO_PLZA  = P_CTX.POLIZA
                   AND A.RVL_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                 ORDER BY A.RVL_CNCPTO_VLOR) V
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_CONCEPTO.CONCEPTO := NULL;
      END;
      IF V_CONCEPTO.CONCEPTO IS NOT NULL THEN
        V_CONCEPTO.NUEVO_VALOR := V_CONCEPTO.VALOR_ACTUAL;
        P_CTX.AMPARO  := R_AMPARO.APR_CDGO_AMPRO;
        P_CTX.RECHAZO := NULL;
        PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
        IF NOT FUN_HAY_ERROR(P_CTX) THEN
          PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
        END IF;
        IF FUN_HAY_ERROR(P_CTX) AND P_CTX.RESULTADO.REGLA = 'RN-NEW-54' THEN
          P_CTX.RESULTADO.REGLA := C_REGLA;
        END IF;
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
    END LOOP;
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_ADICIONALES;

  /*
   * Retiro del amparo basico: ejecuta la validacion manual una sola vez con
   * el primer amparo del ramo en orden descendente y su primer concepto
   * vigente, y decide sobre el rechazo. Solo el amparo de tipo 'B' pregunta
   * (rechazar la novedad); los demas continuan.
   * RN-NEW-54: validacion manual del retiro del basico.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA IN T_ENTRADA,
                                      P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA           CONSTANT VARCHAR2(20) := 'RN-NEW-54';
    V_CONCEPTO        T_VALOR_CONCEPTO;
    V_AMPARO_RETIRO   VARCHAR2(2);
    V_AMPARO_ORIGINAL VARCHAR2(2) := P_CTX.AMPARO;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    SELECT R.APR_CDGO_AMPRO, R.RVL_CNCPTO_VLOR, R.RVL_VLOR
      INTO V_AMPARO_RETIRO, V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
      FROM (SELECT A.APR_CDGO_AMPRO, V.RVL_CNCPTO_VLOR, V.RVL_VLOR
              FROM AMPROS_PRDCTO A
             INNER JOIN RSGOS_VGNTES_AVLOR V
                ON V.RVL_CDGO_AMPRO = A.APR_CDGO_AMPRO AND V.RVL_RAM_CDGO = A.APR_RAM_CDGO
             INNER JOIN VLRES_PRDCTO P
                ON P.VPR_RAM_CDGO = V.RVL_RAM_CDGO AND P.VPR_CDGO = V.RVL_CNCPTO_VLOR
             WHERE A.APR_RAM_CDGO  = P_CTX.RAMO
               AND V.RVL_NMRO_ITEM = P_CTX.SOLICITUD
               AND V.RVL_NMRO_PLZA = P_CTX.POLIZA
               AND V.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
             ORDER BY A.APR_CDGO_AMPRO DESC, V.RVL_CNCPTO_VLOR) R
     WHERE ROWNUM = 1;
    V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(NVL(P_CTX.FECHA_NOVEDAD, FUN_PRIMER_DIA_MES(P_CTX.PERIODO)));
    P_CTX.AMPARO  := V_AMPARO_RETIRO;
    P_CTX.RECHAZO := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO := V_AMPARO_ORIGINAL;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin conceptos vigentes');
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_RETIRO;

  /*
   * Retiro de cuota: ejecuta la validacion manual (novedad de retiro) sobre el
   * concepto '02' vigente del primer amparo del ramo en orden descendente y
   * decide sobre el rechazo (mensaje 'No se puede realizar el retiro al seguro.').
   * Con novedad juridica agrega el aviso de solicitud siniestrada.
   * RN-NEW-60: validacion manual del retiro de cuota.
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA IN T_ENTRADA,
                                     P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-NEW-60';
    C_JURIDICO_SINIESTRO CONSTANT PLS_INTEGER  := 1;
    V_CONCEPTO           T_VALOR_CONCEPTO;
    V_AMPARO_CUOTA       VARCHAR2(2);
    V_AMPARO_ORIGINAL    VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL   VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    IF P_CTX.JURIDICO = C_JURIDICO_SINIESTRO THEN
      P_CTX.COMPLEMENTO := NULL;
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SOLICITUD_SINIESTRADA, C_REGLA);
    END IF;
    SELECT R.APR_CDGO_AMPRO, R.RVL_CNCPTO_VLOR, R.RVL_VLOR
      INTO V_AMPARO_CUOTA, V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
      FROM (SELECT A.APR_CDGO_AMPRO, V.RVL_CNCPTO_VLOR, V.RVL_VLOR
              FROM AMPROS_PRDCTO A
             INNER JOIN RSGOS_VGNTES_AVLOR V
                ON V.RVL_CDGO_AMPRO = A.APR_CDGO_AMPRO AND V.RVL_RAM_CDGO = A.APR_RAM_CDGO
             WHERE A.APR_RAM_CDGO     = P_CTX.RAMO
               AND V.RVL_CNCPTO_VLOR  = C_CNF_CONCEPTO_CUOTA
               AND V.RVL_NMRO_ITEM    = P_CTX.SOLICITUD
               AND V.RVL_NMRO_PLZA    = P_CTX.POLIZA
               AND V.RVL_CLSE_PLZA    = P_CTX.CLASE_POLIZA
             ORDER BY A.APR_CDGO_AMPRO DESC) R
     WHERE ROWNUM = 1;
    V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(NVL(P_CTX.FECHA_NOVEDAD, FUN_PRIMER_DIA_MES(P_CTX.PERIODO)));
    P_CTX.AMPARO          := V_AMPARO_CUOTA;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    P_CTX.RECHAZO         := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
    END IF;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
    IF FUN_HAY_ERROR(P_CTX) AND P_CTX.RESULTADO.REGLA = 'RN-NEW-54' THEN
      P_CTX.RESULTADO.REGLA := C_REGLA;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin concepto 02 vigente');
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_CUOTA;

  /*
   * Cesion: por cada amparo adicional vigente (tipo 'A', estado 'V') que la
   * solicitud tuvo, exige la fecha de ingreso original del amparo
   * (REN_TPO_NVDAD = '01'). En el anexo de hogar (tarificacion externa) no
   * exige esa fecha: con la solicitud siniestrada lo omite y si no lo valida con
   * la validacion manual de ingreso en la poliza destino sobre el primer dia
   * del periodo. El rechazo 73 se ignora (Mantis 43578) y cualquier otro rechazo
   * solo deja sin ingresar ese amparo.
   * RN-NEW-84: ingreso de los adicionales vigentes en la poliza destino.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada (P_POLIZA_DESTINO).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-NEW-84';
    C_TIPO_ADICIONAL     CONSTANT VARCHAR2(1)  := 'A';
    C_TARIFICACION_EXT   CONSTANT VARCHAR2(1)  := 'S';
    C_JURIDICO_SINIESTRO CONSTANT PLS_INTEGER  := 1;
    CURSOR C_ADICIONALES(P_RAMO VARCHAR2) IS
      SELECT APR_CDGO_AMPRO, NVL(APR_TRFCION_EXTRNA, 'N') AS TARIFICACION
        FROM AMPROS_PRDCTO
       WHERE APR_RAM_CDGO = P_RAMO
         AND APR_TPO_AMPRO = C_TIPO_ADICIONAL
         AND APR_ESTDO_AMPRO = C_CNF_ESTADO_VIGENTE
       ORDER BY APR_CDGO_AMPRO;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_FECHA_ORIGINAL   DATE;
    V_AMPARO_ORIGINAL  VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_POLIZA_ORIGINAL  NUMBER      := P_CTX.POLIZA;
  BEGIN
    FOR R_AMPARO IN C_ADICIONALES(P_CTX.RAMO) LOOP
      V_CONCEPTO.CONCEPTO := NULL;
      BEGIN
        SELECT H.RAV_CNCPTO_VLOR, H.RAV_VLOR
          INTO V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
          FROM (SELECT A.RAV_CNCPTO_VLOR, A.RAV_VLOR
                  FROM RSGOS_RCBOS_AVLOR A
                 INNER JOIN VLRES_PRDCTO P
                    ON P.VPR_RAM_CDGO = A.RAV_RAM_CDGO AND P.VPR_CDGO = A.RAV_CNCPTO_VLOR
                 WHERE A.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                   AND A.RAV_RAM_CDGO   = P_CTX.RAMO
                   AND A.RAV_NMRO_ITEM  = P_CTX.SOLICITUD
                   AND A.RAV_NMRO_PLZA  = P_CTX.POLIZA
                   AND A.RAV_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                   AND A.RAV_CNCPTO_VLOR NOT IN (C_CNF_CONCEPTO_CUOTA, C_CNF_CONCEPTO_RYR_ORIGEN)
                   AND A.RAV_FCHA_MDFCCION =
                       (SELECT MAX(M.RAV_FCHA_MDFCCION)
                          FROM RSGOS_RCBOS_AVLOR M
                         WHERE M.RAV_RAM_CDGO   = P_CTX.RAMO
                           AND M.RAV_NMRO_ITEM  = P_CTX.SOLICITUD
                           AND M.RAV_NMRO_PLZA  = P_CTX.POLIZA
                           AND M.RAV_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                           AND M.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO)
                 ORDER BY A.RAV_CNCPTO_VLOR) H
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_CONCEPTO.CONCEPTO := NULL;
      END;
      IF V_CONCEPTO.CONCEPTO IS NOT NULL AND R_AMPARO.TARIFICACION = C_TARIFICACION_EXT THEN
        IF P_CTX.JURIDICO <> C_JURIDICO_SINIESTRO THEN
          V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
          V_CONCEPTO.FECHA_NOVEDAD := FUN_PRIMER_DIA_MES(P_CTX.PERIODO);
          P_CTX.AMPARO          := R_AMPARO.APR_CDGO_AMPRO;
          P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
          P_CTX.POLIZA          := NVL(NVL(P_CTX.POLIZA_DESTINO, P_ENTRADA.P_POLIZA_DESTINO), P_CTX.POLIZA);
          P_CTX.RECHAZO         := NULL;
          PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
          P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
          P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
          P_CTX.POLIZA          := V_POLIZA_ORIGINAL;
          P_CTX.RECHAZO         := NULL;
        END IF;
      ELSIF V_CONCEPTO.CONCEPTO IS NOT NULL THEN
        SELECT MIN(N.REN_FCHA_NVDAD)
          INTO V_FECHA_ORIGINAL
          FROM RSGOS_RCBOS_NVDAD N
         WHERE N.REN_NMRO_ITEM  = P_CTX.SOLICITUD
           AND N.REN_RAM_CDGO   = P_CTX.RAMO
           AND N.REN_NMRO_PLZA  = P_CTX.POLIZA
           AND N.REN_CLSE_PLZA  = P_CTX.CLASE_POLIZA
           AND N.REN_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
           AND N.REN_TPO_NVDAD  = C_NOV_INGRESO;
        IF V_FECHA_ORIGINAL IS NULL THEN
          P_CTX.COMPLEMENTO := 'Amparo: ' || R_AMPARO.APR_CDGO_AMPRO;
          PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA, C_REGLA);
        END IF;
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      P_CTX.POLIZA          := V_POLIZA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_ADICIONALES_CESION;
