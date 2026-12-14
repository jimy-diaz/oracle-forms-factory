# PROPUESTA D-37: el cambio de liquidación y el de seguro comparan el avisado mensual con el total previo

Borrador para la persona aprobadora (`jidiaz`). No se ha cambiado el código del paquete.

## Qué pasa

`PKG_LQDCN_SNSTROS` decide si actúa comparando dos valores que no son de la misma clase:

- `P_VLOR_AVSDO` es el avisado **mensual** digitado (`DRV_VLOR_AVSDO`), según la especificación.
- `P_VLOR_AVSDO_PREVIO` es el avisado **total** previo del concepto (`SVE_VSN_VLOR_AVSDO`, mensual por períodos). Registro le pasa `VLOR_AVSDO_PREVIO` (`PKG_RGSTRO_SNSTROS.pkb`, líneas 3713 y 7238).

Las dos orquestaciones comparan esos valores directamente:

| Rutina (`.pkb`) | Condición en el paquete | Condición en la forma |
|---|---|---|
| `PRC_ORQ_CAMBIAR_LIQUIDACION` (línea 2558) | `NVL(P_VLOR_AVSDO,0) <> NVL(P_VLOR_AVSDO_PREVIO,0)` | RN-NEW-18 (POST-UPDATE de VSN): `:AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO`, total contra total |
| `PRC_ORQ_CAMBIAR_SEGURO` (línea 2866) | misma comparación, para salir sin hacer nada | RN-NEW-02 (WHEN-VALIDATE-ITEM): `DRV_VLOR_AVSDO * VSN_PRDOS <> SVE_VSN_VLOR_AVSDO` |

El diseño aprobado (`design.json`, `PRC_ORQ_CAMBIAR_LIQUIDACION`) dice "el avisado **total** difiere de `P_VLOR_AVSDO_PREVIO`". El código generado no sigue el diseño.

Con `VSN_PRDOS = 1` las dos comparaciones dan lo mismo. Con `VSN_PRDOS = 2` no:

1. **Cambio sin cambio real.** Si el total no cambia (mensual × 2 = total previo), la forma no llama a `PR_CAMBIA_LIQUIDACION` y el paquete sí: borra y vuelve a insertar la liquidación, o rechaza.
2. **Cambio real ignorado.** Si el mensual nuevo coincide con el total previo (por ejemplo, un total de 2.955.980 que pasa a 5.911.960), el paquete termina en OK sin liquidar ni cambiar el seguro, y la forma sí lo hace.

## Evidencia en DEV

Caso `TC-HALLAZGO-D37-1` de `escenario_pruebas.json`, ejecutado el 2026-12-14 con `P_CONFIRMAR FALSE` y ROLLBACK:

- Siniestro 2026095834, solicitud 7784756, póliza 14101, aviso con aumento (`A`). El concepto 01 tiene 2 períodos y avisado total 2.955.980.
- Entrada: avisado mensual 1.477.990 (total igual, 1.477.990 × 2) y previo 2.955.980.
- Resultado: 1011 (`RN-213`, "La fecha desde de la liquidacion es menor a la fecha mora"). La forma no habría entrado a `PR_CAMBIA_LIQUIDACION`.

El caso no es raro: en DEV hay 1.684.113 conceptos 01 o 02 del ramo 12 con 2 o más períodos, 97.079 de ellos en siniestros con mora de 2026 (consulta del 2026-12-14).

## Efecto secundario: RN-228-A y RN-228-B no se pueden dar por otro camino

Cuando el total sí cambia, `PRC_CALCULAR_FECHAS_PRIMER_MES` toma el desde del riesgo vigente y lo sube a la mora si queda antes. Por eso el desde del período 1 nunca es menor que la mora y RN-228-A (1011) solo aparece por el camino de este defecto. En DEV no hay riesgos vigentes del ramo 12 con `RVI_FCHA_DSDE_ACTUAL` nulo, que sería la otra entrada. RN-228-B tampoco se puede dar: `PRC_FORZAR_PERIODO_CAMBIO` deja `P_VLOR2 = 0` y el período 2 nunca se liquida en modo cambiar.

## Opciones

| Opción | Cambio | A favor | En contra |
|---|---|---|---|
| A (recomendada) | En las dos orquestaciones, cargar `VSN_PRDOS` (`PRC_CARGAR_VALORES_PREVIOS`) antes de decidir y comparar `P_VLOR_AVSDO * SVE_PRDOS` con `P_VLOR_AVSDO_PREVIO` | Replica la forma (RN-NEW-02 y RN-NEW-18) y el diseño aprobado. No cambia la firma | Mueve una lectura de la base antes de la decisión |
| B | Cambiar el contrato: que registro envíe el previo mensual | Comparación directa | Cambia la API entre paquetes y la semántica de `P_VLOR_AVSDO_PREVIO`, que también usan los acumulados (RN-NEW-03) |
| C | Dejarlo así y documentarlo | Sin cambio | Liquidaciones que se rehacen sin motivo y cambios que no se aplican con 2 períodos |

Con la opción A, `TC-HALLAZGO-D37-1` deja de dar 1011 (termina en OK sin hacer nada) y hay que retirarlo del escenario. RN-228-A y RN-228-B pasarían a la categoría "inalcanzable" de la guía.

## Observación menor

`PRC_CALCULAR_DIAS_PERIODO` (línea 1550) devuelve la regla `RN-220-A` en las dos rutas que evalúan el mensaje de `FU_RESTA_MES30`. En el caso `TC-RN-220-B-1` (solicitud retirada) el código 1018 es correcto pero la regla dice `RN-220-A`. Solo afecta la trazabilidad.

## Qué hace falta para aplicar

La aprobación de `jidiaz` como `DA-26` en `decisiones_aprobador.md`. Después se edita el `.pkb` de la corrida, se respalda el objeto de la base en `respaldos_bd/` y se recompila con `--fase compilar --reemplazar`.
