# Detalle de los objetos de base de datos: ARGSTROADCNAL_M

**Objetos con ficha:** 41 · **Reglas implícitas propuestas:** 0  
**Resumen:** [OBJETOS_BD.md](OBJETOS_BD.md)

> Una ficha por trigger o rutina que la forma dispara o invoca. Los hechos salen del análisis léxico del código de la base; la descripción y las reglas implícitas las redacta el agente `factory-objects` y son propuestas: no están en el catálogo hasta que la persona aprobadora las acepte.

> Aún no se ejecutó `objetos_resumen`: las fichas solo traen los hechos del análisis.

## Triggers (18)

### ADTRIA_BRRDO_SLCTDES

trigger · tabla `ARRNDTRIOS` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ADTRIA_CMBIO_CDLAS`
**Lanza error:** -20104: Error en Trigger ADTRIA_BRRDO_SLCTDES. ; -20105: Error en Trigger ADTRIA_BRRDO_SLCTDES. 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/ADTRIA_BRRDO_SLCTDES.trg` L13-L40

### TR_NUEVA

trigger · tabla `ARRNDTRIOS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT ARCHVO_ARRNDTRIOS`, `UPDATE ARCHVO_ARRNDTRIOS`
**Lee:** `ARCHVO_ARRNDTRIOS`
**Fuente:** `Triggers/TR_NUEVA.trg` L13-L36

### CP_ESTADOCTARCBOS

trigger · tabla `CNCPTOS_DTLLE_RCBOS` · BEFORE INSERT, DELETE, UPDATE · por fila · estado ENABLED · nivel 0

**Fuente:** `Triggers/CP_ESTADOCTARCBOS.trg` L11-L37

### TRG_CNCPTOS_DTLLE_RCBOS_CRM

trigger · tabla `CNCPTOS_DTLLE_RCBOS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_CNCPTOS_DTLLE_RCBOS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_CNCPTOS_DTLLE_RCBOS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_CNCPTOS_DTLLE_RCBOS`
**Fuente:** `Triggers/TRG_CNCPTOS_DTLLE_RCBOS_CRM.trg` L15-L89

### TRG_DIRECCIONES

trigger · tabla `DIRECCIONES` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT DIRECCIONES_HIS`
**Lanza error:** -20550: Error en trigger trg_direcciones historico 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DIRECCIONES.trg` L14-L37

### TRG_DRCCNES_SNSTROS_RN

trigger · tabla `DIRECCIONES` · AFTER UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_DRCCNES_SNSTROS_RN.trg` L14-L39

### TRG_ACTUALIZA_SCRSL

trigger · tabla `DTLLES_RCBOS_CJA` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `UPDATE RCBOS_CJA`
**Lee:** `PLZAS`
**Lanza error:** -20550: Error actualizando la sucursal...... 
**Fuente:** `Triggers/TRG_ACTUALIZA_SCRSL.trg` L14-L42

### TRG_DTLLES_RCBOS_CJA_CRM

trigger · tabla `DTLLES_RCBOS_CJA` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_DTLLES_RCBOS_CJA`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_DTLLES_RCBOS_CJA`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_DTLLES_RCBOS_CJA`
**Fuente:** `Triggers/TRG_DTLLES_RCBOS_CJA_CRM.trg` L15-L78

### TRI_ESTDO_PGO

trigger · tabla `FCTRCION_SLCTDES` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Sobrescribe columnas:** `FCS_PGDO`
**Fuente:** `Triggers/TRI_ESTDO_PGO.trg` L11-L22

### TRG_PRSNAS_CRM

trigger · tabla `PRSNAS` · BEFORE INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_PRSNAS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_PRSNAS`
**Lee:** `MIG_PRSNAS`
**Fuente:** `Triggers/TRG_PRSNAS_CRM.trg` L15-L69

### TRG_PGOS_CNCRSO

trigger · tabla `RCBOS_CJA` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Lee:** `ESTADO_CTA_RCBOS`
**Lanza error:** -20100: Error en trigger TRG_PGOS_CNCRSO. En el procedimiento PR_VALORES_LIQUIDADOS 
**Fuente:** `Triggers/TRG_PGOS_CNCRSO.trg` L13-L40

### TRG_RCBOS_CJA_CRM

trigger · tabla `RCBOS_CJA` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_RCBOS_CJA`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_RCBOS_CJA`
**Lee:** `MIG_RCBOS_CJA`
**Fuente:** `Triggers/TRG_RCBOS_CJA_CRM.trg` L15-L75

### TRG_RECUADO_EMP

trigger · tabla `RCBOS_CJA` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `UPDATE OBLIGACIONES_PAGAR`
**Lee:** `DTLLES_RCBOS_CJA`, `LIQUIDACIONES_OBLIGACION`
**Lanza error:** -20507: ; -20507: ; -20507: ; -20507: 
**Fuente:** `Triggers/TRG_RECUADO_EMP.trg` L15-L121

### UPD_ESTADOCTARCBOS

trigger · tabla `RCBOS_CJA` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Sobrescribe columnas:** `RCC_USRIO`
**Lanza error:** -20501: No se puden usar este numero de recibo de Caja
**Fuente:** `Triggers/UPD_ESTADOCTARCBOS.trg` L11-L25

### ACTUALIZA_PGO

trigger · tabla `SLCTDES_ESTDIOS` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT AUDTRIAS_SLCTDES`
**Sobrescribe columnas:** `SES_DEUDA`
**Lanza error:** -20101: Error al insertar PRMTROS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/ACTUALIZA_PGO.trg` L12-L63

### TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI

trigger · tabla `SLCTDES_ESTDIOS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT AEW_SINC_NVDDES_SAI`
**Fuente:** `Triggers/TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.trg` L4-L91

### TRG_DESTINO_TIPO

trigger · tabla `SLCTDES_ESTDIOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT AUDTRIAS_SLCTDES`
**Lanza error:** -20101: Error al insertar en auditoria Destino de Inmueble. TRG_DESTINO_TIPO ; -20102: Error al insertar en auditoria Tipo de Inmueble . TRG_DESTINO_TIPO 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DESTINO_TIPO.trg` L12-L41

### TR_CNV_SOLICITUDES

trigger · tabla `SLCTDES_ESTDIOS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Escribe:** `INSERT CNV_RADICACIONES`
**Lee:** `CNV_CONVENIO_PARTICULAR`
**Lanza error:** -20102: Error al insertar en Cnv_Radicaciones . TR_CNV_SOLICITUDES 
**Fuente:** `Triggers/TR_CNV_SOLICITUDES.trg` L14-L75

## Rutinas (23)

### ASIGNAR_ANALISTA_UNIDAD

rutina · rutina suelta · 5 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `SLCTDES_ESTDIOS`
**Fuente:** `Funciones/ASIGNAR_ANALISTA_UNIDAD.fnc` L1-L40

### BUSCAR_ANTERIOR

rutina · rutina suelta · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `ARRNDTRIOS`
**Fuente:** `Funciones/BUSCAR_ANTERIOR.fnc` L1-L44

### DIGITO_CHEQUEO

rutina · rutina suelta · 1 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Funciones/DIGITO_CHEQUEO.fnc` L1-L39

### INSERTA_LOG_AUDITORIA

rutina · rutina suelta · 9 argumentos · autónoma · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT LOG_AUDITORIA`
**Transacción:** COMMIT
**Fuente:** `Procedimientos/INSERTA_LOG_AUDITORIA.prc` L1-L53

### JURIDICO_ANALISIS

rutina · rutina suelta · 4 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `ARRNDTRIOS`, `AVSOS_SNSTROS`
**Fuente:** `Procedimientos/JURIDICO_ANALISIS.prc` L1-L71

### NUMERACIONR.TRAE_SECUENCIA

rutina · paquete `NUMERACIONR` · 5 argumentos · autónoma · estado DESCONOCIDO · nivel 0

**Lee:** `CG_REF_CODES`
**Lanza error:** -20015: Error en traer el nombre de secuencia TRAE_SECUENCIA. ; -20010: Error en TRAE_SECUENCIA. 
**Transacción:** COMMIT
**Fuente:** `Packages/NUMERACIONR.pkb` L99-L182

### NUMERACIONR.TRAE_SECUENCIA

rutina · paquete `NUMERACIONR` · 6 argumentos · autónoma · estado DESCONOCIDO · nivel 0

**Lee:** `CG_REF_CODES`
**Lanza error:** -20015: Error en traer el nombre de secuencia TRAE_SECUENCIA. ; -20010: Error en TRAE_SECUENCIA. 
**Transacción:** COMMIT
**Fuente:** `Packages/NUMERACIONR.pkb` L184-L266

### PKG_OPERACION.FUN_VALOR_IVA

rutina · paquete `PKG_OPERACION` · 0 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `PRMTROS`
**Lanza error:** -20501: No Se Encontro el Valor del I.V.A.; -20501: No Se Encontro el Valor del I.V.A.
**Fuente:** `Packages/PKG_OPERACION.pkb` L163-L187

### PKG_TERCEROS_WRAPPER.CREA_TERCERO_JURIDICO

rutina · paquete `PKG_TERCEROS_WRAPPER` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Packages/PKG_TERCEROS_WRAPPER.pkb` L26-L37

### PKG_TERCEROS_WRAPPER.CREA_TERCERO_NATURAL

rutina · paquete `PKG_TERCEROS_WRAPPER` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Packages/PKG_TERCEROS_WRAPPER.pkb` L12-L23

### PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION

rutina · paquete `PK_INTER_TESO_SAI_INT` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `UPDATE A5021113`
**Lee:** `A5021113`, `A5021115`, `A5021122`
**Lanza error:** -20023: Datos invalidos para el Procedimiento Cerrar_liq; -20024: error dato 1122-oracle:; -20062: no se encontro liquidacion para cerrar:; -20026: errro 1113-oracle:; -20027: valor concepto desc. ; -20028: errror 1113-oracle:; -20058: no hay datos para cerrar-:
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L340-L440

### PK_INTER_TESO_SAI_INT.DET_CONCEPTO

rutina · paquete `PK_INTER_TESO_SAI_INT` · 5 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT A5021122`, `UPDATE A5021122`
**Lee:** `A5021115`, `A5021122`
**Lanza error:** -20017: Datos invalidos para el Procedimiento det_concepto; -20019: datos sin encabezado, o esta cerrado; -20033: error oracle update datos 1122- oracle:  ; -20022: error oracle insert datos 1122- oracle:  
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L264-L339

### PK_INTER_TESO_SAI_INT.NUEVO_DOCU

rutina · paquete `PK_INTER_TESO_SAI_INT` · 13 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT A5021113`
**Lee:** `A1000702`, `A1000900`, `A5021100`, `A5021109`, `A5021113`
**Lanza error:** -20001: Datos invalidos para el procedimiento
			Nuevo Documento; -20003: Tercero no existe en la
				Tabla de Terceros ; -20005: Compania no existe a1000900; -20007: subtipo no definido tabla a5021109; -20057: concepto de cobro no existe a5021100; -20059: Oficina no existe a1000702; -20008: Registro ya existe, datos 1113; -20009: error insertar datos, 1113-oracle:; -20010: error datos, 1113-oracle: ; -20011: este es otro error:
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L22-L189

### PK_INTER_TESO_SAI_INT.PROCESADO_SAI

rutina · paquete `PK_INTER_TESO_SAI_INT` · 3 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `UPDATE A5021113`
**Lee:** `A5021113`, `A5021115`
**Lanza error:** -20029: Datos invalidos para el Procedimiento procesa sai; -20031: Informacion no se puede procesar; -20033: Informacion no se puede procesar-1115; -20035: error update estado-oracle
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L441-L495

### PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO

rutina · paquete `PK_INTER_TESO_SAI_INT` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT A5021115`, `UPDATE A5021115`
**Lee:** `A5021113`, `A5021115`
**Lanza error:** -20011: Datos invalidos para el Procedimiento Detalle_Documento; -20013: datos sin encabezado, o esta cerrado; -20014: error datos 1115-oracle:; -20028: error actualizando datos 1115-oracle:; -20016: error oracle insert datos 1115- oracle:  
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L190-L263

### PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO

rutina · paquete `PK_INTER_TESO_SAI_INT` · 7 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `A5021113`
**Lanza error:** -20045: Datos invalidos para el Procedimiento verifica estado; -20046: no encontro liquidacion ; -20047: duplicada liquidacion ; -20048: error oracle: 
**Fuente:** `Packages/PK_INTER_TESO_SAI_INT.pkb` L572-L605

### PK_TERCEROS.CLIENTE_RESTRINGIDO

rutina · paquete `PK_TERCEROS` · 8 argumentos · estado DESCONOCIDO · nivel 0

**Escribe:** `INSERT AUDITORIA_RESTRING`
**Lanza error:** -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20502: Error consultando si el cliente es cliente restringido ; -20501: Error consultando si el cliente es cliente restringido 
**Fuente:** `Packages/PK_TERCEROS.pkb` L818-L919

### PK_TERCEROS.F_DIRECCION_D

rutina · paquete `PK_TERCEROS` · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lanza error:** -20700: error consultando los nombres del tercero 
**Fuente:** `Packages/PK_TERCEROS.pkb` L467-L477

### PK_TERCEROS.F_DIRECCION_TERCERO

rutina · paquete `PK_TERCEROS` · 3 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `V_DIVISION_POLITICAS`
**Fuente:** `Packages/PK_TERCEROS.pkb` L507-L532

### PK_TERCEROS.F_NOMBRES

rutina · paquete `PK_TERCEROS` · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lanza error:** -20700: error consultando los nombres del tercero 
**Fuente:** `Packages/PK_TERCEROS.pkb` L391-L415

### PK_TERCEROS.PRC_VALIDAR_DIRECCION

rutina · paquete `PK_TERCEROS` · 4 argumentos · estado DESCONOCIDO · nivel 0

**Fuente:** `Packages/PK_TERCEROS.pkb` L1200-L1335

### VERIFICAR_ASEGURABILIDAD

rutina · rutina suelta · 2 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `RSGOS_VGNTES_NITS`
**Fuente:** `Funciones/VERIFICAR_ASEGURABILIDAD.fnc` L1-L36

### VERIFICAR_ESPECIAL

rutina · rutina suelta · 3 argumentos · estado DESCONOCIDO · nivel 0

**Lee:** `ARCHVO_ESPCIAL`
**Fuente:** `Procedimientos/VERIFICAR_ESPECIAL.prc` L1-L33
