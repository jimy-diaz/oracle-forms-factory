  /* ==========================================================================
     SECCION 7: API publica
     ========================================================================== */

  /*
   * Consulta de solo lectura de la solicitud. Valida la entrada, carga la cabecera, calcula fechas
   * y periodos, sugiere los conceptos y devuelve los listados (riesgos, avisos, arrendatarios).
   * No escribe ni hace COMMIT. Nunca propaga excepciones: devuelve T_RESULTADO.
   * Origen: operacion publica de consulta (sin origen directo en la forma)
   * @param P_ENTRADA   datos de entrada de la consulta
   * @param P_CONSULTA  datos de la solicitud consultada
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONSULTA  OUT T_CONSULTA_SOLICITUD,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_SET_OK('Consulta realizada', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_VALIDAR_ENTRADA_CONSULTA(P_ENTRADA, V_CTX, V_RES);
    IF V_RES.CODIGO = C_OK THEN
      PRC_ORQ_CONSULTAR_CABECERA(P_ENTRADA, V_CTX, V_RES);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_ORQ_CONSULTAR_FECHAS(P_ENTRADA, V_CTX, V_RES);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_ORQ_CARGAR_CONCEPTOS_ALTA(P_ENTRADA, V_CTX, V_RES);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_ORQ_CONSULTAR_LISTADOS(P_ENTRADA, V_CTX, V_RES);
    END IF;
    IF V_RES.CODIGO = C_OK THEN
      PRC_SET_OK('Consulta realizada', V_RES);
    END IF;
    PRC_ARMAR_SALIDA_CONSULTA(V_CTX);
    P_CONSULTA := V_CTX.CONSULTA;
    P_CONSULTA.ADVERTENCIAS := V_CTX.ADVERTENCIAS;
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      PRC_ARMAR_SALIDA_CONSULTA(V_CTX);
      P_CONSULTA := V_CTX.CONSULTA;
      P_RESULTADO := V_RES;
  END PRC_CONSULTAR_SOLICITUD;

  /*
   * RN-158
   * Alta o modificacion del aviso, o alta de un amparo adicional, en una sola transaccion.
   * La orquestacion valida todo antes de escribir. Con P_CONFIRMAR en TRUE hace un unico COMMIT
   * al final si el resultado es OK y ROLLBACK ante cualquier error. Con FALSE no confirma ni
   * deshace: el llamador decide. Nunca propaga excepciones.
   * Origen: KEY-COMMIT
   * @param P_ENTRADA   datos de entrada del registro
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_SALIDA    siniestro registrado y advertencias
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_REGISTRAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_SALIDA    OUT T_SALIDA_REGISTRO,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_SET_OK('Siniestro registrado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_ORQ_REGISTRAR(P_ENTRADA, V_CTX, V_RES);
    IF V_RES.CODIGO = C_OK THEN
      PRC_SET_OK('Siniestro registrado', V_RES);
      P_SALIDA := V_CTX.SALIDA;
      P_SALIDA.ADVERTENCIAS := V_CTX.ADVERTENCIAS;
      IF P_CONFIRMAR THEN
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      ROLLBACK;
    END IF;
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        ROLLBACK;
        PRC_LOG('REGISTRAR_SINIESTRO', 'rollback ' || V_RES.CODIGO);
      END IF;
      P_RESULTADO := V_RES;
  END PRC_REGISTRAR_SINIESTRO;

  /*
   * RN-NEW-49
   * Anula el aviso (estado 06, pago 02) y la deuda. Confirma sin pedir confirmacion adicional y
   * devuelve 'El siniestro ha sido anulado'. No usa la fecha de pago. Con P_CONFIRMAR en TRUE hace
   * COMMIT si el resultado es OK y ROLLBACK ante error; con FALSE el llamador decide.
   * Origen: WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)
   * @param P_ENTRADA   datos de entrada de la anulacion
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_ANULAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_SET_OK('El siniestro ha sido anulado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_ORQ_ANULAR(P_ENTRADA, V_CTX, V_RES);
    IF V_RES.CODIGO = C_OK THEN
      PRC_SET_OK('El siniestro ha sido anulado', V_RES);
      IF P_CONFIRMAR THEN
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      ROLLBACK;
    END IF;
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        ROLLBACK;
        PRC_LOG('ANULAR_SINIESTRO', 'rollback ' || V_RES.CODIGO);
      END IF;
      P_RESULTADO := V_RES;
  END PRC_ANULAR_SINIESTRO;

  /*
   * Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones.
   * Con P_CONFIRMAR en TRUE hace COMMIT si el resultado es OK y ROLLBACK ante error;
   * con FALSE el llamador decide.
   * Origen: operacion publica de borrado de concepto (sin origen directo en la forma)
   * @param P_ENTRADA   datos de entrada del borrado
   * @param P_CONFIRMAR TRUE confirma o deshace la transaccion; FALSE deja la decision al llamador
   * @param P_RESULTADO resultado de la operacion
   */
  PROCEDURE PRC_BORRAR_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN,
    P_RESULTADO OUT T_RESULTADO
  ) IS
    V_CTX T_CONTEXTO;
    V_RES T_RESULTADO;
  BEGIN
    PRC_SET_OK('Concepto borrado', V_RES);
    PRC_INICIALIZAR_CONTEXTO(P_ENTRADA, V_CTX);
    PRC_ORQ_BORRAR_CONCEPTO(P_ENTRADA, V_CTX, V_RES);
    IF V_RES.CODIGO = C_OK THEN
      PRC_SET_OK('Concepto borrado', V_RES);
      IF P_CONFIRMAR THEN
        COMMIT;
      END IF;
    ELSIF P_CONFIRMAR THEN
      ROLLBACK;
    END IF;
    P_RESULTADO := V_RES;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_MAPEAR_EXCEPCION(SQLCODE, SQLERRM, V_RES);
      IF P_CONFIRMAR THEN
        ROLLBACK;
        PRC_LOG('BORRAR_CONCEPTO', 'rollback ' || V_RES.CODIGO);
      END IF;
      P_RESULTADO := V_RES;
  END PRC_BORRAR_CONCEPTO;
