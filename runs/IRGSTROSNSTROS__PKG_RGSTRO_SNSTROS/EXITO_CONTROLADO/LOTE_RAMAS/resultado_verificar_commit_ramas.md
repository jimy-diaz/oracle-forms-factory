# Resultado de verificar_commit_ramas.sql

## Verificacion de las 3 altas con COMMIT de las ramas corregidas (DEV, mora 2026-11-23). SOLO LECTURA.

| SOLICITUD | SINIESTRO | ESTADO | PAGO | AVISADO | CONSTITUIDO |
|---|---|---|---|---|---|
| 969696963 | 2026101496 | 01 | 00 | 1000000.0 | 1000000.0 |
| 11209572 | 2026101497 | 01 | 00 | 2000000.0 | 0.0 |
| 11178721 | 2026101498 | 01 | 00 | 8032160.0 | 0.0 |

## 2. Conceptos: el digitado guarda el total = mensual x periodos (DA-33). Esperado: 969696963 01 = 1.000.000; 11209572 RE01 = 2.000.000.

| SOLICITUD | SINIESTRO | CONCEPTO | PERIODOS | AVISADO | CONSTITUIDO |
|---|---|---|---|---|---|
| 969696963 | 2026101496 | 01 | 1 | 1000000.0 | 1000000.0 |
| 11209572 | 2026101497 | RE01 | 2 | 2000000.0 | 0.0 |
| 11178721 | 2026101498 | RE01 | 2 | 7185160.0 | 0.0 |
| 11178721 | 2026101498 | RE02 | 2 | 847000.0 | 0.0 |

## 3. Amparo fijado en el alta con conceptos digitados (DA-34). Esperado: 01 en las 3.

| SOLICITUD | SINIESTRO | AMPARO | CAUSA | AVISADO |
|---|---|---|---|---|
| 11178721 | 2026101498 | 01 | 01 | 8032160.0 |
| 11209572 | 2026101497 | 01 | 01 | 2000000.0 |
| 969696963 | 2026101496 | 01 | 01 | 1000000.0 |

## 4. Sin liquidacion para el canon digitado sin periodos (DA-35). Esperado: 0 filas.

| LIQUIDACIONES |
|---|
| 0 |

## 5. Filas por tabla y solicitud.

| TABLA | SOLICITUD | FILAS |
|---|---|---|
| DDAS_ARRNDTRIOS | 11178721 | 2 |
| DDAS_ARRNDTRIOS | 11209572 | 2 |
| DDAS_ARRNDTRIOS | 969696963 | 1 |
| DDAS_VGNTES_ARRNDMNTOS | 11178721 | 1 |
| DDAS_VGNTES_ARRNDMNTOS | 11209572 | 1 |
| DDAS_VGNTES_ARRNDMNTOS | 969696963 | 1 |
| DIRECCIONES (total, comparar con la base) | 11178721 | 2 |
| DIRECCIONES (total, comparar con la base) | 11209572 | 1 |
| DIRECCIONES (total, comparar con la base) | 969696963 | 2 |
| SLCTDES_ENVIAR_AREAS (desde la base) | 969696963 | 1 |
| SNSTROS_NUEVOS | 11178721 | 1 |
| SNSTROS_NUEVOS | 11209572 | 1 |
| SNSTROS_NUEVOS | 969696963 | 1 |
| VLRES_DDAS | 11178721 | 2 |
| VLRES_DDAS | 11209572 | 1 |
| VLRES_DDAS | 969696963 | 1 |

## 6. Remota: deuda del cliente.

| SOLICITUD | SINIESTRO | SECUENCIA_DEUDA | ESTADO_SINIESTRO | ESTADO_PAGO |
|---|---|---|---|---|
| 11178721 | 2026101498 | 1717335 | 01 | 00 |
| 11209572 | 2026101497 | 1717334 | 01 | 00 |
| 969696963 | 2026101496 | 1717333 | 01 | 00 |

## 7. Cobranza por siniestro (fila "DATOS ALISTAMIENTO" de la transaccion y la distribucion).

| SINIESTRO | FILAS | ALISTAMIENTO | EXITOSO |
|---|---|---|---|
| 2026101496 | 23 | 1 | 1 |
| 2026101497 | 21 | 1 | 1 |
| 2026101498 | 23 | 1 | 1 |

## 8. Consecutivo del ramo.

| NMS_ULTMO_SNSTRO_ASGNDO |
|---|
| 2026101498 |

## 9. Linea de tiempo: quien escribio el aviso y la deuda, y a que hora.

| SINIESTRO | SOLICITUD | USUARIO_AVISO | HORA_AVISO | USUARIO_DEUDA | HORA_DEUDA |
|---|---|---|---|---|---|
| 2026101496 | 969696963 | ADMSISA | 15:49:12 | QA_EXITO_CTRL | 15:48:13 |
| 2026101497 | 11209572 | ADMSISA | 15:52:11 | QA_EXITO_CTRL | 15:52:04 |
| 2026101498 | 11178721 | ADMSISA | 15:55:11 | QA_EXITO_CTRL | 15:53:46 |

## 10. Errores de sincronizacion con cobranza desde la linea base (ORA-04092 solo aparece al actualizar un aviso ya creado).

| ERRORES |
|---|
| 0 |

