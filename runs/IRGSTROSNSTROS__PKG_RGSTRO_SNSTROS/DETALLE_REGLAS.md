# Detalle de las reglas de negocio: IRGSTROSNSTROS

**Paquete objetivo:** `PKG_RGSTRO_SNSTROS`  
**Reglas:** 307 aplican y 110 descartadas  
**Resumen:** [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md)

> Una ficha por regla, con la condición tal como está en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador. Las reglas se listan primero por funcionalidad (o novedad) y las descartadas al final.

## F2 (21)

### RN-270 · Al volver de otra forma, la solicitud recibida se carga y se limpia antes de consultar

`calculo` · `adaptada` · confianza alta · F2

**Descripción:** Retorno desde una forma llamada: si GLOBAL.SOLICITUD trae valor se carga en DVA_NMRO_SLCTUD antes de consultar y se limpia.
**En la API:** La solicitud llega como parámetro de entrada (p_nmro_slctud) y se usa como criterio de consulta; no existe estado GLOBAL.SOLICITUD.
**Por qué se clasificó así:** Retorno desde forma llamada: estado de pantalla que pasa a parámetro.

**Condición en la forma:**
```sql
IF :GLOBAL.SOLICITUD IS NOT NULL THEN :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD); :GLOBAL.SOLICITUD := null; END IF;
```

**Origen en la forma:** PRE-QUERY (DVA) · `fmt:L2073-L2077`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_CARGAR_DEUDA_CONSULTA`, `PRC_CALCULAR_RANGO_COBRO`
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

### RN-071 · Solo se consultan las deudas vigentes en estado 01; las anuladas no aparecen

`precondicion` · `directa` · confianza alta · F2

**Descripción:** Solo se consultan deudas en estado '01'; la deuda anulada ('04' por ANULAR_SINIESTRO) deja de aparecer. El WHERE es propiedad del bloque DVA, no código de trigger.
**Por qué se clasificó así:** Filtro de consulta: solo deudas DVA_ESTDO='01'.

**Condición en la forma:**
```sql
DDAS_VGNTES_ARRNDMNTOS WHERE DVA_ESTDO = '01'
```

**Origen en la forma:** Query WHERE del bloque DVA · `doc:L1068-L1284`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_CARGAR_DEUDA_CONSULTA`
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

### RN-072 · Los avisos de siniestro listados se limitan a estado de pago 00 o 03

`precondicion` · `directa` · confianza alta · F2

**Descripción:** Los avisos del detalle SNA se limitan a estado de pago '00' o '03'; un siniestro anulado (SNA_ESTDO_PGO='02') no se lista. El WHERE es propiedad del bloque SNA.
**Por qué se clasificó así:** Filtro de consulta: solo avisos con SNA_ESTDO_PGO en ('00','03').

**Condición en la forma:**
```sql
AVSOS_SNSTROS WHERE SNA_ESTDO_PGO IN ('00','03') ORDER BY SNA_RAM_CDGO, SNA_NMRO_SNSTRO
```

**Origen en la forma:** Query WHERE del bloque SNA · `doc:L1068-L1284`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_AVISOS_CONSULTA`

### RN-073 · Sin arrendatario para la solicitud se informa que no fue estudiada y se aborta la carga

`estado` · `directa` · confianza alta · F2

**Descripción:** Al recuperar una fila DVA, si IBUSCA_ARRENDATARIO no encuentra arrendatario se informa que la solicitud no ha sido estudiada y se aborta la carga (raise TRUE).
**Por qué se clasificó así:** Solicitud sin arrendatario (no estudiada) rechaza la consulta.

**Condición en la forma:**
```sql
IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD, ..., P_RESUL); IF NOT P_RESUL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Solicitud no ha sido Estudiada 
**Origen en la forma:** POST-QUERY (DVA) · `fmt:L2174-L2214`
**Tablas:** `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PLZAS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIO_PRINCIPAL`

### RN-NEW-01 · Con arrendatario encontrado se cargan su identificación y nombre como arrendatario principal

`integracion` · `directa` · confianza alta · F2

**Descripción:** Con arrendatario encontrado, POST-QUERY de DVA carga PRS_TPO_IDNTFCCION1, PRS_NMRO_IDNTFCCION1 y PRS_NMBRE1 con el arrendatario principal. Código fuente de IBUSCA_ARRENDATARIO no visible.
**Por qué se clasificó así:** Carga del arrendatario principal; IBUSCA_ARRENDATARIO sin código visible.

**Condición en la forma:**
```sql
IF P_RESUL THEN :PRS_TPO_IDNTFCCION1 := P_TPO_IDNTFCCION; :PRS_NMRO_IDNTFCCION1 := P_NMRO_IDNTFCCION; :PRS_NMBRE1 := P_NMBRE;
```

**Origen en la forma:** POST-QUERY (DVA) · `fmt:L2174-L2214`
**Tablas:** `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PLZAS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIO_PRINCIPAL`

### RN-NEW-02 · Tras hallar el arrendatario, la persona titular de la póliza se toma de la póliza resuelta

`integracion` · `directa` · confianza alta · F2

**Descripción:** Tras encontrar el arrendatario se invoca IBUSCA_POLIZA; si resuelve, PRS_* recibe la persona titular de la póliza; si no, PRS_* queda NULL. Los valores P_NMRO_PLZA, P_CLSE_PLZA, P_RAM_CDGO y V_POLIZA_SIMON recibidos no se usan después (la póliza efectiva la fija FU_VALIDA_SOLICITUD). No asigna TIPO_POLIZA, VIGENCIA_FINAL ni SNA_POLIZA_SIMON, que quedan NULL en una consulta.
**Por qué se clasificó así:** Resolución de la persona titular de la póliza con IBUSCA_POLIZA; sin resolver, queda NULL.

**Condición en la forma:**
```sql
IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,...,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON); IF P_RESUL THEN :PRS_* := P_* ELSE :PRS_* := null
```

**Origen en la forma:** POST-QUERY (DVA) · `fmt:L2174-L2214`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_POLIZA_SOLICITUD`

### RN-075-A · El significado del estado del siniestro se toma del dominio de estados de siniestro

`validacion_campo` · `directa` · confianza alta · F2

**Descripción:** El significado de SNA_ESTDO_SNSTRO se resuelve en el dominio ESTADO_SINIESTRO de CG_REF_CODES; si el código no existe, el significado queda NULL.
**Por qué se clasificó así:** Significado de SNA_ESTDO_SNSTRO desde CG_REF_CODES (ESTADO_SINIESTRO).

**Condición en la forma:**
```sql
CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_SNSTRO, :SNA.MEAN_SNA_ESTDO_SNSTRO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_SNSTRO := NULL
```

**Origen en la forma:** POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES · `fmt:L4292-L4372`
**Tablas:** `CG_REF_CODES`
**Se implementa en:** `PRC_CARGAR_SIGNIFICADOS_ESTADO`

### RN-075-B · El significado del estado de pago del siniestro se toma de su dominio de referencia

`validacion_campo` · `directa` · confianza alta · F2

**Descripción:** El significado de SNA_ESTDO_PGO se resuelve en el dominio ESTADO_SINIESPAGO; si el código no existe, el significado queda NULL.
**Por qué se clasificó así:** Significado de SNA_ESTDO_PGO desde CG_REF_CODES (ESTADO_SINIESPAGO).

**Condición en la forma:**
```sql
CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_PGO, :SNA.MEAN_SNA_ESTDO_PGO, 'ESTADO_SINIESPAGO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_PGO := NULL
```

**Origen en la forma:** POST-QUERY (SNA) / CGDV$CHK_CHAR_REF_CODES · `fmt:L4292-L4372`
**Tablas:** `CG_REF_CODES`
**Se implementa en:** `PRC_CARGAR_SIGNIFICADOS_ESTADO`

### RN-075-C · El significado del estado del amparo se toma del dominio de estados de siniestro

`validacion_campo` · `directa` · confianza alta · F2

**Descripción:** El significado de AMS_ESTDO se resuelve en el dominio ESTADO_SINIESTRO; si el código no existe, el significado queda NULL.
**Por qué se clasificó así:** Significado de AMS_ESTDO desde CG_REF_CODES (ESTADO_SINIESTRO).

**Condición en la forma:**
```sql
CGDV$CHK_CHAR_REF_CODES(:AMS.AMS_ESTDO, :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :AMS.MEAN_AMS_ESTDO := NULL
```

**Origen en la forma:** POST-QUERY (AMS) / CGDV$CHK_CHAR_REF_CODES · `fmt:L5670-L5706`
**Tablas:** `CG_REF_CODES`
**Se implementa en:** `PRC_CARGAR_SIGNIFICADOS_ESTADO`

### RN-NEW-03 · La causa del siniestro se consulta por causa y ramo; si no existe solo se avisa

`validacion_campo` · `adaptada` · confianza alta · F2

**Descripción:** POST-QUERY de SNA consulta la causa del siniestro (CAUSAS_SNSTRO por causa y ramo) para DSP_CAS_DSCRPCION; si no existe solo emite un mensaje message() en inglés y no aborta.
**En la API:** Consultar la descripción de la causa por causa y ramo en CAUSAS_SNSTRO; si no existe, la descripción queda NULL y se agrega una advertencia (no aborta).
**Por qué se clasificó así:** Mensaje message() en inglés de pantalla pasa a advertencia.

**Condición en la forma:**
```sql
CGFK$CHK_SNA_SNA_CAS_FK(TRUE); WHEN NO_DATA_FOUND THEN message('Error: This Causa,Ramo does not exist')
```

**Mensaje al usuario:** Error: This Causa,Ramo does not exist
**Origen en la forma:** POST-QUERY (SNA) / CGFK$CHK_SNA_SNA_CAS_FK · `fmt:L4292-L4372`
**Tablas:** `CAUSAS_SNSTRO`
**Se implementa en:** `PRC_VALIDAR_CAUSA`
**Preguntas abiertas:** D-03: RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo.

### RN-NEW-04 · Las fechas de aviso se sincronizan y los avisos siguientes heredan la del primero

`calculo` · `adaptada` · confianza alta · F2

**Descripción:** POST-QUERY de SNA sincroniza fechas de aviso: si DRV_FCHA_AVISO es nulo toma SNA_FCHA_AVSO; si no, sobrescribe SNA_FCHA_AVSO con DRV_FCHA_AVISO (con varios avisos, los posteriores al primero heredan la fecha de aviso del primero).
**En la API:** En la consulta, la fecha de aviso mostrada (DRV_FCHA_AVISO) es la del aviso; si hay varios avisos se devuelve la fecha del primero para los siguientes.
**Por qué se clasificó así:** Campo derivado de pantalla (DRV_*). Hallazgo de comportamiento: sobrescribe SNA_FCHA_AVSO de los avisos posteriores; decisión pendiente de la persona.

**Condición en la forma:**
```sql
IF :DRV_FCHA_AVISO IS NULL THEN :DRV_FCHA_AVISO := :SNA_FCHA_AVSO; ELSE :SNA_FCHA_AVSO := :DRV_FCHA_AVISO; END IF;
```

**Origen en la forma:** POST-QUERY (SNA) · `fmt:L4292-L4372`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_AVISOS_CONSULTA`

### RN-NEW-05 · Los datos de póliza y ramo del aviso de siniestro se copian a la deuda

`calculo` · `adaptada` · confianza alta · F2

**Descripción:** POST-QUERY de SNA copia las llaves de póliza y ramo del aviso a DVA (DVA_CLSE_PLZA se asigna dos veces, código duplicado inocuo).
**En la API:** La consulta devuelve póliza, clase y ramo del aviso en los datos de la deuda.
**Por qué se clasificó así:** Copia entre bloques de pantalla; DVA_CLSE_PLZA se asigna dos veces (inocuo).

**Condición en la forma:**
```sql
:DVA_CLSE_PLZA := :SNA_CLSE_PLZA; :DVA_CLSE_PLZA := :SNA_CLSE_PLZA; :DVA_NMRO_PLZA := :SNA_NMRO_PLZA; :DVA_RAM_CDGO := :SNA_RAM_CDGO;
```

**Origen en la forma:** POST-QUERY (SNA) · `fmt:L4292-L4372`
**Tablas:** `AVSOS_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_CARGAR_AVISOS_CONSULTA`

### RN-NEW-06 · La fecha y el periodo de pago del siniestro se recalculan y se aborta si falla o queda vacía

`integracion` · `directa` · confianza alta · F2

**Descripción:** POST-QUERY de SNA recalcula en cada fila SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO (impacto de rendimiento). Un error de la función se informa y aborta; si la fecha queda nula también se aborta. Ambos mensajes con tipo 'e' y raise TRUE.
**Por qué se clasificó así:** Fecha de pago y período con PKG_SINIESTROS.FUN_FCHA_PAGO; error o fecha nula rechazan. Impacto de rendimiento por fila.

**Condición en la forma:**
```sql
:SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; IF :SNA_FCHA_PGO IS NULL THEN MOSTRAR_MENSAJE(...,'e',true)
```

**Mensaje al usuario:** Error en la  consulta de la fecha de pago. | No encontro fecha de pago.
**Origen en la forma:** POST-QUERY (SNA) · `fmt:L4292-L4372`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_FECHA_PAGO`
**Decisiones del aprobador:** DA-19: decisiones del Gate 2 (revisión del diseño 1)

### RN-NEW-07 · El amparo de un siniestro debe existir en los amparos del producto o se aborta la carga

`validacion_campo` · `directa` · confianza alta · F2

**Descripción:** POST-QUERY de AMS: el código de amparo debe existir en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); si no existe se informa y se aborta la carga de la fila con FORM_TRIGGER_FAILURE.
**Por qué se clasificó así:** El amparo debe existir en AMPROS_PRDCTO; si no, error.

**Condición en la forma:**
```sql
CGFK$CHK_AMS_AMS_APR_FK(TRUE); WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE); RAISE FORM_TRIGGER_FAILURE
```

**Mensaje al usuario:** EL Codigo de Amparo no Existe
**Origen en la forma:** POST-QUERY (AMS) / CGFK$CHK_AMS_AMS_APR_FK · `fmt:L5670-L5706`
**Tablas:** `AMPROS_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_AMPARO_ENTRADA`

### RN-NEW-08 · El tipo de tarifa del amparo se consulta y, si no existe, se asume único con aviso

`calculo` · `adaptada` · confianza alta · F2

**Descripción:** POST-QUERY de AMS obtiene el tipo de tarifa TAP_TPO_TSA del amparo/ramo/sucursal/compañía del parámetro; si no existe informa (tipo 'I', no bloquea) y asigna 'U'.
**En la API:** Obtener TAP_TPO_TSA por amparo, ramo, sucursal y compañía; si no existe, asumir 'U' y agregar advertencia 'La Tarifa No Existe'.
**Por qué se clasificó así:** Sucursal y compañía vienen de parámetros de forma: deben ser parámetro configurable.

**Condición en la forma:**
```sql
SELECT TAP_TPO_TSA FROM trfa_ampros_prdcto WHERE TAP_CDGO_AMPRO=:AMS_CDGO_AMPRO AND TAP_RAM_CDGO=:AMS_RAM_CDGO AND TAP_SUC_CDGO=:parameter.p_codigo_sucursal AND TAP_CIA_CDGO=:parameter.p_codigo_compañia; IF NOTFOUND THEN :AMS.TAP_TPO_TSA := 'U'
```

**Mensaje al usuario:** La Tarifa No Existe
**Origen en la forma:** POST-QUERY (AMS) / PR_TIPO_DE_PRIMA · `fmt:L10569-L10589`
**Tablas:** `TRFA_AMPROS_PRDCTO`
**Se implementa en:** `PRC_CARGAR_TIPO_TARIFA_AMPARO`

### RN-NEW-12 · El nombre del arrendatario se obtiene del módulo de terceros por número y tipo de documento

`integracion` · `directa` · confianza alta · F2

**Descripción:** POST-QUERY de ARR_RET y ARR_VIG resuelve el nombre del arrendatario con PK_TERCEROS.F_NOMBRES(numero, tipo). Código de PK_TERCEROS no visible.
**Por qué se clasificó así:** Nombre del arrendatario con PK_TERCEROS.F_NOMBRES (retirados y vigentes).

**Condición en la forma:**
```sql
:ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION); :ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION);
```

**Origen en la forma:** POST-QUERY (ARR_RET) | POST-QUERY (ARR_VIG) · `fmt:L1896-L1901; fmt:L1967-L1972`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_CONSULTA`

### RN-NEW-13 · Los totales de avisos se recalculan por solicitud y fecha de mora, con aviso si no son exactos

`calculo` · `directa` · confianza alta · F2

**Descripción:** PRE-QUERY de SNA recalcula los sumarios DVA.SUM_SNA_VLOR_AVSDO y SUM_SNA_VLOR_CNSTTDO como suma de AVSOS_SNSTROS por solicitud y fecha de mora; si algún criterio de SNA está lleno advierte que los sumarios no son exactos en consultas restringidas (message, no bloquea).
**Por qué se clasificó así:** Sumarios de avisado y constituido por solicitud y fecha de mora; la advertencia de consultas restringidas es de pantalla y no se replica.

**Condición en la forma:**
```sql
SELECT sum(SNA_VLOR_AVSDO), sum(SNA_VLOR_CNSTTDO) FROM AVSOS_SNSTROS WHERE SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA AND SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
```

**Mensaje al usuario:** Warning: Summary data not accurate on restricted queries
**Origen en la forma:** PRE-QUERY (SNA) / CGSD$GET_SUM_ON_QUERY · `fmt:L4205-L4288`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_AVISOS_CONSULTA`

### RN-074 · Si la solicitud tiene cambios de arrendatarios en operación se informa sin bloquear

`integracion` · `adaptada` · confianza alta · F2, F3

**Descripción:** Si la solicitud tiene filas en RSGOS_SGMNTO se informa que hubo cambios de arrendatarios en el módulo de operación (MANTIS 50163). Mensaje informativo, no bloquea. Se invoca desde POST-QUERY de DVA (F2) y WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD (F3). Si no hay filas (NO_DATA_FOUND) no hace nada.
**En la API:** Si la solicitud tiene filas en RSGOS_SGMNTO, el resultado incluye la advertencia 'La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique'; la operación continúa.
**Por qué se clasificó así:** Mensaje informativo de pantalla que pasa a advertencia en el resultado (F2 y F3).

**Condición en la forma:**
```sql
SELECT 1 INTO l_existe FROM RSGOS_SGMNTO WHERE rsg_slctd = :DVA.DVA_NMRO_SLCTUD AND ROWNUM = 1; IF l_existe = 1 THEN MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique
**Origen en la forma:** PR_CONSULTA_RSGOS_SGMNTO · `fmt:L15268-L15288`
**Tablas:** `RSGOS_SGMNTO`
**Se implementa en:** `PRC_CARGAR_CAMBIOS_ARRENDATARIOS`

### RN-NEW-09 · El valor mensual avisado y constituido es el total dividido entre los periodos

`calculo` · `directa` · confianza alta · F2

**Descripción:** POST-QUERY de VSN: con períodos mayores a cero, el valor mensual avisado y constituido es el valor total dividido por VSN_PRDOS. Guarda además los valores previos en AMS.SVE_VSN_*.
**Por qué se clasificó así:** Valor mensual avisado y constituido = total / VSN_PRDOS cuando períodos > 0.

**Condición en la forma:**
```sql
IF :VSN_PRDOS > 0 THEN :VSN.DRV_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS; END IF; :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO; :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
```

**Origen en la forma:** POST-QUERY (VSN) · `fmt:L6824-L6840`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_CARGAR_CONCEPTOS_CONSULTA`

### RN-NEW-10 · En conceptos de recuperación el valor constituido se muestra sin dividir por periodos

`calculo` · `directa` · confianza alta · F2

**Descripción:** POST-QUERY de VSN: para conceptos de recuperación (VPR_TPO_VLOR = 'R') el valor constituido mostrado es el total sin dividir por períodos.
**Por qué se clasificó así:** Para conceptos 'R' el constituido mostrado es el total sin dividir.

**Condición en la forma:**
```sql
IF :VPR_TPO_VLOR = 'R' THEN :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; END IF;
```

**Origen en la forma:** POST-QUERY (VSN) · `fmt:L6824-L6840`
**Tablas:** `VLRES_SNSTROS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_CARGAR_CONCEPTOS_CONSULTA`

### RN-NEW-11 · Al consultar el valor del siniestro se completa el nombre del asegurado

`integracion` · `directa` · confianza media · F2

**Descripción:** POST-QUERY de VSN invoca BUSCAR_ASEGURADO (documentada en F10) para completar DRV_ASGRDO. PR_DESCRIBE_CONCEPTO está comentada.
**Por qué se clasificó así:** BUSCAR_ASEGURADO completa el asegurado (documentada en F10); confianza media.

**Condición en la forma:**
```sql
BUSCAR_ASEGURADO; --PR_DESCRIBE_CONCEPTO;
```

**Origen en la forma:** POST-QUERY (VSN) · `fmt:L6824-L6840`
**Se implementa en:** `PRC_CARGAR_CONCEPTOS_CONSULTA`

## F3 (18)

### RN-011 · Al salir del campo solicitud, esta debe ser válida o se informa y se aborta

`validacion_campo` · `directa` · confianza alta · F3

**Descripción:** Al salir de DVA_NMRO_SLCTUD la solicitud debe ser válida según FU_VALIDA_SOLICITUD; si no, se informa y se aborta (raise TRUE).
**Por qué se clasificó así:** La solicitud debe ser válida según FU_VALIDA_SOLICITUD.

**Condición en la forma:**
```sql
IF NOT FU_VALIDA_SOLICITUD THEN MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE)
```

**Mensaje al usuario:** La Solicitud Es Invalida 
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`
**Se implementa en:** `PRC_VALIDAR_SOLICITUD`

### RN-012 · Una solicitud con aviso de siniestro para la misma fecha de mora es inválida

`estado` · `directa` · confianza alta · F3

**Descripción:** Si la deuda '01' existente ya tiene un aviso con la misma solicitud y fecha de mora, la solicitud es inválida (P_VALIDA := FALSE). El mensaje es 'E' con FALSE, no levanta excepción por sí mismo; el rechazo lo produce el retorno FALSE de la función.
**Por qué se clasificó así:** Ya existe aviso con la misma solicitud y fecha de mora: solicitud inválida. Mensaje 'E' con FALSE, el rechazo lo da el retorno FALSE.

**Condición en la forma:**
```sql
SELECT SNA_NMRO_SNSTRO INTO SIN FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = FECHA_MORA (fila encontrada) -> P_VALIDA := FALSE
```

**Mensaje al usuario:** Ya existe un Siniestro Vigente para la Solicitud FECHA MORA: <fecha>
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_SOLICITUD`

### RN-013 · Una deuda vigente sin aviso asociado se borra al validar la solicitud

`persistencia` · `directa` · confianza alta · F3

**Descripción:** Si la deuda '01' existente no tiene aviso asociado (NO_DATA_FOUND), FU_VALIDA_SOLICITUD borra la cabecera DDAS_VGNTES_ARRNDMNTOS de esa fecha de mora dentro de una validación. No hay COMMIT inmediato; queda en la transacción de la forma.
**Por qué se clasificó así:** Borra la cabecera DVA huérfana de esa mora dentro de una validación (efecto de escritura en validación); decisión de la persona si se replica.

**Condición en la forma:**
```sql
DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = FECHA_MORA
```

**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ELIMINAR_DEUDA_HUERFANA`

### RN-014 · La solicitud debe haber sido estudiada: sin arrendatario es inválida y se informa

`estado` · `directa` · confianza alta · F3

**Descripción:** La solicitud debe haber sido estudiada: si IBUSCA_ARRENDATARIO no devuelve arrendatario, PRS_*1 queda NULL, P_VALIDA := FALSE y se informa con 'E' y FALSE (no levanta por sí mismo).
**Por qué se clasificó así:** Solicitud debe estar estudiada; sin arrendatario es inválida.

**Condición en la forma:**
```sql
IBUSCA_ARRENDATARIO(...,P_RESUL); IF NOT P_RESUL THEN :PRS_*1 := null; P_VALIDA := FALSE; MOSTRAR_MENSAJE(...,'E',FALSE)
```

**Mensaje al usuario:** La Solicitud no ha sido Estudiada 
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `RSGOS_VGNTES`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PLZAS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIO_PRINCIPAL`

### RN-NEW-14 · Con solicitud válida y arrendatario hallado se resuelve la póliza, clase, ramo y póliza SIMON

`integracion` · `directa` · confianza alta · F3

**Descripción:** Con solicitud válida y arrendatario hallado, se llama IBUSCA_POLIZA para resolver póliza, clase, ramo y póliza SIMON. Si P_VALIDA ya es FALSE no se ejecutan los pasos de arrendatario ni póliza.
**Por qué se clasificó así:** Resolución de póliza, clase, ramo y póliza SIMON con IBUSCA_POLIZA.

**Condición en la forma:**
```sql
IF P_VALIDA THEN IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION1,P_NMRO_IDNTFCCION1,P_NMBRE1,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON)
```

**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_POLIZA_SOLICITUD`

### RN-015 · La póliza debe pertenecer a la sucursal y compañía de la forma y se cargan sus vigencias

`seguridad` · `directa` · confianza alta · F3

**Descripción:** La póliza resuelta debe pertenecer a la sucursal y compañía de los parámetros de la forma. Además de validar, la lectura de PLZAS carga TIPO_POLIZA, VIGENCIA_FINAL (POL_FCHA_HSTA_INCIAL), VIGENCIA_INICIAL (POL_FCHA_DSDE_ACTUAL), SNA_POLIZA_SIMON y la vigencia actual. El nombre del parámetro incluye la Ñ.
**Por qué se clasificó así:** La póliza debe pertenecer a la sucursal y compañía configuradas (hoy parámetros de forma; deben ser parámetro configurable). Carga tipo, vigencias y póliza SIMON.

**Condición en la forma:**
```sql
SELECT POL_NMRO_PLZA, POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON INTO ... FROM PLZAS WHERE POL_NMRO_PLZA = P_NMRO_PLZA AND POL_CDGO_CLSE = P_CLSE_PLZA AND POL_RAM_CDGO = P_RAM_CDGO AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA; WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_DATOS_POLIZA`
**Preguntas abiertas:** D-18: Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figur

### RN-016 · Una póliza individual con vigencia vencida a la fecha de mora no admite siniestros

`estado` · `directa` · confianza alta · F3

**Descripción:** Póliza individual ('I') cuya vigencia actual termina en o antes de la fecha de mora no admite siniestros (raise TRUE). La rama previa ESTADO NOT IN ('V','P') quedó en NULL con el mensaje comentado, por lo que el estado de la póliza no bloquea.
**Por qué se clasificó así:** Póliza individual con vigencia terminada a la fecha de mora no admite siniestro.

**Condición en la forma:**
```sql
IF :TIPO_POLIZA = 'I' THEN IF ESTADO NOT IN ('V','P') THEN null; ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INDIVIDUAL`

### RN-017 · Una póliza individual con primas sin pagar según el paquete de operación se bloquea

`estado` · `directa` · confianza alta · F3

**Descripción:** Póliza individual con póliza SIMON no nula: PKG_OPERACION.FUN_VALIDA_PAGO_PLZA debe devolver distinto de 'N' (primas pagadas); con 'N' se bloquea (raise TRUE). Con SNA_POLIZA_SIMON nula no se valida. Código del paquete no visible.
**Por qué se clasificó así:** Póliza individual con SIMON: primas pagadas (FUN_VALIDA_PAGO_PLZA <> 'N'). Paquete externo sin código visible.

**Condición en la forma:**
```sql
IF :SNA_POLIZA_SIMON IS NOT NULL THEN V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON); IF V_PAGO = 'N' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. 
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INDIVIDUAL`

### RN-NEW-15 · Cualquier falla al consultar el pago de la póliza individual bloquea la operación

`integracion` · `directa` · confianza alta · F3

**Descripción:** Cualquier excepción al consultar el pago de la póliza individual se convierte en error bloqueante (raise TRUE).
**Por qué se clasificó así:** Error al consultar pago de póliza individual se convierte en error bloqueante.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE)
```

**Mensaje al usuario:** Error consultando el saldo de la póliza Individual.
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INDIVIDUAL`

### RN-NEW-18 · Si la solicitud ya tiene documentos de siniestro, se informa que el contrato fue aprobado

`integracion` · `adaptada` · confianza alta · F3

**Descripción:** FU_VALIDA_SOLICITUD retorna P_VALIDA; WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD cuenta DTLLE_DCMNTOS_SNSTRO de la solicitud y, si hay filas, informa que el contrato ya fue revisado y aprobado (tipo 'I', no bloquea).
**En la API:** Si existen filas en DTLLE_DCMNTOS_SNSTRO para la solicitud, el resultado incluye la advertencia 'El contrato ya fue revisado y aprobado'; la operación continúa.
**Por qué se clasificó así:** Mensaje informativo 'I' pasa a advertencia.

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO EXISTE FROM DTLLE_DCMNTOS_SNSTRO WHERE DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD; IF NVL(EXISTE,0) > 0 THEN MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** El contrato ya fue revisado y aprobado.. 
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`
**Tablas:** `DTLLE_DCMNTOS_SNSTRO`
**Se implementa en:** `PRC_CARGAR_CAMBIOS_ARRENDATARIOS`

### RN-018 · Con póliza de desempleo vigente se marca la solicitud como de desempleo y se informa

`calculo` · `directa` · confianza alta · F3

**Descripción:** Póliza de desempleo vigente (GGM 29/01/2018): marca POLIZA_DESEMPLEO = 'SI' y MARCA_POLIZA = 'D' e informa (no bloquea). MARCA_POLIZA se copia a SNA_MARCA_POLIZA en el alta.
**Por qué se clasificó así:** Póliza de desempleo vigente marca MARCA_POLIZA='D' (se copia a SNA_MARCA_POLIZA); el mensaje pasa a advertencia.

**Condición en la forma:**
```sql
IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN :POLIZA_DESEMPLEO := 'SI'; :MARCA_POLIZA := 'D'; MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE · `fmt:L2253-L2376`
**Se implementa en:** `PRC_CARGAR_MARCAS_DESEMPLEO`

### RN-019 · Con período de carencia en la solicitud se marca la carencia y se informa

`calculo` · `adaptada` · confianza alta · F3

**Descripción:** Período de carencia: marca PRDO_CARENCIA = 'SI' e informa (no bloquea).
**En la API:** Si FUN_TIENE_PERI_CARENCIA devuelve 'S', el resultado marca PRDO_CARENCIA='SI' y agrega la advertencia 'LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA'; continúa.
**Por qué se clasificó así:** Marca e información de pantalla.

**Condición en la forma:**
```sql
IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(:DVA_NMRO_SLCTUD) = 'S' THEN :PRDO_CARENCIA := 'SI'; MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA · `fmt:L2253-L2376`
**Se implementa en:** `PRC_CARGAR_MARCAS_DESEMPLEO`

### RN-020-A · El arrendatario de referencia es el principal o, si falta, el de tipo I

`calculo` · `directa` · confianza alta · F3

**Descripción:** Marca 23788 (MABO 21/03/2019): el arrendatario de referencia es el de tipo 'P'; si no existe se usa el de tipo 'I'; si tampoco existe (cualquier excepción) tipo y número quedan NULL. POLDESEMPLEO se reinicia a NULL al inicio.
**Por qué se clasificó así:** Arrendatario de referencia: tipo 'P', si no 'I', si no NULL (Marca 23788).

**Condición en la forma:**
```sql
SELECT arr_tpo_idntfccion, arr_nmro_idntfccion INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION FROM arrndtrios WHERE arr_nmro_slctud = :DVA.DVA_nmro_SLCTUD AND arr_tpo_arrndtrio IN ('P'); WHEN NO_DATA_FOUND -> idem con IN ('I'); WHEN OTHERS -> NULL
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`
**Tablas:** `ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_MARCAS_DESEMPLEO`

### RN-020-B · Con arrendatario hallado se consulta la póliza de desempleo; si falla, queda en N

`integracion` · `adaptada` · confianza alta · F3

**Descripción:** Con arrendatario hallado se consulta PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo con la compañía, la sección y el ramo de desempleo de la configuración (CNF_DESEMPLEO_COMPANIA, CNF_DESEMPLEO_SECCION y CNF_DESEMPLEO_RAMO; la forma los tenía embebidos como 3, 33 y 506) y POLDESEMPLEO := V_ESTDO_VGNTE (V_ESTDO_VGNTE se inicia en 'N'). Ante cualquier excepción, o sin arrendatario, POLDESEMPLEO := 'N'.
**En la API:** Misma regla, con compañía, sección y ramo de desempleo leídos de la configuración del paquete (CNF_DESEMPLEO_COMPANIA, hoy 3; CNF_DESEMPLEO_SECCION, hoy 33; CNF_DESEMPLEO_RAMO, hoy 506).
**Por qué se clasificó así:** DA-14: constantes embebidas pasan a configuración. Valores actuales: 3, 33 y 506.

**Condición en la forma:**
```sql
IF V_TPO_IDNTFCCION IS NOT NULL THEN PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo(CNF_DESEMPLEO_COMPANIA,CNF_DESEMPLEO_SECCION,CNF_DESEMPLEO_RAMO,V_TPO_IDNTFCCION,V_NMRO_IDNTFCCION,:DVA.DVA_nmro_SLCTUD,...,V_ESTDO_VGNTE,V_MNSJE); :DVA.POLDESEMPLEO := V_ESTDO_VGNTE; EXCEPTION WHEN OTHERS THEN :DVA.POLDESEMPLEO := 'N'; ELSE :DVA.POLDESEMPLEO := 'N'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) / PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo · `fmt:L2253-L2376`
**Se implementa en:** `PRC_CARGAR_MARCAS_DESEMPLEO`
**Preguntas abiertas:** D-01: Origen de las constantes C_CNF_*.

### RN-NEW-19 · Un error inesperado al validar la solicitud se informa con su detalle y aborta

`validacion_campo` · `adaptada` · confianza alta · F3

**Descripción:** Cualquier excepción no controlada en WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD se informa con el texto de SQLERRM y se aborta (raise TRUE).
**En la API:** Cualquier excepción no controlada en la validación de la solicitud devuelve error con código de resultado; el detalle (SQLERRM) solo se registra internamente.
**Por qué se clasificó así:** Manejador genérico de pantalla.

**Condición en la forma:**
```sql
exception when others then mostrar_mensaje('Error en dva_nmro_slctud  '||sqlerrm,'e',true)
```

**Mensaje al usuario:** Error en dva_nmro_slctud  <sqlerrm>
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`
**Se implementa en:** `PRC_ORQ_CONSULTAR_CABECERA`

### RN-NEW-16 · Si se halla la póliza, se toman de ella la persona, la clase y el ramo del siniestro

`calculo` · `adaptada` · confianza alta · F3

**Descripción:** Si IBUSCA_POLIZA resolvió, FU_VALIDA_SOLICITUD asigna PRS_* con la persona de la póliza y la póliza, clase y ramo a DVA_* y SNA_*.
**En la API:** Los datos de la persona de la póliza y de póliza, clase y ramo resueltos se devuelven como salida y se usan para el aviso (SNA_*).
**Por qué se clasificó así:** Asignación entre ítems de pantalla pasa a valores calculados por el paquete.

**Condición en la forma:**
```sql
IF P_RESUL THEN :PRS_TPO_IDNTFCCION := P_TPO_IDNTFCCION1; :PRS_NMRO_IDNTFCCION := P_NMRO_IDNTFCCION1; :PRS_NMBRE := P_NMBRE1; :DVA_NMRO_PLZA := P_NMRO_PLZA; :DVA_CLSE_PLZA := P_CLSE_PLZA; :DVA.DVA_RAM_CDGO := P_RAM_CDGO; :SNA_NMRO_PLZA := P_NMRO_PLZA; :SNA_CLSE_PLZA := P_CLSE_PLZA; :SNA_RAM_CDGO := P_RAM_CDGO;
```

**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_POLIZA_SOLICITUD`

### RN-NEW-17 · Sin póliza hallada, se obtiene de la solicitud con clase y ramo de configuración

`calculo` · `adaptada` · confianza alta · F3

**Descripción:** Si IBUSCA_POLIZA no resolvió, la póliza se obtiene de SLCTDES_ESTDIOS por la solicitud, con la clase de póliza y el ramo de la configuración (CNF_CLASE_POLIZA y CNF_RAMO; la forma los tenía embebidos como '00' y '12') y la persona de ARRNDTRIOS (nombre vía PK_TERCEROS.F_NOMBRES); asigna DVA_* y SNA_*. Sin fila: error bloqueante; otro error: error bloqueante con SQLERRM.
**En la API:** Misma regla, con la clase de póliza y el ramo leídos de la configuración del paquete (CNF_CLASE_POLIZA, hoy '00'; CNF_RAMO, hoy '12') y no escritos en el cuerpo.
**Por qué se clasificó así:** DA-14: constantes embebidas pasan a configuración. Valores actuales: clase '00' y ramo '12'.

**Condición en la forma:**
```sql
SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), SES_NMRO_PLZA, CNF_CLASE_POLIZA, CNF_RAMO INTO ... FROM ARRNDTRIOS, SLCTDES_ESTDIOS WHERE ARR_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND ARR_NMRO_SLCTUD = SES_NMRO
```

**Mensaje al usuario:** El arrendatario no existe. | Error obteniendo el arrendatario <sqlerrm>
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `ARRNDTRIOS`, `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CARGAR_POLIZA_SOLICITUD`
**Preguntas abiertas:** D-01: Origen de las constantes C_CNF_*.

### RN-NEW-37 · Al guardar la deuda se inserta con estado inicial 01 y se bloquea el doble reporte

`persistencia` · `directa` · confianza media · F3, F4

**Descripción:** Commit implícito del bloque DVA: INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS con la solicitud, la mora, el estado inicial '01', desfase en 0 y los defaults de PRE-INSERT (usuario del parámetro P_CODIGO_USUARIO, fecha de modificación SYSDATE, reportado a cobranza 'N', demás fechas nulas). El rango de cobro (DVA_FCHA_DSDE, DVA_FCHA_HSTA) y la póliza (DVA_NMRO_PLZA, DVA_CLSE_PLZA, DVA_RAM_CDGO) son ítems de pantalla y NO son columnas de esta tabla: la póliza se guarda en AVSOS_SNSTROS. Si SNSTRO_DOBLE = 'S' y el estado del formulario no es QUERY, PRE-INSERT bloquea (raise TRUE) con 'El siniestro esta siendo doblemente reportado'.
**Por qué se clasificó así:** DA-02: corregida contra la base real. Se quitaron DVA_FCHA_DSDE, DVA_FCHA_HSTA, DVA_NMRO_PLZA, DVA_CLSE_PLZA y DVA_RAM_CDGO (no existen en la tabla) y se agregaron DVA_ESTDO, DVA_DIAS_DSFSE y DVA_VLOR_DSFSE (NOT NULL sin default). La base tiene el trigger AUT_ESTDOS_DVA sobre INSERT/UPDATE de esta tabla.

**Condición en la forma:**
```sql
INSERT INTO DDAS_VGNTES_ARRNDMNTOS (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DVA_USRIO, DVA_FCHA_MDFCCION, DVA_FCHA_ULTMO_PGO, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2) con DVA_ESTDO = '01', DVA_DIAS_DSFSE = 0 y DVA_VLOR_DSFSE = 0 (valores iniciales de los ítems; las columnas son NOT NULL y no tienen default en la base)
```

**Mensaje al usuario:** El siniestro esta siendo doblemente reportado
**Origen en la forma:** Commit implicito del bloque DVA · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_INSERTAR_DEUDA`

## F4 (32)

### RN-028-A · Una póliza provisoria no admite siniestro

`estado` · `directa` · confianza alta · F4

**Descripción:** Si hay póliza SIMON, F_POLIZA_PROVISORIA(3,37,486,...) no debe devolver 'S': la póliza provisoria no admite siniestro (raise TRUE). Constantes 3/37/486 embebidas. F_POLIZA_PROVISORIA llama SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA; ante cualquier excepción informa y aborta.
**Por qué se clasificó así:** Póliza provisoria no admite siniestro. Constantes 3/37/486 deben ser parámetro configurable.

**Condición en la forma:**
```sql
V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON,V_TERMOK,V_ANUPOL); IF V_PROVISORIA = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Póliza esta provisoria no puede ingresar el siniestro. Verifique con Emisión 
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA · `fmt:L2432-L2626; fmt:L15247-L15263`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NO_PROVISORIA`
**Preguntas abiertas:** D-10: Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVED

### RN-028-B · Una póliza anulada no admite siniestro

`estado` · `directa` · confianza alta · F4

**Descripción:** Si hay póliza SIMON, la marca V_ANUPOL devuelta por F_POLIZA_PROVISORIA no debe ser 'S': la póliza anulada no admite siniestro (raise TRUE).
**Por qué se clasificó así:** Póliza anulada no admite siniestro.

**Condición en la forma:**
```sql
IF V_ANUPOL = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Póliza esta Anulada no puede ingresar el siniestro. Verifique con Emisión 
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) / F_POLIZA_PROVISORIA · `fmt:L2432-L2626; fmt:L15247-L15263`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NO_PROVISORIA`
**Preguntas abiertas:** D-10: Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVED

### RN-NEW-29 · Un error al consultar si la póliza es provisoria bloquea el aviso

`integracion` · `directa` · confianza alta · F4

**Descripción:** Error al consultar si la póliza es provisoria se convierte en error bloqueante.
**Por qué se clasificó así:** Error al consultar póliza provisoria es bloqueante.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE)
```

**Mensaje al usuario:** Error consultando si la póliza es Provisoria
**Origen en la forma:** F_POLIZA_PROVISORIA · `fmt:L15247-L15263`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NO_PROVISORIA`

### RN-021 · La fecha de aviso no puede ser futura, pero solo se informa y no bloquea

`validacion_campo` · `adaptada` · confianza alta · F4

**Descripción:** La fecha de aviso no puede ser futura. El mensaje es 'E' con FALSE: informa pero no bloquea.
**En la API:** Si fecha de aviso > SYSDATE se rechaza con 'La Fecha de Aviso no Puede ser Mayor a la Fecha Actual'.
**Por qué se clasificó así:** Hallazgo: la forma usa 'E' con FALSE y no bloquea; decisión pendiente de la persona si se replica (aviso) o se corrige (bloqueo).

**Condición en la forma:**
```sql
IF :DRV_FCHA_AVISO > SYSDATE THEN MOSTRAR_MENSAJE(...,'E',FALSE)
```

**Mensaje al usuario:** La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2412-L2428`
**Se implementa en:** `PRC_VALIDAR_FECHA_AVISO`
**Preguntas abiertas:** D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NE

### RN-NEW-20 · Al validar la fecha de aviso en alta se verifica que no haya siniestro anterior

`integracion` · `adaptada` · confianza alta · F4

**Descripción:** Al validar la fecha de aviso, si el estado del formulario no es QUERY se invoca VERIFICAR_SIN_ANTERIOR con la solicitud y la fecha de mora.
**En la API:** Al registrar (siempre alta, nunca modo consulta) se ejecuta la verificación VERIFICAR_SIN_ANTERIOR con solicitud y fecha de mora.
**Por qué se clasificó así:** Depende de SYSTEM.FORM_STATUS.

**Condición en la forma:**
```sql
IF NOT :System.Form_Status = 'QUERY' THEN VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); END IF;
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2412-L2428`
**Se implementa en:** `PRC_ORQ_VALIDAR_FECHAS_ALTA`

### RN-NEW-21 · Si hay un siniestro objetado con pago objetado, se informa la fecha de aviso máxima

`estado` · `adaptada` · confianza alta · F4

**Descripción:** Al pasar de DRV_FCHA_AVISO, si existe un siniestro de la solicitud en estado objetado ('09') con pago objetado ('03'), se informa la fecha de aviso máxima. Mensaje 'I', no bloquea.
**En la API:** Si existe aviso de la solicitud con estado '09' y pago '03', el resultado incluye advertencia con la fecha de aviso máxima; continúa.
**Por qué se clasificó así:** Mensaje informativo 'I'.

**Condición en la forma:**
```sql
SELECT MAX(SNA_FCHA_AVSO) INTO FECHA FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_ESTDO_SNSTRO = '09' AND SNA_ESTDO_PGO = '03'; IF FECHA IS NOT NULL THEN MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  <fecha>
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_AVISO_OBJETADO`

### RN-NEW-25 · Sin póliza en el siniestro, se toma de la solicitud y se avisa si no existe

`calculo` · `directa` · confianza alta · F4

**Descripción:** Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea).
**Por qué se clasificó así:** Si falta póliza se toma de SLCTDES_ESTDIOS; sin fila la solicitud no existe (mensaje 'E' con FALSE: hallazgo de no bloqueo, decisión de la persona).

**Condición en la forma:**
```sql
IF :SNA_NMRO_PLZA IS NULL THEN SELECT SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO FROM SLCTDES_ESTDIOS WHERE SES_NMRO = :DVA_NMRO_SLCTUD; WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** La solicitud digitada no existe.
**Origen en la forma:** WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) · `fmt:L4578-L4614`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CARGAR_ESTUDIO_SOLICITUD`, `PRC_VERIFICAR_ESTUDIO_CABECERA`
**Preguntas abiertas:** D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NE

### RN-029-A · En póliza individual, el mes de cobro no puede ser el de fin de vigencia

`estado` · `directa` · confianza alta · F4

**Descripción:** Póliza individual (TIPO_POLIZA = 'I'), pagos anticipados (GGM 05/12/2012): el mes de DVA_FCHA_HSTA no puede coincidir con el mes de fin de vigencia (raise TRUE). TIPO_POLIZA y VIGENCIA_FINAL solo se cargan en FU_VALIDA_SOLICITUD (F3); en una consulta están NULL y la regla no aplica.
**Por qué se clasificó así:** Póliza individual: mes de HSTA no puede coincidir con mes de fin de vigencia. Solo aplica con TIPO_POLIZA/VIGENCIA_FINAL cargados (registro).

**Condición en la forma:**
```sql
IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La fecha de terminación de la vigencia de la póliza es : <VIGENCIA_FINAL>
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL`

### RN-029-B · En póliza individual, el cobro no puede terminar antes del fin de vigencia

`estado` · `directa` · confianza alta · F4

**Descripción:** Póliza individual: si el mes de DVA_FCHA_HSTA no coincide con el de fin de vigencia, DVA_FCHA_HSTA no puede ser anterior a VIGENCIA_FINAL (raise TRUE).
**Por qué se clasificó así:** Póliza individual: HSTA no anterior a VIGENCIA_FINAL.

**Condición en la forma:**
```sql
IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') != TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') AND TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La fecha de terminación de la vigencia de la póliza es : <VIGENCIA_FINAL>
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL`

### RN-NEW-30 · Se guarda la fecha de mora previa para detectar si luego cambia

`calculo` · `adaptada` · confianza alta · F4

**Descripción:** PRE-TEXT-ITEM de DVA_FCHA_MRA guarda el valor previo de la fecha de mora en ANT_FCHA_MRA, usado después para detectar cambio de fecha.
**En la API:** La fecha de mora anterior (ANT_FCHA_MRA) es la almacenada en DDAS_VGNTES_ARRNDMNTOS antes de la modificación; se usa para detectar cambio de fecha.
**Por qué se clasificó así:** Estado de pantalla pasa a valor leído de BD.

**Condición en la forma:**
```sql
:ANT_FCHA_MRA := :DVA_FCHA_MRA;
```

**Origen en la forma:** PRE-TEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2662-L2664`
**Se implementa en:** `PRC_CARGAR_AVISO_EXISTENTE`
**Preguntas abiertas:** D-15: Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38.

### RN-022 · La fecha de mora no puede ser anterior a 180 días atrás

`validacion_campo` · `directa` · confianza alta · F4

**Descripción:** La fecha de mora no puede ser anterior a SYSDATE - 180 días (el mensaje dice 6 meses). Raise TRUE.
**Por qué se clasificó así:** H: compara SYSDATE-180 días y el mensaje dice 6 meses; decisión pendiente de la persona.

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Fecha de Mora no Puede ser menor a 6 meses
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2668-L2681`
**Se implementa en:** `PRC_VALIDAR_RANGO_FECHA_MORA`
**Preguntas abiertas:** D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-N
**Decisiones del aprobador:** DA-28: correcciones de las pruebas por regla (D-1 y D-2)

### RN-023 · La fecha de mora no puede ser posterior a la fecha de aviso

`validacion_campo` · `directa` · confianza alta · F4

**Descripción:** La fecha de mora no puede ser posterior a la fecha de aviso (raise TRUE). Si no lo es, se invoca VERIFICAR_SIN_ANTERIOR. Cualquier excepción del trigger se informa con SQLERRM y aborta.
**Por qué se clasificó así:** Fecha de mora no puede ser posterior a la de aviso; luego VERIFICAR_SIN_ANTERIOR.

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA > :DRV_FCHA_AVISO THEN MOSTRAR_MENSAJE(...,'E',TRUE) ELSE VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(SQLERRM,'E',TRUE)
```

**Mensaje al usuario:** La Fecha de Mora no Puede ser  Mayor a la Fecha de Aviso
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2668-L2681`
**Se implementa en:** `PRC_VALIDAR_RANGO_FECHA_MORA`
**Decisiones del aprobador:** DA-28: correcciones de las pruebas por regla (D-1 y D-2)

### RN-024 · La fecha de mora no puede ser anterior a la fecha de ingreso al seguro

`validacion_campo` · `directa` · confianza alta · F4

**Descripción:** La fecha de mora no puede ser anterior a la fecha de ingreso al seguro (Mantis 5151, GGM 20/02/2012). FUN_FCHA_INGRSO se invoca con solicitud, :SNA.SNA_NMRO_PLZA, :DVA_CLSE_PLZA, :PARAMETER.P_CODIGO_RAMO y amparo '01'. Código de FUN_FCHA_INGRSO no visible. Raise TRUE.
**Por qué se clasificó así:** Fecha de mora no menor a la fecha de ingreso al seguro (Mantis 5151); amparo '01' y ramo del parámetro deben ser configurables.

**Condición en la forma:**
```sql
FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01')); IF TRUNC(:DVA_FCHA_MRA) < FECHA_INGRESO THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Se implementa en:** `PRC_VALIDAR_RANGO_FECHA_MORA`
**Decisiones del aprobador:** DA-28: correcciones de las pruebas por regla (D-1 y D-2)

### RN-025 · No puede existir otro aviso con la misma solicitud y fecha de mora

`estado` · `directa` · confianza alta · F4

**Descripción:** No puede existir ya un aviso con la misma solicitud y fecha de mora (raise TRUE).
**Por qué se clasificó así:** No puede existir aviso con la misma solicitud y fecha de mora.

**Condición en la forma:**
```sql
SELECT 'S' INTO EXISTE FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA (fila encontrada)
```

**Mensaje al usuario:** El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados.
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_MORA_UNICA`

### RN-026 · La fecha de mora debe ser posterior a la del último siniestro con amparo básico

`estado` · `adaptada` · confianza alta · F4

**Descripción:** SPPC 31/10/2023: la fecha de mora debe ser posterior a la del último siniestro de la solicitud con amparo básico '01' (join AVSOS_SNSTROS y AMPROS_SNSTROS). Si no, informa con FALSE y ejecuta EXIT_FORM(NO_COMMIT,FULL_ROLLBACK).
**En la API:** Si la fecha de mora <= última mora de siniestros con amparo '01' de la solicitud, rechazar con 'Existe un siniestro con fecha de mora mas reciente <fecha>. No se puede grabar este siniestro.' y deshacer la transacción.
**Por qué se clasificó así:** EXIT_FORM(NO_COMMIT,FULL_ROLLBACK) pasa a rollback y error. Mensaje 'E' con FALSE.

**Condición en la forma:**
```sql
SELECT MAX(a.sna_fcha_snstro) INTO ultima_fecha_mora FROM avsos_snstros a, ampros_snstros m WHERE a.sna_nmro_item = :DVA_NMRO_SLCTUD AND a.sna_nmro_snstro = m.ams_nmro_snstro AND m.ams_cdgo_ampro = '01'; IF :DVA_FCHA_MRA <= ultima_fecha_mora THEN MOSTRAR_MENSAJE(...,'E',False); EXIT_FORM(NO_COMMIT,FULL_ROLLBACK)
```

**Mensaje al usuario:** Existe un siniestro con fecha de mora  mas reciente <ultima_fecha_mora>. No se puede grabar este siniestro.
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Tablas:** `AVSOS_SNSTROS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_MORA_UNICA`
**Decisiones del aprobador:** DA-28: correcciones de las pruebas por regla (D-1 y D-2)

### RN-027-A · El rango de mora no puede estar ya pagado por un siniestro anterior

`estado` · `adaptada` · confianza alta · F4

**Descripción:** El rango de la fecha de mora no puede estar ya pagado por un siniestro anterior: PR_VALIDA_PAGO_ANTERIOR = 'S' bloquea (raise TRUE) y CLEAR_FORM(no_commit, full_rollback), que no levanta excepción.
**En la API:** Si PR_VALIDA_PAGO_ANTERIOR = 'S' rechazar con 'El rango de la fecha ya ha sido pagado en otro siniestro' y deshacer la transacción.
**Por qué se clasificó así:** CLEAR_FORM pasa a rollback y error.

**Condición en la forma:**
```sql
ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); IF ESTA = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE); CLEAR_FORM(no_commit, full_rollback)
```

**Mensaje al usuario:** El rango de la fecha ya ha sido pagado en otro siniestro
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Se implementa en:** `PRC_VALIDAR_PAGO_ANTERIOR`

### RN-027-B · Solo cuenta el último pago liquidado anterior a la mora que cubra la fecha del siniestro

`calculo` · `directa` · confianza alta · F4

**Descripción:** PR_VALIDA_PAGO_ANTERIOR recorre liquidaciones con estado '03' de la solicitud con fecha de mora anterior a la dada y origen de valor no en ('V','E','N','A','R'), ordenadas por LQT_FCHA_DSDE. Si la fecha cae en el rango [DSDE,HSTA] devuelve 'S', salvo que el valor sea menor o igual a 0 (entonces 'N'). Cada coincidencia posterior sobrescribe la anterior, por lo que solo cuenta la última.
**Por qué se clasificó así:** PR_VALIDA_PAGO_ANTERIOR: solo cuenta la última coincidencia (sobrescritura); decisión de la persona.

**Condición en la forma:**
```sql
select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor from lqdcnes_dtlle,vlres_lqdcion where lqt_nmro_slctud = solicitud and lqt_fcha_mra < fecha_snstro and lqt_estdo_lqdcion = '03' and vlq_orgen not in ('V','E','N','A','R') order by lqt_fcha_dsde; IF trunc(fecha_snstro) between trunc(fechad) and trunc(fechah) THEN esta := 'S'; IF valor <= 0 THEN esta := 'N'
```

**Origen en la forma:** PR_VALIDA_PAGO_ANTERIOR · `fmt:L14952-L14991`
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`
**Se implementa en:** `PRC_VALIDAR_PAGO_ANTERIOR`

### RN-268 · Al cambiar la fecha de mora se avisa que se va a actualizar, sin bloquear

`estado` · `adaptada` · confianza alta · F4

**Descripción:** Al actualizar DVA con la fecha de mora cambiada se muestra un aviso previo; 'E' con FALSE, no bloquea.
**En la API:** Si la mora cambió al actualizar, el resultado incluye advertencia 'VA A ACTUALIZAR LA FECHA DE MORA'.
**Por qué se clasificó así:** Mensaje 'E' con FALSE: advertencia.

**Condición en la forma:**
```sql
IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN MOSTRAR_MENSAJE('VA A ACTUALIZAR LA FECHA DE MORA','E',FALSE)
```

**Mensaje al usuario:** VA A ACTUALIZAR LA FECHA DE MORA
**Origen en la forma:** POST-UPDATE (DVA) · `fmt:L2065-L2069`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ACTUALIZAR_DEUDA_MORA`
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

### RN-NEW-33 · Se informa si ya existe un siniestro con la misma fecha de mora y no es recuperación

`estado` · `adaptada` · confianza alta · F4

**Descripción:** VERIFICAR_SIN_ANTERIOR reinicia SNSTRO_DOBLE a 'N' y, si ya existe un aviso con la misma fecha de mora (trunc), informa que existe un siniestro con la misma fecha de mora cuando el concepto VSN_CNCPTO_VLOR no es de recuperación (VPR_ESTDO_CNTA != 'S') y no es nulo. Mensaje 'E' con FALSE (Mantis 4263, 22/12/2011).
**En la API:** Si existe aviso con la misma fecha de mora (trunc) y el concepto no es de recuperación, el resultado indica '1.Existe un siniestro con la misma fecha de mora.'; SNSTRO_DOBLE='N' al inicio.
**Por qué se clasificó así:** Mensaje 'E' con FALSE: decisión pendiente si bloquea.

**Condición en la forma:**
```sql
:snstro_doble := 'N'; SELECT COUNT(8) INTO EXISTE_SIN FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA_MORA); IF NVL(EXISTE_SIN,0) > 0 AND NVL(EXISTE_RECUP,0) = 0 AND :VSN_CNCPTO_VLOR IS NOT NULL THEN MOSTRAR_MENSAJE(...,'E',FALSE)
```

**Mensaje al usuario:** 1.Existe un siniestro con la misma fecha de mora.
**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `AVSOS_SNSTROS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VERIFICAR_MISMA_MORA`
**Preguntas abiertas:** D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NE
**Decisiones del aprobador:** DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)

### RN-NEW-34 · Un concepto de recuperación no puede ingresarse con valor avisado en cero

`validacion_campo` · `directa` · confianza alta · F4

**Descripción:** Un concepto distinto de siniestro (VPR_ESTDO_CNTA != 'S', recuperación) no puede ingresarse con valor avisado en cero (raise TRUE).
**Por qué se clasificó así:** Concepto de recuperación no puede ingresarse con valor avisado en cero.

**Condición en la forma:**
```sql
IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** No puede ingresar la recuperación en cero
**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VERIFICAR_MISMA_MORA`
**Decisiones del aprobador:** DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)

### RN-NEW-35 · Se marca doble reporte si el mes anterior tiene aviso vigente con más de un período

`estado` · `adaptada` · confianza alta · F4

**Descripción:** Doble reporte con el mes anterior: si existe un aviso de la solicitud con fecha de mora igual a ADD_MONTHS(mora,-1) y estado no en ('04','06'), y el máximo de períodos de sus valores del amparo '01' con VPR_TPO_VLOR = 'S' es mayor que 1, se informa (FALSE) y SNSTRO_DOBLE := 'S'. Un error en la consulta de períodos informa y hace CLEAR_FORM; otro error en el bloque informa, CLEAR_FORM y EXIT_FORM.
**En la API:** Si existe aviso de la solicitud con mora = ADD_MONTHS(mora,-1), estado no en ('04','06') y MAX(VSN_PRDOS) del amparo '01' con VPR_TPO_VLOR='S' > 1, marcar doble reporte (SNSTRO_DOBLE='S') y devolver 'El siniestro está siendo doblemente reportado.'; errores de consulta deshacen la transacción.
**Por qué se clasificó así:** Mensaje 'E' con FALSE y CLEAR_FORM; el rechazo efectivo ocurre en la inserción (R-G2-001). Amparo '01' embebido.

**Condición en la forma:**
```sql
SELECT SNA_NMRO_SNSTRO INTO SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(ADD_MONTHS(FECHA_MORA,-1)) AND SNA_ESTDO_SNSTRO NOT IN ('04','06'); SELECT MAX(VSN_PRDOS) INTO CANT_MESES FROM VLRES_SNSTROS,VLRES_PRDCTO WHERE VSN_NMRO_SNSTRO = SINIESTRO AND VSN_CDGO_AMPRO = '01' AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_TPO_VLOR = 'S'; IF CANT_MESES > 1 THEN MOSTRAR_MENSAJE(...,'E',false); :snstro_doble := 'S'
```

**Mensaje al usuario:** El siniestro está siendo doblemente reportado. | error consultando si el siniestro está reportado doblemente.<sqlerrm>
**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `AVSOS_SNSTROS`, `VLRES_SNSTROS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR`

### RN-NEW-36 · Se marca doble reporte si una liquidación pagada de otra mora cubre la fecha de mora

`estado` · `adaptada` · confianza alta · F4

**Descripción:** Solicitud 4093604 (GGM 13/03/2009): doble reporte por liquidaciones pagadas. Si existe una liquidación con estado '03' de otra fecha de mora (LQT_FCHA_MRA != FECHA_MORA), con valor de concepto de siniestro ('S'), origen no en ('N','E'), del amparo '01' y la fecha de mora cae dentro de su rango, se marca SNSTRO_DOBLE := 'S', se informa (FALSE) y CLEAR_FORM(no_commit, full_rollback), sin excepción.
**En la API:** Si existe liquidación '03' de otra mora, concepto 'S', origen no en ('N','E'), amparo '01', y la mora cae en su rango, marcar doble reporte y rechazar con 'El siniestro está siendo doblemente reportado.' deshaciendo la transacción.
**Por qué se clasificó así:** CLEAR_FORM(no_commit, full_rollback) pasa a rollback y error (Solicitud 4093604).

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO EXISTE FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_MRA != FECHA_MORA AND LQT_ESTDO_LQDCION = '03' AND ... AND VPR_TPO_VLOR = 'S' AND VLQ_ORGEN NOT IN ('N','E') AND AMS_CDGO_AMPRO = '01' AND FECHA_MORA BETWEEN LQT_FCHA_DSDE AND LQT_FCHA_HSTA; IF EXISTE > 0 THEN :snstro_doble := 'S'; MOSTRAR_MENSAJE(...,'E',FALSE); CLEAR_FORM(no_commit, full_rollback)
```

**Mensaje al usuario:** El siniestro está siendo doblemente reportado.
**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`, `VLRES_PRDCTO`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO`

### RN-NEW-22 · La fecha de pago y el período se calculan según la póliza; si falla, se aborta

`calculo` · `directa` · confianza alta · F4

**Descripción:** Fecha de pago y período (pagos anticipados, GGM 13/03/2012): SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(póliza, clase, ramo, OUT PRDO) y SNA_PRDO := PRDO. Una excepción de la función se informa y aborta (tipo 'e', raise TRUE). La versión anterior FU_BUSCAR_FCHA_PGO está comentada.
**Por qué se clasificó así:** Fecha de pago y período con FUN_FCHA_PAGO (pagos anticipados); error aborta. Misma función que R-G1-015.

**Condición en la forma:**
```sql
:SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'e',true)
```

**Mensaje al usuario:** Error en la  consulta de la fecha de pago.<sqlerrm>
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Se implementa en:** `PRC_CARGAR_FECHA_PAGO`

### RN-NEW-23 · Sin amparos adicionales, el rango de cobro va del mes anterior al fin del mes de aviso

`calculo` · `directa` · confianza alta · F4

**Descripción:** Con GLOBAL.ADICIONALES = 'N' se calcula el rango de cobro: DVA_FCHA_HSTA = último día del mes de la fecha de aviso; DVA_FCHA_DSDE = primer día del mes anterior (HSTA - 31 días, retrocediendo al día 1). Si DVA_FCHA_MRA es nula se propone DVA_FCHA_MRA = DVA_FCHA_DSDE. Ejemplo: aviso 15/03 -> HSTA 31/03, DSDE 01/02.
**Por qué se clasificó así:** Rango de cobro: HSTA = último día del mes de aviso; DSDE = primer día del mes anterior; mora = DSDE si es nula. Aplica con ADICIONALES='N' (amparo básico).

**Condición en la forma:**
```sql
IF :GLOBAL.ADICIONALES = 'N' THEN :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO); :DVA_FCHA_DSDE := :DVA_FCHA_HSTA - 31; FECHA := :DVA_FCHA_DSDE; DIAS := TO_NUMBER(TO_CHAR(FECHA,'dd')); :DVA_FCHA_DSDE := FECHA - DIAS + 1; IF :DVA_FCHA_MRA IS NULL THEN :DVA_FCHA_MRA := :DVA_FCHA_DSDE; END IF;
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_CALCULAR_RANGO_COBRO`
**Preguntas abiertas:** D-04: Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19
**Decisiones del aprobador:** DA-19: decisiones del Gate 2 (revisión del diseño 1)

### RN-NEW-24 · Con amparos adicionales, la fecha de mora es la de aviso y se pasa al amparo

`calculo` · `adaptada` · confianza alta · F4

**Descripción:** Con GLOBAL.ADICIONALES distinto de 'N' (amparos adicionales) la fecha de mora es la fecha de aviso, el primer registro SNA recibe SNA_FCHA_AVSO = DRV_FCHA_AVISO y el cursor salta a AMS_CDGO_AMPRO.
**En la API:** Si el amparo es adicional ('02'..'05'), fecha de mora = fecha de aviso y SNA_FCHA_AVSO = fecha de aviso; sin navegación de cursor.
**Por qué se clasificó así:** Depende de GLOBAL.ADICIONALES y navegación; el paquete lo deduce del amparo.

**Condición en la forma:**
```sql
ELSE :DVA_FCHA_MRA := :DRV_FCHA_AVISO; GO_BLOCK('SNA'); FIRST_RECORD; :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO; GO_BLOCK('AMS'); GO_ITEM('AMS_CDGO_AMPRO');
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_RANGO_COBRO`
**Preguntas abiertas:** D-04: Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19
**Decisiones del aprobador:** DA-19: decisiones del Gate 2 (revisión del diseño 1)

### RN-030 · Sin fecha de pago calculada se limpian las fechas del aviso y se aborta

`calculo` · `directa` · confianza alta · F4

**Descripción:** Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO, DVA_FCHA_MRA, SNA_FCHA_PGO y SNA_PRDO y se aborta (raise TRUE). El texto del mensaje concatena SQLERRM.
**Por qué se clasificó así:** Fecha de pago nula tras FUN_FCHA_PAGO rechaza.

**Condición en la forma:**
```sql
IF :SNA_FCHA_PGO IS NULL THEN :DRV_FCHA_AVISO := NULL; :DVA_FCHA_MRA := NULL; :SNA_FCHA_PGO := NULL; :SNA_PRDO := NULL; MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** Error en la  consulta de la fecha de pago.<sqlerrm>
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Se implementa en:** `PRC_CARGAR_FECHA_PAGO`

### RN-NEW-26 · En un aviso nuevo, al salir de la fecha de aviso se buscan los riesgos vigentes

`integracion` · `adaptada` · confianza alta · F4

**Descripción:** En fila nueva (RECORD_STATUS = 'INSERT') y GLOBAL.YA_GENERO = 'N', KEY-NEXT-ITEM de DRV_FCHA_AVISO invoca PR_BUSCAR_RSGOS_VGNTES (F10) y avanza. En otro caso solo avanza (NEXT_ITEM). El trigger contiene un segundo bloque BEGIN..END casi idéntico que repite el cálculo de fechas, FUN_FCHA_PAGO y PR_BUSCAR_RSGOS_VGNTES (ejecución doble por tecla, sin repetir las validaciones de objetado, póliza provisoria/anulada ni póliza individual).
**En la API:** Al registrar un aviso nuevo, el paquete ejecuta una sola vez la carga automática de riesgos vigentes (PR_BUSCAR_RSGOS_VGNTES, F10).
**Por qué se clasificó así:** Depende de RECORD_STATUS y YA_GENERO. Hallazgo: el trigger contiene un segundo bloque casi idéntico (ejecución doble); decisión de la persona.

**Condición en la forma:**
```sql
IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN PR_BUSCAR_RSGOS_VGNTES; ... NEXT_ITEM; ELSE NEXT_ITEM;
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`

### RN-NEW-27 · Si tras una cesión la póliza de riesgos vigentes difiere, se reemplaza la póliza

`calculo` · `directa` · confianza media · F4

**Descripción:** Reconciliación de póliza tras cesión (SPPC 19/01/2008): si la póliza de RSGOS_VGNTES por solicitud difiere de DVA_NMRO_PLZA se reemplazan DVA_NMRO_PLZA y SNA_NMRO_PLZA por la de RSGOS_VGNTES. El SELECT INTO sin filtro adicional puede producir TOO_MANY_ROWS (no controlado). Sin fila no hace nada.
**Por qué se clasificó así:** Reconciliación de póliza tras cesión (SPPC 2008): usa la de RSGOS_VGNTES. Riesgo TOO_MANY_ROWS no controlado.

**Condición en la forma:**
```sql
SELECT RVI_NMRO_PLZA INTO V_POLIZA FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD; IF V_POLIZA != :DVA_NMRO_PLZA THEN :DVA_NMRO_PLZA := V_POLIZA; :SNA_NMRO_PLZA := V_POLIZA;
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_RECONCILIAR_POLIZA_CESION`

### RN-NEW-28 · La póliza SIMON del siniestro se obtiene de la póliza resuelta

`calculo` · `directa` · confianza alta · F4

**Descripción:** Se obtiene SNA_POLIZA_SIMON desde PLZAS por el número de póliza resuelto (V_POLIZA); sin fila no hace nada.
**Por qué se clasificó así:** SNA_POLIZA_SIMON desde PLZAS por póliza resuelta.

**Condición en la forma:**
```sql
SELECT POL_POLIZA_SIMON INTO :SNA_POLIZA_SIMON FROM PLZAS WHERE POL_NMRO_PLZA = V_POLIZA
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO) · `fmt:L2432-L2626`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_RECONCILIAR_POLIZA_CESION`

### RN-NEW-31 · Al salir de la fecha de mora en un aviso nuevo se buscan los riesgos vigentes

`integracion` · `adaptada` · confianza alta · F4

**Descripción:** En fila nueva (RECORD_STATUS = 'INSERT') y YA_GENERO = 'N', al salir de la fecha de mora se ejecuta PR_BUSCAR_RSGOS_VGNTES con GLOBAL.SUMAR = 'N' (restaurado a 'S') y GLOBAL.CAMBIO_FECHA := 'N'.
**En la API:** Al registrar un aviso nuevo, tras validar la fecha de mora se ejecuta la carga automática de riesgos sin sumar (SUMAR='N').
**Por qué se clasificó así:** Depende de globals SUMAR, CAMBIO_FECHA, YA_GENERO.

**Condición en la forma:**
```sql
IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN :GLOBAL.SUMAR := 'N'; PR_BUSCAR_RSGOS_VGNTES; :GLOBAL.SUMAR := 'S'; :GLOBAL.CAMBIO_FECHA := 'N'; NEXT_ITEM;
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`

### RN-NEW-32 · Si cambia la fecha de mora de un registro existente se recalculan los riesgos vigentes

`integracion` · `adaptada` · confianza alta · F4

**Descripción:** En registro existente, si la fecha de mora cambió (ANT_FCHA_MRA != DVA_FCHA_MRA) se marca GLOBAL.CAMBIO_FECHA := 'S' y se ejecuta PR_BUSCAR_RSGOS_VGNTES_DIF_MRA con SUMAR = 'N' (restaurado a 'S').
**En la API:** Si la fecha de mora recibida difiere de la almacenada, ejecutar PR_BUSCAR_RSGOS_VGNTES_DIF_MRA sin sumar.
**Por qué se clasificó así:** CAMBIO_FECHA y ANT_FCHA_MRA pasan a comparación con BD.

**Condición en la forma:**
```sql
ELSE IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN :GLOBAL.SUMAR := 'N'; :GLOBAL.CAMBIO_FECHA := 'S'; PR_BUSCAR_RSGOS_VGNTES_DIF_MRA; :GLOBAL.SUMAR := 'S'; END IF; NEXT_ITEM;
```

**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`

### RN-NEW-38 · Al cambiar la fecha de mora se actualiza solo esa fecha en la deuda vigente

`persistencia` · `directa` · confianza media · F4

**Descripción:** Commit implícito del bloque DVA: UPDATE de la deuda cuando cambia la fecha de mora. DVA_NMRO_SLCTUD no es actualizable (Update No). El rango de cobro y la póliza no son columnas de DDAS_VGNTES_ARRNDMNTOS: no se actualizan aquí.
**Por qué se clasificó así:** DA-02: corregida contra la base real. Se quitaron DVA_FCHA_DSDE, DVA_FCHA_HSTA, DVA_NMRO_PLZA, DVA_CLSE_PLZA y DVA_RAM_CDGO (no existen en la tabla). Pendiente de diseño: la clave de la deuda es solicitud más fecha de mora, así que el UPDATE debe ubicar la fila por la mora anterior.

**Condición en la forma:**
```sql
UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_MRA WHERE DVA_NMRO_SLCTUD = <solicitud>
```

**Origen en la forma:** Commit implicito del bloque DVA · `doc:L1550-L2097`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ACTUALIZAR_DEUDA_MORA`, `PRC_ORQ_VALIDAR_MODIFICACION`
**Preguntas abiertas:** D-15: Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38.
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

## F5 (56)

### RN-043 · No se anula si hay abonos sin anular en recibos de conceptos de cuenta S o R

`estado` · `directa` · confianza alta · F5

**Descripción:** Anular: no se anula si la suma de valores afianzados de recibos no anulados de conceptos con VPR_ESTDO_CNTA S o R es mayor que 0 (mantis 49429, GGM 12/10/2016).
**Por qué se clasificó así:** Anular: bloquea si hay abonos de recibos no anulados de conceptos S o R (mantis 49429).

**Condición en la forma:**
```sql
SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_ESTDO_RCBO != 'A' AND EST_CDGO_CNCPTO = VPR_CDGO AND VPR_ESTDO_CNTA IN ('S','R'); IF VALOR > 0
```

**Mensaje al usuario:** El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `ESTADO_CTA_RCBOS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_PAGOS_ANULACION`

### RN-NEW-47 · Cualquier error al consultar los pagos del inquilino detiene la anulación

`validacion_campo` · `directa` · confianza alta · F5

**Descripción:** Cualquier otro error al consultar los pagos del inquilino detiene la anulación.
**Por qué se clasificó así:** Error al consultar los pagos del inquilino detiene la anulación.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS (consulta de abonos)
```

**Mensaje al usuario:** Error consultando los pagos efectuados ||SQLERRM
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `ESTADO_CTA_RCBOS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_PAGOS_ANULACION`

### RN-044 · No se anula si ya se pagó a la inmobiliaria por la solicitud y fecha de mora

`estado` · `directa` · confianza alta · F5

**Descripción:** Anular: no se anula si ya se pagó a la inmobiliaria (Mantis 87936, GGM 10/08/2020). Suma EST_VLOR_CIA en V_ABRESTDCUENTASTT con criterio de consulta 'S' y estado que empieza por 'PAGADO'.
**Por qué se clasificó así:** Anular: bloquea si hay pagos a la inmobiliaria (Mantis 87936).

**Condición en la forma:**
```sql
SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA FROM V_ABRESTDCUENTASTT WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%'; IF NVL(PAGOS_AGENCIA,0) > 0
```

**Mensaje al usuario:** Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `V_ABRESTDCUENTASTT`
**Se implementa en:** `PRC_VALIDAR_PAGOS_ANULACION`

### RN-NEW-48 · Un error al consultar pagos a la inmobiliaria detiene la anulación

`validacion_campo` · `directa` · confianza alta · F5

**Descripción:** Un error al consultar pagos a la inmobiliaria detiene la anulación; NO_DATA_FOUND se ignora (inalcanzable con NVL(SUM)).
**Por qué se clasificó así:** Error al consultar pagos a la inmobiliaria detiene la anulación.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS (consulta a inmobiliaria)
```

**Mensaje al usuario:** Error consultando los pagos a la inmobiliaria.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `V_ABRESTDCUENTASTT`
**Se implementa en:** `PRC_VALIDAR_PAGOS_ANULACION`

### RN-232 · El siniestro debe existir como aviso por solicitud, siniestro, póliza y ramo

`estado` · `directa` · confianza alta · F5

**Descripción:** El siniestro debe existir en AVSOS_SNSTROS por solicitud, siniestro, póliza y ramo (no filtra por fecha de mora).
**Por qué se clasificó así:** El siniestro debe existir (solicitud, siniestro, póliza y ramo); no filtra por mora.

**Condición en la forma:**
```sql
SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO AND SNA_NMRO_PLZA = POLIZA AND SNA_RAM_CDGO = RAMO; WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** El siniestro no existe.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CARGAR_AVISO_EXISTENTE`
**Preguntas abiertas:** D-11: RN-232 filtra por poliza, que no se pide al llamador.

### RN-045 · Un siniestro con estado 02 no se puede anular

`estado` · `directa` · confianza alta · F5

**Descripción:** Anular: no se anula si el estado del siniestro es '02' (el código asociado a pagos efectuados; su significado vive en CG_REF_CODES).
**Por qué se clasificó así:** Anular: bloquea si el estado del siniestro es '02' (pagos efectuados).

**Condición en la forma:**
```sql
ESTADO_SINIESTRO = '02'
```

**Mensaje al usuario:** Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_PAGOS_ANULACION`

### RN-046 · El botón de anular exige solicitud y fecha de mora cargadas

`precondicion` · `directa` · confianza alta · F5

**Descripción:** El botón ANULAR exige solicitud y fecha de mora cargadas; si no, informa y detiene.
**Por qué se clasificó así:** Anular exige solicitud y fecha de mora informadas.

**Condición en la forma:**
```sql
:DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL
```

**Mensaje al usuario:** Debe escoger primero el siniestro que desea anular.
**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) · `fmt:L1141-L1154`
**Se implementa en:** `PRC_VALIDAR_ENTRADA_ANULACION`

### RN-048 · El botón de anular no consulta el permiso del usuario y depende solo de los permisos cargados

`seguridad` · `adaptada` · confianza alta · F5

**Descripción:** El botón ANULAR no consulta FUN_PERMISO_USUARIO. Solo lo condiciona P_PERMISOS/PERMISOS (el bloque TOOLBAR no tiene DML).
**En la API:** La anulación no consulta FUN_PERMISO_USUARIO; la autorización queda a cargo de la capa que invoca la API.
**Por qué se clasificó así:** Hallazgo de seguridad: el botón ANULAR no valida permiso de usuario; decisión pendiente de la persona (replicar o exigir permiso).

**Condición en la forma:**
```sql
Sin llamada a FUN_PERMISO_USUARIO en WHEN-BUTTON-PRESSED de TOOLBAR.ANULAR
```

**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) · `fmt:L1141-L1154`
**Se implementa en:** `PRC_ORQ_ANULAR`
**Preguntas abiertas:** D-05: La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (R

### RN-031 · No se inserta un aviso fuera de consulta si el siniestro está doblemente reportado

`estado` · `adaptada` · confianza alta · F5

**Descripción:** Antes de insertar un aviso SNA fuera de modo QUERY se rechaza el siniestro doblemente reportado (SNSTRO_DOBLE='S').
**En la API:** Antes de insertar cualquier registro del aviso (deuda, aviso, amparos, valores), si se detectó doble reporte (R-G1-077/078), rechazar con 'El siniestro esta siendo doblemente reportado'. En la API siempre es alta (no hay modo QUERY).
**Por qué se clasificó así:** Depende de SYSTEM.FORM_STATUS y SNSTRO_DOBLE; RN-031 aplica a PRE-INSERT de DVA, SNA, AMS y VSN.

**Condición en la forma:**
```sql
NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'
```

**Mensaje al usuario:** El siniestro esta siendo doblemente reportado
**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_RECHAZAR_DOBLE_REPORTE`

### RN-032 · No se crea un aviso si el valor avisado y el constituido son ambos cero

`validacion_campo` · `directa` · confianza alta · F5

**Descripción:** No se crea un aviso cuando el valor avisado y el constituido son ambos cero.
**Por qué se clasificó así:** No se crea aviso con valor avisado y constituido ambos en cero.

**Condición en la forma:**
```sql
:SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO = 0
```

**Mensaje al usuario:** No Puede Crear un Siniestro con Valores en Cero
**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_VALORES_AVISO`
**Decisiones del aprobador:** DA-29: correcciones de las pruebas por regla del registro (D-3, D-4 y D-5); DA-33: un concepto digitado en el alta llega a los totales del aviso (D-13)

### RN-038 · Un aviso de siniestro no se borra si tiene amparos asociados

`estado` · `directa` · confianza alta · F5

**Descripción:** Un aviso SNA no se borra si tiene amparos hijos (AMS_CDGO_AMPRO con valor).
**Por qué se clasificó así:** El aviso no se borra con amparos hijos.

**Condición en la forma:**
```sql
:AMS.AMS_CDGO_AMPRO IS NOT NULL
```

**Mensaje al usuario:** Debe Borrar Primero los Amparos 
**Origen en la forma:** ON-CHECK-DELETE-MASTER (SNA) · `fmt:L3785-L3789`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-039 · Un amparo no se borra si tiene conceptos de valor asociados

`estado` · `directa` · confianza alta · F5

**Descripción:** Un amparo AMS no se borra si tiene conceptos hijos (VSN_CNCPTO_VLOR con valor).
**Por qué se clasificó así:** El amparo no se borra con conceptos hijos.

**Condición en la forma:**
```sql
:VSN.VSN_CNCPTO_VLOR IS NOT NULL
```

**Mensaje al usuario:** Debe Borrar Primero los Conceptos 
**Origen en la forma:** ON-CHECK-DELETE-MASTER (AMS) · `fmt:L5531-L5535`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-040 · La deuda vigente no se borra si tiene un aviso de siniestro asociado

`estado` · `directa` · confianza alta · F5

**Descripción:** La deuda DVA no se borra si hay aviso. El trigger evalúa :SNA.SNA_CAUSA_SNSTRO (no un ítem de amparos) y el mensaje habla de amparos.
**Por qué se clasificó así:** H: evalúa SNA_CAUSA_SNSTRO y el mensaje habla de amparos (la deuda con aviso no se borra); decisión pendiente de la persona.

**Condición en la forma:**
```sql
:SNA.SNA_CAUSA_SNSTRO IS NOT NULL
```

**Mensaje al usuario:** Debe Borrar Primero los Amparos 
**Origen en la forma:** ON-CHECK-DELETE-MASTER (DVA) · `fmt:L2090-L2093`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-042-A · Al borrar un aviso de siniestro se verifica su integridad referencial antes de eliminarlo

`estado` · `directa` · confianza alta · F5

**Descripción:** Al borrar un registro SNA (tecla de borrado) se verifica la integridad referencial con CGRI$CHK_AVSOS_SNSTROS(TRUE, siniestro, ramo); luego se suma y se hace delete_record.
**Por qué se clasificó así:** Integridad referencial del aviso antes de borrar (hijos AJSTES_SNSTROS y demás).

**Condición en la forma:**
```sql
CGRI$CHK_AVSOS_SNSTROS(TRUE,:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO)
```

**Origen en la forma:** KEY-DELREC (SNA) · `fmt:L4112-L4168`
**Tablas:** `AJSTES_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-042-B · Al borrar una deuda vigente se verifica su integridad referencial antes de eliminarla

`estado` · `directa` · confianza alta · F5

**Descripción:** Al borrar una deuda DVA se verifica CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE, solicitud, fecha de mora) antes de delete_record.
**Por qué se clasificó así:** Integridad referencial de la deuda antes de borrar (ver R-G2-026: la forma no permite borrar deudas).

**Condición en la forma:**
```sql
CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE,:DVA.DVA_NMRO_SLCTUD,:DVA.DVA_FCHA_MRA)
```

**Origen en la forma:** KEY-DELREC (DVA) · `fmt:L2122-L2150`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-042-C · No se permite borrar deudas vigentes desde la pantalla

`seguridad` · `directa` · confianza media · F5

**Descripción:** El bloque DVA tiene Delete Allowed = No, por lo que no se permite borrar deudas por pantalla.
**Por qué se clasificó así:** El bloque DVA tiene Delete Allowed=No: la API no expone borrado de deudas. Confianza media.

**Condición en la forma:**
```sql
Propiedad de bloque DVA: Delete Allowed = No
```

**Origen en la forma:** Propiedades de bloque DVA · `doc:L2098-L2631`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-250 · Un aviso con un ramo inexistente se rechaza

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02291 con la constraint SNA_RMO_FK: el ramo del aviso no existe.
**En la API:** Validar que el ramo del aviso exista; si no, rechazar con 'Este Ramo no Existe' (en la forma lo detecta ORA-02291 SNA_RMO_FK).
**Por qué se clasificó así:** Mapeo de error de base de datos a mensaje.

**Condición en la forma:**
```sql
server_err = 2291 AND constraint_name = 'SNA_RMO_FK'
```

**Mensaje al usuario:** Este Ramo no Existe
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_2`

### RN-252-A · No se borra el aviso si tiene siniestros Altra asociados

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 (hijo encontrado, err_code 40510) con SAL_SNA_FK: no se borra el aviso si hay siniestros Altra.
**En la API:** No se anula/borra el aviso si existen siniestros Altra (SAL_SNA_FK); devolver 'No puede Borrar Avisos Siniestros mientras existan Siniestros Altra'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'SAL_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Siniestros Altra 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `SNSTROS_ALTRA`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_1`

### RN-252-B · No se borra el aviso si tiene pagos efectuados

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con PES_SNA_FK: no se borra el aviso si hay pagos efectuados.
**En la API:** No se borra el aviso si existen pagos efectuados (PES_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Pagos Efectuados Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'PES_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Pagos Efectuados Siniestros 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `PGOS_EFCTDOS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_1`

### RN-252-C · No se borra el aviso si tiene objeciones

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con OBS_SNA_FK: no se borra el aviso si hay objeciones.
**En la API:** No se borra el aviso si existen objeciones (OBS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Objeciones Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'OBS_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Objeciones Siniestros 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `OBJCNES_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_1`

### RN-252-D · No se borra el aviso si tiene liquidaciones

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con LQS_SNA_FK: no se borra el aviso si hay liquidaciones.
**En la API:** No se borra el aviso si existen liquidaciones (LQS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Liquidaciones Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'LQS_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Liquidaciones Siniestros 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `LQDCNES_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_1`

### RN-252-E · No se borra el aviso si tiene contratos por devolver

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con CND_SNA_FK: no se borra el aviso si hay contratos por devolver.
**En la API:** No se borra el aviso si existen contratos por devolver (CND_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Contratos por Devolver'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'CND_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Contratos por Devolver 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `CNTRTOS_DVLVER`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_1`

### RN-252-F · No se puede borrar un aviso de siniestro que tiene amparos asociados

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con AMS_SNA_FK: no se borra el aviso si hay amparos.
**En la API:** No se borra el aviso si existen amparos (AMS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Amparos Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje; coincide en efecto con R-G2-018.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'AMS_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Amparos Siniestros 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_2`

### RN-252-G · No se puede borrar un aviso de siniestro que tiene ajustes asociados

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-02292 con AJS_SNA_FK: no se borra el aviso si hay ajustes.
**En la API:** No se borra el aviso si existen ajustes (AJS_SNA_FK); mensaje 'No puede Borrar Avisos Siniestros mientras existan Ajustes Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292 a mensaje.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'AJS_SNA_FK'
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros mientras existan
Ajustes Siniestros 
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `AJSTES_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AVISO_HIJOS_2`

### RN-254-A · No se admite un aviso duplicado para el mismo siniestro y ramo

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-00001 con SNA_PK: aviso duplicado para el mismo siniestro y ramo.
**En la API:** Si ya existe aviso para el mismo siniestro y ramo (SNA_PK), rechazar con 'Existe un Registro para el mismo Siniestro y Ramo'.
**Por qué se clasificó así:** Mapeo de ORA-00001 a mensaje.

**Condición en la forma:**
```sql
P_SERVER_ERR = 1 AND constraint_name = 'SNA_PK'
```

**Mensaje al usuario:** Existe un Registro para el mismo Siniestro y Ramo
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_PK_DUPLICADA`

### RN-254-B · No se admite un amparo duplicado dentro del aviso

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-00001 con AMS_PK: amparo duplicado (el bloque de AMS lo atiende la llamada de F9).
**En la API:** Si ya existe el amparo para el mismo siniestro (AMS_PK), rechazar con 'Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro'.
**Por qué se clasificó así:** Mapeo de ORA-00001 a mensaje (bloque AMS, F9).

**Condición en la forma:**
```sql
P_SERVER_ERR = 1 AND constraint_name = 'AMS_PK'
```

**Mensaje al usuario:** Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_PK_DUPLICADA`

### RN-254-C · Un concepto de valor duplicado en el siniestro marca error en la operación

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-00001 con VSN_PK: además de mostrar el mensaje, pone :V_ERROR := 'S'. Antes de clasificar, la rutina deja :V_ERROR := 'N'.
**En la API:** Si ya existe el valor del concepto para el amparo, ramo y siniestro (VSN_PK), rechazar con 'Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto'; V_ERROR='S' pasa a código de resultado.
**Por qué se clasificó así:** Mapeo de ORA-00001; V_ERROR es estado de pantalla.

**Condición en la forma:**
```sql
P_SERVER_ERR = 1 AND constraint_name = 'VSN_PK' -> :V_ERROR := 'S'
```

**Mensaje al usuario:** Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_PK_DUPLICADA`

### RN-256-A · Una llave duplicada no prevista o una validación de datos muestra el texto del servidor

`estado` · `adaptada` · confianza alta · F5

**Descripción:** ORA-00001 con una llave primaria distinta de las cuatro conocidas, o ORA-02290 (check): se muestra el texto del servidor con message(). La función retorna TRUE.
**En la API:** Violación de PK no conocida o de check (ORA-02290) devuelve error con código de resultado; el texto del servidor solo se registra internamente.
**Por qué se clasificó así:** En la forma se muestra el texto del servidor al usuario (fuga de información).

**Condición en la forma:**
```sql
P_SERVER_ERR = 1 AND constraint_name NOT IN ('DVA_PK','SNA_PK','AMS_PK','VSN_PK') OR P_SERVER_ERR = 2290
```

**Mensaje al usuario:** message(P_SERVER_MSG) (texto del servidor)
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Se implementa en:** `PRC_MAPEAR_PK_DUPLICADA`
**Decisiones del aprobador:** DA-48: TC-RN-148-1 y TC-RN-149-1 esperan 1111 (corrige DA-42 para estos dos casos)

### RN-256-B · Los errores definidos por el usuario se muestran con el texto del servidor

`estado` · `adaptada` · confianza alta · F5

**Descripción:** Errores definidos por el usuario ORA-20000 a ORA-20999: se muestra 'Error: ' más el primer error del servidor y la función retorna TRUE.
**En la API:** Errores ORA-20000..20999 de las rutinas invocadas se propagan como error de negocio con su primer mensaje.
**Por qué se clasificó así:** Errores definidos por el usuario.

**Condición en la forma:**
```sql
P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999
```

**Mensaje al usuario:** Error: ||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG)
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Se implementa en:** `PRC_MAPEAR_ERROR_USUARIO_BD`

### RN-262-A · Si la causa no existe para el ramo, solo se informa y no se bloquea el aviso

`validacion_campo` · `adaptada` · confianza alta · F5

**Descripción:** Validación de ítem de la causa: llama a CGFK$CHK_SNA_SNA_CAS_FK(TRUE). Si la causa no existe para el ramo solo informa (I, FALSE) y no bloquea; cualquier otra excepción va a CGTE$OTHER_EXCEPTIONS.
**En la API:** Causa inexistente para el ramo: 'Esta Causa no Existe para el Ramo'.
**Por qué se clasificó así:** Hallazgo: la forma informa (I, FALSE) y no bloquea, mientras R-G2-081 bloquea; decisión pendiente de la persona.

**Condición en la forma:**
```sql
WHEN NO_DATA_FOUND en CGFK$CHK_SNA_SNA_CAS_FK(TRUE)
```

**Mensaje al usuario:** Esta Causa no Existe para el Ramo
**Origen en la forma:** WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO) · `fmt:L4652-L4664`
**Tablas:** `CAUSAS_SNSTRO`
**Se implementa en:** `PRC_VALIDAR_CAUSA`
**Preguntas abiertas:** D-03: RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo.

### RN-262-B · La causa del siniestro se busca por código y ramo, y se bloquea si no existe

`validacion_campo` · `directa` · confianza alta · F5

**Descripción:** La rutina de FK del generador busca la causa por código y ramo en CAUSAS_SNSTRO y llena DSP_CAS_DSCRPCION; si no la encuentra bloquea (E, TRUE). Un NO_DATA_FOUND nunca sale de esta rutina porque ya se maneja con el cursor.
**Por qué se clasificó así:** Causa y ramo deben existir en CAUSAS_SNSTROS; si no, 'La Causa No Existe para el Ramo' (E, TRUE).

**Condición en la forma:**
```sql
SELECT CAS_DSCRPCION FROM CAUSAS_SNSTRO WHERE CAS_CDGO_CAUSA = :SNA.SNA_CAUSA_SNSTRO AND CAS_RAM_CDGO = :SNA.SNA_RAM_CDGO; C%NOTFOUND
```

**Mensaje al usuario:** La Causa No Existe para el Ramo
**Origen en la forma:** CGFK$CHK_SNA_SNA_CAS_FK · `fmt:L9329-L9355`
**Tablas:** `CAUSAS_SNSTRO`
**Se implementa en:** `PRC_VALIDAR_CAUSA`
**Preguntas abiertas:** D-03: RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo.

### RN-033 · El número de siniestro se asigna por ramo con la numeración de siniestros

`calculo` · `directa` · confianza alta · F5

**Descripción:** El número de siniestro se asigna por ramo con la función de numeración f_nmrcion_snstros. Si falla, se informa el error del consecutivo y se detiene.
**Por qué se clasificó así:** Número de siniestro por ramo con f_nmrcion_snstros; error del consecutivo detiene.

**Condición en la forma:**
```sql
:SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
```

**Mensaje al usuario:** 	Error en el consecutivo del siniestro..||SQLERRM
**Origen en la forma:** ACT_CONSEC · `fmt:L10821-L10829`
**Se implementa en:** `PRC_ASIGNAR_CONSECUTIVO`

### RN-034 · La causa del siniestro toma el valor 01 cuando viene vacía

`calculo` · `directa` · confianza alta · F5

**Descripción:** La causa del siniestro toma el valor por defecto '01' si viene nula.
**Por qué se clasificó así:** Causa por defecto '01' si viene nula; el valor debe ser parámetro configurable.

**Condición en la forma:**
```sql
:SNA_CAUSA_SNSTRO IS NULL -> :SNA_CAUSA_SNSTRO := '01'
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_CAUSA`

### RN-035-A · El aviso nuevo inicia con estado 01, estado de pago 00 y cobranza tipo C

`estado` · `directa` · confianza alta · F5

**Descripción:** Estados y tipo de cobranza iniciales del aviso nuevo.
**Por qué se clasificó así:** Estados iniciales '01', '00' y tipo de cobranza 'C'; son constantes embebidas, configurables.

**Condición en la forma:**
```sql
:SNA_ESTDO_SNSTRO := '01'; :SNA_ESTDO_PGO := '00'; :SNA_TPO_CBRNZA := 'C'
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AVISO`

### RN-035-B · El aviso nuevo inicia con pagado, gastos y salvamento o recobro en cero

`calculo` · `directa` · confianza alta · F5

**Descripción:** Valores pagado, gastos y salvamento/recobro inician en cero.
**Por qué se clasificó así:** Valores pagado, gastos y salvamento inician en cero.

**Condición en la forma:**
```sql
:SNA_VLOR_PGDO := 0; :SNA_VLOR_GSTOS := 0; :SNA_VLOR_SLVMNTO_RCBRO := 0
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AVISO`

### RN-036 · Se marca aumento de valor asegurado cuando los dos valores existen, difieren y no son cero

`calculo` · `directa` · confianza alta · F5

**Descripción:** Marca de aumento de valor asegurado: SNA_DSCRPCION_ESTDO se pone 'A' si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos entre sí y distintos de cero; si no, queda NULL.
**Por qué se clasificó así:** Marca 'A' de aumento si DRV_VLOR1 y DRV_VLOR2 son no nulos, distintos y distintos de cero. DRV_VLOR1/2 pasan a valores calculados por el paquete.

**Condición en la forma:**
```sql
(:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) -> :SNA.SNA_DSCRPCION_ESTDO := 'A'; antes se asigna NULL
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_MARCAR_AVISO_AUMENTO`

### RN-037-A · En póliza de desempleo se copia la marca y se consulta el último siniestro de desempleo

`calculo` · `directa` · confianza alta · F5

**Descripción:** Póliza de desempleo (GGM 29/01/2018): SNA_MARCA_POLIZA copia :MARCA_POLIZA. Se consulta la fecha del último siniestro de desempleo de la solicitud.
**Por qué se clasificó así:** SNA_MARCA_POLIZA = MARCA_POLIZA y fecha del último siniestro de desempleo.

**Condición en la forma:**
```sql
:SNA_MARCA_POLIZA := :MARCA_POLIZA; V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD)
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO`

### RN-037-B · El aviso opera en desempleo solo con carencia cumplida y más de 6 meses del previo

`calculo` · `directa` · confianza alta · F5

**Descripción:** SNA_MARCA_OPERA_SNSTRO = 'S' solo si la póliza es de desempleo, el período de carencia es 'SI' y no hay siniestro de desempleo previo o han pasado más de 6 meses (redondeados) entre la fecha de aviso y el previo. En cualquier otro caso 'N'.
**Por qué se clasificó así:** SNA_MARCA_OPERA_SNSTRO='S' con póliza 'D', carencia 'SI' y más de 6 meses redondeados. El ROUND puede dejar 6,4 meses fuera.

**Condición en la forma:**
```sql
:SNA_MARCA_POLIZA = 'D' AND :PRDO_CARENCIA = 'SI' AND (V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6) -> 'S' ELSE 'N'
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO`

### RN-NEW-41 · El aviso hereda la solicitud, la fecha de mora y la fecha de aviso de la deuda

`calculo` · `directa` · confianza alta · F5

**Descripción:** El aviso hereda la solicitud, la fecha de siniestro (fecha de mora) y la fecha de estado (fecha de aviso) de DVA/SNA.
**Por qué se clasificó así:** El aviso hereda solicitud, fecha de siniestro (mora) y fecha de estado (aviso).

**Condición en la forma:**
```sql
:SNA_NMRO_ITEM := :DVA_NMRO_SLCTUD; :SNA_FCHA_SNSTRO := :DVA_FCHA_MRA; :SNA_FCHA_ESTDO := :SNA_FCHA_AVSO
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AVISO`

### RN-NEW-42 · El aviso hereda número, clase y ramo de la póliza de la deuda cuando esta la tiene

`calculo` · `directa` · confianza alta · F5

**Descripción:** Si la deuda tiene póliza, el aviso hereda número, clase y ramo de la póliza de DVA al insertar.
**Por qué se clasificó así:** El aviso hereda póliza, clase y ramo de la deuda.

**Condición en la forma:**
```sql
:DVA_NMRO_PLZA IS NOT NULL -> :SNA_NMRO_PLZA := :DVA_NMRO_PLZA; :SNA_CLSE_PLZA := :DVA_CLSE_PLZA; :SNA_RAM_CDGO := :DVA_RAM_CDGO
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AVISO`

### RN-NEW-43 · El certificado del aviso se obtiene buscando por póliza, clase y ramo

`integracion` · `directa` · confianza alta · F5

**Descripción:** El número de certificado del aviso se obtiene con BUSCAR_CERTIFICADO(póliza, clase, ramo, OUT certificado). Código fuente no visible.
**Por qué se clasificó así:** Certificado con BUSCAR_CERTIFICADO; código no visible.

**Condición en la forma:**
```sql
BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO); :SNA_NMRO_CRTFCDO := CERTIFICADO
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_AUDITORIA_AVISO`

### RN-NEW-44 · El alta del aviso registra usuario y fecha del sistema, sin fecha de último pago

`auditoria` · `adaptada` · confianza alta · F5

**Descripción:** Auditoría del alta del aviso: usuario del parámetro y fecha de sistema. Fecha de último pago queda NULL.
**En la API:** Auditoría del alta: SNA_USRIO = usuario recibido como parámetro de entrada (p_usuario), SNA_FCHA_MDFCCION = SYSDATE, fecha de último pago NULL.
**Por qué se clasificó así:** El usuario viene de P_CODIGO_USUARIO de la forma; pasa a parámetro de la API.

**Condición en la forma:**
```sql
:SNA_USRIO := :parameter.p_codigo_usuario; :SNA_FCHA_MDFCCION := SYSDATE; :SNA_FCHA_ULTMO_PGO := null
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_AUDITORIA_AVISO`

### RN-NEW-45 · Al crear el aviso el tipo e identificación del cobrador quedan vacíos

`calculo` · `directa` · confianza alta · F5

**Descripción:** Al alta, el tipo e identificación del cobrador del aviso quedan en NULL.
**Por qué se clasificó así:** Tipo e identificación del cobrador quedan NULL en el alta.

**Condición en la forma:**
```sql
:SNA_TPOID_CBRDOR := NULL; :SNA_NMROID_CBRDOR := NULL
```

**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AVISO`

### RN-269-A · Al crear una deuda las fechas de desocupación, pago y cartas quedan vacías y sin reportar

`estado` · `directa` · confianza alta · F5

**Descripción:** Valores por defecto al insertar DVA: fecha de desocupación, último pago y cartas 1 y 2 en NULL; DVA_RPRTDO_CBRNZA = 'N'.
**Por qué se clasificó así:** Defaults de la deuda: desocupación, último pago y cartas NULL; reportado a cobranza 'N'.

**Condición en la forma:**
```sql
:DVA_FCHA_DSCPCION := null; :DVA_RPRTDO_CBRNZA := 'N'; :DVA_FCHA_ULTMO_PGO := null; :DVA_FCHA_CRTA1 := NULL; :DVA_FCHA_CRTA2 := NULL
```

**Origen en la forma:** PRE-INSERT (DVA) · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_PREPARAR_DATOS_DEUDA`

### RN-269-B · El alta de una deuda registra el usuario y la fecha del sistema

`auditoria` · `adaptada` · confianza alta · F5

**Descripción:** Auditoría del alta de DVA: usuario del parámetro y fecha del sistema.
**En la API:** Auditoría del alta de la deuda: DVA_USRIO = usuario recibido como parámetro de entrada; DVA_FCHA_MDFCCION = SYSDATE.
**Por qué se clasificó así:** El usuario viene de P_CODIGO_USUARIO de la forma (valor por defecto con PII enmascarado); pasa a parámetro.

**Condición en la forma:**
```sql
:DVA_USRIO := :parameter.p_codigo_usuario; :DVA_FCHA_MDFCCION := SYSDATE
```

**Origen en la forma:** PRE-INSERT (DVA) · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_PREPARAR_DATOS_DEUDA`

### RN-NEW-46 · Un error al crear el aviso se informa con prefijo y cancela el guardado

`validacion_campo` · `adaptada` · confianza alta · F5

**Descripción:** Cualquier error no manejado en el PRE-INSERT de SNA se informa con el prefijo del trigger y cancela el guardado.
**En la API:** Cualquier error al insertar el aviso deshace la transacción y devuelve error genérico; el SQLERRM solo se registra internamente.
**Por qué se clasificó así:** Manejador genérico de PRE-INSERT.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN mostrar_mensaje('Error en pre-insert SNA  '||sqlerrm,'e',true)
```

**Mensaje al usuario:** Error en pre-insert SNA  ||SQLERRM
**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AVISO`

### RN-041 · Borrar un aviso lo pasa a estado de siniestro 06 y estado de pago 02, sin eliminarlo

`persistencia` · `directa` · confianza alta · F5

**Descripción:** El borrado de un aviso SNA es lógico: ON-DELETE reemplaza el DELETE por un UPDATE a estado de siniestro '06' y estado de pago '02' (H-24).
**Por qué se clasificó así:** DA-12 (H-24): el aviso se anula (UPDATE estado '06' y pago '02'), no se borra; borrar un concepto de valor sí borra la fila. Son dos operaciones distintas del paquete.

**Condición en la forma:**
```sql
UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO = '06', SNA_ESTDO_PGO = '02' WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
```

**Origen en la forma:** ON-DELETE (SNA) · `fmt:L3741-L3745`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_ANULAR_AVISO_Y_DEUDA`

### RN-234-A · Al anular, el aviso pasa a siniestro en estado 06 y pago en estado 02

`persistencia` · `directa` · confianza alta · F5

**Descripción:** Anulación en cascada, paso 1: el aviso pasa a estado de siniestro '06' y de pago '02'. Si no actualiza fila o falla, se detiene.
**Por qué se clasificó así:** Anulación paso 1: aviso a estado '06' y pago '02'; sin fila actualizada, error.

**Condición en la forma:**
```sql
UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO='06', SNA_ESTDO_PGO='02' WHERE SNA_NMRO_ITEM=SOLICITUD AND SNA_NMRO_SNSTRO=SINIESTRO AND SNA_NMRO_PLZA=POLIZA AND SNA_RAM_CDGO=RAMO; IF SQL%NOTFOUND
```

**Mensaje al usuario:** Error al anular el siniestro
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_ANULAR_AVISO_Y_DEUDA`
**Preguntas abiertas:** D-08: Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIES

### RN-234-B · Al anular, la deuda vigente queda en estado 04 con usuario y fecha de modificación

`persistencia` · `directa` · confianza alta · F5

**Descripción:** Anulación en cascada, paso 2: la deuda queda con DVA_ESTDO '04', usuario y fecha de modificación. SQL%NOTFOUND se evalúa tras el bloque y cancela.
**Por qué se clasificó así:** Anulación paso 2: deuda a DVA_ESTDO '04' con usuario y fecha.

**Condición en la forma:**
```sql
UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_ESTDO='04', DVA_USRIO=USUARIO, DVA_FCHA_MDFCCION=SYSDATE WHERE DVA_NMRO_SLCTUD=SOLICITUD AND DVA_FCHA_MRA=FECHA_MORA; IF SQL%NOTFOUND
```

**Mensaje al usuario:** Error al anular la deuda
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ANULAR_AVISO_Y_DEUDA`

### RN-234-C · Al anular, el caso de cobranza pasa a estado 03 con usuario y fecha de modificación

`persistencia` · `directa` · confianza alta · F5

**Descripción:** Anulación en cascada, paso 3: el caso de cobranza pasa a CSC_ESTDO_CBRANZA '03' con usuario y fecha. Solo se ejecuta si el paso de la deuda actualizó filas.
**Por qué se clasificó así:** Anulación paso 3: caso de cobranza a '03'.

**Condición en la forma:**
```sql
UPDATE CASOS_CBRNZA SET CSC_ESTDO_CBRANZA='03', CSC_USRIO=USUARIO, CSC_FCHA_MDFCCION=SYSDATE WHERE CSC_NMRO_SLCTUD=SOLICITUD AND CSC_FCHA_MRA=FECHA_MORA; IF SQL%NOTFOUND
```

**Mensaje al usuario:** Error al anular el caso en cobranza
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `CASOS_CBRNZA`
**Se implementa en:** `PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES`

### RN-234-D · Al anular, las liquidaciones del siniestro pasan a estado 02 con usuario y fecha

`persistencia` · `directa` · confianza alta · F5

**Descripción:** Anulación en cascada, paso 4: las liquidaciones del siniestro pasan a LQT_ESTDO_LQDCION '02' con usuario y fecha. Solo falla por excepción; no valida SQL%NOTFOUND.
**Por qué se clasificó así:** Anulación paso 4: liquidaciones a '02'; no valida SQL%NOTFOUND.

**Condición en la forma:**
```sql
UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION='02', LQT_USER=USUARIO, LQT_FCHA_MDFCCION=SYSDATE WHERE LQT_NMRO_SLCTUD=SOLICITUD AND LQT_FCHA_MRA=FECHA_MORA AND LQT_NMRO_SNSTRO=SINIESTRO AND LQT_RAM_CDGO=RAMO
```

**Mensaje al usuario:** Error al anular las liquidaciones
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `LQDCNES_DTLLE`
**Se implementa en:** `PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES`

### RN-047 · La anulación se propaga en orden y se corta si la deuda o la cobranza no cambian

`estado` · `directa` · confianza alta · F5

**Descripción:** La propagación es secuencial y condicionada: aviso, deuda, caso de cobranza y liquidaciones. Si la deuda o el caso de cobranza no actualizan filas, se corta con error y no se siguen los pasos posteriores. Los UPDATE previos no se deshacen (rollback de sesión).
**Por qué se clasificó así:** Propagación secuencial y condicionada de la anulación. Hallazgo: los UPDATE previos no se deshacen ante un corte; decisión de la persona.

**Condición en la forma:**
```sql
IF ESTADO_SINIESTRO = '02' ... ELSE UPDATE AVSOS_SNSTROS; UPDATE DDAS_VGNTES_ARRNDMNTOS; IF SQL%NOTFOUND ... ELSE UPDATE CASOS_CBRNZA; IF SQL%NOTFOUND ... ELSE UPDATE LQDCNES_DTLLE
```

**Mensaje al usuario:** Error al anular el siniestro / Error al anular la deuda / Error al anular el caso en cobranza / Error al anular las liquidaciones
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `AVSOS_SNSTROS`, `DDAS_VGNTES_ARRNDMNTOS`, `CASOS_CBRNZA`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES`

### RN-NEW-50 · Al insertar un aviso se guardan los arrendatarios y un fallo detiene el guardado

`integracion` · `directa` · confianza alta · F5

**Descripción:** Al insertar un aviso, SNA POST-INSERT invoca GUARDAR_ARRENDATARIOS; cualquier excepción detiene el guardado con el mensaje de error y el SQLERRM.
**Por qué se clasificó así:** Tras insertar el aviso se ejecuta GUARDAR_ARRENDATARIOS; cualquier excepción detiene (H-22: en la forma ocurre antes de las validaciones de la deuda; en la API van antes).

**Condición en la forma:**
```sql
BEGIN GUARDAR_ARRENDATARIOS; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR GUARDANDO ARRENDATARIO '||SQLERRM,'e',true)
```

**Mensaje al usuario:** ERROR GUARDANDO ARRENDATARIO ||SQLERRM
**Origen en la forma:** POST-INSERT (SNA) · `fmt:L3749-L3770`
**Tablas:** `DDAS_ARRNDTRIOS`
**Se implementa en:** `PRC_ASOCIAR_ARRENDATARIOS_DEUDA`

### RN-NEW-51 · Al guardar un aviso nuevo se inserta el siniestro con sus valores y fechas de captura

`persistencia` · `directa` · confianza media · F5

**Descripción:** Commit implícito del bloque SNA: INSERT de un aviso nuevo. Columnas asignadas por PRE-INSERT y por captura (SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_POLIZA_SIMON).
**Por qué se clasificó así:** INSERT del aviso con todas las columnas asignadas por PRE-INSERT y captura. Confianza media.

**Condición en la forma:**
```sql
INSERT INTO AVSOS_SNSTROS (SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_VLOR_GSTOS, SNA_VLOR_SLVMNTO_RCBRO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_FCHA_ESTDO, SNA_DSCRPCION_ESTDO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR, SNA_NMROID_CBRDOR, SNA_NMRO_CRTFCDO, SNA_USRIO, SNA_FCHA_MDFCCION, SNA_FCHA_ULTMO_PGO, SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_POLIZA_SIMON)
```

**Origen en la forma:** Commit implicito del bloque SNA · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AVISO`
**Preguntas abiertas:** D-08: Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIES

### RN-NEW-52 · Un aviso registrado solo permite modificar causa, valores y fechas, no póliza ni ramo

`persistencia` · `directa` · confianza alta · F5

**Descripción:** Commit implícito del bloque SNA: UPDATE de un aviso ya registrado (el paquete permite modificarlo). Columnas actualizables según el .fmt (Update Allowed): SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION. La póliza (SNA_NMRO_PLZA, SNA_CLSE_PLZA) y el ramo (SNA_RAM_CDGO) NO son actualizables (Update Allowed = No): una vez creado el aviso no se pueden cambiar. SNA_MARCA_POLIZA, SNA_MARCA_OPERA_SNSTRO, SNA_TPO_CBRNZA, SNA_TPOID_CBRDOR y SNA_NMROID_CBRDOR también son actualizables pero no las edita el usuario; si otra regla las asigna, esa regla las escribe. Los estados y el ítem son de otras reglas.
**Por qué se clasificó así:** DA-04: el aprobador decide que el paquete permite modificar un aviso registrado. Columnas tomadas de las propiedades de los ítems del .fmt y clave de SNA_PK (SNA_NMRO_SNSTRO, SNA_RAM_CDGO) verificada en la base. Absorbe R-G1-084.

**Condición en la forma:**
```sql
UPDATE AVSOS_SNSTROS SET SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON, SNA_FCHA_MDFCCION WHERE SNA_NMRO_SNSTRO = <siniestro> AND SNA_RAM_CDGO = <ramo>
```

**Origen en la forma:** Commit implicito del bloque SNA · `doc:L2098-L2631`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_AVISO`
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

### RN-NEW-49 · Al anular el siniestro se confirma de inmediato el cambio y solo se informa el éxito

`persistencia` · `adaptada` · confianza alta · F5

**Descripción:** Tras ANULAR_SINIESTRO el botón ejecuta COMMIT inmediato, sin confirmación, y luego muestra el mensaje de éxito con tipo 'E' y FALSE (solo informa). El OUT MENSAJE nunca se consulta y se pasa :SNA_FCHA_PGO como FECHA_PAGO, que ANULAR_SINIESTRO no usa.
**En la API:** La API de anulación ejecuta ANULAR_SINIESTRO y confirma la transacción sin pedir confirmación; devuelve código de resultado exitoso con 'El siniestro ha sido anulado'. No usa FECHA_PAGO ni consulta el OUT MENSAJE.
**Por qué se clasificó así:** Hallazgo: la forma muestra el éxito con tipo 'E'. COMMIT inmediato, decisión de la persona.

**Condición en la forma:**
```sql
ANULAR_SINIESTRO(:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,:DVA_FCHA_MRA,:SNA_FCHA_PGO,:PARAMETER.P_CODIGO_USUARIO,MENSAJE); COMMIT
```

**Mensaje al usuario:** El siniestro ha sido anulado
**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.ANULAR) · `fmt:L1141-L1154`
**Se implementa en:** `PRC_ANULAR_SINIESTRO`
**Preguntas abiertas:** D-05: La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (R

## F6 (22)

### RN-051-A · Con riesgo vigente para la solicitud se abren los arrendatarios vigentes

`estado` · `directa` · confianza alta · F6

**Descripción:** Botón ARRENDATARIOS: si existe riesgo vigente en RSGOS_VGNTES para la solicitud, póliza, clase y ramo del aviso, se abre WINDOW1 y se consulta el bloque ARR_VIG (arrendatarios vigentes).
**Por qué se clasificó así:** Consulta de arrendatarios: con riesgo vigente en RSGOS_VGNTES se devuelven los vigentes (ARR_VIG); la apertura de ventana es de pantalla.

**Condición en la forma:**
```sql
SELECT RVI_NMRO_ITEM INTO ITEM FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA AND RVI_RAM_CDGO = :SNA_RAM_CDGO; ITEM IS NOT NULL
```

**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) · `fmt:L1181-L1201`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_VGNTES_NITS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_CONSULTA`

### RN-051-B · Sin riesgo vigente se abren los arrendatarios del último retiro

`estado` · `directa` · confianza alta · F6

**Descripción:** Sin riesgo vigente (NO_DATA_FOUND) se abre WINDOW2 y se consulta ARR_RET (arrendatarios del último retiro). Un TOO_MANY_ROWS no tiene manejador.
**Por qué se clasificó así:** Sin riesgo vigente se devuelven los del último retiro (ARR_RET). TOO_MANY_ROWS sin manejador.

**Condición en la forma:**
```sql
EXCEPTION WHEN NO_DATA_FOUND -> SHOW_WINDOW('WINDOW2'); GO_BLOCK('ARR_RET'); EXECUTE_QUERY
```

**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.ARRENDATARIOS) · `fmt:L1181-L1201`
**Tablas:** `RSGOS_RCBOS_NITS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_CONSULTA`

### RN-052 · Los arrendatarios retirados mostrados son los de la modificación más reciente

`estado` · `directa` · confianza alta · F6

**Descripción:** ARR_RET muestra solo la fila más reciente de RSGOS_RCBOS_NITS (máximo RRN_FCHA_MDFCCION para la misma solicitud, póliza, clase y ramo), ordenada por RRN_TPO_NIT DESC.
**Por qué se clasificó así:** ARR_RET solo con la fila más reciente de RSGOS_RCBOS_NITS, orden RRN_TPO_NIT DESC.

**Condición en la forma:**
```sql
RRN_FCHA_MDFCCION = (SELECT MAX(RRN_FCHA_MDFCCION) FROM RSGOS_RCBOS_NITS WHERE RRN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA AND RRN_RAM_CDGO = :SNA_RAM_CDGO) ORDER BY RRN_TPO_NIT DESC
```

**Origen en la forma:** WHERE / ORDER BY del bloque ARR_RET · `fmt:L1877-L1901`
**Tablas:** `RSGOS_RCBOS_NITS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_CONSULTA`

### RN-053 · Los arrendatarios vigentes y retirados son de solo consulta

`seguridad` · `directa` · confianza alta · F6

**Descripción:** ARR_RET y ARR_VIG son de solo consulta: Insert, Update y Delete Allowed = No.
**Por qué se clasificó así:** Arrendatarios retirados y vigentes son de solo consulta: la API no expone DML sobre ellos.

**Condición en la forma:**
```sql
Propiedades de bloque ARR_RET y ARR_VIG: Insert/Update/Delete Allowed = No
```

**Origen en la forma:** Propiedades de bloque ARR_RET / ARR_VIG · `fmt:L1877-L1972`
**Tablas:** `RSGOS_RCBOS_NITS`, `RSGOS_VGNTES_NITS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_CONSULTA`

### RN-NEW-53 · Al entrar a la dirección se carga la dirección de estudio de la solicitud

`integracion` · `adaptada` · confianza media · F6

**Descripción:** Al entrar al bloque DRC se carga la dirección de estudio (DI_TPO_DRCCION = 'E') de la solicitud; si no existe, informa con tipo E y FALSE.
**En la API:** Si no se informa dirección del inmueble, se consulta DIRECCIONES con tipo 'E' (estudio) de la solicitud; si no existe se devuelve la advertencia 'No se encontró dirección de estudio'.
**Por qué se clasificó así:** Precarga de pantalla (DRC) que pasa a valor por defecto de la API; confianza media.

**Condición en la forma:**
```sql
SELECT DI_DIRECCION INTO :DRC.DIRECCION FROM DIRECCIONES WHERE DI_SOLICITUD = :DVA_NMRO_SLCTUD AND DI_TPO_DRCCION = 'E'; WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** No se encontró dirección de estudio
**Origen en la forma:** WHEN-NEW-BLOCK-INSTANCE (DRC) · `fmt:L8470`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_CARGAR_DIRECCION_ESTUDIO`
**Preguntas abiertas:** D-18: Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figur

### RN-236 · Con solicitud sin seguro y estudiada la dirección del inmueble es obligatoria

`validacion_campo` · `adaptada` · confianza alta · F6

**Descripción:** Si GLOBAL.DIRECCION = 'S' (solicitud sin seguro y estudiada), la dirección del inmueble de DRC es obligatoria.
**En la API:** Si la solicitud no tiene seguro y está estudiada (hoy GLOBAL.DIRECCION='S'), la dirección del inmueble es parámetro obligatorio; si falta, rechazar con 'La dirección del inmueble no ha sido ingresada.'.
**Por qué se clasificó así:** GLOBAL.DIRECCION pasa a condición calculada por el paquete.

**Condición en la forma:**
```sql
:GLOBAL.DIRECCION = 'S' AND :DRC.DIRECCION IS NULL
```

**Mensaje al usuario:** La dirección del inmueble no ha sido ingresada.
**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_INMUEBLE`
**Decisiones del aprobador:** DA-30: correcciones del caso de éxito controlado (D-7 y D-9)

### RN-235-A · Se verifica si el arrendatario del riesgo de recibos es cliente restringido

`seguridad` · `adaptada` · confianza alta · F6

**Descripción:** Cliente restringido en la fuente de riesgo de recibos (NITS_RET): se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO por cada arrendatario antes de insertarlo en la deuda. Si ESTA = '1' se muestra el mensaje (E, FALSE) y el proceso sigue. Ante excepción se muestra MENSAJE con raise TRUE (puede ser nulo).
**En la API:** Por cada arrendatario del riesgo de recibos se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO; si ESTA='1' el resultado incluye el mensaje devuelto como advertencia y continúa.
**Por qué se clasificó así:** Hallazgo: 'E' con FALSE no bloquea; decisión pendiente de la persona. Código de módulo 'AS' y 'S' deben ser parámetro configurable.

**Condición en la forma:**
```sql
PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
```

**Mensaje al usuario:** Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor NITS_RET) · `fmt:L13097-L13527`
**Tablas:** `RSGOS_RCBOS_NITS`
**Se implementa en:** `PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE`
**Preguntas abiertas:** D-02: RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NE
**Decisiones del aprobador:** DA-47: estado "No aplica a la API" para los casos sin resultado observable en la API

### RN-235-B · Se verifica si el arrendatario del riesgo vigente es cliente restringido

`seguridad` · `adaptada` · confianza alta · F6

**Descripción:** Cliente restringido en la fuente de riesgo vigente (NITS): misma verificación que en NITS_RET, con la misma lógica de mensaje y excepción.
**En la API:** Misma verificación de cliente restringido para el riesgo vigente (NITS).
**Por qué se clasificó así:** Igual que R-G2-102.

**Condición en la forma:**
```sql
PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
```

**Mensaje al usuario:** Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor NITS) · `fmt:L13097-L13527`
**Tablas:** `RSGOS_VGNTES_NITS`
**Se implementa en:** `PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE`

### RN-235-C · Se verifica si el arrendatario aprobado es cliente restringido antes de la solicitud

`seguridad` · `adaptada` · confianza alta · F6

**Descripción:** Cliente restringido en los arrendatarios aprobados (solicitud sin seguro y estudiada). Aquí la verificación va antes de NRO_SOL. El fallback ARRNDTRIOS (C_ARRNDTRIOS) no verifica clientes restringidos.
**En la API:** Misma verificación para arrendatarios aprobados (solicitud sin seguro y estudiada). El fallback ARRNDTRIOS no verifica restringidos.
**Por qué se clasificó así:** Igual que R-G2-102; el fallback sin verificación es un hallazgo.

**Condición en la forma:**
```sql
PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
```

**Mensaje al usuario:** Mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO (MENSAJE)
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS) · `fmt:L13097-L13527`
**Tablas:** `ARRENDATARIOS_APROBADOS`
**Se implementa en:** `PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE`

### RN-237-A · Para el arrendatario principal se toma la ciudad principal como código Codazzi

`integracion` · `directa` · confianza alta · F6

**Descripción:** Para el primer arrendatario principal ('P') se lee la ciudad principal en PRMTROS (módulo '6', código '3', sucursal y compañía del parámetro) y se toma RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) como código Codazzi. Si falla la lectura, se detiene.
**Por qué se clasificó así:** Para el primer arrendatario 'P', ciudad principal de PRMTROS (módulo '6', código '3', sucursal y compañía de parámetros: configurables); COD_CODAZZI = RTRIM(SUBSTR(...,1,6)).

**Condición en la forma:**
```sql
SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA; EXCEPTION WHEN OTHERS
```

**Mensaje al usuario:** No Se Encontro el Parametro de Ciudad Principal
**Origen en la forma:** GUARDAR_ARRENDATARIOS (TPO_NIT = 'P') · `fmt:L13097-L13527`
**Tablas:** `PRMTROS`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`

### RN-237-B · Para el inquilino se toma la ciudad principal completa como código Codazzi

`integracion` · `directa` · confianza alta · F6

**Descripción:** Para el primer inquilino ('I') la misma lectura de ciudad principal pero sin RTRIM ni SUBSTR: COD_CODAZZI recibe PAR_RFRNCIA completo.
**Por qué se clasificó así:** Para el primer inquilino 'I', COD_CODAZZI = PAR_RFRNCIA completo (sin RTRIM ni SUBSTR). Hallazgo: difiere de R-G2-106; decisión de la persona.

**Condición en la forma:**
```sql
SELECT PAR_RFRNCIA INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA; EXCEPTION WHEN OTHERS
```

**Mensaje al usuario:** No Se Encontro el Parametro de Ciudad Principal
**Origen en la forma:** GUARDAR_ARRENDATARIOS (TPO_NIT = 'I') · `fmt:L13097-L13527`
**Tablas:** `PRMTROS`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`

### RN-238-A · El primer arrendatario principal genera la dirección de riesgo de la solicitud

`persistencia` · `directa` · confianza alta · F6

**Descripción:** Solo el primer arrendatario principal ('P', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo (tipo 'R') con la dirección de DRC; después PRINCIPAL := 'S'. Un duplicado se ignora; si no inserta fila, falla.
**Por qué se clasificó así:** El primer principal 'P' inserta la dirección de riesgo (tipo 'R') en DIRECCIONES; duplicado ignorado.

**Condición en la forma:**
```sql
IF TPO_NIT = 'P' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION, DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA) VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, NULL, NULL, null, null); WHEN DUP_VAL_ON_INDEX THEN NULL
```

**Mensaje al usuario:** No insertó la dirección de riesgo
**Origen en la forma:** GUARDAR_ARRENDATARIOS (TPO_NIT = 'P') · `fmt:L13097-L13527`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`

### RN-238-B · Sin principal, el primer inquilino genera la dirección de riesgo de la solicitud

`persistencia` · `directa` · confianza alta · F6

**Descripción:** Si no hay principal, el primer inquilino ('I', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo, con INSERT posicional sin lista de columnas; luego PRINCIPAL := 'S'.
**Por qué se clasificó así:** Sin principal, el primer inquilino 'I' inserta la dirección de riesgo; INSERT posicional sin lista de columnas (hallazgo).

**Condición en la forma:**
```sql
ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, NULL, NULL, null, null)
```

**Mensaje al usuario:** No insertó la dirección de riesgo
**Origen en la forma:** GUARDAR_ARRENDATARIOS (TPO_NIT = 'I') · `fmt:L13097-L13527`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`

### RN-239-A · Sin arrendatarios en otras fuentes se toman los registrados en la solicitud

`estado` · `directa` · confianza alta · F6

**Descripción:** Fallback: si INSERTO = 0 tras todas las fuentes, se insertan en DDAS_ARRNDTRIOS los arrendatarios de ARRNDTRIOS por ARR_SES_NMRO = SNA_NMRO_ITEM. También se llega aquí cuando las fuentes anteriores tuvieron filas pero todas fallaron antes de INSERTO := 1.
**Por qué se clasificó así:** Fallback: sin inserciones previas, se insertan en DDAS_ARRNDTRIOS los de ARRNDTRIOS.

**Condición en la forma:**
```sql
IF INSERTO = 0 THEN OPEN C_ARRNDTRIOS ... INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO)
```

**Mensaje al usuario:** Error insertanto los arrendatarios a la deuda / Error1. Insertando los arrendatarios a la deuda ||SQLERRM
**Origen en la forma:** GUARDAR_ARRENDATARIOS (C_ARRNDTRIOS) · `fmt:L13097-L13527`
**Tablas:** `ARRNDTRIOS`, `DDAS_ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_FALLBACK`

### RN-239-B · El siniestro no se graba si la deuda queda sin arrendatarios asociados

`validacion_campo` · `directa` · confianza alta · F6

**Descripción:** Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS para la solicitud y fecha de mora; si no, el siniestro no puede grabarse. Si la consulta del conteo falla, se informa otro error.
**Por qué se clasificó así:** Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS; si no, no se graba el siniestro.

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO NUMERO FROM DDAS_ARRNDTRIOS WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND DAR_FCHA_MRA = :SNA_FCHA_SNSTRO; IF NVL(NUMERO,0) = 0
```

**Mensaje al usuario:** No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue.
**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `DDAS_ARRNDTRIOS`
**Se implementa en:** `PRC_ASOCIAR_ARRENDATARIOS_DEUDA`

### RN-240-A · Se pide la solicitud a archivo con riesgo de recibos si hay número de solicitud

`integracion` · `directa` · confianza alta · F6

**Descripción:** Petición de la solicitud a archivo (área '14') en el tramo de riesgo de recibos (NITS_RET): solo si NMRO_SOL no es nulo. Un duplicado se ignora; otro error detiene con el mensaje sin prefijo.
**Por qué se clasificó así:** Petición a archivo (área '14', constante configurable) en SLCTDES_ENVIAR_AREAS en el tramo de riesgo de recibos; solo si NMRO_SOL no es nulo.

**Condición en la forma:**
```sql
INSERT INTO SLCTDES_ENVIAR_AREAS (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION) VALUES ('14', :PARAMETER.P_CODIGO_COMPAÑIA, NMRO_SOL, :PARAMETER.P_CODIGO_USUARIO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE); WHEN DUP_VAL_ON_INDEX THEN NULL
```

**Mensaje al usuario:** Error al hacer la petición de la solicitud a archivo.||SQLERRM
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor NITS_RET) · `fmt:L13097-L13527`
**Tablas:** `SLCTDES_ENVIAR_AREAS`
**Se implementa en:** `PRC_SOLICITAR_ARCHIVO_SOLICITUD`

### RN-240-B · Se pide la solicitud a archivo con riesgo vigente si hay número de solicitud

`integracion` · `directa` · confianza alta · F6

**Descripción:** Petición a archivo (área '14') en el tramo de riesgo vigente (NITS): solo si NMRO_SOL no es nulo; duplicado ignorado; otro error con prefijo '1'.
**Por qué se clasificó así:** Petición a archivo en el tramo de riesgo vigente; solo si NMRO_SOL no es nulo.

**Condición en la forma:**
```sql
INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
```

**Mensaje al usuario:** 1Error al hacer la petición de la solicitud a archivo.||SQLERRM
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor NITS) · `fmt:L13097-L13527`
**Tablas:** `SLCTDES_ENVIAR_AREAS`
**Se implementa en:** `PRC_SOLICITAR_ARCHIVO_SOLICITUD`

### RN-240-C · Se pide la solicitud a archivo con arrendatarios aprobados sin validar el número

`integracion` · `directa` · confianza alta · F6

**Descripción:** Petición a archivo (área '14') en el tramo de arrendatarios aprobados: se inserta sin comprobar que NMRO_SOL no sea nulo; duplicado ignorado; otro error con prefijo '2'.
**Por qué se clasificó así:** Petición a archivo en el tramo de aprobados. Hallazgo: se inserta sin comprobar NMRO_SOL nulo; decisión de la persona.

**Condición en la forma:**
```sql
INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
```

**Mensaje al usuario:** 2Error al hacer la petición de la solicitud a archivo.||SQLERRM
**Origen en la forma:** GUARDAR_ARRENDATARIOS (cursor ARRENDATARIOS) · `fmt:L13097-L13527`
**Tablas:** `SLCTDES_ENVIAR_AREAS`
**Se implementa en:** `PRC_SOLICITAR_ARCHIVO_SOLICITUD`

### RN-NEW-54 · Los errores al hallar la solicitud del arrendatario se informan según la fuente

`validacion_campo` · `directa` · confianza alta · F6

**Descripción:** Errores al resolver el número de solicitud del arrendatario con NRO_SOL, según el tramo: NITS_RET '11Error consultando el último número radicado...', NITS 'Error consultando el último número radicado2', ARRENDATARIOS 'Error consultando el último número radicado1'. Todos con raise TRUE.
**Por qué se clasificó así:** Error al resolver el número de solicitud con NRO_SOL es bloqueante; los textos difieren por tramo (hallazgo cosmético).

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS en NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM)
```

**Mensaje al usuario:** 11Error consultando el último número radicado...||sqlerrm / Error consultando el último número radicado2||sqlerrm / Error consultando el último número radicado1||sqlerrm
**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `ARRNDTRIOS`
**Se implementa en:** `PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO`

### RN-NEW-55 · Cada arrendatario obtenido se asocia a la deuda con sus datos de póliza

`persistencia` · `directa` · confianza alta · F6

**Descripción:** Cada arrendatario obtenido de riesgo de recibos, riesgo vigente, aprobados o ARRNDTRIOS se asocia a la deuda con INSERT posicional en DDAS_ARRNDTRIOS (solicitud, fecha de siniestro, tipo NIT, tipo y número de identificación, póliza, clase, ramo). Si falla o no inserta fila se detiene.
**Por qué se clasificó así:** Asociación de cada arrendatario a la deuda con INSERT posicional en DDAS_ARRNDTRIOS; error o sin fila detiene.

**Condición en la forma:**
```sql
INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO); INSERTO := 1; IF SQL%NOTFOUND
```

**Mensaje al usuario:** Error asociando los arrendatarios === a la deuda / Error asociando los arrendatarios +++ a la deuda||SQLERRM / error asociando los arrendatarios a la deuda / error asociando los arrendatarios a la deuda||SQLERRM / error asociando los arrendatarios === a la deuda / error asociando los arrendatarios +++ a la deuda||SQLERRM
**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `DDAS_ARRNDTRIOS`
**Se implementa en:** `PRC_ASOCIAR_ARRENDATARIOS_DEUDA`

### RN-NEW-56 · Los arrendatarios se buscan por prioridad: riesgo vigente, recibos, aprobados y registrados

`estado` · `adaptada` · confianza alta · F6

**Descripción:** Prioridad de fuentes de arrendatarios: primero riesgo vigente (RSGOS_VGNTES_NITS); si el cursor no trae filas y INSERTO = 0, riesgo de recibos del certificado más reciente (RSGOS_RCBOS_NITS con CRTFCDOS por MAX(CER_FCHA_DSDE_ACTUAL)); luego, con GLOBAL.DIRECCION = 'S', ARRENDATARIOS_APROBADOS por ARR_SES_NMRO; por último ARRNDTRIOS.
**En la API:** Prioridad de fuentes de arrendatarios: riesgo vigente, riesgo de recibos del certificado más reciente, aprobados (si la solicitud no tiene seguro y está estudiada), y por último ARRNDTRIOS.
**Por qué se clasificó así:** Depende de GLOBAL.DIRECCION; pasa a condición calculada.

**Condición en la forma:**
```sql
OPEN NITS; IF NITS%NOTFOUND AND INSERTO = 0 THEN OPEN NITS_RET; IF :GLOBAL.DIRECCION = 'S' ... OPEN ARRENDATARIOS; IF INSERTO = 0 ... OPEN C_ARRNDTRIOS
```

**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `RSGOS_VGNTES_NITS`, `RSGOS_RCBOS_NITS`, `CRTFCDOS`, `ARRENDATARIOS_APROBADOS`, `ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIOS_FUENTES`

### RN-NEW-57 · La solicitud del arrendatario se busca según sea o no la principal del siniestro

`calculo` · `directa` · confianza alta · F6

**Descripción:** NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS: si la solicitud del siniestro no es su propia principal (PRINCIPAL != SES) busca con ARR_SES_NMRO = principal y ARR_ESTDO = 'A'; si es la misma, con ARR_SES_NMRO = SES y ARR_ESTDO = 'V'. Si no halla, informa (I, FALSE) y devuelve NULL. Con principal nula, PRINCIPAL != SES es desconocido y cae al ELSE.
**Por qué se clasificó así:** NRO_SOL resuelve la solicitud del arrendatario con ARR_ESTDO 'A' o 'V' según principal; si no halla, advierte y devuelve NULL (hallazgo con principal nula).

**Condición en la forma:**
```sql
SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES; IF PRINCIPAL != SES ... ARR_ESTDO = 'A' ELSE ... arr_estdo = 'V'
```

**Mensaje al usuario:** No encontro arrendatario principal / No encontro arrendatario cuando son diferentes / No encontro arrendatario cuando son iguales
**Origen en la forma:** NRO_SOL · `fmt:L13574-L13617`
**Tablas:** `ARRNDTRIOS`
**Se implementa en:** `PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO`

## F8 (3)

### RN-067 · No se puede desocupar un inmueble que ya está desocupado

`estado` · `adaptada` · confianza alta · F8

**Descripción:** No se puede desocupar un inmueble ya desocupado; solo informa (I, FALSE) y no abre IDSCPCION.
**En la API:** Si DVA_FCHA_DSCPCION no es nula, rechazar la desocupación con 'El Inmueble Ya Fue Desocupado'.
**Por qué se clasificó así:** Mensaje 'I' con FALSE y no abre IDSCPCION; en la API pasa a rechazo o advertencia, decisión de la persona.

**Condición en la forma:**
```sql
:DVA_FCHA_DSCPCION IS NOT NULL
```

**Mensaje al usuario:** El Inmueble Ya Fue Desocupado 
**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) · `fmt:L1351-L1403`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_VALIDAR_DESOCUPACION`

### RN-068 · Desocupar un inmueble exige que el usuario tenga permiso sobre la desocupación

`seguridad` · `adaptada` · confianza alta · F8

**Descripción:** El botón DESOCUPA exige permiso sobre la forma IDSCPCION. Sin permiso se restaura el encabezado, el foco va a DVA_NMRO_SLCTUD y se detiene.
**En la API:** Si FUN_PERMISO_USUARIO(usuario de entrada,'IDSCPCION') devuelve 'N', rechazar con 'No existe permiso asignados para esta opción'.
**Por qué se clasificó así:** Usuario viene de P_CODIGO_USUARIO (parámetro de la API); nombre de forma 'IDSCPCION' embebido.

**Condición en la forma:**
```sql
PERMISO := FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO,'IDSCPCION'); PERMISO = 'N'
```

**Mensaje al usuario:** No existe permiso asignados para esta opción
**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) · `fmt:L1351-L1403`
**Se implementa en:** `PRC_VALIDAR_DESOCUPACION`

### RN-069 · Los amparos 02, 03, 04 y 05 exigen que el inmueble esté desocupado

`precondicion` · `directa` · confianza alta · F8

**Descripción:** Los amparos 02, 03, 04 y 05 exigen inmueble desocupado. Además, al validarlos GLOBAL.ADICIONALES pasa a 'S'. Después se llama PR_TIPO_DE_PRIMA.
**Por qué se clasificó así:** Amparos '02' a '05' exigen inmueble desocupado (DVA_FCHA_DSCPCION no nula). Cubre también R-G3-005.

**Condición en la forma:**
```sql
:AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL
```

**Mensaje al usuario:** El Inmueble debe estar Desocupado para Recibir este Amparo
**Origen en la forma:** WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) · `fmt:L5821-L5845`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_VALIDAR_AMPARO_ADICIONAL`

## F9 (17)

### RN-081 · Si el amparo no llegó por lista de valores, se valida que exista y se avisa si no

`validacion_campo` · `directa` · confianza alta · F9

**Descripción:** Al validar AMS_CDGO_AMPRO, si la descripcion del amparo (DSP_APR_DSCRPCION) no fue traida por la LOV, se valida que el amparo exista invocando CGFK$CHK_AMS_AMS_APR_FK; NO_DATA_FOUND levanta error. Otras excepciones van a CGTE$OTHER_EXCEPTIONS.
**Por qué se clasificó así:** El código de amparo debe existir en AMPROS_PRDCTO; si no, error.

**Condición en la forma:**
```sql
IF :AMS.DSP_APR_DSCRPCION IS NULL THEN CGFK$CHK_AMS_AMS_APR_FK(TRUE); EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** EL Codigo de Amparo no Existe
**Origen en la forma:** WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) · `fmt:L5821-L5845`
**Tablas:** `AMPROS_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_AMPARO_ENTRADA`

### RN-263-A · Los amparos 02 y 03 se rechazan por no estar vigentes para generar siniestro

`validacion_campo` · `directa` · confianza alta · F9

**Descripción:** CGFK$CHK_AMS_AMS_APR_FK rechaza los amparos '02' y '03' como no vigentes para generar siniestro. Solo se ejecuta desde WVI cuando DSP_APR_DSCRPCION esta vacio y desde POST-QUERY, por lo que un '02'/'03' elegido por LOV no pasa por este rechazo en WVI (asimetria inferida del flujo). Dentro de la unidad el mensaje usa MOSTRAR_MENSAJE con raise TRUE.
**Por qué se clasificó así:** Amparos '02' y '03' no están vigentes para generar siniestro. Hallazgo: asimetría de la forma (solo se ejecuta si DSP_APR_DSCRPCION está vacío); decisión de la persona.

**Condición en la forma:**
```sql
IF :AMS.AMS_CDGO_AMPRO IN ('02','03') THEN MOSTRAR_MENSAJE('Este amparo no se encuentra vigente para generar siniestro','E',TRUE)
```

**Mensaje al usuario:** Este amparo no se encuentra vigente para generar siniestro
**Origen en la forma:** CGFK$CHK_AMS_AMS_APR_FK · `fmt:L9360-L9396`
**Se implementa en:** `PRC_VALIDAR_AMPARO_ENTRADA`
**Decisiones del aprobador:** DA-34: el alta con conceptos digitados fija y valida el amparo (D-14)

### RN-263-B · Un amparo distinto de 02 y 03 debe existir vigente en el producto o se limpia y se rechaza

`validacion_campo` · `directa` · confianza alta · F9

**Descripción:** Para amparos distintos de '02'/'03' se busca el amparo en AMPROS_PRDCTO por codigo de amparo, ramo del amparo y APR_ESTDO_AMPRO = 'V' (vigente). Si existe se cargan DSP_APR_TPO_AMPRO, DSP_APR_DSCRPCION y TPO_AMPRO; si no existe se limpia AMS_CDGO_AMPRO y se levanta error. Nota: la tabla de estados vigentes 'V' filtra, a diferencia de la LOV (H-25).
**Por qué se clasificó así:** Amparo debe existir en AMPROS_PRDCTO con APR_ESTDO_AMPRO='V'; H-25: la LOV no filtra por estado.

**Condición en la forma:**
```sql
SELECT APR_TPO_AMPRO, APR_DSCRPCION, APR_TPO_AMPRO FROM AMPROS_PRDCTO WHERE APR_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND APR_RAM_CDGO = :AMS.AMS_RAM_CDGO AND APR_ESTDO_AMPRO = 'V'; IF C%NOTFOUND THEN :AMS.AMS_CDGO_AMPRO := NULL; MOSTRAR_MENSAJE('El Amparo no Existe','E',TRUE)
```

**Mensaje al usuario:** El Amparo no Existe
**Origen en la forma:** CGFK$CHK_AMS_AMS_APR_FK · `fmt:L9360-L9396`
**Tablas:** `AMPROS_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_AMPARO_ENTRADA`
**Decisiones del aprobador:** DA-34: el alta con conceptos digitados fija y valida el amparo (D-14)

### RN-082 · Los amparos adicionales 02 a 05 marcan la sesión con adicionales y cambian el cálculo de fechas

`estado` · `adaptada` · confianza alta · F9

**Descripción:** Los amparos adicionales '02','03','04','05' marcan GLOBAL.ADICIONALES := 'S' (cambia el modo de calculo de fechas y evita la carga automatica de riesgos). GLOBAL.ADICIONALES solo vuelve a 'N' en WHEN-NEW-FORM-INSTANCE, por lo que se mantiene el resto de la sesion.
**En la API:** Un amparo es adicional si su código está en '02'..'05'; el paquete lo deduce del amparo recibido (no existe GLOBAL.ADICIONALES) y omite la carga automática de riesgos.
**Por qué se clasificó así:** GLOBAL.ADICIONALES pasa a valor calculado.

**Condición en la forma:**
```sql
IF :AMS_CDGO_AMPRO IN ('02','03','04','05') THEN :GLOBAL.ADICIONALES := 'S'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) · `fmt:L5821-L5845`
**Se implementa en:** `FUN_ES_AMPARO_ADICIONAL`

### RN-107-A · No se borra un amparo que tenga valores de siniestro asociados

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Al borrar un amparo (ORA-02292 con codigo de forma 40510) la FK VSN_AMS_FK impide el borrado si existen valores siniestros hijos. Mensaje con raise TRUE.
**En la API:** No se borra el amparo si existen valores de siniestro (VSN_AMS_FK); mensaje 'No Puede borrar Amparos Siniestros mientras existan Valores Siniestros'.
**Por qué se clasificó así:** Mapeo de ORA-02292; coincide en efecto con R-G2-019.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'VSN_AMS_FK'
```

**Mensaje al usuario:** No Puede borrar Amparos Siniestros mientras existan Valores Siniestros
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `VLRES_SNSTROS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AMPARO_HIJOS`

### RN-107-B · No se borra un amparo que tenga pagos efectuados asociados

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Al borrar un amparo (ORA-02292, codigo 40510) la FK VPE_AMS_FK impide el borrado si existen valores pagos efectuados. El mensaje conserva un espacio final.
**En la API:** No se borra el amparo si existen valores pagos efectuados (VPE_AMS_FK).
**Por qué se clasificó así:** Mapeo de ORA-02292.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'VPE_AMS_FK'
```

**Mensaje al usuario:** No Puede borrar Amparos Siniestros mientras existan Valores Pagos Efectuados 
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `VLRES_PGO_EFCTDOS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AMPARO_HIJOS`

### RN-107-C · No se borra un amparo que tenga deudas asociadas

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Al borrar un amparo (ORA-02292, codigo 40510) la FK VLD_AMS_FK impide el borrado si existen valores deudas. El mensaje conserva un espacio final.
**En la API:** No se borra el amparo si existen valores deudas (VLD_AMS_FK).
**Por qué se clasificó así:** Mapeo de ORA-02292.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'VLD_AMS_FK'
```

**Mensaje al usuario:** No Puede borrar Amparos Siniestros mientras existan Valores Deudas 
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `VLRES_DDAS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AMPARO_HIJOS`

### RN-107-D · No se borra un amparo que tenga valores ajustados asociados

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Al borrar un amparo (ORA-02292, codigo 40510) la FK VAJ_AMS_FK impide el borrado si existen valores ajustados. El mensaje conserva un espacio final.
**En la API:** No se borra el amparo si existen valores ajustados (VAJ_AMS_FK).
**Por qué se clasificó así:** Mapeo de ORA-02292.

**Condición en la forma:**
```sql
server_err = 2292 AND err_code = 40510 AND constraint_name = 'VAJ_AMS_FK'
```

**Mensaje al usuario:** No Puede borrar Amparos Siniestros mientras existan Valores Ajustados 
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `VLRES_AJSTDOS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_MAPEAR_FK_AMPARO_HIJOS`

### RN-100 · Al crear el amparo se heredan ramo, ítem, fecha de mora, siniestro y certificado del aviso

`validacion_campo` · `directa` · confianza alta · F9

**Descripción:** Al insertar el amparo, el bloque AMS hereda siempre la clave del aviso padre SNA: ramo, item, fecha de mora (= SNA_FCHA_SNSTRO), numero de siniestro y certificado, sobrescribiendo lo digitado.
**Por qué se clasificó así:** El amparo hereda la clave del aviso padre (ramo, item, mora, siniestro y certificado).

**Condición en la forma:**
```sql
:AMS_RAM_CDGO := :SNA_RAM_CDGO; :AMS_NMRO_ITEM := :SNA_NMRO_ITEM; :AMS_FCHA_MRA := :SNA_FCHA_SNSTRO; :AMS_NMRO_SNSTRO := :SNA_NMRO_SNSTRO; :AMS_NMRO_CRTFCDO := :SNA_NMRO_CRTFCDO
```

**Origen en la forma:** PRE-INSERT (AMS) · `fmt:L5643-L5666`
**Tablas:** `AMPROS_SNSTROS`, `AVSOS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AMPARO`

### RN-101 · Sin causa digitada, el amparo toma la causa del aviso de siniestro

`calculo` · `directa` · confianza alta · F9

**Descripción:** Si el amparo no tiene causa digitada, se usa la causa del aviso padre.
**Por qué se clasificó así:** Sin causa digitada se usa la causa del aviso.

**Condición en la forma:**
```sql
IF :AMS_CDGO_CAUSA IS NULL THEN :AMS_CDGO_CAUSA := :SNA_CAUSA_SNSTRO
```

**Origen en la forma:** PRE-INSERT (AMS) · `fmt:L5643-L5666`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AMPARO`

### RN-102-A · Un amparo nuevo nace con valor pagado en cero y estado 02

`estado` · `directa` · confianza alta · F9

**Descripción:** Estado inicial del amparo en el alta: valor pagado 0 y estado '02'.
**Por qué se clasificó así:** Estado inicial del amparo: pagado 0 y estado '02' (constantes configurables).

**Condición en la forma:**
```sql
:AMS_VLOR_PGDO := 0; :AMS_ESTDO := '02'
```

**Origen en la forma:** PRE-INSERT (AMS) · `fmt:L5643-L5666`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AMPARO`

### RN-102-B · Al crear el amparo se registra el usuario y la fecha de modificación si falta

`auditoria` · `adaptada` · confianza alta · F9

**Descripción:** Auditoria del alta: usuario = parametro P_CODIGO_USUARIO; fecha de modificacion = SYSDATE solo si viene nula.
**En la API:** AMS_USRIO = usuario recibido como parámetro de entrada; AMS_FCHA_MDFCCION = SYSDATE si viene nula.
**Por qué se clasificó así:** El usuario viene de P_CODIGO_USUARIO de la forma.

**Condición en la forma:**
```sql
:AMS_USRIO := :parameter.p_codigo_usuario; IF :AMS_FCHA_MDFCCION IS NULL THEN :AMS_FCHA_MDFCCION := SYSDATE
```

**Origen en la forma:** PRE-INSERT (AMS) · `fmt:L5643-L5666`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_AMPARO`

### RN-NEW-59 · Al guardar un amparo nuevo se insertan clave, causa, valores, estado y auditoría

`persistencia` · `directa` · confianza media · F9

**Descripción:** Alta de amparo por el commit implícito del bloque AMS. Columnas INS según TABLE USAGES: las de clave y herencia las fija PRE-INSERT (R-G3-008 a R-G3-011); AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO también se insertan. AMS_VLOR_PGDO se fija en 0 en PRE-INSERT y la columna es NOT NULL, así que se inserta. AMS_CLSE_PLZA y AMS_NMRO_PLZA son ítems del bloque y NO son columnas de AMPROS_SNSTROS: la póliza se guarda en AVSOS_SNSTROS.
**Por qué se clasificó así:** DA-02: corregida contra la base real. Se quitaron AMS_CLSE_PLZA y AMS_NMRO_PLZA (no existen en la tabla) y se agregó AMS_VLOR_PGDO (NOT NULL, valor 0).

**Condición en la forma:**
```sql
INSERT INTO AMPROS_SNSTROS (AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_NMRO_CRTFCDO, AMS_CDGO_CAUSA, AMS_NMRO_ITEM, AMS_USRIO, AMS_FCHA_MDFCCION, AMS_FCHA_MRA, AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_VLOR_PGDO, AMS_ESTDO)
```

**Origen en la forma:** Commit implicito del bloque AMS · `doc:L3470-L3830`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AMPARO`

### RN-NEW-60 · Al actualizar un amparo solo cambian el valor avisado, el constituido y el estado

`persistencia` · `directa` · confianza media · F9

**Descripción:** Actualizacion de amparo por el commit implicito del bloque AMS: solo se actualizan valor avisado, valor constituido y estado (TABLE USAGES: SEL INS UPD). Clave inferida de los globals CG$AMS_* (siniestro, ramo, codigo de amparo).
**Por qué se clasificó así:** UPDATE del amparo: solo valor avisado, constituido y estado. Confianza media.

**Condición en la forma:**
```sql
UPDATE AMPROS_SNSTROS SET AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_ESTDO WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
```

**Origen en la forma:** Commit implicito del bloque AMS · `doc:L3470-L3830`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_AMPARO`

### RN-NEW-61 · El borrado de un amparo queda restringido por sus conceptos y registros hijos

`persistencia` · `directa` · confianza media · F9

**Descripción:** Borrado de amparo por el commit implicito del bloque AMS (Delete Allowed = Yes, permiso DEL en TABLE USAGES). Restringido por RN-104 (conceptos VSN) y por las FK VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK (RN-107). AMS no define KEY-DELREC propio.
**Por qué se clasificó así:** DELETE del amparo (Delete Allowed=Yes), restringido por RN-039 y las FK de RN-107. Confianza media.

**Condición en la forma:**
```sql
DELETE FROM AMPROS_SNSTROS WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
```

**Origen en la forma:** Commit implicito del bloque AMS · `doc:L3470-L3830`
**Tablas:** `AMPROS_SNSTROS`
**Se implementa en:** `PRC_ORQ_ANULAR`

### RN-105-A · Tras crear el amparo se registra la recuperación con los días y el valor de desfase

`integracion` · `adaptada` · confianza media · F9

**Descripción:** Despues de insertar el amparo, si GLOBAL.INSERTAR_RECUPERACION = 'S' (la activa PR_BUSCAR_RSGOS_VGNTES en retiro con mas de un periodo) se invoca INSERTAR_RECUPERACION con los dias y el valor de desfase de DVA (detalle de la unidad en F12).
**En la API:** Tras insertar el amparo, si la carga automática activó la recuperación (retiro con más de un período), se invoca INSERTAR_RECUPERACION con los días y el valor de desfase de la deuda (detalle en F12).
**Por qué se clasificó así:** Depende de GLOBAL.INSERTAR_RECUPERACION; pasa a condición calculada. Confianza media.

**Condición en la forma:**
```sql
IF :GLOBAL.INSERTAR_RECUPERACION = 'S' THEN INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE, :DVA_VLOR_DSFSE)
```

**Origen en la forma:** POST-INSERT (AMS) · `fmt:L5518-L5527`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_ORQ_PERSISTIR_CABECERA_ALTA`
**Decisiones del aprobador:** DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)

### RN-105-B · Cualquier error tras crear el amparo se muestra como error con prefijo 2

`validacion_campo` · `adaptada` · confianza alta · F9

**Descripción:** Cualquier excepcion en el POST-INSERT de AMS (incluida INSERTAR_RECUPERACION) se captura con WHEN OTHERS y se muestra como error con raise, con el prefijo ' 2 ' antes de SQLERRM.
**En la API:** Cualquier error al insertar el amparo (incluida la recuperación) deshace la transacción y devuelve error genérico; SQLERRM solo se registra internamente.
**Por qué se clasificó así:** Manejador genérico con prefijo ' 2 ' de la forma.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(' 2 '||SQLERRM,'E',TRUE)
```

**Mensaje al usuario:**  2 ||SQLERRM
**Origen en la forma:** POST-INSERT (AMS) · `fmt:L5518-L5527`
**Se implementa en:** `PRC_ORQ_PERSISTIR_CABECERA_ALTA`

## F10 (56)

### RN-115 · Una solicitud sin riesgo vigente se informa como retirada y se busca su riesgo de recibos

`estado` · `adaptada` · confianza alta · F10

**Descripción:** Si la solicitud no tiene fila en RSGOS_VGNTES se informa que está retirada y se busca el riesgo de recibos a la fecha de mora (C_SRSGOS_RCBOS con MAX(RIR_FCHA_MDFCCION)).
**En la API:** Si la solicitud no tiene fila en RSGOS_VGNTES, el resultado incluye la advertencia 'La solicitud se encuentra retirada.' y se busca el riesgo de recibos a la fecha de mora.
**Por qué se clasificó así:** Mensaje 'I' con FALSE pasa a advertencia.

**Condición en la forma:**
```sql
IF C_SRSGOS_VGNTES%FOUND THEN ... ELSE mostrar_mensaje('La solicitud se encuentra retirada.','I',FALSE); OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA)
```

**Mensaje al usuario:** La solicitud se encuentra retirada.
**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10308-L10313`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`
**Se implementa en:** `PRC_CARGAR_RIESGO_VIGENTE`

### RN-118 · Una solicitud fuera del seguro debe existir en los estudios de solicitudes o se aborta

`precondicion` · `directa` · confianza alta · F10

**Descripción:** Si la solicitud no está en el seguro, debe existir en SLCTDES_ESTDIOS (unida a ARRNDTRIOS por número de solicitud). Si no se encuentra se informa error y se aborta.
**Por qué se clasificó así:** Si la solicitud no está en el seguro debe existir en SLCTDES_ESTDIOS; si no, 'La Solicitud nunca se ha estudiado'.

**Condición en la forma:**
```sql
SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b WHERE SES_NMRO = ARR_NMRO_SLCTUD AND SES_NMRO = :DVA.DVA_NMRO_SLCTUD; IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
```

**Mensaje al usuario:** La Solicitud nunca se ha estudiado
**Origen en la forma:** BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10079-L10091`
**Tablas:** `SLCTDES_ESTDIOS`, `ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_ESTUDIO_SOLICITUD`

### RN-NEW-65 · Solicitud estudiada fuera del seguro: exige la dirección del inmueble y toma póliza del estudio

`estado` · `adaptada` · confianza alta · F10

**Descripción:** Solicitud estudiada pero no ingresada al seguro: se marca GLOBAL.DIRECCION = 'S' (exige capturar la dirección del inmueble en el bloque DRC), se informa y se asignan póliza, clase y ramo desde SLCTDES_ESTDIOS (SES_*) a DVA y SNA. Se abre la ventana PAGE_2 y la vista cg$page_5 y se navega a DRC.DIRECCION. En PR_BUSCAR_RSGOS_VGNTES_DIF_MRA la variante de BUSCA_ESTUDIO no abre PAGE_2 ni asigna GLOBAL.DIRECCION.
**En la API:** Solicitud estudiada y no ingresada al seguro: tomar póliza, clase y ramo de SLCTDES_ESTDIOS, exigir la dirección del inmueble como parámetro obligatorio y agregar la advertencia 'La Solicitud No esta en el Seguro, pero fue Estudiada'.
**Por qué se clasificó así:** GLOBAL.DIRECCION y apertura de PAGE_2/DRC son pantalla. La variante DIF_MRA no abre PAGE_2 ni asigna DIRECCION.

**Condición en la forma:**
```sql
ELSE :GLOBAL.DIRECCION := 'S'; MOSTRAR_MENSAJE('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE); :DVA_NMRO_PLZA := SES_NMRO_PLZA; :DVA_CLSE_PLZA := SES_CLSE_PLZA; :DVA.DVA_RAM_CDGO := SES_RAM_CDGO; SHOW_WINDOW('PAGE_2'); SHOW_VIEW('cg$page_5'); GO_BLOCK('DRC'); GO_ITEM('DIRECCION')
```

**Mensaje al usuario:** La Solicitud No esta en el Seguro, pero fue Estudiada
**Origen en la forma:** BUSCA_ESTUDIO (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10092-L10104`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CARGAR_ESTUDIO_SOLICITUD`

### RN-121 · El concepto digitado debe existir para el ramo, o se informa error y se aborta

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** El concepto digitado debe existir en VLRES_PRDCTO para el ramo. Si existe, se cargan su descripción (DSP_DSCRPCION), VPR_VLOR_BSE y VPR_TPO_VLOR. Si no existe se informa error y se aborta. Cualquier otra excepción se delega en CGTE$OTHER_EXCEPTIONS.
**Por qué se clasificó así:** El concepto debe existir en VLRES_PRDCTO para el ramo; carga descripción, VPR_VLOR_BSE y VPR_TPO_VLOR.

**Condición en la forma:**
```sql
SELECT VPR_DSCRPCION,VPR_VLOR_BSE,VPR_TPO_VLOR INTO :VSN.DSP_DSCRPCION,:VPR_VLOR_BSE,:VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** El Concepto No Existe
**Origen en la forma:** PR_DESCRIBE_CONCEPTO · `fmt:L11953-L11984`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_PRODUCTO`

### RN-122 · Los conceptos de siniestro no permiten editar el valor avisado ni el constituido

`validacion_campo` · `adaptada` · confianza alta · F10

**Descripción:** Los conceptos de siniestro (VPR_TPO_VLOR = 'S') no permiten editar DRV_VLOR_AVSDO ni DRV_VLOR_CNSTTDO (NAVIGABLE, ENABLED y UPDATEABLE en FALSE). Los demás tipos ('R' recuperación, 'D' deducible) los habilitan.
**En la API:** Para conceptos de siniestro (VPR_TPO_VLOR='S') los valores avisado y constituido los calcula el paquete y se ignoran si el llamador los informa; para 'R' y 'D' se reciben como parámetro.
**Por qué se clasificó así:** Habilitar/deshabilitar ítems es pantalla; su efecto de negocio es quién provee el valor.

**Condición en la forma:**
```sql
IF :VPR_TPO_VLOR = 'S' THEN Set_Item_Property('DRV_VLOR_AVSDO'/'DRV_VLOR_CNSTTDO', NAVIGABLE/ENABLED/UPDATEABLE, PROPERTY_FALSE) ELSE ... PROPERTY_TRUE
```

**Origen en la forma:** PR_DESCRIBE_CONCEPTO · `fmt:L11953-L11984`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_PRODUCTO`

### RN-123 · Un concepto no puede repetirse en otro aviso de la misma solicitud y fecha de mora

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Un concepto de un amparo no puede estar registrado en otro aviso de la misma solicitud y fecha de mora. Se recorren los avisos con SNA_NMRO_ITEM = DVA_NMRO_SLCTUD, SNA_FCHA_SNSTRO = DVA_FCHA_MRA y SNA_ESTDO_SNSTRO NOT IN ('03','04','06') y se busca el concepto (mismo amparo y ramo) en VLRES_SNSTROS. Si existe se informa error y se aborta. Los significados de los estados '03', '04' y '06' no son visibles en el .fmt (dominio ESTADO_SINIESTRO).
**Por qué se clasificó así:** Un concepto del amparo no puede estar en otro aviso de la misma solicitud y mora (estados excluidos '03','04','06', significado no visible).

**Condición en la forma:**
```sql
SELECT SNA_NMRO_SNSTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA AND SNA_ESTDO_SNSTRO NOT IN ('03','04','06'); SELECT VSN_CNCPTO_VLOR INTO x FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = ... AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR AND VSN_CDGO_AMPRO = :AMS_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO
```

**Mensaje al usuario:** El Concepto ya fue Registrado en otro Siniestro
**Origen en la forma:** PR_BUSCA_CONCEPTO_SNSTRO · `fmt:L11989-L12023`
**Tablas:** `AVSOS_SNSTROS`, `VLRES_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_NO_REGISTRADO`

### RN-134 · La fecha de aumento del valor asegurado se toma del amparo 01 y cualquier error aborta

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del amparo '01' (RVA_FCHA_DSDE_ACTUAL). Cualquier error (incluido no encontrarla o varias filas) se informa y aborta.
**Por qué se clasificó así:** Fecha de aumento desde RSGOS_VGNTES_AMPRO del amparo '01'; cualquier error aborta. Amparo '01' configurable.

**Condición en la forma:**
```sql
SELECT RVA_FCHA_DSDE_ACTUAL INTO FCHA_SIGUIENTE FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_PLZA = ... AND RVA_CDGO_AMPRO = '01'; EXCEPTION WHEN OTHERS
```

**Mensaje al usuario:** Error buscando la fecha de aumento del riesgo
**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12483-L12495`
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Se implementa en:** `PRC_CARGAR_FECHA_AUMENTO_RIESGO`

### RN-110 · La carga automática de riesgos y amparo básico no corre si hay amparos adicionales

`precondicion` · `adaptada` · confianza alta · F10

**Descripción:** La carga automática de riesgos, amparo básico y conceptos de PR_BUSCAR_RSGOS_VGNTES solo se ejecuta si no hay amparos adicionales ('02'-'05') en curso. Con GLOBAL.ADICIONALES = 'S' no se carga nada (el IF abarca toda la carga, no la llamada final a UP_VLDAR_RGSTRO_SNSTRO).
**En la API:** La carga automática de riesgos, amparo básico y conceptos solo se ejecuta si el amparo recibido no es adicional ('02'..'05'); con amparo adicional no se carga nada.
**Por qué se clasificó así:** Depende de GLOBAL.ADICIONALES.

**Condición en la forma:**
```sql
IF :GLOBAL.ADICIONALES = 'N' THEN
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10233`
**Se implementa en:** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`
**Preguntas abiertas:** D-12: Modo de carga de conceptos en el amparo basico.

### RN-NEW-62 · Al iniciar la carga automática se reinician las banderas y los acumulados del aviso

`estado` · `adaptada` · confianza alta · F10

**Descripción:** Al iniciar la carga automática se inicializan las banderas y acumulados del aviso: RETIRADA = 'S', GLOBAL.GENERA = 'S' (omite validaciones de VSN_CNCPTO_VLOR y DRV_VLOR_AVSDO), GLOBAL.YA_GENERO = 'S', AMBOS = 'N' y los acumulados SUM_SNA_VLOR_AVSDO / SUM_SNA_VLOR_CNSTTDO en 0.
**En la API:** La carga automática se ejecuta en modo generación: sin validar VSN_CNCPTO_VLOR ni valor avisado, tratando la solicitud como retirada y con los acumulados de sumarios de la deuda en cero.
**Por qué se clasificó así:** Banderas RETIRADA, GENERA, YA_GENERO y AMBOS son estado de pantalla.

**Condición en la forma:**
```sql
:RETIRADA := 'S'; :GLOBAL.GENERA := 'S'; :GLOBAL.YA_GENERO := 'S'; AMBOS := 'N'; :DVA.SUM_SNA_VLOR_AVSDO := 0; :DVA.SUM_SNA_VLOR_CNSTTDO := 0
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10227-L10232`
**Se implementa en:** `PRC_INICIALIZAR_CONTEXTO`

### RN-111 · Con riesgo vigente y mora dentro de la vigencia, se cargan amparo básico y conceptos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Si existe riesgo vigente y la fecha de mora es mayor o igual al inicio de la vigencia actual, el amparo básico y los conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (por defecto 2).
**Por qué se clasificó así:** Con riesgo vigente y mora >= inicio de vigencia actual, amparo básico y conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (2 por defecto, parámetro configurable).

**Condición en la forma:**
```sql
IF trunc(:DVA.DVA_FCHA_MRA) >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS, :DVA_FCHA_MRA, ENCONTRO)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10237-L10238`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_VIGENTE`

### RN-112 · Sin amparo básico a la fecha de mora, el aviso es aumento y el siniestro se parte en períodos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Si el riesgo vigente no tiene amparo básico a la fecha de mora (ENCONTRO = 'NO'), se marca el aviso como aumento (SNA_DSCRPCION_ESTDO = 'A') y se calcula el primer día del mes siguiente a la mora (mora + 31 días, menos el día del mes, más 1). Si hay riesgo de recibos a la fecha de mora, el siniestro se parte en GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 período de recibos desde la mora, y AMBOS = 'S'. Si no hay recibo, no se carga nada adicional.
**Por qué se clasificó así:** Sin amparo básico vigente a la mora: marca aviso 'A' (aumento), calcula primer día del mes siguiente y, si hay recibo, parte el siniestro (GLOBAL.PERIODOS-1 vigente + 1 recibo, AMBOS='S').

**Condición en la forma:**
```sql
IF ENCONTRO = 'NO' THEN :SNA.SNA_DSCRPCION_ESTDO := 'A'; FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31; DIAS := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE,'dd')); FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1; IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA); AMBOS := 'S'
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10239-L10257`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_VIGENTE`

### RN-113-A · Mora anterior a la vigencia con recibo y mes siguiente vigente: períodos mixtos de vigente y recibos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Mora anterior a la vigencia actual, con riesgo de recibos a la fecha de mora y primer día del mes siguiente dentro del riesgo vigente: modo mixto. Se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente, 1 período de recibos desde la mora, AMBOS = 'S' y SNA_DSCRPCION_ESTDO = 'A'.
**Por qué se clasificó así:** Modo mixto: mora anterior a la vigencia, recibo a la mora y mes siguiente dentro del vigente.

**Condición en la forma:**
```sql
IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA); AMBOS := 'S'; :SNA.SNA_DSCRPCION_ESTDO := 'A'
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10261-L10275`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_VIGENTE`

### RN-113-B · Mora con recibo y mes siguiente fuera del vigente: todos los períodos salen de recibos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Mora anterior a la vigencia actual, con recibo a la fecha de mora y el mes siguiente fuera del riesgo vigente: todos los GLOBAL.PERIODOS períodos se toman de recibos desde la mora.
**Por qué se clasificó así:** Mora anterior a la vigencia, recibo a la mora y mes siguiente fuera del vigente: todos los períodos desde recibos.

**Condición en la forma:**
```sql
ELSE RIESGO_PERIODO_ANTERIOR(:GLOBAL.PERIODOS,:DVA_FCHA_MRA)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10276-L10278`
**Tablas:** `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_VIGENTE`

### RN-114 · Mora anterior sin recibo y mes siguiente vigente se trata como retiro sin cargar el mes de mora

`calculo` · `directa` · confianza alta · F10

**Descripción:** Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el primer día del mes siguiente dentro del riesgo vigente: se interpreta como retiro. Se fija GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S' y solo se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente (no se carga el mes de la mora). Hallazgo: el período reducido no incluye el mes de la mora.
**Por qué se clasificó así:** H: en el retiro interpretado se cargan PERIODOS-1 períodos y no se incluye el mes de la mora; decisión pendiente de la persona. GLOBAL.CAMBIO_FECHA/RETIRO pasan a valores calculados.

**Condición en la forma:**
```sql
ELSE CLOSE C_SRSGOS_RCBOS; IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN :GLOBAL.CAMBIO_FECHA := 'N'; :GLOBAL.RETIRO := 'S'; NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10279-L10285`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `RSGOS_RCBOS`
**Se implementa en:** `PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO`

### RN-NEW-63 · Sin recibo en la mora ni vigente el mes siguiente, se cargan recibos de ese mes

`calculo` · `directa` · confianza alta · F10

**Descripción:** Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el mes siguiente tampoco en el riesgo vigente: se busca recibo a la fecha del mes siguiente (FCHA_SIGUIENTE) y, si existe, se cargan GLOBAL.PERIODOS - 1 períodos de recibos desde esa fecha (no se carga el mes de la mora).
**Por qué se clasificó así:** Sin recibo a la mora ni mes siguiente en el vigente: busca recibo del mes siguiente y carga PERIODOS-1 desde recibos.

**Condición en la forma:**
```sql
ELSE OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,FCHA_SIGUIENTE)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10286-L10291`
**Tablas:** `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO`

### RN-NEW-64 · Si ni la mora ni el mes siguiente tienen riesgo o recibo, se valida el estudio

`estado` · `directa` · confianza alta · F10

**Descripción:** Si ni la mora ni el mes siguiente están en riesgos vigentes o recibos, se toman póliza, clase y ramo del riesgo vigente (RVI_*) y se invoca BUSCA_ESTUDIO para verificar que la solicitud haya sido estudiada. El cursor C_SRSGOS_RCBOS abierto con FCHA_SIGUIENTE no se cierra.
**Por qué se clasificó así:** Ni mora ni mes siguiente en vigentes/recibos: toma póliza del riesgo vigente y verifica estudio con BUSCA_ESTUDIO; cursor sin cerrar.

**Condición en la forma:**
```sql
ELSE :DVA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA; :DVA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA; :DVA.DVA_RAM_CDGO := P_RSGOS_VGNTES.RVI_RAM_CDGO; BUSCA_ESTUDIO
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10292-L10297`
**Tablas:** `RSGOS_RCBOS`, `SLCTDES_ESTDIOS`, `ARRNDTRIOS`
**Se implementa en:** `PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO`

### RN-116-A · La fecha de retiro sale de la novedad 02 del amparo 01 y, si falta, se aborta con error

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Para una solicitud retirada con riesgo de recibos, la fecha de retiro es REN_FCHA_NVDAD de la novedad tipo '02' del amparo '01' para el certificado del recibo. Si no existe se informa error y se aborta (FORM_TRIGGER_FAILURE).
**Por qué se clasificó así:** Fecha de retiro = REN_FCHA_NVDAD de novedad '02' del amparo '01'; sin fila, error. Constantes '01' y '02' configurables.

**Condición en la forma:**
```sql
SELECT REN_FCHA_NVDAD INTO FECHA_RETIRO FROM RSGOS_RCBOS_NVDAD WHERE REN_CDGO_AMPRO = '01' AND REN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND REN_NMRO_PLZA = :DVA_NMRO_PLZA AND REN_CLSE_PLZA = :DVA_CLSE_PLZA AND REN_RAM_CDGO = :DVA_RAM_CDGO AND REN_TPO_NVDAD = '02' AND REN_NMRO_CRTFCDO = P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO; EXCEPTION WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** No se encontro la fecha de retiro del riesgo
**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10314-L10328`
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_CARGAR_FECHA_RETIRO`
**Decisiones del aprobador:** DA-31: carga automática de una solicitud sin riesgo vigente ni de recibos (D-11)

### RN-116-B · Un error inesperado al consultar la fecha de retiro se informa de forma genérica y aborta

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Cualquier otro error al consultar la fecha de retiro se informa con mensaje genérico de error y aborta (tipo 'e' minúscula, raise TRUE).
**Por qué se clasificó así:** Otro error al consultar la fecha de retiro es bloqueante (la forma usa tipo 'e' minúscula).

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo','e',TRUE)
```

**Mensaje al usuario:** Error al consultar la fecha de retiro del riesgo
**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10328-L10330`
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_CARGAR_FECHA_RETIRO`

### RN-117-A · En el retiro de un solo período, los conceptos se cargan desde recibos a la fecha de mora

`calculo` · `adaptada` · confianza alta · F10

**Descripción:** En el retiro, el número de períodos se calcula con TRAER_PERIODOS(FECHA_RETIRO). Se fijan GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S'. Si NUM_PERIODOS = 1 se cargan los conceptos desde recibos con ese número de períodos a la fecha de mora (RIESGO_PERIODO_ANTERIOR). Nota: TRAER_PERIODOS no asigna el parámetro de salida V_PRDO (H-11).
**En la API:** En el retiro, períodos = TRAER_PERIODOS(fecha retiro); el paquete fija internamente CAMBIO_FECHA='N' y RETIRO='S'. Si períodos = 1 se cargan los conceptos desde recibos a la fecha de mora.
**Por qué se clasificó así:** DA-11 y DA-17 (H-11): los períodos usan el cálculo explícito de R-G4-059, que ahora devuelve también el período contable V_PRDO.

**Condición en la forma:**
```sql
NUM_PERIODOS := TRAER_PERIODOS(FECHA_RETIRO,MENSAJE,V_PRDO); :GLOBAL.CAMBIO_FECHA := 'N'; :GLOBAL.RETIRO := 'S'; IF NUM_PERIODOS = 1 THEN RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,:DVA_FCHA_MRA)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10331-L10338`
**Tablas:** `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RESOLVER_CARGA_RETIRO`

### RN-117-B · Un retiro de varios períodos pasa los conceptos a recuperación y calcula el valor de desfase

`calculo` · `adaptada` · confianza alta · F10

**Descripción:** Retiro con más de un período: los conceptos pasan a recuperación (RETIRADA = 'R', PERIODOS = 2, RIESGO_PERIODO_ANTERIOR_R) y se recorren los registros VSN. En cada uno VSN_PRDOS = 2 y VALOR_DESFASE = (VSN_VLOR_CNSTTDO / NUM_PERIODOS) * PERIODOS. Para el concepto '01' se asigna DVA_VLOR_DSFSE = (VSN_VLOR_CNSTTDO / PERIODOS) * PERIODOS, DVA_DIAS_DSFSE = PERIODOS * 30 y GLOBAL.INSERTAR_RECUPERACION = 'S'. VALOR_DESFASE se suma a AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO.
**En la API:** Retiro con más de un período: conceptos en recuperación (RETIRADA='R', PERIODOS=2), VSN_PRDOS=2, VALOR_DESFASE=(constituido/NUM_PERIODOS)*PERIODOS; para concepto '01' DVA_VLOR_DSFSE y DVA_DIAS_DSFSE=PERIODOS*30 y activa la recuperación; VALOR_DESFASE se suma a avisado de amparo, aviso y sumario.
**Por qué se clasificó así:** Banderas de pantalla (RETIRADA, INSERTAR_RECUPERACION) pasan a valores calculados.

**Condición en la forma:**
```sql
ELSE :RETIRADA := 'R'; PERIODOS := 2; RIESGO_PERIODO_ANTERIOR_R(PERIODOS,:DVA_FCHA_MRA); LOOP :VSN_PRDOS := PERIODOS; VALOR_DESFASE := (:VSN.VSN_VLOR_CNSTTDO/NUM_PERIODOS) * (PERIODOS); IF :VSN_CNCPTO_VLOR = '01' THEN :DVA_VLOR_DSFSE := (:VSN.VSN_VLOR_CNSTTDO/PERIODOS) * (PERIODOS); :DVA_DIAS_DSFSE := (PERIODOS) * 30; :GLOBAL.INSERTAR_RECUPERACION := 'S'; END IF; :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + VALOR_DESFASE; :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + VALOR_DESFASE; :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + VALOR_DESFASE
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10339-L10359`
**Tablas:** `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_RESOLVER_CARGA_RETIRO`

### RN-119 · Una mora anterior al primer período calculado se ajusta al inicio del período si no es mixto

`calculo` · `directa` · confianza alta · F10

**Descripción:** Si la fecha de mora es menor al inicio del primer período calculado (DRV_FCHA_DSDE1) y no es modo mixto, la mora se ajusta al inicio del período. El IF queda dentro de IF GLOBAL.ADICIONALES = 'N'.
**Por qué se clasificó así:** Si la mora es anterior a DRV_FCHA_DSDE1 y no es modo mixto, la mora se ajusta al inicio del período.

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN :DVA_FCHA_MRA := :VSN.DRV_FCHA_DSDE1
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10367-L10369`
**Se implementa en:** `PRC_AJUSTAR_MORA_A_PERIODO`

### RN-NEW-66 · Terminada la carga, se valida el registro del siniestro, incluso con amparos adicionales

`integracion` · `directa` · confianza alta · F10

**Descripción:** Al terminar la carga, si IBUSCA_POLIZA devolvió resultado (V_RESUL), se invoca UP_VLDAR_RGSTRO_SNSTRO. La llamada está fuera del IF GLOBAL.ADICIONALES = 'N', por lo que también se ejecuta con amparos adicionales.
**Por qué se clasificó así:** Al terminar la carga, si IBUSCA_POLIZA resolvió se ejecuta UP_VLDAR_RGSTRO_SNSTRO (también con amparos adicionales).

**Condición en la forma:**
```sql
IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10372-L10374`
**Se implementa en:** `PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL`

### RN-120-A · El primer período de cada concepto del vigente se calcula con sus fechas, días y valor

`calculo` · `directa` · confianza alta · F10

**Descripción:** Cálculo del período 1 de cada concepto cargado desde el riesgo vigente: DRV_FCHA_DSDE1 = fecha desde, DRV_FCHA_HSTA1 = ADD_MONTHS(desde, P_PRDOS) - 1, DRV_DIAS1 = P_PRDOS * 30, DRV_VLOR1 = DRV_VLOR_CNSTTDO. El período 2 queda vacío (DRV_FCHA_DSDE2/HSTA2 = NULL, DRV_DIAS2 = 0, DRV_VLOR2 = 0). El período 2 se llena en las cargas desde recibos (ver RIESGO_PERIODO_ANTERIOR) con los acumulados.
**Por qué se clasificó así:** Período 1 desde el vigente: DSDE1, HSTA1=ADD_MONTHS-1, DIAS1=P_PRDOS*30, VLOR1; período 2 vacío.

**Condición en la forma:**
```sql
:VSN.DRV_FCHA_DSDE1 := FCHA_DSDE; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1; :VSN.DRV_DIAS1 := P_PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO; :VSN.DRV_FCHA_DSDE2 := null; :VSN.DRV_FCHA_HSTA2 := null; :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0
```

**Origen en la forma:** RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10209-L10216`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CARGAR_PERIODO_VIGENTE`

### RN-120-B · El segundo período de un concepto desde recibos promedia el valor mensual ponderado por períodos

`calculo` · `directa` · confianza media · F10

**Descripción:** Período 2 y acumulados cuando el concepto ya existe en el registro VSN (carga desde recibos, modo mixto): el valor mensual se promedia ponderando por períodos ((RAV_VLOR*P_PRDOS + DRV_VLOR_*·VSN_PRDOS) / (VSN_PRDOS + P_PRDOS)), VSN_PRDOS se incrementa en P_PRDOS, VSN_VLOR_* se suma RAV_VLOR*P_PRDOS, DRV_FCHA_DSDE2 = FCHA_DSDE, DRV_FCHA_HSTA2 = ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1, DRV_DIAS2 = P_PRDOS*30, DRV_VLOR2 = RAV_VLOR. Si el concepto del registro es otro, se avanza con NEXT_RECORD hasta un registro con VSN_CNCPTO_VLOR nulo y se llena el nuevo concepto allí. Detalle tomado de la documentación; el fuente RIESGO_PERIODO_ANTERIOR está en las líneas indicadas.
**Por qué se clasificó así:** Período 2 y promedio ponderado desde recibos (modo mixto). Confianza media; detalle tomado de la documentación.

**Condición en la forma:**
```sql
:VSN.DRV_VLOR_CNSTTDO := (RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS); :VSN_PRDOS := :VSN_PRDOS + P_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO / :VSN_PRDOS; :VSN.DRV_FCHA_DSDE2 := FCHA_DSDE; :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1; :VSN.DRV_DIAS2 := P_PRDOS *30; :VSN.DRV_VLOR2 := RAV_VLOR
```

**Origen en la forma:** RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L9787-L9930`
**Tablas:** `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_CARGAR_PERIODO_RECIBOS`

### RN-NEW-67 · El amparo básico del riesgo vigente se carga con sus valores asegurados multiplicados por períodos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Amparo básico del riesgo vigente: se lee RSGOS_VGNTES_AMPRO unido a AMPROS_PRDCTO con APR_TPO_AMPRO = 'B' y RVA_FCHA_DSDE_ACTUAL <= fecha de cálculo (con TRUNC). Se carga en memoria el amparo (AMS_CDGO_AMPRO, AMS_RAM_CDGO, DSP_APR_DSCRPCION), y SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO = RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS (más sus copias SVE_* y SUM_*). También se asignan póliza, clase y ramo del riesgo vigente a DVA y SNA. Si no hay amparo básico a esa fecha ENCONTRO = 'NO'.
**Por qué se clasificó así:** Amparo básico (APR_TPO_AMPRO='B') del riesgo vigente y valores = RVA_VLOR_ASGRDO_FLTNTE*P_PRDOS; sin amparo ENCONTRO='NO'.

**Condición en la forma:**
```sql
SELECT a.*,b.APR_DSCRPCION FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <= TRUNC(FCHA_DSDE); :SNA.SNA_VLOR_AVSDO := RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS; :AMS_VLOR_CNSTTDO := RVA_VLOR_ASGRDO_FLTNTE * P_PRDOS; ENCONTRO := 'SI' / 'NO'
```

**Origen en la forma:** RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10110-L10123, fmt:L10144-L10183`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `AMPROS_PRDCTO`
**Se implementa en:** `PRC_CARGAR_PERIODO_VIGENTE`

### RN-NEW-68 · El aviso cargado del vigente toma causa 01, la fecha de aviso y el amparo en estado 02

`calculo` · `directa` · confianza alta · F10

**Descripción:** Valores por defecto del aviso y amparo cargados automáticamente desde el riesgo vigente: causa del siniestro SNA_CAUSA_SNSTRO = '01', fecha de aviso SNA_FCHA_AVSO = DRV_FCHA_AVISO y estado del amparo AMS_ESTDO = '02'.
**Por qué se clasificó así:** Defaults de la carga automática: causa '01', fecha de aviso, estado del amparo '02' (constantes configurables). Coincide con R-G2-006 y R-G3-010.

**Condición en la forma:**
```sql
:SNA.SNA_CAUSA_SNSTRO := '01'; :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO; :AMS_ESTDO := '02'
```

**Origen en la forma:** RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10166-L10168`
**Se implementa en:** `PRC_CARGAR_PERIODO_VIGENTE`

### RN-NEW-69 · Cada concepto del amparo básico vigente se carga con su valor avisado y constituido por período

`calculo` · `directa` · confianza alta · F10

**Descripción:** Valores por concepto del riesgo vigente: se leen todos los conceptos de RSGOS_VGNTES_AVLOR del amparo básico ordenados por RVL_CNCPTO_VLOR (Mantis 25237, GGM 14/04/2014). Por cada concepto: VSN_PRDOS = P_PRDOS, DRV_ASGRDO = DRV_VLOR_AVSDO = DRV_VLOR_CNSTTDO = RVL_VLOR, VSN_VLOR_AVSDO = DRV_VLOR_AVSDO * VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS.
**Por qué se clasificó así:** Valores por concepto del amparo básico vigente (Mantis 25237), ordenados por concepto.

**Condición en la forma:**
```sql
SELECT * FROM RSGOS_VGNTES_AVLOR WHERE RVL_RAM_CDGO = ... AND RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO ORDER BY RVL_CNCPTO_VLOR; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS; :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS
```

**Origen en la forma:** RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L10125-L10137, fmt:L10190-L10208`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CARGAR_PERIODO_VIGENTE`

### RN-NEW-70 · Los valores del amparo básico de recibos se suman a lo cargado del vigente en modo mixto

`calculo` · `directa` · confianza media · F10

**Descripción:** Carga desde el riesgo de recibos (RIESGO_PERIODO_ANTERIOR): se toma el amparo básico (APR_TPO_AMPRO = 'B') del recibo y sus valores RSGOS_RCBOS_AVLOR por certificado. En modo mixto los valores del recibo se suman a lo ya cargado del vigente (SNA_VLOR_AVSDO + ...) y SNA_VLOR_CNSTTDO / AMS_VLOR_CNSTTDO acumulan RRA_VLOR_ASGRDO_FLTNTE * P_PRDOS. DRV_ASGRDO se asigna con RAV_VLOR en la primera fila. Los cursores no se cierran. Detalle tomado de la documentación.
**Por qué se clasificó así:** Carga desde riesgo de recibos (amparo básico y valores por certificado); en modo mixto se suman a lo del vigente. Confianza media; cursores sin cerrar.

**Condición en la forma:**
```sql
SELECT a.*,b.APR_DSCRPCION FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND RRA_NMRO_CRTFCDO = ...; SELECT * FROM RSGOS_RCBOS_AVLOR WHERE RAV_CDGO_AMPRO = ... AND RAV_NMRO_CRTFCDO = ...
```

**Origen en la forma:** RIESGO_PERIODO_ANTERIOR (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L9787-L9930`
**Tablas:** `RSGOS_RCBOS_AMPRO`, `AMPROS_PRDCTO`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_CARGAR_PERIODO_RECIBOS`

### RN-NEW-71 · En recuperación se usa el concepto de recuperación y el valor constituido queda en cero

`calculo` · `directa` · confianza media · F10

**Descripción:** Variante de recuperación (RIESGO_PERIODO_ANTERIOR_R): el concepto asignado a VSN_CNCPTO_VLOR es VPR_VLOR_RCPRCION (concepto de recuperación asociado, vía join RSGOS_RCBOS_AVLOR con VLRES_PRDCTO por ramo y VPR_CDGO = RAV_CNCPTO_VLOR). SNA_VLOR_CNSTTDO, AMS_VLOR_CNSTTDO, DRV_VLOR_CNSTTDO y VSN_VLOR_CNSTTDO se fijan en 0; solo se acumula el valor avisado. DRV_ASGRDO no se asigna. Detalle tomado de la documentación.
**Por qué se clasificó así:** Variante de recuperación: concepto = VPR_VLOR_RCPRCION, constituidos en 0, solo avisado. Confianza media.

**Condición en la forma:**
```sql
SELECT a.*,b.* FROM RSGOS_RCBOS_AVLOR a, VLRES_PRDCTO b WHERE B.VPR_RAM_CDGO = P_RAV_RAM_CDGO AND A.RAV_CNCPTO_VLOR = B.VPR_CDGO ...; :VSN_CNCPTO_VLOR := VPR_VLOR_RCPRCION; :SNA_VLOR_CNSTTDO := 0; :AMS_VLOR_CNSTTDO := 0; :VSN.DRV_VLOR_CNSTTDO := 0; :VSN.VSN_VLOR_CNSTTDO := 0
```

**Origen en la forma:** RIESGO_PERIODO_ANTERIOR_R (PR_BUSCAR_RSGOS_VGNTES) · `fmt:L9933-L10076`
**Tablas:** `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`, `VLRES_PRDCTO`, `AMPROS_PRDCTO`
**Se implementa en:** `PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION`

### RN-NEW-72 · Al recalcular un concepto con mora dentro de la vigencia, los períodos dependen de la tarifa mensual

`calculo` · `directa` · confianza alta · F10

**Descripción:** PR_VALIDA_CONCEPTO recalcula un solo concepto (VSN_CNCPTO_VLOR) del amparo ya digitado. Con riesgo vigente y mora >= inicio de vigencia, usa el vigente: GLOBAL.PERIODOS períodos si TAP_TPO_TSA = 'M', 1 período en otro caso. No actualiza totales de AMS/SNA y siempre inicia AMS.SVE_VSN_VLOR_CNSTTDO = 0.
**Por qué se clasificó así:** PR_VALIDA_CONCEPTO recalcula un concepto: vigente con GLOBAL.PERIODOS si TAP_TPO_TSA='M', 1 período en otro caso.

**Condición en la forma:**
```sql
IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS) ELSE CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1)
```

**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10487-L10499`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_RECALCULAR_CONCEPTO_UNICO`

### RN-126-A · El primer período de un concepto del vigente cuenta 30 días por período si la tarifa es mensual

`calculo` · `directa` · confianza alta · F10

**Descripción:** Período 1 de un concepto desde el vigente: DRV_FCHA_DSDE1 = fecha, DRV_FCHA_HSTA1 = ADD_MONTHS(fecha, PRDOS) - 1, VSN_PRDOS = PRDOS, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * PRDOS, DRV_ASGRDO = RVL_VLOR. Si TAP_TPO_TSA = 'M' (tarifa mensual) DRV_DIAS1 = PRDOS * 30; en otro caso DRV_DIAS1 = 1. DRV_VLOR1 = DRV_VLOR_CNSTTDO en ambos casos.
**Por qué se clasificó así:** Período 1 de un concepto del vigente; DRV_DIAS1=PRDOS*30 si tarifa 'M', 1 en otro caso.

**Condición en la forma:**
```sql
IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS1 := PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO ELSE :VSN.DRV_DIAS1 := 1; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO
```

**Origen en la forma:** CONCEPTO_PERIODO_ACTUAL (PR_VALIDA_CONCEPTO) · `fmt:L10433-L10455`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO`

### RN-126-B · El segundo período desde recibos en modo mixto cuenta 30 días por período con tarifa mensual

`calculo` · `directa` · confianza alta · F10

**Descripción:** Período 2 de un concepto desde recibos (modo mixto): DRV_VLOR_CNSTTDO se promedia ponderando por períodos, VSN_PRDOS se incrementa en PRDOS, VSN_VLOR_CNSTTDO suma RAV_VLOR * PRDOS, DRV_FCHA_DSDE2 = fecha, DRV_FCHA_HSTA2 = ADD_MONTHS(fecha, PRDOS) - 1. Si TAP_TPO_TSA = 'M' DRV_DIAS2 = PRDOS * 30; en otro caso DRV_DIAS2 = 1. DRV_VLOR2 = RAV_VLOR en ambos casos. Cierra el cursor de recibos.
**Por qué se clasificó así:** Período 2 de un concepto desde recibos (modo mixto); DRV_DIAS2 según tarifa.

**Condición en la forma:**
```sql
IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS2 := PRDOS *30 ELSE :VSN.DRV_DIAS2 := 1; :VSN.DRV_VLOR2 := P_RSGOS_RCBOS_AVLOR.RAV_VLOR
```

**Origen en la forma:** CONCEPTO_PERIODO_ANTERIOR (PR_VALIDA_CONCEPTO) · `fmt:L10458-L10483`
**Tablas:** `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO`

### RN-NEW-73 · Al recalcular un concepto con mora anterior y recibo, se combinan vigente y recibos según tarifa

`calculo` · `directa` · confianza alta · F10

**Descripción:** PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y recibo a la fecha de mora: si el primer día del mes siguiente está en el vigente, con tarifa mensual (TAP_TPO_TSA = 'M') se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente más 1 de recibos desde la mora; con otra tarifa solo 1 período del vigente desde la mora. Si el mes siguiente no está en el vigente, con 'M' todos los GLOBAL.PERIODOS períodos desde recibos; con otra tarifa 1 período desde recibos.
**Por qué se clasificó así:** PR_VALIDA_CONCEPTO con mora anterior a la vigencia y recibo a la mora: reparto vigente/recibos según tarifa 'M' o no.

**Condición en la forma:**
```sql
IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS); CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1) ELSE CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1) ELSE (M: CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:GLOBAL.PERIODOS); otra: CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1))
```

**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10504-L10525`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_VGNTES_AVLOR`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RECALCULAR_CONCEPTO_UNICO`

### RN-NEW-74 · Mora anterior sin recibo: con tarifa distinta de mensual el concepto puede no recalcularse

`calculo` · `directa` · confianza alta · F10

**Descripción:** PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y sin recibo a la fecha de mora: si el mes siguiente está en el vigente, con 'M' se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente y con otra tarifa 1 período desde la mora. Si no, se busca recibo a la fecha del mes siguiente: con 'M' se cargan GLOBAL.PERIODOS - 1 períodos de recibos; con otra tarifa no se llama a ningún subprocedimiento y el concepto queda sin recalcular. Si no hay recibo tampoco, se informa que el seguro no está vigente.
**Por qué se clasificó así:** PR_VALIDA_CONCEPTO sin recibo a la mora. Hallazgo: con tarifa distinta de 'M' y mes siguiente con recibo, el concepto queda sin recalcular; decisión de la persona.

**Condición en la forma:**
```sql
ELSE CLOSE C_SRSGOS_RCBOS; IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN (M: CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS) / otra: CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1)) ELSE OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE) ... IF C_SRSGOS_RCBOS%FOUND THEN IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ANTERIOR(FCHA_SIGUIENTE,NUM_PERIODOS)
```

**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10527-L10547`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_VGNTES_AVLOR`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RECALCULAR_CONCEPTO_UNICO`

### RN-125 · Sin vigente ni recibos en la mora ni en el mes siguiente, se avisa que el seguro no estaba vigente

`estado` · `adaptada` · confianza alta · F10

**Descripción:** Si la mora es anterior a la vigencia actual, no hay recibo a la fecha de mora, el mes siguiente no está en el vigente y tampoco hay recibo en el mes siguiente, se informa que el seguro no estaba vigente en la mora (mensaje informativo, no aborta).
**En la API:** Si ni la mora ni el mes siguiente tienen vigencia ni recibo, el resultado incluye la advertencia 'El seguro no esta Vigente en la Fecha de Mora'; continúa.
**Por qué se clasificó así:** Mensaje 'I' con FALSE pasa a advertencia.

**Condición en la forma:**
```sql
ELSE MOSTRAR_MENSAJE('El seguro no esta Vigente en la Fecha de Mora','I',FALSE)
```

**Mensaje al usuario:** El seguro no esta Vigente en la Fecha de Mora
**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10544-L10546`
**Tablas:** `RSGOS_RCBOS`
**Se implementa en:** `PRC_RECALCULAR_CONCEPTO_UNICO`

### RN-NEW-75 · Sin riesgo vigente, el concepto se carga de los recibos si hay recibo a la fecha de mora

`calculo` · `directa` · confianza alta · F10

**Descripción:** PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente (posible retiro): si hay recibo a la fecha de mora se carga el concepto desde recibos con VSN_PRDOS períodos. No calcula retiro ni recuperación (diferencia con PR_BUSCAR_RSGOS_VGNTES). El cursor de recibos no se cierra.
**Por qué se clasificó así:** PR_VALIDA_CONCEPTO sin riesgo vigente: con recibo a la mora carga el concepto desde recibos con VSN_PRDOS; no calcula retiro ni recuperación. Cursor sin cerrar.

**Condición en la forma:**
```sql
ELSE OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS)
```

**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10554-L10560`
**Tablas:** `RSGOS_RCBOS`, `RSGOS_RCBOS_AVLOR`
**Se implementa en:** `PRC_RECALCULAR_CONCEPTO_UNICO`

### RN-127 · En el cambio de mora los períodos se recalculan según la mora si no hay adicionales

`calculo` · `adaptada` · confianza alta · F10

**Descripción:** En el cambio de fecha de mora (modo actualización) el número de períodos no es GLOBAL.PERIODOS sino el calculado con TRAER_PERIODOS(mora) (Mantis 67825). El cálculo solo se hace si GLOBAL.ADICIONALES = 'N'. Antes se reinician GLOBAL.GENERA = 'S', GLOBAL.YA_GENERO = 'S', retirada = 'N' y los acumulados AMS_VLOR_*, SNA_VLOR_*, DRV_VLOR_*, SUM_SNA_VLOR_* en 0.
**En la API:** En el cambio de fecha de mora los períodos son TRAER_PERIODOS(mora), no el valor por defecto; solo para amparo no adicional. El modo generación y los acumulados en 0 son estado interno del paquete.
**Por qué se clasificó así:** GLOBAL.ADICIONALES, GENERA y YA_GENERO son estado de pantalla (Mantis 67825).

**Condición en la forma:**
```sql
IF :GLOBAL.ADICIONALES = 'N' THEN PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE, V_PRDO)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12425-L12438`
**Se implementa en:** `PRC_RECARGAR_POR_CAMBIO_MORA`

### RN-NEW-76 · Cambio de mora sin amparo básico vigente carga períodos desde el mes siguiente a la mora

`calculo` · `directa` · confianza alta · F10

**Descripción:** Cambio de mora con mora >= inicio de vigencia y riesgo vigente sin amparo básico a la fecha (ENCONTRO = 'NO'): el mes siguiente es ADD_MONTHS(mora,1) (si el día es 1 no se ajusta). Si hay recibo a la fecha de mora, NUM_PERIODOS = TRAER_PERIODOS(mes siguiente). Con NUM_PERIODOS = 2 se carga 1 período del vigente desde el mes siguiente + 1 mes; en otro caso NUM_PERIODOS períodos desde el mes siguiente. Luego 1 período de recibos desde la mora y DESFASE = 'N'. A diferencia de PR_BUSCAR_RSGOS_VGNTES, no marca SNA_DSCRPCION_ESTDO = 'A' ni AMBOS.
**Por qué se clasificó así:** Cambio de mora con mora >= vigencia y sin amparo básico: mes siguiente ADD_MONTHS(mora,1); no marca aviso 'A' ni AMBOS, a diferencia de R-G4-005.

**Condición en la forma:**
```sql
IF ENCONTRO = 'NO' THEN FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1); ... IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE, V_PRDO); IF NUM_PERIODOS = 2 THEN FCHA_SIGUIENTE := ADD_MONTHS(FCHA_SIGUIENTE, 1); RIESGO_PERIODO_ACTUAL(1, FCHA_SIGUIENTE, ENCONTRO) ELSE RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO); RIESGO_PERIODO_ANTERIOR(1, :DVA_FCHA_MRA); DESFASE := 'N'
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12443-L12471`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_VGNTES_AMPRO`, `RSGOS_RCBOS_AMPRO`
**Se implementa en:** `PRC_RECARGAR_POR_CAMBIO_MORA`

### RN-NEW-77 · Mora anterior a la vigencia actual carga el vigente y mueve la mora al inicio de vigencia

`calculo` · `directa` · confianza alta · F10

**Descripción:** Cambio de mora con mora anterior a la vigencia actual: FCHA_SIGUIENTE = RVI_FCHA_DSDE_ACTUAL y los períodos se calculan con TRAER_PERIODOS sobre esa fecha, cargando el vigente. Si no hay amparo básico (ENCONTRO = 'NO') y hay recibo a la fecha de inicio de la vigencia actual, se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde la fecha de aumento y 1 período de recibos desde RVI_FCHA_DSDE_ACTUAL, DESFASE = 'N', y la mora se mueve al inicio de la vigencia actual. La llamada a TRAER_PERIODOS para NUM_PERIODOS se sobrescribe de inmediato con GLOBAL.PERIODOS - 1.
**Por qué se clasificó así:** Cambio de mora con mora anterior a la vigencia: FCHA_SIGUIENTE = inicio de vigencia actual; la llamada a TRAER_PERIODOS se sobrescribe de inmediato (hallazgo); la mora se mueve al inicio de vigencia.

**Condición en la forma:**
```sql
IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL; ... IF ENCONTRO = 'NO' THEN ... NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO); RIESGO_PERIODO_ANTERIOR(1, P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL); DESFASE := 'N'; :DVA_FCHA_MRA := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12476-L12516`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `RSGOS_VGNTES_AMPRO`
**Se implementa en:** `PRC_RECARGAR_POR_CAMBIO_MORA`

### RN-NEW-78 · Sin riesgo vigente, con recibo a la fecha de mora se marca retiro, y sin recibo se busca el estudio

`calculo` · `directa` · confianza alta · F10

**Descripción:** Cambio de mora de una solicitud sin riesgo vigente: si hay recibo a la fecha de mora se marca retirada = 'S' y se cargan PERIODOS (de TRAER_PERIODOS) períodos desde recibos; si no hay recibo se invoca BUSCA_ESTUDIO (variante que solo informa, asigna póliza y no abre PAGE_2). No se informa 'La solicitud se encuentra retirada.' ni se calcula la recuperación.
**Por qué se clasificó así:** Cambio de mora sin riesgo vigente: con recibo se marca retirada='S' y carga PERIODOS desde recibos; sin recibo, BUSCA_ESTUDIO (sin PAGE_2). No informa 'retirada' ni calcula recuperación.

**Condición en la forma:**
```sql
ELSE OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN retirada := 'S'; RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA) ELSE BUSCA_ESTUDIO
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12517-L12531`
**Tablas:** `RSGOS_RCBOS`, `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`, `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_RECARGAR_POR_CAMBIO_MORA`

### RN-NEW-79 · Los subprocedimientos del cambio de mora difieren en retiro, orden de conceptos y acumulados

`calculo` · `directa` · confianza media · F10

**Descripción:** Variantes de los subprocedimientos en DIF_MRA: RIESGO_PERIODO_ANTERIOR usa la variable local RETIRADA; con 'N' suma al acumulado solo si AMS_CDGO_AMPRO ya es el mismo amparo y con 'S' (retiro) asigna el valor mensual sin multiplicar por períodos (VSN_PRDOS = 1, PERIODOS = 1); ordena RSGOS_RCBOS_AVLOR por RAV_CNCPTO_VLOR (Mantis 75579, GGM 20/08/2019, evita duplicar conceptos); no tiene variante _R. RIESGO_PERIODO_ACTUAL declara ENCONTRO como OUT, usa TRUNC(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE (sin TRUNC del parámetro), el NEXT_RECORD del bucle de amparos está comentado y ordena por RVL_CNCPTO_VLOR (Mantis 75579). Detalle tomado de la documentación.
**Por qué se clasificó así:** Variantes de RIESGO_PERIODO_ANTERIOR/ACTUAL en DIF_MRA (retirada local, orden por concepto, Mantis 75579). Confianza media; detalle tomado de la documentación.

**Condición en la forma:**
```sql
retirada = 'S' → VSN_PRDOS := 1; PERIODOS := 1; ORDER BY RAV_CNCPTO_VLOR / ORDER BY RVL_CNCPTO_VLOR
```

**Origen en la forma:** RIESGO_PERIODO_ANTERIOR / RIESGO_PERIODO_ACTUAL (PR_BUSCAR_RSGOS_VGNTES_DIF_MRA) · `fmt:L12090-L12281, fmt:L12309-L12421`
**Tablas:** `RSGOS_RCBOS_AMPRO`, `RSGOS_RCBOS_AVLOR`, `RSGOS_VGNTES_AMPRO`, `RSGOS_VGNTES_AVLOR`, `AMPROS_PRDCTO`
**Se implementa en:** `PRC_RECARGAR_POR_CAMBIO_MORA`

### RN-128-A · El máximo indemnizable es de 2 períodos y se recortan salvo solicitudes exceptuadas

`calculo` · `directa` · confianza alta · F10

**Descripción:** El máximo indemnizable es de 2 períodos. Si PERIODOS >= 2 y el día de la mora es distinto de 1 (siniestro fraccionado) se recortan los períodos de los conceptos VSN y se calcula el desfase; si no, con PERIODOS > 1 (mora día 1) se recortan solo cuando PERIODOS > 2. Ambas ramas se omiten para las solicitudes exceptuadas (RN-129).
**Por qué se clasificó así:** Máximo indemnizable de 2 períodos; recorte según siniestro fraccionado (mora día distinto de 1) o no.

**Condición en la forma:**
```sql
IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA,'DD')) != 1 THEN ... ELSIF PERIODOS > 1 THEN ... IF PERIODOS > 2 THEN
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12535-L12537, fmt:L12759-L12768`
**Se implementa en:** `PRC_DECIDIR_RECORTE_PERIODOS`

### RN-129 · Las solicitudes de un rango configurado consultadas por un rol específico no se recortan

`seguridad` · `adaptada` · confianza alta · F10

**Descripción:** Excepción hardcodeada: las solicitudes del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE a CNF_SOLICITUD_EXCEPCION_HASTA; en la forma 1900000 a 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION; en la forma GLOBAL.ROL = '9') no se recortan (rama null). La excepción aparece dos veces, en la rama de siniestro fraccionado y en la de no fraccionado.
**En la API:** Las solicitudes dentro del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE y CNF_SOLICITUD_EXCEPCION_HASTA, hoy 1900000 y 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION, hoy '9') no se recortan a 2 períodos. El rol viene del usuario de entrada.
**Por qué se clasificó así:** DA-14: rol y rango de solicitudes pasan a configuración. Valores actuales: rol '9', rango 1900000 a 1930000.

**Condición en la forma:**
```sql
(:dva_nmro_slctud >= CNF_SOLICITUD_EXCEPCION_DESDE and :dva_nmro_slctud <= CNF_SOLICITUD_EXCEPCION_HASTA) and ROL_USUARIO = CNF_ROL_EXCEPCION THEN null
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12536-L12538, fmt:L12762-L12764`
**Se implementa en:** `PRC_DECIDIR_RECORTE_PERIODOS`
**Preguntas abiertas:** D-01: Origen de las constantes C_CNF_*.

### RN-128-B · Siniestro fraccionado con vencimiento desde el día 15 del mes siguiente deja 1 o 2 períodos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Siniestro fraccionado cuyo vencimiento a 2 meses cae en o después del día 15 del mes siguiente al actual (ADD_MONTHS(mora,2) >= 15 del mes de SYSDATE+1): se recorren los conceptos VSN. Con PERIODOS = 2 se deja 1 período de 30 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,1)-1) y se vacía el período 2. Con PERIODOS mayor se deja 2 períodos de 60 días (DRV_FCHA_HSTA1 = ADD_MONTHS(DSDE1,2)-1), también sin período 2, solo si el período contable no ha cerrado (regla RN-132).
**Por qué se clasificó así:** Fraccionado con vencimiento a 2 meses en o después del día 15 del mes siguiente: 1 período de 30 días (PERIODOS=2) o 2 de 60 días.

**Condición en la forma:**
```sql
if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then LOOP IF PERIODOS = 2 THEN :VSN_PRDOS := 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS2 := 0; :VSN.DRV_VLOR2 := 0 ELSE ... :VSN_PRDOS := 2; :VSN.DRV_DIAS1 := 60; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12543-L12567`
**Se implementa en:** `PRC_RECORTAR_FRACCIONADO_CIERRE`

### RN-132 · Siniestro fraccionado con más de 2 períodos se recorta solo si el período contable es posterior

`estado` · `directa` · confianza alta · F10

**Descripción:** En el siniestro fraccionado con PERIODOS > 2, si el período contable (V_PRDO, formato MMYYYY, devuelto por TRAER_PERIODOS) es posterior al mes actual se recortan a 2 períodos; en otro caso se rechaza pidiendo consultar al administrador. CORRECCIÓN (H-11): en la forma V_PRDO nunca se asignaba, la comparación era nula y siempre se rechazaba; ahora se asigna y el recorte funciona como la forma pretendía. El mensaje concatena PERIODOS y DRV_FCHA_DSDE1.
**Por qué se clasificó así:** DA-17 (H-11): decisión del aprobador: asignar el período contable para activar el recorte a 2 períodos. Cambia el comportamiento actual (hoy siempre rechaza con PERIODOS > 2 en fraccionados).

**Condición en la forma:**
```sql
IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN ... ELSE MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE)
```

**Mensaje al usuario:** Consulte al administrador del sistema # Periodos: <periodos> <DRV_FCHA_DSDE1>
**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12557-L12567`
**Se implementa en:** `PRC_DECIDIR_RECORTE_PERIODOS`

### RN-128-C · El recorte del siniestro fraccionado ajusta los valores constituidos y avisados acumulados

`calculo` · `directa` · confianza alta · F10

**Descripción:** Ajuste de acumulados en el recorte del siniestro fraccionado (ambas ramas): si SNA_DSCRPCION_ESTDO != 'A', VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO se reducen en DRV_VLOR_CNSTTDO * (PERIODOS - 2). Con aumento ('A'), si el concepto es '01' los acumulados constituidos se ponen en 0 y luego se suman DRV_VLOR_CNSTTDO * VSN_PRDOS. En ambos casos AMS_/SNA_/SUM_SNA_VLOR_AVSDO = su valor constituido. El código está duplicado literalmente en las dos ramas del fraccionado.
**Por qué se clasificó así:** Ajuste de acumulados del recorte fraccionado según marca 'A'; código duplicado literalmente en dos ramas.

**Condición en la forma:**
```sql
IF :SNA_DSCRPCION_ESTDO != 'A' THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO - (:DRV_VLOR_CNSTTDO * (PERIODOS - 2)) ELSE IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0 END IF; :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO + (:DRV_VLOR_CNSTTDO * :VSN_PRDOS); :AMS_VLOR_AVSDO := :AMS_VLOR_CNSTTDO
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12570-L12597`
**Se implementa en:** `PRC_AJUSTAR_ACUMULADOS_RECORTE`

### RN-130 · El desfase del concepto 01 en siniestro fraccionado se calcula con la mora de hace dos meses

`calculo` · `directa` · confianza alta · F10

**Descripción:** Desfase del concepto '01' en el siniestro fraccionado: si la mora es anterior al mismo día de hace dos meses, DVA_VLOR_DSFSE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS - 1) y DVA_DIAS_DSFSE = ((PERIODOS - VSN_PRDOS) * 30) - 30; en otro caso con concepto '01' ambos en 0. Para los demás conceptos VALOR_DESFASE = 0. Luego DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE.
**Por qué se clasificó así:** Desfase del concepto '01' en fraccionado (resta 1 período y 30 días).

**Condición en la forma:**
```sql
IF :VSN_CNCPTO_VLOR = '01' AND :DVA_FCHA_MRA < TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS - 1); :DVA_VLOR_DSFSE := VALOR_DESFASE; :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30; ELSIF :VSN_CNCPTO_VLOR = '01' THEN :DVA_VLOR_DSFSE := 0; :DVA_DIAS_DSFSE := 0
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12599-L12615`
**Se implementa en:** `PRC_RECORTAR_FRACCIONADO_ANTERIOR`

### RN-131 · Con mora de hace dos meses o más el período 1 se reubica a esa fecha y se recalculan los períodos

`calculo` · `directa` · confianza alta · F10

**Descripción:** Si en el siniestro fraccionado la mora es menor o igual al mismo día de hace dos meses, el período 1 se reubica a ese día de hace dos meses (DRV_FCHA_DSDE1). Con período 2 presente, DRV_FCHA_DSDE2 = DSDE1 + 1 mes, HSTA2 = DSDE2 + 1 mes - 1 y HSTA1 = DSDE1 + 1 mes - 1; sin período 2, HSTA1 = DSDE1 + 2 meses - 1.
**Por qué se clasificó así:** Reubicación del período 1 al mismo día de hace dos meses si la mora es menor o igual.

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA <= TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY'); IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1); ...
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12616-L12632`
**Se implementa en:** `PRC_RECORTAR_FRACCIONADO_ANTERIOR`

### RN-128-D · Siniestro fraccionado con vencimiento antes del día 15 se recorta a 2 períodos según haya aumento

`calculo` · `directa` · confianza media · F10

**Descripción:** Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al día 15 del mes siguiente (ELSE de la regla de cierre): se recorren los conceptos con VSN_PRDOS = 2. Sin aumento (SNA_DSCRPCION_ESTDO nulo o distinto de 'A'): DRV_FCHA_HSTA1 = DSDE1 + 2 meses - 1, DRV_DIAS1 = 60 y período 2 vacío. Con aumento ('A'): DRV_FCHA_DSDE1 = mora, HSTA1 = DSDE1 + 1 mes - 1, DRV_DIAS1 = 30, DRV_DIAS2 = 30. Si existe período 2, DSDE2 = HSTA1 + 1 y HSTA2 = DSDE2 + 1 mes - 1. Aplican después los ajustes de acumulados (RN-128), desfase (RN-130) y reubicación (RN-131).
**Por qué se clasificó así:** Fraccionado con vencimiento anterior al día 15 del mes siguiente: 2 períodos de 60 días (o 30+30 con aumento 'A'). Confianza media.

**Condición en la forma:**
```sql
else go_block('vsn'); LOOP :VSN_PRDOS := 2; IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A' THEN :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1; :VSN.DRV_DIAS1 := 60 ELSE :VSN.DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1; :VSN.DRV_DIAS1 := 30; :VSN.DRV_DIAS2 := 30
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12648-L12756`
**Se implementa en:** `PRC_RECORTAR_FRACCIONADO_ANTERIOR`

### RN-133 · Si el período 2 termina en febrero de año bisiesto se suma un día

`calculo` · `directa` · confianza alta · F10

**Descripción:** Año bisiesto (Mantis 42975, GGM 26/02/2016): si el fin del período 2 (DRV_FCHA_HSTA2) cae en febrero y F_ESBISIESTO devuelve 'S', se suma un día. Aparece en dos puntos de la rama del fraccionado sin cierre cercano (al calcular DSDE2/HSTA2 y al reubicar el período).
**Por qué se clasificó así:** Año bisiesto (Mantis 42975): suma un día si HSTA2 cae en febrero y F_ESBISIESTO='S'.

**Condición en la forma:**
```sql
IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN :VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2 + 1
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12671-L12673, fmt:L12735-L12737`
**Se implementa en:** `PRC_RECORTAR_FRACCIONADO_ANTERIOR`

### RN-128-E · Siniestro no fraccionado con más de 2 períodos se recorta a 2 y se recalculan fechas y acumulados

`calculo` · `directa` · confianza alta · F10

**Descripción:** Siniestro no fraccionado (mora día 1) con PERIODOS > 2: se recortan a VSN_PRDOS = 2 por concepto. Con SNA_DSCRPCION_ESTDO nulo, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * 2 y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO suman DRV_ASGRDO * VSN_PRDOS (Mantis/GGM 04/02/2013); si no es nulo, suman DRV_VLOR_CNSTTDO * VSN_PRDOS. Para el concepto '01' los acumulados constituidos se ponen primero en 0. AMS_/SNA_/SUM_SNA_VLOR_AVSDO toman el valor constituido. Después se recalculan DRV_FCHA_DSDE1 = ADD_MONTHS(HSTA1,-2)+1 y se reducen DRV_DIAS2 en 30 (si <> 0) y HSTA2 en 1 mes (si no es nulo).
**Por qué se clasificó así:** No fraccionado (mora día 1) con PERIODOS>2: recorte a 2 y ajuste de acumulados (DRV_ASGRDO si no hay marca 'A').

**Condición en la forma:**
```sql
IF PERIODOS > 2 THEN LOOP :VSN_PRDOS := 2; IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0; ... END IF; IF :SNA_DSCRPCION_ESTDO IS NULL THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO + (:DRV_ASGRDO * :VSN_PRDOS) ELSE ... (:DRV_VLOR_CNSTTDO * :VSN_PRDOS); :VSN.DRV_FCHA_DSDE1 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1, -2) + 1
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12767-L12833`
**Se implementa en:** `PRC_RECORTAR_NO_FRACCIONADO`

### RN-128-F · El desfase del siniestro no fraccionado con más de 2 períodos no resta períodos ni días adicionales

`calculo` · `directa` · confianza alta · F10

**Descripción:** Desfase del siniestro no fraccionado con PERIODOS > 2: VALOR_DESFASE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS), válido solo para el concepto '01' (para el resto 0 y AMS_VLOR_AVSDO se reinicia a 0 para el '01'). Para el concepto '01' DVA_VLOR_DSFSE = VALOR_DESFASE y DVA_DIAS_DSFSE = (PERIODOS - VSN_PRDOS) * 30. DRV_DIAS1 = DRV_DIAS1 - DVA_DIAS_DSFSE. A diferencia del fraccionado (RN-130), no resta 1 período ni 30 días.
**Por qué se clasificó así:** Desfase del no fraccionado; no resta 1 período ni 30 días, a diferencia de RN-130 (hallazgo de diferencia).

**Condición en la forma:**
```sql
VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS); IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_AVSDO := 0 ELSE VALOR_DESFASE := 0 END IF; IF :VSN_CNCPTO_VLOR = '01' THEN :DVA_VLOR_DSFSE := VALOR_DESFASE; :DVA_DIAS_DSFSE := (PERIODOS - :VSN_PRDOS) * 30 END IF; :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12797-L12810`
**Se implementa en:** `PRC_RECORTAR_NO_FRACCIONADO`

### RN-NEW-80 · El número de períodos son los meses de 30 días entre la mora y el cierre del período contable

`calculo` · `directa` · confianza alta · F10

**Descripción:** Número de períodos (TRAER_PERIODOS): meses de 30 días entre la mora y el último día del período contable vigente (PKG_SINIESTROS.FUN_CONSULTA_PERIODO(póliza, clase, ramo), formato MMYYYY): DIAS = FU_RESTA_MES30(último día del período, mora, MENSAJE) y PERIODOS = ROUND(DIAS / 30), entero. Si no hay período devuelve 0. Si FU_RESTA_MES30 devuelve MENSAJE no nulo devuelve 0. CORRECCIÓN (H-11): además devuelve el período contable consultado (MMYYYY) como salida V_PRDO, que la forma nunca asignaba; lo usa R-G4-050.
**Por qué se clasificó así:** DA-11 y DA-17 (H-11): el redondeo a entero queda explícito (la forma lo hacía al asignar a NUMBER(4)) y se asigna el período contable en la salida V_PRDO.

**Condición en la forma:**
```sql
PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); V_PRDO := PERIODO_ACTUAL; FECHA_FINAL := LAST_DAY(TO_DATE('01'||PERIODO_ACTUAL,'DDMMYYYY')); DIAS := FU_RESTA_MES30(FECHA_FINAL,MORA,MENSAJE); PERIODOS := ROUND(DIAS/30)
```

**Origen en la forma:** TRAER_PERIODOS · `fmt:L12865-L12880`
**Se implementa en:** `PRC_CARGAR_PERIODO_CONTABLE`

### RN-NEW-81 · Un error al consultar el período contable se informa y aborta el cálculo de períodos

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Si falla la consulta del período contable en TRAER_PERIODOS se informa error con el texto de SQLERRM y se aborta.
**Por qué se clasificó así:** Error al consultar el período contable es bloqueante.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN PERIODO_ACTUAL := NULL; MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE)
```

**Mensaje al usuario:** Error en la consulta del periodo..
**Origen en la forma:** TRAER_PERIODOS · `fmt:L12866-L12871`
**Se implementa en:** `PRC_CARGAR_PERIODO_CONTABLE`

### RN-NEW-82 · En pólizas individuales la vigencia se consulta en SIMON a la fecha de mora

`integracion` · `directa` · confianza alta · F10

**Descripción:** UP_VLDAR_RGSTRO_SNSTRO, solo para pólizas individuales (TIPO_POLIZA = 'I'): consulta la póliza vigente en SIMON a la fecha de mora (SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR) y lee inicio y fin de vigencia de POLIZAS_SIMON (última SECUENCIA) en DVA.VIGENCIA_INICIAL y DVA.FCHA_HSTA_ACTUAL. Si no hay fila, aborta con error (aunque la causa real sea que SIMON no tenga la póliza). Si la póliza se encuentra se asigna SNA_POLIZA_SIMON. Al inicio se pone GLOBAL.VLDO = 'N'.
**Por qué se clasificó así:** UP_VLDAR_RGSTRO_SNSTRO para pólizas 'I': vigencia desde SIMON a la mora; sin fila aborta con mensaje de otra sucursal (hallazgo: mensaje no corresponde a la causa).

**Condición en la forma:**
```sql
IF :TIPO_POLIZA = 'I' THEN V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON, IP_FECSINI => :DVA.DVA_FCHA_MRA); SELECT FECHA_INICIO_VIGENCIA, FECHA_FINAL_VIGENCIA INTO :DVA.VIGENCIA_INICIAL, :DVA.FCHA_HSTA_ACTUAL FROM POLIZAS_SIMON A WHERE A.POLIZA_SIMON = V_PLZA_SMON AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA) ...); EXCEPTION WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal
**Origen en la forma:** UP_VLDAR_RGSTRO_SNSTRO · `fmt:L15312-L15334`
**Tablas:** `POLIZAS_SIMON`
**Se implementa en:** `PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL`
**Preguntas abiertas:** D-06: RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMI; D-10: Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVED

### RN-NEW-83 · En póliza individual con mora tras el inicio de vigencia el siniestro se recorta a un período

`calculo` · `directa` · confianza alta · F10

**Descripción:** UP_VLDAR_RGSTRO_SNSTRO recorta el siniestro a un solo período (mes de la mora) cuando la mora es posterior al inicio de vigencia de la póliza individual y la fecha hasta del período 1 supera VIGENCIA_FINAL: GLOBAL.VLDO = 'S', y por cada concepto VSN_PRDOS = 1, DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1) - 1, DRV_DIAS1 = HSTA1 - DSDE1 + 1 y período 2 vacío. Hallazgo: lee DVA.VIGENCIA_FINAL pero asigna DVA.FCHA_HSTA_ACTUAL (ítems distintos). Con VLDO = 'S' se omite la validación de Mantis 68851 en KEY-COMMIT.
**Por qué se clasificó así:** Recorte a un período cuando HSTA1 supera VIGENCIA_FINAL (VLDO='S'). Hallazgo: lee DVA.VIGENCIA_FINAL y asigna DVA.FCHA_HSTA_ACTUAL (ítems distintos); GLOBAL.VLDO pasa a valor calculado.

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN :GLOBAL.VLDO := 'S'; LOOP :VSN.VSN_PRDOS := 1; :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :DRV_FCHA_HSTA1 := ADD_MONTHS(:DVA_FCHA_MRA,1) - 1; :VSN.DRV_DIAS1 := (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1; :VSN.DRV_DIAS2 := 0
```

**Origen en la forma:** UP_VLDAR_RGSTRO_SNSTRO · `fmt:L15335-L15355`
**Tablas:** `POLIZAS_SIMON`
**Se implementa en:** `PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL`

## F11 (39)

### RN-083 · En pólizas sin SIMON se rechaza un concepto de recuperación al validar el concepto

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Al validar el concepto VSN, si la poliza no es SIMON (cuenta de PLZAS con NVL(POL_POLIZA_SIMON,0) = 0 devuelve 0 filas) y el concepto es de recuperacion (VPR_ESTDO_CNTA = 'R'), se rechaza. Nota (gotcha 2): EXISTE solo se asigna dentro del IF EXISTE_P = 0.
**Por qué se clasificó así:** Póliza no SIMON no admite conceptos de recuperación 'R'. Hallazgo: EXISTE solo se asigna dentro del IF (gotcha 2).

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO EXISTE_P FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA AND NVL(POL_POLIZA_SIMON,0) = 0; IF NVL(EXISTE_P,0) = 0 THEN SELECT COUNT(8) INTO EXISTE FROM VLRES_PRDCTO WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'R'; IF NVL(EXISTE,0) > 0
```

**Mensaje al usuario:** La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) · `fmt:L7175-L7230`
**Tablas:** `PLZAS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA`

### RN-084 · La póliza de desempleo no admite conceptos de recuperación, salvo si tiene SIMON

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Poliza de desempleo (MARCA_POLIZA = 'D') no admite conceptos de recuperacion. EXISTE se asigna solo cuando EXISTE_P = 0, por lo que en la practica el bloqueo aplica unicamente a polizas sin SIMON; si EXISTE queda NULL el chequeo nunca dispara (gotchas 2 y 3 de F11).
**Por qué se clasificó así:** Póliza de desempleo ('D') no admite conceptos de recuperación. Hallazgo: EXISTE puede quedar NULL y el chequeo no dispara (gotchas 2 y 3 de F11).

**Condición en la forma:**
```sql
:MARCA_POLIZA = 'D' AND NVL(EXISTE,0) > 0
```

**Mensaje al usuario:** La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) · `fmt:L7175-L7230`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA`

### RN-NEW-88 · Al validar el concepto se describe y, en captura manual, se buscan y validan sus datos

`integracion` · `adaptada` · confianza alta · F11

**Descripción:** Despues de las restricciones de tipo de poliza, el WHEN-VALIDATE-ITEM de VSN_CNCPTO_VLOR describe el concepto (PR_DESCRIBE_CONCEPTO). Si GLOBAL.GENERA = 'N' (captura manual) ejecuta ademas PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO (el detalle esta en F10/F13). Con GENERA = 'S' (carga automatica) se omiten. KEY-NEXT-ITEM tambien llama PR_DESCRIBE_CONCEPTO y next_item. Cualquier error no controlado: mensaje con prefijo y aborta.
**En la API:** En captura manual de conceptos se describe el concepto y se ejecutan PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONCEPTO; en la carga automática se omiten.
**Por qué se clasificó así:** Depende de GLOBAL.GENERA (pantalla); pasa a parámetro de modo.

**Condición en la forma:**
```sql
PR_DESCRIBE_CONCEPTO; IF :GLOBAL.GENERA = 'N' THEN PR_BUSCA_CONCEPTO_SNSTRO; PR_VALIDA_CONCEPTO
```

**Mensaje al usuario:** Error en vsn_cncpto_vlor  ‖SQLERRM
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) | KEY-NEXT-ITEM (VSN.VSN_CNCPTO_VLOR) · `fmt:L7175-L7230, fmt:L7169-L7171`
**Se implementa en:** `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`
**Preguntas abiertas:** D-12: Modo de carga de conceptos en el amparo basico.

### RN-NEW-90 · Los conceptos elegibles dependen del ramo, el amparo y el estado de cuenta

`validacion_campo` · `adaptada` · confianza media · F11

**Descripción:** La LOV CGFK$VSN_CNCPTO_VLOR lista los conceptos permitidos por ramo y amparo (VLRES_AMPRO_PRDCTO con VLRES_PRDCTO), excluye el concepto igual a su concepto base (vpr_cdgo <> vpr_vlor_base) y filtra por estado de cuenta: con TOOLBAR.RETIRADA = 'S' lista todos y en otro caso solo los 'R'. El concepto no se puede cambiar una vez creado (Update Allowed = No). En el fuente aparece vpr_vlor_base en el WHERE y vpr_vlor_bse en el SELECT (H-13).
**En la API:** El concepto debe estar permitido para el ramo y amparo (VLRES_AMPRO_PRDCTO), distinto de su concepto base; si la solicitud no está retirada solo se aceptan conceptos con VPR_ESTDO_CNTA 'R'.
**Por qué se clasificó así:** Nace de la LOV; H-13: WHERE usa vpr_vlor_base y SELECT vpr_vlor_bse. Confianza media.

**Condición en la forma:**
```sql
var.var_ram_cdgo = :vsn_ram_cdgo AND var.var_cdgo_ampro = :vsn_cdgo_ampro AND vpr_cdgo <> vpr_vlor_base AND vpr.vpr_estdo_cnta LIKE DECODE(:retirada,'S','%','R')
```

**Origen en la forma:** LOV CGFK$VSN_CNCPTO_VLOR · `fmt:L15415`
**Tablas:** `VLRES_AMPRO_PRDCTO`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTO_PRODUCTO`
**Decisiones del aprobador:** DA-38: el filtro de estado de cuenta R de RN-NEW-90 aplica solo a los conceptos digitados (D-8)

### RN-086 · Cambiar los periodos del canon a un valor distinto de 2 solo informa al usuario

`validacion_campo` · `adaptada` · confianza alta · F11

**Descripción:** El canon ('01') normalmente se paga en 2 periodos. Cambiar los periodos a un valor distinto de 2 y de 0 sin cambio de fecha de mora (CAMBIO_FECHA = 'N') solo informa: con RETIRO = 'S' y SNA_DSCRPCION_ESTDO NULL muestra mensaje informativo (tipo I, FALSE, no bloquea); con RETIRO = 'N' y SNA_DSCRPCION_ESTDO = 'A' no hace nada. La rama antigua que pedia cambiar la fecha de mora esta comentada.
**En la API:** Si el canon '01' se informa con períodos distintos de 2 y 0, sin cambio de fecha de mora, retiro y sin marca 'A', el resultado incluye la advertencia 'No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.'; con RETIRO='N' y marca 'A' no hace nada.
**Por qué se clasificó así:** Mensaje 'I' con FALSE; depende de CAMBIO_FECHA y RETIRO (pantalla).

**Condición en la forma:**
```sql
:VSN_CNCPTO_VLOR = '01' AND :VSN_PRDOS != 2 AND :VSN_PRDOS != 0 AND :GLOBAL.CAMBIO_FECHA = 'N' AND :GLOBAL.RETIRO = 'S' AND :SNA_DSCRPCION_ESTDO IS NULL
```

**Mensaje al usuario:** No puede cambiar los períodos. El sistema ha detectado un retiro del seguro.
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) · `fmt:L7283-L7326`
**Se implementa en:** `PRC_VALIDAR_PERIODOS_CONCEPTO`

### RN-088 · En conceptos con estado de cuenta S la fecha desde debe igualar la fecha de mora

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Para conceptos cuyo estado de cuenta es 'S' (VLRES_PRDCTO.VPR_ESTDO_CNTA), VSN_FCHA_DSDE debe ser igual a la fecha de mora.
**Por qué se clasificó así:** Para conceptos con estado de cuenta 'S', VSN_FCHA_DSDE debe ser igual a la mora.

**Condición en la forma:**
```sql
:VSN_FCHA_DSDE IS NOT NULL AND EXISTE > 0 (SELECT COUNT(8) FROM VLRES_PRDCTO WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S') AND :VSN_FCHA_DSDE != :DVA_FCHA_MRA
```

**Mensaje al usuario:** La fecha desde no puede ser diferente a la fecha mora
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) · `fmt:L7678-L7699`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_FECHAS_CONCEPTO`
**Preguntas abiertas:** D-09: VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-9

### RN-089 · En los demás conceptos la fecha desde no puede ser futura

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Para los demas conceptos (estado de cuenta distinto de 'S'), VSN_FCHA_DSDE no puede ser futura.
**Por qué se clasificó así:** Para los demás conceptos VSN_FCHA_DSDE no puede ser futura.

**Condición en la forma:**
```sql
:VSN_FCHA_DSDE IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_DSDE > trunc(SYSDATE)
```

**Mensaje al usuario:** La fecha desde no puede ser mayor a la fecha actual
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE) · `fmt:L7678-L7699`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_FECHAS_CONCEPTO`

### RN-090 · En conceptos con estado de cuenta S la fecha hasta no supera la mora más los periodos

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA no puede superar la fecha de mora mas los periodos menos un dia.
**Por qué se clasificó así:** Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA <= mora + períodos - 1.

**Condición en la forma:**
```sql
:VSN_FCHA_HSTA IS NOT NULL AND EXISTE > 0 AND :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1
```

**Mensaje al usuario:** La fecha hasta no puede ser mayor a la mora mas los periodos
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) · `fmt:L7711-L7735`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_FECHAS_CONCEPTO`
**Preguntas abiertas:** D-09: VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-9

### RN-091-A · En los demás conceptos la fecha hasta no puede ser futura

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** Otros conceptos: VSN_FCHA_HSTA no puede ser futura.
**Por qué se clasificó así:** Otros conceptos: VSN_FCHA_HSTA no puede ser futura.

**Condición en la forma:**
```sql
:VSN_FCHA_HSTA IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_HSTA > TRUNC(SYSDATE)
```

**Mensaje al usuario:** La fecha hasta no puede ser mayor a la fecha actual
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) · `fmt:L7711-L7735`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_FECHAS_CONCEPTO`

### RN-091-B · La fecha hasta de un concepto no puede ser anterior a su fecha desde

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** En todos los conceptos, VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE.
**Por qué se clasificó así:** En todos los conceptos VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE.

**Condición en la forma:**
```sql
:VSN_FCHA_HSTA IS NOT NULL AND :VSN_FCHA_HSTA < :VSN_FCHA_DSDE
```

**Mensaje al usuario:** La fecha hasta no puede ser menor a la fecha desde
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA) · `fmt:L7711-L7735`
**Se implementa en:** `PRC_VALIDAR_FECHAS_CONCEPTO`

### RN-172 · Un concepto de siniestro con aumento exige un concepto de recuperación mensual base

`precondicion` · `directa` · confianza alta · F11

**Descripción:** Un concepto de siniestro (VPR_TPO_VLOR = 'S') cuyo valor avisado mensual supera al constituido, en aviso normal (SNA_DSCRPCION_ESTDO NULL), exige que tenga concepto de recuperacion mensual base (VPR_VLOR_BSE). Si no lo tiene, aborta. La regla vive en POST-UPDATE; el doc la ubica tambien en POST-INSERT, donde el codigo de la rama inicial no se pudo leer completo.
**Por qué se clasificó así:** Concepto 'S' con avisado mensual > constituido en aviso normal exige concepto de recuperación mensual base (VPR_VLOR_BSE); si no, error.

**Condición en la forma:**
```sql
IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
```

**Mensaje al usuario:** No Existe el Concepto de Recuperacion Mensual para ‖:DSP_DSCRPCION
**Origen en la forma:** POST-UPDATE (VSN) | POST-INSERT (VSN) · `fmt:L6394-L6588, fmt:L6592-L6820`
**Se implementa en:** `PRC_VALIDAR_RECUPERACION_MENSUAL_BASE`

### RN-181 · No se borra un concepto de un siniestro objetado

`estado` · `directa` · confianza alta · F11

**Descripción:** No se puede borrar un concepto de un siniestro objetado (cuenta de AVSOS_SNSTROS con SNA_ESTDO_PGO = '03' para el item y la fecha de siniestro). El mensaje cambia si ademas el concepto existe en un recibo de caja.
**Por qué se clasificó así:** No se borra concepto de siniestro objetado (SNA_ESTDO_PGO='03'); el mensaje cambia si el concepto existe en recibo de caja.

**Condición en la forma:**
```sql
SELECT COUNT(9) INTO OBJETADO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO AND SNA_ESTDO_PGO = '03'; IF NVL(OBJETADO,0) > 0
```

**Mensaje al usuario:** El siniestro se encuentra Objetado y el concepto que intenta borrar existe en un recibo de Caja.. / El siniestro se encuentra Objetado, no puede borrar el concepto.
**Origen en la forma:** KEY-DELREC (VSN) · `fmt:L6946-L7018`
**Tablas:** `AVSOS_SNSTROS`, `ESTADO_CTA_RCBOS`, `PRDCTO_RCDO`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_BORRADO_CONCEPTO`

### RN-182 · No se borra un concepto que ya está en un recibo de caja en estado I, M o T

`estado` · `directa` · confianza alta · F11

**Descripción:** Si el siniestro no esta objetado y el concepto existe en un recibo de caja con estado 'I', 'M' o 'T' (ESTADO_CTA_RCBOS por solicitud y fecha de siniestro, unido por PRDCTO_RCDO y VLRES_PRDCTO), no se puede borrar. El filtro por VPR_ESTDO_CNTA = 'S' esta comentado. Se evalua en la rama sin objecion; el mensaje levanta FORM_TRIGGER_FAILURE (raise TRUE).
**Por qué se clasificó así:** Sin objeción, no se borra concepto existente en recibo de caja con estado 'I','M' o 'T'.

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO EXISTE FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO WHERE EST_SLCTUD = :SNA_NMRO_ITEM AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR AND EST_ESTDO_RCBO IN ('I','M','T') AND VPR_CDGO = PRC_CNCPTO_VLOR; IF NVL(EXISTE,0) > 0
```

**Mensaje al usuario:** Existe un recibo de Caja o liquidación para este concepto..
**Origen en la forma:** KEY-DELREC (VSN) · `fmt:L6946-L7018`
**Tablas:** `ESTADO_CTA_RCBOS`, `PRDCTO_RCDO`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_BORRADO_CONCEPTO`

### RN-NEW-89 · En captura manual el concepto actualiza los valores acumulados del amparo y siniestro

`calculo` · `adaptada` · confianza media · F11

**Descripción:** En captura manual (GLOBAL.GENERA = 'N') al validar el concepto se actualizan los acumulados: SVE_VSN_VLOR_AVSDO pasa a 0 y AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO y AMS_VLOR_AVSDO se ajustan restando el valor previo SVE_* y sumando el valor nuevo VSN_*. GLOBAL.PRIMER pasa a 'N'. Fidelidad: SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto.
**En la API:** Los acumulados constituido y avisado de amparo, aviso y deuda se recalculan a partir de los valores de los conceptos recibidos, sin valores previos de pantalla (SVE_*).
**Por qué se clasificó así:** Estado de pantalla pasa a valores calculados. SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO no se actualizan en este punto (fidelidad). Confianza media.

**Condición en la forma:**
```sql
IF :GLOBAL.GENERA = 'N' THEN :AMS.SVE_VSN_VLOR_AVSDO := 0; AMS_VLOR_CNSTTDO := nvl(AMS_VLOR_CNSTTDO,0) - nvl(SVE_VSN_VLOR_CNSTTDO,0) + nvl(VSN_VLOR_CNSTTDO,0); (igual SNA_VLOR_CNSTTDO y SUM_SNA_VLOR_CNSTTDO); AMS_VLOR_AVSDO := nvl(AMS_VLOR_AVSDO,0) - nvl(SVE_VSN_VLOR_AVSDO,0) + nvl(VSN_VLOR_AVSDO,0); :GLOBAL.PRIMER := 'N'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR) · `fmt:L7175-L7230`
**Se implementa en:** `PRC_CALCULAR_ACUMULADOS_CONCEPTOS`

### RN-085 · Con concepto distinto de 01 los valores totales se calculan por el número de periodos

`calculo` · `directa` · confianza alta · F11

**Descripción:** Al validar VSN_PRDOS, si el concepto es distinto de '01' los totales son valor mensual por periodos (VSN_VLOR_AVSDO = DRV_VLOR_AVSDO x VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO x VSN_PRDOS). AMS, SNA y DVA (SUM_SNA) se ajustan restando el valor previo (SVE_VSN_*, guardado en PRE-TEXT-ITEM) y sumando el nuevo.
**Por qué se clasificó así:** Concepto distinto de '01': totales = valor mensual x VSN_PRDOS; acumulados se ajustan con el valor previo.

**Condición en la forma:**
```sql
:VSN_CNCPTO_VLOR != '01'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) · `fmt:L7283-L7326`
**Se implementa en:** `PRC_CALCULAR_TOTALES_CONCEPTO`

### RN-087 · Con un solo periodo y mora tardía, el primer mes se liquida a 30 días y el segundo en cero

`calculo` · `directa` · confianza alta · F11

**Descripción:** Con cambio de fecha de mora (CAMBIO_FECHA = 'S'), un periodo (VSN_PRDOS = 1) y VLDO = 'N', si la mora es mayor o igual al dia 15 del mes anterior y su dia no es '01' (fraccionados que pagan un solo mes): primer mes DRV_FCHA_DSDE1 = mora, DRV_FCHA_HSTA1 = ADD_MONTHS(mora,1)-1, DRV_DIAS1 = 30; segundo mes DRV_FCHA_DSDE2 y DRV_FCHA_HSTA2 NULL y DRV_DIAS2 = 0.
**Por qué se clasificó así:** Cambio de mora con 1 período y VLDO='N' con mora >= día 15 del mes anterior y día distinto de '01': primer mes de 30 días y segundo vacío.

**Condición en la forma:**
```sql
:GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS = 1 AND :GLOBAL.VLDO = 'N' AND :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD/MM/YYYY') AND TO_CHAR(:DVA_FCHA_MRA,'DD') != '01'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) · `fmt:L7283-L7326`
**Se implementa en:** `PRC_AJUSTAR_PRIMER_MES_FRACCIONADO`

### RN-NEW-103 · Los periodos de un concepto de valor deben ser mayores que cero

`validacion_campo` · `adaptada` · confianza media · F11

**Descripción:** Los períodos de un concepto de valor (VSN_PRDOS) deben ser mayores que cero. La forma divide por VSN_PRDOS en POST-INSERT, POST-UPDATE, PRE-UPDATE y PRE-INSERT sin proteger el cero y falla con ORA-01476 (ver R-G5-036 y R-G5-039). El valor inicial del ítem es 1.
**En la API:** Antes de calcular o persistir un concepto de valor, se rechaza con el mensaje 'El número de períodos debe ser mayor que cero' si VSN_PRDOS es nulo o menor o igual a cero. Es una regla nueva que reemplaza el error ORA-01476 de la forma; el texto del mensaje es propuesto (no existe en la forma).
**Por qué se clasificó así:** DA-05: reclasificada de nota de hallazgo a validación para evitar la división por cero.

**Condición en la forma:**
```sql
VSN_PRDOS > 0
```

**Mensaje al usuario:** El número de períodos debe ser mayor que cero
**Origen en la forma:** POST-UPDATE (VSN) | POST-INSERT (VSN) | PRE-UPDATE (VSN) | PRE-INSERT (VSN) · `fmt:L6394-L6588, fmt:L6592-L6820`
**Se implementa en:** `PRC_VALIDAR_PERIODOS_CONCEPTO`
**Decisiones del aprobador:** DA-05: división por cero en `VSN_PRDOS`

### RN-092-A · El valor constituido de una recuperación base se vuelve mensual al insertar

`calculo` · `directa` · confianza alta · F11

**Descripción:** En PRE-INSERT, si el concepto es de recuperacion (VPR_TPO_VLOR = 'R') y existe en VLRES_PRDCTO como concepto base (VPR_VLOR_BSE = :VSN_CNCPTO_VLOR), el valor constituido pasa a ser VSN_VLOR_AVSDO / VSN_PRDOS para que el cierre sume mensualmente estos conceptos. Si el SELECT no encuentra fila no hace nada; cualquier otro error (incluido TOO_MANY_ROWS) informa sin abortar. La variable VALOR solo es destino del SELECT.
**Por qué se clasificó así:** PRE-INSERT: concepto 'R' que existe como VPR_VLOR_BSE: constituido = avisado / VSN_PRDOS. Hallazgos: TOO_MANY_ROWS sin control y división por cero con VSN_PRDOS=0.

**Condición en la forma:**
```sql
:VPR_TPO_VLOR = 'R' AND SELECT VPR_VLOR_BSE INTO VALOR FROM VLRES_PRDCTO WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR => :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
```

**Mensaje al usuario:** ERROR AL CAPTURAR EL CONCEPTO
**Origen en la forma:** PRE-INSERT (VSN) · `fmt:L7022-L7056`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_CALCULAR_TOTALES_CONCEPTO`

### RN-092-B · En un aviso de aumento se borra el aumento y queda solo el valor inicial al actualizar

`calculo` · `directa` · confianza alta · F11

**Descripción:** En PRE-UPDATE, con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A') el aumento se borra y queda solo el valor inicial: tanto el constituido como el avisado totales pasan a ser el valor mensual avisado por los periodos.
**Por qué se clasificó así:** PRE-UPDATE con aviso de aumento 'A': avisado y constituido totales = valor mensual avisado x períodos (queda solo el valor inicial).

**Condición en la forma:**
```sql
:SNA.SNA_DSCRPCION_ESTDO = 'A' => :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS
```

**Origen en la forma:** PRE-UPDATE (VSN) · `fmt:L6376-L6385`
**Se implementa en:** `PRC_CALCULAR_TOTALES_CONCEPTO`
**Decisiones del aprobador:** DA-44: con aviso de aumento la modificación iguala el constituido de 01 y 02 al avisado (D-42); DA-46: los totales y la edición de un concepto registrado se calculan con EXISTE ya marcado (D-43)

### RN-171 · En recuperaciones el valor constituido es el avisado dividido por los periodos

`calculo` · `directa` · confianza alta · F11

**Descripción:** Conceptos de recuperacion (VPR_TPO_VLOR = 'R'): el valor constituido es el avisado dividido por los periodos. En PRE-UPDATE se aplica siempre que el tipo sea 'R'; en PRE-INSERT solo si el concepto existe como VPR_VLOR_BSE (R-G5-036). Sin proteccion de VSN_PRDOS = 0 (ORA-01476).
**Por qué se clasificó así:** Concepto 'R': constituido = avisado / períodos en PRE-UPDATE siempre. Hallazgo: sin protección de VSN_PRDOS=0 (ORA-01476).

**Condición en la forma:**
```sql
IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
```

**Origen en la forma:** PRE-UPDATE (VSN) | PRE-INSERT (VSN) · `fmt:L6376-L6385, fmt:L7022-L7056`
**Se implementa en:** `PRC_CALCULAR_TOTALES_CONCEPTO`

### RN-NEW-92 · Al insertar un concepto se asignan por defecto las claves del amparo, la liquidación y el estado

`persistencia` · `adaptada` · confianza alta · F11

**Descripción:** PRE-INSERT de VSN asigna los valores por defecto de la fila: claves heredadas del amparo (VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_NMRO_SNSTRO), tipo de liquidacion '02', fecha de reporte = SNA_FCHA_AVSO, estado '02' y usuario = P_CODIGO_USUARIO. VSN_FCHA_MDFCCION := SYSDATE esta comentado.
**En la API:** Valores por defecto de la fila VSN: claves del amparo, liquidación '02', fecha de reporte = fecha de aviso, estado '02' y usuario recibido como parámetro de entrada.
**Por qué se clasificó así:** El usuario viene de P_CODIGO_USUARIO; constantes '02' configurables.

**Condición en la forma:**
```sql
:VSN_CDGO_AMPRO := :AMS_CDGO_AMPRO; :VSN_RAM_CDGO := :AMS_RAM_CDGO; :VSN_NMRO_SNSTRO := :AMS_NMRO_SNSTRO; :VSN_LQDCION := '02'; :VSN_FCHA_RPRTE := :SNA.SNA_FCHA_AVSO; :VSN_ESTDO := '02'; :VSN_USRIO := :parameter.p_codigo_usuario
```

**Origen en la forma:** PRE-INSERT (VSN) · `fmt:L7022-L7056`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_PREPARAR_DATOS_CONCEPTO`

### RN-NEW-86 · Con valor de desfase distinto de cero en la deuda se calcula el desfase

`integracion` · `directa` · confianza alta · F11, F12

**Descripción:** Despues de insertar un concepto VSN, si hay valor de desfase en la deuda (DVA_VLOR_DSFSE distinto de 0) se invoca CALCULAR_DESFASE.
**Por qué se clasificó así:** Tras insertar un concepto VSN, si DVA_VLOR_DSFSE <> 0 se ejecuta CALCULAR_DESFASE.

**Condición en la forma:**
```sql
IF :DVA_VLOR_DSFSE != 0 THEN CALCULAR_DESFASE
```

**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `VLRES_SNSTROS`, `VLRES_DDAS`
**Se implementa en:** `PRC_ORQ_PERSISTIR_DESFASE`

### RN-173-A · Al actualizar, el aumento del siniestro se traslada al concepto de recuperación base

`persistencia` · `directa` · confianza alta · F11

**Descripción:** Recuperacion mensual en POST-UPDATE: para conceptos 'S' con avisado mayor al constituido y concepto base definido, se actualiza el concepto base (VPR_VLOR_BSE) del amparo en VLRES_SNSTROS con liquidacion '02': avisado = avisado - constituido y constituido = avisado - constituido. Si no existe fila (SQL%NOTFOUND) se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido = (avisado - constituido)/VSN_PRDOS, fecha de reporte = SNA_FCHA_AVSO y VSN_PRDOS del concepto actual. Luego se guarda el valor mensual en AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS del aumento del concepto en SNA_FCHA_SNSTRO.
**Por qué se clasificó así:** Recuperación mensual en actualización: upsert del concepto base con liquidación '02' y AMN_VLOR_FRA en AMNTOS_SNSTROS.

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO) WHERE VSN_NMRO_SNSTRO = :AMS_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :AMS_CDGO_AMPRO AND VSN_RAM_CDGO = :AMS_RAM_CDGO AND VSN_LQDCION = '02'; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS); UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
```

**Mensaje al usuario:** No inserto el registro para la recuperación mensual. / Error insertando el registro para la recuperación mensual.‖SQLERRM / Error actualizando el registro para la recuperación mensual en amntos_snstros.‖SQLERRM
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6588`
**Tablas:** `VLRES_SNSTROS`, `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_UPSERT_RECUPERACION_MENSUAL`

### RN-173-B · Al insertar, la recuperación mensual base se crea siempre y se guarda su valor mensual

`persistencia` · `directa` · confianza media · F11

**Descripción:** Recuperacion mensual en POST-INSERT: el INSERT de VLRES_SNSTROS con VPR_VLOR_BSE es incondicional (no hace UPDATE previo) y el valor mensual se guarda con UPDATE de AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS en el aumento del concepto. Doc indica las mismas condiciones que POST-UPDATE (concepto 'S', avisado mayor que constituido, aviso normal).
**Por qué se clasificó así:** Recuperación mensual en inserción: INSERT incondicional del concepto base y AMN_VLOR_FRA. Confianza media.

**Condición en la forma:**
```sql
INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES (:VPR_VLOR_BSE, ..., '02', :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, ...); UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO)/:VSN_PRDOS
```

**Mensaje al usuario:** No inserto el registro para la recuperación mensual. / Error insertando el registro para la recuperación mensual.‖SQLERRM / Error actualizando el registro para la recuperación mensual en amntos_snstros.‖SQLERRM
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `VLRES_SNSTROS`, `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_UPSERT_RECUPERACION_MENSUAL`

### RN-174-A · El canon y la cuota se registran como aumentos del siniestro al insertar

`persistencia` · `directa` · confianza alta · F11

**Descripción:** Los conceptos de canon ('01') y cuota ('02') se registran en AMNTOS_SNSTROS (aumentos) en POST-INSERT para manejar los casos antiguos con valores distintos en Indemnizaciones y Seguro. Valores: siniestro, ramo, amparo, fecha de aumento = SNA_FCHA_SNSTRO, solicitud = SNA_NMRO_ITEM, fecha de mora, concepto, AMN_VLOR, AMN_VLOR_FRA = 0, usuario y fecha de actualizacion. Si falla, aborta.
**Por qué se clasificó así:** Conceptos '01' y '02' se registran en AMNTOS_SNSTROS en el alta (casos antiguos con valores distintos en Indemnizaciones y Seguro).

**Condición en la forma:**
```sql
IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_SLCTUD, AMN_FCHA_MRA, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_USRIO, AMN_FCHA_ACTLZCION)
```

**Mensaje al usuario:** Error insertando en amntos_snstros ‖sqlerrm
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AUMENTOS_CONCEPTO`

### RN-175 · Dos valores distintos y no nulos marcan el siniestro como aumento y registran sus meses

`calculo` · `directa` · confianza alta · F11

**Descripción:** Si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos y ninguno es cero, el siniestro se marca como aumento (SNA_DSCRPCION_ESTDO = 'A') y se inserta el aumento del mes 1 con DRV_VLOR2 en SNA_FCHA_SNSTRO con AMN_VLOR_FRA 0. Si VSN_PRDOS = 2 se inserta tambien el mes 2 con DRV_VLOR1 - DRV_VLOR2 en ADD_MONTHS(SNA_FCHA_SNSTRO,1). En otro caso se inserta una sola fila con VSN_VLOR_CNSTTDO / VSN_PRDOS. Todo dentro de conceptos '01'/'02'.
**Por qué se clasificó así:** Si DRV_VLOR1 y DRV_VLOR2 son distintos y no cero, aviso con marca 'A' y aumentos de mes 1 y mes 2 (si PRDOS=2); en otro caso una fila.

**Condición en la forma:**
```sql
(:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) => :SNA.SNA_DSCRPCION_ESTDO := 'A'; mes 2 si :VSN.VSN_PRDOS = 2
```

**Mensaje al usuario:** Error insertando en amntos_snstros ‖sqlerrm
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AUMENTOS_CONCEPTO`

### RN-176-A · Si el usuario no paga el aumento, se ajusta el aumento inicial y se elimina el del mes siguiente

`calculo` · `directa` · confianza alta · F11

**Descripción:** En POST-UPDATE, si cambio el valor avisado (AMS.SVE_VSN_VLOR_AVSDO != VSN_VLOR_AVSDO) y el concepto es '01' o '02' con aviso de aumento ('A'), el usuario decidio no pagar el aumento: se actualiza el aumento inicial (SNA_FCHA_SNSTRO) con AMN_VLOR = el menor de avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido; constituido en otro caso) y se elimina el aumento del mes siguiente (ADD_MONTHS(SNA_FCHA_SNSTRO,1)). Sin verificar SQL%NOTFOUND (gotcha 2).
**Por qué se clasificó así:** Al cambiar el avisado con marca 'A', se actualiza el aumento inicial con el menor entre avisado y constituido y se borra el del mes siguiente. Sin verificar SQL%NOTFOUND.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND :SNA.SNA_DSCRPCION_ESTDO = 'A' => UPDATE AMNTOS_SNSTROS SET AMN_VLOR = (VSN_VLOR_AVSDO o VSN_VLOR_CNSTTDO)/VSN_PRDOS; DELETE AMNTOS_SNSTROS WHERE AMN_FCHA_AMNTO = ADD_MONTHS(:SNA.SNA_FCHA_SNSTRO,1) AND AMN_CNCPTO = :VSN.VSN_CNCPTO_VLOR
```

**Mensaje al usuario:** Error actualizando el registro en amntos_snstros. / Error eliminando el registro en amntos_snstros.
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6588`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO`

### RN-176-B · Sin aumento, el aviso de valor solo ajusta el aumento inicial con el menor valor mensual

`calculo` · `directa` · confianza alta · F11

**Descripción:** Rama sin aumento (SNA_DSCRPCION_ESTDO distinto de 'A') de POST-UPDATE para conceptos '01'/'02' con cambio de valor avisado: solo actualiza AMNTOS_SNSTROS.AMN_VLOR del aumento inicial con el menor entre avisado y constituido dividido por VSN_PRDOS (avisado si es menor o igual al constituido). No borra el mes siguiente.
**Por qué se clasificó así:** Sin marca 'A': solo se actualiza AMN_VLOR del aumento inicial; no borra el mes siguiente.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND NVL(:SNA.SNA_DSCRPCION_ESTDO,'x') != 'A' => UPDATE AMNTOS_SNSTROS SET AMN_VLOR = ...
```

**Mensaje al usuario:** Error actualizando el registro en amntos_snstros.
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6588`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO`

### RN-177 · En recuperación mensual del canon o la cuota se actualiza el valor del aumento si el aviso es normal

`persistencia` · `directa` · confianza alta · F11

**Descripción:** Los conceptos de recuperacion mensual RM01 / RM02 actualizan AMN_VLOR_FRA del aumento del canon ('01') / cuota ('02') cuando el aviso es normal (SNA_DSCRPCION_ESTDO NULL). En POST-UPDATE el valor es VSN_VLOR_AVSDO; en POST-INSERT es VSN_VLOR_AVSDO - VSN_VLOR_CNSTTDO. El mensaje dice 'insertando' aunque es un UPDATE.
**Por qué se clasificó así:** RM01/RM02 actualizan AMN_VLOR_FRA del aumento del canon o cuota en aviso normal; el mensaje dice 'insertando' pero es UPDATE.

**Condición en la forma:**
```sql
IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = ... WHERE AMN_CNCPTO = '01' AND AMN_FCHA_AMNTO = :SNA.SNA_FCHA_SNSTRO (RM02 igual con AMN_CNCPTO = '02')
```

**Mensaje al usuario:** Error insertando el registro para la recuperación mensual en amntos_snstros.
**Origen en la forma:** POST-UPDATE (VSN) | POST-INSERT (VSN) · `fmt:L6394-L6588, fmt:L6592-L6820`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_RECUPERACION_RM`

### RN-183-A · Al borrar un concepto se eliminan sus aumentos y liquidación y se restan los acumulados

`persistencia` · `adaptada` · confianza alta · F11

**Descripción:** Borrado de concepto VSN: se salvan los valores previos, se llama FU_BORRA_CONCEPTO_DEUDA (ramo, amparo, siniestro, solicitud, concepto; codigo no visible) y si devuelve TRUE se ejecutan en orden FU_BORRA_AMNTOS, FU_BORRA_LIQ y, si el concepto es 'RE01', se reinician DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0; luego delete_record (DELETE de VLRES_SNSTROS) y se restan los valores previos de los acumulados AMS_, SNA_ y SUM_SNA_ (avisado y constituido). Si la funcion devuelve FALSE aborta.
**En la API:** Al borrar un concepto de valor, registro valida con FU_BORRA_CONCEPTO_DEUDA (función de base de datos existente) e invoca la limpieza de aumentos y de liquidaciones del paquete de liquidación (dueña de la lógica: R-G1-069, R-G1-072, R-G1-073 y R-G1-074). Registro conserva el reinicio de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE a 0 si el concepto es 'RE01', el borrado de la fila de VLRES_SNSTROS y la resta del valor avisado y constituido del concepto en los totales persistidos del amparo (AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO) y del aviso (SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO). Los sumarios SUM_SNA_* son de pantalla y no aplican. Si la función devuelve FALSE se rechaza con 'No se Pudo Borrar la Deuda'.
**Por qué se clasificó así:** DA-01: liquidación es dueña de FU_BORRA_AMNTOS y FU_BORRA_LIQ; registro solo las invoca.

**Condición en la forma:**
```sql
IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(...); IF :VSN_CNCPTO_VLOR = 'RE01' THEN :DVA_DIAS_DSFSE := 0; :DVA_VLOR_DSFSE := 0; delete_record; acumulados := nvl(acum,0) - nvl(SVE_VSN_*,0) ELSE MOSTRAR_MENSAJE
```

**Mensaje al usuario:** No se Pudo Borrar la Deuda
**Origen en la forma:** KEY-DELREC (VSN) · `fmt:L6946-L7018`
**Tablas:** `VLRES_SNSTROS`, `VLRES_DDAS`, `AMNTOS_SNSTROS`, `VLRES_LQDCION`, `LQDCNES_DTLLE`, `LQDCNES`
**Se implementa en:** `PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES`

### RN-229 · Tras borrar un concepto se elimina el valor base y su liquidación pendiente del periodo

`persistencia` · `adaptada` · confianza alta · F11

**Descripción:** POST-DELETE de VSN llama PR_BORRA_VALOR, que elimina de VLRES_SNSTROS el concepto base (VPR_VLOR_BSE) del amparo con VSN_LQDCION = '02' (Mantis G.G.M. 23/02/2011: se quito el filtro por tipo de liquidacion 04) y borra de VLRES_LQDCION las filas del periodo SNA_PRDO y concepto del valor cuando tienen detalle LQDCNES_DTLLE en estado '01'. El filtro VLQ_TPO_LQDCION = '04' esta comentado. Sin manejo de excepciones.
**En la API:** Después de borrar un concepto de valor, registro invoca PR_BORRA_VALOR del paquete de liquidación (dueña de la lógica: R-G1-070 y R-G1-071: borra el concepto base de recuperación con VSN_LQDCION = '02' y las filas de VLRES_LQDCION del período). Registro no reimplementa esos DELETE.
**Por qué se clasificó así:** DA-01: liquidación es dueña de PR_BORRA_VALOR; registro solo la invoca.

**Condición en la forma:**
```sql
DELETE VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_LQDCION = '02'; DELETE FROM VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :VSN_RAM_CDGO AND VLQ_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = :VSN_CNCPTO_VLOR AND EXISTS (... LQT_ESTDO_LQDCION = '01')
```

**Origen en la forma:** POST-DELETE (VSN) | PR_BORRA_VALOR · `fmt:L6389-L6390, fmt:L10834-L10859`
**Tablas:** `VLRES_SNSTROS`, `VLRES_LQDCION`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_INVOCAR_BORRADO_LIQUIDACION`
**Decisiones del aprobador:** DA-32: el borrado de concepto envía el concepto a liquidación (D-12)

### RN-NEW-93 · Al guardar, el concepto de valor del siniestro se inserta, actualiza o borra en su tabla

`persistencia` · `directa` · confianza media · F11

**Descripción:** Commit implicito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): INSERT de la fila nueva con las claves heredadas de AMS, concepto, periodos, valores avisado y constituido, tipo de liquidacion, fecha de reporte, estado, usuario y fecha de modificacion; UPDATE de la fila existente por su clave (ramo, amparo, siniestro, concepto); DELETE al borrar el registro (KEY-DELREC). Las columnas de fechas VSN_FCHA_DSDE y VSN_FCHA_HSTA del bloque no se confirman como columnas de base de datos en la documentacion.
**Por qué se clasificó así:** INSERT de VLRES_SNSTROS con claves del amparo, períodos, valores, liquidación, estado y auditoría. VSN_FCHA_DSDE/HSTA no se confirman como columnas. Confianza media.

**Condición en la forma:**
```sql
INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION)
```

**Origen en la forma:** Commit implicito del bloque VSN · `doc:L4938`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_CONCEPTO_VALOR`
**Preguntas abiertas:** D-08: Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIES; D-09: VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-9

### RN-NEW-94 · Al guardar, se actualizan los totales y periodos del concepto editado

`persistencia` · `directa` · confianza media · F11

**Descripción:** Commit implicito del bloque VSN: UPDATE VLRES_SNSTROS de los totales y periodos del concepto editado.
**Por qué se clasificó así:** UPDATE de períodos y totales del concepto editado. Confianza media.

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_MDFCCION WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_NMRO_SNSTRO = :VSN_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR
```

**Origen en la forma:** Commit implicito del bloque VSN · `doc:L4938`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_ACTUALIZAR_CONCEPTO_VALOR`
**Decisiones del aprobador:** DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)

### RN-NEW-95 · Al guardar, se borra la fila del concepto eliminado del siniestro

`persistencia` · `directa` · confianza media · F11

**Descripción:** Commit implicito del bloque VSN: DELETE VLRES_SNSTROS de la fila del concepto al borrar el registro (delete_record en KEY-DELREC), que se ejecuta al guardar.
**Por qué se clasificó así:** DELETE de la fila del concepto al borrar; precedido por las validaciones de R-G5-053 a R-G5-056. Confianza media.

**Condición en la forma:**
```sql
DELETE FROM VLRES_SNSTROS WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_NMRO_SNSTRO = :VSN_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VSN_CNCPTO_VLOR
```

**Origen en la forma:** Commit implicito del bloque VSN · `doc:L4938`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_ELIMINAR_CONCEPTO_VALOR`

### RN-178 · Todo concepto del siniestro debe tener su fila de deuda; si falta, se crea al insertar

`persistencia` · `adaptada` · confianza alta · F11

**Descripción:** Mantis 55286 (GGM 13/06/2017): en POST-INSERT, todo concepto del siniestro en VLRES_SNSTROS debe tener su fila en VLRES_DDAS. Si falta (cuenta por solicitud, fecha de siniestro y concepto), se inserta desde VLRES_SNSTROS: valor constituido para conceptos con VPR_ESTDO_CNTA = 'S' y avisado en los demas; pagado compania 0, pagado afianzado 0, origen 'G' y VLD_NMRO_PGOS = 2. En error informa (tipo E, FALSE), hace CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION sin abortar. El POST-UPDATE visible no incluye este cursor.
**En la API:** Todo concepto del siniestro debe tener fila en VLRES_DDAS (valor constituido si VPR_ESTDO_CNTA='S', avisado en los demás; origen 'G', VLD_NMRO_PGOS=2). Ante error, deshacer la transacción y devolver error.
**Por qué se clasificó así:** CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) con mensaje 'E' y FALSE pasa a rollback y error (Mantis 55286). Constantes 'G' y 2 configurables.

**Condición en la forma:**
```sql
cursor C_DEUDA sobre VLRES_SNSTROS por :SNA.SNA_NMRO_SNSTRO; SELECT COUNT(9) FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLD_FCHA_MRA = :SNA.SNA_FCHA_SNSTRO AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR = 0 => INSERT INTO VLRES_DDAS SELECT ... 'G',2 FROM VLRES_SNSTROS; valor: VSN_VLOR_CNSTTDO si COUNT(VLRES_PRDCTO con VPR_CDGO = concepto AND VPR_ESTDO_CNTA = 'S') > 0, si no VSN_VLOR_AVSDO
```

**Mensaje al usuario:** Error insertando en vlres_ddas.   ‖concepto‖' '‖sqlerrm
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `VLRES_DDAS`, `VLRES_SNSTROS`, `VLRES_PRDCTO`
**Se implementa en:** `PRC_INSERTAR_VALORES_DEUDA_FALTANTES`

### RN-174-B · Tras insertar canon o cuota se envía la liquidación

`integracion` · `adaptada` · confianza media · F11

**Descripción:** Despues de insertar un concepto '01' o '02' se invoca PR_ENVIA_LIQUIDACION (sin manejador de excepcion propio; la excepcion general del trigger muestra ' 1 '||SQLERRM y aborta).
**En la API:** Tras insertar un concepto '01' o '02', el paquete de registro invoca la generación de liquidación del paquete de liquidación (dueña de la lógica: R-G1-041 y R-G1-042 a R-G1-048). Registro no reimplementa PR_ENVIA_LIQUIDACION y propaga el error del paquete de liquidación como rechazo con mensaje genérico.
**Por qué se clasificó así:** DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

**Condición en la forma:**
```sql
IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN PR_ENVIA_LIQUIDACION
```

**Mensaje al usuario:**  1 ‖SQLERRM
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `VLRES_LQDCION`, `LQDCNES_DTLLE`, `LQDCNES`
**Se implementa en:** `PRC_INVOCAR_LIQUIDACION_ALTA`
**Decisiones del aprobador:** DA-35: un canon o cuota digitados sin periodos se registran sin liquidación (D-15); DA-39: el periodo 2 sin fecha desde no se envía a liquidación (D-23)

### RN-NEW-91 · Un cambio de valor avisado envía a liquidación según sea aviso de aumento o no

`integracion` · `adaptada` · confianza alta · F11

**Descripción:** En POST-UPDATE, si cambio el valor avisado y el concepto es '01' o '02', se invoca PR_CAMBIA_LIQUIDACION cuando el aviso es de aumento ('A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepcion se reemplaza por un mensaje generico y aborta.
**En la API:** Si cambia el valor avisado de un concepto '01' o '02', registro invoca el cambio de liquidación del paquete de liquidación cuando el aviso es de aumento (SNA_DSCRPCION_ESTDO = 'A') y la generación de liquidación en otro caso (dueña de la lógica: R-G1-040). Registro no reimplementa PR_CAMBIA_LIQUIDACION ni PR_ENVIA_LIQUIDACION; cualquier error se devuelve como rechazo con mensaje genérico.
**Por qué se clasificó así:** DA-01: liquidación es dueña de PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION; registro solo las invoca.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') => IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CAMBIA_LIQUIDACION ELSE PR_ENVIA_LIQUIDACION
```

**Mensaje al usuario:** ERROR EN PR_ENVIA_LIQUIDACION
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6588`
**Se implementa en:** `PRC_INVOCAR_LIQUIDACION_CAMBIO`
**Preguntas abiertas:** D-13: RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas
**Decisiones del aprobador:** DA-37: consulta de un siniestro existente, póliza y mora no modificables y cambio de liquidación sin periodos (D-17, D-19, D-21 y D-22)

### RN-179 · Al insertar un siniestro nuevo se registra en siniestros nuevos para generar el pago

`persistencia` · `adaptada` · confianza alta · F11

**Descripción:** Mantis 70916 (GGM 02/01/2019): en POST-INSERT el siniestro nuevo se registra en SNSTROS_NUEVOS (sin esta fila no se generaba el pago en SIMON). Insert posicional: fecha de pago, poliza, item, fecha de siniestro, numero de siniestro, ramo, '01', 'S', usuario, SYSDATE. El duplicado (DUP_VAL_ON_INDEX) se ignora. Otro error: informa (E, FALSE), CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION. El COMMIT esta comentado (JRIO 20/06/2019). Se intenta en cada concepto insertado.
**En la API:** El siniestro nuevo se registra en SNSTROS_NUEVOS (fecha de pago, póliza, item, mora, siniestro, ramo, '01', 'S', usuario de entrada, SYSDATE); duplicado se ignora; otro error deshace la transacción y devuelve error.
**Por qué se clasificó así:** CLEAR_FORM y PRESENTACION pasan a rollback y error (Mantis 70916). Se intenta por cada concepto insertado y el COMMIT está comentado (JRIO 2019).

**Condición en la forma:**
```sql
INSERT INTO SNSTROS_NUEVOS VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO,SYSDATE)
```

**Mensaje al usuario:** Error insertando en snstros nuevos.‖sqlerrm
**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6592-L6820`
**Tablas:** `SNSTROS_NUEVOS`
**Se implementa en:** `PRC_REGISTRAR_SINIESTRO_NUEVO`

### RN-180 · Sin conceptos de canon en el siniestro, el siniestro nuevo se marca como recuperación

`calculo` · `directa` · confianza alta · F11

**Descripción:** Al final de POST-UPDATE, si el siniestro ya no tiene ningun concepto '01' en VLRES_SNSTROS, el siniestro nuevo se marca como tipo 'R' (recuperacion) en SNSTROS_NUEVOS.
**Por qué se clasificó así:** Sin conceptos '01' restantes, el siniestro nuevo pasa a tipo 'R' en SNSTROS_NUEVOS.

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01'; IF NVL(TIPO_SNSTRO,0) = 0 THEN UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R' WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
```

**Mensaje al usuario:** Error actualizando el tipo de siniestro.‖sqlerrm
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6588`
**Tablas:** `VLRES_SNSTROS`, `SNSTROS_NUEVOS`
**Se implementa en:** `PRC_REGISTRAR_SINIESTRO_NUEVO`

## F12 (14)

### RN-078-A · Registrar manualmente la recuperación exige valor avisado del amparo básico del siniestro

`precondicion` · `adaptada` · confianza alta · F12

**Descripción:** Para registrar manualmente el valor de recuperacion (cambio de DVA_VLOR_DSFSE en registro CHANGED) el siniestro debe tener valor avisado del amparo basico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01', ramo del aviso). Si no existe, informa (no bloquea) y revierte DVA_DIAS_DSFSE al valor previo.
**En la API:** Para registrar manualmente el valor de recuperación debe existir valor avisado del amparo básico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01'); si no, rechazar con 'El Siniestro No Tiene el Valor Avisado para el Amparo Basico' y conservar los días previos.
**Por qué se clasificó así:** La forma informa y revierte DVA_DIAS_DSFSE sin bloquear; decisión de la persona entre aviso y bloqueo.

**Condición en la forma:**
```sql
:SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE; cursor C_VLRES_SNSTRO (RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVL_CNCPTO_VLOR = '01' AND RVL_CDGO_AMPRO = '01' AND RVL_RAM_CDGO = :SNA_RAM_CDGO) %NOTFOUND => :DVA_DIAS_DSFSE := :ANT_DIAS_DSFSE
```

**Mensaje al usuario:** El Siniestro No Tiene el Valor Avisado para el Amparo Basico
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) · `fmt:L2853-L2926`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_VALIDAR_DESFASE_MANUAL`

### RN-076 · El valor de desfase es los días de desfase entre 30 por la suma de canon y cuota asegurados

`calculo` · `directa` · confianza alta · F12

**Descripción:** Al validar los dias de desfase se calcula el valor de desfase como (DVA_DIAS_DSFSE/30) por la suma del valor asegurado del canon ('01') y de la cuota ('02'), obtenidos con F_VALORES_ASEGURADOS (amparo '01'). El nombre dice dias pero el comentario de columna dice meses (gotcha 5 de F12).
**Por qué se clasificó así:** Valor de desfase = (DIAS_DSFSE/30) * (valor asegurado '01' + '02') con F_VALORES_ASEGURADOS. Hallazgo: el nombre dice días y el comentario de columna dice meses; decisión de la persona.

**Condición en la forma:**
```sql
:DVA_VLOR_DSFSE := (:DVA_DIAS_DSFSE/30) * (F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'01',ASEG) + F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'02',ASEG))
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) · `fmt:L2797-L2810`
**Se implementa en:** `PRC_VALIDAR_DESFASE_MANUAL`

### RN-077 · Los conceptos de recuperación se recalculan solo si cambiaron los días de desfase

`estado` · `adaptada` · confianza alta · F12

**Descripción:** Solo si el registro DVA esta CHANGED y los dias de desfase cambiaron respecto del valor previo (ANT_DIAS_DSFSE, guardado en PRE-TEXT-ITEM) se recalculan los conceptos de recuperacion llamando CALCULAR_DESFASE.
**En la API:** Si los días de desfase recibidos difieren de los almacenados, se recalculan los conceptos de recuperación con CALCULAR_DESFASE.
**Por qué se clasificó así:** RECORD_STATUS y ANT_DIAS_DSFSE pasan a comparación con el valor guardado en BD.

**Condición en la forma:**
```sql
:SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_DIAS_DSFSE != :DVA_DIAS_DSFSE THEN CALCULAR_DESFASE
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_DIAS_DSFSE) · `fmt:L2797-L2810`
**Tablas:** `VLRES_SNSTROS`, `VLRES_DDAS`
**Se implementa en:** `PRC_VALIDAR_DESFASE_MANUAL`

### RN-NEW-84 · Tras registrar la recuperación RE01 se ajustan los acumulados avisados según el cambio de valor

`calculo` · `directa` · confianza alta · F12

**Descripción:** Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO: si ANT_DIAS_DSFSE = 0 se suma DVA_VLOR_DSFSE; si no, solo cuando el valor de desfase cambió (ANT_VLOR_DSFSE distinto de DVA_VLOR_DSFSE) se resta (ANT_DIAS_DSFSE/30)*ANT_VLOR_DSFSE y se suma DVA_VLOR_DSFSE. CORRECCIÓN (H-26): la forma comparaba ANT_DIAS_DSFSE (días) contra DVA_VLOR_DSFSE (valor), lo que casi siempre era verdadero. Se aplica tanto en la rama INSERT como en la rama UPDATE exitoso.
**Por qué se clasificó así:** DA-09 (H-26): corregida la comparación a valor contra valor, decisión del aprobador. Cambia los totales que se guardan frente a la forma original; validar con negocio.

**Condición en la forma:**
```sql
IF :ANT_DIAS_DSFSE = 0 THEN acum := acum + :DVA_VLOR_DSFSE ELSIF :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE THEN acum := acum - ((:ANT_DIAS_DSFSE/30) * :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) · `fmt:L2853-L2926`
**Se implementa en:** `PRC_CALCULAR_ACUMULADOS_DESFASE`

### RN-079-A · El desfase genera recuperación RE01 para el canon y RE02 para la cuota con estado inicial

`calculo` · `directa` · confianza alta · F12

**Descripción:** CALCULAR_DESFASE recorre los valores asegurados vigentes (conceptos '01' y '02', amparo '01', ramo del aviso) y fija como concepto de recuperacion RE01 para el canon y RE02 para la cuota. Cada fila de VLRES_SNSTROS lleva VSN_LQDCION '02', VSN_ESTDO '02', valor constituido 0 y VSN_PRDOS = DVA_DIAS_DSFSE/30 (sin redondeo).
**Por qué se clasificó así:** CALCULAR_DESFASE: RE01 para canon '01' y RE02 para cuota; VSN_PRDOS = DIAS/30 sin redondeo.

**Condición en la forma:**
```sql
SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVL_CNCPTO_VLOR IN ('01','02') AND RVL_CDGO_AMPRO = '01' AND RVL_RAM_CDGO = :SNA_RAM_CDGO
```

**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Tablas:** `RSGOS_VGNTES_AVLOR`, `VLRES_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_DESFASE`

### RN-NEW-85 · El cálculo del desfase suma los valores a los acumulados avisados sin restar el previo

`calculo` · `directa` · confianza alta · F12

**Descripción:** CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO sin restar el valor previo. Si luego se valida DVA_VLOR_DSFSE en la misma edicion se puede duplicar el efecto (gotcha 2 de F12).
**Por qué se clasificó así:** Hallazgo: suma V_VALOR a acumulados sin restar el previo; combinado con RN-078 puede duplicar el efecto (gotcha 2 de F12). Decisión de la persona.

**Condición en la forma:**
```sql
:AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR; :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR; :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR
```

**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_DESFASE`

### RN-200 · El valor de recuperación de cada concepto es los días de desfase entre 30 por su valor asegurado

`calculo` · `directa` · confianza alta · F12

**Descripción:** El valor de recuperacion de cada concepto es (DVA_DIAS_DSFSE/30) por el valor asegurado RVL_VLOR del concepto. Este calculo esta en CALCULAR_DESFASE. INSERTAR_RECUPERACION no lo calcula: recibe el valor ya calculado como parametro VALOR y los dias como DIAS. El catalogo la atribuye a INSERTAR_RECUPERACION; gana el codigo.
**Por qué se clasificó así:** Valor de recuperación = (DIAS/30) * RVL_VLOR; el cálculo vive en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION (gana el código).

**Condición en la forma:**
```sql
V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR); VSN_PRDOS = :DVA_DIAS_DSFSE/30
```

**Origen en la forma:** CALCULAR_DESFASE | INSERTAR_RECUPERACION · `fmt:L14749-L14836, fmt:L13532-L13569`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_DESFASE`
**Decisiones del aprobador:** DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)

### RN-201 · El concepto asegurado 01 se recupera como RE01 y cualquier otro como RE02

`calculo` · `directa` · confianza alta · F12

**Descripción:** Mapeo de concepto asegurado a concepto de recuperacion: '01' pasa a 'RE01' y cualquier otro valor (en la practica '02') pasa a 'RE02'. INSERTAR_RECUPERACION usa 'RE01' fijo.
**Por qué se clasificó así:** Mapeo '01' a 'RE01' y otro a 'RE02' (constantes configurables).

**Condición en la forma:**
```sql
DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02')
```

**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_DESFASE`

### RN-204 · Un aviso sin número de siniestro recibe su consecutivo al registrar la recuperación

`integracion` · `directa` · confianza alta · F12

**Descripción:** INSERTAR_RECUPERACION genera el consecutivo del siniestro con ACT_CONSEC (que asigna :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)) si el aviso aun no tiene numero de siniestro. Si falla, el mensaje del codigo lleva una tabulacion inicial y levanta FORM_TRIGGER_FAILURE.
**Por qué se clasificó así:** INSERTAR_RECUPERACION asigna el consecutivo con ACT_CONSEC si el aviso no tiene número; misma función que R-G2-004.

**Condición en la forma:**
```sql
IF :SNA_NMRO_SNSTRO IS NULL THEN ACT_CONSEC; ACT_CONSEC: :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
```

**Mensaje al usuario:** Error en el consecutivo del siniestro..
**Origen en la forma:** INSERTAR_RECUPERACION | ACT_CONSEC · `fmt:L13532-L13569, fmt:L10821-L10829`
**Se implementa en:** `PRC_ASIGNAR_CONSECUTIVO`

### RN-NEW-87 · Los días y el valor de desfase modificados se guardan en la deuda vigente

`persistencia` · `directa` · confianza media · F12

**Descripción:** Los ítems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES_ARRNDMNTOS (bloque DVA). Se guardan en el commit implicito del bloque cuando el usuario los modifica (el valor de desfase se calcula y edita en pantalla).
**Por qué se clasificó así:** Persistencia de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE en la deuda. Confianza media.

**Condición en la forma:**
```sql
UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_DIAS_DSFSE, DVA_VLOR_DSFSE WHERE clave (DVA_NMRO_SLCTUD, DVA_FCHA_MRA)
```

**Origen en la forma:** Commit implicito del bloque DVA · `doc:L5664`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`
**Se implementa en:** `PRC_ACTUALIZAR_DESFASE_DEUDA`

### RN-078-B · El valor de recuperación digitado se registra como concepto RE01 del amparo básico

`persistencia` · `directa` · confianza alta · F12

**Descripción:** Edicion manual de DVA_VLOR_DSFSE: se hace upsert solo del concepto RE01 (amparo '01') en VLRES_SNSTROS con valor avisado = DVA_VLOR_DSFSE y periodos = DVA_DIAS_DSFSE/30. Si el UPDATE no encuentra fila se inserta con VSN_LQDCION '02', VSN_ESTDO '02', constituido 0 y fecha de reporte SYSDATE. Esta lógica se implementa una sola vez, aquí: los triggers copiados en SNA_POLIZA_SIMON no se portan (H-05).
**Por qué se clasificó así:** DA-10 (H-05): el upsert de RE01 vive solo en DVA_VLOR_DSFSE; no se porta la copia de SNA_POLIZA_SIMON.

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :DVA_VLOR_DSFSE, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS)
```

**Mensaje al usuario:** No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_VLOR_DSFSE) · `fmt:L2853-L2926`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_UPSERT_RE01_DESDE_DESFASE`
**Preguntas abiertas:** D-14: RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo.
**Decisiones del aprobador:** DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)

### RN-079-B · Cada concepto de recuperación se actualiza en los valores del siniestro o se inserta si no existe

`persistencia` · `directa` · confianza alta · F12

**Descripción:** CALCULAR_DESFASE hace upsert de cada concepto de recuperacion en VLRES_SNSTROS: UPDATE de VSN_VLOR_AVSDO, VSN_PRDOS, VSN_USRIO y VSN_FCHA_MDFCCION; si SQL%NOTFOUND inserta la fila completa.
**Por qué se clasificó así:** Upsert de cada concepto de recuperación en VLRES_SNSTROS. Usuario por parámetro de entrada.

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = V_VALOR, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION WHERE VSN_CNCPTO_VLOR = REC AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES (REC,:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',V_VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,:DVA_DIAS_DSFSE/30)
```

**Mensaje al usuario:** No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_UPSERT_RECUPERACION_CONCEPTOS`
**Decisiones del aprobador:** DA-40: RE01 conserva el valor calculado por CALCULAR_DESFASE y no el desfase total (D-24)

### RN-202 · La recuperación RE01 del amparo 01 se actualiza si existe y se inserta si no

`persistencia` · `directa` · confianza alta · F12

**Descripción:** INSERTAR_RECUPERACION(DIAS, VALOR): si el concepto RE01 (amparo '01') ya existe en VLRES_SNSTROS lo actualiza (valor avisado = VALOR, periodos = ROUND(DIAS/30), usuario, fecha de modificacion); si no, lo inserta con VSN_LQDCION '02', VSN_ESTDO '02', VSN_VLOR_CNSTTDO 0, VSN_FCHA_RPRTE SYSDATE y VSN_PRDOS = DIAS/30 sin redondeo.
**Por qué se clasificó así:** INSERTAR_RECUPERACION: upsert de RE01. Hallazgo (gotcha 2 F12, R-G5-014): UPDATE usa ROUND(DIAS/30) e INSERT usa DIAS/30 sin redondeo; decisión de la persona.

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = VALOR, VSN_PRDOS = ROUND(DIAS/30), VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CDGO_AMPRO = '01' AND VSN_RAM_CDGO = :SNA_RAM_CDGO; IF SQL%NOTFOUND INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPRTE, VSN_ESTDO, VSN_USRIO, VSN_FCHA_MDFCCION, VSN_PRDOS) VALUES ('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',VALOR,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,SYSDATE,DIAS/30)
```

**Mensaje al usuario:** No se pudo actualizar el valor por recuperación. / No se pudo ingresar el valor por recuperación.
**Origen en la forma:** INSERTAR_RECUPERACION · `fmt:L13532-L13569`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_UPSERT_RE01_DESDE_DESFASE`
**Preguntas abiertas:** D-14: RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo.

### RN-080 · Los conceptos de recuperación también se reflejan en los valores de demanda para el recibo de caja

`persistencia` · `directa` · confianza alta · F12

**Descripción:** Mantis 67821 (GGM 18/10/2018): CALCULAR_DESFASE tambien refleja cada concepto RE01/RE02 en VLRES_DDAS para que el recibo de caja lo despliegue. UPDATE de VLD_VLOR_CNSTTDO, VLD_USRIO y VLD_FCHA_MDFCCION con WHERE por concepto, siniestro y amparo '01' (sin solicitud ni fecha de mora); si SQL%NOTFOUND inserta con origen 'G', pagado compania 0, pagado afianzado 0 y VLD_NMRO_PGOS = 0.
**Por qué se clasificó así:** Mantis 67821: refleja RE01/RE02 en VLRES_DDAS (origen 'G'); UPDATE sin solicitud ni mora en el WHERE (hallazgo).

**Condición en la forma:**
```sql
UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO, VLD_FCHA_MDFCCION WHERE VLD_CNCPTO_VLOR = REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VLD_CDGO_AMPRO = '01'; IF SQL%NOTFOUND INSERT INTO VLRES_DDAS (VLD_NMRO_SLCTUD, VLD_FCHA_MRA, VLD_RAM_CDGO, VLD_CNCPTO_VLOR, VLD_NMRO_SNSTRO, VLD_CDGO_AMPRO, VLD_VLOR_PGDO_CIA, VLD_VLOR_CNSTTDO, VLD_VLOR_PGDO_AFNZDO, VLD_USRIO, VLD_FCHA_MDFCCION, VLD_ORGEN, VLD_NMRO_PGOS) VALUES (:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_RAM_CDGO,REC,:SNA_NMRO_SNSTRO,'01',0,V_VALOR,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,'G',0)
```

**Mensaje al usuario:** No se pudo actualizar el valor por recuperación EN VLRES_DDAS. / No se pudo ingresar el valor por recuperación. en vlres_ddas
**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_REFLEJAR_RECUPERACION_EN_DEUDA`

## F15 (21)

### RN-140 · En pólizas SIMON el día de la mora debe coincidir con el día de inicio de vigencia

`validacion_campo` · `directa` · confianza alta · F15

**Descripción:** En pólizas SIMON el día de la fecha de mora debe coincidir con el día de inicio de vigencia inicial de la póliza (POL_FCHA_DSDE_INCIAL). Como el mensaje se levanta con TRUE, el CLEAR_FORM posterior es inalcanzable.
**Por qué se clasificó así:** En pólizas SIMON el día de la mora debe coincidir con el día de inicio de vigencia inicial. CLEAR_FORM posterior inalcanzable.

**Condición en la forma:**
```sql
IF :SNA_POLIZA_SIMON IS NOT NULL THEN SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA; IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD')
```

**Mensaje al usuario:** El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. <V_FECHA>  Verifique y cambie la fecha mora
**Origen en la forma:** KEY-COMMIT · `fmt:L231-L243`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_COHERENCIA_FECHAS`

### RN-141 · Un error al consultar la póliza detiene el guardado

`validacion_campo` · `directa` · confianza alta · F15

**Descripción:** Cualquier error al consultar la póliza (incluido NO_DATA_FOUND) detiene el guardado con FORM_TRIGGER_FAILURE.
**Por qué se clasificó así:** Cualquier error al consultar la póliza detiene el guardado.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** Error en la consulta de la Póliza
**Origen en la forma:** KEY-COMMIT · `fmt:L231-L243`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_COHERENCIA_FECHAS`

### RN-146 · La fecha de aviso del siniestro debe coincidir con la fecha de aviso digitada

`validacion_campo` · `adaptada` · confianza alta · F15

**Descripción:** La fecha de aviso del siniestro (SNA_FCHA_AVSO) debe coincidir con la fecha de aviso digitada (DRV_FCHA_AVISO). Si es válida se ejecuta POST.
**En la API:** La fecha de aviso del aviso (SNA_FCHA_AVSO) debe ser igual a la fecha de aviso recibida; si no, rechazar con 'La fecha de aviso siniestro es diferente a la fecha de aviso'.
**Por qué se clasificó así:** DRV_FCHA_AVISO es campo derivado de pantalla; en la API es un solo parámetro.

**Condición en la forma:**
```sql
IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO
```

**Mensaje al usuario:** La fecha de aviso siniestro es diferente a la fecha de aviso
**Origen en la forma:** KEY-COMMIT · `fmt:L260-L262`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_COHERENCIA_FECHAS`, `PRC_ORQ_VALIDAR_MODIFICACION`
**Decisiones del aprobador:** DA-36: reglas evaluadas con los datos ya cargados en la modificación y en los conceptos (D-16, D-18 y D-20)

### RN-147 · En póliza individual la liquidación debe iniciar en la fecha de mora si hay conceptos de cuenta

`validacion_campo` · `directa` · confianza alta · F15

**Descripción:** Mantis 68851 (GGM 19/10/2018): si el siniestro tiene conceptos con VPR_ESTDO_CNTA='S', GLOBAL.VLDO='N' y la póliza es individual, MIN(LQT_FCHA_DSDE) de la liquidación debe ser igual a la fecha de mora. NO_DATA_FOUND deja V_FECHA_DESDE nulo y no bloquea.
**Por qué se clasificó así:** Mantis 68851: con conceptos 'S', VLDO='N' y póliza individual, MIN(LQT_FCHA_DSDE) debe ser igual a la mora; NO_DATA_FOUND no bloquea. GLOBAL.VLDO pasa a valor calculado (R-G4-063).

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM VLRES_SNSTROS, VLRES_PRDCTO WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_ESTDO_CNTA = 'S'; IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN SELECT MIN(LQT_FCHA_DSDE) FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND LQT_FCHA_MRA = :DVA_FCHA_MRA; IF V_FECHA_DESDE != :DVA_FCHA_MRA
```

**Mensaje al usuario:** La fecha desde de la liquidacion es : <V_FECHA_DESDE> y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla
**Origen en la forma:** KEY-COMMIT · `fmt:L264-L288`
**Tablas:** `VLRES_SNSTROS`, `VLRES_PRDCTO`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_VALIDAR_FECHA_DESDE_LIQUIDACION`

### RN-148 · Si el canon indemnizado difiere del canon del seguro se registra un ajuste por la diferencia

`calculo` · `adaptada` · confianza alta · F15

**Descripción:** Si el canon ('01') indemnizado difiere del canon del seguro (ambos > 0), se inserta en AMNTOS_SNSTROS un ajuste del ramo de configuración (CNF_RAMO, hoy '12'), amparo '01' y concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha DD/MM/YYYY 09:08:06 de la mora, usuario de entrada y observación fija. Activa INSERTA_CANON. Un error inserta mensaje, CLEAR_FORM y PRESENTACION sin abortar el trigger. El '12' del INSERT posicional es el ramo (AMN_RAM_CDGO), no una novedad.
**En la API:** Si el canon '01' indemnizado difiere del del seguro (ambos > 0), insertar en AMNTOS_SNSTROS (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha de la mora; ante error deshacer la transacción y devolver error.
**Por qué se clasificó así:** DA-14: el ramo '12' pasa a configuración. Corrección de lectura: el '12' es el ramo (AMN_RAM_CDGO), no una novedad.

**Condición en la forma:**
```sql
VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO); IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN IF VR_SINIESTRO != VR_SEGURO THEN VR_DIF_CANON := VR_SEGURO - VR_SINIESTRO; INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION) VALUES(:SNA_NMRO_SNSTRO,CNF_RAMO,'01',FECHA,'01',VR_DIF_CANON,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,P_USUARIO,FECHA,'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.')
```

**Mensaje al usuario:** Error insertando el registro en amntos_snstros .<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L290-L319`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AJUSTE_CANON_CUOTA`
**Preguntas abiertas:** D-01: Origen de las constantes C_CNF_*.

### RN-149 · Si la cuota de administración indemnizada difiere de la del seguro se registra un ajuste

`calculo` · `adaptada` · confianza alta · F15

**Descripción:** Ídem para la cuota/administración (concepto '02'): si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, se inserta en AMNTOS_SNSTROS el ajuste del ramo CNF_RAMO (hoy '12'), amparo '01' y concepto '02', valor VR_SEGURO_ADMON - VR_SINIADMON; activa INSERTA_CUOTA. El mismo mensaje se usa en el error del INSERT y en la excepción general del bloque de validación. El '12' del INSERT posicional es el ramo, no una novedad.
**En la API:** Ídem para cuota '02': si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, insertar (con lista de columnas) un ajuste del ramo CNF_RAMO, amparo '01', concepto '02', valor VR_SEGURO_ADMON - VR_SINIADMON.
**Por qué se clasificó así:** DA-14: el ramo '12' pasa a configuración. Corrección de lectura: el '12' es el ramo (AMN_RAM_CDGO), no una novedad.

**Condición en la forma:**
```sql
IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON THEN VR_DIF_CUOTA := VR_SEGURO_ADMON - VR_SINIADMON; INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA_AMNTO, AMN_CNCPTO, AMN_VLOR, AMN_VLOR_FRA, AMN_SLCTUD, AMN_FCHA_MRA, AMN_USRIO, AMN_FCHA_ACTLZCION, AMN_OBSRVCION) VALUES(:SNA_NMRO_SNSTRO,CNF_RAMO,'01',FECHA,'02',VR_DIF_CUOTA,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,P_USUARIO,FECHA,'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.')
```

**Mensaje al usuario:** Error consultando los valores del seguro e indemnizaciones .<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L290-L319`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_INSERTAR_AJUSTE_CANON_CUOTA`

### RN-NEW-101 · El valor del siniestro y el del seguro se obtienen por solicitud, mora y concepto

`calculo` · `directa` · confianza alta · F15

**Descripción:** VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) de AMNTOS_SNSTROS del concepto y VR_SEGURO = RVL_VLOR vigente, por solicitud y mora; si no hay datos ambos son 0. No filtra por ramo ni póliza; con varios RVL_VLOR distintos produce TOO_MANY_ROWS y cae al error con TRUE.
**Por qué se clasificó así:** VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) y VR_SEGURO = RVL_VLOR por solicitud y mora; sin datos, 0. Hallazgo: no filtra ramo ni póliza y puede dar TOO_MANY_ROWS.

**Condición en la forma:**
```sql
SELECT SUM(AMN_VLOR), RVL_VLOR INTO VR_SINIESTRO, VR_SEGURO FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_FCHA_SNSTRO = FECHA AND SNA_NMRO_SNSTRO = AMN_NMRO_SNSTRO AND RVL_NMRO_ITEM = SNA_NMRO_ITEM AND RVL_CNCPTO_VLOR = CONCEPTO AND AMN_CNCPTO = RVL_CNCPTO_VLOR GROUP BY RVL_VLOR
```

**Mensaje al usuario:** Error en la consulta de los valores del seguro e indemnizaciones. <SQLERRM>
**Origen en la forma:** VALIDA_SEGURO_INDEMNIZA · `fmt:L14994`
**Tablas:** `AVSOS_SNSTROS`, `AMNTOS_SNSTROS`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CALCULAR_AJUSTE_CANON_CUOTA`
**Preguntas abiertas:** D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-N

### RN-150 · Tras guardar, el aviso debe existir en cabecera y avisos de siniestro para continuar

`precondicion` · `directa` · confianza alta · F15

**Descripción:** Tras el POST, el aviso (cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS) debe existir (VALIDAR_DVA = 'N'); si no, no se continúa. El mensaje usa SQLERRM de una sentencia anterior (normalmente ORA-0000).
**Por qué se clasificó así:** Tras persistir, la cabecera de la deuda y el aviso deben existir; si no, error. Hallazgo: el mensaje usa SQLERRM de una sentencia anterior.

**Condición en la forma:**
```sql
IF VALIDAR_DVA = 'N' THEN ... ELSE MOSTRAR_MENSAJE(...)
```

**Mensaje al usuario:** Error creando el aviso del siniestro.<SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L359-L363`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VERIFICAR_AVISO_CREADO`

### RN-NEW-102 · Antes de generar la deuda se validan las reglas de cuota en liquidación

`integracion` · `adaptada` · confianza media · F15

**Descripción:** Antes de generar la deuda se ejecuta VALIDAR_CUOTA (reglas en liquidación). VALIDA_CNCPTO_SIN no se implementa: en la forma es inoperante (H-06) y se decidió replicar lo que hace hoy, que es no insertar nada.
**En la API:** Antes de generar la deuda (FU_ACTUALIZA_DEUDA, R-G6-012), registro invoca VALIDAR_CUOTA del paquete de liquidación (dueña de la lógica: R-G1-034 y R-G1-036). No se invoca VALIDA_CNCPTO_SIN: se replica lo que hace hoy la forma (H-06, DA-06).
**Por qué se clasificó así:** DA-01: liquidación es dueña de VALIDAR_CUOTA; registro solo la invoca antes de la deuda. DA-06: VALIDA_CNCPTO_SIN no se implementa.

**Condición en la forma:**
```sql
VALIDAR_CUOTA;
```

**Origen en la forma:** KEY-COMMIT · `fmt:L359-L362`
**Se implementa en:** `PRC_INVOCAR_VALIDAR_CUOTA`

### RN-151 · La deuda debe generarse bien tras validar cuota y concepto; si falla se limpia la forma

`integracion` · `directa` · confianza alta · F15

**Descripción:** Tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13) la deuda debe generarse correctamente: FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) debe retornar TRUE; si no, se limpia la forma. Si VALIDAR_DEUDA <> 'N' se muestra 'Error creando deuda.'||SQLERRM.
**Por qué se clasificó así:** FU_ACTUALIZA_DEUDA debe retornar TRUE tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13); si no, 'La Deuda no se Genero'.

**Condición en la forma:**
```sql
IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN IF VALIDAR_DEUDA = 'N' ... ELSE
```

**Mensaje al usuario:** La Deuda no se Genero, Intente Salvar Nuevamente
**Origen en la forma:** KEY-COMMIT · `fmt:L360-L364`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_VERIFICAR_DEUDA_GENERADA`

### RN-152 · La solicitud con fecha de mora debe tener al menos un valor de deuda registrado

`precondicion` · `directa` · confianza alta · F15

**Descripción:** Debe existir al menos un registro en VLRES_DDAS de la solicitud y fecha de mora. El mensaje concatena sqlerrm que no corresponde a un error en ese punto. Cualquier excepción del bloque muestra 'error consultando valores deudas de la solicitud '||sqlerrm.
**Por qué se clasificó así:** Debe existir al menos un registro en VLRES_DDAS de la solicitud y mora. Hallazgo: el mensaje concatena sqlerrm sin error.

**Condición en la forma:**
```sql
SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0
```

**Mensaje al usuario:** No se creó la deuda del siniestro. Consulte al administrador del sistema. <sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L365-L376`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_VERIFICAR_DEUDA_GENERADA`

### RN-NEW-104 · Un siniestro debe conservar al menos un concepto de valor o se rechaza y se borra la deuda

`precondicion` · `adaptada` · confianza alta · F15

**Descripción:** Un siniestro debe tener al menos un concepto de valor. En la forma, VALIDAR_DEUDA devuelve 'S' cuando no hay filas en VLRES_SNSTROS del siniestro y el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique' (GGM 15/02/2011) nunca se mostraba porque está después del RETURN. Hoy el usuario recibe 'Error la deuda del siniestro no fue creada' y se borra la deuda.
**En la API:** Al guardar, si el siniestro no tiene ningún concepto en VLRES_SNSTROS se rechaza la operación con el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique'. Es el resultado que la forma produce hoy (la deuda no se crea y se descarta), con el mensaje de la intención original.
**Por qué se clasificó así:** DA-07: decisión del aprobador (H-07): rechazar el siniestro sin conceptos con el mensaje original.

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = <siniestro>; si NVL(conteo,0) = 0 => rechazo
```

**Mensaje al usuario:** No puede borrar todos los conceptos del siniestro. Verifique
**Origen en la forma:** VALIDAR_DEUDA · `fmt:L14619-L14663`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `VLRES_SNSTROS`, `VLRES_DDAS`
**Se implementa en:** `PRC_VALIDAR_CONCEPTOS_MINIMOS`
**Decisiones del aprobador:** DA-07: siniestro sin conceptos (H-07)

### RN-154 · El ajuste de canon o cuota aumenta la deuda de su concepto por el número de períodos

`calculo` · `directa` · confianza media · F15

**Descripción:** Si se insertó ajuste de canon, la deuda del concepto '01' aumenta en VR_DIF_CANON * VSN_PRDOS; igual para la cuota (concepto '02', VR_DIF_CUOTA) si INSERTA_CUOTA = 'S'. El WHERE usa :SNA_NMRO_ITEM y :SNA_FCHA_SNSTRO como solicitud y mora.
**Por qué se clasificó así:** Si se insertó ajuste de canon o cuota, la deuda '01'/'02' aumenta en diferencia * VSN_PRDOS. Confianza media; el WHERE usa SNA_NMRO_ITEM y SNA_FCHA_SNSTRO.

**Condición en la forma:**
```sql
IF INSERTA_CANON = 'S' THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS) WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO AND VLD_CNCPTO_VLOR = '01'; IF INSERTA_CUOTA = 'S' THEN (idéntico con VR_DIF_CUOTA y '02')
```

**Mensaje al usuario:** Error actualizando la deuda .<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L437-L470`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_AJUSTAR_DEUDA_CANON_CUOTA`

### RN-NEW-96 · Al actualizar la deuda se borran los conceptos sin recibo y se suma lo ya pagado

`persistencia` · `directa` · confianza alta · F15

**Descripción:** FU_ACTUALIZA_DEUDA, borrado previo: suma VLD_VLOR_PGDO_AFNZDO como total ya pagado y borra de VLRES_DDAS los conceptos cuyo VPR_ESTDO_CNTA no sea 'D' y que no tengan recibo en ESTADO_CTA_RCBOS/PRDCTO_RCDO. Un error pone el resultado en FALSE.
**Por qué se clasificó así:** FU_ACTUALIZA_DEUDA: borra de VLRES_DDAS los conceptos sin recibo cuyo VPR_ESTDO_CNTA no es 'D'; suma lo pagado afianzado previo; un error devuelve FALSE.

**Condición en la forma:**
```sql
DELETE FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D') AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO WHERE EST_SLCTUD = VLD_NMRO_SLCTUD AND EST_FCHA_MRA = VLD_FCHA_MRA AND EST_CDGO_CNCPTO = PRC_CNCPTO_RCDO AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR)
```

**Mensaje al usuario:** Error borrando la deuda <sqlerrm>
**Origen en la forma:** FU_ACTUALIZA_DEUDA · `fmt:L14019-L14209`
**Tablas:** `VLRES_DDAS`, `VLRES_PRDCTO`, `ESTADO_CTA_RCBOS`, `PRDCTO_RCDO`
**Se implementa en:** `PRC_RECONSTRUIR_DEUDA_VALORES`

### RN-NEW-97 · El valor de deuda por concepto toma el menor entre avisado y constituido según el amparo

`calculo` · `directa` · confianza alta · F15

**Descripción:** FU_ACTUALIZA_DEUDA, valor de deuda por concepto de VLRES_SNSTROS (sin recibo, orden VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR). Si constituido <> 0: amparo <> '01' => menor entre avisado y constituido; amparo '01' => avisado si VPR_TPO_VLOR='R', constituido en otro caso. Si constituido = 0: avisado si 'R', 0 en otro caso.
**Por qué se clasificó así:** Valor de deuda por concepto: menor entre avisado y constituido si amparo <> '01'; en '01' avisado si 'R', constituido en otro caso. Amparo '01' configurable.

**Condición en la forma:**
```sql
IF VSN_VLOR_CNSTTDO <> 0 THEN IF VSN_CDGO_AMPRO != '01' THEN VALOR := LEAST(VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO) ELSE IF VPR_TPO_VLOR = 'R' THEN VALOR := VSN_VLOR_AVSDO ELSE VALOR := VSN_VLOR_CNSTTDO; ELSE IF VPR_TPO_VLOR = 'R' THEN VALOR := VSN_VLOR_AVSDO ELSE VALOR := 0
```

**Origen en la forma:** FU_ACTUALIZA_DEUDA · `fmt:L14019-L14209`
**Tablas:** `VLRES_SNSTROS`, `VLRES_PRDCTO`, `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_DEUDA_POR_CONCEPTO`
**Preguntas abiertas:** D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-N

### RN-NEW-98 · Lo ya pagado o afianzado se reparte entre los conceptos hasta el valor de cada uno

`calculo` · `directa` · confianza alta · F15

**Descripción:** FU_ACTUALIZA_DEUDA, reparto de lo ya pagado/afianzado: el total previo se asigna secuencialmente por concepto, hasta el valor de cada concepto, y se descuenta del saldo por repartir.
**Por qué se clasificó así:** Reparto secuencial de lo pagado/afianzado por concepto hasta el valor de cada uno.

**Condición en la forma:**
```sql
IF TOTAL_PGDO_AFNZDO > 0 THEN IF TOTAL_PGDO_AFNZDO >= VALOR THEN VALOR_PGDO_AFNZDO := VALOR ELSE VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO; TOTAL_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO - VALOR_PGDO_AFNZDO
```

**Origen en la forma:** FU_ACTUALIZA_DEUDA · `fmt:L14019-L14209`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_CALCULAR_DEUDA_POR_CONCEPTO`

### RN-NEW-99 · La deuda de cada concepto con valor positivo se suma si existe o se inserta si no

`persistencia` · `directa` · confianza alta · F15

**Descripción:** FU_ACTUALIZA_DEUDA, upsert (solo si VALOR > 0): UPDATE suma VALOR a VLD_VLOR_CNSTTDO (WHERE sin VLD_FCHA_MRA); si no existe fila, INSERT en VLRES_DDAS con pagado = VALOR_PGDO_AFNZDO, usuario de entrada (P_USUARIO; la forma guardaba USER de la base), SYSDATE, origen 'G' y VLD_NMRO_PGOS = 1 (otras unidades usan 0 y 2). INSERT posicional: en el diseño usar lista de columnas.
**Por qué se clasificó así:** DA-08 (H-23): se guarda el usuario de entrada en VLD_USRIO y no el usuario de la base. Pendientes de diseño: UPDATE sin VLD_FCHA_MRA en el WHERE y VLD_NMRO_PGOS = 1 frente a 0 y 2 en otras unidades.

**Condición en la forma:**
```sql
IF VALOR > 0 THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR WHERE VLD_RAM_CDGO = VSN_RAM_CDGO AND VLD_CDGO_AMPRO = VSN_CDGO_AMPRO AND VLD_NMRO_SNSTRO = VSN_NMRO_SNSTRO AND VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_CNCPTO_VLOR = VSN_CNCPTO_VLOR; IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS VALUES (NMRO_SLCTUD,FCHA_MRA,VSN_RAM_CDGO,VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,0,VALOR,VALOR_PGDO_AFNZDO,P_USUARIO,SYSDATE,'G',1)
```

**Mensaje al usuario:** Error insertando la deuda para el concepto <concepto> <SQLERRM> / Error actualizando la deuda para el concepto <concepto> <SQLERRM>
**Origen en la forma:** FU_ACTUALIZA_DEUDA · `fmt:L14019-L14209`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_RECONSTRUIR_DEUDA_VALORES`
**Preguntas abiertas:** D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-N

### RN-NEW-100 · Si tras reconstruir la deuda no quedan valores registrados, la actualización falla

`precondicion` · `directa` · confianza alta · F15

**Descripción:** FU_ACTUALIZA_DEUDA, verificación final (Mantis 24735, GGM 25/03/2014): si tras reconstruir no hay filas en VLRES_DDAS (cuenta con :DVA_NMRO_SLCTUD y :DVA_FCHA_MRA, no con los parámetros) retorna FALSE y muestra error con TRUE.
**Por qué se clasificó así:** Mantis 24735: sin filas en VLRES_DDAS tras reconstruir devuelve FALSE y error. Hallazgo: cuenta con :DVA_* y no con los parámetros.

**Condición en la forma:**
```sql
SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0 THEN RESUL := FALSE
```

**Mensaje al usuario:** No se genero la deuda. Salga de la forma e ingrese nuevamente el siniestro <sqlerrm>
**Origen en la forma:** FU_ACTUALIZA_DEUDA · `fmt:L14019-L14209`
**Tablas:** `VLRES_DDAS`
**Se implementa en:** `PRC_VERIFICAR_DEUDA_GENERADA`
**Preguntas abiertas:** D-17: Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-N

### RN-155-A · El responsable de cobro y el alistamiento se obtienen del aviso de siniestro

`integracion` · `directa` · confianza alta · F15

**Descripción:** Se obtiene el responsable de cobro del siniestro (SNA_NMROID_CBRDOR, SNA_TPOID_CBRDOR) y el número de alistamiento, uniendo AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO y DEUDAS_CLIENTES (GGM 23/06/2011). NO_DATA_FOUND y otros errores limpian la forma.
**Por qué se clasificó así:** Responsable de cobro y número de alistamiento (AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO, DEUDAS_CLIENTES); errores limpian la forma en el original.

**Condición en la forma:**
```sql
SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR,NUMERO_ALISTAMIENTO INTO V_ID_RESPONSABLE,V_TIPO_ID_RESPONSABLE,V_ALISTA FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA AND DE.NUMERO_OBLIGACION = SNA_NMRO_ITEM AND DE.FECHA_INICIO_SINIESTRO = SNA_FCHA_SNSTRO AND DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA
```

**Mensaje al usuario:** No existe el siniestro  / Error Trayendo los datos del cobrador en SAI.<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L471-L489`
**Tablas:** `AVSOS_SNSTROS`, `OBLIGACIONES_ALISTAMIENTO`, `DEUDAS_CLIENTES`
**Se implementa en:** `PRC_COPIAR_RESPONSABLE_COBRO`
**Preguntas abiertas:** D-06: RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMI

### RN-155-B · El responsable de cobro se copia a la ubicación de la carpeta del alistamiento

`persistencia` · `directa` · confianza alta · F15

**Descripción:** El responsable de cobro se copia a CARPETA_UBICACION (tipo e id responsable, usuario y fecha de modificación) por número de alistamiento. Si V_ERROR = 'N' informa éxito. Esta actualización se hace aquí porque dejarla en el paquete de ubicación exige un rollback (GGM 23/06/2011).
**Por qué se clasificó así:** UPDATE de CARPETA_UBICACION con el responsable de cobro; usuario por parámetro; el aviso 'INFORMACION ACTUALIZADA' pasa a resultado exitoso.

**Condición en la forma:**
```sql
UPDATE CARPETA_UBICACION SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE, ID_RESPONSABLE = V_ID_RESPONSABLE, USUARIO_MODIFICACION = :PARAMETER.P_CODIGO_USUARIO, FECHA_MODIFICACION = SYSDATE WHERE NUMERO_ALISTAMIENTO = V_ALISTA; IF :V_ERROR = 'N' THEN MOSTRAR_MENSAJE('INFORMACION ACTUALIZADA','I',FALSE)
```

**Mensaje al usuario:** INFORMACION ACTUALIZADA (I) / Error actualizando la ubicación del siniestro.<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L490-L508`
**Tablas:** `CARPETA_UBICACION`
**Se implementa en:** `PRC_COPIAR_RESPONSABLE_COBRO`
**Preguntas abiertas:** D-06: RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMI

### RN-158 · El guardado se confirma con un único commit al final y se vuelve al bloque de deuda

`integracion` · `adaptada` · confianza alta · F15

**Descripción:** Único COMMIT activo al final de KEY-COMMIT (los internos fueron comentados por JRIO 26/06/2019); después GO_BLOCK('DVA') y GO_ITEM('DVA_NMRO_SLCTUD'). Tras errores con MOSTRAR_MENSAJE(...,FALSE) el flujo continúa hasta este COMMIT con la forma ya limpiada.
**En la API:** La API confirma la transacción una sola vez al final; ante errores previos deshace y no confirma.
**Por qué se clasificó así:** COMMIT final y navegación de pantalla (JRIO 26/06/2019 comentó los internos).

**Condición en la forma:**
```sql
COMMIT; GO_BLOCK('DVA'); GO_ITEM('DVA_NMRO_SLCTUD')
```

**Origen en la forma:** KEY-COMMIT · `fmt:L658-L666`
**Se implementa en:** `PRC_REGISTRAR_SINIESTRO`

## F16 (4)

### RN-160 · El vencimiento del límite de cobertura se calcula con el último límite registrado

`calculo` · `directa` · confianza alta · F16

**Descripción:** Vencimiento del límite de cobertura = TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HST_SOLICITUD,HST_NMRO_PLZA,'00','12','01'),HST_LIMITE_MESES)) del último registro (MAX(HST_FCHA_ACT)) de tipo 'C' con NVL(HST_LIMITE_MESES,0) <> 0 de la solicitud. Proyecto Límites de cobertura e indemnización, JRIO 11/12/2017. Literales '00','12','01' fijos.
**Por qué se clasificó así:** Vencimiento del límite de cobertura = ADD_MONTHS(FECHA_INGRESO_SEG, HST_LIMITE_MESES) del último límite 'C'. Literales '00','12','01' deben ser configurables.

**Condición en la forma:**
```sql
SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),HL.HST_LIMITE_MESES)) INTO FCHA_VENC_LIM FROM HIST_LIMITES_COB_INDEM HL WHERE HL.HST_TIPO_LIMITE = 'C' AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT) FROM HIST_LIMITES_COB_INDEM HL1 WHERE HL1.HST_TIPO_LIMITE = 'C' AND NVL(HL1.HST_LIMITE_MESES,0) <> 0 AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA AND HL1.HST_SOLICITUD = :DVA_NMRO_SLCTUD)
```

**Origen en la forma:** KEY-COMMIT (tramo límites de cobertura) · `fmt:L396-L414`
**Tablas:** `HIST_LIMITES_COB_INDEM`
**Se implementa en:** `PRC_CALCULAR_VENCIMIENTO_LIMITE`

### RN-161 · Un error o la falta de límite de cobertura deja el vencimiento vacío y no se objeta

`validacion_campo` · `directa` · confianza alta · F16

**Descripción:** Cualquier error o ausencia de límite deja FCHA_VENC_LIM en NULL, con lo que no se objeta (fallo silencioso incluso ante errores técnicos).
**Por qué se clasificó así:** Hallazgo: cualquier error o ausencia de límite deja FCHA_VENC_LIM NULL (fallo silencioso incluso ante errores técnicos); decisión de la persona.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN FCHA_VENC_LIM := NULL
```

**Origen en la forma:** KEY-COMMIT (tramo límites de cobertura) · `fmt:L396-L414`
**Tablas:** `HIST_LIMITES_COB_INDEM`
**Se implementa en:** `PRC_CALCULAR_VENCIMIENTO_LIMITE`

### RN-162 · Se objeta por límite de cobertura si este vence en o antes de la fecha de mora

`estado` · `adaptada` · confianza alta · F16

**Descripción:** El siniestro queda objetado por cobertura de indemnización si el vencimiento del límite es menor o igual a la fecha de mora (si es el mismo día también se objeta). Mensaje informativo con FALSE: no detiene el guardado.
**En la API:** Si el vencimiento del límite <= mora, el resultado incluye la advertencia 'El siniestro quedara Objetado por Cobertura de Indemnización.. <fecha>' y se procede a objetar.
**Por qué se clasificó así:** Mensaje 'I' con FALSE; igual día también objeta.

**Condición en la forma:**
```sql
IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN MOSTRAR_MENSAJE(...,'I',FALSE)
```

**Mensaje al usuario:** El siniestro quedara Objetado por Cobertura de Indemnización..  <FCHA_VENC_LIM>
**Origen en la forma:** KEY-COMMIT (tramo límites de cobertura) · `fmt:L399-L414`
**Se implementa en:** `PRC_OBJETAR_POR_LIMITE`

### RN-163 · La objeción del siniestro se registra por el paquete de objetar y subsanar

`integracion` · `adaptada` · confianza alta · F16

**Descripción:** La objeción se hace con PKG_OBJETAR_SUBSANAR.PRC_OBJETAR (solicitud, siniestro, mora, amparo '01', ramo de configuración CNF_RAMO (hoy '12'), estado del siniestro, deducción 0, '03', 'S', OUT VMENSAJE). Un VMENSAJE no nulo cancela el guardado (CLEAR_FORM y PRESENTACION). El mensaje de error concatena sqlerrm en lugar de VMENSAJE. Significado de los parámetros '03' y 'S' no visible.
**En la API:** Invocar PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(solicitud, siniestro, mora, amparo '01', ramo CNF_RAMO, estado, 0, '03', 'S', OUT VMENSAJE); si VMENSAJE no es nulo, deshacer la transacción y devolver error.
**Por qué se clasificó así:** DA-14: el ramo '12' pasa a configuración.

**Condición en la forma:**
```sql
PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,:DVA_FCHA_MRA,'01',CNF_RAMO,:SNA.SNA_ESTDO_SNSTRO,0,'03','S',VMENSAJE); IF VMENSAJE IS NOT NULL
```

**Mensaje al usuario:** Error al Objetar el Siniestro. <sqlerrm>
**Origen en la forma:** KEY-COMMIT (tramo límites de cobertura) · `fmt:L399-L414`
**Se implementa en:** `PRC_OBJETAR_POR_LIMITE`
**Preguntas abiertas:** D-01: Origen de las constantes C_CNF_*.

## F17 (4)

### RN-164 · Solo las pólizas de tipo C generan reserva

`precondicion` · `directa` · confianza alta · F17

**Descripción:** Solo las pólizas de tipo 'C' (PLZAS.POL_TPOPLZA) generan reserva. Antes se hace GO_BLOCK('VSN') y FIRST_RECORD. Sin EXCEPTION: NO_DATA_FOUND de la póliza aborta el trigger.
**Por qué se clasificó así:** Solo pólizas tipo 'C' generan reserva. Sin EXCEPTION: NO_DATA_FOUND aborta el trigger (hallazgo). Tipo 'C' configurable.

**Condición en la forma:**
```sql
SELECT POL_TPOPLZA INTO V_TIPO FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA; IF V_TIPO = 'C' THEN
```

**Origen en la forma:** KEY-COMMIT (tramo reservas MABO) · `fmt:L627-L657`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CALCULAR_RESERVA`

### RN-165 · La reserva suma el valor asegurado de los conceptos 01 y 02 del siniestro

`calculo` · `directa` · confianza alta · F17

**Descripción:** La reserva es la suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' de los registros del bloque VSN, recorridos con NEXT_RECORD hasta LAST_RECORD, sin filtro por amparo. La variable se llama V_DRV_VLOR_CNSTTDO pero acumula el valor asegurado.
**Por qué se clasificó así:** Reserva = suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' sin filtro por amparo. Hallazgo: la variable se llama V_DRV_VLOR_CNSTTDO pero acumula el asegurado.

**Condición en la forma:**
```sql
LOOP IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN V_DRV_VLOR_CNSTTDO := NVL(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO; END IF; EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE'; NEXT_RECORD; END LOOP
```

**Origen en la forma:** KEY-COMMIT (tramo reservas MABO) · `fmt:L627-L657`
**Se implementa en:** `PRC_CALCULAR_RESERVA`

### RN-166 · La reserva solo se registra si el total acumulado es distinto de cero

`precondicion` · `directa` · confianza alta · F17

**Descripción:** Solo se registra la reserva si el total acumulado es distinto de cero.
**Por qué se clasificó así:** Solo se registra la reserva si el total acumulado es distinto de cero (pkg_cntrol_reserva.prc_ingreso_reserva).

**Condición en la forma:**
```sql
IF NVL(V_DRV_VLOR_CNSTTDO,0) <> 0 THEN pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO, :SNA.SNA_RAM_CDGO, V_DRV_VLOR_CNSTTDO, VMENSAJE)
```

**Origen en la forma:** KEY-COMMIT (tramo reservas MABO) · `fmt:L627-L657`
**Se implementa en:** `PRC_CALCULAR_RESERVA`

### RN-167 · Si el ingreso de la reserva devuelve mensaje, el siniestro no se crea y se deshace todo

`integracion` · `adaptada` · confianza alta · F17

**Descripción:** Si PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA devuelve mensaje, el siniestro no se crea (JRIO 26/06/2019, manejo de errores): mensaje E con FALSE, CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION; el flujo continúa hasta el COMMIT final con la forma limpiada. El COMMIT tras la llamada está comentado.
**En la API:** Si PRC_INGRESO_RESERVA devuelve mensaje, deshacer la transacción, no crear el siniestro y devolver error 'Error al Ingresar Reserva del Siniestro. <mensaje> No Se Crea Siniestro.'.
**Por qué se clasificó así:** CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION pasan a rollback y error; la forma usa 'E' con FALSE y continúa hasta el COMMIT final.

**Condición en la forma:**
```sql
IF VMENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(...,'E',FALSE); CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK); PRESENTACION
```

**Mensaje al usuario:** Error al Ingresar Reserva del Siniestro. <VMENSAJE> No se Crea Siniestro.
**Origen en la forma:** KEY-COMMIT (tramo reservas MABO) · `fmt:L627-L657`
**Se implementa en:** `PRC_INGRESAR_RESERVA`
**Preguntas abiertas:** D-07: PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBA

## Descartadas (110)

### R-G1-008 · La consulta del último aumento del canon está desactivada por lentitud

`ui` · `descartada` · confianza alta · F2 · no vigente

**Descripción:** TRAER_ULTIMO_AUMENTO está comentada en DVA POST-QUERY por lentitud (GGM 09/10/2014); no se ejecuta.
**Por qué se clasificó así:** vigente=false: TRAER_ULTIMO_AUMENTO comentada por lentitud.

**Condición en la forma:**
```sql
--TRAER_ULTIMO_AUMENTO;
```

**Origen en la forma:** POST-QUERY (DVA) · `fmt:L2174-L2214`

### R-G1-023 · Se puede restringir la consulta de avisos por la descripción de la causa del siniestro

`ui` · `descartada` · confianza media · F2

**Descripción:** PRE-QUERY de SNA: si el usuario digita DSP_CAS_DSCRPCION en ENTER-QUERY, restringe SNA por subconsulta sobre CAUSAS_SNSTRO (CAS_DSCRPCION LIKE).
**Por qué se clasificó así:** ui: restricción de ENTER-QUERY por descripción de causa.

**Condición en la forma:**
```sql
def_where := '((SNA_CAUSA_SNSTRO, SNA_RAM_CDGO) IN (SELECT CAS_CDGO_CAUSA, CAS_RAM_CDGO FROM CAUSAS_SNSTRO WHERE (CAS_DSCRPCION LIKE ''' || :SNA.DSP_CAS_DSCRPCION || '''))'
```

**Origen en la forma:** PRE-QUERY (SNA) / CGFK$DEFAULT_WHERE · `fmt:L4205-L4288`
**Tablas:** `AVSOS_SNSTROS`, `CAUSAS_SNSTRO`

### R-G1-025 · Al validar la solicitud se reinician las marcas de póliza de desempleo, carencia y póliza

`calculo` · `descartada` · confianza alta · F3

**Descripción:** Al validar DVA_NMRO_SLCTUD se reinician las marcas POLIZA_DESEMPLEO, PRDO_CARENCIA y MARCA_POLIZA antes de revalidar.
**Por qué se clasificó así:** Reinicio de variables de pantalla; el paquete calcula las marcas en cada llamada.

**Condición en la forma:**
```sql
:POLIZA_DESEMPLEO := NULL; :PRDO_CARENCIA := NULL; :MARCA_POLIZA := NULL;
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`

### R-G1-032 · El estado de una póliza individual no bloquea porque su mensaje está desactivado

`estado` · `descartada` · confianza alta · F3 · no vigente

**Descripción:** Rama ESTADO NOT IN ('V','P') de póliza individual: el MOSTRAR_MENSAJE está comentado y la rama ejecuta null; el estado de la póliza no genera bloqueo.
**Por qué se clasificó así:** vigente=false: rama con mensaje comentado que ejecuta null.

**Condición en la forma:**
```sql
IF ESTADO NOT IN ('V','P') THEN --MOSTRAR_MENSAJE(...,'E',TRUE); null;
```

**Mensaje al usuario:** La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `PLZAS`

### R-G1-035 · La verificación del saldo de certificados de la póliza individual fue reemplazada por la de pago

`estado` · `descartada` · confianza alta · F3 · no vigente

**Descripción:** Verificación anterior del saldo de la póliza individual por CRTFCDOS.CER_VLOR_SLDO (SUM > 0 bloquea) comentada; reemplazada por FUN_VALIDA_PAGO_PLZA.
**Por qué se clasificó así:** vigente=false: verificación por CRTFCDOS comentada, reemplazada por FUN_VALIDA_PAGO_PLZA.

**Condición en la forma:**
```sql
/* SELECT SUM(CER_VLOR_SLDO) INTO SALDO FROM CRTFCDOS WHERE CER_NMRO_PLZA = P_NMRO_PLZA AND CER_CLSE_PLZA = P_CLSE_PLZA AND CER_RAM_CDGO = P_RAM_CDGO; IF NVL(SALDO,0) > 0 THEN ... */
```

**Mensaje al usuario:** No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. El saldo es <saldo>
**Origen en la forma:** FU_VALIDA_SOLICITUD · `fmt:L10624-L10816`
**Tablas:** `CRTFCDOS`

### R-G1-044 · La alerta de límite especial de la solicitud está comentada y no se aplica

`validacion_campo` · `descartada` · confianza alta · F3 · no vigente

**Descripción:** Alerta de límite especial de la solicitud (uriel garcia 28/04/2010) con pkg_analisis.fun_ValorLmteSlctud comentada; no está activa.
**Por qué se clasificó así:** vigente=false: alerta de límite especial comentada.

**Condición en la forma:**
```sql
--v_ValorLimite number := pkg_analisis.fun_ValorLmteSlctud(:dva.dva_nmro_slctud,'I');
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD) · `fmt:L2253-L2376`

### R-G1-052 · Al cambiar la fecha de aviso del siniestro se recalcula la fecha de pago

`calculo` · `descartada` · confianza alta · F4

**Descripción:** Al validar SNA_FCHA_AVSO se recalcula SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO; error de la función aborta (tipo 'e', TRUE); fecha nula aborta con 'No encontro fecha de pago ..' (tipo 'E', TRUE).
**Por qué se clasificó así:** duplicada de R-G1-048 y R-G1-051 (mismo cálculo y rechazo en otro trigger).

**Condición en la forma:**
```sql
:SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); IF :SNA_FCHA_PGO IS NULL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** Error en la  consulta de la fecha de pago.<sqlerrm> | No encontro fecha de pago ..<sqlerrm>
**Origen en la forma:** WHEN-VALIDATE-ITEM (SNA.SNA_FCHA_AVSO) · `fmt:L4578-L4614`

### R-G1-066 · La regla de 180 días de la fecha de mora se repite al salir del campo

`validacion_campo` · `descartada` · confianza alta · F4

**Descripción:** Repetición de la regla de 180 días de la fecha de mora al salir con KEY-NEXT-ITEM (el mensaje dice 'a 6 meses' en lugar de 'que 6 meses').
**Por qué se clasificó así:** duplicada de R-G1-063 (misma regla de 180 días en otro trigger).

**Condición en la forma:**
```sql
IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** La Fecha de Mora no Puede ser menor a 6 meses
**Origen en la forma:** KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA) · `fmt:L2685-L2755`

### R-G1-069 · La validación de mora más reciente se repite al verificar siniestro anterior

`estado` · `descartada` · confianza alta · F4

**Descripción:** Sadith 31/08/2023: la misma validación de 'mora más reciente' se duplica en VERIFICAR_SIN_ANTERIOR (mismas consultas, sin indemnizar con fecha de mora hacia atrás de un siniestro vigente). Informa con FALSE y EXIT_FORM(NO_COMMIT,FULL_ROLLBACK).
**Por qué se clasificó así:** duplicada de R-G1-068 (misma validación en VERIFICAR_SIN_ANTERIOR).

**Condición en la forma:**
```sql
IF fecha_mora <= ultima_fecha_mora THEN MOSTRAR_MENSAJE(...,'E',False); EXIT_FORM(NO_COMMIT,FULL_ROLLBACK)
```

**Mensaje al usuario:** Existe un siniestro con fecha de mora  mas reciente <ultima_fecha_mora>. No se puede grabar este siniestro.
**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `AVSOS_SNSTROS`, `AMPROS_SNSTROS`

### R-G1-079 · Variante comentada que validaba liquidaciones en estado 01 y no se ejecuta

`estado` · `descartada` · confianza media · F4 · no vigente

**Descripción:** Variante de la validación de liquidaciones con LQT_ESTDO_LQDCION = '01' (validar si hay otro siniestro nuevo, Sadith 31/08/2023) comentada; no se ejecuta.
**Por qué se clasificó así:** vigente=false: variante comentada.

**Condición en la forma:**
```sql
/* bloque equivalente con LQT_ESTDO_LQDCION = '01' */
```

**Origen en la forma:** VERIFICAR_SIN_ANTERIOR · `fmt:L13622-L13765`
**Tablas:** `LQDCNES_DTLLE`

### R-G1-080 · Los períodos de mora se calculan en meses de 30 días hasta el fin del período vigente

`calculo` · `descartada` · confianza media · F4 · no vigente

**Descripción:** TRAER_PERIODOS (MANTIS 67825) calcula períodos de mora como días (FU_RESTA_MES30 hasta el fin del período actual de PKG_SINIESTROS.FUN_CONSULTA_PERIODO) / 30. No se invoca desde los triggers de la forma; el parámetro OUT P_PERIODO nunca se asigna y la rama PERIODOS := 1 es inalcanzable (H-11).
**Por qué se clasificó así:** vigente=false: TRAER_PERIODOS no se invoca y su salida nunca se asigna (H-11).

**Condición en la forma:**
```sql
PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); FECHA_FINAL := LAST_DAY(TO_DATE('01'||PERIODO_ACTUAL,'DDMMYYYY')); DIAS := FU_RESTA_MES30(FECHA_FINAL,MORA,MENSAJE); PERIODOS := DIAS/30
```

**Mensaje al usuario:** Error en la consulta del periodo..<sqlerrm>
**Origen en la forma:** TRAER_PERIODOS · `fmt:L12853-L12890`

### R-G1-083 · Al guardar el aviso se inserta con solicitud, fecha de mora, fecha de aviso y póliza

`persistencia` · `descartada` · confianza media · F3, F4

**Descripción:** Commit implícito del bloque SNA: INSERT del aviso con la solicitud (SNA_NMRO_ITEM), la fecha de mora (SNA_FCHA_SNSTRO) heredadas del maestro DVA, la fecha de aviso copiada de DRV_FCHA_AVISO y la póliza, clase y ramo asignados en FU_VALIDA_SOLICITUD. El resto de columnas y defaults del aviso (PRE-INSERT SNA) las extrae la llamada de F5.
**Por qué se clasificó así:** DA-15: duplicada de R-G2-090, que es el INSERT completo de AVSOS_SNSTROS. Este era un INSERT parcial (6 columnas) y faltaban 13 columnas NOT NULL.

**Condición en la forma:**
```sql
INSERT INTO AVSOS_SNSTROS (SNA_NMRO_ITEM, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_RAM_CDGO)
```

**Origen en la forma:** Commit implicito del bloque SNA · `doc:L1285-L2097`
**Tablas:** `AVSOS_SNSTROS`

### R-G1-084 · Al cambiar la fecha de aviso o la póliza se actualiza el aviso del siniestro

`persistencia` · `descartada` · confianza baja · F4

**Descripción:** Commit implícito del bloque SNA: UPDATE del aviso cuando cambia la fecha de aviso (SNA_FCHA_AVSO, Copy Value from Item DRV_FCHA_AVISO) o la póliza.
**Por qué se clasificó así:** DA-04: duplicada de R-G2-091. Además incluía SNA_NMRO_PLZA, SNA_CLSE_PLZA y SNA_RAM_CDGO, que en el .fmt tienen Update Allowed = No y no se pueden actualizar.

**Condición en la forma:**
```sql
UPDATE AVSOS_SNSTROS SET SNA_FCHA_AVSO, SNA_NMRO_PLZA, SNA_CLSE_PLZA, SNA_RAM_CDGO WHERE <clave del aviso>
```

**Origen en la forma:** Commit implicito del bloque SNA · `doc:L1550-L2097`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-002 · No se inserta una deuda fuera de consulta si el siniestro está doblemente reportado

`estado` · `descartada` · confianza alta · F5

**Descripción:** Misma validación de doble reporte al insertar la deuda DVA (RN-031 aplica a PRE-INSERT de DVA, SNA, AMS y VSN; aquí la rama DVA).
**Por qué se clasificó así:** duplicada de R-G2-001 (misma validación RN-031 en PRE-INSERT de DVA).

**Condición en la forma:**
```sql
NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'
```

**Mensaje al usuario:** El siniestro esta siendo doblemente reportado
**Origen en la forma:** PRE-INSERT (DVA) · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-005 · El consecutivo solo se actualiza si el aviso no tiene número de siniestro

`calculo` · `descartada` · confianza alta · F5

**Descripción:** ACT_CONSEC solo se invoca en PRE-INSERT cuando SNA_NMRO_SNSTRO es nulo. Cualquier excepción se muestra con el SQLERRM tal cual (doble manejo con el de ACT_CONSEC).
**Por qué se clasificó así:** duplicada de R-G2-004 (condición de invocación y doble manejo de errores del mismo consecutivo).

**Condición en la forma:**
```sql
:SNA_NMRO_SNSTRO IS NULL -> ACT_CONSEC; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(SQLERRM,'E',TRUE)
```

**Mensaje al usuario:** SQLERRM
**Origen en la forma:** PRE-INSERT (SNA) · `fmt:L3912-L3991`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-023 · La verificación previa al borrado de un aviso de siniestro no comprueba nada

`estado` · `descartada` · confianza alta · F5

**Descripción:** PRE-DELETE de SNA llama CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH = FALSE; como la rutina solo valida cuando el parámetro es TRUE, en PRE-DELETE no ejecuta ninguna comprobación.
**Por qué se clasificó así:** Sin efecto: CGRI$CHK_AVSOS_SNSTROS con P_CHECK_BOTH=FALSE no comprueba nada; cubierta por R-G2-022.

**Condición en la forma:**
```sql
CGRI$CHK_AVSOS_SNSTROS(FALSE,:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO)
```

**Origen en la forma:** PRE-DELETE (SNA) · `fmt:L3892-L3908`
**Tablas:** `AJSTES_SNSTROS`

### R-G2-025 · La verificación previa al borrado de una deuda vigente no comprueba nada

`estado` · `descartada` · confianza alta · F5

**Descripción:** PRE-DELETE de DVA llama la verificación con P_CHECK_BOTH = FALSE; sin efecto porque la rutina solo valida con TRUE.
**Por qué se clasificó así:** Sin efecto: verificación con P_CHECK_BOTH=FALSE; cubierta por R-G2-024.

**Condición en la forma:**
```sql
CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(FALSE,:DVA.DVA_NMRO_SLCTUD,:DVA.DVA_FCHA_MRA)
```

**Origen en la forma:** PRE-DELETE (DVA) · `fmt:L2154-L2170`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-028 · Un error por varias filas al consultar abonos también bloquea la anulación, pero no se alcanza

`estado` · `descartada` · confianza alta · F5

**Descripción:** Mismo control de abonos (RN-043) con la rama TOO_MANY_ROWS, que también bloquea la anulación. Un SUM sin GROUP BY nunca produce TOO_MANY_ROWS ni NO_DATA_FOUND, así que estas ramas no se alcanzan; con VALOR nulo la condición VALOR > 0 no bloquea.
**Por qué se clasificó así:** duplicada de R-G2-027 (RN-230): rama TOO_MANY_ROWS inalcanzable con SUM sin GROUP BY.

**Condición en la forma:**
```sql
EXCEPTION WHEN TOO_MANY_ROWS
```

**Mensaje al usuario:** El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `ESTADO_CTA_RCBOS`, `VLRES_PRDCTO`

### R-G2-031 · Registro duplicado del control de pagos a la inmobiliaria previo a la anulación

`estado` · `descartada` · confianza alta · F5

**Descripción:** Entrada duplicada del catálogo para el mismo control de pagos a la inmobiliaria (equivale a RN-044).
**Por qué se clasificó así:** duplicada de R-G2-030 (RN-231 es entrada duplicada del catálogo).

**Condición en la forma:**
```sql
V_ABRESTDCUENTASTT ... EST_CRTRIO_CNSLTA = 'S' AND EST_ESTADO LIKE 'PAGADO%' y NVL(PAGOS_AGENCIA,0) > 0
```

**Mensaje al usuario:** Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `V_ABRESTDCUENTASTT`

### R-G2-035 · Registro duplicado del control de siniestro en estado 02 previo a la anulación

`estado` · `descartada` · confianza alta · F5

**Descripción:** Entrada duplicada del catálogo para el mismo control de estado '02' (equivale a RN-045).
**Por qué se clasificó así:** duplicada de R-G2-034 (RN-233 es entrada duplicada del catálogo).

**Condición en la forma:**
```sql
IF ESTADO_SINIESTRO = '02'
```

**Mensaje al usuario:** Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.
**Origen en la forma:** ANULAR_SINIESTRO · `fmt:L12895-L13028`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-044 · Al duplicar un aviso, los totales se ajustan restando el valor previo guardado

`calculo` · `descartada` · confianza alta · F5

**Descripción:** Al duplicar un SNA el sumario SUM_SNA_* se ajusta restando el valor previo guardado (SVE_*).
**Por qué se clasificó así:** ui: ajuste de sumario de pantalla al duplicar registro (KEY-DUPREC).

**Condición en la forma:**
```sql
:DVA.SUM_SNA_VLOR_AVSDO := nvl(SUM,0) - nvl(SVE_SNA_VLOR_AVSDO,0); idem SNA_VLOR_CNSTTDO
```

**Origen en la forma:** KEY-DUPREC (SNA) · `fmt:L3995-L4034`

### R-G2-045 · Al limpiar un aviso, los totales se corrigen según si la fila era nueva o ya existía

`calculo` · `descartada` · confianza alta · F5

**Descripción:** Al limpiar un SNA: si la fila era nueva se resta el valor previo; si existía en BD (ROWID) se vuelve a sumar el valor de BD al sumario. Si la fila ya no existe, avisa.
**Por qué se clasificó así:** ui: ajuste de sumario de pantalla al limpiar registro (KEY-CLRREC).

**Condición en la forma:**
```sql
:DVA.SVE_ROWID_SNA IS NULL -> SUM := nvl(SUM,0) - nvl(SVE,0); ELSE SELECT nvl(SUM,0)+nvl(SNA_VLOR_*,0) FROM AVSOS_SNSTROS WHERE ROWID = :DVA.SVE_ROWID_SNA; C%NOTFOUND
```

**Mensaje al usuario:** Cleared row no longer exists; requery to display current rows
**Origen en la forma:** KEY-CLRREC (SNA) · `fmt:L4038-L4108`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-046 · Al borrar un aviso, los totales se reducen por el valor previo guardado

`calculo` · `descartada` · confianza alta · F5

**Descripción:** Al borrar un SNA se guarda el valor previo en SVE_* y luego el sumario se reduce por ese valor.
**Por qué se clasificó así:** ui: ajuste de sumario de pantalla al borrar registro (KEY-DELREC); los sumarios los calcula R-G1-022.

**Condición en la forma:**
```sql
:DVA.SUM_SNA_VLOR_AVSDO := nvl(SUM,0) - nvl(SVE_SNA_VLOR_AVSDO,0); idem SNA_VLOR_CNSTTDO
```

**Origen en la forma:** KEY-DELREC (SNA) · `fmt:L4112-L4168`

### R-G2-047 · Al limpiar los avisos se aborta si hay cambios y se recalculan los totales de la solicitud

`calculo` · `descartada` · confianza alta · F5

**Descripción:** Al limpiar el bloque SNA se aborta si el bloque queda CHANGED y se recalculan los sumarios con SUM sobre AVSOS_SNSTROS por fecha de mora y solicitud.
**Por qué se clasificó así:** ui: limpiar bloque y recalcular sumarios de pantalla (KEY-CLRBLK).

**Condición en la forma:**
```sql
clear_block; IF :SYSTEM.BLOCK_STATUS = 'CHANGED' THEN RAISE FORM_TRIGGER_FAILURE; SELECT sum(SNA_VLOR_AVSDO), sum(SNA_VLOR_CNSTTDO) FROM AVSOS_SNSTROS WHERE SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA AND SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
```

**Origen en la forma:** KEY-CLRBLK (SNA) · `fmt:L4172-L4201`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-048 · Al consultar avisos se calculan los totales y se advierte si pueden no ser exactos

`calculo` · `descartada` · confianza media · F5

**Descripción:** Al consultar SNA se calculan los sumarios con SUM sobre los avisos de la solicitud y fecha de mora; avisa que no son exactos si la consulta es restrictiva.
**Por qué se clasificó así:** ui: advertencia de sumarios en consulta restringida; duplicada de R-G1-022.

**Condición en la forma:**
```sql
IF SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_CAUSA_SNSTRO, DSP_CAS_DSCRPCION, SNA_FCHA_AVSO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO o SNA_VLOR_SLVMNTO_RCBRO no son nulos -> message
```

**Mensaje al usuario:** Warning: Summary data not accurate on restricted queries
**Origen en la forma:** PRE-QUERY (SNA) · `fmt:L4205-L4288`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-049 · Un aviso nuevo hereda clase, número de póliza y ramo de la deuda ya cargada

`estado` · `descartada` · confianza alta · F5

**Descripción:** Si DVA_CLSE_PLZA ya está cargada, un registro SNA nuevo hereda clase, número de póliza y ramo y pone GLOBAL.DIRECCION en 'N'.
**Por qué se clasificó así:** duplicada de R-G2-013 (herencia de póliza, clase y ramo al aviso); GLOBAL.DIRECCION es estado de pantalla.

**Condición en la forma:**
```sql
:DVA_CLSE_PLZA IS NOT NULL -> :GLOBAL.DIRECCION := 'N'; :SNA_CLSE_PLZA := :DVA_CLSE_PLZA; :SNA_NMRO_PLZA := :DVA_NMRO_PLZA; :SNA_RAM_CDGO := :DVA_RAM_CDGO
```

**Origen en la forma:** WHEN-CREATE-RECORD (SNA) · `fmt:L3774-L3781`

### R-G2-051 · Un aviso con una combinación inexistente de causa y ramo se rechaza

`estado` · `descartada` · confianza alta · F5

**Descripción:** ORA-02291 con SNA_CAS_FK: la combinación causa y ramo no existe.
**Por qué se clasificó así:** duplicada de R-G2-081 (causa y ramo deben existir); aquí solo es el mapeo de ORA-02291 SNA_CAS_FK.

**Condición en la forma:**
```sql
server_err = 2291 AND constraint_name = 'SNA_CAS_FK'
```

**Mensaje al usuario:** La Combinacion Causa y Ramo no Existe
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `AVSOS_SNSTROS`, `CAUSAS_SNSTRO`

### R-G2-059 · Para buscar avisos de siniestro debe existir primero un registro de deuda

`precondicion` · `descartada` · confianza alta · F5

**Descripción:** Error de Forms 41105: para buscar avisos debe existir un registro de deuda.
**Por qué se clasificó así:** Error de Forms 41105 de navegación (buscar avisos sin registro de deuda); en la API deuda y aviso se registran juntos.

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code = 41105
```

**Mensaje al usuario:** Error: Debe Tener un Registro de Deuda para Buscar en Avisos Siniestros
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-060 · Para insertar avisos de siniestro debe existir primero un registro de deuda

`precondicion` · `descartada` · confianza alta · F5

**Descripción:** Error de Forms 41106: para insertar avisos debe existir un registro de deuda (el mensaje no lleva espacio tras los dos puntos).
**Por qué se clasificó así:** Error de Forms 41106 de navegación (insertar aviso sin registro de deuda); en la API se registran juntos.

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code = 41106
```

**Mensaje al usuario:** Error:Debe Tener un Registro de Deuda para Insertar en Avisos Siniestros
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-061 · Una deuda duplicada muestra el mensaje de error y cancela la operación

`estado` · `descartada` · confianza alta · F5

**Descripción:** ORA-00001 con DVA_PK: muestra el mensaje con tipo E y FALSE; la función retorna TRUE y el ON-ERROR cancela con FORM_TRIGGER_FAILURE.
**Por qué se clasificó así:** duplicada de R-G1-067 (RN-025: ya existe deuda con la misma solicitud y mora); aquí es el mapeo de DVA_PK.

**Condición en la forma:**
```sql
P_SERVER_ERR = 1 AND constraint_name = 'DVA_PK'
```

**Mensaje al usuario:** Existe un Registro con la misma Solicitud y Fecha de Mora
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-067 · Los demás errores del servidor se dejan al manejo propio de cada bloque

`estado` · `descartada` · confianza alta · F5

**Descripción:** Para cualquier otro código de error del servidor la función retorna FALSE y el ON-ERROR del bloque sigue con las llaves propias del bloque.
**Por qué se clasificó así:** Control de flujo interno del manejador de errores de la forma (RETURN FALSE); sin efecto de negocio.

**Condición en la forma:**
```sql
NOT (P_SERVER_ERR IN (1, 2290) OR (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999)) -> RETURN FALSE
```

**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`

### R-G2-068 · Antes de clasificar un error se descartan los errores recursivos de la pila

`estado` · `descartada` · confianza alta · F5

**Descripción:** Antes de clasificar el error se descartan los errores recursivos ORA-00604 de la pila. Solo aplica cuando err_type = 'FRM' y err_code es 40506, 40508, 40509 o 40510.
**Por qué se clasificó así:** Manejo de pila de errores de Forms (ORA-00604); sin efecto de negocio.

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code IN (40506, 40508, 40509, 40510); WHILE (server_err = 604) LOOP CGTE$POP_ERROR_STACK(server_err, server_msg)
```

**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`

### R-G2-069 · Una referencia inexistente distinta de causa o ramo muestra el error del servidor y cancela

`estado` · `descartada` · confianza alta · F5

**Descripción:** ORA-02291 cuya constraint no es SNA_RMO_FK ni SNA_CAS_FK: se muestra el texto del servidor y se cancela con FORM_TRIGGER_FAILURE. Después del bloque ORA-02291 el flujo continúa a la evaluación de ORA-02292.
**Por qué se clasificó así:** Manejo genérico de ORA-02291 de Forms; cubierto por R-G2-065.

**Condición en la forma:**
```sql
server_err = 2291 AND constraint_name NOT IN ('SNA_RMO_FK','SNA_CAS_FK')
```

**Mensaje al usuario:** message(server_msg) (texto del servidor)
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`

### R-G2-070 · Un borrado con registros dependientes no previstos muestra el error del servidor y cancela

`estado` · `descartada` · confianza alta · F5

**Descripción:** ORA-02292 con err_code 40510 y una constraint distinta de las siete conocidas, o con err_code 40509: se muestra el texto del servidor y se cancela.
**Por qué se clasificó así:** Manejo genérico de ORA-02292 de Forms; cubierto por R-G2-065.

**Condición en la forma:**
```sql
server_err = 2292 AND ((err_code = 40510 AND constraint_name NOT IN ('SAL_SNA_FK','PES_SNA_FK','OBS_SNA_FK','LQS_SNA_FK','CND_SNA_FK','AMS_SNA_FK','AJS_SNA_FK')) OR err_code = 40509)
```

**Mensaje al usuario:** message(server_msg) (texto del servidor)
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`

### R-G2-071 · Un error de Forms no clasificado se muestra con tipo, código y texto, y cancela

`estado` · `descartada` · confianza media · F5

**Descripción:** Error de Forms no clasificado: se muestra tipo, código y texto de Forms y se cancela. MENSAJE_INFORMATIVOS, que sigue al bloque, es inalcanzable porque todas las ramas terminan en RAISE (inferido).
**Por qué se clasificó así:** Error de Forms no clasificado; pantalla pura.

**Condición en la forma:**
```sql
message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT); RAISE FORM_TRIGGER_FAILURE
```

**Mensaje al usuario:** <err_type>-<err_code>: <ERROR_TEXT>
**Origen en la forma:** ON-ERROR (SNA) · `fmt:L3793-L3888`

### R-G2-072 · El error de Forms 40100 muestra una alerta de precaución y cancela

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES (primera línea del ON-ERROR) con error de Forms 40100 (solo si NOT FORM_SUCCESS): alerta MSG_PRECAUCION y cancela.
**Por qué se clasificó así:** Código de error de Forms 40100 (primer registro); pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 40100
```

**Mensaje al usuario:** Se encuentra en el primer registro
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-073 · Tratamiento del mensaje de error de Forms 40102

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 40102.
**Por qué se clasificó así:** Código de error de Forms 40102; pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 40102
```

**Mensaje al usuario:** El registro debe ser entrado o eliminado primero
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-074 · Tratamiento del mensaje de error de Forms 40103

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 40103.
**Por qué se clasificó así:** Código de error de Forms 40103; pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 40103
```

**Mensaje al usuario:** Esta funcion no puede ser ejecutada aqui
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-075 · Tratamiento del mensaje de error de Forms 40202

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 40202.
**Por qué se clasificó así:** Código de error de Forms 40202 (campo obligatorio digitado); pantalla pura, la API valida con parámetros obligatorios.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 40202
```

**Mensaje al usuario:** El campo debe ser digitado
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-076 · Tratamiento del mensaje de error de Forms 41000

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 41000.
**Por qué se clasificó así:** Código de error de Forms 41000; pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 41000
```

**Mensaje al usuario:** Esta funcion no esta actualmente disponible
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-077 · Tratamiento del mensaje de error de Forms 41004

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 41004.
**Por qué se clasificó así:** Código de error de Forms 41004; pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 41004
```

**Mensaje al usuario:** Esta funcion no esta permitida en este modo
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-078 · Tratamiento del mensaje de error de Forms 41045

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 41045.
**Por qué se clasificó así:** Código de error de Forms 41045; pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 41045
```

**Mensaje al usuario:** No puede encontrar item : identificador invalido
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-079 · Tratamiento del mensaje de error de Forms 41830

`estado` · `descartada` · confianza alta · F5

**Descripción:** MENSAJE_ERRORES con ERROR_CODE 41830.
**Por qué se clasificó así:** Código de error de Forms 41830 (LOV sin datos); pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE = 41830
```

**Mensaje al usuario:** La lista de valores no obtuvo datos
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L9238-L9291`

### R-G2-082 · No se puede borrar una deuda si hay avisos para esa solicitud y fecha de mora

`estado` · `descartada` · confianza alta · F5

**Descripción:** No se puede borrar la deuda DVA si existen avisos para esa solicitud y fecha de mora. Solo valida con P_CHECK_BOTH = TRUE (desde KEY-DELREC).
**Por qué se clasificó así:** duplicada de R-G2-024 y R-G2-020 (no borrar deuda con avisos).

**Condición en la forma:**
```sql
SELECT '1' FROM AVSOS_SNSTROS SNA WHERE SNA.SNA_NMRO_ITEM = P_DVA_NMRO_SLCTUD AND SNA.SNA_FCHA_SNSTRO = P_DVA_FCHA_MRA; C%FOUND
```

**Mensaje al usuario:** No puede Borrar Deudas Vigentes mientras existan Avisos Siniestros
**Origen en la forma:** CGRI$CHK_DDAS_VGNTES_ARRNDMNTO · `fmt:L9401-L9435`
**Tablas:** `AVSOS_SNSTROS`

### R-G2-083 · No se puede borrar un aviso si existen ajustes para su ramo y siniestro

`estado` · `descartada` · confianza alta · F5

**Descripción:** No se puede borrar un aviso si existen ajustes para ese ramo y siniestro. Solo valida con P_CHECK_BOTH = TRUE.
**Por qué se clasificó así:** duplicada de R-G2-058 (aviso con ajustes AJSTES_SNSTROS no se borra); RN-265 es la rutina CGRI de la misma comprobación.

**Condición en la forma:**
```sql
SELECT '1' FROM AJSTES_SNSTROS AJS WHERE AJS.AJS_RAM_CDGO = P_SNA_RAM_CDGO AND AJS.AJS_NMRO_SNSTRO = P_SNA_NMRO_SNSTRO; C%FOUND
```

**Mensaje al usuario:** No puede Borrar Avisos Siniestros
**Origen en la forma:** CGRI$CHK_AVSOS_SNSTROS · `fmt:L9440-L9474`
**Tablas:** `AJSTES_SNSTROS`

### R-G2-086 · Exigir conceptos de valor antes de guardar la deuda está desactivado

`estado` · `descartada` · confianza alta · F5 · no vigente

**Descripción:** Bloque comentado del PRE-INSERT de DVA que exigía conceptos en VSN antes de guardar. No está activo.
**Por qué se clasificó así:** vigente=false: bloque comentado del PRE-INSERT de DVA.

**Condición en la forma:**
```sql
--GO_BLOCK('VSN'); IF :VSN_CNCPTO_VLOR IS NULL THEN ... (comentado)
```

**Mensaje al usuario:** No se ha ingresado los conceptos para el siniestro.
**Origen en la forma:** PRE-INSERT (DVA) · `fmt:L2097-L2118`
**Tablas:** `VLRES_SNSTROS`

### R-G2-088 · El registro del límite al insertar un aviso se movió a un trigger de la base

`integracion` · `descartada` · confianza alta · F5 · no vigente

**Descripción:** INSERTAR_LIMITE en SNA POST-INSERT está comentado (GGM 17/03/2011): el insert del límite pasó a un trigger de BD sobre VLRES_SNSTROS.
**Por qué se clasificó así:** vigente=false: INSERTAR_LIMITE comentado (pasó a un trigger de BD).

**Condición en la forma:**
```sql
/* INSERTAR_LIMITE(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO) */
```

**Mensaje al usuario:** ERROR INSERTANDO LIMITE ||SQLERRM
**Origen en la forma:** POST-INSERT (SNA) · `fmt:L3749-L3770`
**Tablas:** `VLRES_SNSTROS`

### R-G2-089 · Al confirmar se guarda primero el aviso y sus arrendatarios, y luego se validan las deudas

`integracion` · `descartada` · confianza media · F5, F6

**Descripción:** KEY-COMMIT ejecuta POST antes de las validaciones de deuda; POST dispara los POST-INSERT, entre ellos SNA POST-INSERT que llama GUARDAR_ARRENDATARIOS (H-22).
**Por qué se clasificó así:** Orden de ejecución de pantalla (POST antes de validaciones, H-22); en la API las validaciones van antes de cualquier persistencia.

**Condición en la forma:**
```sql
POST (en KEY-COMMIT) -> SNA.POST-INSERT -> GUARDAR_ARRENDATARIOS
```

**Origen en la forma:** KEY-COMMIT · `fmt:L188-L666`
**Tablas:** `DDAS_ARRNDTRIOS`

### R-G2-092 · Al grabar una deuda nueva se insertan sus valores por defecto de preinserción

`persistencia` · `descartada` · confianza media · F5

**Descripción:** Commit implícito del bloque DVA: INSERT de una deuda nueva con los valores por defecto de PRE-INSERT.
**Por qué se clasificó así:** duplicada de R-G1-081 (INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS).

**Condición en la forma:**
```sql
INSERT INTO DDAS_VGNTES_ARRNDMNTOS (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DVA_USRIO, DVA_FCHA_MDFCCION, DVA_FCHA_ULTMO_PGO, DVA_FCHA_CRTA1, DVA_FCHA_CRTA2, DVA_VLOR_DSFSE)
```

**Origen en la forma:** Commit implicito del bloque DVA · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-097 · El bloque de arrendatarios también es de solo consulta y no se navega a él

`seguridad` · `descartada` · confianza media · F6

**Descripción:** El bloque ARR (ARRNDTRIOS) también es de solo consulta según la documentación. La documentación aclara que ningún trigger abre WINDOW3 ni navega a ARR (posible resto de una versión anterior).
**Por qué se clasificó así:** El bloque ARR no se usa: ningún trigger abre WINDOW3 ni navega a él (posible resto de versión anterior).

**Condición en la forma:**
```sql
Propiedades de bloque ARR: DML = No
```

**Origen en la forma:** Propiedades de bloque ARR · `doc:L2632-L3074`
**Tablas:** `ARRNDTRIOS`

### R-G2-098 · El nombre del arrendatario retirado se consulta en terceros, no se guarda

`integracion` · `descartada` · confianza alta · F6

**Descripción:** El nombre del arrendatario retirado no se guarda: se obtiene con PK_TERCEROS.F_NOMBRES(número, tipo de identificación) en el POST-QUERY.
**Por qué se clasificó así:** duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; retirados).

**Condición en la forma:**
```sql
:ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION)
```

**Origen en la forma:** POST-QUERY (ARR_RET) · `fmt:L1896-L1901`
**Tablas:** `RSGOS_RCBOS_NITS`

### R-G2-099 · El nombre del arrendatario vigente se consulta en terceros al mostrarlo

`integracion` · `descartada` · confianza alta · F6

**Descripción:** El nombre del arrendatario vigente se obtiene con PK_TERCEROS.F_NOMBRES(número, tipo de identificación) en el POST-QUERY.
**Por qué se clasificó así:** duplicada de R-G1-021 (nombre del arrendatario con PK_TERCEROS.F_NOMBRES; vigentes).

**Condición en la forma:**
```sql
:ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NMRO_IDNTFCCION,:RVN_PRS_TPO_IDNTFCCION)
```

**Origen en la forma:** POST-QUERY (ARR_VIG) · `fmt:L1967-L1972`
**Tablas:** `RSGOS_VGNTES_NITS`

### R-G2-100 · Al salir de la dirección sin inmueble se informa y se regresa a la solicitud

`precondicion` · `descartada` · confianza alta · F6

**Descripción:** Desde DRC, el botón SALIR exige la dirección del inmueble. Con dirección oculta la vista y la ventana y va al bloque SNA. El mensaje es E con FALSE, de modo que no levanta FORM_TRIGGER_FAILURE.
**Por qué se clasificó así:** duplicada de R-G2-105 (dirección del inmueble obligatoria); aquí es el botón SALIR de DRC (navegación).

**Condición en la forma:**
```sql
:DRC.DIRECCION IS NULL
```

**Mensaje al usuario:** Digite la direccion del inmueble.
**Origen en la forma:** WHEN-BUTTON-PRESSED (DRC.SALIR) · `fmt:L8503-L8509`

### R-G2-119 · Arrendatarios, direcciones y envíos a áreas se insertan solo al guardar arrendatarios

`persistencia` · `descartada` · confianza media · F6

**Descripción:** Commit implícito: DDAS_ARRNDTRIOS, DIRECCIONES y SLCTDES_ENVIAR_AREAS no son tablas base de la forma. Sus INSERT los hace GUARDAR_ARRENDATARIOS (ver reglas de arrendatarios); no hay UPDATE ni DELETE en este flujo.
**Por qué se clasificó así:** duplicada de R-G2-116, R-G2-108 y R-G2-112 (resumen de sus INSERT).

**Condición en la forma:**
```sql
INSERT INTO DDAS_ARRNDTRIOS / DIRECCIONES / SLCTDES_ENVIAR_AREAS (solo desde GUARDAR_ARRENDATARIOS)
```

**Origen en la forma:** GUARDAR_ARRENDATARIOS · `fmt:L13097-L13527`
**Tablas:** `DDAS_ARRNDTRIOS`, `DIRECCIONES`, `SLCTDES_ENVIAR_AREAS`

### R-G2-123 · Una deuda nueva se crea sin fecha de desocupación

`estado` · `descartada` · confianza alta · F8

**Descripción:** Al insertar una deuda nueva la fecha de desocupación se inicializa en NULL.
**Por qué se clasificó así:** duplicada de R-G2-084 (fecha de desocupación NULL al insertar la deuda).

**Condición en la forma:**
```sql
:DVA_FCHA_DSCPCION := null
```

**Origen en la forma:** PRE-INSERT (DVA) · `fmt:L2097-L2118`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-124 · Al volver de la desocupación se recarga la deuda y se descarta la fecha asignada

`calculo` · `descartada` · confianza alta · F8

**Descripción:** Al volver de IDSCPCION, si GLOBAL.FCHA_DSCPCION trae fecha se convierte con TO_DATE(...,'DD/MM/YYYY'), se asigna a DVA_FCHA_DSCPCION con MESSAGE_LEVEL 20 (luego se fuerza 0) y se re-ejecuta la consulta de DVA, que descarta la asignación de pantalla.
**Por qué se clasificó así:** Retorno de la forma llamada IDSCPCION por GLOBAL.FCHA_DSCPCION; la reconsulta descarta la asignación de pantalla.

**Condición en la forma:**
```sql
IF :GLOBAL.FCHA_DSCPCION IS NOT NULL THEN AUX_FECHA := TO_DATE(:GLOBAL.FCHA_DSCPCION,'DD/MM/YYYY'); :SYSTEM.MESSAGE_LEVEL := 20; :DVA_FCHA_DSCPCION := AUX_FECHA; :SYSTEM.MESSAGE_LEVEL := 0; GO_BLOCK('DVA'); EXECUTE_QUERY
```

**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) · `fmt:L1351-L1403`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G2-125 · Antes de abrir la desocupación se guardan los cambios y se envía la solicitud

`integracion` · `descartada` · confianza alta · F8

**Descripción:** Antes de llamar IDSCPCION, si el formulario está CHANGED se hace PR_COMMIT(0). Luego GLOBAL.SOLICITUD := :DVA_NMRO_SLCTUD y CALL_FORM('IDSCPCION', hide, no_replace, no_query_only) con 8 parámetros: módulo, usuario, nombre de módulo, compañía, sucursal, nombre de compañía, nombre de sucursal y permisos (el valor de PERMISO).
**Por qué se clasificó así:** Navegación: PR_COMMIT y CALL_FORM('IDSCPCION').

**Condición en la forma:**
```sql
:SYSTEM.FORM_STATUS = 'CHANGED' -> PR_COMMIT(0); :GLOBAL.SOLICITUD := :DVA_NMRO_SLCTUD; CALL_FORM('IDSCPCION',hide,no_replace,no_query_only,LISTA_PARAM)
```

**Origen en la forma:** WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA) · `fmt:L1351-L1403`

### R-G2-126 · La fecha de desocupación de la deuda se actualiza al guardar la forma

`persistencia` · `descartada` · confianza baja · F8

**Descripción:** Commit implícito del bloque DVA: UPDATE de DVA_FCHA_DSCPCION (columna con UPD NUL en TABLE USAGES). La persistencia real de la fecha la hace la forma IDSCPCION (no visible) o el UPDATE automático de la forma al guardar.
**Por qué se clasificó así:** DA-03: la fecha de desocupación la escribe PKG_NVDDES_INDMNZCNES.PRC_DESOCUPA (UPDATE de DVA_FCHA_DSCPCION y del estado del aviso a '05'), que invoca la forma IDSCPCION. IRGSTROSNSTROS solo abre esa forma y vuelve a consultar. Este paquete no la escribe; al crear la deuda queda NULL (R-G2-084).

**Condición en la forma:**
```sql
UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_DSCPCION WHERE DVA_NMRO_SLCTUD AND DVA_FCHA_MRA
```

**Origen en la forma:** Commit implicito del bloque DVA · `doc:L3365-L3469`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G3-005 · Un amparo adicional 02 a 05 exige que el inmueble esté desocupado

`precondicion` · `descartada` · confianza alta · F9

**Descripción:** Los amparos adicionales '02'-'05' requieren que el inmueble este desocupado (DVA_FCHA_DSCPCION no nula); si no, error con raise. Se evalua despues de marcar GLOBAL.ADICIONALES.
**Por qué se clasificó así:** duplicada de R-G2-122 (misma condición de desocupación para amparos '02'..'05').

**Condición en la forma:**
```sql
IF :AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** El Inmueble debe estar Desocupado para Recibir este Amparo
**Origen en la forma:** WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO) · `fmt:L5821-L5845`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G3-006 · El tipo de tarifa del amparo se toma de la tarifa por ramo, sucursal y compañía

`calculo` · `descartada` · confianza alta · F9

**Descripción:** PR_TIPO_DE_PRIMA obtiene el tipo de tarifa (TAP_TPO_TSA) del amparo desde TRFA_AMPROS_PRDCTO filtrando por amparo, ramo del amparo, sucursal y compania de los parametros. Se invoca al final de WHEN-VALIDATE-ITEM de AMS_CDGO_AMPRO y en POST-QUERY de AMS. 'M' significa mensual (periodos x 30 dias) en PR_VALIDA_CONCEPTO. El cursor C_trfa_ampros_prdcto nunca se cierra (CLOSE ausente) y usa P_CODIGO_SUCURSAL del parametro (por defecto 2501).
**Por qué se clasificó así:** duplicada de R-G1-017 (PR_TIPO_DE_PRIMA).

**Condición en la forma:**
```sql
SELECT TAP_TPO_TSA INTO :AMS.TAP_TPO_TSA FROM TRFA_AMPROS_PRDCTO WHERE TAP_CDGO_AMPRO = :AMS_CDGO_AMPRO AND TAP_RAM_CDGO = :AMS_RAM_CDGO AND TAP_SUC_CDGO = :parameter.p_codigo_sucursal AND TAP_CIA_CDGO = :parameter.p_codigo_compañia
```

**Origen en la forma:** PR_TIPO_DE_PRIMA · `fmt:L10569-L10589`
**Tablas:** `TRFA_AMPROS_PRDCTO`

### R-G3-007 · Sin tarifa para el amparo se informa y se asume el tipo de tarifa U

`calculo` · `descartada` · confianza alta · F9

**Descripción:** Si no hay tarifa para el amparo, PR_TIPO_DE_PRIMA informa (no levanta error) y asigna el tipo de tarifa 'U' por defecto.
**Por qué se clasificó así:** duplicada de R-G1-017 (tarifa 'U' por defecto).

**Condición en la forma:**
```sql
IF C_trfa_ampros_prdcto%NOTFOUND THEN MOSTRAR_MENSAJE('La Tarifa No Existe','I',FALSE); :AMS.TAP_TPO_TSA := 'U'
```

**Mensaje al usuario:** La Tarifa No Existe
**Origen en la forma:** PR_TIPO_DE_PRIMA · `fmt:L10569-L10589`
**Tablas:** `TRFA_AMPROS_PRDCTO`

### R-G3-012 · No se crea un amparo si el siniestro está reportado en doble

`estado` · `descartada` · confianza alta · F9

**Descripción:** No se puede insertar un amparo si el siniestro esta reportado en doble (SNSTRO_DOBLE = 'S'). Solo se evalua si el formulario no esta en modo consulta (System.Form_Status distinto de 'QUERY'). Error con raise TRUE.
**Por qué se clasificó así:** duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar).

**Condición en la forma:**
```sql
IF NOT :System.Form_Status = 'QUERY' THEN IF :SNSTRO_DOBLE = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** El siniestro esta siendo doblemente reportado
**Origen en la forma:** PRE-INSERT (AMS) · `fmt:L5643-L5666`
**Tablas:** `AMPROS_SNSTROS`

### R-G3-013 · No se borra un amparo mientras tenga conceptos de valor en el detalle

`precondicion` · `descartada` · confianza alta · F9

**Descripción:** No se puede borrar el registro padre AMS mientras exista un concepto en el bloque detalle VSN.
**Por qué se clasificó así:** duplicada de R-G2-019 (amparo no se borra con conceptos hijos).

**Condición en la forma:**
```sql
IF :VSN.VSN_CNCPTO_VLOR IS NOT NULL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
```

**Mensaje al usuario:** Debe Borrar Primero los Conceptos 
**Origen en la forma:** ON-CHECK-DELETE-MASTER (AMS) · `fmt:L5531-L5535`
**Tablas:** `AMPROS_SNSTROS`, `VLRES_SNSTROS`

### R-G3-016 · Al consultar cada amparo se revalida que su código exista en el producto

`validacion_campo` · `descartada` · confianza alta · F9

**Descripción:** En cada fila de amparo consultada se re-valida que el codigo de amparo exista en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); NO_DATA_FOUND levanta error con FORM_TRIGGER_FAILURE. Las excepciones propias de la unidad (amparo '02'/'03', amparo no existente) se manejan dentro de CGFK$CHK_AMS_AMS_APR_FK con CGTE$OTHER_EXCEPTIONS.
**Por qué se clasificó así:** duplicada de R-G3-001 y R-G1-016 (re-validación del amparo existente al consultar).

**Condición en la forma:**
```sql
CGFK$CHK_AMS_AMS_APR_FK(TRUE); EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E',TRUE)
```

**Mensaje al usuario:** EL Codigo de Amparo no Existe
**Origen en la forma:** POST-QUERY (AMS) · `fmt:L5670-L5706`
**Tablas:** `AMPROS_PRDCTO`

### R-G3-017 · Al consultar un amparo se obtiene el significado de su estado de siniestro

`calculo` · `descartada` · confianza alta · F9

**Descripción:** En POST-QUERY de AMS se resuelve el significado del estado del amparo (MEAN_AMS_ESTDO) con el dominio ESTADO_SINIESTRO de CG_REF_CODES; si no se encuentra queda nulo. Referenciado en 3.4 como RN-075 (otra funcionalidad).
**Por qué se clasificó así:** duplicada de R-G1-011 (significado de AMS_ESTDO).

**Condición en la forma:**
```sql
CGDV$CHK_CHAR_REF_CODES(:AMS.AMS_ESTDO, :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :AMS.MEAN_AMS_ESTDO := NULL
```

**Origen en la forma:** POST-QUERY (AMS) · `fmt:L5670-L5706`
**Tablas:** `CG_REF_CODES`

### R-G3-018 · Al consultar un amparo se carga el tipo de tarifa del amparo

`calculo` · `descartada` · confianza alta · F9

**Descripción:** En POST-QUERY de AMS, tras validar el amparo, se invoca PR_TIPO_DE_PRIMA para cargar el tipo de tarifa del amparo consultado.
**Por qué se clasificó así:** duplicada de R-G1-017 (PR_TIPO_DE_PRIMA al consultar).

**Condición en la forma:**
```sql
PR_TIPO_DE_PRIMA
```

**Origen en la forma:** POST-QUERY (AMS) · `fmt:L5670-L5706`
**Tablas:** `TRFA_AMPROS_PRDCTO`

### R-G3-023 · Un amparo con código inexistente en el producto se rechaza con mensaje propio

`integracion` · `descartada` · confianza alta · F9

**Descripción:** FK AMS_APR_FK: si el insert/update viola la clave padre (ORA-02291) por constraint AMS_APR_FK, se muestra mensaje propio con message (no MOSTRAR_MENSAJE) y se levanta FORM_TRIGGER_FAILURE. Para otras constraints se muestra el texto del servidor.
**Por qué se clasificó así:** duplicada de R-G3-003 (el amparo debe existir); aquí es el mapeo de ORA-02291 AMS_APR_FK.

**Condición en la forma:**
```sql
server_err = 2291 AND constraint_name = 'AMS_APR_FK'
```

**Mensaje al usuario:** Error: Esta Descripcion no Existe
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `AMPROS_SNSTROS`, `AMPROS_PRDCTO`

### R-G3-024 · Para buscar amparos debe existir primero un aviso de siniestro

`precondicion` · `descartada` · confianza alta · F9

**Descripción:** Para buscar amparos (codigo de forma 41105) debe existir un registro de aviso de siniestro en SNA.
**Por qué se clasificó así:** Error de Forms 41105 de navegación (buscar amparos sin aviso).

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code = 41105
```

**Mensaje al usuario:** Error:Debe Tener un Registro de Avisos Siniestros para Buscar Amparos
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `AVSOS_SNSTROS`

### R-G3-025 · Para crear amparos debe existir primero un registro en avisos de siniestros

`precondicion` · `descartada` · confianza alta · F9

**Descripción:** Para insertar amparos (codigo de forma 41106) debe existir un registro en avisos de siniestros. El texto del mensaje en el codigo es 'en Avisos Siniestros' (el catalogo lo resume).
**Por qué se clasificó así:** Error de Forms 41106 (insertar amparos sin aviso); en la API los amparos se registran con el aviso.

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code = 41106
```

**Mensaje al usuario:** Error:Debe Tener un Registro en Avisos Siniestros para Insertar Amparos
**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`
**Tablas:** `AVSOS_SNSTROS`

### R-G3-026 · Los errores no reconocidos en amparos se muestran con tipo, código y texto

`ui` · `descartada` · confianza media · F9

**Descripción:** El ON-ERROR de AMS invoca MENSAJE_ERRORES al inicio y MENSAJE_INFORMATIVOS al final (plantilla). Para errores no reconocidos muestra el mensaje por defecto 'tipo-codigo: texto' con message y levanta FORM_TRIGGER_FAILURE. Los errores 40506, 40508, 40509 y 40510 pasan por CGTE$CHECK_CONSTRAINT_VIO y CGTE$POP_ERROR_STACK (librerias del generador; no visibles).
**Por qué se clasificó así:** ui: manejador de errores de Forms del bloque AMS.

**Condición en la forma:**
```sql
message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT); RAISE FORM_TRIGGER_FAILURE
```

**Origen en la forma:** ON-ERROR (AMS) · `fmt:L5554-L5639`

### R-G3-027 · En amparos se bloquea limpiar el bloque y duplicar registros o ítems

`ui` · `descartada` · confianza alta · F9

**Descripción:** Teclas anuladas en el bloque AMS (cuerpo solo null;): KEY-CLRBLK (limpiar bloque), KEY-DUPREC (duplicar registro) y KEY-DUP-ITEM (duplicar item) no permiten la operacion (H-10).
**Por qué se clasificó así:** ui: teclas anuladas en AMS (H-10).

**Condición en la forma:**
```sql
null;
```

**Origen en la forma:** KEY-CLRBLK / KEY-DUPREC / KEY-DUP-ITEM (AMS) · `fmt:L5539-L5550`

### R-G3-028 · La validación duplicada del amparo no tiene invocadores y es código muerto probable

`integracion` · `descartada` · confianza alta · F9 · no vigente

**Descripción:** PR_VALIDA_AMPARO duplica la validacion de AMS_CDGO_AMPRO (RN-081/RN-082 y PR_TIPO_DE_PRIMA) sin asignar GLOBAL.ADICIONALES := 'S'. No tiene invocadores en el fuente (H-04, Observaciones B #4): codigo muerto probable.
**Por qué se clasificó así:** vigente=false: PR_VALIDA_AMPARO sin invocadores (H-04).

**Condición en la forma:**
```sql
PR_VALIDA_AMPARO (sin invocadores)
```

**Origen en la forma:** PR_VALIDA_AMPARO · `doc:L3470-L3830`
**Tablas:** `AMPROS_PRDCTO`, `TRFA_AMPROS_PRDCTO`

### R-G4-003 · La póliza de la solicitud se resuelve y su resultado decide si se valida el registro

`integracion` · `descartada` · confianza alta · F10

**Descripción:** Se resuelve la póliza, clase, ramo y póliza SIMON de la solicitud con IBUSCA_POLIZA (código no visible). Solo V_RESUL se usa después (decide si se invoca UP_VLDAR_RGSTRO_SNSTRO); las demás salidas V_* quedan sin uso. La misma llamada existe en PR_BUSCAR_RSGOS_VGNTES_DIF_MRA.
**Por qué se clasificó así:** duplicada de R-G1-029 (IBUSCA_POLIZA); solo V_RESUL se usa después.

**Condición en la forma:**
```sql
IBUSCA_POLIZA(:DVA_NMRO_SLCTUD, V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION, V_NMBRE, V_RESUL, V_NMRO_PLZA, V_CLSE_PLZA, V_RAM_CDGO, V_POLIZA_SIMON)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L9741-L9749`

### R-G4-011 · La rama que asigna la póliza vigente tras comparar la mora con la vigencia nunca se ejecuta

`estado` · `descartada` · confianza media · F10

**Descripción:** Rama lógicamente inalcanzable: el ELSE externo ya implica que la mora es menor que RVI_FCHA_DSDE_ACTUAL, por lo que el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple y su ELSE (asignar póliza del riesgo vigente y BUSCA_ESTUDIO) nunca se ejecuta.
**Por qué se clasificó así:** Rama inalcanzable: el IF interno 'mora < RVI_FCHA_DSDE_ACTUAL' siempre se cumple dentro del ELSE externo.

**Condición en la forma:**
```sql
IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN ... ELSE :DVA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA; ...; BUSCA_ESTUDIO
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10301-L10304`

### R-G4-017 · Sin riesgo vigente ni recibo en la mora, se verifica si la solicitud fue estudiada alguna vez

`estado` · `descartada` · confianza alta · F10

**Descripción:** Si la solicitud no está en riesgos vigentes ni tiene recibo a la fecha de mora, se invoca BUSCA_ESTUDIO para verificar si fue estudiada alguna vez; si sí, se recibe el siniestro.
**Por qué se clasificó así:** duplicada de R-G4-018 (invocación de BUSCA_ESTUDIO cuando no hay riesgo vigente ni recibo).

**Condición en la forma:**
```sql
ELSE BUSCA_ESTUDIO (rama sin RSGOS_VGNTES y sin C_SRSGOS_RCBOS%FOUND)
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10361-L10364`
**Tablas:** `SLCTDES_ESTDIOS`, `ARRNDTRIOS`

### R-G4-022 · Al terminar la búsqueda se reactivan las validaciones y el foco vuelve a la fecha de mora

`estado` · `descartada` · confianza alta · F10

**Descripción:** Al finalizar PR_BUSCAR_RSGOS_VGNTES se restablecen GLOBAL.GENERA = 'N' (se reactivan las validaciones de VSN) y GLOBAL.PRIMER = 'S', y el foco regresa al ítem DVA_FCHA_MRA.
**Por qué se clasificó así:** Restablecimiento de banderas y foco de pantalla (GENERA, PRIMER, GO_ITEM).

**Condición en la forma:**
```sql
:GLOBAL.GENERA := 'N'; :GLOBAL.PRIMER := 'S'; GO_BLOCK('DVA'); GO_ITEM('DVA_FCHA_MRA')
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES · `fmt:L10378-L10383`

### R-G4-039 · El aviso de mora posterior al riesgo vigente está en una rama que nunca se alcanza

`precondicion` · `descartada` · confianza alta · F10

**Descripción:** Mensaje informativo en el ELSE del IF interno 'mora < RVI_FCHA_DSDE_ACTUAL', que repite la condición ya implícita en el ELSE externo; la rama es lógicamente inalcanzable.
**Por qué se clasificó así:** Rama inalcanzable: repite la condición implícita del ELSE externo (mensaje informativo).

**Condición en la forma:**
```sql
ELSE MOSTRAR_MENSAJE('La Fecha de Mora es Mayor que el Riesgo Vigente','I',FALSE)
```

**Mensaje al usuario:** La Fecha de Mora es Mayor que el Riesgo Vigente
**Origen en la forma:** PR_VALIDA_CONCEPTO · `fmt:L10550-L10552`

### R-G4-058 · Al terminar el cambio de mora se valida el registro del siniestro y se restablecen los controles

`integracion` · `descartada` · confianza media · F10

**Descripción:** Al terminar el cambio de mora, si IBUSCA_POLIZA devolvió resultado (V_RESUL) se invoca UP_VLDAR_RGSTRO_SNSTRO. Luego se restablecen GLOBAL.GENERA = 'N' y GLOBAL.PRIMER = 'S', el foco va a VSN_CNCPTO_VLOR (no a DVA_FCHA_MRA, comentado) y GLOBAL.CAMBIO_FECHA = 'S'.
**Por qué se clasificó así:** duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO al terminar la carga); el resto es restablecimiento de banderas y foco de pantalla.

**Condición en la forma:**
```sql
IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF; :GLOBAL.GENERA := 'N'; :GLOBAL.PRIMER := 'S'; GO_ITEM('VSN_CNCPTO_VLOR'); :GLOBAL.CAMBIO_FECHA := 'S'
```

**Origen en la forma:** PR_BUSCAR_RSGOS_VGNTES_DIF_MRA · `fmt:L12838-L12848`

### R-G4-061 · Con cero períodos y mora anterior al aviso, la asignación de un período nunca se cumple

`calculo` · `descartada` · confianza alta · F10

**Descripción:** Rama inalcanzable de TRAER_PERIODOS: con PERIODOS = 0 y mora menor que SNA_FCHA_AVSO, la condición adicional (MORA - SNA_FCHA_AVSO) >= 5 es siempre falsa (la resta es negativa), por lo que PERIODOS := 1 nunca se asigna.
**Por qué se clasificó así:** Rama inalcanzable de TRAER_PERIODOS (resta negativa >= 5 es siempre falsa).

**Condición en la forma:**
```sql
IF PERIODOS = 0 AND MORA < :SNA_FCHA_AVSO AND (MORA - :SNA_FCHA_AVSO) >= 5 THEN PERIODOS := 1
```

**Origen en la forma:** TRAER_PERIODOS · `fmt:L12881-L12883`

### R-G5-003 · Antes de editar días o valor de desfase se guarda el valor previo para detectar cambios

`ui` · `descartada` · confianza media · F12

**Descripción:** PRE-TEXT-ITEM de DVA_DIAS_DSFSE y de DVA_VLOR_DSFSE guarda el valor previo en ANT_DIAS_DSFSE / ANT_VLOR_DSFSE, que luego se usan para detectar el cambio y ajustar acumulados.
**Por qué se clasificó así:** ui: guarda valores previos en variables de pantalla (ANT_*); el paquete los lee de BD.

**Condición en la forma:**
```sql
:ANT_DIAS_DSFSE := :DVA_DIAS_DSFSE; :ANT_VLOR_DSFSE := :DVA_VLOR_DSFSE
```

**Origen en la forma:** PRE-TEXT-ITEM (DVA.DVA_DIAS_DSFSE) | PRE-TEXT-ITEM (DVA.DVA_VLOR_DSFSE) · `fmt:L2792-L2793, fmt:L2848-L2849`

### R-G5-014 · La recuperación redondea los periodos al actualizar pero no al insertar

`calculo` · `descartada` · confianza alta · F12

**Descripción:** Incoherencia de redondeo en INSERTAR_RECUPERACION: el UPDATE usa ROUND(DIAS/30) y el INSERT usa DIAS/30 sin redondeo (gotcha 2 de F12). Se registra tal cual.
**Por qué se clasificó así:** duplicada de R-G5-013 (hallazgo de redondeo registrado allí).

**Condición en la forma:**
```sql
UPDATE: VSN_PRDOS = ROUND(DIAS/30); INSERT: VSN_PRDOS = (DIAS/30)
```

**Origen en la forma:** INSERTAR_RECUPERACION · `fmt:L13532-L13569`
**Tablas:** `VLRES_SNSTROS`

### R-G5-015 · La recuperación se registra en las deudas del recibo solo desde el cálculo de desfase

`persistencia` · `descartada` · confianza media · F12

**Descripción:** La recuperacion debe quedar tambien en VLRES_DDAS para que el recibo la despliegue (Mantis 67821). El catalogo atribuye esta regla a INSERTAR_RECUPERACION, pero el codigo de INSERTAR_RECUPERACION no toca VLRES_DDAS: solo lo hace CALCULAR_DESFASE (ver R-G5-010). Gana el codigo.
**Por qué se clasificó así:** duplicada de R-G5-010 (RN-203: el código está en CALCULAR_DESFASE, no en INSERTAR_RECUPERACION).

**Condición en la forma:**
```sql
UPDATE VLRES_DDAS ...; IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS (...) en CALCULAR_DESFASE
```

**Mensaje al usuario:** No se pudo actualizar el valor por recuperación EN VLRES_DDAS. / No se pudo ingresar el valor por recuperación. en vlres_ddas
**Origen en la forma:** CALCULAR_DESFASE · `fmt:L14749-L14836`
**Tablas:** `VLRES_DDAS`

### R-G5-017 · Tras insertar el amparo se registra la recuperación si el retiro la activó

`integracion` · `descartada` · confianza alta · F12

**Descripción:** Despues de insertar el amparo (AMS), si GLOBAL.INSERTAR_RECUPERACION = 'S' (lo activa PR_BUSCAR_RSGOS_VGNTES en retiro con mas de un periodo) se invoca INSERTAR_RECUPERACION con los dias y el valor de desfase de la deuda (ver RN-105 en otro grupo). Cualquier error se muestra con prefijo ' 2 ' y aborta.
**Por qué se clasificó así:** duplicada de R-G3-014 (RN-105: INSERTAR_RECUPERACION tras insertar el amparo).

**Condición en la forma:**
```sql
IF :GLOBAL.INSERTAR_RECUPERACION = 'S' THEN INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE,:DVA_VLOR_DSFSE)
```

**Mensaje al usuario:**  2 ‖SQLERRM
**Origen en la forma:** POST-INSERT (AMS) · `fmt:L5518-L5527`
**Tablas:** `VLRES_SNSTROS`

### R-G5-026 · Antes de editar los periodos se guardan los valores actuales del concepto

`ui` · `descartada` · confianza alta · F11

**Descripción:** PRE-TEXT-ITEM de VSN_PRDOS guarda en AMS.SVE_VSN_VLOR_AVSDO y AMS.SVE_VSN_VLOR_CNSTTDO los totales actuales del concepto, para restarlos al recalcular los acumulados.
**Por qué se clasificó así:** ui: guarda valores previos en SVE_VSN_* de pantalla.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO; :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO
```

**Origen en la forma:** PRE-TEXT-ITEM (VSN.VSN_PRDOS) · `fmt:L7276-L7279`

### R-G5-028 · Pedir cambio de fecha de mora al modificar periodos del canon está deshabilitado

`validacion_campo` · `descartada` · confianza media · F11 · no vigente

**Descripción:** Rama comentada de RN-086: si GLOBAL.VLDO = 'N' pedia cambiar los periodos del canon cambiando la fecha de mora (MOSTRAR_MENSAJE tipo E). Esta deshabilitada en el fuente.
**Por qué se clasificó así:** vigente=false: rama comentada de RN-086.

**Condición en la forma:**
```sql
IF :GLOBAL.VLDO = 'N' THEN MOSTRAR_MENSAJE(...) (bloque comentado)
```

**Mensaje al usuario:** Si desea cambiar los períodos al canon de arrendamiento, debe hacerlo cambiando la fecha de mora.
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.VSN_PRDOS) · `fmt:L7283-L7326`

### R-G5-030 · Un siniestro recortado a un periodo por vigencia SIMON se valida al entrar al registro

`integracion` · `descartada` · confianza alta · F11

**Descripción:** Al entrar a un registro VSN (WHEN-NEW-RECORD-INSTANCE de VSN_PRDOS), si GLOBAL.VLDO = 'S' (siniestro recortado a un periodo por vigencia SIMON) se ejecuta UP_VLDAR_RGSTRO_SNSTRO.
**Por qué se clasificó así:** duplicada de R-G4-021 (UP_VLDAR_RGSTRO_SNSTRO); aquí es el disparo al entrar a un registro de pantalla.

**Condición en la forma:**
```sql
IF :GLOBAL.VLDO = 'S' THEN UP_VLDAR_RGSTRO_SNSTRO
```

**Origen en la forma:** WHEN-NEW-RECORD-INSTANCE (VSN.VSN_PRDOS) · `fmt:L7330-L7333`

### R-G5-038 · En aviso con aumento los totales se recalculan con el valor avisado mensual

`calculo` · `descartada` · confianza alta · F11

**Descripción:** En aviso con aumento (SNA_DSCRPCION_ESTDO = 'A'), antes de actualizar se recalculan los totales constituido y avisado como DRV_VLOR_AVSDO x VSN_PRDOS (el aumento se borra y queda solo el inicial). El constituido se calcula con el valor avisado mensual, no con DRV_VLOR_CNSTTDO.
**Por qué se clasificó así:** duplicada de R-G5-037 (RN-170 es el mismo cálculo del PRE-UPDATE con marca 'A').

**Condición en la forma:**
```sql
IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS
```

**Origen en la forma:** PRE-UPDATE (VSN) · `fmt:L6376-L6385`

### R-G5-056 · El borrado de un concepto elimina en cascada sus aumentos y su liquidación del periodo

`persistencia` · `descartada` · confianza alta · F11

**Descripción:** Borrado en cascada de las tablas de aumentos y liquidacion al borrar un concepto: FU_BORRA_AMNTOS borra AMNTOS_SNSTROS por siniestro, ramo, solicitud y concepto (error aborta). FU_BORRA_LIQ borra VLRES_LQDCION del periodo SNA_PRDO y concepto cuando existe detalle LQDCNES_DTLLE en estado '01' para el siniestro (error aborta); luego borra LQDCNES_DTLLE y LQDCNES de tipo de liquidacion '04' del periodo, ignorando errores (WHEN OTHERS THEN NULL). El filtro VLQ_TPO_LQDCION = '04' esta comentado en el primer DELETE.
**Por qué se clasificó así:** DA-01: duplicada de R-G1-072, R-G1-073 y R-G1-074 del paquete de liquidación, que es dueña del borrado en cascada de aumentos y liquidaciones. Registro la invoca desde R-G5-055.

**Condición en la forma:**
```sql
DELETE AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = SINIESTRO AND AMN_RAM_CDGO = RAMO AND AMN_SLCTUD = SOLICITUD AND AMN_CNCPTO = CONCEPTO; DELETE VLRES_LQDCION ... EXISTS (SELECT * FROM LQDCNES_DTLLE ... LQT_ESTDO_LQDCION = '01'); DELETE LQDCNES_DTLLE WHERE LQT_TPO_LQDCION = '04' ...; DELETE LQDCNES WHERE LQD_TPO_LQDCION = '04' ...
```

**Mensaje al usuario:** Error al borrar la tabla de aumentos ‖sqlerrm / Error borrando los valores de la liquidación ‖sqlerrm
**Origen en la forma:** FU_BORRA_AMNTOS | FU_BORRA_LIQ · `fmt:L14500-L14514, fmt:L14519-L14562`
**Tablas:** `AMNTOS_SNSTROS`, `VLRES_LQDCION`, `LQDCNES_DTLLE`, `LQDCNES`

### R-G5-058 · El borrado de aumentos, liquidación y valor base solo se dispara desde el borrado del concepto

`integracion` · `descartada` · confianza media · F11

**Descripción:** RN-229 asigna a F14 el borrado de liquidacion (FU_BORRA_LIQ) y a F11 el disparo desde KEY-DELREC / POST-DELETE. FU_BORRA_AMNTOS, FU_BORRA_LIQ y PR_BORRA_VALOR se invocan solo desde el borrado de VSN.
**Por qué se clasificó así:** duplicada de R-G5-055 y R-G5-057 (descripción de la secuencia de borrado).

**Condición en la forma:**
```sql
KEY-DELREC => FU_BORRA_CONCEPTO_DEUDA -> FU_BORRA_AMNTOS -> FU_BORRA_LIQ -> delete_record; POST-DELETE => PR_BORRA_VALOR
```

**Origen en la forma:** KEY-DELREC (VSN) | POST-DELETE (VSN) · `fmt:L6946-L7018, fmt:L6389-L6390`

### R-G5-059 · Un concepto que no existe para el amparo del producto se rechaza con mensaje propio

`validacion_campo` · `descartada` · confianza alta · F11

**Descripción:** Violacion de la FK VSN_VAR_FK (ORA-02291, concepto inexistente en VLRES_AMPRO_PRDCTO) en el ON-ERROR del bloque VSN. Para cualquier otra FK 2291 solo se muestra el mensaje del servidor y se aborta. Para 2292 (hijo encontrado) se muestra el mensaje del servidor y se aborta.
**Por qué se clasificó así:** duplicada de R-G5-024 y R-G4-030 (el concepto debe existir y estar permitido); aquí es el mapeo de ORA-02291 VSN_VAR_FK.

**Condición en la forma:**
```sql
server_err = 2291 AND constraint_name = 'VSN_VAR_FK'
```

**Mensaje al usuario:** Este Concepto no Existe
**Origen en la forma:** ON-ERROR (VSN) · `fmt:L7060-L7129`
**Tablas:** `VLRES_AMPRO_PRDCTO`

### R-G5-060 · Para buscar o insertar valores del siniestro debe existir un registro de amparo

`precondicion` · `descartada` · confianza alta · F11

**Descripción:** Para buscar o insertar valores del siniestro debe existir un registro en el bloque AMS (errores de Forms 41105 y 41106). El mensaje conserva el error de tipeo 'Regostro'. El tramo posterior con message(...) en ingles es inalcanzable tras MOSTRAR_MENSAJE con raise TRUE.
**Por qué se clasificó así:** Error de Forms 41105/41106 de navegación (amparo requerido para buscar o insertar valores); en la API se registran juntos.

**Condición en la forma:**
```sql
err_type = 'FRM' AND err_code IN (41105, 41106)
```

**Mensaje al usuario:** Error:Debe Tener un Regostro en Amparos Siniestros Para Buscar Valores Siniestros / Error:Debe Tener un Regostro en Amparos Siniestros Para Insertar Valores Siniestros
**Origen en la forma:** ON-ERROR (VSN) · `fmt:L7060-L7129`

### R-G5-061 · No se inserta un concepto si el siniestro está reportado doblemente, salvo en consulta

`estado` · `descartada` · confianza alta · F11

**Descripción:** No se permite insertar un concepto VSN cuando el siniestro esta reportado doblemente, salvo que el formulario este en estado QUERY.
**Por qué se clasificó así:** duplicada de R-G2-001 (RN-031: rechazo por doble reporte antes de insertar).

**Condición en la forma:**
```sql
NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'
```

**Mensaje al usuario:** El siniestro esta siendo doblemente reportado
**Origen en la forma:** PRE-INSERT (VSN) · `fmt:L7022-L7056`

### R-G5-062 · Solo la violación de la llave del concepto activa el aviso de información actualizada

`validacion_campo` · `descartada` · confianza alta · F11

**Descripción:** CGTE$CHECK_CONSTRAINT_VIO: en toda violacion de unicidad (ORA-00001) o de check (ORA-02290) reinicia :V_ERROR a 'N' y solo la violacion de VSN_PK lo deja en 'S' (KEY-COMMIT lo consulta para decidir si informa 'INFORMACION ACTUALIZADA'; RN-155 en otro grupo). Para VSN_PK muestra mensaje tipo E sin abortar. Otros nombres de PK (DVA_PK, SNA_PK, AMS_PK) tienen sus propios mensajes, fuera de este grupo. Errores 20000-20999 muestran el mensaje del servidor y devuelven TRUE.
**Por qué se clasificó así:** duplicada de R-G2-064 (mapeo de ORA-00001 VSN_PK); V_ERROR es bandera de pantalla.

**Condición en la forma:**
```sql
:V_ERROR := 'N'; IF P_SERVER_ERR = 1 AND constraint_name = 'VSN_PK' THEN :V_ERROR := 'S'
```

**Mensaje al usuario:** Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto
**Origen en la forma:** CGTE$CHECK_CONSTRAINT_VIO · `fmt:L9479-L9524`
**Tablas:** `VLRES_SNSTROS`

### R-G5-067 · Al consultar un concepto se calculan los valores mensuales y se busca el asegurado

`calculo` · `descartada` · confianza alta · F11

**Descripción:** POST-QUERY de VSN: si VSN_PRDOS > 0 calcula los valores mensuales (DRV_VLOR_AVSDO y DRV_VLOR_CNSTTDO = total / VSN_PRDOS); guarda los totales en AMS.SVE_VSN_VLOR_AVSDO y SVE_VSN_VLOR_CNSTTDO; para conceptos de recuperacion (VPR_TPO_VLOR = 'R') el constituido mensual es el total sin dividir (coherente con RN-171); llama BUSCAR_ASEGURADO para llenar DRV_ASGRDO desde RSGOS_VGNTES_AVLOR. PR_DESCRIBE_CONCEPTO esta comentado: en consulta no se bloquean items por tipo de concepto.
**Por qué se clasificó así:** duplicada de R-G1-018, R-G1-019 y R-G1-020 (POST-QUERY de VSN).

**Condición en la forma:**
```sql
IF :VSN_PRDOS > 0 THEN :VSN.DRV_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS; IF :VPR_TPO_VLOR = 'R' THEN :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; BUSCAR_ASEGURADO
```

**Origen en la forma:** POST-QUERY (VSN) · `fmt:L6824-L6840`
**Tablas:** `RSGOS_VGNTES_AVLOR`

### R-G5-068 · Al limpiar un concepto se revierten sus valores en los acumulados del siniestro

`calculo` · `descartada` · confianza alta · F11

**Descripción:** KEY-CLRREC de VSN (limpiar registro): guarda el ROWID (nulo si el registro esta en INSERT) y los valores SVE_VSN_*; ejecuta clear_record con CG$CHK_PACKAGE_FAILURE; si el registro era nuevo resta SVE_VSN_* de AMS_, SNA_ y SUM_SNA_ (avisado y constituido); si ya existia, lee de VLRES_SNSTROS por ROWID y suma a AMS_VLOR_* los valores de BD, y resta los salvados de SNA_ y SUM_SNA_. Si la fila no existe informa (tipo I, FALSE).
**Por qué se clasificó así:** ui: KEY-CLRREC de VSN ajusta acumulados de pantalla al limpiar un registro.

**Condición en la forma:**
```sql
IF :AMS.SVE_ROWID_VSN IS NULL THEN acum := nvl(acum,0) - nvl(SVE_VSN_*,0) ELSE SELECT nvl(:AMS.AMS_VLOR_AVSDO,0) + nvl(VSN_VLOR_AVSDO,0), nvl(:AMS.AMS_VLOR_CNSTTDO,0) + nvl(VSN_VLOR_CNSTTDO,0) FROM VLRES_SNSTROS WHERE ROWID = :AMS.SVE_ROWID_VSN
```

**Mensaje al usuario:** Ejecute busqueda para desplegar las filas existentes
**Origen en la forma:** KEY-CLRREC (VSN) · `fmt:L6844-L6927`
**Tablas:** `VLRES_SNSTROS`

### R-G5-069 · Limpiar bloque y duplicar registro o campo no están permitidos en los conceptos

`ui` · `descartada` · confianza alta · F11

**Descripción:** KEY-CLRBLK, KEY-DUPREC y KEY-DUP-ITEM de VSN estan anuladas con null; (H-10). Equivale a operacion no permitida.
**Por qué se clasificó así:** ui: teclas anuladas en VSN (H-10).

**Condición en la forma:**
```sql
null;
```

**Origen en la forma:** KEY-CLRBLK (VSN) | KEY-DUPREC (VSN) | KEY-DUP-ITEM (VSN) · `fmt:L6931-L6932, fmt:L6936-L6937, fmt:L6941-L6942`

### R-G6-003 · Una póliza individual no registra siniestros si su vigencia vence antes de la mora

`estado` · `descartada` · confianza alta · F15

**Descripción:** Póliza individual (TIPO_POLIZA='I') no puede registrar siniestros si su vigencia final actual es menor o igual a la mora. V_POL_FCHA_HSTA_ACTUAL solo se asigna si SNA_POLIZA_SIMON no es nulo; si es nulo la comparación es UNKNOWN y no bloquea.
**Por qué se clasificó así:** duplicada de R-G1-031 (RN-016: póliza individual con vigencia terminada). Hallazgo: aquí V_POL_FCHA_HSTA_ACTUAL solo se asigna si SNA_POLIZA_SIMON no es nulo y la comparación no bloquea.

**Condición en la forma:**
```sql
IF :TIPO_POLIZA = 'I' THEN IF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA
```

**Mensaje al usuario:** La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.
**Origen en la forma:** KEY-COMMIT · `fmt:L244-L248`
**Tablas:** `PLZAS`

### R-G6-004 · No puede existir otro siniestro cercano o doble al registrado

`estado` · `descartada` · confianza alta · F15

**Descripción:** No debe existir otro siniestro cercano o doble; se delega en VERIFICAR_SIN_ANTERIOR (reglas en F4).
**Por qué se clasificó así:** duplicada de R-G1-064 (invocación de VERIFICAR_SIN_ANTERIOR; sus reglas están en R-G1-068, R-G1-075, R-G1-077 y R-G1-078).

**Condición en la forma:**
```sql
VERIFICAR_SIN_ANTERIOR(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA)
```

**Mensaje al usuario:** según VERIFICAR_SIN_ANTERIOR
**Origen en la forma:** KEY-COMMIT · `fmt:L249`

### R-G6-005 · El rango de la fecha de mora no puede estar pagado en otro siniestro

`estado` · `descartada` · confianza alta · F15

**Descripción:** El rango de la fecha de mora no puede estar ya pagado en otro siniestro. El CLEAR_FORM posterior es inalcanzable porque el mensaje usa TRUE.
**Por qué se clasificó así:** duplicada de R-G1-070 y R-G1-071 (rango de mora ya pagado).

**Condición en la forma:**
```sql
ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); IF ESTA = 'S'
```

**Mensaje al usuario:** El rango de la fecha ya ha sido pagado en otro siniestro
**Origen en la forma:** KEY-COMMIT · `fmt:L250-L255`

### R-G6-006 · No se guarda si la fecha de mora cambió sin confirmarse con Enter

`precondicion` · `descartada` · confianza alta · F15

**Descripción:** Si se cambió la fecha de mora sin confirmar con Enter (GLOBAL.CAMBIO_FECHA = 'N') no se guarda.
**Por qué se clasificó así:** Confirmación con Enter y GLOBAL.CAMBIO_FECHA son de pantalla; el recálculo por cambio de mora lo cubre R-G1-073.

**Condición en la forma:**
```sql
IF (:ANT_FCHA_MRA != :DVA_FCHA_MRA) AND :GLOBAL.CAMBIO_FECHA = 'N' AND :ANT_FCHA_MRA IS NOT NULL
```

**Mensaje al usuario:** Ha cambiado la fecha de mora. Por favor después de cambiar la fecha digite enter.
**Origen en la forma:** KEY-COMMIT · `fmt:L257-L259`

### R-G6-014 · El siniestro se registra como nuevo para telegramas y cartas, ignorando duplicados

`persistencia` · `descartada` · confianza alta · F15

**Descripción:** Se registra el siniestro en SNSTROS_NUEVOS (telegramas y cartas, GGM 03/08/2012) con tipo '01', marca 'S', usuario y SYSDATE. Un duplicado (DUP_VAL_ON_INDEX) se ignora (el POST-INSERT de VSN ya intentó el mismo INSERT). INSERT posicional.
**Por qué se clasificó así:** duplicada de R-G5-051 (mismo INSERT en SNSTROS_NUEVOS que ya intenta el POST-INSERT de VSN).

**Condición en la forma:**
```sql
INSERT INTO SNSTROS_NUEVOS VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO,SYSDATE)
```

**Mensaje al usuario:** Error insertando en snstros nuevos.<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L380-L392`
**Tablas:** `SNSTROS_NUEVOS`

### R-G6-018 · Los valores del siniestro sin deuda se trasladan a la deuda como constituido o avisado

`persistencia` · `descartada` · confianza alta · F15

**Descripción:** Cada fila de VLRES_SNSTROS del siniestro sin fila en VLRES_DDAS para su concepto se inserta en VLRES_DDAS (Mantis 11626 GGM 26/11/2012; Mantis 55286 GGM 13/06/2017): valor constituido si el concepto tiene VPR_ESTDO_CNTA = 'S', valor avisado en los demás; origen 'G', VLD_NMRO_PGOS = 2, auditoría VSN_USRIO/VSN_FCHA_MDFCCION. INSERT ... SELECT sin lista de columnas.
**Por qué se clasificó así:** duplicada de R-G5-050 (RN-178: inserción en VLRES_DDAS desde VLRES_SNSTROS con origen 'G' y VLD_NMRO_PGOS=2).

**Condición en la forma:**
```sql
cursor C_DEUDA sobre VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO; SELECT COUNT(9) FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR; IF NUMERO = 0 THEN IF EXISTE_S > 0 (VLRES_PRDCTO.VPR_ESTDO_CNTA = 'S') INSERT INTO VLRES_DDAS SELECT :DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,VSN_RAM_CDGO,VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,0,VSN_VLOR_CNSTTDO,0,VSN_USRIO,VSN_FCHA_MDFCCION,'G',2 ELSE (idéntico con VSN_VLOR_AVSDO)
```

**Mensaje al usuario:** Error insertando en vlres_ddas.   <concepto> <sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L509-L580`
**Tablas:** `VLRES_DDAS`, `VLRES_SNSTROS`, `VLRES_PRDCTO`

### R-G6-019 · Un siniestro sin concepto 01 queda clasificado como de recuperación

`calculo` · `descartada` · confianza alta · F15

**Descripción:** Si el siniestro no tiene concepto '01', su tipo en SNSTROS_NUEVOS pasa a 'R' (recuperación).
**Por qué se clasificó así:** duplicada de R-G5-052 (siniestro nuevo de tipo 'R' sin concepto '01').

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01'; IF NVL(TIPO_SNSTRO,0) = 0 THEN UPDATE SNSTROS_NUEVOS SET SNV_TIPO_SNSTRO = 'R' WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
```

**Mensaje al usuario:** Error actualizando el tipo de siniestro.<sqlerrm>
**Origen en la forma:** KEY-COMMIT · `fmt:L581-L595`
**Tablas:** `VLRES_SNSTROS`, `SNSTROS_NUEVOS`

### R-G6-030 · Al guardar se insertan deuda, aviso, amparos y valores del siniestro antes de validar la deuda

`persistencia` · `descartada` · confianza media · F15

**Descripción:** POST de los bloques con tabla base (Commit implícito): al ejecutar POST antes de validar la deuda se insertan los registros de DDAS_VGNTES_ARRNDMNTOS, AVSOS_SNSTROS, AMPROS_SNSTROS y VLRES_SNSTROS y se disparan GUARDAR_ARRENDATARIOS y los POST-INSERT (F6, F11). Las columnas de cada INSERT están en las funcionalidades de esos bloques, no en F15-F17. Regla no listada en el catálogo.
**Por qué se clasificó así:** duplicada de R-G1-081, R-G1-083, R-G3-029, R-G5-064 y R-G2-087 (orden de persistencia del POST; en la API las validaciones van antes de persistir, H-22).

**Condición en la forma:**
```sql
POST; (INSERT/UPDATE implícito de los bloques DVA, SNA, AMS, VSN)
```

**Origen en la forma:** Commit implicito de los bloques DVA, SNA, AMS y VSN (POST en KEY-COMMIT) · `fmt:L262`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `AMPROS_SNSTROS`, `VLRES_SNSTROS`

### R-G6-031 · La deuda es válida si existen la cabecera de arrendamiento y el aviso del siniestro

`estado` · `descartada` · confianza alta · F15

**Descripción:** VALIDAR_DVA retorna 'N' si existen cabecera DDAS_VGNTES_ARRNDMNTOS y aviso AVSOS_SNSTROS para la solicitud y mora; 'S' si falta el aviso o la cabecera, o hay error (los errores muestran mensaje con FALSE).
**Por qué se clasificó así:** duplicada de R-G6-011 (RN-150: existencia de cabecera y aviso).

**Condición en la forma:**
```sql
SELECT DVA_NMRO_SLCTUD FROM DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = :DVA_FCHA_MRA; SELECT SNA_NMRO_ITEM FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
```

**Mensaje al usuario:** Error validando ddas_vgntes_arrndmntos / Error1. validando ddas_vgntes_arrndmntos
**Origen en la forma:** VALIDAR_DVA · `fmt:L14567-L14599`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`

### R-G6-032 · Se borra la cabecera de deuda vigente huérfana de la solicitud y fecha de mora

`persistencia` · `descartada` · confianza alta · F15

**Descripción:** BORRAR_DVA borra la cabecera DDAS_VGNTES_ARRNDMNTOS de la solicitud y mora (cabecera huérfana, usada desde POST-FORM). El COMMIT está comentado.
**Por qué se clasificó así:** duplicada de R-G1-027 (borrado de la cabecera DVA huérfana).

**Condición en la forma:**
```sql
DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = :DVA_FCHA_MRA
```

**Mensaje al usuario:** ERROR BORRANDO LA CABEZA
**Origen en la forma:** BORRAR_DVA · `fmt:L14604-L14614`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`

### R-G6-034 · Se confirma si la solicitud con fecha de mora tiene valores de deuda registrados

`estado` · `descartada` · confianza alta · F15 · no vigente

**Descripción:** F_VALIDA_VLRES_DDAS retorna 'S' si existe al menos una fila en VLRES_DDAS de la solicitud y mora, 'N' si no. Sin invocadores activos (H-04).
**Por qué se clasificó así:** vigente=false: F_VALIDA_VLRES_DDAS sin invocadores activos (H-04).

**Condición en la forma:**
```sql
SELECT COUNT(8) INTO EXISTE FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(EXISTE,0) > 0 THEN RETURN('S')
```

**Origen en la forma:** F_VALIDA_VLRES_DDAS · `fmt:L15026`
**Tablas:** `VLRES_DDAS`

### R-G6-041 · Al salir con cambios se pregunta si guardar y se recalcula la deuda tras confirmar

`integracion` · `descartada` · confianza alta · F15

**Descripción:** PR_COMMIT(BORRA): si SYSTEM.FORM_STATUS = 'CHANGED' pregunta con la alerta CG$ASK_COMMIT; con el botón 1 hace COMMIT, FU_ACTUALIZA_DEUDA y COMMIT (si FALSE: mensaje y ROLLBACK). Con BORRA = 1 limpia el bloque (botón 1 tras guardar, botón 2 sin guardar). Invocada desde botones de navegación (PR_COMMIT(0)) y al limpiar bloque (PR_COMMIT(1)).
**Por qué se clasificó así:** ui: PR_COMMIT con alerta CG$ASK_COMMIT y limpieza de bloque; el cálculo de deuda lo cubre R-G6-012.

**Condición en la forma:**
```sql
IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN alert_button := Show_Alert('CG$ASK_COMMIT'); IF alert_button = ALERT_BUTTON1 THEN COMMIT; IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN COMMIT ELSE ROLLBACK; IF BORRA = 1 THEN Clear_Block(NO_VALIDATE)
```

**Mensaje al usuario:** La Deuda no se Genero, Intente Salvar Nuevamente
**Origen en la forma:** PR_COMMIT · `fmt:L10864-L10896`
**Tablas:** `VLRES_DDAS`

### R-G6-042 · La autorización por falta de delegación en el ingreso de siniestros está deshabilitada

`estado` · `descartada` · confianza alta · F15 · no vigente

**Descripción:** Bloque VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO) comentado (SPPC, correo #27189136 del 01/06/2006): si V_PERMITIDO='N' mostraba que el siniestro queda pendiente de autorización por falta de delegación, llamaba ENVIAR_CORREO_ELEC y asignaba SNA_ESTDO_SNSTRO='09' y SNA_ESTDO_PGO='02'. Deshabilitado a petición de Gloria Rodriguez; ENVIAR_CORREO_ELEC queda sin invocadores activos (H-04, H-19).
**Por qué se clasificó así:** vigente=false: VALIDAR_INGRESO_SINIESTRO comentado y deshabilitado (H-04, H-19).

**Condición en la forma:**
```sql
VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO); IF V_PERMITIDO = 'N' THEN ... :SNA_ESTDO_SNSTRO := '09'; :SNA_ESTDO_PGO := '02'
```

**Mensaje al usuario:** El siniestro ha quedado pendiente de autorización. El usuario no tiene la delegación para este valor de siniestro
**Origen en la forma:** KEY-COMMIT · `fmt:L337-L356`

### R-G6-043 · Si no hay deuda tras reconstruirla se informa el error y se limpia la forma

`validacion_campo` · `descartada` · confianza media · F15

**Descripción:** Mensaje de error de FU_ACTUALIZA_DEUDA al fallar: 'Error creando deuda.' cuando VALIDAR_DEUDA <> 'N' (no hay deuda tras reconstruirla): limpia la forma sin abortar.
**Por qué se clasificó así:** duplicada de R-G6-012 (RN-151: la deuda debe generarse).

**Condición en la forma:**
```sql
IF VALIDAR_DEUDA = 'N' THEN ... ELSE MOSTRAR_MENSAJE('Error creando deuda.'||SQLERRM,'E',FALSE); CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK); PRESENTACION
```

**Mensaje al usuario:** Error creando deuda.<SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L360-L364`
**Tablas:** `VLRES_DDAS`
