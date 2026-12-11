# Resultado: borrar concepto y anular con COMMIT en DEV (2026-12-11)

Ejecutadas por la persona por el adapter (Postman, `QA_EXITO_CTRL`, `habilitarEscritura = SI`): O1 a las 10:57:17 y O2 a las 10:57:28 (hora del UPDATE del aviso).
Verificadas por la fábrica en solo lectura a las 10:58 y 10:59, con Flashback desde las 10:54 (`../verificar_commit_borrar_2026101491.md` y `../verificar_commit_anular_2026101508.md`)
y con las remotas contra la línea base de las 10:53. Paso 0 aprobado por la persona (usuario `jidiaz`).

## Estado final

| Request | Siniestro | Antes | Después |
|---|---|---|---|
| O1 borrar RE02 | 2026101491 (solicitud 11520574) | conceptos RE01 y RE02, estado 01 | **solo RE01**, estado 01, valor avisado 4.834.600 |
| O2 anular | 2026101508 (solicitud 5063598) | estado 01, deuda 01 | **aviso en estado 06 (anulado)**, deuda en estado 04 |

## Filas por tabla (antes → después)

| Tabla | O1 borrar RE02 | O2 anular |
|---|---|---|
| `AVSOS_SNSTROS` | 1 modificada (totales) | 1 modificada (estado 06) |
| `AMPROS_SNSTROS` | 1 modificada | — |
| `VLRES_SNSTROS` | 2 → 1 (RE02 borrado) | — |
| `VLRES_DDAS` | 2 → 1 | — |
| `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` | 2 → 1 c/u | — |
| `HSTRCO_VLRES_SNSTROS`, `VLRES_DDAS_IMG` | +1 c/u (historia del borrado) | — |
| `DDAS_VGNTES_ARRNDMNTOS` | — | 1 modificada (estado 04) |
| `ESTDOS_SNSTROS`, `ESTDOS_DDAS_VGNTES` | — | +1 c/u (cambio de estado) |
| `DEUDAS_CLIENTES` (remota) | — | 1 modificada |
| `CO532_AUD_DIST` (por siniestro) | +1 | +7 (distribución de cobranza de la anulación, 10:57:28 a 10:58:10) |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` (por siniestro) | +1 (`ORA-04092`) | +1 (`ORA-04092`) |

Coincide con lo medido en los ensayos con ROLLBACK. El informe de `verificar` muestra 8 y 2 filas en las tablas `CO532` de los dos siniestros porque filtra por fecha; este conteo es por siniestro.
Las filas de `CO532_AUD_INTEGR_SINIESTRO_SAI` son el error conocido del trigger `CO532_TR_SINCRONIZA_SINIESTRO` (COMMIT en trigger); el job `CO532_PR_SINCRONIZACION_SAI` sincroniza después. Son del sistema existente: no se limpian ni se corrigen desde la fábrica.

## Qué dice sobre las reglas

- **Borrado de concepto:** el siniestro conserva el otro concepto y recalcula los totales del aviso; queda historia del valor borrado. RN-NEW-104 (no borrar el único concepto) se comprobó aparte con 1036 en 2026101507.
- **Anulación:** el aviso pasa a 06, la deuda a 04, se registran los cambios de estado y la remota `DEUDAS_CLIENTES` se actualiza. Cierra el ciclo alta → anulación de un siniestro creado el mismo día (2026101508).
- Igual que en el caso del 2026-12-02, las operaciones no dejan `QA_EXITO_CTRL` en `SNA_USRIO` del aviso (lo pisa la distribución).

## Qué queda

- 2026101508 está anulado: no admite más operaciones de éxito. 2026101491 conserva RE01 (no se puede borrar: es el único concepto).
- Siniestros propios vivos para más pruebas: 2026101506 (canon 01) y 2026101507 (RE01).
- La modificación de valores sigue bloqueada por D-20 y el cambio de mora por D-19.
