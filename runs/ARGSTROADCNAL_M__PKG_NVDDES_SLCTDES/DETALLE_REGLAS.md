# Detalle de las reglas de negocio: ARGSTROADCNAL_M

**Paquete objetivo:** `PKG_NVDDES_SLCTDES`  
**Reglas:** 112 aplican y 30 descartadas  
**Resumen:** [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md)

> Una ficha por regla, con la condición tal como está en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador. Las reglas se listan primero por funcionalidad (o novedad) y las descartadas al final.

## AC (95)

### RN-NEW-01 · La novedad se evalúa en un orden fijo de validaciones antes de ejecutarse y confirmarse

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** Orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD: 0 resolver ambiente (y validar indicador en TS); 1 cargar solicitud (1001); 1-asg asegurabilidad (1027); 1-pol póliza especial de origen solo TS (1022/1023); 2 resultado previo (1013); 3 precondiciones comunes (1003); 4 validación específica AC o TS; 4-apl aplazamiento 20% en AC (1020); 4-bis dirección TS (1014/1015); 4-ter consolidación de aplazamiento TS (1020/1021/1025); 4-quater conservación del resultado TS (1031); 5-10 ejecución (actualizar solicitud, resultado, recibo, verificación, facturación, dirección) y COMMIT. En TS la primera regla que falla es la que se devuelve.
**Por qué se clasificó así:** orden de evaluación del orquestador PRC_PROCESAR_NOVEDAD; primera regla que falla es la devuelta

**Condición en la forma:**
```sql
orden: ambiente -> 1001 -> 1027 -> 1022/1023 -> 1013 -> 1003 -> específica -> aplazamientos -> 1031/1024/0 -> COMMIT
```

**Origen en la forma:** REQ 4.1 / 5.3.3 · `req:requerimiento.md:L383`
**Se implementa en:** `PRC_VALIDAR_AC`, `PRC_VALIDAR_TS`, `PRC_PROCESAR_NOVEDAD`
**Preguntas abiertas:** D-01: Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (999

### RN-NEW-02 · Los campos opcionales sin valor toman sucursal, compañía, ramo y clase por defecto

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** Paso 0 (PRC_RESOLVER_PARAMETROS_AMBIENTE): valores por defecto fijos de los campos opcionales cuando llegan NULL; el backend puede sobrescribirlos enviando el campo.
**Por qué se clasificó así:** paso 0: valores por defecto fijos del ambiente

**Condición en la forma:**
```sql
SUCURSAL NULL => '2501' (C_SUCURSAL_DEFAULT); PUNTO_ATENCION => '01'; CIA => '40'; CIA_INVSA => '42'; RAMO => '12'; CLASE => '00'
```

**Origen en la forma:** REQ 3.1.1 A · `req:requerimiento.md:L164`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_FIJOS`
**Preguntas abiertas:** D-14: Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_D

### RN-02 · Sin punto de atención se asigna el 01 y la novedad no se rechaza

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** REEMPLAZA R-002. El punto de atención ya no es obligatorio para el consumidor: si llega NULL el paso 0 aplica el default '01' y nunca se rechaza. El código 1002 queda como salvaguarda defensiva y no se emite en uso normal (tampoco si el backend envía el campo explícitamente en NULL).
**Por qué se clasificó así:** reemplaza R-002: default '01' del punto de atención; 1002 solo como salvaguarda

**Condición en la forma:**
```sql
PUNTO_ATENCION IS NULL => PUNTO_ATENCION := '01' (continúa); salvaguarda: punto de atención nulo tras paso 0 => codigo 1002
```

**Origen en la forma:** REQ 3.1.1 / 5.1 · `req:requerimiento.md:L595`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_FIJOS`

### RN-NEW-03 · Sin conversión Tronador para la sucursal se bloquea la novedad

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** CIA_TRO y AGENCIA_TRO se derivan de CNVRSION_TRNDOR (cia INVESA + sucursal + 'RAR') si no llegan; si no existe la conversión Tronador para la sucursal, la novedad se bloquea.
**Por qué se clasificó así:** paso 0: CIA_TRO y AGENCIA_TRO desde CNVRSION_TRNDOR; sin conversión => 1012

**Condición en la forma:**
```sql
CIA_TRO/AGENCIA_TRO NULL y sin fila en CNVRSION_TRNDOR(cia_invsa, sucursal, 'RAR') => codigo 1012
```

**Origen en la forma:** REQ 3.1.1 B / 5.1 · `req:requerimiento.md:L180`
**Tablas:** `CNVRSION_TRNDOR`
**Se implementa en:** `PRC_DERIVAR_CONVERSION_TRONADOR`

### RN-NEW-04 · Oficina, ciudad y concepto de tesorería se derivan de parámetros y no bloquean

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** OFICINA y CIUDAD se derivan de PRMTROS módulo 6 (código 2 y 3, por sucursal y cia) y CON_TESO de CG_REF_CODES dominio CONCEP_TESORERIA (cia INVESA); si no se encuentran quedan NULL y no bloquean. Si el backend los envía, no se consulta.
**Por qué se clasificó así:** paso 0: OFICINA, CIUDAD y CON_TESO derivados; si no existen quedan NULL sin bloquear

**Condición en la forma:**
```sql
OFICINA := PRMTROS(modulo 6, codigo 2); CIUDAD := PRMTROS(modulo 6, codigo 3); CON_TESO := CG_REF_CODES(CONCEP_TESORERIA); no encontrado => NULL
```

**Origen en la forma:** REQ 3.1.1 B · `req:requerimiento.md:L181`
**Tablas:** `PRMTROS`, `CG_REF_CODES`
**Se implementa en:** `PRC_DERIVAR_OFICINA_CIUDAD_TESO`

### RN-NEW-05 · Cuota de administración, dirección y canon ausentes conservan el valor vigente

`validacion_campo` · `directa` · confianza alta · AC, TS

**Descripción:** Defaults de operación: CUOTA_ADMON NULL se toma como 0 y negativa conserva la cuota anterior; DIRECCION de TS ausente no valida ni modifica la dirección existente; en TS CANON 0/NULL conserva el canon vigente. El canon se recibe como valor completo (no en miles).
**Por qué se clasificó así:** defaults de operación de cuota, canon en TS y dirección

**Condición en la forma:**
```sql
CUOTA_ADMON IS NULL => 0; CUOTA_ADMON < 0 => conserva cuota anterior; TS y CANON 0/NULL => conserva canon vigente
```

**Origen en la forma:** REQ 3.1.1 C · `req:requerimiento.md:L188`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_OPERACION`

### RN-NEW-06 · El descuento y su concepto se definen según el interruptor de descontar liquidación

`validacion_campo` · `directa` · confianza alta · AC, TS

**Descripción:** Defaults de VALOR_DESCUENTO y TIPO_CONCEPTO según el interruptor C_DESCONTAR_LIQUIDACION. Con 'S' el valor enviado se ignora (descuento = estudio de la novedad, concepto 'DES'); con 'N' un descuento nulo es 0, <=0 se normaliza a 0 y el concepto NULL deja liquidación = estudio.
**Por qué se clasificó así:** defaults de descuento y concepto según el interruptor de cobro

**Condición en la forma:**
```sql
C_DESCONTAR_LIQUIDACION='S' => VALOR_DESCUENTO := estudio de la novedad AND TIPO_CONCEPTO := 'DES'; ='N' => VALOR_DESCUENTO NULL o <=0 := 0; TIPO_CONCEPTO NULL => liquidación = estudio
```

**Origen en la forma:** REQ 3.1 / 3.1.1 C · `req:requerimiento.md:L190`
**Se implementa en:** `PRC_RESOLVER_DESCUENTO`

### RN-NEW-07 · Solicitud, usuario, canon y póliza destino son obligatorios según la novedad

`validacion_campo` · `directa` · confianza media · AC, TS

**Descripción:** Parámetros obligatorios sin default: SOLICITUD, USUARIO, CANON (AC), POLIZA_DESTINO (TS) y TIPO_NOVEDAD cuando se usa PRC_EJECUTAR_NOVEDAD. DIVPOL_CODIGO es obligatorio solo si llega DIRECCION. SOLICITUD nula se reporta 1001.
**Por qué se clasificó así:** parámetros obligatorios sin default; confianza media: DIVPOL_CODIGO sin DIRECCION y rechazo por DIVPOL ausente no tienen código definido (proponer 1015)

**Condición en la forma:**
```sql
SOLICITUD nula => codigo 1001; CANON 0/nulo (AC) => codigo 1005; POLIZA_DESTINO nula (TS) => codigo 1007; DIRECCION informada sin DIVPOL_CODIGO => rechazo
```

**Origen en la forma:** REQ 3.1.1 / 3.3 · `req:requerimiento.md:L198`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_FIJOS`, `PRC_VALIDAR_AC_POLIZA_CANON`, `PRC_VALIDAR_TS_POLIZA_DESTINO`
**Preguntas abiertas:** D-09: USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo.; D-11: Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo).

### RN-NEW-08 · Solo se aceptan novedades de ampliación de canon o traslado de póliza

`validacion_campo` · `directa` · confianza alta · AC, TS

**Descripción:** Tipo de novedad no soportado: PRC_EJECUTAR_NOVEDAD solo enruta AC o TS según P_ENTRADA.TIPO_NOVEDAD; cualquier otro valor (p.ej. 'XX') o nulo se rechaza. Las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO fuerzan 'AC' y 'TS'.
**Por qué se clasificó así:** tipo de novedad distinto de AC/TS => 1012

**Condición en la forma:**
```sql
TIPO_NOVEDAD NOT IN ('AC','TS') => codigo 1012
```

**Origen en la forma:** REQ 5.3.1 escenario 2 · `req:requerimiento.md:L604`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_FIJOS`, `PRC_EJECUTAR_NOVEDAD`

### RN-NEW-09 · La novedad se rechaza si la solicitud no existe en estudios de solicitud

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** La solicitud debe existir en SLCTDES_ESTDIOS; si no, la novedad se rechaza. Es el paso 1 del orquestador PRC_PROCESAR_NOVEDAD.
**Por qué se clasificó así:** la solicitud debe existir; 1001 NO_ENCONTRADO

**Condición en la forma:**
```sql
solicitud (SES_NMRO) no existe => codigo 1001
```

**Origen en la forma:** REQ 4.1 / 5.1 · `req:requerimiento.md:L594`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CARGAR_SOLICITUD`

### RN-ASG · Se bloquea la novedad si la solicitud ya está asegurada como riesgo vigente

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** Asegurabilidad: si la solicitud ya está asegurada como riesgo vigente (RSGOS_VGNTES) la novedad se bloquea; los cambios deben reportarse a las áreas de seguro de arrendamiento e indemnizaciones. La forma solo advertía; aquí bloquea.
**Por qué se clasificó así:** solicitud asegurada como riesgo => 1027 (bloquea; la forma solo advertía)

**Condición en la forma:**
```sql
existe solicitud en RSGOS_VGNTES => codigo 1027
```

**Mensaje al usuario:** La solicitud ya se encuentra asegurada como riesgo; no es posible procesar la novedad. Cualquier cambio debe reportarse a las areas de seguro de arrendamiento e indemnizaciones.
**Origen en la forma:** REQ 4.2 / 4.3 / 6 · `req:requerimiento.md:L618`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_VALIDAR_ASEGURABILIDAD`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018

### RN-NEW-10 · Se rechaza la novedad si la solicitud no tiene resultado de estudio previo

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** La solicitud debe tener un resultado de estudio previo (RSLTDO_ESTDIO); si no, se rechaza.
**Por qué se clasificó así:** solicitud sin resultado de estudio previo => 1013

**Condición en la forma:**
```sql
solicitud sin resultado de estudio => codigo 1013
```

**Origen en la forma:** REQ 4.2 / 4.3 · `req:requerimiento.md:L605`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_VALIDAR_RESULTADO_PREVIO`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018

### RN-003 · Solo se modifica la solicitud si la póliza está vigente (V, R o T)

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** La póliza de la solicitud debe estar vigente (V, R o T) para poder modificar la solicitud. Si no, se muestra error y no se procesa la novedad. :ESTADO se carga en POST-QUERY desde PLZAS.POL_ESTADO_PLZA.
**Por qué se clasificó así:** póliza actual vigente (V/R/T); al fallar devuelve código 1003 CONFLICTO (ver Q-013, duplicada de esta)

**Condición en la forma:**
```sql
:ESTADO IN ('V','R','T')
```

**Mensaje al usuario:** No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_VIGENTE`
**Preguntas abiertas:** D-14: Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_D

### RN-AC-APR · La ampliación de canon exige que el último estudio esté aprobado con tipo 01

`precondicion` · `directa` · confianza alta · AC

**Descripción:** La Ampliación de Canon exige estudio APROBADO: el último resultado debe ser tipo '01' estricto. Es más estricta que la regla de TS. La forma no valida el tipo de resultado en AC.
**Por qué se clasificó así:** AC exige estudio aprobado (último resultado tipo '01') => 1026

**Condición en la forma:**
```sql
último resultado de estudio no es tipo '01' => codigo 1026
```

**Origen en la forma:** REQ 4.2 (6) · `req:requerimiento.md:L413`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_VALIDAR_AC_APROBADO`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018

### RN-RAD · Se rechaza la novedad si la radicación de la solicitud supera los 3 meses

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** La radicación de la solicitud no debe superar 3 meses (SES_FCHA_INGRSO). En AC se evalúa tras la regla de estudio aprobado; en TS tras la regla de aprobación (1017). El mensaje nombra «la ampliacion de canon» o «el traslado» según la novedad. Regla nueva, no existe en la forma.
**Por qué se clasificó así:** radicación mayor a 3 meses => 1018

**Condición en la forma:**
```sql
radicación (SES_FCHA_INGRSO) mayor a 3 meses => codigo 1018
```

**Origen en la forma:** REQ 4.2 (6-bis) / 4.3 (7) · `req:requerimiento.md:L414`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_VALIDAR_RADICACION`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018

### RN-NEW-11 · La ampliación de canon no permite cambiar la póliza de la solicitud

`validacion_campo` · `directa` · confianza alta · AC

**Descripción:** AC no permite cambiar de póliza: si se envía POLIZA_DESTINO distinta de la póliza actual se rechaza.
**Por qué se clasificó así:** AC no permite cambiar de póliza => 1004

**Condición en la forma:**
```sql
POLIZA_DESTINO <> SES_NMRO_PLZA actual => codigo 1004
```

**Origen en la forma:** REQ 4.2 (7) · `req:requerimiento.md:L415`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_VALIDAR_AC_POLIZA_CANON`

### RN-06 · En ampliación de canon el canon nuevo es obligatorio y debe ser mayor a cero

`validacion_campo` · `directa` · confianza alta · AC

**Descripción:** REEMPLAZA R-010 (para AC). En AC el canon es obligatorio y debe ser > 0; no se restaura el valor anterior sino que se rechaza. El canon se recibe completo (sin autocorrección en miles). En TS un canon 0/nulo conserva el vigente.
**Por qué se clasificó así:** reemplaza R-010: en AC el canon es obligatorio y > 0 => 1005

**Condición en la forma:**
```sql
AC y (CANON IS NULL OR CANON <= 0) => codigo 1005
```

**Origen en la forma:** REQ 4.2 (8) / 5.1 · `req:requerimiento.md:L416`
**Se implementa en:** `PRC_VALIDAR_AC_POLIZA_CANON`

### RN-006 · Un canon entre 1 y 20000 se asume digitado en miles y se multiplica por 1000

`validacion_campo` · `adaptada` · confianza alta · AC, TS

**Descripción:** Canon de arrendamiento: si el valor digitado está entre 1 y 20000 se asume que se digitó en miles y se multiplica por 1000 (autocorrección).
**En la API:** El canon se recibe como valor completo (no en miles); la API NO multiplica por 1000. En AC el canon es obligatorio y > 0; en caso contrario rechaza con 1005 (VALIDACION). En TS un canon nulo o 0 conserva el canon vigente. Mensaje sugerido: 'El canon es obligatorio y debe ser mayor a cero.'
**Por qué se clasificó así:** autocorrección por digitación (x1000) de la pantalla; equivalente de negocio: canon obligatorio y mayor que 0

**Condición en la forma:**
```sql
:SES.SES_CNON_ARRNDMNTO BETWEEN 1 AND 20000 -> :SES_CNON_ARRNDMNTO := NVL(:SES_CNON_ARRNDMNTO,0) * 1000
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) · `fmt:L2471-L2502`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_OPERACION`

### RN-008 · Una cuota de administración entre 1 y 5000 se asume en miles y se multiplica por 1000

`validacion_campo` · `adaptada` · confianza alta · AC, TS

**Descripción:** Cuota de administración: si el valor digitado está entre 1 y 5000 se multiplica por 1000 (autocorrección).
**En la API:** La cuota de administración se recibe completa (no en miles); la API NO multiplica por 1000. Si CUOTA_ADMON llega nula se toma 0; si llega negativa se conserva la cuota anterior de la solicitud; 0 es válido.
**Por qué se clasificó así:** autocorrección x1000 de la pantalla; equivalente según Q-006

**Condición en la forma:**
```sql
:SES.SES_CTA_ADMNSTRCION BETWEEN 1 AND 5000 -> :SES_CTA_ADMNSTRCION := NVL(:SES_CTA_ADMNSTRCION,0) * 1000
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) · `fmt:L2538-L2546`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_OPERACION`

### RN-009 · Una cuota de administración negativa se restaura al valor original de la solicitud

`validacion_campo` · `adaptada` · confianza alta · AC, TS

**Descripción:** Cuota de administración: si el valor es menor a 0 se restaura el valor original (TMP_VLR_CUOTA). El valor 0 se acepta (no es < 0) y los valores entre 0 y 1 quedan sin corregir.
**En la API:** Si CUOTA_ADMON es negativa se conserva la cuota vigente de la solicitud (sin error); el valor 0 se acepta como válido.
**Por qué se clasificó así:** restaurar valor anterior de la pantalla; mismo efecto de negocio que Q-006

**Condición en la forma:**
```sql
:SES.SES_CTA_ADMNSTRCION < 0 -> :SES.SES_CTA_ADMNSTRCION := NVL(:TMP_VLR_CUOTA,0)
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) · `fmt:L2538-L2546`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_OPERACION`

### RN-20-AC · Con incremento de canon y cuota superior al 20% la ampliación se aplaza y se cierra

`calculo` · `directa` · confianza alta · AC

**Descripción:** Incremento (canon + cuota) mayor al 20% en AC: la novedad no se ejecuta; se aplaza con resultado definitivo 02-190, se hace COMMIT interno del aplazamiento y se cierra la solicitud (marca 'D'). La forma rechazaba el incremento. El mensaje incluye el porcentaje calculado.
**Por qué se clasificó así:** AC con incremento > 20% se aplaza con 02-190 => 1020

**Condición en la forma:**
```sql
incremento (canon+cuota) > 20% => codigo 1020 (estado APLAZADO, categoria CONFLICTO, regla RN-20, resultado 02-190)
```

**Mensaje al usuario:** El incremento de canon + administracion supera el 20% (30,43%). La solicitud queda aplazada para reestudio por el area de analisis.
**Origen en la forma:** REQ 4.2 (9) / 5.1 · `req:requerimiento.md:L417`
**Tablas:** `RSLTDO_ESTDIO`, `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_CONSOLIDAR_APLAZAMIENTO`, `PRC_EJECUTAR_APLAZAMIENTO`
**Preguntas abiertas:** D-01: Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (999

### RN-NEW-12 · Al consultar la solicitud se inicializan estudio, descuento, canon y cuota de referencia

`estado` · `adaptada` · confianza alta · AC, TS

**Descripción:** Antes de calcular se inicializan las variables de trabajo de la novedad al consultar la solicitud (POST-QUERY): TIPO := 'DES' (concepto de liquidación por defecto), TMP_VLR_ESTDIOS := 0, TMP_VLOR_DESCTO := 0, TMP_VLR_CNON := ROUND(canon actual), TMP_VLR_CUOTA := ROUND(cuota actual), AUTORIZADO := 'FALSE', TMP_TPO_SLCTUD := GLOBAL.TIPO_SOLICITUD. TMP_VLR_CNON y TMP_VLR_CUOTA son los valores de referencia para restaurar y para comparar.
**En la API:** Antes de calcular, inicializar los valores de trabajo: concepto por defecto 'DES', estudio de la novedad = 0, descuento = 0, y tomar como valores de referencia el canon y la cuota vigentes de la solicitud (redondeados). Sin AUTORIZADO ni variables de pantalla.
**Por qué se clasificó así:** nace de POST-QUERY de la pantalla; en la API son los valores iniciales del cálculo

**Condición en la forma:**
```sql
:TIPO := 'DES'; :TMP_VLR_ESTDIOS := 0; :TMP_VLOR_DESCTO := 0; :TMP_VLR_CNON := ROUND(NVL(:SES_CNON_ARRNDMNTO,0),0); :TMP_VLR_CUOTA := ROUND(NVL(:SES_CTA_ADMNSTRCION,0),0)
```

**Origen en la forma:** POST-QUERY (SES) · `fmt:L1704-L1833`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CARGAR_SOLICITUD`

### RN-NEW-13 · El estudio solo se calcula para solicitudes y novedades que no estén excluidas

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** CALCULAR_ESTUDIOS solo calcula si el tipo de solicitud actual no es IN, IP, PR ni AJ y la novedad no es GP, IC, MV, GL. Si la novedad no es GP/IC/MV/GL pero la solicitud es IN/IP/PR/AJ, el valor del estudio de la novedad queda en 0 y GLOBAL.VALOR_ESTUDIO := 0.
**Por qué se clasificó así:** no se calcula estudio si la solicitud es IN/IP/PR/AJ (estudio de la novedad = 0); ver Q-023 duplicada

**Condición en la forma:**
```sql
:SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL'); ELSE :SES.TMP_VLR_ESTDIOS := 0; :GLOBAL.VALOR_ESTUDIO := 0
```

**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`
**Se implementa en:** `PRC_CALCULAR_BASE_ESTUDIO`
**Preguntas abiertas:** D-16: Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0

### RN-038 · La base del estudio suma cuota y canon si la cuota es al menos 50% del canon

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Base del estudio: si la cuota de administración es al menos 50% del canon, base = cuota + canon; si no, base = canon. Ojo: con canon 0 la división produce ZERO_DIVIDE (el código no lo protege; el canon < 1 se restaura antes en R-010, pero un canon original 0 lo provocaría).
**Por qué se clasificó así:** base del estudio; proteger la división cuando el canon es 0 (TS con canon 0 conserva el vigente)

**Condición en la forma:**
```sql
IF NVL(:SES.SES_CTA_ADMNSTRCION,0) / NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN Base := NVL(cuota,0) + NVL(canon,0) ELSE Base := :SES.SES_CNON_ARRNDMNTO
```

**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`
**Se implementa en:** `PRC_CALCULAR_BASE_ESTUDIO`

### RN-39-TAR · La tarifa de estudio depende del rango de la base y no existe entre 27 y 200.000

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Tarifas de estudio vigentes en DEV (sucursal 2501, compañía 40) por rango de la base: 1–26 valor fijo 15.000; 200.001–500.000 fijo 31.000; 500.001–700.000 fijo 41.000; 700.001–999.999 fijo 51.200; 1.000.000–12.000.000 porcentaje 5% + IVA; desde 12.000.001 fijo 714.000. Sin tarifa entre 27 y 200.000.
**Por qué se clasificó así:** tarifas de estudio vigentes en DEV; son datos de VLRES_ESTDIO_INVSA, no se codifican en el paquete

**Condición en la forma:**
```sql
base 1-26 => N 15000; 200001-500000 => N 31000; 500001-700000 => N 41000; 700001-999999 => N 51200; 1000000-12000000 => S 5%+IVA; >=12000001 => N 714000; 27-200000 => codigo 1011
```

**Origen en la forma:** REQ 10.2 · `req:requerimiento.md:L1056`
**Tablas:** `VLRES_ESTDIO_INVSA`
**Se implementa en:** `PRC_CARGAR_TARIFA_ESTUDIO`

### RN-NEW-14 · La tarifa del estudio depende del rango de la base en la sucursal y compañía

`calculo` · `adaptada` · confianza alta · AC, TS

**Descripción:** Tarifa del estudio: se consulta VLRES_ESTDIO_INVSA por sucursal y compañía donde la base esté en el rango [VEI_RNGO_DSDE, VEI_RNGO_HSTA], obteniendo indicador y valor/porcentaje. Si no hay rango se muestra error pero el cálculo continúa (INDICADOR y VALOR quedan nulos y el estudio resultante será nulo/0).
**En la API:** Consultar VLRES_ESTDIO_INVSA por sucursal, compañía y rango de la base. Si no existe rango, rechazar con 1011 (CONFLICTO, RN-39) en lugar de continuar con estudio 0 como hacía la forma. Mensaje sugerido: 'No existe un valor estipulado para el estudio de las solicitudes.'
**Por qué se clasificó así:** la forma continuaba con valor 0; el requerimiento (Q-019) rechaza con 1011; conflicto resuelto a favor del requerimiento

**Condición en la forma:**
```sql
SELECT VEI_INDCDOR_VLOR_PRCNTJE, VEI_VLOR_PRCNTJE_ESTDIO INTO INDICADOR, VALOR FROM VLRES_ESTDIO_INVSA WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA
```

**Mensaje al usuario:** No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.
**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`
**Tablas:** `VLRES_ESTDIO_INVSA`
**Se implementa en:** `PRC_CARGAR_TARIFA_ESTUDIO`

### RN-39-IVA · El IVA del estudio sale de la configuración de impuestos del concepto de estudio

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** IVA del estudio: tasa IMP_TASA / IMP_CADA del impuesto 'IVA' asociado al concepto de estudio 'PSE' (C_CONCEPTO_ESTUDIO), compañía CIA_INVSA, región '0000' o la sucursal (la regional prevalece). Tablas IMPSTOS, CNCPTOS_IMPSTOS, CNCPTOS_RCDOS. Equivale a GenControl('PSE','42') de la forma. Cambiar el IVA = actualizar IMPSTOS, sin cambiar el paquete. Sin IVA configurado se devuelve error interno.
**Por qué se clasificó así:** IVA del estudio desde IMPSTOS para el concepto PSE; sin IVA => 9999 RN-39

**Condición en la forma:**
```sql
no existe IVA configurado en IMPSTOS para concepto 'PSE' => codigo 9999, regla RN-39
```

**Origen en la forma:** REQ 4.2 (10b) / 10.2 · `req:requerimiento.md:L419`
**Tablas:** `IMPSTOS`, `CNCPTOS_IMPSTOS`, `CNCPTOS_RCDOS`
**Se implementa en:** `PRC_CARGAR_IVA_ESTUDIO`
**Preguntas abiertas:** D-13: Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_

### RN-039 · El estudio es porcentaje de la base más IVA o un valor fijo según el indicador

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Valor del estudio: si el indicador es 'S' el valor es porcentaje sobre la base más IVA; si no, es un valor fijo.
**Por qué se clasificó así:** fórmula del estudio total por indicador S/N (Q-021 duplicada)

**Condición en la forma:**
```sql
IF INDICADOR = 'S' THEN Estudio := ROUND(Base * (VALOR/100), 0) + ROUND((Base * (VALOR/100)) * IVA, 0) ELSE Estudio := VALOR
```

**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`
**Tablas:** `VLRES_ESTDIO_INVSA`
**Se implementa en:** `PRC_CALCULAR_ESTUDIO_TOTAL`

### RN-40 · El estudio de la novedad es la diferencia con el estudio ya acumulado, sin ajustes de hasta 10

`calculo` · `directa` · confianza media · AC, TS

**Descripción:** Estudio de la novedad (VALOR_ESTUDIO) = estudio total con el canon nuevo menos SES_VLR_ESTDIO ya acumulado. Diferencias entre 1 y 10 se tratan como 0; mayor a 10 es el estudio de la novedad; menor o igual a 0 es 0. Si el canon baja o se mantiene en el mismo rango de valor fijo, el estudio de la novedad es 0.
**Por qué se clasificó así:** estudio de la novedad = diferencia contra el acumulado; 1..10 => 0; <= 0 => 0 (reemplaza R-021 y R-022)

**Condición en la forma:**
```sql
diferencia = estudio_total - SES_VLR_ESTDIO; diferencia BETWEEN 1 AND 10 => 0; diferencia > 10 => diferencia; diferencia <= 0 => 0
```

**Origen en la forma:** REQ 10.3 · `req:requerimiento.md:L1072`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_ESTUDIO_NOVEDAD`

### RN-NEW-15 · Validado el canon se recalcula el valor del estudio y el total de la liquidación

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Tras validar el canon se recalcula el valor del estudio (CALCULAR_ESTUDIOS con liquida='S', siempre recalcula) y luego el total de la liquidación (SUMATOTAL).
**Por qué se clasificó así:** cadena de cálculo: recalcular el estudio y luego el total de la liquidación

**Condición en la forma:**
```sql
CALCULAR_ESTUDIOS('S'); SUMATOTAL
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) · `fmt:L2471-L2502`
**Se implementa en:** `PRC_CALCULAR_ESTUDIO_NOVEDAD`

### RN-NEW-16 · Al validar el canon se reasigna el analista de la unidad según el nuevo valor

`calculo` · `directa` · confianza media · AC, TS

**Descripción:** Al validar el canon se reasigna el analista de la solicitud con la función ASIGNAR_ANALISTA_UNIDAD (parámetros: SES_NMRO, GLOBAL.CODIGO_UNIDAD, canon, sucursal, compañía). Si el código devuelto difiere del actual, se actualiza SES_CDGO_ANLSTA (se persiste al guardar el bloque SES). El código de la función no está en el paquete.
**Por qué se clasificó así:** reasignación del analista con ASIGNAR_ANALISTA_UNIDAD según unidad y canon nuevo; si falla no bloquea (Q-070)

**Condición en la forma:**
```sql
codigo_analista := ASIGNAR_ANALISTA_UNIDAD(:SES.SES_NMRO, :global.codigo_unidad, :ses_cnon_arrndmnto, :PARAMETER.P_CODIGO_SUCURSAL, :PARAMETER.P_CODIGO_COMPAÑIA); IF :ses.ses_cdgo_anlsta <> codigo_analista THEN :ses.ses_cdgo_anlsta := codigo_analista
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) · `fmt:L2471-L2502`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_REASIGNAR_ANALISTA`
**Preguntas abiertas:** D-08: ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un; D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACIO

### RN-NEW-17 · Con el interruptor de cobro en S se descuenta todo el estudio y la liquidación queda en cero

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** REEMPLAZA R-028. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el paquete fija concepto 'DES' y descuento = estudio de la novedad, replicando lo que el usuario digita en la forma para no cobrar. Resultado: liquidación 0, sin recibo ni Tronador, sin deuda. El concepto y descuento enviados por el consumidor no se usan. VALOR_DESCUENTO y TIPO_CONCEPTO de salida son siempre los efectivos persistidos.
**Por qué se clasificó así:** reemplaza R-028: con interruptor 'S' concepto DES y descuento = estudio de la novedad

**Condición en la forma:**
```sql
C_DESCONTAR_LIQUIDACION = 'S' => TIPO_CONCEPTO := 'DES'; VALOR_DESCUENTO := estudio de la novedad; liquidación := 0
```

**Origen en la forma:** REQ 10.4 / 9.2 · `req:requerimiento.md:L1086`
**Se implementa en:** `PRC_RESOLVER_DESCUENTO`

### RN-NEW-18 · Al guardar, el estudio es el de la novedad y el descuento solo cuenta con concepto DES

`estado` · `adaptada` · confianza alta · AC, TS

**Descripción:** KEY-COMMIT, bloque de estudio y descuento: Estudio := NVL(:TMP_VLR_ESTDIOS,0) y Descuento := NVL(DECODE(:TIPO,'DES',:SES.TMP_VLOR_DESCTO,0),0) (solo cuenta el descuento si TIPO es DES). Primero se ejecuta VERRECBAN (validación del recibo que aplica a GL).
**En la API:** El descuento efectivo es VALOR_DESCUENTO solo si el concepto efectivo es 'DES'; en otro caso es 0. Con el interruptor C_DESCONTAR_LIQUIDACION='S' el descuento es igual al estudio de la novedad. El estudio de la novedad es el calculado por el paquete.
**Por qué se clasificó así:** cálculo previo a la liquidación en KEY-COMMIT, ahora con los valores efectivos de la API

**Condición en la forma:**
```sql
Descuento := NVL(DECODE(:TIPO,'DES',:SES.TMP_VLOR_DESCTO,0),0); Estudio := NVL(:TMP_VLR_ESTDIOS,0)
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Se implementa en:** `PRC_RESOLVER_DESCUENTO`

### RN-041-VPM · Con menor valor pagado, la liquidación es el estudio de la novedad menos el descuento

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** SUMATOTAL, concepto VPM (menor valor pagado): liquidación = estudio de la novedad menos descuento.
**Por qué se clasificó así:** liquidación con concepto VPM: estudio - valor (sección 10.4)

**Condición en la forma:**
```sql
:TIPO = 'VPM' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0)
```

**Origen en la forma:** SUMATOTAL · `fmt:L9797-L9834`
**Se implementa en:** `PRC_CALCULAR_LIQUIDACION`

### RN-041-MPV · Con mayor valor pagado, la liquidación es el estudio de la novedad más el descuento

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** SUMATOTAL, concepto MPV (mayor valor pagado): liquidación = estudio de la novedad más descuento.
**Por qué se clasificó así:** liquidación con concepto MPV: estudio + valor (sección 10.4)

**Condición en la forma:**
```sql
:TIPO = 'MPV' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS + NVL(:TMP_VLOR_DESCTO,0)
```

**Origen en la forma:** SUMATOTAL · `fmt:L9797-L9834`
**Se implementa en:** `PRC_CALCULAR_LIQUIDACION`

### RN-041-OTRO · En otros conceptos la liquidación es el estudio de la novedad y se calculan los impuestos

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** SUMATOTAL, otro concepto: liquidación = estudio de la novedad. Después de cualquier cálculo ejecuta Impuestos.CalcPgoSol(NVL(VALOR_LIQUIDACION,0), 1) y deja :LISTINSR := '' (se recalcula en KEY-COMMIT).
**Por qué se clasificó así:** concepto nulo: liquidación = estudio; LISTINSR solo se usa para el recibo

**Condición en la forma:**
```sql
ELSE :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS; Impuestos.CalcPgoSol(NVL(:VALOR_LIQUIDACION,0),1); :LISTINSR := ''
```

**Origen en la forma:** SUMATOTAL · `fmt:L9797-L9834`
**Se implementa en:** `PRC_CALCULAR_LIQUIDACION`
**Preguntas abiertas:** D-21: Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el

### RN-41 · Se rechaza la liquidación del estudio cuando el resultado es negativo

`validacion_campo` · `directa` · confianza media · AC, TS

**Descripción:** REEMPLAZA R-025. La liquidación negativa se rechaza (solo alcanzable con el interruptor en 'N', p.ej. descuento DES mayor al estudio). La forma acepta el valor, no genera recibo, acumula el descuento completo y deja saldo negativo a favor con SES_DEUDA='N'; la sección 13.2 deja pendiente definir cuál comportamiento aplica.
**Por qué se clasificó así:** reemplaza R-025: liquidación negativa => 1009; pendiente de definir si se acepta como saldo a favor (Q-055)

**Condición en la forma:**
```sql
liquidación (estudio - descuento) < 0 => codigo 1009, categoria VALIDACION (HTTP 422)
```

**Origen en la forma:** REQ 4.2 (11) / 13.2 · `req:requerimiento.md:L601`
**Se implementa en:** `PRC_CALCULAR_LIQUIDACION`
**Preguntas abiertas:** D-05: Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al

### RN-NEW-19 · El IVA se separa del valor total y los demás impuestos se calculan sobre la base

`calculo` · `directa` · confianza media · AC, TS

**Descripción:** Impuestos.CalcPgoSol: separa el IVA del valor total. Para el impuesto IVA con indicador 'S': tasa = tasa + 1; base = ROUND(valor / tasa, 0); IVA = ROUND(valor - base, 0). Para otros impuestos (RET, RIVA, ICA): si la base supera el mínimo, impuesto = base * tasa; si no y la base es > 0, se cobra el valor mínimo de cobro; si no, 0. Arma LISTINSR con ',TOT <total>,PSE <base>,<IVAS...>,'.
**Por qué se clasificó así:** separación de IVA y armado de LISTINSR; solo se ejecuta cuando hay cobro

**Condición en la forma:**
```sql
IVA: vValorImp := vValorBases / (Tasa+1); vValorTmp := ROUND(vValorImp,0); vValorImp := ROUND(vValorBases - vValorTmp,0); vValorBases := vValorTmp. Otros: IF vValorBases > vValorMin THEN vValorBases*Tasa ELSIF vValorBases > 0 THEN vValorCob ELSE 0. LISTINSR := ',TOT '||(VpagoTot + vValorBases)||',PSE '||vValorBases||impuestos
```

**Origen en la forma:** IMPUESTOS.CalcPgoSol · `fmt:L8996-L9236`
**Tablas:** `IMPSTOS`, `CNCPTOS_IMPSTOS`, `CNCPTOS_RCDOS`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_RECIBO`
**Preguntas abiertas:** D-21: Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el

### RN-NEW-20 · Se rechaza la novedad si la solicitud no tiene arrendatarios vigentes

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** Si la solicitud no tiene arrendatarios vigentes para generar el resultado por arrendatario, la novedad se rechaza.
**Por qué se clasificó así:** solicitud sin arrendatarios vigentes => 1010

**Condición en la forma:**
```sql
solicitud sin arrendatarios vigentes => codigo 1010, categoria CONFLICTO
```

**Origen en la forma:** REQ 5.3.1 escenario 9 · `req:requerimiento.md:L602`
**Tablas:** `ARRNDTRIOS`
**Se implementa en:** `PRC_VALIDAR_ARRENDATARIOS`

### RN-NEW-23 · Al actualizar la solicitud se registran el usuario y la fecha de actualización

`auditoria` · `directa` · confianza alta · AC, TS

**Descripción:** Auditoría de la actualización de la solicitud: SES_USRIO := usuario del parámetro (P_CODIGO_USUARIO) y SES_FCHA_ACTLZCION := SYSDATE.
**Por qué se clasificó así:** auditoría: SES_USRIO con el usuario de la novedad y SES_FCHA_ACTLZCION := SYSDATE

**Condición en la forma:**
```sql
:SES.SES_USRIO := :PARAMETER.P_CODIGO_USUARIO; :SES.SES_FCHA_ACTLZCION := SYSDATE
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_SOLICITUD`

### RN-005 · La solicitud toma el tipo de la novedad salvo ciertos tipos de solicitud o de novedad

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Al actualizar la solicitud, el tipo de solicitud SES_TPO_SLCTUD toma el valor de la novedad, salvo que la solicitud actual sea PR, IN, IP o AJ, o la novedad sea IC, MV, GL, GP, CTI o CDT. Con AC y TS la solicitud pasa a tipo AC o TS.
**Por qué se clasificó así:** SES_TPO_SLCTUD toma el tipo de la novedad salvo PR, IN, IP, AJ (sección 10.5)

**Condición en la forma:**
```sql
:SES.SES_TPO_SLCTUD NOT IN ('PR','IN','IP','AJ') AND :TMP_TPO_SLCTUD NOT IN ('IC','MV','GL','GP','CTI','CDT') -> :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_SOLICITUD`

### RN-NEW-24 · El valor de estudio de la solicitud aumenta con el valor de estudio de la novedad

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** El valor acumulado del estudio de la solicitud aumenta con el estudio de la novedad: SES_VLR_ESTDIO := SES_VLR_ESTDIO + TMP_VLR_ESTDIOS.
**Por qué se clasificó así:** SES_VLR_ESTDIO := SES_VLR_ESTDIO + estudio de la novedad

**Condición en la forma:**
```sql
:SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :SES.TMP_VLR_ESTDIOS
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_SOLICITUD`

### RN-NEW-25 · Con concepto DES el descuento de la solicitud aumenta con el descuento de la novedad

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Si el concepto es DES, el descuento acumulado de la solicitud aumenta con el descuento de la novedad: SES_VLOR_DESCTO := NVL(SES_VLOR_DESCTO,0) + NVL(TMP_VLOR_DESCTO,0).
**Por qué se clasificó así:** SES_VLOR_DESCTO acumula el descuento solo si el concepto es DES

**Condición en la forma:**
```sql
:TIPO = 'DES' -> :SES.SES_VLOR_DESCTO := NVL(:SES.SES_VLOR_DESCTO,0) + NVL(:TMP_VLOR_DESCTO,0)
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_SOLICITUD`

### RN-NEW-26 · Si el estudio neto de la novedad es positivo, la solicitud queda sin valor facturado

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Al actualizar la solicitud, si el estudio neto de la novedad es positivo (TMP_VLR_ESTDIOS - descuento > 0) se pone SES_VLOR_FCTRA := 0 (la solicitud queda sin valor facturado). La segunda parte de la condición (IC/MV/GL) no aplica a AC/TS.
**Por qué se clasificó así:** SES_VLOR_FCTRA := 0 solo si estudio - descuento > 0 (sección 10.5)

**Condición en la forma:**
```sql
((NVL(:TMP_VLR_ESTDIOS,0) - NVL(:SES.TMP_VLOR_DESCTO,0)) > 0) OR (NVL(:SES.SES_VLOR_DESCTO,0) > 0 AND :TMP_TPO_SLCTUD IN ('IC','MV','GL')) -> :SES.SES_VLOR_FCTRA := 0
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_CAMPOS_SOLICITUD`

### RN-NEW-27 · El historial de novedades antepone el tipo de novedad o reemplaza los indicadores N y S

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Historial de novedades en SES_DEUDA: si SES_DEUDA es 'N' o 'S' se reemplaza por el tipo de novedad rellenado a 4 caracteres; si no, se antepone el tipo de novedad (RPAD a 4) al valor existente.
**Por qué se clasificó así:** historial de novedades en SES_DEUDA (prefijo con el tipo de novedad); luego ACTUALIZA_PGO recalcula (Q-029)

**Condición en la forma:**
```sql
IF :SES_DEUDA IN ('N','S') THEN :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ') ELSE :SES_DEUDA := RPAD(:TMP_TPO_SLCTUD,4,' ') || :SES_DEUDA
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_CAMPOS_SOLICITUD`

### RN-045 · Sin saldo entre estudio, descuento y pago, la solicitud queda sin deuda y se pisa el historial

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** Marca de deuda: si estudio acumulado - descuento acumulado - pago pagado = 0, SES_DEUDA := 'N' (sin deuda). Esta asignación sobrescribe el historial de R-040.
**Por qué se clasificó así:** marca de deuda 'N' si estudio - descuento - pagado = 0 (también la recalcula el trigger ACTUALIZA_PGO)

**Condición en la forma:**
```sql
:SES_VLR_ESTDIO - :SES.SES_VLOR_DESCTO - :SES.SES_PGO_PGDO = 0 -> :SES_DEUDA := 'N'
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_CAMPOS_SOLICITUD`
**Preguntas abiertas:** D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES),

### RN-NEW-28 · Si la solicitud no trae marca UAR, al actualizar se guarda como N

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Req. 17094: si SES_UAR es nulo se guarda 'N' en la actualización.
**Por qué se clasificó así:** SES_UAR := 'N' si es nulo

**Condición en la forma:**
```sql
:ses.ses_uar IS NULL -> :ses.ses_uar := 'N'
```

**Origen en la forma:** PRE-UPDATE (SES) · `fmt:L1493-L1540`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_CAMPOS_SOLICITUD`

### RN-NEW-29 · Con concepto DES y descuento mayor a 1 se registra el usuario que ejecuta la novedad

`persistencia` · `directa` · confianza media · AC, TS

**Descripción:** SES_USRIO_DESC: cuando el concepto es DES y el descuento > 1 se registra el usuario que ejecuta la novedad (la forma registra NVL(:global.logon_user, :SES_USRIO), que en la práctica guarda el último usuario que modificó la solicitud). Además SES_VLOR_FCTRA se pone en 0 solo si estudio - descuento > 0.
**Por qué se clasificó así:** SES_USRIO_DESC con el usuario de la novedad si concepto DES y descuento > 1

**Condición en la forma:**
```sql
TIPO_CONCEPTO = 'DES' AND VALOR_DESCUENTO > 1 => SES_USRIO_DESC := usuario de la novedad
```

**Origen en la forma:** REQ 10.5 · `req:requerimiento.md:L1104`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_CALCULAR_CAMPOS_SOLICITUD`

### RN-NEW-30 · Al guardar la solicitud se persisten canon, cuota de administración y póliza destino del traslado

`persistencia` · `directa` · confianza media · AC, TS

**Descripción:** Commit implícito del bloque SES (tabla base SLCTDES_ESTDIOS, permisos QRY/UPD): al guardar se actualizan solos los campos editables del bloque. AC: SES_CNON_ARRNDMNTO (canon, tras R-009/R-010) y SES_CTA_ADMNSTRCION (cuota, tras R-013/R-014). TS: los mismos dos más SES_NMRO_PLZA (póliza destino del traslado). Además se persisten las columnas que asigna el código: SES_CDGO_ANLSTA (R-011), SES_TPO_SLCTUD (R-038), SES_VLOR_FCTRA (R-039), SES_DEUDA (R-040/R-044), SES_USRIO y SES_FCHA_ACTLZCION (R-041), SES_VLR_ESTDIO (R-042), SES_VLOR_DESCTO (R-043), SES_UAR (R-045) y SES_USRIO_DESC (R-028). Los campos temporales TMP_ y LIQ_ no se persisten. El descuento (TMP_VLOR_DESCTO) no es columna: solo alimenta SES_VLOR_DESCTO.
**Por qué se clasificó así:** UPDATE de SLCTDES_ESTDIOS con canon, cuota y, en TS, la póliza destino, más las columnas calculadas

**Condición en la forma:**
```sql
UPDATE SLCTDES_ESTDIOS SET SES_CNON_ARRNDMNTO = :SES.SES_CNON_ARRNDMNTO [AC, TS], SES_CTA_ADMNSTRCION = :SES.SES_CTA_ADMNSTRCION [AC, TS], SES_NMRO_PLZA = :SES.SES_NMRO_PLZA [solo TS] WHERE SES_NMRO = :SES.SES_NMRO
```

**Origen en la forma:** Commit implicito del bloque SES · `doc:L796-L798`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_ACTUALIZAR_SOLICITUD`

### RN-NEW-32 · El resultado definitivo de cada arrendatario vigente reemplaza al anterior en un solo ciclo

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Patrón de resultado definitivo por arrendatario vigente (replica ANALISIS_WEB), común a aplazamientos y éxitos: (1) reestudio: auditoría + SES_TPO_SLCTUD='RE' + resultado provisional 'P'; (2) marcar el provisional como 'D' con analista '999'; (3) DELETE del resultado anterior en RSLTDO_ESTDIO; (4) INSERT de la cabecera (02 o 01) con sus subcódigos; (5) COMMIT. Marcar 'D' cierra la solicitud. El reestudio agrega una fila de auditoría con el tipo de la novedad.
**Por qué se clasificó así:** patrón de resultado definitivo por arrendatario vigente (reestudio, marcar D, delete, insert)

**Condición en la forma:**
```sql
por cada arrendatario vigente: reestudio ('RE' + 'P') -> marcar 'D' analista '999' -> DELETE RSLTDO_ESTDIO anterior -> INSERT nuevo + subcódigos -> COMMIT
```

**Origen en la forma:** REQ 5.2 / 7.3 · `req:requerimiento.md:L655`
**Tablas:** `RSLTDO_ESTDIO`, `RSLTDOS_ARRNDTRIOS`, `ARRNDTRIOS`, `AUDTRIAS_SLCTDES`, `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_REGISTRAR_REESTUDIO`, `PRC_MARCAR_RESULTADO_DEFINITIVO`, `PRC_ELIMINAR_RESULTADO_ANTERIOR`, `PRC_INSERTAR_RESULTADO_NUEVO`, `PRC_REGISTRAR_RESULTADO`
**Preguntas abiertas:** D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES),; D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, obs

### RN-NEW-33 · Se registra un resultado provisional por cada arrendatario de la solicitud estudiada

`persistencia` · `adaptada` · confianza alta · AC, TS

**Descripción:** DAR_RESULTADO_PROVISIONAL recorre todos los registros del bloque ARR e inserta un resultado provisional ('P') por arrendatario en RSLTDOS_ARRNDTRIOS: rea_nmro_slctud = ARR_NMRO_SLCTUD, rea_fcha_rsltdo = :FECHA (SYSDATE del POST-QUERY), rea_tpo_estdio = TMP_TPO_SLCTUD (AC o TS), rea_tpo_rsltdo = 'P', rea_fcha_entrga = SYSDATE, rea_cdgo_anlsta = SES_CDGO_ANLSTA, rea_usrio = usuario, rea_fcha_actlzcion = SYSDATE, rea_punto_atencion = REA_PUNTO_ATENCION.
**En la API:** Por cada arrendatario vigente de la solicitud se registra primero el resultado provisional 'P' (reestudio) como paso del patrón de resultado definitivo (Q-045); luego se marca 'D' con analista '999', se elimina el resultado anterior y se inserta el nuevo. Se usa el punto de atención de la entrada (default '01').
**Por qué se clasificó así:** la forma dejaba el provisional; el requerimiento lo convierte en definitivo

**Condición en la forma:**
```sql
INSERT INTO Rsltdos_Arrndtrios (rea_nmro_slctud, rea_fcha_rsltdo, rea_tpo_estdio, rea_tpo_rsltdo, rea_fcha_entrga, rea_cdgo_anlsta, rea_usrio, rea_fcha_actlzcion, rea_punto_atencion) VALUES (:ARR_NMRO_SLCTUD, Fecha, :TMP_TPO_SLCTUD, 'P', sysdate, :ses_cdgo_anlsta, :parameter.p_codigo_usuario, sysdate, :rea_punto_atencion) por cada registro de ARR
```

**Origen en la forma:** DAR_RESULTADO_PROVISIONAL · `fmt:L7412-L7448`
**Tablas:** `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_REGISTRAR_REESTUDIO`, `PRC_REGISTRAR_RESULTADO`

### RN-NEW-34 · Un arrendatario sin tipo aborta el resultado provisional y marca la generación como fallida

`validacion_campo` · `adaptada` · confianza alta · AC, TS

**Descripción:** Si algún arrendatario del bloque ARR no tiene tipo de arrendatario (ARR_TPO_ARRNDTRIO nulo), se aborta la generación del resultado provisional y GLOBAL.TERMINA_BIEN := 'N'.
**En la API:** Si la solicitud no tiene arrendatarios vigentes, o alguno no tiene tipo de arrendatario, no se genera el resultado: rechazar con 1010 (CONFLICTO) y ROLLBACK. Mensaje sugerido: 'La solicitud no tiene arrendatarios vigentes para generar el resultado.'
**Por qué se clasificó así:** la forma abortaba con una bandera de pantalla; equivalente: código 1010

**Condición en la forma:**
```sql
:ARR_TPO_ARRNDTRIO IS NULL -> :GLOBAL.TERMINA_BIEN := 'N'; EXIT
```

**Origen en la forma:** DAR_RESULTADO_PROVISIONAL · `fmt:L7412-L7448`
**Tablas:** `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_VALIDAR_ARRENDATARIOS`

### RN-NEW-35 · Un fallo al insertar el resultado provisional muestra error; si sale bien se informa el reestudio

`integracion` · `adaptada` · confianza alta · AC, TS

**Descripción:** Errores en el insert del resultado provisional: una excepción muestra el SQLERRM seguido de 'ERROR INSERTANDO'; si el insert no afecta registros (SQL%NOTFOUND) se muestra el mensaje y se sale de la forma sin commit. Al terminar con TERMINA_BIEN = 'S' se informa que la solicitud fue enviada a reestudio.
**En la API:** Si falla el insert del resultado o no afecta registros, ROLLBACK y devolver 9999 (INTERNO) con mensaje saneado, sin exponer SQLERRM. El mensaje de envío a reestudio es de pantalla y no aplica.
**Por qué se clasificó así:** manejo de errores de la forma convertido al esquema de códigos de la API

**Condición en la forma:**
```sql
SQL%NOTFOUND -> EXIT_FORM(NO_COMMIT); EXCEPTION WHEN OTHERS -> MOSTRAR_MENSAJE(SQLERRM || 'ERROR INSERTANDO'); :GLOBAL.TERMINA_BIEN = 'S' -> mensaje informativo
```

**Mensaje al usuario:** La Solicitud no se Asigno para Reestudio, Intente de Nuevo
**Origen en la forma:** DAR_RESULTADO_PROVISIONAL · `fmt:L7412-L7448`
**Tablas:** `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_REGISTRAR_REESTUDIO`

### RN-NEW-36 · Una ampliación de canon exitosa actualiza valores, registra resultado definitivo 01 y cierra

`persistencia` · `directa` · confianza alta · AC

**Descripción:** AC exitosa: actualiza canon/cuota en SLCTDES_ESTDIOS, suma estudio y descuento acumulados, y registra resultado DEFINITIVO '01' por arrendatario conservando todos los subcódigos '01' previos (copia las filas del último resultado; no inventa uno nuevo). Marca 'D' y cierra la solicitud; no cambia la póliza. La forma dejaba el resultado provisional. Estado de salida OK.
**Por qué se clasificó así:** AC exitosa: resultado definitivo 01 conservando subcódigos; cierra la solicitud; código 0

**Condición en la forma:**
```sql
AC pasa todas las validaciones => resultado definitivo '01' + subcódigos previos; marca 'D' (analista '999') => codigo 0, estado OK, categoria OK
```

**Mensaje al usuario:** Operacion ejecutada correctamente.
**Origen en la forma:** REQ 3.3.1 / 4.2 / 9.7 · `req:requerimiento.md:L421`
**Tablas:** `SLCTDES_ESTDIOS`, `RSLTDO_ESTDIO`, `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_RESULTADO_ANTERIOR`, `PRC_INSERTAR_RESULTADO_NUEVO`, `PRC_REGISTRAR_RESULTADO`, `PRC_EJECUTAR_AC`
**Preguntas abiertas:** D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, obs

### RN-NEW-38 · La solicitud se cierra marcando como definitivo el resultado de cada arrendatario

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Cierre de solicitud: AC exitosa, TS exitoso (1024/1031) y los aplazamientos (1020/1021/1025) cierran la solicitud marcando el resultado del arrendatario como 'D'. En la forma la AC dejaba el resultado provisional.
**Por qué se clasificó así:** cierre de la solicitud marcando el resultado como 'D' en éxitos y aplazamientos

**Condición en la forma:**
```sql
AC exitosa OR TS exitoso OR aplazamiento => resultado del arrendatario marcado 'D' (definitivo, analista '999')
```

**Origen en la forma:** REQ 9.3 / 5.2 · `req:requerimiento.md:L956`
**Tablas:** `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_MARCAR_RESULTADO_DEFINITIVO`, `PRC_REGISTRAR_RESULTADO`

### RN-NEW-39 · Al confirmar con valor de liquidación positivo se calculan impuestos y se genera el recibo

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Liquidación en KEY-COMMIT: se hace COMMIT; si VALOR_LIQUIDACION > 0 se calculan impuestos con Impuestos.CalcPgoSol(Estudio - Descuento, 1) y, si el tipo de solicitud no es IN (Inducción, Mantis 65705), se genera el recibo con ABR_INSERTA_RCBO(ciudad, oficina, Mensaje). Si ABR_INSERTA_RCBO devuelve mensaje, se muestra como error y se detiene. Nota: ABR_INSERTA_RCBO usa :VALOR_LIQUIDACION y no el valor de CalcPgoSol; esa llamada solo reconstruye LISTINSR.
**Por qué se clasificó así:** si la liquidación es >= 1 y la solicitud no es IN, se genera el recibo; con interruptor 'S' la liquidación es 0 (Q-051)

**Condición en la forma:**
```sql
:VALOR_LIQUIDACION > 0 -> Impuestos.CalcPgoSol((Estudio - Descuento),1); IF :SES.SES_TPO_SLCTUD != 'IN' THEN ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad, :PARAMETER.P_Oficina, Mensaje); IF Mensaje IS NOT NULL -> MOSTRAR_MENSAJE(Mensaje,'E',TRUE)
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `RCBOS_CJA`
**Se implementa en:** `PRC_GENERAR_RECIBO`
**Preguntas abiertas:** D-16: Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0

### RN-NEW-40 · Si no hay número de recibo se obtiene uno nuevo de la numeración de recibos de caja

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** POST-QUERY obtiene el número de recibo/liquidación (Numero_recibo) con NUMERACIONR.TRAE_SECUENCIA('Recibo Caja') si aún no existe, previo borrado de RCBOS_CJA_NRCION del usuario y sucursal. Ese número se usa luego en ABR_INSERTA_RCBO. Si falla: mensaje informativo.
**Por qué se clasificó así:** numeración del recibo con NUMERACIONR.TRAE_SECUENCIA; solo cuando hay cobro (liquidación >= 1); falla => 3001 (Q-051)

**Condición en la forma:**
```sql
NVL(:Numero_recibo,0) <= 0 -> DELETE RCBOS_CJA_NRCION WHERE RCN_SUC_CDGO = P_CODIGO_SUCURSAL AND RCN_USRIO = user; NUMERACIONR.TRAE_SECUENCIA(P_CODIGO_COMPAÑIA, P_CODIGO_SUCURSAL, 'Recibo Caja', GLOBAL.SEQ_INVESA, Numero); :Numero_recibo := Numero
```

**Mensaje al usuario:** ERROR TOMANDO NUMERACION ASEGURADORA. <SQLERRM>
**Origen en la forma:** POST-QUERY (SES) · `fmt:L1704-L1833`
**Tablas:** `RCBOS_CJA_NRCION`
**Se implementa en:** `PRC_OBTENER_NUMERACION_RECIBO`
**Preguntas abiertas:** D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACIO

### RN-NEW-41 · Un recibo sin detalle o con fallo de numeración es error interno y revierte la novedad

`integracion` · `directa` · confianza media · AC, TS

**Descripción:** Recibo de caja inconsistente (sin detalle/conceptos) o fallo de numeración o secuencia: error interno, solo cuando hay cobro. Participan PK_INTER_TESO_SAI_INT (NUEVO_DOCU, TOTAL_CONCEPTO, DET_CONCEPTO, CERRAR_LIQUIDACION).
**Por qué se clasificó así:** recibo inconsistente o fallo de numeración => 3001 con ROLLBACK, solo con cobro

**Condición en la forma:**
```sql
recibo generado sin detalle/conceptos, o sin secuencia en CG_REF_CODES, o TRAE_SECUENCIA falla => codigo 3001, categoria INTERNO, ROLLBACK
```

**Origen en la forma:** REQ 5.1 / 13.3 · `req:requerimiento.md:L624`
**Tablas:** `CG_REF_CODES`, `RCBOS_CJA`
**Se implementa en:** `PRC_OBTENER_NUMERACION_RECIBO`

### RN-01 · La conexión con Tronador se valida solo cuando hay cobro y, si cae, se revierte con código 2001

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** REEMPLAZA R-001. La conexión con Tronador (PRC_VALIDAR_CONEXION_TRONADOR / VALIDA_CONTRON vía DB Link) se valida solo cuando hay cobro (liquidación > 0), dentro de PRC_GENERAR_RECIBO, no al inicio. ORA-03114 se mapea a 2001; la transacción hace ROLLBACK. Con el interruptor en 'S' no se invoca Tronador.
**Por qué se clasificó así:** reemplaza R-001: Tronador se valida solo con cobro (liquidación > 0) => 2001

**Condición en la forma:**
```sql
liquidación >= 1 AND conexión Tronador caída (ORA-03114 / VALIDA_CONTRON falla) => codigo 2001, categoria DEPENDENCIA (HTTP 503), ROLLBACK
```

**Origen en la forma:** REQ 8.1 / 5.1 · `req:requerimiento.md:L623`
**Tablas:** `VALIDA_CONTRON`
**Se implementa en:** `PRC_VALIDAR_TRONADOR`, `PRC_EJECUTAR_BLINDADO`
**Preguntas abiertas:** D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACIO

### RN-NEW-42 · El recibo de AC y TS es por estudio de solicitud con código de cobro 70

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** ABR_INSERTA_RCBO: para AC y TS el recibo es de estudio de solicitud: texto 'Pago estudio de solicitud No. <SES_NMRO>' y código de cobro '70' (MV=73, IC=74, GP=72 no aplican). Referencia = SES_NMRO (rpad 10) || SES_FCHA_INGRSO (DD/MM/YYYY) || SES_NMRO_PLZA. IVA actual con PKG_OPERACION.FUN_VALOR_IVA.
**Por qué se clasificó así:** texto, código de cobro 70 y referencia del recibo de estudio (solo con cobro)

**Condición en la forma:**
```sql
ELSE vTexto := 'Pago estudio de solicitud No. ' || to_char(:SES_NMRO); vcobro := '70'; Referencia := rpad(to_char(:SES_NMRO),10,' ') || to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY') || to_char(:SES_NMRO_PLZA); V_IVA := PKG_OPERACION.FUN_VALOR_IVA
```

**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_RECIBO`

### RN-NEW-43 · No se crea recibo si el valor de la liquidación es menor a 1

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** ABR_INSERTA_RCBO no crea recibo si el valor de la liquidación es menor a 1: retorna silenciosamente sin mensaje.
**Por qué se clasificó así:** no se crea recibo si la liquidación es menor a 1

**Condición en la forma:**
```sql
Valor := :valor_liquidacion; IF NVL(Valor,0) < 1 THEN RETURN
```

**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Se implementa en:** `PRC_GENERAR_RECIBO`

### RN-NEW-44 · El encabezado del recibo de caja se registra tramitado con la división política del inmueble

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Inserta el encabezado del recibo en RCBOS_CJA con número = Numero_recibo, compañía '42', tipo 'R', oficina, identificación del parámetro (NMR_IDENTIFICACION/TPO_IDENTIFICACION), estado 'T' (tramitado), fecha SYSDATE, valor = VALOR_LIQUIDACION, usuario, texto, sucursal, compañía de tesorería '42' y división política. División: DIR.DI_DIVPOL_CODIGO; si es nula, la dirección de la solicitud tipo 'R'; si no, tipo 'E'. Guarda GLOBAL.RECIBO := Numero. Error: 'Error al insertar recibo <<rcbos_cja>>. <SQLERRM>'.
**Por qué se clasificó así:** insert del encabezado del recibo en RCBOS_CJA (solo con cobro)

**Condición en la forma:**
```sql
INSERT INTO RCBOS_CJA (RCC_NMRO_RCBO, RCC_CIA_CDGO, RCC_TPO_RCBO, RCC_OFI_CDGO, RCC_NMRO_IDNTFCCION, RCC_TPO_IDNTFCCION, RCC_ESTDO_RCBO, RCC_FCHA_RCBO, RCC_VLOR_RCBO, RCC_USRIO, RCC_FCHA_MDFCCION, RCC_TXTO, RCC_SUC_CDGO, RCC_CIA_CDGO_TES, RCC_DIV_CDGO) VALUES (Numero,'42','R',Oficina,:PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION,'T',Fecha,Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,vTexto,:PARAMETER.P_CODIGO_SUCURSAL,'42',V_DIVISION_POL)
```

**Mensaje al usuario:** Error al insertar recibo <<rcbos_cja>>. <SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `RCBOS_CJA`, `DIRECCIONES`
**Se implementa en:** `PRC_INSERTAR_ENCABEZADO_RECIBO`

### RN-NEW-45 · La liquidación del recibo se crea en Tronador con una descripción de máximo 200 caracteres

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Crea el documento de liquidación en Tronador con pk_inter_teso_sai_int.nuevo_docu(Numero, P_CIA_TRO42, 'E', NMR_IDENTIFICACION, TPO_IDENTIFICACION, actividad (NVL(PARAMETER.ACTIVIDAD,1)), VALOR_LIQUIDACION, P_CON_TESO, P_AGCIA_TRON42, descripción, texto, SES_NMRO_PLZA, lower(user)). La descripción es 'Solicitud : <n>' + dirección del inmueble + 'ADMINISTRADO POR : ' + DSP_PLZA, truncada a 200 caracteres. Si falla, Mensaje := SQLERRM y se aborta.
**Por qué se clasificó así:** creación del documento de liquidación en Tronador (nuevo_docu)

**Condición en la forma:**
```sql
pk_inter_teso_sai_int.nuevo_docu(TO_CHAR(Numero), :PARAMETER.P_CIA_TRO42, 'E', :PARAMETER.NMR_IDENTIFICACION, :PARAMETER.TPO_IDENTIFICACION, vTpoActvidad, :VALOR_LIQUIDACION, ConcepT, vAgencia, vDescripcion, vTexto, TO_CHAR(:SES_NMRO_PLZA), Lower(user)); vDescripcion := SUBSTR(vDescripcion,1,200)
```

**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Se implementa en:** `PRC_REGISTRAR_DOCUMENTO_TRONADOR`
**Preguntas abiertas:** D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACIO

### RN-NEW-46 · El detalle del recibo registra el valor pagado con el código de cobro del estudio

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Inserta el detalle del recibo en DTLLES_RCBOS_CJA (referencia, número, compañía '42', tipo 'R', origen 'R', tipo referencia '01', código de cobro vCobro ('70'), valor pagado = VALOR_LIQUIDACION, usuario, SYSDATE). Error: 'Error al insertar <<DTLLE_RCBOS_CJA>> .<SQLERRM>'.
**Por qué se clasificó así:** insert del detalle del recibo en DTLLES_RCBOS_CJA

**Condición en la forma:**
```sql
INSERT INTO DTLLES_RCBOS_CJA VALUES (Referencia, Numero, '42', 'R', 'R', '01', vCobro, Valor, :PARAMETER.P_CODIGO_USUARIO, sysdate)
```

**Mensaje al usuario:** Error al insertar <<DTLLE_RCBOS_CJA>> .<SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `DTLLES_RCBOS_CJA`
**Se implementa en:** `PRC_INSERTAR_DETALLE_RECIBO`

### RN-NEW-47 · El valor base del recibo se calcula sin IVA y se reporta a tesorería como concepto

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Concepto base del recibo (PSE): el concepto sale de LISTINSR (segundo ítem tras TOT) y su descripción de RETDESCCONCPTO. El valor base es v_valor_e = ROUND(VALOR_LIQUIDACION / (1 + V_IVA/100), 0). Se inserta en CNCPTOS_DTLLE_RCBOS (tipo 'P') y se reporta a tesorería con pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, v_valor_e). Error: 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .<SQLERRM>'.
**Por qué se clasificó así:** concepto base del recibo (PSE) con IVA de PKG_OPERACION.FUN_VALOR_IVA (Q-054)

**Condición en la forma:**
```sql
v_valor_e := round(:valor_liquidacion / (1 + (V_IVA/100)),0); INSERT INTO CNCPTOS_DTLLE_RCBOS ... VALUES (Referencia,Numero,'42','R','R',vCobro,ConceptoETS,'P',NVL(V_Valor_e,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL); pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, NVL(V_Valor_e,0))
```

**Mensaje al usuario:** Error al insertar <<CNCPTO_DTLLE_RCBOS>> .<SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `CNCPTOS_DTLLE_RCBOS`, `CNCPTOS_RCDOS`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_RECIBO`, `PRC_INSERTAR_CONCEPTOS_RECIBO`
**Preguntas abiertas:** D-21: Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el

### RN-NEW-48 · El IVA del recibo es la diferencia con el valor base y, si es cero, se muestra error

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Concepto de IVA del recibo: valor = VALOR_LIQUIDACION - v_valor_e. Si es distinto de 0 se inserta en CNCPTOS_DTLLE_RCBOS con el concepto de LISTINSR (normalmente IVAS) y se informa a tesorería con det_concepto. Si el IVA calculado es 0 se muestra error y se detiene (MOSTRAR_MENSAJE con TRUE).
**Por qué se clasificó así:** concepto IVA del recibo (IVAS); si falta, error y ROLLBACK (3001)

**Condición en la forma:**
```sql
v_valor := :VALOR_LIQUIDACION - NVL(V_Valor_e,0); IF NVL(v_Valor,0) <> 0 THEN INSERT INTO CNCPTOS_DTLLE_RCBOS ... Concepto, NVL(V_Valor,0); IF Concepto = 'IVAS' THEN v_VALOR_IVA := v_Valor; pk_inter_teso_sai_int.det_concepto(Numero, ConceptoEts, Concepto, DescConce, v_valor_iva) ELSE error
```

**Mensaje al usuario:** No hay concepto de IVA de estudios, no se puede generar la liquidación.
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `CNCPTOS_DTLLE_RCBOS`
**Se implementa en:** `PRC_CALCULAR_CONCEPTOS_RECIBO`, `PRC_INSERTAR_CONCEPTOS_RECIBO`
**Preguntas abiertas:** D-21: Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el

### RN-NEW-49 · El recibo se relaciona en caja y la liquidación se cierra en Tronador

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Relaciona el recibo en RLCION_RCBOS_CJA (compañía '40', número, 0, fecha, 0, VALOR_LIQUIDACION, 0, factura 0, usuario, SYSDATE, 'P', identificación y tipo de identificación del parámetro) y cierra la liquidación en Tronador con pk_inter_teso_sai_int.cerrar_liquidacion(Numero, P_CIA_TRO42, 'E', fecha 'YYYYMMDD HH24:MI:SS'). Errores: 'Error al insertar <<RLCION_RCBOS_CJA>> .<SQLERRM>' y 'Error al llamar procedimiento cerrar_liquidacion.<SQLERRM>'.
**Por qué se clasificó así:** relación del recibo en RLCION_RCBOS_CJA y cierre de la liquidación en Tronador

**Condición en la forma:**
```sql
INSERT INTO RLCION_RCBOS_CJA VALUES ('40',Numero,0,Fecha,0,:VALOR_LIQUIDACION,0,Factura,:PARAMETER.P_CODIGO_USUARIO,sysdate,'P',:PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION); pk_inter_teso_sai_int.cerrar_liquidacion(Numero, :PARAMETER.P_CIA_TRO42, 'E', TO_CHAR(Fecha,'YYYYMMDD HH24:MI:SS'))
```

**Mensaje al usuario:** Error al insertar <<RLCION_RCBOS_CJA>> .<SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `RLCION_RCBOS_CJA`
**Se implementa en:** `PRC_RELACIONAR_RECIBO`

### RN-NEW-50 · Al terminar el recibo se informa la liquidación y se refresca si la póliza es mensual

`auditoria` · `adaptada` · confianza alta · AC, TS

**Descripción:** Al terminar el recibo se informa 'Se Creo la Liquidacion No. <Numero>' (mensaje informativo y Message). Luego se vuelve a consultar PLZAS para saber si la póliza (en TS la nueva, Mantis 76080) es de factura mensual y se refresca :POLIZA_MENSUAL (si no existe, conserva el valor previo).
**En la API:** Al terminar el recibo se devuelve el número en NUMERO_LIQUIDACION y NUMERO_RECIBO (mismo valor); el mensaje informativo de pantalla no aplica. Se vuelve a consultar PLZAS para saber si la póliza efectiva (destino en TS) es de factura mensual.
**Por qué se clasificó así:** el mensaje 'Se creó la liquidación' pasa a ser un campo de salida

**Condición en la forma:**
```sql
SELECT NVL(POL_FCTRA_MNSUAL,'N') INTO V_MENSUAL FROM PLZAS WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO (NO_DATA_FOUND -> V_MENSUAL := :POLIZA_MENSUAL); :POLIZA_MENSUAL := V_MENSUAL
```

**Mensaje al usuario:** Se Creo la Liquidacion No. <Numero>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_REGISTRAR_FACTURACION_MENSUAL`, `PRC_GENERAR_RECIBO`

### RN-044 · Un mayor valor pagado sobre el parámetro de facturación genera nota crédito pendiente

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Nota crédito por mayor valor pagado: si el concepto es MPV y el descuento > 0 y el descuento >= parámetro de facturación (PRMTRS_FCTRCN con COD_CIA=7 y CODIGO=1, DAT_NUM; 0 si falla la consulta), se inserta en NOTAS_CREDITO_CREAR (SECUENCIA SEQ_NC_IND.NEXTVAL, solicitud, liquidación, valor estudio SES_VLR_ESTDIO, mayor valor pagado TMP_VLOR_DESCTO, fecha radicación SES_FCHA_INGRSO, usuario, SYSDATE, estado 'P', sucursal). Error: 'Error al insertar en NOTAS_CREDITO_CREAR <SQLERRM>'. TIPO es 'DES' por defecto, así que solo aplica si el usuario cambia el concepto a MPV.
**Por qué se clasificó así:** nota crédito por concepto MPV con descuento >= parámetro; solo con cobro

**Condición en la forma:**
```sql
:TIPO = 'MPV' AND :TMP_VLOR_DESCTO > 0 AND :TMP_VLOR_DESCTO >= V_VALOR_PAR (SELECT DAT_NUM FROM PRMTRS_FCTRCN WHERE COD_CIA = 7 AND CODIGO = 1) -> INSERT INTO NOTAS_CREDITO_CREAR (SECUENCIA,SOLICITUD,LIQUIDACION,VALOR_ESTUDIO,MAYOR_VALOR_PAGADO,FECHA_RADICACION,USUARIO_CREACION,FECHA_CREACION,ESTADO,FACTURA_DIAN,FACTURA_SAI,SUCURSAL,NOTA_CREDITO_CREADA,FECHA_CREACION_NOTA)
```

**Mensaje al usuario:** Error al insertar en NOTAS_CREDITO_CREAR <SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `NOTAS_CREDITO_CREAR`, `PRMTRS_FCTRCN`
**Se implementa en:** `PRC_REGISTRAR_NOTA_CREDITO`

### RN-NEW-51 · Con póliza de factura mensual se registran la facturación y su relación con el recibo

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Factura mensual con recibo: si la póliza es de factura mensual (POLIZA_MENSUAL = 'S') se inserta en FCTRCION_SLCTDES (solicitud, póliza, número recibo, 0, NULL, valor = base + IVA, NULL, 'N', 0, NULL, 0, base, IVA, usuario, SYSDATE) y en RELACION_FACTURAS_RCBOS (secuencia SEQ_REL_FCTRAS_RCBOS, factura 0, compañía '42', sucursal, recibo, póliza, SYSDATE, valor base+IVA, usuario, SYSDATE). Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' y 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>'.
**Por qué se clasificó así:** factura mensual con recibo (Q-053 duplicada)

**Condición en la forma:**
```sql
:POLIZA_MENSUAL = 'S' -> INSERT INTO FCTRCION_SLCTDES VALUES (:SES_NMRO,:SES_NMRO_PLZA,Numero,0,NULL,NVL(V_VALOR_E,0)+NVL(v_VALOR_IVA,0),null,'N',0,NULL,0,NVL(V_VALOR_E,0),NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,sysdate); INSERT INTO RELACION_FACTURAS_RCBOS (RFR_SECUENCIA, RFR_NRO_FACTURA, RFR_CODIGO_CIA, RFR_SUCURSAL, RFR_NRO_RECIBO, RFR_NRO_POLIZA, RFR_FECHA_COBRO, RFR_VALOR_FACTURA, RFR_USUARIO, RFR_FCHA_MODIFICACION)
```

**Mensaje al usuario:** Error al insertar en FCTRAS_SLCTDES <SQLERRM>
**Origen en la forma:** ABR_INSERTA_RCBO · `fmt:L8441-L8962`
**Tablas:** `FCTRCION_SLCTDES`, `RELACION_FACTURAS_RCBOS`
**Se implementa en:** `PRC_REGISTRAR_FACTURACION_MENSUAL`

### RN-NEW-52 · Con liquidación en cero y póliza mensual se registran valores en cero para el cierre

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** Liquidación en cero: cuando VALOR_LIQUIDACION no es > 0, no hay recibo, pero si la póliza es de factura mensual (se vuelve a consultar PLZAS para refrescar POLIZA_MENSUAL) se insertan registros en cero para el cierre mensual (SPPC 28/11/2020): FCTRCION_SLCTDES (solicitud, póliza, 0, 0, NULL, 0, null, 'S', 0, null, 0, 0, 0, usuario, SYSDATE) y RELACION_FACTURAS_RCBOS (factura 0, compañía '42', sucursal, recibo 0, póliza, SYSDATE, valor 0) seguido de COMMIT_FORM. Errores: 'Error al insertar en FCTRAS_SLCTDES <SQLERRM>' / 'Error al insertar en RELACION_FACTURAS_RCBOS <SQLERRM>' (se asigna a la variable Mensaje y se retorna).
**Por qué se clasificó así:** factura mensual con liquidación en cero: registros en 0 para el cierre mensual (caso habitual con interruptor 'S')

**Condición en la forma:**
```sql
NOT (:VALOR_LIQUIDACION > 0) AND :POLIZA_MENSUAL = 'S' -> INSERT INTO FCTRCION_SLCTDES VALUES (:SES_NMRO,:SES_NMRO_PLZA,0,0,NULL,0,null,'S',0,null,0,0,0,:PARAMETER.P_CODIGO_USUARIO,sysdate); INSERT INTO RELACION_FACTURAS_RCBOS (...) VALUES (SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,0,:SES_NMRO_PLZA,SYSDATE,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE); COMMIT_FORM
```

**Mensaje al usuario:** Error al insertar en FCTRAS_SLCTDES <SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `FCTRCION_SLCTDES`, `RELACION_FACTURAS_RCBOS`, `PLZAS`
**Se implementa en:** `PRC_REGISTRAR_FACTURACION_MENSUAL`

### RN-NEW-53 · Con póliza mensual y traslado se confirma que el recibo tenga factura antes de guardar

`estado` · `adaptada` · confianza media · AC, TS

**Descripción:** Verificación de la factura mensual tras generar el recibo (Mantis 58553 traslado de pólizas / 76080): se consulta de nuevo la póliza y si POLIZA_MENSUAL = 'S' y POLIZA_MENSUAL_TS = 'S' y hay Numero_recibo, se cuenta el recibo en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si existen en ambas se hace COMMIT_FORM, si no se muestra error. POLIZA_MENSUAL_TS solo se carga al validar SES_NMRO_PLZA (TS); en AC es nulo y esta verificación no se ejecuta.
**En la API:** Cuando la póliza efectiva es de factura mensual y hay recibo, verificar que existan los registros en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguno, ROLLBACK y devolver 9999 (INTERNO). Aplica en AC y en TS sin depender de variables de pantalla.
**Por qué se clasificó así:** la forma solo lo verificaba en TS con variables de pantalla; el requerimiento lo aplica a la póliza efectiva

**Condición en la forma:**
```sql
:POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' AND :Numero_recibo IS NOT NULL -> SELECT COUNT(8) FROM FCTRCION_SLCTDES WHERE FCS_LQDCION = :Numero_recibo; SELECT COUNT(8) FROM RELACION_FACTURAS_RCBOS WHERE RFR_NRO_RECIBO = :Numero_recibo; IF NVL(existe_recibo,0) > 0 AND NVL(EXISTE_FCTRA,0) > 0 THEN COMMIT_FORM ELSE error
```

**Mensaje al usuario:** Error en la Radiciación. No insertó la solicitud en Factura mensual
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `FCTRCION_SLCTDES`, `RELACION_FACTURAS_RCBOS`, `PLZAS`
**Se implementa en:** `PRC_VERIFICAR_FACTURACION_MENSUAL`

### RN-NEW-54 · Un recibo generado debe existir en caja o se sale con reversión total; si no, se anula

`auditoria` · `adaptada` · confianza alta · AC, TS

**Descripción:** Verificación posterior del recibo generado (DAP 10/09/2013, Mantis interno 18025): si GLOBAL.RECIBO <> '0' se verifica que el recibo exista en RCBOS_CJA; si no existe se muestra el error y se sale de la forma con rollback total. Se busca el detalle en DTLLES_RCBOS_CJA y los conceptos en CNCPTOS_DTLLE_RCBOS con MAX(); si hay excepción se anula el recibo (RCC_ESTDO_RCBO := 'V') y COMMIT. Nota: MAX() sobre cero filas no genera excepción (devuelve NULL), por lo que en la práctica la anulación del detalle y de los conceptos no se dispara. Al final GLOBAL.RECIBO := '0'.
**En la API:** Tras generar el recibo, verificar que exista en RCBOS_CJA y que tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno, ROLLBACK y devolver 3001 (INTERNO). La verificación debe comprobar filas reales, no solo MAX().
**Por qué se clasificó así:** la forma anulaba el recibo con un MAX() que nunca falla; en la API se rechaza con 3001

**Condición en la forma:**
```sql
:global.recibo <> '0' -> SELECT RCC_NMRO_RCBO FROM RCBOS_CJA WHERE RCC_NMRO_RCBO = TO_NUMBER(:global.recibo) (WHEN OTHERS -> EXIT_FORM(NO_COMMIT, FULL_ROLLBACK)); SELECT max(DRC_NMRO_RCBO) FROM DTLLES_RCBOS_CJA ...; SELECT max(CDR_NMRO_RCBO) FROM CNCPTOS_DTLLE_RCBOS ...; (WHEN OTHERS -> UPDATE RCBOS_CJA SET RCC_ESTDO_RCBO = 'V'; COMMIT); :global.recibo := '0'
```

**Mensaje al usuario:** Error: no quedo grabada la liquidación.<SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `RCBOS_CJA`, `DTLLES_RCBOS_CJA`, `CNCPTOS_DTLLE_RCBOS`
**Se implementa en:** `PRC_VERIFICAR_RECIBO`

### RN-NEW-55 · Se genera recibo y se numera la liquidación solo si la novedad se ejecuta con cobro

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** REEMPLAZA R-052. Condiciones para generar recibo y poblar NUMERO_LIQUIDACION/NUMERO_RECIBO (mismas del KEY-COMMIT): la novedad se ejecuta (0 en AC; 1024 o 1031 en TS), la liquidación es >= 1 (con interruptor 'S' siempre 0, no se llenan), la solicitud no es de tipo IN, y el recibo se genera bien: conexión Tronador (2001), secuencia de numeración en CG_REF_CODES dominio SECUENCIA por sucursal y cia INVESA (3001) y verificación de integridad del recibo (3001). Cualquier falla hace ROLLBACK de toda la novedad. Ambos campos traen el mismo número (NUMERACIONR.TRAE_SECUENCIA). Ruta de cobro no probada en DEV.
**Por qué se clasificó así:** reemplaza R-052: condiciones para generar recibo y poblar NUMERO_LIQUIDACION/NUMERO_RECIBO; ruta de cobro no probada

**Condición en la forma:**
```sql
novedad ejecutada AND liquidación >= 1 AND SES_TPO_SLCTUD <> 'IN' => generar recibo; falla secuencia/numeración/verificación => codigo 3001 y ROLLBACK
```

**Origen en la forma:** REQ 10.6 / 13.3 · `req:requerimiento.md:L1126`
**Tablas:** `RCBOS_CJA`, `DTLLES_RCBOS_CJA`, `CNCPTOS_DTLLE_RCBOS`, `RLCION_RCBOS_CJA`, `CG_REF_CODES`
**Se implementa en:** `PRC_GENERAR_RECIBO`
**Preguntas abiertas:** D-16: Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0

### RN-NEW-56 · La ejecución exitosa se confirma con un solo COMMIT y los aplazamientos confirman antes

`persistencia` · `directa` · confianza alta · AC, TS

**Descripción:** REEMPLAZA R-047. Transaccionalidad: la ejecución exitosa (AC, 1024, 1031) consolida novedad, resultado definitivo, recibo, facturación y dirección con un único COMMIT final; ROLLBACK ante error. Los aplazamientos (1020/1021/1025) hacen COMMIT interno del resultado definitivo aplazado y un ROLLBACK posterior del consumidor no lo revierte. PK_INTER_TESO_SAI_INT no hace COMMIT propio.
**Por qué se clasificó así:** reemplaza R-047: transacción única con COMMIT final; los aplazamientos hacen COMMIT interno

**Condición en la forma:**
```sql
validaciones OK => ejecutar y COMMIT único; error => ROLLBACK; aplazamiento => COMMIT interno del resultado
```

**Origen en la forma:** REQ 1 / 9.1 · `req:requerimiento.md:L941`
**Se implementa en:** `PRC_EJECUTAR_AC`, `PRC_EJECUTAR_TS`, `PRC_EJECUTAR_APLAZAMIENTO`, `PRC_PROCESAR_NOVEDAD`, `PRC_EJECUTAR_BLINDADO`

### RN-NEW-57 · Al cerrar el guardado se confirma la solicitud salvo error y se bloquea la edición

`estado` · `adaptada` · confianza media · AC, TS

**Descripción:** Cierre del guardado: si el estado de la forma no es 'QUERY' muestra error con SQLERRM; si no, cuando no hay Mensaje y la novedad no es GL se ejecuta COMMIT_FORM (que dispara PRE-UPDATE y el commit implícito del bloque SES, R-046). Luego ACTIVAR_CONTROLES('N') bloquea la edición de campos y se vuelve a SES.SES_NMRO.
**En la API:** El cierre es un único COMMIT al final de la ejecución exitosa y ROLLBACK ante cualquier error; no hay COMMIT_FORM ni ACTIVAR_CONTROLES. Ver Q-048.
**Por qué se clasificó así:** cierre de guardado de la pantalla convertido a transacción única

**Condición en la forma:**
```sql
:System.Form_Status <> 'QUERY' -> MOSTRAR_MENSAJE('Error - ' || SQLERRM,'E',TRUE) ELSIF Mensaje IS NULL AND :TMP_TPO_SLCTUD <> 'GL' THEN COMMIT_FORM; ACTIVAR_CONTROLES('N')
```

**Mensaje al usuario:** Error - <SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `SLCTDES_ESTDIOS`
**Se implementa en:** `PRC_PROCESAR_NOVEDAD`

### RN-NEW-58 · Los errores del guardado se muestran al usuario y el error de conexión revierte todo

`estado` · `adaptada` · confianza media · AC, TS

**Descripción:** Excepciones generales del bloque de guardado: un error en la rama de estado de la póliza se muestra como 'Error - <SQLERRM>'; errores en la liquidación y en el cierre se muestran como SQLERRM con severidad de error; el error general NO_CONEXION sale con rollback (R-001).
**En la API:** Cualquier excepción no controlada hace ROLLBACK y devuelve 9999 (INTERNO) con mensaje saneado; nunca se propaga ni se expone SQLERRM.
**Por qué se clasificó así:** mensajes de error de pantalla convertidos al blindaje de la API

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error - ' || SQLERRM,'E',TRUE) / MOSTRAR_MENSAJE(SQLERRM,'E',TRUE) / MOSTRAR_MENSAJE(SQLERRM,'E',FALSE)
```

**Mensaje al usuario:** Error - <SQLERRM>
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Se implementa en:** `PRC_SET_ERROR`, `PRC_LOG`, `PRC_EJECUTAR_BLINDADO`

### RN-NEW-59 · Ante un error interno no controlado se revierte todo y se responde con código 9999

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Error interno no controlado: la capa pública nunca propaga excepciones; ante cualquier excepción no controlada hace ROLLBACK y devuelve el resultado con código 9999 (estado ERROR, categoría INTERNO, HTTP 500).
**Por qué se clasificó así:** excepción no controlada => ROLLBACK y 9999

**Condición en la forma:**
```sql
cualquier excepción no controlada => ROLLBACK y codigo 9999
```

**Origen en la forma:** REQ 1 / 5.3.1 escenario 12 · `req:requerimiento.md:L625`
**Se implementa en:** `PRC_EJECUTAR_BLINDADO`, `PRC_AMPLIACION_CANON`, `PRC_TRASLADO`, `PRC_EJECUTAR_NOVEDAD`

### RN-NEW-60 · El IVA del estudio y el del recibo deben mantenerse iguales en 19%

`calculo` · `directa` · confianza media · AC, TS

**Descripción:** Dos fuentes de IVA que deben mantenerse iguales: el estudio toma el IVA de IMPSTOS (concepto PSE, hoy 19/100) y el recibo separa base e IVA con PKG_OPERACION.FUN_VALOR_IVA (PRMTROS módulo 6, código 4, hoy 19). Si cambia el IVA deben actualizarse ambas. Con cobro, NUMERACIONR.TRAE_SECUENCIA consume la secuencia aunque haya ROLLBACK (huecos).
**Por qué se clasificó así:** dos fuentes de IVA (IMPSTOS y PRMTROS) deben coincidir; control de configuración

**Condición en la forma:**
```sql
IVA estudio (IMPSTOS 'PSE') = IVA recibo (PRMTROS modulo 6 codigo 4) = 19
```

**Origen en la forma:** REQ 13.4 / 13.5 · `req:requerimiento.md:L1385`
**Tablas:** `IMPSTOS`, `PRMTROS`
**Se implementa en:** `PRC_CARGAR_IVA_ESTUDIO`, `PRC_CALCULAR_CONCEPTOS_RECIBO`
**Preguntas abiertas:** D-12: NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACIO; D-13: Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_

### RN-NEW-61 · El interruptor de cobro define si la novedad se descuenta o se cobra con Tronador

`estado` · `directa` · confianza alta · AC, TS

**Descripción:** Interruptor de cobro C_DESCONTAR_LIQUIDACION: constante del .pks, hoy 'S' (sin cobro). Cambiarlo a 'N' exige recompilar el paquete y definir/probar la ruta de cobro (sección 13); con 'N' se usan el concepto y el descuento enviados por el consumidor y se activa la dependencia de Tronador. Decisión de producción pendiente.
**Por qué se clasificó así:** interruptor de cobro C_DESCONTAR_LIQUIDACION: constante del paquete hoy 'S'; valor de producción pendiente de decisión

**Condición en la forma:**
```sql
C_DESCONTAR_LIQUIDACION = 'S' => sin cobro, descuento automático; ='N' => cobro con concepto/descuento del consumidor y Tronador
```

**Origen en la forma:** REQ 9.2 / 13.1 · `req:requerimiento.md:L950`
**Se implementa en:** `PRC_RESOLVER_DESCUENTO`
**Preguntas abiertas:** D-05: Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al

### RN-NEW-62 · Las actualizaciones del estudio disparan la auditoría, el saldo de deuda y la sincronización

`auditoria` · `adaptada` · confianza alta · AC, TS

**Descripción:** Auditoría y triggers de BD: el paquete no los duplica. ACTUALIZA_PGO recalcula SES_DEUDA con el saldo (SES_VLR_ESTDIO - SES_VLOR_DESCTO - SES_PGO_PGDO: 0 o negativo 'N', positivo 'S') y registra deltas de canon, estudio, descuento y SES_USRIO_DESC en AUDTRIAS_SLCTDES; TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI sincroniza a Análisis Web; un trigger de DIRECCIONES graba el historial. Con el saldo en 0 la fila de auditoría sale con novedad 'N' (igual que la forma).
**En la API:** El paquete NO inserta en AUDTRIAS_SLCTDES, no recalcula SES_DEUDA por su cuenta ni sincroniza a Análisis Web: esos efectos los producen los triggers de BD (ACTUALIZA_PGO, TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de DIRECCIONES) al ejecutar el UPDATE. Debe verificarse que existan y estén habilitados.
**Por qué se clasificó así:** efecto de negocio que delega en triggers existentes; la API solo debe no duplicarlo

**Condición en la forma:**
```sql
UPDATE SLCTDES_ESTDIOS dispara ACTUALIZA_PGO y TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI; saldo <= 0 => SES_DEUDA 'N'
```

**Origen en la forma:** REQ 1 / 8.4 / 10.5 · `req:requerimiento.md:L928`
**Tablas:** `AUDTRIAS_SLCTDES`, `SLCTDES_ESTDIOS`, `DIRECCIONES`
**Se implementa en:** `PRC_PROCESAR_NOVEDAD`
**Preguntas abiertas:** D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES),

### RN-NEW-63 · Con el interruptor en N quedan sin definir el descuento y los rangos de monto VPM y MPV

`validacion_campo` · `adaptada` · confianza baja · AC, TS

**Descripción:** Pendientes de definición con el interruptor en 'N': quién calcula el descuento (el consumidor no conoce el estudio de la novedad antes de llamar), si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor como la forma, y si el paquete debe validar rangos de monto para VPM/MPV (en la forma esas validaciones están deshabilitadas). El documento no resuelve estas decisiones.
**En la API:** Solo aplica con el interruptor en 'N' (hoy no aplica). Propuesta por defecto a confirmar en Gate 1: un descuento DES mayor al estudio se rechaza con 1009; los conceptos VPM y MPV no validan rangos de monto; el consumidor decide el descuento.
**Por qué se clasificó así:** el requerimiento deja el comportamiento sin definir; se propone un valor por defecto para que la persona decida

**Condición en la forma:**
```sql
C_DESCONTAR_LIQUIDACION = 'N' AND (descuento > estudio OR concepto IN ('VPM','MPV')) => comportamiento sin definir
```

**Origen en la forma:** REQ 13.2 · `req:requerimiento.md:L1355`
**Se implementa en:** `PRC_RESOLVER_DESCUENTO`
**Preguntas abiertas:** D-05: Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al

### RN-NEW-64 · Las tarifas y aprobaciones solo tienen datos parametrizados para la sucursal 2501

`validacion_campo` · `directa` · confianza media · AC, TS

**Descripción:** La parametrización de CDGOS_RSLTDS y la tarifa de estudio está poblada para la sucursal 2501; en otra sucursal debe existir su parametrización o las reglas de tarifa y aprobación no encontrarán datos. Los subcódigos 189, 190 y 191 deben existir como tipo '02' en CDGOS_RSLTDS suc 2501.
**Por qué se clasificó así:** parametrización de CDGOS_RSLTDS y tarifa en sucursal 2501; subcódigos 189/190/191 deben existir

**Condición en la forma:**
```sql
sucursal <> 2501 sin parametrización en CDGOS_RSLTDS / VLRES_ESTDIO_INVSA => reglas de tarifa/aprobación sin datos
```

**Origen en la forma:** REQ 9.6 / 9.7 · `req:requerimiento.md:L976`
**Tablas:** `CDGOS_RSLTDS`, `VLRES_ESTDIO_INVSA`
**Se implementa en:** `PRC_CARGAR_TARIFA_ESTUDIO`

### RN-NEW-65 · La ampliación de canon fuerza el tipo de novedad AC y devuelve el resultado

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** API pública PRC_AMPLIACION_CANON(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada AC; fuerza TIPO_NOVEDAD='AC'. Comparte el blindaje transaccional (ROLLBACK + 9999).
**Por qué se clasificó así:** API pública PRC_AMPLIACION_CANON

**Condición en la forma:**
```sql
PRC_AMPLIACION_CANON => P_ENTRADA.TIPO_NOVEDAD := 'AC'; retorna T_RESULTADO
```

**Origen en la forma:** REQ 2 · `req:requerimiento.md:L64`
**Se implementa en:** `PRC_AMPLIACION_CANON`
**Preguntas abiertas:** D-10: Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro pun

### RN-NEW-67 · La novedad para consumo REST se enruta por tipo y entrega el resultado en campos sueltos

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** API pública PRC_EJECUTAR_NOVEDAD: variante para API REST que enruta a AC o TS según P_ENTRADA.TIPO_NOVEDAD y entrega el resultado en parámetros escalares OUT en este orden: P_CODIGO PLS_INTEGER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA, P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO, P_TIPO_CONCEPTO. Recomendada para el consumo REST. Recibe el record T_ENTRADA, por lo que un consumidor solo con tipos SQL escalares necesita una fachada que arme el record.
**Por qué se clasificó así:** API pública PRC_EJECUTAR_NOVEDAD con parámetros escalares

**Condición en la forma:**
```sql
PRC_EJECUTAR_NOVEDAD(P_ENTRADA IN T_ENTRADA, P_CODIGO OUT PLS_INTEGER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_REGLA OUT VARCHAR2, P_NUMERO_LIQUIDACION, P_NUMERO_RECIBO, P_VALOR_LIQUIDACION, P_VALOR_ESTUDIO, P_VALOR_DESCUENTO OUT NUMBER, P_TIPO_CONCEPTO OUT VARCHAR2)
```

**Origen en la forma:** REQ 2 · `req:requerimiento.md:L66`
**Se implementa en:** `PRC_EJECUTAR_NOVEDAD`
**Preguntas abiertas:** D-10: Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro pun

### RN-NEW-68 · El resultado de la novedad trae liquidación solo cuando la novedad se ejecuta

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Estructura de salida T_RESULTADO: CODIGO PLS_INTEGER (0 OK, >0 catálogo); ESTADO VARCHAR2(10) OK|ERROR|APLAZADO|APROBADO (APROBADO solo en TS con 1031); CATEGORIA VARCHAR2(20) OK|VALIDACION|NO_ENCONTRADO|CONFLICTO|NOTIFICACION|DEPENDENCIA|INTERNO; MENSAJE VARCHAR2(500) saneado; REGLA VARCHAR2(12); NUMERO_LIQUIDACION y NUMERO_RECIBO NUMBER (mismo valor, solo si hay recibo); VALOR_LIQUIDACION, VALOR_ESTUDIO, VALOR_DESCUENTO NUMBER; TIPO_CONCEPTO VARCHAR2(3) DES|VPM|MPV|NULL. Los campos de liquidación solo se llenan cuando la novedad se ejecuta (0 en AC; 1024 o 1031 en TS); en rechazos, aplazamientos y notificaciones vienen NULL.
**Por qué se clasificó así:** estructura de salida T_RESULTADO

**Condición en la forma:**
```sql
novedad ejecutada (AC 0; TS 1024/1031) => campos de liquidación poblados; rechazo/aplazamiento/notificación => NULL
```

**Origen en la forma:** REQ 2 · `req:requerimiento.md:L96`
**Se implementa en:** `PRC_SET_OK`, `PRC_SET_ERROR`

### RN-NEW-69 · La categoría del resultado define el código HTTP y el enrutamiento del consumidor

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Mapeo categoría -> HTTP sugerido y enrutamiento: OK 200, VALIDACION 400 (1009 -> 422), NO_ENCONTRADO 404, CONFLICTO 409, NOTIFICACION 409, DEPENDENCIA 503, INTERNO 500. El consumidor debe enrutar por CATEGORIA y no solo por ESTADO: las notificaciones 1022/1023 salen con ESTADO='ERROR' pero son 'notificar'; 1024 y 1031 son éxitos (OK, 200) aunque el estado sea APLAZADO/APROBADO; 1020/1021/1025 son CONFLICTO con estado APLAZADO (la novedad no se ejecutó).
**Por qué se clasificó así:** mapeo categoría a HTTP y enrutamiento por categoría

**Condición en la forma:**
```sql
categoria OK => 200; VALIDACION => 400 (1009 => 422); NO_ENCONTRADO => 404; CONFLICTO/NOTIFICACION => 409; DEPENDENCIA => 503; INTERNO => 500
```

**Origen en la forma:** REQ 9.4 / 12 · `req:requerimiento.md:L962`
**Se implementa en:** `FUN_CATEGORIA`, `PRC_EJECUTAR_NOVEDAD`
**Preguntas abiertas:** D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene catego

### RN-NEW-70 · El resultado de la novedad se entrega como JSON con el bloque de liquidación

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Contrato JSON de salida de las novedades: parámetros del paquete mapeados a codigo, estado, categoria, mensaje, regla y el objeto liquidacion (valorEstudio, valorDescuento, tipoConcepto, valorLiquidacion, numeroLiquidacion, numeroRecibo), más correlacionId. El microservicio arma el JSON y traduce mismoGrupoEmpresarial (booleano) a 'S'/'N' porque BOOLEAN de PL/SQL no se enlaza por JDBC antes de Oracle 23c.
**Por qué se clasificó así:** contrato JSON de salida; la traducción del booleano a S/N la hace el microservicio

**Condición en la forma:**
```sql
P_CODIGO->codigo; P_ESTADO->estado; P_CATEGORIA->categoria; P_MENSAJE->mensaje; P_REGLA->regla; P_VALOR_ESTUDIO->liquidacion.valorEstudio; P_VALOR_DESCUENTO->liquidacion.valorDescuento; P_TIPO_CONCEPTO->liquidacion.tipoConcepto; P_VALOR_LIQUIDACION->liquidacion.valorLiquidacion; P_NUMERO_LIQUIDACION->liquidacion.numeroLiquidacion; P_NUMERO_RECIBO->liquidacion.numeroRecibo
```

**Origen en la forma:** REQ 12 · `req:requerimiento.md:L1245`
**Se implementa en:** `PRC_EJECUTAR_NOVEDAD`

### RN-NEW-71 · La consulta de inmobiliaria de una póliza colectiva es de solo lectura y no propaga errores

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** API pública PRC_CONSULTAR_INMOBILIARIA(P_POLIZA IN NUMBER, P_CODIGO OUT NUMBER, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_INMOBILIARIA OUT VARCHAR2): consulta independiente de solo lectura para obtener el nombre de la inmobiliaria de una póliza colectiva. No usa el orquestador, no escribe en BD ni hace COMMIT/ROLLBACK y nunca propaga excepciones. Usa solo tipos SQL y se puede invocar directamente.
**Por qué se clasificó así:** API pública PRC_CONSULTAR_INMOBILIARIA, solo lectura

**Condición en la forma:**
```sql
PRC_CONSULTAR_INMOBILIARIA(P_POLIZA) => P_CODIGO, P_ESTADO, P_CATEGORIA, P_MENSAJE, P_INMOBILIARIA; sin escritura en BD
```

**Origen en la forma:** REQ 2 / 11 · `req:requerimiento.md:L67`
**Tablas:** `PLZAS`, `V_JURIDICOS`
**Se implementa en:** `PRC_CONSULTAR_INMOBILIARIA`
**Preguntas abiertas:** D-10: Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro pun

### RN-NEW-72 · La consulta de inmobiliaria exige un número de póliza positivo

`validacion_campo` · `directa` · confianza alta · AC, TS

**Descripción:** Consulta de inmobiliaria, entrada: el número de póliza debe ser no nulo y mayor a cero.
**Por qué se clasificó así:** consulta de inmobiliaria: póliza nula o <= 0 => 1012

**Condición en la forma:**
```sql
P_POLIZA IS NULL OR P_POLIZA <= 0 => codigo 1012, estado ERROR, categoria VALIDACION (HTTP 400)
```

**Mensaje al usuario:** El numero de poliza es obligatorio y debe ser mayor a cero.
**Origen en la forma:** REQ 11 · `req:requerimiento.md:L1175`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INMOBILIARIA`

### RN-NEW-73 · La consulta de inmobiliaria responde no encontrado si la póliza no existe

`precondicion` · `directa` · confianza alta · AC, TS

**Descripción:** Consulta de inmobiliaria: la póliza se busca en PLZAS; si no existe se devuelve no encontrado.
**Por qué se clasificó así:** consulta de inmobiliaria: póliza inexistente => 1028

**Condición en la forma:**
```sql
póliza no existe en PLZAS => codigo 1028, estado ERROR, categoria NO_ENCONTRADO (HTTP 404)
```

**Mensaje al usuario:** La poliza no existe.
**Origen en la forma:** REQ 11 · `req:requerimiento.md:L1176`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INMOBILIARIA`

### RN-NEW-74 · Solo las pólizas colectivas permiten consultar la inmobiliaria

`validacion_campo` · `directa` · confianza alta · AC, TS

**Descripción:** Consulta de inmobiliaria: solo se consulta la inmobiliaria de pólizas colectivas; si POL_TPOPLZA no es 'C' (p.ej. 'I' individual; dominio TIPOS_POLIZA en CG_REF_CODES: C=COLECTIVA, I=INDIVIDUAL) se rechaza.
**Por qué se clasificó así:** consulta de inmobiliaria: póliza no colectiva => 1030

**Condición en la forma:**
```sql
POL_TPOPLZA <> 'C' => codigo 1030, estado ERROR, categoria VALIDACION (HTTP 400)
```

**Mensaje al usuario:** La poliza no es colectiva; solo se consulta la inmobiliaria de polizas colectivas.
**Origen en la forma:** REQ 11 · `req:requerimiento.md:L1178`
**Tablas:** `PLZAS`, `CG_REF_CODES`
**Se implementa en:** `PRC_VALIDAR_POLIZA_INMOBILIARIA`

### RN-NEW-75 · La inmobiliaria es el nombre del tomador de la póliza colectiva

`calculo` · `directa` · confianza alta · AC, TS

**Descripción:** Consulta de inmobiliaria: la inmobiliaria es el tomador de la póliza colectiva (POL_PRS_TPO_IDNTFCCION / POL_PRS_NMRO_IDNTFCCION). El nombre sale de V_JURIDICOS.RAZON_SOCIAL; si el tomador no está ahí (persona natural) sale de PK_TERCEROS.F_NOMBRES (apellidos y nombres). Misma lógica de las vistas V_DATOS_POLIZA y VIEW_NVDDES_WEB_PLIZAS_NVDDES. Solo devuelve el nombre, no el documento del tomador. Sin nombre => no encontrado; con nombre => éxito con P_INMOBILIARIA.
**Por qué se clasificó así:** consulta de inmobiliaria: nombre del tomador; sin nombre => 1029

**Condición en la forma:**
```sql
nombre := V_JURIDICOS.RAZON_SOCIAL del tomador; si no está => PK_TERCEROS.F_NOMBRES; nombre nulo => codigo 1029 (NO_ENCONTRADO, 404); nombre presente => codigo 0 (OK, 200)
```

**Mensaje al usuario:** La poliza no tiene una inmobiliaria con nombre registrado.
**Origen en la forma:** REQ 11 · `req:requerimiento.md:L1170`
**Tablas:** `PLZAS`, `V_JURIDICOS`
**Se implementa en:** `PRC_OBTENER_NOMBRE_INMOBILIARIA`

### RN-NEW-76 · La consulta de inmobiliaria devuelve éxito o error interno según falle o no

`integracion` · `directa` · confianza alta · AC, TS

**Descripción:** Consulta de inmobiliaria, éxito y error interno: éxito devuelve código 0 con mensaje 'Consulta ejecutada correctamente.'; cualquier excepción devuelve 9999 con 'Error interno consultando la inmobiliaria.'. PK_TERCEROS.F_NOMBRES usa PKG_API.PRC_RETORNA_NOMBRES que escribe en BD: en una sesión de solo lectura falla (ORA-01456) y los tomadores que no están en V_JURIDICOS devuelven 9999.
**Por qué se clasificó así:** consulta de inmobiliaria: éxito 0 y excepción 9999

**Condición en la forma:**
```sql
éxito => codigo 0 (OK, 200); excepción (incl. ORA-01456 en sesión de solo lectura) => codigo 9999 (INTERNO, 500)
```

**Mensaje al usuario:** Error interno consultando la inmobiliaria.
**Origen en la forma:** REQ 8.2 / 11 · `req:requerimiento.md:L1174`
**Tablas:** `V_JURIDICOS`
**Se implementa en:** `PRC_OBTENER_NOMBRE_INMOBILIARIA`, `PRC_CONSULTAR_INMOBILIARIA`

### RN-NEW-77 · La novedad depende de sistemas y objetos externos, y algunos fallos no la bloquean

`integracion` · `directa` · confianza media · AC, TS

**Descripción:** Dependencias de datos y objetos externos del paquete: Tronador vía DB Link (PK_INTER_TESO_SAI_INT, VALIDA_CONTRON) solo con cobro; PK_TERCEROS.F_NOMBRES (nombre del tomador para 'ADMINISTRADO POR' del recibo; falla controlada => NULL, no bloquea) y PRC_VALIDAR_DIRECCION; NUMERACIONR.TRAE_SECUENCIA; ASIGNAR_ANALISTA_UNIDAD con ANLSTAS/UNDDES (reasigna analista según unidad y canon nuevo; no bloquea si falla); PRMTRS_FCTRCN/NOTAS_CREDITO_CREAR/SEQ_NC_IND (nota crédito MPV, solo con cobro). El paquete referencia 35 objetos del esquema ADMSISA más el sinónimo público DIVISION_POLITICAS.
**Por qué se clasificó así:** dependencias externas y fallos que no bloquean (analista, nombre del tomador)

**Condición en la forma:**
```sql
ASIGNAR_ANALISTA_UNIDAD falla => no bloquea; PK_TERCEROS.F_NOMBRES falla => NULL sin bloquear
```

**Origen en la forma:** REQ 8.2 / 8.3 · `req:requerimiento.md:L903`
**Tablas:** `ANLSTAS`, `UNDDES`, `PRMTRS_FCTRCN`, `NOTAS_CREDITO_CREAR`, `SEQ_NC_IND`, `DIVISION_POLITICAS`
**Se implementa en:** `PRC_REASIGNAR_ANALISTA`, `PRC_REGISTRAR_DOCUMENTO_TRONADOR`
**Preguntas abiertas:** D-08: ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un

## TS (17)

### RN-GRP · El indicador de mismo grupo empresarial solo admite S o N en traslados

`validacion_campo` · `directa` · confianza alta · TS

**Descripción:** Indicador MISMO_GRUPO_EMPRESARIAL (solo TS): NULL se toma como 'N'; solo 'S' o 'N' son válidos; cualquier otro valor ('X','s','SI') se rechaza en el paso 0 sin escribir en BD y sin incluir el valor recibido en el mensaje. En AC el indicador se ignora (se fuerza a 'N'). Lo decide el microservicio (JSON booleano mismoGrupoEmpresarial: true->'S', false/ausente->'N').
**Por qué se clasificó así:** indicador MISMO_GRUPO_EMPRESARIAL solo S/N; otro valor => 1012 RN-GRP

**Condición en la forma:**
```sql
TS y MISMO_GRUPO_EMPRESARIAL NOT IN ('S','N') (tras NULL->'N') => codigo 1012, categoria VALIDACION, regla RN-GRP
```

**Mensaje al usuario:** El indicador de mismo grupo empresarial debe ser S o N.
**Origen en la forma:** REQ 3.1.2 · `req:requerimiento.md:L206`
**Se implementa en:** `PRC_APLICAR_DEFAULTS_FIJOS`

### RN-INM · Con póliza origen de inmobiliaria 483 se notifica a la inmobiliaria sin escribir en SAI

`precondicion` · `directa` · confianza alta · TS

**Descripción:** Póliza origen inmobiliaria 483: se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique a la inmobiliaria; no se escribe nada en SAI. Se evalúa en el paso 1-pol tras la asegurabilidad y antes del resultado previo.
**Por qué se clasificó así:** TS con póliza origen 483 => 1022 NOTIFICACION

**Condición en la forma:**
```sql
póliza origen = 483 => codigo 1022, categoria NOTIFICACION, regla RN-INM
```

**Origen en la forma:** REQ 4.3 (3) / 12 · `req:requerimiento.md:L613`
**Se implementa en:** `PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN`

### RN-BRK · Con póliza origen de brokers 1993, 1994 o 1995 se notifica al broker sin escribir en SAI

`precondicion` · `directa` · confianza alta · TS

**Descripción:** Póliza origen de brokers (1993, 1994, 1995): se devuelve notificación (estado ERROR, categoría NOTIFICACION) para que el microservicio notifique al broker; no se escribe nada en SAI.
**Por qué se clasificó así:** TS con póliza origen de brokers => 1023 NOTIFICACION

**Condición en la forma:**
```sql
póliza origen IN (1993,1994,1995) => codigo 1023, categoria NOTIFICACION, regla RN-BRK
```

**Origen en la forma:** REQ 4.3 (3) / 12 · `req:requerimiento.md:L614`
**Se implementa en:** `PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN`

### RN-APR · El traslado de TS exige un resultado vigente aprobado o aplazado solo por subcódigos permitidos

`precondicion` · `directa` · confianza alta · TS

**Descripción:** Regla de aprobación para TS (PRC_VALIDAR_APROBADA): toma la última fecha de resultado (MAX(RET_FCHA_RSLTDO)) en RSLTDO_ESTDIO, lee todos los subcódigos de esa fecha, los cruza con CDGOS_RSLTDS de la sucursal 2501 y permite el traslado si hay al menos un subcódigo tipo '01' o al menos uno tipo '02' dentro de la lista C_SUBCDGS_APLAZ_TS = 18, 59, 121, 122. Es de todo o nada sobre la existencia; un 190 no invalida. El 61 ya no está en la lista. Si no hay resultado no duplica error (lo cubre 1013); si el catálogo no clasifica el subcódigo, rechaza.
**Por qué se clasificó así:** regla de aprobación para TS (01 o 02 con 18/59/121/122) => 1017

**Condición en la forma:**
```sql
NOT (count(subcódigos tipo '01') > 0 OR count(subcódigos tipo '02' IN (18,59,121,122)) > 0) => codigo 1017, regla RN-APR, categoria CONFLICTO
```

**Origen en la forma:** REQ 4.3 (6) / 4.4 · `req:requerimiento.md:L451`
**Tablas:** `RSLTDO_ESTDIO`, `CDGOS_RSLTDS`
**Se implementa en:** `PRC_VALIDAR_TS_APROBACION`

### RN-TRA · Una solicitud no admite más de dos traslados completados, sin contar los de póliza 999

`precondicion` · `directa` · confianza media · TS

**Descripción:** Un traslado no puede superar 2 traslados completados de la solicitud (conteo vía AUDTRIAS_SLCTDES); los que vienen de póliza 999 (C_POLIZA_DEFAULT) no cuentan.
**Por qué se clasificó así:** máximo 2 traslados (excluye origen 999) => 1019; el conteo por AUDTRIAS_SLCTDES tiene confianza media

**Condición en la forma:**
```sql
traslados completados (excluye origen 999) >= 2 => codigo 1019
```

**Origen en la forma:** REQ 4.3 (8) · `req:requerimiento.md:L610`
**Tablas:** `AUDTRIAS_SLCTDES`
**Se implementa en:** `PRC_VALIDAR_TS_TRASLADOS`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018; D-07: Conteo de traslados completados (DA-16): supuesto sin confirmar.

### RN-016 · En un traslado la póliza destino debe existir y se cargan su tomador y estado

`estado` · `directa` · confianza alta · TS

**Descripción:** Traslado: la póliza destino digitada debe existir en PLZAS (por número, clase y ramo del parámetro). Al validar carga el nombre del tomador (DSP_PLZA vía PK_TERCEROS.F_NOMBRES), el estado (:ESTADO) y si es de factura mensual (POLIZA_MENSUAL_TS). POST-QUERY aplica la misma verificación de existencia para la póliza actual.
**Por qué se clasificó así:** póliza destino debe indicarse y existir; falla => 1007 (Q-035 duplicada)

**Condición en la forma:**
```sql
SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION), POL_ESTADO_PLZA, NVL(POL_FCTRA_MNSUAL,'N') INTO :DSP_PLZA, :ESTADO, :POLIZA_MENSUAL_TS FROM PLZAS WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; NO_DATA_FOUND
```

**Mensaje al usuario:** La póliza digitada no existe.
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) · `fmt:L2102-L2125`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_TS_POLIZA_DESTINO`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018; D-14: Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_D

### RN-017 · En un traslado la póliza destino debe estar vigente o en estado T

`estado` · `directa` · confianza alta · TS

**Descripción:** Traslado: la póliza destino debe estar vigente (estado V o T; a diferencia de R-003, aquí R no es aceptada).
**Por qué se clasificó así:** póliza destino vigente (V/T); falla => 1008 CONFLICTO (Q-036 duplicada)

**Condición en la forma:**
```sql
:ESTADO <> 'V' AND :ESTADO <> 'T'
```

**Mensaje al usuario:** La póliza digitada no se encuentra vigente. No puede realizar la operación.
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) · `fmt:L2102-L2125`
**Tablas:** `PLZAS`
**Se implementa en:** `PRC_VALIDAR_TS_POLIZA_DESTINO`

### RN-NEW-21 · La dirección del inmueble en TS debe tener formato válido y una ciudad existente

`validacion_campo` · `directa` · confianza media · TS

**Descripción:** Dirección del inmueble (solo TS, si llega DIRECCION): se valida/estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estándar NULL => formato inválido) y se valida que la ciudad exista por CODIGO_CODAZZI en DIVISION_POLITICAS (DIVPOL_CODIGO). En AC la dirección, DIVPOL_CODIGO y TELEFONO no se procesan.
**Por qué se clasificó así:** dirección del inmueble en TS: formato inválido => 1014, ciudad inexistente => 1015

**Condición en la forma:**
```sql
estándar de dirección NULL => codigo 1014; DIVPOL_CODIGO sin ciudad en DIVISION_POLITICAS => codigo 1015
```

**Mensaje al usuario:** Dirección Urbana No Cumple Estandarización
**Origen en la forma:** REQ 4.3 (13) / 8.2 · `req:requerimiento.md:L441`
**Tablas:** `DIVISION_POLITICAS`, `DIRECCIONES`
**Se implementa en:** `PRC_VALIDAR_TS_DIRECCION`
**Preguntas abiertas:** D-02: Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018; D-11: Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo).

### RN-20-TS · En TS un incremento de canon y cuota mayor al 20% aplaza el traslado con 02-190

`calculo` · `directa` · confianza alta · TS

**Descripción:** En TS un incremento (canon+cuota) mayor al 20% no rechaza de inmediato: se marca y se evalúa al final (paso 4-ter) junto con el límite de indemnización. Si solo supera el 20%, no se ejecuta el traslado y se aplaza con 02-190 más los subcódigos 02 permitidos conservados, aunque el indicador sea 'S' u origen 999.
**Por qué se clasificó así:** TS con incremento > 20% se aplaza con 02-190 más permitidos => 1020

**Condición en la forma:**
```sql
TS y solo incremento > 20% => codigo 1020 (APLAZADO, CONFLICTO, RN-20) con resultado 02 + 190 + permitidos
```

**Origen en la forma:** REQ 4.3 (11, 14) / 4.5.4 · `req:requerimiento.md:L438`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_CALCULAR_INCREMENTO`, `PRC_CONSOLIDAR_APLAZAMIENTO`, `PRC_EJECUTAR_APLAZAMIENTO`

### RN-LMI · En TS un límite de indemnización mayor a cero aplaza el traslado con 02-191

`calculo` · `directa` · confianza baja · TS

**Descripción:** Límite de indemnización (LMI) > 0 en TS: no se ejecuta el traslado; se aplaza con resultado 02-191 más los permitidos conservados, aunque el indicador sea 'S' u origen 999. No dice de qué columna ni tabla sale el valor de LMI.
**Por qué se clasificó así:** TS con límite de indemnización > 0 => 1021; el requerimiento no indica de dónde sale el valor del LMI: definir en Gate 1

**Condición en la forma:**
```sql
TS y LMI > 0 (sin superar 20%) => codigo 1021 (APLAZADO, CONFLICTO, RN-LMI) con resultado 02 + 191 + permitidos
```

**Origen en la forma:** REQ 4.3 (14b) · `req:requerimiento.md:L443`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_CONSOLIDAR_APLAZAMIENTO`, `PRC_EJECUTAR_APLAZAMIENTO`
**Preguntas abiertas:** D-06: Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15).

### RN-20-LMI · En TS un incremento mayor al 20% con límite de indemnización aplaza con 02-190 y 02-191

`calculo` · `directa` · confianza alta · TS

**Descripción:** Aplazamiento combinado en TS: incremento > 20% y límite de indemnización > 0 a la vez; no se ejecuta el traslado y se graba 02-190 + 02-191 más los permitidos conservados.
**Por qué se clasificó así:** TS con 20% y LMI a la vez => 1025

**Condición en la forma:**
```sql
TS y incremento > 20% AND LMI > 0 => codigo 1025 (APLAZADO, CONFLICTO, RN-20-LMI) con resultado 02 + 190 + 191 + permitidos
```

**Origen en la forma:** REQ 4.3 (14c) · `req:requerimiento.md:L444`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_CONSOLIDAR_APLAZAMIENTO`, `PRC_EJECUTAR_APLAZAMIENTO`
**Preguntas abiertas:** D-06: Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15).

### RN-NEW-22 · En TS el rechazo prevalece sobre el aplazamiento y este sobre la ejecución del traslado

`estado` · `directa` · confianza alta · TS

**Descripción:** Prevalencia de validaciones en TS (orden de decisión fijo): 1) cualquier rechazo (1007, 1008, 1011, 1014, 1017, 1018, 1019...) termina sin ejecutar nada aunque el indicador sea 'S'; 2) si no hay rechazo pero se supera 20% y/o hay LMI, no se ejecuta y se aplaza con 1020/1021/1025 (conservan los permitidos pero no el resultado 01 ni se convierten en 1031); 3) solo si pasó todo, se decide entre 1031 e 1024.
**Por qué se clasificó así:** prevalencia de validaciones en TS: rechazo, luego aplazamientos, luego 1031/1024

**Condición en la forma:**
```sql
rechazo => termina; ELSIF 20% o LMI => 1020/1021/1025; ELSE indicador 'S' u origen 999 => 1031 ELSE 1024
```

**Origen en la forma:** REQ 4.5.3 · `req:requerimiento.md:L544`
**Se implementa en:** `PRC_CONSOLIDAR_APLAZAMIENTO`, `PRC_DETERMINAR_RESULTADO_TS`, `PRC_VALIDAR_TS`, `PRC_PROCESAR_NOVEDAD`
**Preguntas abiertas:** D-01: Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (999

### RN-TS-GRP · Un traslado TS del mismo grupo o desde póliza 999 conserva el resultado vigente del arrendatario

`estado` · `directa` · confianza alta · TS

**Descripción:** Conservación del resultado vigente: si el traslado pasa TODAS las validaciones (aprobación, radicación, traslados, póliza destino, tarifa, dirección, 20% y LMI) y MISMO_GRUPO_EMPRESARIAL='S' o la póliza origen es 999 (C_POLIZA_DEFAULT, aunque el indicador sea 'N'), el traslado se ejecuta y el nuevo resultado definitivo es una copia exacta de todos los códigos y subcódigos (con observaciones) del último resultado de cada arrendatario. El tipo 01/02 se determina con el arrendatario principal. Estado APROBADO si el vigente es 01, APLAZADO si es 02 (APROBADO solo se emite en este código). Sin subcódigo 189.
**Por qué se clasificó así:** TS exitoso con indicador 'S' u origen 999 conserva el resultado vigente => 1031

**Condición en la forma:**
```sql
TS pasa todo AND (MISMO_GRUPO_EMPRESARIAL='S' OR póliza origen = 999) => codigo 1031, categoria OK, regla RN-TS-GRP, estado APROBADO si resultado vigente 01 / APLAZADO si 02
```

**Mensaje al usuario:** Traslado exitoso, se conserva el resultado vigente
**Origen en la forma:** REQ 4.5.2 / 5.2 · `req:requerimiento.md:L523`
**Tablas:** `RSLTDO_ESTDIO`, `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_CARGAR_RESULTADO_ANTERIOR`, `PRC_DETERMINAR_RESULTADO_TS`, `PRC_INSERTAR_RESULTADO_NUEVO`, `PRC_EJECUTAR_TS`
**Preguntas abiertas:** D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, obs; D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene catego

### RN-TS-OK · Un traslado TS sin mismo grupo empresarial se ejecuta y queda con resultado definitivo 02-189

`estado` · `directa` · confianza alta · TS

**Descripción:** Traslado exitoso (indicador 'N' y póliza origen distinta de 999): el traslado SE EJECUTA (póliza, estudio, descuento, recibo si aplica, dirección) y se graba resultado DEFINITIVO 02-189 más los subcódigos 02 permitidos conservados; marca 'D' y cierra la solicitud. Estado APLAZADO pero categoría OK (HTTP 200): es un éxito. Efecto en BD: cambia SES_NMRO_PLZA a la destino y reasigna analista.
**Por qué se clasificó así:** TS exitoso con indicador 'N' y origen distinto de 999 => 1024 con 02-189

**Condición en la forma:**
```sql
TS pasa todas las validaciones AND MISMO_GRUPO_EMPRESARIAL='N' AND póliza origen <> 999 => codigo 1024, estado APLAZADO, categoria OK, regla RN-TS-OK; resultado 02 + 189 + permitidos
```

**Mensaje al usuario:** Traslado ejecutado correctamente; queda con resultado aplazado (02-189), viable pero pendiente de validar la informacion del solicitante.
**Origen en la forma:** REQ 3.3.2 / 4.3 / 4.5.4 · `req:requerimiento.md:L445`
**Tablas:** `SLCTDES_ESTDIOS`, `RSLTDO_ESTDIO`, `RSLTDOS_ARRNDTRIOS`
**Se implementa en:** `PRC_DETERMINAR_RESULTADO_TS`, `PRC_INSERTAR_RESULTADO_NUEVO`, `PRC_EJECUTAR_TS`
**Preguntas abiertas:** D-15: Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene catego

### RN-NEW-31 · Una dirección válida del inmueble se estandariza y se guarda con su historial

`persistencia` · `directa` · confianza media · TS

**Descripción:** Dirección del inmueble en TS: si se envió dirección válida (y DIVPOL_CODIGO), se estandariza y se persiste en DIRECCIONES (con TELEFONO opcional) dentro de la transacción única; el trigger de DIRECCIONES graba el historial.
**Por qué se clasificó así:** TS: persistir la dirección estandarizada y el teléfono en DIRECCIONES dentro de la transacción única

**Condición en la forma:**
```sql
TS ejecutado AND DIRECCION válida => INSERT/UPDATE DIRECCIONES (dirección estandarizada, DIVPOL_CODIGO, TELEFONO)
```

**Origen en la forma:** REQ 3.1 / 3.3.2 · `req:requerimiento.md:L145`
**Tablas:** `DIRECCIONES`
**Se implementa en:** `PRC_ACTUALIZAR_DIRECCION`
**Preguntas abiertas:** D-03: Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES),

### RN-NEW-37 · En TS se conservan los subcódigos 02 permitidos del último resultado al aplazar o trasladar

`persistencia` · `directa` · confianza alta · TS

**Descripción:** Persistencia de subcódigos 02 permitidos: si el último resultado del arrendatario es 02 y contiene subcódigos de la lista 18, 59, 121, 122, se conservan con su observación original en el resultado nuevo de 1020, 1021, 1025 y 1024, agregándose a 190/191/190+191/189 sin duplicar. No se arrastran subcódigos 01 a un resultado 02 ni subcódigos 02 fuera de la lista (p.ej. 190, 61, 64). Se leen del último resultado ANTES de eliminar el anterior. Solo TS; la AC no los arrastra.
**Por qué se clasificó así:** persistencia de subcódigos 02 permitidos en TS; se leen antes de eliminar el resultado anterior

**Condición en la forma:**
```sql
último resultado = 02 AND subcódigo IN (18,59,121,122) => se agrega al resultado nuevo (sin duplicar); subcódigos 01 y 02 no permitidos => no se arrastran
```

**Origen en la forma:** REQ 4.5.1 · `req:requerimiento.md:L507`
**Tablas:** `RSLTDO_ESTDIO`
**Se implementa en:** `PRC_CARGAR_RESULTADO_ANTERIOR`, `PRC_INSERTAR_RESULTADO_NUEVO`
**Preguntas abiertas:** D-04: Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, obs

### RN-NEW-66 · El traslado fuerza el tipo de novedad TS y devuelve el resultado

`integracion` · `directa` · confianza alta · TS

**Descripción:** API pública PRC_TRASLADO(P_ENTRADA IN T_ENTRADA, P_RESULTADO OUT T_RESULTADO): fachada TS; fuerza TIPO_NOVEDAD='TS'. Comparte el blindaje transaccional (ROLLBACK + 9999).
**Por qué se clasificó así:** API pública PRC_TRASLADO

**Condición en la forma:**
```sql
PRC_TRASLADO => P_ENTRADA.TIPO_NOVEDAD := 'TS'; retorna T_RESULTADO
```

**Origen en la forma:** REQ 2 · `req:requerimiento.md:L65`
**Se implementa en:** `PRC_TRASLADO`
**Preguntas abiertas:** D-10: Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro pun

## Descartadas (30)

### R-001 · Sin conexión con Tronador se cierra la forma y se revierte todo

`integracion` · `descartada` · confianza alta · AC, TS

**Descripción:** Debe existir conexión con Tronador. SALIDA hace SELECT 'X' FROM VALIDA_CONTRON; si falla ejecuta LOGOUT. Si KEY-COMMIT recibe la excepción NO_CONEXION (ORA-03114) muestra el mensaje y sale de la forma con rollback total.
**Por qué se clasificó así:** reemplazada por Q-050 (la conexión con Tronador se valida solo cuando hay cobro, código 2001)

**Condición en la forma:**
```sql
SALIDA: SELECT 'X' INTO Valor FROM VALIDA_CONTRON (WHEN OTHERS -> LOGOUT); KEY-COMMIT: WHEN NO_CONEXION (-3114) -> EXIT_FORM(NO_VALIDATE, FULL_ROLLBACK)
```

**Mensaje al usuario:** En el momento no hay conexión con Tronador. Por favor intente más tarde.
**Origen en la forma:** KEY-COMMIT / SALIDA · `fmt:L361-L829`
**Tablas:** `VALIDA_CONTRON`

### R-002 · El punto de atención es obligatorio para liquidar y registrar el resultado provisional

`precondicion` · `descartada` · confianza alta · AC, TS

**Descripción:** El punto de atención es obligatorio. KEY-COMMIT lo valida dos veces (antes de validar el estado de la póliza y antes de generar la liquidación) y también el WHEN-VALIDATE-ITEM de DATOS.REA_PUNTO_ATENCION. El punto de atención se usa luego como rea_punto_atencion al insertar el resultado provisional.
**Por qué se clasificó así:** reemplazada por Q-002 (punto de atención con default '01'; 1002 solo como salvaguarda)

**Condición en la forma:**
```sql
:REA_PUNTO_ATENCION IS NULL
```

**Mensaje al usuario:** debe digitar el punto de atención.
**Origen en la forma:** KEY-COMMIT | WHEN-VALIDATE-ITEM (DATOS.REA_PUNTO_ATENCION) · `fmt:L1358-L1361`

### R-004 · Aceleración y terminación de solicitud siguen el flujo completo de guardado, no el de auditoría

`precondicion` · `descartada` · confianza alta · AC, TS

**Descripción:** AC y TS entran en la rama completa de KEY-COMMIT (conexión Tronador, punto de atención, póliza vigente, liquidación). Solo CTI y CDT toman la rama alterna que inserta en AUDTRIAS_SLCTDES. Además, las novedades GP, MV, IC y GL quedan fuera del bloque interno (estado/resultado provisional); AC y TS cumplen esa condición.
**Por qué se clasificó así:** enrutamiento de ramas de KEY-COMMIT; la API ya enruta solo AC/TS (Q-009)

**Condición en la forma:**
```sql
:TMP_TPO_SLCTUD NOT IN ('CTI','CDT') AND NVL(:TMP_TPO_SLCTUD,'999') NOT IN ('GP','MV','IC','GL')
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`

### R-005 · El tipo de solicitud de aceleración y terminación lo asigna la actualización previa, no el guardado

`estado` · `descartada` · confianza media · AC, TS

**Descripción:** En KEY-COMMIT AC y TS no entran en las ramas RI (CAMBIO_INQUILINO), AV (CAMBIO_ESTADO), AD/RC ni RE que asignan SES_TPO_SLCTUD; ese tipo lo asigna PRE-UPDATE (ver R-038). La documentación F3 dice 'No actualiza SES_TPO_SLCTUD', pero el código de PRE-UPDATE sí lo actualiza para AC y TS; gana el código.
**Por qué se clasificó así:** describe ramas de otras novedades (RI, AV, AD, RC, RE) en las que AC/TS no entran; sin efecto de negocio

**Condición en la forma:**
```sql
:TMP_TPO_SLCTUD NOT IN ('RI','AV','AD','RC','RE') -> sin acciones en esas ramas
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`

### R-006 · Aceleración y terminación marcan la bandera que habilita generar el resultado provisional

`estado` · `descartada` · confianza alta · AC, TS

**Descripción:** Bandera GLOBAL.TERMINA_BIEN := 'S' para AC y TS: se fija al cambiar el tipo de novedad (WHEN-LIST-CHANGED), al entrar al bloque SES (WHEN-NEW-BLOCK-INSTANCE), al activar controles tras la consulta (POST-QUERY -> ACTIVAR_CONTROLES('S')) y al final de la rama de estado de KEY-COMMIT. Es la condición para generar el resultado provisional.
**Por qué se clasificó así:** bandera GLOBAL.TERMINA_BIEN de pantalla; en la API el flujo de éxito/error lo da el código de resultado

**Condición en la forma:**
```sql
:TMP_TPO_SLCTUD IN ('AC','TS') -> :GLOBAL.TERMINA_BIEN := 'S'
```

**Origen en la forma:** WHEN-LIST-CHANGED (SES.TMP_TPO_SLCTUD) | ACTIVAR_CONTROLES | WHEN-NEW-BLOCK-INSTANCE (SES) | KEY-COMMIT · `fmt:L1991-L2001`

### R-010 · Un canon menor a 1 se restaura al valor original de la solicitud

`validacion_campo` · `descartada` · confianza alta · AC, TS

**Descripción:** Canon de arrendamiento: si el valor es menor a 1 (incluye 0 y fracciones) se restaura el valor original de la consulta (TMP_VLR_CNON). Un canon entre 0 y 1 también cae aquí.
**Por qué se clasificó así:** reemplazada por Q-017 (en AC el canon <= 0 se rechaza con 1005; ya no se restaura el valor anterior)

**Condición en la forma:**
```sql
:SES.SES_CNON_ARRNDMNTO < 1 -> :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON,0)
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO) · `fmt:L2471-L2502`
**Tablas:** `SLCTDES_ESTDIOS`

### R-015 · Validada la cuota de administración se recalcula el estudio y el total, sin reasignar analista

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Tras validar la cuota de administración se recalcula el estudio (CALCULAR_ESTUDIOS('S')) y el total (SUMATOTAL). A diferencia del canon, no reasigna analista.
**Por qué se clasificó así:** duplicada de R-012 (el recálculo del estudio y total se ejecuta una sola vez en la API)

**Condición en la forma:**
```sql
CALCULAR_ESTUDIOS('S'); SUMATOTAL
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_CTA_ADMNSTRCION) · `fmt:L2538-L2546`

### R-019 · La tasa de IVA se toma de la cadena de impuestos y su ausencia detiene el cálculo

`calculo` · `descartada` · confianza media · AC, TS

**Descripción:** La tasa de IVA se toma de la cadena :PARAMETER.P_IMPUESTOS (posición de 'IVA' + 48, 7 caracteres), cargada en PRE-FORM con IMPUESTOS.GenControl. Si no hay IVA, mensaje informativo con TRUE (detiene el flujo).
**Por qué se clasificó así:** duplicada de Q-020 (el IVA del estudio se lee de IMPSTOS, no de la cadena P_IMPUESTOS; sin IVA => 9999 RN-39)

**Condición en la forma:**
```sql
Posc := NVL(INSTR(:PARAMETER.P_IMPUESTOS,'IVA',1),0); IVA := TO_NUMBER(RTRIM(SUBSTR(:PARAMETER.P_IMPUESTOS, Posc + 48, 7))); IF IVA IS NULL
```

**Mensaje al usuario:** No existe impuesto IVA para el concepto de Estudio de Solicitudes <<PSE>>
**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`

### R-021 · Si el estudio sube, la diferencia de 1 a 10 se ignora y el resto resta descuento según concepto

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Rama 1 del cálculo de la diferencia: EstudioOld = SES_VLR_ESTDIO (estudio acumulado). Cuando (Estudio - EstudioOld) supera al TMP_VLR_ESTDIOS vigente y SES_VLR_ESTDIO < Estudio: si la diferencia está entre 1 y 10 se ignora (TMP_VLR_ESTDIOS := 0). En otro caso depende de TIPO: VPM y DES restan el descuento; 'MVP' (en el código está escrito 'MVP', no 'MPV') no resta. Con TIPO = 'MPV' ninguna sub-rama aplica y TMP_VLR_ESTDIOS queda sin cambio. TIPO es 'DES' por defecto.
**Por qué se clasificó así:** duplicada de Q-024 (el requerimiento define el estudio de la novedad como diferencia contra lo acumulado y el descuento se maneja aparte)

**Condición en la forma:**
```sql
(Estudio - EstudioOld) > NVL(:SES.TMP_VLR_ESTDIOS,0) AND NVL(:SES.SES_VLR_ESTDIO,0) < Estudio -> IF (Estudio-EstudioOld) BETWEEN 1 AND 10 THEN TMP_VLR_ESTDIOS := 0 ELSIF TIPO='VPM' THEN TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO ELSIF TIPO='MVP' THEN TMP_VLR_ESTDIOS := Estudio - EstudioOld ELSIF TIPO='DES' THEN TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO
```

**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`

### R-022 · Sin nuevo estudio por tarifa, el valor del estudio es la diferencia o cero si es menor

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Rama 2 del cálculo (cuando no aplica la rama 1): si TMP_VLR_ESTDIOS < (Estudio-EstudioOld) o liquida='S' (siempre cierto desde canon/cuota): (a) si SES_VLR_ESTDIO < Estudio: diferencia 1..10 -> 0, si no TMP_VLR_ESTDIOS := Estudio - EstudioOld (sin restar descuento); (b) si SES_VLR_ESTDIO >= Estudio y liquida='S' -> 0; (c) si TMP_VLR_ESTDIOS < 0 -> 0. Siempre termina con GLOBAL.VALOR_ESTUDIO := TMP_VLR_ESTDIOS. Cuando el canon sube pero el estudio no cambia de tarifa, no se cobra nuevo estudio.
**Por qué se clasificó así:** duplicada de Q-024 (misma diferencia estudio total - acumulado, con 1..10 => 0 y nunca negativo)

**Condición en la forma:**
```sql
ELSIF (NVL(:SES.TMP_VLR_ESTDIOS,0) < (Estudio-EstudioOld) OR Liquida='S') -> IF NVL(SES_VLR_ESTDIO,0) < NVL(Estudio,0) AND :TMP_TPO_SLCTUD NOT IN ('GP','IC','MV','GL') THEN (IF (Estudio-EstudioOld) BETWEEN 1 AND 10 THEN TMP_VLR_ESTDIOS := 0 ELSE TMP_VLR_ESTDIOS := Estudio-EstudioOld) ELSIF NVL(SES_VLR_ESTDIO,0) >= Estudio AND Liquida='S' THEN TMP_VLR_ESTDIOS := 0 ELSIF TMP_VLR_ESTDIOS < 0 THEN TMP_VLR_ESTDIOS := 0; :GLOBAL.VALOR_ESTUDIO := :SES.TMP_VLR_ESTDIOS
```

**Origen en la forma:** CALCULAR_ESTUDIOS · `fmt:L9393-L9528`

### R-025 · Con concepto de descuento, la liquidación es el estudio de la novedad menos el descuento

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** SUMATOTAL, concepto DES (descuento, valor por defecto de TIPO): liquidación = estudio de la novedad menos descuento.
**Por qué se clasificó así:** reemplazada por Q-025 (liquidación negativa se rechaza con 1009)

**Condición en la forma:**
```sql
:TIPO = 'DES' -> :VALOR_LIQUIDACION := :TMP_VLR_ESTDIOS - NVL(:TMP_VLOR_DESCTO,0)
```

**Origen en la forma:** SUMATOTAL · `fmt:L9797-L9834`

### R-028 · Un descuento mayor a 1 que no supera el estudio de la novedad se autoriza automáticamente

`validacion_campo` · `descartada` · confianza alta · AC, TS

**Descripción:** Descuento (TIPO='DES'): si el descuento es > 1 y no supera el estudio de la novedad (o la novedad es GL), se considera autorizado automáticamente (la llamada a AUTORIZACION está comentada y autor := true). Se registra el usuario del descuento SES_USRIO_DESC := NVL(GLOBAL.LOGON_USER, SES_USRIO), AUTORIZADO := 'TRUE' y VALOR_LIQUIDACION := -1 * descuento + TMP_VLR_ESTDIOS. La rama de 'No se encuentra autorizado' es inalcanzable. Un descuento mayor que el estudio de la novedad con TIPO DES y no GL no dispara error en este trigger (el mensaje del descuento mayor al estudio solo existe para GL).
**Por qué se clasificó así:** reemplazada por Q-026 (con el interruptor en 'S' concepto DES y descuento = estudio de la novedad)

**Condición en la forma:**
```sql
((:TIPO = 'DES' AND :SES.TMP_VLOR_DESCTO <= NVL(:SES.TMP_VLR_ESTDIOS,0)) OR (:TIPO = 'DES' AND :TMP_TPO_SLCTUD = 'GL')) AND :SES.TMP_VLOR_DESCTO > 1 -> autor := true; :SES_USRIO_DESC := NVL(:global.logon_user,:SES_USRIO); :AUTORIZADO := 'TRUE'; :VALOR_LIQUIDACION := (DECODE(:TIPO,'DES',-1,1) * NVL(:SES.TMP_VLOR_DESCTO,0)) + NVL(:SES.TMP_VLR_ESTDIOS,0)
```

**Mensaje al usuario:** No se encuentra autorizado para realizar un descuento.
**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.TMP_VLOR_DESCTO) · `fmt:L2695-L2766`
**Tablas:** `SLCTDES_ESTDIOS`

### R-029 · En novedades distintas de GL, un descuento nulo o no positivo se corrige a cero

`validacion_campo` · `descartada` · confianza alta · AC, TS

**Descripción:** Descuento no-GL: si el descuento es nulo o <= 0 se establece a 0 (autocorrección). Un descuento entre 0 y 1 (cuando el primer IF no aplica por ser <= 1) queda tal cual. Al final siempre se ejecuta SUMATOTAL.
**Por qué se clasificó así:** duplicada de Q-007 (descuento nulo o <= 0 se normaliza a 0)

**Condición en la forma:**
```sql
:TMP_TPO_SLCTUD <> 'GL' AND NVL(:SES.TMP_VLOR_DESCTO,0) <= 0 -> :SES.TMP_VLOR_DESCTO := 0; luego SUMATOTAL
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.TMP_VLOR_DESCTO) · `fmt:L2695-L2766`

### R-030 · Cambiar el concepto de la novedad solo recalcula el total sin validar el descuento

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Cambiar el concepto TIPO (WHEN-VALIDATE-ITEM de SES.TIPO) solo recalcula el total con SUMATOTAL; las validaciones previas de descuento 1..100 están comentadas (proyecto de facturación electrónica, SPPC 22/11/2020).
**Por qué se clasificó así:** evento de pantalla al cambiar el concepto; en la API el concepto lo fija Q-026 o lo envía el consumidor

**Condición en la forma:**
```sql
SUMATOTAL
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.TIPO) · `fmt:L2651-L2660`

### R-033 · Al guardar un traslado se valida el estado de la póliza destino y no el de la original

`estado` · `descartada` · confianza media · TS

**Descripción:** Efecto del traslado sobre :ESTADO: al validar la póliza destino, :ESTADO se sobrescribe con el estado de la nueva póliza. KEY-COMMIT evalúa R-003 con ese :ESTADO, es decir con el de la póliza destino y no el de la original.
**Por qué se clasificó así:** efecto colateral de la variable :ESTADO de pantalla; conflicto: la forma evalúa R-003 con la póliza destino, el requerimiento evalúa 1003 sobre la póliza origen (Q-013) y 1008 sobre la destino

**Condición en la forma:**
```sql
:ESTADO := POL_ESTADO_PLZA de la póliza destino; KEY-COMMIT: :ESTADO IN ('V','R','T')
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (SES.SES_NMRO_PLZA) | KEY-COMMIT · `fmt:L2102-L2125`
**Tablas:** `PLZAS`

### R-034 · La lista de pólizas solo se abre para novedades de traslado de póliza

`ui` · `descartada` · confianza alta · TS

**Descripción:** El botón L_POLIZA solo abre la LOV CGFK$SES_SES_NMRO_PLZA (pólizas de la sucursal) si la novedad es TS; si no, informa que el campo no se puede actualizar. SES_NMRO_PLZA solo es editable en TS.
**Por qué se clasificó así:** botón y LOV de pantalla

**Condición en la forma:**
```sql
:TMP_TPO_SLCTUD = 'TS' -> Show_LOV('CGFK$SES_SES_NMRO_PLZA') ELSE mensaje
```

**Mensaje al usuario:** El campo no se puede actualizar
**Origen en la forma:** WHEN-BUTTON-PRESSED (SES.L_POLIZA) · `fmt:L2137-L2147`
**Tablas:** `PLZAS`

### R-035 · Según la novedad AC o TS se habilitan canon, cuota de administración, descuento y póliza

`seguridad` · `descartada` · confianza alta · AC, TS

**Descripción:** Campos editables por novedad (ACTIVAR_CONTROLES): AC habilita canon, cuota de administración y descuento; TS habilita además el número de póliza. TMP_VLR_ESTDIOS queda deshabilitado en ambas, el resto de campos de SES (tipo/destino inmueble, clase póliza) queda solo lectura, y el bloque ARR no permite insertar ni cambiar identificación.
**Por qué se clasificó así:** habilitar o deshabilitar campos de pantalla; en la API los campos aplicables están en la tabla de parámetros

**Condición en la forma:**
```sql
AC: ses_cnon_arrndmnto, ses_cta_admnstrcion, tmp_vlor_descto updateable; TS: además ses_nmro_plza updateable; TMP_VLR_ESTDIOS ENABLED false; ARR: insert_allowed false y ARR_TPO_IDNTFCCION/ARR_NMRO_IDNTFCCION no updateables (TMP_TPO_SLCTUD NOT IN ('AD','RC','RI'))
```

**Origen en la forma:** ACTIVAR_CONTROLES · `fmt:L9577-L9739`

### R-037 · Si la póliza global es cero se toma la póliza actual de la solicitud

`estado` · `descartada` · confianza media · AC, TS

**Descripción:** Si GLOBAL.SES_NMRO_PLZA es 0, se asigna con la póliza actual de la solicitud (para TS, la póliza destino ya digitada).
**Por qué se clasificó así:** variable GLOBAL de pantalla

**Condición en la forma:**
```sql
:GLOBAL.SES_NMRO_PLZA = 0 -> :GLOBAL.SES_NMRO_PLZA := :SES.SES_NMRO_PLZA
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`

### R-047 · Resultado provisional tras guardar si la novedad no es GP, MV, IC o GL y no hay resultado previo

`integracion` · `descartada` · confianza media · AC, TS

**Descripción:** Resultado provisional: si la novedad no es GP/MV/IC/GL, GLOBAL.SIN_RESULTADO = 'N' y GLOBAL.TERMINA_BIEN = 'S', se hace COMMIT y se ejecuta DAR_RESULTADO_PROVISIONAL(:FECHA). La documentación F3 dice que siempre se genera; el código lo condiciona a GLOBAL.SIN_RESULTADO = 'N'. Esa variable no se asigna en el paquete ni en las unidades extraídas (se asume que viene de la forma que llama).
**Por qué se clasificó así:** reemplazada por Q-048 (resultado definitivo y transacción única en lugar del resultado provisional con COMMIT intermedio)

**Condición en la forma:**
```sql
NVL(:TMP_TPO_SLCTUD,'999') NOT IN ('GP','MV','IC','GL') AND :GLOBAL.SIN_RESULTADO = 'N' AND :GLOBAL.TERMINA_BIEN = 'S' -> COMMIT; DAR_RESULTADO_PROVISIONAL(:FECHA)
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`
**Tablas:** `RSLTDOS_ARRNDTRIOS`

### R-052 · Las solicitudes de inducción no generan recibo ni liquidación

`precondicion` · `descartada` · confianza alta · AC, TS

**Descripción:** No se genera recibo/liquidación cuando el tipo de solicitud actual es IN (Inducción).
**Por qué se clasificó así:** reemplazada por Q-051 (condiciones para generar recibo, incluida la exclusión de tipo IN)

**Condición en la forma:**
```sql
:SES.SES_TPO_SLCTUD != 'IN' (condición para llamar ABR_INSERTA_RCBO)
```

**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`

### R-069 · El descuento sobre el valor del estudio no se valida en ampliación ni traslado

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Validaciones de descuento sobre el valor del estudio y del valor de la liquidación en TMP_VLR_ESTDIOS (RN-010) y VALIDAR_ESTADO no aplican a AC/TS porque TMP_VLR_ESTDIOS está deshabilitado (ACTIVAR_CONTROLES): solo es editable para MV, IC y GP; en AC/TS lo calcula el sistema.
**Por qué se clasificó así:** campo deshabilitado de pantalla; el estudio de la novedad lo calcula el paquete

**Condición en la forma:**
```sql
TMP_VLR_ESTDIOS ENABLED = false para AC y TS
```

**Origen en la forma:** ACTIVAR_CONTROLES | WHEN-VALIDATE-ITEM (SES.TMP_VLR_ESTDIOS) · `fmt:L9577-L9739`

### R-070 · Las validaciones antiguas de descuento y correo del arrendatario en el guardado ya no aplican

`ui` · `descartada` · confianza alta · AC, TS · no vigente

**Descripción:** Bloque comentado: en KEY-COMMIT existe una rama antigua (comentada con /* */) que validaba Estudio - Descuento (descuento que generaba liquidación entre 1 y 100 con CLEAR_FORM, liquidación en 0 con descuento, etc.) y que ya no aplica; se reemplazó por el proyecto de facturación electrónica (SPPC 28/11/2020). Y el bloque comentado de actualización de correo electrónico del arrendatario en KEY-COMMIT (movido a POST-INSERT del bloque ARR, SPPC 08/02/2021) tampoco se ejecuta.
**Por qué se clasificó así:** no vigente: código comentado y reemplazado por el proyecto de facturación electrónica

**Condición en la forma:**
```sql
ELSIF ((Estudio - Descuento) = 0) AND (Descuento <> 0) ... ELSIF ((Estudio - Descuento) <> 0) OR (Descuento <> 0) ... (comentado)
```

**Mensaje al usuario:** ERROR El descuento intenta generar un liquidación por <valor>
**Origen en la forma:** KEY-COMMIT · `fmt:L361-L829`

### Q-013 · La póliza de origen debe existir y estar vigente para aceptar la novedad

`estado` · `descartada` · confianza alta · AC, TS

**Descripción:** La póliza actual (origen) debe estar vigente (V/R/T) y existir; código de resultado para la precondición común de póliza.
**Por qué se clasificó así:** duplicada de R-003 (el código de resultado 1003 se aplica al implementar R-003)

**Condición en la forma:**
```sql
póliza origen no vigente o no encontrada => codigo 1003
```

**Origen en la forma:** REQ 5.1 · `req:requerimiento.md:L596`
**Tablas:** `PLZAS`

### Q-019 · Se rechaza la novedad si no hay tarifa de estudio para la base calculada

`validacion_campo` · `descartada` · confianza alta · AC, TS

**Descripción:** Debe existir tarifa de estudio en VLRES_ESTDIO_INVSA para la base calculada (por sucursal, compañía y rango). Con las tarifas de DEV no hay tarifa entre 27 y 200.000, por lo que una base en ese rango se rechaza.
**Por qué se clasificó así:** duplicada de R-018 (R-018 adaptada ya rechaza con 1011 cuando no hay tarifa)

**Condición en la forma:**
```sql
no existe rango en VLRES_ESTDIO_INVSA que contenga la base => codigo 1011
```

**Origen en la forma:** REQ 4.2 (10) / 10.2 · `req:requerimiento.md:L418`
**Tablas:** `VLRES_ESTDIO_INVSA`

### Q-021 · El estudio total suma porcentaje con IVA o toma el valor fijo según el indicador

`calculo` · `descartada` · confianza media · AC, TS

**Descripción:** Fórmula del estudio total: indicador 'S' = porcentaje sobre la base más IVA; indicador 'N' = valor fijo de la tarifa. La tasa de IVA se maneja como fracción (0,19) en una variable NUMBER(5,2), igual que la forma. La columna VEI_PRCNTJE_IVA no se usa.
**Por qué se clasificó así:** duplicada de R-020 (misma fórmula; tasa de IVA como fracción 0,19 en NUMBER(5,2))

**Condición en la forma:**
```sql
indicador 'S': estudio = ROUND(base*tarifa/100) + ROUND(base*tarifa/100*IVA); indicador 'N': estudio = valor fijo de la tarifa
```

**Origen en la forma:** REQ 10.2 · `req:requerimiento.md:L1046`
**Tablas:** `VLRES_ESTDIO_INVSA`

### Q-023 · Las solicitudes de tipo IN, IP, PR y AJ no generan costo de estudio

`calculo` · `descartada` · confianza alta · AC, TS

**Descripción:** Las solicitudes de tipo IN, IP, PR y AJ no generan estudio: el estudio de la novedad es 0.
**Por qué se clasificó así:** duplicada de R-016

**Condición en la forma:**
```sql
SES_TPO_SLCTUD IN ('IN','IP','PR','AJ') => estudio de la novedad = 0
```

**Origen en la forma:** REQ 10.1 · `req:requerimiento.md:L1031`
**Tablas:** `SLCTDES_ESTDIOS`

### Q-035 · La póliza destino debe indicarse y existir

`validacion_campo` · `descartada` · confianza alta · TS

**Descripción:** La póliza destino debe indicarse y existir en PLZAS.
**Por qué se clasificó así:** duplicada de R-031 (el código 1007 se aplica al implementar R-031)

**Condición en la forma:**
```sql
POLIZA_DESTINO nula o inexistente => codigo 1007
```

**Origen en la forma:** REQ 4.3 (9) · `req:requerimiento.md:L599`
**Tablas:** `PLZAS`

### Q-036 · La póliza destino debe estar vigente, en estado V o T

`estado` · `descartada` · confianza alta · TS

**Descripción:** La póliza destino debe estar vigente (estado V o T; R no es aceptada).
**Por qué se clasificó así:** duplicada de R-032 (el código 1008 se aplica al implementar R-032)

**Condición en la forma:**
```sql
estado póliza destino NOT IN ('V','T') => codigo 1008, categoria CONFLICTO
```

**Origen en la forma:** REQ 4.3 (10) · `req:requerimiento.md:L600`
**Tablas:** `PLZAS`

### Q-053 · Con facturación mensual en la póliza se registra la factura y su relación con el recibo

`persistencia` · `descartada` · confianza alta · AC, TS

**Descripción:** Facturación mensual: si la póliza efectiva (destino en TS, actual en AC) tiene POL_FCTRA_MNSUAL='S' se inserta en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS (secuencia SEQ_REL_FCTRAS_RCBOS): con el recibo y su valor si hubo cobro, o con valores en 0 si no lo hubo (registro para el cierre mensual). Un fallo termina en error interno.
**Por qué se clasificó así:** duplicada de R-063 (y R-065 para el caso con liquidación en cero)

**Condición en la forma:**
```sql
POL_FCTRA_MNSUAL = 'S' en póliza efectiva => INSERT FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS (con recibo o con valores 0); fallo => codigo 9999
```

**Origen en la forma:** REQ 10.6 / 13.3 · `req:requerimiento.md:L1138`
**Tablas:** `FCTRCION_SLCTDES`, `RELACION_FACTURAS_RCBOS`, `PLZAS`

### Q-071 · La novedad exitosa acumula estudio y descuento en el estudio de la solicitud

`persistencia` · `descartada` · confianza media · AC, TS

**Descripción:** Efecto en BD de la novedad exitosa sobre SLCTDES_ESTDIOS (misma secuencia del PRE-UPDATE de la forma): SES_TPO_SLCTUD = tipo de la novedad salvo PR, IN, IP, AJ; SES_VLR_ESTDIO + estudio de la novedad; SES_VLOR_DESCTO + descuento solo si el concepto es DES; SES_UAR 'N' si nulo; SES_USRIO y SES_FCHA_ACTLZCION con usuario y fecha de la novedad. Con el interruptor 'S' estudio y descuento suben lo mismo, el saldo no cambia y no hay deuda. Ejemplo: estudio acumulado 151.725, canon 2.600.000, cuota 0 => base 2.600.000, estudio total 154.700, novedad 2.975, descuento 2.975, liquidación 0, sin recibo, SES_DEUDA 'N'.
**Por qué se clasificó así:** duplicada de R-046 (y de R-038, R-041, R-042, R-043, R-045 que detallan las columnas persistidas)

**Condición en la forma:**
```sql
SES_VLR_ESTDIO := SES_VLR_ESTDIO + estudio_novedad; TIPO_CONCEPTO='DES' => SES_VLOR_DESCTO := SES_VLOR_DESCTO + descuento; SES_TPO_SLCTUD NOT IN ('PR','IN','IP','AJ') => := tipo novedad
```

**Origen en la forma:** REQ 10.5 / 10.7 · `req:requerimiento.md:L1096`
**Tablas:** `SLCTDES_ESTDIOS`
