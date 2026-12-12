  /* ======================================================================
     SECCION 4: reglas que dependen de un discriminador (retiro, tarifa,
     aviso con aumento, tipo de concepto)
     ====================================================================== */

  /* Resuelve el periodo 2 de una solicitud retirada y fraccionada.
     RN-NEW-20: si no hay periodo 2 y la mora no es dia 01, el periodo 2 empieza en la mora y termina
     un dia antes de la fecha de retiro del seguro. Un error rechaza con C_ERR_FECHA_RETIRO.
     Origen: PR_ENVIA_LIQUIDACION (marca RE OJO DAP). Fraccionada se deduce de la mora distinta de dia 01.
     @param P_CTX contexto de la operacion (IN OUT): se llenan P_FCHA_DSDE2 y P_FCHA_HSTA2 de la entrada
     @param P_RES resultado: OK, o C_ERR_FECHA_RETIRO (OUT) */
  PROCEDURE PRC_RESOLVER_RETIRO_PERIODO2(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
    V_FCHA_RETIRO DATE;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) <> C_SI
       OR P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL
       OR TO_CHAR(P_CTX.ENTRADA.P_FCHA_MRA, 'DD') = C_DIA_PRIMERO THEN
      RETURN;
    END IF;

    BEGIN
      V_FCHA_RETIRO := FECHA_RETIRO_SEG(P_CTX.ENTRADA.P_NMRO_SLCTUD,
                                        P_CTX.AVS_NMRO_PLZA,
                                        P_CTX.AVS_CLSE_PLZA,
                                        P_CTX.ENTRADA.P_RAM_CDGO,
                                        C_CNF_AMPARO_CANON);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_LOG('FECHA_RETIRO_SEG sin datos solicitud ' || P_CTX.ENTRADA.P_NMRO_SLCTUD);
        PRC_SET_ERROR(C_ERR_FECHA_RETIRO, 'Error al consultar la fecha de retiro del riesgo',
                      'RN-NEW-20', P_RES);
        RETURN;
      WHEN OTHERS THEN
        IF SQLCODE = C_ORA_CONEXION THEN
          RAISE;
        END IF;
        PRC_LOG('FECHA_RETIRO_SEG ' || SQLERRM);
        PRC_SET_ERROR(C_ERR_FECHA_RETIRO, 'Error al consultar la fecha de retiro del riesgo',
                      'RN-NEW-20', P_RES);
        RETURN;
    END;

    P_CTX.ENTRADA.P_FCHA_DSDE2 := P_CTX.ENTRADA.P_FCHA_MRA;
    P_CTX.ENTRADA.P_FCHA_HSTA2 := V_FCHA_RETIRO - 1;
  END PRC_RESOLVER_RETIRO_PERIODO2;

  /* Aplica la tarifa cargada a cada periodo que se liquida (LIQUIDAR1 y LIQUIDAR2).
     RN-219-A, tarifa M: valor diario = MENOR_VLOR / 30 y hasta limitada a la fecha de desocupacion.
     En modo cambiar, al recortar el hasta se recalculan los dias con FU_RESTA_MES30; en los demas casos
     los dias quedan en SVE_PRDOS por 30.
     RN-219-B, tarifa U: hasta = desde y valor = menor entre el valor del periodo y el avisado, sin dividir.
     Con D-32 cada periodo usa su propio desde y su propio valor. Otra tarifa no calcula nada.
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT): se ajustan VLOR_DIARIO1/2, MENOR_VLOR1/2 y fechas hasta y dias de la entrada
     @param P_RES resultado: siempre OK (OUT) */
  PROCEDURE PRC_APLICAR_TARIFA_PERIODO(P_CTX IN OUT T_CONTEXTO,
                                       P_RES OUT T_RESULTADO) IS
    V_MENSAJE     VARCHAR2(500);
    V_RECORTADO   BOOLEAN;
    V_LIQUIDA     BOOLEAN;
    V_DSDE        DATE;
    V_HSTA        DATE;
    V_DIAS        NUMBER;
    V_VLOR        NUMBER;
    V_MENOR       NUMBER;
    V_VLOR_DIARIO NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.TPO_TSA, ' ') NOT IN (C_TPO_TSA_MENSUAL, C_TPO_TSA_UNICA) THEN
      RETURN;
    END IF;

    FOR V_PERIODO IN 1 .. 2 LOOP
      IF V_PERIODO = 1 THEN
        V_LIQUIDA := P_CTX.LIQUIDAR1;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
        V_DIAS    := P_CTX.ENTRADA.P_DIAS1;
        V_VLOR    := P_CTX.ENTRADA.P_VLOR1;
        V_MENOR   := P_CTX.MENOR_VLOR1;
      ELSE
        V_LIQUIDA := P_CTX.LIQUIDAR2;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
        V_DIAS    := P_CTX.ENTRADA.P_DIAS2;
        V_VLOR    := P_CTX.ENTRADA.P_VLOR2;
        V_MENOR   := P_CTX.MENOR_VLOR2;
      END IF;

      CONTINUE WHEN NOT V_LIQUIDA;

      IF P_CTX.TPO_TSA = C_TPO_TSA_MENSUAL THEN
        V_VLOR_DIARIO := V_MENOR / C_DIAS_MES_COMERCIAL;
        V_RECORTADO   := P_CTX.FCHA_DSCPCION IS NOT NULL AND V_HSTA > P_CTX.FCHA_DSCPCION;
        IF V_RECORTADO THEN
          V_HSTA := P_CTX.FCHA_DSCPCION;
        END IF;
        IF P_CTX.MODO = C_MODO_CAMBIAR AND V_RECORTADO THEN
          V_MENSAJE := NULL;
          V_DIAS    := FU_RESTA_MES30(V_HSTA, V_DSDE, V_MENSAJE);
          IF V_MENSAJE IS NOT NULL THEN
            PRC_LOG('FU_RESTA_MES30 ' || V_MENSAJE);
          END IF;
        ELSIF P_CTX.SVE_PRDOS IS NOT NULL THEN
          V_DIAS := P_CTX.SVE_PRDOS * C_DIAS_MES_COMERCIAL;
        END IF;
      ELSE
        IF V_VLOR >= P_CTX.ENTRADA.P_VLOR_AVSDO THEN
          V_MENOR := P_CTX.ENTRADA.P_VLOR_AVSDO;
        ELSE
          V_MENOR := V_VLOR;
        END IF;
        V_VLOR_DIARIO := V_MENOR;
        V_HSTA        := V_DSDE;
      END IF;

      IF V_PERIODO = 1 THEN
        P_CTX.ENTRADA.P_FCHA_HSTA1 := V_HSTA;
        P_CTX.ENTRADA.P_DIAS1      := V_DIAS;
        P_CTX.MENOR_VLOR1          := V_MENOR;
        P_CTX.VLOR_DIARIO1         := V_VLOR_DIARIO;
        IF P_CTX.TPO_TSA = C_TPO_TSA_UNICA THEN
          P_CTX.FCHA_DSDE_EVALUADA := V_DSDE;
        END IF;
      ELSE
        P_CTX.ENTRADA.P_FCHA_HSTA2 := V_HSTA;
        P_CTX.ENTRADA.P_DIAS2      := V_DIAS;
        P_CTX.MENOR_VLOR2          := V_MENOR;
        P_CTX.VLOR_DIARIO2         := V_VLOR_DIARIO;
      END IF;
    END LOOP;
  END PRC_APLICAR_TARIFA_PERIODO;

  /* Calcula los dias de cada periodo que se liquida con base de mes de 30 (solo tarifa M).
     RN-220-A: con SVE_PRDOS = 2 el desde es el desde del periodo. RN-220-B: sin cambio de fecha y con retiro
     el desde es el del periodo. En esas dos rutas un mensaje de FU_RESTA_MES30 rechaza con C_ERR_CALCULO_DIAS
     y el llamador revierte la transaccion. RN-220-C: sin cambio de fecha y sin retiro el desde se adelanta
     un mes si el hasta es menor que desde + 1 mes y el aviso no es A; con cambio de fecha el desde es el del
     periodo; en estas rutas no se evalua el mensaje.
     El desde efectivo del periodo 1 queda en FCHA_DSDE_EVALUADA y el del periodo 2 en P_FCHA_DSDE2.
     -- PENDIENTE: T_CONTEXTO no tiene un campo para el desde efectivo del periodo 2.
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT): se llenan P_DIAS1/2 de la entrada y los desde efectivos
     @param P_RES resultado: OK, o C_ERR_CALCULO_DIAS (OUT) */
  PROCEDURE PRC_CALCULAR_DIAS_PERIODO(P_CTX IN OUT T_CONTEXTO,
                                      P_RES OUT T_RESULTADO) IS
    V_MENSAJE  VARCHAR2(500);
    V_LIQUIDA  BOOLEAN;
    V_EVALUA   BOOLEAN;
    V_DSDE     DATE;
    V_HSTA     DATE;
    V_DESDE    DATE;
    V_DIAS     NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.TPO_TSA, ' ') <> C_TPO_TSA_MENSUAL THEN
      RETURN;
    END IF;

    FOR V_PERIODO IN 1 .. 2 LOOP
      IF V_PERIODO = 1 THEN
        V_LIQUIDA := P_CTX.LIQUIDAR1;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE1;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA1;
      ELSE
        V_LIQUIDA := P_CTX.LIQUIDAR2;
        V_DSDE    := P_CTX.ENTRADA.P_FCHA_DSDE2;
        V_HSTA    := P_CTX.ENTRADA.P_FCHA_HSTA2;
      END IF;

      CONTINUE WHEN NOT V_LIQUIDA;

      V_DESDE  := V_DSDE;
      V_EVALUA := FALSE;
      IF NVL(P_CTX.SVE_PRDOS, 0) = C_PRDOS_DOS THEN
        V_EVALUA := TRUE;
      ELSIF NVL(P_CTX.ENTRADA.P_CAMBIO_FECHA, C_NO) = C_NO THEN
        IF NVL(P_CTX.ENTRADA.P_RETIRO, C_NO) = C_SI THEN
          V_EVALUA := TRUE;
        ELSIF V_HSTA < ADD_MONTHS(V_DSDE, 1)
              AND P_CTX.AVS_DSCRPCION_ESTDO <> C_AVISO_CON_AUMENTO THEN
          V_DESDE := ADD_MONTHS(V_DSDE, 1);
        END IF;
      END IF;

      V_MENSAJE := NULL;
      V_DIAS    := FU_RESTA_MES30(V_HSTA, V_DESDE, V_MENSAJE);

      IF V_PERIODO = 1 THEN
        P_CTX.ENTRADA.P_DIAS1    := V_DIAS;
        P_CTX.FCHA_DSDE_EVALUADA := V_DESDE;
      ELSE
        P_CTX.ENTRADA.P_DIAS2      := V_DIAS;
        P_CTX.ENTRADA.P_FCHA_DSDE2 := V_DESDE;
      END IF;

      IF V_EVALUA AND V_MENSAJE IS NOT NULL THEN
        PRC_SET_ERROR(C_ERR_CALCULO_DIAS, V_MENSAJE, 'RN-220-A', P_RES);
        EXIT;
      END IF;
    END LOOP;
  END PRC_CALCULAR_DIAS_PERIODO;

  /* Registra la novedad de aumento con PKG_OPERACION.PRC_NOVEDADES.
     RN-209: con aviso A se envia el valor asegurado y en otro caso el constituido; el avisado es siempre
     P_VLOR_AVSDO. RN-NEW-10 y D-33: con rechazo no bloqueante el mensaje se anula antes de la llamada y
     despues se evalua; un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO. RN-210-A: sin rechazo una
     excepcion se registra en el log y continua; luego un mensaje no nulo rechaza con C_ERR_NOVEDAD_AUMENTO.
     PRC_NOVEDADES hace COMMIT y ROLLBACK propios (D-16). Deja ENTRO en el contexto.
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto de la operacion (IN OUT): se actualizan CERTIFICADO_AUMENTO, ENTRO y MENSAJE_NOVEDAD
     @param P_RES resultado: OK, o C_ERR_NOVEDAD_AUMENTO (OUT) */
  PROCEDURE PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
    V_MENSAJE      VARCHAR2(2000);
    V_VLOR_ENVIADO NUMBER;
    V_CDGO_NOVEDAD VARCHAR2(2);
    V_CERTIFICADO  NUMBER;
    V_ENTRO        NUMBER;
    V_REGLA        VARCHAR2(30);
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, ' ') = C_AVISO_CON_AUMENTO THEN
      V_VLOR_ENVIADO := P_CTX.VLOR_ASEGURADO_VIGENTE;
    ELSE
      V_VLOR_ENVIADO := P_CTX.CNSTTDO_TOTAL;
    END IF;
    V_CDGO_NOVEDAD := NVL(P_CTX.CDGO_NOVEDAD, C_CNF_NOVEDAD_AUMENTO);
    V_CERTIFICADO  := P_CTX.CERTIFICADO_AUMENTO;
    V_ENTRO        := P_CTX.ENTRO;
    V_MENSAJE      := NULL;

    IF P_CTX.RCH_NO_BLOQUEANTE THEN
      V_REGLA := 'RN-NEW-10';
    ELSE
      V_REGLA := 'RN-210-A';
    END IF;

    BEGIN
      PKG_OPERACION.PRC_NOVEDADES(P_CTX.ENTRADA.P_NMRO_SLCTUD,
                                  P_CTX.AVS_NMRO_PLZA,
                                  P_CTX.AVS_CLSE_PLZA,
                                  P_CTX.ENTRADA.P_RAM_CDGO,
                                  P_CTX.POL_SUC_CDGO,
                                  P_CTX.POL_SUC_CIA_CDGO,
                                  P_CTX.FCHA_NOVEDAD,
                                  P_CTX.ENTRADA.P_CDGO_AMPRO,
                                  P_CTX.ENTRADA.P_CNCPTO_VLOR,
                                  V_VLOR_ENVIADO,
                                  V_CERTIFICADO,
                                  P_CTX.ENTRADA.P_VLOR_AVSDO,
                                  V_CDGO_NOVEDAD,
                                  V_ENTRO,
                                  C_CNF_MODULO,
                                  V_MENSAJE,
                                  P_CTX.ENTRADA.P_USUARIO,
                                  C_CNF_NV_CESION,
                                  C_CNF_NV_COBRAR,
                                  P_CTX.PERIODO_SEGURO,
                                  NULL,
                                  NULL,
                                  C_CNF_NV_NOVEDAD_WEB);
    EXCEPTION
      WHEN OTHERS THEN
        IF P_CTX.RCH_NO_BLOQUEANTE OR SQLCODE = C_ORA_CONEXION THEN
          RAISE;
        END IF;
        PRC_LOG('PRC_NOVEDADES ' || SQLERRM);
    END;

    P_CTX.CERTIFICADO_AUMENTO := V_CERTIFICADO;
    P_CTX.ENTRO               := V_ENTRO;
    P_CTX.MENSAJE_NOVEDAD     := SUBSTR(V_MENSAJE, 1, C_LONG_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      PRC_SET_ERROR(C_ERR_NOVEDAD_AUMENTO, V_MENSAJE, V_REGLA, P_RES);
    END IF;
  END PRC_REGISTRAR_NOVEDAD_AUMENTO;

  /* Calcula los valores que se guardan en VLRES_SNSTROS.
     RN-NEW-17 (calculo): con aviso A, avisado y constituido son el avisado digitado por SVE_PRDOS; si el
     concepto es de recuperacion (R) el constituido es avisado / SVE_PRDOS. Sin aviso A se conservan los
     totales calculados en el contexto.
     Origen: commit implicito del bloque VSN (PRE-UPDATE).
     @param P_CTX contexto de la operacion (IN OUT): se llenan VLOR_AVSDO_PERSISTIR y VLOR_CNSTTDO_PERSISTIR
     @param P_RES resultado: siempre OK (OUT) */
  PROCEDURE PRC_CALCULAR_VALORES_PERSISTIR(P_CTX IN OUT T_CONTEXTO,
                                           P_RES OUT T_RESULTADO) IS
    V_TOTAL NUMBER;
  BEGIN
    PRC_SET_OK(P_RES);
    IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, ' ') = C_AVISO_CON_AUMENTO THEN
      V_TOTAL := P_CTX.ENTRADA.P_VLOR_AVSDO * P_CTX.SVE_PRDOS;
      P_CTX.VLOR_AVSDO_PERSISTIR   := V_TOTAL;
      P_CTX.VLOR_CNSTTDO_PERSISTIR := V_TOTAL;
      IF P_CTX.CNC_TPO_VLOR = C_TPO_VLOR_RECUPERACION AND NVL(P_CTX.SVE_PRDOS, 0) <> 0 THEN
        P_CTX.VLOR_CNSTTDO_PERSISTIR := P_CTX.VLOR_AVSDO_PERSISTIR / P_CTX.SVE_PRDOS;
      END IF;
    ELSE
      P_CTX.VLOR_AVSDO_PERSISTIR   := P_CTX.AVSDO_TOTAL;
      P_CTX.VLOR_CNSTTDO_PERSISTIR := P_CTX.CNSTTDO_TOTAL;
    END IF;
  END PRC_CALCULAR_VALORES_PERSISTIR;

