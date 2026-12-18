# Propuesta D-42: con aviso de aumento, la modificación conserva el constituido digitado (2026-12-17)

**Estado: borrador, sin aprobar.** Lo encontró el ensayo de `TC-RN-092-B-1` (ola 3). No se tocó el paquete.

## Regla

RN-092-B (`PRE-UPDATE` del bloque `VSN`, `IRGSTROSNSTROS_CLEAN.fmt` línea 6378): con `SNA_DSCRPCION_ESTDO = 'A'` el aumento se borra y queda solo el valor inicial:

```
:VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
:VSN.VSN_VLOR_AVSDO   := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS;
```

El constituido total sale del **avisado** mensual, no del constituido digitado.

## Evidencia (ensayos con ROLLBACK del 2026-12-17, `tools/medir_modificar_desfase.py`)

Siniestro propio abierto con aviso `A` (avisado 2.350.000 y constituido 1.150.000, un periodo), modificación del concepto 01:

| Entrada (mensual) | Avisado después | Constituido después | Lo que dice la forma |
|---|---|---|---|
| avisado 2.350.000, constituido 1.150.000 (los actuales) | 2.350.000 | 1.150.000 (sin cambio) | 2.350.000 |
| avisado 2.350.000, constituido **1.000.000** | 2.350.000 | **1.000.000** | 2.350.000 |

Archivos en `EXITO_CONTROLADO/LOTE_OLA2_2026-12-17/`: `modificar_aviso_A_2026101524.json` y `modificar_aviso_A_constituido1000000_2026101524.json`. En el segundo el código es 0, `AVSOS_SNSTROS`, `AMPROS_SNSTROS` y `VLRES_SNSTROS` quedan con constituido 1.000.000, la segunda sesión no ve filas y todo vuelve tras el ROLLBACK.

## Causa (por lectura del código)

`PRC_CALCULAR_TOTALES_CONCEPTO` (`PKG_RGSTRO_SNSTROS.pkb`, bloque `IF V_CONCEPTO.CNCPTO_VLOR <> C_CONCEPTO_CANON OR (V_CONCEPTO.EXISTE = 'S' AND P_CTX.SNA_DSCRPCION_ESTDO = C_DSCRPCION_AUMENTO)`) calcula `VSN_VLOR_CNSTTDO` como `DRV_VLOR_CNSTTDO * PRDOS` también cuando el aviso es `A`.

## Corrección propuesta (a confirmar por la persona)

En esa rama, cuando `EXISTE = 'S'` y el aviso es `A` y el concepto es 01 o 02, usar `DRV_VLOR_AVSDO * PRDOS` para el avisado y para el constituido, como la forma. Los demás conceptos conservan el cálculo actual. Regresión: suite de `PKG_RGSTRO_SNSTROS` (101 casos) y `verify` contra la línea base.

## Observación relacionada, sin confirmar con la forma

Si en el mismo ensayo cambia el avisado mensual (2.000.000 en vez de 2.350.000), la modificación rechaza con 1111 (RN-256-A, `ORA-00001` sobre `AMN_PK`) dentro de `PRC_INSERTAR_AJUSTE_CANON_CUOTA` (RN-148, RN-149): el siniestro ya tiene el ajuste de canon de la alta en `AMNTOS_SNSTROS` y el paquete lo inserta otra vez. Falta ver si la forma actualiza ese ajuste o también inserta. Archivo: `modificar_aviso_A_avisado2000000_2026101524.json` y `lote_modificar_aviso_A.json` (traza con `tools/trazar_ensayo_api.py`).

## Casos afectados

- `TC-RN-092-B-1`: queda bloqueado por defecto hasta decidir.
