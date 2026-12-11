# Resultado del lote de ramas (2026-12-03, 14:20 a 14:25)

Ejecutado con `tools/probar_altas_lote.py` sobre `lote_ramas_2026-12-03.json`: 9 ensayos con `p_confirmar N` y ROLLBACK, en DEV. Informe y log:
`../LOTE_ALTAS/INFORME_LOTE_20261203T142031.md` y `../LOTE_ALTAS/log_pruebas_altas.jsonl`. En todos, la segunda sesión no vio filas y el ROLLBACK devolvió el estado inicial.
Antes de correr se revalidaron las 9 solicitudes: sin aviso ni deuda para la mora 2026-11-23; consecutivo del ramo 12 en 2026101494.

## Resultado por caso

| # | Rama | Solicitud | Código | Regla | Esperado | Lectura |
|---|---|---|---:|---|---|---|
| 1 | A. Riesgo vigente | 6341511 | 1022 | RN-NEW-90 | sí | "El concepto no está permitido para el ramo y el amparo". D-8 reproducido: la carga automática trae 01 y 02 y la regla solo admite recuperaciones en solicitud no retirada |
| 2 | A. Riesgo vigente, un concepto | 7496371 | 1022 | RN-NEW-90 | sí | Igual. Confirma que DA-29 (D-3) ya no la detiene antes |
| 3 | B. Retirada con estudio | 11178721 | **0** | | sí | Registra. Advierte 5001 y 5020; sin 5012 ni dirección requerida. **D-7 corregido por DA-30 queda comprobado**: 2 conceptos, 2 arrendatarios, sin `DAR_PK` |
| 4 | C. Nunca asegurada, `01` digitado | 969696963 | 1031 | RN-032 | **no** (0) | **Defecto D-13**, ver abajo |
| 5 | D. `RE01` digitado válido | 11209572 | 1031 | RN-032 | **no** (0) | **Defecto D-13** |
| 6 | D. Concepto inexistente `ZZ` | 5853004 | 1022 | RN-121 | sí | "El Concepto No Existe" |
| 7 | D. Periodos en cero | 5063598 | 1030 | RN-NEW-103 | sí | "El número de periodos debe ser mayor que cero" |
| 8 | D. Valores en cero | 4706164 | 1031 | RN-032 | sí, pero no concluyente | Da 1031 por D-13, no por la regla; ver abajo |
| 9 | D. Aviso anterior a la mora | 11647355 | 1013 | RN-023 | descubierto | "La Fecha de Mora no Puede ser Mayor a la Fecha de Aviso" |

**Cumplen lo esperado: 6 de 9.** Los 3 restantes se explican por un solo defecto (D-13) y un caso descubierto (9).

## Reglas con rechazo comprobado (nuevas respecto de la corrida del 2026-12-02)

RN-NEW-90 (en 2 solicitudes con riesgo vigente), RN-121 y RN-NEW-103 en la rama retirada sin estudio, y RN-023 en el alta (antes solo probada en modo modificación sobre 6341511). RN-032 respondió, pero por el defecto.
La rama retirada con estudio llegó al final con el catálogo de reglas del alta sin rechazos.

## Hallazgo: D-13

Un concepto **digitado** de canon (`01`) o de recuperación (`RE01`, `RE02`) en el alta no suma a los totales del aviso y rechaza siempre con 1031. La carga automática no se ve afectada.
Causa, impacto y corrección propuesta (sin aplicar, con pregunta de negocio): `../../PROPUESTA_D13_conceptos_digitados_2026-12-03.md`.
Consecuencia para esta tabla: los casos 4, 5 y 8 no se pueden juzgar hasta corregirlo. Con D-13, el caso 8 daría 1031 aunque la regla RN-032 estuviera mal.

## Efectos

- 1 fila autónoma en `CO532_AUD_DIST`: COD_AUD 223539216, siniestro 2026101495 (inexistente), 14:21:47, del caso 3. Los otros 8 rechazaron antes de escribir.
  Limpieza acotada en la sección 8 de `../BORRADOR_limpieza_exito_controlado.sql`. **Hay que limpiarla antes de la próxima alta real**: el siguiente siniestro del ramo 12 será el 2026101495.
- Ninguna tabla quedó escrita (comprobado en cada caso desde la segunda sesión y tras el ROLLBACK).

## Pendiente

1. Aprobar o descartar D-13 y responder la pregunta de negocio (¿el valor digitado es total o por periodo?). Con la corrección, repetir los casos 4, 5 y 8.
2. Limpiar la fila autónoma (sección 8) antes de nuevas altas.
3. D-8 sigue con negocio: 1 y 2 dan 1022 aunque la solicitud sea válida.
4. No cubiertas: modificación, borrar concepto y anular felices (se cubren al anular/borrar de verdad los 5 siniestros); amparo adicional 04 o 05 (requiere inmueble desocupado).

## Después de DA-33 (2026-12-03, 14:48)

- Limpieza de la fila autónoma COD_AUD 223539216: **hecha por la persona y verificada** (0 filas). A las 14:27:06 otro usuario creó un siniestro real con el número 2026101495
  (solicitud 10797391); sus 23 filas en `CO532_AUD_DIST` empiezan a las 14:27:06 y quedaron intactas. El consecutivo del ramo 12 está en 2026101495.
- DA-33 aplicada y recompilada (`VALID`). Registro 50/50, API delgada 56/56, `verify` 5 hallazgos, línea base actualizada.
- Reensayo (`lote_d13_reprueba_2026-12-03.json`, informes `INFORME_LOTE_20261203T144845.md` y diagnóstico `INFORME_LOTE_20261203T145105.md`):

| Solicitud | `p_conceptos` | Antes de DA-33 | Después | Lectura |
|---|---|---|---|---|
| 969696963 | `01\|1\|1000000\|1000000\|\|` | 1031 RN-032 | 9999 ORA-01400 | Pasa RN-032 y llega a escribir; falla el INSERT del amparo (**D-14**) |
| 11209572 | `RE01\|2\|1000000\|0\|\|` | 1031 RN-032 | 9999 ORA-01400 | Igual (D-14), también con `p_cdgo_ampro = 01` y causa `01` |
| 4706164 | `RE01\|1\|0\|0\|\|` | 1031 RN-032 | 1031 RN-032 | Ahora sí es la regla RN-032 (valores en cero), no el defecto |
| 5063598 | `03\|1\|1000000\|1000000\|\|` | | 1022 RN-NEW-90 | El concepto 03 no se admite en una solicitud retirada (regla) |

- **D-14:** en el alta con conceptos digitados nadie fija `AMS_CDGO_AMPRO` (solo lo hace la carga automática). Propuesta sin aplicar: `../../PROPUESTA_D14_amparo_alta_digitada_2026-12-03.md`.
- Ningún reensayo dejó filas autónomas (fallan antes del UPDATE del aviso).

## Validación de "valor digitado: mensual o total" (2026-12-03, solo lectura)

**Es mensual.** En la forma el operador digita `DRV_VLOR_AVSDO` (ítem no de base) y `WHEN-VALIDATE-ITEM` guarda `VSN_VLOR_AVSDO := DRV_VLOR_AVSDO × VSN_PRDOS`
(`IRGSTROSNSTROS_CLEAN.fmt`, línea ~7485); la documentación de la forma define `DRV_VLOR_AVSDO` como "valor mensual = valor total / períodos".
En DEV (avisos de 2026, ramo 12, más de un periodo, con valor de recibo): concepto 01, 37.027 guardan valor mensual × periodos y 7 el mensual solo; concepto 02, 10.213 contra 3.
DA-33 (mensual × periodos) queda confirmada por la forma y los datos.

## Después de DA-34 (2026-12-03, 15:06)

DA-34 aplicada y recompilada (`VALID`). Registro 50/50, API delgada 56/56, `verify` 5 hallazgos, línea base OK. Reensayo (`INFORME_LOTE_20261203T150721.md`):

| Solicitud | `p_conceptos` | Tras DA-33 | Tras DA-34 | Lectura |
|---|---|---|---|---|
| 11209572 | `RE01\|2\|1000000\|0\|\|` | 9999 ORA-01400 | **0, Siniestro registrado** | Concepto digitado de recuperación llega al final |
| 969696963 | `01\|1\|1000000\|1000000\|\|` | 9999 ORA-01400 | 1305 RN-174-B | Liquidación rechaza 1001 por falta de periodos (**D-15**) |
| 4706164 | `RE01\|1\|0\|0\|\|` | 1031 RN-032 | 1031 RN-032 | Regla |

- **D-15:** `PRC_INVOCAR_LIQUIDACION_ALTA` llama a liquidación con un `01` digitado sin periodos; la forma, en ese caso, no liquida y graba. Propuesta: `../../PROPUESTA_D15_liquidacion_sin_periodos_2026-12-03.md`.
- Filas autónomas nuevas: 2 (COD_AUD 223539240 y 223539241, siniestro 2026101496 inexistente). Limpieza en la sección 9 del borrador, antes de la próxima alta real.

## Después de DA-35 (2026-12-03, 15:19): la rama de conceptos digitados llega al final

DA-35 aplicada y recompilada (`VALID`). Registro 50/50, API delgada 56/56, `verify` 5. Reensayo (`INFORME_LOTE_20261203T151945.md`), todo con ROLLBACK, segunda sesión limpia y estado restaurado:

| Solicitud | Rama | `p_conceptos` | Resultado | Esperado |
|---|---|---|---|---|
| 969696963 (2501) | Nunca asegurada, con dirección | `01\|1\|1000000\|1000000\|\|` | **0, Siniestro registrado** | sí |
| 11209572 (513) | Retirada sin estudio | `RE01\|2\|1000000\|0\|\|` | **0, Siniestro registrado** | sí |
| 4706164 (7610) | Valores en cero | `RE01\|1\|0\|0\|\|` | 1031 RN-032 | sí |

Lo que escribió en la sesión el alta de 969696963 (rama nunca asegurada), además de las tablas de siempre: `DIRECCIONES` (1, dirección de riesgo, RN-237), `SLCTDES_ENVIAR_AREAS` (1, pedido de archivo al área 14, RN-240) y `LMTES_IND_RSGOS` (1, trigger de límites). Sin `LQDCNES*` (DA-35) ni reserva.
Advertencias: 5012 (estudiada y fuera del seguro), 5001, 5014 ("No puede cambiar los periodos. El sistema ha detectado un retiro del seguro") y 5020.
**Observación sin resolver:** 5001 y 5014 hablan de retiro en una solicitud que nunca estuvo asegurada; el paquete lo hereda del flujo sin riesgo vigente (`RETIRADA`). No bloquea; queda para revisar con negocio.

Cadena de defectos de esta rama, cada uno destapado por la corrección del anterior: D-13 (totales en cero, DA-33) → D-14 (amparo nulo, DA-34) → D-15 (liquidación sin periodos, DA-35).
Filas autónomas: 4 en total de los reensayos (COD_AUD 223539240 a 223539243, siniestro 2026101496 inexistente); limpieza en la sección 9 del borrador.

**Estado final del lote de ramas: 9 de 9 casos con el resultado esperado** (los 6 originales y los 3 que dependían de D-13 a D-15). Pendientes: D-8 con negocio (riesgo vigente) y la observación de 5001/5014.
