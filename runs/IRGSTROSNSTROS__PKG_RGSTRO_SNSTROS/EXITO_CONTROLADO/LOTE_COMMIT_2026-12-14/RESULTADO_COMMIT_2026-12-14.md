# Resultado: altas retiradas con COMMIT del 2026-12-14

Ejecutadas por la persona por el adapter (Postman, usuario `QA_EXITO_CTRL`). Las 3 dieron código 0, "Siniestro registrado". Verificadas por el agente con Flashback contra la línea base (11:05:56 a 11:06:12) entre las 11:14 y las 11:15, y con SELECT de solo lectura.

| Request | Solicitud | Sucursal | Mora | Siniestro | Hora del alta | RE01: periodos, avisado, constituido | Canon del último recibo |
|---|---|---|---|---|---|---|---|
| L1 | 11242565 | 2501 | 2026-12-04 | 2026101509 | 11:10:32 | 2, 2.800.000, 0 | 1.400.000 |
| L2 | 10214591 | 7610 | 2026-10-30 | 2026101510 | 11:10:58 | 2, 1.368.000, 0 | 684.000 |
| L3 | 11579916 | 7610 | 2026-09-05 | 2026101511 | 11:11:24 | 2, 1.700.000, 0 | 850.000 |

## Filas por tabla (igual en las tres y igual al ensayo con ROLLBACK de las 10:49 a 10:53)

| Tabla | Filas | Detalle |
|---|---:|---|
| `DDAS_VGNTES_ARRNDMNTOS` | 1 | Estado 01, desfase 0 |
| `AVSOS_SNSTROS` | 1 | Estado 01/00, avisado = RE01, constituido 0, causa 01. `SNA_USRIO` queda `ADMSISA` por la distribución de cobranza (11:13) |
| `AMPROS_SNSTROS` | 1 | Amparo 01, estado 02, mismos valores |
| `VLRES_SNSTROS` | 1 | RE01, `VSN_PRDOS` 2, constituido 0, fechas desde y hasta vacías |
| `VLRES_DDAS` | 1 | RE01, constituido igual al avisado, origen G |
| `DDAS_ARRNDTRIOS` | 2 | Uno por arrendatario |
| `SNSTROS_NUEVOS` | 1 | |
| `NMRCION_SNSTROS` | 1 | Consecutivo actualizado |
| `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS`, `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` | 1 cada una | Colas del CRM |
| `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | 1 cada una | |
| `DEUDORES` (remota) | 2 | |
| `CO532_AUD_DIST` | 23, 27 y 27 | 1 "DATOS ALISTAMIENTO" en el alta y la distribución de cobranza de las 11:13 (Inicio a EXITOSO). Son legítimas: **no se limpian** |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | 0 | |

No se escribió liquidación, reserva, interfaz contable ni historia de valores. Informes por siniestro: `../verificar_commit_L1_2026-12-14.md`, `..._L2_...` y `..._L3_...`.

## Reglas demostradas (el esperado sale de la forma, no del paquete)

- **RN-117-B** (`IRGSTROSNSTROS_CLEAN.fmt`, línea 10331): si `TRAER_PERIODOS(FECHA_RETIRO)` es mayor que 1, la forma carga con `RIESGO_PERIODO_ANTERIOR_R` con `PERIODOS := 2` y pone `VSN_PRDOS := 2`. El desfase es `VSN_VLOR_CNSTTDO / NUM_PERIODOS * PERIODOS`, que da 0 porque el constituido de recuperación es 0. La rama del concepto `'01'` no se ejecuta porque el concepto ya es RE01. En base: RE01 con 2 periodos, desfase 0 y avisado sin incremento, en las tres moras.
- **RN-NEW-71**: el concepto es el de recuperación del concepto del recibo (01 da RE01), con constituido 0 en el aviso, el amparo y el valor. El avisado es 2 veces el canon del último recibo (`RSGOS_RCBOS_AVLOR`), en las tres.

## Observaciones

- El periodo de mora (1, 2 o 4) no cambia el resultado de una retirada: los periodos se cuentan desde la fecha de retiro (la forma hace lo mismo).
- `VSN_FCHA_DSDE` y `VSN_FCHA_HSTA` quedan vacías en RE01, aunque la consulta muestra fechas para la mora de 45 y de 100 días. Hay que comparar con un registro de la forma (método B, solicitudes B2, B4 y B6).
- Los 3 siniestros quedan en DEV en estado 01. Hay que decidir si se anulan.
