# Reglas de negocio consolidadas: IRGSTROSNSTROS

**Paquete objetivo:** `PKG_RGSTRO_SNSTROS`  
**Alcance:** F2, F3, F4, F5, F6, F8, F9, F10, F11, F12, F15, F16, F17  
**Reglas:** 417 (307 aplican, 110 descartadas)  
**Catálogo:** aprobado por jidiaz el 2026-11-18 (vigente)  
**Generado por la fábrica de reglas:** 2026-12-18

> Resumen de las reglas extraídas del código y la documentación de la forma, con un título corto por regla (la primera frase de su descripción; se puede reemplazar en `reglas_titulos.json`). Cada RN enlaza a su ficha en [DETALLE_REGLAS.md](DETALLE_REGLAS.md), con la descripción completa, la condición, el origen en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador.

## 1. Resumen

| Medida | Valor |
|---|---|
| Modo de aplicación (todas) | adaptada: 95, descartada: 110, directa: 212 |
| Tipo (las que aplican) | auditoria: 3, calculo: 94, estado: 61, integracion: 41, persistencia: 37, precondicion: 14, seguridad: 9, validacion_campo: 48 |
| Confianza (las que aplican) | alta: 280, media: 27 |
| Origen (las que aplican) | forma: 307, requerimiento: 0 |
| Documentadas en el catálogo de la forma | 266 |

## 2. Reglas que aplican

### F2 (21)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-270](DETALLE_REGLAS.md#rn-270) | Al volver de otra forma, la solicitud recibida se carga y se limpia antes de consultar | calculo | adaptada | alta | - |
| [RN-071](DETALLE_REGLAS.md#rn-071) | Solo se consultan las deudas vigentes en estado 01; las anuladas no aparecen | precondicion | directa | alta | - |
| [RN-072](DETALLE_REGLAS.md#rn-072) | Los avisos de siniestro listados se limitan a estado de pago 00 o 03 | precondicion | directa | alta | - |
| [RN-073](DETALLE_REGLAS.md#rn-073) | Sin arrendatario para la solicitud se informa que no fue estudiada y se aborta la carga | estado | directa | alta | - |
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | Con arrendatario encontrado se cargan su identificación y nombre como arrendatario principal | integracion | directa | alta | - |
| [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) | Tras hallar el arrendatario, la persona titular de la póliza se toma de la póliza resuelta | integracion | directa | alta | - |
| [RN-075-A](DETALLE_REGLAS.md#rn-075-a) | El significado del estado del siniestro se toma del dominio de estados de siniestro | validacion_campo | directa | alta | - |
| [RN-075-B](DETALLE_REGLAS.md#rn-075-b) | El significado del estado de pago del siniestro se toma de su dominio de referencia | validacion_campo | directa | alta | - |
| [RN-075-C](DETALLE_REGLAS.md#rn-075-c) | El significado del estado del amparo se toma del dominio de estados de siniestro | validacion_campo | directa | alta | - |
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | La causa del siniestro se consulta por causa y ramo; si no existe solo se avisa | validacion_campo | adaptada | alta | - |
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | Las fechas de aviso se sincronizan y los avisos siguientes heredan la del primero | calculo | adaptada | alta | - |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Los datos de póliza y ramo del aviso de siniestro se copian a la deuda | calculo | adaptada | alta | - |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | La fecha y el periodo de pago del siniestro se recalculan y se aborta si falla o queda vacía | integracion | directa | alta | - |
| [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) | El amparo de un siniestro debe existir en los amparos del producto o se aborta la carga | validacion_campo | directa | alta | - |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | El tipo de tarifa del amparo se consulta y, si no existe, se asume único con aviso | calculo | adaptada | alta | - |
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | El nombre del arrendatario se obtiene del módulo de terceros por número y tipo de documento | integracion | directa | alta | - |
| [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13) | Los totales de avisos se recalculan por solicitud y fecha de mora, con aviso si no son exactos | calculo | directa | alta | - |
| [RN-074](DETALLE_REGLAS.md#rn-074) | Si la solicitud tiene cambios de arrendatarios en operación se informa sin bloquear | integracion | adaptada | alta | F3 |
| [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) | El valor mensual avisado y constituido es el total dividido entre los periodos | calculo | directa | alta | - |
| [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) | En conceptos de recuperación el valor constituido se muestra sin dividir por periodos | calculo | directa | alta | - |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | Al consultar el valor del siniestro se completa el nombre del asegurado | integracion | directa | media | - |

### F3 (18)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-011](DETALLE_REGLAS.md#rn-011) | Al salir del campo solicitud, esta debe ser válida o se informa y se aborta | validacion_campo | directa | alta | - |
| [RN-012](DETALLE_REGLAS.md#rn-012) | Una solicitud con aviso de siniestro para la misma fecha de mora es inválida | estado | directa | alta | - |
| [RN-013](DETALLE_REGLAS.md#rn-013) | Una deuda vigente sin aviso asociado se borra al validar la solicitud | persistencia | directa | alta | - |
| [RN-014](DETALLE_REGLAS.md#rn-014) | La solicitud debe haber sido estudiada: sin arrendatario es inválida y se informa | estado | directa | alta | - |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | Con solicitud válida y arrendatario hallado se resuelve la póliza, clase, ramo y póliza SIMON | integracion | directa | alta | - |
| [RN-015](DETALLE_REGLAS.md#rn-015) | La póliza debe pertenecer a la sucursal y compañía de la forma y se cargan sus vigencias | seguridad | directa | alta | - |
| [RN-016](DETALLE_REGLAS.md#rn-016) | Una póliza individual con vigencia vencida a la fecha de mora no admite siniestros | estado | directa | alta | - |
| [RN-017](DETALLE_REGLAS.md#rn-017) | Una póliza individual con primas sin pagar según el paquete de operación se bloquea | estado | directa | alta | - |
| [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) | Cualquier falla al consultar el pago de la póliza individual bloquea la operación | integracion | directa | alta | - |
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Si la solicitud ya tiene documentos de siniestro, se informa que el contrato fue aprobado | integracion | adaptada | alta | - |
| [RN-018](DETALLE_REGLAS.md#rn-018) | Con póliza de desempleo vigente se marca la solicitud como de desempleo y se informa | calculo | directa | alta | - |
| [RN-019](DETALLE_REGLAS.md#rn-019) | Con período de carencia en la solicitud se marca la carencia y se informa | calculo | adaptada | alta | - |
| [RN-020-A](DETALLE_REGLAS.md#rn-020-a) | El arrendatario de referencia es el principal o, si falta, el de tipo I | calculo | directa | alta | - |
| [RN-020-B](DETALLE_REGLAS.md#rn-020-b) | Con arrendatario hallado se consulta la póliza de desempleo; si falla, queda en N | integracion | adaptada | alta | - |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | Un error inesperado al validar la solicitud se informa con su detalle y aborta | validacion_campo | adaptada | alta | - |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | Si se halla la póliza, se toman de ella la persona, la clase y el ramo del siniestro | calculo | adaptada | alta | - |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Sin póliza hallada, se obtiene de la solicitud con clase y ramo de configuración | calculo | adaptada | alta | - |
| [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) | Al guardar la deuda se inserta con estado inicial 01 y se bloquea el doble reporte | persistencia | directa | media | F4 |

### F4 (32)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-028-A](DETALLE_REGLAS.md#rn-028-a) | Una póliza provisoria no admite siniestro | estado | directa | alta | - |
| [RN-028-B](DETALLE_REGLAS.md#rn-028-b) | Una póliza anulada no admite siniestro | estado | directa | alta | - |
| [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) | Un error al consultar si la póliza es provisoria bloquea el aviso | integracion | directa | alta | - |
| [RN-021](DETALLE_REGLAS.md#rn-021) | La fecha de aviso no puede ser futura, pero solo se informa y no bloquea | validacion_campo | adaptada | alta | - |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | Al validar la fecha de aviso en alta se verifica que no haya siniestro anterior | integracion | adaptada | alta | - |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | Si hay un siniestro objetado con pago objetado, se informa la fecha de aviso máxima | estado | adaptada | alta | - |
| [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25) | Sin póliza en el siniestro, se toma de la solicitud y se avisa si no existe | calculo | directa | alta | - |
| [RN-029-A](DETALLE_REGLAS.md#rn-029-a) | En póliza individual, el mes de cobro no puede ser el de fin de vigencia | estado | directa | alta | - |
| [RN-029-B](DETALLE_REGLAS.md#rn-029-b) | En póliza individual, el cobro no puede terminar antes del fin de vigencia | estado | directa | alta | - |
| [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) | Se guarda la fecha de mora previa para detectar si luego cambia | calculo | adaptada | alta | - |
| [RN-022](DETALLE_REGLAS.md#rn-022) | La fecha de mora no puede ser anterior a 180 días atrás | validacion_campo | directa | alta | - |
| [RN-023](DETALLE_REGLAS.md#rn-023) | La fecha de mora no puede ser posterior a la fecha de aviso | validacion_campo | directa | alta | - |
| [RN-024](DETALLE_REGLAS.md#rn-024) | La fecha de mora no puede ser anterior a la fecha de ingreso al seguro | validacion_campo | directa | alta | - |
| [RN-025](DETALLE_REGLAS.md#rn-025) | No puede existir otro aviso con la misma solicitud y fecha de mora | estado | directa | alta | - |
| [RN-026](DETALLE_REGLAS.md#rn-026) | La fecha de mora debe ser posterior a la del último siniestro con amparo básico | estado | adaptada | alta | - |
| [RN-027-A](DETALLE_REGLAS.md#rn-027-a) | El rango de mora no puede estar ya pagado por un siniestro anterior | estado | adaptada | alta | - |
| [RN-027-B](DETALLE_REGLAS.md#rn-027-b) | Solo cuenta el último pago liquidado anterior a la mora que cubra la fecha del siniestro | calculo | directa | alta | - |
| [RN-268](DETALLE_REGLAS.md#rn-268) | Al cambiar la fecha de mora se avisa que se va a actualizar, sin bloquear | estado | adaptada | alta | - |
| [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) | Se informa si ya existe un siniestro con la misma fecha de mora y no es recuperación | estado | adaptada | alta | - |
| [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) | Un concepto de recuperación no puede ingresarse con valor avisado en cero | validacion_campo | directa | alta | - |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | Se marca doble reporte si el mes anterior tiene aviso vigente con más de un período | estado | adaptada | alta | - |
| [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) | Se marca doble reporte si una liquidación pagada de otra mora cubre la fecha de mora | estado | adaptada | alta | - |
| [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22) | La fecha de pago y el período se calculan según la póliza; si falla, se aborta | calculo | directa | alta | - |
| [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23) | Sin amparos adicionales, el rango de cobro va del mes anterior al fin del mes de aviso | calculo | directa | alta | - |
| [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24) | Con amparos adicionales, la fecha de mora es la de aviso y se pasa al amparo | calculo | adaptada | alta | - |
| [RN-030](DETALLE_REGLAS.md#rn-030) | Sin fecha de pago calculada se limpian las fechas del aviso y se aborta | calculo | directa | alta | - |
| [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26) | En un aviso nuevo, al salir de la fecha de aviso se buscan los riesgos vigentes | integracion | adaptada | alta | - |
| [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27) | Si tras una cesión la póliza de riesgos vigentes difiere, se reemplaza la póliza | calculo | directa | media | - |
| [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) | La póliza SIMON del siniestro se obtiene de la póliza resuelta | calculo | directa | alta | - |
| [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) | Al salir de la fecha de mora en un aviso nuevo se buscan los riesgos vigentes | integracion | adaptada | alta | - |
| [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) | Si cambia la fecha de mora de un registro existente se recalculan los riesgos vigentes | integracion | adaptada | alta | - |
| [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) | Al cambiar la fecha de mora se actualiza solo esa fecha en la deuda vigente | persistencia | directa | media | - |

### F5 (56)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-043](DETALLE_REGLAS.md#rn-043) | No se anula si hay abonos sin anular en recibos de conceptos de cuenta S o R | estado | directa | alta | - |
| [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47) | Cualquier error al consultar los pagos del inquilino detiene la anulación | validacion_campo | directa | alta | - |
| [RN-044](DETALLE_REGLAS.md#rn-044) | No se anula si ya se pagó a la inmobiliaria por la solicitud y fecha de mora | estado | directa | alta | - |
| [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) | Un error al consultar pagos a la inmobiliaria detiene la anulación | validacion_campo | directa | alta | - |
| [RN-232](DETALLE_REGLAS.md#rn-232) | El siniestro debe existir como aviso por solicitud, siniestro, póliza y ramo | estado | directa | alta | - |
| [RN-045](DETALLE_REGLAS.md#rn-045) | Un siniestro con estado 02 no se puede anular | estado | directa | alta | - |
| [RN-046](DETALLE_REGLAS.md#rn-046) | El botón de anular exige solicitud y fecha de mora cargadas | precondicion | directa | alta | - |
| [RN-048](DETALLE_REGLAS.md#rn-048) | El botón de anular no consulta el permiso del usuario y depende solo de los permisos cargados | seguridad | adaptada | alta | - |
| [RN-031](DETALLE_REGLAS.md#rn-031) | No se inserta un aviso fuera de consulta si el siniestro está doblemente reportado | estado | adaptada | alta | - |
| [RN-032](DETALLE_REGLAS.md#rn-032) | No se crea un aviso si el valor avisado y el constituido son ambos cero | validacion_campo | directa | alta | - |
| [RN-038](DETALLE_REGLAS.md#rn-038) | Un aviso de siniestro no se borra si tiene amparos asociados | estado | directa | alta | - |
| [RN-039](DETALLE_REGLAS.md#rn-039) | Un amparo no se borra si tiene conceptos de valor asociados | estado | directa | alta | - |
| [RN-040](DETALLE_REGLAS.md#rn-040) | La deuda vigente no se borra si tiene un aviso de siniestro asociado | estado | directa | alta | - |
| [RN-042-A](DETALLE_REGLAS.md#rn-042-a) | Al borrar un aviso de siniestro se verifica su integridad referencial antes de eliminarlo | estado | directa | alta | - |
| [RN-042-B](DETALLE_REGLAS.md#rn-042-b) | Al borrar una deuda vigente se verifica su integridad referencial antes de eliminarla | estado | directa | alta | - |
| [RN-042-C](DETALLE_REGLAS.md#rn-042-c) | No se permite borrar deudas vigentes desde la pantalla | seguridad | directa | media | - |
| [RN-250](DETALLE_REGLAS.md#rn-250) | Un aviso con un ramo inexistente se rechaza | estado | adaptada | alta | - |
| [RN-252-A](DETALLE_REGLAS.md#rn-252-a) | No se borra el aviso si tiene siniestros Altra asociados | estado | adaptada | alta | - |
| [RN-252-B](DETALLE_REGLAS.md#rn-252-b) | No se borra el aviso si tiene pagos efectuados | estado | adaptada | alta | - |
| [RN-252-C](DETALLE_REGLAS.md#rn-252-c) | No se borra el aviso si tiene objeciones | estado | adaptada | alta | - |
| [RN-252-D](DETALLE_REGLAS.md#rn-252-d) | No se borra el aviso si tiene liquidaciones | estado | adaptada | alta | - |
| [RN-252-E](DETALLE_REGLAS.md#rn-252-e) | No se borra el aviso si tiene contratos por devolver | estado | adaptada | alta | - |
| [RN-252-F](DETALLE_REGLAS.md#rn-252-f) | No se puede borrar un aviso de siniestro que tiene amparos asociados | estado | adaptada | alta | - |
| [RN-252-G](DETALLE_REGLAS.md#rn-252-g) | No se puede borrar un aviso de siniestro que tiene ajustes asociados | estado | adaptada | alta | - |
| [RN-254-A](DETALLE_REGLAS.md#rn-254-a) | No se admite un aviso duplicado para el mismo siniestro y ramo | estado | adaptada | alta | - |
| [RN-254-B](DETALLE_REGLAS.md#rn-254-b) | No se admite un amparo duplicado dentro del aviso | estado | adaptada | alta | - |
| [RN-254-C](DETALLE_REGLAS.md#rn-254-c) | Un concepto de valor duplicado en el siniestro marca error en la operación | estado | adaptada | alta | - |
| [RN-256-A](DETALLE_REGLAS.md#rn-256-a) | Una llave duplicada no prevista o una validación de datos muestra el texto del servidor | estado | adaptada | alta | - |
| [RN-256-B](DETALLE_REGLAS.md#rn-256-b) | Los errores definidos por el usuario se muestran con el texto del servidor | estado | adaptada | alta | - |
| [RN-262-A](DETALLE_REGLAS.md#rn-262-a) | Si la causa no existe para el ramo, solo se informa y no se bloquea el aviso | validacion_campo | adaptada | alta | - |
| [RN-262-B](DETALLE_REGLAS.md#rn-262-b) | La causa del siniestro se busca por código y ramo, y se bloquea si no existe | validacion_campo | directa | alta | - |
| [RN-033](DETALLE_REGLAS.md#rn-033) | El número de siniestro se asigna por ramo con la numeración de siniestros | calculo | directa | alta | - |
| [RN-034](DETALLE_REGLAS.md#rn-034) | La causa del siniestro toma el valor 01 cuando viene vacía | calculo | directa | alta | - |
| [RN-035-A](DETALLE_REGLAS.md#rn-035-a) | El aviso nuevo inicia con estado 01, estado de pago 00 y cobranza tipo C | estado | directa | alta | - |
| [RN-035-B](DETALLE_REGLAS.md#rn-035-b) | El aviso nuevo inicia con pagado, gastos y salvamento o recobro en cero | calculo | directa | alta | - |
| [RN-036](DETALLE_REGLAS.md#rn-036) | Se marca aumento de valor asegurado cuando los dos valores existen, difieren y no son cero | calculo | directa | alta | - |
| [RN-037-A](DETALLE_REGLAS.md#rn-037-a) | En póliza de desempleo se copia la marca y se consulta el último siniestro de desempleo | calculo | directa | alta | - |
| [RN-037-B](DETALLE_REGLAS.md#rn-037-b) | El aviso opera en desempleo solo con carencia cumplida y más de 6 meses del previo | calculo | directa | alta | - |
| [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) | El aviso hereda la solicitud, la fecha de mora y la fecha de aviso de la deuda | calculo | directa | alta | - |
| [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42) | El aviso hereda número, clase y ramo de la póliza de la deuda cuando esta la tiene | calculo | directa | alta | - |
| [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43) | El certificado del aviso se obtiene buscando por póliza, clase y ramo | integracion | directa | alta | - |
| [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44) | El alta del aviso registra usuario y fecha del sistema, sin fecha de último pago | auditoria | adaptada | alta | - |
| [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45) | Al crear el aviso el tipo e identificación del cobrador quedan vacíos | calculo | directa | alta | - |
| [RN-269-A](DETALLE_REGLAS.md#rn-269-a) | Al crear una deuda las fechas de desocupación, pago y cartas quedan vacías y sin reportar | estado | directa | alta | - |
| [RN-269-B](DETALLE_REGLAS.md#rn-269-b) | El alta de una deuda registra el usuario y la fecha del sistema | auditoria | adaptada | alta | - |
| [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) | Un error al crear el aviso se informa con prefijo y cancela el guardado | validacion_campo | adaptada | alta | - |
| [RN-041](DETALLE_REGLAS.md#rn-041) | Borrar un aviso lo pasa a estado de siniestro 06 y estado de pago 02, sin eliminarlo | persistencia | directa | alta | - |
| [RN-234-A](DETALLE_REGLAS.md#rn-234-a) | Al anular, el aviso pasa a siniestro en estado 06 y pago en estado 02 | persistencia | directa | alta | - |
| [RN-234-B](DETALLE_REGLAS.md#rn-234-b) | Al anular, la deuda vigente queda en estado 04 con usuario y fecha de modificación | persistencia | directa | alta | - |
| [RN-234-C](DETALLE_REGLAS.md#rn-234-c) | Al anular, el caso de cobranza pasa a estado 03 con usuario y fecha de modificación | persistencia | directa | alta | - |
| [RN-234-D](DETALLE_REGLAS.md#rn-234-d) | Al anular, las liquidaciones del siniestro pasan a estado 02 con usuario y fecha | persistencia | directa | alta | - |
| [RN-047](DETALLE_REGLAS.md#rn-047) | La anulación se propaga en orden y se corta si la deuda o la cobranza no cambian | estado | directa | alta | - |
| [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50) | Al insertar un aviso se guardan los arrendatarios y un fallo detiene el guardado | integracion | directa | alta | - |
| [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51) | Al guardar un aviso nuevo se inserta el siniestro con sus valores y fechas de captura | persistencia | directa | media | - |
| [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52) | Un aviso registrado solo permite modificar causa, valores y fechas, no póliza ni ramo | persistencia | directa | alta | - |
| [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) | Al anular el siniestro se confirma de inmediato el cambio y solo se informa el éxito | persistencia | adaptada | alta | - |

### F6 (22)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-051-A](DETALLE_REGLAS.md#rn-051-a) | Con riesgo vigente para la solicitud se abren los arrendatarios vigentes | estado | directa | alta | - |
| [RN-051-B](DETALLE_REGLAS.md#rn-051-b) | Sin riesgo vigente se abren los arrendatarios del último retiro | estado | directa | alta | - |
| [RN-052](DETALLE_REGLAS.md#rn-052) | Los arrendatarios retirados mostrados son los de la modificación más reciente | estado | directa | alta | - |
| [RN-053](DETALLE_REGLAS.md#rn-053) | Los arrendatarios vigentes y retirados son de solo consulta | seguridad | directa | alta | - |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Al entrar a la dirección se carga la dirección de estudio de la solicitud | integracion | adaptada | media | - |
| [RN-236](DETALLE_REGLAS.md#rn-236) | Con solicitud sin seguro y estudiada la dirección del inmueble es obligatoria | validacion_campo | adaptada | alta | - |
| [RN-235-A](DETALLE_REGLAS.md#rn-235-a) | Se verifica si el arrendatario del riesgo de recibos es cliente restringido | seguridad | adaptada | alta | - |
| [RN-235-B](DETALLE_REGLAS.md#rn-235-b) | Se verifica si el arrendatario del riesgo vigente es cliente restringido | seguridad | adaptada | alta | - |
| [RN-235-C](DETALLE_REGLAS.md#rn-235-c) | Se verifica si el arrendatario aprobado es cliente restringido antes de la solicitud | seguridad | adaptada | alta | - |
| [RN-237-A](DETALLE_REGLAS.md#rn-237-a) | Para el arrendatario principal se toma la ciudad principal como código Codazzi | integracion | directa | alta | - |
| [RN-237-B](DETALLE_REGLAS.md#rn-237-b) | Para el inquilino se toma la ciudad principal completa como código Codazzi | integracion | directa | alta | - |
| [RN-238-A](DETALLE_REGLAS.md#rn-238-a) | El primer arrendatario principal genera la dirección de riesgo de la solicitud | persistencia | directa | alta | - |
| [RN-238-B](DETALLE_REGLAS.md#rn-238-b) | Sin principal, el primer inquilino genera la dirección de riesgo de la solicitud | persistencia | directa | alta | - |
| [RN-239-A](DETALLE_REGLAS.md#rn-239-a) | Sin arrendatarios en otras fuentes se toman los registrados en la solicitud | estado | directa | alta | - |
| [RN-239-B](DETALLE_REGLAS.md#rn-239-b) | El siniestro no se graba si la deuda queda sin arrendatarios asociados | validacion_campo | directa | alta | - |
| [RN-240-A](DETALLE_REGLAS.md#rn-240-a) | Se pide la solicitud a archivo con riesgo de recibos si hay número de solicitud | integracion | directa | alta | - |
| [RN-240-B](DETALLE_REGLAS.md#rn-240-b) | Se pide la solicitud a archivo con riesgo vigente si hay número de solicitud | integracion | directa | alta | - |
| [RN-240-C](DETALLE_REGLAS.md#rn-240-c) | Se pide la solicitud a archivo con arrendatarios aprobados sin validar el número | integracion | directa | alta | - |
| [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54) | Los errores al hallar la solicitud del arrendatario se informan según la fuente | validacion_campo | directa | alta | - |
| [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) | Cada arrendatario obtenido se asocia a la deuda con sus datos de póliza | persistencia | directa | alta | - |
| [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) | Los arrendatarios se buscan por prioridad: riesgo vigente, recibos, aprobados y registrados | estado | adaptada | alta | - |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | La solicitud del arrendatario se busca según sea o no la principal del siniestro | calculo | directa | alta | - |

### F8 (3)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-067](DETALLE_REGLAS.md#rn-067) | No se puede desocupar un inmueble que ya está desocupado | estado | adaptada | alta | - |
| [RN-068](DETALLE_REGLAS.md#rn-068) | Desocupar un inmueble exige que el usuario tenga permiso sobre la desocupación | seguridad | adaptada | alta | - |
| [RN-069](DETALLE_REGLAS.md#rn-069) | Los amparos 02, 03, 04 y 05 exigen que el inmueble esté desocupado | precondicion | directa | alta | - |

### F9 (17)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-081](DETALLE_REGLAS.md#rn-081) | Si el amparo no llegó por lista de valores, se valida que exista y se avisa si no | validacion_campo | directa | alta | - |
| [RN-263-A](DETALLE_REGLAS.md#rn-263-a) | Los amparos 02 y 03 se rechazan por no estar vigentes para generar siniestro | validacion_campo | directa | alta | - |
| [RN-263-B](DETALLE_REGLAS.md#rn-263-b) | Un amparo distinto de 02 y 03 debe existir vigente en el producto o se limpia y se rechaza | validacion_campo | directa | alta | - |
| [RN-082](DETALLE_REGLAS.md#rn-082) | Los amparos adicionales 02 a 05 marcan la sesión con adicionales y cambian el cálculo de fechas | estado | adaptada | alta | - |
| [RN-107-A](DETALLE_REGLAS.md#rn-107-a) | No se borra un amparo que tenga valores de siniestro asociados | integracion | adaptada | alta | - |
| [RN-107-B](DETALLE_REGLAS.md#rn-107-b) | No se borra un amparo que tenga pagos efectuados asociados | integracion | adaptada | alta | - |
| [RN-107-C](DETALLE_REGLAS.md#rn-107-c) | No se borra un amparo que tenga deudas asociadas | integracion | adaptada | alta | - |
| [RN-107-D](DETALLE_REGLAS.md#rn-107-d) | No se borra un amparo que tenga valores ajustados asociados | integracion | adaptada | alta | - |
| [RN-100](DETALLE_REGLAS.md#rn-100) | Al crear el amparo se heredan ramo, ítem, fecha de mora, siniestro y certificado del aviso | validacion_campo | directa | alta | - |
| [RN-101](DETALLE_REGLAS.md#rn-101) | Sin causa digitada, el amparo toma la causa del aviso de siniestro | calculo | directa | alta | - |
| [RN-102-A](DETALLE_REGLAS.md#rn-102-a) | Un amparo nuevo nace con valor pagado en cero y estado 02 | estado | directa | alta | - |
| [RN-102-B](DETALLE_REGLAS.md#rn-102-b) | Al crear el amparo se registra el usuario y la fecha de modificación si falta | auditoria | adaptada | alta | - |
| [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) | Al guardar un amparo nuevo se insertan clave, causa, valores, estado y auditoría | persistencia | directa | media | - |
| [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) | Al actualizar un amparo solo cambian el valor avisado, el constituido y el estado | persistencia | directa | media | - |
| [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) | El borrado de un amparo queda restringido por sus conceptos y registros hijos | persistencia | directa | media | - |
| [RN-105-A](DETALLE_REGLAS.md#rn-105-a) | Tras crear el amparo se registra la recuperación con los días y el valor de desfase | integracion | adaptada | media | - |
| [RN-105-B](DETALLE_REGLAS.md#rn-105-b) | Cualquier error tras crear el amparo se muestra como error con prefijo 2 | validacion_campo | adaptada | alta | - |

### F10 (56)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-115](DETALLE_REGLAS.md#rn-115) | Una solicitud sin riesgo vigente se informa como retirada y se busca su riesgo de recibos | estado | adaptada | alta | - |
| [RN-118](DETALLE_REGLAS.md#rn-118) | Una solicitud fuera del seguro debe existir en los estudios de solicitudes o se aborta | precondicion | directa | alta | - |
| [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) | Solicitud estudiada fuera del seguro: exige la dirección del inmueble y toma póliza del estudio | estado | adaptada | alta | - |
| [RN-121](DETALLE_REGLAS.md#rn-121) | El concepto digitado debe existir para el ramo, o se informa error y se aborta | validacion_campo | directa | alta | - |
| [RN-122](DETALLE_REGLAS.md#rn-122) | Los conceptos de siniestro no permiten editar el valor avisado ni el constituido | validacion_campo | adaptada | alta | - |
| [RN-123](DETALLE_REGLAS.md#rn-123) | Un concepto no puede repetirse en otro aviso de la misma solicitud y fecha de mora | validacion_campo | directa | alta | - |
| [RN-134](DETALLE_REGLAS.md#rn-134) | La fecha de aumento del valor asegurado se toma del amparo 01 y cualquier error aborta | validacion_campo | directa | alta | - |
| [RN-110](DETALLE_REGLAS.md#rn-110) | La carga automática de riesgos y amparo básico no corre si hay amparos adicionales | precondicion | adaptada | alta | - |
| [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) | Al iniciar la carga automática se reinician las banderas y los acumulados del aviso | estado | adaptada | alta | - |
| [RN-111](DETALLE_REGLAS.md#rn-111) | Con riesgo vigente y mora dentro de la vigencia, se cargan amparo básico y conceptos | calculo | directa | alta | - |
| [RN-112](DETALLE_REGLAS.md#rn-112) | Sin amparo básico a la fecha de mora, el aviso es aumento y el siniestro se parte en períodos | calculo | directa | alta | - |
| [RN-113-A](DETALLE_REGLAS.md#rn-113-a) | Mora anterior a la vigencia con recibo y mes siguiente vigente: períodos mixtos de vigente y recibos | calculo | directa | alta | - |
| [RN-113-B](DETALLE_REGLAS.md#rn-113-b) | Mora con recibo y mes siguiente fuera del vigente: todos los períodos salen de recibos | calculo | directa | alta | - |
| [RN-114](DETALLE_REGLAS.md#rn-114) | Mora anterior sin recibo y mes siguiente vigente se trata como retiro sin cargar el mes de mora | calculo | directa | alta | - |
| [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) | Sin recibo en la mora ni vigente el mes siguiente, se cargan recibos de ese mes | calculo | directa | alta | - |
| [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) | Si ni la mora ni el mes siguiente tienen riesgo o recibo, se valida el estudio | estado | directa | alta | - |
| [RN-116-A](DETALLE_REGLAS.md#rn-116-a) | La fecha de retiro sale de la novedad 02 del amparo 01 y, si falta, se aborta con error | validacion_campo | directa | alta | - |
| [RN-116-B](DETALLE_REGLAS.md#rn-116-b) | Un error inesperado al consultar la fecha de retiro se informa de forma genérica y aborta | validacion_campo | directa | alta | - |
| [RN-117-A](DETALLE_REGLAS.md#rn-117-a) | En el retiro de un solo período, los conceptos se cargan desde recibos a la fecha de mora | calculo | adaptada | alta | - |
| [RN-117-B](DETALLE_REGLAS.md#rn-117-b) | Un retiro de varios períodos pasa los conceptos a recuperación y calcula el valor de desfase | calculo | adaptada | alta | - |
| [RN-119](DETALLE_REGLAS.md#rn-119) | Una mora anterior al primer período calculado se ajusta al inicio del período si no es mixto | calculo | directa | alta | - |
| [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66) | Terminada la carga, se valida el registro del siniestro, incluso con amparos adicionales | integracion | directa | alta | - |
| [RN-120-A](DETALLE_REGLAS.md#rn-120-a) | El primer período de cada concepto del vigente se calcula con sus fechas, días y valor | calculo | directa | alta | - |
| [RN-120-B](DETALLE_REGLAS.md#rn-120-b) | El segundo período de un concepto desde recibos promedia el valor mensual ponderado por períodos | calculo | directa | media | - |
| [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67) | El amparo básico del riesgo vigente se carga con sus valores asegurados multiplicados por períodos | calculo | directa | alta | - |
| [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) | El aviso cargado del vigente toma causa 01, la fecha de aviso y el amparo en estado 02 | calculo | directa | alta | - |
| [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) | Cada concepto del amparo básico vigente se carga con su valor avisado y constituido por período | calculo | directa | alta | - |
| [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) | Los valores del amparo básico de recibos se suman a lo cargado del vigente en modo mixto | calculo | directa | media | - |
| [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) | En recuperación se usa el concepto de recuperación y el valor constituido queda en cero | calculo | directa | media | - |
| [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72) | Al recalcular un concepto con mora dentro de la vigencia, los períodos dependen de la tarifa mensual | calculo | directa | alta | - |
| [RN-126-A](DETALLE_REGLAS.md#rn-126-a) | El primer período de un concepto del vigente cuenta 30 días por período si la tarifa es mensual | calculo | directa | alta | - |
| [RN-126-B](DETALLE_REGLAS.md#rn-126-b) | El segundo período desde recibos en modo mixto cuenta 30 días por período con tarifa mensual | calculo | directa | alta | - |
| [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73) | Al recalcular un concepto con mora anterior y recibo, se combinan vigente y recibos según tarifa | calculo | directa | alta | - |
| [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) | Mora anterior sin recibo: con tarifa distinta de mensual el concepto puede no recalcularse | calculo | directa | alta | - |
| [RN-125](DETALLE_REGLAS.md#rn-125) | Sin vigente ni recibos en la mora ni en el mes siguiente, se avisa que el seguro no estaba vigente | estado | adaptada | alta | - |
| [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) | Sin riesgo vigente, el concepto se carga de los recibos si hay recibo a la fecha de mora | calculo | directa | alta | - |
| [RN-127](DETALLE_REGLAS.md#rn-127) | En el cambio de mora los períodos se recalculan según la mora si no hay adicionales | calculo | adaptada | alta | - |
| [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) | Cambio de mora sin amparo básico vigente carga períodos desde el mes siguiente a la mora | calculo | directa | alta | - |
| [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) | Mora anterior a la vigencia actual carga el vigente y mueve la mora al inicio de vigencia | calculo | directa | alta | - |
| [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) | Sin riesgo vigente, con recibo a la fecha de mora se marca retiro, y sin recibo se busca el estudio | calculo | directa | alta | - |
| [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) | Los subprocedimientos del cambio de mora difieren en retiro, orden de conceptos y acumulados | calculo | directa | media | - |
| [RN-128-A](DETALLE_REGLAS.md#rn-128-a) | El máximo indemnizable es de 2 períodos y se recortan salvo solicitudes exceptuadas | calculo | directa | alta | - |
| [RN-129](DETALLE_REGLAS.md#rn-129) | Las solicitudes de un rango configurado consultadas por un rol específico no se recortan | seguridad | adaptada | alta | - |
| [RN-128-B](DETALLE_REGLAS.md#rn-128-b) | Siniestro fraccionado con vencimiento desde el día 15 del mes siguiente deja 1 o 2 períodos | calculo | directa | alta | - |
| [RN-132](DETALLE_REGLAS.md#rn-132) | Siniestro fraccionado con más de 2 períodos se recorta solo si el período contable es posterior | estado | directa | alta | - |
| [RN-128-C](DETALLE_REGLAS.md#rn-128-c) | El recorte del siniestro fraccionado ajusta los valores constituidos y avisados acumulados | calculo | directa | alta | - |
| [RN-130](DETALLE_REGLAS.md#rn-130) | El desfase del concepto 01 en siniestro fraccionado se calcula con la mora de hace dos meses | calculo | directa | alta | - |
| [RN-131](DETALLE_REGLAS.md#rn-131) | Con mora de hace dos meses o más el período 1 se reubica a esa fecha y se recalculan los períodos | calculo | directa | alta | - |
| [RN-128-D](DETALLE_REGLAS.md#rn-128-d) | Siniestro fraccionado con vencimiento antes del día 15 se recorta a 2 períodos según haya aumento | calculo | directa | media | - |
| [RN-133](DETALLE_REGLAS.md#rn-133) | Si el período 2 termina en febrero de año bisiesto se suma un día | calculo | directa | alta | - |
| [RN-128-E](DETALLE_REGLAS.md#rn-128-e) | Siniestro no fraccionado con más de 2 períodos se recorta a 2 y se recalculan fechas y acumulados | calculo | directa | alta | - |
| [RN-128-F](DETALLE_REGLAS.md#rn-128-f) | El desfase del siniestro no fraccionado con más de 2 períodos no resta períodos ni días adicionales | calculo | directa | alta | - |
| [RN-NEW-80](DETALLE_REGLAS.md#rn-new-80) | El número de períodos son los meses de 30 días entre la mora y el cierre del período contable | calculo | directa | alta | - |
| [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81) | Un error al consultar el período contable se informa y aborta el cálculo de períodos | validacion_campo | directa | alta | - |
| [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82) | En pólizas individuales la vigencia se consulta en SIMON a la fecha de mora | integracion | directa | alta | - |
| [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) | En póliza individual con mora tras el inicio de vigencia el siniestro se recorta a un período | calculo | directa | alta | - |

### F11 (39)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-083](DETALLE_REGLAS.md#rn-083) | En pólizas sin SIMON se rechaza un concepto de recuperación al validar el concepto | validacion_campo | directa | alta | - |
| [RN-084](DETALLE_REGLAS.md#rn-084) | La póliza de desempleo no admite conceptos de recuperación, salvo si tiene SIMON | validacion_campo | directa | alta | - |
| [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88) | Al validar el concepto se describe y, en captura manual, se buscan y validan sus datos | integracion | adaptada | alta | - |
| [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) | Los conceptos elegibles dependen del ramo, el amparo y el estado de cuenta | validacion_campo | adaptada | media | - |
| [RN-086](DETALLE_REGLAS.md#rn-086) | Cambiar los periodos del canon a un valor distinto de 2 solo informa al usuario | validacion_campo | adaptada | alta | - |
| [RN-088](DETALLE_REGLAS.md#rn-088) | En conceptos con estado de cuenta S la fecha desde debe igualar la fecha de mora | validacion_campo | directa | alta | - |
| [RN-089](DETALLE_REGLAS.md#rn-089) | En los demás conceptos la fecha desde no puede ser futura | validacion_campo | directa | alta | - |
| [RN-090](DETALLE_REGLAS.md#rn-090) | En conceptos con estado de cuenta S la fecha hasta no supera la mora más los periodos | validacion_campo | directa | alta | - |
| [RN-091-A](DETALLE_REGLAS.md#rn-091-a) | En los demás conceptos la fecha hasta no puede ser futura | validacion_campo | directa | alta | - |
| [RN-091-B](DETALLE_REGLAS.md#rn-091-b) | La fecha hasta de un concepto no puede ser anterior a su fecha desde | validacion_campo | directa | alta | - |
| [RN-172](DETALLE_REGLAS.md#rn-172) | Un concepto de siniestro con aumento exige un concepto de recuperación mensual base | precondicion | directa | alta | - |
| [RN-181](DETALLE_REGLAS.md#rn-181) | No se borra un concepto de un siniestro objetado | estado | directa | alta | - |
| [RN-182](DETALLE_REGLAS.md#rn-182) | No se borra un concepto que ya está en un recibo de caja en estado I, M o T | estado | directa | alta | - |
| [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) | En captura manual el concepto actualiza los valores acumulados del amparo y siniestro | calculo | adaptada | media | - |
| [RN-085](DETALLE_REGLAS.md#rn-085) | Con concepto distinto de 01 los valores totales se calculan por el número de periodos | calculo | directa | alta | - |
| [RN-087](DETALLE_REGLAS.md#rn-087) | Con un solo periodo y mora tardía, el primer mes se liquida a 30 días y el segundo en cero | calculo | directa | alta | - |
| [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103) | Los periodos de un concepto de valor deben ser mayores que cero | validacion_campo | adaptada | media | - |
| [RN-092-A](DETALLE_REGLAS.md#rn-092-a) | El valor constituido de una recuperación base se vuelve mensual al insertar | calculo | directa | alta | - |
| [RN-092-B](DETALLE_REGLAS.md#rn-092-b) | En un aviso de aumento se borra el aumento y queda solo el valor inicial al actualizar | calculo | directa | alta | - |
| [RN-171](DETALLE_REGLAS.md#rn-171) | En recuperaciones el valor constituido es el avisado dividido por los periodos | calculo | directa | alta | - |
| [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) | Al insertar un concepto se asignan por defecto las claves del amparo, la liquidación y el estado | persistencia | adaptada | alta | - |
| [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86) | Con valor de desfase distinto de cero en la deuda se calcula el desfase | integracion | directa | alta | F12 |
| [RN-173-A](DETALLE_REGLAS.md#rn-173-a) | Al actualizar, el aumento del siniestro se traslada al concepto de recuperación base | persistencia | directa | alta | - |
| [RN-173-B](DETALLE_REGLAS.md#rn-173-b) | Al insertar, la recuperación mensual base se crea siempre y se guarda su valor mensual | persistencia | directa | media | - |
| [RN-174-A](DETALLE_REGLAS.md#rn-174-a) | El canon y la cuota se registran como aumentos del siniestro al insertar | persistencia | directa | alta | - |
| [RN-175](DETALLE_REGLAS.md#rn-175) | Dos valores distintos y no nulos marcan el siniestro como aumento y registran sus meses | calculo | directa | alta | - |
| [RN-176-A](DETALLE_REGLAS.md#rn-176-a) | Si el usuario no paga el aumento, se ajusta el aumento inicial y se elimina el del mes siguiente | calculo | directa | alta | - |
| [RN-176-B](DETALLE_REGLAS.md#rn-176-b) | Sin aumento, el aviso de valor solo ajusta el aumento inicial con el menor valor mensual | calculo | directa | alta | - |
| [RN-177](DETALLE_REGLAS.md#rn-177) | En recuperación mensual del canon o la cuota se actualiza el valor del aumento si el aviso es normal | persistencia | directa | alta | - |
| [RN-183-A](DETALLE_REGLAS.md#rn-183-a) | Al borrar un concepto se eliminan sus aumentos y liquidación y se restan los acumulados | persistencia | adaptada | alta | - |
| [RN-229](DETALLE_REGLAS.md#rn-229) | Tras borrar un concepto se elimina el valor base y su liquidación pendiente del periodo | persistencia | adaptada | alta | - |
| [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93) | Al guardar, el concepto de valor del siniestro se inserta, actualiza o borra en su tabla | persistencia | directa | media | - |
| [RN-NEW-94](DETALLE_REGLAS.md#rn-new-94) | Al guardar, se actualizan los totales y periodos del concepto editado | persistencia | directa | media | - |
| [RN-NEW-95](DETALLE_REGLAS.md#rn-new-95) | Al guardar, se borra la fila del concepto eliminado del siniestro | persistencia | directa | media | - |
| [RN-178](DETALLE_REGLAS.md#rn-178) | Todo concepto del siniestro debe tener su fila de deuda; si falta, se crea al insertar | persistencia | adaptada | alta | - |
| [RN-174-B](DETALLE_REGLAS.md#rn-174-b) | Tras insertar canon o cuota se envía la liquidación | integracion | adaptada | media | - |
| [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91) | Un cambio de valor avisado envía a liquidación según sea aviso de aumento o no | integracion | adaptada | alta | - |
| [RN-179](DETALLE_REGLAS.md#rn-179) | Al insertar un siniestro nuevo se registra en siniestros nuevos para generar el pago | persistencia | adaptada | alta | - |
| [RN-180](DETALLE_REGLAS.md#rn-180) | Sin conceptos de canon en el siniestro, el siniestro nuevo se marca como recuperación | calculo | directa | alta | - |

### F12 (14)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-078-A](DETALLE_REGLAS.md#rn-078-a) | Registrar manualmente la recuperación exige valor avisado del amparo básico del siniestro | precondicion | adaptada | alta | - |
| [RN-076](DETALLE_REGLAS.md#rn-076) | El valor de desfase es los días de desfase entre 30 por la suma de canon y cuota asegurados | calculo | directa | alta | - |
| [RN-077](DETALLE_REGLAS.md#rn-077) | Los conceptos de recuperación se recalculan solo si cambiaron los días de desfase | estado | adaptada | alta | - |
| [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84) | Tras registrar la recuperación RE01 se ajustan los acumulados avisados según el cambio de valor | calculo | directa | alta | - |
| [RN-079-A](DETALLE_REGLAS.md#rn-079-a) | El desfase genera recuperación RE01 para el canon y RE02 para la cuota con estado inicial | calculo | directa | alta | - |
| [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85) | El cálculo del desfase suma los valores a los acumulados avisados sin restar el previo | calculo | directa | alta | - |
| [RN-200](DETALLE_REGLAS.md#rn-200) | El valor de recuperación de cada concepto es los días de desfase entre 30 por su valor asegurado | calculo | directa | alta | - |
| [RN-201](DETALLE_REGLAS.md#rn-201) | El concepto asegurado 01 se recupera como RE01 y cualquier otro como RE02 | calculo | directa | alta | - |
| [RN-204](DETALLE_REGLAS.md#rn-204) | Un aviso sin número de siniestro recibe su consecutivo al registrar la recuperación | integracion | directa | alta | - |
| [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) | Los días y el valor de desfase modificados se guardan en la deuda vigente | persistencia | directa | media | - |
| [RN-078-B](DETALLE_REGLAS.md#rn-078-b) | El valor de recuperación digitado se registra como concepto RE01 del amparo básico | persistencia | directa | alta | - |
| [RN-079-B](DETALLE_REGLAS.md#rn-079-b) | Cada concepto de recuperación se actualiza en los valores del siniestro o se inserta si no existe | persistencia | directa | alta | - |
| [RN-202](DETALLE_REGLAS.md#rn-202) | La recuperación RE01 del amparo 01 se actualiza si existe y se inserta si no | persistencia | directa | alta | - |
| [RN-080](DETALLE_REGLAS.md#rn-080) | Los conceptos de recuperación también se reflejan en los valores de demanda para el recibo de caja | persistencia | directa | alta | - |

### F15 (21)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-140](DETALLE_REGLAS.md#rn-140) | En pólizas SIMON el día de la mora debe coincidir con el día de inicio de vigencia | validacion_campo | directa | alta | - |
| [RN-141](DETALLE_REGLAS.md#rn-141) | Un error al consultar la póliza detiene el guardado | validacion_campo | directa | alta | - |
| [RN-146](DETALLE_REGLAS.md#rn-146) | La fecha de aviso del siniestro debe coincidir con la fecha de aviso digitada | validacion_campo | adaptada | alta | - |
| [RN-147](DETALLE_REGLAS.md#rn-147) | En póliza individual la liquidación debe iniciar en la fecha de mora si hay conceptos de cuenta | validacion_campo | directa | alta | - |
| [RN-148](DETALLE_REGLAS.md#rn-148) | Si el canon indemnizado difiere del canon del seguro se registra un ajuste por la diferencia | calculo | adaptada | alta | - |
| [RN-149](DETALLE_REGLAS.md#rn-149) | Si la cuota de administración indemnizada difiere de la del seguro se registra un ajuste | calculo | adaptada | alta | - |
| [RN-NEW-101](DETALLE_REGLAS.md#rn-new-101) | El valor del siniestro y el del seguro se obtienen por solicitud, mora y concepto | calculo | directa | alta | - |
| [RN-150](DETALLE_REGLAS.md#rn-150) | Tras guardar, el aviso debe existir en cabecera y avisos de siniestro para continuar | precondicion | directa | alta | - |
| [RN-NEW-102](DETALLE_REGLAS.md#rn-new-102) | Antes de generar la deuda se validan las reglas de cuota en liquidación | integracion | adaptada | media | - |
| [RN-151](DETALLE_REGLAS.md#rn-151) | La deuda debe generarse bien tras validar cuota y concepto; si falla se limpia la forma | integracion | directa | alta | - |
| [RN-152](DETALLE_REGLAS.md#rn-152) | La solicitud con fecha de mora debe tener al menos un valor de deuda registrado | precondicion | directa | alta | - |
| [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104) | Un siniestro debe conservar al menos un concepto de valor o se rechaza y se borra la deuda | precondicion | adaptada | alta | - |
| [RN-154](DETALLE_REGLAS.md#rn-154) | El ajuste de canon o cuota aumenta la deuda de su concepto por el número de períodos | calculo | directa | media | - |
| [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96) | Al actualizar la deuda se borran los conceptos sin recibo y se suma lo ya pagado | persistencia | directa | alta | - |
| [RN-NEW-97](DETALLE_REGLAS.md#rn-new-97) | El valor de deuda por concepto toma el menor entre avisado y constituido según el amparo | calculo | directa | alta | - |
| [RN-NEW-98](DETALLE_REGLAS.md#rn-new-98) | Lo ya pagado o afianzado se reparte entre los conceptos hasta el valor de cada uno | calculo | directa | alta | - |
| [RN-NEW-99](DETALLE_REGLAS.md#rn-new-99) | La deuda de cada concepto con valor positivo se suma si existe o se inserta si no | persistencia | directa | alta | - |
| [RN-NEW-100](DETALLE_REGLAS.md#rn-new-100) | Si tras reconstruir la deuda no quedan valores registrados, la actualización falla | precondicion | directa | alta | - |
| [RN-155-A](DETALLE_REGLAS.md#rn-155-a) | El responsable de cobro y el alistamiento se obtienen del aviso de siniestro | integracion | directa | alta | - |
| [RN-155-B](DETALLE_REGLAS.md#rn-155-b) | El responsable de cobro se copia a la ubicación de la carpeta del alistamiento | persistencia | directa | alta | - |
| [RN-158](DETALLE_REGLAS.md#rn-158) | El guardado se confirma con un único commit al final y se vuelve al bloque de deuda | integracion | adaptada | alta | - |

### F16 (4)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-160](DETALLE_REGLAS.md#rn-160) | El vencimiento del límite de cobertura se calcula con el último límite registrado | calculo | directa | alta | - |
| [RN-161](DETALLE_REGLAS.md#rn-161) | Un error o la falta de límite de cobertura deja el vencimiento vacío y no se objeta | validacion_campo | directa | alta | - |
| [RN-162](DETALLE_REGLAS.md#rn-162) | Se objeta por límite de cobertura si este vence en o antes de la fecha de mora | estado | adaptada | alta | - |
| [RN-163](DETALLE_REGLAS.md#rn-163) | La objeción del siniestro se registra por el paquete de objetar y subsanar | integracion | adaptada | alta | - |

### F17 (4)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-164](DETALLE_REGLAS.md#rn-164) | Solo las pólizas de tipo C generan reserva | precondicion | directa | alta | - |
| [RN-165](DETALLE_REGLAS.md#rn-165) | La reserva suma el valor asegurado de los conceptos 01 y 02 del siniestro | calculo | directa | alta | - |
| [RN-166](DETALLE_REGLAS.md#rn-166) | La reserva solo se registra si el total acumulado es distinto de cero | precondicion | directa | alta | - |
| [RN-167](DETALLE_REGLAS.md#rn-167) | Si el ingreso de la reserva devuelve mensaje, el siniestro no se crea y se deshace todo | integracion | adaptada | alta | - |


## 3. Reglas adaptadas (forma frente a API)

| RN | Regla | Cómo cambia en la API |
|---|---|---|
| [RN-270](DETALLE_REGLAS.md#rn-270) | Al volver de otra forma, la solicitud recibida se carga y se limpia antes de consultar | La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD |
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | La causa del siniestro se consulta por causa y ramo; si no existe solo se avisa | Consultar la descripción de la causa por causa y ramo en CAUSAS_SNSTRO; si no existe, la descripción queda NULL y se agrega una advertencia… |
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | Las fechas de aviso se sincronizan y los avisos siguientes heredan la del primero | En la consulta, la fecha de aviso mostrada (DRV_FCHA_AVISO) es la del aviso; si hay varios avisos se devuelve la fecha del primero para los siguientes |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Los datos de póliza y ramo del aviso de siniestro se copian a la deuda | La consulta devuelve póliza, clase y ramo del aviso en los datos de la deuda |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | El tipo de tarifa del amparo se consulta y, si no existe, se asume único con aviso | Obtener TAP_TPO_TSA por amparo, ramo, sucursal y compañía; si no existe, asumir 'U' y agregar advertencia 'La Tarifa No Existe' |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Al entrar a la dirección se carga la dirección de estudio de la solicitud | Si no se informa dirección del inmueble, se consulta DIRECCIONES con tipo 'E' (estudio) de la solicitud… |
| [RN-074](DETALLE_REGLAS.md#rn-074) | Si la solicitud tiene cambios de arrendatarios en operación se informa sin bloquear | Si la solicitud tiene filas en RSGOS_SGMNTO… |
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Si la solicitud ya tiene documentos de siniestro, se informa que el contrato fue aprobado | Si existen filas en DTLLE_DCMNTOS_SNSTRO para la solicitud, el resultado incluye la advertencia 'El contrato ya fue revisado y aprobado'… |
| [RN-019](DETALLE_REGLAS.md#rn-019) | Con período de carencia en la solicitud se marca la carencia y se informa | Si FUN_TIENE_PERI_CARENCIA devuelve 'S'… |
| [RN-020-B](DETALLE_REGLAS.md#rn-020-b) | Con arrendatario hallado se consulta la póliza de desempleo; si falla, queda en N | Misma regla, con compañía, sección y ramo de desempleo leídos de la configuración del paquete… |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | Un error inesperado al validar la solicitud se informa con su detalle y aborta | Cualquier excepción no controlada en la validación de la solicitud devuelve error con código de resultado; el detalle (SQLERRM)… |
| [RN-048](DETALLE_REGLAS.md#rn-048) | El botón de anular no consulta el permiso del usuario y depende solo de los permisos cargados | La anulación no consulta FUN_PERMISO_USUARIO; la autorización queda a cargo de la capa que invoca la API |
| [RN-067](DETALLE_REGLAS.md#rn-067) | No se puede desocupar un inmueble que ya está desocupado | Si DVA_FCHA_DSCPCION no es nula, rechazar la desocupación con 'El Inmueble Ya Fue Desocupado' |
| [RN-068](DETALLE_REGLAS.md#rn-068) | Desocupar un inmueble exige que el usuario tenga permiso sobre la desocupación | Si FUN_PERMISO_USUARIO(usuario de entrada,'IDSCPCION') devuelve 'N', rechazar con 'No existe permiso asignados para esta opción' |
| [RN-115](DETALLE_REGLAS.md#rn-115) | Una solicitud sin riesgo vigente se informa como retirada y se busca su riesgo de recibos | Si la solicitud no tiene fila en RSGOS_VGNTES… |
| [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) | Solicitud estudiada fuera del seguro: exige la dirección del inmueble y toma póliza del estudio | Solicitud estudiada y no ingresada al seguro: tomar póliza, clase y ramo de SLCTDES_ESTDIOS… |
| [RN-031](DETALLE_REGLAS.md#rn-031) | No se inserta un aviso fuera de consulta si el siniestro está doblemente reportado | Antes de insertar cualquier registro del aviso (deuda, aviso, amparos, valores), si se detectó doble reporte (R-G1-077/078)… |
| [RN-021](DETALLE_REGLAS.md#rn-021) | La fecha de aviso no puede ser futura, pero solo se informa y no bloquea | Si fecha de aviso > SYSDATE se rechaza con 'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual' |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | Al validar la fecha de aviso en alta se verifica que no haya siniestro anterior | Al registrar (siempre alta, nunca modo consulta) se ejecuta la verificación VERIFICAR_SIN_ANTERIOR con solicitud y fecha de mora |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | Si hay un siniestro objetado con pago objetado, se informa la fecha de aviso máxima | Si existe aviso de la solicitud con estado '09' y pago '03', el resultado incluye advertencia con la fecha de aviso máxima; continúa |
| [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) | Se guarda la fecha de mora previa para detectar si luego cambia | La fecha de mora anterior (ANT_FCHA_MRA) es la almacenada en DDAS_VGNTES_ARRNDMNTOS antes de la modificación; se usa para detectar cambio de fecha |
| [RN-026](DETALLE_REGLAS.md#rn-026) | La fecha de mora debe ser posterior a la del último siniestro con amparo básico | Si la fecha de mora <= última mora de siniestros con amparo '01' de la solicitud… |
| [RN-027-A](DETALLE_REGLAS.md#rn-027-a) | El rango de mora no puede estar ya pagado por un siniestro anterior | Si PR_VALIDA_PAGO_ANTERIOR = 'S' rechazar con 'El rango de la fecha ya ha sido pagado en otro siniestro' y deshacer la transacción |
| [RN-268](DETALLE_REGLAS.md#rn-268) | Al cambiar la fecha de mora se avisa que se va a actualizar, sin bloquear | Si la mora cambió al actualizar, el resultado incluye advertencia 'VA A ACTUALIZAR LA FECHA DE MORA' |
| [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) | Se informa si ya existe un siniestro con la misma fecha de mora y no es recuperación | Si existe aviso con la misma fecha de mora (trunc) y el concepto no es de recuperación… |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | Se marca doble reporte si el mes anterior tiene aviso vigente con más de un período | Si existe aviso de la solicitud con mora = ADD_MONTHS(mora,-1), estado no en ('04','06') y MAX(VSN_PRDOS) del amparo '01' con VPR_TPO_VLOR='S' > 1… |
| [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) | Se marca doble reporte si una liquidación pagada de otra mora cubre la fecha de mora | Si existe liquidación '03' de otra mora, concepto 'S', origen no en ('N','E'), amparo '01', y la mora cae en su rango… |
| [RN-250](DETALLE_REGLAS.md#rn-250) | Un aviso con un ramo inexistente se rechaza | Validar que el ramo del aviso exista; si no, rechazar con 'Este Ramo no Existe' (en la forma lo detecta ORA-02291 SNA_RMO_FK) |
| [RN-252-A](DETALLE_REGLAS.md#rn-252-a) | No se borra el aviso si tiene siniestros Altra asociados | No se anula/borra el aviso si existen siniestros Altra (SAL_SNA_FK); devolver 'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra' |
| [RN-252-B](DETALLE_REGLAS.md#rn-252-b) | No se borra el aviso si tiene pagos efectuados | No se borra el aviso si existen pagos efectuados (PES_SNA_FK)… |
| [RN-252-C](DETALLE_REGLAS.md#rn-252-c) | No se borra el aviso si tiene objeciones | No se borra el aviso si existen objeciones (OBS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros' |
| [RN-252-D](DETALLE_REGLAS.md#rn-252-d) | No se borra el aviso si tiene liquidaciones | No se borra el aviso si existen liquidaciones (LQS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros' |
| [RN-252-E](DETALLE_REGLAS.md#rn-252-e) | No se borra el aviso si tiene contratos por devolver | No se borra el aviso si existen contratos por devolver (CND_SNA_FK)… |
| [RN-252-F](DETALLE_REGLAS.md#rn-252-f) | No se puede borrar un aviso de siniestro que tiene amparos asociados | No se borra el aviso si existen amparos (AMS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros' |
| [RN-252-G](DETALLE_REGLAS.md#rn-252-g) | No se puede borrar un aviso de siniestro que tiene ajustes asociados | No se borra el aviso si existen ajustes (AJS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros' |
| [RN-254-A](DETALLE_REGLAS.md#rn-254-a) | No se admite un aviso duplicado para el mismo siniestro y ramo | Si ya existe aviso para el mismo siniestro y ramo (SNA_PK), rechazar con 'Existe un Registro para el mismo Siniestro y Ramo' |
| [RN-254-B](DETALLE_REGLAS.md#rn-254-b) | No se admite un amparo duplicado dentro del aviso | Si ya existe el amparo para el mismo siniestro (AMS_PK), rechazar con 'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro' |
| [RN-254-C](DETALLE_REGLAS.md#rn-254-c) | Un concepto de valor duplicado en el siniestro marca error en la operación | Si ya existe el valor del concepto para el amparo, ramo y siniestro (VSN_PK)… |
| [RN-256-A](DETALLE_REGLAS.md#rn-256-a) | Una llave duplicada no prevista o una validación de datos muestra el texto del servidor | Violación de PK no conocida o de check (ORA-02290) devuelve error con código de resultado; el texto del servidor solo se registra internamente |
| [RN-256-B](DETALLE_REGLAS.md#rn-256-b) | Los errores definidos por el usuario se muestran con el texto del servidor | Errores ORA-20000..20999 de las rutinas invocadas se propagan como error de negocio con su primer mensaje |
| [RN-262-A](DETALLE_REGLAS.md#rn-262-a) | Si la causa no existe para el ramo, solo se informa y no se bloquea el aviso | Causa inexistente para el ramo: 'Esta Causa no Existe para el Ramo' |
| [RN-236](DETALLE_REGLAS.md#rn-236) | Con solicitud sin seguro y estudiada la dirección del inmueble es obligatoria | Si la solicitud no tiene seguro y está estudiada (hoy GLOBAL.DIRECCION='S'), la dirección del inmueble es parámetro obligatorio; si falta… |
| [RN-082](DETALLE_REGLAS.md#rn-082) | Los amparos adicionales 02 a 05 marcan la sesión con adicionales y cambian el cálculo de fechas | Un amparo es adicional si su código está en '02'..'05'; el paquete lo deduce del amparo recibido (no existe GLOBAL.ADICIONALES)… |
| [RN-107-A](DETALLE_REGLAS.md#rn-107-a) | No se borra un amparo que tenga valores de siniestro asociados | No se borra el amparo si existen valores de siniestro (VSN_AMS_FK); mensaje 'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros' |
| [RN-107-B](DETALLE_REGLAS.md#rn-107-b) | No se borra un amparo que tenga pagos efectuados asociados | No se borra el amparo si existen valores pagos efectuados (VPE_AMS_FK) |
| [RN-107-C](DETALLE_REGLAS.md#rn-107-c) | No se borra un amparo que tenga deudas asociadas | No se borra el amparo si existen valores deudas (VLD_AMS_FK) |
| [RN-107-D](DETALLE_REGLAS.md#rn-107-d) | No se borra un amparo que tenga valores ajustados asociados | No se borra el amparo si existen valores ajustados (VAJ_AMS_FK) |
| [RN-122](DETALLE_REGLAS.md#rn-122) | Los conceptos de siniestro no permiten editar el valor avisado ni el constituido | Para conceptos de siniestro (VPR_TPO_VLOR='S') los valores avisado y constituido los calcula el paquete y se ignoran si el llamador los informa… |
| [RN-078-A](DETALLE_REGLAS.md#rn-078-a) | Registrar manualmente la recuperación exige valor avisado del amparo básico del siniestro | Para registrar manualmente el valor de recuperación debe existir valor avisado del amparo básico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01')… |
| [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88) | Al validar el concepto se describe y, en captura manual, se buscan y validan sus datos | En captura manual de conceptos se describe el concepto y se ejecutan PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO; en la carga automática se omiten |
| [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) | Los conceptos elegibles dependen del ramo, el amparo y el estado de cuenta | El concepto debe estar permitido para el ramo y amparo (VLRES_AMPRO_PRDCTO), distinto de su concepto base… |
| [RN-086](DETALLE_REGLAS.md#rn-086) | Cambiar los periodos del canon a un valor distinto de 2 solo informa al usuario | Si el canon '01' se informa con períodos distintos de 2 y 0, sin cambio de fecha de mora, retiro y sin marca 'A'… |
| [RN-146](DETALLE_REGLAS.md#rn-146) | La fecha de aviso del siniestro debe coincidir con la fecha de aviso digitada | La fecha de aviso del aviso (SNA_FCHA_AVSO) debe ser igual a la fecha de aviso recibida; si no… |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | Si se halla la póliza, se toman de ella la persona, la clase y el ramo del siniestro | Los datos de la persona de la póliza y de póliza, clase y ramo resueltos se devuelven como salida y se usan para el aviso (SNA_*) |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Sin póliza hallada, se obtiene de la solicitud con clase y ramo de configuración | Misma regla, con la clase de póliza y el ramo leídos de la configuración del paquete (CNF_CLASE_POLIZA, hoy '00'; CNF_RAMO, hoy '12')… |
| [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24) | Con amparos adicionales, la fecha de mora es la de aviso y se pasa al amparo | Si el amparo es adicional ('02'..'05'), fecha de mora = fecha de aviso y SNA_FCHA_AVSO = fecha de aviso; sin navegación de cursor |
| [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26) | En un aviso nuevo, al salir de la fecha de aviso se buscan los riesgos vigentes | Al registrar un aviso nuevo, el paquete ejecuta una sola vez la carga automática de riesgos vigentes (PR_BUSCAR_RSGOS_VGNTES, F10) |
| [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) | Al salir de la fecha de mora en un aviso nuevo se buscan los riesgos vigentes | Al registrar un aviso nuevo, tras validar la fecha de mora se ejecuta la carga automática de riesgos sin sumar (SUMAR='N') |
| [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) | Si cambia la fecha de mora de un registro existente se recalculan los riesgos vigentes | Si la fecha de mora recibida difiere de la almacenada, ejecutar PR_BUSCAR_RSGOS_VGNTES_DIF_MRA sin sumar |
| [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44) | El alta del aviso registra usuario y fecha del sistema, sin fecha de último pago | Auditoría del alta: SNA_USRIO = usuario recibido como parámetro de entrada (p_usuario), SNA_FCHA_MDFCCION = SYSDATE, fecha de último pago NULL |
| [RN-269-B](DETALLE_REGLAS.md#rn-269-b) | El alta de una deuda registra el usuario y la fecha del sistema | Auditoría del alta de la deuda: DVA_USRIO = usuario recibido como parámetro de entrada; DVA_FCHA_MDFCCION = SYSDATE |
| [RN-102-B](DETALLE_REGLAS.md#rn-102-b) | Al crear el amparo se registra el usuario y la fecha de modificación si falta | AMS_USRIO = usuario recibido como parámetro de entrada; AMS_FCHA_MDFCCION = SYSDATE si viene nula |
| [RN-110](DETALLE_REGLAS.md#rn-110) | La carga automática de riesgos y amparo básico no corre si hay amparos adicionales | La carga automática de riesgos, amparo básico y conceptos solo se ejecuta si el amparo recibido no es adicional ('02'..'05')… |
| [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) | Al iniciar la carga automática se reinician las banderas y los acumulados del aviso | La carga automática se ejecuta en modo generación: sin validar VSN_CNCPTO_VLOR ni valor avisado… |
| [RN-117-A](DETALLE_REGLAS.md#rn-117-a) | En el retiro de un solo período, los conceptos se cargan desde recibos a la fecha de mora | En el retiro, períodos = TRAER_PERIODOS(fecha retiro); el paquete fija internamente CAMBIO_FECHA='N' y RETIRO='S' |
| [RN-117-B](DETALLE_REGLAS.md#rn-117-b) | Un retiro de varios períodos pasa los conceptos a recuperación y calcula el valor de desfase | Retiro con más de un período: conceptos en recuperación (RETIRADA='R', PERIODOS=2), VSN_PRDOS=2, VALOR_DESFASE=(constituido/NUM_PERIODOS)*PERIODOS… |
| [RN-125](DETALLE_REGLAS.md#rn-125) | Sin vigente ni recibos en la mora ni en el mes siguiente, se avisa que el seguro no estaba vigente | Si ni la mora ni el mes siguiente tienen vigencia ni recibo, el resultado incluye la advertencia 'El seguro no esta Vigente en la Fecha de Mora'… |
| [RN-127](DETALLE_REGLAS.md#rn-127) | En el cambio de mora los períodos se recalculan según la mora si no hay adicionales | En el cambio de fecha de mora los períodos son TRAER_PERIODOS(mora), no el valor por defecto; solo para amparo no adicional |
| [RN-129](DETALLE_REGLAS.md#rn-129) | Las solicitudes de un rango configurado consultadas por un rol específico no se recortan | Las solicitudes dentro del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE y CNF_SOLICITUD_EXCEPCION_HASTA, hoy 1900000 y 1930000)… |
| [RN-077](DETALLE_REGLAS.md#rn-077) | Los conceptos de recuperación se recalculan solo si cambiaron los días de desfase | Si los días de desfase recibidos difieren de los almacenados, se recalculan los conceptos de recuperación con CALCULAR_DESFASE |
| [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) | En captura manual el concepto actualiza los valores acumulados del amparo y siniestro | Los acumulados constituido y avisado de amparo, aviso y deuda se recalculan a partir de los valores de los conceptos recibidos… |
| [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103) | Los periodos de un concepto de valor deben ser mayores que cero | Antes de calcular o persistir un concepto de valor… |
| [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) | Al insertar un concepto se asignan por defecto las claves del amparo, la liquidación y el estado | Valores por defecto de la fila VSN: claves del amparo, liquidación '02', fecha de reporte = fecha de aviso… |
| [RN-148](DETALLE_REGLAS.md#rn-148) | Si el canon indemnizado difiere del canon del seguro se registra un ajuste por la diferencia | Si el canon '01' indemnizado difiere del del seguro (ambos > 0), insertar en AMNTOS_SNSTROS (con lista de columnas) un ajuste del ramo CNF_RAMO… |
| [RN-149](DETALLE_REGLAS.md#rn-149) | Si la cuota de administración indemnizada difiere de la del seguro se registra un ajuste | Ídem para cuota '02': si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, insertar (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01'… |
| [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) | Un error al crear el aviso se informa con prefijo y cancela el guardado | Cualquier error al insertar el aviso deshace la transacción y devuelve error genérico; el SQLERRM solo se registra internamente |
| [RN-235-A](DETALLE_REGLAS.md#rn-235-a) | Se verifica si el arrendatario del riesgo de recibos es cliente restringido | Por cada arrendatario del riesgo de recibos se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO… |
| [RN-235-B](DETALLE_REGLAS.md#rn-235-b) | Se verifica si el arrendatario del riesgo vigente es cliente restringido | Misma verificación de cliente restringido para el riesgo vigente (NITS) |
| [RN-235-C](DETALLE_REGLAS.md#rn-235-c) | Se verifica si el arrendatario aprobado es cliente restringido antes de la solicitud | Misma verificación para arrendatarios aprobados (solicitud sin seguro y estudiada) |
| [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) | Los arrendatarios se buscan por prioridad: riesgo vigente, recibos, aprobados y registrados | Prioridad de fuentes de arrendatarios: riesgo vigente, riesgo de recibos del certificado más reciente, aprobados… |
| [RN-105-A](DETALLE_REGLAS.md#rn-105-a) | Tras crear el amparo se registra la recuperación con los días y el valor de desfase | Tras insertar el amparo, si la carga automática activó la recuperación (retiro con más de un período)… |
| [RN-105-B](DETALLE_REGLAS.md#rn-105-b) | Cualquier error tras crear el amparo se muestra como error con prefijo 2 | Cualquier error al insertar el amparo (incluida la recuperación) deshace la transacción y devuelve error genérico… |
| [RN-183-A](DETALLE_REGLAS.md#rn-183-a) | Al borrar un concepto se eliminan sus aumentos y liquidación y se restan los acumulados | Al borrar un concepto de valor, registro valida con FU_BORRA_CONCEPTO_DEUDA (función de base de datos existente)… |
| [RN-229](DETALLE_REGLAS.md#rn-229) | Tras borrar un concepto se elimina el valor base y su liquidación pendiente del periodo | Después de borrar un concepto de valor, registro invoca PR_BORRA_VALOR del paquete de liquidación… |
| [RN-178](DETALLE_REGLAS.md#rn-178) | Todo concepto del siniestro debe tener su fila de deuda; si falta, se crea al insertar | Todo concepto del siniestro debe tener fila en VLRES_DDAS (valor constituido si VPR_ESTDO_CNTA='S', avisado en los demás; origen 'G', VLD_NMRO_PGOS=2) |
| [RN-NEW-102](DETALLE_REGLAS.md#rn-new-102) | Antes de generar la deuda se validan las reglas de cuota en liquidación | Antes de generar la deuda (FU_ACTUALIZA_DEUDA, R-G6-012), registro invoca VALIDAR_CUOTA del paquete de liquidación… |
| [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104) | Un siniestro debe conservar al menos un concepto de valor o se rechaza y se borra la deuda | Al guardar, si el siniestro no tiene ningún concepto en VLRES_SNSTROS se rechaza la operación con el mensaje 'No puede borrar todos los conceptos… |
| [RN-174-B](DETALLE_REGLAS.md#rn-174-b) | Tras insertar canon o cuota se envía la liquidación | Tras insertar un concepto '01' o '02', el paquete de registro invoca la generación de liquidación del paquete de liquidación… |
| [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91) | Un cambio de valor avisado envía a liquidación según sea aviso de aumento o no | Si cambia el valor avisado de un concepto '01' o '02'… |
| [RN-179](DETALLE_REGLAS.md#rn-179) | Al insertar un siniestro nuevo se registra en siniestros nuevos para generar el pago | El siniestro nuevo se registra en SNSTROS_NUEVOS (fecha de pago, póliza, item, mora, siniestro, ramo, '01', 'S', usuario de entrada, SYSDATE)… |
| [RN-162](DETALLE_REGLAS.md#rn-162) | Se objeta por límite de cobertura si este vence en o antes de la fecha de mora | Si el vencimiento del límite <= mora… |
| [RN-163](DETALLE_REGLAS.md#rn-163) | La objeción del siniestro se registra por el paquete de objetar y subsanar | Invocar PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(solicitud, siniestro, mora, amparo '01', ramo CNF_RAMO, estado, 0, '03', 'S', OUT VMENSAJE)… |
| [RN-167](DETALLE_REGLAS.md#rn-167) | Si el ingreso de la reserva devuelve mensaje, el siniestro no se crea y se deshace todo | Si PRC_INGRESO_RESERVA devuelve mensaje, deshacer la transacción… |
| [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) | Al anular el siniestro se confirma de inmediato el cambio y solo se informa el éxito | La API de anulación ejecuta ANULAR_SINIESTRO y confirma la transacción sin pedir confirmación… |
| [RN-158](DETALLE_REGLAS.md#rn-158) | El guardado se confirma con un único commit al final y se vuelve al bloque de deuda | La API confirma la transacción una sola vez al final; ante errores previos deshace y no confirma |

## 4. Reglas descartadas (110)

| Id | Regla | Motivo |
|---|---|---|
| [R-G1-008](DETALLE_REGLAS.md#r-g1-008) | La consulta del último aumento del canon está desactivada por lentitud | vigente=false: TRAER_ULTIMO_AUMENTO comentada por lentitud |
| [R-G1-023](DETALLE_REGLAS.md#r-g1-023) | Se puede restringir la consulta de avisos por la descripción de la causa del siniestro | ui: restricción de ENTER-QUERY por descripción de causa |
| [R-G1-025](DETALLE_REGLAS.md#r-g1-025) | Al validar la solicitud se reinician las marcas de póliza de desempleo, carencia y póliza | Reinicio de variables de pantalla; el paquete calcula las marcas en cada llamada |
| [R-G1-032](DETALLE_REGLAS.md#r-g1-032) | El estado de una póliza individual no bloquea porque su mensaje está desactivado | vigente=false: rama con mensaje comentado que ejecuta null |
| [R-G1-035](DETALLE_REGLAS.md#r-g1-035) | La verificación del saldo de certificados de la póliza individual fue reemplazada por la de pago | vigente=false: verificación por CRTFCDOS comentada, reemplazada por FUN_VALIDA_PAGO_PLZA |
| [R-G1-044](DETALLE_REGLAS.md#r-g1-044) | La alerta de límite especial de la solicitud está comentada y no se aplica | vigente=false: alerta de límite especial comentada |
| [R-G1-052](DETALLE_REGLAS.md#r-g1-052) | Al cambiar la fecha de aviso del siniestro se recalcula la fecha de pago | duplicada de R-G1-048 y R-G1-051 (mismo cálculo y rechazo en otro trigger) |
| [R-G1-066](DETALLE_REGLAS.md#r-g1-066) | La regla de 180 días de la fecha de mora se repite al salir del campo | duplicada de R-G1-063 (misma regla de 180 días en otro trigger) |
| [R-G1-069](DETALLE_REGLAS.md#r-g1-069) | La validación de mora más reciente se repite al verificar siniestro anterior | duplicada de R-G1-068 (misma validación en VERIFICAR_SIN_ANTERIOR) |
| [R-G1-079](DETALLE_REGLAS.md#r-g1-079) | Variante comentada que validaba liquidaciones en estado 01 y no se ejecuta | vigente=false: variante comentada |
| [R-G1-080](DETALLE_REGLAS.md#r-g1-080) | Los períodos de mora se calculan en meses de 30 días hasta el fin del período vigente | vigente=false: TRAER_PERIODOS no se invoca y su salida nunca se asigna (H-11) |
| [R-G1-083](DETALLE_REGLAS.md#r-g1-083) | Al guardar el aviso se inserta con solicitud, fecha de mora, fecha de aviso y póliza | DA-15: duplicada de R-G2-090, que es el INSERT completo de AVSOS_SNSTROS |
| [R-G1-084](DETALLE_REGLAS.md#r-g1-084) | Al cambiar la fecha de aviso o la póliza se actualiza el aviso del siniestro | DA-04: duplicada de R-G2-091 |
| [R-G2-002](DETALLE_REGLAS.md#r-g2-002) | No se inserta una deuda fuera de consulta si el siniestro está doblemente reportado | duplicada de R-G2-001 (misma validación RN-031 en PRE-INSERT de DVA) |
| [R-G2-005](DETALLE_REGLAS.md#r-g2-005) | El consecutivo solo se actualiza si el aviso no tiene número de siniestro | duplicada de R-G2-004 (condición de invocación y doble manejo de errores del mismo consecutivo) |
| [R-G2-023](DETALLE_REGLAS.md#r-g2-023) | La verificación previa al borrado de un aviso de siniestro no comprueba nada | Sin efecto: CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH=FALSE no comprueba nada; cubierta por R-G2-022 |
| [R-G2-025](DETALLE_REGLAS.md#r-g2-025) | La verificación previa al borrado de una deuda vigente no comprueba nada | Sin efecto: verificación con P_CHECK_BOTH=FALSE; cubierta por R-G2-024 |
| [R-G2-028](DETALLE_REGLAS.md#r-g2-028) | Un error por varias filas al consultar abonos también bloquea la anulación, pero no se alcanza | duplicada de R-G2-027 (RN-230): rama TOO_MANY_ROWS inalcanzable con SUM sin GROUP BY |
| [R-G2-031](DETALLE_REGLAS.md#r-g2-031) | Registro duplicado del control de pagos a la inmobiliaria previo a la anulación | duplicada de R-G2-030 (RN-231 es entrada duplicada del catálogo) |
| [R-G2-035](DETALLE_REGLAS.md#r-g2-035) | Registro duplicado del control de siniestro en estado 02 previo a la anulación | duplicada de R-G2-034 (RN-233 es entrada duplicada del catálogo) |
| [R-G2-044](DETALLE_REGLAS.md#r-g2-044) | Al duplicar un aviso, los totales se ajustan restando el valor previo guardado | ui: ajuste de sumario de pantalla al duplicar registro (KEY-DUPREC) |
| [R-G2-045](DETALLE_REGLAS.md#r-g2-045) | Al limpiar un aviso, los totales se corrigen según si la fila era nueva o ya existía | ui: ajuste de sumario de pantalla al limpiar registro (KEY-CLRREC) |
| [R-G2-046](DETALLE_REGLAS.md#r-g2-046) | Al borrar un aviso, los totales se reducen por el valor previo guardado | ui: ajuste de sumario de pantalla al borrar registro (KEY-DELREC); los sumarios los calcula R-G1-022 |
| [R-G2-047](DETALLE_REGLAS.md#r-g2-047) | Al limpiar los avisos se aborta si hay cambios y se recalculan los totales de la solicitud | ui: limpiar bloque y recalcular sumarios de pantalla (KEY-CLRBLK) |
| [R-G2-048](DETALLE_REGLAS.md#r-g2-048) | Al consultar avisos se calculan los totales y se advierte si pueden no ser exactos | ui: advertencia de sumarios en consulta restringida; duplicada de R-G1-022 |
| [R-G2-049](DETALLE_REGLAS.md#r-g2-049) | Un aviso nuevo hereda clase, número de póliza y ramo de la deuda ya cargada | duplicada de R-G2-013 (herencia de póliza, clase y ramo al aviso); GLOBAL.DIRECCION es estado de pantalla |
| [R-G2-051](DETALLE_REGLAS.md#r-g2-051) | Un aviso con una combinación inexistente de causa y ramo se rechaza | duplicada de R-G2-081 (causa y ramo deben existir); aquí solo es el mapeo de ORA-02291 SNA_CAS_FK |
| [R-G2-059](DETALLE_REGLAS.md#r-g2-059) | Para buscar avisos de siniestro debe existir primero un registro de deuda | Error de Forms 41105 de navegación (buscar avisos sin registro de deuda); en la API deuda y aviso se registran juntos |
| [R-G2-060](DETALLE_REGLAS.md#r-g2-060) | Para insertar avisos de siniestro debe existir primero un registro de deuda | Error de Forms 41106 de navegación (insertar aviso sin registro de deuda); en la API se registran juntos |
| [R-G2-061](DETALLE_REGLAS.md#r-g2-061) | Una deuda duplicada muestra el mensaje de error y cancela la operación | duplicada de R-G1-067 (RN-025: ya existe deuda con la misma solicitud y mora); aquí es el mapeo de DVA_PK |
| [R-G2-067](DETALLE_REGLAS.md#r-g2-067) | Los demás errores del servidor se dejan al manejo propio de cada bloque | Control de flujo interno del manejador de errores de la forma (RETURN FALSE); sin efecto de negocio |
| [R-G2-068](DETALLE_REGLAS.md#r-g2-068) | Antes de clasificar un error se descartan los errores recursivos de la pila | Manejo de pila de errores de Forms (ORA-00604); sin efecto de negocio |
| [R-G2-069](DETALLE_REGLAS.md#r-g2-069) | Una referencia inexistente distinta de causa o ramo muestra el error del servidor y cancela | Manejo genérico de ORA-02291 de Forms; cubierto por R-G2-065 |
| [R-G2-070](DETALLE_REGLAS.md#r-g2-070) | Un borrado con registros dependientes no previstos muestra el error del servidor y cancela | Manejo genérico de ORA-02292 de Forms; cubierto por R-G2-065 |
| [R-G2-071](DETALLE_REGLAS.md#r-g2-071) | Un error de Forms no clasificado se muestra con tipo, código y texto, y cancela | Error de Forms no clasificado; pantalla pura |
| [R-G2-072](DETALLE_REGLAS.md#r-g2-072) | El error de Forms 40100 muestra una alerta de precaución y cancela | Código de error de Forms 40100 (primer registro); pantalla pura |
| [R-G2-073](DETALLE_REGLAS.md#r-g2-073) | Tratamiento del mensaje de error de Forms 40102 | Código de error de Forms 40102; pantalla pura |
| [R-G2-074](DETALLE_REGLAS.md#r-g2-074) | Tratamiento del mensaje de error de Forms 40103 | Código de error de Forms 40103; pantalla pura |
| [R-G2-075](DETALLE_REGLAS.md#r-g2-075) | Tratamiento del mensaje de error de Forms 40202 | Código de error de Forms 40202 (campo obligatorio digitado); pantalla pura, la API valida con parámetros obligatorios |
| [R-G2-076](DETALLE_REGLAS.md#r-g2-076) | Tratamiento del mensaje de error de Forms 41000 | Código de error de Forms 41000; pantalla pura |
| [R-G2-077](DETALLE_REGLAS.md#r-g2-077) | Tratamiento del mensaje de error de Forms 41004 | Código de error de Forms 41004; pantalla pura |
| [R-G2-078](DETALLE_REGLAS.md#r-g2-078) | Tratamiento del mensaje de error de Forms 41045 | Código de error de Forms 41045; pantalla pura |
| [R-G2-079](DETALLE_REGLAS.md#r-g2-079) | Tratamiento del mensaje de error de Forms 41830 | Código de error de Forms 41830 (LOV sin datos); pantalla pura |
| [R-G2-082](DETALLE_REGLAS.md#r-g2-082) | No se puede borrar una deuda si hay avisos para esa solicitud y fecha de mora | duplicada de R-G2-024 y R-G2-020 (no borrar deuda con avisos) |
| [R-G2-083](DETALLE_REGLAS.md#r-g2-083) | No se puede borrar un aviso si existen ajustes para su ramo y siniestro | duplicada de R-G2-058 (aviso con ajustes AJSTES_SNSTROS no se borra); RN-265 es la rutina CGRI de la misma comprobación |
| [R-G2-086](DETALLE_REGLAS.md#r-g2-086) | Exigir conceptos de valor antes de guardar la deuda está desactivado | vigente=false: bloque comentado del PRE-INSERT de DVA |
| [R-G2-088](DETALLE_REGLAS.md#r-g2-088) | El registro del límite al insertar un aviso se movió a un trigger de la base | vigente=false: INSERTAR_LIMITE comentado (pasó a un trigger de BD) |
| [R-G2-089](DETALLE_REGLAS.md#r-g2-089) | Al confirmar se guarda primero el aviso y sus arrendatarios, y luego se validan las deudas | Orden de ejecución de pantalla (POST antes de validaciones, H-22)… |
| [R-G2-092](DETALLE_REGLAS.md#r-g2-092) | Al grabar una deuda nueva se insertan sus valores por defecto de preinserción | duplicada de R-G1-081 (INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS) |
| [R-G2-097](DETALLE_REGLAS.md#r-g2-097) | El bloque de arrendatarios también es de solo consulta y no se navega a él | El bloque ARR no se usa: ningún trigger abre WINDOW3 ni navega a él (posible resto de versión anterior) |
| [R-G2-098](DETALLE_REGLAS.md#r-g2-098) | El nombre del arrendatario retirado se consulta en terceros, no se guarda | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; retirados) |
| [R-G2-099](DETALLE_REGLAS.md#r-g2-099) | El nombre del arrendatario vigente se consulta en terceros al mostrarlo | duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; vigentes) |
| [R-G2-100](DETALLE_REGLAS.md#r-g2-100) | Al salir de la dirección sin inmueble se informa y se regresa a la solicitud | duplicada de R-G2-105 (dirección del inmueble obligatoria); aquí es el botón SALIR de DRC (navegación) |
| [R-G2-119](DETALLE_REGLAS.md#r-g2-119) | Arrendatarios, direcciones y envíos a áreas se insertan solo al guardar arrendatarios | duplicada de R-G2-116, R-G2-108 y R-G2-112 (resumen de sus INSERT) |
| [R-G2-123](DETALLE_REGLAS.md#r-g2-123) | Una deuda nueva se crea sin fecha de desocupación | duplicada de R-G2-084 (fecha de desocupación NULL al insertar la deuda) |
| [R-G2-124](DETALLE_REGLAS.md#r-g2-124) | Al volver de la desocupación se recarga la deuda y se descarta la fecha asignada | Retorno de la forma llamada IDSCPCION por GLOBAL.FCHA_DSCPCION; la reconsulta descarta la asignación de pantalla |
| [R-G2-125](DETALLE_REGLAS.md#r-g2-125) | Antes de abrir la desocupación se guardan los cambios y se envía la solicitud | Navegación: PR_COMMIT y CALL_FORM('IDSCPCION') |
| [R-G2-126](DETALLE_REGLAS.md#r-g2-126) | La fecha de desocupación de la deuda se actualiza al guardar la forma | DA-03: la fecha de desocupación la escribe PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA… |
| [R-G3-005](DETALLE_REGLAS.md#r-g3-005) | Un amparo adicional 02 a 05 exige que el inmueble esté desocupado | duplicada de R-G2-122 (misma condición de desocupación para amparos '02'..'05') |
| [R-G3-006](DETALLE_REGLAS.md#r-g3-006) | El tipo de tarifa del amparo se toma de la tarifa por ramo, sucursal y compañía | duplicada de R-G1-017 (PR_TIPO_DE_PRIMA) |
| [R-G3-007](DETALLE_REGLAS.md#r-g3-007) | Sin tarifa para el amparo se informa y se asume el tipo de tarifa U | duplicada de R-G1-017 (tarifa 'U' por defecto) |
| [R-G3-012](DETALLE_REGLAS.md#r-g3-012) | No se crea un amparo si el siniestro está reportado en doble | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar) |
| [R-G3-013](DETALLE_REGLAS.md#r-g3-013) | No se borra un amparo mientras tenga conceptos de valor en el detalle | duplicada de R-G2-019 (amparo no se borra con conceptos hijos) |
| [R-G3-016](DETALLE_REGLAS.md#r-g3-016) | Al consultar cada amparo se revalida que su código exista en el producto | duplicada de R-G3-001 y R-G1-016 (re-validación del amparo existente al consultar) |
| [R-G3-017](DETALLE_REGLAS.md#r-g3-017) | Al consultar un amparo se obtiene el significado de su estado de siniestro | duplicada de R-G1-011 (significado de AMS_ESTDO) |
| [R-G3-018](DETALLE_REGLAS.md#r-g3-018) | Al consultar un amparo se carga el tipo de tarifa del amparo | duplicada de R-G1-017 (PR_TIPO_DE_PRIMA al consultar) |
| [R-G3-023](DETALLE_REGLAS.md#r-g3-023) | Un amparo con código inexistente en el producto se rechaza con mensaje propio | duplicada de R-G3-003 (el amparo debe existir); aquí es el mapeo de ORA-02291 AMS_APR_FK |
| [R-G3-024](DETALLE_REGLAS.md#r-g3-024) | Para buscar amparos debe existir primero un aviso de siniestro | Error de Forms 41105 de navegación (buscar amparos sin aviso) |
| [R-G3-025](DETALLE_REGLAS.md#r-g3-025) | Para crear amparos debe existir primero un registro en avisos de siniestros | Error de Forms 41106 (insertar amparos sin aviso); en la API los amparos se registran con el aviso |
| [R-G3-026](DETALLE_REGLAS.md#r-g3-026) | Los errores no reconocidos en amparos se muestran con tipo, código y texto | ui: manejador de errores de Forms del bloque AMS |
| [R-G3-027](DETALLE_REGLAS.md#r-g3-027) | En amparos se bloquea limpiar el bloque y duplicar registros o ítems | ui: teclas anuladas en AMS (H-10) |
| [R-G3-028](DETALLE_REGLAS.md#r-g3-028) | La validación duplicada del amparo no tiene invocadores y es código muerto probable | vigente=false: PR_VALIDA_AMPARO sin invocadores (H-04) |
| [R-G4-003](DETALLE_REGLAS.md#r-g4-003) | La póliza de la solicitud se resuelve y su resultado decide si se valida el registro | duplicada de R-G1-029 (IBUSCA_POLIZA); solo V_RESUL se usa después |
| [R-G4-011](DETALLE_REGLAS.md#r-g4-011) | La rama que asigna la póliza vigente tras comparar la mora con la vigencia nunca se ejecuta | Rama inalcanzable: el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple dentro del ELSE externo |
| [R-G4-017](DETALLE_REGLAS.md#r-g4-017) | Sin riesgo vigente ni recibo en la mora, se verifica si la solicitud fue estudiada alguna vez | duplicada de R-G4-018 (invocación de BUSCA_ESTUDIO cuando no hay riesgo vigente ni recibo) |
| [R-G4-022](DETALLE_REGLAS.md#r-g4-022) | Al terminar la búsqueda se reactivan las validaciones y el foco vuelve a la fecha de mora | Restablecimiento de banderas y foco de pantalla (GENERA, PRIMER, GO_ITEM) |
| [R-G4-039](DETALLE_REGLAS.md#r-g4-039) | El aviso de mora posterior al riesgo vigente está en una rama que nunca se alcanza | Rama inalcanzable: repite la condición implícita del ELSE externo (mensaje informativo) |
| [R-G4-058](DETALLE_REGLAS.md#r-g4-058) | Al terminar el cambio de mora se valida el registro del siniestro y se restablecen los controles | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO al terminar la carga)… |
| [R-G4-061](DETALLE_REGLAS.md#r-g4-061) | Con cero períodos y mora anterior al aviso, la asignación de un período nunca se cumple | Rama inalcanzable de TRAER_PERIODOS (resta negativa >= 5 es siempre falsa) |
| [R-G5-003](DETALLE_REGLAS.md#r-g5-003) | Antes de editar días o valor de desfase se guarda el valor previo para detectar cambios | ui: guarda valores previos en variables de pantalla (ANT_*); el paquete los lee de BD |
| [R-G5-014](DETALLE_REGLAS.md#r-g5-014) | La recuperación redondea los periodos al actualizar pero no al insertar | duplicada de R-G5-013 (hallazgo de redondeo registrado allí) |
| [R-G5-015](DETALLE_REGLAS.md#r-g5-015) | La recuperación se registra en las deudas del recibo solo desde el cálculo de desfase | duplicada de R-G5-010 (RN-203: el código está en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION) |
| [R-G5-017](DETALLE_REGLAS.md#r-g5-017) | Tras insertar el amparo se registra la recuperación si el retiro la activó | duplicada de R-G3-014 (RN-105: INSERTAR_RECUPERACION tras insertar el amparo) |
| [R-G5-026](DETALLE_REGLAS.md#r-g5-026) | Antes de editar los periodos se guardan los valores actuales del concepto | ui: guarda valores previos en SVE_VSN_* de pantalla |
| [R-G5-028](DETALLE_REGLAS.md#r-g5-028) | Pedir cambio de fecha de mora al modificar periodos del canon está deshabilitado | vigente=false: rama comentada de RN-086 |
| [R-G5-030](DETALLE_REGLAS.md#r-g5-030) | Un siniestro recortado a un periodo por vigencia SIMON se valida al entrar al registro | duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO); aquí es el disparo al entrar a un registro de pantalla |
| [R-G5-038](DETALLE_REGLAS.md#r-g5-038) | En aviso con aumento los totales se recalculan con el valor avisado mensual | duplicada de R-G5-037 (RN-170 es el mismo cálculo del PRE-UPDATE con marca 'A') |
| [R-G5-056](DETALLE_REGLAS.md#r-g5-056) | El borrado de un concepto elimina en cascada sus aumentos y su liquidación del periodo | DA-01: duplicada de R-G1-072, R-G1-073 y R-G1-074 del paquete de liquidación… |
| [R-G5-058](DETALLE_REGLAS.md#r-g5-058) | El borrado de aumentos, liquidación y valor base solo se dispara desde el borrado del concepto | duplicada de R-G5-055 y R-G5-057 (descripción de la secuencia de borrado) |
| [R-G5-059](DETALLE_REGLAS.md#r-g5-059) | Un concepto que no existe para el amparo del producto se rechaza con mensaje propio | duplicada de R-G5-024 y R-G4-030 (el concepto debe existir y estar permitido); aquí es el mapeo de ORA-02291 VSN_VAR_FK |
| [R-G5-060](DETALLE_REGLAS.md#r-g5-060) | Para buscar o insertar valores del siniestro debe existir un registro de amparo | Error de Forms 41105/41106 de navegación (amparo requerido para buscar o insertar valores)… |
| [R-G5-061](DETALLE_REGLAS.md#r-g5-061) | No se inserta un concepto si el siniestro está reportado doblemente, salvo en consulta | duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar) |
| [R-G5-062](DETALLE_REGLAS.md#r-g5-062) | Solo la violación de la llave del concepto activa el aviso de información actualizada | duplicada de R-G2-064 (mapeo de ORA-00001 VSN_PK); V_ERROR es bandera de pantalla |
| [R-G5-067](DETALLE_REGLAS.md#r-g5-067) | Al consultar un concepto se calculan los valores mensuales y se busca el asegurado | duplicada de R-G1-018, R-G1-019 y R-G1-020 (POST-QUERY de VSN) |
| [R-G5-068](DETALLE_REGLAS.md#r-g5-068) | Al limpiar un concepto se revierten sus valores en los acumulados del siniestro | ui: KEY-CLRREC de VSN ajusta acumulados de pantalla al limpiar un registro |
| [R-G5-069](DETALLE_REGLAS.md#r-g5-069) | Limpiar bloque y duplicar registro o campo no están permitidos en los conceptos | ui: teclas anuladas en VSN (H-10) |
| [R-G6-003](DETALLE_REGLAS.md#r-g6-003) | Una póliza individual no registra siniestros si su vigencia vence antes de la mora | duplicada de R-G1-031 (RN-016: póliza individual con vigencia terminada) |
| [R-G6-004](DETALLE_REGLAS.md#r-g6-004) | No puede existir otro siniestro cercano o doble al registrado | duplicada de R-G1-064… |
| [R-G6-005](DETALLE_REGLAS.md#r-g6-005) | El rango de la fecha de mora no puede estar pagado en otro siniestro | duplicada de R-G1-070 y R-G1-071 (rango de mora ya pagado) |
| [R-G6-006](DETALLE_REGLAS.md#r-g6-006) | No se guarda si la fecha de mora cambió sin confirmarse con Enter | Confirmación con Enter y GLOBAL.CAMBIO_FECHA son de pantalla; el recálculo por cambio de mora lo cubre R-G1-073 |
| [R-G6-014](DETALLE_REGLAS.md#r-g6-014) | El siniestro se registra como nuevo para telegramas y cartas, ignorando duplicados | duplicada de R-G5-051 (mismo INSERT en SNSTROS_NUEVOS que ya intenta el POST-INSERT de VSN) |
| [R-G6-018](DETALLE_REGLAS.md#r-g6-018) | Los valores del siniestro sin deuda se trasladan a la deuda como constituido o avisado | duplicada de R-G5-050 (RN-178: inserción en VLRES_DDAS desde VLRES_SNSTROS con origen 'G' y VLD_NMRO_PGOS=2) |
| [R-G6-019](DETALLE_REGLAS.md#r-g6-019) | Un siniestro sin concepto 01 queda clasificado como de recuperación | duplicada de R-G5-052 (siniestro nuevo de tipo 'R' sin concepto '01') |
| [R-G6-030](DETALLE_REGLAS.md#r-g6-030) | Al guardar se insertan deuda, aviso, amparos y valores del siniestro antes de validar la deuda | duplicada de R-G1-081, R-G1-083, R-G3-029, R-G5-064 y R-G2-087… |
| [R-G6-031](DETALLE_REGLAS.md#r-g6-031) | La deuda es válida si existen la cabecera de arrendamiento y el aviso del siniestro | duplicada de R-G6-011 (RN-150: existencia de cabecera y aviso) |
| [R-G6-032](DETALLE_REGLAS.md#r-g6-032) | Se borra la cabecera de deuda vigente huérfana de la solicitud y fecha de mora | duplicada de R-G1-027 (borrado de la cabecera DVA huérfana) |
| [R-G6-034](DETALLE_REGLAS.md#r-g6-034) | Se confirma si la solicitud con fecha de mora tiene valores de deuda registrados | vigente=false: F_VALIDA_VLRES_DDAS sin invocadores activos (H-04) |
| [R-G6-041](DETALLE_REGLAS.md#r-g6-041) | Al salir con cambios se pregunta si guardar y se recalcula la deuda tras confirmar | ui: PR_COMMIT con alerta CG$ASK_COMMIT y limpieza de bloque; el cálculo de deuda lo cubre R-G6-012 |
| [R-G6-042](DETALLE_REGLAS.md#r-g6-042) | La autorización por falta de delegación en el ingreso de siniestros está deshabilitada | vigente=false: VALIDAR_INGRESO_SINIESTRO comentado y deshabilitado (H-04, H-19) |
| [R-G6-043](DETALLE_REGLAS.md#r-g6-043) | Si no hay deuda tras reconstruirla se informa el error y se limpia la forma | duplicada de R-G6-012 (RN-151: la deuda debe generarse) |

## 5. Reglas por revisar (confianza media o baja, o no vigentes)

| RN | Confianza | Vigente | Regla |
|---|---|---|---|
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | media | Sí | Al entrar a la dirección se carga la dirección de estudio de la solicitud |
| [RN-042-C](DETALLE_REGLAS.md#rn-042-c) | media | Sí | No se permite borrar deudas vigentes desde la pantalla |
| [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) | media | Sí | Los conceptos elegibles dependen del ramo, el amparo y el estado de cuenta |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | media | Sí | Al consultar el valor del siniestro se completa el nombre del asegurado |
| [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27) | media | Sí | Si tras una cesión la póliza de riesgos vigentes difiere, se reemplaza la póliza |
| [RN-120-B](DETALLE_REGLAS.md#rn-120-b) | media | Sí | El segundo período de un concepto desde recibos promedia el valor mensual ponderado por períodos |
| [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) | media | Sí | Los valores del amparo básico de recibos se suman a lo cargado del vigente en modo mixto |
| [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) | media | Sí | En recuperación se usa el concepto de recuperación y el valor constituido queda en cero |
| [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) | media | Sí | Los subprocedimientos del cambio de mora difieren en retiro, orden de conceptos y acumulados |
| [RN-128-D](DETALLE_REGLAS.md#rn-128-d) | media | Sí | Siniestro fraccionado con vencimiento antes del día 15 se recorta a 2 períodos según haya aumento |
| [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) | media | Sí | En captura manual el concepto actualiza los valores acumulados del amparo y siniestro |
| [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103) | media | Sí | Los periodos de un concepto de valor deben ser mayores que cero |
| [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) | media | Sí | Al guardar la deuda se inserta con estado inicial 01 y se bloquea el doble reporte |
| [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) | media | Sí | Al cambiar la fecha de mora se actualiza solo esa fecha en la deuda vigente |
| [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51) | media | Sí | Al guardar un aviso nuevo se inserta el siniestro con sus valores y fechas de captura |
| [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) | media | Sí | Los días y el valor de desfase modificados se guardan en la deuda vigente |
| [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) | media | Sí | Al guardar un amparo nuevo se insertan clave, causa, valores, estado y auditoría |
| [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) | media | Sí | Al actualizar un amparo solo cambian el valor avisado, el constituido y el estado |
| [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) | media | Sí | El borrado de un amparo queda restringido por sus conceptos y registros hijos |
| [RN-105-A](DETALLE_REGLAS.md#rn-105-a) | media | Sí | Tras crear el amparo se registra la recuperación con los días y el valor de desfase |
| [RN-173-B](DETALLE_REGLAS.md#rn-173-b) | media | Sí | Al insertar, la recuperación mensual base se crea siempre y se guarda su valor mensual |
| [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93) | media | Sí | Al guardar, el concepto de valor del siniestro se inserta, actualiza o borra en su tabla |
| [RN-NEW-94](DETALLE_REGLAS.md#rn-new-94) | media | Sí | Al guardar, se actualizan los totales y periodos del concepto editado |
| [RN-NEW-95](DETALLE_REGLAS.md#rn-new-95) | media | Sí | Al guardar, se borra la fila del concepto eliminado del siniestro |
| [RN-NEW-102](DETALLE_REGLAS.md#rn-new-102) | media | Sí | Antes de generar la deuda se validan las reglas de cuota en liquidación |
| [RN-154](DETALLE_REGLAS.md#rn-154) | media | Sí | El ajuste de canon o cuota aumenta la deuda de su concepto por el número de períodos |
| [RN-174-B](DETALLE_REGLAS.md#rn-174-b) | media | Sí | Tras insertar canon o cuota se envía la liquidación |

## 6. Reglas por tabla

| Tabla | Reglas | RN |
|---|---|---|
| `AJSTES_SNSTROS` | 2 | [RN-042-A](DETALLE_REGLAS.md#rn-042-a), [RN-252-G](DETALLE_REGLAS.md#rn-252-g) |
| `AMNTOS_SNSTROS` | 11 | [RN-148](DETALLE_REGLAS.md#rn-148), [RN-149](DETALLE_REGLAS.md#rn-149), [RN-NEW-101](DETALLE_REGLAS.md#rn-new-101), [RN-173-A](DETALLE_REGLAS.md#rn-173-a), [RN-173-B](DETALLE_REGLAS.md#rn-173-b), [RN-174-A](DETALLE_REGLAS.md#rn-174-a), [RN-175](DETALLE_REGLAS.md#rn-175), [RN-176-A](DETALLE_REGLAS.md#rn-176-a), [RN-176-B](DETALLE_REGLAS.md#rn-176-b), [RN-177](DETALLE_REGLAS.md#rn-177), [RN-183-A](DETALLE_REGLAS.md#rn-183-a) |
| `AMPROS_PRDCTO` | 7 | [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07), [RN-081](DETALLE_REGLAS.md#rn-081), [RN-263-B](DETALLE_REGLAS.md#rn-263-b), [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `AMPROS_SNSTROS` | 17 | [RN-012](DETALLE_REGLAS.md#rn-012), [RN-026](DETALLE_REGLAS.md#rn-026), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-038](DETALLE_REGLAS.md#rn-038), [RN-252-F](DETALLE_REGLAS.md#rn-252-f), [RN-254-B](DETALLE_REGLAS.md#rn-254-b), [RN-107-A](DETALLE_REGLAS.md#rn-107-a), [RN-107-B](DETALLE_REGLAS.md#rn-107-b), [RN-107-C](DETALLE_REGLAS.md#rn-107-c), [RN-107-D](DETALLE_REGLAS.md#rn-107-d), [RN-100](DETALLE_REGLAS.md#rn-100), [RN-101](DETALLE_REGLAS.md#rn-101), [RN-102-A](DETALLE_REGLAS.md#rn-102-a), [RN-102-B](DETALLE_REGLAS.md#rn-102-b), [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60), [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) |
| `ARRENDATARIOS_APROBADOS` | 2 | [RN-235-C](DETALLE_REGLAS.md#rn-235-c), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `ARRNDTRIOS` | 11 | [RN-073](DETALLE_REGLAS.md#rn-073), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-020-A](DETALLE_REGLAS.md#rn-020-a), [RN-118](DETALLE_REGLAS.md#rn-118), [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64), [RN-239-A](DETALLE_REGLAS.md#rn-239-a), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56), [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) |
| `AVSOS_SNSTROS` | 45 | [RN-072](DETALLE_REGLAS.md#rn-072), [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06), [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-012](DETALLE_REGLAS.md#rn-012), [RN-232](DETALLE_REGLAS.md#rn-232), [RN-045](DETALLE_REGLAS.md#rn-045), [RN-031](DETALLE_REGLAS.md#rn-031), [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-025](DETALLE_REGLAS.md#rn-025), [RN-026](DETALLE_REGLAS.md#rn-026), [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35), [RN-032](DETALLE_REGLAS.md#rn-032), [RN-040](DETALLE_REGLAS.md#rn-040), [RN-042-B](DETALLE_REGLAS.md#rn-042-b), [RN-250](DETALLE_REGLAS.md#rn-250), [RN-254-A](DETALLE_REGLAS.md#rn-254-a), [RN-123](DETALLE_REGLAS.md#rn-123), [RN-181](DETALLE_REGLAS.md#rn-181), [RN-146](DETALLE_REGLAS.md#rn-146), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-034](DETALLE_REGLAS.md#rn-034), [RN-035-A](DETALLE_REGLAS.md#rn-035-a), [RN-035-B](DETALLE_REGLAS.md#rn-035-b), [RN-036](DETALLE_REGLAS.md#rn-036), [RN-037-A](DETALLE_REGLAS.md#rn-037-a), [RN-037-B](DETALLE_REGLAS.md#rn-037-b), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42), [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45), [RN-100](DETALLE_REGLAS.md#rn-100), [RN-NEW-101](DETALLE_REGLAS.md#rn-new-101), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46), [RN-041](DETALLE_REGLAS.md#rn-041), [RN-234-A](DETALLE_REGLAS.md#rn-234-a), [RN-047](DETALLE_REGLAS.md#rn-047), [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-150](DETALLE_REGLAS.md#rn-150), [RN-NEW-97](DETALLE_REGLAS.md#rn-new-97), [RN-155-A](DETALLE_REGLAS.md#rn-155-a) |
| `CARPETA_UBICACION` | 1 | [RN-155-B](DETALLE_REGLAS.md#rn-155-b) |
| `CASOS_CBRNZA` | 2 | [RN-234-C](DETALLE_REGLAS.md#rn-234-c), [RN-047](DETALLE_REGLAS.md#rn-047) |
| `CAUSAS_SNSTRO` | 3 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03), [RN-262-A](DETALLE_REGLAS.md#rn-262-a), [RN-262-B](DETALLE_REGLAS.md#rn-262-b) |
| `CG_REF_CODES` | 3 | [RN-075-A](DETALLE_REGLAS.md#rn-075-a), [RN-075-B](DETALLE_REGLAS.md#rn-075-b), [RN-075-C](DETALLE_REGLAS.md#rn-075-c) |
| `CNTRTOS_DVLVER` | 1 | [RN-252-E](DETALLE_REGLAS.md#rn-252-e) |
| `CRTFCDOS` | 1 | [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `DDAS_ARRNDTRIOS` | 4 | [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50), [RN-239-A](DETALLE_REGLAS.md#rn-239-a), [RN-239-B](DETALLE_REGLAS.md#rn-239-b), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `DDAS_VGNTES_ARRNDMNTOS` | 19 | [RN-270](DETALLE_REGLAS.md#rn-270), [RN-071](DETALLE_REGLAS.md#rn-071), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-012](DETALLE_REGLAS.md#rn-012), [RN-013](DETALLE_REGLAS.md#rn-013), [RN-067](DETALLE_REGLAS.md#rn-067), [RN-268](DETALLE_REGLAS.md#rn-268), [RN-042-C](DETALLE_REGLAS.md#rn-042-c), [RN-069](DETALLE_REGLAS.md#rn-069), [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-269-A](DETALLE_REGLAS.md#rn-269-a), [RN-269-B](DETALLE_REGLAS.md#rn-269-b), [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37), [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38), [RN-234-B](DETALLE_REGLAS.md#rn-234-b), [RN-047](DETALLE_REGLAS.md#rn-047), [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87), [RN-150](DETALLE_REGLAS.md#rn-150), [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104) |
| `DEUDAS_CLIENTES` | 1 | [RN-155-A](DETALLE_REGLAS.md#rn-155-a) |
| `DIRECCIONES` | 4 | [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53), [RN-236](DETALLE_REGLAS.md#rn-236), [RN-238-A](DETALLE_REGLAS.md#rn-238-a), [RN-238-B](DETALLE_REGLAS.md#rn-238-b) |
| `DTLLE_DCMNTOS_SNSTRO` | 1 | [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) |
| `ESTADO_CTA_RCBOS` | 5 | [RN-043](DETALLE_REGLAS.md#rn-043), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-181](DETALLE_REGLAS.md#rn-181), [RN-182](DETALLE_REGLAS.md#rn-182), [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96) |
| `HIST_LIMITES_COB_INDEM` | 2 | [RN-160](DETALLE_REGLAS.md#rn-160), [RN-161](DETALLE_REGLAS.md#rn-161) |
| `LQDCNES` | 2 | [RN-183-A](DETALLE_REGLAS.md#rn-183-a), [RN-174-B](DETALLE_REGLAS.md#rn-174-b) |
| `LQDCNES_DTLLE` | 8 | [RN-027-B](DETALLE_REGLAS.md#rn-027-b), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-147](DETALLE_REGLAS.md#rn-147), [RN-234-D](DETALLE_REGLAS.md#rn-234-d), [RN-047](DETALLE_REGLAS.md#rn-047), [RN-183-A](DETALLE_REGLAS.md#rn-183-a), [RN-229](DETALLE_REGLAS.md#rn-229), [RN-174-B](DETALLE_REGLAS.md#rn-174-b) |
| `LQDCNES_SNSTROS` | 1 | [RN-252-D](DETALLE_REGLAS.md#rn-252-d) |
| `OBJCNES_SNSTROS` | 1 | [RN-252-C](DETALLE_REGLAS.md#rn-252-c) |
| `OBLIGACIONES_ALISTAMIENTO` | 1 | [RN-155-A](DETALLE_REGLAS.md#rn-155-a) |
| `PGOS_EFCTDOS_SNSTROS` | 1 | [RN-252-B](DETALLE_REGLAS.md#rn-252-b) |
| `PLZAS` | 18 | [RN-073](DETALLE_REGLAS.md#rn-073), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14), [RN-015](DETALLE_REGLAS.md#rn-015), [RN-016](DETALLE_REGLAS.md#rn-016), [RN-017](DETALLE_REGLAS.md#rn-017), [RN-028-A](DETALLE_REGLAS.md#rn-028-a), [RN-028-B](DETALLE_REGLAS.md#rn-028-b), [RN-029-A](DETALLE_REGLAS.md#rn-029-a), [RN-029-B](DETALLE_REGLAS.md#rn-029-b), [RN-083](DETALLE_REGLAS.md#rn-083), [RN-140](DETALLE_REGLAS.md#rn-140), [RN-141](DETALLE_REGLAS.md#rn-141), [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16), [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28), [RN-164](DETALLE_REGLAS.md#rn-164) |
| `POLIZAS_SIMON` | 2 | [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) |
| `PRDCTO_RCDO` | 3 | [RN-181](DETALLE_REGLAS.md#rn-181), [RN-182](DETALLE_REGLAS.md#rn-182), [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96) |
| `PRMTROS` | 2 | [RN-237-A](DETALLE_REGLAS.md#rn-237-a), [RN-237-B](DETALLE_REGLAS.md#rn-237-b) |
| `RSGOS_RCBOS` | 14 | [RN-115](DETALLE_REGLAS.md#rn-115), [RN-112](DETALLE_REGLAS.md#rn-112), [RN-113-A](DETALLE_REGLAS.md#rn-113-a), [RN-113-B](DETALLE_REGLAS.md#rn-113-b), [RN-114](DETALLE_REGLAS.md#rn-114), [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-125](DETALLE_REGLAS.md#rn-125), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `RSGOS_RCBOS_AMPRO` | 11 | [RN-112](DETALLE_REGLAS.md#rn-112), [RN-113-A](DETALLE_REGLAS.md#rn-113-a), [RN-113-B](DETALLE_REGLAS.md#rn-113-b), [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63), [RN-117-A](DETALLE_REGLAS.md#rn-117-a), [RN-117-B](DETALLE_REGLAS.md#rn-117-b), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `RSGOS_RCBOS_AVLOR` | 15 | [RN-112](DETALLE_REGLAS.md#rn-112), [RN-113-A](DETALLE_REGLAS.md#rn-113-a), [RN-113-B](DETALLE_REGLAS.md#rn-113-b), [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63), [RN-117-A](DETALLE_REGLAS.md#rn-117-a), [RN-117-B](DETALLE_REGLAS.md#rn-117-b), [RN-120-B](DETALLE_REGLAS.md#rn-120-b), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-126-B](DETALLE_REGLAS.md#rn-126-b), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `RSGOS_RCBOS_NITS` | 5 | [RN-051-B](DETALLE_REGLAS.md#rn-051-b), [RN-052](DETALLE_REGLAS.md#rn-052), [RN-053](DETALLE_REGLAS.md#rn-053), [RN-235-A](DETALLE_REGLAS.md#rn-235-a), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `RSGOS_RCBOS_NVDAD` | 2 | [RN-116-A](DETALLE_REGLAS.md#rn-116-a), [RN-116-B](DETALLE_REGLAS.md#rn-116-b) |
| `RSGOS_SGMNTO` | 1 | [RN-074](DETALLE_REGLAS.md#rn-074) |
| `RSGOS_VGNTES` | 16 | [RN-073](DETALLE_REGLAS.md#rn-073), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-051-A](DETALLE_REGLAS.md#rn-051-a), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-115](DETALLE_REGLAS.md#rn-115), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27), [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-111](DETALLE_REGLAS.md#rn-111), [RN-113-A](DETALLE_REGLAS.md#rn-113-a), [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `RSGOS_VGNTES_AMPRO` | 8 | [RN-134](DETALLE_REGLAS.md#rn-134), [RN-111](DETALLE_REGLAS.md#rn-111), [RN-112](DETALLE_REGLAS.md#rn-112), [RN-114](DETALLE_REGLAS.md#rn-114), [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `RSGOS_VGNTES_AVLOR` | 13 | [RN-078-A](DETALLE_REGLAS.md#rn-078-a), [RN-111](DETALLE_REGLAS.md#rn-111), [RN-114](DETALLE_REGLAS.md#rn-114), [RN-120-A](DETALLE_REGLAS.md#rn-120-a), [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69), [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72), [RN-126-A](DETALLE_REGLAS.md#rn-126-a), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79), [RN-079-A](DETALLE_REGLAS.md#rn-079-a), [RN-201](DETALLE_REGLAS.md#rn-201), [RN-NEW-101](DETALLE_REGLAS.md#rn-new-101) |
| `RSGOS_VGNTES_NITS` | 4 | [RN-051-A](DETALLE_REGLAS.md#rn-051-a), [RN-053](DETALLE_REGLAS.md#rn-053), [RN-235-B](DETALLE_REGLAS.md#rn-235-b), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `SLCTDES_ENVIAR_AREAS` | 3 | [RN-240-A](DETALLE_REGLAS.md#rn-240-a), [RN-240-B](DETALLE_REGLAS.md#rn-240-b), [RN-240-C](DETALLE_REGLAS.md#rn-240-c) |
| `SLCTDES_ESTDIOS` | 9 | [RN-073](DETALLE_REGLAS.md#rn-073), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-118](DETALLE_REGLAS.md#rn-118), [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65), [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25), [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78) |
| `SNSTROS_ALTRA` | 1 | [RN-252-A](DETALLE_REGLAS.md#rn-252-a) |
| `SNSTROS_NUEVOS` | 2 | [RN-179](DETALLE_REGLAS.md#rn-179), [RN-180](DETALLE_REGLAS.md#rn-180) |
| `TRFA_AMPROS_PRDCTO` | 1 | [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) |
| `VLRES_AJSTDOS` | 1 | [RN-107-D](DETALLE_REGLAS.md#rn-107-d) |
| `VLRES_AMPRO_PRDCTO` | 1 | [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) |
| `VLRES_DDAS` | 14 | [RN-107-C](DETALLE_REGLAS.md#rn-107-c), [RN-077](DETALLE_REGLAS.md#rn-077), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86), [RN-183-A](DETALLE_REGLAS.md#rn-183-a), [RN-080](DETALLE_REGLAS.md#rn-080), [RN-178](DETALLE_REGLAS.md#rn-178), [RN-151](DETALLE_REGLAS.md#rn-151), [RN-152](DETALLE_REGLAS.md#rn-152), [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104), [RN-154](DETALLE_REGLAS.md#rn-154), [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96), [RN-NEW-98](DETALLE_REGLAS.md#rn-new-98), [RN-NEW-99](DETALLE_REGLAS.md#rn-new-99), [RN-NEW-100](DETALLE_REGLAS.md#rn-new-100) |
| `VLRES_LQDCION` | 5 | [RN-027-B](DETALLE_REGLAS.md#rn-027-b), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-183-A](DETALLE_REGLAS.md#rn-183-a), [RN-229](DETALLE_REGLAS.md#rn-229), [RN-174-B](DETALLE_REGLAS.md#rn-174-b) |
| `VLRES_PGO_EFCTDOS` | 1 | [RN-107-B](DETALLE_REGLAS.md#rn-107-b) |
| `VLRES_PRDCTO` | 25 | [RN-043](DETALLE_REGLAS.md#rn-043), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33), [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-121](DETALLE_REGLAS.md#rn-121), [RN-122](DETALLE_REGLAS.md#rn-122), [RN-083](DETALLE_REGLAS.md#rn-083), [RN-084](DETALLE_REGLAS.md#rn-084), [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90), [RN-088](DETALLE_REGLAS.md#rn-088), [RN-089](DETALLE_REGLAS.md#rn-089), [RN-090](DETALLE_REGLAS.md#rn-090), [RN-091-A](DETALLE_REGLAS.md#rn-091-a), [RN-181](DETALLE_REGLAS.md#rn-181), [RN-182](DETALLE_REGLAS.md#rn-182), [RN-147](DETALLE_REGLAS.md#rn-147), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-117-B](DETALLE_REGLAS.md#rn-117-b), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-092-A](DETALLE_REGLAS.md#rn-092-a), [RN-178](DETALLE_REGLAS.md#rn-178), [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96), [RN-NEW-97](DETALLE_REGLAS.md#rn-new-97) |
| `VLRES_SNSTROS` | 28 | [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35), [RN-039](DETALLE_REGLAS.md#rn-039), [RN-254-C](DETALLE_REGLAS.md#rn-254-c), [RN-107-A](DETALLE_REGLAS.md#rn-107-a), [RN-123](DETALLE_REGLAS.md#rn-123), [RN-147](DETALLE_REGLAS.md#rn-147), [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-077](DETALLE_REGLAS.md#rn-077), [RN-079-A](DETALLE_REGLAS.md#rn-079-a), [RN-200](DETALLE_REGLAS.md#rn-200), [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92), [RN-105-A](DETALLE_REGLAS.md#rn-105-a), [RN-078-B](DETALLE_REGLAS.md#rn-078-b), [RN-079-B](DETALLE_REGLAS.md#rn-079-b), [RN-202](DETALLE_REGLAS.md#rn-202), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86), [RN-173-A](DETALLE_REGLAS.md#rn-173-a), [RN-173-B](DETALLE_REGLAS.md#rn-173-b), [RN-183-A](DETALLE_REGLAS.md#rn-183-a), [RN-229](DETALLE_REGLAS.md#rn-229), [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93), [RN-NEW-94](DETALLE_REGLAS.md#rn-new-94), [RN-NEW-95](DETALLE_REGLAS.md#rn-new-95), [RN-178](DETALLE_REGLAS.md#rn-178), [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104), [RN-NEW-97](DETALLE_REGLAS.md#rn-new-97), [RN-180](DETALLE_REGLAS.md#rn-180) |
| `V_ABRESTDCUENTASTT` | 2 | [RN-044](DETALLE_REGLAS.md#rn-044), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) |

## 7. Reglas por unidad de código de la forma

| Origen | Reglas | RN |
|---|---|---|
| `ACT_CONSEC` | 2 | [RN-033](DETALLE_REGLAS.md#rn-033), [RN-204](DETALLE_REGLAS.md#rn-204) |
| `ANULAR_SINIESTRO` | 11 | [RN-043](DETALLE_REGLAS.md#rn-043), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-044](DETALLE_REGLAS.md#rn-044), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48), [RN-232](DETALLE_REGLAS.md#rn-232), [RN-045](DETALLE_REGLAS.md#rn-045), [RN-234-A](DETALLE_REGLAS.md#rn-234-a), [RN-234-B](DETALLE_REGLAS.md#rn-234-b), [RN-234-C](DETALLE_REGLAS.md#rn-234-c), [RN-234-D](DETALLE_REGLAS.md#rn-234-d), [RN-047](DETALLE_REGLAS.md#rn-047) |
| `BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES)` | 2 | [RN-118](DETALLE_REGLAS.md#rn-118), [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) |
| `CALCULAR_DESFASE` | 6 | [RN-079-A](DETALLE_REGLAS.md#rn-079-a), [RN-NEW-85](DETALLE_REGLAS.md#rn-new-85), [RN-200](DETALLE_REGLAS.md#rn-200), [RN-201](DETALLE_REGLAS.md#rn-201), [RN-079-B](DETALLE_REGLAS.md#rn-079-b), [RN-080](DETALLE_REGLAS.md#rn-080) |
| `CGFK$CHK_AMS_AMS_APR_FK` | 2 | [RN-263-A](DETALLE_REGLAS.md#rn-263-a), [RN-263-B](DETALLE_REGLAS.md#rn-263-b) |
| `CGFK$CHK_SNA_SNA_CAS_FK` | 1 | [RN-262-B](DETALLE_REGLAS.md#rn-262-b) |
| `CGTE$CHECK_CONSTRAINT_VIO` | 5 | [RN-254-A](DETALLE_REGLAS.md#rn-254-a), [RN-254-B](DETALLE_REGLAS.md#rn-254-b), [RN-254-C](DETALLE_REGLAS.md#rn-254-c), [RN-256-A](DETALLE_REGLAS.md#rn-256-a), [RN-256-B](DETALLE_REGLAS.md#rn-256-b) |
| `CONCEPTO_PERIODO_ACTUAL (PR_VALIDA_CONCEPTO)` | 1 | [RN-126-A](DETALLE_REGLAS.md#rn-126-a) |
| `CONCEPTO_PERIODO_ANTERIOR (PR_VALIDA_CONCEPTO)` | 1 | [RN-126-B](DETALLE_REGLAS.md#rn-126-b) |
| `Commit implicito del bloque AMS` | 3 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60), [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) |
| `Commit implicito del bloque DVA` | 3 | [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37), [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38), [RN-NEW-87](DETALLE_REGLAS.md#rn-new-87) |
| `Commit implicito del bloque SNA` | 2 | [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52) |
| `Commit implicito del bloque VSN` | 3 | [RN-NEW-93](DETALLE_REGLAS.md#rn-new-93), [RN-NEW-94](DETALLE_REGLAS.md#rn-new-94), [RN-NEW-95](DETALLE_REGLAS.md#rn-new-95) |
| `FU_ACTUALIZA_DEUDA` | 5 | [RN-NEW-96](DETALLE_REGLAS.md#rn-new-96), [RN-NEW-97](DETALLE_REGLAS.md#rn-new-97), [RN-NEW-98](DETALLE_REGLAS.md#rn-new-98), [RN-NEW-99](DETALLE_REGLAS.md#rn-new-99), [RN-NEW-100](DETALLE_REGLAS.md#rn-new-100) |
| `FU_VALIDA_SOLICITUD` | 10 | [RN-012](DETALLE_REGLAS.md#rn-012), [RN-013](DETALLE_REGLAS.md#rn-013), [RN-014](DETALLE_REGLAS.md#rn-014), [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14), [RN-015](DETALLE_REGLAS.md#rn-015), [RN-016](DETALLE_REGLAS.md#rn-016), [RN-017](DETALLE_REGLAS.md#rn-017), [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15), [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16), [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) |
| `F_POLIZA_PROVISORIA` | 1 | [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) |
| `GUARDAR_ARRENDATARIOS` | 5 | [RN-236](DETALLE_REGLAS.md#rn-236), [RN-239-B](DETALLE_REGLAS.md#rn-239-b), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55), [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS)` | 1 | [RN-239-A](DETALLE_REGLAS.md#rn-239-a) |
| `GUARDAR_ARRENDATARIOS (TPO_NIT = 'I')` | 2 | [RN-237-B](DETALLE_REGLAS.md#rn-237-b), [RN-238-B](DETALLE_REGLAS.md#rn-238-b) |
| `GUARDAR_ARRENDATARIOS (TPO_NIT = 'P')` | 2 | [RN-237-A](DETALLE_REGLAS.md#rn-237-a), [RN-238-A](DETALLE_REGLAS.md#rn-238-a) |
| `GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS)` | 2 | [RN-235-C](DETALLE_REGLAS.md#rn-235-c), [RN-240-C](DETALLE_REGLAS.md#rn-240-c) |
| `GUARDAR_ARRENDATARIOS (cursor NITS)` | 2 | [RN-235-B](DETALLE_REGLAS.md#rn-235-b), [RN-240-B](DETALLE_REGLAS.md#rn-240-b) |
| `GUARDAR_ARRENDATARIOS (cursor NITS_RET)` | 2 | [RN-235-A](DETALLE_REGLAS.md#rn-235-a), [RN-240-A](DETALLE_REGLAS.md#rn-240-a) |
| `INSERTAR_RECUPERACION` | 3 | [RN-200](DETALLE_REGLAS.md#rn-200), [RN-204](DETALLE_REGLAS.md#rn-204), [RN-202](DETALLE_REGLAS.md#rn-202) |
| `KEY-COMMIT` | 14 | [RN-140](DETALLE_REGLAS.md#rn-140), [RN-141](DETALLE_REGLAS.md#rn-141), [RN-146](DETALLE_REGLAS.md#rn-146), [RN-147](DETALLE_REGLAS.md#rn-147), [RN-148](DETALLE_REGLAS.md#rn-148), [RN-149](DETALLE_REGLAS.md#rn-149), [RN-150](DETALLE_REGLAS.md#rn-150), [RN-NEW-102](DETALLE_REGLAS.md#rn-new-102), [RN-151](DETALLE_REGLAS.md#rn-151), [RN-152](DETALLE_REGLAS.md#rn-152), [RN-154](DETALLE_REGLAS.md#rn-154), [RN-155-A](DETALLE_REGLAS.md#rn-155-a), [RN-155-B](DETALLE_REGLAS.md#rn-155-b), [RN-158](DETALLE_REGLAS.md#rn-158) |
| `KEY-COMMIT (tramo límites de cobertura)` | 4 | [RN-160](DETALLE_REGLAS.md#rn-160), [RN-161](DETALLE_REGLAS.md#rn-161), [RN-162](DETALLE_REGLAS.md#rn-162), [RN-163](DETALLE_REGLAS.md#rn-163) |
| `KEY-COMMIT (tramo reservas MABO)` | 4 | [RN-164](DETALLE_REGLAS.md#rn-164), [RN-165](DETALLE_REGLAS.md#rn-165), [RN-166](DETALLE_REGLAS.md#rn-166), [RN-167](DETALLE_REGLAS.md#rn-167) |
| `KEY-DELREC (DVA)` | 1 | [RN-042-B](DETALLE_REGLAS.md#rn-042-b) |
| `KEY-DELREC (SNA)` | 1 | [RN-042-A](DETALLE_REGLAS.md#rn-042-a) |
| `KEY-DELREC (VSN)` | 3 | [RN-181](DETALLE_REGLAS.md#rn-181), [RN-182](DETALLE_REGLAS.md#rn-182), [RN-183-A](DETALLE_REGLAS.md#rn-183-a) |
| `KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)` | 10 | [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-029-A](DETALLE_REGLAS.md#rn-029-a), [RN-029-B](DETALLE_REGLAS.md#rn-029-b), [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22), [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-030](DETALLE_REGLAS.md#rn-030), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27), [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) |
| `KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA` | 2 | [RN-028-A](DETALLE_REGLAS.md#rn-028-a), [RN-028-B](DETALLE_REGLAS.md#rn-028-b) |
| `KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)` | 6 | [RN-024](DETALLE_REGLAS.md#rn-024), [RN-025](DETALLE_REGLAS.md#rn-025), [RN-026](DETALLE_REGLAS.md#rn-026), [RN-027-A](DETALLE_REGLAS.md#rn-027-a), [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) |
| `KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR)` | 1 | [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88) |
| `LOV CGFK$VSN_CNCPTO_VLOR` | 1 | [RN-NEW-90](DETALLE_REGLAS.md#rn-new-90) |
| `NRO_SOL` | 1 | [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) |
| `ON-CHECK-DELETE-MASTER (AMS)` | 1 | [RN-039](DETALLE_REGLAS.md#rn-039) |
| `ON-CHECK-DELETE-MASTER (DVA)` | 1 | [RN-040](DETALLE_REGLAS.md#rn-040) |
| `ON-CHECK-DELETE-MASTER (SNA)` | 1 | [RN-038](DETALLE_REGLAS.md#rn-038) |
| `ON-DELETE (SNA)` | 1 | [RN-041](DETALLE_REGLAS.md#rn-041) |
| `ON-ERROR (AMS)` | 4 | [RN-107-A](DETALLE_REGLAS.md#rn-107-a), [RN-107-B](DETALLE_REGLAS.md#rn-107-b), [RN-107-C](DETALLE_REGLAS.md#rn-107-c), [RN-107-D](DETALLE_REGLAS.md#rn-107-d) |
| `ON-ERROR (SNA)` | 8 | [RN-250](DETALLE_REGLAS.md#rn-250), [RN-252-A](DETALLE_REGLAS.md#rn-252-a), [RN-252-B](DETALLE_REGLAS.md#rn-252-b), [RN-252-C](DETALLE_REGLAS.md#rn-252-c), [RN-252-D](DETALLE_REGLAS.md#rn-252-d), [RN-252-E](DETALLE_REGLAS.md#rn-252-e), [RN-252-F](DETALLE_REGLAS.md#rn-252-f), [RN-252-G](DETALLE_REGLAS.md#rn-252-g) |
| `POST-DELETE (VSN)` | 1 | [RN-229](DETALLE_REGLAS.md#rn-229) |
| `POST-INSERT (AMS)` | 2 | [RN-105-A](DETALLE_REGLAS.md#rn-105-a), [RN-105-B](DETALLE_REGLAS.md#rn-105-b) |
| `POST-INSERT (SNA)` | 1 | [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50) |
| `POST-INSERT (VSN)` | 10 | [RN-172](DETALLE_REGLAS.md#rn-172), [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103), [RN-NEW-86](DETALLE_REGLAS.md#rn-new-86), [RN-173-B](DETALLE_REGLAS.md#rn-173-b), [RN-174-A](DETALLE_REGLAS.md#rn-174-a), [RN-175](DETALLE_REGLAS.md#rn-175), [RN-177](DETALLE_REGLAS.md#rn-177), [RN-178](DETALLE_REGLAS.md#rn-178), [RN-174-B](DETALLE_REGLAS.md#rn-174-b), [RN-179](DETALLE_REGLAS.md#rn-179) |
| `POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES` | 1 | [RN-075-C](DETALLE_REGLAS.md#rn-075-c) |
| `POST-QUERY (AMS) / CGFK$CHK_AMS_AMS_APR_FK` | 1 | [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) |
| `POST-QUERY (AMS) / PR_TIPO_DE_PRIMA` | 1 | [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) |
| `POST-QUERY (ARR_RET)` | 1 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) |
| `POST-QUERY (ARR_VIG)` | 1 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) |
| `POST-QUERY (DVA)` | 3 | [RN-073](DETALLE_REGLAS.md#rn-073), [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01), [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) |
| `POST-QUERY (SNA)` | 3 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) |
| `POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES` | 2 | [RN-075-A](DETALLE_REGLAS.md#rn-075-a), [RN-075-B](DETALLE_REGLAS.md#rn-075-b) |
| `POST-QUERY (SNA) / CGFK$CHK_SNA_SNA_CAS_FK` | 1 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) |
| `POST-QUERY (VSN)` | 3 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) |
| `POST-UPDATE (DVA)` | 1 | [RN-268](DETALLE_REGLAS.md#rn-268) |
| `POST-UPDATE (VSN)` | 8 | [RN-172](DETALLE_REGLAS.md#rn-172), [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103), [RN-173-A](DETALLE_REGLAS.md#rn-173-a), [RN-176-A](DETALLE_REGLAS.md#rn-176-a), [RN-176-B](DETALLE_REGLAS.md#rn-176-b), [RN-177](DETALLE_REGLAS.md#rn-177), [RN-NEW-91](DETALLE_REGLAS.md#rn-new-91), [RN-180](DETALLE_REGLAS.md#rn-180) |
| `PRE-INSERT (AMS)` | 4 | [RN-100](DETALLE_REGLAS.md#rn-100), [RN-101](DETALLE_REGLAS.md#rn-101), [RN-102-A](DETALLE_REGLAS.md#rn-102-a), [RN-102-B](DETALLE_REGLAS.md#rn-102-b) |
| `PRE-INSERT (DVA)` | 2 | [RN-269-A](DETALLE_REGLAS.md#rn-269-a), [RN-269-B](DETALLE_REGLAS.md#rn-269-b) |
| `PRE-INSERT (SNA)` | 14 | [RN-031](DETALLE_REGLAS.md#rn-031), [RN-032](DETALLE_REGLAS.md#rn-032), [RN-034](DETALLE_REGLAS.md#rn-034), [RN-035-A](DETALLE_REGLAS.md#rn-035-a), [RN-035-B](DETALLE_REGLAS.md#rn-035-b), [RN-036](DETALLE_REGLAS.md#rn-036), [RN-037-A](DETALLE_REGLAS.md#rn-037-a), [RN-037-B](DETALLE_REGLAS.md#rn-037-b), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42), [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) |
| `PRE-INSERT (VSN)` | 4 | [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103), [RN-092-A](DETALLE_REGLAS.md#rn-092-a), [RN-171](DETALLE_REGLAS.md#rn-171), [RN-NEW-92](DETALLE_REGLAS.md#rn-new-92) |
| `PRE-QUERY (DVA)` | 1 | [RN-270](DETALLE_REGLAS.md#rn-270) |
| `PRE-QUERY (SNA) / CGSD$GET_SUM_ON_QUERY` | 1 | [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13) |
| `PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA)` | 1 | [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) |
| `PRE-UPDATE (VSN)` | 3 | [RN-NEW-103](DETALLE_REGLAS.md#rn-new-103), [RN-092-B](DETALLE_REGLAS.md#rn-092-b), [RN-171](DETALLE_REGLAS.md#rn-171) |
| `PR_BORRA_VALOR` | 1 | [RN-229](DETALLE_REGLAS.md#rn-229) |
| `PR_BUSCAR_RSGOS_VGNTES` | 16 | [RN-115](DETALLE_REGLAS.md#rn-115), [RN-110](DETALLE_REGLAS.md#rn-110), [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62), [RN-111](DETALLE_REGLAS.md#rn-111), [RN-112](DETALLE_REGLAS.md#rn-112), [RN-113-A](DETALLE_REGLAS.md#rn-113-a), [RN-113-B](DETALLE_REGLAS.md#rn-113-b), [RN-114](DETALLE_REGLAS.md#rn-114), [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64), [RN-116-A](DETALLE_REGLAS.md#rn-116-a), [RN-116-B](DETALLE_REGLAS.md#rn-116-b), [RN-117-A](DETALLE_REGLAS.md#rn-117-a), [RN-117-B](DETALLE_REGLAS.md#rn-117-b), [RN-119](DETALLE_REGLAS.md#rn-119), [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66) |
| `PR_BUSCAR_RSGOS_VGNTES_DIF_MRA` | 16 | [RN-134](DETALLE_REGLAS.md#rn-134), [RN-127](DETALLE_REGLAS.md#rn-127), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77), [RN-NEW-78](DETALLE_REGLAS.md#rn-new-78), [RN-128-A](DETALLE_REGLAS.md#rn-128-a), [RN-129](DETALLE_REGLAS.md#rn-129), [RN-128-B](DETALLE_REGLAS.md#rn-128-b), [RN-132](DETALLE_REGLAS.md#rn-132), [RN-128-C](DETALLE_REGLAS.md#rn-128-c), [RN-130](DETALLE_REGLAS.md#rn-130), [RN-131](DETALLE_REGLAS.md#rn-131), [RN-128-D](DETALLE_REGLAS.md#rn-128-d), [RN-133](DETALLE_REGLAS.md#rn-133), [RN-128-E](DETALLE_REGLAS.md#rn-128-e), [RN-128-F](DETALLE_REGLAS.md#rn-128-f) |
| `PR_BUSCA_CONCEPTO_SNSTRO` | 1 | [RN-123](DETALLE_REGLAS.md#rn-123) |
| `PR_CONSULTA_RSGOS_SGMNTO` | 1 | [RN-074](DETALLE_REGLAS.md#rn-074) |
| `PR_DESCRIBE_CONCEPTO` | 2 | [RN-121](DETALLE_REGLAS.md#rn-121), [RN-122](DETALLE_REGLAS.md#rn-122) |
| `PR_VALIDA_CONCEPTO` | 5 | [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-125](DETALLE_REGLAS.md#rn-125), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) |
| `PR_VALIDA_PAGO_ANTERIOR` | 1 | [RN-027-B](DETALLE_REGLAS.md#rn-027-b) |
| `Propiedades de bloque ARR_RET / ARR_VIG` | 1 | [RN-053](DETALLE_REGLAS.md#rn-053) |
| `Propiedades de bloque DVA` | 1 | [RN-042-C](DETALLE_REGLAS.md#rn-042-c) |
| `Query WHERE del bloque DVA` | 1 | [RN-071](DETALLE_REGLAS.md#rn-071) |
| `Query WHERE del bloque SNA` | 1 | [RN-072](DETALLE_REGLAS.md#rn-072) |
| `RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES)` | 4 | [RN-120-A](DETALLE_REGLAS.md#rn-120-a), [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67), [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68), [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) |
| `RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES)` | 2 | [RN-120-B](DETALLE_REGLAS.md#rn-120-b), [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) |
| `RIESGO_PERIODO_ANTERIOR / RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES_DIF_MRA)` | 1 | [RN-NEW-79](DETALLE_REGLAS.md#rn-new-79) |
| `RIESGO_PERIODO_ANTERIOR_R (PR_BUSCAR_RSGOS_VGNTES)` | 1 | [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) |
| `TRAER_PERIODOS` | 2 | [RN-NEW-80](DETALLE_REGLAS.md#rn-new-80), [RN-NEW-81](DETALLE_REGLAS.md#rn-new-81) |
| `UP_VLDAR_RGSTRO_SNSTRO` | 2 | [RN-NEW-82](DETALLE_REGLAS.md#rn-new-82), [RN-NEW-83](DETALLE_REGLAS.md#rn-new-83) |
| `VALIDAR_DEUDA` | 1 | [RN-NEW-104](DETALLE_REGLAS.md#rn-new-104) |
| `VALIDA_SEGURO_INDEMNIZA` | 1 | [RN-NEW-101](DETALLE_REGLAS.md#rn-new-101) |
| `VERIFICAR_SIN_ANTERIOR` | 4 | [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33), [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) |
| `WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR)` | 3 | [RN-046](DETALLE_REGLAS.md#rn-046), [RN-048](DETALLE_REGLAS.md#rn-048), [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) |
| `WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS)` | 2 | [RN-051-A](DETALLE_REGLAS.md#rn-051-a), [RN-051-B](DETALLE_REGLAS.md#rn-051-b) |
| `WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA)` | 2 | [RN-067](DETALLE_REGLAS.md#rn-067), [RN-068](DETALLE_REGLAS.md#rn-068) |
| `WHEN-NEW-BLOCK-INSTANCE (DRC)` | 1 | [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) |
| `WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO)` | 3 | [RN-069](DETALLE_REGLAS.md#rn-069), [RN-081](DETALLE_REGLAS.md#rn-081), [RN-082](DETALLE_REGLAS.md#rn-082) |
| `WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)` | 2 | [RN-021](DETALLE_REGLAS.md#rn-021), [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE)` | 2 | [RN-076](DETALLE_REGLAS.md#rn-076), [RN-077](DETALLE_REGLAS.md#rn-077) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA)` | 2 | [RN-022](DETALLE_REGLAS.md#rn-022), [RN-023](DETALLE_REGLAS.md#rn-023) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)` | 4 | [RN-011](DETALLE_REGLAS.md#rn-011), [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18), [RN-020-A](DETALLE_REGLAS.md#rn-020-a), [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo` | 1 | [RN-020-B](DETALLE_REGLAS.md#rn-020-b) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA` | 1 | [RN-019](DETALLE_REGLAS.md#rn-019) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` | 1 | [RN-018](DETALLE_REGLAS.md#rn-018) |
| `WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE)` | 3 | [RN-078-A](DETALLE_REGLAS.md#rn-078-a), [RN-NEW-84](DETALLE_REGLAS.md#rn-new-84), [RN-078-B](DETALLE_REGLAS.md#rn-078-b) |
| `WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO)` | 1 | [RN-262-A](DETALLE_REGLAS.md#rn-262-a) |
| `WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO)` | 1 | [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25) |
| `WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)` | 4 | [RN-083](DETALLE_REGLAS.md#rn-083), [RN-084](DETALLE_REGLAS.md#rn-084), [RN-NEW-88](DETALLE_REGLAS.md#rn-new-88), [RN-NEW-89](DETALLE_REGLAS.md#rn-new-89) |
| `WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE)` | 2 | [RN-088](DETALLE_REGLAS.md#rn-088), [RN-089](DETALLE_REGLAS.md#rn-089) |
| `WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA)` | 3 | [RN-090](DETALLE_REGLAS.md#rn-090), [RN-091-A](DETALLE_REGLAS.md#rn-091-a), [RN-091-B](DETALLE_REGLAS.md#rn-091-b) |
| `WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS)` | 3 | [RN-086](DETALLE_REGLAS.md#rn-086), [RN-085](DETALLE_REGLAS.md#rn-085), [RN-087](DETALLE_REGLAS.md#rn-087) |
| `WHERE / ORDER BY del bloque ARR_RET` | 1 | [RN-052](DETALLE_REGLAS.md#rn-052) |

## 8. Decisiones del aprobador

- DA-01: el paquete de liquidación es dueño de la lógica de liquidación y aumentos
- DA-02: columnas que no existen en las tablas
- DA-03: la fecha de desocupación no la escribe este paquete
- DA-04: el paquete permite modificar un aviso ya registrado
- DA-05: división por cero en `VSN_PRDOS`
- DA-06: `VALIDA_CNCPTO_SIN` no se implementa (H-06)
- DA-07: siniestro sin conceptos (H-07)
- DA-08: usuario de entrada (H-23)
- DA-09: comparación valor contra valor (H-26)
- DA-10 a DA-12: hallazgos cerrados con la propuesta
- H-13: dos columnas distintas (decisión de uso)
- DA-13: los deducibles no se implementan (H-13)
- DA-14: constantes de negocio como configuración
- DA-15: R-G1-083 descartada
- DA-17: período contable asignado (H-11, supersede parcialmente DA-11)
- DA-18: operaciones públicas de este paquete (sección 7)
- DA-19: decisiones del Gate 2 (revisión del diseño 1)
- DA-28: correcciones de las pruebas por regla (D-1 y D-2)
- DA-29: correcciones de las pruebas por regla del registro (D-3, D-4 y D-5)
- DA-30: correcciones del caso de éxito controlado (D-7 y D-9)
- DA-31: carga automática de una solicitud sin riesgo vigente ni de recibos (D-11)
- DA-32: el borrado de concepto envía el concepto a liquidación (D-12)
- DA-33: un concepto digitado en el alta llega a los totales del aviso (D-13)
- DA-34: el alta con conceptos digitados fija y valida el amparo (D-14)
- DA-35: un canon o cuota digitados sin periodos se registran sin liquidación (D-15)
- DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)
- DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)
- DA-38: el filtro de estado de cuenta R de RN-NEW-90 aplica solo a los conceptos digitados (D-8)
- DA-39: el periodo 2 sin fecha desde no se envía a liquidación (D-23)
- DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)
- DA-41: estado "Verificado por código" para los casos de falla de base que no se pueden provocar en DEV
- DA-42: resultado esperado de 20 casos de falla de base ajustado al comportamiento del paquete
- DA-43: `TC-RN-208-B-1` se acepta con 1101 y queda ejecutado
- DA-44: con aviso de aumento la modificación iguala el constituido de 01 y 02 al avisado (D-42)
- DA-46: los totales y la edición de un concepto registrado se calculan con EXISTE ya marcado (D-43)
- DA-47: estado "No aplica a la API" para los casos sin resultado observable en la API
- DA-48: TC-RN-148-1 y TC-RN-149-1 esperan 1111 (corrige DA-42 para estos dos casos)
