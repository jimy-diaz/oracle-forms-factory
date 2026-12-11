# Plan: caso de éxito controlado en DEV (alta → borrar concepto 02 → anular)

Estado: **plan. No se ha ejecutado ninguna escritura.** Solo se corrieron lecturas (`tools/trazar_exito_controlado.py base` y `sql`).

## 1. Objetivo

Ejecutar por primera vez los caminos de éxito de `PKG_RGSTRO_SNSTROS` (vía `PKG_RGSTRO_SNSTROS_API` y el adapter) en DEV, con `p_confirmar = 'S'`, y dejar evidencia tabla por tabla de qué se escribió en cada paso.

## 2. Corrección previa (D-07)

Antes se dijo que `PRC_INGRESO_RESERVA` y `PRC_NOVEDADES` "hacen COMMIT por su cuenta". Era incorrecto. El código fuente muestra:

- `PRC_INGRESO_RESERVA`: solo hace ROLLBACK en error. En éxito inserta `MVNTOS_RSRVA` y `DTLLE_MVNTOS_RSRVA` y llama `REGISTRO_CONTABLE_RSV` → `INTERFAZ_CONTABLE` (escribe `INTRFAZ_CNTBLE`). No hay transacción autónoma ni COMMIT.
- `PRC_NOVEDADES`: solo ROLLBACK, y el cierre de registrar no lo llama.

Sigue sin saberse: (a) si el adapter hace COMMIT al terminar la llamada; (b) qué hacen los triggers no analizados (172 de 205 objetos analizados). El ensayo (F2) responde (a) con evidencia.

## 3. Datos candidatos (solo lectura, `base_11673381.json`)

| Dato | Valor |
|---|---|
| Solicitud | 11673381, póliza 1372/00/12, tipo C, sucursal 2501, compañía 40 |
| Riesgo | vigente desde 2025-09-01, asegurado 3.300.000, 2 arrendatarios |
| Conceptos | 01 = 1.459.700; 02 = 340.300 (1 periodo 2026-11-22..2026-12-21) |
| Mora | hoy − 10 días (para la fecha 2026-11-22 del periodo) |
| Fecha de pago | 2026-12-22 (cierre) |
| Dirección | requerida (`REQUIERE_DIRECCION = S`), texto `DIRECCION DE PRUEBA QA EXITO CONTROLADO` |
| Usuario marcador | `QA_EXITO_CTRL` (sin FK a USRIOS) |
| Línea base | 0 avisos, 0 deuda, sin siniestros previos |
| Reservas | 11650320 y 11620286 (suc 2501), 12218707 (suc 814) |

Las fechas se recalculan el día de la ejecución (aviso = día de ejecución). Anular debe ocurrir el mismo día y antes del cierre del 22/12.

## 4. Fases

### F0. Aprobaciones (bloquean F3)
- [ ] DBA: dueño de la limpieza (la fábrica no hace DELETE; ver `BORRADOR_limpieza_exito_controlado.sql`).
- [ ] Dueño de CRM: consumidores de la cola `MIG_*` y `MIG_MOVIMIENTOS_CRM`.
- [ ] Contabilidad/Tronador: efecto de `INTRFAZ_CNTBLE` (asientos RSV/RSP).
- [ ] DBA: tablas remotas (`DEUDAS_CLIENTES`, `DEUDORES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` vía `PSAI_PSAIJ.WORLD`) y commit distribuido (2PC).
- [ ] Persona: autoriza la solicitud 11673381 (o reserva).

### F1. Línea base (hecha, solo lectura)
`python -X utf8 tools/trazar_exito_controlado.py base --solicitud 11673381` guarda conteos y filas previas en `base_11673381.json`. Repetir justo antes de F3 y comparar.

### F2. Ensayo con ROLLBACK (requiere aprobación explícita)
`python -X utf8 tools/trazar_exito_controlado.py ensayo --solicitud 11673381 --confirmar-ensayo`

1. Ejecuta el alta con `p_confirmar 'S'` en una sesión propia, sin COMMIT.
2. Cuenta filas por tabla en esa sesión (deltas reales).
3. Desde una segunda sesión comprueba que no se ve nada (prueba que el paquete no hace commit implícito).
4. ROLLBACK y verifica que todo vuelve a la línea base.

Salida: tabla de deltas real que reemplaza las hipótesis de la sección 5. **Parar si**: la segunda sesión ve filas, o tras ROLLBACK algún conteo no vuelve a la base (indica commit autónomo no detectado; no pasar a F3).

### F3. Alta real por el adapter
1. Importar `PKG_RGSTRO_SNSTROS_API.exito_controlado.postman_collection.json` (colección separada) y el entorno DEV. Definir `habilitarEscritura = SI`. Guardas: solo `channelOperation = DEVELOP`.
2. Opcional: primero una llamada con `p_confirmar 'N'` para ver si el adapter hace commit.
3. Anotar `T0` (hora de inicio, `YYYY-MM-DD HH24:MI:SS`) antes de E1.
4. E1: alta con `p_confirmar 'S'`. Guarda `siniestroExito`.
5. E2: consulta; espera 1102 / RN-012 (ya existe siniestro).

### F4. Verificación con Flashback
`python -X utf8 tools/trazar_exito_controlado.py verificar --solicitud 11673381 --siniestro <N> --desde '<T0>' --etiqueta alta`

Compara cada tabla de `TRACES` con `AS OF TIMESTAMP T0`. Guarda JSON en esta carpeta. Los 46 SELECT manuales están en `trazabilidad.sql`.

### F5. Borrar concepto 02 (E3, `p_confirmar 'S'`)
Verificar `VLRES_SNSTROS`/`VLRES_DDAS` del concepto 02 y recálculo de liquidación. Etiqueta `borrar02`.

### F6. Anular (E4, `p_confirmar 'S'`)
Mismo día y antes del cierre 22/12. Estado final: siniestro anulado. Etiqueta `anular`.

### F7. Limpieza y evidencia
- Entregar `BORRADOR_limpieza_exito_controlado.sql` al DBA. No se ejecuta desde la fábrica.
- Reunir evidencia: JSON de cada etiqueta, respuestas Postman, hora T0 y siniestro.

## 5. Filas esperadas (hipótesis, se confirman en F2)

| Paso | Tablas |
|---|---|
| Alta | DDAS_VGNTES_ARRNDMNTOS +1, AVSOS_SNSTROS +1 (avisado ≈ 1.800.000), AMPROS_SNSTROS +1, VLRES_SNSTROS +2, VLRES_DDAS ≥ 2, DDAS_ARRNDTRIOS +2, DIRECCIONES (a confirmar), SLCTDES_ENVIAR_AREAS +1 (área 14), SNSTROS_NUEVOS +1, LQDCNES / DETALLE / VLRES_LQDCION (por PKG_LQDCN_SNSTROS), MVNTOS_RSRVA +1, DTLLE_MVNTOS_RSRVA +1, INTRFAZ_CNTBLE +2, NMRCION_SNSTROS contador +1, cascadas de triggers (ESTDOS_*, LMTES_IND_RSGOS), cola MIG_* y MIG_MOVIMIENTOS_CRM, remotas |
| Borrar 02 | VLRES_SNSTROS, VLRES_DDAS, liquidación; auditoría |
| Anular | estado del siniestro, reserva (reverso), INTRFAZ_CNTBLE, cola CRM |

## 6. Riesgos

| Riesgo | Mitigación |
|---|---|
| Cola CRM `MIG_*` consumida por procesos externos | Aprobar con dueño CRM antes de F3 |
| Asientos en `INTRFAZ_CNTBLE` hacia Tronador/contable | Aprobar con contabilidad; anular genera reverso |
| Escritura remota con 2PC | F2 muestra si falla; DBA conoce los enlaces |
| Adapter con commit desconocido | F2 y llamada 'N' previa |
| Cierre 22/12 con pagos | Ejecutar F3–F6 el mismo día, antes del cierre |
| Triggers no analizados (172/205) | El Flashback sobre todas las tablas de `TRACES` los expone |
| Sin DELETE desde la fábrica | Limpieza solo por DBA |

## 7. Pendientes de negocio (no bloquean este caso)

D-6 (amparos 06–13 vigentes rechazados con 1001), confirmación de D-3, reglas de STAGE (5004/5005/5017/5011) no probables en DEV.

## 8. Evidencia esperada

`base_*.json`, un JSON por etiqueta (`alta`, `borrar02`, `anular`), exportación Postman, T0, siniestro generado, acta de aprobaciones F0 y confirmación del DBA tras la limpieza.

## 9. Resultado del ensayo F2 (2026-12-02): bloqueado con la solicitud 11673381

- Alta con carga automática de conceptos: código **1022**, regla **RN-NEW-90**, "El concepto no esta permitido para el ramo y el amparo". Siniestro: ninguno.
- Segunda sesión: no vio filas nuevas. Tras el ROLLBACK el estado volvió al inicial. Nada quedó escrito.
- Causa: `PRC_VALIDAR_CONCEPTO_PRODUCTO` exige `VPR_ESTDO_CNTA = 'R'` cuando la solicitud no está retirada (`RETIRADA = 'N'`, es decir, tiene riesgo vigente, como 11673381). Los conceptos 01 y 02 del ramo 12 tienen estado de cuenta `'S'`.
- La regla viene de la LOV `CGFK$VSN_CNCPTO_VLOR` de la forma (RN-NEW-90, confianza media). Dos lecturas posibles:
  1. La regla es correcta y el éxito con conceptos 01/02 solo es posible en solicitudes **retiradas** (sin riesgo vigente). Hay que buscar otro candidato.
  2. La LOV solo filtra la selección manual y el paquete la aplica también a la carga automática. Sería un defecto (D-7) a confirmar con negocio.
- Decisión pendiente de la persona antes de repetir el ensayo.

## 10. Segundo ensayo y cambio de candidato (2026-12-02)

- 11178721 (retirada, estudiada): 1111, RN-256-A, `ORA-00001` en `DAR_PK`. Causa: defecto D-7 (ver `CANDIDATOS_EXITO_CONTROLADO.md`).
- Candidato principal nuevo: **11648823** (sucursal 6811, retirada, sin estudio, conceptos RE01 y RE02, sin dirección requerida). Reservas: 7309894 (0513), 10427617 (7610), 6423443 (6612).
- En F5 se borra **RE02** (no 02).
- `trazar_exito_controlado.py` acepta `--sucursal` y guarda el ensayo como `ensayo_alta_<solicitud>`.

## 11. Ensayo exitoso con ROLLBACK (2026-12-02, tras DA-25 y DA-30)

Solicitud **11648823**, sucursal 6811, mora 2026-11-22: **código 0, "Siniestro registrado"**. Siniestro asignado 2026101487, que se deshizo con el ROLLBACK. Advertencias: 5019, 5001 y 5020. La segunda sesión no vio nada y el ROLLBACK devolvió todo al estado inicial. Informe completo: `ensayo_alta_11648823.md/.json`.

Filas que escribe el alta (medidas; reemplazan las hipótesis de la sección 5):

| Tabla | Filas | Nota |
|---|---:|---|
| DDAS_VGNTES_ARRNDMNTOS | 1 | |
| AVSOS_SNSTROS | 1 | |
| AMPROS_SNSTROS | 1 | |
| VLRES_SNSTROS | 2 | RE01 y RE02 |
| VLRES_DDAS | 2 | |
| DDAS_ARRNDTRIOS | 4 | arrendatarios del último certificado de recibos |
| SNSTROS_NUEVOS | 1 | |
| NMRCION_SNSTROS | 1 (update) | consecutivo del ramo 12 |
| MIG_AVSOS_SNSTROS, MIG_AMPROS_SNSTROS, MIG_VLRES_SNSTROS, MIG_VLRES_DDAS | 1, 1, 2, 2 | cola del CRM |
| MIG_MOVIMIENTOS_CRM | +6 aprox. | incluye a otros usuarios del ambiente |
| DEUDAS_CLIENTES, DEUDORES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION | 1, 4, 1, 1 | **remotas** (PSAI_PSAIJ), deshechas con la transacción distribuida |
| CO532_AUD_DIST | 1 | **autónoma: queda confirmada aunque haya ROLLBACK** |

No se escriben `MVNTOS_RSRVA`, `DTLLE_MVNTOS_RSRVA`, `INTRFAZ_CNTBLE` ni liquidaciones: los conceptos de recuperación (RE01/RE02) no se liquidan ni generan reserva por este camino. El riesgo contable previsto en F0 no aplica a este candidato. Sí aplican la cola del CRM y las tablas remotas.

**Hallazgo de transacciones.** `CO532_PK_INTEGRACION_SAI` (que dispara `CO532_TR_SINCRONIZA_SINIESTRO` en el UPDATE del aviso) escribe su bitácora en `CO532_AUD_DIST` con `PRAGMA AUTONOMOUS_TRANSACTION` y COMMIT.
- Los ensayos de hoy dejaron 18 filas del siniestro 2026101487, que no existe. La limpieza está en la sección 6 de `BORRADOR_limpieza_exito_controlado.sql`.
- La sincronización en sí (`CO532_SINIESTRO`) no es autónoma y se deshizo.
- La afirmación anterior "los triggers de las tablas escritas no son autónomos" era incompleta: el trigger no lo es, pero el paquete que llama sí lo es para su bitácora.
- `trazar_exito_controlado.py` lee ahora esas bitácoras por fecha y las informa aparte.

Siguiente paso (F3, escritura real), pendiente de autorización y de las aprobaciones de F0: alta por el adapter con `p_confirmar S` sobre 11648823, luego borrar RE02 (F5) y anular (F6), con `verificar` después de cada paso.

## 12. El número de siniestro del ensayo se reutilizó (2026-12-02 15:25)

- El consecutivo que deshizo el ROLLBACK (2026101487) lo tomó a las 15:25:35 otro usuario de DEV, con un siniestro real de la solicitud 11907653 (no es nuestra). La distribución de ese siniestro escribió 22 filas legítimas en `CO532_AUD_DIST`.
- Nuestras filas son exactamente 19: COD_AUD 223538966 a 223538984, `DATOS ALISTAMIENTO`, PASO 99, hasta las 15:24:04. Ahora contaminan la bitácora del siniestro de otra persona.
- Limpieza acotada por rango de COD_AUD en la sección 6 del borrador: verifica que sean 19, borra 19 y deben quedar 22.
- Lección: en DEV hay otros usuarios trabajando. El número que muestra el ensayo no está reservado para nosotros. En F3 el siniestro será otro (el siguiente libre del ramo 12) y hay que leerlo de la respuesta, no darlo por sabido.

## 13. F3 ejecutado: alta real por el adapter (2026-12-02 16:13:58)

- Ejecutado por `jidiaz` desde Postman (E1, `p_confirmar S`), con transacción del adapter `ee5b9fb3-8552-4447-b47b-15c0f605bfe6`.
- Respuesta: código 0, "Siniestro registrado", **siniestro 2026101488**, ramo 12, mora 2026-11-22. Advertencias: 5019, 5001 y 5020.
- Aviso: estado 01, pago 00, avisado 2.386.000 (RE01 = 1.892.000, RE02 = 494.000), constituido 0, usuario `QA_EXITO_CTRL`.
- Verificación (`verificar_alta.md/.json`): Flashback en las tablas locales desde `T0 = 15:47:23`; las remotas contra `base_11648823.json`, porque Flashback no cruza el DB link (`ORA-01031`).
  - Las filas coinciden **una a una** con el ensayo de la sección 11: DVA 1, AVSOS 1, AMPROS 1, VLRES_SNSTROS 2, VLRES_DDAS 2, DDAS_ARRNDTRIOS 4, SNSTROS_NUEVOS 1, NMRCION 1 update, MIG_* 1/1/2/2, remotas 1/4/1/1.
  - `CO532_AUD_DIST`: 25 filas legítimas. La distribución de cobranza (`CO532_SINIESTRO` 1 fila) corrió después del alta, igual que con el siniestro del otro usuario.
  - Sin reserva ni asientos contables, como se previó.
- El adapter confirmó la transacción, incluidas las tablas remotas (commit distribuido), sin errores.
- Pendiente: F5 (E3, borrar RE02) y F6 (E4, anular), con `verificar` después de cada paso. Deben hacerse hoy y antes del cierre del 22/12.

## 14. F5 y F6 ejecutados: caso cerrado (2026-12-02)

- E3 (borrar RE02) a las 16:40:44 y E4 (anular) a las 16:41:15, ambos con código 0, por el adapter, después de DA-32 (D-12).
- Estado final: siniestro 2026101488 anulado (06/02), deuda vigente 04, RE01 = 1.892.000. Las remotas quedaron en 06/02 y cobranza fue sincronizada por el job a las 16:43:11.
- Detalle tabla por tabla y línea de tiempo: `REFERENCIA_ALTA_2026101488.md`, secciones 9 y 10. Verificación: `verificar_borrar_y_anular.md/.json`.
- Hallazgo del sistema existente (no de la fábrica): `CO532_TR_SINCRONIZA_SINIESTRO` falla con `ORA-04092` en cada UPDATE del aviso. Lo registra en `CO532_AUD_INTEGR_SINIESTRO_SAI` y no afecta la operación. Hay que informarlo al dueño de `CO532`.
- No queda limpieza pendiente. El siniestro anulado se conserva como evidencia.
