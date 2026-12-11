CREATE OR REPLACE PACKAGE ADMSISA.PKG_RGSTRO_SNSTROS_API AS
  /*
    Capa de entrada para el ejecutor generico del adapter (comunes-adapter-sai-ms).
    El ejecutor solo maneja NUMBER y VARCHAR2: no acepta RECORD de paquete, colecciones,
    BOOLEAN, PLS_INTEGER ni DATE. Este paquete traduce parametros escalares a los tipos
    de PKG_RGSTRO_SNSTROS y delega en sus cuatro operaciones publicas. No contiene reglas
    de negocio, calculos, COMMIT ni ROLLBACK: el paquete original queda sin cambios.

    Convenciones de los parametros:
    - Fechas: texto 'YYYY-MM-DD'.
    - Numeros: texto o numero con punto decimal.
    - P_CONFIRMAR: 'S' hace COMMIT/ROLLBACK dentro de la operacion; 'N' o nulo deja la
      decision al llamador. A diferencia del paquete original (DEFAULT TRUE), un valor
      nulo NO confirma: una llamada sin el parametro nunca escribe de forma permanente.
    - P_CONCEPTOS (registrar): conceptos separados por ';', campos separados por '|' en
      este orden: concepto|periodos|valor_avisado|valor_constituido|fecha_desde|fecha_hasta.
      Ejemplo: 01|2|1500000|1500000|2026-10-01|2026-11-30;02|2|200000|200000|2026-10-01|2026-11-30
    - Listas de salida: mismo formato, un registro por ';' y campos por '|'. Si una lista
      supera 3900 caracteres se corta en un registro completo y P_LISTAS_TRUNCADAS = 'S'.
    - Salida comun: P_CODIGO, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA (T_RESULTADO).
    - Entrada mal formada (fecha, numero, concepto o P_CONFIRMAR): P_CODIGO = 1001.
  */

  /*
    Consulta de solo lectura. Delega en PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD.
    Listas de salida:
    - P_AVISOS: nmro_snstro|ram|nmro_plza|clse_plza|fcha_snstro|fcha_avso|fcha_pgo|prdo|causa|estdo_snstro|estdo_pgo|vlor_avsdo|vlor_cnsttdo
    - P_RIESGOS: nmro_plza|clse_plza|ram|cdgo_ampro|vlor_asgrdo_fltnte|fcha_dsde_actual|fcha_hsta_actual|origen
    - P_CONCEPTOS_OUT: cncpto_vlor|dscrpcion|tpo_vlor|cdgo_ampro|prdos|vlor_avsdo|vlor_cnsttdo|vlor_avsdo_mensual|vlor_cnsttdo_mensual|asgrdo|fcha_dsde1|fcha_hsta1|dias1|vlor1|fcha_dsde2|fcha_hsta2|dias2|vlor2|origen
    - P_ARRENDATARIOS: tpo_idntfccion|nmro_idntfccion|nmbre|tpo_nit|origen
    - P_ADVERTENCIAS: codigo|mensaje|regla
  */
  PROCEDURE PRC_CONSULTAR_SOLICITUD_API(
    P_USUARIO                IN  VARCHAR2,
    P_NMRO_SLCTUD            IN  NUMBER,
    P_CDGO_SUCURSAL          IN  NUMBER,
    P_CDGO_COMPANIA          IN  NUMBER,
    P_FCHA_AVISO             IN  VARCHAR2,
    P_FCHA_MRA               IN  VARCHAR2,
    P_CODIGO                 OUT NUMBER,
    P_ESTADO                 OUT VARCHAR2,
    P_CATEGORIA              OUT VARCHAR2,
    P_MENSAJE                OUT VARCHAR2,
    P_REGLA                  OUT VARCHAR2,
    P_PRS_TPO_IDNTFCCION     OUT VARCHAR2,
    P_PRS_NMRO_IDNTFCCION    OUT NUMBER,
    P_PRS_NMBRE              OUT VARCHAR2,
    P_NMRO_PLZA              OUT NUMBER,
    P_CLSE_PLZA              OUT VARCHAR2,
    P_RAM_CDGO               OUT VARCHAR2,
    P_POLIZA_SIMON           OUT NUMBER,
    P_TIPO_POLIZA            OUT VARCHAR2,
    P_MARCA_POLIZA           OUT VARCHAR2,
    P_PRDO_CARENCIA          OUT VARCHAR2,
    P_FCHA_AVISO_OUT         OUT VARCHAR2,
    P_FCHA_MRA_OUT           OUT VARCHAR2,
    P_FCHA_DSDE_COBRO        OUT VARCHAR2,
    P_FCHA_HSTA_COBRO        OUT VARCHAR2,
    P_FCHA_PGO               OUT VARCHAR2,
    P_PRDO_PGO               OUT VARCHAR2,
    P_PERIODOS               OUT NUMBER,
    P_FCHA_DSCPCION          OUT VARCHAR2,
    P_PUEDE_DESOCUPAR        OUT VARCHAR2,
    P_REQUIERE_DIRECCION     OUT VARCHAR2,
    P_SUM_VLOR_AVSDO         OUT NUMBER,
    P_SUM_VLOR_CNSTTDO       OUT NUMBER,
    P_AVISOS                 OUT VARCHAR2,
    P_RIESGOS                OUT VARCHAR2,
    P_CONCEPTOS_OUT          OUT VARCHAR2,
    P_ARRENDATARIOS          OUT VARCHAR2,
    P_ADVERTENCIAS           OUT VARCHAR2,
    P_LISTAS_TRUNCADAS       OUT VARCHAR2
  );

  /*
    Alta o modificacion del aviso, o alta de un amparo adicional.
    Delega en PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO.
    P_ADVERTENCIAS: codigo|mensaje|regla, separadas por ';'.
  */
  PROCEDURE PRC_REGISTRAR_SINIESTRO_API(
    P_USUARIO                IN  VARCHAR2,
    P_NMRO_SLCTUD            IN  NUMBER,
    P_CDGO_SUCURSAL          IN  NUMBER,
    P_CDGO_COMPANIA          IN  NUMBER,
    P_ROL_USUARIO            IN  VARCHAR2,
    P_FCHA_AVISO             IN  VARCHAR2,
    P_FCHA_MRA               IN  VARCHAR2,
    P_NMRO_SNSTRO            IN  NUMBER,
    P_RAM_CDGO               IN  VARCHAR2,
    P_CDGO_AMPRO             IN  VARCHAR2,
    P_CDGO_CAUSA             IN  VARCHAR2,
    P_VLOR_SLVMNTO_RCBRO     IN  NUMBER,
    P_DIRECCION_INMUEBLE     IN  VARCHAR2,
    P_DIAS_DSFSE             IN  NUMBER,
    P_VLOR_DSFSE             IN  NUMBER,
    P_CONCEPTOS              IN  VARCHAR2,
    P_CONFIRMAR              IN  VARCHAR2,
    P_CODIGO                 OUT NUMBER,
    P_ESTADO                 OUT VARCHAR2,
    P_CATEGORIA              OUT VARCHAR2,
    P_MENSAJE                OUT VARCHAR2,
    P_REGLA                  OUT VARCHAR2,
    P_NMRO_SNSTRO_OUT        OUT NUMBER,
    P_RAM_CDGO_OUT           OUT VARCHAR2,
    P_FCHA_MRA_OUT           OUT VARCHAR2,
    P_ADVERTENCIAS           OUT VARCHAR2,
    P_LISTAS_TRUNCADAS       OUT VARCHAR2
  );

  /*
    Anula el aviso y la deuda. Delega en PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO.
  */
  PROCEDURE PRC_ANULAR_SINIESTRO_API(
    P_USUARIO                IN  VARCHAR2,
    P_NMRO_SLCTUD            IN  NUMBER,
    P_FCHA_MRA               IN  VARCHAR2,
    P_NMRO_SNSTRO            IN  NUMBER,
    P_RAM_CDGO               IN  VARCHAR2,
    P_CONFIRMAR              IN  VARCHAR2,
    P_CODIGO                 OUT NUMBER,
    P_ESTADO                 OUT VARCHAR2,
    P_CATEGORIA              OUT VARCHAR2,
    P_MENSAJE                OUT VARCHAR2,
    P_REGLA                  OUT VARCHAR2
  );

  /*
    Borra un concepto de valor. Delega en PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO.
  */
  PROCEDURE PRC_BORRAR_CONCEPTO_API(
    P_USUARIO                IN  VARCHAR2,
    P_NMRO_SLCTUD            IN  NUMBER,
    P_FCHA_MRA               IN  VARCHAR2,
    P_NMRO_SNSTRO            IN  NUMBER,
    P_RAM_CDGO               IN  VARCHAR2,
    P_CDGO_AMPRO             IN  VARCHAR2,
    P_CNCPTO_VLOR            IN  VARCHAR2,
    P_CONFIRMAR              IN  VARCHAR2,
    P_CODIGO                 OUT NUMBER,
    P_ESTADO                 OUT VARCHAR2,
    P_CATEGORIA              OUT VARCHAR2,
    P_MENSAJE                OUT VARCHAR2,
    P_REGLA                  OUT VARCHAR2
  );

END PKG_RGSTRO_SNSTROS_API;
/
