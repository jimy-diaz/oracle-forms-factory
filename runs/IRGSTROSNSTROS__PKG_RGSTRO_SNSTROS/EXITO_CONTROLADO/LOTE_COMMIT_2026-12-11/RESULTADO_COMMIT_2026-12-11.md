# Resultado: 3 altas con COMMIT en DEV (2026-12-11)

Ejecutadas por la persona por el adapter (Postman, `QA_EXITO_CTRL`, `habilitarEscritura = SI`) entre las 10:29 y las 10:31. Verificadas por la fábrica en solo lectura a las 10:32,
con Flashback desde las 10:25 para las tablas locales y contra `base_<solicitud>.json` (10:13) para las remotas. Paso 0 aprobado por la persona (usuario `jidiaz`).

Comprobaciones previas: limpieza de las 6 filas autónomas de los ensayos (`COD_AUD` 223539485 a 223539488, 223539492 y 223539493) verificada en 0 a las 10:24. Consecutivo del ramo 12 antes de las altas: 2026101505.

## Siniestros creados

| Request | Solicitud | Suc. | Siniestro | Mora | Aviso | Valor avisado | Filas en `CO532_AUD_DIST` (por siniestro) |
|---|---|---|---|---|---|---|---:|
| L1 | 5853004 | 814 | **2026101506** | 2026-12-01 | 2026-12-11 | 3.000.000 (canon 01, 3 periodos de 1.000.000) | 33 |
| L2 | 11647355 | 2501 | **2026101507** | 2026-12-01 | 2026-12-11 | carga automática | 23 |
| L3 | 5063598 | 6811 | **2026101508** | 2026-12-01 | 2026-12-11 | carga automática | 25 |

Los tres recibieron los números previstos (2026101506 a 2026101508): ninguna otra persona registró en el ramo 12 durante el lote, y las filas de los ensayos no se heredaron (la limpieza previa funcionó).
Las filas de `CO532_AUD_DIST` son la distribución de cobranza que corre aparte y sigue creciendo: son legítimas (skill `factory-exito-controlado`). El informe de `verificar` suma 60 por mezclar siniestros; este conteo es por siniestro.

## Filas escritas por tabla (después menos antes)

| Tabla | L1 5853004 | L2 11647355 | L3 5063598 |
|---|---:|---:|---:|
| `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`, `VLRES_DDAS`, `SNSTROS_NUEVOS` | 1 c/u | 1 c/u | 1 c/u |
| `DDAS_ARRNDTRIOS` | 3 | 2 | 3 |
| `DEUDORES` (remota) | 3 | 2 | 3 |
| `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | 1 c/u | 1 c/u | 1 c/u |
| `NMRCION_SNSTROS` | +1 (consecutivo) | +1 | +1 |
| `LMTES_IND_RSGOS` | **1** | 0 | 0 |
| `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS`, `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` (colas CRM) | 1 c/u | 1 c/u | 1 c/u |

Sin filas en liquidaciones, reserva (`MVNTOS_RSRVA`, `DTLLE_MVNTOS_RSRVA`), contabilidad (`INTRFAZ_CNTBLE`), historias, `CO532_AUD_INTEGR_SINIESTRO_SAI` ni `SSPNSNES_SNSTROS`.

## Qué dice sobre las reglas

- **RN-086 (aviso 5014):** el valor del aviso de L1 es 3.000.000 = 3 periodos × 1.000.000, es decir, el canon se registró con 3 periodos sobre una solicitud retirada, la condición que dispara el aviso. El aviso en sí viaja en la respuesta de Postman, que la fábrica no lee: **pendiente que la persona confirme que la respuesta de L1 trae 5014** (también 5019, 5001 y 5020).
- **Valor mensual × periodos:** confirma lo medido en DEV (el valor digitado es mensual).
- **`LMTES_IND_RSGOS` solo en L1:** el trigger de límites actúa con el concepto 01 digitado, no con la carga automática de RE01/RE02. Es coherente con el lote del 2026-12-03.
- **Remotas:** las 3 altas escribieron las 4 tablas remotas (`DEUDAS_CLIENTES`, `DEUDORES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION`) con las filas esperadas.
- **Reglas que llegan al final del alta:** quedan cubiertas con evidencia real las de armado de aviso, deuda, valores, amparo, arrendatarios y colas.

## Qué queda y cómo se revierte

- Los 3 siniestros quedan en DEV. La vuelta atrás es **anularlos** (`PRC_ANULAR_SINIESTRO`), no borrarlos. Son datos propios para probar modificación, borrado de concepto y anulación.
- Limpieza de bitácoras: estos 3 siniestros son reales, sus filas de `CO532_AUD_DIST` **no se limpian**.
- Sin ensayos con ROLLBACK de hoy pendientes de limpiar (limpieza hecha por la persona a las 10:2x).
