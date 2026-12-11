# 2. El ciclo de vida: cómo empieza y cómo avanza todo

## La llave de todo: el número de solicitud

Cada arrendamiento tiene un **número de solicitud** (`SES_NMRO` en la tabla `SLCTDES_ESTDIOS`). Ese número se crea cuando alguien pide un estudio y acompaña al caso durante toda su vida: estudio, seguro, siniestro, indemnización y cobro. Si se entiende esto, el resto del sistema es más fácil de seguir.

## Las 8 fases

```mermaid
flowchart LR
    F1[1 Solicitud] --> F2[2 Resultado<br/>del estudio]
    F2 -->|01 Asegurable| F3[3 Ingreso<br/>al seguro]
    F3 --> F4[4 Novedades]
    F3 --> F5[5 Facturación<br/>de primas]
    F4 --> F5
    F3 --> F6[6 Siniestro]
    F6 --> F7[7 Indemnización]
    F7 --> F8[8 Recaudo]
    style F6 fill:#ffe9a8,stroke:#b58900
```

La fase 6 (en amarillo) es la que implementa el paquete `PKG_RGSTRO_SNSTROS`.

| Fase | Qué pasa | Quién la dispara | Resultado |
|---|---|---|---|
| **1. Solicitud** | Un inquilino quiere arrendar un inmueble y pide que lo estudien | El inquilino o la inmobiliaria, por la web (Análisis Digital), por el portal SIOS o con un analista en SAI | Se crea el número de solicitud |
| **2. Resultado** | Se evalúa la solvencia del inquilino: identidad, historial crediticio y reglas del negocio. El resultado puede ser automático | El propio estudio | **01 asegurable**, **02 aplazado** o **03 negado** |
| **3. Ingreso al seguro** | Si es asegurable, el inmueble entra al seguro y se le asignan sus amparos | La inmobiliaria o el operador, con la novedad de ingreso. En pólizas individuales, la expedición en Simón | Se crea el **riesgo vigente** |
| **4. Novedades** | Cambios durante el arriendo: retiro, modificación de datos, aumento del valor, reingreso, cesión del contrato | La inmobiliaria o el operador | El riesgo se actualiza |
| **5. Facturación de primas (cierres)** | Dos veces al mes un proceso batch genera los certificados de prima, que son el cobro del seguro | Un proceso programado, que ejecuta el equipo PROCEDATOS | Primas facturadas |
| **6. Siniestro** | El inquilino deja de pagar y se avisa | **Una persona**: la inmobiliaria, el propietario o el administrador del conjunto | Se registra el aviso de siniestro |
| **7. Indemnización** | La aseguradora paga lo que el inquilino no pagó | El cierre mensual, automáticamente, para los siniestros vigentes | Pagos y deuda del inquilino |
| **8. Recaudo (cobranza)** | Se cobra al inquilino moroso lo que la aseguradora pagó | Gestores de cobranza | El inquilino paga, negocia o el caso pasa a jurídico |

## Qué dispara cada cosa

| Evento | Quién lo origina | Cómo llega a SAI |
|---|---|---|
| Un inquilino necesita arrendar | El inquilino o la inmobiliaria | Análisis Digital (ellibertador.co), portal SIOS, o un analista en SAI |
| El estudio sale asegurable | El sistema de reglas (OpenL Tablets) o el analista | El resultado queda en la solicitud |
| El inmueble entra al seguro | La inmobiliaria o el operador | Novedad de ingreso en SAI (módulo 228) o expedición en Simón |
| **El inquilino deja de pagar** | **Nadie dentro de SAI lo detecta** | **Una persona avisa** (inmobiliaria, propietario o administrador) y un operador registra el siniestro |
| El siniestro se paga | El cierre mensual | Proceso batch con paquetes PL/SQL (`PKG_CIERRES_LIBERTADOR`) |
| La deuda se cobra | Gestores de cobranza | Plataforma Huella y recibos de caja |

## Tipos de póliza y sus diferencias

| | Colectiva (C) | Individual (I) | Copropiedades (P) |
|---|---|---|---|
| Tomador | Inmobiliaria | Propietario | Copropiedad |
| Dónde se gestiona | SAI | Simón, y SAI recibe los datos cada 30 minutos | SAI |
| Quién reporta el siniestro | La inmobiliaria (SIOS o SAI) | El propietario (SAI) | El administrador, con un reporte mensual de morosidad |
| A quién se paga | Giro neto a la inmobiliaria | Pago íntegro al propietario | A la copropiedad |
| Cruce de cuentas | Sí | No | No |
| Reserva del siniestro | Sí, se ingresa la reserva | No aplica | No aplica |

> **Por qué importa para el paquete:** `PKG_RGSTRO_SNSTROS` valida distinto según el tipo de póliza. En las pólizas individuales consulta el pago en Simón (por eso falla en desarrollo con el código 2001, ver las pruebas). Solo las pólizas de tipo `C` generan reserva del siniestro.

## Por qué se avisa tarde

El siniestro se puede reportar semanas o meses después de que el inquilino dejó de pagar. Las causas son la tolerancia comercial de la inmobiliaria, una negociación directa con el inquilino, desconocimiento del proceso o demoras operativas.

Por eso el aviso lleva **dos fechas**:

- **Fecha de mora:** desde cuándo el inquilino debe.
- **Fecha de aviso:** cuándo se reportó el siniestro.

Al registrar, el sistema calcula las liquidaciones de todos los meses que se debían. Las reglas limitan lo que se acepta: la mora no puede ser anterior a seis meses (180 días) ni posterior a la fecha de aviso, y la fecha de aviso no puede estar en el futuro.

## Lo que viene después del registro

1. **Indemnización:** en el cierre mensual, por cada siniestro vigente la aseguradora calcula `días × valor diario` por concepto, y registra el pago y la deuda del inquilino.
2. **Límite de pagos:** un siniestro recibe un máximo de pagos (típicamente 12 meses). Al alcanzarlo se suspende y el caso sube a cobranza o jurídico.
3. **Cobranza:** se crea una liquidación de cobro para que el inquilino pague; hay canales de pago como PSE, bancos y portales.
4. **Si no paga:** traslado a jurídico, aviso previo, restitución del inmueble y proceso ejecutivo (embargo).
