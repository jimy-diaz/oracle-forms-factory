# Diseño: PKG_RGSTRO_SNSTROS

Transacción: PRC_CONSULTAR_SOLICITUD no escribe ni hace COMMIT. PRC_REGISTRAR_SINIESTRO, PRC_ANULAR_SINIESTRO y PRC_BORRAR_CONCEPTO validan todas las reglas (secciones 2 a 4) sin escribir; solo con resultado OK ejecutan la persistencia (seccion 5) y las invocaciones a PKG_LQDCN_SNSTROS con P_CONFIRMAR => FALSE. Los procedimientos de la seccion 5 no hacen COMMIT. El unico COMMIT esta en la operacion publica, al final (RN-158); ante cualquier error se hace ROLLBACK. Con P_CONFIRMAR = FALSE no hay COMMIT ni ROLLBACK y el llamador decide. PRC_INGRESAR_RESERVA es el ultimo paso porque PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA hace ROLLBACK propio. La anulacion hace COMMIT inmediato sin confirmacion adicional (RN-NEW-49).

## Entrada (T_ENTRADA)

| nombre | tipo | obligatorio | default | descripcion |
|---|---|---|---|---|
| P_USUARIO | VARCHAR2(30) | True | - | Todas las operaciones. Usuario de auditoria (DA-08). |
| P_NMRO_SLCTUD | NUMBER | True | - | Todas las operaciones. Numero de solicitud. |
| P_CDGO_SUCURSAL | NUMBER | True | - | Consultar y registrar (DA-19). Sucursal del consumidor para validar la poliza. |
| P_CDGO_COMPANIA | NUMBER | True | - | Consultar y registrar (DA-19). Compania del consumidor. |
| P_ROL_USUARIO | VARCHAR2(2) | False | - | Registrar (DA-19). Rol del usuario para la excepcion de recorte de periodos (RN-129). |
| P_FCHA_AVISO | DATE | False | - | Consultar (si es nula solo valida solicitud y poliza) y registrar alta (obligatoria). |
| P_FCHA_MRA | DATE | False | - | Consultar: opcional. Registrar alta y modificacion: obligatoria. Anular y borrar concepto: obligatoria. |
| P_NMRO_SNSTRO | NUMBER | False | - | Nulo en alta. Obligatorio en modificacion, amparo adicional, anular y borrar concepto. |
| P_RAM_CDGO | VARCHAR2(2) | False | - | Obligatorio en modificacion, amparo adicional, anular y borrar concepto. En el alta se resuelve de la poliza. |
| P_CDGO_AMPRO | VARCHAR2(2) | False | - | Registrar: nulo o '01' = amparo basico; '04' o '05' = adicional; '02' y '03' se rechazan (DA-19). Borrar concepto: obligatorio. |
| P_CDGO_CAUSA | VARCHAR2(2) | False | - | Registrar. Nulo = '01' (RN-034). |
| P_VLOR_SLVMNTO_RCBRO | NUMBER | False | - | Registrar. Valor de salvamento o recobro; nulo = 0 en el alta. |
| P_DIRECCION_INMUEBLE | VARCHAR2(200) | False | - | Registrar alta. Obligatoria si la solicitud no esta en el seguro y fue estudiada (RN-236). |
| P_CNCPTO_VLOR | VARCHAR2(4) | False | - | Borrar concepto: obligatorio. |
| P_DIAS_DSFSE | NUMBER | False | - | Registrar. Dias de desfase digitados (RN-076, RN-077). |
| P_VLOR_DSFSE | NUMBER | False | - | Registrar. Valor de desfase digitado (RN-078-A). |
| P_CONCEPTOS | T_LISTA_CONCEPTOS | False | - | Registrar. Conceptos del amparo. Amparo basico con lista vacia = carga automatica; adicional = siempre manual. |

## Tipos adicionales

| nombre | tipo | campos | elemento | descripcion |
|---|---|---|---|---|
| T_RESULTADO | RECORD | CODIGO PLS_INTEGER, ESTADO VARCHAR2(20), CATEGORIA VARCHAR2(20), MENSAJE VARCHAR2(500), REGLA VARCHAR2(20) | - | Resultado de toda operacion publica. |
| T_ADVERTENCIA | RECORD | CODIGO PLS_INTEGER, MENSAJE VARCHAR2(500), REGLA VARCHAR2(20) | - | Notificacion que no detiene la operacion. |
| T_LISTA_ADVERTENCIAS | TABLE |  | T_ADVERTENCIA | Notificaciones de la operacion. |
| T_CONCEPTO | RECORD | CNCPTO_VLOR VARCHAR2(4), PRDOS NUMBER, VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER, FCHA_DSDE DATE, FCHA_HSTA DATE | - | Concepto de valor recibido. VLOR_AVSDO y VLOR_CNSTTDO son mensuales (DRV_*). Constituido se ignora en conceptos tipo S (RN-122). |
| T_LISTA_CONCEPTOS | TABLE |  | T_CONCEPTO | Conceptos del amparo. |
| T_AVISO_CONSULTA | RECORD | NMRO_SNSTRO NUMBER, RAM_CDGO VARCHAR2(2), NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), FCHA_SNSTRO DATE, FCHA_AVSO DATE, FCHA_PGO DATE, PRDO VARCHAR2(6), CAUSA VARCHAR2(2), DSCRPCION_CAUSA VARCHAR2(100), ESTDO_SNSTRO VARCHAR2(2), SIGNIFICADO_ESTDO_SNSTRO VARCHAR2(100), ESTDO_PGO VARCHAR2(2), SIGNIFICADO_ESTDO_PGO VARCHAR2(100), VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER | - | Aviso listado en la consulta. |
| T_LISTA_AVISOS | TABLE |  | T_AVISO_CONSULTA | Avisos de la deuda. |
| T_ARRENDATARIO_CONSULTA | RECORD | TPO_IDNTFCCION VARCHAR2(2), NMRO_IDNTFCCION NUMBER, NMBRE VARCHAR2(200), TPO_NIT VARCHAR2(1), ORIGEN VARCHAR2(1) | - | Arrendatario vigente (V) o del ultimo retiro (R). |
| T_LISTA_ARRENDATARIOS | TABLE |  | T_ARRENDATARIO_CONSULTA | Arrendatarios de la solicitud. |
| T_RIESGO_CONSULTA | RECORD | NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), RAM_CDGO VARCHAR2(2), CDGO_AMPRO VARCHAR2(2), VLOR_ASGRDO_FLTNTE NUMBER, FCHA_DSDE_ACTUAL DATE, FCHA_HSTA_ACTUAL DATE, ORIGEN VARCHAR2(1) | - | Riesgo vigente (V) o de recibos (R). |
| T_LISTA_RIESGOS | TABLE |  | T_RIESGO_CONSULTA | Riesgos de la solicitud. |
| T_CONCEPTO_CONSULTA | RECORD | CNCPTO_VLOR VARCHAR2(4), DSCRPCION VARCHAR2(100), TPO_VLOR VARCHAR2(1), CDGO_AMPRO VARCHAR2(2), PRDOS NUMBER, VLOR_AVSDO NUMBER, VLOR_CNSTTDO NUMBER, VLOR_AVSDO_MENSUAL NUMBER, VLOR_CNSTTDO_MENSUAL NUMBER, ASGRDO NUMBER, FCHA_DSDE1 DATE, FCHA_HSTA1 DATE, DIAS1 NUMBER, VLOR1 NUMBER, FCHA_DSDE2 DATE, FCHA_HSTA2 DATE, DIAS2 NUMBER, VLOR2 NUMBER, ORIGEN VARCHAR2(1) | - | Concepto existente (E) o sugerido (S). |
| T_LISTA_CONCEPTOS_CONSULTA | TABLE |  | T_CONCEPTO_CONSULTA | Conceptos de la consulta. |
| T_CONSULTA_SOLICITUD | RECORD | PRS_TPO_IDNTFCCION VARCHAR2(2), PRS_NMRO_IDNTFCCION NUMBER, PRS_NMBRE VARCHAR2(200), NMRO_PLZA NUMBER, CLSE_PLZA VARCHAR2(2), RAM_CDGO VARCHAR2(2), POLIZA_SIMON NUMBER, TIPO_POLIZA VARCHAR2(1), MARCA_POLIZA VARCHAR2(1), PRDO_CARENCIA VARCHAR2(2), FCHA_AVISO DATE, FCHA_MRA DATE, FCHA_DSDE_COBRO DATE, FCHA_HSTA_COBRO DATE, FCHA_PGO DATE, PRDO_PGO VARCHAR2(6), PERIODOS NUMBER, FCHA_DSCPCION DATE, PUEDE_DESOCUPAR VARCHAR2(1), REQUIERE_DIRECCION VARCHAR2(1), SUM_VLOR_AVSDO NUMBER, SUM_VLOR_CNSTTDO NUMBER, AVISOS T_LISTA_AVISOS, RIESGOS T_LISTA_RIESGOS, CONCEPTOS T_LISTA_CONCEPTOS_CONSULTA, ARRENDATARIOS T_LISTA_ARRENDATARIOS, ADVERTENCIAS T_LISTA_ADVERTENCIAS | - | Salida de PRC_CONSULTAR_SOLICITUD. |
| T_SALIDA_REGISTRO | RECORD | NMRO_SNSTRO NUMBER, RAM_CDGO VARCHAR2(2), FCHA_MRA DATE, ADVERTENCIAS T_LISTA_ADVERTENCIAS | - | Salida de PRC_REGISTRAR_SINIESTRO. |

## Constantes

| nombre | tipo | valor | descripcion |
|---|---|---|---|
| C_CNF_RAMO | VARCHAR2(2) | '12' | DA-14 CNF_RAMO. Ramo arrendamientos. |
| C_CNF_CLASE_POLIZA | VARCHAR2(2) | '00' | DA-14 CNF_CLASE_POLIZA. |
| C_CNF_DESEMPLEO_COMPANIA | NUMBER | 3 | DA-14 compania de desempleo. |
| C_CNF_DESEMPLEO_SECCION | NUMBER | 33 | DA-14 seccion de desempleo. |
| C_CNF_DESEMPLEO_RAMO | NUMBER | 506 | DA-14 ramo de desempleo. |
| C_CNF_ROL_EXCEPCION | VARCHAR2(2) | '9' | DA-14 rol exceptuado del recorte de periodos. |
| C_CNF_SOLICITUD_EXCEPCION_DESDE | NUMBER | 1900000 | DA-14 inicio del rango exceptuado. |
| C_CNF_SOLICITUD_EXCEPCION_HASTA | NUMBER | 1930000 | DA-14 fin del rango exceptuado. |
| C_AMPARO_BASICO | VARCHAR2(2) | '01' | Amparo basico. |
| C_AMPARO_ADICIONAL_04 | VARCHAR2(2) | '04' | Amparo adicional vigente. |
| C_AMPARO_ADICIONAL_05 | VARCHAR2(2) | '05' | Amparo adicional vigente. |
| C_AMPARO_NO_VIGENTE_02 | VARCHAR2(2) | '02' | Amparo no vigente para siniestro. |
| C_AMPARO_NO_VIGENTE_03 | VARCHAR2(2) | '03' | Amparo no vigente para siniestro. |
| C_TPO_AMPARO_BASICO | VARCHAR2(1) | 'B' | APR_TPO_AMPARO del basico. |
| C_ESTDO_AMPARO_PRODUCTO_VIGENTE | VARCHAR2(1) | 'V' | APR_ESTDO_AMPARO vigente. |
| C_CONCEPTO_CANON | VARCHAR2(4) | '01' | Concepto canon. |
| C_CONCEPTO_CUOTA | VARCHAR2(4) | '02' | Concepto cuota. |
| C_CONCEPTO_RECUP_CANON | VARCHAR2(4) | 'RE01' | Recuperacion por desfase del canon. |
| C_CONCEPTO_RECUP_CUOTA | VARCHAR2(4) | 'RE02' | Recuperacion por desfase de la cuota. |
| C_CONCEPTO_RECUP_MENSUAL_CANON | VARCHAR2(4) | 'RM01' | Recuperacion mensual del canon. |
| C_CONCEPTO_RECUP_MENSUAL_CUOTA | VARCHAR2(4) | 'RM02' | Recuperacion mensual de la cuota. |
| C_TPO_VLOR_SINIESTRO | VARCHAR2(1) | 'S' | VPR_TPO_VLOR siniestro. |
| C_TPO_VLOR_RECUPERACION | VARCHAR2(1) | 'R' | VPR_TPO_VLOR recuperacion. |
| C_ESTDO_DEUDA_VIGENTE | VARCHAR2(2) | '01' | DVA_ESTDO inicial. |
| C_ESTDO_DEUDA_ANULADA | VARCHAR2(2) | '04' | DVA_ESTDO anulada. |
| C_ESTDO_SNSTRO_INICIAL | VARCHAR2(2) | '01' | Estado inicial del aviso. |
| C_ESTDO_SNSTRO_PAGOS_EFECTUADOS | VARCHAR2(2) | '02' | Estado que impide anular. |
| C_ESTDO_SNSTRO_ANULADO | VARCHAR2(2) | '06' | Estado de aviso anulado. |
| C_ESTDO_PGO_INICIAL | VARCHAR2(2) | '00' | Estado de pago inicial. |
| C_ESTDO_PGO_ANULADO | VARCHAR2(2) | '02' | Estado de pago anulado. |
| C_ESTDO_PGO_OBJETADO | VARCHAR2(2) | '03' | Estado de pago objetado. |
| C_ESTDO_SNSTRO_OBJETADO | VARCHAR2(2) | '09' | Estado de siniestro objetado. |
| C_TPO_CBRNZA_INICIAL | VARCHAR2(1) | 'C' | Tipo de cobranza inicial. |
| C_CAUSA_DEFECTO | VARCHAR2(2) | '01' | Causa por defecto. |
| C_ESTDO_AMPARO_INICIAL | VARCHAR2(2) | '02' | AMS_ESTDO inicial. |
| C_ESTDO_VALOR_INICIAL | VARCHAR2(2) | '02' | VSN_ESTDO inicial. |
| C_LQDCION_VALOR | VARCHAR2(2) | '02' | VSN_LQDCION por defecto. |
| C_ESTDO_LQDCION_PAGADA | VARCHAR2(2) | '03' | LQT_ESTDO_LQDCION pagada. |
| C_ESTDO_LQDCION_ANULADA | VARCHAR2(2) | '02' | LQT_ESTDO_LQDCION anulada. |
| C_ESTDO_COBRANZA_ANULADA | VARCHAR2(2) | '03' | CSC_ESTDO_CBRANZA anulado. |
| C_DSCRPCION_AUMENTO | VARCHAR2(1) | 'A' | Marca de aviso con aumento. |
| C_MARCA_DESEMPLEO | VARCHAR2(1) | 'D' | Marca de poliza de desempleo. |
| C_TPO_POLIZA_INDIVIDUAL | VARCHAR2(1) | 'I' | POL_TPOPLZA individual. |
| C_TPO_POLIZA_RESERVA | VARCHAR2(1) | 'C' | POL_TPOPLZA que genera reserva. |
| C_TPO_TARIFA_MENSUAL | VARCHAR2(1) | 'M' | TAP_TPO_TSA mensual. |
| C_TPO_TARIFA_DEFECTO | VARCHAR2(1) | 'U' | Tarifa asumida si no existe. |
| C_TPO_NIT_PRINCIPAL | VARCHAR2(1) | 'P' | Arrendatario principal. |
| C_TPO_NIT_INQUILINO | VARCHAR2(1) | 'I' | Inquilino. |
| C_TPO_DIRECCION_ESTUDIO | VARCHAR2(1) | 'E' | DI_TPO_DRCCION estudio. |
| C_TPO_DIRECCION_RIESGO | VARCHAR2(1) | 'R' | DI_TPO_DRCCION riesgo. |
| C_AREA_ARCHIVO | VARCHAR2(2) | '14' | Area de archivo en SLCTDES_ENVIAR_AREAS. |
| C_PARAM_MODULO_CIUDAD | VARCHAR2(2) | '6' | PAR_MDLO de la ciudad principal. |
| C_PARAM_CODIGO_CIUDAD | VARCHAR2(2) | '3' | PAR_CDGO de la ciudad principal. |
| C_FORMA_DESOCUPACION | VARCHAR2(10) | 'IDSCPCION' | Forma para FUN_PERMISO_USUARIO. |
| C_ORIGEN_DEUDA_GENERADA | VARCHAR2(1) | 'G' | VLD_ORGEN generado. |
| C_NMRO_PGOS_RECUPERACION | NUMBER | 0 | VLD_NMRO_PGOS de RE01/RE02 (RN-080). |
| C_NMRO_PGOS_CONCEPTO | NUMBER | 1 | VLD_NMRO_PGOS de FU_ACTUALIZA_DEUDA (RN-NEW-99). |
| C_NMRO_PGOS_FALTANTE | NUMBER | 2 | VLD_NMRO_PGOS de conceptos faltantes (RN-178). |
| C_DIAS_MORA_MAXIMOS | NUMBER | 180 | Antiguedad maxima de la mora (RN-022). |
| C_DIAS_MES_COMERCIAL | NUMBER | 30 | Dias de un periodo. |
| C_MAX_PERIODOS_INDEMNIZABLES | NUMBER | 2 | Maximo de periodos indemnizables (RN-128). |
| C_PERIODOS_DEFECTO | NUMBER | 2 | GLOBAL.PERIODOS por defecto (RN-111). |
| C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO | NUMBER | 6 | RN-037-B. |
| C_DIA_CORTE_FRACCIONADO | NUMBER | 15 | Dia de corte del siniestro fraccionado (RN-128-B). |
| C_PARAM_OBJECION_TIPO | VARCHAR2(2) | '03' | Parametro de PKG_OBJETAR_SUBSANAR (RN-163). |
| C_PARAM_OBJECION_OBJETA | VARCHAR2(1) | 'S' | Parametro OBJETA (RN-163). |

## Llamadas a otros paquetes

| paquete | procedimiento | firma | reglas | descripcion |
|---|---|---|---|---|
| PKG_LQDCN_SNSTROS | PRC_GENERAR_LIQUIDACION | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO | RN-174-B, RN-NEW-91 | Genera la liquidacion de un concepto 01 o 02. Se invoca con P_CONFIRMAR => FALSE. |
| PKG_LQDCN_SNSTROS | PRC_CAMBIAR_LIQUIDACION | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO | RN-NEW-91 | Cambia la liquidacion cuando cambia el avisado de un concepto en aviso con aumento. |
| PKG_LQDCN_SNSTROS | PRC_BORRAR_LIQUIDACION_CONCEPTO | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO | RN-183-A, RN-229 | Borra aumentos y liquidaciones del concepto, despues de borrar la fila de VLRES_SNSTROS. |
| PKG_LQDCN_SNSTROS | PRC_VALIDAR_CUOTA | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO | RN-NEW-102 | Asegura el aumento 02 de cada aumento 01 antes de generar la deuda. |
| PKG_LQDCN_SNSTROS | PRC_CAMBIAR_SEGURO | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_CONFIRMAR IN BOOLEAN, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO | RN-NEW-91 | Cambio de seguro por aumento al cambiar el avisado de un concepto 01 o 02 (no pasa por la validacion de edicion). |
| PKG_LQDCN_SNSTROS | PRC_VALIDAR_EDICION_CONCEPTO | P_ENTRADA IN PKG_LQDCN_SNSTROS.T_ENTRADA, P_RESULTADO OUT PKG_LQDCN_SNSTROS.T_RESULTADO |  | Solo lectura. Rechaza la edicion directa de un concepto registrado con avisado distinto (DA-19). |

## Códigos de resultado

| codigo | constante | categoria | http | reglas | descripcion |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 | RN-NEW-49 | Operacion exitosa. |
| 1001 | C_ERR_ENTRADA_INVALIDA | VALIDACION | 400 | RN-046 | Campo obligatorio ausente o fuera de rango. |
| 1002 | C_ERR_SOLICITUD_INVALIDA | VALIDACION | 400 | RN-011 | La solicitud es invalida. |
| 1003 | C_ERR_SOLICITUD_NO_ESTUDIADA | VALIDACION | 400 | RN-073, RN-014, RN-118 | Solicitud sin arrendatario o nunca estudiada. |
| 1004 | C_ERR_POLIZA_OTRA_SUCURSAL | VALIDACION | 400 | RN-015, RN-NEW-82 | Poliza de otra sucursal o sin vigencia en SIMON. |
| 1005 | C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE | VALIDACION | 400 | RN-016 | Poliza individual no vigente. |
| 1006 | C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO | VALIDACION | 400 | RN-017 | Poliza individual sin primas canceladas. |
| 1007 | C_ERR_ARRENDATARIO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-17 | El arrendatario no existe. |
| 1008 | C_ERR_POLIZA_PROVISORIA | VALIDACION | 400 | RN-028-A | Poliza provisoria. |
| 1009 | C_ERR_POLIZA_ANULADA | VALIDACION | 400 | RN-028-B | Poliza anulada. |
| 1010 | C_ERR_FECHA_AVISO_FUTURA | VALIDACION | 400 | RN-021 | Fecha de aviso mayor a la actual. |
| 1011 | C_ERR_FECHA_VIGENCIA_INDIVIDUAL | VALIDACION | 400 | RN-029-A, RN-029-B | Rango de cobro incompatible con fin de vigencia. |
| 1012 | C_ERR_MORA_MUY_ANTIGUA | VALIDACION | 400 | RN-022 | Mora anterior a 180 dias. |
| 1013 | C_ERR_MORA_MAYOR_AVISO | VALIDACION | 400 | RN-023 | Mora posterior a la fecha de aviso. |
| 1014 | C_ERR_MORA_ANTERIOR_INGRESO | VALIDACION | 400 | RN-024 | Mora anterior al ingreso al seguro. |
| 1015 | C_ERR_FECHA_PAGO_NO_ENCONTRADA | VALIDACION | 400 | RN-030, RN-NEW-06, RN-NEW-22 | Fecha de pago no encontrada. |
| 1016 | C_ERR_DIA_MORA_DIFERENTE_VIGENCIA | VALIDACION | 400 | RN-140 | Dia de mora distinto al de vigencia SIMON. |
| 1017 | C_ERR_FECHA_AVISO_DIFERENTE | VALIDACION | 400 | RN-146 | Fecha de aviso del siniestro distinta a la digitada. |
| 1018 | C_ERR_FECHA_DESDE_LIQUIDACION | VALIDACION | 400 | RN-147 | Fecha desde de liquidacion distinta a la mora. |
| 1019 | C_ERR_AMPARO_NO_VIGENTE | VALIDACION | 400 | RN-263-A | Amparo 02 o 03 no vigente para siniestro. |
| 1020 | C_ERR_AMPARO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-081, RN-263-B, RN-NEW-07 | Amparo inexistente o no vigente en producto. |
| 1021 | C_ERR_INMUEBLE_NO_DESOCUPADO | VALIDACION | 400 | RN-069 | Amparo adicional exige inmueble desocupado. |
| 1022 | C_ERR_CONCEPTO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-121, RN-NEW-90 | Concepto inexistente o no permitido para el amparo. |
| 1023 | C_ERR_CONCEPTO_YA_REGISTRADO | CONFLICTO | 409 | RN-123 | Concepto registrado en otro aviso de la misma mora. |
| 1024 | C_ERR_RECUPERACION_POLIZA_NO_SIMON | VALIDACION | 400 | RN-083 | Poliza no SIMON no admite recuperacion. |
| 1025 | C_ERR_RECUPERACION_DESEMPLEO | VALIDACION | 400 | RN-084 | Poliza de desempleo no admite recuperacion. |
| 1026 | C_ERR_RECUPERACION_EN_CERO | VALIDACION | 400 | RN-NEW-34 | Recuperacion con avisado en cero. |
| 1027 | C_ERR_FECHA_DESDE_CONCEPTO | VALIDACION | 400 | RN-088, RN-089 | Fecha desde del concepto invalida. |
| 1028 | C_ERR_FECHA_HASTA_CONCEPTO | VALIDACION | 400 | RN-090, RN-091-A, RN-091-B | Fecha hasta del concepto invalida. |
| 1029 | C_ERR_SIN_RECUPERACION_MENSUAL | VALIDACION | 400 | RN-172 | Concepto sin recuperacion mensual base. |
| 1030 | C_ERR_PERIODOS_INVALIDOS | VALIDACION | 400 | RN-NEW-103 | Periodos deben ser mayores que cero. |
| 1031 | C_ERR_VALORES_EN_CERO | VALIDACION | 400 | RN-032 | Aviso con avisado y constituido en cero. |
| 1032 | C_ERR_CAUSA_NO_EXISTE | NO_ENCONTRADO | 404 | RN-262-A, RN-262-B | Causa inexistente para el ramo. |
| 1033 | C_ERR_DIRECCION_INMUEBLE | VALIDACION | 400 | RN-236 | Direccion del inmueble requerida. |
| 1034 | C_ERR_PERIODOS_FRACCIONADO | VALIDACION | 422 | RN-132 | Periodos no recortables en siniestro fraccionado. |
| 1035 | C_ERR_FECHA_RETIRO_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-116-A, RN-116-B | Sin fecha de retiro del riesgo. |
| 1036 | C_ERR_SIN_CONCEPTOS | VALIDACION | 400 | RN-NEW-104 | El siniestro no puede quedar sin conceptos. |
| 1037 | C_ERR_SIN_VALOR_AVISADO_BASICO | VALIDACION | 400 | RN-078-A | Sin valor avisado del amparo basico. |
| 1038 | C_ERR_AVISO_SIN_AMPARO_BASICO | VALIDACION | 400 | RN-069 | El aviso no tiene el amparo 01 o la deuda no tiene fecha de desocupacion. |
| 1039 | C_ERR_CAMPOS_NO_MODIFICABLES | VALIDACION | 400 | RN-NEW-52 | Poliza o ramo de un aviso no se modifican. |
| 1101 | C_ERR_SINIESTRO_DOBLE | CONFLICTO | 409 | RN-031, RN-NEW-35, RN-NEW-36 | Siniestro doblemente reportado. |
| 1102 | C_ERR_SINIESTRO_YA_EXISTE | CONFLICTO | 409 | RN-012, RN-025 | Ya existe siniestro con la solicitud y mora. |
| 1103 | C_ERR_MORA_MAS_RECIENTE | CONFLICTO | 409 | RN-026 | Existe siniestro con mora mas reciente. |
| 1104 | C_ERR_RANGO_YA_PAGADO | CONFLICTO | 409 | RN-027-A | Rango de mora pagado en otro siniestro. |
| 1105 | C_ERR_ABONOS_INQUILINO | CONFLICTO | 409 | RN-043 | Inquilino con abonos, no se anula. |
| 1106 | C_ERR_PAGOS_INMOBILIARIA | CONFLICTO | 409 | RN-044 | Pagos a la inmobiliaria, no se anula. |
| 1107 | C_ERR_PAGOS_EFECTUADOS | CONFLICTO | 409 | RN-045 | Siniestro con pagos efectuados. |
| 1108 | C_ERR_SINIESTRO_OBJETADO | CONFLICTO | 409 | RN-181 | Siniestro objetado, no se borra el concepto. |
| 1109 | C_ERR_CONCEPTO_EN_RECIBO | CONFLICTO | 409 | RN-182 | Concepto en recibo de caja. |
| 1110 | C_ERR_SIN_ARRENDATARIOS_DEUDA | CONFLICTO | 409 | RN-239-B | Sin arrendatarios asociados a la deuda. |
| 1111 | C_ERR_REGISTRO_DUPLICADO | CONFLICTO | 409 | RN-254-A, RN-254-B, RN-254-C, RN-256-A | Violacion de llave primaria. |
| 1112 | C_ERR_BORRADO_CON_HIJOS | CONFLICTO | 409 | RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E, RN-252-F, RN-252-G, RN-107-A, RN-107-B, RN-107-C, RN-107-D | Registro con dependientes. |
| 1113 | C_ERR_RAMO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-250 | El ramo no existe. |
| 1114 | C_ERR_ERROR_BD_USUARIO | CONFLICTO | 409 | RN-256-B | Error de negocio lanzado por un trigger o rutina (ORA-20000 a 20999). |
| 1201 | C_ERR_SINIESTRO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-232 | El siniestro no existe. |
| 1202 | C_ERR_FECHA_AUMENTO_RIESGO | NO_ENCONTRADO | 404 | RN-134 | Sin fecha de aumento del riesgo. |
| 1203 | C_ERR_PARAMETRO_CIUDAD | NO_ENCONTRADO | 404 | RN-237-A, RN-237-B | Sin parametro de ciudad principal. |
| 1204 | C_ERR_DEUDA_NO_GENERADA | NO_ENCONTRADO | 404 | RN-151, RN-152, RN-NEW-100, RN-150 | La deuda no se genero. |
| 1205 | C_ERR_CONSULTA_PERIODO | NO_ENCONTRADO | 404 | RN-NEW-81 | Error consultando el periodo contable. |
| 1301 | C_ERR_ANULACION_FALLIDA | VALIDACION | 422 | RN-041, RN-234-A, RN-234-B, RN-234-C, RN-234-D, RN-047 | Fallo un paso de la anulacion. |
| 1302 | C_ERR_CONSECUTIVO_SINIESTRO | VALIDACION | 422 | RN-033, RN-204 | Error en el consecutivo del siniestro. |
| 1303 | C_ERR_RESERVA | VALIDACION | 422 | RN-167 | Error al ingresar la reserva. |
| 1304 | C_ERR_OBJECION | VALIDACION | 422 | RN-163 | Error al objetar el siniestro. |
| 1305 | C_ERR_LIQUIDACION | VALIDACION | 422 | RN-174-B, RN-NEW-91, RN-NEW-102, RN-229 | Rechazo del paquete de liquidacion. |
| 1306 | C_ERR_BORRAR_DEUDA_CONCEPTO | VALIDACION | 422 | RN-183-A | No se pudo borrar la deuda del concepto. |
| 1307 | C_ERR_PERSISTENCIA_DESFASE | VALIDACION | 422 | RN-078-B, RN-079-B, RN-202, RN-080 | Error guardando recuperacion por desfase. |
| 1308 | C_ERR_PERSISTENCIA_ARRENDATARIOS | VALIDACION | 422 | RN-NEW-55, RN-238-A, RN-238-B, RN-240-A, RN-240-B, RN-240-C, RN-NEW-50, RN-239-A, RN-NEW-54 | Error asociando arrendatarios o direccion. |
| 1309 | C_ERR_PERSISTENCIA_VALORES | VALIDACION | 422 | RN-173-A, RN-173-B, RN-174-A, RN-175, RN-176-A, RN-176-B, RN-177, RN-178, RN-148, RN-149, RN-154, RN-NEW-99, RN-179, RN-180, RN-155-B | Error guardando valores, aumentos o deuda. |
| 2001 | C_ERR_DEP_PAGO_POLIZA | DEPENDENCIA | 503 | RN-NEW-15 | Error consultando el pago de la poliza individual. |
| 2002 | C_ERR_DEP_POLIZA_PROVISORIA | DEPENDENCIA | 503 | RN-NEW-29 | Error consultando si la poliza es provisoria. |
| 2003 | C_ERR_DEP_CONEXION | DEPENDENCIA | 503 |  | Conexion perdida (ORA-03114). |
| 3001 | C_ERR_CONSULTA_PAGOS_INQUILINO | INTERNO | 500 | RN-NEW-47 | Error consultando pagos del inquilino. |
| 3002 | C_ERR_CONSULTA_PAGOS_INMOBILIARIA | INTERNO | 500 | RN-NEW-48 | Error consultando pagos a la inmobiliaria. |
| 3003 | C_ERR_CONSULTA_POLIZA | INTERNO | 500 | RN-141 | Error en la consulta de la poliza. |
| 3004 | C_ERR_CONSULTA_VALORES_SEGURO | INTERNO | 500 | RN-NEW-101 | Error consultando valores del seguro e indemnizaciones. |
| 3005 | C_ERR_PERSISTENCIA_GENERICA | INTERNO | 500 | RN-NEW-19, RN-NEW-46, RN-105-B | Error no esperado al validar o guardar. |
| 9999 | C_ERR_INTERNO | INTERNO | 500 |  | Error interno no clasificado. |
| 5001 | C_NTF_SOLICITUD_RETIRADA | NOTIFICACION | 200 | RN-115 | La solicitud se encuentra retirada. |
| 5002 | C_NTF_CAMBIO_ARRENDATARIOS | NOTIFICACION | 200 | RN-074 | Cambios de arrendatarios en operacion. |
| 5003 | C_NTF_CONTRATO_REVISADO | NOTIFICACION | 200 | RN-NEW-18 | Contrato ya revisado y aprobado. |
| 5004 | C_NTF_POLIZA_DESEMPLEO | NOTIFICACION | 200 | RN-018 | Solicitud con poliza de desempleo. |
| 5005 | C_NTF_PERIODO_CARENCIA | NOTIFICACION | 200 | RN-019 | Solicitud en periodo de carencia. |
| 5006 | C_NTF_OBJETADO_EXISTENTE | NOTIFICACION | 200 | RN-NEW-21 | Existe siniestro objetado. |
| 5007 | C_NTF_MISMA_MORA | NOTIFICACION | 200 | RN-NEW-33 | Existe siniestro con la misma mora. |
| 5008 | C_NTF_ACTUALIZA_MORA | NOTIFICACION | 200 | RN-268 | Se actualizara la fecha de mora. |
| 5009 | C_NTF_TARIFA_NO_EXISTE | NOTIFICACION | 200 | RN-NEW-08 | La tarifa no existe; se asume U. |
| 5010 | C_NTF_CAUSA_NO_EXISTE | NOTIFICACION | 200 | RN-NEW-03 | Causa sin descripcion para el ramo. |
| 5011 | C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA | NOTIFICACION | 200 | RN-NEW-53 | Sin direccion de estudio. |
| 5012 | C_NTF_SOLICITUD_NO_EN_SEGURO | NOTIFICACION | 200 | RN-NEW-65 | Solicitud estudiada, no esta en el seguro. |
| 5013 | C_NTF_SEGURO_NO_VIGENTE_MORA | NOTIFICACION | 200 | RN-125 | Seguro no vigente en la mora. |
| 5014 | C_NTF_CAMBIO_PERIODOS_RETIRO | NOTIFICACION | 200 | RN-086 | No puede cambiar periodos por retiro. |
| 5015 | C_NTF_CLIENTE_RESTRINGIDO | NOTIFICACION | 200 | RN-235-A, RN-235-B, RN-235-C | Arrendatario restringido. |
| 5016 | C_NTF_OBJETACION_COBERTURA | NOTIFICACION | 200 | RN-162 | Siniestro objetado por cobertura de indemnizacion. |
| 5017 | C_NTF_INMUEBLE_DESOCUPADO | NOTIFICACION | 200 | RN-067 | El inmueble ya fue desocupado. |
| 5018 | C_NTF_SIN_PERMISO_DESOCUPAR | NOTIFICACION | 200 | RN-068 | Sin permiso para desocupar. |
| 5019 | C_NTF_SOLICITUD_SIN_ESTUDIO | NOTIFICACION | 200 | RN-NEW-25 | La solicitud digitada no existe en estudios. |
| 5020 | C_NTF_RESPONSABLE_COBRO_ACTUALIZADO | NOTIFICACION | 200 | RN-155-A | Informacion de ubicacion actualizada. |

## Procedimientos

| seccion | nombre | visibilidad | reglas | sentencias_sql | llama_a | descripcion |
|---|---|---|---|---|---|---|
| 1 | FUN_CATEGORIA | privado |  | 0 |  | Deriva la categoria del codigo de resultado. |
| 1 | FUN_ES_AMPARO_ADICIONAL | privado | RN-082 | 0 |  | Un amparo es adicional si su codigo esta en 02 a 05; reemplaza GLOBAL.ADICIONALES. |
| 1 | PRC_AGREGAR_ADVERTENCIA | privado |  | 0 |  | Agrega una notificacion a la lista del contexto; la operacion continua. |
| 1 | PRC_INICIALIZAR_CONTEXTO | privado | RN-NEW-62 | 0 |  | Inicia el contexto: modo generacion, solicitud tratada como retirada y acumulados de sumarios en cero. |
| 1 | PRC_LOG | privado |  | 0 |  | Trazabilidad con DBMS_APPLICATION_INFO.SET_CLIENT_INFO; detalle tecnico solo al log. |
| 1 | PRC_MAPEAR_ERROR_USUARIO_BD | privado | RN-256-B | 0 | PRC_SET_ERROR, PRC_LOG | Errores ORA-20000 a ORA-20999 de triggers y rutinas se devuelven como error de negocio con su primer mensaje saneado. |
| 1 | PRC_MAPEAR_EXCEPCION | privado |  | 0 | PRC_MAPEAR_PK_DUPLICADA, PRC_MAPEAR_FK_AVISO_HIJOS_1, PRC_MAPEAR_FK_AVISO_HIJOS_2, PRC_MAPEAR_FK_AMPARO_HIJOS, PRC_MAPEAR_ERROR_USUARIO_BD, PRC_SET_ERROR, PRC_LOG | Despacha una excepcion Oracle al mapeo por familia; -3114 a dependencia; resto a error interno generico. |
| 1 | PRC_MAPEAR_FK_AMPARO_HIJOS | privado | RN-107-A, RN-107-B, RN-107-C, RN-107-D | 0 | PRC_SET_ERROR | Traduce ORA-02292 de VSN_AMS_FK, VPE_AMS_FK, VLD_AMS_FK y VAJ_AMS_FK. |
| 1 | PRC_MAPEAR_FK_AVISO_HIJOS_1 | privado | RN-252-A, RN-252-B, RN-252-C, RN-252-D, RN-252-E | 0 | PRC_SET_ERROR | Traduce ORA-02292 de SAL_SNA_FK, PES_SNA_FK, OBS_SNA_FK, LQS_SNA_FK y CND_SNA_FK. |
| 1 | PRC_MAPEAR_FK_AVISO_HIJOS_2 | privado | RN-252-F, RN-252-G, RN-250 | 0 | PRC_SET_ERROR | Traduce ORA-02292 de AMS_SNA_FK y AJS_SNA_FK y ORA-02291 de SNA_RMO_FK. |
| 1 | PRC_MAPEAR_PK_DUPLICADA | privado | RN-254-A, RN-254-B, RN-254-C, RN-256-A | 0 | PRC_SET_ERROR, PRC_LOG | Traduce ORA-00001 por constraint (SNA_PK, AMS_PK, VSN_PK, otra) y ORA-02290 a codigo de resultado. |
| 1 | PRC_SET_ERROR | privado |  | 0 | FUN_CATEGORIA | Deja T_RESULTADO con codigo, categoria derivada, mensaje saneado y regla. |
| 1 | PRC_SET_OK | privado |  | 0 |  | Deja T_RESULTADO en OK con mensaje. |
| 2 | PRC_CARGAR_ARRENDATARIOS_CONSULTA | privado | RN-051-A, RN-051-B, RN-052, RN-053, RN-NEW-12 | 3 | PRC_LOG | Arrendatarios vigentes si hay riesgo vigente; si no, los del ultimo retiro (fila mas reciente, RRN_TPO_NIT DESC); solo lectura. |
| 2 | PRC_CARGAR_ARRENDATARIO_PRINCIPAL | privado | RN-073, RN-014, RN-NEW-01 | 0 | PRC_SET_ERROR, PRC_LOG | IBUSCA_ARRENDATARIO: sin arrendatario la solicitud no ha sido estudiada; con arrendatario carga la persona titular. |
| 2 | PRC_CARGAR_AVISOS_CONSULTA | privado | RN-072, RN-NEW-04, RN-NEW-05, RN-NEW-13 | 2 | PRC_CARGAR_FECHA_PAGO | Avisos con estado de pago 00 o 03, fecha de aviso del primero, poliza y sumarios de avisado y constituido. |
| 2 | PRC_CARGAR_AVISO_EXISTENTE | privado | RN-232, RN-NEW-30 | 2 | PRC_SET_ERROR | Lee el aviso por SNA_PK y la deuda vigente; la mora almacenada es ANT_FCHA_MRA; poliza tomada del aviso. |
| 2 | PRC_CARGAR_AVISO_OBJETADO | privado | RN-NEW-21 | 1 | PRC_AGREGAR_ADVERTENCIA | Advierte si hay aviso de la solicitud con estado 09 y pago 03 (fecha de aviso maxima). |
| 2 | PRC_CARGAR_CAMBIOS_ARRENDATARIOS | privado | RN-074, RN-NEW-18 | 2 | PRC_AGREGAR_ADVERTENCIA | Advierte cambios en RSGOS_SGMNTO y contrato revisado en DTLLE_DCMNTOS_SNSTRO. |
| 2 | PRC_CARGAR_CONCEPTOS_CONSULTA | privado | RN-NEW-09, RN-NEW-10, RN-NEW-11 | 1 |  | Conceptos del aviso con valor mensual = total / VSN_PRDOS (recuperacion R sin dividir el constituido) y asegurado con F_VALORES_ASEGURADOS. |
| 2 | PRC_CARGAR_DATOS_POLIZA | privado | RN-015 | 1 | PRC_SET_ERROR, PRC_LOG | Lee PLZAS por poliza, clase, ramo, sucursal y compania de entrada; carga tipo, estado, vigencias y poliza SIMON. |
| 2 | PRC_CARGAR_DEUDA_CONSULTA | privado | RN-270, RN-071 | 1 |  | Deudas de la solicitud recibida con DVA_ESTDO = 01 (la anulada no aparece). |
| 2 | PRC_CARGAR_DIRECCION_ESTUDIO | privado | RN-NEW-53 | 1 | PRC_AGREGAR_ADVERTENCIA | Direccion de estudio (tipo E) cuando no se informa la del inmueble; sin fila advierte. |
| 2 | PRC_CARGAR_ESTUDIO_SOLICITUD | privado | RN-118, RN-NEW-65, RN-NEW-25 | 1 | PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA | BUSCA_ESTUDIO: SLCTDES_ESTDIOS con ARRNDTRIOS; sin fila rechaza; sin seguro toma poliza del estudio y marca direccion requerida. |
| 2 | PRC_CARGAR_FECHA_AUMENTO_RIESGO | privado | RN-134 | 1 | PRC_SET_ERROR, PRC_LOG | Fecha de aumento del valor asegurado del amparo 01 en RSGOS_VGNTES_AMPRO; cualquier error aborta. |
| 2 | PRC_CARGAR_FECHA_PAGO | privado | RN-NEW-22, RN-030, RN-NEW-06 | 0 | PRC_SET_ERROR, PRC_LOG | PKG_SINIESTROS.FUN_FCHA_PAGO: fecha de pago y periodo; error o fecha nula rechaza. |
| 2 | PRC_CARGAR_FECHA_RETIRO | privado | RN-116-A, RN-116-B | 1 | PRC_SET_ERROR, PRC_LOG | Fecha de retiro: REN_FCHA_NVDAD de la novedad 02 del amparo 01 del certificado del recibo. |
| 2 | PRC_CARGAR_MARCAS_DESEMPLEO | privado | RN-018, RN-019, RN-020-A, RN-020-B | 2 | PRC_AGREGAR_ADVERTENCIA, PRC_LOG | Poliza de desempleo vigente, periodo de carencia y arrendatario de referencia P o I; errores dejan POLDESEMPLEO en N. |
| 2 | PRC_CARGAR_PERIODO_CONTABLE | privado | RN-NEW-80, RN-NEW-81 | 0 | PRC_SET_ERROR, PRC_LOG | TRAER_PERIODOS: periodo contable y PERIODOS = ROUND(DIAS/30) con FU_RESTA_MES30; devuelve tambien V_PRDO. |
| 2 | PRC_CARGAR_POLIZA_SOLICITUD | privado | RN-NEW-02, RN-NEW-14, RN-NEW-16, RN-NEW-17 | 2 | PRC_SET_ERROR, PRC_LOG | IBUSCA_POLIZA; si no resuelve toma poliza de SLCTDES_ESTDIOS con clase y ramo de configuracion y arrendatario de ARRNDTRIOS. |
| 2 | PRC_CARGAR_RIESGO_VIGENTE | privado | RN-115 | 2 | PRC_AGREGAR_ADVERTENCIA | Lee RSGOS_VGNTES; sin fila advierte retiro y busca el riesgo de recibos a la mora (MAX RIR_FCHA_MDFCCION). |
| 2 | PRC_CARGAR_SIGNIFICADOS_ESTADO | privado | RN-075-A, RN-075-B, RN-075-C | 1 |  | Significado de estado de siniestro, de pago y de amparo en CG_REF_CODES; inexistente queda NULL. |
| 2 | PRC_CARGAR_TIPO_TARIFA_AMPARO | privado | RN-NEW-08 | 1 | PRC_AGREGAR_ADVERTENCIA | TAP_TPO_TSA del amparo, ramo, sucursal y compania de entrada; sin fila asume U y advierte. |
| 2 | PRC_RECONCILIAR_POLIZA_CESION | privado | RN-NEW-27, RN-NEW-28 | 2 | PRC_SET_ERROR | Si la poliza de RSGOS_VGNTES difiere se usa esa; luego lee POL_POLIZA_SIMON de PLZAS. |
| 3 | PRC_ARMAR_ENTRADA_LIQUIDACION | privado |  | 0 |  | Arma PKG_LQDCN_SNSTROS.T_ENTRADA con usuario, solicitud, siniestro, ramo, mora, amparo, concepto, avisado, avisado previo y banderas. |
| 3 | PRC_ASIGNAR_CONSECUTIVO | privado | RN-033, RN-204 | 0 | PRC_SET_ERROR, PRC_LOG | Numero de siniestro por ramo con F_NMRCION_SNSTROS si el aviso no lo tiene. |
| 3 | PRC_CALCULAR_ACUMULADOS_CONCEPTOS | privado | RN-NEW-89 | 0 |  | Acumulados de amparo, aviso y deuda desde los conceptos recibidos (sin valores previos de pantalla). |
| 3 | PRC_CALCULAR_ACUMULADOS_DESFASE | privado | RN-NEW-84 | 0 |  | Ajusta acumulados de avisado: suma el desfase; si cambio, resta el previo (valor contra valor). |
| 3 | PRC_CALCULAR_AJUSTE_CANON_CUOTA | privado | RN-NEW-101 | 2 | PRC_SET_ERROR, PRC_LOG | VALIDA_SEGURO_INDEMNIZA: SUM(AMN_VLOR) contra RVL_VLOR para canon y cuota; decide si hay ajuste. |
| 3 | PRC_CALCULAR_CONCEPTOS_DESFASE | privado | RN-079-A, RN-200, RN-201, RN-NEW-85 | 1 | PRC_SET_ERROR | CALCULAR_DESFASE: por concepto 01 y 02 del riesgo vigente, RE01 o RE02, valor = (dias/30) x RVL_VLOR y periodos = dias/30. |
| 3 | PRC_CALCULAR_DEUDA_POR_CONCEPTO | privado | RN-NEW-97, RN-NEW-98 | 2 | PRC_LOG | Valor de deuda por concepto y reparto secuencial de lo pagado afianzado previo. |
| 3 | PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO | privado | RN-037-A, RN-037-B | 0 |  | SNA_MARCA_POLIZA y SNA_MARCA_OPERA_SNSTRO con FUN_TIENE_FECHA_SINIDES y mas de 6 meses redondeados. |
| 3 | PRC_CALCULAR_RANGO_COBRO | privado | RN-NEW-23, RN-NEW-24 | 0 | FUN_ES_AMPARO_ADICIONAL | Rango de cobro: HSTA = ultimo dia del mes de aviso, DSDE = primer dia del mes anterior; mora propuesta; en amparo adicional mora = aviso. |
| 3 | PRC_CALCULAR_RESERVA | privado | RN-164, RN-165, RN-166 | 1 |  | Solo polizas tipo C; reserva = suma de asegurado de conceptos 01 y 02; solo si es distinta de cero. |
| 3 | PRC_CALCULAR_TOTALES_CONCEPTO | privado | RN-085, RN-092-A, RN-092-B, RN-171 | 1 | PRC_SET_ERROR | Totales = mensual x periodos; constituido de R = avisado / periodos; con aviso A solo queda el valor inicial. |
| 3 | PRC_CALCULAR_VENCIMIENTO_LIMITE | privado | RN-160, RN-161 | 1 | PRC_LOG | Vencimiento del limite de cobertura (HIST_LIMITES_COB_INDEM tipo C, ultimo); error o ausencia dejan NULL y se registra en el log. |
| 3 | PRC_MARCAR_AVISO_AUMENTO | privado | RN-036 | 0 |  | SNA_DSCRPCION_ESTDO = A si VLOR1 y VLOR2 son no nulos, distintos y distintos de cero. |
| 3 | PRC_PREPARAR_AUDITORIA_AVISO | privado | RN-NEW-43, RN-NEW-44 | 0 | PRC_LOG | Certificado con BUSCAR_CERTIFICADO; usuario de entrada y SYSDATE; ultimo pago NULL. |
| 3 | PRC_PREPARAR_DATOS_AMPARO | privado | RN-100, RN-101, RN-102-A, RN-102-B | 0 |  | El amparo hereda la clave del aviso; causa del aviso por defecto; pagado 0 y estado 02; auditoria con usuario de entrada. |
| 3 | PRC_PREPARAR_DATOS_AVISO | privado | RN-035-A, RN-035-B, RN-NEW-41, RN-NEW-42, RN-NEW-45 | 0 |  | Defaults del aviso: estados 01 y 00, tipo de cobranza C, valores en cero, herencia de solicitud, mora y poliza; cobrador NULL. |
| 3 | PRC_PREPARAR_DATOS_CONCEPTO | privado | RN-NEW-92 | 0 |  | Defaults de VLRES_SNSTROS: claves del amparo, liquidacion 02, fecha de reporte = aviso, estado 02, usuario de entrada. |
| 3 | PRC_PREPARAR_DATOS_DEUDA | privado | RN-269-A, RN-269-B | 0 |  | Defaults de la deuda: desocupacion, ultimo pago y cartas NULL; reportado N; usuario de entrada y SYSDATE. |
| 3 | PRC_RECHAZAR_DOBLE_REPORTE | privado | RN-031 | 0 | PRC_SET_ERROR | Si SNSTRO_DOBLE = S rechaza antes de escribir deuda, aviso, amparos o valores. |
| 3 | PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO | privado | RN-NEW-57, RN-NEW-54 | 2 | PRC_SET_ERROR, PRC_LOG | NRO_SOL: solicitud del arrendatario en ARRNDTRIOS con estado A o V segun principal; error es bloqueante. |
| 3 | PRC_VALIDAR_AMPARO_ADICIONAL | privado | RN-069 | 1 | PRC_SET_ERROR, FUN_ES_AMPARO_ADICIONAL | Amparos adicionales: el aviso ya tiene el amparo 01 y la deuda tiene fecha de desocupacion. |
| 3 | PRC_VALIDAR_AMPARO_ENTRADA | privado | RN-263-A, RN-081, RN-263-B, RN-NEW-07 | 1 | PRC_SET_ERROR | Amparo 02 y 03 no vigentes; el amparo debe existir en AMPROS_PRDCTO con estado V. |
| 3 | PRC_VALIDAR_BORRADO_CONCEPTO | privado | RN-181, RN-182 | 2 | PRC_SET_ERROR | No se borra el concepto de un siniestro objetado ni si existe en recibo de caja I, M o T. |
| 3 | PRC_VALIDAR_CAUSA | privado | RN-034, RN-262-A, RN-262-B, RN-NEW-03 | 1 | PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA | Causa por defecto 01; debe existir en CAUSAS_SNSTRO para el ramo (rechaza; D-03). |
| 3 | PRC_VALIDAR_COHERENCIA_FECHAS | privado | RN-146, RN-140, RN-141 | 1 | PRC_SET_ERROR, PRC_LOG | Fecha de aviso del aviso igual a la recibida; en poliza SIMON el dia de mora coincide con el de vigencia inicial. |
| 3 | PRC_VALIDAR_CONCEPTOS_MINIMOS | privado | RN-NEW-104 | 1 | PRC_SET_ERROR | El siniestro debe quedar con al menos un concepto (cuenta VLRES_SNSTROS al borrar). |
| 3 | PRC_VALIDAR_CONCEPTO_NO_REGISTRADO | privado | RN-123 | 2 | PRC_SET_ERROR | El concepto no esta en otro aviso vigente de la misma solicitud y mora (estados 03, 04, 06 excluidos). |
| 3 | PRC_VALIDAR_CONCEPTO_PRODUCTO | privado | RN-121, RN-NEW-90, RN-122 | 2 | PRC_SET_ERROR | El concepto existe en VLRES_PRDCTO, esta permitido para ramo y amparo (VLRES_AMPRO_PRDCTO) y define quien provee los valores. |
| 3 | PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA | privado | RN-083, RN-084 | 2 | PRC_SET_ERROR | Poliza no SIMON y poliza de desempleo no admiten conceptos de recuperacion R. |
| 3 | PRC_VALIDAR_DESFASE_MANUAL | privado | RN-078-A, RN-076, RN-077 | 1 | PRC_SET_ERROR | Valor de desfase = (dias/30) x (asegurado 01 + 02); exige valor avisado basico; detecta cambio de dias. |
| 3 | PRC_VALIDAR_DESOCUPACION | privado | RN-067, RN-068 | 0 | PRC_AGREGAR_ADVERTENCIA | Calcula PUEDE_DESOCUPAR: N si ya desocupado o sin permiso IDSCPCION (FUN_PERMISO_USUARIO); notifica sin rechazar (DA-19). |
| 3 | PRC_VALIDAR_DIRECCION_INMUEBLE | privado | RN-236 | 0 | PRC_SET_ERROR | Solicitud estudiada y sin seguro exige direccion del inmueble. |
| 3 | PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO | privado |  | 1 | PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO, PRC_SET_ERROR | Si el concepto existe con avisado distinto, invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO (solo lectura) y rechaza si rechaza. |
| 3 | PRC_VALIDAR_ENTRADA_ANULACION | privado | RN-046 | 0 | PRC_SET_ERROR | La anulacion exige solicitud, mora y siniestro cargados. |
| 3 | PRC_VALIDAR_ENTRADA_BORRADO | privado |  | 0 | PRC_SET_ERROR | Borrar concepto exige siniestro, ramo, amparo, concepto, solicitud y mora. |
| 3 | PRC_VALIDAR_ENTRADA_CONSULTA | privado |  | 0 | PRC_SET_ERROR | Obligatorios, tipos y rangos de la consulta. |
| 3 | PRC_VALIDAR_ENTRADA_REGISTRO | privado |  | 0 | PRC_SET_ERROR, FUN_ES_AMPARO_ADICIONAL | Obligatorios del alta, modificacion o amparo adicional; deduce el modo de la operacion. |
| 3 | PRC_VALIDAR_FECHAS_CONCEPTO | privado | RN-088, RN-089, RN-090, RN-091-A, RN-091-B | 1 | PRC_SET_ERROR | Fechas desde y hasta del concepto segun estado de cuenta S u otro. |
| 3 | PRC_VALIDAR_FECHA_AVISO | privado | RN-021 | 0 | PRC_SET_ERROR | La fecha de aviso no puede ser futura (se rechaza; decision D-02). |
| 3 | PRC_VALIDAR_FECHA_DESDE_LIQUIDACION | privado | RN-147 | 2 | PRC_SET_ERROR | Mantis 68851: con conceptos S, VLDO = N y poliza individual, MIN(LQT_FCHA_DSDE) igual a la mora. |
| 3 | PRC_VALIDAR_MORA_UNICA | privado | RN-025, RN-026 | 2 | PRC_SET_ERROR | Sin aviso previo con solicitud y mora; mora posterior a la del ultimo siniestro con amparo 01. |
| 3 | PRC_VALIDAR_PAGOS_ANULACION | privado | RN-043, RN-NEW-47, RN-044, RN-NEW-48, RN-045 | 2 | PRC_SET_ERROR, PRC_LOG | No se anula con abonos del inquilino, pagos a inmobiliaria o estado de siniestro 02. |
| 3 | PRC_VALIDAR_PAGO_ANTERIOR | privado | RN-027-A, RN-027-B | 1 | PRC_SET_ERROR | PR_VALIDA_PAGO_ANTERIOR: la mora no cae en un rango ya liquidado en estado 03 (cuenta la ultima coincidencia). |
| 3 | PRC_VALIDAR_PERIODOS_CONCEPTO | privado | RN-NEW-103, RN-086 | 0 | PRC_SET_ERROR, PRC_AGREGAR_ADVERTENCIA | VSN_PRDOS mayor que 0 antes de cualquier division; advierte cambio de periodos del canon en retiro. |
| 3 | PRC_VALIDAR_POLIZA_INDIVIDUAL | privado | RN-016, RN-017, RN-NEW-15 | 0 | PRC_SET_ERROR, PRC_LOG | Poliza individual: vigente a la mora y primas pagadas (FUN_VALIDA_PAGO_PLZA <> N). |
| 3 | PRC_VALIDAR_POLIZA_NO_PROVISORIA | privado | RN-028-A, RN-028-B, RN-NEW-29 | 0 | PRC_SET_ERROR, PRC_LOG | Con poliza SIMON: ni provisoria ni anulada; el error de consulta es bloqueante. |
| 3 | PRC_VALIDAR_RANGO_FECHA_MORA | privado | RN-022, RN-023, RN-024 | 0 | PRC_SET_ERROR, PRC_LOG | Mora no anterior a 180 dias, no posterior al aviso y no anterior al ingreso al seguro (FUN_FCHA_INGRSO, amparo 01). |
| 3 | PRC_VALIDAR_RECUPERACION_MENSUAL_BASE | privado | RN-172 | 0 | PRC_SET_ERROR | Concepto S con avisado mensual > constituido en aviso normal exige VPR_VLOR_BSE. |
| 3 | PRC_VALIDAR_SOLICITUD | privado | RN-011, RN-012 | 1 | PRC_SET_ERROR | FU_VALIDA_SOLICITUD: solicitud valida y sin aviso con la misma solicitud y mora. |
| 3 | PRC_VALIDAR_VALORES_AVISO | privado | RN-032 | 0 | PRC_SET_ERROR | No se crea aviso con avisado y constituido ambos en cero. |
| 3 | PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL | privado | RN-029-A, RN-029-B | 0 | PRC_SET_ERROR | Poliza individual: el mes de HSTA no coincide con el fin de vigencia y HSTA no es anterior a la vigencia final. |
| 3 | PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO | privado | RN-NEW-36 | 1 | PRC_SET_ERROR | Marca SNSTRO_DOBLE si hay liquidacion 03 de otra mora, concepto S, origen distinto de N y E, que cubre la mora. |
| 3 | PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR | privado | RN-NEW-35 | 1 | PRC_SET_ERROR | Marca SNSTRO_DOBLE si el aviso del mes anterior tiene mas de 1 periodo en el amparo 01 tipo S. |
| 3 | PRC_VERIFICAR_MISMA_MORA | privado | RN-NEW-33, RN-NEW-34 | 2 | PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR | VERIFICAR_SIN_ANTERIOR: reinicia SNSTRO_DOBLE, advierte misma mora y rechaza recuperacion en cero. |
| 4 | PRC_AJUSTAR_ACUMULADOS_RECORTE | privado | RN-128-C | 0 |  | Ajuste de acumulados constituido y avisado en el recorte fraccionado segun marca A (una sola vez para las dos ramas). |
| 4 | PRC_AJUSTAR_MORA_A_PERIODO | privado | RN-119 | 0 |  | Si la mora es anterior al inicio del primer periodo y no es modo mixto, la mora pasa al inicio del periodo. |
| 4 | PRC_AJUSTAR_PRIMER_MES_FRACCIONADO | privado | RN-087 | 0 |  | Cambio de mora con 1 periodo, VLDO N, mora >= dia 15 del mes anterior y dia distinto de 01: primer mes de 30 dias y segundo vacio. |
| 4 | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO | privado | RN-126-A, RN-126-B | 2 | PRC_SET_ERROR | CONCEPTO_PERIODO_ACTUAL y CONCEPTO_PERIODO_ANTERIOR: periodo 1 y 2 de un concepto; dias = periodos x 30 si tarifa M, 1 en otro caso. |
| 4 | PRC_CARGAR_ARRENDATARIOS_FALLBACK | privado | RN-239-A | 1 | PRC_LOG | Si ninguna fuente inserto, usa ARRNDTRIOS por ARR_SES_NMRO (sin verificar restringidos). |
| 4 | PRC_CARGAR_ARRENDATARIOS_FUENTES | privado | RN-NEW-56 | 3 | PRC_LOG | Prioridad de fuentes: riesgo vigente, riesgo de recibos del certificado mas reciente, aprobados si no tiene seguro y fue estudiada. |
| 4 | PRC_CARGAR_PERIODO_RECIBOS | privado | RN-NEW-70, RN-120-B | 2 | PRC_SET_ERROR | RIESGO_PERIODO_ANTERIOR: amparo basico y valores del riesgo de recibos; en modo mixto promedia ponderado y llena el periodo 2. |
| 4 | PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION | privado | RN-NEW-71 | 2 | PRC_SET_ERROR | Variante R: concepto de recuperacion VPR_VLOR_RCPRCION, constituidos en 0, solo avisado. |
| 4 | PRC_CARGAR_PERIODO_VIGENTE | privado | RN-NEW-67, RN-NEW-68, RN-NEW-69, RN-120-A | 2 | PRC_SET_ERROR | RIESGO_PERIODO_ACTUAL: amparo basico B del riesgo vigente, valores por concepto y periodo 1; defaults causa 01 y estado 02. |
| 4 | PRC_DECIDIR_RECORTE_PERIODOS | privado | RN-128-A, RN-129, RN-132 | 0 | PRC_RECORTAR_FRACCIONADO_CIERRE, PRC_RECORTAR_FRACCIONADO_ANTERIOR, PRC_RECORTAR_NO_FRACCIONADO, PRC_SET_ERROR | Maximo 2 periodos: fraccionado (dia de mora <> 1) o no; excepcion por rango de solicitud y rol; con PERIODOS > 2 compara el periodo contable. |
| 4 | PRC_RECALCULAR_CONCEPTO_UNICO | privado | RN-NEW-72, RN-NEW-73, RN-NEW-74, RN-125, RN-NEW-75 | 1 | PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO, PRC_AGREGAR_ADVERTENCIA | PR_VALIDA_CONCEPTO: recalcula un concepto manual segun vigente o recibos y tarifa M u otra; advierte seguro no vigente. |
| 4 | PRC_RECARGAR_POR_CAMBIO_MORA | privado | RN-127, RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79 | 2 | PRC_CARGAR_PERIODO_CONTABLE, PRC_CARGAR_FECHA_AUMENTO_RIESGO, PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_ESTUDIO_SOLICITUD | PR_BUSCAR_RSGOS_VGNTES_DIF_MRA: periodos con TRAER_PERIODOS(mora) solo en amparo no adicional; reparto vigente y recibos; variantes del cambio de mora. |
| 4 | PRC_RECORTAR_FRACCIONADO_ANTERIOR | privado | RN-128-D, RN-130, RN-131, RN-133 | 0 | PRC_AJUSTAR_ACUMULADOS_RECORTE | Fraccionado con vencimiento anterior al dia 15: 2 periodos de 60 dias o 30+30 con aumento; bisiesto, desfase y reubicacion. |
| 4 | PRC_RECORTAR_FRACCIONADO_CIERRE | privado | RN-128-B | 0 | PRC_AJUSTAR_ACUMULADOS_RECORTE | Fraccionado con vencimiento a 2 meses en o despues del dia 15 del mes siguiente: 1 periodo de 30 dias o 2 de 60. |
| 4 | PRC_RECORTAR_NO_FRACCIONADO | privado | RN-128-E, RN-128-F | 0 |  | No fraccionado (mora dia 1) con mas de 2 periodos: recorte a 2, acumulados y desfase del concepto 01. |
| 4 | PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO | privado | RN-114, RN-NEW-63, RN-NEW-64 | 1 | PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_ESTUDIO_SOLICITUD | Mora anterior a la vigencia sin recibo: retiro interpretado, recibo del mes siguiente, o estudio de la solicitud. |
| 4 | PRC_RESOLVER_CARGA_RETIRO | privado | RN-117-A, RN-117-B | 0 | PRC_CARGAR_FECHA_RETIRO, PRC_CARGAR_PERIODO_CONTABLE, PRC_CARGAR_PERIODO_RECIBOS, PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION | Retiro: periodos = TRAER_PERIODOS(fecha de retiro); con mas de uno pasa a recuperacion, VSN_PRDOS 2 y desfase del concepto 01. |
| 4 | PRC_RESOLVER_CARGA_VIGENTE | privado | RN-111, RN-112, RN-113-A, RN-113-B | 1 | PRC_CARGAR_PERIODO_VIGENTE, PRC_CARGAR_PERIODO_RECIBOS, PRC_RESOLVER_CARGA_MORA_ANTERIOR_SIN_RECIBO | Con riesgo vigente: carga del vigente si la mora >= vigencia; sin amparo basico marca A y reparte vigente y recibos; mixto o todo de recibos. |
| 4 | PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL | privado | RN-NEW-82, RN-NEW-83, RN-NEW-66 | 1 | PRC_SET_ERROR, PRC_LOG | UP_VLDAR_RGSTRO_SNSTRO en polizas individuales: vigencia SIMON a la mora (lectura de POLIZAS_SIMON); recorta a un periodo si HSTA1 supera la vigencia final. |
| 4 | PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE | privado | RN-235-A, RN-235-B, RN-235-C | 0 | PRC_AGREGAR_ADVERTENCIA, PRC_LOG | PK_TERCEROS.CLIENTE_RESTRINGIDO por arrendatario de riesgo de recibos, vigente y aprobados; ESTA = 1 advierte y continua. |
| 5 | PRC_ACTUALIZAR_AMPARO | privado | RN-NEW-60 | 1 | PRC_MAPEAR_EXCEPCION | UPDATE de AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO y AMS_ESTDO por siniestro, ramo y amparo. |
| 5 | PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO | privado | RN-176-A, RN-176-B | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Cambio de avisado de 01 o 02: AMN_VLOR = menor de avisado y constituido por periodo; con marca A borra el aumento del mes siguiente. |
| 5 | PRC_ACTUALIZAR_AVISO | privado | RN-NEW-52 | 1 | PRC_MAPEAR_EXCEPCION | UPDATE de SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON y SNA_FCHA_MDFCCION por SNA_PK; poliza y ramo no se tocan. |
| 5 | PRC_ACTUALIZAR_CONCEPTO_VALOR | privado | RN-NEW-94 | 1 | PRC_MAPEAR_EXCEPCION | UPDATE de VSN_PRDOS, avisado, constituido y fecha de modificacion por clave. |
| 5 | PRC_ACTUALIZAR_DESFASE_DEUDA | privado | RN-NEW-87 | 1 | PRC_MAPEAR_EXCEPCION | UPDATE de DVA_DIAS_DSFSE y DVA_VLOR_DSFSE por la clave solicitud y mora. |
| 5 | PRC_ACTUALIZAR_DEUDA_MORA | privado | RN-NEW-38, RN-268 | 1 | PRC_AGREGAR_ADVERTENCIA, PRC_MAPEAR_EXCEPCION | UPDATE de DVA_FCHA_MRA ubicando la fila por la mora anterior; advierte la actualizacion. |
| 5 | PRC_ACTUALIZAR_RECUPERACION_RM | privado | RN-177 | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | RM01 y RM02 actualizan AMN_VLOR_FRA del aumento del canon o la cuota en aviso normal. |
| 5 | PRC_AJUSTAR_DEUDA_CANON_CUOTA | privado | RN-154 | 2 | PRC_MAPEAR_EXCEPCION | Suma a VLD_VLOR_CNSTTDO de los conceptos 01 y 02 la diferencia por VSN_PRDOS si se inserto ajuste. |
| 5 | PRC_ANULAR_AVISO_Y_DEUDA | privado | RN-041, RN-234-A, RN-234-B | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Anulacion logica: aviso a 06 y pago 02; deuda a 04 con usuario y fecha; sin fila actualizada se corta. |
| 5 | PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES | privado | RN-234-C, RN-234-D, RN-047 | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Caso de cobranza a 03 y liquidaciones del siniestro a 02; los pasos previos se deshacen con el ROLLBACK de la operacion. |
| 5 | PRC_ASOCIAR_ARRENDATARIOS_DEUDA | privado | RN-NEW-55, RN-239-B, RN-NEW-50 | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | INSERT DDAS_ARRNDTRIOS con lista de columnas por arrendatario; debe quedar al menos uno. |
| 5 | PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES | privado | RN-183-A | 3 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | FU_BORRA_CONCEPTO_DEUDA; si FALSE rechaza; con RE01 reinicia desfase de la deuda; resta avisado y constituido del concepto en amparo y aviso. |
| 5 | PRC_COPIAR_RESPONSABLE_COBRO | privado | RN-155-A, RN-155-B | 2 | PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Lee responsable de cobro y alistamiento (tablas remotas) y actualiza CARPETA_UBICACION con usuario de entrada; ver D-06. |
| 5 | PRC_ELIMINAR_CONCEPTO_VALOR | privado | RN-NEW-95 | 1 | PRC_MAPEAR_EXCEPCION | DELETE de la fila del concepto en VLRES_SNSTROS. |
| 5 | PRC_ELIMINAR_DEUDA_HUERFANA | privado | RN-013 | 1 | PRC_MAPEAR_EXCEPCION | Borra la cabecera DVA vigente de esa mora si no tiene aviso; se ejecuta en persistencia, no en validacion. |
| 5 | PRC_INGRESAR_RESERVA | privado | RN-167 | 0 | PRC_SET_ERROR, PRC_LOG | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA; con mensaje rechaza (esa rutina hace ROLLBACK propio: va al final, ver D-07). |
| 5 | PRC_INSERTAR_AJUSTE_CANON_CUOTA | privado | RN-148, RN-149 | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | INSERT en AMNTOS_SNSTROS con lista de columnas del ajuste de canon (01) y de cuota (02) del ramo de configuracion. |
| 5 | PRC_INSERTAR_AMPARO | privado | RN-NEW-59 | 1 | PRC_MAPEAR_EXCEPCION | INSERT AMPROS_SNSTROS sin columnas de poliza e incluyendo AMS_VLOR_PGDO = 0. |
| 5 | PRC_INSERTAR_AUMENTOS_CONCEPTO | privado | RN-174-A, RN-175 | 3 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Conceptos 01 y 02 se registran en AMNTOS_SNSTROS: aumento del mes 1, mes 2 si periodos = 2, o una fila. |
| 5 | PRC_INSERTAR_AVISO | privado | RN-NEW-51, RN-NEW-46 | 1 | PRC_MAPEAR_EXCEPCION | INSERT AVSOS_SNSTROS con lista de columnas; cualquier error devuelve error generico y el detalle va al log. |
| 5 | PRC_INSERTAR_CONCEPTO_VALOR | privado | RN-NEW-93 | 1 | PRC_MAPEAR_EXCEPCION | INSERT VLRES_SNSTROS con lista de columnas (fechas VSN_FCHA_DSDE y HSTA solo si existen: D-09). |
| 5 | PRC_INSERTAR_DEUDA | privado | RN-NEW-37 | 1 | PRC_MAPEAR_EXCEPCION | INSERT DDAS_VGNTES_ARRNDMNTOS con lista de columnas: estado 01, desfase 0, defaults y usuario de entrada. |
| 5 | PRC_INSERTAR_DIRECCION_RIESGO | privado | RN-237-A, RN-237-B, RN-238-A, RN-238-B | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Ciudad principal de PRMTROS y INSERT DIRECCIONES tipo R con lista de columnas, desde el primer principal o inquilino; duplicado se ignora. |
| 5 | PRC_INSERTAR_VALORES_DEUDA_FALTANTES | privado | RN-178 | 1 | PRC_MAPEAR_EXCEPCION | Inserta en VLRES_DDAS los conceptos del siniestro sin fila (constituido si estado de cuenta S, avisado en los demas; origen G, pagos 2). |
| 5 | PRC_INVOCAR_BORRADO_LIQUIDACION | privado | RN-229 | 0 | PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO, PRC_SET_ERROR | Despues de borrar la fila del concepto invoca PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO (aumentos, liquidaciones y PR_BORRA_VALOR). |
| 5 | PRC_INVOCAR_LIQUIDACION_ALTA | privado | RN-174-B | 0 | PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION, PRC_SET_ERROR, PRC_LOG | Tras insertar un concepto 01 o 02 invoca PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION con P_CONFIRMAR FALSE; rechazo se devuelve generico. |
| 5 | PRC_INVOCAR_LIQUIDACION_CAMBIO | privado | RN-NEW-91 | 0 | PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO, PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION, PRC_SET_ERROR, PRC_LOG | Cambio de avisado de 01 o 02: aviso A invoca PRC_CAMBIAR_LIQUIDACION y PRC_CAMBIAR_SEGURO; otro caso PRC_GENERAR_LIQUIDACION (P_CONFIRMAR FALSE). |
| 5 | PRC_INVOCAR_VALIDAR_CUOTA | privado | RN-NEW-102 | 0 | PRC_ARMAR_ENTRADA_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA, PRC_SET_ERROR | Antes de generar la deuda invoca PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA (VALIDA_CNCPTO_SIN no se invoca: DA-06). |
| 5 | PRC_OBJETAR_POR_LIMITE | privado | RN-162, RN-163 | 0 | PRC_AGREGAR_ADVERTENCIA, PRC_SET_ERROR, PRC_LOG | Si vencimiento del limite <= mora advierte e invoca PKG_OBJETAR_SUBSANAR.PRC_OBJETAR; mensaje de salida rechaza. |
| 5 | PRC_RECONSTRUIR_DEUDA_VALORES | privado | RN-NEW-96, RN-NEW-99 | 3 | PRC_CALCULAR_DEUDA_POR_CONCEPTO, PRC_MAPEAR_EXCEPCION | FU_ACTUALIZA_DEUDA: borra VLRES_DDAS sin recibo y upsert por concepto con usuario de entrada; INSERT con lista de columnas. |
| 5 | PRC_REFLEJAR_RECUPERACION_EN_DEUDA | privado | RN-080 | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Refleja RE01 y RE02 en VLRES_DDAS (origen G, pagos 0); el UPDATE incluye solicitud y mora en el WHERE. |
| 5 | PRC_REGISTRAR_SINIESTRO_NUEVO | privado | RN-179, RN-180 | 3 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | INSERT SNSTROS_NUEVOS con lista de columnas (duplicado se ignora); sin conceptos 01 restantes marca tipo R. |
| 5 | PRC_SOLICITAR_ARCHIVO_SOLICITUD | privado | RN-240-A, RN-240-B, RN-240-C | 1 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | INSERT SLCTDES_ENVIAR_AREAS area 14 por solicitud de arrendatario; duplicado se ignora; en aprobados sin verificar NMRO_SOL nulo. |
| 5 | PRC_UPSERT_RE01_DESDE_DESFASE | privado | RN-078-B, RN-202 | 2 | PRC_ASIGNAR_CONSECUTIVO, PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Upsert del concepto RE01 del amparo 01 con avisado = DVA_VLOR_DSFSE y periodos = dias/30 sin redondeo (UPDATE y luego INSERT). |
| 5 | PRC_UPSERT_RECUPERACION_CONCEPTOS | privado | RN-079-B | 2 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Upsert de RE01 y RE02 calculados en VLRES_SNSTROS. |
| 5 | PRC_UPSERT_RECUPERACION_MENSUAL | privado | RN-173-A, RN-173-B | 3 | PRC_SET_ERROR, PRC_MAPEAR_EXCEPCION | Recuperacion mensual: upsert del concepto base VPR_VLOR_BSE (liquidacion 02) y AMN_VLOR_FRA del aumento. |
| 5 | PRC_VERIFICAR_AVISO_CREADO | privado | RN-150 | 2 | PRC_SET_ERROR | Tras persistir, la cabecera de la deuda y el aviso deben existir. |
| 5 | PRC_VERIFICAR_DEUDA_GENERADA | privado | RN-NEW-100, RN-152, RN-151 | 1 | PRC_SET_ERROR | Tras reconstruir debe haber al menos una fila en VLRES_DDAS de la solicitud y mora (parametros, no items). |
| 6 | PRC_ARMAR_SALIDA_CONSULTA | privado |  | 0 |  | Copia a T_CONSULTA_SOLICITUD los datos calculados en el contexto (titular, poliza, fechas, periodo, periodos y banderas), el riesgo como una fila de RIESGOS (origen V si hay riesgo vigente, R si es de recibos, amparo 01) y los conceptos sugeridos de P_CTX.CONCEPTOS con origen S despues de los existentes (origen E). Sin SQL (DA-28, D-2). |
| 6 | PRC_ORQ_ANULAR | privado | RN-048, RN-038, RN-039, RN-040, RN-042-A, RN-042-B, RN-042-C, RN-NEW-61 | 0 | PRC_VALIDAR_ENTRADA_ANULACION, PRC_CARGAR_AVISO_EXISTENTE, PRC_VALIDAR_PAGOS_ANULACION, PRC_ANULAR_AVISO_Y_DEUDA, PRC_ANULAR_COBRANZA_Y_LIQUIDACIONES | Valida y propaga la anulacion logica. No consulta permisos (decision D-05). No se exponen borrado de aviso, amparo ni deuda: las guardas de borrado se cumplen por construccion. |
| 6 | PRC_ORQ_BORRAR_CONCEPTO | privado |  | 0 | PRC_VALIDAR_ENTRADA_BORRADO, PRC_CARGAR_AVISO_EXISTENTE, PRC_VALIDAR_BORRADO_CONCEPTO, PRC_VALIDAR_CONCEPTOS_MINIMOS, PRC_BORRAR_CONCEPTO_DEUDA_Y_TOTALES, PRC_ELIMINAR_CONCEPTO_VALOR, PRC_INVOCAR_BORRADO_LIQUIDACION | Borrar concepto: validaciones, deuda del concepto y totales, borrar la fila de VLRES_SNSTROS y despues liquidacion (DA-19). |
| 6 | PRC_ORQ_CARGAR_CONCEPTOS_ALTA | privado | RN-110, RN-NEW-88, RN-NEW-26, RN-NEW-31, RN-NEW-32 | 0 | FUN_ES_AMPARO_ADICIONAL, PRC_CARGAR_RIESGO_VIGENTE, PRC_RESOLVER_CARGA_VIGENTE, PRC_RESOLVER_CARGA_RETIRO, PRC_RECARGAR_POR_CAMBIO_MORA, PRC_AJUSTAR_PRIMER_MES_FRACCIONADO, PRC_AJUSTAR_MORA_A_PERIODO, PRC_DECIDIR_RECORTE_PERIODOS, PRC_VALIDAR_VIGENCIA_SIMON_INDIVIDUAL, PRC_RECALCULAR_CONCEPTO_UNICO, PRC_CARGAR_PERIODO_CONTABLE | Decide carga automatica (amparo basico sin conceptos, no adicional) o manual (RN-NEW-88); alta ejecuta una sola vez la carga de riesgos; cambio de mora usa la recarga; aplica recorte y vigencia SIMON. |
| 6 | PRC_ORQ_CERRAR_DEUDA | privado |  | 0 | PRC_INVOCAR_VALIDAR_CUOTA, PRC_CALCULAR_AJUSTE_CANON_CUOTA, PRC_INSERTAR_AJUSTE_CANON_CUOTA, PRC_RECONSTRUIR_DEUDA_VALORES, PRC_AJUSTAR_DEUDA_CANON_CUOTA, PRC_INSERTAR_VALORES_DEUDA_FALTANTES, PRC_VERIFICAR_DEUDA_GENERADA, PRC_VERIFICAR_AVISO_CREADO | VALIDAR_CUOTA, ajuste de canon y cuota, reconstruccion y verificacion de la deuda, valores faltantes. |
| 6 | PRC_ORQ_CONSULTAR_CABECERA | privado | RN-NEW-19 | 0 | PRC_CARGAR_ARRENDATARIO_PRINCIPAL, PRC_CARGAR_POLIZA_SOLICITUD, PRC_CARGAR_DATOS_POLIZA, PRC_RECONCILIAR_POLIZA_CESION, PRC_VALIDAR_SOLICITUD, PRC_VALIDAR_POLIZA_INDIVIDUAL, PRC_VALIDAR_POLIZA_NO_PROVISORIA, PRC_CARGAR_MARCAS_DESEMPLEO, PRC_CARGAR_CAMBIOS_ARRENDATARIOS, PRC_CARGAR_ESTUDIO_SOLICITUD, PRC_MAPEAR_EXCEPCION | Consulta: arrendatario, poliza, vigencia, desempleo y carencia, validaciones de solicitud y poliza; excepcion no controlada devuelve error generico. No reinicia el contexto: lo inicia la operacion publica antes de validar la entrada, asi se conservan la fecha de aviso y la mora informadas (DA-28, D-1). |
| 6 | PRC_ORQ_CONSULTAR_FECHAS | privado |  | 0 | PRC_VALIDAR_FECHA_AVISO, PRC_CALCULAR_RANGO_COBRO, PRC_CARGAR_FECHA_PAGO, PRC_VALIDAR_VIGENCIA_COBRO_INDIVIDUAL, PRC_CARGAR_AVISO_OBJETADO, PRC_VALIDAR_RANGO_FECHA_MORA, PRC_CARGAR_PERIODO_CONTABLE, PRC_VALIDAR_MORA_UNICA, PRC_VALIDAR_PAGO_ANTERIOR | Consulta: fecha de aviso, rango de cobro, mora propuesta, fecha de pago, periodos y avisos objetados. |
| 6 | PRC_ORQ_CONSULTAR_LISTADOS | privado |  | 0 | PRC_CARGAR_DEUDA_CONSULTA, PRC_CARGAR_AVISOS_CONSULTA, PRC_CARGAR_SIGNIFICADOS_ESTADO, PRC_CARGAR_CONCEPTOS_CONSULTA, PRC_CARGAR_ARRENDATARIOS_CONSULTA, PRC_CARGAR_DIRECCION_ESTUDIO, PRC_VALIDAR_DESOCUPACION, PRC_CARGAR_TIPO_TARIFA_AMPARO | Consulta: deuda, avisos con significados, conceptos, arrendatarios, direccion de estudio y bandera de desocupacion. |
| 6 | PRC_ORQ_INTEGRACIONES_FINALES | privado |  | 0 | PRC_COPIAR_RESPONSABLE_COBRO, PRC_CALCULAR_VENCIMIENTO_LIMITE, PRC_OBJETAR_POR_LIMITE, PRC_CALCULAR_RESERVA, PRC_INGRESAR_RESERVA | Responsable de cobro, objecion por limite y, al final, la reserva (su rutina hace ROLLBACK propio). |
| 6 | PRC_ORQ_PERSISTIR_ARRENDATARIOS | privado |  | 0 | PRC_CARGAR_ARRENDATARIOS_FUENTES, PRC_CARGAR_ARRENDATARIOS_FALLBACK, PRC_RESOLVER_NUMERO_SOLICITUD_ARRENDATARIO, PRC_VERIFICAR_RESTRINGIDOS_POR_FUENTE, PRC_INSERTAR_DIRECCION_RIESGO, PRC_ASOCIAR_ARRENDATARIOS_DEUDA, PRC_SOLICITAR_ARCHIVO_SOLICITUD | GUARDAR_ARRENDATARIOS: fuentes por prioridad, restringidos, direccion de riesgo, asociacion a la deuda y peticion a archivo. |
| 6 | PRC_ORQ_PERSISTIR_CABECERA_ALTA | privado | RN-105-A, RN-105-B | 0 | PRC_ASIGNAR_CONSECUTIVO, PRC_PREPARAR_DATOS_AVISO, PRC_PREPARAR_AUDITORIA_AVISO, PRC_PREPARAR_DATOS_DEUDA, PRC_PREPARAR_DATOS_AMPARO, PRC_ELIMINAR_DEUDA_HUERFANA, PRC_INSERTAR_DEUDA, PRC_INSERTAR_AVISO, PRC_INSERTAR_AMPARO, PRC_UPSERT_RE01_DESDE_DESFASE, PRC_MAPEAR_EXCEPCION | Alta: arrendatarios, consecutivo, deuda, aviso, amparo y, si hay desfase activado, recuperacion tras el amparo. |
| 6 | PRC_ORQ_PERSISTIR_CONCEPTOS | privado |  | 0 | PRC_PREPARAR_DATOS_CONCEPTO, PRC_INSERTAR_CONCEPTO_VALOR, PRC_ACTUALIZAR_CONCEPTO_VALOR, PRC_INSERTAR_AUMENTOS_CONCEPTO, PRC_UPSERT_RECUPERACION_MENSUAL, PRC_ACTUALIZAR_RECUPERACION_RM, PRC_ACTUALIZAR_AUMENTOS_POR_CAMBIO, PRC_INVOCAR_LIQUIDACION_ALTA, PRC_INVOCAR_LIQUIDACION_CAMBIO, PRC_REGISTRAR_SINIESTRO_NUEVO, PRC_ACTUALIZAR_AMPARO | Por concepto: inserta o actualiza, aumentos, recuperacion mensual y liquidacion 01 y 02; registra el siniestro nuevo. |
| 6 | PRC_ORQ_PERSISTIR_DESFASE | privado | RN-NEW-86 | 0 | PRC_CALCULAR_CONCEPTOS_DESFASE, PRC_UPSERT_RECUPERACION_CONCEPTOS, PRC_REFLEJAR_RECUPERACION_EN_DEUDA, PRC_ACTUALIZAR_DESFASE_DEUDA, PRC_UPSERT_RE01_DESDE_DESFASE | Con DVA_VLOR_DSFSE distinto de 0 ejecuta CALCULAR_DESFASE: conceptos RE01 y RE02, reflejo en la deuda y persistencia del desfase. |
| 6 | PRC_ORQ_REGISTRAR | privado |  | 0 | PRC_VALIDAR_ENTRADA_REGISTRO, PRC_ORQ_CARGAR_CONCEPTOS_ALTA, PRC_ORQ_VALIDAR_CABECERA_ALTA, PRC_ORQ_VALIDAR_FECHAS_ALTA, PRC_ORQ_VALIDAR_CONCEPTOS, PRC_ORQ_VALIDAR_MODIFICACION, PRC_ORQ_VALIDAR_AMPARO_ADICIONAL, PRC_ORQ_PERSISTIR_CABECERA_ALTA, PRC_ACTUALIZAR_AVISO, PRC_ACTUALIZAR_DEUDA_MORA, PRC_ORQ_PERSISTIR_CONCEPTOS, PRC_ORQ_PERSISTIR_DESFASE, PRC_ORQ_PERSISTIR_ARRENDATARIOS, PRC_ORQ_CERRAR_DEUDA, PRC_ORQ_INTEGRACIONES_FINALES, PRC_VALIDAR_ENTRADA_CONSULTA | Despacha alta, modificacion o amparo adicional: toda la validacion primero, luego la persistencia, sin COMMIT. |
| 6 | PRC_ORQ_VALIDAR_AMPARO_ADICIONAL | privado |  | 0 | PRC_CARGAR_AVISO_EXISTENTE, PRC_VALIDAR_AMPARO_ENTRADA, PRC_VALIDAR_AMPARO_ADICIONAL, PRC_ORQ_VALIDAR_CONCEPTOS | Amparo adicional 04 o 05: requisitos del aviso y la deuda, validacion del amparo y de sus conceptos manuales; no toca mora ni deuda. |
| 6 | PRC_ORQ_VALIDAR_CABECERA_ALTA | privado |  | 0 | PRC_ORQ_CONSULTAR_CABECERA, PRC_VALIDAR_CAUSA, PRC_VALIDAR_VALORES_AVISO, PRC_VALIDAR_DIRECCION_INMUEBLE, PRC_VALIDAR_COHERENCIA_FECHAS, PRC_CALCULAR_MARCAS_AVISO_DESEMPLEO | Alta: cabecera, poliza, causa, valores del aviso, direccion y desocupacion, sin escribir. |
| 6 | PRC_ORQ_VALIDAR_CONCEPTOS | privado |  | 0 | PRC_VALIDAR_CONCEPTO_PRODUCTO, PRC_VALIDAR_CONCEPTO_RECUPERACION_POLIZA, PRC_VALIDAR_CONCEPTO_NO_REGISTRADO, PRC_VALIDAR_FECHAS_CONCEPTO, PRC_VALIDAR_PERIODOS_CONCEPTO, PRC_VALIDAR_RECUPERACION_MENSUAL_BASE, PRC_CALCULAR_TOTALES_CONCEPTO, PRC_CALCULAR_ACUMULADOS_CONCEPTOS, PRC_MARCAR_AVISO_AUMENTO, PRC_VALIDAR_EDICION_CONCEPTO_REGISTRADO, PRC_VALIDAR_DESFASE_MANUAL, PRC_CALCULAR_ACUMULADOS_DESFASE, PRC_VALIDAR_CONCEPTOS_MINIMOS | Valida y calcula cada concepto del amparo, la edicion directa de registrados, el desfase y los acumulados. |
| 6 | PRC_ORQ_VALIDAR_FECHAS_ALTA | privado | RN-NEW-20 | 0 | PRC_ORQ_CONSULTAR_FECHAS, PRC_VERIFICAR_MISMA_MORA, PRC_VERIFICAR_DOBLE_REPORTE_MES_ANTERIOR, PRC_VERIFICAR_DOBLE_REPORTE_LIQUIDADO, PRC_RECHAZAR_DOBLE_REPORTE, PRC_VALIDAR_FECHA_DESDE_LIQUIDACION | Alta: fechas y VERIFICAR_SIN_ANTERIOR (doble reporte) antes de escribir. |
| 6 | PRC_ORQ_VALIDAR_MODIFICACION | privado |  | 0 | PRC_CARGAR_AVISO_EXISTENTE, PRC_ORQ_VALIDAR_CABECERA_ALTA, PRC_ORQ_VALIDAR_FECHAS_ALTA, PRC_ORQ_VALIDAR_CONCEPTOS, PRC_SET_ERROR | Modificacion: carga el aviso, impide cambiar poliza y ramo, detecta cambio de mora y valida conceptos. |
| 7 | PRC_ANULAR_SINIESTRO | publico | RN-NEW-49 | 0 | PRC_ORQ_ANULAR, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG | Anula aviso y deuda; COMMIT inmediato sin confirmacion y mensaje de exito 'El siniestro ha sido anulado'; ROLLBACK ante error. |
| 7 | PRC_BORRAR_CONCEPTO | publico |  | 0 | PRC_ORQ_BORRAR_CONCEPTO, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG | Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones; COMMIT o ROLLBACK segun P_CONFIRMAR. |
| 7 | PRC_CONSULTAR_SOLICITUD | publico |  | 0 | PRC_VALIDAR_ENTRADA_CONSULTA, PRC_ORQ_CONSULTAR_CABECERA, PRC_ORQ_CONSULTAR_FECHAS, PRC_ORQ_CARGAR_CONCEPTOS_ALTA, PRC_ORQ_CONSULTAR_LISTADOS, PRC_SET_OK, PRC_ARMAR_SALIDA_CONSULTA, PRC_MAPEAR_EXCEPCION | Solo lectura: valida solicitud y poliza, calcula fechas y periodos, devuelve riesgos, conceptos sugeridos, avisos y arrendatarios. Antes de devolver (tambien ante excepcion) copia el contexto a P_CONSULTA con PRC_ARMAR_SALIDA_CONSULTA (DA-28, D-2). |
| 7 | PRC_REGISTRAR_SINIESTRO | publico | RN-158 | 0 | PRC_ORQ_REGISTRAR, PRC_SET_OK, PRC_MAPEAR_EXCEPCION, PRC_LOG | Alta o modificacion del aviso o alta de un amparo adicional en una transaccion: valida todo, persiste, un unico COMMIT al final y ROLLBACK ante error; con P_CONFIRMAR FALSE solo devuelve el resultado. |

## Decisiones abiertas (resolver en el Gate 2)

| id | pregunta | propuesta | reglas |
|---|---|---|---|
| D-01 | Origen de las constantes C_CNF_*. | Quedan como constantes de la especificacion con su valor actual. Proponer leerlas de una tabla de parametros (PRMTROS u otra) en una version posterior. | RN-NEW-17, RN-020-B, RN-129, RN-148, RN-163 |
| D-02 | RN-021 y otros mensajes que la forma mostraba con E y FALSE (no bloqueaban): RN-021, RN-NEW-25, RN-235, RN-268, RN-NEW-33. | RN-021 se rechaza (C_ERR_FECHA_AVISO_FUTURA). RN-NEW-25, RN-235 y RN-NEW-33 solo advierten, como la forma. Confirmar con negocio. | RN-021, RN-NEW-25, RN-235-A, RN-NEW-33 |
| D-03 | RN-262-A informa sin bloquear y RN-262-B bloquea cuando la causa no existe para el ramo. | Se rechaza (C_ERR_CAUSA_NO_EXISTE). En la consulta solo advierte (RN-NEW-03). | RN-262-A, RN-262-B, RN-NEW-03 |
| D-04 | Mora en amparos adicionales: RN-NEW-23 y RN-NEW-24 piden mora = fecha de aviso, pero DA-19 prohibe cambiar mora y deuda del aviso al agregar un amparo. | Se conserva la mora del aviso existente y la fecha de aviso del amparo adicional se informa en P_FCHA_AVISO sin tocar la deuda. Pendiente de verificar con datos. | RN-NEW-23, RN-NEW-24 |
| D-05 | La anulacion no consulta permiso del usuario (RN-048) y confirma sin pedir confirmacion (RN-NEW-49). | Se replica; la autorizacion queda a cargo de la capa que invoca la API. Decision de seguridad pendiente de la persona. | RN-048, RN-NEW-49 |
| D-06 | RN-155-A y RN-155-B leen y escriben tablas remotas (DEUDAS_CLIENTES, OBLIGACIONES_ALISTAMIENTO, CARPETA_UBICACION por enlace PSAI_PSAIJ.WORLD) dentro de la misma transaccion. | Un DBA debe confirmar que la escritura remota en CARPETA_UBICACION es aceptable y como queda el COMMIT distribuido. Tambien POLIZAS_SIMON se lee por otro enlace (RN-NEW-82). | RN-155-A, RN-155-B, RN-NEW-82 |
| D-07 | PKG_CNTROL_RESERVA.PRC_INGRESO_RESERVA y PKG_OPERACION.PRC_NOVEDADES hacen COMMIT o ROLLBACK sin bandera. | La reserva se invoca como ultimo paso. Si rechaza, ya se hizo ROLLBACK de todo lo pendiente y el resultado es C_ERR_RESERVA. Confirmar con el dueno del paquete. | RN-167 |
| D-08 | Triggers de la base que el diseno da por ciertos: AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO, TRG_HSTRCO_VLRES, TRG_LIMITE_SNSTRO, TR_VLDAR_VLRES, TRG_VALDA_VLD, TR_DEUDAS_CLIENTES, TRG_DEUDOR_DEUDAS. | No se duplica su trabajo. Sus errores ORA-20xxx se traducen con PRC_MAPEAR_ERROR_USUARIO_BD. Una persona debe confirmar que ANULA_SINIESTRO y TRG_ACTUALIZA_ESTADO aceptan los UPDATE de la anulacion en el orden diseno. | RN-234-A, RN-NEW-51, RN-NEW-93 |
| D-09 | VSN_FCHA_DSDE y VSN_FCHA_HSTA existen en VLRES_SNSTROS segun el diccionario, pero RN-NEW-93 no confirma que se escriban. | Se validan como entrada (RN-088 a RN-091) y se usan para los periodos; el INSERT las escribe solo si el aprobador confirma. Por defecto no se escriben. | RN-NEW-93, RN-088, RN-090 |
| D-10 | Rutinas no listadas entre las verificadas en la base: F_POLIZA_PROVISORIA (y SIM_PCK_NOVEDADES_LIBERTADOR.PRC_MARCAS_POLIZA), SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR, CGDV$ y CGFK$ (de la forma). | F_POLIZA_PROVISORIA es unidad interna de la forma: reimplementar con la rutina SIM_* solo si existe en la base; confirmar nombre y firma antes de generar. | RN-028-A, RN-028-B, RN-NEW-82 |
| D-11 | RN-232 filtra por poliza, que no se pide al llamador. | El aviso se ubica por SNA_PK (siniestro y ramo) y se verifica que la solicitud coincida; la poliza se toma del aviso. | RN-232 |
| D-12 | Modo de carga de conceptos en el amparo basico. | Lista P_CONCEPTOS vacia = carga automatica (RN-110 a RN-NEW-66); lista informada = modo manual con PR_VALIDA_CONCEPTO (RN-NEW-88). Amparos adicionales siempre manual (DA-19). | RN-110, RN-NEW-88 |
| D-13 | RN-NEW-91 en aviso con aumento: la lista de dependencias incluye PRC_CAMBIAR_SEGURO ademas de PRC_CAMBIAR_LIQUIDACION. | Se invoca PRC_CAMBIAR_SEGURO tras PRC_CAMBIAR_LIQUIDACION cuando cambia el avisado de 01 o 02 con aviso A. Confirmar con el equipo de liquidacion. | RN-NEW-91 |
| D-14 | RN-202: el UPDATE de RE01 usa ROUND(DIAS/30) y el INSERT DIAS/30 sin redondeo. | Se usa DIAS/30 sin redondeo en ambos (como RN-079-A y RN-078-B). | RN-202, RN-078-B |
| D-15 | Escritura en la deuda: la clave es solicitud y mora, y la mora cambia en RN-NEW-38. | El UPDATE ubica la fila por la mora anterior leida del aviso (RN-NEW-30). Los VLRES_DDAS y las tablas hijas con la mora como clave deben revisarse con el DBA. | RN-NEW-38, RN-NEW-30 |
| D-16 | Operaciones publicas con 4 parametros. | PRC_REGISTRAR_SINIESTRO lleva P_ENTRADA, P_CONFIRMAR, P_SALIDA y P_RESULTADO para devolver el numero de siniestro y las advertencias. |  |
| D-17 | Hallazgos de la forma que se replican sin cambio: RN-022 (180 dias frente a 6 meses), RN-NEW-36, RN-NEW-101 (TOO_MANY_ROWS), RN-NEW-97 (VSN_CDGO_AMPRO <> 01), RN-NEW-99 (WHERE sin mora y VLD_NMRO_PGOS = 1), RN-NEW-100 (cuenta con items). | Se replican salvo lo que fijan DA-05 a DA-09, DA-11 y DA-17. RN-NEW-100 y RN-152 cuentan con los parametros de la operacion. | RN-022, RN-NEW-101, RN-NEW-97, RN-NEW-99, RN-NEW-100 |
| D-18 | Tipos de P_CDGO_SUCURSAL, P_CDGO_COMPANIA, P_DIRECCION_INMUEBLE y VSN_CNCPTO_VLOR no figuran en el diccionario entregado. | Se declaran NUMBER, NUMBER, VARCHAR2(200) y VARCHAR2(4). Confirmar contra la base antes de generar. | RN-015, RN-NEW-53 |

## Verificación previa al Gate 2 (sin LLM)

Sin columnas inexistentes en las descripciones ni en las decisiones.

Avisos:

- PRC_INGRESAR_RESERVA (sección 5): su descripción dice que hace COMMIT o ROLLBACK; `verify` solo lo admite desde la sección 6 (ignora esto si llama a una rutina externa que ya lo hace)

