# Resultado: altas con COMMIT de las ramas corregidas (DEV, 2026-12-03)

Ejecutadas por la persona desde Postman (`PKG_RGSTRO_SNSTROS_API.lote_ramas_commit.postman_collection.json`, L1 a L3, `p_confirmar S`, usuario `QA_EXITO_CTRL`).
Verificadas por la fábrica con lecturas a las 15:59: `verificar_commit_ramas.sql` (resultado en `resultado_verificar_commit_ramas.md`, con `tools/ejecutar_consultas_sql.py`)
y `trazar_exito_controlado.py verificar` con Flashback desde la línea base de las 15:37:32 (`../verificar_ramas_alta_<solicitud>.md`). Plan: `PLAN_COMMIT_RAMAS.md`.

## 1. Resumen

**3 de 3 con código 0 y confirmadas.** Siniestros consecutivos 2026101496 a 2026101498; consecutivo del ramo 12 en 2026101498. Lo escrito coincide tabla por tabla con el ensayo con ROLLBACK.

| Request | Solicitud | Siniestro | Alta (deuda) | Rama | Conceptos | Avisado | Constituido | Arrendatarios | Deuda remota |
|---|---|---|---|---|---|---:|---:|---:|---|
| L1 | 969696963 | 2026101496 | 15:48:13 | Nunca asegurada, con dirección | 01 digitado: 1 periodo × 1.000.000 | 1.000.000 | 1.000.000 | 1 | 1717333 |
| L2 | 11209572 | 2026101497 | 15:52:04 | Retirada sin estudio | RE01 digitado: 2 periodos × 1.000.000 | 2.000.000 | 0 | 2 | 1717334 |
| L3 | 11178721 | 2026101498 | 15:53:46 | Retirada con estudio, carga automática | RE01 7.185.160 y RE02 847.000 | 8.032.160 | 0 | 2 | 1717335 |

Estado de los 3 avisos: 01/00. Deuda remota 01/00. Amparo 01 y causa 01 en los 3.

## 2. Lo que demuestra cada alta

| Corrección | Evidencia en base |
|---|---|
| DA-33 (D-13): el valor digitado es mensual y el total = mensual × periodos | L2 guarda RE01 = 2.000.000 con 2 periodos de 1.000.000; L1, 01 = 1.000.000 con 1 periodo |
| DA-34 (D-14): el alta con conceptos digitados fija y valida el amparo | `AMPROS_SNSTROS.AMS_CDGO_AMPRO = 01` en L1 y L2 (antes ORA-01400) |
| DA-35 (D-15): canon digitado sin periodos se registra sin liquidación | L1: 0 filas en `LQDCNES_DTLLE` para la mora; el siniestro existe |
| DA-30 (D-7): retirada con estudio sin duplicar arrendatarios | L3: 2 arrendatarios en `DDAS_ARRNDTRIOS` y 2 deudores remotos, sin `DAR_PK` |
| DA-31 (D-11): nunca asegurada sigue la rama `BUSCA_ESTUDIO` | L1 escribe la dirección de riesgo y el pedido de archivo al área 14 |

## 3. CRUD medido por solicitud (Flashback desde las 15:37:32; remotas contra `base_<solicitud>.json`)

| Tabla | L1 | L2 | L3 | Operación |
|---|---:|---:|---:|---|
| `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `SNSTROS_NUEVOS` | 1 c/u | 1 c/u | 1 c/u | INSERT (el aviso, luego UPDATE de la distribución de cobranza) |
| `VLRES_SNSTROS`, `VLRES_DDAS` | 1 c/u | 1 c/u | 2 c/u | INSERT, 1 por concepto |
| `DDAS_ARRNDTRIOS`, `DEUDORES` (remota) | 1 | 2 | 2 | INSERT, 1 por arrendatario |
| `DIRECCIONES` | 1 | 0 | 0 | INSERT de la dirección de riesgo (RN-237), solo en la rama nunca asegurada |
| `SLCTDES_ENVIAR_AREAS` | 1 | 0 | 0 | INSERT del pedido de archivo al área 14 (RN-240) |
| `LMTES_IND_RSGOS` | 1 | 0 | 0 | Trigger de límites de indemnización |
| `NMRCION_SNSTROS` | | | | UPDATE: 2026101495 → 2026101498 |
| `MIG_AVSOS_SNSTROS`, `MIG_AMPROS_SNSTROS` | 1 c/u | 1 c/u | 1 c/u | Cola del CRM (trigger) |
| `MIG_VLRES_SNSTROS`, `MIG_VLRES_DDAS` | 1 c/u | 1 c/u | 2 c/u | Cola del CRM (trigger) |
| `DEUDAS_CLIENTES`, `OBLIGACIONES_ALISTAMIENTO`, `CARPETA_UBICACION` (remotas) | 1 c/u | 1 c/u | 1 c/u | INSERT por triggers; UPDATE del responsable (RN-155) |
| `CO532_AUD_DIST` (por siniestro) | 23 | 21 | 23 | 1 "DATOS ALISTAMIENTO" en la transacción + la distribución, que termina en `EXITOSO` |
| Liquidaciones, reserva, contabilidad | 0 | 0 | 0 | |

`CO532_AUD_INTEGR_SINIESTRO_SAI`: 0 errores desde la línea base. El informe de `verificar` muestra 60 filas en `CO532_AUD_DIST` porque filtra por fecha y corta en 60; el conteo por siniestro es el de la tabla.

## 4. Estado final

- 3 siniestros reales en DEV, estado 01, a nombre de `QA_EXITO_CTRL`, más los 5 del lote anterior (2026101490 a 2026101494). En total, 8 siniestros de evidencia en estado 01.
- La fila autónoma de cada alta es legítima (el siniestro existe). **No hay limpieza pendiente.**
- Para devolverlos se anulan (E4); la anulación dispara el `ORA-04092` benigno de `CO532_TR_SINCRONIZA_SINIESTRO`. No se borran filas.
- Pendientes de negocio: D-8 (riesgo vigente, 1022) y las advertencias 5001 y 5014 en la rama nunca asegurada (L1).
