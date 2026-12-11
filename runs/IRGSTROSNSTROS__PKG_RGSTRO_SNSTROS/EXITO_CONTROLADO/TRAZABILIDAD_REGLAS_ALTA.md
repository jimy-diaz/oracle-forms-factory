# Trazabilidad de reglas del alta: de la entrada al siniestro generado

Generado desde `design.json`, `rules.json` y `output/PKG_RGSTRO_SNSTROS.pkb`. Raiz: `PRC_ORQ_REGISTRAR`. Cada procedimiento aparece una sola vez, en el primer paso que lo alcanza.

## Paso 1: `PRC_VALIDAR_ENTRADA_REGISTRO`

Obligatorios del alta, modificacion o amparo adicional; deduce el modo de la operacion.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_VALIDAR_ENTRADA_REGISTRO` |  |  |  |
| `PRC_SET_ERROR` |  |  |  |
| `FUN_CATEGORIA` |  |  |  |
| `FUN_ES_AMPARO_ADICIONAL` | RN-082 |  |  |

Reglas del paso:

- **RN-082**: Los amparos adicionales '02','03','04','05' marcan GLOBAL.ADICIONALES := 'S' (cambia el modo de calculo de fechas y evita la carga automatica de riesgos). GLOBAL.ADICIONALES solo vuelve a 'N' en WHEN-NEW-FORM-INSTANCE, por lo que 

## Paso 2: `PRC_ORQ_CARGAR_CONCEPTOS_ALTA`

Decide carga automatica (amparo basico sin conceptos, no adicional) o manual (RN-NEW-88); alta ejecuta una sola vez la carga de riesgos; en la automatica: vigente, retiro solo si hay riesgo de recibos a la mora, y si no hay ninguno el estudio sin conceptos ni fecha de retiro (BUSCA_ESTUDIO, DA-31, D-11); cambio de mora usa la recarga; aplica recorte y vigencia SIMON.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_CARGAR_CONCEPTOS_ALTA` | RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32 |  |  |
| `PRC_CARGAR_RIESGO_VIGENTE` | RN-115 | 5001 C_NTF_SOLICITUD_RETIRADA |  |
| `PRC_AGREGAR_ADVERTENCIA` |  |  |  |
| `PRC_RESOLVER_CARGA_VIGENTE` | RN-111, RN-112, RN-113-A, RN-113-B |  |  |
| `PRC_CARGAR_PERIODO_VIGENTE` | RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A |  |  |
| `PRC_CARGAR_PERIODO_RECIBOS` | RN-NEW-70, RN-120-B |  |  |
| `PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO` | RN-114, RN-NEW-63, RN-NEW-64 |  |  |
| `PRC_CARGAR_ESTUDIO_SOLICITUD` | RN-118, RN-NEW-65, RN-NEW-25 | 1003 C_ERR_SOLICITUD_NO_ESTUDIADA; 5012 C_NTF_SOLICITUD_NO_EN_SEGURO; 5019 C_NTF_SOLICITUD_SIN_ESTUDIO |  |
| `PRC_RESOLVER_CARGA_RETIRO` | RN-117-A, RN-117-B |  |  |
| `PRC_CARGAR_FECHA_RETIRO` | RN-116-A, RN-116-B | 1035 C_ERR_FECHA_RETIRO_NO_ENCONTRADA |  |
| `PRC_LOG` |  |  |  |
| `PRC_CARGAR_PERIODO_CONTABLE` | RN-NEW-80, RN-NEW-81 | 1205 C_ERR_CONSULTA_PERIODO |  |
| `PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION` | RN-NEW-71 |  |  |
| `PRC_RECARGAR_POR_CAMBIO_MORA` | RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79 |  |  |
| `PRC_CARGAR_FECHA_AUMENTO_RIESGO` | RN-134 | 1202 C_ERR_FECHA_AUMENTO_RIESGO |  |
| `PRC_AJUSTAR_PRIMER_MES_FRACCIONADO` | RN-087 |  |  |
| `PRC_AJUSTAR_MORA_A_PERIODO` | RN-119 |  |  |
| `PRC_DECIDIR_RECORTE_PERIODOS` | RN-128-A, RN-129, RN-132 | 1034 C_ERR_PERIODOS_FRACCIONADO |  |
| `PRC_RECORTAR_FRACCIONADO_CIERRE` | RN-128-B |  |  |
| `PRC_AJUSTAR_ACUMULADOS_RECORTE` | RN-128-C |  |  |
| `PRC_RECORTAR_FRACCIONADO_ANTERIOR` | RN-128-D, RN-130, RN-131, RN-133 |  |  |
| `PRC_RECORTAR_NO_FRACCIONADO` | RN-128-E, RN-128-F |  |  |
| `PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL` | RN-NEW-82, RN-NEW-83, RN-NEW-66 | 1004 C_ERR_POLIZA_OTRA_SUCURSAL |  |
| `PRC_RECALCULAR_CONCEPTO_UNICO` | RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75 | 5013 C_NTF_SEGURO_NO_VIGENTE_MORA |  |
| `PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO` | RN-126-A, RN-126-B |  |  |

Reglas del paso:

- **RN-087**: Con cambio de fecha de mora (CAMBIO_FECHA = 'S'), un periodo (VSN_PRDOS = 1) y VLDO = 'N', si la mora es mayor o igual al dia 15 del mes anterior y su dia no es '01' (fraccionados que pagan un solo mes): primer mes DRV_FCHA_DSDE1 
- **RN-110**: La carga automática de riesgos, amparo básico y conceptos de PR_BUSCAR_RSGOS_VGNTES solo se ejecuta si no hay amparos adicionales ('02'-'05') en curso. Con GLOBAL.ADICIONALES = 'S' no se carga nada (el IF abarca toda la carga, no 
- **RN-111**: Si existe riesgo vigente y la fecha de mora es mayor o igual al inicio de la vigencia actual, el amparo básico y los conceptos se cargan desde el riesgo vigente por GLOBAL.PERIODOS períodos (por defecto 2).
- **RN-112**: Si el riesgo vigente no tiene amparo básico a la fecha de mora (ENCONTRO = 'NO'), se marca el aviso como aumento (SNA_DSCRPCION_ESTDO = 'A') y se calcula el primer día del mes siguiente a la mora (mora + 31 días, menos el día del 
- **RN-113-A**: Mora anterior a la vigencia actual, con riesgo de recibos a la fecha de mora y primer día del mes siguiente dentro del riesgo vigente: modo mixto. Se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente, 1 períod
- **RN-113-B**: Mora anterior a la vigencia actual, con recibo a la fecha de mora y el mes siguiente fuera del riesgo vigente: todos los GLOBAL.PERIODOS períodos se toman de recibos desde la mora.
- **RN-114**: Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el primer día del mes siguiente dentro del riesgo vigente: se interpreta como retiro. Se fija GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S' y solo se cargan
- **RN-115**: Si la solicitud no tiene fila en RSGOS_VGNTES se informa que está retirada y se busca el riesgo de recibos a la fecha de mora (C_SRSGOS_RCBOS con MAX(RIR_FCHA_MDFCCION)).
- **RN-116-A**: Para una solicitud retirada con riesgo de recibos, la fecha de retiro es REN_FCHA_NVDAD de la novedad tipo '02' del amparo '01' para el certificado del recibo. Si no existe se informa error y se aborta (FORM_TRIGGER_FAILURE).
- **RN-116-B**: Cualquier otro error al consultar la fecha de retiro se informa con mensaje genérico de error y aborta (tipo 'e' minúscula, raise TRUE).
- **RN-117-A**: En el retiro, el número de períodos se calcula con TRAER_PERIODOS(FECHA_RETIRO). Se fijan GLOBAL.CAMBIO_FECHA = 'N' y GLOBAL.RETIRO = 'S'. Si NUM_PERIODOS = 1 se cargan los conceptos desde recibos con ese número de períodos a la f
- **RN-117-B**: Retiro con más de un período: los conceptos pasan a recuperación (RETIRADA = 'R', PERIODOS = 2, RIESGO_PERIODO_ANTERIOR_R) y se recorren los registros VSN. En cada uno VSN_PRDOS = 2 y VALOR_DESFASE = (VSN_VLOR_CNSTTDO / NUM_PERIOD
- **RN-118**: Si la solicitud no está en el seguro, debe existir en SLCTDES_ESTDIOS (unida a ARRNDTRIOS por número de solicitud). Si no se encuentra se informa error y se aborta.
- **RN-119**: Si la fecha de mora es menor al inicio del primer período calculado (DRV_FCHA_DSDE1) y no es modo mixto, la mora se ajusta al inicio del período. El IF queda dentro de IF GLOBAL.ADICIONALES = 'N'.
- **RN-120-A**: Cálculo del período 1 de cada concepto cargado desde el riesgo vigente: DRV_FCHA_DSDE1 = fecha desde, DRV_FCHA_HSTA1 = ADD_MONTHS(desde, P_PRDOS) - 1, DRV_DIAS1 = P_PRDOS * 30, DRV_VLOR1 = DRV_VLOR_CNSTTDO. El período 2 queda vací
- **RN-120-B**: Período 2 y acumulados cuando el concepto ya existe en el registro VSN (carga desde recibos, modo mixto): el valor mensual se promedia ponderando por períodos ((RAV_VLOR*P_PRDOS + DRV_VLOR_*·VSN_PRDOS) / (VSN_PRDOS + P_PRDOS)), VS
- **RN-125**: Si la mora es anterior a la vigencia actual, no hay recibo a la fecha de mora, el mes siguiente no está en el vigente y tampoco hay recibo en el mes siguiente, se informa que el seguro no estaba vigente en la mora (mensaje informa
- **RN-126-A**: Período 1 de un concepto desde el vigente: DRV_FCHA_DSDE1 = fecha, DRV_FCHA_HSTA1 = ADD_MONTHS(fecha, PRDOS) - 1, VSN_PRDOS = PRDOS, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * PRDOS, DRV_ASGRDO = RVL_VLOR. Si TAP_TPO_TSA = 'M' (tarifa 
- **RN-126-B**: Período 2 de un concepto desde recibos (modo mixto): DRV_VLOR_CNSTTDO se promedia ponderando por períodos, VSN_PRDOS se incrementa en PRDOS, VSN_VLOR_CNSTTDO suma RAV_VLOR * PRDOS, DRV_FCHA_DSDE2 = fecha, DRV_FCHA_HSTA2 = ADD_MONT
- **RN-127**: En el cambio de fecha de mora (modo actualización) el número de períodos no es GLOBAL.PERIODOS sino el calculado con TRAER_PERIODOS(mora) (Mantis 67825). El cálculo solo se hace si GLOBAL.ADICIONALES = 'N'. Antes se reinician GLOB
- **RN-128-A**: El máximo indemnizable es de 2 períodos. Si PERIODOS >= 2 y el día de la mora es distinto de 1 (siniestro fraccionado) se recortan los períodos de los conceptos VSN y se calcula el desfase; si no, con PERIODOS > 1 (mora día 1) se 
- **RN-128-B**: Siniestro fraccionado cuyo vencimiento a 2 meses cae en o después del día 15 del mes siguiente al actual (ADD_MONTHS(mora,2) >= 15 del mes de SYSDATE+1): se recorren los conceptos VSN. Con PERIODOS = 2 se deja 1 período de 30 días
- **RN-128-C**: Ajuste de acumulados en el recorte del siniestro fraccionado (ambas ramas): si SNA_DSCRPCION_ESTDO != 'A', VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * VSN_PRDOS y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO se reducen en DRV_VLOR_CNSTTDO * (PERIODOS
- **RN-128-D**: Siniestro fraccionado cuyo vencimiento a 2 meses es anterior al día 15 del mes siguiente (ELSE de la regla de cierre): se recorren los conceptos con VSN_PRDOS = 2. Sin aumento (SNA_DSCRPCION_ESTDO nulo o distinto de 'A'): DRV_FCHA
- **RN-128-E**: Siniestro no fraccionado (mora día 1) con PERIODOS > 2: se recortan a VSN_PRDOS = 2 por concepto. Con SNA_DSCRPCION_ESTDO nulo, VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO * 2 y AMS_/SNA_/SUM_SNA_VLOR_CNSTTDO suman DRV_ASGRDO * VSN_PRDOS 
- **RN-128-F**: Desfase del siniestro no fraccionado con PERIODOS > 2: VALOR_DESFASE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS), válido solo para el concepto '01' (para el resto 0 y AMS_VLOR_AVSDO se reinicia a 0 para el '01'). Para el concepto '0
- **RN-129**: Excepción hardcodeada: las solicitudes del rango configurado (CNF_SOLICITUD_EXCEPCION_DESDE a CNF_SOLICITUD_EXCEPCION_HASTA; en la forma 1900000 a 1930000) consultadas por un usuario con el rol configurado (CNF_ROL_EXCEPCION; en l
- **RN-130**: Desfase del concepto '01' en el siniestro fraccionado: si la mora es anterior al mismo día de hace dos meses, DVA_VLOR_DSFSE = DRV_VLOR_AVSDO * (PERIODOS - VSN_PRDOS - 1) y DVA_DIAS_DSFSE = ((PERIODOS - VSN_PRDOS) * 30) - 30; en o
- **RN-131**: Si en el siniestro fraccionado la mora es menor o igual al mismo día de hace dos meses, el período 1 se reubica a ese día de hace dos meses (DRV_FCHA_DSDE1). Con período 2 presente, DRV_FCHA_DSDE2 = DSDE1 + 1 mes, HSTA2 = DSDE2 + 
- **RN-132**: En el siniestro fraccionado con PERIODOS > 2, si el período contable (V_PRDO, formato MMYYYY, devuelto por TRAER_PERIODOS) es posterior al mes actual se recortan a 2 períodos; en otro caso se rechaza pidiendo consultar al administ
- **RN-133**: Año bisiesto (Mantis 42975, GGM 26/02/2016): si el fin del período 2 (DRV_FCHA_HSTA2) cae en febrero y F_ESBISIESTO devuelve 'S', se suma un día. Aparece en dos puntos de la rama del fraccionado sin cierre cercano (al calcular DSD
- **RN-134**: Se busca la fecha de aumento del valor asegurado en RSGOS_VGNTES_AMPRO del amparo '01' (RVA_FCHA_DSDE_ACTUAL). Cualquier error (incluido no encontrarla o varias filas) se informa y aborta.
- **RN-NEW-25**: Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea).
- **RN-NEW-26**: En fila nueva (RECORD_STATUS = 'INSERT') y GLOBAL.YA_GENERO = 'N', KEY-NEXT-ITEM de DRV_FCHA_AVISO invoca PR_BUSCAR_RSGOS_VGNTES (F10) y avanza. En otro caso solo avanza (NEXT_ITEM). El trigger contiene un segundo bloque BEGIN..EN
- **RN-NEW-31**: En fila nueva (RECORD_STATUS = 'INSERT') y YA_GENERO = 'N', al salir de la fecha de mora se ejecuta PR_BUSCAR_RSGOS_VGNTES con GLOBAL.SUMAR = 'N' (restaurado a 'S') y GLOBAL.CAMBIO_FECHA := 'N'.
- **RN-NEW-32**: En registro existente, si la fecha de mora cambió (ANT_FCHA_MRA != DVA_FCHA_MRA) se marca GLOBAL.CAMBIO_FECHA := 'S' y se ejecuta PR_BUSCAR_RSGOS_VGNTES_DIF_MRA con SUMAR = 'N' (restaurado a 'S').
- **RN-NEW-63**: Mora anterior a la vigencia actual, sin recibo a la fecha de mora y con el mes siguiente tampoco en el riesgo vigente: se busca recibo a la fecha del mes siguiente (FCHA_SIGUIENTE) y, si existe, se cargan GLOBAL.PERIODOS - 1 perío
- **RN-NEW-64**: Si ni la mora ni el mes siguiente están en riesgos vigentes o recibos, se toman póliza, clase y ramo del riesgo vigente (RVI_*) y se invoca BUSCA_ESTUDIO para verificar que la solicitud haya sido estudiada. El cursor C_SRSGOS_RCBO
- **RN-NEW-65**: Solicitud estudiada pero no ingresada al seguro: se marca GLOBAL.DIRECCION = 'S' (exige capturar la dirección del inmueble en el bloque DRC), se informa y se asignan póliza, clase y ramo desde SLCTDES_ESTDIOS (SES_*) a DVA y SNA. 
- **RN-NEW-66**: Al terminar la carga, si IBUSCA_POLIZA devolvió resultado (V_RESUL), se invoca UP_VLDAR_RGSTRO_SNSTRO. La llamada está fuera del IF GLOBAL.ADICIONALES = 'N', por lo que también se ejecuta con amparos adicionales.
- **RN-NEW-67**: Amparo básico del riesgo vigente: se lee RSGOS_VGNTES_AMPRO unido a AMPROS_PRDCTO con APR_TPO_AMPRO = 'B' y RVA_FCHA_DSDE_ACTUAL <= fecha de cálculo (con TRUNC). Se carga en memoria el amparo (AMS_CDGO_AMPRO, AMS_RAM_CDGO, DSP_APR
- **RN-NEW-68**: Valores por defecto del aviso y amparo cargados automáticamente desde el riesgo vigente: causa del siniestro SNA_CAUSA_SNSTRO = '01', fecha de aviso SNA_FCHA_AVSO = DRV_FCHA_AVISO y estado del amparo AMS_ESTDO = '02'.
- **RN-NEW-69**: Valores por concepto del riesgo vigente: se leen todos los conceptos de RSGOS_VGNTES_AVLOR del amparo básico ordenados por RVL_CNCPTO_VLOR (Mantis 25237, GGM 14/04/2014). Por cada concepto: VSN_PRDOS = P_PRDOS, DRV_ASGRDO = DRV_VL
- **RN-NEW-70**: Carga desde el riesgo de recibos (RIESGO_PERIODO_ANTERIOR): se toma el amparo básico (APR_TPO_AMPRO = 'B') del recibo y sus valores RSGOS_RCBOS_AVLOR por certificado. En modo mixto los valores del recibo se suman a lo ya cargado d
- **RN-NEW-71**: Variante de recuperación (RIESGO_PERIODO_ANTERIOR_R): el concepto asignado a VSN_CNCPTO_VLOR es VPR_VLOR_RCPRCION (concepto de recuperación asociado, vía join RSGOS_RCBOS_AVLOR con VLRES_PRDCTO por ramo y VPR_CDGO = RAV_CNCPTO_VLO
- **RN-NEW-72**: PR_VALIDA_CONCEPTO recalcula un solo concepto (VSN_CNCPTO_VLOR) del amparo ya digitado. Con riesgo vigente y mora >= inicio de vigencia, usa el vigente: GLOBAL.PERIODOS períodos si TAP_TPO_TSA = 'M', 1 período en otro caso. No act
- **RN-NEW-73**: PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y recibo a la fecha de mora: si el primer día del mes siguiente está en el vigente, con tarifa mensual (TAP_TPO_TSA = 'M') se cargan GLOBAL.PERIODOS - 1 períodos del vigent
- **RN-NEW-74**: PR_VALIDA_CONCEPTO con mora anterior a la vigencia actual y sin recibo a la fecha de mora: si el mes siguiente está en el vigente, con 'M' se cargan GLOBAL.PERIODOS - 1 períodos del vigente desde el mes siguiente y con otra tarifa
- **RN-NEW-75**: PR_VALIDA_CONCEPTO para solicitud sin riesgo vigente (posible retiro): si hay recibo a la fecha de mora se carga el concepto desde recibos con VSN_PRDOS períodos. No calcula retiro ni recuperación (diferencia con PR_BUSCAR_RSGOS_V
- **RN-NEW-76**: Cambio de mora con mora >= inicio de vigencia y riesgo vigente sin amparo básico a la fecha (ENCONTRO = 'NO'): el mes siguiente es ADD_MONTHS(mora,1) (si el día es 1 no se ajusta). Si hay recibo a la fecha de mora, NUM_PERIODOS = 
- **RN-NEW-77**: Cambio de mora con mora anterior a la vigencia actual: FCHA_SIGUIENTE = RVI_FCHA_DSDE_ACTUAL y los períodos se calculan con TRAER_PERIODOS sobre esa fecha, cargando el vigente. Si no hay amparo básico (ENCONTRO = 'NO') y hay recib
- **RN-NEW-78**: Cambio de mora de una solicitud sin riesgo vigente: si hay recibo a la fecha de mora se marca retirada = 'S' y se cargan PERIODOS (de TRAER_PERIODOS) períodos desde recibos; si no hay recibo se invoca BUSCA_ESTUDIO (variante que s
- **RN-NEW-79**: Variantes de los subprocedimientos en DIF_MRA: RIESGO_PERIODO_ANTERIOR usa la variable local RETIRADA; con 'N' suma al acumulado solo si AMS_CDGO_AMPRO ya es el mismo amparo y con 'S' (retiro) asigna el valor mensual sin multiplic
- **RN-NEW-80**: Número de períodos (TRAER_PERIODOS): meses de 30 días entre la mora y el último día del período contable vigente (PKG_SINIESTROS.FUN_CONSULTA_PERIODO(póliza, clase, ramo), formato MMYYYY): DIAS = FU_RESTA_MES30(último día del perí
- **RN-NEW-81**: Si falla la consulta del período contable en TRAER_PERIODOS se informa error con el texto de SQLERRM y se aborta.
- **RN-NEW-82**: UP_VLDAR_RGSTRO_SNSTRO, solo para pólizas individuales (TIPO_POLIZA = 'I'): consulta la póliza vigente en SIMON a la fecha de mora (SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR) y lee inicio y fin de vigencia de POLIZAS_SI
- **RN-NEW-83**: UP_VLDAR_RGSTRO_SNSTRO recorta el siniestro a un solo período (mes de la mora) cuando la mora es posterior al inicio de vigencia de la póliza individual y la fecha hasta del período 1 supera VIGENCIA_FINAL: GLOBAL.VLDO = 'S', y po
- **RN-NEW-88**: Despues de las restricciones de tipo de poliza, el WHEN-VALIDATE-ITEM de VSN_CNCPTO_VLOR describe el concepto (PR_DESCRIBE_CONCEPTO). Si GLOBAL.GENERA = 'N' (captura manual) ejecuta ademas PR_BUSCA_CONCEPTO_SNSTRO y PR_VALIDA_CONC

## Paso 3: `PRC_ORQ_VALIDAR_CABECERA_ALTA`

Alta: cabecera, poliza, causa, direccion y desocupacion, sin escribir.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_VALIDAR_CABECERA_ALTA` |  |  |  |
| `PRC_ORQ_CONSULTAR_CABECERA` | RN-NEW-19 | 3005 C_ERR_PERSISTENCIA_GENERICA |  |
| `PRC_CARGAR_ARRENDATARIO_PRINCIPAL` | RN-073, RN-014, RN-NEW-01 | 1003 C_ERR_SOLICITUD_NO_ESTUDIADA |  |
| `PRC_CARGAR_POLIZA_SOLICITUD` | RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17 | 1007 C_ERR_ARRENDATARIO_NO_EXISTE |  |
| `PRC_CARGAR_DATOS_POLIZA` | RN-015 | 1004 C_ERR_POLIZA_OTRA_SUCURSAL |  |
| `PRC_RECONCILIAR_POLIZA_CESION` | RN-NEW-27, RN-NEW-28 |  |  |
| `PRC_VALIDAR_SOLICITUD` | RN-011, RN-012 | 1002 C_ERR_SOLICITUD_INVALIDA; 1102 C_ERR_SINIESTRO_YA_EXISTE |  |
| `PRC_VALIDAR_POLIZA_INDIVIDUAL` | RN-016, RN-017, RN-NEW-15 | 1005 C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE; 1006 C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO; 2001 C_ERR_DEP_PAGO_POLIZA |  |
| `PRC_VALIDAR_POLIZA_NO_PROVISORIA` | RN-028-A, RN-028-B, RN-NEW-29 | 1008 C_ERR_POLIZA_PROVISORIA; 1009 C_ERR_POLIZA_ANULADA; 2002 C_ERR_DEP_POLIZA_PROVISORIA |  |
| `PRC_CARGAR_MARCAS_DESEMPLEO` | RN-018, RN-019, RN-020-A, RN-020-B | 5004 C_NTF_POLIZA_DESEMPLEO; 5005 C_NTF_PERIODO_CARENCIA |  |
| `PRC_CARGAR_CAMBIOS_ARRENDATARIOS` | RN-074, RN-NEW-18 | 5002 C_NTF_CAMBIO_ARRENDATARIOS; 5003 C_NTF_CONTRATO_REVISADO |  |
| `PRC_VERIFICAR_ESTUDIO_CABECERA` | RN-NEW-25 | 5019 C_NTF_SOLICITUD_SIN_ESTUDIO |  |
| `PRC_MAPEAR_EXCEPCION` |  |  |  |
| `PRC_MAPEAR_PK_DUPLICADA` | RN-254-A, RN-254-B, RN-254-C, RN-256-A | 1111 C_ERR_REGISTRO_DUPLICADO |  |
| `PRC_MAPEAR_FK_AVISO_HIJOS_1` | RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E | 1112 C_ERR_BORRADO_CON_HIJOS |  |
| `PRC_MAPEAR_FK_AVISO_HIJOS_2` | RN-252-F, RN-252-G, RN-250 | 1112 C_ERR_BORRADO_CON_HIJOS; 1113 C_ERR_RAMO_NO_EXISTE |  |
| `PRC_MAPEAR_FK_AMPARO_HIJOS` | RN-107-A, RN-107-B, RN-107-C, RN-107-D | 1112 C_ERR_BORRADO_CON_HIJOS |  |
| `PRC_MAPEAR_ERROR_USUARIO_BD` | RN-256-B | 1114 C_ERR_ERROR_BD_USUARIO |  |
| `PRC_VALIDAR_CAUSA` | RN-034, RN-262-A, RN-262-B, RN-NEW-03 | 1032 C_ERR_CAUSA_NO_EXISTE; 5010 C_NTF_CAUSA_NO_EXISTE |  |
| `PRC_VALIDAR_DIRECCION_INMUEBLE` | RN-236 | 1033 C_ERR_DIRECCION_INMUEBLE |  |
| `PRC_VALIDAR_COHERENCIA_FECHAS` | RN-146, RN-140, RN-141 | 1016 C_ERR_DIA_MORA_DIFERENTE_VIGENCIA; 1017 C_ERR_FECHA_AVISO_DIFERENTE; 3003 C_ERR_CONSULTA_POLIZA |  |
| `PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO` | RN-037-A, RN-037-B |  |  |

Reglas del paso:

- **RN-011**: Al salir de DVA_NMRO_SLCTUD la solicitud debe ser válida según FU_VALIDA_SOLICITUD; si no, se informa y se aborta (raise TRUE).
- **RN-012**: Si la deuda '01' existente ya tiene un aviso con la misma solicitud y fecha de mora, la solicitud es inválida (P_VALIDA := FALSE). El mensaje es 'E' con FALSE, no levanta excepción por sí mismo; el rechazo lo produce el retorno FA
- **RN-014**: La solicitud debe haber sido estudiada: si IBUSCA_ARRENDATARIO no devuelve arrendatario, PRS_*1 queda NULL, P_VALIDA := FALSE y se informa con 'E' y FALSE (no levanta por sí mismo).
- **RN-015**: La póliza resuelta debe pertenecer a la sucursal y compañía de los parámetros de la forma. Además de validar, la lectura de PLZAS carga TIPO_POLIZA, VIGENCIA_FINAL (POL_FCHA_HSTA_INCIAL), VIGENCIA_INICIAL (POL_FCHA_DSDE_ACTUAL), S
- **RN-016**: Póliza individual ('I') cuya vigencia actual termina en o antes de la fecha de mora no admite siniestros (raise TRUE). La rama previa ESTADO NOT IN ('V','P') quedó en NULL con el mensaje comentado, por lo que el estado de la póliz
- **RN-017**: Póliza individual con póliza SIMON no nula: PKG_OPERACION.FUN_VALIDA_PAGO_PLZA debe devolver distinto de 'N' (primas pagadas); con 'N' se bloquea (raise TRUE). Con SNA_POLIZA_SIMON nula no se valida. Código del paquete no visible.
- **RN-018**: Póliza de desempleo vigente (GGM 29/01/2018): marca POLIZA_DESEMPLEO = 'SI' y MARCA_POLIZA = 'D' e informa (no bloquea). MARCA_POLIZA se copia a SNA_MARCA_POLIZA en el alta.
- **RN-019**: Período de carencia: marca PRDO_CARENCIA = 'SI' e informa (no bloquea).
- **RN-020-A**: Marca 23788 (MABO 21/03/2019): el arrendatario de referencia es el de tipo 'P'; si no existe se usa el de tipo 'I'; si tampoco existe (cualquier excepción) tipo y número quedan NULL. POLDESEMPLEO se reinicia a NULL al inicio.
- **RN-020-B**: Con arrendatario hallado se consulta PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo con la compañía, la sección y el ramo de desempleo de la configuración (CNF_DESEMPLEO_COMPANIA, CNF_DESEMPLEO_SECCION y CNF_DESEMPLEO_RAMO; la forma lo
- **RN-028-A**: Si hay póliza SIMON, F_POLIZA_PROVISORIA(3,37,486,...) no debe devolver 'S': la póliza provisoria no admite siniestro (raise TRUE). Constantes 3/37/486 embebidas. F_POLIZA_PROVISORIA llama SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_P
- **RN-028-B**: Si hay póliza SIMON, la marca V_ANUPOL devuelta por F_POLIZA_PROVISORIA no debe ser 'S': la póliza anulada no admite siniestro (raise TRUE).
- **RN-034**: La causa del siniestro toma el valor por defecto '01' si viene nula.
- **RN-037-A**: Póliza de desempleo (GGM 29/01/2018): SNA_MARCA_POLIZA copia :MARCA_POLIZA. Se consulta la fecha del último siniestro de desempleo de la solicitud.
- **RN-037-B**: SNA_MARCA_OPERA_SNSTRO = 'S' solo si la póliza es de desempleo, el período de carencia es 'SI' y no hay siniestro de desempleo previo o han pasado más de 6 meses (redondeados) entre la fecha de aviso y el previo. En cualquier otro
- **RN-073**: Al recuperar una fila DVA, si IBUSCA_ARRENDATARIO no encuentra arrendatario se informa que la solicitud no ha sido estudiada y se aborta la carga (raise TRUE).
- **RN-074**: Si la solicitud tiene filas en RSGOS_SGMNTO se informa que hubo cambios de arrendatarios en el módulo de operación (MANTIS 50163). Mensaje informativo, no bloquea. Se invoca desde POST-QUERY de DVA (F2) y WHEN-VALIDATE-ITEM de DVA
- **RN-107-A**: Al borrar un amparo (ORA-02292 con codigo de forma 40510) la FK VSN_AMS_FK impide el borrado si existen valores siniestros hijos. Mensaje con raise TRUE.
- **RN-107-B**: Al borrar un amparo (ORA-02292, codigo 40510) la FK VPE_AMS_FK impide el borrado si existen valores pagos efectuados. El mensaje conserva un espacio final.
- **RN-107-C**: Al borrar un amparo (ORA-02292, codigo 40510) la FK VLD_AMS_FK impide el borrado si existen valores deudas. El mensaje conserva un espacio final.
- **RN-107-D**: Al borrar un amparo (ORA-02292, codigo 40510) la FK VAJ_AMS_FK impide el borrado si existen valores ajustados. El mensaje conserva un espacio final.
- **RN-140**: En pólizas SIMON el día de la fecha de mora debe coincidir con el día de inicio de vigencia inicial de la póliza (POL_FCHA_DSDE_INCIAL). Como el mensaje se levanta con TRUE, el CLEAR_FORM posterior es inalcanzable.
- **RN-141**: Cualquier error al consultar la póliza (incluido NO_DATA_FOUND) detiene el guardado con FORM_TRIGGER_FAILURE.
- **RN-146**: La fecha de aviso del siniestro (SNA_FCHA_AVSO) debe coincidir con la fecha de aviso digitada (DRV_FCHA_AVISO). Si es válida se ejecuta POST.
- **RN-236**: Si GLOBAL.DIRECCION = 'S' (solicitud sin seguro y estudiada), la dirección del inmueble de DRC es obligatoria.
- **RN-250**: ORA-02291 con la constraint SNA_RMO_FK: el ramo del aviso no existe.
- **RN-252-A**: ORA-02292 (hijo encontrado, err_code 40510) con SAL_SNA_FK: no se borra el aviso si hay siniestros Altra.
- **RN-252-B**: ORA-02292 con PES_SNA_FK: no se borra el aviso si hay pagos efectuados.
- **RN-252-C**: ORA-02292 con OBS_SNA_FK: no se borra el aviso si hay objeciones.
- **RN-252-D**: ORA-02292 con LQS_SNA_FK: no se borra el aviso si hay liquidaciones.
- **RN-252-E**: ORA-02292 con CND_SNA_FK: no se borra el aviso si hay contratos por devolver.
- **RN-252-F**: ORA-02292 con AMS_SNA_FK: no se borra el aviso si hay amparos.
- **RN-252-G**: ORA-02292 con AJS_SNA_FK: no se borra el aviso si hay ajustes.
- **RN-254-A**: ORA-00001 con SNA_PK: aviso duplicado para el mismo siniestro y ramo.
- **RN-254-B**: ORA-00001 con AMS_PK: amparo duplicado (el bloque de AMS lo atiende la llamada de F9).
- **RN-254-C**: ORA-00001 con VSN_PK: además de mostrar el mensaje, pone :V_ERROR := 'S'. Antes de clasificar, la rutina deja :V_ERROR := 'N'.
- **RN-256-A**: ORA-00001 con una llave primaria distinta de las cuatro conocidas, o ORA-02290 (check): se muestra el texto del servidor con message(). La función retorna TRUE.
- **RN-256-B**: Errores definidos por el usuario ORA-20000 a ORA-20999: se muestra 'Error: ' más el primer error del servidor y la función retorna TRUE.
- **RN-262-A**: Validación de ítem de la causa: llama a CGFK$CHK_SNA_SNA_CAS_FK(TRUE). Si la causa no existe para el ramo solo informa (I, FALSE) y no bloquea; cualquier otra excepción va a CGTE$OTHER_EXCEPTIONS.
- **RN-262-B**: La rutina de FK del generador busca la causa por código y ramo en CAUSAS_SNSTRO y llena DSP_CAS_DSCRPCION; si no la encuentra bloquea (E, TRUE). Un NO_DATA_FOUND nunca sale de esta rutina porque ya se maneja con el cursor.
- **RN-NEW-01**: Con arrendatario encontrado, POST-QUERY de DVA carga PRS_TPO_IDNTFCCION1, PRS_NMRO_IDNTFCCION1 y PRS_NMBRE1 con el arrendatario principal. Código fuente de IBUSCA_ARRENDATARIO no visible.
- **RN-NEW-02**: Tras encontrar el arrendatario se invoca IBUSCA_POLIZA; si resuelve, PRS_* recibe la persona titular de la póliza; si no, PRS_* queda NULL. Los valores P_NMRO_PLZA, P_CLSE_PLZA, P_RAM_CDGO y V_POLIZA_SIMON recibidos no se usan des
- **RN-NEW-03**: POST-QUERY de SNA consulta la causa del siniestro (CAUSAS_SNSTRO por causa y ramo) para DSP_CAS_DSCRPCION; si no existe solo emite un mensaje message() en inglés y no aborta.
- **RN-NEW-14**: Con solicitud válida y arrendatario hallado, se llama IBUSCA_POLIZA para resolver póliza, clase, ramo y póliza SIMON. Si P_VALIDA ya es FALSE no se ejecutan los pasos de arrendatario ni póliza.
- **RN-NEW-15**: Cualquier excepción al consultar el pago de la póliza individual se convierte en error bloqueante (raise TRUE).
- **RN-NEW-16**: Si IBUSCA_POLIZA resolvió, FU_VALIDA_SOLICITUD asigna PRS_* con la persona de la póliza y la póliza, clase y ramo a DVA_* y SNA_*.
- **RN-NEW-17**: Si IBUSCA_POLIZA no resolvió, la póliza se obtiene de SLCTDES_ESTDIOS por la solicitud, con la clase de póliza y el ramo de la configuración (CNF_CLASE_POLIZA y CNF_RAMO; la forma los tenía embebidos como '00' y '12') y la persona
- **RN-NEW-18**: FU_VALIDA_SOLICITUD retorna P_VALIDA; WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD cuenta DTLLE_DCMNTOS_SNSTRO de la solicitud y, si hay filas, informa que el contrato ya fue revisado y aprobado (tipo 'I', no bloquea).
- **RN-NEW-19**: Cualquier excepción no controlada en WHEN-VALIDATE-ITEM de DVA_NMRO_SLCTUD se informa con el texto de SQLERRM y se aborta (raise TRUE).
- **RN-NEW-25**: Al validar SNA_FCHA_AVSO, si SNA_NMRO_PLZA es nulo se toman póliza, clase y ramo de SLCTDES_ESTDIOS por la solicitud y se copian a DVA_*; sin fila se informa que la solicitud no existe (tipo 'E', FALSE, no bloquea).
- **RN-NEW-27**: Reconciliación de póliza tras cesión (SPPC 19/01/2008): si la póliza de RSGOS_VGNTES por solicitud difiere de DVA_NMRO_PLZA se reemplazan DVA_NMRO_PLZA y SNA_NMRO_PLZA por la de RSGOS_VGNTES. El SELECT INTO sin filtro adicional pu
- **RN-NEW-28**: Se obtiene SNA_POLIZA_SIMON desde PLZAS por el número de póliza resuelto (V_POLIZA); sin fila no hace nada.
- **RN-NEW-29**: Error al consultar si la póliza es provisoria se convierte en error bloqueante.

## Paso 4: `PRC_ORQ_VALIDAR_FECHAS_ALTA`

Alta: fechas y VERIFICAR_SIN_ANTERIOR (doble reporte) antes de escribir.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_VALIDAR_FECHAS_ALTA` | RN-NEW-20 |  |  |
| `PRC_ORQ_CONSULTAR_FECHAS` |  |  |  |
| `PRC_VALIDAR_FECHA_AVISO` | RN-021 | 1010 C_ERR_FECHA_AVISO_FUTURA |  |
| `PRC_CALCULAR_RANGO_COBRO` | RN-NEW-23, RN-NEW-24 |  |  |
| `PRC_CARGAR_FECHA_PAGO` | RN-NEW-22, RN-030, RN-NEW-06 | 1015 C_ERR_FECHA_PAGO_NO_ENCONTRADA |  |
| `PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL` | RN-029-A, RN-029-B | 1011 C_ERR_FECHA_VIGENCIA_INDIVIDUAL |  |
| `PRC_CARGAR_AVISO_OBJETADO` | RN-NEW-21 | 5006 C_NTF_OBJETADO_EXISTENTE |  |
| `PRC_VALIDAR_RANGO_FECHA_MORA` | RN-022, RN-023, RN-024 | 1012 C_ERR_MORA_MUY_ANTIGUA; 1013 C_ERR_MORA_MAYOR_AVISO; 1014 C_ERR_MORA_ANTERIOR_INGRESO |  |
| `PRC_VALIDAR_MORA_UNICA` | RN-025, RN-026 | 1102 C_ERR_SINIESTRO_YA_EXISTE; 1103 C_ERR_MORA_MAS_RECIENTE |  |
| `PRC_VALIDAR_PAGO_ANTERIOR` | RN-027-A, RN-027-B | 1104 C_ERR_RANGO_YA_PAGADO |  |
| `PRC_VERIFICAR_MISMA_MORA` | RN-NEW-33, RN-NEW-34 | 1026 C_ERR_RECUPERACION_EN_CERO; 5007 C_NTF_MISMA_MORA |  |
| `PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR` | RN-NEW-35 | 1101 C_ERR_SINIESTRO_DOBLE |  |
| `PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO` | RN-NEW-36 | 1101 C_ERR_SINIESTRO_DOBLE |  |
| `PRC_RECHAZAR_DOBLE_REPORTE` | RN-031 | 1101 C_ERR_SINIESTRO_DOBLE |  |
| `PRC_VALIDAR_FECHA_DESDE_LIQUIDACION` | RN-147 | 1018 C_ERR_FECHA_DESDE_LIQUIDACION |  |

Reglas del paso:

- **RN-021**: La fecha de aviso no puede ser futura. El mensaje es 'E' con FALSE: informa pero no bloquea.
- **RN-022**: La fecha de mora no puede ser anterior a SYSDATE - 180 días (el mensaje dice 6 meses). Raise TRUE.
- **RN-023**: La fecha de mora no puede ser posterior a la fecha de aviso (raise TRUE). Si no lo es, se invoca VERIFICAR_SIN_ANTERIOR. Cualquier excepción del trigger se informa con SQLERRM y aborta.
- **RN-024**: La fecha de mora no puede ser anterior a la fecha de ingreso al seguro (Mantis 5151, GGM 20/02/2012). FUN_FCHA_INGRSO se invoca con solicitud, :SNA.SNA_NMRO_PLZA, :DVA_CLSE_PLZA, :PARAMETER.P_CODIGO_RAMO y amparo '01'. Código de F
- **RN-025**: No puede existir ya un aviso con la misma solicitud y fecha de mora (raise TRUE).
- **RN-026**: SPPC 31/10/2023: la fecha de mora debe ser posterior a la del último siniestro de la solicitud con amparo básico '01' (join AVSOS_SNSTROS y AMPROS_SNSTROS). Si no, informa con FALSE y ejecuta EXIT_FORM(NO_COMMIT,FULL_ROLLBACK).
- **RN-027-A**: El rango de la fecha de mora no puede estar ya pagado por un siniestro anterior: PR_VALIDA_PAGO_ANTERIOR = 'S' bloquea (raise TRUE) y CLEAR_FORM(no_commit, full_rollback), que no levanta excepción.
- **RN-027-B**: PR_VALIDA_PAGO_ANTERIOR recorre liquidaciones con estado '03' de la solicitud con fecha de mora anterior a la dada y origen de valor no en ('V','E','N','A','R'), ordenadas por LQT_FCHA_DSDE. Si la fecha cae en el rango [DSDE,HSTA]
- **RN-029-A**: Póliza individual (TIPO_POLIZA = 'I'), pagos anticipados (GGM 05/12/2012): el mes de DVA_FCHA_HSTA no puede coincidir con el mes de fin de vigencia (raise TRUE). TIPO_POLIZA y VIGENCIA_FINAL solo se cargan en FU_VALIDA_SOLICITUD (
- **RN-029-B**: Póliza individual: si el mes de DVA_FCHA_HSTA no coincide con el de fin de vigencia, DVA_FCHA_HSTA no puede ser anterior a VIGENCIA_FINAL (raise TRUE).
- **RN-030**: Si SNA_FCHA_PGO queda nula tras FUN_FCHA_PAGO se limpian DRV_FCHA_AVISO, DVA_FCHA_MRA, SNA_FCHA_PGO y SNA_PRDO y se aborta (raise TRUE). El texto del mensaje concatena SQLERRM.
- **RN-031**: Antes de insertar un aviso SNA fuera de modo QUERY se rechaza el siniestro doblemente reportado (SNSTRO_DOBLE='S').
- **RN-147**: Mantis 68851 (GGM 19/10/2018): si el siniestro tiene conceptos con VPR_ESTDO_CNTA='S', GLOBAL.VLDO='N' y la póliza es individual, MIN(LQT_FCHA_DSDE) de la liquidación debe ser igual a la fecha de mora. NO_DATA_FOUND deja V_FECHA_D
- **RN-NEW-06**: POST-QUERY de SNA recalcula en cada fila SNA_FCHA_PGO y SNA_PRDO con PKG_SINIESTROS.FUN_FCHA_PAGO (impacto de rendimiento). Un error de la función se informa y aborta; si la fecha queda nula también se aborta. Ambos mensajes con t
- **RN-NEW-20**: Al validar la fecha de aviso, si el estado del formulario no es QUERY se invoca VERIFICAR_SIN_ANTERIOR con la solicitud y la fecha de mora.
- **RN-NEW-21**: Al pasar de DRV_FCHA_AVISO, si existe un siniestro de la solicitud en estado objetado ('09') con pago objetado ('03'), se informa la fecha de aviso máxima. Mensaje 'I', no bloquea.
- **RN-NEW-22**: Fecha de pago y período (pagos anticipados, GGM 13/03/2012): SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(póliza, clase, ramo, OUT PRDO) y SNA_PRDO := PRDO. Una excepción de la función se informa y aborta (tipo 'e', raise TRUE). L
- **RN-NEW-23**: Con GLOBAL.ADICIONALES = 'N' se calcula el rango de cobro: DVA_FCHA_HSTA = último día del mes de la fecha de aviso; DVA_FCHA_DSDE = primer día del mes anterior (HSTA - 31 días, retrocediendo al día 1). Si DVA_FCHA_MRA es nula se p
- **RN-NEW-24**: Con GLOBAL.ADICIONALES distinto de 'N' (amparos adicionales) la fecha de mora es la fecha de aviso, el primer registro SNA recibe SNA_FCHA_AVSO = DRV_FCHA_AVISO y el cursor salta a AMS_CDGO_AMPRO.
- **RN-NEW-33**: VERIFICAR_SIN_ANTERIOR reinicia SNSTRO_DOBLE a 'N' y, si ya existe un aviso con la misma fecha de mora (trunc), informa que existe un siniestro con la misma fecha de mora cuando el concepto VSN_CNCPTO_VLOR no es de recuperación (V
- **RN-NEW-34**: Un concepto distinto de siniestro (VPR_ESTDO_CNTA != 'S', recuperación) no puede ingresarse con valor avisado en cero (raise TRUE).
- **RN-NEW-35**: Doble reporte con el mes anterior: si existe un aviso de la solicitud con fecha de mora igual a ADD_MONTHS(mora,-1) y estado no en ('04','06'), y el máximo de períodos de sus valores del amparo '01' con VPR_TPO_VLOR = 'S' es mayor
- **RN-NEW-36**: Solicitud 4093604 (GGM 13/03/2009): doble reporte por liquidaciones pagadas. Si existe una liquidación con estado '03' de otra fecha de mora (LQT_FCHA_MRA != FECHA_MORA), con valor de concepto de siniestro ('S'), origen no en ('N'

## Paso 5: `PRC_ORQ_VALIDAR_CONCEPTOS`

Valida y calcula cada concepto del amparo, la edicion directa de registrados, el desfase y los acumulados; despues rechaza el alta con avisado y constituido en cero (RN-032).

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_VALIDAR_CONCEPTOS` |  |  |  |
| `PRC_VALIDAR_CONCEPTO_PRODUCTO` | RN-121, RN-NEW-90, RN-122 | 1022 C_ERR_CONCEPTO_NO_EXISTE |  |
| `PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA` | RN-083, RN-084 | 1024 C_ERR_RECUPERACION_POLIZA_NO_SIMON; 1025 C_ERR_RECUPERACION_DESEMPLEO |  |
| `PRC_VALIDAR_CONCEPTO_NO_REGISTRADO` | RN-123 | 1023 C_ERR_CONCEPTO_YA_REGISTRADO |  |
| `PRC_VALIDAR_FECHAS_CONCEPTO` | RN-088, RN-089, RN-090, RN-091-A, RN-091-B | 1027 C_ERR_FECHA_DESDE_CONCEPTO; 1028 C_ERR_FECHA_HASTA_CONCEPTO |  |
| `PRC_VALIDAR_PERIODOS_CONCEPTO` | RN-NEW-103, RN-086 | 1030 C_ERR_PERIODOS_INVALIDOS; 5014 C_NTF_CAMBIO_PERIODOS_RETIRO |  |
| `PRC_VALIDAR_RECUPERACION_MENSUAL_BASE` | RN-172 | 1029 C_ERR_SIN_RECUPERACION_MENSUAL |  |
| `PRC_CALCULAR_TOTALES_CONCEPTO` | RN-085, RN-092-A, RN-092-B, RN-171 |  |  |
| `PRC_CALCULAR_ACUMULADOS_CONCEPTOS` | RN-NEW-89 |  |  |
| `PRC_MARCAR_AVISO_AUMENTO` | RN-036 |  |  |
| `PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO` |  |  |  |
| `PRC_ARMAR_ENTRADA_LIQUIDACION` |  |  |  |
| `PRC_VALIDAR_DESFASE_MANUAL` | RN-078-A, RN-076, RN-077 | 1037 C_ERR_SIN_VALOR_AVISADO_BASICO |  |
| `PRC_CALCULAR_ACUMULADOS_DESFASE` | RN-NEW-84 |  |  |
| `PRC_VALIDAR_VALORES_AVISO` | RN-032 | 1031 C_ERR_VALORES_EN_CERO |  |
| `PRC_VALIDAR_CONCEPTOS_MINIMOS` | RN-NEW-104 | 1036 C_ERR_SIN_CONCEPTOS |  |

Reglas del paso:

- **RN-032**: No se crea un aviso cuando el valor avisado y el constituido son ambos cero.
- **RN-036**: Marca de aumento de valor asegurado: SNA_DSCRPCION_ESTDO se pone 'A' si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos entre sí y distintos de cero; si no, queda NULL.
- **RN-076**: Al validar los dias de desfase se calcula el valor de desfase como (DVA_DIAS_DSFSE/30) por la suma del valor asegurado del canon ('01') y de la cuota ('02'), obtenidos con F_VALORES_ASEGURADOS (amparo '01'). El nombre dice dias pe
- **RN-077**: Solo si el registro DVA esta CHANGED y los dias de desfase cambiaron respecto del valor previo (ANT_DIAS_DSFSE, guardado en PRE-TEXT-ITEM) se recalculan los conceptos de recuperacion llamando CALCULAR_DESFASE.
- **RN-078-A**: Para registrar manualmente el valor de recuperacion (cambio de DVA_VLOR_DSFSE en registro CHANGED) el siniestro debe tener valor avisado del amparo basico en RSGOS_VGNTES_AVLOR (concepto '01', amparo '01', ramo del aviso). Si no e
- **RN-083**: Al validar el concepto VSN, si la poliza no es SIMON (cuenta de PLZAS con NVL(POL_POLIZA_SIMON,0) = 0 devuelve 0 filas) y el concepto es de recuperacion (VPR_ESTDO_CNTA = 'R'), se rechaza. Nota (gotcha 2): EXISTE solo se asigna de
- **RN-084**: Poliza de desempleo (MARCA_POLIZA = 'D') no admite conceptos de recuperacion. EXISTE se asigna solo cuando EXISTE_P = 0, por lo que en la practica el bloqueo aplica unicamente a polizas sin SIMON; si EXISTE queda NULL el chequeo n
- **RN-085**: Al validar VSN_PRDOS, si el concepto es distinto de '01' los totales son valor mensual por periodos (VSN_VLOR_AVSDO = DRV_VLOR_AVSDO x VSN_PRDOS y VSN_VLOR_CNSTTDO = DRV_VLOR_CNSTTDO x VSN_PRDOS). AMS, SNA y DVA (SUM_SNA) se ajust
- **RN-086**: El canon ('01') normalmente se paga en 2 periodos. Cambiar los periodos a un valor distinto de 2 y de 0 sin cambio de fecha de mora (CAMBIO_FECHA = 'N') solo informa: con RETIRO = 'S' y SNA_DSCRPCION_ESTDO NULL muestra mensaje inf
- **RN-088**: Para conceptos cuyo estado de cuenta es 'S' (VLRES_PRDCTO.VPR_ESTDO_CNTA), VSN_FCHA_DSDE debe ser igual a la fecha de mora.
- **RN-089**: Para los demas conceptos (estado de cuenta distinto de 'S'), VSN_FCHA_DSDE no puede ser futura.
- **RN-090**: Conceptos con estado de cuenta 'S': VSN_FCHA_HSTA no puede superar la fecha de mora mas los periodos menos un dia.
- **RN-091-A**: Otros conceptos: VSN_FCHA_HSTA no puede ser futura.
- **RN-091-B**: En todos los conceptos, VSN_FCHA_HSTA no puede ser menor que VSN_FCHA_DSDE.
- **RN-092-A**: En PRE-INSERT, si el concepto es de recuperacion (VPR_TPO_VLOR = 'R') y existe en VLRES_PRDCTO como concepto base (VPR_VLOR_BSE = :VSN_CNCPTO_VLOR), el valor constituido pasa a ser VSN_VLOR_AVSDO / VSN_PRDOS para que el cierre sum
- **RN-092-B**: En PRE-UPDATE, con aviso de aumento (SNA_DSCRPCION_ESTDO = 'A') el aumento se borra y queda solo el valor inicial: tanto el constituido como el avisado totales pasan a ser el valor mensual avisado por los periodos.
- **RN-121**: El concepto digitado debe existir en VLRES_PRDCTO para el ramo. Si existe, se cargan su descripción (DSP_DSCRPCION), VPR_VLOR_BSE y VPR_TPO_VLOR. Si no existe se informa error y se aborta. Cualquier otra excepción se delega en CGT
- **RN-122**: Los conceptos de siniestro (VPR_TPO_VLOR = 'S') no permiten editar DRV_VLOR_AVSDO ni DRV_VLOR_CNSTTDO (NAVIGABLE, ENABLED y UPDATEABLE en FALSE). Los demás tipos ('R' recuperación, 'D' deducible) los habilitan.
- **RN-123**: Un concepto de un amparo no puede estar registrado en otro aviso de la misma solicitud y fecha de mora. Se recorren los avisos con SNA_NMRO_ITEM = DVA_NMRO_SLCTUD, SNA_FCHA_SNSTRO = DVA_FCHA_MRA y SNA_ESTDO_SNSTRO NOT IN ('03','04
- **RN-171**: Conceptos de recuperacion (VPR_TPO_VLOR = 'R'): el valor constituido es el avisado dividido por los periodos. En PRE-UPDATE se aplica siempre que el tipo sea 'R'; en PRE-INSERT solo si el concepto existe como VPR_VLOR_BSE (R-G5-03
- **RN-172**: Un concepto de siniestro (VPR_TPO_VLOR = 'S') cuyo valor avisado mensual supera al constituido, en aviso normal (SNA_DSCRPCION_ESTDO NULL), exige que tenga concepto de recuperacion mensual base (VPR_VLOR_BSE). Si no lo tiene, abor
- **RN-NEW-103**: Los períodos de un concepto de valor (VSN_PRDOS) deben ser mayores que cero. La forma divide por VSN_PRDOS en POST-INSERT, POST-UPDATE, PRE-UPDATE y PRE-INSERT sin proteger el cero y falla con ORA-01476 (ver R-G5-036 y R-G5-039). 
- **RN-NEW-104**: Un siniestro debe tener al menos un concepto de valor. En la forma, VALIDAR_DEUDA devuelve 'S' cuando no hay filas en VLRES_SNSTROS del siniestro y el mensaje 'No puede borrar todos los conceptos del siniestro. Verifique' (GGM 15/
- **RN-NEW-84**: Tras el upsert de RE01 se ajustan los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO: si ANT_DIAS_DSFSE = 0 se suma DVA_VLOR_DSFSE; si no, solo cuando el valor de desfase cambió (ANT_VLOR_DSFSE distinto de DVA_VLOR
- **RN-NEW-89**: En captura manual (GLOBAL.GENERA = 'N') al validar el concepto se actualizan los acumulados: SVE_VSN_VLOR_AVSDO pasa a 0 y AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO y AMS_VLOR_AVSDO se ajustan restando el valor prev
- **RN-NEW-90**: La LOV CGFK$VSN_CNCPTO_VLOR lista los conceptos permitidos por ramo y amparo (VLRES_AMPRO_PRDCTO con VLRES_PRDCTO), excluye el concepto igual a su concepto base (vpr_cdgo <> vpr_vlor_base) y filtra por estado de cuenta: con TOOLBA

## Paso 6: `PRC_ORQ_VALIDAR_MODIFICACION`

Modificacion: carga el aviso, impide cambiar poliza y ramo, detecta cambio de mora y valida conceptos.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_VALIDAR_MODIFICACION` |  |  |  |
| `PRC_CARGAR_AVISO_EXISTENTE` | RN-232, RN-NEW-30 | 1201 C_ERR_SINIESTRO_NO_EXISTE |  |

Reglas del paso:

- **RN-232**: El siniestro debe existir en AVSOS_SNSTROS por solicitud, siniestro, póliza y ramo (no filtra por fecha de mora).
- **RN-NEW-30**: PRE-TEXT-ITEM de DVA_FCHA_MRA guarda el valor previo de la fecha de mora en ANT_FCHA_MRA, usado después para detectar cambio de fecha.

## Paso 7: `PRC_ORQ_VALIDAR_AMPARO_ADICIONAL`

Amparo adicional 04 o 05: requisitos del aviso y la deuda, validacion del amparo y de sus conceptos manuales; no toca mora ni deuda.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_VALIDAR_AMPARO_ADICIONAL` |  |  |  |
| `PRC_VALIDAR_AMPARO_ENTRADA` | RN-263-A, RN-081, RN-263-B, RN-NEW-07 | 1019 C_ERR_AMPARO_NO_VIGENTE; 1020 C_ERR_AMPARO_NO_EXISTE |  |
| `PRC_VALIDAR_AMPARO_ADICIONAL` | RN-069 | 1021 C_ERR_INMUEBLE_NO_DESOCUPADO; 1038 C_ERR_AVISO_SIN_AMPARO_BASICO |  |

Reglas del paso:

- **RN-069**: Los amparos 02, 03, 04 y 05 exigen inmueble desocupado. Además, al validarlos GLOBAL.ADICIONALES pasa a 'S'. Después se llama PR_TIPO_DE_PRIMA.
- **RN-081**: Al validar AMS_CDGO_AMPRO, si la descripcion del amparo (DSP_APR_DSCRPCION) no fue traida por la LOV, se valida que el amparo exista invocando CGFK$CHK_AMS_AMS_APR_FK; NO_DATA_FOUND levanta error. Otras excepciones van a CGTE$OTHE
- **RN-263-A**: CGFK$CHK_AMS_AMS_APR_FK rechaza los amparos '02' y '03' como no vigentes para generar siniestro. Solo se ejecuta desde WVI cuando DSP_APR_DSCRPCION esta vacio y desde POST-QUERY, por lo que un '02'/'03' elegido por LOV no pasa por
- **RN-263-B**: Para amparos distintos de '02'/'03' se busca el amparo en AMPROS_PRDCTO por codigo de amparo, ramo del amparo y APR_ESTDO_AMPRO = 'V' (vigente). Si existe se cargan DSP_APR_TPO_AMPRO, DSP_APR_DSCRPCION y TPO_AMPRO; si no existe se
- **RN-NEW-07**: POST-QUERY de AMS: el código de amparo debe existir en AMPROS_PRDCTO (CGFK$CHK_AMS_AMS_APR_FK); si no existe se informa y se aborta la carga de la fila con FORM_TRIGGER_FAILURE.

## Paso 8: `PRC_ORQ_PERSISTIR_CABECERA_ALTA`

Alta: arrendatarios, consecutivo, deuda, aviso, amparo y, si hay desfase activado, recuperacion tras el amparo.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_PERSISTIR_CABECERA_ALTA` | RN-105-A, RN-105-B | 3005 C_ERR_PERSISTENCIA_GENERICA |  |
| `PRC_ASIGNAR_CONSECUTIVO` | RN-033, RN-204 | 1302 C_ERR_CONSECUTIVO_SINIESTRO |  |
| `PRC_PREPARAR_DATOS_AVISO` | RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45 |  |  |
| `PRC_PREPARAR_AUDITORIA_AVISO` | RN-NEW-43, RN-NEW-44 |  |  |
| `PRC_PREPARAR_DATOS_DEUDA` | RN-269-A, RN-269-B |  |  |
| `PRC_PREPARAR_DATOS_AMPARO` | RN-100, RN-101, RN-102-A, RN-102-B |  |  |
| `PRC_ELIMINAR_DEUDA_HUERFANA` | RN-013 |  | DELETE DDAS_VGNTES_ARRNDMNTOS |
| `PRC_INSERTAR_DEUDA` | RN-NEW-37 |  | INSERT DDAS_VGNTES_ARRNDMNTOS |
| `PRC_INSERTAR_AVISO` | RN-NEW-51, RN-NEW-46 | 3005 C_ERR_PERSISTENCIA_GENERICA | INSERT AVSOS_SNSTROS |
| `PRC_INSERTAR_AMPARO` | RN-NEW-59 |  | INSERT AMPROS_SNSTROS |
| `PRC_UPSERT_RE01_DESDE_DESFASE` | RN-078-B, RN-202 | 1307 C_ERR_PERSISTENCIA_DESFASE | INSERT VLRES_SNSTROS; UPDATE VLRES_SNSTROS |

Reglas del paso:

- **RN-013**: Si la deuda '01' existente no tiene aviso asociado (NO_DATA_FOUND), FU_VALIDA_SOLICITUD borra la cabecera DDAS_VGNTES_ARRNDMNTOS de esa fecha de mora dentro de una validación. No hay COMMIT inmediato; queda en la transacción de la
- **RN-033**: El número de siniestro se asigna por ramo con la función de numeración f_nmrcion_snstros. Si falla, se informa el error del consecutivo y se detiene.
- **RN-035-A**: Estados y tipo de cobranza iniciales del aviso nuevo.
- **RN-035-B**: Valores pagado, gastos y salvamento/recobro inician en cero.
- **RN-078-B**: Edicion manual de DVA_VLOR_DSFSE: se hace upsert solo del concepto RE01 (amparo '01') en VLRES_SNSTROS con valor avisado = DVA_VLOR_DSFSE y periodos = DVA_DIAS_DSFSE/30. Si el UPDATE no encuentra fila se inserta con VSN_LQDCION '0
- **RN-100**: Al insertar el amparo, el bloque AMS hereda siempre la clave del aviso padre SNA: ramo, item, fecha de mora (= SNA_FCHA_SNSTRO), numero de siniestro y certificado, sobrescribiendo lo digitado.
- **RN-101**: Si el amparo no tiene causa digitada, se usa la causa del aviso padre.
- **RN-102-A**: Estado inicial del amparo en el alta: valor pagado 0 y estado '02'.
- **RN-102-B**: Auditoria del alta: usuario = parametro P_CODIGO_USUARIO; fecha de modificacion = SYSDATE solo si viene nula.
- **RN-105-A**: Despues de insertar el amparo, si GLOBAL.INSERTAR_RECUPERACION = 'S' (la activa PR_BUSCAR_RSGOS_VGNTES en retiro con mas de un periodo) se invoca INSERTAR_RECUPERACION con los dias y el valor de desfase de DVA (detalle de la unida
- **RN-105-B**: Cualquier excepcion en el POST-INSERT de AMS (incluida INSERTAR_RECUPERACION) se captura con WHEN OTHERS y se muestra como error con raise, con el prefijo ' 2 ' antes de SQLERRM.
- **RN-202**: INSERTAR_RECUPERACION(DIAS, VALOR): si el concepto RE01 (amparo '01') ya existe en VLRES_SNSTROS lo actualiza (valor avisado = VALOR, periodos = ROUND(DIAS/30), usuario, fecha de modificacion); si no, lo inserta con VSN_LQDCION '0
- **RN-204**: INSERTAR_RECUPERACION genera el consecutivo del siniestro con ACT_CONSEC (que asigna :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)) si el aviso aun no tiene numero de siniestro. Si falla, el mensaje del codigo lleva una tab
- **RN-269-A**: Valores por defecto al insertar DVA: fecha de desocupación, último pago y cartas 1 y 2 en NULL; DVA_RPRTDO_CBRNZA = 'N'.
- **RN-269-B**: Auditoría del alta de DVA: usuario del parámetro y fecha del sistema.
- **RN-NEW-37**: Commit implícito del bloque DVA: INSERT de la deuda en DDAS_VGNTES_ARRNDMNTOS con la solicitud, la mora, el estado inicial '01', desfase en 0 y los defaults de PRE-INSERT (usuario del parámetro P_CODIGO_USUARIO, fecha de modificac
- **RN-NEW-41**: El aviso hereda la solicitud, la fecha de siniestro (fecha de mora) y la fecha de estado (fecha de aviso) de DVA/SNA.
- **RN-NEW-42**: Si la deuda tiene póliza, el aviso hereda número, clase y ramo de la póliza de DVA al insertar.
- **RN-NEW-43**: El número de certificado del aviso se obtiene con BUSCAR_CERTIFICADO(póliza, clase, ramo, OUT certificado). Código fuente no visible.
- **RN-NEW-44**: Auditoría del alta del aviso: usuario del parámetro y fecha de sistema. Fecha de último pago queda NULL.
- **RN-NEW-45**: Al alta, el tipo e identificación del cobrador del aviso quedan en NULL.
- **RN-NEW-46**: Cualquier error no manejado en el PRE-INSERT de SNA se informa con el prefijo del trigger y cancela el guardado.
- **RN-NEW-51**: Commit implícito del bloque SNA: INSERT de un aviso nuevo. Columnas asignadas por PRE-INSERT y por captura (SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_POLIZA_SIMON).
- **RN-NEW-59**: Alta de amparo por el commit implícito del bloque AMS. Columnas INS según TABLE USAGES: las de clave y herencia las fija PRE-INSERT (R-G3-008 a R-G3-011); AMS_CDGO_AMPRO, AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO también se ins

## Paso 9: `PRC_ACTUALIZAR_AVISO`

UPDATE de SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION por SNA_PK; poliza y ramo no se tocan.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ACTUALIZAR_AVISO` | RN-NEW-52 | 1039 C_ERR_CAMPOS_NO_MODIFICABLES | UPDATE AVSOS_SNSTROS |

Reglas del paso:

- **RN-NEW-52**: Commit implícito del bloque SNA: UPDATE de un aviso ya registrado (el paquete permite modificarlo). Columnas actualizables según el .fmt (Update Allowed): SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR

## Paso 10: `PRC_ACTUALIZAR_DEUDA_MORA`

UPDATE de DVA_FCHA_MRA ubicando la fila por la mora anterior; advierte la actualizacion.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ACTUALIZAR_DEUDA_MORA` | RN-NEW-38, RN-268 | 5008 C_NTF_ACTUALIZA_MORA | UPDATE DDAS_VGNTES_ARRNDMNTOS |

Reglas del paso:

- **RN-268**: Al actualizar DVA con la fecha de mora cambiada se muestra un aviso previo; 'E' con FALSE, no bloquea.
- **RN-NEW-38**: Commit implícito del bloque DVA: UPDATE de la deuda cuando cambia la fecha de mora. DVA_NMRO_SLCTUD no es actualizable (Update No). El rango de cobro y la póliza no son columnas de DDAS_VGNTES_ARRNDMNTOS: no se actualizan aquí.

## Paso 11: `PRC_ORQ_PERSISTIR_CONCEPTOS`

Por concepto: inserta o actualiza, aumentos, recuperacion mensual y liquidacion 01 y 02; registra el siniestro nuevo.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_PERSISTIR_CONCEPTOS` |  |  |  |
| `PRC_PREPARAR_DATOS_CONCEPTO` | RN-NEW-92 |  |  |
| `PRC_INSERTAR_CONCEPTO_VALOR` | RN-NEW-93 |  | INSERT VLRES_SNSTROS |
| `PRC_ACTUALIZAR_CONCEPTO_VALOR` | RN-NEW-94 |  | UPDATE VLRES_SNSTROS |
| `PRC_INSERTAR_AUMENTOS_CONCEPTO` | RN-174-A, RN-175 | 1309 C_ERR_PERSISTENCIA_VALORES | INSERT AMNTOS_SNSTROS |
| `PRC_UPSERT_RECUPERACION_MENSUAL` | RN-173-A, RN-173-B | 1309 C_ERR_PERSISTENCIA_VALORES | INSERT VLRES_SNSTROS; UPDATE AMNTOS_SNSTROS; UPDATE VLRES_SNSTROS |
| `PRC_ACTUALIZAR_RECUPERACION_RM` | RN-177 | 1309 C_ERR_PERSISTENCIA_VALORES | UPDATE AMNTOS_SNSTROS |
| `PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO` | RN-176-A, RN-176-B | 1309 C_ERR_PERSISTENCIA_VALORES | DELETE AMNTOS_SNSTROS; UPDATE AMNTOS_SNSTROS |
| `PRC_INVOCAR_LIQUIDACION_ALTA` | RN-174-B | 1305 C_ERR_LIQUIDACION |  |
| `PRC_INVOCAR_LIQUIDACION_CAMBIO` | RN-NEW-91 | 1305 C_ERR_LIQUIDACION |  |
| `PRC_REGISTRAR_SINIESTRO_NUEVO` | RN-179, RN-180 | 1309 C_ERR_PERSISTENCIA_VALORES | INSERT SNSTROS_NUEVOS; UPDATE SNSTROS_NUEVOS |
| `PRC_ACTUALIZAR_AMPARO` | RN-NEW-60 |  | UPDATE AMPROS_SNSTROS |

Reglas del paso:

- **RN-173-A**: Recuperacion mensual en POST-UPDATE: para conceptos 'S' con avisado mayor al constituido y concepto base definido, se actualiza el concepto base (VPR_VLOR_BSE) del amparo en VLRES_SNSTROS con liquidacion '02': avisado = avisado - 
- **RN-173-B**: Recuperacion mensual en POST-INSERT: el INSERT de VLRES_SNSTROS con VPR_VLOR_BSE es incondicional (no hace UPDATE previo) y el valor mensual se guarda con UPDATE de AMNTOS_SNSTROS.AMN_VLOR_FRA = (avisado - constituido)/VSN_PRDOS e
- **RN-174-A**: Los conceptos de canon ('01') y cuota ('02') se registran en AMNTOS_SNSTROS (aumentos) en POST-INSERT para manejar los casos antiguos con valores distintos en Indemnizaciones y Seguro. Valores: siniestro, ramo, amparo, fecha de au
- **RN-174-B**: Despues de insertar un concepto '01' o '02' se invoca PR_ENVIA_LIQUIDACION (sin manejador de excepcion propio; la excepcion general del trigger muestra ' 1 '//SQLERRM y aborta).
- **RN-175**: Si DRV_VLOR1 y DRV_VLOR2 no son nulos, son distintos y ninguno es cero, el siniestro se marca como aumento (SNA_DSCRPCION_ESTDO = 'A') y se inserta el aumento del mes 1 con DRV_VLOR2 en SNA_FCHA_SNSTRO con AMN_VLOR_FRA 0. Si VSN_P
- **RN-176-A**: En POST-UPDATE, si cambio el valor avisado (AMS.SVE_VSN_VLOR_AVSDO != VSN_VLOR_AVSDO) y el concepto es '01' o '02' con aviso de aumento ('A'), el usuario decidio no pagar el aumento: se actualiza el aumento inicial (SNA_FCHA_SNSTR
- **RN-176-B**: Rama sin aumento (SNA_DSCRPCION_ESTDO distinto de 'A') de POST-UPDATE para conceptos '01'/'02' con cambio de valor avisado: solo actualiza AMNTOS_SNSTROS.AMN_VLOR del aumento inicial con el menor entre avisado y constituido dividi
- **RN-177**: Los conceptos de recuperacion mensual RM01 / RM02 actualizan AMN_VLOR_FRA del aumento del canon ('01') / cuota ('02') cuando el aviso es normal (SNA_DSCRPCION_ESTDO NULL). En POST-UPDATE el valor es VSN_VLOR_AVSDO; en POST-INSERT 
- **RN-179**: Mantis 70916 (GGM 02/01/2019): en POST-INSERT el siniestro nuevo se registra en SNSTROS_NUEVOS (sin esta fila no se generaba el pago en SIMON). Insert posicional: fecha de pago, poliza, item, fecha de siniestro, numero de siniestr
- **RN-180**: Al final de POST-UPDATE, si el siniestro ya no tiene ningun concepto '01' en VLRES_SNSTROS, el siniestro nuevo se marca como tipo 'R' (recuperacion) en SNSTROS_NUEVOS.
- **RN-NEW-60**: Actualizacion de amparo por el commit implicito del bloque AMS: solo se actualizan valor avisado, valor constituido y estado (TABLE USAGES: SEL INS UPD). Clave inferida de los globals CG$AMS_* (siniestro, ramo, codigo de amparo).
- **RN-NEW-91**: En POST-UPDATE, si cambio el valor avisado y el concepto es '01' o '02', se invoca PR_CAMBIA_LIQUIDACION cuando el aviso es de aumento ('A') y PR_ENVIA_LIQUIDACION en otro caso. Cualquier excepcion se reemplaza por un mensaje gene
- **RN-NEW-92**: PRE-INSERT de VSN asigna los valores por defecto de la fila: claves heredadas del amparo (VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_NMRO_SNSTRO), tipo de liquidacion '02', fecha de reporte = SNA_FCHA_AVSO, estado '02' y usuario = P_CODIGO
- **RN-NEW-93**: Commit implicito del bloque VSN (tabla base VLRES_SNSTROS, permisos SEL INS UPD DEL): INSERT de la fila nueva con las claves heredadas de AMS, concepto, periodos, valores avisado y constituido, tipo de liquidacion, fecha de report
- **RN-NEW-94**: Commit implicito del bloque VSN: UPDATE VLRES_SNSTROS de los totales y periodos del concepto editado.

## Paso 12: `PRC_ORQ_PERSISTIR_DESFASE`

Con DVA_VLOR_DSFSE distinto de 0 ejecuta CALCULAR_DESFASE: conceptos RE01 y RE02, reflejo en la deuda y persistencia del desfase.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_PERSISTIR_DESFASE` | RN-NEW-86 |  |  |
| `PRC_CALCULAR_CONCEPTOS_DESFASE` | RN-079-A, RN-200, RN-201, RN-NEW-85 |  |  |
| `PRC_UPSERT_RECUPERACION_CONCEPTOS` | RN-079-B | 1307 C_ERR_PERSISTENCIA_DESFASE | INSERT VLRES_SNSTROS; UPDATE VLRES_SNSTROS |
| `PRC_REFLEJAR_RECUPERACION_EN_DEUDA` | RN-080 | 1307 C_ERR_PERSISTENCIA_DESFASE | INSERT VLRES_DDAS; UPDATE VLRES_DDAS |
| `PRC_ACTUALIZAR_DESFASE_DEUDA` | RN-NEW-87 |  | UPDATE DDAS_VGNTES_ARRNDMNTOS |

Reglas del paso:

- **RN-079-A**: CALCULAR_DESFASE recorre los valores asegurados vigentes (conceptos '01' y '02', amparo '01', ramo del aviso) y fija como concepto de recuperacion RE01 para el canon y RE02 para la cuota. Cada fila de VLRES_SNSTROS lleva VSN_LQDCI
- **RN-079-B**: CALCULAR_DESFASE hace upsert de cada concepto de recuperacion en VLRES_SNSTROS: UPDATE de VSN_VLOR_AVSDO, VSN_PRDOS, VSN_USRIO y VSN_FCHA_MDFCCION; si SQL%NOTFOUND inserta la fila completa.
- **RN-080**: Mantis 67821 (GGM 18/10/2018): CALCULAR_DESFASE tambien refleja cada concepto RE01/RE02 en VLRES_DDAS para que el recibo de caja lo despliegue. UPDATE de VLD_VLOR_CNSTTDO, VLD_USRIO y VLD_FCHA_MDFCCION con WHERE por concepto, sini
- **RN-200**: El valor de recuperacion de cada concepto es (DVA_DIAS_DSFSE/30) por el valor asegurado RVL_VLOR del concepto. Este calculo esta en CALCULAR_DESFASE. INSERTAR_RECUPERACION no lo calcula: recibe el valor ya calculado como parametro
- **RN-201**: Mapeo de concepto asegurado a concepto de recuperacion: '01' pasa a 'RE01' y cualquier otro valor (en la practica '02') pasa a 'RE02'. INSERTAR_RECUPERACION usa 'RE01' fijo.
- **RN-NEW-85**: CALCULAR_DESFASE suma V_VALOR por cada concepto procesado a los acumulados AMS_VLOR_AVSDO, SNA_VLOR_AVSDO y SUM_SNA_VLOR_AVSDO sin restar el valor previo. Si luego se valida DVA_VLOR_DSFSE en la misma edicion se puede duplicar el 
- **RN-NEW-86**: Despues de insertar un concepto VSN, si hay valor de desfase en la deuda (DVA_VLOR_DSFSE distinto de 0) se invoca CALCULAR_DESFASE.
- **RN-NEW-87**: Los ítems DVA_DIAS_DSFSE y DVA_VLOR_DSFSE pertenecen a la tabla base DDAS_VGNTES_ARRNDMNTOS (bloque DVA). Se guardan en el commit implicito del bloque cuando el usuario los modifica (el valor de desfase se calcula y edita en panta

## Paso 13: `PRC_ORQ_PERSISTIR_ARRENDATARIOS`

GUARDAR_ARRENDATARIOS: fuentes por prioridad, restringidos, direccion de riesgo, asociacion a la deuda y peticion a archivo.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_PERSISTIR_ARRENDATARIOS` |  |  |  |
| `PRC_CARGAR_ARRENDATARIOS_FUENTES` | RN-NEW-56 |  |  |
| `PRC_CARGAR_ARRENDATARIOS_FALLBACK` | RN-239-A | 1308 C_ERR_PERSISTENCIA_ARRENDATARIOS |  |
| `PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO` | RN-NEW-57, RN-NEW-54 | 1308 C_ERR_PERSISTENCIA_ARRENDATARIOS |  |
| `PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE` | RN-235-A, RN-235-B, RN-235-C | 5015 C_NTF_CLIENTE_RESTRINGIDO |  |
| `PRC_INSERTAR_DIRECCION_RIESGO` | RN-237-A, RN-237-B, RN-238-A, RN-238-B | 1203 C_ERR_PARAMETRO_CIUDAD; 1308 C_ERR_PERSISTENCIA_ARRENDATARIOS | INSERT DIRECCIONES |
| `PRC_ASOCIAR_ARRENDATARIOS_DEUDA` | RN-NEW-55, RN-239-B, RN-NEW-50 | 1110 C_ERR_SIN_ARRENDATARIOS_DEUDA; 1308 C_ERR_PERSISTENCIA_ARRENDATARIOS | INSERT DDAS_ARRNDTRIOS |
| `PRC_SOLICITAR_ARCHIVO_SOLICITUD` | RN-240-A, RN-240-B, RN-240-C | 1308 C_ERR_PERSISTENCIA_ARRENDATARIOS | INSERT SLCTDES_ENVIAR_AREAS |

Reglas del paso:

- **RN-235-A**: Cliente restringido en la fuente de riesgo de recibos (NITS_RET): se invoca PK_TERCEROS.CLIENTE_RESTRINGIDO por cada arrendatario antes de insertarlo en la deuda. Si ESTA = '1' se muestra el mensaje (E, FALSE) y el proceso sigue. 
- **RN-235-B**: Cliente restringido en la fuente de riesgo vigente (NITS): misma verificación que en NITS_RET, con la misma lógica de mensaje y excepción.
- **RN-235-C**: Cliente restringido en los arrendatarios aprobados (solicitud sin seguro y estudiada). Aquí la verificación va antes de NRO_SOL. El fallback ARRNDTRIOS (C_ARRNDTRIOS) no verifica clientes restringidos.
- **RN-237-A**: Para el primer arrendatario principal ('P') se lee la ciudad principal en PRMTROS (módulo '6', código '3', sucursal y compañía del parámetro) y se toma RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) como código Codazzi. Si falla la lectura, se de
- **RN-237-B**: Para el primer inquilino ('I') la misma lectura de ciudad principal pero sin RTRIM ni SUBSTR: COD_CODAZZI recibe PAR_RFRNCIA completo.
- **RN-238-A**: Solo el primer arrendatario principal ('P', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo (tipo 'R') con la dirección de DRC; después PRINCIPAL := 'S'. Un duplicado se ignora; si no inserta fila, falla.
- **RN-238-B**: Si no hay principal, el primer inquilino ('I', PRINCIPAL = 'N') dispara el INSERT de la dirección de riesgo, con INSERT posicional sin lista de columnas; luego PRINCIPAL := 'S'.
- **RN-239-A**: Fallback: si INSERTO = 0 tras todas las fuentes, se insertan en DDAS_ARRNDTRIOS los arrendatarios de ARRNDTRIOS por ARR_SES_NMRO = SNA_NMRO_ITEM. También se llega aquí cuando las fuentes anteriores tuvieron filas pero todas fallar
- **RN-239-B**: Debe quedar al menos un arrendatario en DDAS_ARRNDTRIOS para la solicitud y fecha de mora; si no, el siniestro no puede grabarse. Si la consulta del conteo falla, se informa otro error.
- **RN-240-A**: Petición de la solicitud a archivo (área '14') en el tramo de riesgo de recibos (NITS_RET): solo si NMRO_SOL no es nulo. Un duplicado se ignora; otro error detiene con el mensaje sin prefijo.
- **RN-240-B**: Petición a archivo (área '14') en el tramo de riesgo vigente (NITS): solo si NMRO_SOL no es nulo; duplicado ignorado; otro error con prefijo '1'.
- **RN-240-C**: Petición a archivo (área '14') en el tramo de arrendatarios aprobados: se inserta sin comprobar que NMRO_SOL no sea nulo; duplicado ignorado; otro error con prefijo '2'.
- **RN-NEW-50**: Al insertar un aviso, SNA POST-INSERT invoca GUARDAR_ARRENDATARIOS; cualquier excepción detiene el guardado con el mensaje de error y el SQLERRM.
- **RN-NEW-54**: Errores al resolver el número de solicitud del arrendatario con NRO_SOL, según el tramo: NITS_RET '11Error consultando el último número radicado...', NITS 'Error consultando el último número radicado2', ARRENDATARIOS 'Error consul
- **RN-NEW-55**: Cada arrendatario obtenido de riesgo de recibos, riesgo vigente, aprobados o ARRNDTRIOS se asocia a la deuda con INSERT posicional en DDAS_ARRNDTRIOS (solicitud, fecha de siniestro, tipo NIT, tipo y número de identificación, póliz
- **RN-NEW-56**: Prioridad de fuentes de arrendatarios: primero riesgo vigente (RSGOS_VGNTES_NITS); si el cursor no trae filas y INSERTO = 0, riesgo de recibos del certificado más reciente (RSGOS_RCBOS_NITS con CRTFCDOS por MAX(CER_FCHA_DSDE_ACTUA
- **RN-NEW-57**: NRO_SOL resuelve la solicitud del arrendatario en ARRNDTRIOS: si la solicitud del siniestro no es su propia principal (PRINCIPAL != SES) busca con ARR_SES_NMRO = principal y ARR_ESTDO = 'A'; si es la misma, con ARR_SES_NMRO = SES 

## Paso 14: `PRC_ORQ_CERRAR_DEUDA`

VALIDAR_CUOTA, ajuste de canon y cuota, reconstruccion y verificacion de la deuda, valores faltantes.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_CERRAR_DEUDA` |  |  |  |
| `PRC_INVOCAR_VALIDAR_CUOTA` | RN-NEW-102 | 1305 C_ERR_LIQUIDACION |  |
| `PRC_CALCULAR_AJUSTE_CANON_CUOTA` | RN-NEW-101 | 3004 C_ERR_CONSULTA_VALORES_SEGURO |  |
| `PRC_INSERTAR_AJUSTE_CANON_CUOTA` | RN-148, RN-149 | 1309 C_ERR_PERSISTENCIA_VALORES | INSERT AMNTOS_SNSTROS |
| `PRC_RECONSTRUIR_DEUDA_VALORES` | RN-NEW-96, RN-NEW-99 | 1309 C_ERR_PERSISTENCIA_VALORES | DELETE VLRES_DDAS; INSERT VLRES_DDAS; UPDATE VLRES_DDAS |
| `PRC_CALCULAR_DEUDA_POR_CONCEPTO` | RN-NEW-97, RN-NEW-98 |  |  |
| `PRC_AJUSTAR_DEUDA_CANON_CUOTA` | RN-154 | 1309 C_ERR_PERSISTENCIA_VALORES | UPDATE VLRES_DDAS |
| `PRC_INSERTAR_VALORES_DEUDA_FALTANTES` | RN-178 | 1309 C_ERR_PERSISTENCIA_VALORES | INSERT VLRES_DDAS |
| `PRC_VERIFICAR_DEUDA_GENERADA` | RN-NEW-100, RN-152, RN-151 | 1204 C_ERR_DEUDA_NO_GENERADA |  |
| `PRC_VERIFICAR_AVISO_CREADO` | RN-150 | 1204 C_ERR_DEUDA_NO_GENERADA |  |

Reglas del paso:

- **RN-148**: Si el canon ('01') indemnizado difiere del canon del seguro (ambos > 0), se inserta en AMNTOS_SNSTROS un ajuste del ramo de configuración (CNF_RAMO, hoy '12'), amparo '01' y concepto '01', valor VR_SEGURO - VR_SINIESTRO, fecha DD/
- **RN-149**: Ídem para la cuota/administración (concepto '02'): si VR_SINIADMON > 0 y difiere de VR_SEGURO_ADMON, se inserta en AMNTOS_SNSTROS el ajuste del ramo CNF_RAMO (hoy '12'), amparo '01' y concepto '02', valor VR_SEGURO_ADMON - VR_SINI
- **RN-150**: Tras el POST, el aviso (cabecera DDAS_VGNTES_ARRNDMNTOS y AVSOS_SNSTROS) debe existir (VALIDAR_DVA = 'N'); si no, no se continúa. El mensaje usa SQLERRM de una sentencia anterior (normalmente ORA-0000).
- **RN-151**: Tras VALIDAR_CUOTA y VALIDA_CNCPTO_SIN (F13) la deuda debe generarse correctamente: FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) debe retornar TRUE; si no, se limpia la forma. Si VALIDAR_DEUDA <> 'N' se muestra 'Error creand
- **RN-152**: Debe existir al menos un registro en VLRES_DDAS de la solicitud y fecha de mora. El mensaje concatena sqlerrm que no corresponde a un error en ese punto. Cualquier excepción del bloque muestra 'error consultando valores deudas de 
- **RN-154**: Si se insertó ajuste de canon, la deuda del concepto '01' aumenta en VR_DIF_CANON * VSN_PRDOS; igual para la cuota (concepto '02', VR_DIF_CUOTA) si INSERTA_CUOTA = 'S'. El WHERE usa :SNA_NMRO_ITEM y :SNA_FCHA_SNSTRO como solicitud
- **RN-178**: Mantis 55286 (GGM 13/06/2017): en POST-INSERT, todo concepto del siniestro en VLRES_SNSTROS debe tener su fila en VLRES_DDAS. Si falta (cuenta por solicitud, fecha de siniestro y concepto), se inserta desde VLRES_SNSTROS: valor co
- **RN-NEW-100**: FU_ACTUALIZA_DEUDA, verificación final (Mantis 24735, GGM 25/03/2014): si tras reconstruir no hay filas en VLRES_DDAS (cuenta con :DVA_NMRO_SLCTUD y :DVA_FCHA_MRA, no con los parámetros) retorna FALSE y muestra error con TRUE.
- **RN-NEW-101**: VALIDA_SEGURO_INDEMNIZA: VR_SINIESTRO = SUM(AMN_VLOR) de AMNTOS_SNSTROS del concepto y VR_SEGURO = RVL_VLOR vigente, por solicitud y mora; si no hay datos ambos son 0. No filtra por ramo ni póliza; con varios RVL_VLOR distintos pr
- **RN-NEW-102**: Antes de generar la deuda se ejecuta VALIDAR_CUOTA (reglas en liquidación). VALIDA_CNCPTO_SIN no se implementa: en la forma es inoperante (H-06) y se decidió replicar lo que hace hoy, que es no insertar nada.
- **RN-NEW-96**: FU_ACTUALIZA_DEUDA, borrado previo: suma VLD_VLOR_PGDO_AFNZDO como total ya pagado y borra de VLRES_DDAS los conceptos cuyo VPR_ESTDO_CNTA no sea 'D' y que no tengan recibo en ESTADO_CTA_RCBOS/PRDCTO_RCDO. Un error pone el resulta
- **RN-NEW-97**: FU_ACTUALIZA_DEUDA, valor de deuda por concepto de VLRES_SNSTROS (sin recibo, orden VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR). Si constituido <> 0: amparo <> '01' => menor entre avisado y constituido; amparo '01' => avisado si VPR_TPO_V
- **RN-NEW-98**: FU_ACTUALIZA_DEUDA, reparto de lo ya pagado/afianzado: el total previo se asigna secuencialmente por concepto, hasta el valor de cada concepto, y se descuenta del saldo por repartir.
- **RN-NEW-99**: FU_ACTUALIZA_DEUDA, upsert (solo si VALOR > 0): UPDATE suma VALOR a VLD_VLOR_CNSTTDO (WHERE sin VLD_FCHA_MRA); si no existe fila, INSERT en VLRES_DDAS con pagado = VALOR_PGDO_AFNZDO, usuario de entrada (P_USUARIO; la forma guardab

## Paso 15: `PRC_ORQ_INTEGRACIONES_FINALES`

Responsable de cobro, objecion por limite y, al final, la reserva (su rutina hace ROLLBACK propio).

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_ORQ_INTEGRACIONES_FINALES` |  |  |  |
| `PRC_COPIAR_RESPONSABLE_COBRO` | RN-155-A, RN-155-B | 1309 C_ERR_PERSISTENCIA_VALORES; 5020 C_NTF_RESPONSABLE_COBRO_ACTUALIZADO | UPDATE ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD |
| `PRC_CALCULAR_VENCIMIENTO_LIMITE` | RN-160, RN-161 |  |  |
| `PRC_OBJETAR_POR_LIMITE` | RN-162, RN-163 | 1304 C_ERR_OBJECION; 5016 C_NTF_OBJETACION_COBERTURA |  |
| `PRC_CALCULAR_RESERVA` | RN-164, RN-165, RN-166 |  |  |
| `PRC_INGRESAR_RESERVA` | RN-167 | 1303 C_ERR_RESERVA |  |

Reglas del paso:

- **RN-155-A**: Se obtiene el responsable de cobro del siniestro (SNA_NMROID_CBRDOR, SNA_TPOID_CBRDOR) y el número de alistamiento, uniendo AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO y DEUDAS_CLIENTES (GGM 23/06/2011). NO_DATA_FOUND y otros errores
- **RN-155-B**: El responsable de cobro se copia a CARPETA_UBICACION (tipo e id responsable, usuario y fecha de modificación) por número de alistamiento. Si V_ERROR = 'N' informa éxito. Esta actualización se hace aquí porque dejarla en el paquete
- **RN-160**: Vencimiento del límite de cobertura = TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HST_SOLICITUD,HST_NMRO_PLZA,'00','12','01'),HST_LIMITE_MESES)) del último registro (MAX(HST_FCHA_ACT)) de tipo 'C' con NVL(HST_LIMITE_MESES,0) <> 0 de la sol
- **RN-161**: Cualquier error o ausencia de límite deja FCHA_VENC_LIM en NULL, con lo que no se objeta (fallo silencioso incluso ante errores técnicos).
- **RN-162**: El siniestro queda objetado por cobertura de indemnización si el vencimiento del límite es menor o igual a la fecha de mora (si es el mismo día también se objeta). Mensaje informativo con FALSE: no detiene el guardado.
- **RN-163**: La objeción se hace con PKG_OBJETAR_SUBSANAR.PRC_OBJETAR (solicitud, siniestro, mora, amparo '01', ramo de configuración CNF_RAMO (hoy '12'), estado del siniestro, deducción 0, '03', 'S', OUT VMENSAJE). Un VMENSAJE no nulo cancela
- **RN-164**: Solo las pólizas de tipo 'C' (PLZAS.POL_TPOPLZA) generan reserva. Antes se hace GO_BLOCK('VSN') y FIRST_RECORD. Sin EXCEPTION: NO_DATA_FOUND de la póliza aborta el trigger.
- **RN-165**: La reserva es la suma de DRV_ASGRDO (valor asegurado) de los conceptos '01' y '02' de los registros del bloque VSN, recorridos con NEXT_RECORD hasta LAST_RECORD, sin filtro por amparo. La variable se llama V_DRV_VLOR_CNSTTDO pero 
- **RN-166**: Solo se registra la reserva si el total acumulado es distinto de cero.
- **RN-167**: Si PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA devuelve mensaje, el siniestro no se crea (JRIO 26/06/2019, manejo de errores): mensaje E con FALSE, CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK) y PRESENTACION; el flujo continúa hasta el COMMIT f

## Paso 16: `PRC_VALIDAR_ENTRADA_CONSULTA`

Obligatorios, tipos y rangos de la consulta.

| Procedimiento | Reglas | Código de rechazo asociado | DML en el cuerpo |
|---|---|---|---|
| `PRC_VALIDAR_ENTRADA_CONSULTA` |  |  |  |

Reglas del paso:


## CRUD declarado por el paquete (por tabla)

| Operación y tabla | Procedimientos | Reglas |
|---|---|---|
| UPDATE ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD | PRC_COPIAR_RESPONSABLE_COBRO | RN-155-A, RN-155-B |
| INSERT AMNTOS_SNSTROS | PRC_INSERTAR_AJUSTE_CANON_CUOTA, PRC_INSERTAR_AUMENTOS_CONCEPTO | RN-148, RN-149, RN-174-A, RN-175 |
| UPDATE AMNTOS_SNSTROS | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO, PRC_ACTUALIZAR_RECUPERACION_RM, PRC_UPSERT_RECUPERACION_MENSUAL | RN-173-A, RN-173-B, RN-176-A, RN-176-B, RN-177 |
| DELETE AMNTOS_SNSTROS | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO | RN-176-A, RN-176-B |
| INSERT AMPROS_SNSTROS | PRC_INSERTAR_AMPARO | RN-NEW-59 |
| UPDATE AMPROS_SNSTROS | PRC_ACTUALIZAR_AMPARO | RN-NEW-60 |
| INSERT AVSOS_SNSTROS | PRC_INSERTAR_AVISO | RN-NEW-46, RN-NEW-51 |
| UPDATE AVSOS_SNSTROS | PRC_ACTUALIZAR_AVISO | RN-NEW-52 |
| INSERT DDAS_ARRNDTRIOS | PRC_ASOCIAR_ARRENDATARIOS_DEUDA | RN-239-B, RN-NEW-50, RN-NEW-55 |
| DELETE DDAS_VGNTES_ARRNDMNTOS | PRC_ELIMINAR_DEUDA_HUERFANA | RN-013 |
| INSERT DDAS_VGNTES_ARRNDMNTOS | PRC_INSERTAR_DEUDA | RN-NEW-37 |
| UPDATE DDAS_VGNTES_ARRNDMNTOS | PRC_ACTUALIZAR_DESFASE_DEUDA, PRC_ACTUALIZAR_DEUDA_MORA | RN-268, RN-NEW-38, RN-NEW-87 |
| INSERT DIRECCIONES | PRC_INSERTAR_DIRECCION_RIESGO | RN-237-A, RN-237-B, RN-238-A, RN-238-B |
| INSERT SLCTDES_ENVIAR_AREAS | PRC_SOLICITAR_ARCHIVO_SOLICITUD | RN-240-A, RN-240-B, RN-240-C |
| INSERT SNSTROS_NUEVOS | PRC_REGISTRAR_SINIESTRO_NUEVO | RN-179, RN-180 |
| UPDATE SNSTROS_NUEVOS | PRC_REGISTRAR_SINIESTRO_NUEVO | RN-179, RN-180 |
| INSERT VLRES_DDAS | PRC_INSERTAR_VALORES_DEUDA_FALTANTES, PRC_RECONSTRUIR_DEUDA_VALORES, PRC_REFLEJAR_RECUPERACION_EN_DEUDA | RN-080, RN-178, RN-NEW-96, RN-NEW-99 |
| UPDATE VLRES_DDAS | PRC_AJUSTAR_DEUDA_CANON_CUOTA, PRC_RECONSTRUIR_DEUDA_VALORES, PRC_REFLEJAR_RECUPERACION_EN_DEUDA | RN-080, RN-154, RN-NEW-96, RN-NEW-99 |
| DELETE VLRES_DDAS | PRC_RECONSTRUIR_DEUDA_VALORES | RN-NEW-96, RN-NEW-99 |
| INSERT VLRES_SNSTROS | PRC_INSERTAR_CONCEPTO_VALOR, PRC_UPSERT_RE01_DESDE_DESFASE, PRC_UPSERT_RECUPERACION_CONCEPTOS, PRC_UPSERT_RECUPERACION_MENSUAL | RN-078-B, RN-079-B, RN-173-A, RN-173-B, RN-202, RN-NEW-93 |
| UPDATE VLRES_SNSTROS | PRC_ACTUALIZAR_CONCEPTO_VALOR, PRC_UPSERT_RE01_DESDE_DESFASE, PRC_UPSERT_RECUPERACION_CONCEPTOS, PRC_UPSERT_RECUPERACION_MENSUAL | RN-078-B, RN-079-B, RN-173-A, RN-173-B, RN-202, RN-NEW-94 |

Lo que el cuerpo del paquete no muestra: el consecutivo `NMRCION_SNSTROS` (funcion `F_NMRCION_SNSTROS`), las colas `MIG_*`, `ESTDOS_*`, `HSTRCO_VLRES_SNSTROS`, las remotas `DEUDAS_CLIENTES`, `DEUDORES` y `OBLIGACIONES_ALISTAMIENTO` y la bitacora autonoma `CO532_AUD_DIST` las escriben funciones externas y triggers. Estan medidas en `trazabilidad.sql` y en los ensayos del lote.
