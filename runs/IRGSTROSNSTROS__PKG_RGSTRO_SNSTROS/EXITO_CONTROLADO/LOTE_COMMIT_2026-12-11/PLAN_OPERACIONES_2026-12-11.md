# Plan: borrar concepto y anular con COMMIT en DEV (2026-12-11)

Estado: **ejecutado el 2026-12-11 (O1 10:57:17, O2 10:57:28) y verificado. Ver `RESULTADO_OPERACIONES_2026-12-11.md`.** Texto original: preparado, sin ejecutar ninguna escritura. Las operaciones las ejecuta la persona por el adapter (Postman). La fábrica solo lee y verifica.
Paso 0 (aprobaciones de F0) aprobado por la persona en esta sesión con el usuario `jidiaz`, igual que el lote de altas del mismo día.

## 1. Las 2 operaciones

| Request | Operación | Solicitud | Siniestro | Mora | Parámetros | Resultado del ensayo con ROLLBACK |
|---|---|---|---|---|---|---|
| O1 | `PRC_BORRAR_CONCEPTO_API` | 11520574 | 2026101491 (alta del 2026-12-03, RE01 y RE02) | 2026-11-23 | `p_cdgo_ampro 01`, `p_cncpto_vlor RE02` | 0, "Concepto borrado" |
| O2 | `PRC_ANULAR_SINIESTRO_API` | 5063598 | 2026101508 (alta L3 de hoy) | 2026-12-01 | — | 0, "El siniestro ha sido anulado" |

Los dos siniestros son de `QA_EXITO_CTRL`. En ambos ensayos la segunda sesión no vio filas y el ROLLBACK restauró todo.

Lo que cambia cada operación (medido en el ensayo):

| Tabla | O1 borrar RE02 | O2 anular |
|---|---|---|
| `AVSOS_SNSTROS` | 1 modificada (totales) | 1 modificada (estado) |
| `AMPROS_SNSTROS` | 1 modificada | — |
| `VLRES_SNSTROS`, `VLRES_DDAS` | 1 borrada c/u (RE02) | — |
| `HSTRCO_VLRES_SNSTROS`, `VLRES_DDAS_IMG` | 1 nueva c/u (historia del borrado) | — |
| `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` | 1 borrada c/u | — |
| `DDAS_VGNTES_ARRNDMNTOS` | — | 1 modificada (deuda anulada) |
| `ESTDOS_SNSTROS`, `ESTDOS_DDAS_VGNTES` | — | 1 nueva c/u |
| `DEUDAS_CLIENTES` (remota) | — | 1 modificada |
| `CO532_AUD_INTEGR_SINIESTRO_SAI` | 1 (autónoma, error ORA-04092 del trigger CO532) | 1 (igual) |

`CO532_AUD_INTEGR_SINIESTRO_SAI` recibe 1 fila autónoma por cada UPDATE del aviso: es el error conocido `ORA-04092` de `CO532_TR_SINCRONIZA_SINIESTRO` (sistema existente, no se corrige desde la fábrica). Lleva el número de un siniestro real, así que no se hereda.

## 2. Orden

1. **Línea base (hecha, 10:53):** `../base_11520574.json` (siniestro 2026101491) y `../base_5063598.json` (siniestro 2026101508). Copias de las bases anteriores: `base_11520574_20261203.json` y `base_5063598_antes_alta_20261211.json`.
2. **Postman (la persona):** colección `PKG_RGSTRO_SNSTROS_API.operaciones_commit_2026-12-11.postman_collection.json`, environment DEV con `habilitarEscritura = SI`. Corre O1 y después O2. Cada request se marca como hecha (`hechoBorrar2026101491`, `hechoAnular2026101508`) y no se repite. Validada con `node tools/validar_coleccion_lote.js`.
3. **Verificación (la fábrica, solo lectura):** `verificar` por siniestro dentro de la primera hora y conteos de las remotas contra la base.

## 3. Lo que no entra en este lote

- **Modificación de valores:** el ensayo sobre 2026101506 rechaza siempre con 1022 (RN-NEW-94). Es el defecto D-20 (ver `../../PROPUESTA_correcciones_pruebas_2026-12-11.md`): en una modificación sin cambio de mora el amparo del contexto queda nulo y el `UPDATE` del concepto no encuentra la fila.
- **Cambio de fecha de mora:** D-19 (ORA-02292, `SNA_DVA_FK` no diferible).
- **Borrar el único concepto:** rechaza con 1036 (RN-NEW-104), como corresponde. Medido en 2026101507.

## 4. Qué avanza en los datos de prueba

- Primer borrado de concepto con COMMIT sobre un siniestro de dos conceptos de una solicitud con 3 arrendatarios.
- Primera anulación con COMMIT de un siniestro de carga automática creado el mismo día (ciclo alta → anulación completo sobre datos propios).
