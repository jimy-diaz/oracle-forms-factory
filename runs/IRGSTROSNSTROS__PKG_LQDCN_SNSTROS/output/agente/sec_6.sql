  /* ======================================================================
     SECCION 6: orquestacion por operacion
     ====================================================================== */

  /* Orquesta la carga comun: valida la entrada, lee el aviso y el tipo de concepto.
     Se detiene en el primer error. Sin concepto en la entrada (validar cuota) no lee el tipo.
     Reglas: ninguna (orquestacion).
     Origen: convencion del equipo (organizacion del cuerpo).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_CARGAR_BASE(P_CTX IN OUT T_CONTEXTO,
                                P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_VALIDAR_ENTRADA(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_AVISO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IS NOT NULL THEN
      PRC_CARGAR_TIPO_CONCEPTO(P_CTX, P_RES);
    END IF;
  END PRC_ORQ_CARGAR_BASE;

  /* Orquesta la carga de datos de la liquidacion: valores previos, fecha de pago y periodo,
     fecha de desocupacion, datos de poliza y tarifa. No escribe.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION (carga de datos).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_DESOCUPACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_DATOS_POLIZA(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_TARIFA(P_CTX, P_RES);
  END PRC_ORQ_PREPARAR_LIQUIDACION;

  /* Modo generar: calcula y valida sin escribir. Orden: periodo 2 por retiro, unificar periodos,
     ajuste de fraccionado, valor base, tarifa, dias, ajuste bisiesto y limites.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION (calculo y validacion).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del calculo (OUT) */
  PROCEDURE PRC_ORQ_CALCULAR_GENERAR(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_RESOLVER_RETIRO_PERIODO2(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_UNIFICAR_PERIODOS(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_AJUSTAR_FRACCIONADO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_APLICAR_TARIFA_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_DIAS_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_AJUSTAR_BISIESTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX, P_RES);
  END PRC_ORQ_CALCULAR_GENERAR;

  /* Modo cambiar: calcula y valida sin escribir. Orden: fechas del primer mes, forzar periodo 1
     al total avisado, unificar periodos, valor base, tarifa, dias, limites (sin rechazo) y, con
     valor neto positivo, fecha desde de cada periodo contra la mora.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIA_LIQUIDACION (calculo y validacion).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del calculo (OUT) */
  PROCEDURE PRC_ORQ_CALCULAR_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_CALCULAR_FECHAS_PRIMER_MES(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_FORZAR_PERIODO_CAMBIO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_UNIFICAR_PERIODOS(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_VALOR_BASE_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_APLICAR_TARIFA_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_DIAS_PERIODO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_VALIDAR_LIMITES_LIQUIDACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    IF NVL(P_CTX.MENOR_VLOR1, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE1 IS NOT NULL THEN
      PRC_VALIDAR_FECHA_DESDE_MORA(P_CTX.ENTRADA.P_FCHA_DSDE1, P_CTX.ENTRADA.P_FCHA_MRA, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;
    END IF;

    IF NVL(P_CTX.MENOR_VLOR2, 0) > 0 AND P_CTX.ENTRADA.P_FCHA_DSDE2 IS NOT NULL THEN
      PRC_VALIDAR_FECHA_DESDE_MORA(P_CTX.ENTRADA.P_FCHA_DSDE2, P_CTX.ENTRADA.P_FCHA_MRA, P_RES);
    END IF;
  END PRC_ORQ_CALCULAR_CAMBIO;

  /* Persistencia de la liquidacion, solo si todo lo anterior fue OK. En modo cambiar borra
     primero valores pendientes, detalle y cabecera; en ambos modos inserta los periodos.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION (persistencia).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la persistencia (OUT) */
  PROCEDURE PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF P_CTX.MODO = C_MODO_CAMBIAR THEN
      PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;

      PRC_BORRAR_DETALLE_CABECERA_CAMBIO(P_CTX, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;
    END IF;

    PRC_INSERTAR_LIQUIDACION(P_CTX, P_RES);
  END PRC_ORQ_PERSISTIR_LIQUIDACION;

  /* Con el contexto base cargado ejecuta la generacion: preparar datos, calcular y validar,
     persistir. Fija el modo del contexto en generar.
     Reglas: ninguna (orquestacion).
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la generacion (OUT) */
  PROCEDURE PRC_ORQ_LIQUIDAR_GENERAR(P_CTX IN OUT T_CONTEXTO,
                                     P_RES OUT T_RESULTADO) IS
  BEGIN
    P_CTX.MODO := C_MODO_GENERAR;

    PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_CALCULAR_GENERAR(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX, P_RES);
  END PRC_ORQ_LIQUIDAR_GENERAR;

  /* Con el contexto base cargado ejecuta el cambio de liquidacion: preparar datos, calcular y
     validar, persistir (borrar y reinsertar). Fija el modo del contexto en cambiar.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del cambio (OUT) */
  PROCEDURE PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    P_CTX.MODO := C_MODO_CAMBIAR;

    PRC_ORQ_PREPARAR_LIQUIDACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_CALCULAR_CAMBIO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_PERSISTIR_LIQUIDACION(P_CTX, P_RES);
  END PRC_ORQ_LIQUIDAR_CAMBIO;

  /* Operacion 1. Carga base y, solo si el concepto es 01 o 02, genera la liquidacion con la rama
     de PR_ENVIA_LIQUIDACION; en el alta no se evalua SNA_DSCRPCION_ESTDO. Con otro concepto
     termina OK sin hacer nada.
     Reglas: RN-NEW-19
     Origen: POST-INSERT (VSN), PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_GENERAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA) THEN
      PRC_ORQ_LIQUIDAR_GENERAR(P_CTX, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;
    END IF;

    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
  END PRC_ORQ_GENERAR_LIQUIDACION;

  /* Operacion 2. Carga base y, solo si el concepto es 01 o 02 y el avisado difiere del previo,
     cambia la liquidacion: con aviso A usa la rama de PR_CAMBIA_LIQUIDACION; con otro estado
     genera con la rama de PR_ENVIA_LIQUIDACION (D-36). En otro caso termina OK sin hacer nada.
     Reglas: RN-NEW-18
     Origen: POST-UPDATE (VSN), PR_CAMBIA_LIQUIDACION, PR_ENVIA_LIQUIDACION.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_CAMBIAR_LIQUIDACION(P_CTX IN OUT T_CONTEXTO,
                                        P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    IF P_CTX.ENTRADA.P_CNCPTO_VLOR IN (C_CNF_CNCPTO_CANON, C_CNF_CNCPTO_CUOTA)
       AND NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) <> NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0) THEN
      IF P_CTX.AVS_DSCRPCION_ESTDO = C_AVISO_CON_AUMENTO THEN
        PRC_ORQ_LIQUIDAR_CAMBIO(P_CTX, P_RES);
      ELSE
        PRC_ORQ_LIQUIDAR_GENERAR(P_CTX, P_RES);
      END IF;
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;
    END IF;

    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
  END PRC_ORQ_CAMBIAR_LIQUIDACION;

  /* Operacion 3. Carga base y la fecha de pago (para el periodo) y borra en este orden: aumentos
     del concepto, valores de liquidacion pendientes, detalle y cabecera, concepto base de
     recuperacion. No lee la fila del concepto en VLRES_SNSTROS (DA-19). La condicion
     FU_BORRA_CONCEPTO_DEUDA = TRUE la evalua registro antes de invocar (DA-24).
     Reglas: RN-229-A
     Origen: KEY-DELREC (VSN), POST-DELETE (VSN), FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_BORRAR_CONCEPTO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_BORRAR_AUMENTOS_CONCEPTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_BORRAR_VALORES_LIQ_PENDIENTES(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_BORRAR_DETALLE_CABECERA_CONCEPTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_BORRAR_VALOR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
  END PRC_ORQ_BORRAR_CONCEPTO;

  /* Operacion 4. Carga base (sin concepto) y asegura el aumento 02 de cada 01. Registro la invoca
     antes de FU_ACTUALIZA_DEUDA y solo si VALIDAR_DVA devuelve N. VALIDA_CNCPTO_SIN no se
     invoca (DA-06).
     Reglas: RN-NEW-14
     Origen: KEY-COMMIT, VALIDAR_CUOTA.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_CUOTA(P_CTX IN OUT T_CONTEXTO,
                                  P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ASEGURAR_AUMENTO_CUOTA(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_CUOTA;

  /* Operacion 6 (solo lectura). Carga base y valores del concepto registrado y ejecuta el
     rechazo de la edicion directa. No escribe.
     Reglas: ninguna (orquestacion; RN-094 y RN-NEW-06 viven en PRC_RECHAZAR_EDICION_CONCEPTO).
     Origen: validacion de edicion de concepto de la forma de registro.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES rechazo de la edicion o OK (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_EDICION(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_RECHAZAR_EDICION_CONCEPTO(P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_EDICION;

  /* Orquesta la carga de los datos que necesita el aumento: datos de poliza, tipo de amparo,
     destino del inmueble y division de la direccion.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO (datos de PRC_VALIDA_MANUAL).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la carga (OUT) */
  PROCEDURE PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_CARGAR_DATOS_POLIZA(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_TIPO_AMPARO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_DESTINO_DIVISION(P_CTX, P_RES);
  END PRC_ORQ_CARGAR_DATOS_AUMENTO;

  /* Solo con aviso A y sin mensaje de PRC_NOVEDADES: consulta la fecha de pago y corrige las
     liquidaciones por aumento. Un mensaje no nulo no corrige: la novedad ya fue rechazada.
     Reglas: RN-210-B
     Origen: PR_CAMBIO_SEGURO, PR_CORREGIR_LIQ_AUMENTOS.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la correccion (OUT) */
  PROCEDURE PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                         P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF P_CTX.MENSAJE_NOVEDAD IS NOT NULL
       OR NVL(P_CTX.AVS_DSCRPCION_ESTDO, C_NO) <> C_AVISO_CON_AUMENTO THEN
      RETURN;
    END IF;

    PRC_CARGAR_FECHA_PAGO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CORREGIR_LIQUIDACIONES(P_CTX, P_RES);
  END PRC_ORQ_CORREGIR_LIQ_AUMENTO;

  /* Cambio de seguro por aumento. Valida todo lo posible antes de escribir: avisado no cero,
     fecha y novedad, periodo, datos del aumento, PRC_VALIDA_MANUAL y rechazo. Luego registra la
     novedad, audita el limite si el rechazo es no bloqueante y ENTRO = 0, y corrige
     liquidaciones cuando no hubo rechazo. No invoca PRC_RECHAZAR_EDICION_CONCEPTO (DA-19).
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado del aumento (OUT) */
  PROCEDURE PRC_ORQ_APLICAR_AUMENTO(P_CTX IN OUT T_CONTEXTO,
                                    P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    PRC_VALIDAR_AVISADO_NO_CERO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_PREPARAR_NOVEDAD_AUMENTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CONSULTAR_PERIODO_SEGURO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_CARGAR_DATOS_AUMENTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_VALIDAR_AUMENTO_OPERACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_EVALUAR_RECHAZO_AUMENTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_REGISTRAR_NOVEDAD_AUMENTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    IF NVL(P_CTX.RCH_NO_BLOQUEANTE, FALSE) AND NVL(P_CTX.ENTRO, 0) = 0 THEN
      PRC_AUDITAR_LIMITE_NOVEDAD(P_CTX, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        RETURN;
      END IF;
    END IF;

    IF P_CTX.RCH_CDGO IS NULL THEN
      PRC_ORQ_CORREGIR_LIQ_AUMENTO(P_CTX, P_RES);
    END IF;
  END PRC_ORQ_APLICAR_AUMENTO;

  /* Fase sin escritura propia de la operacion 5: carga base, valores previos y asegurado vigente;
     valida recuperacion en cero; evalua precondiciones, avisado contra asegurado y calcula los
     totales del avisado.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO (validaciones previas).
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la validacion (OUT) */
  PROCEDURE PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                          P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_ORQ_CARGAR_BASE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_VALORES_PREVIOS(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CARGAR_ASEGURADO_VIGENTE(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_VALIDAR_RECUPERACION_CERO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_EVALUAR_PRECONDICIONES_CAMBIO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_EVALUAR_AVISADO_VS_ASEGURADO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_TOTALES_AVISADO(P_CTX, P_RES);
  END PRC_ORQ_VALIDAR_CAMBIO_SEGURO;

  /* Fase de persistencia de la operacion 5: ejecuta el aumento al seguro si hace falta, aplica
     la igualacion solo si termino sin error (DA-05), calcula los valores finales y los guarda
     junto con los acumulados.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO y persistencia de valores de la forma.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la persistencia (OUT) */
  PROCEDURE PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                            P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF NVL(P_CTX.EJECUTA_CAMBIO_SEGURO, FALSE) THEN
      PRC_ORQ_APLICAR_AUMENTO(P_CTX, P_RES);
      IF FUN_ES_ERROR(P_RES.CODIGO) THEN
        P_CTX.CAMBIO_SEGURO_FALLIDO := TRUE;
        RETURN;
      END IF;
    END IF;

    PRC_APLICAR_IGUALACION(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CALCULAR_VALORES_PERSISTIR(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ACTUALIZAR_VALORES_CONCEPTO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ACTUALIZAR_ACUMULADOS(P_CTX, P_RES);
  END PRC_ORQ_PERSISTIR_CAMBIO_SEGURO;

  /* Operacion 5. Si las precondiciones (P_GENERA = N y avisado distinto del previo) no se cumplen
     termina OK sin hacer nada. En otro caso ejecuta la fase de validacion y despues la de
     persistencia.
     Reglas: ninguna (orquestacion).
     Origen: PR_CAMBIO_SEGURO, PR_CORREGIR_LIQ_AUMENTOS.
     @param P_CTX contexto de la operacion (IN OUT)
     @param P_RES resultado de la operacion (OUT) */
  PROCEDURE PRC_ORQ_CAMBIAR_SEGURO(P_CTX IN OUT T_CONTEXTO,
                                   P_RES OUT T_RESULTADO) IS
  BEGIN
    PRC_SET_OK(P_RES);

    IF NVL(P_CTX.ENTRADA.P_GENERA, C_NO) <> C_NO
       OR NVL(P_CTX.ENTRADA.P_VLOR_AVSDO, 0) = NVL(P_CTX.ENTRADA.P_VLOR_AVSDO_PREVIO, 0) THEN
      RETURN;
    END IF;

    PRC_ORQ_VALIDAR_CAMBIO_SEGURO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_ORQ_PERSISTIR_CAMBIO_SEGURO(P_CTX, P_RES);
    IF FUN_ES_ERROR(P_RES.CODIGO) THEN
      RETURN;
    END IF;

    PRC_CERRAR_RESULTADO(P_CTX, P_RES);
  END PRC_ORQ_CAMBIAR_SEGURO;

