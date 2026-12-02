CREATE OR REPLACE PACKAGE PKG_LQDCN_SNSTROS_TEST AS
  --%suite(Pruebas derivadas de las reglas de PKG_LQDCN_SNSTROS)

  --%test(TC OP PRC_BORRAR_LIQUIDACION_CONCEPTO en PRC_BORRAR_LIQUIDACION_CONCEPTO  camino_feliz  Operacion publica 3  FU_BORRA_AMNTOS  FU_BORRA_LIQ  PR_BORRA_VALOR   Borra aumen)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_BORRAR_LIQUIDACION_CONCEPTO)
  PROCEDURE t_0001;

  --%test(TC OP PRC_CAMBIAR_LIQUIDACION en PRC_CAMBIAR_LIQUIDACION  camino_feliz  Operacion publica 2  PR_CAMBIA_LIQUIDACION   Cambia la liquidacion al cambiar el)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_CAMBIAR_LIQUIDACION)
  PROCEDURE t_0002;

  --%test(TC OP PRC_CAMBIAR_SEGURO en PRC_CAMBIAR_SEGURO  camino_feliz  Operacion publica 5  PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS  con la correcc)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_CAMBIAR_SEGURO)
  PROCEDURE t_0003;

  --%test(TC OP PRC_GENERAR_LIQUIDACION en PRC_GENERAR_LIQUIDACION  camino_feliz  Operacion publica 1  PR_ENVIA_LIQUIDACION   Genera la liquidacion de un concepto)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_GENERAR_LIQUIDACION)
  PROCEDURE t_0004;

  --%test(TC OP PRC_VALIDAR_CUOTA en PRC_VALIDAR_CUOTA  camino_feliz  Operacion publica 4  VALIDAR_CUOTA   Asegura el aumento 02 de cada aumento 01 de)
  --%disabled(Falta el escenario de datos: TC-OP-PRC_VALIDAR_CUOTA)
  PROCEDURE t_0005;

  --%test(TC OP PRC_VALIDAR_EDICION_CONCEPTO en PRC_VALIDAR_EDICION_CONCEPTO  camino_feliz  Operacion publica 6  solo lectura  sin COMMIT ni ROLLBACK  DA 19   Recibe el con)
  PROCEDURE t_0006;

  --%test(TC RN 095 1 en PRC_CAMBIAR_SEGURO  negativo  Si el valor avisado es menor que el valor asegurado vigente y GLOBAL ADICIONALES)
  --%disabled(Falta el escenario de datos: TC-RN-095-1)
  PROCEDURE t_0007;

  --%test(TC RN 096 1 en PRC_CAMBIAR_SEGURO  comportamiento  Si PR_CAMBIO_SEGURO no devuelve mensaje  se iguala el valor constituido y el ase)
  --%disabled(Falta el escenario de datos: TC-RN-096-1)
  PROCEDURE t_0008;

  --%test(TC RN 206 1 en PRC_CAMBIAR_SEGURO  comportamiento  La fecha de la novedad de aumento es la fecha de mora a las 12 01 06  As  se per)
  --%disabled(Falta el escenario de datos: TC-RN-206-1)
  PROCEDURE t_0009;

  --%test(TC RN 209 1 en PRC_CAMBIAR_SEGURO  comportamiento  Con rechazo no bloqueante  tipo distinto de  E   o sin rechazo  se registra la n)
  --%disabled(Falta el escenario de datos: TC-RN-209-1)
  PROCEDURE t_0010;

  --%test(TC RN 210 A 1 en PRC_CAMBIAR_SEGURO  negativo  Sin rechazo  PRC_NOVEDADES se ejecuta en un bloque cuyo WHEN OTHERS solo muestra)
  --%disabled(Falta el escenario de datos: TC-RN-210-A-1)
  PROCEDURE t_0011;

  --%test(TC RN 210 B 1 en PRC_CAMBIAR_SEGURO  negativo  Sin rechazo y sin error de PRC_NOVEDADES  si el aviso es con aumento  SNA_DSCRPC)
  --%disabled(Falta el escenario de datos: TC-RN-210-B-1)
  PROCEDURE t_0012;

  --%test(TC RN 211 1 en PRC_VALIDAR_CUOTA  negativo  Antes de guardar  por cada aumento de cuota del concepto  01  de la solicitud  s)
  --%disabled(Falta el escenario de datos: TC-RN-211-1)
  PROCEDURE t_0013;

  --%test(TC RN 214 A 1 en PRC_CAMBIAR_SEGURO  comportamiento  Por cada liquidaci n afectada  el nuevo valor diario es NUEVO_VALOR 30 y la dife)
  --%disabled(Falta el escenario de datos: TC-RN-214-A-1)
  PROCEDURE t_0014;

  --%test(TC RN 214 B 1 en PRC_CAMBIAR_SEGURO  negativo  Inserta una liquidaci n adicional  origen  A   por la diferencia diaria con INSE)
  --%disabled(Falta el escenario de datos: TC-RN-214-B-1)
  PROCEDURE t_0015;

  --%test(TC RN 214 C 1 en PRC_CAMBIAR_SEGURO  negativo  Tras insertar la liquidaci n adicional  suma la diferencia al valor original de )
  --%disabled(Falta el escenario de datos: TC-RN-214-C-1)
  PROCEDURE t_0016;

  --%test(TC RN 215 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  El tipo de liquidaci n es fijo  04  en PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDAC)
  --%disabled(Falta el escenario de datos: TC-RN-215-1)
  PROCEDURE t_0017;

  --%test(TC RN 216 A 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Si ambos per odos tienen el mismo valor se unifican en un solo per odo  DRV_VLOR)
  --%disabled(Falta el escenario de datos: TC-RN-216-A-1)
  PROCEDURE t_0018;

  --%test(TC RN 216 B 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Tras unificar per odos  PR_ENVIA_LIQUIDACION   y solo si GLOBAL VLDO    N   se r)
  --%disabled(Falta el escenario de datos: TC-RN-216-B-1)
  PROCEDURE t_0019;

  --%test(TC RN 217 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Siniestros fraccionados  pruebas de pagos anticipados  GGM 04 02 2013   si DRV_D)
  --%disabled(Falta el escenario de datos: TC-RN-217-1)
  PROCEDURE t_0020;

  --%test(TC RN 218 A 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Rama VLOR1   VLOR2  per odo  nico  VLOR1   0 y DSDE1 no nula   el valor base a l)
  --%disabled(Falta el escenario de datos: TC-RN-218-A-1)
  PROCEDURE t_0021;

  --%test(TC RN 218 B 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Rama VLOR1    VLOR2  fraccionados  Mantis 1982  GGM 11 11 2011   para el per odo)
  --%disabled(Falta el escenario de datos: TC-RN-218-B-1)
  PROCEDURE t_0022;

  --%test(TC RN 219 A 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Tarifa mensual  TAP_TPO_TSA    M    el valor diario es MENOR_VLOR   30 y la fech)
  --%disabled(Falta el escenario de datos: TC-RN-219-A-1)
  PROCEDURE t_0023;

  --%test(TC RN 219 B 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Tarifa  nica  TAP_TPO_TSA    U    DRV_FCHA_HSTA1    DRV_FCHA_DSDE1 y el valor es)
  --%disabled(Falta el escenario de datos: TC-RN-219-B-1)
  PROCEDURE t_0024;

  --%test(TC RN 220 A 1 en PRC_CAMBIAR_LIQUIDACION  negativo  D as de liquidaci n con base de mes de 30  FU_RESTA_MES30 hasta desde   Si VSN_P)
  --%disabled(Falta el escenario de datos: TC-RN-220-A-1)
  PROCEDURE t_0025;

  --%test(TC RN 220 B 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Si no hubo cambio de fecha de mora  CAMBIO_FECHA    N   y la solicitud es retira)
  --%disabled(Falta el escenario de datos: TC-RN-220-B-1)
  PROCEDURE t_0026;

  --%test(TC RN 220 C 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Si no hubo cambio de fecha de mora y no es retiro  el desde se adelanta un mes c)
  --%disabled(Falta el escenario de datos: TC-RN-220-C-1)
  PROCEDURE t_0027;

  --%test(TC RN 224 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  A o bisiesto  Mantis 42975  GGM 26 02 2015 y 26 02 2016   solo en PR_ENVIA_LIQUI)
  --%disabled(Falta el escenario de datos: TC-RN-224-1)
  PROCEDURE t_0028;

  --%test(TC RN 225 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Con valor neto positivo  la liquidaci n se registra con INSERTA_CONCEPTO_LIQUIDA)
  --%disabled(Falta el escenario de datos: TC-RN-225-1)
  PROCEDURE t_0029;

  --%test(TC RN 227 A 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  PR_CAMBIA_LIQUIDACION borra primero los valores de liquidaci n pendientes del co)
  --%disabled(Falta el escenario de datos: TC-RN-227-A-1)
  PROCEDURE t_0030;

  --%test(TC RN 227 B 1 en PRC_CAMBIAR_LIQUIDACION  negativo  PR_CAMBIA_LIQUIDACION borra los detalles de liquidaci n del siniestro y per odo )
  --%disabled(Falta el escenario de datos: TC-RN-227-B-1)
  PROCEDURE t_0031;

  --%test(TC RN 227 C 1 en PRC_CAMBIAR_LIQUIDACION  negativo  PR_CAMBIA_LIQUIDACION borra la cabecera de liquidaci n tipo  04  de la solicitud)
  --%disabled(Falta el escenario de datos: TC-RN-227-C-1)
  PROCEDURE t_0032;

  --%test(TC RN 227 D 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Despu s de borrar  PR_CAMBIA_LIQUIDACION fuerza el per odo 1 al total del avisad)
  --%disabled(Falta el escenario de datos: TC-RN-227-D-1)
  PROCEDURE t_0033;

  --%test(TC RN 229 B 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  PR_BORRA_VALOR elimina el concepto base de recuperaci n del siniestro  VSN_LQDCI)
  --%disabled(Falta el escenario de datos: TC-RN-229-B-1)
  PROCEDURE t_0034;

  --%test(TC RN 229 C 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  PR_BORRA_VALOR borra las filas de VLRES_LQDCION del concepto con detalle de liqu)
  --%disabled(Falta el escenario de datos: TC-RN-229-C-1)
  PROCEDURE t_0035;

  --%test(TC RN 229 D 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  FU_BORRA_AMNTOS borra los aumentos del concepto para ramo  siniestro y solicitud)
  --%disabled(Falta el escenario de datos: TC-RN-229-D-1)
  PROCEDURE t_0036;

  --%test(TC RN 229 E 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  FU_BORRA_LIQ borra los valores de liquidaci n del concepto  VLRES_LQDCION  que t)
  --%disabled(Falta el escenario de datos: TC-RN-229-E-1)
  PROCEDURE t_0037;

  --%test(TC RN 229 F 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  FU_BORRA_LIQ borra los detalles  LQDCNES_DTLLE tipo  04   per odo  siniestro  ra)
  --%disabled(Falta el escenario de datos: TC-RN-229-F-1)
  PROCEDURE t_0038;

  --%test(TC RN NEW 03 1 en PRC_CAMBIAR_SEGURO  comportamiento  Recalcula el valor avisado total del concepto y los acumulados de avisado del am)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-03-1)
  PROCEDURE t_0039;

  --%test(TC RN NEW 04 1 en PRC_CAMBIAR_SEGURO  comportamiento  Si el aviso es con aumento entre meses  SNA_DSCRPCION_ESTDO    A   tambi n se re)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-04-1)
  PROCEDURE t_0040;

  --%test(TC RN NEW 05 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Si el registro est  CHANGED y cambi  el valor avisado  la fecha desde del primer)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-05-1)
  PROCEDURE t_0041;

  --%test(TC RN NEW 07 1 en PRC_CAMBIAR_SEGURO  negativo  Antes de proponer el aumento se consulta el per odo con PKG_SINIESTROS FUN_CONSU)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-07-1)
  PROCEDURE t_0042;

  --%test(TC RN NEW 08 1 en PRC_CAMBIAR_SEGURO  negativo  Valida el aumento en Operaci n con PKG_OPERACION PRC_VALIDA_MANUAL  28 par metro)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-08-1)
  PROCEDURE t_0043;

  --%test(TC RN NEW 11 1 en PRC_CAMBIAR_SEGURO  negativo  CORRECCI N  en la forma el par metro OUT MENSAJE1 de PR_CAMBIO_SEGURO nunca se a)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-11-1)
  PROCEDURE t_0044;

  --%test(TC RN NEW 12 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  Correcci n de liquidaciones  la fecha de pago se obtiene con PKG_SINIESTROS FUN_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-12-1)
  PROCEDURE t_0045;

  --%test(TC RN NEW 12 2 en PRC_BORRAR_LIQUIDACION_CONCEPTO  negativo  Correcci n de liquidaciones  la fecha de pago se obtiene con PKG_SINIESTROS FUN_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-12-2)
  PROCEDURE t_0046;

  --%test(TC RN NEW 15 1 en PRC_CAMBIAR_SEGURO  comportamiento  El valor asegurado vigente  DRV_ASGRDO  de un concepto digitado se toma de RSGOS)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-15-1)
  PROCEDURE t_0047;

  --%test(TC RN NEW 17 1 en PRC_CAMBIAR_SEGURO  comportamiento  Commit impl cito del bloque VSN  tabla base VLRES_SNSTROS  permisos SEL INS UPD )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-17-1)
  PROCEDURE t_0048;

  --%test(TC RN NEW 18 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Al actualizar un concepto cuyo valor avisado cambi  respecto al previo del ampar)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-18-1)
  PROCEDURE t_0049;

  --%test(TC RN NEW 19 1 en PRC_GENERAR_LIQUIDACION  comportamiento  Al insertar un concepto  01  o  02  se genera la liquidaci n con PR_ENVIA_LIQUID)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-19-1)
  PROCEDURE t_0050;

  --%test(TC RN NEW 20 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Solo para solicitudes retiradas y fraccionadas  marca  RE OJO DAP    si no hay p)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-20-1)
  PROCEDURE t_0051;

  --%test(TC RN 094 1 en PRC_VALIDAR_EDICION_CONCEPTO  negativo  Un concepto de siniestro  S  en un registro consultado no se puede modificar  se)
  --%disabled(Falta el escenario de datos: TC-RN-094-1)
  PROCEDURE t_0052;

  --%test(TC RN 097 1 en PRC_CAMBIAR_SEGURO  negativo  Si el valor avisado es mayor o igual al asegurado solo se informa  tipo I  sin a)
  --%disabled(Falta el escenario de datos: TC-RN-097-1)
  PROCEDURE t_0053;

  --%test(TC RN 098 1 en PRC_CAMBIAR_SEGURO  negativo  En la rama de avisado    asegurado  si el avisado supera el constituido y el con)
  --%disabled(Falta el escenario de datos: TC-RN-098-1)
  PROCEDURE t_0054;

  --%test(TC RN 099 1 en PRC_CAMBIAR_SEGURO  negativo  Una recuperaci n  R  no puede ingresarse con valor avisado en cero  La misma val)
  --%disabled(Falta el escenario de datos: TC-RN-099-1)
  PROCEDURE t_0055;

  --%test(TC RN 205 1 en PRC_CAMBIAR_SEGURO  negativo  El valor avisado no puede ser cero para solicitar el aumento al seguro  raise TR)
  --%disabled(Falta el escenario de datos: TC-RN-205-1)
  PROCEDURE t_0056;

  --%test(TC RN 207 1 en PRC_CAMBIAR_SEGURO  negativo  Si PRC_VALIDA_MANUAL devuelve un c digo de rechazo  este debe existir en RCHZOS_)
  --%disabled(Falta el escenario de datos: TC-RN-207-1)
  PROCEDURE t_0057;

  --%test(TC RN 208 A 1 en PRC_CAMBIAR_SEGURO  negativo  Un rechazo de tipo  E  impide el aumento  se muestra el error con FALSE  no abor)
  --%disabled(Falta el escenario de datos: TC-RN-208-A-1)
  PROCEDURE t_0058;

  --%test(TC RN 213 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Al corregir liquidaciones  la fecha desde de la liquidaci n no puede ser menor q)
  --%disabled(Falta el escenario de datos: TC-RN-213-1)
  PROCEDURE t_0059;

  --%test(TC RN 222 1 en PRC_CAMBIAR_LIQUIDACION  negativo  En PR_ENVIA_LIQUIDACION no se liquida si el valor a liquidar  MENOR_VLOR  sin de)
  --%disabled(Falta el escenario de datos: TC-RN-222-1)
  PROCEDURE t_0060;

  --%test(TC RN 223 1 en PRC_CAMBIAR_LIQUIDACION  negativo  No se pueden liquidar m s de 60 d as en una sola liquidaci n  raise TRUE   La co)
  --%disabled(Falta el escenario de datos: TC-RN-223-1)
  PROCEDURE t_0061;

  --%test(TC RN 228 A 1 en PRC_CAMBIAR_LIQUIDACION  negativo  En PR_CAMBIA_LIQUIDACION  con valor neto positivo y antes de insertar la liquida)
  --%disabled(Falta el escenario de datos: TC-RN-228-A-1)
  PROCEDURE t_0062;

  --%test(TC RN 228 B 1 en PRC_CAMBIAR_LIQUIDACION  negativo  Igual que la regla del per odo 1  para el per odo 2 en PR_CAMBIA_LIQUIDACION  la)
  --%disabled(Falta el escenario de datos: TC-RN-228-B-1)
  PROCEDURE t_0063;

  --%test(TC RN NEW 06 1 en PRC_VALIDAR_EDICION_CONCEPTO  negativo  Modificar el valor avisado  DRV_VLOR_AVSDO  de un concepto ya registrado no est )
  --%disabled(Falta el escenario de datos: TC-RN-NEW-06-1)
  PROCEDURE t_0064;

  --%test(TC RN NEW 10 1 en PRC_CAMBIAR_SEGURO  negativo  En la rama de rechazo no bloqueante  MENSAJE se asigna a NULL antes de PRC_NOVED)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-10-1)
  PROCEDURE t_0065;

  --%test(TC RN 093 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  comportamiento  Al validar el valor avisado se consulta el tipo del concepto  S R D  en VLRES_PR)
  --%disabled(Falta el escenario de datos: TC-RN-093-1)
  PROCEDURE t_0066;

  --%test(TC RN 208 B 1 en PRC_CAMBIAR_SEGURO  comportamiento  En la rama de rechazo no bloqueante  si PRC_NOVEDADES deja ENTRO   0 se registra)
  --%disabled(Falta el escenario de datos: TC-RN-208-B-1)
  PROCEDURE t_0067;

  --%test(TC RN 229 A 1 en PRC_BORRAR_LIQUIDACION_CONCEPTO  comportamiento  Al borrar un concepto  KEY DELREC de VSN   solo si FU_BORRA_CONCEPTO_DEUDA devue)
  --%disabled(Falta el escenario de datos: TC-RN-229-A-1)
  PROCEDURE t_0068;

  --%test(TC RN NEW 01 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Guarda el valor avisado previo y los acumulados previos del concepto antes de ed)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-01-1)
  PROCEDURE t_0069;

  --%test(TC RN NEW 02 1 en PRC_CAMBIAR_SEGURO  comportamiento  La l gica de cambio de seguro y de acumulados solo se ejecuta si no es carga aut)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-02-1)
  PROCEDURE t_0070;

  --%test(TC RN NEW 09 1 en PRC_CAMBIAR_SEGURO  comportamiento  El c digo de novedad de aumento de valor asegurado es fijo  04   GLOBAL NOVEDAD_)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-09-1)
  PROCEDURE t_0071;

  --%test(TC RN NEW 13 1 en PRC_CAMBIAR_SEGURO  comportamiento  La correcci n solo aplica a canon  el cursor toma el detalle de liquidaciones de)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-13-1)
  PROCEDURE t_0072;

  --%test(TC RN NEW 14 1 en PRC_VALIDAR_CUOTA  comportamiento  KEY COMMIT invoca VALIDAR_CUOTA solo si VALIDAR_DVA devuelve  N   antes de FU_AC)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-14-1)
  PROCEDURE t_0073;

  --%test(TC RN NEW 21 1 en PRC_CAMBIAR_LIQUIDACION  comportamiento  Cada per odo se liquida solo si tiene fecha desde y valor mayor que cero  per od)
  --%disabled(Falta el escenario de datos: TC-RN-NEW-21-1)
  PROCEDURE t_0074;

END PKG_LQDCN_SNSTROS_TEST;
/
