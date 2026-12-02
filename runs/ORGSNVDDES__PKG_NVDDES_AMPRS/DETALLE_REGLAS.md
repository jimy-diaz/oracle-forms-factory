# Detalle de las reglas de negocio: ORGSNVDDES

**Paquete objetivo:** `PKG_NVDDES_AMPRS`  
**Reglas:** 154 aplican y 21 descartadas  
**Resumen:** [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md)

> Una ficha por regla, con la condición tal como está en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador. Las reglas se listan primero por funcionalidad (o novedad) y las descartadas al final.

## F1 (1)

### RN-001 · Con módulo 3 se deshabilitan las novedades de ingreso, retiro, cesión y similares

`seguridad` · `adaptada` · confianza alta · F1

**Descripción:** Con P_CODIGO_MODULO = '3' (Indemnización) se deshabilitan en el radio CONTROL.NOVEDADES las opciones INGRESO, RETIRO, CAMBIO_INMUEBLE, DEVOLUCION_PRIMAS, CESION_CONTRATOS y REINGRESO; con otro módulo se habilitan. El catálogo lista los códigos 01,02,05,06,07,09; el código usa los nombres de botón. Las opciones AUMENTO, MODIFICACION, 10, 15 y 17 no se tocan aquí.
**En la API:** Si p_codigo_modulo = '3' (Indemnización) se rechaza (código de resultado + mensaje) cualquier operación de ingreso, retiro, cambio de inmueble, devolución de primas, cesión de contratos o reingreso. Quedan permitidas aumento, modificación, 10, 15 y 17. Mensaje sugerido: 'Operación no permitida desde el módulo de Indemnización.'
**Por qué se clasificó así:** Nace de deshabilitar radios, pero tiene efecto de negocio por módulo. Conflicto a decidir: R-G1-049 exige módulo '2' para 15 y 17 aunque aquí no se tocan.

**Condición en la forma:**
```sql
:PARAMETER.P_CODIGO_MODULO = '3' -> Set_Radio_Button_Property(INGRESO|RETIRO|CAMBIO_INMUEBLE|DEVOLUCION_PRIMAS|CESION_CONTRATOS|REINGRESO, ENABLED, PROPERTY_FALSE); ELSE PROPERTY_TRUE
```

**Origen en la forma:** WHEN-NEW-BLOCK-INSTANCE (CONTROL) · `fmt:L449-L471; doc:L427-L483`
**Se implementa en:** `PRC_VALIDAR_MODULO`
**Preguntas abiertas:** D-03: RN-001 deja 04, 10, 15 y 17 sin tocar, pero RN-NEW-28 exige modulo '2' para 15, 17, 03, 06

## F2 (16)

### RN-NEW-02 · Se marca si la solicitud tiene seguro vigente y si tiene valor de cuota

`estado` · `directa` · confianza alta · F2

**Descripción:** En WHEN-VALIDATE-ITEM de SLC.SOLICITUD se calculan las banderas: TIENE_SEGURO = 'S' si existe fila en RSGOS_VGNTES para la solicitud (Mantis 55289), TIENE_CUOTA = 'S' si existe RSGOS_VGNTES_AVLOR con concepto '02' y RVL_VLOR != 0. Si GLOBAL.SOLICITUD <> '0' fuerza SLC.SOLICITUD := GLOBAL.SOLICITUD.
**Por qué se clasificó así:** Calcula TIENE_SEGURO y TIENE_CUOTA, que usa R-G1-069 (Mantis 55289).

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM=:SOLICITUD > 0 -> TIENE_SEGURO='S'; SELECT COUNT(8) FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM=:SOLICITUD AND RVL_CNCPTO_VLOR='02' AND RVL_VLOR != 0 > 0 -> TIENE_CUOTA='S'
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SLC.SOLICITUD) · `fmt:L3253-L3290`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CARGAR_BANDERAS_SEGURO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-03 · Se informa si la solicitud ingresó por un convenio vigente

`precondicion` · `adaptada` · confianza alta · F2

**Descripción:** DESPLEGAR_DATOS informa si la solicitud ingresó por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR con Estado = 'V' y Vigencia_Fin no vencida). Es solo informativo.
**En la API:** Si la solicitud ingresó por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR con Estado 'V' y Vigencia_Fin no vencida) se devuelve el indicador 'ingresó por convenio' y el aviso 'Solicitud Ingresó por Convenio.'. Lo usa R-G1-042.
**Por qué se clasificó así:** Mensaje informativo en la forma; pasa a indicador y aviso del resultado.

**Condición en la forma:**
```sql
SELECT COUNT(1) FROM Cnv_Radicaciones R, Cnv_Convenio_Particular Cp WHERE R.Solicitud = :Slc.Solicitud AND R.Codigo_Convenio = Cp.Codigo_Convenio AND Trunc(Nvl(Cp.Vigencia_Fin,Sysdate)) >= Trunc(Sysdate) AND Cp.Estado = 'V' >= 1
```

**Mensaje al usuario:** Solicitud Ingresó por Convenio.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `CNV_RADICACIONES`, `CNV_CONVENIO_PARTICULAR`
**Se implementa en:** `PRC_CARGAR_CONVENIO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`, `PRC_ORQUESTAR_CONSULTA_SOLICITUD`

### RN-NEW-04 · Se cargan los datos de la solicitud en estudio: póliza, arrendatario, canon y límites

`estado` · `directa` · confianza alta · F2

**Descripción:** DESPLEGAR_DATOS consulta CLSE_PLZAS, limpia los bloques RAV y SES y busca la solicitud en SLCTDES_ESTDIOS + DIRECCIONES (tipo 'E') + ARRNDTRIOS (clase de póliza del parámetro, SES_TPO_SLCTUD != 'PR'). Carga póliza, destino y tipo de inmueble, nombre del arrendatario (PK_TERCEROS.F_NOMBRES), canon, cuota, identificación, límites de cobertura e indemnización y estrategia.
**Por qué se clasificó así:** Carga de datos de la solicitud (póliza, destino, tipo, arrendatario, canon, cuota, límites).

**Condición en la forma:**
```sql
SELECT SES_NMRO_PLZA, SES_DSTNO_INMBLE, SES_TPO_INMBLE, PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION), SES_CNON_ARRNDMNTO, SES_CTA_ADMNSTRCION, ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, SES_LMTE_CBRTRA, SES_LMTE_INDMNZCON, SES_ESTRATEGIA FROM SLCTDES_ESTDIOS, DIRECCIONES, ARRNDTRIOS WHERE SES_NMRO = ARR_SES_NMRO AND SES_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND SES_TPO_SLCTUD != 'PR' AND ARR_NMRO_SLCTUD = :SOLICITUD AND DI_SOLICITUD = SES_NMRO AND DI_TPO_DRCCION = 'E'
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `SLCTDES_ESTDIOS`, `DIRECCIONES`, `ARRNDTRIOS`, `CLSE_PLZAS`
**Se implementa en:** `PRC_CARGAR_SOLICITUD_ESTUDIO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`
**Preguntas abiertas:** D-07: RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe

### RN-NEW-05 · Si la solicitud no existe en estudio, vigentes ni recibos, se informa que no existe

`validacion_campo` · `directa` · confianza alta · F2

**Descripción:** Si no hay datos en SLCTDES_ESTDIOS se busca la solicitud en RSGOS_VGNTES y luego en RSGOS_RCBOS. Si no está en ninguna, MARCA_EXISTE = 'N', se limpia GLOBAL.INQUILINO y se informa (sin levantar). Si la consulta devuelve más de una fila se muestra error que levanta.
**Por qué se clasificó así:** Rechazo si la solicitud no existe en ninguna tabla; error si hay más de una fila.

**Condición en la forma:**
```sql
NO_DATA_FOUND en SLCTDES_ESTDIOS y NO_DATA_FOUND en RSGOS_VGNTES (rvi_nmro_item = :SOLICITUD) y en RSGOS_RCBOS (rir_nmro_item = :SOLICITUD AND rownum = 1) | TOO_MANY_ROWS
```

**Mensaje al usuario:** La solicitud digitada no existe | existe más de un registro para desplegar
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`
**Se implementa en:** `PRC_BUSCAR_SOLICITUD_ASEGURADA`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-06 · Se carga la dirección de riesgo del inmueble, o la de estudio si no existe

`estado` · `directa` · confianza alta · F2

**Descripción:** Se carga la dirección de riesgo (DIV_PLTCA, SES_DRCCION, ESTRTO, NOM_CDAD, DI_AREA) desde DIRECCIONES tipo 'R' con V_DIVISION_POLITICAS; si no existe, la 'E'. Guarda GLOBAL.DIRECCION y DIRECCION2 con la dirección. Resuelve significados de dominios TIPO_INMUEBLE y DESTINO_INMUEBLE con CGDV$CHK_CHAR_REF_CODES. Si SES_DRCCION sigue nulo al final, la lee de DIRECCIONES 'R' por SES_NMRO.
**Por qué se clasificó así:** Carga de dirección de riesgo con respaldo en la 'E'. GLOBAL.DIRECCION es solo estado de pantalla.

**Condición en la forma:**
```sql
SELECT DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA FROM DIRECCIONES, V_DIVISION_POLITICAS WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R' AND CODAZZI_CIU = DI_DIVPOL_CODIGO
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `DIRECCIONES`, `V_DIVISION_POLITICAS`, `CG_REF_CODES`
**Se implementa en:** `PRC_CARGAR_DIRECCION_RIESGO`, `PRC_CARGAR_DOMINIOS_INMUEBLE`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-07 · El arrendatario vigente se toma de la solicitud o, si no hay, de los recibos

`estado` · `directa` · confianza alta · F2

**Descripción:** Arrendatario vigente: si NOVEDADES = '01' toma GLOBAL.INQUILINO; luego consulta RSGOS_VGNTES (identificación, nombre, póliza, fecha de ingreso RVI_FCHA_DSDE_ACTUAL) y la dirección 'R'. Si no hay vigente y NOVEDADES != '01' lo busca en RSGOS_RCBOS (último RIR_FCHA_MDFCCION) con PRSNAS; si no, usa GLOBAL.INQUILINO. Otro error (más de una fila) es 'La solicitud se encuentra asegurada con dos pólizas diferentes ' que levanta.
**Por qué se clasificó así:** Carga del arrendatario vigente o último retirado. GLOBAL.INQUILINO pasa a valor calculado o parámetro.

**Condición en la forma:**
```sql
SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), RVI_NMRO_PLZA, RVI_FCHA_DSDE_ACTUAL FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND RVI_NMRO_PLZA = :SES_NMRO_PLZA AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
```

**Mensaje al usuario:** La solicitud se encuentra asegurada con dos pólizas diferentes 
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_RCBOS`, `PRSNAS`, `DIRECCIONES`
**Se implementa en:** `PRC_CARGAR_ARRENDATARIO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`
**Preguntas abiertas:** D-07: RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe

### RN-NEW-08 · Solo se informa si la póliza consultada pertenece a otra sucursal

`precondicion` · `adaptada` · confianza alta · F2

**Descripción:** Se consulta la póliza (estado, tipo, tipo de riesgo, asistencia) restringida a la sucursal y compañía del parámetro y POL_TPOPLZA = 'C'. Si no la encuentra solo informa (con raise = TRUE) que pertenece a otra sucursal.
**En la API:** Si la póliza no se encuentra para la sucursal y compañía del parámetro (POL_TPOPLZA = 'C'), se devuelve el mensaje 'La póliza de la solicitud pertenece a otra sucursal.'
**Por qué se clasificó así:** La descripción dice que solo informa pero con raise = TRUE; ambigüedad para la persona (aviso o bloqueo). Sucursal y compañía deben ser parámetros.

**Condición en la forma:**
```sql
SELECT POL_ESTADO_PLZA, POL_TPOPLZA, POL_TPORSGO, POL_ASSTNCIA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND POL_TPOPLZA = 'C' -> NO_DATA_FOUND
```

**Mensaje al usuario:** La póliza de la solicitud pertenece a otra sucursal.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_POLIZA`, `PRC_CARGAR_CONTEXTO_SOLICITUD`
**Preguntas abiertas:** D-01: RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden der

### RN-NEW-09 · Se determinan las fechas de ingreso del canon, la cuota y los amparos adicionales

`calculo` · `directa` · confianza alta · F2

**Descripción:** Fecha de ingreso del canon (amparo '01'): MIN(RIVN_FCHA_NVDAD) de RSGOS_VGNTES_NVDDES con novedad de ingreso; si es nula, MIN(REN_FCHA_NVDAD) de RSGOS_RCBOS_NVDAD; si tampoco, RVI_FCHA_DSDE_ACTUAL de RSGOS_VGNTES, y si no hay, informa 'No ENCONTRO NADA' (sin levantar) y deja nulo. Fecha de ingreso de la cuota: MAX(RIVN_FCHA_NVDAD) con RSGOS_VGNTES_NVLOR concepto '02'; si no, MAX de RSGOS_RCBOS_NVDAD. Para amparos adicionales calcula FECHA_INGRESO_ADICIONAL de forma análoga.
**Por qué se clasificó así:** Fechas de ingreso de canon y cuota (y adicionales). Constantes '01' y '02' deben ser configurables.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '01' -> :SES_FCHA_INGRSO := MIN(RIVN_FCHA_NVDAD) ... RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO; :SES_FCHA_INGRSO_CUOTA := MAX(RIVN_FCHA_NVDAD) con RVNV_CNCPTO_VLOR = '02'
```

**Mensaje al usuario:** No ENCONTRO NADA
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `RSGOS_VGNTES_NVDDES`, `RSGOS_VGNTES_NVLOR`, `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES`
**Se implementa en:** `PRC_CARGAR_FECHA_INGRESO_CANON`, `PRC_CARGAR_FECHA_INGRESO_CUOTA`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-10 · Se determinan las fechas de aumento y de retiro del canon, la cuota y los adicionales

`calculo` · `directa` · confianza alta · F2

**Descripción:** Fechas de aumento (último REN_TPO_NVDAD = '04') y de retiro del canon (último '02' con RSGOS_RCBOS_NVLOR concepto '01'), guardadas en FCHA_AUMENTO, REN_FCHA_NVDAD, POLIZA_RETIRO, PERIODO_RETIRO y GLOBAL.FECHA_RETIRO_BASICO. Fecha de retiro de la cuota (MIN, concepto '02'). Para amparos adicionales: FECHA_AUMENTO_ADICIONAL y FECHA_RETIRO_ADICIONAL. Errores distintos de NO_DATA_FOUND: 'Error al extraer la fecha de retiro de la solicitud.'
**Por qué se clasificó así:** Fechas de aumento y retiro; GLOBAL.FECHA_RETIRO_BASICO se vuelve valor calculado.

**Condición en la forma:**
```sql
SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR WHERE ... REN_TPO_NVDAD = '02' ... RNV_CNCPTO_VLOR = '01' ... GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION
```

**Mensaje al usuario:** Error al extraer la fecha de retiro de la solicitud.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_RCBOS_NVLOR`
**Se implementa en:** `PRC_CARGAR_FECHAS_AUMENTO_RETIRO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-11 · Se obtienen el nombre y estado de la póliza y el período de la novedad

`estado` · `directa` · confianza alta · F2

**Descripción:** Nombre y estado de la póliza (ESTADO_POLIZA, NOMBRE_POLIZA con PK_TERCEROS.F_NOMBRES) por clase y ramo. Si no la encuentra: 'No encuentra el nombre de la póliza de la solicitud.' (no levanta). Luego FECHA := TRAER_FECHA(...) y GLOBAL.PERIODO := MMYYYY de esa fecha; si TRAER_FECHA devuelve mensaje, error que levanta.
**Por qué se clasificó así:** Nombre y estado de la póliza y cálculo del período (GLOBAL.PERIODO) con TRAER_FECHA.

**Condición en la forma:**
```sql
SELECT POL_PRS_NMRO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), POL_ESTADO_PLZA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; :GLOBAL.PERIODO := to_char(fecha,'MMYYYY')
```

**Mensaje al usuario:** No encuentra el nombre de la póliza de la solicitud. | Error consultando el nombre de la póliza de la solicitud.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_CARGAR_NOMBRE_POLIZA`, `PRC_ASIGNAR_PERIODO`, `PRC_CARGAR_CONTEXTO_SOLICITUD`

### RN-NEW-16 · La fecha de la novedad depende del certificado, su estado y el período de cierre

`calculo` · `adaptada` · confianza alta · F2, F8, F11

**Descripción:** TRAER_FECHA: obtiene certificado y estado de PLZAS (mensajes 'No se encuentra la póliza' / 'Error al consultar la póliza.', pero no corta el flujo). Con certificado != 0 lee CER_FCHA_DSDE_ACTUAL y compara con el primer día del período BUSCAR_PERIODO. Si FECHA < período: estado 'R' con novedad '06' no hace nada; estado 'V' crea certificado con INSERTAR_CERTIFICADO (póliza revocada y reactivada, 09/11/2006); otro estado devuelve 'El certificado de la póliza es de un período atrás. Consulte al administrador del sistema.'. Con certificado = 0 consulta FCHAS_PGO con marca de cierre: estado 'V' devuelve el primer día del mes actual; si no, el primero del mes siguiente. Usa :NOVEDADES (global de forma).
**En la API:** Calcula la fecha del período: con certificado distinto de 0 compara con el período BUSCAR_PERIODO (póliza revocada y novedad 06: sin acción; vigente: crea certificado; otro estado: rechazo 'El certificado de la póliza es de un período atrás.'); con certificado 0, primer día del mes actual si el estado de cierre es 'V', si no el del mes siguiente. La novedad se recibe como parámetro en lugar de :NOVEDADES.
**Por qué se clasificó así:** Usa :NOVEDADES de la forma. Los mensajes de póliza no encontrada no cortan el flujo en la forma; la persona decide si bloquean.

**Condición en la forma:**
```sql
CERTIFICADO != 0: FECHA < FECHA_PERIODO AND (ESTADO='R' AND :NOVEDADES='06' -> NULL | ESTADO='V' -> INSERTAR_CERTIFICADO | ELSE MENSAJE); CERTIFICADO = 0: Estado_Cierre = 'V' -> FECHA := 01/mes actual ELSE ADD_MONTHS(01/mes actual,1)
```

**Mensaje al usuario:** No se encuentra la póliza | Error al consultar la póliza. | El certificado de la póliza es de un período atrás. Consulte al administrador del sistema. | No encontro certificado. | Error al consultar el certficado de la póliza.
**Origen en la forma:** TRAER_FECHA · `fmt:L9384-L9470`
**Tablas:** `PLZAS`, `CRTFCDOS`, `FCHAS_PGO`
**Se implementa en:** `PRC_CALCULAR_FECHA_PERIODO`, `PRC_INSERTAR_CERTIFICADO`, `PRC_CREAR_CERTIFICADO`
**Preguntas abiertas:** D-01: RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden der; D-02: RN-NEW-16: TRAER_FECHA crea el certificado (INSERTAR_CERTIFICADO) durante la consulta de f; D-17: Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA

### RN-045 · No se permite trabajar en la solicitud sin haber digitado su número

`precondicion` · `adaptada` · confianza alta · F2

**Descripción:** Al entrar al bloque SES sin número de solicitud se lleva el cursor a SOLICITUD y se muestra error que levanta FORM_TRIGGER_FAILURE.
**En la API:** p_solicitud es obligatorio. Si es nulo se rechaza con 'Digite el número de la solicitud.'
**Por qué se clasificó así:** Precondición de entrada que en la forma era mover el cursor.

**Condición en la forma:**
```sql
:SOLICITUD IS NULL
```

**Mensaje al usuario:** Digite el número de la solicitud. 
**Origen en la forma:** WHEN-NEW-BLOCK-INSTANCE (SES) · `fmt:L2358-L2363; doc:L1335-L1386`
**Se implementa en:** `PRC_VALIDAR_ENTRADA_BASICA`

### RN-044 · Sin novedad escogida se rechaza la solicitud; con novedad se despliegan sus datos

`precondicion` · `adaptada` · confianza alta · F2

**Descripción:** En KEY-NEXT-ITEM de SLC.SOLICITUD, si no se escogió novedad se muestra error (levanta). Si la hay, para novedad 06 guarda GLOBAL.SOLICITUD := :SOLICITUD (Mantis 14963), pone CHK_IVA = 'N' oculto y ejecuta DESPLEGAR_DATOS.
**En la API:** El tipo de novedad es obligatorio (lo determina la operación invocada o un parámetro). Si falta se rechaza con 'Ingrese la novedad que desea realizar'. Cuando la novedad es cesión (06) se conserva el número de solicitud para la operación.
**Por qué se clasificó así:** En la forma se elegía en un radio; GLOBAL.SOLICITUD pasa a parámetro.

**Condición en la forma:**
```sql
:NOVEDADES IS NULL
```

**Mensaje al usuario:** Ingrese la novedad que desea realizar
**Origen en la forma:** KEY-NEXT-ITEM (SLC.SOLICITUD) · `fmt:L3294-L3306; doc:L484-L578`
**Se implementa en:** `PRC_VALIDAR_ENTRADA_BASICA`

### RN-004 · No se permiten novedades en pólizas del NIT de Aseguradora El Libertador

`precondicion` · `directa` · confianza alta · F2

**Descripción:** Mantis 75660 (GGM 11/06/2019): si la póliza de la solicitud pertenece al NIT 860005412 (Aseguradora El Libertador) no se permite ninguna novedad; error que levanta. La constante 860005412 está embebida en el código.
**Por qué se clasificó así:** NIT 860005412 embebido: debe ser parámetro configurable.

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_PRS_NMRO_IDNTFCCION = 860005412; NVL(EXISTE_POL,0) > 0
```

**Mensaje al usuario:** No puede registrar ninguna novedad, la póliza '||:SES_NMRO_PLZA||'  no se puede utilizar, Verifique.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NOVEDAD`
**Preguntas abiertas:** D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametr

### RN-002 · Una póliza individual no admite novedades, aunque esta rama nunca se alcanza

`precondicion` · `directa` · confianza alta · F2

**Descripción:** Si TIPO_POLIZA = 'I' se muestra error que levanta. Como la consulta anterior filtra POL_TPOPLZA = 'C', TIPO_POLIZA nunca llega a ser 'I' en la práctica (solo queda nulo si no se encuentra la póliza); la rama es inalcanzable.
**Por qué se clasificó así:** Rama inalcanzable en la forma porque la consulta filtra POL_TPOPLZA = 'C'; la persona decide si se replica.

**Condición en la forma:**
```sql
TIPO_POLIZA = 'I'
```

**Mensaje al usuario:** La póliza de la solicitud dada es Individual no puede grabar la novedad.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NOVEDAD`
**Preguntas abiertas:** D-04: RN-002 es inalcanzable en la forma (la consulta filtra tipo 'C').

### RN-003 · Las pólizas de cumplimiento (garantía 820) no admiten novedades

`precondicion` · `directa` · confianza alta · F2

**Descripción:** Si el tipo de riesgo de la póliza es 'CUM' (Garantía 820) se muestra error que levanta.
**Por qué se clasificó así:** Rechazo si el tipo de riesgo es 'CUM' (Garantía 820).

**Condición en la forma:**
```sql
TIPO_RIESGO = 'CUM' (PLZAS.POL_TPORSGO)
```

**Mensaje al usuario:** La póliza de la solicitud dada es de Garantía 820 no puede grabar la novedad.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NOVEDAD`

## F3 (32)

### RN-NEW-12 · Los valores del amparo se cargan de los vigentes, los históricos o los conceptos del amparo

`calculo` · `adaptada` · confianza alta · F3, F6, F9

**Descripción:** Carga del bloque RAV: lee los valores vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO) del amparo; si no hay, los últimos históricos (RSGOS_RCBOS_AVLOR por MAX(RAV_FCHA_MDFCCION)); si no hay, los conceptos del amparo (VLRES_AMPRO_PRDCTO con VPR_TPO_VLOR = 'S' y VPR_VLOR_BASE != VPR_CDGO). En vigentes RVL_VLOR = valor y FECHA_NVDAD = fecha de TRAER_FECHA; en el resto RVL_VLOR = 0. Con amparo '01' sin datos: primer registro NUEVO_VALOR = GLOBAL.CANON y el siguiente GLOBAL.CUOTA.
**En la API:** Para cada concepto de valor del amparo: valor vigente (RSGOS_VGNTES_AVLOR); si no hay, el último histórico (RSGOS_RCBOS_AVLOR); si no, los conceptos del amparo con valor 0. Con amparo '01' sin datos, el nuevo valor del primer concepto es el canon y el del segundo la cuota, recibidos como parámetros en lugar de GLOBAL.CANON/CUOTA.
**Por qué se clasificó así:** GLOBAL.CANON y GLOBAL.CUOTA pasan a parámetros de entrada.

**Condición en la forma:**
```sql
cursores VALORES / VALORES_ANTERIORES / CONCEPTOS; :RVL_VLOR := 0; :NUEVO_VALOR := :GLOBAL.CANON (1.er registro), :GLOBAL.CUOTA (2.º) cuando :AMP.APR_CDGO_AMPRO = '01'; :FECHA_NVDAD := FECHA
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L484-L578`
**Tablas:** `RSGOS_VGNTES_AVLOR`, `RSGOS_RCBOS_AVLOR`, `VLRES_PRDCTO`, `VLRES_AMPRO_PRDCTO`
**Se implementa en:** `PRC_CARGAR_VALORES_VIGENTES`, `PRC_ASIGNAR_CANON_CUOTA`, `PRC_ORQUESTAR_CONSULTA_VALORES`

### RN-NEW-13 · El valor asegurado nuevo se calcula por prima salvo que el amparo permita modificarlo

`calculo` · `directa` · confianza alta · F3

**Descripción:** Para amparos que no son '01' sin valores previos: si APR_MDFCA_VLRES = 'S' NUEVO_VALOR := 0 y queda editable; si no, el valor se calcula con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(ramo, amparo, identificación de la póliza, solicitud, concepto) y NUEVO_VALOR queda deshabilitado (error de la llamada: SQLERRM que levanta).
**Por qué se clasificó así:** Valor calculado con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA cuando el amparo no modifica valores.

**Condición en la forma:**
```sql
NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> :NUEVO_VALOR := 0 ELSE PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA); :NUEVO_VALOR := V_VALOR_ASEGURADO; SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE)
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Se implementa en:** `PRC_CALCULAR_VALOR_PRIMA`, `PRC_VALIDAR_VALOR_EDITABLE`, `PRC_ORQUESTAR_CONSULTA_VALORES`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P

### RN-NEW-14 · En cláusula penal el valor asegurado se calcula y se habilita el IVA para destino comercial

`calculo` · `directa` · confianza alta · F3

**Descripción:** GD527-2 Cláusula Penal (amparo 13): recorre RAV; si SES_DSTNO_INMBLE = 'C' y novedad 01 muestra y habilita CHK_IVA; calcula NUEVO_VALOR con PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(amparo, destino, CHK_IVA, solicitud, ramo) y lo deshabilita. V_MENSAJE de la llamada no se usa.
**Por qué se clasificó así:** Cláusula penal (amparo 13): CHK_IVA es parámetro de entrada; el resultado de PRC_CALC_VLOR_ASGDO_CLSLA_PENL es el valor asegurado.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '13' -> PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(...); :NUEVO_VALOR := V_VALOR_ASEGURADO; SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE); IF :SES_DSTNO_INMBLE = 'C' AND :NOVEDADES = '01' THEN CHK_IVA VISIBLE/ENABLED TRUE
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L628-L700`
**Se implementa en:** `PRC_CALCULAR_VALOR_CLAUSULA_PENAL`, `PRC_ORQUESTAR_CONSULTA_VALORES`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P

### RN-NEW-23 · Con la póliza no vigente solo se permite la cesión y se rechazan las demás novedades

`precondicion` · `directa` · confianza alta · F3, F4, F5, F6, F7, F9, F10, F11, F12, F13, F8

**Descripción:** Si la póliza no está vigente ('V') solo se permite la novedad de cesión (06), que abre PAGE_4 con ANT_AGENCIA = póliza actual, y las demás novedades se rechazan con error que levanta.
**Por qué se clasificó así:** Póliza no vigente: solo se permite cesión (06); la ventana PAGE_4 se descarta.

**Condición en la forma:**
```sql
:ESTADO_POLIZA != 'V' AND :NOVEDADES != :GLOBAL.NOVEDAD_CESION
```

**Mensaje al usuario:** La póliza de la solicitud no está vigente, no se permite hacer ninguna novedad
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_NOVEDAD`

### RN-NEW-24 · Los amparos 02 y 03 no admiten novedades y los de límite de tiempo rechazan algunas

`precondicion` · `directa` · confianza alta · F3, F6, F5, F9, F8, F7, F10, F11, F12, F13

**Descripción:** Los amparos '02' y '03' no admiten ninguna novedad en HACER_COMMIT (ingreso, aumento, cambio, devolución, cesión, reingreso, modificación, 10, 15, 17). Para los amparos con APR_LMTCION_TPO = 'S' se rechazan además las novedades 04, 05, 03, 10, 15 y 17 (la devolución 09 y la cesión 06 tienen esa validación comentada o ausente; ingreso, retiro y cambio no la tienen).
**Por qué se clasificó así:** Amparos 02 y 03 sin novedades; amparos con APR_LMTCION_TPO = 'S' rechazan 04, 05, 03, 10, 15, 17.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO IN ('02','03') | :AMP.APR_LMTCION_TPO = 'S' (novedades 04,05,03,10,15,17)
```

**Mensaje al usuario:** Opción no habilitada. Contactar para definición a Gerencia Técnica. | Este tipo de novedad no está permitido para el amparo .
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Tablas:** `AMPROS_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_AMPARO_NOVEDAD`

### RN-NEW-25 · El ingreso solo se hace desde Operación y se bloquea si el retiro es del mismo período

`precondicion` · `adaptada` · confianza alta · F3

**Descripción:** Ingreso (01) solo desde el módulo '2' (Operación). Si existe retiro previo (:REN_FCHA_NVDAD no nulo): en la misma póliza y mismo período (MMYYYY de PERIODO_RETIRO = GLOBAL.PERIODO) se rechaza con error que levanta; en otro caso se pregunta si desea continuar. Con 'Sí' (o sin retiro previo) ejecuta PRC_VALIDA_FECHA e INGRESO_SEGURO.
**En la API:** Ingreso solo desde módulo '2'. Si hay retiro previo en la misma póliza y período se rechaza ('Esta ingresando de nuevo una solicitud ya retirada...'); si es otro período se exige el parámetro p_confirma_reingreso_retirada = 'S'; si no, se rechaza.
**Por qué se clasificó así:** La pregunta Sí/No pasa a parámetro de confirmación.

**Condición en la forma:**
```sql
:PARAMETER.P_CODIGO_MODULO = '2' | :REN_FCHA_NVDAD IS NOT NULL AND :POLIZA_RETIRO = :SES_NMRO_PLZA AND TO_CHAR(:PERIODO_RETIRO,'MMYYYY') = :GLOBAL.PERIODO
```

**Mensaje al usuario:** El ingreso al seguro debe hacerse desde el módulo de Operación. | Esta ingresando de nuevo una solicitud ya retirada. Borre la novedad de retiro y proceda a ingresarla al seguro | Está intentando ingresar una solicitud ya retirada. Desea Continuar ?
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Se implementa en:** `PRC_VALIDAR_MODULO`, `PRC_VALIDAR_REINGRESO_RETIRADA`, `PRC_VALIDAR_INGRESO`

### RN-015 · Una solicitud ya asegurada por un amparo no puede ingresar de nuevo por ese amparo

`precondicion` · `directa` · confianza media · F3

**Descripción:** VALIDAR_SEGURO consulta RSGOS_VGNTES_AMPRO por solicitud y amparo; si ya existe muestra error que levanta (solicitud ya asegurada por ese amparo). En el código solo se invoca desde INGRESO_SEGURO (si el concepto no es '02'), no desde el reingreso: valida lo contrario de lo que indica el catálogo ('debe estar retirado').
**Por qué se clasificó así:** H: valida que ya esté asegurado solo en el ingreso, no en el reingreso como decía el catálogo.

**Condición en la forma:**
```sql
SELECT RVA_NMRO_ITEM FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = SOLICITUD AND RVA_CDGO_AMPRO = CONCEPTO -> encontrado
```

**Mensaje al usuario:** LA SOLICITUD SE ENCUENTRA ASEGURADA POR EL AMPÁRO : '||CONCEPTO ||'  VERIFIQUE LA NOVEDAD
**Origen en la forma:** VALIDAR_SEGURO · `fmt:L11934-L11952; doc:L764-L789`
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Se implementa en:** `PRC_VALIDAR_AMPARO_YA_ASEGURADO`

### RN-007 · No se ingresa la cuota de administración si la solicitud ya la tiene asegurada

`precondicion` · `directa` · confianza alta · F3

**Descripción:** PRC_VALIDA_FECHA (Mantis 55289): si la solicitud ya tiene seguro (TIENE_SEGURO = 'S'), amparo '01' y se está ingresando concepto '02' con TIENE_CUOTA = 'S', se bloquea con error que levanta. El bucle solo avanza por registros de concepto '02' del amparo '01'.
**Por qué se clasificó así:** Cuota de administración ya asegurada (Mantis 55289).

**Condición en la forma:**
```sql
:TIENE_SEGURO = 'S' AND :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '02' AND :TIENE_CUOTA = 'S'
```

**Mensaje al usuario:** La cuota de Admon esta asegurada en la Solicitud. Por favor verifique  
**Origen en la forma:** PRC_VALIDA_FECHA · `fmt:L13693-L13718; doc:L628-L700`
**Se implementa en:** `PRC_VALIDAR_CUOTA_ASEGURADA`

### RN-NEW-36 · El ingreso solo procede con fecha de máximo doce meses atrás y amparos distintos de 02 y 03

`precondicion` · `directa` · confianza media · F3

**Descripción:** INGRESO_SEGURO solo procesa si FECHA_NVDAD >= SYSDATE - 12 meses y el amparo no es '02' ni '03'; si la fecha es más antigua no entra al bloque y termina con 'No se puede ingresar este amparo.'. Primero llama VALIDAR_SEGURO si el concepto del primer registro no es '02'. La fecha de la novedad se guarda con la hora actual: TRUNC(FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE)) (MABO 01/2019).
**Por qué se clasificó así:** Ingreso: fecha >= SYSDATE - 12 meses, amparo distinto de 02 y 03; la fecha se guarda con la hora actual.

**Condición en la forma:**
```sql
:FECHA_NVDAD >= ADD_MONTHS(SYSDATE,-12) AND :AMP.APR_CDGO_AMPRO NOT IN ('02','03')
```

**Mensaje al usuario:** No se puede ingresar este amparo.
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700; doc:L2422-L2493`
**Se implementa en:** `FUN_FECHA_CON_HORA_ACTUAL`, `PRC_VALIDAR_VENTANA_INGRESO`, `PRC_VALIDAR_INGRESO`

### RN-NEW-37 · En el ingreso se omite la cuota en cero y se rechaza el amparo ya asegurado

`precondicion` · `directa` · confianza alta · F3

**Descripción:** En el ingreso, el registro de concepto '02' con NUEVO_VALOR = 0 se omite (no genera novedad). Para amparos distintos de '01' con RVL_VLOR != 0 (ya asegurado en el concepto) se fuerza RECHAZO := 21 antes de validar.
**Por qué se clasificó así:** Omite concepto '02' con valor 0; fuerza rechazo 21 para amparos distintos de '01' ya asegurados.

**Condición en la forma:**
```sql
:RVL_CNCPTO_VLOR = '02' AND :NUEVO_VALOR = 0 -> NULL | :AMP.APR_CDGO_AMPRO != '01' AND :RVL_VLOR != 0 -> rechazo := 21
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809`
**Se implementa en:** `PRC_EJECUTAR_VALIDACION_MANUAL`, `PRC_VALIDAR_VENTANA_INGRESO`, `PRC_VALIDAR_INGRESO`

### RN-006 · Con ingreso, todos los valores nuevos deben tener la misma fecha de novedad

`validacion_campo` · `directa` · confianza alta · F3

**Descripción:** En KEY-COMMIT con NOVEDADES = '01' recorre RAV desde el primer registro; si la fecha de algún registro con NUEVO_VALOR > 0 difiere de la del registro anterior se muestra error que levanta (JRIO 06/06/2019). Compara cada registro con el inmediato anterior, no con el primero. Después ejecuta hacer_commit.
**Por qué se clasificó así:** H: compara cada registro con el inmediato anterior, no con el primero; decisión pendiente de la persona.

**Condición en la forma:**
```sql
V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0
```

**Mensaje al usuario:** Las Fechas de las Novedades No Pueden Ser Diferentes.
**Origen en la forma:** KEY-COMMIT · `fmt:L83-L125; doc:L628-L700`
**Se implementa en:** `PRC_VALIDAR_FECHAS_IGUALES`
**Preguntas abiertas:** D-08: RN-006 compara cada fecha con la del registro anterior (no con la primera).

### RN-NEW-19 · El tipo de inmueble debe corresponder al destino antes de guardar

`validacion_campo` · `directa` · confianza alta · F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13

**Descripción:** HACER_COMMIT (invocado por KEY-COMMIT) exige que el tipo de inmueble pertenezca al destino: cuenta filas de V_TIPO_INMUEBLE con VALOR = destino (SES_DSTNO_INMBLE); si es 0, error que levanta (Mantis 70747, 14/12/2018). La consulta no usa SES_TPO_INMBLE, solo el destino.
**Por qué se clasificó así:** H: solo consulta por destino, no usa el tipo de inmueble; decisión pendiente de la persona.

**Condición en la forma:**
```sql
SELECT COUNT(9) FROM V_TIPO_INMUEBLE WHERE VALOR = :SES_DSTNO_INMBLE; V_VALTPINM = 0
```

**Mensaje al usuario:** Error: El Tipo de Inmueble No Pertenece al Destino del Inmueble.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Tablas:** `V_TIPO_INMUEBLE`
**Se implementa en:** `PRC_VALIDAR_TIPO_INMUEBLE`
**Preguntas abiertas:** D-09: RN-NEW-19 solo consulta por destino y no usa el tipo de inmueble.

### RN-NEW-20 · El amparo 11 de un inmueble comercial exige área mayor que cero salvo en novedad 02

`validacion_campo` · `directa` · confianza alta · F3, F4, F5, F6, F7, F8, F9, F10, F11, F12, F13

**Descripción:** Para el amparo '11' con destino Comercial ('C') y novedad distinta de '02', se exige metraje: debe haber área mayor que cero en SES.DI_AREA, DRC.DI_AREA o DRC2.DI_AREA (las tres nulas o cero provocan error que levanta).
**Por qué se clasificó así:** Metraje obligatorio para amparo '11' con destino 'C'. Los tres DI_AREA pasan a un solo parámetro de área.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '11' AND :SES.SES_DSTNO_INMBLE = 'C' AND NVL(:SES.DI_AREA,0) = 0 AND NVL(:DRC.DI_AREA,0) = 0 AND NVL(:DRC2.DI_AREA,0) = 0 AND :NOVEDADES <> '02'
```

**Mensaje al usuario:** Error: El Ingreso de este Amparo debe contener un Metraje.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Se implementa en:** `PRC_VALIDAR_METRAJE_AMPARO_11`

### RN-NEW-22 · Con póliza vigente y novedad distinta de retiro se rechaza al arrendatario restringido

`seguridad` · `directa` · confianza alta · F3, F5, F6, F7, F9, F10, F11, F12, F13

**Descripción:** Si la póliza está vigente ('V') y la novedad no es retiro, consulta PK_TERCEROS.CLIENTE_RESTRINGIDO con tipo y número de identificación del arrendatario, módulo y novedad. Resultado '1' es error que levanta; '2' es error sin levantar. Una excepción de la consulta se muestra con SQLERRM y levanta. El bloque previo que solo avisaba fue puesto en comentario por MABO el 20/02/2019 (COI 15006).
**Por qué se clasificó así:** Cliente restringido: resultado '1' rechaza, '2' rechaza sin levantar (decisión de la persona). Constante 'S' embebida.

**Condición en la forma:**
```sql
:ESTADO_POLIZA = 'V' AND :NOVEDADES != :GLOBAL.NOVEDAD_RETIRO -> PK_TERCEROS.CLIENTE_RESTRINGIDO(:SES.TIPO_IDEN,:SES.NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,:NOVEDADES,'S'); ESTA = '1' | ESTA = '2'
```

**Mensaje al usuario:** (mensaje devuelto por PK_TERCEROS.CLIENTE_RESTRINGIDO)
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Se implementa en:** `PRC_VALIDAR_CLIENTE_RESTRINGIDO`
**Decisiones del aprobador:** DA-08: cliente restringido (D-08)

### RN-NEW-33 · El concepto de valor debe existir para el ramo y el concepto 04 toma el valor de renta

`validacion_campo` · `directa` · confianza alta · F3

**Descripción:** RAV.POST-QUERY y POST-TEXT-ITEM de RVL_CNCPTO_VLOR resuelven la descripción del concepto en VLRES_PRDCTO (ramo y código); si no existe, error que levanta. Con concepto '04' el NUEVO_VALOR se toma de GLOBAL.VALOR_RYR.
**Por qué se clasificó así:** El concepto debe existir en VLRES_PRDCTO; el concepto '04' toma el valor de GLOBAL.VALOR_RYR (pasa a parámetro).

**Condición en la forma:**
```sql
SELECT VPR_DSCRPCION FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND VPR_CDGO = :RVL_CNCPTO_VLOR -> NO_DATA_FOUND | :RAV.RVL_CNCPTO_VLOR = '04' -> :RAV.NUEVO_VALOR := :GLOBAL.VALOR_RYR
```

**Mensaje al usuario:** El concepto ingresado no se encuentra creado.
**Origen en la forma:** POST-QUERY (RAV) | POST-TEXT-ITEM (RAV.RVL_CNCPTO_VLOR) · `fmt:L1512-L1525; fmt:L1550-L1594`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_CONCEPTOS`, `PRC_ASIGNAR_VALOR_RYR`

### RN-NEW-18 · Con ingreso de solo la cuota se trata como aumento y se ajusta el contador

`calculo` · `directa` · confianza alta · F3

**Descripción:** MABO 01/2019 (9614): con NOVEDADES = '01' cuenta los registros RAV (v_contador) y los de concepto 02 (GLOBAL.CONTADOR). Si no hay exactamente un registro y ese es la cuota, GLOBAL.CONTADOR := 0. Cuando vale 1, INGRESO_SEGURO cambia GLOBAL.NOVEDAD_INGRESO a '04' para tratar la cuota sola como aumento. La comparación v_rvl = 02 compara un VARCHAR2 con el número 2.
**Por qué se clasificó así:** H: v_rvl = 02 compara VARCHAR2 con número. GLOBAL.CONTADOR pasa a valor calculado.

**Condición en la forma:**
```sql
v_contador <> 1 OR :GLOBAL.CONTADOR <> 1 -> :GLOBAL.CONTADOR := 0; (v_rvl = 02 incrementa GLOBAL.CONTADOR)
```

**Origen en la forma:** KEY-COMMIT | WHEN-BUTTON-PRESSED (CONTROL.REGISTRO) · `fmt:L83-L125; fmt:L549-L589; doc:L2422-L2493`
**Se implementa en:** `PRC_DETERMINAR_CUOTA_SOLA`

### RN-NEW-34 · Los valores de canon y renta digitados se guardan para validar los demás conceptos

`calculo` · `adaptada` · confianza alta · F3

**Descripción:** POST-RECORD de RAV: con concepto '03' guarda NUEVO_VALOR en GLOBAL.VALOR_RYR; con concepto '01' guarda la fecha de novedad en GLOBAL.fecha_canon (yyyymmdd). WHEN-CREATE-RECORD asigna FECHA_NVDAD := GLOBAL.FECHA si está nula. RVL_VLOR WHEN-VALIDATE copia RVL_VLOR a NUEVO_VALOR cuando RVL_VLOR != 0.
**En la API:** Los valores de los conceptos '03' (valor RYR) y la fecha del concepto '01' (canon) del mismo envío se conservan como valores calculados dentro del paquete para validar los demás conceptos, en vez de GLOBAL.VALOR_RYR y GLOBAL.fecha_canon.
**Por qué se clasificó así:** Estado de pantalla (GLOBAL) a valor calculado.

**Condición en la forma:**
```sql
:RAV.RVL_CNCPTO_VLOR = '03' -> :GLOBAL.VALOR_RYR := :RAV.NUEVO_VALOR; = '01' -> :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd'); :RAV.RVL_VLOR != 0 -> :NUEVO_VALOR := :RVL_VLOR
```

**Origen en la forma:** POST-RECORD (RAV) | WHEN-CREATE-RECORD (RAV) | WHEN-VALIDATE-ITEM (RAV.RVL_VLOR) · `fmt:L1499-L1508; fmt:L1491-L1495; fmt:L1623-L1628`
**Se implementa en:** `PRC_CALCULAR_ANCLAS_CANON`, `PRC_ASIGNAR_VALOR_RYR`

### RN-008 · Un inmueble de destino comercial toma tipo de aumento, porcentaje e IVA de parámetros

`calculo` · `directa` · confianza alta · F3

**Descripción:** Para destino Comercial ('C') al crear DATOS_CONTRATOS se leen de PRMTROS (PAR_CDGO = '2', PAR_MDLO = '2', sucursal y compañía del parámetro): PAR_VLOR1 = '21' tipo de aumento (PAR_VLOR2, por defecto 7), '22' porcentaje (PAR_VLOR2, por defecto 20) y '23' IVA comercial (PAR_RFRNCIA, por defecto 'S'). Para otros destinos los tres valores van en NULL.
**Por qué se clasificó así:** Parámetros comerciales de PRMTROS (21, 22, 23) con valores por defecto 7, 20 y 'S'.

**Condición en la forma:**
```sql
:SES_DSTNO_INMBLE = 'C' -> V_TIPO_AUMENTO := PAR_VLOR2 (PAR_VLOR1='21') o 7; V_PORCENTAJE := PAR_VLOR2 (PAR_VLOR1='22') o 20; V_IVA_COMERCIAL := PAR_RFRNCIA (PAR_VLOR1='23') o 'S'
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700`
**Tablas:** `PRMTROS`
**Se implementa en:** `PRC_CARGAR_PARAMETROS_COMERCIALES`, `PRC_CREAR_DATOS_CONTRATO`

### RN-NEW-49 · Cualquier cambio en los datos de dirección marca que debe actualizarse la dirección existente

`estado` · `adaptada` · confianza alta · F3, F5, F9

**Descripción:** POST-CHANGE de SES.DIV_PLTCA, SES_DRCCION, ESTRTO y DI_AREA marcan GLOBAL.UPD_DIR := '1', que indica a INGRESO_SEGURO que debe actualizar la dirección si ya existe (DUP_VAL_ON_INDEX). PRE-TEXT-ITEM de SES_DRCCION guarda la dirección original en DIRECCION2 para comparar. WHEN-VALIDATE-ITEM de SES_DSTNO_INMBLE y SES_TPO_INMBLE resuelve el significado del dominio.
**En la API:** Si algún dato de dirección (ciudad, dirección, estrato, área) cambia respecto al registro existente, se actualiza la dirección 'R' ya existente; si no cambió, no se actualiza. Sustituye a GLOBAL.UPD_DIR y DIRECCION2.
**Por qué se clasificó así:** Estado de pantalla (banderas) pasa a comparación calculada.

**Condición en la forma:**
```sql
:GLOBAL.UPD_DIR := '1'; :DIRECCION2 := :SES_DRCCION
```

**Origen en la forma:** POST-CHANGE (SES.DIV_PLTCA) | POST-CHANGE (SES.SES_DRCCION) | POST-CHANGE (SES.ESTRTO) | POST-CHANGE (SES.DI_AREA) | PRE-TEXT-ITEM (SES.SES_DRCCION) | WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE) | WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE) · `fmt:L2917-L2924; fmt:L3070-L3076; fmt:L3097-L3103; fmt:L3121-L3127; fmt:L2947-L2949; fmt:L2768-L2785; fmt:L2838-L2856`
**Se implementa en:** `PRC_DETECTAR_CAMBIO_DIRECCION`, `PRC_ACTUALIZAR_DIRECCION_RIESGO`, `PRC_UPSERT_DIRECCION_RIESGO`

### RN-NEW-41 · Si la póliza no tiene certificado se crea uno nuevo con numeración de extractos

`calculo` · `directa` · confianza alta · F3

**Descripción:** Certificado de la póliza en ingreso: si BUSCAR_CERTIFICADO devuelve nulo o 0 toma CER_SEQ.NEXTVAL, exige que exista numeración en CNSCTVOS_EXTRCTOS (CSE_NMRO_EXTRCTO; si no, MENSAJE de error y RETURN), inserta en CRTFCDOS una fila copiada de PLZAS y actualiza PLZAS.POL_NMRO_CRTFCDO. Patrón repetido tres veces (apéndice C.3). Valores fijos: 30 días, '1', 'I', '00', porcentajes 100 y 100, fecha desde el primer día del GLOBAL.PERIODO y hasta el último.
**Por qué se clasificó así:** Creación del certificado (patrón repetido 3 veces). Valores fijos (30 días, '1', 'I', '00', 100 y 100) deben ser configurables.

**Condición en la forma:**
```sql
CERTIFICADO IS NULL OR CERTIFICADO = 0 -> CER_SEQ.NEXTVAL; SELECT CSE_NMRO_EXTRCTO FROM CNSCTVOS_EXTRCTOS; INSERT INTO CRTFCDOS SELECT ... FROM PLZAS; UPDATE PLZAS SET POL_NMRO_CRTFCDO = CERTIFICADO
```

**Mensaje al usuario:** NO EXISTE NUMERACION PARA LOS EXTRACTOS | ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS | Error al insertar el certificado de la póliza 
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L2422-L2493`
**Tablas:** `CRTFCDOS`, `PLZAS`, `CNSCTVOS_EXTRCTOS`
**Se implementa en:** `PRC_OBTENER_NUMERACION_EXTRACTO`, `PRC_INSERTAR_CERTIFICADO`, `PRC_CREAR_CERTIFICADO`, `PRC_BUSCAR_CERTIFICADO`
**Preguntas abiertas:** D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametr

### RN-NEW-44 · La cuota de administración reemplaza el rastro de novedad previo con la misma fecha

`persistencia` · `directa` · confianza alta · F3

**Descripción:** Para el concepto '02' (cuota de administración) sin mensaje: busca el certificado, hace DELETE de NVDDES_CTA del amparo/solicitud/póliza/clase/ramo con tipo '01' y misma fecha (Mantis 76421, GGM 20/08/2019) e inserta el rastro. Si el INSERT da DUP_VAL_ON_INDEX actualiza NVC_FCHA_ACTLZCION y NVC_USRIO (MABO 03/01/2019). El tipo guardado es GLOBAL.NOVEDAD_INGRESO (puede ser '04').
**Por qué se clasificó así:** Rastro de la cuota en NVDDES_CTA con borrado y reinserción (Mantis 76421).

**Condición en la forma:**
```sql
DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD ...; INSERT INTO NVDDES_CTA (NVC_CDGO_AMPRO, NVC_NMRO_ITEM, NVC_NMRO_PLZA, NVC_CLSE_PLZA, NVC_RAM_CDGO, NVC_TPO_NVDAD, NVC_FCHA_NVDAD, NVC_NMRO_CRTFCDO, NVC_USRIO, NVC_FCHA_ACTLZCION)
```

**Mensaje al usuario:** Error actualizando la novedad de ingreso de cuota. 
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L2422-L2493`
**Tablas:** `NVDDES_CTA`
**Se implementa en:** `PRC_GUARDAR_RASTRO_CUOTA_INGRESO`

### RN-NEW-45 · Al terminar se actualizan destino y tipo del inmueble de la solicitud si cambiaron

`persistencia` · `directa` · confianza alta · F3

**Descripción:** Sin mensaje, después del bucle: si GLOBAL.DESTINO != SES_DSTNO_INMBLE actualiza SLCTDES_ESTDIOS.SES_DSTNO_INMBLE; si GLOBAL.TIPO != SES_TPO_INMBLE actualiza SES_TPO_INMBLE (WHERE SES_NMRO = :SOLICITUD). Si no actualiza fila, error que levanta.
**Por qué se clasificó así:** Actualiza destino y tipo de inmueble en SLCTDES_ESTDIOS; GLOBAL.DESTINO/TIPO pasan a valores calculados.

**Condición en la forma:**
```sql
UPDATE SLCTDES_ESTDIOS SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE WHERE SES_NMRO = :SOLICITUD (si :GLOBAL.DESTINO != :SES_DSTNO_INMBLE); UPDATE SLCTDES_ESTDIOS SET SES_TPO_INMBLE = :SES_TPO_INMBLE WHERE SES_NMRO = :SOLICITUD (si :GLOBAL.TIPO != :SES_TPO_INMBLE)
```

**Mensaje al usuario:** Error en la actualización del destino del inmueble. | Error en la actualización del tipo del inmueble.
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_DESTINO_TIPO`

### RN-NEW-46 · La dirección de riesgo se inserta con la ciudad principal y se actualiza si ya existe

`persistencia` · `directa` · confianza alta · F3

**Descripción:** Obtiene la ciudad principal de PRMTROS (PAR_MDLO '6', PAR_CDGO '3', sucursal y compañía del parámetro; si falla error que levanta) y luego INSERT INTO DIRECCIONES con tipo 'R'; con DUP_VAL_ON_INDEX actualiza solo si GLOBAL.UPD_DIR = '1'. COD_CODAZZI no se usa después.
**Por qué se clasificó así:** Inserción de dirección 'R'; usuario P_CODIGO_USUARIO y parámetros de PRMTROS (modulo '6', código '3') deben ser configurables.

**Condición en la forma:**
```sql
INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA); DUP_VAL_ON_INDEX AND :GLOBAL.UPD_DIR = '1' -> UPDATE DIRECCIONES SET DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R'
```

**Mensaje al usuario:** No Se Encontro el Parametro de Ciudad Principal | No insertó la dirección de riesgo
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700`
**Tablas:** `DIRECCIONES`, `PRMTROS`
**Se implementa en:** `PRC_CARGAR_CIUDAD_PRINCIPAL`, `PRC_ACTUALIZAR_DIRECCION_RIESGO`, `PRC_INSERTAR_DIRECCION_RIESGO`, `PRC_UPSERT_DIRECCION_RIESGO`
**Preguntas abiertas:** D-23: RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultad

### RN-NEW-47 · Al ingresar el amparo básico sin datos de contrato se crean por cada concepto vigente

`persistencia` · `directa` · confianza alta · F3

**Descripción:** Registra la novedad ejecutando PRC_GRABA_NOVEDAD(GLOBAL.NOVEDAD_INGRESO) y, para el amparo '01', si no existe fila en DATOS_CONTRATOS para la solicitud, crea los datos del contrato por cada concepto de RSGOS_VGNTES_AVLOR del amparo '01' con PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO (hace COMMIT por concepto). Informa 'La solicitud fue ingresada con exito' (amparo 13) o 'Amparo ingresado al Seguro.' al procesar el concepto '01'. Cualquier error: 'Error grabando la novedad.  '||sqlerrm.
**Por qué se clasificó así:** PRC_GRABA_NOVEDAD y creación de DATOS_CONTRATOS por concepto con CREAR_DATOS_CONTRATO.

**Condición en la forma:**
```sql
PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_INGRESO); :AMP.APR_CDGO_AMPRO = '01' AND (SELECT COUNT(8) FROM DATOS_CONTRATOS WHERE SOLICITUD = :SOLICITUD) = 0 -> PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(...)
```

**Mensaje al usuario:** La solicitud fue ingresada con exito | Amparo ingresado al Seguro. | ERROR INSERTANDO LOS DATOS DEL CONTRATO..
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700`
**Tablas:** `DATOS_CONTRATOS`, `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_CREAR_DATOS_CONTRATO`, `PRC_PERSISTIR_INGRESO`

### RN-NEW-48 · Al validar una dirección distinta de la original se actualiza o inserta la dirección de riesgo

`persistencia` · `adaptada` · confianza alta · F3

**Descripción:** Al validar SES_DRCCION (con amparo '01' u '11' y dirección distinta de DIRECCION2) se hace DML inmediato: si existe DIRECCIONES 'R' hace UPDATE (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) y si no la inserta con usuario y SYSDATE. También consulta SCRSL.SUC_DIV_CDGO (ciudad principal; si falla error que levanta; el resultado no se usa). Solo se ejecuta si la dirección no falló la estandarización.
**En la API:** En ingreso con amparo '01' u '11', si la dirección enviada difiere de la existente se actualiza la dirección 'R' (DI_DIRECCION, DI_DIVPOL_CODIGO, DI_ESTRTO, DI_AREA) o se inserta si no existe, junto con las validaciones de R-G1-086 a 089. El DML ocurre en la validación de un campo en la forma; en la API ocurre al persistir.
**Por qué se clasificó así:** DML dentro de WHEN-VALIDATE-ITEM; se traslada a la fase de persistencia. Se solapa con R-G1-081. La consulta de SCRSL no se usa.

**Condición en la forma:**
```sql
:DIRECCION2 != :SES_DRCCION AND :AMP.APR_CDGO_AMPRO IN ('01','11') -> UPDATE DIRECCIONES ... WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R' | INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA)
```

**Mensaje al usuario:** No Se Encontro el Parametro de Ciudad Principal | No actualizó la dirección de riesgo | No insertó la dirección de riesgo
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_DRCCION) · `fmt:L2953-L3037`
**Tablas:** `DIRECCIONES`, `SCRSL`
**Se implementa en:** `PRC_CARGAR_CIUDAD_PRINCIPAL`, `PRC_ACTUALIZAR_DIRECCION_RIESGO`, `PRC_INSERTAR_DIRECCION_RIESGO`, `PRC_UPSERT_DIRECCION_RIESGO`
**Preguntas abiertas:** D-23: RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultad

### RN-NEW-50 · Las novedades de ingreso o reactivación registran una fila por cada valor nuevo mayor a cero

`persistencia` · `directa` · confianza alta · F3

**Descripción:** PRC_GRABA_NOVEDAD con novedad '01' o '05': recorre RAV desde el primer registro e inserta en PD_NOVEDADES_SEGURO una fila por cada registro con NUEVO_VALOR > 0, con SECUENCIA = SEQ_NVDDES_SEGURO.NEXTVAL, póliza = SES_NMRO_PLZA, ESTADO = 'A'. Al terminar navega a SLC y ejecuta NEXT_ITEM.
**Por qué se clasificó así:** PRC_GRABA_NOVEDAD para 01 y 05 (una fila por concepto con NUEVO_VALOR > 0).

**Condición en la forma:**
```sql
INSERT INTO PD_NOVEDADES_SEGURO (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD, FECHA_CREACION, USUARIO_CREACION, ESTADO) VALUES (SEQ_NVDDES_SEGURO.NEXTVAL, :SOLICITUD, :SES_NMRO_PLZA, P_NOVEDAD, :RVL_CNCPTO_VLOR, :NUEVO_VALOR, :FECHA_NVDAD, SYSDATE, :PARAMETER.P_CODIGO_USUARIO, 'A') para :NUEVO_VALOR > 0
```

**Mensaje al usuario:** (SQLERRM como error que levanta)
**Origen en la forma:** PRC_GRABA_NOVEDAD · `fmt:L13723-L13826; doc:L1553-L1582`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO`, `PRC_GRABAR_NOVEDAD`

### RN-NEW-38 · La primera novedad de la solicitud pasa por la validación manual de operación

`integracion` · `directa` · confianza alta · F3

**Descripción:** Para cada registro RAV llama PKG_OPERACION.PRC_VALIDA_MANUAL('N', NOVEDAD_INGRESO, solicitud, póliza, clase, ramo, amparo, fecha, certificado, concepto, valor nuevo, compañía, sucursal, tipo de amparo, RECHAZO, MENSAJE, módulo, usuario, MENSAJE_INF, V_ASEGURADO, 'N', destino, ciudad, 'S', null, null) solo cuando ENTRO = 0 (primer registro). Cualquier excepción se muestra con MENSAJE (que puede estar nulo).
**Por qué se clasificó así:** Llamada a PKG_OPERACION.PRC_VALIDA_MANUAL solo con ENTRO = 0.

**Condición en la forma:**
```sql
ENTRO = 0 -> PKG_OPERACION.PRC_VALIDA_MANUAL(...); RECHAZO IS NOT NULL
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L1500-L1552`
**Se implementa en:** `PRC_EJECUTAR_VALIDACION_MANUAL`, `PRC_VALIDAR_MANUAL_INGRESO`

### RN-NEW-39 · Un rechazo se consulta por código y ramo, y según su tipo bloquea o pide confirmación

`validacion_campo` · `adaptada` · confianza alta · F3, F15

**Descripción:** Manejo del rechazo: se consulta RCHZOS_NVDDES (RCN_TPO_CDGO, RCN_DSCRPCION) por código y ramo; si no existe, error que levanta. Tipo 'E': se muestra error (sin levantar) y MENSAJE := 'ERROR'. Otro tipo: para amparo 13 con rechazo '108' o '109' pide doble confirmación (descripción y '¿Esta seguro que desea continuar?'), MENSAJE := 'CP' si acepta o 'ERROR' y sale; otros rechazos del amparo 13 se muestran como error y salen; para los demás amparos pregunta 'Desea Continuar?' y sale con 'NO DESEA CONTINUAR' si responde no.
**En la API:** Rechazo devuelto por validación manual: se consulta RCHZOS_NVDDES; si no existe el código, se rechaza ('El código arrojado como error no existe.'). Tipo 'E': rechazo con la descripción. Otro tipo: la operación continúa solo si el parámetro de confirmación viene en 'S' (amparo 13 con rechazos 108 y 109 exige doble confirmación); si no, se rechaza con la descripción.
**Por qué se clasificó así:** Alertas Sí/No pasan a parámetros de confirmación.

**Condición en la forma:**
```sql
SELECT RCN_TPO_CDGO, RCN_DSCRPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; TIPO = 'E' | :AMP.APR_CDGO_AMPRO = 13 AND RECHAZO IN ('108','109')
```

**Mensaje al usuario:** El código arrojado como error no existe. Consulte al administrador del sistema. | No se puede realizar el ingreso al seguro. '||DESCRIPCION | ¿Esta seguro que desea continuar? | No se puede realizar el ingreso al seguro. '||DESCRIPCION||' Desea Continuar?
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L1500-L1552`
**Tablas:** `RCHZOS_NVDDES`
**Se implementa en:** `PRC_CONSULTAR_RECHAZO`, `PRC_DECIDIR_RECHAZO`, `PRC_VALIDAR_MANUAL_INGRESO`
**Preguntas abiertas:** D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONT

### RN-NEW-40 · Tras un rechazo no bloqueante el usuario decide si lo registra o continúa la novedad

`integracion` · `adaptada` · confianza alta · F3, F15

**Descripción:** Tras el rechazo no bloqueante pregunta 'Desea Rechazar la novedad? ' (solo si FECHA_NVDAD >= SYSDATE - 12 meses; si no la respuesta N queda con el valor anterior). Si responde Sí busca el certificado con BUSCAR_CERTIFICADO, lo crea si es nulo o 0 y registra el rechazo con INSERTA_RECHAZO(certificado, póliza, clase, ramo, rechazo, 0, '0', solicitud, usuario); si falla, error que levanta. Si responde No y el tipo no es 'E' continúa con PRC_NOVEDADES.
**En la API:** Si hay rechazo no bloqueante y el parámetro p_rechazar_novedad = 'S' (solo con fecha >= SYSDATE - 12 meses) se registra el rechazo con INSERTA_RECHAZO (creando el certificado si no existe) y se devuelve 'RECHAZO'. Si es 'N' y el tipo no es 'E' se ejecuta PRC_NOVEDADES.
**Por qué se clasificó así:** Pregunta 'Desea Rechazar la novedad?' pasa a parámetro.

**Condición en la forma:**
```sql
N = ALERT_BUTTON1 -> BUSCAR_CERTIFICADO; INSERTA_RECHAZO(...); MENSAJE := 'RECHAZO'
```

**Mensaje al usuario:** Desea Rechazar la novedad? | Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.
**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809`
**Se implementa en:** `PRC_REGISTRAR_RECHAZO`
**Preguntas abiertas:** D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONT

### RN-NEW-42 · La novedad se aplica por registro y un mensaje de restringido se trata como aviso

`integracion` · `directa` · confianza alta · F3

**Descripción:** Ejecuta PKG_OPERACION.PRC_NOVEDADES(solicitud, póliza, clase, ramo, sucursal, compañía, FECHA con hora, amparo, concepto, 0, certificado, NUEVO_VALOR, GLOBAL.NOVEDAD_INGRESO, ENTRO, módulo, MENSAJE, usuario, 'NO', 'SI', GLOBAL.PERIODO, NULL, NULL, 'N'). Si GLOBAL.CONTADOR = 1 antes pone GLOBAL.NOVEDAD_INGRESO := '04' (cuota sola como aumento). Un MENSAJE que contenga 'restringido' se trata como informativo y se limpia (apéndice C.7); cualquier otro mensaje es error que levanta. ENTRO = 0 en el primer registro y 1 en los siguientes.
**Por qué se clasificó así:** Integración PKG_OPERACION.PRC_NOVEDADES; GLOBAL.CONTADOR = 1 cambia la novedad a '04'; mensajes con 'restringido' son informativos.

**Condición en la forma:**
```sql
PKG_OPERACION.PRC_NOVEDADES(...); IF :GLOBAL.CONTADOR = 1 THEN :GLOBAL.NOVEDAD_INGRESO := '04'; MENSAJE LIKE '%restringido%' -> informativo
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L1459-L1499; doc:L2422-L2493`
**Se implementa en:** `FUN_ES_MENSAJE_RESTRINGIDO`, `PRC_EVALUAR_MENSAJE_NOVEDADES`, `PRC_LLAMAR_PRC_NOVEDADES`
**Preguntas abiertas:** D-26: RN-NEW-42/54/60: el mensaje de la rutina que contiene 'restringido' es informativo.

### RN-009 · En la cláusula penal sin mensaje se guarda el IVA elegido por el usuario

`precondicion` · `directa` · confianza alta · F3

**Descripción:** Si PRC_NOVEDADES no devolvió mensaje y el amparo es 13 (Cláusula Penal) se guarda el IVA elegido con PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(solicitud, amparo, SLC.CHK_IVA). Se hace en las dos ramas (con y sin rechazo previo).
**Por qué se clasificó así:** Guarda el IVA de cláusula penal (amparo 13) con PRC_GUARDA_IVA_CLSLA_PENL.

**Condición en la forma:**
```sql
MENSAJE IS NULL AND :AMP.APR_CDGO_AMPRO = 13
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809; doc:L628-L700`
**Se implementa en:** `PRC_GUARDAR_IVA_CLAUSULA_PENAL`

### RN-NEW-43 · Cuando hubo rechazo no bloqueante se audita la diferencia de valor sobre el límite permitido

`auditoria` · `directa` · confianza media · F3

**Descripción:** Con ENTRO = 0 después de PRC_NOVEDADES llama insertar_auditoria('RSGOS_VGNTES_NVDDES', fecha, amparo, ramo, solicitud, póliza, GLOBAL.NOVEDAD_INGRESO, ..., 'RIVN_VLOR_DFRNCIA', RVL_VLOR, NUEVO_VALOR, módulo, usuario, SYSDATE, 'Pasa el límite permitido', MENSAJE). Solo ocurre en la rama donde hubo rechazo no bloqueante.
**Por qué se clasificó así:** H: la auditoría registra el tipo de novedad de ingreso; solo en la rama con rechazo no bloqueante.

**Condición en la forma:**
```sql
ENTRO = 0 AND (rama con RECHAZO tipo distinto de 'E')
```

**Origen en la forma:** INGRESO_SEGURO · `fmt:L4073-L4809`
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Se implementa en:** `PRC_AUDITAR_NOVEDAD`, `PRC_PERSISTIR_INGRESO`
**Preguntas abiertas:** D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 c

## F4 (10)

### RN-NEW-21 · Con convenio vigente, el amparo integral no admite aumentos y la cesión no toma sus tasas

`precondicion` · `adaptada` · confianza alta · F4, F6, F9, F8

**Descripción:** Solicitud con convenio vigente: con amparo '08' (Integral) y CONTROL.NOVEDADES = '04' no se permiten aumentos (error que levanta); con novedad '06' solo se informa que la cesión no tomará las tasas del convenio. La consulta de convenio es la misma de DESPLEGAR_DATOS.
**En la API:** Si la solicitud ingresó por convenio vigente: con amparo '08' y novedad 04 se rechaza ('Solicitud Ingresó por Convenio y No Puede Realizar Aumentos de Amparo Integral.'); con novedad 06 se agrega el aviso 'La Cesión a una Nueva Póliza no tomará las Tasas del Convenio.' y la operación continúa.
**Por qué se clasificó así:** Mezcla bloqueo y aviso informativo.

**Condición en la forma:**
```sql
Si_Convenios >= 1 AND :Amp.APR_CDGO_AMPRO = '08' AND :Control.Novedades = '04' | Si_Convenios >= 1 AND :Control.Novedades = '06'
```

**Mensaje al usuario:** Solicitud Ingresó por Convenio y No Puede Realizar Aumentos de Amparo Integral. | Solicitud Ingresó por Convenio.  La Cesión a una Nueva Póliza no tomará las Tasas del Convenio.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540`
**Tablas:** `CNV_RADICACIONES`, `CNV_CONVENIO_PARTICULAR`
**Se implementa en:** `PRC_VALIDAR_CONVENIO_NOVEDAD`

### RN-NEW-26 · El retiro solo se hace desde Operación y borra los vigentes que quedan sin amparo básico

`precondicion` · `directa` · confianza alta · F4

**Descripción:** Retiro (02) solo desde módulo '2'. Ejecuta RETIRO_SEGURO y después cuenta si la solicitud quedó en RSGOS_VGNTES sin amparo básico '01' en RSGOS_VGNTES_AMPRO (Mantis 66956, GGM 29/08/2018); si es así ejecuta VALIDA_RETIRO para borrar los vigentes. La validación PERTENECE_SEGUNDA_FECHA está comentada. Cualquier excepción se muestra con SQLERRM y levanta.
**Por qué se clasificó así:** Retiro solo desde módulo '2'; si queda la solicitud sin amparo básico '01' se borran vigentes (R-G1-101). PERTENECE_SEGUNDA_FECHA comentada.

**Condición en la forma:**
```sql
:PARAMETER.P_CODIGO_MODULO = '2'; SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = RVI_NMRO_ITEM AND RVA_CDGO_AMPRO = '01') > 0
```

**Mensaje al usuario:** El retiro del seguro debe hacerse desde el módulo de Operación.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L701-L719`
**Tablas:** `RSGOS_VGNTES`, `RSGOS_VGNTES_AMPRO`
**Se implementa en:** `PRC_VALIDAR_MODULO`, `PRC_VERIFICAR_SIN_BASICO`, `PRC_ELIMINAR_VIGENTES`, `PRC_ORQUESTAR_RETIRO`

### RN-NEW-53 · Si la solicitud está siniestrada se pregunta si se rechaza la novedad de retiro

`estado` · `adaptada` · confianza alta · F4

**Descripción:** RETIRO_SEGURO: si la novedad es sobre un amparo con novedad jurídica (NOVEDAD_JURIDICO_AMPARO = 1, solicitud siniestrada) pregunta 'La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? ' y si responde Sí sale sin hacer nada. Guarda GLOBAL.SOLICITUD := :SOLICITUD.
**En la API:** Si NOVEDAD_JURIDICO_AMPARO = 1 (siniestrada) se exige el parámetro p_continua_siniestrada = 'S'; si no viene, el retiro se rechaza con 'La solicitud se encuentra siniestrada.'
**Por qué se clasificó así:** La pregunta 'Desea Rechazar la novedad?' pasa a parámetro.

**Condición en la forma:**
```sql
NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO) = 1 AND respuesta = ALERT_BUTTON1 -> RETURN
```

**Mensaje al usuario:** La solicitud se encuentra siniestrada.  Desea Rechazar la novedad ? 
**Origen en la forma:** RETIRO_SEGURO · `fmt:L12164-L12738; doc:L701-L719`
**Se implementa en:** `PRC_CARGAR_NOVEDAD_JURIDICA`, `PRC_VALIDAR_SINIESTRADA_RETIRO`, `PRC_ORQUESTAR_RETIRO`

### RN-NEW-55 · Un amparo con daños y faltantes vigente debe retirarse antes que los demás amparos

`precondicion` · `directa` · confianza alta · F4

**Descripción:** Retiro de un amparo que no es el básico: para los amparos '02','03','04' no se puede retirar si el riesgo tiene vigente el amparo '05' (Daños y Faltantes); se debe retirar primero ese. Además, si el primer registro RAV tiene RVL_VLOR = 0 y el amparo no es '01' ni '11', informa que no está asegurado.
**Por qué se clasificó así:** No se retiran 02, 03 y 04 con amparo '05' vigente; amparo no asegurado se informa.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO IN ('02','03','04') AND EXISTE RSGOS_VGNTES_AMPRO RVA_CDGO_AMPRO = '05' | :RAV.RVL_VLOR = 0 AND :AMP.APR_CDGO_AMPRO not in ('01','11')
```

**Mensaje al usuario:** No se puede retirar el amparo porque tiene amparo de Daños y Faltantes. Debe ser retirado primero Daños. | El amparo no se encuentra asegurado.
**Origen en la forma:** RETIRO_SEGURO · `fmt:L12164-L12738`
**Tablas:** `RSGOS_VGNTES_AMPRO`
**Se implementa en:** `PRC_VALIDAR_RETIRO_ADICIONAL`, `PRC_ORQUESTAR_RETIRO`
**Preguntas abiertas:** D-06: RN-NEW-55: 'el amparo no se encuentra asegurado' solo informa en la forma.

### RN-NEW-51 · Las novedades de aumento, cesión y retiro registran solo los valores que cambiaron

`persistencia` · `directa` · confianza alta · F4, F6, F8, F9

**Descripción:** PRC_GRABA_NOVEDAD con novedad '02','04','06' o '07': por cada registro RAV donde RVL_VLOR != NUEVO_VALOR inserta una fila en PD_NOVEDADES_SEGURO (póliza SES_NMRO_PLZA, valor NUEVO_VALOR). Para '06','02','07' inserta además una fila por registro con póliza = NUEVA_AGENCIA (cesión) o SES_NMRO_PLZA, y valor = NUEVO_VALOR si cambió; si no cambió, NUEVO_VALOR en retiro ('02') y 0 en los demás.
**Por qué se clasificó así:** PRC_GRABA_NOVEDAD para 02, 04, 06 y 07.

**Condición en la forma:**
```sql
P_NOVEDAD IN ('02','04','06','07'): :RVL_VLOR != :NUEVO_VALOR -> INSERT ... :NUEVO_VALOR; P_NOVEDAD IN ('06','02','07') -> V_POLIZA := :NUEVA_AGENCIA (si '06') ELSE :SES_NMRO_PLZA; V_VALOR := :NUEVO_VALOR si cambió, si no :NUEVO_VALOR para '02' o 0
```

**Mensaje al usuario:** (SQLERRM como error que levanta)
**Origen en la forma:** PRC_GRABA_NOVEDAD · `fmt:L13723-L13826; doc:L1553-L1582`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_GRABAR_NOVEDAD_CAMBIO_VALOR`, `PRC_GRABAR_NOVEDAD`

### RN-NEW-58 · La devolución del período traslada las novedades 09 a la tabla de novedades definitiva

`persistencia` · `directa` · confianza alta · F4

**Descripción:** DEVOLUCION (se invoca en RETIRO_SEGURO tras cada amparo con GLOBAL.PERIODO y certificado): si existe en RSGOS_RCBOS_NVDAD una novedad de devolución '09' del período para amparo/solicitud/póliza (clase '00', ramo '12' fijos) copia las filas de RSGOS_VGNTES_NVDDES tipo '09' del período a NVDDES (con el certificado) y borra las de RSGOS_RCBOS_NVDAD tipo '09'. Constantes '00', '12', '09' embebidas.
**Por qué se clasificó así:** Constantes '00', '12' y '09' embebidas deben ser parámetros configurables.

**Condición en la forma:**
```sql
SELECT COUNT(REN_NMRO_ITEM) FROM RSGOS_RCBOS_NVDAD WHERE REN_CLSE_PLZA = '00' AND REN_RAM_CDGO = '12' AND REN_TPO_NVDAD = '09' AND TRUNC(REN_FCHA_NVDAD) = TO_DATE('01'||PERIODO,'DDMMYYYY') > 0 -> INSERT INTO NVDDES SELECT ... FROM RSGOS_VGNTES_NVDDES ...; DELETE RSGOS_RCBOS_NVDAD ...
```

**Mensaje al usuario:** Error pasando las novedades de devolución.  | Error trasladando la devolución.  | Error consultando las novedades de devolución. 
**Origen en la forma:** DEVOLUCION · `fmt:L12025-L12082`
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`, `NVDDES`
**Se implementa en:** `PRC_TRASLADAR_DEVOLUCIONES`, `PRC_PERSISTIR_RETIRO_BASICO`
**Preguntas abiertas:** D-17: Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA

### RN-NEW-59 · Un retiro sin amparo básico borra todos los registros vigentes de la solicitud

`persistencia` · `directa` · confianza alta · F4

**Descripción:** VALIDA_RETIRO (cuando el retiro dejó la solicitud sin amparo básico) borra todos los vigentes de la solicitud: RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR, RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR, RSGOS_VGNTES_AMPRO, SLCTDES_VGNTES y RSGOS_VGNTES, y hace COMMIT. Error: mensaje con SQLERRM que levanta.
**Por qué se clasificó así:** Borrado de vigentes en retiro total sin amparo básico (Mantis 66956).

**Condición en la forma:**
```sql
DELETE de RSGOS_VGNTES_NITS (RVN_NMRO_ITEM), RSGOS_VGNTES_NVLOR (RVNV_NMRO_ITEM), RSGOS_VGNTES_NVDDES (RIVN_NMRO_ITEM), RSGOS_VGNTES_VLRES (RVV_NMRO_ITEM), RSGOS_VGNTES_AVLOR (RVL_NMRO_ITEM), RSGOS_VGNTES_AMPRO (RVA_NMRO_ITEM), SLCTDES_VGNTES (SVI_NMRO_ITEM), RSGOS_VGNTES (RVI_NMRO_ITEM) = :SOLICITUD; COMMIT
```

**Mensaje al usuario:** Error en el borrado de los amparos. Valida_retiro..
**Origen en la forma:** VALIDA_RETIRO · `fmt:L13897-L13931; doc:L701-L719`
**Tablas:** `RSGOS_VGNTES_NITS`, `RSGOS_VGNTES_NVLOR`, `RSGOS_VGNTES_NVDDES`, `RSGOS_VGNTES_VLRES`, `RSGOS_VGNTES_AVLOR`, `RSGOS_VGNTES_AMPRO`, `SLCTDES_VGNTES`, `RSGOS_VGNTES`
**Se implementa en:** `PRC_ELIMINAR_VIGENTES_DETALLE`, `PRC_ELIMINAR_VIGENTES_VALORES`, `PRC_ELIMINAR_VIGENTES_SOLICITUD`, `PRC_ELIMINAR_VIGENTES`
**Preguntas abiertas:** D-14: RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio.

### RN-NEW-54 · El retiro del amparo básico retira todos los amparos del ramo con valor cero

`integracion` · `directa` · confianza alta · F4

**Descripción:** Retiro del amparo básico ('01'): recorre TODOS los amparos del ramo en orden descendente (AMPAROS_PRDCTO, ORDER BY APR_CDGO_AMPRO DESC) y, por cada concepto vigente (RSGOS_VGNTES_AVLOR), llama PRC_VALIDA_MANUAL (solo con ENTRO = 0) y PRC_NOVEDADES con novedad de retiro y NUEVO_VALOR 0 (la fecha lleva la hora actual). Tras cada amparo ejecuta DEVOLUCION. Rechazo tipo 'E': error sin levantar; para tipo de amparo 'B' pregunta si rechaza la novedad; para los demás se continúa sin preguntar. Un mensaje con 'restringido' es informativo; otro mensaje es error que levanta.
**Por qué se clasificó así:** Retiro del amparo básico '01' sobre todos los amparos del ramo en orden descendente.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,...); PKG_OPERACION.PRC_NOVEDADES(..., 0, ..., NOVEDAD_RETIRO, ...)
```

**Mensaje al usuario:** No se puede realizar el retiro de cuota al seguro. '||DESCRIPCION||' Desea Rechazar la novedad ? | El código arrojado como error no existe. Consulte al administrador del sistema. | Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.
**Origen en la forma:** RETIRO_SEGURO · `fmt:L12164-L12738; doc:L701-L719`
**Tablas:** `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`, `RCHZOS_NVDDES`
**Se implementa en:** `PRC_DECIDIR_RECHAZO`, `PRC_VALIDAR_MANUAL_RETIRO`, `PRC_BUSCAR_CERTIFICADO`, `PRC_PERSISTIR_RETIRO_BASICO`

### RN-NEW-57 · La suspensión de pagos por retiro confirma o levanta error según el mensaje recibido

`integracion` · `directa` · confianza media · F4

**Descripción:** SUSPENSION llama SUSPENSION_PAGOS_RETIRO(ramo, solicitud, amparo, MENSAJE, módulo, usuario). Si hay mensaje que empieza por ' Ad' lo muestra como error que levanta y hace COMMIT antes de levantar; cualquier otro mensaje es error que levanta sin commit; sin mensaje hace COMMIT.
**Por qué se clasificó así:** SUSPENSION_PAGOS_RETIRO con tratamiento de mensajes ' Ad'.

**Condición en la forma:**
```sql
SUBSTR(MENSAJE,1,3) = ' Ad' -> MOSTRAR_MENSAJE(...,'E',TRUE) y COMMIT; MENSAJE IS NULL -> COMMIT
```

**Mensaje al usuario:** (mensaje devuelto por SUSPENSION_PAGOS_RETIRO)
**Origen en la forma:** SUSPENSION · `fmt:L8825-L8847`
**Se implementa en:** `PRC_SUSPENDER_PAGOS`
**Preguntas abiertas:** D-13: RN-NEW-57: con mensaje ' Ad' la forma hace COMMIT y luego levanta error.

### RN-NEW-56 · Al quedar sin riesgos vigentes el retiro suspende el siniestro y registra la novedad

`estado` · `directa` · confianza alta · F4

**Descripción:** Cierre del retiro: si ya no queda ninguna fila en RSGOS_VGNTES para la solicitud (retiro total) llama SUSPENSION(ramo, solicitud, amparo) para suspender el siniestro (Mantis 75820, GGM 16/08/2019). Con amparo '01' registra PRC_GRABA_NOVEDAD(02), COMMIT y 'Retiro del Seguro Realizado.'. Para un amparo adicional: si quedan riesgos y el amparo es '01' error 'Se presento error en el retiro del seguro. RSGOS_VGNTES ' (Mantis 3535); si no, PRC_GRABA_NOVEDAD(02) + 'Retiro del Amparo Realizado.'. En el retiro total del adicional hace COMMIT y 'Retiro del Seguro Realizado.' sin PRC_GRABA_NOVEDAD.
**Por qué se clasificó así:** Cierre del retiro con SUSPENSION y PRC_GRABA_NOVEDAD(02). H: el retiro total del adicional no llama PRC_GRABA_NOVEDAD.

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM rsgos_vgntes R WHERE R.RVI_NMRO_ITEM = :SOLICITUD = 0 -> SUSPENSION(:PARAMETER.P_CODIGO_RAMO,:SOLICITUD,:AMP.APR_CDGO_AMPRO)
```

**Mensaje al usuario:** Retiro del Seguro Realizado. | Retiro del Amparo Realizado. | Se presento error en el retiro del seguro. RSGOS_VGNTES  | Error grabando la novedad.  
**Origen en la forma:** RETIRO_SEGURO · `fmt:L12164-L12738`
**Tablas:** `RSGOS_VGNTES`, `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_CERRAR_RETIRO`, `PRC_ORQUESTAR_RETIRO`
**Preguntas abiertas:** D-14: RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio.; D-19: DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de u
**Decisiones del aprobador:** DA-25: el retiro total de un adicional graba la novedad (D-25)

## F5 (4)

### RN-NEW-31 · La modificación de datos exige solicitud asegurada y módulo de Operación

`precondicion` · `directa` · confianza alta · F5

**Descripción:** Modificación de datos (03): exige RAV.RVL_VLOR != 0 (solicitud asegurada) y módulo '2'. Copia a DRC2 la ciudad, nombre, dirección, estrato y área de SES y abre la ventana de modificación.
**Por qué se clasificó así:** Modificación de datos exige solicitud asegurada (RVL_VLOR != 0) y módulo '2'.

**Condición en la forma:**
```sql
:RAV.RVL_VLOR != 0 AND :PARAMETER.P_CODIGO_MODULO = '2'
```

**Mensaje al usuario:** La solicitud no se encuentra asegurada. No puede hacer modifcación de datos del seguro.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L915-L921`
**Se implementa en:** `PRC_VALIDAR_MODULO`, `PRC_VALIDAR_SOLICITUD_ASEGURADA`, `PRC_ORQUESTAR_MODIFICACION`

### RN-NEW-62 · La modificación de datos del inmueble exige una dirección

`validacion_campo` · `directa` · confianza alta · F5

**Descripción:** Modificación de datos (DRC2.APLICAR): exige dirección; si está vacía muestra error sin levantar; si no, ejecuta CAMBIO_DIRECCION y cierra PAGE_2. DRC2.CANCELAR cierra PAGE_2.
**Por qué se clasificó así:** Modificación de datos exige dirección.

**Condición en la forma:**
```sql
:DRC2.DIRECCION IS NULL
```

**Mensaje al usuario:** No se puede realizar la modificación de Datos. Debe digitar la Dirección del Nuevo Inmueble.
**Origen en la forma:** WHEN-BUTTON-PRESSED (DRC2.APLICAR) · `fmt:L1355-L1367; doc:L915-L921`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA`

### RN-NEW-52 · Las novedades de modificación, devolución y cuota registran una sola fila con concepto 01

`persistencia` · `directa` · confianza alta · F5, F10, F11, F13

**Descripción:** PRC_GRABA_NOVEDAD con novedad '03','09','10' o '17': inserta una sola fila en PD_NOVEDADES_SEGURO con CONCEPTO '01' y valor 0 (03 y 17), :DEVOLUCION (09) o :DEVOLUCION_POL (10). La novedad '15' (retiro de cuota) llama el procedimiento pero no coincide con ninguna rama, por lo que no inserta nada.
**Por qué se clasificó así:** PRC_GRABA_NOVEDAD para 03, 09, 10 y 17. H: la novedad 15 no inserta nada; decisión pendiente de la persona.

**Condición en la forma:**
```sql
P_NOVEDAD IN ('03','17') -> V_VALOR := 0; '09' -> :DEVOLUCION; '10' -> :DEVOLUCION_POL; INSERT INTO PD_NOVEDADES_SEGURO (...) VALUES (SEQ_NVDDES_SEGURO.NEXTVAL, :SOLICITUD, :SES_NMRO_PLZA, P_NOVEDAD, '01', V_VALOR, :FECHA_NVDAD, SYSDATE, :PARAMETER.P_CODIGO_USUARIO, 'A')
```

**Mensaje al usuario:** (SQLERRM como error que levanta)
**Origen en la forma:** PRC_GRABA_NOVEDAD · `fmt:L13723-L13826; doc:L1553-L1582`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_GRABAR_NOVEDAD_UNICA`, `PRC_GRABAR_NOVEDAD`
**Preguntas abiertas:** D-19: DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de u
**Decisiones del aprobador:** DA-14: la novedad 15 graba en `PD_NOVEDADES_SEGURO` (D-14)

### RN-NEW-63 · El cambio de dirección registra la novedad de modificación si no hay mensaje de error

`persistencia` · `directa` · confianza alta · F5

**Descripción:** CAMBIO_DIRECCION: fecha = TRUNC(FECHA_NVDAD) + hora actual; llama INMUEBLE(solicitud, fecha, ciudad, dirección, teléfono, estrato, mensaje, usuario, amparo, ramo, póliza, clase, NOVEDAD_MODIFICACION, 0, área) del DRC2. Sin mensaje: PRC_GRABA_NOVEDAD(03), COMMIT e informa 'La modificación de datos ha sido realizada.'. Con mensaje: error que levanta.
**Por qué se clasificó así:** CAMBIO_DIRECCION: INMUEBLE y PRC_GRABA_NOVEDAD(03).

**Condición en la forma:**
```sql
INMUEBLE(:SOLICITUD,FECHA,:DRC2.DIV_POLITICA,:DRC2.DIRECCION,:DRC2.TELEFONO,:DRC2.ESTRATO,MENSAJE,...,:GLOBAL.NOVEDAD_MODIFICACION,0,:DRC2.DI_AREA); MENSAJE IS NULL -> PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_MODIFICACION); COMMIT
```

**Mensaje al usuario:** La modificación de datos ha sido realizada. | Se presento un error en cambio de dirección | Error grabando la novedad.  
**Origen en la forma:** CAMBIO_DIRECCION · `fmt:L8852-L8880; doc:L915-L921`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_REGISTRAR_INMUEBLE`, `PRC_ORQUESTAR_MODIFICACION`

## F6 (9)

### RN-013 · En indemnizaciones el aumento solo se permite según el estado de pago y del siniestro

`estado` · `directa` · confianza alta · F6

**Descripción:** En módulo '3' (Indemnización) tras PR_CORREGIR_LIQUIDACION busca el último siniestro (MAX(SNA_NMRO_SNSTRO), SNA_ESTDO_PGO, SNA_ESTDO_SNSTRO de AVSOS_SNSTROS). Sin siniestro: error que levanta. Si el estado de pago es '02' o '03' y el estado del siniestro no es '03' (objetado o suspendido) se rechaza el aumento con error que levanta.
**Por qué se clasificó así:** Módulo '3': siniestro objetado o suspendido bloquea aumentos.

**Condición en la forma:**
```sql
:PARAMETER.P_CODIGO_MODULO = '3' AND ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'
```

**Mensaje al usuario:** El siniestro se encuentra objetado o suspendido por lo tanto no se pueden realizar aumentos | No encontro el siniestro asociado a la solicitud
**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763`
**Tablas:** `AVSOS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_SINIESTRO_INDEMNIZACION`, `PRC_AJUSTAR_SINIESTRO`
**Preguntas abiertas:** D-22: RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dent

### RN-NEW-01 · El valor del amparo solo se edita si el amparo permite modificar valores asegurados

`estado` · `adaptada` · confianza alta · F6

**Descripción:** Tras consultar cada amparo, RVL_VLOR se habilita solo si el amparo tiene APR_MDFCA_VLRES = 'S' (SPPC 28/09/2012: amparo parametrizado para no cambiar valores asegurados). También se resuelve el significado del dominio TIPO_AMPARO con CGDV$CHK_CHAR_REF_CODES.
**En la API:** En aumento (F6) el valor asegurado enviado solo se acepta si el amparo tiene APR_MDFCA_VLRES = 'S'. Si no, el valor se calcula con PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA (R-G1-030) y un valor enviado distinto se rechaza: 'El amparo no permite modificar el valor asegurado.'
**Por qué se clasificó así:** Nace de habilitar RVL_VLOR/NUEVO_VALOR, pero define cuándo el valor es editable por el usuario.

**Condición en la forma:**
```sql
NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_TRUE) ELSE PROPERTY_FALSE
```

**Origen en la forma:** POST-QUERY (AMP) · `fmt:L632-L657; doc:L720-L763`
**Tablas:** `AMPROS_PRDCTO`, `CG_REF_CODES`
**Se implementa en:** `PRC_CARGAR_AMPARO`, `PRC_VALIDAR_VALOR_EDITABLE`, `PRC_ORQUESTAR_CONSULTA_VALORES`

### RN-NEW-27 · El aumento no puede dejar el valor asegurado en cero salvo en la cuota de administración

`validacion_campo` · `directa` · confianza alta · F6

**Descripción:** Aumento (04): no permite bajar el valor asegurado a 0 salvo el concepto '02' (DAP 11/06/2009). Solo ejecuta AUMENTO_SEGURO si RVL_VLOR != 0 o si es el concepto '02' con RVL_VLOR = 0 (cuota); en otro caso informa que la solicitud no está asegurada. La validación se hace sobre el registro RAV actual, no sobre todos.
**Por qué se clasificó así:** H: la validación se hace sobre el registro RAV actual y no sobre todos; decisión pendiente de la persona.

**Condición en la forma:**
```sql
:RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' | NOT (:RAV.RVL_VLOR != 0 OR (:RAV.RVL_VLOR = 0 AND :rav.rvl_cncpto_vlor = '02'))
```

**Mensaje al usuario:** No puede hacer Aumento Bajando el valor asegurado a 0. | La solicitud no se encuentra asegurada11. No puede hacer Aumento de Valor Asegurado.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L720-L763`
**Se implementa en:** `PRC_VALIDAR_VALORES_AUMENTO`
**Decisiones del aprobador:** DA-12: validación por concepto (D-12)

### RN-NEW-64 · El valor asegurado de un aumento no puede ser cero salvo en la cuota de administración

`validacion_campo` · `directa` · confianza alta · F6

**Descripción:** AUMENTO_SEGURO: la fecha de la novedad se guarda con la hora actual. Si el NUEVO_VALOR del registro actual es 0 y el concepto no es '02' muestra 'El Valor Asegurado no puede ser cero.' (error que levanta) y no procesa. Marca V_AUMENTO = 'S' si algún registro tiene RVL_VLOR != NUEVO_VALOR.
**Por qué se clasificó así:** Aumento: valor asegurado no cero salvo concepto '02'; V_AUMENTO.

**Condición en la forma:**
```sql
:NUEVO_VALOR = 0 AND :RVL_CNCPTO_VLOR != '02' | :RVL_VLOR != :NUEVO_VALOR -> V_AUMENTO := 'S'
```

**Mensaje al usuario:** El Valor Asegurado no puede ser cero.
**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763`
**Se implementa en:** `FUN_FECHA_CON_HORA_ACTUAL`, `PRC_VALIDAR_VALORES_AUMENTO`
**Decisiones del aprobador:** DA-12: validación por concepto (D-12)

### RN-NEW-67 · En indemnizaciones el aumento ajusta el valor del ajuste del siniestro o lo crea

`persistencia` · `directa` · confianza alta · F6

**Descripción:** En módulo '3' tras validar el siniestro: FECHA = primer día del GLOBAL.PERIODO; UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - RVL_VLOR + NUEVO_VALOR por fecha, ramo y siniestro; si no actualiza filas inserta en AJSTES_SNSTROS (ajustador = usuario, honorarios 0, valor = NUEVO_VALOR - RVL_VLOR). Cualquier error se reporta como falta de permiso para aumentos desde indemnizaciones.
**Por qué se clasificó así:** Ajuste de siniestro en AJSTES_SNSTROS (módulo '3'). El mensaje de permiso oculta cualquier error.

**Condición en la forma:**
```sql
UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR + :NUEVO_VALOR WHERE AJS_FCHA_AJSTE = FECHA AND AJS_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND AJS_NMRO_SNSTRO = SINIESTRO; SQL%NOTFOUND -> INSERT INTO AJSTES_SNSTROS (AJS_FCHA_AJSTE, AJS_CDGO_AJSTDOR, AJS_RAM_CDGO, AJS_NMRO_SNSTRO, AJS_VLOR_AJSTE, AJS_VLOR_HNRRIOS, AJS_USRIO, AJS_FCHA_MDFCCION)
```

**Mensaje al usuario:** El usuario no tiene permiso para realizar aumentos desde indemnizaciones.
**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763`
**Tablas:** `AJSTES_SNSTROS`
**Se implementa en:** `PRC_AJUSTAR_SINIESTRO`, `PRC_ORQUESTAR_AUMENTO`
**Preguntas abiertas:** D-21: RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones

### RN-NEW-65 · Un aumento de valor asegurado se valida, puede rechazarse y exige certificado de la póliza

`integracion` · `adaptada` · confianza alta · F6

**Descripción:** Para cada registro RAV llama PKG_OPERACION.PRC_VALIDA_MANUAL con NOVEDAD_AUMENTO. Si FECHA_NVDAD < SES_FCHA_INGRSO fuerza RECHAZO := 5. Con rechazo consulta RCHZOS_NVDDES: tipo 'E' muestra 'No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION (sin levantar) y termina; otro tipo pregunta 'Desea Continuar ?' y luego 'Desea Rechazar la novedad ? ' (Sí: BUSCAR_CERTIFICADO + INSERTA_RECHAZO; No: ejecuta PRC_NOVEDADES). Con certificado nulo: 'Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.'
**En la API:** En aumento, por cada concepto se ejecuta PRC_VALIDA_MANUAL; con fecha < SES_FCHA_INGRSO el rechazo es 5. Rechazo tipo 'E': se rechaza con 'No se puede realizar el Aumento de Valor Asegurado. <descripción>'. Otro tipo: continúa solo con parámetro de confirmación 'S'; con p_rechazar_novedad = 'S' se registra el rechazo (INSERTA_RECHAZO); si no, PRC_NOVEDADES.
**Por qué se clasificó así:** Alertas Sí/No pasan a parámetros.

**Condición en la forma:**
```sql
PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
```

**Mensaje al usuario:** No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION | No se puede realizar el Aumento de Valor Asegurado. '||DESCRIPCION||' Desea Continuar ?' | Desea Rechazar la novedad ? 
**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763; doc:L1500-L1552`
**Tablas:** `RCHZOS_NVDDES`
**Se implementa en:** `PRC_EJECUTAR_VALIDACION_MANUAL`, `PRC_DECIDIR_RECHAZO`, `PRC_VALIDAR_MANUAL_AUMENTO`, `PRC_BUSCAR_CERTIFICADO`
**Preguntas abiertas:** D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONT

### RN-NEW-66 · Un aumento del canon del amparo básico también aumenta la cláusula penal automáticamente

`integracion` · `directa` · confianza alta · F6

**Descripción:** Ejecuta PKG_OPERACION.PRC_NOVEDADES con NOVEDAD_AUMENTO (valor anterior RVL_VLOR, nuevo NUEVO_VALOR, GLOBAL.PERIODO, 'NO','SI') por cada registro. GD527-263 (10/02/2023): si amparo '01' y concepto '01' (canon) llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP con los mismos parámetros más V_RLZO_AMNTO_CP, para aumentar automáticamente la cláusula penal. Un mensaje con 'restringido' se muestra informativo; un mensaje en la rama sin rechazo es error que levanta.
**Por qué se clasificó así:** PRC_NOVEDADES de aumento y PRC_RLZAR_AMNTO_CP para canon del amparo '01' (GD527-263).

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' -> PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(...)
```

**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763`
**Se implementa en:** `PRC_AUMENTAR_VALORES`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P

### RN-NEW-68 · Un rechazo no bloqueante en el aumento deja auditoría por exceder el límite permitido

`auditoria` · `directa` · confianza media · F6

**Descripción:** En el aumento, cuando hubo rechazo no bloqueante y ENTRO = 0, se llama insertar_auditoria('RSGOS_VGNTES_NVDDES', ..., GLOBAL.NOVEDAD_INGRESO, ..., 'RIVN_VLOR_DFRNCIA', RVL_VLOR, NUEVO_VALOR, ..., 'Pasa el límite permitido', MENSAJE). Registra el tipo de novedad de ingreso en lugar de aumento.
**Por qué se clasificó así:** H: la auditoría registra NOVEDAD_INGRESO en lugar de aumento; decisión pendiente de la persona.

**Condición en la forma:**
```sql
ENTRO = 0 -> insertar_auditoria('RSGOS_VGNTES_NVDDES', to_char(sysdate), :AMP.APR_CDGO_AMPRO, ..., :GLOBAL.NOVEDAD_INGRESO, ..., 'Pasa el límite permitido', MENSAJE)
```

**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662`
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Se implementa en:** `PRC_AUDITAR_NOVEDAD`, `PRC_AUMENTAR_VALORES`
**Preguntas abiertas:** D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 c

### RN-012 · Un aumento con cambios registra la novedad y sin cambios se revierte

`precondicion` · `directa` · confianza alta · F6

**Descripción:** Al terminar el bucle sin mensaje: si V_AUMENTO = 'S' registra PRC_GRABA_NOVEDAD(04), COMMIT e informa 'Aumento de Valor Asegurado Realizado.' (antes avisa si cambió el valor asegurado de hogar: 'Por aumento en el canon de arrendamiento se efectua aumento en el amparo de Hogar'); si V_AUMENTO = 'N' hace ROLLBACK y solo informa. El catálogo la ubica en AUMENTO_VALOR; la unidad real es AUMENTO_SEGURO.
**Por qué se clasificó así:** Cierre del aumento; si V_AUMENTO = 'N' no se registra nada (equivale a ROLLBACK).

**Condición en la forma:**
```sql
V_AUMENTO = 'N' -> ROLLBACK
```

**Mensaje al usuario:** No se realiza la novedad de Aumento de Valor Asegurado. Porque no se registraron cambios en los valores de los conceptos.
**Origen en la forma:** AUMENTO_SEGURO · `fmt:L7210-L7662; doc:L720-L763`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_NOTIFICAR_AUMENTO_HOGAR`, `PRC_CERRAR_AUMENTO`, `PRC_ORQUESTAR_AUMENTO`

## F7 (3)

### RN-014 · El reingreso se rechaza solo para los amparos 02 y 03, sin exigir el amparo básico

`precondicion` · `directa` · confianza baja · F7

**Descripción:** El catálogo dice que solo desde el amparo básico '01' se puede reingresar (unidad REINGRESO_SEGURO). Esa unidad no existe en el paquete: HACER_COMMIT ejecuta el reingreso con PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO y solo rechaza los amparos '02' y '03' ('Opción no habilitada...'), sin exigir '01'. Gana el código. El procedimiento del paquete de base de datos no está en la forma.
**Por qué se clasificó así:** Baja confianza. En la forma solo rechaza 02 y 03; el catálogo decía exigir '01'. Gana el código; decisión pendiente de la persona.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO NOT IN ('02','03') (no se compara con '01' en la forma)
```

**Mensaje al usuario:** Opción no habilitada. Contactar para definición a Gerencia Técnica.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L764-L789`
**Se implementa en:** `PRC_VALIDAR_AMPARO_NOVEDAD`
**Preguntas abiertas:** D-05: RN-014: el catalogo dice exigir amparo '01' en reingreso pero el codigo solo rechaza 02 y

### RN-NEW-29 · El reingreso exige haber estado asegurado, retiro menor de doce meses y sin retiro automático

`precondicion` · `directa` · confianza alta · F7

**Descripción:** Reingreso (05): con amparo '13' exige que haya estado asegurado (existe retiro '02' del amparo 13 en RSGOS_RCBOS_NVDAD). Luego Reingreso_Menor_Doce_Meses devuelve 1 si (SYSDATE - MAX(REN_FCHA_MDFCCION) del retiro '02' del amparo) < 365 días; si no, error. Si la solicitud existe en RETIROS_SEGURO_COBERTURA (retiro automático por límite de cobertura, SPPC 23/09/2021) no se puede reingresar.
**Por qué se clasificó así:** Reingreso: amparo 13 debe haber estado asegurado, menos de 365 días desde el retiro, y no retirado por límite de cobertura.

**Condición en la forma:**
```sql
VALIDA_ESTUVO_ASEGURADA = 0 AND :AMP.APR_CDGO_AMPRO = '13' | Reingreso_Menor_Doce_Meses(:AMP.APR_CDGO_AMPRO) <> 1 | SELECT 'S' FROM RETIROS_SEGURO_COBERTURA WHERE SOLICITUD = :SOLICITUD encontrado
```

**Mensaje al usuario:** La solicitud no estuvo asegurada por este amparo. | El Reingreso No Puede Ser Después de más de Un Año del Retiro. | No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura
**Origen en la forma:** HACER_COMMIT | VALIDA_ESTUVO_ASEGURADA | REINGRESO_MENOR_DOCE_MESES · `fmt:L11121-L11540; fmt:L13936-L13959; fmt:L13666-L13688`
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RETIROS_SEGURO_COBERTURA`
**Se implementa en:** `PRC_VALIDAR_REINGRESO`, `PRC_ORQUESTAR_REINGRESO`

### RN-NEW-30 · Al reingresar se ejecuta el reingreso, se graba la novedad 05 y se confirma

`integracion` · `directa` · confianza alta · F7

**Descripción:** Si pasa las validaciones llama PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, póliza, clase, ramo, compañía, sucursal, destino, ciudad, NOVEDAD_REINGRESO, módulo, usuario, período), luego PRC_GRABA_NOVEDAD(05), COMMIT y 'Reingreso al seguro realizado.'. Antes muestra un mensaje de depuración 'ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO' como error sin levantar. Excepciones: SQLERRM (llamada) o 'Error grabando la novedad.  '||sqlerrm.
**Por qué se clasificó así:** Integración PRC_REINGRESO_SEGURO y PRC_GRABA_NOVEDAD(05). El mensaje de depuración 'ENTRA INVOKE...' se omite (H-01/H-02).

**Condición en la forma:**
```sql
PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(...); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO); COMMIT
```

**Mensaje al usuario:** ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO | Reingreso al seguro realizado. | Error grabando la novedad.  
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L764-L789`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_INVOCAR_REINGRESO_SEGURO`, `PRC_ORQUESTAR_REINGRESO`

## F8 (21)

### RN-018 · La póliza destino de la cesión debe existir y estar vigente

`estado` · `directa` · confianza alta · F8

**Descripción:** La póliza destino se consulta en PLZAS (nombre con PK_TERCEROS.F_NOMBRES, estado POL_ESTADO_PLZA); si el estado no es 'V' error que levanta. Si no existe: 'La Póliza digitada no existe.' (error que levanta). La consulta no filtra por sucursal ni compañía.
**Por qué se clasificó así:** Póliza destino debe existir y estar vigente. No filtra por sucursal ni compañía.

**Condición en la forma:**
```sql
SELECT PK_TERCEROS.F_NOMBRES(...), pol_estado_plza FROM PLZAS WHERE POL_NMRO_PLZA = :POL.NUEVA_AGENCIA; ESTADO_POLIZA != 'V' | NO_DATA_FOUND
```

**Mensaje al usuario:** La póliza a la cual va a a realizar la cesión no se encuentra vigente. No se puede realizar la novedad. | La Póliza digitada no existe.
**Origen en la forma:** WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA) · `fmt:L1040-L1071; doc:L790-L856`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_DESTINO`

### RN-NEW-72 · Para aplicar la cesión es obligatorio indicar la póliza destino

`precondicion` · `directa` · confianza alta · F8

**Descripción:** POL.APLICAR_CESION: la póliza destino es obligatoria; si falta, error sin levantar y no continúa.
**Por qué se clasificó así:** Póliza destino obligatoria en la cesión.

**Condición en la forma:**
```sql
:POL.NUEVA_AGENCIA IS NULL
```

**Mensaje al usuario:** No se puede realizar la Cesión del Contrato. Debe digitar la Póliza a la cual se desea pasar el Inmueble.
**Origen en la forma:** WHEN-BUTTON-PRESSED (POL.APLICAR_CESION) · `fmt:L1089-L1170; doc:L790-L856`
**Se implementa en:** `PRC_VALIDAR_POLIZA_DESTINO`

### RN-019 · La cesión exige un retiro previo del amparo en la póliza actual

`precondicion` · `directa` · confianza alta · F8

**Descripción:** En APLICAR_CESION se lee la fecha del último retiro (REN_TPO_NVDAD = NOVEDAD_RETIRO, MAX(REN_FCHA_NVDAD)) del amparo, solicitud, póliza actual, clase y ramo en RSGOS_RCBOS_NVDAD; si no existe, error que levanta (Mantis 58027, JRIO 19/10/2017).
**Por qué se clasificó así:** El retiro en la póliza actual debe existir (Mantis 58027).

**Condición en la forma:**
```sql
NO_DATA_FOUND en RSGOS_RCBOS_NVDAD con REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
```

**Mensaje al usuario:** El Retiro de la Solicitud para la Póliza '||:SES.SES_NMRO_PLZA||' No se encuentra registrado. No se puede realizar la Cesión de Contrato.
**Origen en la forma:** WHEN-BUTTON-PRESSED (POL.APLICAR_CESION) · `fmt:L1089-L1170; doc:L790-L856`
**Tablas:** `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_VALIDAR_RETIRO_CESION`

### RN-020 · El mes del retiro debe coincidir con el período si la póliza destino se expidió en ese mes

`precondicion` · `directa` · confianza alta · F8

**Descripción:** Mantis 58027: se calcula el primer día del mes de expedición de la póliza destino (POL_FCHA_EXPDCION) y el período con TRAER_FECHA. Si el mes de expedición coincide con el mes del período, el mes del retiro debe ser también el del período para ejecutar CESION_CONTRATO; si no, error que levanta. Si el mes de expedición es distinto del período ejecuta la cesión sin más validación. Un error al consultar la expedición se muestra y sale.
**Por qué se clasificó así:** Mes de expedición de la póliza destino frente al período y al mes del retiro (Mantis 58027).

**Condición en la forma:**
```sql
TO_CHAR(FCHA_EXP_NVPOL,'YYYYMM') = TO_CHAR(FECHA_PERIODO,'YYYYMM') AND TO_CHAR(FECHA_RETIRO,'YYYYMM') != TO_CHAR(FECHA_PERIODO,'YYYYMM')
```

**Mensaje al usuario:** No se puede realizar cesiones a un contrato con anterioridad al mes de expedición de la póliza nueva o del periodo. Mes Expedición: '||TO_CHAR(FCHA_EXP_NVPOL,'YYYY/MM')||' Mes Retiro: '||TO_CHAR(FECHA_RETIRO,'YYYY/MM')||' Mes Periodo: '||TO_CHAR(FECHA_PERIODO,'YYYY/MM') | ERROR CONSULTANDO FECHA EXPEDICION DE LA NUEVA POLIZA. 
**Origen en la forma:** WHEN-BUTTON-PRESSED (POL.APLICAR_CESION) · `fmt:L1089-L1170; doc:L790-L856`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_MES_EXPEDICION`

### RN-NEW-73 · La cesión de contrato solo aplica al amparo básico 01

`precondicion` · `directa` · confianza alta · F8

**Descripción:** La cesión de contrato solo se realiza para el amparo básico '01'; con otro amparo muestra error que levanta.
**Por qué se clasificó así:** Cesión solo para el amparo básico '01'.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO != '01'
```

**Mensaje al usuario:** La Cesión de Contrato sólo puede realizarse para el Amparo Básico.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Se implementa en:** `PRC_VALIDAR_RETIRO_CESION`

### RN-021 · La solicitud no puede seguir vigente en riesgos asegurados para ceder el contrato

`precondicion` · `directa` · confianza alta · F8

**Descripción:** Mantis 42469 (GGM 27/01/2016): aunque exista el retiro en la póliza anterior, la solicitud no debe estar vigente en RSGOS_VGNTES; si existe cualquier fila, error que levanta. El texto del mensaje habla de retiro no registrado aunque la causa es que sigue asegurada.
**Por qué se clasificó así:** H: el texto del mensaje habla de retiro no registrado aunque la causa es que la solicitud sigue vigente (Mantis 42469).

**Condición en la forma:**
```sql
SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD; NVL(EXISTE_ASEG,0) > 0
```

**Mensaje al usuario:** El retiro de la solicitud NO se encuentra registrado. No se puede realizar la Cesión de Contrato.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_VALIDAR_RETIRO_CESION`

### RN-017 · La póliza destino de la cesión no puede ser la misma póliza de origen

`validacion_campo` · `directa` · confianza alta · F8

**Descripción:** POL.NUEVA_AGENCIA (si no es nula): la póliza destino no puede ser igual a la póliza de origen ANT_AGENCIA; error que levanta.
**Por qué se clasificó así:** Cesión a la misma póliza no permitida.

**Condición en la forma:**
```sql
:ANT_AGENCIA = :NUEVA_AGENCIA
```

**Mensaje al usuario:** No puede realizar la cesión de contratos a la misma agencia.
**Origen en la forma:** WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA) · `fmt:L1040-L1071; doc:L790-L856`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_DESTINO`

### RN-NEW-77 · Se detecta si el siniestro tiene otra suspensión no levantada además de la del retiro

`calculo` · `directa` · confianza media · F8

**Descripción:** PRC_VALIDA_ORDEN(siniestro) determina si existe otra suspensión no levantada distinta de la del retiro: recorre SSPNSNES_SNSTROS (código distinto de '21' y sin fecha de levante, Mantis 56370) por fecha y compara con VLQ_FCHA_MDFCCION de las liquidaciones de origen 'O'; devuelve RESULTADO 'S' o 'N' y la última fecha de suspensión. Si no hay suspensiones devuelve 'N'. En CESION_CONTRATO, con 'S' deja el pago en '02' y avisa que el siniestro está suspendido por otra causal y no se activarán los pagos.
**Por qué se clasificó así:** Detecta suspensión distinta al retiro (Mantis 56370). Confianza media.

**Condición en la forma:**
```sql
PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); EXISTE = 'S' -> UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = '02'
```

**Mensaje al usuario:** El siniestro se encuentra suspendido por otra causal que no es el retiro del seguro, no se activaran los pagos.
**Origen en la forma:** PRC_VALIDA_ORDEN | CESION_CONTRATO · `fmt:L13594-L13661; fmt:L5526-L6528`
**Tablas:** `SSPNSNES_SNSTROS`, `AVSOS_SNSTROS`, `VLRES_LQDCION`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_VALIDAR_ORDEN_SUSPENSION`, `PRC_PAUSAR_PAGO_SUSPENDIDO`

### RN-NEW-81 · La liquidación de la cesión usa IVA y tasa vigentes y rechaza asistencia no contratada en el destino

`calculo` · `directa` · confianza alta · F8

**Descripción:** CESION_CON: obtiene el IVA vigente de PRMTROS (PAR_CDGO '4', PAR_MDLO '6', PAR_VLOR1 '01', última PAR_FCHA_CREACION) y la tasa del amparo en TRFA_AMPROS_PRDCTO (tipo de póliza 'C'); sin ellos devuelve mensaje y ROLLBACK. Si el tipo de porcentaje de la tarifa es 'V' (asistencia) y la póliza destino (:NUEVA_AGENCIA) tiene POL_ASSTNCIA nulo o 'N', rechaza. Llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro.
**Por qué se clasificó así:** IVA y tasa del amparo; amparo de asistencia exige convenio en la póliza destino. Constantes de PRMTROS ('4','6','01') configurables.

**Condición en la forma:**
```sql
V_TIPO_PORC = 'V' AND (V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N') | TASAS%NOTFOUND | NO_DATA_FOUND IVA
```

**Mensaje al usuario:** Debe retirar el amparo de asistencia. La póliza a la cual va a cesionar no tiene convenio de asistencia para emergencias domiciliarias. | ERROR EN LA BUSQUEDA DEL IVA -1 | ERROR EN LA BUSQUEDA DEL IVA -2 | ERROR EN LA TASA DEL AMPARO 
**Origen en la forma:** CESION_CON · `fmt:L8885-L9217; doc:L790-L856`
**Tablas:** `PRMTROS`, `TRFA_AMPROS_PRDCTO`, `PLZAS`
**Se implementa en:** `PRC_VALIDAR_TASA_IVA_CESION`, `PRC_CALCULAR_RETROACTIVIDAD_CESION`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P

### RN-NEW-83 · El cobro de primas entre retiro y siguiente cobro no se ejecuta en la cesión por tasas sin asignar

`calculo` · `directa` · confianza media · F8

**Descripción:** COBRO (cobra primas desde el retiro hasta el mes anterior al siguiente cobro) solo actúa si TIPO_TASA no está en ('M','U'). En CESION_CONTRATO se llama con TIPO_TASA, TASA, VALOR_ASEGURADO, INCLUYE_IVA y PORC_DESCUENTO sin asignar (BUSCAR_TASA está comentado por el correo 28269283 del 20/09/2006: la cesión toma tasas de la nueva póliza), por lo que NULL NOT IN ('M','U') no es verdadero y COBRO no hace nada en la práctica. Si actuara, registra tipos '13' y '14' en RSGOS_VGNTES_NVDDES y suma en CRTFCDOS.
**Por qué se clasificó así:** H: en la cesión los parámetros llegan sin asignar y COBRO no hace nada en la práctica; la persona decide si se replica, se corrige o se omite. Confianza media.

**Condición en la forma:**
```sql
TIPO_TASA NOT IN ('M','U') (parámetros sin inicializar en la llamada de CESION_CONTRATO)
```

**Mensaje al usuario:** ERROR EN LA BUSQUEDA DEL IVA | ERROR INSERTANDO COBRO PARA EL TIPO DE TASA. | ERROR EN LA ACTUALIZACION DE CERTIFICADOS | ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.
**Origen en la forma:** COBRO · `fmt:L10262-L10734; doc:L790-L856`
**Tablas:** `RSGOS_VGNTES_NVDDES`, `CRTFCDOS`, `PRMTROS`, `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_VALIDAR_TASA_IVA_CESION`, `PRC_VALIDAR_CESION`
**Preguntas abiertas:** D-25: RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09).
**Decisiones del aprobador:** DA-09: cobro en la cesión (D-09)

### RN-022 · Al cerrar la cesión, la estrategia 3 de una póliza tipo C pasa a 5

`calculo` · `directa` · confianza alta · F8

**Descripción:** Req. 17094: al cerrar la cesión sin mensaje, si la póliza actual (SES_NMRO_PLZA, antes de actualizarla) es tipo 'C' y SES_ESTRATEGIA = '3', la estrategia pasa a '5' (UPDATE SLCTDES_ESTDIOS). También actualiza destino, tipo y dirección (si GLOBAL.DIRECCION != SES_DRCCION).
**Por qué se clasificó así:** Estrategia '3' pasa a '5' en póliza tipo 'C' (Req. 17094).

**Condición en la forma:**
```sql
V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3' -> UPDATE SLCTDES_ESTDIOS SET SES_ESTRATEGIA = '5' WHERE SES_NMRO = :SOLICITUD
```

**Mensaje al usuario:** Error en la actualización de la estrategia. | Error en la consulta del tipo de poliza.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `SLCTDES_ESTDIOS`, `PLZAS`
**Se implementa en:** `PRC_ACTUALIZAR_ESTRATEGIA`
**Preguntas abiertas:** D-24: RN-022 tambien actualiza destino, tipo y direccion en la cesion cuando GLOBAL.DIRECCION !=

### RN-NEW-74 · Con un solo contrato vigente la cesión traslada contrato y documentos de siniestro a la nueva póliza

`persistencia` · `directa` · confianza alta · F8

**Descripción:** Mantis 52546 (GGM 10/02/2017): cuenta registros en RSGOS_VGNTES_CNTRTOS y DTLLE_DCMNTOS_SNSTRO de la solicitud. Con exactamente un contrato actualiza RVC_NMRO_PLZA y, si hay documentos de siniestro, DDS_NMRO_PLZA a la nueva póliza. Con más de uno: error que levanta. Con cero no hace nada.
**Por qué se clasificó así:** Actualiza contratos y documentos de siniestro a la nueva póliza (Mantis 52546).

**Condición en la forma:**
```sql
EXISTE_CNTRTO = 1 -> UPDATE RSGOS_VGNTES_CNTRTOS SET RVC_NMRO_PLZA = :NUEVA_AGENCIA WHERE RVC_NMRO_ITEM = :SOLICITUD; UPDATE DTLLE_DCMNTOS_SNSTRO SET DDS_NMRO_PLZA = :NUEVA_AGENCIA (si EXISTE_DCMNTOS > 0); EXISTE_CNTRTO > 1 -> error
```

**Mensaje al usuario:** Error. Existe más de un registro en la información del contrato. | Error al actualizar rsgos_vgntes_cntrtos para 
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `RSGOS_VGNTES_CNTRTOS`, `DTLLE_DCMNTOS_SNSTRO`
**Se implementa en:** `PRC_ACTUALIZAR_CONTRATOS_CESION`

### RN-NEW-75 · La cesión copia a la nueva póliza los últimos límites de indemnización y cobertura

`persistencia` · `directa` · confianza alta · F8

**Descripción:** GD-514 (SPPC 23/09/2021): copia los últimos límites de indemnización ('I') y de cobertura ('C') en meses de HIST_LIMITES_COB_INDEM (último HST_FCHA_ACT; 0 si no existe) y los inserta con la nueva póliza y SYSDATE.
**Por qué se clasificó así:** Copia de límites históricos a la nueva póliza (GD-514).

**Condición en la forma:**
```sql
INSERT INTO HIST_LIMITES_COB_INDEM VALUES (:SOLICITUD, :NUEVA_AGENCIA, 'I', V_LIMITE, NULL, NULL, SYSDATE); ... 'C', V_COBER ...
```

**Mensaje al usuario:** Error actualizando el límite de la póliza2.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `HIST_LIMITES_COB_INDEM`
**Se implementa en:** `PRC_COPIAR_LIMITES_CESION`

### RN-NEW-76 · Con siniestro, la cesión traslada siniestros y deudas a la nueva póliza y levanta la suspensión

`estado` · `directa` · confianza alta · F8

**Descripción:** Si la solicitud tiene novedad jurídica (siniestrada) informa que se actualizará siniestros con la nueva póliza y por cada deuda de arrendamiento en estado '01' o '03' (DDAS_VGNTES_ARRNDMNTOS): registra auditoría con INSERTAR_REGISTRO, calcula el nuevo estado de pago (siniestro '02' con pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00'), actualiza SNA_NMRO_PLZA en AVSOS_SNSTROS y DAR_NMRO_PLZA en DDAS_ARRNDTRIOS, y levanta la suspensión '21' (SSN_FCHA_LVNTE_SSPNSION := SYSDATE).
**Por qué se clasificó así:** Solicitud siniestrada: actualiza siniestros y deudas con la nueva póliza y levanta suspensión '21'. El aviso inicial pasa al resultado.

**Condición en la forma:**
```sql
Juridico = 1 -> FOR cada DVA_FCHA_MRA de DDAS_VGNTES_ARRNDMNTOS con DVA_ESTDO IN ('01','03'): UPDATE AVSOS_SNSTROS SET SNA_NMRO_PLZA = :NUEVA_AGENCIA; UPDATE DDAS_ARRNDTRIOS SET DAR_NMRO_PLZA = :NUEVA_AGENCIA; UPDATE SSPNSNES_SNSTROS SET SSN_FCHA_LVNTE_SSPNSION = SYSDATE WHERE SSN_CDGO_SSPNSION = '21'
```

**Mensaje al usuario:** La solicitud se encuentra siniestrada. El sistema actualizará en siniestros con la póliza a la cual están haciendo la cesión. | Error actualizando la póliza en avsos_snstros. | Error actualizando la póliza en ddas_arrndtrios. | Error actualizando el levante de la suspensión. | Error consultando el estado de pago del siniestro 
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `DDAS_VGNTES_ARRNDMNTOS`, `AVSOS_SNSTROS`, `DDAS_ARRNDTRIOS`, `SSPNSNES_SNSTROS`
**Se implementa en:** `FUN_NUEVO_ESTADO_PAGO`, `PRC_ACTUALIZAR_DEUDAS_CESION`, `PRC_LEVANTAR_SUSPENSION_CESION`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P

### RN-NEW-82 · La cesión registra la novedad con la prima retroactiva y actualiza los valores del certificado

`persistencia` · `directa` · confianza alta · F8

**Descripción:** CESION_CON registra la novedad de cesión: UPDATE RSGOS_VGNTES_NVDDES sumando RETRO_NETA al valor (tipo = novedad de cesión, fecha = FECHA_NOVEDAD, con fecha de modificación 01/período 05:01:00) y si no hay fila la inserta con RETRO_NETA. Luego guarda la prima retroactiva con tipo '12' (fecha 01/período 02:01:00) por RETRO_NETA - RETRO_NETA_ANT (omite el caso RETRO_NETA = 0 con concepto '01') y suma esa diferencia en CRTFCDOS (prima neta, total e IVA). Los errores hacen ROLLBACK y devuelven mensaje.
**Por qué se clasificó así:** Novedad de cesión y retroactividad en RSGOS_VGNTES_NVDDES y CRTFCDOS.

**Condición en la forma:**
```sql
UPDATE RSGOS_VGNTES_NVDDES SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + RETRO_NETA ... RIVN_TPO_NVDAD = NOVEDAD AND RIVN_FCHA_NVDAD = FECHA_NOVEDAD; SQL%NOTFOUND -> INSERT INTO RSGOS_VGNTES_NVDDES (...); RIVN_TPO_NVDAD = '12'; UPDATE CRTFCDOS SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - RETRO_NETA_ANT + RETRO_NETA, CER_VLOR_PRMA_TTAL, CER_VLOR_IVA
```

**Mensaje al usuario:** ERROR ACTUALIZANDO RSGOS VGNTES NVDDES | NO INSERTO | ERROR INSERTANDO RETROACTIVIDAD DEL AMPARO. | ERROR EN LA ACTUALIZACION DE CERTIFICADOS | ERROR INSERTANDO CUOTAS DEL AMPARO.
**Origen en la forma:** CESION_CON · `fmt:L8885-L9217; doc:L790-L856`
**Tablas:** `RSGOS_VGNTES_NVDDES`, `CRTFCDOS`
**Se implementa en:** `PRC_REGISTRAR_NOVEDAD_CESION_VALOR`, `PRC_REGISTRAR_RETROACTIVIDAD_CESION`

### RN-NEW-85 · Las cuotas del amparo con fecha desde el período se copian a la nueva póliza

`persistencia` · `directa` · confianza alta · F8

**Descripción:** INGRESA_CUOTAS_AMPARO copia a la nueva póliza las cuotas (REN_TPO_NVDAD = '11') de la póliza anterior cuando la fecha de la cuota o de modificación es posterior o igual al período (comparación de texto MMYYYY); inserta en RSGOS_VGNTES_NVDDES con tipo '11' y USER. Ignora duplicados. La comparación MMYYYY como texto no respeta el orden cronológico entre años.
**Por qué se clasificó así:** H: compara MMYYYY como texto, sin orden cronológico entre años; decisión pendiente de la persona.

**Condición en la forma:**
```sql
TO_CHAR(PRIMERA_CUOTA,'MMYYYY') >= P_PERIODO OR TO_CHAR(SEGUNDA_CUOTA,'MMYYYY') >= P_PERIODO -> INSERT INTO RSGOS_VGNTES_NVDDES VALUES (PRIMERA_CUOTA,P_AMPARO,P_RAM_CDGO,P_SOLICITUD,P_POLIZA,P_CLSE_PLZA,'11',CUOTA,SEGUNDA_CUOTA,USER)
```

**Mensaje al usuario:** Error insertando la cuota de amparos adicionales para la nueva póliza 
**Origen en la forma:** INGRESA_CUOTAS_AMPARO · `fmt:L12087-L12133; doc:L790-L856`
**Tablas:** `RSGOS_RCBOS_NVDAD`, `RSGOS_VGNTES_NVDDES`
**Se implementa en:** `PRC_COPIAR_CUOTAS_AMPARO`
**Decisiones del aprobador:** DA-16: comparación de períodos (D-16)

### RN-NEW-78 · Sin otra suspensión, la cesión genera liquidación y reactiva el pago del siniestro

`integracion` · `directa` · confianza media · F8

**Descripción:** Si no hay otra suspensión (EXISTE != 'S') y el mes del retiro del básico no es el del período de pago (PKG_SINIESTROS.FUN_FECHA_PAGO / FECHA_RETIRO_SEG): para siniestros en estado '01' o '02' con pago distinto de '03' calcula el rango FECHA_DESDE..FECHA_HASTA (desde el último LQT_FCHA_HSTA de liquidación en estado '03' más un día) y, si hay rango, genera liquidación con PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO ('Se genera liquidación por cesión de contrato para reactivar el pago') y pone SNA_ESTDO_PGO = '01'. Después reactiva liquidaciones '02' a '01' con LQT_FCHA_MDFCCION >= FECHA_SUSPENSO. Hay una instrucción break sin comentar en la rama ELSE (depuración).
**Por qué se clasificó así:** Generación de liquidación por cesión. H: queda una instrucción break de depuración sin comentar en la rama ELSE (se omite). Confianza media.

**Condición en la forma:**
```sql
EXISTE != 'S' AND TO_CHAR(V_FECHA_RETIRO,'MMYYYY') != V_PERIODO AND V_ESTADO_SIN IN ('01','02') AND V_ESTADO_PAGO != '03' AND FECHA_DESDE <= FECHA_HASTA -> PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO(...); UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION = '01' WHERE LQT_ESTDO_LQDCION = '02' AND LQT_FCHA_MDFCCION >= FECHA_SUSPENSO
```

**Mensaje al usuario:** Error consultando fecha de pago  | Error actualizando el estado de la liquidación a vigente.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`, `LQDCNES`, `AVSOS_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_RANGO_LIQUIDACION`, `PRC_ORDEN_PAGO`, `PRC_GENERAR_LIQUIDACION_CESION`, `PRC_REACTIVAR_LIQUIDACIONES`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P; D-17: Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA; D-25: RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09).

### RN-NEW-79 · Tras reactivar el pago se traslada el límite de indemnización y se borra la liquidación negativa

`validacion_campo` · `directa` · confianza alta · F8

**Descripción:** Tras reactivar el pago consulta LMTES_IND_RSGOS (LIR_LMTE_INDMNZCION) por solicitud y fecha de mora; si es 0 error que levanta; si no, actualiza LIR_NMRO_PLZA a la nueva póliza. También verifica factura negativa con VERIFICAR_FACTURA_N y, si existe ('S'), borra su liquidación con BORRAR_LIQUIDACION_NEG para que no se cobre a la nueva póliza.
**Por qué se clasificó así:** Límite de indemnización y factura negativa tras reactivar el pago.

**Condición en la forma:**
```sql
SELECT L.LIR_LMTE_INDMNZCION INTO V_LIMITE FROM LMTES_IND_RSGOS L WHERE LIR_NMRO_ITEM = :SOLICITUD AND LIR_FCHA_MRA = FECHA_MORA; V_LIMITE = 0 | V_TIENE = 'S' -> BORRAR_LIQUIDACION_NEG
```

**Mensaje al usuario:** No existe límite de pagos para la solicitud y fecha de Mora | Error actualizando el límite de la póliza. | Error registrando factura negativa. 
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `LMTES_IND_RSGOS`
**Se implementa en:** `PRC_VALIDAR_LIMITES_DEUDAS`, `PRC_ACTUALIZAR_LIMITE_POLIZA`, `PRC_ELIMINAR_FACTURA_NEGATIVA`

### RN-NEW-80 · El ingreso del básico en la nueva póliza usa la fecha de ingreso original del riesgo

`integracion` · `directa` · confianza alta · F8

**Descripción:** Ingreso del básico en la nueva póliza: la fecha es la de ingreso del riesgo (fecha_ingreso_seg) con hora fija 01:09:00; prepara certificado con certificados(...) para el período de GLOBAL.PERIODO (error de certificados es mensaje que levanta) y por cada registro RAV llama PRC_NOVEDADES con novedad de ingreso, tasa especial 'SI' y valor anterior 0, seguido de CESION_CON. Mensaje con 'restringido' es informativo; otro mensaje es error que levanta. Si falla fecha_ingreso_seg: 'No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.'
**Por qué se clasificó así:** Ingreso del básico en la nueva póliza. Hora fija 01:09:00 y tasa especial 'SI' deben ser configurables.

**Condición en la forma:**
```sql
FECHA_NOVEDAD := TO_DATE(DIA||'/'||MES||'/'||AÑO||' 01:09:00','DD/MM/YYYY HH:MI:SS'); PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD, POLIZA, ..., FECHA_NOVEDAD, :AMP.APR_CDGO_AMPRO, :RVL_CNCPTO_VLOR, 0, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDAD_INGRESO, ENTRO, ..., 'SI','SI', :GLOBAL.PERIODO, ...); CESION_CON(...)
```

**Mensaje al usuario:** No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `CRTFCDOS`
**Se implementa en:** `PRC_VALIDAR_FECHA_INGRESO_CESION`, `PRC_INGRESAR_BASICO_CESION`
**Preguntas abiertas:** D-16: Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.P; D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametr

### RN-NEW-84 · Los amparos adicionales vigentes pasan a la nueva póliza con sus últimos valores y fecha de ingreso

`integracion` · `directa` · confianza media · F8

**Descripción:** Ingreso de amparos adicionales vigentes (APR_ESTDO_AMPRO = 'V', tipo 'A') en la nueva póliza con los últimos valores históricos (excepto '02' y '03') y la fecha de ingreso original del amparo (REN_TPO_NVDAD = '01'; si falta: error). Para el anexo con tarificación externa (hogar): la fecha es el primer día del período, no se ingresa si la solicitud está siniestrada y se valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora, Mantis 43578; otro rechazo detiene el amparo); luego se conserva la fecha de ingreso del básico. Cada valor se ingresa con PRC_NOVEDADES y se copian las cuotas con INGRESA_CUOTAS_AMPARO.
**Por qué se clasificó así:** Ingreso de adicionales vigentes en la nueva póliza; rechazo 73 ignorado (Mantis 43578). Confianza media.

**Condición en la forma:**
```sql
CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
```

**Mensaje al usuario:** NO se encontro fecha de ingreso del amparo 
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `AMPROS_PRDCTO`, `RSGOS_RCBOS_AVLOR`, `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_VALIDAR_ADICIONALES_CESION`, `PRC_INGRESAR_ADICIONALES_CESION`

### RN-NEW-86 · Al cerrar la cesión se actualiza la póliza de la solicitud, se graba la novedad y se confirma

`persistencia` · `directa` · confianza alta · F8

**Descripción:** Cierre de la cesión: actualiza SLCTDES_ESTDIOS.SES_NMRO_PLZA a la nueva póliza (Estcore-4126 / ESTCORE-9216, 15/10/2021); si no encuentra fila por SES_NMRO la busca por ARRNDTRIOS.ARR_SES_NMRO. Luego PRC_GRABA_NOVEDAD(06), COMMIT e informa 'Cesión de Contrato Realizada.'.
**Por qué se clasificó así:** Cierre de la cesión: actualiza la póliza de la solicitud y PRC_GRABA_NOVEDAD(06).

**Condición en la forma:**
```sql
UPDATE SLCTDES_ESTDIOS SET SES_NMRO_PLZA = POLIZA WHERE SES_NMRO = :SOLICITUD; SQL%NOTFOUND -> ... WHERE SES_NMRO = (SELECT ARR_SES_NMRO FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = :SOLICITUD); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CESION)
```

**Mensaje al usuario:** Cesión de Contrato Realizada. | Error en la actualización de la póliza. | Error grabando la novedad.  
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `SLCTDES_ESTDIOS`, `ARRNDTRIOS`, `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_ACTUALIZAR_POLIZA_SOLICITUD`, `PRC_PERSISTIR_CESION`

## F9 (11)

### RN-NEW-15 · Se identifica el amparo de hogar y su valor asegurado vigente

`estado` · `directa` · confianza media · F9, F2

**Descripción:** Valor asegurado de hogar: AMPARO_HOGAR = el amparo con APR_TRFCION_EXTRNA = 'S' (la consulta no filtra por ramo; si hay más de uno o falla: error que levanta) y ASEGURADO_HOGAR_ANT = RVL_VLOR vigente > 0 de ese amparo para la solicitud (0 si no existe).
**Por qué se clasificó así:** Amparo de hogar (APR_TRFCION_EXTRNA = 'S') sin filtrar por ramo y valor asegurado anterior.

**Condición en la forma:**
```sql
SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO WHERE APR_TRFCION_EXTRNA = 'S'; SELECT RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMPARO_HOGAR AND RVL_NMRO_ITEM = :SOLICITUD AND RVL_VLOR > 0
```

**Mensaje al usuario:** Error en consulta del amparo..'||SQLERRM | Error al consultar el Valor Asegurado  
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`
**Tablas:** `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CARGAR_AMPARO_HOGAR`, `PRC_ORQUESTAR_CONSULTA_VALORES`

### RN-NEW-28 · Cada novedad abre su ventana y casi todas exigen estar en el módulo de Operación

`precondicion` · `adaptada` · confianza alta · F9, F8, F5, F10, F11, F13, F12, F7

**Descripción:** Despacho por novedad en HACER_COMMIT con restricción de módulo '2' (Operación): cambio de inmueble (07) abre PAGE_2 con datos de SES copiados a DRC; cesión (06) abre PAGE_4; modificación (03) abre PAGE_2/CG$PAGE_6 con datos copiados a DRC2; 15 ejecuta RETIRO_SEGURO_CUOTA; 17 abre PAGE_8; reingreso (05); y el retiro. Devolución (09) abre PAGE_5 y 10 abre PAGE_4/CG$PAGE_7 sin restricción de módulo. Si NOVEDADES no coincide con ninguna: 'No ha escogido el tipo de novedad que desea realizar. '. Al final restablece los GLOBAL de códigos de novedad.
**En la API:** Cada operación valida su módulo: cambio de inmueble (07), cesión (06), modificación (03), retiro de cuota (15), dirección (17), reingreso (05), retiro (02) e ingreso (01) solo con p_codigo_modulo = '2'; devolución (09) y 10 sin restricción. Mensajes sugeridos: 'El/La <operación> debe hacerse desde el módulo de Operación.' Una novedad desconocida se rechaza con 'No ha escogido el tipo de novedad que desea realizar.'
**Por qué se clasificó así:** Despacho por novedad de la pantalla; queda la restricción de módulo por operación. GLOBAL de códigos descartados.

**Condición en la forma:**
```sql
:PARAMETER.P_CODIGO_MODULO != '2' para 07, 06, 03, 15, 17, 05, 02, 01
```

**Mensaje al usuario:** El cambio de Inmueble debe hacerse desde el módulo de Operación. | La cesión de Contratos debe hacerse desde el módulo de Operación. | La Modificación de Datos debe hacerse desde el módulo de Operación. | El retiro del seguro de la cuota debe hacerse desde el módulo de Operación. | El ingreso de la dirección de riesgo debe hacerse desde el módulo de Operación. | El reingreso al seguro debe hacerse desde el módulo de Operación. | No ha escogido el tipo de novedad que desea realizar. 
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L1321-L1334`
**Se implementa en:** `PRC_VALIDAR_ENTRADA_BASICA`, `PRC_VALIDAR_MODULO`
**Preguntas abiertas:** D-03: RN-001 deja 04, 10, 15 y 17 sin tocar, pero RN-NEW-28 exige modulo '2' para 15, 17, 03, 06

### RN-023 · El cambio de inmueble solo se permite para el amparo básico

`precondicion` · `directa` · confianza alta · F9

**Descripción:** El cambio de inmueble solo puede realizarse para el amparo básico '01'.
**Por qué se clasificó así:** Cambio de inmueble solo para el amparo '01'.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO != '01'
```

**Mensaje al usuario:** El Cambio de Inmueble sólo puede realizarse para el Amparo Básico.
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Se implementa en:** `PRC_VALIDAR_AMPARO_BASICO`

### RN-010 · En el cambio de inmueble con novedad jurídica el canon no puede aumentar

`estado` · `directa` · confianza alta · F9

**Descripción:** En CAMBIO_INMUEBLE, para cada registro con RVL_VLOR != NUEVO_VALOR (desde el segundo): si NOVEDAD_JURIDICO_AMPARO = 1 y concepto '01', el canon no puede aumentar; si disminuye ejecuta PR_CORREGIR_LIQUIDACION (error del procedimiento levanta). El catálogo la ubica también en F6, pero AUMENTO_SEGURO no la contiene; solo está en CAMBIO_INMUEBLE.
**Por qué se clasificó así:** El catálogo la ubicaba también en F6, solo existe en CAMBIO_INMUEBLE.

**Condición en la forma:**
```sql
Juridico := NOVEDAD_JURIDICO_AMPARO(...) = 1 AND :RVL_CNCPTO_VLOR = '01' AND :NUEVO_VALOR > :RVL_VLOR
```

**Mensaje al usuario:** La solicitud está siniestrada. El canon no puede ser mayor al actual.
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Se implementa en:** `PRC_VALIDAR_VALORES_CAMBIO`, `PRC_CORREGIR_LIQUIDACION_CANON`

### RN-011 · Un canon que sube más de 40% exige confirmar reestudio y queda auditado

`precondicion` · `adaptada` · confianza alta · F9

**Descripción:** Sin novedad jurídica y concepto '01': si NUEVO_VALOR > RVL_VLOR + RVL_VLOR*40/100 pregunta si continúa por necesitar reestudio. Si acepta, registra insertar_auditoria con motivo 'Pasa el porcentaje permitido' y tipo GLOBAL.NOVEDAD_CAMBIO; si no, RETURN. No se aplica en AUMENTO_SEGURO. La constante 40 está embebida.
**En la API:** Sin novedad jurídica y concepto '01': si NUEVO_VALOR > RVL_VLOR * 1.40 se exige p_acepta_reestudio = 'S'; si no, se rechaza con 'El canon puede aumentar sólo un 40% más del actual...'. Con aceptación se audita 'Pasa el porcentaje permitido'. El 40 debe ser parámetro configurable.
**Por qué se clasificó así:** Pregunta de confirmación pasa a parámetro; constante embebida.

**Condición en la forma:**
```sql
PORCENTAJE := :RVL_VLOR + (:RVL_VLOR * 40 / 100); :NUEVO_VALOR > PORCENTAJE
```

**Mensaje al usuario:** El canon puede aumentar sólo un 40% más del actual. Para realizar este aumento la solicitud necesita Reestudio. Desea continuar? 
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Se implementa en:** `PRC_VALIDAR_VALORES_CAMBIO`, `PRC_AUDITAR_NOVEDAD`, `PRC_PERSISTIR_VALORES_CAMBIO`
**Preguntas abiertas:** D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametr

### RN-024 · El valor asegurado del cambio de inmueble no puede ser cero

`validacion_campo` · `directa` · confianza alta · F9

**Descripción:** El valor asegurado (NUEVO_VALOR del registro actual de RAV) no puede ser cero; error que levanta.
**Por qué se clasificó así:** Valor asegurado no cero en cambio de inmueble.

**Condición en la forma:**
```sql
:NUEVO_VALOR = 0
```

**Mensaje al usuario:** El Valor Asegurado no puede ser cero.
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Se implementa en:** `PRC_VALIDAR_VALORES_CAMBIO`

### RN-025 · La dirección del nuevo inmueble es obligatoria para aplicar el cambio de inmueble

`precondicion` · `directa` · confianza alta · F9

**Descripción:** DRC.APLICAR: la dirección del nuevo inmueble es obligatoria; si falta, error sin levantar; si no, ejecuta CAMBIO_INMUEBLE y cierra PAGE_3.
**Por qué se clasificó así:** Dirección del nuevo inmueble obligatoria.

**Condición en la forma:**
```sql
:DRC.DIRECCION IS NULL
```

**Mensaje al usuario:** No se puede realizar el Cambio de Inmueble. Debe digitar la Dirección del Nuevo Inmueble.
**Origen en la forma:** WHEN-BUTTON-PRESSED (DRC.APLICAR) · `fmt:L978-L988; doc:L857-L883`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA`

### RN-NEW-71 · El cambio de inmueble registra la nueva dirección y la novedad si no hay error

`persistencia` · `directa` · confianza alta · F9

**Descripción:** Al final llama INMUEBLE(solicitud, fecha con hora, ciudad, dirección, teléfono, estrato, mensaje, usuario, amparo, ramo, póliza, clase, NOVEDAD_CAMBIO, ASEGURADO, área) con los datos de DRC y, sin mensaje, PRC_GRABA_NOVEDAD(07) + COMMIT, 'Cambio de Inmueble Realizado.' y cierra PAGE_2 (DRC.APLICAR cierra PAGE_3). Con mensaje: error que levanta. Cierra con NEXT_ITEM y limpia GLOBAL.DIRECCION.
**Por qué se clasificó así:** INMUEBLE con novedad 07 y PRC_GRABA_NOVEDAD(07).

**Condición en la forma:**
```sql
INMUEBLE(:SOLICITUD,FECHA_NOVEDAD,:DRC.DIV_PLTCA_INMBLE,:DRC.DIRECCION,:DRC.TELEFONO,:DRC.ESTRATO_INMBLE,MENSAJE,...,:GLOBAL.NOVEDAD_CAMBIO,ASEGURADO,:DRC.DI_AREA); MENSAJE IS NULL -> PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CAMBIO); COMMIT
```

**Mensaje al usuario:** Cambio de Inmueble Realizado. | Error grabando la novedad.  
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_REGISTRAR_INMUEBLE`, `PRC_ORQUESTAR_CAMBIO_INMUEBLE`

### RN-026-CI · Con anexo de hogar el cambio de inmueble lo retira siempre antes de continuar

`integracion` · `directa` · confianza media · F9

**Descripción:** Si el riesgo tiene anexo de hogar (amparo con APR_TRFCION_EXTRNA = 'S' en RSGOS_VGNTES_AMPRO) el cambio de inmueble ejecuta PRC_VALIDA_MANUAL con concepto '26' y luego retira SIEMPRE el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente (GGM 26/08/2016: según optimización siempre debe retirarse). No consulta FUN_SERVICIO_ASISTENCIA como indica el catálogo; el rechazo devuelto se ignora. Los mensajes de PRC_NOVEDADES con 'restringido' son informativos.
**Por qué se clasificó así:** Retiro siempre del anexo de hogar (GGM 26/08/2016). No consulta FUN_SERVICIO_ASISTENCIA; el rechazo devuelto se ignora. Confianza media.

**Condición en la forma:**
```sql
SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :SOLICITUD AND A.APR_TRFCION_EXTRNA = 'S' -> PRC_NOVEDADES(..., V_AMPARO_HOGAR, CONCEPTO, VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
```

**Mensaje al usuario:** Error consultando validaciones para el anexo de hogar. | Error consultando anexo de hogar 
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_VALIDAR_ANEXO_HOGAR_CAMBIO`, `PRC_RETIRAR_ANEXO_HOGAR`

### RN-NEW-69 · El cambio de inmueble valida cada valor y lo aplica como una novedad de aumento

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Por cada registro RAV (cambio de inmueble) llama PRC_VALIDA_MANUAL con NOVEDAD_CAMBIO (ENTRO = 0). Con rechazo muestra 'No se puede realizar el cambio de inmueble. '||DESCRIPCION y pregunta 'Desea Rechazar la novedad ? '. Si no se rechaza, ejecuta PRC_NOVEDADES con NOVEDAD_AUMENTO (no con NOVEDAD_CAMBIO) cuando RVL_VLOR != NUEVO_VALOR. Registra auditoría con GLOBAL.NOVEDAD_AUMENTO.
**En la API:** En cambio de inmueble, por cada concepto se ejecuta PRC_VALIDA_MANUAL con novedad 07. Con rechazo se devuelve 'No se puede realizar el cambio de inmueble. <descripción>' y la operación se rechaza o se registra el rechazo según el parámetro p_rechazar_novedad. Si no se rechaza, PRC_NOVEDADES con novedad de aumento cuando RVL_VLOR != NUEVO_VALOR.
**Por qué se clasificó así:** H: usa NOVEDAD_AUMENTO en PRC_NOVEDADES y en la auditoría; pregunta pasa a parámetro; decisión pendiente de la persona.

**Condición en la forma:**
```sql
PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDAD_AUMENTO, ...)
```

**Mensaje al usuario:** No se puede realizar el cambio de inmueble. '||DESCRIPCION | Desea Rechazar la novedad ? 
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Tablas:** `RCHZOS_NVDDES`
**Se implementa en:** `PRC_DECIDIR_RECHAZO`, `PRC_VALIDAR_MANUAL_CAMBIO`, `PRC_AUDITAR_NOVEDAD`, `PRC_PERSISTIR_VALORES_CAMBIO`
**Preguntas abiertas:** D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONT; D-11: RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 c; D-12: RN-NEW-69: en cambio de inmueble la forma ejecuta PRC_NOVEDADES con novedad de aumento (04

### RN-NEW-70 · El cambio de inmueble retira los amparos adicionales del ramo salvo el de hogar

`integracion` · `adaptada` · confianza alta · F9

**Descripción:** Tras los valores, retira los amparos adicionales del ramo (APR_TPO_AMPRO = 'A' y NVL(APR_TRFCION_EXTRNA,'N') = 'N'; el hogar queda fuera) con PRC_VALIDA_MANUAL y PRC_NOVEDADES de retiro por cada concepto vigente. Tipo de rechazo 'E' error; otros preguntan 'Desea Continuar ?' y luego rechazo. Actualiza GLOBAL.PERIODO con TRAER_FECHA. Mensajes con 'restringido' son informativos; otros errores levantan.
**En la API:** Tras los valores, se retiran los amparos adicionales del ramo (APR_TPO_AMPRO = 'A' y sin tarificación externa) por concepto con PRC_NOVEDADES de retiro. Rechazo tipo 'E': se rechaza; otro tipo: continúa solo con confirmación 'S'.
**Por qué se clasificó así:** Pregunta 'Desea Continuar?' pasa a parámetro.

**Condición en la forma:**
```sql
CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND NVL(APR_TRFCION_EXTRNA,'N') = 'N' -> PKG_OPERACION.PRC_NOVEDADES(..., :GLOBAL.NOVEDAD_RETIRO, ...)
```

**Mensaje al usuario:** No se puede realizar el retiro al seguro. '||DESCRIPCION||' Desea Continuar ?
**Origen en la forma:** CAMBIO_INMUEBLE · `fmt:L4814-L5521; doc:L857-L883`
**Tablas:** `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_DECIDIR_RECHAZO`, `PRC_VALIDAR_MANUAL_ADICIONALES`, `PRC_RETIRAR_ADICIONALES_CAMBIO`
**Preguntas abiertas:** D-10: RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONT

## F10 (9)

### RN-031 · Sin fecha de retiro del amparo de cláusula penal no se permite la devolución

`precondicion` · `directa` · confianza alta · F10

**Descripción:** El amparo de cláusula penal debe estar retirado: FECHA_RETIRO_SEG(solicitud, póliza, clase, ramo, amparo) debe devolver una fecha; si es nula, error que levanta.
**Por qué se clasificó así:** El amparo de cláusula penal debe estar retirado (FECHA_RETIRO_SEG con fecha).

**Condición en la forma:**
```sql
V_FCHA_RTRO_CP IS NULL
```

**Mensaje al usuario:** El amparo de clausula penal no se encuentra retirado, no puede realizar la devolución.
**Origen en la forma:** UP_VLDAR_DVLCION_PRMAS · `fmt:L13964-L14085; doc:L884-L900`
**Se implementa en:** `PRC_VALIDAR_CP_RETIRADA`

### RN-047 · Una tasa de riesgo nula o en cero impide la devolución de primas

`precondicion` · `directa` · confianza alta · F10

**Descripción:** La tasa del riesgo se lee de RSGOS_VGNTES_AMPRO.RVA_TSA_AMPRO (vigente) o, si no hay, de la última modificación (por fecha) en RSGOS_RCBOS_AMPRO; si tampoco existe, el riesgo no está asegurado por el amparo (error que levanta); otros errores: '1.Error en la consulta de la tasa' o '2.Error en la consulta de la tasa'. Si la tasa es 0 o nula no se permite la devolución. Si es válida ejecuta DEVOLUCION_PRIMAS y cierra PAGE_5 (Mantis 27529, GGM 02/07/2014).
**Por qué se clasificó así:** Tasa del riesgo no cero para devolver (Mantis 27529).

**Condición en la forma:**
```sql
NVL(TASA,0) = 0
```

**Mensaje al usuario:** La tasa del riesgo es cero, No puede realizar devoluciones.. | No puede realizar la devolución, el riesgo no esta asegurado por este amparo,  '||:AMP.APR_CDGO_AMPRO
**Origen en la forma:** WHEN-BUTTON-PRESSED (DEV.APLICAR_DEV) · `fmt:L2238-L2287; doc:L884-L900`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `RSGOS_RCBOS_AMPRO`
**Se implementa en:** `PRC_VALIDAR_TASA_DEVOLUCION`

### RN-027 · Con la cláusula penal la devolución no puede ser menor a 1 peso

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** Con amparo '13' (Cláusula Penal, GD527-128, 07/02/2023) la devolución no puede ser menor a 1 peso.
**Por qué se clasificó así:** Amparo 13: devolución no menor a 1 peso (GD527-128).

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '13' AND :DEV.DEVOLUCION < 1
```

**Mensaje al usuario:** No se puede registrar la devolución, el valor ingresado es menor a 1 peso.
**Origen en la forma:** UP_VLDAR_DVLCION_PRMAS · `fmt:L13964-L14085; doc:L884-L900`
**Se implementa en:** `PRC_VALIDAR_CP_VALOR`

### RN-028 · La devolución no puede superar la prima neta de referencia del amparo

`validacion_campo` · `directa` · confianza alta · F10

**Descripción:** La prima neta de referencia sale de RSGOS_VGNTES_AVLOR.RVL_PRIMA_NETA (amparo, concepto del RAV actual, solicitud, póliza, ramo, clase) y, si no existe, de RSGOS_RCBOS_NVDAD.REN_VLOR_DFRNCIA con REN_TPO_NVDAD = '11' (cuota de la prima del amparo); si tampoco, 0. La devolución no puede superar esa prima, salvo que la prima sea 0.
**Por qué se clasificó así:** La devolución no supera la prima neta de referencia, salvo que la prima sea 0.

**Condición en la forma:**
```sql
:DEV.DEVOLUCION > V_VLOR_PRMA AND V_VLOR_PRMA <> 0
```

**Mensaje al usuario:** No se puede registrar la devolución, el valor ingresado supera el valor de la prima.
**Origen en la forma:** UP_VLDAR_DVLCION_PRMAS · `fmt:L13964-L14085; doc:L884-L900`
**Tablas:** `RSGOS_VGNTES_AVLOR`, `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_VALIDAR_CP_VALOR`

### RN-029 · La devolución de cláusula penal no se permite pasado un año desde el ingreso del amparo

`estado` · `directa` · confianza alta · F10

**Descripción:** La fecha de ingreso del amparo 13 se toma de RSGOS_VGNTES_NVDDES (RIVN_TPO_NVDAD = '01') o, si no existe, de RSGOS_RCBOS_NVDAD. Si no es nula y SYSDATE >= ADD_MONTHS(fecha ingreso, 12) no se permite la devolución. Solo se evalúa si la devolución no superó la prima.
**Por qué se clasificó así:** Amparo 13 ingresado hace 12 meses o más no admite devolución.

**Condición en la forma:**
```sql
V_FCHA_INGRSO_CP IS NOT NULL AND TRUNC(SYSDATE) >= TRUNC(ADD_MONTHS(V_FCHA_INGRSO_CP,12))
```

**Mensaje al usuario:** No se puede generar la devolución el amparo fue ingresado hace mas de un año.
**Origen en la forma:** UP_VLDAR_DVLCION_PRMAS · `fmt:L13964-L14085; doc:L884-L900`
**Tablas:** `RSGOS_VGNTES_NVDDES`, `RSGOS_RCBOS_NVDAD`
**Se implementa en:** `PRC_VALIDAR_CP_ANTIGUEDAD`

### RN-030 · Con siniestros del amparo de cláusula penal en la solicitud no se permite la devolución

`estado` · `directa` · confianza alta · F10

**Descripción:** Cuenta siniestros de la solicitud con el amparo 13 en AVSOS_SNSTROS + AMPROS_SNSTROS (misma póliza, ramo y clase); si hay alguno no se permite la devolución.
**Por qué se clasificó así:** Amparo 13 con siniestro no admite devolución.

**Condición en la forma:**
```sql
V_TNE_SNSTRO_CP > 0
```

**Mensaje al usuario:** No se puede registrar la devolución, la solicitud presenta siniestro.
**Origen en la forma:** UP_VLDAR_DVLCION_PRMAS · `fmt:L13964-L14085; doc:L884-L900`
**Tablas:** `AVSOS_SNSTROS`, `AMPROS_SNSTROS`
**Se implementa en:** `PRC_VALIDAR_CP_SINIESTROS`

### RN-048 · Se validan las primas antes de exigir que el valor de devolución no sea nulo

`precondicion` · `directa` · confianza alta · F10

**Descripción:** DEV.APLICAR_DEV ejecuta primero UP_VLDAR_DVLCION_PRMAS y luego exige el valor de devolución; si es nulo, error sin levantar. Orden relevante: las validaciones de UP_VLDAR corren antes de la verificación de nulo.
**Por qué se clasificó así:** Valor de devolución obligatorio. En la forma se valida después de UP_VLDAR; en la API va antes (fail fast).

**Condición en la forma:**
```sql
:DEV.DEVOLUCION IS NULL
```

**Mensaje al usuario:** No se puede realizar la Devolución de primas. Debe digitar el valor de la devolución.
**Origen en la forma:** WHEN-BUTTON-PRESSED (DEV.APLICAR_DEV) · `fmt:L2238-L2287; doc:L884-L900`
**Se implementa en:** `PRC_VALIDAR_DATOS_DEVOLUCION`

### RN-NEW-87 · Una devolución mayor a 200000 requiere confirmación; si se rechaza, no se ejecuta

`validacion_campo` · `adaptada` · confianza alta · F10, F11

**Descripción:** VALIDAR_DEVOLUCION se invoca al validar DEV.DEVOLUCION y DEVO.DEVOLUCION_POL y de nuevo dentro de DEVOLUCION_PRIMAS y DEVOLUCION_PRIMAS_POLIZA. Si el valor supera 200000 pregunta por alerta 'Está intentando hacer una devolución que supera el valor permitido ... Desea continuar?'; Sí devuelve 'S' y No 'N'. Cualquier otro valor devuelve 'S'. Si responde No, el procedimiento de devolución no se ejecuta (sin mensaje). La constante 200000 está embebida.
**En la API:** Si el valor de la devolución supera 200000 se exige el parámetro p_confirma_devolucion_alta = 'S'; si no viene, se rechaza con 'Está intentando hacer una devolución que supera el valor permitido. Está realizando una devolución por <valor>.' Aplica a devolución de primas y a devolución por póliza.
**Por qué se clasificó así:** Pregunta Sí/No pasa a parámetro. La constante 200000 debe ser configurable.

**Condición en la forma:**
```sql
P_VALOR > 200000 -> SHOW_ALERT('MSG_PREGUNTA') = ALERT_BUTTON1 -> 'S' ELSE 'N'
```

**Mensaje al usuario:** Está intentando hacer una devolución que supera el valor permitido. Está realizando una devolución por '||p_valor ||'. Desea continuar?
**Origen en la forma:** VALIDAR_DEVOLUCION | WHEN-VALIDATE-ITEM (DEV.DEVOLUCION) | WHEN-VALIDATE-ITEM (DEVO.DEVOLUCION_POL) · `fmt:L12138-L12159; fmt:L2214-L2222; fmt:L3392-L3401`
**Se implementa en:** `PRC_VALIDAR_DATOS_DEVOLUCION`, `PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA`
**Preguntas abiertas:** D-18: Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametr

### RN-NEW-88 · La devolución de primas por solicitud exige razón y registra la novedad si no hay error

`integracion` · `directa` · confianza alta · F10

**Descripción:** DEVOLUCION_PRIMAS (si VALIDAR_DEVOLUCION = 'S'): la razón de la devolución (:RAZON) es obligatoria; llama PKG_OPERACION.PRC_DEV_PRIMAS(solicitud, póliza, sucursal, compañía, FECHA_NVDAD, clase, ramo, valor, mensaje, usuario, NOVEDAD_DEVOLUCION, amparo, módulo, razón, APR_TRFCION_EXTRNA). Con mensaje: error que levanta; sin mensaje: PRC_GRABA_NOVEDAD(09), COMMIT y 'Devolución de Primas Realizada.' (con tipo 'E', raise FALSE). Comentario: positivo descuenta de la póliza y negativo reintegra.
**Por qué se clasificó así:** Razón obligatoria, PKG_OPERACION.PRC_DEV_PRIMAS y PRC_GRABA_NOVEDAD(09).

**Condición en la forma:**
```sql
:RAZON IS NULL | PKG_OPERACION.PRC_DEV_PRIMAS(...) MENSAJE IS NOT NULL
```

**Mensaje al usuario:** No ha incluido la razón por la cual hace la devolución de la prima | Devolución de Primas Realizada. | No se pudo realizar la devolución de primas. 
**Origen en la forma:** DEVOLUCION_PRIMAS · `fmt:L7167-L7205; doc:L884-L900`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_VALIDAR_DATOS_DEVOLUCION`, `PRC_DEVOLVER_PRIMAS_RUTINA`, `PRC_ORQUESTAR_DEVOLUCION`

## F11 (3)

### RN-049 · La devolución por póliza exige indicar la póliza y el valor a devolver

`precondicion` · `directa` · confianza alta · F11

**Descripción:** DEVO.APLICAR_DEV_POL exige póliza y valor de devolución; falta de póliza: 'Por favor ingrese la póliza.'; falta de valor: error sin levantar. Si están, ejecuta DEVOLUCION_PRIMAS_POLIZA y cierra PAGE_7.
**Por qué se clasificó así:** Póliza y valor de devolución obligatorios en la devolución por póliza.

**Condición en la forma:**
```sql
:DEVO.AGENCIA IS NULL | :DEVO.DEVOLUCION_POL IS NULL
```

**Mensaje al usuario:** Por favor ingrese la póliza. | No se puede realizar la Devolución de primas. Debe digitar el valor de la devolución.
**Origen en la forma:** WHEN-BUTTON-PRESSED (DEVO.APLICAR_DEV_POL) · `fmt:L3417-L3429; doc:L901-L914`
**Se implementa en:** `PRC_VALIDAR_POLIZA_DEVOLUCION`, `PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA`

### RN-046 · La póliza de devolución debe existir con la misma compañía y sucursal del usuario

`validacion_campo` · `directa` · confianza alta · F11

**Descripción:** DEVO.AGENCIA: la póliza debe existir en PLZAS con la misma compañía y sucursal del parámetro; si no, informa error sin levantar el trigger (raise FALSE). Obtiene el nombre con PK_TERCEROS.F_NOMBRES.
**Por qué se clasificó así:** La póliza debe existir para la compañía y sucursal. En la forma solo informa (raise FALSE); en la API se rechaza.

**Condición en la forma:**
```sql
NO_DATA_FOUND en PLZAS WHERE POL_NMRO_PLZA = :DEVO.AGENCIA AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
```

**Mensaje al usuario:** La Póliza digitada no existe.
**Origen en la forma:** WHEN-VALIDATE-ITEM (DEVO.AGENCIA) · `fmt:L3354-L3373; doc:L901-L914`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_DEVOLUCION`

### RN-NEW-89 · La devolución de primas por póliza exige razón y registra la novedad si no hay error

`integracion` · `directa` · confianza alta · F11

**Descripción:** DEVOLUCION_PRIMAS_POLIZA (si VALIDAR_DEVOLUCION(:DEVOLUCION_POL) = 'S'): exige :RAZON_POL; calcula FECHA con TRAER_FECHA y llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(póliza, sucursal, compañía, fecha, clase, ramo, valor, mensaje, usuario, NOVEDAD_DEVOLUCION, '01', módulo, razón). Con mensaje: error que levanta; sin mensaje: PRC_GRABA_NOVEDAD(10), COMMIT y 'Devolución de Primas Realizada.'.
**Por qué se clasificó así:** Razón obligatoria, PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA y PRC_GRABA_NOVEDAD(10). Concepto '01' embebido.

**Condición en la forma:**
```sql
:RAZON_POL IS NULL | MENSAJE IS NOT NULL tras PRC_DEV_PRIMAS_POLIZA
```

**Mensaje al usuario:** No ha incluido la razón por la cual hace la devolución de la prima | Devolución de Primas Realizada. | No se pudo realizar la devolución de primas. Consulte al administrador del sistema. 
**Origen en la forma:** DEVOLUCION_PRIMAS_POLIZA · `fmt:L11545-L11581; doc:L901-L914`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA`, `PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA`, `PRC_ORQUESTAR_DEVOLUCION_POLIZA`

## F12 (2)

### RN-NEW-61 · El retiro de cuota deja su rastro en el historial de cuotas y registra la novedad 15

`persistencia` · `directa` · confianza alta · F12

**Descripción:** En el retiro de cuota, tras PRC_NOVEDADES borra y reinserta el rastro en NVDDES_CTA (borra tipo '01' de la fecha; inserta con tipo GLOBAL.NOVEDAD_RETIRO = '04'). Si hay DUP_VAL_ON_INDEX actualiza buscando tipo GLOBAL.NOVEDAD_INGRESO, que no coincide con el insertado. Al final PRC_GRABA_NOVEDAD('15'), COMMIT y 'Retiro del Seguro Realizado.'.
**Por qué se clasificó así:** H: en DUP_VAL_ON_INDEX busca tipo de ingreso, no el insertado ('04'); decisión pendiente de la persona.

**Condición en la forma:**
```sql
DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD; INSERT INTO NVDDES_CTA (...) VALUES (..., :GLOBAL.NOVEDAD_RETIRO, :FECHA_NVDAD, CERTIFICADO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE)
```

**Mensaje al usuario:** Error guardando rastro del retiro de la cuota de administración. | Retiro del Seguro Realizado.
**Origen en la forma:** RETIRO_SEGURO_CUOTA · `fmt:L11586-L11929; doc:L922-L928`
**Tablas:** `NVDDES_CTA`
**Se implementa en:** `PRC_GUARDAR_RASTRO_CUOTA_RETIRO`, `PRC_ORQUESTAR_RETIRO_CUOTA`
**Decisiones del aprobador:** DA-15: tipo de novedad buscado ante `DUP_VAL_ON_INDEX` (D-15)

### RN-NEW-60 · El retiro de cuota de administración se ejecuta como un aumento a cero

`precondicion` · `directa` · confianza alta · F12

**Descripción:** RETIRO_SEGURO_CUOTA solo actúa con amparo '01' (con otro amparo solo navega). Recorre todos los amparos del ramo pero únicamente el concepto '02' (cuota de administración) de RSGOS_VGNTES_AVLOR. Si hay novedad jurídica muestra 'La solicitud se encuentra siniestrada.' como error sin levantar (usa la variable AMPARO aún sin asignar). Fuerza GLOBAL.NOVEDAD_RETIRO := '04' antes de PRC_NOVEDADES (MABO), es decir, el retiro de cuota se ejecuta como aumento a 0; el global se restablece a '02' al final de HACER_COMMIT.
**Por qué se clasificó así:** Retiro de cuota (F12). H: fuerza GLOBAL.NOVEDAD_RETIRO = '04'; usa AMPARO sin asignar en el mensaje de siniestro.

**Condición en la forma:**
```sql
:AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :GLOBAL.NOVEDAD_RETIRO, ...)
```

**Mensaje al usuario:** La solicitud se encuentra siniestrada. | No se puede realizar el retiro al seguro. '||DESCRIPCION||' Desea Continuar ?
**Origen en la forma:** RETIRO_SEGURO_CUOTA · `fmt:L11586-L11929; doc:L922-L928`
**Tablas:** `AMPROS_PRDCTO`, `RSGOS_VGNTES_AVLOR`, `RCHZOS_NVDDES`
**Se implementa en:** `PRC_VALIDAR_RETIRO_CUOTA`, `PRC_VALIDAR_MANUAL_CUOTA`, `PRC_RETIRAR_CUOTA_ADMIN`, `PRC_ORQUESTAR_RETIRO_CUOTA`
**Preguntas abiertas:** D-15: RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04');

## F13 (3)

### RN-005 · Sin dirección registrada solo se permite digitarla con novedad 17 y módulo 2

`precondicion` · `adaptada` · confianza alta · F13

**Descripción:** Si no hay dirección de riesgo ('R'), ni 'E', ni por ARRNDTRIOS: con NOVEDADES = 17 y módulo '2' se abre PAGE_8 / bloque DIR y, si DIR está vacío, se pide digitar la dirección (levanta). En cualquier otra novedad o módulo se exige haber ingresado la dirección antes (error que levanta). Cualquier otro error al consultar direcciones: 'ERROR AL CONSULTAR LA DIRECCIÓN. '||SQLERRM.
**En la API:** Si la solicitud no tiene dirección de riesgo ('R'), ni 'E', ni por ARRNDTRIOS: con novedad 17 y módulo '2' se permite continuar para registrar la dirección (la API exige los datos de dirección en la entrada); en cualquier otra novedad o módulo se rechaza con 'Debe hacer el ingreso de la dirección de riesgo.'
**Por qué se clasificó así:** La rama de abrir PAGE_8 se adapta a entrada de datos de dirección.

**Condición en la forma:**
```sql
NO_DATA_FOUND en DIRECCIONES tipo 'R', 'E' y por ARRNDTRIOS (ORDER BY DI_TPO_DRCCION DESC, ROWNUM = 1): IF :NOVEDADES = 17 AND :PARAMETER.P_CODIGO_MODULO = '2' THEN SHOW_WINDOW('PAGE_8'); GO_BLOCK('DIR') ELSE error
```

**Mensaje al usuario:** Debe digitar la dirección del riesgo. | Debe hacer el ingreso de la dirección de riesgo.
**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L929-L959`
**Tablas:** `DIRECCIONES`, `V_DIVISION_POLITICAS`, `ARRNDTRIOS`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_EXISTE`

### RN-NEW-32 · La novedad 17 solo abre la ventana de dirección si no existe dirección de riesgo

`precondicion` · `directa` · confianza alta · F13

**Descripción:** Novedad 17: si ya existe dirección de riesgo ('R') por DI_SOLICITUD = :ses_nmro se informa y no se abre la ventana; si no existe, abre PAGE_8 / DIR y, si DIR ya tiene dirección y ciudad, hace COMMIT.
**Por qué se clasificó así:** Novedad 17: si ya existe dirección 'R' se rechaza/informa; si no, se registra.

**Condición en la forma:**
```sql
SELECT di_direccion FROM direcciones WHERE di_solicitud = :ses_nmro AND di_tpo_drccion = 'R' -> encontrado
```

**Mensaje al usuario:** La dirección de riesgo existe. Si requiere actualizarla ingrese por la novedad de modificación de datos. | El ingreso de la dirección fue realizada.
**Origen en la forma:** HACER_COMMIT · `fmt:L11121-L11540; doc:L929-L959`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE`

### RN-NEW-93 · Al salir se exigen dirección y ciudad; si están completas se registra la novedad de ingreso

`precondicion` · `directa` · confianza alta · F13, F17

**Descripción:** DIR.SALIR_DIR: con dirección y ciudad no nulas ejecuta PRC_GRABA_NOVEDAD(17), COMMIT e informa 'El ingreso de la dirección fue realizada.' (con tipo 'E', raise FALSE); un error es 'Error grabando la novedad.  '||sqlerrm. Cierra PAGE_8 y vuelve a SLC. Si falta dirección o ciudad regresa a DIR.DI_DIVPOL_CODIGO y muestra error que levanta (el trigger no cierra la ventana).
**Por qué se clasificó así:** Dirección y ciudad obligatorias; luego PRC_GRABA_NOVEDAD(17).

**Condición en la forma:**
```sql
:DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL
```

**Mensaje al usuario:** El ingreso de la dirección fue realizada. | Debe digitar la dirección del riesgo. | Error grabando la novedad.  
**Origen en la forma:** WHEN-BUTTON-PRESSED (DIR.SALIR_DIR) · `fmt:L2178-L2195; doc:L929-L959`
**Tablas:** `PD_NOVEDADES_SEGURO`
**Se implementa en:** `PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA`, `PRC_ORQUESTAR_DIRECCION`

## F14 (1)

### RN-NEW-17 · Se reliquida el riesgo con la nueva tasa del amparo si hay código y descripción

`integracion` · `adaptada` · confianza media · F14

**Descripción:** TASAS.APLICAR: con CDGO_AMPRO y DSCRPCION_AMPRO no nulos llama ACTUALIZAR_TASA(amparo, ramo, sucursal, compañía, tasa, solicitud, clase, póliza, usuario, mensaje); si devuelve mensaje lo muestra como error (sin levantar), si no informa 'El riesgo ha sido reliquidado con la nueva tasa.'. Luego oculta PAGE_3. Si faltan datos informa que el código o la descripción del amparo es nulo. TASAS.CANCELAR cierra la ventana.
**En la API:** Reliquidación con nueva tasa (F14): el amparo y su descripción/código son obligatorios; si faltan se rechaza con 'El código o descripcion del amparo es nulo.'. Si vienen, se ejecuta ACTUALIZAR_TASA y se devuelve 'El riesgo ha sido reliquidado con la nueva tasa.' o el mensaje de error devuelto.
**Por qué se clasificó así:** Nace de botones APLICAR/CANCELAR; el cierre de la ventana se descarta.

**Condición en la forma:**
```sql
:TASAS.CDGO_AMPRO IS NOT NULL AND :TASAS.DSCRPCION_AMPRO IS NOT NULL -> ACTUALIZAR_TASA(...)
```

**Mensaje al usuario:** El riesgo ha sido reliquidado con la nueva tasa. | El código o descripcion del amparo es nulo. Favor ingrese los datos 
**Origen en la forma:** WHEN-BUTTON-PRESSED (TASAS.APLICAR) · `fmt:L1438-L1457; fmt:L1468-L1473; doc:L1405-L1458`
**Se implementa en:** `PRC_VALIDAR_DATOS_TASA`, `PRC_INVOCAR_ACTUALIZAR_TASA`, `PRC_ORQUESTAR_RELIQUIDAR_TASA`

## F17 (4)

### RN-026-DIR · Sin servicio de asistencia en la ciudad no se inserta la dirección de un riesgo con amparo externo

`validacion_campo` · `directa` · confianza alta · F17, F13

**Descripción:** PRE-INSERT de DIR: si el riesgo tiene amparo con APR_TRFCION_EXTRNA = 'S' en RSGOS_VGNTES_AMPRO y PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(ciudad) = 'N', no se permite insertar la dirección (SPPC 04/10/2012). Sin amparo de hogar (NO_DATA_FOUND) no valida.
**Por qué se clasificó así:** Dirección con amparo de hogar exige ciudad con convenio de asistencia (SPPC 04/10/2012).

**Condición en la forma:**
```sql
SELECT 1 FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :DIR.DI_SOLICITUD AND A.APR_TRFCION_EXTRNA = 'S' encontrado AND PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(:DIR.DI_DIVPOL_CODIGO) = 'N'
```

**Mensaje al usuario:** No puede realizar el ingreso de esta dirección. El riesgo tiene amparo de hogar y esta ciudad no tiene convenio de asistencia.
**Origen en la forma:** PRE-INSERT (DIR) · `fmt:L1881-L1911; doc:L1021-L1109`
**Tablas:** `RSGOS_VGNTES_AMPRO`, `AMPROS_PRDCTO`
**Se implementa en:** `PRC_VALIDAR_ANEXO_HOGAR_DIRECCION`

### RN-NEW-90 · Al insertar una dirección se asignan el usuario y la fecha de modificación

`auditoria` · `directa` · confianza alta · F17, F13

**Descripción:** PRE-INSERT de DIR asigna DI_USRIO = P_CODIGO_USUARIO y DI_FCHA_MDFCCION = SYSDATE antes de insertar.
**Por qué se clasificó así:** Usuario y fecha de modificación de la dirección. El usuario pasa a parámetro.

**Condición en la forma:**
```sql
:DIR.DI_USRIO := :PARAMETER.P_CODIGO_USUARIO; :DIR.DI_FCHA_MDFCCION := SYSDATE
```

**Origen en la forma:** PRE-INSERT (DIR) · `fmt:L1881-L1911; doc:L1021-L1109`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`

### RN-NEW-91 · Al confirmar, se inserta la dirección de riesgo de la solicitud

`persistencia` · `directa` · confianza alta · F17, F13

**Descripción:** Commit implícito del bloque DIR (tabla base DIRECCIONES filtrada por DI_TPO_DRCCION = 'R'; permiso INSERT = Sí): inserta una dirección de riesgo con los campos del bloque.
**Por qué se clasificó así:** Inserción de la dirección de riesgo (DIRECCIONES tipo 'R').

**Condición en la forma:**
```sql
INSERT INTO DIRECCIONES (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_USRIO, DI_SOLICITUD, DI_TPO_DRCCION, DI_FCHA_MDFCCION, DI_EXTNSION)
```

**Origen en la forma:** Commit implicito del bloque DIR · `doc:L1021; fmt:L1881-L1911`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_INSERTAR_DIRECCION_RIESGO`, `PRC_ORQUESTAR_DIRECCION`

### RN-NEW-92 · Al confirmar, se permite actualizar la dirección de riesgo, sin eliminarla ni consultarla

`persistencia` · `directa` · confianza baja · F17, F13

**Descripción:** Commit implícito del bloque DIR: el permiso UPDATE está habilitado sobre DIRECCIONES (tipo 'R'). No hay trigger de UPDATE; DELETE y QUERY no están permitidos.
**Por qué se clasificó así:** Actualización de la dirección de riesgo por permiso del bloque. Confianza baja: la forma no tiene trigger de UPDATE.

**Condición en la forma:**
```sql
UPDATE DIRECCIONES SET DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION WHERE DI_SOLICITUD = :DIR.DI_SOLICITUD AND DI_TPO_DRCCION = 'R'
```

**Origen en la forma:** Commit implicito del bloque DIR · `doc:L1021`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_ACTUALIZAR_DIRECCION_RIESGO`
**Preguntas abiertas:** D-27: RN-NEW-92 tiene confianza baja: la forma no tiene trigger de UPDATE de direcciones.

## F19 (9)

### RN-032 · La fecha de novedad es obligatoria

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** La fecha de novedad es obligatoria; se muestra error que levanta.
**Por qué se clasificó así:** Fecha de novedad obligatoria.

**Condición en la forma:**
```sql
:FECHA_NVDAD IS NULL
```

**Mensaje al usuario:** Ingrese la fecha de la Novedad.
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_FECHA_NOVEDAD`

### RN-033 · La fecha de novedad no puede ser anterior a la fecha de ingreso del canon

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** Si SES_FCHA_INGRSO no es nulo, la fecha de novedad no puede ser menor a la fecha de ingreso del canon; error que levanta y RETURN.
**Por qué se clasificó así:** Fecha de novedad no menor a la fecha de ingreso del canon.

**Condición en la forma:**
```sql
:SES.SES_FCHA_INGRSO IS NOT NULL AND :FECHA_NVDAD < :SES.SES_FCHA_INGRSO
```

**Mensaje al usuario:** La fecha de la novedad no puede ser menor a la del canón '||to_char(:SES.SES_FCHA_INGRSO,'dd/mm/yyyy')
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_FECHA_NOVEDAD`

### RN-034 · Sin fecha de ingreso, la fecha no puede ser anterior al canon ni a la fecha de la póliza

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** Si SES_FCHA_INGRSO es nulo y el concepto no es '01': con GLOBAL.fecha_canon no nulo, la fecha no puede ser anterior a esa fecha; si es nulo, no puede ser anterior a TRAER_FECHA(póliza, ramo, clase). Con fecha_canon no nulo el mensaje concatena v_fecha que en esa rama está sin asignar, así que el texto sale sin fecha.
**Por qué se clasificó así:** H: el mensaje concatena v_fecha sin asignar en la rama de fecha_canon; decisión pendiente de la persona.

**Condición en la forma:**
```sql
:SES.SES_FCHA_INGRSO IS NULL AND :rav.rvl_cncpto_vlor != '01' AND (trunc(:rav.FECHA_NVDAD) < to_date(:global.fecha_canon,'yyyymmdd') | :FECHA_NVDAD < TRAER_FECHA(:SES_NMRO_PLZA,:PARAMETER.P_CODIGO_RAMO,:PARAMETER.P_CODIGO_CLASE,MENSAJE))
```

**Mensaje al usuario:** La fecha de la novedad no debe ser menor a la del canón '||to_char(v_fecha,'dd/mm/yyyy')
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_FECHA_NOVEDAD`

### RN-035 · La fecha de novedad debe corresponder al día primero del mes

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** El día de la fecha de novedad debe ser 01. El día se obtiene con SUBSTR(TO_CHAR(:FECHA_NVDAD),1,2), por lo que depende del formato de fecha NLS de la sesión (DD primero).
**Por qué se clasificó así:** Día 01. H: SUBSTR(TO_CHAR(fecha),1,2) depende del NLS; en la API usar TO_CHAR(fecha,'DD').

**Condición en la forma:**
```sql
SUBSTR(TO_CHAR(:FECHA_NVDAD),1,2) != '01'
```

**Mensaje al usuario:** El día de la fecha de la novedad debe ser 01.
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_FECHA_NOVEDAD`

### RN-036 · El año de la fecha de novedad no puede ser anterior al año pasado

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** El año de la fecha no puede ser menor que el año actual menos 1.
**Por qué se clasificó así:** Año no menor al actual menos 1.

**Condición en la forma:**
```sql
TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYY')) < (TO_NUMBER(TO_CHAR(SYSDATE,'YYYY')) - 1)
```

**Mensaje al usuario:** La fecha de la novedad es menor a la permitida para el período.
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_FECHA_NOVEDAD`

### RN-037 · La fecha de novedad no puede superar el mes siguiente al actual

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** El año-mes de la fecha no puede ser mayor al año-mes del mes siguiente al actual; error que levanta y RETURN.
**Por qué se clasificó así:** Año-mes no mayor al del mes siguiente.

**Condición en la forma:**
```sql
TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYYMM')) > TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE,1),'YYYYMM'))
```

**Mensaje al usuario:** La fecha de la novedad es mayor a la permitida para el período.
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_VENTANA_FECHA`

### RN-038 · La fecha de novedad no puede ser anterior a doce meses atrás

`validacion_campo` · `directa` · confianza alta · F19

**Descripción:** La fecha no puede ser anterior a SYSDATE menos 12 meses. El mensaje incluye el código de amparo y el concepto y empieza con el prefijo 'V.'.
**Por qué se clasificó así:** Fecha no menor a 12 meses atrás. El prefijo 'V.' del mensaje es particularidad del original.

**Condición en la forma:**
```sql
:FECHA_NVDAD < ADD_MONTHS(SYSDATE,-12)
```

**Mensaje al usuario:** V.La fecha de la novedad no puede ser menor a doce meses '||:APR_CDGO_AMPRO||' '||:RVL_CNCPTO_VLOR
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Se implementa en:** `PRC_VALIDAR_VENTANA_FECHA`

### RN-039 · En el ingreso de la cuota la fecha debe coincidir con la fecha del período

`validacion_campo` · `directa` · confianza media · F19

**Descripción:** Si la solicitud existe en RSGOS_VGNTES, en ingreso (01) con concepto '02' (cuota) la fecha debe ser igual a GLOBAL.FECHA_PERIODO (yyyymmdd). GLOBAL.FECHA_PERIODO solo se asigna en código comentado (RAV.POST-TEXT-ITEM), así que normalmente es nulo y la comparación (<> NULL) no es verdadera: la validación casi nunca se dispara.
**Por qué se clasificó así:** H: GLOBAL.FECHA_PERIODO solo se asigna en código comentado y casi nunca se dispara; la persona decide si se replica, se corrige o se omite.

**Condición en la forma:**
```sql
SELECT COUNT(9) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD > 0 AND :CONTROL.NOVEDADES = '01' AND :RAV.RVL_CNCPTO_VLOR = '02' AND TO_CHAR(:FECHA_NVDAD,'YYYYMMDD') <> :GLOBAL.FECHA_PERIODO
```

**Mensaje al usuario:** La Fecha de Novedad No Puede Ser Diferente a la Fecha del Periodo.
**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L960-L976`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_VALIDAR_VENTANA_FECHA`
**Decisiones del aprobador:** DA-10: fecha de la novedad de ingreso de cuota (D-10)

### RN-NEW-35 · La fecha digitada del canon sirve de fecha de referencia para los demás conceptos

`calculo` · `adaptada` · confianza alta · F19

**Descripción:** Al validar la fecha del concepto '01' (canon) se actualiza GLOBAL.fecha_canon con la fecha digitada (BICC 12/02/2016); las validaciones de los demás conceptos la usan como ancla.
**En la API:** La fecha de novedad del concepto '01' (canon) del mismo envío es la ancla para validar los demás conceptos (R-G1-063).
**Por qué se clasificó así:** GLOBAL.fecha_canon pasa a valor calculado.

**Condición en la forma:**
```sql
:rav.rvl_cncpto_vlor = '01' -> :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd')
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD) · `fmt:L1653-L1730; doc:L2422-L2493`
**Se implementa en:** `PRC_CALCULAR_ANCLAS_CANON`

## F20 (12)

### RN-042-SES · La ciudad del inmueble debe estar autorizada para la sucursal y existir en el catálogo

`validacion_campo` · `directa` · confianza alta · F20

**Descripción:** SES.DIV_PLTCA: si la ciudad no es nula, FUN_CIUDADES_AUTORIZADAS(ciudad, sucursal) = 'N' es error que levanta (cualquier otra excepción se muestra con SQLERRM y levanta); luego obtiene NOM_CIU de V_DIVISION_POLITICAS por CODAZZI_CIU, y si no está, error.
**Por qué se clasificó así:** Ciudad autorizada (SES).

**Condición en la forma:**
```sql
FUN_CIUDADES_AUTORIZADAS(:div_pltca,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
```

**Mensaje al usuario:** Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble | No encontro la ciudad asociada a la dirección.
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.DIV_PLTCA) · `fmt:L2883-L2913; doc:L977-L1018`
**Tablas:** `V_DIVISION_POLITICAS`
**Se implementa en:** `PRC_VALIDAR_CIUDAD`

### RN-040-SES · El estrato del inmueble debe estar entre 1 y 7

`validacion_campo` · `directa` · confianza alta · F20

**Descripción:** SES.ESTRTO: si no es nulo debe estar en 1..7.
**Por qué se clasificó así:** Estrato 1..7 (SES).

**Condición en la forma:**
```sql
:ESTRTO IS NOT NULL AND :ESTRTO NOT IN (1,2,3,4,5,6,7)
```

**Mensaje al usuario:** El código del estrato no está dentro de los valores definidos
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.ESTRTO) · `fmt:L3088-L3093; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_ESTRATO`

### RN-041-SES · El área del inmueble debe estar entre 1 y 400 metros cuadrados

`validacion_campo` · `directa` · confianza alta · F20

**Descripción:** SES.DI_AREA: si no es nulo debe estar entre 1 y 400 m². El mensaje dice 'Supera el Limite' aunque también rechaza valores menores a 1.
**Por qué se clasificó así:** Área 1..400 (SES). H: el mensaje dice 'Supera el Limite' aunque también rechaza menores a 1.

**Condición en la forma:**
```sql
:SES.DI_AREA IS NOT NULL AND (NVL(:SES.DI_AREA,0) < 1 OR NVL(:SES.DI_AREA,0) > 400)
```

**Mensaje al usuario:** El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.DI_AREA) · `fmt:L3131-L3137; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_AREA`

### RN-042-DRC · La ciudad del inmueble en el cambio debe estar autorizada para la sucursal y existir

`validacion_campo` · `directa` · confianza alta · F20, F9

**Descripción:** DRC.DIV_PLTCA_INMBLE: si no es nula, FUN_CIUDADES_AUTORIZADAS(ciudad, sucursal) = 'N' es error que levanta; luego carga NOMBRE_CIUDAD desde V_DIVISION_POLITICAS y si no existe, error.
**Por qué se clasificó así:** Ciudad autorizada (DRC, cambio de inmueble).

**Condición en la forma:**
```sql
FUN_CIUDADES_AUTORIZADAS(:DIV_PLTCA_INMBLE,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
```

**Mensaje al usuario:** Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble | No encontro la ciudad asociada a la dirección.
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC.DIV_PLTCA_INMBLE) · `fmt:L833-L862; doc:L977-L1018`
**Tablas:** `V_DIVISION_POLITICAS`
**Se implementa en:** `PRC_VALIDAR_CIUDAD`

### RN-042-DRC2 · La ciudad del inmueble en la segunda pantalla de cambio debe estar dentro de la cobertura

`validacion_campo` · `directa` · confianza alta · F20, F5

**Descripción:** DRC2.DIV_POLITICA: igual que DRC; ciudad fuera de las zonas de cobertura es error que levanta, y NOM_CIUDAD se toma de V_DIVISION_POLITICAS.
**Por qué se clasificó así:** Ciudad autorizada (DRC2, modificación).

**Condición en la forma:**
```sql
FUN_CIUDADES_AUTORIZADAS(:div_politica,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
```

**Mensaje al usuario:** Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble | No encontro la ciudad asociada a la dirección.
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC2.DIV_POLITICA) · `fmt:L1206-L1235; doc:L977-L1018`
**Tablas:** `V_DIVISION_POLITICAS`
**Se implementa en:** `PRC_VALIDAR_CIUDAD`

### RN-042-DIR · La ciudad de la dirección del inmueble debe estar dentro de las zonas de cobertura

`validacion_campo` · `directa` · confianza alta · F20, F13, F17

**Descripción:** DIR.DI_DIVPOL_CODIGO: igual que DRC; ciudad fuera de cobertura es error que levanta y DSP_CIU_NMBRE se toma de V_DIVISION_POLITICAS.
**Por qué se clasificó así:** Ciudad autorizada (DIR, dirección de riesgo).

**Condición en la forma:**
```sql
FUN_CIUDADES_AUTORIZADAS(:DIR.DI_DIVPOL_CODIGO,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
```

**Mensaje al usuario:** Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble | No encontro la ciudad asociada a la dirección.
**Origen en la forma:** WHEN-VALIDATE-ITEM (DIR.DI_DIVPOL_CODIGO) · `fmt:L1939-L1967; doc:L929-L959`
**Tablas:** `V_DIVISION_POLITICAS`
**Se implementa en:** `PRC_VALIDAR_CIUDAD`

### RN-040-DRC · El estrato del nuevo inmueble, si se informa, debe estar entre 1 y 7

`validacion_campo` · `directa` · confianza alta · F20, F9

**Descripción:** DRC.ESTRATO_INMBLE: si no es nulo debe estar en 1..7. DRC.DI_AREA también revalida el estrato antes del área.
**Por qué se clasificó así:** Estrato 1..7 (DRC).

**Condición en la forma:**
```sql
:DRC.ESTRATO_INMBLE IS NOT NULL AND :DRC.ESTRATO_INMBLE NOT IN (1,2,3,4,5,6,7)
```

**Mensaje al usuario:** El código del estrato no está dentro de los valores definidos
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC.ESTRATO_INMBLE) | WHEN-VALIDATE-ITEM (DRC.DI_AREA) · `fmt:L938-L943; fmt:L956-L967; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_ESTRATO`

### RN-040-DRC2 · El estrato del inmueble en la segunda pantalla de cambio, si se informa, debe estar entre 1 y 7

`validacion_campo` · `directa` · confianza alta · F20, F5

**Descripción:** DRC2.ESTRATO: si no es nulo debe estar en 1..7. DRC2.DI_AREA también revalida el estrato.
**Por qué se clasificó así:** Estrato 1..7 (DRC2).

**Condición en la forma:**
```sql
:DRC2.ESTRATO IS NOT NULL AND :DRC2.ESTRATO NOT IN (1,2,3,4,5,6,7)
```

**Mensaje al usuario:** El código del estrato no está dentro de los valores definidos
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC2.ESTRATO) | WHEN-VALIDATE-ITEM (DRC2.DI_AREA) · `fmt:L1315-L1320; fmt:L1333-L1344; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_ESTRATO`

### RN-040-DIR · El estrato de la dirección del inmueble, si se informa, debe estar entre 1 y 7

`validacion_campo` · `directa` · confianza alta · F20, F13, F17

**Descripción:** DIR.DI_ESTRTO: si no es nulo debe estar en 1..7. DIR.DI_AREA también revalida el estrato.
**Por qué se clasificó así:** Estrato 1..7 (DIR).

**Condición en la forma:**
```sql
:DIR.DI_ESTRTO IS NOT NULL AND :DIR.DI_ESTRTO NOT IN (1,2,3,4,5,6,7)
```

**Mensaje al usuario:** El código del estrato no está dentro de los valores definidos
**Origen en la forma:** WHEN-VALIDATE-ITEM (DIR.DI_ESTRTO) | WHEN-VALIDATE-ITEM (DIR.DI_AREA) · `fmt:L2094-L2099; fmt:L2112-L2123; doc:L929-L959`
**Se implementa en:** `PRC_VALIDAR_ESTRATO`

### RN-041-DRC · El área del nuevo inmueble, si se informa, debe estar entre 1 y 400 m²

`validacion_campo` · `directa` · confianza alta · F20, F9

**Descripción:** DRC.DI_AREA: si no es nulo debe estar entre 1 y 400 m².
**Por qué se clasificó así:** Área 1..400 (DRC).

**Condición en la forma:**
```sql
:DRC.DI_AREA IS NOT NULL AND (NVL(:DRC.DI_AREA,0) < 1 OR NVL(:DRC.DI_AREA,0) > 400)
```

**Mensaje al usuario:** El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC.DI_AREA) · `fmt:L956-L967; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_AREA`

### RN-041-DRC2 · El área del inmueble en la segunda pantalla de cambio debe estar entre 1 y 400 m²

`validacion_campo` · `directa` · confianza alta · F20, F5

**Descripción:** DRC2.DI_AREA: si no es nulo debe estar entre 1 y 400 m².
**Por qué se clasificó así:** Área 1..400 (DRC2).

**Condición en la forma:**
```sql
:DRC2.DI_AREA IS NOT NULL AND (NVL(:DRC2.DI_AREA,0) < 1 OR NVL(:DRC2.DI_AREA,0) > 400)
```

**Mensaje al usuario:** El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC2.DI_AREA) · `fmt:L1333-L1344; doc:L977-L1018`
**Se implementa en:** `PRC_VALIDAR_AREA`

### RN-041-DIR · El área de la dirección del inmueble, si se informa, debe estar entre 1 y 400 m²

`validacion_campo` · `directa` · confianza alta · F20, F13, F17

**Descripción:** DIR.DI_AREA: si no es nulo debe estar entre 1 y 400 m².
**Por qué se clasificó así:** Área 1..400 (DIR, dirección de riesgo).

**Condición en la forma:**
```sql
:DIR.DI_AREA IS NOT NULL AND (NVL(:DIR.DI_AREA,0) < 1 OR NVL(:DIR.DI_AREA,0) > 400)
```

**Mensaje al usuario:** El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400
**Origen en la forma:** WHEN-VALIDATE-ITEM (DIR.DI_AREA) · `fmt:L2112-L2123; doc:L929-L959`
**Se implementa en:** `PRC_VALIDAR_AREA`

## F21 (4)

### RN-043-SES · En el ingreso la dirección del inmueble se estandariza y se rechaza si queda vacía

`validacion_campo` · `directa` · confianza alta · F21, F3

**Descripción:** SES.SES_DRCCION: solo para NOVEDADES = '01' y dirección no nula se estandariza con Pk_Terceros.PRC_VALIDAR_DIRECCION; la dirección queda con el valor estandarizado; si queda nula o hay mensaje de salida, error que levanta con ese mensaje. KEY-NEXT-ITEM repite la validación y avanza a SES.ESTRTO; en novedades distintas de '01' avanza sin validar.
**Por qué se clasificó así:** Estandarización de dirección con Pk_Terceros.PRC_VALIDAR_DIRECCION solo con novedad '01'.

**Condición en la forma:**
```sql
:NOVEDADES IN ('01') AND :SES.SES_DRCCION IS NOT NULL -> PRC_VALIDAR_DIRECCION; :SES.SES_DRCCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
```

**Mensaje al usuario:** (V_MENSAJE_SALIDA devuelto por Pk_Terceros.PRC_VALIDAR_DIRECCION)
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_DRCCION) | KEY-NEXT-ITEM (SES.SES_DRCCION) · `fmt:L2953-L3037; fmt:L3041-L3066; doc:L977-L1018`
**Se implementa en:** `PRC_ESTANDARIZAR_DIRECCION`

### RN-043-DRC · La dirección del nuevo inmueble se estandariza y es error si queda vacía o con mensaje

`validacion_campo` · `directa` · confianza alta · F21, F9

**Descripción:** DRC.DIRECCION: estandariza con Pk_Terceros.PRC_VALIDAR_DIRECCION, reemplaza la dirección por la estandarizada y, si queda nula o hay mensaje de salida, error que levanta. KEY-NEXT-ITEM repite y avanza a DRC.TELEFONO si no hay error. (KMSS 03/06/2014)
**Por qué se clasificó así:** Estandarización de dirección (DRC, cambio de inmueble) con PRC_VALIDAR_DIRECCION.

**Condición en la forma:**
```sql
:DRC.DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
```

**Mensaje al usuario:** (V_MENSAJE_SALIDA devuelto por Pk_Terceros.PRC_VALIDAR_DIRECCION)
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC.DIRECCION) | KEY-NEXT-ITEM (DRC.DIRECCION) · `fmt:L880-L898; fmt:L902-L922; doc:L977-L1018`
**Se implementa en:** `PRC_ESTANDARIZAR_DIRECCION`

### RN-043-DRC2 · La dirección del inmueble en la segunda pantalla se estandariza antes de pasar al teléfono

`validacion_campo` · `directa` · confianza alta · F21, F5

**Descripción:** DRC2.DIRECCION: misma estandarización con Pk_Terceros.PRC_VALIDAR_DIRECCION; KEY-NEXT-ITEM intenta ir a ':DRC2.TELEFONO' (con dos puntos delante en el nombre del item, lo que puede fallar en Forms).
**Por qué se clasificó así:** Estandarización de dirección (DRC2, modificación). H: KEY-NEXT-ITEM con ':DRC2.TELEFONO' es de pantalla y no aplica.

**Condición en la forma:**
```sql
:DRC2.DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
```

**Mensaje al usuario:** (V_MENSAJE_SALIDA devuelto por Pk_Terceros.PRC_VALIDAR_DIRECCION)
**Origen en la forma:** WHEN-VALIDATE-ITEM (DRC2.DIRECCION) | KEY-NEXT-ITEM (DRC2.DIRECCION) · `fmt:L1254-L1273; fmt:L1277-L1299; doc:L977-L1018`
**Se implementa en:** `PRC_ESTANDARIZAR_DIRECCION`

### RN-043-DIR · La dirección del inmueble se estandariza y luego el cursor avanza al teléfono

`validacion_campo` · `directa` · confianza media · F21, F13, F17

**Descripción:** DIR.DI_DIRECCION: misma estandarización; KEY-NEXT-ITEM avanza a 'DIR.TELEFONO' (el campo se llama DI_TLFNO en el bloque).
**Por qué se clasificó así:** Estandarización de dirección (DIR, dirección de riesgo). Confianza media.

**Condición en la forma:**
```sql
:DIR.DI_DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
```

**Mensaje al usuario:** (V_MENSAJE_SALIDA devuelto por Pk_Terceros.PRC_VALIDAR_DIRECCION)
**Origen en la forma:** WHEN-VALIDATE-ITEM (DIR.DI_DIRECCION) | KEY-NEXT-ITEM (DIR.DI_DIRECCION) · `fmt:L2025-L2046; fmt:L2050-L2074; doc:L929-L959`
**Se implementa en:** `PRC_ESTANDARIZAR_DIRECCION`

## Descartadas (21)

### R-G1-002 · Al abrir la forma se fijan los códigos de novedad y se limpian los datos de la solicitud

`estado` · `descartada` · confianza alta · F1

**Descripción:** Al abrir la forma se fijan los códigos de novedad en variables GLOBAL (ingreso 01, retiro 02, aumento 04, reingreso 05, devolución 09, cambio 07, modificación 03, cesión 06), se limpian GLOBAL.SOLICITUD, FECHA_CANON, FECHA y se pone VALOR_RYR = 0 y UPD_DIR = 0. DEFAULT_VALUE('0','GLOBAL.SOLICITUD').
**Por qué se clasificó así:** Variables GLOBAL de pantalla (códigos de novedad y banderas); en la API son constantes del paquete.

**Condición en la forma:**
```sql
:GLOBAL.NOVEDAD_INGRESO:='01'; NOVEDAD_RETIRO:='02'; NOVEDAD_AUMENTO:='04'; NOVEDAD_REINGRESO:='05'; NOVEDAD_DEVOLUCION:='09'; NOVEDAD_CAMBIO:='07'; NOVEDAD_MODIFICACION:='03'; NOVEDAD_CESION:='06'; VALOR_RYR:=0; UPD_DIR:=0; SOLICITUD:=NULL; fecha_canon:=NULL; FECHA:=NULL
```

**Origen en la forma:** WHEN-NEW-FORM-INSTANCE · `fmt:L204-L263; doc:L427-L483`

### R-G1-003 · Al iniciar se consultan coberturas y amparos y se oculta la marca de IVA

`estado` · `descartada` · confianza media · F1

**Descripción:** Al iniciar se consultan los bloques CPL y AMP (EXECUTE_QUERY), el cursor queda en NOVEDADES, CHK_IVA se pone en 'N' y se oculta. Se invoca PRESENTACION y el código del generador CG$WHEN_NEW_FORM_INSTANCE (que hace enter_query en el primer bloque salvo que existan GLOBAL.CG$TNP_*).
**Por qué se clasificó así:** Navegación y consulta de bloques de la pantalla, más código del generador de Forms.

**Condición en la forma:**
```sql
GO_BLOCK('CPL'); EXECUTE_QUERY; GO_BLOCK('AMP'); EXECUTE_QUERY; GO_ITEM('NOVEDADES'); :SLC.CHK_IVA:='N'; SET_ITEM_PROPERTY('SLC.CHK_IVA',VISIBLE,PROPERTY_FALSE)
```

**Origen en la forma:** WHEN-NEW-FORM-INSTANCE · `fmt:L204-L263; fmt:L4014-L4041`
**Tablas:** `CLSE_PLZAS`, `AMPROS_PRDCTO`

### R-G1-004 · El encabezado muestra el usuario de base de datos y oculta los botones de ayuda

`ui` · `descartada` · confianza alta · F1

**Descripción:** PRESENTACION arma el encabezado (compañía, fecha, forma, sucursal, usuario = USER de base de datos, no P_CODIGO_USUARIO) y oculta los botones de barra AYUDA.OPCION1..5 con BOTON_BARRA.
**Por qué se clasificó así:** Encabezado y botones de barra: pantalla pura.

**Condición en la forma:**
```sql
:b_presentacion.presentacion_usuario := user; BOTON_BARRA('afsave','AYUDA.OPCION1..5','FORMA',FALSE)
```

**Origen en la forma:** PRESENTACION | BOTON_BARRA · `fmt:L13866-L13892; fmt:L13839-L13853`

### R-G1-005 · Al salir de la forma se conserva el número de solicitud para las formas llamadas

`ui` · `descartada` · confianza alta · F1

**Descripción:** POST-FORM guarda la clave de la solicitud (SES.SES_NMRO) en GLOBAL.CG$SES_SES_NMRO para formas llamadas con CALL_FORM.
**Por qué se clasificó así:** POST-FORM con CALL_FORM: navegación entre formas.

**Condición en la forma:**
```sql
:GLOBAL.CG$SES_SES_NMRO := :SES.SES_NMRO
```

**Origen en la forma:** POST-FORM · `fmt:L154-L162`

### R-G1-006 · Con novedad de ingreso se habilitan dirección, destino y tipo del inmueble

`estado` · `descartada` · confianza alta · F3

**Descripción:** Al validar NOVEDADES = ingreso (01) se habilitan los campos SES_DRCCION, SES_DSTNO_INMBLE y SES_TPO_INMBLE para edición. No hay rama que los deshabilite para otras novedades.
**Por qué se clasificó así:** Habilitar campos de pantalla.

**Condición en la forma:**
```sql
:NOVEDADES = :GLOBAL.NOVEDAD_INGRESO -> SET_ITEM_PROPERTY(SES_DRCCION|SES_DSTNO_INMBLE|SES_TPO_INMBLE, ENABLED, PROPERTY_TRUE)
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (CONTROL.NOVEDADES) · `fmt:L524-L530; doc:L628-L700`

### R-G1-007 · Tras elegir la novedad el cursor pasa al código del amparo

`ui` · `descartada` · confianza alta · F1

**Descripción:** KEY-NEXT-ITEM de NOVEDADES lleva el cursor al bloque AMP, item APR_CDGO_AMPRO.
**Por qué se clasificó así:** Navegación de cursor.

**Condición en la forma:**
```sql
GO_BLOCK('AMP'); GO_ITEM('APR_CDGO_AMPRO')
```

**Origen en la forma:** KEY-NEXT-ITEM (CONTROL.NOVEDADES) · `fmt:L534-L537`

### R-G1-009 · Consulta el significado de un código de dominio y deja el valor devuelto vacío

`ui` · `descartada` · confianza alta · F1

**Descripción:** CGDV$CHK_CHAR_REF_CODES lee RV_MEANING de CG_REF_CODES por RV_LOW_VALUE y dominio. Asigna P_VALUE := new_value, variable que nunca se inicializa, por lo que deja P_VALUE en NULL tras la llamada. Código del generador.
**Por qué se clasificó así:** Código del generador (CGDV$): resuelve significado de dominio para mostrar en pantalla.

**Condición en la forma:**
```sql
SELECT RV_MEANING INTO P_MEANING FROM CG_REF_CODES WHERE RV_LOW_VALUE = curr_value AND RV_DOMAIN = P_DOMAIN
```

**Origen en la forma:** CGDV$CHK_CHAR_REF_CODES · `fmt:L4046-L4068`
**Tablas:** `CG_REF_CODES`

### R-G1-010 · Traduce errores conocidos de la forma a alertas de precaución y detiene la operación

`ui` · `descartada` · confianza alta · F1

**Descripción:** MENSAJE_ERRORES traduce códigos de error de Forms (40100, 40102, 40103, 40200, 40202, 40209, 41000, 41004, 41045, 41830) a alertas MSG_PRECAUCION y levanta FORM_TRIGGER_FAILURE. Los demás códigos no hacen nada. Se invoca desde ON-ERROR de DIR y SES.
**Por qué se clasificó así:** Traducción de errores de Forms a alertas: pantalla pura.

**Condición en la forma:**
```sql
NOT FORM_SUCCESS AND ERROR_CODE IN (40100,40102,40103,40200,40202,40209,41000,41004,41045,41830)
```

**Mensaje al usuario:** Se encuentra en el primer registro | El registro debe ser entrado o eliminado primero | Esta funcion no puede ser ejecutada aqui | El campo no se puede actualizar | El campo debe ser digitado | El campo ha sido digitado en un formato no valido. Verifique la ayuda en linea del campo. | Esta funcion no esta actualmente disponible | Esta funcion no esta permitida en este modo | No puede encontrar item : identificador invalido | La lista de valores no obtuvo datos
**Origen en la forma:** MENSAJE_ERRORES · `fmt:L3899-L3972`

### R-G1-011 · Ante un error en dirección o solicitud se muestra el mensaje y se detiene la operación

`ui` · `descartada` · confianza media · F20

**Descripción:** ON-ERROR de los bloques DIR y SES delegan en MENSAJE_ERRORES, MENSAJE_INFORMATIVOS y (SES) en la rutina del generador que traduce violaciones de constraint; el error por defecto se muestra como message(tipo-código: texto) y se levanta FORM_TRIGGER_FAILURE. En DIR se muestra primero SQLERRM como error sin levantar.
**Por qué se clasificó así:** ON-ERROR y rutinas del generador: manejo de errores de pantalla.

**Condición en la forma:**
```sql
ON-ERROR: MOSTRAR_MENSAJE(SQLERRM,'E',FALSE); MENSAJE_ERRORES; MENSAJE_INFORMATIVOS (DIR) | MENSAJE_ERRORES; CGTE$CHECK_CONSTRAINT_VIO; message(err_type||'-'||err_code||': '||ERROR_TEXT); RAISE FORM_TRIGGER_FAILURE (SES)
```

**Origen en la forma:** ON-ERROR (DIR) | ON-ERROR (SES) · `fmt:L1874-L1877; fmt:L2418-L2457`

### R-G1-015 · El número de solicitud se replica entre bloques y se despliegan sus datos

`ui` · `descartada` · confianza media · F2

**Descripción:** Bloque SLC y SLC2: al entrar al registro o validar SOLICITUD2 se copia GLOBAL.SOLICITUD a SLC.SOLICITUD cuando GLOBAL.SOLICITUD <> '0'. KEY-NEXT-ITEM de SLC2.SOLICITUD2 limpia GLOBAL.FECHA_INGRESO_BASICO, ejecuta DESPLEGAR_DATOS y pasa al siguiente item; la llamada a TRAER_FECHA está comentada, por lo que MENSAJE nunca se llena.
**Por qué se clasificó así:** Copia de GLOBAL a ítems y navegación; TRAER_FECHA comentado.

**Condición en la forma:**
```sql
:GLOBAL.SOLICITUD <> '0' -> :SLC.SOLICITUD := :GLOBAL.SOLICITUD; SLC2.SOLICITUD2 KEY-NEXT-ITEM: GLOBAL.FECHA_INGRESO_BASICO := NULL; DESPLEGAR_DATOS; NEXT_ITEM
```

**Origen en la forma:** WHEN-NEW-RECORD-INSTANCE (SLC) | WHEN-VALIDATE-ITEM (SLC2.SOLICITUD2) | KEY-NEXT-ITEM (SLC2.SOLICITUD2) · `fmt:L3236-L3239; fmt:L784-L789; fmt:L793-L804`

### R-G1-032 · Los límites de cobertura e indemnización quedan siempre deshabilitados

`estado` · `descartada` · confianza alta · F6

**Descripción:** GD527-263: si GLOBAL.NOVEDAD_AUMENTO = '04' deshabilita SES.LMTE_CBRTRA y SES.LMTE_INDMNZCON; si no, los habilita. Como GLOBAL.NOVEDAD_AUMENTO siempre vale '04' (se fija al abrir y se restablece al final de HACER_COMMIT), la condición es siempre verdadera: los límites quedan siempre deshabilitados, aunque la intención era comparar con :NOVEDADES.
**Por qué se clasificó así:** Habilitar o deshabilitar campos. H: la condición compara GLOBAL.NOVEDAD_AUMENTO, siempre verdadera; decisión pendiente de la persona.

**Condición en la forma:**
```sql
:GLOBAL.NOVEDAD_AUMENTO = '04' -> SET_ITEM_PROPERTY('SES.LMTE_CBRTRA',ENABLED,PROPERTY_FALSE); SET_ITEM_PROPERTY('SES.LMTE_INDMNZCON',ENABLED,PROPERTY_FALSE)
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`

### R-G1-034 · La consulta de límites de cobertura e indemnización está comentada y no se ejecuta

`calculo` · `descartada` · confianza alta · F2 · no vigente

**Descripción:** Bloque comentado: consulta de límites de cobertura e indemnización con pkg_operacion1.prc_retorna_limites y muestra de las etiquetas LIMITE COBERTURA / LIMITE INDEMNIZACION. No se ejecuta.
**Por qué se clasificó así:** Código comentado (vigente false).

**Condición en la forma:**
```sql
pkg_operacion1.prc_retorna_limites(:SOLICITUD, V_LMTE_CBRTRA, V_LMTE_INDMNZCON) (comentado)
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820`

### R-G1-038 · El botón de registro repite la validación de fechas iguales y el guardado

`validacion_campo` · `descartada` · confianza alta · F3

**Descripción:** El botón CONTROL.REGISTRO contiene el mismo código de KEY-COMMIT (validación de fechas iguales entre registros RAV con NUEVO_VALOR > 0, cálculo de GLOBAL.CONTADOR y hacer_commit).
**Por qué se clasificó así:** duplicada de R-G1-037 (mismo código en el botón CONTROL.REGISTRO)

**Condición en la forma:**
```sql
V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0
```

**Mensaje al usuario:** Las Fechas de las Novedades No Pueden Ser Diferentes.
**Origen en la forma:** WHEN-BUTTON-PRESSED (CONTROL.REGISTRO) · `fmt:L549-L589`

### R-G1-052 · El reingreso del adicional no compara la fecha de retiro del amparo básico

`precondicion` · `descartada` · confianza baja · F7 · no vigente

**Descripción:** El catálogo indica que si la fecha de retiro del básico es mayor que la del adicional no se reingresa el adicional. En la forma solo se calculan GLOBAL.FECHA_RETIRO_BASICO (REN_FCHA_NVDAD) y :FECHA_RETIRO_ADICIONAL en DESPLEGAR_DATOS; no hay comparación entre ambas. Se supone que la regla vive en PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO (no disponible).
**Por qué se clasificó así:** vigente false: no existe en la forma; vive en PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO (no disponible). La persona decide si se implementa.

**Condición en la forma:**
```sql
:GLOBAL.FECHA_RETIRO_BASICO > :FECHA_RETIRO_ADICIONAL (no se evalúa en la forma)
```

**Origen en la forma:** DESPLEGAR_DATOS · `fmt:L7667-L8820; doc:L764-L789`

### R-G1-059 · El ajuste de fecha de la cuota de administración en ingreso quedó desactivado

`calculo` · `descartada` · confianza alta · F3, F19 · no vigente

**Descripción:** En POST-TEXT-ITEM de RVL_CNCPTO_VLOR existía (JRIO 06/06/2019, Mantis 78617) la lógica de forzar FECHA_NVDAD al período para la cuota de administración en ingreso; está puesta en comentario (GGM cambiaba la fecha después de la segunda fecha). El bloque que queda cuenta el canon del amparo '01' pero no hace nada con el resultado.
**Por qué se clasificó así:** Código en comentario (vigente false).

**Condición en la forma:**
```sql
:CONTROL.NOVEDADES = '01' AND :RAV.RVL_CNCPTO_VLOR = '02' AND V_EXIS_CANON > 0 -> :RAV.FECHA_NVDAD := V_FPERIODO (comentado)
```

**Origen en la forma:** POST-TEXT-ITEM (RAV.RVL_CNCPTO_VLOR) · `fmt:L1550-L1594`
**Tablas:** `RSGOS_VGNTES_AVLOR`

### R-G1-084 · Al cambiar la marca de IVA se recalcula el valor asegurado de la cláusula penal

`estado` · `descartada` · confianza alta · F3

**Descripción:** CHK_IVA: al cambiar el checkbox limpia SES y RAV y vuelve a ejecutar DESPLEGAR_DATOS para recalcular el valor asegurado de cláusula penal con o sin IVA. En KEY-NEXT-ITEM de SOLICITUD se oculta y pone 'N'.
**Por qué se clasificó así:** Evento de checkbox y limpieza de bloques; en la API CHK_IVA es parámetro (ver R-G1-031).

**Condición en la forma:**
```sql
WHEN-CHECKBOX-CHANGED: GO_BLOCK('SES'); CLEAR_BLOCK; GO_BLOCK('RAV'); CLEAR_BLOCK; DESPLEGAR_DATOS
```

**Origen en la forma:** WHEN-CHECKBOX-CHANGED (SLC.CHK_IVA) · `fmt:L3331-L3336`

### R-G1-091 · Al consultar la solicitud se resuelven tipo y destino del inmueble y nombre de póliza

`estado` · `descartada` · confianza baja · F2

**Descripción:** POST-QUERY de SES resuelve significados de TIPO_INMUEBLE y DESTINO_INMUEBLE, el nombre de la póliza (PK_TERCEROS.F_NOMBRES sobre PLZAS) y asigna GLOBAL.fecha_canon := fecha de ingreso de la cuota (ses_fcha_ingrso_cuota). El bloque SES no se consulta con EXECUTE_QUERY (apéndice C.4: la carga es programática), por lo que este trigger probablemente no se dispara.
**Por qué se clasificó así:** POST-QUERY del bloque SES, que no se consulta con EXECUTE_QUERY y probablemente no se dispara. Nombre de póliza y fecha de ingreso de cuota ya están en R-G1-026 y R-G1-028.

**Condición en la forma:**
```sql
:global.fecha_canon := to_char(:ses.ses_fcha_ingrso_cuota,'yyyymmdd')
```

**Origen en la forma:** POST-QUERY (SES) · `fmt:L2367-L2414; doc:L2422-L2493`
**Tablas:** `PLZAS`, `CG_REF_CODES`

### R-G1-122 · Al abrir el bloque se limpia el teléfono y al cancelar se vuelve a la solicitud

`ui` · `descartada` · confianza alta · F9

**Descripción:** DRC.WHEN-NEW-BLOCK-INSTANCE limpia DRC.TELEFONO (la línea para limpiar DRC.DIRECCION está comentada). DRC.CANCELAR cierra PAGE_2 y vuelve a SLC.
**Por qué se clasificó así:** Limpieza de campo y cierre de ventana.

**Condición en la forma:**
```sql
:DRC.TELEFONO := NULL; HIDE_WINDOW('PAGE_2'); GO_BLOCK('SLC')
```

**Origen en la forma:** WHEN-NEW-BLOCK-INSTANCE (DRC) | WHEN-BUTTON-PRESSED (DRC.CANCELAR) · `fmt:L814-L817; fmt:L999-L1003`

### R-G1-147 · La cesión vuelve a verificar que el amparo tenga retiro en la póliza actual

`precondicion` · `descartada` · confianza alta · F8

**Descripción:** CESION_CONTRATO vuelve a verificar que exista el retiro (REN_TPO_NVDAD = NOVEDAD_RETIRO, última fecha) del amparo en la póliza actual; si no, error que levanta. Guarda FECHA_RETIRO y certificado.
**Por qué se clasificó así:** duplicada de R-G1-138 (misma verificación del retiro; FECHA_RETIRO y certificado salen de la misma consulta)

**Condición en la forma:**
```sql
NO_DATA_FOUND en RSGOS_RCBOS_NVDAD con REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
```

**Mensaje al usuario:** El retiro de la solicitud para la póliza actual no se encuentra registrado. No se puede realizar la Cesión de Contrato.
**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L790-L856`
**Tablas:** `RSGOS_RCBOS_NVDAD`

### R-G1-157 · La segunda pantalla de solicitud despliega los datos sin validar que haya novedades

`ui` · `descartada` · confianza baja · F2

**Descripción:** Sin comportamiento adicional: el catálogo asigna RN-044 a SLC.SOLICITUD KEY-NEXT-ITEM, ya registrado en R-G1-013. Esta fila deja constancia de que SLC2.SOLICITUD2 ejecuta DESPLEGAR_DATOS sin validar que NOVEDADES no sea nulo.
**Por qué se clasificó así:** duplicada de R-G1-013 (sin comportamiento adicional; confianza baja)

**Condición en la forma:**
```sql
SLC2.SOLICITUD2 KEY-NEXT-ITEM: DESPLEGAR_DATOS sin comprobar :NOVEDADES IS NULL
```

**Origen en la forma:** KEY-NEXT-ITEM (SLC2.SOLICITUD2) · `fmt:L793-L804`

### R-G1-175 · La búsqueda de tasas por amparo, póliza o riesgo no es verificable en este código

`integracion` · `descartada` · confianza baja · F14 · no vigente

**Descripción:** Búsqueda de tasas (BUSCAR_TASA / BUSCAR_TASA_REINGRESO): no están en el paquete de unidades de esta llamada. En el código visible la llamada a BUSCAR_TASA en CESION_CONTRATO está comentada (correo 28269283 del 20/09/2006). La prioridad de tasas (amparo, póliza, riesgo) descrita en el documento no se puede verificar aquí.
**Por qué se clasificó así:** vigente false: BUSCAR_TASA comentado en CESION_CONTRATO y no disponible en el paquete.

**Condición en la forma:**
```sql
BUSCAR_TASA(TASA,TIPO_TASA,PORC_DESCUENTO,VALOR_ASEGURADO,CUOTAS,INCLUYE_IVA,:NUEVA_AGENCIA,MENSAJE) (comentado en CESION_CONTRATO)
```

**Origen en la forma:** CESION_CONTRATO · `fmt:L5526-L6528; doc:L1405-L1458`
**Tablas:** `TRFA_AMPROS_PRDCTO`, `RSGOS_RCBOS_AMPRO`, `RSGOS_VGNTES_AMPRO`
