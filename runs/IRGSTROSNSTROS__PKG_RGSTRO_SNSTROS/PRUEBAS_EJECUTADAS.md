# Pruebas ejecutadas en desarrollo: PKG_RGSTRO_SNSTROS

Generado por la fase `ejecutar_pruebas`. Cada caso termina con ROLLBACK y las operaciones que escriben se llaman con `P_CONFIRMAR => FALSE`. No se edita a mano.

- Casos: 104. OK: 104. FALLA: 0. ERROR: 0.
- Filas del usuario de prueba antes: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0}; después: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0}.

| Caso | Regla | Operación | Esperado | Obtenido | Advertencias | Resultado | Mensaje |
|---|---|---|---|---|---|---|---|
| TC-OP-PRC_CONSULTAR_SOLICITUD | None | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-HALLAZGO-D11 | RN-NEW-65 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5012,5001,5018 | OK | Consulta realizada |
| TC-RN-015-1 | RN-015 | PRC_CONSULTAR_SOLICITUD | 1004 | 1004 |  | OK | No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal |
| TC-RN-012-1 | RN-012 | PRC_CONSULTAR_SOLICITUD | 1102 | 1102 |  | OK | El siniestro ya ha sido ingresado. Existe el numero de la solicitud y la fecha de mora cre |
| TC-RN-025-1 | RN-025 | PRC_CONSULTAR_SOLICITUD | 1102 | 1102 |  | OK | El siniestro ya ha sido ingresado. Existe el numero de la solicitud y la fecha de mora cre |
| TC-RN-021-1 | RN-021 | PRC_CONSULTAR_SOLICITUD | 1010 | 1010 |  | OK | La Fecha de Aviso no Puede ser Mayor a la Fecha Actual |
| TC-RN-022-1 | RN-022 | PRC_CONSULTAR_SOLICITUD | 1012 | 1012 |  | OK | La Fecha de Mora no Puede ser menor a 6 meses |
| TC-RN-023-1 | RN-023 | PRC_CONSULTAR_SOLICITUD | 1013 | 1013 |  | OK | La Fecha de Mora no Puede ser Mayor a la Fecha de Aviso |
| TC-RN-026-1 | RN-026 | PRC_CONSULTAR_SOLICITUD | 1103 | 1103 |  | OK | Existe un siniestro con fecha de mora mas reciente 01/10/2026. No se puede grabar este sin |
| TC-RN-014-1 | RN-014 | PRC_CONSULTAR_SOLICITUD | 1003 | 1003 |  | OK | La Solicitud no ha sido Estudiada |
| TC-RN-NEW-15-1 | RN-NEW-15 | PRC_CONSULTAR_SOLICITUD | 2001 | 2001 |  | OK | Error consultando el saldo de la poliza Individual. |
| TC-ENT-CONSULTA-01 | ENTRADA | PRC_CONSULTAR_SOLICITUD | 1001 | 1001 |  | OK | Debe informar usuario, solicitud, sucursal y compania |
| TC-ENT-REGISTRO-01 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Debe informar usuario, solicitud, sucursal, compania y fecha de mora |
| TC-ENT-REGISTRO-02 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | El codigo de amparo informado no es valido |
| TC-RN-262-A-1 | RN-262-A | PRC_REGISTRAR_SINIESTRO | 1032 | 1032 |  | OK | La Causa No Existe para el Ramo |
| TC-REG-RN-025 | RN-025 | PRC_REGISTRAR_SINIESTRO | 1102 | 1102 |  | OK | Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 01/10/2026 |
| TC-RN-046-1 | RN-046 | PRC_ANULAR_SINIESTRO | 1001 | 1001 |  | OK | Debe escoger primero el siniestro que desea anular. |
| TC-RN-232-1 | RN-232 | PRC_ANULAR_SINIESTRO | 1201 | 1201 |  | OK | El siniestro no existe. |
| TC-RN-044-1 | RN-044 | PRC_ANULAR_SINIESTRO | 1106 | 1106 |  | OK | Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro. |
| TC-RN-181-1 | RN-181 | PRC_BORRAR_CONCEPTO | 1108 | 1108 |  | OK | El siniestro se encuentra Objetado, no puede borrar el concepto. |
| TC-RN-074-1 | RN-074 | PRC_CONSULTAR_SOLICITUD | 5002 | 0 | 5002,5003,5018 | OK | Consulta realizada |
| TC-RN-NEW-18-1 | RN-NEW-18 | PRC_CONSULTAR_SOLICITUD | 5003 | 0 | 5003,5018 | OK | Consulta realizada |
| TC-RN-068-1 | RN-068 | PRC_CONSULTAR_SOLICITUD | 5018 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-04-1 | RN-NEW-04 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-23-1 | RN-NEW-23 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-02-1 | RN-NEW-02 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5003,5018 | OK | Consulta realizada |
| TC-HALLAZGO-D3 | RN-NEW-72 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5002,5018 | OK | Consulta realizada |
| TC-ENT-BORRAR-01 | ENTRADA | PRC_BORRAR_CONCEPTO | 1001 | 1001 |  | OK | Debe informar usuario, solicitud, mora, siniestro, ramo, amparo y concepto |
| TC-RN-NEW-104-1 | RN-NEW-104 | PRC_BORRAR_CONCEPTO | 1036 | 1036 |  | OK | No puede borrar todos los conceptos del siniestro. Verifique |
| TC-RN-182-1 | RN-182 | PRC_BORRAR_CONCEPTO | 1109 | 1109 |  | OK | Existe un recibo de Caja o liquidacion para este concepto.. |
| TC-RN-043-1 | RN-043 | PRC_ANULAR_SINIESTRO | 1105 | 1105 |  | OK | El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular. |
| TC-RN-045-1 | RN-045 | PRC_ANULAR_SINIESTRO | 1107 | 1107 |  | OK | Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular. |
| TC-ENT-ANULAR-01 | ENTRADA | PRC_ANULAR_SINIESTRO | 1001 | 1001 |  | OK | Debe informar usuario y ramo |
| TC-RN-263-A-1 | RN-263-A | PRC_REGISTRAR_SINIESTRO | 1019 | 1019 |  | OK | Este amparo no se encuentra vigente para generar siniestro |
| TC-RN-069-1 | RN-069 | PRC_REGISTRAR_SINIESTRO | 1021 | 1021 |  | OK | El Inmueble debe estar Desocupado para Recibir este Amparo |
| TC-RN-232-2 | RN-232 | PRC_REGISTRAR_SINIESTRO | 1201 | 1201 |  | OK | El siniestro no existe. |
| TC-RN-121-1 | RN-121 | PRC_REGISTRAR_SINIESTRO | 1022 | 1022 |  | OK | El Concepto No Existe |
| TC-RN-NEW-103-1 | RN-NEW-103 | PRC_REGISTRAR_SINIESTRO | 1030 | 1030 |  | OK | El numero de periodos debe ser mayor que cero |
| TC-RN-089-1 | RN-089 | PRC_REGISTRAR_SINIESTRO | 1027 | 1027 |  | OK | La fecha desde no puede ser mayor a la fecha actual |
| TC-RN-091-B-1 | RN-091-B | PRC_REGISTRAR_SINIESTRO | 1028 | 1028 |  | OK | La fecha hasta no puede ser menor a la fecha desde |
| TC-ENT-REGISTRO-03 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Los valores y dias informados no pueden ser negativos |
| TC-ENT-REGISTRO-04 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Faltan datos del aviso: fecha de aviso, siniestro, ramo o conceptos del amparo |
| TC-ENT-REGISTRO-05 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Faltan datos del aviso: fecha de aviso, siniestro, ramo o conceptos del amparo |
| TC-ENT-REGISTRO-06 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Cada concepto debe tener codigo y valores no negativos |
| TC-HALLAZGO-D4 | RN-032 | PRC_REGISTRAR_SINIESTRO | 1022 | 1022 |  | OK | El Concepto No Existe |
| TC-HALLAZGO-D5 | RN-121 | PRC_REGISTRAR_SINIESTRO | 1022 | 1022 |  | OK | El Concepto No Existe |
| TC-RN-NEW-103-1-C01 | RN-NEW-103 | PRC_REGISTRAR_SINIESTRO | 1030 | 1030 |  | OK | El numero de periodos debe ser mayor que cero |
| TC-RN-088-1 | RN-088 | PRC_REGISTRAR_SINIESTRO | 1027 | 1027 |  | OK | La fecha desde no puede ser diferente a la fecha mora |
| TC-RN-091-B-1-C01 | RN-091-B | PRC_REGISTRAR_SINIESTRO | 1028 | 1028 |  | OK | La fecha hasta no puede ser menor a la fecha desde |
| TC-RN-236-1 | RN-236 | PRC_REGISTRAR_SINIESTRO | 1033 | 1033 |  | OK | La direccion del inmueble no ha sido ingresada. |
| TC-RN-NEW-17-1 | RN-NEW-17 | PRC_CONSULTAR_SOLICITUD | 1007 | 1007 |  | OK | El arrendatario no existe. |
| TC-RN-NEW-25-1 | RN-NEW-25 | PRC_CONSULTAR_SOLICITUD | 5019 | 0 | 5019,5001,5018 | OK | Consulta realizada |
| TC-RN-NEW-29-1 | RN-NEW-29 | PRC_CONSULTAR_SOLICITUD | 2002 | 2002 |  | OK | Error consultando si la poliza es Provisoria |
| TC-RN-NEW-53-1 | RN-NEW-53 | PRC_CONSULTAR_SOLICITUD | 5011 | 0 | 5019,5001,5011,5018 | OK | Consulta realizada |
| TC-RN-NEW-82-1 | RN-NEW-82 | PRC_CONSULTAR_SOLICITUD | 1004 | 1004 |  | OK | No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal |
| TC-RN-011-1 | RN-011 | PRC_CONSULTAR_SOLICITUD | 1002 | 1002 |  | OK | La Solicitud Es Invalida |
| TC-RN-016-1 | RN-016 | PRC_CONSULTAR_SOLICITUD | 1005 | 1005 |  | OK | La poliza Individual no se encuentra vigente. No se pueden registrar siniestros. |
| TC-RN-027-A-1 | RN-027-A | PRC_CONSULTAR_SOLICITUD | 1104 | 1104 | 5003 | OK | El rango de la fecha ya ha sido pagado en otro siniestro |
| TC-RN-115-1 | RN-115 | PRC_CONSULTAR_SOLICITUD | 5001 | 0 | 5019,5001,5018 | OK | Consulta realizada |
| TC-RN-116-A-1 | RN-116-A | PRC_CONSULTAR_SOLICITUD | 1035 | 1035 | 5019,5001 | OK | No se encontro la fecha de retiro del riesgo |
| TC-RN-NEW-21-1 | RN-NEW-21 | PRC_CONSULTAR_SOLICITUD | 5006 | 0 | 5003,5006,5018 | OK | Consulta realizada |
| TC-RN-NEW-65-1 | RN-NEW-65 | PRC_CONSULTAR_SOLICITUD | 5012 | 0 | 5001,5012,5018 | OK | Consulta realizada |
| TC-RN-NEW-08-1 | RN-NEW-08 | PRC_CONSULTAR_SOLICITUD | 5009 | 0 | 5003,5009,5018 | OK | Consulta realizada |
| TC-RN-017-1 | RN-017 | PRC_CONSULTAR_SOLICITUD | 1006 | 1006 |  | OK | No se puede registrar el siniestro, pertenece a una poliza individual que no ha cancelado  |
| TC-RN-028-B-1 | RN-028-B | PRC_CONSULTAR_SOLICITUD | 1009 | 1009 |  | OK | La Poliza esta Anulada no puede ingresar el siniestro. Verifique con Emision |
| TC-RN-029-B-1 | RN-029-B | PRC_CONSULTAR_SOLICITUD | 1011 | 1011 |  | OK | La fecha de terminacion de la vigencia de la poliza es : 01/02/2204 |
| TC-RN-073-1 | RN-073 | PRC_CONSULTAR_SOLICITUD | 1003 | 1003 |  | OK | La Solicitud no ha sido Estudiada |
| TC-RN-NEW-14-1 | RN-NEW-14 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-16-1 | RN-NEW-16 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-01-1 | RN-NEW-01 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-051-A-1 | RN-051-A | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-051-B-1 | RN-051-B | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5019,5001,5011,5018 | OK | Consulta realizada |
| TC-RN-052-1 | RN-052 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5019,5001,5011,5018 | OK | Consulta realizada |
| TC-RN-072-1 | RN-072 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-13-1 | RN-NEW-13 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-071-1 | RN-071 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5001,5018 | OK | Consulta realizada |
| TC-RN-270-1 | RN-270 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5001,5018 | OK | Consulta realizada |
| TC-RN-030-1 | RN-030 | PRC_CONSULTAR_SOLICITUD | 1015 | 1015 |  | OK | No encontro fecha de pago. |
| TC-RN-029-A-1 | RN-029-A | PRC_CONSULTAR_SOLICITUD | 1011 | 1011 |  | OK | La fecha de terminacion de la vigencia de la poliza es : 06/12/2026 |
| TC-RN-090-1 | RN-090 | PRC_REGISTRAR_SINIESTRO | 1028 | 1028 |  | OK | La fecha hasta no puede ser mayor a la mora mas los periodos |
| TC-RN-091-A-1 | RN-091-A | PRC_REGISTRAR_SINIESTRO | 1028 | 1028 |  | OK | La fecha hasta no puede ser mayor a la fecha actual |
| TC-RN-262-B-1 | RN-262-B | PRC_REGISTRAR_SINIESTRO | 1032 | 1032 |  | OK | La Causa No Existe para el Ramo |
| TC-RN-069-2 | RN-069 | PRC_REGISTRAR_SINIESTRO | 1038 | 1038 |  | OK | El aviso no tiene el amparo basico. Registrelo antes de agregar un amparo adicional |
| TC-RN-031-1 | RN-031 | PRC_REGISTRAR_SINIESTRO | 1101 | 1101 |  | OK | El siniestro esta siendo doblemente reportado |
| TC-RN-NEW-35-1 | RN-NEW-35 | PRC_REGISTRAR_SINIESTRO | 1101 | 1101 |  | OK | El siniestro esta siendo doblemente reportado |
| TC-RN-024-1 | RN-024 | PRC_CONSULTAR_SOLICITUD | 1014 | 1014 |  | OK | La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro |
| TC-HALLAZGO-D16 | RN-146 | PRC_REGISTRAR_SINIESTRO | 1017 | 1017 |  | OK | La fecha de aviso siniestro es diferente a la fecha de aviso |
| TC-HALLAZGO-D17 | RN-NEW-52 | PRC_REGISTRAR_SINIESTRO | 1022 | 1022 |  | OK | El Concepto No Existe |
| TC-HALLAZGO-D18 | RN-NEW-34 | PRC_REGISTRAR_SINIESTRO | 1026 | 1026 |  | OK | No puede ingresar la recuperacion en cero |
| TC-RN-146-1 | RN-146 | PRC_REGISTRAR_SINIESTRO | 1017 | 1017 |  | OK | La fecha de aviso siniestro es diferente a la fecha de aviso |
| TC-RN-NEW-34-1 | RN-NEW-34 | PRC_REGISTRAR_SINIESTRO | 1026 | 1026 |  | OK | No puede ingresar la recuperacion en cero |
| TC-RN-075-A-1 | RN-075-A | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-075-B-1 | RN-075-B | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-09-1 | RN-NEW-09 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-HALLAZGO-D22 | RN-270 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5001,5018 | OK | Consulta realizada |
| TC-HALLAZGO-D19 | RN-NEW-38 | PRC_REGISTRAR_SINIESTRO | 1039 | 1039 |  | OK | La fecha de mora de un siniestro registrado no se puede cambiar. Anule el siniestro y regi |
| TC-RN-NEW-05-1 | RN-NEW-05 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-11-1 | RN-NEW-11 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-082-1 | RN-082 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-110-1 | RN-110 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-NEW-69-1 | RN-NEW-69 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |
| TC-RN-067-1 | RN-067 | PRC_CONSULTAR_SOLICITUD | 5017 | 0 | 5019,5011,5017 | OK | Consulta realizada |
| TC-RN-NEW-10-1 | RN-NEW-10 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5019,5001,5011,5018 | OK | Consulta realizada |
| TC-RN-NEW-67-1 | RN-NEW-67 | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5018 | OK | Consulta realizada |

## Comprobaciones de la salida

| Caso | Campo | Esperado | Obtenido | Resultado |
|---|---|---|---|---|
| TC-OP-PRC_CONSULTAR_SOLICITUD | NMRO_PLZA | = 1836 | 1836 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CLSE_PLZA | = 00 | 00 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | RAM_CDGO | = 12 | 12 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | TIPO_POLIZA | = C | C | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PRS_TPO_IDNTFCCION | = NT | NT | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PRS_NMRO_IDNTFCCION | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_AVISO | = 2026-12-18 | 2026-12-18 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_MRA | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_DSDE_COBRO | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_HSTA_COBRO | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_PGO | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PRDO_PGO | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PERIODOS | >= 1 | 1 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | REQUIERE_DIRECCION | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | RIESGOS | = 1 | 1 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | RIESGOS(1).ORIGEN | = V | V | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | RIESGOS(1).VLOR_ASGRDO_FLTNTE | = 2553711 | 2553711 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CONCEPTOS | >= 1 | 2 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CONCEPTOS(1).ORIGEN | = S | S | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CONCEPTOS(1).CNCPTO_VLOR | = 01 | 01 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CONCEPTOS(1).VLOR_AVSDO_MENSUAL | >= 1 | 1900711 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | ARRENDATARIOS | >= 1 | 2 | OK |
| TC-HALLAZGO-D11 | NMRO_PLZA | = 135 | 135 | OK |
| TC-HALLAZGO-D11 | REQUIERE_DIRECCION | = S | S | OK |
| TC-HALLAZGO-D11 | CONCEPTOS | = 0 | 0 | OK |
| TC-RN-025-1 | FCHA_MRA | = 2026-10-01 | 2026-10-01 | OK |
| TC-RN-025-1 | NMRO_PLZA | = 1836 | 1836 | OK |
| TC-RN-022-1 | FCHA_MRA | = 2026-06-01 | 2026-06-01 | OK |
| TC-RN-023-1 | FCHA_MRA | = 2026-12-13 | 2026-12-13 | OK |
| TC-RN-023-1 | FCHA_AVISO | = 2026-12-08 | 2026-12-08 | OK |
| TC-RN-026-1 | FCHA_MRA | = 2026-09-01 | 2026-09-01 | OK |
| TC-RN-074-1 | CONCEPTOS | >= 2 | 2 | OK |
| TC-RN-NEW-18-1 | CONCEPTOS | >= 1 | 2 | OK |
| TC-RN-068-1 | PUEDE_DESOCUPAR | = N | N | OK |
| TC-RN-NEW-04-1 | FCHA_AVISO | = 2026-11-26 | 2026-11-26 | OK |
| TC-RN-NEW-23-1 | FCHA_HSTA_COBRO | = 2026-11-30 | 2026-11-30 | OK |
| TC-RN-NEW-02-1 | NMRO_PLZA | = 1545 | 1545 | OK |
| TC-RN-NEW-02-1 | CLSE_PLZA | = 00 | 00 | OK |
| TC-RN-NEW-02-1 | RAM_CDGO | = 12 | 12 | OK |
| TC-RN-NEW-02-1 | RIESGOS | = 1 | 1 | OK |
| TC-RN-NEW-02-1 | RIESGOS(1).VLOR_ASGRDO_FLTNTE | = 17542357 | 17542357 | OK |
| TC-RN-NEW-02-1 | CONCEPTOS | >= 1 | 2 | OK |
| TC-HALLAZGO-D3 | CONCEPTOS | >= 1 | 1 | OK |
| TC-RN-NEW-25-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-53-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-115-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-21-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-65-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-08-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-14-1 | NMRO_PLZA | = 14008 | 14008 | OK |
| TC-RN-NEW-14-1 | CLSE_PLZA | = 00 | 00 | OK |
| TC-RN-NEW-14-1 | RAM_CDGO | = 12 | 12 | OK |
| TC-RN-NEW-14-1 | TIPO_POLIZA | = C | C | OK |
| TC-RN-NEW-16-1 | PRS_TPO_IDNTFCCION | = CC | CC | OK |
| TC-RN-NEW-16-1 | PRS_NMRO_IDNTFCCION | no nulo | (con valor) | OK |
| TC-RN-NEW-16-1 | CLSE_PLZA | = 00 | 00 | OK |
| TC-RN-NEW-16-1 | RAM_CDGO | = 12 | 12 | OK |
| TC-RN-NEW-01-1 | PRS_TPO_IDNTFCCION | = CC | CC | OK |
| TC-RN-NEW-01-1 | PRS_NMRO_IDNTFCCION | no nulo | (con valor) | OK |
| TC-RN-NEW-01-1 | PRS_NMBRE | no nulo | (con valor) | OK |
| TC-RN-051-A-1 | ARRENDATARIOS | = 2 | 2 | OK |
| TC-RN-051-A-1 | ARRENDATARIOS(1).ORIGEN | = V | V | OK |
| TC-RN-051-B-1 | ARRENDATARIOS | = 2 | 2 | OK |
| TC-RN-051-B-1 | ARRENDATARIOS(1).ORIGEN | = R | R | OK |
| TC-RN-052-1 | ARRENDATARIOS | = 2 | 2 | OK |
| TC-RN-052-1 | ARRENDATARIOS(1).ORIGEN | = R | R | OK |
| TC-RN-072-1 | AVISOS | = 1 | 1 | OK |
| TC-RN-NEW-13-1 | AVISOS | = 1 | 1 | OK |
| TC-RN-NEW-13-1 | SUM_VLOR_AVSDO | = 1600000 | 1600000 | OK |
| TC-RN-071-1 | FCHA_MRA | = 2026-12-04 | 2026-12-04 | OK |
| TC-RN-270-1 | FCHA_MRA | = 2026-12-04 | 2026-12-04 | OK |
| TC-RN-075-A-1 | AVISOS(1).ESTDO_SNSTRO | = 01 | 01 | OK |
| TC-RN-075-A-1 | AVISOS(1).SIGNIFICADO_ESTDO_SNSTRO | = Nuevo | Nuevo | OK |
| TC-RN-075-B-1 | AVISOS(1).ESTDO_PGO | = 00 | 00 | OK |
| TC-RN-075-B-1 | AVISOS(1).SIGNIFICADO_ESTDO_PGO | = NUEVO | NUEVO | OK |
| TC-RN-NEW-09-1 | CONCEPTOS(1).CNCPTO_VLOR | = 01 | 01 | OK |
| TC-RN-NEW-09-1 | CONCEPTOS(1).PRDOS | = 2 | 2 | OK |
| TC-RN-NEW-09-1 | CONCEPTOS(1).VLOR_AVSDO_MENSUAL | = 1714760 | 1714760 | OK |
| TC-HALLAZGO-D22 | FCHA_MRA | = 2026-12-04 | 2026-12-04 | OK |
| TC-HALLAZGO-D22 | AVISOS | = 1 | 1 | OK |
| TC-RN-NEW-05-1 | NMRO_PLZA | = 11110 | 11110 | OK |
| TC-RN-NEW-05-1 | CLSE_PLZA | = 00 | 00 | OK |
| TC-RN-NEW-05-1 | RAM_CDGO | = 12 | 12 | OK |
| TC-RN-NEW-11-1 | CONCEPTOS(1).CNCPTO_VLOR | = 01 | 01 | OK |
| TC-RN-NEW-11-1 | CONCEPTOS(1).ASGRDO | = 2781890 | 2781890 | OK |
| TC-RN-082-1 | CONCEPTOS | = 0 | 0 | OK |
| TC-RN-082-1 | RIESGOS | = 0 | 0 | OK |
| TC-RN-110-1 | CONCEPTOS | = 0 | 0 | OK |
| TC-RN-110-1 | RIESGOS | = 0 | 0 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS | = 2 | 2 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(1).CNCPTO_VLOR | = 01 | 01 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(1).ASGRDO | = 1064000 | 1064000 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(1).VLOR_AVSDO_MENSUAL | = 1064000 | 1064000 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(2).CNCPTO_VLOR | = 02 | 02 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(2).ASGRDO | = 216000 | 216000 | OK |
| TC-RN-NEW-69-1 | CONCEPTOS(2).VLOR_AVSDO_MENSUAL | = 216000 | 216000 | OK |
| TC-RN-067-1 | FCHA_PGO | no nulo | (con valor) | OK |
| TC-RN-NEW-10-1 | AVISOS | = 1 | 1 | OK |
| TC-RN-NEW-10-1 | CONCEPTOS(1).CNCPTO_VLOR | = RE01 | RE01 | OK |
| TC-RN-NEW-10-1 | CONCEPTOS(1).VLOR_CNSTTDO_MENSUAL | = 600000 | 600000 | OK |
| TC-RN-NEW-10-1 | CONCEPTOS(1).VLOR_AVSDO_MENSUAL | = 1000000 | 1000000 | OK |
| TC-RN-NEW-67-1 | RIESGOS(1).CDGO_AMPRO | = 01 | 01 | OK |
| TC-RN-NEW-67-1 | RIESGOS(1).VLOR_ASGRDO_FLTNTE | = 1400000 | 1400000 | OK |
