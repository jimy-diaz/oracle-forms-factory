# Propuesta D-43: la marca EXISTE del concepto se asigna después de las rutinas que la leen (2026-12-18)

**Estado: aprobada por `jidiaz` y aplicada como DA-46 el 2026-12-18 (`VALID` a las 10:19:49).** Se aplicó con dos llamadas: antes y después de los totales, para que `CAMBIO_AVSDO` compare el total ya calculado. El resultado está en DA-46 (`decisiones_aprobador.md`). Lo destapó la regresión de DA-44 (D-42).

## Qué pasó con DA-44

DA-44 agregó en `PRC_CALCULAR_TOTALES_CONCEPTO` la regla de la forma para el aviso `A` (RN-092-B: el constituido de 01 y 02 es el avisado mensual por los periodos). El paquete compiló `VALID` el 2026-12-18 a las 09:42:39 y la suite de registro dio 104 de 104 OK. Pero el ensayo con ROLLBACK de `TC-RN-092-B-1` sigue igual que antes:

| Ensayo (siniestro propio 2026101524, aviso `A`, concepto 01, un periodo) | Avisado | Constituido | Lo que dice la forma |
|---|---|---|---|
| Antes de DA-44 (2026-12-17), constituido digitado 1.000.000 | 2.350.000 | 1.000.000 | 2.350.000 |
| Después de DA-44 (2026-12-18), mismo dato | 2.350.000 | **1.000.000** | 2.350.000 |

Archivo: `EXITO_CONTROLADO/LOTE_OLA2_2026-12-17/modificar_aviso_A_constituido1000000_2026101524_DA44.json` (código 0, ROLLBACK, la segunda sesión vio el estado inicial).

## Causa (por la traza `[TRZ]` del ensayo y lectura del código)

`PRC_ORQ_VALIDAR_CONCEPTOS` (`output/parts/sec_6.sql`, líneas 282 y 285) llama a `PRC_CALCULAR_TOTALES_CONCEPTO` y a `PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO`. Las dos leen `V_CONCEPTO.EXISTE`. Pero `EXISTE` la asigna `PRC_PREPARAR_DATOS_CONCEPTO` (sec_3, línea 1745), y esa rutina solo corre después, en `PRC_ORQ_PERSISTIR_CONCEPTOS` (sec_6, línea 448). Durante la validación, `EXISTE` vale `'N'`, el valor inicial del registro de contexto.

La traza lo muestra:

```
ANTES   PRC_CALCULAR_TOTALES_CONCEPTO ...
  rama IF NVL(V_CONCEPTO.VSN_VLOR_AVSDO, 0) = 0 AND ...      -- trata el concepto como digitado nuevo
[PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO] rama IF V_CONCEPTO.EXISTE <> 'S' OR ...   -- sale sin validar
ANTES   PRC_PREPARAR_DATOS_CONCEPTO RN-NEW-92                    -- recién aquí EXISTE = 'S'
```

Es el mismo patrón que D-16 y D-18: una regla que lee un dato que una etapa posterior carga.

## Efectos

1. **RN-092-B (D-42):** la rama de aviso `A` de `PRC_CALCULAR_TOTALES_CONCEPTO`, la original y la de DA-44, nunca corre en una modificación. El constituido digitado se guarda tal cual.
2. **`PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO`:** su primera condición (`EXISTE <> 'S'`) siempre es verdadera en la validación, así que la rutina nunca rechaza. Falta ver qué reglas implementa y si algún caso del catálogo pasa por coincidencia. **No está confirmado:** es lo siguiente que hay que leer.
3. Los acumulados del aviso y del amparo (`PRC_CALCULAR_ACUMULADOS_CONCEPTOS`) se calculan con los totales de la validación, así que también quedan con el constituido digitado.

## Corrección propuesta (a confirmar por la persona)

En `PRC_ORQ_VALIDAR_CONCEPTOS`, llamar a `PRC_PREPARAR_DATOS_CONCEPTO` por concepto **antes** de `PRC_CALCULAR_TOTALES_CONCEPTO`. La rutina solo lee `VLRES_SNSTROS` (no escribe) y es idempotente, así que la llamada que ya existe en la persistencia puede quedarse.

Hay un riesgo. `PRC_PREPARAR_DATOS_CONCEPTO` calcula `CAMBIO_AVSDO` comparando `VSN_VLOR_AVSDO` con el previo. Si se llama antes de los totales, `VSN_VLOR_AVSDO` todavía vale 0 para un concepto digitado, y la marca saldría `'S'` aunque el total no cambie. La llamada de la persistencia la recalcula después de los totales, que es la que decide la liquidación, pero hay que comprobarlo en la traza.

Regresión: suite de registro (104 casos), `TC-RN-092-B-1` con `medir_modificar_desfase.py`, los ensayos de modificación del lote ola 2, `verify` contra la línea base y una lectura de `PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO` para saber qué casos pueden empezar a rechazar.

## Qué queda de DA-44

El código de DA-44 está en el paquete compilado y es correcto cuando `EXISTE = 'S'`. Hoy no se ejecuta, así que el comportamiento es el mismo que antes. Con D-43 corregido empezaría a actuar. No hace falta revertirlo.

## Filas autónomas de los ensayos del 2026-12-18

El ensayo de `medir_modificar_desfase.py` y las dos trazas de `trazar_ensayo_api.py` sobre 2026101524 dejaron filas en `CO532_AUD_INTEGR_SINIESTRO_SAI` (`bitacoras_autonomas`: 1 en el ensayo medido). Se cuentan y se agregan a la sección de limpieza del borrador de semillas antes de pedirla al DBA.
