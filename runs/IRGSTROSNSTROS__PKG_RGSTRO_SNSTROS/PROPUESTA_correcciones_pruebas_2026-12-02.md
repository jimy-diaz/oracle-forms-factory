> **Estado (2026-12-02, mismo día):** `jidiaz` aprobó D-3, D-4 y D-5 como **DA-29** (`decisiones_aprobador.md`). Están aplicados en el diseño, en `output/parts` y en el `.pkb`, y el paquete está recompilado en dev. Las pruebas de regresión (`TC-HALLAZGO-D3`, `D4` y `D5`) pasan, y el escenario completo quedó en 49 de 49 OK. **D-6 sigue abierto** (decisión de negocio). El texto de abajo se conserva como estaba al proponer.
>
> Hallazgo de la aplicación: al corregir D-4 se destapó RN-236. La solicitud 6341511 está estudiada y sin seguro, así que el alta exige la dirección del inmueble (1033). `TC-RN-032-1` se retiró del escenario: con RN-032 al final de la validación, un alta con valores en cero que no rechazara llegaría a escribir y a confirmar.

# Propuesta de corrección: defecto D-3 de `PKG_RGSTRO_SNSTROS` (2026-12-02)

Borrador para la persona aprobadora. No se cambió el paquete ni el diseño. Lo encontró la ejecución de `PRC_CONSULTAR_SOLICITUD` en dev (`escenario_pruebas.json`, caso `TC-HALLAZGO-D3`).

## Síntoma

Una solicitud cuya carga automática produce **un solo concepto** devuelve `1022` ("El concepto no esta cargado", regla `RN-NEW-72`) en vez de `0`.

- Solicitud 7496371 (póliza colectiva 13327, sucursal 513, riesgo vigente desde 2025-07-01): `CONCEPTOS` queda con 1 elemento y el código es 1022.
- Solicitudes 6470728 y 6971194: cargan 2 conceptos o más y devuelven 0.

El mismo camino lo usa el alta de `PRC_REGISTRAR_SINIESTRO` con amparo básico y sin conceptos informados. Allí el síntoma sería el mismo rechazo 1022 en vez de registrar.

## Causa (leída en el `.pkb`, sin ejecutar nada más)

- `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` (línea 6729) llama a `PRC_RECALCULAR_CONCEPTO_UNICO` cuando `P_CTX.CONCEPTOS.COUNT = 1`.
- `PRC_RECALCULAR_CONCEPTO_UNICO` toma el concepto de `P_CTX.IDX_CONCEPTO` (línea 4389) y rechaza con 1022 si `NOT P_CTX.CONCEPTOS.EXISTS(V_IDX)` (línea 4397).
- `T_CONTEXTO.IDX_CONCEPTO` vale 0 por defecto (línea 180) y los conceptos se indexan desde 1.
- Solo la captura manual (línea 6818) y los recortes asignan `IDX_CONCEPTO`. La carga automática no lo hace, así que llega con 0.

## Corrección propuesta

En `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`, antes de llamar a `PRC_RECALCULAR_CONCEPTO_UNICO`, apuntar el índice al único concepto:

```sql
IF P_CTX.CONCEPTOS.COUNT = 1 THEN
  P_CTX.IDX_CONCEPTO := P_CTX.CONCEPTOS.FIRST;
  PRC_RECALCULAR_CONCEPTO_UNICO(P_ENTRADA, P_CTX, P_RES);
END IF;
```

## Para decidir

- Si la persona aprueba, seguir los pasos de la skill `factory-rule-tests` ("Para no perder la corrección..."): decisión `DA-xx` en `decisiones_aprobador.md`, cambio en `design.json` y en `output/parts/sec_N.sql`, caché, nuevo Gate 2, `generate --sobrescribir-manual`, recompilar y repetir las pruebas.
- Confirmar con negocio que recalcular el concepto único en la carga automática es lo que hace la forma (`PR_VALIDA_CONCEPTO` se dispara por concepto manual). Si la forma no lo recalcula en la carga automática, la corrección correcta es no llamarlo, no fijar el índice.
- Prueba de regresión: `TC-HALLAZGO-D3` debe pasar de FALLA a OK.

## Reglas que esta ejecución no pudo probar en dev

| Regla | Motivo |
|---|---|
| RN-018 (5004, póliza de desempleo) | `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` es un esqueleto: la consulta del estado está comentada y siempre devuelve `N`. Ninguna solicitud puede dar 5004 |
| RN-019 (5005, periodo de carencia) | Solo da `S` si hay una póliza en `PD_DETALLE_POLIZAS` y `PD_COTIZACIONES` con `COT_SOL_ARR`; en dev esa consulta no devuelve filas |
| RN-067 (5017, inmueble ya desocupado) | Exige un usuario con permiso sobre `IDSCPCION` (368 usuarios lo tienen, ninguno de prueba) y una solicitud con `DVA_FCHA_DSCPCION`. Hay solicitudes con fecha (por ejemplo 553188), falta el usuario. Lo decide la persona |
| RN-NEW-53 (5011, sin dirección de estudio) | Las solicitudes sin dirección tipo E de las muestras no tienen riesgo vigente y devuelven 1035 antes |

---

# Defectos D-4, D-5 y D-6 del registro (2026-12-02, segunda parte)

Los encontraron los casos `TC-HALLAZGO-D4` y `TC-HALLAZGO-D5` de `PRC_REGISTRAR_SINIESTRO` y la consulta de `AMPROS_PRDCTO`. Ningún caso llegó a escribir (vigilancia en 0). No se cambió el paquete.

## D-4: el alta siempre se rechaza con 1031 (RN-032)

**Síntoma.** Un alta (sin número de siniestro) en la solicitud 6341511 con mora HOY-10 y un concepto con valores distintos de cero devuelve 1031 ("No Puede Crear un Siniestro con Valores en Cero"). Se esperaba que siguiera hasta la validación de conceptos (donde un concepto ZZ inexistente rechaza con 1022). Se comprobó con conceptos manuales de 1.000.000 y de 1.200.000 en cuatro casos. No se ejecutó un alta con carga automática de conceptos, porque si pasara esta validación seguiría hasta escribir y confirmar; la lectura del código indica que el resultado sería el mismo.

**Causa.**
- `PRC_ORQ_VALIDAR_CABECERA_ALTA` llama a `PRC_VALIDAR_VALORES_AVISO` (línea 6741 y siguientes) antes de cargar los conceptos.
- `PRC_VALIDAR_VALORES_AVISO` rechaza si `P_CTX.SNA_VLOR_AVSDO` y `P_CTX.SNA_VLOR_CNSTTDO` valen cero y el modo es `A`.
- Esas dos variables se llenan después, en la carga y el cálculo de conceptos (líneas 2661, 3653, 3771 y siguientes). En el momento de la validación siempre valen cero.

**Efecto.** El alta de un siniestro nuevo no puede completarse por la API. La regla RN-032 solo debe aplicar con los totales ya calculados (en la forma corre en el `PRE-INSERT` de `SNA`).

**Corrección propuesta.** Mover la llamada a `PRC_VALIDAR_VALORES_AVISO` al final de `PRC_ORQ_VALIDAR_CONCEPTOS`, después de `PRC_CALCULAR_ACUMULADOS_CONCEPTOS`, y retirarla de `PRC_ORQ_VALIDAR_CABECERA_ALTA`. La prueba `TC-RN-032-1` (1031) y las demás de alta que hoy pasan por 1031 deben ajustarse: con valores en cero siguen rechazando, pero ahora después de validar los conceptos. Regresión: `TC-HALLAZGO-D4` pasa de FALLA a OK.

**Nota.** Las pruebas del 2026-12-01 usaron RN-032 como camino de rechazo del alta. Quedan válidas, pero ocultan este defecto.

## D-5: un concepto manual 01 o 02 devuelve 9999 con ORA-06502

**Síntoma.** Modificación del siniestro 2026101484 con el concepto `01` (válido) devuelve 9999. La traza dice `EXCEPCION: -6502 ORA-06502: PL/SQL: numeric or value error`.

**Causa.**
- `T_CONCEPTO_CTX.VLOR_BSE` está declarado `NUMBER` (línea 34).
- `PRC_VALIDAR_CONCEPTO_PRODUCTO` hace `SELECT VPR_VLOR_BSE INTO V_CONCEPTO.VLOR_BSE` (línea 2382).
- La columna `VPR_VLOR_BSE` es `VARCHAR2(4)` y guarda el código del concepto de recuperación mensual: `RM01` para el 01, `RM02` para el 02, y `RM03` a `RM06`, `RE15` y `RECP` para otros. Convertir `RM01` a número falla.
- El resto del paquete usa ese valor como código: `VSN_CNCPTO_VLOR = V_CON.VLOR_BSE` (línea 5934) y el `INSERT` de la línea 5945.

**Efecto.** Ningún concepto con base de recuperación (01 a 06, 15, 16 y 32) se puede capturar a mano: ni en alta, ni en modificación, ni en amparos adicionales. Es el mismo tipo de defecto que el de `T_CONTEXTO.CNC_VLOR_BSE` de liquidación.

**Corrección propuesta.** Declarar `VLOR_BSE VARCHAR2(4)` (o `VLRES_PRDCTO.VPR_VLOR_BSE%TYPE`) en `T_CONCEPTO_CTX`. Regresión: `TC-HALLAZGO-D5` pasa de FALLA a OK. Después de corregir, repetir `TC-RN-NEW-103-1`, `TC-RN-089-1` y `TC-RN-091-B-1` con el concepto 01 en lugar de RE03.

**Cómo se evitó el defecto en las pruebas.** Los tres casos de reglas de concepto usan `RE03` (recuperación del amparo 01 con `VPR_VLOR_BSE` nulo).

**Un control que lo habría encontrado:** el control "Tamaño de campos" de `verify` compara cadenas contra columnas pero no un `NUMBER` contra una columna `VARCHAR2`. Se sugiere extenderlo a tipos distintos.

## D-6: los amparos 06 a 13 vigentes se rechazan con 1001

**Síntoma.** `FUN_ES_AMPARO_ADICIONAL` solo reconoce 02, 03, 04 y 05 (línea 316). Cualquier otro amparo distinto de 01 devuelve 1001 ("El codigo de amparo informado no es valido") en `PRC_VALIDAR_ENTRADA_REGISTRO`.

**Datos.** `AMPROS_PRDCTO` del ramo 12:

| Amparo | Tipo | Estado |
|---|---|---|
| 01 | B (básico) | V |
| 02, 03 | A (adicional) | **R (retirados)** |
| 04 a 13 | A (adicional) | **V (vigentes)** |

Hay siniestros en dev con amparos como el 08 (164.119 riesgos lo usan según la documentación de negocio). La forma solo nombra el 04 y el 05 (interpretación: el producto agregó el resto después y nadie actualizó la lista).

**Decisión de negocio.** Confirmar si el registro de siniestros debe aceptar los amparos 06 a 13. Si es así, la validación debería consultar `AMPROS_PRDCTO` (tipo A y estado V) en lugar de una lista fija. Los códigos 02 y 03 se rechazan con 1019 correctamente porque están en estado R.

## Reglas del registro que siguen sin probarse

| Regla | Motivo |
|---|---|
| Camino feliz del alta, la modificación y el amparo adicional | La fase solo corre casos que esperan un rechazo; además escribe de verdad y no se sabe qué hace el adapter al terminar la llamada (la rutina de reserva no hace COMMIT; ver `EXITO_CONTROLADO/PLAN_CASO_EXITO_CONTROLADO.md`) |
| RN-236 (1033, dirección del inmueble) | Exige una solicitud estudiada sin seguro y sin dirección; con D-4 el alta no llega a esa validación de todos modos |
| RN-263-B (1020, amparo inexistente) | Con amparos 04 y 05 vigentes en el producto no se puede alcanzar |
| 1301 a 1309, 3001 a 3005 | Exigen que falle una escritura o una consulta |
| RN-018, RN-019 (desempleo y carencia) | Ver la primera parte de este documento |
