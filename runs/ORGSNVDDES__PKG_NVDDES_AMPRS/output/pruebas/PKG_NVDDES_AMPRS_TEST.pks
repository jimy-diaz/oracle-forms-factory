CREATE OR REPLACE PACKAGE PKG_NVDDES_AMPRS_TEST AS
  --%suite(Pruebas derivadas de las reglas de PKG_NVDDES_AMPRS)

  --%test(TC OP PRC_AUMENTAR_VALOR en PRC_AUMENTAR_VALOR  camino_feliz  Aumento de valor asegurado  novedad 04  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_AUMENTAR_VALOR)
  PROCEDURE t_0001;

  --%test(TC OP PRC_CAMBIAR_INMUEBLE en PRC_CAMBIAR_INMUEBLE  camino_feliz  Cambio de inmueble  novedad 07  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_CAMBIAR_INMUEBLE)
  PROCEDURE t_0002;

  --%test(TC OP PRC_CEDER_CONTRATO en PRC_CEDER_CONTRATO  camino_feliz  Cesion de contrato a otra poliza  novedad 06  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_CEDER_CONTRATO)
  PROCEDURE t_0003;

  --%test(TC OP PRC_CONSULTAR_SOLICITUD en PRC_CONSULTAR_SOLICITUD  camino_feliz  Consulta de la solicitud  DESPLEGAR_DATOS   No escribe ni hace COMMIT  Nunca pro)
  PROCEDURE t_0004;

  --%test(TC OP PRC_CONSULTAR_VALORES_AMPARO en PRC_CONSULTAR_VALORES_AMPARO  camino_feliz  Valores de un amparo  bloque RAV   No escribe )
  PROCEDURE t_0005;

  --%test(TC OP PRC_DEVOLVER_PRIMAS en PRC_DEVOLVER_PRIMAS  camino_feliz  Devolucion de primas de un amparo  novedad 09  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_DEVOLVER_PRIMAS)
  PROCEDURE t_0006;

  --%test(TC OP PRC_DEVOLVER_PRIMAS_POLIZA en PRC_DEVOLVER_PRIMAS_POLIZA  camino_feliz  Devolucion de primas por poliza  novedad 10  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_DEVOLVER_PRIMAS_POLIZA)
  PROCEDURE t_0007;

  --%test(TC OP PRC_INGRESAR_DIRECCION_RIESGO en PRC_INGRESAR_DIRECCION_RIESGO  camino_feliz  Ingreso de la direccion de riesgo  novedad 17  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_INGRESAR_DIRECCION_RIESGO)
  PROCEDURE t_0008;

  --%test(TC OP PRC_INGRESAR_SEGURO en PRC_INGRESAR_SEGURO  camino_feliz  Ingreso al seguro  novedad 01   COMMIT con P_CONFIRMAR  ROLLBACK ante error )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_INGRESAR_SEGURO)
  PROCEDURE t_0009;

  --%test(TC OP PRC_MODIFICAR_DATOS en PRC_MODIFICAR_DATOS  camino_feliz  Modificacion de datos del inmueble  novedad 03  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_MODIFICAR_DATOS)
  PROCEDURE t_0010;

  --%test(TC OP PRC_REINGRESAR_SEGURO en PRC_REINGRESAR_SEGURO  camino_feliz  Reingreso al seguro  novedad 05   Operacion con COMMIT interno de PRC_REINGRESO_)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_REINGRESAR_SEGURO)
  PROCEDURE t_0011;

  --%test(TC OP PRC_RELIQUIDAR_TASA en PRC_RELIQUIDAR_TASA  camino_feliz  Reliquidacion con nueva tasa  Operacion con COMMIT o ROLLBACK interno de ACTUALI)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_RELIQUIDAR_TASA)
  PROCEDURE t_0012;

  --%test(TC OP PRC_RETIRAR_CUOTA en PRC_RETIRAR_CUOTA  camino_feliz  Retiro de la cuota de administracion  novedad 15  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_RETIRAR_CUOTA)
  PROCEDURE t_0013;

  --%test(TC OP PRC_RETIRAR_SEGURO en PRC_RETIRAR_SEGURO  camino_feliz  Retiro del seguro o de un amparo adicional  novedad 02  )
  --%disabled(Falta el escenario de datos: TC-OP-PRC_RETIRAR_SEGURO)
  PROCEDURE t_0014;

  --%test(TC RN 001 1 en PRC_AUMENTAR_VALOR  negativo  Con P_CODIGO_MODULO    3   Indemnizaci n  se deshabilitan en el radio CONTROL NO)
  --%disabled(Falta el escenario de datos: TC-RN-001-1)
  PROCEDURE t_0015;

  --%test(TC RN 008 1 en PRC_INGRESAR_SEGURO  comportamiento  Para destino Comercial   C   al crear DATOS_CONTRATOS se leen de PRMTROS  PAR_CD)
  --%disabled(Falta el escenario de datos: TC-RN-008-1)
  PROCEDURE t_0016;

  --%test(TC RN 022 1 en PRC_CEDER_CONTRATO  negativo  Req  17094  al cerrar la cesi n sin mensaje  si la p liza actual  SES_NMRO_PLZA )
  --%disabled(Falta el escenario de datos: TC-RN-022-1)
  PROCEDURE t_0017;

  --%test(TC RN 026 CI 1 en PRC_CAMBIAR_INMUEBLE  negativo  Si el riesgo tiene anexo de hogar  amparo con APR_TRFCION_EXTRNA    S  en RSGOS_)
  --%disabled(Falta el escenario de datos: TC-RN-026-CI-1)
  PROCEDURE t_0018;

  --%test(TC RN 026 CI 2 en PRC_CAMBIAR_INMUEBLE  negativo  Si el riesgo tiene anexo de hogar  amparo con APR_TRFCION_EXTRNA    S  en RSGOS_)
  --%disabled(Falta el escenario de datos: TC-RN-026-CI-2)
  PROCEDURE t_0019;

  --%test(TC RN NEW 09 1 en PRC_AUMENTAR_VALOR  negativo  Fecha de ingreso del canon  amparo  01    MIN RIVN_FCHA_NVDAD  de RSGOS_VGNTES_N)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-09-1)
  PROCEDURE t_0020;

  --%test(TC RN NEW 10 1 en PRC_AUMENTAR_VALOR  negativo  Fechas de aumento   ltimo REN_TPO_NVDAD    04   y de retiro del canon   ltimo  0)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-10-1)
  PROCEDURE t_0021;

  --%test(TC RN NEW 12 1 en PRC_AUMENTAR_VALOR  comportamiento  Carga del bloque RAV  lee los valores vigentes  RSGOS_VGNTES_AVLOR   VLRES_PRDCT)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-12-1)
  PROCEDURE t_0022;

  --%test(TC RN NEW 13 1 en PRC_AUMENTAR_VALOR  negativo  Para amparos que no son  01  sin valores previos  si APR_MDFCA_VLRES    S  NUEVO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-13-1)
  PROCEDURE t_0023;

  --%test(TC RN NEW 14 1 en PRC_CONSULTAR_VALORES_AMPARO  negativo  GD527 2 Cl usula Penal  amparo 13   recorre RAV  si SES_DSTNO_INMBLE    C  y nov)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-14-1)
  PROCEDURE t_0024;

  --%test(TC RN NEW 16 1 en PRC_AUMENTAR_VALOR  negativo  TRAER_FECHA  obtiene certificado y estado de PLZAS  mensajes  No se encuentra la)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-16-1)
  PROCEDURE t_0025;

  --%test(TC RN NEW 16 2 en PRC_AUMENTAR_VALOR  negativo  TRAER_FECHA  obtiene certificado y estado de PLZAS  mensajes  No se encuentra la)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-16-2)
  PROCEDURE t_0026;

  --%test(TC RN NEW 16 3 en PRC_AUMENTAR_VALOR  negativo  TRAER_FECHA  obtiene certificado y estado de PLZAS  mensajes  No se encuentra la)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-16-3)
  PROCEDURE t_0027;

  --%test(TC RN NEW 16 4 en PRC_AUMENTAR_VALOR  negativo  TRAER_FECHA  obtiene certificado y estado de PLZAS  mensajes  No se encuentra la)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-16-4)
  PROCEDURE t_0028;

  --%test(TC RN NEW 17 1 en PRC_RELIQUIDAR_TASA  negativo  TASAS APLICAR  con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA a)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-17-1)
  PROCEDURE t_0029;

  --%test(TC RN NEW 17 2 en PRC_RELIQUIDAR_TASA  negativo  TASAS APLICAR  con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA a)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-17-2)
  PROCEDURE t_0030;

  --%test(TC RN NEW 17 3 en PRC_RELIQUIDAR_TASA  negativo  TASAS APLICAR  con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA a)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-17-3)
  PROCEDURE t_0031;

  --%test(TC RN NEW 18 1 en PRC_INGRESAR_SEGURO  comportamiento  MABO 01 2019  9614   con NOVEDADES    01  cuenta los registros RAV  v_contador  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-18-1)
  PROCEDURE t_0032;

  --%test(TC RN NEW 22 1 en PRC_AUMENTAR_VALOR  negativo  Si la p liza est  vigente   V   y la novedad no es retiro  consulta PK_TERCEROS )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-22-1)
  PROCEDURE t_0033;

  --%test(TC RN NEW 30 1 en PRC_REINGRESAR_SEGURO  negativo  Si pasa las validaciones llama PKG_DETALLE_OPERACION PRC_REINGRESO_SEGURO amparo)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-30-1)
  PROCEDURE t_0034;

  --%test(TC RN NEW 34 1 en PRC_AUMENTAR_VALOR  comportamiento  POST RECORD de RAV  con concepto  03  guarda NUEVO_VALOR en GLOBAL VALOR_RYR  co)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-34-1)
  PROCEDURE t_0035;

  --%test(TC RN NEW 35 1 en PRC_AUMENTAR_VALOR  negativo  Al validar la fecha del concepto  01   canon  se actualiza GLOBAL fecha_canon co)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-35-1)
  PROCEDURE t_0036;

  --%test(TC RN NEW 38 1 en PRC_AUMENTAR_VALOR  comportamiento  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL  N   NOVEDAD_INGRES)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-38-1)
  PROCEDURE t_0037;

  --%test(TC RN NEW 40 1 en PRC_AUMENTAR_VALOR  negativo  Tras el rechazo no bloqueante pregunta  Desea Rechazar la novedad     solo si FE)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-40-1)
  PROCEDURE t_0038;

  --%test(TC RN NEW 40 2 en PRC_AUMENTAR_VALOR  negativo  Tras el rechazo no bloqueante pregunta  Desea Rechazar la novedad     solo si FE)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-40-2)
  PROCEDURE t_0039;

  --%test(TC RN NEW 41 1 en PRC_AUMENTAR_VALOR  negativo  Certificado de la p liza en ingreso  si BUSCAR_CERTIFICADO devuelve nulo o 0 tom)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-41-1)
  PROCEDURE t_0040;

  --%test(TC RN NEW 41 2 en PRC_AUMENTAR_VALOR  negativo  Certificado de la p liza en ingreso  si BUSCAR_CERTIFICADO devuelve nulo o 0 tom)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-41-2)
  PROCEDURE t_0041;

  --%test(TC RN NEW 42 1 en PRC_AUMENTAR_VALOR  negativo  Ejecuta PKG_OPERACION PRC_NOVEDADES solicitud  p liza  clase  ramo  sucursal  co)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-42-1)
  PROCEDURE t_0042;

  --%test(TC RN NEW 42 2 en PRC_AUMENTAR_VALOR  negativo  Ejecuta PKG_OPERACION PRC_NOVEDADES solicitud  p liza  clase  ramo  sucursal  co)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-42-2)
  PROCEDURE t_0043;

  --%test(TC RN NEW 44 1 en PRC_INGRESAR_SEGURO  negativo  Para el concepto  02   cuota de administraci n  sin mensaje  busca el certificad)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-44-1)
  PROCEDURE t_0044;

  --%test(TC RN NEW 45 1 en PRC_INGRESAR_SEGURO  negativo  Sin mensaje  despu s del bucle  si GLOBAL DESTINO    SES_DSTNO_INMBLE actualiza )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-45-1)
  PROCEDURE t_0045;

  --%test(TC RN NEW 46 1 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Obtiene la ciudad principal de PRMTROS  PAR_MDLO  6   PAR_CDGO  3   sucursal y c)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-46-1)
  PROCEDURE t_0046;

  --%test(TC RN NEW 46 2 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Obtiene la ciudad principal de PRMTROS  PAR_MDLO  6   PAR_CDGO  3   sucursal y c)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-46-2)
  PROCEDURE t_0047;

  --%test(TC RN NEW 47 1 en PRC_INGRESAR_SEGURO  negativo  Registra la novedad ejecutando PRC_GRABA_NOVEDAD GLOBAL NOVEDAD_INGRESO  y  para)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-47-1)
  PROCEDURE t_0048;

  --%test(TC RN NEW 48 1 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Al validar SES_DRCCION  con amparo  01  u  11  y direcci n distinta de DIRECCION)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-48-1)
  PROCEDURE t_0049;

  --%test(TC RN NEW 48 2 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Al validar SES_DRCCION  con amparo  01  u  11  y direcci n distinta de DIRECCION)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-48-2)
  PROCEDURE t_0050;

  --%test(TC RN NEW 50 1 en PRC_AUMENTAR_VALOR  negativo  PRC_GRABA_NOVEDAD con novedad  01  o  05   recorre RAV desde el primer registro )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-50-1)
  PROCEDURE t_0051;

  --%test(TC RN NEW 51 1 en PRC_AUMENTAR_VALOR  negativo  PRC_GRABA_NOVEDAD con novedad  02   04   06  o  07   por cada registro RAV donde)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-51-1)
  PROCEDURE t_0052;

  --%test(TC RN NEW 52 1 en PRC_AUMENTAR_VALOR  negativo  PRC_GRABA_NOVEDAD con novedad  03   09   10  o  17   inserta una sola fila en PD)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-52-1)
  PROCEDURE t_0053;

  --%test(TC RN NEW 54 1 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-1)
  PROCEDURE t_0054;

  --%test(TC RN NEW 54 2 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-2)
  PROCEDURE t_0055;

  --%test(TC RN NEW 54 3 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-3)
  PROCEDURE t_0056;

  --%test(TC RN NEW 54 4 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-4)
  PROCEDURE t_0057;

  --%test(TC RN NEW 54 5 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-5)
  PROCEDURE t_0058;

  --%test(TC RN NEW 54 6 en PRC_AUMENTAR_VALOR  negativo  Retiro del amparo b sico   01    recorre TODOS los amparos del ramo en orden des)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-54-6)
  PROCEDURE t_0059;

  --%test(TC RN NEW 57 1 en PRC_RETIRAR_SEGURO  negativo  SUSPENSION llama SUSPENSION_PAGOS_RETIRO ramo  solicitud  amparo  MENSAJE  m dul)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-57-1)
  PROCEDURE t_0060;

  --%test(TC RN NEW 57 2 en PRC_RETIRAR_SEGURO  negativo  SUSPENSION llama SUSPENSION_PAGOS_RETIRO ramo  solicitud  amparo  MENSAJE  m dul)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-57-2)
  PROCEDURE t_0061;

  --%test(TC RN NEW 58 1 en PRC_RETIRAR_SEGURO  negativo  DEVOLUCION  se invoca en RETIRO_SEGURO tras cada amparo con GLOBAL PERIODO y cer)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-58-1)
  PROCEDURE t_0062;

  --%test(TC RN NEW 59 1 en PRC_RETIRAR_SEGURO  negativo  VALIDA_RETIRO  cuando el retiro dej  la solicitud sin amparo b sico  borra todos)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-59-1)
  PROCEDURE t_0063;

  --%test(TC RN NEW 61 1 en PRC_RETIRAR_CUOTA  negativo  En el retiro de cuota  tras PRC_NOVEDADES borra y reinserta el rastro en NVDDES_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-61-1)
  PROCEDURE t_0064;

  --%test(TC RN NEW 63 1 en PRC_CAMBIAR_INMUEBLE  negativo  CAMBIO_DIRECCION  fecha   TRUNC FECHA_NVDAD    hora actual  llama INMUEBLE solic)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-63-1)
  PROCEDURE t_0065;

  --%test(TC RN NEW 65 1 en PRC_AUMENTAR_VALOR  negativo  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-1)
  PROCEDURE t_0066;

  --%test(TC RN NEW 65 2 en PRC_AUMENTAR_VALOR  negativo  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-2)
  PROCEDURE t_0067;

  --%test(TC RN NEW 65 3 en PRC_AUMENTAR_VALOR  negativo  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-3)
  PROCEDURE t_0068;

  --%test(TC RN NEW 65 4 en PRC_AUMENTAR_VALOR  negativo  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-4)
  PROCEDURE t_0069;

  --%test(TC RN NEW 65 5 en PRC_AUMENTAR_VALOR  negativo  Para cada registro RAV llama PKG_OPERACION PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-65-5)
  PROCEDURE t_0070;

  --%test(TC RN NEW 66 1 en PRC_AUMENTAR_VALOR  negativo  Ejecuta PKG_OPERACION PRC_NOVEDADES con NOVEDAD_AUMENTO  valor anterior RVL_VLOR)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-66-1)
  PROCEDURE t_0071;

  --%test(TC RN NEW 66 2 en PRC_AUMENTAR_VALOR  negativo  Ejecuta PKG_OPERACION PRC_NOVEDADES con NOVEDAD_AUMENTO  valor anterior RVL_VLOR)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-66-2)
  PROCEDURE t_0072;

  --%test(TC RN NEW 67 1 en PRC_AUMENTAR_VALOR  negativo  En m dulo  3  tras validar el siniestro  FECHA   primer d a del GLOBAL PERIODO  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-67-1)
  PROCEDURE t_0073;

  --%test(TC RN NEW 67 2 en PRC_AUMENTAR_VALOR  negativo  En m dulo  3  tras validar el siniestro  FECHA   primer d a del GLOBAL PERIODO  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-67-2)
  PROCEDURE t_0074;

  --%test(TC RN NEW 69 1 en PRC_AUMENTAR_VALOR  negativo  Por cada registro RAV  cambio de inmueble  llama PRC_VALIDA_MANUAL con NOVEDAD_C)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-1)
  PROCEDURE t_0075;

  --%test(TC RN NEW 69 2 en PRC_AUMENTAR_VALOR  negativo  Por cada registro RAV  cambio de inmueble  llama PRC_VALIDA_MANUAL con NOVEDAD_C)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-2)
  PROCEDURE t_0076;

  --%test(TC RN NEW 69 3 en PRC_AUMENTAR_VALOR  negativo  Por cada registro RAV  cambio de inmueble  llama PRC_VALIDA_MANUAL con NOVEDAD_C)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-3)
  PROCEDURE t_0077;

  --%test(TC RN NEW 69 4 en PRC_AUMENTAR_VALOR  negativo  Por cada registro RAV  cambio de inmueble  llama PRC_VALIDA_MANUAL con NOVEDAD_C)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-4)
  PROCEDURE t_0078;

  --%test(TC RN NEW 69 5 en PRC_AUMENTAR_VALOR  negativo  Por cada registro RAV  cambio de inmueble  llama PRC_VALIDA_MANUAL con NOVEDAD_C)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-69-5)
  PROCEDURE t_0079;

  --%test(TC RN NEW 70 1 en PRC_AUMENTAR_VALOR  negativo  Tras los valores  retira los amparos adicionales del ramo  APR_TPO_AMPRO    A  y)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-70-1)
  PROCEDURE t_0080;

  --%test(TC RN NEW 70 2 en PRC_AUMENTAR_VALOR  negativo  Tras los valores  retira los amparos adicionales del ramo  APR_TPO_AMPRO    A  y)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-70-2)
  PROCEDURE t_0081;

  --%test(TC RN NEW 70 3 en PRC_AUMENTAR_VALOR  negativo  Tras los valores  retira los amparos adicionales del ramo  APR_TPO_AMPRO    A  y)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-70-3)
  PROCEDURE t_0082;

  --%test(TC RN NEW 70 4 en PRC_AUMENTAR_VALOR  negativo  Tras los valores  retira los amparos adicionales del ramo  APR_TPO_AMPRO    A  y)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-70-4)
  PROCEDURE t_0083;

  --%test(TC RN NEW 71 1 en PRC_CAMBIAR_INMUEBLE  negativo  Al final llama INMUEBLE solicitud  fecha con hora  ciudad  direcci n  tel fono  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-71-1)
  PROCEDURE t_0084;

  --%test(TC RN NEW 74 1 en PRC_CEDER_CONTRATO  negativo  Mantis 52546  GGM 10 02 2017   cuenta registros en RSGOS_VGNTES_CNTRTOS y DTLLE_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-74-1)
  PROCEDURE t_0085;

  --%test(TC RN NEW 74 2 en PRC_CEDER_CONTRATO  negativo  Mantis 52546  GGM 10 02 2017   cuenta registros en RSGOS_VGNTES_CNTRTOS y DTLLE_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-74-2)
  PROCEDURE t_0086;

  --%test(TC RN NEW 75 1 en PRC_CEDER_CONTRATO  negativo  GD 514  SPPC 23 09 2021   copia los  ltimos l mites de indemnizaci n   I   y de )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-75-1)
  PROCEDURE t_0087;

  --%test(TC RN NEW 77 1 en PRC_CEDER_CONTRATO  negativo  PRC_VALIDA_ORDEN siniestro  determina si existe otra suspensi n no levantada dis)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-77-1)
  PROCEDURE t_0088;

  --%test(TC RN NEW 77 2 en PRC_CEDER_CONTRATO  negativo  PRC_VALIDA_ORDEN siniestro  determina si existe otra suspensi n no levantada dis)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-77-2)
  PROCEDURE t_0089;

  --%test(TC RN NEW 78 1 en PRC_CEDER_CONTRATO  negativo  Si no hay otra suspensi n  EXISTE     S   y el mes del retiro del b sico no es e)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-78-1)
  PROCEDURE t_0090;

  --%test(TC RN NEW 80 1 en PRC_CEDER_CONTRATO  negativo  Ingreso del b sico en la nueva p liza  la fecha es la de ingreso del riesgo  fec)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-80-1)
  PROCEDURE t_0091;

  --%test(TC RN NEW 80 2 en PRC_CEDER_CONTRATO  negativo  Ingreso del b sico en la nueva p liza  la fecha es la de ingreso del riesgo  fec)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-80-2)
  PROCEDURE t_0092;

  --%test(TC RN NEW 80 3 en PRC_CEDER_CONTRATO  negativo  Ingreso del b sico en la nueva p liza  la fecha es la de ingreso del riesgo  fec)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-80-3)
  PROCEDURE t_0093;

  --%test(TC RN NEW 81 1 en PRC_CEDER_CONTRATO  negativo  CESION_CON  obtiene el IVA vigente de PRMTROS  PAR_CDGO  4   PAR_MDLO  6   PAR_V)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-81-1)
  PROCEDURE t_0094;

  --%test(TC RN NEW 81 2 en PRC_CEDER_CONTRATO  negativo  CESION_CON  obtiene el IVA vigente de PRMTROS  PAR_CDGO  4   PAR_MDLO  6   PAR_V)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-81-2)
  PROCEDURE t_0095;

  --%test(TC RN NEW 81 3 en PRC_CEDER_CONTRATO  negativo  CESION_CON  obtiene el IVA vigente de PRMTROS  PAR_CDGO  4   PAR_MDLO  6   PAR_V)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-81-3)
  PROCEDURE t_0096;

  --%test(TC RN NEW 82 1 en PRC_CEDER_CONTRATO  negativo  CESION_CON registra la novedad de cesi n  UPDATE RSGOS_VGNTES_NVDDES sumando RET)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-82-1)
  PROCEDURE t_0097;

  --%test(TC RN NEW 83 1 en PRC_CEDER_CONTRATO  comportamiento  COBRO  cobra primas desde el retiro hasta el mes anterior al siguiente cobro  so)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-83-1)
  PROCEDURE t_0098;

  --%test(TC RN NEW 84 1 en PRC_CEDER_CONTRATO  negativo  Ingreso de amparos adicionales vigentes  APR_ESTDO_AMPRO    V   tipo  A   en la )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-84-1)
  PROCEDURE t_0099;

  --%test(TC RN NEW 84 2 en PRC_CEDER_CONTRATO  negativo  Ingreso de amparos adicionales vigentes  APR_ESTDO_AMPRO    V   tipo  A   en la )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-84-2)
  PROCEDURE t_0100;

  --%test(TC RN NEW 84 3 en PRC_CEDER_CONTRATO  negativo  Ingreso de amparos adicionales vigentes  APR_ESTDO_AMPRO    V   tipo  A   en la )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-84-3)
  PROCEDURE t_0101;

  --%test(TC RN NEW 84 4 en PRC_CEDER_CONTRATO  negativo  Ingreso de amparos adicionales vigentes  APR_ESTDO_AMPRO    V   tipo  A   en la )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-84-4)
  PROCEDURE t_0102;

  --%test(TC RN NEW 85 1 en PRC_CEDER_CONTRATO  negativo  INGRESA_CUOTAS_AMPARO copia a la nueva p liza las cuotas  REN_TPO_NVDAD    11   )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-85-1)
  PROCEDURE t_0103;

  --%test(TC RN NEW 86 1 en PRC_CEDER_CONTRATO  negativo  Cierre de la cesi n  actualiza SLCTDES_ESTDIOS SES_NMRO_PLZA a la nueva p liza  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-86-1)
  PROCEDURE t_0104;

  --%test(TC RN NEW 88 1 en PRC_DEVOLVER_PRIMAS  negativo  DEVOLUCION_PRIMAS  si VALIDAR_DEVOLUCION    S    la raz n de la devoluci n   RAZ)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-88-1)
  PROCEDURE t_0105;

  --%test(TC RN NEW 88 2 en PRC_DEVOLVER_PRIMAS  negativo  DEVOLUCION_PRIMAS  si VALIDAR_DEVOLUCION    S    la raz n de la devoluci n   RAZ)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-88-2)
  PROCEDURE t_0106;

  --%test(TC RN NEW 89 1 en PRC_DEVOLVER_PRIMAS_POLIZA  negativo  DEVOLUCION_PRIMAS_POLIZA  si VALIDAR_DEVOLUCION  DEVOLUCION_POL     S    exige  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-89-1)
  PROCEDURE t_0107;

  --%test(TC RN NEW 89 2 en PRC_DEVOLVER_PRIMAS_POLIZA  negativo  DEVOLUCION_PRIMAS_POLIZA  si VALIDAR_DEVOLUCION  DEVOLUCION_POL     S    exige  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-89-2)
  PROCEDURE t_0108;

  --%test(TC RN NEW 91 1 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Commit impl cito del bloque DIR  tabla base DIRECCIONES filtrada por DI_TPO_DRCC)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-91-1)
  PROCEDURE t_0109;

  --%test(TC RN NEW 92 1 en PRC_INGRESAR_SEGURO  negativo  Commit impl cito del bloque DIR  el permiso UPDATE est  habilitado sobre DIRECCI)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-92-1)
  PROCEDURE t_0110;

  --%test(TC RN 002 1 en PRC_AUMENTAR_VALOR  negativo  Si TIPO_POLIZA    I  se muestra error que levanta  Como la consulta anterior fil)
  --%disabled(Falta el escenario de datos: TC-RN-002-1)
  PROCEDURE t_0111;

  --%test(TC RN 003 1 en PRC_AUMENTAR_VALOR  negativo  Si el tipo de riesgo de la p liza es  CUM   Garant a 820  se muestra error que l)
  --%disabled(Falta el escenario de datos: TC-RN-003-1)
  PROCEDURE t_0112;

  --%test(TC RN 004 1 en PRC_AUMENTAR_VALOR  negativo  Mantis 75660  GGM 11 06 2019   si la p liza de la solicitud pertenece al NIT 860)
  --%disabled(Falta el escenario de datos: TC-RN-004-1)
  PROCEDURE t_0113;

  --%test(TC RN 005 1 en PRC_AUMENTAR_VALOR  negativo  Si no hay direcci n de riesgo   R    ni  E   ni por ARRNDTRIOS  con NOVEDADES   )
  --%disabled(Falta el escenario de datos: TC-RN-005-1)
  PROCEDURE t_0114;

  --%test(TC RN 006 1 en PRC_INGRESAR_SEGURO  negativo  En KEY COMMIT con NOVEDADES    01  recorre RAV desde el primer registro  si la f)
  --%disabled(Falta el escenario de datos: TC-RN-006-1)
  PROCEDURE t_0115;

  --%test(TC RN 007 1 en PRC_INGRESAR_SEGURO  negativo  PRC_VALIDA_FECHA  Mantis 55289   si la solicitud ya tiene seguro  TIENE_SEGURO  )
  --%disabled(Falta el escenario de datos: TC-RN-007-1)
  PROCEDURE t_0116;

  --%test(TC RN 010 1 en PRC_CAMBIAR_INMUEBLE  negativo  En CAMBIO_INMUEBLE  para cada registro con RVL_VLOR    NUEVO_VALOR  desde el seg)
  --%disabled(Falta el escenario de datos: TC-RN-010-1)
  PROCEDURE t_0117;

  --%test(TC RN 011 1 en PRC_AUMENTAR_VALOR  negativo  Sin novedad jur dica y concepto  01   si NUEVO_VALOR   RVL_VLOR   RVL_VLOR 40 10)
  --%disabled(Falta el escenario de datos: TC-RN-011-1)
  PROCEDURE t_0118;

  --%test(TC RN 012 1 en PRC_AUMENTAR_VALOR  negativo  Al terminar el bucle sin mensaje  si V_AUMENTO    S  registra PRC_GRABA_NOVEDAD )
  --%disabled(Falta el escenario de datos: TC-RN-012-1)
  PROCEDURE t_0119;

  --%test(TC RN 012 2 en PRC_AUMENTAR_VALOR  negativo  Al terminar el bucle sin mensaje  si V_AUMENTO    S  registra PRC_GRABA_NOVEDAD )
  --%disabled(Falta el escenario de datos: TC-RN-012-2)
  PROCEDURE t_0120;

  --%test(TC RN 013 1 en PRC_AUMENTAR_VALOR  negativo  En m dulo  3   Indemnizaci n  tras PR_CORREGIR_LIQUIDACION busca el  ltimo sinie)
  --%disabled(Falta el escenario de datos: TC-RN-013-1)
  PROCEDURE t_0121;

  --%test(TC RN 013 2 en PRC_AUMENTAR_VALOR  negativo  En m dulo  3   Indemnizaci n  tras PR_CORREGIR_LIQUIDACION busca el  ltimo sinie)
  --%disabled(Falta el escenario de datos: TC-RN-013-2)
  PROCEDURE t_0122;

  --%test(TC RN 014 1 en PRC_AUMENTAR_VALOR  negativo  El cat logo dice que solo desde el amparo b sico  01  se puede reingresar  unida)
  --%disabled(Falta el escenario de datos: TC-RN-014-1)
  PROCEDURE t_0123;

  --%test(TC RN 015 1 en PRC_INGRESAR_SEGURO  negativo  VALIDAR_SEGURO consulta RSGOS_VGNTES_AMPRO por solicitud y amparo  si ya existe )
  --%disabled(Falta el escenario de datos: TC-RN-015-1)
  PROCEDURE t_0124;

  --%test(TC RN 017 1 en PRC_CEDER_CONTRATO  negativo  POL NUEVA_AGENCIA  si no es nula   la p liza destino no puede ser igual a la p l)
  --%disabled(Falta el escenario de datos: TC-RN-017-1)
  PROCEDURE t_0125;

  --%test(TC RN 018 1 en PRC_CEDER_CONTRATO  negativo  La p liza destino se consulta en PLZAS  nombre con PK_TERCEROS F_NOMBRES  estado)
  --%disabled(Falta el escenario de datos: TC-RN-018-1)
  PROCEDURE t_0126;

  --%test(TC RN 018 2 en PRC_CEDER_CONTRATO  negativo  La p liza destino se consulta en PLZAS  nombre con PK_TERCEROS F_NOMBRES  estado)
  --%disabled(Falta el escenario de datos: TC-RN-018-2)
  PROCEDURE t_0127;

  --%test(TC RN 019 1 en PRC_CEDER_CONTRATO  negativo  En APLICAR_CESION se lee la fecha del  ltimo retiro  REN_TPO_NVDAD   NOVEDAD_RET)
  --%disabled(Falta el escenario de datos: TC-RN-019-1)
  PROCEDURE t_0128;

  --%test(TC RN 020 1 en PRC_CEDER_CONTRATO  negativo  Mantis 58027  se calcula el primer d a del mes de expedici n de la p liza destin)
  --%disabled(Falta el escenario de datos: TC-RN-020-1)
  PROCEDURE t_0129;

  --%test(TC RN 021 1 en PRC_CEDER_CONTRATO  negativo  Mantis 42469  GGM 27 01 2016   aunque exista el retiro en la p liza anterior  la)
  --%disabled(Falta el escenario de datos: TC-RN-021-1)
  PROCEDURE t_0130;

  --%test(TC RN 023 1 en PRC_CAMBIAR_INMUEBLE  negativo  El cambio de inmueble solo puede realizarse para el amparo b sico  01  )
  --%disabled(Falta el escenario de datos: TC-RN-023-1)
  PROCEDURE t_0131;

  --%test(TC RN 024 1 en PRC_CAMBIAR_INMUEBLE  negativo  El valor asegurado  NUEVO_VALOR del registro actual de RAV  no puede ser cero  e)
  --%disabled(Falta el escenario de datos: TC-RN-024-1)
  PROCEDURE t_0132;

  --%test(TC RN 025 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC APLICAR  la direcci n del nuevo inmueble es obligatoria  si falta  error sin)
  --%disabled(Falta el escenario de datos: TC-RN-025-1)
  PROCEDURE t_0133;

  --%test(TC RN 026 DIR 1 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  PRE INSERT de DIR  si el riesgo tiene amparo con APR_TRFCION_EXTRNA    S  en RSG)
  --%disabled(Falta el escenario de datos: TC-RN-026-DIR-1)
  PROCEDURE t_0134;

  --%test(TC RN 027 1 en PRC_DEVOLVER_PRIMAS  negativo  Con amparo  13   Cl usula Penal  GD527 128  07 02 2023  la devoluci n no puede s)
  --%disabled(Falta el escenario de datos: TC-RN-027-1)
  PROCEDURE t_0135;

  --%test(TC RN 028 1 en PRC_DEVOLVER_PRIMAS  negativo  La prima neta de referencia sale de RSGOS_VGNTES_AVLOR RVL_PRIMA_NETA  amparo  c)
  --%disabled(Falta el escenario de datos: TC-RN-028-1)
  PROCEDURE t_0136;

  --%test(TC RN 029 1 en PRC_DEVOLVER_PRIMAS  negativo  La fecha de ingreso del amparo 13 se toma de RSGOS_VGNTES_NVDDES  RIVN_TPO_NVDAD)
  --%disabled(Falta el escenario de datos: TC-RN-029-1)
  PROCEDURE t_0137;

  --%test(TC RN 030 1 en PRC_DEVOLVER_PRIMAS  negativo  Cuenta siniestros de la solicitud con el amparo 13 en AVSOS_SNSTROS   AMPROS_SNS)
  --%disabled(Falta el escenario de datos: TC-RN-030-1)
  PROCEDURE t_0138;

  --%test(TC RN 031 1 en PRC_DEVOLVER_PRIMAS  negativo  El amparo de cl usula penal debe estar retirado  FECHA_RETIRO_SEG solicitud  p l)
  --%disabled(Falta el escenario de datos: TC-RN-031-1)
  PROCEDURE t_0139;

  --%test(TC RN 032 1 en PRC_AUMENTAR_VALOR  negativo  La fecha de novedad es obligatoria  se muestra error que levanta )
  --%disabled(Falta el escenario de datos: TC-RN-032-1)
  PROCEDURE t_0140;

  --%test(TC RN 033 1 en PRC_AUMENTAR_VALOR  negativo  Si SES_FCHA_INGRSO no es nulo  la fecha de novedad no puede ser menor a la fecha)
  --%disabled(Falta el escenario de datos: TC-RN-033-1)
  PROCEDURE t_0141;

  --%test(TC RN 034 1 en PRC_AUMENTAR_VALOR  negativo  Si SES_FCHA_INGRSO es nulo y el concepto no es  01   con GLOBAL fecha_canon no n)
  --%disabled(Falta el escenario de datos: TC-RN-034-1)
  PROCEDURE t_0142;

  --%test(TC RN 035 1 en PRC_AUMENTAR_VALOR  negativo  El d a de la fecha de novedad debe ser 01  El d a se obtiene con SUBSTR TO_CHAR )
  --%disabled(Falta el escenario de datos: TC-RN-035-1)
  PROCEDURE t_0143;

  --%test(TC RN 036 1 en PRC_AUMENTAR_VALOR  negativo  El a o de la fecha no puede ser menor que el a o actual menos 1 )
  --%disabled(Falta el escenario de datos: TC-RN-036-1)
  PROCEDURE t_0144;

  --%test(TC RN 037 1 en PRC_AUMENTAR_VALOR  negativo  El a o mes de la fecha no puede ser mayor al a o mes del mes siguiente al actual)
  --%disabled(Falta el escenario de datos: TC-RN-037-1)
  PROCEDURE t_0145;

  --%test(TC RN 038 1 en PRC_AUMENTAR_VALOR  negativo  La fecha no puede ser anterior a SYSDATE menos 12 meses  El mensaje incluye el c)
  --%disabled(Falta el escenario de datos: TC-RN-038-1)
  PROCEDURE t_0146;

  --%test(TC RN 039 1 en PRC_AUMENTAR_VALOR  negativo  Si la solicitud existe en RSGOS_VGNTES  en ingreso  01  con concepto  02   cuota)
  --%disabled(Falta el escenario de datos: TC-RN-039-1)
  PROCEDURE t_0147;

  --%test(TC RN 040 DIR 1 en PRC_CAMBIAR_INMUEBLE  negativo  DIR DI_ESTRTO  si no es nulo debe estar en 1  7  DIR DI_AREA tambi n revalida el)
  --%disabled(Falta el escenario de datos: TC-RN-040-DIR-1)
  PROCEDURE t_0148;

  --%test(TC RN 040 DRC 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC ESTRATO_INMBLE  si no es nulo debe estar en 1  7  DRC DI_AREA tambi n revali)
  --%disabled(Falta el escenario de datos: TC-RN-040-DRC-1)
  PROCEDURE t_0149;

  --%test(TC RN 040 DRC2 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC2 ESTRATO  si no es nulo debe estar en 1  7  DRC2 DI_AREA tambi n revalida el)
  --%disabled(Falta el escenario de datos: TC-RN-040-DRC2-1)
  PROCEDURE t_0150;

  --%test(TC RN 040 SES 1 en PRC_CAMBIAR_INMUEBLE  negativo  SES ESTRTO  si no es nulo debe estar en 1  7 )
  --%disabled(Falta el escenario de datos: TC-RN-040-SES-1)
  PROCEDURE t_0151;

  --%test(TC RN 041 DIR 1 en PRC_CAMBIAR_INMUEBLE  negativo  DIR DI_AREA  si no es nulo debe estar entre 1 y 400 m  )
  --%disabled(Falta el escenario de datos: TC-RN-041-DIR-1)
  PROCEDURE t_0152;

  --%test(TC RN 041 DRC 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC DI_AREA  si no es nulo debe estar entre 1 y 400 m  )
  --%disabled(Falta el escenario de datos: TC-RN-041-DRC-1)
  PROCEDURE t_0153;

  --%test(TC RN 041 DRC2 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC2 DI_AREA  si no es nulo debe estar entre 1 y 400 m  )
  --%disabled(Falta el escenario de datos: TC-RN-041-DRC2-1)
  PROCEDURE t_0154;

  --%test(TC RN 041 SES 1 en PRC_CAMBIAR_INMUEBLE  negativo  SES DI_AREA  si no es nulo debe estar entre 1 y 400 m   El mensaje dice  Supera )
  --%disabled(Falta el escenario de datos: TC-RN-041-SES-1)
  PROCEDURE t_0155;

  --%test(TC RN 042 DIR 1 en PRC_CAMBIAR_INMUEBLE  negativo  DIR DI_DIVPOL_CODIGO  igual que DRC  ciudad fuera de cobertura es error que leva)
  --%disabled(Falta el escenario de datos: TC-RN-042-DIR-1)
  PROCEDURE t_0156;

  --%test(TC RN 042 DIR 2 en PRC_CAMBIAR_INMUEBLE  negativo  DIR DI_DIVPOL_CODIGO  igual que DRC  ciudad fuera de cobertura es error que leva)
  --%disabled(Falta el escenario de datos: TC-RN-042-DIR-2)
  PROCEDURE t_0157;

  --%test(TC RN 042 DRC 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC DIV_PLTCA_INMBLE  si no es nula  FUN_CIUDADES_AUTORIZADAS ciudad  sucursal  )
  --%disabled(Falta el escenario de datos: TC-RN-042-DRC-1)
  PROCEDURE t_0158;

  --%test(TC RN 042 DRC 2 en PRC_CAMBIAR_INMUEBLE  negativo  DRC DIV_PLTCA_INMBLE  si no es nula  FUN_CIUDADES_AUTORIZADAS ciudad  sucursal  )
  --%disabled(Falta el escenario de datos: TC-RN-042-DRC-2)
  PROCEDURE t_0159;

  --%test(TC RN 042 DRC2 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC2 DIV_POLITICA  igual que DRC  ciudad fuera de las zonas de cobertura es erro)
  --%disabled(Falta el escenario de datos: TC-RN-042-DRC2-1)
  PROCEDURE t_0160;

  --%test(TC RN 042 DRC2 2 en PRC_CAMBIAR_INMUEBLE  negativo  DRC2 DIV_POLITICA  igual que DRC  ciudad fuera de las zonas de cobertura es erro)
  --%disabled(Falta el escenario de datos: TC-RN-042-DRC2-2)
  PROCEDURE t_0161;

  --%test(TC RN 042 SES 1 en PRC_CAMBIAR_INMUEBLE  negativo  SES DIV_PLTCA  si la ciudad no es nula  FUN_CIUDADES_AUTORIZADAS ciudad  sucursa)
  --%disabled(Falta el escenario de datos: TC-RN-042-SES-1)
  PROCEDURE t_0162;

  --%test(TC RN 042 SES 2 en PRC_CAMBIAR_INMUEBLE  negativo  SES DIV_PLTCA  si la ciudad no es nula  FUN_CIUDADES_AUTORIZADAS ciudad  sucursa)
  --%disabled(Falta el escenario de datos: TC-RN-042-SES-2)
  PROCEDURE t_0163;

  --%test(TC RN 043 DIR 1 en PRC_CAMBIAR_INMUEBLE  negativo  DIR DI_DIRECCION  misma estandarizaci n  KEY NEXT ITEM avanza a  DIR TELEFONO   )
  --%disabled(Falta el escenario de datos: TC-RN-043-DIR-1)
  PROCEDURE t_0164;

  --%test(TC RN 043 DRC 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC DIRECCION  estandariza con Pk_Terceros PRC_VALIDAR_DIRECCION  reemplaza la d)
  --%disabled(Falta el escenario de datos: TC-RN-043-DRC-1)
  PROCEDURE t_0165;

  --%test(TC RN 043 DRC2 1 en PRC_CAMBIAR_INMUEBLE  negativo  DRC2 DIRECCION  misma estandarizaci n con Pk_Terceros PRC_VALIDAR_DIRECCION  KEY)
  --%disabled(Falta el escenario de datos: TC-RN-043-DRC2-1)
  PROCEDURE t_0166;

  --%test(TC RN 043 SES 1 en PRC_CAMBIAR_INMUEBLE  negativo  SES SES_DRCCION  solo para NOVEDADES    01  y direcci n no nula se estandariza c)
  --%disabled(Falta el escenario de datos: TC-RN-043-SES-1)
  PROCEDURE t_0167;

  --%test(TC RN 044 1 en PRC_AUMENTAR_VALOR  negativo  En KEY NEXT ITEM de SLC SOLICITUD  si no se escogi  novedad se muestra error  le)
  --%disabled(Falta el escenario de datos: TC-RN-044-1)
  PROCEDURE t_0168;

  --%test(TC RN 045 1 en PRC_AUMENTAR_VALOR  negativo  Al entrar al bloque SES sin n mero de solicitud se lleva el cursor a SOLICITUD y)
  --%disabled(Falta el escenario de datos: TC-RN-045-1)
  PROCEDURE t_0169;

  --%test(TC RN 046 1 en PRC_DEVOLVER_PRIMAS_POLIZA  negativo  DEVO AGENCIA  la p liza debe existir en PLZAS con la misma compa  a y sucursal d)
  --%disabled(Falta el escenario de datos: TC-RN-046-1)
  PROCEDURE t_0170;

  --%test(TC RN 047 1 en PRC_DEVOLVER_PRIMAS  negativo  La tasa del riesgo se lee de RSGOS_VGNTES_AMPRO RVA_TSA_AMPRO  vigente  o  si no)
  --%disabled(Falta el escenario de datos: TC-RN-047-1)
  PROCEDURE t_0171;

  --%test(TC RN 047 2 en PRC_DEVOLVER_PRIMAS  negativo  La tasa del riesgo se lee de RSGOS_VGNTES_AMPRO RVA_TSA_AMPRO  vigente  o  si no)
  --%disabled(Falta el escenario de datos: TC-RN-047-2)
  PROCEDURE t_0172;

  --%test(TC RN 048 1 en PRC_DEVOLVER_PRIMAS  negativo  DEV APLICAR_DEV ejecuta primero UP_VLDAR_DVLCION_PRMAS y luego exige el valor de)
  --%disabled(Falta el escenario de datos: TC-RN-048-1)
  PROCEDURE t_0173;

  --%test(TC RN 049 1 en PRC_DEVOLVER_PRIMAS_POLIZA  negativo  DEVO APLICAR_DEV_POL exige p liza y valor de devoluci n  falta de p liza   Por f)
  --%disabled(Falta el escenario de datos: TC-RN-049-1)
  PROCEDURE t_0174;

  --%test(TC RN 049 2 en PRC_DEVOLVER_PRIMAS_POLIZA  negativo  DEVO APLICAR_DEV_POL exige p liza y valor de devoluci n  falta de p liza   Por f)
  --%disabled(Falta el escenario de datos: TC-RN-049-2)
  PROCEDURE t_0175;

  --%test(TC RN NEW 01 1 en PRC_AUMENTAR_VALOR  negativo  Tras consultar cada amparo  RVL_VLOR se habilita solo si el amparo tiene APR_MDF)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-01-1)
  PROCEDURE t_0176;

  --%test(TC RN NEW 01 2 en PRC_AUMENTAR_VALOR  negativo  Tras consultar cada amparo  RVL_VLOR se habilita solo si el amparo tiene APR_MDF)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-01-2)
  PROCEDURE t_0177;

  --%test(TC RN NEW 03 1 en PRC_AUMENTAR_VALOR  negativo  DESPLEGAR_DATOS informa si la solicitud ingres  por convenio vigente  CNV_RADICA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-03-1)
  PROCEDURE t_0178;

  --%test(TC RN NEW 04 1 en PRC_AUMENTAR_VALOR  negativo  DESPLEGAR_DATOS consulta CLSE_PLZAS  limpia los bloques RAV y SES y busca la sol)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-04-1)
  PROCEDURE t_0179;

  --%test(TC RN NEW 05 1 en PRC_AUMENTAR_VALOR  negativo  Si no hay datos en SLCTDES_ESTDIOS se busca la solicitud en RSGOS_VGNTES y luego)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-05-1)
  PROCEDURE t_0180;

  --%test(TC RN NEW 05 2 en PRC_AUMENTAR_VALOR  negativo  Si no hay datos en SLCTDES_ESTDIOS se busca la solicitud en RSGOS_VGNTES y luego)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-05-2)
  PROCEDURE t_0181;

  --%test(TC RN NEW 06 1 en PRC_AUMENTAR_VALOR  negativo  Se carga la direcci n de riesgo  DIV_PLTCA  SES_DRCCION  ESTRTO  NOM_CDAD  DI_AR)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-06-1)
  PROCEDURE t_0182;

  --%test(TC RN NEW 07 1 en PRC_AUMENTAR_VALOR  negativo  Arrendatario vigente  si NOVEDADES    01  toma GLOBAL INQUILINO  luego consulta )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-07-1)
  PROCEDURE t_0183;

  --%test(TC RN NEW 07 2 en PRC_AUMENTAR_VALOR  negativo  Arrendatario vigente  si NOVEDADES    01  toma GLOBAL INQUILINO  luego consulta )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-07-2)
  PROCEDURE t_0184;

  --%test(TC RN NEW 08 1 en PRC_AUMENTAR_VALOR  negativo  Se consulta la p liza  estado  tipo  tipo de riesgo  asistencia  restringida a l)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-08-1)
  PROCEDURE t_0185;

  --%test(TC RN NEW 11 1 en PRC_AUMENTAR_VALOR  negativo  Nombre y estado de la p liza  ESTADO_POLIZA  NOMBRE_POLIZA con PK_TERCEROS F_NOM)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-11-1)
  PROCEDURE t_0186;

  --%test(TC RN NEW 11 2 en PRC_AUMENTAR_VALOR  negativo  Nombre y estado de la p liza  ESTADO_POLIZA  NOMBRE_POLIZA con PK_TERCEROS F_NOM)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-11-2)
  PROCEDURE t_0187;

  --%test(TC RN NEW 15 1 en PRC_AUMENTAR_VALOR  negativo  Valor asegurado de hogar  AMPARO_HOGAR   el amparo con APR_TRFCION_EXTRNA    S  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-15-1)
  PROCEDURE t_0188;

  --%test(TC RN NEW 15 2 en PRC_AUMENTAR_VALOR  negativo  Valor asegurado de hogar  AMPARO_HOGAR   el amparo con APR_TRFCION_EXTRNA    S  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-15-2)
  PROCEDURE t_0189;

  --%test(TC RN NEW 19 1 en PRC_AUMENTAR_VALOR  negativo  HACER_COMMIT  invocado por KEY COMMIT  exige que el tipo de inmueble pertenezca )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-19-1)
  PROCEDURE t_0190;

  --%test(TC RN NEW 20 1 en PRC_AUMENTAR_VALOR  negativo  Para el amparo  11  con destino Comercial   C   y novedad distinta de  02   se e)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-20-1)
  PROCEDURE t_0191;

  --%test(TC RN NEW 21 1 en PRC_AUMENTAR_VALOR  negativo  Solicitud con convenio vigente  con amparo  08   Integral  y CONTROL NOVEDADES  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-21-1)
  PROCEDURE t_0192;

  --%test(TC RN NEW 21 2 en PRC_AUMENTAR_VALOR  negativo  Solicitud con convenio vigente  con amparo  08   Integral  y CONTROL NOVEDADES  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-21-2)
  PROCEDURE t_0193;

  --%test(TC RN NEW 23 1 en PRC_AUMENTAR_VALOR  negativo  Si la p liza no est  vigente   V   solo se permite la novedad de cesi n  06   qu)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-23-1)
  PROCEDURE t_0194;

  --%test(TC RN NEW 24 1 en PRC_AUMENTAR_VALOR  negativo  Los amparos  02  y  03  no admiten ninguna novedad en HACER_COMMIT  ingreso  aum)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-24-1)
  PROCEDURE t_0195;

  --%test(TC RN NEW 24 2 en PRC_AUMENTAR_VALOR  negativo  Los amparos  02  y  03  no admiten ninguna novedad en HACER_COMMIT  ingreso  aum)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-24-2)
  PROCEDURE t_0196;

  --%test(TC RN NEW 25 1 en PRC_AUMENTAR_VALOR  negativo  Ingreso  01  solo desde el m dulo  2   Operaci n   Si existe retiro previo   REN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-25-1)
  PROCEDURE t_0197;

  --%test(TC RN NEW 25 2 en PRC_AUMENTAR_VALOR  negativo  Ingreso  01  solo desde el m dulo  2   Operaci n   Si existe retiro previo   REN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-25-2)
  PROCEDURE t_0198;

  --%test(TC RN NEW 25 3 en PRC_AUMENTAR_VALOR  negativo  Ingreso  01  solo desde el m dulo  2   Operaci n   Si existe retiro previo   REN)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-25-3)
  PROCEDURE t_0199;

  --%test(TC RN NEW 26 1 en PRC_AUMENTAR_VALOR  negativo  Retiro  02  solo desde m dulo  2   Ejecuta RETIRO_SEGURO y despu s cuenta si la )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-26-1)
  PROCEDURE t_0200;

  --%test(TC RN NEW 27 1 en PRC_AUMENTAR_VALOR  negativo  Aumento  04   no permite bajar el valor asegurado a 0 salvo el concepto  02   DA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-27-1)
  PROCEDURE t_0201;

  --%test(TC RN NEW 27 2 en PRC_AUMENTAR_VALOR  negativo  Aumento  04   no permite bajar el valor asegurado a 0 salvo el concepto  02   DA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-27-2)
  PROCEDURE t_0202;

  --%test(TC RN NEW 27 3 en PRC_AUMENTAR_VALOR  negativo  Aumento  04   no permite bajar el valor asegurado a 0 salvo el concepto  02   DA)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-27-3)
  PROCEDURE t_0203;

  --%test(TC RN NEW 28 1 en PRC_AUMENTAR_VALOR  negativo  Despacho por novedad en HACER_COMMIT con restricci n de m dulo  2   Operaci n   )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-28-1)
  PROCEDURE t_0204;

  --%test(TC RN NEW 28 2 en PRC_AUMENTAR_VALOR  negativo  Despacho por novedad en HACER_COMMIT con restricci n de m dulo  2   Operaci n   )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-28-2)
  PROCEDURE t_0205;

  --%test(TC RN NEW 29 1 en PRC_REINGRESAR_SEGURO  negativo  Reingreso  05   con amparo  13  exige que haya estado asegurado  existe retiro  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-29-1)
  PROCEDURE t_0206;

  --%test(TC RN NEW 29 2 en PRC_REINGRESAR_SEGURO  negativo  Reingreso  05   con amparo  13  exige que haya estado asegurado  existe retiro  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-29-2)
  PROCEDURE t_0207;

  --%test(TC RN NEW 29 3 en PRC_REINGRESAR_SEGURO  negativo  Reingreso  05   con amparo  13  exige que haya estado asegurado  existe retiro  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-29-3)
  PROCEDURE t_0208;

  --%test(TC RN NEW 31 1 en PRC_AUMENTAR_VALOR  negativo  Modificaci n de datos  03   exige RAV RVL_VLOR    0  solicitud asegurada  y m du)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-31-1)
  PROCEDURE t_0209;

  --%test(TC RN NEW 31 2 en PRC_AUMENTAR_VALOR  negativo  Modificaci n de datos  03   exige RAV RVL_VLOR    0  solicitud asegurada  y m du)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-31-2)
  PROCEDURE t_0210;

  --%test(TC RN NEW 32 1 en PRC_INGRESAR_DIRECCION_RIESGO  negativo  Novedad 17  si ya existe direcci n de riesgo   R   por DI_SOLICITUD    ses_nmro )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-32-1)
  PROCEDURE t_0211;

  --%test(TC RN NEW 33 1 en PRC_AUMENTAR_VALOR  negativo  RAV POST QUERY y POST TEXT ITEM de RVL_CNCPTO_VLOR resuelven la descripci n del )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-33-1)
  PROCEDURE t_0212;

  --%test(TC RN NEW 36 1 en PRC_INGRESAR_SEGURO  negativo  INGRESO_SEGURO solo procesa si FECHA_NVDAD    SYSDATE   12 meses y el amparo no )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-36-1)
  PROCEDURE t_0213;

  --%test(TC RN NEW 39 1 en PRC_AUMENTAR_VALOR  negativo  Manejo del rechazo  se consulta RCHZOS_NVDDES  RCN_TPO_CDGO  RCN_DSCRPCION  por )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-39-1)
  PROCEDURE t_0214;

  --%test(TC RN NEW 39 2 en PRC_AUMENTAR_VALOR  negativo  Manejo del rechazo  se consulta RCHZOS_NVDDES  RCN_TPO_CDGO  RCN_DSCRPCION  por )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-39-2)
  PROCEDURE t_0215;

  --%test(TC RN NEW 39 3 en PRC_AUMENTAR_VALOR  negativo  Manejo del rechazo  se consulta RCHZOS_NVDDES  RCN_TPO_CDGO  RCN_DSCRPCION  por )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-39-3)
  PROCEDURE t_0216;

  --%test(TC RN NEW 53 1 en PRC_AUMENTAR_VALOR  negativo  RETIRO_SEGURO  si la novedad es sobre un amparo con novedad jur dica  NOVEDAD_JU)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-53-1)
  PROCEDURE t_0217;

  --%test(TC RN NEW 55 1 en PRC_RETIRAR_SEGURO  negativo  Retiro de un amparo que no es el b sico  para los amparos  02   03   04  no se p)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-55-1)
  PROCEDURE t_0218;

  --%test(TC RN NEW 55 2 en PRC_RETIRAR_SEGURO  negativo  Retiro de un amparo que no es el b sico  para los amparos  02   03   04  no se p)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-55-2)
  PROCEDURE t_0219;

  --%test(TC RN NEW 60 1 en PRC_RETIRAR_CUOTA  negativo  RETIRO_SEGURO_CUOTA solo act a con amparo  01   con otro amparo solo navega   Re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-1)
  PROCEDURE t_0220;

  --%test(TC RN NEW 60 2 en PRC_RETIRAR_CUOTA  negativo  RETIRO_SEGURO_CUOTA solo act a con amparo  01   con otro amparo solo navega   Re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-2)
  PROCEDURE t_0221;

  --%test(TC RN NEW 60 3 en PRC_RETIRAR_CUOTA  negativo  RETIRO_SEGURO_CUOTA solo act a con amparo  01   con otro amparo solo navega   Re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-3)
  PROCEDURE t_0222;

  --%test(TC RN NEW 60 4 en PRC_RETIRAR_CUOTA  negativo  RETIRO_SEGURO_CUOTA solo act a con amparo  01   con otro amparo solo navega   Re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-4)
  PROCEDURE t_0223;

  --%test(TC RN NEW 60 5 en PRC_RETIRAR_CUOTA  negativo  RETIRO_SEGURO_CUOTA solo act a con amparo  01   con otro amparo solo navega   Re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-60-5)
  PROCEDURE t_0224;

  --%test(TC RN NEW 62 1 en PRC_CAMBIAR_INMUEBLE  negativo  Modificaci n de datos  DRC2 APLICAR   exige direcci n  si est  vac a muestra err)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-62-1)
  PROCEDURE t_0225;

  --%test(TC RN NEW 64 1 en PRC_AUMENTAR_VALOR  negativo  AUMENTO_SEGURO  la fecha de la novedad se guarda con la hora actual  Si el NUEVO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-64-1)
  PROCEDURE t_0226;

  --%test(TC RN NEW 72 1 en PRC_CEDER_CONTRATO  negativo  POL APLICAR_CESION  la p liza destino es obligatoria  si falta  error sin levant)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-72-1)
  PROCEDURE t_0227;

  --%test(TC RN NEW 73 1 en PRC_CEDER_CONTRATO  negativo  La cesi n de contrato solo se realiza para el amparo b sico  01   con otro ampar)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-73-1)
  PROCEDURE t_0228;

  --%test(TC RN NEW 76 1 en PRC_CEDER_CONTRATO  negativo  Si la solicitud tiene novedad jur dica  siniestrada  informa que se actualizar  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-76-1)
  PROCEDURE t_0229;

  --%test(TC RN NEW 76 2 en PRC_CEDER_CONTRATO  negativo  Si la solicitud tiene novedad jur dica  siniestrada  informa que se actualizar  )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-76-2)
  PROCEDURE t_0230;

  --%test(TC RN NEW 79 1 en PRC_CEDER_CONTRATO  negativo  Tras reactivar el pago consulta LMTES_IND_RSGOS  LIR_LMTE_INDMNZCION  por solici)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-79-1)
  PROCEDURE t_0231;

  --%test(TC RN NEW 79 2 en PRC_CEDER_CONTRATO  negativo  Tras reactivar el pago consulta LMTES_IND_RSGOS  LIR_LMTE_INDMNZCION  por solici)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-79-2)
  PROCEDURE t_0232;

  --%test(TC RN NEW 87 1 en PRC_DEVOLVER_PRIMAS  negativo  VALIDAR_DEVOLUCION se invoca al validar DEV DEVOLUCION y DEVO DEVOLUCION_POL y d)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-87-1)
  PROCEDURE t_0233;

  --%test(TC RN NEW 93 1 en PRC_CAMBIAR_INMUEBLE  negativo  DIR SALIR_DIR  con direcci n y ciudad no nulas ejecuta PRC_GRABA_NOVEDAD 17   CO)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-93-1)
  PROCEDURE t_0234;

  --%test(TC RN 009 1 en PRC_INGRESAR_SEGURO  comportamiento  Si PRC_NOVEDADES no devolvi  mensaje y el amparo es 13  Cl usula Penal  se guard)
  --%disabled(Falta el escenario de datos: TC-RN-009-1)
  PROCEDURE t_0235;

  --%test(TC RN NEW 02 1 en PRC_AUMENTAR_VALOR  comportamiento  En WHEN VALIDATE ITEM de SLC SOLICITUD se calculan las banderas  TIENE_SEGURO   )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-02-1)
  PROCEDURE t_0236;

  --%test(TC RN NEW 37 1 en PRC_AUMENTAR_VALOR  comportamiento  En el ingreso  el registro de concepto  02  con NUEVO_VALOR   0 se omite  no gen)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-37-1)
  PROCEDURE t_0237;

  --%test(TC RN NEW 43 1 en PRC_AUMENTAR_VALOR  comportamiento  Con ENTRO   0 despu s de PRC_NOVEDADES llama insertar_auditoria  RSGOS_VGNTES_NV)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-43-1)
  PROCEDURE t_0238;

  --%test(TC RN NEW 49 1 en PRC_INGRESAR_SEGURO  comportamiento  POST CHANGE de SES DIV_PLTCA  SES_DRCCION  ESTRTO y DI_AREA marcan GLOBAL UPD_DI)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-49-1)
  PROCEDURE t_0239;

  --%test(TC RN NEW 56 1 en PRC_RETIRAR_SEGURO  comportamiento  Cierre del retiro  si ya no queda ninguna fila en RSGOS_VGNTES para la solicitud)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-56-1)
  PROCEDURE t_0240;

  --%test(TC RN NEW 68 1 en PRC_AUMENTAR_VALOR  comportamiento  En el aumento  cuando hubo rechazo no bloqueante y ENTRO   0  se llama insertar_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-68-1)
  PROCEDURE t_0241;

  --%test(TC RN NEW 90 1 en PRC_INGRESAR_DIRECCION_RIESGO  comportamiento  PRE INSERT de DIR asigna DI_USRIO   P_CODIGO_USUARIO y DI_FCHA_MDFCCION   SYSDAT)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-90-1)
  PROCEDURE t_0242;

END PKG_NVDDES_AMPRS_TEST;
/
