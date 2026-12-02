# Reglas de negocio consolidadas: ARGSTROADCNAL_M

**Paquete objetivo:** `PKG_NVDDES_SLCTDES`  
**Alcance:** AC, TS  
**Reglas:** 142 (112 aplican, 30 descartadas)  
**Catálogo:** aprobado por aprobador-poc el 2026-11-13 (vigente)  
**Generado por la fábrica de reglas:** 2026-11-24

> Resumen de las reglas extraídas del código y la documentación de la forma, con un título corto por regla (la primera frase de su descripción; se puede reemplazar en `reglas_titulos.json`). Cada RN enlaza a su ficha en [DETALLE_REGLAS.md](DETALLE_REGLAS.md), con la descripción completa, la condición, el origen en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador.

## 1. Resumen

| Medida | Valor |
|---|---|
| Modo de aplicación (todas) | adaptada: 16, descartada: 30, directa: 96 |
| Tipo (las que aplican) | auditoria: 4, calculo: 24, estado: 16, integracion: 14, persistencia: 22, precondicion: 15, validacion_campo: 17 |
| Confianza (las que aplican) | alta: 93, baja: 2, media: 17 |
| Origen (las que aplican) | forma: 48, requerimiento: 64 |
| Documentadas en el catálogo de la forma | 50 |

## 2. Reglas que aplican

### AC (95)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) | La novedad se evalúa en un orden fijo de validaciones antes de ejecutarse y confirmarse | estado | directa | alta | TS |
| [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) | Los campos opcionales sin valor toman sucursal, compañía, ramo y clase por defecto | estado | directa | alta | TS |
| [RN-02](DETALLE_REGLAS.md#rn-02) | Sin punto de atención se asigna el 01 y la novedad no se rechaza | precondicion | directa | alta | TS |
| [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) | Sin conversión Tronador para la sucursal se bloquea la novedad | precondicion | directa | alta | TS |
| [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) | Oficina, ciudad y concepto de tesorería se derivan de parámetros y no bloquean | estado | directa | alta | TS |
| [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) | Cuota de administración, dirección y canon ausentes conservan el valor vigente | validacion_campo | directa | alta | TS |
| [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) | El descuento y su concepto se definen según el interruptor de descontar liquidación | validacion_campo | directa | alta | TS |
| [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) | Solicitud, usuario, canon y póliza destino son obligatorios según la novedad | validacion_campo | directa | media | TS |
| [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) | Solo se aceptan novedades de ampliación de canon o traslado de póliza | validacion_campo | directa | alta | TS |
| [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) | La novedad se rechaza si la solicitud no existe en estudios de solicitud | precondicion | directa | alta | TS |
| [RN-ASG](DETALLE_REGLAS.md#rn-asg) | Se bloquea la novedad si la solicitud ya está asegurada como riesgo vigente | precondicion | directa | alta | TS |
| [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) | Se rechaza la novedad si la solicitud no tiene resultado de estudio previo | precondicion | directa | alta | TS |
| [RN-003](DETALLE_REGLAS.md#rn-003) | Solo se modifica la solicitud si la póliza está vigente (V, R o T) | estado | directa | alta | TS |
| [RN-AC-APR](DETALLE_REGLAS.md#rn-ac-apr) | La ampliación de canon exige que el último estudio esté aprobado con tipo 01 | precondicion | directa | alta | - |
| [RN-RAD](DETALLE_REGLAS.md#rn-rad) | Se rechaza la novedad si la radicación de la solicitud supera los 3 meses | precondicion | directa | alta | TS |
| [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) | La ampliación de canon no permite cambiar la póliza de la solicitud | validacion_campo | directa | alta | - |
| [RN-06](DETALLE_REGLAS.md#rn-06) | En ampliación de canon el canon nuevo es obligatorio y debe ser mayor a cero | validacion_campo | directa | alta | - |
| [RN-006](DETALLE_REGLAS.md#rn-006) | Un canon entre 1 y 20000 se asume digitado en miles y se multiplica por 1000 | validacion_campo | adaptada | alta | TS |
| [RN-008](DETALLE_REGLAS.md#rn-008) | Una cuota de administración entre 1 y 5000 se asume en miles y se multiplica por 1000 | validacion_campo | adaptada | alta | TS |
| [RN-009](DETALLE_REGLAS.md#rn-009) | Una cuota de administración negativa se restaura al valor original de la solicitud | validacion_campo | adaptada | alta | TS |
| [RN-20-AC](DETALLE_REGLAS.md#rn-20-ac) | Con incremento de canon y cuota superior al 20% la ampliación se aplaza y se cierra | calculo | directa | alta | - |
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | Al consultar la solicitud se inicializan estudio, descuento, canon y cuota de referencia | estado | adaptada | alta | TS |
| [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13) | El estudio solo se calcula para solicitudes y novedades que no estén excluidas | precondicion | directa | alta | TS |
| [RN-038](DETALLE_REGLAS.md#rn-038) | La base del estudio suma cuota y canon si la cuota es al menos 50% del canon | calculo | directa | alta | TS |
| [RN-39-TAR](DETALLE_REGLAS.md#rn-39-tar) | La tarifa de estudio depende del rango de la base y no existe entre 27 y 200.000 | calculo | directa | alta | TS |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | La tarifa del estudio depende del rango de la base en la sucursal y compañía | calculo | adaptada | alta | TS |
| [RN-39-IVA](DETALLE_REGLAS.md#rn-39-iva) | El IVA del estudio sale de la configuración de impuestos del concepto de estudio | calculo | directa | alta | TS |
| [RN-039](DETALLE_REGLAS.md#rn-039) | El estudio es porcentaje de la base más IVA o un valor fijo según el indicador | calculo | directa | alta | TS |
| [RN-40](DETALLE_REGLAS.md#rn-40) | El estudio de la novedad es la diferencia con el estudio ya acumulado, sin ajustes de hasta 10 | calculo | directa | media | TS |
| [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15) | Validado el canon se recalcula el valor del estudio y el total de la liquidación | calculo | directa | alta | TS |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | Al validar el canon se reasigna el analista de la unidad según el nuevo valor | calculo | directa | media | TS |
| [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) | Con el interruptor de cobro en S se descuenta todo el estudio y la liquidación queda en cero | calculo | directa | alta | TS |
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Al guardar, el estudio es el de la novedad y el descuento solo cuenta con concepto DES | estado | adaptada | alta | TS |
| [RN-041-VPM](DETALLE_REGLAS.md#rn-041-vpm) | Con menor valor pagado, la liquidación es el estudio de la novedad menos el descuento | calculo | directa | alta | TS |
| [RN-041-MPV](DETALLE_REGLAS.md#rn-041-mpv) | Con mayor valor pagado, la liquidación es el estudio de la novedad más el descuento | calculo | directa | alta | TS |
| [RN-041-OTRO](DETALLE_REGLAS.md#rn-041-otro) | En otros conceptos la liquidación es el estudio de la novedad y se calculan los impuestos | calculo | directa | alta | TS |
| [RN-41](DETALLE_REGLAS.md#rn-41) | Se rechaza la liquidación del estudio cuando el resultado es negativo | validacion_campo | directa | media | TS |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | El IVA se separa del valor total y los demás impuestos se calculan sobre la base | calculo | directa | media | TS |
| [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) | Se rechaza la novedad si la solicitud no tiene arrendatarios vigentes | precondicion | directa | alta | TS |
| [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23) | Al actualizar la solicitud se registran el usuario y la fecha de actualización | auditoria | directa | alta | TS |
| [RN-005](DETALLE_REGLAS.md#rn-005) | La solicitud toma el tipo de la novedad salvo ciertos tipos de solicitud o de novedad | persistencia | directa | alta | TS |
| [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24) | El valor de estudio de la solicitud aumenta con el valor de estudio de la novedad | persistencia | directa | alta | TS |
| [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25) | Con concepto DES el descuento de la solicitud aumenta con el descuento de la novedad | persistencia | directa | alta | TS |
| [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26) | Si el estudio neto de la novedad es positivo, la solicitud queda sin valor facturado | persistencia | directa | alta | TS |
| [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27) | El historial de novedades antepone el tipo de novedad o reemplaza los indicadores N y S | persistencia | directa | alta | TS |
| [RN-045](DETALLE_REGLAS.md#rn-045) | Sin saldo entre estudio, descuento y pago, la solicitud queda sin deuda y se pisa el historial | estado | directa | alta | TS |
| [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) | Si la solicitud no trae marca UAR, al actualizar se guarda como N | persistencia | directa | alta | TS |
| [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) | Con concepto DES y descuento mayor a 1 se registra el usuario que ejecuta la novedad | persistencia | directa | media | TS |
| [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) | Al guardar la solicitud se persisten canon, cuota de administración y póliza destino del traslado | persistencia | directa | media | TS |
| [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) | El resultado definitivo de cada arrendatario vigente reemplaza al anterior en un solo ciclo | persistencia | directa | alta | TS |
| [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) | Se registra un resultado provisional por cada arrendatario de la solicitud estudiada | persistencia | adaptada | alta | TS |
| [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) | Un arrendatario sin tipo aborta el resultado provisional y marca la generación como fallida | validacion_campo | adaptada | alta | TS |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | Un fallo al insertar el resultado provisional muestra error; si sale bien se informa el reestudio | integracion | adaptada | alta | TS |
| [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) | Una ampliación de canon exitosa actualiza valores, registra resultado definitivo 01 y cierra | persistencia | directa | alta | - |
| [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) | La solicitud se cierra marcando como definitivo el resultado de cada arrendatario | persistencia | directa | alta | TS |
| [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39) | Al confirmar con valor de liquidación positivo se calculan impuestos y se genera el recibo | calculo | directa | alta | TS |
| [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40) | Si no hay número de recibo se obtiene uno nuevo de la numeración de recibos de caja | calculo | directa | alta | TS |
| [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) | Un recibo sin detalle o con fallo de numeración es error interno y revierte la novedad | integracion | directa | media | TS |
| [RN-01](DETALLE_REGLAS.md#rn-01) | La conexión con Tronador se valida solo cuando hay cobro y, si cae, se revierte con código 2001 | integracion | directa | alta | TS |
| [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42) | El recibo de AC y TS es por estudio de solicitud con código de cobro 70 | calculo | directa | alta | TS |
| [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43) | No se crea recibo si el valor de la liquidación es menor a 1 | precondicion | directa | alta | TS |
| [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44) | El encabezado del recibo de caja se registra tramitado con la división política del inmueble | persistencia | directa | alta | TS |
| [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45) | La liquidación del recibo se crea en Tronador con una descripción de máximo 200 caracteres | integracion | directa | alta | TS |
| [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46) | El detalle del recibo registra el valor pagado con el código de cobro del estudio | persistencia | directa | alta | TS |
| [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47) | El valor base del recibo se calcula sin IVA y se reporta a tesorería como concepto | calculo | directa | alta | TS |
| [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48) | El IVA del recibo es la diferencia con el valor base y, si es cero, se muestra error | calculo | directa | alta | TS |
| [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49) | El recibo se relaciona en caja y la liquidación se cierra en Tronador | persistencia | directa | alta | TS |
| [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50) | Al terminar el recibo se informa la liquidación y se refresca si la póliza es mensual | auditoria | adaptada | alta | TS |
| [RN-044](DETALLE_REGLAS.md#rn-044) | Un mayor valor pagado sobre el parámetro de facturación genera nota crédito pendiente | persistencia | directa | alta | TS |
| [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51) | Con póliza de factura mensual se registran la facturación y su relación con el recibo | persistencia | directa | alta | TS |
| [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52) | Con liquidación en cero y póliza mensual se registran valores en cero para el cierre | persistencia | directa | alta | TS |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Con póliza mensual y traslado se confirma que el recibo tenga factura antes de guardar | estado | adaptada | media | TS |
| [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54) | Un recibo generado debe existir en caja o se sale con reversión total; si no, se anula | auditoria | adaptada | alta | TS |
| [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) | Se genera recibo y se numera la liquidación solo si la novedad se ejecuta con cobro | persistencia | directa | alta | TS |
| [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) | La ejecución exitosa se confirma con un solo COMMIT y los aplazamientos confirman antes | persistencia | directa | alta | TS |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | Al cerrar el guardado se confirma la solicitud salvo error y se bloquea la edición | estado | adaptada | media | TS |
| [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) | Los errores del guardado se muestran al usuario y el error de conexión revierte todo | estado | adaptada | media | TS |
| [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) | Ante un error interno no controlado se revierte todo y se responde con código 9999 | integracion | directa | alta | TS |
| [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) | El IVA del estudio y el del recibo deben mantenerse iguales en 19% | calculo | directa | media | TS |
| [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) | El interruptor de cobro define si la novedad se descuenta o se cobra con Tronador | estado | directa | alta | TS |
| [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) | Las actualizaciones del estudio disparan la auditoría, el saldo de deuda y la sincronización | auditoria | adaptada | alta | TS |
| [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) | Con el interruptor en N quedan sin definir el descuento y los rangos de monto VPM y MPV | validacion_campo | adaptada | baja | TS |
| [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) | Las tarifas y aprobaciones solo tienen datos parametrizados para la sucursal 2501 | validacion_campo | directa | media | TS |
| [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65) | La ampliación de canon fuerza el tipo de novedad AC y devuelve el resultado | integracion | directa | alta | TS |
| [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67) | La novedad para consumo REST se enruta por tipo y entrega el resultado en campos sueltos | integracion | directa | alta | TS |
| [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) | El resultado de la novedad trae liquidación solo cuando la novedad se ejecuta | integracion | directa | alta | TS |
| [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) | La categoría del resultado define el código HTTP y el enrutamiento del consumidor | integracion | directa | alta | TS |
| [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) | El resultado de la novedad se entrega como JSON con el bloque de liquidación | integracion | directa | alta | TS |
| [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) | La consulta de inmobiliaria de una póliza colectiva es de solo lectura y no propaga errores | integracion | directa | alta | TS |
| [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72) | La consulta de inmobiliaria exige un número de póliza positivo | validacion_campo | directa | alta | TS |
| [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73) | La consulta de inmobiliaria responde no encontrado si la póliza no existe | precondicion | directa | alta | TS |
| [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) | Solo las pólizas colectivas permiten consultar la inmobiliaria | validacion_campo | directa | alta | TS |
| [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) | La inmobiliaria es el nombre del tomador de la póliza colectiva | calculo | directa | alta | TS |
| [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) | La consulta de inmobiliaria devuelve éxito o error interno según falle o no | integracion | directa | alta | TS |
| [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) | La novedad depende de sistemas y objetos externos, y algunos fallos no la bloquean | integracion | directa | media | TS |

### TS (17)

| RN | Regla | Tipo | Modo | Conf. | También en |
|---|---|---|---|---|---|
| [RN-GRP](DETALLE_REGLAS.md#rn-grp) | El indicador de mismo grupo empresarial solo admite S o N en traslados | validacion_campo | directa | alta | - |
| [RN-INM](DETALLE_REGLAS.md#rn-inm) | Con póliza origen de inmobiliaria 483 se notifica a la inmobiliaria sin escribir en SAI | precondicion | directa | alta | - |
| [RN-BRK](DETALLE_REGLAS.md#rn-brk) | Con póliza origen de brokers 1993, 1994 o 1995 se notifica al broker sin escribir en SAI | precondicion | directa | alta | - |
| [RN-APR](DETALLE_REGLAS.md#rn-apr) | El traslado de TS exige un resultado vigente aprobado o aplazado solo por subcódigos permitidos | precondicion | directa | alta | - |
| [RN-TRA](DETALLE_REGLAS.md#rn-tra) | Una solicitud no admite más de dos traslados completados, sin contar los de póliza 999 | precondicion | directa | media | - |
| [RN-016](DETALLE_REGLAS.md#rn-016) | En un traslado la póliza destino debe existir y se cargan su tomador y estado | estado | directa | alta | - |
| [RN-017](DETALLE_REGLAS.md#rn-017) | En un traslado la póliza destino debe estar vigente o en estado T | estado | directa | alta | - |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | La dirección del inmueble en TS debe tener formato válido y una ciudad existente | validacion_campo | directa | media | - |
| [RN-20-TS](DETALLE_REGLAS.md#rn-20-ts) | En TS un incremento de canon y cuota mayor al 20% aplaza el traslado con 02-190 | calculo | directa | alta | - |
| [RN-LMI](DETALLE_REGLAS.md#rn-lmi) | En TS un límite de indemnización mayor a cero aplaza el traslado con 02-191 | calculo | directa | baja | - |
| [RN-20-LMI](DETALLE_REGLAS.md#rn-20-lmi) | En TS un incremento mayor al 20% con límite de indemnización aplaza con 02-190 y 02-191 | calculo | directa | alta | - |
| [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22) | En TS el rechazo prevalece sobre el aplazamiento y este sobre la ejecución del traslado | estado | directa | alta | - |
| [RN-TS-GRP](DETALLE_REGLAS.md#rn-ts-grp) | Un traslado TS del mismo grupo o desde póliza 999 conserva el resultado vigente del arrendatario | estado | directa | alta | - |
| [RN-TS-OK](DETALLE_REGLAS.md#rn-ts-ok) | Un traslado TS sin mismo grupo empresarial se ejecuta y queda con resultado definitivo 02-189 | estado | directa | alta | - |
| [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) | Una dirección válida del inmueble se estandariza y se guarda con su historial | persistencia | directa | media | - |
| [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) | En TS se conservan los subcódigos 02 permitidos del último resultado al aplazar o trasladar | persistencia | directa | alta | - |
| [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66) | El traslado fuerza el tipo de novedad TS y devuelve el resultado | integracion | directa | alta | - |


## 3. Reglas adaptadas (forma frente a API)

| RN | Regla | Cómo cambia en la API |
|---|---|---|
| [RN-006](DETALLE_REGLAS.md#rn-006) | Un canon entre 1 y 20000 se asume digitado en miles y se multiplica por 1000 | El canon se recibe como valor completo (no en miles); la API NO multiplica por 1000 |
| [RN-008](DETALLE_REGLAS.md#rn-008) | Una cuota de administración entre 1 y 5000 se asume en miles y se multiplica por 1000 | La cuota de administración se recibe completa (no en miles); la API NO multiplica por 1000 |
| [RN-009](DETALLE_REGLAS.md#rn-009) | Una cuota de administración negativa se restaura al valor original de la solicitud | Si CUOTA_ADMON es negativa se conserva la cuota vigente de la solicitud (sin error); el valor 0 se acepta como válido |
| [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12) | Al consultar la solicitud se inicializan estudio, descuento, canon y cuota de referencia | Antes de calcular, inicializar los valores de trabajo: concepto por defecto 'DES', estudio de la novedad = 0, descuento = 0… |
| [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14) | La tarifa del estudio depende del rango de la base en la sucursal y compañía | Consultar VLRES_ESTDIO_INVSA por sucursal, compañía y rango de la base |
| [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18) | Al guardar, el estudio es el de la novedad y el descuento solo cuenta con concepto DES | El descuento efectivo es VALOR_DESCUENTO solo si el concepto efectivo es 'DES'; en otro caso es 0 |
| [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33) | Se registra un resultado provisional por cada arrendatario de la solicitud estudiada | Por cada arrendatario vigente de la solicitud se registra primero el resultado provisional 'P' (reestudio)… |
| [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34) | Un arrendatario sin tipo aborta el resultado provisional y marca la generación como fallida | Si la solicitud no tiene arrendatarios vigentes, o alguno no tiene tipo de arrendatario, no se genera el resultado: rechazar con 1010 (CONFLICTO)… |
| [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) | Un fallo al insertar el resultado provisional muestra error; si sale bien se informa el reestudio | Si falla el insert del resultado o no afecta registros, ROLLBACK y devolver 9999 (INTERNO) con mensaje saneado, sin exponer SQLERRM |
| [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50) | Al terminar el recibo se informa la liquidación y se refresca si la póliza es mensual | Al terminar el recibo se devuelve el número en NUMERO_LIQUIDACION y NUMERO_RECIBO (mismo valor); el mensaje informativo de pantalla no aplica |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | Con póliza mensual y traslado se confirma que el recibo tenga factura antes de guardar | Cuando la póliza efectiva es de factura mensual y hay recibo, verificar que existan los registros en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS… |
| [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54) | Un recibo generado debe existir en caja o se sale con reversión total; si no, se anula | Tras generar el recibo, verificar que exista en RCBOS_CJA y que tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS… |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | Al cerrar el guardado se confirma la solicitud salvo error y se bloquea la edición | El cierre es un único COMMIT al final de la ejecución exitosa y ROLLBACK ante cualquier error; no hay COMMIT_FORM ni ACTIVAR_CONTROLES |
| [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) | Los errores del guardado se muestran al usuario y el error de conexión revierte todo | Cualquier excepción no controlada hace ROLLBACK y devuelve 9999 (INTERNO) con mensaje saneado; nunca se propaga ni se expone SQLERRM |
| [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) | Las actualizaciones del estudio disparan la auditoría, el saldo de deuda y la sincronización | El paquete NO inserta en AUDTRIAS_SLCTDES, no recalcula SES_DEUDA por su cuenta ni sincroniza a Análisis Web… |
| [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) | Con el interruptor en N quedan sin definir el descuento y los rangos de monto VPM y MPV | Solo aplica con el interruptor en 'N' (hoy no aplica) |

## 4. Reglas descartadas (30)

| Id | Regla | Motivo |
|---|---|---|
| [R-001](DETALLE_REGLAS.md#r-001) | Sin conexión con Tronador se cierra la forma y se revierte todo | reemplazada por Q-050 (la conexión con Tronador se valida solo cuando hay cobro, código 2001) |
| [R-002](DETALLE_REGLAS.md#r-002) | El punto de atención es obligatorio para liquidar y registrar el resultado provisional | reemplazada por Q-002 (punto de atención con default '01'; 1002 solo como salvaguarda) |
| [R-004](DETALLE_REGLAS.md#r-004) | Aceleración y terminación de solicitud siguen el flujo completo de guardado, no el de auditoría | enrutamiento de ramas de KEY-COMMIT; la API ya enruta solo AC/TS (Q-009) |
| [R-005](DETALLE_REGLAS.md#r-005) | El tipo de solicitud de aceleración y terminación lo asigna la actualización previa, no el guardado | describe ramas de otras novedades (RI, AV, AD, RC, RE) en las que AC/TS no entran; sin efecto de negocio |
| [R-006](DETALLE_REGLAS.md#r-006) | Aceleración y terminación marcan la bandera que habilita generar el resultado provisional | bandera GLOBAL.TERMINA_BIEN de pantalla; en la API el flujo de éxito/error lo da el código de resultado |
| [R-010](DETALLE_REGLAS.md#r-010) | Un canon menor a 1 se restaura al valor original de la solicitud | reemplazada por Q-017 (en AC el canon <= 0 se rechaza con 1005; ya no se restaura el valor anterior) |
| [R-015](DETALLE_REGLAS.md#r-015) | Validada la cuota de administración se recalcula el estudio y el total, sin reasignar analista | duplicada de R-012 (el recálculo del estudio y total se ejecuta una sola vez en la API) |
| [R-019](DETALLE_REGLAS.md#r-019) | La tasa de IVA se toma de la cadena de impuestos y su ausencia detiene el cálculo | duplicada de Q-020 (el IVA del estudio se lee de IMPSTOS, no de la cadena P_IMPUESTOS; sin IVA => 9999 RN-39) |
| [R-021](DETALLE_REGLAS.md#r-021) | Si el estudio sube, la diferencia de 1 a 10 se ignora y el resto resta descuento según concepto | duplicada de Q-024 (el requerimiento define el estudio de la novedad como diferencia contra lo acumulado y el… |
| [R-022](DETALLE_REGLAS.md#r-022) | Sin nuevo estudio por tarifa, el valor del estudio es la diferencia o cero si es menor | duplicada de Q-024 (misma diferencia estudio total - acumulado, con 1..10 => 0 y nunca negativo) |
| [R-025](DETALLE_REGLAS.md#r-025) | Con concepto de descuento, la liquidación es el estudio de la novedad menos el descuento | reemplazada por Q-025 (liquidación negativa se rechaza con 1009) |
| [R-028](DETALLE_REGLAS.md#r-028) | Un descuento mayor a 1 que no supera el estudio de la novedad se autoriza automáticamente | reemplazada por Q-026 (con el interruptor en 'S' concepto DES y descuento = estudio de la novedad) |
| [R-029](DETALLE_REGLAS.md#r-029) | En novedades distintas de GL, un descuento nulo o no positivo se corrige a cero | duplicada de Q-007 (descuento nulo o <= 0 se normaliza a 0) |
| [R-030](DETALLE_REGLAS.md#r-030) | Cambiar el concepto de la novedad solo recalcula el total sin validar el descuento | evento de pantalla al cambiar el concepto; en la API el concepto lo fija Q-026 o lo envía el consumidor |
| [R-033](DETALLE_REGLAS.md#r-033) | Al guardar un traslado se valida el estado de la póliza destino y no el de la original | efecto colateral de la variable :ESTADO de pantalla; conflicto: la forma evalúa R-003 con la póliza destino… |
| [R-034](DETALLE_REGLAS.md#r-034) | La lista de pólizas solo se abre para novedades de traslado de póliza | botón y LOV de pantalla |
| [R-035](DETALLE_REGLAS.md#r-035) | Según la novedad AC o TS se habilitan canon, cuota de administración, descuento y póliza | habilitar o deshabilitar campos de pantalla; en la API los campos aplicables están en la tabla de parámetros |
| [R-037](DETALLE_REGLAS.md#r-037) | Si la póliza global es cero se toma la póliza actual de la solicitud | variable GLOBAL de pantalla |
| [R-047](DETALLE_REGLAS.md#r-047) | Resultado provisional tras guardar si la novedad no es GP, MV, IC o GL y no hay resultado previo | reemplazada por Q-048… |
| [R-052](DETALLE_REGLAS.md#r-052) | Las solicitudes de inducción no generan recibo ni liquidación | reemplazada por Q-051 (condiciones para generar recibo, incluida la exclusión de tipo IN) |
| [R-069](DETALLE_REGLAS.md#r-069) | El descuento sobre el valor del estudio no se valida en ampliación ni traslado | campo deshabilitado de pantalla; el estudio de la novedad lo calcula el paquete |
| [R-070](DETALLE_REGLAS.md#r-070) | Las validaciones antiguas de descuento y correo del arrendatario en el guardado ya no aplican | no vigente: código comentado y reemplazado por el proyecto de facturación electrónica |
| [Q-013](DETALLE_REGLAS.md#q-013) | La póliza de origen debe existir y estar vigente para aceptar la novedad | duplicada de R-003 (el código de resultado 1003 se aplica al implementar R-003) |
| [Q-019](DETALLE_REGLAS.md#q-019) | Se rechaza la novedad si no hay tarifa de estudio para la base calculada | duplicada de R-018 (R-018 adaptada ya rechaza con 1011 cuando no hay tarifa) |
| [Q-021](DETALLE_REGLAS.md#q-021) | El estudio total suma porcentaje con IVA o toma el valor fijo según el indicador | duplicada de R-020 (misma fórmula; tasa de IVA como fracción 0,19 en NUMBER(5,2)) |
| [Q-023](DETALLE_REGLAS.md#q-023) | Las solicitudes de tipo IN, IP, PR y AJ no generan costo de estudio | duplicada de R-016 |
| [Q-035](DETALLE_REGLAS.md#q-035) | La póliza destino debe indicarse y existir | duplicada de R-031 (el código 1007 se aplica al implementar R-031) |
| [Q-036](DETALLE_REGLAS.md#q-036) | La póliza destino debe estar vigente, en estado V o T | duplicada de R-032 (el código 1008 se aplica al implementar R-032) |
| [Q-053](DETALLE_REGLAS.md#q-053) | Con facturación mensual en la póliza se registra la factura y su relación con el recibo | duplicada de R-063 (y R-065 para el caso con liquidación en cero) |
| [Q-071](DETALLE_REGLAS.md#q-071) | La novedad exitosa acumula estudio y descuento en el estudio de la solicitud | duplicada de R-046 (y de R-038, R-041, R-042, R-043, R-045 que detallan las columnas persistidas) |

## 5. Reglas por revisar (confianza media o baja, o no vigentes)

| RN | Confianza | Vigente | Regla |
|---|---|---|---|
| [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) | media | Sí | Solicitud, usuario, canon y póliza destino son obligatorios según la novedad |
| [RN-TRA](DETALLE_REGLAS.md#rn-tra) | media | Sí | Una solicitud no admite más de dos traslados completados, sin contar los de póliza 999 |
| [RN-40](DETALLE_REGLAS.md#rn-40) | media | Sí | El estudio de la novedad es la diferencia con el estudio ya acumulado, sin ajustes de hasta 10 |
| [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) | media | Sí | Al validar el canon se reasigna el analista de la unidad según el nuevo valor |
| [RN-41](DETALLE_REGLAS.md#rn-41) | media | Sí | Se rechaza la liquidación del estudio cuando el resultado es negativo |
| [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) | media | Sí | El IVA se separa del valor total y los demás impuestos se calculan sobre la base |
| [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) | media | Sí | La dirección del inmueble en TS debe tener formato válido y una ciudad existente |
| [RN-LMI](DETALLE_REGLAS.md#rn-lmi) | baja | Sí | En TS un límite de indemnización mayor a cero aplaza el traslado con 02-191 |
| [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) | media | Sí | Con concepto DES y descuento mayor a 1 se registra el usuario que ejecuta la novedad |
| [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) | media | Sí | Al guardar la solicitud se persisten canon, cuota de administración y póliza destino del traslado |
| [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) | media | Sí | Una dirección válida del inmueble se estandariza y se guarda con su historial |
| [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) | media | Sí | Un recibo sin detalle o con fallo de numeración es error interno y revierte la novedad |
| [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) | media | Sí | Con póliza mensual y traslado se confirma que el recibo tenga factura antes de guardar |
| [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57) | media | Sí | Al cerrar el guardado se confirma la solicitud salvo error y se bloquea la edición |
| [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) | media | Sí | Los errores del guardado se muestran al usuario y el error de conexión revierte todo |
| [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) | media | Sí | El IVA del estudio y el del recibo deben mantenerse iguales en 19% |
| [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) | baja | Sí | Con el interruptor en N quedan sin definir el descuento y los rangos de monto VPM y MPV |
| [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) | media | Sí | Las tarifas y aprobaciones solo tienen datos parametrizados para la sucursal 2501 |
| [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) | media | Sí | La novedad depende de sistemas y objetos externos, y algunos fallos no la bloquean |

## 6. Reglas por tabla

| Tabla | Reglas | RN |
|---|---|---|
| `ANLSTAS` | 1 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `ARRNDTRIOS` | 2 | [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) |
| `AUDTRIAS_SLCTDES` | 3 | [RN-TRA](DETALLE_REGLAS.md#rn-tra), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) |
| `CDGOS_RSLTDS` | 2 | [RN-APR](DETALLE_REGLAS.md#rn-apr), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) |
| `CG_REF_CODES` | 4 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74) |
| `CNCPTOS_DTLLE_RCBOS` | 4 | [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `CNCPTOS_IMPSTOS` | 2 | [RN-39-IVA](DETALLE_REGLAS.md#rn-39-iva), [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) |
| `CNCPTOS_RCDOS` | 3 | [RN-39-IVA](DETALLE_REGLAS.md#rn-39-iva), [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47) |
| `CNVRSION_TRNDOR` | 1 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) |
| `DIRECCIONES` | 4 | [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) |
| `DIVISION_POLITICAS` | 2 | [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `DTLLES_RCBOS_CJA` | 3 | [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `FCTRCION_SLCTDES` | 3 | [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) |
| `IMPSTOS` | 3 | [RN-39-IVA](DETALLE_REGLAS.md#rn-39-iva), [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) |
| `NOTAS_CREDITO_CREAR` | 2 | [RN-044](DETALLE_REGLAS.md#rn-044), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `PLZAS` | 10 | [RN-003](DETALLE_REGLAS.md#rn-003), [RN-016](DETALLE_REGLAS.md#rn-016), [RN-017](DETALLE_REGLAS.md#rn-017), [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53), [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) |
| `PRMTROS` | 2 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04), [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) |
| `PRMTRS_FCTRCN` | 2 | [RN-044](DETALLE_REGLAS.md#rn-044), [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `RCBOS_CJA` | 5 | [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39), [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `RCBOS_CJA_NRCION` | 1 | [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40) |
| `RELACION_FACTURAS_RCBOS` | 3 | [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53) |
| `RLCION_RCBOS_CJA` | 2 | [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49), [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `RSGOS_VGNTES` | 1 | [RN-ASG](DETALLE_REGLAS.md#rn-asg) |
| `RSLTDOS_ARRNDTRIOS` | 9 | [RN-20-AC](DETALLE_REGLAS.md#rn-20-ac), [RN-TS-GRP](DETALLE_REGLAS.md#rn-ts-grp), [RN-TS-OK](DETALLE_REGLAS.md#rn-ts-ok), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33), [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) |
| `RSLTDO_ESTDIO` | 12 | [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10), [RN-AC-APR](DETALLE_REGLAS.md#rn-ac-apr), [RN-APR](DETALLE_REGLAS.md#rn-apr), [RN-20-AC](DETALLE_REGLAS.md#rn-20-ac), [RN-20-TS](DETALLE_REGLAS.md#rn-20-ts), [RN-LMI](DETALLE_REGLAS.md#rn-lmi), [RN-20-LMI](DETALLE_REGLAS.md#rn-20-lmi), [RN-TS-GRP](DETALLE_REGLAS.md#rn-ts-grp), [RN-TS-OK](DETALLE_REGLAS.md#rn-ts-ok), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) |
| `SEQ_NC_IND` | 1 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `SLCTDES_ESTDIOS` | 25 | [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05), [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09), [RN-RAD](DETALLE_REGLAS.md#rn-rad), [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11), [RN-006](DETALLE_REGLAS.md#rn-006), [RN-008](DETALLE_REGLAS.md#rn-008), [RN-009](DETALLE_REGLAS.md#rn-009), [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-40](DETALLE_REGLAS.md#rn-40), [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16), [RN-TS-OK](DETALLE_REGLAS.md#rn-ts-ok), [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27), [RN-045](DETALLE_REGLAS.md#rn-045), [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28), [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29), [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30), [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32), [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36), [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57), [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) |
| `UNDDES` | 1 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `VALIDA_CONTRON` | 1 | [RN-01](DETALLE_REGLAS.md#rn-01) |
| `VLRES_ESTDIO_INVSA` | 4 | [RN-39-TAR](DETALLE_REGLAS.md#rn-39-tar), [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14), [RN-039](DETALLE_REGLAS.md#rn-039), [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) |
| `V_JURIDICOS` | 3 | [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75), [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) |

## 7. Reglas por unidad de código de la forma

| Origen | Reglas | RN |
|---|---|---|
| `ABR_INSERTA_RCBO` | 11 | [RN-NEW-42](DETALLE_REGLAS.md#rn-new-42), [RN-NEW-43](DETALLE_REGLAS.md#rn-new-43), [RN-NEW-44](DETALLE_REGLAS.md#rn-new-44), [RN-NEW-45](DETALLE_REGLAS.md#rn-new-45), [RN-NEW-46](DETALLE_REGLAS.md#rn-new-46), [RN-NEW-47](DETALLE_REGLAS.md#rn-new-47), [RN-NEW-48](DETALLE_REGLAS.md#rn-new-48), [RN-NEW-49](DETALLE_REGLAS.md#rn-new-49), [RN-NEW-50](DETALLE_REGLAS.md#rn-new-50), [RN-044](DETALLE_REGLAS.md#rn-044), [RN-NEW-51](DETALLE_REGLAS.md#rn-new-51) |
| `CALCULAR_ESTUDIOS` | 4 | [RN-NEW-13](DETALLE_REGLAS.md#rn-new-13), [RN-038](DETALLE_REGLAS.md#rn-038), [RN-NEW-14](DETALLE_REGLAS.md#rn-new-14), [RN-039](DETALLE_REGLAS.md#rn-039) |
| `Commit implicito del bloque SES` | 1 | [RN-NEW-30](DETALLE_REGLAS.md#rn-new-30) |
| `DAR_RESULTADO_PROVISIONAL` | 3 | [RN-NEW-33](DETALLE_REGLAS.md#rn-new-33), [RN-NEW-34](DETALLE_REGLAS.md#rn-new-34), [RN-NEW-35](DETALLE_REGLAS.md#rn-new-35) |
| `IMPUESTOS.CalcPgoSol` | 1 | [RN-NEW-19](DETALLE_REGLAS.md#rn-new-19) |
| `KEY-COMMIT` | 8 | [RN-003](DETALLE_REGLAS.md#rn-003), [RN-NEW-18](DETALLE_REGLAS.md#rn-new-18), [RN-NEW-39](DETALLE_REGLAS.md#rn-new-39), [RN-NEW-52](DETALLE_REGLAS.md#rn-new-52), [RN-NEW-53](DETALLE_REGLAS.md#rn-new-53), [RN-NEW-54](DETALLE_REGLAS.md#rn-new-54), [RN-NEW-57](DETALLE_REGLAS.md#rn-new-57), [RN-NEW-58](DETALLE_REGLAS.md#rn-new-58) |
| `POST-QUERY (SES)` | 2 | [RN-NEW-12](DETALLE_REGLAS.md#rn-new-12), [RN-NEW-40](DETALLE_REGLAS.md#rn-new-40) |
| `PRE-UPDATE (SES)` | 8 | [RN-NEW-23](DETALLE_REGLAS.md#rn-new-23), [RN-005](DETALLE_REGLAS.md#rn-005), [RN-NEW-24](DETALLE_REGLAS.md#rn-new-24), [RN-NEW-25](DETALLE_REGLAS.md#rn-new-25), [RN-NEW-26](DETALLE_REGLAS.md#rn-new-26), [RN-NEW-27](DETALLE_REGLAS.md#rn-new-27), [RN-045](DETALLE_REGLAS.md#rn-045), [RN-NEW-28](DETALLE_REGLAS.md#rn-new-28) |
| `REQ 1 / 5.3.1 escenario 12` | 1 | [RN-NEW-59](DETALLE_REGLAS.md#rn-new-59) |
| `REQ 1 / 8.4 / 10.5` | 1 | [RN-NEW-62](DETALLE_REGLAS.md#rn-new-62) |
| `REQ 1 / 9.1` | 1 | [RN-NEW-56](DETALLE_REGLAS.md#rn-new-56) |
| `REQ 10.2` | 1 | [RN-39-TAR](DETALLE_REGLAS.md#rn-39-tar) |
| `REQ 10.3` | 1 | [RN-40](DETALLE_REGLAS.md#rn-40) |
| `REQ 10.4 / 9.2` | 1 | [RN-NEW-17](DETALLE_REGLAS.md#rn-new-17) |
| `REQ 10.5` | 1 | [RN-NEW-29](DETALLE_REGLAS.md#rn-new-29) |
| `REQ 10.6 / 13.3` | 1 | [RN-NEW-55](DETALLE_REGLAS.md#rn-new-55) |
| `REQ 11` | 4 | [RN-NEW-72](DETALLE_REGLAS.md#rn-new-72), [RN-NEW-73](DETALLE_REGLAS.md#rn-new-73), [RN-NEW-74](DETALLE_REGLAS.md#rn-new-74), [RN-NEW-75](DETALLE_REGLAS.md#rn-new-75) |
| `REQ 12` | 1 | [RN-NEW-70](DETALLE_REGLAS.md#rn-new-70) |
| `REQ 13.2` | 1 | [RN-NEW-63](DETALLE_REGLAS.md#rn-new-63) |
| `REQ 13.4 / 13.5` | 1 | [RN-NEW-60](DETALLE_REGLAS.md#rn-new-60) |
| `REQ 2` | 4 | [RN-NEW-65](DETALLE_REGLAS.md#rn-new-65), [RN-NEW-66](DETALLE_REGLAS.md#rn-new-66), [RN-NEW-67](DETALLE_REGLAS.md#rn-new-67), [RN-NEW-68](DETALLE_REGLAS.md#rn-new-68) |
| `REQ 2 / 11` | 1 | [RN-NEW-71](DETALLE_REGLAS.md#rn-new-71) |
| `REQ 3.1 / 3.1.1 C` | 1 | [RN-NEW-06](DETALLE_REGLAS.md#rn-new-06) |
| `REQ 3.1 / 3.3.2` | 1 | [RN-NEW-31](DETALLE_REGLAS.md#rn-new-31) |
| `REQ 3.1.1 / 3.3` | 1 | [RN-NEW-07](DETALLE_REGLAS.md#rn-new-07) |
| `REQ 3.1.1 / 5.1` | 1 | [RN-02](DETALLE_REGLAS.md#rn-02) |
| `REQ 3.1.1 A` | 1 | [RN-NEW-02](DETALLE_REGLAS.md#rn-new-02) |
| `REQ 3.1.1 B` | 1 | [RN-NEW-04](DETALLE_REGLAS.md#rn-new-04) |
| `REQ 3.1.1 B / 5.1` | 1 | [RN-NEW-03](DETALLE_REGLAS.md#rn-new-03) |
| `REQ 3.1.1 C` | 1 | [RN-NEW-05](DETALLE_REGLAS.md#rn-new-05) |
| `REQ 3.1.2` | 1 | [RN-GRP](DETALLE_REGLAS.md#rn-grp) |
| `REQ 3.3.1 / 4.2 / 9.7` | 1 | [RN-NEW-36](DETALLE_REGLAS.md#rn-new-36) |
| `REQ 3.3.2 / 4.3 / 4.5.4` | 1 | [RN-TS-OK](DETALLE_REGLAS.md#rn-ts-ok) |
| `REQ 4.1 / 5.1` | 1 | [RN-NEW-09](DETALLE_REGLAS.md#rn-new-09) |
| `REQ 4.1 / 5.3.3` | 1 | [RN-NEW-01](DETALLE_REGLAS.md#rn-new-01) |
| `REQ 4.2 (10b) / 10.2` | 1 | [RN-39-IVA](DETALLE_REGLAS.md#rn-39-iva) |
| `REQ 4.2 (11) / 13.2` | 1 | [RN-41](DETALLE_REGLAS.md#rn-41) |
| `REQ 4.2 (6)` | 1 | [RN-AC-APR](DETALLE_REGLAS.md#rn-ac-apr) |
| `REQ 4.2 (6-bis) / 4.3 (7)` | 1 | [RN-RAD](DETALLE_REGLAS.md#rn-rad) |
| `REQ 4.2 (7)` | 1 | [RN-NEW-11](DETALLE_REGLAS.md#rn-new-11) |
| `REQ 4.2 (8) / 5.1` | 1 | [RN-06](DETALLE_REGLAS.md#rn-06) |
| `REQ 4.2 (9) / 5.1` | 1 | [RN-20-AC](DETALLE_REGLAS.md#rn-20-ac) |
| `REQ 4.2 / 4.3` | 1 | [RN-NEW-10](DETALLE_REGLAS.md#rn-new-10) |
| `REQ 4.2 / 4.3 / 6` | 1 | [RN-ASG](DETALLE_REGLAS.md#rn-asg) |
| `REQ 4.3 (11, 14) / 4.5.4` | 1 | [RN-20-TS](DETALLE_REGLAS.md#rn-20-ts) |
| `REQ 4.3 (13) / 8.2` | 1 | [RN-NEW-21](DETALLE_REGLAS.md#rn-new-21) |
| `REQ 4.3 (14b)` | 1 | [RN-LMI](DETALLE_REGLAS.md#rn-lmi) |
| `REQ 4.3 (14c)` | 1 | [RN-20-LMI](DETALLE_REGLAS.md#rn-20-lmi) |
| `REQ 4.3 (3) / 12` | 2 | [RN-INM](DETALLE_REGLAS.md#rn-inm), [RN-BRK](DETALLE_REGLAS.md#rn-brk) |
| `REQ 4.3 (6) / 4.4` | 1 | [RN-APR](DETALLE_REGLAS.md#rn-apr) |
| `REQ 4.3 (8)` | 1 | [RN-TRA](DETALLE_REGLAS.md#rn-tra) |
| `REQ 4.5.1` | 1 | [RN-NEW-37](DETALLE_REGLAS.md#rn-new-37) |
| `REQ 4.5.2 / 5.2` | 1 | [RN-TS-GRP](DETALLE_REGLAS.md#rn-ts-grp) |
| `REQ 4.5.3` | 1 | [RN-NEW-22](DETALLE_REGLAS.md#rn-new-22) |
| `REQ 5.1 / 13.3` | 1 | [RN-NEW-41](DETALLE_REGLAS.md#rn-new-41) |
| `REQ 5.2 / 7.3` | 1 | [RN-NEW-32](DETALLE_REGLAS.md#rn-new-32) |
| `REQ 5.3.1 escenario 2` | 1 | [RN-NEW-08](DETALLE_REGLAS.md#rn-new-08) |
| `REQ 5.3.1 escenario 9` | 1 | [RN-NEW-20](DETALLE_REGLAS.md#rn-new-20) |
| `REQ 8.1 / 5.1` | 1 | [RN-01](DETALLE_REGLAS.md#rn-01) |
| `REQ 8.2 / 11` | 1 | [RN-NEW-76](DETALLE_REGLAS.md#rn-new-76) |
| `REQ 8.2 / 8.3` | 1 | [RN-NEW-77](DETALLE_REGLAS.md#rn-new-77) |
| `REQ 9.2 / 13.1` | 1 | [RN-NEW-61](DETALLE_REGLAS.md#rn-new-61) |
| `REQ 9.3 / 5.2` | 1 | [RN-NEW-38](DETALLE_REGLAS.md#rn-new-38) |
| `REQ 9.4 / 12` | 1 | [RN-NEW-69](DETALLE_REGLAS.md#rn-new-69) |
| `REQ 9.6 / 9.7` | 1 | [RN-NEW-64](DETALLE_REGLAS.md#rn-new-64) |
| `SUMATOTAL` | 3 | [RN-041-VPM](DETALLE_REGLAS.md#rn-041-vpm), [RN-041-MPV](DETALLE_REGLAS.md#rn-041-mpv), [RN-041-OTRO](DETALLE_REGLAS.md#rn-041-otro) |
| `WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO)` | 3 | [RN-006](DETALLE_REGLAS.md#rn-006), [RN-NEW-15](DETALLE_REGLAS.md#rn-new-15), [RN-NEW-16](DETALLE_REGLAS.md#rn-new-16) |
| `WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION)` | 2 | [RN-008](DETALLE_REGLAS.md#rn-008), [RN-009](DETALLE_REGLAS.md#rn-009) |
| `WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA)` | 2 | [RN-016](DETALLE_REGLAS.md#rn-016), [RN-017](DETALLE_REGLAS.md#rn-017) |

## 8. Decisiones del aprobador

- DA-01 (reemplaza D-07): origen del IVA y uso de IMPUESTOS
- DA-02 (reemplaza D-20): datos de ambiente se derivan, no se piden al llamador
- DA-03: trazabilidad
- DA-04: numeración del recibo y SQL dinámico
- DA-05: sin procedimientos fuera del diseño
- DA-06: oficina y ciudad (PRMTROS)
- DA-07: secuencia de numeración del recibo (CG_REF_CODES, dominio SECUENCIA)
- DA-08: concepto de tesorería (CG_REF_CODES, dominio CONCEP_TESORERIA)
- DA-09: clase y ramo de la póliza (PLZAS)
- DA-10: consulta exacta del IVA del estudio (corrige y reemplaza el detalle de DA-01)
- DA-11: sucursal por defecto
- DA-12: IVA del recibo
- DA-13: el requerimiento prevalece
- DA-14: API pública (requerimiento, secciones 2 y 11)
- DA-15: fuente del límite de indemnización (LMI)
- DA-16: conteo de traslados completados
- DA-17: catálogo de resultados y subcódigos
