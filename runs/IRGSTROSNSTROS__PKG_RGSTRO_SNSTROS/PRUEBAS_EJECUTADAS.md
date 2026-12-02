# Pruebas ejecutadas en desarrollo: PKG_RGSTRO_SNSTROS

Generado por la fase `ejecutar_pruebas`. Cada caso termina con ROLLBACK y las operaciones que escriben se llaman con `P_CONFIRMAR => FALSE`. No se edita a mano.

- Casos: 20. OK: 20. FALLA: 0. ERROR: 0.
- Filas del usuario de prueba antes: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0}; después: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0}.

| Caso | Regla | Operación | Esperado | Obtenido | Advertencias | Resultado | Mensaje |
|---|---|---|---|---|---|---|---|
| TC-OP-PRC_CONSULTAR_SOLICITUD | None | PRC_CONSULTAR_SOLICITUD | 0 | 0 | 5012,5018 | OK | Consulta realizada |
| TC-RN-015-1 | RN-015 | PRC_CONSULTAR_SOLICITUD | 1004 | 1004 |  | OK | No puede ingresar el siniestro. La poliza de la solicitud pertenece a otra sucursal |
| TC-RN-012-1 | RN-012 | PRC_CONSULTAR_SOLICITUD | 1102 | 1102 | 5012 | OK | El siniestro ya ha sido ingresado. Existe el numero de la solicitud y la fecha de mora cre |
| TC-RN-025-1 | RN-025 | PRC_CONSULTAR_SOLICITUD | 1102 | 1102 | 5012 | OK | El siniestro ya ha sido ingresado. Existe el numero de la solicitud y la fecha de mora cre |
| TC-RN-021-1 | RN-021 | PRC_CONSULTAR_SOLICITUD | 1010 | 1010 | 5012 | OK | La Fecha de Aviso no Puede ser Mayor a la Fecha Actual |
| TC-RN-022-1 | RN-022 | PRC_CONSULTAR_SOLICITUD | 1012 | 1012 | 5012 | OK | La Fecha de Mora no Puede ser menor a 6 meses |
| TC-RN-023-1 | RN-023 | PRC_CONSULTAR_SOLICITUD | 1013 | 1013 | 5012 | OK | La Fecha de Mora no Puede ser Mayor a la Fecha de Aviso |
| TC-RN-026-1 | RN-026 | PRC_CONSULTAR_SOLICITUD | 1103 | 1103 | 5012 | OK | Existe un siniestro con fecha de mora mas reciente 01/10/2026. No se puede grabar este sin |
| TC-RN-014-1 | RN-014 | PRC_CONSULTAR_SOLICITUD | 1003 | 1003 |  | OK | La Solicitud no ha sido Estudiada |
| TC-RN-NEW-15-1 | RN-NEW-15 | PRC_CONSULTAR_SOLICITUD | 2001 | 2001 |  | OK | Error consultando el saldo de la poliza Individual. |
| TC-ENT-CONSULTA-01 | ENTRADA | PRC_CONSULTAR_SOLICITUD | 1001 | 1001 |  | OK | Debe informar usuario, solicitud, sucursal y compania |
| TC-ENT-REGISTRO-01 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | Debe informar usuario, solicitud, sucursal, compania y fecha de mora |
| TC-ENT-REGISTRO-02 | ENTRADA | PRC_REGISTRAR_SINIESTRO | 1001 | 1001 |  | OK | El codigo de amparo informado no es valido |
| TC-RN-262-A-1 | RN-262-A | PRC_REGISTRAR_SINIESTRO | 1032 | 1032 |  | OK | La Causa No Existe para el Ramo |
| TC-REG-RN-025 | RN-025 | PRC_REGISTRAR_SINIESTRO | 1102 | 1102 |  | OK | Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: 01/10/2026 |
| TC-RN-032-1 | RN-032 | PRC_REGISTRAR_SINIESTRO | 1031 | 1031 |  | OK | No Puede Crear un Siniestro con Valores en Cero |
| TC-RN-046-1 | RN-046 | PRC_ANULAR_SINIESTRO | 1001 | 1001 |  | OK | Debe escoger primero el siniestro que desea anular. |
| TC-RN-232-1 | RN-232 | PRC_ANULAR_SINIESTRO | 1201 | 1201 |  | OK | El siniestro no existe. |
| TC-RN-044-1 | RN-044 | PRC_ANULAR_SINIESTRO | 1106 | 1106 |  | OK | Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro. |
| TC-RN-181-1 | RN-181 | PRC_BORRAR_CONCEPTO | 1108 | 1108 |  | OK | El siniestro se encuentra Objetado, no puede borrar el concepto. |

## Comprobaciones de la salida

| Caso | Campo | Esperado | Obtenido | Resultado |
|---|---|---|---|---|
| TC-OP-PRC_CONSULTAR_SOLICITUD | NMRO_PLZA | = 1836 | 1836 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | CLSE_PLZA | = 00 | 00 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | RAM_CDGO | = 12 | 12 | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | TIPO_POLIZA | = C | C | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PRS_TPO_IDNTFCCION | = NT | NT | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | PRS_NMRO_IDNTFCCION | no nulo | (con valor) | OK |
| TC-OP-PRC_CONSULTAR_SOLICITUD | FCHA_AVISO | = 2026-12-01 | 2026-12-01 | OK |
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
| TC-RN-025-1 | FCHA_MRA | = 2026-10-01 | 2026-10-01 | OK |
| TC-RN-025-1 | NMRO_PLZA | = 1836 | 1836 | OK |
| TC-RN-022-1 | FCHA_MRA | = 2026-05-15 | 2026-05-15 | OK |
| TC-RN-023-1 | FCHA_MRA | = 2026-11-26 | 2026-11-26 | OK |
| TC-RN-023-1 | FCHA_AVISO | = 2026-11-21 | 2026-11-21 | OK |
| TC-RN-026-1 | FCHA_MRA | = 2026-09-01 | 2026-09-01 | OK |
