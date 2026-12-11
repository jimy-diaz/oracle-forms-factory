# Cobertura de los comportamientos del registro que escriben (2026-12-11)

Revisión de los 63 casos de la categoría "éxito con escritura" que quedaban en plantilla tras los COMMIT del 2026-12-11. Método: leer con SELECT (solo lectura)
las filas que escribieron las 3 altas con COMMIT (siniestros 2026101506 a 2026101508), el borrado de RE02 (2026101491), la anulación (2026101508) y el alta de ramas
del 2026-12-03 (2026101497), y compararlas con lo que dice cada caso. Se suman 3 ensayos con ROLLBACK del mismo día (desfase y reserva).

## Resultado

| Grupo | Casos | Estado |
|---|---:|---|
| Verificados con las filas de los COMMIT | 26 | Registrados en `../../evidencias_exito.json` (via `commit`) |
| Bloqueados por D-19 o D-20 (modificación de valores, cambio de mora) | 5 | Esperan la decisión de la persona aprobadora |
| Desfase: exige valor asegurado vigente (bloqueado por D-8) | 10 | La rama de riesgo vigente rechaza con 1022 RN-NEW-90 (D-8, pendiente con negocio) |
| Reserva y límite de cobertura | 5 | Sin reserva en ninguna alta retirada: exige valor asegurado vigente (D-8) |
| Sin dato en DEV | 8 | Ver la tabla de abajo |
| No observables en el estado final o sin equivalente en la API | 9 | Ver la tabla de abajo |

Además, `TC-RN-078-A-1` (categoría "sin dato") quedó verificado con el ensayo de desfase (via `ensayo`): 1037 RN-078-A con 0 filas en `RSGOS_VGNTES_AVLOR`.

## Verificados (26)

| Caso | Lo que se comprobó |
|---|---|
| RN-034 | Causa del aviso '01' sin causa en la entrada |
| RN-035-A, RN-035-B | Estado 01, pago 00, cobranza C; pagado, gastos y salvamento en 0 |
| RN-NEW-41, RN-NEW-42, RN-NEW-43 | El aviso hereda solicitud, mora, fecha de estado, póliza, clase, ramo y certificado |
| RN-NEW-51 | INSERT del aviso |
| RN-NEW-59, RN-100, RN-101, RN-102-A, RN-102-B | INSERT del amparo con la clave y la causa del aviso, pagado 0, estado 02, usuario de la operación |
| RN-NEW-92, RN-NEW-93 | INSERT de cada concepto con liquidación 02, fecha de reporte = aviso, estado 02, usuario |
| RN-085 | RE01 digitado: valor avisado = mensual × periodos (2.000.000 = 2 × 1.000.000, alta del 2026-12-03) |
| RN-NEW-37, RN-269-A, RN-269-B | INSERT de la deuda: estado 01, desfase 0, reportado N, fechas nulas, usuario y fecha |
| RN-158 | Un solo COMMIT al final (ensayo: nada visible en otra sesión; COMMIT: todo escrito) |
| RN-NEW-97 | Valor de la deuda por concepto: constituido para 01 (tipo S), avisado para RE01 (tipo R con constituido 0) |
| RN-048 | Anular sin permiso de usuario: el usuario de prueba no tiene roles |
| RN-042-C, RN-038, RN-039, RN-040 | La anulación no borra deuda, aviso, amparo ni concepto |
| RN-NEW-60 | El borrado de un concepto actualiza los valores del amparo sin borrarlo |

## Pendientes (37) y por qué

| Caso | Motivo |
|---|---|
| RN-NEW-38, RN-NEW-30 | Cambio de fecha de mora: D-19 (`SNA_DVA_FK` no diferible) |
| RN-NEW-94, RN-NEW-89, RN-092-B | Modificación de valores de un concepto: D-20 (amparo nulo en el contexto) |
| RN-076, RN-077, RN-079-A, RN-105-A, RN-200, RN-201, RN-NEW-84, RN-NEW-85, RN-NEW-86, RN-NEW-87 | Desfase: exige valor asegurado vigente (`RSGOS_VGNTES_AVLOR`); en solicitudes retiradas RN-078-A rechaza (1037). La rama vigente rechaza con 1022 (D-8) |
| RN-164, RN-165, RN-166, RN-160, RN-161 | Reserva y límite: ensayadas 2 altas retiradas (carga automática y canon digitado) sin reserva, porque el valor asegurado vigente es 0. Mismo bloqueo D-8 |
| RN-036 | Marca de aumento: exige dos valores asegurados distintos (riesgo vigente) |
| RN-037-A, RN-037-B | Póliza de desempleo: la rutina está vacía en DEV |
| RN-092-A, RN-171 | Solo se vio la rama sin concepto base (RE01 no es base de ningún concepto); falta un concepto de recuperación que sea base |
| RN-NEW-96, RN-NEW-98 | Reparto de lo ya pagado o afianzado: exige una deuda con pagos previos |
| RN-013 | Exige una deuda 01 sin aviso para la misma mora |
| RN-NEW-20 | Se invoca la verificación de misma mora, pero sale antes de evaluar (D-18) |
| RN-NEW-56, RN-NEW-57 | Fuentes de arrendatarios: solo se vio la de riesgo de recibos (retiradas); falta la de riesgo vigente y la de aprobados |
| RN-NEW-44 | El usuario del aviso lo sobrescribe la sincronización CO532 (queda ADMSISA): no observable en el estado final |
| RN-NEW-45 | El cobrador queda nulo en el alta y luego lo llena RN-155 (aviso 5020): no observable en el estado final |
| RN-122 | Propiedad de pantalla (ítems no editables): sin equivalente en la API |
| RN-NEW-61, RN-042-A, RN-042-B | Borrado físico de amparo, aviso o deuda: la API no tiene esa operación (la anulación es lógica) |

## Filas autónomas de los ensayos de este análisis

Los 2 ensayos de reserva (11:20 y 11:21) dejaron 2 filas en `CO532_AUD_DIST` con el siniestro 2026101509: sección 11 de `../BORRADOR_limpieza_exito_controlado.sql`. Limpiar antes del próximo alta real.
