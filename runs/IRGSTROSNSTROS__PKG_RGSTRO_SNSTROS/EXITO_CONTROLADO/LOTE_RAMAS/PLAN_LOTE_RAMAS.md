# Lote de ramas pendientes del alta (2026-12-03)

Estado: **armado, sin ejecutar.** La conexión a DEV (10.1.2.76:1521) no respondía (VPN caída) cuando se armó. Todo es ensayo con `p_confirmar N` y ROLLBACK: no confirma nada.
Objetivo: cubrir las ramas del alta que el lote anterior (`../LOTE_ALTAS`) y las 5 altas con COMMIT no tocaron, y dejar trazada la regla que rechaza en cada una.

## Casos (9)

`lote_ramas_2026-12-03.json`. "Esperado" es una hipótesis tomada de la documentación; si el código es otro, es un hallazgo.

| # | Rama | Solicitud | Suc. | Qué cambia en la entrada | Esperado | Regla o defecto que se prueba |
|---|---|---|---|---|---|---|
| 1 | A. Riesgo vigente | 6341511 | 2501 | Carga automática | 1022 | RN-NEW-90 con D-8 (pendiente de negocio) |
| 2 | A. Riesgo vigente | 7496371 | 513 | Carga automática, un solo concepto | 1022 | RN-NEW-90; confirma que DA-29 (D-3) ya no la frena antes |
| 3 | B. Retirada con estudio | 11178721 | 2501 | Carga automática | 0 | D-7 corregido por DA-30 (antes 1111 por `DAR_PK`) |
| 4 | C. Nunca asegurada | 969696963 | 2501 | `p_conceptos = 01|1|1000000|1000000||` y dirección | 0 | RN-236 y DA-31 (rama `BUSCA_ESTUDIO`) |
| 5 | D. Concepto digitado válido | 11209572 | 513 | `RE01|2|1000000|0||` | 0 | Digitado equivale a la carga automática |
| 6 | D. Concepto inexistente | 5853004 | 814 | `ZZ|1|1000000|1000000||` | 1022 | RN-121 |
| 7 | D. Periodos en cero | 5063598 | 6811 | `RE01|0|1000000|0||` | 1030 | RN-NEW-103 |
| 8 | D. Valores en cero | 4706164 | 7610 | `RE01|1|0|0||` | 1031 | Avisado y constituido en cero |
| 9 | D. Aviso anterior a la mora | 11647355 | 2501 | `p_fcha_aviso = 2026-11-01` | sin hipótesis | Descubrir la regla de fechas que responde |

Formato de `p_conceptos`: `concepto|periodos|avisado|constituido|desde|hasta`, separados por `;`. Mora = hoy − 10 (2026-11-23 el 2026-12-03); repite con `--mora` si cambia el día.

## Antes de correrlo (hay que repetir con la base conectada)

1. **Revalidar los candidatos.** Las solicitudes 6341511, 7496371, 11178721 y 969696963 vienen de las pruebas del 2026-12-02. Comprueba con SQL que siguen sin aviso ni deuda para la mora
   (`DDAS_VGNTES_ARRNDMNTOS` y `AVSOS_SNSTROS`); la herramienta ya omite una solicitud que tenga fila para esa mora. Las 5 de la rama D son del lote anterior (retiradas sin estudio, sin deuda, sin aviso).
2. **Línea base** de las que lleguen al UPDATE del aviso: `trazar_exito_controlado.py base --solicitud <N> --sucursal <S> --mora <AAAA-MM-DD>`.

## Comando

```
python -X utf8 tools/probar_altas_lote.py --lote runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/EXITO_CONTROLADO/LOTE_RAMAS/lote_ramas_2026-12-03.json --confirmar-ensayo
```

Salida: `LOTE_ALTAS/log_pruebas_altas.jsonl` (se agrega una línea por caso), `LOTE_ALTAS/INFORME_LOTE_<fecha>.md`, con el código obtenido, si coincide con lo esperado, `CLIENT_INFO`, el CRUD en la sesión y las filas autónomas.

## Efectos y limpieza

Los rechazos que ocurren antes de escribir no dejan nada. Un caso que llegue hasta el UPDATE del aviso dejará 1 fila autónoma en `CO532_AUD_DIST` (número de siniestro que no existirá).
Si pasa, la herramienta lo informa; la limpieza es la de siempre: script acotado por rango de `COD_AUD`, función, paso y fecha, que ejecuta la persona o el DBA **antes** de la próxima alta real
(el siguiente siniestro del ramo 12 sería 2026101495).

## Lo que este lote no cubre

- **Modificación de un siniestro (modo M) y borrado de concepto o anulación:** esas operaciones hacen UPDATE del aviso, y un ensayo con ROLLBACK sobre los siniestros 2026101490 a 2026101494 dejaría
  filas autónomas ligadas a siniestros reales. Se cubren cuando la persona los anule o borre un concepto de verdad (E3 sobre 11520574 y E4), y se verifican con `trazabilidad_lote_commit.sql`.
- **Amparo adicional 04 o 05:** exige inmueble desocupado (1021) y los 5 siniestros nuevos no lo tienen. Pendiente de un siniestro con desocupación registrada.
- **Reglas que DEV no permite probar:** RN-018, RN-019, RN-067, RN-NEW-53 y RN-029-B (ver `ESTADO.md`).
