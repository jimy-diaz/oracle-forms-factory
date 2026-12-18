# Inventario de tablas y triggers: IDVLCIONCNTRTOS

**Generado por la fábrica de reglas:** 2026-12-18  
**Origen:** análisis estático del `.fmt`; columnas y triggers de base de datos del diccionario (`db_dictionary.json`, MCP `oracle-sai`, solo lectura).

| Medida | Valor |
|---|---|
| Tablas referenciadas por la forma | 17 |
| Triggers de la forma | 31 |
| Program units | 20 |
| Tablas con columnas en el diccionario | 0 |
| Triggers de base de datos conocidos | 0 |

## 1. Tablas

| Tabla | Uso en la forma | Se escribe | Columnas | Triggers BD | Observación |
|---|---|---|---|---|---|
| `AMPROS_SNSTROS` | SELECT x1 | No | ? | ? | - |
| `ARRNDTRIOS` | SELECT x3 | No | ? | ? | - |
| `AVSOS_SNSTROS` | bloque SNA | No | ? | ? | - |
| `CG_REF_CODES` | SELECT x1 | No | ? | ? | - |
| `CNTRTOS_DVLVER` | DELETE x1 | Sí | ? | ? | - |
| `DDAS_VGNTES_ARRNDMNTOS` | SELECT x1 | No | ? | ? | - |
| `DIRECCIONES` | SELECT x1 | No | ? | ? | - |
| `DVLCION_CNTRTOS` | SELECT x2; LOV CGFK$CND_CND_CDGO_DVLCION | No | ? | ? | - |
| `PLZAS` | SELECT x2 | No | ? | ? | - |
| `RSGOS_RCBOS` | SELECT x2 | No | ? | ? | - |
| `RSGOS_RCBO_VLOR` | SELECT x4 | No | ? | ? | - |
| `RSGOS_VGNTES` | SELECT x1 | No | ? | ? | - |
| `RSGOS_VGNTES_VLRES` | SELECT x2 | No | ? | ? | - |
| `SLCTDES_ESTDIOS` | SELECT x2 | No | ? | ? | - |
| `SSPNSNES_SNSTROS` | SELECT x1 | No | ? | ? | - |
| `USRIOS` | SELECT x1 | No | ? | ? | - |
| `V_ABRESTDCUENTASTT` | SELECT x1 | No | ? | ? | - |

## 2. Columnas por tabla

Sin diccionario de la base. Ejecuta `--fase diccionario`, corre las consultas con `oracle-sai::query`, guarda `diccionario_resultados.json` y vuelve a ejecutar `--fase inventario`.

## 3. Triggers de la forma

| Nivel | Bloque | Item | Trigger | Líneas | Escribe | Lee | Program units que llama | Rutinas BD que llama |
|---|---|---|---|---|---|---|---|---|
| Trigger de forma | - | - | `BARRA` | 2 | - | - | PRESENTACION | - |
| Trigger de forma | - | - | `PRE-FORM` | 5 | - | - | - | - |
| Trigger de forma | - | - | `KEY-COMMIT` | 3 | - | - | GRABAR | - |
| Trigger de forma | - | - | `KEY-CLRFRM` | 22 | - | - | CG$WHEN_NEW_FORM_INSTANCE | - |
| Trigger de forma | - | - | `KEY-NXTKEY` | 8 | - | - | - | - |
| Trigger de forma | - | - | `KEY-CLRBLK` | 14 | - | - | - | - |
| Trigger de forma | - | - | `KEY-CQUERY` | 12 | - | - | - | - |
| Trigger de forma | - | - | `KEY-EXEQRY` | 12 | - | - | - | - |
| Trigger de forma | - | - | `KEY-ENTQRY` | 12 | - | - | - | - |
| Trigger de forma | - | - | `ON-POPULATE-DETAILS` | 7 | - | - | - | - |
| Trigger de forma | - | - | `WHEN-NEW-BLOCK-INSTANCE` | 5 | - | - | - | - |
| Trigger de forma | - | - | `POST-FORM` | 13 | - | - | - | - |
| Trigger de forma | - | - | `ON-MESSAGE` | 3 | - | - | MENSAJE_INFORMATIVOS | - |
| Trigger de forma | - | - | `ON-ERROR` | 5 | - | - | MENSAJE_ERRORES | - |
| Trigger de forma | - | - | `KEY-MENU` | 12 | - | - | CGBS$TOGGLE | - |
| Trigger de forma | - | - | `WHEN-NEW-FORM-INSTANCE` | 29 | - | - | CG$WHEN_NEW_FORM_INSTANCE, PERMISOS, PRESENTACION | - |
| Trigger de forma | - | - | `OPCION1` | 24 | - | - | PRESENTACION | - |
| Trigger de forma | - | - | `OPCION2` | 24 | - | - | PRESENTACION | - |
| Trigger de bloque | SNA | - | `PRE-DELETE` | 10 | DELETE CNTRTOS_DVLVER | - | - | - |
| Trigger de bloque | SNA | - | `KEY-CREREC` | 3 | - | - | - | - |
| Trigger de bloque | SNA | - | `KEY-UPDREC` | 2 | - | - | - | - |
| Trigger de bloque | SNA | - | `KEY-DELREC` | 3 | - | - | - | - |
| Trigger de bloque | SNA | - | `POST-QUERY` | 322 | - | AMPROS_SNSTROS, ARRNDTRIOS, DIRECCIONES, DVLCION_CNTRTOS, PLZAS, RSGOS_RCBOS, RSGOS_RCBO_VLOR, RSGOS_VGNTES, RSGOS_VGNTES_VLRES, SLCTDES_ESTDIOS, USRIOS | CGDV$CHK_CHAR_REF_CODES, F_SSPNDDOS, TRAER_NOMBRE_POLIZA | PK_TERCEROS.F_NOMBRES |
| Trigger de bloque | SNA | - | `PRE-QUERY` | 12 | - | - | - | - |
| Trigger de bloque | SNA | - | `KEY-ENTQRY` | 13 | - | - | - | - |
| Trigger de bloque | SNA | - | `ON-ERROR` | 37 | - | - | CGTE$CHECK_CONSTRAINT_VIO, MENSAJE_ERRORES, MENSAJE_INFORMATIVOS | - |
| Trigger de item | SNA | SNA_NMRO_ITEM | `KEY-NEXT-ITEM` | 4 | - | - | - | - |
| Trigger de item | CND | CND_CDGO_DVLCION | `WHEN-VALIDATE-ITEM` | 13 | - | DVLCION_CNTRTOS | - | - |
| Trigger de item | CND | L_CDGO_DVLCION | `WHEN-BUTTON-PRESSED` | 8 | - | - | - | - |
| Trigger de item | CND | CND_FCHA_DVLCION | `WHEN-VALIDATE-ITEM` | 8 | - | - | - | - |
| Trigger de item | CND | ESTADO | `WHEN-RADIO-CHANGED` | 7 | - | - | - | - |

## 4. Program units

| Nombre | Tipo | Líneas | Escribe | Lee | Llamada desde (unidades) |
|---|---|---|---|---|---|
| `DLL` | Package Body | 81 | - | - | sin llamadas |
| `DLL` | Package Spec | 4 | - | - | sin llamadas |
| `CENTRAR_VENTANA` | Procedure | 61 | - | - | sin llamadas |
| `ACTIVA_MULTI_LISTAS` | Procedure | 18 | - | - | sin llamadas |
| `BUTTON_PROC` | Procedure | 70 | - | - | sin llamadas |
| `PERMISOS` | Procedure | 47 | - | - | 1 |
| `MENSAJE_INFORMATIVOS` | Procedure | 36 | - | - | 2 |
| `MENSAJE_ERRORES` | Procedure | 69 | - | - | 2 |
| `CG$WHEN_NEW_FORM_INSTANCE` | Procedure | 30 | - | - | 2 |
| `CGBS$TOGGLE` | Procedure | 26 | - | - | 1 |
| `CGBS$SET_QUERY_MODE` | Procedure | 9 | - | - | 2 |
| `CGBS$MESSAGE_QUERY_MODE` | Procedure | 13 | - | - | 1 |
| `TRAER_NOMBRE_POLIZA` | Function | 19 | - | PLZAS | 1 |
| `CGDV$CHK_CHAR_REF_CODES` | Procedure | 29 | - | CG_REF_CODES | 1 |
| `CGTE$CHECK_CONSTRAINT_VIO` | Function | 38 | - | - | 1 |
| `CONSULTAR_DEVUELTO` | Procedure | 16 | - | DDAS_VGNTES_ARRNDMNTOS | 1 |
| `BOTON_BARRA` | Procedure | 15 | - | - | 1 |
| `PRESENTACION` | Procedure | 27 | - | - | 5 |
| `F_SSPNDDOS` | Function | 26 | - | SSPNSNES_SNSTROS | 1 |
| `GRABAR` | Procedure | 109 | - | V_ABRESTDCUENTASTT | 1 |

## 5. Triggers de base de datos

Sin diccionario de la base. Ejecuta `--fase diccionario`, corre las consultas con `oracle-sai::query`, guarda `diccionario_resultados.json` y vuelve a ejecutar `--fase inventario`.

## 6. Record groups (listas de valores)

| Record group | Tablas | SQL |
|---|---|---|
| `CGFK$CND_CND_CDGO_DVLCION` | DVLCION_CNTRTOS | `SELECT DVC.DVC_CDGO CND_CDGO_DVLCION /* CG$FK */ ,DVC.DVC_DSCRPCION DSP_DVC_DSCRPCION FROM DVLCION_CNTRTOS DVC` |
