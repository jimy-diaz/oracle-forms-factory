# Detalle de los objetos de base de datos: ORGSNVDDES

**Objetos con ficha:** 117 · **Reglas implícitas propuestas:** 552  
**Resumen:** [OBJETOS_BD.md](OBJETOS_BD.md)

> Una ficha por trigger o rutina que la forma dispara o invoca. Los hechos salen del análisis léxico del código de la base; la descripción y las reglas implícitas las redacta el agente `factory-objects` y son propuestas: no están en el catálogo hasta que la persona aprobadora las acepte.

## Triggers (79)

### ANULA_SINIESTRO

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar cada fila de AVSOS_SNSTROS, valida las condiciones para anular un siniestro (SNA_ESTDO_SNSTRO = '06') y bloquea la reactivación de un siniestro ya anulado.
**Efecto en la forma:** Rechaza la actualización con el error -20501 si se anula con un estado de pago distinto de '02' o si se intenta sacar un siniestro del estado anulado.

**Lanza error:** -20501: Error anulando el siniestro, el estado de pago es incorrecto; -20501: Error en el estado del siniestro. Esta intentando activar un siniestro anulado
**Fuente:** `Triggers/ANULA_SINIESTRO.trg` L11-L28

**Reglas implícitas (2):**

#### OBJ-252 · Un siniestro solo se anula si su estado de pago es 02
Un siniestro solo puede pasar a estado anulado ('06') si su estado de pago es '02'.
```sql
UPDATING AND :NEW.SNA_ESTDO_SNSTRO = '06' AND :NEW.SNA_ESTDO_PGO != '02'
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L16-L21

#### OBJ-253 · Un siniestro anulado no se puede reactivar ni cambiar a otro estado
Un siniestro anulado no puede cambiar a otro estado (no se puede reactivar).
```sql
UPDATING AND :OLD.SNA_ESTDO_SNSTRO = '06' AND :NEW.SNA_ESTDO_SNSTRO != '06'
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L22-L24

### AUT_ESTDOS

trigger · tabla `AVSOS_SNSTROS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar cada fila de AVSOS_SNSTROS, toma un número de la secuencia EST_SEQ y, si cambia SNA_ESTDO_SNSTRO o SNA_ESTDO_PGO, guarda en ESTDOS_SNSTROS los valores anteriores como auditoría. Al insertar un siniestro, fija CLASIFICACION_CASO y FECHA_CLASIFICACION.
**Efecto en la forma:** Rechaza la operación con el error -20001 si no puede insertar el registro de auditoría en ESTDOS_SNSTROS; en los inserts deja CLASIFICACION_CASO = 1 y FECHA_CLASIFICACION = SYSDATE.

**Escribe:** `INSERT ESTDOS_SNSTROS`
**Sobrescribe columnas:** `CLASIFICACION_CASO`, `FECHA_CLASIFICACION`
**Lanza error:** -20001: Error insertando auditoria de los estados de siniestros.
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/AUT_ESTDOS.trg` L15-L42

**Reglas implícitas (3):**

#### OBJ-255 · Cada cambio de estado de siniestro o de pago registra los estados anteriores, usuario y fecha
Cada cambio del estado del siniestro o del estado de pago registra en ESTDOS_SNSTROS el número de ítem, la fecha del siniestro, el estado de siniestro y el estado de pago anteriores, junto con el usuario y la fecha del cambio.
```sql
:OLD.SNA_ESTDO_SNSTRO != :NEW.SNA_ESTDO_SNSTRO OR :OLD.SNA_ESTDO_PGO != :NEW.SNA_ESTDO_PGO
```
**Tablas:** `ESTDOS_SNSTROS`
**Líneas:** L21-L33

#### OBJ-256 · Si falla el registro del historial de estados se rechaza la operación sobre el siniestro
Si falla el registro de auditoría de estados, se rechaza la operación sobre el siniestro con un error que incluye el mensaje original.
```sql
WHEN OTHERS al insertar en ESTDOS_SNSTROS
```
**Tablas:** `ESTDOS_SNSTROS`
**Líneas:** L25-L32

#### OBJ-257 · Todo siniestro nuevo se crea con clasificación de caso 1 y la fecha actual
Todo siniestro nuevo se crea con CLASIFICACION_CASO = 1 y FECHA_CLASIFICACION con la fecha y hora actuales, sin importar el valor enviado.
```sql
INSERTING
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L35-L38

### CO532_TR_SINCRONIZA_SINIESTRO

trigger · tabla `AVSOS_SNSTROS` · AFTER UPDATE · por fila · WHEN (new. SNA_FCHA_AVSO <> old. SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO) -- ogomez 19102018 --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION) · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar una fila de AVSOS_SNSTROS en que cambia alguno de los campos SNA_FCHA_AVSO, SNA_FCHA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_VLOR_GSTOS o SNA_FCHA_ESTDO, sincroniza el siniestro llamando a CO532_PK_INTEGRACION_SAI.PR_ACTUALIZAR_SINIESTROS y deja constancia en CO532_AUD_DIST. SNA_FCHA_MDFCCION figura en la lista de columnas del trigger pero su comparación está comentada en el WHEN.
**Efecto en la forma:** Sin efecto visible para el usuario: cualquier error se captura y se registra en CO532_AUD_DIST sin interrumpir la actualización.

**Escribe:** `INSERT CO532_AUD_DIST`
**Fuente:** `Triggers/CO532_TR_SINCRONIZA_SINIESTRO.trg` L26-L95

**Reglas implícitas (3):**

#### OBJ-259 · Al sincronizar un siniestro, un valor nuevo nulo se reemplaza por el valor anterior
Para cada campo del siniestro (número, póliza, causa, ramo, clase de póliza, estados, valores, fecha e ítem), si el valor nuevo es nulo se usa el valor anterior al enviarlo a la sincronización.
```sql
NVL(:NEW.campo, :OLD.campo) para cada campo copiado
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L30-L52

#### OBJ-260 · Un siniestro con estado distinto de vigente se sincroniza con SAI y se audita como ok
Si el nuevo estado del siniestro no es '02' (vigente), sincroniza el siniestro con el paquete de integración SAI y registra en CO532_AUD_DIST una auditoría con observación 'ok'.
```sql
:NEW.SNA_ESTDO_SNSTRO <> '02'
```
**Tablas:** `CO532_AUD_DIST`
**Líneas:** L53-L72

#### OBJ-261 · Un error al sincronizar el siniestro se audita con su mensaje y no se propaga
Si ocurre cualquier error en la sincronización, registra en CO532_AUD_DIST el mensaje del error (SQLERRM) con código de historia -1 y no propaga el error.
```sql
WHEN OTHERS
```
**Tablas:** `CO532_AUD_DIST`
**Líneas:** L74-L92

### TRG_ACTUALIZA_ESTADO

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar cada fila de AVSOS_SNSTROS, propaga a DEUDAS_CLIENTES los cambios de póliza, estado de siniestro y estado de pago, y cuando el siniestro se anula, se desiste, se cambia a estado '03' o pasa de cobranza 'C' a jurídica 'J', marca el caso en DETALLE_CASOS_COBRAR como estado 'R' y gestión 'C'. Los bloques de distribución de cartera para estado de pago '03', estado de siniestro '09' y reversa a cobranza 'C' están comentados y solo ejecutan NULL.
**Efecto en la forma:** Mantiene sincronizadas las deudas del cliente y los casos por cobrar; los fallos se registran en INCONSISTENCIAS_DEUDAS sin detener la operación. Si la nueva póliza no existe en PLZAS, el SELECT sin manejo de excepción hace fallar la actualización con NO_DATA_FOUND.

**Escribe:** `INSERT INCONSISTENCIAS_DEUDAS`, `UPDATE DETALLE_CASOS_COBRAR`, `UPDATE DEUDAS_CLIENTES`
**Lee:** `PLZAS`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_ACTUALIZA_ESTADO.trg` L18-L356

**Reglas implícitas (8):**

#### OBJ-262 · Al cambiar la póliza del siniestro se actualizan los datos de la deuda del cliente
Cuando cambia la póliza del siniestro, toma de PLZAS el tipo y número de identificación y la sucursal de la nueva póliza, y actualiza en DEUDAS_CLIENTES la póliza, el agente, la sucursal y el usuario de modificación para la obligación y fecha de siniestro.
```sql
:OLD.SNA_NMRO_PLZA != :NEW.SNA_NMRO_PLZA
```
**Tablas:** `DEUDAS_CLIENTES`, `PLZAS`
**Líneas:** L33-L53

#### OBJ-263 · Si la deuda del cliente no se actualiza por cambio de póliza se registra inconsistencia
Si la actualización de la póliza en DEUDAS_CLIENTES no afecta ninguna fila, registra una inconsistencia mediante PRC_INSERTA_INCONSISTENCIAS_D.
```sql
SQL%NOTFOUND tras UPDATE DEUDAS_CLIENTES por cambio de póliza
```
**Tablas:** `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS`
**Líneas:** L49-L52

#### OBJ-264 · Al cambiar el estado del siniestro se replica en la deuda del cliente o se registra inconsistencia
Cuando cambia el estado del siniestro, replica el nuevo estado y el usuario en ESTADO_SINIESTRO de DEUDAS_CLIENTES; si no se actualiza ninguna fila, registra una inconsistencia.
```sql
:OLD.SNA_ESTDO_SNSTRO != :NEW.SNA_ESTDO_SNSTRO
```
**Tablas:** `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS`
**Líneas:** L55-L66

#### OBJ-265 · Al cambiar el estado de pago se replica en la deuda del cliente o se registra inconsistencia
Cuando cambia el estado de pago, replica el nuevo estado y el usuario en ESTADO_PAGO de DEUDAS_CLIENTES; si no se actualiza ninguna fila, registra una inconsistencia.
```sql
:OLD.SNA_ESTDO_PGO != :NEW.SNA_ESTDO_PGO
```
**Tablas:** `DEUDAS_CLIENTES`, `INCONSISTENCIAS_DEUDAS`
**Líneas:** L68-L79

#### OBJ-266 · Al anular un siniestro que estaba en estado 01 se termina su alistamiento en jurídico
Al anular un siniestro que estaba en estado '01', termina el alistamiento en jurídico llamando a PKG_INTERFAZ_JURIDICO.PRC_TERMINA_ANULADO; si falla, inserta la observación en INCONSISTENCIAS_DEUDAS y descarta cualquier error posterior.
```sql
:OLD.SNA_ESTDO_SNSTRO = '01' AND :NEW.SNA_ESTDO_SNSTRO IN ('06')
```
**Tablas:** `INCONSISTENCIAS_DEUDAS`
**Líneas:** L83-L100

#### OBJ-267 · Al anular un siniestro en estado 01 se retira el caso de los casos a cobrar
Al anular un siniestro que estaba en estado '01', marca el caso en DETALLE_CASOS_COBRAR con ESTADO_CASO = 'R' y GESTION = 'C'; los errores se ignoran.
```sql
:OLD.SNA_ESTDO_SNSTRO = '01' AND :NEW.SNA_ESTDO_SNSTRO IN ('06')
```
**Tablas:** `DETALLE_CASOS_COBRAR`
**Líneas:** L114-L122

#### OBJ-268 · Un siniestro desistido o en estado 03 se retira de los casos a cobrar
Si el siniestro pasa de '01' a '04' (desistido), o queda en estado '03', marca el caso en DETALLE_CASOS_COBRAR con ESTADO_CASO = 'R' y GESTION = 'C'; los errores se ignoran.
```sql
(:OLD.SNA_ESTDO_SNSTRO = '01' AND :NEW.SNA_ESTDO_SNSTRO = '04') OR (:NEW.SNA_ESTDO_SNSTRO = '03')
```
**Tablas:** `DETALLE_CASOS_COBRAR`
**Líneas:** L126-L157

#### OBJ-269 · Al trasladar un caso de cobranza a jurídica se retira de los casos a cobrar
Cuando el caso se traslada de cobranza 'C' a jurídica 'J', marca el caso en DETALLE_CASOS_COBRAR con ESTADO_CASO = 'R' y GESTION = 'C' para retirarlo de los casos a cobrar; los errores se ignoran.
```sql
:OLD.SNA_TPO_CBRNZA = 'C' AND :NEW.SNA_TPO_CBRNZA = 'J'
```
**Tablas:** `DETALLE_CASOS_COBRAR`
**Líneas:** L161-L177

### TRG_AVSOS_SNSTROS_CRM

trigger · tabla `AVSOS_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar cada fila de AVSOS_SNSTROS, registra el siniestro en MIG_AVSOS_SNSTROS si aún no existe y deja un movimiento pendiente en MIG_MOVIMIENTOS_CRM para enviarlo al CRM. Al borrar un siniestro que no tiene código en CRM, elimina sus registros de migración.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_AVSOS_SNSTROS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_AVSOS_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_AVSOS_SNSTROS_CRM.trg` L15-L71

**Reglas implícitas (4):**

#### OBJ-284 · Un siniestro nuevo o modificado se registra para el CRM si aún no estaba migrado
Si el siniestro (número y ramo) no existe en MIG_AVSOS_SNSTROS, lo registra con una secuencia nueva y la fecha actual para enviarlo al CRM.
```sql
INSERTING OR UPDATING Y no existe fila en MIG_AVSOS_SNSTROS para SNA_NMRO_SNSTRO y SNA_RAM_CDGO (NO_DATA_FOUND)
```
**Tablas:** `MIG_AVSOS_SNSTROS`
**Líneas:** L21-L33

#### OBJ-285 · Al crear un siniestro se deja un movimiento de inserción pendiente para el CRM
Cada inserción de un siniestro registra un movimiento 'I' en estado 'P' (pendiente) en MIG_MOVIMIENTOS_CRM para la tabla AVSOS_SNSTROS.
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L49-L51

#### OBJ-286 · Al modificar un siniestro se deja un movimiento de actualización pendiente para el CRM
Cada actualización de un siniestro registra un movimiento 'U' en estado 'P' (pendiente) en MIG_MOVIMIENTOS_CRM para la tabla AVSOS_SNSTROS.
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L52-L54

#### OBJ-287 · Un siniestro borrado sin código en el CRM elimina su registro de migración y movimientos
Al borrar un siniestro que no tiene código de CRM (COD_RIGHTNOW nulo), elimina su registro de MIG_AVSOS_SNSTROS y los movimientos de MIG_MOVIMIENTOS_CRM en estado 'I' asociados a su secuencia de migración. Si ya tiene código en CRM no hace nada, porque el registro del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L55-L67

### TRG_NVDES_MVNTOS_RESERVA

trigger · tabla `AVSOS_SNSTROS` · COMPOUND UPDATE · por sentencia · estado ENABLED · nivel 0

**Qué hace:** Trigger compuesto sobre la actualización de SNA_ESTDO_SNSTRO o SNA_ESTDO_PGO de AVSOS_SNSTROS. Guarda por fila el número de siniestro, el ramo y los estados nuevos, y al terminar la sentencia llama a PKG_CNTROL_RESERVA.PRC_CNTROL_NVDS_RESERVA con los valores de la última fila procesada cuando el estado cumple las condiciones de reserva.
**Efecto en la forma:** Sin efecto visible para el usuario

**Fuente:** `Triggers/TRG_NVDES_MVNTOS_RESERVA.trg` L12-L41

**Reglas implícitas (1):**

#### OBJ-390 · El control de novedades de reserva se dispara según el estado del siniestro y de su pago
Dispara el control de novedades de reserva del siniestro cuando el estado es anulado ('06'), desistido ('04') o '03'; vigente ('02') con estado de pago '02'; o '09' con estado de pago '03'.
```sql
V_SNA_ESTDO_SNSTRO IN ('06','04','03') OR (V_SNA_ESTDO_SNSTRO = '02' AND V_SNA_ESTDO_PGO = '02') OR (V_SNA_ESTDO_SNSTRO = '09' AND V_SNA_ESTDO_PGO = '03')
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L26-L38

### TRG_VALDA_VLD

trigger · tabla `AVSOS_SNSTROS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar una fila de AVSOS_SNSTROS, cuando el estado del siniestro (SNA_ESTDO_SNSTRO) pasa a '04' y todavía no hay conceptos en VLRES_DDAS para ese ítem y fecha, copia a VLRES_DDAS los conceptos del siniestro tomados de VLRES_SNSTROS.
**Efecto en la forma:** Rechaza la actualización con el error -20501 si no se pudo insertar ningún concepto en VLRES_DDAS.

**Escribe:** `INSERT VLRES_DDAS`
**Lee:** `VLRES_DDAS`, `VLRES_SNSTROS`
**Lanza error:** -20501: Error insertando los conceptos en vlres_ddas al desistir el siniestro
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_VALDA_VLD.trg` L13-L39

**Reglas implícitas (3):**

#### OBJ-465 · Los conceptos de deuda se generan solo si el siniestro queda en estado 04 y no existen
Solo se generan los conceptos cuando el siniestro queda en estado '04' y no existen ya registros en VLRES_DDAS para el mismo ítem (SNA_NMRO_ITEM) y fecha (SNA_FCHA_SNSTRO).
```sql
UPDATING AND :NEW.SNA_ESTDO_SNSTRO = '04' AND COUNT(VLRES_DDAS con VLD_NMRO_SLCTUD = :NEW.SNA_NMRO_ITEM y VLD_FCHA_MRA = :NEW.SNA_FCHA_SNSTRO) = 0
```
**Tablas:** `VLRES_DDAS`
**Líneas:** L17-L24

#### OBJ-466 · Al generar conceptos de deuda se crea uno por cada valor del siniestro
Inserta en VLRES_DDAS un registro por cada concepto de VLRES_SNSTROS del siniestro (VSN_NMRO_SNSTRO = SNA_NMRO_SNSTRO), fijando ceros en tres valores, la marca 'G', el usuario conectado y la fecha del sistema.
```sql
EXISTE = 0 AND VLRES_SNSTROS.VSN_NMRO_SNSTRO = :NEW.SNA_NMRO_SNSTRO
```
**Tablas:** `VLRES_DDAS`, `VLRES_SNSTROS`
**Líneas:** L25-L30

#### OBJ-467 · Si no se genera ningún concepto de deuda para el siniestro se rechaza la operación
Rechaza la operación con el error -20501 cuando la inserción de conceptos no afecta ninguna fila.
```sql
SQL%NOTFOUND después del INSERT en VLRES_DDAS
```
**Tablas:** `VLRES_DDAS`
**Líneas:** L31-L33

### TR_ESTDO_CMPRMSO

trigger · tabla `CMPRMSOS_RNTGROS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 2

**Qué hace:** Antes de insertar o actualizar una fila de CMPRMSOS_RNTGROS, fija el estado CMR_ESTDO en 'T' cuando el compromiso tiene las marcas de reintegro y recibido en 'S'. Además, al actualizar y cambiar CMR_CDGO_FCHA o CMR_CDGO_CNCPTO, guarda en ADTRIA_CNTRLES y DTLLE_CNTRLES los valores anteriores de la fila.
**Efecto en la forma:** Cambia CMR_ESTDO a 'T' cuando se cumplen las marcas y rechaza la operación con los errores -20504, -20505 o -20500 si falla el registro de auditoría o cualquier otro paso.

**Escribe:** `INSERT ADTRIA_CNTRLES`, `INSERT DTLLE_CNTRLES`
**Sobrescribe columnas:** `CMR_ESTDO`
**Lanza error:** -20504: Error. Al Insertar en la tabla de ADTRIA_CNTRLES; -20505: Error. Al Insertar en la tabla de DTLLE_CNTRLES; -20500: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_ESTDO_CMPRMSO.trg` L15-L110

**Reglas implícitas (5):**

#### OBJ-524 · Un compromiso de reintegro ya recibido pasa automáticamente a estado T
Fuerza el estado del compromiso de reintegro a 'T' cuando está marcado como reintegro y como recibido.
```sql
:NEW.CMR_MRCA_RNTGRO = 'S' AND :NEW.CMR_MRCA_RCDO = 'S'
```
**Tablas:** `CMPRMSOS_RNTGROS`
**Líneas:** L20-L22

#### OBJ-525 · Al cambiar fecha o concepto de un compromiso de reintegro se registra la cabecera de auditoría
Al cambiar el código de fecha o el código de concepto, registra una cabecera de auditoría en ADTRIA_CNTRLES con una secuencia de SEQ_CNTRLES, la solicitud, la fecha de mora, el código de control 7, el usuario y la fecha del sistema.
```sql
UPDATING AND (:NEW.CMR_CDGO_FCHA != :OLD.CMR_CDGO_FCHA OR :NEW.CMR_CDGO_CNCPTO != :OLD.CMR_CDGO_CNCPTO)
```
**Tablas:** `ADTRIA_CNTRLES`
**Líneas:** L23-L33

#### OBJ-526 · Al cambiar fecha o concepto de un compromiso se guarda el detalle anterior para auditoría
En la misma condición de cambio, registra en DTLLE_CNTRLES un detalle por cada columna de CMPRMSOS_RNTGROS con su valor anterior (:OLD), el usuario y la fecha del sistema.
```sql
UPDATING AND (:NEW.CMR_CDGO_FCHA != :OLD.CMR_CDGO_FCHA OR :NEW.CMR_CDGO_CNCPTO != :OLD.CMR_CDGO_CNCPTO)
```
**Tablas:** `DTLLE_CNTRLES`
**Líneas:** L35-L102

#### OBJ-527 · Si falla el registro de auditoría del compromiso de reintegro se rechaza la operación
Si falla la inserción en ADTRIA_CNTRLES rechaza la operación con el error -20504, y si falla la inserción en DTLLE_CNTRLES la rechaza con el error -20505.
```sql
WHEN OTHERS en el bloque de inserción correspondiente
```
**Tablas:** `ADTRIA_CNTRLES`, `DTLLE_CNTRLES`
**Líneas:** L30-L33

#### OBJ-528 · Un error inesperado al actualizar un compromiso de reintegro se rechaza con el código -20500
Cualquier otro error no controlado del trigger se convierte en el error -20500 con el mensaje original.
```sql
WHEN OTHERS en el bloque principal
```
**Líneas:** L105-L107

### TRG_DOBLE_CRTFCDO

trigger · tabla `CRTFCDOS` · BEFORE INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar una fila en CRTFCDOS, llama al procedimiento PKG_CONSULTA_OPERACION.PRC_EXISTE_CRTFCDO con la fecha de producción del certificado (CER_FCHA_PRDCCION). El trigger no contiene la validación; esta queda en el procedimiento, cuyo código no está en el contexto.
**Efecto en la forma:** No se puede determinar: el resultado depende de PKG_CONSULTA_OPERACION.PRC_EXISTE_CRTFCDO, que no se incluye.

**Fuente:** `Triggers/TRG_DOBLE_CRTFCDO.trg` L11-L17

**Reglas implícitas (1):**

#### OBJ-340 · Antes de insertar un certificado se verifica si ya existe uno con su fecha de producción
Delega en PKG_CONSULTA_OPERACION.PRC_EXISTE_CRTFCDO la verificación del certificado a partir de su fecha de producción antes de insertarlo.
```sql
BEFORE INSERT por fila en CRTFCDOS (sin condición adicional)
```
**Líneas:** L11-L15

### TRG_DOBLE_CRTFCDO_AFT

trigger · tabla `CRTFCDOS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar una fila en CRTFCDOS, ejecuta en una transacción autónoma la función PKG_CONSULTA_OPERACION.FUN_EXISTE_CRTFCDO con la póliza del certificado (CER_NMRO_PLZA). Si la función responde 'S', lanza un error que menciona la fecha de producción (CER_FCHA_PRDCCION).
**Efecto en la forma:** Rechaza la inserción del certificado con el error -20019 cuando la función indica que existe un certificado con la misma fecha de producción.

**Lanza error:** -20019: Existe un certificado con la misma fecha de producci�n. 
**Fuente:** `Triggers/TRG_DOBLE_CRTFCDO_AFT.trg` L12-L24

**Reglas implícitas (1):**

#### OBJ-341 · No se registra un certificado si la póliza ya tiene otro con la misma fecha de producción
Impide registrar un certificado cuando FUN_EXISTE_CRTFCDO indica que ya existe uno con la misma fecha de producción para la póliza.
```sql
PKG_CONSULTA_OPERACION.FUN_EXISTE_CRTFCDO(:NEW.CER_NMRO_PLZA, V_EXISTE) = 'S'
```
**Líneas:** L18-L20

### TR_ACT_CER

trigger · tabla `CRTFCDOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar una fila de CRTFCDOS, consulta el tipo de póliza (POL_TPOPLZA) en PLZAS para la póliza del certificado (clase '00' y ramo '12'). Si la póliza es de tipo 'C' y el certificado ya salió del estado de producción '00', no permite cambiar la prima neta ni el IVA.
**Efecto en la forma:** Rechaza la actualización con el error -20019 si no se obtiene el tipo de póliza, o con el error -20020 si se intenta modificar la prima neta o el IVA de un certificado cerrado.

**Lee:** `PLZAS`
**Lanza error:** -20019: Error en el trigger TR_ACT_CER. Con el numero de la poliza.; -20020: Error en el trigger TR_ACT_CER. El certificado ya esta cerrado, no se puede real
**Fuente:** `Triggers/TR_ACT_CER.trg` L13-L37

**Reglas implícitas (2):**

#### OBJ-502 · El certificado debe pertenecer a una póliza de clase 00 y ramo 12
El certificado debe tener una póliza en PLZAS con clase '00' y ramo '12'. Si la consulta falla por cualquier causa, se rechaza la actualización.
```sql
SELECT POL_TPOPLZA FROM PLZAS WHERE POL_NMRO_PLZA = :NEW.CER_NMRO_PLZA AND POL_CDGO_CLSE = '00' AND POL_RAM_CDGO = '12' (cualquier excepción)
```
**Tablas:** `PLZAS`
**Líneas:** L18-L26

#### OBJ-503 · Un certificado de póliza tipo C no cerrado no admite cambios de prima neta ni IVA
Un certificado de póliza tipo 'C' cuyo estado de producción es distinto de '00' (cerrado) no admite cambios en el valor de la prima neta ni en el IVA.
```sql
tipo_pol = 'C' AND :OLD.CER_ESTDO_PRDCCION != '00' AND (:OLD.CER_VLOR_PRMA_NTA != :NEW.CER_VLOR_PRMA_NTA OR :OLD.CER_VLOR_IVA != :NEW.CER_VLOR_IVA)
```
**Líneas:** L27-L34

### TRG_CSNES_PLZAS_CRM

trigger · tabla `CSNES_PLZAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar, actualizar o borrar una fila de CSNES_PLZAS, mantiene las tablas de migración al CRM. Busca la fila en MIG_CSNES_PLZAS por solicitud, fecha de mora, póliza nueva y fecha de modificación. Si no existe en una inserción o actualización, la crea. Luego registra el movimiento en MIG_MOVIMIENTOS_CRM, o limpia los registros pendientes cuando se borra una fila que nunca se envió al CRM.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_CSNES_PLZAS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_CSNES_PLZAS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_CSNES_PLZAS`
**Fuente:** `Triggers/TRG_CSNES_PLZAS_CRM.trg` L15-L78

**Reglas implícitas (7):**

#### OBJ-298 · Una cesión de póliza nueva o modificada se registra para el CRM si aún no estaba migrada
Al insertar o actualizar, si la fila no está en MIG_CSNES_PLZAS la registra con la secuencia SEQ_MIG_MCRM y la fecha del sistema para que se envíe al CRM.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_CSNES_PLZAS con la misma CSP_SLCTUD, CSP_FCHA_MRA, CSP_PLZA_NUEVA y CSP_FCHA_MDFCCION (NO_DATA_FOUND)
```
**Tablas:** `MIG_CSNES_PLZAS`
**Líneas:** L21-L35

#### OBJ-299 · Al borrar una cesión de póliza se consulta si ya tiene código del CRM
Al borrar, consulta si la fila ya tiene código del CRM (COD_RIGHTNOW) en MIG_CSNES_PLZAS; si no existe, el código queda nulo.
```sql
DELETING
```
**Tablas:** `MIG_CSNES_PLZAS`
**Líneas:** L36-L49

#### OBJ-300 · Una cesión de póliza sin identificador de migración toma el consecutivo del movimiento
Si la fila no tenía identificador de migración, se usa como identificador la secuencia del movimiento.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L51-L53

#### OBJ-301 · Al crear una cesión de póliza se deja un movimiento de inserción pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de inserción (operación 'I', estado 'P') para CSNES_PLZAS.
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L54-L56

#### OBJ-302 · Al modificar una cesión de póliza se deja un movimiento de actualización pendiente al CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de actualización (operación 'U', estado 'P') para CSNES_PLZAS.
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L57-L59

#### OBJ-303 · Una cesión de póliza borrada que ya tiene código del CRM no genera movimiento
Al borrar una fila que ya tiene código del CRM no se registra ningún movimiento, porque el INSERT de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NOT NULL
```
**Líneas:** L61-L64

#### OBJ-304 · Una cesión de póliza borrada sin código del CRM elimina su registro y movimientos pendientes
Al borrar una fila sin código del CRM, elimina su registro de MIG_CSNES_PLZAS y los movimientos de MIG_MOVIMIENTOS_CRM con el mismo ID_MIG en estado 'I'.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_CSNES_PLZAS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L65-L73

### TRG_DATOS_CONTRATO

trigger · tabla `DATOS_CONTRATOS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de actualizar o borrar una fila de DATOS_CONTRATOS, guarda en DATOS_CONTRATOS_HISTORICO una copia de los valores anteriores de la fila, junto con el tipo de operación, el usuario y la fecha.
**Efecto en la forma:** Rechaza la actualización o el borrado con el error -20501 si no puede registrar el histórico.

**Escribe:** `INSERT DATOS_CONTRATOS_HISTORICO`
**Lanza error:** -20501: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DATOS_CONTRATO.trg` L15-L65

**Reglas implícitas (4):**

#### OBJ-305 · Cada registro histórico del contrato recibe un consecutivo propio
Asigna a cada registro histórico un consecutivo tomado de la secuencia SEQ_HISTORICO_CONTRATO.
```sql
Siempre (UPDATE o DELETE de DATOS_CONTRATOS)
```
**Tablas:** `DATOS_CONTRATOS_HISTORICO`
**Líneas:** L22-L24

#### OBJ-306 · El histórico del contrato distingue si el cambio fue una actualización o un borrado
Marca el histórico con la operación 'A' si es una actualización y 'B' si es un borrado.
```sql
UPDATING => 'A'; en otro caso => 'B'
```
**Tablas:** `DATOS_CONTRATOS_HISTORICO`
**Líneas:** L26-L30

#### OBJ-307 · Antes de cambiar o borrar un contrato se guarda su versión anterior en el histórico
Registra en DATOS_CONTRATOS_HISTORICO los valores :OLD de la fila (contrato, solicitud, póliza, clase, ramo, canon, cuota, usuarios y fechas de creación y modificación, entre otros), con el usuario de base de datos y la fecha del sistema.
```sql
Siempre (UPDATE o DELETE de DATOS_CONTRATOS)
```
**Tablas:** `DATOS_CONTRATOS_HISTORICO`
**Líneas:** L32-L57

#### OBJ-308 · Si falla el registro del histórico del contrato se aborta la operación
Cualquier error al registrar el histórico aborta la operación con el error -20501 y el mensaje original de Oracle.
```sql
WHEN OTHERS
```
**Tablas:** `DATOS_CONTRATOS_HISTORICO`
**Líneas:** L59-L61

### TRG_DDAS_ARRNDTRIOS_CRM

trigger · tabla `DDAS_ARRNDTRIOS` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar DAR_TPO_ARRNDTRIO, DAR_TPO_IDNTFCCION o DAR_NMRO_IDNTFCCION, o de borrar una fila de DDAS_ARRNDTRIOS, registra el valor anterior de la fila en MIG_DDAS_ARRNDTRIOS y un movimiento pendiente en MIG_MOVIMIENTOS_CRM para su migración al CRM.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `INSERT MIG_DDAS_ARRNDTRIOS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Fuente:** `Triggers/TRG_DDAS_ARRNDTRIOS_CRM.trg` L16-L40

**Reglas implícitas (5):**

#### OBJ-309 · Cada cambio en una demanda de arrendatario recibe un consecutivo de movimiento
Toma un consecutivo de la secuencia SEQ_MIG_MCRM como identificador del movimiento.
```sql
Siempre (UPDATE de las columnas indicadas o DELETE)
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L22-L22

#### OBJ-310 · El cambio en una demanda de arrendatario se clasifica como actualización o borrado
Fija el tipo de operación en 'U' para actualizaciones y 'D' para borrados.
```sql
UPDATING => 'U'; DELETING => 'D'
```
**Tablas:** `MIG_DDAS_ARRNDTRIOS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L23-L27

#### OBJ-311 · Los datos anteriores de la demanda de arrendatario se guardan en la tabla de migración
Guarda en MIG_DDAS_ARRNDTRIOS los valores anteriores (:OLD) de solicitud, fecha, tipo de arrendatario, tipo y número de identificación, con el tipo de operación y la fecha del sistema.
```sql
Siempre (UPDATE de las columnas indicadas o DELETE)
```
**Tablas:** `MIG_DDAS_ARRNDTRIOS`
**Líneas:** L29-L31

#### OBJ-312 · Cada cambio en demandas de arrendatarios genera un movimiento para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de la tabla DDAS_ARRNDTRIOS con estado 'I' y la fecha del día.
```sql
Siempre (UPDATE de las columnas indicadas o DELETE)
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L33-L34

#### OBJ-313 · Los fallos del registro de migración de arrendatarios se ignoran sin detener la operación
Cualquier error en el registro de migración se ignora en silencio, de modo que la operación sobre DDAS_ARRNDTRIOS continúa sin dejar rastro del fallo.
```sql
WHEN OTHERS
```
**Tablas:** `MIG_DDAS_ARRNDTRIOS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L36-L37

### TRG_DEUDOR_DEUDAS

trigger · tabla `DDAS_ARRNDTRIOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar DDAS_ARRNDTRIOS, cuando cambia DAR_NMRO_IDNTFCCION, propaga el nuevo número y tipo de identificación a DEUDAS_CLIENTES y/o DEUDORES según el tipo de arrendatario (DAR_TPO_ARRNDTRIO: 'P', 'I' o 'C') y deja usuario y fecha de modificación.
**Efecto en la forma:** Rechaza la operación con un error entre -20501 y -20506 si falla alguna de las actualizaciones o consultas de propagación.

**Escribe:** `UPDATE DEUDAS_CLIENTES`, `UPDATE DEUDORES`
**Lee:** `DEUDAS_CLIENTES`, `TIPOS_DEUDORES`
**Lanza error:** -20501: Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS ; -20502: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20503: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS ; -20504: Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS ; -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20506: Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS ; -20505: Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS ; -20506: Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DEUDAS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DEUDOR_DEUDAS.trg` L17-L137

**Reglas implícitas (6):**

#### OBJ-331 · Un cambio de identificación del arrendatario principal se replica en las deudas del cliente
Si cambia la identificación de un arrendatario tipo 'P', actualiza el deudor y su tipo de identificación en DEUDAS_CLIENTES para la obligación y fecha de inicio de siniestro correspondientes.
```sql
:OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'P'
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L23-L36

#### OBJ-332 · El nuevo documento del arrendatario principal se aplica solo a los deudores principales
Para tipo 'P', consulta la secuencia de la deuda en DEUDAS_CLIENTES y actualiza la identificación en DEUDORES solo para los deudores cuyo tipo tiene MARCA_PRINCIPAL = 'S' en TIPOS_DEUDORES.
```sql
:OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'P'
```
**Tablas:** `DEUDAS_CLIENTES`, `DEUDORES`, `TIPOS_DEUDORES`
**Líneas:** L38-L62

#### OBJ-333 · El arrendatario tipo I propaga su nueva identificación si no se aplicó la rama principal
Para tipo 'I', aplica la misma propagación que para 'P' (DEUDAS_CLIENTES y deudor principal en DEUDORES), pero solo si no se ejecutó antes la rama de tipo 'P'.
```sql
ENTRO = 0 AND :OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'I'
```
**Tablas:** `DEUDAS_CLIENTES`, `DEUDORES`, `TIPOS_DEUDORES`
**Líneas:** L65-L106

#### OBJ-334 · El cambio de identificación de un codeudor solo actualiza al deudor que la tenía
Para tipo 'C', consulta la secuencia de la deuda en DEUDAS_CLIENTES y actualiza en DEUDORES solo el deudor que tenía la identificación anterior (número y tipo), sin tocar DEUDAS_CLIENTES.
```sql
:OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'C'
```
**Tablas:** `DEUDAS_CLIENTES`, `DEUDORES`
**Líneas:** L108-L133

#### OBJ-335 · Toda actualización de deudas y deudores registra el usuario y la fecha de modificación
Cada actualización de DEUDAS_CLIENTES y DEUDORES fija USUARIO_MODIFICACION con el usuario de base de datos y FECHA_MODIFICACION con la fecha del sistema.
```sql
En cualquiera de las ramas 'P', 'I' o 'C' cuando cambia la identificación
```
**Tablas:** `DEUDAS_CLIENTES`, `DEUDORES`
**Líneas:** L26-L30

#### OBJ-336 · Una falla al consultar o actualizar deudas y deudores rechaza la operación con código propio
Si falla una actualización o consulta, rechaza la operación con un error específico: -20501 y -20504 (actualizar DEUDAS_CLIENTES), -20502 y -20505 (consultar la secuencia de la deuda), -20503 y -20506 (actualizar DEUDORES). Los códigos -20505 y -20506 se repiten en la rama 'C'.
```sql
WHEN OTHERS en cada bloque de consulta o actualización
```
**Tablas:** `DEUDAS_CLIENTES`, `DEUDORES`
**Líneas:** L33-L131

### TRG_INDUCCIONES_DDAS

trigger · tabla `DDAS_ARRNDTRIOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar DDAS_ARRNDTRIOS, busca en SLCTDES_ESTDIOS (a través de ARRNDTRIOS) el tipo de solicitud y la póliza de la solicitud, y registra en NVDDES_DTCRDTO una novedad de datacrédito con observación 'SOLICITUD DE INDUCCION'.
**Efecto en la forma:** Rechaza la operación con el error -20501 si falla la consulta de la solicitud o la inserción de la novedad.

**Escribe:** `INSERT NVDDES_DTCRDTO`
**Lee:** `SLCTDES_ESTDIOS`
**Lanza error:** -20501: Error insertando la solicitud en novedades datacr�dito ; -20501: Error consultando la solicitud 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_INDUCCIONES_DDAS.trg` L15-L50

**Reglas implícitas (5):**

#### OBJ-362 · Al guardar un arrendatario se consulta el tipo de solicitud y la póliza de su solicitud
Consulta el tipo de solicitud y la póliza de la solicitud del arrendatario relacionando ARRNDTRIOS con SLCTDES_ESTDIOS.
```sql
Siempre (INSERT o UPDATE de DDAS_ARRNDTRIOS)
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L21-L25

#### OBJ-363 · Con solicitud encontrada se registra una novedad de tipo 04 para el arrendatario
Inserta en NVDDES_DTCRDTO una novedad con la solicitud, fecha, tipo y número de identificación nuevos, la póliza consultada, clase de póliza '00', ramo '12', tipo de novedad '04', usuario, fecha del sistema y estado de reporte 'R'.
```sql
La consulta de la solicitud devuelve una fila
```
**Tablas:** `NVDDES_DTCRDTO`
**Líneas:** L28-L33

#### OBJ-364 · Si la novedad del arrendatario ya existe, se omite y la operación continúa
Si la novedad ya existe (clave duplicada), no hace nada y la operación continúa.
```sql
WHEN DUP_VAL_ON_INDEX
```
**Tablas:** `NVDDES_DTCRDTO`
**Líneas:** L35-L36

#### OBJ-365 · Si no se encuentra la solicitud del arrendatario, no se registra novedad y se continúa
Si la solicitud no se encuentra, no registra novedad y la operación continúa.
```sql
WHEN NO_DATA_FOUND en la consulta de la solicitud
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L42-L43

#### OBJ-366 · Otro error al registrar la novedad del arrendatario rechaza la operación con error -20501
Cualquier otro error al insertar la novedad o al consultar la solicitud rechaza la operación con el error -20501.
```sql
WHEN OTHERS
```
**Tablas:** `NVDDES_DTCRDTO`, `SLCTDES_ESTDIOS`
**Líneas:** L37-L45

### TRG_DDAS_PLZAS_CRM

trigger · tabla `DDAS_PLZAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar, actualizar o borrar una fila de DDAS_PLZAS, mantiene las tablas de migración al CRM: busca la póliza en MIG_DDAS_PLZAS (por número, clase, ramo y serie), la crea si no existe y registra un movimiento en MIG_MOVIMIENTOS_CRM. Al borrar, limpia los registros de migración que aún no se enviaron.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_DDAS_PLZAS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_DDAS_PLZAS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_DDAS_PLZAS`
**Fuente:** `Triggers/TRG_DDAS_PLZAS_CRM.trg` L15-L79

**Reglas implícitas (6):**

#### OBJ-314 · Cada cambio en una demanda de póliza recibe un consecutivo de movimiento
Toma un consecutivo de la secuencia SEQ_MIG_MCRM como identificador del movimiento.
```sql
Siempre (INSERT, UPDATE o DELETE)
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L20-L20

#### OBJ-315 · Una demanda de póliza nueva o modificada se registra para el CRM si no estaba migrada
Al insertar o actualizar, si la póliza no existe en MIG_DDAS_PLZAS, la crea con el consecutivo del movimiento y la fecha del sistema.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_DDAS_PLZAS para DDP_NMRO_PLZA, DDP_CLSE_PLZA, DDP_RAM_CDGO y DDP_SERIE
```
**Tablas:** `MIG_DDAS_PLZAS`
**Líneas:** L21-L35

#### OBJ-316 · Al borrar una demanda de póliza se consulta si ya tiene código del CRM
Al borrar, consulta si la póliza ya tiene código de CRM (COD_RIGHTNOW) en MIG_DDAS_PLZAS; si no se encuentra, deja el código en nulo.
```sql
DELETING
```
**Tablas:** `MIG_DDAS_PLZAS`
**Líneas:** L36-L50

#### OBJ-317 · Una demanda de póliza sin identificador de migración toma el consecutivo del movimiento
Si la póliza no tenía identificador de migración, usa el consecutivo del movimiento como identificador.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L51-L53

#### OBJ-318 · Al crear o modificar una demanda de póliza se deja un movimiento pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de DDAS_PLZAS con operación 'I' (inserción) o 'U' (actualización), estado 'P' y la fecha del día.
```sql
INSERTING => 'I'; UPDATING => 'U'
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L54-L59

#### OBJ-319 · Una demanda de póliza borrada sin código del CRM elimina su registro y movimientos pendientes
Al borrar una póliza que aún no tiene código de CRM, elimina su registro de MIG_DDAS_PLZAS y los movimientos de MIG_MOVIMIENTOS_CRM con estado 'I' de ese identificador de migración. Si ya tiene código de CRM no registra nada, porque el registro del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_DDAS_PLZAS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L60-L75

### TRG_VALIDA_DDPLZAS

trigger · tabla `DDAS_PLZAS` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar una fila en DDAS_PLZAS, comprueba que la fecha DDP_FCHA_MDFCCION sea la del día.
**Efecto en la forma:** Rechaza la inserción con el error -20501 si la fecha de ingreso del reintegro no es la del día.

**Lanza error:** -20501: Error, la fecha de ingreso del reintegro es diferente a la del dma
**Fuente:** `Triggers/TRG_VALIDA_DDPLZAS.trg` L11-L19

**Reglas implícitas (1):**

#### OBJ-468 · La fecha de ingreso de un reintegro debe ser la de hoy
La fecha de ingreso del reintegro (DDP_FCHA_MDFCCION) debe ser igual a la fecha actual; si no, se rechaza la inserción.
```sql
TRUNC(:NEW.DDP_FCHA_MDFCCION) != TRUNC(SYSDATE)
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L13-L15

### TR_BRRDO_DDAS_PLZAS

trigger · tabla `DDAS_PLZAS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de actualizar o borrar una fila de DDAS_PLZAS, guarda en DDAS_PLZAS_IMG una copia de los valores anteriores de la fila, junto con la fecha, el usuario y el tipo de operación ('A' si es actualización, 'D' si es borrado).
**Efecto en la forma:** Deja un histórico de la fila previa en DDAS_PLZAS_IMG sin cambiar ni impedir la operación.

**Escribe:** `INSERT DDAS_PLZAS_IMG`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_BRRDO_DDAS_PLZAS.trg` L12-L28

**Reglas implícitas (2):**

#### OBJ-509 · El histórico de deudas de pólizas marca la operación como actualización o borrado
Marca la operación del histórico como 'A' cuando la fila se actualiza y como 'D' cuando se borra.
```sql
UPDATING / DELETING (ELSE)
```
**Tablas:** `DDAS_PLZAS_IMG`
**Líneas:** L15-L19

#### OBJ-510 · Al actualizar o borrar una deuda de póliza se guarda su imagen completa anterior
Registra en DDAS_PLZAS_IMG todos los valores :OLD de la fila (DDP_NMRO_PLZA, DDP_CLSE_PLZA, DDP_RAM_CDGO, DDP_SERIE, DDP_NMRO_SLCTUD, DDP_FCHA_MRA, DDP_FCHA_DSDE, DDP_FCHA_HSTA, DDP_CNCPTO, DDP_VLOR_DDA, DDP_VLOR_PGDO, DDP_ORGEN, DDP_USRIO, DDP_FCHA_MDFCCION, DDP_PGDO, DDP_CAUSAL, DDP_DSCRPCION) más SYSDATE, USER y la operación.
```sql
BEFORE DELETE OR UPDATE, por cada fila
```
**Tablas:** `DDAS_PLZAS_IMG`
**Líneas:** L20-L25

### TR_EST_DDA_POL

trigger · tabla `DDAS_PLZAS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar o actualizar una fila de DDAS_PLZAS, cuando cambia DDP_VLOR_DDA o DDP_VLOR_PGDO respecto al valor anterior, recalcula la columna DDP_PGDO: 'N' si la deuda (DDP_VLOR_DDA) supera lo pagado (DDP_VLOR_PGDO) y 'S' en caso contrario. Cualquier error se relanza como -20501.
**Efecto en la forma:** Fija automáticamente DDP_PGDO según el saldo y rechaza la operación con el error -20501 si ocurre cualquier falla dentro del trigger.

**Sobrescribe columnas:** `DDP_PGDO`
**Lanza error:** -20501: 
**Fuente:** `Triggers/TR_EST_DDA_POL.trg` L12-L29

**Reglas implícitas (2):**

#### OBJ-529 · La deuda de póliza queda pagada o no pagada según la diferencia entre deuda y pagado
Si la deuda es mayor que lo pagado, la fila queda marcada como no pagada (DDP_PGDO = 'N'); de lo contrario queda como pagada ('S'). Se sobrescribe el valor que envíe quien ejecuta la operación.
```sql
(:OLD.DDP_VLOR_DDA != :NEW.DDP_VLOR_DDA OR :OLD.DDP_VLOR_PGDO != :NEW.DDP_VLOR_PGDO) AND :NEW.DDP_VLOR_DDA - :NEW.DDP_VLOR_PGDO > 0 => 'N', si no => 'S'
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L16-L22

#### OBJ-530 · Un error inesperado al marcar el pago de una deuda de póliza se rechaza con el código -20501
Cualquier error interno se rechaza con el error de aplicación -20501 que incluye el mensaje original (SQLERRM).
```sql
WHEN OTHERS
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L24-L26

### TR_MRCAS_CMPRMSO

trigger · tabla `DDAS_PLZAS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar una fila de DDAS_PLZAS, marca el compromiso de rentas correspondiente en CMPRMSOS_RNTGROS (mismos CMR_NMRO_SLCTUD, CMR_FCHA_MRA, CMR_FCHA_DSDE, CMR_FCHA_HSTA). En una inserción pone CMR_MRCA_RNTGRO = 'S' si el compromiso existe. En una actualización pone CMR_MRCA_RCDO = 'S' cuando DDP_VLOR_DDA es igual a DDP_VLOR_PGDO.
**Efecto en la forma:** Actualiza las marcas del compromiso en CMPRMSOS_RNTGROS y rechaza la operación con el error -20500 si ocurre cualquier falla.

**Escribe:** `UPDATE CMPRMSOS_RNTGROS`
**Lee:** `CMPRMSOS_RNTGROS`
**Lanza error:** -20500: 
**Fuente:** `Triggers/TR_MRCAS_CMPRMSO.trg` L12-L49

**Reglas implícitas (3):**

#### OBJ-538 · Al crear una deuda de póliza con compromiso de reintegro, este se marca como rentado
Al insertar una deuda de póliza que tiene un compromiso asociado, lo marca como rentado (CMR_MRCA_RNTGRO = 'S').
```sql
INSERTING AND existe un registro en CMPRMSOS_RNTGROS con la misma solicitud, fecha de mora, fecha desde y fecha hasta
```
**Tablas:** `CMPRMSOS_RNTGROS`
**Líneas:** L16-L32

#### OBJ-539 · Cuando la deuda de póliza queda totalmente pagada, el compromiso se marca como recaudado
Al actualizar una deuda de póliza cuyo valor de deuda es igual al valor pagado, marca el compromiso como recaudado (CMR_MRCA_RCDO = 'S').
```sql
UPDATING AND :NEW.DDP_VLOR_DDA = :NEW.DDP_VLOR_PGDO
```
**Tablas:** `CMPRMSOS_RNTGROS`
**Líneas:** L33-L42

#### OBJ-540 · Un error inesperado al marcar un compromiso de reintegro se rechaza con el código -20500
Cualquier error interno se rechaza con el error de aplicación -20500 que incluye el mensaje original (SQLERRM).
```sql
WHEN OTHERS
```
**Tablas:** `CMPRMSOS_RNTGROS`
**Líneas:** L44-L46

### TR_REIN_DEUDAS_CLIENTES

trigger · tabla `DDAS_PLZAS` · AFTER INSERT, DELETE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o borrar una fila de DDAS_PLZAS, consulta en PRDCTO_RCDO y VLRES_PRDCTO si el concepto (DDP_CNCPTO) es de siniestro. Si lo es, suma a DEUDAS_CLIENTES (VALOR_TOTAL_ABONOS y VALOR_ABONOS_SINI) el valor DDP_VLOR_DDA al insertar y lo resta al borrar.
**Efecto en la forma:** Ajusta los abonos de DEUDAS_CLIENTES; los errores no se rechazan, se registran como inconsistencias mediante PRC_INSERTA_INCONSISTENCIAS_D.

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Lee:** `PRDCTO_RCDO`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_REIN_DEUDAS_CLIENTES.trg` L17-L72

**Reglas implícitas (5):**

#### OBJ-541 · El concepto de la deuda determina si corresponde a un siniestro
Determina el concepto a evaluar: el nuevo al insertar y el anterior al borrar. Con él consulta el tipo de valor (vpr_tpo_vlor) en PRDCTO_RCDO y VLRES_PRDCTO para saber si es de siniestro.
```sql
INSERTING => :NEW.DDP_CNCPTO, si no => :OLD.DDP_CNCPTO; prc_cncpto_vlor = vpr_cdgo y prc_ram_cdgo = vpr_ram_cdgo
```
**Tablas:** `PRDCTO_RCDO`
**Líneas:** L21-L37

#### OBJ-542 · Si falla la consulta del tipo de concepto se registra una inconsistencia y se continúa
Si falla la consulta del tipo de concepto, no detiene la operación y registra una inconsistencia con el número de solicitud, la fecha de mora, el mensaje de error, el usuario y la fecha.
```sql
WHEN OTHERS al abrir o leer el cursor C_ES_SINIESTRO
```
**Tablas:** `PRDCTO_RCDO`
**Líneas:** L38-L42

#### OBJ-543 · Una deuda nueva por siniestro aumenta los abonos totales y de siniestro del cliente
Al insertar una deuda de concepto siniestro, aumenta VALOR_TOTAL_ABONOS y VALOR_ABONOS_SINI de la deuda del cliente en el valor DDP_VLOR_DDA.
```sql
vEsSiniestro = 'S' AND INSERTING; DEUDAS_CLIENTES con numero_obligacion = :NEW.DDP_NMRO_SLCTUD y fecha_inicio_siniestro = :NEW.DDP_FCHA_MRA
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L43-L50

#### OBJ-544 · Al borrar una deuda por siniestro se reducen los abonos totales y de siniestro del cliente
Al borrar una deuda de concepto siniestro, disminuye VALOR_TOTAL_ABONOS y VALOR_ABONOS_SINI de la deuda del cliente en el valor DDP_VLOR_DDA anterior.
```sql
vEsSiniestro = 'S' AND DELETING; DEUDAS_CLIENTES con numero_obligacion = :OLD.DDP_NMRO_SLCTUD y fecha_inicio_siniestro = :OLD.DDP_FCHA_MRA
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L56-L62

#### OBJ-545 · Si falla la actualización de abonos del cliente se registra una inconsistencia y se continúa
Si falla la actualización de DEUDAS_CLIENTES, no detiene la operación y registra una inconsistencia con el mensaje de error.
```sql
WHEN OTHERS en el UPDATE de DEUDAS_CLIENTES (inserción o borrado)
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L51-L54

### TRG_DETALLE_CASOS

trigger · tabla `DETALLE_CASOS_COBRAR` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de actualizar o borrar una fila de DETALLE_CASOS_COBRAR, inserta en HSTRCO_DETALLE_CASOS una copia de los valores anteriores del caso (secuencia, cobrador, número de siniestro, ramo, gestión, tipo de cartera, estado, fecha de asignación, valor de deuda inicial y datos de creación y modificación), con un consecutivo de SEQ_HTR_DCASOS, el usuario, la fecha y el tipo de operación.
**Efecto en la forma:** Deja un histórico de la fila previa en HSTRCO_DETALLE_CASOS sin cambiar ni impedir la operación.

**Escribe:** `INSERT HSTRCO_DETALLE_CASOS`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DETALLE_CASOS.trg` L13-L44

**Reglas implícitas (2):**

#### OBJ-322 · El histórico de casos marca 'A' si hubo actualización y 'D' si hubo borrado
Marca la operación del histórico como 'A' cuando la fila se actualiza y como 'D' cuando se borra.
```sql
UPDATING / DELETING (ELSE)
```
**Tablas:** `HSTRCO_DETALLE_CASOS`
**Líneas:** L17-L21

#### OBJ-323 · Todo cambio o borrado de un caso guarda sus valores anteriores en el histórico
Registra en HSTRCO_DETALLE_CASOS los valores :OLD de la fila, con consecutivo de SEQ_HTR_DCASOS, USER, SYSDATE y la operación, como auditoría de cambios.
```sql
BEFORE DELETE OR UPDATE, por cada fila
```
**Tablas:** `HSTRCO_DETALLE_CASOS`
**Líneas:** L23-L40

### TRG_DT_CSOS_CBRAR_SNSTROS_RN

trigger · tabla `DETALLE_CASOS_COBRAR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar una fila en DETALLE_CASOS_COBRAR, o de actualizar su COBRADOR o FECHA_ASIGNACION, busca en MIG_AVSOS_SNSTROS la secuencia del siniestro (SNA_NMRO_SNSTRO = NUMERO_SINIESTRO) e inserta en MIG_MOVIMIENTOS_CRM un movimiento de migración para la tabla 'AVSOS_SNSTROS', operación 'U' y estado 'I'.
**Efecto en la forma:** Registra un movimiento pendiente de migración al CRM; cualquier error se ignora, así que nunca impide la operación.

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_DT_CSOS_CBRAR_SNSTROS_RN.trg` L15-L35

**Reglas implícitas (2):**

#### OBJ-353 · Un cambio de cobrador o fecha de asignación del caso de cobro genera un movimiento al CRM
Cuando cambia la asignación de un caso de cobro, genera un movimiento de actualización ('U', estado 'I', fecha del día) de AVSOS_SNSTROS en MIG_MOVIMIENTOS_CRM, con un identificador de SEQ_MIG_MCRM y la secuencia de migración del siniestro.
```sql
AFTER INSERT OR UPDATE OF COBRADOR, FECHA_ASIGNACION; el siniestro existe en MIG_AVSOS_SNSTROS con SNA_NMRO_SNSTRO = :NEW.NUMERO_SINIESTRO
```
**Tablas:** `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L21-L28

#### OBJ-354 · Si el siniestro no está migrado, el movimiento del caso de cobro se omite sin aviso
Cualquier error (por ejemplo, que el siniestro no exista en MIG_AVSOS_SNSTROS) se ignora sin avisar y no se registra el movimiento.
```sql
WHEN OTHERS THEN NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L30-L32

### TRG_DIRECCIONES

trigger · tabla `DIRECCIONES` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar o borrar una fila de DIRECCIONES, guarda en DIRECCIONES_HIS una copia de los valores anteriores de la dirección (solicitud, tipo, dirección, división política, usuario, fecha de modificación, teléfono, extensión, estrato y área), junto con el usuario y la fecha del cambio.
**Efecto en la forma:** Rechaza la actualización o el borrado con el error -20550 si no se puede registrar el histórico.

**Escribe:** `INSERT DIRECCIONES_HIS`
**Lanza error:** -20550: Error en trigger trg_direcciones historico 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DIRECCIONES.trg` L14-L37

**Reglas implícitas (3):**

#### OBJ-337 · El histórico de direcciones marca 'A' si hubo actualización y 'D' si hubo borrado
Marca el histórico con operación 'A' cuando el cambio es una actualización y con 'D' cuando es un borrado.
```sql
UPDATING (operación 'A'); en otro caso (operación 'D')
```
**Tablas:** `DIRECCIONES_HIS`
**Líneas:** L19-L23

#### OBJ-338 · Todo cambio o borrado de una dirección guarda sus valores anteriores en el histórico
Registra en DIRECCIONES_HIS los valores :OLD de la dirección con un consecutivo de SEQ_DIRECCIONES_HIS, el usuario de la sesión (USER) y la fecha actual (SYSDATE).
```sql
Toda actualización o borrado de una fila de DIRECCIONES
```
**Tablas:** `DIRECCIONES_HIS`
**Líneas:** L25-L29

#### OBJ-339 · Si falla el histórico de direcciones se aborta la operación con el error -20550
Si falla el registro del histórico, aborta la operación con el error -20550 'Error en trigger trg_direcciones historico' seguido del mensaje original.
```sql
WHEN OTHERS al insertar en DIRECCIONES_HIS
```
**Tablas:** `DIRECCIONES_HIS`
**Líneas:** L30-L33

### TRG_DRCCNES_SNSTROS_RN

trigger · tabla `DIRECCIONES` · AFTER UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar DI_DIRECCION o DI_DIVPOL_CODIGO en DIRECCIONES, y solo si la dirección es de tipo 'R', registra un movimiento de actualización en MIG_MOVIMIENTOS_CRM por cada registro migrado (MIG_AVSOS_SNSTROS) de los avisos de siniestro de AVSOS_SNSTROS cuyo SNA_NMRO_ITEM es igual a DI_SOLICITUD de la dirección.
**Efecto en la forma:** Deja pendientes de envío al CRM los movimientos de los avisos de siniestro afectados, sin impedir nunca la actualización de la dirección porque cualquier error se ignora.

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `AVSOS_SNSTROS`
**Fuente:** `Triggers/TRG_DRCCNES_SNSTROS_RN.trg` L14-L39

**Reglas implícitas (4):**

#### OBJ-342 · Solo las direcciones de tipo R generan movimientos hacia el CRM
Solo se generan movimientos cuando la dirección modificada es de tipo 'R'.
```sql
:NEW.DI_TPO_DRCCION = 'R'
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L27-L33

#### OBJ-343 · Los avisos de siniestro de la solicitud de la dirección se ubican con su secuencia de migración
Ubica los avisos de siniestro de la solicitud de la dirección y toma la secuencia de migración correspondiente (cruce por SNA_NMRO_SNSTRO y SNA_RAM_CDGO).
```sql
A.SNA_NMRO_ITEM = :OLD.DI_SOLICITUD
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L16-L22

#### OBJ-344 · Cada aviso de siniestro afectado por una dirección residencial genera un movimiento pendiente al CRM
Por cada aviso encontrado inserta en MIG_MOVIMIENTOS_CRM un movimiento de tabla 'AVSOS_SNSTROS', operación 'U' y estado 'I', con un consecutivo de SEQ_MIG_MCRM y la fecha actual.
```sql
Por cada fila del cursor SEC cuando la dirección es de tipo 'R'
```
**Tablas:** `AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L28-L32

#### OBJ-345 · Un fallo al registrar el movimiento de dirección no impide actualizarla
Ignora cualquier error ocurrido en el trigger, de modo que un fallo al registrar el movimiento no afecta la actualización de la dirección.
```sql
WHEN OTHERS
```
**Líneas:** L34-L36

### TRG_DTLLE_DCMNTOS_SNSTRO_CRM

trigger · tabla `DTLLE_DCMNTOS_SNSTRO` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de DTLLE_DCMNTOS_SNSTRO, mantiene el control de migración al CRM. Registra el documento en MIG_DTLLE_DCMNTOS_SNSTRO si aún no existe y deja un movimiento pendiente en MIG_MOVIMIENTOS_CRM. Al borrar un documento que aún no tiene código en el CRM, elimina sus registros de migración.
**Efecto en la forma:** Sin efecto visible para el usuario; no rechaza la operación y solo actualiza las tablas de migración al CRM.

**Escribe:** `DELETE MIG_DTLLE_DCMNTOS_SNSTRO`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_DTLLE_DCMNTOS_SNSTRO`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_DTLLE_DCMNTOS_SNSTRO`
**Fuente:** `Triggers/TRG_DTLLE_DCMNTOS_SNSTRO_CRM.trg` L15-L71

**Reglas implícitas (7):**

#### OBJ-346 · Un documento de siniestro nuevo se registra para envío al CRM si aún no estaba migrado
Si el documento (DDS_NMRO_ITEM, DDS_CODIGO_DOCUMENTO) no está en MIG_DTLLE_DCMNTOS_SNSTRO, lo registra con una nueva secuencia de SEQ_MIG_MCRM y la fecha actual para su envío al CRM.
```sql
INSERTING OR UPDATING y NO_DATA_FOUND en MIG_DTLLE_DCMNTOS_SNSTRO
```
**Tablas:** `MIG_DTLLE_DCMNTOS_SNSTRO`
**Líneas:** L21-L33

#### OBJ-347 · Al borrar un documento de siniestro se consulta su código en el CRM
Al borrar, consulta la secuencia y el código de CRM (COD_RIGHTNOW) del documento; si no existe registro de migración deja el código en nulo.
```sql
DELETING
```
**Tablas:** `MIG_DTLLE_DCMNTOS_SNSTRO`
**Líneas:** L34-L44

#### OBJ-348 · Sin secuencia de migración previa se usa la secuencia nueva como identificador
Si no se obtuvo una secuencia de migración existente, usa como identificador de migración la secuencia nueva generada en la ejecución.
```sql
v_sec_mig IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L46-L48

#### OBJ-349 · Un documento de siniestro insertado genera un movimiento de inserción pendiente al CRM
Registra un movimiento de inserción pendiente en MIG_MOVIMIENTOS_CRM para la tabla DTLLE_DCMNTOS_SNSTRO.
```sql
INSERTING (operación 'I', estado 'I')
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L49-L51

#### OBJ-350 · Un documento de siniestro modificado genera un movimiento de actualización pendiente al CRM
Registra un movimiento de actualización pendiente en MIG_MOVIMIENTOS_CRM para la tabla DTLLE_DCMNTOS_SNSTRO.
```sql
UPDATING (operación 'U', estado 'I')
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L52-L54

#### OBJ-351 · Borrar un documento ya registrado en el CRM no genera movimiento de borrado
Al borrar un documento que ya tiene código en el CRM no genera ningún movimiento, porque el registro del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NOT NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L56-L59

#### OBJ-352 · Borrar un documento sin código en el CRM elimina su migración y movimientos pendientes
Al borrar un documento sin código en el CRM, elimina su registro de MIG_DTLLE_DCMNTOS_SNSTRO y los movimientos de MIG_MOVIMIENTOS_CRM con ese id_mig que sigan en estado 'I'.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_DTLLE_DCMNTOS_SNSTRO`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L60-L67

### TRG_HSTRCO_DTLLE_DCMNTOS

trigger · tabla `DTLLE_DCMNTOS_SNSTRO` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar o borrar una fila de DTLLE_DCMNTOS_SNSTRO, guarda en HSTRCO_DTLLE_DCMNTOS los valores anteriores de DDS_NMRO_ITEM, DDS_CODIGO_DOCUMENTO, DDS_NMRO_PLZA, USUARIO_MODIFICACION y FECHA_MODIFICACION, con el usuario y la fecha del cambio.
**Efecto en la forma:** Deja un registro histórico de cada actualización o borrado del detalle de documentos; no cambia ni rechaza la operación.

**Escribe:** `INSERT HSTRCO_DTLLE_DCMNTOS`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_HSTRCO_DTLLE_DCMNTOS.trg` L13-L35

**Reglas implícitas (2):**

#### OBJ-355 · El histórico de documentos marca 'A' si hubo actualización y 'D' si hubo borrado
Marca el histórico con operación 'A' si el cambio es una actualización y con 'D' si es un borrado.
```sql
UPDATING (operación 'A'); en otro caso (operación 'D')
```
**Tablas:** `HSTRCO_DTLLE_DCMNTOS`
**Líneas:** L18-L22

#### OBJ-356 · Todo cambio o borrado de un documento de siniestro guarda sus valores anteriores
Inserta en HSTRCO_DTLLE_DCMNTOS los valores :OLD con un consecutivo de SEQ_HSTRCO_DTLLE_DCMNTOS, el usuario de la sesión (USER), la fecha actual (SYSDATE) y la operación.
```sql
Toda actualización o borrado de una fila de DTLLE_DCMNTOS_SNSTRO
```
**Tablas:** `HSTRCO_DTLLE_DCMNTOS`
**Líneas:** L24-L31

### TRG_SECUENCIA_INCONSISTENCIAS

trigger · tabla `INCONSISTENCIAS_DEUDAS` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar una fila en INCONSISTENCIAS_DEUDAS, asigna a SECUENCIA el siguiente valor de SEQ_INCONSIS_DEUDAS, a USUARIO el usuario de la sesión (USER) y a FECHA_CREACION la fecha actual (SYSDATE).
**Efecto en la forma:** Los valores de SECUENCIA, USUARIO y FECHA_CREACION se fijan siempre en el servidor y reemplazan los que envíe quien inserta.

**Sobrescribe columnas:** `FECHA_CREACION`, `USUARIO`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_SECUENCIA_INCONSISTENCIAS.trg` L14-L27

**Reglas implícitas (2):**

#### OBJ-459 · Cada inconsistencia de deuda recibe su secuencia consecutiva al crearse
La clave SECUENCIA de cada inconsistencia de deuda se toma de la secuencia SEQ_INCONSIS_DEUDAS.
```sql
INSERTING
```
**Tablas:** `INCONSISTENCIAS_DEUDAS`
**Líneas:** L16-L19

#### OBJ-460 · Una inconsistencia de deuda nueva queda auditada con usuario y fecha de creación
Registra como auditoría el usuario de la sesión y la fecha de creación.
```sql
INSERTING
```
**Tablas:** `INCONSISTENCIAS_DEUDAS`
**Líneas:** L21-L22

### TRG_VALIDA_ERROR_DEUDA

trigger · tabla `INCONSISTENCIAS_DEUDAS` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar una fila en INCONSISTENCIAS_DEUDAS, revisa si OBSERVACIONES contiene el texto 'object no longer exists'. Si lo contiene, arma un mensaje con SOLICITUD, FECHA_MORA y OBSERVACIONES y lo envía por correo con ENVIAR_CORREO a dos destinatarios fijos, con el asunto 'Error en deuas Clientes'.
**Efecto en la forma:** Sin efecto visible para el usuario; la inserción continúa y solo se envían los correos de alerta.

**Fuente:** `Triggers/TRG_VALIDA_ERROR_DEUDA.trg` L11-L23

**Reglas implícitas (1):**

#### OBJ-469 · Un error de objeto inexistente en deudas de clientes se notifica por correo
Cuando la observación indica que un objeto ya no existe, notifica por correo el error en la tabla de deudas de clientes a dos destinatarios fijos escritos en el código.
```sql
:NEW.OBSERVACIONES LIKE '%object no longer exists%'
```
**Tablas:** `INCONSISTENCIAS_DEUDAS`
**Líneas:** L15-L19

### TRG_AUD_LIMITES

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar o borrar una fila de LMTES_IND_RSGOS, registra una auditoría del cambio: una cabecera en ADTRIA_CNTRLES y un detalle en DTLLE_CNTRLES con el valor nuevo y el anterior de LIR_LMTE_INDMNZCION.
**Efecto en la forma:** Rechaza la actualización o el borrado con el error -20500 o -20501 si no puede escribir la auditoría en ADTRIA_CNTRLES o DTLLE_CNTRLES.

**Escribe:** `INSERT ADTRIA_CNTRLES`, `INSERT DTLLE_CNTRLES`
**Lanza error:** -20500: Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites..; -20501: Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites..
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_AUD_LIMITES.trg` L16-L53

**Reglas implícitas (3):**

#### OBJ-275 · La operación auditada de límites se clasifica como actualización o borrado
Clasifica la operación auditada como 'A' si es actualización y como 'D' si es borrado.
```sql
UPDATING
```
**Tablas:** `DTLLE_CNTRLES`
**Líneas:** L23-L27

#### OBJ-276 · Todo cambio o borrado de límites de riesgo registra una cabecera de auditoría
Inserta la cabecera de auditoría con una secuencia de SEQ_CNTRLES, LIR_NMRO_ITEM y LIR_FCHA_MRA anteriores, el código de control 13, el usuario y la fecha; si falla, rechaza la operación con el error -20500.
```sql
Toda actualización o borrado de LMTES_IND_RSGOS
```
**Tablas:** `ADTRIA_CNTRLES`
**Líneas:** L29-L40

#### OBJ-277 · Todo cambio o borrado de límites de indemnización registra el detalle con valor nuevo y anterior
Inserta el detalle de auditoría con el campo LIR_LMTE_INDMNZCION, el valor nuevo (0 si es nulo) y el valor anterior; si falla, rechaza la operación con el error -20501.
```sql
Toda actualización o borrado de LMTES_IND_RSGOS
```
**Tablas:** `DTLLE_CNTRLES`
**Líneas:** L42-L49

### TRG_HSTRCO_LIMITES

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar o borrar una fila de LMTES_IND_RSGOS, guarda en HSTRCO_LMTES_IND una copia de los valores anteriores de la fila, con el usuario, la fecha y el tipo de operación.
**Efecto en la forma:** Rechaza la actualización o el borrado con el error -20500 si no puede escribir el histórico en HSTRCO_LMTES_IND.

**Escribe:** `INSERT HSTRCO_LMTES_IND`
**Lanza error:** -20500: Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites..
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_HSTRCO_LIMITES.trg` L15-L47

**Reglas implícitas (3):**

#### OBJ-357 · El histórico de límites marca 'A' al actualizar y 'D' al borrar
Marca la operación del histórico como 'A' si es actualización y como 'D' si es borrado.
```sql
UPDATING
```
**Tablas:** `HSTRCO_LMTES_IND`
**Líneas:** L22-L26

#### OBJ-358 · Todo cambio o borrado de un límite de indemnización guarda sus valores anteriores
Inserta en HSTRCO_LMTES_IND los valores :OLD de la fila (ítem, fecha de mora, póliza, clase, ramo, límite de indemnización, usuario, fechas, cantidad de pagos, observaciones, cantidad de aumento) con una secuencia de HSTRCO_LMTES_IND_SEQ, la fecha actual y el usuario de base de datos.
```sql
Toda actualización o borrado de LMTES_IND_RSGOS
```
**Tablas:** `HSTRCO_LMTES_IND`
**Líneas:** L28-L38

#### OBJ-359 · Si falla el histórico de límites de indemnización se rechaza la operación con -20500
Si el insert del histórico falla, rechaza la operación con el error -20500.
```sql
WHEN OTHERS en el insert de HSTRCO_LMTES_IND
```
**Tablas:** `HSTRCO_LMTES_IND`
**Líneas:** L40-L43

### TRG_LMTES_IND_RSGOS_CRM

trigger · tabla `LMTES_IND_RSGOS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de LMTES_IND_RSGOS, deja registrado el movimiento en MIG_MOVIMIENTOS_CRM y mantiene MIG_LMTES_IND_RSGOS para sincronizar los límites con el CRM (RightNow).
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_LMTES_IND_RSGOS`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LMTES_IND_RSGOS`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_LMTES_IND_RSGOS`
**Fuente:** `Triggers/TRG_LMTES_IND_RSGOS_CRM.trg` L15-L81

**Reglas implícitas (5):**

#### OBJ-367 · Un límite de riesgo que no está en la migración al CRM se crea con su secuencia
Si el límite no existe en MIG_LMTES_IND_RSGOS, lo crea con su secuencia para enviarlo al CRM.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_LMTES_IND_RSGOS con el mismo LIR_NMRO_ITEM, LIR_FCHA_MRA, LIR_NMRO_PLZA, LIR_CLSE_PLZA y LIR_RAM_CDGO
```
**Tablas:** `MIG_LMTES_IND_RSGOS`
**Líneas:** L21-L36

#### OBJ-368 · El límite de riesgo ya migrado conserva su identificador; si es nuevo usa el del movimiento
Si el límite ya existe en MIG_LMTES_IND_RSGOS, reutiliza su secuencia como identificador de migración; si no existe, usa la secuencia del movimiento.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_LMTES_IND_RSGOS`
**Líneas:** L53-L55

#### OBJ-369 · Insertar o actualizar un límite de riesgo deja un movimiento pendiente de envío al CRM
Registra un movimiento pendiente 'I' en MIG_MOVIMIENTOS_CRM al insertar y 'U' al actualizar.
```sql
INSERTING / UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L56-L61

#### OBJ-370 · Borrar un límite de riesgo ya enviado al CRM no genera movimiento de borrado
Al borrar un límite que ya tiene código en el CRM (COD_RIGHTNOW) no registra ningún movimiento, porque el insert del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NOT NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L62-L66

#### OBJ-371 · Borrar un límite de riesgo nunca enviado al CRM elimina su registro y movimientos pendientes
Al borrar un límite sin código en el CRM, elimina su registro de MIG_LMTES_IND_RSGOS y los movimientos con ESTADO = 'I' de ese ID_MIG en MIG_MOVIMIENTOS_CRM.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_LMTES_IND_RSGOS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L67-L77

### TR_LIMITE_DEUDAS

trigger · tabla `LMTES_IND_RSGOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar una fila de LMTES_IND_RSGOS, copia LIR_CNTDAD_PGOS a DEUDAS_CLIENTES.NUMERO_PAGOS en las filas donde NUMERO_OBLIGACION = LIR_NMRO_ITEM y FECHA_INICIO_SINIESTRO = LIR_FCHA_MRA.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_LIMITE_DEUDAS.trg` L15-L30

**Reglas implícitas (2):**

#### OBJ-531 · El número de pagos de un límite individual se copia a la deuda del cliente asociada
Sincroniza el número de pagos del límite con el de la deuda del cliente que tiene la misma obligación y fecha de inicio de siniestro.
```sql
UPDATING de LMTES_IND_RSGOS (cualquier columna)
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L19-L22

#### OBJ-532 · Si falla la sincronización de pagos con la deuda del cliente se registra una inconsistencia
Si la actualización de DEUDAS_CLIENTES falla, no rechaza la operación: registra el error como inconsistencia mediante prc_inserta_inconsistencias_d con el usuario y la fecha.
```sql
WHEN OTHERS en el UPDATE de DEUDAS_CLIENTES
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L23-L26

### TRG_LQDCNES_CRM

trigger · tabla `LQDCNES` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de LQDCNES, deja registrado el movimiento en MIG_MOVIMIENTOS_CRM y mantiene MIG_LQDCNES para sincronizar las liquidaciones con el CRM (RightNow).
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_LQDCNES`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LQDCNES`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `AVSOS_SNSTROS`, `MIG_LQDCNES`
**Fuente:** `Triggers/TRG_LQDCNES_CRM.trg` L15-L91

**Reglas implícitas (6):**

#### OBJ-372 · Una liquidación sin registro de migración se crea con el número de siniestro de su solicitud
Si la liquidación (solicitud, tipo y periodo) no existe en MIG_LQDCNES, busca el siniestro en AVSOS_SNSTROS por SNA_NMRO_ITEM = LQD_NMRO_SLCTUD y la crea en MIG_LQDCNES con ese número de siniestro.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_LQDCNES con el mismo LQD_NMRO_SLCTUD, LQD_TPO_LQDCION y LQD_PRDO
```
**Tablas:** `AVSOS_SNSTROS`, `MIG_LQDCNES`
**Líneas:** L22-L47

#### OBJ-373 · Si falla la creación de la liquidación en la migración, el error se ignora y se continúa
Si falla la búsqueda del siniestro o el insert en MIG_LQDCNES, el error se ignora y la operación sobre LQDCNES continúa.
```sql
WHEN OTHERS al consultar AVSOS_SNSTROS o insertar en MIG_LQDCNES
```
**Tablas:** `AVSOS_SNSTROS`, `MIG_LQDCNES`
**Líneas:** L33-L46

#### OBJ-374 · La liquidación ya migrada conserva su identificador; si es nueva usa el del movimiento
Si la liquidación ya existe en MIG_LQDCNES, reutiliza su secuencia como identificador de migración; si no existe, usa la secuencia del movimiento.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_LQDCNES`
**Líneas:** L62-L64

#### OBJ-375 · Insertar o actualizar una liquidación deja un movimiento pendiente de envío al CRM
Registra un movimiento pendiente 'I' en MIG_MOVIMIENTOS_CRM al insertar y 'U' al actualizar.
```sql
INSERTING / UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L66-L73

#### OBJ-376 · Borrar una liquidación ya enviada al CRM no genera movimiento de borrado
Al borrar una liquidación que ya tiene código en el CRM (COD_RIGHTNOW) no registra ningún movimiento, porque el insert del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NOT NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L74-L78

#### OBJ-377 · Borrar una liquidación nunca enviada al CRM elimina su registro y movimientos pendientes
Al borrar una liquidación sin código en el CRM, elimina su registro de MIG_LQDCNES y los movimientos con ESTADO = 'I' de ese ID_MIG en MIG_MOVIMIENTOS_CRM.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_LQDCNES`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L79-L87

### TR_LQD_FCHA

trigger · tabla `LQDCNES` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de LQDCNES, comprueba que la fecha de pago LQD_FCHA_PGO esté vigente en FCHAS_PGO y guarda una auditoría en LQDCNES_BK.
**Efecto en la forma:** Rechaza la operación con el error -20501 si la fecha de pago no está vigente, y con -20502, -20503 o -20504 si falla la consulta de la fecha o la auditoría.

**Escribe:** `INSERT LQDCNES_BK`
**Lee:** `FCHAS_PGO`
**Lanza error:** -20501: La fecha de pago no se encuentra vigente ; -20502: Error en estado de la fecha ; -20503: Error insertando auditoria en lqdcnes_bk ; -20504: Error insertando auditoria en lqdcnes_bk 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_LQD_FCHA.trg` L14-L63

**Reglas implícitas (5):**

#### OBJ-533 · Una liquidación solo se acepta si su fecha de pago está vigente
La fecha de pago de la liquidación debe estar vigente en FCHAS_PGO; si FPG_ESTDO es distinto de 'V', se rechaza la operación.
```sql
FCHAS_PGO.FPG_ESTDO != 'V' para FPG_FCHA_PGO = :NEW.LQD_FCHA_PGO
```
**Tablas:** `FCHAS_PGO`
**Líneas:** L19-L27

#### OBJ-534 · Una fecha de pago no parametrizada no impide registrar la liquidación
Si la fecha de pago no existe en FCHAS_PGO, no se valida nada y la operación continúa.
```sql
NO_DATA_FOUND al consultar FCHAS_PGO
```
**Tablas:** `FCHAS_PGO`
**Líneas:** L28-L30

#### OBJ-535 · Un error al consultar la vigencia de la fecha de pago rechaza la liquidación
Cualquier otro error al consultar el estado de la fecha rechaza la operación con el error -20502.
```sql
WHEN OTHERS al consultar FCHAS_PGO
```
**Tablas:** `FCHAS_PGO`
**Líneas:** L31-L33

#### OBJ-536 · Al crear una liquidación se guarda una copia de respaldo con sus valores nuevos
Al insertar una liquidación, guarda en LQDCNES_BK los valores nuevos (solicitud, tipo de liquidación, periodo, fecha de pago) con el usuario y la fecha; si falla, rechaza con el error -20503.
```sql
INSERTING
```
**Tablas:** `LQDCNES_BK`
**Líneas:** L36-L43

#### OBJ-537 · Al modificar o borrar una liquidación se guarda una copia de respaldo con sus valores anteriores
Al actualizar o borrar una liquidación, guarda en LQDCNES_BK los valores anteriores (solicitud, tipo de liquidación, periodo, fecha de pago) con el usuario y la fecha; si falla, rechaza con el error -20504.
```sql
UPDATING OR DELETING
```
**Tablas:** `LQDCNES_BK`
**Líneas:** L44-L52

### AUD_BRRDO

trigger · tabla `LQDCNES_DTLLE` · BEFORE DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de borrar una fila de LQDCNES_DTLLE, verifica el estado de la liquidación LQT_ESTDO_LQDCION y bloquea el borrado cuando está terminada.
**Efecto en la forma:** Rechaza el borrado con el error -20500 si la liquidación tiene estado '03'.

**Lanza error:** -20500: Error en trigger AUD_BRRDO, la liquidacion esta terminada, no la puede borrar.
**Fuente:** `Triggers/AUD_BRRDO.trg` L11-L19

**Reglas implícitas (1):**

#### OBJ-254 · No se permite borrar el detalle de una liquidación que ya está terminada
No se puede borrar un detalle de liquidación que está terminada.
```sql
:OLD.LQT_ESTDO_LQDCION = '03'
```
**Líneas:** L14-L16

### TRG_LQDCNES_DTLLE_CRM

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de LQDCNES_DTLLE, busca el registro de la liquidación en MIG_LQDCNES_DTLLE y registra el movimiento en MIG_MOVIMIENTOS_CRM para su envío al CRM. En inserción y actualización crea el registro en MIG_LQDCNES_DTLLE si no existe. En borrado, si no hay COD_RIGHTNOW, elimina los registros pendientes de migración.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_LQDCNES_DTLLE`, `DELETE MIG_MOVIMIENTOS_CRM`, `INSERT MIG_LQDCNES_DTLLE`, `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_LQDCNES_DTLLE`
**Fuente:** `Triggers/TRG_LQDCNES_DTLLE_CRM.trg` L14-L77

**Reglas implícitas (5):**

#### OBJ-378 · Un detalle de liquidación sin registro de migración se crea con secuencia nueva y fecha actual
Si la liquidación no existe en MIG_LQDCNES_DTLLE al insertar o actualizar, se crea con una secuencia nueva y la fecha actual.
```sql
(INSERTING OR UPDATING) AND NO_DATA_FOUND en MIG_LQDCNES_DTLLE por LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO y LQT_SERIE
```
**Tablas:** `MIG_LQDCNES_DTLLE`
**Líneas:** L20-L34

#### OBJ-379 · Sin secuencia de migración previa, el detalle de liquidación usa la secuencia nueva
Si no se encontró una secuencia de migración previa, se usa la secuencia nueva SEQ_MIG_MCRM como ID_MIG.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_LQDCNES_DTLLE`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L50-L52

#### OBJ-380 · Insertar un detalle de liquidación registra un movimiento de inserción pendiente para el CRM
Al insertar una liquidación se registra un movimiento 'I' con estado 'P' sobre LQDCNES_DTLLE en MIG_MOVIMIENTOS_CRM.
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L53-L55

#### OBJ-381 · Actualizar un detalle de liquidación registra un movimiento de actualización pendiente
Al actualizar una liquidación se registra un movimiento 'U' con estado 'P' sobre LQDCNES_DTLLE en MIG_MOVIMIENTOS_CRM.
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L56-L58

#### OBJ-382 · Borrar un detalle de liquidación nunca enviado al CRM elimina su registro y movimientos
Al borrar una liquidación que nunca llegó al CRM (sin COD_RIGHTNOW) se eliminan su registro en MIG_LQDCNES_DTLLE y sus movimientos pendientes con estado 'I' en MIG_MOVIMIENTOS_CRM.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_LQDCNES_DTLLE`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L59-L73

### TRG_LQDCNES_DTLLE_SNSTROS_RN

trigger · tabla `LQDCNES_DTLLE` · AFTER UPDATE · por fila · WHEN NEW.LQT_ESTDO_LQDCION = '03' · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar una fila de LQDCNES_DTLLE que queda con LQT_ESTDO_LQDCION = '03' (la condición WHEN está en la cabecera del trigger), cuenta en VLRES_LQDCION los valores de la liquidación cuyo concepto en VLRES_PRDCTO tiene VPR_ESTDO_CNTA = 'S'. Si hay alguno, registra en MIG_MOVIMIENTOS_CRM un movimiento 'U' sobre AVSOS_SNSTROS para el siniestro de la liquidación.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `INSERT MIG_MOVIMIENTOS_CRM`
**Lee:** `MIG_AVSOS_SNSTROS`, `VLRES_LQDCION`
**Fuente:** `Triggers/TRG_LQDCNES_DTLLE_SNSTROS_RN.trg` L16-L50

**Reglas implícitas (3):**

#### OBJ-383 · El movimiento al CRM solo se genera si la liquidación tiene un concepto con cuenta activa
Solo se genera el movimiento al CRM si la liquidación tiene al menos un valor cuyo concepto en VLRES_PRDCTO tiene VPR_ESTDO_CNTA = 'S'.
```sql
V_EXIS_CPTO_STRO > 0
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L23-L34

#### OBJ-384 · Una liquidación con concepto de cuenta activa marca el siniestro como actualizado para el CRM
Se registra en MIG_MOVIMIENTOS_CRM un movimiento 'U' con estado 'I' sobre AVSOS_SNSTROS, usando como ID_MIG la SECUENCIA del siniestro en MIG_AVSOS_SNSTROS.
```sql
V_EXIS_CPTO_STRO > 0
```
**Tablas:** `MIG_AVSOS_SNSTROS`, `MIG_MOVIMIENTOS_CRM`
**Líneas:** L35-L42

#### OBJ-385 · Cualquier error al avisar el siniestro se ignora y no se registra el movimiento
Cualquier error dentro del trigger se ignora sin avisar y no se registra el movimiento.
```sql
WHEN OTHERS
```
**Líneas:** L45-L47

### TRG_VALIDA_FECHA

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar una fila de LQDCNES_DTLLE, obtiene el periodo vigente con buscar_periodo y la menor fecha de pago LQD_FCHA_PGO de LQDCNES. Valida que LQT_FCHA_HSTA no supere el último día del mes de esa fecha.
**Efecto en la forma:** Rechaza la operación con los errores -20500 a -20503 si falla la consulta del periodo o de la fecha, o si la fecha hasta supera el último día del periodo.

**Lee:** `LQDCNES`
**Lanza error:** -20500: Error en trigger TRG_VALIDA_FECHA, en la consulta del periodo.. ; -20501: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. ; -20502: Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. ; -20503: Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor al �ltimo d�a del per
**Fuente:** `Triggers/TRG_VALIDA_FECHA.trg` L13-L72

**Reglas implícitas (4):**

#### OBJ-470 · Si la búsqueda del periodo devuelve un mensaje, se rechaza la operación
Si buscar_periodo devuelve un mensaje, se rechaza la operación.
```sql
MENSAJE IS NOT NULL
```
**Líneas:** L21-L24

#### OBJ-471 · La fecha de mora y el periodo se toman del dato nuevo o del anterior según la operación
La fecha de mora y el periodo se toman de :NEW al insertar y de :OLD al actualizar.
```sql
INSERTING (:NEW.LQT_FCHA_MRA, :NEW.LQT_PRDO); en otro caso :OLD
```
**Líneas:** L27-L33

#### OBJ-472 · La menor fecha de pago de la liquidación se busca con el dato nuevo y luego con el anterior
Se obtiene la menor fecha de pago de LQDCNES para la solicitud, tipo y periodo con los valores :NEW. Si no hay datos, se repite con los valores :OLD. Los demás errores se rechazan con -20501 o -20502.
```sql
SELECT MIN(LQD_FCHA_PGO) FROM LQDCNES por LQD_NMRO_SLCTUD, LQD_TPO_LQDCION y LQD_PRDO
```
**Tablas:** `LQDCNES`
**Líneas:** L36-L58

#### OBJ-473 · La fecha hasta no puede superar el último día del mes de la menor fecha de pago
La fecha hasta no puede ser mayor al último día del mes de la menor fecha de pago de la liquidación.
```sql
TO_CHAR(FECHA_MRA,'DD') = '01' AND V_PERIODO = PERIODO AND TRUNC(:NEW.LQT_FCHA_HSTA) > LAST_DAY(L_FECHA)
```
**Tablas:** `LQDCNES`
**Líneas:** L60-L68

### TR_AUD_ACTLZCION

trigger · tabla `LQDCNES_DTLLE` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de LQDCNES_DTLLE, valida la fecha hasta y guarda una copia de la fila en LQDCNES_DTLLE_BK. Si no es inserción, guarda también la imagen anterior en LQDCNES_DTLLE_IMG con usuario, fecha y operación. Cuando una liquidación pasa a estado '02' sin suspensión registrada ese día, la anota en ADTRIAS y envía un correo de aviso con ENVIAR_CORREO.
**Efecto en la forma:** Rechaza la operación con -20500 o -20501 si la fecha hasta supera el máximo programado o si falla alguna escritura de auditoría.

**Escribe:** `INSERT ADTRIAS`, `INSERT LQDCNES_DTLLE_BK`, `INSERT LQDCNES_DTLLE_IMG`
**Lee:** `AVSOS_SNSTROS`, `SSPNSNES_SNSTROS`
**Lanza error:** -20500: Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a la fecha m�xima de ; -20501: Error en trigger TR_AUD_ACTLZCION..; -20501: Error en trigger TR_AUD_ACTLZCION..; -20500: Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_IMG 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TR_AUD_ACTLZCION.trg` L19-L125

**Reglas implícitas (5):**

#### OBJ-504 · La fecha hasta de la liquidación no puede pasar del fin del mes a tres meses
La fecha hasta no puede superar el último día del mes que está 3 meses adelante de la fecha actual.
```sql
:NEW.LQT_FCHA_HSTA > LAST_DAY(ADD_MONTHS(SYSDATE,3))
```
**Líneas:** L28-L32

#### OBJ-505 · El tipo de operación auditada se define como inserción, actualización o borrado
Se determina el tipo de operación para la auditoría: 'I' inserción, 'A' actualización, 'D' borrado.
```sql
INSERTING / UPDATING / DELETING
```
**Líneas:** L34-L40

#### OBJ-506 · Todo cambio en el detalle de liquidación se copia a una tabla de respaldo
Cada inserción, actualización o borrado se copia en LQDCNES_DTLLE_BK, con valores :NEW al insertar y :OLD en los demás casos. Si falla, se rechaza la operación con -20501.
```sql
INSERTING (valores :NEW); en otro caso (valores :OLD)
```
**Tablas:** `LQDCNES_DTLLE_BK`
**Líneas:** L43-L63

#### OBJ-507 · Al actualizar o borrar el detalle de liquidación se guarda su imagen anterior
En actualización y borrado se guarda la imagen anterior de la fila en LQDCNES_DTLLE_IMG con usuario, fecha y operación. Si falla, se rechaza con -20500.
```sql
OPERACION != 'I'
```
**Tablas:** `LQDCNES_DTLLE_IMG`
**Líneas:** L64-L74

#### OBJ-508 · Al suspender una liquidación con siniestro activo sin suspensión de hoy, se audita y se avisa
Si una liquidación pasa a estado '02' (suspendida), el siniestro existe en AVSOS_SNSTROS con estado distinto de '01', '06' y '04', y no tiene suspensión en SSPNSNES_SNSTROS con fecha de actualización de hoy, se registra una auditoría en ADTRIAS y se envía un correo de aviso.
```sql
UPDATING AND :OLD.LQT_ESTDO_LQDCION != :NEW.LQT_ESTDO_LQDCION AND :NEW.LQT_ESTDO_LQDCION = '02'
```
**Tablas:** `ADTRIAS`, `AVSOS_SNSTROS`, `SSPNSNES_SNSTROS`
**Líneas:** L80-L120

### TRG_PLZAS_ANTCPDO

trigger · tabla `PLZAS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar una fila de PLZAS, comprueba que la marca POL_PAGO_ANTICIPADO sea coherente con la forma de giro POL_FRMA_GIRO, usando PKG_SINIESTROS.FUN_VALIDA_MARCA_ANTICIPADA. En actualización, si cambia la forma de giro, comprueba con PKG_SINIESTROS.FUN_VALIDA_FECHA_CERRADA que la nueva forma no tenga fechas de pago pendientes de cerrar.
**Efecto en la forma:** Rechaza la operación con los errores -20500, -20501 o -20502 si la marca de pago anticipado no corresponde a la forma de giro o si la nueva forma de giro tiene fechas de pago pendientes de cerrar.

**Lanza error:** -20500: Debe actualizar la marca de pago anticipado porque la forma de giro es anticipad; -20501: Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada; -20500: Debe actualizar la marca de pago anticipado porque la forma de giro es anticipad; -20501: Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada; -20502: Esta intentando actualizar a una forma de giro que tiene fechas de pago pendient
**Fuente:** `Triggers/TRG_PLZAS_ANTCPDO.trg` L12-L48

**Reglas implícitas (4):**

#### OBJ-391 · Una póliza sin marca de pago anticipado no admite una forma de giro anticipada
Al insertar, si la marca de pago anticipado es 'N' y la forma de giro es anticipada, se rechaza y se pide actualizar la marca.
```sql
INSERTING AND :NEW.POL_PAGO_ANTICIPADO = 'N' AND FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'S'
```
**Líneas:** L16-L20

#### OBJ-392 · Una póliza con marca de pago anticipado exige una forma de giro anticipada
Al insertar, si la marca de pago anticipado es 'S' y la forma de giro no es anticipada, se rechaza y se pide quitar la marca.
```sql
INSERTING AND :NEW.POL_PAGO_ANTICIPADO = 'S' AND FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'N'
```
**Líneas:** L21-L24

#### OBJ-393 · Cambiar la marca de pago anticipado o la forma de giro repite la validación de coherencia
Al actualizar, si cambia la marca o la forma de giro, se aplican las mismas dos validaciones de coherencia entre marca y forma de giro (errores -20500 y -20501).
```sql
UPDATING AND (:OLD.POL_PAGO_ANTICIPADO != :NEW.POL_PAGO_ANTICIPADO OR :OLD.POL_FRMA_GIRO != :NEW.POL_FRMA_GIRO)
```
**Líneas:** L25-L35

#### OBJ-394 · No se cambia la forma de giro si tiene fechas de pago pendientes de cerrar
Al actualizar, no se permite cambiar a una forma de giro que tiene fechas de pago pendientes de cerrar.
```sql
UPDATING AND :OLD.POL_FRMA_GIRO != :NEW.POL_FRMA_GIRO AND FUN_VALIDA_FECHA_CERRADA(:NEW.POL_FRMA_GIRO) = 'S'
```
**Líneas:** L37-L42

### TRG_PLZAS_CRM

trigger · tabla `PLZAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de PLZAS, deja registrado el movimiento para migrarlo al CRM. Busca la póliza en MIG_PLZAS (número, clase y ramo); si no existe al insertar o actualizar, la crea allí, y luego inserta en MIG_MOVIMIENTOS_CRM un movimiento pendiente. Al borrar una póliza que aún no tiene código RightNow, limpia sus registros de migración.
**Efecto en la forma:** No cambia ni rechaza la operación sobre PLZAS; solo genera o limpia registros de migración hacia el CRM.

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_PLZAS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_PLZAS`
**Lee:** `MIG_PLZAS`
**Fuente:** `Triggers/TRG_PLZAS_CRM.trg` L15-L75

**Reglas implícitas (7):**

#### OBJ-395 · Cada operación sobre una póliza toma un consecutivo nuevo como identificador del movimiento
Toma un consecutivo nuevo de la secuencia SEQ_MIG_MCRM como identificador del movimiento en cada operación sobre PLZAS.
```sql
INSERTING OR UPDATING OR DELETING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L20-L20

#### OBJ-396 · Una póliza que no está en la migración al CRM se registra con consecutivo y fecha actual
Si la póliza no está en MIG_PLZAS, la registra con el nuevo consecutivo y la fecha actual para que se envíe al CRM.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_PLZAS con POL_NMRO_PLZA, POL_CDGO_CLSE y POL_RAM_CDGO iguales a :NEW
```
**Tablas:** `MIG_PLZAS`
**Líneas:** L21-L34

#### OBJ-397 · Una póliza sin secuencia de migración previa usa el consecutivo del movimiento
Si la póliza no tiene secuencia de migración previa, usa el consecutivo del movimiento como identificador de migración.
```sql
V_SEC_MIG IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_PLZAS`
**Líneas:** L49-L51

#### OBJ-398 · Crear una póliza registra un movimiento de inserción pendiente para el CRM
Registra un movimiento de inserción ('I') en estado pendiente ('P') para la tabla PLZAS.
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L52-L54

#### OBJ-399 · Modificar una póliza registra un movimiento de actualización pendiente para el CRM
Registra un movimiento de actualización ('U') en estado pendiente ('P') para la tabla PLZAS.
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L55-L57

#### OBJ-400 · Borrar una póliza nunca enviada al CRM elimina su registro y movimientos pendientes
Al borrar una póliza que nunca fue enviada al CRM (sin COD_RIGHTNOW), elimina su registro de MIG_PLZAS y sus movimientos con ESTADO 'I' en MIG_MOVIMIENTOS_CRM.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_PLZAS`
**Líneas:** L63-L71

#### OBJ-401 · Al borrar una póliza ya registrada en el CRM no se genera movimiento de borrado
Al borrar una póliza que ya tiene COD_RIGHTNOW no se registra ningún movimiento (el insert del movimiento de borrado está comentado).
```sql
DELETING AND V_COD_RIGHTNOW IS NOT NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L59-L62

### TRG_PLZAS_FAC

trigger · tabla `PLZAS` · AFTER UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar una fila de PLZAS, guarda auditoría. Si cambia POL_FCTRA_MNSUAL o POL_ESTADO_PLZA, inserta un registro en ESTDOS_PLZAS. En toda actualización inserta en HSTRCOS_PLZAS una copia de los valores anteriores (:OLD) de la póliza.
**Efecto en la forma:** Rechaza la actualización con el error -20501 si no puede guardar el histórico de la póliza.

**Escribe:** `INSERT ESTDOS_PLZAS`, `INSERT HSTRCOS_PLZAS`
**Lanza error:** -20501: Error guardando auditor�a de la p�liza 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_PLZAS_FAC.trg` L13-L147

**Reglas implícitas (3):**

#### OBJ-402 · Registra el cambio de facturación mensual o de estado de la póliza con su valor anterior
Registra en ESTDOS_PLZAS el cambio de facturación mensual o de estado de la póliza, con el valor anterior de POL_FCTRA_MNSUAL (por defecto 'N'), fecha, usuario y la leyenda 'CAMBIO EN EL ESTADO DE FACTURACION MENSUAL'.
```sql
:OLD.POL_FCTRA_MNSUAL != :NEW.POL_FCTRA_MNSUAL OR :OLD.POL_ESTADO_PLZA != :NEW.POL_ESTADO_PLZA
```
**Tablas:** `ESTDOS_PLZAS`
**Líneas:** L18-L23

#### OBJ-403 · Guarda el histórico con los datos anteriores de la póliza en cada modificación
Guarda en HSTRCOS_PLZAS una imagen de los datos anteriores de la póliza (:OLD) con la fecha y el usuario de la modificación.
```sql
Toda actualización de PLZAS (AFTER UPDATE FOR EACH ROW)
```
**Tablas:** `HSTRCOS_PLZAS`
**Líneas:** L57-L129

#### OBJ-404 · Si falla el histórico de la póliza se aborta la modificación con error de auditoría
Si falla el guardado del histórico, aborta la operación con el error -20501 'Error guardando auditoría de la póliza'.
```sql
WHEN OTHERS al insertar en HSTRCOS_PLZAS
```
**Tablas:** `HSTRCOS_PLZAS`
**Líneas:** L130-L133

### TRG_RGOS_RCBOS_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar una fila de RSGOS_RCBOS, y solo si la póliza en PLZAS es de tipo 'I' (POL_TPOPLZA), copia el riesgo a la tabla auxiliar RSGOS_RCBOS_AUX_POL_IND con el tipo de movimiento tomado de POLIZAS_SIMON. En actualización, si el movimiento es una cancelación inserta una fila con las diferencias; en otro caso actualiza los valores de la fila auxiliar existente.
**Efecto en la forma:** Rechaza la operación con los errores -20001 o -20002 si no encuentra la póliza, no puede consultar el tipo de movimiento o falla el registro en la tabla auxiliar.

**Escribe:** `INSERT RSGOS_RCBOS_AUX_POL_IND`, `UPDATE RSGOS_RCBOS_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20002: Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: 
**Transacción:** ROLLBACK
**Fuente:** `Triggers/TRG_RGOS_RCBOS_AUX_POL_IND.trg` L16-L253

**Reglas implícitas (8):**

#### OBJ-444 · El riesgo exige que la póliza exista, de lo contrario se rechaza por tipo no encontrado
Exige que la póliza exista en PLZAS (número, clase y ramo del riesgo); si no, rechaza con -20001 'No se encuentra Tipo de Plza'.
```sql
No existe fila en PLZAS con POL_NMRO_PLZA = :NEW.RIR_NMRO_PLZA, POL_CDGO_CLSE = :NEW.RIR_CLSE_PLZA y POL_RAM_CDGO = :NEW.RIR_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L22-L34

#### OBJ-445 · El tratamiento de riesgos aplica solo a pólizas de tipo individual
Solo procesa pólizas de tipo individual 'I'; para otros tipos no hace nada.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L36-L36

#### OBJ-446 · El movimiento de un riesgo individual se toma de la póliza SIMON pendiente de cargue
Determina el tipo de movimiento consultando POLIZAS_SIMON (compañía 3, sección 37, ramo 486, cargue SIMON 'C', sin cargue SAI, fecha de cargue de hoy o nula, solicitud igual a RIR_NMRO_ITEM); si hay varias filas toma la de menor SECUENCIA; cualquier otro error se rechaza con -20001.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L38-L79

#### OBJ-447 · El movimiento 4, 2, 5 o 3 del riesgo se traduce a CAN, MDE, REH o REN
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L81-L89

#### OBJ-448 · Un riesgo individual nuevo se copia al auxiliar con su movimiento, incluida la rehabilitación
Al insertar un riesgo, inserta en RSGOS_RCBOS_AUX_POL_IND una copia con los valores :NEW, el tipo de movimiento y el tipo de ejecución. A diferencia de otros triggers similares, no excluye el movimiento 5 (la condición está comentada).
```sql
INSERTING AND V_TPO_PLZA = 'I'
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L91-L153

#### OBJ-449 · Al actualizar un riesgo en cancelación se registra la diferencia de valores y primas
Al actualizar un riesgo de una cancelación, inserta en RSGOS_RCBOS_AUX_POL_IND una fila con la diferencia (:NEW - :OLD) de valores asegurados, porcentaje de coaseguro, valor asegurable, prima neta y prima anual.
```sql
UPDATING AND V_TPO_PLZA = 'I' AND V_TIP_EJE = 'CAN'
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L159-L219

#### OBJ-450 · Al actualizar un riesgo sin cancelación se reemplazan sus valores asegurados y primas
Al actualizar un riesgo que no es cancelación, actualiza con los valores :NEW los valores asegurados y las primas de las filas de RSGOS_RCBOS_AUX_POL_IND con el mismo ítem, póliza, clase y ramo; si falla, lanza -20002 (el ROLLBACK y RETURN posteriores nunca se ejecutan porque el error termina el trigger antes).
```sql
UPDATING AND V_TPO_PLZA = 'I' AND V_TIP_EJE != 'CAN'
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L221-L243

#### OBJ-451 · Si falla la copia del riesgo al auxiliar se rechaza la operación
Si falla la inserción en la tabla auxiliar, rechaza con -20001 'Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud'.
```sql
WHEN OTHERS al insertar en RSGOS_RCBOS_AUX_POL_IND
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L148-L153

### TRG_RGOS_RBOS_AMP_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_AMPRO` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar una fila de RSGOS_RCBOS_AMPRO (amparos), y solo si la póliza en PLZAS es de tipo 'I', registra el movimiento en RSGOS_RCBOS_AMPRO_AUX_POL_IND con el tipo de movimiento tomado de POLIZAS_SIMON. En inserción copia los valores nuevos; en actualización inserta una fila con las diferencias de valores.
**Efecto en la forma:** Rechaza la operación con el error -20001 si no encuentra la póliza, no puede consultar el tipo de movimiento o falla el registro auxiliar.

**Escribe:** `INSERT RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_AMP_AUX_POL_IND.trg` L16-L239

**Reglas implícitas (8):**

#### OBJ-405 · Rechaza el registro de amparos si la póliza no existe
Exige que la póliza exista en PLZAS; si no, rechaza con -20001 'No se encuentra Tipo de Plza'.
```sql
No existe fila en PLZAS con POL_NMRO_PLZA = :NEW.RRA_NMRO_PLZA, POL_CDGO_CLSE = :NEW.RRA_CLSE_PLZA y POL_RAM_CDGO = :NEW.RRA_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L22-L34

#### OBJ-406 · El registro auxiliar de amparos solo aplica a pólizas individuales
Solo procesa pólizas de tipo individual 'I'.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L36-L36

#### OBJ-407 · El movimiento de un amparo se toma del cargue SIMON pendiente de su solicitud
Determina el tipo de movimiento consultando POLIZAS_SIMON (compañía 3, sección 37, ramo 486, cargue SIMON 'C', sin cargue SAI, fecha de cargue de hoy o nula, solicitud igual a RRA_NMRO_ITEM); si hay varias filas toma la de menor SECUENCIA; otro error se rechaza con -20001.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L38-L79

#### OBJ-408 · El movimiento del amparo define su ejecución: cancelación, modificación, rehabilitación o renovación
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Tablas:** `RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Líneas:** L81-L89

#### OBJ-409 · Los amparos de una rehabilitación no se registran en la tabla auxiliar
No registra nada en la tabla auxiliar cuando el tipo de movimiento es 5 (rehabilitación).
```sql
V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Líneas:** L91-L91

#### OBJ-410 · Un amparo nuevo se copia completo a la tabla auxiliar de amparos
Al insertar un amparo, inserta en RSGOS_RCBOS_AMPRO_AUX_POL_IND una copia con los valores :NEW.
```sql
INSERTING AND V_TPO_PLZA = 'I' AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Líneas:** L93-L160

#### OBJ-411 · Al actualizar un amparo se registra la diferencia de valores asegurados y primas
Al actualizar un amparo, inserta en RSGOS_RCBOS_AMPRO_AUX_POL_IND una fila con las diferencias (:NEW - :OLD) de valor asegurado total, valor asegurado faltante, prima neta y prima anual; el resto de datos viene de :OLD y el usuario y la fecha de modificación de :NEW.
```sql
UPDATING AND V_TPO_PLZA = 'I' AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Líneas:** L162-L229

#### OBJ-412 · Si falla el registro auxiliar del amparo se rechaza la operación con error
Si falla el registro en la tabla auxiliar, rechaza con -20001 'Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud'.
```sql
WHEN OTHERS al insertar en RSGOS_RCBOS_AMPRO_AUX_POL_IND
```
**Tablas:** `RSGOS_RCBOS_AMPRO_AUX_POL_IND`
**Líneas:** L155-L160

### TRG_RGOS_RBOS_AVLR_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_AVLOR` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar una fila de RSGOS_RCBOS_AVLOR (valores por amparo), y solo si la póliza en PLZAS es de tipo 'I', copia la fila a RSGOS_RCBOS_AVLOR_AUX_POL_IND con el tipo de movimiento tomado de POLIZAS_SIMON, salvo que el movimiento sea 5.
**Efecto en la forma:** Rechaza la inserción con el error -20001 si no encuentra la póliza, no puede consultar el tipo de movimiento o falla el registro auxiliar.

**Escribe:** `INSERT RSGOS_RCBOS_AVLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_AVLR_AUX_POL_IND.trg` L16-L150

**Reglas implícitas (6):**

#### OBJ-413 · Rechaza el registro de valores de recibo si la póliza no existe
Exige que la póliza exista en PLZAS; si no, rechaza con -20001 'No se encuentra Tipo de Plza'.
```sql
No existe fila en PLZAS con POL_NMRO_PLZA = :NEW.RAV_NMRO_PLZA, POL_CDGO_CLSE = :NEW.RAV_CLSE_PLZA y POL_RAM_CDGO = :NEW.RAV_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L23-L35

#### OBJ-414 · El registro auxiliar de valores de recibo solo aplica a pólizas individuales
Solo procesa pólizas de tipo individual 'I'.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L37-L37

#### OBJ-415 · El movimiento de un valor de recibo se toma del cargue SIMON pendiente de su solicitud
Determina el tipo de movimiento consultando POLIZAS_SIMON (compañía 3, sección 37, ramo 486, cargue SIMON 'C', sin cargue SAI, fecha de cargue de hoy o nula, solicitud igual a RAV_NMRO_ITEM); si hay varias filas toma la de menor SECUENCIA; otro error se rechaza con -20001.
```sql
V_TPO_PLZA = 'I' AND INSERTING
```
**Tablas:** `PLZAS`
**Líneas:** L41-L82

#### OBJ-416 · El movimiento del valor de recibo define si se cancela, modifica, rehabilita o renueva
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Tablas:** `RSGOS_RCBOS_AVLOR_AUX_POL_IND`
**Líneas:** L84-L92

#### OBJ-417 · Un valor de recibo nuevo se copia a la tabla auxiliar, salvo en rehabilitaciones
Inserta en RSGOS_RCBOS_AVLOR_AUX_POL_IND una copia de los valores :NEW (concepto, valor, prima neta, IVA, tasa) con el tipo de movimiento y de ejecución, excepto cuando el movimiento es 5.
```sql
INSERTING AND V_TPO_PLZA = 'I' AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_AVLOR_AUX_POL_IND`
**Líneas:** L94-L133

#### OBJ-418 · Si falla el registro auxiliar del valor de recibo se rechaza la operación con error
Si falla el registro en la tabla auxiliar, rechaza con -20001 'Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicitud'.
```sql
WHEN OTHERS al insertar en RSGOS_RCBOS_AVLOR_AUX_POL_IND
```
**Tablas:** `RSGOS_RCBOS_AVLOR_AUX_POL_IND`
**Líneas:** L135-L140

### TRG_RGOS_RBOS_NITS_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NITS` · AFTER INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar una fila de RSGOS_RCBOS_NITS (NITs por riesgo), y solo si la póliza en PLZAS es de tipo 'I', copia la fila a RSGOS_RCBOS_NITS_AUX_POL_IND con el tipo de movimiento tomado de POLIZAS_SIMON, salvo que el movimiento sea 5. El trigger solo se dispara en INSERT, por lo que la rama de UPDATING (L132-L168) no se ejecuta.
**Efecto en la forma:** Rechaza la inserción con el error -20001 si no encuentra la póliza, no puede consultar el tipo de movimiento o falla el registro auxiliar.

**Escribe:** `INSERT RSGOS_RCBOS_NITS_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBOS_NITS_AUX_POL_IND.trg` L16-L178

**Reglas implícitas (6):**

#### OBJ-419 · Rechaza el registro de identificaciones del recibo si la póliza no existe
Exige que la póliza exista en PLZAS; si no, rechaza con -20001 'No se encuentra Tipo de Plza'.
```sql
No existe fila en PLZAS con POL_NMRO_PLZA = :NEW.RRN_NMRO_PLZA, POL_CDGO_CLSE = :NEW.RRN_CLSE_PLZA y POL_RAM_CDGO = :NEW.RRN_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L23-L35

#### OBJ-420 · El registro auxiliar de identificaciones solo aplica a pólizas individuales
Solo procesa pólizas de tipo individual 'I'.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L37-L37

#### OBJ-421 · El movimiento de una identificación se toma del cargue SIMON pendiente de su solicitud
Determina el tipo de movimiento consultando POLIZAS_SIMON (compañía 3, sección 37, ramo 486, cargue SIMON 'C', sin cargue SAI, fecha de cargue de hoy o nula, solicitud igual a RRN_NMRO_ITEM); si hay varias filas toma la de menor SECUENCIA; otro error se rechaza con -20001.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L39-L80

#### OBJ-422 · El movimiento de la identificación define si se cancela, modifica, rehabilita o renueva
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Tablas:** `RSGOS_RCBOS_NITS_AUX_POL_IND`
**Líneas:** L82-L90

#### OBJ-423 · Una identificación nueva se copia a la tabla auxiliar, salvo en rehabilitaciones
Inserta en RSGOS_RCBOS_NITS_AUX_POL_IND una copia de los valores :NEW (identificación, ítem, certificado, póliza, tipo de NIT, usuario, fecha de modificación) con el tipo de movimiento y de ejecución, excepto cuando el movimiento es 5.
```sql
INSERTING AND V_TPO_PLZA = 'I' AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_NITS_AUX_POL_IND`
**Líneas:** L92-L130

#### OBJ-424 · Si falla el registro auxiliar de identificaciones se rechaza la operación con error
Si falla el registro en la tabla auxiliar, rechaza con -20001 'Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud'.
```sql
WHEN OTHERS al insertar en RSGOS_RCBOS_NITS_AUX_POL_IND
```
**Tablas:** `RSGOS_RCBOS_NITS_AUX_POL_IND`
**Líneas:** L125-L130

### TRG_NOV_CREAREGINOVEDAD

trigger · tabla `RSGOS_RCBOS_NVDAD` · AFTER INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar o borrar una fila en RSGOS_RCBOS_NVDAD, si la novedad es de retiro (REN_TPO_NVDAD = '02') invoca PKG_INTERFAZ_JURIDICO.PRC_RETIRO_SEGURO con el ítem, la fecha de la novedad y el usuario. Al insertar envía el indicador 'I' y al borrar envía 'D'.
**Efecto en la forma:** Notifica al módulo jurídico el registro o la eliminación de una novedad de retiro; los errores del procedimiento invocado se propagan a quien ejecuta la operación.

**Fuente:** `Triggers/TRG_NOV_CREAREGINOVEDAD.trg` L12-L36

**Reglas implícitas (2):**

#### OBJ-386 · Registrar una novedad de retiro informa el retiro del seguro a la interfaz jurídica
Al registrar una novedad de retiro, informa el retiro del seguro a la interfaz jurídica con indicador 'I'.
```sql
INSERTING AND :NEW.REN_TPO_NVDAD = '02'
```
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Líneas:** L14-L22

#### OBJ-387 · Eliminar una novedad de retiro informa su reversión a la interfaz jurídica
Al eliminar una novedad de retiro, informa a la interfaz jurídica la reversión con indicador 'D'.
```sql
DELETING AND :OLD.REN_TPO_NVDAD = '02'
```
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Líneas:** L24-L32

### TRG_RGOS_RBO_NVDAD_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NVDAD` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar una fila de RSGOS_RCBOS_NVDAD, y solo si la póliza (PLZAS.POL_TPOPLZA) es de tipo 'I', consulta en POLIZAS_SIMON el tipo de movimiento de la solicitud (REN_NMRO_ITEM) y lo traduce a tipo de ejecución. Con ello replica la novedad en RSGOS_RCBOS_NVDAD_AUX_POL_IND: en inserción copia la fila y en actualización registra la diferencia de valor.
**Efecto en la forma:** Rechaza la operación con el error -20001 si no encuentra la póliza, no puede determinar el tipo de movimiento o falla al insertar en RSGOS_RCBOS_NVDAD_AUX_POL_IND.

**Escribe:** `INSERT RSGOS_RCBOS_NVDAD_AUX_POL_IND`, `UPDATE RSGOS_RCBOS_NVDAD_AUX_POL_IND`
**Lee:** `PLZAS`, `RSGOS_RCBOS_AUX_POL_IND`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_NVDAD_AUX_POL_IND.trg` L17-L259

**Reglas implícitas (9):**

#### OBJ-425 · Rechaza la novedad de recibo si la póliza no existe
La póliza debe existir en PLZAS (por número, clase y ramo); si no, se rechaza la operación.
```sql
NO_DATA_FOUND en SELECT POL_TPOPLZA FROM PLZAS por REN_NMRO_PLZA, REN_CLSE_PLZA y REN_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L25-L37

#### OBJ-426 · La información auxiliar de novedades solo se genera para pólizas individuales
Solo se genera información auxiliar para pólizas de tipo 'I'; para otros tipos no hace nada.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L39-L255

#### OBJ-427 · El movimiento de una novedad se toma del cargue SIMON pendiente, y sin él se rechaza
Obtiene el tipo de movimiento desde POLIZAS_SIMON para la solicitud (compañía 3, sección 37, ramo 486, cargue SIMON 'C', cargue SAI nulo, fecha de cargue de hoy o nula). Si hay varias filas toma la de menor SECUENCIA. Cualquier otro error, incluida la ausencia de filas, rechaza la operación.
```sql
P.SOLICITUD = :NEW.REN_NMRO_ITEM AND ESTADO_CARGUE_SIMON = 'C' AND ESTADO_CARGUE_SAI IS NULL
```
**Líneas:** L41-L83

#### OBJ-428 · El movimiento de la novedad define si se cancela, modifica, rehabilita o renueva
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Líneas:** L85-L93

#### OBJ-429 · Las novedades de una rehabilitación no se registran en la tabla auxiliar
No registra nada auxiliar cuando el movimiento es 5 (rehabilitación).
```sql
V_TIP_MOV != 5
```
**Líneas:** L95-L253

#### OBJ-430 · Una novedad nueva se copia con sus datos a la tabla auxiliar de novedades
Al insertar una novedad, copia sus datos (fecha, amparo, ítem, certificado, póliza, clase, ramo, tipo de novedad, valor diferencia, fecha de modificación, usuario) a RSGOS_RCBOS_NVDAD_AUX_POL_IND con el tipo de movimiento y de ejecución calculados.
```sql
INSERTING AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_NVDAD_AUX_POL_IND`
**Líneas:** L97-L133

#### OBJ-431 · Al actualizar una novedad se busca la última fecha de modificación previa de la póliza
Al actualizar, busca en RSGOS_RCBOS_AUX_POL_IND la fecha de modificación más reciente de una modificación ('MDE', movimiento 2) del mismo ítem y póliza; si no la obtiene la deja nula.
```sql
UPDATING AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_AUX_POL_IND`
**Líneas:** L159-L175

#### OBJ-432 · Una cancelación sin modificación previa corrige el valor de la novedad auxiliar existente
En una cancelación sin modificación previa, actualiza REN_VLOR_DFRNCIA del registro auxiliar existente (mismo ítem, póliza, día de modificación, tipo de novedad, ejecución y amparo) con el nuevo valor.
```sql
UPDATING AND V_TIP_EJE = 'CAN' AND V_FCHA_MOD IS NULL
```
**Tablas:** `RSGOS_RCBOS_NVDAD_AUX_POL_IND`
**Líneas:** L177-L185

#### OBJ-433 · Una modificación o cancelación posterior registra la diferencia de valor de la novedad
En una modificación, o en una cancelación con modificación previa, inserta en RSGOS_RCBOS_NVDAD_AUX_POL_IND un registro con los datos anteriores (:OLD) y como valor la diferencia entre REN_VLOR_DFRNCIA nuevo y anterior; la fecha de modificación y el usuario son los nuevos.
```sql
UPDATING AND (V_TIP_EJE = 'MDE' OR (V_TIP_EJE = 'CAN' AND V_FCHA_MOD IS NOT NULL))
```
**Tablas:** `RSGOS_RCBOS_NVDAD_AUX_POL_IND`
**Líneas:** L187-L225

### TRG_RGOS_RBO_NVLOR_AUX_POL_IND

trigger · tabla `RSGOS_RCBOS_NVLOR` · AFTER INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar una fila en RSGOS_RCBOS_NVLOR, y solo si la póliza (PLZAS.POL_TPOPLZA) es de tipo 'I', consulta en POLIZAS_SIMON el tipo de movimiento de la solicitud (RNV_NMRO_ITEM) y lo traduce a tipo de ejecución. Después copia la novedad de valor a RSGOS_RCBOS_NVLOR_AUX_POL_IND.
**Efecto en la forma:** Rechaza la inserción con el error -20001 si no encuentra la póliza, no puede determinar el tipo de movimiento o falla al insertar en RSGOS_RCBOS_NVLOR_AUX_POL_IND.

**Escribe:** `INSERT RSGOS_RCBOS_NVLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_NVLOR_AUX_POL_IND.trg` L16-L141

**Reglas implícitas (5):**

#### OBJ-434 · Rechaza la novedad de valor si la póliza no existe
La póliza debe existir en PLZAS (por número, clase y ramo); si no, se rechaza la operación.
```sql
NO_DATA_FOUND en SELECT POL_TPOPLZA FROM PLZAS por RNV_NMRO_PLZA, RNV_CLSE_PLZA y RNV_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L22-L34

#### OBJ-435 · La información auxiliar de novedades de valor solo se genera para pólizas individuales
Solo se genera información auxiliar para pólizas de tipo 'I'; para otros tipos no hace nada.
```sql
V_TPO_PLZA = 'I'
```
**Tablas:** `PLZAS`
**Líneas:** L36-L137

#### OBJ-436 · El movimiento de una novedad de valor se toma del cargue SIMON pendiente, y sin él se rechaza
Obtiene el tipo de movimiento desde POLIZAS_SIMON para la solicitud (compañía 3, sección 37, ramo 486, cargue SIMON 'C', cargue SAI nulo, fecha de cargue de hoy o nula). Si hay varias filas toma la de menor SECUENCIA. Cualquier otro error, incluida la ausencia de filas, rechaza la operación.
```sql
P.SOLICITUD = :NEW.RNV_NMRO_ITEM AND ESTADO_CARGUE_SIMON = 'C' AND ESTADO_CARGUE_SAI IS NULL
```
**Líneas:** L40-L81

#### OBJ-437 · El movimiento de la novedad de valor define si se cancela, modifica, rehabilita o renueva
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Líneas:** L83-L91

#### OBJ-438 · Una novedad de valor se copia a la tabla auxiliar, salvo en rehabilitaciones
Copia la novedad de valor (fecha, amparo, ítem, certificado, póliza, clase, ramo, concepto, valor, usuario, fecha de modificación) a RSGOS_RCBOS_NVLOR_AUX_POL_IND con el tipo de movimiento y de ejecución, salvo cuando el movimiento es 5 (rehabilitación).
```sql
V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBOS_NVLOR_AUX_POL_IND`
**Líneas:** L93-L133

### TRG_RGOS_RBO_VLOR_AUX_POL_IND

trigger · tabla `RSGOS_RCBO_VLOR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar una fila en RSGOS_RCBO_VLOR, consulta el tipo de póliza en PLZAS. Solo cuando la póliza es de tipo 'I' y la operación es una inserción, consulta en POLIZAS_SIMON el tipo de movimiento de la solicitud (RHV_NMRO_ITEM) y copia el valor a RSGOS_RCBO_VLOR_AUX_POL_IND.
**Efecto en la forma:** Rechaza la operación con el error -20001 si no encuentra la póliza, no puede determinar el tipo de movimiento o falla al insertar en RSGOS_RCBO_VLOR_AUX_POL_IND.

**Escribe:** `INSERT RSGOS_RCBO_VLOR_AUX_POL_IND`
**Lee:** `PLZAS`
**Lanza error:** -20001: No se encuentra Tipo de Plza; -20001: Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND - Solicitud: ; -20001: Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud: 
**Fuente:** `Triggers/TRG_RGOS_RBO_VLOR_AUX_POL_IND.trg` L16-L136

**Reglas implícitas (5):**

#### OBJ-439 · Rechaza el histórico de valores del recibo si la póliza no existe, incluso al actualizar
La póliza debe existir en PLZAS (por número, clase y ramo); si no, se rechaza la operación, también en actualizaciones.
```sql
NO_DATA_FOUND en SELECT POL_TPOPLZA FROM PLZAS por RHV_NMRO_PLZA, RHV_CLSE_PLZA y RHV_RAM_CDGO
```
**Tablas:** `PLZAS`
**Líneas:** L22-L34

#### OBJ-440 · El histórico auxiliar de valores solo se genera al insertar y para pólizas individuales
Solo se genera información auxiliar para pólizas de tipo 'I' y únicamente en inserciones; las actualizaciones no generan nada.
```sql
V_TPO_PLZA = 'I' AND INSERTING
```
**Tablas:** `PLZAS`
**Líneas:** L36-L132

#### OBJ-441 · El tipo de movimiento del valor auxiliar se toma de la póliza SIMON pendiente de cargue
Obtiene el tipo de movimiento desde POLIZAS_SIMON para la solicitud (compañía 3, sección 37, ramo 486, cargue SIMON 'C', cargue SAI nulo, fecha de cargue de hoy o nula). Si hay varias filas toma la de menor SECUENCIA. Cualquier otro error, incluida la ausencia de filas, rechaza la operación.
```sql
P.SOLICITUD = :NEW.RHV_NMRO_ITEM AND ESTADO_CARGUE_SIMON = 'C' AND ESTADO_CARGUE_SAI IS NULL
```
**Líneas:** L40-L81

#### OBJ-442 · El movimiento 4, 2, 5 o 3 del valor auxiliar se traduce a CAN, MDE, REH o REN
Traduce el tipo de movimiento a tipo de ejecución: 4 = 'CAN', 2 = 'MDE', 5 = 'REH', 3 = 'REN'.
```sql
V_TIP_MOV IN (4, 2, 5, 3)
```
**Líneas:** L83-L91

#### OBJ-443 · Con un valor auxiliar nuevo se copia al histórico, salvo que sea rehabilitación
Copia el valor (certificado, ítem, concepto, ramo, amparo, póliza, clase, valor, fecha de modificación, usuario) a RSGOS_RCBO_VLOR_AUX_POL_IND con el tipo de movimiento y de ejecución, salvo cuando el movimiento es 5 (rehabilitación).
```sql
INSERTING AND V_TIP_MOV != 5
```
**Tablas:** `RSGOS_RCBO_VLOR_AUX_POL_IND`
**Líneas:** L93-L129

### RVI_UK

trigger · tabla `RSGOS_VGNTES` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Se dispara antes de insertar en RSGOS_VGNTES, pero su cuerpo ejecuta solo NULL. La validación de riesgo asegurado duplicado (error -20501) está comentada y por eso no se aplica.
**Efecto en la forma:** Sin efecto visible para el usuario

**Fuente:** `Triggers/RVI_UK.trg` L11-L30

### ADT_TASAS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de actualizar una fila de RSGOS_VGNTES_AMPRO, si cambia la tasa del amparo (RVA_TSA_AMPRO), guarda en ADTRIA_CMBIO_TSA los valores anteriores: amparo, ítem, póliza, certificado, prima neta, valor asegurado total y tasa, junto con el usuario y la fecha del sistema.
**Efecto en la forma:** Registra la auditoría del cambio de tasa y rechaza la actualización con el error -20101 si no puede insertarla.

**Escribe:** `INSERT ADTRIA_CMBIO_TSA`
**Lanza error:** -20101: Error al insertar Auditoria de Cambio de Tasas
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/ADT_TASAS.trg` L13-L27

**Reglas implícitas (2):**

#### OBJ-250 · Cada cambio de tasa de un amparo se audita con valores anteriores, usuario y fecha
Audita cada cambio de tasa del amparo guardando los valores anteriores (:OLD) y quién y cuándo lo hizo.
```sql
:OLD.RVA_TSA_AMPRO != :NEW.RVA_TSA_AMPRO
```
**Tablas:** `ADTRIA_CMBIO_TSA`
**Líneas:** L16-L21

#### OBJ-251 · Si falla la auditoría del cambio de tasas se cancela la actualización con error 20101
Cualquier error durante el trigger se convierte en el error -20101 'Error al insertar Auditoria de Cambio de Tasas' y cancela la actualización.
```sql
WHEN OTHERS
```
**Tablas:** `ADTRIA_CMBIO_TSA`
**Líneas:** L22-L24

### TRG_RVA_ASIS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar una fila en RSGOS_VGNTES_AMPRO, busca en TRFA_AMPROS_PRDCTO (cruzada con PLZAS) la tarifa del amparo para la póliza, clase y ramo de la fila y copia su valor fijo TAP_VLOR_FJO en RVA_VLOR_BSE_INDCE. Si no existe tarifa que cumpla las condiciones, no cambia nada.
**Efecto en la forma:** La fila insertada queda con RVA_VLOR_BSE_INDCE igual al valor fijo de la tarifa cuando existe una tarifa de tipo valor.

**Lee:** `TRFA_AMPROS_PRDCTO`
**Sobrescribe columnas:** `RVA_VLOR_BSE_INDCE`
**Fuente:** `Triggers/TRG_RVA_ASIS.trg` L13-L38

**Reglas implícitas (2):**

#### OBJ-456 · El valor base índice del amparo toma el valor fijo de la tarifa cuando esta es por valor
El valor base índice del amparo se fija con el valor fijo de la tarifa del amparo cuando la tarifa es de tipo valor.
```sql
TAP_CDGO_AMPRO = :NEW.RVA_CDGO_AMPRO AND TAP_TPO_PRCNTJE_TSA = 'V' (tarifa de la póliza, clase y ramo de la fila, con igual sucursal, compañía y tipo de póliza)
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L18-L31

#### OBJ-457 · Sin tarifa para el amparo, el valor base índice se deja sin cambios
Si no se encuentra tarifa, se ignora la situación y RVA_VLOR_BSE_INDCE no se modifica.
```sql
NO_DATA_FOUND en la consulta de TAP_VLOR_FJO
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L33-L35

### TR_CNV_ASEGURADOS

trigger · tabla `RSGOS_VGNTES_AMPRO` · BEFORE INSERT · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar un amparo en RSGOS_VGNTES_AMPRO, determina si la póliza tiene un convenio particular vigente y autorizado (con radicación en CNV_RADICACIONES, o sin radicación cuando la solicitud entra por web como inducción). Si aplica, recalcula tasa y primas del amparo con el IVA de PRMTROS, rechaza convenios retroactivos y registra el asegurado en CNV_ASEGURADOS y, en el caso web, la radicación en CNV_RADICACIONES.
**Efecto en la forma:** Ajusta RVA_TSA_AMPRO, RVA_VLOR_PRMA_NTA y RVA_VLOR_PRMA_ANUAL de la fila, registra el asegurado del convenio y rechaza la inserción con los errores -25002, -20101 o -20102 si falla alguna validación.

**Escribe:** `INSERT CNV_ASEGURADOS`, `INSERT CNV_RADICACIONES`
**Lee:** `CNV_CONVENIO_PARTICULAR`, `CNV_RADICACIONES`, `PLZAS`, `PRMTROS`
**Sobrescribe columnas:** `RVA_TSA_AMPRO`, `RVA_VLOR_PRMA_ANUAL`, `RVA_VLOR_PRMA_NTA`
**Lanza error:** -25002: Error en la B�squeda del Iva.; -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ; -20101: Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ; -20102: Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES 
**Fuente:** `Triggers/TR_CNV_ASEGURADOS.trg` L17-L253

**Reglas implícitas (11):**

#### OBJ-511 · El factor de IVA sale del parámetro más reciente, y sin él se rechaza la operación
Obtiene el factor de IVA (porcentaje/100 + 1) del parámetro más reciente; si no existe, rechaza la operación.
```sql
PRMTROS con PAR_CDGO = '4', PAR_MDLO = '6', PAR_VLOR1 = '01' y PAR_FCHA_CREACION máxima; NO_DATA_FOUND lanza -25002
```
**Tablas:** `PRMTROS`
**Líneas:** L40-L54

#### OBJ-512 · El convenio particular vigente se busca por la radicación y la póliza del amparo
Busca el convenio particular vigente asociado a la radicación de la solicitud (item) y a la póliza, clase y ramo del amparo.
```sql
CNV_RADICACIONES.SOLICITUD = :NEW.RVA_NMRO_ITEM, vigencia incluye SYSDATE, Tc.ESTADO = 'A', Cp.AUTORIZADO_TEC = 'S', Cp.AUTORIZADO_COM = 'S', Cp.ESTADO = 'V'
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`, `CNV_RADICACIONES`
**Líneas:** L59-L82

#### OBJ-513 · Sin radicación, se usa el convenio vigente como inducción si el titular lo pide por web
Si no hay radicación, busca igualmente un convenio particular vigente y autorizado para la póliza y lo trata como solicitud de inducción ('IN'); solo continúa si el usuario es el NIT de la póliza y el convenio admite novedad web.
```sql
Contador = 0 en la búsqueda por radicación AND convenio vigente encontrado AND :NEW.RVA_USRIO = Nit_Poliza AND v_Web = 'S'
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`, `PLZAS`
**Líneas:** L151-L186

#### OBJ-514 · Si el titular de la póliza no tiene novedad web en el convenio, no se aplican tasas
Cuando el usuario es el NIT de la póliza y el convenio no admite novedad web, no se aplican tasas ni se registra el asegurado en el convenio.
```sql
:NEW.RVA_USRIO = Nit_Poliza AND v_Web = 'N'
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`, `PLZAS`
**Líneas:** L88-L97

#### OBJ-515 · Un convenio no puede ser retroactivo respecto al inicio de vigencia del amparo
Un convenio no puede ser retroactivo: si el inicio de vigencia del amparo es anterior al inicio del convenio, rechaza la operación.
```sql
TRUNC(:NEW.RVA_FCHA_DSDE_ACTUAL) < v_Vigencia_Desde (error -20101)
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`
**Líneas:** L99-L101

#### OBJ-516 · Para el amparo 01 se fija la tasa del convenio y se recalculan las primas
Para el amparo '01' fija la tasa (de inducción si la solicitud es 'IN' o 'IP', de lo contrario la tasa nueva del convenio) y recalcula la prima neta y la prima anual.
```sql
:NEW.RVA_CDGO_AMPRO = '01' (tasa de inducción si v_Tipo_Solicitud IN ('IN','IP'))
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`
**Líneas:** L103-L110

#### OBJ-517 · Para el amparo 08 integral se fija la tasa integral y se descuenta la prima neta
Para el amparo '08' con convenio de amparo integral fija la tasa integral y recalcula la prima neta aplicando el porcentaje de descuento.
```sql
:NEW.RVA_CDGO_AMPRO = '08' AND v_Amparo_Integral = 'S'
```
**Tablas:** `CNV_CONVENIO_PARTICULAR`
**Líneas:** L112-L115

#### OBJ-518 · La solicitud web del titular con amparo 01 se radica en el convenio como inducción
Registra la radicación del convenio como inducción ('IN') cuando la solicitud la hace el titular de la póliza por web con el amparo '01'; ignora si ya existe.
```sql
:NEW.RVA_USRIO = Nit_Poliza AND v_Web = 'S' AND :NEW.RVA_CDGO_AMPRO = '01'
```
**Tablas:** `CNV_RADICACIONES`
**Líneas:** L118-L133

#### OBJ-519 · El amparo se registra como asegurado del convenio y se ignora si ya existe
Registra el amparo como asegurado del convenio; si el registro ya existe, lo ignora.
```sql
Convenio vigente encontrado y no se trata del caso usuario = NIT con v_Web = 'N'; DUP_VAL_ON_INDEX se ignora
```
**Tablas:** `CNV_ASEGURADOS`
**Líneas:** L135-L146

#### OBJ-520 · La rama de inducción repite el cálculo de tasas, la validación y los registros del convenio
Aplica en la rama de inducción el mismo cálculo de tasa y primas, la validación de no retroactividad y los registros en CNV_RADICACIONES y CNV_ASEGURADOS.
```sql
Contador >= 1 en la búsqueda sin radicación AND :NEW.RVA_USRIO = Nit_Poliza AND v_Web = 'S'
```
**Tablas:** `CNV_ASEGURADOS`, `CNV_RADICACIONES`
**Líneas:** L186-L236

#### OBJ-521 · Un error inesperado al insertar un asegurado del convenio rechaza la inserción
Cualquier error no controlado en el proceso rechaza la inserción con un mensaje genérico de error al insertar en CNV_ASEGURADOS.
```sql
WHEN OTHERS (error -20102)
```
**Tablas:** `CNV_ASEGURADOS`
**Líneas:** L245-L248

### TRG_AUMENTO_HOGAR

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER UPDATE · por sentencia · estado ENABLED · nivel 1

**Qué hace:** Después de actualizar RSGOS_VGNTES_AVLOR (a nivel de sentencia, no por fila), cuando el concepto de valor anterior es '01' y el valor asegurado cambió, para el amparo con tarifa externa de AMPROS_PRDCTO consulta la sucursal y compañía en PLZAS, la fecha de pago y la fecha de ingreso al seguro, y ejecuta PKG_OPERACION.PRC_AUMENTO_HOGAR con el nuevo valor asegurado. Usa los valores anteriores y nuevos guardados en PKG_OPERACION por TRG_AUMNTO_HOGAR.
**Efecto en la forma:** Dispara el procedimiento de aumento de hogar y rechaza la actualización con errores -20501 a -20506 si falla cualquiera de las consultas o el procedimiento.

**Lee:** `AMPROS_PRDCTO`, `PLZAS`
**Lanza error:** -20501: Error en consulta del amparo..; -20501: ; -20501: Erorr en prc_aumento_hogar..; -20502: Error en el valor asegurado..; -20503: La fecha de ingreso al seguro es nula..; -20504: Error en la fecha de ingreso al seguro..; -20505: Error consultando la fecha de pago de la p�liza..; -20506: Error en la consulta de la p�liza..
**Fuente:** `Triggers/TRG_AUMENTO_HOGAR.trg` L18-L119

**Reglas implícitas (6):**

#### OBJ-278 · El aumento de hogar solo aplica si el concepto es 01 y el amparo tiene tarifa externa
Solo actúa cuando el concepto de valor modificado es '01'; obtiene el amparo con tarifa externa y falla si la consulta no devuelve exactamente un amparo.
```sql
PKG_OPERACION.V_RVL_CNCPTO_VLOR = '01' AND AMPROS_PRDCTO.APR_TRFCION_EXTRNA = 'S' (error -20501 si falla)
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L33-L42

#### OBJ-279 · El aumento de hogar sigue solo si el seguro está vigente y el valor asegurado cambió
Continúa solo si el ítem tiene el seguro vigente para el amparo según FUN_VALIDA_SEGURO y el valor asegurado cambió.
```sql
V_AMPARO IS NOT NULL AND PKG_OPERACION.FUN_VALIDA_SEGURO(...) = 'S' AND PKG_OPERACION.V_RVL_VLOR != PKG_OPERACION.N_RVL_VLOR
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L43-L47

#### OBJ-280 · Para el aumento de hogar se toman la sucursal y la compañía de la póliza
Toma la sucursal y la compañía de la póliza para pasarlas al proceso de aumento; si falla la consulta, rechaza con -20506.
```sql
PLZAS.POL_NMRO_PLZA = PKG_OPERACION.V_RVL_NMRO_PLZA
```
**Tablas:** `PLZAS`
**Líneas:** L48-L52

#### OBJ-281 · Sin fecha de ingreso al seguro del ítem se rechaza el aumento de hogar
Exige que la fecha de ingreso al seguro del ítem exista; si es nula, rechaza la operación con -20503.
```sql
V_FECHA_INGRESO IS NULL
```
**Líneas:** L56-L59

#### OBJ-282 · El aumento de hogar se rechaza si el cálculo con el valor asegurado devuelve un mensaje
Calcula el valor asegurado de hogar y ejecuta PRC_AUMENTO_HOGAR con el periodo de pago, la fecha de ingreso y ese valor; si devuelve un mensaje, rechaza la operación con -20501.
```sql
V_FECHA_INGRESO IS NOT NULL; V_MENSAJE IS NOT NULL tras PRC_AUMENTO_HOGAR
```
**Tablas:** `AMPROS_PRDCTO`, `PLZAS`
**Líneas:** L60-L90

#### OBJ-283 · Los fallos al calcular valor asegurado, fechas o consultar la póliza se informan con error propio
Los errores al calcular el valor asegurado, la fecha de ingreso, la fecha de pago o consultar la póliza se convierten en errores específicos.
```sql
WHEN OTHERS en cada bloque: -20502 valor asegurado, -20504 fecha de ingreso, -20505 fecha de pago, -20506 consulta de la póliza
```
**Tablas:** `PLZAS`
**Líneas:** L91-L109

### TRG_AUMNTO_HOGAR

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de actualizar cada fila de RSGOS_VGNTES_AVLOR, copia los valores anteriores (:OLD) y nuevos (:NEW) de sus columnas (amparo, ramo, ítem, póliza, clase, concepto de valor, valor, usuario, fecha de modificación, primas, IVA y tasa) a las variables V_ y N_ de PKG_OPERACION. No lee ni escribe tablas.
**Efecto en la forma:** Sin efecto visible para el usuario

**Fuente:** `Triggers/TRG_AUMNTO_HOGAR.trg` L11-L45

### TRG_BIU_RSGOS_VGNTES_AVLOR_RVA

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar o actualizar cada fila de RSGOS_VGNTES_AVLOR, verifica en CG_REF_CODES si la funcionalidad de registro de novedades está activa (RV_DOMAIN = 'REGISTRO_NOVEDADES' y RV_LOW_VALUE = 'A'). Si lo está, impide registrar valores negativos en RVL_VLOR.
**Efecto en la forma:** Rechaza la operación con el error -20010 si la funcionalidad está activa y RVL_VLOR es negativo.

**Lee:** `CG_REF_CODES`
**Lanza error:** -20010: No se permite registrar valores negativos para las solicitudes.
**Fuente:** `Triggers/TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.trg` L13-L34

**Reglas implícitas (1):**

#### OBJ-288 · Con el registro de novedades activo no se aceptan valores negativos en las solicitudes
Si la funcionalidad de registro de novedades está activa, no se permiten valores negativos en las solicitudes.
```sql
COUNT(CG_REF_CODES con RV_DOMAIN = 'REGISTRO_NOVEDADES' AND RV_LOW_VALUE = 'A') > 0 AND :NEW.RVL_VLOR < 0
```
**Tablas:** `CG_REF_CODES`
**Líneas:** L17-L30

### TRG_DEUDA_VASGRDO

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar o borrar una fila de RSGOS_VGNTES_AVLOR, recorre las filas de DEUDAS_CLIENTES de la misma obligación (ítem) cuyo ESTADO_SINIESTRO no sea '03', '04' ni '06' y sincroniza sus valores asegurados: los actualiza al nuevo valor cuando se modifica y los pone en 0 cuando se elimina. Usa los valores guardados en PKG_OPERACION por TRG_AUMNTO_HOGAR.
**Efecto en la forma:** Actualiza los valores asegurados en DEUDAS_CLIENTES y rechaza la operación con el error -20506 si esa actualización falla.

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Lee:** `DEUDAS_CLIENTES`
**Lanza error:** -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado admon en deudas clientes en TRG_DEUDA_VASGRDO; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .; -20506: Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .
**Fuente:** `Triggers/TRG_DEUDA_VASGRDO.trg` L14-L120

**Reglas implícitas (7):**

#### OBJ-324 · Las deudas de una obligación excluyen siniestros en estado 03, 04 o 06
Solo se consideran las deudas de la obligación cuyo siniestro no está en los estados '03', '04' o '06'.
```sql
NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM AND ESTADO_SINIESTRO NOT IN ('03','04','06')
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L16-L30

#### OBJ-325 · Al cambiar un amparo básico con concepto 01 se ajusta la cuota asegurada de la deuda
Al modificar el valor de un amparo básico con concepto '01', actualiza el valor de cuota asegurada y actual de la deuda al nuevo valor.
```sql
UPDATING AND TIPO_AMPARO = 'B' AND V_RVL_CNCPTO_VLOR = '01' AND V_RVL_VLOR != N_RVL_VLOR
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L33-L46

#### OBJ-326 · Al cambiar un amparo básico con otro concepto se ajusta la administración de la deuda
Al modificar el valor de un amparo básico con otro concepto, actualiza el valor de administración asegurado y actual de la deuda al nuevo valor.
```sql
UPDATING AND TIPO_AMPARO = 'B' AND V_RVL_CNCPTO_VLOR != '01' AND V_RVL_VLOR != N_RVL_VLOR
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L47-L60

#### OBJ-327 · Al cambiar un amparo no básico se ajusta la cuota asegurada de la deuda coincidente
Al modificar el valor de un amparo no básico que coincide con el amparo de la deuda, actualiza el valor de cuota asegurada y actual de la deuda.
```sql
UPDATING AND TIPO_AMPARO != 'B' AND V_RVL_CDGO_AMPRO = APR_CDGO_AMPRO AND V_RVL_VLOR != N_RVL_VLOR
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L61-L76

#### OBJ-328 · Al eliminar un amparo básico con concepto 01 la cuota asegurada de la deuda queda en 0
Al eliminar un amparo básico con concepto '01', pone en 0 el valor de cuota asegurada de la deuda.
```sql
DELETING AND TIPO_AMPARO = 'B' AND V_RVL_CNCPTO_VLOR = '01'
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L78-L88

#### OBJ-329 · Al eliminar un amparo básico con otro concepto la administración asegurada queda en 0
Al eliminar un amparo básico con otro concepto, pone en 0 el valor de administración asegurado de la deuda.
```sql
DELETING AND TIPO_AMPARO = 'B' AND V_RVL_CNCPTO_VLOR != '01'
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L89-L99

#### OBJ-330 · Al eliminar un amparo no básico la cuota asegurada de la deuda coincidente queda en 0
Al eliminar un amparo no básico que coincide con el amparo de la deuda, pone en 0 el valor de cuota asegurada de la deuda.
```sql
DELETING AND TIPO_AMPARO != 'B' AND V_RVL_CDGO_AMPRO = APR_CDGO_AMPRO
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L100-L112

### TR_VLOR_RVA

trigger · tabla `RSGOS_VGNTES_AVLOR` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Antes de insertar o actualizar cada fila de RSGOS_VGNTES_AVLOR, consulta en RSGOS_VGNTES_VLRES el valor (RVV_VLOR) del concepto indicado en las variables de PKG_OPERACION y lo compara con el valor que llega en el paquete. Además rechaza el concepto '01' cuando su valor es cero. El bloque de consulta está protegido por una condición sobre N_RVL_NMRO_PLZA (menor que 100000, menor que 9000 y mayor que 9999 a la vez) que ningún valor puede cumplir, por lo que ese bloque nunca se ejecuta.
**Efecto en la forma:** Rechaza la operación con los errores -20010, -20011 o -20012 si el valor del concepto no existe, no coincide o es cero para el concepto '01'.

**Lee:** `RSGOS_VGNTES_VLRES`
**Lanza error:** -20010: Error en el trigger. El valor de la tabla de valores no existe.; -20011: Error en el trigger consultando el valor de la tabla de valores no existe.; -20012: Error en la transaccion. El valor del concepto en la tabla de valores no es igua; -20012: Error en la transaccion. El valor del concepto no puede ser cero.
**Fuente:** `Triggers/TR_VLOR_RVA.trg` L14-L51

**Reglas implícitas (3):**

#### OBJ-546 · El valor de un concepto debe existir en los riesgos vigentes de pólizas de menos de 100000
El valor del concepto debe existir en RSGOS_VGNTES_VLRES para el ítem, póliza, clase de póliza, ramo y concepto del paquete PKG_OPERACION; si no existe o la consulta falla, se rechaza la operación.
```sql
PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND PKG_OPERACION.N_RVL_NMRO_PLZA > 9999)
```
**Tablas:** `RSGOS_VGNTES_VLRES`
**Líneas:** L18-L34

#### OBJ-547 · Un cambio en el valor del concepto debe coincidir con el valor registrado en el riesgo vigente
Si el valor del paquete cambió (V_RVL_VLOR distinto de N_RVL_VLOR), el valor registrado en RSGOS_VGNTES_VLRES debe ser igual al nuevo valor; si no, se rechaza con el error -20012.
```sql
PKG_OPERACION.V_RVL_VLOR <> PKG_OPERACION.N_RVL_VLOR AND VALOR <> PKG_OPERACION.N_RVL_VLOR
```
**Tablas:** `RSGOS_VGNTES_VLRES`
**Líneas:** L36-L40

#### OBJ-548 · El valor del concepto 01 no puede ser cero
El valor del concepto '01' no puede ser cero; si lo es, se rechaza con el error -20012.
```sql
PKG_OPERACION.N_RVL_CNCPTO_VLOR = '01' AND PKG_OPERACION.N_RVL_VLOR = 0
```
**Líneas:** L44-L46

### TR_VLOR_RVL

trigger · tabla `RSGOS_VGNTES_AVLOR` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 1

**Qué hace:** Después de insertar o actualizar cada fila de RSGOS_VGNTES_AVLOR, verifica que el valor asegurado total del amparo (RVA_VLOR_ASGRDO_TTAL en RSGOS_VGNTES_AMPRO) sea igual a la suma de los valores (RVV_VLOR) de RSGOS_VGNTES_VLRES de los conceptos asociados al amparo, excluyendo el concepto base de VLRES_PRDCTO (VPR_VLOR_BASE). Usa las variables de PKG_OPERACION como llaves. El bloque está protegido por una condición sobre N_RVL_NMRO_PLZA (menor que 100000, menor que 9000 y mayor que 9999 a la vez) que ningún valor puede cumplir, por lo que nunca se ejecuta.
**Efecto en la forma:** Rechaza la operación con un error entre -20501 y -20507 si falta la parametrización, el amparo o los valores, o si el valor asegurado no iguala la suma de los conceptos.

**Lee:** `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_VLRES`, `VLRES_PRDCTO`
**Lanza error:** -20501: No encontr� la parametrizaci�n del concepto ; -20502: Error obteniendo el valor base del concepto ; -20503: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amparos no existe.; -20504: Error en el trigger TR_VLOR_RVL. Consultando el valor de la tabla de Amparos no ; -20505: Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlres no existe.; -20506: Error en el trigger TR_VLOR_RVL. Consultando el valor total de la tabla vlres no; -20507: Error en la trigger TR_VLOR_RVL. El valor asegurado no es igual a la suma de los
**Fuente:** `Triggers/TR_VLOR_RVL.trg` L17-L80

**Reglas implícitas (4):**

#### OBJ-549 · El concepto de valor debe estar parametrizado en el producto y aporta el valor base
El concepto de valor debe tener parametrización en VLRES_PRDCTO; de ella se toma el valor base (VPR_VLOR_BASE). Si no existe se rechaza con -20501, y con -20502 ante otro error de consulta.
```sql
PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND PKG_OPERACION.N_RVL_NMRO_PLZA > 9999)
```
**Tablas:** `VLRES_PRDCTO`
**Líneas:** L23-L36

#### OBJ-550 · El amparo debe existir en los riesgos vigentes y aporta el valor asegurado total
El amparo debe existir en RSGOS_VGNTES_AMPRO para el amparo, ramo, ítem, póliza y clase de póliza del paquete; de él se toma el valor asegurado total. Si no existe se rechaza con -20503, y con -20504 ante otro error de consulta.
```sql
PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND PKG_OPERACION.N_RVL_NMRO_PLZA > 9999)
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L38-L52

#### OBJ-551 · Se suman los valores de los conceptos del amparo distintos del valor base
Suma los valores de RSGOS_VGNTES_VLRES del ítem, póliza, clase de póliza y ramo, cuyos conceptos pertenecen al amparo y son distintos del valor base. Los errores de consulta se rechazan con -20505 y -20506.
```sql
PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND PKG_OPERACION.N_RVL_NMRO_PLZA > 9999)
```
**Tablas:** `RSGOS_VGNTES_VLRES`
**Líneas:** L54-L71

#### OBJ-552 · El valor asegurado del amparo debe ser igual a la suma de sus conceptos
El valor asegurado total del amparo debe ser igual a la suma de los valores de los conceptos (los nulos cuentan como cero); si no, se rechaza con el error -20507.
```sql
NVL(VALOR_A,0) <> NVL(VALOR_V,0)
```
**Tablas:** `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_VLRES`
**Líneas:** L73-L75

### TRG_CNTRTOS_DEUDAS

trigger · tabla `RSGOS_VGNTES_CNTRTOS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar o actualizar cada fila de RSGOS_VGNTES_CNTRTOS, copia a DEUDAS_CLIENTES los datos del contrato que cambiaron (fecha de inicio, tipo y monto de incremento, cuota y administración iniciales, plazo inicial, tipo y porcentaje de incremento de administración). Ubica la deuda por NUMERO_OBLIGACION (RVC_NMRO_ITEM) y NUMERO_POLIZA (RVC_NMRO_PLZA).
**Efecto en la forma:** Mantiene sincronizada DEUDAS_CLIENTES con el contrato; si una actualización falla, registra la inconsistencia y rechaza la operación con el error -20500.

**Escribe:** `UPDATE DEUDAS_CLIENTES`
**Lanza error:** -20500: ; -20500: ; -20500: ; -20500: ; -20500: ; -20500: ; -20500: ; -20500: 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_CNTRTOS_DEUDAS.trg` L15-L159

**Reglas implícitas (9):**

#### OBJ-289 · El cambio de fecha de inicio del contrato se replica en la deuda del cliente
Actualiza la fecha de inicio del contrato en DEUDAS_CLIENTES cuando cambia.
```sql
NVL(:OLD.RVC_FCHA_INCCION_CNTRTO, TO_DATE('01/01/1900','DD/MM/YYYY')) != :NEW.RVC_FCHA_INCCION_CNTRTO
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L30-L44

#### OBJ-290 · El cambio del tipo de incremento del contrato se replica como incremento pactado en la deuda
Actualiza TIPO_INCREMENTO_PACTADO en DEUDAS_CLIENTES cuando cambia el tipo de incremento del contrato.
```sql
NVL(:OLD.RVC_TPO_AMNTO,'0') != :NEW.RVC_TPO_AMNTO
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L46-L60

#### OBJ-291 · El cambio del monto de incremento se replica como incremento pactado de la cuota en la deuda
Actualiza INCREMENTO_PACTADO_CUOTA en DEUDAS_CLIENTES cuando cambia el monto de incremento.
```sql
NVL(:OLD.RVC_MNTO_AMNTO,0) != :NEW.RVC_MNTO_AMNTO
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L62-L76

#### OBJ-292 · El cambio del canon inicial se replica como valor de cuota inicial en la deuda
Actualiza VALOR_CUOTA_INICIAL en DEUDAS_CLIENTES cuando cambia el canon inicial.
```sql
NVL(:OLD.RVC_CNON_INCIAL,0) != :NEW.RVC_CNON_INCIAL
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L78-L92

#### OBJ-293 · El cambio de la administración inicial se replica como valor de administración en la deuda
Actualiza VALOR_ADMON_INICIAL en DEUDAS_CLIENTES cuando cambia la cuota de administración inicial.
```sql
NVL(:OLD.RVC_CTA_ADMON_INICIAL,0) != :NEW.RVC_CTA_ADMON_INICIAL
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L94-L108

#### OBJ-294 · El cambio del periodo inicial se replica como término inicial del contrato en la deuda
Actualiza TERMINO_INICIAL_CONTRATO en DEUDAS_CLIENTES cuando cambia el periodo inicial.
```sql
NVL(:OLD.RVC_PRDO_INCIAL,0) != :NEW.RVC_PRDO_INCIAL
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L110-L123

#### OBJ-295 · El cambio del tipo de incremento de administración se replica en la deuda del cliente
Actualiza TIPO_INCREMENTO_ADMON en DEUDAS_CLIENTES cuando cambia el tipo de incremento de la cuota de administración.
```sql
NVL(:OLD.RVC_TPO_AMNTO_CTA,'0') != :NEW.RVC_TPO_AMNTO_CTA
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L125-L139

#### OBJ-296 · El cambio del porcentaje de incremento de administración se replica en la deuda del cliente
Actualiza INCREMENTO_PACTADO_ADMON en DEUDAS_CLIENTES cuando cambia el porcentaje de incremento de la cuota de administración.
```sql
NVL(:OLD.RVC_PRCNTJE_AMNTO_CTA,0) != :NEW.RVC_PRCNTJE_AMNTO_CTA
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L141-L155

#### OBJ-297 · Si falla la actualización de la deuda se registra la inconsistencia y se rechaza la operación
Si alguna de las actualizaciones falla por un error distinto de 'no hay datos', llama a PRC_INSERTA_INCONSISTENCIAS_D con un mensaje que identifica el campo y rechaza la operación con el error -20500. Si no existe la deuda, ignora el caso sin error.
```sql
WHEN OTHERS en la actualización de DEUDAS_CLIENTES
```
**Tablas:** `DEUDAS_CLIENTES`
**Líneas:** L36-L43

### TRG_RSGOS_VGNTES_CNTRTOS_CRM

trigger · tabla `RSGOS_VGNTES_CNTRTOS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar cada fila de RSGOS_VGNTES_CNTRTOS, deja registro para la migración hacia el CRM: mantiene MIG_RSGOS_VGNTES_CNTRTOS (llave ítem, póliza, clase de póliza y ramo) y agrega movimientos en MIG_MOVIMIENTOS_CRM con la secuencia SEQ_MIG_MCRM.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_RSGOS_VGNTES_CNTRTOS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_RSGOS_VGNTES_CNTRTOS`
**Lee:** `MIG_RSGOS_VGNTES_CNTRTOS`
**Fuente:** `Triggers/TRG_RSGOS_VGNTES_CNTRTOS_CRM.trg` L15-L78

**Reglas implícitas (4):**

#### OBJ-452 · Un contrato vigente sin registro de migración al CRM lo recibe al guardarse
Si el contrato no tiene registro en MIG_RSGOS_VGNTES_CNTRTOS, lo crea con una secuencia nueva y la fecha actual para su envío al CRM.
```sql
(INSERTING OR UPDATING) AND no existe fila en MIG_RSGOS_VGNTES_CNTRTOS para el ítem, póliza, clase de póliza y ramo
```
**Tablas:** `MIG_RSGOS_VGNTES_CNTRTOS`
**Líneas:** L21-L35

#### OBJ-453 · Un contrato vigente nuevo genera un movimiento de inserción pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de inserción ('I') con estado 'I' (pendiente).
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L54-L56

#### OBJ-454 · Un contrato vigente modificado genera un movimiento de actualización para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de actualización ('U') con estado 'I' (pendiente).
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L57-L59

#### OBJ-455 · Al borrar un contrato aún no enviado al CRM se eliminan su migración y movimientos pendientes
Si el contrato aún no tiene código en el CRM (COD_RIGHTNOW nulo o sin registro de migración), borra su registro de MIG_RSGOS_VGNTES_CNTRTOS y los movimientos pendientes (estado 'I') asociados en MIG_MOVIMIENTOS_CRM. Si ya tiene código, no hace nada porque el registro del movimiento de borrado está comentado.
```sql
DELETING AND V_COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_RSGOS_VGNTES_CNTRTOS`
**Líneas:** L36-L74

### TRG_RVC_FECHA

trigger · tabla `RSGOS_VGNTES_CNTRTOS` · BEFORE INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar cada fila de RSGOS_VGNTES_CNTRTOS, valida que la fecha de iniciación del contrato (RVC_FCHA_INCCION_CNTRTO) y la fecha de inicio de la cuota (RC_FCHA_INCIO_CTA) no sean posteriores a la fecha actual.
**Efecto en la forma:** Rechaza la operación con el error -20501 si alguna de las dos fechas es futura.

**Lanza error:** -20501: La fecha de iniciaci�n del contrato no puede ser mayor a la fecha actual
**Fuente:** `Triggers/TRG_RVC_FECHA.trg` L12-L21

**Reglas implícitas (1):**

#### OBJ-458 · Las fechas de inicio del contrato y de la cuota no pueden ser posteriores a hoy
La fecha de iniciación del contrato y la fecha de inicio de la cuota no pueden ser mayores que la fecha actual.
```sql
:NEW.RVC_FCHA_INCCION_CNTRTO > SYSDATE OR :NEW.RC_FCHA_INCIO_CTA > SYSDATE
```
**Tablas:** `RSGOS_VGNTES_CNTRTOS`
**Líneas:** L15-L18

### TRG_NOV_CREAREGNOVEDAD

trigger · tabla `RSGOS_VGNTES_NVDDES` · AFTER INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar o borrar cada fila de RSGOS_VGNTES_NVDDES, cuando el tipo de novedad (RIVN_TPO_NVDAD) es '06' (cesión de contrato), llama a PKG_INTERFAZ_JURIDICO.PRC_CESION_CONTRATO con el ítem, la fecha de la novedad, la operación ('I' o 'D') y el usuario.
**Efecto en la forma:** Notifica a la interfaz jurídica la creación o eliminación de una cesión de contrato. El efecto de ese procedimiento no se puede determinar con este código.

**Fuente:** `Triggers/TRG_NOV_CREAREGNOVEDAD.trg` L12-L36

**Reglas implícitas (2):**

#### OBJ-388 · Registrar una novedad de cesión de contrato la informa a la interfaz jurídica
Al registrar una novedad de cesión de contrato, informa a la interfaz jurídica con operación 'I'.
```sql
INSERTING AND :NEW.RIVN_TPO_NVDAD = '06'
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L14-L22

#### OBJ-389 · Eliminar una novedad de cesión de contrato la reversa en la interfaz jurídica
Al eliminar una novedad de cesión de contrato, informa a la interfaz jurídica con operación 'D'.
```sql
DELETING AND :OLD.RIVN_TPO_NVDAD = '06'
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L24-L33

### TRI_FCHA_NVDAD

trigger · tabla `RSGOS_VGNTES_NVDDES` · BEFORE UPDATE, INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar o actualizar una fila de RSGOS_VGNTES_NVDDES, valida que el año de RIVN_FCHA_NVDAD no supere el límite permitido según el mes de la fecha y el tipo de novedad RIVN_TPO_NVDAD. Si la fecha es de enero el límite es el año actual más uno; en los demás meses el límite es el año actual.
**Efecto en la forma:** Rechaza el registro con el error -20002 o -20004 cuando la fecha de la novedad es posterior al año permitido.

**Lanza error:** -20002: Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.; -20004: Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.
**Fuente:** `Triggers/TRI_FCHA_NVDAD.trg` L11-L35

**Reglas implícitas (2):**

#### OBJ-499 · Una novedad de enero no puede tener año posterior al siguiente, salvo las de tipo 11
Si la fecha de la novedad es de enero, el año de la novedad no puede ser mayor al año actual más uno, salvo para novedades de tipo 11.
```sql
TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'MM') = '01' AND TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYY'))+1 AND :NEW.RIVN_TPO_NVDAD != '11'
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L15-L22

#### OBJ-500 · Una novedad fuera de enero no puede ser de año futuro, salvo las de tipo 06 y 11
Si la fecha de la novedad no es de enero, el año de la novedad no puede ser mayor al año actual, salvo para novedades de tipo 06 y 11, que no se validan.
```sql
TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'MM') != '01' AND :NEW.RIVN_TPO_NVDAD != '06' AND TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYY')) AND :NEW.RIVN_TPO_NVDAD != '11'
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L23-L32

### TR_CNV_INTEGRAL

trigger · tabla `RSGOS_VGNTES_NVDDES` · BEFORE INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar una fila de RSGOS_VGNTES_NVDDES con amparo '08' y tipo de novedad '11', busca en CNV_RADICACIONES, CNV_CONVENIO_PARTICULAR y CNV_TIPO_CONVENIO si la póliza tiene un convenio vigente, autorizado y con amparo integral a tasa integral 0. Si existe, pone RIVN_VLOR_DFRNCIA en 0.
**Efecto en la forma:** Fija en 0 la diferencia (RIVN_VLOR_DFRNCIA) de la novedad cuando aplica un convenio integral, y rechaza la inserción con el error -20107 si la consulta falla.

**Lee:** `CNV_RADICACIONES`
**Sobrescribe columnas:** `RIVN_VLOR_DFRNCIA`
**Lanza error:** -20107: Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes.
**Fuente:** `Triggers/TR_CNV_INTEGRAL.trg` L15-L55

**Reglas implícitas (2):**

#### OBJ-522 · Con convenio particular integral vigente y tasa 0, la diferencia de la novedad queda en 0
Cuando la solicitud tiene un convenio particular vigente, autorizado técnica y comercialmente, con tipo de convenio activo, amparo integral y tasa integral 0, el valor de diferencia de la novedad se fija en 0.
```sql
:NEW.RIVN_CDGO_AMPRO = '08' AND :NEW.RIVN_TPO_NVDAD = '11' AND existe al menos un convenio (Cp.Estado = 'V', Cp.Autorizado_Tec = 'S', Cp.Autorizado_Com = 'S', Tc.Estado = 'A', Tc.Amparo_Integral = 'S', Cp.Tasa_Integral = 0, vigente a la fecha de hoy) para la solicitud, póliza, clase y ramo de la novedad
```
**Tablas:** `CNV_RADICACIONES`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L21-L47

#### OBJ-523 · Un error inesperado en el cálculo del convenio integral se rechaza con el código -20107
Cualquier error dentro del trigger se convierte en el error -20107 con el mensaje original de la base de datos.
```sql
WHEN OTHERS
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L49-L51

### ACTUALIZA_PGO

trigger · tabla `SLCTDES_ESTDIOS` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de SLCTDES_ESTDIOS, registra en AUDTRIAS_SLCTDES un movimiento de auditoría con el tipo de cambio, valores, usuario y fecha. En inserciones y actualizaciones también recalcula SES_DEUDA a partir de SES_VLR_ESTDIO, SES_VLOR_DESCTO y SES_PGO_PGDO.
**Efecto en la forma:** Sobrescribe SES_DEUDA con 'S' o 'N' según el saldo y rechaza la operación con el error -20101 si falla alguna parte del trigger.

**Escribe:** `INSERT AUDTRIAS_SLCTDES`
**Sobrescribe columnas:** `SES_DEUDA`
**Lanza error:** -20101: Error al insertar PRMTROS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/ACTUALIZA_PGO.trg` L12-L63

**Reglas implícitas (7):**

#### OBJ-243 · El tipo de movimiento y el motivo se extraen del campo de deuda, con tipo UP por defecto
Toma el tipo de movimiento de los 4 primeros caracteres de SES_DEUDA (por defecto 'UP') y el motivo de los caracteres siguientes.
```sql
Siempre; Tipo := NVL(RTRIM(substr(:NEW.SES_DEUDA,1,4)),'UP'); Motivo := RTRIM(substr(:NEW.SES_DEUDA,5,504))
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L17-L18

#### OBJ-244 · Un estudio nuevo de tipo NV genera auditoría con sus valores, descuento, usuario y motivo
Al insertar un estudio nuevo con tipo 'NV', registra una auditoría con los valores del estudio, el descuento, el usuario y el motivo.
```sql
INSERTING AND Tipo = 'NV'
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L20-L24

#### OBJ-245 · Un estudio nuevo de otro tipo genera auditoría tipo CI con estudio y descuento en cero
Al insertar un estudio con cualquier otro tipo, registra una auditoría de tipo 'CI' con valor de estudio y descuento en 0.
```sql
INSERTING AND Tipo <> 'NV'
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L25-L29

#### OBJ-246 · Al cambiar canon, cuota, estudio, descuento, póliza, UAR o estrategia se audita la diferencia
Al actualizar, registra una auditoría con las diferencias (nuevo menos antiguo) de canon, valor de estudio y descuento cuando cambian el canon de arrendamiento, la cuota de administración, el valor del estudio, el descuento, la póliza, el UAR o la estrategia.
```sql
UPDATING AND (cambia SES_CNON_ARRNDMNTO, SES_CTA_ADMNSTRCION, SES_VLR_ESTDIO o SES_VLOR_DESCTO) OR :OLD.SES_NMRO_PLZA <> :NEW.SES_NMRO_PLZA OR :OLD.SES_UAR <> :NEW.SES_UAR OR :OLD.SES_ESTRATEGIA <> :NEW.SES_ESTRATEGIA
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L30-L41

#### OBJ-247 · Al borrar un estudio se audita con tipo BR y los valores antiguos de la fila
Al borrar un estudio, registra una auditoría de tipo 'BR' con los valores antiguos de la fila.
```sql
DELETING
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L42-L46

#### OBJ-248 · El estudio queda con deuda S si el saldo por pagar es positivo y N si es cero o negativo
Calcula el saldo como SES_VLR_ESTDIO menos SES_VLOR_DESCTO menos SES_PGO_PGDO y fija SES_DEUDA en 'N' si el saldo es 0 o negativo, y en 'S' si es positivo.
```sql
NOT DELETING
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L47-L57

#### OBJ-249 · Cualquier error en la actualización del pago del estudio se rechaza con el error 20101
Cualquier error dentro del trigger se convierte en el error -20101 con el mensaje original de la base de datos.
```sql
WHEN OTHERS
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L58-L60

### TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI

trigger · tabla `SLCTDES_ESTDIOS` · AFTER INSERT, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar o actualizar una fila de SLCTDES_ESTDIOS, inserta en AEW_SINC_NVDDES_SAI un registro de novedad pendiente (ESTADO '01', INTENTOS_PROCESAMIENTO 0, FECHA_NOVEDAD con la fecha actual) para sincronizar la solicitud. El TIPO_NOVEDAD depende del tipo de solicitud y de lo que cambió.
**Efecto en la forma:** Sin efecto visible para el usuario: cualquier error del trigger se ignora y la operación sobre SLCTDES_ESTDIOS continúa.

**Escribe:** `INSERT AEW_SINC_NVDDES_SAI`
**Fuente:** `Triggers/TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.trg` L4-L91

**Reglas implícitas (5):**

#### OBJ-270 · Una solicitud nueva de cambio de inquilino genera una novedad RI pendiente
Al insertar una solicitud de tipo 'RI' (cambio de inquilino), crea una novedad de tipo 'RI' pendiente de procesar.
```sql
INSERTING AND :NEW.SES_TPO_SLCTUD = 'RI'
```
**Tablas:** `AEW_SINC_NVDDES_SAI`
**Líneas:** L10-L24

#### OBJ-271 · Una solicitud nueva no RI y no creada por análisis web genera una novedad GRL pendiente
Al insertar una solicitud que no es de tipo 'RI' y no fue creada por el usuario 'ANALISIS_WEB', crea una novedad de tipo 'GRL' pendiente de procesar.
```sql
INSERTING AND :NEW.SES_USRIO <> 'ANALISIS_WEB' AND :NEW.SES_TPO_SLCTUD <> 'RI'
```
**Tablas:** `AEW_SINC_NVDDES_SAI`
**Líneas:** L27-L41

#### OBJ-272 · Cambiar el destino o el tipo del inmueble genera una novedad CTI pendiente
Al actualizar el destino o el tipo del inmueble, crea una novedad de tipo 'CTI' pendiente de procesar.
```sql
UPDATING AND (NVL(:OLD.SES_DSTNO_INMBLE,'0') <> NVL(:NEW.SES_DSTNO_INMBLE,'0') OR NVL(:OLD.SES_TPO_INMBLE,'0') <> NVL(:NEW.SES_TPO_INMBLE,'0'))
```
**Tablas:** `AEW_SINC_NVDDES_SAI`
**Líneas:** L48-L63

#### OBJ-273 · Actualizar una solicitud AC, AD, RC, RE, TS o AV genera una novedad del mismo tipo
Al actualizar una solicitud cuyo tipo es AC, AD, RC, RE, TS o AV, y sin cambio de destino o tipo de inmueble, crea una novedad cuyo tipo es el mismo tipo de solicitud.
```sql
UPDATING AND NOT (cambio de SES_DSTNO_INMBLE o SES_TPO_INMBLE) AND :NEW.SES_TPO_SLCTUD IN ('AC','AD','RC','RE','TS','AV')
```
**Tablas:** `AEW_SINC_NVDDES_SAI`
**Líneas:** L66-L83

#### OBJ-274 · Los errores al generar novedades de solicitudes se ignoran y la operación continúa
Los errores del trigger se descartan sin avisar, de modo que una novedad puede no registrarse sin que la operación falle.
```sql
WHEN OTHERS THEN NULL
```
**Tablas:** `AEW_SINC_NVDDES_SAI`
**Líneas:** L85-L87

### TRG_DESTINO_TIPO

trigger · tabla `SLCTDES_ESTDIOS` · BEFORE UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar una fila de SLCTDES_ESTDIOS, registra en AUDTRIAS_SLCTDES un movimiento de auditoría cuando cambia el destino del inmueble (SES_DSTNO_INMBLE) o el tipo del inmueble (SES_TPO_INMBLE). Guarda los valores antiguos de la fila y el nuevo valor en el motivo.
**Efecto en la forma:** Rechaza la actualización con el error -20101 o -20102 si no puede insertar la auditoría.

**Escribe:** `INSERT AUDTRIAS_SLCTDES`
**Lanza error:** -20101: Error al insertar en auditoria Destino de Inmueble. TRG_DESTINO_TIPO ; -20102: Error al insertar en auditoria Tipo de Inmueble . TRG_DESTINO_TIPO 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_DESTINO_TIPO.trg` L12-L41

**Reglas implícitas (2):**

#### OBJ-320 · El cambio de destino del inmueble queda registrado en una auditoría de tipo CD
Cuando cambia el destino del inmueble, registra una auditoría de tipo 'CD' con el motivo 'Cambio en el Destino del Inmueble..' seguido del nuevo destino.
```sql
:OLD.SES_DSTNO_INMBLE != :NEW.SES_DSTNO_INMBLE
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L13-L24

#### OBJ-321 · Un cambio en el tipo de inmueble queda auditado con el motivo y el nuevo tipo
Cuando cambia el tipo del inmueble, registra una auditoría de tipo 'CT' con el motivo 'Cambio en el Tipo del Inmueble..' seguido del nuevo tipo.
```sql
:OLD.SES_TPO_INMBLE != :NEW.SES_TPO_INMBLE
```
**Tablas:** `AUDTRIAS_SLCTDES`
**Líneas:** L26-L37

### TRG_HSTRCO_SSPNSNES

trigger · tabla `SSPNSNES_SNSTROS` · AFTER UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar o borrar una fila de SSPNSNES_SNSTROS, inserta en HSTRCO_SSPNSNES una copia de los valores antiguos de la fila, junto con el usuario, la fecha y la operación ('A' si fue actualización, 'D' si fue borrado).
**Efecto en la forma:** Rechaza la actualización o el borrado con el error -20101 si no puede escribir el histórico.

**Escribe:** `INSERT HSTRCO_SSPNSNES`
**Lanza error:** -20101: Error al insertar en Historico de Suspensiones.. TRG_HSTRCO_SSPNSNES 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRG_HSTRCO_SSPNSNES.trg` L12-L35

**Reglas implícitas (2):**

#### OBJ-360 · Todo cambio o borrado de una suspensión de siniestro queda en el histórico con su operación
Cada actualización o borrado de una suspensión de siniestro guarda en el histórico los valores previos, el usuario de base de datos, la fecha y el tipo de operación ('A' actualización, 'D' borrado).
```sql
UPDATING (operación 'A') o DELETING (operación 'D')
```
**Tablas:** `HSTRCO_SSPNSNES`, `SSPNSNES_SNSTROS`
**Líneas:** L16-L26

#### OBJ-361 · Cualquier error al registrar el histórico de suspensiones se reporta como error -20101
Cualquier error al insertar en el histórico se convierte en el error -20101 con el mensaje original de la base de datos.
```sql
WHEN OTHERS
```
**Tablas:** `HSTRCO_SSPNSNES`
**Líneas:** L28-L31

### TRG_SSPNSNES_SNSTROS_CRM

trigger · tabla `SSPNSNES_SNSTROS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de SSPNSNES_SNSTROS, deja preparado el registro de migración hacia el CRM en MIG_SSPNSNES_SNSTROS y anota el movimiento en MIG_MOVIMIENTOS_CRM. Al borrar, si la fila migrada aún no tiene código de CRM (COD_RIGHTNOW), elimina sus registros de migración pendientes.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_SSPNSNES_SNSTROS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_SSPNSNES_SNSTROS`
**Lee:** `MIG_SSPNSNES_SNSTROS`
**Fuente:** `Triggers/TRG_SSPNSNES_SNSTROS_CRM.trg` L15-L77

**Reglas implícitas (4):**

#### OBJ-461 · Una suspensión de siniestro sin registro de migración lo recibe al guardarse
Si la suspensión de siniestro no tiene registro de migración, lo crea en MIG_SSPNSNES_SNSTROS con una secuencia nueva (SEQ_MIG_MCRM) y la fecha actual.
```sql
INSERTING OR UPDATING AND no existe fila en MIG_SSPNSNES_SNSTROS para SSN_NMRO_SNSTRO, SSN_RAM_CDGO, SSN_CDGO_AMPRO y SSN_CDGO_SSPNSION
```
**Tablas:** `MIG_SSPNSNES_SNSTROS`
**Líneas:** L21-L35

#### OBJ-462 · Una suspensión de siniestro nueva genera un movimiento de inserción pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de inserción ('I') con estado 'P' (pendiente) para la tabla SSPNSNES_SNSTROS.
```sql
INSERTING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L53-L55

#### OBJ-463 · Una suspensión de siniestro modificada genera un movimiento de actualización para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de actualización ('U') con estado 'P' (pendiente) para la tabla SSPNSNES_SNSTROS, enlazado al registro de migración existente o al nuevo.
```sql
UPDATING
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L56-L58

#### OBJ-464 · Al borrar una suspensión no enviada al CRM se eliminan su migración y movimientos pendientes
Al borrar una suspensión que nunca fue enviada al CRM, elimina su registro de migración y los movimientos de MIG_MOVIMIENTOS_CRM con estado 'I' asociados. Si ya tiene código de CRM no registra nada (el movimiento de borrado está comentado).
```sql
DELETING AND COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_SSPNSNES_SNSTROS`
**Líneas:** L36-L73

### B_VLRES_DDAS

trigger · tabla `VLRES_DDAS` · BEFORE DELETE, UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de actualizar o borrar una fila de VLRES_DDAS, guarda en VLRES_DDAS_IMG una copia de los valores anteriores de la fila, junto con el usuario de base de datos, la fecha y el tipo de operación.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `INSERT VLRES_DDAS_IMG`
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/B_VLRES_DDAS.trg` L11-L26

**Reglas implícitas (1):**

#### OBJ-258 · Al actualizar o borrar un valor de deuda se guarda la imagen anterior con usuario y fecha
Audita cada actualización o borrado de VLRES_DDAS guardando la imagen anterior de la fila en VLRES_DDAS_IMG con USER, SYSDATE y la operación ('A' si se actualiza, 'D' si se borra).
```sql
UPDATING (operación 'A') o DELETING (operación 'D')
```
**Tablas:** `VLRES_DDAS_IMG`
**Líneas:** L13-L23

### TRG_VLRES_DDAS_CRM

trigger · tabla `VLRES_DDAS` · BEFORE INSERT, UPDATE, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de VLRES_DDAS, mantiene el registro de migración hacia el CRM en MIG_VLRES_DDAS y anota el movimiento en MIG_MOVIMIENTOS_CRM. Cuando cambia el concepto o el amparo, también actualiza el registro de migración existente.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_VLRES_DDAS`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_VLRES_DDAS`, `UPDATE MIG_VLRES_DDAS`
**Lee:** `MIG_VLRES_DDAS`
**Fuente:** `Triggers/TRG_VLRES_DDAS_CRM.trg` L15-L94

**Reglas implícitas (4):**

#### OBJ-474 · Si cambia el concepto o el amparo de una deuda, se replica en su migración al CRM
Si cambia el concepto de valor o el código de amparo, replica el cambio en el registro de migración de MIG_VLRES_DDAS (VLD_CNCPTO_VLOR y VLD_CDGO_AMPRO).
```sql
UPDATING AND (:NEW.VLD_CNCPTO_VLOR <> :OLD.VLD_CNCPTO_VLOR OR :NEW.VLD_CDGO_AMPRO <> :OLD.VLD_CDGO_AMPRO)
```
**Tablas:** `MIG_VLRES_DDAS`
**Líneas:** L22-L34

#### OBJ-475 · Una deuda sin registro de migración lo recibe al guardarse
Si la deuda no tiene registro de migración, lo crea en MIG_VLRES_DDAS con una secuencia nueva (SEQ_MIG_MCRM) y la fecha actual.
```sql
INSERTING OR UPDATING AND no existe fila en MIG_VLRES_DDAS para VLD_RAM_CDGO, VLD_CDGO_AMPRO, VLD_NMRO_SNSTRO, VLD_NMRO_SLCTUD y VLD_CNCPTO_VLOR
```
**Tablas:** `MIG_VLRES_DDAS`
**Líneas:** L35-L50

#### OBJ-476 · Una deuda nueva o modificada genera su movimiento pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de inserción ('I') o actualización ('U') con estado 'P' (pendiente) para la tabla VLRES_DDAS.
```sql
INSERTING (operación 'I') o UPDATING (operación 'U')
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L69-L74

#### OBJ-477 · Al borrar una deuda no enviada al CRM se eliminan su migración y movimientos pendientes
Al borrar una deuda que nunca fue enviada al CRM, elimina su registro de migración y los movimientos de MIG_MOVIMIENTOS_CRM con estado 'I' asociados. Si ya tiene código de CRM no registra nada (el movimiento de borrado está comentado).
```sql
DELETING AND COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_VLRES_DDAS`
**Líneas:** L51-L90

### TRG_VLRES_LQDCION_CRM

trigger · tabla `VLRES_LQDCION` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de VLRES_LQDCION, mantiene el registro de migración hacia el CRM en MIG_VLRES_LQDCION y anota el movimiento en MIG_MOVIMIENTOS_CRM. Al borrar, si la fila migrada aún no tiene código de CRM, elimina sus registros de migración pendientes.
**Efecto en la forma:** Sin efecto visible para el usuario

**Escribe:** `DELETE MIG_MOVIMIENTOS_CRM`, `DELETE MIG_VLRES_LQDCION`, `INSERT MIG_MOVIMIENTOS_CRM`, `INSERT MIG_VLRES_LQDCION`
**Lee:** `MIG_VLRES_LQDCION`
**Fuente:** `Triggers/TRG_VLRES_LQDCION_CRM.trg` L14-L86

**Reglas implícitas (3):**

#### OBJ-478 · Un valor de liquidación sin registro de migración lo recibe al guardarse
Si el valor de liquidación no tiene registro de migración, lo crea en MIG_VLRES_LQDCION con una secuencia nueva (SEQ_MIG_MCRM) y la fecha actual.
```sql
INSERTING OR UPDATING AND no existe fila en MIG_VLRES_LQDCION para VLQ_NMRO_SLCTUD, VLQ_TPO_LQDCION, VLQ_PRDO, VLQ_SERIE, VLQ_RAM_CDGO, VLQ_CDGO_AMPRO y VLQ_CNCPTO_VLOR
```
**Tablas:** `MIG_VLRES_LQDCION`
**Líneas:** L20-L37

#### OBJ-479 · Un valor de liquidación nuevo o modificado genera su movimiento pendiente para el CRM
Registra en MIG_MOVIMIENTOS_CRM un movimiento de inserción ('I') o actualización ('U') con estado 'P' (pendiente) para la tabla VLRES_LQDCION.
```sql
INSERTING (operación 'I') o UPDATING (operación 'U')
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`
**Líneas:** L59-L64

#### OBJ-480 · Al borrar un valor de liquidación no enviado al CRM se eliminan su migración y movimientos
Al borrar un valor de liquidación que nunca fue enviado al CRM, elimina su registro de migración y los movimientos de MIG_MOVIMIENTOS_CRM con estado 'I' asociados. Si ya tiene código de CRM no registra nada (el movimiento de borrado está comentado).
```sql
DELETING AND COD_RIGHTNOW IS NULL
```
**Tablas:** `MIG_MOVIMIENTOS_CRM`, `MIG_VLRES_LQDCION`
**Líneas:** L38-L83

### TRI_ACT_DDAS

trigger · tabla `VLRES_LQDCION` · AFTER UPDATE, INSERT · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de insertar o actualizar una fila de VLRES_LQDCION, mantiene las deudas de pólizas. Al insertar valores negativos de ciertos orígenes registra la deuda de la póliza mediante el procedimiento DEUDA_CARGO_POLIZA. Al actualizar valores negativos de origen 'D' (desocupación) ajusta la deuda en DDAS_PLZAS y, si las fechas coinciden, también en VLRES_DDAS.
**Efecto en la forma:** Rechaza la operación con un error entre -20501 y -20507 si no encuentra la liquidación o si no puede registrar o actualizar la deuda.

**Escribe:** `UPDATE DDAS_PLZAS`, `UPDATE VLRES_DDAS`
**Lee:** `DDAS_PLZAS`, `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Lanza error:** -20501: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20506: Error consultando el tipo del concepto... ; -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ; -20502: Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ; -20503: Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20504: No actualiz� deudas polizas de la desocupacion ; -20505: Error actualizando deudas polizas de la desocupacion ; -20506: No actualiz� la deuda del inquilino en la desocupacion ; -20507: Error actualizando la deuda del inquilino en la desocupacion ; -20504: No actualiz� deudas polizas de la desocupacion ; -20505: Error actualizando deudas polizas de la desocupacion 
**Fuente:** `Triggers/TRI_ACT_DDAS.trg` L17-L255

**Reglas implícitas (9):**

#### OBJ-481 · Un valor negativo de ciertos orígenes exige detalle de liquidación y siniestro, o se rechaza
Un valor negativo cuyo origen no es 'E', 'N' ni 'A', o cuyo origen es 'E' con concepto 'RET', exige que exista el detalle de la liquidación en LQDCNES_DTLLE (junto con el siniestro). Si no existe, rechaza con -20501.
```sql
INSERTING AND ((:NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN NOT IN ('E','N','A')) OR (:NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'E' AND :NEW.VLQ_CNCPTO_VLOR = 'RET'))
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L33-L54

#### OBJ-482 · Un valor negativo exige conocer el tipo de valor del concepto en los productos
Consulta el tipo de valor del concepto en VLRES_PRDCTO (VPR_TPO_VLOR). Si falla la consulta, rechaza con -20506.
```sql
INSERTING con valor negativo en los casos de la regla anterior
```
**Tablas:** `VLRES_PRDCTO`
**Líneas:** L56-L64

#### OBJ-483 · Si el concepto es de tipo S, se registra la deuda de la póliza por días y valor
Si el tipo del concepto es 'S', registra la deuda de la póliza llamando a DEUDA_CARGO_POLIZA (ramo '12', clase '00') con valor ROUND(VLQ_VLOR * días * -1, 0). Si falla, rechaza con -20502.
```sql
INSERTING con valor negativo en los casos anteriores AND V_TIPO = 'S'
```
**Tablas:** `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Líneas:** L66-L83

#### OBJ-484 · Si el concepto no es de tipo S pero es retención, también se registra la deuda de la póliza
Si el tipo del concepto no es 'S' pero el concepto es 'RET', registra la deuda de la póliza con DEUDA_CARGO_POLIZA con el mismo cálculo de valor. Si falla, rechaza con -20502.
```sql
INSERTING con valor negativo en los casos anteriores AND V_TIPO <> 'S' AND :NEW.VLQ_CNCPTO_VLOR = 'RET'
```
**Tablas:** `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Líneas:** L84-L103

#### OBJ-485 · Al actualizar un valor negativo de origen D se exige el detalle de la liquidación
Al actualizar un valor negativo de origen 'D', busca el detalle de la liquidación en LQDCNES_DTLLE para obtener fechas, días y póliza. Si no existe, rechaza con -20503.
```sql
UPDATING AND :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D'
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L106-L125

#### OBJ-486 · La variación de deuda es la diferencia entre valor nuevo y anterior por los días
Calcula la variación de deuda como ROUND((valor nuevo - valor anterior) * días * -1, 0). El valor anterior se invierte de signo si el origen anterior era 'A'.
```sql
UPDATING AND :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D' AND :OLD.VLQ_VLOR < 0
```
**Líneas:** L126-L135

#### OBJ-487 · La deuda vigente de la desocupación es la de la serie máxima, o cero si no existe
Lee la deuda vigente (serie máxima) de la desocupación en DDAS_PLZAS: valor y fechas desde/hasta. Si no la encuentra o falla, toma deuda 0.
```sql
UPDATING AND :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D'
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L137-L161

#### OBJ-488 · Si el periodo de liquidación coincide con el de la deuda, se suma la variación a las deudas
Si el periodo de la liquidación coincide con el de la deuda registrada, suma la variación a DDAS_PLZAS (DDP_VLOR_DDA) de la serie máxima, y a VLRES_DDAS (VLD_VLOR_PGDO_AFNZDO y VLD_VLOR_CNSTTDO). Rechaza con -20504/-20505 si no actualiza deudas de pólizas y con -20506/-20507 si no actualiza la deuda del inquilino.
```sql
UPDATING AND :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D' AND TRUNC(FECHA_D) = TRUNC(V_FECHA_D) AND TRUNC(FECHA_H) = TRUNC(V_FECHA_H)
```
**Tablas:** `DDAS_PLZAS`, `VLRES_DDAS`
**Líneas:** L165-L206

#### OBJ-489 · Si el periodo difiere del de la deuda, se suma el valor y se amplía el periodo adeudado
Si las fechas no coinciden, suma ROUND(VLQ_VLOR * días * -1, 0) a DDP_VLOR_DDA en DDAS_PLZAS y amplía el periodo de la deuda (DDP_FCHA_DSDE a la fecha menor, DDP_FCHA_HSTA a la mayor). Rechaza con -20504/-20505 si no actualiza.
```sql
UPDATING AND :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D' AND las fechas de la liquidación difieren de las de la deuda
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L207-L249

### TRI_ACT_LIQUI

trigger · tabla `VLRES_LQDCION` · BEFORE UPDATE, INSERT, DELETE · por fila · estado ENABLED · nivel 0

**Qué hace:** Antes de insertar, actualizar o borrar una fila de VLRES_LQDCION, rechaza los conceptos no válidos y guarda respaldo y auditoría de la fila en VLRES_LQDCION_BK y VLRES_LQDCION_IMG.
**Efecto en la forma:** Rechaza la operación si el concepto es 07, 08, 09 o 13, o si falla el registro del respaldo. Todo error se devuelve como -20021, que envuelve a los errores internos -20501 y -20020.

**Escribe:** `INSERT VLRES_LQDCION_BK`, `INSERT VLRES_LQDCION_IMG`
**Lanza error:** -20501: El concepto para la liquidacion no es valido.; -20020: Error en el trigger TRI_ACT_LIQUI ; -20020: Error en el trigger TRI_ACT_LIQUI ; -20020: Error en el trigger TR_ACT_LIQ.AL INSERTAR; -20021: Error en el trigger TRI_ACT_LIQUI.
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRI_ACT_LIQUI.trg` L14-L114

**Reglas implícitas (4):**

#### OBJ-490 · No se permite registrar valores de liquidación con los conceptos 07, 08, 09 o 13
No permite insertar ni actualizar valores de liquidación con los conceptos '07', '08', '09' o '13'.
```sql
(UPDATING OR INSERTING) AND :NEW.VLQ_CNCPTO_VLOR IN ('07','08','09','13')
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L20-L21

#### OBJ-491 · Cada cambio de un valor de liquidación se respalda con un consecutivo propio
Guarda en VLRES_LQDCION_BK una copia de la fila con un consecutivo de SEQ_VLRESLQDCIONBK: valores nuevos si se inserta, valores anteriores si se actualiza o borra. Si falla, rechaza con -20020.
```sql
INSERTING (usa :NEW) / UPDATING o DELETING (usa :OLD)
```
**Tablas:** `VLRES_LQDCION_BK`
**Líneas:** L31-L54

#### OBJ-492 · Al actualizar o borrar un valor de liquidación se guarda su imagen anterior con usuario
Guarda en VLRES_LQDCION_IMG la imagen anterior de la fila con el usuario, la fecha y la operación ('A' actualización, 'D' borrado). No registra imagen en las inserciones. Si falla, rechaza con -20020.
```sql
UPDATING OR DELETING
```
**Tablas:** `VLRES_LQDCION_IMG`
**Líneas:** L23-L67

#### OBJ-493 · Cualquier error no controlado en valores de liquidación se informa como error 20021
Cualquier error no controlado se convierte en el error -20021 con el mensaje original adjunto.
```sql
WHEN OTHERS en el bloque principal
```
**Líneas:** L109-L111

### TRI_DDCNES_ATMTCAS

trigger · tabla `VLRES_LQDCION` · AFTER UPDATE · por fila · estado ENABLED · nivel 0

**Qué hace:** Después de actualizar cada fila de VLRES_LQDCION, si VLQ_DSCRPCION corresponde a una suspensión de la liquidación por anulación de la deducción, consulta el detalle en LQDCNES_DTLLE y registra la anulación en la auditoría ADTRIAS.
**Efecto en la forma:** Rechaza la actualización con el error -20020 si falla la consulta en LQDCNES_DTLLE, o con -20021 si falla el registro en ADTRIAS.

**Escribe:** `INSERT ADTRIAS`
**Lee:** `LQDCNES_DTLLE`
**Lanza error:** -20020: Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS ; -20021: Error en el trigger TRI_DDCNES_ATMTCAS 
**Registra USER (no la persona):** sí
**Fuente:** `Triggers/TRI_DDCNES_ATMTCAS.trg` L13-L50

**Reglas implícitas (5):**

#### OBJ-494 · Solo se actúa si la liquidación se suspende por anulación de la deducción
Solo actúa cuando la descripción del valor de liquidación indica suspensión por anulación de la deducción.
```sql
:NEW.VLQ_DSCRPCION LIKE 'Se suspende la liquidación por anulación de la Deduc%'
```
**Líneas:** L22-L22

#### OBJ-495 · El valor de la deducción anulada sale del valor anterior por los días del detalle
Obtiene del detalle de la liquidación el siniestro, la fecha de mora, las fechas desde y hasta, y calcula el valor de la deducción como VLQ_VLOR anterior por LQT_NMRO_DIAS redondeado a cero decimales.
```sql
LQT_NMRO_SLCTUD, LQT_TPO_LQDCION, LQT_PRDO y LQT_SERIE de LQDCNES_DTLLE iguales a los valores :OLD de la fila actualizada
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L24-L30

#### OBJ-496 · Si falla la consulta del detalle de la liquidación se rechaza la anulación de la deducción
Rechaza la operación con el error -20020 si la consulta del detalle falla por cualquier causa.
```sql
Cualquier excepción en la consulta a LQDCNES_DTLLE
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L31-L34

#### OBJ-497 · La anulación de una deducción automática queda registrada en la auditoría
Registra en ADTRIAS la anulación de la deducción automática con solicitud, fecha de mora, fechas desde y hasta, valor de la deducción, concepto, siniestro, usuario y fecha del sistema.
```sql
Descripción de suspensión por anulación de la deducción y consulta del detalle exitosa
```
**Tablas:** `ADTRIAS`
**Líneas:** L36-L41

#### OBJ-498 · Si falla el registro en la auditoría de la deducción anulada se rechaza la operación
Rechaza la operación con el error -20021 si falla el registro en la auditoría.
```sql
Cualquier excepción en el INSERT en ADTRIAS
```
**Tablas:** `ADTRIAS`
**Líneas:** L42-L45

## Rutinas (38)

### ACTUALIZAR_TASA

rutina · rutina suelta · 10 argumentos · estado VALID · nivel 0

**Qué hace:** Cambia la tasa de un amparo en RSGOS_VGNTES_AMPRO para una solicitud, o para todas las solicitudes de SLCTDES_ESTDIOS de la póliza, ramo y clase dados. Recalcula la prima neta, total, anual y el IVA (leído de PRMTROS), y propaga la diferencia a RSGOS_VGNTES, CRTFCDOS, PLZAS, ACMLDOS_AMPRO, RSMEN_NVDDES_CRTFCDO y RSGOS_VGNTES_NVDDES. Deja constancia en ADTRIAS. Por cada solicitud hace COMMIT si todo salió bien y ROLLBACK si hubo error.
**Efecto en la forma:** Devuelve en MENSAJE el motivo del fallo o de las solicitudes fallidas, y deja sin cambios (ROLLBACK) cada solicitud que no se pudo actualizar.

**Escribe:** `INSERT ADTRIAS`, `INSERT RSGOS_VGNTES_NVDDES`, `UPDATE ACMLDOS_AMPRO`, `UPDATE CRTFCDOS`, `UPDATE PLZAS`, `UPDATE RSGOS_VGNTES`, `UPDATE RSGOS_VGNTES_AMPRO`, `UPDATE RSGOS_VGNTES_NVDDES`, `UPDATE RSMEN_NVDDES_CRTFCDO`
**Lee:** `CRTFCDOS`, `PLZAS`, `PRMTROS`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_NVDDES`, `SLCTDES_ESTDIOS`
**Transacción:** COMMIT, ROLLBACK
**Llama a:** `BUSCAR_PERIODO`
**Fuente:** `Procedimientos/ACTUALIZAR_TASA.prc` L1-L556

**Reglas implícitas (16):**

#### OBJ-001 · Sin certificado de la póliza en el registro de pólizas se informa error y se termina
Obtiene el certificado de la póliza desde PLZAS; si no existe devuelve el mensaje 'Error consultando el certificado de la poliza' y termina.
```sql
POL_NMRO_PLZA = POLIZA AND POL_CDGO_CLSE = CLASE AND POL_RAM_CDGO = CODIGO_RAMO
```
**Tablas:** `PLZAS`
**Líneas:** L463-L473

#### OBJ-002 · Con certificado 0 se toma el certificado cuyo periodo coincide con el periodo actual
Si la póliza tiene certificado 0, busca el periodo actual con BUSCAR_PERIODO y toma el certificado de CRTFCDOS cuya fecha desde actual corresponde a ese periodo (MMYYYY); si no lo encuentra, devuelve mensaje de error y termina.
```sql
CERTIFICADO = 0
```
**Tablas:** `CRTFCDOS`
**Líneas:** L475-L499

#### OBJ-003 · El IVA se toma del parámetro más reciente; si no se halla se informa error y se termina
Obtiene el porcentaje de IVA (PAR_VLOR2) del parámetro más reciente en PRMTROS (PAR_CDGO '4', PAR_MDLO '6', PAR_VLOR1 '01'); si no lo encuentra o falla, devuelve 'ERROR EN LA BUSQUEDA DEL IVA' y termina.
```sql
PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' con el máximo PAR_FCHA_CREACION
```
**Tablas:** `PRMTROS`
**Líneas:** L502-L519

#### OBJ-004 · Con solicitud informada se actualiza solo esa; sin ella, todas las del estudio de la póliza
Si se informa una solicitud actualiza solo esa; si no, recorre todas las solicitudes de SLCTDES_ESTDIOS de la póliza, clase y ramo y acumula en el mensaje las solicitudes que fallaron.
```sql
SLCTUD IS NOT NULL (una solicitud) / SLCTUD IS NULL (todas las solicitudes de SLCTDES_ESTDIOS)
```
**Tablas:** `SLCTDES_ESTDIOS`
**Líneas:** L521-L542

#### OBJ-005 · Si el amparo vigente no existe para el riesgo se informa que no está asegurado
Lee el amparo vigente de RSGOS_VGNTES_AMPRO (valor asegurado, prima neta, prima anual, tipo y tasa de amparo, porcentaje de descuento); si no existe, devuelve que el amparo no está asegurado.
```sql
RVA_CDGO_AMPRO, RVA_RAM_CDGO, RVA_NMRO_ITEM, RVA_NMRO_PLZA y RVA_CLSE_PLZA iguales a los parámetros
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L66-L82

#### OBJ-006 · En amparos adicionales la cuota retroactiva sale de la novedad tipo 11 del periodo
Para amparos adicionales consulta en RSGOS_VGNTES_NVDDES la diferencia de valor de la novedad tipo '11' del periodo (valor de la cuota retroactiva).
```sql
CDGO_AMPRO != '01' AND RIVN_TPO_NVDAD = '11' AND TO_CHAR(RIVN_FCHA_NVDAD,'MMYYYY') = PERIODO
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L86-L103

#### OBJ-007 · Si la tasa nueva es igual a la actual no se reliquida el riesgo
Si la tasa nueva es igual a la actual no reliquida el riesgo y devuelve el mensaje 'La tasa es igual, por lo tanto no se reliquidara el riesgo.'.
```sql
TSA_AMPRO = TASA
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L107-L138

#### OBJ-008 · La prima y el IVA se calculan según tasa mensual, única o anual; otro tipo se rechaza
Calcula prima, descuento, prima neta, IVA y prima anual según el tipo de tasa: 'M' mensual (anual = prima x 12), 'U' única (anual = 0), 'A' anual (valores x 12); otro tipo devuelve el mensaje 'El Tipo de Tasa no se esta Manejando'.
```sql
TSA_AMPRO <> TASA AND TPO_TSA IN ('M','U','A')
```
**Líneas:** L107-L135

#### OBJ-009 · Sin errores tras el cálculo se actualizan la tasa y las primas del amparo
Actualiza la tasa, la prima neta y la prima anual del amparo en RSGOS_VGNTES_AMPRO.
```sql
MENSAJE IS NULL tras el cálculo
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L139-L153

#### OBJ-010 · Cada cambio de tasa del amparo queda registrado en auditoría con valor anterior y nuevo
Registra en ADTRIAS el cambio de tasa (valor anterior y nuevo, usuario, fecha) con la descripción 'Cambio de Tasa'.
```sql
La actualización del amparo afectó filas
```
**Tablas:** `ADTRIAS`
**Líneas:** L154-L159

#### OBJ-011 · Las primas del riesgo se ajustan restando el valor anterior y sumando el nuevo
Ajusta en RSGOS_VGNTES las primas neta y anual del riesgo restando el valor anterior y sumando el nuevo; si no actualiza filas devuelve error.
```sql
ADTRIAS registrado correctamente
```
**Tablas:** `RSGOS_VGNTES`
**Líneas:** L160-L173

#### OBJ-012 · Con cuota retroactiva en un amparo adicional, las primas nuevas se reparten entre las cuotas
Para amparos adicionales con cuota retroactiva distinta de cero, divide las primas nuevas entre el número de cuotas y ajusta CRTFCDOS, ACMLDOS_AMPRO y RSMEN_NVDDES_CRTFCDO, y actualiza la diferencia de la novedad '11' en RSGOS_VGNTES_NVDDES.
```sql
CDGO_AMPRO != '01' AND VALOR_CUOTA != 0
```
**Tablas:** `ACMLDOS_AMPRO`, `CRTFCDOS`, `RSGOS_VGNTES_NVDDES`, `RSMEN_NVDDES_CRTFCDO`
**Líneas:** L175-L242

#### OBJ-013 · Sin cuota retroactiva en un amparo adicional se registra una novedad 11 con la diferencia
Para amparos adicionales sin cuota retroactiva, ajusta CRTFCDOS, ACMLDOS_AMPRO y RSMEN_NVDDES_CRTFCDO con la diferencia de prima neta e inserta en RSGOS_VGNTES_NVDDES una novedad tipo '11' con la diferencia de valor, fecha del primer día del periodo, fecha del sistema y usuario.
```sql
CDGO_AMPRO != '01' AND VALOR_CUOTA = 0
```
**Tablas:** `ACMLDOS_AMPRO`, `CRTFCDOS`, `RSGOS_VGNTES_NVDDES`, `RSMEN_NVDDES_CRTFCDO`
**Líneas:** L243-L307

#### OBJ-014 · En el amparo principal se ajustan certificado, primas e IVA de la póliza y acumulados
Para el amparo '01' ajusta CRTFCDOS y las primas neta, total, anual e IVA de PLZAS, y ACMLDOS_AMPRO.
```sql
CDGO_AMPRO = '01'
```
**Tablas:** `ACMLDOS_AMPRO`, `CRTFCDOS`, `PLZAS`
**Líneas:** L312-L363

#### OBJ-015 · Con novedad retroactiva tipo 12 en el amparo principal, las diferencias se multiplican por los meses
Para el amparo '01', si existe una novedad de retroactividad tipo '12' del periodo con valor distinto de cero, calcula los meses como valor retroactivo entre la prima neta anterior, actualiza su diferencia en RSGOS_VGNTES_NVDDES y ajusta CRTFCDOS multiplicando las diferencias por los meses.
```sql
CDGO_AMPRO = '01' AND RIVN_TPO_NVDAD = '12' AND VALOR_RETRO != 0
```
**Tablas:** `CRTFCDOS`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L364-L416

#### OBJ-016 · Si todo salió bien se confirma el cambio; si hubo error se revierte y se reporta la solicitud
Si todo salió bien actualiza otra vez la tasa y la fecha de modificación del amparo y confirma con COMMIT; si hubo mensaje de error acumula la solicitud como fallida y hace ROLLBACK.
```sql
MENSAJE IS NULL (COMMIT) / MENSAJE IS NOT NULL (ROLLBACK)
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L428-L452

### BORRAR_LIQUIDACION_NEG

rutina · rutina suelta · 2 argumentos · estado VALID · nivel 0

**Qué hace:** Borra las liquidaciones negativas de una solicitud y una fecha de mora. Recorre las liquidaciones de LQDCNES_DTLLE en estado '01' unidas a VLRES_LQDCION con origen 'N', y por cada una borra VLRES_LQDCION, LQDCNES_DTLLE y LQDCNES.
**Efecto en la forma:** Rechaza la operación con los errores -20501 a -20505 si no logra borrar o si no borró ninguna liquidación.

**Escribe:** `DELETE LQDCNES`, `DELETE LQDCNES_DTLLE`, `DELETE VLRES_LQDCION`
**Lee:** `LQDCNES_DTLLE`
**Lanza error:** -20501: No Borro valores liquidacion ; -20502: Borrando valores liquidacion ; -20503: Borrando lqdcnes dtlle ; -20504: Borrando lqdcnes ; -20505: No borro lqdcnes 
**Fuente:** `Procedimientos/BORRAR_LIQUIDACION_NEG.prc` L1-L88

**Reglas implícitas (5):**

#### OBJ-017 · Solo se borran liquidaciones de la solicitud y fecha de mora en estado 01 con origen N
Solo considera liquidaciones de la solicitud y fecha de mora indicadas, en estado '01' y con valores de origen 'N'.
```sql
LQT_NMRO_SLCTUD = P_SOLICITUD AND LQT_FCHA_MRA = P_FECHA_MORA AND LQT_ESTDO_LQDCION = '01' AND VLQ_ORGEN = 'N'
```
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`
**Líneas:** L13-L23

#### OBJ-018 · Si no se borra ningún valor de liquidación de origen N se rechaza con error
Borra los valores de liquidación de origen 'N'; si no borra ninguna fila lanza el error -20501 y si falla lanza -20502.
```sql
DELETE de VLRES_LQDCION sin filas afectadas (-20501) o con excepción (-20502)
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L39-L54

#### OBJ-019 · Si falla el borrado del detalle de la liquidación en estado 01 se rechaza con error
Borra el detalle de la liquidación en estado '01' de la fecha de mora; si falla lanza el error -20503.
```sql
Excepción en el DELETE de LQDCNES_DTLLE
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L56-L67

#### OBJ-020 · Si falla el borrado de la liquidación de la solicitud y periodo se rechaza con error
Borra la liquidación de la solicitud, tipo y periodo; si falla lanza el error -20504.
```sql
Excepción en el DELETE de LQDCNES
```
**Tablas:** `LQDCNES`
**Líneas:** L69-L77

#### OBJ-021 · Si al terminar no se borró ninguna liquidación se rechaza con error
Si no se borró ninguna liquidación lanza el error -20505.
```sql
V_BORRO = 'N' al terminar el recorrido
```
**Líneas:** L82-L84

### BUSCAR_CERTIFICADO

rutina · rutina suelta · 4 argumentos · estado VALID · nivel 0

**Qué hace:** Obtiene el número de certificado (POL_NMRO_CRTFCDO) de la póliza, ramo y clase indicados, desde PLZAS, y lo devuelve en el parámetro CERTIFICADO. Antes llama a BUSCAR_PERIODO para el periodo actual.
**Efecto en la forma:** Devuelve el certificado de la póliza en CERTIFICADO; si no lo encuentra o no hay periodo, termina sin asignarlo.

**Lee:** `PLZAS`
**Llama a:** `BUSCAR_PERIODO`
**Fuente:** `Procedimientos/BUSCAR_CERTIFICADO.prc` L1-L37

**Reglas implícitas (2):**

#### OBJ-022 · Si el periodo actual no se obtiene, no se busca el certificado
Consulta el periodo actual con BUSCAR_PERIODO y termina sin buscar el certificado si esa función devuelve un mensaje.
```sql
MENSAJE IS NOT NULL tras llamar a BUSCAR_PERIODO
```
**Líneas:** L15-L19

#### OBJ-023 · El certificado se toma de la póliza por número, ramo y clase; sin póliza no se asigna
Toma el certificado de la póliza desde PLZAS según número de póliza, ramo y clase; si no hay fila, termina sin asignar el certificado.
```sql
POL_NMRO_PLZA = POLIZA AND POL_RAM_CDGO = RAMO AND POL_CDGO_CLSE = CLASE_POLIZA
```
**Tablas:** `PLZAS`
**Líneas:** L21-L33

### BUSCAR_PERIODO

rutina · rutina suelta · 1 argumentos · estado VALID · nivel 0

**Qué hace:** Función que devuelve el periodo actual de trabajo (PAR_RFRNCIA) leyendo PRMTROS con PAR_CDGO '1', PAR_MDLO '6' y PAR_VLOR1 1.
**Efecto en la forma:** Devuelve el periodo, o NULL con un mensaje de error si no está definido en la tabla de parámetros.

**Lee:** `PRMTROS`
**Fuente:** `Funciones/BUSCAR_PERIODO.fnc` L1-L28

**Reglas implícitas (2):**

#### OBJ-024 · El periodo actual es la referencia del parámetro de periodo vigente
El periodo actual es la referencia del parámetro código '1', módulo '6', valor1 1 en PRMTROS.
```sql
PAR_CDGO = '1' AND PAR_MDLO = '6' AND PAR_VLOR1 = 1
```
**Tablas:** `PRMTROS`
**Líneas:** L13-L18

#### OBJ-025 · Sin periodo actual definido en parámetros se devuelve mensaje de error
Si no encuentra el parámetro devuelve NULL y el mensaje 'Error: No se encuentra definido el periodo actual en la Tabla de parametros.'.
```sql
NO_DATA_FOUND en la consulta a PRMTROS
```
**Tablas:** `PRMTROS`
**Líneas:** L19-L24

### CERTIFICADOS

rutina · rutina suelta · 9 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que, para una póliza que aún no tiene certificado (CERTIFICADO = 0 en PLZAS), crea un nuevo certificado en CRTFCDOS copiando los datos de la póliza. Define el período del certificado (mes en curso o mes siguiente), toma el número de certificado de la secuencia CER_SEQ y el número de extracto de CNSCTVOS_EXTRCTOS, que incrementa en 1, y deja el nuevo número de certificado en PLZAS.POL_NMRO_CRTFCDO.
**Efecto en la forma:** Crea un certificado nuevo en estado de producción '00' y actualiza el consecutivo de extractos y el certificado de la póliza; ante fallos devuelve un texto en MENSAJE y termina sin lanzar error.

**Escribe:** `INSERT CRTFCDOS`, `UPDATE CNSCTVOS_EXTRCTOS`, `UPDATE PLZAS`
**Lee:** `CNSCTVOS_EXTRCTOS`, `CRTFCDOS`, `PLZAS`
**Fuente:** `Procedimientos/CERTIFICADOS.prc` L1-L177

**Reglas implícitas (8):**

#### OBJ-026 · Si la póliza no existe al consultar su certificado actual se informa error
Si no se encuentra la póliza (número, ramo y clase) al consultar su certificado actual, informa 'Error: La poliza dada no existe.' en MENSAJE.
```sql
NO_DATA_FOUND al consultar PLZAS por POL_NMRO_PLZA = POLIZA AND POL_RAM_CDGO = RAMO AND POL_CDGO_CLSE = CLASE_POLIZA
```
**Tablas:** `PLZAS`
**Líneas:** L55-L63

#### OBJ-027 · Solo se genera un certificado nuevo si la póliza aún no tiene certificado asignado
Solo genera un certificado nuevo cuando la póliza no tiene certificado asignado; si ya tiene uno, no hace nada más.
```sql
CERTIFICADO = 0
```
**Tablas:** `PLZAS`
**Líneas:** L64-L172

#### OBJ-028 · Con el periodo ya cerrado en una póliza vigente tipo C, el certificado nace el mes siguiente
Si el período del PRIMER_DIA ya está cerrado para alguna póliza vigente de tipo 'C', el certificado se crea para el mes siguiente (inicio = PRIMER_DIA + 1 mes, fin = último día de ese mes); en caso contrario usa PRIMER_DIA y ULTIMO_DIA recibidos. Si la consulta falla, informa 'Error: consultando si se ha cerrado el periodo vigente' en MENSAJE.
```sql
COUNT de CRTFCDOS con CER_FCHA_DSDE_ACTUAL = PRIMER_DIA AND CER_ESTDO_PRDCCION = '20' AND POL_TPOPLZA = 'C' AND POL_ESTADO_PLZA = 'V' es mayor que 0
```
**Tablas:** `CRTFCDOS`, `PLZAS`
**Líneas:** L65-L88

#### OBJ-029 · Si la póliza no existe al leer sus datos no se crea el certificado
Si no existe la póliza al leer sus datos (período, fechas, valores, prima, IVA, comisión, moneda, identificación, coaseguro), informa 'NO EXISTE POLIZA' en MENSAJE y termina sin crear el certificado.
```sql
NO_DATA_FOUND al consultar PLZAS por POL_NMRO_PLZA = POLIZA
```
**Tablas:** `PLZAS`
**Líneas:** L89-L115

#### OBJ-030 · Sin numeración de extractos, o si falla su lectura, no se crea el certificado
Si no hay numeración de extractos o falla su lectura, informa el error en MENSAJE y termina sin crear el certificado.
```sql
NO_DATA_FOUND u OTHERS al consultar CSE_NMRO_EXTRCTO en CNSCTVOS_EXTRCTOS
```
**Tablas:** `CNSCTVOS_EXTRCTOS`
**Líneas:** L120-L130

#### OBJ-031 · El consecutivo de extractos aumenta en uno y, si falla, se informa error y se termina
Incrementa en 1 el consecutivo de extractos CSE_NMRO_EXTRCTO; si falla, informa el error en MENSAJE y termina.
```sql
Después de leer el consecutivo de extractos
```
**Tablas:** `CNSCTVOS_EXTRCTOS`
**Líneas:** L131-L142

#### OBJ-032 · El certificado nuevo se crea en estado 00, tipo I, con saldo, cuota y totales en cero
Inserta el certificado en CRTFCDOS con estado de producción '00', tipo de modificación 'I', el número de extracto como CER_CDGO_CRTFCDO, DIAS_MES como días de vigencia, el período calculado como vigencia actual, fecha de modificación SYSDATE, el usuario recibido y saldo, valor de cuota y totales en 0.
```sql
Existe la póliza y hay numeración de extractos
```
**Tablas:** `CRTFCDOS`
**Líneas:** L143-L166

#### OBJ-033 · El número del certificado nuevo queda como certificado actual de la póliza
Registra el nuevo número de certificado como certificado actual de la póliza.
```sql
Después de insertar el certificado
```
**Tablas:** `PLZAS`
**Líneas:** L167-L171

### CLIENTE_RESTRINGIDO

rutina · rutina suelta · 3 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que indica si un tercero (tipo de identificación y número) es cliente restringido. Valida el tipo de documento contra TIPOS_DOCUMENTO y consulta la restricción con PKG_API.PRC_CLIENTE_RESTRINGIDO.
**Efecto en la forma:** Devuelve en ESTA '1' si el cliente está restringido y '0' si no; rechaza la operación con el error -20501 si el tipo de documento no existe o la consulta falla.

**Lanza error:** -20501: ; -20501: Error convirtiendo el tipo de identificacion del tercero; -20501: ERROR CONSULTANDO CLIENTE RESTRINGIDO
**Fuente:** `Procedimientos/CLIENTE_RESTRINGIDO.prc` L1-L57

**Reglas implícitas (3):**

#### OBJ-034 · Un tipo de identificación inexistente en tipos de documento se rechaza
El tipo de identificación recibido debe existir en TIPOS_DOCUMENTO; si no existe o falla la consulta, se rechaza con error -20501.
```sql
NO_DATA_FOUND u OTHERS al consultar TIPOS_DOCUMENTO.CODIGO = TIPO_IDEN
```
**Líneas:** L24-L34

#### OBJ-035 · Un cliente es restringido si está marcado como restringido y no tiene fecha de baja
Un cliente se considera restringido cuando PKG_API lo marca como restringido ('S') y no tiene fecha de baja; en otro caso no lo es.
```sql
R_CLIENTE_RES.P_SI_NO = 'S' AND R_CLIENTE_RES.P_FECHA_BAJA IS NULL
```
**Líneas:** L40-L48

#### OBJ-036 · Cualquier falla al consultar clientes restringidos se reporta con un mensaje genérico
Cualquier falla al consultar el cliente restringido se reporta con el mensaje genérico 'ERROR CONSULTANDO CLIENTE RESTRINGIDO' y el error -20501.
```sql
WHEN OTHERS al ejecutar PKG_API.PRC_CLIENTE_RESTRINGIDO
```
**Líneas:** L50-L52

### ENVIAR_CORREO

rutina · rutina suelta · 4 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que envía un correo HTML por SMTP desde el remitente PP_FUENTE hacia uno o varios destinatarios separados por ';' en PP_DESTINO, con asunto PP_TOPIC y cuerpo PP_TEXTO. No lee ni escribe tablas de negocio.
**Efecto en la forma:** Envía un correo al servidor SMTP configurado en el código; no devuelve valor ni cambia datos.

**Fuente:** `Procedimientos/ENVIAR_CORREO.prc` L1-L81

**Reglas implícitas (3):**

#### OBJ-037 · Cada dirección separada por punto y coma se registra como destinatario del correo
Cada dirección separada por ';' en PP_DESTINO se registra como destinatario del mensaje.
```sql
Cada elemento de PP_DESTINO separado por ';'
```
**Líneas:** L59-L64

#### OBJ-038 · El asunto del correo se codifica para admitir caracteres especiales
El asunto se codifica en Base64 con UTF-8 para admitir caracteres especiales.
```sql
Siempre al armar el encabezado Subject
```
**Líneas:** L68-L70

#### OBJ-039 · El cuerpo del correo se envía como HTML en codificación UTF-8
El cuerpo se envía como HTML en UTF-8 (MIME 1.0, Content-Type text/html).
```sql
Siempre al escribir el contenido del mensaje
```
**Líneas:** L71-L74

### FECHA_INGRESO_SEG

rutina · rutina suelta · 5 argumentos · estado VALID · nivel 0

**Qué hace:** Función que devuelve la fecha de ingreso de un riesgo (solicitud, póliza, clase, ramo y amparo). Primero busca la menor fecha de novedad de ingreso ('01') en RSGOS_VGNTES_NVDDES; si no hay, la busca en RSGOS_RCBOS_NVDAD.
**Efecto en la forma:** Devuelve la fecha de ingreso (o NULL si no se encuentra) y rechaza con el error -20501 si falla la consulta.

**Lee:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Lanza error:** -20501: Error consultando la fecha de ingreso del riesgo retirado ; -20501: Error consultando la fecha de ingreso del riesgo 
**Fuente:** `Funciones/FECHA_INGRESO_SEG.fnc` L1-L75

**Reglas implícitas (3):**

#### OBJ-040 · La fecha de ingreso es la menor de las novedades de ingreso del riesgo
La fecha de ingreso es la menor fecha de las novedades de tipo ingreso del riesgo en las novedades vigentes.
```sql
RIVN_TPO_NVDAD = '01' para la solicitud, póliza, clase, ramo y amparo recibidos
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L23-L32

#### OBJ-041 · Sin fecha en las novedades vigentes, el ingreso es la menor novedad de ingreso del riesgo
Si no hay fecha en las novedades vigentes, usa la menor fecha de novedad de ingreso registrada en las novedades de recibos del riesgo, limitada al certificado con la menor vigencia.
```sql
FECHA_INGRESO IS NULL y REN_TPO_NVDAD = '01'
```
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Líneas:** L34-L59

#### OBJ-042 · Sin datos en la segunda búsqueda la fecha de ingreso es nula y otro error se rechaza
Si la segunda búsqueda no encuentra datos devuelve NULL; cualquier otro error se rechaza con -20501. El manejador externo vuelve a capturar ese error y lo reemplaza por 'Error consultando la fecha de ingreso del riesgo'.
```sql
NO_DATA_FOUND devuelve NULL; WHEN OTHERS lanza -20501
```
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L60-L69

### FECHA_RETIRO_SEG

rutina · rutina suelta · 5 argumentos · estado VALID · nivel 0

**Qué hace:** Función que devuelve la fecha de retiro de un riesgo (solicitud, póliza, clase, ramo y amparo). Solo la calcula si el riesgo no está en RSGOS_VGNTES_AMPRO; la toma de las novedades de retiro ('02') de RSGOS_RCBOS_NVDAD.
**Efecto en la forma:** Devuelve la fecha de retiro (NULL si el riesgo sigue vigente o no hay novedad) y rechaza con el error -20501 si falla la consulta.

**Lee:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AMPRO`
**Lanza error:** -20501: Error consultando la fecha de ingreso del riesgo retirado 
**Fuente:** `Funciones/FECHA_RETIRO_SEG.fnc` L1-L70

**Reglas implícitas (3):**

#### OBJ-043 · Un riesgo y amparo aún vigentes se consideran no retirados y no tienen fecha de retiro
Si el riesgo y el amparo siguen en los riesgos vigentes por amparo, se considera no retirado y la fecha es NULL.
```sql
COUNT en RSGOS_VGNTES_AMPRO con RVA_NMRO_ITEM = P_SOLICITUD AND RVA_CDGO_AMPRO = P_AMPARO es distinto de 0
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L24-L30

#### OBJ-044 · Un riesgo ya no vigente toma como retiro la mayor fecha de novedad de retiro
Si el riesgo ya no está vigente, la fecha de retiro es la mayor fecha de novedad de retiro, limitada al certificado con novedad de retiro más reciente.
```sql
NVL(EXISTE,0) = 0 AND REN_TPO_NVDAD = '02'
```
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AMPRO`
**Líneas:** L30-L55

#### OBJ-045 · Sin novedad de retiro la fecha es nula y cualquier otro error se rechaza
Si no hay novedad de retiro devuelve NULL; cualquier otro error se rechaza con -20501 y el mensaje 'Error consultando la fecha de ingreso del riesgo retirado'.
```sql
NO_DATA_FOUND devuelve NULL; WHEN OTHERS lanza -20501
```
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Líneas:** L56-L61

### FUN_CIUDADES_AUTORIZADAS

rutina · rutina suelta · 2 argumentos · estado VALID · nivel 0

**Qué hace:** Función que indica si una ciudad (código de división) está autorizada para una sucursal. Consulta CDDES_ATRZDAS y, si no hay registro, busca en SCRSL.
**Efecto en la forma:** Devuelve 'S' si la ciudad está autorizada y 'N' si no; no cambia datos.

**Lee:** `CDDES_ATRZDAS`, `SCRSL`
**Fuente:** `Funciones/FUN_CIUDADES_AUTORIZADAS.fnc` L1-L41

**Reglas implícitas (3):**

#### OBJ-046 · Una ciudad está autorizada si tiene registro de autorización para esa sucursal
La ciudad está autorizada si existe registro para esa ciudad y sucursal en las ciudades autorizadas.
```sql
CAU_DIV_CDGO = P_CODIGO AND CAU_SUC_CDGO = P_SUCURSAL
```
**Tablas:** `CDDES_ATRZDAS`
**Líneas:** L16-L22

#### OBJ-047 · Sin registro, la ciudad es autorizada si hay sucursal de la compañía 40 en ella
Si no hay registro de autorización, la ciudad también se considera autorizada cuando hay una sucursal de la compañía '40' en esa ciudad.
```sql
NO_DATA_FOUND en CDDES_ATRZDAS y SUC_DIV_CDGO = P_CODIGO AND SUC_CIA_CDGO = '40'
```
**Tablas:** `SCRSL`
**Líneas:** L24-L31

#### OBJ-048 · Una ciudad sin autorización ni sucursal de la compañía 40 no está autorizada
Si no se cumple ninguna de las dos condiciones, la ciudad no está autorizada.
```sql
NO_DATA_FOUND en CDDES_ATRZDAS y en SCRSL
```
**Tablas:** `CDDES_ATRZDAS`, `SCRSL`
**Líneas:** L32-L36

### FU_RESTA_MES30

rutina · rutina suelta · 3 argumentos · estado VALID · nivel 0

**Qué hace:** Función que calcula el número de días entre dos fechas con base comercial de 30 días por mes (inclusive la fecha final). Aplica ajustes para los días 31 y para febrero (28/29 días) y usa F_ESBISIESTO para saber si el año es bisiesto. No lee ni escribe tablas.
**Efecto en la forma:** Devuelve el número de días calculado; si la fecha final es menor que la inicial devuelve 0 y deja el texto 'La Fecha Mayor es Menor ' en el parámetro de salida MENSAJE.

**Llama a:** `F_ESBISIESTO`
**Fuente:** `Funciones/FU_RESTA_MES30.fnc` L1-L80

**Reglas implícitas (8):**

#### OBJ-049 · Si la fecha final es anterior a la inicial no se calculan días y se informa el error
Si la fecha final es anterior a la fecha inicial no calcula días (devuelve 0) y informa el error por el parámetro MENSAJE.
```sql
Fechaf < Fechai (ambas truncadas a día)
```
**Líneas:** L15-L19

#### OBJ-050 · Cada mes completo entre las fechas vale 30 días más los días sobrantes del mes incompleto
Cuenta los meses completos entre la fecha inicial y la fecha final más un día, y cada mes completo vale 30 días; suma los días sobrantes del mes incompleto.
```sql
Fechaf >= Fechai AND TRUNC(MONTHS_BETWEEN(Fechaf+1, Fechai)) > 0
```
**Líneas:** L21-L30

#### OBJ-051 · Los meses de 31 días se cuentan como 30 restando un día al final del periodo
Los meses de 31 días se cuentan como 30: resta un día cuando la fecha final es día 31 o cuando es el último día de un mes de 31 días.
```sql
TO_CHAR(Fechaf,'DD') = '31' OR (último día del mes de referencia = '31' AND Fechaf >= LAST_DAY del mes de referencia)
```
**Líneas:** L22-L28

#### OBJ-052 · Se resta un día en periodos de 1 a 3 meses que van del día 31 al último día 30
Cuando hay entre 1 y 3 meses completos y el total es 31, 61 o 91 días, resta un día si la fecha inicial es día 31 y la final es el día 30 último del mes (caso Mantis 3553).
```sql
((Meses = 1 AND Ndias = 31) OR (Meses = 2 AND Ndias = 61) OR (Meses = 3 AND Ndias = 91)) AND TO_CHAR(Fechai,'DD') = '31' AND TO_CHAR(Fechaf,'DD') = '30' AND Fechaf = LAST_DAY(Fechaf)
```
**Líneas:** L31-L36

#### OBJ-053 · Sin mes completo, los días son la diferencia entre fechas, con ajuste de los meses de 31
Si no hay un mes completo, los días son la diferencia entre la fecha final más uno y la inicial, restando un día cuando la fecha final es 31 o último día de un mes de 31 días.
```sql
TRUNC(MONTHS_BETWEEN(Fechaf+1, Fechai)) = 0
```
**Líneas:** L37-L45

#### OBJ-054 · Un periodo dentro de febrero se ajusta para que febrero cuente como mes de 30 días
Ajusta los días de febrero para que cuente como mes de 30 días: suma 2 días si la fecha final es 28 de febrero de año no bisiesto, o 1 día si es 29 de febrero, cuando ambas fechas están en febrero y la inicial no es día 1.
```sql
TO_CHAR(Fechai,'MM') = '02' AND TO_CHAR(Fechaf,'MM') = '02' AND TO_CHAR(Fechai,'DD') <> '01' AND (Fechaf = 28/02 con F_ESBISIESTO(Fechaf) = 'N' OR Fechaf = 29/02)
```
**Líneas:** L48-L55

#### OBJ-055 · Un periodo desde el 30 de diciembre hasta febrero se ajusta según el día final
Ajusta los días cuando la fecha inicial es 30 de diciembre y la final cae en febrero: suma 2 días si la final es 27 de febrero de año no bisiesto, y resta 1 día si es 29 de febrero.
```sql
TO_CHAR(Fechai,'DDMM') = '3012' AND TO_CHAR(Fechaf,'MM') = '02' AND TO_CHAR(Fechai,'DD') <> '01' AND (Fechaf = 27/02 con F_ESBISIESTO(Fechaf) = 'N' OR Fechaf = 29/02)
```
**Líneas:** L56-L63

#### OBJ-056 · Un periodo desde el 29 de diciembre hasta el 27 de febrero no bisiesto suma un día
Ajusta los días cuando la fecha inicial es 29 de diciembre y la final es 27 de febrero de año no bisiesto: suma 1 día.
```sql
TO_CHAR(Fechai,'DDMM') = '2912' AND TO_CHAR(Fechaf,'MM') = '02' AND TO_CHAR(Fechai,'DD') <> '01' AND TO_CHAR(Fechaf,'DDMM') = '2702' AND F_ESBISIESTO(Fechaf) = 'N'
```
**Líneas:** L69-L73

### INMUEBLE

rutina · rutina suelta · 15 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que aplica una novedad de inmueble a una solicitud: actualiza la dirección de residencia (DIRECCIONES) con dirección, división política y, si vienen, teléfono, estrato y metraje, y registra la novedad en RSGOS_VGNTES_NVDDES. Cuando la novedad es '05' valida las políticas de hogar.
**Efecto en la forma:** Informa los errores en el parámetro MENSAJE y detiene el proceso, salvo cuando la novedad '05' no cumple las políticas de hogar, caso en que rechaza la operación con el error -20501.

**Escribe:** `INSERT RSGOS_VGNTES_NVDDES`, `UPDATE DIRECCIONES`
**Lee:** `ARRNDTRIOS`, `RSGOS_VGNTES_AMPRO`
**Lanza error:** -20501: No se puede realizar la novedad no cumple con pol�ticas de hogar.
**Llama a:** `PKG_OPERACION.FUN_ANEXO_HOGAR`, `PKG_OPERACION.FUN_SERVICIO_ASISTENCIA`
**Fuente:** `Procedimientos/INMUEBLE.prc` L1-L166

**Reglas implícitas (7):**

#### OBJ-057 · Una solicitud sin arrendatario asociado termina sin cambios e informa el error
La solicitud debe tener un arrendatario asociado; si no existe o hay error al buscarlo, termina sin hacer cambios e informa el error en MENSAJE.
```sql
No existe fila en ARRNDTRIOS con arr_nmro_slctud = SOLICITUD (NO_DATA_FOUND) o cualquier otro error en la consulta
```
**Tablas:** `ARRNDTRIOS`
**Líneas:** L36-L48

#### OBJ-058 · La dirección de residencia de la solicitud se actualiza con su división política y usuario
Actualiza la dirección de residencia de la solicitud con la nueva dirección y división política, y registra el usuario y la fecha de modificación.
```sql
di_solicitud = SOLICITUD AND di_tpo_drccion = 'R'
```
**Tablas:** `DIRECCIONES`
**Líneas:** L49-L61

#### OBJ-059 · El teléfono de la dirección de residencia solo se actualiza si se envía uno
Actualiza el teléfono de la dirección de residencia solo si se envía un teléfono.
```sql
TELEFONO IS NOT NULL
```
**Tablas:** `DIRECCIONES`
**Líneas:** L62-L75

#### OBJ-060 · El estrato de la dirección de residencia solo se actualiza si se envía uno
Actualiza el estrato de la dirección de residencia solo si se envía un estrato.
```sql
ESTRATO IS NOT NULL
```
**Tablas:** `DIRECCIONES`
**Líneas:** L77-L90

#### OBJ-061 · El área de la dirección de residencia solo se actualiza si se envía el metraje
Actualiza el área (metraje) de la dirección de residencia solo si se envía el metraje.
```sql
P_METRAJE IS NOT NULL
```
**Tablas:** `DIRECCIONES`
**Líneas:** L92-L105

#### OBJ-062 · Se registra la novedad de riesgo vigente y, si ya existe en el periodo, se informa y continúa
Registra la novedad de riesgo vigente con la fecha de novedad, amparo, ramo, solicitud, póliza, clase de póliza, tipo de novedad y valor asegurado. Si la inserción falla, informa 'Solo se puede insertar una novedad por periodo.' en MENSAJE y el proceso continúa.
```sql
Siempre; error en el INSERT o SQL%NOTFOUND
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L107-L137

#### OBJ-063 · Modificar datos con tarifación externa exige anexo de hogar y asistencia en la nueva ciudad
En una novedad de modificación de datos, si algún amparo de la solicitud tiene tarifación externa (hogar), exige que la póliza tenga anexo de hogar y que la nueva división política tenga servicio de asistencia; si no, rechaza con el error -20501.
```sql
NOVEDAD = '05' AND existe amparo en RSGOS_VGNTES_AMPRO con RVA_NMRO_ITEM = SOLICITUD y APR_TRFCION_EXTRNA = 'S' AND (PKG_OPERACION.FUN_ANEXO_HOGAR(POLIZA) = 'N' OR PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(div_politica) = 'N')
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L139-L163

### INSERTAR_AUDITORIA

rutina · rutina suelta · 19 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que inserta un registro en la tabla de auditoría ADTRIAS con la tabla afectada, hasta 10 llaves, campo, valor anterior, valor nuevo, módulo, usuario, fecha y razón.
**Efecto en la forma:** Registra la fila de auditoría; si falla no rechaza la operación y devuelve el error en el parámetro de salida MENSAJE.

**Escribe:** `INSERT ADTRIAS`
**Fuente:** `Procedimientos/INSERTAR_AUDITORIA.prc` L1-L24

**Reglas implícitas (1):**

#### OBJ-064 · Un error al registrar la auditoría se informa en el mensaje sin detener el proceso
Cualquier error al insertar la auditoría se captura y se informa en MENSAJE como 'Error al actualizar la tabla de auditoria.' más el mensaje de Oracle, sin lanzar excepción.
```sql
WHEN OTHERS en el INSERT en ADTRIAS
```
**Tablas:** `ADTRIAS`
**Líneas:** L15-L20

### INSERTAR_CERTIFICADO

rutina · rutina suelta · 5 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que genera un certificado para una póliza: lee los datos de la póliza en PLZAS, toma el siguiente número de certificado de la secuencia CER_SEQ y el consecutivo de extractos de CNSCTVOS_EXTRCTOS (que incrementa en 1), inserta el certificado en CRTFCDOS y deja ese certificado en PLZAS.
**Efecto en la forma:** Rechaza la operación con errores -20501 a -20506 si falta la póliza o la numeración de extractos, o si no se puede insertar o asociar el certificado.

**Escribe:** `INSERT CRTFCDOS`, `UPDATE CNSCTVOS_EXTRCTOS`, `UPDATE PLZAS`
**Lee:** `CNSCTVOS_EXTRCTOS`, `PLZAS`
**Lanza error:** -20501: NO EXISTE LA POLIZA; -20501: NO EXISTE NUMERACION PARA LOS EXTRACTOS; -20502: ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS; -20503: NO EXISTE NUMERACION PARA LOS EXTRACTOS; -20504: ERROR AL ACTUALIZAR LA NUMERACION PARA LOS EXTRACTOS; -20505: NO PUDO INSERTAR EN CERTIFICADOS.; -20506: NO PUDO INSERTAR EN CERTIFICADOS.
**Fuente:** `Procedimientos/INSERTAR_CERTIFICADO.prc` L1-L140

**Reglas implícitas (7):**

#### OBJ-065 · El certificado cubre desde el primer hasta el último día del mes del periodo recibido
Fija la fecha inicial como el primer día del periodo recibido (DDMMYYYY) y la fecha final como el último día de ese mes.
```sql
Siempre
```
**Líneas:** L53-L54

#### OBJ-066 · No se crea el certificado si la póliza no existe
La póliza debe existir en PLZAS; si no, rechaza con el error -20501 'NO EXISTE LA POLIZA'.
```sql
No existe fila en PLZAS con POL_NMRO_PLZA = POLIZA (NO_DATA_FOUND)
```
**Tablas:** `PLZAS`
**Líneas:** L56-L81

#### OBJ-067 · No se crea el certificado si falta la numeración de extractos o falla su lectura
Debe existir la numeración de extractos en CNSCTVOS_EXTRCTOS: rechaza con -20501 si no hay fila y con -20502 si falla la lectura por otro motivo.
```sql
SELECT de CSE_NMRO_EXTRCTO sin filas (NO_DATA_FOUND) u otro error
```
**Tablas:** `CNSCTVOS_EXTRCTOS`
**Líneas:** L85-L94

#### OBJ-068 · El consecutivo de extractos aumenta en uno y se rechaza si no hay numeración
Incrementa en 1 el consecutivo de extractos tras leerlo; rechaza con -20503 si no hay numeración y con -20504 si falla la actualización.
```sql
UPDATE de CSE_NMRO_EXTRCTO sin filas (NO_DATA_FOUND) u otro error
```
**Tablas:** `CNSCTVOS_EXTRCTOS`
**Líneas:** L95-L104

#### OBJ-069 · El certificado se crea con los datos de la póliza, 30 días de vigencia y valores en cero
Inserta el certificado en CRTFCDOS copiando los datos de la póliza y fijando valores propios: código del certificado igual al número de extracto, 30 días de vigencia, estado de producción '00', tipo de modificación 'I', usuario conectado, fecha de modificación actual y valores de saldo, popularía, cuota de prima, total y cuota fax en 0.
```sql
Siempre, después de leer la póliza y el consecutivo de extractos
```
**Tablas:** `CRTFCDOS`
**Líneas:** L105-L124

#### OBJ-070 · Se rechaza la creación del certificado si el registro no se puede insertar
Si el INSERT del certificado devuelve NO_DATA_FOUND, rechaza con el error -20505 'NO PUDO INSERTAR EN CERTIFICADOS.'.
```sql
WHEN NO_DATA_FOUND en el INSERT en CRTFCDOS
```
**Tablas:** `CRTFCDOS`
**Líneas:** L125-L126

#### OBJ-071 · El nuevo certificado se asigna a la póliza y se rechaza si ninguna póliza coincide
Asigna el nuevo número de certificado a la póliza (POL_NMRO_CRTFCDO); si ninguna fila coincide con póliza, ramo y clase, rechaza con el error -20506.
```sql
POL_NMRO_PLZA = POLIZA AND POL_RAM_CDGO = RAMO AND POL_CDGO_CLSE = CLASE; SQL%NOTFOUND
```
**Tablas:** `PLZAS`
**Líneas:** L129-L136

### INSERTAR_REGISTRO

rutina · rutina suelta · 4 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que inserta en CSNES_PLZAS un registro con la solicitud, la fecha de mora, la póliza nueva, la póliza anterior, el usuario conectado y la fecha actual.
**Efecto en la forma:** Rechaza la operación con el error -20501 (con el mensaje de Oracle) si el INSERT falla.

**Escribe:** `INSERT CSNES_PLZAS`
**Lanza error:** -20501: 
**Fuente:** `Procedimientos/INSERTAR_REGISTRO.prc` L1-L20

**Reglas implícitas (2):**

#### OBJ-072 · Todo registro guarda el usuario de base de datos y la fecha del sistema como auditoría
Registra el usuario de base de datos y la fecha del sistema como auditoría del registro.
```sql
Siempre
```
**Tablas:** `CSNES_PLZAS`
**Líneas:** L12-L13

#### OBJ-073 · Cualquier error al insertar el registro se rechaza con el texto del error original
Cualquier error en el INSERT se convierte en el error -20501 con el texto del error original.
```sql
WHEN OTHERS
```
**Tablas:** `CSNES_PLZAS`
**Líneas:** L14-L16

### INSERTA_CONCEPTO_LIQUIDACION

rutina · rutina suelta · 17 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que registra un concepto de valor en la liquidación de una solicitud y periodo: asegura el encabezado en LQDCNES, crea o reutiliza el detalle en LQDCNES_DTLLE con su serie y inserta o actualiza el valor del concepto en VLRES_LQDCION.
**Efecto en la forma:** Rechaza la operación con errores -20800 a -20806 si falla alguna inserción o actualización, y puede cambiar el tipo de liquidación recibido (TPO_LQDCION) a '03'.

**Escribe:** `INSERT LQDCNES`, `INSERT LQDCNES_DTLLE`, `INSERT VLRES_LQDCION`, `UPDATE VLRES_LQDCION`
**Lee:** `LQDCNES`, `LQDCNES_DTLLE`, `VLRES_PRDCTO`
**Lanza error:** -20801: Error insertando los valores de la liquidacion. < CNCPTO_VLOR >; -20801: Error insertando los valores de la liquidacion.; -20800: Error actualizando los valores de la liquidacion.; -20803: No pudo Adicionar la Liquidacion ; -20804: Error al insertar la liquidacion; -20805: No pudo Adicionar la Liquidacion ; -20806: No adiciono la liquidacion, tipo ya existe; -20806: Error insertando el detalle de la liquidacion.
**Fuente:** `Procedimientos/INSERTA_CONCEPTO_LIQUIDACION.prc` L1-L242

**Reglas implícitas (6):**

#### OBJ-074 · Sin encabezado de liquidación para la solicitud y periodo, se crea con la fecha de pago
Si no existe el encabezado de liquidación para la solicitud, tipo y periodo, lo crea con la fecha de pago; si falla, rechaza con -20803 o -20804.
```sql
No existe fila en LQDCNES con LQD_NMRO_SLCTUD, LQD_TPO_LQDCION y LQD_PRDO iguales a los recibidos
```
**Tablas:** `LQDCNES`
**Líneas:** L137-L160

#### OBJ-075 · Una liquidación con otra fecha de pago pasa a tipo 03 con un encabezado nuevo o existente
Si el encabezado existe con otra fecha de pago, crea un encabezado de tipo '03' con la nueva fecha y cambia TPO_LQDCION a '03'; si ya existe ese encabezado, solo cambia el tipo a '03'; otros errores rechazan con -20806 y -20805 si no se inserta fila.
```sql
Existe fila en LQDCNES AND LQD_FCHA_PGO != FCHA_PGO
```
**Tablas:** `LQDCNES`
**Líneas:** L161-L178

#### OBJ-076 · La serie del detalle de liquidación es la mayor existente más uno, o uno si no hay
La serie del detalle es la máxima serie existente para la solicitud, tipo y periodo más 1, o 1 si no hay ninguna.
```sql
MENSAJE IS NULL
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L191-L199

#### OBJ-077 · Se crea detalle de liquidación si no hay uno abierto en las fechas o si cambia el valor asegurado
Crea un detalle de liquidación con estado '01' cuando no hay uno en estado '01' para las mismas fechas desde y hasta, o siempre cuando el origen es 'A' (cambio de valor asegurado) para no perder el valor anterior; si falla, rechaza con -20806.
```sql
c_lqdcnes_dtlle%NOTFOUND OR ORGEN = 'A'
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L200-L228

#### OBJ-078 · Un concepto de valor de recuperación siempre genera una nueva fila de valores de liquidación
Si el concepto de valor es de recuperación (VLRES_PRDCTO con VPR_ESTDO_CNTA = 'R'), siempre inserta una nueva fila en VLRES_LQDCION (Mantis 46015); si falla, rechaza con -20801.
```sql
COUNT de VLRES_PRDCTO con VPR_CDGO = CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'R' > 0
```
**Tablas:** `VLRES_LQDCION`, `VLRES_PRDCTO`
**Líneas:** L63-L89

#### OBJ-079 · Un concepto sin recuperación actualiza el valor de liquidación o lo inserta si no existe
Si el concepto no es de recuperación, actualiza el valor (VLQ_VLOR) de la fila existente de VLRES_LQDCION y, si no existe, la inserta; errores rechazan con -20801 al insertar o -20800 al actualizar.
```sql
El concepto no es de recuperación; UPDATE de VLRES_LQDCION sin filas (SQL%NOTFOUND) dispara el INSERT
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L90-L127

### INSERTA_RECHAZO

rutina · rutina suelta · 10 argumentos · estado VALID · nivel 0

**Qué hace:** Inserta en NVDDES_RCHZDAS un registro de novedad rechazada con certificado, póliza, clase de póliza, código de rechazo, número y contenido del registro, solicitud, usuario y la fecha actual. Siempre graba el ramo '12', sin usar el parámetro RAMO.
**Efecto en la forma:** Deja el rechazo registrado; si el insert falla por un motivo distinto a duplicado, devuelve el texto del error en MENSAJE sin abortar.

**Escribe:** `INSERT NVDDES_RCHZDAS`
**Fuente:** `Procedimientos/INSERTA_RECHAZO.prc` L1-L34

**Reglas implícitas (3):**

#### OBJ-080 · Todo rechazo se guarda con el ramo fijo 12 sin importar el ramo recibido
El rechazo se guarda siempre con el ramo fijo '12' en nrz_ram_cdgo, ignorando el ramo recibido.
```sql
Siempre
```
**Tablas:** `NVDDES_RCHZDAS`
**Líneas:** L21-L26

#### OBJ-081 · Un rechazo ya registrado se ignora sin error ni mensaje
Si el rechazo ya existe (clave duplicada) se ignora sin error ni mensaje.
```sql
DUP_VAL_ON_INDEX
```
**Tablas:** `NVDDES_RCHZDAS`
**Líneas:** L27-L29

#### OBJ-082 · Cualquier otro fallo al registrar un rechazo se informa en el mensaje sin lanzar excepción
Ante cualquier otro error al insertar, no lanza excepción: devuelve en MENSAJE 'Error insercion tabla de novedades' seguido del error.
```sql
WHEN OTHERS
```
**Tablas:** `NVDDES_RCHZDAS`
**Líneas:** L30-L31

### NOVEDAD_JURIDICO_AMPARO

rutina · rutina suelta · 3 argumentos · estado VALID · nivel 0

**Qué hace:** Función que devuelve 1 o 0 para una solicitud y un amparo. Busca en DDAS_VGNTES_ARRNDMNTOS una demanda en estado '01' cuya fecha de mora coincide con la de AMPROS_SNSTROS para el amparo. Si no hay ninguna, consulta AVSOS_SNSTROS para obtener sucursal y siniestro, y decide con PKG_GENERAL_PROCESOS.FUN_PROCESOS_SN.
**Efecto en la forma:** Sin efecto visible para el usuario; solo devuelve un indicador (1 o 0) que usa quien la invoca.

**Lee:** `AVSOS_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`
**Fuente:** `Funciones/NOVEDAD_JURIDICO_AMPARO.fnc` L1-L76

**Reglas implícitas (3):**

#### OBJ-083 · Con demanda vigente en estado 01 y misma fecha de mora del amparo, el siniestro cuenta como jurídico
Si existe una demanda vigente en estado '01' con fecha de mora igual a la del amparo de siniestro, devuelve 1.
```sql
DVA_NMRO_SLCTUD = NMRO_SOLICITUD AND DVA_FCHA_MRA = AMS_FCHA_MRA AND AMS_CDGO_AMPRO = AMPARO AND DVA_ESTDO = '01'
```
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Líneas:** L20-L27

#### OBJ-084 · Sin demanda coincidente, la sucursal y el siniestro se toman del aviso de siniestro de la solicitud
Si no hay demanda que cumpla, intenta obtener sucursal y siniestro del aviso de siniestro de la solicitud; si la consulta falla, deja la sucursal en nulo.
```sql
C_SNSTROS%NOTFOUND AND C_SNSTROS%ROWCOUNT = 0
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L39-L51

#### OBJ-085 · Sin demanda, la novedad jurídica es 0 si el proceso responde N y 1 en los demás casos
Cuando no hay demanda, devuelve 0 si PKG_GENERAL_PROCESOS.FUN_PROCESOS_SN responde 'N' y 1 en cualquier otro caso.
```sql
PKG_GENERAL_PROCESOS.FUN_PROCESOS_SN(V_SUCURSAL, NMRO_SOLICITUD, V_FECHA_MORA, V_SINIESTRO) = 'N'
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L53-L61

### PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO

rutina · paquete `PKG_DETALLE_OPERACION` · 10 argumentos · estado VALID · nivel 0

**Qué hace:** Crea o actualiza en DATOS_CONTRATOS los datos del contrato de una solicitud. Si el concepto es '01' (canon) inserta el contrato con fecha de ingreso, canon inicial, periodos de 12 y datos reales 'S'. Para otros conceptos actualiza CUOTA_INICIAL. Luego llama a METODO_AUMENTOS_CONTRATO. El tratamiento de aumentos e IVA depende de si el destino es 'C'.
**Efecto en la forma:** Rechaza la operación con el error -20501 'Error en el ingreso de datos del contrato' si cualquier paso falla.

**Escribe:** `INSERT DATOS_CONTRATOS`, `UPDATE DATOS_CONTRATOS`
**Lanza error:** -20501: Error en el ingreso de datos del contrato 
**Llama a:** `FECHA_INGRESO_SEG`
**Fuente:** `Packages/PKG_DETALLE_OPERACION.pkb` L5674-L5846

**Reglas implícitas (6):**

#### OBJ-086 · En contratos de destino comercial, un porcentaje de aumento nulo o en cero se toma como 100
Para destino 'C' el porcentaje de aumento es 100 cuando llega nulo o en cero; en caso contrario se usa el recibido.
```sql
P_DESTINO = 'C' AND NVL(P_PORCENTAJE, 0) = 0
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5694-L5700

#### OBJ-087 · Con destino comercial y concepto 01 se crea el contrato con los datos de aumento e ingreso recibidos
Para destino 'C' y concepto '01' inserta el contrato con el tipo de aumento, el porcentaje y el indicador de IVA comercial recibidos; el canon inicial es el valor de ingreso (0 si no existe), la cuota inicial es 0, periodo inicial y de prórroga son 12 y DATOS_REALES es 'S'. Luego llama a METODO_AUMENTOS_CONTRATO.
```sql
P_DESTINO = 'C' AND P_CONCEPTO = '01'
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5702-L5757

#### OBJ-088 · Con destino comercial y otro concepto distinto de 01 solo se actualiza la cuota inicial del contrato
Para destino 'C' y concepto distinto de '01' actualiza CUOTA_INICIAL con el valor de ingreso de la cuota (0 si no existe) y llama a METODO_AUMENTOS_CONTRATO.
```sql
P_DESTINO = 'C' AND P_CONCEPTO <> '01'
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5758-L5766

#### OBJ-089 · Con destino no comercial y concepto 01 se crea el contrato con aumento tipo 1 y porcentaje 100
Para destino distinto de 'C' y concepto '01' inserta el contrato con tipo de aumento 1, porcentaje 100, INCLUYE_IVA_COMERCIAL 'N', cuota inicial 0 y DATOS_REALES 'S'. Luego llama a METODO_AUMENTOS_CONTRATO.
```sql
P_DESTINO <> 'C' AND P_CONCEPTO = '01'
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5770-L5827

#### OBJ-090 · Con destino no comercial y otro concepto distinto de 01 se actualiza la cuota inicial del contrato
Para destino distinto de 'C' y concepto distinto de '01' actualiza CUOTA_INICIAL con el valor de ingreso de la cuota y llama a METODO_AUMENTOS_CONTRATO.
```sql
P_DESTINO <> 'C' AND P_CONCEPTO <> '01'
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5829-L5836

#### OBJ-091 · Un error al ingresar los datos del contrato se informa como error 20501 con el detalle original
Cualquier error se convierte en el error -20501 'Error en el ingreso de datos del contrato' con el detalle original.
```sql
WHEN OTHERS
```
**Tablas:** `DATOS_CONTRATOS`
**Líneas:** L5841-L5846

### PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO

rutina · paquete `PKG_DETALLE_OPERACION` · 13 argumentos · estado VALID · nivel 0

**Qué hace:** Reingresa al seguro una solicitud retirada. Para el amparo indicado, o para todos los del ramo si el amparo es '01', toma los últimos valores recibidos de RSGOS_RCBOS_AVLOR, valida la operación, registra la novedad de reingreso con PKG_OPERACION.PRC_NOVEDADES y copia las novedades. Después reactiva la cobertura de pago de siniestros, levanta la suspensión y confirma la transacción.
**Efecto en la forma:** Rechaza el reingreso con errores -20501, -20503, -20504 o -20233 si falla una validación, y hace COMMIT cuando termina sin mensaje de error.

**Lee:** `AMPROS_PRDCTO`, `RCHZOS_NVDDES`, `RSGOS_RCBOS_AVLOR`
**Lanza error:** -20501: ; -20501: ; -20503: El c�digo arrojado como error no existe. Consulte al administrador del sistema.; -20504: No se puede realizar el reingreso al seguro. ; -20501: ; -20501: ; -20233: ; -20501: Error en ativar la cobertura ..
**Transacción:** COMMIT
**Llama a:** `INSERTAR_AUDITORIA`, `PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA`, `PKG_OPERACION.PRC_NOVEDADES`, `PKG_OPERACION.PRC_VALIDA_MANUAL`
**Fuente:** `Packages/PKG_DETALLE_OPERACION.pkb` L1426-L1723

**Reglas implícitas (11):**

#### OBJ-092 · La fecha de la novedad de reingreso se calcula y, si hay mensaje, el reingreso se rechaza
La fecha de la novedad de reingreso se obtiene con FUN_TRAER_FECHA; si devuelve mensaje se rechaza con -20501.
```sql
MENSAJE IS NOT NULL tras FUN_TRAER_FECHA
```
**Líneas:** L1490-L1497

#### OBJ-093 · Con amparo 01 se reingresan todos los amparos del ramo, de lo contrario solo el indicado
Si el amparo recibido es '01' se reingresan todos los amparos del ramo; si no, solo el indicado.
```sql
P_AMPARO = '01'
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L1499-L1510

#### OBJ-094 · El reingreso usa los valores más recientes de cada concepto del amparo, sin los amparos 02 y 03
Los valores a reingresar son los más recientes (por fecha de modificación) de RSGOS_RCBOS_AVLOR para cada concepto del amparo; se excluyen los amparos '02' y '03'.
```sql
RAV_CDGO_AMPRO NOT IN ('02', '03') AND trunc(RAV_FCHA_MDFCCION) = máxima fecha de modificación
```
**Tablas:** `RSGOS_RCBOS_AVLOR`
**Líneas:** L1447-L1466

#### OBJ-095 · Antes de reingresar se busca la tasa del riesgo retirado y un mensaje rechaza la operación
Antes de cada reingreso se busca la tasa del riesgo retirado; si devuelve mensaje se rechaza con -20501.
```sql
PRC_BUSCAR_TASA_REINGRESO devuelve MENSAJE IS NOT NULL
```
**Líneas:** L1521-L1538

#### OBJ-096 · Con el primer concepto de cada amparo se valida el seguro y la regla manual de la operación
Con el primer concepto de cada amparo se valida el seguro con PRC_VALIDAR_SEGURO y la regla manual con PKG_OPERACION.PRC_VALIDA_MANUAL.
```sql
ENTRO = 0
```
**Líneas:** L1541-L1572

#### OBJ-097 · Un rechazo de tipo error en la validación impide el reingreso al seguro
Si la validación devuelve un código de rechazo, se busca en RCHZOS_NVDDES; si no existe se lanza -20503, y si el tipo es 'E' (error) se lanza -20504 'No se puede realizar el reingreso al seguro' con su descripción.
```sql
RECHAZO IS NOT NULL AND TIPO = 'E'
```
**Tablas:** `RCHZOS_NVDDES`
**Líneas:** L1574-L1594

#### OBJ-098 · Cada concepto reingresado se registra como novedad y se copia, y un mensaje rechaza el reingreso
Registra la novedad de reingreso de cada concepto con PKG_OPERACION.PRC_NOVEDADES (valor anterior 0 y valor tomado del último recibo) y copia las novedades con PRC_COPIAR_NOVEDADES; si alguna devuelve mensaje se rechaza con -20501.
```sql
MENSAJE IS NOT NULL tras PRC_NOVEDADES o PRC_COPIAR_NOVEDADES
```
**Tablas:** `RSGOS_RCBOS_AVLOR`
**Líneas:** L1596-L1636

#### OBJ-099 · El reingreso al seguro se audita una sola vez por amparo, con su primer concepto
Registra una auditoría 'Reingreso al seguro' del campo RIVN_VLOR_DFRNCIA solo para el primer concepto de cada amparo.
```sql
ENTRO = 0
```
**Líneas:** L1638-L1658

#### OBJ-100 · Al reingresar el amparo 01 se reingresa también el contrato
Si se reingresa el amparo '01' se reingresa también el contrato con PRC_REINGRESA_CONTRATO.
```sql
R_AMP.APR_CDGO_AMPRO = '01'
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L1665-L1667

#### OBJ-101 · El reingreso reactiva el pago de siniestros de las coberturas y reporta el error de activación
Reactiva el pago de siniestros de las coberturas con PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA; conserva el error -20233 y convierte cualquier otro error en -20501 'Error en ativar la cobertura'.
```sql
WHEN OTHERS AND SQLCODE = -20233
```
**Líneas:** L1697-L1713

#### OBJ-102 · Sin errores en el reingreso se levanta la suspensión de la solicitud y se confirma la transacción
Levanta la suspensión de la solicitud con FUN_LEVANTA_SUSPENSION y confirma la transacción con COMMIT si no hay mensaje de error.
```sql
MENSAJE IS NULL
```
**Líneas:** L1717-L1721

### PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA

rutina · paquete `PKG_INTERFACE_TRONADOR` · 7 argumentos · estado VALID · nivel 0

**Qué hace:** Calcula el valor de la prima y el valor asegurado de un amparo y concepto que se tarifican en Tronador. Valida el amparo (AMPROS_PRDCTO) y el concepto (VLRES_PRDCTO) y toma como referencia el canon de RSGOS_VGNTES_AVLOR. Para el concepto '26' (hogar) y el '31' (asistencia) obtiene la prima con las funciones o procedimientos de Tronador.
**Efecto en la forma:** Devuelve P_VALOR_PRIMA y P_VALOR_ASEGURADO, o rechaza con los errores -20501 o -20502 si el amparo, el concepto, la dirección o la prima no se pueden obtener.

**Lee:** `AMPROS_PRDCTO`, `DIRECCIONES`, `RSGOS_VGNTES_AVLOR`, `VLRES_PRDCTO`
**Lanza error:** -20501: El amparo no existe en la aplicaci�n.; -20501: El concepto no existe en la aplicaci�n.; -20501: Error obteniendo la prima de hogar.; -20501: Error obteniendo la prima de hogar.; -20501: Error en direcci�n ; -20502: Error en direcci�n ; -20502: Error en obtener prima de asistencia 
**Fuente:** `Packages/PKG_INTERFACE_TRONADOR.pkb` L51-L186

**Reglas implícitas (7):**

#### OBJ-103 · El amparo debe existir para el ramo y de él se toman tarificación, ramo Tronador y subproducto
El amparo debe existir para el ramo en AMPROS_PRDCTO; de ahí se toman la marca de tarifación externa, el ramo y la sección Tronador y el subproducto. Si no existe se rechaza con -20501.
```sql
APR_CDGO_AMPRO = P_AMPARO AND APR_RAM_CDGO = P_RAMO
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L72-L82

#### OBJ-104 · El concepto debe existir para el ramo y de él se toma el código de cobertura
El concepto debe existir para el ramo en VLRES_PRDCTO, de donde se toma el código de cobertura. Si no existe se rechaza con -20501.
```sql
VPR_RAM_CDGO = P_RAMO AND VPR_CDGO = P_CONCEPTO
```
**Tablas:** `VLRES_PRDCTO`
**Líneas:** L84-L94

#### OBJ-105 · La prima solo se calcula si el amparo tiene tarificación externa
Solo se calcula la prima si el amparo tiene tarificación externa; en caso contrario no se asigna ningún valor a las salidas.
```sql
V_TARIFACION = 'S'
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L99-L184

#### OBJ-106 · El valor de referencia de la prima es el canon vigente de la solicitud, o 0 si no hay datos
El valor de referencia es la suma del canon (amparo '01', concepto '01') de la solicitud en RSGOS_VGNTES_AVLOR; si no hay datos es 0.
```sql
RVL_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR = '01'
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L101-L112

#### OBJ-107 · La prima de hogar solo se calcula con canon mayor que 0, usando cliente especial o genérico
Para el concepto '26' (hogar), si el canon es mayor que 0, consulta con F223HGLIB_EXISTENIT si el cliente es especial. Si no lo es usa la identificación 99999999 y obtiene prima y valor asegurado con P223HGLIB_PCC127. Si el canon no es mayor que 0, ambos valores son 0. Un error en cualquiera de las dos llamadas se rechaza con -20501 'Error obteniendo la prima de hogar'.
```sql
P_CONCEPTO = '26' AND V_VALOR_CONCEPTO > 0
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L115-L142

#### OBJ-108 · Para asistencia, el código Tronador sale de la dirección de riesgo o, si falta, de la de envío
Para el concepto '31' (asistencia) obtiene el código Tronador de la dirección de riesgo ('R') de la solicitud en DIRECCIONES; si no existe usa la dirección 'E'. Si tampoco existe se rechaza con -20501 y ante otro error con -20502.
```sql
P_CONCEPTO = '31' AND DI_TPO_DRCCION = 'R' (alterno 'E')
```
**Tablas:** `DIRECCIONES`
**Líneas:** L144-L170

#### OBJ-109 · La prima de asistencia sale de la tarifa externa con valor asegurado 0, o 0 si no hay dato
Para el concepto '31' el valor asegurado es 0 y la prima sale de F223_PCC127; si no hay dato la prima es 0 y ante otro error se rechaza con -20502 'Error en obtener prima de asistencia'.
```sql
P_CONCEPTO = '31'
```
**Líneas:** L172-L182

### PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP

rutina · paquete `PKG_NOVEDADES_WEB_JAVA` · 24 argumentos · estado VALID · nivel 0

**Qué hace:** Cuando se hace una novedad de aumento sobre el canon de arrendamiento (amparo '01', concepto '01'), aumenta automáticamente el valor asegurado del amparo de cláusula penal (amparo '13', concepto '32') al doble del nuevo canon. Si la cláusula penal tiene IVA, el doble se calcula sobre el canon sin IVA. Registra el cambio con PKG_OPERACION.PRC_NOVEDADES.
**Efecto en la forma:** Actualiza el valor asegurado de la cláusula penal y marca P_RLZO_AMNTO_CP en 'S'. Si no puede consultar el valor asegurado actual, devuelve un mensaje de error en P_MENSAJE y termina.

**Lee:** `RSGOS_VGNTES_AVLOR`, `VLRES_PRDCTO`
**Llama a:** `PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA`, `PKG_OPERACION.PRC_NOVEDADES`, `PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL`
**Fuente:** `Packages/PKG_NOVEDADES_WEB_JAVA.pkb` L2792-L2984

**Reglas implícitas (7):**

#### OBJ-110 · El aumento de cláusula penal solo actúa cuando la novedad es de aumentos
Solo actúa cuando la novedad es de aumentos.
```sql
P_NOVEDAD = '04'
```
**Líneas:** L2858-L2858

#### OBJ-111 · El aumento de cláusula penal solo sigue si la solicitud tiene el concepto de cláusula penal
Solo continúa si la solicitud tiene el concepto de cláusula penal ('32' del amparo '13') en RSGOS_VGNTES_AVLOR.
```sql
RVL_CDGO_AMPRO = '13' AND RVL_CNCPTO_VLOR = '32'
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L2887-L2899

#### OBJ-112 · Si falla la consulta del valor asegurado de la cláusula penal, se informa el error y se termina
Lee el valor asegurado actual de la cláusula penal y, si la consulta falla, devuelve en P_MENSAJE ' ERROR AL CONSULTAR VALOR ASEGURADO DEL AMPARO CLAUSULA PENAL. ' y termina.
```sql
WHEN OTHERS en la consulta de RVL_VLOR
```
**Tablas:** `RSGOS_VGNTES_AVLOR`, `VLRES_PRDCTO`
**Líneas:** L2901-L2917

#### OBJ-113 · El aumento de cláusula penal solo sigue si la solicitud tiene el concepto de canon
Solo continúa si la solicitud tiene el concepto de canon ('01' del amparo '01').
```sql
RVL_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR = '01'
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L2919-L2931

#### OBJ-114 · El aumento solo se aplica si cambia el valor del canon respecto al anterior
El aumento solo se aplica si el cambio recibido es sobre el canon y el nuevo valor es distinto del anterior.
```sql
P_AMPARO = '01' AND P_CONCEPTO = '01' AND P_VALOR <> P_VALOR_ANT
```
**Líneas:** L2932-L2933

#### OBJ-115 · La cláusula penal nueva equivale a dos cánones, tomando el canon sin IVA si la cláusula lo tiene
El nuevo valor de la cláusula penal es 2 veces el canon; si la cláusula penal tiene IVA (PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL = 'S') se multiplica por 2 el canon sin IVA.
```sql
V_TIENE_IVA = 'S'
```
**Líneas:** L2934-L2947

#### OBJ-116 · Un cambio en el valor de la cláusula penal se registra como novedad de aumento y se marca realizado
Registra la novedad de aumento sobre el amparo '13', concepto '32', con el valor anterior de la cláusula penal y el nuevo valor redondeado. Si PRC_NOVEDADES devuelve mensaje, lo copia a P_MENSAJE, y marca P_RLZO_AMNTO_CP en 'S'.
```sql
V_VLOR != V_VLOR_ANT
```
**Líneas:** L2949-L2978

### PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL

rutina · paquete `PKG_OPERACION` · 7 argumentos · estado VALID · nivel 0

**Qué hace:** Calcula el valor asegurado de la cláusula penal a partir del canon de arrendamiento (concepto '01' del amparo '01') de RSGOS_VGNTES_AVLOR para la solicitud y el ramo, multiplicado por el factor 2. Según el destino del inmueble (vivienda o comercial) y el parámetro de IVA, usa el canon con o sin IVA.
**Efecto en la forma:** Devuelve en L_VLOR_ASEGURADO el valor asegurado calculado y en L_MENSAJE un mensaje si el amparo no se tarifica por SAI; no escribe datos.

**Lee:** `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`
**Fuente:** `Packages/PKG_OPERACION.pkb` L16840-L16919

**Reglas implícitas (5):**

#### OBJ-117 · El valor asegurado de la cláusula penal exige que el amparo se tarifique por el sistema propio
Verifica que el amparo se tarifique por SAI (no con tarificación externa); si la consulta falla deja un mensaje de error y continúa.
```sql
APR_TRFCION_EXTRNA = 'N' AND APR_CDGO_AMPRO = L_AMPARO (cualquier excepción asigna L_MENSAJE)
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L16864-L16873

#### OBJ-118 · El canon de referencia para la cláusula penal es la suma del canon de la solicitud, o 0 si falla
Toma como canon de referencia la suma de los valores del concepto '01' del amparo '01' de la solicitud; si falla la consulta usa 0.
```sql
RVL_NMRO_ITEM = L_SOLICITUD AND RVL_CDGO_AMPRO = '01' AND RVL_RAM_CDGO = L_RAMO AND RVL_CNCPTO_VLOR = '01'
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L16875-L16887

#### OBJ-119 · En inmuebles de vivienda, el valor asegurado de la cláusula penal es dos veces el canon
Para destino vivienda, el valor asegurado es el canon multiplicado por 2.
```sql
L_DSTNO_INMBLE = 'V'
```
**Líneas:** L16898-L16900

#### OBJ-120 · En inmuebles comerciales con IVA en el canon, la cláusula penal es dos veces el canon sin IVA
Para destino comercial con IVA incluido en el canon, el valor asegurado es el canon sin IVA (calculado con PRC_CALC_VLR_NETO_SIN_IVA) por 2, redondeado a 0 decimales.
```sql
L_DSTNO_INMBLE = 'C' AND L_PARAMETRO_IVA = 'S'
```
**Líneas:** L16902-L16911

#### OBJ-121 · Con destino comercial sin IVA incluido el valor asegurado es el canon por 2
Para destino comercial sin IVA incluido, el valor asegurado es el canon multiplicado por 2.
```sql
L_DSTNO_INMBLE = 'C' AND L_PARAMETRO_IVA <> 'S'
```
**Líneas:** L16912-L16915

### PKG_OPERACION.PRC_DEV_PRIMAS

rutina · paquete `PKG_OPERACION` · 15 argumentos · estado VALID · nivel 0

**Qué hace:** Registra la devolución de primas de un amparo de una solicitud: calcula prima neta, IVA y prima total de la devolución, los resta del certificado vigente en CRTFCDOS, inserta la novedad de devolución y deja auditoría del cambio.
**Efecto en la forma:** Disminuye los valores de prima del certificado y registra la novedad de devolución, o termina con un mensaje de error (y ROLLBACK si falla la búsqueda del IVA) sin completar la devolución.

**Escribe:** `INSERT NVDDES`, `INSERT RSGOS_VGNTES_NVDDES`, `UPDATE CRTFCDOS`
**Lee:** `PRMTROS`, `RSGOS_VGNTES_AMPRO`, `TRFA_AMPROS_PRDCTO`
**Lanza error:** -20501: 
**Transacción:** ROLLBACK
**Llama a:** `BUSCAR_CERTIFICADO`, `INSERTAR_AUDITORIA`
**Fuente:** `Packages/PKG_OPERACION.pkb` L1738-L1958

**Reglas implícitas (8):**

#### OBJ-122 · Impide devolver primas de un amparo con tarificación externa aún vigente en la solicitud
Si el amparo tiene tarificación externa (hogar) y la solicitud todavía lo tiene vigente, no permite devolver primas y devuelve un mensaje. Cualquier otro error lanza -20501.
```sql
TARIFACION = 'S' AND existe RSGOS_VGNTES_AMPRO de la solicitud con APR_TRFCION_EXTRNA = 'S'
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L1769-L1787

#### OBJ-123 · Consulta si la tarifa del amparo incluye IVA para liquidar la devolución de primas
Consulta si la tarifa del amparo incluye IVA para decidir cómo liquidar la devolución; si no existe la tarifa devuelve un mensaje y termina.
```sql
TAP_CDGO_AMPRO = AMPARO AND TAP_RAM_CDGO = RAMO AND TAP_SUC_CDGO = SUCURSAL AND TAP_CIA_CDGO = COMPANIA AND TAP_TPO_PLZA = 'C'
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L1791-L1804

#### OBJ-124 · Obtiene el IVA vigente para la devolución y la cancela si no lo encuentra
Obtiene el porcentaje de IVA vigente (parámetro más reciente por PAR_FCHA_CREACION); si no lo encuentra o falla, devuelve mensaje, hace ROLLBACK y termina.
```sql
PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' con el máximo PAR_FCHA_CREACION
```
**Tablas:** `PRMTROS`
**Líneas:** L1806-L1828

#### OBJ-125 · Calcula prima neta, IVA y total de la devolución según si la tarifa incluye IVA
Calcula prima neta, IVA y prima total de la devolución: si la tarifa no incluye IVA suma el IVA a la devolución; si lo incluye, descompone la devolución en neta e IVA.
```sql
INCLUYE = 'N' (suma IVA) / en otro caso (descompone IVA)
```
**Líneas:** L1830-L1838

#### OBJ-126 · Rechaza la devolución de un amparo sin vigencia si la prima neta supera lo facturado sin IVA
Para amparos con tarificación externa sin amparo vigente, rechaza la devolución si la prima neta supera lo facturado del amparo sin IVA.
```sql
TARIFACION = 'S' AND V_ASEGURADO = 'N' AND PRIMA_NETA > V_FACTURADO
```
**Líneas:** L1841-L1852

#### OBJ-127 · Descuenta del certificado de la póliza la prima neta, el IVA y el total devueltos
Resta la prima neta, la prima total y el IVA de la devolución del certificado de la póliza; si no actualiza ninguna fila devuelve mensaje de error.
```sql
cer_nmro_crtfcdo = CERTIFICADO AND cer_nmro_plza = POLIZA AND cer_clse_plza = CLASE_POLIZA AND cer_ram_cdgo = RAMO
```
**Tablas:** `CRTFCDOS`
**Líneas:** L1854-L1867

#### OBJ-128 · Registra la novedad de devolución de primas y, si falla, la guarda con el certificado
Inserta la novedad de devolución de primas en RSGOS_VGNTES_NVDDES con la prima neta como diferencia; si esa inserción falla, la inserta en NVDDES incluyendo el número de certificado.
```sql
Inserción en RSGOS_VGNTES_NVDDES; WHEN OTHERS => inserción en NVDDES
```
**Tablas:** `NVDDES`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L1869-L1927

#### OBJ-129 · Audita el cambio de la prima neta del certificado por una devolución de primas
Registra auditoría del cambio de VLOR_PRMA_NTA del certificado con el valor devuelto y la razón; si falla devuelve mensaje de error.
```sql
INSERTAR_AUDITORIA('CRTFCDOS', ..., 'VLOR_PRMA_NTA', '0', DEVOLUCION)
```
**Tablas:** `CRTFCDOS`
**Líneas:** L1928-L1957

### PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA

rutina · paquete `PKG_OPERACION` · 13 argumentos · estado VALID · nivel 0

**Qué hace:** Registra la devolución de primas a nivel de póliza para un amparo: calcula prima neta, IVA y total, los resta del certificado en CRTFCDOS, inserta la novedad en NVDDES (con solicitud 1) y registra auditoría.
**Efecto en la forma:** Disminuye las primas del certificado y registra la novedad de devolución, o termina con un mensaje de error sin completar la operación.

**Escribe:** `INSERT NVDDES`, `UPDATE CRTFCDOS`
**Lee:** `PRMTROS`, `TRFA_AMPROS_PRDCTO`
**Transacción:** ROLLBACK
**Llama a:** `BUSCAR_CERTIFICADO`, `INSERTAR_AUDITORIA`
**Fuente:** `Packages/PKG_OPERACION.pkb` L1961-L2113

**Reglas implícitas (6):**

#### OBJ-130 · Consulta si la tarifa del amparo incluye IVA y sigue el proceso si no existe
Consulta si la tarifa del amparo incluye IVA; si no existe deja un mensaje pero continúa el proceso.
```sql
TAP_CDGO_AMPRO = AMPARO AND TAP_RAM_CDGO = RAMO AND TAP_SUC_CDGO = SUCURSAL AND TAP_CIA_CDGO = COMPANIA AND TAP_TPO_PLZA = 'C'
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L1986-L1998

#### OBJ-131 · Obtiene el IVA vigente en la devolución de la póliza y la cancela si falla
Obtiene el porcentaje de IVA vigente; si no lo encuentra o falla, devuelve mensaje, hace ROLLBACK y termina.
```sql
PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' con el máximo PAR_FCHA_CREACION
```
**Tablas:** `PRMTROS`
**Líneas:** L2000-L2022

#### OBJ-132 · Calcula prima neta, IVA y total de la devolución de la póliza según la tarifa
Calcula prima neta, IVA y total: suma el IVA a la devolución si la tarifa no lo incluye; si lo incluye, lo descompone.
```sql
INCLUYE = 'N' / en otro caso
```
**Líneas:** L2024-L2032

#### OBJ-133 · Descuenta del certificado de la póliza las primas devueltas y avisa si no actualiza
Resta prima neta, total e IVA de la devolución del certificado de la póliza; si no actualiza filas devuelve mensaje de error.
```sql
cer_nmro_crtfcdo = CERTIFICADO AND cer_nmro_plza = POLIZA AND cer_clse_plza = CLASE_POLIZA AND cer_ram_cdgo = RAMO
```
**Tablas:** `CRTFCDOS`
**Líneas:** L2034-L2047

#### OBJ-134 · Registra la novedad de devolución de la póliza con solicitud fija 1 y prima neta
Inserta la novedad de devolución en NVDDES con número de solicitud fijo 1 y la prima neta como diferencia; cualquier error devuelve mensaje.
```sql
Inserción en NVDDES con rivn_nmro_item = 1
```
**Tablas:** `NVDDES`
**Líneas:** L2049-L2083

#### OBJ-135 · Audita el cambio de prima neta del certificado en la devolución de la póliza
Registra auditoría del cambio de VLOR_PRMA_NTA del certificado con el valor devuelto; si falla devuelve mensaje de error.
```sql
INSERTAR_AUDITORIA('CRTFCDOS', ..., 'VLOR_PRMA_NTA', '0', DEVOLUCION)
```
**Tablas:** `CRTFCDOS`
**Líneas:** L2084-L2112

### PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL

rutina · paquete `PKG_OPERACION` · 3 argumentos · estado VALID · nivel 0

**Qué hace:** Guarda en PARMTROS_AMPRO_SLCTUD el parámetro de IVA de la cláusula penal para una solicitud y un amparo, con el usuario conectado y la fecha del sistema.
**Efecto en la forma:** Rechaza la operación con el error -20502 si no puede insertar el parámetro.

**Escribe:** `INSERT PARMTROS_AMPRO_SLCTUD`
**Lanza error:** -20502: Error al Insertar Par�metro Iva - Cl�usula Penal
**Fuente:** `Packages/PKG_OPERACION.pkb` L16934-L16946

**Reglas implícitas (2):**

#### OBJ-136 · Guarda el parámetro de IVA de la cláusula penal con usuario y fecha de creación
Registra el parámetro de IVA de la cláusula penal junto con el usuario y la fecha de creación.
```sql
INSERT INTO PARMTROS_AMPRO_SLCTUD (PAS_NMRO_ITEM, PAS_CDGO_AMPRO, PAS_PRMTRO_IVA_CP, PAS_USRIO, PAS_FCHA_CREACION)
```
**Tablas:** `PARMTROS_AMPRO_SLCTUD`
**Líneas:** L16940-L16941

#### OBJ-137 · Convierte cualquier falla al guardar el IVA de la cláusula penal en un error genérico
Cualquier error en la inserción se convierte en el error -20502 con mensaje genérico.
```sql
WHEN OTHERS
```
**Tablas:** `PARMTROS_AMPRO_SLCTUD`
**Líneas:** L16942-L16944

### PKG_OPERACION.PRC_NOVEDADES

rutina · paquete `PKG_OPERACION` · 23 argumentos · estado VALID · nivel 0

**Qué hace:** Orquesta el registro de una novedad (ingreso, retiro, aumento, reingreso, etc.) de un amparo de una solicitud. Valida arrendatario, tasa, valor, amparo e IVA, liquida primas, y llama a los procedimientos que actualizan amparos, valores, arrendatarios y novedades, y deja auditoría.
**Efecto en la forma:** Devuelve en MENSAJE el motivo y hace ROLLBACK si cualquier validación o subproceso falla; si todo sale bien deja registrada la novedad con sus primas.

**Lee:** `AMPROS_PRDCTO`, `ARRNDTRIOS`, `PRMTROS`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_NVDDES`, `TRFA_AMPROS_PRDCTO`, `VLRES_PRDCTO`
**Transacción:** ROLLBACK
**Llama a:** `INSERTAR_AUDITORIA`, `TASAS`, `TRAER_FECHA_RETIRO`
**Fuente:** `Packages/PKG_OPERACION.pkb` L11641-L12307

**Reglas implícitas (12):**

#### OBJ-138 · Busca el arrendatario principal de la solicitud con su identificación
Busca el arrendatario principal de la solicitud y su tipo y número de identificación; si no lo encuentra deja mensaje de error y termina.
```sql
ARR_NMRO_SLCTUD = SOLICITUD / ARR_SES_NMRO = ARR_NMRO_SLCTUD
```
**Tablas:** `ARRNDTRIOS`
**Líneas:** L11743-L11763

#### OBJ-139 · Obtiene tasa, descuento y cuotas del amparo y cancela si no hay tarifa
Obtiene la tasa, tipo de tasa, descuento y número de cuotas del amparo; si no existe tarifa, deja mensaje, hace ROLLBACK y termina.
```sql
TAP_CDGO_AMPRO = AMPARO AND TAP_RAM_CDGO = RAMO AND TAP_SUC_CDGO = SUCURSAL AND TAP_CIA_CDGO = COMPANIA AND TAP_TPO_PLZA = 'C'
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L11768-L11776

#### OBJ-140 · Consulta el concepto de valor y su base y cancela si el concepto no existe
Consulta el concepto de valor para saber si suma al riesgo y a la póliza y su valor base; si no existe, deja mensaje, hace ROLLBACK y termina.
```sql
VPR_RAM_CDGO = RAMO AND VPR_CDGO = CONCEPTO
```
**Tablas:** `VLRES_PRDCTO`
**Líneas:** L11779-L11787

#### OBJ-141 · Trae deducible, suma al valor asegurado y tarificación externa del amparo
Trae los datos de deducible y si suma al valor asegurado del amparo, y su tarificación externa; si el amparo no existe, deja mensaje, hace ROLLBACK y termina.
```sql
APR_CDGO_AMPRO = AMPARO
```
**Tablas:** `AMPROS_PRDCTO`
**Líneas:** L11792-L11812

#### OBJ-142 · Consulta el tipo de tasa del amparo en el riesgo vigente de la solicitud
Consulta el tipo de tasa del amparo en el riesgo vigente de la solicitud (TIPO_RIESGO); si no hay fila no hace nada.
```sql
RVA_CDGO_AMPRO = AMPARO AND RVA_RAM_CDGO = RAMO AND RVA_NMRO_ITEM = SOLICITUD AND RVA_NMRO_PLZA = POLIZA AND RVA_CLSE_PLZA = CLASE_POLIZA
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L11814-L11820

#### OBJ-143 · Obtiene el IVA vigente más reciente para las novedades y cancela si no lo halla
Obtiene el porcentaje de IVA vigente (parámetro más reciente); si no lo encuentra o falla, deja mensaje, hace ROLLBACK y termina.
```sql
PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' con el máximo PAR_FCHA_CREACION
```
**Tablas:** `PRMTROS`
**Líneas:** L11823-L11845

#### OBJ-144 · En novedades web no se aceptan aumentos ni retiros del periodo con ingreso, salvo cláusula penal
En novedades web de la primera ejecución no permite registrar un aumento o retiro en el mismo periodo en que ya hay un ingreso; la excepción es el aumento de cláusula penal (amparo '13', concepto '32').
```sql
ENTRO = 0 AND P_NOVEDAD_WEB = 'S' AND existe RIVN_TPO_NVDAD = '01' en el periodo AND NOVEDAD IN ('04','02') AND NOT (NOVEDAD = '04' AND AMPARO = '13' AND CONCEPTO = '32')
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L11848-L11893

#### OBJ-145 · Liquida con rutina distinta los retiros de riesgos que no son de tipo M ni U
Liquida las primas con PRC_LIQUIDACION_T para retiros de riesgos que no son de tipo 'M' ni 'U'; en los demás casos usa PRC_LIQUIDACION y, si esta devuelve mensaje, hace ROLLBACK y termina.
```sql
NOVEDAD = '02' AND TIPO_RIESGO NOT IN ('M','U')
```
**Líneas:** L11903-L11972

#### OBJ-146 · Cancela la novedad al primer mensaje de error, ignorando los de restringido en algunos pasos
Si el cálculo de retroactividad, el ingreso, la actualización de valores, de amparos, o la inserción de la novedad devuelve mensaje de error, copia el mensaje, hace ROLLBACK y termina. En arrendatarios, amparos, actualización de amparos, inserción de novedad y valores de primas se ignoran los mensajes que contienen 'restringido'.
```sql
MENSAJE2 IS NOT NULL (y, en algunos pasos, MENSAJE2 NOT LIKE '%restringido%')
```
**Líneas:** L11987-L12252

#### OBJ-147 · No actualiza valores asegurados ni de primas en un aumento de cláusula penal
No actualiza valores asegurados y de primas cuando es un aumento del amparo '13' (cláusula penal).
```sql
NOVEDAD = '04' AND AMPARO = '13'
```
**Líneas:** L12205-L12253

#### OBJ-148 · Audita el cambio de la diferencia de valor de la novedad en la primera ejecución
Registra auditoría del cambio de RIVN_VLOR_DFRNCIA de la novedad con el valor anterior y el nuevo, solo en la primera ejecución.
```sql
ENTRO = 0
```
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Líneas:** L12264-L12286

#### OBJ-149 · Exige valor base en los conceptos de ingresos y reingresos
Verifica que los conceptos tengan valor base en ingresos y reingresos; si hay mensaje, hace ROLLBACK y termina.
```sql
NOVEDAD IN ('01','05') AND MENSAJEVB IS NOT NULL
```
**Líneas:** L12288-L12305

### PKG_OPERACION.PRC_VALIDA_MANUAL

rutina · paquete `PKG_OPERACION` · 26 argumentos · estado VALID · nivel 0

**Qué hace:** Valida una novedad manual o web (ingreso '01', retiro '02', aumento '04', reingreso '05', cesión '06', cambio de inmueble '07') sobre un amparo de una solicitud. Devuelve en RESULTADO un código de rechazo (o un mensaje) cuando alguna regla no se cumple. Si la póliza no tiene certificado del periodo, lo crea en CRTFCDOS a partir de PLZAS.
**Efecto en la forma:** Rechaza la novedad devolviendo un código en RESULTADO o un mensaje, o lanza los errores -20501, -20505, -20506, -20507, -20508 o -20515; además puede insertar un certificado nuevo en CRTFCDOS.

**Escribe:** `INSERT CRTFCDOS`, `INSERT RSGOS_CON_SNSTROS`
**Lee:** `ARRNDTRIOS`, `ASGRDOS_AMPROS`, `AVSOS_SNSTROS`, `CNSCTVOS_EXTRCTOS`, `CRTFCDOS`, `FCHAS_PGO`, `PLZAS`, `PRMTROS`, `RASEGURADOS`, `ROLES_USRIOS`, `RSGOS_RCBOS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES_NVDDES`, `RSLTDOS_ARRNDTRIOS`, `RSLTDO_ESTDIO`, `SLCTDES_ESTDIOS`, `TRFA_AMPROS_PRDCTO`
**Lanza error:** -20501: Error al insertar el certificado de la p�liza ; -20501: ERROR BUSCANDO EL CERTIFICADO; -20505: ERROR CONSULTANDO EL RESULTADO DE LA SOLICITUD ; -20507: ; -20508: ; -20506: Error en fecha de resultado solicitud; -20515: ERROR EN LA CONSULTA DE LA IDENTIFICACION DE LA POLIZA; -20501: ; -20505: No ha sido reportado el ingreso de la solicitud
**Llama a:** `BUSCAR_CERTIFICADO`, `BUSCAR_PERIODO`, `FECHA_INGRESO_SEG`, `FU_RESTA_MES30`, `NOVEDAD_JURIDICO`, `NOVEDAD_JURIDICO_AMPARO`, `PKG_NOVEDADES_WEB_JAVA.FUN_FECHA_NOV_DATE`
**Fuente:** `Packages/PKG_OPERACION.pkb` L2799-L5106

**Reglas implícitas (31):**

#### OBJ-150 · Rechaza la novedad con fecha anterior a la vigencia de la póliza, salvo retiros tipo I
Rechaza con resultado 60 una novedad cuya fecha es anterior a la vigencia de la póliza (a la fecha inicial si es póliza SIMON). No aplica a retiros de pólizas de tipo 'I'. Si la póliza no existe devuelve mensaje.
```sql
(TIPO_NOVEDAD != '02' OR POL_TPOPLZA != 'I') AND FECHA_NOVEDAD < POL_FCHA_DSDE_ACTUAL (o POL_FCHA_DSDE_INCIAL si NVL(POL_POLIZA_SIMON,0) <> 0)
```
**Tablas:** `PLZAS`
**Líneas:** L2929-L2958

#### OBJ-151 · Crea un certificado nuevo del periodo si la póliza no tiene uno abierto
Si la póliza no tiene certificado abierto, toma la numeración de extractos y crea un certificado nuevo en CRTFCDOS copiando datos de PLZAS. Lo crea para el mes actual si el cierre del mes está en estado 'V', y si no para el mes siguiente. No lo crea si ya hay un certificado de ese periodo.
```sql
CERTIFICADO IS NULL OR CERTIFICADO = 0, y no existe CRTFCDOS con CER_FCHA_DSDE_ACTUAL = primer día del periodo
```
**Tablas:** `CNSCTVOS_EXTRCTOS`, `CRTFCDOS`, `FCHAS_PGO`, `PLZAS`
**Líneas:** L2970-L3057

#### OBJ-152 · Obtiene el periodo del certificado o usa el vigente si no lo encuentra
Obtiene el periodo del certificado; si no lo encuentra usa el periodo vigente.
```sql
CER_NMRO_CRTFCDO = CERTIFICADO
```
**Tablas:** `CRTFCDOS`
**Líneas:** L3059-L3068

#### OBJ-153 · Exige los parámetros de días de ingreso y meses de vigencia del resultado
Exige los parámetros de días máximos de ingreso y de meses de vigencia del resultado; si faltan, rechaza con resultado 87 (79 en novedades web).
```sql
par_cdgo = '2' AND par_mdlo = '2' AND par_vlor1 IN (2, 12) y no_data_found
```
**Tablas:** `PRMTROS`
**Líneas:** L3070-L3112

#### OBJ-154 · Rechaza el ingreso web si la solicitud y el amparo ya tienen un retiro
En ingresos web rechaza con resultado 41 si la solicitud y el amparo ya tienen un retiro. Si la verificación falla, también rechaza.
```sql
TIPO_NOVEDAD = '01' AND P_NOVEDAD_WEB = 'S' AND FUN_TIENE_RETIRO(NMRO_SLCTUD, '02', AMPARO) = 'S'
```
**Líneas:** L3117-L3131

#### OBJ-155 · Rechaza el ingreso cuyo valor del concepto 01 no es válido para el amparo
Rechaza el ingreso con resultado 29 si el valor del concepto '01' no es válido para el amparo, ramo, sucursal y compañía.
```sql
TIPO_NOVEDAD = '01' AND CONCEPTO = '01' AND FUN_VALIDA_VALOR(...) = 'N'
```
**Líneas:** L3149-L3154

#### OBJ-156 · Rechaza el ingreso de solicitudes con novedad jurídica en novedades no web
Rechaza el ingreso de solicitudes con novedad jurídica: resultado 108 si es concepto 32 y 6 en los demás casos (solo en novedades no web).
```sql
NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO) = 1 AND P_NOVEDAD_WEB = 'N'
```
**Líneas:** L3156-L3173

#### OBJ-157 · Exige anexo, asistencia, destino, periodo y plazo en ingresos de amparos adicionales de hogar
Para ingresos de amparos adicionales con tarificación externa (hogar), exige anexo de hogar (70), servicio de asistencia (71), destino vivienda o comercial con inmueble tipo 'L'/'O' (69), que la novedad sea del periodo del certificado (73), que exista la solicitud (75), y que haya pasado el plazo en meses desde el ingreso del básico (72, 76, 77 o 88).
```sql
TIPO_NOVEDAD = '01' AND TIPO_AMPARO = 'A' AND FUN_TRFCION_EXTERNA(AMPARO, RAMO) = 'S'
```
**Tablas:** `ARRNDTRIOS`, `SLCTDES_ESTDIOS`
**Líneas:** L3175-L3283

#### OBJ-158 · Exige un resultado de estudio aprobado en la solicitud para aceptar la novedad
Exige que la solicitud tenga un resultado de estudio aprobado (resultados '01','70','71' del último resultado del arrendatario); si no existe resultado rechaza con resultado 8. Si no está aprobado intenta la validación de anulados.
```sql
max(rea_fcha_rsltdo) con rea_tpo_rsltdo = 'D' AND ret_cdgo_rsltdo IN ('01','70','71')
```
**Tablas:** `RSLTDOS_ARRNDTRIOS`, `RSLTDO_ESTDIO`
**Líneas:** L3285-L3337

#### OBJ-159 · Rechaza el ingreso del amparo básico si venció el plazo de ingreso desde el resultado
Para el amparo básico, rechaza el ingreso del concepto '01' si pasaron más días que el parámetro de ingreso desde la fecha de resultado (resultado 68, salvo que la excepción 68 esté permitida).
```sql
TIPO_AMPARO = 'B' AND CONCEPTO = '01' AND TRUNC(FECHA_RES + INGRESO) < TRUNC(SYSDATE) AND no excepción '68'
```
**Tablas:** `PRMTROS`, `RSLTDO_ESTDIO`
**Líneas:** L3339-L3371

#### OBJ-160 · Rechaza la novedad anterior a la fecha del resultado o con resultado demasiado antiguo
Rechaza con resultado 92 una novedad con fecha anterior a la fecha del resultado (en web se compara el mes), y con 93 si el resultado tiene más antigüedad en meses que el parámetro.
```sql
FECHA_NOVEDAD < FECHA_RES (o mes anterior en web) / ADD_MONTHS(SYSDATE, MAX_RESULTADO * -1) > FECHA_RES
```
**Tablas:** `PRMTROS`, `RSLTDO_ESTDIO`
**Líneas:** L3375-L3393

#### OBJ-161 · El concepto 02 exige canon previo y los demás conceptos rechazan un amparo ya ingresado
Para el concepto '02' exige que ya exista el canon (concepto '01') del amparo en la solicitud (resultado 27). Para los demás conceptos, salvo '31', rechaza con 21 si el amparo ya fue ingresado.
```sql
CONCEPTO = '02' / CONCEPTO != '31' con existencia en RSGOS_VGNTES_NVDDES o RSGOS_VGNTES_AMPRO
```
**Tablas:** `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L3395-L3450

#### OBJ-162 · El canon y la cuota no pueden superar los máximos parametrizados ni el total asegurado
Valida el valor del canon y de la cuota contra los porcentajes y valores máximos parametrizados y contra el total asegurado; rechaza con 19 (canon o total asegurado) o 94 (cuota). Considera el IVA comercial cuando aplica y respeta las excepciones '19'.
```sql
CONCEPTO = '01' o '02' AND VALOR != 0 AND flag_omitir_excepcion = 0, comparando con varia_canon, varia_cuota, iva_comercial, valor_max_cambios y TTAL_ASGRADO
```
**Tablas:** `ARRNDTRIOS`, `PRMTROS`, `SLCTDES_ESTDIOS`
**Líneas:** L3451-L3772

#### OBJ-163 · Una novedad se rechaza si excede los días máximos de ingreso desde el último resultado
Rechaza con resultado 7 si pasó más tiempo que los días máximos de ingreso desde el último resultado de la solicitud; si no hay resultado lanza el error -20506.
```sql
(primer_dia - fechnvdad) > dias_maximo (no web) / ((ULTIMO_DIA - 1) - FECHA_NOVEDAD) > DIAS_MAXIMO (web)
```
**Tablas:** `PRMTROS`, `SLCTDES_ESTDIOS`
**Líneas:** L3595-L3639

#### OBJ-164 · Un valor menor al mínimo del concepto se rechaza en la validación manual
Rechaza con resultado 11 si el valor es menor al valor mínimo del concepto.
```sql
VALOR < FUN_VALOR_CONCEPTO(RAMO, CONCEPTO)
```
**Líneas:** L3662-L3665

#### OBJ-165 · Una solicitud con novedad jurídica se rechaza según el rol del usuario en ingresos no web
Para solicitudes con novedad jurídica en ingresos no web, si el usuario tiene el rol '111' rechaza con 74 y si no lo tiene con 6. El INSERT en RSGOS_CON_SNSTROS que sigue al RETURN nunca se ejecuta.
```sql
NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO) = 1 AND P_NOVEDAD_WEB = 'N' AND RUS_CDGO_ROL = '111'
```
**Tablas:** `ROLES_USRIOS`, `RSGOS_CON_SNSTROS`
**Líneas:** L3776-L3811

#### OBJ-166 · Un amparo adicional exige amparo básico, amparo requerido y canon vigentes al ingresar
Para ingresos de amparos adicionales, exige que el amparo básico y el amparo requerido estén ya vigentes (17, 26), que exista el canon (17) y que la fecha de ingreso no sea posterior a la novedad (65) o no exista (76, 107). Rechaza con 21 si el amparo ya está ingresado y se pidió validarlo.
```sql
TIPO_NOVEDAD = '01' AND TIPO_AMPARO = 'A' AND (FUN_REQUIERE_BASICO / FUN_REQUIERE_AMPARO / FUN_VALIDA_SEGURO)
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L3813-L3884

#### OBJ-167 · El valor del amparo no puede ser menor al mínimo asegurable para el rango del canon
Rechaza con resultado 10 si el valor es menor al mínimo asegurable del amparo para el rango del canon.
```sql
VALOR < vaa_vlor_mnmo con vaa_cncpto = '01'
```
**Tablas:** `ASGRDOS_AMPROS`
**Líneas:** L3886-L3902

#### OBJ-168 · Los conceptos 03, 05, 14 y 16 se rechazan si su valor no es válido
Valida el valor de los conceptos '03', '05', '14' y '16' con FUN_VALIDA_VALOR: rechaza con 9, 10, 28 y 28, según el concepto.
```sql
CONCEPTO IN ('03','05','14','16') AND VALOR != 0 AND FUN_VALIDA_VALOR(...) = 'N'
```
**Líneas:** L3904-L3944

#### OBJ-169 · En novedades web, canon y cuota se limitan al máximo web y deben sumar el total asegurado
En novedades web, valida el valor del canon o cuota contra el valor máximo web del amparo en TRFA_AMPROS_PRDCTO (rechaza con 19 o 94) y que canon más cuota sea igual al total asegurado (19). Si no existe tarifa rechaza con 28.
```sql
P_NOVEDAD_WEB = 'S' AND flag_omitir_excepcion = 0 AND VALOR > TAP_ASEGURADO_HASTAWEB
```
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Líneas:** L3947-L4001

#### OBJ-170 · Un amparo adicional con tarificación externa debe cumplir las validaciones del hogar
Rechaza con 11 si el valor es menor al valor mínimo del concepto. Para amparos con tarificación externa (hogar) repite las validaciones de anexo de hogar (70), asistencia (71), destino (69), periodo (73), tipo de solicitud (75) y plazo en meses (72, 76, 91, 77).
```sql
FUN_TRFCION_EXTERNA(AMPARO, RAMO) = 'S' en ingreso de amparo adicional
```
**Tablas:** `ARRNDTRIOS`, `SLCTDES_ESTDIOS`
**Líneas:** L4004-L4142

#### OBJ-171 · En ingresos web de amparos adicionales, la fecha debe coincidir con la del amparo básico
En ingresos web de amparos adicionales sin tarificación externa, exige que la fecha de novedad coincida con la del ingreso del amparo básico (o con el periodo actual si pasó un mes); si no, rechaza con 65 o 64.
```sql
P_NOVEDAD_WEB = 'S' AND fecha_nov IS NOT NULL AND fecha_novedad != fecha_basico / fecha_actual
```
**Tablas:** `PLZAS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L4144-L4221

#### OBJ-172 · La cláusula penal exige canon asociado, amparo básico con ingreso y plazo permitido
Para la cláusula penal (concepto 32) sin tarificación externa, que requiere amparo básico, exige el canon asociado (103), que el amparo básico tenga fecha de ingreso (76) y que no pasen más meses que los permitidos para cláusula penal en novedades web (104). Si el concepto no requiere amparo básico, fija resultado 106.
```sql
CONCEPTO = 32 AND FUN_TRFCION_EXTERNA(AMPARO, RAMO) = 'N'
```
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Líneas:** L4252-L4304

#### OBJ-173 · El retiro del amparo básico se rechaza por novedad jurídica, retiro previo o valor distinto
En retiro del amparo básico rechaza con 74 o 6 si hay novedad jurídica, con 12 si ya existe el retiro o el riesgo ya no está vigente, y con 5 en modo automático si el valor no coincide con el vigente.
```sql
TIPO_NOVEDAD = '02' AND TIPO_AMPARO = 'B'
```
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`, `RSGOS_VGNTES_AVLOR`
**Líneas:** L4315-L4389

#### OBJ-174 · El retiro de un amparo adicional se rechaza si ya existe o es previo al pago total
En retiro de amparos adicionales, en novedades web de la cláusula penal ('13') rechaza con 105 si la fecha es anterior al fin del mes del pago total (novedad '11'); y rechaza con 12 si ya existe el retiro registrado.
```sql
TIPO_NOVEDAD = '02' AND TIPO_AMPARO != 'B' (AMPARO = '13' AND P_NOVEDAD_WEB = 'S' para el pago total)
```
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L4391-L4444

#### OBJ-175 · Un aumento se rechaza si su valor excede lo permitido o hay novedad jurídica
En aumentos valida el valor: rechaza con 100 si en web se lleva la cuota a 0 teniendo valor, con 29 si el valor del concepto '01' no es válido, con 6 si hay novedad jurídica del amparo, con 5 en modo automático si el valor no coincide, con 14 si supera el aumento permitido (no web) o el máximo asegurado (web), y con 81 si falta el parámetro.
```sql
TIPO_NOVEDAD = '04'
```
**Tablas:** `PRMTROS`, `RASEGURADOS`, `RSGOS_VGNTES_AVLOR`
**Líneas:** L4447-L4748

#### OBJ-176 · Un aumento no web se rechaza si la fecha excede los meses permitidos desde hoy
En aumentos no web rechaza con 20 si la fecha de novedad está a más meses de hoy que el parámetro, y con 82 si falta el parámetro.
```sql
P_NOVEDAD_WEB = 'N' AND meses > par_vlor2 con par_vlor1 = 5
```
**Tablas:** `PRMTROS`
**Líneas:** L4750-L4773

#### OBJ-177 · Un cambio de inmueble se rechaza si pasaron más días del permitido desde el ingreso
En cambio de inmueble ('07') rechaza con 15 si pasaron más días (base 30) desde el ingreso que el parámetro, con 83 si falta el parámetro, y lanza -20505 si no encuentra el ingreso de la solicitud.
```sql
TIPO_NOVEDAD = '07' AND dias > par_vlor2 con par_vlor1 = 6
```
**Tablas:** `PRMTROS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`, `RSGOS_VGNTES_NVDDES`
**Líneas:** L4846-L4908

#### OBJ-178 · Una cesión exige riesgo retirado, sin novedad jurídica y dentro del plazo en meses
En cesión ('06') rechaza con 74 si hay novedad jurídica, con 13 si el riesgo no está retirado, con 84 si pasaron más meses que el parámetro y con 85 si falta el parámetro.
```sql
TIPO_NOVEDAD = '06'
```
**Tablas:** `PRMTROS`, `RSGOS_RCBOS`
**Líneas:** L4910-L4952

#### OBJ-179 · Un reingreso se rechaza si el amparo está vigente, sin retiro previo o fuera de plazo
En reingreso ('05') rechaza con 13 si el amparo ya está vigente, o si no tiene retiro previo, con 86 si falta el parámetro, y con 18 si pasaron más días desde el retiro que el parámetro. Con novedad jurídica, el usuario con rol '111' recibe 74. El bloque de siniestros en AVSOS_SNSTROS y el INSERT en RSGOS_CON_SNSTROS están después de un RETURN y no se ejecutan.
```sql
TIPO_NOVEDAD = '05'
```
**Tablas:** `AVSOS_SNSTROS`, `PRMTROS`, `ROLES_USRIOS`, `RSGOS_CON_SNSTROS`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_AVLOR`
**Líneas:** L4954-L5055

#### OBJ-180 · El reingreso de un amparo adicional con tarificación externa exige anexo y destino de hogar
En reingreso de amparos adicionales con tarificación externa exige anexo de hogar (70) y destino vivienda, o comercial con inmueble tipo 'L'/'O' (69).
```sql
TIPO_NOVEDAD = '05' AND TIPO_AMPARO = 'A' AND FUN_TRFCION_EXTERNA(AMPARO, RAMO) = 'S'
```
**Tablas:** `ARRNDTRIOS`, `SLCTDES_ESTDIOS`
**Líneas:** L5065-L5103

### PKG_SINIESTROS.FUN_FCHA_PAGO

rutina · paquete `PKG_SINIESTROS` · 4 argumentos · estado VALID · nivel 0

**Qué hace:** Función que, dados una póliza, clase y ramo, devuelve la próxima fecha de pago vigente según la forma de giro de la póliza y entrega el periodo (MMYYYY) de esa fecha. Consulta FORMAS_GIRO y FCHAS_PGO, y si la póliza tiene cierre en esa fecha en POLIZAS_CIERRES, toma la siguiente fecha vigente.
**Efecto en la forma:** Devuelve la fecha de pago y el periodo, o rechaza la operación con los errores -20910, -20811, -20808 o -20807.

**Lee:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Lanza error:** -20910: Error en la consulta de la forma de giro de la poliza..; -20811: Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de p; -20808: Error en la consulta de la fecha de pago..; -20807: Error en la consulta de la fecha de pago..
**Fuente:** `Packages/PKG_SINIESTROS.pkb` L749-L833

**Reglas implícitas (7):**

#### OBJ-181 · La fecha de pago de siniestros toma la forma de giro de la póliza y falla si no existe
La forma de giro se toma de la póliza; si no se puede consultar, se rechaza con el error -20910.
```sql
FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO) falla con cualquier excepción
```
**Líneas:** L762-L770

#### OBJ-182 · La fecha de pago usa el tipo de siniestro 'N' salvo que la forma de giro cubra ambos
Si la forma de giro es de tipo 'A' (ambos) se usa ese tipo para buscar la fecha; en cualquier otro caso se usa el tipo de siniestro 'N'.
```sql
FUN_TPO_SNSTRO(V_FORMA_GIRO) = 'A'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L772-L779

#### OBJ-183 · Una forma de giro sin fechas de pago parametrizadas se rechaza al calcular la fecha
Si la forma de giro no está parametrizada en ninguna fecha de pago, se rechaza con el error -20811.
```sql
PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N'
```
**Líneas:** L781-L784

#### OBJ-184 · La fecha de pago es la menor fecha vigente de la forma de giro y tipo de siniestro
La fecha de pago es la menor fecha vigente (FPG_ESTDO = 'V') de FCHAS_PGO asociada a la forma de giro y al tipo de siniestro.
```sql
FGR_FRMA_GIRO = V_FORMA_GIRO AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA AND FGR_TPO_SNSTRO = V_TIPO_SIN AND FPG_ESTDO = 'V'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L786-L793

#### OBJ-185 · Si la póliza tiene cierre en la fecha de pago, se toma la siguiente fecha vigente
Si la póliza ya tiene cierre en la fecha de pago encontrada, se toma la siguiente fecha vigente posterior a esa fecha.
```sql
COUNT en POLIZAS_CIERRES con TRUNC(FECHA_CIERRE) = V_FECHA_PAGO AND NUMERO_POLIZA = P_POLIZA AND ESTADO_CIERRE_POLIZA = 'C' es mayor que 0
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L795-L821

#### OBJ-186 · El periodo de la fecha de pago se expresa como mes y año de la fecha calculada
El periodo de salida se calcula como mes y año (MMYYYY) de la fecha de pago devuelta.
```sql
Siempre que se devuelve una fecha de pago
```
**Líneas:** L814-L824

#### OBJ-187 · Una falla al consultar fechas de pago o cierres se rechaza con error específico
Si falla la consulta de la fecha de pago se rechaza con error: -20808 si falla la búsqueda de la fecha posterior al cierre y -20807 si falla la consulta principal.
```sql
Excepción en la consulta de fechas de pago o en la validación de cierres
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L816-L830

### PKG_SINIESTROS.FUN_FECHA_PAGO

rutina · paquete `PKG_SINIESTROS` · 6 argumentos · estado VALID · nivel 0

**Qué hace:** Función que, dada una solicitud de siniestro con su fecha de mora y los datos de la póliza, devuelve la próxima fecha de pago vigente según la forma de giro de la póliza y el tipo de siniestro, y entrega el periodo (MMYYYY). Si la póliza tiene cierre en la fecha encontrada en POLIZAS_CIERRES, toma la siguiente fecha vigente.
**Efecto en la forma:** Devuelve la fecha de pago y el periodo, o rechaza la operación con los errores -20809, -20808, -20811 o -20807.

**Lee:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Lanza error:** -20809: Error en la consulta de la forma de giro de la poliza..; -20808: Error en la consulta del tipo de siniestro..; -20811: Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo; -20811: Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de p; -20808: Error en la consulta de la fecha de pago..; -20807: Error en la consulta de la fecha de pago..
**Fuente:** `Packages/PKG_SINIESTROS.pkb` L838-L938

**Reglas implícitas (8):**

#### OBJ-188 · La fecha de pago por solicitud toma la forma de giro de la póliza y falla si no existe
La forma de giro se toma de la póliza; si no se puede consultar, se rechaza con el error -20809.
```sql
FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO) falla con cualquier excepción
```
**Líneas:** L854-L862

#### OBJ-189 · El tipo de siniestro se deduce de la solicitud y su fecha de mora si el giro no es ambos
Si la forma de giro es de tipo 'A' (ambos) se usa ese tipo; en otro caso el tipo de siniestro se obtiene de la solicitud y su fecha de mora, y si no se puede consultar se rechaza con el error -20808.
```sql
FUN_TPO_SNSTRO(V_FORMA_GIRO) <> 'A'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L864-L878

#### OBJ-190 · Una forma de giro sin fecha para el tipo de siniestro de la solicitud se rechaza
Si la forma de giro no tiene fecha parametrizada para el tipo de siniestro, se rechaza con el error -20811.
```sql
FUN_TPO_SNSTRO(V_FORMA_GIRO) <> 'A' AND PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO(V_FORMA_GIRO) = 'N'
```
**Líneas:** L879-L882

#### OBJ-191 · Una forma de giro sin fechas parametrizadas se rechaza al calcular la fecha por solicitud
Si la forma de giro no está parametrizada en ninguna fecha de pago, se rechaza con el error -20811.
```sql
PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N'
```
**Líneas:** L885-L888

#### OBJ-192 · La fecha de pago por solicitud es la menor vigente de la forma de giro y tipo de siniestro
La fecha de pago es la menor fecha vigente (FPG_ESTDO = 'V') de FCHAS_PGO asociada a la forma de giro y al tipo de siniestro.
```sql
FGR_FRMA_GIRO = V_FORMA_GIRO AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA AND FGR_TPO_SNSTRO = V_TIPO_SIN AND FPG_ESTDO = 'V'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L890-L898

#### OBJ-193 · Con cierre de póliza en la fecha de pago por solicitud, se pasa a la siguiente vigente
Si la póliza ya tiene cierre en la fecha de pago encontrada, se toma la siguiente fecha vigente posterior a esa fecha.
```sql
COUNT en POLIZAS_CIERRES con TRUNC(FECHA_CIERRE) = V_FECHA_PAGO AND NUMERO_POLIZA = P_POLIZA AND ESTADO_CIERRE_POLIZA = 'C' es mayor que 0
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L900-L926

#### OBJ-194 · El periodo de salida de la fecha de pago por solicitud es mes y año de esa fecha
El periodo de salida se calcula como mes y año (MMYYYY) de la fecha de pago devuelta.
```sql
Siempre que se devuelve una fecha de pago
```
**Líneas:** L919-L929

#### OBJ-195 · Toda falla al consultar fechas de pago y cierres se unifica en un solo error
Cualquier falla en la consulta de fechas de pago se rechaza con el error -20807. Esto incluye el -20808 lanzado dentro del mismo bloque, que queda reemplazado por -20807.
```sql
Excepción dentro del bloque de consulta de fechas de pago y cierres
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L921-L935

### PKG_SINIESTROS.FUN_FECHA_PAGO

rutina · paquete `PKG_SINIESTROS` · 5 argumentos · estado VALID · nivel 0

**Qué hace:** Función que, dado un siniestro y los datos de la póliza, devuelve la próxima fecha de pago vigente según la forma de giro de la póliza y el tipo de siniestro, y entrega el periodo (MMYYYY). Si la póliza tiene cierre en la fecha encontrada en POLIZAS_CIERRES, toma la siguiente fecha vigente.
**Efecto en la forma:** Devuelve la fecha de pago y el periodo, o rechaza la operación con los errores -20809, -20808, -20811 o -20807.

**Lee:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Lanza error:** -20809: Error en la consulta de la forma de giro de la poliza..; -20808: Error en la consulta del tipo de siniestro..; -20811: Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo; -20811: Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de p; -20807: Error en la consulta de la fecha de pago..; -20809: Error en la consulta de la fecha de pago..
**Fuente:** `Packages/PKG_SINIESTROS.pkb` L943-L1044

**Reglas implícitas (8):**

#### OBJ-196 · La fecha de pago por siniestro toma la forma de giro de la póliza y falla si no existe
La forma de giro se toma de la póliza; si no se puede consultar, se rechaza con el error -20809.
```sql
FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO) falla con cualquier excepción
```
**Líneas:** L958-L966

#### OBJ-197 · El tipo de siniestro se deduce del número de siniestro si el giro no es ambos
Si la forma de giro es de tipo 'A' (ambos) se usa ese tipo; en otro caso el tipo de siniestro se obtiene del número de siniestro, y si no se puede consultar se rechaza con el error -20808.
```sql
FUN_TPO_SNSTRO(V_FORMA_GIRO) <> 'A'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L968-L982

#### OBJ-198 · Una forma de giro sin fechas de nuevos y vigentes para el tipo de siniestro se rechaza
Si la forma de giro no tiene fecha parametrizada para nuevos y vigentes según el tipo de siniestro, se rechaza con el error -20811.
```sql
FUN_TPO_SNSTRO(V_FORMA_GIRO) <> 'A' AND PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO(V_FORMA_GIRO) = 'N'
```
**Líneas:** L983-L987

#### OBJ-199 · Una forma de giro sin fechas parametrizadas se rechaza al calcular la fecha por siniestro
Si la forma de giro no está parametrizada en ninguna fecha de pago, se rechaza con el error -20811.
```sql
PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N'
```
**Líneas:** L991-L994

#### OBJ-200 · La fecha de pago por siniestro es la menor vigente de la forma de giro y tipo de siniestro
La fecha de pago es la menor fecha vigente (FPG_ESTDO = 'V') de FCHAS_PGO asociada a la forma de giro y al tipo de siniestro.
```sql
FGR_FRMA_GIRO = V_FORMA_GIRO AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA AND FGR_TPO_SNSTRO = V_TIPO_SIN AND FPG_ESTDO = 'V'
```
**Tablas:** `FORMAS_GIRO`
**Líneas:** L996-L1004

#### OBJ-201 · Con cierre de póliza en la fecha de pago se toma la siguiente fecha vigente
Si la póliza ya tiene cierre en la fecha de pago encontrada, se toma la siguiente fecha vigente posterior a esa fecha.
```sql
COUNT en POLIZAS_CIERRES con TRUNC(FECHA_CIERRE) = V_FECHA_PAGO AND NUMERO_POLIZA = P_POLIZA AND ESTADO_CIERRE_POLIZA = 'C' es mayor que 0
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L1006-L1032

#### OBJ-202 · El periodo de la fecha de pago se entrega como mes y año (MMYYYY)
El periodo de salida se calcula como mes y año (MMYYYY) de la fecha de pago devuelta.
```sql
Siempre que se devuelve una fecha de pago
```
**Líneas:** L1025-L1035

#### OBJ-203 · Cualquier falla al consultar fechas de pago y cierres se rechaza con el error -20809
Cualquier falla en la consulta de fechas de pago se rechaza con el error -20809. Esto incluye el -20807 lanzado dentro del mismo bloque, que queda reemplazado por -20809.
```sql
Excepción dentro del bloque de consulta de fechas de pago y cierres
```
**Tablas:** `FORMAS_GIRO`, `POLIZAS_CIERRES`
**Líneas:** L1027-L1042

### PK_TERCEROS.CLIENTE_RESTRINGIDO

rutina · paquete `PK_TERCEROS` · 8 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que consulta mediante PKG_WS_TERCEROS.PRC_CONSULTABLES_WRAPPER si un tercero (tipo y número de documento) es cliente restringido. Devuelve un estado en P_ESTA, un mensaje de motivo y, cuando hay bloqueo y P_INSERTAR = 'S', registra la consulta en AUDITORIA_RESTRING.
**Efecto en la forma:** Devuelve el estado de restricción ('1', '2' o '5') con su mensaje, o rechaza la operación con los errores -20501, -20502, -20503 o -20507.

**Escribe:** `INSERT AUDITORIA_RESTRING`
**Lanza error:** -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20503: Error insertando la auditor�a de restringidos ; -20507: Error insertando la auditor�a de restringidos ; -20502: Error consultando si el cliente es cliente restringido ; -20501: Error consultando si el cliente es cliente restringido 
**Fuente:** `Packages/PK_TERCEROS.pkb` L818-L919

**Reglas implícitas (9):**

#### OBJ-204 · La consulta de cliente restringido usa sistema origen 9050, movimiento 5 y estado inicial 0
La consulta se hace con valores fijos: sistema origen 9050, tipo de movimiento 5, no bancaseguros ('N'), info3 'S' y el usuario de la sesión. El estado de salida arranca en '0'.
```sql
Siempre al iniciar el procedimiento
```
**Líneas:** L832-L841

#### OBJ-205 · Un error del servicio de restricciones se rechaza con -20502 y otra falla con -20501
Si el servicio de consulta responde con error, se rechaza con el error -20502; cualquier otro fallo se rechaza con -20501.
```sql
NVL(op_inf_respuesta_w.p_sqlerr, 0) <> 0, o cualquier otra excepción en la consulta
```
**Líneas:** L843-L918

#### OBJ-206 · Fuera del módulo RSTDOS un bloqueo deja estado 2 y no frena la operación
Fuera del módulo 'RSTDOS', un resultado de bloqueo deja el estado en '2' (no bloquea la operación) y arma el mensaje con la descripción, el documento y el mensaje al usuario.
```sql
NVL(P_MODULO,'NULL') <> 'RSTDOS' AND op_inf_respuesta_w.codigo IN (1,2)
```
**Líneas:** L851-L862

#### OBJ-207 · En el módulo RSTDOS un bloqueo deja estado 1 con el mensaje al usuario
En el módulo 'RSTDOS' (forma de resultados), un resultado de bloqueo deja el estado en '1' y arma el mensaje con la descripción, el documento y el mensaje al usuario.
```sql
NVL(P_MODULO,'NULL') = 'RSTDOS' AND op_inf_respuesta_w.codigo IN (1,2)
```
**Líneas:** L883-L887

#### OBJ-208 · Un bloqueo con inserción solicitada queda registrado en la auditoría de restringidos
Cuando hay bloqueo y se pidió insertar, registra en AUDITORIA_RESTRING el documento, tipo de documento, código de decisión, la operación (por defecto 'P'), el usuario y la fecha.
```sql
op_inf_respuesta_w.codigo IN (1,2) AND P_INSERTAR = 'S'
```
**Tablas:** `AUDITORIA_RESTRING`
**Líneas:** L863-L901

#### OBJ-209 · Si no se puede registrar la auditoría de restringidos se rechaza con el error -20507
Si la inserción en la auditoría falla o no inserta filas, se rechaza con el error -20507 (el -20503 queda reemplazado por -20507 en el mismo bloque).
```sql
SQL%NOTFOUND tras el INSERT en AUDITORIA_RESTRING, o cualquier excepción en el INSERT
```
**Tablas:** `AUDITORIA_RESTRING`
**Líneas:** L865-L900

#### OBJ-210 · Un resultado con advertencia sin bloqueo deja estado 2 y no registra auditoría
Un resultado de no bloqueo con advertencia deja el estado en '2' con el mensaje informativo, sin registrar auditoría.
```sql
op_inf_respuesta_w.codigo IN (3)
```
**Líneas:** L876-L904

#### OBJ-211 · Un tercero sin restricción deja estado 5 y mensaje vacío
Cualquier otro resultado (sin restricción) deja el estado en '5' y el mensaje vacío.
```sql
op_inf_respuesta_w.codigo NOT IN (1,2,3)
```
**Líneas:** L879-L908

#### OBJ-212 · Si la consulta de restricción termina bien, el tipo de restricción queda en 0
El tipo de restricción de salida se fija siempre en 0 cuando la consulta termina sin error.
```sql
Consulta finalizada sin excepción
```
**Líneas:** L912-L912

### PK_TERCEROS.F_NOMBRES

rutina · paquete `PK_TERCEROS` · 2 argumentos · estado VALID · nivel 0

**Qué hace:** Función que devuelve el nombre de un tercero a partir de su número y tipo de documento, usando Pkg_Api.Prc_Retorna_Nombres. Para terceros jurídicos devuelve el nombre (razón social); para los demás devuelve primer apellido, segundo apellido, primer nombre y segundo nombre separados por espacio. También deja el detalle de nombres en la variable de paquete Gt_Nombres.
**Efecto en la forma:** Devuelve el nombre del tercero, o rechaza la operación con el error -20700 si falla la consulta.

**Lanza error:** -20700: error consultando los nombres del tercero 
**Fuente:** `Packages/PK_TERCEROS.pkb` L391-L415

**Reglas implícitas (4):**

#### OBJ-213 · Con tipo de documento 'ww' el número se toma como secuencia del tercero
Si el tipo de documento es 'ww', el número recibido se usa como secuencia del tercero; en otro caso se busca por número y tipo de documento.
```sql
p_Tipo_Documento = 'ww'
```
**Líneas:** L395-L400

#### OBJ-214 · El nombre de personas naturales se arma con apellidos y nombres; el de jurídicas va tal cual
Los terceros de tipo 'JURIDICOS' devuelven el nombre tal como viene; los demás devuelven apellidos y nombres sin espacios sobrantes, en el orden primer apellido, segundo apellido, primer nombre, segundo nombre.
```sql
V_Nombre.p_tipo_tercero = 'JURIDICOS'
```
**Líneas:** L402-L408

#### OBJ-215 · El resultado de la consulta de nombres del tercero se guarda en memoria del paquete
Guarda el resultado de la consulta de nombres en la variable de paquete Gt_Nombres.
```sql
Siempre que la consulta termina sin error
```
**Líneas:** L409-L409

#### OBJ-216 · Cualquier falla al consultar los nombres del tercero se rechaza con el error -20700
Cualquier falla se rechaza con el error -20700 'error consultando los nombres del tercero'.
```sql
Cualquier excepción
```
**Líneas:** L412-L414

### PK_TERCEROS.PRC_VALIDAR_DIRECCION

rutina · paquete `PK_TERCEROS` · 4 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento que normaliza una dirección escrita por el usuario (mayúsculas, abreviaturas y caracteres especiales), la valida con PKG_VALIDACIONES_TER.PRC_VALIDAR_DIRECCION y la estandariza con PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES. Devuelve la dirección estándar, un mensaje y un código de salida.
**Efecto en la forma:** Devuelve por parámetros de salida la dirección estándar, o un mensaje y código -20500/-20501 si la dirección urbana no cumple la estandarización; no lanza error.

**Fuente:** `Packages/PK_TERCEROS.pkb` L1200-L1335

**Reglas implícitas (5):**

#### OBJ-217 · La dirección se pasa a mayúsculas y se abrevian sus expresiones antes de validarla
La dirección se pasa a mayúsculas y se reemplazan expresiones por abreviaturas (por ejemplo APARTAMENTO por AP, CARRERA por CR, OFICINA por OF, LOCAL por LC); las expresiones de número ('NO', 'NUM', 'NUMERO', 'NRO') se reemplazan por un espacio.
```sql
Siempre, antes de validar la dirección
```
**Líneas:** L1213-L1291

#### OBJ-218 · En la dirección, todo carácter que no sea letra mayúscula o dígito pasa a espacio
Los caracteres que no son letras mayúsculas ni dígitos se reemplazan por espacios.
```sql
ASCII del carácter < 48, entre 58 y 64, o > 90
```
**Líneas:** L1293-L1306

#### OBJ-219 · La dirección normalizada se valida con el paquete de validaciones de terceros
La dirección transformada se valida con PKG_VALIDACIONES_TER.PRC_VALIDAR_DIRECCION, que entrega la dirección estándar, el código y el mensaje de salida.
```sql
Siempre, después de la normalización
```
**Líneas:** L1313-L1313

#### OBJ-220 · Una dirección urbana con vía CR, CL, TV o DG que no cumple estándar se rechaza con -20500
Si la dirección estandarizada empieza por CR, CL, TV o DG y no es urbana, se anula la dirección estándar y se devuelve el mensaje 'Dirección Urbana No Cumple Estandarización' con el código -20500; si es urbana, se devuelve como dirección estándar y se limpia el mensaje.
```sql
Direccion_Estandarizada LIKE 'CR %' OR 'CL %' OR 'TV %' OR 'DG %'; Es_Urbana = 0 para el rechazo
```
**Líneas:** L1315-L1329

#### OBJ-221 · Una dirección que empieza por vía sin tipo completo se rechaza con el error -20501
Si la dirección estandarizada empieza por 'C ' (vía sin tipo completo), se anula la dirección estándar y se devuelve el mensaje 'Dirección Urbana No Cumple Estandarización' con el código -20501.
```sql
Direccion_Estandarizada LIKE 'C %'
```
**Líneas:** L1330-L1334

### PR_CORREGIR_LIQUIDACION

rutina · rutina suelta · 10 argumentos · estado VALID · nivel 0

**Qué hace:** Corrige el valor del canon (amparo '01', concepto '01') de las liquidaciones de una solicitud cuya fecha hasta (LQT_FCHA_HSTA) es mayor o igual a la fecha desde indicada. Por cada liquidación calcula la diferencia entre el nuevo valor diario (NUEVO_VALOR / 30) y VLQ_VLOR_ORGNAL, registra esa diferencia como un concepto adicional de origen 'A' y suma la diferencia a VLQ_VLOR_ORGNAL en VLRES_LQDCION.
**Efecto en la forma:** Rechaza la operación con el error -20501 si falla la consulta de la fecha de pago o con -20502 si no la encuentra; otros fallos se devuelven en el parámetro MENSAJE.

**Escribe:** `UPDATE VLRES_LQDCION`
**Lee:** `LQDCNES_DTLLE`
**Lanza error:** -20501: Error extrayendo la fecha de pago. ; -20502: No encontro fecha de pago. 
**Llama a:** `FU_RESTA_MES30`, `INSERTA_CONCEPTO_LIQUIDACION`, `PKG_SINIESTROS.FUN_FECHA_PAGO`
**Fuente:** `Procedimientos/PR_CORREGIR_LIQUIDACION.prc` L1-L177

**Reglas implícitas (7):**

#### OBJ-222 · Solo se corrigen liquidaciones de arriendo del amparo 01 y concepto 01 no corregidas antes
Solo se consideran las liquidaciones de la solicitud con fecha hasta mayor o igual a la fecha desde, del amparo '01' y concepto '01', cuyo origen no es 'A' (no corregidas antes).
```sql
LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_HSTA >= FCHA_DSDE AND VLQ_CDGO_AMPRO = '01' AND VLQ_CNCPTO_VLOR = '01' AND VLQ_ORGEN <> 'A'
```
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`
**Líneas:** L35-L72

#### OBJ-223 · El nuevo valor se pasa a valor diario entre 30 y se registra la diferencia con el original
El nuevo valor se convierte a valor diario dividiéndolo entre 30 y la diferencia a registrar es ese valor menos el valor original de la liquidación.
```sql
VALOR_NUEVO = NUEVO_VALOR / 30; VLOR = VALOR_NUEVO - VLQ_VLOR_ORGNAL
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L90-L91

#### OBJ-224 · Sin fecha de pago obtenible la corrección se rechaza con -20501, y con fecha nula con -20502
Si no se puede obtener la fecha de pago con PKG_SINIESTROS.FUN_FECHA_PAGO se rechaza con el error -20501; si la fecha resulta nula se rechaza con el error -20502.
```sql
Error en FUN_FECHA_PAGO (-20501) o FCHA_PGO IS NULL (-20502)
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L100-L110

#### OBJ-225 · Solo una diferencia distinta de cero genera un valor adicional de origen A
Solo si la diferencia es distinta de cero se calculan los días con FU_RESTA_MES30 y se inserta el valor adicional con origen 'A' mediante INSERTA_CONCEPTO_LIQUIDACION.
```sql
VLOR <> 0
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L120-L140

#### OBJ-226 · Si el registro del concepto falla o devuelve mensaje, la corrección termina sin más cambios
Si INSERTA_CONCEPTO_LIQUIDACION devuelve un mensaje, el procedimiento termina sin más cambios; si lanza cualquier excepción, devuelve 'Error cambiando la liquidacion actual.' y termina.
```sql
MENSAJE IS NOT NULL tras INSERTA_CONCEPTO_LIQUIDACION, o WHEN OTHERS
```
**Líneas:** L141-L148

#### OBJ-227 · La diferencia se suma al valor original de la liquidación anterior
Incrementa VLQ_VLOR_ORGNAL con la diferencia en la liquidación anterior y avisa con un mensaje si no se actualizó ninguna fila.
```sql
Inserción del valor adicional sin mensaje de error; SQL%NOTFOUND tras el UPDATE
```
**Tablas:** `VLRES_LQDCION`
**Líneas:** L149-L164

#### OBJ-228 · El recorrido de liquidaciones se detiene cuando el mensaje queda nulo
Detiene el recorrido de liquidaciones cuando MENSAJE queda nulo después de procesar una.
```sql
MENSAJE IS NULL
```
**Líneas:** L168-L170

### SUSPENSION_PAGOS_RETIRO

rutina · rutina suelta · 6 argumentos · estado VALID · nivel 0

**Qué hace:** Para los siniestros vigentes de una solicitud y un amparo (estados '01','02','05','07','08' con arrendamiento vigente), marca el estado de pago de AVSOS_SNSTROS como '04' cuando el siniestro no es nuevo y registra en SSPNSNES_SNSTROS una suspensión con código '21' y motivo 'RETIRO DEL SEGURO'. Si la suspensión ya existe, actualiza su usuario y fechas.
**Efecto en la forma:** Suspende el pago de los siniestros afectados por el retiro del seguro y devuelve en MENSAJE un texto de error si alguna actualización o inserción falla.

**Escribe:** `INSERT SSPNSNES_SNSTROS`, `UPDATE AVSOS_SNSTROS`, `UPDATE SSPNSNES_SNSTROS`
**Lee:** `AVSOS_SNSTROS`
**Fuente:** `Procedimientos/SUSPENSION_PAGOS_RETIRO.prc` L1-L86

**Reglas implícitas (6):**

#### OBJ-229 · Se seleccionan siniestros vigentes de la solicitud con arrendamiento en estado 01
Selecciona los siniestros de la solicitud, en los estados '01','02','05','07','08', del amparo y ramo dados, con una solicitud de arrendamiento en estado '01'.
```sql
SNA_NMRO_ITEM = SOLICITUD AND SNA_ESTDO_SNSTRO IN ('01','02','05','07','08') AND AMS_CDGO_AMPRO = AMPARO AND AMS_RAM_CDGO = RAMO AND DVA_ESTDO = '01'
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L8-L19

#### OBJ-230 · Un siniestro que no es nuevo pasa a estado de pago 04 al retirar el seguro
Si el siniestro no es nuevo (estado distinto de '01'), cambia su estado de pago a '04'. Un siniestro nuevo conserva su estado de pago.
```sql
SNA_ESTDO_SNSTRO != '01'
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L33-L45

#### OBJ-231 · Si falla el cambio de estado de pago se informa error y el proceso continúa
Si falla la actualización del estado de pago, devuelve 'ERROR ACTUALIZANDO SINIESTRO' en MENSAJE y continúa con el siguiente paso.
```sql
WHEN OTHERS en el UPDATE de AVSOS_SNSTROS
```
**Tablas:** `AVSOS_SNSTROS`
**Líneas:** L41-L44

#### OBJ-232 · Cada siniestro seleccionado queda suspendido por retiro del seguro con código 21
Inserta la suspensión del siniestro con código '21', motivo 'RETIRO DEL SEGURO', fecha actual, usuario recibido y el valor '3' en la última columna.
```sql
Para cada siniestro seleccionado
```
**Tablas:** `SSPNSNES_SNSTROS`
**Líneas:** L47-L62

#### OBJ-233 · Si la suspensión por retiro ya existe, se actualizan su usuario y fechas
Si la suspensión ya existe, actualiza el usuario, la fecha de actualización y la fecha de suspensión de la suspensión '21' del siniestro y amparo.
```sql
WHEN DUP_VAL_ON_INDEX
```
**Tablas:** `SSPNSNES_SNSTROS`
**Líneas:** L64-L77

#### OBJ-234 · Los fallos al registrar la suspensión se informan sin detener el proceso
Informa por MENSAJE los fallos al insertar o actualizar la suspensión, sin detener el proceso.
```sql
SQL%NOTFOUND tras el INSERT, o WHEN OTHERS
```
**Tablas:** `SSPNSNES_SNSTROS`
**Líneas:** L60-L80

### TASAS

rutina · rutina suelta · 0 argumentos · estado VALID · nivel 0

**Qué hace:** Procedimiento de corrección masiva: en los riesgos vigentes del ramo '12', clase '00', amparo '01' con tasa 3.3, cuya fecha desde actual está fuera del rango 01/09/2000 a 30/06/2001, cambia en RSGOS_VGNTES_AMPRO la tasa a 3.5 y recalcula la prima neta y la prima anual.
**Efecto en la forma:** Actualiza las tasas y primas de los amparos seleccionados y confirma cada cambio con COMMIT; los fallos solo se muestran por DBMS_OUTPUT.

**Escribe:** `UPDATE RSGOS_VGNTES_AMPRO`
**Lee:** `RSGOS_VGNTES_AMPRO`
**Transacción:** COMMIT
**Fuente:** `Procedimientos/TASAS.prc` L1-L72

**Reglas implícitas (4):**

#### OBJ-235 · Solo se ajustan amparos 01 del ramo 12, clase de póliza 00 y tasa 3.3
Solo se tratan los amparos '01' del ramo '12', clase de póliza '00' y con tasa 3.3.
```sql
RVA_CDGO_AMPRO = '01' AND RVA_RAM_CDGO = '12' AND RVA_CLSE_PLZA = '00' AND RVA_TSA_AMPRO = 3.3
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L12-L24

#### OBJ-236 · Se omiten riesgos con vigencia desde entre septiembre de 2000 y junio de 2001
Se omiten los riesgos cuya fecha desde actual está entre el 01/09/2000 y el 30/06/2001.
```sql
TRUNC(FECHA) < 01/09/2000 OR TRUNC(FECHA) > 30/06/2001
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L43-L43

#### OBJ-237 · La tasa pasa a 3.5 y se recalculan la prima neta y la prima anual
Fija la tasa en 3.5, calcula la prima neta como (asegurado * 3.5 / 100) / 1.16 y la prima anual como (asegurado * 3.5 / 100) * 12.
```sql
Riesgo seleccionado fuera del rango de fechas
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L45-L56

#### OBJ-238 · Cada riesgo ajustado se confirma y los fallos solo se muestran como mensaje
Confirma con COMMIT cada riesgo actualizado; si no actualiza filas o falla, solo escribe un mensaje con DBMS_OUTPUT.
```sql
SQL%NOTFOUND o WHEN OTHERS
```
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Líneas:** L57-L64

### VERIFICAR_FACTURA_N

rutina · rutina suelta · 6 argumentos · estado VALID · nivel 0

**Qué hace:** Revisa las liquidaciones nuevas (origen 'N') en estado '01' de una solicitud y fecha de mora. Por cada una inserta en DDAS_PLZAS una deuda de la póliza por cesión de póliza e indica en P_TIENE si encontró alguna.
**Efecto en la forma:** Devuelve P_TIENE = 'S' si registró deudas o 'N' si no había liquidaciones; rechaza la operación con el error -20501 si falla la inserción.

**Escribe:** `INSERT DDAS_PLZAS`
**Lee:** `LQDCNES_DTLLE`
**Lanza error:** -20501: 
**Fuente:** `Procedimientos/VERIFICAR_FACTURA_N.prc` L1-L66

**Reglas implícitas (4):**

#### OBJ-239 · Solo se revisan liquidaciones de la solicitud y fecha de mora en estado 01 con origen N
Solo se consideran las liquidaciones de la solicitud y fecha de mora dadas, en estado '01' y con valores de origen 'N'.
```sql
LQT_NMRO_SLCTUD = P_SOLICITUD AND LQT_FCHA_MRA = P_FECHA_MORA AND LQT_ESTDO_LQDCION = '01' AND VLQ_ORGEN = 'N'
```
**Tablas:** `LQDCNES_DTLLE`
**Líneas:** L17-L28

#### OBJ-240 · La marca de existencia de factura pasa de N a S si hay liquidaciones que cumplen
P_TIENE vale 'N' al inicio y pasa a 'S' cuando se procesa al menos una liquidación.
```sql
Existe al menos una liquidación que cumple el filtro
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L39-L51

#### OBJ-241 · Por cada liquidación se registra una deuda de cesión de póliza de tipo C
Inserta en DDAS_PLZAS un registro por liquidación con una serie nueva de SEQ_SERIE, valor igual al valor por los días redondeado a entero, tipo 'C', usuario y fecha actuales, y la observación 'CESION DE POLIZA '.
```sql
Para cada liquidación seleccionada
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L46-L54

#### OBJ-242 · Un error al registrar la deuda de cesión de póliza se rechaza con el error 20501
Cualquier error al insertar se rechaza con el error -20501 y el mensaje original de Oracle.
```sql
WHEN OTHERS en el INSERT en DDAS_PLZAS
```
**Tablas:** `DDAS_PLZAS`
**Líneas:** L55-L57

## Fuera del análisis actual (resumen de una corrida anterior) (1)

### TR_ACTUALIZACION

**Qué hace:** Antes de insertar cada fila en VLRES_LQDCION_IMG, rechaza la inserción cuando OPERACION es 'A' y VLQ_ORGEN es 'E'. El trigger está declarado como DISABLE en el código.
**Efecto en la forma:** Rechaza la inserción con el error -20500 cuando OPERACION = 'A' y VLQ_ORGEN = 'E'.

**Reglas implícitas (1):**

#### OBJ-501 · No se permite una imagen de valor de liquidación con operación A y origen E
No permite insertar en la imagen de valores de liquidación una operación 'A' con origen 'E'.
```sql
:NEW.OPERACION = 'A' AND :NEW.VLQ_ORGEN = 'E'
```
**Líneas:** L16-L18
