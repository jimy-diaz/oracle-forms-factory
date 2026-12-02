  /* ======================================================================
     SECCION 7: API publica. Ninguna operacion propaga excepciones; todo
     resultado se informa en P_RESULTADO.
     ====================================================================== */

  /*
   * Consulta los datos de la solicitud. No escribe ni hace COMMIT.
   * Reglas: ninguna (operacion publica).
   * Origen: DESPLEGAR_DATOS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada (usuario, solicitud, modulo y novedad).
   * @param P_SOLICITUD Datos de la solicitud (salida).
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(P_ENTRADA   IN  T_ENTRADA,
                                    P_SOLICITUD OUT T_SOLICITUD_INFO,
                                    P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA, V_CTX, P_SOLICITUD);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CONSULTAR_SOLICITUD', V_SQLCODE);
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CONSULTAR_SOLICITUD;

  /*
   * Consulta los valores de un amparo (bloque RAV). No escribe ni hace COMMIT.
   * Reglas: ninguna (operacion publica).
   * Origen: bloque RAV de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada (usuario, solicitud, modulo, novedad y amparo).
   * @param P_VALORES   Conceptos de valor del amparo (salida).
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA   IN  T_ENTRADA,
                                         P_VALORES   OUT T_LISTA_VALORES,
                                         P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    P_VALORES.DELETE;
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA, V_CTX, P_VALORES);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CONSULTAR_VALORES_AMPARO', V_SQLCODE);
      P_VALORES.DELETE;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CONSULTAR_VALORES_AMPARO;

  /*
   * Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
   * Reglas: ninguna (operacion publica).
   * Origen: INGRESO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_INGRESAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_INGRESO, V_CTX);
    PRC_ORQUESTAR_INGRESO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_INGRESAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_INGRESAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_INGRESAR_SEGURO;

  /*
   * Retiro del seguro o de un amparo adicional (novedad 02).
   * Reglas: ninguna (operacion publica).
   * Origen: RETIRO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RETIRAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_RETIRO, V_CTX);
    PRC_ORQUESTAR_RETIRO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RETIRAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RETIRAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RETIRAR_SEGURO;

  /*
   * Modificacion de datos del inmueble (novedad 03).
   * Reglas: ninguna (operacion publica).
   * Origen: MODIFICACION_DATOS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_MODIFICAR_DATOS(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_MODIFICACION, V_CTX);
    PRC_ORQUESTAR_MODIFICACION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_MODIFICAR_DATOS', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_MODIFICAR_DATOS', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_MODIFICAR_DATOS;

  /*
   * Aumento de valor asegurado (novedad 04).
   * Reglas: ninguna (operacion publica).
   * Origen: AUMENTO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_AUMENTAR_VALOR(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_AUMENTO, V_CTX);
    PRC_ORQUESTAR_AUMENTO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_AUMENTAR_VALOR', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_AUMENTAR_VALOR', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_AUMENTAR_VALOR;

  /*
   * Reingreso al seguro (novedad 05). PRC_REINGRESO_SEGURO confirma por su
   * cuenta (DA-20): P_CONFIRMAR se ignora y la operacion queda confirmada.
   * Reglas: ninguna (operacion publica).
   * Origen: REINGRESO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR Ignorado: la rutina invocada confirma internamente.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_REINGRESAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                                  P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                  P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_REINGRESO, V_CTX);
    PRC_ORQUESTAR_REINGRESO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_REINGRESAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_REINGRESAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_REINGRESAR_SEGURO;

  /*
   * Cesion de contrato a otra poliza (novedad 06).
   * Reglas: ninguna (operacion publica).
   * Origen: CEDER_CONTRATO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CEDER_CONTRATO(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_CESION, V_CTX);
    PRC_ORQUESTAR_CESION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CEDER_CONTRATO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_CEDER_CONTRATO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CEDER_CONTRATO;

  /*
   * Cambio de inmueble (novedad 07).
   * Reglas: ninguna (operacion publica).
   * Origen: CAMBIO_INMUEBLE de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CAMBIAR_INMUEBLE(P_ENTRADA   IN  T_ENTRADA,
                                 P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                 P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_CAMBIO_INMUEBLE, V_CTX);
    PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CAMBIAR_INMUEBLE', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_CAMBIAR_INMUEBLE', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CAMBIAR_INMUEBLE;

  /*
   * Devolucion de primas de un amparo (novedad 09).
   * Reglas: ninguna (operacion publica).
   * Origen: DEVOLUCION_PRIMAS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DEVOLUCION, V_CTX);
    PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_DEVOLVER_PRIMAS', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_DEVOLVER_PRIMAS', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_DEVOLVER_PRIMAS;

  /*
   * Devolucion de primas por poliza (novedad 10).
   * Reglas: ninguna (operacion publica).
   * Origen: DEVOLUCION_PRIMAS_POLIZA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA   IN  T_ENTRADA,
                                       P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                       P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DEVOLUCION_POLIZA, V_CTX);
    PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_DEVOLVER_PRIMAS_POLIZA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_DEVOLVER_PRIMAS_POLIZA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_DEVOLVER_PRIMAS_POLIZA;

  /*
   * Retiro de la cuota de administracion (novedad 15).
   * Reglas: ninguna (operacion publica).
   * Origen: RETIRO_CUOTA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RETIRAR_CUOTA(P_ENTRADA   IN  T_ENTRADA,
                              P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                              P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_RETIRO_CUOTA, V_CTX);
    PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RETIRAR_CUOTA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RETIRAR_CUOTA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RETIRAR_CUOTA;

  /*
   * Ingreso de la direccion de riesgo (novedad 17).
   * Reglas: ninguna (operacion publica).
   * Origen: INGRESO_DIRECCION_RIESGO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA   IN  T_ENTRADA,
                                          P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                          P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DIRECCION, V_CTX);
    PRC_ORQUESTAR_DIRECCION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_INGRESAR_DIRECCION_RIESGO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_INGRESAR_DIRECCION_RIESGO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_INGRESAR_DIRECCION_RIESGO;

  /*
   * Reliquidacion con nueva tasa. ACTUALIZAR_TASA hace COMMIT o ROLLBACK por
   * su cuenta (DA-20): P_CONFIRMAR se ignora.
   * Reglas: ninguna (operacion publica).
   * Origen: RELIQUIDAR_TASA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR Ignorado: la rutina invocada confirma internamente.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RELIQUIDAR_TASA(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RELIQUIDAR_TASA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RELIQUIDAR_TASA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RELIQUIDAR_TASA;
