# BORRADOR para la persona aprobadora: decisiones del Gate 1 (IDVLCIONCNTRTOS, F2 y F3)

Estado: borrador. No es `decisiones_aprobador.md`; la persona decide y lo pasa allí. La numeración DA empieza en 01 porque esta forma no tiene decisiones previas. Cifras y listas salen de `PREPARACION_GATE1.md` (herramienta `tools/preparar_revision_gate1.py`).

## Antes de aprobar: lo que falta en la corrida

- `diccionario` y `objetos_bd` no se han ejecutado. Sin `db_dictionary.json` no se pueden contrastar las columnas de las reglas, y sin `OBJETOS_BD.md` no se ven los triggers ni los COMMIT de `PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION`. La guía del aprobador pide ambos antes del Gate 1. Comandos: `--fase diccionario` (skill `oracle-dictionary-runner`) y `--fase objetos_bd`.
- `AMPROS_PRDCTO` aparece en reglas (R-G1-031) y no figura en `OPERACIONES_BD.md`. Es de lectura (unión de amparos), así que probablemente es normal; confirmarlo con `INVENTARIO_TABLAS_TRIGGERS.md`.
- `locate` avisó de semillas sin coincidencia (bloques `AMS`, `ARR_RET`, `ARR_VIG`, `DVA`, `VSN`; items `TOOLBAR.ANULAR`, `TOOLBAR.ARRENDATARIOS`, `TOOLBAR.DESOCUPA`). Cobertura del catálogo: 16 de 16 RN con regla, así que no se perdió ningún RN del documento. Aun así conviene mirar `sources/semillas.json`.

## Qué mirar primero (en orden)

1. R-G1-049 y R-G1-069 (confianza baja). R-G1-069 describe un INSERT en `CNTRTOS_DVLVER` que la forma no hace: la forma solo llama a `PRC_DEVOLUCION`. Ver DA-04.
2. R-G1-001, R-G1-025, R-G1-058: códigos de estado (DA-01).
3. R-G1-055 y R-G1-056: defecto de la forma (DA-02).
4. R-G1-053 (descartada como "duplicada de R-G1-057"): el motivo es corto pero la cita es válida y R-G1-057 aplica. Basta confirmar.
5. R-G1-063, R-G1-064: confirmación del usuario convertida en parámetro `P_CONFIRMAR` (DA-03).
6. R-G1-037 / R-G1-039 / R-G1-070: la misma inicialización de fecha en tres reglas; confirmar que el diseño no la implemente tres veces.

### DA-01: significado de los códigos de estado del siniestro (BORRADOR)

**Evidencia** (`CG_REF_CODES`, dominio `ESTADO_SINIESTRO`, consultado en DEV el 2026-12-18): `03` Terminado, `04` Desistido, `05` Desocupado, `06` Anulado, `09` Objetado. Estado de pago (`ESTADO_SINIESPAGO`): `00` Nuevo, `02` Suspendido, `03` Objetado.

**Hallazgos:**
- La documentación funcional dice que el bloque excluye "terminados/desistidos", pero el WHERE excluye `06` (Anulado) y `09` (Objetado). Por eso los desistidos `04` sí se consultan (R-G1-001).
- R-G1-025 informa "El contrato se encuentra terminado" para `03` o `09`. `09` es Objetado y nunca llega por el WHERE: la rama es inalcanzable y el mensaje no le corresponde.
- R-G1-058 bloquea con "desistido o terminado" para `03`, `04`, `09`. `09` tampoco llega.

**Propuesta:** implementar el filtro como el código (excluir `06` y `09`). En R-G1-025 y R-G1-058 conservar solo `03` (y `04` en R-G1-058) y anotar `09` como inalcanzable, sin mensaje de "terminado". Corregir la documentación de la forma queda fuera del alcance de la fábrica.

### DA-02: defecto de la forma, el mensaje "El contrato ya ha sido devuelto" nunca se muestra (BORRADOR)

**Evidencia:** R-G1-055 (`fmt:L2485-L2500`). El `IF` que lanza el mensaje está dentro del bloque con `WHEN OTHERS`; `MOSTRAR_MENSAJE(..., TRUE)` levanta `FORM_TRIGGER_FAILURE`, que el `WHEN OTHERS` atrapa y reemplaza por "problemas procedimiento consultar devuelto". Además el catálogo del documento dice `DVA_ESTDO != '02'` y el código evalúa `= '02'`.

**Decisión pedida:** replicar (el usuario nunca ve el mensaje correcto) o corregir (rechazar con "El contrato ya ha sido devuelto" cuando `DVA_ESTDO = '02'` y el estado de pago no es `02`). **Recomendación:** corregir, con código de resultado propio, porque el comportamiento actual esconde una regla de negocio. Si se replica, R-G1-056 debe cubrir también `NO_DATA_FOUND` sin fila en `DDAS_VGNTES_ARRNDMNTOS`.

### DA-03: confirmaciones de pantalla como parámetro `P_CONFIRMAR` (BORRADOR)

**Evidencia:** R-G1-063 y R-G1-064 usan `SHOW_ALERT('MSG_PREGUNTA')`. La API no tiene diálogo: la regla adaptada exige `P_CONFIRMAR = TRUE` y, si es `FALSE`, rechaza sin escribir y devuelve la advertencia.

**Decisión pedida:** aceptar el patrón de dos pasos (consulta, luego ejecución con `P_CONFIRMAR = TRUE`). Es el mismo patrón que usan las demás corridas para la etapa de confirmación; confirmar que el consumidor del adapter puede enviarlo.

### DA-04: R-G1-069 describe un INSERT que la forma no ejecuta (BORRADOR)

**Evidencia:** R-G1-069 (confianza baja, `doc:L520-L540`) se deduce de los ítems del bloque `CND`. La forma solo llama a `PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION` (R-G1-066), y R-G1-049 indica que el bloque `CND` no tiene tabla base de escritura.

**Propuesta:** descartar R-G1-069 con el motivo "la escritura de `CNTRTOS_DVLVER` la hace `PRC_DEVOLUCION`; el paquete no inserta directo", y confirmar en `OBJETOS_BD.md` (tras `objetos_bd`) qué escribe esa rutina y quién hace el COMMIT. R-G1-066 hace `COMMIT` después de la llamada: el diseño debe tener un único punto de commit y anotar si `PRC_DEVOLUCION` confirma por su cuenta.

### DA-05: nombre del paquete y alcance (BORRADOR)

Alcance `F2,F3` (consulta y devolución); quedan fuera F1 (inicialización), F4 (navegación) y F5 (consulta de suspensiones, ya cubierta por `ISSPNSIONPGOS_CNSLTA`). Paquete `PKG_DVLCION_CNTRTOS`, verificado como inexistente en DEV el 2026-12-18. Cambiarlo después implica una corrida nueva.

## Ajustes propuestos para `ajustes_aprobador.json` (solo si se aprueban DA-01 y DA-04)

```json
{
  "R-G1-069": {
    "modo_aplicacion": "descartada",
    "aplica_a_paquete": false,
    "motivo": "La escritura de CNTRTOS_DVLVER la hace PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION (R-G1-066); el paquete no inserta directo. DA-04"
  }
}
```

Los cambios de DA-01 sobre R-G1-025 y R-G1-058 requieren editar `condicion` y `regla_api`; propongo el texto exacto cuando la persona confirme DA-01.
