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

