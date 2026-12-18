  /* ==========================================================================
     SECCION 6: orquestacion por operacion
     Convenciones: MODO del contexto = 'A' alta, 'M' modificacion, 'D' amparo adicional.
     Cada orquestador se detiene en el primer resultado distinto de OK.
     Ningun orquestador hace COMMIT ni ROLLBACK: lo decide la operacion publica.
     ========================================================================== */

  /*
   * RN-NEW-19
   * Consulta de cabecera: arrendatario, poliza, vigencia, desempleo y carencia, y validaciones de
   * solicitud y poliza. Una excepcion no controlada devuelve un error generico; el detalle solo va al log.
   * Conserva el MODO que traiga el contexto, porque el inicio del contexto lo limpia.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    -- El contexto lo inicia la operacion publica antes de validar la entrada; reiniciarlo aqui borraba
    -- la fecha de aviso y la mora informadas (correccion D-1 de las pruebas por regla, 2026-12-01).
    PRC_CARGAR_ARRENDATARIO_PRINCIPAL(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_POLIZA_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_DATOS_POLIZA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_RECONCILIAR_POLIZA_CESION(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_POLIZA_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_POLIZA_NO_PROVISORIA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_MARCAS_DESEMPLEO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_CAMBIOS_ARRENDATARIOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_ESTUDIO_CABECERA(P_ENTRADA, P_CTX, P_RES);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
  END PRC_ORQ_CONSULTAR_CABECERA;

  /*
   * Consulta de fechas: fecha de aviso, rango de cobro, mora propuesta, fecha de pago, periodos y avisos objetados.
   * Las validaciones de la mora solo corren si se digito una mora y la operacion es una consulta, un alta
   * o una modificacion con cambio de mora (un aviso existente no se compara contra si mismo).
   * Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO), KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) y KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                     P_RES IN OUT T_RESULTADO) IS
    V_VALIDA_MORA BOOLEAN := (P_ENTRADA.P_FCHA_MRA IS NOT NULL
                              AND (NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S'));
  BEGIN
    PRC_VALIDAR_FECHA_AVISO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_AVISO_OBJETADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_FECHA_PAGO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_RANGO_COBRO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    IF V_VALIDA_MORA THEN
      PRC_VALIDAR_RANGO_FECHA_MORA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_MORA_UNICA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_PAGO_ANTERIOR(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_CONSULTAR_FECHAS;

  /*
   * Consulta de listados: deuda, avisos con significados, conceptos, arrendatarios,
   * direccion de estudio y bandera de desocupacion (no rechaza).
   * Origen: orquestacion de la consulta (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CONSULTAR_LISTADOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                       P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_CARGAR_DEUDA_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_AVISOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_SIGNIFICADOS_ESTADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_TIPO_TARIFA_AMPARO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_CONCEPTOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_ARRENDATARIOS_CONSULTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_DIRECCION_ESTUDIO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_DESOCUPACION(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_CONSULTAR_LISTADOS;

  /*
   * RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32
   * Decide la carga de conceptos. Con amparo adicional no se carga nada (RN-110). Con cambio de mora
   * se usa la recarga (RN-NEW-32). En el alta, el amparo basico sin conceptos usa la carga automatica
   * y con conceptos informados la captura manual (RN-NEW-88). La carga de riesgos vigentes se ejecuta
   * una sola vez en el alta (RN-NEW-26, RN-NEW-31). Luego aplica ajustes, recorte y vigencia SIMON.
   * Origen: PR_BUSCAR_RSGOS_VGNTES, KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) y KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
    V_AUTOMATICA BOOLEAN;
  BEGIN
    IF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      P_CTX.ADICIONALES := 'S';
      P_CTX.GENERA      := 'N';
      RETURN;
    END IF;
    P_CTX.ADICIONALES := 'N';
    IF P_CTX.CAMBIO_MORA = 'S' THEN
      P_CTX.GENERA := 'S';
      PRC_RECARGAR_POR_CAMBIO_MORA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    ELSE
      V_AUTOMATICA := (NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO) = C_AMPARO_BASICO
                       AND P_ENTRADA.P_CONCEPTOS.COUNT = 0);
      P_CTX.GENERA := CASE WHEN V_AUTOMATICA THEN 'S' ELSE 'N' END;
      -- una sola ejecucion de la carga de riesgos: la bandera YA_GENERO la protege
      P_CTX.YA_GENERO := 'N';
      PRC_CARGAR_RIESGO_VIGENTE(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      P_CTX.YA_GENERO := 'S';
      IF NOT V_AUTOMATICA THEN
        -- Conceptos digitados: el amparo no lo fija la carga automatica; se fija y valida como en el
        -- amparo adicional (01 por defecto, vigente en AMPROS_PRDCTO) (DA-34, D-14)
        PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA, P_CTX, P_RES);
        RETURN;
      END IF;
      IF P_CTX.HAY_RIESGO_VIGENTE = 'S' THEN
        PRC_RESOLVER_CARGA_VIGENTE(P_ENTRADA, P_CTX, P_RES);
      ELSIF P_CTX.HAY_RIESGO_RECIBOS = 'S' OR P_CTX.FCHA_MRA IS NULL THEN
        PRC_RESOLVER_CARGA_RETIRO(P_ENTRADA, P_CTX, P_RES);
      ELSIF NVL(P_CTX.ESTUDIADA, 'N') <> 'S' THEN
        -- Sin riesgo vigente ni de recibos a la mora: como BUSCA_ESTUDIO, no se busca fecha de retiro ni se
        -- cargan conceptos (se digitan); la solicitud estudiada exige direccion (DA-31, D-11)
        PRC_CARGAR_ESTUDIO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
      END IF;
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_AJUSTAR_PRIMER_MES_FRACCIONADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_AJUSTAR_MORA_A_PERIODO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_PERIODO_CONTABLE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_DECIDIR_RECORTE_PERIODOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_INDIVIDUAL THEN
      PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    IF P_CTX.CONCEPTOS.COUNT = 1 THEN
      P_CTX.IDX_CONCEPTO := P_CTX.CONCEPTOS.FIRST;
      PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA, P_CTX, P_RES);
    END IF;
  END PRC_ORQ_CARGAR_CONCEPTOS_ALTA;

  /*
   * Alta, validacion de cabecera sin escribir: solicitud, poliza, causa,
   * direccion del inmueble, coherencia de fechas y marcas de desempleo.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_CAUSA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_DIRECCION_INMUEBLE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_COHERENCIA_FECHAS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_CABECERA_ALTA;

  /*
   * RN-NEW-20
   * Alta, validacion de fechas antes de escribir. Ejecuta VERIFICAR_SIN_ANTERIOR (doble reporte) con la
   * solicitud y la mora: misma mora, mes anterior y liquidado; si hay doble reporte lo rechaza.
   * En una modificacion solo se verifica si cambio la mora.
   * Origen: WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S' THEN
      PRC_VERIFICAR_MISMA_MORA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      IF P_CTX.SNSTRO_DOBLE = 'S' THEN
        PRC_RECHAZAR_DOBLE_REPORTE(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
    END IF;
    PRC_VALIDAR_FECHA_DESDE_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_FECHAS_ALTA;

  /*
   * Valida y calcula cada concepto del amparo, la edicion directa de conceptos registrados,
   * el desfase y los acumulados. Si el contexto no trae conceptos, copia los de la entrada.
   * Los periodos se validan antes de cualquier calculo que divida por periodos.
   * Origen: WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
    V_IDX   PLS_INTEGER;
    V_VACIO T_CONCEPTO_CTX;
    V_CNC   T_CONCEPTO_CTX;
  BEGIN
    IF P_CTX.CONCEPTOS.COUNT = 0 AND P_ENTRADA.P_CONCEPTOS.COUNT > 0 THEN
      V_IDX := P_ENTRADA.P_CONCEPTOS.FIRST;
      WHILE V_IDX IS NOT NULL LOOP
        V_CNC := V_VACIO;
        V_CNC.CNCPTO_VLOR      := P_ENTRADA.P_CONCEPTOS(V_IDX).CNCPTO_VLOR;
        V_CNC.PRDOS            := P_ENTRADA.P_CONCEPTOS(V_IDX).PRDOS;
        V_CNC.DRV_VLOR_AVSDO   := NVL(P_ENTRADA.P_CONCEPTOS(V_IDX).VLOR_AVSDO, 0);
        V_CNC.DRV_VLOR_CNSTTDO := NVL(P_ENTRADA.P_CONCEPTOS(V_IDX).VLOR_CNSTTDO, 0);
        V_CNC.VSN_FCHA_DSDE    := P_ENTRADA.P_CONCEPTOS(V_IDX).FCHA_DSDE;
        V_CNC.VSN_FCHA_HSTA    := P_ENTRADA.P_CONCEPTOS(V_IDX).FCHA_HSTA;
        P_CTX.CONCEPTOS(P_CTX.CONCEPTOS.COUNT + 1) := V_CNC;
        V_IDX := P_ENTRADA.P_CONCEPTOS.NEXT(V_IDX);
      END LOOP;
    END IF;
    V_IDX := P_CTX.CONCEPTOS.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      P_CTX.IDX_CONCEPTO := V_IDX;
      PRC_VALIDAR_CONCEPTO_PRODUCTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      -- RN-NEW-33 y RN-NEW-34 con el concepto en curso: en las fechas del alta aun no hay conceptos (DA-36, D-18).
      IF NVL(P_CTX.MODO, 'A') = 'A' OR P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_VERIFICAR_MISMA_MORA(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
      PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_CONCEPTO_NO_REGISTRADO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_FECHAS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_PERIODOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_VALIDAR_RECUPERACION_MENSUAL_BASE(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      -- Los totales y la edicion de un concepto registrado leen EXISTE y CAMBIO_AVSDO, que marca PRC_PREPARAR_DATOS_CONCEPTO
      -- (solo lectura de VLRES_SNSTROS; sin siniestro no hace nada). Antes de los totales marca EXISTE; despues recalcula
      -- CAMBIO_AVSDO con el total ya calculado (DA-46, D-43).
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_CALCULAR_TOTALES_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      IF NVL(P_CTX.MODO, 'A') = 'M' THEN
        PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
      V_IDX := P_CTX.CONCEPTOS.NEXT(V_IDX);
    END LOOP;
    PRC_CALCULAR_ACUMULADOS_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_MARCAR_AVISO_AUMENTO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF NVL(P_CTX.MODO, 'A') <> 'D' THEN
      IF NVL(P_ENTRADA.P_VLOR_DSFSE, 0) <> 0 OR NVL(P_ENTRADA.P_DIAS_DSFSE, 0) <> 0 THEN
        PRC_VALIDAR_DESFASE_MANUAL(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
      IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) <> 0 THEN
        PRC_CALCULAR_ACUMULADOS_DESFASE(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
    END IF;
    PRC_VALIDAR_VALORES_AVISO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_CONCEPTOS;

  /*
   * Modificacion de un aviso: valida la cabecera, carga el aviso, impide cambiar poliza y ramo,
   * detecta cambio de mora, valida fechas y valida conceptos. Con cambio de mora no valida los conceptos:
   * el orquestador de registro recarga los conceptos y los valida despues.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_MODIFICACION(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                         P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    -- RN-146 con el aviso ya cargado: la coherencia de fechas de la cabecera corre antes y no lo ve (DA-36, D-16).
    IF P_CTX.SNA_FCHA_AVSO IS NOT NULL AND P_ENTRADA.P_FCHA_AVISO IS NOT NULL
       AND TRUNC(P_CTX.SNA_FCHA_AVSO) <> TRUNC(P_ENTRADA.P_FCHA_AVISO) THEN
      PRC_SET_ERROR(C_ERR_FECHA_AVISO_DIFERENTE,
                    'La fecha de aviso siniestro es diferente a la fecha de aviso', 'RN-146', P_RES);
      RETURN;
    END IF;
    -- Amparo cuyos conceptos se editan; sin amparo en la entrada, el basico (DA-36, D-20).
    P_CTX.AMS_CDGO_AMPRO := NVL(P_ENTRADA.P_CDGO_AMPRO, C_AMPARO_BASICO);
    -- RN-NEW-52: la poliza, la clase y el ramo del aviso no se actualizan (en la forma son Update Allowed = No);
    -- el UPDATE del aviso no los incluye, asi que no hay nada que rechazar (DA-37, D-17).
    P_CTX.GENERA := 'N';
    IF P_CTX.ANT_FCHA_MRA IS NOT NULL AND TRUNC(P_ENTRADA.P_FCHA_MRA) <> TRUNC(P_CTX.ANT_FCHA_MRA) THEN
      -- RN-NEW-38: la mora de la deuda es la llave del aviso (SNA_DVA_FK, no diferible) y en la forma
      -- SNA_FCHA_SNSTRO no es actualizable: un siniestro registrado no cambia de mora (DA-37, D-19).
      PRC_SET_ERROR(C_ERR_CAMPOS_NO_MODIFICABLES,
                    'La fecha de mora de un siniestro registrado no se puede cambiar. Anule el siniestro y registrelo con la nueva fecha de mora',
                    'RN-NEW-38', P_RES);
      RETURN;
    END IF;
    PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.CAMBIO_MORA <> 'S' THEN
      PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    END IF;
  END PRC_ORQ_VALIDAR_MODIFICACION;

  /*
   * Amparo adicional 04 o 05: requisitos del aviso y la deuda, validacion del amparo y de sus
   * conceptos manuales. No carga conceptos automaticos y no toca mora ni deuda.
   * Los datos de poliza y aviso salen del aviso existente.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                             P_RES IN OUT T_RESULTADO) IS
  BEGIN
    P_CTX.ADICIONALES := 'S';
    P_CTX.GENERA      := 'N';
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_AMPARO_ENTRADA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_AMPARO_ADICIONAL;

  /*
   * RN-105-A, RN-105-B
   * Persiste la cabecera: consecutivo, deuda, aviso y amparo. Con amparo adicional (MODO D) solo
   * inserta el amparo, porque el aviso y la deuda ya existen. Despues de insertar el amparo, si hay
   * desfase activado, registra la recuperacion (RN-105-A). Cualquier error al insertar el amparo
   * incluida la recuperacion devuelve error generico y el llamador deshace la transaccion; el
   * detalle de SQLERRM solo se registra internamente (RN-105-B). No hace COMMIT ni ROLLBACK.
   * Origen: POST-INSERT (AMS)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_CABECERA_ALTA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
    V_ES_ALTA   BOOLEAN := (NVL(P_CTX.MODO, 'A') <> 'D');
    V_EN_AMPARO BOOLEAN := FALSE;
  BEGIN
    IF V_ES_ALTA THEN
      PRC_ASIGNAR_CONSECUTIVO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_PREPARAR_DATOS_AVISO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_PREPARAR_AUDITORIA_AVISO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_PREPARAR_DATOS_DEUDA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_PREPARAR_DATOS_AMPARO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF V_ES_ALTA THEN
      PRC_ELIMINAR_DEUDA_HUERFANA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_INSERTAR_DEUDA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_INSERTAR_AVISO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    V_EN_AMPARO := TRUE;
    PRC_INSERTAR_AMPARO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.DESFASE_ACTIVO = 'S' THEN
      PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA, P_CTX, P_RES);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, P_RES);
      IF V_EN_AMPARO AND P_RES.REGLA IS NULL THEN
        P_RES.REGLA := 'RN-105-B';
      END IF;
  END PRC_ORQ_PERSISTIR_CABECERA_ALTA;

  /*
   * Persiste cada concepto: inserta o actualiza el valor, los aumentos, la recuperacion mensual y
   * la liquidacion de los conceptos 01 y 02 (con el avisado previo). Despues actualiza el amparo y,
   * en el alta, registra el siniestro nuevo.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_CONCEPTOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                        P_RES IN OUT T_RESULTADO) IS
    V_IDX         PLS_INTEGER;
    V_LIQUIDABLE  BOOLEAN;
    V_CON_AUMENTO BOOLEAN;
  BEGIN
    V_IDX := P_CTX.CONCEPTOS.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      P_CTX.IDX_CONCEPTO := V_IDX;
      V_LIQUIDABLE  := P_CTX.CONCEPTOS(V_IDX).CNCPTO_VLOR IN (C_CONCEPTO_CANON, C_CONCEPTO_CUOTA);
      V_CON_AUMENTO := (NVL(P_CTX.CONCEPTOS(V_IDX).VLOR1, 0) <> 0
                        AND NVL(P_CTX.CONCEPTOS(V_IDX).VLOR2, 0) <> 0
                        AND P_CTX.CONCEPTOS(V_IDX).VLOR1 <> P_CTX.CONCEPTOS(V_IDX).VLOR2);
      PRC_PREPARAR_DATOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      IF P_CTX.CONCEPTOS(V_IDX).EXISTE = 'S' THEN
        PRC_ACTUALIZAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
        IF V_LIQUIDABLE AND P_CTX.CONCEPTOS(V_IDX).CAMBIO_AVSDO = 'S' THEN
          IF P_CTX.AVISO_AUMENTO = 'S' THEN
            PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO(P_ENTRADA, P_CTX, P_RES);
            IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
          END IF;
          PRC_ACTUALIZAR_RECUPERACION_RM(P_ENTRADA, P_CTX, P_RES);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
          PRC_INVOCAR_LIQUIDACION_CAMBIO(P_ENTRADA, P_CTX, P_RES);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
        END IF;
      ELSE
        PRC_INSERTAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
        IF V_LIQUIDABLE THEN
          IF V_CON_AUMENTO THEN
            PRC_INSERTAR_AUMENTOS_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
            IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
          END IF;
          PRC_UPSERT_RECUPERACION_MENSUAL(P_ENTRADA, P_CTX, P_RES);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
          PRC_INVOCAR_LIQUIDACION_ALTA(P_ENTRADA, P_CTX, P_RES);
          IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
        END IF;
      END IF;
      V_IDX := P_CTX.CONCEPTOS.NEXT(V_IDX);
    END LOOP;
    PRC_ACTUALIZAR_AMPARO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF NVL(P_CTX.MODO, 'A') = 'A' THEN
      PRC_REGISTRAR_SINIESTRO_NUEVO(P_ENTRADA, P_CTX, P_RES);
    END IF;
  END PRC_ORQ_PERSISTIR_CONCEPTOS;

  /*
   * RN-NEW-86
   * Si el valor de desfase de la deuda es distinto de 0 ejecuta CALCULAR_DESFASE: calcula los conceptos
   * RE01 y RE02, los guarda, los refleja en la deuda y persiste el desfase.
   * Origen: POST-INSERT (VSN)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_DESFASE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                      P_RES IN OUT T_RESULTADO) IS
  BEGIN
    IF NVL(P_CTX.DVA_VLOR_DSFSE, 0) = 0 THEN
      RETURN;
    END IF;
    -- La forma valida el valor de desfase (RN-078-B, RE01 = valor digitado) antes del POST-INSERT del concepto, donde
    -- CALCULAR_DESFASE (RN-079-B) deja el valor final: RE01 = dias/30 x canon cuando hay valores vigentes. Si no los hay
    -- (retirada), RE01 conserva el valor del desfase (DA-40, D-24).
    PRC_UPSERT_RE01_DESDE_DESFASE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_CONCEPTOS_DESFASE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_UPSERT_RECUPERACION_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_REFLEJAR_RECUPERACION_EN_DEUDA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ACTUALIZAR_DESFASE_DEUDA(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_PERSISTIR_DESFASE;

  /*
   * GUARDAR_ARRENDATARIOS: resuelve la solicitud de arrendatarios, carga las fuentes por prioridad
   * (con respaldo si no hay), verifica restringidos, guarda la direccion de riesgo, asocia los
   * arrendatarios a la deuda y pide el archivo de la solicitud.
   * Origen: GUARDAR_ARRENDATARIOS
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_PERSISTIR_ARRENDATARIOS(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                            P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_ARRENDATARIOS_FUENTES(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.ARRENDATARIOS.COUNT = 0 THEN
      PRC_CARGAR_ARRENDATARIOS_FALLBACK(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ASOCIAR_ARRENDATARIOS_DEUDA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_SOLICITAR_ARCHIVO_SOLICITUD(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_PERSISTIR_ARRENDATARIOS;

  /*
   * Cierre de la deuda: VALIDAR_CUOTA en liquidacion, ajuste de canon y cuota, reconstruccion y
   * verificacion de la deuda, y valores faltantes. VALIDA_CNCPTO_SIN no se implementa (DA-06).
   * Origen: VALIDAR_CUOTA y generacion de la deuda de valores
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_CERRAR_DEUDA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                 P_RES IN OUT T_RESULTADO) IS
    V_HAY_AJUSTE BOOLEAN;
  BEGIN
    PRC_INVOCAR_VALIDAR_CUOTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_AJUSTE_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    V_HAY_AJUSTE := (P_CTX.HAY_AJUSTE_CANON = 'S' OR P_CTX.HAY_AJUSTE_CUOTA = 'S');
    IF V_HAY_AJUSTE THEN
      PRC_INSERTAR_AJUSTE_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_RECONSTRUIR_DEUDA_VALORES(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF V_HAY_AJUSTE THEN
      PRC_AJUSTAR_DEUDA_CANON_CUOTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_INSERTAR_VALORES_DEUDA_FALTANTES(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_DEUDA_GENERADA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VERIFICAR_AVISO_CREADO(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_CERRAR_DEUDA;

  /*
   * Integraciones finales: responsable de cobro, objecion por limite y, al final, la reserva
   * (la rutina de reserva hace ROLLBACK propio, por eso va de ultima). La reserva solo se
   * calcula y se ingresa para la poliza que la genera.
   * Origen: integraciones posteriores al registro del siniestro
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_INTEGRACIONES_FINALES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                          P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_COPIAR_RESPONSABLE_COBRO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CALCULAR_VENCIMIENTO_LIMITE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_OBJETAR_POR_LIMITE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_CTX.TIPO_POLIZA = C_TPO_POLIZA_RESERVA THEN
      PRC_CALCULAR_RESERVA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_INGRESAR_RESERVA(P_ENTRADA, P_CTX, P_RES);
    END IF;
  END PRC_ORQ_INTEGRACIONES_FINALES;

  /*
   * Despacha alta, modificacion o amparo adicional. Toda la validacion va primero y despues la
   * persistencia. No hace COMMIT ni ROLLBACK: lo decide la operacion publica.
   * Modo A (sin numero de siniestro), D (con siniestro y amparo adicional) y M (con siniestro, amparo basico).
   * Al modificar con cambio de mora recarga los conceptos y los valida. Deja la salida en el contexto.
   * Origen: orquestacion del registro (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_REGISTRAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                              P_RES IN OUT T_RESULTADO) IS
    V_MODO VARCHAR2(1);
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_VALIDAR_ENTRADA_REGISTRO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    IF P_ENTRADA.P_NMRO_SNSTRO IS NULL THEN
      V_MODO := 'A';
    ELSIF FUN_ES_AMPARO_ADICIONAL(P_ENTRADA.P_CDGO_AMPRO) THEN
      V_MODO := 'D';
    ELSE
      V_MODO := 'M';
    END IF;
    P_CTX.MODO := V_MODO;
    -- Validacion completa, sin escribir
    IF V_MODO = 'A' THEN
      PRC_ORQ_VALIDAR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_ORQ_VALIDAR_FECHAS_ALTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    ELSIF V_MODO = 'M' THEN
      PRC_ORQ_VALIDAR_MODIFICACION(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) = C_OK AND P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) = C_OK THEN
          PRC_ORQ_VALIDAR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
        END IF;
      END IF;
    ELSE
      PRC_ORQ_VALIDAR_AMPARO_ADICIONAL(P_ENTRADA, P_CTX, P_RES);
    END IF;
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    -- Persistencia, solo si toda la validacion fue OK
    IF V_MODO = 'M' THEN
      PRC_ACTUALIZAR_AVISO(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      IF P_CTX.CAMBIO_MORA = 'S' THEN
        PRC_ACTUALIZAR_DEUDA_MORA(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
    ELSE
      PRC_ORQ_PERSISTIR_CABECERA_ALTA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    PRC_ORQ_PERSISTIR_CONCEPTOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    -- El amparo adicional no toca desfase, arrendatarios, deuda ni integraciones finales
    IF V_MODO <> 'D' THEN
      PRC_ORQ_PERSISTIR_DESFASE(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      IF V_MODO = 'A' THEN
        PRC_ORQ_PERSISTIR_ARRENDATARIOS(P_ENTRADA, P_CTX, P_RES);
        IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      END IF;
      PRC_ORQ_CERRAR_DEUDA(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
      PRC_ORQ_INTEGRACIONES_FINALES(P_ENTRADA, P_CTX, P_RES);
      IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    END IF;
    P_CTX.SALIDA.NMRO_SNSTRO  := P_CTX.SNA_NMRO_SNSTRO;
    P_CTX.SALIDA.RAM_CDGO     := P_CTX.SNA_RAM_CDGO;
    P_CTX.SALIDA.FCHA_MRA     := P_CTX.FCHA_MRA;
    P_CTX.SALIDA.ADVERTENCIAS := P_CTX.ADVERTENCIAS;
  END PRC_ORQ_REGISTRAR;

  /*
   * RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61
   * Valida y propaga la anulacion logica: aviso en estado 06 y pago 02, deuda anulada, cobranza y
   * liquidaciones. No consulta permisos (RN-048, decision D-05): la autorizacion queda a cargo de la
   * capa que invoca la API. No se exponen borrado de aviso, amparo ni deuda: las guardas de borrado
   * (RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61) se cumplen por construccion.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_ANULAR(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                           P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_VALIDAR_ENTRADA_ANULACION(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_PAGOS_ANULACION(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ANULAR_AVISO_Y_DEUDA(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_ANULAR;

  /*
   * Borrar concepto: valida la entrada y el borrado, verifica que queden conceptos, borra la deuda
   * del concepto y ajusta totales, borra la fila de VLRES_SNSTROS y despues invoca a liquidacion (DA-19).
   * Origen: orquestacion del borrado de concepto (sin origen propio en la forma)
   * @param P_ENTRADA entrada de la operacion
   * @param P_CTX     contexto de la operacion
   * @param P_RES     resultado que se actualiza
   */
  PROCEDURE PRC_ORQ_BORRAR_CONCEPTO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO,
                                    P_RES IN OUT T_RESULTADO) IS
  BEGIN
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, P_CTX);
    PRC_VALIDAR_ENTRADA_BORRADO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_CARGAR_AVISO_EXISTENTE(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_BORRADO_CONCEPTO(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_VALIDAR_CONCEPTOS_MINIMOS(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_ELIMINAR_CONCEPTO_VALOR(P_ENTRADA, P_CTX, P_RES);
    IF NVL(P_RES.CODIGO, C_OK) <> C_OK THEN RETURN; END IF;
    PRC_INVOCAR_BORRADO_LIQUIDACION(P_ENTRADA, P_CTX, P_RES);
  END PRC_ORQ_BORRAR_CONCEPTO;

  /*
   * Copia a la salida de la consulta los datos calculados en el contexto: titular, poliza, fechas,
   * periodos, banderas, el riesgo (vigente V o de recibos R) y los conceptos sugeridos (origen S),
   * que se agregan despues de los conceptos existentes (origen E). Corrige D-2 de las pruebas por regla.
   * Origen: operacion publica de consulta (sin origen directo en la forma)
   * @param P_CTX contexto de la operacion; recibe CONSULTA completa
   */
  PROCEDURE PRC_ARMAR_SALIDA_CONSULTA(P_CTX IN OUT T_CONTEXTO) IS
    V_RIESGO   T_RIESGO_CONSULTA;
    V_CONCEPTO T_CONCEPTO_CONSULTA;
    V_VACIO    T_CONCEPTO_CONSULTA;
    V_INDICE   PLS_INTEGER;
  BEGIN
    P_CTX.CONSULTA.PRS_TPO_IDNTFCCION  := P_CTX.PRS_TPO_IDNTFCCION;
    P_CTX.CONSULTA.PRS_NMRO_IDNTFCCION := P_CTX.PRS_NMRO_IDNTFCCION;
    P_CTX.CONSULTA.PRS_NMBRE           := P_CTX.PRS_NMBRE;
    P_CTX.CONSULTA.NMRO_PLZA           := P_CTX.NMRO_PLZA;
    P_CTX.CONSULTA.CLSE_PLZA           := P_CTX.CLSE_PLZA;
    P_CTX.CONSULTA.RAM_CDGO            := P_CTX.RAM_CDGO;
    P_CTX.CONSULTA.POLIZA_SIMON        := P_CTX.POLIZA_SIMON;
    P_CTX.CONSULTA.TIPO_POLIZA         := P_CTX.TIPO_POLIZA;
    P_CTX.CONSULTA.MARCA_POLIZA        := P_CTX.MARCA_POLIZA;
    P_CTX.CONSULTA.PRDO_CARENCIA       := P_CTX.PRDO_CARENCIA;
    P_CTX.CONSULTA.FCHA_AVISO          := P_CTX.FCHA_AVISO;
    P_CTX.CONSULTA.FCHA_MRA            := P_CTX.FCHA_MRA;
    P_CTX.CONSULTA.FCHA_DSDE_COBRO     := P_CTX.FCHA_DSDE_COBRO;
    P_CTX.CONSULTA.FCHA_HSTA_COBRO     := P_CTX.FCHA_HSTA_COBRO;
    P_CTX.CONSULTA.FCHA_PGO            := P_CTX.FCHA_PGO;
    P_CTX.CONSULTA.PRDO_PGO            := P_CTX.PRDO_PGO;
    P_CTX.CONSULTA.PERIODOS            := P_CTX.PERIODOS;
    P_CTX.CONSULTA.FCHA_DSCPCION       := P_CTX.FCHA_DSCPCION;
    P_CTX.CONSULTA.PUEDE_DESOCUPAR     := P_CTX.PUEDE_DESOCUPAR;
    P_CTX.CONSULTA.REQUIERE_DIRECCION  := P_CTX.REQUIERE_DIRECCION;
    P_CTX.CONSULTA.RIESGOS.DELETE;
    IF P_CTX.HAY_RIESGO_VIGENTE = 'S' OR P_CTX.HAY_RIESGO_RECIBOS = 'S' THEN
      V_RIESGO.NMRO_PLZA          := P_CTX.NMRO_PLZA;
      V_RIESGO.CLSE_PLZA          := P_CTX.CLSE_PLZA;
      V_RIESGO.RAM_CDGO           := P_CTX.RAM_CDGO;
      V_RIESGO.CDGO_AMPRO         := C_AMPARO_BASICO;
      V_RIESGO.VLOR_ASGRDO_FLTNTE := P_CTX.VLOR_ASGRDO_FLTNTE;
      IF P_CTX.HAY_RIESGO_VIGENTE = 'S' THEN
        V_RIESGO.FCHA_DSDE_ACTUAL := P_CTX.RV_FCHA_DSDE;
        V_RIESGO.FCHA_HSTA_ACTUAL := P_CTX.RV_FCHA_HSTA;
        V_RIESGO.ORIGEN           := 'V';
      ELSE
        V_RIESGO.FCHA_DSDE_ACTUAL := P_CTX.RR_FCHA_DSDE_ACTUAL;
        V_RIESGO.FCHA_HSTA_ACTUAL := P_CTX.RR_FCHA_HSTA_ACTUAL;
        V_RIESGO.ORIGEN           := 'R';
      END IF;
      P_CTX.CONSULTA.RIESGOS(1) := V_RIESGO;
    END IF;
    V_INDICE := P_CTX.CONCEPTOS.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := V_VACIO;
      V_CONCEPTO.CNCPTO_VLOR          := P_CTX.CONCEPTOS(V_INDICE).CNCPTO_VLOR;
      V_CONCEPTO.DSCRPCION            := P_CTX.CONCEPTOS(V_INDICE).DSCRPCION;
      V_CONCEPTO.TPO_VLOR             := P_CTX.CONCEPTOS(V_INDICE).TPO_VLOR;
      V_CONCEPTO.CDGO_AMPRO           := C_AMPARO_BASICO;
      V_CONCEPTO.PRDOS                := P_CTX.CONCEPTOS(V_INDICE).PRDOS;
      V_CONCEPTO.VLOR_AVSDO           := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO         := P_CTX.CONCEPTOS(V_INDICE).VSN_VLOR_CNSTTDO;
      V_CONCEPTO.VLOR_AVSDO_MENSUAL   := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_AVSDO;
      V_CONCEPTO.VLOR_CNSTTDO_MENSUAL := P_CTX.CONCEPTOS(V_INDICE).DRV_VLOR_CNSTTDO;
      V_CONCEPTO.ASGRDO               := P_CTX.CONCEPTOS(V_INDICE).DRV_ASGRDO;
      V_CONCEPTO.FCHA_DSDE1           := P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE1;
      V_CONCEPTO.FCHA_HSTA1           := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA1;
      V_CONCEPTO.DIAS1                := P_CTX.CONCEPTOS(V_INDICE).DIAS1;
      V_CONCEPTO.VLOR1                := P_CTX.CONCEPTOS(V_INDICE).VLOR1;
      V_CONCEPTO.FCHA_DSDE2           := P_CTX.CONCEPTOS(V_INDICE).FCHA_DSDE2;
      V_CONCEPTO.FCHA_HSTA2           := P_CTX.CONCEPTOS(V_INDICE).FCHA_HSTA2;
      V_CONCEPTO.DIAS2                := P_CTX.CONCEPTOS(V_INDICE).DIAS2;
      V_CONCEPTO.VLOR2                := P_CTX.CONCEPTOS(V_INDICE).VLOR2;
      V_CONCEPTO.ORIGEN               := 'S';
      P_CTX.CONSULTA.CONCEPTOS(P_CTX.CONSULTA.CONCEPTOS.COUNT + 1) := V_CONCEPTO;
      V_INDICE := P_CTX.CONCEPTOS.NEXT(V_INDICE);
    END LOOP;
  END PRC_ARMAR_SALIDA_CONSULTA;
