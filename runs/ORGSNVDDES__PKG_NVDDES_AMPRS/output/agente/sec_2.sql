  /* ======================================================================
     SECCION 2: validacion de entrada, carga de datos de la solicitud, la
     poliza, el amparo y calculo del periodo. Ningun procedimiento escribe.
     ====================================================================== */

  /*
   * Valida usuario, solicitud, modulo y novedad obligatorios y que la novedad sea una de las conocidas.
   * RN-045: la solicitud es obligatoria.
   * RN-044: la novedad es obligatoria.
   * RN-NEW-28: el modulo y la novedad deben pertenecer a los valores conocidos.
   * Origen: WHEN-NEW-BLOCK-INSTANCE (SES), KEY-NEXT-ITEM (SLC.SOLICITUD) y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL THEN
      P_CTX.COMPLEMENTO := 'Campo: P_USUARIO.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-28');
    ELSIF P_ENTRADA.P_SOLICITUD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NULA, 'RN-045');
    ELSIF P_ENTRADA.P_SOLICITUD <= 0 THEN
      P_CTX.COMPLEMENTO := 'Campo: P_SOLICITUD.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-045');
    ELSIF P_ENTRADA.P_CODIGO_MODULO IS NULL
       OR P_ENTRADA.P_CODIGO_MODULO NOT IN (C_CNF_MODULO_OPERACION, C_CNF_MODULO_INDEMNIZACION) THEN
      P_CTX.COMPLEMENTO := 'Campo: P_CODIGO_MODULO.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-28');
    ELSIF P_CTX.NOVEDAD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NULA, 'RN-044');
    ELSIF P_CTX.NOVEDAD NOT IN (C_NOV_INGRESO, C_NOV_RETIRO, C_NOV_MODIFICACION, C_NOV_AUMENTO,
                                C_NOV_REINGRESO, C_NOV_CESION, C_NOV_CAMBIO_INMUEBLE,
                                C_NOV_DEVOLUCION, C_NOV_DEVOLUCION_POLIZA, C_NOV_RETIRO_CUOTA,
                                C_NOV_DIRECCION) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_DESCONOCIDA, 'RN-NEW-28');
    END IF;
    P_CTX.COMPLEMENTO := NULL;
  END PRC_VALIDAR_ENTRADA_BASICA;

  /*
   * Restringe la novedad segun el modulo del consumidor. Con modulo '3' (Indemnizacion) solo se permiten
   * aumento (04) y devolucion por poliza (10). Las demas novedades exigen modulo '2' (Operacion).
   * RN-001: con modulo '3' se rechazan ingreso, retiro, reingreso, cesion, cambio de inmueble y devolucion.
   * RN-NEW-25, RN-NEW-26, RN-NEW-31: ingreso, retiro y modificacion exigen modulo '2'.
   * RN-NEW-28: retiro de cuota, direccion y las demas novedades exigen modulo '2' (decision D-03).
   * Origen: WHEN-NEW-BLOCK-INSTANCE (CONTROL) y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_MODULO(P_ENTRADA IN T_ENTRADA,
                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ENTRADA.P_CODIGO_MODULO = C_CNF_MODULO_INDEMNIZACION
       AND P_CTX.NOVEDAD NOT IN (C_NOV_AUMENTO, C_NOV_DEVOLUCION_POLIZA) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_MODULO_NO_PERMITIDO,
                    CASE WHEN P_CTX.NOVEDAD IN (C_NOV_INGRESO, C_NOV_RETIRO, C_NOV_REINGRESO,
                                                C_NOV_CESION, C_NOV_CAMBIO_INMUEBLE, C_NOV_DEVOLUCION)
                         THEN 'RN-001'
                         ELSE 'RN-NEW-28'
                    END);
    END IF;
  END PRC_VALIDAR_MODULO;

  /*
   * Verifica la clase de poliza y carga poliza, destino, tipo de inmueble, arrendatario, canon, cuota,
   * limites y estrategia de la solicitud de estudio. Si no hay fila deja la poliza en nulo para que la
   * resuelva PRC_BUSCAR_SOLICITUD_ASEGURADA.
   * RN-NEW-04: carga de datos de la solicitud desde SLCTDES_ESTDIOS, DIRECCIONES 'E' y ARRNDTRIOS.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga la solicitud).
   */
  PROCEDURE PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA                 CONSTANT VARCHAR2(30) := 'RN-NEW-04';
    C_TIPO_DIRECCION_ESTUDIO CONSTANT VARCHAR2(1) := 'E';
    C_TIPO_SOLICITUD_PREVIA CONSTANT VARCHAR2(2)  := 'PR';
    V_DESCRIPCION_CLASE     CLSE_PLZAS.CPZ_DSCRPCION%TYPE;
  BEGIN
    BEGIN
      SELECT CPZ_DSCRPCION
        INTO V_DESCRIPCION_CLASE
        FROM CLSE_PLZAS
       WHERE CPZ_CDGO = P_CTX.CLASE_POLIZA
         AND CPZ_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_LOG(C_REGLA, 'clase de poliza ' || P_CTX.CLASE_POLIZA || ' sin registro en CLSE_PLZAS');
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
        RETURN;
    END;

    SELECT S.SES_NMRO_PLZA,
           S.SES_DSTNO_INMBLE,
           S.SES_TPO_INMBLE,
           ADMSISA.PK_TERCEROS.F_NOMBRES(A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION),
           S.SES_CNON_ARRNDMNTO,
           S.SES_CTA_ADMNSTRCION,
           A.ARR_NMRO_IDNTFCCION,
           A.ARR_TPO_IDNTFCCION,
           S.SES_LMTE_CBRTRA,
           S.SES_LMTE_INDMNZCON,
           S.SES_ESTRATEGIA
      INTO P_CTX.POLIZA,
           P_CTX.DESTINO_INMUEBLE,
           P_CTX.TIPO_INMUEBLE,
           P_CTX.NOMBRE_ARRENDATARIO,
           P_CTX.CANON,
           P_CTX.CUOTA,
           P_CTX.NUMERO_ID_ARRENDATARIO,
           P_CTX.TIPO_ID_ARRENDATARIO,
           P_CTX.LIMITE_COBERTURA,
           P_CTX.LIMITE_INDEMNIZACION,
           P_CTX.ESTRATEGIA
      FROM SLCTDES_ESTDIOS S
     INNER JOIN ARRNDTRIOS A ON A.ARR_SES_NMRO = S.SES_NMRO
     INNER JOIN DIRECCIONES D ON D.DI_SOLICITUD = S.SES_NMRO
     WHERE S.SES_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND S.SES_TPO_SLCTUD <> C_TIPO_SOLICITUD_PREVIA
       AND A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
       AND D.DI_TPO_DRCCION = C_TIPO_DIRECCION_ESTUDIO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.POLIZA := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_SOLICITUD_ESTUDIO;

  /*
   * Si la solicitud no esta en SLCTDES_ESTDIOS la busca en RSGOS_VGNTES y luego en RSGOS_RCBOS y toma de
   * ahi la poliza. Si no esta en ninguna rechaza. Si hay mas de un registro rechaza.
   * RN-NEW-05: la solicitud debe existir como estudio, riesgo vigente o riesgo retirado.
   * Origen: DESPLEGAR_DATOS de la forma (NO_DATA_FOUND y TOO_MANY_ROWS de la carga de la solicitud).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (completa la poliza o el resultado).
   */
  PROCEDURE PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-05';
  BEGIN
    IF FUN_HAY_ERROR(P_CTX) OR P_CTX.POLIZA IS NOT NULL THEN
      RETURN;
    END IF;
    BEGIN
      SELECT RVI_NMRO_PLZA
        INTO P_CTX.POLIZA
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          -- Se ordena antes de limitar para tomar el riesgo retirado mas reciente.
          SELECT RIR_NMRO_PLZA
            INTO P_CTX.POLIZA
            FROM (SELECT R.RIR_NMRO_PLZA
                    FROM RSGOS_RCBOS R
                   WHERE R.RIR_NMRO_ITEM = P_CTX.SOLICITUD
                   ORDER BY R.RIR_FCHA_MDFCCION DESC)
           WHERE ROWNUM = 1;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_EXISTE, C_REGLA);
        END;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_BUSCAR_SOLICITUD_ASEGURADA;

  /*
   * Carga de PLZAS (poliza colectiva) estado, tipo, tipo de riesgo, asistencia, NIT, sucursal y compania.
   * Sin fila rechaza (decision D-01). Sucursal y compania salen de la poliza, no del llamador.
   * RN-NEW-08: la poliza de la solicitud debe existir como poliza colectiva.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga los datos de la poliza).
   */
  PROCEDURE PRC_CARGAR_POLIZA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-08';
  BEGIN
    IF P_CTX.POLIZA IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
      RETURN;
    END IF;
    SELECT POL_ESTADO_PLZA,
           POL_TPOPLZA,
           POL_TPORSGO,
           POL_ASSTNCIA,
           POL_PRS_NMRO_IDNTFCCION,
           POL_SUC_CDGO,
           POL_SUC_CIA_CDGO
      INTO P_CTX.ESTADO_POLIZA,
           P_CTX.TIPO_POLIZA,
           P_CTX.TIPO_RIESGO,
           P_CTX.ASISTENCIA,
           P_CTX.NIT_POLIZA,
           P_CTX.SUCURSAL,
           P_CTX.COMPANIA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO
       AND POL_TPOPLZA = C_CNF_TIPO_POLIZA_COLECTIVA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_POLIZA;

  /*
   * Carga el nombre y el estado de la poliza por clase y ramo. Si no la encuentra agrega un aviso.
   * RN-NEW-11: nombre de la poliza con PK_TERCEROS.F_NOMBRES.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga nombre y estado de la poliza).
   */
  PROCEDURE PRC_CARGAR_NOMBRE_POLIZA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-11';
  BEGIN
    IF P_CTX.POLIZA IS NULL THEN
      RETURN;
    END IF;
    SELECT ADMSISA.PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION, POL_PRS_TPO_IDNTFCCION),
           POL_ESTADO_PLZA
      INTO P_CTX.NOMBRE_POLIZA,
           P_CTX.ESTADO_POLIZA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_NOMBRE_POLIZA;

  /*
   * Carga ciudad, direccion, estrato, nombre de ciudad y area de la direccion de riesgo ('R'); si no existe
   * usa la de estudio ('E'); si no, la direccion por ARRNDTRIOS. Si la direccion sigue nula la lee de 'R'
   * sin ciudad. Marca TIENE_DIRECCION_R cuando la direccion cargada es la de riesgo.
   * RN-NEW-06: carga de la direccion de riesgo con respaldo en la de estudio.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga la direccion).
   */
  PROCEDURE PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA            CONSTANT VARCHAR2(30) := 'RN-NEW-06';
    C_DIRECCION_RIESGO CONSTANT VARCHAR2(1)  := 'R';
    C_DIRECCION_ESTUDIO CONSTANT VARCHAR2(1) := 'E';
    V_TIPO_DIRECCION   DIRECCIONES.DI_TPO_DRCCION%TYPE;
  BEGIN
    BEGIN
      -- Se ordena por tipo descendente para preferir la 'R' sobre la 'E'.
      SELECT DI_TPO_DRCCION, DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA
        INTO V_TIPO_DIRECCION, P_CTX.CIUDAD, P_CTX.DIRECCION, P_CTX.ESTRATO,
             P_CTX.NOMBRE_CIUDAD, P_CTX.AREA
        FROM (SELECT D.DI_TPO_DRCCION, D.DI_DIVPOL_CODIGO, D.DI_DIRECCION, D.DI_ESTRTO,
                     V.NOM_CIU, D.DI_AREA
                FROM DIRECCIONES D
               INNER JOIN V_DIVISION_POLITICAS V ON V.CODAZZI_CIU = D.DI_DIVPOL_CODIGO
               WHERE D.DI_SOLICITUD = P_CTX.SOLICITUD
                 AND D.DI_TPO_DRCCION IN (C_DIRECCION_RIESGO, C_DIRECCION_ESTUDIO)
               ORDER BY D.DI_TPO_DRCCION DESC)
       WHERE ROWNUM = 1;
      P_CTX.TIENE_DIRECCION_R := (V_TIPO_DIRECCION = C_DIRECCION_RIESGO);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT DI_TPO_DRCCION, DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA
            INTO V_TIPO_DIRECCION, P_CTX.CIUDAD, P_CTX.DIRECCION, P_CTX.ESTRATO,
                 P_CTX.NOMBRE_CIUDAD, P_CTX.AREA
            FROM (SELECT D.DI_TPO_DRCCION, D.DI_DIVPOL_CODIGO, D.DI_DIRECCION, D.DI_ESTRTO,
                         V.NOM_CIU, D.DI_AREA
                    FROM ARRNDTRIOS A
                   INNER JOIN DIRECCIONES D ON D.DI_SOLICITUD = A.ARR_SES_NMRO
                   INNER JOIN V_DIVISION_POLITICAS V ON V.CODAZZI_CIU = D.DI_DIVPOL_CODIGO
                   WHERE A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
                   ORDER BY D.DI_TPO_DRCCION DESC)
           WHERE ROWNUM = 1;
          P_CTX.TIENE_DIRECCION_R := (V_TIPO_DIRECCION = C_DIRECCION_RIESGO);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            P_CTX.CIUDAD := NULL;
            P_CTX.DIRECCION := NULL;
            P_CTX.ESTRATO := NULL;
            P_CTX.NOMBRE_CIUDAD := NULL;
            P_CTX.AREA := NULL;
        END;
    END;

    IF P_CTX.DIRECCION IS NULL THEN
      BEGIN
        SELECT D.DI_DIRECCION, D.DI_AREA
          INTO P_CTX.DIRECCION, P_CTX.AREA
          FROM DIRECCIONES D
         INNER JOIN ARRNDTRIOS A ON A.ARR_SES_NMRO = D.DI_SOLICITUD
         WHERE A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
           AND D.DI_TPO_DRCCION = C_DIRECCION_RIESGO
           AND ROWNUM = 1;
        P_CTX.TIENE_DIRECCION_R := TRUE;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          P_CTX.DIRECCION := NULL;
      END;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_DIRECCION_RIESGO;

  /*
   * Resuelve los significados de los dominios TIPO_INMUEBLE y DESTINO_INMUEBLE en CG_REF_CODES.
   * RN-NEW-06: descripcion del tipo y del destino del inmueble.
   * Origen: DESPLEGAR_DATOS de la forma (CGDV$CHK_CHAR_REF_CODES).
   * @param P_CTX Contexto de la operacion (carga las descripciones).
   */
  PROCEDURE PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(30)  := 'RN-NEW-06';
    C_DOMINIO_TIPO   CONSTANT VARCHAR2(30)  := 'TIPO_INMUEBLE';
    C_DOMINIO_DESTINO CONSTANT VARCHAR2(30) := 'DESTINO_INMUEBLE';
  BEGIN
    P_CTX.DESCRIPCION_TIPO := NULL;
    P_CTX.DESCRIPCION_DESTINO := NULL;
    IF P_CTX.TIPO_INMUEBLE IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.DESCRIPCION_TIPO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_TIPO
         AND RV_LOW_VALUE = P_CTX.TIPO_INMUEBLE;
    END IF;
    IF P_CTX.DESTINO_INMUEBLE IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.DESCRIPCION_DESTINO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_DESTINO
         AND RV_LOW_VALUE = P_CTX.DESTINO_INMUEBLE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_DOMINIOS_INMUEBLE;

  /*
   * Si la solicitud no tiene direccion de riesgo, de estudio ni por ARRNDTRIOS: con novedad 17 y modulo '2'
   * continua (la entrada debe traer la direccion); en cualquier otro caso rechaza.
   * RN-005: la direccion de riesgo debe existir salvo en el ingreso de la direccion (novedad 17).
   * Origen: DESPLEGAR_DATOS de la forma (NO_DATA_FOUND de la consulta de direcciones).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-005';
  BEGIN
    IF P_CTX.DIRECCION IS NOT NULL OR P_CTX.CIUDAD IS NOT NULL THEN
      RETURN;
    END IF;
    IF P_CTX.NOVEDAD = C_NOV_DIRECCION
       AND P_ENTRADA.P_CODIGO_MODULO = C_CNF_MODULO_OPERACION THEN
      IF P_ENTRADA.P_DIRECCION IS NULL AND P_ENTRADA.P_CIUDAD IS NULL THEN
        PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_NULA, C_REGLA);
      END IF;
    ELSE
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_REQUERIDA, C_REGLA);
    END IF;
  END PRC_VALIDAR_DIRECCION_EXISTE;

  /*
   * Carga el arrendatario vigente (RSGOS_VGNTES) o, si no hay y la novedad no es ingreso, el ultimo retirado
   * (RSGOS_RCBOS). Con novedad de ingreso conserva el arrendatario de ARRNDTRIOS ya cargado.
   * RN-NEW-07: arrendatario vigente o ultimo retirado; dos polizas rechaza.
   * Origen: DESPLEGAR_DATOS de la forma (TRAER EL INQUILINO VIGENTE).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga el arrendatario, la poliza y la fecha de ingreso).
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIO(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-07';
  BEGIN
    BEGIN
      SELECT RVI_PRS_NMRO_IDNTFCCION,
             RVI_PRS_TPO_IDNTFCCION,
             ADMSISA.PK_TERCEROS.F_NOMBRES(RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION),
             RVI_NMRO_PLZA,
             RVI_FCHA_DSDE_ACTUAL
        INTO P_CTX.NUMERO_ID_ARRENDATARIO,
             P_CTX.TIPO_ID_ARRENDATARIO,
             P_CTX.NOMBRE_ARRENDATARIO,
             P_CTX.POLIZA,
             P_CTX.FECHA_INGRESO
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVI_NMRO_PLZA = P_CTX.POLIZA
         AND RVI_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVI_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        IF P_CTX.NOVEDAD <> C_NOV_INGRESO THEN
          BEGIN
            SELECT R.RIR_NMRO_PLZA,
                   R.RIR_NMRO_IDNTFCCION,
                   R.RIR_TPO_IDNTFCCION,
                   ADMSISA.PK_TERCEROS.F_NOMBRES(R.RIR_NMRO_IDNTFCCION, R.RIR_TPO_IDNTFCCION),
                   R.RIR_FCHA_DSDE_ACTUAL
              INTO P_CTX.POLIZA,
                   P_CTX.NUMERO_ID_ARRENDATARIO,
                   P_CTX.TIPO_ID_ARRENDATARIO,
                   P_CTX.NOMBRE_ARRENDATARIO,
                   P_CTX.FECHA_INGRESO
              FROM RSGOS_RCBOS R
             WHERE R.RIR_NMRO_ITEM = P_CTX.SOLICITUD
               AND R.RIR_CLSE_PLZA = P_CTX.CLASE_POLIZA
               AND R.RIR_RAM_CDGO = P_CTX.RAMO
               AND R.RIR_FCHA_MDFCCION = (SELECT MAX(M.RIR_FCHA_MDFCCION)
                                            FROM RSGOS_RCBOS M
                                           WHERE M.RIR_NMRO_ITEM = P_CTX.SOLICITUD
                                             AND M.RIR_CLSE_PLZA = P_CTX.CLASE_POLIZA
                                             AND M.RIR_RAM_CDGO = P_CTX.RAMO);
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              PRC_LOG(C_REGLA, 'sin arrendatario retirado, se conserva el de ARRNDTRIOS');
          END;
        END IF;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DOS_POLIZAS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_ARRENDATARIO;

  /*
   * Calcula las banderas del seguro: TIENE_SEGURO si hay fila en RSGOS_VGNTES y TIENE_CUOTA si hay valor
   * vigente distinto de cero para el concepto de la cuota.
   * RN-NEW-02: banderas TIENE_SEGURO y TIENE_CUOTA.
   * Origen: WHEN-VALIDATE-ITEM (SLC.SOLICITUD) de la forma.
   * @param P_CTX Contexto de la operacion (carga las banderas).
   */
  PROCEDURE PRC_CARGAR_BANDERAS_SEGURO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-02';
    V_CONTADOR PLS_INTEGER;
  BEGIN
    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
       AND ROWNUM = 1;
    P_CTX.TIENE_SEGURO := V_CONTADOR > 0;

    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_NMRO_ITEM = P_CTX.SOLICITUD
       AND RVL_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA
       AND RVL_VLOR <> 0
       AND ROWNUM = 1;
    P_CTX.TIENE_CUOTA := V_CONTADOR > 0;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_BANDERAS_SEGURO;

  /*
   * Indica si la solicitud ingreso por convenio vigente y agrega el aviso.
   * RN-NEW-03: convenio vigente (estado 'V' y vigencia no vencida).
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga INGRESO_POR_CONVENIO y el aviso).
   */
  PROCEDURE PRC_CARGAR_CONVENIO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-03';
    V_CONTADOR PLS_INTEGER;
  BEGIN
    -- PENDIENTE: CNV_CONVENIO_PARTICULAR (CODIGO_CONVENIO, VIGENCIA_FIN, ESTADO) no aparece en el bloque de base de datos real.
    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM CNV_RADICACIONES R
     INNER JOIN CNV_CONVENIO_PARTICULAR CP ON CP.CODIGO_CONVENIO = R.CODIGO_CONVENIO
     WHERE R.SOLICITUD = P_CTX.SOLICITUD
       AND TRUNC(NVL(CP.VIGENCIA_FIN, SYSDATE)) >= TRUNC(SYSDATE)
       AND CP.ESTADO = C_CNF_ESTADO_VIGENTE;
    P_CTX.INGRESO_POR_CONVENIO := V_CONTADOR >= 1;
    IF P_CTX.INGRESO_POR_CONVENIO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CONVENIO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_CONVENIO;

  /*
   * Fecha de ingreso del canon (o del amparo adicional): minimo de RSGOS_VGNTES_NVDDES con novedad de ingreso;
   * si es nula el minimo de RSGOS_RCBOS_NVDAD; si es nula RVI_FCHA_DSDE_ACTUAL; si no hay agrega un aviso.
   * RN-NEW-09: fecha de ingreso del amparo del contexto.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO).
   */
  PROCEDURE PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-09';
  BEGIN
    SELECT MIN(RIVN_FCHA_NVDAD)
      INTO P_CTX.FECHA_INGRESO
      FROM RSGOS_VGNTES_NVDDES
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND RIVN_RAM_CDGO = P_CTX.RAMO
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND RIVN_TPO_NVDAD = C_NOV_INGRESO;

    IF P_CTX.FECHA_INGRESO IS NULL THEN
      SELECT MIN(REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_INGRESO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;

    IF P_CTX.FECHA_INGRESO IS NULL THEN
      BEGIN
        SELECT RVI_FCHA_DSDE_ACTUAL
          INTO P_CTX.FECHA_INGRESO
          FROM RSGOS_VGNTES
         WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
           AND RVI_NMRO_PLZA = P_CTX.POLIZA
           AND RVI_CLSE_PLZA = P_CTX.CLASE_POLIZA
           AND RVI_RAM_CDGO = P_CTX.RAMO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          P_CTX.FECHA_INGRESO := NULL;
          PRC_AGREGAR_AVISO(P_CTX, C_NTF_SIN_FECHA_INGRESO, C_REGLA);
      END;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHA_INGRESO_CANON;

  /*
   * Fecha de ingreso de la cuota: maximo de RSGOS_VGNTES_NVDDES con el concepto de la cuota; si es nula
   * el maximo de RSGOS_RCBOS_NVDAD. Solo aplica al amparo basico.
   * RN-NEW-09: fecha de ingreso de la cuota.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO_CUOTA).
   */
  PROCEDURE PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-09';
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    SELECT MAX(N.RIVN_FCHA_NVDAD)
      INTO P_CTX.FECHA_INGRESO_CUOTA
      FROM RSGOS_VGNTES_NVDDES N
     INNER JOIN RSGOS_VGNTES_NVLOR V ON V.RVNV_NMRO_ITEM = N.RIVN_NMRO_ITEM
                                    AND V.RVNV_NMRO_PLZA = N.RIVN_NMRO_PLZA
                                    AND V.RVNV_CLSE_PLZA = N.RIVN_CLSE_PLZA
                                    AND V.RVNV_RAM_CDGO = N.RIVN_RAM_CDGO
                                    AND V.RVNV_CDGO_AMPRO = N.RIVN_CDGO_AMPRO
                                    AND V.RVNV_FCHA_NVDAD = N.RIVN_FCHA_NVDAD
     WHERE N.RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND N.RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND N.RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND N.RIVN_RAM_CDGO = P_CTX.RAMO
       AND N.RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND N.RIVN_TPO_NVDAD = C_NOV_INGRESO
       AND V.RVNV_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA;

    IF P_CTX.FECHA_INGRESO_CUOTA IS NULL THEN
      SELECT MAX(REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_INGRESO_CUOTA
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHA_INGRESO_CUOTA;

  /*
   * Fecha del ultimo aumento ('04'), del retiro del amparo ('02', con el concepto del canon si el amparo es
   * el basico) y, para el amparo basico, del retiro de la cuota (minimo, concepto de la cuota).
   * RN-NEW-10: fechas de aumento y de retiro.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_AUMENTO, FECHA_RETIRO y FECHA_RETIRO_CUOTA).
   */
  PROCEDURE PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-10';
    V_CONCEPTO VARCHAR2(2);
  BEGIN
    SELECT MAX(REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_AUMENTO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA
       AND REN_NMRO_PLZA > 0
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_AUMENTO;

    -- PENDIENTE: T_CONTEXTO no tiene campos para la poliza y el periodo del retiro (REN_NMRO_PLZA y REN_FCHA_MDFCCION); RN-NEW-25 debe consultarlos.
    IF P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      V_CONCEPTO := C_CNF_CONCEPTO_CANON;
    END IF;
    SELECT MAX(N.REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD N
     INNER JOIN RSGOS_RCBOS_NVLOR V ON V.RNV_CDGO_AMPRO = N.REN_CDGO_AMPRO
                                  AND V.RNV_NMRO_ITEM = N.REN_NMRO_ITEM
                                  AND V.RNV_NMRO_PLZA = N.REN_NMRO_PLZA
                                  AND V.RNV_CLSE_PLZA = N.REN_CLSE_PLZA
                                  AND V.RNV_RAM_CDGO = N.REN_RAM_CDGO
                                  AND V.RNV_NMRO_CRTFCDO = N.REN_NMRO_CRTFCDO
                                  AND TRUNC(V.RNV_FCHA_NVDAD) = TRUNC(N.REN_FCHA_NVDAD)
     WHERE N.REN_CDGO_AMPRO = P_CTX.AMPARO
       AND N.REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND N.REN_NMRO_PLZA = P_CTX.POLIZA
       AND N.REN_NMRO_PLZA > 0
       AND N.REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND N.REN_RAM_CDGO = P_CTX.RAMO
       AND N.REN_TPO_NVDAD = C_NOV_RETIRO
       AND V.RNV_CNCPTO_VLOR = NVL(V_CONCEPTO, V.RNV_CNCPTO_VLOR);

    IF P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      SELECT MIN(N.REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_RETIRO_CUOTA
        FROM RSGOS_RCBOS_NVDAD N
       INNER JOIN RSGOS_RCBOS_NVLOR V ON V.RNV_CDGO_AMPRO = N.REN_CDGO_AMPRO
                                    AND V.RNV_NMRO_ITEM = N.REN_NMRO_ITEM
                                    AND V.RNV_NMRO_PLZA = N.REN_NMRO_PLZA
                                    AND V.RNV_CLSE_PLZA = N.REN_CLSE_PLZA
                                    AND V.RNV_RAM_CDGO = N.REN_RAM_CDGO
                                    AND V.RNV_NMRO_CRTFCDO = N.REN_NMRO_CRTFCDO
                                    AND V.RNV_FCHA_NVDAD = N.REN_FCHA_NVDAD
       WHERE N.REN_CDGO_AMPRO = P_CTX.AMPARO
         AND N.REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND N.REN_NMRO_PLZA = P_CTX.POLIZA
         AND N.REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND N.REN_RAM_CDGO = P_CTX.RAMO
         AND N.REN_TPO_NVDAD = C_NOV_RETIRO
         AND V.RNV_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHAS_AUMENTO_RETIRO;

  /*
   * Carga los atributos del amparo en AMPROS_PRDCTO (modifica valores, limitacion, tipo, tarificacion externa
   * y estado) y el significado del dominio TIPO_AMPARO. Sin amparo en la entrada usa el amparo basico, que es
   * el que despliega la pantalla.
   * RN-NEW-01: el valor asegurado solo es editable si APR_MDFCA_VLRES = 'S'.
   * Origen: POST-QUERY (AMP) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga los atributos del amparo).
   */
  PROCEDURE PRC_CARGAR_AMPARO(P_ENTRADA IN T_ENTRADA,
                              P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA        CONSTANT VARCHAR2(30) := 'RN-NEW-01';
    C_DOMINIO_TIPO CONSTANT VARCHAR2(30) := 'TIPO_AMPARO';
  BEGIN
    IF P_CTX.AMPARO IS NULL THEN
      P_CTX.AMPARO := C_CNF_AMPARO_BASICO;
    END IF;
    SELECT APR_MDFCA_VLRES,
           APR_LMTCION_TPO,
           APR_TPO_AMPRO,
           APR_TRFCION_EXTRNA,
           APR_ESTDO_AMPRO
      INTO P_CTX.AMPARO_MODIFICA_VALORES,
           P_CTX.AMPARO_LIMITACION,
           P_CTX.AMPARO_TIPO,
           P_CTX.AMPARO_TARIFICACION_EXTERNA,
           P_CTX.AMPARO_ESTADO
      FROM AMPROS_PRDCTO
     WHERE APR_CDGO_AMPRO = P_CTX.AMPARO
       AND APR_RAM_CDGO = P_CTX.RAMO;

    P_CTX.AMPARO_DESCRIPCION := NULL;
    IF P_CTX.AMPARO_TIPO IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.AMPARO_DESCRIPCION
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_TIPO
         AND RV_LOW_VALUE = P_CTX.AMPARO_TIPO;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_NO_EXISTE, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_AMPARO;

  /*
   * Carga el amparo con tarificacion externa (anexo de hogar, sin filtrar por ramo) y su valor asegurado
   * vigente mayor que cero (0 si no existe).
   * RN-NEW-15: amparo de hogar y valor asegurado anterior.
   * Origen: DESPLEGAR_DATOS de la forma (VALOR ASEGURADO DE HOGAR).
   * @param P_CTX Contexto de la operacion (carga AMPARO_HOGAR y VALOR_HOGAR).
   */
  PROCEDURE PRC_CARGAR_AMPARO_HOGAR(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA                CONSTANT VARCHAR2(30) := 'RN-NEW-15';
    C_TARIFICACION_EXTERNA CONSTANT VARCHAR2(1)  := 'S';
  BEGIN
    BEGIN
      SELECT APR_CDGO_AMPRO
        INTO P_CTX.AMPARO_HOGAR
        FROM AMPROS_PRDCTO
       WHERE APR_TRFCION_EXTRNA = C_TARIFICACION_EXTERNA;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_HOGAR, C_REGLA);
        RETURN;
    END;

    BEGIN
      SELECT RVL_VLOR
        INTO P_CTX.VALOR_HOGAR
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_CDGO_AMPRO = P_CTX.AMPARO_HOGAR
         AND RVL_RAM_CDGO = P_CTX.RAMO
         AND RVL_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVL_VLOR > 0;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.VALOR_HOGAR := 0;
      WHEN TOO_MANY_ROWS THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_AMPARO_HOGAR;

  /*
   * Carga los valores del amparo en P_CTX.VALORES: vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO); si no hay,
   * los ultimos historicos (RSGOS_RCBOS_AVLOR); si no, los conceptos del amparo con valor 0. Conserva el nuevo
   * valor y la fecha de novedad enviados en la entrada para cada concepto y agrega al final los conceptos
   * enviados que no existen en la base. La fecha de novedad por defecto es el periodo (ctx.PERIODO).
   * Con amparo basico sin datos, el nuevo valor del concepto del canon y de la cuota salen de P_CANON y P_CUOTA.
   * RN-NEW-12: carga del bloque de valores del amparo.
   * Origen: DESPLEGAR_DATOS de la forma (cursores VALORES, VALORES_ANTERIORES y CONCEPTOS).
   * @param P_ENTRADA Datos de entrada de la operacion (P_CANON y P_CUOTA).
   * @param P_CTX     Contexto de la operacion (reemplaza VALORES).
   */
  PROCEDURE PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(30) := 'RN-NEW-12';
    C_SI             CONSTANT VARCHAR2(1)  := 'S';
    C_NO             CONSTANT VARCHAR2(1)  := 'N';
    C_TIPO_VALOR_SUMA CONSTANT VARCHAR2(1) := 'S';
    V_ENVIADOS       T_LISTA_VALORES := P_CTX.VALORES;
    V_LISTA          T_LISTA_VALORES;
    V_POS            PLS_INTEGER;
    V_ENCONTRADO     PLS_INTEGER;
  BEGIN
    FOR R IN (SELECT A.RVL_CNCPTO_VLOR, V.VPR_DSCRPCION, A.RVL_VLOR
                FROM RSGOS_VGNTES_AVLOR A
               INNER JOIN VLRES_PRDCTO V ON V.VPR_CDGO = A.RVL_CNCPTO_VLOR
                                        AND V.VPR_RAM_CDGO = A.RVL_RAM_CDGO
               WHERE A.RVL_CDGO_AMPRO = P_CTX.AMPARO
                 AND A.RVL_NMRO_ITEM = P_CTX.SOLICITUD
                 AND A.RVL_NMRO_PLZA = P_CTX.POLIZA
                 AND A.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
                 AND A.RVL_RAM_CDGO = P_CTX.RAMO
               ORDER BY A.RVL_CNCPTO_VLOR) LOOP
      V_POS := V_LISTA.COUNT + 1;
      V_LISTA(V_POS).CONCEPTO      := R.RVL_CNCPTO_VLOR;
      V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
      V_LISTA(V_POS).VALOR_ACTUAL  := R.RVL_VLOR;
      V_LISTA(V_POS).NUEVO_VALOR   := NULL;
      V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
      V_LISTA(V_POS).EDITABLE      := C_SI;
    END LOOP;

    IF V_LISTA.COUNT = 0 THEN
      FOR R IN (SELECT A.RAV_CNCPTO_VLOR, V.VPR_DSCRPCION, A.RAV_VLOR
                  FROM RSGOS_RCBOS_AVLOR A
                 INNER JOIN VLRES_PRDCTO V ON V.VPR_CDGO = A.RAV_CNCPTO_VLOR
                                          AND V.VPR_RAM_CDGO = A.RAV_RAM_CDGO
                 WHERE A.RAV_CDGO_AMPRO = P_CTX.AMPARO
                   AND A.RAV_NMRO_ITEM = P_CTX.SOLICITUD
                   AND A.RAV_CLSE_PLZA = P_CTX.CLASE_POLIZA
                   AND A.RAV_RAM_CDGO = P_CTX.RAMO
                   AND A.RAV_FCHA_MDFCCION = (SELECT MAX(M.RAV_FCHA_MDFCCION)
                                                FROM RSGOS_RCBOS_AVLOR M
                                               WHERE M.RAV_CDGO_AMPRO = A.RAV_CDGO_AMPRO
                                                 AND M.RAV_NMRO_ITEM = A.RAV_NMRO_ITEM
                                                 AND M.RAV_CLSE_PLZA = A.RAV_CLSE_PLZA
                                                 AND M.RAV_RAM_CDGO = A.RAV_RAM_CDGO
                                                 AND M.RAV_CNCPTO_VLOR = A.RAV_CNCPTO_VLOR)
                 ORDER BY A.RAV_CNCPTO_VLOR) LOOP
        V_POS := V_LISTA.COUNT + 1;
        V_LISTA(V_POS).CONCEPTO      := R.RAV_CNCPTO_VLOR;
        V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
        V_LISTA(V_POS).VALOR_ACTUAL  := 0;
        V_LISTA(V_POS).NUEVO_VALOR   := R.RAV_VLOR;
        V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
        V_LISTA(V_POS).EDITABLE      := C_SI;
      END LOOP;
    END IF;

    IF V_LISTA.COUNT = 0 THEN
      -- Los amparos con tarificacion externa dejan el nuevo valor en 0; se calcula despues.
      FOR R IN (SELECT V.VPR_CDGO, V.VPR_DSCRPCION
                  FROM VLRES_PRDCTO V
                 INNER JOIN VLRES_AMPRO_PRDCTO VA ON VA.VAR_CNCPTO_VLOR = V.VPR_CDGO
                 WHERE VA.VAR_RAM_CDGO = P_CTX.RAMO
                   AND VA.VAR_CDGO_AMPRO = P_CTX.AMPARO
                   AND V.VPR_RAM_CDGO = P_CTX.RAMO
                   AND V.VPR_VLOR_BASE <> V.VPR_CDGO
                   AND V.VPR_TPO_VLOR = C_TIPO_VALOR_SUMA
                 ORDER BY V.VPR_CDGO) LOOP
        V_POS := V_LISTA.COUNT + 1;
        V_LISTA(V_POS).CONCEPTO      := R.VPR_CDGO;
        V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
        V_LISTA(V_POS).VALOR_ACTUAL  := 0;
        V_LISTA(V_POS).NUEVO_VALOR   := CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              AND R.VPR_CDGO = C_CNF_CONCEPTO_CANON THEN P_ENTRADA.P_CANON
                                             WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              AND R.VPR_CDGO = C_CNF_CONCEPTO_CUOTA THEN P_ENTRADA.P_CUOTA
                                             ELSE 0
                                        END;
        V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
        V_LISTA(V_POS).EDITABLE      := CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              OR NVL(P_CTX.AMPARO_MODIFICA_VALORES, C_NO) = C_SI THEN C_SI
                                             ELSE C_NO
                                        END;
      END LOOP;
    END IF;

    -- Se conserva el nuevo valor y la fecha enviados para cada concepto que ya existe en la lista.
    V_POS := V_LISTA.FIRST;
    WHILE V_POS IS NOT NULL LOOP
      V_ENCONTRADO := V_ENVIADOS.FIRST;
      WHILE V_ENCONTRADO IS NOT NULL LOOP
        IF V_ENVIADOS(V_ENCONTRADO).CONCEPTO = V_LISTA(V_POS).CONCEPTO THEN
          V_LISTA(V_POS).NUEVO_VALOR   := V_ENVIADOS(V_ENCONTRADO).NUEVO_VALOR;
          V_LISTA(V_POS).FECHA_NOVEDAD := NVL(V_ENVIADOS(V_ENCONTRADO).FECHA_NOVEDAD, P_CTX.PERIODO);
          V_ENVIADOS.DELETE(V_ENCONTRADO);
          EXIT;
        END IF;
        V_ENCONTRADO := V_ENVIADOS.NEXT(V_ENCONTRADO);
      END LOOP;
      V_POS := V_LISTA.NEXT(V_POS);
    END LOOP;

    V_POS := V_ENVIADOS.FIRST;
    WHILE V_POS IS NOT NULL LOOP
      V_LISTA(V_LISTA.COUNT + 1) := V_ENVIADOS(V_POS);
      V_POS := V_ENVIADOS.NEXT(V_POS);
    END LOOP;
    P_CTX.VALORES := V_LISTA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_VALORES_VIGENTES;

  /*
   * Invoca NOVEDAD_JURIDICO_AMPARO y deja en el contexto si la solicitud esta siniestrada.
   * RN-NEW-53: JURIDICO = 1 indica solicitud siniestrada.
   * Origen: RETIRO_SEGURO de la forma (Juridico := NOVEDAD_JURIDICO_AMPARO(...)).
   * @param P_CTX Contexto de la operacion (carga JURIDICO).
   */
  PROCEDURE PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-53';
  BEGIN
    P_CTX.JURIDICO := NVL(ADMSISA.NOVEDAD_JURIDICO_AMPARO(P_CTX.SOLICITUD, P_CTX.RAMO, P_CTX.AMPARO), 0);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_NOVEDAD_JURIDICA;

  /*
   * Con destino comercial lee de PRMTROS el tipo de aumento (21), el porcentaje (22) y el IVA comercial (23)
   * con los defectos de la configuracion; con otros destinos los deja en nulo.
   * RN-008: parametros comerciales del contrato.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion (carga TIPO_AUMENTO, PORCENTAJE e IVA_COMERCIAL).
   */
  PROCEDURE PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(30) := 'RN-008';
    C_DESTINO_COMERCIAL  CONSTANT VARCHAR2(1)  := 'C';
    C_PARAM_TIPO_AUMENTO CONSTANT VARCHAR2(2)  := '21';
    C_PARAM_PORCENTAJE   CONSTANT VARCHAR2(2)  := '22';
    C_PARAM_IVA          CONSTANT VARCHAR2(2)  := '23';
    V_VALOR              VARCHAR2(100);
  BEGIN
    IF P_CTX.DESTINO_INMUEBLE = C_DESTINO_COMERCIAL THEN
      SELECT MAX(TO_CHAR(PAR_VLOR2))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_TIPO_AUMENTO;
      P_CTX.TIPO_AUMENTO := NVL(V_VALOR, TO_CHAR(C_CNF_TIPO_AUMENTO_DEFECTO));

      SELECT MAX(TO_CHAR(PAR_VLOR2))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_PORCENTAJE;
      P_CTX.PORCENTAJE := TO_NUMBER(NVL(V_VALOR, TO_CHAR(C_CNF_PORCENTAJE_DEFECTO)));

      SELECT MAX(TO_CHAR(PAR_RFRNCIA))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_IVA;
      P_CTX.IVA_COMERCIAL := NVL(V_VALOR, C_CNF_IVA_COMERCIAL_DEFECTO);
    ELSE
      P_CTX.TIPO_AUMENTO := NULL;
      P_CTX.PORCENTAJE := NULL;
      P_CTX.IVA_COMERCIAL := NULL;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_PARAMETROS_COMERCIALES;

  /*
   * Verifica que exista el parametro de ciudad principal en PRMTROS para la sucursal y compania de la poliza.
   * Si falta rechaza. El valor no se usa despues (decision D-23).
   * RN-NEW-46, RN-NEW-48: parametro de ciudad principal.
   * Origen: INGRESO_SEGURO y WHEN-VALIDATE-ITEM (SES.SES_DRCCION) de la forma.
   * @param P_CTX Contexto de la operacion (carga CIUDAD_PRINCIPAL).
   */
  PROCEDURE PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-46';
  BEGIN
    SELECT RTRIM(SUBSTR(PAR_RFRNCIA, 1, 6))
      INTO P_CTX.CIUDAD_PRINCIPAL
      FROM PRMTROS
     WHERE PAR_MDLO = C_CNF_PARAM_CIUDAD_MODULO
       AND PAR_CDGO = C_CNF_PARAM_CIUDAD_CODIGO
       AND PAR_SUC_CDGO = P_CTX.SUCURSAL
       AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA;
  EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_CIUDAD_PRINCIPAL;

  /*
   * Calcula la fecha del periodo (TRAER_FECHA) sin escribir. Lee certificado y estado de PLZAS. Con certificado
   * distinto de 0 compara CER_FCHA_DSDE_ACTUAL con el periodo: poliza revocada con cesion no hace nada, poliza
   * vigente marca CREAR_CERTIFICADO (la creacion es persistencia, decision D-02) y otro estado rechaza. Con
   * certificado 0 usa FCHAS_PGO: primer dia del mes actual si el estado de cierre es 'V', si no el del mes
   * siguiente. Deja la fecha en ctx.PERIODO.
   * RN-NEW-16: fecha del periodo.
   * Origen: TRAER_FECHA de la forma.
   * @param P_CTX Contexto de la operacion (carga CERTIFICADO, PERIODO y CREAR_CERTIFICADO).
   */
  PROCEDURE PRC_CALCULAR_FECHA_PERIODO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA           CONSTANT VARCHAR2(30) := 'RN-NEW-16';
    C_ESTADO_REVOCADA CONSTANT VARCHAR2(1)  := 'R';
    C_MARCA_CIERRE    CONSTANT VARCHAR2(1)  := 'S';
    V_CERTIFICADO     PLZAS.POL_NMRO_CRTFCDO%TYPE;
    V_ESTADO          PLZAS.POL_ESTADO_PLZA%TYPE;
    V_ESTADO_CIERRE   FCHAS_PGO.FPG_ESTDO%TYPE;
    V_FECHA_CERTIFICADO DATE;
    V_FECHA_PERIODO   DATE;
  BEGIN
    BEGIN
      SELECT POL_NMRO_CRTFCDO, POL_ESTADO_PLZA
        INTO V_CERTIFICADO, V_ESTADO
        FROM PLZAS
       WHERE POL_NMRO_PLZA = P_CTX.POLIZA
         AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
         AND POL_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
        RETURN;
    END;
    P_CTX.CERTIFICADO := V_CERTIFICADO;

    BEGIN
      SELECT FPG_ESTDO
        INTO V_ESTADO_CIERRE
        FROM FCHAS_PGO
       WHERE FPG_FCHA_PGO BETWEEN TRUNC(SYSDATE, 'MM') AND LAST_DAY(SYSDATE)
         AND MARCA_CIERRE_OPRCION = C_MARCA_CIERRE;
      IF V_ESTADO_CIERRE = C_CNF_ESTADO_VIGENTE THEN
        V_FECHA_PERIODO := FUN_PRIMER_DIA_MES(SYSDATE);
      ELSE
        V_FECHA_PERIODO := ADD_MONTHS(FUN_PRIMER_DIA_MES(SYSDATE), 1);
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_FECHA_PERIODO := NULL;
    END;

    IF NVL(V_CERTIFICADO, 0) = 0 THEN
      IF V_FECHA_PERIODO IS NULL THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
      ELSE
        P_CTX.PERIODO := V_FECHA_PERIODO;
      END IF;
      RETURN;
    END IF;

    BEGIN
      SELECT CER_FCHA_DSDE_ACTUAL
        INTO V_FECHA_CERTIFICADO
        FROM CRTFCDOS
       WHERE CER_NMRO_CRTFCDO = V_CERTIFICADO
         AND CER_NMRO_PLZA = P_CTX.POLIZA
         AND CER_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND CER_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CERTIFICADO_NO_ENCONTRADO, C_REGLA);
        RETURN;
    END;
    P_CTX.PERIODO := V_FECHA_CERTIFICADO;

    -- PENDIENTE: BUSCAR_PERIODO no existe en la base ni en el brief; se usa el periodo de FCHAS_PGO como aproximacion.
    IF V_FECHA_CERTIFICADO < V_FECHA_PERIODO THEN
      IF V_ESTADO = C_ESTADO_REVOCADA AND P_CTX.NOVEDAD = C_NOV_CESION THEN
        PRC_LOG(C_REGLA, 'poliza revocada con cesion: sin accion sobre el certificado');
      ELSIF V_ESTADO = C_CNF_ESTADO_VIGENTE THEN
        P_CTX.CREAR_CERTIFICADO := TRUE;
      ELSE
        PRC_SET_ERROR(P_CTX, C_ERR_CERTIFICADO_PERIODO_ANTERIOR, C_REGLA);
      END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CALCULAR_FECHA_PERIODO;

  /*
   * Calcula la fecha del periodo y la guarda como fecha (primer dia del mes) en ctx.PERIODO.
   * RN-NEW-11: GLOBAL.PERIODO se obtiene de la fecha de TRAER_FECHA; aqui se conserva como DATE (DA-16).
   * Origen: DESPLEGAR_DATOS de la forma (:GLOBAL.PERIODO := TO_CHAR(FECHA, 'MMYYYY')).
   * @param P_CTX Contexto de la operacion (carga PERIODO).
   */
  PROCEDURE PRC_ASIGNAR_PERIODO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CALCULAR_FECHA_PERIODO(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.PERIODO IS NOT NULL THEN
      P_CTX.PERIODO := FUN_PRIMER_DIA_MES(P_CTX.PERIODO);
    END IF;
  END PRC_ASIGNAR_PERIODO;

