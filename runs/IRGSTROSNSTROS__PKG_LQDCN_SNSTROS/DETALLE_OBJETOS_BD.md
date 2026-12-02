# Detalle de los objetos de base de datos: IRGSTROSNSTROS

**Objetos con ficha:** 119 · **Reglas implícitas propuestas:** 0  
**Resumen:** [OBJETOS_BD.md](OBJETOS_BD.md)

> Una ficha por trigger o rutina que la forma dispara o invoca. Los hechos salen del análisis léxico del código de la base; la descripción y las reglas implícitas las redacta el agente `factory-objects` y son propuestas: no están en el catálogo hasta que la persona aprobadora las acepte.

> Aún no se ejecutó `objetos_resumen`: las fichas solo traen los hechos del análisis.

## Triggers (84)

### AUD_AMNTOS_SNSTROS

trigger · tabla `AMNTOS_SNSTROS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT AMNTOS_SNSTROS_BK`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/AUD_AMNTOS_SNSTROS.trg` L12-L26

### TRG_AMNTOS_SNSTROS_CRM

trigger · tabla `AMNTOS_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_AMNTOS_SNSTROS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_AMNTOS_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AMNTOS_SNSTROS`
**Fuente:** `Triggers/TRG_AMNTOS_SNSTROS_CRM.trg` L15-L80

### CO532_TR_INSERTA_SINIESTRO

trigger · tabla `AMPROS_SNSTROS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Fuente:** `Triggers/CO532_TR_INSERTA_SINIESTRO.trg` L11-L20

### TRG_AMPROS_SNSTROS_CRM

trigger · tabla `AMPROS_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_AMPROS_SNSTROS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_AMPROS_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AMPROS_SNSTROS`
**Fuente:** `Triggers/TRG_AMPROS_SNSTROS_CRM.trg` L15-L74

### TR_DEUDAS_CLIENTES

trigger · tabla `AMPROS_SNSTROS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `UPDATE DEUDAS_CLIENTES`, `UPDATE RECAUDO_FIJO_N`
**Lee:** `AVSOS_SNSTROS`
**Lanza error:** -20500: ; -20500: ; -20500: ; -20500: ; -20500: ; -20500: ; -20500: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_DEUDAS_CLIENTES.trg` L23-L195

### ANULA_SINIESTRO

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Lanza error:** -20501: Error anulando el siniestro, el estado de pago es incorrecto; -20501: Error en el estado del siniestro. Esta intentando activar un siniestro anulado
**Fuente:** `Triggers/ANULA_SINIESTRO.trg` L11-L28

### AUT_ESTDOS

trigger · tabla `AVSOS_SNSTROS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ESTDOS_SNSTROS`
**Sobrescribe columnas:** `CLASIFICACION_CASO`, `FECHA_CLASIFICACION`
**Lanza error:** -20001: Error insertando auditoria de los estados de siniestros.
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/AUT_ESTDOS.trg` L15-L42

### CO532_TR_SINCRONIZA_SINIESTRO

trigger · tabla `AVSOS_SNSTROS` · AFTER UPDATE · por fila · WHEN (new. SNA_FCHA_AVSO <> old. SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO) -- ogomez 19102018 --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION) · estado ENABLED · nivel 0

**Escribe:** `INSERT CO532_AUD_DIST`
**Fuente:** `Triggers/CO532_TR_SINCRONIZA_SINIESTRO.trg` L26-L95

### TRG_ACTUALIZA_ESTADO

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT INCONSISTENCIAS_DEUDAS`, `UPDATE DETALLE_CASOS_COBRAR`, `UPDATE DEUDAS_CLIENTES`
**Lee:** `PLZAS`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_ACTUALIZA_ESTADO.trg` L18-L356

### TRG_AVSOS_SNSTROS_CRM

trigger · tabla `AVSOS_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_AVSOS_SNSTROS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_AVSOS_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_AVSOS_SNSTROS_CRM.trg` L15-L71

### TRG_CLASIFICACION_SINIESTRO

trigger · tabla `AVSOS_SNSTROS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT CAUSALES_CLASIFICACION_CASO`
**Lee:** `CAUSALES_CLASIFICACION`
**Lanza error:** -20501: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_CLASIFICACION_SINIESTRO.trg` L14-L48

### TRG_NVDES_MVNTOS_RESERVA

trigger · tabla `AVSOS_SNSTROS` · COMPOUND UPDATE · por sentencia · estado ENABLED · nivel 0

**Fuente:** `Triggers/TRG_NVDES_MVNTOS_RESERVA.trg` L12-L41

### TRG_VALDA_VLD

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT VLRES_DDAS`
**Lee:** `VLRES_DDAS`, `VLRES_SNSTROS`
**Lanza error:** -20501: Error insertando los conceptos en vlres_ddas al desistir el siniestro
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_VALDA_VLD.trg` L13-L39

### TRG_ACTLZA_AVSOS

trigger · tabla `CASOS_CBRNZA` · AFTER INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT CASOS_CBRNZA_BK`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_ACTLZA_AVSOS.trg` L13-L101

### TRG_CALIFICAR_CASO

trigger · tabla `CAUSALES_CLASIFICACION_CASO` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `UPDATE AVSOS_SNSTROS`
**Lee:** `AVSOS_SNSTROS`, `CAUSALES_CLASIFICACION`
**Lanza error:** -20501: Error calificando el caso ; -20502: Error calificando el caso 
**Fuente:** `Triggers/TRG_CALIFICAR_CASO.trg` L15-L68

### TRG_CAUSALES_CASO

trigger · tabla `CAUSALES_CLASIFICACION_CASO` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_CAUSALES_CASO.trg` L13-L22

### TR_ESTDO_CMPRMSO

trigger · tabla `CMPRMSOS_RNTGROS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 2

**Escribe:** `INSERT ADTRIA_CNTRLES`, `INSERT DTLLE_CNTRLES`
**Sobrescribe columnas:** `CMR_ESTDO`
**Lanza error:** -20504: Error. Al Insertar en la tabla de ADTRIA_CNTRLES; -20505: Error. Al Insertar en la tabla de DTLLE_CNTRLES; -20500: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_ESTDO_CMPRMSO.trg` L15-L110

### TRG_DOBLE_CRTFCDO

trigger · tabla `CRTFCDOS` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_DOBLE_CRTFCDO.trg` L11-L17

### TRG_DOBLE_CRTFCDO_AFT

trigger · tabla `CRTFCDOS` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Lanza error:** -20019: Existe un certificado con la misma fecha de producci�n. 
**Fuente:** `Triggers/TRG_DOBLE_CRTFCDO_AFT.trg` L12-L24

### TR_ACT_CER

trigger · tabla `CRTFCDOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Lee:** `PLZAS`
**Lanza error:** -20019: Error en el trigger TR_ACT_CER. Con el numero de la poliza.; -20020: Error en el trigger TR_ACT_CER. El certificado ya esta cerrado, no se puede real
**Fuente:** `Triggers/TR_ACT_CER.trg` L13-L37

### TRG_DATOS_CONTRATO

trigger · tabla `DATOS_CONTRATOS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT DATOS_CONTRATOS_HISTORICO`
**Lanza error:** -20501: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DATOS_CONTRATO.trg` L15-L65

### TRG_DEUDOR_DEUDAS

trigger · tabla `DDAS_ARRNDTRIOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `UPDATE DEUDAS_CLIENTES`, `UPDATE DEUDORES`
**Lee:** `DEUDAS_CLIENTES`, `TIPOS_DEUDORES`
**Lanza error:** -20501: Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS ; -20502: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20503: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS ; -20504: Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS ; -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20506: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS ; -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20506: Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DEUDAS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DEUDOR_DEUDAS.trg` L17-L137

### TRG_INDUCCIONES_DDAS

trigger · tabla `DDAS_ARRNDTRIOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT NVDDES_DTCRDTO`
**Lee:** `SLCTDES_ESTDIOS`
**Lanza error:** -20501: Error insertando la solicitud en novedades datacr�dito ; -20501: Error consultando la solicitud 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_INDUCCIONES_DDAS.trg` L15-L50

### TRG_DDAS_PLZAS_CRM

trigger · tabla `DDAS_PLZAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `DELETE MIG_DDAS_PLZAS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_DDAS_PLZAS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_DDAS_PLZAS`
**Fuente:** `Triggers/TRG_DDAS_PLZAS_CRM.trg` L15-L79

### TR_BRRDO_DDAS_PLZAS

trigger · tabla `DDAS_PLZAS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT DDAS_PLZAS_IMG`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_BRRDO_DDAS_PLZAS.trg` L12-L28

### TR_EST_DDA_POL

trigger · tabla `DDAS_PLZAS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Sobrescribe columnas:** `DDP_PGDO`
**Lanza error:** -20501: 
**Fuente:** `Triggers/TR_EST_DDA_POL.trg` L12-L29

### TR_MRCAS_CMPRMSO

trigger · tabla `DDAS_PLZAS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `UPDATE CMPRMSOS_RNTGROS`
**Lee:** `CMPRMSOS_RNTGROS`
**Lanza error:** -20500: 
**Fuente:** `Triggers/TR_MRCAS_CMPRMSO.trg` L12-L49

### AUT_ESTDOS_DVA

trigger · tabla `DDAS_VGNTES_ARRNDMNTOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ESTDOS_DDAS_VGNTES`
**Lanza error:** -20001: Error insertando auditoria de los estados de ddas_vgntes_arrndmntos.
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/AUT_ESTDOS_DVA.trg` L15-L32

### TRG_DDCCNES_AUTMTCAS

trigger · tabla `DDCCNES_AUTMTCAS` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT DDCCNES_AUTMTCAS_IMG`
**Lanza error:** -20500: Error en trigger TRG_DDCCNES_AUTMTCAS. insertando los historicos 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DDCCNES_AUTMTCAS.trg` L14-L49

### TRG_DDCCNES_AUTMTCAS_CRM

trigger · tabla `DDCCNES_AUTMTCAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `DELETE MIG_DDCCNES_AUTMTCAS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_DDCCNES_AUTMTCAS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_DDCCNES_AUTMTCAS`
**Fuente:** `Triggers/TRG_DDCCNES_AUTMTCAS_CRM.trg` L15-L84

### TRG_DETALLE_CASOS

trigger · tabla `DETALLE_CASOS_COBRAR` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT HSTRCO_DETALLE_CASOS`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DETALLE_CASOS.trg` L13-L44

### TRG_DT_CSOS_CBRAR_SNSTROS_RN

trigger · tabla `DETALLE_CASOS_COBRAR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_DT_CSOS_CBRAR_SNSTROS_RN.trg` L15-L35

### TRG_DETALLE_PROCESOS_BATCH

trigger · tabla `DETALLE_PROCESOS_BATCH` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 2

**Sobrescribe columnas:** `DPB_FECHA_CREA`, `DPB_FECHA_MOD`, `DPB_OPERACION`, `DPB_USUARIO_CREA`, `DPB_USUARIO_MOD`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DETALLE_PROCESOS_BATCH.trg` L14-L58

### TRG_ERRORES_PROCESO_BATCH

trigger · tabla `ERRORES_PROCESO_BATCH` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 2

**Sobrescribe columnas:** `ERP_FECHA_CREA`, `ERP_FECHA_MOD`, `ERP_USUARIO_CREA`, `ERP_USUARIO_MOD`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_ERRORES_PROCESO_BATCH.trg` L14-L56

### TRG_SECUENCIA_INCONSISTENCIAS

trigger · tabla `INCONSISTENCIAS_DEUDAS` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Sobrescribe columnas:** `FECHA_CREACION`, `USUARIO`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_SECUENCIA_INCONSISTENCIAS.trg` L14-L27

### TRG_VALIDA_ERROR_DEUDA

trigger · tabla `INCONSISTENCIAS_DEUDAS` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_VALIDA_ERROR_DEUDA.trg` L11-L23

### TRG_AUD_LIMITES

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT ADTRIA_CNTRLES`, `INSERT DTLLE_CNTRLES`
**Lanza error:** -20500: Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites..; -20501: Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites..
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_AUD_LIMITES.trg` L16-L53

### TRG_HSTRCO_LIMITES

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT HSTRCO_LMTES_IND`
**Lanza error:** -20500: Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites..
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_HSTRCO_LIMITES.trg` L15-L47

### TRG_LMTES_IND_RSGOS_CRM

trigger · tabla `LMTES_IND_RSGOS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `DELETE MIG_LMTES_IND_RSGOS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LMTES_IND_RSGOS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_LMTES_IND_RSGOS`
**Fuente:** `Triggers/TRG_LMTES_IND_RSGOS_CRM.trg` L15-L81

### TR_LIMITE_DEUDAS

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_LIMITE_DEUDAS.trg` L15-L30

### TRG_LQDCNES_CRM

trigger · tabla `LQDCNES` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_LQDCNES`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LQDCNES`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `AVSOS_SNSTROS`, `MIG_LQDCNES`
**Fuente:** `Triggers/TRG_LQDCNES_CRM.trg` L15-L91

### TR_LQD_FCHA

trigger · tabla `LQDCNES` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT LQDCNES_BK`
**Lee:** `FCHAS_PGO`
**Lanza error:** -20501: La fecha de pago no se encuentra vigente ; -20502: Error en estado de la fecha ; -20503: Error insertando auditoria en lqdcnes_bk ; -20504: Error insertando auditoria en lqdcnes_bk 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_LQD_FCHA.trg` L14-L63

### AUD_BRRDO

trigger · tabla `LQDCNES_DTLLE` · BEFORE DELETE · por fila · estado ENABLED · nivel 0

**Lanza error:** -20500: Error en trigger AUD_BRRDO, la liquidacion esta terminada, no la puede borrar.
**Fuente:** `Triggers/AUD_BRRDO.trg` L11-L19

### TRG_LQDCNES_DTLLE_CRM

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_LQDCNES_DTLLE`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LQDCNES_DTLLE`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_LQDCNES_DTLLE`
**Fuente:** `Triggers/TRG_LQDCNES_DTLLE_CRM.trg` L14-L77

### TRG_LQDCNES_DTLLE_SNSTROS_RN

trigger · tabla `LQDCNES_DTLLE` · AFTER UPDATE · por fila · WHEN NEW.LQT_ESTDO_LQDCION = '03' · estado ENABLED · nivel 0

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`, `VLRES_LQDCION`
**Fuente:** `Triggers/TRG_LQDCNES_DTLLE_SNSTROS_RN.trg` L16-L50

### TRG_VALIDA_FECHA

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT · por fila · estado ENABLED · nivel 0

**Lee:** `LQDCNES`
**Lanza error:** -20500: Error en trigger TRG_VALIDA_FECHA, en la consulta del periodo.. ; -20501: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. ; -20502: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. ; -20503: Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor al �ltimo d�a del per
**Fuente:** `Triggers/TRG_VALIDA_FECHA.trg` L13-L72

### TR_AUD_ACTLZCION

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ADTRIAS`, `INSERT LQDCNES_DTLLE_BK`, `INSERT LQDCNES_DTLLE_IMG`
**Lee:** `AVSOS_SNSTROS`, `SSPNSNES_SNSTROS`
**Lanza error:** -20500: Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a la fecha m�xima de ; -20501: Error en trigger TR_AUD_ACTLZCION..; -20501: Error en trigger TR_AUD_ACTLZCION..; -20500: Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_IMG 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_AUD_ACTLZCION.trg` L19-L125

### TRG_PARAMETROS_PROCESO_BATCH

trigger · tabla `PARAMETROS_PROCESO_BATCH` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 2

**Sobrescribe columnas:** `PRP_FECHA_CREA`, `PRP_FECHA_MOD`, `PRP_USUARIO_CREA`, `PRP_USUARIO_MOD`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_PARAMETROS_PROCESO_BATCH.trg` L14-L57

### TRG_PLZAS_ANTCPDO

trigger · tabla `PLZAS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Lanza error:** -20500: Debe actualizar la marca de pago anticipado porque la forma de giro es anticipad; -20501: Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada; -20500: Debe actualizar la marca de pago anticipado porque la forma de giro es anticipad; -20501: Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada; -20502: Esta intentando actualizar a una forma de giro que tiene fechas de pago pendient
**Fuente:** `Triggers/TRG_PLZAS_ANTCPDO.trg` L12-L48

### TRG_PLZAS_CRM

trigger · tabla `PLZAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_PLZAS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_PLZAS`
**Lee:** `MIG_PLZAS`
**Fuente:** `Triggers/TRG_PLZAS_CRM.trg` L15-L75

### TRG_PLZAS_FAC

trigger · tabla `PLZAS` · AFTER UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT ESTDOS_PLZAS`, `INSERT HSTRCOS_PLZAS`
**Lanza error:** -20501: Error guardando auditor�a de la p�liza 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_PLZAS_FAC.trg` L13-L147

### TRG_PROCESOS_BATCH_SAI

trigger · tabla `PROCESOS_BATCH_SAI` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 2

**Sobrescribe columnas:** `PRS_FECHA_CREA`, `PRS_FECHA_MOD`, `PRS_USUARIO_CREA`, `PRS_USUARIO_MOD`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_PROCESOS_BATCH_SAI.trg` L14-L56

### TRG_RGOS_RCBOS_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_AUX_POL_IND`, `UPDATE RSGOS_RCBOS_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20002: Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: 
**Transacción:** ROLLBACK
**Fuente:** `Triggers/TRG_RGOS_RCBOS_AUX_POL_IND.trg` L16-L253

### TRG_RGOS_RBOS_AMP_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_AMPRO` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_AMP_AUX_POL_IND.trg` L16-L239

### TRG_RGOS_RBOS_AVLR_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_AVLOR` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_AVLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_AVLR_AUX_POL_IND.trg` L16-L150

### TRG_RGOS_RBOS_NITS_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NITS` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_NITS_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_NITS_AUX_POL_IND.trg` L16-L178

### TRG_NOV_CREAREGINOVEDAD

trigger · tabla `RSGOS_RCBOS_NVDAD` · AFTER INSERT, DELETE · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_NOV_CREAREGINOVEDAD.trg` L12-L36

### TRG_RGOS_RBO_NVDAD_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NVDAD` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_NVDAD_AUX_POL_IND`, `UPDATE RSGOS_RCBOS_NVDAD_AUX_POL_IND`
**Lee:** `PLZAS`, `RSGOS_RCBOS_AUX_POL_IND`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_NVDAD_AUX_POL_IND.trg` L17-L259

### TRG_RGOS_RBO_NVLOR_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NVLOR` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBOS_NVLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_NVLOR_AUX_POL_IND.trg` L16-L141

### TRG_RGOS_RBO_VLOR_AUX_POL_IND

trigger · tabla `RSGOS_RCBO_VLOR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT RSGOS_RCBO_VLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_VLOR_AUX_POL_IND.trg` L16-L136

### RVI_UK

trigger · tabla `RSGOS_VGNTES` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/RVI_UK.trg` L11-L30

### ADT_TASAS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT ADTRIA_CMBIO_TSA`
**Lanza error:** -20101: Error al insertar Auditoria de Cambio de Tasas
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/ADT_TASAS.trg` L13-L27

### TRG_RVA_ASIS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Lee:** `TRFA_AMPROS_PRDCTO`
**Sobrescribe columnas:** `RVA_VLOR_BSE_INDCE`
**Fuente:** `Triggers/TRG_RVA_ASIS.trg` L13-L38

### TR_CNV_ASEGURADOS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Escribe:** `INSERT CNV_ASEGURADOS`, `INSERT CNV_RADICACIONES`
**Lee:** `CNV_CONVENIO_PARTICULAR`, `CNV_RADICACIONES`, `PLZAS`, `PRMTROS`
**Sobrescribe columnas:** `RVA_TSA_AMPRO`, `RVA_VLOR_PRMA_ANUAL`, `RVA_VLOR_PRMA_NTA`
**Lanza error:** -25002: Error en la B�squeda del Iva.; -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ; -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ; -20102: Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES 
**Fuente:** `Triggers/TR_CNV_ASEGURADOS.trg` L17-L253

### TRG_AUMENTO_HOGAR

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER UPDATE · por sentencia · estado ENABLED · nivel 1

**Lee:** `AMPROS_PRDCTO`, `PLZAS`
**Lanza error:** -20501: Error en consulta del amparo..; -20501: ; -20501: Erorr en prc_aumento_hogar..; -20502: Error en el valor asegurado..; -20503: La fecha de ingreso al seguro es nula..; -20504: Error en la fecha de ingreso al seguro..; -20505: Error consultando la fecha de pago de la p�liza..; -20506: Error en la consulta de la p�liza..
**Fuente:** `Triggers/TRG_AUMENTO_HOGAR.trg` L18-L119

### TRG_AUMNTO_HOGAR

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_AUMNTO_HOGAR.trg` L11-L45

### TRG_BIU_RSGOS_VGNTES_AVLOR_RVA

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Lee:** `CG_REF_CODES`
**Lanza error:** -20010: No se permite registrar valores negativos para las solicitudes.
**Fuente:** `Triggers/TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.trg` L13-L34

### TRG_DEUDA_VASGRDO

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Lee:** `DEUDAS_CLIENTES`
**Lanza error:** -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado admon en deudas clientes en TRG_DEUDA_VASGRDO; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .
**Fuente:** `Triggers/TRG_DEUDA_VASGRDO.trg` L14-L120

### TR_VLOR_RVA

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Lee:** `RSGOS_VGNTES_VLRES`
**Lanza error:** -20010: Error en el trigger. El valor de la tabla de valores no existe.; -20011: Error en el trigger consultando el valor de la tabla de valores no existe.; -20012: Error en la transaccion. El valor del concepto en la tabla de valores no es igua; -20012: Error en la transaccion. El valor del concepto no puede ser cero.
**Fuente:** `Triggers/TR_VLOR_RVA.trg` L14-L51

### TR_VLOR_RVL

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Lee:** `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_VLRES`, `VLRES_PRDCTO`
**Lanza error:** -20501: No encontr� la parametrizaci�n del concepto ; -20502: Error obteniendo el valor base del concepto ; -20503: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amparos no existe.; -20504: Error en el trigger TR_VLOR_RVL. Consultando el valor de la tabla de Amparos no ; -20505: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlres no existe.; -20506: Error en el trigger TR_VLOR_RVL. Consultando el valor total de la tabla vlres no; -20507: Error en la trigger TR_VLOR_RVL. El valor asegurado no es igual a la suma de los
**Fuente:** `Triggers/TR_VLOR_RVL.trg` L17-L80

### TRG_NOV_CREAREGNOVEDAD

trigger · tabla `RSGOS_VGNTES_NVDDES` · AFTER INSERT, DELETE · por fila · estado ENABLED · nivel 1

**Fuente:** `Triggers/TRG_NOV_CREAREGNOVEDAD.trg` L12-L36

### TRI_FCHA_NVDAD

trigger · tabla `RSGOS_VGNTES_NVDDES` · BEFORE UPDATE, INSERT · por fila · estado ENABLED · nivel 1

**Lanza error:** -20002: Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.; -20004: Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.
**Fuente:** `Triggers/TRI_FCHA_NVDAD.trg` L11-L35

### TR_CNV_INTEGRAL

trigger · tabla `RSGOS_VGNTES_NVDDES` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Lee:** `CNV_RADICACIONES`
**Sobrescribe columnas:** `RIVN_VLOR_DFRNCIA`
**Lanza error:** -20107: Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes.
**Fuente:** `Triggers/TR_CNV_INTEGRAL.trg` L15-L55

### B_VLRES_DDAS

trigger · tabla `VLRES_DDAS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT VLRES_DDAS_IMG`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/B_VLRES_DDAS.trg` L11-L26

### TRG_VLRES_DDAS

trigger · tabla `VLRES_DDAS` · BEFORE DELETE · por fila · estado ENABLED · nivel 0

**Lee:** `ESTADO_CTA_RCBOS`
**Lanza error:** -20500: El concepto 
**Fuente:** `Triggers/TRG_VLRES_DDAS.trg` L14-L34

### TRG_VLRES_DDAS_CRM

trigger · tabla `VLRES_DDAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_VLRES_DDAS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_VLRES_DDAS`, `UPDATE MIG_VLRES_DDAS`
**Lee:** `MIG_VLRES_DDAS`
**Fuente:** `Triggers/TRG_VLRES_DDAS_CRM.trg` L15-L94

### TRG_VLRES_LQDCION_CRM

trigger · tabla `VLRES_LQDCION` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_VLRES_LQDCION`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_VLRES_LQDCION`
**Lee:** `MIG_VLRES_LQDCION`
**Fuente:** `Triggers/TRG_VLRES_LQDCION_CRM.trg` L14-L86

### TRI_ACT_DDAS

trigger · tabla `VLRES_LQDCION` · AFTER UPDATE, INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `UPDATE DDAS_PLZAS`, `UPDATE VLRES_DDAS`
**Lee:** `DDAS_PLZAS`, `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Lanza error:** -20501: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20506: Error consultando el tipo del concepto... ; -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ; -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ; -20503: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20504: No actualiz� deudas polizas de la desocupacion ; -20505: Error actualizando deudas polizas de la desocupacion ; -20506: No actualiz� la deuda del inquilino en la desocupacion ; -20507: Error actualizando la deuda del inquilino en la desocupacion ; -20504: No actualiz� deudas polizas de la desocupacion ; -20505: Error actualizando deudas polizas de la desocupacion 
**Fuente:** `Triggers/TRI_ACT_DDAS.trg` L17-L255

### TRI_ACT_LIQUI

trigger · tabla `VLRES_LQDCION` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT VLRES_LQDCION_BK`, `INSERT VLRES_LQDCION_IMG`
**Lanza error:** -20501: El concepto para la liquidacion no es valido.; -20020: Error en el trigger TRI_ACT_LIQUI ; -20020: Error en el trigger TRI_ACT_LIQUI ; -20020: Error en el trigger TR_ACT_LIQ.AL INSERTAR; -20021: Error en el trigger TRI_ACT_LIQUI.
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRI_ACT_LIQUI.trg` L14-L114

### TRI_DDCNES_ATMTCAS

trigger · tabla `VLRES_LQDCION` · AFTER UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ADTRIAS`
**Lee:** `LQDCNES_DTLLE`
**Lanza error:** -20020: Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS ; -20021: Error en el trigger TRI_DDCNES_ATMTCAS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRI_DDCNES_ATMTCAS.trg` L13-L50

### TRG_HSTRCO_VLRES

trigger · tabla `VLRES_SNSTROS` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT HSTRCO_VLRES_SNSTROS`
**Lanza error:** -20500: Error en trigger TRG_HSTRCO_VLRES. insertando los historicos 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_HSTRCO_VLRES.trg` L13-L35

### TRG_LIMITE_SNSTRO

trigger · tabla `VLRES_SNSTROS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT LMTES_IND_RSGOS`, `UPDATE LMTES_IND_RSGOS`
**Lee:** `AVSOS_SNSTROS`
**Lanza error:** -20500: Error en la consulta del siniestro en trigger TRG_LIMITE_SNSTRO.  ; -20500: Error en trigger TRG_LIMITE_SNSTRO. Obteniendo l�mite de ind. ; -20501: Error insertando el limite de indemnizacion del siniestro. 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_LIMITE_SNSTRO.trg` L15-L66

### TRG_VLRES_SNSTROS_CRM

trigger · tabla `VLRES_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_VLRES_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_VLRES_SNSTROS`
**Lee:** `MIG_VLRES_SNSTROS`
**Fuente:** `Triggers/TRG_VLRES_SNSTROS_CRM.trg` L15-L80

### TR_VLDAR_VLRES

trigger · tabla `VLRES_SNSTROS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Lanza error:** -20500: Error en trigger TR_VLDAR_VLRES. El valor avisado no puede se negativo ; -20500: Error en trigger TR_VLDAR_VLRES. El valor constituido no puede se negativo 
**Fuente:** `Triggers/TR_VLDAR_VLRES.trg` L12-L24

## Rutinas (35)

### ACT_CONSEC

rutina · rutina suelta · 1 argumentos · autónoma · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT NMRCION_PLZAS_IND`, `UPDATE NMRCION_PLZAS_IND`
**Lee:** `NMRCION_PLZAS_IND`, `PLZAS`
**Lanza error:** -20501: error al actualizar la tabla de numeracion de polizas NMRCION_PLZAS_IND
**Transacción:** COMMIT
**Fuente:** `Funciones/ACT_CONSEC.fnc` L1-L61

### BUSCAR_CERTIFICADO

rutina · rutina suelta · 4 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PLZAS`
**Llama a:** `BUSCAR_PERIODO`
**Fuente:** `Procedimientos/BUSCAR_CERTIFICADO.prc` L1-L37

### CLIENTE_RESTRINGIDO

rutina · rutina suelta · 3 argumentos · estado DESCONOCIDO · nivel 0

**Lanza error:** -20501: ; -20501: Error convirtiendo el tipo de identificacion del tercero; -20501: ERROR CONSULTANDO CLIENTE RESTRINGIDO
**Fuente:** `Procedimientos/CLIENTE_RESTRINGIDO.prc` L1-L57

### DEDUCIBLES

rutina · rutina suelta · 11 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `AMPROS_PRDCTO`, `PRMTROS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Lanza error:** -20501: Error . ERROR AL SACAR SALARIO MINIMO DIARIO; -20501: Error . ERROR AL SACAR SALARIO MINIMO DIARIO; -20501: Error . ERROR AL SACAR SALARIO MINIMO MENSUAL; -20501: Error . ERROR AL SACAR SALARIO MINIMO MENSUAL. DOS PARA EL ANO; -20501: Error . TIPO DE SALARIO INVALIDO; -20501: Error . NO ENCONTRO FECHA DE INGRESO DEL AMPARO PARA SABER SI APLICA DEDUCIBLE; -20501: Error . NO ENCONTRO FECHA DE INGRESO DEL AMPARO PARA SABER SI APLICA DEDUCIBLE; -20501: Error . ERROR CONSULTANDO FECHA DE INGRESO; -20501: Error . ERROR CONSULTANDO FECHA DE INGRESO. VGNTES 
**Fuente:** `Funciones/DEDUCIBLES.fnc` L1-L192

### DEUDA

rutina · rutina suelta · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `DDAS_VGNTES_ARRNDMNTOS`
**Fuente:** `Funciones/DEUDA.fnc` L1-L26

### ENVIAR_CORREO

rutina · rutina suelta · 4 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Procedimientos/ENVIAR_CORREO.prc` L1-L81

### FECHA_INGRESO_SEG

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Lanza error:** -20501: Error consultando la fecha de ingreso del riesgo retirado ; -20501: Error consultando la fecha de ingreso del riesgo 
**Fuente:** `Funciones/FECHA_INGRESO_SEG.fnc` L1-L75

### FECHA_RETIRO_SEG

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AMPRO`
**Lanza error:** -20501: Error consultando la fecha de ingreso del riesgo retirado 
**Fuente:** `Funciones/FECHA_RETIRO_SEG.fnc` L1-L70

### FUN_FCHA_INGRSO

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Lanza error:** -20503: Error consultando la fecha de ingreso del amparo ; -20501: Error consultando la fecha de ingreso de la solicitud 
**Fuente:** `Funciones/FUN_FCHA_INGRSO.fnc` L1-L63

### FUN_PERMISO_USUARIO

rutina · rutina suelta · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `ROLES_USRIOS`
**Fuente:** `Funciones/FUN_PERMISO_USUARIO.fnc` L1-L52

### FU_ACTUALIZA_DEUDA

rutina · rutina suelta · 2 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `DELETE VLRES_DDAS`, `INSERT VLRES_DDAS`, `UPDATE VLRES_DDAS`
**Lee:** `AVSOS_SNSTROS`, `VLRES_DDAS`, `VLRES_PRDCTO`, `VLRES_SNSTROS`
**Fuente:** `Funciones/FU_ACTUALIZA_DEUDA.fnc` L1-L155

### FU_BORRA_CONCEPTO_DEUDA

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `DELETE VLRES_DDAS`
**Fuente:** `Funciones/FU_BORRA_CONCEPTO_DEUDA.fnc` L1-L25

### FU_RESTA_MES30

rutina · rutina suelta · 3 argumentos · estado DESCONOCIDO · nivel 0

**Llama a:** `F_ESBISIESTO`
**Fuente:** `Funciones/FU_RESTA_MES30.fnc` L1-L80

### F_ESBISIESTO

rutina · rutina suelta · 1 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Funciones/F_ESBISIESTO.fnc` L1-L25

### F_NMRCION_SNSTROS

rutina · rutina suelta · 1 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `UPDATE NMRCION_SNSTROS`
**Lee:** `NMRCION_SNSTROS`
**Lanza error:** -20500: Error actualizando la numeraci�n de siniestros ; -20501: Error tomando la numeraci�n de siniestros 
**Fuente:** `Funciones/F_NMRCION_SNSTROS.fnc` L1-L39

### F_VALORES_ASEGURADOS

rutina · rutina suelta · 6 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PLZAS`, `RSGOS_RCBOS_AVLOR`, `RSGOS_VGNTES_AVLOR`, `SLCTDES_ESTDIOS`
**Lanza error:** -20501: 
**Llama a:** `PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA`, `PKG_OPERACION.FUN_TRFCION_EXTERNA`
**Fuente:** `Funciones/F_VALORES_ASEGURADOS.fnc` L1-L111

### IBUSCA_ARRENDATARIO

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `ARRNDTRIOS`, `PRSNAS`, `RSGOS_VGNTES`
**Llama a:** `PK_TERCEROS.F_NOMBRES`
**Fuente:** `Procedimientos/IBUSCA_ARRENDATARIO.prc` L1-L73

### IBUSCA_POLIZA

rutina · rutina suelta · 9 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PLZAS`, `RSGOS_RCBOS`, `RSGOS_VGNTES`
**Llama a:** `PK_TERCEROS.F_NOMBRES`
**Fuente:** `Procedimientos/IBUSCA_POLIZA.prc` L1-L94

### INSERTAR_AUDITORIA

rutina · rutina suelta · 19 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT ADTRIAS`
**Fuente:** `Procedimientos/INSERTAR_AUDITORIA.prc` L1-L24

### INSERTA_CONCEPTO_LIQUIDACION

rutina · rutina suelta · 17 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT LQDCNES`, `INSERT LQDCNES_DTLLE`, `INSERT VLRES_LQDCION`, `UPDATE VLRES_LQDCION`
**Lee:** `LQDCNES`, `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Lanza error:** -20801: Error insertando los valores de la liquidacion. < CNCPTO_VLOR >; -20801: Error insertando los valores de la liquidacion.; -20800: Error actualizando los valores de la liquidacion.; -20803: No pudo Adicionar la Liquidacion ; -20804: Error al insertar la liquidacion; -20805: No pudo Adicionar la Liquidacion ; -20806: No adiciono la liquidacion, tipo ya existe; -20806: Error insertando el detalle de la liquidacion.
**Fuente:** `Procedimientos/INSERTA_CONCEPTO_LIQUIDACION.prc` L1-L242

### PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA

rutina · paquete `PKG_CNTROL_RESERVA` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT DTLLE_MVNTOS_RSRVA`, `INSERT MVNTOS_RSRVA`
**Lee:** `AVSOS_SNSTROS`, `MVNTOS_RSRVA`, `PLZAS`
**Lanza error:** -20577: ; -20577: 
**Transacción:** ROLLBACK
**Fuente:** `Packages/PKG_CNTROL_RESERVA.pkb` L32-L206

### PKG_OBJETAR_SUBSANAR.PRC_OBJETAR

rutina · paquete `PKG_OBJETAR_SUBSANAR` · 10 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `UPDATE ORDNES_PGO`
**Lee:** `ORDNES_PGO`, `VLRES_DDAS`
**Fuente:** `Packages/PKG_OBJETAR_SUBSANAR.pkb` L872-L980

### PKG_OPERACION.FUN_DESTINO_SOLICITUD

rutina · paquete `PKG_OPERACION` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `SLCTDES_ESTDIOS`
**Lanza error:** -20501: Error consultando el destino de la solicitud..
**Fuente:** `Packages/PKG_OPERACION.pkb` L252-L268

### PKG_OPERACION.FUN_DIVISION_DIRECCION

rutina · paquete `PKG_OPERACION` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `DIRECCIONES`
**Lanza error:** -20501: Error consultando la divisi�n politica de la direci�n del inmueble de la Solicit
**Fuente:** `Packages/PKG_OPERACION.pkb` L279-L294

### PKG_OPERACION.FUN_VALIDA_PAGO_PLZA

rutina · paquete `PKG_OPERACION` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lanza error:** -20502: Error en la consulta del N�mero de la secuencia de la p�liza; -20502: Error en la consulta del N�mero de la secuencia de la p�liza
**Fuente:** `Packages/PKG_OPERACION.pkb` L1004-L1034

### PKG_OPERACION.PRC_NOVEDADES

rutina · paquete `PKG_OPERACION` · 23 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `AMPROS_PRDCTO`, `ARRNDTRIOS`, `PRMTROS`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_NVDDES`, `TRFA_AMPROS_PRDCTO`, `VLRES_PRDCTO`
**Transacción:** ROLLBACK
**Llama a:** `INSERTAR_AUDITORIA`, `TASAS`, `TRAER_FECHA_RETIRO`
**Fuente:** `Packages/PKG_OPERACION.pkb` L11641-L12307

### PKG_OPERACION.PRC_VALIDA_MANUAL

rutina · paquete `PKG_OPERACION` · 26 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT CRTFCDOS`, `INSERT RSGOS_CON_SNSTROS`
**Lee:** `ARRNDTRIOS`, `ASGRDOS_AMPROS`, `AVSOS_SNSTROS`, `CNSCTVOS_EXTRCTOS`, `CRTFCDOS`, `FCHAS_PGO`, `PLZAS`, `PRMTROS`, `RASEGURADOS`, `ROLES_USRIOS`, `RSGOS_RCBOS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES_NVDDES`, `RSLTDOS_ARRNDTRIOS`, `RSLTDO_ESTDIO`, `SLCTDES_ESTDIOS`, `TRFA_AMPROS_PRDCTO`
**Lanza error:** -20501: Error al insertar el certificado de la p�liza ; -20501: ERROR BUSCANDO EL CERTIFICADO; -20505: ERROR CONSULTANDO EL RESULTADO DE LA SOLICITUD ; -20507: ; -20508: ; -20506: Error en fecha de resultado solicitud; -20515: ERROR EN LA CONSULTA DE LA IDENTIFICACION DE LA POLIZA; -20501: ; -20505: No ha sido reportado el ingreso de la solicitud
**Llama a:** `BUSCAR_CERTIFICADO`, `BUSCAR_PERIODO`, `FECHA_INGRESO_SEG`, `FU_RESTA_MES30`, `NOVEDAD_JURIDICO`, `NOVEDAD_JURIDICO_AMPARO`, `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE`
**Fuente:** `Packages/PKG_OPERACION.pkb` L2799-L5106

### PKG_POLIZA_DESEMPLEO.PRC_DAT_PLZA_DSMPLEO

rutina · paquete `PKG_POLIZA_DESEMPLEO` · 13 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Packages/PKG_POLIZA_DESEMPLEO.pkb` L5306-L5392

### PKG_SINIESTROS.FUN_CONSULTA_PERIODO

rutina · paquete `PKG_SINIESTROS` · 3 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Lanza error:** -20807: Error en la consulta de la fecha de pago..; -20808: Error en la consulta de la fecha de pago..
**Fuente:** `Packages/PKG_SINIESTROS.pkb` L596-L652

### PKG_SINIESTROS.FUN_FCHA_PAGO

rutina · paquete `PKG_SINIESTROS` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Lanza error:** -20910: Error en la consulta de la forma de giro de la poliza..; -20811: Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de p; -20808: Error en la consulta de la fecha de pago..; -20807: Error en la consulta de la fecha de pago..
**Fuente:** `Packages/PKG_SINIESTROS.pkb` L749-L833

### PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES

rutina · paquete `PKG_SINIESTRO_DESEMPLEO` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PD_DETALLE_POLIZAS`
**Fuente:** `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` L192-L231

### PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA

rutina · paquete `PKG_SINIESTRO_DESEMPLEO` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PD_DETALLE_POLIZAS`
**Fuente:** `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` L96-L140

### PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE

rutina · paquete `PKG_SINIESTRO_DESEMPLEO` · 1 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PD_DETALLE_POLIZAS`
**Fuente:** `Packages/PKG_SINIESTRO_DESEMPLEO.pkb` L45-L90

### PK_TERCEROS.CLIENTE_RESTRINGIDO

rutina · paquete `PK_TERCEROS` · 8 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT AUDITORIA_RESTRING`
**Lanza error:** -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20502: Error consultando si el cliente es cliente restringido ; -20501: Error consultando si el cliente es cliente restringido 
**Fuente:** `Packages/PK_TERCEROS.pkb` L818-L919

### PK_TERCEROS.F_NOMBRES

rutina · paquete `PK_TERCEROS` · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lanza error:** -20700: error consultando los nombres del tercero 
**Fuente:** `Packages/PK_TERCEROS.pkb` L391-L415
