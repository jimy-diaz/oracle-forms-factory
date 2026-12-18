# Detalle de las reglas de negocio: IRGSTROSNSTROS

**Paquete objetivo:** `PKG_LQDCN_SNSTROS`  
**Reglas:** 67 aplican y 7 descartadas  
**Resumen:** [REGLAS_CONSOLIDADAS.md](REGLAS_CONSOLIDADAS.md)

> Una ficha por regla, con la condición tal como está en la forma y lo que la conecta con el diseño, las preguntas abiertas y las decisiones del aprobador. Las reglas se listan primero por funcionalidad (o novedad) y las descartadas al final.

## F13 (36)

### RN-NEW-01 · Antes de editar el valor avisado se guardan el avisado y los acumulados previos del concepto

`estado` · `adaptada` · confianza alta · F13

**Descripción:** Guarda el valor avisado previo y los acumulados previos del concepto antes de editar DRV_VLOR_AVSDO; esos valores se usan luego para restaurar (ANT_VLOR_AVSDO) y para recalcular acumulados (SVE_*).
**En la API:** El valor avisado previo, el constituido previo del concepto y los acumulados previos (SVE_*) no se guardan en variables de pantalla: la API los lee de la base de datos antes de actualizar y los usa para restaurar y recalcular acumulados.
**Por qué se clasificó así:** Estado de pantalla (:AMS.SVE_*, ANT_VLOR_AVSDO) que pasa a ser un valor calculado por el paquete.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO; :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; :ANT_VLOR_AVSDO := :DRV_VLOR_AVSDO
```

**Origen en la forma:** PRE-TEXT-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7371-L7375`
**Se implementa en:** `PRC_CARGAR_VALORES_PREVIOS`

### RN-093 · El tipo del concepto avisado se consulta por ramo y, si no existe, solo se informa el error

`validacion_campo` · `directa` · confianza alta · F13

**Descripción:** Al validar el valor avisado se consulta el tipo del concepto (S/R/D) en VLRES_PRDCTO para el ramo del aviso; si no existe solo se muestra el error con FALSE y el trigger continúa.
**Por qué se clasificó así:** Consulta del tipo de concepto (S/R/D) en VLRES_PRDCTO; base de las reglas por tipo. Si no existe, la forma solo mostraba error con FALSE y seguía; en la API se deja el tipo en nulo y no se aplican las reglas por tipo (confirmar en Gate 1).

**Condición en la forma:**
```sql
SELECT VPR_TPO_VLOR INTO :VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** Error consultando el tipo del concepto.
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Tablas:** `VLRES_PRDCTO`
**Se implementa en:** `PRC_CARGAR_TIPO_CONCEPTO`

### RN-NEW-15 · El valor asegurado vigente de un concepto digitado se toma de los riesgos vigentes o vale 0

`calculo` · `directa` · confianza alta · F13

**Descripción:** El valor asegurado vigente (DRV_ASGRDO) de un concepto digitado se toma de RSGOS_VGNTES_AVLOR por amparo, ítem, póliza, clase, ramo y concepto; si no hay fila vale 0. La unidad se invoca desde triggers de VSN fuera de F13.
**Por qué se clasificó así:** Valor asegurado vigente (DRV_ASGRDO) desde RSGOS_VGNTES_AVLOR; 0 si no hay fila. Se necesita para R-G1-005.

**Condición en la forma:**
```sql
SELECT RVL_VLOR INTO :VSN.DRV_ASGRDO FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND RVL_NMRO_ITEM = :SNA.SNA_NMRO_ITEM AND RVL_NMRO_PLZA = :DVA_NMRO_PLZA AND RVL_CLSE_PLZA = :SNA.SNA_CLSE_PLZA AND RVL_RAM_CDGO = :SNA.SNA_RAM_CDGO AND RVL_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FOUND THEN :VSN.DRV_ASGRDO := 0
```

**Origen en la forma:** BUSCAR_ASEGURADO · `fmt:L13770-L13788`
**Tablas:** `RSGOS_VGNTES_AVLOR`
**Se implementa en:** `PRC_CARGAR_ASEGURADO_VIGENTE`

### RN-NEW-02 · El cambio de seguro y de acumulados solo corre sin carga automática y con avisado distinto

`precondicion` · `adaptada` · confianza alta · F13

**Descripción:** La lógica de cambio de seguro y de acumulados solo se ejecuta si no es carga automática (GENERA = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo (SVE_VSN_VLOR_AVSDO). Con GENERA = 'S' se omiten estas validaciones.
**En la API:** La lógica de cambio de seguro y de acumulados se ejecuta solo si no es carga automática (parámetro p_genera = 'N') y el valor avisado total (mensual x períodos) difiere del avisado previo del amparo. Con p_genera = 'S' se omite.
**Por qué se clasificó así:** GLOBAL.GENERA pasa a parámetro de entrada.

**Condición en la forma:**
```sql
:GLOBAL.GENERA = 'N' AND :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS <> :AMS.SVE_VSN_VLOR_AVSDO
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_EVALUAR_PRECONDICIONES_CAMBIO`
**Decisiones del aprobador:** DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)

### RN-099 · Una recuperación no puede ingresarse con valor avisado en cero

`validacion_campo` · `directa` · confianza alta · F13

**Descripción:** Una recuperación (R) no puede ingresarse con valor avisado en cero. La misma validación existe en VERIFICAR_SIN_ANTERIOR (fuera del alcance de esta llamada).
**Por qué se clasificó así:** Una recuperación (R) no puede tener avisado en cero.

**Condición en la forma:**
```sql
:VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0
```

**Mensaje al usuario:** No puede ingresar la recuperación en cero
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_VALIDAR_RECUPERACION_CERO`

### RN-094 · Un concepto de siniestro en registro consultado no se modifica: se restaura el valor anterior

`validacion_campo` · `adaptada` · confianza alta · F13

**Descripción:** Un concepto de siniestro (S) en un registro consultado no se puede modificar: se restaura el valor anterior y se aborta (raise TRUE). El cambio debe hacerse por aumento de valor asegurado.
**En la API:** Si el concepto es de siniestro (tipo S), el registro ya existe (SYSTEM.RECORD_STATUS='QUERY' pasa a ser 'el concepto ya está persistido') y el valor avisado nuevo difiere del anterior (no nulo), se rechaza la operación y se conserva el valor anterior. Mensaje: 'El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado'.
**Por qué se clasificó así:** Nace del estado de pantalla (RECORD_STATUS) y de ANT_VLOR_AVSDO; en la API el valor anterior se lee de la base de datos.

**Condición en la forma:**
```sql
:VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO AND :ANT_VLOR_AVSDO IS NOT NULL -> :DRV_VLOR_AVSDO := :ANT_VLOR_AVSDO
```

**Mensaje al usuario:** El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_RECHAZAR_EDICION_CONCEPTO`
**Decisiones del aprobador:** DA-19: decisiones del Gate 2 (revisión del diseño 1)

### RN-205 · El valor avisado no puede ser cero para solicitar el aumento del seguro

`precondicion` · `directa` · confianza alta · F13

**Descripción:** El valor avisado no puede ser cero para solicitar el aumento al seguro (raise TRUE).
**Por qué se clasificó así:** El valor avisado no puede ser cero para solicitar el aumento.

**Condición en la forma:**
```sql
IF :VSN.DRV_VLOR_AVSDO = 0
```

**Mensaje al usuario:** El Valor Avisado no puede ser cero.
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_VALIDAR_AVISADO_NO_CERO`

### RN-098 · Un avisado de siniestro sobre el constituido sin recuperación mensual base se rechaza

`validacion_campo` · `directa` · confianza alta · F13

**Descripción:** En la rama de avisado >= asegurado, si el avisado supera el constituido y el concepto es de siniestro (S) sin concepto de recuperación mensual base (VPR_VLOR_BSE), se rechaza (raise TRUE). Incluye la descripción del concepto (:DSP_DSCRPCION).
**Por qué se clasificó así:** Rechazo si avisado > constituido, concepto S sin concepto base de recuperación (VPR_VLOR_BSE). Nota H-13: la columna se escribe VPR_VLOR_BSE y VPR_VLOR_BASE; verificar contra el esquema. El documento (3.3.2) agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condición que el código de la regla no muestra: decisión pendiente.

**Condición en la forma:**
```sql
:DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
```

**Mensaje al usuario:** No Existe el Concepto de Recuperacion Mensual para <:DSP_DSCRPCION>
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_EVALUAR_AVISADO_VS_ASEGURADO`
**Preguntas abiertas:** D-27: RN-098: el documento agrega que solo aplica con SNA_DSCRPCION_ESTDO nulo, condicion que el

### RN-097 · Con avisado mayor o igual al asegurado solo se informa, sin abortar

`validacion_campo` · `adaptada` · confianza alta · F13

**Descripción:** Si el valor avisado es mayor o igual al asegurado solo se informa (tipo I, sin abortar).
**En la API:** Si el valor avisado es mayor o igual al asegurado se agrega la advertencia informativa 'El valor que esta ingresando es mayor al valor asegurado.' y la operación continúa.
**Por qué se clasificó así:** Mensaje tipo I, no bloquea.

**Condición en la forma:**
```sql
ELSE de IF :DRV_VLOR_AVSDO < :DRV_ASGRDO
```

**Mensaje al usuario:** El valor que esta ingresando es mayor al valor asegurado.
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_EVALUAR_AVISADO_VS_ASEGURADO`
**Decisiones del aprobador:** DA-43: `TC-RN-208-B-1` se acepta con 1101 y queda ejecutado

### RN-NEW-03 · El avisado total y los acumulados del amparo, siniestro y deuda se recalculan con el valor nuevo

`calculo` · `directa` · confianza alta · F13

**Descripción:** Recalcula el valor avisado total del concepto y los acumulados de avisado del amparo, el siniestro y la deuda restando el valor previo (SVE) y sumando el nuevo.
**Por qué se clasificó así:** Recalcula el avisado total y los acumulados de amparo, siniestro y deuda (resta el previo y suma el nuevo).

**Condición en la forma:**
```sql
:VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS; AMS_VLOR_AVSDO, SNA_VLOR_AVSDO, DVA.SUM_SNA_VLOR_AVSDO := NVL(acum,0) - NVL(:AMS.SVE_VSN_VLOR_AVSDO,0) + NVL(:VSN.VSN_VLOR_AVSDO,0)
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_CALCULAR_TOTALES_AVISADO`, `PRC_ACTUALIZAR_ACUMULADOS`
**Preguntas abiertas:** D-29: Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paque

### RN-NEW-04 · Con aviso de aumento entre meses también se recalculan los acumulados de constituido

`calculo` · `directa` · confianza media · F13

**Descripción:** Si el aviso es con aumento entre meses (SNA_DSCRPCION_ESTDO = 'A') también se recalculan los acumulados de constituido (AMS, SNA, DVA). El documento solo muestra el comentario del cálculo; el detalle exacto no está transcrito.
**Por qué se clasificó así:** Con aviso con aumento ('A') recalcula también acumulados de constituido. Confianza media: el detalle exacto del cálculo no está transcrito; confirmar con la persona.

**Condición en la forma:**
```sql
IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN recalcula AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_CALCULAR_TOTALES_AVISADO`, `PRC_ACTUALIZAR_ACUMULADOS`
**Preguntas abiertas:** D-28: RN-NEW-04: el detalle del calculo de los acumulados de constituido con aviso A no esta tra; D-29: Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paque

### RN-NEW-05 · Al cambiar el avisado, la fecha desde se toma del inicio vigente del riesgo y no antes de la mora

`calculo` · `adaptada` · confianza alta · F13

**Descripción:** Si el registro está CHANGED y cambió el valor avisado, la fecha desde del primer mes se toma de la fecha de inicio vigente del riesgo (RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL); si no existe vigente se informa error con FALSE. Si queda anterior a la mora, se usa la mora. La fecha hasta es DSDE1 + VSN_PRDOS meses - 1 día.
**En la API:** Si el registro cambió y el valor avisado difiere del previo, la fecha desde del primer mes es RVI_FCHA_DSDE_ACTUAL del riesgo vigente (si queda anterior a la mora, se usa la mora) y la fecha hasta es desde + períodos meses - 1 día. Si no hay riesgo vigente se agrega la advertencia 'NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO' y la operación continúa.
**Por qué se clasificó así:** RECORD_STATUS='CHANGED' pasa a 'el valor avisado cambió'; el error con FALSE pasa a advertencia.

**Condición en la forma:**
```sql
:SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO -> SELECT RVI_FCHA_DSDE_ACTUAL INTO :DRV_FCHA_DSDE1 FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SNA_NMRO_ITEM AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA AND RVI_RAM_CDGO = :SNA_RAM_CDGO; IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA; :DRV_FCHA_HSTA1 := ADD_MONTHS(:DRV_FCHA_DSDE1,:VSN_PRDOS)-1
```

**Mensaje al usuario:** NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Tablas:** `RSGOS_VGNTES`
**Se implementa en:** `PRC_CALCULAR_FECHAS_PRIMER_MES`

### RN-206 · La fecha de la novedad de aumento es la fecha de mora a las 12:01:06

`calculo` · `directa` · confianza alta · F13

**Descripción:** La fecha de la novedad de aumento es la fecha de mora a las 12:01:06. Así se permite un aumento en el mismo mes que uno hecho en Operación; Indemnizaciones lo corregirá.
**Por qué se clasificó así:** Fecha de la novedad de aumento = fecha de mora a las 12:01:06.

**Condición en la forma:**
```sql
FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06'; FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS')
```

**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_PREPARAR_NOVEDAD_AUMENTO`

### RN-NEW-09 · La novedad de aumento de valor asegurado tiene siempre el código 04

`estado` · `directa` · confianza alta · F13

**Descripción:** El código de novedad de aumento de valor asegurado es fijo '04' (GLOBAL.NOVEDAD_AUMENTO, asignado en WHEN-NEW-FORM-INSTANCE). Coincide con REN_TPO_NVDAD = '04' en TRAER_ULTIMO_AUMENTO.
**Por qué se clasificó así:** Código de novedad de aumento fijo '04'; debe ser parámetro configurable.

**Condición en la forma:**
```sql
:GLOBAL.NOVEDAD_AUMENTO := '04'
```

**Origen en la forma:** WHEN-NEW-FORM-INSTANCE · `fmt:L913`
**Se implementa en:** `PRC_PREPARAR_NOVEDAD_AUMENTO`
**Preguntas abiertas:** D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el

### RN-NEW-07 · El período se consulta antes de proponer el aumento y cualquier error aborta la operación

`integracion` · `directa` · confianza alta · F13

**Descripción:** Antes de proponer el aumento se consulta el período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción aborta con el mensaje de error (raise TRUE).
**Por qué se clasificó así:** Consulta del período con PKG_SINIESTROS.FUN_CONSULTA_PERIODO; cualquier excepción rechaza con 'Error en la consulta del periodo..'||SQLERRM.

**Condición en la forma:**
```sql
V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); EXCEPTION WHEN OTHERS
```

**Mensaje al usuario:** Error en la consulta del periodo..||SQLERRM
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_CONSULTAR_PERIODO_SEGURO`

### RN-095 · Con avisado menor al asegurado vigente y sin adicionales se alerta y se cambia el seguro

`integracion` · `adaptada` · confianza alta · F13

**Descripción:** Si el valor avisado es menor que el valor asegurado vigente y GLOBAL.ADICIONALES = 'N', se muestra la alerta MSG_PRECAUCION y se invoca PR_CAMBIO_SEGURO (cambio de valor asegurado en Operación). Por decisión de la compañía se actualiza siempre: la respuesta del usuario a la alerta se sobrescribe con ALERT_BUTTON1 y la pregunta original está comentada. Con ADICIONALES <> 'N' no se hace nada (sin ELSE).
**En la API:** Si el valor avisado es menor que el valor asegurado vigente y p_adicionales = 'N', se agrega al resultado el aviso 'Actualizará el valor asegurado a un menor valor del que estaba.' y se ejecuta siempre el cambio de seguro (decisión de la compañía: no se pregunta al usuario). Con p_adicionales <> 'N' no se hace nada.
**Por qué se clasificó así:** La alerta se convierte en aviso; la respuesta del usuario ya estaba forzada a ALERT_BUTTON1. GLOBAL.ADICIONALES pasa a parámetro.

**Condición en la forma:**
```sql
:DRV_VLOR_AVSDO < :DRV_ASGRDO AND :GLOBAL.ADICIONALES = 'N' -> PR_CAMBIO_SEGURO(MENSAJE)
```

**Mensaje al usuario:** Actualizará el valor asegurado a un menor valor del que estaba.
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_EVALUAR_PRECONDICIONES_CAMBIO`

### RN-NEW-08 · El aumento se valida en Operación con la novedad 04 y los datos de la solicitud

`integracion` · `directa` · confianza alta · F13

**Descripción:** Valida el aumento en Operación con PKG_OPERACION.PRC_VALIDA_MANUAL (28 parámetros posicionales: 'N', novedad, solicitud, póliza, clase, ramo, amparo, fecha de aumento, certificado OUT, concepto, valor avisado, compañía, sucursal, tipo de amparo, rechazo OUT, mensaje OUT, módulo, usuario, mensaje2 OUT, 0, 'N', destino de la solicitud (FUN_DESTINO_SOLICITUD), división de dirección (FUN_DIVISION_DIRECCION), 'S', NULL, NULL). El significado de los literales no es visible en el .fmt. La novedad es GLOBAL.NOVEDAD_AUMENTO = '04'.
**Por qué se clasificó así:** Llamada a PKG_OPERACION.PRC_VALIDA_MANUAL con 28 parámetros posicionales (literales 'N','S',0 de significado no visible, H-... obs. B-11). Sucursal, compañía, módulo y usuario deben ser parámetros configurables.

**Condición en la forma:**
```sql
PKG_OPERACION.PRC_VALIDA_MANUAL('N', :GLOBAL.NOVEDAD_AUMENTO, :DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA, :DVA_CLSE_PLZA, :DVA_RAM_CDGO, :AMS.AMS_CDGO_AMPRO, FECHA_AUMENTO, CERTIFICADO, :VSN_CNCPTO_VLOR, :DRV_VLOR_AVSDO, :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL, :AMS.TPO_AMPRO, RECHAZO, MENSAJE, :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO, V_MENSAJE, 0, 'N', ..., 'S', NULL, NULL)
```

**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_VALIDAR_AUMENTO_OPERACION`
**Preguntas abiertas:** D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el; D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL; D-25: FUN_DIVISION_DIRECCION no existe en la base. DIRECCIONES tiene varios tipos de direccion p

### RN-207 · Un rechazo devuelto por la validación de Operación debe existir para el ramo del aviso

`validacion_campo` · `directa` · confianza alta · F13

**Descripción:** Si PRC_VALIDA_MANUAL devuelve un código de rechazo, este debe existir en RCHZOS_NVDDES para el ramo del aviso; si no existe se aborta (raise TRUE).
**Por qué se clasificó así:** El código de rechazo devuelto debe existir en RCHZOS_NVDDES para el ramo; si no, se rechaza.

**Condición en la forma:**
```sql
IF RECHAZO IS NOT NULL THEN SELECT RCN_TPO_CDGO, RCN_DSCRPCION INTO TIPO, DESCRIPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :SNA_RAM_CDGO; EXCEPTION WHEN NO_DATA_FOUND
```

**Mensaje al usuario:** El código arrojado como error no existe. Consulte al administrador del sistema.
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Tablas:** `RCHZOS_NVDDES`
**Se implementa en:** `PRC_EVALUAR_RECHAZO_AUMENTO`

### RN-208-A · Un rechazo de tipo error impide el aumento y marca el cambio de seguro con error

`validacion_campo` · `adaptada` · confianza alta · F13

**Descripción:** Un rechazo de tipo 'E' impide el aumento: se muestra el error con FALSE (no aborta el trigger) y se marca MENSAJE := 'ERROR'; PR_CAMBIO_SEGURO termina sin llamar a PRC_NOVEDADES. Como MENSAJE queda no nulo, DRV_VLOR_AVSDO no iguala constituido y asegurado.
**En la API:** Si el rechazo es de tipo 'E' se agrega al resultado el error 'No se puede realizar el aumento al seguro. '||descripción, se marca el cambio de seguro como fallido (MENSAJE='ERROR') y no se llama a PRC_NOVEDADES. No se aborta la transacción completa (la forma usaba FALSE).
**Por qué se clasificó así:** DA-05: el rechazo tipo 'E' se devuelve al llamador como error del cambio de seguro, por lo que no se iguala constituido y asegurado (R-G1-006). MOSTRAR_MENSAJE con FALSE pasa a error en el resultado sin abortar toda la transacción.

**Condición en la forma:**
```sql
IF TIPO = 'E' THEN MOSTRAR_MENSAJE(...,'E',FALSE); MENSAJE := 'ERROR'
```

**Mensaje al usuario:** No se puede realizar el aumento al seguro. ||DESCRIPCION
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_EVALUAR_RECHAZO_AUMENTO`

### RN-096 · Si el cambio de seguro no da mensaje, constituido y asegurado se igualan al avisado

`calculo` · `directa` · confianza alta · F13

**Descripción:** Si PR_CAMBIO_SEGURO no devuelve mensaje, se iguala el valor constituido y el asegurado al valor avisado y se recalcula VSN_VLOR_CNSTTDO (x períodos) y los acumulados de constituido de AMS, SNA y DVA. Si devuelve mensaje, no se iguala nada.
**Por qué se clasificó así:** DA-05: la igualación ocurre solo si el cambio de seguro termina sin error (R-G1-027 corregida). En la forma se igualaba siempre porque MENSAJE1 nunca se asignaba.

**Condición en la forma:**
```sql
IF MENSAJE IS NULL THEN :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :DRV_ASGRDO := :DRV_VLOR_AVSDO; :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS; AMS/SNA/SUM_SNA_VLOR_CNSTTDO := NVL(acum,0) - NVL(SVE_VSN_VLOR_CNSTTDO,0) + NVL(VSN_VLOR_CNSTTDO,0)
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_APLICAR_IGUALACION`, `PRC_ACTUALIZAR_ACUMULADOS`
**Preguntas abiertas:** D-29: Los acumulados AMS_*, SNA_* y DVA.SUM_* eran items de pantalla. No esta definido que paque

### RN-NEW-11 · El cambio de seguro devuelve su resultado al llamador y no iguala valores si fue rechazado

`integracion` · `adaptada` · confianza media · F13

**Descripción:** CORRECCIÓN: en la forma el parámetro OUT MENSAJE1 de PR_CAMBIO_SEGURO nunca se asignaba, así que el llamador (DRV_VLOR_AVSDO) recibía siempre NULL e igualaba constituido y asegurado al avisado incluso cuando el cambio de seguro había sido rechazado con tipo 'E'. En este paquete el cambio de seguro devuelve su resultado al llamador.
**En la API:** El cambio de seguro devuelve su resultado: éxito, o error con mensaje (rechazo tipo 'E' de PRC_VALIDA_MANUAL, R-G1-021, u otro mensaje de error). Si termina con error, no se igualan el valor constituido y el asegurado al avisado (R-G1-006) y la operación devuelve ese error. Solo si termina sin error se iguala, como hace la forma en el caso feliz.
**Por qué se clasificó así:** DA-05: corrección decidida por el aprobador. El resultado del cambio de seguro condiciona la igualación de constituido y asegurado; la forma igualaba siempre.

**Condición en la forma:**
```sql
PROCEDURE PR_CAMBIO_SEGURO(MENSAJE1 OUT VARCHAR2): MENSAJE1 sin asignación; el llamador usa PR_CAMBIO_SEGURO(MENSAJE) con su propia variable local
```

**Origen en la forma:** PR_CAMBIO_SEGURO | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L11818-L11948`
**Se implementa en:** `PRC_APLICAR_IGUALACION`

### RN-209 · Sin rechazo bloqueante se registra la novedad con el valor asegurado o el constituido

`integracion` · `directa` · confianza alta · F13

**Descripción:** Con rechazo no bloqueante (tipo distinto de 'E') o sin rechazo, se registra la novedad con PKG_OPERACION.PRC_NOVEDADES: para aviso con aumento (SNA_DSCRPCION_ESTDO = 'A') se envía el valor asegurado (DRV_ASGRDO); en otro caso el valor constituido (DRV_VLOR_CNSTTDO). En ambos casos el valor avisado es DRV_VLOR_AVSDO; los literales 'NO','SI','N' y V_PERIODO se pasan posicionales (significado no visible).
**Por qué se clasificó así:** Registro de la novedad con PRC_NOVEDADES: con aviso 'A' envía el asegurado, en otro caso el constituido. Literales 'NO','SI','N' de significado no visible.

**Condición en la forma:**
```sql
IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PRC_NOVEDADES(... :DRV_ASGRDO, CERTIFICADO, :DRV_VLOR_AVSDO, :GLOBAL.NOVEDAD_AUMENTO, ENTRO, ..., MENSAJE, ..., 'NO','SI',V_PERIODO,NULL,NULL,'N') ELSE PRC_NOVEDADES(... :DRV_VLOR_CNSTTDO ...)
```

**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_REGISTRAR_NOVEDAD_AUMENTO`
**Preguntas abiertas:** D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el; D-16: PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE conf; D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL
**Decisiones del aprobador:** DA-27: valor anterior de la novedad de aumento = constituido mensual previo (D-40)

### RN-208-B · Si la novedad no entra por rechazo no bloqueante se audita que pasa el límite permitido

`auditoria` · `directa` · confianza alta · F13

**Descripción:** En la rama de rechazo no bloqueante, si PRC_NOVEDADES deja ENTRO = 0 se registra auditoría 'Pasa el límite permitido' en RSGOS_VGNTES_NVDDES con el valor constituido y el avisado (campo RIVN_VLOR_DFRNCIA). Después se asignan ENTRO := 1 y RECHAZO := NULL (asignaciones sin efecto posterior).
**Por qué se clasificó así:** Auditoría 'Pasa el límite permitido' en RSGOS_VGNTES_NVDDES cuando ENTRO = 0. Usuario y módulo deben ser parámetros.

**Condición en la forma:**
```sql
IF ENTRO = 0 THEN insertar_auditoria('RSGOS_VGNTES_NVDDES', TO_CHAR(SYSDATE), :AMS.AMS_CDGO_AMPRO, :DVA_RAM_CDGO, TO_CHAR(:DVA_NMRO_SLCTUD), TO_CHAR(:DVA_NMRO_PLZA), :GLOBAL.NOVEDAD_AUMENTO, NULL,NULL,NULL,NULL, 'RIVN_VLOR_DFRNCIA', TO_CHAR(:DRV_VLOR_CNSTTDO), TO_CHAR(:DRV_VLOR_AVSDO), :PARAMETER.P_CODIGO_MODULO, :PARAMETER.P_CODIGO_USUARIO, SYSDATE, 'Pasa el límite permitido', MENSAJE)
```

**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Tablas:** `RSGOS_VGNTES_NVDDES`
**Se implementa en:** `PRC_AUDITAR_LIMITE_NOVEDAD`
**Preguntas abiertas:** D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el

### RN-NEW-10 · Con rechazo no bloqueante no se evalúa el error que devuelva el registro de la novedad

`validacion_campo` · `directa` · confianza media · F13

**Descripción:** En la rama de rechazo no bloqueante, MENSAJE se asigna a NULL antes de PRC_NOVEDADES y su resultado no se evalúa después: un error devuelto por PRC_NOVEDADES no se muestra ni detiene el proceso en esa rama (a diferencia de la rama sin rechazo, RN-210).
**Por qué se clasificó así:** Hallazgo de comportamiento: en la rama con rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalúa y un error no se muestra. Se registra tal como está; la persona decide si replica o corrige.

**Condición en la forma:**
```sql
ELSE (TIPO <> 'E'): MENSAJE := NULL; PRC_NOVEDADES(... MENSAJE ...); sin IF MENSAJE IS NOT NULL posterior
```

**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_REGISTRAR_NOVEDAD_AUMENTO`
**Preguntas abiertas:** D-16: PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE conf; D-33: RN-NEW-10: en la rama de rechazo no bloqueante el resultado de PRC_NOVEDADES no se evalua;

### RN-210-A · Sin rechazo, un error al registrar la novedad se muestra y aborta si hay mensaje

`integracion` · `adaptada` · confianza alta · F13

**Descripción:** Sin rechazo, PRC_NOVEDADES se ejecuta en un bloque cuyo WHEN OTHERS solo muestra el error con FALSE (no detiene el flujo). Luego, si MENSAJE no es nulo se muestra el error y se aborta (raise TRUE).
**En la API:** Sin rechazo, si PRC_NOVEDADES lanza una excepción se agrega MENSAJE||SQLERRM como error en el resultado y se continúa; luego, si MENSAJE no es nulo, se rechaza la operación con ese mensaje.
**Por qué se clasificó así:** WHEN OTHERS con FALSE pasa a error no abortante; MENSAJE no nulo con TRUE pasa a rechazo.

**Condición en la forma:**
```sql
EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(MENSAJE||SQLERRM,'E',FALSE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)
```

**Mensaje al usuario:** MENSAJE devuelto por PRC_NOVEDADES (o MENSAJE||SQLERRM)
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_REGISTRAR_NOVEDAD_AUMENTO`
**Preguntas abiertas:** D-16: PKG_OPERACION.PRC_NOVEDADES hace COMMIT y ROLLBACK sin bandera. Con P_CONFIRMAR FALSE conf

### RN-210-B · Sin rechazo ni error, un aviso con aumento corrige las liquidaciones con el nuevo valor

`integracion` · `directa` · confianza alta · F13

**Descripción:** Sin rechazo y sin error de PRC_NOVEDADES, si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS (solicitud, ramo, póliza, clase, amparo, concepto, nuevo valor avisado, fecha de mora, usuario); un MENSAJE no nulo aborta (raise TRUE).
**Por qué se clasificó así:** Con aviso 'A' y sin mensaje, se corrigen las liquidaciones con PR_CORREGIR_LIQ_AUMENTOS; un mensaje no nulo rechaza.

**Condición en la forma:**
```sql
IF MENSAJE IS NULL AND :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,:DRV_VLOR_AVSDO,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)
```

**Mensaje al usuario:** MENSAJE devuelto por PR_CORREGIR_LIQ_AUMENTOS
**Origen en la forma:** PR_CAMBIO_SEGURO · `fmt:L11818-L11948`
**Se implementa en:** `PRC_ORQ_CORREGIR_LIQ_AUMENTO`

### RN-NEW-12 · La corrección de liquidaciones aborta si no se obtiene la fecha de pago de la póliza

`integracion` · `directa` · confianza alta · F13

**Descripción:** Corrección de liquidaciones: la fecha de pago se obtiene con PKG_SINIESTROS.FUN_FCHA_PAGO (póliza, clase y ramo del aviso, PRDO OUT); una excepción o una fecha nula abortan (raise TRUE).
**Por qué se clasificó así:** Fecha de pago con PKG_SINIESTROS.FUN_FCHA_PAGO; excepción o fecha nula rechaza la operación.

**Condición en la forma:**
```sql
FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); EXCEPTION WHEN OTHERS; IF FCHA_PGO IS NULL
```

**Mensaje al usuario:** Error en la  consulta de la fecha de pago.||sqlerrm / No encontro fecha de pago.||sqlerrm
**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Se implementa en:** `PRC_CARGAR_FECHA_PAGO`
**Preguntas abiertas:** D-26: Pregunta para negocio (DA-20): SNA_FCHA_ULTMO_PGO podria ser la fecha de pago que usa la f

### RN-NEW-13 · Solo se corrige el canon de liquidaciones no adicionales desde la fecha recibida

`estado` · `directa` · confianza alta · F13

**Descripción:** La corrección solo aplica a canon: el cursor toma el detalle de liquidaciones de la solicitud con fecha hasta >= fecha desde recibida, amparo '01', concepto '01' y origen distinto de 'A' (las liquidaciones adicionales ya generadas no se corrigen de nuevo). Comentario del código: 'mientras lo trabajamos genérico'.
**Por qué se clasificó así:** La corrección solo aplica a amparo '01' y concepto '01' con origen distinto de 'A'. Los códigos '01' deben ser parámetros configurables; el código dice 'mientras lo trabajamos genérico'.

**Condición en la forma:**
```sql
FROM LQDCNES_DTLLE, VLRES_LQDCION WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_HSTA >= P_FCHA_DSDE AND VLQ_* = LQT_* AND VLQ_CDGO_AMPRO = '01' AND VLQ_CNCPTO_VLOR = '01' AND VLQ_ORGEN <> 'A'
```

**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Tablas:** `LQDCNES_DTLLE`, `VLRES_LQDCION`
**Se implementa en:** `PRC_CORREGIR_LIQUIDACIONES`

### RN-213 · Al corregir una liquidación, la fecha desde no puede ser menor que la fecha de mora

`validacion_campo` · `adaptada` · confianza alta · F13

**Descripción:** Al corregir liquidaciones, la fecha desde de la liquidación no puede ser menor que la fecha de mora (raise TRUE).
**En la API:** Si la fecha desde de la liquidación es menor que la fecha de mora se rechaza la operación. Mensaje sugerido: 'La fecha desde de la liquidación es menor a la fecha mora.' (se elimina la indicación de dar Enter en la pantalla).
**Por qué se clasificó así:** El mensaje original hace referencia a una acción de pantalla.

**Condición en la forma:**
```sql
IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA
```

**Mensaje al usuario:** La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Se implementa en:** `PRC_VALIDAR_FECHA_DESDE_MORA`

### RN-214-A · El nuevo valor diario es el valor entre 30 y se liquida solo si difiere del anterior

`calculo` · `directa` · confianza alta · F13

**Descripción:** Por cada liquidación afectada, el nuevo valor diario es NUEVO_VALOR/30 y la diferencia con el valor original anterior (VLQ_VLOR_ORGNAL) se liquida solo si es distinta de cero. Los días se calculan con FU_RESTA_MES30 (base mes de 30) entre fecha hasta y fecha desde de la liquidación.
**Por qué se clasificó así:** Nuevo valor diario = nuevo valor/30; la diferencia con VLQ_VLOR_ORGNAL se liquida si es distinta de cero; días con FU_RESTA_MES30.

**Condición en la forma:**
```sql
VALOR_NUEVO := NUEVO_VALOR/30; VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL; VLOR := VALOR_NUEVO - VALOR_ANTER; IF VLOR <> 0 THEN DIAS := FU_RESTA_MES30(FCHA_HSTA, P_LQDCNES_DTLLE.LQT_FCHA_DSDE, MENSAJE)
```

**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Tablas:** `VLRES_LQDCION`
**Se implementa en:** `PRC_CORREGIR_LIQUIDACIONES`
**Decisiones del aprobador:** DA-28: la liquidación guarda el valor diario del periodo (D-41)

### RN-214-B · La diferencia diaria se registra como liquidación adicional y los errores detienen el proceso

`persistencia` · `directa` · confianza media · F13

**Descripción:** Inserta una liquidación adicional (origen 'A') por la diferencia diaria con INSERTA_CONCEPTO_LIQUIDACION (solicitud, período, siniestro, desde, hasta, tipo de liquidación de la liquidación original, usuario, días, mora, ramo, amparo, concepto, VLOR, 0, 'A', fecha de pago). Si devuelve MENSAJE no nulo sale de la unidad (RETURN); cualquier excepción asigna 'Error cambiando la liquidacion actual.' y sale. Si SQL%NOTFOUND asigna el mensaje de no inserción (SQL%NOTFOUND refleja la última sentencia SQL dentro del procedimiento externo, no un resultado confiable).
**Por qué se clasificó así:** Inserta liquidación adicional (origen 'A') con INSERTA_CONCEPTO_LIQUIDACION. Confianza media: SQL%NOTFOUND no es confiable tras el procedimiento externo; se recomienda basarse solo en MENSAJE. Mensajes: 'Error cambiando la liquidacion actual.'.

**Condición en la forma:**
```sql
INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO,LQT_NMRO_SNSTRO,LQT_FCHA_DSDE,LQT_FCHA_HSTA,LQT_TPO_LQDCION,USUARIO,DIAS,LQT_FCHA_MRA,RAM_CDGO,VLQ_CDGO_AMPRO,VLQ_CNCPTO_VLOR,VLOR,0,'A',FCHA_PGO,MENSAJE); IF SQL%NOTFOUND THEN MENSAJE := 'No se pudo Insertar el Valor Adicional en la Liquidacion '
```

**Mensaje al usuario:** No se pudo Insertar el Valor Adicional en la Liquidacion  / Error cambiando la liquidacion actual.
**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Tablas:** `VLRES_LQDCION`, `LQDCNES_DTLLE`, `LQDCNES`
**Se implementa en:** `PRC_INSERTAR_LIQUIDACION_ADICIONAL`
**Preguntas abiertas:** D-34: RN-214-B: SQL%NOTFOUND tras un procedimiento externo no es confiable.; D-35: Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LI

### RN-214-C · La diferencia liquidada se suma al valor original de la liquidación anterior

`persistencia` · `directa` · confianza alta · F13

**Descripción:** Tras insertar la liquidación adicional, suma la diferencia al valor original de la liquidación anterior (mismo período, serie, ramo, amparo y concepto). Si no actualiza ninguna fila asigna el mensaje de error; el bucle termina cuando MENSAJE no es nulo.
**Por qué se clasificó así:** Suma la diferencia a VLQ_VLOR_ORGNAL de la liquidación anterior; sin fila actualizada, error y fin del bucle.

**Condición en la forma:**
```sql
UPDATE VLRES_LQDCION SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR WHERE VLQ_NMRO_SLCTUD = P.VLQ_NMRO_SLCTUD AND VLQ_TPO_LQDCION = P.VLQ_TPO_LQDCION AND VLQ_PRDO = P.VLQ_PRDO AND VLQ_SERIE = P.VLQ_SERIE AND VLQ_RAM_CDGO = P.VLQ_RAM_CDGO AND VLQ_CDGO_AMPRO = P.VLQ_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = P.VLQ_CNCPTO_VLOR; IF SQL%NOTFOUND THEN MENSAJE := 'No se pudo Actualizar el Valor Original en la Liquidacion Anterior'
```

**Mensaje al usuario:** No se pudo Actualizar el Valor Original en la Liquidacion Anterior
**Origen en la forma:** PR_CORREGIR_LIQ_AUMENTOS · `fmt:L13793-L13914`
**Tablas:** `VLRES_LQDCION`
**Se implementa en:** `PRC_ACTUALIZAR_VALOR_ORIGINAL`
**Preguntas abiertas:** D-35: Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LI

### RN-211 · Todo aumento de cuota del concepto 01 exige el aumento 02 del mismo día, o se crea en cero

`persistencia` · `directa` · confianza alta · F13

**Descripción:** Antes de guardar, por cada aumento de cuota del concepto '01' de la solicitud, siniestro y mora, debe existir el aumento '02' del mismo día en AMNTOS_SNSTROS; si no existe (NO_DATA_FOUND) se inserta con valores 0. Si hay dos aumentos '02' el mismo día ocurre TOO_MANY_ROWS, que lo toma el WHEN OTHERS externo y aborta el bucle. El INSERT es posicional: (siniestro, ramo, amparo, fecha de aumento, '02', 0, 0, solicitud, mora, usuario, fecha de aumento, NULL).
**Por qué se clasificó así:** Garantiza el aumento '02' para cada '01' del mismo día. Conceptos '01'/'02' deben ser parámetros configurables. Hallazgo: con dos '02' el mismo día hay TOO_MANY_ROWS que aborta. INSERT posicional sin lista de columnas.

**Condición en la forma:**
```sql
SELECT AMN_VLOR INTO VALOR FROM AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '02' AND TRUNC(AMN_FCHA_AMNTO) = FECHA; EXCEPTION WHEN NO_DATA_FOUND THEN INSERT INTO AMNTOS_SNSTROS VALUES(:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,FECHA,'02',0,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,NULL)
```

**Mensaje al usuario:** Error creando registro de cuota ||SQLERRM
**Origen en la forma:** VALIDAR_CUOTA · `fmt:L13973-L14014`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_ASEGURAR_AUMENTO_CUOTA`
**Decisiones del aprobador:** DA-22: columnas que antes eran `-- PENDIENTE`

### RN-NEW-06 · No se permite modificar el valor avisado de un concepto ya registrado

`validacion_campo` · `adaptada` · confianza media · F13

**Descripción:** Modificar el valor avisado (DRV_VLOR_AVSDO) de un concepto ya registrado no está permitido. En la forma, cuando se edita el avisado de un registro guardado (RECORD_STATUS = 'CHANGED' y ANT_VLOR_AVSDO distinto), el trigger recalcula las fechas y muestra el mensaje de depuración 'cambio la fecha hasta' con tipo E y raise TRUE (H-02), que levanta FORM_TRIGGER_FAILURE: el usuario no puede salir del campo y el cambio no se guarda. Para los conceptos de siniestro (S) el cambio ya se rechaza antes (R-G1-002) y los ítems no son editables (R-G4-031).
**En la API:** Si el concepto ya está registrado y el valor avisado recibido difiere del guardado, se rechaza la operación con el mensaje 'El valor avisado de un concepto ya registrado no se puede modificar' (texto propuesto; la forma mostraba el mensaje de depuración). No se ejecuta la asignación posterior de DRV_VLOR1. Los cambios de valor se hacen por aumento (R-G1-002).
**Por qué se clasificó así:** DA-16 (H-02): el aprobador no conoce la regla; se adopta el comportamiento efectivo de hoy. Evidencia: en HSTRCO_VLRES_SNSTROS las modificaciones de conceptos de recuperación bajan de 205 (2021) a 39, 22, 12 y 4 (2022 a 2025), y las de los conceptos '01' y '02' vienen del flujo de aumentos. Confirmar con negocio.

**Condición en la forma:**
```sql
concepto ya registrado (existe en VLRES_SNSTROS) AND DRV_VLOR_AVSDO distinto del valor guardado => rechazo
```

**Mensaje al usuario:** El valor avisado de un concepto ya registrado no se puede modificar
**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`
**Se implementa en:** `PRC_RECHAZAR_EDICION_CONCEPTO`
**Decisiones del aprobador:** DA-16: modificar el valor avisado de un concepto ya registrado (H-02); DA-19: decisiones del Gate 2 (revisión del diseño 1)

### RN-NEW-14 · Al guardar se valida la cuota solo si la validación del documento devuelve N

`estado` · `adaptada` · confianza alta · F13

**Descripción:** KEY-COMMIT invoca VALIDAR_CUOTA solo si VALIDAR_DVA devuelve 'N', antes de FU_ACTUALIZA_DEUDA. VALIDA_CNCPTO_SIN ya no se invoca (H-06: era inoperante).
**En la API:** Antes de actualizar la deuda se ejecuta la validación de cuota (VALIDAR_CUOTA) solo si la validación de la deuda (VALIDAR_DVA) devuelve 'N'. En la API se ejecuta antes de cualquier persistencia (H-22). No existe la validación de concepto de siniestro (VALIDA_CNCPTO_SIN): se replica lo que hace hoy la forma.
**Por qué se clasificó así:** Orquestación de KEY-COMMIT; el orden se ajusta por H-22 (validar antes de insertar). DA-06: sin VALIDA_CNCPTO_SIN.

**Condición en la forma:**
```sql
IF VALIDAR_DVA = 'N' THEN VALIDAR_CUOTA; IF FU_ACTUALIZA_DEUDA(...)
```

**Origen en la forma:** KEY-COMMIT · `fmt:L359-L362`
**Se implementa en:** `PRC_ORQ_VALIDAR_CUOTA`

### RN-NEW-17 · Al guardar un concepto se actualizan sus valores avisado y constituido según el aviso

`persistencia` · `directa` · confianza media · F13, F14

**Descripción:** Commit implícito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): al guardar un concepto modificado, el bloque actualiza sus columnas de valor. En F13 se afectan VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO (recalculados por DRV_VLOR_AVSDO). En PRE-UPDATE, con aviso con aumento ('A'), ambos se fuerzan a DRV_VLOR_AVSDO x VSN_PRDOS; si el concepto es recuperación (R), VSN_VLOR_CNSTTDO := VSN_VLOR_AVSDO / VSN_PRDOS.
**Por qué se clasificó así:** Efecto principal del bloque VSN: UPDATE de VSN_VLOR_AVSDO y VSN_VLOR_CNSTTDO; con aviso 'A' ambos = avisado x períodos y con recuperación (R) constituido = avisado/períodos. Confianza media (reglas del PRE-UPDATE).

**Condición en la forma:**
```sql
UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO WHERE <clave: VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO, VSN_CNCPTO_VLOR>; PRE-UPDATE: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO / :VSN_PRDOS
```

**Origen en la forma:** Commit implicito del bloque VSN · `fmt:L6376-L6385`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_CALCULAR_VALORES_PERSISTIR`, `PRC_ACTUALIZAR_VALORES_CONCEPTO`
**Preguntas abiertas:** D-35: Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LI

## F14 (31)

### RN-NEW-18 · Si cambia el valor avisado de los conceptos 01 o 02 se cambia o se envía la liquidación

`integracion` · `directa` · confianza alta · F14

**Descripción:** Al actualizar un concepto cuyo valor avisado cambió respecto al previo del amparo, y el concepto es '01' o '02', se genera la liquidación: PR_CAMBIA_LIQUIDACION si el aviso es con aumento (SNA_DSCRPCION_ESTDO = 'A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepción se informa con tipo E y raise TRUE.
**Por qué se clasificó así:** Al actualizar un concepto '01' o '02' con avisado distinto del previo, genera liquidación (PR_CAMBIA_LIQUIDACION si 'A', PR_ENVIA_LIQUIDACION en otro caso). Conceptos '01'/'02' deben ser parámetros configurables.

**Condición en la forma:**
```sql
:AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') -> IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CAMBIA_LIQUIDACION ELSE PR_ENVIA_LIQUIDACION; EXCEPTION WHEN OTHERS
```

**Mensaje al usuario:** ERROR EN PR_ENVIA_LIQUIDACION
**Origen en la forma:** POST-UPDATE (VSN) · `fmt:L6394-L6409`
**Se implementa en:** `PRC_ORQ_CAMBIAR_LIQUIDACION`
**Preguntas abiertas:** D-36: RN-NEW-18 y RN-NEW-19 decidian en la forma entre PR_CAMBIA_LIQUIDACION y PR_ENVIA_LIQUIDAC
**Decisiones del aprobador:** DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)

### RN-NEW-19 · Al crear un concepto 01 o 02 se genera la liquidación sin revisar el estado del aviso

`integracion` · `directa` · confianza alta · F14

**Descripción:** Al insertar un concepto '01' o '02' se genera la liquidación con PR_ENVIA_LIQUIDACION (en el alta no se evalúa SNA_DSCRPCION_ESTDO).
**Por qué se clasificó así:** Al insertar un concepto '01' o '02' genera la liquidación con PR_ENVIA_LIQUIDACION. Conceptos configurables.

**Condición en la forma:**
```sql
IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN PR_ENVIA_LIQUIDACION
```

**Origen en la forma:** POST-INSERT (VSN) · `fmt:L6603-L6605`
**Se implementa en:** `PRC_ORQ_GENERAR_LIQUIDACION`
**Preguntas abiertas:** D-36: RN-NEW-18 y RN-NEW-19 decidian en la forma entre PR_CAMBIA_LIQUIDACION y PR_ENVIA_LIQUIDAC

### RN-215 · Toda liquidación de este proceso se registra con tipo fijo 04

`calculo` · `directa` · confianza alta · F14

**Descripción:** El tipo de liquidación es fijo '04' en PR_ENVIA_LIQUIDACION y PR_CAMBIA_LIQUIDACION.
**Por qué se clasificó así:** Tipo de liquidación fijo '04'; debe ser parámetro configurable.

**Condición en la forma:**
```sql
TPO_LQDCION := '04'
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_INSERTAR_LIQUIDACION`
**Preguntas abiertas:** D-11: Origen de las constantes C_CNF_*. C_CNF_MODULO ('SNSTROS') no consta en el catalogo: es el

### RN-NEW-20 · En solicitudes retiradas y fraccionadas sin segundo período, este va de la mora al retiro

`calculo` · `adaptada` · confianza alta · F14

**Descripción:** Solo para solicitudes retiradas y fraccionadas (marca 'RE OJO DAP'): si no hay período 2 (DSDE2 nula), la mora no es día '01' y RETIRO = 'S', el período 2 empieza en la mora y termina un día antes de la fecha de retiro del seguro (FECHA_RETIRO_SEG con ramo, solicitud, póliza, clase y '01'); un error aborta con el mensaje (raise TRUE).
**En la API:** Para solicitudes retiradas (p_retiro = 'S') y fraccionadas, si no hay período 2, la mora no es día '01': desde2 := mora y hasta2 := FECHA_RETIRO_SEG(solicitud, póliza, clase, ramo, '01') - 1. Un error rechaza con 'Error al consultar la fecha de retiro del riesgo '||SQLERRM.
**Por qué se clasificó así:** GLOBAL.RETIRO pasa a parámetro; el amparo '01' debe ser parámetro configurable.

**Condición en la forma:**
```sql
IF :VSN.DRV_FCHA_DSDE2 IS NULL AND TO_CHAR(:DVA_FCHA_MRA,'DD') <> '01' AND :GLOBAL.RETIRO = 'S' THEN :VSN.DRV_FCHA_DSDE2 := :DVA_FCHA_MRA; :VSN.DRV_FCHA_HSTA2 := FECHA_RETIRO_SEG(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO,'01') - 1
```

**Mensaje al usuario:** Error al consultar la fecha de retiro del riesgo ||SQLERRM
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_RESOLVER_RETIRO_PERIODO2`
**Preguntas abiertas:** D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban

### RN-NEW-21 · Cada período se liquida solo si tiene fecha de inicio y valor mayor que cero

`estado` · `directa` · confianza alta · F14

**Descripción:** Cada período se liquida solo si tiene fecha desde y valor mayor que cero: período 1 con DRV_FCHA_DSDE1 no nula y DRV_VLOR1 > 0; período 2 con DRV_FCHA_DSDE2 no nula y DRV_VLOR2 > 0.
**Por qué se clasificó así:** Cada período se liquida solo con fecha desde no nula y valor > 0.

**Condición en la forma:**
```sql
IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 ... IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_UNIFICAR_PERIODOS`
**Preguntas abiertas:** D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban

### RN-216-A · Si ambos períodos tienen el mismo valor se unifican en un solo período con días sumados

`calculo` · `directa` · confianza alta · F14

**Descripción:** Si ambos períodos tienen el mismo valor se unifican en un solo período: DRV_VLOR1 := VLOR1 + VLOR2, DRV_VLOR2 := 0, DRV_DIAS1 := DIAS1 + DIAS2. En PR_CAMBIA_LIQUIDACION la unificación es más simple (DSDE2/HSTA2 pasan a NULL y HSTA1 := HSTA2) y, como antes se fuerza DRV_VLOR1 := AVSDO x PRDOS y DRV_VLOR2 := 0, solo se cumple si el avisado es 0.
**Por qué se clasificó así:** Unificación de períodos con igual valor. En PR_CAMBIA_LIQUIDACION solo se cumple con avisado 0 (diferencia entre unidades, conservar tal como está).

**Condición en la forma:**
```sql
IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VSN.DRV_DIAS2
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_UNIFICAR_PERIODOS`
**Preguntas abiertas:** D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban

### RN-216-B · Tras unificar períodos y sin validación previa, se reubican las fechas según el día de mora

`calculo` · `adaptada` · confianza alta · F14

**Descripción:** Tras unificar períodos (PR_ENVIA_LIQUIDACION), y solo si GLOBAL.VLDO = 'N', se reubican las fechas: si la mora es día '01' DSDE1 := DSDE2; en otro caso, si DSDE1 difiere de DSDE2: si HSTA2 < DSDE1 entonces DSDE1 := DSDE2, si no HSTA1 := HSTA2. Luego DSDE2 y HSTA2 quedan NULL.
**En la API:** Tras unificar períodos, si el parámetro p_vldo = 'N' se reubican las fechas: mora día '01' -> desde1 := desde2; si desde1 difiere de desde2: si hasta2 < desde1 entonces desde1 := desde2, si no hasta1 := hasta2; luego desde2 y hasta2 quedan nulos.
**Por qué se clasificó así:** GLOBAL.VLDO pasa a parámetro de entrada.

**Condición en la forma:**
```sql
IF :GLOBAL.VLDO = 'N' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2 ELSIF :VSN.DRV_FCHA_DSDE1 != :VSN.DRV_FCHA_DSDE2 THEN IF :VSN.DRV_FCHA_HSTA2 < :VSN.DRV_FCHA_DSDE1 THEN :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2 ELSE :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA2; :VSN.DRV_FCHA_HSTA2 := NULL; :VSN.DRV_FCHA_DSDE2 := NULL
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_UNIFICAR_PERIODOS`

### RN-217 · En siniestros fraccionados con rango mayor a 30 días y mora día 01 se resta un día al fin

`calculo` · `directa` · confianza alta · F14

**Descripción:** Siniestros fraccionados (pruebas de pagos anticipados, GGM 04/02/2013): si DRV_DIAS1 = 30 y DRV_DIAS2 = 0 pero el rango real supera 30 días y la mora es día '01', se resta un día a DRV_FCHA_HSTA1.
**Por qué se clasificó así:** Siniestros fraccionados (GGM 04/02/2013): resta un día a hasta1 en el caso indicado.

**Condición en la forma:**
```sql
IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA1 - 1
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_AJUSTAR_FRACCIONADO`

### RN-218-A · Con período único, el valor a liquidar es el menor entre el valor del período y el avisado

`calculo` · `directa` · confianza alta · F14

**Descripción:** Rama VLOR1 = VLOR2 (período único, VLOR1 > 0 y DSDE1 no nula): el valor base a liquidar es el menor entre DRV_VLOR1 y DRV_VLOR_AVSDO. En PR_CAMBIA_LIQUIDACION (donde DRV_VLOR1 := AVSDO x PRDOS), la misma regla se aplica con VLOR1 y VLOR_AVSDO.
**Por qué se clasificó así:** Período único: valor base = menor entre VLOR1 y avisado.

**Condición en la forma:**
```sql
IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_CALCULAR_VALOR_BASE_PERIODO`
**Preguntas abiertas:** D-20: Los periodos DRV_FCHA_DSDE1/HSTA1, DRV_VLOR1, DRV_DIAS1 y los del periodo 2 se calculaban

### RN-218-B · Con períodos de distinto valor, cada período se liquida según su valor frente al avisado

`calculo` · `directa` · confianza media · F14

**Descripción:** Rama VLOR1 <> VLOR2 (fraccionados, Mantis 1982, GGM 11/11/2011): para el período 1, si VLOR1 >= AVSDO y ambos períodos son distintos de cero se toma VLOR1, y si alguno es cero se toma el avisado; si VLOR1 < AVSDO se toma VLOR1. Para el período 2, si VLOR2 >= AVSDO con ambos períodos no nulos se toma el mayor de los dos; con alguno en cero el avisado; si VLOR2 < AVSDO se toma VLOR2. Misma regla en PR_CAMBIA_LIQUIDACION, aunque ahí el período 2 con ambos distintos de cero toma VLOR1 (no el mayor).
**Por qué se clasificó así:** Valores distintos por período (Mantis 1982). Confianza media: PR_CAMBIA_LIQUIDACION difiere de PR_ENVIA_LIQUIDACION en el período 2 (toma VLOR1, no el mayor). Decisión pendiente de la persona.

**Condición en la forma:**
```sql
IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN MENOR_VLOR := :VSN.DRV_VLOR1 ELSE MENOR_VLOR := :VSN.DRV_VLOR_AVSDO; período 2: IF :VSN.DRV_VLOR1 < :VSN.DRV_VLOR2 THEN MENOR_VLOR := :VSN.DRV_VLOR2 ELSE MENOR_VLOR := :VSN.DRV_VLOR1
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_CALCULAR_VALOR_BASE_PERIODO`
**Preguntas abiertas:** D-30: RN-218-B: en el periodo 2 con ambos valores distintos de cero, generar toma el mayor de VL

### RN-219-A · Con tarifa mensual el valor diario es la treintava parte y el fin no supera la desocupación

`calculo` · `directa` · confianza alta · F14

**Descripción:** Tarifa mensual (TAP_TPO_TSA = 'M'): el valor diario es MENOR_VLOR / 30 y la fecha hasta no puede exceder la fecha de desocupación (DVA_FCHA_DSCPCION). En PR_CAMBIA_LIQUIDACION, al recortar HSTA se recalculan los días con FU_RESTA_MES30; en los demás casos los días quedan en VSN_PRDOS x 30.
**Por qué se clasificó así:** Tarifa mensual: valor/30 y hasta limitada a la fecha de desocupación.

**Condición en la forma:**
```sql
IF :TAP_TPO_TSA = 'M' THEN MENOR_VLOR := MENOR_VLOR/30; IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_APLICAR_TARIFA_PERIODO`
**Preguntas abiertas:** D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL
**Decisiones del aprobador:** DA-28: la liquidación guarda el valor diario del periodo (D-41)

### RN-219-B · Con tarifa única el período es de un solo día y el valor es el menor frente al avisado

`calculo` · `directa` · confianza media · F14

**Descripción:** Tarifa única (TAP_TPO_TSA = 'U'): DRV_FCHA_HSTA1 := DRV_FCHA_DSDE1 y el valor es el menor entre VLOR1 y avisado, sin dividir entre 30. En PR_ENVIA_LIQUIDACION esta rama no asigna DESDE (queda NULL al llamar a INSERTA_CONCEPTO_LIQUIDACION). En el período 2, la rama 'U' usa DRV_VLOR1 y DRV_FCHA_DSDE1/HSTA1 del período 1 en lugar de los del período 2. Si TAP_TPO_TSA no es 'M' ni 'U' no se calcula días ni desde.
**Por qué se clasificó así:** Tarifa única 'U'. Hallazgos de comportamiento: no asigna DESDE en PR_ENVIA_LIQUIDACION y el período 2 usa datos del período 1; se registran tal como están (confianza media). Decisión pendiente de la persona.

**Condición en la forma:**
```sql
ELSIF :TAP_TPO_TSA = 'U' THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1; :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_APLICAR_TARIFA_PERIODO`
**Preguntas abiertas:** D-24: TAP_TPO_PLZA de TRFA_AMPROS_PRDCTO se llena con POL_TPOPLZA, y compania y sucursal con POL; D-32: RN-219-B: con tarifa U, generar no asigna el desde (queda nulo, y LQT_FCHA_DSDE es NOT NUL

### RN-220-A · Con dos períodos los días se cuentan en base 30 y un error de cálculo reinicia la pantalla

`calculo` · `adaptada` · confianza alta · F14

**Descripción:** Días de liquidación con base de mes de 30 (FU_RESTA_MES30 hasta/desde). Si VSN_PRDOS = 2 se usa DSDE1 como desde. Un MENSAJE devuelto por FU_RESTA_MES30 se muestra con E y FALSE, y se ejecuta CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK) y PRESENTACION sin abortar el trigger.
**En la API:** Días = FU_RESTA_MES30(hasta, desde) con base de 30. Si FU_RESTA_MES30 devuelve MENSAJE se rechaza la operación con ese mensaje y se deshace la transacción (reemplaza CLEAR_FORM/FULL_ROLLBACK/PRESENTACION).
**Por qué se clasificó así:** CLEAR_FORM sin abortar el trigger (Obs. B-2) pasa a excepción de negocio con rollback.

**Condición en la forma:**
```sql
IF :VSN_PRDOS = 2 THEN :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',FALSE); CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK); PRESENTACION; DESDE := :DRV_FCHA_DSDE1
```

**Mensaje al usuario:** MENSAJE devuelto por FU_RESTA_MES30
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_CALCULAR_DIAS_PERIODO`

### RN-220-B · Sin cambio de fecha de mora y con solicitud retirada, los días se cuentan desde el inicio

`calculo` · `adaptada` · confianza alta · F14

**Descripción:** Si no hubo cambio de fecha de mora (CAMBIO_FECHA = 'N') y la solicitud es retirada (RETIRO = 'S') los días se calculan desde DSDE1 con el mismo manejo de error de FU_RESTA_MES30 (clear form y rollback).
**En la API:** Si no hubo cambio de fecha de mora (p_cambio_fecha = 'N') y la solicitud está retirada (p_retiro = 'S'), los días se calculan desde desde1; un MENSAJE de FU_RESTA_MES30 rechaza la operación con rollback.
**Por qué se clasificó así:** GLOBAL.CAMBIO_FECHA y GLOBAL.RETIRO pasan a parámetros; CLEAR_FORM pasa a rollback.

**Condición en la forma:**
```sql
ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN IF :GLOBAL.RETIRO = 'S' THEN :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE); DESDE := :DRV_FCHA_DSDE1
```

**Mensaje al usuario:** MENSAJE devuelto por FU_RESTA_MES30
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_CALCULAR_DIAS_PERIODO`

### RN-220-C · Sin cambio de mora ni retiro, el inicio se adelanta un mes si el fin cae antes y no hay aumento

`calculo` · `adaptada` · confianza alta · F14

**Descripción:** Si no hubo cambio de fecha de mora y no es retiro, el desde se adelanta un mes cuando HSTA1 es anterior a DSDE1 + 1 mes y el aviso no es con aumento ('A'); en otro caso desde = DSDE1. En esta ruta el MENSAJE de FU_RESTA_MES30 no se evalúa. Con CAMBIO_FECHA distinto de 'N', los días se calculan desde DSDE1 sin evaluar MENSAJE.
**En la API:** Si no hubo cambio de fecha de mora y no es retiro, desde se adelanta un mes cuando hasta1 < desde1 + 1 mes y el aviso no es con aumento ('A'); en otro caso desde = desde1. Con p_cambio_fecha <> 'N' los días se calculan desde desde1. En estas rutas el MENSAJE de FU_RESTA_MES30 no se evalúa (comportamiento actual).
**Por qué se clasificó así:** GLOBAL.CAMBIO_FECHA y GLOBAL.RETIRO pasan a parámetros.

**Condición en la forma:**
```sql
IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1,1) AND :SNA_DSCRPCION_ESTDO != 'A' THEN DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1,1) ELSE DESDE := :DRV_FCHA_DSDE1; :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,DESDE,MENSAJE)
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_CALCULAR_DIAS_PERIODO`

### RN-224 · En febrero bisiesto se ajustan la fecha fin o los días según el día de mora 29 o 30

`calculo` · `directa` · confianza alta · F14

**Descripción:** Año bisiesto (Mantis 42975, GGM 26/02/2015 y 26/02/2016), solo en PR_ENVIA_LIQUIDACION. Período 1: si HSTA1 cae en febrero bisiesto y la mora es día 29 se suma un día a DRV_FCHA_HSTA1; si es día 30 se suma un día a DRV_DIAS1. Período 2: si HSTA2 cae en febrero bisiesto y la mora es día 29 se resta un día a DRV_DIAS2.
**Por qué se clasificó así:** Ajustes por año bisiesto (Mantis 42975), solo PR_ENVIA_LIQUIDACION, con F_ESBISIESTO.

**Condición en la forma:**
```sql
IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN :DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1 ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN :DRV_DIAS1 := :DRV_DIAS1 + 1; período 2: ... = '29' THEN :DRV_DIAS2 := :DRV_DIAS2 - 1
```

**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_AJUSTAR_BISIESTO`

### RN-222 · No se liquida si el valor a liquidar es cero o menor, y al enviar se rechaza con mensaje

`validacion_campo` · `adaptada` · confianza alta · F14

**Descripción:** En PR_ENVIA_LIQUIDACION no se liquida si el valor a liquidar (MENOR_VLOR, sin deducible) es menor o igual a cero y se rechaza con el mensaje. En PR_CAMBIA_LIQUIDACION no existe ese rechazo: si el valor es <= 0 simplemente no se genera liquidación ni mensaje.
**En la API:** El valor a liquidar es MENOR_VLOR, sin deducible (DA-13). Al generar la liquidación, si MENOR_VLOR es menor o igual a cero se rechaza con el mensaje original. Al cambiar la liquidación no se rechaza: si MENOR_VLOR <= 0 no se genera liquidación ni mensaje (diferencia entre las dos operaciones, se conserva).
**Por qué se clasificó así:** DA-13: sin deducible el valor neto es MENOR_VLOR. El mensaje conserva el texto original aunque nombre el deducible.

**Condición en la forma:**
```sql
IF MENOR_VLOR > 0 THEN ... ELSE MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E',TRUE)
```

**Mensaje al usuario:** El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_VALIDAR_LIMITES_LIQUIDACION`

### RN-223 · Una liquidación no puede cubrir más de 60 días

`validacion_campo` · `directa` · confianza alta · F14

**Descripción:** No se pueden liquidar más de 60 días en una sola liquidación (raise TRUE). La comparación usa DRV_DIAS1 también en los bloques del período 2 (no DRV_DIAS2). PR_CAMBIA_LIQUIDACION no tiene esta validación.
**Por qué se clasificó así:** Máximo 60 días por liquidación. Hallazgo: en el período 2 se compara DRV_DIAS1 en lugar de DRV_DIAS2; decisión pendiente. No existe en PR_CAMBIA_LIQUIDACION.

**Condición en la forma:**
```sql
IF :DRV_DIAS1 > 60 THEN
```

**Mensaje al usuario:** Error va una liquidación pagando más de 60 días
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`
**Se implementa en:** `PRC_VALIDAR_LIMITES_LIQUIDACION`
**Preguntas abiertas:** D-31: RN-223: en el periodo 2 la forma compara DIAS1 en vez de DIAS2.

### RN-228-A · Al cambiar la liquidación, la fecha de inicio del período 1 no puede ser anterior a la mora

`validacion_campo` · `adaptada` · confianza alta · F14

**Descripción:** En PR_CAMBIA_LIQUIDACION, con valor neto positivo y antes de insertar la liquidación del período 1, la fecha desde no puede ser menor a la fecha de mora (G.G.M. 17/08/2011, solicitud 4878494: se cambió la mora sin dar Enter y la liquidación quedó pagando julio y agosto). La misma validación en PR_ENVIA_LIQUIDACION está comentada.
**En la API:** En el cambio de liquidación, con neto positivo, si la fecha desde del período 1 es menor que la fecha de mora se rechaza. Mensaje: 'La fecha desde de la liquidación es menor a la fecha mora.' (sin la indicación de dar Enter).
**Por qué se clasificó así:** El mensaje original referencia una acción de pantalla. La validación equivalente en PR_ENVIA_LIQUIDACION está comentada (R-G1-062).

**Condición en la forma:**
```sql
IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
```

**Mensaje al usuario:** La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Se implementa en:** `PRC_VALIDAR_FECHA_DESDE_MORA`
**Decisiones del aprobador:** DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)

### RN-228-B · La fecha desde del período 2 no puede ser menor a la fecha de mora

`validacion_campo` · `adaptada` · confianza alta · F14

**Descripción:** Igual que la regla del período 1, para el período 2 en PR_CAMBIA_LIQUIDACION: la fecha desde del período 2 no puede ser menor a la fecha de mora (raise TRUE).
**En la API:** Igual a R-G1-060 para el período 2: si desde2 < fecha de mora se rechaza con el mismo mensaje.
**Por qué se clasificó así:** El mensaje original referencia una acción de pantalla.

**Condición en la forma:**
```sql
IF :DRV_FCHA_DSDE2 < :DVA_FCHA_MRA THEN
```

**Mensaje al usuario:** La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Se implementa en:** `PRC_VALIDAR_FECHA_DESDE_MORA`
**Decisiones del aprobador:** DA-45: el cambio de liquidación y el de seguro comparan el avisado total con el total previo (D-37, opción A)

### RN-227-A · Al cambiar la liquidación se borran los valores pendientes del concepto y período

`persistencia` · `directa` · confianza alta · F14

**Descripción:** PR_CAMBIA_LIQUIDACION borra primero los valores de liquidación pendientes del concepto y período: filas de VLRES_LQDCION de la solicitud, período, ramo, amparo y concepto que tengan detalle en LQDCNES_DTLLE del siniestro con estado '01' (el filtro por tipo '04' está comentado). Un error aborta con raise TRUE (Mantis 5973 y 6400, 12/04/2012).
**Por qué se clasificó así:** Borra VLRES_LQDCION pendientes del concepto y período; error rechaza. Estado '01' debe ser constante documentada.

**Condición en la forma:**
```sql
DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :SNA.SNA_RAM_CDGO AND VLQ_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = :VSN.VSN_CNCPTO_VLOR AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO AND LQT_ESTDO_LQDCION = '01')
```

**Mensaje al usuario:** Error borrando los valores de las liquidaciones.
**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Tablas:** `VLRES_LQDCION`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_BORRAR_VALORES_LIQ_PENDIENTES`

### RN-227-B · Al cambiar la liquidación se borran los detalles del período sin filtrar por estado

`persistencia` · `directa` · confianza alta · F14

**Descripción:** PR_CAMBIA_LIQUIDACION borra los detalles de liquidación del siniestro y período. Contrario a lo que dice el catálogo ('pendientes'), el código no filtra por estado '01' ni por tipo (ambos comentados): puede borrar detalles ya pagados. Los errores se ignoran (WHEN OTHERS THEN NULL, mensaje comentado). Gana el código.
**Por qué se clasificó así:** Hallazgo: borra LQDCNES_DTLLE sin filtrar por estado ni tipo (puede borrar detalles pagados) y ignora errores. Gana el código sobre el catálogo; decisión pendiente de la persona.

**Condición en la forma:**
```sql
DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO; EXCEPTION WHEN OTHERS THEN NULL
```

**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Tablas:** `LQDCNES_DTLLE`
**Se implementa en:** `PRC_BORRAR_DETALLE_CABECERA_CAMBIO`
**Preguntas abiertas:** D-22: RN-227-B, RN-227-C y RN-229-F ignoran todos los errores (WHEN OTHERS THEN NULL) y borran d

### RN-227-C · Al cambiar la liquidación se borra la cabecera tipo 04 del período sin filtrar estado

`persistencia` · `directa` · confianza alta · F14

**Descripción:** PR_CAMBIA_LIQUIDACION borra la cabecera de liquidación tipo '04' de la solicitud y período, sin filtrar por estado. Los errores se ignoran.
**Por qué se clasificó así:** Borra la cabecera LQDCNES tipo '04' del período sin filtrar por estado; errores ignorados. Tipo '04' configurable.

**Condición en la forma:**
```sql
DELETE LQDCNES WHERE LQD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO; EXCEPTION WHEN OTHERS THEN NULL
```

**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Tablas:** `LQDCNES`
**Se implementa en:** `PRC_BORRAR_DETALLE_CABECERA_CAMBIO`
**Preguntas abiertas:** D-22: RN-227-B, RN-227-C y RN-229-F ignoran todos los errores (WHEN OTHERS THEN NULL) y borran d

### RN-227-D · Tras borrar, el período 1 queda con el total avisado y el período 2 en cero

`calculo` · `directa` · confianza alta · F14

**Descripción:** Después de borrar, PR_CAMBIA_LIQUIDACION fuerza el período 1 al total del avisado: DRV_VLOR1 := DRV_VLOR_AVSDO x VSN_PRDOS, DRV_VLOR2 := 0 y DRV_DIAS1 := VSN_PRDOS x 30; descarta lo calculado por el usuario o por la carga automática.
**Por qué se clasificó así:** Fuerza el período 1 al total avisado (VLOR1 = avisado x períodos, VLOR2 = 0, días = períodos x 30), descartando lo calculado antes. Debe ejecutarse antes de los cálculos de período en PR_CAMBIA_LIQUIDACION.

**Condición en la forma:**
```sql
:VSN.DRV_VLOR1 := :VSN.DRV_VLOR_AVSDO*:VSN_PRDOS; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN_PRDOS*30
```

**Origen en la forma:** PR_CAMBIA_LIQUIDACION · `fmt:L14214-L14495`
**Se implementa en:** `PRC_FORZAR_PERIODO_CAMBIO`

### RN-225 · Con valor neto positivo se registra el concepto de liquidación del siniestro con origen G

`persistencia` · `directa` · confianza media · F14

**Descripción:** Con valor neto positivo, la liquidación se registra con INSERTA_CONCEPTO_LIQUIDACION (solicitud, período, siniestro, desde, hasta, tipo '04', usuario, días, mora, ramo, amparo, concepto, MENOR_VLOR, MENOR_VLOR, origen 'G', fecha de pago del aviso). Un MENSAJE no nulo aborta (raise TRUE). En el período 2 de PR_ENVIA_LIQUIDACION el insert va en un bloque cuyo WHEN OTHERS muestra SQLERRM con E y raise TRUE.
**Por qué se clasificó así:** Registro de la liquidación con INSERTA_CONCEPTO_LIQUIDACION (origen 'G'). Confianza media: parámetros posicionales y diferencias del período 2.

**Condición en la forma:**
```sql
INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,DESDE,:DRV_FCHA_HSTA1,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,:DRV_DIAS1,:DVA_FCHA_MRA,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR,MENOR_VLOR,MENOR_VLOR,'G',:SNA_FCHA_PGO,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE('No se Realizo la Liquidacion ','E',TRUE)
```

**Mensaje al usuario:** No se Realizo la Liquidacion 
**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`
**Tablas:** `LQDCNES`, `LQDCNES_DTLLE`, `VLRES_LQDCION`
**Se implementa en:** `PRC_INSERTAR_LIQUIDACION`
**Preguntas abiertas:** D-26: Pregunta para negocio (DA-20): SNA_FCHA_ULTMO_PGO podria ser la fecha de pago que usa la f; D-35: Dependencia de triggers: TR_VLDAR_VLRES (-20500, valida avisado y constituido), TRI_ACT_LI
**Decisiones del aprobador:** DA-28: la liquidación guarda el valor diario del periodo (D-41)

### RN-229-A · Un concepto se borra con sus aumentos y liquidaciones solo si se puede borrar su deuda

`estado` · `directa` · confianza alta · F14

**Descripción:** Al borrar un concepto (KEY-DELREC de VSN), solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero se ejecutan FU_BORRA_AMNTOS y FU_BORRA_LIQ para ramo, amparo, siniestro, solicitud y concepto. Tras el borrado de la fila (POST-DELETE) se ejecuta PR_BORRA_VALOR.
**Por qué se clasificó así:** Borrado de concepto: FU_BORRA_AMNTOS y FU_BORRA_LIQ solo si FU_BORRA_CONCEPTO_DEUDA devuelve verdadero; luego PR_BORRA_VALOR. Nota: R-G1-074 indica que los FU_* son procedimientos y no retornan valor; verificar la firma real.

**Condición en la forma:**
```sql
IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(...); POST-DELETE (VSN): PR_BORRA_VALOR
```

**Origen en la forma:** KEY-DELREC (VSN) | POST-DELETE (VSN) · `fmt:L6984-L6985`
**Se implementa en:** `PRC_ORQ_BORRAR_CONCEPTO`

### RN-229-B · Al borrar un valor se elimina el concepto base de recuperación del siniestro

`persistencia` · `directa` · confianza alta · F14

**Descripción:** PR_BORRA_VALOR elimina el concepto base de recuperación del siniestro (VSN_LQDCION = '02', G.G.M. 23/02/2011). No tiene manejo de excepciones: cualquier error propaga ORA-xxxx al trigger POST-DELETE de VSN.
**Por qué se clasificó así:** PR_BORRA_VALOR elimina el concepto base de recuperación (VSN_LQDCION='02'); sin manejo de excepciones, el error se propaga.

**Condición en la forma:**
```sql
DELETE VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_LQDCION = '02'
```

**Origen en la forma:** PR_BORRA_VALOR · `fmt:L10834-L10859`
**Tablas:** `VLRES_SNSTROS`
**Se implementa en:** `PRC_BORRAR_VALOR_BASE`

### RN-229-C · Al borrar un valor se eliminan sus liquidaciones con detalle pendiente de todo tipo

`persistencia` · `directa` · confianza alta · F14

**Descripción:** PR_BORRA_VALOR borra las filas de VLRES_LQDCION del concepto con detalle de liquidación del siniestro en estado '01' (pendiente). El filtro por tipo '04' se quitó para borrar todos los tipos (G.G.M. 23/02/2011).
**Por qué se clasificó así:** Borra VLRES_LQDCION del concepto con detalle pendiente '01', todos los tipos (GGM 23/02/2011).

**Condición en la forma:**
```sql
DELETE FROM VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :VSN_RAM_CDGO AND VLQ_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VLQ_CNCPTO_VLOR = :VSN_CNCPTO_VLOR AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION AND LQT_PRDO = VLQ_PRDO AND LQT_SERIE = VLQ_SERIE AND LQT_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND LQT_ESTDO_LQDCION = '01')
```

**Origen en la forma:** PR_BORRA_VALOR · `fmt:L10834-L10859`
**Tablas:** `VLRES_LQDCION`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_BORRAR_VALORES_LIQ_PENDIENTES`

### RN-229-D · Al borrar un concepto se eliminan sus aumentos del siniestro y la solicitud

`persistencia` · `directa` · confianza alta · F14

**Descripción:** FU_BORRA_AMNTOS borra los aumentos del concepto para ramo, siniestro y solicitud. Un error aborta con raise TRUE.
**Por qué se clasificó así:** FU_BORRA_AMNTOS borra aumentos del concepto; error rechaza.

**Condición en la forma:**
```sql
DELETE AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = SINIESTRO AND AMN_RAM_CDGO = RAMO AND AMN_SLCTUD = SOLICITUD AND AMN_CNCPTO = CONCEPTO
```

**Mensaje al usuario:** Error al borrar la tabla de aumentos ||sqlerrm
**Origen en la forma:** FU_BORRA_AMNTOS · `fmt:L14500-L14514`
**Tablas:** `AMNTOS_SNSTROS`
**Se implementa en:** `PRC_BORRAR_AUMENTOS_CONCEPTO`

### RN-229-E · Al borrar un concepto se eliminan sus valores de liquidación con detalle pendiente

`persistencia` · `directa` · confianza alta · F14

**Descripción:** FU_BORRA_LIQ borra los valores de liquidación del concepto (VLRES_LQDCION) que tengan detalle pendiente ('01') del siniestro; un error aborta con raise TRUE. El filtro por tipo '04' está comentado.
**Por qué se clasificó así:** FU_BORRA_LIQ borra VLRES_LQDCION con detalle pendiente; error rechaza. Duplica en parte a R-G1-071 (unidad distinta, se conservan ambas).

**Condición en la forma:**
```sql
DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = SOLICITUD AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = RAMO AND VLQ_CDGO_AMPRO = AMPARO AND VLQ_CNCPTO_VLOR = CONCEPTO AND EXISTS (SELECT * FROM LQDCNES_DTLLE WHERE ... AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_ESTDO_LQDCION = '01')
```

**Mensaje al usuario:** Error borrando los valores de la liquidación ||sqlerrm
**Origen en la forma:** FU_BORRA_LIQ · `fmt:L14519-L14562`
**Tablas:** `VLRES_LQDCION`, `LQDCNES_DTLLE`
**Se implementa en:** `PRC_BORRAR_VALORES_LIQ_PENDIENTES`

### RN-229-F · Al borrar un concepto se eliminan detalles y cabecera tipo 04 del período sin filtrar estado

`persistencia` · `directa` · confianza alta · F14

**Descripción:** FU_BORRA_LIQ borra los detalles (LQDCNES_DTLLE tipo '04', período, siniestro, ramo) sin filtrar por estado, a diferencia de VLRES_LQDCION: puede borrar detalles ya pagados del período. Luego borra la cabecera LQDCNES tipo '04' del período. Los errores de ambos DELETE se ignoran. Los nombres FU_* son procedimientos y no retornan valor.
**Por qué se clasificó así:** Hallazgo: FU_BORRA_LIQ borra LQDCNES_DTLLE tipo '04' sin filtrar estado (puede borrar pagados) y LQDCNES; ignora errores. Decisión pendiente de la persona.

**Condición en la forma:**
```sql
DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_RAM_CDGO = RAMO; DELETE LQDCNES WHERE LQD_NMRO_SLCTUD = SOLICITUD AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO; EXCEPTION WHEN OTHERS THEN NULL
```

**Origen en la forma:** FU_BORRA_LIQ · `fmt:L14519-L14562`
**Tablas:** `LQDCNES_DTLLE`, `LQDCNES`
**Se implementa en:** `PRC_BORRAR_DETALLE_CABECERA_CONCEPTO`
**Preguntas abiertas:** D-22: RN-227-B, RN-227-C y RN-229-F ignoran todos los errores (WHEN OTHERS THEN NULL) y borran d

## Descartadas (7)

### R-G1-007 · Ramas del valor avisado que nunca se ejecutan por la respuesta fija a la alerta

`ui` · `descartada` · confianza alta · F13 · no vigente

**Descripción:** Ramas de DRV_VLOR_AVSDO que nunca se ejecutan: (a) la rama ALERT_BUTTON2 -> NULL y el ELSE marcado 'SE ADICIONO ESTA PARTE DEL ELSE' (porque N_ALERTA := ALERT_BUTTON1 se asigna fijo antes de evaluar); (b) el ELSE interno que invoca PR_CAMBIO_SEGURO con lógica invertida (IF MENSAJE IS NOT NULL), inalcanzable porque DRV_VLOR_AVSDO < DRV_ASGRDO ya se cumplió en el IF externo.
**Por qué se clasificó así:** vigente=false: ramas inalcanzables (ALERT_BUTTON2 y ELSE con lógica invertida).

**Condición en la forma:**
```sql
N_ALERTA := ALERT_BUTTON1; IF N_ALERTA = ALERT_BUTTON2 THEN NULL; ELSE (inalcanzable) PR_CAMBIO_SEGURO(MENSAJE); IF MENSAJE IS NOT NULL THEN :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :DRV_ASGRDO := :DRV_VLOR_AVSDO
```

**Origen en la forma:** WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO) · `fmt:L7379-L7533`

### R-G1-038 · La fecha del último aumento sale de los aumentos del siniestro o de la novedad tipo 04

`calculo` · `descartada` · confianza alta · F13 · no vigente

**Descripción:** Fecha del último aumento: es el MAX(AMN_FCHA_AMNTO) de AMNTOS_SNSTROS para la solicitud y la mora; si no hay, la máxima fecha de novedad tipo '04' del amparo '01' en RSGOS_RCBOS_NVDAD (certificado con CER_FCHA_DSDE_ACTUAL máxima). Unidad sin invocadores activos (llamadas comentadas por lentitud, GGM 09/10/2014, H-04). Si falla la segunda consulta con error distinto de NO_DATA_FOUND se informa (I, FALSE); el WHEN OTHERS externo muestra el mensaje de depuración 'EN OTHERS THEN'.
**Por qué se clasificó así:** vigente=false: TRAER_ULTIMO_AUMENTO sin invocadores activos (H-04).

**Condición en la forma:**
```sql
SELECT MAX(AMN_FCHA_AMNTO) INTO FECHA FROM AMNTOS_SNSTROS WHERE AMN_SLCTUD = :DVA.DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA.DVA_FCHA_MRA; IF FECHA IS NOT NULL THEN :FCHA_ULTMO_AMNTO := FECHA ELSE SELECT MAX(REN_FCHA_NVDAD) ... FROM RSGOS_RCBOS_NVDAD REN, CRTFCDOS WHERE REN_CDGO_AMPRO = '01' AND REN_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD ... AND REN_TPO_NVDAD = '04'
```

**Mensaje al usuario:** Error consultando la última fecha de aumento. ||sqlerrm / EN OTHERS THEN
**Origen en la forma:** TRAER_ULTIMO_AUMENTO · `fmt:L13917`
**Tablas:** `AMNTOS_SNSTROS`, `RSGOS_RCBOS_NVDAD`, `CRTFCDOS`

### R-G1-062 · La validación de fecha desde menor a la mora al enviar liquidación está comentada

`validacion_campo` · `descartada` · confianza media · F14 · no vigente

**Descripción:** La validación equivalente de fecha desde menor a la mora existe en PR_ENVIA_LIQUIDACION solo como código comentado ('Se espera respuesta para saber si se quita esta condición').
**Por qué se clasificó así:** vigente=false: validación comentada en PR_ENVIA_LIQUIDACION ('se espera respuesta para saber si se quita'). Conflicto potencial con R-G1-060, que sí está activa en PR_CAMBIA_LIQUIDACION.

**Condición en la forma:**
```sql
-- IF DESDE < :DVA_FCHA_MRA THEN MOSTRAR_MENSAJE(...) (comentado)
```

**Mensaje al usuario:** La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..
**Origen en la forma:** PR_ENVIA_LIQUIDACION · `fmt:L10901-L11516`

### R-G1-035 · Un aumento del concepto 02 debería exigir el 01 del mismo día, pero la validación no actúa

`persistencia` · `descartada` · confianza alta · F13

**Descripción:** Antes de guardar, por cada aumento del concepto '02' debe existir el '01' del mismo día; si no existe se inserta con 0 (DUP_VAL_ON_INDEX ignorado). La validación es inoperante (H-06): usa SELECT SUM(AMN_VLOR), que nunca lanza NO_DATA_FOUND, por lo que el INSERT nunca se ejecuta. Se registra el comportamiento real.
**Por qué se clasificó así:** DA-06 (H-06): se replica lo que hace hoy la forma. VALIDA_CNCPTO_SIN usa SELECT SUM, que nunca lanza NO_DATA_FOUND, así que nunca inserta el concepto '01' de relleno; no se implementa. En los últimos 24 meses 5.947 de 198.637 aumentos '02' (3,0%) no tienen '01' el mismo día.

**Condición en la forma:**
```sql
SELECT SUM(AMN_VLOR) INTO VALOR FROM AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA_FCHA_MRA AND AMN_CNCPTO = '01' AND TRUNC(AMN_FCHA_AMNTO) = FECHA; EXCEPTION WHEN NO_DATA_FOUND THEN INSERT INTO AMNTOS_SNSTROS VALUES(:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,:AMS_CDGO_AMPRO,FECHA,'01',0,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,NULL)
```

**Mensaje al usuario:** Error creando registro de siniestro ||SQLERRM
**Origen en la forma:** VALIDA_CNCPTO_SIN · `fmt:L14668-L14717`
**Tablas:** `AMNTOS_SNSTROS`

### R-G1-053 · El valor liquidado es el valor a liquidar menos el deducible calculado para el amparo

`integracion` · `descartada` · confianza alta · F14

**Descripción:** El deducible se calcula con la función DEDUCIBLES (solicitud, póliza, amparo, clase, valor a liquidar, sucursal, compañía, ramo, fecha de aviso, NULL, OUT mensaje); un MENSAJE no nulo aborta (raise TRUE). El valor liquidado es MENOR_VLOR menos el deducible.
**Por qué se clasificó así:** DA-13 (H-13): los deducibles no se implementan. DEDUCIBLES devuelve 0 para todos los amparos que la forma admite (los vigentes tienen porcentaje y mínimo 0) y los amparos '02' y '03' con deducible están en estado 'R'. La liquidación usa el valor sin deducible.

**Condición en la forma:**
```sql
DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,:SNA.SNA_NMRO_PLZA,:AMS.AMS_CDGO_AMPRO,:SNA.SNA_CLSE_PLZA,MENOR_VLOR,:PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,:SNA.SNA_RAM_CDGO,:SNA_FCHA_AVSO,NULL,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE); MENOR_VLOR := MENOR_VLOR - DEDUCIBLE
```

**Mensaje al usuario:** MENSAJE devuelto por DEDUCIBLES
**Origen en la forma:** PR_ENVIA_LIQUIDACION | PR_CAMBIA_LIQUIDACION · `fmt:L10901-L11516`

### R-G1-067 · El deducible asociado a un concepto se registra como deuda del siniestro

`persistencia` · `descartada` · confianza alta · F14

**Descripción:** Registro del deducible como deuda: por cada concepto de deducible asociado al concepto base (VLRES_PRDCTO con VPR_TPO_VLOR = 'D' y VPR_VLOR_BASE = concepto, ramo del siniestro), actualiza VLD_VLOR_CNSTTDO en VLRES_DDAS. Un error muestra el mensaje con FALSE. Se invoca tras cada INSERTA_CONCEPTO_LIQUIDACION exitosa, con el DEDUCIBLE calculado. La columna aparece como VPR_VLOR_BASE aquí y como VPR_VLOR_BSE en el resto del código (H-13).
**Por qué se clasificó así:** DA-13 (H-13): los deducibles no se implementan; la consulta de la forma (VPR_TPO_VLOR = 'D') no coincide con ningún concepto y los conceptos de deducible están en VPR_ESTDO_CNTA = 'D'.

**Condición en la forma:**
```sql
CURSOR SELECT VPR_CDGO, VPR_DSCRPCION FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = RAM_CDGO AND VPR_TPO_VLOR = 'D' AND VPR_VLOR_BASE = CONCEPTO; UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = DEDUCIBLE WHERE VLD_CNCPTO_VLOR = CODIGO AND VLD_NMRO_SNSTRO = SNSTRO AND VLD_RAM_CDGO = RAM_CDGO AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CDGO_AMPRO = CDGO_AMPRO
```

**Mensaje al usuario:** Error Actualizando en valores deudas. ||sqlerrm
**Origen en la forma:** INSERTA_CONCEPTO_DEDUCIBLE · `fmt:L13033-L13092`
**Tablas:** `VLRES_PRDCTO`, `VLRES_DDAS`

### R-G1-068 · Si no existe la deuda del deducible, se crea con el valor del deducible calculado

`persistencia` · `descartada` · confianza alta · F14

**Descripción:** Si el UPDATE de la deuda del deducible no encuentra fila, inserta en VLRES_DDAS con INSERT posicional: (solicitud, mora, ramo, código del concepto de deducible, siniestro, amparo, 0, DEDUCIBLE, 0, usuario, SYSDATE, 'G', 0). Si no inserta, muestra 'No inserto en valores deudas' (e, FALSE); un error muestra el mensaje con FALSE.
**Por qué se clasificó así:** DA-13 (H-13): los deducibles no se implementan. Si algún día se implementan, el usuario que se guarda es el de entrada (DA-08).

**Condición en la forma:**
```sql
IF SQL%NOTFOUND THEN INSERT INTO VLRES_DDAS VALUES(NMRO_SLCTUD, FCHA_MRA, RAM_CDGO, CODIGO, SNSTRO, CDGO_AMPRO, 0, DEDUCIBLE, 0, USUARIO, SYSDATE, 'G', 0)
```

**Mensaje al usuario:** Error insertando valores deudas. ||sqlerrm / No inserto en valores deudas
**Origen en la forma:** INSERTA_CONCEPTO_DEDUCIBLE · `fmt:L13033-L13092`
**Tablas:** `VLRES_DDAS`
