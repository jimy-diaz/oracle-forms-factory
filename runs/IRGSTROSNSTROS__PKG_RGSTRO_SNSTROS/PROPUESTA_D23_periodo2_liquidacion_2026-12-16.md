# Propuesta D-23: el alta con riesgo vigente envía a liquidación un periodo 2 incompleto (2026-12-16)

**Estado: borrador, sin aprobar.** Lo destapó DA-38 (D-8): antes la rama de riesgo vigente se detenía en 1022 y nunca llegaba a liquidar.

## Evidencia

Ensayo de alta con `p_confirmar N` y ROLLBACK, mora 2026-10-30 (`LOTE_ALTAS/INFORME_LOTE_20261216T103819.md`):

| Solicitud | Sucursal | Antes de DA-38 | Después de DA-38 |
|---|---|---|---|
| 11622156 | 6811 | 1022 RN-NEW-90 | 1305 RN-174-B, `CLIENT_INFO` = `LIQ_ALTA: rechazo 1001` |
| 12313540 | 6612 | 1022 RN-NEW-90 | 1305 RN-174-B, `CLIENT_INFO` = `LIQ_ALTA: rechazo 1001` |

Con DA-38 las dos pasan la validación del concepto, cargan 01 y 02 del riesgo vigente y llegan a `PRC_INVOCAR_LIQUIDACION_ALTA`. `PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION` rechaza con 1001 (entrada inválida).

## Causa probable (por lectura del código; el mensaje de liquidación no se registra)

- `PRC_CARGAR_PERIODO_VIGENTE` deja el periodo 2 con `FCHA_DSDE2 = NULL`, `FCHA_HSTA2 = NULL`, `DIAS2 = 0` y `VLOR2 = 0`.
- `PRC_ARMAR_ENTRADA_LIQUIDACION` copia esos valores tal cual a `P_FCHA_DSDE2`, `P_FCHA_HSTA2`, `P_DIAS2` y `P_VLOR2`.
- `PKG_LQDCN_SNSTROS.PRC_VALIDAR_ENTRADA` considera que el periodo 2 "tiene algo" si cualquiera de sus cuatro campos no es nulo (`V_P2_ALGUNO`). `DIAS2 = 0` y `VLOR2 = 0` cuentan, y como las fechas son nulas el periodo no está completo: "Un periodo informado esta incompleto." (1001).

## Corrección propuesta

En `PRC_ARMAR_ENTRADA_LIQUIDACION` (PKG_RGSTRO_SNSTROS, sección 3), enviar el periodo 2 solo si tiene fecha desde:

```
IF V_CONCEPTO.FCHA_DSDE2 IS NOT NULL THEN
  G_ENTRADA_LIQUIDACION.P_FCHA_DSDE2 := V_CONCEPTO.FCHA_DSDE2;
  G_ENTRADA_LIQUIDACION.P_FCHA_HSTA2 := V_CONCEPTO.FCHA_HSTA2;
  G_ENTRADA_LIQUIDACION.P_VLOR2      := V_CONCEPTO.VLOR2;
  G_ENTRADA_LIQUIDACION.P_DIAS2      := V_CONCEPTO.DIAS2;
END IF;
```

No cambia `PKG_LQDCN_SNSTROS` (la validación de liquidación es correcta: un periodo a medias es un error) ni la carga de periodos, y no afecta a la recuperación (RE01 y RE02 no llaman a liquidación).

## Qué comprobar si se aprueba

1. Ensayo con ROLLBACK de 11622156 y 12313540 con la mora 2026-10-30: debe dar 0 y mostrar las filas de liquidación que escribe `PRC_GENERAR_LIQUIDACION`. Cada ensayo que llega al UPDATE del aviso deja 1 fila autónoma en `CO532_AUD_DIST`.
2. Esos ensayos pueden destapar la regla siguiente (desfase, reserva, límite, aumento). Se reporta, no se corrige en el mismo paso.
3. Regresión: 96 casos de registro, API delgada y `verify` con los 5 hallazgos de la línea base.
4. Si el ensayo da 0, los casos que dependen de un valor asegurado vigente (TC-RN-076-1, 077, 079-A, 105-A, 164, 165, 166, 200, 201, NEW-84, NEW-85, NEW-86, NEW-87) y TC-RN-160-1 y TC-RN-162-1 pasan a tener datos para armarse.
