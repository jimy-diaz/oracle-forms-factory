# 4. El siniestro y los cuatro procedimientos

## Qué es un siniestro, en este negocio

Un **siniestro** es el evento en que **el inquilino deja de pagar**. Es el momento en que el seguro "se activa": la aseguradora empieza a pagar al propietario o a la inmobiliaria lo que el inquilino no pagó. En el sistema se guarda como un **aviso de siniestro** (tabla `AVSOS_SNSTROS`) que cuelga de una **deuda vigente de arrendamiento** (tabla `DDAS_VGNTES_ARRNDMNTOS`).

## Qué dispara el flujo

El flujo **no es automático**. SAI no mira cuentas bancarias ni sabe si el inquilino pagó, porque el arriendo va del inquilino al propietario sin pasar por la compañía. Todo empieza con **una persona que avisa**:

| Tipo de póliza | Quién avisa | Por dónde |
|---|---|---|
| Colectiva | La inmobiliaria | Portal SIOS o con un operador en SAI |
| Individual | El propietario | SAI |
| Copropiedades | El administrador del conjunto | Reporte mensual de morosidad |

Un operador de El Libertador abre en SAI la forma **`IRGSTROSNSTROS`** ("Registro de siniestros", título de ventana `IND_RGSTRO_SNSTRO`, creada en 1998 con Oracle Forms 4.5) y digita la solicitud, las fechas y los conceptos. Cuando guarda (`KEY-COMMIT`), la forma valida, graba y llama a otros sistemas. Los cuatro procedimientos de `PKG_RGSTRO_SNSTROS` reproducen ese comportamiento para que otros sistemas (por ejemplo una API) lo usen sin pasar por la pantalla.

## Los datos clave de un aviso

| Dato | Significado |
|---|---|
| **Número de solicitud** | El arrendamiento afectado. Es la llave de todo |
| **Fecha de mora** | Desde cuándo el inquilino debe |
| **Fecha de aviso** | Cuándo se reportó el siniestro |
| **Ramo** | Siempre 12 (arrendamiento) |
| **Causa** | Por qué ocurrió. Si no se informa, es 01 |
| **Amparo** | Qué cobertura se afecta. Por defecto el básico, 01 |
| **Conceptos** | Las partidas de dinero: canon, cuota de administración, etc. |
| **Usuario** | Quién registra (se guarda para auditoría) |

## Visión general del flujo

```mermaid
flowchart TD
    A[El inquilino deja de pagar] --> B[La inmobiliaria o el propietario avisa]
    B --> C[Un operador abre la forma IRGSTROSNSTROS]
    C --> D[1 PRC_CONSULTAR_SOLICITUD<br/>solo lee y valida]
    D --> E{¿Se puede<br/>registrar?}
    E -- No --> F[Mensaje: código de rechazo<br/>por ejemplo 1004, 1012, 1102]
    E -- Sí --> G[2 PRC_REGISTRAR_SINIESTRO<br/>crea aviso, amparo, valores y deuda]
    G --> H[Liquidación de los meses adeudados<br/>PKG_LQDCN_SNSTROS]
    G --> I[Reserva si la póliza es tipo C]
    G --> J[Objeción por cobertura si aplica]
    G -. error de digitación .-> K[3 PRC_BORRAR_CONCEPTO<br/>quita una partida]
    G -. siniestro inválido .-> L[4 PRC_ANULAR_SINIESTRO<br/>anula aviso y deuda]
    H --> M[Cierre mensual: indemnización]
```

## 1. `PRC_CONSULTAR_SOLICITUD` (solo lectura)

**Para qué sirve:** antes de registrar, el operador pone el número de solicitud y el sistema le dice si se puede registrar un siniestro y le muestra todo lo que necesita ver. **No escribe nada.**

**Qué valida (ejemplos):**

| Qué se revisa | Código si falla |
|---|---|
| Que la solicitud exista y haya sido estudiada | 1003 |
| Que la póliza sea de la sucursal del usuario | 1004 |
| Que la póliza no sea provisoria ni esté anulada | 1008, 1009 |
| En pólizas individuales, que estén vigentes y con primas pagadas (se consulta Simón) | 1005, 1006 |
| Que la fecha de aviso no esté en el futuro | 1010 |
| Que la mora no tenga más de 180 días ni sea posterior al aviso | 1012, 1013 |
| Que no exista ya un siniestro con esa solicitud y esa mora | 1102 |
| Que no exista un siniestro con mora más reciente | 1103 |

**Qué devuelve:** el titular y los datos de la póliza, las fechas de cobro y de pago, los periodos, el riesgo vigente (origen `V`) o de recibos (origen `R`), los conceptos sugeridos (origen `S`) y los ya existentes (`E`), los avisos previos y los arrendatarios.

**Advertencias (códigos 5xxx):** no bloquean, avisan. Ejemplos: 5001 la solicitud está retirada, 5002 hubo cambios de arrendatarios, 5003 el contrato ya fue revisado, 5012 la solicitud está estudiada pero no está en el seguro, 5018 el usuario no tiene permiso para desocupar.

## 2. `PRC_REGISTRAR_SINIESTRO`

**Para qué sirve:** crea o modifica el aviso de siniestro, o suma un amparo adicional, todo en **una sola transacción**. Valida todo antes de escribir, hace un solo `COMMIT` al final y `ROLLBACK` si algo falla (si el llamador pide confirmar).

**Qué hace, en orden:**

1. Valida la entrada y la cabecera (solicitud, póliza, causa, valores, dirección del inmueble).
2. Valida las fechas (aviso, mora, ingreso al seguro, fecha de pago).
3. Carga los conceptos: automáticos desde el riesgo vigente si es el amparo básico sin conceptos informados, o los que el operador digitó.
4. Valida los conceptos y las reglas de periodos.
5. Escribe el aviso, el amparo, los valores y la deuda, y asocia los arrendatarios.
6. Llama al paquete de liquidación para calcular los pagos de los meses adeudados.
7. Si la póliza es tipo `C`, ingresa la reserva; si corresponde, objeta por cobertura.

**Rechazos frecuentes:** 1001 falta un dato obligatorio, 1031 valores en cero, 1032 la causa no existe para el ramo, 1102 ya existe ese siniestro, 1019 amparo 02 o 03, 1021 un amparo adicional exige inmueble desocupado, 1111 registro duplicado.

**Conceptos digitados (`p_conceptos`, actualizado el 2026-12-03 con DA-33 a DA-35):**

- El valor avisado y el constituido que se digitan son **mensuales**. El paquete guarda el total como valor mensual × periodos, igual que la forma (`DRV_VLOR_AVSDO × VSN_PRDOS`).
- Si no se informa el amparo, se usa el básico (01) y se valida contra el producto.
- Un canon (01) o una cuota (02) digitados **sin periodos** (sin fecha desde) se registran **sin liquidación**, como en la forma. La liquidación solo se genera cuando el concepto trae un periodo con fecha desde y valor.
- Es la rama de las solicitudes estudiadas que nunca estuvieron aseguradas: no hay riesgo del cual cargar conceptos, así que se digitan y se exige la dirección del inmueble.

## 3. `PRC_BORRAR_CONCEPTO`

**Para qué sirve:** quita una partida (un concepto) de un siniestro ya registrado, por ejemplo cuando se digitó mal. **Un siniestro no puede quedar sin conceptos.**

**Qué hace, en orden:**

1. Valida que lleguen todos los datos: usuario, solicitud, mora, siniestro, ramo, amparo y concepto (1001).
2. Busca el siniestro; si no existe, rechaza (1201).
3. No deja borrar si el siniestro está **objetado** (1108) o si el concepto ya está en un **recibo de caja o liquidación** (1109).
4. No deja borrar el último concepto (1036).
5. Borra la deuda del concepto y ajusta los totales (1306 si falla).
6. Borra la fila del concepto.
7. Llama a liquidación para limpiar los aumentos y las liquidaciones de ese concepto (1305 si falla).

## 4. `PRC_ANULAR_SINIESTRO`

**Para qué sirve:** invalida un siniestro registrado. Marca el aviso como anulado y anula la deuda, la cobranza y las liquidaciones asociadas.

**Cuándo NO se puede anular:**

| Situación | Código |
|---|---|
| El inquilino ya hizo abonos | 1105 |
| Ya se pagó a la inmobiliaria | 1106 |
| El siniestro ya tiene pagos efectuados | 1107 |
| El siniestro no existe | 1201 |

Si todo va bien, el mensaje es "El siniestro ha sido anulado".

## Estados que se usan

| Dato | Valor | Significado (según el paquete) |
|---|:---:|---|
| Estado del siniestro | 01 | Inicial, vigente |
| | 02 | Con pagos efectuados: impide anular |
| | 06 | Anulado |
| | 09 | Objetado |
| Estado de pago | 00 | Inicial |
| | 02 | Anulado (al anular) |
| | 03 | Objetado (lo valida el borrado de concepto, verificado con datos de desarrollo) |
| Estado de la deuda | 01 / 04 | Vigente / anulada |

> **Por confirmar con negocio:** la documentación del ciclo de vida dice que el estado de pago 02 significa "suspendido" y que al objetar el siniestro pasa a 09. El paquete usa 02 para "anulado" y 03 para "objetado". Los datos de desarrollo (avisos de ramo 12 con mora desde 2025) apoyan al paquete y no a la capacitación:
>
> | Estado siniestro | Estado pago | Avisos |
> |:---:|:---:|---:|
> | 04 | 02 | 131.535 |
> | 03 | 04 | 23.272 |
> | 03 | 02 | 13.881 |
> | 02 | 01 | 11.691 |
> | 01 | 00 | 4.921 |
> | 05 | 04 | 4.095 |
> | 05 | 02 | 3.581 |
> | 01 | 03 | 747 |
> | otras 9 combinaciones | | menos de 600 cada una |
>
> No hay ningún aviso con estado de siniestro 09, y los avisos objetados que se probaron tienen estado de pago 03. El par 02/01 (11.691 avisos) parece ser el de los siniestros que ya están pagando (interpretación), lo que concuerda con la regla que impide anular un siniestro con estado 02. El significado de las demás combinaciones (04/02, 03/04, 05/04...) no está documentado: la columna solo tiene el comentario genérico "Estado del siniestro".

## Cómo termina: qué pasa con la plata

1. **Cierre mensual:** para cada siniestro vigente se calcula `días × valor diario` por concepto y se registra el pago y la deuda.
2. **Límite de pagos:** al llegar al máximo (típicamente 12) se suspende.
3. **Recaudo:** se cobra al inquilino. Si no paga, pasa a jurídico.

## Qué se ha probado en desarrollo

Estado a 2 de diciembre de 2026. Cada caso se ejecuta con `ROLLBACK`, así que no queda ningún dato.

| Procedimiento | Casos diseñados | Casos ejecutados | Observación |
|---|---:|---:|---|
| `PRC_CONSULTAR_SOLICITUD` | 140 | 18 | Sin defectos abiertos. D-3 (una solicitud con un solo concepto cargado devolvía 1022) se corrigió el 2026-12-02 |
| `PRC_REGISTRAR_SINIESTRO` | 262 | 21 | D-4 (el alta siempre devolvía 1031) y D-5 (un concepto manual 01 o 02 devolvía 9999) se corrigieron el 2026-12-02. Falta el camino feliz. Pendiente D-6 (amparos 06 a 13) |
| `PRC_ANULAR_SINIESTRO` | 41 | 6 | Rechazos 1001, 1105, 1106, 1107 y 1201; falta el camino feliz |
| `PRC_BORRAR_CONCEPTO` | 26 | 4 | Rechazos 1001, 1036, 1108 y 1109; falta el camino feliz |

Los casos diseñados son los del catálogo (`casos_prueba.json`); un caso que sirve a varias operaciones se cuenta en cada una. Los ejecutados son los de `escenario_pruebas.json`, cada uno atribuido a una sola operación. Son 49 en total y los 49 están en OK, después de aplicar las correcciones D-3, D-4 y D-5 (decisión DA-29).

Las reglas que no se pueden probar en desarrollo (por ejemplo la póliza de desempleo, porque su función es un esqueleto que siempre responde "no") están en `PROPUESTA_correcciones_pruebas_2026-12-02.md` de la corrida.
