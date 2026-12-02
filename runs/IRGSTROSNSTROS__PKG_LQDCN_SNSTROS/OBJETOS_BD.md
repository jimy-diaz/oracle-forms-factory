# Objetos de base de datos: IRGSTROSNSTROS

**Generado por la fábrica de reglas:** 2026-11-25  
**Origen:** repositorio de la base (`C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\Base Datos`), análisis léxico sin LLM. Profundidad de la cascada: 2.

| Medida | Valor |
|---|---|
| Triggers analizados | 84 |
| Triggers deshabilitados (no analizados) | 33 |
| Rutinas analizadas (paquete y sueltas) | 88 |
| Objetos sin fuente disponible | 0 |
| Objetos cortados por la profundidad | 0 |
| Objetos INVALID | 0 |
| Tablas que la forma escribe | 17 |

## 1. Triggers de base de datos por tabla

`DESCONOCIDO`: el diccionario de la base no tiene datos de esa tabla; `NO_CONFIRMADO`: el trigger está en el repositorio pero no en `ALL_TRIGGERS`.

### `AMNTOS_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `AUD_AMNTOS_SNSTROS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | AMNTOS_SNSTROS_BK | - | - | Sí | 0 |
| `TRG_AMNTOS_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_AMNTOS_SNSTROS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
### `AMPROS_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `CO532_TR_INSERTA_SINIESTRO` | AFTER | INSERT | Sí | - | ENABLED | - | - | - | No | 0 |
| `TRG_AMPROS_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_AMPROS_SNSTROS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TR_DEUDAS_CLIENTES` | AFTER | INSERT | Sí | - | ENABLED | DEUDAS_CLIENTES, RECAUDO_FIJO_N | - | -20500: , -20500: , -20500: , -20500: , -20500: , -20500: , -20500:  | Sí | 0 |
### `AVSOS_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ANULA_SINIESTRO` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | -20501: Error anulando el siniestro, el estado de pago es incorrecto, -20501: Error en el estado del siniestro. Esta intentando activar un | No | 0 |
| `AUT_ESTDOS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | ESTDOS_SNSTROS | CLASIFICACION_CASO, FECHA_CLASIFICACION | -20001: Error insertando auditoria de los estados de siniestros. | Sí | 0 |
| `CO532_TR_SINCRONIZA_SINIESTRO` | AFTER | UPDATE (UPDATE OF SNA_FCHA_AVSO, SNA_FCHA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_VLOR_GSTOS, SNA_FCHA_ESTDO, SNA_FCHA_MDFCCION) | Sí | (new. SNA_FCHA_AVSO <> old. SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO) -- ogomez 19102018 --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION) | ENABLED | CO532_AUD_DIST | - | - | No | 0 |
| `TRG_ACTUALIZA_ESTADO` | BEFORE | UPDATE | Sí | - | ENABLED | DETALLE_CASOS_COBRAR, DEUDAS_CLIENTES, INCONSISTENCIAS_DEUDAS | - | - | Sí | 0 |
| `TRG_AVSOS_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_AVSOS_SNSTROS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_CLASIFICACION_SINIESTRO` | AFTER | INSERT | Sí | - | ENABLED | CAUSALES_CLASIFICACION_CASO | - | -20501:  | Sí | 0 |
| `TRG_NVDES_MVNTOS_RESERVA` | COMPOUND | UPDATE (UPDATE OF SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO) | No | - | ENABLED | - | - | - | No | 0 |
| `TRG_VALDA_VLD` | BEFORE | UPDATE | Sí | - | ENABLED | VLRES_DDAS | - | -20501: Error insertando los conceptos en vlres_ddas al desistir el  | Sí | 0 |
### `CASOS_CBRNZA`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_ACTLZA_AVSOS` | AFTER | INSERT, UPDATE, DELETE | Sí | - | ENABLED | CASOS_CBRNZA_BK | - | - | Sí | 0 |
### `CAUSALES_CLASIFICACION_CASO`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_CALIFICAR_CASO` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | AVSOS_SNSTROS | - | -20501: Error calificando el caso , -20502: Error calificando el caso  | No | 1 |
| `TRG_CAUSALES_CASO` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 1 |
### `CMPRMSOS_RNTGROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TR_ESTDO_CMPRMSO` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | ADTRIA_CNTRLES, DTLLE_CNTRLES | CMR_ESTDO | -20504: Error. Al Insertar en la tabla de ADTRIA_CNTRLES, -20505: Error. Al Insertar en la tabla de DTLLE_CNTRLES, -20500:  | Sí | 2 |
### `CRTFCDOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DOBLE_CRTFCDO` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 1 |
| `TRG_DOBLE_CRTFCDO_AFT` | AFTER | INSERT | Sí | - | ENABLED | - | - | -20019: Existe un certificado con la misma fecha de producci�n.  | No | 1 |
| `TR_ACT_CER` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | -20019: Error en el trigger TR_ACT_CER. Con el numero de la poliza., -20020: Error en el trigger TR_ACT_CER. El certificado ya esta cerra | No | 1 |
### `DATOS_CONTRATOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DATOS_CONTRATO` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | DATOS_CONTRATOS_HISTORICO | - | -20501:  | Sí | 1 |
### `DDAS_ARRNDTRIOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DEUDOR_DEUDAS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | DEUDAS_CLIENTES, DEUDORES | - | -20501: Error al actualizar la tabla de deudas_clientes en TRG_DEUDO, -20502: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20503: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA, -20504: Error al actualizar la tabla de deudas_clientes en TRG_DEUDO, -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20506: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA, -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20506: Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DE | Sí | 0 |
| `TRG_INDUCCIONES_DDAS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | NVDDES_DTCRDTO | - | -20501: Error insertando la solicitud en novedades datacr�dito , -20501: Error consultando la solicitud  | Sí | 0 |
### `DDAS_PLZAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DDAS_PLZAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_DDAS_PLZAS, MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
| `TR_BRRDO_DDAS_PLZAS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | DDAS_PLZAS_IMG | - | - | Sí | 1 |
| `TR_EST_DDA_POL` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | DDP_PGDO | -20501:  | No | 1 |
| `TR_MRCAS_CMPRMSO` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | CMPRMSOS_RNTGROS | - | -20500:  | No | 1 |
### `DDAS_VGNTES_ARRNDMNTOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `AUT_ESTDOS_DVA` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | ESTDOS_DDAS_VGNTES | - | -20001: Error insertando auditoria de los estados de ddas_vgntes_arr | Sí | 0 |
### `DDCCNES_AUTMTCAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DDCCNES_AUTMTCAS` | AFTER | UPDATE, DELETE | Sí | - | ENABLED | DDCCNES_AUTMTCAS_IMG | - | -20500: Error en trigger TRG_DDCCNES_AUTMTCAS. insertando los histor | Sí | 1 |
| `TRG_DDCCNES_AUTMTCAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_DDCCNES_AUTMTCAS, MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
### `DETALLE_CASOS_COBRAR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DETALLE_CASOS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | HSTRCO_DETALLE_CASOS | - | - | Sí | 1 |
| `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | AFTER | INSERT, UPDATE (UPDATE OF COBRADOR, FECHA_ASIGNACION) | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
### `DETALLE_PROCESOS_BATCH`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DETALLE_PROCESOS_BATCH` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | - | DPB_FECHA_CREA, DPB_FECHA_MOD, DPB_OPERACION, DPB_USUARIO_CREA, DPB_USUARIO_MOD | - | Sí | 2 |
### `ERRORES_PROCESO_BATCH`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_ERRORES_PROCESO_BATCH` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | - | ERP_FECHA_CREA, ERP_FECHA_MOD, ERP_USUARIO_CREA, ERP_USUARIO_MOD | - | Sí | 2 |
### `INCONSISTENCIAS_DEUDAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_SECUENCIA_INCONSISTENCIAS` | BEFORE | INSERT | Sí | - | ENABLED | - | FECHA_CREACION, USUARIO | - | Sí | 1 |
| `TRG_VALIDA_ERROR_DEUDA` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 1 |
### `LMTES_IND_RSGOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_AUD_LIMITES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | ADTRIA_CNTRLES, DTLLE_CNTRLES | - | -20500: Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites., -20501: Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites.. | Sí | 1 |
| `TRG_HSTRCO_LIMITES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | HSTRCO_LMTES_IND | - | -20500: Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites.. | Sí | 1 |
| `TRG_LMTES_IND_RSGOS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_LMTES_IND_RSGOS, MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
| `TR_LIMITE_DEUDAS` | BEFORE | UPDATE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | - | Sí | 1 |
### `LQDCNES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_LQDCNES_CRM` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | MIG_LQDCNES, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TR_LQD_FCHA` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | LQDCNES_BK | - | -20501: La fecha de pago no se encuentra vigente , -20502: Error en estado de la fecha , -20503: Error insertando auditoria en lqdcnes_bk , -20504: Error insertando auditoria en lqdcnes_bk  | Sí | 0 |
### `LQDCNES_DTLLE`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `AUD_BRRDO` | BEFORE | DELETE | Sí | - | ENABLED | - | - | -20500: Error en trigger AUD_BRRDO, la liquidacion esta terminada, n | No | 0 |
| `TRG_LQDCNES_DTLLE_CRM` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | MIG_LQDCNES_DTLLE, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_LQDCNES_DTLLE_SNSTROS_RN` | AFTER | UPDATE (UPDATE OF "LQT_FCHA_DSDE", "LQT_FCHA_HSTA", "LQT_NMRO_DIAS", "LQT_ESTDO_LQDCION", "LQT_NMRO_SNSTRO") | Sí | NEW.LQT_ESTDO_LQDCION = '03' | ENABLED | MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_VALIDA_FECHA` | BEFORE | UPDATE, INSERT | Sí | - | ENABLED | - | - | -20500: Error en trigger TRG_VALIDA_FECHA, en la consulta del period, -20501: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fech, -20502: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fech, -20503: Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor a | No | 0 |
| `TR_AUD_ACTLZCION` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | ADTRIAS, LQDCNES_DTLLE_BK, LQDCNES_DTLLE_IMG | - | -20500: Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a, -20501: Error en trigger TR_AUD_ACTLZCION.., -20501: Error en trigger TR_AUD_ACTLZCION.., -20500: Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_I | Sí | 0 |
### `PARAMETROS_PROCESO_BATCH`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PARAMETROS_PROCESO_BATCH` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | - | PRP_FECHA_CREA, PRP_FECHA_MOD, PRP_USUARIO_CREA, PRP_USUARIO_MOD | - | Sí | 2 |
### `PLZAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PLZAS_ANTCPDO` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20500: Debe actualizar la marca de pago anticipado porque la forma , -20501: Debe quitar la marca de pago anticipado porque la forma de g, -20500: Debe actualizar la marca de pago anticipado porque la forma , -20501: Debe quitar la marca de pago anticipado porque la forma de g, -20502: Esta intentando actualizar a una forma de giro que tiene fec | No | 1 |
| `TRG_PLZAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_PLZAS | - | - | No | 1 |
| `TRG_PLZAS_FAC` | AFTER | UPDATE | Sí | - | ENABLED | ESTDOS_PLZAS, HSTRCOS_PLZAS | - | -20501: Error guardando auditor�a de la p�liza  | Sí | 1 |
### `PROCESOS_BATCH_SAI`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PROCESOS_BATCH_SAI` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | - | PRS_FECHA_CREA, PRS_FECHA_MOD, PRS_USUARIO_CREA, PRS_USUARIO_MOD | - | Sí | 2 |
### `RSGOS_RCBOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RCBOS_AUX_POL_IND` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | RSGOS_RCBOS_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - S, -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: , -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: , -20002: Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud:  | No | 1 |
### `RSGOS_RCBOS_AMPRO`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | RSGOS_RCBOS_AMPRO_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_I, -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicit, -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicit | No | 1 |
### `RSGOS_RCBOS_AVLOR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | AFTER | INSERT | Sí | - | ENABLED | RSGOS_RCBOS_AVLOR_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_I, -20001: Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicit | No | 1 |
### `RSGOS_RCBOS_NITS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | AFTER | INSERT | Sí | - | ENABLED | RSGOS_RCBOS_NITS_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IN, -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu, -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu | No | 1 |
### `RSGOS_RCBOS_NVDAD`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_NOV_CREAREGINOVEDAD` | AFTER | INSERT, DELETE | Sí | - | ENABLED | - | - | - | No | 1 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | RSGOS_RCBOS_NVDAD_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_I, -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicit, -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicit | No | 1 |
### `RSGOS_RCBOS_NVLOR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | AFTER | INSERT | Sí | - | ENABLED | RSGOS_RCBOS_NVLOR_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_I, -20001: Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicit | No | 1 |
### `RSGOS_RCBO_VLOR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | RSGOS_RCBO_VLOR_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND, -20001: Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud | No | 1 |
### `RSGOS_VGNTES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `RVI_UK` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 1 |
### `RSGOS_VGNTES_AMPRO`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ADT_TASAS` | BEFORE | UPDATE | Sí | - | ENABLED | ADTRIA_CMBIO_TSA | - | -20101: Error al insertar Auditoria de Cambio de Tasas | Sí | 1 |
| `TRG_RVA_ASIS` | BEFORE | INSERT | Sí | - | ENABLED | - | RVA_VLOR_BSE_INDCE | - | No | 1 |
| `TR_CNV_ASEGURADOS` | BEFORE | INSERT | Sí | - | ENABLED | CNV_ASEGURADOS, CNV_RADICACIONES | RVA_TSA_AMPRO, RVA_VLOR_PRMA_ANUAL, RVA_VLOR_PRMA_NTA | -25002: Error en la B�squeda del Iva., -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES, -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES, -20102: Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES  | No | 1 |
### `RSGOS_VGNTES_AVLOR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_AUMENTO_HOGAR` | AFTER | UPDATE | No | - | ENABLED | - | - | -20501: Error en consulta del amparo.., -20501: , -20501: Erorr en prc_aumento_hogar.., -20502: Error en el valor asegurado.., -20503: La fecha de ingreso al seguro es nula.., -20504: Error en la fecha de ingreso al seguro.., -20505: Error consultando la fecha de pago de la p�liza.., -20506: Error en la consulta de la p�liza.. | No | 1 |
| `TRG_AUMNTO_HOGAR` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | - | No | 1 |
| `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20010: No se permite registrar valores negativos para las solicitud | No | 1 |
| `TRG_DEUDA_VASGRDO` | AFTER | UPDATE, DELETE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado admon en deudas clientes , -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG | No | 1 |
| `TR_VLOR_RVA` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20010: Error en el trigger. El valor de la tabla de valores no exis, -20011: Error en el trigger consultando el valor de la tabla de valo, -20012: Error en la transaccion. El valor del concepto en la tabla d, -20012: Error en la transaccion. El valor del concepto no puede ser  | No | 1 |
| `TR_VLOR_RVL` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20501: No encontr� la parametrizaci�n del concepto , -20502: Error obteniendo el valor base del concepto , -20503: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amp, -20504: Error en el trigger TR_VLOR_RVL. Consultando el valor de la , -20505: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlr, -20506: Error en el trigger TR_VLOR_RVL. Consultando el valor total , -20507: Error en la trigger TR_VLOR_RVL. El valor asegurado no es ig | No | 1 |
### `RSGOS_VGNTES_NVDDES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_NOV_CREAREGNOVEDAD` | AFTER | INSERT, DELETE | Sí | - | ENABLED | - | - | - | No | 1 |
| `TRI_FCHA_NVDAD` | BEFORE | UPDATE, INSERT | Sí | - | ENABLED | - | - | -20002: Error en trigger, la fecha de novedad no puede ser mayor a l, -20004: Error en trigger, la fecha de novedad no puede ser mayor a l | No | 1 |
| `TR_CNV_INTEGRAL` | BEFORE | INSERT | Sí | - | ENABLED | - | RIVN_VLOR_DFRNCIA | -20107: Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes. | No | 1 |
### `VLRES_DDAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `B_VLRES_DDAS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | VLRES_DDAS_IMG | - | - | Sí | 0 |
| `TRG_VLRES_DDAS` | BEFORE | DELETE | Sí | - | ENABLED | - | - | -20500: El concepto  | No | 0 |
| `TRG_VLRES_DDAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_VLRES_DDAS | - | - | No | 0 |
### `VLRES_LQDCION`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_VLRES_LQDCION_CRM` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_VLRES_LQDCION | - | - | No | 0 |
| `TRI_ACT_DDAS` | AFTER | UPDATE, INSERT | Sí | - | ENABLED | DDAS_PLZAS, VLRES_DDAS | - | -20501: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> , -20506: Error consultando el tipo del concepto... , -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz, -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz, -20503: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> , -20504: No actualiz� deudas polizas de la desocupacion , -20505: Error actualizando deudas polizas de la desocupacion , -20506: No actualiz� la deuda del inquilino en la desocupacion , -20507: Error actualizando la deuda del inquilino en la desocupacion, -20504: No actualiz� deudas polizas de la desocupacion , -20505: Error actualizando deudas polizas de la desocupacion  | No | 0 |
| `TRI_ACT_LIQUI` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | VLRES_LQDCION_BK, VLRES_LQDCION_IMG | - | -20501: El concepto para la liquidacion no es valido., -20020: Error en el trigger TRI_ACT_LIQUI , -20020: Error en el trigger TRI_ACT_LIQUI , -20020: Error en el trigger TR_ACT_LIQ.AL INSERTAR, -20021: Error en el trigger TRI_ACT_LIQUI. | Sí | 0 |
| `TRI_DDCNES_ATMTCAS` | AFTER | UPDATE | Sí | - | ENABLED | ADTRIAS | - | -20020: Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS , -20021: Error en el trigger TRI_DDCNES_ATMTCAS  | Sí | 0 |
### `VLRES_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_HSTRCO_VLRES` | AFTER | UPDATE, DELETE | Sí | - | ENABLED | HSTRCO_VLRES_SNSTROS | - | -20500: Error en trigger TRG_HSTRCO_VLRES. insertando los historicos | Sí | 0 |
| `TRG_LIMITE_SNSTRO` | AFTER | INSERT | Sí | - | ENABLED | LMTES_IND_RSGOS | - | -20500: Error en la consulta del siniestro en trigger TRG_LIMITE_SNS, -20500: Error en trigger TRG_LIMITE_SNSTRO. Obteniendo l�mite de ind, -20501: Error insertando el limite de indemnizacion del siniestro.  | Sí | 0 |
| `TRG_VLRES_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_VLRES_SNSTROS | - | - | No | 0 |
| `TR_VLDAR_VLRES` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20500: Error en trigger TR_VLDAR_VLRES. El valor avisado no puede s, -20500: Error en trigger TR_VLDAR_VLRES. El valor constituido no pue | No | 0 |

## 2. Cascada de escrituras

Cada fila es una escritura (de la forma o de un objeto analizado) que dispara triggers.

| Origen | Tabla | Operaciones | Triggers que se disparan |
|---|---|---|---|
| `FU_ACTUALIZA_DEUDA` | `VLRES_DDAS` | DELETE, INSERT, UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `FU_BORRA_CONCEPTO_DEUDA` | `VLRES_DDAS` | DELETE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES` | INSERT | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES_DTLLE` | INSERT | `TRG_LQDCNES_DTLLE_CRM`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `VLRES_LQDCION` | INSERT, UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| `PKG_CONTROL_LOGS.PRC_ACTUALIZA_EST` | `PROCESOS_BATCH_SAI` | UPDATE | `TRG_PROCESOS_BATCH_SAI` |
| `PKG_CONTROL_LOGS.PRC_EJEC` | `DETALLE_PROCESOS_BATCH` | INSERT | `TRG_DETALLE_PROCESOS_BATCH` |
| `PKG_CONTROL_LOGS.PRC_EJEC` | `ERRORES_PROCESO_BATCH` | INSERT | `TRG_ERRORES_PROCESO_BATCH` |
| `PKG_CONTROL_LOGS.PRC_EJEC` | `PARAMETROS_PROCESO_BATCH` | INSERT | `TRG_PARAMETROS_PROCESO_BATCH` |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | `DDCCNES_AUTMTCAS` | DELETE | `TRG_DDCCNES_AUTMTCAS`, `TRG_DDCCNES_AUTMTCAS_CRM` |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | `LQDCNES_DTLLE` | DELETE | `AUD_BRRDO`, `TRG_LQDCNES_DTLLE_CRM`, `TR_AUD_ACTLZCION` |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | `VLRES_DDAS` | UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | `VLRES_LQDCION` | DELETE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_LIQUI` |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_CONCEPTOS` | `VLRES_DDAS` | INSERT, UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO` | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` | `LQDCNES_DTLLE` | UPDATE | `TRG_LQDCNES_DTLLE_CRM`, `TRG_LQDCNES_DTLLE_SNSTROS_RN`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | `RSGOS_RCBOS_AVLOR` | INSERT, UPDATE | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | `RSGOS_VGNTES_AVLOR` | INSERT, UPDATE | `TRG_AUMENTO_HOGAR`, `TRG_AUMNTO_HOGAR`, `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA`, `TRG_DEUDA_VASGRDO`, `TR_VLOR_RVA`, `TR_VLOR_RVL` |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | `RSGOS_RCBO_VLOR` | INSERT, UPDATE | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | `RSGOS_RCBO_VLOR` | INSERT, UPDATE | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` |
| `PKG_OPERACION.PRC_AMPAROS` | `RSGOS_RCBOS_AMPRO` | INSERT, UPDATE | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` |
| `PKG_OPERACION.PRC_AMPAROS` | `RSGOS_VGNTES_AMPRO` | INSERT, UPDATE | `ADT_TASAS`, `TRG_RVA_ASIS`, `TR_CNV_ASEGURADOS` |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | `RSGOS_RCBOS_NITS` | INSERT | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | `DATOS_CONTRATOS` | DELETE | `TRG_DATOS_CONTRATO` |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | `RSGOS_VGNTES_AVLOR` | DELETE | `TRG_DEUDA_VASGRDO` |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | `RSGOS_VGNTES_NVDDES` | DELETE | `TRG_NOV_CREAREGNOVEDAD` |
| `PKG_OPERACION.PRC_INGRESOS` | `RSGOS_RCBOS` | INSERT, UPDATE | `TRG_RGOS_RCBOS_AUX_POL_IND` |
| `PKG_OPERACION.PRC_INGRESOS` | `RSGOS_VGNTES` | INSERT, UPDATE | `RVI_UK` |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | `RSGOS_RCBOS_NVDAD` | INSERT, UPDATE | `TRG_NOV_CREAREGINOVEDAD`, `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | `RSGOS_RCBOS_NVLOR` | INSERT, UPDATE | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | `RSGOS_VGNTES_NVDDES` | INSERT, UPDATE | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | `CRTFCDOS` | INSERT | `TRG_DOBLE_CRTFCDO`, `TRG_DOBLE_CRTFCDO_AFT` |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `CRTFCDOS` | UPDATE | `TR_ACT_CER` |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `PLZAS` | UPDATE | `TRG_PLZAS_ANTCPDO`, `TRG_PLZAS_CRM`, `TRG_PLZAS_FAC` |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `RSGOS_VGNTES_AMPRO` | UPDATE | `ADT_TASAS` |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `RSGOS_VGNTES_NVDDES` | INSERT, UPDATE | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `PKG_SINIESTRO_DESEMPLEO.PRC_INS_ERRORES_INTERFAZ` | `INCONSISTENCIAS_DEUDAS` | INSERT | `TRG_SECUENCIA_INCONSISTENCIAS`, `TRG_VALIDA_ERROR_DEUDA` |
| `TASAS` | `RSGOS_VGNTES_AMPRO` | UPDATE | `ADT_TASAS` |
| `TRG_ACTUALIZA_ESTADO` | `DETALLE_CASOS_COBRAR` | UPDATE | `TRG_DETALLE_CASOS`, `TRG_DT_CSOS_CBRAR_SNSTROS_RN` |
| `TRG_ACTUALIZA_ESTADO` | `INCONSISTENCIAS_DEUDAS` | INSERT | `TRG_SECUENCIA_INCONSISTENCIAS`, `TRG_VALIDA_ERROR_DEUDA` |
| `TRG_CALIFICAR_CASO` | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| `TRG_CLASIFICACION_SINIESTRO` | `CAUSALES_CLASIFICACION_CASO` | INSERT | `TRG_CALIFICAR_CASO`, `TRG_CAUSALES_CASO` |
| `TRG_LIMITE_SNSTRO` | `LMTES_IND_RSGOS` | INSERT, UPDATE | `TRG_AUD_LIMITES`, `TRG_HSTRCO_LIMITES`, `TRG_LMTES_IND_RSGOS_CRM`, `TR_LIMITE_DEUDAS` |
| `TRG_VALDA_VLD` | `VLRES_DDAS` | INSERT | `TRG_VLRES_DDAS_CRM` |
| `TRI_ACT_DDAS` | `DDAS_PLZAS` | UPDATE | `TRG_DDAS_PLZAS_CRM`, `TR_BRRDO_DDAS_PLZAS`, `TR_EST_DDA_POL`, `TR_MRCAS_CMPRMSO` |
| `TRI_ACT_DDAS` | `VLRES_DDAS` | UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `TR_MRCAS_CMPRMSO` | `CMPRMSOS_RNTGROS` | UPDATE | `TR_ESTDO_CMPRMSO` |
| forma | `AMNTOS_SNSTROS` | DELETE, INSERT, UPDATE | `AUD_AMNTOS_SNSTROS`, `TRG_AMNTOS_SNSTROS_CRM` |
| forma | `AMPROS_SNSTROS` | DELETE, INSERT, UPDATE | `CO532_TR_INSERTA_SINIESTRO`, `TRG_AMPROS_SNSTROS_CRM`, `TR_DEUDAS_CLIENTES` |
| forma | `AVSOS_SNSTROS` | DELETE, INSERT, UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_CLASIFICACION_SINIESTRO`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| forma | `CASOS_CBRNZA` | INSERT, UPDATE | `TRG_ACTLZA_AVSOS` |
| forma | `DDAS_ARRNDTRIOS` | INSERT | `TRG_DEUDOR_DEUDAS`, `TRG_INDUCCIONES_DDAS` |
| forma | `DDAS_VGNTES_ARRNDMNTOS` | DELETE, INSERT, UPDATE | `AUT_ESTDOS_DVA` |
| forma | `LQDCNES` | DELETE | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| forma | `LQDCNES_DTLLE` | DELETE, UPDATE | `AUD_BRRDO`, `TRG_LQDCNES_DTLLE_CRM`, `TRG_LQDCNES_DTLLE_SNSTROS_RN`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| forma | `VLRES_DDAS` | DELETE, INSERT, UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| forma | `VLRES_LQDCION` | DELETE, UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| forma | `VLRES_SNSTROS` | DELETE, INSERT, UPDATE | `TRG_HSTRCO_VLRES`, `TRG_LIMITE_SNSTRO`, `TRG_VLRES_SNSTROS_CRM`, `TR_VLDAR_VLRES` |

## 3. Rutinas de paquetes y rutinas sueltas

Incluye las rutinas del mismo paquete que alcanza la rutina invocada.

| Rutina | Args | Estado | Visibilidad | Límites | Lee | Escribe | Llama a (otros objetos) | Transacción | Nivel |
|---|---|---|---|---|---|---|---|---|---|
| `ACT_CONSEC` | 1 | DESCONOCIDO | publica | verificados | NMRCION_PLZAS_IND, PLZAS | INSERT NMRCION_PLZAS_IND, UPDATE NMRCION_PLZAS_IND | - | COMMIT, (autónoma) | 0 |
| `BUSCAR_CERTIFICADO` | 4 | DESCONOCIDO | publica | verificados | PLZAS | - | BUSCAR_PERIODO | - | 0 |
| `BUSCAR_PERIODO` | 1 | DESCONOCIDO | publica | verificados | PRMTROS | - | - | - | 1 |
| `CLIENTE_RESTRINGIDO` | 3 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `DEDUCIBLES` | 11 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO, PRMTROS, RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | - | - | - | 0 |
| `DEUDA` | 1 | DESCONOCIDO | publica | verificados | DDAS_VGNTES_ARRNDMNTOS | - | - | - | 0 |
| `ENVIAR_CORREO` | 4 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `FECHA_INGRESO_SEG` | 5 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | - | - | - | 0 |
| `FECHA_RETIRO_SEG` | 5 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `FUN_FCHA_INGRSO` | 5 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | - | - | - | 0 |
| `FUN_PERMISO_USUARIO` | 2 | DESCONOCIDO | publica | verificados | ROLES_USRIOS | - | - | - | 0 |
| `FU_ACTUALIZA_DEUDA` | 2 | DESCONOCIDO | publica | verificados | AVSOS_SNSTROS, VLRES_DDAS, VLRES_PRDCTO, VLRES_SNSTROS | DELETE VLRES_DDAS, INSERT VLRES_DDAS, UPDATE VLRES_DDAS | - | - | 0 |
| `FU_BORRA_CONCEPTO_DEUDA` | 5 | DESCONOCIDO | publica | verificados | - | DELETE VLRES_DDAS | - | - | 0 |
| `FU_RESTA_MES30` | 3 | DESCONOCIDO | publica | verificados | - | - | F_ESBISIESTO | - | 0 |
| `F_ESBISIESTO` | 1 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `F_NMRCION_SNSTROS` | 1 | DESCONOCIDO | publica | verificados | NMRCION_SNSTROS | UPDATE NMRCION_SNSTROS | - | - | 0 |
| `F_VALORES_ASEGURADOS` | 6 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS_AVLOR, RSGOS_VGNTES_AVLOR, SLCTDES_ESTDIOS | - | PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.FUN_TRFCION_EXTERNA | - | 0 |
| `IBUSCA_ARRENDATARIO` | 5 | DESCONOCIDO | publica | verificados | ARRNDTRIOS, PRSNAS, RSGOS_VGNTES | - | PK_TERCEROS.F_NOMBRES | - | 0 |
| `IBUSCA_POLIZA` | 9 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS, RSGOS_VGNTES | - | PK_TERCEROS.F_NOMBRES | - | 0 |
| `INSERTAR_AUDITORIA` | 19 | DESCONOCIDO | publica | verificados | - | INSERT ADTRIAS | - | - | 0 |
| `INSERTA_CONCEPTO_LIQUIDACION` | 17 | DESCONOCIDO | publica | verificados | LQDCNES, LQDCNES_DTLLE, VLRES_PRDCTO | INSERT LQDCNES, INSERT LQDCNES_DTLLE, INSERT VLRES_LQDCION, UPDATE VLRES_LQDCION | - | - | 0 |
| `INTERFAZ_CONTABLE` | 16 | DESCONOCIDO | publica | verificados | A5022600, A5022600_TRONADOR, CDGOS_RCDO_RTGRO, CNCPTOS_DTLLE_RCBOS, CNTAS_CNTBLES, CNVRSION_TRNDOR, IAS110, IAS712, INTRFAZ_CNTBLE, PRMTROS | INSERT INTRFAZ_CNTBLE, UPDATE INTRFAZ_CNTBLE | PK_TERCEROS.F_NOMBRES | - | 1 |
| `NOVEDAD_JURIDICO` | 2 | DESCONOCIDO | publica | verificados | AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS | - | - | - | 1 |
| `NOVEDAD_JURIDICO_AMPARO` | 3 | DESCONOCIDO | publica | verificados | AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS | - | - | - | 1 |
| `PKG_CNTROL_RESERVA.PRC_GENERA_LOG` | 3 | DESCONOCIDO | publica | verificados | PROCESOS_BATCH_SAI | - | PKG_CONTROL_LOGS.PRC_ACTUALIZA_EST, PKG_CONTROL_LOGS.PRC_EJEC | - | 0 |
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | 4 | DESCONOCIDO | publica | verificados | AVSOS_SNSTROS, MVNTOS_RSRVA, PLZAS | INSERT DTLLE_MVNTOS_RSRVA, INSERT MVNTOS_RSRVA | - | ROLLBACK | 0 |
| `PKG_CNTROL_RESERVA.PRC_REF_CODES` | 3 | DESCONOCIDO | publica | verificados | CG_REF_CODES | - | - | - | 0 |
| `PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV` | 12 | DESCONOCIDO | publica | verificados | PRMTROS | - | INTERFAZ_CONTABLE | - | 0 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_ERRPROC` | 0 | DESCONOCIDO | publica | verificados | - | - | - | - | 1 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_PARAMPROC` | 0 | DESCONOCIDO | publica | verificados | - | - | - | - | 1 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_PROC` | 0 | DESCONOCIDO | publica | verificados | - | - | - | - | 1 |
| `PKG_CONTROL_LOGS.PRC_ACTUALIZA_EST` | 2 | DESCONOCIDO | publica | verificados | - | UPDATE PROCESOS_BATCH_SAI | - | COMMIT, (autónoma) | 1 |
| `PKG_CONTROL_LOGS.PRC_EJEC` | 11 | DESCONOCIDO | publica | verificados | - | INSERT DETALLE_PROCESOS_BATCH, INSERT ERRORES_PROCESO_BATCH, INSERT PARAMETROS_PROCESO_BATCH | - | COMMIT, ROLLBACK, (autónoma) | 1 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | 7 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO, DIRECCIONES, RSGOS_VGNTES_AVLOR, VLRES_PRDCTO | - | - | - | 1 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | 1 | DESCONOCIDO | publica | verificados | CRTFCDOS, PLZAS | - | - | - | 1 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_RET_MENSAJE_ERROR` | 1 | DESCONOCIDO | publica | verificados | - | - | - | - | 1 |
| `PKG_OBJETAR_SUBSANAR.FUN_CDGO_RECUP` | 1 | DESCONOCIDO | publica | verificados | VLRES_PRDCTO | - | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | 2 | DESCONOCIDO | publica | verificados | DDCCNES_AUTMTCAS, LQDCNES_DTLLE, VLRES_LQDCION | DELETE DDCCNES_AUTMTCAS, DELETE LQDCNES_DTLLE, DELETE VLRES_LQDCION, UPDATE VLRES_DDAS | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_CONCEPTOS` | 8 | DESCONOCIDO | publica | verificados | VLRES_DDAS | INSERT VLRES_DDAS, UPDATE VLRES_DDAS | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO` | 3 | DESCONOCIDO | publica | verificados | - | UPDATE AVSOS_SNSTROS | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP` | 4 | DESCONOCIDO | publica | verificados | VLRES_DDAS, VLRES_DDAS_TMP | DELETE VLRES_DDAS_TMP, INSERT VLRES_DDAS_TMP | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` | 10 | DESCONOCIDO | publica | verificados | ORDNES_PGO, VLRES_DDAS | UPDATE ORDNES_PGO | - | - | 0 |
| `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` | 2 | DESCONOCIDO | publica | verificados | LQDCNES_DTLLE, VLRES_LQDCION | UPDATE LQDCNES_DTLLE | - | - | 0 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | 1 | DESCONOCIDO | publica | verificados | PLZAS | - | - | - | 0 |
| `PKG_OPERACION.FUN_DESTINO_SOLICITUD` | 1 | DESCONOCIDO | publica | verificados | SLCTDES_ESTDIOS | - | - | - | 0 |
| `PKG_OPERACION.FUN_DIVISION_DIRECCION` | 1 | DESCONOCIDO | publica | verificados | DIRECCIONES | - | - | - | 0 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | 4 | DESCONOCIDO | publica | verificados | PRMTROS | - | - | - | 0 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | 1 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | 1 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | 1 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO, VLRES_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_TIENE_RETIRO` | 3 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES | - | - | - | 0 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | 2 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO | - | - | - | 1 |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | 1 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | 5 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | 4 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_VALOR` | 5 | DESCONOCIDO | publica | verificados | TRFA_AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALOR_CONCEPTO` | 2 | DESCONOCIDO | publica | verificados | VLRES_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | 17 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS_AVLOR, RSGOS_VGNTES_AVLOR | INSERT RSGOS_RCBOS_AVLOR, INSERT RSGOS_VGNTES_AVLOR, UPDATE RSGOS_RCBOS_AVLOR, UPDATE RSGOS_VGNTES_AVLOR | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | 12 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBO_VLOR, RSGOS_VGNTES_VLRES | INSERT RSGOS_RCBO_VLOR, INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_RCBO_VLOR, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | 13 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBO_VLOR, RSGOS_VGNTES_VLRES, VLRES_PRDCTO | DELETE RSGOS_VGNTES_VLRES, INSERT RSGOS_RCBO_VLOR, INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_RCBO_VLOR, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_AMPAROS` | 28 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AMPRO_AUX_POL_IND, RSGOS_VGNTES_AMPRO | INSERT RSGOS_RCBOS_AMPRO, INSERT RSGOS_VGNTES_AMPRO, UPDATE RSGOS_RCBOS_AMPRO, UPDATE RSGOS_VGNTES_AMPRO | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | 11 | DESCONOCIDO | publica | verificados | ARRNDTRIOS, PLZAS, RSGOS_RCBOS_NITS, RSGOS_VGNTES_NITS | INSERT RSGOS_RCBOS_NITS, INSERT RSGOS_VGNTES_NITS | CLIENTE_RESTRINGIDO | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | 7 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_NVLOR | DELETE AUMENTOS_CONTRATOS, DELETE DATOS_CONTRATOS, DELETE RSGOS_VGNTES, DELETE RSGOS_VGNTES_AMPRO, DELETE RSGOS_VGNTES_AVLOR, DELETE RSGOS_VGNTES_NITS, DELETE RSGOS_VGNTES_NVDDES, DELETE RSGOS_VGNTES_NVLOR, DELETE RSGOS_VGNTES_VLRES, DELETE SLCTDES_VGNTES | - | - | 0 |
| `PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD` | 24 | DESCONOCIDO | publica | verificados | - | - | FU_RESTA_MES30 | - | 0 |
| `PKG_OPERACION.PRC_INGRESOS` | 19 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS, RSGOS_RCBOS_AUX_POL_IND, RSGOS_VGNTES | INSERT RSGOS_RCBOS, INSERT RSGOS_VGNTES, INSERT SLCTDES_VGNTES, UPDATE RSGOS_RCBOS, UPDATE RSGOS_VGNTES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | 18 | DESCONOCIDO | publica | verificados | PLZAS, RSGOS_RCBOS_NVDAD_AUX_POL_IND, RSGOS_RCBOS_NVLOR, RSGOS_VGNTES_NVDDES | INSERT RSGOS_RCBOS_NVDAD, INSERT RSGOS_RCBOS_NVLOR, INSERT RSGOS_VGNTES_NVDDES, INSERT RSGOS_VGNTES_NVLOR, UPDATE RSGOS_RCBOS_NVDAD, UPDATE RSGOS_RCBOS_NVLOR, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSGOS_VGNTES_NVLOR | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_LIQUIDACION` | 30 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO, PLZAS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, TRFA_AMPROS_PRDCTO | - | PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, TASAS | - | 0 |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | 30 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, TRFA_AMPROS_PRDCTO | - | TASAS | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_NOVEDADES` | 23 | DESCONOCIDO | publica | verificados | AMPROS_PRDCTO, ARRNDTRIOS, PRMTROS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, TRFA_AMPROS_PRDCTO, VLRES_PRDCTO | - | INSERTAR_AUDITORIA, TASAS, TRAER_FECHA_RETIRO | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_VALIDAR_ANULADO` | 5 | DESCONOCIDO | publica | verificados | ARRNDTRIOS, RSLTDOS_ARRNDTRIOS | - | - | - | 0 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | 26 | DESCONOCIDO | publica | verificados | ARRNDTRIOS, ASGRDOS_AMPROS, AVSOS_SNSTROS, CNSCTVOS_EXTRCTOS, CRTFCDOS, FCHAS_PGO, PLZAS, PRMTROS, RASEGURADOS, ROLES_USRIOS, RSGOS_RCBOS, RSGOS_RCBOS_NVDAD, RSGOS_VGNTES, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_NVDDES, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, SLCTDES_ESTDIOS, TRFA_AMPROS_PRDCTO | INSERT CRTFCDOS, INSERT RSGOS_CON_SNSTROS | BUSCAR_CERTIFICADO, BUSCAR_PERIODO, FECHA_INGRESO_SEG, FU_RESTA_MES30, NOVEDAD_JURIDICO, NOVEDAD_JURIDICO_AMPARO, PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE | - | 0 |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | 35 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | INSERT ACMLDOS_AMPRO, INSERT NVDDES, INSERT RSGOS_VGNTES_NVDDES, INSERT RSMEN_NVDDES_CRTFCDO, UPDATE ACMLDOS_AMPRO, UPDATE CRTFCDOS, UPDATE NVDDES, UPDATE PLZAS, UPDATE RSGOS_VGNTES_AMPRO, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSMEN_NVDDES_CRTFCDO | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_VALOR_BASE` | 8 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_VLRES, VLRES_PRDCTO | INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO` | 13 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | 3 | DESCONOCIDO | publica | verificados | FORMAS_GIRO, POLIZAS_CIERRES | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | 4 | DESCONOCIDO | publica | verificados | FORMAS_GIRO, POLIZAS_CIERRES | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | 3 | DESCONOCIDO | publica | verificados | PLZAS | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | 1 | DESCONOCIDO | publica | verificados | FORMAS_GIRO | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN` | 1 | DESCONOCIDO | publica | verificados | FORMAS_GIRO | - | - | - | 0 |
| `PKG_SINIESTROS.VALIDA_ORDEN_FECHA` | 1 | DESCONOCIDO | publica | verificados | FCHAS_PGO | - | - | - | 0 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES` | 1 | DESCONOCIDO | publica | verificados | PD_DETALLE_POLIZAS | - | - | - | 0 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA` | 1 | DESCONOCIDO | publica | verificados | PD_DETALLE_POLIZAS | - | - | - | 0 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` | 1 | DESCONOCIDO | publica | verificados | PD_DETALLE_POLIZAS | - | - | - | 0 |
| `PKG_SINIESTRO_DESEMPLEO.PRC_INS_ERRORES_INTERFAZ` | 3 | DESCONOCIDO | publica | verificados | - | INSERT INCONSISTENCIAS_DEUDAS | - | - | 0 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | 8 | DESCONOCIDO | publica | verificados | - | INSERT AUDITORIA_RESTRING | - | - | 0 |
| `PK_TERCEROS.F_NOMBRES` | 2 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `TASAS` | 0 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_AMPRO | UPDATE RSGOS_VGNTES_AMPRO | - | COMMIT | 1 |
| `TRAER_FECHA_RETIRO` | 9 | DESCONOCIDO | publica | verificados | RSGOS_RCBOS_NVDAD | - | - | ROLLBACK | 1 |

## 4. Control transaccional de la base

COMMIT y ROLLBACK (no autónomos) alcanzables desde cada rutina que invoca la forma. Son la fuente de la sección de transacción del diseño.

| Rutina invocada | Sentencia | Dónde | Ruta de llamadas |
|---|---|---|---|
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | ROLLBACK | `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` L194, L205 | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` L8613, L8671, L8752, L8791, L8835, L8912, L9008, L9047 | PKG_OPERACION.PRC_ACTUALIZA_AMPAROS |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALOR` L6307, L6349, L6417, L6444, L6475, L6517, L6585, L6612 | PKG_OPERACION.PRC_ACTUALIZA_VALOR |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALORES` L6699, L6763, L6782, L6824, L6879, L6905, L6926, L6990, L7009, L7051, L7106, L7132 | PKG_OPERACION.PRC_ACTUALIZA_VALORES |
| `PKG_OPERACION.PRC_AMPAROS` | ROLLBACK | `PKG_OPERACION.PRC_AMPAROS` L7686, L7720, L7816, L7840, L7877, L8002, L8091, L8148, L8257, L8398, L8487 | PKG_OPERACION.PRC_AMPAROS |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | ROLLBACK | `PKG_OPERACION.PRC_ARRENDATARIOS` L7298, L7347, L7383, L7402, L7455, L7504, L7540 | PKG_OPERACION.PRC_ARRENDATARIOS |
| `PKG_OPERACION.PRC_INGRESOS` | ROLLBACK | `PKG_OPERACION.PRC_INGRESOS` L5431, L5465, L5546, L5552, L5557, L5582, L5615, L5700, L5704, L5729, L5810, L5814, L5839, L5893, L5974, L5980, L5985, L6067, L6071, L6096, L6178, L6182, L6207 | PKG_OPERACION.PRC_INGRESOS |
| `PKG_OPERACION.PRC_INGRESOS` | ROLLBACK | `TRG_RGOS_RCBOS_AUX_POL_IND` L241 | PKG_OPERACION.PRC_INGRESOS ? TRG_RGOS_RCBOS_AUX_POL_IND |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | ROLLBACK | `PKG_OPERACION.PRC_INSERTA_NOVEDAD` L9244, L9272, L9294, L9347, L9374, L9392, L9423, L9427, L9489, L9512, L9543, L9564, L9591, L9596, L9626, L9656, L9785, L9806, L9824, L9855, L9859, L9921, L9944, L9975, L9996, L10023, L10028, L10058, L10088 | PKG_OPERACION.PRC_INSERTA_NOVEDAD |
| `PKG_OPERACION.PRC_LIQUIDACION` | COMMIT | `TASAS` L50 | PKG_OPERACION.PRC_LIQUIDACION ? TASAS |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | ROLLBACK | `PKG_OPERACION.PRC_LIQUIDACION_T` L1719 | PKG_OPERACION.PRC_LIQUIDACION_T |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | COMMIT | `TASAS` L50 | PKG_OPERACION.PRC_LIQUIDACION_T ? TASAS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_NOVEDADES` L11773, L11784, L11810, L11839, L11843, L11889, L11969, L12013, L12040, L12059, L12080, L12102, L12142, L12171, L12200, L12249, L12302 | PKG_OPERACION.PRC_NOVEDADES |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` L8613, L8671, L8752, L8791, L8835, L8912, L9008, L9047 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_AMPAROS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALOR` L6307, L6349, L6417, L6444, L6475, L6517, L6585, L6612 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALOR |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALORES` L6699, L6763, L6782, L6824, L6879, L6905, L6926, L6990, L7009, L7051, L7106, L7132 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALORES |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_AMPAROS` L7686, L7720, L7816, L7840, L7877, L8002, L8091, L8148, L8257, L8398, L8487 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_AMPAROS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_ARRENDATARIOS` L7298, L7347, L7383, L7402, L7455, L7504, L7540 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ARRENDATARIOS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_INGRESOS` L5431, L5465, L5546, L5552, L5557, L5582, L5615, L5700, L5704, L5729, L5810, L5814, L5839, L5893, L5974, L5980, L5985, L6067, L6071, L6096, L6178, L6182, L6207 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_INSERTA_NOVEDAD` L9244, L9272, L9294, L9347, L9374, L9392, L9423, L9427, L9489, L9512, L9543, L9564, L9591, L9596, L9626, L9656, L9785, L9806, L9824, L9855, L9859, L9921, L9944, L9975, L9996, L10023, L10028, L10058, L10088 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INSERTA_NOVEDAD |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_LIQUIDACION_T` L1719 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_LIQUIDACION_T |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_VALORES_PRIMAS` L10229, L10277, L10332, L10338, L10379, L10422, L10468, L10511, L10556, L10600, L10638, L10660, L10716, L10764, L10827, L10847, L10892, L10900, L10958, L10978, L11023, L11031, L11189, L11230, L11274, L11282, L11318, L11324, L11341, L11358, L11401, L11426, L11442, L11460, L11485 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALORES_PRIMAS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `PKG_OPERACION.PRC_VALOR_BASE` L12370, L12385, L12392 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALOR_BASE |
| `PKG_OPERACION.PRC_NOVEDADES` | COMMIT | `TASAS` L50 | PKG_OPERACION.PRC_NOVEDADES ? TASAS |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `TRAER_FECHA_RETIRO` L28 | PKG_OPERACION.PRC_NOVEDADES ? TRAER_FECHA_RETIRO |
| `PKG_OPERACION.PRC_NOVEDADES` | ROLLBACK | `TRG_RGOS_RCBOS_AUX_POL_IND` L241 | PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS ? TRG_RGOS_RCBOS_AUX_POL_IND |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | ROLLBACK | `PKG_OPERACION.PRC_VALORES_PRIMAS` L10229, L10277, L10332, L10338, L10379, L10422, L10468, L10511, L10556, L10600, L10638, L10660, L10716, L10764, L10827, L10847, L10892, L10900, L10958, L10978, L11023, L11031, L11189, L11230, L11274, L11282, L11318, L11324, L11341, L11358, L11401, L11426, L11442, L11460, L11485 | PKG_OPERACION.PRC_VALORES_PRIMAS |
| `PKG_OPERACION.PRC_VALOR_BASE` | ROLLBACK | `PKG_OPERACION.PRC_VALOR_BASE` L12370, L12385, L12392 | PKG_OPERACION.PRC_VALOR_BASE |

## 5. Errores que lanza la base (`RAISE_APPLICATION_ERROR`)

El paquete debe traducirlos a sus códigos de resultado.

| Objeto | Código | Mensaje | Línea |
|---|---|---|---|
| `ACT_CONSEC` | -20501 | error al actualizar la tabla de numeracion de polizas NMRCION_PLZAS_IND | 43 |
| `ADT_TASAS` | -20101 | Error al insertar Auditoria de Cambio de Tasas | 24 |
| `ANULA_SINIESTRO` | -20501 | Error anulando el siniestro, el estado de pago es incorrecto | 19 |
| `ANULA_SINIESTRO` | -20501 | Error en el estado del siniestro. Esta intentando activar un siniestro anulado | 23 |
| `AUD_BRRDO` | -20500 | Error en trigger AUD_BRRDO, la liquidacion esta terminada, no la puede borrar. | 15 |
| `AUT_ESTDOS_DVA` | -20001 | Error insertando auditoria de los estados de ddas_vgntes_arrndmntos. | 27 |
| `AUT_ESTDOS` | -20001 | Error insertando auditoria de los estados de siniestros. | 31 |
| `CLIENTE_RESTRINGIDO` | -20501 | - | 19 |
| `CLIENTE_RESTRINGIDO` | -20501 | Error convirtiendo el tipo de identificacion del tercero | 21 |
| `CLIENTE_RESTRINGIDO` | -20501 | ERROR CONSULTANDO CLIENTE RESTRINGIDO | 40 |
| `DEDUCIBLES` | -20501 | Error . ERROR AL SACAR SALARIO MINIMO DIARIO | 47 |
| `DEDUCIBLES` | -20501 | Error . ERROR AL SACAR SALARIO MINIMO DIARIO | 50 |
| `DEDUCIBLES` | -20501 | Error . ERROR AL SACAR SALARIO MINIMO MENSUAL | 66 |
| `DEDUCIBLES` | -20501 | Error . ERROR AL SACAR SALARIO MINIMO MENSUAL. DOS PARA EL ANO | 69 |
| `DEDUCIBLES` | -20501 | Error . TIPO DE SALARIO INVALIDO | 77 |
| `DEDUCIBLES` | -20501 | Error . NO ENCONTRO FECHA DE INGRESO DEL AMPARO PARA SABER SI APLICA DEDUCIBLE | 144 |
| `DEDUCIBLES` | -20501 | Error . NO ENCONTRO FECHA DE INGRESO DEL AMPARO PARA SABER SI APLICA DEDUCIBLE | 149 |
| `DEDUCIBLES` | -20501 | Error . ERROR CONSULTANDO FECHA DE INGRESO | 152 |
| `DEDUCIBLES` | -20501 | Error . ERROR CONSULTANDO FECHA DE INGRESO. VGNTES  | 156 |
| `FECHA_INGRESO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo retirado  | 53 |
| `FECHA_INGRESO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo  | 58 |
| `FECHA_RETIRO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo retirado  | 49 |
| `FUN_FCHA_INGRSO` | -20503 | Error consultando la fecha de ingreso del amparo  | 37 |
| `FUN_FCHA_INGRSO` | -20501 | Error consultando la fecha de ingreso de la solicitud  | 42 |
| `F_NMRCION_SNSTROS` | -20500 | Error actualizando la numeraci�n de siniestros  | 21 |
| `F_NMRCION_SNSTROS` | -20501 | Error tomando la numeraci�n de siniestros  | 27 |
| `F_VALORES_ASEGURADOS` | -20501 | - | 59 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20801 | Error insertando los valores de la liquidacion. < CNCPTO_VLOR > | 76 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20801 | Error insertando los valores de la liquidacion. | 108 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20800 | Error actualizando los valores de la liquidacion. | 113 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20803 | No pudo Adicionar la Liquidacion  | 143 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20804 | Error al insertar la liquidacion | 147 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20805 | No pudo Adicionar la Liquidacion  | 157 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20806 | No adiciono la liquidacion, tipo ya existe | 163 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20806 | Error insertando el detalle de la liquidacion. | 214 |
| `INTERFAZ_CONTABLE` | -20501 | Error consultando el tercero en la aplicaci�n de terceros  | 296 |
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | -20577 | - | 130 |
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | -20577 | - | 155 |
| `PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV` | -20574 | - | 1647 |
| `PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV` | -20701 | - | 1658 |
| `PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV` | -20575 | - | 1682 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | El amparo no existe en la aplicaci�n. | 81 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | El concepto no existe en la aplicaci�n. | 93 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error obteniendo la prima de hogar. | 122 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error obteniendo la prima de hogar. | 136 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error en direcci�n  | 166 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20502 | Error en direcci�n  | 169 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20502 | Error en obtener prima de asistencia  | 179 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20550 | NO SE PUEDE CONSULTAR LA POLIZA DEL LOGIN  | 143 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20551 | NO SE PUEDE CONSULTAR EL CERIFICADO DE LA POLIZA  | 156 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20552 | NO SE PUEDE CONSULTAR EL CERIFICADO Y FECHA DE LA POLIZA  | 168 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20553 | NO SE PUEDE CONSULTAR EL CERIFICADO Y FECHA DE LA POLIZA  | 178 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20554 | NO EXISTE POLIZA VIGENTE PARA EL LOGIN  | 183 |
| `PKG_OBJETAR_SUBSANAR.FUN_CDGO_RECUP` | -20003 | Mas de un Concepto Base en VPR_VLOR_BSE para el concepto  | 58 |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | -20022 | Error borrando las deducciones del siniestros  | 839 |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | -20023 | Error borrando las liquidaciones de las deducciones  | 865 |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO` | -20009 | Error actualizando el estado en AVSOS_SNSTROS  | 563 |
| `PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP` | -20014 | Error insertando en la tabla VLRES_DDAS_TMP -  | 605 |
| `PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP` | -20014 | Error eliminando en la tabla VLRES_DDAS_TMP -  | 621 |
| `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` | -20021 | Error actualizando la liquidaci�n en suspendido  | 790 |
| `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` | -20021 | Error actualizando la liquidaci�n en suspendido  | 794 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | -20501 | Error en la consulta de la p�liza.. | 209 |
| `PKG_OPERACION.FUN_DESTINO_SOLICITUD` | -20501 | Error consultando el destino de la solicitud.. | 266 |
| `PKG_OPERACION.FUN_DIVISION_DIRECCION` | -20501 | Error consultando la divisi�n politica de la direci�n del inmueble de la Solicitud.. | 292 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | -20502 | Error consultando el parametro de # de meses hogar. | 901 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | -20010 | Error al consultar el Amparo   | 654 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | -20010 | Error al consultar el Amparo   | 625 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | La ciudad no existe. | 326 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar el amparo.  | 336 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar el amparo.  | 347 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar si tiene servicio de asistencia.  | 361 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | -20501 | Error en la consulta del Amparo. | 821 |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | -20502 | Error en la consulta del N�mero de la secuencia de la p�liza | 1017 |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | -20502 | Error en la consulta del N�mero de la secuencia de la p�liza | 1031 |
| `PKG_OPERACION.FUN_VALOR_CONCEPTO` | -20010 | Error al consultar el Concepto   | 725 |
| `PKG_OPERACION.PRC_LIQUIDACION` | -20501 | - | 1335 |
| `PKG_OPERACION.PRC_LIQUIDACION` | -20501 | - | 1355 |
| `PKG_OPERACION.PRC_LIQUIDACION` | -20501 | - | 1368 |
| `PKG_OPERACION.PRC_LIQUIDACION` | -20501 | - | 1388 |
| `PKG_OPERACION.PRC_LIQUIDACION` | -20501 | - | 1401 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20501 | Error al insertar el certificado de la p�liza  | 3045 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20501 | ERROR BUSCANDO EL CERTIFICADO | 3055 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20505 | ERROR CONSULTANDO EL RESULTADO DE LA SOLICITUD  | 3349 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20507 | - | 3411 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20508 | - | 3413 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20506 | Error en fecha de resultado solicitud | 3604 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20515 | ERROR EN LA CONSULTA DE LA IDENTIFICACION DE LA POLIZA | 4184 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20501 | - | 4705 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | -20505 | No ha sido reportado el ingreso de la solicitud | 4881 |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | -20807 | Error en la consulta de la fecha de pago.. | 637 |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | -20808 | Error en la consulta de la fecha de pago.. | 647 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20910 | Error en la consulta de la forma de giro de la poliza.. | 767 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique.. | 782 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20808 | Error en la consulta de la fecha de pago.. | 818 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20807 | Error en la consulta de la fecha de pago.. | 828 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | -20806 | La poliza no tiene parametrizada secuencia de forma de giro... | 485 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | -20806 | Error en la consulta de forma de giro de la poliza.. | 491 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | -20807 | Error en la consulta del tipo del siniestro.. | 740 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 869 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 873 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 895 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 899 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20502 | Error consultando si el cliente es cliente restringido  | 915 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20501 | Error consultando si el cliente es cliente restringido  | 917 |
| `PK_TERCEROS.F_NOMBRES` | -20700 | error consultando los nombres del tercero  | 414 |
| `TRG_AUD_LIMITES` | -20500 | Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites.. | 39 |
| `TRG_AUD_LIMITES` | -20501 | Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites.. | 48 |
| `TRG_AUMENTO_HOGAR` | -20501 | Error en consulta del amparo.. | 41 |
| `TRG_AUMENTO_HOGAR` | -20501 | - | 85 |
| `TRG_AUMENTO_HOGAR` | -20501 | Erorr en prc_aumento_hogar.. | 89 |
| `TRG_AUMENTO_HOGAR` | -20502 | Error en el valor asegurado.. | 93 |
| `TRG_AUMENTO_HOGAR` | -20503 | La fecha de ingreso al seguro es nula.. | 96 |
| `TRG_AUMENTO_HOGAR` | -20504 | Error en la fecha de ingreso al seguro.. | 100 |
| `TRG_AUMENTO_HOGAR` | -20505 | Error consultando la fecha de pago de la p�liza.. | 104 |
| `TRG_AUMENTO_HOGAR` | -20506 | Error en la consulta de la p�liza.. | 108 |
| `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA` | -20010 | No se permite registrar valores negativos para las solicitudes. | 27 |
| `TRG_CALIFICAR_CASO` | -20501 | Error calificando el caso  | 54 |
| `TRG_CALIFICAR_CASO` | -20502 | Error calificando el caso  | 59 |
| `TRG_CLASIFICACION_SINIESTRO` | -20501 | - | 39 |
| `TRG_DATOS_CONTRATO` | -20501 | - | 61 |
| `TRG_DDCCNES_AUTMTCAS` | -20500 | Error en trigger TRG_DDCCNES_AUTMTCAS. insertando los historicos  | 44 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO . | 44 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado admon en deudas clientes en TRG_DEUDA_VASGRDO  . | 57 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO . | 72 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO . | 87 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO . | 97 |
| `TRG_DEUDA_VASGRDO` | -20506 | Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO . | 109 |
| `TRG_DEUDOR_DEUDAS` | -20501 | Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS  | 35 |
| `TRG_DEUDOR_DEUDAS` | -20502 | Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS  | 46 |
| `TRG_DEUDOR_DEUDAS` | -20503 | Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS  | 61 |
| `TRG_DEUDOR_DEUDAS` | -20504 | Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS  | 77 |
| `TRG_DEUDOR_DEUDAS` | -20505 | Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS  | 88 |
| `TRG_DEUDOR_DEUDAS` | -20506 | Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS  | 103 |
| `TRG_DEUDOR_DEUDAS` | -20505 | Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS  | 117 |
| `TRG_DEUDOR_DEUDAS` | -20506 | Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DEUDAS  | 131 |
| `TRG_DOBLE_CRTFCDO_AFT` | -20019 | Existe un certificado con la misma fecha de producci�n.  | 19 |
| `TRG_HSTRCO_LIMITES` | -20500 | Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites.. | 42 |
| `TRG_HSTRCO_VLRES` | -20500 | Error en trigger TRG_HSTRCO_VLRES. insertando los historicos  | 30 |
| `TRG_INDUCCIONES_DDAS` | -20501 | Error insertando la solicitud en novedades datacr�dito  | 38 |
| `TRG_INDUCCIONES_DDAS` | -20501 | Error consultando la solicitud  | 45 |
| `TRG_LIMITE_SNSTRO` | -20500 | Error en la consulta del siniestro en trigger TRG_LIMITE_SNSTRO.   | 36 |
| `TRG_LIMITE_SNSTRO` | -20500 | Error en trigger TRG_LIMITE_SNSTRO. Obteniendo l�mite de ind.  | 45 |
| `TRG_LIMITE_SNSTRO` | -20501 | Error insertando el limite de indemnizacion del siniestro.  | 58 |
| `TRG_PLZAS_ANTCPDO` | -20500 | Debe actualizar la marca de pago anticipado porque la forma de giro es anticipada.. | 19 |
| `TRG_PLZAS_ANTCPDO` | -20501 | Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada..  | 23 |
| `TRG_PLZAS_ANTCPDO` | -20500 | Debe actualizar la marca de pago anticipado porque la forma de giro es anticipada.. | 29 |
| `TRG_PLZAS_ANTCPDO` | -20501 | Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada..  | 33 |
| `TRG_PLZAS_ANTCPDO` | -20502 | Esta intentando actualizar a una forma de giro que tiene fechas de pago pendientes de cerrar.  | 39 |
| `TRG_PLZAS_FAC` | -20501 | Error guardando auditor�a de la p�liza  | 132 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 31 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_IND - Solicitud:  | 76 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud:  | 157 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud:  | 226 |
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 32 |
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_IND - Solicitud:  | 79 |
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicitud:  | 137 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 32 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IND - Solicitud:  | 77 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud:  | 127 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud:  | 165 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 34 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_IND - Solicitud:  | 80 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud:  | 130 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud:  | 222 |
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 31 |
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_IND - Solicitud:  | 78 |
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicitud:  | 128 |
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 31 |
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND - Solicitud:  | 78 |
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud:  | 124 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | -20001 | No se encuentra Tipo de Plza | 31 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | -20001 | Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - Solicitud:  | 76 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud:  | 150 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | -20001 | Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud:  | 216 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | -20002 | Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud:  | 238 |
| `TRG_VALDA_VLD` | -20501 | Error insertando los conceptos en vlres_ddas al desistir el siniestro | 32 |
| `TRG_VALIDA_FECHA` | -20500 | Error en trigger TRG_VALIDA_FECHA, en la consulta del periodo..  | 23 |
| `TRG_VALIDA_FECHA` | -20501 | Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha..  | 54 |
| `TRG_VALIDA_FECHA` | -20502 | Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha..  | 57 |
| `TRG_VALIDA_FECHA` | -20503 | Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor al �ltimo d�a del periodo actual..  | 65 |
| `TRG_VLRES_DDAS` | -20500 | El concepto  | 30 |
| `TRI_ACT_DDAS` | -20501 | Error en trigger TRI_ACT_DDA.No encontro registro en <LQT>  | 53 |
| `TRI_ACT_DDAS` | -20506 | Error consultando el tipo del concepto...  | 63 |
| `TRI_ACT_DDAS` | -20502 | Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza  | 82 |
| `TRI_ACT_DDAS` | -20502 | Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza  | 100 |
| `TRI_ACT_DDAS` | -20503 | Error en trigger TRI_ACT_DDA.No encontro registro en <LQT>  | 124 |
| `TRI_ACT_DDAS` | -20504 | No actualiz� deudas polizas de la desocupacion  | 186 |
| `TRI_ACT_DDAS` | -20505 | Error actualizando deudas polizas de la desocupacion  | 190 |
| `TRI_ACT_DDAS` | -20506 | No actualiz� la deuda del inquilino en la desocupacion  | 201 |
| `TRI_ACT_DDAS` | -20507 | Error actualizando la deuda del inquilino en la desocupacion  | 205 |
| `TRI_ACT_DDAS` | -20504 | No actualiz� deudas polizas de la desocupacion  | 243 |
| `TRI_ACT_DDAS` | -20505 | Error actualizando deudas polizas de la desocupacion  | 247 |
| `TRI_ACT_LIQUI` | -20501 | El concepto para la liquidacion no es valido. | 21 |
| `TRI_ACT_LIQUI` | -20020 | Error en el trigger TRI_ACT_LIQUI  | 41 |
| `TRI_ACT_LIQUI` | -20020 | Error en el trigger TRI_ACT_LIQUI  | 52 |
| `TRI_ACT_LIQUI` | -20020 | Error en el trigger TR_ACT_LIQ.AL INSERTAR | 65 |
| `TRI_ACT_LIQUI` | -20021 | Error en el trigger TRI_ACT_LIQUI. | 111 |
| `TRI_DDCNES_ATMTCAS` | -20020 | Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS  | 33 |
| `TRI_DDCNES_ATMTCAS` | -20021 | Error en el trigger TRI_DDCNES_ATMTCAS  | 44 |
| `TRI_FCHA_NVDAD` | -20002 | Error en trigger, la fecha de novedad no puede ser mayor a la de hoy. | 21 |
| `TRI_FCHA_NVDAD` | -20004 | Error en trigger, la fecha de novedad no puede ser mayor a la de hoy. | 29 |
| `TR_ACT_CER` | -20019 | Error en el trigger TR_ACT_CER. Con el numero de la poliza. | 25 |
| `TR_ACT_CER` | -20020 | Error en el trigger TR_ACT_CER. El certificado ya esta cerrado, no se puede realizar modificaciones. | 31 |
| `TR_AUD_ACTLZCION` | -20500 | Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a la fecha m�xima de programada  | 31 |
| `TR_AUD_ACTLZCION` | -20501 | Error en trigger TR_AUD_ACTLZCION.. | 51 |
| `TR_AUD_ACTLZCION` | -20501 | Error en trigger TR_AUD_ACTLZCION.. | 61 |
| `TR_AUD_ACTLZCION` | -20500 | Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_IMG  | 73 |
| `TR_CNV_ASEGURADOS` | -25002 | Error en la B�squeda del Iva. | 53 |
| `TR_CNV_ASEGURADOS` | -20101 | Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES  | 100 |
| `TR_CNV_ASEGURADOS` | -20101 | Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES  | 190 |
| `TR_CNV_ASEGURADOS` | -20102 | Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES  | 247 |
| `TR_CNV_INTEGRAL` | -20107 | Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes. | 51 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 115 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 129 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 142 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 154 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 166 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 176 |
| `TR_DEUDAS_CLIENTES` | -20500 | - | 189 |
| `TR_ESTDO_CMPRMSO` | -20504 | Error. Al Insertar en la tabla de ADTRIA_CNTRLES | 32 |
| `TR_ESTDO_CMPRMSO` | -20505 | Error. Al Insertar en la tabla de DTLLE_CNTRLES | 101 |
| `TR_ESTDO_CMPRMSO` | -20500 | - | 107 |
| `TR_EST_DDA_POL` | -20501 | - | 26 |
| `TR_LQD_FCHA` | -20501 | La fecha de pago no se encuentra vigente  | 26 |
| `TR_LQD_FCHA` | -20502 | Error en estado de la fecha  | 32 |
| `TR_LQD_FCHA` | -20503 | Error insertando auditoria en lqdcnes_bk  | 42 |
| `TR_LQD_FCHA` | -20504 | Error insertando auditoria en lqdcnes_bk  | 50 |
| `TR_MRCAS_CMPRMSO` | -20500 | - | 46 |
| `TR_VLDAR_VLRES` | -20500 | Error en trigger TR_VLDAR_VLRES. El valor avisado no puede se negativo  | 16 |
| `TR_VLDAR_VLRES` | -20500 | Error en trigger TR_VLDAR_VLRES. El valor constituido no puede se negativo  | 19 |
| `TR_VLOR_RVA` | -20010 | Error en el trigger. El valor de la tabla de valores no existe. | 31 |
| `TR_VLOR_RVA` | -20011 | Error en el trigger consultando el valor de la tabla de valores no existe. | 33 |
| `TR_VLOR_RVA` | -20012 | Error en la transaccion. El valor del concepto en la tabla de valores no es igual | 38 |
| `TR_VLOR_RVA` | -20012 | Error en la transaccion. El valor del concepto no puede ser cero. | 45 |
| `TR_VLOR_RVL` | -20501 | No encontr� la parametrizaci�n del concepto  | 32 |
| `TR_VLOR_RVL` | -20502 | Error obteniendo el valor base del concepto  | 34 |
| `TR_VLOR_RVL` | -20503 | Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amparos no existe. | 49 |
| `TR_VLOR_RVL` | -20504 | Error en el trigger TR_VLOR_RVL. Consultando el valor de la tabla de Amparos no existe. | 51 |
| `TR_VLOR_RVL` | -20505 | Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlres no existe. | 68 |
| `TR_VLOR_RVL` | -20506 | Error en el trigger TR_VLOR_RVL. Consultando el valor total de la tabla vlres no existe. | 70 |
| `TR_VLOR_RVL` | -20507 | Error en la trigger TR_VLOR_RVL. El valor asegurado no es igual a la suma de los conceptos | 74 |

## 6. Objetos no analizados

`DISABLED`: no se dispara; `sin_fuente`: falta en el repositorio (ver `objetos_bd_consultas.json`); `profundidad`: usa `--profundidad` mayor para seguir la cascada.

| Objeto | Tipo | Motivo | Origen |
|---|---|---|---|
| `TRG_FCHA_PGO` | trigger | DISABLED | forma -> DELETE,UPDATE LQDCNES_DTLLE |
| `TRG_RIVN_ASIS` | trigger | DISABLED | rutina PKG_OPERACION.PRC_INSERTA_NOVEDAD -> INSERT,UPDATE RSGOS_VGNTES_NVDDES |
| `TRUPDSA_ADMSISAACMLDOS_AMPRO` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALORES_PRIMAS -> INSERT,UPDATE ACMLDOS_AMPRO |
| `TRUPDSA_ADMSISAAMNTOS_SNSTROS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE AMNTOS_SNSTROS |
| `TRUPDSA_ADMSISAAMPROS_SNSTROS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE AMPROS_SNSTROS |
| `TRUPDSA_ADMSISAAVSOS_SNSTROS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE AVSOS_SNSTROS |
| `TRUPDSA_ADMSISACASOS_CBRNZA` | trigger | DISABLED | forma -> INSERT,UPDATE CASOS_CBRNZA |
| `TRUPDSA_ADMSISACAUSALES_CLASI` | trigger | DISABLED | trigger TRG_CLASIFICACION_SINIESTRO -> INSERT CAUSALES_CLASIFICACION_CASO |
| `TRUPDSA_ADMSISACRTFCDOS` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALORES_PRIMAS -> UPDATE CRTFCDOS |
| `TRUPDSA_ADMSISADDAS_ARRNDTRIO` | trigger | DISABLED | forma -> INSERT DDAS_ARRNDTRIOS |
| `TRUPDSA_ADMSISADDAS_VGNTES_AR` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE DDAS_VGNTES_ARRNDMNTOS |
| `TRUPDSA_ADMSISADETALLE_CASOS_` | trigger | DISABLED | trigger TRG_ACTUALIZA_ESTADO -> UPDATE DETALLE_CASOS_COBRAR |
| `TRUPDSA_ADMSISADIRECCIONES` | trigger | DISABLED | forma -> INSERT DIRECCIONES |
| `TRUPDSA_ADMSISAINTRFAZ_CNTBLE` | trigger | DISABLED | rutina INTERFAZ_CONTABLE -> INSERT,UPDATE INTRFAZ_CNTBLE |
| `TRUPDSA_ADMSISALQDCNES` | trigger | DISABLED | forma -> DELETE LQDCNES |
| `TRUPDSA_ADMSISALQDCNES_DTLLE` | trigger | DISABLED | forma -> DELETE,UPDATE LQDCNES_DTLLE |
| `TRUPDSA_ADMSISANVDDES` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALORES_PRIMAS -> INSERT,UPDATE NVDDES |
| `TRUPDSA_ADMSISAPLZAS` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALORES_PRIMAS -> UPDATE PLZAS |
| `TRUPDSA_ADMSISARSGOS_CON_SNST` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALIDA_MANUAL -> INSERT RSGOS_CON_SNSTROS |
| `TRUPDSA_ADMSISARSGOS_VGNTES` | trigger | DISABLED | rutina PKG_OPERACION.PRC_INGRESOS -> INSERT,UPDATE RSGOS_VGNTES |
| `TRUPDSA_ADMSISARSGOS_VGNTES_A` | trigger | DISABLED | rutina PKG_OPERACION.PRC_AMPAROS -> INSERT,UPDATE RSGOS_VGNTES_AMPRO |
| `TRUPDSA_ADMSISARSGOS_VGNTES_N` | trigger | DISABLED | rutina PKG_OPERACION.PRC_ARRENDATARIOS -> INSERT RSGOS_VGNTES_NITS |
| `TRUPDSA_ADMSISARSGOS_VGNTES_V` | trigger | DISABLED | rutina PKG_OPERACION.PRC_ACTUALIZA_VALOR -> INSERT,UPDATE RSGOS_VGNTES_VLRES |
| `TRUPDSA_ADMSISARSMEN_NVDDES_C` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALORES_PRIMAS -> INSERT,UPDATE RSMEN_NVDDES_CRTFCDO |
| `TRUPDSA_ADMSISASLCTDES_VGNTES` | trigger | DISABLED | rutina PKG_OPERACION.PRC_INGRESOS -> INSERT SLCTDES_VGNTES |
| `TRUPDSA_ADMSISASNSTROS_NUEVOS` | trigger | DISABLED | forma -> INSERT,UPDATE SNSTROS_NUEVOS |
| `TRUPDSA_ADMSISAVLRES_DDAS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE VLRES_DDAS |
| `TRUPDSA_ADMSISAVLRES_LQDCION` | trigger | DISABLED | forma -> DELETE,UPDATE VLRES_LQDCION |
| `TRUPDSA_ADMSISAVLRES_SNSTROS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE VLRES_SNSTROS |
| `TR_ACTUALIZACION` | trigger | DISABLED | trigger TRI_ACT_LIQUI -> INSERT VLRES_LQDCION_IMG |
| `TR_AUM_DEUDAS_CLIENTES` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE AMNTOS_SNSTROS |
| `TR_ESTDO_CRRDO` | trigger | DISABLED | forma -> INSERT,UPDATE CASOS_CBRNZA |
| `TR_LLENA_DEUDAS_CLIENTES` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE VLRES_SNSTROS |

## 7. Anexo: fuentes

| Objeto | Archivo | Líneas | Origen | Modificado |
|---|---|---|---|---|
| `ACT_CONSEC` | `Funciones/ACT_CONSEC.fnc` | 1-61 | local | 2025-03-21T13:13:31-05:00 |
| `BUSCAR_CERTIFICADO` | `Procedimientos/BUSCAR_CERTIFICADO.prc` | 1-37 | local | 2025-03-21T13:13:31-05:00 |
| `BUSCAR_PERIODO` | `Funciones/BUSCAR_PERIODO.fnc` | 1-28 | local | 2025-03-21T13:13:31-05:00 |
| `CLIENTE_RESTRINGIDO` | `Procedimientos/CLIENTE_RESTRINGIDO.prc` | 1-57 | local | 2025-03-21T13:13:31-05:00 |
| `DEDUCIBLES` | `Funciones/DEDUCIBLES.fnc` | 1-192 | local | 2025-03-21T13:13:31-05:00 |
| `DEUDA` | `Funciones/DEUDA.fnc` | 1-26 | local | 2025-03-21T13:13:31-05:00 |
| `ENVIAR_CORREO` | `Procedimientos/ENVIAR_CORREO.prc` | 1-81 | local | 2025-03-21T13:13:31-05:00 |
| `FECHA_INGRESO_SEG` | `Funciones/FECHA_INGRESO_SEG.fnc` | 1-75 | local | 2025-03-21T13:13:31-05:00 |
| `FECHA_RETIRO_SEG` | `Funciones/FECHA_RETIRO_SEG.fnc` | 1-70 | local | 2025-03-21T13:13:31-05:00 |
| `FUN_FCHA_INGRSO` | `Funciones/FUN_FCHA_INGRSO.fnc` | 1-63 | local | 2025-03-21T13:13:31-05:00 |
| `FUN_PERMISO_USUARIO` | `Funciones/FUN_PERMISO_USUARIO.fnc` | 1-52 | local | 2025-03-21T13:13:31-05:00 |
| `FU_ACTUALIZA_DEUDA` | `Funciones/FU_ACTUALIZA_DEUDA.fnc` | 1-155 | local | 2025-03-21T13:13:31-05:00 |
| `FU_BORRA_CONCEPTO_DEUDA` | `Funciones/FU_BORRA_CONCEPTO_DEUDA.fnc` | 1-25 | local | 2025-03-21T13:13:31-05:00 |
| `FU_RESTA_MES30` | `Funciones/FU_RESTA_MES30.fnc` | 1-80 | local | 2025-03-21T13:13:31-05:00 |
| `F_ESBISIESTO` | `Funciones/F_ESBISIESTO.fnc` | 1-25 | local | 2025-03-21T13:13:31-05:00 |
| `F_NMRCION_SNSTROS` | `Funciones/F_NMRCION_SNSTROS.fnc` | 1-39 | local | 2025-03-21T13:13:31-05:00 |
| `F_VALORES_ASEGURADOS` | `Funciones/F_VALORES_ASEGURADOS.fnc` | 1-111 | local | 2025-03-21T13:13:31-05:00 |
| `IBUSCA_ARRENDATARIO` | `Procedimientos/IBUSCA_ARRENDATARIO.prc` | 1-73 | local | 2025-03-21T13:13:31-05:00 |
| `IBUSCA_POLIZA` | `Procedimientos/IBUSCA_POLIZA.prc` | 1-94 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTAR_AUDITORIA` | `Procedimientos/INSERTAR_AUDITORIA.prc` | 1-24 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTA_CONCEPTO_LIQUIDACION` | `Procedimientos/INSERTA_CONCEPTO_LIQUIDACION.prc` | 1-242 | local | 2025-03-21T13:13:31-05:00 |
| `INTERFAZ_CONTABLE` | `Procedimientos/INTERFAZ_CONTABLE.prc` | 1-913 | local | 2025-06-03T11:24:15-05:00 |
| `NOVEDAD_JURIDICO` | `Funciones/NOVEDAD_JURIDICO.fnc` | 1-74 | local | 2025-10-21T10:57:22-05:00 |
| `NOVEDAD_JURIDICO_AMPARO` | `Funciones/NOVEDAD_JURIDICO_AMPARO.fnc` | 1-76 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CNTROL_RESERVA.PRC_GENERA_LOG` | `Packages/PKG_CNTROL_RESERVA.pkb` | 1689-1778 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA` | `Packages/PKG_CNTROL_RESERVA.pkb` | 32-206 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CNTROL_RESERVA.PRC_REF_CODES` | `Packages/PKG_CNTROL_RESERVA.pkb` | 1600-1613 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CNTROL_RESERVA.REGISTRO_CONTABLE_RSV` | `Packages/PKG_CNTROL_RESERVA.pkb` | 1614-1687 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_ERRPROC` | `Packages/PKG_CONTROL_LOGS.pkb` | 54-72 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_PARAMPROC` | `Packages/PKG_CONTROL_LOGS.pkb` | 38-49 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CONTROL_LOGS.F_CONSULTA_SECUENCIA_PROC` | `Packages/PKG_CONTROL_LOGS.pkb` | 21-33 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CONTROL_LOGS.PRC_ACTUALIZA_EST` | `Packages/PKG_CONTROL_LOGS.pkb` | 236-251 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_CONTROL_LOGS.PRC_EJEC` | `Packages/PKG_CONTROL_LOGS.pkb` | 77-232 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `Packages/PKG_INTERFACE_TRONADOR.pkb` | 51-186 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` | 128-187 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_RET_MENSAJE_ERROR` | `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` | 43-72 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.FUN_CDGO_RECUP` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 43-59 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_BORRA_DDCCIONES` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 802-867 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_CONCEPTOS` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 631-753 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_CAMBIA_ESTDO_SNSTRO` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 551-565 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_INSERT_VLRES_DDAS_TMP` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 588-626 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_OBJETAR` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 872-980 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OBJETAR_SUBSANAR.PRC_SUSPENDE_LQDCION` | `Packages/PKG_OBJETAR_SUBSANAR.pkb` | 758-797 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | `Packages/PKG_OPERACION.pkb` | 192-214 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_DESTINO_SOLICITUD` | `Packages/PKG_OPERACION.pkb` | 252-268 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_DIVISION_DIRECCION` | `Packages/PKG_OPERACION.pkb` | 279-294 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | `Packages/PKG_OPERACION.pkb` | 881-904 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | `Packages/PKG_OPERACION.pkb` | 640-658 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | `Packages/PKG_OPERACION.pkb` | 607-629 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | `Packages/PKG_OPERACION.pkb` | 306-366 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_TIENE_RETIRO` | `Packages/PKG_OPERACION.pkb` | 836-868 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | `Packages/PKG_OPERACION.pkb` | 801-826 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALIDA_PAGO_PLZA` | `Packages/PKG_OPERACION.pkb` | 1004-1034 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | `Packages/PKG_OPERACION.pkb` | 539-563 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | `Packages/PKG_OPERACION.pkb` | 574-596 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALIDA_VALOR` | `Packages/PKG_OPERACION.pkb` | 463-488 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALOR_CONCEPTO` | `Packages/PKG_OPERACION.pkb` | 709-730 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | `Packages/PKG_OPERACION.pkb` | 8512-9057 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | `Packages/PKG_OPERACION.pkb` | 6232-6620 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | `Packages/PKG_OPERACION.pkb` | 6634-7144 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_AMPAROS` | `Packages/PKG_OPERACION.pkb` | 7564-8497 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | `Packages/PKG_OPERACION.pkb` | 7158-7551 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | `Packages/PKG_OPERACION.pkb` | 11504-11630 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD` | `Packages/PKG_OPERACION.pkb` | 5197-5289 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_INGRESOS` | `Packages/PKG_OPERACION.pkb` | 5303-6217 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | `Packages/PKG_OPERACION.pkb` | 9070-10099 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_LIQUIDACION` | `Packages/PKG_OPERACION.pkb` | 1123-1451 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | `Packages/PKG_OPERACION.pkb` | 1466-1724 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_NOVEDADES` | `Packages/PKG_OPERACION.pkb` | 11641-12307 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALIDAR_ANULADO` | `Packages/PKG_OPERACION.pkb` | 5117-5183 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | `Packages/PKG_OPERACION.pkb` | 2799-5106 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `Packages/PKG_OPERACION.pkb` | 10114-11491 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALOR_BASE` | `Packages/PKG_OPERACION.pkb` | 12312-12396 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO` | `Packages/PKG_POLIZA_DESEMPLEO.pkb` | 5306-5392 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_CONSULTA_PERIODO` | `Packages/PKG_SINIESTROS.pkb` | 596-652 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | `Packages/PKG_SINIESTROS.pkb` | 749-833 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | `Packages/PKG_SINIESTROS.pkb` | 468-495 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | `Packages/PKG_SINIESTROS.pkb` | 715-744 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN` | `Packages/PKG_SINIESTROS.pkb` | 223-250 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.VALIDA_ORDEN_FECHA` | `Packages/PKG_SINIESTROS.pkb` | 313-330 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES` | `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` | 192-231 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA` | `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` | 96-140 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE` | `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` | 45-90 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTRO_DESEMPLEO.PRC_INS_ERRORES_INTERFAZ` | `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` | 586-598 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `Packages/PK_TERCEROS.pkb` | 818-919 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_NOMBRES` | `Packages/PK_TERCEROS.pkb` | 391-415 | local | 2025-03-21T13:13:31-05:00 |
| `TASAS` | `Procedimientos/TASAS.prc` | 1-72 | local | 2025-03-21T13:13:31-05:00 |
| `TRAER_FECHA_RETIRO` | `Procedimientos/TRAER_FECHA_RETIRO.prc` | 1-43 | local | 2025-03-21T13:13:31-05:00 |
| `ADT_TASAS` | `Triggers/ADT_TASAS.trg` | 13-27 | local | 2025-03-21T13:13:31-05:00 |
| `ANULA_SINIESTRO` | `Triggers/ANULA_SINIESTRO.trg` | 11-28 | local | 2025-03-21T13:13:31-05:00 |
| `AUD_AMNTOS_SNSTROS` | `Triggers/AUD_AMNTOS_SNSTROS.trg` | 12-26 | local | 2025-03-21T13:13:31-05:00 |
| `AUD_BRRDO` | `Triggers/AUD_BRRDO.trg` | 11-19 | local | 2025-03-21T13:13:31-05:00 |
| `AUT_ESTDOS` | `Triggers/AUT_ESTDOS.trg` | 15-42 | local | 2025-03-21T13:13:31-05:00 |
| `AUT_ESTDOS_DVA` | `Triggers/AUT_ESTDOS_DVA.trg` | 15-32 | local | 2025-03-21T13:13:31-05:00 |
| `B_VLRES_DDAS` | `Triggers/B_VLRES_DDAS.trg` | 11-26 | local | 2025-03-21T13:13:31-05:00 |
| `CO532_TR_INSERTA_SINIESTRO` | `Triggers/CO532_TR_INSERTA_SINIESTRO.trg` | 11-20 | local | 2025-03-21T13:13:31-05:00 |
| `CO532_TR_SINCRONIZA_SINIESTRO` | `Triggers/CO532_TR_SINCRONIZA_SINIESTRO.trg` | 26-95 | local | 2025-03-21T13:13:31-05:00 |
| `RVI_UK` | `Triggers/RVI_UK.trg` | 11-30 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_ACTLZA_AVSOS` | `Triggers/TRG_ACTLZA_AVSOS.trg` | 13-101 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_ACTUALIZA_ESTADO` | `Triggers/TRG_ACTUALIZA_ESTADO.trg` | 18-356 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AMNTOS_SNSTROS_CRM` | `Triggers/TRG_AMNTOS_SNSTROS_CRM.trg` | 15-80 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AMPROS_SNSTROS_CRM` | `Triggers/TRG_AMPROS_SNSTROS_CRM.trg` | 15-74 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AUD_LIMITES` | `Triggers/TRG_AUD_LIMITES.trg` | 16-53 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AUMENTO_HOGAR` | `Triggers/TRG_AUMENTO_HOGAR.trg` | 18-119 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AUMNTO_HOGAR` | `Triggers/TRG_AUMNTO_HOGAR.trg` | 11-45 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AVSOS_SNSTROS_CRM` | `Triggers/TRG_AVSOS_SNSTROS_CRM.trg` | 15-71 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA` | `Triggers/TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.trg` | 13-34 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_CALIFICAR_CASO` | `Triggers/TRG_CALIFICAR_CASO.trg` | 15-68 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_CAUSALES_CASO` | `Triggers/TRG_CAUSALES_CASO.trg` | 13-22 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_CLASIFICACION_SINIESTRO` | `Triggers/TRG_CLASIFICACION_SINIESTRO.trg` | 14-48 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DATOS_CONTRATO` | `Triggers/TRG_DATOS_CONTRATO.trg` | 15-65 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DDAS_PLZAS_CRM` | `Triggers/TRG_DDAS_PLZAS_CRM.trg` | 15-79 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DDCCNES_AUTMTCAS` | `Triggers/TRG_DDCCNES_AUTMTCAS.trg` | 14-49 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DDCCNES_AUTMTCAS_CRM` | `Triggers/TRG_DDCCNES_AUTMTCAS_CRM.trg` | 15-84 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DETALLE_CASOS` | `Triggers/TRG_DETALLE_CASOS.trg` | 13-44 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DETALLE_PROCESOS_BATCH` | `Triggers/TRG_DETALLE_PROCESOS_BATCH.trg` | 14-58 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DEUDA_VASGRDO` | `Triggers/TRG_DEUDA_VASGRDO.trg` | 14-120 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DEUDOR_DEUDAS` | `Triggers/TRG_DEUDOR_DEUDAS.trg` | 17-137 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DOBLE_CRTFCDO` | `Triggers/TRG_DOBLE_CRTFCDO.trg` | 11-17 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DOBLE_CRTFCDO_AFT` | `Triggers/TRG_DOBLE_CRTFCDO_AFT.trg` | 12-24 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | `Triggers/TRG_DT_CSOS_CBRAR_SNSTROS_RN.trg` | 15-35 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_ERRORES_PROCESO_BATCH` | `Triggers/TRG_ERRORES_PROCESO_BATCH.trg` | 14-56 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_HSTRCO_LIMITES` | `Triggers/TRG_HSTRCO_LIMITES.trg` | 15-47 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_HSTRCO_VLRES` | `Triggers/TRG_HSTRCO_VLRES.trg` | 13-35 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_INDUCCIONES_DDAS` | `Triggers/TRG_INDUCCIONES_DDAS.trg` | 15-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LIMITE_SNSTRO` | `Triggers/TRG_LIMITE_SNSTRO.trg` | 15-66 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LMTES_IND_RSGOS_CRM` | `Triggers/TRG_LMTES_IND_RSGOS_CRM.trg` | 15-81 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_CRM` | `Triggers/TRG_LQDCNES_CRM.trg` | 15-91 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_DTLLE_CRM` | `Triggers/TRG_LQDCNES_DTLLE_CRM.trg` | 14-77 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_DTLLE_SNSTROS_RN` | `Triggers/TRG_LQDCNES_DTLLE_SNSTROS_RN.trg` | 16-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NOV_CREAREGINOVEDAD` | `Triggers/TRG_NOV_CREAREGINOVEDAD.trg` | 12-36 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NOV_CREAREGNOVEDAD` | `Triggers/TRG_NOV_CREAREGNOVEDAD.trg` | 12-36 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NVDES_MVNTOS_RESERVA` | `Triggers/TRG_NVDES_MVNTOS_RESERVA.trg` | 12-41 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PARAMETROS_PROCESO_BATCH` | `Triggers/TRG_PARAMETROS_PROCESO_BATCH.trg` | 14-57 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_ANTCPDO` | `Triggers/TRG_PLZAS_ANTCPDO.trg` | 12-48 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_CRM` | `Triggers/TRG_PLZAS_CRM.trg` | 15-75 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_FAC` | `Triggers/TRG_PLZAS_FAC.trg` | 13-147 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PROCESOS_BATCH_SAI` | `Triggers/TRG_PROCESOS_BATCH_SAI.trg` | 14-56 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_AMP_AUX_POL_IND.trg` | 16-239 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_AVLR_AUX_POL_IND.trg` | 16-150 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_NITS_AUX_POL_IND.trg` | 16-178 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_NVDAD_AUX_POL_IND.trg` | 17-259 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_NVLOR_AUX_POL_IND.trg` | 16-141 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_VLOR_AUX_POL_IND.trg` | 16-136 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | `Triggers/TRG_RGOS_RCBOS_AUX_POL_IND.trg` | 16-253 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RVA_ASIS` | `Triggers/TRG_RVA_ASIS.trg` | 13-38 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_SECUENCIA_INCONSISTENCIAS` | `Triggers/TRG_SECUENCIA_INCONSISTENCIAS.trg` | 14-27 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALDA_VLD` | `Triggers/TRG_VALDA_VLD.trg` | 13-39 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALIDA_ERROR_DEUDA` | `Triggers/TRG_VALIDA_ERROR_DEUDA.trg` | 11-23 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALIDA_FECHA` | `Triggers/TRG_VALIDA_FECHA.trg` | 13-72 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_DDAS` | `Triggers/TRG_VLRES_DDAS.trg` | 14-34 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_DDAS_CRM` | `Triggers/TRG_VLRES_DDAS_CRM.trg` | 15-94 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_LQDCION_CRM` | `Triggers/TRG_VLRES_LQDCION_CRM.trg` | 14-86 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_SNSTROS_CRM` | `Triggers/TRG_VLRES_SNSTROS_CRM.trg` | 15-80 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_ACT_DDAS` | `Triggers/TRI_ACT_DDAS.trg` | 17-255 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_ACT_LIQUI` | `Triggers/TRI_ACT_LIQUI.trg` | 14-114 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_DDCNES_ATMTCAS` | `Triggers/TRI_DDCNES_ATMTCAS.trg` | 13-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_FCHA_NVDAD` | `Triggers/TRI_FCHA_NVDAD.trg` | 11-35 | local | 2025-03-21T13:13:31-05:00 |
| `TR_ACT_CER` | `Triggers/TR_ACT_CER.trg` | 13-37 | local | 2025-03-21T13:13:31-05:00 |
| `TR_AUD_ACTLZCION` | `Triggers/TR_AUD_ACTLZCION.trg` | 19-125 | local | 2025-03-21T13:13:31-05:00 |
| `TR_BRRDO_DDAS_PLZAS` | `Triggers/TR_BRRDO_DDAS_PLZAS.trg` | 12-28 | local | 2025-03-21T13:13:31-05:00 |
| `TR_CNV_ASEGURADOS` | `Triggers/TR_CNV_ASEGURADOS.trg` | 17-253 | local | 2025-03-21T13:13:31-05:00 |
| `TR_CNV_INTEGRAL` | `Triggers/TR_CNV_INTEGRAL.trg` | 15-55 | local | 2025-03-21T13:13:31-05:00 |
| `TR_DEUDAS_CLIENTES` | `Triggers/TR_DEUDAS_CLIENTES.trg` | 23-195 | local | 2025-03-21T13:13:31-05:00 |
| `TR_ESTDO_CMPRMSO` | `Triggers/TR_ESTDO_CMPRMSO.trg` | 15-110 | local | 2025-03-21T13:13:31-05:00 |
| `TR_EST_DDA_POL` | `Triggers/TR_EST_DDA_POL.trg` | 12-29 | local | 2025-03-21T13:13:31-05:00 |
| `TR_LIMITE_DEUDAS` | `Triggers/TR_LIMITE_DEUDAS.trg` | 15-30 | local | 2025-03-21T13:13:31-05:00 |
| `TR_LQD_FCHA` | `Triggers/TR_LQD_FCHA.trg` | 14-63 | local | 2025-03-21T13:13:31-05:00 |
| `TR_MRCAS_CMPRMSO` | `Triggers/TR_MRCAS_CMPRMSO.trg` | 12-49 | local | 2025-03-21T13:13:31-05:00 |
| `TR_VLDAR_VLRES` | `Triggers/TR_VLDAR_VLRES.trg` | 12-24 | local | 2025-03-21T13:13:31-05:00 |
| `TR_VLOR_RVA` | `Triggers/TR_VLOR_RVA.trg` | 14-51 | local | 2025-03-21T13:13:31-05:00 |
| `TR_VLOR_RVL` | `Triggers/TR_VLOR_RVL.trg` | 17-80 | local | 2025-03-21T13:13:31-05:00 |

## 8. Limitaciones

- El análisis es léxico: no resuelve alcance de variables ni evalúa condiciones. Una escritura dentro de un `IF` aparece igual que una incondicional.
- Un trigger `UPDATE OF <columnas>` se considera disparado por cualquier `UPDATE`; no se compara contra las columnas del `SET`.
- El SQL dinámico se lista, pero sus tablas no se pueden resolver.
- Las llamadas a rutinas sueltas se detectan por nombre; un nombre usado como variable puede dar un falso enlace.
- El repositorio local es un volcado: confirma las fechas de modificación contra `ALL_OBJECTS` si importa.
