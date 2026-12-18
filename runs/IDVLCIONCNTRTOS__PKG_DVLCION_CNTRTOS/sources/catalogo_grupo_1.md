| ID | Categoría | Descripción | Condición PL/SQL | Mensaje de error | Trigger / Unidad origen | Func. |
|----|-----------|-------------|------------------|------------------|-------------------------|-------|
| RN-003 | Precondición | Solo siniestros no terminados ni desistidos | `SNA_ESTDO_SNSTRO NOT IN ('06','09')` — WHERE del bloque | — | SNA (WHERE Clause) | F2 |
| RN-004 | Ordenamiento | Siniestros más recientes primero | `ORDER BY SNA_FCHA_SNSTRO DESC` | — | SNA (ORDER BY) | F2 |
| RN-005 | Integridad | Póliza debe pertenecer a la sucursal actual | `POL_SUC_CDGO = :P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :P_CODIGO_COMPAÑIA` | 'La solicitud pertenece a una póliza de una Sucursal diferente...' | TRAER_NOMBRE_POLIZA | F2 |
| RN-006 | Validación de estado | Informa si contrato terminado | `IF :SNA.SNA_ESTDO_SNSTRO IN ('03','09')` | 'El contrato se encuentra terminado.' | SNA.POST-QUERY | F2 |
| RN-007 | Validación de estado | Informa si contrato desistido | `IF :SNA.SNA_ESTDO_SNSTRO = '04'` | 'El contrato se encuentra desistido.' | SNA.POST-QUERY | F2 |
| RN-009 | Validación de campo | Debe ingresar causal antes de fecha | `IF :CND.CND_CDGO_DVLCION IS NULL` | 'Ingrese la Causal por la cual se da la Devolución del Contrato.' | CND_FCHA_DVLCION.WHEN-VALIDATE-ITEM | F3 |
| RN-010 | Validación de campo | Fecha no mayor a hoy | `IF :CND_FCHA_DVLCION > SYSDATE` | 'La fecha de devolución no puede ser mayor a la actual.' | CND_FCHA_DVLCION.WHEN-VALIDATE-ITEM | F3 |
| RN-011 | Restricción de tipo | Módulo jurídico no puede desistir | `IF :PARAMETER.P_CODIGO_MODULO = '5' AND :ESTADO = '04'` | 'En el módulo jurídico no se pueden devolver contratos por este concepto.' | ESTADO.WHEN-RADIO-CHANGED, GRABAR | F3 |
| RN-012 | Validación de estado | No operar sobre contrato ya terminado/desistido | `IF :SNA.SNA_ESTDO_SNSTRO IN ('03','04','09')` | 'El contrato se encuentra desistido o terminado. No puede realizar la operación.' | GRABAR | F3 |
| RN-013 | Validación de estado | Siniestro vigente no se puede desistir | `IF :SNA.SNA_ESTDO_SNSTRO != '01' AND :ESTADO = '04'` | 'El siniestro esta vigente no se puede desistir, se debe terminar el contrato.' | GRABAR | F3 |
| RN-014 | Validación de estado | Siniestro nuevo sin pagos debe desistir | `IF :SNA.SNA_ESTDO_SNSTRO = '01' AND :ESTADO = '03' AND PAGO = 'N' AND NVL(valor,0) = 0` | 'El siniestro es nuevo no se puede devolver, se debe desistir el contrato.' | GRABAR | F3 |
| RN-015 | Validación de estado | No permitir si ya fue devuelto | `IF ESTADO = '02' AND :SNA_ESTDO_PGO != '02'` | 'El contrato ya ha sido devuelto.' | CONSULTAR_DEVUELTO | F3 |
| RN-016 | Precondición | Confirmación obligatoria del usuario | `RESP := SHOW_ALERT('MSG_PREGUNTA')` | '¿Desea Continuar con la devolución?' | GRABAR | F3 |
| RN-017 | Restricción | No puede crear siniestros por esta opción | `KEY-CREREC` | 'No puede ingresar siniestros por esta opción.' | SNA.KEY-CREREC | F2 |
| RN-018 | Restricción | No puede actualizar datos del siniestro | `KEY-UPDREC` | 'No puede actualizar datos del siniestro.' | SNA.KEY-UPDREC | F2 |
| RN-019 | Restricción | No puede borrar el siniestro | `KEY-DELREC` | 'No puede borrar el siniestro.' | SNA.KEY-DELREC | F2 |
