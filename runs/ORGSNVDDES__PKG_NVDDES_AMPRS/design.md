# Diseño: PKG_NVDDES_AMPRS

Transacción: La validacion (secciones 2 a 4 y las funciones PRC_VALIDAR_* de las orquestaciones) corre completa sin escribir y termina en el primer error. La persistencia (seccion 5) empieza solo con resultado OK y ninguna rutina privada hace COMMIT. Las operaciones de escritura reciben P_CONFIRMAR (defecto TRUE): PRC_FINALIZAR_TRANSACCION hace COMMIT si el resultado no es error y ROLLBACK si lo es; con FALSE no hace ni COMMIT ni ROLLBACK y el llamador decide. Las consultas no escriben. Excepciones: PRC_REINGRESAR_SEGURO y PRC_RELIQUIDAR_TASA ignoran P_CONFIRMAR porque PRC_REINGRESO_SEGURO (COMMIT al final sin mensaje) y ACTUALIZAR_TASA (COMMIT o ROLLBACK) confirman por su cuenta; en el reingreso la novedad 05 se graba antes de esa llamada para quedar en la misma confirmacion, y el resultado indica que la operacion quedo confirmada. Una respuesta de error de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA es C_ERR_TRANSACCION_ABORTADA: esas rutinas ya hicieron ROLLBACK de la sesion incluso con P_CONFIRMAR = FALSE y el llamador no debe seguir escribiendo. Los avisos (C_NTF_*) no detienen la operacion; si hay avisos el resultado exitoso lleva el codigo del ultimo aviso, categoria NOTIFICACION y estado OK.

## Entrada (T_ENTRADA)

| nombre | tipo | obligatorio | default | descripcion |
|---|---|---|---|---|
| P_USUARIO | VARCHAR2(30) | True | - | Todas las operaciones. Usuario de auditoria (nunca USER de la base). |
| P_SOLICITUD | NUMBER | True | - | Todas las operaciones. Numero de la solicitud (RN-045). |
| P_CODIGO_MODULO | VARCHAR2(1) | True | - | Todas las operaciones. Modulo del consumidor: '2' Operacion, '3' Indemnizacion (RN-001, RN-NEW-28). |
| P_NOVEDAD | VARCHAR2(2) | False | - | Solo PRC_CONSULTAR_SOLICITUD y PRC_CONSULTAR_VALORES_AMPARO, donde es obligatorio (RN-044). En las demas operaciones la novedad la fija la operacion. |
| P_AMPARO | VARCHAR2(2) | False | - | Obligatorio en consultar valores, ingresar, retirar, aumentar, reingresar, cambiar inmueble, devolver primas y reliquidar tasa. En ceder contrato y retirar cuota debe ser '01'. |
| P_VALORES | T_LISTA_VALORES | False | - | Obligatorio en ingresar, aumentar, cambiar inmueble y reingresar. Conceptos del amparo con valor actual, nuevo valor y fecha de novedad. |
| P_CANON | NUMBER | False | - | Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12). |
| P_CUOTA | NUMBER | False | - | Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12). |
| P_CHK_IVA | VARCHAR2(1) | False | 'N' | Ingresar y consultar valores con amparo '13' (IVA de clausula penal, RN-009, RN-NEW-14). |
| P_DESTINO_INMUEBLE | VARCHAR2(1) | False | - | Ingresar. Si difiere del actual se actualiza (RN-NEW-45). |
| P_TIPO_INMUEBLE | VARCHAR2(2) | False | - | Ingresar. Si difiere del actual se actualiza (RN-NEW-45). |
| P_DIRECCION | VARCHAR2(200) | False | - | Ingresar (opcional), modificar datos, cambiar inmueble e ingresar direccion de riesgo (obligatoria en las tres ultimas). |
| P_CIUDAD | VARCHAR2(8) | False | - | Codigo de ciudad (DIV_PLTCA). Obligatorio en ingresar direccion de riesgo; opcional en ingresar; obligatorio en modificar y cambiar inmueble. |
| P_ESTRATO | NUMBER | False | - | Estrato 1..7. Ingresar, modificar datos, cambiar inmueble, ingresar direccion de riesgo. |
| P_AREA | NUMBER | False | - | Area en m2, 1..400. Obligatoria con amparo '11' y destino 'C' (RN-NEW-20). Ingresar, modificar, cambiar inmueble, direccion de riesgo. |
| P_TELEFONO | VARCHAR2(20) | False | - | Modificar datos, cambiar inmueble, ingresar direccion de riesgo. |
| P_EXTENSION | VARCHAR2(10) | False | - | Solo ingresar direccion de riesgo (DI_EXTNSION). |
| P_POLIZA_DESTINO | NUMBER | False | - | Solo ceder contrato, obligatorio (RN-NEW-72). |
| P_POLIZA_DEVOLUCION | NUMBER | False | - | Solo devolver primas por poliza, obligatorio (RN-049). |
| P_VALOR_DEVOLUCION | NUMBER | False | - | Devolver primas y devolver primas por poliza, obligatorio. |
| P_RAZON_DEVOLUCION | VARCHAR2(200) | False | - | Devolver primas y por poliza, obligatorio (RN-NEW-88, RN-NEW-89). |
| P_TASA | NUMBER | False | - | Solo reliquidar tasa, obligatorio. |
| P_CONFIRMA_REINGRESO_RETIRADA | VARCHAR2(1) | False | 'N' | Ingresar. 'S' confirma ingresar una solicitud retirada en otro periodo (RN-NEW-25). |
| P_CONTINUA_SINIESTRADA | VARCHAR2(1) | False | 'N' | Retirar. 'S' continua si la solicitud esta siniestrada (RN-NEW-53). |
| P_CONFIRMA_CONTINUAR | VARCHAR2(1) | False | 'N' | Ingresar, aumentar, cambiar inmueble, retirar, retirar cuota. 'S' continua ante un rechazo no bloqueante (RN-NEW-39, 54, 60, 65, 69, 70). |
| P_CONFIRMA_CONTINUAR_2 | VARCHAR2(1) | False | 'N' | Ingresar con amparo '13' y rechazo 108 o 109: segunda confirmacion (RN-NEW-39). |
| P_RECHAZAR_NOVEDAD | VARCHAR2(1) | False | 'N' | Ingresar, aumentar, cambiar inmueble, retirar. 'S' registra el rechazo y no ejecuta la novedad (RN-NEW-40, 65, 69). |
| P_ACEPTA_REESTUDIO | VARCHAR2(1) | False | 'N' | Cambiar inmueble. 'S' acepta aumentar el canon mas de C_CNF_PORC_AUMENTO_CANON (RN-011). |
| P_CONFIRMA_DEVOLUCION_ALTA | VARCHAR2(1) | False | 'N' | Devolver primas y por poliza. 'S' confirma una devolucion mayor a C_CNF_LIMITE_DEVOLUCION (RN-NEW-87). |

## Tipos adicionales

| nombre | tipo | campos | elemento | descripcion |
|---|---|---|---|---|
| T_VALOR_CONCEPTO | RECORD | CONCEPTO VARCHAR2(2), DESCRIPCION VARCHAR2(100), VALOR_ACTUAL NUMBER, NUEVO_VALOR NUMBER, FECHA_NOVEDAD DATE, EDITABLE VARCHAR2(1) | - | Un concepto de valor de un amparo (canon, cuota, etc.). Entrada: CONCEPTO, VALOR_ACTUAL, NUEVO_VALOR y FECHA_NOVEDAD. Salida de consulta: todos los campos. |
| T_LISTA_VALORES | TABLE |  | T_VALOR_CONCEPTO | Conceptos de valor del amparo (bloque RAV de la pantalla). Se validan todos los conceptos enviados (DA-12). |
| T_SOLICITUD_INFO | RECORD | SOLICITUD NUMBER, POLIZA NUMBER, NOMBRE_POLIZA VARCHAR2(200), ESTADO_POLIZA VARCHAR2(2), DESTINO_INMUEBLE VARCHAR2(1), DESCRIPCION_DESTINO VARCHAR2(100), TIPO_INMUEBLE VARCHAR2(2), DESCRIPCION_TIPO VARCHAR2(100), TIPO_IDENTIFICACION_ARRENDATARIO VARCHAR2(2), NUMERO_IDENTIFICACION_ARRENDATARIO VARCHAR2(20), NOMBRE_ARRENDATARIO VARCHAR2(200), CANON NUMBER, CUOTA_ADMINISTRACION NUMBER, DIRECCION VARCHAR2(200), CIUDAD VARCHAR2(8), NOMBRE_CIUDAD VARCHAR2(100), ESTRATO NUMBER, AREA NUMBER, LIMITE_COBERTURA NUMBER, LIMITE_INDEMNIZACION NUMBER, ESTRATEGIA VARCHAR2(2), TIENE_SEGURO VARCHAR2(1), TIENE_CUOTA VARCHAR2(1), INGRESO_POR_CONVENIO VARCHAR2(1), FECHA_INGRESO DATE, FECHA_INGRESO_CUOTA DATE, FECHA_AUMENTO DATE, FECHA_RETIRO DATE, FECHA_RETIRO_CUOTA DATE, FECHA_PERIODO DATE, AVISOS VARCHAR2(1000) | - | Datos de la solicitud devueltos por PRC_CONSULTAR_SOLICITUD (equivale a DESPLEGAR_DATOS). |

## Constantes

| nombre | tipo | valor | descripcion |
|---|---|---|---|
| C_CNF_RAMO | VARCHAR2(2) | '12' | Ramo (P_CODIGO_RAMO de la forma). |
| C_CNF_CLASE_POLIZA | VARCHAR2(2) | '00' | Clase de poliza (P_CODIGO_CLASE). |
| C_CNF_NIT_BLOQUEADO | NUMBER | 860005412 | NIT sin novedades (RN-004). |
| C_CNF_PORC_AUMENTO_CANON | NUMBER | 40 | Porcentaje maximo de aumento del canon sin reestudio (RN-011). |
| C_CNF_LIMITE_DEVOLUCION | NUMBER | 200000 | Devolucion que exige confirmacion (RN-NEW-87). |
| C_CNF_MESES_VENTANA | PLS_INTEGER | 12 | Meses hacia atras permitidos para la novedad (RN-038, RN-NEW-36). |
| C_CNF_DIAS_REINGRESO | PLS_INTEGER | 365 | Dias maximos entre retiro y reingreso (RN-NEW-29). |
| C_CNF_MESES_DEV_CP | PLS_INTEGER | 12 | Meses tras el ingreso del amparo 13 sin devolucion (RN-029). |
| C_CNF_DEVOLUCION_MINIMA_CP | NUMBER | 1 | Devolucion minima amparo 13 (RN-027). |
| C_CNF_AREA_MINIMA | NUMBER | 1 | Area minima en m2 (RN-041-*). |
| C_CNF_AREA_MAXIMA | NUMBER | 400 | Area maxima en m2 (RN-041-*). |
| C_CNF_ESTRATO_MINIMO | NUMBER | 1 | Estrato minimo (RN-040-*). |
| C_CNF_ESTRATO_MAXIMO | NUMBER | 7 | Estrato maximo (RN-040-*). |
| C_CNF_TIPO_RIESGO_GARANTIA | VARCHAR2(3) | 'CUM' | Tipo de riesgo Garantia 820 (RN-003). |
| C_CNF_MODULO_OPERACION | VARCHAR2(1) | '2' | Modulo Operacion. |
| C_CNF_MODULO_INDEMNIZACION | VARCHAR2(1) | '3' | Modulo Indemnizacion. |
| C_CNF_AMPARO_BASICO | VARCHAR2(2) | '01' | Amparo basico (canon). |
| C_CNF_AMPARO_SIN_NOVEDAD_1 | VARCHAR2(2) | '02' | Amparo sin novedades (RN-NEW-24). |
| C_CNF_AMPARO_SIN_NOVEDAD_2 | VARCHAR2(2) | '03' | Amparo sin novedades (RN-NEW-24). |
| C_CNF_AMPARO_DANOS | VARCHAR2(2) | '05' | Danos y faltantes (RN-NEW-55). |
| C_CNF_AMPARO_INTEGRAL | VARCHAR2(2) | '08' | Amparo integral (RN-NEW-21). |
| C_CNF_AMPARO_METRAJE | VARCHAR2(2) | '11' | Amparo con metraje obligatorio (RN-NEW-20). |
| C_CNF_AMPARO_CLAUSULA_PENAL | VARCHAR2(2) | '13' | Clausula penal. |
| C_CNF_CONCEPTO_CANON | VARCHAR2(2) | '01' | Concepto canon. |
| C_CNF_CONCEPTO_CUOTA | VARCHAR2(2) | '02' | Concepto cuota de administracion. |
| C_CNF_CONCEPTO_RYR | VARCHAR2(2) | '04' | Concepto que toma el valor RYR (RN-NEW-33). |
| C_CNF_CONCEPTO_RYR_ORIGEN | VARCHAR2(2) | '03' | Concepto origen del valor RYR (RN-NEW-34). |
| C_CNF_CONCEPTO_NOVEDAD_UNICA | VARCHAR2(2) | '01' | Concepto de la novedad unica (RN-NEW-52). |
| C_CNF_CONCEPTO_ANEXO_HOGAR | VARCHAR2(2) | '26' | Concepto de validacion del anexo de hogar (RN-026-CI). |
| C_CNF_ESTADO_VIGENTE | VARCHAR2(1) | 'V' | Estado vigente de poliza o amparo. |
| C_CNF_TIPO_POLIZA_COLECTIVA | VARCHAR2(1) | 'C' | Tipo de poliza colectiva (RN-NEW-08, RN-022). |
| C_CNF_ESTADO_NOVEDAD | VARCHAR2(1) | 'A' | Estado de la novedad en PD_NOVEDADES_SEGURO (RN-NEW-50). |
| C_CNF_RECHAZO_FECHA_ANTERIOR | PLS_INTEGER | 5 | Rechazo por fecha anterior al ingreso (RN-NEW-65). |
| C_CNF_RECHAZO_YA_ASEGURADO | PLS_INTEGER | 21 | Rechazo forzado en ingreso (RN-NEW-37). |
| C_CNF_RECHAZO_HOGAR_IGNORADO | PLS_INTEGER | 73 | Rechazo ignorado en cesion del hogar (RN-NEW-84). |
| C_CNF_RECHAZO_CP_1 | PLS_INTEGER | 108 | Rechazo clausula penal con doble confirmacion (RN-NEW-39). |
| C_CNF_RECHAZO_CP_2 | PLS_INTEGER | 109 | Rechazo clausula penal con doble confirmacion (RN-NEW-39). |
| C_CNF_SUSPENSION_RETIRO | VARCHAR2(2) | '21' | Codigo de suspension por retiro (RN-NEW-77, RN-NEW-76). |
| C_CNF_PARAM_IVA_CODIGO | VARCHAR2(1) | '4' | PRMTROS.PAR_CDGO del IVA (RN-NEW-81). |
| C_CNF_PARAM_IVA_MODULO | VARCHAR2(1) | '6' | PRMTROS.PAR_MDLO del IVA (RN-NEW-81). |
| C_CNF_PARAM_IVA_VALOR1 | VARCHAR2(2) | '01' | PRMTROS.PAR_VLOR1 del IVA (RN-NEW-81). |
| C_CNF_PARAM_CIUDAD_CODIGO | VARCHAR2(1) | '3' | PRMTROS.PAR_CDGO ciudad principal (RN-NEW-46). |
| C_CNF_PARAM_CIUDAD_MODULO | VARCHAR2(1) | '6' | PRMTROS.PAR_MDLO ciudad principal (RN-NEW-46). |
| C_CNF_PARAM_COMERCIAL_CODIGO | VARCHAR2(1) | '2' | PRMTROS.PAR_CDGO y PAR_MDLO de parametros comerciales (RN-008). |
| C_CNF_TIPO_AUMENTO_DEFECTO | NUMBER | 7 | Tipo de aumento por defecto (RN-008). |
| C_CNF_PORCENTAJE_DEFECTO | NUMBER | 20 | Porcentaje por defecto (RN-008). |
| C_CNF_IVA_COMERCIAL_DEFECTO | VARCHAR2(1) | 'S' | IVA comercial por defecto (RN-008). |
| C_CNF_CERT_DIAS | PLS_INTEGER | 30 | Dias del certificado nuevo (RN-NEW-41). |
| C_CNF_CERT_PORC | NUMBER | 100 | Porcentajes del certificado nuevo (RN-NEW-41). |
| C_CNF_HORA_INGRESO_CESION | VARCHAR2(8) | '01:09:00' | Hora fija del ingreso en cesion (RN-NEW-80). |
| C_CNF_HORA_NOVEDAD_CESION | VARCHAR2(8) | '05:01:00' | Hora de la novedad de cesion (RN-NEW-82). |
| C_CNF_HORA_RETROACTIVIDAD | VARCHAR2(8) | '02:01:00' | Hora de la retroactividad (RN-NEW-82). |
| C_CNF_TIPO_NVD_CUOTA | VARCHAR2(2) | '11' | Tipo de novedad de cuota (RN-028, RN-NEW-85). |
| C_CNF_TIPO_NVD_RETRO | VARCHAR2(2) | '12' | Tipo de novedad de retroactividad (RN-NEW-82). |
| C_NOV_INGRESO | VARCHAR2(2) | '01' | Novedad ingreso. |
| C_NOV_RETIRO | VARCHAR2(2) | '02' | Novedad retiro. |
| C_NOV_MODIFICACION | VARCHAR2(2) | '03' | Novedad modificacion de datos. |
| C_NOV_AUMENTO | VARCHAR2(2) | '04' | Novedad aumento. |
| C_NOV_REINGRESO | VARCHAR2(2) | '05' | Novedad reingreso. |
| C_NOV_CESION | VARCHAR2(2) | '06' | Novedad cesion. |
| C_NOV_CAMBIO_INMUEBLE | VARCHAR2(2) | '07' | Novedad cambio de inmueble. |
| C_NOV_DEVOLUCION | VARCHAR2(2) | '09' | Novedad devolucion de primas. |
| C_NOV_DEVOLUCION_POLIZA | VARCHAR2(2) | '10' | Novedad devolucion por poliza. |
| C_NOV_RETIRO_CUOTA | VARCHAR2(2) | '15' | Novedad retiro de cuota. |
| C_NOV_DIRECCION | VARCHAR2(2) | '17' | Novedad ingreso de direccion de riesgo. |

## Códigos de resultado

| codigo | constante | categoria | http | reglas | descripcion |
|---|---|---|---|---|---|
| 0 | C_OK | OK | 200 |  | Operacion exitosa. |
| 1001 | C_ERR_SOLICITUD_NULA | VALIDACION | 400 | RN-045 | Digite el numero de la solicitud. |
| 1002 | C_ERR_NOVEDAD_NULA | VALIDACION | 400 | RN-044 | Ingrese la novedad que desea realizar. |
| 1003 | C_ERR_NOVEDAD_DESCONOCIDA | VALIDACION | 400 | RN-NEW-28 | No ha escogido el tipo de novedad que desea realizar. |
| 1004 | C_ERR_MODULO_NO_PERMITIDO | VALIDACION | 422 | RN-001, RN-NEW-25, RN-NEW-26, RN-NEW-28, RN-NEW-31 | Operacion no permitida desde el modulo indicado. |
| 1005 | C_ERR_ENTRADA_INVALIDA | VALIDACION | 400 |  | Campo de entrada obligatorio ausente o con tipo o rango invalido. |
| 1010 | C_ERR_FECHA_NOVEDAD_NULA | VALIDACION | 400 | RN-032 | Ingrese la fecha de la novedad. |
| 1011 | C_ERR_FECHA_MENOR_INGRESO_CANON | VALIDACION | 400 | RN-033 | La fecha de la novedad no puede ser menor a la del canon. |
| 1012 | C_ERR_FECHA_MENOR_ANCLA_CANON | VALIDACION | 400 | RN-034, RN-NEW-35 | La fecha de la novedad no debe ser menor a la del canon (ancla o periodo). |
| 1013 | C_ERR_DIA_FECHA_NOVEDAD | VALIDACION | 400 | RN-035 | El dia de la fecha de la novedad debe ser 01. |
| 1014 | C_ERR_ANIO_FECHA_MENOR | VALIDACION | 400 | RN-036 | La fecha de la novedad es menor a la permitida para el periodo. |
| 1015 | C_ERR_PERIODO_FECHA_MAYOR | VALIDACION | 400 | RN-037 | La fecha de la novedad es mayor a la permitida para el periodo. |
| 1016 | C_ERR_FECHA_MENOR_12_MESES | VALIDACION | 400 | RN-038 | La fecha de la novedad no puede ser menor a doce meses (incluye amparo y concepto). |
| 1017 | C_ERR_FECHA_DIFERENTE_PERIODO | VALIDACION | 400 | RN-039 | La fecha de novedad de la cuota no puede ser diferente al primer dia del periodo. |
| 1018 | C_ERR_FECHAS_DIFERENTES | VALIDACION | 400 | RN-006 | Las fechas de las novedades no pueden ser diferentes. |
| 1019 | C_ERR_ESTRATO_INVALIDO | VALIDACION | 400 | RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR | El codigo del estrato no esta dentro de los valores definidos. |
| 1020 | C_ERR_AREA_INVALIDA | VALIDACION | 400 | RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR | El area debe estar entre 1 y 400 m2. |
| 1021 | C_ERR_DIRECCION_ESTANDAR | VALIDACION | 400 | RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR | La direccion no pudo estandarizarse (mensaje de PRC_VALIDAR_DIRECCION en el complemento). |
| 1022 | C_ERR_CIUDAD_SIN_COBERTURA | VALIDACION | 422 | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | Inmueble ubicado fuera de las zonas de cobertura. |
| 1023 | C_ERR_CIUDAD_NO_ENCONTRADA | VALIDACION | 400 | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | No se encontro la ciudad asociada a la direccion. |
| 1024 | C_ERR_VALOR_CERO | VALIDACION | 400 | RN-024, RN-NEW-64, RN-NEW-27 | El valor asegurado no puede ser cero. |
| 1025 | C_ERR_AUMENTO_A_CERO | VALIDACION | 400 | RN-NEW-27 | No puede hacer aumento bajando el valor asegurado a 0. |
| 1026 | C_ERR_VALOR_NO_MODIFICABLE | VALIDACION | 422 | RN-NEW-01 | El amparo no permite modificar el valor asegurado. |
| 1027 | C_ERR_METRAJE_REQUERIDO | VALIDACION | 400 | RN-NEW-20 | El ingreso de este amparo debe contener un metraje. |
| 1028 | C_ERR_TIPO_INMUEBLE_DESTINO | VALIDACION | 422 | RN-NEW-19 | El tipo de inmueble no pertenece al destino del inmueble. |
| 1029 | C_ERR_DIRECCION_NUEVA_NULA | VALIDACION | 400 | RN-025, RN-NEW-62 | Debe digitar la direccion del nuevo inmueble. |
| 1030 | C_ERR_DIRECCION_RIESGO_NULA | VALIDACION | 400 | RN-NEW-93 | Debe digitar la direccion y la ciudad del riesgo. |
| 1031 | C_ERR_DIRECCION_RIESGO_REQUERIDA | VALIDACION | 422 | RN-005 | Debe hacer el ingreso de la direccion de riesgo. |
| 1032 | C_ERR_POLIZA_DESTINO_NULA | VALIDACION | 400 | RN-NEW-72 | Debe digitar la poliza a la cual se desea pasar el inmueble. |
| 1033 | C_ERR_POLIZA_DESTINO_IGUAL | VALIDACION | 422 | RN-017 | No puede realizar la cesion a la misma poliza. |
| 1034 | C_ERR_POLIZA_DEVOLUCION_NULA | VALIDACION | 400 | RN-049 | Por favor ingrese la poliza. |
| 1035 | C_ERR_VALOR_DEVOLUCION_NULO | VALIDACION | 400 | RN-048, RN-049 | Debe digitar el valor de la devolucion. |
| 1036 | C_ERR_RAZON_DEVOLUCION_NULA | VALIDACION | 400 | RN-NEW-88, RN-NEW-89 | No ha incluido la razon de la devolucion de la prima. |
| 1037 | C_ERR_DEVOLUCION_MENOR_PESO | VALIDACION | 422 | RN-027 | La devolucion es menor a 1 peso. |
| 1038 | C_ERR_DEVOLUCION_SUPERA_PRIMA | VALIDACION | 422 | RN-028 | La devolucion supera el valor de la prima. |
| 1039 | C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA | VALIDACION | 422 | RN-NEW-87 | La devolucion supera el valor permitido y no fue confirmada. |
| 1040 | C_ERR_AMPARO_TASA_NULO | VALIDACION | 400 | RN-NEW-17 | El codigo del amparo o la tasa es nulo. |
| 1101 | C_ERR_SOLICITUD_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-05 | La solicitud digitada no existe. |
| 1102 | C_ERR_POLIZA_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-NEW-08, RN-NEW-16 | La poliza de la solicitud no se encuentra o pertenece a otra sucursal. |
| 1103 | C_ERR_POLIZA_DESTINO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-018 | La poliza digitada no existe. |
| 1104 | C_ERR_CONCEPTO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-33 | El concepto ingresado no se encuentra creado. |
| 1105 | C_ERR_POLIZA_DEVOLUCION_NO_EXISTE | NO_ENCONTRADO | 404 | RN-046 | La poliza de la devolucion no existe para la sucursal y compania. |
| 1106 | C_ERR_RETIRO_NO_REGISTRADO | NO_ENCONTRADO | 404 | RN-019 | El retiro de la solicitud en la poliza actual no esta registrado. |
| 1107 | C_ERR_SINIESTRO_NO_ENCONTRADO | NO_ENCONTRADO | 404 | RN-013 | No se encontro el siniestro asociado a la solicitud. |
| 1108 | C_ERR_RIESGO_NO_ASEGURADO_AMPARO | NO_ENCONTRADO | 404 | RN-047 | El riesgo no esta asegurado por este amparo. |
| 1109 | C_ERR_CODIGO_RECHAZO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-39, RN-NEW-54, RN-NEW-65 | El codigo de rechazo arrojado no existe. |
| 1110 | C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-NEW-80 | No se encuentra la fecha de ingreso de la solicitud al riesgo. |
| 1111 | C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-NEW-84 | No se encontro fecha de ingreso del amparo. |
| 1112 | C_ERR_CERTIFICADO_NO_ENCONTRADO | NO_ENCONTRADO | 404 | RN-NEW-54, RN-NEW-65, RN-NEW-16 | No se pudo encontrar el certificado de la poliza. |
| 1113 | C_ERR_IVA_NO_ENCONTRADO | NO_ENCONTRADO | 404 | RN-NEW-81 | Error en la busqueda del IVA. |
| 1114 | C_ERR_TASA_AMPARO_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-NEW-81 | Error en la tasa del amparo. |
| 1115 | C_ERR_LIMITE_PAGOS_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-79 | No existe limite de pagos para la solicitud y fecha de mora. |
| 1116 | C_ERR_NUMERACION_EXTRACTOS | NO_ENCONTRADO | 404 | RN-NEW-41 | No existe numeracion para los extractos. |
| 1117 | C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA | NO_ENCONTRADO | 404 | RN-NEW-46, RN-NEW-48 | No se encontro el parametro de ciudad principal. |
| 1118 | C_ERR_AMPARO_NO_EXISTE | NO_ENCONTRADO | 404 | RN-NEW-17, RN-NEW-01 | El amparo indicado no existe. |
| 1201 | C_ERR_CONVENIO_AUMENTO_INTEGRAL | CONFLICTO | 409 | RN-NEW-21 | Solicitud ingreso por convenio, no puede aumentar el amparo integral. |
| 1202 | C_ERR_POLIZA_NIT_BLOQUEADO | CONFLICTO | 409 | RN-004 | La poliza no admite novedades. |
| 1203 | C_ERR_POLIZA_INDIVIDUAL | CONFLICTO | 409 | RN-002 | La poliza es individual, no puede grabar la novedad. |
| 1204 | C_ERR_POLIZA_GARANTIA_820 | CONFLICTO | 409 | RN-003 | La poliza es de Garantia 820, no puede grabar la novedad. |
| 1205 | C_ERR_POLIZA_NO_VIGENTE | CONFLICTO | 409 | RN-NEW-23 | La poliza no esta vigente, solo se permite la cesion. |
| 1206 | C_ERR_AMPARO_SIN_NOVEDADES | CONFLICTO | 409 | RN-NEW-24, RN-014 | Opcion no habilitada para el amparo. Contactar a Gerencia Tecnica. |
| 1207 | C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO | CONFLICTO | 409 | RN-NEW-24 | Este tipo de novedad no esta permitido para el amparo. |
| 1208 | C_ERR_REINGRESO_MISMO_PERIODO | CONFLICTO | 409 | RN-NEW-25 | Ingresa de nuevo una solicitud ya retirada en el mismo periodo. |
| 1209 | C_ERR_REINGRESO_NO_CONFIRMADO | CONFLICTO | 409 | RN-NEW-25 | Solicitud retirada en otro periodo sin confirmacion. |
| 1210 | C_ERR_AMPARO_YA_ASEGURADO | CONFLICTO | 409 | RN-015 | La solicitud ya esta asegurada por el amparo. |
| 1211 | C_ERR_CUOTA_YA_ASEGURADA | CONFLICTO | 409 | RN-007 | La cuota de administracion ya esta asegurada. |
| 1212 | C_ERR_INGRESO_FUERA_VENTANA | CONFLICTO | 409 | RN-NEW-36 | No se puede ingresar este amparo. |
| 1213 | C_ERR_SINIESTRADA_NO_CONFIRMADA | CONFLICTO | 409 | RN-NEW-53 | La solicitud se encuentra siniestrada. |
| 1214 | C_ERR_AMPARO_DANOS_FALTANTES | CONFLICTO | 409 | RN-NEW-55 | Debe retirar primero el amparo de danos y faltantes. |
| 1215 | C_ERR_SINIESTRO_OBJETADO | CONFLICTO | 409 | RN-013 | Siniestro objetado o suspendido, no se pueden hacer aumentos. |
| 1216 | C_ERR_CAMBIO_SOLO_BASICO | CONFLICTO | 409 | RN-023 | El cambio de inmueble solo aplica al amparo basico. |
| 1217 | C_ERR_POLIZA_DESTINO_NO_VIGENTE | CONFLICTO | 409 | RN-018 | La poliza destino de la cesion no esta vigente. |
| 1218 | C_ERR_CESION_ANTES_EXPEDICION | CONFLICTO | 409 | RN-020 | No se puede ceder con anterioridad al mes de expedicion de la poliza nueva o del periodo. |
| 1219 | C_ERR_CESION_SOLO_BASICO | CONFLICTO | 409 | RN-NEW-73 | La cesion solo aplica al amparo basico. |
| 1220 | C_ERR_SOLICITUD_VIGENTE_CESION | CONFLICTO | 409 | RN-021 | La solicitud sigue vigente, no se puede ceder. |
| 1221 | C_ERR_CP_NO_RETIRADA | CONFLICTO | 409 | RN-031 | El amparo de clausula penal no esta retirado. |
| 1222 | C_ERR_TASA_RIESGO_CERO | CONFLICTO | 409 | RN-047 | La tasa del riesgo es cero, no puede devolver. |
| 1223 | C_ERR_DIRECCION_RIESGO_EXISTE | CONFLICTO | 409 | RN-NEW-32 | La direccion de riesgo ya existe; use modificacion de datos. |
| 1224 | C_ERR_HOGAR_SIN_ASISTENCIA | CONFLICTO | 409 | RN-026-DIR | Riesgo con amparo de hogar y ciudad sin convenio de asistencia. |
| 1225 | C_ERR_SOLICITUD_NO_ASEGURADA | CONFLICTO | 409 | RN-NEW-31, RN-NEW-27 | La solicitud no se encuentra asegurada. |
| 1226 | C_ERR_CANON_SINIESTRADA | CONFLICTO | 409 | RN-010 | Solicitud siniestrada, el canon no puede ser mayor al actual. |
| 1227 | C_ERR_CANON_REESTUDIO | CONFLICTO | 409 | RN-011 | El canon solo puede aumentar un 40% sin reestudio. |
| 1228 | C_ERR_CP_MAS_DE_UN_ANIO | CONFLICTO | 409 | RN-029 | Amparo 13 ingresado hace mas de un ano, sin devolucion. |
| 1229 | C_ERR_CP_CON_SINIESTRO | CONFLICTO | 409 | RN-030 | La solicitud presenta siniestro, sin devolucion. |
| 1230 | C_ERR_REINGRESO_NO_ASEGURADA | CONFLICTO | 409 | RN-NEW-29 | La solicitud no estuvo asegurada por este amparo. |
| 1231 | C_ERR_REINGRESO_MAS_DE_UN_ANIO | CONFLICTO | 409 | RN-NEW-29 | El reingreso no puede ser despues de mas de un ano del retiro. |
| 1232 | C_ERR_REINGRESO_RETIRO_AUTOMATICO | CONFLICTO | 409 | RN-NEW-29 | Retirada automaticamente por limite de cobertura, sin reingreso. |
| 1233 | C_ERR_CLIENTE_RESTRINGIDO | CONFLICTO | 409 | RN-NEW-22 | Cliente restringido (mensaje de CLIENTE_RESTRINGIDO en el complemento). |
| 1234 | C_ERR_CESION_SIN_ASISTENCIA | CONFLICTO | 409 | RN-NEW-81 | Debe retirar el amparo de asistencia: la poliza destino no tiene convenio. |
| 1235 | C_ERR_CERTIFICADO_PERIODO_ANTERIOR | CONFLICTO | 409 | RN-NEW-16 | El certificado de la poliza es de un periodo atras. |
| 1236 | C_ERR_DOS_POLIZAS | CONFLICTO | 409 | RN-NEW-07 | La solicitud esta asegurada con dos polizas diferentes. |
| 1237 | C_ERR_REGISTROS_DUPLICADOS | CONFLICTO | 409 | RN-NEW-05, RN-NEW-74 | Existe mas de un registro donde se esperaba uno. |
| 1238 | C_ERR_AUMENTO_INDEMNIZACION | CONFLICTO | 409 | RN-NEW-67 | El usuario no tiene permiso para aumentos desde indemnizaciones. |
| 1401 | C_ERR_RECHAZO_VALIDACION | VALIDACION | 422 | RN-NEW-39, RN-NEW-54, RN-NEW-60, RN-NEW-65, RN-NEW-69, RN-NEW-70, RN-NEW-84 | Rechazo de la validacion manual (descripcion del rechazo en el complemento). |
| 1402 | C_ERR_RECHAZO_NO_CONFIRMADO | VALIDACION | 422 | RN-NEW-39, RN-NEW-54, RN-NEW-60, RN-NEW-65, RN-NEW-69, RN-NEW-70 | Rechazo no bloqueante sin confirmacion para continuar. |
| 1403 | C_ERR_TRANSACCION_ABORTADA | VALIDACION | 422 | RN-NEW-42, RN-NEW-54, RN-NEW-60, RN-NEW-66, RN-NEW-80, RN-NEW-84, RN-NEW-88, RN-NEW-89, RN-026-CI, RN-NEW-69, RN-NEW-70 | La rutina de base de datos rechazo la novedad y ya hizo ROLLBACK de la sesion (DA-20.3). No se debe seguir escribiendo. |
| 1404 | C_ERR_RUTINA_RECHAZA | VALIDACION | 422 | RN-NEW-17, RN-NEW-30, RN-NEW-63, RN-NEW-71, RN-NEW-57, RN-NEW-84 | Una rutina de base de datos devolvio un mensaje de rechazo (en el complemento). |
| 1301 | C_NTF_CONVENIO | NOTIFICACION | 200 | RN-NEW-03 | Solicitud ingreso por convenio. |
| 1302 | C_NTF_CESION_SIN_TASAS_CONVENIO | NOTIFICACION | 200 | RN-NEW-21 | La cesion a una nueva poliza no tomara las tasas del convenio. |
| 1303 | C_NTF_AMPARO_NO_ASEGURADO | NOTIFICACION | 200 | RN-NEW-55 | El amparo no se encuentra asegurado. |
| 1304 | C_NTF_SIN_FECHA_INGRESO | NOTIFICACION | 200 | RN-NEW-09 | No se encontro fecha de ingreso del canon. |
| 1305 | C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO | NOTIFICACION | 200 | RN-NEW-11 | No se encontro el nombre de la poliza de la solicitud. |
| 1306 | C_NTF_ACTUALIZA_SINIESTROS | NOTIFICACION | 200 | RN-NEW-76 | Solicitud siniestrada: se actualizaran los siniestros con la poliza destino. |
| 1307 | C_NTF_AUMENTO_SIN_CAMBIOS | NOTIFICACION | 200 | RN-012 | No se realiza el aumento porque no hubo cambios en los valores. |
| 1308 | C_NTF_RECHAZO_REGISTRADO | NOTIFICACION | 200 | RN-NEW-40, RN-NEW-65, RN-NEW-69 | La novedad fue rechazada y el rechazo quedo registrado. |
| 1309 | C_NTF_AUMENTO_HOGAR | NOTIFICACION | 200 | RN-012 | Por aumento del canon se efectua aumento en el amparo de hogar. |
| 1310 | C_NTF_SUSPENDIDO_OTRA_CAUSAL | NOTIFICACION | 200 | RN-NEW-77 | Siniestro suspendido por otra causal; no se activaran los pagos. |
| 1311 | C_NTF_SUSPENSION_ADVERTENCIA | NOTIFICACION | 200 | RN-NEW-57 | SUSPENSION_PAGOS_RETIRO devolvio una advertencia (mensaje ' Ad'); el retiro se mantiene. |
| 1312 | C_NTF_SOLICITUD_SINIESTRADA | NOTIFICACION | 200 | RN-NEW-60 | La solicitud se encuentra siniestrada. |
| 1313 | C_NTF_MENSAJE_RESTRINGIDO | NOTIFICACION | 200 | RN-NEW-42, RN-NEW-54, RN-NEW-60, RN-NEW-66, RN-NEW-69, RN-NEW-70, RN-NEW-80, RN-026-CI | La rutina devolvio un mensaje 'restringido' informativo. |
| 2001 | C_ERR_RUTINA_NO_DISPONIBLE | DEPENDENCIA | 503 |  | Rutina o conexion de base de datos no disponible (-3114, -3113, -4068, -6508). |
| 2002 | C_ERR_VALOR_PRIMA_NO_DISPONIBLE | DEPENDENCIA | 503 | RN-NEW-13, RN-NEW-14 | No se pudo calcular el valor con PKG_INTERFACE_TRONADOR. |
| 3001 | C_ERR_CONSULTA | INTERNO | 500 | RN-NEW-04, RN-NEW-06, RN-NEW-07, RN-NEW-10, RN-NEW-11, RN-NEW-15, RN-NEW-16, RN-NEW-77, RN-NEW-78, RN-022 | Error al consultar datos (detalle en el log). |
| 3002 | C_ERR_PERSISTENCIA | INTERNO | 500 | RN-NEW-44, RN-NEW-45, RN-NEW-46, RN-NEW-48, RN-NEW-58, RN-NEW-61, RN-NEW-67, RN-NEW-74, RN-NEW-75, RN-NEW-76, RN-NEW-79, RN-NEW-82, RN-NEW-85, RN-NEW-86, RN-NEW-91, RN-NEW-92 | Error al insertar, actualizar o borrar (detalle en el log). |
| 3003 | C_ERR_REGISTRAR_RECHAZO | INTERNO | 500 | RN-NEW-40 | No se pudo registrar el rechazo de la novedad. |
| 3004 | C_ERR_CREAR_CERTIFICADO | INTERNO | 500 | RN-NEW-41 | Error al insertar el certificado de la poliza. |
| 3005 | C_ERR_BORRAR_VIGENTES | INTERNO | 500 | RN-NEW-59 | Error en el borrado de los amparos vigentes. |
| 3006 | C_ERR_GRABAR_NOVEDAD | INTERNO | 500 | RN-NEW-50, RN-NEW-51, RN-NEW-52 | Error grabando la novedad. |
| 3007 | C_ERR_CREAR_DATOS_CONTRATO | INTERNO | 500 | RN-NEW-47 | Error insertando los datos del contrato. |
| 3008 | C_ERR_AMPARO_HOGAR | INTERNO | 500 | RN-NEW-15 | Error en la consulta del amparo de hogar (varios amparos con tarificacion externa). |
| 9999 | C_ERR_INESPERADO | INTERNO | 500 |  | Error inesperado (detalle solo en el log). |

## Procedimientos

| seccion | nombre | visibilidad | reglas | sentencias_sql | llama_a | descripcion |
|---|---|---|---|---|---|---|
| 1 | FUN_CATEGORIA | privado |  | 0 |  | Deriva la categoria (OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO) del codigo de resultado. |
| 1 | FUN_ES_MENSAJE_RESTRINGIDO | privado | RN-NEW-42 | 0 |  | TRUE si el mensaje de una rutina contiene 'restringido' (se trata como informativo). |
| 1 | FUN_FECHA_CON_HORA_ACTUAL | privado | RN-NEW-36, RN-NEW-64 | 0 |  | TRUNC(fecha) mas la hora actual (SYSDATE - TRUNC(SYSDATE)). |
| 1 | FUN_HAY_ERROR | privado |  | 0 |  | TRUE si el contexto ya tiene un resultado de error (codigo distinto de OK y de notificacion). |
| 1 | FUN_MENSAJE | privado |  | 0 |  | Devuelve el mensaje saneado al consumidor para un codigo (texto del catalogo de codigos). |
| 1 | FUN_PREFIJO_RECHAZO | privado |  | 0 |  | Devuelve el prefijo del mensaje de rechazo segun la novedad ('No se puede realizar el ingreso al seguro.', 'el aumento', 'el cambio de inmueble', 'el retiro al seguro'). |
| 1 | FUN_PRIMER_DIA_MES | privado |  | 0 |  | Primer dia del mes de una fecha (TRUNC(fecha,'MM')). |
| 1 | PRC_AGREGAR_AVISO | privado |  | 0 | FUN_MENSAJE, PRC_LOG | Agrega una notificacion al contexto sin detener la operacion. |
| 1 | PRC_INICIAR_CONTEXTO | privado |  | 0 |  | Crea T_CONTEXTO (record privado con resultado, avisos, novedad de la operacion, copia de P_VALORES, datos cargados de solicitud, poliza, amparo, direccion, periodo, parametros de PRC_NOVEDADES y banderas). Copia usuario y valores de la entrada. |
| 1 | PRC_LOG | privado |  | 0 |  | Escribe la traza con DBMS_APPLICATION_INFO.SET_CLIENT_INFO. Nunca DBMS_OUTPUT. El detalle tecnico solo va aqui. |
| 1 | PRC_SET_ERROR | privado |  | 0 | FUN_MENSAJE, FUN_CATEGORIA, PRC_LOG | Deja el resultado en error con el codigo, el mensaje saneado (mas el complemento del contexto) y la regla. Conserva el primer error. |
| 1 | PRC_SET_OK | privado |  | 0 | FUN_CATEGORIA | Deja el resultado en OK con el mensaje de exito. Si hay avisos acumulados, el codigo es el del ultimo aviso (NOTIFICACION) y el mensaje los incluye. |
| 1 | PRC_TRATAR_EXCEPCION | privado |  | 0 | PRC_SET_ERROR, PRC_LOG | Convierte una excepcion en resultado: -3114, -3113, -4068, -6508 a C_ERR_RUTINA_NO_DISPONIBLE; el resto a C_ERR_INESPERADO. Registra SQLERRM solo en el log. |
| 2 | PRC_ASIGNAR_PERIODO | privado | RN-NEW-11 | 0 | PRC_CALCULAR_FECHA_PERIODO | Calcula la fecha del periodo y la guarda como DATE (primer dia del mes) en ctx.PERIODO. |
| 2 | PRC_BUSCAR_SOLICITUD_ASEGURADA | privado | RN-NEW-05 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Si la solicitud no esta en SLCTDES_ESTDIOS la busca en RSGOS_VGNTES y RSGOS_RCBOS; si no esta en ninguna rechaza (no existe). TOO_MANY_ROWS rechaza (mas de un registro). |
| 2 | PRC_CALCULAR_FECHA_PERIODO | privado | RN-NEW-16 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION, FUN_PRIMER_DIA_MES | TRAER_FECHA reimplementado: certificado y estado de PLZAS; con certificado distinto de 0 compara CER_FCHA_DSDE_ACTUAL con el periodo (BUSCAR_PERIODO); revocada con novedad 06 sin accion; vigente marca ctx.CREAR_CERTIFICADO (la creacion es persistencia); otro estado rechaza. Con certificado 0 usa FCHAS_PGO: primer dia del mes actual si 'V', si no del siguiente. No escribe. |
| 2 | PRC_CARGAR_AMPARO | privado | RN-NEW-01 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Atributos del amparo en AMPROS_PRDCTO (modifica valores, limitacion, tipo, tarificacion externa, estado) y significado del dominio TIPO_AMPARO. |
| 2 | PRC_CARGAR_AMPARO_HOGAR | privado | RN-NEW-15 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo con APR_TRFCION_EXTRNA = 'S' (sin filtrar por ramo) y su valor asegurado vigente > 0 (0 si no existe). |
| 2 | PRC_CARGAR_ARRENDATARIO | privado | RN-NEW-07 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Arrendatario vigente (RSGOS_VGNTES) o, si no hay y la novedad no es 01, el ultimo retirado (RSGOS_RCBOS con PRSNAS); con novedad 01 usa el de ARRNDTRIOS en lugar de GLOBAL.INQUILINO. TOO_MANY_ROWS: dos polizas. |
| 2 | PRC_CARGAR_BANDERAS_SEGURO | privado | RN-NEW-02 | 2 | PRC_TRATAR_EXCEPCION | TIENE_SEGURO si hay fila en RSGOS_VGNTES; TIENE_CUOTA si hay RSGOS_VGNTES_AVLOR concepto '02' con valor distinto de 0. |
| 2 | PRC_CARGAR_CIUDAD_PRINCIPAL | privado | RN-NEW-46, RN-NEW-48 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Verifica el parametro de ciudad principal en PRMTROS (sucursal y compania de la poliza). Si falta rechaza. El valor no se usa despues. |
| 2 | PRC_CARGAR_CONVENIO | privado | RN-NEW-03 | 1 | PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Indica si la solicitud ingreso por convenio vigente (CNV_RADICACIONES + CNV_CONVENIO_PARTICULAR, estado 'V', vigencia no vencida) y agrega el aviso. |
| 2 | PRC_CARGAR_DIRECCION_RIESGO | privado | RN-NEW-06 | 3 | PRC_TRATAR_EXCEPCION | Carga ciudad, direccion, estrato, nombre de ciudad y area de DIRECCIONES 'R' con V_DIVISION_POLITICAS; si no existe usa la 'E'; si SES_DRCCION sigue nulo la lee de 'R' por SES_NMRO. Marca ctx.TIENE_DIRECCION_R. |
| 2 | PRC_CARGAR_DOMINIOS_INMUEBLE | privado | RN-NEW-06 | 2 | PRC_TRATAR_EXCEPCION | Resuelve los significados de los dominios TIPO_INMUEBLE y DESTINO_INMUEBLE en CG_REF_CODES. |
| 2 | PRC_CARGAR_FECHAS_AUMENTO_RETIRO | privado | RN-NEW-10 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Fecha del ultimo aumento ('04'), del retiro del canon ('02', concepto '01', con poliza y periodo de retiro) y del retiro de la cuota (MIN, concepto '02'). |
| 2 | PRC_CARGAR_FECHA_INGRESO_CANON | privado | RN-NEW-09 | 3 | PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Fecha de ingreso del canon: MIN de RSGOS_VGNTES_NVDDES tipo ingreso; si nula MIN de RSGOS_RCBOS_NVDAD; si nula RVI_FCHA_DSDE_ACTUAL; si no hay agrega aviso. Aplica al amparo del contexto (adicionales analogo). |
| 2 | PRC_CARGAR_FECHA_INGRESO_CUOTA | privado | RN-NEW-09 | 2 | PRC_TRATAR_EXCEPCION | Fecha de ingreso de la cuota: MAX con RSGOS_VGNTES_NVLOR concepto '02'; si nula MAX de RSGOS_RCBOS_NVDAD. |
| 2 | PRC_CARGAR_NOMBRE_POLIZA | privado | RN-NEW-11 | 1 | PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Nombre (PK_TERCEROS.F_NOMBRES) y estado de la poliza por clase y ramo. Si no la encuentra agrega aviso. |
| 2 | PRC_CARGAR_NOVEDAD_JURIDICA | privado | RN-NEW-53 | 0 | PRC_TRATAR_EXCEPCION | Invoca ADMSISA.NOVEDAD_JURIDICO_AMPARO y deja ctx.JURIDICO (1 = siniestrada). |
| 2 | PRC_CARGAR_PARAMETROS_COMERCIALES | privado | RN-008 | 3 | PRC_TRATAR_EXCEPCION | Con destino 'C' lee de PRMTROS tipo de aumento (21), porcentaje (22) e IVA comercial (23) con defectos 7, 20 y 'S'; otros destinos NULL. |
| 2 | PRC_CARGAR_POLIZA | privado | RN-NEW-08 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Carga de PLZAS (POL_TPOPLZA = 'C') estado, tipo, tipo de riesgo, asistencia, NIT, sucursal y compania de la poliza. Sin fila: rechazo (propuesta D-01). Sucursal y compania salen de aqui, no del llamador. |
| 2 | PRC_CARGAR_SOLICITUD_ESTUDIO | privado | RN-NEW-04 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Verifica la clase de poliza (CLSE_PLZAS) y carga poliza, destino, tipo de inmueble, arrendatario (identificacion y nombre con PK_TERCEROS.F_NOMBRES), canon, cuota, limites y estrategia desde SLCTDES_ESTDIOS, DIRECCIONES 'E' y ARRNDTRIOS. NO_DATA_FOUND lo resuelve PRC_BUSCAR_SOLICITUD_ASEGURADA. |
| 2 | PRC_CARGAR_VALORES_VIGENTES | privado | RN-NEW-12 | 3 | PRC_TRATAR_EXCEPCION | Valores del amparo: vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO); si no hay, ultimos historicos (RSGOS_RCBOS_AVLOR); si no, conceptos del amparo con valor 0. Fecha de novedad igual a la del periodo. |
| 2 | PRC_VALIDAR_DIRECCION_EXISTE | privado | RN-005 | 0 | PRC_SET_ERROR | Sin direccion 'R', 'E' ni por ARRNDTRIOS: con novedad 17 y modulo '2' continua; en otro caso rechaza. |
| 2 | PRC_VALIDAR_ENTRADA_BASICA | privado | RN-045, RN-044, RN-NEW-28 | 0 | PRC_SET_ERROR | Valida usuario, solicitud y modulo obligatorios, la novedad de la operacion y que sea una de las conocidas (01,02,03,04,05,06,07,09,10,15,17). |
| 2 | PRC_VALIDAR_MODULO | privado | RN-001, RN-NEW-25, RN-NEW-26, RN-NEW-28, RN-NEW-31 | 0 | PRC_SET_ERROR | Restringe la novedad por modulo: con modulo '3' se rechazan 01,02,05,06,07,09; ingreso, retiro, cambio, cesion, modificacion, retiro de cuota, direccion y reingreso exigen modulo '2'; 04 y 10 sin restriccion. |
| 3 | FUN_NUEVO_ESTADO_PAGO | privado | RN-NEW-76 | 0 |  | Nuevo estado de pago: siniestro '02' con pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00'; otro conserva. |
| 3 | PRC_ASIGNAR_CANON_CUOTA | privado | RN-NEW-12 | 0 |  | Amparo '01' sin valores previos: NUEVO_VALOR del primer concepto es P_CANON y el del segundo P_CUOTA. |
| 3 | PRC_ASIGNAR_VALOR_RYR | privado | RN-NEW-33, RN-NEW-34 | 0 |  | El concepto '04' toma como NUEVO_VALOR el valor RYR (concepto '03' del mismo envio). |
| 3 | PRC_CALCULAR_ANCLAS_CANON | privado | RN-NEW-34, RN-NEW-35 | 0 |  | Del mismo envio guarda en el contexto la fecha del concepto '01' (ancla de las demas fechas) y el valor del concepto '03' (valor RYR). |
| 3 | PRC_CALCULAR_RANGO_LIQUIDACION | privado | RN-NEW-78 | 2 | PRC_TRATAR_EXCEPCION, FUN_PRIMER_DIA_MES | Sin otra suspension y con retiro del basico fuera del periodo: para siniestros '01'/'02' con pago distinto de '03' calcula FECHA_DESDE (ultimo LQT_FCHA_HSTA en estado '03' mas un dia) y FECHA_HASTA con PKG_SINIESTROS.FUN_FECHA_PAGO; periodos comparados como fechas (DA-16). |
| 3 | PRC_CALCULAR_VALOR_CLAUSULA_PENAL | privado | RN-NEW-14 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo '13': llama PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(amparo, destino, P_CHK_IVA, solicitud, ramo) y devuelve el valor asegurado. |
| 3 | PRC_CALCULAR_VALOR_PRIMA | privado | RN-NEW-13 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Llama PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(ramo, amparo, identificacion, solicitud, concepto) y devuelve el valor asegurado. Si falla: dependencia. |
| 3 | PRC_CONSULTAR_RECHAZO | privado | RN-NEW-39 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Lee tipo y descripcion del rechazo en RCHZOS_NVDDES por codigo y ramo; si no existe rechaza. |
| 3 | PRC_DETECTAR_CAMBIO_DIRECCION | privado | RN-NEW-49 | 0 |  | Compara ciudad, direccion, estrato y area enviados con la direccion 'R' cargada y deja ctx.DIRECCION_CAMBIO. |
| 3 | PRC_DETERMINAR_CUOTA_SOLA | privado | RN-NEW-18 | 0 |  | En ingreso cuenta los conceptos enviados; si solo viene la cuota ('02') la novedad enviada a PRC_NOVEDADES pasa a '04' (aumento). |
| 3 | PRC_EJECUTAR_VALIDACION_MANUAL | privado | RN-NEW-38, RN-NEW-37, RN-NEW-65 | 0 | PRC_CONSULTAR_RECHAZO, PRC_TRATAR_EXCEPCION | Llama PKG_OPERACION.PRC_VALIDA_MANUAL con la novedad y el concepto del contexto. Fuerza rechazo 21 (ingreso, amparo distinto de '01' ya asegurado) y 5 (aumento con fecha anterior al ingreso). Con rechazo carga su detalle. |
| 3 | PRC_ESTANDARIZAR_DIRECCION | privado | RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Estandariza con ADMSISA.PK_TERCEROS.PRC_VALIDAR_DIRECCION; la direccion queda estandarizada; nula o con mensaje de salida rechaza (mensaje en el complemento). |
| 3 | PRC_EVALUAR_MENSAJE_NOVEDADES | privado | RN-NEW-42 | 0 | FUN_ES_MENSAJE_RESTRINGIDO, PRC_AGREGAR_AVISO, PRC_SET_ERROR | Evalua el mensaje de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA: nulo no hace nada; con 'restringido' agrega aviso; otro mensaje rechaza como transaccion abortada (DA-20.3). |
| 3 | PRC_VALIDAR_AMPARO_BASICO | privado | RN-023 | 0 | PRC_SET_ERROR | El cambio de inmueble solo aplica al amparo '01'. |
| 3 | PRC_VALIDAR_AMPARO_NOVEDAD | privado | RN-NEW-24, RN-014 | 0 | PRC_SET_ERROR | Amparos '02' y '03' sin novedades; amparos con APR_LMTCION_TPO = 'S' rechazan 04,05,03,10,15,17. El reingreso solo rechaza 02 y 03 (no exige '01'). |
| 3 | PRC_VALIDAR_ANEXO_HOGAR_DIRECCION | privado | RN-026-DIR | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Si el riesgo tiene amparo con APR_TRFCION_EXTRNA = 'S' y PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(ciudad) = 'N' rechaza. |
| 3 | PRC_VALIDAR_AREA | privado | RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR | 0 | PRC_SET_ERROR | Si no es nula el area debe estar entre 1 y 400 m2. |
| 3 | PRC_VALIDAR_CIUDAD | privado | RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Si la ciudad no es nula: FUN_CIUDADES_AUTORIZADAS(ciudad, sucursal) = 'N' rechaza; luego verifica y carga el nombre en V_DIVISION_POLITICAS por CODAZZI_CIU. |
| 3 | PRC_VALIDAR_CLIENTE_RESTRINGIDO | privado | RN-NEW-22 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Con poliza vigente y novedad distinta de retiro llama ADMSISA.CLIENTE_RESTRINGIDO; resultados '1' y '2' rechazan (DA-08). Excepcion de la rutina: dependencia. |
| 3 | PRC_VALIDAR_CONCEPTOS | privado | RN-NEW-33 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Cada concepto enviado debe existir en VLRES_PRDCTO (ramo y codigo); si no, rechaza. |
| 3 | PRC_VALIDAR_CONVENIO_NOVEDAD | privado | RN-NEW-21 | 0 | PRC_SET_ERROR, PRC_AGREGAR_AVISO | Con convenio vigente: amparo '08' con novedad 04 rechaza; novedad 06 agrega aviso de que la cesion no toma tasas del convenio. |
| 3 | PRC_VALIDAR_CP_ANTIGUEDAD | privado | RN-029 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo 13: con 12 meses o mas desde el ingreso (RSGOS_VGNTES_NVDDES o RSGOS_RCBOS_NVDAD) no hay devolucion. |
| 3 | PRC_VALIDAR_CP_RETIRADA | privado | RN-031 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo 13: ADMSISA.FECHA_RETIRO_SEG debe devolver fecha. |
| 3 | PRC_VALIDAR_CP_SINIESTROS | privado | RN-030 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo 13: con siniestros en AVSOS_SNSTROS + AMPROS_SNSTROS no hay devolucion. |
| 3 | PRC_VALIDAR_CP_VALOR | privado | RN-027, RN-028 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo 13: devolucion minima 1 peso; no supera la prima neta (RSGOS_VGNTES_AVLOR o RSGOS_RCBOS_NVDAD tipo '11'), salvo prima 0. |
| 3 | PRC_VALIDAR_DATOS_DEVOLUCION | privado | RN-048, RN-NEW-88, RN-NEW-87 | 0 | PRC_SET_ERROR | Devolucion de primas: valor y razon obligatorios (antes de las demas validaciones) y confirmacion si supera C_CNF_LIMITE_DEVOLUCION. |
| 3 | PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA | privado | RN-049, RN-NEW-89, RN-NEW-87 | 0 | PRC_SET_ERROR | Devolucion por poliza: valor y razon obligatorios y confirmacion si supera el limite. |
| 3 | PRC_VALIDAR_DATOS_TASA | privado | RN-NEW-17 | 0 | PRC_SET_ERROR | Reliquidacion: amparo existente y tasa obligatorios. |
| 3 | PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA | privado | RN-025, RN-NEW-62, RN-NEW-93 | 0 | PRC_SET_ERROR | Cambio de inmueble y modificacion exigen direccion; direccion de riesgo (17) exige direccion y ciudad. |
| 3 | PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE | privado | RN-NEW-32 | 0 | PRC_SET_ERROR | Novedad 17: si ya existe direccion 'R' rechaza e indica usar modificacion de datos. |
| 3 | PRC_VALIDAR_ESTRATO | privado | RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR | 0 | PRC_SET_ERROR | Si no es nulo el estrato debe estar entre C_CNF_ESTRATO_MINIMO y C_CNF_ESTRATO_MAXIMO. P_REGLA indica la variante (SES, DRC, DRC2, DIR). |
| 3 | PRC_VALIDAR_FECHAS_IGUALES | privado | RN-006 | 0 | PRC_SET_ERROR | En ingreso las fechas de los conceptos con NUEVO_VALOR > 0 deben ser iguales entre si (propuesta D-08). |
| 3 | PRC_VALIDAR_FECHAS_NOVEDAD | privado |  | 0 | PRC_CALCULAR_ANCLAS_CANON, PRC_VALIDAR_FECHA_NOVEDAD, PRC_VALIDAR_VENTANA_FECHA | Recorre todos los conceptos enviados y aplica las validaciones de fecha de campo y de ventana. |
| 3 | PRC_VALIDAR_FECHA_INGRESO_CESION | privado | RN-NEW-80 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Obtiene con ADMSISA.FECHA_INGRESO_SEG la fecha de ingreso del riesgo; si falla rechaza. |
| 3 | PRC_VALIDAR_FECHA_NOVEDAD | privado | RN-032, RN-033, RN-034, RN-035, RN-036 | 0 | PRC_SET_ERROR | Valida una fecha de concepto: obligatoria; no menor al ingreso del canon; sin ingreso y concepto distinto de '01' no menor al ancla del canon o al periodo; dia 01 (TO_CHAR(fecha,'DD')); anio no menor al actual menos 1. Mensaje del ancla siempre con fecha. |
| 3 | PRC_VALIDAR_LIMITES_DEUDAS | privado | RN-NEW-79 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Por cada fecha de mora de las deudas a ceder, LIR_LMTE_INDMNZCION en LMTES_IND_RSGOS debe existir y ser distinto de 0. |
| 3 | PRC_VALIDAR_MES_EXPEDICION | privado | RN-020 | 0 | PRC_SET_ERROR, FUN_PRIMER_DIA_MES | Si el mes de expedicion de la poliza destino es el del periodo, el mes del retiro tambien debe serlo; si no, rechaza. |
| 3 | PRC_VALIDAR_METRAJE_AMPARO_11 | privado | RN-NEW-20 | 0 | PRC_SET_ERROR | Amparo '11', destino 'C' y novedad distinta de retiro: exige area mayor que cero (P_AREA o area cargada). |
| 3 | PRC_VALIDAR_ORDEN_SUSPENSION | privado | RN-NEW-77 | 2 | PRC_TRATAR_EXCEPCION | PRC_VALIDA_ORDEN: recorre SSPNSNES_SNSTROS (codigo distinto de '21', sin levante) y compara con VLQ_FCHA_MDFCCION de liquidaciones origen 'O'; deja ctx.EXISTE_OTRA_SUSPENSION y la ultima fecha. |
| 3 | PRC_VALIDAR_POLIZA_DESTINO | privado | RN-NEW-72, RN-017, RN-018 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Poliza destino obligatoria, distinta de la actual, existente y vigente. Carga su expedicion y asistencia. |
| 3 | PRC_VALIDAR_POLIZA_DEVOLUCION | privado | RN-046, RN-049 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Devolucion por poliza: poliza obligatoria y existente con la compania y sucursal de la solicitud. |
| 3 | PRC_VALIDAR_POLIZA_NOVEDAD | privado | RN-004, RN-002, RN-003, RN-NEW-23 | 0 | PRC_SET_ERROR | Rechaza si la poliza es del NIT C_CNF_NIT_BLOQUEADO, es individual, es de riesgo 'CUM', o no esta vigente y la novedad no es cesion. |
| 3 | PRC_VALIDAR_REINGRESO | privado | RN-NEW-29 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo 13 debe haber estado asegurado; el retiro debe ser de menos de 365 dias; la solicitud no debe estar en RETIROS_SEGURO_COBERTURA. |
| 3 | PRC_VALIDAR_RETIRO_ADICIONAL | privado | RN-NEW-55 | 1 | PRC_SET_ERROR, PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Amparos '02','03','04' no se retiran con '05' vigente; amparo sin valor vigente (distinto de '01','11') agrega aviso. |
| 3 | PRC_VALIDAR_RETIRO_CESION | privado | RN-NEW-73, RN-019, RN-021 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo basico; el ultimo retiro (MAX REN_FCHA_NVDAD tipo '02') debe existir en la poliza actual; la solicitud no debe seguir vigente en RSGOS_VGNTES. |
| 3 | PRC_VALIDAR_RETIRO_CUOTA | privado | RN-NEW-60 | 0 | PRC_SET_ERROR, PRC_AGREGAR_AVISO | Retiro de cuota solo con amparo '01' y concepto '02'; con solicitud siniestrada agrega aviso y continua. |
| 3 | PRC_VALIDAR_SINIESTRADA_RETIRO | privado | RN-NEW-53 | 0 | PRC_SET_ERROR | Retiro con solicitud siniestrada exige P_CONTINUA_SINIESTRADA = 'S'. |
| 3 | PRC_VALIDAR_SOLICITUD_ASEGURADA | privado | RN-NEW-31 | 0 | PRC_SET_ERROR | Modificacion exige solicitud asegurada (valor vigente distinto de 0). |
| 3 | PRC_VALIDAR_TASA_DEVOLUCION | privado | RN-047 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Tasa del riesgo en RSGOS_VGNTES_AMPRO o ultima de RSGOS_RCBOS_AMPRO; sin fila no esta asegurado; tasa 0 o nula rechaza. |
| 3 | PRC_VALIDAR_TASA_IVA_CESION | privado | RN-NEW-81, RN-NEW-83 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Lee el IVA vigente (PRMTROS) y la tasa del amparo (TRFA_AMPROS_PRDCTO, tipo 'C'); si el tipo de porcentaje es 'V' la poliza destino debe tener asistencia. El cobro COBRO se omite (DA-09). |
| 3 | PRC_VALIDAR_TIPO_INMUEBLE | privado | RN-NEW-19 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Cuenta V_TIPO_INMUEBLE con VALOR = destino; si es 0 rechaza. Solo usa el destino, igual que la forma. |
| 3 | PRC_VALIDAR_VALORES_AUMENTO | privado | RN-NEW-27, RN-NEW-64 | 0 | PRC_SET_ERROR | Todos los conceptos: nuevo valor 0 solo en concepto '02'; solo se acepta aumento si valor vigente distinto de 0 (o '02' con 0); marca ctx.HAY_AUMENTO si algun valor cambia. |
| 3 | PRC_VALIDAR_VALORES_CAMBIO | privado | RN-024, RN-011, RN-010 | 0 | PRC_SET_ERROR | Cambio de inmueble: nuevo valor no cero; siniestrada con canon mayor rechaza; sin siniestro y canon mayor a C_CNF_PORC_AUMENTO_CANON exige P_ACEPTA_REESTUDIO (audita al persistir). |
| 3 | PRC_VALIDAR_VALOR_EDITABLE | privado | RN-NEW-01, RN-NEW-13 | 0 | PRC_CALCULAR_VALOR_PRIMA, PRC_SET_ERROR | Si el amparo no tiene APR_MDFCA_VLRES = 'S' el valor enviado debe igualar el calculado con PRC_CALCULAR_VALOR_PRIMA; si no, rechaza. |
| 3 | PRC_VALIDAR_VENTANA_FECHA | privado | RN-037, RN-038, RN-039 | 0 | PRC_SET_ERROR, FUN_PRIMER_DIA_MES | Ano-mes no mayor al del mes siguiente; no menor a 12 meses atras; con seguro vigente, ingreso y concepto '02' la fecha debe ser el primer dia del periodo calculado (DA-10). |
| 3 | PRC_VERIFICAR_SIN_BASICO | privado | RN-NEW-26 | 1 | PRC_TRATAR_EXCEPCION | Despues de retirar cuenta si la solicitud sigue en RSGOS_VGNTES sin amparo basico '01' en RSGOS_VGNTES_AMPRO; deja ctx.SIN_BASICO. |
| 4 | PRC_DECIDIR_RECHAZO | privado | RN-NEW-39, RN-NEW-65, RN-NEW-54, RN-NEW-69, RN-NEW-70 | 0 | PRC_SET_ERROR, FUN_PREFIJO_RECHAZO | Decide con el rechazo cargado: tipo 'E' rechaza con la descripcion; otro tipo continua solo con P_CONFIRMA_CONTINUAR = 'S' (amparo 13 con 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_2; retiro del basico solo pregunta con tipo de amparo 'B'); con P_RECHAZAR_NOVEDAD = 'S' marca registrar rechazo. |
| 4 | PRC_VALIDAR_ADICIONALES_CESION | privado | RN-NEW-84 | 3 | PRC_SET_ERROR, PRC_EJECUTAR_VALIDACION_MANUAL, PRC_TRATAR_EXCEPCION | Cesion: por cada adicional vigente (tipo 'A', estado 'V') exige fecha de ingreso original (REN_TPO_NVDAD '01'); en el hogar con solicitud siniestrada lo omite y si no valida con PRC_VALIDA_MANUAL (rechazo 73 se ignora). |
| 4 | PRC_VALIDAR_AMPARO_YA_ASEGURADO | privado | RN-015 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Ingreso con concepto distinto de '02': si RSGOS_VGNTES_AMPRO ya tiene el amparo para la solicitud rechaza. |
| 4 | PRC_VALIDAR_ANEXO_HOGAR_CAMBIO | privado | RN-026-CI | 1 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_TRATAR_EXCEPCION | Cambio de inmueble con anexo de hogar (RSGOS_VGNTES_AMPRO + AMPROS_PRDCTO tarificacion externa): PRC_VALIDA_MANUAL con concepto '26'; el rechazo devuelto se ignora. |
| 4 | PRC_VALIDAR_CAMPOS_DIRECCION | privado |  | 0 | PRC_VALIDAR_ESTRATO, PRC_VALIDAR_AREA, PRC_VALIDAR_CIUDAD, PRC_ESTANDARIZAR_DIRECCION | Segun la novedad aplica estrato, area, ciudad y estandarizacion de direccion a los datos enviados (variante SES en ingreso con novedad 01, DRC en cambio de inmueble, DRC2 en modificacion, DIR en direccion de riesgo). |
| 4 | PRC_VALIDAR_CUOTA_ASEGURADA | privado | RN-007 | 0 | PRC_SET_ERROR | Con seguro, amparo '01', concepto '02' y cuota asegurada rechaza. |
| 4 | PRC_VALIDAR_MANUAL_ADICIONALES | privado | RN-NEW-70 | 1 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION | Cambio de inmueble: amparos adicionales del ramo (APR_TPO_AMPRO = 'A', sin tarificacion externa) con PRC_VALIDA_MANUAL de retiro y decision. |
| 4 | PRC_VALIDAR_MANUAL_AUMENTO | privado | RN-NEW-65 | 0 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO | Aumento: por cada concepto PRC_VALIDA_MANUAL con novedad 04 (fecha menor al ingreso fuerza rechazo 5) y decision; tipo 'E' rechaza con 'No se puede realizar el Aumento de Valor Asegurado.'. |
| 4 | PRC_VALIDAR_MANUAL_CAMBIO | privado | RN-NEW-69 | 0 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO | Cambio de inmueble: por concepto PRC_VALIDA_MANUAL con novedad 07 y decision (mensaje 'No se puede realizar el cambio de inmueble.'). |
| 4 | PRC_VALIDAR_MANUAL_CUOTA | privado | RN-NEW-60 | 1 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION | Retiro de cuota: PRC_VALIDA_MANUAL sobre el concepto '02' vigente y decision (mensaje 'No se puede realizar el retiro al seguro.'). |
| 4 | PRC_VALIDAR_MANUAL_INGRESO | privado | RN-NEW-38, RN-NEW-39 | 0 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO | Ingreso: PRC_VALIDA_MANUAL una sola vez (primer concepto) y decision sobre el rechazo. |
| 4 | PRC_VALIDAR_MANUAL_RETIRO | privado | RN-NEW-54 | 1 | PRC_EJECUTAR_VALIDACION_MANUAL, PRC_DECIDIR_RECHAZO, PRC_TRATAR_EXCEPCION | Retiro del basico: PRC_VALIDA_MANUAL una vez (primer amparo del ramo en orden descendente, primer concepto vigente) y decision. |
| 4 | PRC_VALIDAR_REINGRESO_RETIRADA | privado | RN-NEW-25 | 0 | PRC_SET_ERROR | Ingreso con retiro previo: misma poliza y periodo (fechas) rechaza; otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'. |
| 4 | PRC_VALIDAR_SINIESTRO_INDEMNIZACION | privado | RN-013 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Modulo '3': ultimo siniestro (MAX SNA_NMRO_SNSTRO) obligatorio; pago '02' o '03' con siniestro distinto de '03' rechaza aumentos. No ejecuta PR_CORREGIR_LIQUIDACION (se mueve a persistencia, D-30). |
| 4 | PRC_VALIDAR_VENTANA_INGRESO | privado | RN-NEW-36, RN-NEW-37 | 0 | PRC_SET_ERROR | Ingreso: fecha desde SYSDATE menos 12 meses y amparo distinto de '02' y '03'; concepto '02' con nuevo valor 0 se omite (no genera novedad). |
| 5 | PRC_ACTUALIZAR_CONTRATOS_CESION | privado | RN-NEW-74 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Cuenta contratos y documentos de siniestro; con un contrato actualiza RVC_NMRO_PLZA y DDS_NMRO_PLZA; con mas de uno rechaza. |
| 5 | PRC_ACTUALIZAR_DESTINO_TIPO | privado | RN-NEW-45 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Si el destino o el tipo enviados difieren de los actuales actualiza SLCTDES_ESTDIOS; si no actualiza fila, rechaza. |
| 5 | PRC_ACTUALIZAR_DEUDAS_CESION | privado | RN-NEW-76 | 3 | FUN_NUEVO_ESTADO_PAGO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Siniestrada: por cada deuda en estado '01' o '03' audita, calcula el estado de pago y actualiza SNA_NMRO_PLZA y DAR_NMRO_PLZA. |
| 5 | PRC_ACTUALIZAR_DIRECCION_RIESGO | privado | RN-NEW-92, RN-NEW-46, RN-NEW-48, RN-NEW-49 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | UPDATE de DIRECCIONES tipo 'R' (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION) por solicitud. |
| 5 | PRC_ACTUALIZAR_ESTRATEGIA | privado | RN-022 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Con poliza actual tipo 'C' y estrategia '3' la pasa a '5' en SLCTDES_ESTDIOS (antes de cambiar la poliza). |
| 5 | PRC_ACTUALIZAR_LIMITE_POLIZA | privado | RN-NEW-79 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Actualiza LIR_NMRO_PLZA a la poliza destino en LMTES_IND_RSGOS por fecha de mora. |
| 5 | PRC_ACTUALIZAR_POLIZA_SOLICITUD | privado | RN-NEW-86 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | UPDATE de SLCTDES_ESTDIOS.SES_NMRO_PLZA a la poliza destino; si no hay fila, por ARRNDTRIOS.ARR_SES_NMRO. |
| 5 | PRC_AJUSTAR_SINIESTRO | privado | RN-NEW-67, RN-013 | 2 | PRC_SET_ERROR, PRC_LOG | Modulo '3': ejecuta PR_CORREGIR_LIQUIDACION; UPDATE AJSTES_SNSTROS por fecha, ramo y siniestro; si no actualiza fila INSERT con ajustador = usuario y honorarios 0. Cualquier error: aumento no permitido desde indemnizaciones (detalle al log). |
| 5 | PRC_AUDITAR_NOVEDAD | privado | RN-NEW-43, RN-NEW-68, RN-011, RN-NEW-69 | 0 | PRC_TRATAR_EXCEPCION | Llama ADMSISA.INSERTAR_AUDITORIA('RSGOS_VGNTES_NVDDES', ..., 'RIVN_VLOR_DFRNCIA', valor anterior, nuevo, modulo, usuario, SYSDATE, motivo, mensaje) con el tipo de novedad real de la operacion (propuesta D-11). Motivos 'Pasa el limite permitido' y 'Pasa el porcentaje permitido'. |
| 5 | PRC_AUMENTAR_VALORES | privado | RN-NEW-66, RN-NEW-68 | 0 | PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_TRATAR_EXCEPCION | Por concepto: PRC_NOVEDADES de aumento (fecha con hora); amparo '01' y concepto '01' llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP; auditoria si hubo rechazo no bloqueante. |
| 5 | PRC_BUSCAR_CERTIFICADO | privado | RN-NEW-41, RN-NEW-54, RN-NEW-65 | 0 | PRC_CREAR_CERTIFICADO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Llama ADMSISA.BUSCAR_CERTIFICADO. Si es nulo o 0: con P_CREAR crea el certificado; sin P_CREAR rechaza. |
| 5 | PRC_CALCULAR_RETROACTIVIDAD_CESION | privado | RN-NEW-81 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | CESION_CON: llama PKG_OPERACION.PRC_LIQUIDACION y PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro y deja RETRO_NETA y RETRO_NETA_ANT en el contexto. |
| 5 | PRC_CERRAR_AUMENTO | privado | RN-012 | 0 | PRC_NOTIFICAR_AUMENTO_HOGAR, PRC_GRABAR_NOVEDAD | Cierre del aumento: graba la novedad 04 cuando hubo cambios. |
| 5 | PRC_CERRAR_RETIRO | privado | RN-NEW-56 | 1 | PRC_SUSPENDER_PAGOS, PRC_GRABAR_NOVEDAD, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Cierre del retiro: si no queda fila en RSGOS_VGNTES suspende pagos; graba la novedad 02 en retiro del basico, en retiro parcial de adicional y tambien en retiro total del adicional (DA-25). Amparo '01' con riesgos vigentes restantes rechaza. |
| 5 | PRC_COPIAR_CUOTAS_AMPARO | privado | RN-NEW-85 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | INGRESA_CUOTAS_AMPARO: copia a la nueva poliza las cuotas tipo '11' cuya fecha de cuota o de modificacion es mayor o igual al periodo, comparando fechas (DA-16); ignora duplicados. |
| 5 | PRC_COPIAR_LIMITES_CESION | privado | RN-NEW-75 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Lee los ultimos limites 'I' y 'C' de HIST_LIMITES_COB_INDEM (0 si no hay) y los inserta con la poliza destino. |
| 5 | PRC_CORREGIR_LIQUIDACION_CANON | privado | RN-010 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Cambio de inmueble con siniestro y canon que disminuye: ADMSISA.PR_CORREGIR_LIQUIDACION. |
| 5 | PRC_CREAR_CERTIFICADO | privado | RN-NEW-41, RN-NEW-16 | 0 | PRC_OBTENER_NUMERACION_EXTRACTO, PRC_INSERTAR_CERTIFICADO | Crea el certificado del periodo: numeracion mas insercion. |
| 5 | PRC_CREAR_DATOS_CONTRATO | privado | RN-NEW-47, RN-008 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Amparo '01' sin fila en DATOS_CONTRATOS: por cada concepto de RSGOS_VGNTES_AVLOR llama PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO con los parametros comerciales. No hace COMMIT (DA-20). |
| 5 | PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA | privado | RN-NEW-89 | 0 | PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION | Llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, '01', modulo, razon). Un mensaje es transaccion abortada. |
| 5 | PRC_DEVOLVER_PRIMAS_RUTINA | privado | RN-NEW-88 | 0 | PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION | Llama PKG_OPERACION.PRC_DEV_PRIMAS(solicitud, poliza, sucursal, compania, fecha, clase, ramo, valor, mensaje, usuario, novedad 09, amparo, modulo, razon, tarificacion externa). Un mensaje es transaccion abortada (DA-20.3). |
| 5 | PRC_ELIMINAR_FACTURA_NEGATIVA | privado | RN-NEW-79 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Si VERIFICAR_FACTURA_N devuelve 'S' llama BORRAR_LIQUIDACION_NEG para no cobrar a la poliza nueva. |
| 5 | PRC_ELIMINAR_VIGENTES | privado | RN-NEW-26, RN-NEW-59 | 0 | PRC_VERIFICAR_SIN_BASICO, PRC_ELIMINAR_VIGENTES_DETALLE, PRC_ELIMINAR_VIGENTES_VALORES, PRC_ELIMINAR_VIGENTES_SOLICITUD | VALIDA_RETIRO: si tras el retiro la solicitud quedo sin amparo basico borra todos los vigentes, hijos primero. Sin COMMIT interno (D-15). |
| 5 | PRC_ELIMINAR_VIGENTES_DETALLE | privado | RN-NEW-59 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Borra de la solicitud RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR y RSGOS_VGNTES_NVDDES. |
| 5 | PRC_ELIMINAR_VIGENTES_SOLICITUD | privado | RN-NEW-59 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Borra SLCTDES_VGNTES y RSGOS_VGNTES de la solicitud. |
| 5 | PRC_ELIMINAR_VIGENTES_VALORES | privado | RN-NEW-59 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Borra de la solicitud RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR y RSGOS_VGNTES_AMPRO. |
| 5 | PRC_GENERAR_LIQUIDACION_CESION | privado | RN-NEW-78 | 1 | PRC_ORDEN_PAGO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Con rango calculado genera la liquidacion con PRC_ORDEN_PAGO y deja SNA_ESTDO_PGO = '01'. |
| 5 | PRC_GRABAR_NOVEDAD | privado | RN-NEW-50, RN-NEW-51, RN-NEW-52 | 0 | PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO, PRC_GRABAR_NOVEDAD_CAMBIO_VALOR, PRC_GRABAR_NOVEDAD_UNICA | PRC_GRABA_NOVEDAD reimplementado: despacha segun la novedad del contexto a la grabacion por concepto o a la fila unica. |
| 5 | PRC_GRABAR_NOVEDAD_CAMBIO_VALOR | privado | RN-NEW-51 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Novedades 02, 04, 06 y 07: fila por concepto con RVL_VLOR distinto de NUEVO_VALOR (poliza actual) y, en 06, 02 y 07, fila adicional con la poliza destino (06) o actual y el valor segun la regla. |
| 5 | PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO | privado | RN-NEW-50 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Novedades 01 y 05: una fila en PD_NOVEDADES_SEGURO por concepto con NUEVO_VALOR > 0 (SEQ_NVDDES_SEGURO.NEXTVAL, estado 'A'). |
| 5 | PRC_GRABAR_NOVEDAD_UNICA | privado | RN-NEW-52 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Novedades 03, 09, 10, 15 y 17: una fila con concepto '01' y valor 0 (03, 15, 17) o el valor de la devolucion (09, 10). La 15 tambien graba (DA-14). |
| 5 | PRC_GUARDAR_IVA_CLAUSULA_PENAL | privado | RN-009 | 0 | PRC_TRATAR_EXCEPCION | Amparo 13 sin mensaje: PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(solicitud, amparo, P_CHK_IVA). |
| 5 | PRC_GUARDAR_RASTRO_CUOTA_INGRESO | privado | RN-NEW-44 | 3 | PRC_BUSCAR_CERTIFICADO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Concepto '02': borra NVDDES_CTA tipo '01' de la misma fecha, inserta el rastro (tipo = novedad enviada, puede ser '04'); con DUP_VAL_ON_INDEX actualiza NVC_FCHA_ACTLZCION y NVC_USRIO. |
| 5 | PRC_GUARDAR_RASTRO_CUOTA_RETIRO | privado | RN-NEW-61 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Borra NVDDES_CTA tipo '01' de la fecha e inserta el rastro con tipo '04'; con DUP_VAL_ON_INDEX actualiza buscando el tipo insertado '04' (DA-15). |
| 5 | PRC_INGRESAR_ADICIONALES_CESION | privado | RN-NEW-84 | 3 | PRC_LLAMAR_PRC_NOVEDADES, PRC_COPIAR_CUOTAS_AMPARO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Ingresa en la poliza destino los adicionales vigentes (excepto '02' y '03') con los ultimos valores historicos y su fecha de ingreso original (hogar: primer dia del periodo, no si esta siniestrada); PRC_NOVEDADES por valor y copia de cuotas. |
| 5 | PRC_INGRESAR_BASICO_CESION | privado | RN-NEW-80 | 0 | PRC_LLAMAR_PRC_NOVEDADES, PRC_CALCULAR_RETROACTIVIDAD_CESION, PRC_REGISTRAR_NOVEDAD_CESION_VALOR, PRC_REGISTRAR_RETROACTIVIDAD_CESION, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Ingreso del basico en la poliza destino: fecha de ingreso del riesgo con hora fija 01:09:00; certificados(...) del periodo; por concepto PRC_NOVEDADES de ingreso (tasa especial 'SI', valor anterior 0), calculo de retroactividad y registro de novedad de cesion. |
| 5 | PRC_INSERTAR_CERTIFICADO | privado | RN-NEW-41, RN-NEW-16 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Inserta en CRTFCDOS una fila copiada de PLZAS (30 dias, '1', 'I', '00', 100 y 100, primer a ultimo dia del periodo) y actualiza PLZAS.POL_NMRO_CRTFCDO. |
| 5 | PRC_INSERTAR_DIRECCION_RIESGO | privado | RN-NEW-90, RN-NEW-91, RN-NEW-46, RN-NEW-48 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | INSERT con lista de columnas en DIRECCIONES tipo 'R' con DI_USRIO = P_USUARIO y DI_FCHA_MDFCCION = SYSDATE. DUP_VAL_ON_INDEX lo trata el llamador. |
| 5 | PRC_INVOCAR_ACTUALIZAR_TASA | privado | RN-NEW-17 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | ACTUALIZAR_TASA(amparo, ramo, sucursal, compania, tasa, solicitud, clase, poliza, usuario, mensaje). Hace COMMIT o ROLLBACK interno (DA-20). Con mensaje, rechazo de la rutina. |
| 5 | PRC_INVOCAR_REINGRESO_SEGURO | privado | RN-NEW-30 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Ultima escritura del reingreso: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(amparo, solicitud, poliza, clase, ramo, compania, sucursal, destino, ciudad, novedad 05, modulo, usuario, periodo). Hace COMMIT interno si no hay mensaje (DA-20). Sin depuracion 'ENTRA INVOKE'. |
| 5 | PRC_LEVANTAR_SUSPENSION_CESION | privado | RN-NEW-76 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Levanta la suspension '21' (SSN_FCHA_LVNTE_SSPNSION = SYSDATE). |
| 5 | PRC_LLAMAR_PRC_NOVEDADES | privado | RN-NEW-42 | 0 | PRC_EVALUAR_MENSAJE_NOVEDADES, PRC_TRATAR_EXCEPCION | Llama PKG_OPERACION.PRC_NOVEDADES con los parametros preparados en el contexto (novedad, fecha con hora, valor anterior y nuevo, tasa especial, ENTRO) y evalua el mensaje. Una respuesta de error es transaccion abortada: PRC_NOVEDADES ya hizo ROLLBACK de la sesion (DA-20). |
| 5 | PRC_NOTIFICAR_AUMENTO_HOGAR | privado | RN-012 | 1 | PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Tras el aumento, si el valor asegurado vigente del hogar cambio frente al cargado agrega aviso. |
| 5 | PRC_OBTENER_NUMERACION_EXTRACTO | privado | RN-NEW-41 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Obtiene CER_SEQ.NEXTVAL y la numeracion de CNSCTVOS_EXTRCTOS; sin numeracion rechaza. |
| 5 | PRC_ORDEN_PAGO | privado | RN-NEW-78 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Reimplementa PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO a partir del codigo de la forma ('Se genera liquidacion por cesion de contrato para reactivar el pago'). Sentencias por confirmar al leer la forma (D-18). |
| 5 | PRC_PAUSAR_PAGO_SUSPENDIDO | privado | RN-NEW-77 | 1 | PRC_AGREGAR_AVISO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Con otra suspension deja SNA_ESTDO_PGO = '02' y agrega aviso de que no se activan pagos. |
| 5 | PRC_PERSISTIR_RETIRO_BASICO | privado | RN-NEW-54, RN-NEW-58 | 2 | PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_TRASLADAR_DEVOLUCIONES, PRC_TRATAR_EXCEPCION | Retiro del basico: recorre amparos del ramo en orden descendente y sus conceptos vigentes; PRC_NOVEDADES de retiro con nuevo valor 0 (PRC_VALIDA_MANUAL ya se ejecuto) y traslada devoluciones tras cada amparo. |
| 5 | PRC_PERSISTIR_VALORES_CAMBIO | privado | RN-NEW-69, RN-011 | 0 | PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_CORREGIR_LIQUIDACION_CANON | Por concepto con RVL_VLOR distinto de NUEVO_VALOR: PRC_NOVEDADES con novedad de aumento (no cambio, igual que la forma, D-12) y auditoria 'Pasa el porcentaje permitido' si hubo reestudio aceptado. |
| 5 | PRC_REACTIVAR_LIQUIDACIONES | privado | RN-NEW-78 | 1 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | UPDATE LQDCNES_DTLLE de '02' a '01' con LQT_FCHA_MDFCCION >= fecha de suspension. |
| 5 | PRC_REGISTRAR_INMUEBLE | privado | RN-NEW-71, RN-NEW-63 | 0 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Llama ADMSISA.INMUEBLE(solicitud, fecha con hora, ciudad, direccion, telefono, estrato, mensaje, usuario, amparo, ramo, poliza, clase, novedad 07 o 03, asegurado, area). Un mensaje es rechazo de la rutina. |
| 5 | PRC_REGISTRAR_NOVEDAD_CESION_VALOR | privado | RN-NEW-82 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | UPDATE de RSGOS_VGNTES_NVDDES sumando RETRO_NETA (tipo cesion, fecha 01/periodo 05:01:00); si no actualiza fila, INSERT. |
| 5 | PRC_REGISTRAR_RECHAZO | privado | RN-NEW-40 | 0 | PRC_BUSCAR_CERTIFICADO, PRC_SET_ERROR, PRC_AGREGAR_AVISO, PRC_TRATAR_EXCEPCION | Registra el rechazo con ADMSISA.INSERTA_RECHAZO(certificado, poliza, clase, ramo, rechazo, 0, '0', solicitud, usuario), creando el certificado si no existe. Solo con fecha desde SYSDATE menos 12 meses. Resultado: notificacion de rechazo registrado. |
| 5 | PRC_REGISTRAR_RETROACTIVIDAD_CESION | privado | RN-NEW-82 | 2 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | INSERT de la retroactividad tipo '12' (01/periodo 02:01:00) por RETRO_NETA menos RETRO_NETA_ANT (omite RETRO_NETA = 0 con concepto '01') y UPDATE de CRTFCDOS (prima neta, total, IVA). |
| 5 | PRC_RETIRAR_ADICIONALES_CAMBIO | privado | RN-NEW-70 | 2 | PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION | Cambio de inmueble: retira los adicionales del ramo (tipo 'A', sin tarificacion externa) por concepto vigente con PRC_NOVEDADES de retiro. |
| 5 | PRC_RETIRAR_ANEXO_HOGAR | privado | RN-026-CI | 2 | PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION | Cambio de inmueble: siempre retira el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto vigente. |
| 5 | PRC_RETIRAR_CUOTA_ADMIN | privado | RN-NEW-60 | 2 | PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_TRATAR_EXCEPCION | Amparo '01', concepto '02' vigente: PRC_NOVEDADES con novedad '04' y nuevo valor 0 (aumento a 0, igual que la forma, D-16). |
| 5 | PRC_SUSPENDER_PAGOS | privado | RN-NEW-57 | 0 | PRC_AGREGAR_AVISO, PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | Llama SUSPENSION_PAGOS_RETIRO(ramo, solicitud, amparo, mensaje, modulo, usuario). Mensaje que empieza por ' Ad' es advertencia (aviso, el retiro se mantiene); otro mensaje rechaza; sin COMMIT interno. |
| 5 | PRC_TRASLADAR_DEVOLUCIONES | privado | RN-NEW-58 | 3 | PRC_SET_ERROR, PRC_TRATAR_EXCEPCION | DEVOLUCION: si hay devolucion '09' del periodo en RSGOS_RCBOS_NVDAD copia las filas de RSGOS_VGNTES_NVDDES tipo '09' a NVDDES con el certificado y borra las de RSGOS_RCBOS_NVDAD. |
| 5 | PRC_UPSERT_DIRECCION_RIESGO | privado | RN-NEW-46, RN-NEW-48, RN-NEW-49 | 0 | PRC_INSERTAR_DIRECCION_RIESGO, PRC_ACTUALIZAR_DIRECCION_RIESGO | Ingreso con amparo '01' u '11': inserta la direccion 'R' si no existe; si existe y cambio la actualiza; ante DUP_VAL_ON_INDEX actualiza solo si cambio. |
| 6 | PRC_CARGAR_CONTEXTO_SOLICITUD | privado | RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-05, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09, RN-NEW-10, RN-NEW-11 | 0 | PRC_VALIDAR_ENTRADA_BASICA, PRC_VALIDAR_MODULO, PRC_CARGAR_SOLICITUD_ESTUDIO, PRC_BUSCAR_SOLICITUD_ASEGURADA, PRC_CARGAR_POLIZA, PRC_CARGAR_NOMBRE_POLIZA, PRC_CARGAR_DIRECCION_RIESGO, PRC_CARGAR_DOMINIOS_INMUEBLE, PRC_VALIDAR_DIRECCION_EXISTE, PRC_CARGAR_ARRENDATARIO, PRC_CARGAR_BANDERAS_SEGURO, PRC_CARGAR_CONVENIO, PRC_ASIGNAR_PERIODO, PRC_CARGAR_FECHA_INGRESO_CANON, PRC_CARGAR_FECHA_INGRESO_CUOTA, PRC_CARGAR_FECHAS_AUMENTO_RETIRO, PRC_CARGAR_NOVEDAD_JURIDICA | Valida entrada y modulo y carga en orden: solicitud (estudio, asegurada), poliza, nombre, direccion de riesgo y dominios, direccion requerida, arrendatario, banderas, convenio, periodo, fechas de ingreso, aumento y retiro. Se detiene en el primer error. |
| 6 | PRC_FINALIZAR_TRANSACCION | privado |  | 0 | FUN_HAY_ERROR, PRC_TRATAR_EXCEPCION | Con P_CONFIRMAR: COMMIT si el resultado no es error, ROLLBACK si lo es. Sin P_CONFIRMAR no hace COMMIT ni ROLLBACK. Un error de transaccion abortada ya implica ROLLBACK de la rutina. |
| 6 | PRC_ORQUESTAR_AUMENTO | privado | RN-012, RN-NEW-67 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_AMPARO_HOGAR, PRC_CARGAR_VALORES_VIGENTES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VALORES_AUMENTO, PRC_VALIDAR_VALOR_EDITABLE, PRC_VALIDAR_SINIESTRO_INDEMNIZACION, PRC_VALIDAR_MANUAL_AUMENTO, PRC_BUSCAR_CERTIFICADO, PRC_REGISTRAR_RECHAZO, PRC_AJUSTAR_SINIESTRO, PRC_AUMENTAR_VALORES, PRC_CERRAR_AUMENTO, PRC_AGREGAR_AVISO, PRC_SET_OK | Valida contexto, precondiciones, valores, valor editable, siniestro (modulo 3), validacion manual por concepto; sin cambios termina con aviso y sin escribir. Persiste: ajuste de siniestro (modulo 3), aumento por concepto, cierre con novedad 04. Exito: 'Aumento de Valor Asegurado Realizado.'. |
| 6 | PRC_ORQUESTAR_CAMBIO_INMUEBLE | privado | RN-NEW-71 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_AMPARO_BASICO, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VALORES_CAMBIO, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_ANEXO_HOGAR_CAMBIO, PRC_VALIDAR_MANUAL_CAMBIO, PRC_VALIDAR_MANUAL_ADICIONALES, PRC_BUSCAR_CERTIFICADO, PRC_REGISTRAR_RECHAZO, PRC_PERSISTIR_VALORES_CAMBIO, PRC_RETIRAR_ANEXO_HOGAR, PRC_RETIRAR_ADICIONALES_CAMBIO, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, amparo basico, valores, direccion nueva y campos (DRC), anexo de hogar, validacion manual y adicionales. Persiste: valores con PRC_NOVEDADES de aumento, retiro del anexo y adicionales, INMUEBLE novedad 07, novedad 07. Exito: 'Cambio de Inmueble Realizado.'. |
| 6 | PRC_ORQUESTAR_CESION | privado |  | 0 | PRC_VALIDAR_CESION, PRC_PERSISTIR_CESION, FUN_HAY_ERROR | Validar todo; si no hay error persistir. Exito: 'Cesion de Contrato Realizada.'. |
| 6 | PRC_ORQUESTAR_CONSULTA_SOLICITUD | privado | RN-NEW-03 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_POLIZA_NOVEDAD, PRC_SET_OK | Carga el contexto, valida poliza y arma T_SOLICITUD_INFO. No escribe; el certificado del periodo no se crea. |
| 6 | PRC_ORQUESTAR_CONSULTA_VALORES | privado | RN-NEW-12, RN-NEW-13, RN-NEW-14, RN-NEW-01, RN-NEW-15 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_CARGAR_AMPARO, PRC_CARGAR_AMPARO_HOGAR, PRC_CARGAR_VALORES_VIGENTES, PRC_ASIGNAR_CANON_CUOTA, PRC_CALCULAR_VALOR_PRIMA, PRC_CALCULAR_VALOR_CLAUSULA_PENAL, PRC_SET_OK | Carga contexto y amparo, valores vigentes, canon y cuota por defecto, valor calculado (PRC_VALOR_PRIMA o clausula penal) para amparos que no modifican valores y marca EDITABLE. |
| 6 | PRC_ORQUESTAR_DEVOLUCION | privado | RN-NEW-88 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_DATOS_DEVOLUCION, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_TASA_DEVOLUCION, PRC_VALIDAR_CP_RETIRADA, PRC_VALIDAR_CP_VALOR, PRC_VALIDAR_CP_ANTIGUEDAD, PRC_VALIDAR_CP_SINIESTROS, PRC_DEVOLVER_PRIMAS_RUTINA, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, datos de la devolucion, tasa y, con amparo 13, retirada, valor, antiguedad y siniestros. Persiste PRC_DEV_PRIMAS y grabar novedad 09. Exito: 'Devolucion de Primas Realizada.'. |
| 6 | PRC_ORQUESTAR_DEVOLUCION_POLIZA | privado | RN-NEW-89 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_POLIZA_DEVOLUCION, PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA, PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, poliza y datos de la devolucion; persiste PRC_DEV_PRIMAS_POLIZA y grabar novedad 10. Exito: 'Devolucion de Primas Realizada.'. |
| 6 | PRC_ORQUESTAR_DIRECCION | privado | RN-NEW-93, RN-NEW-91 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_ANEXO_HOGAR_DIRECCION, PRC_INSERTAR_DIRECCION_RIESGO, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, direccion requerida, inexistencia de 'R', campos (DIR) y hogar sin asistencia; persiste la direccion y la novedad 17. Exito: 'El ingreso de la direccion fue realizada.'. |
| 6 | PRC_ORQUESTAR_INGRESO | privado |  | 0 | PRC_VALIDAR_INGRESO, PRC_PERSISTIR_INGRESO, FUN_HAY_ERROR | Validar todo; si no hay error persistir. Mensaje de exito 'Amparo ingresado al Seguro.' o 'La solicitud fue ingresada con exito' (amparo 13). |
| 6 | PRC_ORQUESTAR_MODIFICACION | privado | RN-NEW-63, RN-NEW-31 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_SOLICITUD_ASEGURADA, PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_VALIDAR_TIPO_INMUEBLE, PRC_REGISTRAR_INMUEBLE, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, solicitud asegurada, direccion requerida y campos (DRC2); persiste INMUEBLE con novedad 03 y grabar novedad 03. Exito: 'La modificacion de datos ha sido realizada.'. |
| 6 | PRC_ORQUESTAR_REINGRESO | privado | RN-NEW-30, RN-NEW-29 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_REINGRESO, PRC_GRABAR_NOVEDAD, PRC_INVOCAR_REINGRESO_SEGURO, PRC_SET_OK | Valida contexto, precondiciones, valores y reingreso (amparo 13, 365 dias, retiro automatico). Persiste: primero grabar novedad 05; la ultima escritura es PRC_REINGRESO_SEGURO que confirma (DA-20). Exito: 'Reingreso al seguro realizado.'. |
| 6 | PRC_ORQUESTAR_RELIQUIDAR_TASA | privado | RN-NEW-17 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_CARGAR_AMPARO, PRC_VALIDAR_DATOS_TASA, PRC_INVOCAR_ACTUALIZAR_TASA, PRC_SET_OK | Valida contexto, amparo y datos; la llamada a ACTUALIZAR_TASA es la unica y ultima escritura. Exito: 'El riesgo ha sido reliquidado con la nueva tasa.'. |
| 6 | PRC_ORQUESTAR_RETIRO | privado | RN-NEW-53, RN-NEW-55, RN-NEW-56, RN-NEW-26 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_SINIESTRADA_RETIRO, PRC_VALIDAR_RETIRO_ADICIONAL, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_MANUAL_RETIRO, PRC_PERSISTIR_RETIRO_BASICO, PRC_LLAMAR_PRC_NOVEDADES, PRC_ELIMINAR_VIGENTES, PRC_CERRAR_RETIRO, PRC_SET_OK | Valida contexto, precondiciones, siniestrada, retiro de adicional y validacion manual del basico; persiste el retiro (basico recorre el ramo, adicional un amparo), cierra el retiro con suspension y novedad 02 y borra vigentes si quedo sin basico. Exito: 'Retiro del Seguro Realizado.' o 'Retiro del Amparo Realizado.'. |
| 6 | PRC_ORQUESTAR_RETIRO_CUOTA | privado | RN-NEW-60, RN-NEW-61 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_RETIRO_CUOTA, PRC_VALIDAR_MANUAL_CUOTA, PRC_RETIRAR_CUOTA_ADMIN, PRC_GUARDAR_RASTRO_CUOTA_RETIRO, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Valida contexto, precondiciones, amparo '01' con concepto '02' y validacion manual. Persiste retiro de cuota, rastro y novedad 15 (DA-14). Exito: 'Retiro del Seguro Realizado.'. |
| 6 | PRC_PERSISTIR_CESION | privado | RN-NEW-86 | 0 | PRC_ACTUALIZAR_CONTRATOS_CESION, PRC_COPIAR_LIMITES_CESION, PRC_ACTUALIZAR_DEUDAS_CESION, PRC_LEVANTAR_SUSPENSION_CESION, PRC_PAUSAR_PAGO_SUSPENDIDO, PRC_GENERAR_LIQUIDACION_CESION, PRC_REACTIVAR_LIQUIDACIONES, PRC_ACTUALIZAR_LIMITE_POLIZA, PRC_ELIMINAR_FACTURA_NEGATIVA, PRC_INGRESAR_BASICO_CESION, PRC_INGRESAR_ADICIONALES_CESION, PRC_ACTUALIZAR_ESTRATEGIA, PRC_ACTUALIZAR_POLIZA_SOLICITUD, PRC_GRABAR_NOVEDAD, PRC_AGREGAR_AVISO, PRC_SET_OK | Escribe: contratos, limites, deudas y suspension (siniestrada), pausa de pago o liquidacion, reactivacion, limite de poliza, factura negativa, ingreso del basico, adicionales, estrategia, poliza de la solicitud y novedad 06. Sin cobro (DA-09). |
| 6 | PRC_PERSISTIR_INGRESO | privado | RN-NEW-47, RN-NEW-43 | 0 | PRC_REGISTRAR_RECHAZO, PRC_BUSCAR_CERTIFICADO, PRC_LLAMAR_PRC_NOVEDADES, PRC_AUDITAR_NOVEDAD, PRC_GUARDAR_RASTRO_CUOTA_INGRESO, PRC_GUARDAR_IVA_CLAUSULA_PENAL, PRC_ACTUALIZAR_DESTINO_TIPO, PRC_UPSERT_DIRECCION_RIESGO, PRC_CREAR_DATOS_CONTRATO, PRC_GRABAR_NOVEDAD, PRC_SET_OK | Escribe: con rechazo a registrar solo registra el rechazo; si no certificado del periodo, PRC_NOVEDADES por concepto (omitiendo '02' en 0), auditoria con rechazo, rastro de cuota, IVA clausula penal, destino y tipo, direccion, datos de contrato y grabar novedad 01. |
| 6 | PRC_VALIDAR_CESION | privado | RN-NEW-83 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_CARGAR_NOVEDAD_JURIDICA, PRC_VALIDAR_POLIZA_DESTINO, PRC_VALIDAR_RETIRO_CESION, PRC_VALIDAR_MES_EXPEDICION, PRC_VALIDAR_TASA_IVA_CESION, PRC_VALIDAR_FECHA_INGRESO_CESION, PRC_VALIDAR_ADICIONALES_CESION, PRC_VALIDAR_ORDEN_SUSPENSION, PRC_CALCULAR_RANGO_LIQUIDACION, PRC_VALIDAR_LIMITES_DEUDAS, PRC_VALIDAR_TIPO_INMUEBLE, PRC_VALIDAR_METRAJE_AMPARO_11 | Validaciones de la cesion sin escribir: contexto, precondiciones, poliza destino, retiro, mes de expedicion, tasa e IVA, fecha de ingreso, adicionales, orden de suspension, rango de liquidacion, limites, tipo de inmueble y metraje. |
| 6 | PRC_VALIDAR_INGRESO | privado | RN-NEW-25, RN-NEW-36, RN-NEW-37 | 0 | PRC_CARGAR_CONTEXTO_SOLICITUD, PRC_VALIDAR_PRECONDICIONES_COMUNES, PRC_VALIDAR_VALORES_COMUNES, PRC_VALIDAR_VENTANA_INGRESO, PRC_VALIDAR_REINGRESO_RETIRADA, PRC_VALIDAR_AMPARO_YA_ASEGURADO, PRC_VALIDAR_CUOTA_ASEGURADA, PRC_VALIDAR_FECHAS_IGUALES, PRC_DETERMINAR_CUOTA_SOLA, PRC_DETECTAR_CAMBIO_DIRECCION, PRC_VALIDAR_CAMPOS_DIRECCION, PRC_CARGAR_PARAMETROS_COMERCIALES, PRC_CARGAR_CIUDAD_PRINCIPAL, PRC_VALIDAR_MANUAL_INGRESO | Validaciones del ingreso sin escribir: contexto, precondiciones, valores, ventana, retiro previo, amparo asegurado, cuota, fechas iguales, cuota sola, campos de direccion si vienen, parametros comerciales, ciudad principal, validacion manual. |
| 6 | PRC_VALIDAR_PRECONDICIONES_COMUNES | privado |  | 0 | PRC_CARGAR_AMPARO, PRC_VALIDAR_POLIZA_NOVEDAD, PRC_VALIDAR_CONVENIO_NOVEDAD, PRC_VALIDAR_AMPARO_NOVEDAD, PRC_VALIDAR_CLIENTE_RESTRINGIDO | Carga el amparo y aplica poliza, convenio, amparo y cliente restringido. |
| 6 | PRC_VALIDAR_VALORES_COMUNES | privado |  | 0 | PRC_VALIDAR_CONCEPTOS, PRC_ASIGNAR_VALOR_RYR, PRC_VALIDAR_FECHAS_NOVEDAD, PRC_VALIDAR_TIPO_INMUEBLE, PRC_VALIDAR_METRAJE_AMPARO_11 | Valida los conceptos enviados: existencia, valor RYR, fechas, tipo de inmueble y metraje. |
| 7 | PRC_AUMENTAR_VALOR | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_AUMENTO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Aumento de valor asegurado (novedad 04). |
| 7 | PRC_CAMBIAR_INMUEBLE | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CAMBIO_INMUEBLE, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Cambio de inmueble (novedad 07). |
| 7 | PRC_CEDER_CONTRATO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CESION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Cesion de contrato a otra poliza (novedad 06). |
| 7 | PRC_CONSULTAR_SOLICITUD | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CONSULTA_SOLICITUD, PRC_TRATAR_EXCEPCION | Consulta de la solicitud (DESPLEGAR_DATOS). No escribe ni hace COMMIT. Nunca propaga excepciones. |
| 7 | PRC_CONSULTAR_VALORES_AMPARO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_CONSULTA_VALORES, PRC_TRATAR_EXCEPCION | Valores de un amparo (bloque RAV). No escribe. |
| 7 | PRC_DEVOLVER_PRIMAS | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DEVOLUCION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Devolucion de primas de un amparo (novedad 09). |
| 7 | PRC_DEVOLVER_PRIMAS_POLIZA | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DEVOLUCION_POLIZA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Devolucion de primas por poliza (novedad 10). |
| 7 | PRC_INGRESAR_DIRECCION_RIESGO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_DIRECCION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Ingreso de la direccion de riesgo (novedad 17). |
| 7 | PRC_INGRESAR_SEGURO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_INGRESO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error. |
| 7 | PRC_MODIFICAR_DATOS | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_MODIFICACION, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Modificacion de datos del inmueble (novedad 03). |
| 7 | PRC_REINGRESAR_SEGURO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_REINGRESO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Reingreso al seguro (novedad 05). Operacion con COMMIT interno de PRC_REINGRESO_SEGURO: P_CONFIRMAR se ignora y el resultado indica que quedo confirmada (DA-20). |
| 7 | PRC_RELIQUIDAR_TASA | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RELIQUIDAR_TASA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Reliquidacion con nueva tasa. Operacion con COMMIT o ROLLBACK interno de ACTUALIZAR_TASA: P_CONFIRMAR se ignora (DA-20). |
| 7 | PRC_RETIRAR_CUOTA | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RETIRO_CUOTA, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Retiro de la cuota de administracion (novedad 15). |
| 7 | PRC_RETIRAR_SEGURO | publico |  | 0 | PRC_INICIAR_CONTEXTO, PRC_ORQUESTAR_RETIRO, PRC_FINALIZAR_TRANSACCION, PRC_TRATAR_EXCEPCION | Retiro del seguro o de un amparo adicional (novedad 02). |

## Decisiones abiertas (resolver en el Gate 2)

| id | pregunta | propuesta | reglas |
|---|---|---|---|
| D-01 | RN-NEW-08 (poliza de otra sucursal): la forma solo informa. Sin la poliza no se pueden derivar sucursal y compania. | Rechazar con C_ERR_POLIZA_NO_ENCONTRADA. Igual para los mensajes de TRAER_FECHA 'No se encuentra la poliza' y 'Error al consultar la poliza' (RN-NEW-16), que en la forma no cortan el flujo. | RN-NEW-08, RN-NEW-16 |
| D-02 | RN-NEW-16: TRAER_FECHA crea el certificado (INSERTAR_CERTIFICADO) durante la consulta de fecha, y las consultas no escriben. | El calculo de la fecha solo marca ctx.CREAR_CERTIFICADO; el certificado se crea en la fase de persistencia de las operaciones que escriben. | RN-NEW-16 |
| D-03 | RN-001 deja 04, 10, 15 y 17 sin tocar, pero RN-NEW-28 exige modulo '2' para 15, 17, 03, 06, 07, 05, 02 y 01. Con modulo '3' quedarian solo 04 y 10. | Aplicar ambas: modulo '3' solo puede aumentar (04) y devolver por poliza (10). | RN-001, RN-NEW-28 |
| D-04 | RN-002 es inalcanzable en la forma (la consulta filtra tipo 'C'). | Replicarla igual (costo nulo). | RN-002 |
| D-05 | RN-014: el catalogo dice exigir amparo '01' en reingreso pero el codigo solo rechaza 02 y 03. | Gana el codigo: solo se rechazan 02 y 03. | RN-014 |
| D-06 | RN-NEW-55: 'el amparo no se encuentra asegurado' solo informa en la forma. | Mantenerlo como notificacion (C_NTF_AMPARO_NO_ASEGURADO) y dejar que PRC_NOVEDADES decida; evaluar si debe rechazar. | RN-NEW-55 |
| D-07 | RN-NEW-08, RN-NEW-04, RN-NEW-07: GLOBAL.INQUILINO (arrendatario con novedad 01) no existe fuera de la pantalla. | Tomar la identificacion de ARRNDTRIOS (RN-NEW-04) en lugar de GLOBAL.INQUILINO. | RN-NEW-04, RN-NEW-07 |
| D-08 | RN-006 compara cada fecha con la del registro anterior (no con la primera). | Exigir que todas las fechas de conceptos con NUEVO_VALOR > 0 sean iguales entre si. | RN-006 |
| D-09 | RN-NEW-19 solo consulta por destino y no usa el tipo de inmueble. | Replicar la consulta por destino tal cual. | RN-NEW-19 |
| D-10 | RN-NEW-39/40: la forma pregunta Si/No; el diseno usa P_CONFIRMA_CONTINUAR, P_CONFIRMA_CONTINUAR_2 y P_RECHAZAR_NOVEDAD. | Confirmar con el equipo de la API que estos tres campos reemplazan las alertas, y que P_RECHAZAR_NOVEDAD = 'S' registra el rechazo y devuelve la notificacion C_NTF_RECHAZO_REGISTRADO sin ejecutar la novedad. | RN-NEW-39, RN-NEW-40, RN-NEW-65, RN-NEW-69, RN-NEW-70 |
| D-11 | RN-NEW-43 y RN-NEW-68 auditan con GLOBAL.NOVEDAD_INGRESO tambien en aumento, y RN-NEW-69 con NOVEDAD_AUMENTO en cambio de inmueble. | Auditar con la novedad real de la operacion (01, 04, 07). Es un cambio de una constante si el equipo prefiere conservar el comportamiento de la forma. | RN-NEW-43, RN-NEW-68, RN-NEW-69 |
| D-12 | RN-NEW-69: en cambio de inmueble la forma ejecuta PRC_NOVEDADES con novedad de aumento (04), no con la de cambio (07). | Replicar (novedad 04 hacia PRC_NOVEDADES) porque el efecto depende de esa rutina; la novedad grabada en PD_NOVEDADES_SEGURO sigue siendo 07. | RN-NEW-69 |
| D-13 | RN-NEW-57: con mensaje ' Ad' la forma hace COMMIT y luego levanta error. | Tratarlo como notificacion C_NTF_SUSPENSION_ADVERTENCIA con el retiro conservado y la confirmacion segun P_CONFIRMAR. | RN-NEW-57 |
| D-14 | RN-NEW-59 (VALIDA_RETIRO) y otras rutinas de la forma hacen COMMIT intermedio. | Sin COMMIT en procedimientos privados; un solo COMMIT al final segun P_CONFIRMAR. | RN-NEW-59, RN-NEW-56 |
| D-15 | RN-NEW-60: el retiro de cuota se ejecuta como aumento a 0 (GLOBAL.NOVEDAD_RETIRO := '04'); el aviso de siniestro usa AMPARO sin asignar. | Replicar novedad '04' hacia PRC_NOVEDADES y usar el amparo '01' en el aviso. | RN-NEW-60 |
| D-16 | Objetos de base sin verificar su existencia (DA-19 no los cubre): PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA, PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL, PKG_OPERACION.PRC_LIQUIDACION, PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP, INSERTAR_REGISTRO, certificados, PKG_SINIESTROS.FUN_FECHA_PAGO. | Verificar en el esquema ADMSISA antes de generar el codigo; si alguno no existe, reimplementarlo desde la forma. | RN-NEW-13, RN-NEW-14, RN-NEW-66, RN-NEW-76, RN-NEW-78, RN-NEW-80, RN-NEW-81 |
| D-17 | Unidades de la forma reimplementadas como privadas: TRAER_FECHA, BUSCAR_PERIODO, PRC_GRABA_NOVEDAD, PRC_VALIDA_ORDEN, CESION_CON, INGRESA_CUOTAS_AMPARO, DEVOLUCION, VALIDA_RETIRO, SUSPENSION y PK_LIQUIDACION_ORDEN_PAGO. | El generador lee su codigo en la forma. PRC_ORDEN_PAGO declara 3 sentencias por estimacion; si tiene mas, dividirlo antes de generar. | RN-NEW-78, RN-NEW-16, RN-NEW-58 |
| D-18 | Las constantes C_CNF_* (ramo, clase, NIT bloqueado, porcentaje 40, limite 200000, parametros de PRMTROS, horas fijas, valores del certificado) estan escritas en la especificacion. | Leerlas de una tabla de parametros en una iteracion posterior; hoy el unico lugar es la especificacion. | RN-004, RN-011, RN-NEW-87, RN-NEW-41, RN-NEW-80 |
| D-19 | DA-14 y DA-25: PD_NOVEDADES_SEGURO recibira filas de la novedad 15 y del retiro total de un adicional. | Confirmar con los consumidores de esa tabla (sincronizacion con sistemas externos). | RN-NEW-52, RN-NEW-56 |
| D-20 | Triggers (DA-21): TRG_ACTUALIZA_ESTADO, TRG_CLASIFICACION_SINIESTRO, TRG_PLZAS_FAC y TR_AUD_ACTLZCION guardan USER como usuario de auditoria. | Riesgo aceptado en DA-21: el usuario sera el tecnico del servicio. El diseno no duplica la logica de los triggers. |  |
| D-21 | RN-NEW-67 oculta cualquier error como falta de permiso para aumentos desde indemnizaciones. | Mantener el mensaje (C_ERR_AUMENTO_INDEMNIZACION) y registrar el error real solo en el log. | RN-NEW-67 |
| D-22 | RN-013 ejecuta PR_CORREGIR_LIQUIDACION antes de buscar el siniestro; es una escritura dentro de la validacion. | Buscar y validar el siniestro sin escribir y ejecutar PR_CORREGIR_LIQUIDACION en la persistencia (PRC_AJUSTAR_SINIESTRO). Confirmar que la correccion no cambia el resultado de la busqueda. | RN-013 |
| D-23 | RN-NEW-46 y RN-NEW-48 consultan la ciudad principal (PRMTROS, SCRSL) y no usan el resultado. | Conservar solo la verificacion de PRMTROS que puede rechazar; omitir la consulta de SCRSL. | RN-NEW-46, RN-NEW-48 |
| D-24 | RN-022 tambien actualiza destino, tipo y direccion en la cesion cuando GLOBAL.DIRECCION != SES_DRCCION, pero la cesion no recibe esos datos. | Omitir esas tres actualizaciones; solo se aplica el cambio de estrategia '3' a '5'. | RN-022 |
| D-25 | RN-NEW-83 (COBRO) y la instruccion break de RN-NEW-78 no se trasladan (DA-09). | Omitir ambas; RN-NEW-83 queda documentada en PRC_VALIDAR_TASA_IVA_CESION. | RN-NEW-83, RN-NEW-78 |
| D-26 | RN-NEW-42/54/60: el mensaje de la rutina que contiene 'restringido' es informativo. | Se devuelve como aviso C_NTF_MENSAJE_RESTRINGIDO y la operacion continua. | RN-NEW-42 |
| D-27 | RN-NEW-92 tiene confianza baja: la forma no tiene trigger de UPDATE de direcciones. | Usar el UPDATE solo desde PRC_UPSERT_DIRECCION_RIESGO cuando la direccion 'R' existe y cambio (ingreso). | RN-NEW-92 |

