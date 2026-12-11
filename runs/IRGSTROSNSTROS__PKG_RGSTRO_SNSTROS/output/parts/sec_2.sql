  /* ==========================================================================
     SECCION 2: carga de datos y precondiciones comunes
     ========================================================================== */

  /*
   * RN-073, RN-014, RN-NEW-01
   * Carga la persona titular de la solicitud. Sin arrendatario la solicitud no ha sido estudiada y se rechaza.
   * Origen: IBUSCA_ARRENDATARIO (POST-QUERY DVA, FU_VALIDA_SOLICITUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe PRS_TPO_IDNTFCCION, PRS_NMRO_IDNTFCCION y PRS_NMBRE
   * @param P_RES     resultado que se actualiza si la solicitud no fue estudiada
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION  VARCHAR2(2);
    V_NMRO_IDNTFCCION NUMBER;
    V_NMBRE           VARCHAR2(200);
    V_RESUL           BOOLEAN;
  BEGIN
    IBUSCA_ARRENDATARIO(P_ENTRADA.P_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL);
    IF V_RESUL THEN
      P_CTX.PRS_TPO_IDNTFCCION  := V_TPO_IDNTFCCION;
      P_CTX.PRS_NMRO_IDNTFCCION := V_NMRO_IDNTFCCION;
      P_CTX.PRS_NMBRE           := V_NMBRE;
    ELSE
      P_CTX.PRS_TPO_IDNTFCCION  := NULL;
      P_CTX.PRS_NMRO_IDNTFCCION := NULL;
      P_CTX.PRS_NMBRE           := NULL;
      PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud no ha sido Estudiada', 'RN-073', P_RES);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG('ARRENDATARIO', 'sin datos ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud no ha sido Estudiada', 'RN-014', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('ARRENDATARIO', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_SOLICITUD_INVALIDA, 'La Solicitud Es Invalida', 'RN-014', P_RES);
  END PRC_CARGAR_ARRENDATARIO_PRINCIPAL;

  /*
   * RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17
   * Resuelve la poliza con IBUSCA_POLIZA. Si no resuelve toma la poliza de SLCTDES_ESTDIOS con la clase y el
   * ramo de configuracion y la persona de ARRNDTRIOS. Sin fila o con error se rechaza.
   * Origen: IBUSCA_POLIZA (POST-QUERY DVA), FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe poliza, clase, ramo (NMRO_PLZA, SNA_*) y persona titular
   * @param P_RES     resultado que se actualiza si no existe el arrendatario
   */
  PROCEDURE PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION  VARCHAR2(2);
    V_NMRO_IDNTFCCION NUMBER;
    V_NMBRE           VARCHAR2(200);
    V_RESUL           BOOLEAN;
    V_NMRO_PLZA       NUMBER;
    V_CLSE_PLZA       VARCHAR2(2);
    V_RAM_CDGO        VARCHAR2(2);
    V_POLIZA_SIMON    NUMBER;
  BEGIN
    IBUSCA_POLIZA(P_ENTRADA.P_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL,
                  V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO, V_POLIZA_SIMON);
    IF V_RESUL THEN
      P_CTX.PRS_TPO_IDNTFCCION  := V_TPO_IDNTFCCION;
      P_CTX.PRS_NMRO_IDNTFCCION := V_NMRO_IDNTFCCION;
      P_CTX.PRS_NMBRE           := V_NMBRE;
      P_CTX.NMRO_PLZA           := V_NMRO_PLZA;
      P_CTX.CLSE_PLZA           := V_CLSE_PLZA;
      P_CTX.RAM_CDGO            := V_RAM_CDGO;
    ELSE
      SELECT A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION), 1, 200),
             E.SES_NMRO_PLZA
        INTO P_CTX.PRS_NMRO_IDNTFCCION, P_CTX.PRS_TPO_IDNTFCCION, P_CTX.PRS_NMBRE, P_CTX.NMRO_PLZA
        FROM ARRNDTRIOS A
       INNER JOIN SLCTDES_ESTDIOS E ON E.SES_NMRO = A.ARR_NMRO_SLCTUD
       WHERE A.ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD;
      P_CTX.CLSE_PLZA := C_CNF_CLASE_POLIZA;
      P_CTX.RAM_CDGO  := C_CNF_RAMO;
    END IF;
    P_CTX.SNA_NMRO_PLZA := P_CTX.NMRO_PLZA;
    P_CTX.SNA_CLSE_PLZA := P_CTX.CLSE_PLZA;
    P_CTX.SNA_RAM_CDGO  := P_CTX.RAM_CDGO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_ARRENDATARIO_NO_EXISTE, 'El arrendatario no existe.', 'RN-NEW-17', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('POLIZA_SOLICITUD', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error obteniendo el arrendatario', 'RN-NEW-17', P_RES);
  END PRC_CARGAR_POLIZA_SOLICITUD;

  /*
   * RN-015
   * Lee PLZAS por poliza, clase, ramo, sucursal y compania de la entrada. Carga tipo, estado, vigencia inicial
   * (POL_FCHA_DSDE), vigencia final inicial (POL_FCHA_HSTA) y poliza SIMON. Otra sucursal rechaza.
   * Origen: FU_VALIDA_SOLICITUD
   * @param P_ENTRADA entrada de la operacion (sucursal y compania)
   * @param P_CTX     contexto con la poliza resuelta; recibe los datos de PLZAS
   * @param P_RES     resultado que se actualiza si la poliza no es de la sucursal
   */
  PROCEDURE PRC_CARGAR_DATOS_POLIZA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
  BEGIN
    -- PENDIENTE: T_CONTEXTO no tiene campo para POL_FCHA_HSTA_ACTUAL (vigencia actual hasta de PLZAS)
    SELECT POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_POLIZA_SIMON
      INTO P_CTX.TIPO_POLIZA, P_CTX.POL_ESTDO, P_CTX.POL_FCHA_HSTA, P_CTX.POL_FCHA_DSDE, P_CTX.POLIZA_SIMON
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
       AND POL_RAM_CDGO = P_CTX.RAM_CDGO
       AND POL_SUC_CDGO = P_ENTRADA.P_CDGO_SUCURSAL
       AND POL_SUC_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA;
    P_CTX.SNA_POLIZA_SIMON := P_CTX.POLIZA_SIMON;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_POLIZA_OTRA_SUCURSAL,
                    'No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal',
                    'RN-015', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('DATOS_POLIZA', 'varias filas ' || P_CTX.NMRO_PLZA);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la poliza', 'RN-015', P_RES);
  END PRC_CARGAR_DATOS_POLIZA;

  /*
   * RN-NEW-27, RN-NEW-28
   * Reconciliacion tras cesion: si la poliza de RSGOS_VGNTES difiere de la resuelta se usa esa. Luego lee
   * POL_POLIZA_SIMON de PLZAS. Sin fila no hace nada.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; se actualizan NMRO_PLZA, SNA_NMRO_PLZA y SNA_POLIZA_SIMON
   * @param P_RES     resultado que se actualiza si hay mas de un riesgo vigente
   */
  PROCEDURE PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_POLIZA NUMBER;
  BEGIN
    BEGIN
      SELECT RVI_NMRO_PLZA
        INTO V_POLIZA
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        RETURN;
    END;
    IF V_POLIZA != P_CTX.NMRO_PLZA THEN
      P_CTX.NMRO_PLZA     := V_POLIZA;
      P_CTX.SNA_NMRO_PLZA := V_POLIZA;
    END IF;
    BEGIN
      SELECT POL_POLIZA_SIMON
        INTO P_CTX.SNA_POLIZA_SIMON
        FROM PLZAS
       WHERE POL_NMRO_PLZA = V_POLIZA
         AND POL_CDGO_CLSE = P_CTX.CLSE_PLZA
         AND POL_RAM_CDGO = P_CTX.RAM_CDGO;
      P_CTX.POLIZA_SIMON := P_CTX.SNA_POLIZA_SIMON;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        NULL; -- sin poliza en PLZAS se conserva la poliza SIMON ya cargada
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('CESION', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_CONSULTA_POLIZA, 'Error en la consulta de la poliza', 'RN-NEW-27', P_RES);
  END PRC_RECONCILIAR_POLIZA_CESION;

  /*
   * RN-018, RN-019, RN-020-A, RN-020-B
   * Marcas de desempleo: poliza vigente (MARCA_POLIZA = D), periodo de carencia y poliza de desempleo del
   * arrendatario de referencia (P, si no I). Informa sin bloquear; un error deja POLDESEMPLEO en N.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe POLDESEMPLEO, PRDO_CARENCIA, MARCA_POLIZA y la vigencia SIMON
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_TPO_IDNTFCCION    VARCHAR2(3);
    V_NMRO_IDNTFCCION   NUMBER;
    V_MNRO_PLZA_SMON    NUMBER;
    V_FCHA_INCIO_VGNCIA DATE;
    V_FCHA_FNAL_VGNCIA  DATE;
    V_ESTDO_PLZA_SMON   VARCHAR2(50);
    V_ESTDO_CRNCIA      VARCHAR2(50);
    V_ESTDO_VGNTE       VARCHAR2(50) := 'N';
    V_MNSJE             VARCHAR2(500);
  BEGIN
    P_CTX.POLDESEMPLEO       := 'N';
    P_CTX.PRDO_CARENCIA      := NULL;
    P_CTX.MARCA_POLIZA       := NULL;
    P_CTX.TPO_NIT_REFERENCIA := NULL;
    BEGIN
      IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(P_ENTRADA.P_NMRO_SLCTUD) = 'S' THEN
        P_CTX.MARCA_POLIZA     := C_MARCA_DESEMPLEO;
        P_CTX.SNA_MARCA_POLIZA := C_MARCA_DESEMPLEO;
        PRC_AGREGAR_ADVERTENCIA(C_NTF_POLIZA_DESEMPLEO, 'LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO', P_CTX);
      END IF;
      IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(P_ENTRADA.P_NMRO_SLCTUD) = 'S' THEN
        P_CTX.PRDO_CARENCIA := 'SI';
        PRC_AGREGAR_ADVERTENCIA(C_NTF_PERIODO_CARENCIA,
                                'LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA', P_CTX);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -3114 THEN
          RAISE;
        END IF;
        PRC_LOG('MARCAS_DESEMPLEO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
    END;
    BEGIN
      SELECT ARR_TPO_IDNTFCCION, ARR_NMRO_IDNTFCCION
        INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
        FROM ARRNDTRIOS
       WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND ARR_TPO_ARRNDTRIO = C_TPO_NIT_PRINCIPAL;
      P_CTX.TPO_NIT_REFERENCIA := C_TPO_NIT_PRINCIPAL;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT ARR_TPO_IDNTFCCION, ARR_NMRO_IDNTFCCION
            INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION
            FROM ARRNDTRIOS
           WHERE ARR_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
             AND ARR_TPO_ARRNDTRIO = C_TPO_NIT_INQUILINO;
          P_CTX.TPO_NIT_REFERENCIA := C_TPO_NIT_INQUILINO;
        EXCEPTION
          WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
            V_TPO_IDNTFCCION  := NULL;
            V_NMRO_IDNTFCCION := NULL;
        END;
      WHEN TOO_MANY_ROWS THEN
        V_TPO_IDNTFCCION  := NULL;
        V_NMRO_IDNTFCCION := NULL;
    END;
    IF V_TPO_IDNTFCCION IS NULL THEN
      RETURN;
    END IF;
    BEGIN
      PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO(C_CNF_DESEMPLEO_COMPANIA, C_CNF_DESEMPLEO_SECCION,
          C_CNF_DESEMPLEO_RAMO, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, P_ENTRADA.P_NMRO_SLCTUD,
          V_MNRO_PLZA_SMON, V_FCHA_INCIO_VGNCIA, V_FCHA_FNAL_VGNCIA, V_ESTDO_PLZA_SMON,
          V_ESTDO_CRNCIA, V_ESTDO_VGNTE, V_MNSJE);
      P_CTX.POLDESEMPLEO   := SUBSTR(NVL(V_ESTDO_VGNTE, 'N'), 1, 1);
      P_CTX.DSM_NMRO_PLZA  := V_MNRO_PLZA_SMON;
      P_CTX.SIMON_FCHA_DSDE := V_FCHA_INCIO_VGNCIA;
      P_CTX.SIMON_FCHA_HSTA := V_FCHA_FNAL_VGNCIA;
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -3114 THEN
          RAISE;
        END IF;
        PRC_LOG('POLIZA_DESEMPLEO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        P_CTX.POLDESEMPLEO := 'N';
    END;
  END PRC_CARGAR_MARCAS_DESEMPLEO;

  /*
   * RN-232, RN-NEW-30
   * Lee el aviso por SNA_PK (siniestro y ramo) verificando que sea de la solicitud, y la deuda vigente por
   * la mora almacenada (ANT_FCHA_MRA). La poliza se toma del aviso. Sin aviso rechaza.
   * Origen: ANULAR_SINIESTRO, PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion (P_NMRO_SNSTRO y P_RAM_CDGO)
   * @param P_CTX     contexto que recibe el aviso, la poliza y la deuda existentes
   * @param P_RES     resultado que se actualiza si el siniestro no existe
   */
  PROCEDURE PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO,
           SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_TPO_CBRNZA, SNA_DSCRPCION_ESTDO, SNA_MARCA_POLIZA,
           SNA_MARCA_OPERA_SNSTRO, SNA_NMRO_CRTFCDO, SNA_POLIZA_SIMON, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO,
           SNA_VLOR_SLVMNTO_RCBRO, SNA_FCHA_ULTMO_PGO, SNA_USRIO, SNA_FCHA_MDFCCION
      INTO P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA, P_CTX.ANT_FCHA_MRA, P_CTX.SNA_FCHA_AVSO,
           P_CTX.SNA_CAUSA_SNSTRO, P_CTX.SNA_ESTDO_SNSTRO, P_CTX.SNA_ESTDO_PGO, P_CTX.SNA_TPO_CBRNZA,
           P_CTX.SNA_DSCRPCION_ESTDO, P_CTX.SNA_MARCA_POLIZA, P_CTX.SNA_MARCA_OPERA_SNSTRO,
           P_CTX.SNA_NMRO_CRTFCDO, P_CTX.SNA_POLIZA_SIMON, P_CTX.SNA_VLOR_AVSDO, P_CTX.SNA_VLOR_CNSTTDO,
           P_CTX.SNA_VLOR_SLVMNTO_RCBRO, P_CTX.SNA_FCHA_ULTMO_PGO, P_CTX.SNA_USRIO, P_CTX.SNA_FCHA_MDFCCION
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_SNSTRO = P_ENTRADA.P_NMRO_SNSTRO
       AND SNA_RAM_CDGO = P_ENTRADA.P_RAM_CDGO
       AND SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    P_CTX.EXISTE_AVISO    := 'S';
    P_CTX.SNA_NMRO_SNSTRO := P_ENTRADA.P_NMRO_SNSTRO;
    P_CTX.SNA_RAM_CDGO    := P_ENTRADA.P_RAM_CDGO;
    P_CTX.NMRO_PLZA       := P_CTX.SNA_NMRO_PLZA;
    P_CTX.CLSE_PLZA       := P_CTX.SNA_CLSE_PLZA;
    P_CTX.RAM_CDGO        := P_ENTRADA.P_RAM_CDGO;
    P_CTX.POLIZA_SIMON    := P_CTX.SNA_POLIZA_SIMON;
    P_CTX.AVISO_AUMENTO   := CASE WHEN P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO THEN 'S' ELSE 'N' END;
    BEGIN
      SELECT DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DVA_USRIO
        INTO P_CTX.DVA_ESTDO, P_CTX.ANT_DIAS_DSFSE, P_CTX.ANT_VLOR_DSFSE, P_CTX.FCHA_DSCPCION,
             P_CTX.DVA_REPORTADO, P_CTX.DVA_USRIO
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_FCHA_MRA = P_CTX.ANT_FCHA_MRA
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE;
      P_CTX.EXISTE_DEUDA   := 'S';
      P_CTX.DVA_DIAS_DSFSE := P_CTX.ANT_DIAS_DSFSE;
      P_CTX.DVA_VLOR_DSFSE := P_CTX.ANT_VLOR_DSFSE;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.EXISTE_DEUDA := 'N';
    END;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_SINIESTRO_NO_EXISTE, 'El siniestro no existe.', 'RN-232', P_RES);
  END PRC_CARGAR_AVISO_EXISTENTE;

  /*
   * RN-NEW-80, RN-NEW-81
   * TRAER_PERIODOS: periodo contable de la poliza (MMYYYY) y numero de periodos entre la mora y el ultimo dia
   * de ese periodo, PERIODOS = ROUND(DIAS / 30) con FU_RESTA_MES30. Sin periodo o con mensaje devuelve 0.
   * Deja el periodo contable consultado en PRDO (V_PRDO). Un error en la consulta del periodo rechaza.
   * Origen: TRAER_PERIODOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza y FCHA_MRA; recibe PERIODOS y PRDO
   * @param P_RES     resultado que se actualiza si falla la consulta del periodo
   */
  PROCEDURE PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_PERIODO      VARCHAR2(6);
    V_FECHA_FINAL  DATE;
    V_DIAS         NUMBER;
    V_MENSAJE      VARCHAR2(100);
  BEGIN
    P_CTX.PERIODOS := 0;
    P_CTX.PRDO     := NULL;
    BEGIN
      V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(P_CTX.NMRO_PLZA, P_CTX.CLSE_PLZA, P_CTX.RAM_CDGO);
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -3114 THEN
          RAISE;
        END IF;
        PRC_LOG('PERIODO_CONTABLE', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        PRC_SET_ERROR(C_ERR_CONSULTA_PERIODO, 'Error en la consulta del periodo..', 'RN-NEW-81', P_RES);
        RETURN;
    END;
    IF V_PERIODO IS NULL OR P_CTX.FCHA_MRA IS NULL THEN
      RETURN;
    END IF;
    P_CTX.PRDO    := V_PERIODO;
    V_FECHA_FINAL := LAST_DAY(TO_DATE('01' || V_PERIODO, 'DDMMYYYY'));
    V_DIAS        := FU_RESTA_MES30(V_FECHA_FINAL, P_CTX.FCHA_MRA, V_MENSAJE);
    IF V_MENSAJE IS NULL THEN
      P_CTX.PERIODOS := ROUND(V_DIAS / C_DIAS_MES_COMERCIAL);
    END IF;
  END PRC_CARGAR_PERIODO_CONTABLE;

  /*
   * RN-NEW-22, RN-030, RN-NEW-06
   * Fecha de pago y periodo con PKG_SINIESTROS.FUN_FCHA_PAGO para la poliza del aviso. Un error de la funcion
   * o una fecha nula rechaza; con fecha nula se limpian aviso, mora, fecha de pago y periodo.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO), POST-QUERY (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con SNA_NMRO_PLZA, SNA_CLSE_PLZA y SNA_RAM_CDGO; recibe FCHA_PGO y PRDO_PGO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha de pago
   */
  PROCEDURE PRC_CARGAR_FECHA_PAGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                  P_RES IN OUT T_RESULTADO) IS
    V_PERIODO VARCHAR2(6);
  BEGIN
    BEGIN
      P_CTX.FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(P_CTX.SNA_NMRO_PLZA, P_CTX.SNA_CLSE_PLZA,
                                                     P_CTX.SNA_RAM_CDGO, V_PERIODO);
    EXCEPTION
      WHEN OTHERS THEN
        IF SQLCODE = -3114 THEN
          RAISE;
        END IF;
        PRC_LOG('FECHA_PAGO', SQLCODE || ' ' || SUBSTR(SQLERRM, 1, 30));
        PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'Error en la consulta de la fecha de pago.',
                      'RN-NEW-22', P_RES);
        RETURN;
    END;
    P_CTX.PRDO_PGO := V_PERIODO;
    IF P_CTX.FCHA_PGO IS NULL THEN
      P_CTX.FCHA_AVISO := NULL;
      P_CTX.FCHA_MRA   := NULL;
      P_CTX.PRDO_PGO   := NULL;
      PRC_SET_ERROR(C_ERR_FECHA_PAGO_NO_ENCONTRADA, 'No encontro fecha de pago.', 'RN-030', P_RES);
    END IF;
  END PRC_CARGAR_FECHA_PAGO;

  /*
   * RN-115
   * Lee el riesgo vigente de la solicitud (RSGOS_VGNTES). Sin fila advierte que la solicitud esta retirada y
   * busca el riesgo de recibos vigente a la mora (maxima RIR_FCHA_MDFCCION).
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; recibe RV_*, RR_*, RETIRADA y las banderas de riesgo
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VIGENTES IS
      SELECT RVI_NMRO_CRTFCDO, RVI_FCHA_DSDE_ACTUAL, RVI_FCHA_HSTA_ACTUAL, RVI_VLOR_ASGRDO_FLTNTE
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       ORDER BY RVI_FCHA_DSDE_ACTUAL DESC;
    CURSOR C_RECIBOS(P_LIMITE DATE) IS
      SELECT RIR_NMRO_CRTFCDO, RIR_FCHA_DSDE_ACTUAL, RIR_FCHA_HSTA_ACTUAL, RIR_FCHA_MDFCCION,
             RIR_VLOR_ASGRDO_FLTNTE
        FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RIR_FCHA_DSDE_ACTUAL < P_LIMITE
         AND RIR_FCHA_MDFCCION = (SELECT MAX(R2.RIR_FCHA_MDFCCION)
                                    FROM RSGOS_RCBOS R2
                                   WHERE R2.RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                                     AND R2.RIR_FCHA_DSDE_ACTUAL < P_LIMITE)
       ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
    V_VIGENTE C_VIGENTES%ROWTYPE;
    V_RECIBO  C_RECIBOS%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_VIGENTES;
    FETCH C_VIGENTES INTO V_VIGENTE;
    V_HALLADO := C_VIGENTES%FOUND;
    CLOSE C_VIGENTES;
    IF V_HALLADO THEN
      P_CTX.HAY_RIESGO_VIGENTE := 'S';
      P_CTX.RETIRADA           := 'N';
      P_CTX.NMRO_CRTFCDO       := V_VIGENTE.RVI_NMRO_CRTFCDO;
      P_CTX.RV_FCHA_DSDE       := V_VIGENTE.RVI_FCHA_DSDE_ACTUAL;
      P_CTX.RV_FCHA_HSTA       := V_VIGENTE.RVI_FCHA_HSTA_ACTUAL;
      P_CTX.VLOR_ASGRDO_FLTNTE := V_VIGENTE.RVI_VLOR_ASGRDO_FLTNTE;
      RETURN;
    END IF;
    P_CTX.HAY_RIESGO_VIGENTE := 'N';
    P_CTX.RETIRADA           := 'S';
    PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_RETIRADA, 'La solicitud se encuentra retirada.', P_CTX);
    IF P_CTX.FCHA_MRA IS NULL THEN
      RETURN;
    END IF;
    OPEN C_RECIBOS(TRUNC(P_CTX.FCHA_MRA) + 1);
    FETCH C_RECIBOS INTO V_RECIBO;
    V_HALLADO := C_RECIBOS%FOUND;
    CLOSE C_RECIBOS;
    IF V_HALLADO THEN
      P_CTX.HAY_RIESGO_RECIBOS := 'S';
      P_CTX.RR_NMRO_CRTFCDO    := V_RECIBO.RIR_NMRO_CRTFCDO;
      P_CTX.RR_FCHA_DSDE_ACTUAL := V_RECIBO.RIR_FCHA_DSDE_ACTUAL;
      P_CTX.RR_FCHA_HSTA_ACTUAL := V_RECIBO.RIR_FCHA_HSTA_ACTUAL;
      P_CTX.RR_FCHA_MDFCCION   := V_RECIBO.RIR_FCHA_MDFCCION;
      P_CTX.VLOR_ASGRDO_FLTNTE := V_RECIBO.RIR_VLOR_ASGRDO_FLTNTE;
    ELSE
      P_CTX.HAY_RIESGO_RECIBOS := 'N';
    END IF;
  END PRC_CARGAR_RIESGO_VIGENTE;

  /*
   * RN-134
   * Fecha de aumento del valor asegurado del amparo basico en RSGOS_VGNTES_AMPRO. Cualquier error, incluido no
   * encontrarla o varias filas, rechaza.
   * Origen: PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; recibe FCHA_AUMENTO_RIESGO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha
   */
  PROCEDURE PRC_CARGAR_FECHA_AUMENTO_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    SELECT RVA_FCHA_DSDE_ACTUAL
      INTO P_CTX.FCHA_AUMENTO_RIESGO
      FROM RSGOS_VGNTES_AMPRO
     WHERE RVA_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND RVA_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND RVA_RAM_CDGO = P_CTX.RAM_CDGO
       AND RVA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND RVA_CDGO_AMPRO = C_AMPARO_BASICO;
  EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      PRC_LOG('AUMENTO_RIESGO', 'sin fecha ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_FECHA_AUMENTO_RIESGO, 'Error buscando la fecha de aumento del riesgo',
                    'RN-134', P_RES);
  END PRC_CARGAR_FECHA_AUMENTO_RIESGO;

  /*
   * RN-116-A, RN-116-B
   * Fecha de retiro: REN_FCHA_NVDAD de la novedad 02 del amparo 01 del certificado del riesgo de recibos.
   * Sin fila o con otro error rechaza.
   * Origen: PR_BUSCAR_RSGOS_VGNTES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza y RR_NMRO_CRTFCDO; recibe FCHA_RETIRO
   * @param P_RES     resultado que se actualiza si no se encuentra la fecha de retiro
   */
  PROCEDURE PRC_CARGAR_FECHA_RETIRO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
    C_TPO_NVDAD_RETIRO CONSTANT VARCHAR2(2) := '02'; -- REN_TPO_NVDAD de la novedad de retiro
  BEGIN
    SELECT REN_FCHA_NVDAD
      INTO P_CTX.FCHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = C_AMPARO_BASICO
       AND REN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND REN_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND REN_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND REN_RAM_CDGO = P_CTX.RAM_CDGO
       AND REN_TPO_NVDAD = C_TPO_NVDAD_RETIRO
       AND REN_NMRO_CRTFCDO = P_CTX.RR_NMRO_CRTFCDO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(C_ERR_FECHA_RETIRO_NO_ENCONTRADA, 'No se encontro la fecha de retiro del riesgo',
                    'RN-116-A', P_RES);
    WHEN TOO_MANY_ROWS THEN
      PRC_LOG('FECHA_RETIRO', 'varias filas ' || P_ENTRADA.P_NMRO_SLCTUD);
      PRC_SET_ERROR(C_ERR_PERSISTENCIA_GENERICA, 'Error al consultar la fecha de retiro del riesgo',
                    'RN-116-B', P_RES);
  END PRC_CARGAR_FECHA_RETIRO;

  /*
   * RN-118, RN-NEW-65, RN-NEW-25
   * BUSCA_ESTUDIO: SLCTDES_ESTDIOS con ARRNDTRIOS. Con fila y sin seguro toma poliza, clase y ramo del estudio,
   * marca la direccion como requerida y advierte. Sin fila rechaza (nunca estudiada); si la poliza ya estaba
   * resuelta solo advierte que la solicitud no existe en estudios (RN-NEW-25).
   * Origen: BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES), WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe poliza, ESTUDIADA, SIN_SEGURO y REQUIERE_DIRECCION
   * @param P_RES     resultado que se actualiza si la solicitud nunca se estudio
   */
  PROCEDURE PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
    CURSOR C_ESTUDIO IS
      SELECT E.SES_NMRO_PLZA, E.SES_CLSE_PLZA, E.SES_RAM_CDGO
        FROM SLCTDES_ESTDIOS E
       WHERE E.SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
         AND EXISTS (SELECT 1
                       FROM ARRNDTRIOS A
                      WHERE A.ARR_NMRO_SLCTUD = E.SES_NMRO);
    V_ESTUDIO C_ESTUDIO%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_ESTUDIO;
    FETCH C_ESTUDIO INTO V_ESTUDIO;
    V_HALLADO := C_ESTUDIO%FOUND;
    CLOSE C_ESTUDIO;
    IF NOT V_HALLADO THEN
      IF P_CTX.NMRO_PLZA IS NULL THEN
        PRC_SET_ERROR(C_ERR_SOLICITUD_NO_ESTUDIADA, 'La Solicitud nunca se ha estudiado', 'RN-118', P_RES);
      ELSE
        PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_SIN_ESTUDIO, 'La solicitud digitada no existe.', P_CTX);
      END IF;
      RETURN;
    END IF;
    P_CTX.ESTUDIADA          := 'S';
    P_CTX.SIN_SEGURO         := 'S';
    P_CTX.REQUIERE_DIRECCION := 'S';
    P_CTX.NMRO_PLZA          := V_ESTUDIO.SES_NMRO_PLZA;
    P_CTX.CLSE_PLZA          := V_ESTUDIO.SES_CLSE_PLZA;
    P_CTX.RAM_CDGO           := V_ESTUDIO.SES_RAM_CDGO;
    P_CTX.SNA_NMRO_PLZA      := V_ESTUDIO.SES_NMRO_PLZA;
    P_CTX.SNA_CLSE_PLZA      := V_ESTUDIO.SES_CLSE_PLZA;
    P_CTX.SNA_RAM_CDGO       := V_ESTUDIO.SES_RAM_CDGO;
    PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_NO_EN_SEGURO,
                            'La Solicitud No esta en el Seguro, pero fue Estudiada', P_CTX);
  END PRC_CARGAR_ESTUDIO_SOLICITUD;

  /*
   * RN-NEW-25
   * Cabecera: la poliza ya viene de IBUSCA_POLIZA o del estudio. Como WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO), no
   * marca la solicitud como fuera del seguro ni exige direccion: eso lo hace BUSCA_ESTUDIO solo cuando no hay
   * riesgo vigente ni de recibos a la mora (DA-30, D-7). Esa misma decision se toma aqui (como PR_BUSCAR_RSGOS_VGNTES):
   * sin poliza, o con mora informada y sin riesgo vigente ni de recibos a la mora, usa la carga completa del estudio.
   * En otro caso, sin estudio solo advierte.
   * Origen: WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO), PR_BUSCAR_RSGOS_VGNTES (decision de BUSCA_ESTUDIO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza resuelta; recibe la advertencia si no hay estudio
   * @param P_RES     resultado que se actualiza si no hay poliza ni estudio
   */
  PROCEDURE PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    V_MRA DATE := TRUNC(NVL(P_CTX.FCHA_MRA, P_ENTRADA.P_FCHA_MRA));
    V_HAY NUMBER;
  BEGIN
    IF P_CTX.NMRO_PLZA IS NULL THEN
      PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
      RETURN;
    END IF;
    IF V_MRA IS NOT NULL THEN
      SELECT COUNT(*)
        INTO V_HAY
        FROM DUAL
       WHERE EXISTS (SELECT 1 FROM RSGOS_VGNTES V WHERE V.RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD)
          OR EXISTS (SELECT 1
                       FROM RSGOS_RCBOS R
                      WHERE R.RIR_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                        AND R.RIR_FCHA_DSDE_ACTUAL < V_MRA + 1);
      IF V_HAY = 0 THEN
        PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
        RETURN;
      END IF;
    END IF;
    SELECT COUNT(*)
      INTO V_HAY
      FROM SLCTDES_ESTDIOS E
     WHERE E.SES_NMRO = P_ENTRADA.P_NMRO_SLCTUD
       AND EXISTS (SELECT 1
                     FROM ARRNDTRIOS A
                    WHERE A.ARR_NMRO_SLCTUD = E.SES_NMRO)
       AND ROWNUM = 1;
    IF V_HAY = 0 THEN
      PRC_AGREGAR_ADVERTENCIA(C_NTF_SOLICITUD_SIN_ESTUDIO, 'La solicitud digitada no existe.', P_CTX);
    END IF;
  END PRC_VERIFICAR_ESTUDIO_CABECERA;

  /*
   * RN-NEW-08
   * Tipo de tarifa (TAP_TPO_TSA) del amparo, ramo, sucursal y compania de la entrada. Sin fila asume U y advierte.
   * Origen: PR_TIPO_DE_PRIMA
   * @param P_ENTRADA entrada de la operacion (amparo, sucursal y compania)
   * @param P_CTX     contexto con el ramo; recibe TPO_TSA
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_TARIFA(P_AMPARO VARCHAR2) IS
      SELECT TAP_TPO_TSA
        FROM TRFA_AMPROS_PRDCTO
       WHERE TAP_CDGO_AMPRO = P_AMPARO
         AND TAP_RAM_CDGO = P_CTX.RAM_CDGO
         AND TAP_SUC_CDGO = P_ENTRADA.P_CDGO_SUCURSAL
         AND TAP_CIA_CDGO = P_ENTRADA.P_CDGO_COMPANIA
       ORDER BY TAP_TPO_PLZA;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_TARIFA(NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO));
    FETCH C_TARIFA INTO P_CTX.TPO_TSA;
    V_HALLADO := C_TARIFA%FOUND;
    CLOSE C_TARIFA;
    IF NOT V_HALLADO THEN
      P_CTX.TPO_TSA := C_TPO_TARIFA_DEFECTO;
      PRC_AGREGAR_ADVERTENCIA(C_NTF_TARIFA_NO_EXISTE, 'La Tarifa No Existe', P_CTX);
    END IF;
  END PRC_CARGAR_TIPO_TARIFA_AMPARO;

  /*
   * RN-075-A, RN-075-B, RN-075-C
   * Significado del estado del siniestro, del estado de pago y del estado del amparo en CG_REF_CODES. Si el
   * codigo no existe el significado queda NULL.
   * Origen: POST-QUERY (SNA) y POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con los estados; recibe SGNFCDO_ESTDO_SNSTRO, SGNFCDO_ESTDO_PGO y SGNFCDO_ESTDO_AMPRO
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                           P_RES IN OUT T_RESULTADO) IS
    C_DOMINIO_ESTADO_SNSTRO CONSTANT VARCHAR2(20) := 'ESTADO_SINIESTRO';
    C_DOMINIO_ESTADO_PAGO   CONSTANT VARCHAR2(20) := 'ESTADO_SINIESPAGO';
  BEGIN
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_SNSTRO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
         AND RV_LOW_VALUE = P_CTX.SNA_ESTDO_SNSTRO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.SGNFCDO_ESTDO_SNSTRO := NULL;
    END;
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_PGO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_PAGO
         AND RV_LOW_VALUE = P_CTX.SNA_ESTDO_PGO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.SGNFCDO_ESTDO_PGO := NULL;
    END;
    BEGIN
      SELECT SUBSTR(RV_MEANING, 1, 100)
        INTO P_CTX.SGNFCDO_ESTDO_AMPRO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
         AND RV_LOW_VALUE = P_CTX.AMS_ESTDO
         AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.SGNFCDO_ESTDO_AMPRO := NULL;
    END;
  END PRC_CARGAR_SIGNIFICADOS_ESTADO;

  /*
   * RN-270, RN-071
   * Deuda de la solicitud recibida con DVA_ESTDO = 01 (la anulada no aparece). Con P_FCHA_MRA se filtra por esa
   * mora; sin ella se toma la mas reciente. Sin deuda no es error: EXISTE_DEUDA queda en N.
   * Origen: PRE-QUERY (DVA), Query WHERE del bloque DVA
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe la deuda, la mora y FCHA_DSCPCION
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    CURSOR C_DEUDA IS
      SELECT DVA_FCHA_MRA, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_ESTDO
        FROM DDAS_VGNTES_ARRNDMNTOS
       WHERE DVA_NMRO_SLCTUD = P_ENTRADA.P_NMRO_SLCTUD
         AND DVA_ESTDO = C_ESTDO_DEUDA_VIGENTE
         AND (P_ENTRADA.P_FCHA_MRA IS NULL OR DVA_FCHA_MRA = P_ENTRADA.P_FCHA_MRA)
       ORDER BY DVA_FCHA_MRA DESC;
    V_DEUDA   C_DEUDA%ROWTYPE;
    V_HALLADO BOOLEAN;
  BEGIN
    OPEN C_DEUDA;
    FETCH C_DEUDA INTO V_DEUDA;
    V_HALLADO := C_DEUDA%FOUND;
    CLOSE C_DEUDA;
    IF NOT V_HALLADO THEN
      P_CTX.EXISTE_DEUDA := 'N';
      RETURN;
    END IF;
    P_CTX.EXISTE_DEUDA   := 'S';
    P_CTX.ANT_FCHA_MRA   := V_DEUDA.DVA_FCHA_MRA;
    P_CTX.FCHA_MRA       := NVL(P_CTX.FCHA_MRA, V_DEUDA.DVA_FCHA_MRA);
    P_CTX.DVA_DIAS_DSFSE := V_DEUDA.DVA_DIAS_DSFSE;
    P_CTX.DVA_VLOR_DSFSE := V_DEUDA.DVA_VLOR_DSFSE;
    P_CTX.ANT_DIAS_DSFSE := V_DEUDA.DVA_DIAS_DSFSE;
    P_CTX.ANT_VLOR_DSFSE := V_DEUDA.DVA_VLOR_DSFSE;
    P_CTX.FCHA_DSCPCION  := V_DEUDA.DVA_FCHA_DSCPCION;
    P_CTX.DVA_ESTDO      := V_DEUDA.DVA_ESTDO;
  END PRC_CARGAR_DEUDA_CONSULTA;

  /*
   * RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13
   * Avisos de la deuda con estado de pago 00 o 03, ordenados por ramo y siniestro. Los avisos posteriores al
   * primero heredan su fecha de aviso, la poliza del aviso pasa al contexto, la fecha de pago se recalcula por
   * aviso y se suman avisado y constituido por solicitud y mora.
   * Origen: POST-QUERY (SNA), PRE-QUERY (SNA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; recibe CONSULTA.AVISOS y los sumarios SUM_SNA_*
   * @param P_RES     resultado que se actualiza si falla la fecha de pago de un aviso
   */
  PROCEDURE PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
    C_DOMINIO_ESTADO_SNSTRO CONSTANT VARCHAR2(20) := 'ESTADO_SINIESTRO';
    C_DOMINIO_ESTADO_PAGO   CONSTANT VARCHAR2(20) := 'ESTADO_SINIESPAGO';
    CURSOR C_AVISOS(P_MORA DATE) IS
      SELECT A.SNA_NMRO_SNSTRO, A.SNA_RAM_CDGO, A.SNA_NMRO_PLZA, A.SNA_CLSE_PLZA, A.SNA_FCHA_SNSTRO,
             A.SNA_FCHA_AVSO, A.SNA_CAUSA_SNSTRO, A.SNA_ESTDO_SNSTRO, A.SNA_ESTDO_PGO,
             A.SNA_VLOR_AVSDO, A.SNA_VLOR_CNSTTDO,
             (SELECT SUBSTR(C.CAS_DSCRPCION, 1, 100)
                FROM CAUSAS_SNSTRO C
               WHERE C.CAS_CDGO_CAUSA = A.SNA_CAUSA_SNSTRO
                 AND C.CAS_RAM_CDGO = A.SNA_RAM_CDGO) AS DSCRPCION_CAUSA,
             (SELECT SUBSTR(R.RV_MEANING, 1, 100)
                FROM CG_REF_CODES R
               WHERE R.RV_DOMAIN = C_DOMINIO_ESTADO_SNSTRO
                 AND R.RV_LOW_VALUE = A.SNA_ESTDO_SNSTRO
                 AND ROWNUM = 1) AS SGNFCDO_SNSTRO,
             (SELECT SUBSTR(R.RV_MEANING, 1, 100)
                FROM CG_REF_CODES R
               WHERE R.RV_DOMAIN = C_DOMINIO_ESTADO_PAGO
                 AND R.RV_LOW_VALUE = A.SNA_ESTDO_PGO
                 AND ROWNUM = 1) AS SGNFCDO_PGO
        FROM AVSOS_SNSTROS A
       WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_MORA
         AND A.SNA_ESTDO_PGO IN (C_ESTDO_PGO_INICIAL, C_ESTDO_PGO_OBJETADO)
       ORDER BY A.SNA_RAM_CDGO, A.SNA_NMRO_SNSTRO;
    V_AVISO  T_AVISO_CONSULTA;
    V_INDICE PLS_INTEGER := 0;
  BEGIN
    IF P_CTX.FCHA_MRA IS NULL THEN
      RETURN;
    END IF;
    FOR V_FILA IN C_AVISOS(P_CTX.FCHA_MRA) LOOP
      V_INDICE := V_INDICE + 1;
      IF P_CTX.FCHA_AVISO IS NULL THEN
        P_CTX.FCHA_AVISO := V_FILA.SNA_FCHA_AVSO;
      END IF;
      P_CTX.NMRO_PLZA := V_FILA.SNA_NMRO_PLZA;
      P_CTX.CLSE_PLZA := V_FILA.SNA_CLSE_PLZA;
      P_CTX.RAM_CDGO  := V_FILA.SNA_RAM_CDGO;
      P_CTX.SNA_NMRO_PLZA := V_FILA.SNA_NMRO_PLZA;
      P_CTX.SNA_CLSE_PLZA := V_FILA.SNA_CLSE_PLZA;
      P_CTX.SNA_RAM_CDGO  := V_FILA.SNA_RAM_CDGO;
      PRC_CARGAR_FECHA_PAGO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN
        RETURN;
      END IF;
      V_AVISO.NMRO_SNSTRO              := V_FILA.SNA_NMRO_SNSTRO;
      V_AVISO.RAM_CDGO                 := V_FILA.SNA_RAM_CDGO;
      V_AVISO.NMRO_PLZA                := V_FILA.SNA_NMRO_PLZA;
      V_AVISO.CLSE_PLZA                := V_FILA.SNA_CLSE_PLZA;
      V_AVISO.FCHA_SNSTRO              := V_FILA.SNA_FCHA_SNSTRO;
      V_AVISO.FCHA_AVSO                := P_CTX.FCHA_AVISO;
      V_AVISO.FCHA_PGO                 := P_CTX.FCHA_PGO;
      V_AVISO.PRDO                     := P_CTX.PRDO_PGO;
      V_AVISO.CAUSA                    := V_FILA.SNA_CAUSA_SNSTRO;
      V_AVISO.DSCRPCION_CAUSA          := V_FILA.DSCRPCION_CAUSA;
      V_AVISO.ESTDO_SNSTRO             := V_FILA.SNA_ESTDO_SNSTRO;
      V_AVISO.SIGNIFICADO_ESTDO_SNSTRO := V_FILA.SGNFCDO_SNSTRO;
      V_AVISO.ESTDO_PGO                := V_FILA.SNA_ESTDO_PGO;
      V_AVISO.SIGNIFICADO_ESTDO_PGO    := V_FILA.SGNFCDO_PGO;
      V_AVISO.VLOR_AVSDO               := V_FILA.SNA_VLOR_AVSDO;
      V_AVISO.VLOR_CNSTTDO             := V_FILA.SNA_VLOR_CNSTTDO;
      P_CTX.CONSULTA.AVISOS(V_INDICE)  := V_AVISO;
    END LOOP;
    SELECT NVL(SUM(SNA_VLOR_AVSDO), 0), NVL(SUM(SNA_VLOR_CNSTTDO), 0)
      INTO P_CTX.SUM_SNA_VLOR_AVSDO, P_CTX.SUM_SNA_VLOR_CNSTTDO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_FCHA_SNSTRO = P_CTX.FCHA_MRA;
    P_CTX.CONSULTA.SUM_VLOR_AVSDO   := P_CTX.SUM_SNA_VLOR_AVSDO;
    P_CTX.CONSULTA.SUM_VLOR_CNSTTDO := P_CTX.SUM_SNA_VLOR_CNSTTDO;
  END PRC_CARGAR_AVISOS_CONSULTA;

  /*
   * RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12
   * Arrendatarios de la solicitud, solo lectura. Con riesgo vigente en RSGOS_VGNTES se devuelven los vigentes
   * (origen V); si no, los de la fila mas reciente de RSGOS_RCBOS_NITS ordenados por RRN_TPO_NIT DESC (origen R).
   * El nombre sale de PK_TERCEROS.F_NOMBRES.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS), POST-QUERY (ARR_VIG) y (ARR_RET)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con la poliza; recibe ARRENDATARIOS y CONSULTA.ARRENDATARIOS
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                              P_RES IN OUT T_RESULTADO) IS
    CURSOR C_VIGENTES IS
      SELECT RVN_PRS_TPO_IDNTFCCION AS TPO_IDNTFCCION, RVN_PRS_NMRO_IDNTFCCION AS NMRO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION), 1, 200) AS NMBRE,
             RVN_TPO_NIT AS TPO_NIT
        FROM RSGOS_VGNTES_NITS
       WHERE RVN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RVN_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND RVN_CLSE_PLZA = P_CTX.CLSE_PLZA
         AND RVN_RAM_CDGO = P_CTX.RAM_CDGO;
    CURSOR C_RETIRADOS IS
      SELECT RRN_TPO_IDNTFCCION AS TPO_IDNTFCCION, RRN_NMRO_IDNTFCCION AS NMRO_IDNTFCCION,
             SUBSTR(PK_TERCEROS.F_NOMBRES(RRN_NMRO_IDNTFCCION, RRN_TPO_IDNTFCCION), 1, 200) AS NMBRE,
             RRN_TPO_NIT AS TPO_NIT
        FROM RSGOS_RCBOS_NITS
       WHERE RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND RRN_NMRO_PLZA = P_CTX.NMRO_PLZA
         AND RRN_CLSE_PLZA = P_CTX.CLSE_PLZA
         AND RRN_RAM_CDGO = P_CTX.RAM_CDGO
         AND RRN_FCHA_MDFCCION = (SELECT MAX(N2.RRN_FCHA_MDFCCION)
                                    FROM RSGOS_RCBOS_NITS N2
                                   WHERE N2.RRN_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
                                     AND N2.RRN_NMRO_PLZA = P_CTX.NMRO_PLZA
                                     AND N2.RRN_CLSE_PLZA = P_CTX.CLSE_PLZA
                                     AND N2.RRN_RAM_CDGO = P_CTX.RAM_CDGO)
       ORDER BY RRN_TPO_NIT DESC;
    V_ARRENDATARIO T_ARRENDATARIO_CONSULTA;
    V_EXISTE       NUMBER;
    V_INDICE       PLS_INTEGER := 0;
  BEGIN
    P_CTX.ARRENDATARIOS.DELETE;
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND RVI_NMRO_PLZA = P_CTX.NMRO_PLZA
       AND RVI_CLSE_PLZA = P_CTX.CLSE_PLZA
       AND RVI_RAM_CDGO = P_CTX.RAM_CDGO
       AND ROWNUM = 1;
    IF V_EXISTE > 0 THEN
      V_ARRENDATARIO.ORIGEN := 'V';
      FOR V_FILA IN C_VIGENTES LOOP
        V_INDICE := V_INDICE + 1;
        V_ARRENDATARIO.TPO_IDNTFCCION  := V_FILA.TPO_IDNTFCCION;
        V_ARRENDATARIO.NMRO_IDNTFCCION := V_FILA.NMRO_IDNTFCCION;
        V_ARRENDATARIO.NMBRE           := V_FILA.NMBRE;
        V_ARRENDATARIO.TPO_NIT         := V_FILA.TPO_NIT;
        P_CTX.ARRENDATARIOS(V_INDICE)  := V_ARRENDATARIO;
      END LOOP;
    ELSE
      V_ARRENDATARIO.ORIGEN := 'R';
      FOR V_FILA IN C_RETIRADOS LOOP
        V_INDICE := V_INDICE + 1;
        V_ARRENDATARIO.TPO_IDNTFCCION  := V_FILA.TPO_IDNTFCCION;
        V_ARRENDATARIO.NMRO_IDNTFCCION := V_FILA.NMRO_IDNTFCCION;
        V_ARRENDATARIO.NMBRE           := V_FILA.NMBRE;
        V_ARRENDATARIO.TPO_NIT         := V_FILA.TPO_NIT;
        P_CTX.ARRENDATARIOS(V_INDICE)  := V_ARRENDATARIO;
      END LOOP;
    END IF;
    P_CTX.CONSULTA.ARRENDATARIOS := P_CTX.ARRENDATARIOS;
    PRC_LOG('ARRENDATARIOS', V_ARRENDATARIO.ORIGEN || ' ' || V_INDICE);
  END PRC_CARGAR_ARRENDATARIOS_CONSULTA;

  /*
   * RN-NEW-53
   * Direccion de estudio (tipo E) de la solicitud cuando no se informa la del inmueble. Sin fila advierte.
   * Origen: WHEN-NEW-BLOCK-INSTANCE (DRC)
   * @param P_ENTRADA entrada de la operacion (P_DIRECCION_INMUEBLE)
   * @param P_CTX     contexto que recibe DIRECCION_ESTUDIO
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF P_ENTRADA.P_DIRECCION_INMUEBLE IS NOT NULL THEN
      RETURN;
    END IF;
    SELECT SUBSTR(DI_DIRECCION, 1, 200)
      INTO P_CTX.DIRECCION_ESTUDIO
      FROM DIRECCIONES
     WHERE DI_SOLICITUD = P_ENTRADA.P_NMRO_SLCTUD
       AND DI_TPO_DRCCION = C_TPO_DIRECCION_ESTUDIO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.DIRECCION_ESTUDIO := NULL;
      PRC_AGREGAR_ADVERTENCIA(C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA,
                              'No se encontro direccion de estudio', P_CTX);
  END PRC_CARGAR_DIRECCION_ESTUDIO;

  /*
   * RN-074, RN-NEW-18
   * Advierte si la solicitud tiene cambios de arrendatarios en RSGOS_SGMNTO y si el contrato ya fue revisado
   * en DTLLE_DCMNTOS_SNSTRO. No bloquea.
   * Origen: PR_CONSULTA_RSGOS_SGMNTO, WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe las advertencias
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
    V_EXISTE NUMBER;
  BEGIN
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM RSGOS_SGMNTO
     WHERE RSG_SLCTD = P_ENTRADA.P_NMRO_SLCTUD
       AND ROWNUM = 1;
    IF V_EXISTE > 0 THEN
      PRC_AGREGAR_ADVERTENCIA(C_NTF_CAMBIO_ARRENDATARIOS,
          'La solicitud ha tenido cambios en los arrendatarios en el modulo de operacion. Verifique', P_CTX);
    END IF;
    SELECT COUNT(*)
      INTO V_EXISTE
      FROM DTLLE_DCMNTOS_SNSTRO
     WHERE DDS_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD;
    IF V_EXISTE > 0 THEN
      PRC_AGREGAR_ADVERTENCIA(C_NTF_CONTRATO_REVISADO, 'El contrato ya fue revisado y aprobado', P_CTX);
    END IF;
  END PRC_CARGAR_CAMBIOS_ARRENDATARIOS;

  /*
   * RN-NEW-21
   * Advierte si existe un aviso de la solicitud con estado de siniestro 09 y estado de pago 03, con la fecha de
   * aviso maxima. No bloquea.
   * Origen: KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto que recibe la advertencia
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_FECHA DATE;
  BEGIN
    SELECT MAX(SNA_FCHA_AVSO)
      INTO V_FECHA
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
       AND SNA_ESTDO_SNSTRO = C_ESTDO_SNSTRO_OBJETADO
       AND SNA_ESTDO_PGO = C_ESTDO_PGO_OBJETADO;
    IF V_FECHA IS NOT NULL THEN
      PRC_AGREGAR_ADVERTENCIA(C_NTF_OBJETADO_EXISTENTE,
          'Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso '
          || TO_CHAR(V_FECHA, 'DD/MM/YYYY'), P_CTX);
    END IF;
  END PRC_CARGAR_AVISO_OBJETADO;

  /*
   * RN-NEW-09, RN-NEW-10, RN-NEW-11
   * Conceptos de valor de los avisos de la deuda (origen E). El valor mensual es el total dividido por
   * VSN_PRDOS cuando los periodos son mayores que cero; en conceptos de recuperacion (R) el constituido mensual
   * es el total sin dividir. El asegurado sale de F_VALORES_ASEGURADOS.
   * Origen: POST-QUERY (VSN), BUSCAR_ASEGURADO
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto con FCHA_MRA; agrega los conceptos a CONSULTA.CONCEPTOS
   * @param P_RES     resultado de la operacion (no se modifica)
   */
  PROCEDURE PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    CURSOR C_CONCEPTOS(P_MORA DATE) IS
      SELECT V.VSN_CNCPTO_VLOR, V.VSN_CDGO_AMPRO, V.VSN_RAM_CDGO, V.VSN_PRDOS, V.VSN_VLOR_AVSDO,
             V.VSN_VLOR_CNSTTDO, V.VSN_FCHA_DSDE, V.VSN_FCHA_HSTA, A.SNA_NMRO_PLZA,
             SUBSTR(P.VPR_DSCRPCION, 1, 100) AS VPR_DSCRPCION, P.VPR_TPO_VLOR
        FROM VLRES_SNSTROS V
       INNER JOIN AVSOS_SNSTROS A
          ON A.SNA_NMRO_SNSTRO = V.VSN_NMRO_SNSTRO
         AND A.SNA_RAM_CDGO = V.VSN_RAM_CDGO
       INNER JOIN VLRES_PRDCTO P
          ON P.VPR_RAM_CDGO = V.VSN_RAM_CDGO
         AND P.VPR_CDGO = V.VSN_CNCPTO_VLOR
       WHERE A.SNA_NMRO_ITEM = P_ENTRADA.P_NMRO_SLCTUD
         AND A.SNA_FCHA_SNSTRO = P_MORA
         AND A.SNA_ESTDO_PGO IN (C_ESTDO_PGO_INICIAL, C_ESTDO_PGO_OBJETADO)
       ORDER BY V.VSN_RAM_CDGO, V.VSN_NMRO_SNSTRO, V.VSN_CDGO_AMPRO, V.VSN_CNCPTO_VLOR;
    V_CONCEPTO T_CONCEPTO_CONSULTA;
    V_VACIO    T_CONCEPTO_CONSULTA;
    V_ASEGURADO VARCHAR2(240);
    V_INDICE   PLS_INTEGER := P_CTX.CONSULTA.CONCEPTOS.COUNT;
  BEGIN
    IF P_CTX.FCHA_MRA IS NULL THEN
      RETURN;
    END IF;
    FOR V_FILA IN C_CONCEPTOS(P_CTX.FCHA_MRA) LOOP
      V_INDICE := V_INDICE + 1;
      V_CONCEPTO := V_VACIO;
      V_CONCEPTO.CNCPTO_VLOR  := V_FILA.VSN_CNCPTO_VLOR;
      V_CONCEPTO.DSCRPCION    := V_FILA.VPR_DSCRPCION;
      V_CONCEPTO.TPO_VLOR     := V_FILA.VPR_TPO_VLOR;
      V_CONCEPTO.CDGO_AMPRO   := V_FILA.VSN_CDGO_AMPRO;
      V_CONCEPTO.PRDOS        := V_FILA.VSN_PRDOS;
      V_CONCEPTO.VLOR_AVSDO   := V_FILA.VSN_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO := V_FILA.VSN_VLOR_CNSTTDO;
      V_CONCEPTO.FCHA_DSDE1   := V_FILA.VSN_FCHA_DSDE;
      V_CONCEPTO.FCHA_HSTA1   := V_FILA.VSN_FCHA_HSTA;
      V_CONCEPTO.ORIGEN       := 'E';
      IF NVL(V_FILA.VSN_PRDOS, 0) > 0 THEN
        V_CONCEPTO.VLOR_AVSDO_MENSUAL   := V_FILA.VSN_VLOR_AVSDO / V_FILA.VSN_PRDOS;
        V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := V_FILA.VSN_VLOR_CNSTTDO / V_FILA.VSN_PRDOS;
      END IF;
      IF V_FILA.VPR_TPO_VLOR = C_TPO_VLOR_RECUPERACION THEN
        V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := V_FILA.VSN_VLOR_CNSTTDO;
      END IF;
      BEGIN
        V_CONCEPTO.ASGRDO := F_VALORES_ASEGURADOS(P_ENTRADA.P_NMRO_SLCTUD, V_FILA.SNA_NMRO_PLZA,
                                                  V_FILA.VSN_CDGO_AMPRO, V_FILA.VSN_RAM_CDGO,
                                                  V_FILA.VSN_CNCPTO_VLOR, V_ASEGURADO);
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_CONCEPTO.ASGRDO := NULL;
      END;
      P_CTX.CONSULTA.CONCEPTOS(V_INDICE) := V_CONCEPTO;
    END LOOP;
  END PRC_CARGAR_CONCEPTOS_CONSULTA;

