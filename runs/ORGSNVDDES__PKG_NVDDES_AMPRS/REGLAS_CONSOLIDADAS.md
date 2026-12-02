# Reglas de negocio consolidadas: ORGSNVDDES

**Paquete objetivo:** `PKG_NVDDES_AMPRS`  
**Alcance:** F1, F2, F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13, F14, F15, F16, F17, F18, F19, F20, F21  
**Reglas:** 175 (154 aplican, 21 descartadas)  
**Catálogo:** aprobado por jidiaz el 2026-11-18 (vigente)  
**Generado por la fábrica de reglas:** 2026-11-24

> Resumen de las reglas extraídas del código y la documentación de la forma, con un título corto por regla (la primera frase de su descripción; se puede reemplazar en `reglas_titulos.json`). Cada RN enlaza a su ficha en [DETALLE_REGLAS.md](DETALLE_REGLAS.md), con la descripción completa, la condición, el origen en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador.

## 1. Resumen

| Medida | Valor |
|---|---|
| Modo de aplicación (todas) | adaptada: 25, descartada: 21, directa: 129 |
| Tipo (las que aplican) | auditoria: 3, calculo: 15, estado: 16, integracion: 17, persistencia: 21, precondicion: 39, seguridad: 2, validacion_campo: 41 |
| Confianza (las que aplican) | alta: 138, baja: 2, media: 14 |
| Origen (las que aplican) | forma: 154, requerimiento: 0 |
| Documentadas en el catálogo de la forma | 65 |

## 2. Reglas que aplican

### F1 (1)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-001](DETALLE_REGLAS.md#rn-001) | Con módulo 3 se deshabilitan las novedades de ingreso, retiro, cesión y similares | seguridad | adaptada | alta | - |

### F2 (16)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) | Se marca si la solicitud tiene seguro vigente y si tiene valor de cuota | estado | directa | alta | - |
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | Se informa si la solicitud ingresó por un convenio vigente | precondicion | adaptada | alta | - |
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | Se cargan los datos de la solicitud en estudio: póliza, arrendatario, canon y límites | estado | directa | alta | - |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Si la solicitud no existe en estudio, vigentes ni recibos, se informa que no existe | validacion_campo | directa | alta | - |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | Se carga la dirección de riesgo del inmueble, o la de estudio si no existe | estado | directa | alta | - |
| [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) | El arrendatario vigente se toma de la solicitud o, si no hay, de los recibos | estado | directa | alta | - |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | Solo se informa si la póliza consultada pertenece a otra sucursal | precondicion | adaptada | alta | - |
| [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) | Se determinan las fechas de ingreso del canon, la cuota y los amparos adicionales | calculo | directa | alta | - |
| [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) | Se determinan las fechas de aumento y de retiro del canon, la cuota y los adicionales | calculo | directa | alta | - |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | Se obtienen el nombre y estado de la póliza y el período de la novedad | estado | directa | alta | - |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | La fecha de la novedad depende del certificado, su estado y el período de cierre | calculo | adaptada | alta | F8, F11 |
| [RN-045](DETALLE_REGLAS.md#rn-045) | No se permite trabajar en la solicitud sin haber digitado su número | precondicion | adaptada | alta | - |
| [RN-044](DETALLE_REGLAS.md#rn-044) | Sin novedad escogida se rechaza la solicitud; con novedad se despliegan sus datos | precondicion | adaptada | alta | - |
| [RN-004](DETALLE_REGLAS.md#rn-004) | No se permiten novedades en pólizas del NIT de Aseguradora El Libertador | precondicion | directa | alta | - |
| [RN-002](DETALLE_REGLAS.md#rn-002) | Una póliza individual no admite novedades, aunque esta rama nunca se alcanza | precondicion | directa | alta | - |
| [RN-003](DETALLE_REGLAS.md#rn-003) | Las pólizas de cumplimiento (garantía 820) no admiten novedades | precondicion | directa | alta | - |

### F3 (32)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | Los valores del amparo se cargan de los vigentes, los históricos o los conceptos del amparo | calculo | adaptada | alta | F6, F9 |
| [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13) | El valor asegurado nuevo se calcula por prima salvo que el amparo permita modificarlo | calculo | directa | alta | - |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | En cláusula penal el valor asegurado se calcula y se habilita el IVA para destino comercial | calculo | directa | alta | - |
| [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23) | Con la póliza no vigente solo se permite la cesión y se rechazan las demás novedades | precondicion | directa | alta | F4, F5, F6 (+7) |
| [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24) | Los amparos 02 y 03 no admiten novedades y los de límite de tiempo rechazan algunas | precondicion | directa | alta | F6, F5, F9 (+6) |
| [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25) | El ingreso solo se hace desde Operación y se bloquea si el retiro es del mismo período | precondicion | adaptada | alta | - |
| [RN-015](DETALLE_REGLAS.md#rn-015) | Una solicitud ya asegurada por un amparo no puede ingresar de nuevo por ese amparo | precondicion | directa | media | - |
| [RN-007](DETALLE_REGLAS.md#rn-007) | No se ingresa la cuota de administración si la solicitud ya la tiene asegurada | precondicion | directa | alta | - |
| [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) | El ingreso solo procede con fecha de máximo doce meses atrás y amparos distintos de 02 y 03 | precondicion | directa | media | - |
| [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) | En el ingreso se omite la cuota en cero y se rechaza el amparo ya asegurado | precondicion | directa | alta | - |
| [RN-006](DETALLE_REGLAS.md#rn-006) | Con ingreso, todos los valores nuevos deben tener la misma fecha de novedad | validacion_campo | directa | alta | - |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | El tipo de inmueble debe corresponder al destino antes de guardar | validacion_campo | directa | alta | F4, F5, F6 (+7) |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | El amparo 11 de un inmueble comercial exige área mayor que cero salvo en novedad 02 | validacion_campo | directa | alta | F4, F5, F6 (+7) |
| [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22) | Con póliza vigente y novedad distinta de retiro se rechaza al arrendatario restringido | seguridad | directa | alta | F5, F6, F7 (+5) |
| [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) | El concepto de valor debe existir para el ramo y el concepto 04 toma el valor de renta | validacion_campo | directa | alta | - |
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Con ingreso de solo la cuota se trata como aumento y se ajusta el contador | calculo | directa | alta | - |
| [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) | Los valores de canon y renta digitados se guardan para validar los demás conceptos | calculo | adaptada | alta | - |
| [RN-008](DETALLE_REGLAS.md#rn-008) | Un inmueble de destino comercial toma tipo de aumento, porcentaje e IVA de parámetros | calculo | directa | alta | - |
| [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) | Cualquier cambio en los datos de dirección marca que debe actualizarse la dirección existente | estado | adaptada | alta | F5, F9 |
| [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) | Si la póliza no tiene certificado se crea uno nuevo con numeración de extractos | calculo | directa | alta | - |
| [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44) | La cuota de administración reemplaza el rastro de novedad previo con la misma fecha | persistencia | directa | alta | - |
| [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45) | Al terminar se actualizan destino y tipo del inmueble de la solicitud si cambiaron | persistencia | directa | alta | - |
| [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) | La dirección de riesgo se inserta con la ciudad principal y se actualiza si ya existe | persistencia | directa | alta | - |
| [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47) | Al ingresar el amparo básico sin datos de contrato se crean por cada concepto vigente | persistencia | directa | alta | - |
| [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) | Al validar una dirección distinta de la original se actualiza o inserta la dirección de riesgo | persistencia | adaptada | alta | - |
| [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50) | Las novedades de ingreso o reactivación registran una fila por cada valor nuevo mayor a cero | persistencia | directa | alta | - |
| [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) | La primera novedad de la solicitud pasa por la validación manual de operación | integracion | directa | alta | - |
| [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39) | Un rechazo se consulta por código y ramo, y según su tipo bloquea o pide confirmación | validacion_campo | adaptada | alta | F15 |
| [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40) | Tras un rechazo no bloqueante el usuario decide si lo registra o continúa la novedad | integracion | adaptada | alta | F15 |
| [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42) | La novedad se aplica por registro y un mensaje de restringido se trata como aviso | integracion | directa | alta | - |
| [RN-009](DETALLE_REGLAS.md#rn-009) | En la cláusula penal sin mensaje se guarda el IVA elegido por el usuario | precondicion | directa | alta | - |
| [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43) | Cuando hubo rechazo no bloqueante se audita la diferencia de valor sobre el límite permitido | auditoria | directa | media | - |

### F4 (10)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | Con convenio vigente, el amparo integral no admite aumentos y la cesión no toma sus tasas | precondicion | adaptada | alta | F6, F9, F8 |
| [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26) | El retiro solo se hace desde Operación y borra los vigentes que quedan sin amparo básico | precondicion | directa | alta | - |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Si la solicitud está siniestrada se pregunta si se rechaza la novedad de retiro | estado | adaptada | alta | - |
| [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) | Un amparo con daños y faltantes vigente debe retirarse antes que los demás amparos | precondicion | directa | alta | - |
| [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51) | Las novedades de aumento, cesión y retiro registran solo los valores que cambiaron | persistencia | directa | alta | F6, F8, F9 |
| [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) | La devolución del período traslada las novedades 09 a la tabla de novedades definitiva | persistencia | directa | alta | - |
| [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) | Un retiro sin amparo básico borra todos los registros vigentes de la solicitud | persistencia | directa | alta | - |
| [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54) | El retiro del amparo básico retira todos los amparos del ramo con valor cero | integracion | directa | alta | - |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | La suspensión de pagos por retiro confirma o levanta error según el mensaje recibido | integracion | directa | media | - |
| [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) | Al quedar sin riesgos vigentes el retiro suspende el siniestro y registra la novedad | estado | directa | alta | - |

### F5 (4)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) | La modificación de datos exige solicitud asegurada y módulo de Operación | precondicion | directa | alta | - |
| [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) | La modificación de datos del inmueble exige una dirección | validacion_campo | directa | alta | - |
| [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52) | Las novedades de modificación, devolución y cuota registran una sola fila con concepto 01 | persistencia | directa | alta | F10, F11, F13 |
| [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) | El cambio de dirección registra la novedad de modificación si no hay mensaje de error | persistencia | directa | alta | - |

### F6 (9)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-013](DETALLE_REGLAS.md#rn-013) | En indemnizaciones el aumento solo se permite según el estado de pago y del siniestro | estado | directa | alta | - |
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | El valor del amparo solo se edita si el amparo permite modificar valores asegurados | estado | adaptada | alta | - |
| [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27) | El aumento no puede dejar el valor asegurado en cero salvo en la cuota de administración | validacion_campo | directa | alta | - |
| [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) | El valor asegurado de un aumento no puede ser cero salvo en la cuota de administración | validacion_campo | directa | alta | - |
| [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67) | En indemnizaciones el aumento ajusta el valor del ajuste del siniestro o lo crea | persistencia | directa | alta | - |
| [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) | Un aumento de valor asegurado se valida, puede rechazarse y exige certificado de la póliza | integracion | adaptada | alta | - |
| [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66) | Un aumento del canon del amparo básico también aumenta la cláusula penal automáticamente | integracion | directa | alta | - |
| [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) | Un rechazo no bloqueante en el aumento deja auditoría por exceder el límite permitido | auditoria | directa | media | - |
| [RN-012](DETALLE_REGLAS.md#rn-012) | Un aumento con cambios registra la novedad y sin cambios se revierte | precondicion | directa | alta | - |

### F7 (3)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-014](DETALLE_REGLAS.md#rn-014) | El reingreso se rechaza solo para los amparos 02 y 03, sin exigir el amparo básico | precondicion | directa | baja | - |
| [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) | El reingreso exige haber estado asegurado, retiro menor de doce meses y sin retiro automático | precondicion | directa | alta | - |
| [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) | Al reingresar se ejecuta el reingreso, se graba la novedad 05 y se confirma | integracion | directa | alta | - |

### F8 (21)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-018](DETALLE_REGLAS.md#rn-018) | La póliza destino de la cesión debe existir y estar vigente | estado | directa | alta | - |
| [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72) | Para aplicar la cesión es obligatorio indicar la póliza destino | precondicion | directa | alta | - |
| [RN-019](DETALLE_REGLAS.md#rn-019) | La cesión exige un retiro previo del amparo en la póliza actual | precondicion | directa | alta | - |
| [RN-020](DETALLE_REGLAS.md#rn-020) | El mes del retiro debe coincidir con el período si la póliza destino se expidió en ese mes | precondicion | directa | alta | - |
| [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73) | La cesión de contrato solo aplica al amparo básico 01 | precondicion | directa | alta | - |
| [RN-021](DETALLE_REGLAS.md#rn-021) | La solicitud no puede seguir vigente en riesgos asegurados para ceder el contrato | precondicion | directa | alta | - |
| [RN-017](DETALLE_REGLAS.md#rn-017) | La póliza destino de la cesión no puede ser la misma póliza de origen | validacion_campo | directa | alta | - |
| [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) | Se detecta si el siniestro tiene otra suspensión no levantada además de la del retiro | calculo | directa | media | - |
| [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81) | La liquidación de la cesión usa IVA y tasa vigentes y rechaza asistencia no contratada en el destino | calculo | directa | alta | - |
| [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) | El cobro de primas entre retiro y siguiente cobro no se ejecuta en la cesión por tasas sin asignar | calculo | directa | media | - |
| [RN-022](DETALLE_REGLAS.md#rn-022) | Al cerrar la cesión, la estrategia 3 de una póliza tipo C pasa a 5 | calculo | directa | alta | - |
| [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) | Con un solo contrato vigente la cesión traslada contrato y documentos de siniestro a la nueva póliza | persistencia | directa | alta | - |
| [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) | La cesión copia a la nueva póliza los últimos límites de indemnización y cobertura | persistencia | directa | alta | - |
| [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) | Con siniestro, la cesión traslada siniestros y deudas a la nueva póliza y levanta la suspensión | estado | directa | alta | - |
| [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82) | La cesión registra la novedad con la prima retroactiva y actualiza los valores del certificado | persistencia | directa | alta | - |
| [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85) | Las cuotas del amparo con fecha desde el período se copian a la nueva póliza | persistencia | directa | alta | - |
| [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) | Sin otra suspensión, la cesión genera liquidación y reactiva el pago del siniestro | integracion | directa | media | - |
| [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) | Tras reactivar el pago se traslada el límite de indemnización y se borra la liquidación negativa | validacion_campo | directa | alta | - |
| [RN-NEW-80](DETALLE_REGLAS.md#rn-new-80) | El ingreso del básico en la nueva póliza usa la fecha de ingreso original del riesgo | integracion | directa | alta | - |
| [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) | Los amparos adicionales vigentes pasan a la nueva póliza con sus últimos valores y fecha de ingreso | integracion | directa | media | - |
| [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86) | Al cerrar la cesión se actualiza la póliza de la solicitud, se graba la novedad y se confirma | persistencia | directa | alta | - |

### F9 (11)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) | Se identifica el amparo de hogar y su valor asegurado vigente | estado | directa | media | F2 |
| [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) | Cada novedad abre su ventana y casi todas exigen estar en el módulo de Operación | precondicion | adaptada | alta | F8, F5, F10 (+4) |
| [RN-023](DETALLE_REGLAS.md#rn-023) | El cambio de inmueble solo se permite para el amparo básico | precondicion | directa | alta | - |
| [RN-010](DETALLE_REGLAS.md#rn-010) | En el cambio de inmueble con novedad jurídica el canon no puede aumentar | estado | directa | alta | - |
| [RN-011](DETALLE_REGLAS.md#rn-011) | Un canon que sube más de 40% exige confirmar reestudio y queda auditado | precondicion | adaptada | alta | - |
| [RN-024](DETALLE_REGLAS.md#rn-024) | El valor asegurado del cambio de inmueble no puede ser cero | validacion_campo | directa | alta | - |
| [RN-025](DETALLE_REGLAS.md#rn-025) | La dirección del nuevo inmueble es obligatoria para aplicar el cambio de inmueble | precondicion | directa | alta | - |
| [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) | El cambio de inmueble registra la nueva dirección y la novedad si no hay error | persistencia | directa | alta | - |
| [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci) | Con anexo de hogar el cambio de inmueble lo retira siempre antes de continuar | integracion | directa | media | - |
| [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) | El cambio de inmueble valida cada valor y lo aplica como una novedad de aumento | integracion | adaptada | alta | - |
| [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) | El cambio de inmueble retira los amparos adicionales del ramo salvo el de hogar | integracion | adaptada | alta | - |

### F10 (9)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-031](DETALLE_REGLAS.md#rn-031) | Sin fecha de retiro del amparo de cláusula penal no se permite la devolución | precondicion | directa | alta | - |
| [RN-047](DETALLE_REGLAS.md#rn-047) | Una tasa de riesgo nula o en cero impide la devolución de primas | precondicion | directa | alta | - |
| [RN-027](DETALLE_REGLAS.md#rn-027) | Con la cláusula penal la devolución no puede ser menor a 1 peso | validacion_campo | directa | alta | - |
| [RN-028](DETALLE_REGLAS.md#rn-028) | La devolución no puede superar la prima neta de referencia del amparo | validacion_campo | directa | alta | - |
| [RN-029](DETALLE_REGLAS.md#rn-029) | La devolución de cláusula penal no se permite pasado un año desde el ingreso del amparo | estado | directa | alta | - |
| [RN-030](DETALLE_REGLAS.md#rn-030) | Con siniestros del amparo de cláusula penal en la solicitud no se permite la devolución | estado | directa | alta | - |
| [RN-048](DETALLE_REGLAS.md#rn-048) | Se validan las primas antes de exigir que el valor de devolución no sea nulo | precondicion | directa | alta | - |
| [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) | Una devolución mayor a 200000 requiere confirmación; si se rechaza, no se ejecuta | validacion_campo | adaptada | alta | F11 |
| [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88) | La devolución de primas por solicitud exige razón y registra la novedad si no hay error | integracion | directa | alta | - |

### F11 (3)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-049](DETALLE_REGLAS.md#rn-049) | La devolución por póliza exige indicar la póliza y el valor a devolver | precondicion | directa | alta | - |
| [RN-046](DETALLE_REGLAS.md#rn-046) | La póliza de devolución debe existir con la misma compañía y sucursal del usuario | validacion_campo | directa | alta | - |
| [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) | La devolución de primas por póliza exige razón y registra la novedad si no hay error | integracion | directa | alta | - |

### F12 (2)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) | El retiro de cuota deja su rastro en el historial de cuotas y registra la novedad 15 | persistencia | directa | alta | - |
| [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) | El retiro de cuota de administración se ejecuta como un aumento a cero | precondicion | directa | alta | - |

### F13 (3)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-005](DETALLE_REGLAS.md#rn-005) | Sin dirección registrada solo se permite digitarla con novedad 17 y módulo 2 | precondicion | adaptada | alta | - |
| [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) | La novedad 17 solo abre la ventana de dirección si no existe dirección de riesgo | precondicion | directa | alta | - |
| [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93) | Al salir se exigen dirección y ciudad; si están completas se registra la novedad de ingreso | precondicion | directa | alta | F17 |

### F14 (1)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Se reliquida el riesgo con la nueva tasa del amparo si hay código y descripción | integracion | adaptada | media | - |

### F17 (4)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-026-DIR](DETALLE_REGLAS.md#rn-026-dir) | Sin servicio de asistencia en la ciudad no se inserta la dirección de un riesgo con amparo externo | validacion_campo | directa | alta | F13 |
| [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) | Al insertar una dirección se asignan el usuario y la fecha de modificación | auditoria | directa | alta | F13 |
| [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91) | Al confirmar, se inserta la dirección de riesgo de la solicitud | persistencia | directa | alta | F13 |
| [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) | Al confirmar, se permite actualizar la dirección de riesgo, sin eliminarla ni consultarla | persistencia | directa | baja | F13 |

### F19 (9)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-032](DETALLE_REGLAS.md#rn-032) | La fecha de novedad es obligatoria | validacion_campo | directa | alta | - |
| [RN-033](DETALLE_REGLAS.md#rn-033) | La fecha de novedad no puede ser anterior a la fecha de ingreso del canon | validacion_campo | directa | alta | - |
| [RN-034](DETALLE_REGLAS.md#rn-034) | Sin fecha de ingreso, la fecha no puede ser anterior al canon ni a la fecha de la póliza | validacion_campo | directa | alta | - |
| [RN-035](DETALLE_REGLAS.md#rn-035) | La fecha de novedad debe corresponder al día primero del mes | validacion_campo | directa | alta | - |
| [RN-036](DETALLE_REGLAS.md#rn-036) | El año de la fecha de novedad no puede ser anterior al año pasado | validacion_campo | directa | alta | - |
| [RN-037](DETALLE_REGLAS.md#rn-037) | La fecha de novedad no puede superar el mes siguiente al actual | validacion_campo | directa | alta | - |
| [RN-038](DETALLE_REGLAS.md#rn-038) | La fecha de novedad no puede ser anterior a doce meses atrás | validacion_campo | directa | alta | - |
| [RN-039](DETALLE_REGLAS.md#rn-039) | En el ingreso de la cuota la fecha debe coincidir con la fecha del período | validacion_campo | directa | media | - |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | La fecha digitada del canon sirve de fecha de referencia para los demás conceptos | calculo | adaptada | alta | - |

### F20 (12)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-042-SES](DETALLE_REGLAS.md#rn-042-ses) | La ciudad del inmueble debe estar autorizada para la sucursal y existir en el catálogo | validacion_campo | directa | alta | - |
| [RN-040-SES](DETALLE_REGLAS.md#rn-040-ses) | El estrato del inmueble debe estar entre 1 y 7 | validacion_campo | directa | alta | - |
| [RN-041-SES](DETALLE_REGLAS.md#rn-041-ses) | El área del inmueble debe estar entre 1 y 400 metros cuadrados | validacion_campo | directa | alta | - |
| [RN-042-DRC](DETALLE_REGLAS.md#rn-042-drc) | La ciudad del inmueble en el cambio debe estar autorizada para la sucursal y existir | validacion_campo | directa | alta | F9 |
| [RN-042-DRC2](DETALLE_REGLAS.md#rn-042-drc2) | La ciudad del inmueble en la segunda pantalla de cambio debe estar dentro de la cobertura | validacion_campo | directa | alta | F5 |
| [RN-042-DIR](DETALLE_REGLAS.md#rn-042-dir) | La ciudad de la dirección del inmueble debe estar dentro de las zonas de cobertura | validacion_campo | directa | alta | F13, F17 |
| [RN-040-DRC](DETALLE_REGLAS.md#rn-040-drc) | El estrato del nuevo inmueble, si se informa, debe estar entre 1 y 7 | validacion_campo | directa | alta | F9 |
| [RN-040-DRC2](DETALLE_REGLAS.md#rn-040-drc2) | El estrato del inmueble en la segunda pantalla de cambio, si se informa, debe estar entre 1 y 7 | validacion_campo | directa | alta | F5 |
| [RN-040-DIR](DETALLE_REGLAS.md#rn-040-dir) | El estrato de la dirección del inmueble, si se informa, debe estar entre 1 y 7 | validacion_campo | directa | alta | F13, F17 |
| [RN-041-DRC](DETALLE_REGLAS.md#rn-041-drc) | El área del nuevo inmueble, si se informa, debe estar entre 1 y 400 m² | validacion_campo | directa | alta | F9 |
| [RN-041-DRC2](DETALLE_REGLAS.md#rn-041-drc2) | El área del inmueble en la segunda pantalla de cambio debe estar entre 1 y 400 m² | validacion_campo | directa | alta | F5 |
| [RN-041-DIR](DETALLE_REGLAS.md#rn-041-dir) | El área de la dirección del inmueble, si se informa, debe estar entre 1 y 400 m² | validacion_campo | directa | alta | F13, F17 |

### F21 (4)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-043-SES](DETALLE_REGLAS.md#rn-043-ses) | En el ingreso la dirección del inmueble se estandariza y se rechaza si queda vacía | validacion_campo | directa | alta | F3 |
| [RN-043-DRC](DETALLE_REGLAS.md#rn-043-drc) | La dirección del nuevo inmueble se estandariza y es error si queda vacía o con mensaje | validacion_campo | directa | alta | F9 |
| [RN-043-DRC2](DETALLE_REGLAS.md#rn-043-drc2) | La dirección del inmueble en la segunda pantalla se estandariza antes de pasar al teléfono | validacion_campo | directa | alta | F5 |
| [RN-043-DIR](DETALLE_REGLAS.md#rn-043-dir) | La dirección del inmueble se estandariza y luego el cursor avanza al teléfono | validacion_campo | directa | media | F13, F17 |


## 3. Reglas adaptadas (forma frente a API)

| RN | Regla | Cómo cambia en la API |
|---|---|---|
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | Se informa si la solicitud ingresó por un convenio vigente | Si la solicitud ingresó por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR con Estado 'V' y Vigencia_Fin no vencida)… |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | Solo se informa si la póliza consultada pertenece a otra sucursal | Si la póliza no se encuentra para la sucursal y compañía del parámetro (POL_TPOPLZA = 'C')… |
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | Los valores del amparo se cargan de los vigentes, los históricos o los conceptos del amparo | Para cada concepto de valor del amparo: valor vigente (RSGOS_VGNTES_AVLOR); si no hay, el último histórico (RSGOS_RCBOS_AVLOR); si no… |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | La fecha de la novedad depende del certificado, su estado y el período de cierre | Calcula la fecha del período: con certificado distinto de 0 compara con el período BUSCAR_PERIODO… |
| [RN-001](DETALLE_REGLAS.md#rn-001) | Con módulo 3 se deshabilitan las novedades de ingreso, retiro, cesión y similares | Si p_codigo_modulo = '3' (Indemnización) se rechaza (código de resultado + mensaje) cualquier operación de ingreso, retiro, cambio de inmueble… |
| [RN-045](DETALLE_REGLAS.md#rn-045) | No se permite trabajar en la solicitud sin haber digitado su número | p_solicitud es obligatorio |
| [RN-044](DETALLE_REGLAS.md#rn-044) | Sin novedad escogida se rechaza la solicitud; con novedad se despliegan sus datos | El tipo de novedad es obligatorio (lo determina la operación invocada o un parámetro) |
| [RN-005](DETALLE_REGLAS.md#rn-005) | Sin dirección registrada solo se permite digitarla con novedad 17 y módulo 2 | Si la solicitud no tiene dirección de riesgo ('R'), ni 'E', ni por ARRNDTRIOS… |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | Con convenio vigente, el amparo integral no admite aumentos y la cesión no toma sus tasas | Si la solicitud ingresó por convenio vigente: con amparo '08' y novedad 04 se rechaza… |
| [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25) | El ingreso solo se hace desde Operación y se bloquea si el retiro es del mismo período | Ingreso solo desde módulo '2' |
| [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) | Cada novedad abre su ventana y casi todas exigen estar en el módulo de Operación | Cada operación valida su módulo: cambio de inmueble (07), cesión (06), modificación (03), retiro de cuota (15), dirección (17), reingreso (05)… |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Si la solicitud está siniestrada se pregunta si se rechaza la novedad de retiro | Si NOVEDAD_JURIDICO_AMPARO = 1 (siniestrada) se exige el parámetro p_continua_siniestrada = 'S'; si no viene… |
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | El valor del amparo solo se edita si el amparo permite modificar valores asegurados | En aumento (F6) el valor asegurado enviado solo se acepta si el amparo tiene APR_MDFCA_VLRES = 'S' |
| [RN-011](DETALLE_REGLAS.md#rn-011) | Un canon que sube más de 40% exige confirmar reestudio y queda auditado | Sin novedad jurídica y concepto '01': si NUEVO_VALOR > RVL_VLOR * 1.40 se exige p_acepta_reestudio = 'S'; si no… |
| [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) | Una devolución mayor a 200000 requiere confirmación; si se rechaza, no se ejecuta | Si el valor de la devolución supera 200000 se exige el parámetro p_confirma_devolucion_alta = 'S'; si no viene… |
| [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) | Los valores de canon y renta digitados se guardan para validar los demás conceptos | Los valores de los conceptos '03' (valor RYR) y la fecha del concepto '01' (canon)… |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | La fecha digitada del canon sirve de fecha de referencia para los demás conceptos | La fecha de novedad del concepto '01' (canon) del mismo envío es la ancla para validar los demás conceptos (R-G1-063) |
| [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) | Cualquier cambio en los datos de dirección marca que debe actualizarse la dirección existente | Si algún dato de dirección (ciudad, dirección, estrato, área) cambia respecto al registro existente, se actualiza la dirección 'R' ya existente… |
| [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) | Al validar una dirección distinta de la original se actualiza o inserta la dirección de riesgo | En ingreso con amparo '01' u '11', si la dirección enviada difiere de la existente se actualiza la dirección 'R'… |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Se reliquida el riesgo con la nueva tasa del amparo si hay código y descripción | Reliquidación con nueva tasa (F14): el amparo y su descripción/código son obligatorios… |
| [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39) | Un rechazo se consulta por código y ramo, y según su tipo bloquea o pide confirmación | Rechazo devuelto por validación manual: se consulta RCHZOS_NVDDES; si no existe el código, se rechaza ('El código arrojado como error no existe.') |
| [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40) | Tras un rechazo no bloqueante el usuario decide si lo registra o continúa la novedad | Si hay rechazo no bloqueante y el parámetro p_rechazar_novedad = 'S' (solo con fecha >= SYSDATE - 12 meses)… |
| [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) | Un aumento de valor asegurado se valida, puede rechazarse y exige certificado de la póliza | En aumento, por cada concepto se ejecuta PRC_VALIDA_MANUAL; con fecha < SES_FCHA_INGRSO el rechazo es 5 |
| [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) | El cambio de inmueble valida cada valor y lo aplica como una novedad de aumento | En cambio de inmueble, por cada concepto se ejecuta PRC_VALIDA_MANUAL con novedad 07 |
| [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) | El cambio de inmueble retira los amparos adicionales del ramo salvo el de hogar | Tras los valores, se retiran los amparos adicionales del ramo (APR_TPO_AMPRO = 'A' y sin tarificación externa)… |

## 4. Reglas descartadas (21)

| Id | Regla | Motivo |
|---|---|---|
| [R-G1-002](DETALLE_REGLAS.md#r-g1-002) | Al abrir la forma se fijan los códigos de novedad y se limpian los datos de la solicitud | Variables GLOBAL de pantalla (códigos de novedad y banderas); en la API son constantes del paquete |
| [R-G1-003](DETALLE_REGLAS.md#r-g1-003) | Al iniciar se consultan coberturas y amparos y se oculta la marca de IVA | Navegación y consulta de bloques de la pantalla, más código del generador de Forms |
| [R-G1-004](DETALLE_REGLAS.md#r-g1-004) | El encabezado muestra el usuario de base de datos y oculta los botones de ayuda | Encabezado y botones de barra: pantalla pura |
| [R-G1-005](DETALLE_REGLAS.md#r-g1-005) | Al salir de la forma se conserva el número de solicitud para las formas llamadas | POST-FORM con CALL_FORM: navegación entre formas |
| [R-G1-006](DETALLE_REGLAS.md#r-g1-006) | Con novedad de ingreso se habilitan dirección, destino y tipo del inmueble | Habilitar campos de pantalla |
| [R-G1-007](DETALLE_REGLAS.md#r-g1-007) | Tras elegir la novedad el cursor pasa al código del amparo | Navegación de cursor |
| [R-G1-009](DETALLE_REGLAS.md#r-g1-009) | Consulta el significado de un código de dominio y deja el valor devuelto vacío | Código del generador (CGDV$): resuelve significado de dominio para mostrar en pantalla |
| [R-G1-010](DETALLE_REGLAS.md#r-g1-010) | Traduce errores conocidos de la forma a alertas de precaución y detiene la operación | Traducción de errores de Forms a alertas: pantalla pura |
| [R-G1-011](DETALLE_REGLAS.md#r-g1-011) | Ante un error en dirección o solicitud se muestra el mensaje y se detiene la operación | ON-ERROR y rutinas del generador: manejo de errores de pantalla |
| [R-G1-015](DETALLE_REGLAS.md#r-g1-015) | El número de solicitud se replica entre bloques y se despliegan sus datos | Copia de GLOBAL a ítems y navegación; TRAER_FECHA comentado |
| [R-G1-032](DETALLE_REGLAS.md#r-g1-032) | Los límites de cobertura e indemnización quedan siempre deshabilitados | Habilitar o deshabilitar campos |
| [R-G1-034](DETALLE_REGLAS.md#r-g1-034) | La consulta de límites de cobertura e indemnización está comentada y no se ejecuta | Código comentado (vigente false) |
| [R-G1-038](DETALLE_REGLAS.md#r-g1-038) | El botón de registro repite la validación de fechas iguales y el guardado | duplicada de R-G1-037 (mismo código en el botón CONTROL.REGISTRO) |
| [R-G1-052](DETALLE_REGLAS.md#r-g1-052) | El reingreso del adicional no compara la fecha de retiro del amparo básico | vigente false: no existe en la forma; vive en PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO (no disponible) |
| [R-G1-059](DETALLE_REGLAS.md#r-g1-059) | El ajuste de fecha de la cuota de administración en ingreso quedó desactivado | Código en comentario (vigente false) |
| [R-G1-084](DETALLE_REGLAS.md#r-g1-084) | Al cambiar la marca de IVA se recalcula el valor asegurado de la cláusula penal | Evento de checkbox y limpieza de bloques; en la API CHK_IVA es parámetro (ver R-G1-031) |
| [R-G1-091](DETALLE_REGLAS.md#r-g1-091) | Al consultar la solicitud se resuelven tipo y destino del inmueble y nombre de póliza | POST-QUERY del bloque SES, que no se consulta con EXECUTE_QUERY y probablemente no se dispara |
| [R-G1-122](DETALLE_REGLAS.md#r-g1-122) | Al abrir el bloque se limpia el teléfono y al cancelar se vuelve a la solicitud | Limpieza de campo y cierre de ventana |
| [R-G1-147](DETALLE_REGLAS.md#r-g1-147) | La cesión vuelve a verificar que el amparo tenga retiro en la póliza actual | duplicada de R-G1-138 (misma verificación del retiro; FECHA_RETIRO y certificado salen de la misma consulta) |
| [R-G1-157](DETALLE_REGLAS.md#r-g1-157) | La segunda pantalla de solicitud despliega los datos sin validar que haya novedades | duplicada de R-G1-013 (sin comportamiento adicional; confianza baja) |
| [R-G1-175](DETALLE_REGLAS.md#r-g1-175) | La búsqueda de tasas por amparo, póliza o riesgo no es verificable en este código | vigente false: BUSCAR_TASA comentado en CESION_CONTRATO y no disponible en el paquete |

## 5. Reglas por revisar (confianza media o baja, o no vigentes)

| RN | Confianza | Vigente | Regla |
|---|---|---|---|
| [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) | media | Sí | Se identifica el amparo de hogar y su valor asegurado vigente |
| [RN-014](DETALLE_REGLAS.md#rn-014) | baja | Sí | El reingreso se rechaza solo para los amparos 02 y 03, sin exigir el amparo básico |
| [RN-015](DETALLE_REGLAS.md#rn-015) | media | Sí | Una solicitud ya asegurada por un amparo no puede ingresar de nuevo por ese amparo |
| [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) | media | Sí | El ingreso solo procede con fecha de máximo doce meses atrás y amparos distintos de 02 y 03 |
| [RN-039](DETALLE_REGLAS.md#rn-039) | media | Sí | En el ingreso de la cuota la fecha debe coincidir con la fecha del período |
| [RN-043-DIR](DETALLE_REGLAS.md#rn-043-dir) | media | Sí | La dirección del inmueble se estandariza y luego el cursor avanza al teléfono |
| [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) | media | Sí | Se detecta si el siniestro tiene otra suspensión no levantada además de la del retiro |
| [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) | media | Sí | El cobro de primas entre retiro y siguiente cobro no se ejecuta en la cesión por tasas sin asignar |
| [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) | baja | Sí | Al confirmar, se permite actualizar la dirección de riesgo, sin eliminarla ni consultarla |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | media | Sí | Se reliquida el riesgo con la nueva tasa del amparo si hay código y descripción |
| [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43) | media | Sí | Cuando hubo rechazo no bloqueante se audita la diferencia de valor sobre el límite permitido |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | media | Sí | La suspensión de pagos por retiro confirma o levanta error según el mensaje recibido |
| [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) | media | Sí | Un rechazo no bloqueante en el aumento deja auditoría por exceder el límite permitido |
| [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci) | media | Sí | Con anexo de hogar el cambio de inmueble lo retira siempre antes de continuar |
| [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) | media | Sí | Sin otra suspensión, la cesión genera liquidación y reactiva el pago del siniestro |
| [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) | media | Sí | Los amparos adicionales vigentes pasan a la nueva póliza con sus últimos valores y fecha de ingreso |

## 6. Reglas por tabla

| Tabla | Reglas | RN |
|---|---|---|
| `AJSTES_SNSTROS` | 1 | [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67) |
| `AMPROS_PRDCTO` | 9 | [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-026-DIR](DETALLE_REGLAS.md#rn-026-dir), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60), [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70), [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) |
| `AMPROS_SNSTROS` | 1 | [RN-030](DETALLE_REGLAS.md#rn-030) |
| `ARRNDTRIOS` | 3 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86) |
| `AVSOS_SNSTROS` | 5 | [RN-013](DETALLE_REGLAS.md#rn-013), [RN-030](DETALLE_REGLAS.md#rn-030), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `CG_REF_CODES` | 2 | [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) |
| `CLSE_PLZAS` | 1 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) |
| `CNSCTVOS_EXTRCTOS` | 1 | [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) |
| `CNV_CONVENIO_PARTICULAR` | 2 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03), [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) |
| `CNV_RADICACIONES` | 2 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03), [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) |
| `CRTFCDOS` | 5 | [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82), [RN-NEW-80](DETALLE_REGLAS.md#rn-new-80) |
| `DATOS_CONTRATOS` | 1 | [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47) |
| `DDAS_ARRNDTRIOS` | 1 | [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) |
| `DDAS_VGNTES_ARRNDMNTOS` | 1 | [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) |
| `DIRECCIONES` | 10 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06), [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48), [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90), [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91), [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) |
| `DTLLE_DCMNTOS_SNSTRO` | 1 | [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) |
| `FCHAS_PGO` | 1 | [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) |
| `HIST_LIMITES_COB_INDEM` | 1 | [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) |
| `LMTES_IND_RSGOS` | 1 | [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `LQDCNES` | 1 | [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `LQDCNES_DTLLE` | 2 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `NVDDES` | 1 | [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) |
| `NVDDES_CTA` | 2 | [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) |
| `PD_NOVEDADES_SEGURO` | 13 | [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50), [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30), [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88), [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56), [RN-012](DETALLE_REGLAS.md#rn-012), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86), [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93) |
| `PLZAS` | 14 | [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11), [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16), [RN-004](DETALLE_REGLAS.md#rn-004), [RN-002](DETALLE_REGLAS.md#rn-002), [RN-003](DETALLE_REGLAS.md#rn-003), [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-018](DETALLE_REGLAS.md#rn-018), [RN-020](DETALLE_REGLAS.md#rn-020), [RN-046](DETALLE_REGLAS.md#rn-046), [RN-017](DETALLE_REGLAS.md#rn-017), [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81), [RN-022](DETALLE_REGLAS.md#rn-022), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) |
| `PRMTROS` | 4 | [RN-008](DETALLE_REGLAS.md#rn-008), [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) |
| `PRSNAS` | 1 | [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) |
| `RCHZOS_NVDDES` | 5 | [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60), [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65), [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) |
| `RETIROS_SEGURO_COBERTURA` | 1 | [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) |
| `RSGOS_RCBOS` | 2 | [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) |
| `RSGOS_RCBOS_AMPRO` | 1 | [RN-047](DETALLE_REGLAS.md#rn-047) |
| `RSGOS_RCBOS_AVLOR` | 2 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) |
| `RSGOS_RCBOS_NVDAD` | 10 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29), [RN-019](DETALLE_REGLAS.md#rn-019), [RN-028](DETALLE_REGLAS.md#rn-028), [RN-029](DETALLE_REGLAS.md#rn-029), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83), [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58), [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85), [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) |
| `RSGOS_RCBOS_NVLOR` | 1 | [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) |
| `RSGOS_VGNTES` | 9 | [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07), [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-021](DETALLE_REGLAS.md#rn-021), [RN-039](DETALLE_REGLAS.md#rn-039), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `RSGOS_VGNTES_AMPRO` | 7 | [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-015](DETALLE_REGLAS.md#rn-015), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55), [RN-047](DETALLE_REGLAS.md#rn-047), [RN-026-DIR](DETALLE_REGLAS.md#rn-026-dir), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci) |
| `RSGOS_VGNTES_AVLOR` | 9 | [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02), [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15), [RN-028](DETALLE_REGLAS.md#rn-028), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60), [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) |
| `RSGOS_VGNTES_CNTRTOS` | 1 | [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) |
| `RSGOS_VGNTES_NITS` | 1 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `RSGOS_VGNTES_NVDDES` | 10 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-011](DETALLE_REGLAS.md#rn-011), [RN-029](DETALLE_REGLAS.md#rn-029), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83), [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82), [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85), [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43), [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) |
| `RSGOS_VGNTES_NVLOR` | 2 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `RSGOS_VGNTES_VLRES` | 1 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `SCRSL` | 1 | [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) |
| `SLCTDES_ESTDIOS` | 4 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-022](DETALLE_REGLAS.md#rn-022), [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86) |
| `SLCTDES_VGNTES` | 1 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `SSPNSNES_SNSTROS` | 2 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) |
| `TRFA_AMPROS_PRDCTO` | 1 | [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81) |
| `VLRES_AMPRO_PRDCTO` | 1 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) |
| `VLRES_LQDCION` | 2 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `VLRES_PRDCTO` | 2 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) |
| `V_DIVISION_POLITICAS` | 6 | [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-042-SES](DETALLE_REGLAS.md#rn-042-ses), [RN-042-DRC](DETALLE_REGLAS.md#rn-042-drc), [RN-042-DRC2](DETALLE_REGLAS.md#rn-042-drc2), [RN-042-DIR](DETALLE_REGLAS.md#rn-042-dir) |
| `V_TIPO_INMUEBLE` | 1 | [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) |

## 7. Reglas por unidad de código de la forma

| Origen | Reglas | RN |
|---|---|---|
| `AUMENTO_SEGURO` | 7 | [RN-013](DETALLE_REGLAS.md#rn-013), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64), [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67), [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65), [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66), [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68), [RN-012](DETALLE_REGLAS.md#rn-012) |
| `CAMBIO_DIRECCION` | 1 | [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) |
| `CAMBIO_INMUEBLE` | 8 | [RN-023](DETALLE_REGLAS.md#rn-023), [RN-010](DETALLE_REGLAS.md#rn-010), [RN-011](DETALLE_REGLAS.md#rn-011), [RN-024](DETALLE_REGLAS.md#rn-024), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-026-CI](DETALLE_REGLAS.md#rn-026-ci), [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) |
| `CESION_CON` | 2 | [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81), [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82) |
| `CESION_CONTRATO` | 12 | [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-021](DETALLE_REGLAS.md#rn-021), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-022](DETALLE_REGLAS.md#rn-022), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79), [RN-NEW-80](DETALLE_REGLAS.md#rn-new-80), [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86) |
| `COBRO` | 1 | [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) |
| `Commit implicito del bloque DIR` | 2 | [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91), [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) |
| `DESPLEGAR_DATOS` | 17 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03), [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06), [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07), [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08), [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11), [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14), [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15), [RN-004](DETALLE_REGLAS.md#rn-004), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-002](DETALLE_REGLAS.md#rn-002), [RN-003](DETALLE_REGLAS.md#rn-003) |
| `DEVOLUCION` | 1 | [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) |
| `DEVOLUCION_PRIMAS` | 1 | [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88) |
| `DEVOLUCION_PRIMAS_POLIZA` | 1 | [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) |
| `HACER_COMMIT` | 15 | [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29), [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19), [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20), [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22), [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27), [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) |
| `INGRESA_CUOTAS_AMPARO` | 1 | [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85) |
| `INGRESO_SEGURO` | 14 | [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37), [RN-008](DETALLE_REGLAS.md#rn-008), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38), [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39), [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40), [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42), [RN-009](DETALLE_REGLAS.md#rn-009), [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43) |
| `KEY-COMMIT` | 2 | [RN-006](DETALLE_REGLAS.md#rn-006), [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) |
| `KEY-NEXT-ITEM (DIR.DI_DIRECCION)` | 1 | [RN-043-DIR](DETALLE_REGLAS.md#rn-043-dir) |
| `KEY-NEXT-ITEM (DRC.DIRECCION)` | 1 | [RN-043-DRC](DETALLE_REGLAS.md#rn-043-drc) |
| `KEY-NEXT-ITEM (DRC2.DIRECCION)` | 1 | [RN-043-DRC2](DETALLE_REGLAS.md#rn-043-drc2) |
| `KEY-NEXT-ITEM (SES.SES_DRCCION)` | 1 | [RN-043-SES](DETALLE_REGLAS.md#rn-043-ses) |
| `KEY-NEXT-ITEM (SLC.SOLICITUD)` | 1 | [RN-044](DETALLE_REGLAS.md#rn-044) |
| `POST-CHANGE (SES.DIV_PLTCA)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `POST-CHANGE (SES.DI_AREA)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `POST-CHANGE (SES.ESTRTO)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `POST-CHANGE (SES.SES_DRCCION)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `POST-QUERY (AMP)` | 1 | [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) |
| `POST-QUERY (RAV)` | 1 | [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) |
| `POST-RECORD (RAV)` | 1 | [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) |
| `POST-TEXT-ITEM (RAV.RVL_CNCPTO_VLOR)` | 1 | [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) |
| `PRC_GRABA_NOVEDAD` | 3 | [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50), [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52) |
| `PRC_VALIDA_FECHA` | 1 | [RN-007](DETALLE_REGLAS.md#rn-007) |
| `PRC_VALIDA_ORDEN` | 1 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `PRE-INSERT (DIR)` | 2 | [RN-026-DIR](DETALLE_REGLAS.md#rn-026-dir), [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) |
| `PRE-TEXT-ITEM (SES.SES_DRCCION)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `REINGRESO_MENOR_DOCE_MESES` | 1 | [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) |
| `RETIRO_SEGURO` | 4 | [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `RETIRO_SEGURO_CUOTA` | 2 | [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) |
| `SUSPENSION` | 1 | [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) |
| `TRAER_FECHA` | 1 | [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) |
| `UP_VLDAR_DVLCION_PRMAS` | 5 | [RN-031](DETALLE_REGLAS.md#rn-031), [RN-027](DETALLE_REGLAS.md#rn-027), [RN-028](DETALLE_REGLAS.md#rn-028), [RN-029](DETALLE_REGLAS.md#rn-029), [RN-030](DETALLE_REGLAS.md#rn-030) |
| `VALIDAR_DEVOLUCION` | 1 | [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) |
| `VALIDAR_SEGURO` | 1 | [RN-015](DETALLE_REGLAS.md#rn-015) |
| `VALIDA_ESTUVO_ASEGURADA` | 1 | [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) |
| `VALIDA_RETIRO` | 1 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `WHEN-BUTTON-PRESSED (CONTROL.REGISTRO)` | 1 | [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) |
| `WHEN-BUTTON-PRESSED (DEV.APLICAR_DEV)` | 2 | [RN-047](DETALLE_REGLAS.md#rn-047), [RN-048](DETALLE_REGLAS.md#rn-048) |
| `WHEN-BUTTON-PRESSED (DEVO.APLICAR_DEV_POL)` | 1 | [RN-049](DETALLE_REGLAS.md#rn-049) |
| `WHEN-BUTTON-PRESSED (DIR.SALIR_DIR)` | 1 | [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93) |
| `WHEN-BUTTON-PRESSED (DRC.APLICAR)` | 1 | [RN-025](DETALLE_REGLAS.md#rn-025) |
| `WHEN-BUTTON-PRESSED (DRC2.APLICAR)` | 1 | [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) |
| `WHEN-BUTTON-PRESSED (POL.APLICAR_CESION)` | 3 | [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72), [RN-019](DETALLE_REGLAS.md#rn-019), [RN-020](DETALLE_REGLAS.md#rn-020) |
| `WHEN-BUTTON-PRESSED (TASAS.APLICAR)` | 1 | [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) |
| `WHEN-CREATE-RECORD (RAV)` | 1 | [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) |
| `WHEN-NEW-BLOCK-INSTANCE (CONTROL)` | 1 | [RN-001](DETALLE_REGLAS.md#rn-001) |
| `WHEN-NEW-BLOCK-INSTANCE (SES)` | 1 | [RN-045](DETALLE_REGLAS.md#rn-045) |
| `WHEN-VALIDATE-ITEM (DEV.DEVOLUCION)` | 1 | [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) |
| `WHEN-VALIDATE-ITEM (DEVO.AGENCIA)` | 1 | [RN-046](DETALLE_REGLAS.md#rn-046) |
| `WHEN-VALIDATE-ITEM (DEVO.DEVOLUCION_POL)` | 1 | [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) |
| `WHEN-VALIDATE-ITEM (DIR.DI_AREA)` | 2 | [RN-040-DIR](DETALLE_REGLAS.md#rn-040-dir), [RN-041-DIR](DETALLE_REGLAS.md#rn-041-dir) |
| `WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION)` | 1 | [RN-043-DIR](DETALLE_REGLAS.md#rn-043-dir) |
| `WHEN-VALIDATE-ITEM (DIR.DI_DIVPOL_CODIGO)` | 1 | [RN-042-DIR](DETALLE_REGLAS.md#rn-042-dir) |
| `WHEN-VALIDATE-ITEM (DIR.DI_ESTRTO)` | 1 | [RN-040-DIR](DETALLE_REGLAS.md#rn-040-dir) |
| `WHEN-VALIDATE-ITEM (DRC.DIRECCION)` | 1 | [RN-043-DRC](DETALLE_REGLAS.md#rn-043-drc) |
| `WHEN-VALIDATE-ITEM (DRC.DIV_PLTCA_INMBLE)` | 1 | [RN-042-DRC](DETALLE_REGLAS.md#rn-042-drc) |
| `WHEN-VALIDATE-ITEM (DRC.DI_AREA)` | 2 | [RN-040-DRC](DETALLE_REGLAS.md#rn-040-drc), [RN-041-DRC](DETALLE_REGLAS.md#rn-041-drc) |
| `WHEN-VALIDATE-ITEM (DRC.ESTRATO_INMBLE)` | 1 | [RN-040-DRC](DETALLE_REGLAS.md#rn-040-drc) |
| `WHEN-VALIDATE-ITEM (DRC2.DIRECCION)` | 1 | [RN-043-DRC2](DETALLE_REGLAS.md#rn-043-drc2) |
| `WHEN-VALIDATE-ITEM (DRC2.DIV_POLITICA)` | 1 | [RN-042-DRC2](DETALLE_REGLAS.md#rn-042-drc2) |
| `WHEN-VALIDATE-ITEM (DRC2.DI_AREA)` | 2 | [RN-040-DRC2](DETALLE_REGLAS.md#rn-040-drc2), [RN-041-DRC2](DETALLE_REGLAS.md#rn-041-drc2) |
| `WHEN-VALIDATE-ITEM (DRC2.ESTRATO)` | 1 | [RN-040-DRC2](DETALLE_REGLAS.md#rn-040-drc2) |
| `WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA)` | 2 | [RN-018](DETALLE_REGLAS.md#rn-018), [RN-017](DETALLE_REGLAS.md#rn-017) |
| `WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD)` | 9 | [RN-032](DETALLE_REGLAS.md#rn-032), [RN-033](DETALLE_REGLAS.md#rn-033), [RN-034](DETALLE_REGLAS.md#rn-034), [RN-035](DETALLE_REGLAS.md#rn-035), [RN-036](DETALLE_REGLAS.md#rn-036), [RN-037](DETALLE_REGLAS.md#rn-037), [RN-038](DETALLE_REGLAS.md#rn-038), [RN-039](DETALLE_REGLAS.md#rn-039), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) |
| `WHEN-VALIDATE-ITEM (RAV.RVL_VLOR)` | 1 | [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) |
| `WHEN-VALIDATE-ITEM (SES.DIV_PLTCA)` | 1 | [RN-042-SES](DETALLE_REGLAS.md#rn-042-ses) |
| `WHEN-VALIDATE-ITEM (SES.DI_AREA)` | 1 | [RN-041-SES](DETALLE_REGLAS.md#rn-041-ses) |
| `WHEN-VALIDATE-ITEM (SES.ESTRTO)` | 1 | [RN-040-SES](DETALLE_REGLAS.md#rn-040-ses) |
| `WHEN-VALIDATE-ITEM (SES.SES_DRCCION)` | 2 | [RN-043-SES](DETALLE_REGLAS.md#rn-043-ses), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) |
| `WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE)` | 1 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `WHEN-VALIDATE-ITEM (SLC.SOLICITUD)` | 1 | [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) |

## 8. Decisiones del aprobador

- DA-01: operaciones públicas del paquete (D-01)
- DA-08: cliente restringido (D-08)
- DA-09: cobro en la cesión (D-09)
- DA-10: fecha de la novedad de ingreso de cuota (D-10)
- DA-12: validación por concepto (D-12)
- DA-15: tipo de novedad buscado ante `DUP_VAL_ON_INDEX` (D-15)
- DA-16: comparación de períodos (D-16)
- DA-14: la novedad 15 graba en `PD_NOVEDADES_SEGURO` (D-14)
- DA-25: el retiro total de un adicional graba la novedad (D-25)
- DA-19: rutinas de la base de datos (D-19, verificado en la base)
- DA-20: control de transacción de las rutinas que se invocan (D-20, verificado en el código de la base)
- DA-21: triggers de base de datos sobre las tablas que escribe el paquete (D-21, verificado en la base)
- DA-26: objetos de la base que el diseño 2 dejó sin verificar (verificado en la base)
- DA-27: usuario de auditoría y registro autónomo (D-20 del diseño 2, DA-21)
