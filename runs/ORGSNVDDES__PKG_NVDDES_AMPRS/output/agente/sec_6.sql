  /* ======================================================================
     SECCION 6: orquestacion por operacion.
     ====================================================================== */

  -- Marcas y textos propios de la orquestacion
  C_MARCA_S              CONSTANT VARCHAR2(1)  := 'S';
  C_MARCA_N              CONSTANT VARCHAR2(1)  := 'N';
  C_TIPO_RECHAZO_ERROR   CONSTANT VARCHAR2(1)  := 'E';
  C_MOTIVO_LIMITE        CONSTANT VARCHAR2(60) := 'Pasa el limite permitido';

  /*
   * Valida la entrada y el modulo y carga en orden: solicitud (estudio y asegurada), poliza, nombre,
   * direccion de riesgo y dominios, direccion requerida, arrendatario, banderas, convenio, periodo y
   * fechas de ingreso, aumento y retiro. Se detiene en el primer error.
   * Reglas: RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-05, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09,
   *         RN-NEW-10, RN-NEW-11
   * Origen: DESPLEGAR_DATOS y WHEN-VALIDATE-ITEM (SLC.SOLICITUD) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MODULO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOMBRE_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_ARRENDATARIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_BANDERAS_SEGURO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_CONVENIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_PERIODO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX); END IF;
  END PRC_CARGAR_CONTEXTO_SOLICITUD;

  /*
   * Carga el amparo y aplica las precondiciones de poliza, convenio, amparo y cliente restringido.
   * Reglas: ninguna (orquestacion comun).
   * Origen: estandar del equipo (precondiciones comunes de las novedades).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA IN T_ENTRADA,
                                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CONVENIO_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CLIENTE_RESTRINGIDO(P_CTX); END IF;
  END PRC_VALIDAR_PRECONDICIONES_COMUNES;

  /*
   * Valida los conceptos enviados: existencia, valor RYR, fechas, tipo de inmueble y metraje.
   * Reglas: ninguna (orquestacion comun).
   * Origen: estandar del equipo (validacion de valores de los conceptos).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_CONCEPTOS(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_VALOR_RYR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHAS_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_VALORES_COMUNES;

  /*
   * Cierra la transaccion de la operacion. Con P_CONFIRMAR hace COMMIT si el resultado no es error y
   * ROLLBACK si lo es. Sin P_CONFIRMAR no hace COMMIT ni ROLLBACK y el llamador decide. Un error de
   * transaccion abortada ya implica el ROLLBACK de la rutina invocada.
   * Reglas: ninguna (control de transaccion).
   * Origen: estandar del equipo (COMMIT y ROLLBACK solo en la operacion de ejecucion).
   * @param P_CTX       Contexto de la operacion (entrada y salida).
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   */
  PROCEDURE PRC_FINALIZAR_TRANSACCION(P_CTX       IN OUT T_CONTEXTO,
                                      P_CONFIRMAR IN     BOOLEAN) IS
  BEGIN
    IF NOT NVL(P_CONFIRMAR, TRUE) THEN
      PRC_LOG('PRC_FINALIZAR_TRANSACCION', 'sin COMMIT ni ROLLBACK por P_CONFIRMAR');
      RETURN;
    END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      ROLLBACK;
    ELSE
      COMMIT;
      P_CTX.OPERACION_CONFIRMADA := TRUE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'PRC_FINALIZAR_TRANSACCION', SQLCODE);
  END PRC_FINALIZAR_TRANSACCION;

  /*
   * Carga el contexto, valida la poliza y arma T_SOLICITUD_INFO. No escribe; el certificado del periodo
   * no se crea.
   * Reglas: RN-NEW-03
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CTX       Contexto de la operacion (entrada y salida).
   * @param P_SOLICITUD Datos de la solicitud (salida).
   */
  PROCEDURE PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA   IN     T_ENTRADA,
                                             P_CTX       IN OUT T_CONTEXTO,
                                             P_SOLICITUD OUT    T_SOLICITUD_INFO) IS
    V_VACIA T_SOLICITUD_INFO;
  BEGIN
    P_SOLICITUD := V_VACIA;
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX); END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_SOLICITUD.SOLICITUD                          := P_CTX.SOLICITUD;
    P_SOLICITUD.POLIZA                             := P_CTX.POLIZA;
    P_SOLICITUD.NOMBRE_POLIZA                      := P_CTX.NOMBRE_POLIZA;
    P_SOLICITUD.ESTADO_POLIZA                      := P_CTX.ESTADO_POLIZA;
    P_SOLICITUD.DESTINO_INMUEBLE                   := P_CTX.DESTINO_INMUEBLE;
    P_SOLICITUD.DESCRIPCION_DESTINO                := P_CTX.DESCRIPCION_DESTINO;
    P_SOLICITUD.TIPO_INMUEBLE                      := P_CTX.TIPO_INMUEBLE;
    P_SOLICITUD.DESCRIPCION_TIPO                   := P_CTX.DESCRIPCION_TIPO;
    P_SOLICITUD.TIPO_IDENTIFICACION_ARRENDATARIO   := P_CTX.TIPO_ID_ARRENDATARIO;
    P_SOLICITUD.NUMERO_IDENTIFICACION_ARRENDATARIO := P_CTX.NUMERO_ID_ARRENDATARIO;
    P_SOLICITUD.NOMBRE_ARRENDATARIO                := P_CTX.NOMBRE_ARRENDATARIO;
    P_SOLICITUD.CANON                              := P_CTX.CANON;
    P_SOLICITUD.CUOTA_ADMINISTRACION               := P_CTX.CUOTA;
    P_SOLICITUD.DIRECCION                          := P_CTX.DIRECCION;
    P_SOLICITUD.CIUDAD                             := P_CTX.CIUDAD;
    P_SOLICITUD.NOMBRE_CIUDAD                      := P_CTX.NOMBRE_CIUDAD;
    P_SOLICITUD.ESTRATO                            := P_CTX.ESTRATO;
    P_SOLICITUD.AREA                               := P_CTX.AREA;
    P_SOLICITUD.LIMITE_COBERTURA                   := P_CTX.LIMITE_COBERTURA;
    P_SOLICITUD.LIMITE_INDEMNIZACION               := P_CTX.LIMITE_INDEMNIZACION;
    P_SOLICITUD.ESTRATEGIA                         := P_CTX.ESTRATEGIA;
    P_SOLICITUD.TIENE_SEGURO                       := CASE WHEN P_CTX.TIENE_SEGURO THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.TIENE_CUOTA                        := CASE WHEN P_CTX.TIENE_CUOTA THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.INGRESO_POR_CONVENIO               := CASE WHEN P_CTX.INGRESO_POR_CONVENIO THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.FECHA_INGRESO                      := P_CTX.FECHA_INGRESO;
    P_SOLICITUD.FECHA_INGRESO_CUOTA                := P_CTX.FECHA_INGRESO_CUOTA;
    P_SOLICITUD.FECHA_AUMENTO                      := P_CTX.FECHA_AUMENTO;
    P_SOLICITUD.FECHA_RETIRO                       := P_CTX.FECHA_RETIRO;
    P_SOLICITUD.FECHA_RETIRO_CUOTA                 := P_CTX.FECHA_RETIRO_CUOTA;
    P_SOLICITUD.FECHA_PERIODO                      := P_CTX.PERIODO;
    P_SOLICITUD.AVISOS                             := P_CTX.AVISOS;
    PRC_SET_OK(P_CTX, 'Consulta de la solicitud realizada.');
  END PRC_ORQUESTAR_CONSULTA_SOLICITUD;

  /*
   * Carga el contexto y el amparo, los valores vigentes, el canon y la cuota por defecto, calcula el valor
   * (PRC_VALOR_PRIMA o clausula penal) para los amparos que no modifican valores y marca EDITABLE.
   * Reglas: RN-NEW-12, RN-NEW-13, RN-NEW-14, RN-NEW-01, RN-NEW-15
   * Origen: DESPLEGAR_DATOS y POST-QUERY (AMP) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   * @param P_VALORES Conceptos de valor del amparo (salida).
   */
  PROCEDURE PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA IN     T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO,
                                           P_VALORES OUT    T_LISTA_VALORES) IS
    V_VACIA    T_LISTA_VALORES;
    V_IDX      PLS_INTEGER;
    V_VALOR    NUMBER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    P_VALORES := V_VACIA;
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_CANON_CUOTA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_CALCULAR_VALOR_CLAUSULA_PENAL(P_ENTRADA, P_CTX, V_VALOR);
    END IF;
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO          := P_CTX.VALORES(V_IDX);
      V_CONCEPTO.EDITABLE := CASE WHEN P_CTX.AMPARO_MODIFICA_VALORES = C_MARCA_S THEN C_MARCA_S ELSE C_MARCA_N END;
      IF P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
        V_CONCEPTO.NUEVO_VALOR := V_VALOR;
        V_CONCEPTO.EDITABLE    := C_MARCA_N;
      ELSIF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
        IF V_CONCEPTO.EDITABLE = C_MARCA_S THEN
          V_CONCEPTO.NUEVO_VALOR := 0;
        ELSE
          PRC_CALCULAR_VALOR_PRIMA(V_CONCEPTO, P_CTX, V_VALOR);
          V_CONCEPTO.NUEVO_VALOR := V_VALOR;
        END IF;
      END IF;
      P_CTX.VALORES(V_IDX) := V_CONCEPTO;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_VALORES := P_CTX.VALORES;
      PRC_SET_OK(P_CTX, 'Consulta de valores realizada.');
    END IF;
  END PRC_ORQUESTAR_CONSULTA_VALORES;

  /*
   * Validaciones del ingreso sin escribir: contexto, precondiciones, valores, ventana, retiro previo, amparo
   * asegurado, cuota, fechas iguales, cuota sola, campos de direccion si vienen, parametros comerciales,
   * ciudad principal y validacion manual.
   * Reglas: RN-NEW-25, RN-NEW-36, RN-NEW-37
   * Origen: HACER_COMMIT e INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VENTANA_INGRESO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHAS_IGUALES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DETERMINAR_CUOTA_SOLA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DETECTAR_CAMBIO_DIRECCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.DIRECCION_CAMBIO THEN
      PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA, P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_INGRESO;

  /*
   * Escribe el ingreso. Con rechazo a registrar solo registra el rechazo. Si no, busca o crea el certificado
   * del periodo, ejecuta PRC_NOVEDADES por concepto (omite el concepto '02' con valor 0), audita con rechazo
   * no bloqueante, guarda el rastro de la cuota, el IVA de la clausula penal, destino y tipo, la direccion,
   * los datos del contrato y graba la novedad 01.
   * Reglas: RN-NEW-47, RN-NEW-43
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_PERSISTIR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX      PLS_INTEGER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    IF P_CTX.REGISTRAR_RECHAZO THEN
      PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_RECHAZO(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de ingreso registrado.'); END IF;
      RETURN;
    END IF;
    PRC_BUSCAR_CERTIFICADO(TRUE, P_CTX);
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO := P_CTX.VALORES(V_IDX);
      IF NOT (V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA AND NVL(V_CONCEPTO.NUEVO_VALOR, 0) = 0) THEN
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.ENTRO = 0 AND P_CTX.RECHAZO IS NOT NULL
           AND NVL(P_CTX.RECHAZO_TIPO, C_TIPO_RECHAZO_ERROR) <> C_TIPO_RECHAZO_ERROR THEN
          PRC_AUDITAR_NOVEDAD(V_CONCEPTO, C_MOTIVO_LIMITE, P_CTX);
        END IF;
        IF NOT FUN_HAY_ERROR(P_CTX) AND V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
          PRC_GUARDAR_RASTRO_CUOTA_INGRESO(V_CONCEPTO, P_CTX);
        END IF;
        P_CTX.ENTRO   := 1;
        P_CTX.RECHAZO := NULL;
      END IF;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_GUARDAR_IVA_CLAUSULA_PENAL(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_DESTINO_TIPO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.DIRECCION_CAMBIO THEN PRC_UPSERT_DIRECCION_RIESGO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN PRC_CREAR_DATOS_CONTRATO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL
                             THEN 'La solicitud fue ingresada con exito'
                             ELSE 'Amparo ingresado al Seguro.' END);
    END IF;
  END PRC_PERSISTIR_INGRESO;

  /*
   * Orquesta el ingreso: valida todo y, si no hay error, persiste. Exito: 'Amparo ingresado al Seguro.' o
   * 'La solicitud fue ingresada con exito' (amparo 13).
   * Reglas: ninguna (orquestacion).
   * Origen: HACER_COMMIT e INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_INGRESO(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_PERSISTIR_INGRESO(P_ENTRADA, P_CTX);
    END IF;
  END PRC_ORQUESTAR_INGRESO;

  /*
   * Orquesta el retiro. Valida contexto, precondiciones, siniestrada, retiro de adicional y validacion manual
   * del basico. Persiste el retiro (el basico recorre el ramo, el adicional un amparo), cierra el retiro con
   * suspension y novedad 02 y borra los vigentes si la solicitud quedo sin basico (P_CTX.SIN_BASICO).
   * Exito: 'Retiro del Seguro Realizado.' o 'Retiro del Amparo Realizado.'.
   * Reglas: RN-NEW-53, RN-NEW-55, RN-NEW-56, RN-NEW-26
   * Origen: RETIRO_SEGURO y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RETIRO(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX      PLS_INTEGER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_SINIESTRADA_RETIRO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_VALIDAR_RETIRO_ADICIONAL(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.VALORES.COUNT > 0 THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA, P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      PRC_PERSISTIR_RETIRO_BASICO(P_ENTRADA, P_CTX);
    ELSIF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.VALORES.COUNT = 0 THEN
      -- PENDIENTE: el retiro de un adicional necesita los conceptos vigentes del amparo; no vienen en la entrada
      P_CTX.COMPLEMENTO := 'Debe enviar los conceptos del amparo a retirar.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-56');
    ELSIF NOT FUN_HAY_ERROR(P_CTX) THEN
      V_IDX := P_CTX.VALORES.FIRST;
      WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
        V_CONCEPTO := P_CTX.VALORES(V_IDX);
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        V_IDX := P_CTX.VALORES.NEXT(V_IDX);
      END LOOP;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CERRAR_RETIRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.SIN_BASICO THEN PRC_ELIMINAR_VIGENTES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO OR P_CTX.SIN_BASICO
                             THEN 'Retiro del Seguro Realizado.'
                             ELSE 'Retiro del Amparo Realizado.' END);
    END IF;
  END PRC_ORQUESTAR_RETIRO;

  /*
   * Orquesta la modificacion de datos. Valida contexto, precondiciones, solicitud asegurada, direccion
   * requerida y campos (DRC2); persiste INMUEBLE con novedad 03 y graba la novedad 03. Sin amparo en la
   * entrada usa el amparo basico. Exito: 'La modificacion de datos ha sido realizada.'.
   * Reglas: RN-NEW-63, RN-NEW-31
   * Origen: CAMBIO_DIRECCION y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_MODIFICACION(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_SOLICITUD_ASEGURADA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_INMUEBLE(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, 'La modificacion de datos ha sido realizada.');
    END IF;
  END PRC_ORQUESTAR_MODIFICACION;

  /*
   * Orquesta el aumento de valor asegurado. Valida contexto, precondiciones, valores, valor editable,
   * siniestro (modulo 3) y validacion manual por concepto. Con rechazo a registrar solo lo registra. Sin
   * cambios termina con aviso y sin escribir. Persiste: ajuste de siniestro (modulo 3), aumento por concepto
   * y cierre con novedad 04. Exito: 'Aumento de Valor Asegurado Realizado.'.
   * Reglas: RN-012, RN-NEW-67
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_AUMENTO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX PLS_INTEGER;
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_AUMENTO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALOR_EDITABLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.MODULO = C_CNF_MODULO_INDEMNIZACION THEN
      PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.REGISTRAR_RECHAZO THEN
      PRC_REGISTRAR_RECHAZO(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de aumento registrado.'); END IF;
      RETURN;
    END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_CTX.HAY_AUMENTO := FALSE;
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_IDX).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_IDX).NUEVO_VALOR, 0) THEN
        P_CTX.HAY_AUMENTO := TRUE;
      END IF;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT P_CTX.HAY_AUMENTO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AUMENTO_SIN_CAMBIOS, 'RN-012');
      PRC_SET_OK(P_CTX, 'Aumento de Valor Asegurado no realizado.');
      RETURN;
    END IF;
    IF P_CTX.MODULO = C_CNF_MODULO_INDEMNIZACION THEN PRC_AJUSTAR_SINIESTRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_AUMENTAR_VALORES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CERRAR_AUMENTO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Aumento de Valor Asegurado Realizado.'); END IF;
  END PRC_ORQUESTAR_AUMENTO;

  /*
   * Orquesta el reingreso. Valida contexto, precondiciones, valores y reingreso (amparo 13, 365 dias, retiro
   * automatico). Persiste: primero graba la novedad 05; la ultima escritura es PRC_REINGRESO_SEGURO, que
   * confirma por su cuenta (DA-20). Exito: 'Reingreso al seguro realizado.'.
   * Reglas: RN-NEW-30, RN-NEW-29
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_REINGRESO(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_REINGRESO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INVOCAR_REINGRESO_SEGURO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.OPERACION_CONFIRMADA := TRUE;
      PRC_SET_OK(P_CTX, 'Reingreso al seguro realizado.');
    END IF;
  END PRC_ORQUESTAR_REINGRESO;

  /*
   * Validaciones de la cesion sin escribir: contexto, precondiciones, poliza destino, retiro, mes de
   * expedicion, tasa e IVA, fecha de ingreso, adicionales, orden de suspension, rango de liquidacion,
   * limites, tipo de inmueble y metraje. El cobro de la cesion no se ejecuta (DA-09, RN-NEW-83).
   * Reglas: RN-NEW-83
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_CESION(P_ENTRADA IN T_ENTRADA,
                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_DESTINO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_RETIRO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MES_EXPEDICION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TASA_IVA_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHA_INGRESO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ORDEN_SUSPENSION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CALCULAR_RANGO_LIQUIDACION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_LIMITES_DEUDAS(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_CESION;

  /*
   * Escribe la cesion: si la solicitud esta siniestrada, contratos, limites, deudas, levantamiento de la
   * suspension, pausa de pago o liquidacion y reactivacion; luego limite de la poliza, factura negativa,
   * ingreso del basico, adicionales, estrategia, poliza de la solicitud y novedad 06. Sin cobro (DA-09).
   * Reglas: RN-NEW-86
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion (sin uso directo; las rutinas toman el contexto).
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_PERSISTIR_CESION(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.INGRESO_POR_CONVENIO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CESION_SIN_TASAS_CONVENIO, 'RN-NEW-86');
    END IF;
    IF P_CTX.JURIDICO = 1 THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_ACTUALIZA_SINIESTROS, 'RN-NEW-86');
      PRC_ACTUALIZAR_CONTRATOS_CESION(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_COPIAR_LIMITES_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_DEUDAS_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_LEVANTAR_SUSPENSION_CESION(P_CTX); END IF;
      -- PENDIENTE: confirmar con la forma la condicion que separa la pausa de pago de la liquidacion
      IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.EXISTE_OTRA_SUSPENSION THEN PRC_PAUSAR_PAGO_SUSPENDIDO(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) AND NOT P_CTX.EXISTE_OTRA_SUSPENSION THEN PRC_GENERAR_LIQUIDACION_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REACTIVAR_LIQUIDACIONES(P_CTX); END IF;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_LIMITE_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ELIMINAR_FACTURA_NEGATIVA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INGRESAR_BASICO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INGRESAR_ADICIONALES_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_ESTRATEGIA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_POLIZA_SOLICITUD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Cesion de Contrato Realizada.'); END IF;
  END PRC_PERSISTIR_CESION;

  /*
   * Orquesta la cesion: valida todo y, si no hay error, persiste. Exito: 'Cesion de Contrato Realizada.'.
   * Reglas: ninguna (orquestacion).
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_CESION(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_CESION(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_PERSISTIR_CESION(P_ENTRADA, P_CTX);
    END IF;
  END PRC_ORQUESTAR_CESION;

  /*
   * Orquesta el cambio de inmueble. Valida contexto, precondiciones, amparo basico, valores, direccion nueva
   * y campos (DRC), anexo de hogar, validacion manual y adicionales. Con rechazo a registrar solo lo
   * registra. Persiste: valores con PRC_NOVEDADES de aumento, retiro del anexo y de los adicionales, INMUEBLE
   * con novedad 07 y novedad 07. Exito: 'Cambio de Inmueble Realizado.'.
   * Reglas: RN-NEW-71
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_BASICO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.REGISTRAR_RECHAZO THEN
      PRC_REGISTRAR_RECHAZO(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de cambio de inmueble registrado.'); END IF;
      RETURN;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_PERSISTIR_VALORES_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_ANEXO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_ADICIONALES_CAMBIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_INMUEBLE(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Cambio de Inmueble Realizado.'); END IF;
  END PRC_ORQUESTAR_CAMBIO_INMUEBLE;

  /*
   * Orquesta la devolucion de primas de un amparo. Valida contexto, precondiciones, datos de la devolucion,
   * tasa y, con amparo 13, retirada, valor, antiguedad y siniestros. Persiste PRC_DEV_PRIMAS y graba la
   * novedad 09. Exito: 'Devolucion de Primas Realizada.'.
   * Reglas: RN-NEW-88
   * Origen: DEVOLUCION_PRIMAS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA IN T_ENTRADA,
                                     P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_DEVOLUCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TASA_DEVOLUCION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_VALIDAR_CP_RETIRADA(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_VALOR(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_ANTIGUEDAD(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_SINIESTROS(P_CTX); END IF;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DEVOLVER_PRIMAS_RUTINA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Devolucion de Primas Realizada.'); END IF;
  END PRC_ORQUESTAR_DEVOLUCION;

  /*
   * Orquesta la devolucion de primas por poliza. Valida contexto, precondiciones, poliza y datos de la
   * devolucion; persiste PRC_DEV_PRIMAS_POLIZA y graba la novedad 10. Sin amparo en la entrada usa el amparo
   * basico. Exito: 'Devolucion de Primas Realizada.'.
   * Reglas: RN-NEW-89
   * Origen: DEVOLUCION_PRIMAS_POLIZA de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA IN T_ENTRADA,
                                            P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_DEVOLUCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Devolucion de Primas Realizada.'); END IF;
  END PRC_ORQUESTAR_DEVOLUCION_POLIZA;

  /*
   * Orquesta el retiro de la cuota de administracion. Valida contexto, precondiciones, amparo '01' con
   * concepto '02' y validacion manual. Persiste el retiro de la cuota, el rastro y la novedad 15 (DA-14).
   * Exito: 'Retiro del Seguro Realizado.'.
   * Reglas: RN-NEW-60, RN-NEW-61
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_RETIRO_CUOTA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_CUOTA_ADMIN(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GUARDAR_RASTRO_CUOTA_RETIRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Retiro del Seguro Realizado.'); END IF;
  END PRC_ORQUESTAR_RETIRO_CUOTA;

  /*
   * Orquesta el ingreso de la direccion de riesgo. Valida contexto, precondiciones, direccion requerida,
   * inexistencia de la direccion 'R', campos (DIR) y hogar sin asistencia; persiste la direccion y la
   * novedad 17. Sin amparo en la entrada usa el amparo basico.
   * Exito: 'El ingreso de la direccion fue realizada.'.
   * Reglas: RN-NEW-93, RN-NEW-91
   * Origen: DIR.SALIR_DIR y commit implicito del bloque DIR de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DIRECCION(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ANEXO_HOGAR_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INSERTAR_DIRECCION_RIESGO(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'El ingreso de la direccion fue realizada.'); END IF;
  END PRC_ORQUESTAR_DIRECCION;

  /*
   * Orquesta la reliquidacion con nueva tasa. Valida contexto, amparo y datos; la llamada a ACTUALIZAR_TASA
   * es la unica y ultima escritura y confirma o deshace por su cuenta (DA-20).
   * Exito: 'El riesgo ha sido reliquidado con la nueva tasa.'.
   * Reglas: RN-NEW-17
   * Origen: WHEN-BUTTON-PRESSED (TASAS.APLICAR) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_TASA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INVOCAR_ACTUALIZAR_TASA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.OPERACION_CONFIRMADA := TRUE;
      PRC_SET_OK(P_CTX, 'El riesgo ha sido reliquidado con la nueva tasa.');
    END IF;
  END PRC_ORQUESTAR_RELIQUIDAR_TASA;
