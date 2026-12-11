# Resultado: 5 altas con COMMIT en DEV (2026-12-03)

Ejecutadas por la persona desde Postman (colección `PKG_RGSTRO_SNSTROS_API.lote_commit.postman_collection.json`, requests L1 a L5, `p_confirmar S`, usuario `QA_EXITO_CTRL`).
Verificadas por la fábrica con lecturas (consultas de `trazabilidad_lote_commit.sql` y `trazar_exito_controlado.py verificar`). La fábrica no escribió nada.
Plan: `PLAN_5_ALTAS_COMMIT.md`. Línea base: 10:13:55. Mora 2026-11-23, aviso 2026-12-03. Referencia anterior: `../REFERENCIA_ALTA_2026101488.md`.

## 1. Resumen

**5 de 5 con código 0, "Siniestro registrado"**, todos confirmados. Los números salen consecutivos (2026101490 a 2026101494) y coinciden con el consecutivo del ramo 12
(`NMRCION_SNSTROS.NMS_ULTMO_SNSTRO_ASGNDO = 2026101494`). Antes de la primera alta quedaban 0 filas autónomas de los ensayos (limpieza hecha por la persona).

| Orden | Solicitud | Suc. | Siniestro | Hora del alta | Avisado | Conceptos | Arrendatarios | Deuda remota (`SECUENCIA_DEUDA`) |
|---|---|---|---|---|---:|---|---:|---|
| L1 | 11712225 | 6811 | 2026101490 | 10:42:12 | 5.474.000 | RE01 5.474.000 | 2 | 1717322 |
| L2 | 11520574 | 0814 | 2026101491 | 10:56:50 | 6.324.600 | RE01 4.834.600 y RE02 1.490.000 | 3 | 1717323 |
| L3 | 4616379 | 6612 | 2026101492 | 11:09:51 | 13.327.698 | RE01 13.327.698 | 6 | 1717324 |
| L4 | 923872 | 2501 | 2026101493 | 11:14:39 | 9.162.250 | RE01 9.162.250 | 3 | 1717325 |
| L5 | 6589366 | 0513 | 2026101494 | 11:20:04 | 2.000 | RE01 2.000 | 2 | 1717326 |

Estado de los 5 avisos: `SNA_ESTDO_SNSTRO = 01`, `SNA_ESTDO_PGO = 00`. Deuda remota: `ESTADO_SINIESTRO 01`, `ESTADO_PAGO 00`, `ULTIMA_MORA S`.
Para cada aviso, el avisado es la suma de sus conceptos (en L2, 4.834.600 + 1.490.000 = 6.324.600).

## 2. CRUD medido por solicitud (INSERT, salvo donde se indica)

| Tabla | L1 | L2 | L3 | L4 | L5 | Operación |
|---|---:|---:|---:|---:|---:|---|
| `DDAS_VGNTES_ARRNDMNTOS` | 1 | 1 | 1 | 1 | 1 | INSERT (`PRC_INSERTAR_DEUDA`) |
| `AVSOS_SNSTROS` | 1 | 1 | 1 | 1 | 1 | INSERT (`PRC_INSERTAR_AVISO`), luego UPDATE por la distribución de cobranza |
| `AMPROS_SNSTROS` | 1 | 1 | 1 | 1 | 1 | INSERT |
| `VLRES_SNSTROS` | 1 | 2 | 1 | 1 | 1 | INSERT, 1 por concepto |
| `VLRES_DDAS` | 1 | 2 | 1 | 1 | 1 | INSERT, 1 por concepto |
| `DDAS_ARRNDTRIOS` | 2 | 3 | 6 | 3 | 2 | INSERT, 1 por arrendatario |
| `SNSTROS_NUEVOS` | 1 | 1 | 1 | 1 | 1 | INSERT |
| `NMRCION_SNSTROS` | | | | | | UPDATE: 2026101489 → 2026101494 |
| `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS` | 1 | 1 | 1 | 1 | 1 | INSERT por trigger (cola del CRM) |
| `MIG_VLRES_SNSTROS` | 1 | 2 | 1 | 1 | 1 | INSERT por trigger |
| `DEUDAS_CLIENTES` (remota) | 1 | 1 | 1 | 1 | 1 | INSERT por trigger |
| `DEUDORES` (remota) | 2 | 3 | 6 | 3 | 2 | INSERT, igual a los arrendatarios |
| `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | 1 | 1 | 1 | 1 | 1 | INSERT y UPDATE (RN-155) |
| `CO532_AUD_DIST` (por siniestro) | 25 | 33 | 35 | 23 | 21 | 1 fila autónoma "DATOS ALISTAMIENTO" + las de la distribución, que varían con las reglas evaluadas (ver 3) |
| `MVNTOS_RSRVA`, `INTRFAZ_CNTBLE`, `LQDCNES*`, `DIRECCIONES`, `SLCTDES_ENVIAR_AREAS` | 0 | 0 | 0 | 0 | 0 | Sin reserva, contabilidad, liquidación ni dirección nueva |

Todo igual al ensayo con ROLLBACK del mismo día y a la referencia 2026101488. `MIG_VLRES_DDAS` no se contó por siniestro en esta pasada;
el informe de L1 (`verificar_lote_alta_11712225.md`) muestra 1 fila.

## 3. Cobranza (bitácora autónoma y distribución)

En cada alta, `CO532_PK_INTEGRACION_SAI` escribe 1 fila "DATOS ALISTAMIENTO" (paso 99) dentro de la transacción. Es la fila autónoma que antes obligó a limpiar
los ensayos; ahora es **legítima**, porque el siniestro existe. Entre 20 segundos y 2 minutos después, la distribución recorre sus pasos (Inicio, Principal, Datos Siniestro,
Identifica Regla, Valida Gestores, Exclusiones, Asignación, Actualiza siniestro, Inserta detalle histórico) y termina en `EXITOSO` (paso 10) en los 5 siniestros
(1 fila `EXITOSO` y 1 "DATOS ALISTAMIENTO" cada uno). `CO532_AUD_INTEGR_SINIESTRO_SAI` quedó con 0 errores: el `ORA-04092` solo aparece al actualizar un aviso ya creado (anulación o borrado).
La distribución actualizó los 5 avisos a las 10:43:12, 10:58:11, 11:10:11, 11:16:10 y 11:22:10 (usuario `ADMSISA`).

## 4. Hallazgos

1. **5 de 5 en la rama "retirada sin estudio, colectiva".** Con las 10 solicitudes del ensayo (10 de 10), la rama es estable en 6 sucursales, de 2 a 6 arrendatarios y 1 o 2 conceptos.
2. **Los ensayos predijeron el resultado.** Las filas medidas en el ensayo con ROLLBACK (por tabla y por solicitud) son las del COMMIT. El ensayo sirve como control previo.
3. **El consecutivo se comporta como se esperaba.** Los 5 números consecutivos confirman que ningún otro usuario dio altas del ramo 12 durante el lote (el 2026101489 pertenece a otra solicitud, 11587309, de otro usuario).
4. **Flashback caduca (nuevo).** Una hora y media después de la línea base, `verificar` falla con `ORA-01555` (undo insuficiente) en las tablas leídas con `AS OF TIMESTAMP` para 4 de las 5 solicitudes.
   Las tablas con filtro por solicitud y mora (deuda, aviso, amparo, valores de deuda, arrendatarios) y las remotas (se comparan con `base_<solicitud>.json`) sí se midieron.
   Para el resto se usó el conteo por siniestro de `trazabilidad_lote_commit.sql`. Regla práctica: **verifica con Flashback dentro de la primera hora**; después, cuenta por siniestro.
5. **`CO532_AUD_DIST` en `verificar` no atribuye por solicitud.** El informe muestra 60 filas (el tope) porque filtra por fecha, con otros usuarios incluidos. Usa la consulta 7 (por siniestro): 25, 33, 35, 23 y 21 filas.
6. **La alta de 6589366 avisa 2.000.** Es un valor real del recibo a la mora de esa solicitud, no un error. Sirve de caso de monto pequeño.

## 5. Estado final y limpieza

- 5 siniestros reales en DEV, estado 01, a nombre de `QA_EXITO_CTRL`. **No hay limpieza pendiente** de bitácoras de ensayo (consulta 0 = 0).
- No se puede deshacer un COMMIT borrando filas. Para devolverlos al estado inicial se anulan con `PRC_ANULAR_SINIESTRO_API` (E4): estado 06/02, deuda 04, remota 06/02. Esa anulación
  provocará el `ORA-04092` benigno de `CO532_TR_SINCRONIZA_SINIESTRO` (ya informado en la referencia 2026101488, sección 9.3).
- Pendiente de la persona: informar el `ORA-04092` al dueño de `CO532` y decidir si anula los 5 siniestros o los deja como evidencia.
