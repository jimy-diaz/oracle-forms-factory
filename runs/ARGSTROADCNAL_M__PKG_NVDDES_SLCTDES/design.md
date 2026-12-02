# Diseño: PKG_NVDDES_SLCTDES

Transacción: La validacion de todas las reglas (secciones 2 a 4, orquestadas por PRC_PROCESAR_NOVEDAD con PRC_VALIDAR_AC o PRC_VALIDAR_TS) no escribe en BD. La persistencia (seccion 5, orquestada por PRC_EJECUTAR_AC o PRC_EJECUTAR_TS) empieza solo si el resultado es OK: reestudio, resultado definitivo, UPDATE de la solicitud, recibo con Tronador si hay cobro, facturacion mensual y direccion, todo sin COMMIT en los procedimientos privados. PRC_PROCESAR_NOVEDAD hace un unico COMMIT al final de la ejecucion exitosa (AC 0, TS 1024 o 1031). Los aplazamientos 1020/1021/1025 hacen un COMMIT interno en PRC_EJECUTAR_APLAZAMIENTO tras registrar el resultado definitivo 02. Los rechazos y notificaciones no escriben. PRC_EJECUTAR_BLINDADO hace ROLLBACK ante cualquier excepcion o falla de persistencia y devuelve 9999 (2001 si ORA-03114). PRC_CONSULTAR_INMOBILIARIA es de solo lectura y no hace COMMIT ni ROLLBACK.

## Entrada (T_ENTRADA)

| nombre | tipo | obligatorio | default | descripcion |
|---|---|---|---|---|
| SOLICITUD | NUMBER | True | - | Numero de solicitud (SES_NMRO). Nula => 1001. |
| TIPO_NOVEDAD | VARCHAR2(3) | True | - | AC o TS. Lo fuerzan las fachadas PRC_AMPLIACION_CANON y PRC_TRASLADO; en PRC_EJECUTAR_NOVEDAD viene del consumidor. Otro valor => 1012. |
| USUARIO | VARCHAR2(30) | True | - | Usuario autenticado; alimenta SES_USRIO, SES_USRIO_DESC, usuario del recibo y de las filas de resultado. |
| CANON | NUMBER | False | - | Canon completo (no en miles). AC: obligatorio y > 0 (1005). TS: 0/NULL conserva el canon vigente. |
| CUOTA_ADMON | NUMBER | False | 0 | Cuota de administracion completa. NULL => 0; negativa => conserva la cuota vigente. |
| POLIZA_DESTINO | NUMBER | False | - | Obligatoria en TS (1007). En AC, si difiere de la poliza actual => 1004. |
| MISMO_GRUPO_EMPRESARIAL | VARCHAR2(1) | False | 'N' | Solo TS. NULL => 'N'; solo 'S' o 'N'; otro valor => 1012 RN-GRP. En AC se fuerza a 'N'. |
| SUCURSAL | VARCHAR2(5) | False | C_SUCURSAL_DEFAULT | Sucursal base para derivar ambiente. Default '2501'. |
| PUNTO_ATENCION | VARCHAR2(3) | False | C_PUNTO_ATENCION_DEFAULT | Punto de atencion. Default '01'; 1002 solo como salvaguarda. |
| VALOR_DESCUENTO | NUMBER | False | 0 | Descuento del consumidor. Con C_DESCONTAR_LIQUIDACION='S' se ignora (descuento = estudio de la novedad); con 'N' NULL o <=0 se toma 0. |
| TIPO_CONCEPTO | VARCHAR2(3) | False | - | DES, VPM, MPV o NULL. Con interruptor 'S' se ignora y se aplica 'DES'. |
| CORRELACION_ID | VARCHAR2(60) | False | - | Id de correlacion para trazabilidad (PRC_LOG). |
| DIRECCION | VARCHAR2(200) | False | - | Solo TS. Si llega se valida/estandariza y se persiste en DIRECCIONES. |
| DIVPOL_CODIGO | NUMBER | False | - | Codigo Codazzi de la ciudad. Obligatorio solo si llega DIRECCION. |
| TELEFONO | NUMBER | False | - | Telefono del inmueble (solo TS). |
| ACTIVIDAD | NUMBER | False | C_ACTIVIDAD_DEFAULT | Actividad del documento de liquidacion en Tronador (NVL(ACTIVIDAD,1)). |
| CIA | VARCHAR2(2) | False | C_CIA_DEFAULT | Compania. Default '40'. |
| CIA_INVSA | VARCHAR2(2) | False | C_CIA_INVSA_DEFAULT | Compania INVESA. Default '42'. |
| CIA_TRO | NUMBER | False | - | Compania Tronador; si NULL se deriva de CNVRSION_TRNDOR. |
| AGENCIA_TRO | NUMBER | False | - | Agencia Tronador; si NULL se deriva de CNVRSION_TRNDOR. |
| RAMO | VARCHAR2(2) | False | C_RAMO_DEFAULT | Ramo de PLZAS. Default '12'. |
| CLASE | VARCHAR2(2) | False | C_CLASE_DEFAULT | Clase de PLZAS. Default '00'. |
| CIUDAD | NUMBER | False | - | Ciudad; si NULL se deriva de PRMTROS (modulo 6, codigo 3) filtrando por sucursal y compania. |
| OFICINA | VARCHAR2(2) | False | - | Oficina; si NULL se deriva de PRMTROS (modulo 6, codigo 2) filtrando por sucursal y compania. |
| CON_TESO | VARCHAR2(10) | False | - | Concepto de tesoreria; si NULL se deriva de CG_REF_CODES dominio CONCEP_TESORERIA (RV_LOW_VALUE = CIA_INVSA, concepto en RV_MEANING). |

## Constantes

| nombre | tipo | valor | descripcion |
|---|---|---|---|
| C_NOVEDAD_AC | VARCHAR2(2) | 'AC' | Tipo de novedad ampliacion de canon. |
| C_NOVEDAD_TS | VARCHAR2(2) | 'TS' | Tipo de novedad traslado. |
| C_SUCURSAL_DEFAULT | VARCHAR2(5) | '2501' | Sucursal por defecto (DA-11, requerimiento 3.1.1 A). |
| C_PUNTO_ATENCION_DEFAULT | VARCHAR2(3) | '01' | Punto de atencion por defecto. |
| C_CIA_DEFAULT | VARCHAR2(2) | '40' | Compania por defecto; tambien compania de RLCION_RCBOS_CJA. |
| C_CIA_INVSA_DEFAULT | VARCHAR2(2) | '42' | Compania INVESA por defecto; compania del recibo y de tesoreria. |
| C_RAMO_DEFAULT | VARCHAR2(2) | '12' | Ramo por defecto; filtro de PLZAS (resuelve DA-09). |
| C_CLASE_DEFAULT | VARCHAR2(2) | '00' | Clase por defecto; filtro de PLZAS (resuelve DA-09). |
| C_ACTIVIDAD_DEFAULT | NUMBER | 1 | Actividad por defecto del documento Tronador. |
| C_POLIZA_DEFAULT | NUMBER | 999 | Poliza origen 999: conserva resultado y no cuenta como traslado. |
| C_POLIZA_INMOBILIARIA_483 | NUMBER | 483 | Poliza origen inmobiliaria que se notifica (1022). |
| C_POLIZA_BROKER_1993 | NUMBER | 1993 | Poliza origen de broker (1023). |
| C_POLIZA_BROKER_1994 | NUMBER | 1994 | Poliza origen de broker (1023). |
| C_POLIZA_BROKER_1995 | NUMBER | 1995 | Poliza origen de broker (1023). |
| C_DESCONTAR_LIQUIDACION | VARCHAR2(1) | 'S' | Interruptor de cobro: 'S' sin cobro (descuento = estudio, concepto DES); 'N' cobro. |
| C_CONCEPTO_DESCUENTO | VARCHAR2(3) | 'DES' | Concepto de descuento por defecto. |
| C_CONCEPTO_VPM | VARCHAR2(3) | 'VPM' | Menor valor pagado: liquidacion = estudio - descuento. |
| C_CONCEPTO_MPV | VARCHAR2(3) | 'MPV' | Mayor valor pagado: liquidacion = estudio + descuento. |
| C_CONCEPTO_ESTUDIO | VARCHAR2(3) | 'PSE' | Concepto de recaudo del estudio (IVA y division del recibo). |
| C_CONCEPTO_IVA_RECIBO | VARCHAR2(4) | 'IVAS' | Concepto de IVA del recibo. |
| C_IMPUESTO_IVA | VARCHAR2(3) | 'IVA' | Codigo del impuesto IVA en IMPSTOS. |
| C_REGION_NACIONAL | VARCHAR2(4) | '0000' | Region nacional de IMPSTOS; la region de la sucursal prevalece. |
| C_PORC_MAX_INCREMENTO | NUMBER | 20 | Incremento maximo de canon+cuota sin aplazar (%). |
| C_RELACION_CUOTA_CANON | NUMBER | 0.5 | Si cuota/canon >= 0.5 la base del estudio es canon + cuota. |
| C_MESES_MAX_RADICACION | NUMBER | 3 | Antiguedad maxima de la radicacion en meses. |
| C_MAX_TRASLADOS | NUMBER | 2 | Maximo de traslados completados por solicitud. |
| C_TOLERANCIA_ESTUDIO | NUMBER | 10 | Diferencias de estudio entre 1 y 10 se tratan como 0. |
| C_TIPO_RESULTADO_APROBADO | VARCHAR2(2) | '01' | Tipo de resultado aprobado. |
| C_TIPO_RESULTADO_APLAZADO | VARCHAR2(2) | '02' | Tipo de resultado aplazado. |
| C_SUBCDGO_TRASLADO_OK | NUMBER | 189 | Subcodigo 02-189 del traslado ejecutado (1024). |
| C_SUBCDGO_INCREMENTO | NUMBER | 190 | Subcodigo 02-190 aplazamiento por incremento > 20%. |
| C_SUBCDGO_LMI | NUMBER | 191 | Subcodigo 02-191 aplazamiento por limite de indemnizacion. |
| C_SUBCDGS_APLAZ_TS | T_LISTA_SUBCODIGOS | T_LISTA_SUBCODIGOS(18, 59, 121, 122) | Subcodigos 02 que permiten el traslado y que se conservan (RN-APR, RN-NEW-37). |
| C_SUCURSAL_CODIGOS_RESULTADO | VARCHAR2(5) | '2501' | Sucursal del catalogo CDGOS_RSLTDS (CRE_SUC_CDGO). |
| C_MARCA_DEFINITIVO | VARCHAR2(1) | 'D' | Marca de resultado definitivo (cierra la solicitud). |
| C_MARCA_PROVISIONAL | VARCHAR2(1) | 'P' | Marca de resultado provisional del reestudio. |
| C_ANALISTA_DEFINITIVO | VARCHAR2(3) | '999' | Analista asignado al resultado definitivo. |
| C_TIPO_SOLICITUD_REESTUDIO | VARCHAR2(2) | 'RE' | SES_TPO_SLCTUD durante el reestudio. |
| C_TIPOS_SIN_ESTUDIO | T_LISTA_TIPOS | T_LISTA_TIPOS('IN','IP','PR','AJ') | Tipos de solicitud para los que el estudio es 0 y SES_TPO_SLCTUD no cambia. |
| C_TIPO_SOLICITUD_INDUCCION | VARCHAR2(2) | 'IN' | Con tipo IN no se genera recibo. |
| C_MODULO_PRMTROS | VARCHAR2(1) | '6' | Modulo de PRMTROS (PAR_MDLO). |
| C_CODIGO_PRMTROS_OFICINA | VARCHAR2(1) | '2' | Codigo PRMTROS de oficina (PAR_CDGO); valor en PAR_RFRNCIA. |
| C_CODIGO_PRMTROS_CIUDAD | VARCHAR2(1) | '3' | Codigo PRMTROS de ciudad (PAR_CDGO); valor en PAR_RFRNCIA. |
| C_TIPO_CONVERSION_TRONADOR | VARCHAR2(3) | 'RAR' | Tipo de conversion en CNVRSION_TRNDOR. |
| C_DOMINIO_SECUENCIA | VARCHAR2(10) | 'SECUENCIA' | Dominio de CG_REF_CODES con la secuencia de numeracion (RV_LOW_VALUE = sucursal \|\| compania). |
| C_DOMINIO_CONCEP_TESORERIA | VARCHAR2(20) | 'CONCEP_TESORERIA' | Dominio de CG_REF_CODES del concepto de tesoreria. |
| C_DOCUMENTO_RECIBO_CAJA | VARCHAR2(20) | 'Recibo Caja' | Documento para NUMERACIONR.TRAE_SECUENCIA. |
| C_CODIGO_COBRO_ESTUDIO | VARCHAR2(2) | '70' | Codigo de cobro del recibo de estudio de solicitud. |
| C_TIPO_RECIBO | VARCHAR2(1) | 'R' | Tipo de recibo de caja. |
| C_ESTADO_RECIBO_TRAMITADO | VARCHAR2(1) | 'T' | Estado inicial del recibo. |
| C_TIPO_DOCUMENTO_TRONADOR | VARCHAR2(1) | 'E' | Tipo de documento enviado a Tronador. |
| C_MAX_LONG_DESCRIPCION | NUMBER | 200 | Longitud maxima de la descripcion del documento Tronador. |
| C_PARAM_FCTRCN_CIA | NUMBER | 7 | COD_CIA de PRMTRS_FCTRCN para el umbral de nota credito. |
| C_PARAM_FCTRCN_CODIGO | NUMBER | 1 | CODIGO de PRMTRS_FCTRCN para el umbral de nota credito. |
| C_TIPO_POLIZA_COLECTIVA | VARCHAR2(1) | 'C' | POL_TPOPLZA de polizas colectivas. |
| C_ESTADOS_POLIZA_ACTUAL | T_LISTA_TIPOS | T_LISTA_TIPOS('V','R','T') | Estados vigentes de la poliza actual. |
| C_ESTADOS_POLIZA_DESTINO | T_LISTA_TIPOS | T_LISTA_TIPOS('V','T') | Estados vigentes de la poliza destino. |

## Códigos de resultado

| codigo | constante | categoria | http | reglas | descripcion |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 | RN-NEW-36, RN-NEW-68, RN-NEW-76 | Operacion ejecutada correctamente. |
| 1001 | C_ERR_SOLICITUD_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-07, RN-NEW-09 | Solicitud nula o inexistente en SLCTDES_ESTDIOS. |
| 1002 | C_ERR_PUNTO_ATENCION_NULO | VALIDACION | 400 | RN-02 | Salvaguarda: punto de atencion nulo tras el paso 0; no se emite en uso normal. |
| 1003 | C_ERR_POLIZA_NO_VIGENTE | CONFLICTO | 409 | RN-003 | La poliza actual no esta vigente (V, R, T). |
| 1004 | C_ERR_AC_CAMBIO_POLIZA | VALIDACION | 400 | RN-NEW-11 | AC no permite cambiar de poliza. |
| 1005 | C_ERR_CANON_OBLIGATORIO | VALIDACION | 400 | RN-06, RN-006, RN-NEW-07 | En AC el canon es obligatorio y mayor a cero. |
| 1007 | C_ERR_POLIZA_DESTINO | VALIDACION | 400 | RN-016, RN-NEW-07 | Poliza destino nula o inexistente (TS). |
| 1008 | C_ERR_POLIZA_DESTINO_NO_VIGENTE | CONFLICTO | 409 | RN-017 | La poliza destino no esta vigente (V, T). |
| 1009 | C_ERR_LIQUIDACION_NEGATIVA | VALIDACION | 422 | RN-41, RN-NEW-63 | Liquidacion (estudio - descuento) negativa; solo alcanzable con interruptor 'N'. |
| 1010 | C_ERR_SIN_ARRENDATARIOS | CONFLICTO | 409 | RN-NEW-20, RN-NEW-34 | La solicitud no tiene arrendatarios vigentes o alguno sin tipo de arrendatario. |
| 1011 | C_ERR_SIN_TARIFA_ESTUDIO | CONFLICTO | 409 | RN-39-TAR, RN-NEW-14, RN-NEW-64 | No existe valor estipulado de estudio para la base (RN-39). |
| 1012 | C_ERR_PARAMETRO_INVALIDO | VALIDACION | 400 | RN-NEW-03, RN-NEW-08, RN-GRP, RN-NEW-72 | Tipo de novedad no soportado, indicador de grupo invalido, sin conversion Tronador o poliza de consulta invalida. |
| 1013 | C_ERR_SIN_RESULTADO_PREVIO | CONFLICTO | 409 | RN-NEW-10 | La solicitud no tiene resultado de estudio previo. |
| 1014 | C_ERR_DIRECCION_FORMATO | VALIDACION | 400 | RN-NEW-21 | Direccion urbana no cumple estandarizacion (TS). |
| 1015 | C_ERR_DIVPOL_INVALIDO | VALIDACION | 400 | RN-NEW-07, RN-NEW-21 | Ciudad (DIVPOL_CODIGO) inexistente o ausente cuando llega DIRECCION (TS). |
| 1017 | C_ERR_TS_NO_APROBADA | CONFLICTO | 409 | RN-APR | El resultado del estudio no permite el traslado (RN-APR). |
| 1018 | C_ERR_RADICACION_VENCIDA | CONFLICTO | 409 | RN-RAD | La radicacion supera 3 meses. |
| 1019 | C_ERR_MAX_TRASLADOS | CONFLICTO | 409 | RN-TRA | La solicitud ya tiene 2 traslados completados. |
| 1020 | C_APLZ_INCREMENTO_20 | CONFLICTO | 409 | RN-20-AC, RN-20-TS | Incremento mayor al 20%: no se ejecuta, se aplaza 02-190 (estado APLAZADO). |
| 1021 | C_APLZ_LMI | CONFLICTO | 409 | RN-LMI | Limite de indemnizacion > 0 en TS: se aplaza 02-191 (estado APLAZADO). |
| 1022 | C_NTF_POLIZA_INMOBILIARIA | NOTIFICACION | 409 | RN-INM | Poliza origen 483: notificar a la inmobiliaria; sin escritura (estado ERROR). |
| 1023 | C_NTF_POLIZA_BROKER | NOTIFICACION | 409 | RN-BRK | Poliza origen de broker: notificar al broker; sin escritura (estado ERROR). |
| 1024 | C_APLZ_TRASLADO_EJECUTADO | OK | 200 | RN-TS-OK | Traslado ejecutado con resultado 02-189 (estado APLAZADO, categoria OK). |
| 1025 | C_APLZ_INCREMENTO_LMI | CONFLICTO | 409 | RN-20-LMI | Incremento > 20% y LMI > 0: se aplaza 02-190 + 02-191. |
| 1026 | C_ERR_AC_NO_APROBADA | CONFLICTO | 409 | RN-AC-APR | AC exige ultimo resultado aprobado tipo 01. |
| 1027 | C_ERR_SOLICITUD_ASEGURADA | CONFLICTO | 409 | RN-ASG | La solicitud ya esta asegurada como riesgo vigente. |
| 1028 | C_ERR_POLIZA_CONSULTA_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-73 | Consulta de inmobiliaria: la poliza no existe. |
| 1029 | C_ERR_SIN_INMOBILIARIA | NO_ENCONTRADO | 404 | RN-NEW-75 | La poliza no tiene inmobiliaria con nombre registrado. |
| 1030 | C_ERR_POLIZA_NO_COLECTIVA | VALIDACION | 400 | RN-NEW-74 | Consulta de inmobiliaria: la poliza no es colectiva. |
| 1031 | C_OK_TRASLADO_CONSERVA | OK | 200 | RN-TS-GRP | Traslado ejecutado conservando el resultado vigente (estado APROBADO si 01, APLAZADO si 02). |
| 2001 | C_ERR_TRONADOR_NO_DISPONIBLE | DEPENDENCIA | 503 | RN-01 | Conexion con Tronador caida (ORA-03114 / VALIDA_CONTRON) con cobro. |
| 3001 | C_ERR_RECIBO_INCONSISTENTE | INTERNO | 500 | RN-NEW-40, RN-NEW-41, RN-NEW-48, RN-NEW-54, RN-NEW-55 | Fallo de numeracion/secuencia, concepto IVA ausente o recibo sin detalle o conceptos. |
| 9999 | C_ERR_INTERNO | INTERNO | 500 | RN-39-IVA, RN-NEW-35, RN-NEW-53, RN-NEW-58, RN-NEW-59, RN-NEW-76 | Excepcion no controlada, IVA de estudio no configurado, fallo de insercion de resultado, facturacion mensual incompleta. |

## Procedimientos

| seccion | nombre | visibilidad | reglas | sentencias_sql | llama_a | descripcion |
|---|---|---|---|---|---|---|
| 1 | FUN_CATEGORIA | privado | RN-NEW-69 | 0 |  | Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) a partir del codigo de resultado; 1024 y 1031 son OK. |
| 1 | FUN_MENSAJE_CODIGO | privado |  | 0 |  | Devuelve el mensaje saneado del codigo, ajustando el texto a la novedad (ampliacion de canon o traslado) donde aplica (1018). |
| 1 | PRC_LOG | privado | RN-NEW-58 | 0 |  | Registra la traza tecnica con DBMS_APPLICATION_INFO.SET_CLIENT_INFO (correlacion, regla, detalle) sin PII y sin exponer SQLERRM al consumidor; nunca lanza excepcion. |
| 1 | PRC_SET_ERROR | privado | RN-NEW-68, RN-NEW-58 | 0 | FUN_CATEGORIA, FUN_MENSAJE_CODIGO, PRC_LOG | Llena T_RESULTADO con un rechazo, aplazamiento o notificacion; deriva estado (ERROR o APLAZADO para 1020/1021/1025), categoria y mensaje saneado; deja NULL los campos de liquidacion. |
| 1 | PRC_SET_OK | privado | RN-NEW-68 | 0 | FUN_CATEGORIA, FUN_MENSAJE_CODIGO | Llena T_RESULTADO como exito (codigo, estado, categoria OK, mensaje saneado y regla) sin borrar los campos de liquidacion ya calculados. |
| 2 | PRC_APLICAR_DEFAULTS_FIJOS | privado | RN-NEW-02, RN-02, RN-NEW-08, RN-GRP, RN-NEW-07 | 0 | PRC_SET_ERROR | Paso 0 parte A: valida tipo de novedad, solicitud, indicador de grupo (NULL->'N', solo S/N, AC fuerza 'N') y DIVPOL con DIRECCION; aplica los defaults fijos de sucursal, punto de atencion, cia, cia INVESA, ramo, clase y actividad. |
| 2 | PRC_CARGAR_SOLICITUD | privado | RN-NEW-09, RN-NEW-12 | 1 | PRC_SET_ERROR | Paso 1: lee la solicitud (canon, cuota, poliza, tipo, estudio y descuento acumulados, fecha de ingreso, LMI SES_LMTE_INDMNZCON, deuda, pagado, analista) en T_CONTEXTO e inicializa las variables de trabajo (concepto DES, estudio 0, descuento 0, canon y cuota de referencia redondeados). |
| 2 | PRC_DERIVAR_CONVERSION_TRONADOR | privado | RN-NEW-03 | 1 | PRC_SET_ERROR | Paso 0 parte B: si CIA_TRO o AGENCIA_TRO llegan NULL los obtiene de CNVRSION_TRNDOR (cia INVESA, sucursal, tipo RAR); sin fila => 1012. |
| 2 | PRC_DERIVAR_OFICINA_CIUDAD_TESO | privado | RN-NEW-04 | 3 |  | Paso 0 parte C: deriva OFICINA y CIUDAD de PRMTROS (modulo 6, codigos 2 y 3, PAR_RFRNCIA, filtrando por sucursal y compania) y CON_TESO de CG_REF_CODES (CONCEP_TESORERIA, RV_LOW_VALUE=cia INVESA, RV_MEANING); no encontrado => NULL sin bloquear; nunca MAX. |
| 2 | PRC_RESOLVER_PARAMETROS_AMBIENTE | privado |  | 0 | PRC_APLICAR_DEFAULTS_FIJOS, PRC_DERIVAR_CONVERSION_TRONADOR, PRC_DERIVAR_OFICINA_CIUDAD_TESO | Paso 0 del orquestador: encadena defaults fijos y derivaciones de ambiente; corta en el primer error. |
| 2 | PRC_VALIDAR_ASEGURABILIDAD | privado | RN-ASG | 1 | PRC_SET_ERROR | Paso 1-asg: si la solicitud existe en RSGOS_VGNTES bloquea con 1027. |
| 2 | PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN | privado | RN-INM, RN-BRK | 0 | PRC_SET_ERROR | Paso 1-pol (solo TS): poliza origen 483 => 1022 y brokers 1993/1994/1995 => 1023, como notificacion sin escribir. |
| 2 | PRC_VALIDAR_POLIZA_INMOBILIARIA | privado | RN-NEW-72, RN-NEW-73, RN-NEW-74 | 1 | PRC_SET_ERROR | Consulta de inmobiliaria: poliza no nula y > 0 (1012), existente en PLZAS por numero, clase y ramo (1028) y colectiva POL_TPOPLZA='C' (1030); devuelve tipo y tomador de la poliza. |
| 2 | PRC_VALIDAR_POLIZA_VIGENTE | privado | RN-003 | 1 | PRC_SET_ERROR | Paso 3: la poliza actual (PLZAS por numero, clase y ramo) debe estar en V, R o T; ademas deja la marca de factura mensual en el contexto; falla => 1003. |
| 2 | PRC_VALIDAR_RESULTADO_PREVIO | privado | RN-NEW-10 | 1 | PRC_SET_ERROR | Paso 2: exige resultado de estudio previo en RSLTDO_ESTDIO (ultima fecha) y deja en el contexto la fecha y el tipo del resultado vigente; sin resultado => 1013. |
| 3 | PRC_APLICAR_DEFAULTS_OPERACION | privado | RN-NEW-05, RN-006, RN-008, RN-009 | 0 |  | Defaults de operacion con la solicitud cargada: canon completo sin x1000 (TS con canon 0/NULL conserva el vigente), cuota NULL->0, cuota negativa conserva la vigente, 0 valido. |
| 3 | PRC_CALCULAR_BASE_ESTUDIO | privado | RN-038, RN-NEW-13 | 0 |  | Base del estudio: canon + cuota si cuota/canon >= 0.5, si no canon (protegiendo canon 0); si el tipo de solicitud es IN/IP/PR/AJ marca estudio de la novedad en 0 y omite el calculo. |
| 3 | PRC_CALCULAR_CAMPOS_SOLICITUD | privado | RN-NEW-26, RN-NEW-27, RN-045, RN-NEW-28, RN-NEW-29 | 0 |  | Calcula en el contexto los valores a persistir: SES_VLOR_FCTRA=0 si estudio-descuento>0, historial de SES_DEUDA con prefijo RPAD(tipo,4) y 'N' si estudio-descuento-pagado=0, SES_UAR nulo->'N' y SES_USRIO_DESC si concepto DES y descuento>1. |
| 3 | PRC_CALCULAR_CONCEPTOS_RECIBO | privado | RN-NEW-19, RN-NEW-42, RN-NEW-47, RN-NEW-48, RN-NEW-60 | 0 |  | Solo con cobro: arma texto 'Pago estudio de solicitud No.', codigo de cobro 70, referencia, IVA con PKG_OPERACION.FUN_VALOR_IVA, base PSE = ROUND(valor/(1+IVA/100)) e IVAS = valor-base; las retenciones no se calculan (D-21). |
| 3 | PRC_CALCULAR_ESTUDIO_NOVEDAD | privado | RN-40, RN-NEW-15 | 0 | PRC_CALCULAR_BASE_ESTUDIO, PRC_CARGAR_TARIFA_ESTUDIO, PRC_CARGAR_IVA_ESTUDIO, PRC_CALCULAR_ESTUDIO_TOTAL | Cadena de calculo del estudio: base, tarifa, IVA, total y estudio de la novedad = total - SES_VLR_ESTDIO acumulado (diferencia 1..10 => 0, <=0 => 0). |
| 3 | PRC_CALCULAR_ESTUDIO_TOTAL | privado | RN-039 | 0 |  | Estudio total: indicador 'S' => ROUND(base*valor/100) + ROUND(base*valor/100*IVA); si no, valor fijo. |
| 3 | PRC_CALCULAR_INCREMENTO | privado | RN-20-TS | 0 |  | Calcula el porcentaje de incremento de (canon+cuota) nuevos contra los vigentes y marca en el contexto si supera 20%; en TS solo marca para evaluarlo al final. |
| 3 | PRC_CALCULAR_LIQUIDACION | privado | RN-041-VPM, RN-041-MPV, RN-041-OTRO, RN-41 | 0 | PRC_SET_ERROR | Liquidacion segun concepto (VPM estudio-descuento, MPV estudio+descuento, otro estudio) y rechazo de liquidacion negativa con 1009. |
| 3 | PRC_CARGAR_IVA_ESTUDIO | privado | RN-39-IVA, RN-NEW-60 | 1 | PRC_SET_ERROR | Lee la tasa de IVA del estudio como IMP_TASA/IMP_CADA de IMPSTOS unido por CNI_CDGO='PSE' a CNCPTOS_IMPSTOS y CNCPTOS_RCDOS (cia INVESA), region '0000' o la sucursal (prevalece la regional), una sola fila; no se llama IMPUESTOS.*; sin IVA => 9999 RN-39. |
| 3 | PRC_CARGAR_RESULTADO_ANTERIOR | privado | RN-NEW-37, RN-NEW-36, RN-TS-GRP | 1 |  | Antes de eliminar el resultado anterior carga en el contexto, por arrendatario, todos los subcodigos del ultimo resultado con su observacion, separando los 02 permitidos (18, 59, 121, 122) de los demas, para copiar en AC (01) y en 1031 (todo). |
| 3 | PRC_CARGAR_TARIFA_ESTUDIO | privado | RN-39-TAR, RN-NEW-14, RN-NEW-64 | 1 | PRC_SET_ERROR | Lee indicador y valor/porcentaje en VLRES_ESTDIO_INVSA por sucursal, compania y rango de la base (tarifas en datos, no en codigo); sin rango => 1011. |
| 3 | PRC_OBTENER_NOMBRE_INMOBILIARIA | privado | RN-NEW-75, RN-NEW-76 | 2 | PRC_SET_ERROR, PRC_SET_OK, PRC_LOG | Consulta de inmobiliaria: nombre del tomador por V_JURIDICOS.RAZON_SOCIAL; si no esta, PK_TERCEROS.F_NOMBRES; sin nombre => 1029; excepcion (incluye ORA-01456) => 9999 con mensaje saneado. |
| 3 | PRC_REASIGNAR_ANALISTA | privado | RN-NEW-16, RN-NEW-77 | 1 | PRC_LOG | Obtiene el analista con ASIGNAR_ANALISTA_UNIDAD(solicitud, unidad, canon nuevo, sucursal, cia) y lo deja en el contexto si difiere del actual; cualquier fallo no bloquea. |
| 3 | PRC_RESOLVER_DESCUENTO | privado | RN-NEW-06, RN-NEW-17, RN-NEW-18, RN-NEW-61, RN-NEW-63 | 0 |  | Con C_DESCONTAR_LIQUIDACION='S' fija concepto DES y descuento = estudio de la novedad (ignora lo enviado); con 'N' normaliza descuento NULL/<=0 a 0 y concepto NULL; descuento efectivo solo si el concepto es DES. |
| 3 | PRC_VALIDAR_ARRENDATARIOS | privado | RN-NEW-20, RN-NEW-34 | 1 | PRC_SET_ERROR | Exige arrendatarios vigentes en ARRNDTRIOS con tipo de arrendatario no nulo para generar el resultado; si no => 1010. |
| 4 | PRC_CONSOLIDAR_APLAZAMIENTO | privado | RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-22 | 0 | PRC_SET_ERROR | Paso 4-apl/4-ter: con rechazos ya descartados decide aplazamiento por incremento > 20% (AC: 1020; TS: 1020), solo LMI > 0 (1021, TS) o ambos (1025, TS) y deja en el contexto codigo y subcodigos 190/191 mas los permitidos; prevalecen aunque el indicador sea 'S' u origen 999. |
| 4 | PRC_DETERMINAR_RESULTADO_TS | privado | RN-TS-GRP, RN-TS-OK, RN-NEW-22 | 0 |  | Paso 4-quater: si TS paso todo, decide conservar el resultado vigente (indicador 'S' o poliza origen 999 => 1031, estado APROBADO si 01 / APLAZADO si 02) o resultado 02-189 (1024, estado APLAZADO, categoria OK) y lo deja en el contexto. |
| 4 | PRC_VALIDAR_AC_APROBADO | privado | RN-AC-APR | 0 | PRC_SET_ERROR | AC: el ultimo resultado de estudio debe ser tipo '01' estricto (leido por PRC_VALIDAR_RESULTADO_PREVIO); si no => 1026. |
| 4 | PRC_VALIDAR_AC_POLIZA_CANON | privado | RN-NEW-11, RN-06, RN-NEW-07 | 0 | PRC_SET_ERROR | AC: POLIZA_DESTINO distinta de la poliza actual => 1004; canon nulo o <=0 => 1005 (sin autocorreccion en miles). |
| 4 | PRC_VALIDAR_RADICACION | privado | RN-RAD | 0 | PRC_SET_ERROR | AC y TS: SES_FCHA_INGRSO no debe superar 3 meses (ADD_MONTHS); si no => 1018 con mensaje segun la novedad. |
| 4 | PRC_VALIDAR_TS_APROBACION | privado | RN-APR | 2 | PRC_SET_ERROR | TS: toma MAX(RET_FCHA_RSLTDO) de RSLTDO_ESTDIO, cruza los subcodigos de esa fecha con CDGOS_RSLTDS (sucursal 2501) y permite si hay algun '01' o algun '02' en {18,59,121,122}; si no (o no clasificado) => 1017. |
| 4 | PRC_VALIDAR_TS_DIRECCION | privado | RN-NEW-21 | 1 | PRC_SET_ERROR | TS con DIRECCION: estandariza con PK_TERCEROS.PRC_VALIDAR_DIRECCION (estandar NULL => 1014) y valida la ciudad por CODIGO_CODAZZI en DIVISION_POLITICAS (inexistente => 1015); deja la direccion estandarizada en el contexto; sin DIRECCION no valida ni modifica. |
| 4 | PRC_VALIDAR_TS_POLIZA_DESTINO | privado | RN-016, RN-017, RN-NEW-07 | 1 | PRC_SET_ERROR | TS: poliza destino obligatoria y existente en PLZAS (numero, clase y ramo) => 1007; estado V o T => 1008; deja en el contexto tomador, estado y factura mensual del destino. |
| 4 | PRC_VALIDAR_TS_TRASLADOS | privado | RN-TRA | 1 | PRC_SET_ERROR | TS: cuenta filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud excluyendo la poliza 999; >= 2 => 1019 (supuesto D-07). |
| 5 | PRC_ACTUALIZAR_DIRECCION | privado | RN-NEW-31 | 1 |  | TS con direccion valida: MERGE en DIRECCIONES con direccion estandarizada, DIVPOL_CODIGO y TELEFONO; el trigger de DIRECCIONES graba el historial. |
| 5 | PRC_ACTUALIZAR_SOLICITUD | privado | RN-NEW-30, RN-NEW-23, RN-005, RN-NEW-24, RN-NEW-25 | 1 |  | Un UPDATE de SLCTDES_ESTDIOS con canon, cuota, poliza destino (solo TS), analista, tipo de solicitud (salvo PR/IN/IP/AJ), SES_VLR_ESTDIO + estudio, SES_VLOR_DESCTO + descuento si concepto DES, SES_VLOR_FCTRA, SES_DEUDA, SES_UAR, SES_USRIO_DESC, SES_USRIO y SES_FCHA_ACTLZCION; sin COMMIT; no inserta auditoria (la hacen los triggers). |
| 5 | PRC_ELIMINAR_RESULTADO_ANTERIOR | privado | RN-NEW-32 | 1 |  | DELETE del resultado anterior en RSLTDO_ESTDIO de los arrendatarios vigentes, despues de cargar el resultado anterior al contexto. |
| 5 | PRC_INSERTAR_CONCEPTOS_RECIBO | privado | RN-NEW-47, RN-NEW-48 | 3 | PRC_SET_ERROR, PRC_LOG | Lee la descripcion del concepto en CNCPTOS_RCDOS, inserta en CNCPTOS_DTLLE_RCBOS el concepto base PSE y el IVAS (si el IVA es 0 => 3001) e informa a tesoreria con total_concepto y det_concepto. |
| 5 | PRC_INSERTAR_DETALLE_RECIBO | privado | RN-NEW-46 | 1 | PRC_SET_ERROR, PRC_LOG | Inserta el detalle en DTLLES_RCBOS_CJA (origen R, tipo referencia 01, codigo de cobro 70, valor pagado = liquidacion). |
| 5 | PRC_INSERTAR_ENCABEZADO_RECIBO | privado | RN-NEW-44 | 3 | PRC_SET_ERROR, PRC_LOG | Obtiene la identificacion del arrendatario principal (ARRNDTRIOS) y la division politica (DIRECCIONES, tipo R o E) e inserta el encabezado en RCBOS_CJA (tipo R, estado T, cia 42). |
| 5 | PRC_INSERTAR_RESULTADO_NUEVO | privado | RN-NEW-36, RN-NEW-37, RN-TS-OK, RN-TS-GRP, RN-NEW-32 | 2 | PRC_SET_ERROR, PRC_LOG | Inserta por arrendatario el resultado definitivo y sus subcodigos: AC 01 con subcodigos 01 previos; aplazamientos 02 + 190/191; 1024 02-189; 1031 copia exacta; mas los permitidos sin duplicar; el tipo se toma del arrendatario principal. |
| 5 | PRC_MARCAR_RESULTADO_DEFINITIVO | privado | RN-NEW-38, RN-NEW-32 | 1 |  | Marca el resultado provisional de cada arrendatario como 'D' con analista '999', cerrando la solicitud. |
| 5 | PRC_OBTENER_NUMERACION_RECIBO | privado | RN-NEW-40, RN-NEW-41 | 2 | PRC_SET_ERROR, PRC_LOG | Solo con cobro: lee RV_MEANING de CG_REF_CODES (SECUENCIA, RV_LOW_VALUE = sucursal \|\| cia, RV_HIGH_VALUE nulo), borra RCBOS_CJA_NRCION del usuario y sucursal y llama NUMERACIONR.TRAE_SECUENCIA('Recibo Caja'); sin secuencia o fallo => 3001; sin SQL dinamico ni NEXTVAL. |
| 5 | PRC_REGISTRAR_DOCUMENTO_TRONADOR | privado | RN-NEW-45, RN-NEW-77 | 1 | PRC_SET_ERROR, PRC_LOG | Arma la descripcion 'Solicitud : n' + direccion + 'ADMINISTRADO POR : ' + nombre del tomador (F_NOMBRES; falla => NULL), truncada a 200, y llama pk_inter_teso_sai_int.nuevo_docu. |
| 5 | PRC_REGISTRAR_FACTURACION_MENSUAL | privado | RN-NEW-50, RN-NEW-51, RN-NEW-52 | 3 | PRC_SET_ERROR, PRC_LOG | Reconsulta PLZAS de la poliza efectiva (destino en TS); si es de factura mensual inserta en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS, con valores base+IVA si hay recibo o en cero si no lo hay. |
| 5 | PRC_REGISTRAR_NOTA_CREDITO | privado | RN-044 | 2 | PRC_SET_ERROR, PRC_LOG | Concepto MPV con descuento > 0 y >= umbral de PRMTRS_FCTRCN (0 si falla la lectura): inserta en NOTAS_CREDITO_CREAR con estado 'P' (secuencia SEQ_NC_IND); solo con cobro. |
| 5 | PRC_REGISTRAR_REESTUDIO | privado | RN-NEW-32, RN-NEW-33, RN-NEW-35 | 2 | PRC_SET_ERROR, PRC_LOG | Reestudio por arrendatario vigente: marca SES_TPO_SLCTUD='RE' e inserta el resultado provisional 'P' en RSLTDOS_ARRNDTRIOS con tipo de estudio de la novedad y punto de atencion; fallo o 0 filas => 9999 sin exponer SQLERRM. |
| 5 | PRC_RELACIONAR_RECIBO | privado | RN-NEW-49 | 1 | PRC_SET_ERROR, PRC_LOG | Inserta la relacion en RLCION_RCBOS_CJA (cia 40, estado P) y cierra la liquidacion en Tronador con pk_inter_teso_sai_int.cerrar_liquidacion. |
| 5 | PRC_VALIDAR_TRONADOR | privado | RN-01 | 0 | PRC_SET_ERROR, PRC_LOG | Solo con cobro: valida la conexion Tronador (VALIDA_CONTRON via DB link); ORA-03114 o falla => 2001. |
| 5 | PRC_VERIFICAR_FACTURACION_MENSUAL | privado | RN-NEW-53 | 2 | PRC_SET_ERROR | Con poliza efectiva de factura mensual y recibo, cuenta filas reales del recibo en FCTRCION_SLCTDES y RELACION_FACTURAS_RCBOS; si falta alguna => 9999. |
| 5 | PRC_VERIFICAR_RECIBO | privado | RN-NEW-54 | 3 | PRC_SET_ERROR | Verifica con COUNT que el recibo exista en RCBOS_CJA y tenga detalle en DTLLES_RCBOS_CJA y conceptos en CNCPTOS_DTLLE_RCBOS; si falta alguno => 3001. |
| 6 | PRC_EJECUTAR_AC | privado | RN-NEW-36, RN-NEW-56 | 0 | PRC_REASIGNAR_ANALISTA, PRC_CALCULAR_CAMPOS_SOLICITUD, PRC_REGISTRAR_RESULTADO, PRC_ACTUALIZAR_SOLICITUD, PRC_GENERAR_RECIBO, PRC_REGISTRAR_FACTURACION_MENSUAL, PRC_VERIFICAR_FACTURACION_MENSUAL, PRC_SET_OK | Persistencia de AC: reasigna analista, calcula campos, registra resultado 01, actualiza la solicitud, genera recibo si hay cobro y registra facturacion mensual; sin COMMIT. |
| 6 | PRC_EJECUTAR_APLAZAMIENTO | privado | RN-20-AC, RN-20-TS, RN-LMI, RN-20-LMI, RN-NEW-56 | 0 | PRC_REGISTRAR_RESULTADO, PRC_SET_ERROR | Aplazamiento 1020/1021/1025: no ejecuta la novedad; registra el resultado definitivo 02 con 190/191 y permitidos, hace COMMIT interno del resultado y devuelve el codigo con liquidacion en NULL. |
| 6 | PRC_EJECUTAR_BLINDADO | privado | RN-NEW-56, RN-NEW-58, RN-NEW-59, RN-01 | 0 | PRC_PROCESAR_NOVEDAD, PRC_SET_ERROR, PRC_LOG | Blindaje transaccional comun: fija el tipo de novedad, invoca PRC_PROCESAR_NOVEDAD y ante cualquier excepcion hace ROLLBACK y devuelve 9999 (o 2001 si -3114) con mensaje saneado y traza interna. |
| 6 | PRC_EJECUTAR_TS | privado | RN-TS-OK, RN-TS-GRP, RN-NEW-56 | 0 | PRC_REASIGNAR_ANALISTA, PRC_CALCULAR_CAMPOS_SOLICITUD, PRC_REGISTRAR_RESULTADO, PRC_ACTUALIZAR_SOLICITUD, PRC_GENERAR_RECIBO, PRC_REGISTRAR_FACTURACION_MENSUAL, PRC_VERIFICAR_FACTURACION_MENSUAL, PRC_ACTUALIZAR_DIRECCION, PRC_SET_OK | Persistencia de TS (1024 o 1031): reasigna analista, calcula campos, registra resultado, actualiza solicitud con la poliza destino, genera recibo si hay cobro, facturacion mensual y direccion; sin COMMIT. |
| 6 | PRC_GENERAR_RECIBO | privado | RN-NEW-39, RN-NEW-43, RN-NEW-55, RN-NEW-50 | 0 | PRC_VALIDAR_TRONADOR, PRC_CALCULAR_CONCEPTOS_RECIBO, PRC_OBTENER_NUMERACION_RECIBO, PRC_INSERTAR_ENCABEZADO_RECIBO, PRC_REGISTRAR_DOCUMENTO_TRONADOR, PRC_INSERTAR_DETALLE_RECIBO, PRC_INSERTAR_CONCEPTOS_RECIBO, PRC_RELACIONAR_RECIBO, PRC_REGISTRAR_NOTA_CREDITO, PRC_VERIFICAR_RECIBO | Orquesta la ruta de cobro solo si la novedad se ejecuta, liquidacion >= 1 y tipo distinto de IN: Tronador, numeracion, encabezado, documento, detalle, conceptos, relacion, nota credito y verificacion; deja numero de liquidacion y recibo iguales en el resultado; sin COMMIT. |
| 6 | PRC_PROCESAR_NOVEDAD | privado | RN-NEW-01, RN-NEW-22, RN-NEW-56, RN-NEW-57, RN-NEW-62 | 0 | PRC_RESOLVER_PARAMETROS_AMBIENTE, PRC_CARGAR_SOLICITUD, PRC_VALIDAR_ASEGURABILIDAD, PRC_VALIDAR_POLIZA_ESPECIAL_ORIGEN, PRC_VALIDAR_RESULTADO_PREVIO, PRC_VALIDAR_POLIZA_VIGENTE, PRC_VALIDAR_AC, PRC_VALIDAR_TS, PRC_VALIDAR_ARRENDATARIOS, PRC_CONSOLIDAR_APLAZAMIENTO, PRC_DETERMINAR_RESULTADO_TS, PRC_EJECUTAR_APLAZAMIENTO, PRC_EJECUTAR_AC, PRC_EJECUTAR_TS | Orquestador: ambiente, solicitud, asegurabilidad, poliza especial (TS), resultado previo, poliza vigente, validacion especifica, arrendatarios, aplazamientos, decision 1031/1024 y ejecucion con un unico COMMIT al final; los triggers de BD generan auditoria, deuda y sincronizacion. |
| 6 | PRC_REGISTRAR_RESULTADO | privado | RN-NEW-32, RN-NEW-33, RN-NEW-36, RN-NEW-38 | 0 | PRC_CARGAR_RESULTADO_ANTERIOR, PRC_REGISTRAR_REESTUDIO, PRC_MARCAR_RESULTADO_DEFINITIVO, PRC_ELIMINAR_RESULTADO_ANTERIOR, PRC_INSERTAR_RESULTADO_NUEVO | Patron de resultado definitivo por arrendatario: carga subcodigos previos, reestudio, marcar 'D', eliminar el anterior e insertar el nuevo; sin COMMIT. |
| 6 | PRC_VALIDAR_AC | privado | RN-NEW-01 | 0 | PRC_VALIDAR_AC_APROBADO, PRC_VALIDAR_RADICACION, PRC_VALIDAR_AC_POLIZA_CANON, PRC_APLICAR_DEFAULTS_OPERACION, PRC_CALCULAR_INCREMENTO, PRC_CALCULAR_ESTUDIO_NOVEDAD, PRC_RESOLVER_DESCUENTO, PRC_CALCULAR_LIQUIDACION | Validacion especifica de AC en orden: estudio aprobado (1026), radicacion (1018), poliza y canon (1004/1005), defaults de operacion, incremento, estudio de la novedad (1011/9999), descuento y liquidacion (1009). |
| 6 | PRC_VALIDAR_TS | privado | RN-NEW-01, RN-NEW-22 | 0 | PRC_VALIDAR_TS_APROBACION, PRC_VALIDAR_RADICACION, PRC_VALIDAR_TS_TRASLADOS, PRC_VALIDAR_TS_POLIZA_DESTINO, PRC_APLICAR_DEFAULTS_OPERACION, PRC_CALCULAR_INCREMENTO, PRC_CALCULAR_ESTUDIO_NOVEDAD, PRC_RESOLVER_DESCUENTO, PRC_CALCULAR_LIQUIDACION, PRC_VALIDAR_TS_DIRECCION | Validacion especifica de TS en orden: aprobacion (1017), radicacion (1018), traslados (1019), poliza destino (1007/1008), defaults, incremento marcado, estudio (1011/9999), descuento, liquidacion (1009) y direccion (1014/1015); el primer rechazo corta. |
| 7 | PRC_AMPLIACION_CANON | publico | RN-NEW-65, RN-NEW-59 | 0 | PRC_EJECUTAR_BLINDADO | API publica AC: fuerza TIPO_NOVEDAD='AC' y devuelve T_RESULTADO; nunca propaga excepciones. |
| 7 | PRC_CONSULTAR_INMOBILIARIA | publico | RN-NEW-71, RN-NEW-76 | 0 | PRC_VALIDAR_POLIZA_INMOBILIARIA, PRC_OBTENER_NOMBRE_INMOBILIARIA, PRC_SET_ERROR, PRC_LOG | API publica de solo lectura: valida la poliza, obtiene el nombre de la inmobiliaria (tomador de poliza colectiva) y devuelve codigo, estado, categoria, mensaje e inmobiliaria; sin COMMIT/ROLLBACK ni excepciones al consumidor. |
| 7 | PRC_EJECUTAR_NOVEDAD | publico | RN-NEW-67, RN-NEW-70, RN-NEW-08, RN-NEW-69, RN-NEW-59 | 0 | PRC_EJECUTAR_BLINDADO | API publica REST: enruta a AC o TS segun P_ENTRADA.TIPO_NOVEDAD (otro valor => 1012) y desarma T_RESULTADO en 11 parametros escalares OUT (contrato JSON de salida). |
| 7 | PRC_TRASLADO | publico | RN-NEW-66, RN-NEW-59 | 0 | PRC_EJECUTAR_BLINDADO | API publica TS: fuerza TIPO_NOVEDAD='TS' y devuelve T_RESULTADO; nunca propaga excepciones. |

## Decisiones abiertas (resolver en el Gate 2)

| id | pregunta | propuesta | reglas |
|---|---|---|---|
| D-01 | Orden entre el aplazamiento por 20% en AC (1020) y los rechazos de tarifa (1011), IVA (9999) y liquidacion negativa (1009). La tabla 4.2 pone el 20% antes, pero el orquestador (RN-NEW-01) lo evalua despues de la validacion especifica. | Marcar el incremento al validar y resolver el aplazamiento tras la validacion completa, como en TS (RN-NEW-22): un rechazo prevalece sobre el aplazamiento. | RN-20-AC, RN-NEW-01, RN-NEW-22 |
| D-02 | Categoria y HTTP de codigos que el catalogo no fija: 1007 (nula o inexistente), 1013, 1018, 1019, 1026, 1027, 1014 y 1015. | 1007, 1014, 1015 VALIDACION 400; 1013, 1018, 1019, 1026, 1027 CONFLICTO 409, segun el catalogo de codigos de este diseno. | RN-016, RN-NEW-10, RN-RAD, RN-TRA, RN-AC-APR, RN-ASG, RN-NEW-21 |
| D-03 | Triggers de BD de los que depende el diseno: ACTUALIZA_PGO (SES_DEUDA y AUDTRIAS_SLCTDES), TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI y el de historial de DIRECCIONES. Ademas, el UPDATE a SES_TPO_SLCTUD='RE' del reestudio dispara auditoria con el tipo 'RE' antes del UPDATE final de la novedad. | Confirmar que existen y estan habilitados, y que la fila de auditoria con tipo 'RE' es el comportamiento esperado (el paquete no inserta en AUDTRIAS_SLCTDES). | RN-NEW-62, RN-NEW-32, RN-045, RN-NEW-31 |
| D-04 | Estructura exacta de RSLTDO_ESTDIO y RSLTDOS_ARRNDTRIOS (cabecera frente a subcodigos, observacion, marca D/P, analista) y el tipo del arrendatario principal que decide 01/02. | Verificar contra la base y el pack_index antes de generar el cuerpo; el diseno asume una fila por subcodigo en RSLTDO_ESTDIO y una fila por arrendatario en RSLTDOS_ARRNDTRIOS. | RN-NEW-32, RN-NEW-36, RN-NEW-37, RN-TS-GRP |
| D-05 | Con C_DESCONTAR_LIQUIDACION='N': quien calcula el descuento, si un descuento DES mayor al estudio rechaza (1009) o deja saldo a favor, y si VPM/MPV validan rangos. La ruta de cobro no esta probada. | Rechazar con 1009, no validar rangos de VPM/MPV y que el consumidor decida el descuento; dejar el interruptor en 'S' hasta definirlo. | RN-NEW-61, RN-NEW-63, RN-41 |
| D-06 | Fuente del limite de indemnizacion (LMI > 0) del requerimiento (DA-15). | Usar SLCTDES_ESTDIOS.SES_LMTE_INDMNZCON leida en PRC_CARGAR_SOLICITUD; negocio debe confirmar la columna. | RN-LMI, RN-20-LMI |
| D-07 | Conteo de traslados completados (DA-16): supuesto sin confirmar. | Contar filas de AUDTRIAS_SLCTDES con TRIM(SLC_NVDAD)='TS' de la solicitud, excluyendo SLC_NMRO_PLZA = 999, y rechazar con 1019 si son >= 2. | RN-TRA |
| D-08 | ASIGNAR_ANALISTA_UNIDAD necesita el codigo de unidad (GLOBAL.CODIGO_UNIDAD), que no es un dato de la entrada. | Derivar la unidad del analista actual de la solicitud con ANLSTAS/UNDDES; si falla o no hay unidad, conservar el analista actual sin bloquear. | RN-NEW-16, RN-NEW-77 |
| D-09 | USUARIO nulo: el requerimiento lo marca obligatorio pero sin codigo de rechazo. | Rechazar con 1012 en PRC_APLICAR_DEFAULTS_FIJOS porque alimenta auditoria y recibo. | RN-NEW-07 |
| D-10 | Las convenciones piden una operacion publica de solo validar; DA-13/DA-14 fijan cuatro puntos de entrada sin ella. | Prevalece el requerimiento: no se expone operacion de solo validar; la validacion previa a escribir ocurre dentro de PRC_PROCESAR_NOVEDAD. | RN-NEW-65, RN-NEW-66, RN-NEW-67, RN-NEW-71 |
| D-11 | Codigo para DIVPOL_CODIGO ausente cuando llega DIRECCION (confianza media del catalogo). | Usar 1015 (VALIDACION). | RN-NEW-07, RN-NEW-21 |
| D-12 | NUMERACIONR, PK_INTER_TESO_SAI_INT, VALIDA_CONTRON, ASIGNAR_ANALISTA_UNIDAD y PKG_OPERACION.FUN_VALOR_IVA se asumen objetos de base de datos sin confirmar contra la base; NUMERACIONR consume la secuencia aunque haya ROLLBACK (huecos). | Confirmar existencia, firmas y permisos; aceptar los huecos de numeracion. | RN-NEW-40, RN-NEW-45, RN-01, RN-NEW-16, RN-NEW-60 |
| D-13 | Las dos fuentes de IVA (IMPSTOS para el estudio y PRMTROS modulo 6 codigo 4 via FUN_VALOR_IVA para el recibo) pueden divergir. | No validar igualdad en el paquete; control de configuracion fuera del codigo. | RN-NEW-60, RN-39-IVA |
| D-14 | Las constantes de clase y ramo de poliza de DA-09 coinciden con C_CLASE_DEFAULT y C_RAMO_DEFAULT del requerimiento; el valor de ENTRADA CLASE/RAMO podria cambiar el filtro de PLZAS. | Usar CLASE y RAMO de la entrada (ya con default) como filtro de PLZAS, sin constantes duplicadas. | RN-NEW-02, RN-003, RN-016 |
| D-15 | Cuando la novedad es TS y el estado del resultado es APROBADO por 1031, se mantiene categoria OK. La forma no distingue estados; el contrato exige enrutar por CATEGORIA. | Mantener FUN_CATEGORIA devolviendo OK para 1024 y 1031 y documentar que 1022/1023 salen con estado ERROR y categoria NOTIFICACION. | RN-NEW-69, RN-TS-GRP, RN-TS-OK |
| D-16 | Tipo de solicitud IN: no se genera recibo (Mantis 65705); el estudio de la novedad ya es 0 para IN/IP/PR/AJ. | Mantener la condicion de PRC_GENERAR_RECIBO sobre SES_TPO_SLCTUD <> 'IN' como en la forma. | RN-NEW-39, RN-NEW-55, RN-NEW-13 |
| D-21 | Retenciones (RET, RIVA, ICA) que IMPUESTOS.CalcPgoSol calcula segun el tipo de tercero: el paquete no las calcula (DA-01). Negocio debe confirmar si un recibo de estudio las lleva. | No calcularlas; el recibo solo separa base PSE e IVA IVAS. | RN-NEW-19, RN-041-OTRO, RN-NEW-47, RN-NEW-48 |

