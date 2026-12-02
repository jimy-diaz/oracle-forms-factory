# Diseño: PKG_NVDDES_AMPRS

Transacción: T_CONTEXTO (tipo privado, seccion 1) guarda lo que antes eran GLOBAL y bloques de pantalla: novedad de la operacion, datos cargados de la solicitud, poliza, direccion, fechas, periodo, banderas, rechazo, avisos y contadores. Cada operacion publica: (1) carga y valida todo sin escribir (PRC_ORQ_PRECONDICIONES y las validaciones propias); (2) solo si el resultado es OK ejecuta la persistencia (procedimientos de la seccion 5, sin COMMIT); (3) PRC_CERRAR_TRANSACCION hace COMMIT si el resultado es OK o ROLLBACK ante cualquier error, solo cuando P_CONFIRMAR es TRUE; con FALSE no hace COMMIT ni ROLLBACK y el llamador decide. Las consultas (PRC_CONSULTAR_*) no escriben ni hacen COMMIT. Las notificaciones (C_NTF_*) no detienen la operacion y se devuelven en CODIGO cuando no hubo error.

## Entrada (T_ENTRADA)

| nombre | tipo | obligatorio | default | descripcion |
|---|---|---|---|---|
| P_USUARIO | VARCHAR2(30) | True | - | Todas las operaciones. Usuario de auditoria (nunca USER de la base). |
| P_SOLICITUD | NUMBER | True | - | Todas las operaciones. Numero de la solicitud. |
| P_CODIGO_MODULO | VARCHAR2(1) | False | '2' | Todas las operaciones. '2' Operacion, '3' Indemnizacion. |
| P_CODIGO_SUCURSAL | NUMBER | False | - | Consultar solicitud, devolucion por poliza y validaciones de ciudad autorizada. Sucursal del consumidor. |
| P_CODIGO_COMPANIA | NUMBER | False | - | Consultar solicitud, devolucion por poliza. Compania del consumidor. |
| P_AMPARO | VARCHAR2(2) | False | '01' | Ingreso, retiro, aumento, reingreso, cesion, cambio de inmueble, devolucion, retiro de cuota, reliquidacion y consulta de valores del amparo. Obligatorio en todas ellas. |
| P_DESCRIPCION_AMPARO | VARCHAR2(100) | False | - | Reliquidacion de tasa. Obligatorio junto con P_AMPARO. |
| P_VALORES | T_LISTA_VALORES | False | - | Ingreso, aumento, reingreso, cambio de inmueble, cesion. Obligatorio en ingreso, aumento y cambio de inmueble. Un elemento por concepto de valor del amparo. |
| P_FECHA_NOVEDAD | DATE | False | - | Ingreso, retiro, modificacion, devolucion, devolucion por poliza, retiro de cuota, direccion de riesgo. Obligatorio en ingreso. En aumento y cambio cada concepto trae su fecha en P_VALORES. |
| P_CANON | NUMBER | False | - | Ingreso y consulta de valores del amparo '01' sin valores previos. Reemplaza GLOBAL.CANON. |
| P_CUOTA | NUMBER | False | - | Ingreso y consulta de valores del amparo '01' sin valores previos. Reemplaza GLOBAL.CUOTA. |
| P_CHK_IVA | VARCHAR2(1) | False | 'N' | Ingreso y consulta de valores con amparo '13'. S/N. |
| P_DESTINO_INMUEBLE | VARCHAR2(10) | False | - | Ingreso (obligatorio con amparo '01' o '11'), cambio de inmueble. Destino del inmueble. |
| P_TIPO_INMUEBLE | VARCHAR2(10) | False | - | Ingreso (obligatorio con amparo '01' o '11'). Tipo de inmueble. |
| P_DIVPOL_CODIGO | VARCHAR2(10) | False | - | Ingreso, cambio de inmueble, modificacion de datos, direccion de riesgo. Obligatorio en cambio, modificacion y direccion de riesgo. Codigo de ciudad. |
| P_DIRECCION | VARCHAR2(200) | False | - | Ingreso, cambio de inmueble, modificacion de datos, direccion de riesgo. Obligatorio en cambio, modificacion y direccion de riesgo. |
| P_TELEFONO | VARCHAR2(20) | False | - | Cambio de inmueble, modificacion de datos, direccion de riesgo. Opcional. |
| P_ESTRATO | NUMBER | False | - | Ingreso, cambio de inmueble, modificacion de datos, direccion de riesgo. Opcional, valores 1 a 7. |
| P_AREA | NUMBER | False | - | Ingreso, cambio de inmueble, modificacion de datos, direccion de riesgo. Metraje 1 a 400. Obligatorio con amparo '11' y destino 'C' salvo retiro. |
| P_EXTENSION | VARCHAR2(10) | False | - | Direccion de riesgo. Opcional (DI_EXTNSION). |
| P_POLIZA_DESTINO | NUMBER | False | - | Cesion de contrato. Obligatorio. Poliza a la cual se cede. |
| P_POLIZA_DEVOLUCION | NUMBER | False | - | Devolucion por poliza. Obligatorio. |
| P_VALOR_DEVOLUCION | NUMBER | False | - | Devolucion de primas y devolucion por poliza. Obligatorio. |
| P_RAZON | VARCHAR2(500) | False | - | Devolucion de primas y devolucion por poliza. Obligatorio. |
| P_TASA | NUMBER | False | - | Reliquidacion de tasa. Nueva tasa. |
| P_CONFIRMA_CONTINUAR | VARCHAR2(1) | False | 'N' | Ingreso, retiro, aumento, cambio de inmueble, retiro de cuota. S continua ante rechazos no bloqueantes (respuesta a Desea Continuar). |
| P_CONFIRMA_CONTINUAR_CP | VARCHAR2(1) | False | 'N' | Ingreso. Segunda confirmacion para amparo 13 con rechazo 108 o 109. |
| P_RECHAZAR_NOVEDAD | VARCHAR2(1) | False | 'N' | Ingreso, retiro, aumento, cambio de inmueble, retiro de cuota. S registra el rechazo en lugar de aplicar la novedad. |
| P_CONFIRMA_REINGRESO_RETIRADA | VARCHAR2(1) | False | 'N' | Ingreso. S permite ingresar una solicitud retirada en otro periodo. |
| P_CONTINUA_SINIESTRADA | VARCHAR2(1) | False | 'N' | Retiro. S continua con solicitud siniestrada. |
| P_ACEPTA_REESTUDIO | VARCHAR2(1) | False | 'N' | Cambio de inmueble. S acepta aumento del canon sobre el porcentaje permitido. |
| P_CONFIRMA_DEVOLUCION_ALTA | VARCHAR2(1) | False | 'N' | Devolucion de primas y devolucion por poliza. S confirma valores sobre el limite. |

## Tipos adicionales

| nombre | tipo | campos | elemento | descripcion |
|---|---|---|---|---|
| T_RESULTADO | RECORD | CODIGO PLS_INTEGER, ESTADO VARCHAR2(20), CATEGORIA VARCHAR2(20), MENSAJE VARCHAR2(500), REGLA VARCHAR2(30) | - | Resultado de toda operacion publica. CODIGO 0 es OK. |
| T_VALOR_AMPARO | RECORD | CONCEPTO VARCHAR2(2), DESCRIPCION VARCHAR2(100), VALOR_VIGENTE NUMBER, NUEVO_VALOR NUMBER, FECHA_NOVEDAD DATE, EDITABLE VARCHAR2(1) | - | Un concepto de valor del amparo. En entrada: CONCEPTO, VALOR_VIGENTE, NUEVO_VALOR y FECHA_NOVEDAD. En salida de consulta todos los campos. |
| T_LISTA_VALORES | TABLE |  | T_VALOR_AMPARO | Listado de conceptos de valor de un amparo (bloque RAV de la pantalla). |
| T_SALIDA_CONSULTA | RECORD | POLIZA NUMBER, NOMBRE_POLIZA VARCHAR2(200), ESTADO_POLIZA VARCHAR2(2), DESTINO_INMUEBLE VARCHAR2(10), DESTINO_DESCRIPCION VARCHAR2(100), TIPO_INMUEBLE VARCHAR2(10), TIPO_DESCRIPCION VARCHAR2(100), ARRENDATARIO_TIPO_ID VARCHAR2(5), ARRENDATARIO_ID VARCHAR2(20), ARRENDATARIO_NOMBRE VARCHAR2(200), CANON NUMBER, CUOTA_ADMINISTRACION NUMBER, LIMITE_COBERTURA NUMBER, LIMITE_INDEMNIZACION NUMBER, ESTRATEGIA VARCHAR2(2), DIRECCION VARCHAR2(200), CIUDAD_CODIGO VARCHAR2(10), CIUDAD_NOMBRE VARCHAR2(100), ESTRATO NUMBER, AREA NUMBER, TIENE_SEGURO VARCHAR2(1), TIENE_CUOTA VARCHAR2(1), INGRESO_POR_CONVENIO VARCHAR2(1), FECHA_INGRESO_CANON DATE, FECHA_INGRESO_CUOTA DATE, FECHA_AUMENTO DATE, FECHA_RETIRO_CANON DATE, FECHA_RETIRO_CUOTA DATE, FECHA_PERIODO DATE, AMPARO_HOGAR VARCHAR2(2), ASEGURADO_HOGAR_ANTERIOR NUMBER, VALORES T_LISTA_VALORES | - | Datos que devuelve la consulta de solicitud (DESPLEGAR_DATOS). VALORES trae los conceptos del amparo pedido en P_AMPARO. |

## Constantes

| nombre | tipo | valor | descripcion |
|---|---|---|---|
| C_CNF_RAMO | VARCHAR2(2) | '12' | Ramo de arrendamiento (P_CODIGO_RAMO). |
| C_CNF_CLASE_POLIZA | VARCHAR2(2) | '00' | Clase de poliza (P_CODIGO_CLASE). |
| C_CNF_NIT_POLIZA_BLOQUEADA | NUMBER | 860005412 | NIT de poliza sin novedades (Mantis 75660). |
| C_CNF_TIPO_POLIZA_COLECTIVA | VARCHAR2(1) | 'C' | Tipo de poliza admitido. |
| C_CNF_TIPO_RIESGO_GARANTIA | VARCHAR2(3) | 'CUM' | Tipo de riesgo Garantia 820 no admitido. |
| C_CNF_PORC_AUMENTO_CANON | NUMBER | 40 | Porcentaje maximo de aumento del canon sin reestudio. |
| C_CNF_LIMITE_DEVOLUCION | NUMBER | 200000 | Valor de devolucion sobre el cual se exige confirmacion. |
| C_CNF_MESES_NOVEDAD_ATRAS | NUMBER | 12 | Meses hacia atras permitidos para la fecha de novedad. |
| C_CNF_DIAS_REINGRESO | NUMBER | 365 | Dias maximos entre retiro y reingreso. |
| C_CNF_AREA_MINIMA | NUMBER | 1 | Metraje minimo. |
| C_CNF_AREA_MAXIMA | NUMBER | 400 | Metraje maximo. |
| C_CNF_ESTRATO_MINIMO | NUMBER | 1 | Estrato minimo. |
| C_CNF_ESTRATO_MAXIMO | NUMBER | 7 | Estrato maximo. |
| C_CNF_AUMENTO_COMERCIAL_DEF | NUMBER | 7 | Tipo de aumento comercial por defecto (PRMTROS 21). |
| C_CNF_PORC_COMERCIAL_DEF | NUMBER | 20 | Porcentaje comercial por defecto (PRMTROS 22). |
| C_CNF_IVA_COMERCIAL_DEF | VARCHAR2(1) | 'S' | IVA comercial por defecto (PRMTROS 23). |
| C_CNF_PRMTRO_COMERCIAL_CDGO | VARCHAR2(2) | '2' | PAR_CDGO y PAR_MDLO de parametros comerciales. |
| C_CNF_PRMTRO_IVA_CDGO | VARCHAR2(2) | '4' | PAR_CDGO del IVA vigente. |
| C_CNF_PRMTRO_IVA_MDLO | VARCHAR2(2) | '6' | PAR_MDLO del IVA vigente y de ciudad principal. |
| C_CNF_PRMTRO_IVA_VLOR1 | VARCHAR2(2) | '01' | PAR_VLOR1 del IVA vigente. |
| C_CNF_PRMTRO_CIUDAD_CDGO | VARCHAR2(2) | '3' | PAR_CDGO de la ciudad principal. |
| C_CNF_HORA_INGRESO_CESION | VARCHAR2(8) | '01:09:00' | Hora fija del ingreso en la nueva poliza. |
| C_CNF_TASA_ESPECIAL_CESION | VARCHAR2(2) | 'SI' | Tasa especial en el ingreso por cesion. |
| C_CNF_CERT_DIAS | NUMBER | 30 | Dias del certificado creado. |
| C_CNF_CERT_PORC | NUMBER | 100 | Porcentajes fijos del certificado. |
| C_MODULO_OPERACION | VARCHAR2(1) | '2' | Modulo Operacion. |
| C_MODULO_INDEMNIZACION | VARCHAR2(1) | '3' | Modulo Indemnizacion. |
| C_NVD_INGRESO | VARCHAR2(2) | '01' | Novedad ingreso. |
| C_NVD_RETIRO | VARCHAR2(2) | '02' | Novedad retiro. |
| C_NVD_MODIFICACION | VARCHAR2(2) | '03' | Novedad modificacion de datos. |
| C_NVD_AUMENTO | VARCHAR2(2) | '04' | Novedad aumento. |
| C_NVD_REINGRESO | VARCHAR2(2) | '05' | Novedad reingreso. |
| C_NVD_CESION | VARCHAR2(2) | '06' | Novedad cesion. |
| C_NVD_CAMBIO_INMUEBLE | VARCHAR2(2) | '07' | Novedad cambio de inmueble. |
| C_NVD_DEVOLUCION | VARCHAR2(2) | '09' | Novedad devolucion de primas. |
| C_NVD_DEVOLUCION_POLIZA | VARCHAR2(2) | '10' | Novedad devolucion por poliza. |
| C_NVD_RETIRO_CUOTA | VARCHAR2(2) | '15' | Novedad retiro de cuota. |
| C_NVD_DIRECCION | VARCHAR2(2) | '17' | Novedad ingreso de direccion de riesgo. |
| C_AMP_BASICO | VARCHAR2(2) | '01' | Amparo basico. |
| C_AMP_SIN_NOVEDAD_1 | VARCHAR2(2) | '02' | Amparo sin novedades. |
| C_AMP_SIN_NOVEDAD_2 | VARCHAR2(2) | '03' | Amparo sin novedades. |
| C_AMP_DANOS_FALTANTES | VARCHAR2(2) | '05' | Amparo Danos y Faltantes. |
| C_AMP_INTEGRAL | VARCHAR2(2) | '08' | Amparo Integral. |
| C_AMP_METRAJE | VARCHAR2(2) | '11' | Amparo que exige metraje con destino comercial. |
| C_AMP_CLAUSULA_PENAL | VARCHAR2(2) | '13' | Amparo clausula penal. |
| C_CPT_CANON | VARCHAR2(2) | '01' | Concepto canon. |
| C_CPT_CUOTA | VARCHAR2(2) | '02' | Concepto cuota de administracion. |
| C_CPT_RYR_ORIGEN | VARCHAR2(2) | '03' | Concepto cuyo valor alimenta el concepto '04'. |
| C_CPT_RYR_DESTINO | VARCHAR2(2) | '04' | Concepto que toma el valor del concepto '03'. |
| C_ESTADO_VIGENTE | VARCHAR2(1) | 'V' | Estado vigente de poliza. |
| C_DESTINO_COMERCIAL | VARCHAR2(1) | 'C' | Destino comercial. |
| C_RECHAZO_YA_ASEGURADO | PLS_INTEGER | 21 | Codigo de rechazo para amparo ya asegurado (RCHZOS_NVDDES). |
| C_RECHAZO_FECHA_ANTES_INGRESO | PLS_INTEGER | 5 | Codigo de rechazo en aumento con fecha anterior al ingreso. |
| C_RECHAZO_HOGAR_IGNORADO | PLS_INTEGER | 73 | Rechazo ignorado en el ingreso del anexo de hogar por cesion. |

## Códigos de resultado

| codigo | constante | categoria | http | reglas | descripcion |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 |  | Operacion exitosa. |
| 1001 | C_ERR_SOLICITUD_NULA | VALIDACION | 400 | RN-045 | Falta el numero de la solicitud. |
| 1002 | C_ERR_NOVEDAD_NULA | VALIDACION | 400 | RN-044, RN-NEW-28 | Novedad no indicada o desconocida. |
| 1003 | C_ERR_MODULO_NO_PERMITIDO | VALIDACION | 400 | RN-001, RN-NEW-25, RN-NEW-26, RN-NEW-28, RN-NEW-31 | Operacion no permitida desde el modulo indicado. |
| 1004 | C_ERR_SOLICITUD_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-05 | La solicitud no existe. |
| 1005 | C_ERR_REGISTROS_MULTIPLES | CONFLICTO | 409 | RN-NEW-05, RN-NEW-07 | Existe mas de un registro o poliza para la solicitud. |
| 1006 | C_ERR_POLIZA_NIT_BLOQUEADO | VALIDACION | 422 | RN-004 | Poliza sin novedades por NIT. |
| 1007 | C_ERR_POLIZA_INDIVIDUAL | VALIDACION | 422 | RN-002 | Poliza individual. |
| 1008 | C_ERR_POLIZA_GARANTIA_820 | VALIDACION | 422 | RN-003 | Poliza de garantia 820. |
| 1009 | C_ERR_POLIZA_NO_VIGENTE | CONFLICTO | 409 | RN-NEW-23 | Poliza no vigente; solo se permite cesion. |
| 1010 | C_ERR_AMPARO_NO_HABILITADO | VALIDACION | 422 | RN-NEW-24, RN-014 | Amparo sin novedades habilitadas. |
| 1011 | C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO | VALIDACION | 422 | RN-NEW-24 | Novedad no permitida para el amparo (APR_LMTCION_TPO). |
| 1012 | C_ERR_DIRECCION_RIESGO_FALTANTE | VALIDACION | 422 | RN-005 | La solicitud no tiene direccion de riesgo. |
| 1013 | C_ERR_CONVENIO_AUMENTO_INTEGRAL | VALIDACION | 422 | RN-NEW-21 | Solicitud por convenio no admite aumento del amparo integral. |
| 1014 | C_ERR_REINGRESO_MISMO_PERIODO | CONFLICTO | 409 | RN-NEW-25 | Ingreso de solicitud retirada en la misma poliza y periodo. |
| 1015 | C_ERR_REINGRESO_SIN_CONFIRMAR | CONFLICTO | 409 | RN-NEW-25 | Ingreso de solicitud retirada requiere confirmacion. |
| 1016 | C_ERR_SINIESTRADA_SIN_CONFIRMAR | CONFLICTO | 409 | RN-NEW-53 | Solicitud siniestrada sin confirmacion de continuar. |
| 1017 | C_ERR_CANON_SINIESTRADA | VALIDACION | 422 | RN-010 | Canon no puede aumentar con solicitud siniestrada. |
| 1018 | C_ERR_RETIRO_DANOS_VIGENTE | VALIDACION | 422 | RN-NEW-55 | No se retiran 02, 03, 04 con amparo 05 vigente. |
| 1019 | C_ERR_NO_ASEGURADA | VALIDACION | 422 | RN-NEW-55, RN-NEW-31, RN-NEW-27 | La solicitud o el amparo no esta asegurado. |
| 1020 | C_ERR_SINIESTRO_NO_ENCONTRADO | NO_ENCONTRADO | 404 | RN-013 | No hay siniestro asociado. |
| 1021 | C_ERR_SINIESTRO_OBJETADO | VALIDACION | 422 | RN-013 | Siniestro objetado o suspendido bloquea aumentos. |
| 1022 | C_ERR_SOLO_AMPARO_BASICO | VALIDACION | 422 | RN-023, RN-NEW-73 | Operacion solo para el amparo basico. |
| 1023 | C_ERR_POLIZA_DESTINO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-018 | Poliza destino no existe. |
| 1024 | C_ERR_POLIZA_DESTINO_NO_VIGENTE | CONFLICTO | 409 | RN-018 | Poliza destino no vigente. |
| 1025 | C_ERR_POLIZA_DESTINO_IGUAL | VALIDACION | 400 | RN-017 | Cesion a la misma poliza. |
| 1026 | C_ERR_CESION_RETIRO_NO_REGISTRADO | NO_ENCONTRADO | 404 | RN-019 | El retiro en la poliza actual no esta registrado. |
| 1027 | C_ERR_CESION_SOLICITUD_VIGENTE | CONFLICTO | 409 | RN-021 | La solicitud sigue vigente en RSGOS_VGNTES. |
| 1028 | C_ERR_CESION_MES_EXPEDICION | VALIDACION | 422 | RN-020 | Cesion anterior al mes de expedicion o del periodo. |
| 1030 | C_ERR_CLAUSULA_PENAL_NO_RETIRADA | VALIDACION | 422 | RN-031 | Clausula penal no retirada. |
| 1031 | C_ERR_TASA_CERO | VALIDACION | 422 | RN-047 | Tasa del riesgo en cero. |
| 1032 | C_ERR_RIESGO_NO_ASEGURADO_AMPARO | VALIDACION | 422 | RN-047 | Riesgo no asegurado por el amparo (devolucion). |
| 1033 | C_ERR_POLIZA_DEVOLUCION_NO_EXISTE | NO_ENCONTRADO | 404 | RN-046 | Poliza de devolucion no existe para compania y sucursal. |
| 1034 | C_ERR_HOGAR_SIN_ASISTENCIA | VALIDACION | 422 | RN-026-DIR | Amparo de hogar y ciudad sin convenio de asistencia. |
| 1035 | C_ERR_VALOR_NO_MODIFICABLE | VALIDACION | 400 | RN-NEW-01 | El amparo no permite modificar el valor asegurado. |
| 1036 | C_ERR_FECHAS_NOVEDAD_DIFERENTES | VALIDACION | 400 | RN-006 | Fechas de novedad diferentes en el ingreso. |
| 1037 | C_ERR_TIPO_INMUEBLE_DESTINO | VALIDACION | 400 | RN-NEW-19 | Tipo de inmueble no pertenece al destino. |
| 1038 | C_ERR_METRAJE_OBLIGATORIO | VALIDACION | 400 | RN-NEW-20 | Metraje obligatorio para amparo 11 comercial. |
| 1039 | C_ERR_CLIENTE_RESTRINGIDO | VALIDACION | 422 | RN-NEW-22 | Cliente restringido. |
| 1040 | C_ERR_CAMPO_OBLIGATORIO | VALIDACION | 400 | RN-NEW-72, RN-049, RN-048, RN-NEW-62, RN-025, RN-NEW-93, RN-NEW-17, RN-NEW-88, RN-NEW-89, RN-032 | Dato obligatorio ausente. |
| 1041 | C_ERR_VALOR_CERO | VALIDACION | 400 | RN-024, RN-NEW-64, RN-NEW-27 | El valor asegurado no puede ser cero. |
| 1042 | C_ERR_CONCEPTO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-33 | Concepto de valor no existe. |
| 1043 | C_ERR_FECHA_NOVEDAD_FUERA_RANGO | VALIDACION | 400 | RN-033, RN-034, RN-036, RN-037, RN-038, RN-039 | Fecha de novedad fuera del rango permitido. |
| 1044 | C_ERR_FECHA_DIA_NO_PRIMERO | VALIDACION | 400 | RN-035 | El dia de la fecha de novedad debe ser 01. |
| 1045 | C_ERR_DIRECCION_ESTANDAR | VALIDACION | 400 | RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR | Direccion no valida segun la estandarizacion. |
| 1046 | C_ERR_CIUDAD_NO_AUTORIZADA | VALIDACION | 422 | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | Inmueble fuera de zonas de cobertura. |
| 1047 | C_ERR_CIUDAD_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | No se encontro la ciudad. |
| 1048 | C_ERR_ESTRATO_INVALIDO | VALIDACION | 400 | RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR | Estrato fuera de 1 a 7. |
| 1049 | C_ERR_AREA_INVALIDA | VALIDACION | 400 | RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR | Metraje fuera de 1 a 400. |
| 1050 | C_ERR_CANON_REESTUDIO | CONFLICTO | 409 | RN-011 | Aumento del canon sobre el porcentaje requiere reestudio. |
| 1051 | C_ERR_DEVOLUCION_MENOR_UN_PESO | VALIDACION | 400 | RN-027 | Devolucion menor a 1 peso. |
| 1052 | C_ERR_DEVOLUCION_SUPERA_PRIMA | VALIDACION | 422 | RN-028 | Devolucion supera la prima. |
| 1053 | C_ERR_DEVOLUCION_MAS_DE_UN_ANIO | VALIDACION | 422 | RN-029 | Amparo 13 ingresado hace 12 meses o mas. |
| 1054 | C_ERR_DEVOLUCION_SINIESTRO | VALIDACION | 422 | RN-030 | Amparo 13 con siniestro. |
| 1055 | C_ERR_DEVOLUCION_ALTA_SIN_CONFIRMAR | CONFLICTO | 409 | RN-NEW-87 | Devolucion sobre el limite sin confirmacion. |
| 1056 | C_ERR_REINGRESO_NO_ASEGURADO_PREVIO | VALIDACION | 422 | RN-NEW-29 | Solicitud no estuvo asegurada por el amparo 13. |
| 1057 | C_ERR_REINGRESO_MAS_DE_UN_ANIO | VALIDACION | 422 | RN-NEW-29 | Reingreso despues de un anio del retiro. |
| 1058 | C_ERR_REINGRESO_LIMITE_COBERTURA | VALIDACION | 422 | RN-NEW-29 | Retirada automaticamente por limite de cobertura. |
| 1059 | C_ERR_DIRECCION_RIESGO_EXISTE | CONFLICTO | 409 | RN-NEW-32 | La direccion de riesgo ya existe. |
| 1060 | C_ERR_CUOTA_ASEGURADA | CONFLICTO | 409 | RN-007 | La cuota de administracion ya esta asegurada. |
| 1061 | C_ERR_INGRESO_AMPARO_NO_PERMITIDO | VALIDACION | 422 | RN-NEW-36 | No se puede ingresar este amparo. |
| 1062 | C_ERR_AMPARO_YA_ASEGURADO | CONFLICTO | 409 | RN-015 | La solicitud ya esta asegurada por el amparo. |
| 1063 | C_ERR_RECHAZO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-39, RN-NEW-54, RN-NEW-65 | Codigo de rechazo no existe en RCHZOS_NVDDES. |
| 1064 | C_ERR_RECHAZO_BLOQUEANTE | VALIDACION | 422 | RN-NEW-39, RN-NEW-54, RN-NEW-60, RN-NEW-65, RN-NEW-69, RN-NEW-70 | Rechazo de tipo E de la validacion manual. |
| 1065 | C_ERR_RECHAZO_SIN_CONFIRMAR | CONFLICTO | 409 | RN-NEW-39, RN-NEW-54, RN-NEW-60, RN-NEW-65, RN-NEW-69, RN-NEW-70 | Rechazo no bloqueante sin confirmacion de continuar. |
| 1066 | C_ERR_CERTIFICADO_NO_ENCONTRADO | NO_ENCONTRADO | 404 | RN-NEW-16, RN-NEW-54, RN-NEW-65 | No se encontro certificado de la poliza. |
| 1067 | C_ERR_CERTIFICADO_PERIODO_ATRAS | VALIDACION | 422 | RN-NEW-16 | Certificado de un periodo atras. |
| 1068 | C_ERR_EXTRACTOS_SIN_NUMERACION | VALIDACION | 422 | RN-NEW-41 | No existe numeracion de extractos. |
| 1069 | C_ERR_RUTINA_EXTERNA | VALIDACION | 422 | RN-NEW-42, RN-NEW-66, RN-NEW-80, RN-NEW-88, RN-NEW-89, RN-NEW-17, RN-NEW-30, RN-NEW-57, RN-NEW-63, RN-NEW-71 | Mensaje de rechazo devuelto por una rutina de negocio existente (PRC_NOVEDADES, PRC_DEV_PRIMAS, etc.). |
| 1070 | C_ERR_CESION_ASISTENCIA | VALIDACION | 422 | RN-NEW-81 | Poliza destino sin convenio de asistencia. |
| 1071 | C_ERR_CESION_IVA_TASA | NO_ENCONTRADO | 404 | RN-NEW-81 | No se encontro IVA o tasa del amparo. |
| 1072 | C_ERR_CESION_FECHA_INGRESO | NO_ENCONTRADO | 404 | RN-NEW-80, RN-NEW-84 | No se encontro la fecha de ingreso del riesgo o del amparo. |
| 1073 | C_ERR_LIMITE_INDEMNIZACION_CERO | VALIDACION | 422 | RN-NEW-79 | No existe limite de pagos para la solicitud y fecha de mora. |
| 1074 | C_ERR_CONTRATOS_MULTIPLES | CONFLICTO | 409 | RN-NEW-74 | Mas de un registro de contrato. |
| 1075 | C_ERR_RETIRO_ADICIONAL | VALIDACION | 422 | RN-NEW-56 | Error en retiro del seguro con riesgos vigentes (Mantis 3535). |
| 1076 | C_ERR_AJUSTE_SIN_PERMISO | VALIDACION | 422 | RN-NEW-67 | Aumento desde indemnizaciones no permitido. |
| 1901 | C_NTF_CONVENIO | NOTIFICACION | 200 | RN-NEW-03, RN-NEW-21 | Solicitud ingreso por convenio. |
| 1902 | C_NTF_POLIZA_OTRA_SUCURSAL | NOTIFICACION | 200 | RN-NEW-08, RN-NEW-11, RN-NEW-16 | Poliza pertenece a otra sucursal o no se encontro. |
| 1903 | C_NTF_AUMENTO_HOGAR | NOTIFICACION | 200 | RN-012 | Aumento del canon genera aumento en hogar. |
| 1904 | C_NTF_SIN_CAMBIOS | NOTIFICACION | 200 | RN-012 | No se registraron cambios en los valores. |
| 1905 | C_NTF_SUSPENDIDO_OTRA_CAUSAL | NOTIFICACION | 200 | RN-NEW-77 | Siniestro suspendido por otra causal. |
| 1906 | C_NTF_SINIESTRADA | NOTIFICACION | 200 | RN-NEW-76, RN-NEW-60 | Solicitud siniestrada; se actualizan siniestros. |
| 1907 | C_NTF_FECHA_INGRESO_NO_ENCONTRADA | NOTIFICACION | 200 | RN-NEW-09 | No se encontro fecha de ingreso del canon. |
| 1908 | C_NTF_RESTRINGIDO | NOTIFICACION | 200 | RN-NEW-42, RN-NEW-54, RN-NEW-66, RN-NEW-80 | Mensaje informativo con la palabra restringido. |
| 1909 | C_NTF_NOVEDAD_RECHAZADA | NOTIFICACION | 200 | RN-NEW-40 | Se registro el rechazo de la novedad. |
| 2001 | C_ERR_DEPENDENCIA_NO_DISPONIBLE | DEPENDENCIA | 503 |  | Conexion a base remota o paquete externo no disponible (-3114). |
| 3001 | C_ERR_PERSISTENCIA | INTERNO | 500 | RN-NEW-41, RN-NEW-44, RN-NEW-45, RN-NEW-46, RN-NEW-48, RN-NEW-50, RN-NEW-51, RN-NEW-52, RN-NEW-58, RN-NEW-59, RN-NEW-61, RN-NEW-74, RN-NEW-75, RN-NEW-76, RN-NEW-82, RN-NEW-85, RN-NEW-86, RN-022, RN-NEW-40, RN-NEW-78, RN-NEW-79 | Error al insertar, actualizar o borrar. |
| 3002 | C_ERR_CONSULTA | INTERNO | 500 | RN-NEW-10, RN-NEW-11, RN-NEW-15, RN-NEW-16, RN-NEW-46 | Error al consultar datos. |
| 9999 | C_ERR_INTERNO | INTERNO | 500 |  | Error no esperado. |

## Procedimientos

| seccion | nombre | visibilidad | reglas | sentencias_sql | llama_a | descripcion |
|---|---|---|---|---|---|---|
| 1 | FUN_CATEGORIA | privado |  | 0 |  | Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) a partir del codigo. |
| 1 | FUN_FECHA_CON_HORA | privado |  | 0 |  | Devuelve TRUNC(fecha) mas la hora actual: TRUNC(F) + (SYSDATE - TRUNC(SYSDATE)). |
| 1 | PRC_AGREGAR_AVISO | privado |  | 0 |  | Acumula en el contexto una notificacion (codigo C_NTF_*) que no detiene la operacion. |
| 1 | PRC_FINALIZAR_RESULTADO | privado |  | 0 | PRC_SET_OK | Si no hubo error, devuelve OK o el primer aviso acumulado con el mensaje de exito. |
| 1 | PRC_LOG | privado |  | 0 |  | Traza con DBMS_APPLICATION_INFO.SET_CLIENT_INFO; el unico WHEN OTHERS NULL permitido. |
| 1 | PRC_SET_ERROR | privado |  | 0 | FUN_CATEGORIA, PRC_LOG | Llena T_RESULTADO con codigo de error, mensaje saneado y regla; el detalle tecnico va solo al log. |
| 1 | PRC_SET_OK | privado |  | 0 | FUN_CATEGORIA | Llena T_RESULTADO con codigo 0 y el mensaje de exito. |
| 2 | PRC_CALCULAR_FECHA_PERIODO | privado | RN-NEW-16, RN-NEW-11 | 3 | PRC_SET_ERROR, PRC_AGREGAR_AVISO | TRAER_FECHA: certificado y estado de PLZAS, fecha del certificado contra el periodo, FCHAS_PGO; marca en el contexto si hay que crear certificado; deja FECHA_PERIODO y PERIODO MMYYYY; certificado de periodo atras rechaza. |
| 2 | PRC_CARGAR_AMPARO | privado |  | 1 | PRC_SET_ERROR | Lee de AMPROS_PRDCTO los atributos del amparo (APR_MDFCA_VLRES, APR_LMTCION_TPO, APR_TPO_AMPRO, APR_TRFCION_EXTRNA) y los deja en el contexto. |
| 2 | PRC_CARGAR_AMPARO_HOGAR | privado | RN-NEW-15 | 2 | PRC_SET_ERROR | Amparo con APR_TRFCION_EXTRNA = 'S' (mas de uno o falla rechaza) y valor asegurado vigente anterior mayor a cero (0 si no existe). |
| 2 | PRC_CARGAR_ARRENDATARIO | privado | RN-NEW-07 | 3 | PRC_SET_ERROR | Carga el arrendatario vigente (RSGOS_VGNTES) o el ultimo retirado (RSGOS_RCBOS y PRSNAS) con nombre por PK_TERCEROS.F_NOMBRES; mas de una fila rechaza (dos polizas). |
| 2 | PRC_CARGAR_BANDERAS_SEGURO | privado | RN-NEW-02 | 2 | PRC_SET_ERROR | Calcula TIENE_SEGURO (RSGOS_VGNTES) y TIENE_CUOTA (RSGOS_VGNTES_AVLOR concepto '02' con valor distinto de 0). |
| 2 | PRC_CARGAR_CONVENIO | privado | RN-NEW-03 | 1 | PRC_AGREGAR_AVISO | Determina si la solicitud ingreso por convenio vigente (CNV_RADICACIONES y CNV_CONVENIO_PARTICULAR, estado V, vigencia no vencida) y agrega el aviso. |
| 2 | PRC_CARGAR_DIRECCION_RIESGO | privado | RN-NEW-06 | 3 | PRC_SET_ERROR | Carga ciudad, direccion, estrato, nombre de ciudad y area de la direccion 'R' con V_DIVISION_POLITICAS; respaldo en la 'E' y luego en 'R' por SES_NMRO. |
| 2 | PRC_CARGAR_DOMINIOS_INMUEBLE | privado | RN-NEW-06 | 2 | PRC_SET_ERROR | Resuelve significados de TIPO_INMUEBLE y DESTINO_INMUEBLE con CG_REF_CODES. |
| 2 | PRC_CARGAR_FECHAS_ADICIONALES | privado | RN-NEW-09, RN-NEW-10 | 3 | PRC_SET_ERROR | Fechas de ingreso, aumento y retiro para amparos adicionales de forma analoga al canon. |
| 2 | PRC_CARGAR_FECHAS_AUMENTO_RETIRO | privado | RN-NEW-10 | 3 | PRC_SET_ERROR | Ultima fecha de aumento ('04'), de retiro del canon ('02' concepto '01') con poliza y periodo de retiro, y de retiro de la cuota (MIN concepto '02'). |
| 2 | PRC_CARGAR_FECHA_INGRESO_CANON | privado | RN-NEW-09 | 3 | PRC_AGREGAR_AVISO | Fecha de ingreso del canon: MIN de RSGOS_VGNTES_NVDDES, luego RSGOS_RCBOS_NVDAD, luego RVI_FCHA_DSDE_ACTUAL; si no hay agrega aviso. |
| 2 | PRC_CARGAR_FECHA_INGRESO_CUOTA | privado | RN-NEW-09 | 2 |  | Fecha de ingreso de la cuota: MAX de RSGOS_VGNTES_NVDDES con RSGOS_VGNTES_NVLOR concepto '02'; si no, RSGOS_RCBOS_NVDAD. |
| 2 | PRC_CARGAR_PARAMETROS_COMERCIALES | privado | RN-008 | 3 |  | Con destino 'C' lee de PRMTROS tipo de aumento, porcentaje e IVA comercial con valores por defecto; otros destinos los deja nulos. |
| 2 | PRC_CARGAR_POLIZA | privado | RN-NEW-08, RN-NEW-11 | 2 | PRC_AGREGAR_AVISO, PRC_SET_ERROR | Consulta estado, tipo, tipo de riesgo y asistencia de la poliza con sucursal, compania y tipo 'C'; si no la halla agrega aviso de otra sucursal; carga nombre y estado por clase y ramo. |
| 2 | PRC_CARGAR_SOLICITUD | privado | RN-NEW-04, RN-NEW-05 | 3 | PRC_SET_ERROR | Lee poliza, destino, tipo, arrendatario, canon, cuota, limites y estrategia desde SLCTDES_ESTDIOS, DIRECCIONES y ARRNDTRIOS; si no hay datos busca en RSGOS_VGNTES y RSGOS_RCBOS; no existente rechaza; TOO_MANY_ROWS rechaza. |
| 2 | PRC_CARGAR_VALORES_AMPARO | privado | RN-NEW-12 | 3 | PRC_SET_ERROR | Carga valores vigentes, o ultimos historicos, o conceptos del amparo con valor 0; con amparo '01' sin datos el primer concepto toma P_CANON y el segundo P_CUOTA. |
| 2 | PRC_VALIDAR_DIRECCION_EXISTENTE | privado | RN-005 | 0 | PRC_SET_ERROR | Sin direccion R, E ni ARRNDTRIOS: con novedad 17 y modulo 2 continua si la entrada trae la direccion; en otro caso rechaza. |
| 2 | PRC_VALIDAR_ENTRADA_BASE | privado | RN-045, RN-044 | 0 | PRC_SET_ERROR | Rechaza si falta la solicitud o la novedad de la operacion (determinada por la operacion publica en el contexto); valida usuario y modulo permitido ('2' o '3'). |
| 2 | PRC_VALIDAR_MODULO_NOVEDAD | privado | RN-001, RN-NEW-25, RN-NEW-26, RN-NEW-28 | 0 | PRC_SET_ERROR | Con modulo '3' rechaza ingreso, retiro, cambio, devolucion, cesion y reingreso; ingreso, retiro, cambio, cesion, modificacion, retiro de cuota, direccion y reingreso exigen modulo '2'; devolucion y 10 sin restriccion; novedad desconocida se rechaza. |
| 2 | PRC_VALIDAR_POLIZA_SOLICITUD | privado | RN-002, RN-003, RN-004, RN-NEW-23 | 1 | PRC_SET_ERROR | Rechaza poliza del NIT bloqueado, tipo 'I', riesgo 'CUM' y poliza no vigente salvo cesion. |
| 3 | PRC_CALCULAR_ANCLAS_CONCEPTOS | privado | RN-NEW-34, RN-NEW-35 | 0 |  | Del mismo envio conserva el valor del concepto '03' (RYR), que alimenta el '04', y la fecha del concepto '01' como ancla de los demas conceptos. |
| 3 | PRC_CALCULAR_CAMBIO_DIRECCION | privado | RN-NEW-49 | 0 |  | Compara ciudad, direccion, estrato y area enviados con la direccion R existente; marca si hay que actualizar. |
| 3 | PRC_CALCULAR_IVA_TASA_CESION | privado | RN-NEW-81 | 3 | PRC_SET_ERROR | IVA vigente de PRMTROS, tasa del amparo en TRFA_AMPROS_PRDCTO (tipo C) y asistencia de la poliza destino; porcentaje 'V' sin asistencia rechaza. |
| 3 | PRC_CALCULAR_RANGO_LIQUIDACION | privado | RN-NEW-78 | 3 | PRC_SET_ERROR | Sin otra suspension y mes del retiro distinto del periodo de pago, calcula FECHA_DESDE..FECHA_HASTA por siniestro en estado 01 o 02 con pago distinto de 03. |
| 3 | PRC_CALCULAR_RETIRO_TOTAL | privado | RN-NEW-26, RN-NEW-56 | 2 | PRC_SET_ERROR | Cuenta si la solicitud quedo sin amparo basico en RSGOS_VGNTES_AMPRO y si no quedan filas en RSGOS_VGNTES; deja los indicadores en el contexto. |
| 3 | PRC_CALCULAR_SUSPENSION_OTRA_CAUSAL | privado | RN-NEW-77 | 2 | PRC_SET_ERROR | PRC_VALIDA_ORDEN: recorre SSPNSNES_SNSTROS (codigo distinto de '21', sin levante) y compara con VLQ_FCHA_MDFCCION de liquidaciones 'O'; deja EXISTE y fecha en el contexto. |
| 3 | PRC_CALCULAR_VALOR_AMPARO | privado | RN-NEW-13, RN-NEW-14 | 0 | PRC_SET_ERROR | Amparo distinto de '01' sin valores: si APR_MDFCA_VLRES = 'S' valor 0 editable; si no PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA. Amparo 13: PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL con CHK_IVA. |
| 3 | PRC_EJECUTAR_VALIDA_MANUAL | privado | RN-NEW-38 | 0 | PRC_SET_ERROR | Con ENTRO = 0 llama PKG_OPERACION.PRC_VALIDA_MANUAL con la novedad del contexto y deja RECHAZO y MENSAJE. |
| 3 | PRC_ESTANDARIZAR_DIRECCION | privado | RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR | 0 | PRC_SET_ERROR | Llama Pk_Terceros.PRC_VALIDAR_DIRECCION (en ingreso solo con novedad 01); reemplaza la direccion por la estandarizada; nula o con mensaje rechaza. |
| 3 | PRC_PREPARAR_REGISTROS_INGRESO | privado | RN-NEW-18, RN-NEW-36, RN-NEW-37 | 0 | FUN_FECHA_CON_HORA, PRC_SET_ERROR | Contador de cuota; fecha >= SYSDATE - 12 meses y amparo distinto de 02/03; fecha con hora actual; omite concepto '02' con valor 0; fuerza rechazo 21 en amparos distintos de '01' ya asegurados. |
| 3 | PRC_VALIDAR_AMPARO_BASICO | privado | RN-023, RN-NEW-73 | 0 | PRC_SET_ERROR | Cambio de inmueble y cesion solo con amparo '01'. |
| 3 | PRC_VALIDAR_AMPARO_NOVEDAD | privado | RN-NEW-24, RN-014 | 0 | PRC_SET_ERROR | Rechaza amparos 02 y 03 en toda novedad y los amparos APR_LMTCION_TPO = 'S' en novedades 04, 05, 03, 10, 15 y 17; el reingreso solo rechaza 02 y 03. |
| 3 | PRC_VALIDAR_AMPARO_YA_ASEGURADO | privado | RN-015 | 1 | PRC_SET_ERROR | Si el concepto no es '02' y existe RSGOS_VGNTES_AMPRO para solicitud y amparo, rechaza. |
| 3 | PRC_VALIDAR_AREA | privado | RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR | 0 | PRC_SET_ERROR | Area no nula debe estar entre 1 y 400; sirve a SES, DRC, DRC2 y DIR. |
| 3 | PRC_VALIDAR_ASEGURADO | privado | RN-NEW-31, RN-NEW-27 | 0 | PRC_SET_ERROR | Modificacion exige valor vigente distinto de 0; aumento solo procesa conceptos con valor vigente distinto de 0 o concepto '02'. |
| 3 | PRC_VALIDAR_CESION_CAMPOS | privado | RN-NEW-72, RN-017 | 0 | PRC_SET_ERROR | Poliza destino obligatoria y distinta de la poliza de origen. |
| 3 | PRC_VALIDAR_CESION_PERIODO | privado | RN-020 | 1 | PRC_SET_ERROR | Mes de expedicion de la poliza destino frente al periodo y al mes del retiro. |
| 3 | PRC_VALIDAR_CESION_RETIRO | privado | RN-019, RN-021 | 2 | PRC_SET_ERROR | El ultimo retiro (MAX REN_FCHA_NVDAD tipo '02') debe existir en la poliza actual y la solicitud no debe seguir en RSGOS_VGNTES. |
| 3 | PRC_VALIDAR_CIUDAD | privado | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | 1 | PRC_SET_ERROR | Ciudad no nula: FUN_CIUDADES_AUTORIZADAS(ciudad, sucursal) = 'N' rechaza; luego nombre en V_DIVISION_POLITICAS; sirve a SES, DRC, DRC2 y DIR. |
| 3 | PRC_VALIDAR_CLIENTE_RESTRINGIDO | privado | RN-NEW-22 | 0 | PRC_SET_ERROR | Con poliza vigente y novedad distinta de retiro llama PK_TERCEROS.CLIENTE_RESTRINGIDO; resultado '1' o '2' rechaza (decision abierta para '2'); mensaje restringido informativo en ingreso. |
| 3 | PRC_VALIDAR_CONCEPTO | privado | RN-NEW-33 | 1 | PRC_SET_ERROR | El concepto debe existir en VLRES_PRDCTO para el ramo; con concepto '04' el nuevo valor es el del '03'. |
| 3 | PRC_VALIDAR_CUOTA_ASEGURADA | privado | RN-007 | 0 | PRC_SET_ERROR | Bloquea ingreso del concepto '02' del amparo '01' si TIENE_SEGURO y TIENE_CUOTA. |
| 3 | PRC_VALIDAR_DEVOLUCION_ALTA | privado | RN-NEW-87 | 0 | PRC_SET_ERROR | Si el valor supera C_CNF_LIMITE_DEVOLUCION exige P_CONFIRMA_DEVOLUCION_ALTA = 'S'. |
| 3 | PRC_VALIDAR_DEVOLUCION_CAMPOS | privado | RN-049, RN-048, RN-NEW-88, RN-NEW-89 | 0 | PRC_SET_ERROR | Valor de devolucion obligatorio (antes de las demas validaciones), razon obligatoria, y poliza obligatoria en devolucion por poliza. |
| 3 | PRC_VALIDAR_DIRECCION_OBLIGATORIA | privado | RN-025, RN-NEW-62, RN-NEW-93 | 0 | PRC_SET_ERROR | Direccion del nuevo inmueble obligatoria en cambio y modificacion; direccion y ciudad obligatorias en direccion de riesgo. |
| 3 | PRC_VALIDAR_EDITABILIDAD_VALOR | privado | RN-NEW-01 | 0 | PRC_SET_ERROR | En aumento el valor enviado solo se acepta si APR_MDFCA_VLRES = 'S'; si no, debe coincidir con el calculado por PRC_VALOR_PRIMA. |
| 3 | PRC_VALIDAR_ESTRATO | privado | RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR | 0 | PRC_SET_ERROR | Estrato no nulo debe estar en 1 a 7; sirve a ingreso (SES), cambio (DRC), modificacion (DRC2) y direccion de riesgo (DIR). |
| 3 | PRC_VALIDAR_FECHAS_IGUALES_INGRESO | privado | RN-006 | 0 | PRC_SET_ERROR | En ingreso compara la fecha de cada concepto con NUEVO_VALOR > 0 con la del concepto inmediato anterior. |
| 3 | PRC_VALIDAR_FECHA_NOVEDAD_BASICA | privado | RN-032, RN-033, RN-034, RN-035, RN-036 | 0 | PRC_SET_ERROR | Fecha obligatoria; no menor al ingreso del canon; sin ingreso del canon y concepto distinto de '01' no menor al ancla o al periodo; dia 01 con TO_CHAR(fecha,'DD'); anio no menor al actual menos 1. |
| 3 | PRC_VALIDAR_FECHA_NOVEDAD_PERIODO | privado | RN-037, RN-038, RN-039 | 1 | PRC_SET_ERROR | Ano-mes no mayor al mes siguiente; no menor a 12 meses atras; en ingreso con cuota y solicitud existente la fecha debe ser la del periodo. |
| 3 | PRC_VALIDAR_LIMITE_INDEMNIZACION | privado | RN-NEW-79 | 1 | PRC_SET_ERROR | Lee LIR_LMTE_INDMNZCION por solicitud y fecha de mora; cero rechaza; ademas determina si hay factura negativa. |
| 3 | PRC_VALIDAR_METRAJE_AMPARO | privado | RN-NEW-20 | 0 | PRC_SET_ERROR | Amparo 11 con destino 'C' y novedad distinta de retiro exige area mayor que cero (un solo parametro P_AREA o el area existente). |
| 3 | PRC_VALIDAR_POLIZA_DESTINO | privado | RN-018 | 1 | PRC_SET_ERROR | La poliza destino debe existir (sin filtrar sucursal ni compania) y estar vigente. |
| 3 | PRC_VALIDAR_POLIZA_DEVOLUCION | privado | RN-046 | 1 | PRC_SET_ERROR | La poliza debe existir en PLZAS con la compania y sucursal; obtiene el nombre. |
| 3 | PRC_VALIDAR_REESTUDIO_CANON | privado | RN-011 | 0 | PRC_SET_ERROR | Sin novedad juridica y concepto '01': si el nuevo valor supera el vigente mas C_CNF_PORC_AUMENTO_CANON exige P_ACEPTA_REESTUDIO = 'S'; con aceptacion deja marca de auditoria. |
| 3 | PRC_VALIDAR_RELIQUIDACION | privado | RN-NEW-17 | 0 | PRC_SET_ERROR | Amparo y su descripcion obligatorios para reliquidar con nueva tasa. |
| 3 | PRC_VALIDAR_RETIRO_PREVIO | privado | RN-NEW-25 | 0 | PRC_SET_ERROR | Con retiro previo: misma poliza y periodo rechaza; otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'. |
| 3 | PRC_VALIDAR_TASA_DEVOLUCION | privado | RN-047 | 2 | PRC_SET_ERROR | Tasa vigente de RSGOS_VGNTES_AMPRO o la ultima de RSGOS_RCBOS_AMPRO; sin tasa el riesgo no esta asegurado; tasa cero o nula rechaza. |
| 3 | PRC_VALIDAR_TIPO_INMUEBLE_DESTINO | privado | RN-NEW-19 | 1 | PRC_SET_ERROR | Cuenta V_TIPO_INMUEBLE con VALOR igual al destino; cero rechaza. |
| 3 | PRC_VALIDAR_VALOR_ASEGURADO | privado | RN-024, RN-NEW-64, RN-NEW-27 | 0 | PRC_SET_ERROR | El nuevo valor no puede ser cero salvo concepto '02'; marca V_AUMENTO cuando algun concepto cambia. |
| 4 | PRC_MANEJAR_RECHAZO | privado | RN-NEW-39, RN-NEW-40 | 1 | PRC_SET_ERROR, PRC_AGREGAR_AVISO | Consulta RCHZOS_NVDDES; no existente rechaza; tipo 'E' rechaza; otro tipo continua solo con P_CONFIRMA_CONTINUAR (amparo 13 con 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_CP); con P_RECHAZAR_NOVEDAD = 'S' y fecha vigente marca que se registre el rechazo. |
| 4 | PRC_VALIDAR_AUMENTO_SINIESTRO | privado | RN-013 | 2 | PRC_SET_ERROR | Modulo '3': ultimo siniestro (MAX SNA_NMRO_SNSTRO) y estados; sin siniestro rechaza; estado de pago 02 o 03 con siniestro distinto de 03 rechaza. |
| 4 | PRC_VALIDAR_CANON_SINIESTRADA | privado | RN-010 | 0 | PRC_SET_ERROR | Con novedad juridica y concepto '01' el canon nuevo no puede ser mayor al actual. |
| 4 | PRC_VALIDAR_CONVENIO_AUMENTO | privado | RN-NEW-21 | 0 | PRC_SET_ERROR, PRC_AGREGAR_AVISO | Con convenio vigente: amparo '08' y novedad 04 rechaza; novedad 06 agrega aviso de tasas del convenio. |
| 4 | PRC_VALIDAR_DEVOLUCION_CP_ANTIGUEDAD | privado | RN-029, RN-030 | 3 | PRC_SET_ERROR | Amparo 13: ingreso hace 12 meses o mas no admite devolucion; solicitud con siniestro del amparo 13 tampoco. |
| 4 | PRC_VALIDAR_DEVOLUCION_CP_CAMPOS | privado | RN-027, RN-031 | 0 | PRC_SET_ERROR | Amparo 13: devolucion no menor a 1 peso; la fecha de retiro (FECHA_RETIRO_SEG) debe existir. |
| 4 | PRC_VALIDAR_DEVOLUCION_PRIMA_NETA | privado | RN-028 | 2 | PRC_SET_ERROR | Prima de referencia de RSGOS_VGNTES_AVLOR o REN_VLOR_DFRNCIA tipo '11'; la devolucion no puede superarla salvo prima 0. |
| 4 | PRC_VALIDAR_DIRECCION_HOGAR | privado | RN-026-DIR | 1 | PRC_SET_ERROR | Riesgo con amparo de hogar y FUN_SERVICIO_ASISTENCIA(ciudad) = 'N' rechaza el ingreso de la direccion. |
| 4 | PRC_VALIDAR_DIRECCION_NO_EXISTE | privado | RN-NEW-32 | 1 | PRC_SET_ERROR | Novedad 17: si ya existe direccion R rechaza indicando la novedad de modificacion. |
| 4 | PRC_VALIDAR_REINGRESO | privado | RN-NEW-29 | 3 | PRC_SET_ERROR | Amparo 13 exige retiro previo; menos de 365 dias desde el ultimo retiro; solicitud no existente en RETIROS_SEGURO_COBERTURA. |
| 4 | PRC_VALIDAR_RETIRO_AMPARO | privado | RN-NEW-55, RN-NEW-53 | 1 | PRC_SET_ERROR | Retiro de 02, 03 o 04 con amparo '05' vigente rechaza; valor vigente 0 y amparo distinto de 01 y 11 rechaza; novedad juridica exige P_CONTINUA_SINIESTRADA. |
| 5 | PRC_ACTUALIZAR_CONTRATO_CESION | privado | RN-NEW-74 | 2 | PRC_SET_ERROR | Cuenta RSGOS_VGNTES_CNTRTOS: uno actualiza RVC_NMRO_PLZA a la poliza destino; mas de uno rechaza; cero no hace nada. |
| 5 | PRC_ACTUALIZAR_DESTINO_TIPO | privado | RN-NEW-45 | 2 | PRC_SET_ERROR | Actualiza SES_DSTNO_INMBLE y SES_TPO_INMBLE si cambiaron; sin fila actualizada rechaza. |
| 5 | PRC_ACTUALIZAR_DEUDAS_CESION | privado | RN-NEW-76 | 1 | PRC_SET_ERROR | Actualiza DAR_NMRO_PLZA en DDAS_ARRNDTRIOS con la poliza destino. |
| 5 | PRC_ACTUALIZAR_DOCUMENTOS_CESION | privado | RN-NEW-74 | 2 | PRC_SET_ERROR | Con un contrato y documentos de siniestro actualiza DDS_NMRO_PLZA a la poliza destino. |
| 5 | PRC_ACTUALIZAR_ESTADO_PAGO_CESION | privado | RN-NEW-77 | 1 | PRC_AGREGAR_AVISO, PRC_SET_ERROR | Con otra suspension existente deja SNA_ESTDO_PGO = '02' y agrega aviso de pagos no activados. |
| 5 | PRC_ACTUALIZAR_ESTRATEGIA_CESION | privado | RN-022 | 2 | PRC_SET_ERROR | Si la poliza actual es tipo 'C' y la estrategia es '3' la pasa a '5'; se ejecuta antes de actualizar la poliza. |
| 5 | PRC_ACTUALIZAR_LIMITE_CESION | privado | RN-NEW-79 | 1 | PRC_SET_ERROR | Actualiza LIR_NMRO_PLZA de LMTES_IND_RSGOS a la poliza destino. |
| 5 | PRC_ACTUALIZAR_POLIZA_CESION | privado | RN-NEW-86 | 2 | PRC_SET_ERROR | UPDATE SLCTDES_ESTDIOS.SES_NMRO_PLZA a la poliza destino; si no halla fila por SES_NMRO usa ARRNDTRIOS. |
| 5 | PRC_ACTUALIZAR_SINIESTROS_CESION | privado | RN-NEW-76 | 2 | PRC_AGREGAR_AVISO, PRC_SET_ERROR | Solicitud siniestrada: por cada deuda en estado 01 o 03 calcula el nuevo estado de pago (02/04 a 01, 05/02 a 04, 01/02 a 00), registra auditoria y actualiza SNA_NMRO_PLZA en AVSOS_SNSTROS. |
| 5 | PRC_APLICAR_TASA | privado | RN-NEW-17 | 0 | PRC_SET_ERROR | Llama ACTUALIZAR_TASA con amparo, ramo, sucursal, compania, tasa, solicitud, clase, poliza y usuario; mensaje devuelto rechaza, sin mensaje reliquida. |
| 5 | PRC_AUDITAR_NOVEDAD | privado | RN-NEW-43, RN-NEW-68, RN-011 | 0 | PRC_SET_ERROR | Llama insertar_auditoria para RSGOS_VGNTES_NVDDES con motivo 'Pasa el limite permitido' o 'Pasa el porcentaje permitido', con ENTRO = 0 y rechazo no bloqueante o aceptacion de reestudio. |
| 5 | PRC_BORRAR_LIQUIDACION_NEGATIVA | privado | RN-NEW-79 | 0 | PRC_SET_ERROR | Con factura negativa (VERIFICAR_FACTURA_N = 'S') llama BORRAR_LIQUIDACION_NEG para no cobrarla a la nueva poliza. |
| 5 | PRC_BORRAR_VIGENTES_CABECERA | privado | RN-NEW-59 | 2 | PRC_SET_ERROR | Borra SLCTDES_VGNTES y RSGOS_VGNTES de la solicitud. |
| 5 | PRC_BORRAR_VIGENTES_DETALLE | privado | RN-NEW-59 | 3 | PRC_SET_ERROR | Borra RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR y RSGOS_VGNTES_NVDDES de la solicitud. |
| 5 | PRC_BORRAR_VIGENTES_VALORES | privado | RN-NEW-59 | 3 | PRC_SET_ERROR | Borra RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR y RSGOS_VGNTES_AMPRO de la solicitud. |
| 5 | PRC_CAMBIAR_VALORES_INMUEBLE | privado | RN-NEW-69 | 0 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_REGISTRAR_RECHAZO, PRC_AUDITAR_NOVEDAD, PRC_EJECUTAR_NOVEDADES, PRC_SET_ERROR | Por concepto: PRC_VALIDA_MANUAL con novedad 07; con rechazo segun P_RECHAZAR_NOVEDAD; si no, PRC_NOVEDADES con novedad de aumento cuando el valor cambia. |
| 5 | PRC_COPIAR_CUOTAS_AMPARO | privado | RN-NEW-85 | 2 | PRC_SET_ERROR | Copia cuotas tipo '11' de la poliza anterior cuando la fecha es posterior o igual al periodo (comparando fechas, no texto MMYYYY); ignora duplicados; usuario P_USUARIO. |
| 5 | PRC_COPIAR_LIMITE_COBERTURA | privado | RN-NEW-75 | 2 | PRC_SET_ERROR | Ultimo limite de cobertura 'C' en meses insertado con la poliza destino y SYSDATE. |
| 5 | PRC_COPIAR_LIMITE_INDEMNIZACION | privado | RN-NEW-75 | 2 | PRC_SET_ERROR | Ultimo limite de indemnizacion 'I' en meses de HIST_LIMITES_COB_INDEM (0 si no existe) insertado con la poliza destino y SYSDATE. |
| 5 | PRC_CREAR_CERTIFICADO | privado | RN-NEW-41, RN-NEW-16 | 3 | PRC_SET_ERROR | Si el certificado es nulo o 0 toma CER_SEQ.NEXTVAL, exige numeracion en CNSCTVOS_EXTRCTOS, inserta en CRTFCDOS copiando PLZAS y actualiza PLZAS.POL_NMRO_CRTFCDO; sin commit. |
| 5 | PRC_CREAR_DATOS_CONTRATO | privado | RN-NEW-47 | 2 | PRC_SET_ERROR | Amparo '01' sin DATOS_CONTRATOS: por cada concepto vigente llama PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO. |
| 5 | PRC_EJECUTAR_DEVOLUCION_POLIZA | privado | RN-NEW-89 | 0 | PRC_SET_ERROR | Calcula FECHA con TRAER_FECHA y llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA con concepto '01'; mensaje devuelto rechaza. |
| 5 | PRC_EJECUTAR_DEVOLUCION_PRIMAS | privado | RN-NEW-88 | 0 | PRC_SET_ERROR | Llama PKG_OPERACION.PRC_DEV_PRIMAS con la razon; mensaje devuelto rechaza. |
| 5 | PRC_EJECUTAR_NOVEDADES | privado | RN-NEW-42 | 0 | PRC_AGREGAR_AVISO, PRC_SET_ERROR, FUN_FECHA_CON_HORA | Llama PKG_OPERACION.PRC_NOVEDADES con la novedad del contexto; contador 1 cambia ingreso a '04'; mensaje con 'restringido' es aviso; otro mensaje rechaza. |
| 5 | PRC_GRABAR_NOVEDAD_INGRESO | privado | RN-NEW-50 | 1 | PRC_SET_ERROR | PRC_GRABA_NOVEDAD 01 o 05: una fila en PD_NOVEDADES_SEGURO por concepto con NUEVO_VALOR mayor a 0. |
| 5 | PRC_GRABAR_NOVEDAD_UNICA | privado | RN-NEW-52 | 1 | PRC_SET_ERROR | PRC_GRABA_NOVEDAD 03, 09, 10 o 17: una fila con concepto '01' y valor 0 o devolucion; la novedad 15 no inserta. |
| 5 | PRC_GRABAR_NOVEDAD_VALORES | privado | RN-NEW-51 | 2 | PRC_SET_ERROR | PRC_GRABA_NOVEDAD 02, 04, 06 o 07: fila por concepto cambiado y fila adicional con poliza destino (06) segun el caso. |
| 5 | PRC_GUARDAR_IVA_CLAUSULA_PENAL | privado | RN-009 | 0 | PRC_SET_ERROR | Sin mensaje y amparo 13 llama PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL con P_CHK_IVA. |
| 5 | PRC_INGRESAR_ADICIONALES_NUEVA_POLIZA | privado | RN-NEW-84 | 3 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_EJECUTAR_NOVEDADES, PRC_COPIAR_CUOTAS_AMPARO, PRC_SET_ERROR | Cesion: amparos adicionales vigentes (tipo 'A', estado 'V') con ultimos valores historicos excepto 02 y 03 y fecha de ingreso original; hogar: primer dia del periodo, no se ingresa si siniestrada, rechazo 73 ignorado; copia cuotas. |
| 5 | PRC_INGRESAR_BASICO_NUEVA_POLIZA | privado | RN-NEW-80 | 1 | PRC_CREAR_CERTIFICADO, PRC_EJECUTAR_NOVEDADES, PRC_LIQUIDAR_CESION, PRC_SET_ERROR | Cesion: fecha de ingreso del riesgo con hora C_CNF_HORA_INGRESO_CESION; crea certificado del periodo; por concepto PRC_NOVEDADES de ingreso con tasa especial; sin fecha de ingreso rechaza. |
| 5 | PRC_LEVANTAR_SUSPENSION_CESION | privado | RN-NEW-76 | 1 | PRC_SET_ERROR | Levanta la suspension '21': SSN_FCHA_LVNTE_SSPNSION = SYSDATE. |
| 5 | PRC_LIQUIDAR_CESION | privado | RN-NEW-81 | 0 | PRC_SET_ERROR | Llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro; deja RETRO_NETA en el contexto. |
| 5 | PRC_REACTIVAR_PAGO_CESION | privado | RN-NEW-78 | 3 | PRC_CALCULAR_RANGO_LIQUIDACION, PRC_SET_ERROR | Con rango calculado llama PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO, pone SNA_ESTDO_PGO = '01' y reactiva liquidaciones '02' a '01' desde la fecha de suspension; sin instruccion break. |
| 5 | PRC_REGISTRAR_AJUSTE_SINIESTRO | privado | RN-NEW-67 | 2 | PRC_SET_ERROR | Modulo '3': UPDATE AJSTES_SNSTROS por fecha, ramo y siniestro; si no actualiza fila inserta con lista de columnas; cualquier error se reporta como falta de permiso. |
| 5 | PRC_REGISTRAR_AUMENTO_VALORES | privado | RN-NEW-65, RN-NEW-66 | 0 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_REGISTRAR_RECHAZO, PRC_AUDITAR_NOVEDAD, PRC_EJECUTAR_NOVEDADES, PRC_SET_ERROR | Por cada concepto de P_VALORES: PRC_VALIDA_MANUAL con aumento (fecha menor al ingreso fuerza rechazo 5), manejo de rechazo, PRC_NOVEDADES, y con amparo y concepto '01' PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP. |
| 5 | PRC_REGISTRAR_COBRO_CESION | privado | RN-NEW-83 | 0 |  | COBRO de la cesion: conserva la condicion TIPO_TASA NOT IN ('M','U'); con los parametros sin asignar de la forma no ejecuta cobro (decision D-09). |
| 5 | PRC_REGISTRAR_DIRECCION_INGRESO | privado | RN-NEW-46, RN-NEW-48, RN-NEW-49 | 3 | PRC_SET_ERROR | Ciudad principal de PRMTROS; INSERT en DIRECCIONES tipo 'R' con lista de columnas; con DUP_VAL_ON_INDEX actualiza solo si cambio la direccion; ingreso con amparo 01 u 11. |
| 5 | PRC_REGISTRAR_DIRECCION_RIESGO | privado | RN-NEW-90, RN-NEW-91, RN-NEW-92 | 2 | PRC_SET_ERROR | Asigna usuario y fecha; inserta la direccion R con lista de columnas o actualiza si existe. |
| 5 | PRC_REGISTRAR_INMUEBLE | privado | RN-NEW-63, RN-NEW-71 | 0 | FUN_FECHA_CON_HORA, PRC_SET_ERROR | Llama INMUEBLE con fecha con hora y datos de direccion (novedad 03 o 07); mensaje devuelto rechaza. |
| 5 | PRC_REGISTRAR_NOVEDAD_CESION | privado | RN-NEW-82 | 2 | PRC_SET_ERROR | UPDATE RSGOS_VGNTES_NVDDES sumando RETRO_NETA; si no hay fila INSERT con lista de columnas. |
| 5 | PRC_REGISTRAR_RASTRO_CUOTA_INGRESO | privado | RN-NEW-44 | 3 | PRC_SET_ERROR | Concepto '02': borra NVDDES_CTA tipo '01' de la fecha e inserta el rastro; con DUP_VAL_ON_INDEX actualiza fecha y usuario. |
| 5 | PRC_REGISTRAR_RASTRO_CUOTA_RETIRO | privado | RN-NEW-61 | 3 | PRC_SET_ERROR | Retiro de cuota: borra NVDDES_CTA tipo '01' de la fecha e inserta con el tipo de retiro '04'; con duplicado actualiza. |
| 5 | PRC_REGISTRAR_RECHAZO | privado | RN-NEW-40 | 0 | PRC_CREAR_CERTIFICADO, PRC_AGREGAR_AVISO, PRC_SET_ERROR | Crea el certificado si falta y registra el rechazo con INSERTA_RECHAZO; agrega aviso de novedad rechazada. |
| 5 | PRC_REGISTRAR_RETROACTIVIDAD | privado | RN-NEW-82 | 2 | PRC_SET_ERROR | Inserta prima retroactiva tipo '12' por RETRO_NETA - RETRO_NETA_ANT y suma la diferencia en CRTFCDOS (prima neta, total e IVA). |
| 5 | PRC_REINGRESAR_AMPARO | privado | RN-NEW-30 | 0 | PRC_SET_ERROR | Llama PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO sin el mensaje de depuracion. |
| 5 | PRC_RETIRAR_ADICIONALES_INMUEBLE | privado | RN-NEW-70 | 2 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_EJECUTAR_NOVEDADES, PRC_SET_ERROR | Retira amparos adicionales del ramo (tipo 'A' sin tarificacion externa) por concepto vigente con PRC_VALIDA_MANUAL y PRC_NOVEDADES de retiro; tipo 'E' rechaza, otros exigen P_CONFIRMA_CONTINUAR. |
| 5 | PRC_RETIRAR_AMPAROS_BASICO | privado | RN-NEW-54 | 2 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_EJECUTAR_NOVEDADES, PRC_REGISTRAR_RECHAZO, PRC_TRASLADAR_DEVOLUCION_PERIODO, PRC_SET_ERROR | Amparo '01': recorre amparos del ramo DESC y conceptos vigentes con PRC_VALIDA_MANUAL (ENTRO 0) y PRC_NOVEDADES de retiro con valor 0; rechazos segun PRC_MANEJAR_RECHAZO; traslada devoluciones del periodo tras cada amparo. |
| 5 | PRC_RETIRAR_ANEXO_HOGAR | privado | RN-026-CI | 2 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_EJECUTAR_NOVEDADES, PRC_SET_ERROR | Si el riesgo tiene anexo de hogar ejecuta PRC_VALIDA_MANUAL con concepto '26' y retira siempre el anexo por concepto vigente con PRC_NOVEDADES; el rechazo se ignora. |
| 5 | PRC_RETIRAR_CUOTA_AMPAROS | privado | RN-NEW-60 | 2 | PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_EJECUTAR_NOVEDADES, PRC_REGISTRAR_RECHAZO, PRC_AGREGAR_AVISO, PRC_SET_ERROR | Amparo '01': recorre amparos del ramo y solo el concepto '02' de RSGOS_VGNTES_AVLOR; PRC_NOVEDADES como aumento a 0 (novedad '04'); novedad juridica agrega aviso; rechazos por PRC_MANEJAR_RECHAZO. |
| 5 | PRC_SUSPENDER_PAGOS_RETIRO | privado | RN-NEW-57 | 0 | PRC_AGREGAR_AVISO, PRC_SET_ERROR | Llama SUSPENSION_PAGOS_RETIRO; mensaje que empieza por ' Ad' es aviso, otro mensaje rechaza; sin COMMIT interno. |
| 5 | PRC_TRASLADAR_DEVOLUCION_PERIODO | privado | RN-NEW-58 | 3 | PRC_SET_ERROR | Si hay devolucion '09' del periodo en RSGOS_RCBOS_NVDAD copia las filas de RSGOS_VGNTES_NVDDES a NVDDES y borra las de RSGOS_RCBOS_NVDAD (clase, ramo y tipo como constantes). |
| 6 | PRC_CERRAR_TRANSACCION | privado |  | 0 | PRC_LOG | Si P_CONFIRMAR: COMMIT con resultado OK o ROLLBACK con error; con FALSE no hace ni COMMIT ni ROLLBACK. |
| 6 | PRC_ORQ_AUMENTO | privado | RN-012 | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_CONVENIO_AUMENTO, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_AUMENTO_SINIESTRO, PRC_VALIDAR_FECHA_NOVEDAD_BASICA, PRC_VALIDAR_FECHA_NOVEDAD_PERIODO, PRC_CALCULAR_ANCLAS_CONCEPTOS, PRC_VALIDAR_CONCEPTO, PRC_VALIDAR_VALOR_ASEGURADO, PRC_VALIDAR_ASEGURADO, PRC_VALIDAR_EDITABILIDAD_VALOR, PRC_REGISTRAR_AJUSTE_SINIESTRO, PRC_REGISTRAR_AUMENTO_VALORES, PRC_AGREGAR_AVISO, PRC_GRABAR_NOVEDAD_VALORES, PRC_FINALIZAR_RESULTADO | Valida convenio, siniestro (modulo 3), fechas, conceptos, valores y editabilidad; persiste ajuste de siniestro (modulo 3), PRC_NOVEDADES por concepto y novedad 04 solo si hubo cambios; sin cambios devuelve aviso sin escribir; avisa aumento de hogar. |
| 6 | PRC_ORQ_CAMBIO_INMUEBLE | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_AMPARO_BASICO, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_DIRECCION_OBLIGATORIA, PRC_ESTANDARIZAR_DIRECCION, PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_VALIDAR_FECHA_NOVEDAD_BASICA, PRC_VALIDAR_VALOR_ASEGURADO, PRC_VALIDAR_CANON_SINIESTRADA, PRC_VALIDAR_REESTUDIO_CANON, PRC_RETIRAR_ANEXO_HOGAR, PRC_CAMBIAR_VALORES_INMUEBLE, PRC_RETIRAR_ADICIONALES_INMUEBLE, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD_VALORES, PRC_FINALIZAR_RESULTADO | Valida amparo basico, direccion, estrato, area, ciudad, valores, canon (siniestrada y reestudio); persiste anexo de hogar, valores, adicionales, INMUEBLE con novedad 07 y novedad 07. |
| 6 | PRC_ORQ_CESION | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_CESION_CAMPOS, PRC_VALIDAR_AMPARO_BASICO, PRC_VALIDAR_POLIZA_DESTINO, PRC_VALIDAR_CESION_RETIRO, PRC_VALIDAR_CESION_PERIODO, PRC_VALIDAR_CONVENIO_AUMENTO, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_CALCULAR_IVA_TASA_CESION, PRC_CALCULAR_SUSPENSION_OTRA_CAUSAL, PRC_VALIDAR_LIMITE_INDEMNIZACION, PRC_INGRESAR_BASICO_NUEVA_POLIZA, PRC_INGRESAR_ADICIONALES_NUEVA_POLIZA, PRC_REGISTRAR_NOVEDAD_CESION, PRC_REGISTRAR_RETROACTIVIDAD, PRC_REGISTRAR_COBRO_CESION, PRC_ACTUALIZAR_CONTRATO_CESION, PRC_ACTUALIZAR_DOCUMENTOS_CESION, PRC_COPIAR_LIMITE_INDEMNIZACION, PRC_COPIAR_LIMITE_COBERTURA, PRC_ACTUALIZAR_SINIESTROS_CESION, PRC_ACTUALIZAR_DEUDAS_CESION, PRC_LEVANTAR_SUSPENSION_CESION, PRC_ACTUALIZAR_ESTADO_PAGO_CESION, PRC_REACTIVAR_PAGO_CESION, PRC_ACTUALIZAR_LIMITE_CESION, PRC_BORRAR_LIQUIDACION_NEGATIVA, PRC_ACTUALIZAR_ESTRATEGIA_CESION, PRC_ACTUALIZAR_POLIZA_CESION, PRC_GRABAR_NOVEDAD_VALORES, PRC_FINALIZAR_RESULTADO | Valida poliza destino, retiro previo, periodo, amparo basico, convenio, limite, IVA y tasa, y suspensiones; persiste ingreso en la nueva poliza (basico y adicionales), novedad y retroactividad, contratos, limites, siniestros, pagos, estrategia, poliza y novedad 06. |
| 6 | PRC_ORQ_CONSULTA | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_CARGAR_VALORES_AMPARO, PRC_CALCULAR_VALOR_AMPARO, PRC_FINALIZAR_RESULTADO | Carga todos los datos de DESPLEGAR_DATOS en T_SALIDA_CONSULTA sin escribir; el valor de los conceptos del amparo pedido va en VALORES. |
| 6 | PRC_ORQ_DEVOLUCION | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_DEVOLUCION_CAMPOS, PRC_VALIDAR_DEVOLUCION_CP_CAMPOS, PRC_VALIDAR_DEVOLUCION_PRIMA_NETA, PRC_VALIDAR_DEVOLUCION_CP_ANTIGUEDAD, PRC_VALIDAR_TASA_DEVOLUCION, PRC_VALIDAR_DEVOLUCION_ALTA, PRC_EJECUTAR_DEVOLUCION_PRIMAS, PRC_GRABAR_NOVEDAD_UNICA, PRC_FINALIZAR_RESULTADO | Valida valor y razon, tasa, limite alto y reglas del amparo 13; persiste PRC_DEV_PRIMAS y novedad 09. |
| 6 | PRC_ORQ_DEVOLUCION_POLIZA | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_DEVOLUCION_CAMPOS, PRC_VALIDAR_POLIZA_DEVOLUCION, PRC_VALIDAR_DEVOLUCION_ALTA, PRC_EJECUTAR_DEVOLUCION_POLIZA, PRC_GRABAR_NOVEDAD_UNICA, PRC_FINALIZAR_RESULTADO | Valida poliza, valor y razon, existencia de la poliza y limite alto; persiste PRC_DEV_PRIMAS_POLIZA y novedad 10. |
| 6 | PRC_ORQ_DIRECCION_RIESGO | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_DIRECCION_OBLIGATORIA, PRC_VALIDAR_DIRECCION_NO_EXISTE, PRC_ESTANDARIZAR_DIRECCION, PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_VALIDAR_DIRECCION_HOGAR, PRC_REGISTRAR_DIRECCION_RIESGO, PRC_GRABAR_NOVEDAD_UNICA, PRC_FINALIZAR_RESULTADO | Valida direccion y ciudad obligatorias, que no exista direccion R, estandarizacion, estrato, area, ciudad y hogar; persiste la direccion y la novedad 17. |
| 6 | PRC_ORQ_INGRESO | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_RETIRO_PREVIO, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_TIPO_INMUEBLE_DESTINO, PRC_VALIDAR_METRAJE_AMPARO, PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_ESTANDARIZAR_DIRECCION, PRC_CALCULAR_CAMBIO_DIRECCION, PRC_CALCULAR_ANCLAS_CONCEPTOS, PRC_VALIDAR_FECHA_NOVEDAD_BASICA, PRC_VALIDAR_FECHA_NOVEDAD_PERIODO, PRC_VALIDAR_CONCEPTO, PRC_VALIDAR_FECHAS_IGUALES_INGRESO, PRC_PREPARAR_REGISTROS_INGRESO, PRC_VALIDAR_CUOTA_ASEGURADA, PRC_VALIDAR_AMPARO_YA_ASEGURADO, PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_CREAR_CERTIFICADO, PRC_REGISTRAR_RECHAZO, PRC_AUDITAR_NOVEDAD, PRC_EJECUTAR_NOVEDADES, PRC_GUARDAR_IVA_CLAUSULA_PENAL, PRC_REGISTRAR_RASTRO_CUOTA_INGRESO, PRC_ACTUALIZAR_DESTINO_TIPO, PRC_REGISTRAR_DIRECCION_INGRESO, PRC_GRABAR_NOVEDAD_INGRESO, PRC_CREAR_DATOS_CONTRATO, PRC_FINALIZAR_RESULTADO | Valida todo (retiro previo, cliente, inmueble, direccion, metraje, fechas, conceptos, ya asegurado, rechazo) y luego persiste: certificado, rechazo o PRC_NOVEDADES, IVA clausula penal, rastro de cuota, destino y tipo, direccion, novedad 01 y datos de contrato. |
| 6 | PRC_ORQ_MODIFICACION | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_ASEGURADO, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_DIRECCION_OBLIGATORIA, PRC_ESTANDARIZAR_DIRECCION, PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_VALIDAR_METRAJE_AMPARO, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD_UNICA, PRC_FINALIZAR_RESULTADO | Valida asegurada, modulo, cliente, direccion, estrato, area y ciudad; luego INMUEBLE con novedad 03 y novedad 03 en PD_NOVEDADES_SEGURO. |
| 6 | PRC_ORQ_PRECONDICIONES | privado |  | 0 | PRC_VALIDAR_ENTRADA_BASE, PRC_VALIDAR_MODULO_NOVEDAD, PRC_CARGAR_SOLICITUD, PRC_CARGAR_POLIZA, PRC_VALIDAR_POLIZA_SOLICITUD, PRC_CARGAR_CONVENIO, PRC_CARGAR_DIRECCION_RIESGO, PRC_CARGAR_DOMINIOS_INMUEBLE, PRC_VALIDAR_DIRECCION_EXISTENTE, PRC_CARGAR_ARRENDATARIO, PRC_CARGAR_BANDERAS_SEGURO, PRC_CARGAR_FECHA_INGRESO_CANON, PRC_CARGAR_FECHA_INGRESO_CUOTA, PRC_CARGAR_FECHAS_AUMENTO_RETIRO, PRC_CARGAR_FECHAS_ADICIONALES, PRC_CARGAR_AMPARO_HOGAR, PRC_CALCULAR_FECHA_PERIODO, PRC_CARGAR_AMPARO, PRC_CARGAR_PARAMETROS_COMERCIALES, PRC_VALIDAR_AMPARO_NOVEDAD | Carga y valida lo comun: entrada, modulo, solicitud, poliza, convenio, direccion, arrendatario, banderas, fechas, periodo, amparo y valores; detiene en el primer error. |
| 6 | PRC_ORQ_REINGRESO | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_REINGRESO, PRC_REINGRESAR_AMPARO, PRC_GRABAR_NOVEDAD_INGRESO, PRC_FINALIZAR_RESULTADO | Valida reingreso (amparo 02/03, cliente, estuvo asegurado, menos de un anio, limite de cobertura) y persiste PRC_REINGRESO_SEGURO y novedad 05. |
| 6 | PRC_ORQ_RELIQUIDACION | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_RELIQUIDACION, PRC_APLICAR_TASA, PRC_FINALIZAR_RESULTADO | Valida amparo y descripcion y reliquida con la nueva tasa. |
| 6 | PRC_ORQ_RETIRO | privado | RN-NEW-56 | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_VALIDAR_RETIRO_AMPARO, PRC_RETIRAR_AMPAROS_BASICO, PRC_EJECUTAR_VALIDA_MANUAL, PRC_MANEJAR_RECHAZO, PRC_EJECUTAR_NOVEDADES, PRC_CALCULAR_RETIRO_TOTAL, PRC_BORRAR_VIGENTES_DETALLE, PRC_BORRAR_VIGENTES_VALORES, PRC_BORRAR_VIGENTES_CABECERA, PRC_SUSPENDER_PAGOS_RETIRO, PRC_GRABAR_NOVEDAD_VALORES, PRC_FINALIZAR_RESULTADO | Valida retiro (amparo, siniestrada, dependencias); amparo '01' retira todos los amparos y, si queda sin basico, borra vigentes; con retiro total suspende pagos; graba novedad 02 y mensajes de cierre. |
| 6 | PRC_ORQ_RETIRO_CUOTA | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_VALIDAR_CLIENTE_RESTRINGIDO, PRC_RETIRAR_CUOTA_AMPAROS, PRC_REGISTRAR_RASTRO_CUOTA_RETIRO, PRC_GRABAR_NOVEDAD_UNICA, PRC_FINALIZAR_RESULTADO | Valida y retira la cuota (concepto '02') como aumento a 0, registra rastro en NVDDES_CTA y novedad 15 (sin fila en PD_NOVEDADES_SEGURO). |
| 6 | PRC_ORQ_VALORES_AMPARO | privado |  | 0 | PRC_ORQ_PRECONDICIONES, PRC_CARGAR_VALORES_AMPARO, PRC_CALCULAR_VALOR_AMPARO, PRC_FINALIZAR_RESULTADO | Devuelve los conceptos del amparo con editable y valor calculado; no escribe. |
| 7 | PRC_AUMENTAR_VALOR | publico |  | 0 | PRC_ORQ_AUMENTO, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Aumento de valor asegurado (novedad 04). |
| 7 | PRC_CAMBIAR_INMUEBLE | publico |  | 0 | PRC_ORQ_CAMBIO_INMUEBLE, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Cambio de inmueble (novedad 07). |
| 7 | PRC_CEDER_CONTRATO | publico |  | 0 | PRC_ORQ_CESION, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Cesion de contrato a otra poliza (novedad 06). |
| 7 | PRC_CONSULTAR_SOLICITUD | publico |  | 0 | PRC_ORQ_CONSULTA, PRC_SET_ERROR | Consulta los datos de la solicitud (DESPLEGAR_DATOS). No escribe. Captura toda excepcion. |
| 7 | PRC_CONSULTAR_VALORES_AMPARO | publico |  | 0 | PRC_ORQ_VALORES_AMPARO, PRC_SET_ERROR | Consulta los conceptos de valor de un amparo con editabilidad y valor calculado. No escribe. |
| 7 | PRC_DEVOLVER_PRIMAS | publico |  | 0 | PRC_ORQ_DEVOLUCION, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Devolucion de primas por amparo (novedad 09). |
| 7 | PRC_DEVOLVER_PRIMAS_POLIZA | publico |  | 0 | PRC_ORQ_DEVOLUCION_POLIZA, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Devolucion de primas por poliza (novedad 10). |
| 7 | PRC_INGRESAR_DIRECCION_RIESGO | publico |  | 0 | PRC_ORQ_DIRECCION_RIESGO, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Ingreso de la direccion de riesgo (novedad 17). |
| 7 | PRC_INGRESAR_SEGURO | publico |  | 0 | PRC_ORQ_INGRESO, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Ingreso al seguro (novedad 01). Valida y persiste; COMMIT o ROLLBACK segun P_CONFIRMAR. |
| 7 | PRC_MODIFICAR_DATOS | publico |  | 0 | PRC_ORQ_MODIFICACION, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Modificacion de datos del inmueble (novedad 03). |
| 7 | PRC_REINGRESAR_SEGURO | publico |  | 0 | PRC_ORQ_REINGRESO, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Reingreso al seguro (novedad 05). |
| 7 | PRC_RELIQUIDAR_TASA | publico |  | 0 | PRC_ORQ_RELIQUIDACION, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Reliquidacion del riesgo con una nueva tasa por amparo. |
| 7 | PRC_RETIRAR_CUOTA | publico |  | 0 | PRC_ORQ_RETIRO_CUOTA, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Retiro de la cuota de administracion (novedad 15). |
| 7 | PRC_RETIRAR_SEGURO | publico |  | 0 | PRC_ORQ_RETIRO, PRC_CERRAR_TRANSACCION, PRC_SET_ERROR | Retiro del seguro (novedad 02). |

## Decisiones abiertas (resolver en el Gate 2)

| id | pregunta | propuesta | reglas |
|---|---|---|---|
| D-01 | El brief no trae decisiones del aprobador ni la decision que lista las operaciones publicas (DA-18). Cuales son las operaciones publicas? | Una operacion por novedad: INGRESAR_SEGURO, RETIRAR_SEGURO, MODIFICAR_DATOS, AUMENTAR_VALOR, REINGRESAR_SEGURO, CEDER_CONTRATO, CAMBIAR_INMUEBLE, DEVOLVER_PRIMAS, DEVOLVER_PRIMAS_POLIZA, RETIRAR_CUOTA, INGRESAR_DIRECCION_RIESGO, RELIQUIDAR_TASA y dos consultas (CONSULTAR_SOLICITUD, CONSULTAR_VALORES_AMPARO). F1, F16 y F18 no generan operacion propia (F1 aporta RN-001 como validacion de modulo); F15, F19, F20 y F21 son validaciones internas. | RN-001, RN-NEW-39, RN-NEW-40 |
| D-02 | Sucursal y compania: la pantalla las leia de PARAMETER. Se piden al consumidor o se derivan? | Se reciben como campos opcionales P_CODIGO_SUCURSAL y P_CODIGO_COMPANIA porque no se pueden derivar de la solicitud sin ser circulares. Si el aprobador prefiere derivarlas, se leen de PLZAS y RN-NEW-08 queda sin efecto. | RN-NEW-08, RN-046, RN-042-SES |
| D-03 | RN-NEW-08: la poliza de otra sucursal solo informa o debe bloquear? | Solo aviso (C_NTF_POLIZA_OTRA_SUCURSAL), como en el codigo; confirmar si debe ser error. | RN-NEW-08 |
| D-04 | RN-002 es inalcanzable en la forma (la consulta filtra tipo 'C'). Se replica? | Se conserva como validacion defensiva en PRC_VALIDAR_POLIZA_SOLICITUD. | RN-002 |
| D-05 | RN-006: comparar cada concepto con el anterior (forma) o con el primero? | Replicar la forma (con el anterior). | RN-006 |
| D-06 | RN-NEW-19 consulta V_TIPO_INMUEBLE solo por destino. Debe usar el tipo de inmueble? | Replicar la forma (solo destino) hasta que el aprobador decida. | RN-NEW-19 |
| D-07 | RN-014: el catalogo pedia amparo '01' para reingresar, el codigo solo rechaza 02 y 03. | Gana el codigo: solo se rechazan 02 y 03. | RN-014 |
| D-08 | RN-NEW-22: el resultado '2' de CLIENTE_RESTRINGIDO no levantaba. Se rechaza? | Se rechazan '1' y '2' con C_ERR_CLIENTE_RESTRINGIDO; confirmar. | RN-NEW-22 |
| D-09 | RN-NEW-83: COBRO no hace nada en la cesion (parametros sin asignar). Se replica, corrige u omite? | Se omite el cobro: PRC_REGISTRAR_COBRO_CESION conserva la condicion sin ejecutar escrituras. | RN-NEW-83 |
| D-10 | RN-039: GLOBAL.FECHA_PERIODO casi nunca se asigna, la validacion no se dispara. Se replica, corrige u omite? | Corregir comparando contra el primer dia del periodo calculado; si el aprobador prefiere la conducta de la forma, omitir. | RN-039 |
| D-11 | RN-034: el mensaje con fecha_canon concatena una variable sin asignar. | El mensaje incluye la fecha ancla real del concepto '01'. | RN-034 |
| D-12 | RN-NEW-27 y RN-NEW-64 validan solo el registro RAV actual. | Validar todos los conceptos enviados en P_VALORES. | RN-NEW-27, RN-NEW-64 |
| D-13 | RN-NEW-43, RN-NEW-68 y RN-NEW-69 registran auditoria y PRC_NOVEDADES con novedad distinta de la operacion (ingreso en aumento, aumento en cambio de inmueble). | Replicar la forma: auditoria con novedad de ingreso en aumento y PRC_NOVEDADES con novedad de aumento en cambio de inmueble; confirmar. | RN-NEW-43, RN-NEW-68, RN-NEW-69 |
| D-14 | RN-NEW-52: la novedad 15 no inserta fila en PD_NOVEDADES_SEGURO. | Replicar: PRC_GRABAR_NOVEDAD_UNICA no inserta para 15. Confirmar. | RN-NEW-52 |
| D-15 | RN-NEW-61: en DUP_VAL_ON_INDEX se busca el tipo de ingreso en lugar del '04' insertado. | Buscar por el tipo insertado ('04'). | RN-NEW-61 |
| D-16 | RN-NEW-85: comparacion de periodo con TO_CHAR MMYYYY como texto. | Comparar fechas (primer dia del mes) en lugar de texto. | RN-NEW-85 |
| D-17 | RN-NEW-37: el rechazo 21 se fuerza antes de validar. Existe el codigo 21 en RCHZOS_NVDDES? | Se trata como cualquier rechazo (consulta RCHZOS_NVDDES). Confirmar que el codigo 21 existe en la tabla. | RN-NEW-37 |
| D-18 | Origen de las constantes C_CNF_* (ramo, clase, NIT, porcentaje 40, limite 200000, hora 01:09:00, etc.). | Declaradas en la especificacion; proponer leerlas de una tabla de parametros (PRMTROS u otra) en una version posterior. | RN-004, RN-011, RN-NEW-87, RN-NEW-80, RN-NEW-58, RN-NEW-41 |
| D-19 | Rutinas de la forma sin catalogo (BUSCAR_CERTIFICADO, INSERTA_RECHAZO, INSERTAR_AUDITORIA, INMUEBLE, ACTUALIZAR_TASA, NOVEDAD_JURIDICO_AMPARO, FECHA_RETIRO_SEG, FECHA_INGRESO_SEG, FUN_CIUDADES_AUTORIZADAS, SUSPENSION_PAGOS_RETIRO, VERIFICAR_FACTURA_N, BORRAR_LIQUIDACION_NEG, PR_CORREGIR_LIQUIDACION): existen como objetos de base de datos? | Si no existen, se reimplementan como procedimientos privados del paquete; si existen se invocan. Las que son program units de la forma (TRAER_FECHA, DEVOLUCION, VALIDAR_DEVOLUCION, PRC_GRABA_NOVEDAD, CESION_CON, COBRO, INGRESA_CUOTAS_AMPARO, CAMBIO_DIRECCION) ya estan reimplementadas en este diseno. | RN-NEW-40, RN-NEW-63, RN-NEW-17, RN-NEW-57, RN-031, RN-010, RN-NEW-80 |
| D-20 | Paquetes y rutinas existentes que escriben con COMMIT propio: PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO (COMMIT por concepto), VALIDA_RETIRO y SUSPENSION (COMMIT en la forma), PKG_OPERACION.PRC_NOVEDADES, PRC_DEV_PRIMAS. | Confirmar que no hacen COMMIT interno; si lo hacen, la atomicidad con P_CONFIRMAR = FALSE no se garantiza. | RN-NEW-47, RN-NEW-59, RN-NEW-57, RN-NEW-42 |
| D-21 | Dependencias de triggers de base de datos sobre las tablas del siniestro y la novedad (AUT_ESTDOS_DVA, AUT_ESTDOS, ANULA_SINIESTRO, TRG_ACTUALIZA_ESTADO, TRG_HSTRCO_VLRES, TRG_LIMITE_SNSTRO). | El diseno no duplica su logica; confirmar que los UPDATE de AVSOS_SNSTROS, LQDCNES_DTLLE, LMTES_IND_RSGOS y SSPNSNES_SNSTROS de la cesion los disparan como en la forma. | RN-NEW-76, RN-NEW-77, RN-NEW-78, RN-NEW-79 |
| D-22 | RN-NEW-57: la forma hace COMMIT antes de levantar con mensaje ' Ad'. | El mensaje ' Ad' se devuelve como aviso y no hay COMMIT interno; el COMMIT lo decide la operacion publica. | RN-NEW-57 |
| D-23 | RN-001 exige modulo '2' para ingreso y otras novedades pero R-G1-049 exigia modulo '2' para 15 y 17. Modulo '3' queda permitido en aumento, modificacion, 10, 15 y 17? | Se implementa RN-NEW-28 (15 y 17 solo con modulo '2') y RN-001 (modulo '3' bloquea 01, 02, 07, 09, 06, 05); aumento permitido en modulo '3'; confirmar. | RN-001, RN-NEW-28 |
| D-24 | RN-NEW-60: el mensaje de siniestrada usa la variable AMPARO sin asignar y la novedad de retiro se fuerza a '04'. | El aviso usa el amparo de la operacion; el retiro de cuota se ejecuta como aumento a 0 con novedad '04' como en la forma. | RN-NEW-60 |
| D-25 | RN-NEW-56: el retiro total de un adicional no llama PRC_GRABA_NOVEDAD. | Replicar la forma; confirmar. | RN-NEW-56 |
| D-26 | Tamanos de columnas no documentados en el brief (tipo y destino de inmueble, ciudad, direccion, telefono, extension). | Se usan VARCHAR2 amplios en T_ENTRADA; el generador debe ajustarlos con %TYPE de las columnas de DIRECCIONES y SLCTDES_ESTDIOS. | RN-NEW-04, RN-NEW-46, RN-NEW-91 |
| D-27 | Datos de contexto que no son entrada y no se exponen: GLOBAL.PERIODO, GLOBAL.FECHA, banderas de pantalla (UPD_DIR, CONTADOR, DIRECCION2). | Se calculan en T_CONTEXTO (PRC_CALCULAR_FECHA_PERIODO, PRC_PREPARAR_REGISTROS_INGRESO, PRC_CALCULAR_CAMBIO_DIRECCION). | RN-NEW-16, RN-NEW-18, RN-NEW-49 |

