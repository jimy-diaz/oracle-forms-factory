# Pruebas ejecutadas en desarrollo: PKG_LQDCN_SNSTROS

Generado por la fase `ejecutar_pruebas`. Cada caso termina con ROLLBACK y las operaciones que escriben se llaman con `P_CONFIRMAR => FALSE`. No se edita a mano.

- Casos: 13. OK: 13. FALLA: 0. ERROR: 0.
- Filas del usuario de prueba antes: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'AMNTOS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0, 'RSGOS_VGNTES_AVLOR': 0}; después: {'AVSOS_SNSTROS': 0, 'AMPROS_SNSTROS': 0, 'AMNTOS_SNSTROS': 0, 'DDAS_VGNTES_ARRNDMNTOS': 0, 'VLRES_SNSTROS': 0, 'RSGOS_VGNTES_AVLOR': 0}.

| Caso | Regla | Operación | Esperado | Obtenido | Advertencias | Resultado | Mensaje |
|---|---|---|---|---|---|---|---|
| TC-OP-PRC_VALIDAR_EDICION_CONCEPTO | None | PRC_VALIDAR_EDICION_CONCEPTO | 0 | 0 |  | OK |  |
| TC-RN-094-1 | RN-094 | PRC_VALIDAR_EDICION_CONCEPTO | 1004 | 1004 |  | OK | El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios debe |
| TC-RN-NEW-06-1 | RN-NEW-06 | PRC_VALIDAR_EDICION_CONCEPTO | 1005 | 1005 |  | OK | El valor avisado de un concepto ya registrado no se puede modificar |
| TC-RN-099-1 | RN-099 | PRC_CAMBIAR_SEGURO | 1003 | 1003 |  | OK | No puede ingresar la recuperacion en cero |
| TC-RN-098-1 | RN-098 | PRC_CAMBIAR_SEGURO | 1006 | 1006 |  | OK | No Existe el Concepto de Recuperacion Mensual para COPROPIEDADES CUOTA DE ADMINISTRACION |
| TC-RN-205-1 | RN-205 | PRC_CAMBIAR_SEGURO | 1007 | 1007 |  | OK | El Valor Avisado no puede ser cero. |
| TC-RN-222-1 | RN-222 | PRC_GENERAR_LIQUIDACION | 1015 | 1015 |  | OK | El valor de la reclamacion es menor que el valor del deducible minimo, por tanto no se gen |
| TC-RN-223-1 | RN-223 | PRC_GENERAR_LIQUIDACION | 1016 | 1016 |  | OK | Error va una liquidacion pagando mas de 60 dias |
| TC-RN-220-B-1 | RN-220-B | PRC_GENERAR_LIQUIDACION | 1018 | 1018 |  | OK | La Fecha Mayor es Menor |
| TC-RN-220-A-1 | RN-220-A | PRC_GENERAR_LIQUIDACION | 1018 | 1018 |  | OK | La Fecha Mayor es Menor |
| TC-RN-NEW-12-1 | RN-NEW-12 | PRC_BORRAR_LIQUIDACION_CONCEPTO | 1021 | 1021 |  | OK | No se encontro fecha de pago. |
| TC-RN-211-1 | RN-211 | PRC_VALIDAR_CUOTA | 1012 | 1012 |  | OK | Error creando el registro de cuota. |
| TC-HALLAZGO-D37-1 | RN-NEW-18 | PRC_CAMBIAR_LIQUIDACION | 1011 | 1011 |  | OK | La fecha desde de la liquidacion es menor a la fecha mora. |
