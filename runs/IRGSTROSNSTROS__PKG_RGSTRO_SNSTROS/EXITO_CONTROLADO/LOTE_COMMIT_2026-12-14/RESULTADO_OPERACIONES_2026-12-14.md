# Resultado: anulación con COMMIT del 2026-12-14

Ejecutada por la persona por el adapter (Postman, usuario `QA_EXITO_CTRL`) a las 11:54. Verificada por el agente con SELECT de solo lectura a las 11:58.

| Request | Siniestro | Solicitud | Mora | Aviso | Deuda | Hora |
|---|---|---|---|---|---|---|
| O1 | 2026101510 | 10214591 | 2026-10-30 | 06 / 02 | 04 | 11:54:29 |
| O2 | 2026101511 | 11579916 | 2026-09-05 | 06 / 02 | 04 | 11:54:46 |

El siniestro **2026101509 sigue en 01/00 con su deuda en 01**, como se planeó: es la evidencia de `TC-HALLAZGO-D22`.

## Filas por siniestro (iguales al ensayo con ROLLBACK de las 11:27 a 11:28)

| Tabla | Filas | Detalle |
|---|---:|---|
| `AVSOS_SNSTROS` | 1 modificada | Estado del siniestro 06, de pago 02 |
| `DDAS_VGNTES_ARRNDMNTOS` | 1 modificada | Estado 04 |
| `ESTDOS_SNSTROS` | 1 nueva | Historia del cambio de estado del siniestro |
| `ESTDOS_DDAS_VGNTES` | 1 nueva | Historia del cambio de estado de la deuda |
| `DEUDAS_CLIENTES` (remota) | 1 modificada | |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | 1 | `ORA-04092` del trigger `CO532_TR_SINCRONIZA_SINIESTRO`; el job sincroniza después |
| `CO532_AUD_DIST` | 7 | Distribución de cobranza de la anulación (11:54 a 11:55). Legítimas: no se limpian |

## Casos demostrados

`TC-OP-PRC_ANULAR_SINIESTRO` y `TC-RN-NEW-49-1` ya estaban demostrados por la anulación del 2026-12-11. Esta corrida agrega evidencia sobre siniestros de recuperación (RE01) y con mora de 2 y 4 periodos. No hay casos nuevos del catálogo.
