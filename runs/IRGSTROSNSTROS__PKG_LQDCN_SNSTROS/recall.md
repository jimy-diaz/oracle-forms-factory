# Cobertura del catálogo RN del documento

- RN del documento en el alcance: 32
- Con al menos una regla que aplica al paquete: 29 (91%)
- Solo con reglas descartadas: 3
- Sin ninguna regla: 0
- Reglas del código que aplican y no están en el catálogo: 20

> El catálogo lo generó un modelo a partir del .fmt; un RN sin regla puede ser un error del documento.

## Solo descartadas (revisar en el Gate 1)

| RN | Descripción del documento | Reglas | Motivo |
|---|---|---|---|
| RN-212 | Por cada aumento del concepto `'02'` (sólo cuota) debe existir su par `'01'` del mismo día (se inserta con `0`, `DUP_VAL_ON_INDEX` ignorado) | R-G1-035 | DA-06 (H-06): se replica lo que hace hoy la forma. VALIDA_CNCPTO_SIN usa SELECT SUM, que nunca lanza NO_DATA_FOUND, así que nunca inserta el concepto '01' de relleno; no se implementa. En los últimos 24 meses 5.947 de 198.637 aumentos '02' (3,0%) no tienen '01' el mismo día. |
| RN-221 | Deducible por `DEDUCIBLES(solicitud, póliza, amparo, clase, valor, sucursal, compañía, ramo, fecha de aviso, NULL, OUT mensaje)` y el valor liquidado es `MENOR_ | R-G1-053 | DA-13 (H-13): los deducibles no se implementan. DEDUCIBLES devuelve 0 para todos los amparos que la forma admite (los vigentes tienen porcentaje y mínimo 0) y los amparos '02' y '03' con deducible están en estado 'R'. La liquidación usa el valor sin deducible. |
| RN-226 | El deducible calculado se registra como deuda del concepto de deducible asociado (`VPR_TPO_VLOR = 'D'` y `VPR_VLOR_BASE = concepto`) | R-G1-067, R-G1-068 | DA-13 (H-13): los deducibles no se implementan; la consulta de la forma (VPR_TPO_VLOR = 'D') no coincide con ningún concepto y los conceptos de deducible están en VPR_ESTDO_CNTA = 'D'.; DA-13 (H-13): los deducibles no se implementan. Si algún día se implementan, el usuario que se guarda es el de entrada (DA-08). |

## Sin ninguna regla

| RN | Descripción del documento |
|---|---|

## Reglas del código que el catálogo no lista

| Regla | Descripción |
|---|---|
| R-G1-003 | Guarda el valor avisado previo y los acumulados previos del concepto antes de editar DRV_VLOR_AVSDO; esos valores se usan luego para restaurar (ANT_VLOR_AVSDO) y para recalcular acumulados (SVE_*). |
| R-G1-004 | La lógica de cambio de seguro y de acumulados solo se ejecuta si no es carga automática (GENERA = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo (SVE_VSN_VLOR_AVSDO). Con GENERA = 'S' se omiten estas validaciones. |
| R-G1-010 | Recalcula el valor avisado total del concepto y los acumulados de avisado del amparo, el siniestro y la deuda restando el valor previo (SVE) y sumando el nuevo. |
| R-G1-011 | Si el aviso es con aumento entre meses (SNA_DSCRPCION_ESTDO = 'A') también se recalculan los acumulados de constituido (AMS, SNA, DVA). El documento solo muestra el comentario del cálculo; el detalle exacto no está transcrito. |
| R-G1-012 | Si el registro está CHANGED y cambió el valor avisado, la fecha desde del primer mes se toma de la fecha de inicio vigente del riesgo (RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL); si no existe vigente se informa error con FALSE. Si queda anterior a la mora, se usa la mora. La fecha hasta es DSDE1 + VSN_PRDOS meses - 1 día. |
| R-G1-013 | Modificar el valor avisado (DRV_VLOR_AVSDO) de un concepto ya registrado no está permitido. En la forma, cuando se edita el avisado de un registro guardado (RECORD_STATUS = 'CHANGED' y ANT_VLOR_AVSDO distinto), el trigger recalcula las fechas y muestra el mensaje de depuración 'cambio la fecha hasta' con tipo E y raise TRUE (H-02), que levanta FORM_TRIGGER_FAILURE: el usuario no puede salir del campo y el cambio no se guarda. Para los conceptos de siniestro (S) el cambio ya se rechaza antes (R-G1-002) y los ítems no son editables (R-G4-031). |
| R-G1-015 | Antes de proponer el aumento se consulta el período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción aborta con el mensaje de error (raise TRUE). |
| R-G1-018 | Valida el aumento en Operación con PKG_OPERACION.PRC_VALIDA_MANUAL (28 parámetros posicionales: 'N', novedad, solicitud, póliza, clase, ramo, amparo, fecha de aumento, certificado OUT, concepto, valor avisado, compañía, sucursal, tipo de amparo, rechazo OUT, mensaje OUT, módulo, usuario, mensaje2 OUT, 0, 'N', destino de la solicitud (FUN_DESTINO_SOLICITUD), división de dirección (FUN_DIVISION_DIRECCION), 'S', NULL, NULL). El significado de los literales no es visible en el .fmt. La novedad es GLOBAL.NOVEDAD_AUMENTO = '04'. |
| R-G1-019 | El código de novedad de aumento de valor asegurado es fijo '04' (GLOBAL.NOVEDAD_AUMENTO, asignado en WHEN-NEW-FORM-INSTANCE). Coincide con REN_TPO_NVDAD = '04' en TRAER_ULTIMO_AUMENTO. |
| R-G1-024 | En la rama de rechazo no bloqueante, MENSAJE se asigna a NULL antes de PRC_NOVEDADES y su resultado no se evalúa después: un error devuelto por PRC_NOVEDADES no se muestra ni detiene el proceso en esa rama (a diferencia de la rama sin rechazo, RN-210). |
| R-G1-027 | CORRECCIÓN: en la forma el parámetro OUT MENSAJE1 de PR_CAMBIO_SEGURO nunca se asignaba, así que el llamador (DRV_VLOR_AVSDO) recibía siempre NULL e igualaba constituido y asegurado al avisado incluso cuando el cambio de seguro había sido rechazado con tipo 'E'. En este paquete el cambio de seguro devuelve su resultado al llamador. |
| R-G1-028 | Corrección de liquidaciones: la fecha de pago se obtiene con PKG_SINIESTROS.FUN_FCHA_PAGO (póliza, clase y ramo del aviso, PRDO OUT); una excepción o una fecha nula abortan (raise TRUE). |
| R-G1-029 | La corrección solo aplica a canon: el cursor toma el detalle de liquidaciones de la solicitud con fecha hasta >= fecha desde recibida, amparo '01', concepto '01' y origen distinto de 'A' (las liquidaciones adicionales ya generadas no se corrigen de nuevo). Comentario del código: 'mientras lo trabajamos genérico'. |
| R-G1-036 | KEY-COMMIT invoca VALIDAR_CUOTA solo si VALIDAR_DVA devuelve 'N', antes de FU_ACTUALIZA_DEUDA. VALIDA_CNCPTO_SIN ya no se invoca (H-06: era inoperante). |
| R-G1-037 | El valor asegurado vigente (DRV_ASGRDO) de un concepto digitado se toma de RSGOS_VGNTES_AVLOR por amparo, ítem, póliza, clase, ramo y concepto; si no hay fila vale 0. La unidad se invoca desde triggers de VSN fuera de F13. |
| R-G1-039 | Commit implícito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): al guardar un concepto modificado, el bloque actualiza sus columnas de valor. En F13 se afectan VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO (recalculados por DRV_VLOR_AVSDO). En PRE-UPDATE, con aviso con aumento ('A'), ambos se fuerzan a DRV_VLOR_AVSDO x VSN_PRDOS; si el concepto es recuperación (R), VSN_VLOR_CNSTTDO := VSN_VLOR_AVSDO / VSN_PRDOS. |
| R-G1-040 | Al actualizar un concepto cuyo valor avisado cambió respecto al previo del amparo, y el concepto es '01' o '02', se genera la liquidación: PR_CAMBIA_LIQUIDACION si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepción se informa con tipo E y raise TRUE. |
| R-G1-041 | Al insertar un concepto '01' o '02' se genera la liquidación con PR_ENVIA_LIQUIDACION (en el alta no se evalúa SNA_DSCRPCION_ESTDO). |
| R-G1-058 | Solo para solicitudes retiradas y fraccionadas (marca 'RE OJO DAP'): si no hay período 2 (DSDE2 nula), la mora no es día '01' y RETIRO = 'S', el período 2 empieza en la mora y termina un día antes de la fecha de retiro del seguro (FECHA_RETIRO_SEG con ramo, solicitud, póliza, clase y '01'); un error aborta con el mensaje (raise TRUE). |
| R-G1-059 | Cada período se liquida solo si tiene fecha desde y valor mayor que cero: período 1 con DRV_FCHA_DSDE1 no nula y DRV_VLOR1 > 0; período 2 con DRV_FCHA_DSDE2 no nula y DRV_VLOR2 > 0. |
