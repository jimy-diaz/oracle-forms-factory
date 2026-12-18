CREATE OR REPLACE PACKAGE ADMSISA.PKG_LQDCN_SNSTROS_API AS
  /*
    Capa de entrada para el ejecutor generico del adapter (comunes-adapter-sai-ms).
    El ejecutor solo maneja NUMBER y VARCHAR2: no acepta RECORD de paquete, BOOLEAN,
    PLS_INTEGER ni DATE. Este paquete traduce parametros escalares a T_ENTRADA de
    PKG_LQDCN_SNSTROS y delega en sus seis operaciones publicas. No contiene reglas de
    negocio, calculos, COMMIT ni ROLLBACK: el paquete original queda sin cambios.

    Convenciones de los parametros:
    - Fechas: texto 'YYYY-MM-DD'.
    - Banderas (P_GENERA, P_ADICIONALES, P_RETIRO, P_CAMBIO_FECHA, P_VLDO): 'S' o 'N'.
    - P_CONFIRMAR: 'S' hace COMMIT/ROLLBACK dentro de la operacion; 'N' o nulo deja la
      decision al llamador. A diferencia del paquete original (DEFAULT TRUE), un valor
      nulo NO confirma. Ojo: cambiar seguro llega a PKG_OPERACION.PRC_NOVEDADES, que hace
      COMMIT y ROLLBACK propios; con 'N' ese COMMIT igual ocurre.
    - Salida comun: P_CODIGO, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA (T_RESULTADO).
    - Entrada mal formada (fecha, bandera, P_CONFIRMAR o longitud): P_CODIGO = 1001.
  */

  /* Genera la liquidacion de un concepto 01 o 02. Delega en PRC_GENERAR_LIQUIDACION. */
  PROCEDURE PRC_GENERAR_LIQUIDACION_API(
    P_USUARIO      IN  VARCHAR2,
    P_NMRO_SLCTUD  IN  NUMBER,
    P_NMRO_SNSTRO  IN  NUMBER,
    P_RAM_CDGO     IN  VARCHAR2,
    P_FCHA_MRA     IN  VARCHAR2,
    P_CDGO_AMPRO   IN  VARCHAR2,
    P_CNCPTO_VLOR  IN  VARCHAR2,
    P_VLOR_AVSDO   IN  NUMBER,
    P_RETIRO       IN  VARCHAR2,
    P_CAMBIO_FECHA IN  VARCHAR2,
    P_VLDO         IN  VARCHAR2,
    P_FCHA_DSDE1   IN  VARCHAR2,
    P_FCHA_HSTA1   IN  VARCHAR2,
    P_VLOR1        IN  NUMBER,
    P_DIAS1        IN  NUMBER,
    P_FCHA_DSDE2   IN  VARCHAR2,
    P_FCHA_HSTA2   IN  VARCHAR2,
    P_VLOR2        IN  NUMBER,
    P_DIAS2        IN  NUMBER,
    P_CONFIRMAR    IN  VARCHAR2,
    P_CODIGO       OUT NUMBER,
    P_ESTADO       OUT VARCHAR2,
    P_CATEGORIA    OUT VARCHAR2,
    P_MENSAJE      OUT VARCHAR2,
    P_REGLA        OUT VARCHAR2
  );

  /* Cambia la liquidacion al cambiar el valor avisado. Delega en PRC_CAMBIAR_LIQUIDACION. */
  PROCEDURE PRC_CAMBIAR_LIQUIDACION_API(
    P_USUARIO           IN  VARCHAR2,
    P_NMRO_SLCTUD       IN  NUMBER,
    P_NMRO_SNSTRO       IN  NUMBER,
    P_RAM_CDGO          IN  VARCHAR2,
    P_FCHA_MRA          IN  VARCHAR2,
    P_CDGO_AMPRO        IN  VARCHAR2,
    P_CNCPTO_VLOR       IN  VARCHAR2,
    P_VLOR_AVSDO        IN  NUMBER,
    P_VLOR_AVSDO_PREVIO IN  NUMBER,
    P_RETIRO            IN  VARCHAR2,
    P_CAMBIO_FECHA      IN  VARCHAR2,
    P_FCHA_DSDE1        IN  VARCHAR2,
    P_FCHA_HSTA1        IN  VARCHAR2,
    P_VLOR1             IN  NUMBER,
    P_DIAS1             IN  NUMBER,
    P_FCHA_HSTA2        IN  VARCHAR2,
    P_CONFIRMAR         IN  VARCHAR2,
    P_CODIGO            OUT NUMBER,
    P_ESTADO            OUT VARCHAR2,
    P_CATEGORIA         OUT VARCHAR2,
    P_MENSAJE           OUT VARCHAR2,
    P_REGLA             OUT VARCHAR2
  );

  /* Borra aumentos y liquidaciones de un concepto. Delega en PRC_BORRAR_LIQUIDACION_CONCEPTO. */
  PROCEDURE PRC_BORRAR_LIQUIDACION_API(
    P_USUARIO     IN  VARCHAR2,
    P_NMRO_SLCTUD IN  NUMBER,
    P_NMRO_SNSTRO IN  NUMBER,
    P_RAM_CDGO    IN  VARCHAR2,
    P_FCHA_MRA    IN  VARCHAR2,
    P_CDGO_AMPRO  IN  VARCHAR2,
    P_CNCPTO_VLOR IN  VARCHAR2,
    P_CONFIRMAR   IN  VARCHAR2,
    P_CODIGO      OUT NUMBER,
    P_ESTADO      OUT VARCHAR2,
    P_CATEGORIA   OUT VARCHAR2,
    P_MENSAJE     OUT VARCHAR2,
    P_REGLA       OUT VARCHAR2
  );

  /* Asegura el aumento 02 de cada aumento 01. Delega en PRC_VALIDAR_CUOTA. */
  PROCEDURE PRC_VALIDAR_CUOTA_API(
    P_USUARIO     IN  VARCHAR2,
    P_NMRO_SLCTUD IN  NUMBER,
    P_NMRO_SNSTRO IN  NUMBER,
    P_RAM_CDGO    IN  VARCHAR2,
    P_FCHA_MRA    IN  VARCHAR2,
    P_CONFIRMAR   IN  VARCHAR2,
    P_CODIGO      OUT NUMBER,
    P_ESTADO      OUT VARCHAR2,
    P_CATEGORIA   OUT VARCHAR2,
    P_MENSAJE     OUT VARCHAR2,
    P_REGLA       OUT VARCHAR2
  );

  /* Cambio de seguro por aumento del valor asegurado. Delega en PRC_CAMBIAR_SEGURO.
     Llega a PKG_OPERACION.PRC_NOVEDADES, que hace COMMIT aunque P_CONFIRMAR sea 'N'. */
  PROCEDURE PRC_CAMBIAR_SEGURO_API(
    P_USUARIO           IN  VARCHAR2,
    P_NMRO_SLCTUD       IN  NUMBER,
    P_NMRO_SNSTRO       IN  NUMBER,
    P_RAM_CDGO          IN  VARCHAR2,
    P_FCHA_MRA          IN  VARCHAR2,
    P_CDGO_AMPRO        IN  VARCHAR2,
    P_CNCPTO_VLOR       IN  VARCHAR2,
    P_VLOR_AVSDO        IN  NUMBER,
    P_VLOR_AVSDO_PREVIO IN  NUMBER,
    P_GENERA            IN  VARCHAR2,
    P_ADICIONALES       IN  VARCHAR2,
    P_CONFIRMAR         IN  VARCHAR2,
    P_CODIGO            OUT NUMBER,
    P_ESTADO            OUT VARCHAR2,
    P_CATEGORIA         OUT VARCHAR2,
    P_MENSAJE           OUT VARCHAR2,
    P_REGLA             OUT VARCHAR2
  );

  /* Solo lectura. Rechaza la edicion directa de un concepto registrado. Delega en PRC_VALIDAR_EDICION_CONCEPTO. */
  PROCEDURE PRC_VALIDAR_EDICION_API(
    P_USUARIO     IN  VARCHAR2,
    P_NMRO_SLCTUD IN  NUMBER,
    P_NMRO_SNSTRO IN  NUMBER,
    P_RAM_CDGO    IN  VARCHAR2,
    P_FCHA_MRA    IN  VARCHAR2,
    P_CDGO_AMPRO  IN  VARCHAR2,
    P_CNCPTO_VLOR IN  VARCHAR2,
    P_VLOR_AVSDO  IN  NUMBER,
    P_CODIGO      OUT NUMBER,
    P_ESTADO      OUT VARCHAR2,
    P_CATEGORIA   OUT VARCHAR2,
    P_MENSAJE     OUT VARCHAR2,
    P_REGLA       OUT VARCHAR2
  );

END PKG_LQDCN_SNSTROS_API;
/
