# Propuesta D-41: la liquidación guarda el valor mensual en vez del diario (`PKG_LQDCN_SNSTROS`, 2026-12-17)

**Estado: aplicado como DA-28 el 2026-12-17 (`jidiaz`).** Cuerpo `VALID` con traza (DDL 2026-12-17 10:03:56), regresión 13 de 13 OK, `verify` sin traza con el hallazgo de la línea base y snapshot de la línea base tomado. Ensayo con ROLLBACK del alta de 12002319 (sucursal 6811, tarifa `M`, mora 2026-10-30): la liquidación guarda 85.000 en el canon (2.550.000 / 30) y 13.466,67 en la cuota (404.000 / 30), los dos del oráculo; nada quedó tras el ROLLBACK. Las liquidaciones ya escritas de 2026101517 a 2026101529 siguen con el valor mensual.

Lo encontró la preparación de cambiar seguro con aviso de aumento (RN-NEW-13, RN-214-A) sobre los siniestros propios 2026101524 y 2026101525. No se corrió ningún caso con COMMIT: la corrección de liquidaciones habría trabajado sobre valores equivocados.

## Evidencia (solo SELECT, DEV, 2026-12-17)

`VLRES_LQDCION` del amparo 01 (`VLQ_VLOR` = `VLQ_VLOR_ORGNAL` en todas las filas generadas, origen `G`):

| Siniestro | Registrado por | Concepto | Asegurado mensual | `VLQ_VLOR` | Días |
|---|---|---|---|---|---|
| 2026101499 | la forma (900413736) | 01 | 870.000 | 29.000 (= 870.000 / 30) | 30 |
| 2026101500 | la forma (900413736) | 01 | 3.098.300 | 103.276,67 (= / 30) | 30 |
| 2026101503 | la forma (890202015) | 01 | 1.050.000 | 35.000 (= / 30) | 30 |
| 2026101517 | el paquete (QA_EXITO_CTRL) | 01 | 683.150 al alta | 683.150 | 60 |
| 2026101519 | el paquete | 01 | 1.390.000 | 1.390.000 | 60 |
| 2026101524 | el paquete | 01 | 1.150.000 | 1.150.000 y 1.200.000 | 30 y 30 |

Las 12 filas de la forma (2026101495, 2026101499 a 2026101504) guardan el valor diario. Las 25 del paquete (2026101517 a 2026101529) guardan el valor mensual, también en las de 60 días.

Todas tienen la misma tarifa: `TRFA_AMPROS_PRDCTO` da `TAP_TPO_TSA = 'M'` para el ramo 12, amparo 01, compañía 40 y póliza tipo `C` de sus sucursales (0513, 2501, 6612, 6811, 7610). 2026101503 (forma) y 2026101517 (paquete) son de la misma sucursal (6811, tarifa `M`): 35.000 contra 683.150. La diferencia es del paquete, no del dato.

La corrección de liquidaciones confirma que el campo es diario. `PR_CORREGIR_LIQUIDACION` de la base y RN-214-A calculan `NUEVO_VALOR / 30 - VLQ_VLOR_ORGNAL`. En la solicitud 11794588 (canon 1.387.320) la forma dejó `VLQ_VLOR_ORGNAL` = 44.000 (1.320.000 / 30) y una adicional `A` de 2.244 = 1.387.320 / 30 − 44.000.

## Causa

- La forma, con tarifa `M`, divide el valor en la misma variable que después inserta: `MENOR_VLOR := MENOR_VLOR / 30` y luego `INSERTA_CONCEPTO_LIQUIDACION(..., MENOR_VLOR, MENOR_VLOR, 'G', ...)`. Así lo hace en `PR_ENVIA_LIQUIDACION` (`sources/pack/093_program_unit__PR_ENVIA_LIQUIDACION.pl`, líneas 60, 180, 312 y 481) y en `PR_CAMBIA_LIQUIDACION` (`098_program_unit__PR_CAMBIA_LIQUIDACION.pl`, líneas 77, 125, 181 y 237). Es RN-219-A.
- El paquete separó las dos cosas. `PRC_APLICAR_TARIFA_PERIODO` deja el valor diario en `P_CTX.VLOR_DIARIO1` y `VLOR_DIARIO2`, y mantiene `MENOR_VLOR1` y `MENOR_VLOR2` mensuales. `PRC_INSERTAR_LIQUIDACION` manda `MENOR_VLOR1` y `MENOR_VLOR2`. `VLOR_DIARIO1` y `VLOR_DIARIO2` se asignan y nadie los lee.
- `design.json` (`PRC_INSERTAR_LIQUIDACION`) dice "MENOR_VLOR, MENOR_VLOR" sin decir que con tarifa `M` es el valor ya dividido. El defecto entró en el diseño y la generación lo copió.

## Corrección propuesta

En `PRC_INSERTAR_LIQUIDACION`, enviar el valor que la forma inserta:

```sql
V_VLOR := P_CTX.VLOR_DIARIO1;   -- periodo 1 (antes MENOR_VLOR1)
V_VLOR := P_CTX.VLOR_DIARIO2;   -- periodo 2 (antes MENOR_VLOR2)
```

`PRC_APLICAR_TARIFA_PERIODO` ya llena `VLOR_DIARIO` con `MENOR / 30` en tarifa `M` y con `MENOR` en tarifa `U` (sin dividir, RN-219-B). La condición `NVL(V_VLOR, 0) > 0` sigue igual: el signo no cambia al dividir.

Con una tarifa distinta de `M` y `U`, `PRC_APLICAR_TARIFA_PERIODO` sale sin llenar `VLOR_DIARIO`, y la forma inserta `MENOR_VLOR` sin dividir. En DEV existe ese caso: sucursal 2501 con póliza tipo `I` tiene tarifa `A`. Para conservarlo, la corrección completa es:

```sql
V_VLOR := NVL(P_CTX.VLOR_DIARIO1, P_CTX.MENOR_VLOR1);   -- periodo 1
V_VLOR := NVL(P_CTX.VLOR_DIARIO2, P_CTX.MENOR_VLOR2);   -- periodo 2
```

Hay que confirmar en la revisión que `VLOR_DIARIO1` y `VLOR_DIARIO2` quedan nulos al empezar cada operación (contexto nuevo) y no arrastran un valor de otra llamada.

Y en `design.json`, la descripción de `PRC_INSERTAR_LIQUIDACION`: "valor diario del periodo (`VLOR_DIARIO`, RN-219-A) como VLOR y VLOR_ORGNAL".

## Alcance del efecto

- **Operaciones afectadas:** generar liquidación (`PRC_GENERAR_LIQUIDACION`, la que llama el alta de registro) y cambiar liquidación (`PRC_CAMBIAR_LIQUIDACION`). La deuda y los pagos que se calculan desde `VLRES_LQDCION` por los triggers quedarían 30 veces mayores (no medido).
- **Pruebas:** la regresión (13 casos) y los ensayos de `ensayos_liquidacion.json` comparan filas nuevas y quitadas, no el valor de `VLQ_VLOR`. Por eso no lo vieron. Al aplicar la corrección hay que agregar la comprobación del valor diario en los ensayos de generar y cambiar.
- **Evidencias ya registradas:** revisar las de RN-219-A, RN-225 y las de generar y cambiar liquidación de `evidencias_exito.json` que afirmen un valor. Las que solo afirman filas siguen valiendo.
- **Datos de DEV:** las liquidaciones de los siniestros propios 2026101517 a 2026101529 quedaron con valor mensual. No se corrigen desde la fábrica. Si se aprueba, se propone un borrador para el DBA o dejar esos siniestros fuera de las pruebas de valores.
- **Cambiar seguro con aumento (RN-NEW-13, RN-214-A, RN-213, RN-NEW-04):** queda detenido. Sobre 2026101524, con avisado 1.200.000, la adicional sería 1.200.000 / 30 − 1.150.000 = −1.110.000 por día. Con la corrección y un siniestro nuevo, la misma prueba daría 40.000 − 38.333,33 = 1.666,67.

## Qué comprobar si se aprueba

1. Receta de la corrida de liquidación (respaldo, reemplazo en el `.pkb` sin traza y en `design.json`, DA, caché, Gate 2 con `--aceptar-hallazgos`, traza, comparación con la base, compilación), 13 de 13 pruebas y `verify`.
2. Ensayo con ROLLBACK de un alta de registro con riesgo vigente (`tools/medir_alta_vigente.py`): `VLQ_VLOR` debe ser el asegurado mensual / 30.
3. Siniestros nuevos con aviso `A` (repetir la campaña `altas_aumento` con otras solicitudes) y, sobre ellos, cambiar seguro del canon 01 con fotos para RN-NEW-13, RN-214-A y RN-NEW-04.
