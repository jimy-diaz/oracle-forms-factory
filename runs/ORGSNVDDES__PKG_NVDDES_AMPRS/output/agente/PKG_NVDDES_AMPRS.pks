CREATE OR REPLACE PACKAGE ADMSISA.PKG_NVDDES_AMPRS AS
  /*
    Paquete: PKG_NVDDES_AMPRS
    Proposito: operaciones de novedades de seguro de arrendamiento (ingreso, retiro, modificacion de datos,
               aumento, reingreso, cesion, cambio de inmueble, devolucion de primas, retiro de cuota,
               direccion de riesgo y reliquidacion de tasa) y consultas de la solicitud.
    Origen: forma ORGSNVDDES.
    Contrato: la capa publica nunca propaga excepciones; todo resultado se informa en T_RESULTADO.
    Transaccion: las operaciones de escritura reciben P_CONFIRMAR (defecto TRUE). PRC_REINGRESAR_SEGURO y
                 PRC_RELIQUIDAR_TASA ignoran P_CONFIRMAR porque las rutinas que invocan confirman por su cuenta (DA-20).
  */

  ---------------------------------------------------------------------------
  -- Configuracion de negocio (C_CNF_*): unico lugar donde se escribe cada valor
  ---------------------------------------------------------------------------
  C_CNF_RAMO                     CONSTANT VARCHAR2(2)   := '12';          -- Ramo (P_CODIGO_RAMO de la forma)
  C_CNF_CLASE_POLIZA             CONSTANT VARCHAR2(2)   := '00';          -- Clase de poliza (P_CODIGO_CLASE)
  C_CNF_NIT_BLOQUEADO            CONSTANT NUMBER        := 860005412;     -- NIT sin novedades (RN-004)
  C_CNF_PORC_AUMENTO_CANON       CONSTANT NUMBER        := 40;            -- Porcentaje maximo de aumento del canon sin reestudio (RN-011)
  C_CNF_LIMITE_DEVOLUCION        CONSTANT NUMBER        := 200000;        -- Devolucion que exige confirmacion (RN-NEW-87)
  C_CNF_MESES_VENTANA            CONSTANT PLS_INTEGER   := 12;            -- Meses hacia atras permitidos para la novedad (RN-038, RN-NEW-36)
  C_CNF_DIAS_REINGRESO           CONSTANT PLS_INTEGER   := 365;           -- Dias maximos entre retiro y reingreso (RN-NEW-29)
  C_CNF_MESES_DEV_CP             CONSTANT PLS_INTEGER   := 12;            -- Meses tras el ingreso del amparo 13 sin devolucion (RN-029)
  C_CNF_DEVOLUCION_MINIMA_CP     CONSTANT NUMBER        := 1;             -- Devolucion minima amparo 13 (RN-027)
  C_CNF_AREA_MINIMA              CONSTANT NUMBER        := 1;             -- Area minima en m2 (RN-041-*)
  C_CNF_AREA_MAXIMA              CONSTANT NUMBER        := 400;           -- Area maxima en m2 (RN-041-*)
  C_CNF_ESTRATO_MINIMO           CONSTANT NUMBER        := 1;             -- Estrato minimo (RN-040-*)
  C_CNF_ESTRATO_MAXIMO           CONSTANT NUMBER        := 7;             -- Estrato maximo (RN-040-*)
  C_CNF_TIPO_RIESGO_GARANTIA     CONSTANT VARCHAR2(3)   := 'CUM';         -- Tipo de riesgo Garantia 820 (RN-003)
  C_CNF_MODULO_OPERACION         CONSTANT VARCHAR2(1)   := '2';           -- Modulo Operacion
  C_CNF_MODULO_INDEMNIZACION     CONSTANT VARCHAR2(1)   := '3';           -- Modulo Indemnizacion
  C_CNF_AMPARO_BASICO            CONSTANT VARCHAR2(2)   := '01';          -- Amparo basico (canon)
  C_CNF_AMPARO_SIN_NOVEDAD_1     CONSTANT VARCHAR2(2)   := '02';          -- Amparo sin novedades (RN-NEW-24)
  C_CNF_AMPARO_SIN_NOVEDAD_2     CONSTANT VARCHAR2(2)   := '03';          -- Amparo sin novedades (RN-NEW-24)
  C_CNF_AMPARO_DANOS             CONSTANT VARCHAR2(2)   := '05';          -- Danos y faltantes (RN-NEW-55)
  C_CNF_AMPARO_INTEGRAL          CONSTANT VARCHAR2(2)   := '08';          -- Amparo integral (RN-NEW-21)
  C_CNF_AMPARO_METRAJE           CONSTANT VARCHAR2(2)   := '11';          -- Amparo con metraje obligatorio (RN-NEW-20)
  C_CNF_AMPARO_CLAUSULA_PENAL    CONSTANT VARCHAR2(2)   := '13';          -- Clausula penal
  C_CNF_CONCEPTO_CANON           CONSTANT VARCHAR2(2)   := '01';          -- Concepto canon
  C_CNF_CONCEPTO_CUOTA           CONSTANT VARCHAR2(2)   := '02';          -- Concepto cuota de administracion
  C_CNF_CONCEPTO_RYR             CONSTANT VARCHAR2(2)   := '04';          -- Concepto que toma el valor RYR (RN-NEW-33)
  C_CNF_CONCEPTO_RYR_ORIGEN      CONSTANT VARCHAR2(2)   := '03';          -- Concepto origen del valor RYR (RN-NEW-34)
  C_CNF_CONCEPTO_NOVEDAD_UNICA   CONSTANT VARCHAR2(2)   := '01';          -- Concepto de la novedad unica (RN-NEW-52)
  C_CNF_CONCEPTO_ANEXO_HOGAR     CONSTANT VARCHAR2(2)   := '26';          -- Concepto de validacion del anexo de hogar (RN-026-CI)
  C_CNF_ESTADO_VIGENTE           CONSTANT VARCHAR2(1)   := 'V';           -- Estado vigente de poliza o amparo
  C_CNF_TIPO_POLIZA_COLECTIVA    CONSTANT VARCHAR2(1)   := 'C';           -- Tipo de poliza colectiva (RN-NEW-08, RN-022)
  C_CNF_ESTADO_NOVEDAD           CONSTANT VARCHAR2(1)   := 'A';           -- Estado de la novedad en PD_NOVEDADES_SEGURO (RN-NEW-50)
  C_CNF_RECHAZO_FECHA_ANTERIOR   CONSTANT PLS_INTEGER   := 5;             -- Rechazo por fecha anterior al ingreso (RN-NEW-65)
  C_CNF_RECHAZO_YA_ASEGURADO     CONSTANT PLS_INTEGER   := 21;            -- Rechazo forzado en ingreso (RN-NEW-37)
  C_CNF_RECHAZO_HOGAR_IGNORADO   CONSTANT PLS_INTEGER   := 73;            -- Rechazo ignorado en cesion del hogar (RN-NEW-84)
  C_CNF_RECHAZO_CP_1             CONSTANT PLS_INTEGER   := 108;           -- Rechazo clausula penal con doble confirmacion (RN-NEW-39)
  C_CNF_RECHAZO_CP_2             CONSTANT PLS_INTEGER   := 109;           -- Rechazo clausula penal con doble confirmacion (RN-NEW-39)
  C_CNF_SUSPENSION_RETIRO        CONSTANT VARCHAR2(2)   := '21';          -- Codigo de suspension por retiro (RN-NEW-77, RN-NEW-76)
  C_CNF_PARAM_IVA_CODIGO         CONSTANT VARCHAR2(1)   := '4';           -- PRMTROS.PAR_CDGO del IVA (RN-NEW-81)
  C_CNF_PARAM_IVA_MODULO         CONSTANT VARCHAR2(1)   := '6';           -- PRMTROS.PAR_MDLO del IVA (RN-NEW-81)
  C_CNF_PARAM_IVA_VALOR1         CONSTANT VARCHAR2(2)   := '01';          -- PRMTROS.PAR_VLOR1 del IVA (RN-NEW-81)
  C_CNF_PARAM_CIUDAD_CODIGO      CONSTANT VARCHAR2(1)   := '3';           -- PRMTROS.PAR_CDGO ciudad principal (RN-NEW-46)
  C_CNF_PARAM_CIUDAD_MODULO      CONSTANT VARCHAR2(1)   := '6';           -- PRMTROS.PAR_MDLO ciudad principal (RN-NEW-46)
  C_CNF_PARAM_COMERCIAL_CODIGO   CONSTANT VARCHAR2(1)   := '2';           -- PRMTROS.PAR_CDGO y PAR_MDLO de parametros comerciales (RN-008)
  C_CNF_TIPO_AUMENTO_DEFECTO     CONSTANT NUMBER        := 7;             -- Tipo de aumento por defecto (RN-008)
  C_CNF_PORCENTAJE_DEFECTO       CONSTANT NUMBER        := 20;            -- Porcentaje por defecto (RN-008)
  C_CNF_IVA_COMERCIAL_DEFECTO    CONSTANT VARCHAR2(1)   := 'S';           -- IVA comercial por defecto (RN-008)
  C_CNF_CERT_DIAS                CONSTANT PLS_INTEGER   := 30;            -- Dias del certificado nuevo (RN-NEW-41)
  C_CNF_CERT_PORC                CONSTANT NUMBER        := 100;           -- Porcentajes del certificado nuevo (RN-NEW-41)
  C_CNF_HORA_INGRESO_CESION      CONSTANT VARCHAR2(8)   := '01:09:00';    -- Hora fija del ingreso en cesion (RN-NEW-80)
  C_CNF_HORA_NOVEDAD_CESION      CONSTANT VARCHAR2(8)   := '05:01:00';    -- Hora de la novedad de cesion (RN-NEW-82)
  C_CNF_HORA_RETROACTIVIDAD      CONSTANT VARCHAR2(8)   := '02:01:00';    -- Hora de la retroactividad (RN-NEW-82)
  C_CNF_TIPO_NVD_CUOTA           CONSTANT VARCHAR2(2)   := '11';          -- Tipo de novedad de cuota (RN-028, RN-NEW-85)
  C_CNF_TIPO_NVD_RETRO           CONSTANT VARCHAR2(2)   := '12';          -- Tipo de novedad de retroactividad (RN-NEW-82)

  ---------------------------------------------------------------------------
  -- Tipos de novedad
  ---------------------------------------------------------------------------
  C_NOV_INGRESO                  CONSTANT VARCHAR2(2)   := '01';          -- Novedad ingreso
  C_NOV_RETIRO                   CONSTANT VARCHAR2(2)   := '02';          -- Novedad retiro
  C_NOV_MODIFICACION             CONSTANT VARCHAR2(2)   := '03';          -- Novedad modificacion de datos
  C_NOV_AUMENTO                  CONSTANT VARCHAR2(2)   := '04';          -- Novedad aumento
  C_NOV_REINGRESO                CONSTANT VARCHAR2(2)   := '05';          -- Novedad reingreso
  C_NOV_CESION                   CONSTANT VARCHAR2(2)   := '06';          -- Novedad cesion
  C_NOV_CAMBIO_INMUEBLE          CONSTANT VARCHAR2(2)   := '07';          -- Novedad cambio de inmueble
  C_NOV_DEVOLUCION               CONSTANT VARCHAR2(2)   := '09';          -- Novedad devolucion de primas
  C_NOV_DEVOLUCION_POLIZA        CONSTANT VARCHAR2(2)   := '10';          -- Novedad devolucion por poliza
  C_NOV_RETIRO_CUOTA             CONSTANT VARCHAR2(2)   := '15';          -- Novedad retiro de cuota
  C_NOV_DIRECCION                CONSTANT VARCHAR2(2)   := '17';          -- Novedad ingreso de direccion de riesgo

  ---------------------------------------------------------------------------
  -- Codigos de resultado
  ---------------------------------------------------------------------------
  C_OK                                  CONSTANT PLS_INTEGER := 0;     -- OK, HTTP 200: Operacion exitosa

  -- VALIDACION (400 / 422)
  C_ERR_SOLICITUD_NULA                  CONSTANT PLS_INTEGER := 1001;  -- HTTP 400: Digite el numero de la solicitud
  C_ERR_NOVEDAD_NULA                    CONSTANT PLS_INTEGER := 1002;  -- HTTP 400: Ingrese la novedad que desea realizar
  C_ERR_NOVEDAD_DESCONOCIDA             CONSTANT PLS_INTEGER := 1003;  -- HTTP 400: No ha escogido el tipo de novedad que desea realizar
  C_ERR_MODULO_NO_PERMITIDO             CONSTANT PLS_INTEGER := 1004;  -- HTTP 422: Operacion no permitida desde el modulo indicado
  C_ERR_ENTRADA_INVALIDA                CONSTANT PLS_INTEGER := 1005;  -- HTTP 400: Campo de entrada obligatorio ausente o con tipo o rango invalido
  C_ERR_FECHA_NOVEDAD_NULA              CONSTANT PLS_INTEGER := 1010;  -- HTTP 400: Ingrese la fecha de la novedad
  C_ERR_FECHA_MENOR_INGRESO_CANON       CONSTANT PLS_INTEGER := 1011;  -- HTTP 400: La fecha de la novedad no puede ser menor a la del canon
  C_ERR_FECHA_MENOR_ANCLA_CANON         CONSTANT PLS_INTEGER := 1012;  -- HTTP 400: La fecha de la novedad no debe ser menor a la del canon (ancla o periodo)
  C_ERR_DIA_FECHA_NOVEDAD               CONSTANT PLS_INTEGER := 1013;  -- HTTP 400: El dia de la fecha de la novedad debe ser 01
  C_ERR_ANIO_FECHA_MENOR                CONSTANT PLS_INTEGER := 1014;  -- HTTP 400: La fecha de la novedad es menor a la permitida para el periodo
  C_ERR_PERIODO_FECHA_MAYOR             CONSTANT PLS_INTEGER := 1015;  -- HTTP 400: La fecha de la novedad es mayor a la permitida para el periodo
  C_ERR_FECHA_MENOR_12_MESES            CONSTANT PLS_INTEGER := 1016;  -- HTTP 400: La fecha de la novedad no puede ser menor a doce meses (incluye amparo y concepto)
  C_ERR_FECHA_DIFERENTE_PERIODO         CONSTANT PLS_INTEGER := 1017;  -- HTTP 400: La fecha de novedad de la cuota no puede ser diferente al primer dia del periodo
  C_ERR_FECHAS_DIFERENTES               CONSTANT PLS_INTEGER := 1018;  -- HTTP 400: Las fechas de las novedades no pueden ser diferentes
  C_ERR_ESTRATO_INVALIDO                CONSTANT PLS_INTEGER := 1019;  -- HTTP 400: El codigo del estrato no esta dentro de los valores definidos
  C_ERR_AREA_INVALIDA                   CONSTANT PLS_INTEGER := 1020;  -- HTTP 400: El area debe estar entre 1 y 400 m2
  C_ERR_DIRECCION_ESTANDAR              CONSTANT PLS_INTEGER := 1021;  -- HTTP 400: La direccion no pudo estandarizarse (mensaje de PRC_VALIDAR_DIRECCION en el complemento)
  C_ERR_CIUDAD_SIN_COBERTURA            CONSTANT PLS_INTEGER := 1022;  -- HTTP 422: Inmueble ubicado fuera de las zonas de cobertura
  C_ERR_CIUDAD_NO_ENCONTRADA            CONSTANT PLS_INTEGER := 1023;  -- HTTP 400: No se encontro la ciudad asociada a la direccion
  C_ERR_VALOR_CERO                      CONSTANT PLS_INTEGER := 1024;  -- HTTP 400: El valor asegurado no puede ser cero
  C_ERR_AUMENTO_A_CERO                  CONSTANT PLS_INTEGER := 1025;  -- HTTP 400: No puede hacer aumento bajando el valor asegurado a 0
  C_ERR_VALOR_NO_MODIFICABLE            CONSTANT PLS_INTEGER := 1026;  -- HTTP 422: El amparo no permite modificar el valor asegurado
  C_ERR_METRAJE_REQUERIDO               CONSTANT PLS_INTEGER := 1027;  -- HTTP 400: El ingreso de este amparo debe contener un metraje
  C_ERR_TIPO_INMUEBLE_DESTINO           CONSTANT PLS_INTEGER := 1028;  -- HTTP 422: El tipo de inmueble no pertenece al destino del inmueble
  C_ERR_DIRECCION_NUEVA_NULA            CONSTANT PLS_INTEGER := 1029;  -- HTTP 400: Debe digitar la direccion del nuevo inmueble
  C_ERR_DIRECCION_RIESGO_NULA           CONSTANT PLS_INTEGER := 1030;  -- HTTP 400: Debe digitar la direccion y la ciudad del riesgo
  C_ERR_DIRECCION_RIESGO_REQUERIDA      CONSTANT PLS_INTEGER := 1031;  -- HTTP 422: Debe hacer el ingreso de la direccion de riesgo
  C_ERR_POLIZA_DESTINO_NULA             CONSTANT PLS_INTEGER := 1032;  -- HTTP 400: Debe digitar la poliza a la cual se desea pasar el inmueble
  C_ERR_POLIZA_DESTINO_IGUAL            CONSTANT PLS_INTEGER := 1033;  -- HTTP 422: No puede realizar la cesion a la misma poliza
  C_ERR_POLIZA_DEVOLUCION_NULA          CONSTANT PLS_INTEGER := 1034;  -- HTTP 400: Por favor ingrese la poliza
  C_ERR_VALOR_DEVOLUCION_NULO           CONSTANT PLS_INTEGER := 1035;  -- HTTP 400: Debe digitar el valor de la devolucion
  C_ERR_RAZON_DEVOLUCION_NULA           CONSTANT PLS_INTEGER := 1036;  -- HTTP 400: No ha incluido la razon de la devolucion de la prima
  C_ERR_DEVOLUCION_MENOR_PESO           CONSTANT PLS_INTEGER := 1037;  -- HTTP 422: La devolucion es menor a 1 peso
  C_ERR_DEVOLUCION_SUPERA_PRIMA         CONSTANT PLS_INTEGER := 1038;  -- HTTP 422: La devolucion supera el valor de la prima
  C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA   CONSTANT PLS_INTEGER := 1039;  -- HTTP 422: La devolucion supera el valor permitido y no fue confirmada
  C_ERR_AMPARO_TASA_NULO                CONSTANT PLS_INTEGER := 1040;  -- HTTP 400: El codigo del amparo o la tasa es nulo

  -- NO_ENCONTRADO (404)
  C_ERR_SOLICITUD_NO_EXISTE             CONSTANT PLS_INTEGER := 1101;  -- HTTP 404: La solicitud digitada no existe
  C_ERR_POLIZA_NO_ENCONTRADA            CONSTANT PLS_INTEGER := 1102;  -- HTTP 404: La poliza de la solicitud no se encuentra o pertenece a otra sucursal
  C_ERR_POLIZA_DESTINO_NO_EXISTE        CONSTANT PLS_INTEGER := 1103;  -- HTTP 404: La poliza digitada no existe
  C_ERR_CONCEPTO_NO_EXISTE              CONSTANT PLS_INTEGER := 1104;  -- HTTP 404: El concepto ingresado no se encuentra creado
  C_ERR_POLIZA_DEVOLUCION_NO_EXISTE     CONSTANT PLS_INTEGER := 1105;  -- HTTP 404: La poliza de la devolucion no existe para la sucursal y compania
  C_ERR_RETIRO_NO_REGISTRADO            CONSTANT PLS_INTEGER := 1106;  -- HTTP 404: El retiro de la solicitud en la poliza actual no esta registrado
  C_ERR_SINIESTRO_NO_ENCONTRADO         CONSTANT PLS_INTEGER := 1107;  -- HTTP 404: No se encontro el siniestro asociado a la solicitud
  C_ERR_RIESGO_NO_ASEGURADO_AMPARO      CONSTANT PLS_INTEGER := 1108;  -- HTTP 404: El riesgo no esta asegurado por este amparo
  C_ERR_CODIGO_RECHAZO_NO_EXISTE        CONSTANT PLS_INTEGER := 1109;  -- HTTP 404: El codigo de rechazo arrojado no existe
  C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA  CONSTANT PLS_INTEGER := 1110;  -- HTTP 404: No se encuentra la fecha de ingreso de la solicitud al riesgo
  C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA  CONSTANT PLS_INTEGER := 1111;  -- HTTP 404: No se encontro fecha de ingreso del amparo
  C_ERR_CERTIFICADO_NO_ENCONTRADO       CONSTANT PLS_INTEGER := 1112;  -- HTTP 404: No se pudo encontrar el certificado de la poliza
  C_ERR_IVA_NO_ENCONTRADO               CONSTANT PLS_INTEGER := 1113;  -- HTTP 404: Error en la busqueda del IVA
  C_ERR_TASA_AMPARO_NO_ENCONTRADA       CONSTANT PLS_INTEGER := 1114;  -- HTTP 404: Error en la tasa del amparo
  C_ERR_LIMITE_PAGOS_NO_EXISTE          CONSTANT PLS_INTEGER := 1115;  -- HTTP 404: No existe limite de pagos para la solicitud y fecha de mora
  C_ERR_NUMERACION_EXTRACTOS            CONSTANT PLS_INTEGER := 1116;  -- HTTP 404: No existe numeracion para los extractos
  C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA  CONSTANT PLS_INTEGER := 1117;  -- HTTP 404: No se encontro el parametro de ciudad principal
  C_ERR_AMPARO_NO_EXISTE                CONSTANT PLS_INTEGER := 1118;  -- HTTP 404: El amparo indicado no existe

  -- CONFLICTO (409)
  C_ERR_CONVENIO_AUMENTO_INTEGRAL       CONSTANT PLS_INTEGER := 1201;  -- HTTP 409: Solicitud ingreso por convenio, no puede aumentar el amparo integral
  C_ERR_POLIZA_NIT_BLOQUEADO            CONSTANT PLS_INTEGER := 1202;  -- HTTP 409: La poliza no admite novedades
  C_ERR_POLIZA_INDIVIDUAL               CONSTANT PLS_INTEGER := 1203;  -- HTTP 409: La poliza es individual, no puede grabar la novedad
  C_ERR_POLIZA_GARANTIA_820             CONSTANT PLS_INTEGER := 1204;  -- HTTP 409: La poliza es de Garantia 820, no puede grabar la novedad
  C_ERR_POLIZA_NO_VIGENTE               CONSTANT PLS_INTEGER := 1205;  -- HTTP 409: La poliza no esta vigente, solo se permite la cesion
  C_ERR_AMPARO_SIN_NOVEDADES            CONSTANT PLS_INTEGER := 1206;  -- HTTP 409: Opcion no habilitada para el amparo. Contactar a Gerencia Tecnica
  C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO     CONSTANT PLS_INTEGER := 1207;  -- HTTP 409: Este tipo de novedad no esta permitido para el amparo
  C_ERR_REINGRESO_MISMO_PERIODO         CONSTANT PLS_INTEGER := 1208;  -- HTTP 409: Ingresa de nuevo una solicitud ya retirada en el mismo periodo
  C_ERR_REINGRESO_NO_CONFIRMADO         CONSTANT PLS_INTEGER := 1209;  -- HTTP 409: Solicitud retirada en otro periodo sin confirmacion
  C_ERR_AMPARO_YA_ASEGURADO             CONSTANT PLS_INTEGER := 1210;  -- HTTP 409: La solicitud ya esta asegurada por el amparo
  C_ERR_CUOTA_YA_ASEGURADA              CONSTANT PLS_INTEGER := 1211;  -- HTTP 409: La cuota de administracion ya esta asegurada
  C_ERR_INGRESO_FUERA_VENTANA           CONSTANT PLS_INTEGER := 1212;  -- HTTP 409: No se puede ingresar este amparo
  C_ERR_SINIESTRADA_NO_CONFIRMADA       CONSTANT PLS_INTEGER := 1213;  -- HTTP 409: La solicitud se encuentra siniestrada
  C_ERR_AMPARO_DANOS_FALTANTES          CONSTANT PLS_INTEGER := 1214;  -- HTTP 409: Debe retirar primero el amparo de danos y faltantes
  C_ERR_SINIESTRO_OBJETADO              CONSTANT PLS_INTEGER := 1215;  -- HTTP 409: Siniestro objetado o suspendido, no se pueden hacer aumentos
  C_ERR_CAMBIO_SOLO_BASICO              CONSTANT PLS_INTEGER := 1216;  -- HTTP 409: El cambio de inmueble solo aplica al amparo basico
  C_ERR_POLIZA_DESTINO_NO_VIGENTE       CONSTANT PLS_INTEGER := 1217;  -- HTTP 409: La poliza destino de la cesion no esta vigente
  C_ERR_CESION_ANTES_EXPEDICION         CONSTANT PLS_INTEGER := 1218;  -- HTTP 409: No se puede ceder con anterioridad al mes de expedicion de la poliza nueva o del periodo
  C_ERR_CESION_SOLO_BASICO              CONSTANT PLS_INTEGER := 1219;  -- HTTP 409: La cesion solo aplica al amparo basico
  C_ERR_SOLICITUD_VIGENTE_CESION        CONSTANT PLS_INTEGER := 1220;  -- HTTP 409: La solicitud sigue vigente, no se puede ceder
  C_ERR_CP_NO_RETIRADA                  CONSTANT PLS_INTEGER := 1221;  -- HTTP 409: El amparo de clausula penal no esta retirado
  C_ERR_TASA_RIESGO_CERO                CONSTANT PLS_INTEGER := 1222;  -- HTTP 409: La tasa del riesgo es cero, no puede devolver
  C_ERR_DIRECCION_RIESGO_EXISTE         CONSTANT PLS_INTEGER := 1223;  -- HTTP 409: La direccion de riesgo ya existe; use modificacion de datos
  C_ERR_HOGAR_SIN_ASISTENCIA            CONSTANT PLS_INTEGER := 1224;  -- HTTP 409: Riesgo con amparo de hogar y ciudad sin convenio de asistencia
  C_ERR_SOLICITUD_NO_ASEGURADA          CONSTANT PLS_INTEGER := 1225;  -- HTTP 409: La solicitud no se encuentra asegurada
  C_ERR_CANON_SINIESTRADA               CONSTANT PLS_INTEGER := 1226;  -- HTTP 409: Solicitud siniestrada, el canon no puede ser mayor al actual
  C_ERR_CANON_REESTUDIO                 CONSTANT PLS_INTEGER := 1227;  -- HTTP 409: El canon solo puede aumentar un 40% sin reestudio
  C_ERR_CP_MAS_DE_UN_ANIO               CONSTANT PLS_INTEGER := 1228;  -- HTTP 409: Amparo 13 ingresado hace mas de un ano, sin devolucion
  C_ERR_CP_CON_SINIESTRO                CONSTANT PLS_INTEGER := 1229;  -- HTTP 409: La solicitud presenta siniestro, sin devolucion
  C_ERR_REINGRESO_NO_ASEGURADA          CONSTANT PLS_INTEGER := 1230;  -- HTTP 409: La solicitud no estuvo asegurada por este amparo
  C_ERR_REINGRESO_MAS_DE_UN_ANIO        CONSTANT PLS_INTEGER := 1231;  -- HTTP 409: El reingreso no puede ser despues de mas de un ano del retiro
  C_ERR_REINGRESO_RETIRO_AUTOMATICO     CONSTANT PLS_INTEGER := 1232;  -- HTTP 409: Retirada automaticamente por limite de cobertura, sin reingreso
  C_ERR_CLIENTE_RESTRINGIDO             CONSTANT PLS_INTEGER := 1233;  -- HTTP 409: Cliente restringido (mensaje de CLIENTE_RESTRINGIDO en el complemento)
  C_ERR_CESION_SIN_ASISTENCIA           CONSTANT PLS_INTEGER := 1234;  -- HTTP 409: Debe retirar el amparo de asistencia: la poliza destino no tiene convenio
  C_ERR_CERTIFICADO_PERIODO_ANTERIOR    CONSTANT PLS_INTEGER := 1235;  -- HTTP 409: El certificado de la poliza es de un periodo atras
  C_ERR_DOS_POLIZAS                     CONSTANT PLS_INTEGER := 1236;  -- HTTP 409: La solicitud esta asegurada con dos polizas diferentes
  C_ERR_REGISTROS_DUPLICADOS            CONSTANT PLS_INTEGER := 1237;  -- HTTP 409: Existe mas de un registro donde se esperaba uno
  C_ERR_AUMENTO_INDEMNIZACION           CONSTANT PLS_INTEGER := 1238;  -- HTTP 409: El usuario no tiene permiso para aumentos desde indemnizaciones

  -- NOTIFICACION (200)
  C_NTF_CONVENIO                        CONSTANT PLS_INTEGER := 1301;  -- HTTP 200: Solicitud ingreso por convenio
  C_NTF_CESION_SIN_TASAS_CONVENIO       CONSTANT PLS_INTEGER := 1302;  -- HTTP 200: La cesion a una nueva poliza no tomara las tasas del convenio
  C_NTF_AMPARO_NO_ASEGURADO             CONSTANT PLS_INTEGER := 1303;  -- HTTP 200: El amparo no se encuentra asegurado
  C_NTF_SIN_FECHA_INGRESO               CONSTANT PLS_INTEGER := 1304;  -- HTTP 200: No se encontro fecha de ingreso del canon
  C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO     CONSTANT PLS_INTEGER := 1305;  -- HTTP 200: No se encontro el nombre de la poliza de la solicitud
  C_NTF_ACTUALIZA_SINIESTROS            CONSTANT PLS_INTEGER := 1306;  -- HTTP 200: Solicitud siniestrada: se actualizaran los siniestros con la poliza destino
  C_NTF_AUMENTO_SIN_CAMBIOS             CONSTANT PLS_INTEGER := 1307;  -- HTTP 200: No se realiza el aumento porque no hubo cambios en los valores
  C_NTF_RECHAZO_REGISTRADO              CONSTANT PLS_INTEGER := 1308;  -- HTTP 200: La novedad fue rechazada y el rechazo quedo registrado
  C_NTF_AUMENTO_HOGAR                   CONSTANT PLS_INTEGER := 1309;  -- HTTP 200: Por aumento del canon se efectua aumento en el amparo de hogar
  C_NTF_SUSPENDIDO_OTRA_CAUSAL          CONSTANT PLS_INTEGER := 1310;  -- HTTP 200: Siniestro suspendido por otra causal; no se activaran los pagos
  C_NTF_SUSPENSION_ADVERTENCIA          CONSTANT PLS_INTEGER := 1311;  -- HTTP 200: SUSPENSION_PAGOS_RETIRO devolvio una advertencia (mensaje ' Ad'); el retiro se mantiene
  C_NTF_SOLICITUD_SINIESTRADA           CONSTANT PLS_INTEGER := 1312;  -- HTTP 200: La solicitud se encuentra siniestrada
  C_NTF_MENSAJE_RESTRINGIDO             CONSTANT PLS_INTEGER := 1313;  -- HTTP 200: La rutina devolvio un mensaje 'restringido' informativo

  -- Rechazos de validacion manual y rutinas (422)
  C_ERR_RECHAZO_VALIDACION              CONSTANT PLS_INTEGER := 1401;  -- HTTP 422: Rechazo de la validacion manual (descripcion del rechazo en el complemento)
  C_ERR_RECHAZO_NO_CONFIRMADO           CONSTANT PLS_INTEGER := 1402;  -- HTTP 422: Rechazo no bloqueante sin confirmacion para continuar
  C_ERR_TRANSACCION_ABORTADA            CONSTANT PLS_INTEGER := 1403;  -- HTTP 422: La rutina de base de datos rechazo la novedad y ya hizo ROLLBACK de la sesion (DA-20.3). No se debe seguir escribiendo
  C_ERR_RUTINA_RECHAZA                  CONSTANT PLS_INTEGER := 1404;  -- HTTP 422: Una rutina de base de datos devolvio un mensaje de rechazo (en el complemento)

  -- DEPENDENCIA (503)
  C_ERR_RUTINA_NO_DISPONIBLE            CONSTANT PLS_INTEGER := 2001;  -- HTTP 503: Rutina o conexion de base de datos no disponible (-3114, -3113, -4068, -6508)
  C_ERR_VALOR_PRIMA_NO_DISPONIBLE       CONSTANT PLS_INTEGER := 2002;  -- HTTP 503: No se pudo calcular el valor con PKG_INTERFACE_TRONADOR

  -- INTERNO (500)
  C_ERR_CONSULTA                        CONSTANT PLS_INTEGER := 3001;  -- HTTP 500: Error al consultar datos (detalle en el log)
  C_ERR_PERSISTENCIA                    CONSTANT PLS_INTEGER := 3002;  -- HTTP 500: Error al insertar, actualizar o borrar (detalle en el log)
  C_ERR_REGISTRAR_RECHAZO               CONSTANT PLS_INTEGER := 3003;  -- HTTP 500: No se pudo registrar el rechazo de la novedad
  C_ERR_CREAR_CERTIFICADO               CONSTANT PLS_INTEGER := 3004;  -- HTTP 500: Error al insertar el certificado de la poliza
  C_ERR_BORRAR_VIGENTES                 CONSTANT PLS_INTEGER := 3005;  -- HTTP 500: Error en el borrado de los amparos vigentes
  C_ERR_GRABAR_NOVEDAD                  CONSTANT PLS_INTEGER := 3006;  -- HTTP 500: Error grabando la novedad
  C_ERR_CREAR_DATOS_CONTRATO            CONSTANT PLS_INTEGER := 3007;  -- HTTP 500: Error insertando los datos del contrato
  C_ERR_AMPARO_HOGAR                    CONSTANT PLS_INTEGER := 3008;  -- HTTP 500: Error en la consulta del amparo de hogar (varios amparos con tarificacion externa)
  C_ERR_INESPERADO                      CONSTANT PLS_INTEGER := 9999;  -- HTTP 500: Error inesperado (detalle solo en el log)

  ---------------------------------------------------------------------------
  -- Tipos publicos
  ---------------------------------------------------------------------------

  /* Resultado de toda operacion publica. */
  TYPE T_RESULTADO IS RECORD (
    CODIGO     PLS_INTEGER,
    ESTADO     VARCHAR2(10),
    CATEGORIA  VARCHAR2(20),
    MENSAJE    VARCHAR2(500),
    REGLA      VARCHAR2(50)
  );

  /* Un concepto de valor de un amparo (canon, cuota, etc.).
     Entrada: CONCEPTO, VALOR_ACTUAL, NUEVO_VALOR y FECHA_NOVEDAD. Salida de consulta: todos los campos. */
  TYPE T_VALOR_CONCEPTO IS RECORD (
    CONCEPTO       VARCHAR2(2),
    DESCRIPCION    VARCHAR2(100),
    VALOR_ACTUAL   NUMBER,
    NUEVO_VALOR    NUMBER,
    FECHA_NOVEDAD  DATE,
    EDITABLE       VARCHAR2(1)
  );

  /* Conceptos de valor del amparo (bloque RAV de la pantalla). Se validan todos los conceptos enviados (DA-12). */
  TYPE T_LISTA_VALORES IS TABLE OF T_VALOR_CONCEPTO INDEX BY PLS_INTEGER;

  /* Datos de la solicitud devueltos por PRC_CONSULTAR_SOLICITUD (equivale a DESPLEGAR_DATOS). */
  TYPE T_SOLICITUD_INFO IS RECORD (
    SOLICITUD                           NUMBER,
    POLIZA                              NUMBER,
    NOMBRE_POLIZA                       VARCHAR2(200),
    ESTADO_POLIZA                       VARCHAR2(2),
    DESTINO_INMUEBLE                    VARCHAR2(1),
    DESCRIPCION_DESTINO                 VARCHAR2(100),
    TIPO_INMUEBLE                       VARCHAR2(2),
    DESCRIPCION_TIPO                    VARCHAR2(100),
    TIPO_IDENTIFICACION_ARRENDATARIO    VARCHAR2(2),
    NUMERO_IDENTIFICACION_ARRENDATARIO  VARCHAR2(20),
    NOMBRE_ARRENDATARIO                 VARCHAR2(200),
    CANON                               NUMBER,
    CUOTA_ADMINISTRACION                NUMBER,
    DIRECCION                           VARCHAR2(200),
    CIUDAD                              VARCHAR2(8),
    NOMBRE_CIUDAD                       VARCHAR2(100),
    ESTRATO                             NUMBER,
    AREA                                NUMBER,
    LIMITE_COBERTURA                    NUMBER,
    LIMITE_INDEMNIZACION                NUMBER,
    ESTRATEGIA                          VARCHAR2(2),
    TIENE_SEGURO                        VARCHAR2(1),
    TIENE_CUOTA                         VARCHAR2(1),
    INGRESO_POR_CONVENIO                VARCHAR2(1),
    FECHA_INGRESO                       DATE,
    FECHA_INGRESO_CUOTA                 DATE,
    FECHA_AUMENTO                       DATE,
    FECHA_RETIRO                        DATE,
    FECHA_RETIRO_CUOTA                  DATE,
    FECHA_PERIODO                       DATE,
    AVISOS                              VARCHAR2(1000)
  );

  /* Entrada unica de las operaciones. Cada operacion usa solo una parte de los campos. */
  TYPE T_ENTRADA IS RECORD (
    -- Todas las operaciones. Usuario de auditoria (nunca USER de la base). Obligatorio.
    P_USUARIO                     VARCHAR2(30),
    -- Todas las operaciones. Numero de la solicitud (RN-045). Obligatorio.
    P_SOLICITUD                   NUMBER,
    -- Todas las operaciones. Modulo del consumidor: '2' Operacion, '3' Indemnizacion (RN-001, RN-NEW-28). Obligatorio.
    P_CODIGO_MODULO               VARCHAR2(1),
    -- Solo PRC_CONSULTAR_SOLICITUD y PRC_CONSULTAR_VALORES_AMPARO, donde es obligatorio (RN-044).
    P_NOVEDAD                     VARCHAR2(2),
    -- Obligatorio en consultar valores, ingresar, retirar, aumentar, reingresar, cambiar inmueble, devolver primas y
    -- reliquidar tasa. En ceder contrato y retirar cuota debe ser '01'.
    P_AMPARO                      VARCHAR2(2),
    -- Obligatorio en ingresar, aumentar, cambiar inmueble y reingresar. Conceptos del amparo con valor actual,
    -- nuevo valor y fecha de novedad.
    P_VALORES                     T_LISTA_VALORES,
    -- Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12).
    P_CANON                       NUMBER,
    -- Solo consultar valores, amparo '01' sin datos previos (RN-NEW-12).
    P_CUOTA                       NUMBER,
    -- Ingresar y consultar valores con amparo '13' (IVA de clausula penal, RN-009, RN-NEW-14).
    P_CHK_IVA                     VARCHAR2(1) := 'N',
    -- Ingresar. Si difiere del actual se actualiza (RN-NEW-45).
    P_DESTINO_INMUEBLE            VARCHAR2(1),
    -- Ingresar. Si difiere del actual se actualiza (RN-NEW-45).
    P_TIPO_INMUEBLE               VARCHAR2(2),
    -- Ingresar (opcional), modificar datos, cambiar inmueble e ingresar direccion de riesgo (obligatoria en las tres ultimas).
    P_DIRECCION                   VARCHAR2(200),
    -- Codigo de ciudad (DIV_PLTCA). Obligatorio en ingresar direccion de riesgo; opcional en ingresar;
    -- obligatorio en modificar y cambiar inmueble.
    P_CIUDAD                      VARCHAR2(8),
    -- Estrato 1..7. Ingresar, modificar datos, cambiar inmueble, ingresar direccion de riesgo.
    P_ESTRATO                     NUMBER,
    -- Area en m2, 1..400. Obligatoria con amparo '11' y destino 'C' (RN-NEW-20). Ingresar, modificar, cambiar inmueble,
    -- direccion de riesgo.
    P_AREA                        NUMBER,
    -- Modificar datos, cambiar inmueble, ingresar direccion de riesgo.
    P_TELEFONO                    VARCHAR2(20),
    -- Solo ingresar direccion de riesgo (DI_EXTNSION).
    P_EXTENSION                   VARCHAR2(10),
    -- Solo ceder contrato, obligatorio (RN-NEW-72).
    P_POLIZA_DESTINO              NUMBER,
    -- Solo devolver primas por poliza, obligatorio (RN-049).
    P_POLIZA_DEVOLUCION           NUMBER,
    -- Devolver primas y devolver primas por poliza, obligatorio.
    P_VALOR_DEVOLUCION            NUMBER,
    -- Devolver primas y por poliza, obligatorio (RN-NEW-88, RN-NEW-89).
    P_RAZON_DEVOLUCION            VARCHAR2(200),
    -- Solo reliquidar tasa, obligatorio.
    P_TASA                        NUMBER,
    -- Ingresar. 'S' confirma ingresar una solicitud retirada en otro periodo (RN-NEW-25).
    P_CONFIRMA_REINGRESO_RETIRADA VARCHAR2(1) := 'N',
    -- Retirar. 'S' continua si la solicitud esta siniestrada (RN-NEW-53).
    P_CONTINUA_SINIESTRADA        VARCHAR2(1) := 'N',
    -- Ingresar, aumentar, cambiar inmueble, retirar, retirar cuota. 'S' continua ante un rechazo no bloqueante
    -- (RN-NEW-39, 54, 60, 65, 69, 70).
    P_CONFIRMA_CONTINUAR          VARCHAR2(1) := 'N',
    -- Ingresar con amparo '13' y rechazo 108 o 109: segunda confirmacion (RN-NEW-39).
    P_CONFIRMA_CONTINUAR_2        VARCHAR2(1) := 'N',
    -- Ingresar, aumentar, cambiar inmueble, retirar. 'S' registra el rechazo y no ejecuta la novedad (RN-NEW-40, 65, 69).
    P_RECHAZAR_NOVEDAD            VARCHAR2(1) := 'N',
    -- Cambiar inmueble. 'S' acepta aumentar el canon mas de C_CNF_PORC_AUMENTO_CANON (RN-011).
    P_ACEPTA_REESTUDIO            VARCHAR2(1) := 'N',
    -- Devolver primas y por poliza. 'S' confirma una devolucion mayor a C_CNF_LIMITE_DEVOLUCION (RN-NEW-87).
    P_CONFIRMA_DEVOLUCION_ALTA    VARCHAR2(1) := 'N'
  );

  ---------------------------------------------------------------------------
  -- API publica
  ---------------------------------------------------------------------------

  /*
    Consulta de la solicitud (equivale a DESPLEGAR_DATOS). No escribe ni hace COMMIT.
    Origen: procedimiento DESPLEGAR_DATOS de la forma.
    @param P_ENTRADA   datos de entrada (P_USUARIO, P_SOLICITUD, P_CODIGO_MODULO, P_NOVEDAD)
    @param P_SOLICITUD datos de la solicitud
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(
    P_ENTRADA   IN  T_ENTRADA,
    P_SOLICITUD OUT T_SOLICITUD_INFO,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Consulta de los valores de un amparo (bloque RAV). No escribe.
    Origen: bloque RAV de la forma.
    @param P_ENTRADA   datos de entrada (P_USUARIO, P_SOLICITUD, P_CODIGO_MODULO, P_NOVEDAD, P_AMPARO, P_CANON, P_CUOTA, P_CHK_IVA)
    @param P_VALORES   conceptos de valor del amparo
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_CONSULTAR_VALORES_AMPARO(
    P_ENTRADA   IN  T_ENTRADA,
    P_VALORES   OUT T_LISTA_VALORES,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
    Origen: ingreso de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_INGRESAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Retiro del seguro o de un amparo adicional (novedad 02).
    Origen: retiro de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_RETIRAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Modificacion de datos del inmueble (novedad 03).
    Origen: modificacion de datos de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_MODIFICAR_DATOS(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Aumento de valor asegurado (novedad 04).
    Origen: aumento de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_AUMENTAR_VALOR(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Reingreso al seguro (novedad 05). Operacion con COMMIT interno de PRC_REINGRESO_SEGURO:
    P_CONFIRMAR se ignora y el resultado indica que la operacion quedo confirmada (DA-20).
    Origen: reingreso de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR se ignora (la rutina invocada confirma por su cuenta)
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_REINGRESAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Cesion de contrato a otra poliza (novedad 06).
    Origen: cesion de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_CEDER_CONTRATO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Cambio de inmueble (novedad 07).
    Origen: cambio de inmueble de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_CAMBIAR_INMUEBLE(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Devolucion de primas de un amparo (novedad 09).
    Origen: devolucion de primas de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_DEVOLVER_PRIMAS(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Devolucion de primas por poliza (novedad 10).
    Origen: devolucion de primas por poliza de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_DEVOLVER_PRIMAS_POLIZA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Retiro de la cuota de administracion (novedad 15).
    Origen: retiro de cuota de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_RETIRAR_CUOTA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Ingreso de la direccion de riesgo (novedad 17).
    Origen: ingreso de direccion de riesgo de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_INGRESAR_DIRECCION_RIESGO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Reliquidacion con nueva tasa. Operacion con COMMIT o ROLLBACK interno de ACTUALIZAR_TASA:
    P_CONFIRMAR se ignora (DA-20).
    Origen: reliquidacion de tasa de la forma.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR se ignora (la rutina invocada confirma por su cuenta)
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_RELIQUIDAR_TASA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

END PKG_NVDDES_AMPRS;
/
