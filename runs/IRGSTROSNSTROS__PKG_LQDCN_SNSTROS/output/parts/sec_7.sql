  /* ======================================================================
     SECCION 7: API publica
     ====================================================================== */

  /* Genera la liquidacion de un concepto 01 o 02. Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_GENERAR_LIQUIDACION y sus llamados).
     Origen: PR_ENVIA_LIQUIDACION.
     @param P_ENTRADA datos de la solicitud, el concepto y los periodos a liquidar
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_GENERAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    BEGIN
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_GENERAR_LIQUIDACION, V_CTX);
      PRC_ORQ_GENERAR_LIQUIDACION(V_CTX, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_GENERAR_LIQUIDACION;

  /* Cambia la liquidacion al cambiar el valor avisado. Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_CAMBIAR_LIQUIDACION y sus llamados).
     Origen: PR_CAMBIA_LIQUIDACION.
     @param P_ENTRADA datos de la solicitud, el concepto, el avisado nuevo y el previo
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_CAMBIAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    BEGIN
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_CAMBIAR_LIQUIDACION, V_CTX);
      PRC_ORQ_CAMBIAR_LIQUIDACION(V_CTX, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_CAMBIAR_LIQUIDACION;

  /* Borra aumentos y liquidaciones de un concepto. No lee la fila del concepto en VLRES_SNSTROS
     porque registro la invoca despues de borrarla (DA-19). Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_BORRAR_CONCEPTO y sus llamados).
     Origen: FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR.
     @param P_ENTRADA datos de la solicitud, el amparo y el concepto a borrar
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_BORRAR_LIQUIDACION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    BEGIN
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_BORRAR_LIQUIDACION, V_CTX);
      PRC_ORQ_BORRAR_CONCEPTO(V_CTX, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_BORRAR_LIQUIDACION_CONCEPTO;

  /* Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora.
     Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_VALIDAR_CUOTA y sus llamados).
     Origen: VALIDAR_CUOTA.
     @param P_ENTRADA datos de la solicitud, siniestro, ramo y fecha de mora
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_VALIDAR_CUOTA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    BEGIN
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_VALIDAR_CUOTA, V_CTX);
      PRC_ORQ_VALIDAR_CUOTA(V_CTX, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_VALIDAR_CUOTA;

  /* Cambio de seguro por aumento del valor asegurado. Devuelve exito o error (DA-05) y no aplica
     el rechazo de edicion de concepto registrado (DA-19). Nunca propaga excepciones.
     Reglas: ninguna propia (las reglas viven en PRC_ORQ_CAMBIAR_SEGURO y sus llamados).
     Origen: PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS.
     @param P_ENTRADA datos de la solicitud, el concepto, el avisado nuevo y el previo
     @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
     @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado (OUT) */
  PROCEDURE PRC_CAMBIAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    BEGIN
      PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_CAMBIAR_SEGURO, V_CTX);
      PRC_ORQ_CAMBIAR_SEGURO(V_CTX, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;

    BEGIN
      PRC_FINALIZAR_TRANSACCION(P_CONFIRMAR, P_RESULTADO);
    EXCEPTION
      WHEN OTHERS THEN
        V_SQLCODE := SQLCODE;
        V_SQLERRM := SQLERRM;
        PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
    END;
  END PRC_CAMBIAR_SEGURO;

  /* Solo lectura, sin COMMIT ni ROLLBACK (DA-19). Devuelve el rechazo de edicion de un concepto
     ya registrado o OK. Nunca propaga excepciones.
     Reglas: ninguna propia (RN-094 y RN-NEW-06 viven en PRC_ORQ_VALIDAR_EDICION y sus llamados).
     Origen: validacion de edicion de concepto de la forma de registro.
     @param P_ENTRADA datos de la solicitud, el concepto y el valor avisado nuevo
     @param P_RESULTADO rechazo de RN-094 o RN-NEW-06, o OK (OUT) */
  PROCEDURE PRC_VALIDAR_EDICION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
    V_SQLERRM VARCHAR2(4000);
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_OP_VALIDAR_EDICION, V_CTX);
    PRC_ORQ_VALIDAR_EDICION(V_CTX, P_RESULTADO);
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      V_SQLERRM := SQLERRM;
      PRC_MAPEAR_EXCEPCION(V_SQLCODE, V_SQLERRM, P_RESULTADO);
  END PRC_VALIDAR_EDICION_CONCEPTO;
