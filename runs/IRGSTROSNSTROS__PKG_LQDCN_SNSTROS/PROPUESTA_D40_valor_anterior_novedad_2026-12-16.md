# Propuesta D-40: cambiar seguro envía a `PRC_NOVEDADES` un valor anterior nulo (`PKG_LQDCN_SNSTROS`, 2026-12-16)

**Estado: aplicado como DA-27 el 2026-12-16 (`jidiaz`).** CS-20 (1101, RN-097) y CS-21 (1103, RN-095) con COMMIT escribieron la novedad de aumento y de disminución. Lo destapó DA-26 (D-38 y D-39): con el destino y la división política resueltos, cambiar seguro con riesgo vigente llega a `PKG_OPERACION.PRC_NOVEDADES`.

## Evidencia (con traza)

Caso `CS-20` con COMMIT autorizado (2026-12-16 15:12), siniestro propio 2026101519, solicitud 12402741, cuota 02 de 920.000 (2 periodos) a 840.000. Paquete compilado con traza (`tools/instrumentar_traza.py`, que ahora deja el `SQLERRM` completo en cada manejador). Últimas líneas de la traza, guardadas en `campana_cambiar_seguro_resultados.json`:

```
[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama ELSE de IF NVL(P_CTX.AVS_DSCRPCION_ESTDO, ' ') = C_AVISO_CON_AUMENTO
[PRC_REGISTRAR_NOVEDAD_AUMENTO] ANTES   PKG_OPERACION.PRC_NOVEDADES
[PRC_REGISTRAR_NOVEDAD_AUMENTO] rama EXCEPTION WHEN OTHERS sqlerrm=ORA-01407: cannot update ("ADMSISA"."RSGOS_VGNTES"."RVI_VLOR_ASGRDO_BIEN") to NULL
*** EXCEPCION sqlcode=-1407 ...
*** RECHAZO codigo=9999
```

Flashback: ninguna tabla cambió; 0 filas autónomas nuevas.

## Causa

- `PRC_INGRESOS` (dentro de `PRC_NOVEDADES`) hace `RVI_VLOR_ASGRDO_BIEN = RVI_VLOR_ASGRDO_BIEN - VALOR_ANT + VALOR`. Si `VALOR_ANT` es nulo, la columna (obligatoria) queda nula.
- `PRC_REGISTRAR_NOVEDAD_AUMENTO` manda como `VALOR_ANT`:
  - con aviso de aumento (`A`): `P_CTX.VLOR_ASEGURADO_VIGENTE`, que ya está cargado;
  - en otro caso: `P_CTX.CNSTTDO_TOTAL`, que **todavía es nulo**: solo se asigna después, en `PRC_APLICAR_IGUALACION` (`CNSTTDO_TOTAL := P_VLOR_AVSDO * SVE_PRDOS`), y además es el total nuevo, no el constituido anterior.
- La forma (`PR_CAMBIO_SEGURO`, `sources/pack/081_program_unit__PR_CAMBIO_SEGURO.pl`, líneas 79 a 82 y 106 a 108) manda `:DRV_ASGRDO` con aviso `A` y `:DRV_VLOR_CNSTTDO` en otro caso: el **constituido mensual anterior** del concepto. RN-209 dice lo mismo.

## Corrección propuesta

En `PRC_REGISTRAR_NOVEDAD_AUMENTO`, rama sin aviso de aumento:

```sql
V_VLOR_ENVIADO := P_CTX.SVE_VLOR_CNSTTDO / NULLIF(P_CTX.SVE_PRDOS, 0);  -- DRV_VLOR_CNSTTDO de la forma (RN-209)
```

Es la misma expresión que el paquete ya usa como constituido mensual en `PRC_EVALUAR_AVISADO_VS_ASEGURADO` (línea 805) y en el aviso de rechazo de RN-NEW-08 (línea 2250). Para CS-20 da 920.000 / 2 = 460.000, igual al asegurado vigente de la cuota.

## Qué comprobar si se aprueba

1. Receta de la corrida de liquidación (respaldo, reemplazo en el `.pkb` sin traza y en `design.json`, DA, caché, Gate 2, traza, comparación con la base, compilación), 13 de 13 pruebas y `verify`.
2. Repetir `CS-20` con COMMIT: debe dar 1103 (RN-095, disminución) y escribir la novedad. Puede destapar la regla siguiente.
3. Con CS-20 en OK, armar los demás casos de cambiar seguro sobre 2026101517 a 2026101519.
