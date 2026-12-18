# Pedido 3: decisiones de la persona aprobadora (borrador, sin aprobar)

Fecha: 2026-12-17. Este archivo es una **propuesta**: `decisiones_aprobador.md` y los `gate*.approved.json` son de la persona aprobadora y la fábrica no los edita. Cada decisión se copia allí con su número DA cuando se tome.

## Resumen

| # | Tema | Casos | Qué se decide |
|---|---|---|---|
| 1 | Estado "Verificado por código" | 69 | Registrar la decisión ya tomada y su alcance |
| 2 | Casos de falla de base que no se pueden verificar | 22 | Qué hacer cuando el paquete no tiene una rama propia para el código del catálogo |
| 3 | `TC-RN-208-B-1`: 1101 en lugar de 0 | 1 | Aceptar 1101 o reclasificar |
| 4 | Defectos D-42 y D-37 | 2 | Aprobar la corrección propuesta |
| 5 | Lógica de pantalla e inalcanzables | 34 | Crear el estado "No aplica a la API" |
| 6 | Reglas de amparos adicionales (1020) | 3 | Revisar la condición con negocio |
| 7 | Rutinas vacías | 4 | Pedir la implementación a sus dueños |

## 1. Estado "Verificado por código" (decidido el 2026-12-17)

**Registrado como DA-41 en `decisiones_aprobador.md` de las dos corridas, aprobado por `jidiaz` el 2026-12-17.**

La persona autorizó el estado para los casos que esperan una falla de base. Queda así definido:

- **Qué es:** el caso espera una falla de la base (códigos 1111, 1112, 1204, 1301, 1308, 1309, 3001 a 3005 y similares) que no se puede provocar en DEV sin tocar datos ni objetos ajenos. Se **lee el código del paquete** (`output/<PAQUETE>.pkb`) con `tools/verificar_por_codigo.py` y se comprueba que: el código esperado es una constante del paquete, existe una rutina ligada a la regla del caso que lo asigna, la asignación está en un manejador o en la rutina que mapea el error, y esa rutina es alcanzable desde alguna operación pública del caso.
- **Qué no es:** una ejecución. No prueba que la base falle de esa manera; prueba que el paquete responde con ese código si falla. **No cuenta como caso ejecutado** en ninguna cifra de la guía, del `ESTADO.md` ni del plan.
- **Dónde se ve:** la guía QA lo muestra con la etiqueta "Verificado por código" (color informativo), una nota en la ficha del caso y una columna propia en el detalle por paquete. La evidencia de cada caso (rutina, línea, manejador, operaciones) está en `runs/<corrida>/verificaciones_codigo.json`.
- **Resultado de hoy:** 69 de 91 casos (56 de `PKG_RGSTRO_SNSTROS` y 13 de `PKG_LQDCN_SNSTROS`).
- **Riesgo de la lectura:** es estructural. Si el paquete cambia, hay que repetir `tools/verificar_por_codigo.py`; la evidencia lleva la fecha.

**Propuesta de redacción para `decisiones_aprobador.md`:** «DA-xx. Se acepta el estado "Verificado por código" para los casos de falla de base que no se pueden provocar en DEV, con el alcance de este pedido. No cuenta como ejecutado.»

## 2. Los 22 casos que no se pueden verificar por código

**Resuelto como DA-42 (opción a), aprobado por `jidiaz` el 2026-12-17.** Al revisar el código, 2 de los 22 no necesitaron ajuste (`TC-RN-105-B-1` y `TC-RN-210-B-1`: el código lo asigna una rutina que llama la de la regla). De los otros 20, 18 pasaron a 9999 y 2 a 3005. Los 22 quedan "Verificados por código". La tabla de abajo es el análisis original.

El verificador se niega a dar por verificado un caso si **ninguna rutina ligada a la regla asigna el código esperado**. En estos 22 el paquete no tiene una rama propia para ese código: si la base falla, responde con el código **genérico** (3005 o 9999) o con el **mapeado por familia** (1111 por clave duplicada). Ya se vio en un ensayo: la falla de `PRC_INSERTAR_AJUSTE_CANON_CUOTA` (RN-148) devolvió 1111 y no el 1309 del catálogo.

| Caso | Regla | Código del catálogo | Rutina ligada a la regla | Lo que asigna hoy |
|---|---|---|---|---|
| TC-RN-148-1 | RN-148 | 1309 | PRC_INSERTAR_AJUSTE_CANON_CUOTA | mapeo genérico |
| TC-RN-149-1 | RN-149 | 1309 | PRC_INSERTAR_AJUSTE_CANON_CUOTA | mapeo genérico |
| TC-RN-154-1 | RN-154 | 1309 | PRC_AJUSTAR_DEUDA_CANON_CUOTA | mapeo genérico |
| TC-RN-155-B-1 | RN-155-B | 1309 | PRC_COPIAR_RESPONSABLE_COBRO | 3005 y 1201 |
| TC-RN-173-A-1 | RN-173-A | 1309 | PRC_UPSERT_RECUPERACION_MENSUAL | 1001, 1029 y 1030 |
| TC-RN-173-B-1 | RN-173-B | 1309 | PRC_UPSERT_RECUPERACION_MENSUAL | 1001, 1029 y 1030 |
| TC-RN-174-A-1 | RN-174-A | 1309 | PRC_INSERTAR_AUMENTOS_CONCEPTO | 1001 y 1030 |
| TC-RN-175-1 | RN-175 | 1309 | PRC_INSERTAR_AUMENTOS_CONCEPTO | 1001 y 1030 |
| TC-RN-176-A-1 | RN-176-A | 1309 | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO | 1001 y 1030 |
| TC-RN-176-B-1 | RN-176-B | 1309 | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO | 1001 y 1030 |
| TC-RN-177-1 | RN-177 | 1309 | PRC_ACTUALIZAR_RECUPERACION_RM | 1001 |
| TC-RN-178-1 | RN-178 | 1309 | PRC_INSERTAR_VALORES_DEUDA_FALTANTES | mapeo genérico |
| TC-RN-179-1 | RN-179 | 1309 | PRC_REGISTRAR_SINIESTRO_NUEVO | mapeo genérico |
| TC-RN-180-1 | RN-180 | 1309 | PRC_REGISTRAR_SINIESTRO_NUEVO | mapeo genérico |
| TC-RN-NEW-99-1 | RN-NEW-99 | 1309 | PRC_RECONSTRUIR_DEUDA_VALORES | mapeo genérico |
| TC-RN-238-A-1 | RN-238-A | 1308 | PRC_INSERTAR_DIRECCION_RIESGO | 1203 |
| TC-RN-238-B-1 | RN-238-B | 1308 | PRC_INSERTAR_DIRECCION_RIESGO | 1203 |
| TC-RN-239-A-1 | RN-239-A | 1308 | PRC_CARGAR_ARRENDATARIOS_FALLBACK | mapeo genérico |
| TC-RN-105-B-1 | RN-105-B | 3005 | PRC_ORQ_PERSISTIR_CABECERA_ALTA | mapeo genérico |
| TC-RN-NEW-19-1 | RN-NEW-19 | 3005 | PRC_ORQ_CONSULTAR_CABECERA | mapeo genérico |
| TC-RN-150-1 | RN-150 | 1204 | PRC_VERIFICAR_AVISO_CREADO | 3005 |
| TC-RN-210-B-1 (liquidación) | RN-210-B | 1010 | PRC_ORQ_CORREGIR_LIQ_AUMENTO | mapeo genérico |

**Opciones:**

- **a) Corregir el catálogo.** El código esperado pasa al que el paquete devuelve hoy (3005, 9999 o el mapeado). Es el cambio más barato y deja el comportamiento actual como contrato; la regla de negocio sigue siendo "falla de base → error de persistencia".
- **b) Agregar la rama al paquete.** Un `PRC_SET_ERROR` con el código del catálogo en cada manejador. Es un cambio de código con DA, regresión de la suite de 101 casos y `verify`.
- **c) Dejarlos sin verificar.** Siguen en la plantilla como "falla de base" y no cuentan.

Recomendación: (a) para los 15 casos que hoy usan el mapeo genérico y (c) para el resto hasta decidir si el catálogo o el paquete tiene la razón. Esto es una recomendación, no una decisión.

## 3. `TC-RN-208-B-1`: 1101 en lugar de 0

**Resuelto como DA-43 (opción a), aprobado por `jidiaz` el 2026-12-17.** El caso espera 1101 y cuenta como ejecutado con la evidencia de CS-41.

La campaña con COMMIT del 2026-12-17 (caso CS-41, siniestro propio 2026101518) mostró que la rama de RN-208-B sí corre: con 1.000.000 por mes Operación devuelve el rechazo 14 (tipo I, no bloqueante), el paquete sigue y `PRC_NOVEDADES` aplica el aumento. El paquete responde **1101** (RN-097: todo aumento notifica) y el catálogo espera **0**. El 0 no es alcanzable con un aumento.

- **a)** Aceptar 1101 como resultado del caso y marcarlo ejecutado con la evidencia de CS-41.
- **b)** Reclasificar la evidencia al caso `TC-RN-097-1`, que ya está ejecutado, y dejar `TC-RN-208-B-1` sin marcar.

## 4. Defectos D-42 y D-37

**Aprobados por `jidiaz` el 2026-12-17 y aplicados el 2026-12-18 (recompilación autorizada, opción A para D-37).**
- **D-37 → DA-45, resuelto.** `PKG_LQDCN_SNSTROS` compilado `VALID` a las 09:52:24. Liquidación 11 de 11 OK y 13 de 13 ensayos con ROLLBACK OK (ENS-CAMBIAR-01 pasa por la comparación nueva). `TC-HALLAZGO-D37-1` ya da 0 y se retiró del escenario. `TC-RN-228-A-1` pasa a inalcanzable.
- **D-42 → DA-44 y D-43 → DA-46, resuelto.** DA-44 sola no actuaba, porque la rutina corregida corría antes de que se marcara `EXISTE` (D-43). DA-46, aprobada por `jidiaz` el 2026-12-18, compiló `VALID` a las 10:19:49. El ensayo con ROLLBACK de `TC-RN-092-B-1` deja el constituido igual al avisado, como la forma, y el caso queda ejecutado. Registro 104 de 104.

- **D-42** (`runs/IRGSTROSNSTROS__PKG_RGSTRO_SNSTROS/PROPUESTA_D42_aviso_aumento_constituido_2026-12-17.md`): con aviso A la modificación conserva el constituido digitado; la forma lo iguala al avisado. Corrección propuesta en `PRC_CALCULAR_TOTALES_CONCEPTO`. Desbloquea `TC-RN-092-B-1`.
- **D-37** (liquidación, propuesta existente en `runs/IRGSTROSNSTROS__PKG_LQDCN_SNSTROS/`): comparación del avisado mensual con el total previo. Desbloquea `TC-RN-228-A-1`.

Pedir: aprobar o rechazar cada una. Si se aprueba, la fábrica aplica la corrección con la receta de `factory-rule-tests`, corre la regresión y registra los casos.

## 5. "No aplica a la API": lógica de pantalla e inalcanzables

**Resuelto como DA-47, aprobado por `jidiaz` el 2026-12-18.** Son 36 casos (32 de registro y 4 de liquidación), en `no_aplica_api.json` de cada corrida, escrito por `tools/marcar_no_aplica_api.py`. Se suma `TC-RN-228-A-1`, que pasó a inalcanzable con DA-45. La guía los saca del total.

34 casos de la ola 6 no tienen un resultado observable en la API por diseño. Se propone un estado que **no cuenta ni como ejecutado ni como pendiente**, con su motivo visible:

- **Lógica de pantalla (15):** `TC-RN-053-1`, `TC-RN-NEW-26-1`, `TC-RN-NEW-31-1`, `TC-RN-NEW-32-1`, `TC-RN-NEW-62-1`, `TC-RN-NEW-66-1`, `TC-RN-NEW-88-1`, `TC-RN-075-C-1` y los siete casos de cambio de mora (`TC-RN-127-1`, `TC-RN-NEW-30-1`, `TC-RN-NEW-38-1`, `TC-RN-NEW-76-1`, `TC-RN-NEW-77-1`, `TC-RN-NEW-78-1`, `TC-RN-NEW-79-1`), que desde DA-37 rechazan con 1039.
- **Sin operación o sin salida (19):** `TC-RN-020-A-1`, `TC-RN-020-B-1`, `TC-RN-042-A-1`, `TC-RN-042-B-1`, `TC-RN-NEW-61-1` (borrado físico: la API solo anula), `TC-RN-122-1`, `TC-RN-NEW-44-1`, `TC-RN-NEW-45-1`, `TC-RN-NEW-52-1`, `TC-RN-NEW-57-1`, `TC-RN-268-1`, `TC-RN-NEW-03-1`, `TC-RN-NEW-33-1`, `TC-RN-235-A-1`, `TC-RN-235-B-1`, `TC-RN-235-C-1`, `TC-RN-206-1`, `TC-RN-207-1`, `TC-RN-228-B-1`.
- **Dato personal por DB link:** `TC-RN-NEW-12-1`.

Los cuatro `TC-RN-235-*` dependen además de Terceros (ver `04_OTROS_EQUIPOS.md`).

## 6. Reglas de amparos adicionales (1020)

`TC-RN-081-1`, `TC-RN-263-B-1` y `TC-RN-NEW-07-1` esperan 1020 con el motivo "el adicional solo admite amparos 02 a 05 y los vigentes 04 y 05 existen". Con la entrada actual la API acepta solo amparo nulo, 01, 04 y 05 (otro código da 1001). Pedir a negocio qué condición concreta produce 1020 en la forma, o si el caso corresponde a una validación que la API resuelve antes (1001).

## 7. Rutinas vacías

`PKG_SINIESTRO_DESEMPLEO` y las rutinas `PD_*` son esqueletos en DEV: bloquean `TC-RN-018-1`, `TC-RN-019-1`, `TC-RN-037-A-1`, `TC-RN-037-B-1` y `TC-RN-084-1`. Pedir al dueño que las implemente en DEV o que confirme que no se implementarán, para pasarlos a "No aplica".

## Qué hace la fábrica con cada respuesta

| Respuesta | Acción |
|---|---|
| 1 aceptado | Ya implementado: `tools/verificar_por_codigo.py`, estado en la guía, `ESTADO.md` y `CHANGELOG.md`. |
| 2a | Cambiar el esperado en el catálogo con nota `reclasificado` y repetir la verificación. |
| 2b | Propuesta de corrección por rutina, DA, regresión y repetir la verificación. |
| 3a o 3b | Registrar la evidencia o la reclasificación y regenerar la guía. |
| 4 | Aplicar la corrección, regresión de la suite, `verify`, registrar los casos. |
| 5 | Agregar el estado "No aplica a la API" a la guía y al plan (mismo mecanismo que "Verificado por código"). |
