# Reglas de negocio consolidadas: IRGSTROSNSTROS

**Paquete objetivo:** `PKG_LQDCN_SNSTROS`  
**Alcance:** F13, F14  
**Reglas:** 74 (67 aplican, 7 descartadas)  
**Catálogo:** aprobado por jidiaz el 2026-11-18 (vigente)  
**Generado por la fábrica de reglas:** 2026-12-18

> Resumen de las reglas extraídas del código y la documentación de la forma, con un título corto por regla (la primera frase de su descripción; se puede reemplazar en `reglas_titulos.json`). Cada RN enlaza a su ficha en [DETALLE_REGLAS.md](DETALLE_REGLAS.md), con la descripción completa, la condición, el origen en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador.

## 1. Resumen

| Medida | Valor |
|---|---|
| Modo de aplicación (todas) | adaptada: 20, descartada: 7, directa: 47 |
| Tipo (las que aplican) | auditoria: 1, calculo: 21, estado: 6, integracion: 10, persistencia: 13, precondicion: 2, validacion_campo: 14 |
| Confianza (las que aplican) | alta: 58, media: 9 |
| Origen (las que aplican) | forma: 67, requerimiento: 0 |
| Documentadas en el catálogo de la forma | 52 |

## 2. Reglas que aplican

### F13 (36)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | Antes de editar el valor avisado se guardan el avisado y los acumulados previos del concepto | estado | adaptada | alta | - |
| [RN-093](DETALLE_REGLAS.md#rn-093) | El tipo del concepto avisado se consulta por ramo y, si no existe, solo se informa el error | validacion_campo | directa | alta | - |
| [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) | El valor asegurado vigente de un concepto digitado se toma de los riesgos vigentes o vale 0 | calculo | directa | alta | - |
| [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) | El cambio de seguro y de acumulados solo corre sin carga automática y con avisado distinto | precondicion | adaptada | alta | - |
| [RN-099](DETALLE_REGLAS.md#rn-099) | Una recuperación no puede ingresarse con valor avisado en cero | validacion_campo | directa | alta | - |
| [RN-094](DETALLE_REGLAS.md#rn-094) | Un concepto de siniestro en registro consultado no se modifica: se restaura el valor anterior | validacion_campo | adaptada | alta | - |
| [RN-205](DETALLE_REGLAS.md#rn-205) | El valor avisado no puede ser cero para solicitar el aumento del seguro | precondicion | directa | alta | - |
| [RN-098](DETALLE_REGLAS.md#rn-098) | Un avisado de siniestro sobre el constituido sin recuperación mensual base se rechaza | validacion_campo | directa | alta | - |
| [RN-097](DETALLE_REGLAS.md#rn-097) | Con avisado mayor o igual al asegurado solo se informa, sin abortar | validacion_campo | adaptada | alta | - |
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | El avisado total y los acumulados del amparo, siniestro y deuda se recalculan con el valor nuevo | calculo | directa | alta | - |
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | Con aviso de aumento entre meses también se recalculan los acumulados de constituido | calculo | directa | media | - |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Al cambiar el avisado, la fecha desde se toma del inicio vigente del riesgo y no antes de la mora | calculo | adaptada | alta | - |
| [RN-206](DETALLE_REGLAS.md#rn-206) | La fecha de la novedad de aumento es la fecha de mora a las 12:01:06 | calculo | directa | alta | - |
| [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) | La novedad de aumento de valor asegurado tiene siempre el código 04 | estado | directa | alta | - |
| [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) | El período se consulta antes de proponer el aumento y cualquier error aborta la operación | integracion | directa | alta | - |
| [RN-095](DETALLE_REGLAS.md#rn-095) | Con avisado menor al asegurado vigente y sin adicionales se alerta y se cambia el seguro | integracion | adaptada | alta | - |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | El aumento se valida en Operación con la novedad 04 y los datos de la solicitud | integracion | directa | alta | - |
| [RN-207](DETALLE_REGLAS.md#rn-207) | Un rechazo devuelto por la validación de Operación debe existir para el ramo del aviso | validacion_campo | directa | alta | - |
| [RN-208-A](DETALLE_REGLAS.md#rn-208-a) | Un rechazo de tipo error impide el aumento y marca el cambio de seguro con error | validacion_campo | adaptada | alta | - |
| [RN-096](DETALLE_REGLAS.md#rn-096) | Si el cambio de seguro no da mensaje, constituido y asegurado se igualan al avisado | calculo | directa | alta | - |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | El cambio de seguro devuelve su resultado al llamador y no iguala valores si fue rechazado | integracion | adaptada | media | - |
| [RN-209](DETALLE_REGLAS.md#rn-209) | Sin rechazo bloqueante se registra la novedad con el valor asegurado o el constituido | integracion | directa | alta | - |
| [RN-208-B](DETALLE_REGLAS.md#rn-208-b) | Si la novedad no entra por rechazo no bloqueante se audita que pasa el límite permitido | auditoria | directa | alta | - |
| [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) | Con rechazo no bloqueante no se evalúa el error que devuelva el registro de la novedad | validacion_campo | directa | media | - |
| [RN-210-A](DETALLE_REGLAS.md#rn-210-a) | Sin rechazo, un error al registrar la novedad se muestra y aborta si hay mensaje | integracion | adaptada | alta | - |
| [RN-210-B](DETALLE_REGLAS.md#rn-210-b) | Sin rechazo ni error, un aviso con aumento corrige las liquidaciones con el nuevo valor | integracion | directa | alta | - |
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | La corrección de liquidaciones aborta si no se obtiene la fecha de pago de la póliza | integracion | directa | alta | - |
| [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13) | Solo se corrige el canon de liquidaciones no adicionales desde la fecha recibida | estado | directa | alta | - |
| [RN-213](DETALLE_REGLAS.md#rn-213) | Al corregir una liquidación, la fecha desde no puede ser menor que la fecha de mora | validacion_campo | adaptada | alta | - |
| [RN-214-A](DETALLE_REGLAS.md#rn-214-a) | El nuevo valor diario es el valor entre 30 y se liquida solo si difiere del anterior | calculo | directa | alta | - |
| [RN-214-B](DETALLE_REGLAS.md#rn-214-b) | La diferencia diaria se registra como liquidación adicional y los errores detienen el proceso | persistencia | directa | media | - |
| [RN-214-C](DETALLE_REGLAS.md#rn-214-c) | La diferencia liquidada se suma al valor original de la liquidación anterior | persistencia | directa | alta | - |
| [RN-211](DETALLE_REGLAS.md#rn-211) | Todo aumento de cuota del concepto 01 exige el aumento 02 del mismo día, o se crea en cero | persistencia | directa | alta | - |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | No se permite modificar el valor avisado de un concepto ya registrado | validacion_campo | adaptada | media | - |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | Al guardar se valida la cuota solo si la validación del documento devuelve N | estado | adaptada | alta | - |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Al guardar un concepto se actualizan sus valores avisado y constituido según el aviso | persistencia | directa | media | F14 |

### F14 (31)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Si cambia el valor avisado de los conceptos 01 o 02 se cambia o se envía la liquidación | integracion | directa | alta | - |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | Al crear un concepto 01 o 02 se genera la liquidación sin revisar el estado del aviso | integracion | directa | alta | - |
| [RN-215](DETALLE_REGLAS.md#rn-215) | Toda liquidación de este proceso se registra con tipo fijo 04 | calculo | directa | alta | - |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | En solicitudes retiradas y fraccionadas sin segundo período, este va de la mora al retiro | calculo | adaptada | alta | - |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | Cada período se liquida solo si tiene fecha de inicio y valor mayor que cero | estado | directa | alta | - |
| [RN-216-A](DETALLE_REGLAS.md#rn-216-a) | Si ambos períodos tienen el mismo valor se unifican en un solo período con días sumados | calculo | directa | alta | - |
| [RN-216-B](DETALLE_REGLAS.md#rn-216-b) | Tras unificar períodos y sin validación previa, se reubican las fechas según el día de mora | calculo | adaptada | alta | - |
| [RN-217](DETALLE_REGLAS.md#rn-217) | En siniestros fraccionados con rango mayor a 30 días y mora día 01 se resta un día al fin | calculo | directa | alta | - |
| [RN-218-A](DETALLE_REGLAS.md#rn-218-a) | Con período único, el valor a liquidar es el menor entre el valor del período y el avisado | calculo | directa | alta | - |
| [RN-218-B](DETALLE_REGLAS.md#rn-218-b) | Con períodos de distinto valor, cada período se liquida según su valor frente al avisado | calculo | directa | media | - |
| [RN-219-A](DETALLE_REGLAS.md#rn-219-a) | Con tarifa mensual el valor diario es la treintava parte y el fin no supera la desocupación | calculo | directa | alta | - |
| [RN-219-B](DETALLE_REGLAS.md#rn-219-b) | Con tarifa única el período es de un solo día y el valor es el menor frente al avisado | calculo | directa | media | - |
| [RN-220-A](DETALLE_REGLAS.md#rn-220-a) | Con dos períodos los días se cuentan en base 30 y un error de cálculo reinicia la pantalla | calculo | adaptada | alta | - |
| [RN-220-B](DETALLE_REGLAS.md#rn-220-b) | Sin cambio de fecha de mora y con solicitud retirada, los días se cuentan desde el inicio | calculo | adaptada | alta | - |
| [RN-220-C](DETALLE_REGLAS.md#rn-220-c) | Sin cambio de mora ni retiro, el inicio se adelanta un mes si el fin cae antes y no hay aumento | calculo | adaptada | alta | - |
| [RN-224](DETALLE_REGLAS.md#rn-224) | En febrero bisiesto se ajustan la fecha fin o los días según el día de mora 29 o 30 | calculo | directa | alta | - |
| [RN-222](DETALLE_REGLAS.md#rn-222) | No se liquida si el valor a liquidar es cero o menor, y al enviar se rechaza con mensaje | validacion_campo | adaptada | alta | - |
| [RN-223](DETALLE_REGLAS.md#rn-223) | Una liquidación no puede cubrir más de 60 días | validacion_campo | directa | alta | - |
| [RN-228-A](DETALLE_REGLAS.md#rn-228-a) | Al cambiar la liquidación, la fecha de inicio del período 1 no puede ser anterior a la mora | validacion_campo | adaptada | alta | - |
| [RN-228-B](DETALLE_REGLAS.md#rn-228-b) | La fecha desde del período 2 no puede ser menor a la fecha de mora | validacion_campo | adaptada | alta | - |
| [RN-227-A](DETALLE_REGLAS.md#rn-227-a) | Al cambiar la liquidación se borran los valores pendientes del concepto y período | persistencia | directa | alta | - |
| [RN-227-B](DETALLE_REGLAS.md#rn-227-b) | Al cambiar la liquidación se borran los detalles del período sin filtrar por estado | persistencia | directa | alta | - |
| [RN-227-C](DETALLE_REGLAS.md#rn-227-c) | Al cambiar la liquidación se borra la cabecera tipo 04 del período sin filtrar estado | persistencia | directa | alta | - |
| [RN-227-D](DETALLE_REGLAS.md#rn-227-d) | Tras borrar, el período 1 queda con el total avisado y el período 2 en cero | calculo | directa | alta | - |
| [RN-225](DETALLE_REGLAS.md#rn-225) | Con valor neto positivo se registra el concepto de liquidación del siniestro con origen G | persistencia | directa | media | - |
| [RN-229-A](DETALLE_REGLAS.md#rn-229-a) | Un concepto se borra con sus aumentos y liquidaciones solo si se puede borrar su deuda | estado | directa | alta | - |
| [RN-229-B](DETALLE_REGLAS.md#rn-229-b) | Al borrar un valor se elimina el concepto base de recuperación del siniestro | persistencia | directa | alta | - |
| [RN-229-C](DETALLE_REGLAS.md#rn-229-c) | Al borrar un valor se eliminan sus liquidaciones con detalle pendiente de todo tipo | persistencia | directa | alta | - |
| [RN-229-D](DETALLE_REGLAS.md#rn-229-d) | Al borrar un concepto se eliminan sus aumentos del siniestro y la solicitud | persistencia | directa | alta | - |
| [RN-229-E](DETALLE_REGLAS.md#rn-229-e) | Al borrar un concepto se eliminan sus valores de liquidación con detalle pendiente | persistencia | directa | alta | - |
| [RN-229-F](DETALLE_REGLAS.md#rn-229-f) | Al borrar un concepto se eliminan detalles y cabecera tipo 04 del período sin filtrar estado | persistencia | directa | alta | - |


## 3. Reglas adaptadas (forma frente a API)

| RN | Regla | Cómo cambia en la API |
|---|---|---|
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | Antes de editar el valor avisado se guardan el avisado y los acumulados previos del concepto | El valor avisado previo, el constituido previo del concepto y los acumulados previos (SVE_*) no se guardan en variables de pantalla… |
| [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) | El cambio de seguro y de acumulados solo corre sin carga automática y con avisado distinto | La lógica de cambio de seguro y de acumulados se ejecuta solo si no es carga automática (parámetro p_genera = 'N') y el valor avisado total… |
| [RN-094](DETALLE_REGLAS.md#rn-094) | Un concepto de siniestro en registro consultado no se modifica: se restaura el valor anterior | Si el concepto es de siniestro (tipo S), el registro ya existe (SYSTEM.RECORD_STATUS='QUERY' pasa a ser 'el concepto ya está persistido')… |
| [RN-097](DETALLE_REGLAS.md#rn-097) | Con avisado mayor o igual al asegurado solo se informa, sin abortar | Si el valor avisado es mayor o igual al asegurado se agrega la advertencia informativa 'El valor que esta ingresando es mayor al valor asegurado.' y… |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Al cambiar el avisado, la fecha desde se toma del inicio vigente del riesgo y no antes de la mora | Si el registro cambió y el valor avisado difiere del previo, la fecha desde del primer mes es RVI_FCHA_DSDE_ACTUAL del riesgo vigente… |
| [RN-095](DETALLE_REGLAS.md#rn-095) | Con avisado menor al asegurado vigente y sin adicionales se alerta y se cambia el seguro | Si el valor avisado es menor que el valor asegurado vigente y p_adicionales = 'N'… |
| [RN-208-A](DETALLE_REGLAS.md#rn-208-a) | Un rechazo de tipo error impide el aumento y marca el cambio de seguro con error | Si el rechazo es de tipo 'E' se agrega al resultado el error 'No se puede realizar el aumento al seguro |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | El cambio de seguro devuelve su resultado al llamador y no iguala valores si fue rechazado | El cambio de seguro devuelve su resultado: éxito, o error con mensaje (rechazo tipo 'E' de PRC_VALIDA_MANUAL, R-G1-021, u otro mensaje de error) |
| [RN-210-A](DETALLE_REGLAS.md#rn-210-a) | Sin rechazo, un error al registrar la novedad se muestra y aborta si hay mensaje | Sin rechazo, si PRC_NOVEDADES lanza una excepción se agrega MENSAJE\|\|SQLERRM como error en el resultado y se continúa; luego, si MENSAJE no es nulo… |
| [RN-213](DETALLE_REGLAS.md#rn-213) | Al corregir una liquidación, la fecha desde no puede ser menor que la fecha de mora | Si la fecha desde de la liquidación es menor que la fecha de mora se rechaza la operación |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | No se permite modificar el valor avisado de un concepto ya registrado | Si el concepto ya está registrado y el valor avisado recibido difiere del guardado… |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | Al guardar se valida la cuota solo si la validación del documento devuelve N | Antes de actualizar la deuda se ejecuta la validación de cuota (VALIDAR_CUOTA) solo si la validación de la deuda (VALIDAR_DVA) devuelve 'N' |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | En solicitudes retiradas y fraccionadas sin segundo período, este va de la mora al retiro | Para solicitudes retiradas (p_retiro = 'S') y fraccionadas, si no hay período 2, la mora no es día '01'… |
| [RN-216-B](DETALLE_REGLAS.md#rn-216-b) | Tras unificar períodos y sin validación previa, se reubican las fechas según el día de mora | Tras unificar períodos, si el parámetro p_vldo = 'N' se reubican las fechas: mora día '01' -> desde1 := desde2; si desde1 difiere de desde2… |
| [RN-220-A](DETALLE_REGLAS.md#rn-220-a) | Con dos períodos los días se cuentan en base 30 y un error de cálculo reinicia la pantalla | Días = FU_RESTA_MES30(hasta, desde) con base de 30 |
| [RN-220-B](DETALLE_REGLAS.md#rn-220-b) | Sin cambio de fecha de mora y con solicitud retirada, los días se cuentan desde el inicio | Si no hubo cambio de fecha de mora (p_cambio_fecha = 'N') y la solicitud está retirada (p_retiro = 'S'), los días se calculan desde desde1… |
| [RN-220-C](DETALLE_REGLAS.md#rn-220-c) | Sin cambio de mora ni retiro, el inicio se adelanta un mes si el fin cae antes y no hay aumento | Si no hubo cambio de fecha de mora y no es retiro, desde se adelanta un mes cuando hasta1 < desde1 + 1 mes y el aviso no es con aumento ('A')… |
| [RN-222](DETALLE_REGLAS.md#rn-222) | No se liquida si el valor a liquidar es cero o menor, y al enviar se rechaza con mensaje | El valor a liquidar es MENOR_VLOR, sin deducible (DA-13) |
| [RN-228-A](DETALLE_REGLAS.md#rn-228-a) | Al cambiar la liquidación, la fecha de inicio del período 1 no puede ser anterior a la mora | En el cambio de liquidación, con neto positivo, si la fecha desde del período 1 es menor que la fecha de mora se rechaza |
| [RN-228-B](DETALLE_REGLAS.md#rn-228-b) | La fecha desde del período 2 no puede ser menor a la fecha de mora | Igual a R-G1-060 para el período 2: si desde2 < fecha de mora se rechaza con el mismo mensaje |

## 4. Reglas descartadas (7)

| Id | Regla | Motivo |
|---|---|---|
| [R-G1-007](DETALLE_REGLAS.md#r-g1-007) | Ramas del valor avisado que nunca se ejecutan por la respuesta fija a la alerta | vigente=false: ramas inalcanzables (ALERT_BUTTON2 y ELSE con lógica invertida) |
| [R-G1-038](DETALLE_REGLAS.md#r-g1-038) | La fecha del último aumento sale de los aumentos del siniestro o de la novedad tipo 04 | vigente=false: TRAER_ULTIMO_AUMENTO sin invocadores activos (H-04) |
| [R-G1-062](DETALLE_REGLAS.md#r-g1-062) | La validación de fecha desde menor a la mora al enviar liquidación está comentada | vigente=false: validación comentada en PR_ENVIA_LIQUIDACION ('se espera respuesta para saber si se quita') |
| [R-G1-035](DETALLE_REGLAS.md#r-g1-035) | Un aumento del concepto 02 debería exigir el 01 del mismo día, pero la validación no actúa | DA-06 (H-06): se replica lo que hace hoy la forma |
| [R-G1-053](DETALLE_REGLAS.md#r-g1-053) | El valor liquidado es el valor a liquidar menos el deducible calculado para el amparo | DA-13 (H-13): los deducibles no se implementan |
| [R-G1-067](DETALLE_REGLAS.md#r-g1-067) | El deducible asociado a un concepto se registra como deuda del siniestro | DA-13 (H-13): los deducibles no se implementan; la consulta de la forma (VPR_TPO_VLOR = 'D')… |
| [R-G1-068](DETALLE_REGLAS.md#r-g1-068) | Si no existe la deuda del deducible, se crea con el valor del deducible calculado | DA-13 (H-13): los deducibles no se implementan |

## 5. Reglas por revisar (confianza media o baja, o no vigentes)

| RN | Confianza | Vigente | Regla |
|---|---|---|---|
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | media | Sí | Con aviso de aumento entre meses también se recalculan los acumulados de constituido |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | media | Sí | El cambio de seguro devuelve su resultado al llamador y no iguala valores si fue rechazado |
| [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) | media | Sí | Con rechazo no bloqueante no se evalúa el error que devuelva el registro de la novedad |
| [RN-214-B](DETALLE_REGLAS.md#rn-214-b) | media | Sí | La diferencia diaria se registra como liquidación adicional y los errores detienen el proceso |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | media | Sí | No se permite modificar el valor avisado de un concepto ya registrado |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | media | Sí | Al guardar un concepto se actualizan sus valores avisado y constituido según el aviso |
| [RN-218-B](DETALLE_REGLAS.md#rn-218-b) | media | Sí | Con períodos de distinto valor, cada período se liquida según su valor frente al avisado |
| [RN-219-B](DETALLE_REGLAS.md#rn-219-b) | media | Sí | Con tarifa única el período es de un solo día y el valor es el menor frente al avisado |
| [RN-225](DETALLE_REGLAS.md#rn-225) | media | Sí | Con valor neto positivo se registra el concepto de liquidación del siniestro con origen G |

## 6. Reglas por tabla

| Tabla | Reglas | RN |
|---|---|---|
| `AMNTOS_SNSTROS` | 2 | [RN-211](DETALLE_REGLAS.md#rn-211), [RN-229-D](DETALLE_REGLAS.md#rn-229-d) |
| `LQDCNES` | 4 | [RN-214-B](DETALLE_REGLAS.md#rn-214-b), [RN-227-C](DETALLE_REGLAS.md#rn-227-c), [RN-225](DETALLE_REGLAS.md#rn-225), [RN-229-F](DETALLE_REGLAS.md#rn-229-f) |
| `LQDCNES_DTLLE` | 8 | [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-214-B](DETALLE_REGLAS.md#rn-214-b), [RN-227-A](DETALLE_REGLAS.md#rn-227-a), [RN-227-B](DETALLE_REGLAS.md#rn-227-b), [RN-225](DETALLE_REGLAS.md#rn-225), [RN-229-C](DETALLE_REGLAS.md#rn-229-c), [RN-229-E](DETALLE_REGLAS.md#rn-229-e), [RN-229-F](DETALLE_REGLAS.md#rn-229-f) |
| `RCHZOS_NVDDES` | 1 | [RN-207](DETALLE_REGLAS.md#rn-207) |
| `RSGOS_VGNTES` | 1 | [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) |
| `RSGOS_VGNTES_AVLOR` | 1 | [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) |
| `RSGOS_VGNTES_NVDDES` | 1 | [RN-208-B](DETALLE_REGLAS.md#rn-208-b) |
| `VLRES_LQDCION` | 8 | [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-214-A](DETALLE_REGLAS.md#rn-214-a), [RN-214-B](DETALLE_REGLAS.md#rn-214-b), [RN-214-C](DETALLE_REGLAS.md#rn-214-c), [RN-227-A](DETALLE_REGLAS.md#rn-227-a), [RN-225](DETALLE_REGLAS.md#rn-225), [RN-229-C](DETALLE_REGLAS.md#rn-229-c), [RN-229-E](DETALLE_REGLAS.md#rn-229-e) |
| `VLRES_PRDCTO` | 1 | [RN-093](DETALLE_REGLAS.md#rn-093) |
| `VLRES_SNSTROS` | 2 | [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17), [RN-229-B](DETALLE_REGLAS.md#rn-229-b) |

## 7. Reglas por unidad de código de la forma

| Origen | Reglas | RN |
|---|---|---|
| `BUSCAR_ASEGURADO` | 1 | [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) |
| `Commit implicito del bloque VSN` | 1 | [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) |
| `FU_BORRA_AMNTOS` | 1 | [RN-229-D](DETALLE_REGLAS.md#rn-229-d) |
| `FU_BORRA_LIQ` | 2 | [RN-229-E](DETALLE_REGLAS.md#rn-229-e), [RN-229-F](DETALLE_REGLAS.md#rn-229-f) |
| `KEY-COMMIT` | 1 | [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) |
| `KEY-DELREC (VSN)` | 1 | [RN-229-A](DETALLE_REGLAS.md#rn-229-a) |
| `POST-DELETE (VSN)` | 1 | [RN-229-A](DETALLE_REGLAS.md#rn-229-a) |
| `POST-INSERT (VSN)` | 1 | [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) |
| `POST-UPDATE (VSN)` | 1 | [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) |
| `PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO)` | 1 | [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) |
| `PR_BORRA_VALOR` | 2 | [RN-229-B](DETALLE_REGLAS.md#rn-229-b), [RN-229-C](DETALLE_REGLAS.md#rn-229-c) |
| `PR_CAMBIA_LIQUIDACION` | 14 | [RN-215](DETALLE_REGLAS.md#rn-215), [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-216-A](DETALLE_REGLAS.md#rn-216-a), [RN-218-A](DETALLE_REGLAS.md#rn-218-a), [RN-218-B](DETALLE_REGLAS.md#rn-218-b), [RN-219-A](DETALLE_REGLAS.md#rn-219-a), [RN-219-B](DETALLE_REGLAS.md#rn-219-b), [RN-228-A](DETALLE_REGLAS.md#rn-228-a), [RN-228-B](DETALLE_REGLAS.md#rn-228-b), [RN-227-A](DETALLE_REGLAS.md#rn-227-a), [RN-227-B](DETALLE_REGLAS.md#rn-227-b), [RN-227-C](DETALLE_REGLAS.md#rn-227-c), [RN-227-D](DETALLE_REGLAS.md#rn-227-d), [RN-225](DETALLE_REGLAS.md#rn-225) |
| `PR_CAMBIO_SEGURO` | 12 | [RN-205](DETALLE_REGLAS.md#rn-205), [RN-206](DETALLE_REGLAS.md#rn-206), [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07), [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08), [RN-207](DETALLE_REGLAS.md#rn-207), [RN-208-A](DETALLE_REGLAS.md#rn-208-a), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11), [RN-209](DETALLE_REGLAS.md#rn-209), [RN-208-B](DETALLE_REGLAS.md#rn-208-b), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-210-A](DETALLE_REGLAS.md#rn-210-a), [RN-210-B](DETALLE_REGLAS.md#rn-210-b) |
| `PR_CORREGIR_LIQ_AUMENTOS` | 6 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-213](DETALLE_REGLAS.md#rn-213), [RN-214-A](DETALLE_REGLAS.md#rn-214-a), [RN-214-B](DETALLE_REGLAS.md#rn-214-b), [RN-214-C](DETALLE_REGLAS.md#rn-214-c) |
| `PR_ENVIA_LIQUIDACION` | 17 | [RN-215](DETALLE_REGLAS.md#rn-215), [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20), [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-216-A](DETALLE_REGLAS.md#rn-216-a), [RN-216-B](DETALLE_REGLAS.md#rn-216-b), [RN-217](DETALLE_REGLAS.md#rn-217), [RN-218-A](DETALLE_REGLAS.md#rn-218-a), [RN-218-B](DETALLE_REGLAS.md#rn-218-b), [RN-219-A](DETALLE_REGLAS.md#rn-219-a), [RN-219-B](DETALLE_REGLAS.md#rn-219-b), [RN-220-A](DETALLE_REGLAS.md#rn-220-a), [RN-220-B](DETALLE_REGLAS.md#rn-220-b), [RN-220-C](DETALLE_REGLAS.md#rn-220-c), [RN-224](DETALLE_REGLAS.md#rn-224), [RN-222](DETALLE_REGLAS.md#rn-222), [RN-223](DETALLE_REGLAS.md#rn-223), [RN-225](DETALLE_REGLAS.md#rn-225) |
| `VALIDAR_CUOTA` | 1 | [RN-211](DETALLE_REGLAS.md#rn-211) |
| `WHEN-NEW-FORM-INSTANCE` | 1 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) |
| `WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO)` | 13 | [RN-093](DETALLE_REGLAS.md#rn-093), [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02), [RN-099](DETALLE_REGLAS.md#rn-099), [RN-094](DETALLE_REGLAS.md#rn-094), [RN-098](DETALLE_REGLAS.md#rn-098), [RN-097](DETALLE_REGLAS.md#rn-097), [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03), [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-095](DETALLE_REGLAS.md#rn-095), [RN-096](DETALLE_REGLAS.md#rn-096), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11), [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) |

## 8. Decisiones del aprobador

- DA-01: este paquete es dueño de la lógica de liquidación y aumentos
- DA-05: el cambio de seguro devuelve su resultado (corrección de `PR_CAMBIO_SEGURO`)
- DA-06: `VALIDA_CNCPTO_SIN` no se implementa (H-06)
- DA-08: usuario de entrada (H-23)
- H-13 y deducibles
- DA-13: los deducibles no se implementan (H-13)
- DA-16: modificar el valor avisado de un concepto ya registrado (H-02)
- DA-18: operaciones públicas de este paquete (sección 7)
- DA-19: decisiones del Gate 2 (revisión del diseño 1)
- DA-20: `SNA_PRDO` y `SNA_FCHA_PGO` no son columnas de `AVSOS_SNSTROS`
- DA-21: el `COMMIT` de `PRC_FINALIZAR_TRANSACCION` (sección 1) se mantiene
- DA-22: columnas que antes eran `-- PENDIENTE`
- DA-23: cerrar D-02 (`SNA_NMRO_ITEM` es el número de solicitud)
- DA-24: cerrar D-08 (borrado por concepto de deuda)
- DA-25: largo del concepto de valor en la entrada (D-10)
- DA-26: destino del inmueble y división política con las funciones de `PKG_OPERACION` (D-38 y D-39)
- DA-27: valor anterior de la novedad de aumento = constituido mensual previo (D-40)
- DA-28: la liquidación guarda el valor diario del periodo (D-41)
- DA-41: estado "Verificado por código" para los casos de falla de base que no se pueden provocar en DEV
- DA-42: resultado esperado de casos de falla de base (registro)
- DA-43: `TC-RN-208-B-1` se acepta con 1101 y queda ejecutado
- DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)
- DA-47: estado "No aplica a la API" para los casos sin resultado observable en la API
