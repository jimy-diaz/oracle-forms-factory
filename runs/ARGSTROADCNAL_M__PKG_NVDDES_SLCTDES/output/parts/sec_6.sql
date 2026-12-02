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

