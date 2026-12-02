  /* ======================================================================
     SECCION 3: validaciones de campo, reglas por discriminador y calculos.
     Ningun procedimiento de esta seccion escribe en la base de datos.
     ====================================================================== */

  /*
   * Rechaza la novedad si la poliza es del NIT bloqueado, individual, de
   * garantia 820, o no esta vigente y la novedad no es cesion.
   * RN-004: la poliza del NIT C_CNF_NIT_BLOQUEADO no admite novedades.
   * RN-002: poliza individual (rama inalcanzable en la forma, se replica).
   * RN-003: poliza con tipo de riesgo 'CUM' (garantia 820).
   * RN-NEW-23: poliza no vigente solo admite la cesion.
   * Origen: DESPLEGAR_DATOS y HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    C_TIPO_INDIVIDUAL CONSTANT VARCHAR2(1) := 'I';
    V_EXISTE_NIT      PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_EXISTE_NIT
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_PRS_NMRO_IDNTFCCION = C_CNF_NIT_BLOQUEADO;
    IF V_EXISTE_NIT > 0 THEN
      P_CTX.COMPLEMENTO := 'Poliza ' || P_CTX.POLIZA || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NIT_BLOQUEADO, 'RN-004');
    ELSIF P_CTX.TIPO_POLIZA = C_TIPO_INDIVIDUAL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_INDIVIDUAL, 'RN-002');
    ELSIF P_CTX.TIPO_RIESGO = C_CNF_TIPO_RIESGO_GARANTIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_GARANTIA_820, 'RN-003');
    ELSIF NVL(P_CTX.ESTADO_POLIZA, ' ') <> C_CNF_ESTADO_VIGENTE
          AND P_CTX.NOVEDAD <> C_NOV_CESION THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_VIGENTE, 'RN-NEW-23');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-004', SQLCODE);
  END PRC_VALIDAR_POLIZA_NOVEDAD;

  /*
   * Con convenio vigente rechaza el aumento del amparo integral y avisa que
   * la cesion no toma las tasas del convenio.
   * RN-NEW-21: convenio con amparo '08' y novedad 04 rechaza; novedad 06 avisa.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CONVENIO_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF NOT P_CTX.INGRESO_POR_CONVENIO THEN
      RETURN;
    END IF;
    IF P_CTX.AMPARO = C_CNF_AMPARO_INTEGRAL AND P_CTX.NOVEDAD = C_NOV_AUMENTO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONVENIO_AUMENTO_INTEGRAL, 'RN-NEW-21');
    ELSIF P_CTX.NOVEDAD = C_NOV_CESION THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CESION_SIN_TASAS_CONVENIO, 'RN-NEW-21');
    END IF;
  END PRC_VALIDAR_CONVENIO_NOVEDAD;

  /*
   * Rechaza las novedades no permitidas para el amparo.
   * RN-NEW-24: amparos '02' y '03' no admiten novedades; los amparos con
   *            APR_LMTCION_TPO = 'S' rechazan 04, 05, 03, 10, 15 y 17.
   * RN-014: el reingreso solo rechaza '02' y '03' (no exige amparo '01').
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    C_LIMITACION_SI CONSTANT VARCHAR2(1) := 'S';
    V_REGLA         VARCHAR2(30) := 'RN-NEW-24';
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2) THEN
      IF P_CTX.NOVEDAD = C_NOV_REINGRESO THEN
        V_REGLA := 'RN-014';
      END IF;
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_SIN_NOVEDADES, V_REGLA);
    ELSIF NVL(P_CTX.AMPARO_LIMITACION, ' ') = C_LIMITACION_SI
          AND P_CTX.NOVEDAD IN (C_NOV_AUMENTO, C_NOV_REINGRESO, C_NOV_MODIFICACION,
                                C_NOV_DEVOLUCION_POLIZA, C_NOV_RETIRO_CUOTA, C_NOV_DIRECCION) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO, V_REGLA);
    END IF;
  END PRC_VALIDAR_AMPARO_NOVEDAD;

  /*
   * Consulta si el arrendatario es un cliente restringido. Los resultados '1'
   * y '2' rechazan (DA-08).
   * RN-NEW-22: con poliza vigente y novedad distinta de retiro.
   * Origen: HACER_COMMIT de la forma (CLIENTE_RESTRINGIDO).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CLIENTE_RESTRINGIDO(P_CTX IN OUT T_CONTEXTO) IS
    C_RESTRINGIDO_1  CONSTANT VARCHAR2(1) := '1';
    C_RESTRINGIDO_2  CONSTANT VARCHAR2(1) := '2';
    C_PARAM_VALIDAR  CONSTANT VARCHAR2(1) := 'S';
    V_ESTA           VARCHAR2(1);
    V_TIPO_RESPUESTA VARCHAR2(10);
    V_MENSAJE        VARCHAR2(500);
  BEGIN
    IF NVL(P_CTX.ESTADO_POLIZA, ' ') <> C_CNF_ESTADO_VIGENTE OR P_CTX.NOVEDAD = C_NOV_RETIRO THEN
      RETURN;
    END IF;
    -- PENDIENTE: confirmar la firma de ADMSISA.CLIENTE_RESTRINGIDO (se toma de la llamada de la forma)
    ADMSISA.CLIENTE_RESTRINGIDO(P_CTX.TIPO_ID_ARRENDATARIO, P_CTX.NUMERO_ID_ARRENDATARIO,
                                V_ESTA, V_TIPO_RESPUESTA, V_MENSAJE,
                                P_CTX.MODULO, P_CTX.NOVEDAD, C_PARAM_VALIDAR);
    IF V_ESTA IN (C_RESTRINGIDO_1, C_RESTRINGIDO_2) THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 500);
      PRC_SET_ERROR(P_CTX, C_ERR_CLIENTE_RESTRINGIDO, 'RN-NEW-22');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-22', SQLCODE);
  END PRC_VALIDAR_CLIENTE_RESTRINGIDO;

  /*
   * Verifica que el destino del inmueble tenga valores de tipo de inmueble.
   * Solo usa el destino, igual que la forma.
   * RN-NEW-19: cuenta V_TIPO_INMUEBLE con VALOR = destino; si es 0 rechaza.
   * Origen: HACER_COMMIT de la forma (Mantis 70747).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_TIPO_INMUEBLE(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM V_TIPO_INMUEBLE
     WHERE VALOR = P_CTX.DESTINO_INMUEBLE;
    IF V_CANTIDAD = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_TIPO_INMUEBLE_DESTINO, 'RN-NEW-19');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-19', SQLCODE);
  END PRC_VALIDAR_TIPO_INMUEBLE;

  /*
   * Exige area mayor que cero para el amparo '11' con destino comercial.
   * RN-NEW-20: amparo '11', destino 'C' y novedad distinta de retiro.
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada (area y destino enviados).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    C_DESTINO_COMERCIAL CONSTANT VARCHAR2(1) := 'C';
    V_DESTINO           VARCHAR2(1) := NVL(P_ENTRADA.P_DESTINO_INMUEBLE, P_CTX.DESTINO_INMUEBLE);
  BEGIN
    IF P_CTX.AMPARO = C_CNF_AMPARO_METRAJE
       AND V_DESTINO = C_DESTINO_COMERCIAL
       AND P_CTX.NOVEDAD <> C_NOV_RETIRO
       AND NVL(P_ENTRADA.P_AREA, 0) = 0
       AND NVL(P_CTX.AREA, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_METRAJE_REQUERIDO, 'RN-NEW-20');
    END IF;
  END PRC_VALIDAR_METRAJE_AMPARO_11;

  /*
   * Valida que el estrato este entre el minimo y el maximo permitidos.
   * RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de los estratos SES, DRC, DRC2 y DIR.
   * @param P_ESTRATO Estrato a validar (puede ser nulo).
   * @param P_REGLA   Etiqueta de la variante (RN-040-SES, RN-040-DRC, RN-040-DRC2 o RN-040-DIR).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ESTRATO(P_ESTRATO IN NUMBER,
                                P_REGLA   IN VARCHAR2,
                                P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ESTRATO IS NOT NULL
       AND (P_ESTRATO NOT BETWEEN C_CNF_ESTRATO_MINIMO AND C_CNF_ESTRATO_MAXIMO
            OR P_ESTRATO <> TRUNC(P_ESTRATO)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_ESTRATO_INVALIDO, P_REGLA);
    END IF;
  END PRC_VALIDAR_ESTRATO;

  /*
   * Valida que el area este entre el minimo y el maximo en metros cuadrados.
   * RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de las areas SES, DRC, DRC2 y DIR.
   * @param P_AREA  Area a validar (puede ser nula).
   * @param P_REGLA Etiqueta de la variante (RN-041-SES, RN-041-DRC, RN-041-DRC2 o RN-041-DIR).
   * @param P_CTX   Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AREA(P_AREA  IN NUMBER,
                             P_REGLA IN VARCHAR2,
                             P_CTX   IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_AREA IS NOT NULL
       AND (P_AREA < C_CNF_AREA_MINIMA OR P_AREA > C_CNF_AREA_MAXIMA) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AREA_INVALIDA, P_REGLA);
    END IF;
  END PRC_VALIDAR_AREA;

  /*
   * Valida que la ciudad tenga cobertura y existe en la division politica, y
   * carga su nombre en el contexto.
   * RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de la ciudad en SES, DRC, DRC2 y DIR.
   * @param P_CIUDAD Codigo de la ciudad (puede ser nulo).
   * @param P_REGLA  Etiqueta de la variante (RN-042-SES, RN-042-DRC, RN-042-DRC2 o RN-042-DIR).
   * @param P_CTX    Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CIUDAD(P_CIUDAD IN VARCHAR2,
                               P_REGLA  IN VARCHAR2,
                               P_CTX    IN OUT T_CONTEXTO) IS
    C_SIN_COBERTURA CONSTANT VARCHAR2(1) := 'N';
    V_NOMBRE        V_DIVISION_POLITICAS.NOM_CIU%TYPE;
  BEGIN
    IF P_CIUDAD IS NULL THEN
      RETURN;
    END IF;
    IF FUN_CIUDADES_AUTORIZADAS(P_CIUDAD, P_CTX.SUCURSAL) = C_SIN_COBERTURA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_SIN_COBERTURA, P_REGLA);
      RETURN;
    END IF;
    SELECT NOM_CIU
      INTO V_NOMBRE
      FROM V_DIVISION_POLITICAS
     WHERE CODAZZI_CIU = P_CIUDAD
       AND ROWNUM = 1;
    P_CTX.NOMBRE_CIUDAD := V_NOMBRE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_NO_ENCONTRADA, P_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, P_REGLA, SQLCODE);
  END PRC_VALIDAR_CIUDAD;

  /*
   * Estandariza la direccion con PK_TERCEROS. La direccion queda estandarizada;
   * si es nula o la rutina devuelve mensaje, rechaza y deja el mensaje en el complemento.
   * RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de la direccion en SES, DRC, DRC2 y DIR.
   * @param P_DIRECCION Direccion enviada; sale estandarizada.
   * @param P_REGLA     Etiqueta de la variante (RN-043-SES, RN-043-DRC, RN-043-DRC2 o RN-043-DIR).
   * @param P_CTX       Contexto de la operacion.
   */
  PROCEDURE PRC_ESTANDARIZAR_DIRECCION(P_DIRECCION IN OUT VARCHAR2,
                                       P_REGLA     IN     VARCHAR2,
                                       P_CTX       IN OUT T_CONTEXTO) IS
    V_ESTANDAR VARCHAR2(200) := P_DIRECCION;
    V_MENSAJE  VARCHAR2(500);
  BEGIN
    IF P_DIRECCION IS NOT NULL THEN
      -- PENDIENTE: confirmar la firma de ADMSISA.PK_TERCEROS.PRC_VALIDAR_DIRECCION (direccion IN OUT, mensaje OUT)
      ADMSISA.PK_TERCEROS.PRC_VALIDAR_DIRECCION(V_ESTANDAR, V_MENSAJE);
      P_DIRECCION := V_ESTANDAR;
      P_CTX.DIRECCION_ESTANDAR := V_ESTANDAR;
    END IF;
    IF P_DIRECCION IS NULL OR V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 500);
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_ESTANDAR, P_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, P_REGLA, SQLCODE);
  END PRC_ESTANDARIZAR_DIRECCION;

  /*
   * Valida la fecha de un concepto: obligatoria, no menor al ingreso del canon,
   * no menor al ancla del canon o al periodo cuando no hay ingreso, dia 01 y anio
   * no menor al actual menos uno.
   * RN-032: fecha obligatoria.
   * RN-033: no menor a la fecha de ingreso del canon.
   * RN-034: sin ingreso y concepto distinto de '01', no menor al ancla del canon o al periodo.
   * RN-035: el dia debe ser 01 (TO_CHAR con DD, sin depender del NLS).
   * RN-036: el anio no puede ser menor al actual menos 1.
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma.
   * @param P_CONCEPTO Concepto de valor con su fecha de novedad.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHA_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                      P_CTX      IN OUT T_CONTEXTO) IS
    C_FORMATO_FECHA CONSTANT VARCHAR2(10) := 'DD/MM/YYYY';
    C_PRIMER_DIA    CONSTANT VARCHAR2(2)  := '01';
    V_LIMITE        DATE;
  BEGIN
    IF P_CONCEPTO.FECHA_NOVEDAD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_NOVEDAD_NULA, 'RN-032');
      RETURN;
    END IF;
    IF P_CTX.FECHA_INGRESO IS NOT NULL THEN
      IF P_CONCEPTO.FECHA_NOVEDAD < P_CTX.FECHA_INGRESO THEN
        P_CTX.COMPLEMENTO := TO_CHAR(P_CTX.FECHA_INGRESO, C_FORMATO_FECHA);
        PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_INGRESO_CANON, 'RN-033');
        RETURN;
      END IF;
    ELSIF P_CONCEPTO.CONCEPTO <> C_CNF_CONCEPTO_CANON THEN
      V_LIMITE := NVL(P_CTX.ANCLA_CANON, P_CTX.PERIODO);
      IF V_LIMITE IS NOT NULL AND TRUNC(P_CONCEPTO.FECHA_NOVEDAD) < V_LIMITE THEN
        P_CTX.COMPLEMENTO := TO_CHAR(V_LIMITE, C_FORMATO_FECHA);
        PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_ANCLA_CANON, 'RN-034');
        RETURN;
      END IF;
    END IF;
    IF TO_CHAR(P_CONCEPTO.FECHA_NOVEDAD, 'DD') <> C_PRIMER_DIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIA_FECHA_NOVEDAD, 'RN-035');
    ELSIF TO_NUMBER(TO_CHAR(P_CONCEPTO.FECHA_NOVEDAD, 'YYYY'))
          < TO_NUMBER(TO_CHAR(SYSDATE, 'YYYY')) - 1 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_ANIO_FECHA_MENOR, 'RN-036');
    END IF;
  END PRC_VALIDAR_FECHA_NOVEDAD;

  /*
   * Valida la ventana de la fecha: no mayor al mes siguiente, no menor a la
   * ventana de meses hacia atras y, en ingreso de cuota, el primer dia del periodo.
   * RN-037: anio-mes no mayor al del mes siguiente al actual.
   * RN-038: no menor a C_CNF_MESES_VENTANA meses atras (el complemento incluye amparo y concepto).
   * RN-039: con seguro vigente, ingreso y concepto '02', igual al primer dia del periodo calculado (DA-10).
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma.
   * @param P_CONCEPTO Concepto de valor con su fecha de novedad.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VENTANA_FECHA(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                      P_CTX      IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CONCEPTO.FECHA_NOVEDAD IS NULL THEN
      RETURN;
    END IF;
    IF FUN_PRIMER_DIA_MES(P_CONCEPTO.FECHA_NOVEDAD) > FUN_PRIMER_DIA_MES(ADD_MONTHS(SYSDATE, 1)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_PERIODO_FECHA_MAYOR, 'RN-037');
    ELSIF P_CONCEPTO.FECHA_NOVEDAD < ADD_MONTHS(SYSDATE, -C_CNF_MESES_VENTANA) THEN
      P_CTX.COMPLEMENTO := P_CTX.AMPARO || ' ' || P_CONCEPTO.CONCEPTO;
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_12_MESES, 'RN-038');
    ELSIF P_CTX.TIENE_SEGURO
          AND P_CTX.NOVEDAD = C_NOV_INGRESO
          AND P_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA
          AND P_CTX.PERIODO IS NOT NULL
          AND TRUNC(P_CONCEPTO.FECHA_NOVEDAD) <> FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_DIFERENTE_PERIODO, 'RN-039');
    END IF;
  END PRC_VALIDAR_VENTANA_FECHA;

  /*
   * Guarda en el contexto la fecha del concepto '01' (ancla de las demas
   * fechas) y el valor del concepto '03' (valor RYR) del mismo envio.
   * RN-NEW-34: el valor RYR y la fecha del canon pasan de GLOBAL a valores calculados.
   * RN-NEW-35: la fecha del concepto '01' es el ancla para validar los demas conceptos.
   * Origen: POST-RECORD y WHEN-VALIDATE-ITEM de RAV de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CALCULAR_ANCLAS_CANON(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    P_CTX.ANCLA_CANON := NULL;
    P_CTX.VALOR_RYR   := NULL;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CANON THEN
        P_CTX.ANCLA_CANON := TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD);
      ELSIF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_RYR_ORIGEN THEN
        P_CTX.VALOR_RYR := P_CTX.VALORES(V_I).NUEVO_VALOR;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_CALCULAR_ANCLAS_CANON;

  /*
   * Recorre todos los conceptos enviados y aplica las validaciones de fecha de
   * campo y de ventana. Se detiene en el primer error.
   * Reglas: ninguna propia (agrupa RN-032 a RN-039).
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma (DA-12: todos los conceptos).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHAS_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    PRC_CALCULAR_ANCLAS_CANON(P_CTX);
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      PRC_VALIDAR_FECHA_NOVEDAD(P_CTX.VALORES(V_I), P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_VALIDAR_VENTANA_FECHA(P_CTX.VALORES(V_I), P_CTX);
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_FECHAS_NOVEDAD;

  /*
   * En ingreso exige que las fechas de los conceptos con valor nuevo mayor que
   * cero sean iguales entre si (propuesta D-08).
   * RN-006: las fechas de las novedades no pueden ser diferentes.
   * Origen: KEY-COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHAS_IGUALES(P_CTX IN OUT T_CONTEXTO) IS
    V_I     PLS_INTEGER;
    V_FECHA DATE;
  BEGIN
    IF P_CTX.NOVEDAD <> C_NOV_INGRESO THEN
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) > 0 THEN
        IF V_FECHA IS NULL THEN
          V_FECHA := TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD);
        ELSIF TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD) <> V_FECHA THEN
          PRC_SET_ERROR(P_CTX, C_ERR_FECHAS_DIFERENTES, 'RN-006');
          RETURN;
        END IF;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_FECHAS_IGUALES;

  /*
   * Verifica que cada concepto enviado exista en VLRES_PRDCTO para el ramo.
   * RN-NEW-33: el concepto debe estar creado.
   * Origen: POST-QUERY y POST-TEXT-ITEM de RAV.RVL_CNCPTO_VLOR de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CONCEPTOS(P_CTX IN OUT T_CONTEXTO) IS
    V_I        PLS_INTEGER;
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      SELECT COUNT(*)
        INTO V_CANTIDAD
        FROM VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = P_CTX.RAMO
         AND VPR_CDGO = P_CTX.VALORES(V_I).CONCEPTO;
      IF V_CANTIDAD = 0 THEN
        P_CTX.COMPLEMENTO := 'Concepto ' || P_CTX.VALORES(V_I).CONCEPTO || '.';
        PRC_SET_ERROR(P_CTX, C_ERR_CONCEPTO_NO_EXISTE, 'RN-NEW-33');
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-33', SQLCODE);
  END PRC_VALIDAR_CONCEPTOS;

  /*
   * El concepto '04' toma como valor nuevo el valor RYR del concepto '03' del
   * mismo envio.
   * RN-NEW-33: el concepto '04' toma el valor RYR.
   * RN-NEW-34: el valor RYR sale del concepto '03' del mismo envio.
   * Origen: POST-TEXT-ITEM de RAV.RVL_CNCPTO_VLOR de la forma.
   * @param P_CTX Contexto de la operacion (usa VALOR_RYR calculado por PRC_CALCULAR_ANCLAS_CANON).
   */
  PROCEDURE PRC_ASIGNAR_VALOR_RYR(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_RYR THEN
        P_CTX.VALORES(V_I).NUEVO_VALOR := P_CTX.VALOR_RYR;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_ASIGNAR_VALOR_RYR;

  /*
   * Calcula el valor asegurado de un concepto con PKG_INTERFACE_TRONADOR.
   * Si la rutina falla el resultado es dependencia no disponible.
   * RN-NEW-13: el valor se calcula con PRC_VALOR_PRIMA cuando el amparo no modifica valores.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CONCEPTO Concepto de valor a calcular.
   * @param P_CTX      Contexto de la operacion.
   * @param P_VALOR    Valor asegurado calculado (salida).
   */
  PROCEDURE PRC_CALCULAR_VALOR_PRIMA(P_CONCEPTO IN     T_VALOR_CONCEPTO,
                                     P_CTX      IN OUT T_CONTEXTO,
                                     P_VALOR    OUT    NUMBER) IS
    V_VALOR_ASEGURADO NUMBER;
    V_PRIMA           NUMBER;
  BEGIN
    P_VALOR := NULL;
    PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(P_CTX.RAMO, P_CTX.AMPARO, P_CTX.NIT_POLIZA,
                                           P_CTX.SOLICITUD, P_CONCEPTO.CONCEPTO,
                                           V_VALOR_ASEGURADO, V_PRIMA);
    P_VALOR := V_VALOR_ASEGURADO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('RN-NEW-13', 'SQLCODE ' || SQLCODE || ' ' || SQLERRM);
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_PRIMA_NO_DISPONIBLE, 'RN-NEW-13');
  END PRC_CALCULAR_VALOR_PRIMA;

  /*
   * Calcula el valor asegurado de la clausula penal (amparo '13').
   * RN-NEW-14: llama PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL con el IVA enviado;
   *            el mensaje de la rutina no se usa, igual que la forma.
   * Origen: DESPLEGAR_DATOS de la forma (GD527-2).
   * @param P_ENTRADA Datos de entrada (P_CHK_IVA).
   * @param P_CTX     Contexto de la operacion.
   * @param P_VALOR   Valor asegurado calculado (salida).
   */
  PROCEDURE PRC_CALCULAR_VALOR_CLAUSULA_PENAL(P_ENTRADA IN     T_ENTRADA,
                                              P_CTX     IN OUT T_CONTEXTO,
                                              P_VALOR   OUT    NUMBER) IS
    V_VALOR_ASEGURADO NUMBER;
    V_MENSAJE         VARCHAR2(100);
  BEGIN
    P_VALOR := NULL;
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(P_CTX.AMPARO, P_CTX.DESTINO_INMUEBLE,
                                                 P_ENTRADA.P_CHK_IVA, P_CTX.SOLICITUD,
                                                 P_CTX.RAMO, V_VALOR_ASEGURADO, V_MENSAJE);
    P_VALOR := V_VALOR_ASEGURADO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-14', SQLCODE);
  END PRC_CALCULAR_VALOR_CLAUSULA_PENAL;

  /*
   * Amparo '01' sin valores previos: el valor nuevo del primer concepto es el
   * canon y el del segundo la cuota.
   * RN-NEW-12: canon y cuota llegan como parametros en lugar de GLOBAL.CANON y GLOBAL.CUOTA.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada (P_CANON y P_CUOTA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_ASIGNAR_CANON_CUOTA(P_ENTRADA IN     T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    V_I        PLS_INTEGER;
    V_PRIMERO  PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_SEGUNDO  PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO OR V_PRIMERO IS NULL THEN
      RETURN;
    END IF;
    V_SEGUNDO := P_CTX.VALORES.NEXT(V_PRIMERO);
    V_I := V_PRIMERO;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> 0 THEN
        RETURN;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
    P_CTX.VALORES(V_PRIMERO).NUEVO_VALOR := P_ENTRADA.P_CANON;
    IF V_SEGUNDO IS NOT NULL THEN
      P_CTX.VALORES(V_SEGUNDO).NUEVO_VALOR := P_ENTRADA.P_CUOTA;
    END IF;
  END PRC_ASIGNAR_CANON_CUOTA;

  /*
   * Si el amparo no permite modificar valores, el valor enviado debe igualar el
   * valor calculado con PRC_CALCULAR_VALOR_PRIMA.
   * RN-NEW-01: solo el amparo con APR_MDFCA_VLRES = 'S' acepta valores enviados.
   * RN-NEW-13: el valor calculado sale de PRC_VALOR_PRIMA.
   * Origen: POST-QUERY de AMP y DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALOR_EDITABLE(P_CTX IN OUT T_CONTEXTO) IS
    C_MODIFICA_SI CONSTANT VARCHAR2(1) := 'S';
    V_I           PLS_INTEGER;
    V_CALCULADO   NUMBER;
  BEGIN
    IF NVL(P_CTX.AMPARO_MODIFICA_VALORES, 'N') = C_MODIFICA_SI THEN
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      PRC_CALCULAR_VALOR_PRIMA(P_CTX.VALORES(V_I), P_CTX, V_CALCULADO);
      IF NOT FUN_HAY_ERROR(P_CTX) AND NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) <> NVL(V_CALCULADO, 0) THEN
        P_CTX.VALOR_CALCULADO := V_CALCULADO;
        PRC_SET_ERROR(P_CTX, C_ERR_VALOR_NO_MODIFICABLE, 'RN-NEW-01');
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALOR_EDITABLE;

  /*
   * Despues de retirar, verifica si la solicitud sigue vigente sin amparo basico.
   * RN-NEW-26: deja ctx.SIN_BASICO en TRUE si existe en RSGOS_VGNTES sin amparo '01' en RSGOS_VGNTES_AMPRO.
   * Origen: HACER_COMMIT de la forma (Mantis 66956).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VERIFICAR_SIN_BASICO(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES V
     WHERE V.RVI_NMRO_ITEM = P_CTX.SOLICITUD
       AND NOT EXISTS (SELECT 1
                         FROM RSGOS_VGNTES_AMPRO A
                        WHERE A.RVA_NMRO_ITEM = V.RVI_NMRO_ITEM
                          AND A.RVA_CDGO_AMPRO = C_CNF_AMPARO_BASICO);
    P_CTX.SIN_BASICO := V_CANTIDAD > 0;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-26', SQLCODE);
  END PRC_VERIFICAR_SIN_BASICO;

  /*
   * Lee el tipo y la descripcion del rechazo por codigo y ramo; si no existe rechaza.
   * RN-NEW-39: manejo del rechazo devuelto por la validacion manual.
   * Origen: INGRESO_SEGURO y AUMENTO_SEGURO de la forma (RCHZOS_NVDDES).
   * @param P_CTX Contexto de la operacion (usa RECHAZO y carga RECHAZO_TIPO y RECHAZO_DESCRIPCION).
   */
  PROCEDURE PRC_CONSULTAR_RECHAZO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    -- PENDIENTE: nombres de las columnas de codigo y ramo (RCN_CDGO, RCN_RAM_CDGO) no incluidos en el brief
    SELECT RCN_TPO_CDGO, RCN_DSCRPCION
      INTO P_CTX.RECHAZO_TIPO, P_CTX.RECHAZO_DESCRIPCION
      FROM RCHZOS_NVDDES
     WHERE RCN_CDGO = P_CTX.RECHAZO
       AND RCN_RAM_CDGO = P_CTX.RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.COMPLEMENTO := 'Codigo ' || P_CTX.RECHAZO || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_CODIGO_RECHAZO_NO_EXISTE, 'RN-NEW-39');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-39', SQLCODE);
  END PRC_CONSULTAR_RECHAZO;

  /*
   * Evalua el mensaje de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA:
   * nulo no hace nada; con 'restringido' agrega aviso; otro mensaje rechaza como
   * transaccion abortada porque la rutina ya hizo ROLLBACK (DA-20.3).
   * RN-NEW-42: un mensaje con 'restringido' es informativo.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_MENSAJE Mensaje devuelto por la rutina.
   * @param P_REGLA   Regla que invoca la rutina.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_EVALUAR_MENSAJE_NOVEDADES(P_MENSAJE IN     VARCHAR2,
                                          P_REGLA   IN     VARCHAR2,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_MENSAJE IS NULL THEN
      RETURN;
    END IF;
    P_CTX.COMPLEMENTO := SUBSTR(P_MENSAJE, 1, 500);
    IF FUN_ES_MENSAJE_RESTRINGIDO(P_MENSAJE) THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_MENSAJE_RESTRINGIDO, P_REGLA);
    ELSE
      P_CTX.TRANSACCION_ABORTADA := TRUE;
      PRC_SET_ERROR(P_CTX, C_ERR_TRANSACCION_ABORTADA, P_REGLA);
    END IF;
  END PRC_EVALUAR_MENSAJE_NOVEDADES;

  /*
   * Llama PKG_OPERACION.PRC_VALIDA_MANUAL con la novedad y el concepto. Fuerza
   * el rechazo 21 (ingreso de un amparo distinto de '01' ya asegurado) y el 5
   * (aumento con fecha anterior al ingreso). Con rechazo carga su detalle.
   * RN-NEW-38: validacion manual por concepto.
   * RN-NEW-37: rechazo forzado 21 en ingreso.
   * RN-NEW-65: rechazo forzado 5 en aumento con fecha anterior al ingreso.
   * Origen: INGRESO_SEGURO y AUMENTO_SEGURO de la forma.
   * @param P_CONCEPTO Concepto de valor a validar.
   * @param P_CTX      Contexto de la operacion (carga RECHAZO, MENSAJE_RUTINA y MENSAJE_INFO).
   */
  PROCEDURE PRC_EJECUTAR_VALIDACION_MANUAL(P_CONCEPTO IN     T_VALOR_CONCEPTO,
                                           P_CTX      IN OUT T_CONTEXTO) IS
    C_NO        CONSTANT VARCHAR2(1) := 'N';
    C_SI        CONSTANT VARCHAR2(1) := 'S';
    V_ASEGURADO VARCHAR2(30);
  BEGIN
    P_CTX.RECHAZO        := NULL;
    P_CTX.MENSAJE_RUTINA := NULL;
    PKG_OPERACION.PRC_VALIDA_MANUAL(C_NO, P_CTX.NOVEDAD, P_CTX.SOLICITUD, P_CTX.POLIZA,
                                    P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.AMPARO,
                                    P_CONCEPTO.FECHA_NOVEDAD, P_CTX.CERTIFICADO,
                                    P_CONCEPTO.CONCEPTO, P_CONCEPTO.NUEVO_VALOR,
                                    P_CTX.COMPANIA, P_CTX.SUCURSAL, P_CTX.AMPARO_TIPO,
                                    P_CTX.RECHAZO, P_CTX.MENSAJE_RUTINA, P_CTX.MODULO,
                                    P_CTX.USUARIO, P_CTX.MENSAJE_INFO, V_ASEGURADO, C_NO,
                                    P_CTX.DESTINO_INMUEBLE, P_CTX.CIUDAD, C_SI, NULL, NULL);
    IF P_CTX.NOVEDAD = C_NOV_INGRESO
       AND P_CTX.AMPARO <> C_CNF_AMPARO_BASICO
       AND NVL(P_CONCEPTO.VALOR_ACTUAL, 0) <> 0 THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    ELSIF P_CTX.NOVEDAD = C_NOV_AUMENTO
          AND P_CONCEPTO.FECHA_NOVEDAD < P_CTX.FECHA_INGRESO THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_FECHA_ANTERIOR);
    END IF;
    IF P_CTX.RECHAZO IS NOT NULL THEN
      PRC_CONSULTAR_RECHAZO(P_CTX);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-38', SQLCODE);
  END PRC_EJECUTAR_VALIDACION_MANUAL;

  /*
   * En ingreso cuenta los conceptos enviados; si solo viene la cuota ('02') la
   * novedad enviada a PRC_NOVEDADES pasa a '04' (aumento).
   * RN-NEW-18: la cuota sola se trata como aumento (GLOBAL.CONTADOR pasa a valor calculado).
   * Origen: KEY-COMMIT e INGRESO_SEGURO de la forma (MABO 01/2019).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_DETERMINAR_CUOTA_SOLA(P_CTX IN OUT T_CONTEXTO) IS
    V_PRIMERO PLS_INTEGER := P_CTX.VALORES.FIRST;
  BEGIN
    P_CTX.CONTADOR := 0;
    IF P_CTX.NOVEDAD <> C_NOV_INGRESO OR V_PRIMERO IS NULL THEN
      RETURN;
    END IF;
    IF P_CTX.VALORES.COUNT = 1 AND P_CTX.VALORES(V_PRIMERO).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      P_CTX.CONTADOR := 1;
      P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    END IF;
  END PRC_DETERMINAR_CUOTA_SOLA;

  /*
   * Compara ciudad, direccion, estrato y area enviados con la direccion 'R'
   * cargada y deja ctx.DIRECCION_CAMBIO.
   * RN-NEW-49: si algun dato de la direccion cambia se actualiza la direccion 'R' existente.
   * Origen: POST-CHANGE de SES.DIV_PLTCA, SES_DRCCION, ESTRTO y DI_AREA de la forma.
   * @param P_ENTRADA Datos de entrada (ciudad, direccion, estrato y area).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DETECTAR_CAMBIO_DIRECCION(P_ENTRADA IN     T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
    C_TEXTO_NULO  CONSTANT VARCHAR2(1) := '#';
    C_NUMERO_NULO CONSTANT NUMBER      := -1;
  BEGIN
    P_CTX.DIRECCION_CAMBIO :=
      P_CTX.TIENE_DIRECCION_R
      AND (NVL(P_ENTRADA.P_CIUDAD, C_TEXTO_NULO) <> NVL(P_CTX.CIUDAD, C_TEXTO_NULO)
           OR NVL(P_ENTRADA.P_DIRECCION, C_TEXTO_NULO) <> NVL(P_CTX.DIRECCION, C_TEXTO_NULO)
           OR NVL(P_ENTRADA.P_ESTRATO, C_NUMERO_NULO) <> NVL(P_CTX.ESTRATO, C_NUMERO_NULO)
           OR NVL(P_ENTRADA.P_AREA, C_NUMERO_NULO) <> NVL(P_CTX.AREA, C_NUMERO_NULO));
  END PRC_DETECTAR_CAMBIO_DIRECCION;

  /*
   * Exige la direccion nueva en cambio de inmueble y modificacion, y direccion
   * y ciudad en el ingreso de la direccion de riesgo.
   * RN-025: cambio de inmueble exige la direccion del nuevo inmueble.
   * RN-NEW-62: modificacion de datos exige direccion.
   * RN-NEW-93: direccion de riesgo (17) exige direccion y ciudad.
   * Origen: DRC.APLICAR, DRC2.APLICAR y DIR.SALIR_DIR de la forma.
   * @param P_ENTRADA Datos de entrada (direccion y ciudad).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(P_ENTRADA IN     T_ENTRADA,
                                                  P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_CAMBIO_INMUEBLE AND P_ENTRADA.P_DIRECCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_NUEVA_NULA, 'RN-025');
    ELSIF P_CTX.NOVEDAD = C_NOV_MODIFICACION AND P_ENTRADA.P_DIRECCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_NUEVA_NULA, 'RN-NEW-62');
    ELSIF P_CTX.NOVEDAD = C_NOV_DIRECCION
          AND (P_ENTRADA.P_DIRECCION IS NULL OR P_ENTRADA.P_CIUDAD IS NULL) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_NULA, 'RN-NEW-93');
    END IF;
  END PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA;

  /*
   * La modificacion de datos exige que la solicitud este asegurada.
   * RN-NEW-31: valor vigente distinto de 0.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_SOLICITUD_ASEGURADA(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_MODIFICACION AND NVL(P_CTX.VALOR_ASEGURADO, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_ASEGURADA, 'RN-NEW-31');
    END IF;
  END PRC_VALIDAR_SOLICITUD_ASEGURADA;

  /*
   * La novedad 17 rechaza si la solicitud ya tiene direccion de riesgo 'R' e
   * indica usar la modificacion de datos.
   * RN-NEW-32: la direccion de riesgo ya existe.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_DIRECCION AND P_CTX.TIENE_DIRECCION_R THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_EXISTE, 'RN-NEW-32');
    END IF;
  END PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE;

  /*
   * Si el riesgo tiene un amparo con tarificacion externa (hogar) y la ciudad no
   * tiene servicio de asistencia, no permite ingresar la direccion.
   * RN-026-DIR: APR_TRFCION_EXTRNA = 'S' y FUN_SERVICIO_ASISTENCIA(ciudad) = 'N'.
   * Origen: PRE-INSERT de DIR de la forma (SPPC 04/10/2012).
   * @param P_ENTRADA Datos de entrada (ciudad).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ANEXO_HOGAR_DIRECCION(P_ENTRADA IN     T_ENTRADA,
                                              P_CTX     IN OUT T_CONTEXTO) IS
    C_TARIFICACION_EXTERNA CONSTANT VARCHAR2(1) := 'S';
    C_SIN_ASISTENCIA       CONSTANT VARCHAR2(1) := 'N';
    V_CANTIDAD             PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES_AMPRO R
     INNER JOIN AMPROS_PRDCTO A
        ON A.APR_CDGO_AMPRO = R.RVA_CDGO_AMPRO
     WHERE R.RVA_NMRO_ITEM = P_CTX.SOLICITUD
       AND A.APR_TRFCION_EXTRNA = C_TARIFICACION_EXTERNA
       AND ROWNUM = 1;
    IF V_CANTIDAD > 0
       AND PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(P_ENTRADA.P_CIUDAD) = C_SIN_ASISTENCIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_HOGAR_SIN_ASISTENCIA, 'RN-026-DIR');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-026-DIR', SQLCODE);
  END PRC_VALIDAR_ANEXO_HOGAR_DIRECCION;

  /*
   * La poliza destino de la cesion es obligatoria, distinta de la actual,
   * existente y vigente. Carga su expedicion y su asistencia.
   * RN-NEW-72: poliza destino obligatoria.
   * RN-017: distinta de la poliza de origen.
   * RN-018: debe existir y estar vigente (la consulta no filtra por sucursal ni compania).
   * Origen: POL.APLICAR_CESION y POL.NUEVA_AGENCIA de la forma.
   * @param P_ENTRADA Datos de entrada (poliza destino).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_DESTINO(P_ENTRADA IN     T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_ESTADO     PLZAS.POL_ESTADO_PLZA%TYPE;
    V_EXPEDICION PLZAS.POL_FCHA_EXPDCION%TYPE;
    V_ASISTENCIA PLZAS.POL_ASSTNCIA%TYPE;
  BEGIN
    IF P_ENTRADA.P_POLIZA_DESTINO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NULA, 'RN-NEW-72');
      RETURN;
    END IF;
    IF P_ENTRADA.P_POLIZA_DESTINO = P_CTX.POLIZA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_IGUAL, 'RN-017');
      RETURN;
    END IF;
    SELECT POL_ESTADO_PLZA, POL_FCHA_EXPDCION, POL_ASSTNCIA
      INTO V_ESTADO, V_EXPEDICION, V_ASISTENCIA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_ENTRADA.P_POLIZA_DESTINO
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO;
    P_CTX.POLIZA_DESTINO     := P_ENTRADA.P_POLIZA_DESTINO;
    P_CTX.EXPEDICION_DESTINO := V_EXPEDICION;
    P_CTX.ASISTENCIA_DESTINO := V_ASISTENCIA;
    IF NVL(V_ESTADO, ' ') <> C_CNF_ESTADO_VIGENTE THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NO_VIGENTE, 'RN-018');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NO_EXISTE, 'RN-018');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-018', SQLCODE);
  END PRC_VALIDAR_POLIZA_DESTINO;

  /*
   * La cesion exige amparo basico, retiro registrado en la poliza actual y que
   * la solicitud no siga vigente.
   * RN-NEW-73: cesion solo para el amparo basico.
   * RN-019: el ultimo retiro (MAX REN_FCHA_NVDAD, tipo '02') debe existir en la poliza actual.
   * RN-021: la solicitud no debe seguir en RSGOS_VGNTES.
   * Origen: CESION_CONTRATO y APLICAR_CESION de la forma (Mantis 58027 y 42469).
   * @param P_CTX Contexto de la operacion (carga FECHA_RETIRO).
   */
  PROCEDURE PRC_VALIDAR_RETIRO_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_SOLO_BASICO, 'RN-NEW-73');
      RETURN;
    END IF;
    SELECT MAX(REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_RETIRO;
    IF P_CTX.FECHA_RETIRO IS NULL THEN
      P_CTX.COMPLEMENTO := 'Poliza ' || P_CTX.POLIZA || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_RETIRO_NO_REGISTRADO, 'RN-019');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_VIGENTE_CESION, 'RN-021');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-019', SQLCODE);
  END PRC_VALIDAR_RETIRO_CESION;

  /*
   * Si el mes de expedicion de la poliza destino es el del periodo, el mes del
   * retiro tambien debe serlo.
   * RN-020: la cesion no puede ser anterior al mes de expedicion de la poliza nueva o del periodo.
   * Origen: APLICAR_CESION de la forma (Mantis 58027).
   * @param P_CTX Contexto de la operacion (usa EXPEDICION_DESTINO, FECHA_RETIRO y PERIODO).
   */
  PROCEDURE PRC_VALIDAR_MES_EXPEDICION(P_CTX IN OUT T_CONTEXTO) IS
    C_FORMATO_MES CONSTANT VARCHAR2(7) := 'YYYY/MM';
  BEGIN
    IF FUN_PRIMER_DIA_MES(P_CTX.EXPEDICION_DESTINO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO)
       AND FUN_PRIMER_DIA_MES(P_CTX.FECHA_RETIRO) <> FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      P_CTX.COMPLEMENTO := 'Mes Expedicion: ' || TO_CHAR(P_CTX.EXPEDICION_DESTINO, C_FORMATO_MES)
                        || ' Mes Retiro: ' || TO_CHAR(P_CTX.FECHA_RETIRO, C_FORMATO_MES)
                        || ' Mes Periodo: ' || TO_CHAR(P_CTX.PERIODO, C_FORMATO_MES);
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_ANTES_EXPEDICION, 'RN-020');
    END IF;
  END PRC_VALIDAR_MES_EXPEDICION;

  /*
   * Lee el IVA vigente y la tasa del amparo. Si el tipo de porcentaje es 'V' la
   * poliza destino debe tener asistencia. El cobro COBRO se omite (DA-09).
   * RN-NEW-81: IVA de PRMTROS y tasa de TRFA_AMPROS_PRDCTO (tipo de poliza 'C').
   * RN-NEW-83: COBRO no se ejecuta; no hay escrituras por ese concepto.
   * Origen: CESION_CON de la forma.
   * @param P_CTX Contexto de la operacion (carga IVA_VIGENTE, TASA_AMPARO y TIPO_PORCENTAJE).
   */
  PROCEDURE PRC_VALIDAR_TASA_IVA_CESION(P_CTX IN OUT T_CONTEXTO) IS
    C_PORCENTAJE_ASISTENCIA CONSTANT VARCHAR2(1) := 'V';
    C_SIN_ASISTENCIA        CONSTANT VARCHAR2(1) := 'N';
  BEGIN
    BEGIN
      -- PENDIENTE: la columna del valor del IVA (PAR_VLOR2) no esta en el brief
      SELECT TO_NUMBER(PAR_VLOR2)
        INTO P_CTX.IVA_VIGENTE
        FROM (SELECT PAR_VLOR2
                FROM PRMTROS
               WHERE PAR_CDGO = C_CNF_PARAM_IVA_CODIGO
                 AND PAR_MDLO = C_CNF_PARAM_IVA_MODULO
                 AND PAR_VLOR1 = C_CNF_PARAM_IVA_VALOR1
               ORDER BY PAR_FCHA_CREACION DESC)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_IVA_NO_ENCONTRADO, 'RN-NEW-81');
        RETURN;
    END;
    BEGIN
      -- PENDIENTE: nombres de columnas de TRFA_AMPROS_PRDCTO (TAP_*) no incluidos en el brief
      SELECT TAP_TSA, TAP_TPO_PRCNTJE
        INTO P_CTX.TASA_AMPARO, P_CTX.TIPO_PORCENTAJE
        FROM TRFA_AMPROS_PRDCTO
       WHERE TAP_CDGO_AMPRO = P_CTX.AMPARO
         AND TAP_RAM_CDGO = P_CTX.RAMO
         AND TAP_TPO_PLZA = C_CNF_TIPO_POLIZA_COLECTIVA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_TASA_AMPARO_NO_ENCONTRADA, 'RN-NEW-81');
        RETURN;
    END;
    IF P_CTX.TIPO_PORCENTAJE = C_PORCENTAJE_ASISTENCIA
       AND NVL(P_CTX.ASISTENCIA_DESTINO, C_SIN_ASISTENCIA) = C_SIN_ASISTENCIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_SIN_ASISTENCIA, 'RN-NEW-81');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-81', SQLCODE);
  END PRC_VALIDAR_TASA_IVA_CESION;

  /*
   * Obtiene con FECHA_INGRESO_SEG la fecha de ingreso del riesgo para la
   * cesion; si no la encuentra rechaza.
   * RN-NEW-80: fecha de ingreso del riesgo (la hora fija se aplica al persistir).
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO_RIESGO).
   */
  PROCEDURE PRC_VALIDAR_FECHA_INGRESO_CESION(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    -- PENDIENTE: confirmar la firma de ADMSISA.FECHA_INGRESO_SEG (se asume igual a FECHA_RETIRO_SEG)
    P_CTX.FECHA_INGRESO_RIESGO := ADMSISA.FECHA_INGRESO_SEG(P_CTX.SOLICITUD, P_CTX.POLIZA,
                                                            P_CTX.CLASE_POLIZA, P_CTX.RAMO,
                                                            P_CTX.AMPARO);
    IF P_CTX.FECHA_INGRESO_RIESGO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA, 'RN-NEW-80');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA, 'RN-NEW-80');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-80', SQLCODE);
  END PRC_VALIDAR_FECHA_INGRESO_CESION;

  /*
   * Determina si el siniestro tiene otra suspension no levantada distinta de la
   * del retiro y la ultima fecha de suspension.
   * RN-NEW-77: PRC_VALIDA_ORDEN; suspensiones con codigo distinto de '21' y sin levante (Mantis 56370).
   * Origen: PRC_VALIDA_ORDEN y CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa SINIESTRO; carga EXISTE_OTRA_SUSPENSION y FECHA_ULTIMA_SUSPENSION).
   */
  PROCEDURE PRC_VALIDAR_ORDEN_SUSPENSION(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
    V_FECHA    DATE;
  BEGIN
    -- PENDIENTE: la comparacion con VLQ_FCHA_MDFCCION de las liquidaciones de origen 'O' depende del
    --            codigo de PRC_VALIDA_ORDEN, que no esta en el brief; aqui solo se evaluan las suspensiones.
    -- PENDIENTE: nombres de columnas SSN_NMRO_SNSTRO y SSN_FCHA_SSPNSION no incluidos en el brief
    SELECT COUNT(*), MAX(SSN_FCHA_SSPNSION)
      INTO V_CANTIDAD, V_FECHA
      FROM SSPNSNES_SNSTROS
     WHERE SSN_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND SSN_CDGO_SSPNSION <> C_CNF_SUSPENSION_RETIRO
       AND SSN_FCHA_LVNTE_SSPNSION IS NULL;
    P_CTX.EXISTE_OTRA_SUSPENSION  := V_CANTIDAD > 0;
    P_CTX.FECHA_ULTIMA_SUSPENSION := V_FECHA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-77', SQLCODE);
  END PRC_VALIDAR_ORDEN_SUSPENSION;

  /*
   * Sin otra suspension y con retiro del basico fuera del periodo, para
   * siniestros '01' o '02' con pago distinto de '03' calcula la fecha desde
   * (ultimo LQT_FCHA_HSTA en estado '03' mas un dia) y la fecha hasta con
   * PKG_SINIESTROS.FUN_FECHA_PAGO. Los periodos se comparan como fechas (DA-16).
   * RN-NEW-78: rango de la liquidacion por cesion. La instruccion break de la forma se omite.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_DESDE_LIQUIDACION y FECHA_HASTA_LIQUIDACION).
   */
  PROCEDURE PRC_CALCULAR_RANGO_LIQUIDACION(P_CTX IN OUT T_CONTEXTO) IS
    C_SINIESTRO_ABIERTO_1 CONSTANT VARCHAR2(2) := '01';
    C_SINIESTRO_ABIERTO_2 CONSTANT VARCHAR2(2) := '02';
    C_PAGO_TERMINADO      CONSTANT VARCHAR2(2) := '03';
    C_LIQUIDACION_PAGADA  CONSTANT VARCHAR2(2) := '03';
  BEGIN
    P_CTX.FECHA_DESDE_LIQUIDACION := NULL;
    P_CTX.FECHA_HASTA_LIQUIDACION := NULL;
    IF P_CTX.EXISTE_OTRA_SUSPENSION
       OR P_CTX.FECHA_RETIRO IS NULL
       OR FUN_PRIMER_DIA_MES(P_CTX.FECHA_RETIRO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO)
       OR P_CTX.ESTADO_SINIESTRO NOT IN (C_SINIESTRO_ABIERTO_1, C_SINIESTRO_ABIERTO_2)
       OR NVL(P_CTX.ESTADO_PAGO, ' ') = C_PAGO_TERMINADO THEN
      RETURN;
    END IF;
    -- PENDIENTE: nombre de la columna LQT_NMRO_SNSTRO de LQDCNES_DTLLE no incluido en el brief
    SELECT MAX(LQT_FCHA_HSTA) + 1
      INTO P_CTX.FECHA_DESDE_LIQUIDACION
      FROM LQDCNES_DTLLE
     WHERE LQT_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND LQT_ESTDO_LQDCION = C_LIQUIDACION_PAGADA;
    -- PENDIENTE: confirmar la sobrecarga de PKG_SINIESTROS.FUN_FECHA_PAGO (se asume una con el siniestro)
    P_CTX.FECHA_HASTA_LIQUIDACION := PKG_SINIESTROS.FUN_FECHA_PAGO(P_CTX.SINIESTRO);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-78', SQLCODE);
  END PRC_CALCULAR_RANGO_LIQUIDACION;

  /*
   * Por cada fecha de mora de las deudas a ceder, el limite de indemnizacion en
   * LMTES_IND_RSGOS debe existir y ser distinto de 0.
   * RN-NEW-79: sin limite de pagos para la fecha de mora se rechaza.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_LIMITES_DEUDAS(P_CTX IN OUT T_CONTEXTO) IS
    C_DEUDA_VIGENTE_1 CONSTANT VARCHAR2(2) := '01';
    C_DEUDA_VIGENTE_2 CONSTANT VARCHAR2(2) := '03';
    V_CANTIDAD        PLS_INTEGER;
  BEGIN
    -- PENDIENTE: nombre de la columna DVA_NMRO_ITEM de DDAS_VGNTES_ARRNDMNTOS no incluido en el brief
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM DDAS_VGNTES_ARRNDMNTOS D
     WHERE D.DVA_NMRO_ITEM = P_CTX.SOLICITUD
       AND D.DVA_ESTDO IN (C_DEUDA_VIGENTE_1, C_DEUDA_VIGENTE_2)
       AND NOT EXISTS (SELECT 1
                         FROM LMTES_IND_RSGOS L
                        WHERE L.LIR_NMRO_ITEM = D.DVA_NMRO_ITEM
                          AND L.LIR_FCHA_MRA = D.DVA_FCHA_MRA
                          AND NVL(L.LIR_LMTE_INDMNZCION, 0) <> 0);
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_LIMITE_PAGOS_NO_EXISTE, 'RN-NEW-79');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-79', SQLCODE);
  END PRC_VALIDAR_LIMITES_DEUDAS;

  /*
   * Devuelve el nuevo estado de pago del siniestro al ceder: siniestro '02' con
   * pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00';
   * en otro caso conserva el estado.
   * RN-NEW-76: nuevo estado de pago al actualizar los siniestros con la poliza destino.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ESTADO_SINIESTRO Estado del siniestro.
   * @param P_ESTADO_PAGO      Estado de pago actual.
   * @return Nuevo estado de pago.
   */
  FUNCTION FUN_NUEVO_ESTADO_PAGO(P_ESTADO_SINIESTRO IN VARCHAR2,
                                 P_ESTADO_PAGO      IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    IF P_ESTADO_SINIESTRO = '02' AND P_ESTADO_PAGO = '04' THEN
      RETURN '01';
    ELSIF P_ESTADO_SINIESTRO = '05' AND P_ESTADO_PAGO = '02' THEN
      RETURN '04';
    ELSIF P_ESTADO_SINIESTRO = '01' AND P_ESTADO_PAGO = '02' THEN
      RETURN '00';
    END IF;
    RETURN P_ESTADO_PAGO;
  END FUN_NUEVO_ESTADO_PAGO;

  /*
   * El amparo de clausula penal debe estar retirado: FECHA_RETIRO_SEG debe
   * devolver una fecha.
   * RN-031: amparo '13' retirado.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_RETIRADA(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_RETIRO DATE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    V_FECHA_RETIRO := ADMSISA.FECHA_RETIRO_SEG(P_CTX.SOLICITUD, P_CTX.POLIZA,
                                               P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.AMPARO);
    IF V_FECHA_RETIRO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_NO_RETIRADA, 'RN-031');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_NO_RETIRADA, 'RN-031');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-031', SQLCODE);
  END PRC_VALIDAR_CP_RETIRADA;

  /*
   * Valida el valor de la devolucion: con amparo '13' no menor a un peso y, en
   * general, no mayor a la prima neta de referencia salvo que la prima sea 0.
   * La prima sale de RSGOS_VGNTES_AVLOR o, si no existe, de RSGOS_RCBOS_NVDAD tipo '11'.
   * RN-027: devolucion minima del amparo '13'.
   * RN-028: la devolucion no supera la prima neta.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma (GD527-128).
   * @param P_CTX Contexto de la operacion (usa VALOR_NUEVO como valor de la devolucion; carga PRIMA_NETA).
   */
  PROCEDURE PRC_VALIDAR_CP_VALOR(P_CTX IN OUT T_CONTEXTO) IS
    V_PRIMA NUMBER;
  BEGIN
    IF P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL
       AND NVL(P_CTX.VALOR_NUEVO, 0) < C_CNF_DEVOLUCION_MINIMA_CP THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_MENOR_PESO, 'RN-027');
      RETURN;
    END IF;
    BEGIN
      SELECT RVL_PRIMA_NETA
        INTO V_PRIMA
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_CDGO_AMPRO = P_CTX.AMPARO
         AND RVL_CNCPTO_VLOR = P_CTX.CONCEPTO
         AND RVL_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVL_NMRO_PLZA = P_CTX.POLIZA
         AND RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVL_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT REN_VLOR_DFRNCIA
            INTO V_PRIMA
            FROM (SELECT REN_VLOR_DFRNCIA
                    FROM RSGOS_RCBOS_NVDAD
                   WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
                     AND REN_NMRO_ITEM = P_CTX.SOLICITUD
                     AND REN_NMRO_PLZA = P_CTX.POLIZA
                     AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
                     AND REN_RAM_CDGO = P_CTX.RAMO
                     AND REN_TPO_NVDAD = C_CNF_TIPO_NVD_CUOTA
                   ORDER BY REN_FCHA_NVDAD DESC)
           WHERE ROWNUM = 1;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            V_PRIMA := 0;
        END;
    END;
    P_CTX.PRIMA_NETA := NVL(V_PRIMA, 0);
    IF P_CTX.PRIMA_NETA <> 0 AND P_CTX.VALOR_NUEVO > P_CTX.PRIMA_NETA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_SUPERA_PRIMA, 'RN-028');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-028', SQLCODE);
  END PRC_VALIDAR_CP_VALOR;

  /*
   * Con amparo '13', si pasaron doce meses o mas desde el ingreso no hay
   * devolucion. La fecha de ingreso sale de RSGOS_VGNTES_NVDDES o, si no
   * existe, de RSGOS_RCBOS_NVDAD.
   * RN-029: antiguedad maxima del amparo '13' para devolver.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_ANTIGUEDAD(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_INGRESO DATE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    SELECT MIN(RIVN_FCHA_NVDAD)
      INTO V_FECHA_INGRESO
      FROM RSGOS_VGNTES_NVDDES
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND RIVN_RAM_CDGO = P_CTX.RAMO
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND RIVN_TPO_NVDAD = C_NOV_INGRESO;
    IF V_FECHA_INGRESO IS NULL THEN
      SELECT MIN(REN_FCHA_NVDAD)
        INTO V_FECHA_INGRESO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;
    IF V_FECHA_INGRESO IS NOT NULL
       AND TRUNC(SYSDATE) >= TRUNC(ADD_MONTHS(V_FECHA_INGRESO, C_CNF_MESES_DEV_CP)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_MAS_DE_UN_ANIO, 'RN-029');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-029', SQLCODE);
  END PRC_VALIDAR_CP_ANTIGUEDAD;

  /*
   * Con amparo '13', si la solicitud tiene siniestros no hay devolucion.
   * RN-030: cuenta siniestros en AVSOS_SNSTROS y AMPROS_SNSTROS (misma poliza, ramo y clase).
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_SINIESTROS(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    -- PENDIENTE: nombres de columnas de AVSOS_SNSTROS (SNA_*) y AMPROS_SNSTROS (ASN_*) no incluidos en el brief
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM AVSOS_SNSTROS S
     INNER JOIN AMPROS_SNSTROS A
        ON A.ASN_NMRO_SNSTRO = S.SNA_NMRO_SNSTRO
     WHERE S.SNA_NMRO_ITEM = P_CTX.SOLICITUD
       AND S.SNA_NMRO_PLZA = P_CTX.POLIZA
       AND S.SNA_RAM_CDGO = P_CTX.RAMO
       AND S.SNA_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND A.ASN_CDGO_AMPRO = P_CTX.AMPARO;
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_CON_SINIESTRO, 'RN-030');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-030', SQLCODE);
  END PRC_VALIDAR_CP_SINIESTROS;

  /*
   * Valida la tasa del riesgo para devolver: la vigente de RSGOS_VGNTES_AMPRO o,
   * si no hay, la ultima de RSGOS_RCBOS_AMPRO. Sin fila el riesgo no esta
   * asegurado por el amparo; tasa 0 o nula rechaza.
   * RN-047: tasa del riesgo distinta de cero para devolver (Mantis 27529).
   * Origen: DEV.APLICAR_DEV de la forma.
   * @param P_CTX Contexto de la operacion (carga TASA).
   */
  PROCEDURE PRC_VALIDAR_TASA_DEVOLUCION(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    BEGIN
      SELECT RVA_TSA_AMPRO
        INTO P_CTX.TASA
        FROM RSGOS_VGNTES_AMPRO
       WHERE RVA_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVA_CDGO_AMPRO = P_CTX.AMPARO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        -- PENDIENTE: nombres de columnas de RSGOS_RCBOS_AMPRO (RRA_*) no incluidos en el brief
        SELECT RRA_TSA_AMPRO
          INTO P_CTX.TASA
          FROM (SELECT RRA_TSA_AMPRO
                  FROM RSGOS_RCBOS_AMPRO
                 WHERE RRA_NMRO_ITEM = P_CTX.SOLICITUD
                   AND RRA_CDGO_AMPRO = P_CTX.AMPARO
                 ORDER BY RRA_FCHA_MDFCCION DESC)
         WHERE ROWNUM = 1;
    END;
    IF NVL(P_CTX.TASA, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_TASA_RIESGO_CERO, 'RN-047');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.COMPLEMENTO := 'Amparo ' || P_CTX.AMPARO || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_RIESGO_NO_ASEGURADO_AMPARO, 'RN-047');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-047', SQLCODE);
  END PRC_VALIDAR_TASA_DEVOLUCION;

  /*
   * Devolucion de primas: valor y razon obligatorios (antes de las demas
   * validaciones) y confirmacion si el valor supera el limite.
   * RN-048: valor de la devolucion obligatorio.
   * RN-NEW-88: razon de la devolucion obligatoria.
   * RN-NEW-87: valor mayor a C_CNF_LIMITE_DEVOLUCION exige P_CONFIRMA_DEVOLUCION_ALTA = 'S'.
   * Origen: DEV.APLICAR_DEV, DEVOLUCION_PRIMAS y VALIDAR_DEVOLUCION de la forma.
   * @param P_ENTRADA Datos de entrada (valor, razon y confirmacion).
   * @param P_CTX     Contexto de la operacion (carga VALOR_NUEVO con el valor de la devolucion).
   */
  PROCEDURE PRC_VALIDAR_DATOS_DEVOLUCION(P_ENTRADA IN     T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_CONFIRMADA CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    IF P_ENTRADA.P_VALOR_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_DEVOLUCION_NULO, 'RN-048');
      RETURN;
    END IF;
    P_CTX.VALOR_NUEVO := P_ENTRADA.P_VALOR_DEVOLUCION;
    IF P_ENTRADA.P_RAZON_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RAZON_DEVOLUCION_NULA, 'RN-NEW-88');
    ELSIF P_ENTRADA.P_VALOR_DEVOLUCION > C_CNF_LIMITE_DEVOLUCION
          AND NVL(P_ENTRADA.P_CONFIRMA_DEVOLUCION_ALTA, 'N') <> C_CONFIRMADA THEN
      P_CTX.COMPLEMENTO := 'Valor ' || P_ENTRADA.P_VALOR_DEVOLUCION || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA, 'RN-NEW-87');
    END IF;
  END PRC_VALIDAR_DATOS_DEVOLUCION;

  /*
   * Devolucion por poliza: la poliza es obligatoria y debe existir con la
   * compania y la sucursal de la solicitud.
   * RN-049: poliza obligatoria.
   * RN-046: la poliza debe existir para la compania y la sucursal (la forma solo informaba; aqui se rechaza).
   * Origen: DEVO.APLICAR_DEV_POL y DEVO.AGENCIA de la forma.
   * @param P_ENTRADA Datos de entrada (poliza de la devolucion).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_DEVOLUCION(P_ENTRADA IN     T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_ENTRADA.P_POLIZA_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DEVOLUCION_NULA, 'RN-049');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_ENTRADA.P_POLIZA_DEVOLUCION
       AND POL_SUC_CIA_CDGO = P_CTX.COMPANIA
       AND POL_SUC_CDGO = P_CTX.SUCURSAL;
    IF V_CANTIDAD = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DEVOLUCION_NO_EXISTE, 'RN-046');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-046', SQLCODE);
  END PRC_VALIDAR_POLIZA_DEVOLUCION;

  /*
   * Devolucion por poliza: valor y razon obligatorios y confirmacion si el valor
   * supera el limite.
   * RN-049: valor de la devolucion obligatorio.
   * RN-NEW-89: razon de la devolucion obligatoria.
   * RN-NEW-87: valor mayor a C_CNF_LIMITE_DEVOLUCION exige P_CONFIRMA_DEVOLUCION_ALTA = 'S'.
   * Origen: DEVO.APLICAR_DEV_POL, DEVOLUCION_PRIMAS_POLIZA y VALIDAR_DEVOLUCION de la forma.
   * @param P_ENTRADA Datos de entrada (valor, razon y confirmacion).
   * @param P_CTX     Contexto de la operacion (carga VALOR_NUEVO con el valor de la devolucion).
   */
  PROCEDURE PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA(P_ENTRADA IN     T_ENTRADA,
                                                P_CTX     IN OUT T_CONTEXTO) IS
    C_CONFIRMADA CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    IF P_ENTRADA.P_VALOR_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_DEVOLUCION_NULO, 'RN-049');
      RETURN;
    END IF;
    P_CTX.VALOR_NUEVO := P_ENTRADA.P_VALOR_DEVOLUCION;
    IF P_ENTRADA.P_RAZON_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RAZON_DEVOLUCION_NULA, 'RN-NEW-89');
    ELSIF P_ENTRADA.P_VALOR_DEVOLUCION > C_CNF_LIMITE_DEVOLUCION
          AND NVL(P_ENTRADA.P_CONFIRMA_DEVOLUCION_ALTA, 'N') <> C_CONFIRMADA THEN
      P_CTX.COMPLEMENTO := 'Valor ' || P_ENTRADA.P_VALOR_DEVOLUCION || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA, 'RN-NEW-87');
    END IF;
  END PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA;

  /*
   * Valida el reingreso: debe haber un retiro del amparo con menos de 365 dias
   * y la solicitud no debe estar en RETIROS_SEGURO_COBERTURA. Sin retiro
   * registrado el amparo no estuvo asegurado (el amparo '13' lo exige de forma explicita).
   * RN-NEW-29: amparo '13' asegurado, retiro de menos de C_CNF_DIAS_REINGRESO dias y sin retiro automatico.
   * Origen: HACER_COMMIT, VALIDA_ESTUVO_ASEGURADA y REINGRESO_MENOR_DOCE_MESES de la forma.
   * @param P_CTX Contexto de la operacion (carga REINGRESO_RETIRO_AUTOMATICO).
   */
  PROCEDURE PRC_VALIDAR_REINGRESO(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_RETIRO DATE;
    V_CANTIDAD     PLS_INTEGER;
  BEGIN
    SELECT MAX(REN_FCHA_MDFCCION)
      INTO V_FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_RETIRO;
    IF V_FECHA_RETIRO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_NO_ASEGURADA, 'RN-NEW-29');
      RETURN;
    END IF;
    IF SYSDATE - V_FECHA_RETIRO >= C_CNF_DIAS_REINGRESO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_MAS_DE_UN_ANIO, 'RN-NEW-29');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RETIROS_SEGURO_COBERTURA
     WHERE SOLICITUD = P_CTX.SOLICITUD;
    P_CTX.REINGRESO_RETIRO_AUTOMATICO := V_CANTIDAD > 0;
    IF P_CTX.REINGRESO_RETIRO_AUTOMATICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_RETIRO_AUTOMATICO, 'RN-NEW-29');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-29', SQLCODE);
  END PRC_VALIDAR_REINGRESO;

  /*
   * Reliquidacion de tasa: el amparo y la tasa son obligatorios.
   * RN-NEW-17: si faltan se rechaza con el mensaje del amparo y la tasa nulos.
   * Origen: TASAS.APLICAR de la forma.
   * @param P_ENTRADA Datos de entrada (amparo y tasa).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DATOS_TASA(P_ENTRADA IN     T_ENTRADA,
                                   P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ENTRADA.P_AMPARO IS NULL OR P_ENTRADA.P_TASA IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_TASA_NULO, 'RN-NEW-17');
    END IF;
  END PRC_VALIDAR_DATOS_TASA;

  /*
   * El retiro con solicitud siniestrada exige P_CONTINUA_SINIESTRADA = 'S'.
   * RN-NEW-53: novedad juridica (siniestrada) sin confirmacion rechaza el retiro.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada (P_CONTINUA_SINIESTRADA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_SINIESTRADA_RETIRO(P_ENTRADA IN     T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_CONTINUA    CONSTANT VARCHAR2(1) := 'S';
    C_JURIDICO_SI CONSTANT PLS_INTEGER := 1;
  BEGIN
    IF NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI
       AND NVL(P_ENTRADA.P_CONTINUA_SINIESTRADA, 'N') <> C_CONTINUA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRADA_NO_CONFIRMADA, 'RN-NEW-53');
    END IF;
  END PRC_VALIDAR_SINIESTRADA_RETIRO;

  /*
   * Retiro de un amparo adicional: los amparos '02', '03' y '04' no se retiran
   * con el amparo '05' vigente; un amparo sin valor vigente (distinto de '01' y
   * '11') agrega un aviso.
   * RN-NEW-55: danos y faltantes se retira primero.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_RETIRO_ADICIONAL(P_CTX IN OUT T_CONTEXTO) IS
    C_AMPARO_ADICIONAL CONSTANT VARCHAR2(2) := '04';
    V_CANTIDAD         PLS_INTEGER;
    V_PRIMERO          PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_VALOR_VIGENTE    NUMBER;
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2, C_AMPARO_ADICIONAL) THEN
      SELECT COUNT(*)
        INTO V_CANTIDAD
        FROM RSGOS_VGNTES_AMPRO
       WHERE RVA_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVA_CDGO_AMPRO = C_CNF_AMPARO_DANOS;
      IF V_CANTIDAD > 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_DANOS_FALTANTES, 'RN-NEW-55');
        RETURN;
      END IF;
    END IF;
    V_VALOR_VIGENTE := CASE WHEN V_PRIMERO IS NOT NULL
                            THEN P_CTX.VALORES(V_PRIMERO).VALOR_ACTUAL
                            ELSE P_CTX.VALOR_ASEGURADO END;
    IF NVL(V_VALOR_VIGENTE, 0) = 0
       AND P_CTX.AMPARO NOT IN (C_CNF_AMPARO_BASICO, C_CNF_AMPARO_METRAJE) THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AMPARO_NO_ASEGURADO, 'RN-NEW-55');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-55', SQLCODE);
  END PRC_VALIDAR_RETIRO_ADICIONAL;

  /*
   * Aumento: valida todos los conceptos enviados. El valor nuevo 0 solo se
   * acepta en el concepto '02'; solo se acepta aumento si el valor vigente es
   * distinto de 0 (o es el concepto '02'); marca ctx.HAY_AUMENTO si algun valor cambia.
   * RN-NEW-27: no bajar a 0 y solo aumentar solicitudes aseguradas (DA-12: todos los conceptos).
   * RN-NEW-64: el valor asegurado no puede ser cero.
   * Origen: HACER_COMMIT y AUMENTO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALORES_AUMENTO(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    P_CTX.HAY_AUMENTO := FALSE;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) = 0
         AND P_CTX.VALORES(V_I).CONCEPTO <> C_CNF_CONCEPTO_CUOTA THEN
        IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> 0 THEN
          PRC_SET_ERROR(P_CTX, C_ERR_AUMENTO_A_CERO, 'RN-NEW-27');
        ELSE
          PRC_SET_ERROR(P_CTX, C_ERR_VALOR_CERO, 'RN-NEW-64');
        END IF;
        RETURN;
      END IF;
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) = 0
         AND P_CTX.VALORES(V_I).CONCEPTO <> C_CNF_CONCEPTO_CUOTA THEN
        PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_ASEGURADA, 'RN-NEW-27');
        RETURN;
      END IF;
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) THEN
        P_CTX.HAY_AUMENTO := TRUE;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALORES_AUMENTO;

  /*
   * Cambio de inmueble: el valor nuevo no puede ser cero; con solicitud
   * siniestrada el canon no puede aumentar; sin siniestro, un canon mayor al
   * porcentaje permitido exige aceptar el reestudio (la auditoria se registra al persistir).
   * RN-024: el valor asegurado no puede ser cero.
   * RN-010: solicitud siniestrada con canon mayor rechaza.
   * RN-011: aumento mayor a C_CNF_PORC_AUMENTO_CANON exige P_ACEPTA_REESTUDIO = 'S'.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada (P_ACEPTA_REESTUDIO).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALORES_CAMBIO(P_ENTRADA IN     T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    C_ACEPTA_REESTUDIO CONSTANT VARCHAR2(1) := 'S';
    C_JURIDICO_SI      CONSTANT PLS_INTEGER := 1;
    V_I                PLS_INTEGER;
    V_ES_CANON         BOOLEAN;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) = 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_VALOR_CERO, 'RN-024');
        RETURN;
      END IF;
      V_ES_CANON := P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CANON
                    AND NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0);
      IF V_ES_CANON AND NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI
         AND P_CTX.VALORES(V_I).NUEVO_VALOR > NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CANON_SINIESTRADA, 'RN-010');
        RETURN;
      END IF;
      IF V_ES_CANON AND NVL(P_CTX.JURIDICO, 0) <> C_JURIDICO_SI
         AND P_CTX.VALORES(V_I).NUEVO_VALOR
             > NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) * (1 + C_CNF_PORC_AUMENTO_CANON / 100)
         AND NVL(P_ENTRADA.P_ACEPTA_REESTUDIO, 'N') <> C_ACEPTA_REESTUDIO THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CANON_REESTUDIO, 'RN-011');
        RETURN;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALORES_CAMBIO;

  /*
   * El cambio de inmueble solo aplica al amparo basico.
   * RN-023: amparo distinto de '01' rechaza.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_BASICO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CAMBIO_SOLO_BASICO, 'RN-023');
    END IF;
  END PRC_VALIDAR_AMPARO_BASICO;

  /*
   * El retiro de cuota solo aplica al amparo '01' y al concepto '02'; con la
   * solicitud siniestrada agrega un aviso y continua (D-15: el aviso usa el amparo '01').
   * RN-NEW-60: retiro de cuota de administracion.
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_RETIRO_CUOTA(P_CTX IN OUT T_CONTEXTO) IS
    C_JURIDICO_SI CONSTANT PLS_INTEGER := 1;
    V_I           PLS_INTEGER;
    V_HAY_CUOTA   BOOLEAN := FALSE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO, 'RN-NEW-60');
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
        V_HAY_CUOTA := TRUE;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
    IF NOT V_HAY_CUOTA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONCEPTO_NO_EXISTE, 'RN-NEW-60');
    ELSIF NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI THEN
      P_CTX.COMPLEMENTO := 'Amparo ' || C_CNF_AMPARO_BASICO || '.';
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SOLICITUD_SINIESTRADA, 'RN-NEW-60');
    END IF;
  END PRC_VALIDAR_RETIRO_CUOTA;

