# Objetos de base de datos: ORGSNVDDES

**Generado por la fábrica de reglas:** 2026-11-24  
**Origen:** repositorio de la base (`C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\Base Datos`), análisis léxico sin LLM. Profundidad de la cascada: 2.

| Medida | Valor |
|---|---|
| Triggers analizados | 79 |
| Triggers deshabilitados (no analizados) | 23 |
| Rutinas analizadas (paquete y sueltas) | 102 |
| Objetos sin fuente disponible | 0 |
| Objetos cortados por la profundidad | 0 |
| Objetos INVALID | 0 |
| Tablas que la forma escribe | 30 |

## 1. Triggers de base de datos por tabla

`DESCONOCIDO`: el diccionario de la base no tiene datos de esa tabla; `NO_CONFIRMADO`: el trigger está en el repositorio pero no en `ALL_TRIGGERS`.

### `AVSOS_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ANULA_SINIESTRO` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | -20501: Error anulando el siniestro, el estado de pago es incorrecto, -20501: Error en el estado del siniestro. Esta intentando activar un | No | 0 |
| `AUT_ESTDOS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | ESTDOS_SNSTROS | CLASIFICACION_CASO, FECHA_CLASIFICACION | -20001: Error insertando auditoria de los estados de siniestros. | Sí | 0 |
| `CO532_TR_SINCRONIZA_SINIESTRO` | AFTER | UPDATE (UPDATE OF SNA_FCHA_AVSO, SNA_FCHA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_VLOR_GSTOS, SNA_FCHA_ESTDO, SNA_FCHA_MDFCCION) | Sí | (new. SNA_FCHA_AVSO <> old. SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO) -- ogomez 19102018 --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION) | ENABLED | CO532_AUD_DIST | - | - | No | 0 |
| `TRG_ACTUALIZA_ESTADO` | BEFORE | UPDATE | Sí | - | ENABLED | DETALLE_CASOS_COBRAR, DEUDAS_CLIENTES, INCONSISTENCIAS_DEUDAS | - | - | Sí | 0 |
| `TRG_AVSOS_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_AVSOS_SNSTROS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_NVDES_MVNTOS_RESERVA` | COMPOUND | UPDATE (UPDATE OF SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO) | No | - | ENABLED | - | - | - | No | 0 |
| `TRG_VALDA_VLD` | BEFORE | UPDATE | Sí | - | ENABLED | VLRES_DDAS | - | -20501: Error insertando los conceptos en vlres_ddas al desistir el  | Sí | 0 |
### `CMPRMSOS_RNTGROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TR_ESTDO_CMPRMSO` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | ADTRIA_CNTRLES, DTLLE_CNTRLES | CMR_ESTDO | -20504: Error. Al Insertar en la tabla de ADTRIA_CNTRLES, -20505: Error. Al Insertar en la tabla de DTLLE_CNTRLES, -20500:  | Sí | 2 |
### `CRTFCDOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DOBLE_CRTFCDO` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 0 |
| `TRG_DOBLE_CRTFCDO_AFT` | AFTER | INSERT | Sí | - | ENABLED | - | - | -20019: Existe un certificado con la misma fecha de producci�n.  | No | 0 |
| `TR_ACT_CER` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | -20019: Error en el trigger TR_ACT_CER. Con el numero de la poliza., -20020: Error en el trigger TR_ACT_CER. El certificado ya esta cerra | No | 0 |
### `CSNES_PLZAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_CSNES_PLZAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_CSNES_PLZAS, MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
### `DATOS_CONTRATOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DATOS_CONTRATO` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | DATOS_CONTRATOS_HISTORICO | - | -20501:  | Sí | 1 |
### `DDAS_ARRNDTRIOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DDAS_ARRNDTRIOS_CRM` | AFTER | UPDATE, DELETE (UPDATE OF DAR_TPO_ARRNDTRIO, DAR_TPO_IDNTFCCION, DAR_NMRO_IDNTFCCION) | Sí | - | ENABLED | MIG_DDAS_ARRNDTRIOS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_DEUDOR_DEUDAS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | DEUDAS_CLIENTES, DEUDORES | - | -20501: Error al actualizar la tabla de deudas_clientes en TRG_DEUDO, -20502: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20503: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA, -20504: Error al actualizar la tabla de deudas_clientes en TRG_DEUDO, -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20506: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA, -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE, -20506: Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DE | Sí | 0 |
| `TRG_INDUCCIONES_DDAS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | NVDDES_DTCRDTO | - | -20501: Error insertando la solicitud en novedades datacr�dito , -20501: Error consultando la solicitud  | Sí | 0 |
### `DDAS_PLZAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DDAS_PLZAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_DDAS_PLZAS, MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
| `TRG_VALIDA_DDPLZAS` | AFTER | INSERT | Sí | - | ENABLED | - | - | -20501: Error, la fecha de ingreso del reintegro es diferente a la d | No | 1 |
| `TR_BRRDO_DDAS_PLZAS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | DDAS_PLZAS_IMG | - | - | Sí | 1 |
| `TR_EST_DDA_POL` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | DDP_PGDO | -20501:  | No | 1 |
| `TR_MRCAS_CMPRMSO` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | CMPRMSOS_RNTGROS | - | -20500:  | No | 1 |
| `TR_REIN_DEUDAS_CLIENTES` | AFTER | INSERT, DELETE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | - | Sí | 1 |
### `DETALLE_CASOS_COBRAR`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DETALLE_CASOS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | HSTRCO_DETALLE_CASOS | - | - | Sí | 1 |
| `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | AFTER | INSERT, UPDATE (UPDATE OF COBRADOR, FECHA_ASIGNACION) | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM | - | - | No | 1 |
### `DIRECCIONES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DIRECCIONES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | DIRECCIONES_HIS | - | -20550: Error en trigger trg_direcciones historico  | Sí | 0 |
| `TRG_DRCCNES_SNSTROS_RN` | AFTER | UPDATE (UPDATE OF DI_DIRECCION, DI_DIVPOL_CODIGO) | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
### `DTLLE_DCMNTOS_SNSTRO`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_DTLLE_DCMNTOS_SNSTRO, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TRG_HSTRCO_DTLLE_DCMNTOS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | HSTRCO_DTLLE_DCMNTOS | - | - | Sí | 0 |
### `INCONSISTENCIAS_DEUDAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_SECUENCIA_INCONSISTENCIAS` | BEFORE | INSERT | Sí | - | ENABLED | - | FECHA_CREACION, USUARIO | - | Sí | 1 |
| `TRG_VALIDA_ERROR_DEUDA` | BEFORE | INSERT | Sí | - | ENABLED | - | - | - | No | 1 |
### `LMTES_IND_RSGOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_AUD_LIMITES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | ADTRIA_CNTRLES, DTLLE_CNTRLES | - | -20500: Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites., -20501: Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites.. | Sí | 0 |
| `TRG_HSTRCO_LIMITES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | HSTRCO_LMTES_IND | - | -20500: Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites.. | Sí | 0 |
| `TRG_LMTES_IND_RSGOS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_LMTES_IND_RSGOS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
| `TR_LIMITE_DEUDAS` | BEFORE | UPDATE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | - | Sí | 0 |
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
### `PLZAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PLZAS_ANTCPDO` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20500: Debe actualizar la marca de pago anticipado porque la forma , -20501: Debe quitar la marca de pago anticipado porque la forma de g, -20500: Debe actualizar la marca de pago anticipado porque la forma , -20501: Debe quitar la marca de pago anticipado porque la forma de g, -20502: Esta intentando actualizar a una forma de giro que tiene fec | No | 0 |
| `TRG_PLZAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_PLZAS | - | - | No | 0 |
| `TRG_PLZAS_FAC` | AFTER | UPDATE | Sí | - | ENABLED | ESTDOS_PLZAS, HSTRCOS_PLZAS | - | -20501: Error guardando auditor�a de la p�liza  | Sí | 0 |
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
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | AFTER | INSERT | Sí | - | ENABLED | RSGOS_RCBOS_NITS_AUX_POL_IND | - | -20001: No se encuentra Tipo de Plza, -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IN, -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu, -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu | No | 0 |
### `RSGOS_RCBOS_NVDAD`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_NOV_CREAREGINOVEDAD` | AFTER | INSERT, DELETE | Sí | - | ENABLED | - | - | - | No | 0 |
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
| `TRG_DEUDA_VASGRDO` | AFTER | UPDATE, DELETE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado admon en deudas clientes , -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG, -20506: Error actualizando valor asegurado en deudas clientes en TRG | No | 0 |
| `TR_VLOR_RVA` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20010: Error en el trigger. El valor de la tabla de valores no exis, -20011: Error en el trigger consultando el valor de la tabla de valo, -20012: Error en la transaccion. El valor del concepto en la tabla d, -20012: Error en la transaccion. El valor del concepto no puede ser  | No | 1 |
| `TR_VLOR_RVL` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20501: No encontr� la parametrizaci�n del concepto , -20502: Error obteniendo el valor base del concepto , -20503: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amp, -20504: Error en el trigger TR_VLOR_RVL. Consultando el valor de la , -20505: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlr, -20506: Error en el trigger TR_VLOR_RVL. Consultando el valor total , -20507: Error en la trigger TR_VLOR_RVL. El valor asegurado no es ig | No | 1 |
### `RSGOS_VGNTES_CNTRTOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_CNTRTOS_DEUDAS` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | DEUDAS_CLIENTES | - | -20500: , -20500: , -20500: , -20500: , -20500: , -20500: , -20500: , -20500:  | Sí | 0 |
| `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_RSGOS_VGNTES_CNTRTOS | - | - | No | 0 |
| `TRG_RVC_FECHA` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | - | -20501: La fecha de iniciaci�n del contrato no puede ser mayor a la  | No | 0 |
### `RSGOS_VGNTES_NVDDES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_NOV_CREAREGNOVEDAD` | AFTER | INSERT, DELETE | Sí | - | ENABLED | - | - | - | No | 0 |
| `TRI_FCHA_NVDAD` | BEFORE | UPDATE, INSERT | Sí | - | ENABLED | - | - | -20002: Error en trigger, la fecha de novedad no puede ser mayor a l, -20004: Error en trigger, la fecha de novedad no puede ser mayor a l | No | 0 |
| `TR_CNV_INTEGRAL` | BEFORE | INSERT | Sí | - | ENABLED | - | RIVN_VLOR_DFRNCIA | -20107: Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes. | No | 0 |
### `SLCTDES_ESTDIOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ACTUALIZA_PGO` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | AUDTRIAS_SLCTDES | SES_DEUDA | -20101: Error al insertar PRMTROS  | Sí | 0 |
| `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | AEW_SINC_NVDDES_SAI | - | - | No | 0 |
| `TRG_DESTINO_TIPO` | BEFORE | UPDATE | Sí | - | ENABLED | AUDTRIAS_SLCTDES | - | -20101: Error al insertar en auditoria Destino de Inmueble. TRG_DEST, -20102: Error al insertar en auditoria Tipo de Inmueble . TRG_DESTIN | Sí | 0 |
### `SSPNSNES_SNSTROS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_HSTRCO_SSPNSNES` | AFTER | UPDATE, DELETE | Sí | - | ENABLED | HSTRCO_SSPNSNES | - | -20101: Error al insertar en Historico de Suspensiones.. TRG_HSTRCO_ | Sí | 0 |
| `TRG_SSPNSNES_SNSTROS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_SSPNSNES_SNSTROS | - | - | No | 0 |
### `VLRES_DDAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `B_VLRES_DDAS` | BEFORE | DELETE, UPDATE | Sí | - | ENABLED | VLRES_DDAS_IMG | - | - | Sí | 0 |
| `TRG_VLRES_DDAS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_VLRES_DDAS | - | - | No | 0 |
### `VLRES_LQDCION`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_VLRES_LQDCION_CRM` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_VLRES_LQDCION | - | - | No | 0 |
| `TRI_ACT_DDAS` | AFTER | UPDATE, INSERT | Sí | - | ENABLED | DDAS_PLZAS, VLRES_DDAS | - | -20501: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> , -20506: Error consultando el tipo del concepto... , -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz, -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz, -20503: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> , -20504: No actualiz� deudas polizas de la desocupacion , -20505: Error actualizando deudas polizas de la desocupacion , -20506: No actualiz� la deuda del inquilino en la desocupacion , -20507: Error actualizando la deuda del inquilino en la desocupacion, -20504: No actualiz� deudas polizas de la desocupacion , -20505: Error actualizando deudas polizas de la desocupacion  | No | 0 |
| `TRI_ACT_LIQUI` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | VLRES_LQDCION_BK, VLRES_LQDCION_IMG | - | -20501: El concepto para la liquidacion no es valido., -20020: Error en el trigger TRI_ACT_LIQUI , -20020: Error en el trigger TRI_ACT_LIQUI , -20020: Error en el trigger TR_ACT_LIQ.AL INSERTAR, -20021: Error en el trigger TRI_ACT_LIQUI. | Sí | 0 |
| `TRI_DDCNES_ATMTCAS` | AFTER | UPDATE | Sí | - | ENABLED | ADTRIAS | - | -20020: Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS , -20021: Error en el trigger TRI_DDCNES_ATMTCAS  | Sí | 0 |

## 2. Cascada de escrituras

Cada fila es una escritura (de la forma o de un objeto analizado) que dispara triggers.

| Origen | Tabla | Operaciones | Triggers que se disparan |
|---|---|---|---|
| `ACTUALIZAR_TASA` | `CRTFCDOS` | UPDATE | `TR_ACT_CER` |
| `ACTUALIZAR_TASA` | `PLZAS` | UPDATE | `TRG_PLZAS_ANTCPDO`, `TRG_PLZAS_CRM`, `TRG_PLZAS_FAC` |
| `ACTUALIZAR_TASA` | `RSGOS_VGNTES_AMPRO` | UPDATE | `ADT_TASAS` |
| `ACTUALIZAR_TASA` | `RSGOS_VGNTES_NVDDES` | INSERT, UPDATE | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `BORRAR_LIQUIDACION_NEG` | `LQDCNES` | DELETE | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `BORRAR_LIQUIDACION_NEG` | `LQDCNES_DTLLE` | DELETE | `AUD_BRRDO`, `TRG_LQDCNES_DTLLE_CRM`, `TR_AUD_ACTLZCION` |
| `BORRAR_LIQUIDACION_NEG` | `VLRES_LQDCION` | DELETE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_LIQUI` |
| `CERTIFICADOS` | `CRTFCDOS` | INSERT | `TRG_DOBLE_CRTFCDO`, `TRG_DOBLE_CRTFCDO_AFT` |
| `CERTIFICADOS` | `PLZAS` | UPDATE | `TRG_PLZAS_ANTCPDO`, `TRG_PLZAS_CRM`, `TRG_PLZAS_FAC` |
| `INMUEBLE` | `DIRECCIONES` | UPDATE | `TRG_DIRECCIONES`, `TRG_DRCCNES_SNSTROS_RN` |
| `INMUEBLE` | `RSGOS_VGNTES_NVDDES` | INSERT | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `INSERTAR_CERTIFICADO` | `CRTFCDOS` | INSERT | `TRG_DOBLE_CRTFCDO`, `TRG_DOBLE_CRTFCDO_AFT` |
| `INSERTAR_CERTIFICADO` | `PLZAS` | UPDATE | `TRG_PLZAS_ANTCPDO`, `TRG_PLZAS_CRM`, `TRG_PLZAS_FAC` |
| `INSERTAR_REGISTRO` | `CSNES_PLZAS` | INSERT | `TRG_CSNES_PLZAS_CRM` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES` | INSERT | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES_DTLLE` | INSERT | `TRG_LQDCNES_DTLLE_CRM`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `INSERTA_CONCEPTO_LIQUIDACION` | `VLRES_LQDCION` | INSERT, UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | INSERT, UPDATE | `TRG_DATOS_CONTRATO` |
| `PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION` | `SSPNSNES_SNSTROS` | UPDATE | `TRG_HSTRCO_SSPNSNES`, `TRG_SSPNSNES_SNSTROS_CRM` |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_SIN` | `DATOS_CONTRATOS` | INSERT, UPDATE | `TRG_DATOS_CONTRATO` |
| `PKG_DETALLE_OPERACION.PRC_COPIAR_NOVEDADES` | `RSGOS_VGNTES_NVDDES` | INSERT | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | `SSPNSNES_SNSTROS` | UPDATE | `TRG_HSTRCO_SSPNSNES`, `TRG_SSPNSNES_SNSTROS_CRM` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | `LQDCNES_DTLLE` | UPDATE | `TRG_LQDCNES_DTLLE_CRM`, `TRG_LQDCNES_DTLLE_SNSTROS_RN`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | `VLRES_DDAS` | UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | `VLRES_LQDCION` | UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | `LQDCNES` | INSERT | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | `LQDCNES_DTLLE` | INSERT | `TRG_LQDCNES_DTLLE_CRM`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | `VLRES_LQDCION` | INSERT, UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | `LQDCNES` | UPDATE | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | `VLRES_DDAS` | INSERT, UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | `LQDCNES` | DELETE | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | `LQDCNES_DTLLE` | DELETE, UPDATE | `AUD_BRRDO`, `TRG_LQDCNES_DTLLE_CRM`, `TRG_LQDCNES_DTLLE_SNSTROS_RN`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | `VLRES_LQDCION` | DELETE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_LIQUI` |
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
| `PKG_OPERACION.PRC_DEV_PRIMAS` | `CRTFCDOS` | UPDATE | `TR_ACT_CER` |
| `PKG_OPERACION.PRC_DEV_PRIMAS` | `RSGOS_VGNTES_NVDDES` | INSERT | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `CRTFCDOS` | UPDATE | `TR_ACT_CER` |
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
| `PR_CORREGIR_LIQUIDACION` | `VLRES_LQDCION` | UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |
| `SUSPENSION_PAGOS_RETIRO` | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| `SUSPENSION_PAGOS_RETIRO` | `SSPNSNES_SNSTROS` | INSERT, UPDATE | `TRG_HSTRCO_SSPNSNES`, `TRG_SSPNSNES_SNSTROS_CRM` |
| `TASAS` | `RSGOS_VGNTES_AMPRO` | UPDATE | `ADT_TASAS` |
| `VERIFICAR_FACTURA_N` | `DDAS_PLZAS` | INSERT | `TRG_DDAS_PLZAS_CRM`, `TRG_VALIDA_DDPLZAS`, `TR_EST_DDA_POL`, `TR_MRCAS_CMPRMSO`, `TR_REIN_DEUDAS_CLIENTES` |
| `TRG_ACTUALIZA_ESTADO` | `DETALLE_CASOS_COBRAR` | UPDATE | `TRG_DETALLE_CASOS`, `TRG_DT_CSOS_CBRAR_SNSTROS_RN` |
| `TRG_ACTUALIZA_ESTADO` | `INCONSISTENCIAS_DEUDAS` | INSERT | `TRG_SECUENCIA_INCONSISTENCIAS`, `TRG_VALIDA_ERROR_DEUDA` |
| `TRG_VALDA_VLD` | `VLRES_DDAS` | INSERT | `TRG_VLRES_DDAS_CRM` |
| `TRI_ACT_DDAS` | `DDAS_PLZAS` | UPDATE | `TRG_DDAS_PLZAS_CRM`, `TR_BRRDO_DDAS_PLZAS`, `TR_EST_DDA_POL`, `TR_MRCAS_CMPRMSO` |
| `TRI_ACT_DDAS` | `VLRES_DDAS` | UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| `TR_MRCAS_CMPRMSO` | `CMPRMSOS_RNTGROS` | UPDATE | `TR_ESTDO_CMPRMSO` |
| forma | `AVSOS_SNSTROS` | UPDATE | `ANULA_SINIESTRO`, `AUT_ESTDOS`, `CO532_TR_SINCRONIZA_SINIESTRO`, `TRG_ACTUALIZA_ESTADO`, `TRG_AVSOS_SNSTROS_CRM`, `TRG_NVDES_MVNTOS_RESERVA`, `TRG_VALDA_VLD` |
| forma | `CRTFCDOS` | INSERT, UPDATE | `TRG_DOBLE_CRTFCDO`, `TRG_DOBLE_CRTFCDO_AFT`, `TR_ACT_CER` |
| forma | `DDAS_ARRNDTRIOS` | UPDATE | `TRG_DDAS_ARRNDTRIOS_CRM`, `TRG_DEUDOR_DEUDAS`, `TRG_INDUCCIONES_DDAS` |
| forma | `DIRECCIONES` | INSERT, UPDATE | `TRG_DIRECCIONES`, `TRG_DRCCNES_SNSTROS_RN` |
| forma | `DTLLE_DCMNTOS_SNSTRO` | UPDATE | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM`, `TRG_HSTRCO_DTLLE_DCMNTOS` |
| forma | `LMTES_IND_RSGOS` | UPDATE | `TRG_AUD_LIMITES`, `TRG_HSTRCO_LIMITES`, `TRG_LMTES_IND_RSGOS_CRM`, `TR_LIMITE_DEUDAS` |
| forma | `LQDCNES` | DELETE, INSERT, UPDATE | `TRG_LQDCNES_CRM`, `TR_LQD_FCHA` |
| forma | `LQDCNES_DTLLE` | DELETE, INSERT, UPDATE | `AUD_BRRDO`, `TRG_LQDCNES_DTLLE_CRM`, `TRG_LQDCNES_DTLLE_SNSTROS_RN`, `TRG_VALIDA_FECHA`, `TR_AUD_ACTLZCION` |
| forma | `PLZAS` | UPDATE | `TRG_PLZAS_ANTCPDO`, `TRG_PLZAS_CRM`, `TRG_PLZAS_FAC` |
| forma | `RSGOS_RCBOS_NITS` | INSERT | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` |
| forma | `RSGOS_RCBOS_NVDAD` | DELETE | `TRG_NOV_CREAREGINOVEDAD` |
| forma | `RSGOS_VGNTES_AVLOR` | DELETE | `TRG_DEUDA_VASGRDO` |
| forma | `RSGOS_VGNTES_CNTRTOS` | UPDATE | `TRG_CNTRTOS_DEUDAS`, `TRG_RSGOS_VGNTES_CNTRTOS_CRM`, `TRG_RVC_FECHA` |
| forma | `RSGOS_VGNTES_NVDDES` | DELETE, INSERT, UPDATE | `TRG_NOV_CREAREGNOVEDAD`, `TRI_FCHA_NVDAD`, `TR_CNV_INTEGRAL` |
| forma | `SLCTDES_ESTDIOS` | UPDATE | `ACTUALIZA_PGO`, `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI`, `TRG_DESTINO_TIPO` |
| forma | `SSPNSNES_SNSTROS` | UPDATE | `TRG_HSTRCO_SSPNSNES`, `TRG_SSPNSNES_SNSTROS_CRM` |
| forma | `VLRES_DDAS` | INSERT, UPDATE | `B_VLRES_DDAS`, `TRG_VLRES_DDAS_CRM` |
| forma | `VLRES_LQDCION` | DELETE, INSERT, UPDATE | `TRG_VLRES_LQDCION_CRM`, `TRI_ACT_DDAS`, `TRI_ACT_LIQUI`, `TRI_DDCNES_ATMTCAS` |

## 3. Rutinas de paquetes y rutinas sueltas

Incluye las rutinas del mismo paquete que alcanza la rutina invocada.

| Rutina | Args | Estado | Visibilidad | Límites | Lee | Escribe | Llama a (otros objetos) | Transacción | Nivel |
|---|---|---|---|---|---|---|---|---|---|
| `ACTUALIZAR_TASA` | 10 | VALID | publica | verificados | CRTFCDOS, PLZAS, PRMTROS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, SLCTDES_ESTDIOS | INSERT ADTRIAS, INSERT RSGOS_VGNTES_NVDDES, UPDATE ACMLDOS_AMPRO, UPDATE CRTFCDOS, UPDATE PLZAS, UPDATE RSGOS_VGNTES, UPDATE RSGOS_VGNTES_AMPRO, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSMEN_NVDDES_CRTFCDO | BUSCAR_PERIODO | COMMIT, ROLLBACK | 0 |
| `BORRAR_LIQUIDACION_NEG` | 2 | VALID | publica | verificados | LQDCNES_DTLLE | DELETE LQDCNES, DELETE LQDCNES_DTLLE, DELETE VLRES_LQDCION | - | - | 0 |
| `BUSCAR_CERTIFICADO` | 4 | VALID | publica | verificados | PLZAS | - | BUSCAR_PERIODO | - | 0 |
| `BUSCAR_PERIODO` | 1 | VALID | publica | verificados | PRMTROS | - | - | - | 0 |
| `CERTIFICADOS` | 9 | VALID | publica | verificados | CNSCTVOS_EXTRCTOS, CRTFCDOS, PLZAS | INSERT CRTFCDOS, UPDATE CNSCTVOS_EXTRCTOS, UPDATE PLZAS | - | - | 0 |
| `CLIENTE_RESTRINGIDO` | 3 | VALID | publica | verificados | - | - | - | - | 0 |
| `ENVIAR_CORREO` | 4 | VALID | publica | verificados | - | - | - | - | 0 |
| `FECHA_INGRESO_SEG` | 5 | VALID | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | - | - | - | 0 |
| `FECHA_RETIRO_SEG` | 5 | VALID | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `FUN_CIUDADES_AUTORIZADAS` | 2 | VALID | publica | verificados | CDDES_ATRZDAS, SCRSL | - | - | - | 0 |
| `FUN_MESES_LIM_COBER` | 1 | VALID | publica | verificados | HIST_LIMITES_COB_INDEM | - | - | - | 1 |
| `FUN_MESES_LIM_INDEM` | 1 | VALID | publica | verificados | HIST_LIMITES_COB_INDEM | - | - | - | 1 |
| `FU_RESTA_MES30` | 3 | VALID | publica | verificados | - | - | F_ESBISIESTO | - | 0 |
| `F_ESBISIESTO` | 1 | VALID | publica | verificados | - | - | - | - | 1 |
| `INMUEBLE` | 15 | VALID | publica | verificados | ARRNDTRIOS, RSGOS_VGNTES_AMPRO | INSERT RSGOS_VGNTES_NVDDES, UPDATE DIRECCIONES | PKG_OPERACION.FUN_ANEXO_HOGAR, PKG_OPERACION.FUN_SERVICIO_ASISTENCIA | - | 0 |
| `INSERTAR_AUDITORIA` | 19 | VALID | publica | verificados | - | INSERT ADTRIAS | - | - | 0 |
| `INSERTAR_CERTIFICADO` | 5 | VALID | publica | verificados | CNSCTVOS_EXTRCTOS, PLZAS | INSERT CRTFCDOS, UPDATE CNSCTVOS_EXTRCTOS, UPDATE PLZAS | - | - | 0 |
| `INSERTAR_REGISTRO` | 4 | VALID | publica | verificados | - | INSERT CSNES_PLZAS | - | - | 0 |
| `INSERTA_CONCEPTO_LIQUIDACION` | 17 | VALID | publica | verificados | LQDCNES, LQDCNES_DTLLE, VLRES_PRDCTO | INSERT LQDCNES, INSERT LQDCNES_DTLLE, INSERT VLRES_LQDCION, UPDATE VLRES_LQDCION | - | - | 0 |
| `INSERTA_RECHAZO` | 10 | VALID | publica | verificados | - | INSERT NVDDES_RCHZDAS | - | - | 0 |
| `NOVEDAD_JURIDICO` | 2 | VALID | publica | verificados | AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS | - | - | - | 1 |
| `NOVEDAD_JURIDICO_AMPARO` | 3 | VALID | publica | verificados | AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS | - | - | - | 0 |
| `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | 10 | VALID | publica | verificados | - | INSERT DATOS_CONTRATOS, UPDATE DATOS_CONTRATOS | FECHA_INGRESO_SEG | - | 0 |
| `PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION` | 1 | VALID | publica | verificados | DDAS_VGNTES_ARRNDMNTOS, LMTES_IND_RSGOS, SSPNSNES_SNSTROS | UPDATE SSPNSNES_SNSTROS | FUN_MESES_LIM_COBER, FUN_MESES_LIM_INDEM | - | 0 |
| `PKG_DETALLE_OPERACION.FUN_TRAER_FECHA` | 5 | VALID | privada | verificados | CRTFCDOS, PLZAS | - | BUSCAR_PERIODO, INSERTAR_CERTIFICADO | - | 0 |
| `PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO` | 3 | VALID | publica | verificados | RSGOS_RCBOS_NVLOR, RSGOS_VGNTES_NVLOR | - | - | - | 0 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO` | 2 | VALID | publica | verificados | DATOS_CONTRATOS, PRMTROS, RSGOS_VGNTES | INSERT AUMENTOS_CONTRATOS | FECHA_INGRESO_SEG, RETORNA_TASA_IMP | - | 0 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_SIN` | 1 | VALID | publica | verificados | PRMTROS, RSGOS_VGNTES | INSERT AUMENTOS_CONTRATOS, INSERT DATOS_CONTRATOS, UPDATE DATOS_CONTRATOS | FECHA_INGRESO_SEG | - | 0 |
| `PKG_DETALLE_OPERACION.PRC_BUSCAR_TASA_REINGRESO` | 14 | VALID | publica | verificados | RSGOS_RCBOS_AMPRO, TRFA_AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_DETALLE_OPERACION.PRC_COPIAR_NOVEDADES` | 7 | VALID | privada | verificados | RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR | INSERT RSGOS_VGNTES_NVDDES, INSERT RSGOS_VGNTES_NVLOR | - | - | 0 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESA_CONTRATO` | 1 | VALID | publica | verificados | DATOS_CONTRATOS_HISTORICO, RSGOS_VGNTES_AVLOR | INSERT DATOS_CONTRATOS | - | - | 0 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | 13 | VALID | publica | verificados | AMPROS_PRDCTO, RCHZOS_NVDDES, RSGOS_RCBOS_AVLOR | - | INSERTAR_AUDITORIA, PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL | COMMIT | 0 |
| `PKG_DETALLE_OPERACION.PRC_VALIDAR_SEGURO` | 2 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | 7 | VALID | publica | verificados | AMPROS_PRDCTO, DIRECCIONES, RSGOS_VGNTES_AVLOR, VLRES_PRDCTO | - | - | - | 0 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_CONSULTA_AMPARO` | 1 | VALID | publica | verificados | AMPROS_SNSTROS | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_MAXIMA_FECHA` | 2 | VALID | publica | verificados | LQDCNES_DTLLE | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_TIPO_SNSTRO` | 1 | VALID | publica | verificados | VLRES_SNSTROS | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_VALOR_CONCEPTO` | 2 | VALID | publica | verificados | AMNTOS_SNSTROS | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_VERIFICA_LIQUIDACION` | 8 | VALID | privada | verificados | LQDCNES | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | 4 | VALID | publica | verificados | AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS, OBJCNES_SNSTROS, ORDNES_PGO, SSPNSNES_SNSTROS | INSERT ORDNES_PGO, UPDATE AVSOS_SNSTROS, UPDATE SSPNSNES_SNSTROS | FECHA_INGRESO_SEG, FUN_MESES_LIM_COBER, FUN_MESES_LIM_INDEM, PKG_SINIESTROS.FUN_FECHA_PAGO | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | 3 | VALID | publica | verificados | LQDCNES | UPDATE LQDCNES_DTLLE, UPDATE VLRES_DDAS, UPDATE VLRES_LQDCION | FECHA_INGRESO_SEG, FUN_MESES_LIM_COBER, FUN_MESES_LIM_INDEM, FU_RESTA_MES30 | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_IND_PAGOS` | 7 | VALID | publica | verificados | LMTES_IND_RSGOS | - | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | 16 | VALID | publica | verificados | LQDCNES, LQDCNES_DTLLE | INSERT LQDCNES, INSERT LQDCNES_DTLLE, INSERT VLRES_LQDCION, UPDATE VLRES_LQDCION | - | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | 12 | VALID | publica | verificados | AMNTOS_SNSTROS | INSERT VLRES_DDAS, UPDATE LQDCNES, UPDATE VLRES_DDAS | FU_RESTA_MES30 | - | 1 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | 12 | VALID | publica | verificados | AMPROS_SNSTROS, AVSOS_SNSTROS, LMTES_IND_RSGOS, LQDCNES_DTLLE, PLZAS, TRFA_AMPROS_PRDCTO, VLRES_DDAS, VLRES_SNSTROS | DELETE LQDCNES, DELETE LQDCNES_DTLLE, DELETE VLRES_LQDCION, INSERT ORDNES_PGO, UPDATE AVSOS_SNSTROS, UPDATE LQDCNES_DTLLE, UPDATE ORDNES_PGO | PKG_SINIESTROS.FUN_FECHA_PAGO | - | 1 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | 1 | VALID | publica | verificados | CRTFCDOS, PLZAS | - | - | - | 1 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_RET_MENSAJE_ERROR` | 1 | VALID | publica | verificados | - | - | - | - | 1 |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | 24 | VALID | publica | verificados | RSGOS_VGNTES_AVLOR, VLRES_PRDCTO | - | PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL | - | 0 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | 1 | VALID | publica | verificados | PLZAS | - | - | - | 1 |
| `PKG_OPERACION.FUN_FACTURADO_AMPARO` | 3 | VALID | publica | verificados | RASEGURADOS | - | - | - | 0 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | 4 | VALID | publica | verificados | PRMTROS | - | - | - | 0 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | 1 | VALID | publica | verificados | AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | 1 | VALID | publica | verificados | AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | 1 | VALID | publica | verificados | AMPROS_PRDCTO, VLRES_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_TIENE_RETIRO` | 3 | VALID | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES | - | - | - | 0 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | 2 | VALID | publica | verificados | AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | 5 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_SEGURO` | 4 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALIDA_VALOR` | 5 | VALID | publica | verificados | TRFA_AMPROS_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.FUN_VALOR_CONCEPTO` | 2 | VALID | publica | verificados | VLRES_PRDCTO | - | - | - | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | 17 | VALID | publica | verificados | PLZAS, RSGOS_RCBOS_AVLOR, RSGOS_VGNTES_AVLOR | INSERT RSGOS_RCBOS_AVLOR, INSERT RSGOS_VGNTES_AVLOR, UPDATE RSGOS_RCBOS_AVLOR, UPDATE RSGOS_VGNTES_AVLOR | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | 12 | VALID | publica | verificados | PLZAS, RSGOS_RCBO_VLOR, RSGOS_VGNTES_VLRES | INSERT RSGOS_RCBO_VLOR, INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_RCBO_VLOR, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | 13 | VALID | publica | verificados | PLZAS, RSGOS_RCBO_VLOR, RSGOS_VGNTES_VLRES, VLRES_PRDCTO | DELETE RSGOS_VGNTES_VLRES, INSERT RSGOS_RCBO_VLOR, INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_RCBO_VLOR, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_AMPAROS` | 28 | VALID | publica | verificados | PLZAS, RSGOS_RCBOS_AMPRO, RSGOS_RCBOS_AMPRO_AUX_POL_IND, RSGOS_VGNTES_AMPRO | INSERT RSGOS_RCBOS_AMPRO, INSERT RSGOS_VGNTES_AMPRO, UPDATE RSGOS_RCBOS_AMPRO, UPDATE RSGOS_VGNTES_AMPRO | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | 11 | VALID | publica | verificados | ARRNDTRIOS, PLZAS, RSGOS_RCBOS_NITS, RSGOS_VGNTES_NITS | INSERT RSGOS_RCBOS_NITS, INSERT RSGOS_VGNTES_NITS | CLIENTE_RESTRINGIDO | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_BORRAR_REGISTROS` | 7 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_NVLOR | DELETE AUMENTOS_CONTRATOS, DELETE DATOS_CONTRATOS, DELETE RSGOS_VGNTES, DELETE RSGOS_VGNTES_AMPRO, DELETE RSGOS_VGNTES_AVLOR, DELETE RSGOS_VGNTES_NITS, DELETE RSGOS_VGNTES_NVDDES, DELETE RSGOS_VGNTES_NVLOR, DELETE RSGOS_VGNTES_VLRES, DELETE SLCTDES_VGNTES | - | - | 0 |
| `PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD` | 24 | VALID | publica | verificados | - | - | FU_RESTA_MES30 | - | 0 |
| `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | 7 | VALID | publica | verificados | AMPROS_PRDCTO, RSGOS_VGNTES_AVLOR | - | - | - | 0 |
| `PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA` | 3 | VALID | publica | verificados | RSGOS_VGNTES | - | - | - | 1 |
| `PKG_OPERACION.PRC_DEV_PRIMAS` | 15 | VALID | publica | verificados | PRMTROS, RSGOS_VGNTES_AMPRO, TRFA_AMPROS_PRDCTO | INSERT NVDDES, INSERT RSGOS_VGNTES_NVDDES, UPDATE CRTFCDOS | BUSCAR_CERTIFICADO, INSERTAR_AUDITORIA | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | 13 | VALID | publica | verificados | PRMTROS, TRFA_AMPROS_PRDCTO | INSERT NVDDES, UPDATE CRTFCDOS | BUSCAR_CERTIFICADO, INSERTAR_AUDITORIA | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL` | 3 | VALID | publica | verificados | - | INSERT PARMTROS_AMPRO_SLCTUD | - | - | 0 |
| `PKG_OPERACION.PRC_INGRESOS` | 19 | VALID | publica | verificados | PLZAS, RSGOS_RCBOS, RSGOS_RCBOS_AUX_POL_IND, RSGOS_VGNTES | INSERT RSGOS_RCBOS, INSERT RSGOS_VGNTES, INSERT SLCTDES_VGNTES, UPDATE RSGOS_RCBOS, UPDATE RSGOS_VGNTES | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | 18 | VALID | publica | verificados | PLZAS, RSGOS_RCBOS_NVDAD_AUX_POL_IND, RSGOS_RCBOS_NVLOR, RSGOS_VGNTES_NVDDES | INSERT RSGOS_RCBOS_NVDAD, INSERT RSGOS_RCBOS_NVLOR, INSERT RSGOS_VGNTES_NVDDES, INSERT RSGOS_VGNTES_NVLOR, UPDATE RSGOS_RCBOS_NVDAD, UPDATE RSGOS_RCBOS_NVLOR, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSGOS_VGNTES_NVLOR | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_LIQUIDACION` | 30 | VALID | publica | verificados | AMPROS_PRDCTO, PLZAS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, TRFA_AMPROS_PRDCTO | - | PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, TASAS | - | 0 |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | 30 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, TRFA_AMPROS_PRDCTO | - | TASAS | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_NOVEDADES` | 23 | VALID | publica | verificados | AMPROS_PRDCTO, ARRNDTRIOS, PRMTROS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, TRFA_AMPROS_PRDCTO, VLRES_PRDCTO | - | INSERTAR_AUDITORIA, TASAS, TRAER_FECHA_RETIRO | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_VALIDAR_ANULADO` | 5 | VALID | publica | verificados | ARRNDTRIOS, RSLTDOS_ARRNDTRIOS | - | - | - | 0 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | 26 | VALID | publica | verificados | ARRNDTRIOS, ASGRDOS_AMPROS, AVSOS_SNSTROS, CNSCTVOS_EXTRCTOS, CRTFCDOS, FCHAS_PGO, PLZAS, PRMTROS, RASEGURADOS, ROLES_USRIOS, RSGOS_RCBOS, RSGOS_RCBOS_NVDAD, RSGOS_VGNTES, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_NVDDES, RSLTDOS_ARRNDTRIOS, RSLTDO_ESTDIO, SLCTDES_ESTDIOS, TRFA_AMPROS_PRDCTO | INSERT CRTFCDOS, INSERT RSGOS_CON_SNSTROS | BUSCAR_CERTIFICADO, BUSCAR_PERIODO, FECHA_INGRESO_SEG, FU_RESTA_MES30, NOVEDAD_JURIDICO, NOVEDAD_JURIDICO_AMPARO, PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE | - | 0 |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | 35 | VALID | publica | verificados | RSGOS_RCBOS_NVDAD, RSGOS_VGNTES_NVDDES | INSERT ACMLDOS_AMPRO, INSERT NVDDES, INSERT RSGOS_VGNTES_NVDDES, INSERT RSMEN_NVDDES_CRTFCDO, UPDATE ACMLDOS_AMPRO, UPDATE CRTFCDOS, UPDATE NVDDES, UPDATE PLZAS, UPDATE RSGOS_VGNTES_AMPRO, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSMEN_NVDDES_CRTFCDO | - | ROLLBACK | 0 |
| `PKG_OPERACION.PRC_VALOR_BASE` | 8 | VALID | publica | verificados | RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_VLRES, VLRES_PRDCTO | INSERT RSGOS_VGNTES_VLRES, UPDATE RSGOS_VGNTES_VLRES | - | ROLLBACK | 0 |
| `PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL` | 2 | VALID | publica | verificados | PARMTROS_AMPRO_SLCTUD | - | - | - | 1 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | 4 | VALID | publica | verificados | FORMAS_GIRO, POLIZAS_CIERRES | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | 6 | VALID | publica | verificados | FORMAS_GIRO, POLIZAS_CIERRES | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | 5 | VALID | publica | verificados | FORMAS_GIRO, POLIZAS_CIERRES | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | 3 | VALID | publica | verificados | PLZAS | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | 2 | VALID | publica | verificados | AVSOS_SNSTROS, V_ABRESTDCUENTASTT | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | 1 | VALID | publica | verificados | AVSOS_SNSTROS, V_ABRESTDCUENTASTT | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | 1 | VALID | publica | verificados | FORMAS_GIRO | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN` | 1 | VALID | publica | verificados | FORMAS_GIRO | - | - | - | 0 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO` | 1 | VALID | publica | verificados | FORMAS_GIRO | - | - | - | 0 |
| `PKG_SINIESTROS.VALIDA_ORDEN_FECHA` | 1 | VALID | publica | verificados | FCHAS_PGO | - | - | - | 0 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | 8 | VALID | publica | verificados | - | INSERT AUDITORIA_RESTRING | - | - | 0 |
| `PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES` | 2 | VALID | publica | verificados | - | - | - | - | 0 |
| `PK_TERCEROS.F_NOMBRES` | 2 | VALID | publica | verificados | - | - | - | - | 0 |
| `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | 4 | VALID | publica | verificados | - | - | - | - | 0 |
| `PR_CORREGIR_LIQUIDACION` | 10 | VALID | publica | verificados | LQDCNES_DTLLE | UPDATE VLRES_LQDCION | FU_RESTA_MES30, INSERTA_CONCEPTO_LIQUIDACION, PKG_SINIESTROS.FUN_FECHA_PAGO | - | 0 |
| `RETORNA_TASA_IMP` | 2 | VALID | publica | verificados | HSTRCO_IMPSTOS, IMPSTOS | - | - | - | 1 |
| `SUSPENSION_PAGOS_RETIRO` | 6 | VALID | publica | verificados | AVSOS_SNSTROS | INSERT SSPNSNES_SNSTROS, UPDATE AVSOS_SNSTROS, UPDATE SSPNSNES_SNSTROS | - | - | 0 |
| `TASAS` | 0 | VALID | publica | verificados | RSGOS_VGNTES_AMPRO | UPDATE RSGOS_VGNTES_AMPRO | - | COMMIT | 0 |
| `TRAER_FECHA_RETIRO` | 9 | VALID | publica | verificados | RSGOS_RCBOS_NVDAD | - | - | ROLLBACK | 1 |
| `VERIFICAR_FACTURA_N` | 6 | VALID | publica | verificados | LQDCNES_DTLLE | INSERT DDAS_PLZAS | - | - | 0 |

## 4. Control transaccional de la base

COMMIT y ROLLBACK (no autónomos) alcanzables desde cada rutina que invoca la forma. Son la fuente de la sección de transacción del diseño.

| Rutina invocada | Sentencia | Dónde | Ruta de llamadas |
|---|---|---|---|
| `ACTUALIZAR_TASA` | ROLLBACK | `ACTUALIZAR_TASA` L424, L433 | ACTUALIZAR_TASA |
| `ACTUALIZAR_TASA` | COMMIT | `ACTUALIZAR_TASA` L427 | ACTUALIZAR_TASA |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | COMMIT | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` L1720 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_NOVEDADES` L11773, L11784, L11810, L11839, L11843, L11889, L11969, L12013, L12040, L12059, L12080, L12102, L12142, L12171, L12200, L12249, L12302 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` L8613, L8671, L8752, L8791, L8835, L8912, L9008, L9047 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_AMPAROS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALOR` L6307, L6349, L6417, L6444, L6475, L6517, L6585, L6612 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALOR |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALORES` L6699, L6763, L6782, L6824, L6879, L6905, L6926, L6990, L7009, L7051, L7106, L7132 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALORES |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_AMPAROS` L7686, L7720, L7816, L7840, L7877, L8002, L8091, L8148, L8257, L8398, L8487 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_AMPAROS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_ARRENDATARIOS` L7298, L7347, L7383, L7402, L7455, L7504, L7540 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ARRENDATARIOS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_INGRESOS` L5431, L5465, L5546, L5552, L5557, L5582, L5615, L5700, L5704, L5729, L5810, L5814, L5839, L5893, L5974, L5980, L5985, L6067, L6071, L6096, L6178, L6182, L6207 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_INSERTA_NOVEDAD` L9244, L9272, L9294, L9347, L9374, L9392, L9423, L9427, L9489, L9512, L9543, L9564, L9591, L9596, L9626, L9656, L9785, L9806, L9824, L9855, L9859, L9921, L9944, L9975, L9996, L10023, L10028, L10058, L10088 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INSERTA_NOVEDAD |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_LIQUIDACION_T` L1719 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_LIQUIDACION_T |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_VALORES_PRIMAS` L10229, L10277, L10332, L10338, L10379, L10422, L10468, L10511, L10556, L10600, L10638, L10660, L10716, L10764, L10827, L10847, L10892, L10900, L10958, L10978, L11023, L11031, L11189, L11230, L11274, L11282, L11318, L11324, L11341, L11358, L11401, L11426, L11442, L11460, L11485 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALORES_PRIMAS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `PKG_OPERACION.PRC_VALOR_BASE` L12370, L12385, L12392 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALOR_BASE |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | COMMIT | `TASAS` L50 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? TASAS |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `TRAER_FECHA_RETIRO` L28 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? TRAER_FECHA_RETIRO |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | ROLLBACK | `TRG_RGOS_RCBOS_AUX_POL_IND` L241 | PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS ? TRG_RGOS_RCBOS_AUX_POL_IND |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_NOVEDADES` L11773, L11784, L11810, L11839, L11843, L11889, L11969, L12013, L12040, L12059, L12080, L12102, L12142, L12171, L12200, L12249, L12302 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` L8613, L8671, L8752, L8791, L8835, L8912, L9008, L9047 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_AMPAROS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALOR` L6307, L6349, L6417, L6444, L6475, L6517, L6585, L6612 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALOR |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALORES` L6699, L6763, L6782, L6824, L6879, L6905, L6926, L6990, L7009, L7051, L7106, L7132 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ACTUALIZA_VALORES |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_AMPAROS` L7686, L7720, L7816, L7840, L7877, L8002, L8091, L8148, L8257, L8398, L8487 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_AMPAROS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_ARRENDATARIOS` L7298, L7347, L7383, L7402, L7455, L7504, L7540 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_ARRENDATARIOS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_INGRESOS` L5431, L5465, L5546, L5552, L5557, L5582, L5615, L5700, L5704, L5729, L5810, L5814, L5839, L5893, L5974, L5980, L5985, L6067, L6071, L6096, L6178, L6182, L6207 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_INSERTA_NOVEDAD` L9244, L9272, L9294, L9347, L9374, L9392, L9423, L9427, L9489, L9512, L9543, L9564, L9591, L9596, L9626, L9656, L9785, L9806, L9824, L9855, L9859, L9921, L9944, L9975, L9996, L10023, L10028, L10058, L10088 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INSERTA_NOVEDAD |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_LIQUIDACION_T` L1719 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_LIQUIDACION_T |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_VALORES_PRIMAS` L10229, L10277, L10332, L10338, L10379, L10422, L10468, L10511, L10556, L10600, L10638, L10660, L10716, L10764, L10827, L10847, L10892, L10900, L10958, L10978, L11023, L11031, L11189, L11230, L11274, L11282, L11318, L11324, L11341, L11358, L11401, L11426, L11442, L11460, L11485 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALORES_PRIMAS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `PKG_OPERACION.PRC_VALOR_BASE` L12370, L12385, L12392 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_VALOR_BASE |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | COMMIT | `TASAS` L50 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? TASAS |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `TRAER_FECHA_RETIRO` L28 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? TRAER_FECHA_RETIRO |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | ROLLBACK | `TRG_RGOS_RCBOS_AUX_POL_IND` L241 | PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP ? PKG_OPERACION.PRC_NOVEDADES ? PKG_OPERACION.PRC_INGRESOS ? TRG_RGOS_RCBOS_AUX_POL_IND |
| `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_AMPAROS` L8613, L8671, L8752, L8791, L8835, L8912, L9008, L9047 | PKG_OPERACION.PRC_ACTUALIZA_AMPAROS |
| `PKG_OPERACION.PRC_ACTUALIZA_VALOR` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALOR` L6307, L6349, L6417, L6444, L6475, L6517, L6585, L6612 | PKG_OPERACION.PRC_ACTUALIZA_VALOR |
| `PKG_OPERACION.PRC_ACTUALIZA_VALORES` | ROLLBACK | `PKG_OPERACION.PRC_ACTUALIZA_VALORES` L6699, L6763, L6782, L6824, L6879, L6905, L6926, L6990, L7009, L7051, L7106, L7132 | PKG_OPERACION.PRC_ACTUALIZA_VALORES |
| `PKG_OPERACION.PRC_AMPAROS` | ROLLBACK | `PKG_OPERACION.PRC_AMPAROS` L7686, L7720, L7816, L7840, L7877, L8002, L8091, L8148, L8257, L8398, L8487 | PKG_OPERACION.PRC_AMPAROS |
| `PKG_OPERACION.PRC_ARRENDATARIOS` | ROLLBACK | `PKG_OPERACION.PRC_ARRENDATARIOS` L7298, L7347, L7383, L7402, L7455, L7504, L7540 | PKG_OPERACION.PRC_ARRENDATARIOS |
| `PKG_OPERACION.PRC_DEV_PRIMAS` | ROLLBACK | `PKG_OPERACION.PRC_DEV_PRIMAS` L1822, L1826 | PKG_OPERACION.PRC_DEV_PRIMAS |
| `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | ROLLBACK | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` L2016, L2020 | PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA |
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
| `TASAS` | COMMIT | `TASAS` L50 | TASAS |

## 5. Errores que lanza la base (`RAISE_APPLICATION_ERROR`)

El paquete debe traducirlos a sus códigos de resultado.

| Objeto | Código | Mensaje | Línea |
|---|---|---|---|
| `ACTUALIZA_PGO` | -20101 | Error al insertar PRMTROS  | 60 |
| `ADT_TASAS` | -20101 | Error al insertar Auditoria de Cambio de Tasas | 24 |
| `ANULA_SINIESTRO` | -20501 | Error anulando el siniestro, el estado de pago es incorrecto | 19 |
| `ANULA_SINIESTRO` | -20501 | Error en el estado del siniestro. Esta intentando activar un siniestro anulado | 23 |
| `AUD_BRRDO` | -20500 | Error en trigger AUD_BRRDO, la liquidacion esta terminada, no la puede borrar. | 15 |
| `AUT_ESTDOS` | -20001 | Error insertando auditoria de los estados de siniestros. | 31 |
| `BORRAR_LIQUIDACION_NEG` | -20501 | No Borro valores liquidacion  | 36 |
| `BORRAR_LIQUIDACION_NEG` | -20502 | Borrando valores liquidacion  | 42 |
| `BORRAR_LIQUIDACION_NEG` | -20503 | Borrando lqdcnes dtlle  | 55 |
| `BORRAR_LIQUIDACION_NEG` | -20504 | Borrando lqdcnes  | 65 |
| `BORRAR_LIQUIDACION_NEG` | -20505 | No borro lqdcnes  | 72 |
| `CLIENTE_RESTRINGIDO` | -20501 | - | 19 |
| `CLIENTE_RESTRINGIDO` | -20501 | Error convirtiendo el tipo de identificacion del tercero | 21 |
| `CLIENTE_RESTRINGIDO` | -20501 | ERROR CONSULTANDO CLIENTE RESTRINGIDO | 40 |
| `FECHA_INGRESO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo retirado  | 53 |
| `FECHA_INGRESO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo  | 58 |
| `FECHA_RETIRO_SEG` | -20501 | Error consultando la fecha de ingreso del riesgo retirado  | 49 |
| `INMUEBLE` | -20501 | No se puede realizar la novedad no cumple con pol�ticas de hogar. | 139 |
| `INSERTAR_CERTIFICADO` | -20501 | NO EXISTE LA POLIZA | 66 |
| `INSERTAR_CERTIFICADO` | -20501 | NO EXISTE NUMERACION PARA LOS EXTRACTOS | 77 |
| `INSERTAR_CERTIFICADO` | -20502 | ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS | 79 |
| `INSERTAR_CERTIFICADO` | -20503 | NO EXISTE NUMERACION PARA LOS EXTRACTOS | 87 |
| `INSERTAR_CERTIFICADO` | -20504 | ERROR AL ACTUALIZAR LA NUMERACION PARA LOS EXTRACTOS | 89 |
| `INSERTAR_CERTIFICADO` | -20505 | NO PUDO INSERTAR EN CERTIFICADOS. | 112 |
| `INSERTAR_CERTIFICADO` | -20506 | NO PUDO INSERTAR EN CERTIFICADOS. | 121 |
| `INSERTAR_REGISTRO` | -20501 | - | 7 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20801 | Error insertando los valores de la liquidacion. < CNCPTO_VLOR > | 76 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20801 | Error insertando los valores de la liquidacion. | 108 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20800 | Error actualizando los valores de la liquidacion. | 113 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20803 | No pudo Adicionar la Liquidacion  | 143 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20804 | Error al insertar la liquidacion | 147 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20805 | No pudo Adicionar la Liquidacion  | 157 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20806 | No adiciono la liquidacion, tipo ya existe | 163 |
| `INSERTA_CONCEPTO_LIQUIDACION` | -20806 | Error insertando el detalle de la liquidacion. | 214 |
| `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | -20501 | Error en el ingreso de datos del contrato  | 5843 |
| `PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION` | -20507 | Error actualizando el levante de la suspensi�n. | 1387 |
| `PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO` | -20501 | - | 148 |
| `PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO` | -20501 | - | 152 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO` | -20522 | - | 5561 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO` | -20502 | error al calcular la proyecci�n de aumentos del canon, no existe el valor de aumento para un a�o est | 5583 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO` | -20501 | - | 5658 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESA_CONTRATO` | -20501 | - | 7046 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20501 | - | 1496 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20501 | - | 1537 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20503 | El c�digo arrojado como error no existe. Consulte al administrador del sistema. | 1583 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20504 | No se puede realizar el reingreso al seguro.  | 1588 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20501 | - | 1621 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20501 | - | 1634 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20233 | - | 1707 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | -20501 | Error en ativar la cobertura .. | 1709 |
| `PKG_DETALLE_OPERACION.PRC_VALIDAR_SEGURO` | -20501 | LA SOLICITUD SE ENCUENTRA ASEGURADA POR EL AMPARO Y EL CONCEPTO.  VERIFIQUE LA NOVEDAD | 1296 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | El amparo no existe en la aplicaci�n. | 81 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | El concepto no existe en la aplicaci�n. | 93 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error obteniendo la prima de hogar. | 122 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error obteniendo la prima de hogar. | 136 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20501 | Error en direcci�n  | 166 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20502 | Error en direcci�n  | 169 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | -20502 | Error en obtener prima de asistencia  | 179 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_CONSULTA_AMPARO` | -20139 | Error en la consulta del amparo | 94 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_MAXIMA_FECHA` | -20139 | Error en la consulta de la fecha m�xima   | 75 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20133 | Error en la  consulta de la fecha de pago. | 1267 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20233 | Las Fechas desde y hasta son Inconsistentes  | 1311 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20133 | Error en pk_liquidacion orden de pago.. | 1339 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20138 | No se pudo Actualizar el Siniestro  | 1364 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20134 | No se pudo Actualizar el Siniestro  | 1385 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20133 | ERROR INSERTANDO ORDNES_PGO  | 1407 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | -20133 | Error en la  consulta de la fecha de pago. | 1476 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | -20183 | - | 1060 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | -20183 | Error actualizando lqdcnes_dtlle... | 1074 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | -20186 | Error actualizando vlres_lqdcion... | 1087 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | -20187 | Error actualizando vlres_ddas... | 1102 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | Error insertando los valores de la liquidacion. | 844 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | Error actualizando valores liquidacion  | 849 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | Error actualizando val liq. | 855 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | No pudo Adicionar la Liquidacion  | 888 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | Error al ingresar liquidacion | 892 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | No pudo Adicionar la Liquidacion  | 902 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | No pudo Adicionar la Liquidacion  | 906 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | -20134 | Error insertando el detalle de la liquidacion. | 952 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | -20134 | ERROR AL ACTUALIZAR VALOR CONSTITUIDO DEUDA  | 312 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | -20134 | Error en pr_inserta_cncpto_liquidacion.  | 345 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | -20197 | Error actualizando la fecha de pago...  | 357 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | ERROR INSERTANDO ORDNES_PGO  | 531 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | ERROR ACTUALIZANDO ORDNES_PGO  | 548 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | No Se Pudieron Reanudar las Liquidaciones Fijas  | 569 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | No Se Pudieron Borrar Liq. Suspendidas  | 593 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | Error en la  consulta de la fecha de pago. | 612 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | No encontro la fecha de pago. | 616 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | -20134 | No se pudo Actualizar el Siniestro  | 753 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20550 | NO SE PUEDE CONSULTAR LA POLIZA DEL LOGIN  | 143 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20551 | NO SE PUEDE CONSULTAR EL CERIFICADO DE LA POLIZA  | 156 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20552 | NO SE PUEDE CONSULTAR EL CERIFICADO Y FECHA DE LA POLIZA  | 168 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20553 | NO SE PUEDE CONSULTAR EL CERIFICADO Y FECHA DE LA POLIZA  | 178 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | -20554 | NO EXISTE POLIZA VIGENTE PARA EL LOGIN  | 183 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | -20501 | Error en la consulta de la p�liza.. | 209 |
| `PKG_OPERACION.FUN_FACTURADO_AMPARO` | -20501 | - | 445 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | -20502 | Error consultando el parametro de # de meses hogar. | 901 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | -20010 | Error al consultar el Amparo   | 654 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | -20010 | Error al consultar el Amparo   | 625 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | La ciudad no existe. | 326 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar el amparo.  | 336 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar el amparo.  | 347 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | -20501 | Error al consultar si tiene servicio de asistencia.  | 361 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | -20501 | Error en la consulta del Amparo. | 821 |
| `PKG_OPERACION.FUN_VALOR_CONCEPTO` | -20010 | Error al consultar el Concepto   | 725 |
| `PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA` | -20501 | ERROR EN CALCULO DE VALOR DISMINUCION IVA | 16823 |
| `PKG_OPERACION.PRC_DEV_PRIMAS` | -20501 | - | 1784 |
| `PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL` | -20502 | Error al Insertar Par�metro Iva - Cl�usula Penal | 16944 |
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
| `PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL` | -20502 | Error al Retornar Par�metro Iva - Cl�usula Penal | 1108 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20910 | Error en la consulta de la forma de giro de la poliza.. | 767 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique.. | 782 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20808 | Error en la consulta de la fecha de pago.. | 818 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | -20807 | Error en la consulta de la fecha de pago.. | 828 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20809 | Error en la consulta de la forma de giro de la poliza.. | 859 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20808 | Error en la consulta del tipo de siniestro.. | 875 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo de siniestro..Verif | 880 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique.. | 886 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20808 | Error en la consulta de la fecha de pago.. | 923 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20807 | Error en la consulta de la fecha de pago.. | 933 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20809 | Error en la consulta de la forma de giro de la poliza.. | 963 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20808 | Error en la consulta del tipo de siniestro.. | 979 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo de siniestro..Verif | 985 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20811 | Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique.. | 992 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20807 | Error en la consulta de la fecha de pago.. | 1029 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | -20809 | Error en la consulta de la fecha de pago.. | 1039 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | -20806 | La poliza no tiene parametrizada secuencia de forma de giro... | 485 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | -20806 | Error en la consulta de forma de giro de la poliza.. | 491 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | -20012 | Error consultando la deuda de la solicitud. | 65 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | -20804 | Error al consultar el tipo de siniestro.  | 71 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | -20012 | Error consultando la deuda de la solicitud. | 117 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | -20805 | Error al consultar el tipo de siniestro.  | 123 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | -20807 | Error en la consulta del tipo del siniestro.. | 740 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 869 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 873 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 895 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 899 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20502 | Error consultando si el cliente es cliente restringido  | 915 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20501 | Error consultando si el cliente es cliente restringido  | 917 |
| `PK_TERCEROS.F_NOMBRES` | -20700 | error consultando los nombres del tercero  | 414 |
| `PR_CORREGIR_LIQUIDACION` | -20501 | Error extrayendo la fecha de pago.  | 94 |
| `PR_CORREGIR_LIQUIDACION` | -20502 | No encontro fecha de pago.  | 97 |
| `RETORNA_TASA_IMP` | -20501 | No se encuentra parametrizado el impuesto | 33 |
| `RETORNA_TASA_IMP` | -20501 | Existen m�s de dos vigencias en la tabla de impuestos | 37 |
| `RETORNA_TASA_IMP` | -20502 | Error consultando la tasa en la vigencia dada como par�metro  | 39 |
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
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 42 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 58 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 74 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 90 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 106 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 121 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 137 |
| `TRG_CNTRTOS_DEUDAS` | -20500 | - | 153 |
| `TRG_DATOS_CONTRATO` | -20501 | - | 61 |
| `TRG_DESTINO_TIPO` | -20101 | Error al insertar en auditoria Destino de Inmueble. TRG_DESTINO_TIPO  | 22 |
| `TRG_DESTINO_TIPO` | -20102 | Error al insertar en auditoria Tipo de Inmueble . TRG_DESTINO_TIPO  | 35 |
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
| `TRG_DIRECCIONES` | -20550 | Error en trigger trg_direcciones historico  | 32 |
| `TRG_DOBLE_CRTFCDO_AFT` | -20019 | Existe un certificado con la misma fecha de producci�n.  | 19 |
| `TRG_HSTRCO_LIMITES` | -20500 | Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites.. | 42 |
| `TRG_HSTRCO_SSPNSNES` | -20101 | Error al insertar en Historico de Suspensiones.. TRG_HSTRCO_SSPNSNES  | 30 |
| `TRG_INDUCCIONES_DDAS` | -20501 | Error insertando la solicitud en novedades datacr�dito  | 38 |
| `TRG_INDUCCIONES_DDAS` | -20501 | Error consultando la solicitud  | 45 |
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
| `TRG_RVC_FECHA` | -20501 | La fecha de iniciaci�n del contrato no puede ser mayor a la fecha actual | 17 |
| `TRG_VALDA_VLD` | -20501 | Error insertando los conceptos en vlres_ddas al desistir el siniestro | 32 |
| `TRG_VALIDA_DDPLZAS` | -20501 | Error, la fecha de ingreso del reintegro es diferente a la del dma | 14 |
| `TRG_VALIDA_FECHA` | -20500 | Error en trigger TRG_VALIDA_FECHA, en la consulta del periodo..  | 23 |
| `TRG_VALIDA_FECHA` | -20501 | Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha..  | 54 |
| `TRG_VALIDA_FECHA` | -20502 | Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha..  | 57 |
| `TRG_VALIDA_FECHA` | -20503 | Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor al �ltimo d�a del periodo actual..  | 65 |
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
| `TR_ESTDO_CMPRMSO` | -20504 | Error. Al Insertar en la tabla de ADTRIA_CNTRLES | 32 |
| `TR_ESTDO_CMPRMSO` | -20505 | Error. Al Insertar en la tabla de DTLLE_CNTRLES | 101 |
| `TR_ESTDO_CMPRMSO` | -20500 | - | 107 |
| `TR_EST_DDA_POL` | -20501 | - | 26 |
| `TR_LQD_FCHA` | -20501 | La fecha de pago no se encuentra vigente  | 26 |
| `TR_LQD_FCHA` | -20502 | Error en estado de la fecha  | 32 |
| `TR_LQD_FCHA` | -20503 | Error insertando auditoria en lqdcnes_bk  | 42 |
| `TR_LQD_FCHA` | -20504 | Error insertando auditoria en lqdcnes_bk  | 50 |
| `TR_MRCAS_CMPRMSO` | -20500 | - | 46 |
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
| `VERIFICAR_FACTURA_N` | -20501 | - | 42 |

## 6. Objetos no analizados

`DISABLED`: no se dispara; `sin_fuente`: falta en el repositorio (ver `objetos_bd_consultas.json`); `profundidad`: usa `--profundidad` mayor para seguir la cascada.

| Objeto | Tipo | Motivo | Origen |
|---|---|---|---|
| `TRG_FCHA_PGO` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE LQDCNES_DTLLE |
| `TRG_RIVN_ASIS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE RSGOS_VGNTES_NVDDES |
| `TRUPDSA_ADMSISAACMLDOS_AMPRO` | trigger | DISABLED | rutina ACTUALIZAR_TASA -> UPDATE ACMLDOS_AMPRO |
| `TRUPDSA_ADMSISAAJSTES_SNSTROS` | trigger | DISABLED | forma -> INSERT,UPDATE AJSTES_SNSTROS |
| `TRUPDSA_ADMSISAAVSOS_SNSTROS` | trigger | DISABLED | forma -> UPDATE AVSOS_SNSTROS |
| `TRUPDSA_ADMSISACRTFCDOS` | trigger | DISABLED | forma -> INSERT,UPDATE CRTFCDOS |
| `TRUPDSA_ADMSISADDAS_ARRNDTRIO` | trigger | DISABLED | forma -> UPDATE DDAS_ARRNDTRIOS |
| `TRUPDSA_ADMSISADETALLE_CASOS_` | trigger | DISABLED | trigger TRG_ACTUALIZA_ESTADO -> UPDATE DETALLE_CASOS_COBRAR |
| `TRUPDSA_ADMSISADIRECCIONES` | trigger | DISABLED | forma -> INSERT,UPDATE DIRECCIONES |
| `TRUPDSA_ADMSISALQDCNES` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE LQDCNES |
| `TRUPDSA_ADMSISALQDCNES_DTLLE` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE LQDCNES_DTLLE |
| `TRUPDSA_ADMSISANVDDES` | trigger | DISABLED | forma -> INSERT NVDDES |
| `TRUPDSA_ADMSISAPLZAS` | trigger | DISABLED | forma -> UPDATE PLZAS |
| `TRUPDSA_ADMSISARSGOS_CON_SNST` | trigger | DISABLED | rutina PKG_OPERACION.PRC_VALIDA_MANUAL -> INSERT RSGOS_CON_SNSTROS |
| `TRUPDSA_ADMSISARSGOS_VGNTES` | trigger | DISABLED | forma -> DELETE RSGOS_VGNTES |
| `TRUPDSA_ADMSISARSGOS_VGNTES_A` | trigger | DISABLED | forma -> DELETE RSGOS_VGNTES_AMPRO |
| `TRUPDSA_ADMSISARSGOS_VGNTES_N` | trigger | DISABLED | forma -> DELETE,INSERT RSGOS_VGNTES_NITS |
| `TRUPDSA_ADMSISARSGOS_VGNTES_V` | trigger | DISABLED | forma -> DELETE RSGOS_VGNTES_VLRES |
| `TRUPDSA_ADMSISARSMEN_NVDDES_C` | trigger | DISABLED | rutina ACTUALIZAR_TASA -> UPDATE RSMEN_NVDDES_CRTFCDO |
| `TRUPDSA_ADMSISASLCTDES_VGNTES` | trigger | DISABLED | forma -> DELETE SLCTDES_VGNTES |
| `TRUPDSA_ADMSISAVLRES_DDAS` | trigger | DISABLED | forma -> INSERT,UPDATE VLRES_DDAS |
| `TRUPDSA_ADMSISAVLRES_LQDCION` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE VLRES_LQDCION |
| `TR_ACTUALIZACION` | trigger | DISABLED | trigger TRI_ACT_LIQUI -> INSERT VLRES_LQDCION_IMG |

## 7. Anexo: fuentes

| Objeto | Archivo | Líneas | Origen | Modificado |
|---|---|---|---|---|
| `ACTUALIZAR_TASA` | `Procedimientos/ACTUALIZAR_TASA.prc` | 1-556 | local | 2025-03-21T13:13:31-05:00 |
| `BORRAR_LIQUIDACION_NEG` | `Procedimientos/BORRAR_LIQUIDACION_NEG.prc` | 1-88 | local | 2025-03-21T13:13:31-05:00 |
| `BUSCAR_CERTIFICADO` | `Procedimientos/BUSCAR_CERTIFICADO.prc` | 1-37 | local | 2025-03-21T13:13:31-05:00 |
| `BUSCAR_PERIODO` | `Funciones/BUSCAR_PERIODO.fnc` | 1-28 | local | 2025-03-21T13:13:31-05:00 |
| `CERTIFICADOS` | `Procedimientos/CERTIFICADOS.prc` | 1-177 | local | 2025-03-21T13:13:31-05:00 |
| `CLIENTE_RESTRINGIDO` | `Procedimientos/CLIENTE_RESTRINGIDO.prc` | 1-57 | local | 2025-03-21T13:13:31-05:00 |
| `ENVIAR_CORREO` | `Procedimientos/ENVIAR_CORREO.prc` | 1-81 | local | 2025-03-21T13:13:31-05:00 |
| `FECHA_INGRESO_SEG` | `Funciones/FECHA_INGRESO_SEG.fnc` | 1-75 | local | 2025-03-21T13:13:31-05:00 |
| `FECHA_RETIRO_SEG` | `Funciones/FECHA_RETIRO_SEG.fnc` | 1-70 | local | 2025-03-21T13:13:31-05:00 |
| `FUN_CIUDADES_AUTORIZADAS` | `Funciones/FUN_CIUDADES_AUTORIZADAS.fnc` | 1-41 | local | 2025-03-21T13:13:31-05:00 |
| `FUN_MESES_LIM_COBER` | `Funciones/FUN_MESES_LIM_COBER.fnc` | 1-61 | local | 2025-03-21T13:13:31-05:00 |
| `FUN_MESES_LIM_INDEM` | `Funciones/FUN_MESES_LIM_INDEM.fnc` | 1-58 | local | 2025-03-21T13:13:31-05:00 |
| `FU_RESTA_MES30` | `Funciones/FU_RESTA_MES30.fnc` | 1-80 | local | 2025-03-21T13:13:31-05:00 |
| `F_ESBISIESTO` | `Funciones/F_ESBISIESTO.fnc` | 1-25 | local | 2025-03-21T13:13:31-05:00 |
| `INMUEBLE` | `Procedimientos/INMUEBLE.prc` | 1-166 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTAR_AUDITORIA` | `Procedimientos/INSERTAR_AUDITORIA.prc` | 1-24 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTAR_CERTIFICADO` | `Procedimientos/INSERTAR_CERTIFICADO.prc` | 1-140 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTAR_REGISTRO` | `Procedimientos/INSERTAR_REGISTRO.prc` | 1-20 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTA_CONCEPTO_LIQUIDACION` | `Procedimientos/INSERTA_CONCEPTO_LIQUIDACION.prc` | 1-242 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTA_RECHAZO` | `Procedimientos/INSERTA_RECHAZO.prc` | 1-34 | local | 2025-03-21T13:13:31-05:00 |
| `NOVEDAD_JURIDICO` | `Funciones/NOVEDAD_JURIDICO.fnc` | 1-74 | local | 2025-10-21T10:57:22-05:00 |
| `NOVEDAD_JURIDICO_AMPARO` | `Funciones/NOVEDAD_JURIDICO_AMPARO.fnc` | 1-76 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 5674-5846 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION` | `Packages/PKG_DETALLE_OPERACION.pkb` | 1310-1410 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.FUN_TRAER_FECHA` | `Packages/PKG_DETALLE_OPERACION.pkb` | 170-259 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 88-158 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 5399-5661 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.METODO_AUMENTOS_SIN` | `Packages/PKG_DETALLE_OPERACION.pkb` | 5242-5386 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.PRC_BUSCAR_TASA_REINGRESO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 1146-1274 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.PRC_COPIAR_NOVEDADES` | `Packages/PKG_DETALLE_OPERACION.pkb` | 1061-1134 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESA_CONTRATO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 6987-7047 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 1426-1723 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_DETALLE_OPERACION.PRC_VALIDAR_SEGURO` | `Packages/PKG_DETALLE_OPERACION.pkb` | 1286-1305 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `Packages/PKG_INTERFACE_TRONADOR.pkb` | 51-186 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_CONSULTA_AMPARO` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 82-95 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_MAXIMA_FECHA` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 51-77 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_TIPO_SNSTRO` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 100-117 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_VALOR_CONCEPTO` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 122-135 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.FUN_VERIFICA_LIQUIDACION` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 140-187 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 1115-1488 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTUALIZA_LIQUIDACION` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 970-1108 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_IND_PAGOS` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 1493-1518 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_INSERTA_CONCPTO_LQDCION` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 764-965 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_LIQIDACION` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 192-362 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO` | `Packages/PKG_LIQUIDACION_ORDEN_PAGO.pkb` | 367-759 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE` | `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` | 128-187 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_NOVEDADES_WEB_JAVA.FUN_RET_MENSAJE_ERROR` | `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` | 43-72 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` | 2792-2984 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_ANEXO_HOGAR` | `Packages/PKG_OPERACION.pkb` | 192-214 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_FACTURADO_AMPARO` | `Packages/PKG_OPERACION.pkb` | 430-451 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_MESES_HOGAR` | `Packages/PKG_OPERACION.pkb` | 881-904 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_REQUIERE_AMPARO` | `Packages/PKG_OPERACION.pkb` | 640-658 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_REQUIERE_BASICO` | `Packages/PKG_OPERACION.pkb` | 607-629 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA` | `Packages/PKG_OPERACION.pkb` | 306-366 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_TIENE_RETIRO` | `Packages/PKG_OPERACION.pkb` | 836-868 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_TRFCION_EXTERNA` | `Packages/PKG_OPERACION.pkb` | 801-826 | local | 2025-03-21T13:13:31-05:00 |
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
| `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | `Packages/PKG_OPERACION.pkb` | 16840-16919 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA` | `Packages/PKG_OPERACION.pkb` | 16810-16825 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_DEV_PRIMAS` | `Packages/PKG_OPERACION.pkb` | 1738-1958 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `Packages/PKG_OPERACION.pkb` | 1961-2113 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL` | `Packages/PKG_OPERACION.pkb` | 16934-16946 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_INGRESOS` | `Packages/PKG_OPERACION.pkb` | 5303-6217 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_INSERTA_NOVEDAD` | `Packages/PKG_OPERACION.pkb` | 9070-10099 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_LIQUIDACION` | `Packages/PKG_OPERACION.pkb` | 1123-1451 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_LIQUIDACION_T` | `Packages/PKG_OPERACION.pkb` | 1466-1724 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_NOVEDADES` | `Packages/PKG_OPERACION.pkb` | 11641-12307 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALIDAR_ANULADO` | `Packages/PKG_OPERACION.pkb` | 5117-5183 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALIDA_MANUAL` | `Packages/PKG_OPERACION.pkb` | 2799-5106 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALORES_PRIMAS` | `Packages/PKG_OPERACION.pkb` | 10114-11491 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.PRC_VALOR_BASE` | `Packages/PKG_OPERACION.pkb` | 12312-12396 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL` | `Packages/PKG_OPERACION.pkb` | 1088-1109 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FCHA_PAGO` | `Packages/PKG_SINIESTROS.pkb` | 749-833 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | `Packages/PKG_SINIESTROS.pkb` | 838-938 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FECHA_PAGO` | `Packages/PKG_SINIESTROS.pkb` | 943-1044 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA` | `Packages/PKG_SINIESTROS.pkb` | 468-495 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | `Packages/PKG_SINIESTROS.pkb` | 33-78 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_TIPO_SINIESTRO` | `Packages/PKG_SINIESTROS.pkb` | 83-130 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_TPO_SNSTRO` | `Packages/PKG_SINIESTROS.pkb` | 715-744 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN` | `Packages/PKG_SINIESTROS.pkb` | 223-250 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO` | `Packages/PKG_SINIESTROS.pkb` | 158-195 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_SINIESTROS.VALIDA_ORDEN_FECHA` | `Packages/PKG_SINIESTROS.pkb` | 313-330 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `Packages/PK_TERCEROS.pkb` | 818-919 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES` | `Packages/PK_TERCEROS.pkb` | 1039-1196 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_NOMBRES` | `Packages/PK_TERCEROS.pkb` | 391-415 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | `Packages/PK_TERCEROS.pkb` | 1200-1335 | local | 2025-03-21T13:13:31-05:00 |
| `PR_CORREGIR_LIQUIDACION` | `Procedimientos/PR_CORREGIR_LIQUIDACION.prc` | 1-177 | local | 2025-03-21T13:13:31-05:00 |
| `RETORNA_TASA_IMP` | `Funciones/RETORNA_TASA_IMP.fnc` | 1-56 | local | 2025-03-21T13:13:31-05:00 |
| `SUSPENSION_PAGOS_RETIRO` | `Procedimientos/SUSPENSION_PAGOS_RETIRO.prc` | 1-86 | local | 2026-09-01T17:33:01-05:00 |
| `TASAS` | `Procedimientos/TASAS.prc` | 1-72 | local | 2025-03-21T13:13:31-05:00 |
| `TRAER_FECHA_RETIRO` | `Procedimientos/TRAER_FECHA_RETIRO.prc` | 1-43 | local | 2025-03-21T13:13:31-05:00 |
| `VERIFICAR_FACTURA_N` | `Procedimientos/VERIFICAR_FACTURA_N.prc` | 1-66 | local | 2025-03-21T13:13:31-05:00 |
| `ACTUALIZA_PGO` | `Triggers/ACTUALIZA_PGO.trg` | 12-63 | local | 2025-03-21T13:13:31-05:00 |
| `ADT_TASAS` | `Triggers/ADT_TASAS.trg` | 13-27 | local | 2025-03-21T13:13:31-05:00 |
| `ANULA_SINIESTRO` | `Triggers/ANULA_SINIESTRO.trg` | 11-28 | local | 2025-03-21T13:13:31-05:00 |
| `AUD_BRRDO` | `Triggers/AUD_BRRDO.trg` | 11-19 | local | 2025-03-21T13:13:31-05:00 |
| `AUT_ESTDOS` | `Triggers/AUT_ESTDOS.trg` | 15-42 | local | 2025-03-21T13:13:31-05:00 |
| `B_VLRES_DDAS` | `Triggers/B_VLRES_DDAS.trg` | 11-26 | local | 2025-03-21T13:13:31-05:00 |
| `CO532_TR_SINCRONIZA_SINIESTRO` | `Triggers/CO532_TR_SINCRONIZA_SINIESTRO.trg` | 26-95 | local | 2025-03-21T13:13:31-05:00 |
| `RVI_UK` | `Triggers/RVI_UK.trg` | 11-30 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_ACTUALIZA_ESTADO` | `Triggers/TRG_ACTUALIZA_ESTADO.trg` | 18-356 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `Triggers/TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.trg` | 4-91 | local | 2026-03-12T08:50:56-05:00 |
| `TRG_AUD_LIMITES` | `Triggers/TRG_AUD_LIMITES.trg` | 16-53 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AUMENTO_HOGAR` | `Triggers/TRG_AUMENTO_HOGAR.trg` | 18-119 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AUMNTO_HOGAR` | `Triggers/TRG_AUMNTO_HOGAR.trg` | 11-45 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AVSOS_SNSTROS_CRM` | `Triggers/TRG_AVSOS_SNSTROS_CRM.trg` | 15-71 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA` | `Triggers/TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.trg` | 13-34 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_CNTRTOS_DEUDAS` | `Triggers/TRG_CNTRTOS_DEUDAS.trg` | 15-159 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_CSNES_PLZAS_CRM` | `Triggers/TRG_CSNES_PLZAS_CRM.trg` | 15-78 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DATOS_CONTRATO` | `Triggers/TRG_DATOS_CONTRATO.trg` | 15-65 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DDAS_ARRNDTRIOS_CRM` | `Triggers/TRG_DDAS_ARRNDTRIOS_CRM.trg` | 16-40 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DDAS_PLZAS_CRM` | `Triggers/TRG_DDAS_PLZAS_CRM.trg` | 15-79 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DESTINO_TIPO` | `Triggers/TRG_DESTINO_TIPO.trg` | 12-41 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DETALLE_CASOS` | `Triggers/TRG_DETALLE_CASOS.trg` | 13-44 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DEUDA_VASGRDO` | `Triggers/TRG_DEUDA_VASGRDO.trg` | 14-120 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DEUDOR_DEUDAS` | `Triggers/TRG_DEUDOR_DEUDAS.trg` | 17-137 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DIRECCIONES` | `Triggers/TRG_DIRECCIONES.trg` | 14-37 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DOBLE_CRTFCDO` | `Triggers/TRG_DOBLE_CRTFCDO.trg` | 11-17 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DOBLE_CRTFCDO_AFT` | `Triggers/TRG_DOBLE_CRTFCDO_AFT.trg` | 12-24 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DRCCNES_SNSTROS_RN` | `Triggers/TRG_DRCCNES_SNSTROS_RN.trg` | 14-39 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `Triggers/TRG_DTLLE_DCMNTOS_SNSTRO_CRM.trg` | 15-71 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | `Triggers/TRG_DT_CSOS_CBRAR_SNSTROS_RN.trg` | 15-35 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_HSTRCO_DTLLE_DCMNTOS` | `Triggers/TRG_HSTRCO_DTLLE_DCMNTOS.trg` | 13-35 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_HSTRCO_LIMITES` | `Triggers/TRG_HSTRCO_LIMITES.trg` | 15-47 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_HSTRCO_SSPNSNES` | `Triggers/TRG_HSTRCO_SSPNSNES.trg` | 12-35 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_INDUCCIONES_DDAS` | `Triggers/TRG_INDUCCIONES_DDAS.trg` | 15-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LMTES_IND_RSGOS_CRM` | `Triggers/TRG_LMTES_IND_RSGOS_CRM.trg` | 15-81 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_CRM` | `Triggers/TRG_LQDCNES_CRM.trg` | 15-91 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_DTLLE_CRM` | `Triggers/TRG_LQDCNES_DTLLE_CRM.trg` | 14-77 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_LQDCNES_DTLLE_SNSTROS_RN` | `Triggers/TRG_LQDCNES_DTLLE_SNSTROS_RN.trg` | 16-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NOV_CREAREGINOVEDAD` | `Triggers/TRG_NOV_CREAREGINOVEDAD.trg` | 12-36 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NOV_CREAREGNOVEDAD` | `Triggers/TRG_NOV_CREAREGNOVEDAD.trg` | 12-36 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_NVDES_MVNTOS_RESERVA` | `Triggers/TRG_NVDES_MVNTOS_RESERVA.trg` | 12-41 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_ANTCPDO` | `Triggers/TRG_PLZAS_ANTCPDO.trg` | 12-48 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_CRM` | `Triggers/TRG_PLZAS_CRM.trg` | 15-75 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PLZAS_FAC` | `Triggers/TRG_PLZAS_FAC.trg` | 13-147 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_AMP_AUX_POL_IND.trg` | 16-239 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_AVLR_AUX_POL_IND.trg` | 16-150 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `Triggers/TRG_RGOS_RBOS_NITS_AUX_POL_IND.trg` | 16-178 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_NVDAD_AUX_POL_IND.trg` | 17-259 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_NVLOR_AUX_POL_IND.trg` | 16-141 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | `Triggers/TRG_RGOS_RBO_VLOR_AUX_POL_IND.trg` | 16-136 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RGOS_RCBOS_AUX_POL_IND` | `Triggers/TRG_RGOS_RCBOS_AUX_POL_IND.trg` | 16-253 | local | 2026-07-17T12:07:18-05:00 |
| `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | `Triggers/TRG_RSGOS_VGNTES_CNTRTOS_CRM.trg` | 15-78 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RVA_ASIS` | `Triggers/TRG_RVA_ASIS.trg` | 13-38 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RVC_FECHA` | `Triggers/TRG_RVC_FECHA.trg` | 12-21 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_SECUENCIA_INCONSISTENCIAS` | `Triggers/TRG_SECUENCIA_INCONSISTENCIAS.trg` | 14-27 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_SSPNSNES_SNSTROS_CRM` | `Triggers/TRG_SSPNSNES_SNSTROS_CRM.trg` | 15-77 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALDA_VLD` | `Triggers/TRG_VALDA_VLD.trg` | 13-39 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALIDA_DDPLZAS` | `Triggers/TRG_VALIDA_DDPLZAS.trg` | 11-19 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALIDA_ERROR_DEUDA` | `Triggers/TRG_VALIDA_ERROR_DEUDA.trg` | 11-23 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VALIDA_FECHA` | `Triggers/TRG_VALIDA_FECHA.trg` | 13-72 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_DDAS_CRM` | `Triggers/TRG_VLRES_DDAS_CRM.trg` | 15-94 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_VLRES_LQDCION_CRM` | `Triggers/TRG_VLRES_LQDCION_CRM.trg` | 14-86 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_ACT_DDAS` | `Triggers/TRI_ACT_DDAS.trg` | 17-255 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_ACT_LIQUI` | `Triggers/TRI_ACT_LIQUI.trg` | 14-114 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_DDCNES_ATMTCAS` | `Triggers/TRI_DDCNES_ATMTCAS.trg` | 13-50 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_FCHA_NVDAD` | `Triggers/TRI_FCHA_NVDAD.trg` | 11-35 | local | 2025-03-21T13:13:31-05:00 |
| `TR_ACT_CER` | `Triggers/TR_ACT_CER.trg` | 13-37 | local | 2025-03-21T13:13:31-05:00 |
| `TR_AUD_ACTLZCION` | `Triggers/TR_AUD_ACTLZCION.trg` | 19-125 | local | 2025-03-21T13:13:31-05:00 |
| `TR_BRRDO_DDAS_PLZAS` | `Triggers/TR_BRRDO_DDAS_PLZAS.trg` | 12-28 | local | 2025-03-21T13:13:31-05:00 |
| `TR_CNV_ASEGURADOS` | `Triggers/TR_CNV_ASEGURADOS.trg` | 17-253 | local | 2025-03-21T13:13:31-05:00 |
| `TR_CNV_INTEGRAL` | `Triggers/TR_CNV_INTEGRAL.trg` | 15-55 | local | 2025-03-21T13:13:31-05:00 |
| `TR_ESTDO_CMPRMSO` | `Triggers/TR_ESTDO_CMPRMSO.trg` | 15-110 | local | 2025-03-21T13:13:31-05:00 |
| `TR_EST_DDA_POL` | `Triggers/TR_EST_DDA_POL.trg` | 12-29 | local | 2025-03-21T13:13:31-05:00 |
| `TR_LIMITE_DEUDAS` | `Triggers/TR_LIMITE_DEUDAS.trg` | 15-30 | local | 2025-03-21T13:13:31-05:00 |
| `TR_LQD_FCHA` | `Triggers/TR_LQD_FCHA.trg` | 14-63 | local | 2025-03-21T13:13:31-05:00 |
| `TR_MRCAS_CMPRMSO` | `Triggers/TR_MRCAS_CMPRMSO.trg` | 12-49 | local | 2025-03-21T13:13:31-05:00 |
| `TR_REIN_DEUDAS_CLIENTES` | `Triggers/TR_REIN_DEUDAS_CLIENTES.trg` | 17-72 | local | 2025-03-21T13:13:31-05:00 |
| `TR_VLOR_RVA` | `Triggers/TR_VLOR_RVA.trg` | 14-51 | local | 2025-03-21T13:13:31-05:00 |
| `TR_VLOR_RVL` | `Triggers/TR_VLOR_RVL.trg` | 17-80 | local | 2025-03-21T13:13:31-05:00 |

## 8. Resumen funcional de los objetos (agente `factory-objects`)

Redactado por un agente a partir del código y validado contra los hechos (tablas y líneas reales). Cada objeto enlaza a su ficha en [DETALLE_OBJETOS_BD.md](DETALLE_OBJETOS_BD.md), con el efecto en la forma, los hechos del análisis y sus reglas implícitas.

| Objeto | Tipo | Tabla o paquete | Qué hace | Reglas implícitas |
|---|---|---|---|---|
| [`ACTUALIZA_PGO`](DETALLE_OBJETOS_BD.md#actualiza-pgo) | trigger | SLCTDES_ESTDIOS | Audita cada cambio de un estudio de solicitud y recalcula si tiene deuda | 7 |
| [`ADT_TASAS`](DETALLE_OBJETOS_BD.md#adt-tasas) | trigger | RSGOS_VGNTES_AMPRO | Audita el valor anterior de un amparo cuando cambia su tasa | 2 |
| [`ANULA_SINIESTRO`](DETALLE_OBJETOS_BD.md#anula-siniestro) | trigger | AVSOS_SNSTROS | Valida las condiciones para anular un siniestro y bloquea su reactivación | 2 |
| [`AUD_BRRDO`](DETALLE_OBJETOS_BD.md#aud-brrdo) | trigger | LQDCNES_DTLLE | Bloquea el borrado del detalle de una liquidación que ya está terminada | 1 |
| [`AUT_ESTDOS`](DETALLE_OBJETOS_BD.md#aut-estdos) | trigger | AVSOS_SNSTROS | Audita los cambios de estado del siniestro y clasifica el caso al crearlo | 3 |
| [`B_VLRES_DDAS`](DETALLE_OBJETOS_BD.md#b-vlres-ddas) | trigger | VLRES_DDAS | Guarda una copia de los valores de la deuda antes de modificarlos o borrarlos | 1 |
| [`CO532_TR_SINCRONIZA_SINIESTRO`](DETALLE_OBJETOS_BD.md#co532-tr-sincroniza-siniestro) | trigger | AVSOS_SNSTROS | Sincroniza con integración SAI el siniestro cuando cambian sus fechas, valores o estados | 3 |
| [`RVI_UK`](DETALLE_OBJETOS_BD.md#rvi-uk) | trigger | RSGOS_VGNTES | Intenta validar el riesgo asegurado duplicado, pero la validación está desactivada | 0 |
| [`TRG_ACTUALIZA_ESTADO`](DETALLE_OBJETOS_BD.md#trg-actualiza-estado) | trigger | AVSOS_SNSTROS | Propaga los cambios del siniestro a las deudas y marca los casos por cobrar | 8 |
| [`TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI`](DETALLE_OBJETOS_BD.md#trg-aew-sinc-nvdad-slctdes-estdios-sai) | trigger | SLCTDES_ESTDIOS | Registra una novedad pendiente de sincronización cuando cambia una solicitud de estudio | 5 |
| [`TRG_AUD_LIMITES`](DETALLE_OBJETOS_BD.md#trg-aud-limites) | trigger | LMTES_IND_RSGOS | Audita los cambios y borrados del límite de indemnización de un riesgo | 3 |
| [`TRG_AUMENTO_HOGAR`](DETALLE_OBJETOS_BD.md#trg-aumento-hogar) | trigger | RSGOS_VGNTES_AVLOR | Ejecuta el aumento de hogar cuando cambia el valor asegurado de un amparo vigente | 6 |
| [`TRG_AUMNTO_HOGAR`](DETALLE_OBJETOS_BD.md#trg-aumnto-hogar) | trigger | RSGOS_VGNTES_AVLOR | Conserva los valores anteriores y nuevos del riesgo para procesar el aumento de hogar | 0 |
| [`TRG_AVSOS_SNSTROS_CRM`](DETALLE_OBJETOS_BD.md#trg-avsos-snstros-crm) | trigger | AVSOS_SNSTROS | Registra los cambios de un aviso de siniestro para migrarlos al CRM | 4 |
| [`TRG_BIU_RSGOS_VGNTES_AVLOR_RVA`](DETALLE_OBJETOS_BD.md#trg-biu-rsgos-vgntes-avlor-rva) | trigger | RSGOS_VGNTES_AVLOR | Impide valores negativos en el riesgo cuando el registro de novedades está activo | 1 |
| [`TRG_CNTRTOS_DEUDAS`](DETALLE_OBJETOS_BD.md#trg-cntrtos-deudas) | trigger | RSGOS_VGNTES_CNTRTOS | Copia a la deuda del cliente los datos del contrato que cambiaron | 9 |
| [`TRG_CSNES_PLZAS_CRM`](DETALLE_OBJETOS_BD.md#trg-csnes-plzas-crm) | trigger | CSNES_PLZAS | Registra los cambios de las cesiones de póliza para migrarlos al CRM | 7 |
| [`TRG_DATOS_CONTRATO`](DETALLE_OBJETOS_BD.md#trg-datos-contrato) | trigger | DATOS_CONTRATOS | Guarda el histórico de los datos de un contrato al modificarlo o borrarlo | 4 |
| [`TRG_DDAS_ARRNDTRIOS_CRM`](DETALLE_OBJETOS_BD.md#trg-ddas-arrndtrios-crm) | trigger | DDAS_ARRNDTRIOS | Registra para el CRM los cambios de identificación o tipo de un arrendatario | 5 |
| [`TRG_DDAS_PLZAS_CRM`](DETALLE_OBJETOS_BD.md#trg-ddas-plzas-crm) | trigger | DDAS_PLZAS | Registra los cambios de los datos de una póliza para migrarlos al CRM | 6 |
| [`TRG_DESTINO_TIPO`](DETALLE_OBJETOS_BD.md#trg-destino-tipo) | trigger | SLCTDES_ESTDIOS | Audita el cambio de destino o de tipo del inmueble en una solicitud | 2 |
| [`TRG_DETALLE_CASOS`](DETALLE_OBJETOS_BD.md#trg-detalle-casos) | trigger | DETALLE_CASOS_COBRAR | Guarda el histórico de un caso por cobrar antes de modificarlo o borrarlo | 2 |
| [`TRG_DEUDA_VASGRDO`](DETALLE_OBJETOS_BD.md#trg-deuda-vasgrdo) | trigger | RSGOS_VGNTES_AVLOR | Sincroniza el valor asegurado de las deudas cuando cambia o se elimina el del riesgo | 7 |
| [`TRG_DEUDOR_DEUDAS`](DETALLE_OBJETOS_BD.md#trg-deudor-deudas) | trigger | DDAS_ARRNDTRIOS | Propaga el cambio de identificación del arrendatario a las deudas y deudores | 6 |
| [`TRG_DIRECCIONES`](DETALLE_OBJETOS_BD.md#trg-direcciones) | trigger | DIRECCIONES | Guarda el histórico de una dirección antes de modificarla o borrarla | 3 |
| [`TRG_DOBLE_CRTFCDO`](DETALLE_OBJETOS_BD.md#trg-doble-crtfcdo) | trigger | CRTFCDOS | Consulta si ya existe un certificado con la misma fecha de producción antes de crearlo | 1 |
| [`TRG_DOBLE_CRTFCDO_AFT`](DETALLE_OBJETOS_BD.md#trg-doble-crtfcdo-aft) | trigger | CRTFCDOS | Rechaza un certificado nuevo si ya existe otro con la misma fecha de producción | 1 |
| [`TRG_DRCCNES_SNSTROS_RN`](DETALLE_OBJETOS_BD.md#trg-drccnes-snstros-rn) | trigger | DIRECCIONES | Notifica al CRM los avisos de siniestro afectados por un cambio de dirección de riesgo | 4 |
| [`TRG_DTLLE_DCMNTOS_SNSTRO_CRM`](DETALLE_OBJETOS_BD.md#trg-dtlle-dcmntos-snstro-crm) | trigger | DTLLE_DCMNTOS_SNSTRO | Registra los cambios de documentos de siniestro para migrarlos al CRM | 7 |
| [`TRG_DT_CSOS_CBRAR_SNSTROS_RN`](DETALLE_OBJETOS_BD.md#trg-dt-csos-cbrar-snstros-rn) | trigger | DETALLE_CASOS_COBRAR | Notifica al CRM el cambio de cobrador o fecha de asignación de un caso por cobrar | 2 |
| [`TRG_HSTRCO_DTLLE_DCMNTOS`](DETALLE_OBJETOS_BD.md#trg-hstrco-dtlle-dcmntos) | trigger | DTLLE_DCMNTOS_SNSTRO | Guarda el histórico del detalle de documentos de siniestro al modificarlo o borrarlo | 2 |
| [`TRG_HSTRCO_LIMITES`](DETALLE_OBJETOS_BD.md#trg-hstrco-limites) | trigger | LMTES_IND_RSGOS | Guarda el histórico del límite de indemnización antes de modificarlo o borrarlo | 3 |
| [`TRG_HSTRCO_SSPNSNES`](DETALLE_OBJETOS_BD.md#trg-hstrco-sspnsnes) | trigger | SSPNSNES_SNSTROS | Guarda el histórico de una suspensión de siniestro al modificarla o borrarla | 2 |
| [`TRG_INDUCCIONES_DDAS`](DETALLE_OBJETOS_BD.md#trg-inducciones-ddas) | trigger | DDAS_ARRNDTRIOS | Registra una novedad de datacrédito por inducción al guardar datos del arrendatario | 5 |
| [`TRG_LMTES_IND_RSGOS_CRM`](DETALLE_OBJETOS_BD.md#trg-lmtes-ind-rsgos-crm) | trigger | LMTES_IND_RSGOS | Registra los cambios de límites de indemnización para sincronizarlos con el CRM | 5 |
| [`TRG_LQDCNES_CRM`](DETALLE_OBJETOS_BD.md#trg-lqdcnes-crm) | trigger | LQDCNES | Registra los cambios de una liquidación para sincronizarla con el CRM | 6 |
| [`TRG_LQDCNES_DTLLE_CRM`](DETALLE_OBJETOS_BD.md#trg-lqdcnes-dtlle-crm) | trigger | LQDCNES_DTLLE | Registra los cambios del detalle de una liquidación para enviarlos al CRM | 5 |
| [`TRG_LQDCNES_DTLLE_SNSTROS_RN`](DETALLE_OBJETOS_BD.md#trg-lqdcnes-dtlle-snstros-rn) | trigger | LQDCNES_DTLLE | Notifica al CRM el siniestro cuando una liquidación terminada tiene valores de cuenta | 3 |
| [`TRG_NOV_CREAREGINOVEDAD`](DETALLE_OBJETOS_BD.md#trg-nov-creareginovedad) | trigger | RSGOS_RCBOS_NVDAD | Informa al módulo jurídico el registro o la eliminación de una novedad de retiro | 2 |
| [`TRG_NOV_CREAREGNOVEDAD`](DETALLE_OBJETOS_BD.md#trg-nov-crearegnovedad) | trigger | RSGOS_VGNTES_NVDDES | Informa a la interfaz jurídica la creación o eliminación de una cesión de contrato | 2 |
| [`TRG_NVDES_MVNTOS_RESERVA`](DETALLE_OBJETOS_BD.md#trg-nvdes-mvntos-reserva) | trigger | AVSOS_SNSTROS | Controla las novedades de reserva cuando cambia el estado del siniestro o del pago | 1 |
| [`TRG_PLZAS_ANTCPDO`](DETALLE_OBJETOS_BD.md#trg-plzas-antcpdo) | trigger | PLZAS | Valida que el pago anticipado de la póliza corresponda a su forma de giro | 4 |
| [`TRG_PLZAS_CRM`](DETALLE_OBJETOS_BD.md#trg-plzas-crm) | trigger | PLZAS | Registra los cambios de una póliza para migrarlos al CRM | 7 |
| [`TRG_PLZAS_FAC`](DETALLE_OBJETOS_BD.md#trg-plzas-fac) | trigger | PLZAS | Audita los cambios de una póliza y guarda su histórico de valores anteriores | 3 |
| [`TRG_RGOS_RBOS_AMP_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbos-amp-aux-pol-ind) | trigger | RSGOS_RCBOS_AMPRO | Registra en el auxiliar los movimientos de amparos de pólizas de tipo individual | 8 |
| [`TRG_RGOS_RBOS_AVLR_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbos-avlr-aux-pol-ind) | trigger | RSGOS_RCBOS_AVLOR | Copia al auxiliar los valores por amparo de pólizas individuales, salvo movimiento 5 | 6 |
| [`TRG_RGOS_RBOS_NITS_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbos-nits-aux-pol-ind) | trigger | RSGOS_RCBOS_NITS | Copia al auxiliar los NITs por riesgo de pólizas individuales, salvo movimiento 5 | 6 |
| [`TRG_RGOS_RBO_NVDAD_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbo-nvdad-aux-pol-ind) | trigger | RSGOS_RCBOS_NVDAD | Replica en el auxiliar las novedades de riesgo de pólizas de tipo individual | 9 |
| [`TRG_RGOS_RBO_NVLOR_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbo-nvlor-aux-pol-ind) | trigger | RSGOS_RCBOS_NVLOR | Copia al auxiliar las novedades de valor de riesgo de pólizas individuales | 5 |
| [`TRG_RGOS_RBO_VLOR_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rbo-vlor-aux-pol-ind) | trigger | RSGOS_RCBO_VLOR | Copia al auxiliar el valor del riesgo al crearlo en pólizas individuales | 5 |
| [`TRG_RGOS_RCBOS_AUX_POL_IND`](DETALLE_OBJETOS_BD.md#trg-rgos-rcbos-aux-pol-ind) | trigger | RSGOS_RCBOS | Replica en el auxiliar los riesgos de pólizas individuales según el movimiento | 8 |
| [`TRG_RSGOS_VGNTES_CNTRTOS_CRM`](DETALLE_OBJETOS_BD.md#trg-rsgos-vgntes-cntrtos-crm) | trigger | RSGOS_VGNTES_CNTRTOS | Prepara la migración al CRM de los cambios en contratos vigentes | 4 |
| [`TRG_RVA_ASIS`](DETALLE_OBJETOS_BD.md#trg-rva-asis) | trigger | RSGOS_VGNTES_AMPRO | Toma de la tarifa el valor fijo base del amparo al insertarlo | 2 |
| [`TRG_RVC_FECHA`](DETALLE_OBJETOS_BD.md#trg-rvc-fecha) | trigger | RSGOS_VGNTES_CNTRTOS | Valida que las fechas de inicio del contrato y de la cuota no sean futuras | 1 |
| [`TRG_SECUENCIA_INCONSISTENCIAS`](DETALLE_OBJETOS_BD.md#trg-secuencia-inconsistencias) | trigger | INCONSISTENCIAS_DEUDAS | Asigna secuencia, usuario y fecha de creación a las inconsistencias de deudas | 2 |
| [`TRG_SSPNSNES_SNSTROS_CRM`](DETALLE_OBJETOS_BD.md#trg-sspnsnes-snstros-crm) | trigger | SSPNSNES_SNSTROS | Prepara la migración al CRM de las suspensiones de siniestros | 4 |
| [`TRG_VALDA_VLD`](DETALLE_OBJETOS_BD.md#trg-valda-vld) | trigger | AVSOS_SNSTROS | Copia los conceptos del siniestro a las deudas cuando su estado pasa a 04 | 3 |
| [`TRG_VALIDA_DDPLZAS`](DETALLE_OBJETOS_BD.md#trg-valida-ddplzas) | trigger | DDAS_PLZAS | Valida que la fecha de ingreso de la deuda de póliza sea la del día | 1 |
| [`TRG_VALIDA_ERROR_DEUDA`](DETALLE_OBJETOS_BD.md#trg-valida-error-deuda) | trigger | INCONSISTENCIAS_DEUDAS | Envía correo de alerta cuando una inconsistencia de deuda indica objeto inexistente | 1 |
| [`TRG_VALIDA_FECHA`](DETALLE_OBJETOS_BD.md#trg-valida-fecha) | trigger | LQDCNES_DTLLE | Valida que la fecha hasta del detalle de liquidación no pase del periodo vigente | 4 |
| [`TRG_VLRES_DDAS_CRM`](DETALLE_OBJETOS_BD.md#trg-vlres-ddas-crm) | trigger | VLRES_DDAS | Prepara la migración al CRM de los valores de deudas | 4 |
| [`TRG_VLRES_LQDCION_CRM`](DETALLE_OBJETOS_BD.md#trg-vlres-lqdcion-crm) | trigger | VLRES_LQDCION | Prepara la migración al CRM de los valores de liquidación | 3 |
| [`TRI_ACT_DDAS`](DETALLE_OBJETOS_BD.md#tri-act-ddas) | trigger | VLRES_LQDCION | Actualiza las deudas de póliza cuando cambian valores negativos de liquidación | 9 |
| [`TRI_ACT_LIQUI`](DETALLE_OBJETOS_BD.md#tri-act-liqui) | trigger | VLRES_LQDCION | Rechaza conceptos de liquidación no válidos y guarda respaldo de cada cambio | 4 |
| [`TRI_DDCNES_ATMTCAS`](DETALLE_OBJETOS_BD.md#tri-ddcnes-atmtcas) | trigger | VLRES_LQDCION | Audita la anulación de deducciones que suspenden una liquidación | 5 |
| [`TRI_FCHA_NVDAD`](DETALLE_OBJETOS_BD.md#tri-fcha-nvdad) | trigger | RSGOS_VGNTES_NVDDES | Valida que el año de la fecha de novedad no supere el permitido | 2 |
| [`TR_ACT_CER`](DETALLE_OBJETOS_BD.md#tr-act-cer) | trigger | CRTFCDOS | Impide cambiar prima neta e IVA de certificados cerrados de pólizas tipo C | 2 |
| [`TR_AUD_ACTLZCION`](DETALLE_OBJETOS_BD.md#tr-aud-actlzcion) | trigger | LQDCNES_DTLLE | Audita cambios del detalle de liquidación y avisa por correo las suspensiones | 5 |
| [`TR_BRRDO_DDAS_PLZAS`](DETALLE_OBJETOS_BD.md#tr-brrdo-ddas-plzas) | trigger | DDAS_PLZAS | Guarda la imagen anterior de la deuda de póliza al actualizarla o borrarla | 2 |
| [`TR_CNV_ASEGURADOS`](DETALLE_OBJETOS_BD.md#tr-cnv-asegurados) | trigger | RSGOS_VGNTES_AMPRO | Recalcula tasa y primas del amparo con convenio particular vigente y registra asegurado | 11 |
| [`TR_CNV_INTEGRAL`](DETALLE_OBJETOS_BD.md#tr-cnv-integral) | trigger | RSGOS_VGNTES_NVDDES | Pone en cero la diferencia de la novedad del amparo 08 con convenio integral | 2 |
| [`TR_ESTDO_CMPRMSO`](DETALLE_OBJETOS_BD.md#tr-estdo-cmprmso) | trigger | CMPRMSOS_RNTGROS | Marca el compromiso de rentas como terminado y audita sus cambios de fecha o concepto | 5 |
| [`TR_EST_DDA_POL`](DETALLE_OBJETOS_BD.md#tr-est-dda-pol) | trigger | DDAS_PLZAS | Marca como pagada o pendiente la deuda de póliza según lo abonado | 2 |
| [`TR_LIMITE_DEUDAS`](DETALLE_OBJETOS_BD.md#tr-limite-deudas) | trigger | LMTES_IND_RSGOS | Traslada la cantidad de pagos del límite de riesgo a la deuda del cliente | 2 |
| [`TR_LQD_FCHA`](DETALLE_OBJETOS_BD.md#tr-lqd-fcha) | trigger | LQDCNES | Valida la vigencia de la fecha de pago de la liquidación y guarda respaldo | 5 |
| [`TR_MRCAS_CMPRMSO`](DETALLE_OBJETOS_BD.md#tr-mrcas-cmprmso) | trigger | DDAS_PLZAS | Marca el compromiso de rentas según el ingreso y el pago de la deuda de póliza | 3 |
| [`TR_REIN_DEUDAS_CLIENTES`](DETALLE_OBJETOS_BD.md#tr-rein-deudas-clientes) | trigger | DDAS_PLZAS | Ajusta los abonos por siniestro de la deuda del cliente al crear o borrar deudas | 5 |
| [`TR_VLOR_RVA`](DETALLE_OBJETOS_BD.md#tr-vlor-rva) | trigger | RSGOS_VGNTES_AVLOR | Compara el valor del concepto con el registrado y rechaza el concepto 01 en cero | 3 |
| [`TR_VLOR_RVL`](DETALLE_OBJETOS_BD.md#tr-vlor-rvl) | trigger | RSGOS_VGNTES_AVLOR | Verifica que el valor asegurado del amparo iguale la suma de sus conceptos | 4 |
| [`ACTUALIZAR_TASA`](DETALLE_OBJETOS_BD.md#actualizar-tasa) | rutina | - | Cambia la tasa de un amparo y propaga la prima recalculada a certificados y pólizas | 16 |
| [`BORRAR_LIQUIDACION_NEG`](DETALLE_OBJETOS_BD.md#borrar-liquidacion-neg) | rutina | - | Borra las liquidaciones negativas de una solicitud para una fecha de mora | 5 |
| [`BUSCAR_CERTIFICADO`](DETALLE_OBJETOS_BD.md#buscar-certificado) | rutina | - | Consulta el número de certificado de una póliza para el periodo actual | 2 |
| [`BUSCAR_PERIODO`](DETALLE_OBJETOS_BD.md#buscar-periodo) | rutina | - | Consulta el periodo actual de trabajo definido en los parámetros | 2 |
| [`CERTIFICADOS`](DETALLE_OBJETOS_BD.md#certificados) | rutina | - | Crea el certificado de una póliza que aún no lo tiene y actualiza el consecutivo de extractos | 8 |
| [`CLIENTE_RESTRINGIDO`](DETALLE_OBJETOS_BD.md#cliente-restringido) | rutina | - | Indica si un tercero es cliente restringido a partir de su documento | 3 |
| [`ENVIAR_CORREO`](DETALLE_OBJETOS_BD.md#enviar-correo) | rutina | - | Envía un correo HTML a uno o varios destinatarios por SMTP | 3 |
| [`FECHA_INGRESO_SEG`](DETALLE_OBJETOS_BD.md#fecha-ingreso-seg) | rutina | - | Calcula la fecha de ingreso de un riesgo desde sus novedades de ingreso | 3 |
| [`FECHA_RETIRO_SEG`](DETALLE_OBJETOS_BD.md#fecha-retiro-seg) | rutina | - | Calcula la fecha de retiro de un riesgo que ya no está vigente | 3 |
| [`FUN_CIUDADES_AUTORIZADAS`](DETALLE_OBJETOS_BD.md#fun-ciudades-autorizadas) | rutina | - | Indica si una ciudad está autorizada para una sucursal | 3 |
| [`FU_RESTA_MES30`](DETALLE_OBJETOS_BD.md#fu-resta-mes30) | rutina | - | Calcula los días entre dos fechas con meses comerciales de 30 días | 8 |
| [`INMUEBLE`](DETALLE_OBJETOS_BD.md#inmueble) | rutina | - | Aplica una novedad de inmueble y actualiza la dirección de residencia de la solicitud | 7 |
| [`INSERTAR_AUDITORIA`](DETALLE_OBJETOS_BD.md#insertar-auditoria) | rutina | - | Registra en la auditoría un cambio con su valor anterior, nuevo y razón | 1 |
| [`INSERTAR_CERTIFICADO`](DETALLE_OBJETOS_BD.md#insertar-certificado) | rutina | - | Genera el certificado de una póliza con su número y consecutivo de extractos | 7 |
| [`INSERTAR_REGISTRO`](DETALLE_OBJETOS_BD.md#insertar-registro) | rutina | - | Registra la póliza nueva y la anterior de una solicitud con fecha de mora | 2 |
| [`INSERTA_CONCEPTO_LIQUIDACION`](DETALLE_OBJETOS_BD.md#inserta-concepto-liquidacion) | rutina | - | Registra un concepto de valor en la liquidación de una solicitud y periodo | 6 |
| [`INSERTA_RECHAZO`](DETALLE_OBJETOS_BD.md#inserta-rechazo) | rutina | - | Registra una novedad rechazada con su código de rechazo y contenido | 3 |
| [`NOVEDAD_JURIDICO_AMPARO`](DETALLE_OBJETOS_BD.md#novedad-juridico-amparo) | rutina | - | Indica si un amparo de una solicitud tiene novedad por proceso jurídico | 3 |
| [`PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO`](DETALLE_OBJETOS_BD.md#pkg-detalle-operacion-crear-datos-contrato) | rutina | PKG_DETALLE_OPERACION | Crea o actualiza los datos del contrato de una solicitud según el concepto | 6 |
| [`PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO`](DETALLE_OBJETOS_BD.md#pkg-detalle-operacion-prc-reingreso-seguro) | rutina | PKG_DETALLE_OPERACION | Reingresa al seguro una solicitud retirada y levanta la suspensión de pagos | 11 |
| [`PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA`](DETALLE_OBJETOS_BD.md#pkg-interface-tronador-prc-valor-prima) | rutina | PKG_INTERFACE_TRONADOR | Calcula la prima y el valor asegurado de un amparo tarifado en Tronador | 7 |
| [`PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP`](DETALLE_OBJETOS_BD.md#pkg-novedades-web-java-prc-rlzar-amnto-cp) | rutina | PKG_NOVEDADES_WEB_JAVA | Duplica el valor asegurado de la cláusula penal cuando aumenta el canon | 7 |
| [`PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-calc-vlor-asgdo-clsla-penl) | rutina | PKG_OPERACION | Calcula el valor asegurado de la cláusula penal como el doble del canon | 5 |
| [`PKG_OPERACION.PRC_DEV_PRIMAS`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-dev-primas) | rutina | PKG_OPERACION | Registra la devolución de primas de un amparo y la descuenta del certificado | 8 |
| [`PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-dev-primas-poliza) | rutina | PKG_OPERACION | Registra la devolución de primas de un amparo a nivel de póliza | 6 |
| [`PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-guarda-iva-clsla-penl) | rutina | PKG_OPERACION | Guarda el parámetro de IVA de la cláusula penal de una solicitud | 2 |
| [`PKG_OPERACION.PRC_NOVEDADES`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-novedades) | rutina | PKG_OPERACION | Registra una novedad de un amparo tras validar y liquidar sus primas | 12 |
| [`PKG_OPERACION.PRC_VALIDA_MANUAL`](DETALLE_OBJETOS_BD.md#pkg-operacion-prc-valida-manual) | rutina | PKG_OPERACION | Valida una novedad manual o web y crea el certificado del periodo si falta | 31 |
| [`PKG_SINIESTROS.FUN_FCHA_PAGO`](DETALLE_OBJETOS_BD.md#pkg-siniestros-fun-fcha-pago) | rutina | PKG_SINIESTROS | Calcula la próxima fecha de pago vigente de una póliza y su periodo | 7 |
| [`PKG_SINIESTROS.FUN_FECHA_PAGO`](DETALLE_OBJETOS_BD.md#pkg-siniestros-fun-fecha-pago) | rutina | PKG_SINIESTROS | Calcula la próxima fecha de pago de un siniestro según giro y fecha de mora | 8 |
| [`PKG_SINIESTROS.FUN_FECHA_PAGO`](DETALLE_OBJETOS_BD.md#pkg-siniestros-fun-fecha-pago) | rutina | PKG_SINIESTROS | Calcula la próxima fecha de pago de un siniestro según giro y fecha de mora | 8 |
| [`PK_TERCEROS.CLIENTE_RESTRINGIDO`](DETALLE_OBJETOS_BD.md#pk-terceros-cliente-restringido) | rutina | PK_TERCEROS | Consulta el estado de restricción de un tercero y audita los bloqueos | 9 |
| [`PK_TERCEROS.F_NOMBRES`](DETALLE_OBJETOS_BD.md#pk-terceros-f-nombres) | rutina | PK_TERCEROS | Devuelve el nombre completo de un tercero según su tipo de persona | 4 |
| [`PK_TERCEROS.PRC_VALIDAR_DIRECCION`](DETALLE_OBJETOS_BD.md#pk-terceros-prc-validar-direccion) | rutina | PK_TERCEROS | Normaliza, valida y estandariza una dirección escrita por el usuario | 5 |
| [`PR_CORREGIR_LIQUIDACION`](DETALLE_OBJETOS_BD.md#pr-corregir-liquidacion) | rutina | - | Corrige el canon de las liquidaciones de una solicitud desde una fecha dada | 7 |
| [`SUSPENSION_PAGOS_RETIRO`](DETALLE_OBJETOS_BD.md#suspension-pagos-retiro) | rutina | - | Suspende el pago de los siniestros vigentes de un amparo retirado del seguro | 6 |
| [`TASAS`](DETALLE_OBJETOS_BD.md#tasas) | rutina | - | Corrige masivamente la tasa de 3.3 a 3.5 en amparos de arrendamiento vigentes | 4 |
| [`VERIFICAR_FACTURA_N`](DETALLE_OBJETOS_BD.md#verificar-factura-n) | rutina | - | Registra como deuda de la póliza las liquidaciones nuevas por cesión de póliza | 4 |
| [`TR_ACTUALIZACION`](DETALLE_OBJETOS_BD.md#tr-actualizacion) | trigger | fuera del análisis actual | Rechaza imágenes de liquidación con operación A y origen E (trigger deshabilitado) | 1 |

## 9. Reglas implícitas propuestas

Son propuestas: no están en el catálogo hasta que la persona aprobadora las acepte (`objetos_bd_reglas_propuestas.json`). La condición completa está en la ficha de cada regla.

| Regla | Qué dice | Objeto | Tablas | Líneas |
|---|---|---|---|---|
| [OBJ-001](DETALLE_OBJETOS_BD.md#obj-001) | Sin certificado de la póliza en el registro de pólizas se informa error y se termina | `ACTUALIZAR_TASA` | `PLZAS` | L463-L473 |
| [OBJ-002](DETALLE_OBJETOS_BD.md#obj-002) | Con certificado 0 se toma el certificado cuyo periodo coincide con el periodo actual | `ACTUALIZAR_TASA` | `CRTFCDOS` | L475-L499 |
| [OBJ-003](DETALLE_OBJETOS_BD.md#obj-003) | El IVA se toma del parámetro más reciente; si no se halla se informa error y se termina | `ACTUALIZAR_TASA` | `PRMTROS` | L502-L519 |
| [OBJ-004](DETALLE_OBJETOS_BD.md#obj-004) | Con solicitud informada se actualiza solo esa; sin ella, todas las del estudio de la póliza | `ACTUALIZAR_TASA` | `SLCTDES_ESTDIOS` | L521-L542 |
| [OBJ-005](DETALLE_OBJETOS_BD.md#obj-005) | Si el amparo vigente no existe para el riesgo se informa que no está asegurado | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_AMPRO` | L66-L82 |
| [OBJ-006](DETALLE_OBJETOS_BD.md#obj-006) | En amparos adicionales la cuota retroactiva sale de la novedad tipo 11 del periodo | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_NVDDES` | L86-L103 |
| [OBJ-007](DETALLE_OBJETOS_BD.md#obj-007) | Si la tasa nueva es igual a la actual no se reliquida el riesgo | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_AMPRO` | L107-L138 |
| [OBJ-008](DETALLE_OBJETOS_BD.md#obj-008) | La prima y el IVA se calculan según tasa mensual, única o anual; otro tipo se rechaza | `ACTUALIZAR_TASA` | - | L107-L135 |
| [OBJ-009](DETALLE_OBJETOS_BD.md#obj-009) | Sin errores tras el cálculo se actualizan la tasa y las primas del amparo | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_AMPRO` | L139-L153 |
| [OBJ-010](DETALLE_OBJETOS_BD.md#obj-010) | Cada cambio de tasa del amparo queda registrado en auditoría con valor anterior y nuevo | `ACTUALIZAR_TASA` | `ADTRIAS` | L154-L159 |
| [OBJ-011](DETALLE_OBJETOS_BD.md#obj-011) | Las primas del riesgo se ajustan restando el valor anterior y sumando el nuevo | `ACTUALIZAR_TASA` | `RSGOS_VGNTES` | L160-L173 |
| [OBJ-012](DETALLE_OBJETOS_BD.md#obj-012) | Con cuota retroactiva en un amparo adicional, las primas nuevas se reparten entre las cuotas | `ACTUALIZAR_TASA` | `CRTFCDOS`, `ACMLDOS_AMPRO`, `RSMEN_NVDDES_CRTFCDO`, `RSGOS_VGNTES_NVDDES` | L175-L242 |
| [OBJ-013](DETALLE_OBJETOS_BD.md#obj-013) | Sin cuota retroactiva en un amparo adicional se registra una novedad 11 con la diferencia | `ACTUALIZAR_TASA` | `CRTFCDOS`, `ACMLDOS_AMPRO`, `RSMEN_NVDDES_CRTFCDO`, `RSGOS_VGNTES_NVDDES` | L243-L307 |
| [OBJ-014](DETALLE_OBJETOS_BD.md#obj-014) | En el amparo principal se ajustan certificado, primas e IVA de la póliza y acumulados | `ACTUALIZAR_TASA` | `CRTFCDOS`, `PLZAS`, `ACMLDOS_AMPRO` | L312-L363 |
| [OBJ-015](DETALLE_OBJETOS_BD.md#obj-015) | Con novedad retroactiva tipo 12 en el amparo principal, las diferencias se multiplican por los meses | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_NVDDES`, `CRTFCDOS` | L364-L416 |
| [OBJ-016](DETALLE_OBJETOS_BD.md#obj-016) | Si todo salió bien se confirma el cambio; si hubo error se revierte y se reporta la solicitud | `ACTUALIZAR_TASA` | `RSGOS_VGNTES_AMPRO` | L428-L452 |
| [OBJ-017](DETALLE_OBJETOS_BD.md#obj-017) | Solo se borran liquidaciones de la solicitud y fecha de mora en estado 01 con origen N | `BORRAR_LIQUIDACION_NEG` | `LQDCNES_DTLLE`, `VLRES_LQDCION` | L13-L23 |
| [OBJ-018](DETALLE_OBJETOS_BD.md#obj-018) | Si no se borra ningún valor de liquidación de origen N se rechaza con error | `BORRAR_LIQUIDACION_NEG` | `VLRES_LQDCION` | L39-L54 |
| [OBJ-019](DETALLE_OBJETOS_BD.md#obj-019) | Si falla el borrado del detalle de la liquidación en estado 01 se rechaza con error | `BORRAR_LIQUIDACION_NEG` | `LQDCNES_DTLLE` | L56-L67 |
| [OBJ-020](DETALLE_OBJETOS_BD.md#obj-020) | Si falla el borrado de la liquidación de la solicitud y periodo se rechaza con error | `BORRAR_LIQUIDACION_NEG` | `LQDCNES` | L69-L77 |
| [OBJ-021](DETALLE_OBJETOS_BD.md#obj-021) | Si al terminar no se borró ninguna liquidación se rechaza con error | `BORRAR_LIQUIDACION_NEG` | - | L82-L84 |
| [OBJ-022](DETALLE_OBJETOS_BD.md#obj-022) | Si el periodo actual no se obtiene, no se busca el certificado | `BUSCAR_CERTIFICADO` | - | L15-L19 |
| [OBJ-023](DETALLE_OBJETOS_BD.md#obj-023) | El certificado se toma de la póliza por número, ramo y clase; sin póliza no se asigna | `BUSCAR_CERTIFICADO` | `PLZAS` | L21-L33 |
| [OBJ-024](DETALLE_OBJETOS_BD.md#obj-024) | El periodo actual es la referencia del parámetro de periodo vigente | `BUSCAR_PERIODO` | `PRMTROS` | L13-L18 |
| [OBJ-025](DETALLE_OBJETOS_BD.md#obj-025) | Sin periodo actual definido en parámetros se devuelve mensaje de error | `BUSCAR_PERIODO` | `PRMTROS` | L19-L24 |
| [OBJ-026](DETALLE_OBJETOS_BD.md#obj-026) | Si la póliza no existe al consultar su certificado actual se informa error | `CERTIFICADOS` | `PLZAS` | L55-L63 |
| [OBJ-027](DETALLE_OBJETOS_BD.md#obj-027) | Solo se genera un certificado nuevo si la póliza aún no tiene certificado asignado | `CERTIFICADOS` | `PLZAS` | L64-L172 |
| [OBJ-028](DETALLE_OBJETOS_BD.md#obj-028) | Con el periodo ya cerrado en una póliza vigente tipo C, el certificado nace el mes siguiente | `CERTIFICADOS` | `CRTFCDOS`, `PLZAS` | L65-L88 |
| [OBJ-029](DETALLE_OBJETOS_BD.md#obj-029) | Si la póliza no existe al leer sus datos no se crea el certificado | `CERTIFICADOS` | `PLZAS` | L89-L115 |
| [OBJ-030](DETALLE_OBJETOS_BD.md#obj-030) | Sin numeración de extractos, o si falla su lectura, no se crea el certificado | `CERTIFICADOS` | `CNSCTVOS_EXTRCTOS` | L120-L130 |
| [OBJ-031](DETALLE_OBJETOS_BD.md#obj-031) | El consecutivo de extractos aumenta en uno y, si falla, se informa error y se termina | `CERTIFICADOS` | `CNSCTVOS_EXTRCTOS` | L131-L142 |
| [OBJ-032](DETALLE_OBJETOS_BD.md#obj-032) | El certificado nuevo se crea en estado 00, tipo I, con saldo, cuota y totales en cero | `CERTIFICADOS` | `CRTFCDOS` | L143-L166 |
| [OBJ-033](DETALLE_OBJETOS_BD.md#obj-033) | El número del certificado nuevo queda como certificado actual de la póliza | `CERTIFICADOS` | `PLZAS` | L167-L171 |
| [OBJ-034](DETALLE_OBJETOS_BD.md#obj-034) | Un tipo de identificación inexistente en tipos de documento se rechaza | `CLIENTE_RESTRINGIDO` | - | L24-L34 |
| [OBJ-035](DETALLE_OBJETOS_BD.md#obj-035) | Un cliente es restringido si está marcado como restringido y no tiene fecha de baja | `CLIENTE_RESTRINGIDO` | - | L40-L48 |
| [OBJ-036](DETALLE_OBJETOS_BD.md#obj-036) | Cualquier falla al consultar clientes restringidos se reporta con un mensaje genérico | `CLIENTE_RESTRINGIDO` | - | L50-L52 |
| [OBJ-037](DETALLE_OBJETOS_BD.md#obj-037) | Cada dirección separada por punto y coma se registra como destinatario del correo | `ENVIAR_CORREO` | - | L59-L64 |
| [OBJ-038](DETALLE_OBJETOS_BD.md#obj-038) | El asunto del correo se codifica para admitir caracteres especiales | `ENVIAR_CORREO` | - | L68-L70 |
| [OBJ-039](DETALLE_OBJETOS_BD.md#obj-039) | El cuerpo del correo se envía como HTML en codificación UTF-8 | `ENVIAR_CORREO` | - | L71-L74 |
| [OBJ-040](DETALLE_OBJETOS_BD.md#obj-040) | La fecha de ingreso es la menor de las novedades de ingreso del riesgo | `FECHA_INGRESO_SEG` | `RSGOS_VGNTES_NVDDES` | L23-L32 |
| [OBJ-041](DETALLE_OBJETOS_BD.md#obj-041) | Sin fecha en las novedades vigentes, el ingreso es la menor novedad de ingreso del riesgo | `FECHA_INGRESO_SEG` | `RSGOS_RCBOS_NVDAD` | L34-L59 |
| [OBJ-042](DETALLE_OBJETOS_BD.md#obj-042) | Sin datos en la segunda búsqueda la fecha de ingreso es nula y otro error se rechaza | `FECHA_INGRESO_SEG` | `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES` | L60-L69 |
| [OBJ-043](DETALLE_OBJETOS_BD.md#obj-043) | Un riesgo y amparo aún vigentes se consideran no retirados y no tienen fecha de retiro | `FECHA_RETIRO_SEG` | `RSGOS_VGNTES_AMPRO` | L24-L30 |
| [OBJ-044](DETALLE_OBJETOS_BD.md#obj-044) | Un riesgo ya no vigente toma como retiro la mayor fecha de novedad de retiro | `FECHA_RETIRO_SEG` | `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AMPRO` | L30-L55 |
| [OBJ-045](DETALLE_OBJETOS_BD.md#obj-045) | Sin novedad de retiro la fecha es nula y cualquier otro error se rechaza | `FECHA_RETIRO_SEG` | `RSGOS_RCBOS_NVDAD` | L56-L61 |
| [OBJ-046](DETALLE_OBJETOS_BD.md#obj-046) | Una ciudad está autorizada si tiene registro de autorización para esa sucursal | `FUN_CIUDADES_AUTORIZADAS` | `CDDES_ATRZDAS` | L16-L22 |
| [OBJ-047](DETALLE_OBJETOS_BD.md#obj-047) | Sin registro, la ciudad es autorizada si hay sucursal de la compañía 40 en ella | `FUN_CIUDADES_AUTORIZADAS` | `SCRSL` | L24-L31 |
| [OBJ-048](DETALLE_OBJETOS_BD.md#obj-048) | Una ciudad sin autorización ni sucursal de la compañía 40 no está autorizada | `FUN_CIUDADES_AUTORIZADAS` | `CDDES_ATRZDAS`, `SCRSL` | L32-L36 |
| [OBJ-049](DETALLE_OBJETOS_BD.md#obj-049) | Si la fecha final es anterior a la inicial no se calculan días y se informa el error | `FU_RESTA_MES30` | - | L15-L19 |
| [OBJ-050](DETALLE_OBJETOS_BD.md#obj-050) | Cada mes completo entre las fechas vale 30 días más los días sobrantes del mes incompleto | `FU_RESTA_MES30` | - | L21-L30 |
| [OBJ-051](DETALLE_OBJETOS_BD.md#obj-051) | Los meses de 31 días se cuentan como 30 restando un día al final del periodo | `FU_RESTA_MES30` | - | L22-L28 |
| [OBJ-052](DETALLE_OBJETOS_BD.md#obj-052) | Se resta un día en periodos de 1 a 3 meses que van del día 31 al último día 30 | `FU_RESTA_MES30` | - | L31-L36 |
| [OBJ-053](DETALLE_OBJETOS_BD.md#obj-053) | Sin mes completo, los días son la diferencia entre fechas, con ajuste de los meses de 31 | `FU_RESTA_MES30` | - | L37-L45 |
| [OBJ-054](DETALLE_OBJETOS_BD.md#obj-054) | Un periodo dentro de febrero se ajusta para que febrero cuente como mes de 30 días | `FU_RESTA_MES30` | - | L48-L55 |
| [OBJ-055](DETALLE_OBJETOS_BD.md#obj-055) | Un periodo desde el 30 de diciembre hasta febrero se ajusta según el día final | `FU_RESTA_MES30` | - | L56-L63 |
| [OBJ-056](DETALLE_OBJETOS_BD.md#obj-056) | Un periodo desde el 29 de diciembre hasta el 27 de febrero no bisiesto suma un día | `FU_RESTA_MES30` | - | L69-L73 |
| [OBJ-057](DETALLE_OBJETOS_BD.md#obj-057) | Una solicitud sin arrendatario asociado termina sin cambios e informa el error | `INMUEBLE` | `ARRNDTRIOS` | L36-L48 |
| [OBJ-058](DETALLE_OBJETOS_BD.md#obj-058) | La dirección de residencia de la solicitud se actualiza con su división política y usuario | `INMUEBLE` | `DIRECCIONES` | L49-L61 |
| [OBJ-059](DETALLE_OBJETOS_BD.md#obj-059) | El teléfono de la dirección de residencia solo se actualiza si se envía uno | `INMUEBLE` | `DIRECCIONES` | L62-L75 |
| [OBJ-060](DETALLE_OBJETOS_BD.md#obj-060) | El estrato de la dirección de residencia solo se actualiza si se envía uno | `INMUEBLE` | `DIRECCIONES` | L77-L90 |
| [OBJ-061](DETALLE_OBJETOS_BD.md#obj-061) | El área de la dirección de residencia solo se actualiza si se envía el metraje | `INMUEBLE` | `DIRECCIONES` | L92-L105 |
| [OBJ-062](DETALLE_OBJETOS_BD.md#obj-062) | Se registra la novedad de riesgo vigente y, si ya existe en el periodo, se informa y continúa | `INMUEBLE` | `RSGOS_VGNTES_NVDDES` | L107-L137 |
| [OBJ-063](DETALLE_OBJETOS_BD.md#obj-063) | Modificar datos con tarifación externa exige anexo de hogar y asistencia en la nueva ciudad | `INMUEBLE` | `RSGOS_VGNTES_AMPRO` | L139-L163 |
| [OBJ-064](DETALLE_OBJETOS_BD.md#obj-064) | Un error al registrar la auditoría se informa en el mensaje sin detener el proceso | `INSERTAR_AUDITORIA` | `ADTRIAS` | L15-L20 |
| [OBJ-065](DETALLE_OBJETOS_BD.md#obj-065) | El certificado cubre desde el primer hasta el último día del mes del periodo recibido | `INSERTAR_CERTIFICADO` | - | L53-L54 |
| [OBJ-066](DETALLE_OBJETOS_BD.md#obj-066) | No se crea el certificado si la póliza no existe | `INSERTAR_CERTIFICADO` | `PLZAS` | L56-L81 |
| [OBJ-067](DETALLE_OBJETOS_BD.md#obj-067) | No se crea el certificado si falta la numeración de extractos o falla su lectura | `INSERTAR_CERTIFICADO` | `CNSCTVOS_EXTRCTOS` | L85-L94 |
| [OBJ-068](DETALLE_OBJETOS_BD.md#obj-068) | El consecutivo de extractos aumenta en uno y se rechaza si no hay numeración | `INSERTAR_CERTIFICADO` | `CNSCTVOS_EXTRCTOS` | L95-L104 |
| [OBJ-069](DETALLE_OBJETOS_BD.md#obj-069) | El certificado se crea con los datos de la póliza, 30 días de vigencia y valores en cero | `INSERTAR_CERTIFICADO` | `CRTFCDOS` | L105-L124 |
| [OBJ-070](DETALLE_OBJETOS_BD.md#obj-070) | Se rechaza la creación del certificado si el registro no se puede insertar | `INSERTAR_CERTIFICADO` | `CRTFCDOS` | L125-L126 |
| [OBJ-071](DETALLE_OBJETOS_BD.md#obj-071) | El nuevo certificado se asigna a la póliza y se rechaza si ninguna póliza coincide | `INSERTAR_CERTIFICADO` | `PLZAS` | L129-L136 |
| [OBJ-072](DETALLE_OBJETOS_BD.md#obj-072) | Todo registro guarda el usuario de base de datos y la fecha del sistema como auditoría | `INSERTAR_REGISTRO` | `CSNES_PLZAS` | L12-L13 |
| [OBJ-073](DETALLE_OBJETOS_BD.md#obj-073) | Cualquier error al insertar el registro se rechaza con el texto del error original | `INSERTAR_REGISTRO` | `CSNES_PLZAS` | L14-L16 |
| [OBJ-074](DETALLE_OBJETOS_BD.md#obj-074) | Sin encabezado de liquidación para la solicitud y periodo, se crea con la fecha de pago | `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES` | L137-L160 |
| [OBJ-075](DETALLE_OBJETOS_BD.md#obj-075) | Una liquidación con otra fecha de pago pasa a tipo 03 con un encabezado nuevo o existente | `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES` | L161-L178 |
| [OBJ-076](DETALLE_OBJETOS_BD.md#obj-076) | La serie del detalle de liquidación es la mayor existente más uno, o uno si no hay | `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES_DTLLE` | L191-L199 |
| [OBJ-077](DETALLE_OBJETOS_BD.md#obj-077) | Se crea detalle de liquidación si no hay uno abierto en las fechas o si cambia el valor asegurado | `INSERTA_CONCEPTO_LIQUIDACION` | `LQDCNES_DTLLE` | L200-L228 |
| [OBJ-078](DETALLE_OBJETOS_BD.md#obj-078) | Un concepto de valor de recuperación siempre genera una nueva fila de valores de liquidación | `INSERTA_CONCEPTO_LIQUIDACION` | `VLRES_PRDCTO`, `VLRES_LQDCION` | L63-L89 |
| [OBJ-079](DETALLE_OBJETOS_BD.md#obj-079) | Un concepto sin recuperación actualiza el valor de liquidación o lo inserta si no existe | `INSERTA_CONCEPTO_LIQUIDACION` | `VLRES_LQDCION` | L90-L127 |
| [OBJ-080](DETALLE_OBJETOS_BD.md#obj-080) | Todo rechazo se guarda con el ramo fijo 12 sin importar el ramo recibido | `INSERTA_RECHAZO` | `NVDDES_RCHZDAS` | L21-L26 |
| [OBJ-081](DETALLE_OBJETOS_BD.md#obj-081) | Un rechazo ya registrado se ignora sin error ni mensaje | `INSERTA_RECHAZO` | `NVDDES_RCHZDAS` | L27-L29 |
| [OBJ-082](DETALLE_OBJETOS_BD.md#obj-082) | Cualquier otro fallo al registrar un rechazo se informa en el mensaje sin lanzar excepción | `INSERTA_RECHAZO` | `NVDDES_RCHZDAS` | L30-L31 |
| [OBJ-083](DETALLE_OBJETOS_BD.md#obj-083) | Con demanda vigente en estado 01 y misma fecha de mora del amparo, el siniestro cuenta como jurídico | `NOVEDAD_JURIDICO_AMPARO` | `DDAS_VGNTES_ARRNDMNTOS` | L20-L27 |
| [OBJ-084](DETALLE_OBJETOS_BD.md#obj-084) | Sin demanda coincidente, la sucursal y el siniestro se toman del aviso de siniestro de la solicitud | `NOVEDAD_JURIDICO_AMPARO` | `AVSOS_SNSTROS` | L39-L51 |
| [OBJ-085](DETALLE_OBJETOS_BD.md#obj-085) | Sin demanda, la novedad jurídica es 0 si el proceso responde N y 1 en los demás casos | `NOVEDAD_JURIDICO_AMPARO` | `AVSOS_SNSTROS` | L53-L61 |
| [OBJ-086](DETALLE_OBJETOS_BD.md#obj-086) | En contratos de destino comercial, un porcentaje de aumento nulo o en cero se toma como 100 | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5694-L5700 |
| [OBJ-087](DETALLE_OBJETOS_BD.md#obj-087) | Con destino comercial y concepto 01 se crea el contrato con los datos de aumento e ingreso recibidos | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5702-L5757 |
| [OBJ-088](DETALLE_OBJETOS_BD.md#obj-088) | Con destino comercial y otro concepto distinto de 01 solo se actualiza la cuota inicial del contrato | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5758-L5766 |
| [OBJ-089](DETALLE_OBJETOS_BD.md#obj-089) | Con destino no comercial y concepto 01 se crea el contrato con aumento tipo 1 y porcentaje 100 | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5770-L5827 |
| [OBJ-090](DETALLE_OBJETOS_BD.md#obj-090) | Con destino no comercial y otro concepto distinto de 01 se actualiza la cuota inicial del contrato | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5829-L5836 |
| [OBJ-091](DETALLE_OBJETOS_BD.md#obj-091) | Un error al ingresar los datos del contrato se informa como error 20501 con el detalle original | `PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO` | `DATOS_CONTRATOS` | L5841-L5846 |
| [OBJ-092](DETALLE_OBJETOS_BD.md#obj-092) | La fecha de la novedad de reingreso se calcula y, si hay mensaje, el reingreso se rechaza | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1490-L1497 |
| [OBJ-093](DETALLE_OBJETOS_BD.md#obj-093) | Con amparo 01 se reingresan todos los amparos del ramo, de lo contrario solo el indicado | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `AMPROS_PRDCTO` | L1499-L1510 |
| [OBJ-094](DETALLE_OBJETOS_BD.md#obj-094) | El reingreso usa los valores más recientes de cada concepto del amparo, sin los amparos 02 y 03 | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `RSGOS_RCBOS_AVLOR` | L1447-L1466 |
| [OBJ-095](DETALLE_OBJETOS_BD.md#obj-095) | Antes de reingresar se busca la tasa del riesgo retirado y un mensaje rechaza la operación | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1521-L1538 |
| [OBJ-096](DETALLE_OBJETOS_BD.md#obj-096) | Con el primer concepto de cada amparo se valida el seguro y la regla manual de la operación | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1541-L1572 |
| [OBJ-097](DETALLE_OBJETOS_BD.md#obj-097) | Un rechazo de tipo error en la validación impide el reingreso al seguro | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `RCHZOS_NVDDES` | L1574-L1594 |
| [OBJ-098](DETALLE_OBJETOS_BD.md#obj-098) | Cada concepto reingresado se registra como novedad y se copia, y un mensaje rechaza el reingreso | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `RSGOS_RCBOS_AVLOR` | L1596-L1636 |
| [OBJ-099](DETALLE_OBJETOS_BD.md#obj-099) | El reingreso al seguro se audita una sola vez por amparo, con su primer concepto | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1638-L1658 |
| [OBJ-100](DETALLE_OBJETOS_BD.md#obj-100) | Al reingresar el amparo 01 se reingresa también el contrato | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | `AMPROS_PRDCTO` | L1665-L1667 |
| [OBJ-101](DETALLE_OBJETOS_BD.md#obj-101) | El reingreso reactiva el pago de siniestros de las coberturas y reporta el error de activación | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1697-L1713 |
| [OBJ-102](DETALLE_OBJETOS_BD.md#obj-102) | Sin errores en el reingreso se levanta la suspensión de la solicitud y se confirma la transacción | `PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO` | - | L1717-L1721 |
| [OBJ-103](DETALLE_OBJETOS_BD.md#obj-103) | El amparo debe existir para el ramo y de él se toman tarificación, ramo Tronador y subproducto | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `AMPROS_PRDCTO` | L72-L82 |
| [OBJ-104](DETALLE_OBJETOS_BD.md#obj-104) | El concepto debe existir para el ramo y de él se toma el código de cobertura | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `VLRES_PRDCTO` | L84-L94 |
| [OBJ-105](DETALLE_OBJETOS_BD.md#obj-105) | La prima solo se calcula si el amparo tiene tarificación externa | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `AMPROS_PRDCTO` | L99-L184 |
| [OBJ-106](DETALLE_OBJETOS_BD.md#obj-106) | El valor de referencia de la prima es el canon vigente de la solicitud, o 0 si no hay datos | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `RSGOS_VGNTES_AVLOR` | L101-L112 |
| [OBJ-107](DETALLE_OBJETOS_BD.md#obj-107) | La prima de hogar solo se calcula con canon mayor que 0, usando cliente especial o genérico | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `RSGOS_VGNTES_AVLOR` | L115-L142 |
| [OBJ-108](DETALLE_OBJETOS_BD.md#obj-108) | Para asistencia, el código Tronador sale de la dirección de riesgo o, si falta, de la de envío | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | `DIRECCIONES` | L144-L170 |
| [OBJ-109](DETALLE_OBJETOS_BD.md#obj-109) | La prima de asistencia sale de la tarifa externa con valor asegurado 0, o 0 si no hay dato | `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA` | - | L172-L182 |
| [OBJ-110](DETALLE_OBJETOS_BD.md#obj-110) | El aumento de cláusula penal solo actúa cuando la novedad es de aumentos | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | - | L2858-L2858 |
| [OBJ-111](DETALLE_OBJETOS_BD.md#obj-111) | El aumento de cláusula penal solo sigue si la solicitud tiene el concepto de cláusula penal | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | `RSGOS_VGNTES_AVLOR` | L2887-L2899 |
| [OBJ-112](DETALLE_OBJETOS_BD.md#obj-112) | Si falla la consulta del valor asegurado de la cláusula penal, se informa el error y se termina | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | `RSGOS_VGNTES_AVLOR`, `VLRES_PRDCTO` | L2901-L2917 |
| [OBJ-113](DETALLE_OBJETOS_BD.md#obj-113) | El aumento de cláusula penal solo sigue si la solicitud tiene el concepto de canon | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | `RSGOS_VGNTES_AVLOR` | L2919-L2931 |
| [OBJ-114](DETALLE_OBJETOS_BD.md#obj-114) | El aumento solo se aplica si cambia el valor del canon respecto al anterior | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | - | L2932-L2933 |
| [OBJ-115](DETALLE_OBJETOS_BD.md#obj-115) | La cláusula penal nueva equivale a dos cánones, tomando el canon sin IVA si la cláusula lo tiene | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | - | L2934-L2947 |
| [OBJ-116](DETALLE_OBJETOS_BD.md#obj-116) | Un cambio en el valor de la cláusula penal se registra como novedad de aumento y se marca realizado | `PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP` | - | L2949-L2978 |
| [OBJ-117](DETALLE_OBJETOS_BD.md#obj-117) | El valor asegurado de la cláusula penal exige que el amparo se tarifique por el sistema propio | `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | `AMPROS_PRDCTO` | L16864-L16873 |
| [OBJ-118](DETALLE_OBJETOS_BD.md#obj-118) | El canon de referencia para la cláusula penal es la suma del canon de la solicitud, o 0 si falla | `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | `RSGOS_VGNTES_AVLOR` | L16875-L16887 |
| [OBJ-119](DETALLE_OBJETOS_BD.md#obj-119) | En inmuebles de vivienda, el valor asegurado de la cláusula penal es dos veces el canon | `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | - | L16898-L16900 |
| [OBJ-120](DETALLE_OBJETOS_BD.md#obj-120) | En inmuebles comerciales con IVA en el canon, la cláusula penal es dos veces el canon sin IVA | `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | - | L16902-L16911 |
| [OBJ-121](DETALLE_OBJETOS_BD.md#obj-121) | Con destino comercial sin IVA incluido el valor asegurado es el canon por 2 | `PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL` | - | L16912-L16915 |
| [OBJ-122](DETALLE_OBJETOS_BD.md#obj-122) | Impide devolver primas de un amparo con tarificación externa aún vigente en la solicitud | `PKG_OPERACION.PRC_DEV_PRIMAS` | `RSGOS_VGNTES_AMPRO` | L1769-L1787 |
| [OBJ-123](DETALLE_OBJETOS_BD.md#obj-123) | Consulta si la tarifa del amparo incluye IVA para liquidar la devolución de primas | `PKG_OPERACION.PRC_DEV_PRIMAS` | `TRFA_AMPROS_PRDCTO` | L1791-L1804 |
| [OBJ-124](DETALLE_OBJETOS_BD.md#obj-124) | Obtiene el IVA vigente para la devolución y la cancela si no lo encuentra | `PKG_OPERACION.PRC_DEV_PRIMAS` | `PRMTROS` | L1806-L1828 |
| [OBJ-125](DETALLE_OBJETOS_BD.md#obj-125) | Calcula prima neta, IVA y total de la devolución según si la tarifa incluye IVA | `PKG_OPERACION.PRC_DEV_PRIMAS` | - | L1830-L1838 |
| [OBJ-126](DETALLE_OBJETOS_BD.md#obj-126) | Rechaza la devolución de un amparo sin vigencia si la prima neta supera lo facturado sin IVA | `PKG_OPERACION.PRC_DEV_PRIMAS` | - | L1841-L1852 |
| [OBJ-127](DETALLE_OBJETOS_BD.md#obj-127) | Descuenta del certificado de la póliza la prima neta, el IVA y el total devueltos | `PKG_OPERACION.PRC_DEV_PRIMAS` | `CRTFCDOS` | L1854-L1867 |
| [OBJ-128](DETALLE_OBJETOS_BD.md#obj-128) | Registra la novedad de devolución de primas y, si falla, la guarda con el certificado | `PKG_OPERACION.PRC_DEV_PRIMAS` | `RSGOS_VGNTES_NVDDES`, `NVDDES` | L1869-L1927 |
| [OBJ-129](DETALLE_OBJETOS_BD.md#obj-129) | Audita el cambio de la prima neta del certificado por una devolución de primas | `PKG_OPERACION.PRC_DEV_PRIMAS` | `CRTFCDOS` | L1928-L1957 |
| [OBJ-130](DETALLE_OBJETOS_BD.md#obj-130) | Consulta si la tarifa del amparo incluye IVA y sigue el proceso si no existe | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `TRFA_AMPROS_PRDCTO` | L1986-L1998 |
| [OBJ-131](DETALLE_OBJETOS_BD.md#obj-131) | Obtiene el IVA vigente en la devolución de la póliza y la cancela si falla | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `PRMTROS` | L2000-L2022 |
| [OBJ-132](DETALLE_OBJETOS_BD.md#obj-132) | Calcula prima neta, IVA y total de la devolución de la póliza según la tarifa | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | - | L2024-L2032 |
| [OBJ-133](DETALLE_OBJETOS_BD.md#obj-133) | Descuenta del certificado de la póliza las primas devueltas y avisa si no actualiza | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `CRTFCDOS` | L2034-L2047 |
| [OBJ-134](DETALLE_OBJETOS_BD.md#obj-134) | Registra la novedad de devolución de la póliza con solicitud fija 1 y prima neta | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `NVDDES` | L2049-L2083 |
| [OBJ-135](DETALLE_OBJETOS_BD.md#obj-135) | Audita el cambio de prima neta del certificado en la devolución de la póliza | `PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA` | `CRTFCDOS` | L2084-L2112 |
| [OBJ-136](DETALLE_OBJETOS_BD.md#obj-136) | Guarda el parámetro de IVA de la cláusula penal con usuario y fecha de creación | `PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL` | `PARMTROS_AMPRO_SLCTUD` | L16940-L16941 |
| [OBJ-137](DETALLE_OBJETOS_BD.md#obj-137) | Convierte cualquier falla al guardar el IVA de la cláusula penal en un error genérico | `PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL` | `PARMTROS_AMPRO_SLCTUD` | L16942-L16944 |
| [OBJ-138](DETALLE_OBJETOS_BD.md#obj-138) | Busca el arrendatario principal de la solicitud con su identificación | `PKG_OPERACION.PRC_NOVEDADES` | `ARRNDTRIOS` | L11743-L11763 |
| [OBJ-139](DETALLE_OBJETOS_BD.md#obj-139) | Obtiene tasa, descuento y cuotas del amparo y cancela si no hay tarifa | `PKG_OPERACION.PRC_NOVEDADES` | `TRFA_AMPROS_PRDCTO` | L11768-L11776 |
| [OBJ-140](DETALLE_OBJETOS_BD.md#obj-140) | Consulta el concepto de valor y su base y cancela si el concepto no existe | `PKG_OPERACION.PRC_NOVEDADES` | `VLRES_PRDCTO` | L11779-L11787 |
| [OBJ-141](DETALLE_OBJETOS_BD.md#obj-141) | Trae deducible, suma al valor asegurado y tarificación externa del amparo | `PKG_OPERACION.PRC_NOVEDADES` | `AMPROS_PRDCTO` | L11792-L11812 |
| [OBJ-142](DETALLE_OBJETOS_BD.md#obj-142) | Consulta el tipo de tasa del amparo en el riesgo vigente de la solicitud | `PKG_OPERACION.PRC_NOVEDADES` | `RSGOS_VGNTES_AMPRO` | L11814-L11820 |
| [OBJ-143](DETALLE_OBJETOS_BD.md#obj-143) | Obtiene el IVA vigente más reciente para las novedades y cancela si no lo halla | `PKG_OPERACION.PRC_NOVEDADES` | `PRMTROS` | L11823-L11845 |
| [OBJ-144](DETALLE_OBJETOS_BD.md#obj-144) | En novedades web no se aceptan aumentos ni retiros del periodo con ingreso, salvo cláusula penal | `PKG_OPERACION.PRC_NOVEDADES` | `RSGOS_VGNTES_NVDDES` | L11848-L11893 |
| [OBJ-145](DETALLE_OBJETOS_BD.md#obj-145) | Liquida con rutina distinta los retiros de riesgos que no son de tipo M ni U | `PKG_OPERACION.PRC_NOVEDADES` | - | L11903-L11972 |
| [OBJ-146](DETALLE_OBJETOS_BD.md#obj-146) | Cancela la novedad al primer mensaje de error, ignorando los de restringido en algunos pasos | `PKG_OPERACION.PRC_NOVEDADES` | - | L11987-L12252 |
| [OBJ-147](DETALLE_OBJETOS_BD.md#obj-147) | No actualiza valores asegurados ni de primas en un aumento de cláusula penal | `PKG_OPERACION.PRC_NOVEDADES` | - | L12205-L12253 |
| [OBJ-148](DETALLE_OBJETOS_BD.md#obj-148) | Audita el cambio de la diferencia de valor de la novedad en la primera ejecución | `PKG_OPERACION.PRC_NOVEDADES` | `RSGOS_VGNTES_NVDDES` | L12264-L12286 |
| [OBJ-149](DETALLE_OBJETOS_BD.md#obj-149) | Exige valor base en los conceptos de ingresos y reingresos | `PKG_OPERACION.PRC_NOVEDADES` | - | L12288-L12305 |
| [OBJ-150](DETALLE_OBJETOS_BD.md#obj-150) | Rechaza la novedad con fecha anterior a la vigencia de la póliza, salvo retiros tipo I | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `PLZAS` | L2929-L2958 |
| [OBJ-151](DETALLE_OBJETOS_BD.md#obj-151) | Crea un certificado nuevo del periodo si la póliza no tiene uno abierto | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `CNSCTVOS_EXTRCTOS`, `FCHAS_PGO`, `CRTFCDOS`, `PLZAS` | L2970-L3057 |
| [OBJ-152](DETALLE_OBJETOS_BD.md#obj-152) | Obtiene el periodo del certificado o usa el vigente si no lo encuentra | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `CRTFCDOS` | L3059-L3068 |
| [OBJ-153](DETALLE_OBJETOS_BD.md#obj-153) | Exige los parámetros de días de ingreso y meses de vigencia del resultado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `PRMTROS` | L3070-L3112 |
| [OBJ-154](DETALLE_OBJETOS_BD.md#obj-154) | Rechaza el ingreso web si la solicitud y el amparo ya tienen un retiro | `PKG_OPERACION.PRC_VALIDA_MANUAL` | - | L3117-L3131 |
| [OBJ-155](DETALLE_OBJETOS_BD.md#obj-155) | Rechaza el ingreso cuyo valor del concepto 01 no es válido para el amparo | `PKG_OPERACION.PRC_VALIDA_MANUAL` | - | L3149-L3154 |
| [OBJ-156](DETALLE_OBJETOS_BD.md#obj-156) | Rechaza el ingreso de solicitudes con novedad jurídica en novedades no web | `PKG_OPERACION.PRC_VALIDA_MANUAL` | - | L3156-L3173 |
| [OBJ-157](DETALLE_OBJETOS_BD.md#obj-157) | Exige anexo, asistencia, destino, periodo y plazo en ingresos de amparos adicionales de hogar | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ARRNDTRIOS`, `SLCTDES_ESTDIOS` | L3175-L3283 |
| [OBJ-158](DETALLE_OBJETOS_BD.md#obj-158) | Exige un resultado de estudio aprobado en la solicitud para aceptar la novedad | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSLTDOS_ARRNDTRIOS`, `RSLTDO_ESTDIO` | L3285-L3337 |
| [OBJ-159](DETALLE_OBJETOS_BD.md#obj-159) | Rechaza el ingreso del amparo básico si venció el plazo de ingreso desde el resultado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSLTDO_ESTDIO`, `PRMTROS` | L3339-L3371 |
| [OBJ-160](DETALLE_OBJETOS_BD.md#obj-160) | Rechaza la novedad anterior a la fecha del resultado o con resultado demasiado antiguo | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `PRMTROS`, `RSLTDO_ESTDIO` | L3375-L3393 |
| [OBJ-161](DETALLE_OBJETOS_BD.md#obj-161) | El concepto 02 exige canon previo y los demás conceptos rechazan un amparo ya ingresado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES_NVDDES`, `RSGOS_VGNTES_AMPRO` | L3395-L3450 |
| [OBJ-162](DETALLE_OBJETOS_BD.md#obj-162) | El canon y la cuota no pueden superar los máximos parametrizados ni el total asegurado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PRMTROS` | L3451-L3772 |
| [OBJ-163](DETALLE_OBJETOS_BD.md#obj-163) | Una novedad se rechaza si excede los días máximos de ingreso desde el último resultado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `SLCTDES_ESTDIOS`, `PRMTROS` | L3595-L3639 |
| [OBJ-164](DETALLE_OBJETOS_BD.md#obj-164) | Un valor menor al mínimo del concepto se rechaza en la validación manual | `PKG_OPERACION.PRC_VALIDA_MANUAL` | - | L3662-L3665 |
| [OBJ-165](DETALLE_OBJETOS_BD.md#obj-165) | Una solicitud con novedad jurídica se rechaza según el rol del usuario en ingresos no web | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ROLES_USRIOS`, `RSGOS_CON_SNSTROS` | L3776-L3811 |
| [OBJ-166](DETALLE_OBJETOS_BD.md#obj-166) | Un amparo adicional exige amparo básico, amparo requerido y canon vigentes al ingresar | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_AVLOR` | L3813-L3884 |
| [OBJ-167](DETALLE_OBJETOS_BD.md#obj-167) | El valor del amparo no puede ser menor al mínimo asegurable para el rango del canon | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ASGRDOS_AMPROS` | L3886-L3902 |
| [OBJ-168](DETALLE_OBJETOS_BD.md#obj-168) | Los conceptos 03, 05, 14 y 16 se rechazan si su valor no es válido | `PKG_OPERACION.PRC_VALIDA_MANUAL` | - | L3904-L3944 |
| [OBJ-169](DETALLE_OBJETOS_BD.md#obj-169) | En novedades web, canon y cuota se limitan al máximo web y deben sumar el total asegurado | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `TRFA_AMPROS_PRDCTO` | L3947-L4001 |
| [OBJ-170](DETALLE_OBJETOS_BD.md#obj-170) | Un amparo adicional con tarificación externa debe cumplir las validaciones del hogar | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ARRNDTRIOS`, `SLCTDES_ESTDIOS` | L4004-L4142 |
| [OBJ-171](DETALLE_OBJETOS_BD.md#obj-171) | En ingresos web de amparos adicionales, la fecha debe coincidir con la del amparo básico | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_NVDDES`, `RSGOS_RCBOS_NVDAD`, `PLZAS` | L4144-L4221 |
| [OBJ-172](DETALLE_OBJETOS_BD.md#obj-172) | La cláusula penal exige canon asociado, amparo básico con ingreso y plazo permitido | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_AVLOR` | L4252-L4304 |
| [OBJ-173](DETALLE_OBJETOS_BD.md#obj-173) | El retiro del amparo básico se rechaza por novedad jurídica, retiro previo o valor distinto | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES` | L4315-L4389 |
| [OBJ-174](DETALLE_OBJETOS_BD.md#obj-174) | El retiro de un amparo adicional se rechaza si ya existe o es previo al pago total | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_NVDDES`, `RSGOS_RCBOS_NVDAD` | L4391-L4444 |
| [OBJ-175](DETALLE_OBJETOS_BD.md#obj-175) | Un aumento se rechaza si su valor excede lo permitido o hay novedad jurídica | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_AVLOR`, `PRMTROS`, `RASEGURADOS` | L4447-L4748 |
| [OBJ-176](DETALLE_OBJETOS_BD.md#obj-176) | Un aumento no web se rechaza si la fecha excede los meses permitidos desde hoy | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `PRMTROS` | L4750-L4773 |
| [OBJ-177](DETALLE_OBJETOS_BD.md#obj-177) | Un cambio de inmueble se rechaza si pasaron más días del permitido desde el ingreso | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_VGNTES_NVDDES`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`, `PRMTROS` | L4846-L4908 |
| [OBJ-178](DETALLE_OBJETOS_BD.md#obj-178) | Una cesión exige riesgo retirado, sin novedad jurídica y dentro del plazo en meses | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `RSGOS_RCBOS`, `PRMTROS` | L4910-L4952 |
| [OBJ-179](DETALLE_OBJETOS_BD.md#obj-179) | Un reingreso se rechaza si el amparo está vigente, sin retiro previo o fuera de plazo | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ROLES_USRIOS`, `AVSOS_SNSTROS`, `RSGOS_CON_SNSTROS`, `RSGOS_VGNTES_AVLOR`, `PRMTROS`, `RSGOS_RCBOS_NVDAD` | L4954-L5055 |
| [OBJ-180](DETALLE_OBJETOS_BD.md#obj-180) | El reingreso de un amparo adicional con tarificación externa exige anexo y destino de hogar | `PKG_OPERACION.PRC_VALIDA_MANUAL` | `ARRNDTRIOS`, `SLCTDES_ESTDIOS` | L5065-L5103 |
| [OBJ-181](DETALLE_OBJETOS_BD.md#obj-181) | La fecha de pago de siniestros toma la forma de giro de la póliza y falla si no existe | `PKG_SINIESTROS.FUN_FCHA_PAGO` | - | L762-L770 |
| [OBJ-182](DETALLE_OBJETOS_BD.md#obj-182) | La fecha de pago usa el tipo de siniestro 'N' salvo que la forma de giro cubra ambos | `PKG_SINIESTROS.FUN_FCHA_PAGO` | `FORMAS_GIRO` | L772-L779 |
| [OBJ-183](DETALLE_OBJETOS_BD.md#obj-183) | Una forma de giro sin fechas de pago parametrizadas se rechaza al calcular la fecha | `PKG_SINIESTROS.FUN_FCHA_PAGO` | - | L781-L784 |
| [OBJ-184](DETALLE_OBJETOS_BD.md#obj-184) | La fecha de pago es la menor fecha vigente de la forma de giro y tipo de siniestro | `PKG_SINIESTROS.FUN_FCHA_PAGO` | `FORMAS_GIRO` | L786-L793 |
| [OBJ-185](DETALLE_OBJETOS_BD.md#obj-185) | Si la póliza tiene cierre en la fecha de pago, se toma la siguiente fecha vigente | `PKG_SINIESTROS.FUN_FCHA_PAGO` | `POLIZAS_CIERRES`, `FORMAS_GIRO` | L795-L821 |
| [OBJ-186](DETALLE_OBJETOS_BD.md#obj-186) | El periodo de la fecha de pago se expresa como mes y año de la fecha calculada | `PKG_SINIESTROS.FUN_FCHA_PAGO` | - | L814-L824 |
| [OBJ-187](DETALLE_OBJETOS_BD.md#obj-187) | Una falla al consultar fechas de pago o cierres se rechaza con error específico | `PKG_SINIESTROS.FUN_FCHA_PAGO` | `FORMAS_GIRO`, `POLIZAS_CIERRES` | L816-L830 |
| [OBJ-188](DETALLE_OBJETOS_BD.md#obj-188) | La fecha de pago por solicitud toma la forma de giro de la póliza y falla si no existe | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L854-L862 |
| [OBJ-189](DETALLE_OBJETOS_BD.md#obj-189) | El tipo de siniestro se deduce de la solicitud y su fecha de mora si el giro no es ambos | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO` | L864-L878 |
| [OBJ-190](DETALLE_OBJETOS_BD.md#obj-190) | Una forma de giro sin fecha para el tipo de siniestro de la solicitud se rechaza | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L879-L882 |
| [OBJ-191](DETALLE_OBJETOS_BD.md#obj-191) | Una forma de giro sin fechas parametrizadas se rechaza al calcular la fecha por solicitud | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L885-L888 |
| [OBJ-192](DETALLE_OBJETOS_BD.md#obj-192) | La fecha de pago por solicitud es la menor vigente de la forma de giro y tipo de siniestro | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO` | L890-L898 |
| [OBJ-193](DETALLE_OBJETOS_BD.md#obj-193) | Con cierre de póliza en la fecha de pago por solicitud, se pasa a la siguiente vigente | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `POLIZAS_CIERRES`, `FORMAS_GIRO` | L900-L926 |
| [OBJ-194](DETALLE_OBJETOS_BD.md#obj-194) | El periodo de salida de la fecha de pago por solicitud es mes y año de esa fecha | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L919-L929 |
| [OBJ-195](DETALLE_OBJETOS_BD.md#obj-195) | Toda falla al consultar fechas de pago y cierres se unifica en un solo error | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO`, `POLIZAS_CIERRES` | L921-L935 |
| [OBJ-196](DETALLE_OBJETOS_BD.md#obj-196) | La fecha de pago por siniestro toma la forma de giro de la póliza y falla si no existe | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L958-L966 |
| [OBJ-197](DETALLE_OBJETOS_BD.md#obj-197) | El tipo de siniestro se deduce del número de siniestro si el giro no es ambos | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO` | L968-L982 |
| [OBJ-198](DETALLE_OBJETOS_BD.md#obj-198) | Una forma de giro sin fechas de nuevos y vigentes para el tipo de siniestro se rechaza | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L983-L987 |
| [OBJ-199](DETALLE_OBJETOS_BD.md#obj-199) | Una forma de giro sin fechas parametrizadas se rechaza al calcular la fecha por siniestro | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L991-L994 |
| [OBJ-200](DETALLE_OBJETOS_BD.md#obj-200) | La fecha de pago por siniestro es la menor vigente de la forma de giro y tipo de siniestro | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO` | L996-L1004 |
| [OBJ-201](DETALLE_OBJETOS_BD.md#obj-201) | Con cierre de póliza en la fecha de pago se toma la siguiente fecha vigente | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `POLIZAS_CIERRES`, `FORMAS_GIRO` | L1006-L1032 |
| [OBJ-202](DETALLE_OBJETOS_BD.md#obj-202) | El periodo de la fecha de pago se entrega como mes y año (MMYYYY) | `PKG_SINIESTROS.FUN_FECHA_PAGO` | - | L1025-L1035 |
| [OBJ-203](DETALLE_OBJETOS_BD.md#obj-203) | Cualquier falla al consultar fechas de pago y cierres se rechaza con el error -20809 | `PKG_SINIESTROS.FUN_FECHA_PAGO` | `FORMAS_GIRO`, `POLIZAS_CIERRES` | L1027-L1042 |
| [OBJ-204](DETALLE_OBJETOS_BD.md#obj-204) | La consulta de cliente restringido usa sistema origen 9050, movimiento 5 y estado inicial 0 | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L832-L841 |
| [OBJ-205](DETALLE_OBJETOS_BD.md#obj-205) | Un error del servicio de restricciones se rechaza con -20502 y otra falla con -20501 | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L843-L918 |
| [OBJ-206](DETALLE_OBJETOS_BD.md#obj-206) | Fuera del módulo RSTDOS un bloqueo deja estado 2 y no frena la operación | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L851-L862 |
| [OBJ-207](DETALLE_OBJETOS_BD.md#obj-207) | En el módulo RSTDOS un bloqueo deja estado 1 con el mensaje al usuario | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L883-L887 |
| [OBJ-208](DETALLE_OBJETOS_BD.md#obj-208) | Un bloqueo con inserción solicitada queda registrado en la auditoría de restringidos | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `AUDITORIA_RESTRING` | L863-L901 |
| [OBJ-209](DETALLE_OBJETOS_BD.md#obj-209) | Si no se puede registrar la auditoría de restringidos se rechaza con el error -20507 | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `AUDITORIA_RESTRING` | L865-L900 |
| [OBJ-210](DETALLE_OBJETOS_BD.md#obj-210) | Un resultado con advertencia sin bloqueo deja estado 2 y no registra auditoría | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L876-L904 |
| [OBJ-211](DETALLE_OBJETOS_BD.md#obj-211) | Un tercero sin restricción deja estado 5 y mensaje vacío | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L879-L908 |
| [OBJ-212](DETALLE_OBJETOS_BD.md#obj-212) | Si la consulta de restricción termina bien, el tipo de restricción queda en 0 | `PK_TERCEROS.CLIENTE_RESTRINGIDO` | - | L912-L912 |
| [OBJ-213](DETALLE_OBJETOS_BD.md#obj-213) | Con tipo de documento 'ww' el número se toma como secuencia del tercero | `PK_TERCEROS.F_NOMBRES` | - | L395-L400 |
| [OBJ-214](DETALLE_OBJETOS_BD.md#obj-214) | El nombre de personas naturales se arma con apellidos y nombres; el de jurídicas va tal cual | `PK_TERCEROS.F_NOMBRES` | - | L402-L408 |
| [OBJ-215](DETALLE_OBJETOS_BD.md#obj-215) | El resultado de la consulta de nombres del tercero se guarda en memoria del paquete | `PK_TERCEROS.F_NOMBRES` | - | L409-L409 |
| [OBJ-216](DETALLE_OBJETOS_BD.md#obj-216) | Cualquier falla al consultar los nombres del tercero se rechaza con el error -20700 | `PK_TERCEROS.F_NOMBRES` | - | L412-L414 |
| [OBJ-217](DETALLE_OBJETOS_BD.md#obj-217) | La dirección se pasa a mayúsculas y se abrevian sus expresiones antes de validarla | `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | - | L1213-L1291 |
| [OBJ-218](DETALLE_OBJETOS_BD.md#obj-218) | En la dirección, todo carácter que no sea letra mayúscula o dígito pasa a espacio | `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | - | L1293-L1306 |
| [OBJ-219](DETALLE_OBJETOS_BD.md#obj-219) | La dirección normalizada se valida con el paquete de validaciones de terceros | `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | - | L1313-L1313 |
| [OBJ-220](DETALLE_OBJETOS_BD.md#obj-220) | Una dirección urbana con vía CR, CL, TV o DG que no cumple estándar se rechaza con -20500 | `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | - | L1315-L1329 |
| [OBJ-221](DETALLE_OBJETOS_BD.md#obj-221) | Una dirección que empieza por vía sin tipo completo se rechaza con el error -20501 | `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | - | L1330-L1334 |
| [OBJ-222](DETALLE_OBJETOS_BD.md#obj-222) | Solo se corrigen liquidaciones de arriendo del amparo 01 y concepto 01 no corregidas antes | `PR_CORREGIR_LIQUIDACION` | `LQDCNES_DTLLE`, `VLRES_LQDCION` | L35-L72 |
| [OBJ-223](DETALLE_OBJETOS_BD.md#obj-223) | El nuevo valor se pasa a valor diario entre 30 y se registra la diferencia con el original | `PR_CORREGIR_LIQUIDACION` | `VLRES_LQDCION` | L90-L91 |
| [OBJ-224](DETALLE_OBJETOS_BD.md#obj-224) | Sin fecha de pago obtenible la corrección se rechaza con -20501, y con fecha nula con -20502 | `PR_CORREGIR_LIQUIDACION` | `LQDCNES_DTLLE` | L100-L110 |
| [OBJ-225](DETALLE_OBJETOS_BD.md#obj-225) | Solo una diferencia distinta de cero genera un valor adicional de origen A | `PR_CORREGIR_LIQUIDACION` | `VLRES_LQDCION` | L120-L140 |
| [OBJ-226](DETALLE_OBJETOS_BD.md#obj-226) | Si el registro del concepto falla o devuelve mensaje, la corrección termina sin más cambios | `PR_CORREGIR_LIQUIDACION` | - | L141-L148 |
| [OBJ-227](DETALLE_OBJETOS_BD.md#obj-227) | La diferencia se suma al valor original de la liquidación anterior | `PR_CORREGIR_LIQUIDACION` | `VLRES_LQDCION` | L149-L164 |
| [OBJ-228](DETALLE_OBJETOS_BD.md#obj-228) | El recorrido de liquidaciones se detiene cuando el mensaje queda nulo | `PR_CORREGIR_LIQUIDACION` | - | L168-L170 |
| [OBJ-229](DETALLE_OBJETOS_BD.md#obj-229) | Se seleccionan siniestros vigentes de la solicitud con arrendamiento en estado 01 | `SUSPENSION_PAGOS_RETIRO` | `AVSOS_SNSTROS` | L8-L19 |
| [OBJ-230](DETALLE_OBJETOS_BD.md#obj-230) | Un siniestro que no es nuevo pasa a estado de pago 04 al retirar el seguro | `SUSPENSION_PAGOS_RETIRO` | `AVSOS_SNSTROS` | L33-L45 |
| [OBJ-231](DETALLE_OBJETOS_BD.md#obj-231) | Si falla el cambio de estado de pago se informa error y el proceso continúa | `SUSPENSION_PAGOS_RETIRO` | `AVSOS_SNSTROS` | L41-L44 |
| [OBJ-232](DETALLE_OBJETOS_BD.md#obj-232) | Cada siniestro seleccionado queda suspendido por retiro del seguro con código 21 | `SUSPENSION_PAGOS_RETIRO` | `SSPNSNES_SNSTROS` | L47-L62 |
| [OBJ-233](DETALLE_OBJETOS_BD.md#obj-233) | Si la suspensión por retiro ya existe, se actualizan su usuario y fechas | `SUSPENSION_PAGOS_RETIRO` | `SSPNSNES_SNSTROS` | L64-L77 |
| [OBJ-234](DETALLE_OBJETOS_BD.md#obj-234) | Los fallos al registrar la suspensión se informan sin detener el proceso | `SUSPENSION_PAGOS_RETIRO` | `SSPNSNES_SNSTROS` | L60-L80 |
| [OBJ-235](DETALLE_OBJETOS_BD.md#obj-235) | Solo se ajustan amparos 01 del ramo 12, clase de póliza 00 y tasa 3.3 | `TASAS` | `RSGOS_VGNTES_AMPRO` | L12-L24 |
| [OBJ-236](DETALLE_OBJETOS_BD.md#obj-236) | Se omiten riesgos con vigencia desde entre septiembre de 2000 y junio de 2001 | `TASAS` | `RSGOS_VGNTES_AMPRO` | L43-L43 |
| [OBJ-237](DETALLE_OBJETOS_BD.md#obj-237) | La tasa pasa a 3.5 y se recalculan la prima neta y la prima anual | `TASAS` | `RSGOS_VGNTES_AMPRO` | L45-L56 |
| [OBJ-238](DETALLE_OBJETOS_BD.md#obj-238) | Cada riesgo ajustado se confirma y los fallos solo se muestran como mensaje | `TASAS` | `RSGOS_VGNTES_AMPRO` | L57-L64 |
| [OBJ-239](DETALLE_OBJETOS_BD.md#obj-239) | Solo se revisan liquidaciones de la solicitud y fecha de mora en estado 01 con origen N | `VERIFICAR_FACTURA_N` | `LQDCNES_DTLLE` | L17-L28 |
| [OBJ-240](DETALLE_OBJETOS_BD.md#obj-240) | La marca de existencia de factura pasa de N a S si hay liquidaciones que cumplen | `VERIFICAR_FACTURA_N` | `DDAS_PLZAS` | L39-L51 |
| [OBJ-241](DETALLE_OBJETOS_BD.md#obj-241) | Por cada liquidación se registra una deuda de cesión de póliza de tipo C | `VERIFICAR_FACTURA_N` | `DDAS_PLZAS` | L46-L54 |
| [OBJ-242](DETALLE_OBJETOS_BD.md#obj-242) | Un error al registrar la deuda de cesión de póliza se rechaza con el error 20501 | `VERIFICAR_FACTURA_N` | `DDAS_PLZAS` | L55-L57 |
| [OBJ-243](DETALLE_OBJETOS_BD.md#obj-243) | El tipo de movimiento y el motivo se extraen del campo de deuda, con tipo UP por defecto | `ACTUALIZA_PGO` | `SLCTDES_ESTDIOS` | L17-L18 |
| [OBJ-244](DETALLE_OBJETOS_BD.md#obj-244) | Un estudio nuevo de tipo NV genera auditoría con sus valores, descuento, usuario y motivo | `ACTUALIZA_PGO` | `AUDTRIAS_SLCTDES` | L20-L24 |
| [OBJ-245](DETALLE_OBJETOS_BD.md#obj-245) | Un estudio nuevo de otro tipo genera auditoría tipo CI con estudio y descuento en cero | `ACTUALIZA_PGO` | `AUDTRIAS_SLCTDES` | L25-L29 |
| [OBJ-246](DETALLE_OBJETOS_BD.md#obj-246) | Al cambiar canon, cuota, estudio, descuento, póliza, UAR o estrategia se audita la diferencia | `ACTUALIZA_PGO` | `AUDTRIAS_SLCTDES` | L30-L41 |
| [OBJ-247](DETALLE_OBJETOS_BD.md#obj-247) | Al borrar un estudio se audita con tipo BR y los valores antiguos de la fila | `ACTUALIZA_PGO` | `AUDTRIAS_SLCTDES` | L42-L46 |
| [OBJ-248](DETALLE_OBJETOS_BD.md#obj-248) | El estudio queda con deuda S si el saldo por pagar es positivo y N si es cero o negativo | `ACTUALIZA_PGO` | `SLCTDES_ESTDIOS` | L47-L57 |
| [OBJ-249](DETALLE_OBJETOS_BD.md#obj-249) | Cualquier error en la actualización del pago del estudio se rechaza con el error 20101 | `ACTUALIZA_PGO` | `SLCTDES_ESTDIOS` | L58-L60 |
| [OBJ-250](DETALLE_OBJETOS_BD.md#obj-250) | Cada cambio de tasa de un amparo se audita con valores anteriores, usuario y fecha | `ADT_TASAS` | `ADTRIA_CMBIO_TSA` | L16-L21 |
| [OBJ-251](DETALLE_OBJETOS_BD.md#obj-251) | Si falla la auditoría del cambio de tasas se cancela la actualización con error 20101 | `ADT_TASAS` | `ADTRIA_CMBIO_TSA` | L22-L24 |
| [OBJ-252](DETALLE_OBJETOS_BD.md#obj-252) | Un siniestro solo se anula si su estado de pago es 02 | `ANULA_SINIESTRO` | `AVSOS_SNSTROS` | L16-L21 |
| [OBJ-253](DETALLE_OBJETOS_BD.md#obj-253) | Un siniestro anulado no se puede reactivar ni cambiar a otro estado | `ANULA_SINIESTRO` | `AVSOS_SNSTROS` | L22-L24 |
| [OBJ-254](DETALLE_OBJETOS_BD.md#obj-254) | No se permite borrar el detalle de una liquidación que ya está terminada | `AUD_BRRDO` | - | L14-L16 |
| [OBJ-255](DETALLE_OBJETOS_BD.md#obj-255) | Cada cambio de estado de siniestro o de pago registra los estados anteriores, usuario y fecha | `AUT_ESTDOS` | `ESTDOS_SNSTROS` | L21-L33 |
| [OBJ-256](DETALLE_OBJETOS_BD.md#obj-256) | Si falla el registro del historial de estados se rechaza la operación sobre el siniestro | `AUT_ESTDOS` | `ESTDOS_SNSTROS` | L25-L32 |
| [OBJ-257](DETALLE_OBJETOS_BD.md#obj-257) | Todo siniestro nuevo se crea con clasificación de caso 1 y la fecha actual | `AUT_ESTDOS` | `AVSOS_SNSTROS` | L35-L38 |
| [OBJ-258](DETALLE_OBJETOS_BD.md#obj-258) | Al actualizar o borrar un valor de deuda se guarda la imagen anterior con usuario y fecha | `B_VLRES_DDAS` | `VLRES_DDAS_IMG` | L13-L23 |
| [OBJ-259](DETALLE_OBJETOS_BD.md#obj-259) | Al sincronizar un siniestro, un valor nuevo nulo se reemplaza por el valor anterior | `CO532_TR_SINCRONIZA_SINIESTRO` | `AVSOS_SNSTROS` | L30-L52 |
| [OBJ-260](DETALLE_OBJETOS_BD.md#obj-260) | Un siniestro con estado distinto de vigente se sincroniza con SAI y se audita como ok | `CO532_TR_SINCRONIZA_SINIESTRO` | `CO532_AUD_DIST` | L53-L72 |
| [OBJ-261](DETALLE_OBJETOS_BD.md#obj-261) | Un error al sincronizar el siniestro se audita con su mensaje y no se propaga | `CO532_TR_SINCRONIZA_SINIESTRO` | `CO532_AUD_DIST` | L74-L92 |
| [OBJ-262](DETALLE_OBJETOS_BD.md#obj-262) | Al cambiar la póliza del siniestro se actualizan los datos de la deuda del cliente | `TRG_ACTUALIZA_ESTADO` | `PLZAS`, `DEUDAS_CLIENTES` | L33-L53 |
| [OBJ-263](DETALLE_OBJETOS_BD.md#obj-263) | Si la deuda del cliente no se actualiza por cambio de póliza se registra inconsistencia | `TRG_ACTUALIZA_ESTADO` | `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS` | L49-L52 |
| [OBJ-264](DETALLE_OBJETOS_BD.md#obj-264) | Al cambiar el estado del siniestro se replica en la deuda del cliente o se registra inconsistencia | `TRG_ACTUALIZA_ESTADO` | `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS` | L55-L66 |
| [OBJ-265](DETALLE_OBJETOS_BD.md#obj-265) | Al cambiar el estado de pago se replica en la deuda del cliente o se registra inconsistencia | `TRG_ACTUALIZA_ESTADO` | `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS` | L68-L79 |
| [OBJ-266](DETALLE_OBJETOS_BD.md#obj-266) | Al anular un siniestro que estaba en estado 01 se termina su alistamiento en jurídico | `TRG_ACTUALIZA_ESTADO` | `INCONSISTENCIAS_DEUDAS` | L83-L100 |
| [OBJ-267](DETALLE_OBJETOS_BD.md#obj-267) | Al anular un siniestro en estado 01 se retira el caso de los casos a cobrar | `TRG_ACTUALIZA_ESTADO` | `DETALLE_CASOS_COBRAR` | L114-L122 |
| [OBJ-268](DETALLE_OBJETOS_BD.md#obj-268) | Un siniestro desistido o en estado 03 se retira de los casos a cobrar | `TRG_ACTUALIZA_ESTADO` | `DETALLE_CASOS_COBRAR` | L126-L157 |
| [OBJ-269](DETALLE_OBJETOS_BD.md#obj-269) | Al trasladar un caso de cobranza a jurídica se retira de los casos a cobrar | `TRG_ACTUALIZA_ESTADO` | `DETALLE_CASOS_COBRAR` | L161-L177 |
| [OBJ-270](DETALLE_OBJETOS_BD.md#obj-270) | Una solicitud nueva de cambio de inquilino genera una novedad RI pendiente | `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `AEW_SINC_NVDDES_SAI` | L10-L24 |
| [OBJ-271](DETALLE_OBJETOS_BD.md#obj-271) | Una solicitud nueva no RI y no creada por análisis web genera una novedad GRL pendiente | `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `AEW_SINC_NVDDES_SAI` | L27-L41 |
| [OBJ-272](DETALLE_OBJETOS_BD.md#obj-272) | Cambiar el destino o el tipo del inmueble genera una novedad CTI pendiente | `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `AEW_SINC_NVDDES_SAI` | L48-L63 |
| [OBJ-273](DETALLE_OBJETOS_BD.md#obj-273) | Actualizar una solicitud AC, AD, RC, RE, TS o AV genera una novedad del mismo tipo | `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `AEW_SINC_NVDDES_SAI` | L66-L83 |
| [OBJ-274](DETALLE_OBJETOS_BD.md#obj-274) | Los errores al generar novedades de solicitudes se ignoran y la operación continúa | `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `AEW_SINC_NVDDES_SAI` | L85-L87 |
| [OBJ-275](DETALLE_OBJETOS_BD.md#obj-275) | La operación auditada de límites se clasifica como actualización o borrado | `TRG_AUD_LIMITES` | `DTLLE_CNTRLES` | L23-L27 |
| [OBJ-276](DETALLE_OBJETOS_BD.md#obj-276) | Todo cambio o borrado de límites de riesgo registra una cabecera de auditoría | `TRG_AUD_LIMITES` | `ADTRIA_CNTRLES` | L29-L40 |
| [OBJ-277](DETALLE_OBJETOS_BD.md#obj-277) | Todo cambio o borrado de límites de indemnización registra el detalle con valor nuevo y anterior | `TRG_AUD_LIMITES` | `DTLLE_CNTRLES` | L42-L49 |
| [OBJ-278](DETALLE_OBJETOS_BD.md#obj-278) | El aumento de hogar solo aplica si el concepto es 01 y el amparo tiene tarifa externa | `TRG_AUMENTO_HOGAR` | `AMPROS_PRDCTO` | L33-L42 |
| [OBJ-279](DETALLE_OBJETOS_BD.md#obj-279) | El aumento de hogar sigue solo si el seguro está vigente y el valor asegurado cambió | `TRG_AUMENTO_HOGAR` | `AMPROS_PRDCTO` | L43-L47 |
| [OBJ-280](DETALLE_OBJETOS_BD.md#obj-280) | Para el aumento de hogar se toman la sucursal y la compañía de la póliza | `TRG_AUMENTO_HOGAR` | `PLZAS` | L48-L52 |
| [OBJ-281](DETALLE_OBJETOS_BD.md#obj-281) | Sin fecha de ingreso al seguro del ítem se rechaza el aumento de hogar | `TRG_AUMENTO_HOGAR` | - | L56-L59 |
| [OBJ-282](DETALLE_OBJETOS_BD.md#obj-282) | El aumento de hogar se rechaza si el cálculo con el valor asegurado devuelve un mensaje | `TRG_AUMENTO_HOGAR` | `AMPROS_PRDCTO`, `PLZAS` | L60-L90 |
| [OBJ-283](DETALLE_OBJETOS_BD.md#obj-283) | Los fallos al calcular valor asegurado, fechas o consultar la póliza se informan con error propio | `TRG_AUMENTO_HOGAR` | `PLZAS` | L91-L109 |
| [OBJ-284](DETALLE_OBJETOS_BD.md#obj-284) | Un siniestro nuevo o modificado se registra para el CRM si aún no estaba migrado | `TRG_AVSOS_SNSTROS_CRM` | `MIG_AVSOS_SNSTROS` | L21-L33 |
| [OBJ-285](DETALLE_OBJETOS_BD.md#obj-285) | Al crear un siniestro se deja un movimiento de inserción pendiente para el CRM | `TRG_AVSOS_SNSTROS_CRM` | `MIG_MOVIMIENTOS_CRM` | L49-L51 |
| [OBJ-286](DETALLE_OBJETOS_BD.md#obj-286) | Al modificar un siniestro se deja un movimiento de actualización pendiente para el CRM | `TRG_AVSOS_SNSTROS_CRM` | `MIG_MOVIMIENTOS_CRM` | L52-L54 |
| [OBJ-287](DETALLE_OBJETOS_BD.md#obj-287) | Un siniestro borrado sin código en el CRM elimina su registro de migración y movimientos | `TRG_AVSOS_SNSTROS_CRM` | `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM` | L55-L67 |
| [OBJ-288](DETALLE_OBJETOS_BD.md#obj-288) | Con el registro de novedades activo no se aceptan valores negativos en las solicitudes | `TRG_BIU_RSGOS_VGNTES_AVLOR_RVA` | `CG_REF_CODES` | L17-L30 |
| [OBJ-289](DETALLE_OBJETOS_BD.md#obj-289) | El cambio de fecha de inicio del contrato se replica en la deuda del cliente | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L30-L44 |
| [OBJ-290](DETALLE_OBJETOS_BD.md#obj-290) | El cambio del tipo de incremento del contrato se replica como incremento pactado en la deuda | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L46-L60 |
| [OBJ-291](DETALLE_OBJETOS_BD.md#obj-291) | El cambio del monto de incremento se replica como incremento pactado de la cuota en la deuda | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L62-L76 |
| [OBJ-292](DETALLE_OBJETOS_BD.md#obj-292) | El cambio del canon inicial se replica como valor de cuota inicial en la deuda | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L78-L92 |
| [OBJ-293](DETALLE_OBJETOS_BD.md#obj-293) | El cambio de la administración inicial se replica como valor de administración en la deuda | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L94-L108 |
| [OBJ-294](DETALLE_OBJETOS_BD.md#obj-294) | El cambio del periodo inicial se replica como término inicial del contrato en la deuda | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L110-L123 |
| [OBJ-295](DETALLE_OBJETOS_BD.md#obj-295) | El cambio del tipo de incremento de administración se replica en la deuda del cliente | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L125-L139 |
| [OBJ-296](DETALLE_OBJETOS_BD.md#obj-296) | El cambio del porcentaje de incremento de administración se replica en la deuda del cliente | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L141-L155 |
| [OBJ-297](DETALLE_OBJETOS_BD.md#obj-297) | Si falla la actualización de la deuda se registra la inconsistencia y se rechaza la operación | `TRG_CNTRTOS_DEUDAS` | `DEUDAS_CLIENTES` | L36-L43 |
| [OBJ-298](DETALLE_OBJETOS_BD.md#obj-298) | Una cesión de póliza nueva o modificada se registra para el CRM si aún no estaba migrada | `TRG_CSNES_PLZAS_CRM` | `MIG_CSNES_PLZAS` | L21-L35 |
| [OBJ-299](DETALLE_OBJETOS_BD.md#obj-299) | Al borrar una cesión de póliza se consulta si ya tiene código del CRM | `TRG_CSNES_PLZAS_CRM` | `MIG_CSNES_PLZAS` | L36-L49 |
| [OBJ-300](DETALLE_OBJETOS_BD.md#obj-300) | Una cesión de póliza sin identificador de migración toma el consecutivo del movimiento | `TRG_CSNES_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L51-L53 |
| [OBJ-301](DETALLE_OBJETOS_BD.md#obj-301) | Al crear una cesión de póliza se deja un movimiento de inserción pendiente para el CRM | `TRG_CSNES_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L54-L56 |
| [OBJ-302](DETALLE_OBJETOS_BD.md#obj-302) | Al modificar una cesión de póliza se deja un movimiento de actualización pendiente al CRM | `TRG_CSNES_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L57-L59 |
| [OBJ-303](DETALLE_OBJETOS_BD.md#obj-303) | Una cesión de póliza borrada que ya tiene código del CRM no genera movimiento | `TRG_CSNES_PLZAS_CRM` | - | L61-L64 |
| [OBJ-304](DETALLE_OBJETOS_BD.md#obj-304) | Una cesión de póliza borrada sin código del CRM elimina su registro y movimientos pendientes | `TRG_CSNES_PLZAS_CRM` | `MIG_CSNES_PLZAS`, `MIG_MOVIMIENTOS_CRM` | L65-L73 |
| [OBJ-305](DETALLE_OBJETOS_BD.md#obj-305) | Cada registro histórico del contrato recibe un consecutivo propio | `TRG_DATOS_CONTRATO` | `DATOS_CONTRATOS_HISTORICO` | L22-L24 |
| [OBJ-306](DETALLE_OBJETOS_BD.md#obj-306) | El histórico del contrato distingue si el cambio fue una actualización o un borrado | `TRG_DATOS_CONTRATO` | `DATOS_CONTRATOS_HISTORICO` | L26-L30 |
| [OBJ-307](DETALLE_OBJETOS_BD.md#obj-307) | Antes de cambiar o borrar un contrato se guarda su versión anterior en el histórico | `TRG_DATOS_CONTRATO` | `DATOS_CONTRATOS_HISTORICO` | L32-L57 |
| [OBJ-308](DETALLE_OBJETOS_BD.md#obj-308) | Si falla el registro del histórico del contrato se aborta la operación | `TRG_DATOS_CONTRATO` | `DATOS_CONTRATOS_HISTORICO` | L59-L61 |
| [OBJ-309](DETALLE_OBJETOS_BD.md#obj-309) | Cada cambio en una demanda de arrendatario recibe un consecutivo de movimiento | `TRG_DDAS_ARRNDTRIOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L22-L22 |
| [OBJ-310](DETALLE_OBJETOS_BD.md#obj-310) | El cambio en una demanda de arrendatario se clasifica como actualización o borrado | `TRG_DDAS_ARRNDTRIOS_CRM` | `MIG_DDAS_ARRNDTRIOS`, `MIG_MOVIMIENTOS_CRM` | L23-L27 |
| [OBJ-311](DETALLE_OBJETOS_BD.md#obj-311) | Los datos anteriores de la demanda de arrendatario se guardan en la tabla de migración | `TRG_DDAS_ARRNDTRIOS_CRM` | `MIG_DDAS_ARRNDTRIOS` | L29-L31 |
| [OBJ-312](DETALLE_OBJETOS_BD.md#obj-312) | Cada cambio en demandas de arrendatarios genera un movimiento para el CRM | `TRG_DDAS_ARRNDTRIOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L33-L34 |
| [OBJ-313](DETALLE_OBJETOS_BD.md#obj-313) | Los fallos del registro de migración de arrendatarios se ignoran sin detener la operación | `TRG_DDAS_ARRNDTRIOS_CRM` | `MIG_DDAS_ARRNDTRIOS`, `MIG_MOVIMIENTOS_CRM` | L36-L37 |
| [OBJ-314](DETALLE_OBJETOS_BD.md#obj-314) | Cada cambio en una demanda de póliza recibe un consecutivo de movimiento | `TRG_DDAS_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L20-L20 |
| [OBJ-315](DETALLE_OBJETOS_BD.md#obj-315) | Una demanda de póliza nueva o modificada se registra para el CRM si no estaba migrada | `TRG_DDAS_PLZAS_CRM` | `MIG_DDAS_PLZAS` | L21-L35 |
| [OBJ-316](DETALLE_OBJETOS_BD.md#obj-316) | Al borrar una demanda de póliza se consulta si ya tiene código del CRM | `TRG_DDAS_PLZAS_CRM` | `MIG_DDAS_PLZAS` | L36-L50 |
| [OBJ-317](DETALLE_OBJETOS_BD.md#obj-317) | Una demanda de póliza sin identificador de migración toma el consecutivo del movimiento | `TRG_DDAS_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L51-L53 |
| [OBJ-318](DETALLE_OBJETOS_BD.md#obj-318) | Al crear o modificar una demanda de póliza se deja un movimiento pendiente para el CRM | `TRG_DDAS_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L54-L59 |
| [OBJ-319](DETALLE_OBJETOS_BD.md#obj-319) | Una demanda de póliza borrada sin código del CRM elimina su registro y movimientos pendientes | `TRG_DDAS_PLZAS_CRM` | `MIG_DDAS_PLZAS`, `MIG_MOVIMIENTOS_CRM` | L60-L75 |
| [OBJ-320](DETALLE_OBJETOS_BD.md#obj-320) | El cambio de destino del inmueble queda registrado en una auditoría de tipo CD | `TRG_DESTINO_TIPO` | `AUDTRIAS_SLCTDES` | L13-L24 |
| [OBJ-321](DETALLE_OBJETOS_BD.md#obj-321) | Un cambio en el tipo de inmueble queda auditado con el motivo y el nuevo tipo | `TRG_DESTINO_TIPO` | `AUDTRIAS_SLCTDES` | L26-L37 |
| [OBJ-322](DETALLE_OBJETOS_BD.md#obj-322) | El histórico de casos marca 'A' si hubo actualización y 'D' si hubo borrado | `TRG_DETALLE_CASOS` | `HSTRCO_DETALLE_CASOS` | L17-L21 |
| [OBJ-323](DETALLE_OBJETOS_BD.md#obj-323) | Todo cambio o borrado de un caso guarda sus valores anteriores en el histórico | `TRG_DETALLE_CASOS` | `HSTRCO_DETALLE_CASOS` | L23-L40 |
| [OBJ-324](DETALLE_OBJETOS_BD.md#obj-324) | Las deudas de una obligación excluyen siniestros en estado 03, 04 o 06 | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L16-L30 |
| [OBJ-325](DETALLE_OBJETOS_BD.md#obj-325) | Al cambiar un amparo básico con concepto 01 se ajusta la cuota asegurada de la deuda | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L33-L46 |
| [OBJ-326](DETALLE_OBJETOS_BD.md#obj-326) | Al cambiar un amparo básico con otro concepto se ajusta la administración de la deuda | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L47-L60 |
| [OBJ-327](DETALLE_OBJETOS_BD.md#obj-327) | Al cambiar un amparo no básico se ajusta la cuota asegurada de la deuda coincidente | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L61-L76 |
| [OBJ-328](DETALLE_OBJETOS_BD.md#obj-328) | Al eliminar un amparo básico con concepto 01 la cuota asegurada de la deuda queda en 0 | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L78-L88 |
| [OBJ-329](DETALLE_OBJETOS_BD.md#obj-329) | Al eliminar un amparo básico con otro concepto la administración asegurada queda en 0 | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L89-L99 |
| [OBJ-330](DETALLE_OBJETOS_BD.md#obj-330) | Al eliminar un amparo no básico la cuota asegurada de la deuda coincidente queda en 0 | `TRG_DEUDA_VASGRDO` | `DEUDAS_CLIENTES` | L100-L112 |
| [OBJ-331](DETALLE_OBJETOS_BD.md#obj-331) | Un cambio de identificación del arrendatario principal se replica en las deudas del cliente | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES` | L23-L36 |
| [OBJ-332](DETALLE_OBJETOS_BD.md#obj-332) | El nuevo documento del arrendatario principal se aplica solo a los deudores principales | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES`, `DEUDORES`, `TIPOS_DEUDORES` | L38-L62 |
| [OBJ-333](DETALLE_OBJETOS_BD.md#obj-333) | El arrendatario tipo I propaga su nueva identificación si no se aplicó la rama principal | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES`, `DEUDORES`, `TIPOS_DEUDORES` | L65-L106 |
| [OBJ-334](DETALLE_OBJETOS_BD.md#obj-334) | El cambio de identificación de un codeudor solo actualiza al deudor que la tenía | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES`, `DEUDORES` | L108-L133 |
| [OBJ-335](DETALLE_OBJETOS_BD.md#obj-335) | Toda actualización de deudas y deudores registra el usuario y la fecha de modificación | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES`, `DEUDORES` | L26-L30 |
| [OBJ-336](DETALLE_OBJETOS_BD.md#obj-336) | Una falla al consultar o actualizar deudas y deudores rechaza la operación con código propio | `TRG_DEUDOR_DEUDAS` | `DEUDAS_CLIENTES`, `DEUDORES` | L33-L131 |
| [OBJ-337](DETALLE_OBJETOS_BD.md#obj-337) | El histórico de direcciones marca 'A' si hubo actualización y 'D' si hubo borrado | `TRG_DIRECCIONES` | `DIRECCIONES_HIS` | L19-L23 |
| [OBJ-338](DETALLE_OBJETOS_BD.md#obj-338) | Todo cambio o borrado de una dirección guarda sus valores anteriores en el histórico | `TRG_DIRECCIONES` | `DIRECCIONES_HIS` | L25-L29 |
| [OBJ-339](DETALLE_OBJETOS_BD.md#obj-339) | Si falla el histórico de direcciones se aborta la operación con el error -20550 | `TRG_DIRECCIONES` | `DIRECCIONES_HIS` | L30-L33 |
| [OBJ-340](DETALLE_OBJETOS_BD.md#obj-340) | Antes de insertar un certificado se verifica si ya existe uno con su fecha de producción | `TRG_DOBLE_CRTFCDO` | - | L11-L15 |
| [OBJ-341](DETALLE_OBJETOS_BD.md#obj-341) | No se registra un certificado si la póliza ya tiene otro con la misma fecha de producción | `TRG_DOBLE_CRTFCDO_AFT` | - | L18-L20 |
| [OBJ-342](DETALLE_OBJETOS_BD.md#obj-342) | Solo las direcciones de tipo R generan movimientos hacia el CRM | `TRG_DRCCNES_SNSTROS_RN` | `MIG_MOVIMIENTOS_CRM` | L27-L33 |
| [OBJ-343](DETALLE_OBJETOS_BD.md#obj-343) | Los avisos de siniestro de la solicitud de la dirección se ubican con su secuencia de migración | `TRG_DRCCNES_SNSTROS_RN` | `AVSOS_SNSTROS` | L16-L22 |
| [OBJ-344](DETALLE_OBJETOS_BD.md#obj-344) | Cada aviso de siniestro afectado por una dirección residencial genera un movimiento pendiente al CRM | `TRG_DRCCNES_SNSTROS_RN` | `MIG_MOVIMIENTOS_CRM`, `AVSOS_SNSTROS` | L28-L32 |
| [OBJ-345](DETALLE_OBJETOS_BD.md#obj-345) | Un fallo al registrar el movimiento de dirección no impide actualizarla | `TRG_DRCCNES_SNSTROS_RN` | - | L34-L36 |
| [OBJ-346](DETALLE_OBJETOS_BD.md#obj-346) | Un documento de siniestro nuevo se registra para envío al CRM si aún no estaba migrado | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_DTLLE_DCMNTOS_SNSTRO` | L21-L33 |
| [OBJ-347](DETALLE_OBJETOS_BD.md#obj-347) | Al borrar un documento de siniestro se consulta su código en el CRM | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_DTLLE_DCMNTOS_SNSTRO` | L34-L44 |
| [OBJ-348](DETALLE_OBJETOS_BD.md#obj-348) | Sin secuencia de migración previa se usa la secuencia nueva como identificador | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_MOVIMIENTOS_CRM` | L46-L48 |
| [OBJ-349](DETALLE_OBJETOS_BD.md#obj-349) | Un documento de siniestro insertado genera un movimiento de inserción pendiente al CRM | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_MOVIMIENTOS_CRM` | L49-L51 |
| [OBJ-350](DETALLE_OBJETOS_BD.md#obj-350) | Un documento de siniestro modificado genera un movimiento de actualización pendiente al CRM | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_MOVIMIENTOS_CRM` | L52-L54 |
| [OBJ-351](DETALLE_OBJETOS_BD.md#obj-351) | Borrar un documento ya registrado en el CRM no genera movimiento de borrado | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_MOVIMIENTOS_CRM` | L56-L59 |
| [OBJ-352](DETALLE_OBJETOS_BD.md#obj-352) | Borrar un documento sin código en el CRM elimina su migración y movimientos pendientes | `TRG_DTLLE_DCMNTOS_SNSTRO_CRM` | `MIG_DTLLE_DCMNTOS_SNSTRO`, `MIG_MOVIMIENTOS_CRM` | L60-L67 |
| [OBJ-353](DETALLE_OBJETOS_BD.md#obj-353) | Un cambio de cobrador o fecha de asignación del caso de cobro genera un movimiento al CRM | `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM` | L21-L28 |
| [OBJ-354](DETALLE_OBJETOS_BD.md#obj-354) | Si el siniestro no está migrado, el movimiento del caso de cobro se omite sin aviso | `TRG_DT_CSOS_CBRAR_SNSTROS_RN` | `MIG_MOVIMIENTOS_CRM` | L30-L32 |
| [OBJ-355](DETALLE_OBJETOS_BD.md#obj-355) | El histórico de documentos marca 'A' si hubo actualización y 'D' si hubo borrado | `TRG_HSTRCO_DTLLE_DCMNTOS` | `HSTRCO_DTLLE_DCMNTOS` | L18-L22 |
| [OBJ-356](DETALLE_OBJETOS_BD.md#obj-356) | Todo cambio o borrado de un documento de siniestro guarda sus valores anteriores | `TRG_HSTRCO_DTLLE_DCMNTOS` | `HSTRCO_DTLLE_DCMNTOS` | L24-L31 |
| [OBJ-357](DETALLE_OBJETOS_BD.md#obj-357) | El histórico de límites marca 'A' al actualizar y 'D' al borrar | `TRG_HSTRCO_LIMITES` | `HSTRCO_LMTES_IND` | L22-L26 |
| [OBJ-358](DETALLE_OBJETOS_BD.md#obj-358) | Todo cambio o borrado de un límite de indemnización guarda sus valores anteriores | `TRG_HSTRCO_LIMITES` | `HSTRCO_LMTES_IND` | L28-L38 |
| [OBJ-359](DETALLE_OBJETOS_BD.md#obj-359) | Si falla el histórico de límites de indemnización se rechaza la operación con -20500 | `TRG_HSTRCO_LIMITES` | `HSTRCO_LMTES_IND` | L40-L43 |
| [OBJ-360](DETALLE_OBJETOS_BD.md#obj-360) | Todo cambio o borrado de una suspensión de siniestro queda en el histórico con su operación | `TRG_HSTRCO_SSPNSNES` | `HSTRCO_SSPNSNES`, `SSPNSNES_SNSTROS` | L16-L26 |
| [OBJ-361](DETALLE_OBJETOS_BD.md#obj-361) | Cualquier error al registrar el histórico de suspensiones se reporta como error -20101 | `TRG_HSTRCO_SSPNSNES` | `HSTRCO_SSPNSNES` | L28-L31 |
| [OBJ-362](DETALLE_OBJETOS_BD.md#obj-362) | Al guardar un arrendatario se consulta el tipo de solicitud y la póliza de su solicitud | `TRG_INDUCCIONES_DDAS` | `SLCTDES_ESTDIOS` | L21-L25 |
| [OBJ-363](DETALLE_OBJETOS_BD.md#obj-363) | Con solicitud encontrada se registra una novedad de tipo 04 para el arrendatario | `TRG_INDUCCIONES_DDAS` | `NVDDES_DTCRDTO` | L28-L33 |
| [OBJ-364](DETALLE_OBJETOS_BD.md#obj-364) | Si la novedad del arrendatario ya existe, se omite y la operación continúa | `TRG_INDUCCIONES_DDAS` | `NVDDES_DTCRDTO` | L35-L36 |
| [OBJ-365](DETALLE_OBJETOS_BD.md#obj-365) | Si no se encuentra la solicitud del arrendatario, no se registra novedad y se continúa | `TRG_INDUCCIONES_DDAS` | `SLCTDES_ESTDIOS` | L42-L43 |
| [OBJ-366](DETALLE_OBJETOS_BD.md#obj-366) | Otro error al registrar la novedad del arrendatario rechaza la operación con error -20501 | `TRG_INDUCCIONES_DDAS` | `NVDDES_DTCRDTO`, `SLCTDES_ESTDIOS` | L37-L45 |
| [OBJ-367](DETALLE_OBJETOS_BD.md#obj-367) | Un límite de riesgo que no está en la migración al CRM se crea con su secuencia | `TRG_LMTES_IND_RSGOS_CRM` | `MIG_LMTES_IND_RSGOS` | L21-L36 |
| [OBJ-368](DETALLE_OBJETOS_BD.md#obj-368) | El límite de riesgo ya migrado conserva su identificador; si es nuevo usa el del movimiento | `TRG_LMTES_IND_RSGOS_CRM` | `MIG_LMTES_IND_RSGOS` | L53-L55 |
| [OBJ-369](DETALLE_OBJETOS_BD.md#obj-369) | Insertar o actualizar un límite de riesgo deja un movimiento pendiente de envío al CRM | `TRG_LMTES_IND_RSGOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L56-L61 |
| [OBJ-370](DETALLE_OBJETOS_BD.md#obj-370) | Borrar un límite de riesgo ya enviado al CRM no genera movimiento de borrado | `TRG_LMTES_IND_RSGOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L62-L66 |
| [OBJ-371](DETALLE_OBJETOS_BD.md#obj-371) | Borrar un límite de riesgo nunca enviado al CRM elimina su registro y movimientos pendientes | `TRG_LMTES_IND_RSGOS_CRM` | `MIG_LMTES_IND_RSGOS`, `MIG_MOVIMIENTOS_CRM` | L67-L77 |
| [OBJ-372](DETALLE_OBJETOS_BD.md#obj-372) | Una liquidación sin registro de migración se crea con el número de siniestro de su solicitud | `TRG_LQDCNES_CRM` | `MIG_LQDCNES`, `AVSOS_SNSTROS` | L22-L47 |
| [OBJ-373](DETALLE_OBJETOS_BD.md#obj-373) | Si falla la creación de la liquidación en la migración, el error se ignora y se continúa | `TRG_LQDCNES_CRM` | `MIG_LQDCNES`, `AVSOS_SNSTROS` | L33-L46 |
| [OBJ-374](DETALLE_OBJETOS_BD.md#obj-374) | La liquidación ya migrada conserva su identificador; si es nueva usa el del movimiento | `TRG_LQDCNES_CRM` | `MIG_LQDCNES` | L62-L64 |
| [OBJ-375](DETALLE_OBJETOS_BD.md#obj-375) | Insertar o actualizar una liquidación deja un movimiento pendiente de envío al CRM | `TRG_LQDCNES_CRM` | `MIG_MOVIMIENTOS_CRM` | L66-L73 |
| [OBJ-376](DETALLE_OBJETOS_BD.md#obj-376) | Borrar una liquidación ya enviada al CRM no genera movimiento de borrado | `TRG_LQDCNES_CRM` | `MIG_MOVIMIENTOS_CRM` | L74-L78 |
| [OBJ-377](DETALLE_OBJETOS_BD.md#obj-377) | Borrar una liquidación nunca enviada al CRM elimina su registro y movimientos pendientes | `TRG_LQDCNES_CRM` | `MIG_LQDCNES`, `MIG_MOVIMIENTOS_CRM` | L79-L87 |
| [OBJ-378](DETALLE_OBJETOS_BD.md#obj-378) | Un detalle de liquidación sin registro de migración se crea con secuencia nueva y fecha actual | `TRG_LQDCNES_DTLLE_CRM` | `MIG_LQDCNES_DTLLE` | L20-L34 |
| [OBJ-379](DETALLE_OBJETOS_BD.md#obj-379) | Sin secuencia de migración previa, el detalle de liquidación usa la secuencia nueva | `TRG_LQDCNES_DTLLE_CRM` | `MIG_LQDCNES_DTLLE`, `MIG_MOVIMIENTOS_CRM` | L50-L52 |
| [OBJ-380](DETALLE_OBJETOS_BD.md#obj-380) | Insertar un detalle de liquidación registra un movimiento de inserción pendiente para el CRM | `TRG_LQDCNES_DTLLE_CRM` | `MIG_MOVIMIENTOS_CRM` | L53-L55 |
| [OBJ-381](DETALLE_OBJETOS_BD.md#obj-381) | Actualizar un detalle de liquidación registra un movimiento de actualización pendiente | `TRG_LQDCNES_DTLLE_CRM` | `MIG_MOVIMIENTOS_CRM` | L56-L58 |
| [OBJ-382](DETALLE_OBJETOS_BD.md#obj-382) | Borrar un detalle de liquidación nunca enviado al CRM elimina su registro y movimientos | `TRG_LQDCNES_DTLLE_CRM` | `MIG_LQDCNES_DTLLE`, `MIG_MOVIMIENTOS_CRM` | L59-L73 |
| [OBJ-383](DETALLE_OBJETOS_BD.md#obj-383) | El movimiento al CRM solo se genera si la liquidación tiene un concepto con cuenta activa | `TRG_LQDCNES_DTLLE_SNSTROS_RN` | `VLRES_LQDCION` | L23-L34 |
| [OBJ-384](DETALLE_OBJETOS_BD.md#obj-384) | Una liquidación con concepto de cuenta activa marca el siniestro como actualizado para el CRM | `TRG_LQDCNES_DTLLE_SNSTROS_RN` | `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM` | L35-L42 |
| [OBJ-385](DETALLE_OBJETOS_BD.md#obj-385) | Cualquier error al avisar el siniestro se ignora y no se registra el movimiento | `TRG_LQDCNES_DTLLE_SNSTROS_RN` | - | L45-L47 |
| [OBJ-386](DETALLE_OBJETOS_BD.md#obj-386) | Registrar una novedad de retiro informa el retiro del seguro a la interfaz jurídica | `TRG_NOV_CREAREGINOVEDAD` | `RSGOS_RCBOS_NVDAD` | L14-L22 |
| [OBJ-387](DETALLE_OBJETOS_BD.md#obj-387) | Eliminar una novedad de retiro informa su reversión a la interfaz jurídica | `TRG_NOV_CREAREGINOVEDAD` | `RSGOS_RCBOS_NVDAD` | L24-L32 |
| [OBJ-388](DETALLE_OBJETOS_BD.md#obj-388) | Registrar una novedad de cesión de contrato la informa a la interfaz jurídica | `TRG_NOV_CREAREGNOVEDAD` | `RSGOS_VGNTES_NVDDES` | L14-L22 |
| [OBJ-389](DETALLE_OBJETOS_BD.md#obj-389) | Eliminar una novedad de cesión de contrato la reversa en la interfaz jurídica | `TRG_NOV_CREAREGNOVEDAD` | `RSGOS_VGNTES_NVDDES` | L24-L33 |
| [OBJ-390](DETALLE_OBJETOS_BD.md#obj-390) | El control de novedades de reserva se dispara según el estado del siniestro y de su pago | `TRG_NVDES_MVNTOS_RESERVA` | `AVSOS_SNSTROS` | L26-L38 |
| [OBJ-391](DETALLE_OBJETOS_BD.md#obj-391) | Una póliza sin marca de pago anticipado no admite una forma de giro anticipada | `TRG_PLZAS_ANTCPDO` | - | L16-L20 |
| [OBJ-392](DETALLE_OBJETOS_BD.md#obj-392) | Una póliza con marca de pago anticipado exige una forma de giro anticipada | `TRG_PLZAS_ANTCPDO` | - | L21-L24 |
| [OBJ-393](DETALLE_OBJETOS_BD.md#obj-393) | Cambiar la marca de pago anticipado o la forma de giro repite la validación de coherencia | `TRG_PLZAS_ANTCPDO` | - | L25-L35 |
| [OBJ-394](DETALLE_OBJETOS_BD.md#obj-394) | No se cambia la forma de giro si tiene fechas de pago pendientes de cerrar | `TRG_PLZAS_ANTCPDO` | - | L37-L42 |
| [OBJ-395](DETALLE_OBJETOS_BD.md#obj-395) | Cada operación sobre una póliza toma un consecutivo nuevo como identificador del movimiento | `TRG_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L20-L20 |
| [OBJ-396](DETALLE_OBJETOS_BD.md#obj-396) | Una póliza que no está en la migración al CRM se registra con consecutivo y fecha actual | `TRG_PLZAS_CRM` | `MIG_PLZAS` | L21-L34 |
| [OBJ-397](DETALLE_OBJETOS_BD.md#obj-397) | Una póliza sin secuencia de migración previa usa el consecutivo del movimiento | `TRG_PLZAS_CRM` | `MIG_PLZAS`, `MIG_MOVIMIENTOS_CRM` | L49-L51 |
| [OBJ-398](DETALLE_OBJETOS_BD.md#obj-398) | Crear una póliza registra un movimiento de inserción pendiente para el CRM | `TRG_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L52-L54 |
| [OBJ-399](DETALLE_OBJETOS_BD.md#obj-399) | Modificar una póliza registra un movimiento de actualización pendiente para el CRM | `TRG_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L55-L57 |
| [OBJ-400](DETALLE_OBJETOS_BD.md#obj-400) | Borrar una póliza nunca enviada al CRM elimina su registro y movimientos pendientes | `TRG_PLZAS_CRM` | `MIG_PLZAS`, `MIG_MOVIMIENTOS_CRM` | L63-L71 |
| [OBJ-401](DETALLE_OBJETOS_BD.md#obj-401) | Al borrar una póliza ya registrada en el CRM no se genera movimiento de borrado | `TRG_PLZAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L59-L62 |
| [OBJ-402](DETALLE_OBJETOS_BD.md#obj-402) | Registra el cambio de facturación mensual o de estado de la póliza con su valor anterior | `TRG_PLZAS_FAC` | `ESTDOS_PLZAS` | L18-L23 |
| [OBJ-403](DETALLE_OBJETOS_BD.md#obj-403) | Guarda el histórico con los datos anteriores de la póliza en cada modificación | `TRG_PLZAS_FAC` | `HSTRCOS_PLZAS` | L57-L129 |
| [OBJ-404](DETALLE_OBJETOS_BD.md#obj-404) | Si falla el histórico de la póliza se aborta la modificación con error de auditoría | `TRG_PLZAS_FAC` | `HSTRCOS_PLZAS` | L130-L133 |
| [OBJ-405](DETALLE_OBJETOS_BD.md#obj-405) | Rechaza el registro de amparos si la póliza no existe | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `PLZAS` | L22-L34 |
| [OBJ-406](DETALLE_OBJETOS_BD.md#obj-406) | El registro auxiliar de amparos solo aplica a pólizas individuales | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `PLZAS` | L36-L36 |
| [OBJ-407](DETALLE_OBJETOS_BD.md#obj-407) | El movimiento de un amparo se toma del cargue SIMON pendiente de su solicitud | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `PLZAS` | L38-L79 |
| [OBJ-408](DETALLE_OBJETOS_BD.md#obj-408) | El movimiento del amparo define su ejecución: cancelación, modificación, rehabilitación o renovación | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `RSGOS_RCBOS_AMPRO_AUX_POL_IND` | L81-L89 |
| [OBJ-409](DETALLE_OBJETOS_BD.md#obj-409) | Los amparos de una rehabilitación no se registran en la tabla auxiliar | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `RSGOS_RCBOS_AMPRO_AUX_POL_IND` | L91-L91 |
| [OBJ-410](DETALLE_OBJETOS_BD.md#obj-410) | Un amparo nuevo se copia completo a la tabla auxiliar de amparos | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `RSGOS_RCBOS_AMPRO_AUX_POL_IND` | L93-L160 |
| [OBJ-411](DETALLE_OBJETOS_BD.md#obj-411) | Al actualizar un amparo se registra la diferencia de valores asegurados y primas | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `RSGOS_RCBOS_AMPRO_AUX_POL_IND` | L162-L229 |
| [OBJ-412](DETALLE_OBJETOS_BD.md#obj-412) | Si falla el registro auxiliar del amparo se rechaza la operación con error | `TRG_RGOS_RBOS_AMP_AUX_POL_IND` | `RSGOS_RCBOS_AMPRO_AUX_POL_IND` | L155-L160 |
| [OBJ-413](DETALLE_OBJETOS_BD.md#obj-413) | Rechaza el registro de valores de recibo si la póliza no existe | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `PLZAS` | L23-L35 |
| [OBJ-414](DETALLE_OBJETOS_BD.md#obj-414) | El registro auxiliar de valores de recibo solo aplica a pólizas individuales | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `PLZAS` | L37-L37 |
| [OBJ-415](DETALLE_OBJETOS_BD.md#obj-415) | El movimiento de un valor de recibo se toma del cargue SIMON pendiente de su solicitud | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `PLZAS` | L41-L82 |
| [OBJ-416](DETALLE_OBJETOS_BD.md#obj-416) | El movimiento del valor de recibo define si se cancela, modifica, rehabilita o renueva | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `RSGOS_RCBOS_AVLOR_AUX_POL_IND` | L84-L92 |
| [OBJ-417](DETALLE_OBJETOS_BD.md#obj-417) | Un valor de recibo nuevo se copia a la tabla auxiliar, salvo en rehabilitaciones | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `RSGOS_RCBOS_AVLOR_AUX_POL_IND` | L94-L133 |
| [OBJ-418](DETALLE_OBJETOS_BD.md#obj-418) | Si falla el registro auxiliar del valor de recibo se rechaza la operación con error | `TRG_RGOS_RBOS_AVLR_AUX_POL_IND` | `RSGOS_RCBOS_AVLOR_AUX_POL_IND` | L135-L140 |
| [OBJ-419](DETALLE_OBJETOS_BD.md#obj-419) | Rechaza el registro de identificaciones del recibo si la póliza no existe | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `PLZAS` | L23-L35 |
| [OBJ-420](DETALLE_OBJETOS_BD.md#obj-420) | El registro auxiliar de identificaciones solo aplica a pólizas individuales | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `PLZAS` | L37-L37 |
| [OBJ-421](DETALLE_OBJETOS_BD.md#obj-421) | El movimiento de una identificación se toma del cargue SIMON pendiente de su solicitud | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `PLZAS` | L39-L80 |
| [OBJ-422](DETALLE_OBJETOS_BD.md#obj-422) | El movimiento de la identificación define si se cancela, modifica, rehabilita o renueva | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `RSGOS_RCBOS_NITS_AUX_POL_IND` | L82-L90 |
| [OBJ-423](DETALLE_OBJETOS_BD.md#obj-423) | Una identificación nueva se copia a la tabla auxiliar, salvo en rehabilitaciones | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `RSGOS_RCBOS_NITS_AUX_POL_IND` | L92-L130 |
| [OBJ-424](DETALLE_OBJETOS_BD.md#obj-424) | Si falla el registro auxiliar de identificaciones se rechaza la operación con error | `TRG_RGOS_RBOS_NITS_AUX_POL_IND` | `RSGOS_RCBOS_NITS_AUX_POL_IND` | L125-L130 |
| [OBJ-425](DETALLE_OBJETOS_BD.md#obj-425) | Rechaza la novedad de recibo si la póliza no existe | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `PLZAS` | L25-L37 |
| [OBJ-426](DETALLE_OBJETOS_BD.md#obj-426) | La información auxiliar de novedades solo se genera para pólizas individuales | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `PLZAS` | L39-L255 |
| [OBJ-427](DETALLE_OBJETOS_BD.md#obj-427) | El movimiento de una novedad se toma del cargue SIMON pendiente, y sin él se rechaza | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | - | L41-L83 |
| [OBJ-428](DETALLE_OBJETOS_BD.md#obj-428) | El movimiento de la novedad define si se cancela, modifica, rehabilita o renueva | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | - | L85-L93 |
| [OBJ-429](DETALLE_OBJETOS_BD.md#obj-429) | Las novedades de una rehabilitación no se registran en la tabla auxiliar | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | - | L95-L253 |
| [OBJ-430](DETALLE_OBJETOS_BD.md#obj-430) | Una novedad nueva se copia con sus datos a la tabla auxiliar de novedades | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `RSGOS_RCBOS_NVDAD_AUX_POL_IND` | L97-L133 |
| [OBJ-431](DETALLE_OBJETOS_BD.md#obj-431) | Al actualizar una novedad se busca la última fecha de modificación previa de la póliza | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L159-L175 |
| [OBJ-432](DETALLE_OBJETOS_BD.md#obj-432) | Una cancelación sin modificación previa corrige el valor de la novedad auxiliar existente | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `RSGOS_RCBOS_NVDAD_AUX_POL_IND` | L177-L185 |
| [OBJ-433](DETALLE_OBJETOS_BD.md#obj-433) | Una modificación o cancelación posterior registra la diferencia de valor de la novedad | `TRG_RGOS_RBO_NVDAD_AUX_POL_IND` | `RSGOS_RCBOS_NVDAD_AUX_POL_IND` | L187-L225 |
| [OBJ-434](DETALLE_OBJETOS_BD.md#obj-434) | Rechaza la novedad de valor si la póliza no existe | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | `PLZAS` | L22-L34 |
| [OBJ-435](DETALLE_OBJETOS_BD.md#obj-435) | La información auxiliar de novedades de valor solo se genera para pólizas individuales | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | `PLZAS` | L36-L137 |
| [OBJ-436](DETALLE_OBJETOS_BD.md#obj-436) | El movimiento de una novedad de valor se toma del cargue SIMON pendiente, y sin él se rechaza | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | - | L40-L81 |
| [OBJ-437](DETALLE_OBJETOS_BD.md#obj-437) | El movimiento de la novedad de valor define si se cancela, modifica, rehabilita o renueva | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | - | L83-L91 |
| [OBJ-438](DETALLE_OBJETOS_BD.md#obj-438) | Una novedad de valor se copia a la tabla auxiliar, salvo en rehabilitaciones | `TRG_RGOS_RBO_NVLOR_AUX_POL_IND` | `RSGOS_RCBOS_NVLOR_AUX_POL_IND` | L93-L133 |
| [OBJ-439](DETALLE_OBJETOS_BD.md#obj-439) | Rechaza el histórico de valores del recibo si la póliza no existe, incluso al actualizar | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | `PLZAS` | L22-L34 |
| [OBJ-440](DETALLE_OBJETOS_BD.md#obj-440) | El histórico auxiliar de valores solo se genera al insertar y para pólizas individuales | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | `PLZAS` | L36-L132 |
| [OBJ-441](DETALLE_OBJETOS_BD.md#obj-441) | El tipo de movimiento del valor auxiliar se toma de la póliza SIMON pendiente de cargue | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | - | L40-L81 |
| [OBJ-442](DETALLE_OBJETOS_BD.md#obj-442) | El movimiento 4, 2, 5 o 3 del valor auxiliar se traduce a CAN, MDE, REH o REN | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | - | L83-L91 |
| [OBJ-443](DETALLE_OBJETOS_BD.md#obj-443) | Con un valor auxiliar nuevo se copia al histórico, salvo que sea rehabilitación | `TRG_RGOS_RBO_VLOR_AUX_POL_IND` | `RSGOS_RCBO_VLOR_AUX_POL_IND` | L93-L129 |
| [OBJ-444](DETALLE_OBJETOS_BD.md#obj-444) | El riesgo exige que la póliza exista, de lo contrario se rechaza por tipo no encontrado | `TRG_RGOS_RCBOS_AUX_POL_IND` | `PLZAS` | L22-L34 |
| [OBJ-445](DETALLE_OBJETOS_BD.md#obj-445) | El tratamiento de riesgos aplica solo a pólizas de tipo individual | `TRG_RGOS_RCBOS_AUX_POL_IND` | `PLZAS` | L36-L36 |
| [OBJ-446](DETALLE_OBJETOS_BD.md#obj-446) | El movimiento de un riesgo individual se toma de la póliza SIMON pendiente de cargue | `TRG_RGOS_RCBOS_AUX_POL_IND` | `PLZAS` | L38-L79 |
| [OBJ-447](DETALLE_OBJETOS_BD.md#obj-447) | El movimiento 4, 2, 5 o 3 del riesgo se traduce a CAN, MDE, REH o REN | `TRG_RGOS_RCBOS_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L81-L89 |
| [OBJ-448](DETALLE_OBJETOS_BD.md#obj-448) | Un riesgo individual nuevo se copia al auxiliar con su movimiento, incluida la rehabilitación | `TRG_RGOS_RCBOS_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L91-L153 |
| [OBJ-449](DETALLE_OBJETOS_BD.md#obj-449) | Al actualizar un riesgo en cancelación se registra la diferencia de valores y primas | `TRG_RGOS_RCBOS_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L159-L219 |
| [OBJ-450](DETALLE_OBJETOS_BD.md#obj-450) | Al actualizar un riesgo sin cancelación se reemplazan sus valores asegurados y primas | `TRG_RGOS_RCBOS_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L221-L243 |
| [OBJ-451](DETALLE_OBJETOS_BD.md#obj-451) | Si falla la copia del riesgo al auxiliar se rechaza la operación | `TRG_RGOS_RCBOS_AUX_POL_IND` | `RSGOS_RCBOS_AUX_POL_IND` | L148-L153 |
| [OBJ-452](DETALLE_OBJETOS_BD.md#obj-452) | Un contrato vigente sin registro de migración al CRM lo recibe al guardarse | `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | `MIG_RSGOS_VGNTES_CNTRTOS` | L21-L35 |
| [OBJ-453](DETALLE_OBJETOS_BD.md#obj-453) | Un contrato vigente nuevo genera un movimiento de inserción pendiente para el CRM | `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L54-L56 |
| [OBJ-454](DETALLE_OBJETOS_BD.md#obj-454) | Un contrato vigente modificado genera un movimiento de actualización para el CRM | `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | `MIG_MOVIMIENTOS_CRM` | L57-L59 |
| [OBJ-455](DETALLE_OBJETOS_BD.md#obj-455) | Al borrar un contrato aún no enviado al CRM se eliminan su migración y movimientos pendientes | `TRG_RSGOS_VGNTES_CNTRTOS_CRM` | `MIG_RSGOS_VGNTES_CNTRTOS`, `MIG_MOVIMIENTOS_CRM` | L36-L74 |
| [OBJ-456](DETALLE_OBJETOS_BD.md#obj-456) | El valor base índice del amparo toma el valor fijo de la tarifa cuando esta es por valor | `TRG_RVA_ASIS` | `TRFA_AMPROS_PRDCTO` | L18-L31 |
| [OBJ-457](DETALLE_OBJETOS_BD.md#obj-457) | Sin tarifa para el amparo, el valor base índice se deja sin cambios | `TRG_RVA_ASIS` | `TRFA_AMPROS_PRDCTO` | L33-L35 |
| [OBJ-458](DETALLE_OBJETOS_BD.md#obj-458) | Las fechas de inicio del contrato y de la cuota no pueden ser posteriores a hoy | `TRG_RVC_FECHA` | `RSGOS_VGNTES_CNTRTOS` | L15-L18 |
| [OBJ-459](DETALLE_OBJETOS_BD.md#obj-459) | Cada inconsistencia de deuda recibe su secuencia consecutiva al crearse | `TRG_SECUENCIA_INCONSISTENCIAS` | `INCONSISTENCIAS_DEUDAS` | L16-L19 |
| [OBJ-460](DETALLE_OBJETOS_BD.md#obj-460) | Una inconsistencia de deuda nueva queda auditada con usuario y fecha de creación | `TRG_SECUENCIA_INCONSISTENCIAS` | `INCONSISTENCIAS_DEUDAS` | L21-L22 |
| [OBJ-461](DETALLE_OBJETOS_BD.md#obj-461) | Una suspensión de siniestro sin registro de migración lo recibe al guardarse | `TRG_SSPNSNES_SNSTROS_CRM` | `MIG_SSPNSNES_SNSTROS` | L21-L35 |
| [OBJ-462](DETALLE_OBJETOS_BD.md#obj-462) | Una suspensión de siniestro nueva genera un movimiento de inserción pendiente para el CRM | `TRG_SSPNSNES_SNSTROS_CRM` | `MIG_MOVIMIENTOS_CRM` | L53-L55 |
| [OBJ-463](DETALLE_OBJETOS_BD.md#obj-463) | Una suspensión de siniestro modificada genera un movimiento de actualización para el CRM | `TRG_SSPNSNES_SNSTROS_CRM` | `MIG_MOVIMIENTOS_CRM` | L56-L58 |
| [OBJ-464](DETALLE_OBJETOS_BD.md#obj-464) | Al borrar una suspensión no enviada al CRM se eliminan su migración y movimientos pendientes | `TRG_SSPNSNES_SNSTROS_CRM` | `MIG_SSPNSNES_SNSTROS`, `MIG_MOVIMIENTOS_CRM` | L36-L73 |
| [OBJ-465](DETALLE_OBJETOS_BD.md#obj-465) | Los conceptos de deuda se generan solo si el siniestro queda en estado 04 y no existen | `TRG_VALDA_VLD` | `VLRES_DDAS` | L17-L24 |
| [OBJ-466](DETALLE_OBJETOS_BD.md#obj-466) | Al generar conceptos de deuda se crea uno por cada valor del siniestro | `TRG_VALDA_VLD` | `VLRES_DDAS`, `VLRES_SNSTROS` | L25-L30 |
| [OBJ-467](DETALLE_OBJETOS_BD.md#obj-467) | Si no se genera ningún concepto de deuda para el siniestro se rechaza la operación | `TRG_VALDA_VLD` | `VLRES_DDAS` | L31-L33 |
| [OBJ-468](DETALLE_OBJETOS_BD.md#obj-468) | La fecha de ingreso de un reintegro debe ser la de hoy | `TRG_VALIDA_DDPLZAS` | `DDAS_PLZAS` | L13-L15 |
| [OBJ-469](DETALLE_OBJETOS_BD.md#obj-469) | Un error de objeto inexistente en deudas de clientes se notifica por correo | `TRG_VALIDA_ERROR_DEUDA` | `INCONSISTENCIAS_DEUDAS` | L15-L19 |
| [OBJ-470](DETALLE_OBJETOS_BD.md#obj-470) | Si la búsqueda del periodo devuelve un mensaje, se rechaza la operación | `TRG_VALIDA_FECHA` | - | L21-L24 |
| [OBJ-471](DETALLE_OBJETOS_BD.md#obj-471) | La fecha de mora y el periodo se toman del dato nuevo o del anterior según la operación | `TRG_VALIDA_FECHA` | - | L27-L33 |
| [OBJ-472](DETALLE_OBJETOS_BD.md#obj-472) | La menor fecha de pago de la liquidación se busca con el dato nuevo y luego con el anterior | `TRG_VALIDA_FECHA` | `LQDCNES` | L36-L58 |
| [OBJ-473](DETALLE_OBJETOS_BD.md#obj-473) | La fecha hasta no puede superar el último día del mes de la menor fecha de pago | `TRG_VALIDA_FECHA` | `LQDCNES` | L60-L68 |
| [OBJ-474](DETALLE_OBJETOS_BD.md#obj-474) | Si cambia el concepto o el amparo de una deuda, se replica en su migración al CRM | `TRG_VLRES_DDAS_CRM` | `MIG_VLRES_DDAS` | L22-L34 |
| [OBJ-475](DETALLE_OBJETOS_BD.md#obj-475) | Una deuda sin registro de migración lo recibe al guardarse | `TRG_VLRES_DDAS_CRM` | `MIG_VLRES_DDAS` | L35-L50 |
| [OBJ-476](DETALLE_OBJETOS_BD.md#obj-476) | Una deuda nueva o modificada genera su movimiento pendiente para el CRM | `TRG_VLRES_DDAS_CRM` | `MIG_MOVIMIENTOS_CRM` | L69-L74 |
| [OBJ-477](DETALLE_OBJETOS_BD.md#obj-477) | Al borrar una deuda no enviada al CRM se eliminan su migración y movimientos pendientes | `TRG_VLRES_DDAS_CRM` | `MIG_VLRES_DDAS`, `MIG_MOVIMIENTOS_CRM` | L51-L90 |
| [OBJ-478](DETALLE_OBJETOS_BD.md#obj-478) | Un valor de liquidación sin registro de migración lo recibe al guardarse | `TRG_VLRES_LQDCION_CRM` | `MIG_VLRES_LQDCION` | L20-L37 |
| [OBJ-479](DETALLE_OBJETOS_BD.md#obj-479) | Un valor de liquidación nuevo o modificado genera su movimiento pendiente para el CRM | `TRG_VLRES_LQDCION_CRM` | `MIG_MOVIMIENTOS_CRM` | L59-L64 |
| [OBJ-480](DETALLE_OBJETOS_BD.md#obj-480) | Al borrar un valor de liquidación no enviado al CRM se eliminan su migración y movimientos | `TRG_VLRES_LQDCION_CRM` | `MIG_VLRES_LQDCION`, `MIG_MOVIMIENTOS_CRM` | L38-L83 |
| [OBJ-481](DETALLE_OBJETOS_BD.md#obj-481) | Un valor negativo de ciertos orígenes exige detalle de liquidación y siniestro, o se rechaza | `TRI_ACT_DDAS` | `LQDCNES_DTLLE` | L33-L54 |
| [OBJ-482](DETALLE_OBJETOS_BD.md#obj-482) | Un valor negativo exige conocer el tipo de valor del concepto en los productos | `TRI_ACT_DDAS` | `VLRES_PRDCTO` | L56-L64 |
| [OBJ-483](DETALLE_OBJETOS_BD.md#obj-483) | Si el concepto es de tipo S, se registra la deuda de la póliza por días y valor | `TRI_ACT_DDAS` | `LQDCNES_DTLLE`, `VLRES_PRDCTO` | L66-L83 |
| [OBJ-484](DETALLE_OBJETOS_BD.md#obj-484) | Si el concepto no es de tipo S pero es retención, también se registra la deuda de la póliza | `TRI_ACT_DDAS` | `LQDCNES_DTLLE`, `VLRES_PRDCTO` | L84-L103 |
| [OBJ-485](DETALLE_OBJETOS_BD.md#obj-485) | Al actualizar un valor negativo de origen D se exige el detalle de la liquidación | `TRI_ACT_DDAS` | `LQDCNES_DTLLE` | L106-L125 |
| [OBJ-486](DETALLE_OBJETOS_BD.md#obj-486) | La variación de deuda es la diferencia entre valor nuevo y anterior por los días | `TRI_ACT_DDAS` | - | L126-L135 |
| [OBJ-487](DETALLE_OBJETOS_BD.md#obj-487) | La deuda vigente de la desocupación es la de la serie máxima, o cero si no existe | `TRI_ACT_DDAS` | `DDAS_PLZAS` | L137-L161 |
| [OBJ-488](DETALLE_OBJETOS_BD.md#obj-488) | Si el periodo de liquidación coincide con el de la deuda, se suma la variación a las deudas | `TRI_ACT_DDAS` | `DDAS_PLZAS`, `VLRES_DDAS` | L165-L206 |
| [OBJ-489](DETALLE_OBJETOS_BD.md#obj-489) | Si el periodo difiere del de la deuda, se suma el valor y se amplía el periodo adeudado | `TRI_ACT_DDAS` | `DDAS_PLZAS` | L207-L249 |
| [OBJ-490](DETALLE_OBJETOS_BD.md#obj-490) | No se permite registrar valores de liquidación con los conceptos 07, 08, 09 o 13 | `TRI_ACT_LIQUI` | `VLRES_LQDCION` | L20-L21 |
| [OBJ-491](DETALLE_OBJETOS_BD.md#obj-491) | Cada cambio de un valor de liquidación se respalda con un consecutivo propio | `TRI_ACT_LIQUI` | `VLRES_LQDCION_BK` | L31-L54 |
| [OBJ-492](DETALLE_OBJETOS_BD.md#obj-492) | Al actualizar o borrar un valor de liquidación se guarda su imagen anterior con usuario | `TRI_ACT_LIQUI` | `VLRES_LQDCION_IMG` | L23-L67 |
| [OBJ-493](DETALLE_OBJETOS_BD.md#obj-493) | Cualquier error no controlado en valores de liquidación se informa como error 20021 | `TRI_ACT_LIQUI` | - | L109-L111 |
| [OBJ-494](DETALLE_OBJETOS_BD.md#obj-494) | Solo se actúa si la liquidación se suspende por anulación de la deducción | `TRI_DDCNES_ATMTCAS` | - | L22-L22 |
| [OBJ-495](DETALLE_OBJETOS_BD.md#obj-495) | El valor de la deducción anulada sale del valor anterior por los días del detalle | `TRI_DDCNES_ATMTCAS` | `LQDCNES_DTLLE` | L24-L30 |
| [OBJ-496](DETALLE_OBJETOS_BD.md#obj-496) | Si falla la consulta del detalle de la liquidación se rechaza la anulación de la deducción | `TRI_DDCNES_ATMTCAS` | `LQDCNES_DTLLE` | L31-L34 |
| [OBJ-497](DETALLE_OBJETOS_BD.md#obj-497) | La anulación de una deducción automática queda registrada en la auditoría | `TRI_DDCNES_ATMTCAS` | `ADTRIAS` | L36-L41 |
| [OBJ-498](DETALLE_OBJETOS_BD.md#obj-498) | Si falla el registro en la auditoría de la deducción anulada se rechaza la operación | `TRI_DDCNES_ATMTCAS` | `ADTRIAS` | L42-L45 |
| [OBJ-499](DETALLE_OBJETOS_BD.md#obj-499) | Una novedad de enero no puede tener año posterior al siguiente, salvo las de tipo 11 | `TRI_FCHA_NVDAD` | `RSGOS_VGNTES_NVDDES` | L15-L22 |
| [OBJ-500](DETALLE_OBJETOS_BD.md#obj-500) | Una novedad fuera de enero no puede ser de año futuro, salvo las de tipo 06 y 11 | `TRI_FCHA_NVDAD` | `RSGOS_VGNTES_NVDDES` | L23-L32 |
| [OBJ-501](DETALLE_OBJETOS_BD.md#obj-501) | No se permite una imagen de valor de liquidación con operación A y origen E | `TR_ACTUALIZACION` | - | L16-L18 |
| [OBJ-502](DETALLE_OBJETOS_BD.md#obj-502) | El certificado debe pertenecer a una póliza de clase 00 y ramo 12 | `TR_ACT_CER` | `PLZAS` | L18-L26 |
| [OBJ-503](DETALLE_OBJETOS_BD.md#obj-503) | Un certificado de póliza tipo C no cerrado no admite cambios de prima neta ni IVA | `TR_ACT_CER` | - | L27-L34 |
| [OBJ-504](DETALLE_OBJETOS_BD.md#obj-504) | La fecha hasta de la liquidación no puede pasar del fin del mes a tres meses | `TR_AUD_ACTLZCION` | - | L28-L32 |
| [OBJ-505](DETALLE_OBJETOS_BD.md#obj-505) | El tipo de operación auditada se define como inserción, actualización o borrado | `TR_AUD_ACTLZCION` | - | L34-L40 |
| [OBJ-506](DETALLE_OBJETOS_BD.md#obj-506) | Todo cambio en el detalle de liquidación se copia a una tabla de respaldo | `TR_AUD_ACTLZCION` | `LQDCNES_DTLLE_BK` | L43-L63 |
| [OBJ-507](DETALLE_OBJETOS_BD.md#obj-507) | Al actualizar o borrar el detalle de liquidación se guarda su imagen anterior | `TR_AUD_ACTLZCION` | `LQDCNES_DTLLE_IMG` | L64-L74 |
| [OBJ-508](DETALLE_OBJETOS_BD.md#obj-508) | Al suspender una liquidación con siniestro activo sin suspensión de hoy, se audita y se avisa | `TR_AUD_ACTLZCION` | `AVSOS_SNSTROS`, `SSPNSNES_SNSTROS`, `ADTRIAS` | L80-L120 |
| [OBJ-509](DETALLE_OBJETOS_BD.md#obj-509) | El histórico de deudas de pólizas marca la operación como actualización o borrado | `TR_BRRDO_DDAS_PLZAS` | `DDAS_PLZAS_IMG` | L15-L19 |
| [OBJ-510](DETALLE_OBJETOS_BD.md#obj-510) | Al actualizar o borrar una deuda de póliza se guarda su imagen completa anterior | `TR_BRRDO_DDAS_PLZAS` | `DDAS_PLZAS_IMG` | L20-L25 |
| [OBJ-511](DETALLE_OBJETOS_BD.md#obj-511) | El factor de IVA sale del parámetro más reciente, y sin él se rechaza la operación | `TR_CNV_ASEGURADOS` | `PRMTROS` | L40-L54 |
| [OBJ-512](DETALLE_OBJETOS_BD.md#obj-512) | El convenio particular vigente se busca por la radicación y la póliza del amparo | `TR_CNV_ASEGURADOS` | `CNV_RADICACIONES`, `CNV_CONVENIO_PARTICULAR` | L59-L82 |
| [OBJ-513](DETALLE_OBJETOS_BD.md#obj-513) | Sin radicación, se usa el convenio vigente como inducción si el titular lo pide por web | `TR_CNV_ASEGURADOS` | `CNV_CONVENIO_PARTICULAR`, `PLZAS` | L151-L186 |
| [OBJ-514](DETALLE_OBJETOS_BD.md#obj-514) | Si el titular de la póliza no tiene novedad web en el convenio, no se aplican tasas | `TR_CNV_ASEGURADOS` | `PLZAS`, `CNV_CONVENIO_PARTICULAR` | L88-L97 |
| [OBJ-515](DETALLE_OBJETOS_BD.md#obj-515) | Un convenio no puede ser retroactivo respecto al inicio de vigencia del amparo | `TR_CNV_ASEGURADOS` | `CNV_CONVENIO_PARTICULAR` | L99-L101 |
| [OBJ-516](DETALLE_OBJETOS_BD.md#obj-516) | Para el amparo 01 se fija la tasa del convenio y se recalculan las primas | `TR_CNV_ASEGURADOS` | `CNV_CONVENIO_PARTICULAR` | L103-L110 |
| [OBJ-517](DETALLE_OBJETOS_BD.md#obj-517) | Para el amparo 08 integral se fija la tasa integral y se descuenta la prima neta | `TR_CNV_ASEGURADOS` | `CNV_CONVENIO_PARTICULAR` | L112-L115 |
| [OBJ-518](DETALLE_OBJETOS_BD.md#obj-518) | La solicitud web del titular con amparo 01 se radica en el convenio como inducción | `TR_CNV_ASEGURADOS` | `CNV_RADICACIONES` | L118-L133 |
| [OBJ-519](DETALLE_OBJETOS_BD.md#obj-519) | El amparo se registra como asegurado del convenio y se ignora si ya existe | `TR_CNV_ASEGURADOS` | `CNV_ASEGURADOS` | L135-L146 |
| [OBJ-520](DETALLE_OBJETOS_BD.md#obj-520) | La rama de inducción repite el cálculo de tasas, la validación y los registros del convenio | `TR_CNV_ASEGURADOS` | `CNV_RADICACIONES`, `CNV_ASEGURADOS` | L186-L236 |
| [OBJ-521](DETALLE_OBJETOS_BD.md#obj-521) | Un error inesperado al insertar un asegurado del convenio rechaza la inserción | `TR_CNV_ASEGURADOS` | `CNV_ASEGURADOS` | L245-L248 |
| [OBJ-522](DETALLE_OBJETOS_BD.md#obj-522) | Con convenio particular integral vigente y tasa 0, la diferencia de la novedad queda en 0 | `TR_CNV_INTEGRAL` | `CNV_RADICACIONES`, `RSGOS_VGNTES_NVDDES` | L21-L47 |
| [OBJ-523](DETALLE_OBJETOS_BD.md#obj-523) | Un error inesperado en el cálculo del convenio integral se rechaza con el código -20107 | `TR_CNV_INTEGRAL` | `RSGOS_VGNTES_NVDDES` | L49-L51 |
| [OBJ-524](DETALLE_OBJETOS_BD.md#obj-524) | Un compromiso de reintegro ya recibido pasa automáticamente a estado T | `TR_ESTDO_CMPRMSO` | `CMPRMSOS_RNTGROS` | L20-L22 |
| [OBJ-525](DETALLE_OBJETOS_BD.md#obj-525) | Al cambiar fecha o concepto de un compromiso de reintegro se registra la cabecera de auditoría | `TR_ESTDO_CMPRMSO` | `ADTRIA_CNTRLES` | L23-L33 |
| [OBJ-526](DETALLE_OBJETOS_BD.md#obj-526) | Al cambiar fecha o concepto de un compromiso se guarda el detalle anterior para auditoría | `TR_ESTDO_CMPRMSO` | `DTLLE_CNTRLES` | L35-L102 |
| [OBJ-527](DETALLE_OBJETOS_BD.md#obj-527) | Si falla el registro de auditoría del compromiso de reintegro se rechaza la operación | `TR_ESTDO_CMPRMSO` | `ADTRIA_CNTRLES`, `DTLLE_CNTRLES` | L30-L33 |
| [OBJ-528](DETALLE_OBJETOS_BD.md#obj-528) | Un error inesperado al actualizar un compromiso de reintegro se rechaza con el código -20500 | `TR_ESTDO_CMPRMSO` | - | L105-L107 |
| [OBJ-529](DETALLE_OBJETOS_BD.md#obj-529) | La deuda de póliza queda pagada o no pagada según la diferencia entre deuda y pagado | `TR_EST_DDA_POL` | `DDAS_PLZAS` | L16-L22 |
| [OBJ-530](DETALLE_OBJETOS_BD.md#obj-530) | Un error inesperado al marcar el pago de una deuda de póliza se rechaza con el código -20501 | `TR_EST_DDA_POL` | `DDAS_PLZAS` | L24-L26 |
| [OBJ-531](DETALLE_OBJETOS_BD.md#obj-531) | El número de pagos de un límite individual se copia a la deuda del cliente asociada | `TR_LIMITE_DEUDAS` | `DEUDAS_CLIENTES` | L19-L22 |
| [OBJ-532](DETALLE_OBJETOS_BD.md#obj-532) | Si falla la sincronización de pagos con la deuda del cliente se registra una inconsistencia | `TR_LIMITE_DEUDAS` | `DEUDAS_CLIENTES` | L23-L26 |
| [OBJ-533](DETALLE_OBJETOS_BD.md#obj-533) | Una liquidación solo se acepta si su fecha de pago está vigente | `TR_LQD_FCHA` | `FCHAS_PGO` | L19-L27 |
| [OBJ-534](DETALLE_OBJETOS_BD.md#obj-534) | Una fecha de pago no parametrizada no impide registrar la liquidación | `TR_LQD_FCHA` | `FCHAS_PGO` | L28-L30 |
| [OBJ-535](DETALLE_OBJETOS_BD.md#obj-535) | Un error al consultar la vigencia de la fecha de pago rechaza la liquidación | `TR_LQD_FCHA` | `FCHAS_PGO` | L31-L33 |
| [OBJ-536](DETALLE_OBJETOS_BD.md#obj-536) | Al crear una liquidación se guarda una copia de respaldo con sus valores nuevos | `TR_LQD_FCHA` | `LQDCNES_BK` | L36-L43 |
| [OBJ-537](DETALLE_OBJETOS_BD.md#obj-537) | Al modificar o borrar una liquidación se guarda una copia de respaldo con sus valores anteriores | `TR_LQD_FCHA` | `LQDCNES_BK` | L44-L52 |
| [OBJ-538](DETALLE_OBJETOS_BD.md#obj-538) | Al crear una deuda de póliza con compromiso de reintegro, este se marca como rentado | `TR_MRCAS_CMPRMSO` | `CMPRMSOS_RNTGROS` | L16-L32 |
| [OBJ-539](DETALLE_OBJETOS_BD.md#obj-539) | Cuando la deuda de póliza queda totalmente pagada, el compromiso se marca como recaudado | `TR_MRCAS_CMPRMSO` | `CMPRMSOS_RNTGROS` | L33-L42 |
| [OBJ-540](DETALLE_OBJETOS_BD.md#obj-540) | Un error inesperado al marcar un compromiso de reintegro se rechaza con el código -20500 | `TR_MRCAS_CMPRMSO` | `CMPRMSOS_RNTGROS` | L44-L46 |
| [OBJ-541](DETALLE_OBJETOS_BD.md#obj-541) | El concepto de la deuda determina si corresponde a un siniestro | `TR_REIN_DEUDAS_CLIENTES` | `PRDCTO_RCDO` | L21-L37 |
| [OBJ-542](DETALLE_OBJETOS_BD.md#obj-542) | Si falla la consulta del tipo de concepto se registra una inconsistencia y se continúa | `TR_REIN_DEUDAS_CLIENTES` | `PRDCTO_RCDO` | L38-L42 |
| [OBJ-543](DETALLE_OBJETOS_BD.md#obj-543) | Una deuda nueva por siniestro aumenta los abonos totales y de siniestro del cliente | `TR_REIN_DEUDAS_CLIENTES` | `DEUDAS_CLIENTES` | L43-L50 |
| [OBJ-544](DETALLE_OBJETOS_BD.md#obj-544) | Al borrar una deuda por siniestro se reducen los abonos totales y de siniestro del cliente | `TR_REIN_DEUDAS_CLIENTES` | `DEUDAS_CLIENTES` | L56-L62 |
| [OBJ-545](DETALLE_OBJETOS_BD.md#obj-545) | Si falla la actualización de abonos del cliente se registra una inconsistencia y se continúa | `TR_REIN_DEUDAS_CLIENTES` | `DEUDAS_CLIENTES` | L51-L54 |
| [OBJ-546](DETALLE_OBJETOS_BD.md#obj-546) | El valor de un concepto debe existir en los riesgos vigentes de pólizas de menos de 100000 | `TR_VLOR_RVA` | `RSGOS_VGNTES_VLRES` | L18-L34 |
| [OBJ-547](DETALLE_OBJETOS_BD.md#obj-547) | Un cambio en el valor del concepto debe coincidir con el valor registrado en el riesgo vigente | `TR_VLOR_RVA` | `RSGOS_VGNTES_VLRES` | L36-L40 |
| [OBJ-548](DETALLE_OBJETOS_BD.md#obj-548) | El valor del concepto 01 no puede ser cero | `TR_VLOR_RVA` | - | L44-L46 |
| [OBJ-549](DETALLE_OBJETOS_BD.md#obj-549) | El concepto de valor debe estar parametrizado en el producto y aporta el valor base | `TR_VLOR_RVL` | `VLRES_PRDCTO` | L23-L36 |
| [OBJ-550](DETALLE_OBJETOS_BD.md#obj-550) | El amparo debe existir en los riesgos vigentes y aporta el valor asegurado total | `TR_VLOR_RVL` | `RSGOS_VGNTES_AMPRO` | L38-L52 |
| [OBJ-551](DETALLE_OBJETOS_BD.md#obj-551) | Se suman los valores de los conceptos del amparo distintos del valor base | `TR_VLOR_RVL` | `RSGOS_VGNTES_VLRES` | L54-L71 |
| [OBJ-552](DETALLE_OBJETOS_BD.md#obj-552) | El valor asegurado del amparo debe ser igual a la suma de sus conceptos | `TR_VLOR_RVL` | `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_VLRES` | L73-L75 |

## 10. Limitaciones

- El análisis es léxico: no resuelve alcance de variables ni evalúa condiciones. Una escritura dentro de un `IF` aparece igual que una incondicional.
- Un trigger `UPDATE OF <columnas>` se considera disparado por cualquier `UPDATE`; no se compara contra las columnas del `SET`.
- El SQL dinámico se lista, pero sus tablas no se pueden resolver.
- Las llamadas a rutinas sueltas se detectan por nombre; un nombre usado como variable puede dar un falso enlace.
- El repositorio local es un volcado: confirma las fechas de modificación contra `ALL_OBJECTS` si importa.
