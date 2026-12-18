# Operaciones sobre base de datos: IDVLCIONCNTRTOS

**Generado por la fábrica de reglas:** 2026-12-18  
**Origen:** análisis estático del `.fmt` (sin LLM). Complementa `INVENTARIO_TABLAS_TRIGGERS.md`.

| Medida | Valor |
|---|---|
| Unidades de código analizadas | 51 |
| Unidades con INSERT/UPDATE/DELETE/MERGE directo | 1 |
| Tablas escritas por código | 1 |
| Tablas solo leídas | 16 |
| Unidades con control transaccional | 1 |

## 1. Matriz tabla x operación

Conteo de sentencias en el código de la forma. Los bloques base hacen DML implícito (sección 5).

| Tabla | INSERT | UPDATE | DELETE | MERGE | SELECT | Unidades que escriben | Bloque base |
|---|---|---|---|---|---|---|---|
| `AMPROS_SNSTROS` | - | - | - | - | 1 | 0 | - |
| `ARRNDTRIOS` | - | - | - | - | 3 | 0 | - |
| `AVSOS_SNSTROS` | - | - | - | - | - | 0 | SNA |
| `CG_REF_CODES` | - | - | - | - | 1 | 0 | - |
| `CNTRTOS_DVLVER` | - | - | 1 | - | - | 1 | - |
| `DDAS_VGNTES_ARRNDMNTOS` | - | - | - | - | 1 | 0 | - |
| `DIRECCIONES` | - | - | - | - | 1 | 0 | - |
| `DVLCION_CNTRTOS` | - | - | - | - | 2 | 0 | - |
| `PLZAS` | - | - | - | - | 2 | 0 | - |
| `RSGOS_RCBOS` | - | - | - | - | 2 | 0 | - |
| `RSGOS_RCBO_VLOR` | - | - | - | - | 4 | 0 | - |
| `RSGOS_VGNTES` | - | - | - | - | 1 | 0 | - |
| `RSGOS_VGNTES_VLRES` | - | - | - | - | 2 | 0 | - |
| `SLCTDES_ESTDIOS` | - | - | - | - | 2 | 0 | - |
| `SSPNSNES_SNSTROS` | - | - | - | - | 1 | 0 | - |
| `USRIOS` | - | - | - | - | 1 | 0 | - |
| `V_ABRESTDCUENTASTT` | - | - | - | - | 1 | 0 | - |

## 2. Detalle de sentencias de escritura

| Tabla | Operación | Unidad | Tipo | Línea | Sentencia |
|---|---|---|---|---|---|
| `CNTRTOS_DVLVER` | DELETE | `PRE-DELETE (SNA)` | Trigger de bloque | 488 | `DELETE FROM CNTRTOS_DVLVER WHERE CND_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO and CND_RAM_CDGO = :SNA.SNA_RAM_CDGO` |

## 3. Escrituras por trigger (incluye program units invocadas)

| Trigger | Tipo | Escribe | A través de |
|---|---|---|---|
| `PRE-DELETE (SNA)` | Trigger de bloque | DELETE CNTRTOS_DVLVER | - |

## 4. Control transaccional

COMMIT, ROLLBACK, COMMIT_FORM, POST y builtins de registro (`INSERT_RECORD`, `DELETE_RECORD`...).

| Unidad | Instrucción | Línea |
|---|---|---|
| `GRABAR` | COMMIT | 2695 |

## 5. DML implícito de bloques

Los bloques con tabla base insertan, actualizan o borran al ejecutar COMMIT_FORM o POST según los permisos del bloque. Los triggers `ON-*` / `PRE-*` / `POST-*` del bloque reemplazan o complementan ese DML.

| Bloque | Tabla base | Insertar | Actualizar | Eliminar | WHERE | Triggers DML del bloque |
|---|---|---|---|---|---|---|
| `SNA` | `AVSOS_SNSTROS` | No | No | No | SNA_NMRO_ITEM = :SNA_NMRO_ITEM | PRE-DELETE |

## 6. Llamadas a paquetes y rutinas de la base

Pueden escribir en la base; su código no se analiza aquí.

| Rutina | Unidades que la llaman | Firma (diccionario) |
|---|---|---|
| `ORA_FFI.REGISTER_FUNCTION` | DLL | - |
| `ORA_FFI.REGISTER_LIBRARY` | DLL | - |
| `ORA_FFI.REGISTER_PARAMETER` | DLL | - |
| `ORA_FFI.REGISTER_RETURN` | DLL | - |
| `PKG_NVDDES_INDMNZCNES.FUN_VALIDA_PAGOS` | GRABAR | - |
| `PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION` | GRABAR | - |
| `PK_TERCEROS.F_NOMBRES` | POST-QUERY (SNA), TRAER_NOMBRE_POLIZA | - |

## 7. SQL dinámico

| Unidad | Mecanismo | Línea |
|---|---|---|

## 8. Limitaciones

- Las líneas son aproximadas (±2) respecto al `.fmt` limpio.
- Solo se detecta SQL escrito en el código de la forma. Lo que hacen por dentro los paquetes y rutinas de la base (sección 6) y los triggers de base de datos (inventario de tablas y triggers) no es visible desde aquí.
- El SQL dinámico (sección 7) se lista, pero sus tablas no se pueden resolver sin ejecutar la forma.
- Las llamadas entre unidades se detectan por nombre; un nombre de program unit usado como variable puede dar un falso enlace.
- Una tabla puede aparecer por un alias, cursor o vista: confirmar contra el diccionario de la base.
