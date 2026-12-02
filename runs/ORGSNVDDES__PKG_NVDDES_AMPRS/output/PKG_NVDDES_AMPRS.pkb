CREATE OR REPLACE PACKAGE BODY ADMSISA.PKG_NVDDES_AMPRS AS

  /* ======================================================================
     SECCION 1: tipo de contexto, constantes privadas y utilidades de
     resultado y log.
     ====================================================================== */

  -- Excepciones de conexion y de disponibilidad de rutinas (dependencia externa)
  E_CONEXION_PERDIDA     EXCEPTION;
  PRAGMA EXCEPTION_INIT(E_CONEXION_PERDIDA, -3114);
  E_CONEXION_TERMINADA   EXCEPTION;
  PRAGMA EXCEPTION_INIT(E_CONEXION_TERMINADA, -3113);
  E_PAQUETE_DESCARTADO   EXCEPTION;
  PRAGMA EXCEPTION_INIT(E_PAQUETE_DESCARTADO, -4068);
  E_UNIDAD_NO_ENCONTRADA EXCEPTION;
  PRAGMA EXCEPTION_INIT(E_UNIDAD_NO_ENCONTRADA, -6508);

  -- Codigos SQLCODE tratados como dependencia no disponible
  C_SQLCODE_CONEXION_PERDIDA   CONSTANT PLS_INTEGER := -3114;
  C_SQLCODE_CONEXION_TERMINADA CONSTANT PLS_INTEGER := -3113;
  C_SQLCODE_PAQUETE_DESCARTADO CONSTANT PLS_INTEGER := -4068;
  C_SQLCODE_UNIDAD_NO_ENCONTR  CONSTANT PLS_INTEGER := -6508;

  -- Categorias del resultado
  C_CAT_OK             CONSTANT VARCHAR2(20) := 'OK';
  C_CAT_VALIDACION     CONSTANT VARCHAR2(20) := 'VALIDACION';
  C_CAT_NO_ENCONTRADO  CONSTANT VARCHAR2(20) := 'NO_ENCONTRADO';
  C_CAT_CONFLICTO      CONSTANT VARCHAR2(20) := 'CONFLICTO';
  C_CAT_NOTIFICACION   CONSTANT VARCHAR2(20) := 'NOTIFICACION';
  C_CAT_DEPENDENCIA    CONSTANT VARCHAR2(20) := 'DEPENDENCIA';
  C_CAT_INTERNO        CONSTANT VARCHAR2(20) := 'INTERNO';

  -- Estados del resultado
  C_ESTADO_OK          CONSTANT VARCHAR2(20) := 'OK';
  C_ESTADO_AVISO       CONSTANT VARCHAR2(20) := 'AVISO';
  C_ESTADO_ERROR       CONSTANT VARCHAR2(20) := 'ERROR';

  -- Limites de longitud
  C_MAX_MENSAJE        CONSTANT PLS_INTEGER := 500;
  C_MAX_AVISOS         CONSTANT PLS_INTEGER := 1000;
  C_MAX_CLIENT_INFO    CONSTANT PLS_INTEGER := 64;

  -- Valores iniciales de las banderas de PRC_NOVEDADES
  C_BANDERA_NO         CONSTANT VARCHAR2(2) := 'NO';
  C_BANDERA_SI         CONSTANT VARCHAR2(2) := 'SI';
  C_BANDERA_N          CONSTANT VARCHAR2(1) := 'N';

  -- Prefijo del mensaje de rechazo
  C_PREFIJO_INGRESO    CONSTANT VARCHAR2(60) := 'No se puede realizar el ingreso al seguro.';
  C_PREFIJO_AUMENTO    CONSTANT VARCHAR2(60) := 'No se puede realizar el Aumento de Valor Asegurado.';
  C_PREFIJO_CAMBIO     CONSTANT VARCHAR2(60) := 'No se puede realizar el cambio de inmueble.';
  C_PREFIJO_RETIRO     CONSTANT VARCHAR2(60) := 'No se puede realizar el retiro al seguro.';
  C_PREFIJO_GENERICO   CONSTANT VARCHAR2(60) := 'No se puede realizar la novedad.';

  -- Texto que identifica un mensaje informativo de cliente restringido
  C_TEXTO_RESTRINGIDO  CONSTANT VARCHAR2(20) := '%restringido%';

  /* Contexto privado de una operacion: resultado, avisos, datos cargados de
     la solicitud, la poliza, el amparo y la direccion, y banderas de control. */
  TYPE T_CONTEXTO IS RECORD (
    -- Resultado y avisos
    RESULTADO                   T_RESULTADO,
    AVISOS                      VARCHAR2(1000),
    ULTIMO_AVISO                PLS_INTEGER := 0,
    REGLA_AVISO                 VARCHAR2(30),
    COMPLEMENTO                 VARCHAR2(500),
    -- Datos de la operacion copiados de la entrada
    USUARIO                     VARCHAR2(30),
    MODULO                      VARCHAR2(1),
    SOLICITUD                   NUMBER,
    AMPARO                      VARCHAR2(2),
    NOVEDAD                     VARCHAR2(2),
    NOVEDAD_ENVIADA             VARCHAR2(2),
    VALORES                     T_LISTA_VALORES,
    -- Poliza
    POLIZA                      NUMBER,
    CLASE_POLIZA                VARCHAR2(2),
    RAMO                        VARCHAR2(2),
    SUCURSAL                    NUMBER,
    COMPANIA                    NUMBER,
    NOMBRE_POLIZA               VARCHAR2(200),
    ESTADO_POLIZA               VARCHAR2(2),
    TIPO_POLIZA                 VARCHAR2(2),
    TIPO_RIESGO                 PLZAS.POL_TPORSGO%TYPE,
    ASISTENCIA                  VARCHAR2(1),
    NIT_POLIZA                  NUMBER,
    CERTIFICADO                 NUMBER,
    -- Solicitud, inmueble y arrendatario
    DESTINO_INMUEBLE            VARCHAR2(1),
    DESCRIPCION_DESTINO         CG_REF_CODES.RV_MEANING%TYPE,
    TIPO_INMUEBLE               VARCHAR2(2),
    DESCRIPCION_TIPO            CG_REF_CODES.RV_MEANING%TYPE,
    TIPO_ID_ARRENDATARIO        VARCHAR2(2),
    NUMERO_ID_ARRENDATARIO      VARCHAR2(20),
    NOMBRE_ARRENDATARIO         VARCHAR2(200),
    CANON                       NUMBER,
    CUOTA                       NUMBER,
    LIMITE_COBERTURA            NUMBER,
    LIMITE_INDEMNIZACION        NUMBER,
    ESTRATEGIA                  VARCHAR2(2),
    -- Direccion de riesgo cargada y direccion enviada
    DIRECCION                   VARCHAR2(200),
    CIUDAD                      VARCHAR2(8),
    NOMBRE_CIUDAD               VARCHAR2(100),
    ESTRATO                     NUMBER,
    AREA                        NUMBER,
    TELEFONO                    VARCHAR2(20),
    EXTENSION                   VARCHAR2(10),
    DIRECCION_ESTANDAR          VARCHAR2(200),
    TIENE_DIRECCION_R           BOOLEAN := FALSE,
    DIRECCION_CAMBIO            BOOLEAN := FALSE,
    -- Banderas de la solicitud
    TIENE_SEGURO                BOOLEAN := FALSE,
    TIENE_CUOTA                 BOOLEAN := FALSE,
    INGRESO_POR_CONVENIO        BOOLEAN := FALSE,
    JURIDICO                    PLS_INTEGER := 0,
    HAY_AUMENTO                 BOOLEAN := FALSE,
    SIN_BASICO                  BOOLEAN := FALSE,
    CREAR_CERTIFICADO           BOOLEAN := FALSE,
    REGISTRAR_RECHAZO           BOOLEAN := FALSE,
    RETIRO_BASICO               BOOLEAN := FALSE,
    REINGRESO_RETIRO_AUTOMATICO BOOLEAN := FALSE,
    TRANSACCION_ABORTADA        BOOLEAN := FALSE,
    OPERACION_CONFIRMADA        BOOLEAN := FALSE,
    -- Fechas
    PERIODO                     DATE,
    FECHA_INGRESO               DATE,
    FECHA_INGRESO_CUOTA         DATE,
    FECHA_AUMENTO               DATE,
    FECHA_RETIRO                DATE,
    FECHA_RETIRO_CUOTA          DATE,
    FECHA_INGRESO_RIESGO        DATE,
    ANCLA_CANON                 DATE,
    -- Amparo
    AMPARO_DESCRIPCION          CG_REF_CODES.RV_MEANING%TYPE,
    AMPARO_MODIFICA_VALORES     VARCHAR2(1),
    AMPARO_LIMITACION           VARCHAR2(1),
    AMPARO_TIPO                 VARCHAR2(1),
    AMPARO_TARIFICACION_EXTERNA AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE,
    AMPARO_ESTADO               VARCHAR2(1),
    AMPARO_HOGAR                VARCHAR2(2),
    VALOR_HOGAR                 NUMBER,
    VALOR_HOGAR_NUEVO           NUMBER,
    VALOR_ASEGURADO             NUMBER,
    VALOR_CALCULADO             NUMBER,
    VALOR_RYR                   NUMBER,
    PRIMA_NETA                  NUMBER,
    TASA                        NUMBER,
    -- Parametros comerciales y de ciudad
    TIPO_AUMENTO                VARCHAR2(4),
    PORCENTAJE                  NUMBER,
    IVA_COMERCIAL               VARCHAR2(10),
    CIUDAD_PRINCIPAL            VARCHAR2(30),
    -- Rechazo cargado
    RECHAZO                     VARCHAR2(3),
    RECHAZO_TIPO                VARCHAR2(1),
    RECHAZO_DESCRIPCION         VARCHAR2(1000),
    MENSAJE_INFO                VARCHAR2(500),
    CONTINUAR_CP                BOOLEAN := FALSE,
    -- Parametros de PKG_OPERACION.PRC_NOVEDADES
    FECHA_NOVEDAD               DATE,
    CONCEPTO                    VARCHAR2(2),
    VALOR_ANTERIOR              NUMBER,
    VALOR_NUEVO                 NUMBER,
    TASA_ESPECIAL               VARCHAR2(2),
    BANDERA_NVD_2               VARCHAR2(2),
    BANDERA_NVD_3               VARCHAR2(1),
    ENTRO                       NUMBER := 0,
    CONTADOR                    NUMBER := 0,
    MENSAJE_RUTINA              VARCHAR2(2000),
    NUMERO_EXTRACTO             NUMBER,
    -- Siniestro, suspension y liquidacion
    SINIESTRO                   NUMBER,
    ESTADO_SINIESTRO            VARCHAR2(2),
    ESTADO_PAGO                 VARCHAR2(2),
    EXISTE_OTRA_SUSPENSION      BOOLEAN := FALSE,
    FECHA_ULTIMA_SUSPENSION     DATE,
    FECHA_DESDE_LIQUIDACION     DATE,
    FECHA_HASTA_LIQUIDACION     DATE,
    -- Cesion
    POLIZA_DESTINO              NUMBER,
    EXPEDICION_DESTINO          DATE,
    ASISTENCIA_DESTINO          VARCHAR2(1),
    IVA_VIGENTE                 NUMBER,
    TASA_AMPARO                 NUMBER,
    TIPO_PORCENTAJE             VARCHAR2(1),
    RETRO_NETA                  NUMBER,
    RETRO_NETA_ANT              NUMBER
  );

  -- Constantes privadas de la seccion 5
  C_FORMATO_FECHA          CONSTANT VARCHAR2(10) := 'DD/MM/YYYY';
  C_FORMATO_FECHA_HORA     CONSTANT VARCHAR2(21) := 'DD/MM/YYYY HH24:MI:SS';
  C_FORMATO_PERIODO        CONSTANT VARCHAR2(6)  := 'MMYYYY';
  C_CERT_CONTROL           CONSTANT VARCHAR2(1)  := '1';
  C_CERT_TIPO              CONSTANT VARCHAR2(1)  := 'I';
  C_CERT_CODIGO            CONSTANT VARCHAR2(2)  := '00';
  C_TIPO_DIRECCION_RIESGO  CONSTANT VARCHAR2(1)  := 'R';
  C_TIPO_AMPARO_ADICIONAL  CONSTANT VARCHAR2(1)  := 'A';
  C_MARCA_SI               CONSTANT VARCHAR2(1)  := 'S';
  C_TABLA_AUDITORIA        CONSTANT VARCHAR2(30) := 'RSGOS_VGNTES_NVDDES';
  C_COLUMNA_AUDITORIA      CONSTANT VARCHAR2(30) := 'RIVN_VLOR_DFRNCIA';
  C_MOTIVO_LIMITE          CONSTANT VARCHAR2(40) := 'Pasa el limite permitido';
  C_MOTIVO_PORCENTAJE      CONSTANT VARCHAR2(40) := 'Pasa el porcentaje permitido';
  C_PREFIJO_ADVERTENCIA    CONSTANT VARCHAR2(3)  := ' Ad';
  C_PAGO_VIGENTE           CONSTANT VARCHAR2(2)  := '01';
  C_PAGO_SUSPENDIDO        CONSTANT VARCHAR2(2)  := '02';
  C_LIQUIDACION_VIGENTE    CONSTANT VARCHAR2(2)  := '01';
  C_LIQUIDACION_SUSPENDIDA CONSTANT VARCHAR2(2)  := '02';
  C_DEUDA_ESTADO_1         CONSTANT VARCHAR2(2)  := '01';
  C_DEUDA_ESTADO_2         CONSTANT VARCHAR2(2)  := '03';
  C_LIMITE_INDEMNIZACION   CONSTANT VARCHAR2(1)  := 'I';
  C_LIMITE_COBERTURA       CONSTANT VARCHAR2(1)  := 'C';
  C_ESTRATEGIA_ORIGEN      CONSTANT VARCHAR2(1)  := '3';
  C_ESTRATEGIA_DESTINO     CONSTANT VARCHAR2(1)  := '5';

  -- Valores de retroactividad que PRC_CALCULAR_RETROACTIVIDAD_CESION deja para
  -- PRC_REGISTRAR_RETROACTIVIDAD_CESION (T_CONTEXTO solo trae la prima neta).
  G_RETRO_TOTAL            NUMBER := 0;
  G_RETRO_TOTAL_ANT        NUMBER := 0;
  G_IVA_RETRO              NUMBER := 0;
  G_IVA_RETRO_ANT          NUMBER := 0;

  -- Marcas y textos propios de la orquestacion
  C_MARCA_S              CONSTANT VARCHAR2(1)  := 'S';
  C_MARCA_N              CONSTANT VARCHAR2(1)  := 'N';
  C_TIPO_RECHAZO_ERROR   CONSTANT VARCHAR2(1)  := 'E';

  /*
   * Escribe la traza de una regla con DBMS_APPLICATION_INFO.SET_CLIENT_INFO.
   * Nunca usa DBMS_OUTPUT. El detalle tecnico solo se registra aqui.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (trazabilidad).
   * @param P_REGLA   Etiqueta de la regla o del procedimiento que registra.
   * @param P_DETALLE Detalle tecnico a registrar.
   */
  PROCEDURE PRC_LOG(P_REGLA IN VARCHAR2, P_DETALLE IN VARCHAR2) IS
  BEGIN
    DBMS_APPLICATION_INFO.SET_CLIENT_INFO(
      SUBSTRB(P_REGLA || ': ' || P_DETALLE, 1, C_MAX_CLIENT_INFO));
  EXCEPTION
    WHEN OTHERS THEN
      NULL; -- la trazabilidad nunca debe interrumpir la operacion
  END PRC_LOG;

  /*
   * Deriva la categoria del resultado a partir del codigo.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (catalogo de codigos de resultado).
   * @param P_CODIGO Codigo de resultado.
   * @return Categoria: OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA o INTERNO.
   */
  FUNCTION FUN_CATEGORIA(P_CODIGO IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    IF P_CODIGO IS NULL OR P_CODIGO = C_OK THEN
      RETURN C_CAT_OK;
    ELSIF P_CODIGO BETWEEN C_NTF_CONVENIO AND C_NTF_MENSAJE_RESTRINGIDO THEN
      RETURN C_CAT_NOTIFICACION;
    ELSIF P_CODIGO BETWEEN C_ERR_RECHAZO_VALIDACION AND C_ERR_RUTINA_RECHAZA THEN
      RETURN C_CAT_VALIDACION;
    ELSIF P_CODIGO BETWEEN C_ERR_SOLICITUD_NULA AND C_ERR_AMPARO_TASA_NULO THEN
      RETURN C_CAT_VALIDACION;
    ELSIF P_CODIGO BETWEEN C_ERR_SOLICITUD_NO_EXISTE AND C_ERR_AMPARO_NO_EXISTE THEN
      RETURN C_CAT_NO_ENCONTRADO;
    ELSIF P_CODIGO BETWEEN C_ERR_CONVENIO_AUMENTO_INTEGRAL AND C_ERR_AUMENTO_INDEMNIZACION THEN
      RETURN C_CAT_CONFLICTO;
    ELSIF P_CODIGO BETWEEN C_ERR_RUTINA_NO_DISPONIBLE AND C_ERR_VALOR_PRIMA_NO_DISPONIBLE THEN
      RETURN C_CAT_DEPENDENCIA;
    END IF;
    RETURN C_CAT_INTERNO;
  END FUN_CATEGORIA;

  /*
   * Devuelve el mensaje saneado para el consumidor segun el codigo de resultado.
   * El detalle tecnico nunca se incluye aqui.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (catalogo de codigos de resultado).
   * @param P_CODIGO Codigo de resultado.
   * @return Texto del catalogo para el codigo.
   */
  FUNCTION FUN_MENSAJE(P_CODIGO IN PLS_INTEGER) RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE P_CODIGO
      WHEN C_OK THEN 'Operacion exitosa.'
      WHEN C_ERR_SOLICITUD_NULA THEN 'La solicitud es obligatoria.'
      WHEN C_ERR_NOVEDAD_NULA THEN 'La novedad es obligatoria.'
      WHEN C_ERR_NOVEDAD_DESCONOCIDA THEN 'La novedad no es valida.'
      WHEN C_ERR_MODULO_NO_PERMITIDO THEN 'La novedad no esta permitida para el modulo indicado.'
      WHEN C_ERR_ENTRADA_INVALIDA THEN 'Los datos de entrada no son validos.'
      WHEN C_ERR_FECHA_NOVEDAD_NULA THEN 'La fecha de la novedad es obligatoria.'
      WHEN C_ERR_FECHA_MENOR_INGRESO_CANON THEN 'La fecha de la novedad no puede ser menor a la fecha de ingreso del canon.'
      WHEN C_ERR_FECHA_MENOR_ANCLA_CANON THEN 'La fecha de la novedad no puede ser menor a la fecha del canon ni al periodo.'
      WHEN C_ERR_DIA_FECHA_NOVEDAD THEN 'La fecha de la novedad debe ser el primer dia del mes.'
      WHEN C_ERR_ANIO_FECHA_MENOR THEN 'El anio de la fecha de la novedad es menor al permitido.'
      WHEN C_ERR_PERIODO_FECHA_MAYOR THEN 'La fecha de la novedad no puede ser mayor al mes siguiente.'
      WHEN C_ERR_FECHA_MENOR_12_MESES THEN 'La fecha de la novedad no puede ser menor a doce meses atras.'
      WHEN C_ERR_FECHA_DIFERENTE_PERIODO THEN 'La fecha de la novedad debe ser el primer dia del periodo.'
      WHEN C_ERR_FECHAS_DIFERENTES THEN 'Las fechas de los conceptos deben ser iguales.'
      WHEN C_ERR_ESTRATO_INVALIDO THEN 'El estrato esta fuera del rango permitido.'
      WHEN C_ERR_AREA_INVALIDA THEN 'El area esta fuera del rango permitido.'
      WHEN C_ERR_DIRECCION_ESTANDAR THEN 'La direccion no pudo ser estandarizada.'
      WHEN C_ERR_CIUDAD_SIN_COBERTURA THEN 'La ciudad no tiene cobertura.'
      WHEN C_ERR_CIUDAD_NO_ENCONTRADA THEN 'La ciudad no fue encontrada.'
      WHEN C_ERR_VALOR_CERO THEN 'El Valor Asegurado no puede ser cero.'
      WHEN C_ERR_AUMENTO_A_CERO THEN 'Solo se acepta el aumento cuando el valor vigente es distinto de cero.'
      WHEN C_ERR_VALOR_NO_MODIFICABLE THEN 'El valor enviado no coincide con el valor calculado para el amparo.'
      WHEN C_ERR_METRAJE_REQUERIDO THEN 'El amparo exige el area del inmueble mayor que cero.'
      WHEN C_ERR_TIPO_INMUEBLE_DESTINO THEN 'El destino del inmueble no es valido.'
      WHEN C_ERR_DIRECCION_NUEVA_NULA THEN 'La nueva direccion es obligatoria.'
      WHEN C_ERR_DIRECCION_RIESGO_NULA THEN 'La direccion y la ciudad del riesgo son obligatorias.'
      WHEN C_ERR_DIRECCION_RIESGO_REQUERIDA THEN 'La solicitud no tiene direccion de riesgo.'
      WHEN C_ERR_POLIZA_DESTINO_NULA THEN 'La poliza destino es obligatoria.'
      WHEN C_ERR_POLIZA_DESTINO_IGUAL THEN 'La poliza destino debe ser distinta de la actual.'
      WHEN C_ERR_POLIZA_DEVOLUCION_NULA THEN 'La poliza de la devolucion es obligatoria.'
      WHEN C_ERR_VALOR_DEVOLUCION_NULO THEN 'El valor de la devolucion es obligatorio.'
      WHEN C_ERR_RAZON_DEVOLUCION_NULA THEN 'La razon de la devolucion es obligatoria.'
      WHEN C_ERR_DEVOLUCION_MENOR_PESO THEN 'La devolucion no puede ser menor a un peso.'
      WHEN C_ERR_DEVOLUCION_SUPERA_PRIMA THEN 'La devolucion no puede superar la prima neta.'
      WHEN C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA THEN 'La devolucion supera el limite permitido y no fue confirmada.'
      WHEN C_ERR_AMPARO_TASA_NULO THEN 'El amparo y la tasa son obligatorios.'
      WHEN C_ERR_SOLICITUD_NO_EXISTE THEN 'La solicitud no existe.'
      WHEN C_ERR_POLIZA_NO_ENCONTRADA THEN 'La poliza no fue encontrada.'
      WHEN C_ERR_POLIZA_DESTINO_NO_EXISTE THEN 'La poliza destino no existe.'
      WHEN C_ERR_CONCEPTO_NO_EXISTE THEN 'El concepto no existe para el producto.'
      WHEN C_ERR_POLIZA_DEVOLUCION_NO_EXISTE THEN 'La poliza de la devolucion no existe.'
      WHEN C_ERR_RETIRO_NO_REGISTRADO THEN 'No se encontro el retiro registrado.'
      WHEN C_ERR_SINIESTRO_NO_ENCONTRADO THEN 'No se encontro el siniestro.'
      WHEN C_ERR_RIESGO_NO_ASEGURADO_AMPARO THEN 'El riesgo no esta asegurado en el amparo.'
      WHEN C_ERR_CODIGO_RECHAZO_NO_EXISTE THEN 'El codigo de rechazo no existe. Consulte al administrador del sistema.'
      WHEN C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA THEN 'No se encontro la fecha de ingreso del riesgo.'
      WHEN C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA THEN 'No se encontro la fecha de ingreso original del amparo.'
      WHEN C_ERR_CERTIFICADO_NO_ENCONTRADO THEN 'No se encontro el certificado de la poliza.'
      WHEN C_ERR_IVA_NO_ENCONTRADO THEN 'No se encontro el IVA vigente.'
      WHEN C_ERR_TASA_AMPARO_NO_ENCONTRADA THEN 'No se encontro la tasa del amparo.'
      WHEN C_ERR_LIMITE_PAGOS_NO_EXISTE THEN 'No existe el limite de pagos para la deuda.'
      WHEN C_ERR_NUMERACION_EXTRACTOS THEN 'No existe numeracion para los extractos.'
      WHEN C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA THEN 'No se encontro el parametro de la ciudad principal.'
      WHEN C_ERR_AMPARO_NO_EXISTE THEN 'El amparo no existe.'
      WHEN C_ERR_CONVENIO_AUMENTO_INTEGRAL THEN 'Con convenio no se permite el aumento del amparo integral.'
      WHEN C_ERR_POLIZA_NIT_BLOQUEADO THEN 'La poliza no admite novedades.'
      WHEN C_ERR_POLIZA_INDIVIDUAL THEN 'La poliza es individual y no admite esta novedad.'
      WHEN C_ERR_POLIZA_GARANTIA_820 THEN 'La poliza es de garantia y no admite esta novedad.'
      WHEN C_ERR_POLIZA_NO_VIGENTE THEN 'La poliza no esta vigente.'
      WHEN C_ERR_AMPARO_SIN_NOVEDADES THEN 'El amparo no admite novedades.'
      WHEN C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO THEN 'La novedad no esta permitida para el amparo.'
      WHEN C_ERR_REINGRESO_MISMO_PERIODO THEN 'El riesgo fue retirado en la misma poliza y periodo.'
      WHEN C_ERR_REINGRESO_NO_CONFIRMADO THEN 'El ingreso de un riesgo retirado no fue confirmado.'
      WHEN C_ERR_AMPARO_YA_ASEGURADO THEN 'El amparo ya esta asegurado.'
      WHEN C_ERR_CUOTA_YA_ASEGURADA THEN 'La cuota de administracion ya esta asegurada.'
      WHEN C_ERR_INGRESO_FUERA_VENTANA THEN 'No se puede ingresar este amparo.'
      WHEN C_ERR_SINIESTRADA_NO_CONFIRMADA THEN 'La solicitud esta siniestrada y no se confirmo continuar.'
      WHEN C_ERR_AMPARO_DANOS_FALTANTES THEN 'El amparo no se puede retirar mientras el amparo de danos este vigente.'
      WHEN C_ERR_SINIESTRO_OBJETADO THEN 'El aumento no se permite por el estado del siniestro.'
      WHEN C_ERR_CAMBIO_SOLO_BASICO THEN 'El cambio de inmueble solo aplica al amparo basico.'
      WHEN C_ERR_POLIZA_DESTINO_NO_VIGENTE THEN 'La poliza destino no esta vigente.'
      WHEN C_ERR_CESION_ANTES_EXPEDICION THEN 'El retiro debe corresponder al mes de expedicion de la poliza destino.'
      WHEN C_ERR_CESION_SOLO_BASICO THEN 'La cesion solo aplica al amparo basico.'
      WHEN C_ERR_SOLICITUD_VIGENTE_CESION THEN 'La solicitud sigue vigente y no se puede ceder.'
      WHEN C_ERR_CP_NO_RETIRADA THEN 'El amparo no ha sido retirado.'
      WHEN C_ERR_TASA_RIESGO_CERO THEN 'La tasa del riesgo es cero.'
      WHEN C_ERR_DIRECCION_RIESGO_EXISTE THEN 'La solicitud ya tiene direccion de riesgo. Use la modificacion de datos.'
      WHEN C_ERR_HOGAR_SIN_ASISTENCIA THEN 'La ciudad no tiene servicio de asistencia para el anexo de hogar.'
      WHEN C_ERR_SOLICITUD_NO_ASEGURADA THEN 'La solicitud no esta asegurada.'
      WHEN C_ERR_CANON_SINIESTRADA THEN 'La solicitud esta siniestrada y el canon no puede aumentar.'
      WHEN C_ERR_CANON_REESTUDIO THEN 'El aumento del canon supera el porcentaje permitido y requiere aceptar el reestudio.'
      WHEN C_ERR_CP_MAS_DE_UN_ANIO THEN 'No hay devolucion cuando han pasado doce meses o mas desde el ingreso.'
      WHEN C_ERR_CP_CON_SINIESTRO THEN 'No hay devolucion cuando existen siniestros.'
      WHEN C_ERR_REINGRESO_NO_ASEGURADA THEN 'El amparo no ha estado asegurado.'
      WHEN C_ERR_REINGRESO_MAS_DE_UN_ANIO THEN 'El retiro tiene mas de un anio y no admite reingreso.'
      WHEN C_ERR_REINGRESO_RETIRO_AUTOMATICO THEN 'La solicitud tiene retiro automatico y no admite reingreso.'
      WHEN C_ERR_CLIENTE_RESTRINGIDO THEN 'El cliente esta restringido.'
      WHEN C_ERR_CESION_SIN_ASISTENCIA THEN 'La poliza destino no tiene asistencia.'
      WHEN C_ERR_CERTIFICADO_PERIODO_ANTERIOR THEN 'El certificado corresponde a un periodo anterior.'
      WHEN C_ERR_DOS_POLIZAS THEN 'La solicitud esta registrada en dos polizas.'
      WHEN C_ERR_REGISTROS_DUPLICADOS THEN 'Existe mas de un registro para la solicitud.'
      WHEN C_ERR_AUMENTO_INDEMNIZACION THEN 'El aumento no esta permitido desde indemnizaciones.'
      WHEN C_ERR_RECHAZO_VALIDACION THEN 'La validacion de la novedad rechazo la operacion.'
      WHEN C_ERR_RECHAZO_NO_CONFIRMADO THEN 'La novedad tiene una advertencia que no fue confirmada.'
      WHEN C_ERR_TRANSACCION_ABORTADA THEN 'La operacion fue abortada y se deshicieron los cambios.'
      WHEN C_ERR_RUTINA_RECHAZA THEN 'La rutina de negocio rechazo la operacion.'
      WHEN C_NTF_CONVENIO THEN 'La solicitud ingreso por convenio vigente.'
      WHEN C_NTF_CESION_SIN_TASAS_CONVENIO THEN 'La cesion no toma las tasas del convenio.'
      WHEN C_NTF_AMPARO_NO_ASEGURADO THEN 'El amparo no tiene valor asegurado vigente.'
      WHEN C_NTF_SIN_FECHA_INGRESO THEN 'No se encontro la fecha de ingreso.'
      WHEN C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO THEN 'No se encontro el nombre de la poliza.'
      WHEN C_NTF_ACTUALIZA_SINIESTROS THEN 'Se actualizaron los siniestros de la solicitud.'
      WHEN C_NTF_AUMENTO_SIN_CAMBIOS THEN 'No hay cambios en los valores. No se realizo el aumento.'
      WHEN C_NTF_RECHAZO_REGISTRADO THEN 'La novedad fue rechazada y el rechazo quedo registrado.'
      WHEN C_NTF_AUMENTO_HOGAR THEN 'El valor asegurado del hogar cambio.'
      WHEN C_NTF_SUSPENDIDO_OTRA_CAUSAL THEN 'El pago queda suspendido por otra causal.'
      WHEN C_NTF_SUSPENSION_ADVERTENCIA THEN 'La suspension de pagos devolvio una advertencia.'
      WHEN C_NTF_SOLICITUD_SINIESTRADA THEN 'La solicitud esta siniestrada.'
      WHEN C_NTF_MENSAJE_RESTRINGIDO THEN 'La rutina informo que el cliente esta restringido.'
      WHEN C_ERR_RUTINA_NO_DISPONIBLE THEN 'Una rutina de la base de datos no esta disponible. Intente mas tarde.'
      WHEN C_ERR_VALOR_PRIMA_NO_DISPONIBLE THEN 'El calculo del valor de la prima no esta disponible.'
      WHEN C_ERR_CONSULTA THEN 'Error al consultar la informacion.'
      WHEN C_ERR_PERSISTENCIA THEN 'Error al guardar la informacion.'
      WHEN C_ERR_REGISTRAR_RECHAZO THEN 'No se pudo registrar el rechazo de la novedad. Consulte al administrador del sistema.'
      WHEN C_ERR_CREAR_CERTIFICADO THEN 'No se pudo crear el certificado de la poliza.'
      WHEN C_ERR_BORRAR_VIGENTES THEN 'No se pudieron borrar los registros vigentes de la solicitud.'
      WHEN C_ERR_GRABAR_NOVEDAD THEN 'No se pudo grabar la novedad.'
      WHEN C_ERR_CREAR_DATOS_CONTRATO THEN 'No se pudieron crear los datos del contrato.'
      WHEN C_ERR_AMPARO_HOGAR THEN 'No se pudo procesar el amparo de hogar.'
      WHEN C_ERR_INESPERADO THEN 'Error interno. Contacte al administrador del sistema.'
      ELSE 'Resultado no catalogado.'
    END;
  END FUN_MENSAJE;

  /*
   * Devuelve el prefijo del mensaje de rechazo segun la novedad de la operacion.
   * Reglas: ninguna (utilidad comun).
   * Origen: INGRESO_SEGURO, AUMENTO_SEGURO, CAMBIO_INMUEBLE y RETIRO_SEGURO de la forma (MOSTRAR_MENSAJE).
   * @param P_NOVEDAD Novedad de la operacion.
   * @return Prefijo del mensaje de rechazo.
   */
  FUNCTION FUN_PREFIJO_RECHAZO(P_NOVEDAD IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN CASE P_NOVEDAD
      WHEN C_NOV_INGRESO THEN C_PREFIJO_INGRESO
      WHEN C_NOV_AUMENTO THEN C_PREFIJO_AUMENTO
      WHEN C_NOV_CAMBIO_INMUEBLE THEN C_PREFIJO_CAMBIO
      WHEN C_NOV_RETIRO THEN C_PREFIJO_RETIRO
      WHEN C_NOV_RETIRO_CUOTA THEN C_PREFIJO_RETIRO
      ELSE C_PREFIJO_GENERICO
    END;
  END FUN_PREFIJO_RECHAZO;

  /*
   * Indica si el mensaje de una rutina contiene 'restringido'. Ese mensaje se
   * trata como informativo y no detiene la operacion.
   * RN-NEW-42: un MENSAJE que contenga 'restringido' es informativo.
   * Origen: INGRESO_SEGURO de la forma (IF MENSAJE LIKE '%restringido%').
   * @param P_MENSAJE Mensaje devuelto por la rutina.
   * @return TRUE si el mensaje contiene 'restringido'.
   */
  FUNCTION FUN_ES_MENSAJE_RESTRINGIDO(P_MENSAJE IN VARCHAR2) RETURN BOOLEAN IS
  BEGIN
    RETURN P_MENSAJE IS NOT NULL AND LOWER(P_MENSAJE) LIKE C_TEXTO_RESTRINGIDO;
  END FUN_ES_MENSAJE_RESTRINGIDO;

  /*
   * Devuelve el primer dia del mes de una fecha.
   * Reglas: ninguna (utilidad comun).
   * Origen: manejo de periodos (TO_DATE('01'||PERIODO,'DDMMYYYY')) de la forma.
   * @param P_FECHA Fecha de referencia.
   * @return TRUNC(fecha, 'MM'), o NULL si la fecha es nula.
   */
  FUNCTION FUN_PRIMER_DIA_MES(P_FECHA IN DATE) RETURN DATE IS
  BEGIN
    RETURN TRUNC(P_FECHA, 'MM');
  END FUN_PRIMER_DIA_MES;

  /*
   * Devuelve la fecha sin hora mas la hora actual del dia.
   * RN-NEW-36: la fecha de la novedad de ingreso se guarda con la hora actual.
   * RN-NEW-64: la fecha de la novedad de aumento se guarda con la hora actual.
   * Origen: INGRESO_SEGURO y AUMENTO_SEGURO de la forma (MABO 01/2019).
   * @param P_FECHA Fecha de la novedad.
   * @return TRUNC(fecha) + (SYSDATE - TRUNC(SYSDATE)), o NULL si la fecha es nula.
   */
  FUNCTION FUN_FECHA_CON_HORA_ACTUAL(P_FECHA IN DATE) RETURN DATE IS
  BEGIN
    RETURN TRUNC(P_FECHA) + (SYSDATE - TRUNC(SYSDATE));
  END FUN_FECHA_CON_HORA_ACTUAL;

  /*
   * Indica si el contexto ya tiene un resultado de error (codigo distinto de
   * OK y de notificacion).
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (control de flujo por resultado).
   * @param P_CTX Contexto de la operacion.
   * @return TRUE si el resultado es un error.
   */
  FUNCTION FUN_HAY_ERROR(P_CTX IN T_CONTEXTO) RETURN BOOLEAN IS
    V_CODIGO PLS_INTEGER := NVL(P_CTX.RESULTADO.CODIGO, C_OK);
  BEGIN
    RETURN V_CODIGO <> C_OK
       AND V_CODIGO NOT BETWEEN C_NTF_CONVENIO AND C_NTF_MENSAJE_RESTRINGIDO;
  END FUN_HAY_ERROR;

  /*
   * Crea el contexto de la operacion con el resultado en OK y copia usuario,
   * solicitud, modulo, amparo y valores de la entrada.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (contexto de operacion que reemplaza GLOBAL y PARAMETER de la forma).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_NOVEDAD Novedad que ejecuta la operacion.
   * @param P_CTX     Contexto inicializado (salida).
   */
  PROCEDURE PRC_INICIAR_CONTEXTO(P_ENTRADA IN T_ENTRADA,
                                 P_NOVEDAD IN VARCHAR2,
                                 P_CTX     OUT T_CONTEXTO) IS
    V_VACIO T_CONTEXTO;
  BEGIN
    P_CTX := V_VACIO;
    P_CTX.RESULTADO.CODIGO    := C_OK;
    P_CTX.RESULTADO.ESTADO    := C_ESTADO_OK;
    P_CTX.RESULTADO.CATEGORIA := C_CAT_OK;
    P_CTX.RESULTADO.MENSAJE   := NULL;
    P_CTX.RESULTADO.REGLA     := NULL;
    P_CTX.USUARIO         := P_ENTRADA.P_USUARIO;
    P_CTX.MODULO          := P_ENTRADA.P_CODIGO_MODULO;
    P_CTX.SOLICITUD       := P_ENTRADA.P_SOLICITUD;
    P_CTX.AMPARO          := P_ENTRADA.P_AMPARO;
    P_CTX.VALORES         := P_ENTRADA.P_VALORES;
    P_CTX.NOVEDAD         := P_NOVEDAD;
    P_CTX.NOVEDAD_ENVIADA := P_NOVEDAD;
    P_CTX.CLASE_POLIZA    := C_CNF_CLASE_POLIZA;
    P_CTX.RAMO            := C_CNF_RAMO;
    P_CTX.TASA_ESPECIAL   := C_BANDERA_NO;
    P_CTX.BANDERA_NVD_2   := C_BANDERA_SI;
    P_CTX.BANDERA_NVD_3   := C_BANDERA_N;
  END PRC_INICIAR_CONTEXTO;

  /*
   * Deja el resultado en OK con el mensaje de exito. Si hay avisos acumulados,
   * el codigo es el del ultimo aviso (notificacion) y el mensaje los incluye.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (resultado de las operaciones publicas).
   * @param P_CTX     Contexto de la operacion.
   * @param P_MENSAJE Mensaje de exito de la operacion.
   */
  PROCEDURE PRC_SET_OK(P_CTX IN OUT T_CONTEXTO, P_MENSAJE IN VARCHAR2) IS
  BEGIN
    IF NVL(P_CTX.ULTIMO_AVISO, C_OK) <> C_OK THEN
      P_CTX.RESULTADO.CODIGO := P_CTX.ULTIMO_AVISO;
      P_CTX.RESULTADO.ESTADO := C_ESTADO_AVISO;
      P_CTX.RESULTADO.REGLA  := P_CTX.REGLA_AVISO;
      P_CTX.RESULTADO.MENSAJE := SUBSTR(P_MENSAJE || ' ' || P_CTX.AVISOS, 1, C_MAX_MENSAJE);
    ELSE
      P_CTX.RESULTADO.CODIGO := C_OK;
      P_CTX.RESULTADO.ESTADO := C_ESTADO_OK;
      P_CTX.RESULTADO.REGLA  := NULL;
      P_CTX.RESULTADO.MENSAJE := SUBSTR(P_MENSAJE, 1, C_MAX_MENSAJE);
    END IF;
    P_CTX.RESULTADO.CATEGORIA := FUN_CATEGORIA(P_CTX.RESULTADO.CODIGO);
  END PRC_SET_OK;

  /*
   * Deja el resultado en error con el codigo, el mensaje saneado mas el
   * complemento del contexto y la regla. Conserva el primer error.
   * Reglas: ninguna (utilidad comun).
   * Origen: MOSTRAR_MENSAJE(..., 'E', TRUE) de la forma (rechazo con raise).
   * @param P_CTX    Contexto de la operacion.
   * @param P_CODIGO Codigo de error C_ERR_*.
   * @param P_REGLA  Regla RN-xx que origina el error.
   */
  PROCEDURE PRC_SET_ERROR(P_CTX    IN OUT T_CONTEXTO,
                          P_CODIGO IN     PLS_INTEGER,
                          P_REGLA  IN     VARCHAR2) IS
    V_CODIGO_ACTUAL PLS_INTEGER := NVL(P_CTX.RESULTADO.CODIGO, C_OK);
  BEGIN
    IF V_CODIGO_ACTUAL <> C_OK
       AND V_CODIGO_ACTUAL NOT BETWEEN C_NTF_CONVENIO AND C_NTF_MENSAJE_RESTRINGIDO THEN
      PRC_LOG(P_REGLA, 'error omitido ' || P_CODIGO || ' (se conserva ' || V_CODIGO_ACTUAL || ')');
      RETURN;
    END IF;
    P_CTX.RESULTADO.CODIGO    := P_CODIGO;
    P_CTX.RESULTADO.ESTADO    := C_ESTADO_ERROR;
    P_CTX.RESULTADO.CATEGORIA := FUN_CATEGORIA(P_CODIGO);
    P_CTX.RESULTADO.REGLA     := P_REGLA;
    P_CTX.RESULTADO.MENSAJE   := SUBSTR(FUN_MENSAJE(P_CODIGO)
                                  || CASE WHEN P_CTX.COMPLEMENTO IS NOT NULL
                                          THEN ' ' || P_CTX.COMPLEMENTO END,
                                        1, C_MAX_MENSAJE);
    PRC_LOG(P_REGLA, 'codigo ' || P_CODIGO || ' ' || P_CTX.COMPLEMENTO);
  END PRC_SET_ERROR;

  /*
   * Agrega una notificacion al contexto sin detener la operacion. Consume el
   * complemento del contexto y lo deja en blanco.
   * Reglas: ninguna (utilidad comun).
   * Origen: MOSTRAR_MENSAJE(..., 'I', FALSE) de la forma (mensaje informativo sin raise).
   * @param P_CTX    Contexto de la operacion.
   * @param P_CODIGO Codigo de notificacion C_NTF_*.
   * @param P_REGLA  Regla RN-xx que origina el aviso.
   */
  PROCEDURE PRC_AGREGAR_AVISO(P_CTX    IN OUT T_CONTEXTO,
                              P_CODIGO IN     PLS_INTEGER,
                              P_REGLA  IN     VARCHAR2) IS
    V_AVISO VARCHAR2(600);
  BEGIN
    V_AVISO := FUN_MENSAJE(P_CODIGO)
               || CASE WHEN P_CTX.COMPLEMENTO IS NOT NULL THEN ' ' || P_CTX.COMPLEMENTO END;
    P_CTX.AVISOS := SUBSTR(CASE WHEN P_CTX.AVISOS IS NOT NULL THEN P_CTX.AVISOS || ' ' END
                           || V_AVISO,
                           1, C_MAX_AVISOS);
    P_CTX.ULTIMO_AVISO := P_CODIGO;
    P_CTX.REGLA_AVISO  := P_REGLA;
    P_CTX.COMPLEMENTO  := NULL;
    PRC_LOG(P_REGLA, 'aviso ' || P_CODIGO);
  END PRC_AGREGAR_AVISO;

  /*
   * Convierte una excepcion en resultado: -3114, -3113, -4068 y -6508 se
   * informan como rutina no disponible; el resto como error inesperado.
   * El SQLERRM solo se registra en el log.
   * Reglas: ninguna (utilidad comun).
   * Origen: estandar del equipo (la capa publica nunca propaga excepciones).
   * @param P_CTX     Contexto de la operacion.
   * @param P_REGLA   Regla o procedimiento donde ocurrio la excepcion.
   * @param P_SQLCODE Codigo SQLCODE de la excepcion capturada.
   */
  PROCEDURE PRC_TRATAR_EXCEPCION(P_CTX     IN OUT T_CONTEXTO,
                                 P_REGLA   IN     VARCHAR2,
                                 P_SQLCODE IN     PLS_INTEGER) IS
  BEGIN
    PRC_LOG(P_REGLA, 'SQLCODE ' || P_SQLCODE || ' ' || SQLERRM);
    IF P_SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_NO_DISPONIBLE, P_REGLA);
    ELSE
      PRC_SET_ERROR(P_CTX, C_ERR_INESPERADO, P_REGLA);
    END IF;
  END PRC_TRATAR_EXCEPCION;

  /* ======================================================================
     SECCION 2: validacion de entrada, carga de datos de la solicitud, la
     poliza, el amparo y calculo del periodo. Ningun procedimiento escribe.
     ====================================================================== */

  /*
   * Valida usuario, solicitud, modulo y novedad obligatorios y que la novedad sea una de las conocidas.
   * RN-045: la solicitud es obligatoria.
   * RN-044: la novedad es obligatoria.
   * RN-NEW-28: el modulo y la novedad deben pertenecer a los valores conocidos.
   * Origen: WHEN-NEW-BLOCK-INSTANCE (SES), KEY-NEXT-ITEM (SLC.SOLICITUD) y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF TRIM(P_ENTRADA.P_USUARIO) IS NULL THEN
      P_CTX.COMPLEMENTO := 'Campo: P_USUARIO.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-28');
    ELSIF P_ENTRADA.P_SOLICITUD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NULA, 'RN-045');
    ELSIF P_ENTRADA.P_SOLICITUD <= 0 THEN
      P_CTX.COMPLEMENTO := 'Campo: P_SOLICITUD.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-045');
    ELSIF P_ENTRADA.P_CODIGO_MODULO IS NULL
       OR P_ENTRADA.P_CODIGO_MODULO NOT IN (C_CNF_MODULO_OPERACION, C_CNF_MODULO_INDEMNIZACION) THEN
      P_CTX.COMPLEMENTO := 'Campo: P_CODIGO_MODULO.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-28');
    ELSIF P_CTX.NOVEDAD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NULA, 'RN-044');
    ELSIF P_CTX.NOVEDAD NOT IN (C_NOV_INGRESO, C_NOV_RETIRO, C_NOV_MODIFICACION, C_NOV_AUMENTO,
                                C_NOV_REINGRESO, C_NOV_CESION, C_NOV_CAMBIO_INMUEBLE,
                                C_NOV_DEVOLUCION, C_NOV_DEVOLUCION_POLIZA, C_NOV_RETIRO_CUOTA,
                                C_NOV_DIRECCION) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_DESCONOCIDA, 'RN-NEW-28');
    END IF;
    P_CTX.COMPLEMENTO := NULL;
  END PRC_VALIDAR_ENTRADA_BASICA;

  /*
   * Restringe la novedad segun el modulo del consumidor. Con modulo '3' (Indemnizacion) solo se permiten
   * aumento (04) y devolucion por poliza (10). Las demas novedades exigen modulo '2' (Operacion).
   * RN-001: con modulo '3' se rechazan ingreso, retiro, reingreso, cesion, cambio de inmueble y devolucion.
   * RN-NEW-25, RN-NEW-26, RN-NEW-31: ingreso, retiro y modificacion exigen modulo '2'.
   * RN-NEW-28: retiro de cuota, direccion y las demas novedades exigen modulo '2' (decision D-03).
   * Origen: WHEN-NEW-BLOCK-INSTANCE (CONTROL) y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_MODULO(P_ENTRADA IN T_ENTRADA,
                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ENTRADA.P_CODIGO_MODULO = C_CNF_MODULO_INDEMNIZACION
       AND P_CTX.NOVEDAD NOT IN (C_NOV_AUMENTO, C_NOV_DEVOLUCION_POLIZA) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_MODULO_NO_PERMITIDO,
                    CASE WHEN P_CTX.NOVEDAD IN (C_NOV_INGRESO, C_NOV_RETIRO, C_NOV_REINGRESO,
                                                C_NOV_CESION, C_NOV_CAMBIO_INMUEBLE, C_NOV_DEVOLUCION)
                         THEN 'RN-001'
                         ELSE 'RN-NEW-28'
                    END);
    END IF;
  END PRC_VALIDAR_MODULO;

  /*
   * Verifica la clase de poliza y carga poliza, destino, tipo de inmueble, arrendatario, canon, cuota,
   * limites y estrategia de la solicitud de estudio. Si no hay fila deja la poliza en nulo para que la
   * resuelva PRC_BUSCAR_SOLICITUD_ASEGURADA.
   * RN-NEW-04: carga de datos de la solicitud desde SLCTDES_ESTDIOS, DIRECCIONES 'E' y ARRNDTRIOS.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga la solicitud).
   */
  PROCEDURE PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA                 CONSTANT VARCHAR2(30) := 'RN-NEW-04';
    C_TIPO_DIRECCION_ESTUDIO CONSTANT VARCHAR2(1) := 'E';
    C_TIPO_SOLICITUD_PREVIA CONSTANT VARCHAR2(2)  := 'PR';
    V_DESCRIPCION_CLASE     CLSE_PLZAS.CPZ_DSCRPCION%TYPE;
  BEGIN
    BEGIN
      SELECT CPZ_DSCRPCION
        INTO V_DESCRIPCION_CLASE
        FROM CLSE_PLZAS
       WHERE CPZ_CDGO = P_CTX.CLASE_POLIZA
         AND CPZ_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_LOG(C_REGLA, 'clase de poliza ' || P_CTX.CLASE_POLIZA || ' sin registro en CLSE_PLZAS');
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
        RETURN;
    END;

    SELECT S.SES_NMRO_PLZA,
           S.SES_DSTNO_INMBLE,
           S.SES_TPO_INMBLE,
           ADMSISA.PK_TERCEROS.F_NOMBRES(A.ARR_NMRO_IDNTFCCION, A.ARR_TPO_IDNTFCCION),
           S.SES_CNON_ARRNDMNTO,
           S.SES_CTA_ADMNSTRCION,
           A.ARR_NMRO_IDNTFCCION,
           A.ARR_TPO_IDNTFCCION,
           S.SES_LMTE_CBRTRA,
           S.SES_LMTE_INDMNZCON,
           S.SES_ESTRATEGIA
      INTO P_CTX.POLIZA,
           P_CTX.DESTINO_INMUEBLE,
           P_CTX.TIPO_INMUEBLE,
           P_CTX.NOMBRE_ARRENDATARIO,
           P_CTX.CANON,
           P_CTX.CUOTA,
           P_CTX.NUMERO_ID_ARRENDATARIO,
           P_CTX.TIPO_ID_ARRENDATARIO,
           P_CTX.LIMITE_COBERTURA,
           P_CTX.LIMITE_INDEMNIZACION,
           P_CTX.ESTRATEGIA
      FROM SLCTDES_ESTDIOS S
     INNER JOIN ARRNDTRIOS A ON A.ARR_SES_NMRO = S.SES_NMRO
     INNER JOIN DIRECCIONES D ON D.DI_SOLICITUD = S.SES_NMRO
     WHERE S.SES_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND S.SES_TPO_SLCTUD <> C_TIPO_SOLICITUD_PREVIA
       AND A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
       AND D.DI_TPO_DRCCION = C_TIPO_DIRECCION_ESTUDIO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.POLIZA := NULL;
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_SOLICITUD_ESTUDIO;

  /*
   * Si la solicitud no esta en SLCTDES_ESTDIOS la busca en RSGOS_VGNTES y luego en RSGOS_RCBOS y toma de
   * ahi la poliza. Si no esta en ninguna rechaza. Si hay mas de un registro rechaza.
   * RN-NEW-05: la solicitud debe existir como estudio, riesgo vigente o riesgo retirado.
   * Origen: DESPLEGAR_DATOS de la forma (NO_DATA_FOUND y TOO_MANY_ROWS de la carga de la solicitud).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (completa la poliza o el resultado).
   */
  PROCEDURE PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-05';
  BEGIN
    IF FUN_HAY_ERROR(P_CTX) OR P_CTX.POLIZA IS NOT NULL THEN
      RETURN;
    END IF;
    BEGIN
      SELECT RVI_NMRO_PLZA
        INTO P_CTX.POLIZA
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          -- Se ordena antes de limitar para tomar el riesgo retirado mas reciente.
          SELECT RIR_NMRO_PLZA
            INTO P_CTX.POLIZA
            FROM (SELECT R.RIR_NMRO_PLZA
                    FROM RSGOS_RCBOS R
                   WHERE R.RIR_NMRO_ITEM = P_CTX.SOLICITUD
                   ORDER BY R.RIR_FCHA_MDFCCION DESC)
           WHERE ROWNUM = 1;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_EXISTE, C_REGLA);
        END;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_BUSCAR_SOLICITUD_ASEGURADA;

  /*
   * Carga de PLZAS (poliza colectiva) estado, tipo, tipo de riesgo, asistencia, NIT, sucursal y compania.
   * Sin fila rechaza (decision D-01). Sucursal y compania salen de la poliza, no del llamador.
   * RN-NEW-08: la poliza de la solicitud debe existir como poliza colectiva.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga los datos de la poliza).
   */
  PROCEDURE PRC_CARGAR_POLIZA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-08';
  BEGIN
    IF P_CTX.POLIZA IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
      RETURN;
    END IF;
    SELECT POL_ESTADO_PLZA,
           POL_TPOPLZA,
           POL_TPORSGO,
           POL_ASSTNCIA,
           POL_PRS_NMRO_IDNTFCCION,
           POL_SUC_CDGO,
           POL_SUC_CIA_CDGO
      INTO P_CTX.ESTADO_POLIZA,
           P_CTX.TIPO_POLIZA,
           P_CTX.TIPO_RIESGO,
           P_CTX.ASISTENCIA,
           P_CTX.NIT_POLIZA,
           P_CTX.SUCURSAL,
           P_CTX.COMPANIA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO
       AND POL_TPOPLZA = C_CNF_TIPO_POLIZA_COLECTIVA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_POLIZA;

  /*
   * Carga el nombre y el estado de la poliza por clase y ramo. Si no la encuentra agrega un aviso.
   * RN-NEW-11: nombre de la poliza con PK_TERCEROS.F_NOMBRES.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga nombre y estado de la poliza).
   */
  PROCEDURE PRC_CARGAR_NOMBRE_POLIZA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-11';
  BEGIN
    IF P_CTX.POLIZA IS NULL THEN
      RETURN;
    END IF;
    SELECT ADMSISA.PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION, POL_PRS_TPO_IDNTFCCION),
           POL_ESTADO_PLZA
      INTO P_CTX.NOMBRE_POLIZA,
           P_CTX.ESTADO_POLIZA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_NOMBRE_POLIZA;

  /*
   * Carga ciudad, direccion, estrato, nombre de ciudad y area de la direccion de riesgo ('R'); si no existe
   * usa la de estudio ('E'); si no, la direccion por ARRNDTRIOS. Si la direccion sigue nula la lee de 'R'
   * sin ciudad. Marca TIENE_DIRECCION_R cuando la direccion cargada es la de riesgo.
   * RN-NEW-06: carga de la direccion de riesgo con respaldo en la de estudio.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga la direccion).
   */
  PROCEDURE PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA            CONSTANT VARCHAR2(30) := 'RN-NEW-06';
    C_DIRECCION_RIESGO CONSTANT VARCHAR2(1)  := 'R';
    C_DIRECCION_ESTUDIO CONSTANT VARCHAR2(1) := 'E';
    V_TIPO_DIRECCION   DIRECCIONES.DI_TPO_DRCCION%TYPE;
  BEGIN
    BEGIN
      -- Se ordena por tipo descendente para preferir la 'R' sobre la 'E'.
      SELECT DI_TPO_DRCCION, DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA
        INTO V_TIPO_DIRECCION, P_CTX.CIUDAD, P_CTX.DIRECCION, P_CTX.ESTRATO,
             P_CTX.NOMBRE_CIUDAD, P_CTX.AREA
        FROM (SELECT D.DI_TPO_DRCCION, D.DI_DIVPOL_CODIGO, D.DI_DIRECCION, D.DI_ESTRTO,
                     V.NOM_CIU, D.DI_AREA
                FROM DIRECCIONES D
               INNER JOIN V_DIVISION_POLITICAS V ON V.CODAZZI_CIU = D.DI_DIVPOL_CODIGO
               WHERE D.DI_SOLICITUD = P_CTX.SOLICITUD
                 AND D.DI_TPO_DRCCION IN (C_DIRECCION_RIESGO, C_DIRECCION_ESTUDIO)
               ORDER BY D.DI_TPO_DRCCION DESC)
       WHERE ROWNUM = 1;
      P_CTX.TIENE_DIRECCION_R := (V_TIPO_DIRECCION = C_DIRECCION_RIESGO);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT DI_TPO_DRCCION, DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA
            INTO V_TIPO_DIRECCION, P_CTX.CIUDAD, P_CTX.DIRECCION, P_CTX.ESTRATO,
                 P_CTX.NOMBRE_CIUDAD, P_CTX.AREA
            FROM (SELECT D.DI_TPO_DRCCION, D.DI_DIVPOL_CODIGO, D.DI_DIRECCION, D.DI_ESTRTO,
                         V.NOM_CIU, D.DI_AREA
                    FROM ARRNDTRIOS A
                   INNER JOIN DIRECCIONES D ON D.DI_SOLICITUD = A.ARR_SES_NMRO
                   INNER JOIN V_DIVISION_POLITICAS V ON V.CODAZZI_CIU = D.DI_DIVPOL_CODIGO
                   WHERE A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
                   ORDER BY D.DI_TPO_DRCCION DESC)
           WHERE ROWNUM = 1;
          P_CTX.TIENE_DIRECCION_R := (V_TIPO_DIRECCION = C_DIRECCION_RIESGO);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            P_CTX.CIUDAD := NULL;
            P_CTX.DIRECCION := NULL;
            P_CTX.ESTRATO := NULL;
            P_CTX.NOMBRE_CIUDAD := NULL;
            P_CTX.AREA := NULL;
        END;
    END;

    IF P_CTX.DIRECCION IS NULL THEN
      BEGIN
        SELECT D.DI_DIRECCION, D.DI_AREA
          INTO P_CTX.DIRECCION, P_CTX.AREA
          FROM DIRECCIONES D
         INNER JOIN ARRNDTRIOS A ON A.ARR_SES_NMRO = D.DI_SOLICITUD
         WHERE A.ARR_NMRO_SLCTUD = P_CTX.SOLICITUD
           AND D.DI_TPO_DRCCION = C_DIRECCION_RIESGO
           AND ROWNUM = 1;
        P_CTX.TIENE_DIRECCION_R := TRUE;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          P_CTX.DIRECCION := NULL;
      END;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_DIRECCION_RIESGO;

  /*
   * Resuelve los significados de los dominios TIPO_INMUEBLE y DESTINO_INMUEBLE en CG_REF_CODES.
   * RN-NEW-06: descripcion del tipo y del destino del inmueble.
   * Origen: DESPLEGAR_DATOS de la forma (CGDV$CHK_CHAR_REF_CODES).
   * @param P_CTX Contexto de la operacion (carga las descripciones).
   */
  PROCEDURE PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(30)  := 'RN-NEW-06';
    C_DOMINIO_TIPO   CONSTANT VARCHAR2(30)  := 'TIPO_INMUEBLE';
    C_DOMINIO_DESTINO CONSTANT VARCHAR2(30) := 'DESTINO_INMUEBLE';
  BEGIN
    P_CTX.DESCRIPCION_TIPO := NULL;
    P_CTX.DESCRIPCION_DESTINO := NULL;
    IF P_CTX.TIPO_INMUEBLE IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.DESCRIPCION_TIPO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_TIPO
         AND RV_LOW_VALUE = P_CTX.TIPO_INMUEBLE;
    END IF;
    IF P_CTX.DESTINO_INMUEBLE IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.DESCRIPCION_DESTINO
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_DESTINO
         AND RV_LOW_VALUE = P_CTX.DESTINO_INMUEBLE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_DOMINIOS_INMUEBLE;

  /*
   * Si la solicitud no tiene direccion de riesgo, de estudio ni por ARRNDTRIOS: con novedad 17 y modulo '2'
   * continua (la entrada debe traer la direccion); en cualquier otro caso rechaza.
   * RN-005: la direccion de riesgo debe existir salvo en el ingreso de la direccion (novedad 17).
   * Origen: DESPLEGAR_DATOS de la forma (NO_DATA_FOUND de la consulta de direcciones).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (resultado).
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-005';
  BEGIN
    IF P_CTX.DIRECCION IS NOT NULL OR P_CTX.CIUDAD IS NOT NULL THEN
      RETURN;
    END IF;
    IF P_CTX.NOVEDAD = C_NOV_DIRECCION
       AND P_ENTRADA.P_CODIGO_MODULO = C_CNF_MODULO_OPERACION THEN
      IF P_ENTRADA.P_DIRECCION IS NULL AND P_ENTRADA.P_CIUDAD IS NULL THEN
        PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_NULA, C_REGLA);
      END IF;
    ELSE
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_REQUERIDA, C_REGLA);
    END IF;
  END PRC_VALIDAR_DIRECCION_EXISTE;

  /*
   * Carga el arrendatario vigente (RSGOS_VGNTES) o, si no hay y la novedad no es ingreso, el ultimo retirado
   * (RSGOS_RCBOS). Con novedad de ingreso conserva el arrendatario de ARRNDTRIOS ya cargado.
   * RN-NEW-07: arrendatario vigente o ultimo retirado; dos polizas rechaza.
   * Origen: DESPLEGAR_DATOS de la forma (TRAER EL INQUILINO VIGENTE).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga el arrendatario, la poliza y la fecha de ingreso).
   */
  PROCEDURE PRC_CARGAR_ARRENDATARIO(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-07';
  BEGIN
    BEGIN
      SELECT RVI_PRS_NMRO_IDNTFCCION,
             RVI_PRS_TPO_IDNTFCCION,
             ADMSISA.PK_TERCEROS.F_NOMBRES(RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION),
             RVI_NMRO_PLZA,
             RVI_FCHA_DSDE_ACTUAL
        INTO P_CTX.NUMERO_ID_ARRENDATARIO,
             P_CTX.TIPO_ID_ARRENDATARIO,
             P_CTX.NOMBRE_ARRENDATARIO,
             P_CTX.POLIZA,
             P_CTX.FECHA_INGRESO
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVI_NMRO_PLZA = P_CTX.POLIZA
         AND RVI_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVI_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        IF P_CTX.NOVEDAD <> C_NOV_INGRESO THEN
          BEGIN
            SELECT R.RIR_NMRO_PLZA,
                   R.RIR_NMRO_IDNTFCCION,
                   R.RIR_TPO_IDNTFCCION,
                   ADMSISA.PK_TERCEROS.F_NOMBRES(R.RIR_NMRO_IDNTFCCION, R.RIR_TPO_IDNTFCCION),
                   R.RIR_FCHA_DSDE_ACTUAL
              INTO P_CTX.POLIZA,
                   P_CTX.NUMERO_ID_ARRENDATARIO,
                   P_CTX.TIPO_ID_ARRENDATARIO,
                   P_CTX.NOMBRE_ARRENDATARIO,
                   P_CTX.FECHA_INGRESO
              FROM RSGOS_RCBOS R
             WHERE R.RIR_NMRO_ITEM = P_CTX.SOLICITUD
               AND R.RIR_CLSE_PLZA = P_CTX.CLASE_POLIZA
               AND R.RIR_RAM_CDGO = P_CTX.RAMO
               AND R.RIR_FCHA_MDFCCION = (SELECT MAX(M.RIR_FCHA_MDFCCION)
                                            FROM RSGOS_RCBOS M
                                           WHERE M.RIR_NMRO_ITEM = P_CTX.SOLICITUD
                                             AND M.RIR_CLSE_PLZA = P_CTX.CLASE_POLIZA
                                             AND M.RIR_RAM_CDGO = P_CTX.RAMO);
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              PRC_LOG(C_REGLA, 'sin arrendatario retirado, se conserva el de ARRNDTRIOS');
          END;
        END IF;
    END;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DOS_POLIZAS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_ARRENDATARIO;

  /*
   * Calcula las banderas del seguro: TIENE_SEGURO si hay fila en RSGOS_VGNTES y TIENE_CUOTA si hay valor
   * vigente distinto de cero para el concepto de la cuota.
   * RN-NEW-02: banderas TIENE_SEGURO y TIENE_CUOTA.
   * Origen: WHEN-VALIDATE-ITEM (SLC.SOLICITUD) de la forma.
   * @param P_CTX Contexto de la operacion (carga las banderas).
   */
  PROCEDURE PRC_CARGAR_BANDERAS_SEGURO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-02';
    V_CONTADOR PLS_INTEGER;
  BEGIN
    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
       AND ROWNUM = 1;
    P_CTX.TIENE_SEGURO := V_CONTADOR > 0;

    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_NMRO_ITEM = P_CTX.SOLICITUD
       AND RVL_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA
       AND RVL_VLOR <> 0
       AND ROWNUM = 1;
    P_CTX.TIENE_CUOTA := V_CONTADOR > 0;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_BANDERAS_SEGURO;

  /*
   * Indica si la solicitud ingreso por convenio vigente y agrega el aviso.
   * RN-NEW-03: convenio vigente (estado 'V' y vigencia no vencida).
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga INGRESO_POR_CONVENIO y el aviso).
   */
  PROCEDURE PRC_CARGAR_CONVENIO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-03';
    V_CONTADOR PLS_INTEGER;
  BEGIN
    -- PENDIENTE: CNV_CONVENIO_PARTICULAR (CODIGO_CONVENIO, VIGENCIA_FIN, ESTADO) no aparece en el bloque de base de datos real.
    SELECT COUNT(1)
      INTO V_CONTADOR
      FROM CNV_RADICACIONES R
     INNER JOIN CNV_CONVENIO_PARTICULAR CP ON CP.CODIGO_CONVENIO = R.CODIGO_CONVENIO
     WHERE R.SOLICITUD = P_CTX.SOLICITUD
       AND TRUNC(NVL(CP.VIGENCIA_FIN, SYSDATE)) >= TRUNC(SYSDATE)
       AND CP.ESTADO = C_CNF_ESTADO_VIGENTE;
    P_CTX.INGRESO_POR_CONVENIO := V_CONTADOR >= 1;
    IF P_CTX.INGRESO_POR_CONVENIO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CONVENIO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_CONVENIO;

  /*
   * Fecha de ingreso del canon (o del amparo adicional): minimo de RSGOS_VGNTES_NVDDES con novedad de ingreso;
   * si es nula el minimo de RSGOS_RCBOS_NVDAD; si es nula RVI_FCHA_DSDE_ACTUAL; si no hay agrega un aviso.
   * RN-NEW-09: fecha de ingreso del amparo del contexto.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO).
   */
  PROCEDURE PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-09';
  BEGIN
    SELECT MIN(RIVN_FCHA_NVDAD)
      INTO P_CTX.FECHA_INGRESO
      FROM RSGOS_VGNTES_NVDDES
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND RIVN_RAM_CDGO = P_CTX.RAMO
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND RIVN_TPO_NVDAD = C_NOV_INGRESO;

    IF P_CTX.FECHA_INGRESO IS NULL THEN
      SELECT MIN(REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_INGRESO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;

    IF P_CTX.FECHA_INGRESO IS NULL THEN
      BEGIN
        SELECT RVI_FCHA_DSDE_ACTUAL
          INTO P_CTX.FECHA_INGRESO
          FROM RSGOS_VGNTES
         WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD
           AND RVI_NMRO_PLZA = P_CTX.POLIZA
           AND RVI_CLSE_PLZA = P_CTX.CLASE_POLIZA
           AND RVI_RAM_CDGO = P_CTX.RAMO;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          P_CTX.FECHA_INGRESO := NULL;
          PRC_AGREGAR_AVISO(P_CTX, C_NTF_SIN_FECHA_INGRESO, C_REGLA);
      END;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHA_INGRESO_CANON;

  /*
   * Fecha de ingreso de la cuota: maximo de RSGOS_VGNTES_NVDDES con el concepto de la cuota; si es nula
   * el maximo de RSGOS_RCBOS_NVDAD. Solo aplica al amparo basico.
   * RN-NEW-09: fecha de ingreso de la cuota.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO_CUOTA).
   */
  PROCEDURE PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-09';
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    SELECT MAX(N.RIVN_FCHA_NVDAD)
      INTO P_CTX.FECHA_INGRESO_CUOTA
      FROM RSGOS_VGNTES_NVDDES N
     INNER JOIN RSGOS_VGNTES_NVLOR V ON V.RVNV_NMRO_ITEM = N.RIVN_NMRO_ITEM
                                    AND V.RVNV_NMRO_PLZA = N.RIVN_NMRO_PLZA
                                    AND V.RVNV_CLSE_PLZA = N.RIVN_CLSE_PLZA
                                    AND V.RVNV_RAM_CDGO = N.RIVN_RAM_CDGO
                                    AND V.RVNV_CDGO_AMPRO = N.RIVN_CDGO_AMPRO
                                    AND V.RVNV_FCHA_NVDAD = N.RIVN_FCHA_NVDAD
     WHERE N.RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND N.RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND N.RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND N.RIVN_RAM_CDGO = P_CTX.RAMO
       AND N.RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND N.RIVN_TPO_NVDAD = C_NOV_INGRESO
       AND V.RVNV_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA;

    IF P_CTX.FECHA_INGRESO_CUOTA IS NULL THEN
      SELECT MAX(REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_INGRESO_CUOTA
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHA_INGRESO_CUOTA;

  /*
   * Fecha del ultimo aumento ('04'), del retiro del amparo ('02', con el concepto del canon si el amparo es
   * el basico) y, para el amparo basico, del retiro de la cuota (minimo, concepto de la cuota).
   * RN-NEW-10: fechas de aumento y de retiro.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_AUMENTO, FECHA_RETIRO y FECHA_RETIRO_CUOTA).
   */
  PROCEDURE PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA    CONSTANT VARCHAR2(30) := 'RN-NEW-10';
    V_CONCEPTO VARCHAR2(2);
  BEGIN
    SELECT MAX(REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_AUMENTO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA
       AND REN_NMRO_PLZA > 0
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_AUMENTO;

    -- PENDIENTE: T_CONTEXTO no tiene campos para la poliza y el periodo del retiro (REN_NMRO_PLZA y REN_FCHA_MDFCCION); RN-NEW-25 debe consultarlos.
    IF P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      V_CONCEPTO := C_CNF_CONCEPTO_CANON;
    END IF;
    SELECT MAX(N.REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD N
     INNER JOIN RSGOS_RCBOS_NVLOR V ON V.RNV_CDGO_AMPRO = N.REN_CDGO_AMPRO
                                  AND V.RNV_NMRO_ITEM = N.REN_NMRO_ITEM
                                  AND V.RNV_NMRO_PLZA = N.REN_NMRO_PLZA
                                  AND V.RNV_CLSE_PLZA = N.REN_CLSE_PLZA
                                  AND V.RNV_RAM_CDGO = N.REN_RAM_CDGO
                                  AND V.RNV_NMRO_CRTFCDO = N.REN_NMRO_CRTFCDO
                                  AND TRUNC(V.RNV_FCHA_NVDAD) = TRUNC(N.REN_FCHA_NVDAD)
     WHERE N.REN_CDGO_AMPRO = P_CTX.AMPARO
       AND N.REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND N.REN_NMRO_PLZA = P_CTX.POLIZA
       AND N.REN_NMRO_PLZA > 0
       AND N.REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND N.REN_RAM_CDGO = P_CTX.RAMO
       AND N.REN_TPO_NVDAD = C_NOV_RETIRO
       AND V.RNV_CNCPTO_VLOR = NVL(V_CONCEPTO, V.RNV_CNCPTO_VLOR);

    IF P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      SELECT MIN(N.REN_FCHA_NVDAD)
        INTO P_CTX.FECHA_RETIRO_CUOTA
        FROM RSGOS_RCBOS_NVDAD N
       INNER JOIN RSGOS_RCBOS_NVLOR V ON V.RNV_CDGO_AMPRO = N.REN_CDGO_AMPRO
                                    AND V.RNV_NMRO_ITEM = N.REN_NMRO_ITEM
                                    AND V.RNV_NMRO_PLZA = N.REN_NMRO_PLZA
                                    AND V.RNV_CLSE_PLZA = N.REN_CLSE_PLZA
                                    AND V.RNV_RAM_CDGO = N.REN_RAM_CDGO
                                    AND V.RNV_NMRO_CRTFCDO = N.REN_NMRO_CRTFCDO
                                    AND V.RNV_FCHA_NVDAD = N.REN_FCHA_NVDAD
       WHERE N.REN_CDGO_AMPRO = P_CTX.AMPARO
         AND N.REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND N.REN_NMRO_PLZA = P_CTX.POLIZA
         AND N.REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND N.REN_RAM_CDGO = P_CTX.RAMO
         AND N.REN_TPO_NVDAD = C_NOV_RETIRO
         AND V.RNV_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_FECHAS_AUMENTO_RETIRO;

  /*
   * Carga los atributos del amparo en AMPROS_PRDCTO (modifica valores, limitacion, tipo, tarificacion externa
   * y estado) y el significado del dominio TIPO_AMPARO. Sin amparo en la entrada usa el amparo basico, que es
   * el que despliega la pantalla.
   * RN-NEW-01: el valor asegurado solo es editable si APR_MDFCA_VLRES = 'S'.
   * Origen: POST-QUERY (AMP) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (carga los atributos del amparo).
   */
  PROCEDURE PRC_CARGAR_AMPARO(P_ENTRADA IN T_ENTRADA,
                              P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA        CONSTANT VARCHAR2(30) := 'RN-NEW-01';
    C_DOMINIO_TIPO CONSTANT VARCHAR2(30) := 'TIPO_AMPARO';
  BEGIN
    IF P_CTX.AMPARO IS NULL THEN
      P_CTX.AMPARO := C_CNF_AMPARO_BASICO;
    END IF;
    SELECT APR_MDFCA_VLRES,
           APR_LMTCION_TPO,
           APR_TPO_AMPRO,
           APR_TRFCION_EXTRNA,
           APR_ESTDO_AMPRO
      INTO P_CTX.AMPARO_MODIFICA_VALORES,
           P_CTX.AMPARO_LIMITACION,
           P_CTX.AMPARO_TIPO,
           P_CTX.AMPARO_TARIFICACION_EXTERNA,
           P_CTX.AMPARO_ESTADO
      FROM AMPROS_PRDCTO
     WHERE APR_CDGO_AMPRO = P_CTX.AMPARO
       AND APR_RAM_CDGO = P_CTX.RAMO;

    P_CTX.AMPARO_DESCRIPCION := NULL;
    IF P_CTX.AMPARO_TIPO IS NOT NULL THEN
      SELECT MIN(RV_MEANING)
        INTO P_CTX.AMPARO_DESCRIPCION
        FROM CG_REF_CODES
       WHERE RV_DOMAIN = C_DOMINIO_TIPO
         AND RV_LOW_VALUE = P_CTX.AMPARO_TIPO;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_NO_EXISTE, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_AMPARO;

  /*
   * Carga el amparo con tarificacion externa (anexo de hogar, sin filtrar por ramo) y su valor asegurado
   * vigente mayor que cero (0 si no existe).
   * RN-NEW-15: amparo de hogar y valor asegurado anterior.
   * Origen: DESPLEGAR_DATOS de la forma (VALOR ASEGURADO DE HOGAR).
   * @param P_CTX Contexto de la operacion (carga AMPARO_HOGAR y VALOR_HOGAR).
   */
  PROCEDURE PRC_CARGAR_AMPARO_HOGAR(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA                CONSTANT VARCHAR2(30) := 'RN-NEW-15';
    C_TARIFICACION_EXTERNA CONSTANT VARCHAR2(1)  := 'S';
  BEGIN
    BEGIN
      SELECT APR_CDGO_AMPRO
        INTO P_CTX.AMPARO_HOGAR
        FROM AMPROS_PRDCTO
       WHERE APR_TRFCION_EXTRNA = C_TARIFICACION_EXTERNA;
    EXCEPTION
      WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
        PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_HOGAR, C_REGLA);
        RETURN;
    END;

    BEGIN
      SELECT RVL_VLOR
        INTO P_CTX.VALOR_HOGAR
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_CDGO_AMPRO = P_CTX.AMPARO_HOGAR
         AND RVL_RAM_CDGO = P_CTX.RAMO
         AND RVL_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVL_VLOR > 0;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        P_CTX.VALOR_HOGAR := 0;
      WHEN TOO_MANY_ROWS THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
    END;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_AMPARO_HOGAR;

  /*
   * Carga los valores del amparo en P_CTX.VALORES: vigentes (RSGOS_VGNTES_AVLOR + VLRES_PRDCTO); si no hay,
   * los ultimos historicos (RSGOS_RCBOS_AVLOR); si no, los conceptos del amparo con valor 0. Conserva el nuevo
   * valor y la fecha de novedad enviados en la entrada para cada concepto y agrega al final los conceptos
   * enviados que no existen en la base. La fecha de novedad por defecto es el periodo (ctx.PERIODO).
   * Con amparo basico sin datos, el nuevo valor del concepto del canon y de la cuota salen de P_CANON y P_CUOTA.
   * RN-NEW-12: carga del bloque de valores del amparo.
   * Origen: DESPLEGAR_DATOS de la forma (cursores VALORES, VALORES_ANTERIORES y CONCEPTOS).
   * @param P_ENTRADA Datos de entrada de la operacion (P_CANON y P_CUOTA).
   * @param P_CTX     Contexto de la operacion (reemplaza VALORES).
   */
  PROCEDURE PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(30) := 'RN-NEW-12';
    C_SI             CONSTANT VARCHAR2(1)  := 'S';
    C_NO             CONSTANT VARCHAR2(1)  := 'N';
    C_TIPO_VALOR_SUMA CONSTANT VARCHAR2(1) := 'S';
    V_ENVIADOS       T_LISTA_VALORES := P_CTX.VALORES;
    V_LISTA          T_LISTA_VALORES;
    V_POS            PLS_INTEGER;
    V_ENCONTRADO     PLS_INTEGER;
  BEGIN
    FOR R IN (SELECT A.RVL_CNCPTO_VLOR, V.VPR_DSCRPCION, A.RVL_VLOR
                FROM RSGOS_VGNTES_AVLOR A
               INNER JOIN VLRES_PRDCTO V ON V.VPR_CDGO = A.RVL_CNCPTO_VLOR
                                        AND V.VPR_RAM_CDGO = A.RVL_RAM_CDGO
               WHERE A.RVL_CDGO_AMPRO = P_CTX.AMPARO
                 AND A.RVL_NMRO_ITEM = P_CTX.SOLICITUD
                 AND A.RVL_NMRO_PLZA = P_CTX.POLIZA
                 AND A.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
                 AND A.RVL_RAM_CDGO = P_CTX.RAMO
               ORDER BY A.RVL_CNCPTO_VLOR) LOOP
      V_POS := V_LISTA.COUNT + 1;
      V_LISTA(V_POS).CONCEPTO      := R.RVL_CNCPTO_VLOR;
      V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
      V_LISTA(V_POS).VALOR_ACTUAL  := R.RVL_VLOR;
      V_LISTA(V_POS).NUEVO_VALOR   := NULL;
      V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
      V_LISTA(V_POS).EDITABLE      := C_SI;
    END LOOP;

    IF V_LISTA.COUNT = 0 THEN
      FOR R IN (SELECT A.RAV_CNCPTO_VLOR, V.VPR_DSCRPCION, A.RAV_VLOR
                  FROM RSGOS_RCBOS_AVLOR A
                 INNER JOIN VLRES_PRDCTO V ON V.VPR_CDGO = A.RAV_CNCPTO_VLOR
                                          AND V.VPR_RAM_CDGO = A.RAV_RAM_CDGO
                 WHERE A.RAV_CDGO_AMPRO = P_CTX.AMPARO
                   AND A.RAV_NMRO_ITEM = P_CTX.SOLICITUD
                   AND A.RAV_CLSE_PLZA = P_CTX.CLASE_POLIZA
                   AND A.RAV_RAM_CDGO = P_CTX.RAMO
                   AND A.RAV_FCHA_MDFCCION = (SELECT MAX(M.RAV_FCHA_MDFCCION)
                                                FROM RSGOS_RCBOS_AVLOR M
                                               WHERE M.RAV_CDGO_AMPRO = A.RAV_CDGO_AMPRO
                                                 AND M.RAV_NMRO_ITEM = A.RAV_NMRO_ITEM
                                                 AND M.RAV_CLSE_PLZA = A.RAV_CLSE_PLZA
                                                 AND M.RAV_RAM_CDGO = A.RAV_RAM_CDGO
                                                 AND M.RAV_CNCPTO_VLOR = A.RAV_CNCPTO_VLOR)
                 ORDER BY A.RAV_CNCPTO_VLOR) LOOP
        V_POS := V_LISTA.COUNT + 1;
        V_LISTA(V_POS).CONCEPTO      := R.RAV_CNCPTO_VLOR;
        V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
        V_LISTA(V_POS).VALOR_ACTUAL  := 0;
        V_LISTA(V_POS).NUEVO_VALOR   := R.RAV_VLOR;
        V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
        V_LISTA(V_POS).EDITABLE      := C_SI;
      END LOOP;
    END IF;

    IF V_LISTA.COUNT = 0 THEN
      -- Los amparos con tarificacion externa dejan el nuevo valor en 0; se calcula despues.
      FOR R IN (SELECT V.VPR_CDGO, V.VPR_DSCRPCION
                  FROM VLRES_PRDCTO V
                 INNER JOIN VLRES_AMPRO_PRDCTO VA ON VA.VAR_CNCPTO_VLOR = V.VPR_CDGO
                 WHERE VA.VAR_RAM_CDGO = P_CTX.RAMO
                   AND VA.VAR_CDGO_AMPRO = P_CTX.AMPARO
                   AND V.VPR_RAM_CDGO = P_CTX.RAMO
                   AND V.VPR_VLOR_BASE <> V.VPR_CDGO
                   AND V.VPR_TPO_VLOR = C_TIPO_VALOR_SUMA
                 ORDER BY V.VPR_CDGO) LOOP
        V_POS := V_LISTA.COUNT + 1;
        V_LISTA(V_POS).CONCEPTO      := R.VPR_CDGO;
        V_LISTA(V_POS).DESCRIPCION   := R.VPR_DSCRPCION;
        V_LISTA(V_POS).VALOR_ACTUAL  := 0;
        V_LISTA(V_POS).NUEVO_VALOR   := CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              AND R.VPR_CDGO = C_CNF_CONCEPTO_CANON THEN P_ENTRADA.P_CANON
                                             WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              AND R.VPR_CDGO = C_CNF_CONCEPTO_CUOTA THEN P_ENTRADA.P_CUOTA
                                             ELSE 0
                                        END;
        V_LISTA(V_POS).FECHA_NOVEDAD := P_CTX.PERIODO;
        V_LISTA(V_POS).EDITABLE      := CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO
                                              OR NVL(P_CTX.AMPARO_MODIFICA_VALORES, C_NO) = C_SI THEN C_SI
                                             ELSE C_NO
                                        END;
      END LOOP;
    END IF;

    -- Se conserva el nuevo valor y la fecha enviados para cada concepto que ya existe en la lista.
    V_POS := V_LISTA.FIRST;
    WHILE V_POS IS NOT NULL LOOP
      V_ENCONTRADO := V_ENVIADOS.FIRST;
      WHILE V_ENCONTRADO IS NOT NULL LOOP
        IF V_ENVIADOS(V_ENCONTRADO).CONCEPTO = V_LISTA(V_POS).CONCEPTO THEN
          V_LISTA(V_POS).NUEVO_VALOR   := V_ENVIADOS(V_ENCONTRADO).NUEVO_VALOR;
          V_LISTA(V_POS).FECHA_NOVEDAD := NVL(V_ENVIADOS(V_ENCONTRADO).FECHA_NOVEDAD, P_CTX.PERIODO);
          V_ENVIADOS.DELETE(V_ENCONTRADO);
          EXIT;
        END IF;
        V_ENCONTRADO := V_ENVIADOS.NEXT(V_ENCONTRADO);
      END LOOP;
      V_POS := V_LISTA.NEXT(V_POS);
    END LOOP;

    V_POS := V_ENVIADOS.FIRST;
    WHILE V_POS IS NOT NULL LOOP
      V_LISTA(V_LISTA.COUNT + 1) := V_ENVIADOS(V_POS);
      V_POS := V_ENVIADOS.NEXT(V_POS);
    END LOOP;
    P_CTX.VALORES := V_LISTA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_VALORES_VIGENTES;

  /*
   * Invoca NOVEDAD_JURIDICO_AMPARO y deja en el contexto si la solicitud esta siniestrada.
   * RN-NEW-53: JURIDICO = 1 indica solicitud siniestrada.
   * Origen: RETIRO_SEGURO de la forma (Juridico := NOVEDAD_JURIDICO_AMPARO(...)).
   * @param P_CTX Contexto de la operacion (carga JURIDICO).
   */
  PROCEDURE PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-53';
  BEGIN
    P_CTX.JURIDICO := NVL(ADMSISA.NOVEDAD_JURIDICO_AMPARO(P_CTX.SOLICITUD, P_CTX.RAMO, P_CTX.AMPARO), 0);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_NOVEDAD_JURIDICA;

  /*
   * Con destino comercial lee de PRMTROS el tipo de aumento (21), el porcentaje (22) y el IVA comercial (23)
   * con los defectos de la configuracion; con otros destinos los deja en nulo.
   * RN-008: parametros comerciales del contrato.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion (carga TIPO_AUMENTO, PORCENTAJE e IVA_COMERCIAL).
   */
  PROCEDURE PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(30) := 'RN-008';
    C_DESTINO_COMERCIAL  CONSTANT VARCHAR2(1)  := 'C';
    C_PARAM_TIPO_AUMENTO CONSTANT VARCHAR2(2)  := '21';
    C_PARAM_PORCENTAJE   CONSTANT VARCHAR2(2)  := '22';
    C_PARAM_IVA          CONSTANT VARCHAR2(2)  := '23';
    V_VALOR              VARCHAR2(100);
  BEGIN
    IF P_CTX.DESTINO_INMUEBLE = C_DESTINO_COMERCIAL THEN
      SELECT MAX(TO_CHAR(PAR_VLOR2))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_TIPO_AUMENTO;
      P_CTX.TIPO_AUMENTO := NVL(V_VALOR, TO_CHAR(C_CNF_TIPO_AUMENTO_DEFECTO));

      SELECT MAX(TO_CHAR(PAR_VLOR2))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_PORCENTAJE;
      P_CTX.PORCENTAJE := TO_NUMBER(NVL(V_VALOR, TO_CHAR(C_CNF_PORCENTAJE_DEFECTO)));

      SELECT MAX(TO_CHAR(PAR_RFRNCIA))
        INTO V_VALOR
        FROM PRMTROS
       WHERE PAR_CDGO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_MDLO = C_CNF_PARAM_COMERCIAL_CODIGO
         AND PAR_SUC_CDGO = P_CTX.SUCURSAL
         AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA
         AND PAR_VLOR1 = C_PARAM_IVA;
      P_CTX.IVA_COMERCIAL := NVL(V_VALOR, C_CNF_IVA_COMERCIAL_DEFECTO);
    ELSE
      P_CTX.TIPO_AUMENTO := NULL;
      P_CTX.PORCENTAJE := NULL;
      P_CTX.IVA_COMERCIAL := NULL;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_PARAMETROS_COMERCIALES;

  /*
   * Verifica que exista el parametro de ciudad principal en PRMTROS para la sucursal y compania de la poliza.
   * Si falta rechaza. El valor no se usa despues (decision D-23).
   * RN-NEW-46, RN-NEW-48: parametro de ciudad principal.
   * Origen: INGRESO_SEGURO y WHEN-VALIDATE-ITEM (SES.SES_DRCCION) de la forma.
   * @param P_CTX Contexto de la operacion (carga CIUDAD_PRINCIPAL).
   */
  PROCEDURE PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA CONSTANT VARCHAR2(30) := 'RN-NEW-46';
  BEGIN
    SELECT RTRIM(SUBSTR(PAR_RFRNCIA, 1, 6))
      INTO P_CTX.CIUDAD_PRINCIPAL
      FROM PRMTROS
     WHERE PAR_MDLO = C_CNF_PARAM_CIUDAD_MODULO
       AND PAR_CDGO = C_CNF_PARAM_CIUDAD_CODIGO
       AND PAR_SUC_CDGO = P_CTX.SUCURSAL
       AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA;
  EXCEPTION
    WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CARGAR_CIUDAD_PRINCIPAL;

  /*
   * Calcula la fecha del periodo (TRAER_FECHA) sin escribir. Lee certificado y estado de PLZAS. Con certificado
   * distinto de 0 compara CER_FCHA_DSDE_ACTUAL con el periodo: poliza revocada con cesion no hace nada, poliza
   * vigente marca CREAR_CERTIFICADO (la creacion es persistencia, decision D-02) y otro estado rechaza. Con
   * certificado 0 usa FCHAS_PGO: primer dia del mes actual si el estado de cierre es 'V', si no el del mes
   * siguiente. Deja la fecha en ctx.PERIODO.
   * RN-NEW-16: fecha del periodo.
   * Origen: TRAER_FECHA de la forma.
   * @param P_CTX Contexto de la operacion (carga CERTIFICADO, PERIODO y CREAR_CERTIFICADO).
   */
  PROCEDURE PRC_CALCULAR_FECHA_PERIODO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA           CONSTANT VARCHAR2(30) := 'RN-NEW-16';
    C_ESTADO_REVOCADA CONSTANT VARCHAR2(1)  := 'R';
    C_MARCA_CIERRE    CONSTANT VARCHAR2(1)  := 'S';
    V_CERTIFICADO     PLZAS.POL_NMRO_CRTFCDO%TYPE;
    V_ESTADO          PLZAS.POL_ESTADO_PLZA%TYPE;
    V_ESTADO_CIERRE   FCHAS_PGO.FPG_ESTDO%TYPE;
    V_FECHA_CERTIFICADO DATE;
    V_FECHA_PERIODO   DATE;
  BEGIN
    BEGIN
      SELECT POL_NMRO_CRTFCDO, POL_ESTADO_PLZA
        INTO V_CERTIFICADO, V_ESTADO
        FROM PLZAS
       WHERE POL_NMRO_PLZA = P_CTX.POLIZA
         AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
         AND POL_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_ENCONTRADA, C_REGLA);
        RETURN;
    END;
    P_CTX.CERTIFICADO := V_CERTIFICADO;

    BEGIN
      SELECT FPG_ESTDO
        INTO V_ESTADO_CIERRE
        FROM FCHAS_PGO
       WHERE FPG_FCHA_PGO BETWEEN TRUNC(SYSDATE, 'MM') AND LAST_DAY(SYSDATE)
         AND MARCA_CIERRE_OPRCION = C_MARCA_CIERRE;
      IF V_ESTADO_CIERRE = C_CNF_ESTADO_VIGENTE THEN
        V_FECHA_PERIODO := FUN_PRIMER_DIA_MES(SYSDATE);
      ELSE
        V_FECHA_PERIODO := ADD_MONTHS(FUN_PRIMER_DIA_MES(SYSDATE), 1);
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_FECHA_PERIODO := NULL;
    END;

    IF NVL(V_CERTIFICADO, 0) = 0 THEN
      IF V_FECHA_PERIODO IS NULL THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
      ELSE
        P_CTX.PERIODO := V_FECHA_PERIODO;
      END IF;
      RETURN;
    END IF;

    BEGIN
      SELECT CER_FCHA_DSDE_ACTUAL
        INTO V_FECHA_CERTIFICADO
        FROM CRTFCDOS
       WHERE CER_NMRO_CRTFCDO = V_CERTIFICADO
         AND CER_NMRO_PLZA = P_CTX.POLIZA
         AND CER_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND CER_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CERTIFICADO_NO_ENCONTRADO, C_REGLA);
        RETURN;
    END;
    P_CTX.PERIODO := V_FECHA_CERTIFICADO;

    -- PENDIENTE: BUSCAR_PERIODO no existe en la base ni en el brief; se usa el periodo de FCHAS_PGO como aproximacion.
    IF V_FECHA_CERTIFICADO < V_FECHA_PERIODO THEN
      IF V_ESTADO = C_ESTADO_REVOCADA AND P_CTX.NOVEDAD = C_NOV_CESION THEN
        PRC_LOG(C_REGLA, 'poliza revocada con cesion: sin accion sobre el certificado');
      ELSIF V_ESTADO = C_CNF_ESTADO_VIGENTE THEN
        P_CTX.CREAR_CERTIFICADO := TRUE;
      ELSE
        PRC_SET_ERROR(P_CTX, C_ERR_CERTIFICADO_PERIODO_ANTERIOR, C_REGLA);
      END IF;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONSULTA, C_REGLA);
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_CALCULAR_FECHA_PERIODO;

  /*
   * Calcula la fecha del periodo y la guarda como fecha (primer dia del mes) en ctx.PERIODO.
   * RN-NEW-11: GLOBAL.PERIODO se obtiene de la fecha de TRAER_FECHA; aqui se conserva como DATE (DA-16).
   * Origen: DESPLEGAR_DATOS de la forma (:GLOBAL.PERIODO := TO_CHAR(FECHA, 'MMYYYY')).
   * @param P_CTX Contexto de la operacion (carga PERIODO).
   */
  PROCEDURE PRC_ASIGNAR_PERIODO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CALCULAR_FECHA_PERIODO(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.PERIODO IS NOT NULL THEN
      P_CTX.PERIODO := FUN_PRIMER_DIA_MES(P_CTX.PERIODO);
    END IF;
  END PRC_ASIGNAR_PERIODO;

  /* ======================================================================
     SECCION 3: validaciones de campo, reglas por discriminador y calculos.
     Ningun procedimiento de esta seccion escribe en la base de datos.
     ====================================================================== */

  /*
   * Rechaza la novedad si la poliza es del NIT bloqueado, individual, de
   * garantia 820, o no esta vigente y la novedad no es cesion.
   * RN-004: la poliza del NIT C_CNF_NIT_BLOQUEADO no admite novedades.
   * RN-002: poliza individual (rama inalcanzable en la forma, se replica).
   * RN-003: poliza con tipo de riesgo 'CUM' (garantia 820).
   * RN-NEW-23: poliza no vigente solo admite la cesion.
   * Origen: DESPLEGAR_DATOS y HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    C_TIPO_INDIVIDUAL CONSTANT VARCHAR2(1) := 'I';
    V_EXISTE_NIT      PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_EXISTE_NIT
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_PRS_NMRO_IDNTFCCION = C_CNF_NIT_BLOQUEADO;
    IF V_EXISTE_NIT > 0 THEN
      P_CTX.COMPLEMENTO := 'Poliza ' || P_CTX.POLIZA || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NIT_BLOQUEADO, 'RN-004');
    ELSIF P_CTX.TIPO_POLIZA = C_TIPO_INDIVIDUAL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_INDIVIDUAL, 'RN-002');
    ELSIF P_CTX.TIPO_RIESGO = C_CNF_TIPO_RIESGO_GARANTIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_GARANTIA_820, 'RN-003');
    ELSIF NVL(P_CTX.ESTADO_POLIZA, ' ') <> C_CNF_ESTADO_VIGENTE
          AND P_CTX.NOVEDAD <> C_NOV_CESION THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_NO_VIGENTE, 'RN-NEW-23');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-004', SQLCODE);
  END PRC_VALIDAR_POLIZA_NOVEDAD;

  /*
   * Con convenio vigente rechaza el aumento del amparo integral y avisa que
   * la cesion no toma las tasas del convenio.
   * RN-NEW-21: convenio con amparo '08' y novedad 04 rechaza; novedad 06 avisa.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CONVENIO_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF NOT P_CTX.INGRESO_POR_CONVENIO THEN
      RETURN;
    END IF;
    IF P_CTX.AMPARO = C_CNF_AMPARO_INTEGRAL AND P_CTX.NOVEDAD = C_NOV_AUMENTO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONVENIO_AUMENTO_INTEGRAL, 'RN-NEW-21');
    ELSIF P_CTX.NOVEDAD = C_NOV_CESION THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CESION_SIN_TASAS_CONVENIO, 'RN-NEW-21');
    END IF;
  END PRC_VALIDAR_CONVENIO_NOVEDAD;

  /*
   * Rechaza las novedades no permitidas para el amparo.
   * RN-NEW-24: amparos '02' y '03' no admiten novedades; los amparos con
   *            APR_LMTCION_TPO = 'S' rechazan 04, 05, 03, 10, 15 y 17.
   * RN-014: el reingreso solo rechaza '02' y '03' (no exige amparo '01').
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    C_LIMITACION_SI CONSTANT VARCHAR2(1) := 'S';
    V_REGLA         VARCHAR2(30) := 'RN-NEW-24';
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2) THEN
      IF P_CTX.NOVEDAD = C_NOV_REINGRESO THEN
        V_REGLA := 'RN-014';
      END IF;
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_SIN_NOVEDADES, V_REGLA);
    ELSIF NVL(P_CTX.AMPARO_LIMITACION, ' ') = C_LIMITACION_SI
          AND P_CTX.NOVEDAD IN (C_NOV_AUMENTO, C_NOV_REINGRESO, C_NOV_MODIFICACION,
                                C_NOV_DEVOLUCION_POLIZA, C_NOV_RETIRO_CUOTA, C_NOV_DIRECCION) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO, V_REGLA);
    END IF;
  END PRC_VALIDAR_AMPARO_NOVEDAD;

  /*
   * Consulta si el arrendatario es un cliente restringido. Los resultados '1'
   * y '2' rechazan (DA-08).
   * RN-NEW-22: con poliza vigente y novedad distinta de retiro.
   * Origen: HACER_COMMIT de la forma (CLIENTE_RESTRINGIDO).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CLIENTE_RESTRINGIDO(P_CTX IN OUT T_CONTEXTO) IS
    C_RESTRINGIDO_1  CONSTANT VARCHAR2(1) := '1';
    C_RESTRINGIDO_2  CONSTANT VARCHAR2(1) := '2';
    C_PARAM_VALIDAR  CONSTANT VARCHAR2(1) := 'S';
    V_ESTA           VARCHAR2(1);
    V_TIPO_RESPUESTA VARCHAR2(10);
    V_MENSAJE        VARCHAR2(500);
  BEGIN
    IF NVL(P_CTX.ESTADO_POLIZA, ' ') <> C_CNF_ESTADO_VIGENTE OR P_CTX.NOVEDAD = C_NOV_RETIRO THEN
      RETURN;
    END IF;
    -- Firma verificada en ALL_ARGUMENTS: PK_TERCEROS.CLIENTE_RESTRINGIDO (8 parametros). La funcion suelta de ADMSISA solo recibe 3.
    ADMSISA.PK_TERCEROS.CLIENTE_RESTRINGIDO(P_CTX.TIPO_ID_ARRENDATARIO, P_CTX.NUMERO_ID_ARRENDATARIO,
                                V_ESTA, V_TIPO_RESPUESTA, V_MENSAJE,
                                P_CTX.MODULO, P_CTX.NOVEDAD, C_PARAM_VALIDAR);
    IF V_ESTA IN (C_RESTRINGIDO_1, C_RESTRINGIDO_2) THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 500);
      PRC_SET_ERROR(P_CTX, C_ERR_CLIENTE_RESTRINGIDO, 'RN-NEW-22');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-22', SQLCODE);
  END PRC_VALIDAR_CLIENTE_RESTRINGIDO;

  /*
   * Verifica que el destino del inmueble tenga valores de tipo de inmueble.
   * Solo usa el destino, igual que la forma.
   * RN-NEW-19: cuenta V_TIPO_INMUEBLE con VALOR = destino; si es 0 rechaza.
   * Origen: HACER_COMMIT de la forma (Mantis 70747).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_TIPO_INMUEBLE(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM V_TIPO_INMUEBLE
     WHERE VALOR = P_CTX.DESTINO_INMUEBLE;
    IF V_CANTIDAD = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_TIPO_INMUEBLE_DESTINO, 'RN-NEW-19');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-19', SQLCODE);
  END PRC_VALIDAR_TIPO_INMUEBLE;

  /*
   * Exige area mayor que cero para el amparo '11' con destino comercial.
   * RN-NEW-20: amparo '11', destino 'C' y novedad distinta de retiro.
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada (area y destino enviados).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    C_DESTINO_COMERCIAL CONSTANT VARCHAR2(1) := 'C';
    V_DESTINO           VARCHAR2(1) := NVL(P_ENTRADA.P_DESTINO_INMUEBLE, P_CTX.DESTINO_INMUEBLE);
  BEGIN
    IF P_CTX.AMPARO = C_CNF_AMPARO_METRAJE
       AND V_DESTINO = C_DESTINO_COMERCIAL
       AND P_CTX.NOVEDAD <> C_NOV_RETIRO
       AND NVL(P_ENTRADA.P_AREA, 0) = 0
       AND NVL(P_CTX.AREA, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_METRAJE_REQUERIDO, 'RN-NEW-20');
    END IF;
  END PRC_VALIDAR_METRAJE_AMPARO_11;

  /*
   * Valida que el estrato este entre el minimo y el maximo permitidos.
   * RN-040-SES, RN-040-DRC, RN-040-DRC2, RN-040-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de los estratos SES, DRC, DRC2 y DIR.
   * @param P_ESTRATO Estrato a validar (puede ser nulo).
   * @param P_REGLA   Etiqueta de la variante (RN-040-SES, RN-040-DRC, RN-040-DRC2 o RN-040-DIR).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ESTRATO(P_ESTRATO IN NUMBER,
                                P_REGLA   IN VARCHAR2,
                                P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ESTRATO IS NOT NULL
       AND (P_ESTRATO NOT BETWEEN C_CNF_ESTRATO_MINIMO AND C_CNF_ESTRATO_MAXIMO
            OR P_ESTRATO <> TRUNC(P_ESTRATO)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_ESTRATO_INVALIDO, P_REGLA);
    END IF;
  END PRC_VALIDAR_ESTRATO;

  /*
   * Valida que el area este entre el minimo y el maximo en metros cuadrados.
   * RN-041-SES, RN-041-DRC, RN-041-DRC2, RN-041-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de las areas SES, DRC, DRC2 y DIR.
   * @param P_AREA  Area a validar (puede ser nula).
   * @param P_REGLA Etiqueta de la variante (RN-041-SES, RN-041-DRC, RN-041-DRC2 o RN-041-DIR).
   * @param P_CTX   Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AREA(P_AREA  IN NUMBER,
                             P_REGLA IN VARCHAR2,
                             P_CTX   IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_AREA IS NOT NULL
       AND (P_AREA < C_CNF_AREA_MINIMA OR P_AREA > C_CNF_AREA_MAXIMA) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AREA_INVALIDA, P_REGLA);
    END IF;
  END PRC_VALIDAR_AREA;

  /*
   * Valida que la ciudad tenga cobertura y existe en la division politica, y
   * carga su nombre en el contexto.
   * RN-042-SES, RN-042-DRC, RN-042-DRC2, RN-042-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de la ciudad en SES, DRC, DRC2 y DIR.
   * @param P_CIUDAD Codigo de la ciudad (puede ser nulo).
   * @param P_REGLA  Etiqueta de la variante (RN-042-SES, RN-042-DRC, RN-042-DRC2 o RN-042-DIR).
   * @param P_CTX    Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CIUDAD(P_CIUDAD IN VARCHAR2,
                               P_REGLA  IN VARCHAR2,
                               P_CTX    IN OUT T_CONTEXTO) IS
    C_SIN_COBERTURA CONSTANT VARCHAR2(1) := 'N';
    V_NOMBRE        V_DIVISION_POLITICAS.NOM_CIU%TYPE;
  BEGIN
    IF P_CIUDAD IS NULL THEN
      RETURN;
    END IF;
    IF FUN_CIUDADES_AUTORIZADAS(P_CIUDAD, P_CTX.SUCURSAL) = C_SIN_COBERTURA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_SIN_COBERTURA, P_REGLA);
      RETURN;
    END IF;
    SELECT NOM_CIU
      INTO V_NOMBRE
      FROM V_DIVISION_POLITICAS
     WHERE CODAZZI_CIU = P_CIUDAD
       AND ROWNUM = 1;
    P_CTX.NOMBRE_CIUDAD := V_NOMBRE;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_NO_ENCONTRADA, P_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, P_REGLA, SQLCODE);
  END PRC_VALIDAR_CIUDAD;

  /*
   * Estandariza la direccion con PK_TERCEROS. La direccion queda estandarizada;
   * si es nula o la rutina devuelve mensaje, rechaza y deja el mensaje en el complemento.
   * RN-043-SES, RN-043-DRC, RN-043-DRC2, RN-043-DIR: una por variante.
   * Origen: WHEN-VALIDATE-ITEM de la direccion en SES, DRC, DRC2 y DIR.
   * @param P_DIRECCION Direccion enviada; sale estandarizada.
   * @param P_REGLA     Etiqueta de la variante (RN-043-SES, RN-043-DRC, RN-043-DRC2 o RN-043-DIR).
   * @param P_CTX       Contexto de la operacion.
   */
  PROCEDURE PRC_ESTANDARIZAR_DIRECCION(P_DIRECCION IN OUT VARCHAR2,
                                       P_REGLA     IN     VARCHAR2,
                                       P_CTX       IN OUT T_CONTEXTO) IS
    V_ESTANDAR VARCHAR2(200) := P_DIRECCION;
    V_MENSAJE  VARCHAR2(500);
    V_CODIGO   NUMBER;
  BEGIN
    IF P_DIRECCION IS NOT NULL THEN
      ADMSISA.PK_TERCEROS.PRC_VALIDAR_DIRECCION(P_DIRECCION, V_ESTANDAR, V_MENSAJE, V_CODIGO);
      P_DIRECCION := V_ESTANDAR;
      P_CTX.DIRECCION_ESTANDAR := V_ESTANDAR;
    END IF;
    IF P_DIRECCION IS NULL OR V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 500);
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_ESTANDAR, P_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, P_REGLA, SQLCODE);
  END PRC_ESTANDARIZAR_DIRECCION;

  /*
   * Valida la fecha de un concepto: obligatoria, no menor al ingreso del canon,
   * no menor al ancla del canon o al periodo cuando no hay ingreso, dia 01 y anio
   * no menor al actual menos uno.
   * RN-032: fecha obligatoria.
   * RN-033: no menor a la fecha de ingreso del canon.
   * RN-034: sin ingreso y concepto distinto de '01', no menor al ancla del canon o al periodo.
   * RN-035: el dia debe ser 01 (TO_CHAR con DD, sin depender del NLS).
   * RN-036: el anio no puede ser menor al actual menos 1.
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma.
   * @param P_CONCEPTO Concepto de valor con su fecha de novedad.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHA_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                      P_CTX      IN OUT T_CONTEXTO) IS
    C_FORMATO_FECHA CONSTANT VARCHAR2(10) := 'DD/MM/YYYY';
    C_PRIMER_DIA    CONSTANT VARCHAR2(2)  := '01';
    V_LIMITE        DATE;
  BEGIN
    IF P_CONCEPTO.FECHA_NOVEDAD IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_NOVEDAD_NULA, 'RN-032');
      RETURN;
    END IF;
    IF P_CTX.FECHA_INGRESO IS NOT NULL THEN
      IF P_CONCEPTO.FECHA_NOVEDAD < P_CTX.FECHA_INGRESO THEN
        P_CTX.COMPLEMENTO := TO_CHAR(P_CTX.FECHA_INGRESO, C_FORMATO_FECHA);
        PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_INGRESO_CANON, 'RN-033');
        RETURN;
      END IF;
    ELSIF P_CONCEPTO.CONCEPTO <> C_CNF_CONCEPTO_CANON THEN
      V_LIMITE := NVL(P_CTX.ANCLA_CANON, P_CTX.PERIODO);
      IF V_LIMITE IS NOT NULL AND TRUNC(P_CONCEPTO.FECHA_NOVEDAD) < V_LIMITE THEN
        P_CTX.COMPLEMENTO := TO_CHAR(V_LIMITE, C_FORMATO_FECHA);
        PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_ANCLA_CANON, 'RN-034');
        RETURN;
      END IF;
    END IF;
    IF TO_CHAR(P_CONCEPTO.FECHA_NOVEDAD, 'DD') <> C_PRIMER_DIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIA_FECHA_NOVEDAD, 'RN-035');
    ELSIF TO_NUMBER(TO_CHAR(P_CONCEPTO.FECHA_NOVEDAD, 'YYYY'))
          < TO_NUMBER(TO_CHAR(SYSDATE, 'YYYY')) - 1 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_ANIO_FECHA_MENOR, 'RN-036');
    END IF;
  END PRC_VALIDAR_FECHA_NOVEDAD;

  /*
   * Valida la ventana de la fecha: no mayor al mes siguiente, no menor a la
   * ventana de meses hacia atras y, en ingreso de cuota, el primer dia del periodo.
   * RN-037: anio-mes no mayor al del mes siguiente al actual.
   * RN-038: no menor a C_CNF_MESES_VENTANA meses atras (el complemento incluye amparo y concepto).
   * RN-039: con seguro vigente, ingreso y concepto '02', igual al primer dia del periodo calculado (DA-10).
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma.
   * @param P_CONCEPTO Concepto de valor con su fecha de novedad.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VENTANA_FECHA(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                      P_CTX      IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CONCEPTO.FECHA_NOVEDAD IS NULL THEN
      RETURN;
    END IF;
    IF FUN_PRIMER_DIA_MES(P_CONCEPTO.FECHA_NOVEDAD) > FUN_PRIMER_DIA_MES(ADD_MONTHS(SYSDATE, 1)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_PERIODO_FECHA_MAYOR, 'RN-037');
    ELSIF P_CONCEPTO.FECHA_NOVEDAD < ADD_MONTHS(SYSDATE, -C_CNF_MESES_VENTANA) THEN
      P_CTX.COMPLEMENTO := P_CTX.AMPARO || ' ' || P_CONCEPTO.CONCEPTO;
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_MENOR_12_MESES, 'RN-038');
    ELSIF P_CTX.TIENE_SEGURO
          AND P_CTX.NOVEDAD = C_NOV_INGRESO
          AND P_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA
          AND P_CTX.PERIODO IS NOT NULL
          AND TRUNC(P_CONCEPTO.FECHA_NOVEDAD) <> FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_DIFERENTE_PERIODO, 'RN-039');
    END IF;
  END PRC_VALIDAR_VENTANA_FECHA;

  /*
   * Guarda en el contexto la fecha del concepto '01' (ancla de las demas
   * fechas) y el valor del concepto '03' (valor RYR) del mismo envio.
   * RN-NEW-34: el valor RYR y la fecha del canon pasan de GLOBAL a valores calculados.
   * RN-NEW-35: la fecha del concepto '01' es el ancla para validar los demas conceptos.
   * Origen: POST-RECORD y WHEN-VALIDATE-ITEM de RAV de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CALCULAR_ANCLAS_CANON(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    P_CTX.ANCLA_CANON := NULL;
    P_CTX.VALOR_RYR   := NULL;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CANON THEN
        P_CTX.ANCLA_CANON := TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD);
      ELSIF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_RYR_ORIGEN THEN
        P_CTX.VALOR_RYR := P_CTX.VALORES(V_I).NUEVO_VALOR;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_CALCULAR_ANCLAS_CANON;

  /*
   * Recorre todos los conceptos enviados y aplica las validaciones de fecha de
   * campo y de ventana. Se detiene en el primer error.
   * Reglas: ninguna propia (agrupa RN-032 a RN-039).
   * Origen: WHEN-VALIDATE-ITEM de RAV.FECHA_NVDAD de la forma (DA-12: todos los conceptos).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHAS_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    PRC_CALCULAR_ANCLAS_CANON(P_CTX);
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      PRC_VALIDAR_FECHA_NOVEDAD(P_CTX.VALORES(V_I), P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_VALIDAR_VENTANA_FECHA(P_CTX.VALORES(V_I), P_CTX);
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_FECHAS_NOVEDAD;

  /*
   * En ingreso exige que las fechas de los conceptos con valor nuevo mayor que
   * cero sean iguales entre si (propuesta D-08).
   * RN-006: las fechas de las novedades no pueden ser diferentes.
   * Origen: KEY-COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_FECHAS_IGUALES(P_CTX IN OUT T_CONTEXTO) IS
    V_I     PLS_INTEGER;
    V_FECHA DATE;
  BEGIN
    IF P_CTX.NOVEDAD <> C_NOV_INGRESO THEN
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) > 0 THEN
        IF V_FECHA IS NULL THEN
          V_FECHA := TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD);
        ELSIF TRUNC(P_CTX.VALORES(V_I).FECHA_NOVEDAD) <> V_FECHA THEN
          PRC_SET_ERROR(P_CTX, C_ERR_FECHAS_DIFERENTES, 'RN-006');
          RETURN;
        END IF;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_FECHAS_IGUALES;

  /*
   * Verifica que cada concepto enviado exista en VLRES_PRDCTO para el ramo.
   * RN-NEW-33: el concepto debe estar creado.
   * Origen: POST-QUERY y POST-TEXT-ITEM de RAV.RVL_CNCPTO_VLOR de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CONCEPTOS(P_CTX IN OUT T_CONTEXTO) IS
    V_I        PLS_INTEGER;
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      SELECT COUNT(*)
        INTO V_CANTIDAD
        FROM VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = P_CTX.RAMO
         AND VPR_CDGO = P_CTX.VALORES(V_I).CONCEPTO;
      IF V_CANTIDAD = 0 THEN
        P_CTX.COMPLEMENTO := 'Concepto ' || P_CTX.VALORES(V_I).CONCEPTO || '.';
        PRC_SET_ERROR(P_CTX, C_ERR_CONCEPTO_NO_EXISTE, 'RN-NEW-33');
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-33', SQLCODE);
  END PRC_VALIDAR_CONCEPTOS;

  /*
   * El concepto '04' toma como valor nuevo el valor RYR del concepto '03' del
   * mismo envio.
   * RN-NEW-33: el concepto '04' toma el valor RYR.
   * RN-NEW-34: el valor RYR sale del concepto '03' del mismo envio.
   * Origen: POST-TEXT-ITEM de RAV.RVL_CNCPTO_VLOR de la forma.
   * @param P_CTX Contexto de la operacion (usa VALOR_RYR calculado por PRC_CALCULAR_ANCLAS_CANON).
   */
  PROCEDURE PRC_ASIGNAR_VALOR_RYR(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_RYR THEN
        P_CTX.VALORES(V_I).NUEVO_VALOR := P_CTX.VALOR_RYR;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_ASIGNAR_VALOR_RYR;

  /*
   * Calcula el valor asegurado de un concepto con PKG_INTERFACE_TRONADOR.
   * Si la rutina falla el resultado es dependencia no disponible.
   * RN-NEW-13: el valor se calcula con PRC_VALOR_PRIMA cuando el amparo no modifica valores.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_CONCEPTO Concepto de valor a calcular.
   * @param P_CTX      Contexto de la operacion.
   * @param P_VALOR    Valor asegurado calculado (salida).
   */
  PROCEDURE PRC_CALCULAR_VALOR_PRIMA(P_CONCEPTO IN     T_VALOR_CONCEPTO,
                                     P_CTX      IN OUT T_CONTEXTO,
                                     P_VALOR    OUT    NUMBER) IS
    V_VALOR_ASEGURADO NUMBER;
    V_PRIMA           NUMBER;
  BEGIN
    P_VALOR := NULL;
    PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(P_CTX.RAMO, P_CTX.AMPARO, P_CTX.NIT_POLIZA,
                                           P_CTX.SOLICITUD, P_CONCEPTO.CONCEPTO,
                                           V_VALOR_ASEGURADO, V_PRIMA);
    P_VALOR := V_VALOR_ASEGURADO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('RN-NEW-13', 'SQLCODE ' || SQLCODE || ' ' || SQLERRM);
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_PRIMA_NO_DISPONIBLE, 'RN-NEW-13');
  END PRC_CALCULAR_VALOR_PRIMA;

  /*
   * Calcula el valor asegurado de la clausula penal (amparo '13').
   * RN-NEW-14: llama PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL con el IVA enviado;
   *            el mensaje de la rutina no se usa, igual que la forma.
   * Origen: DESPLEGAR_DATOS de la forma (GD527-2).
   * @param P_ENTRADA Datos de entrada (P_CHK_IVA).
   * @param P_CTX     Contexto de la operacion.
   * @param P_VALOR   Valor asegurado calculado (salida).
   */
  PROCEDURE PRC_CALCULAR_VALOR_CLAUSULA_PENAL(P_ENTRADA IN     T_ENTRADA,
                                              P_CTX     IN OUT T_CONTEXTO,
                                              P_VALOR   OUT    NUMBER) IS
    V_VALOR_ASEGURADO NUMBER;
    V_MENSAJE         VARCHAR2(100);
  BEGIN
    P_VALOR := NULL;
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(P_CTX.AMPARO, P_CTX.DESTINO_INMUEBLE,
                                                 P_ENTRADA.P_CHK_IVA, P_CTX.SOLICITUD,
                                                 P_CTX.RAMO, V_VALOR_ASEGURADO, V_MENSAJE);
    P_VALOR := V_VALOR_ASEGURADO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-14', SQLCODE);
  END PRC_CALCULAR_VALOR_CLAUSULA_PENAL;

  /*
   * Amparo '01' sin valores previos: el valor nuevo del primer concepto es el
   * canon y el del segundo la cuota.
   * RN-NEW-12: canon y cuota llegan como parametros en lugar de GLOBAL.CANON y GLOBAL.CUOTA.
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA Datos de entrada (P_CANON y P_CUOTA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_ASIGNAR_CANON_CUOTA(P_ENTRADA IN     T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    V_I        PLS_INTEGER;
    V_PRIMERO  PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_SEGUNDO  PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO OR V_PRIMERO IS NULL THEN
      RETURN;
    END IF;
    V_SEGUNDO := P_CTX.VALORES.NEXT(V_PRIMERO);
    V_I := V_PRIMERO;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> 0 THEN
        RETURN;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
    P_CTX.VALORES(V_PRIMERO).NUEVO_VALOR := P_ENTRADA.P_CANON;
    IF V_SEGUNDO IS NOT NULL THEN
      P_CTX.VALORES(V_SEGUNDO).NUEVO_VALOR := P_ENTRADA.P_CUOTA;
    END IF;
  END PRC_ASIGNAR_CANON_CUOTA;

  /*
   * Si el amparo no permite modificar valores, el valor enviado debe igualar el
   * valor calculado con PRC_CALCULAR_VALOR_PRIMA.
   * RN-NEW-01: solo el amparo con APR_MDFCA_VLRES = 'S' acepta valores enviados.
   * RN-NEW-13: el valor calculado sale de PRC_VALOR_PRIMA.
   * Origen: POST-QUERY de AMP y DESPLEGAR_DATOS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALOR_EDITABLE(P_CTX IN OUT T_CONTEXTO) IS
    C_MODIFICA_SI CONSTANT VARCHAR2(1) := 'S';
    V_I           PLS_INTEGER;
    V_CALCULADO   NUMBER;
  BEGIN
    IF NVL(P_CTX.AMPARO_MODIFICA_VALORES, 'N') = C_MODIFICA_SI THEN
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      PRC_CALCULAR_VALOR_PRIMA(P_CTX.VALORES(V_I), P_CTX, V_CALCULADO);
      IF NOT FUN_HAY_ERROR(P_CTX) AND NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) <> NVL(V_CALCULADO, 0) THEN
        P_CTX.VALOR_CALCULADO := V_CALCULADO;
        PRC_SET_ERROR(P_CTX, C_ERR_VALOR_NO_MODIFICABLE, 'RN-NEW-01');
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALOR_EDITABLE;

  /*
   * Despues de retirar, verifica si la solicitud sigue vigente sin amparo basico.
   * RN-NEW-26: deja ctx.SIN_BASICO en TRUE si existe en RSGOS_VGNTES sin amparo '01' en RSGOS_VGNTES_AMPRO.
   * Origen: HACER_COMMIT de la forma (Mantis 66956).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VERIFICAR_SIN_BASICO(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES V
     WHERE V.RVI_NMRO_ITEM = P_CTX.SOLICITUD
       AND NOT EXISTS (SELECT 1
                         FROM RSGOS_VGNTES_AMPRO A
                        WHERE A.RVA_NMRO_ITEM = V.RVI_NMRO_ITEM
                          AND A.RVA_CDGO_AMPRO = C_CNF_AMPARO_BASICO);
    P_CTX.SIN_BASICO := V_CANTIDAD > 0;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-26', SQLCODE);
  END PRC_VERIFICAR_SIN_BASICO;

  /*
   * Lee el tipo y la descripcion del rechazo por codigo y ramo; si no existe rechaza.
   * RN-NEW-39: manejo del rechazo devuelto por la validacion manual.
   * Origen: INGRESO_SEGURO y AUMENTO_SEGURO de la forma (RCHZOS_NVDDES).
   * @param P_CTX Contexto de la operacion (usa RECHAZO y carga RECHAZO_TIPO y RECHAZO_DESCRIPCION).
   */
  PROCEDURE PRC_CONSULTAR_RECHAZO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    -- PENDIENTE: nombres de las columnas de codigo y ramo (RCN_CDGO, RCN_RAM_CDGO) no incluidos en el brief
    SELECT RCN_TPO_CDGO, RCN_DSCRPCION
      INTO P_CTX.RECHAZO_TIPO, P_CTX.RECHAZO_DESCRIPCION
      FROM RCHZOS_NVDDES
     WHERE RCN_CDGO = P_CTX.RECHAZO
       AND RCN_RAM_CDGO = P_CTX.RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.COMPLEMENTO := 'Codigo ' || P_CTX.RECHAZO || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_CODIGO_RECHAZO_NO_EXISTE, 'RN-NEW-39');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-39', SQLCODE);
  END PRC_CONSULTAR_RECHAZO;

  /*
   * Evalua el mensaje de PRC_NOVEDADES, PRC_DEV_PRIMAS o PRC_DEV_PRIMAS_POLIZA:
   * nulo no hace nada; con 'restringido' agrega aviso; otro mensaje rechaza como
   * transaccion abortada porque la rutina ya hizo ROLLBACK (DA-20.3).
   * RN-NEW-42: un mensaje con 'restringido' es informativo.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_MENSAJE Mensaje devuelto por la rutina.
   * @param P_REGLA   Regla que invoca la rutina.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_EVALUAR_MENSAJE_NOVEDADES(P_MENSAJE IN     VARCHAR2,
                                          P_REGLA   IN     VARCHAR2,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_MENSAJE IS NULL THEN
      RETURN;
    END IF;
    P_CTX.COMPLEMENTO := SUBSTR(P_MENSAJE, 1, 500);
    IF FUN_ES_MENSAJE_RESTRINGIDO(P_MENSAJE) THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_MENSAJE_RESTRINGIDO, P_REGLA);
    ELSE
      P_CTX.TRANSACCION_ABORTADA := TRUE;
      PRC_SET_ERROR(P_CTX, C_ERR_TRANSACCION_ABORTADA, P_REGLA);
    END IF;
  END PRC_EVALUAR_MENSAJE_NOVEDADES;

  /*
   * Llama PKG_OPERACION.PRC_VALIDA_MANUAL con la novedad y el concepto. Fuerza
   * el rechazo 21 (ingreso de un amparo distinto de '01' ya asegurado) y el 5
   * (aumento con fecha anterior al ingreso). Con rechazo carga su detalle.
   * RN-NEW-38: validacion manual por concepto.
   * RN-NEW-37: rechazo forzado 21 en ingreso.
   * RN-NEW-65: rechazo forzado 5 en aumento con fecha anterior al ingreso.
   * Origen: INGRESO_SEGURO y AUMENTO_SEGURO de la forma.
   * @param P_CONCEPTO Concepto de valor a validar.
   * @param P_CTX      Contexto de la operacion (carga RECHAZO, MENSAJE_RUTINA y MENSAJE_INFO).
   */
  PROCEDURE PRC_EJECUTAR_VALIDACION_MANUAL(P_CONCEPTO IN     T_VALOR_CONCEPTO,
                                           P_CTX      IN OUT T_CONTEXTO) IS
    C_NO        CONSTANT VARCHAR2(1) := 'N';
    C_SI        CONSTANT VARCHAR2(1) := 'S';
    V_ASEGURADO VARCHAR2(30);
  BEGIN
    P_CTX.RECHAZO        := NULL;
    P_CTX.MENSAJE_RUTINA := NULL;
    PKG_OPERACION.PRC_VALIDA_MANUAL(C_NO, P_CTX.NOVEDAD, P_CTX.SOLICITUD, P_CTX.POLIZA,
                                    P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.AMPARO,
                                    P_CONCEPTO.FECHA_NOVEDAD, P_CTX.CERTIFICADO,
                                    P_CONCEPTO.CONCEPTO, P_CONCEPTO.NUEVO_VALOR,
                                    P_CTX.COMPANIA, P_CTX.SUCURSAL, P_CTX.AMPARO_TIPO,
                                    P_CTX.RECHAZO, P_CTX.MENSAJE_RUTINA, P_CTX.MODULO,
                                    P_CTX.USUARIO, P_CTX.MENSAJE_INFO, V_ASEGURADO, C_NO,
                                    P_CTX.DESTINO_INMUEBLE, P_CTX.CIUDAD, C_SI, NULL, NULL);
    IF P_CTX.NOVEDAD = C_NOV_INGRESO
       AND P_CTX.AMPARO <> C_CNF_AMPARO_BASICO
       AND NVL(P_CONCEPTO.VALOR_ACTUAL, 0) <> 0 THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    ELSIF P_CTX.NOVEDAD = C_NOV_AUMENTO
          AND P_CONCEPTO.FECHA_NOVEDAD < P_CTX.FECHA_INGRESO THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_FECHA_ANTERIOR);
    END IF;
    IF P_CTX.RECHAZO IS NOT NULL THEN
      PRC_CONSULTAR_RECHAZO(P_CTX);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-38', SQLCODE);
  END PRC_EJECUTAR_VALIDACION_MANUAL;

  /*
   * En ingreso cuenta los conceptos enviados; si solo viene la cuota ('02') la
   * novedad enviada a PRC_NOVEDADES pasa a '04' (aumento).
   * RN-NEW-18: la cuota sola se trata como aumento (GLOBAL.CONTADOR pasa a valor calculado).
   * Origen: KEY-COMMIT e INGRESO_SEGURO de la forma (MABO 01/2019).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_DETERMINAR_CUOTA_SOLA(P_CTX IN OUT T_CONTEXTO) IS
    V_PRIMERO PLS_INTEGER := P_CTX.VALORES.FIRST;
  BEGIN
    P_CTX.CONTADOR := 0;
    IF P_CTX.NOVEDAD <> C_NOV_INGRESO OR V_PRIMERO IS NULL THEN
      RETURN;
    END IF;
    IF P_CTX.VALORES.COUNT = 1 AND P_CTX.VALORES(V_PRIMERO).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      P_CTX.CONTADOR := 1;
      P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    END IF;
  END PRC_DETERMINAR_CUOTA_SOLA;

  /*
   * Compara ciudad, direccion, estrato y area enviados con la direccion 'R'
   * cargada y deja ctx.DIRECCION_CAMBIO.
   * RN-NEW-49: si algun dato de la direccion cambia se actualiza la direccion 'R' existente.
   * Origen: POST-CHANGE de SES.DIV_PLTCA, SES_DRCCION, ESTRTO y DI_AREA de la forma.
   * @param P_ENTRADA Datos de entrada (ciudad, direccion, estrato y area).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DETECTAR_CAMBIO_DIRECCION(P_ENTRADA IN     T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
    C_TEXTO_NULO  CONSTANT VARCHAR2(1) := '#';
    C_NUMERO_NULO CONSTANT NUMBER      := -1;
  BEGIN
    P_CTX.DIRECCION_CAMBIO :=
      P_CTX.TIENE_DIRECCION_R
      AND (NVL(P_ENTRADA.P_CIUDAD, C_TEXTO_NULO) <> NVL(P_CTX.CIUDAD, C_TEXTO_NULO)
           OR NVL(P_ENTRADA.P_DIRECCION, C_TEXTO_NULO) <> NVL(P_CTX.DIRECCION, C_TEXTO_NULO)
           OR NVL(P_ENTRADA.P_ESTRATO, C_NUMERO_NULO) <> NVL(P_CTX.ESTRATO, C_NUMERO_NULO)
           OR NVL(P_ENTRADA.P_AREA, C_NUMERO_NULO) <> NVL(P_CTX.AREA, C_NUMERO_NULO));
  END PRC_DETECTAR_CAMBIO_DIRECCION;

  /*
   * Exige la direccion nueva en cambio de inmueble y modificacion, y direccion
   * y ciudad en el ingreso de la direccion de riesgo.
   * RN-025: cambio de inmueble exige la direccion del nuevo inmueble.
   * RN-NEW-62: modificacion de datos exige direccion.
   * RN-NEW-93: direccion de riesgo (17) exige direccion y ciudad.
   * Origen: DRC.APLICAR, DRC2.APLICAR y DIR.SALIR_DIR de la forma.
   * @param P_ENTRADA Datos de entrada (direccion y ciudad).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(P_ENTRADA IN     T_ENTRADA,
                                                  P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_CAMBIO_INMUEBLE AND P_ENTRADA.P_DIRECCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_NUEVA_NULA, 'RN-025');
    ELSIF P_CTX.NOVEDAD = C_NOV_MODIFICACION AND P_ENTRADA.P_DIRECCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_NUEVA_NULA, 'RN-NEW-62');
    ELSIF P_CTX.NOVEDAD = C_NOV_DIRECCION
          AND (P_ENTRADA.P_DIRECCION IS NULL OR P_ENTRADA.P_CIUDAD IS NULL) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_NULA, 'RN-NEW-93');
    END IF;
  END PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA;

  /*
   * La modificacion de datos exige que la solicitud este asegurada.
   * RN-NEW-31: valor vigente distinto de 0.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_SOLICITUD_ASEGURADA(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_MODIFICACION AND NVL(P_CTX.VALOR_ASEGURADO, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_ASEGURADA, 'RN-NEW-31');
    END IF;
  END PRC_VALIDAR_SOLICITUD_ASEGURADA;

  /*
   * La novedad 17 rechaza si la solicitud ya tiene direccion de riesgo 'R' e
   * indica usar la modificacion de datos.
   * RN-NEW-32: la direccion de riesgo ya existe.
   * Origen: HACER_COMMIT de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_DIRECCION AND P_CTX.TIENE_DIRECCION_R THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DIRECCION_RIESGO_EXISTE, 'RN-NEW-32');
    END IF;
  END PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE;

  /*
   * Si el riesgo tiene un amparo con tarificacion externa (hogar) y la ciudad no
   * tiene servicio de asistencia, no permite ingresar la direccion.
   * RN-026-DIR: APR_TRFCION_EXTRNA = 'S' y FUN_SERVICIO_ASISTENCIA(ciudad) = 'N'.
   * Origen: PRE-INSERT de DIR de la forma (SPPC 04/10/2012).
   * @param P_ENTRADA Datos de entrada (ciudad).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ANEXO_HOGAR_DIRECCION(P_ENTRADA IN     T_ENTRADA,
                                              P_CTX     IN OUT T_CONTEXTO) IS
    C_TARIFICACION_EXTERNA CONSTANT VARCHAR2(1) := 'S';
    C_SIN_ASISTENCIA       CONSTANT VARCHAR2(1) := 'N';
    V_CANTIDAD             PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES_AMPRO R
     INNER JOIN AMPROS_PRDCTO A
        ON A.APR_CDGO_AMPRO = R.RVA_CDGO_AMPRO
     WHERE R.RVA_NMRO_ITEM = P_CTX.SOLICITUD
       AND A.APR_TRFCION_EXTRNA = C_TARIFICACION_EXTERNA
       AND ROWNUM = 1;
    IF V_CANTIDAD > 0
       AND PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(P_ENTRADA.P_CIUDAD) = C_SIN_ASISTENCIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_HOGAR_SIN_ASISTENCIA, 'RN-026-DIR');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-026-DIR', SQLCODE);
  END PRC_VALIDAR_ANEXO_HOGAR_DIRECCION;

  /*
   * La poliza destino de la cesion es obligatoria, distinta de la actual,
   * existente y vigente. Carga su expedicion y su asistencia.
   * RN-NEW-72: poliza destino obligatoria.
   * RN-017: distinta de la poliza de origen.
   * RN-018: debe existir y estar vigente (la consulta no filtra por sucursal ni compania).
   * Origen: POL.APLICAR_CESION y POL.NUEVA_AGENCIA de la forma.
   * @param P_ENTRADA Datos de entrada (poliza destino).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_DESTINO(P_ENTRADA IN     T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_ESTADO     PLZAS.POL_ESTADO_PLZA%TYPE;
    V_EXPEDICION PLZAS.POL_FCHA_EXPDCION%TYPE;
    V_ASISTENCIA PLZAS.POL_ASSTNCIA%TYPE;
  BEGIN
    IF P_ENTRADA.P_POLIZA_DESTINO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NULA, 'RN-NEW-72');
      RETURN;
    END IF;
    IF P_ENTRADA.P_POLIZA_DESTINO = P_CTX.POLIZA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_IGUAL, 'RN-017');
      RETURN;
    END IF;
    SELECT POL_ESTADO_PLZA, POL_FCHA_EXPDCION, POL_ASSTNCIA
      INTO V_ESTADO, V_EXPEDICION, V_ASISTENCIA
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_ENTRADA.P_POLIZA_DESTINO
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO = P_CTX.RAMO;
    P_CTX.POLIZA_DESTINO     := P_ENTRADA.P_POLIZA_DESTINO;
    P_CTX.EXPEDICION_DESTINO := V_EXPEDICION;
    P_CTX.ASISTENCIA_DESTINO := V_ASISTENCIA;
    IF NVL(V_ESTADO, ' ') <> C_CNF_ESTADO_VIGENTE THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NO_VIGENTE, 'RN-018');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DESTINO_NO_EXISTE, 'RN-018');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-018', SQLCODE);
  END PRC_VALIDAR_POLIZA_DESTINO;

  /*
   * La cesion exige amparo basico, retiro registrado en la poliza actual y que
   * la solicitud no siga vigente.
   * RN-NEW-73: cesion solo para el amparo basico.
   * RN-019: el ultimo retiro (MAX REN_FCHA_NVDAD, tipo '02') debe existir en la poliza actual.
   * RN-021: la solicitud no debe seguir en RSGOS_VGNTES.
   * Origen: CESION_CONTRATO y APLICAR_CESION de la forma (Mantis 58027 y 42469).
   * @param P_CTX Contexto de la operacion (carga FECHA_RETIRO).
   */
  PROCEDURE PRC_VALIDAR_RETIRO_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_SOLO_BASICO, 'RN-NEW-73');
      RETURN;
    END IF;
    SELECT MAX(REN_FCHA_NVDAD)
      INTO P_CTX.FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_RETIRO;
    IF P_CTX.FECHA_RETIRO IS NULL THEN
      P_CTX.COMPLEMENTO := 'Poliza ' || P_CTX.POLIZA || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_RETIRO_NO_REGISTRADO, 'RN-019');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_VIGENTE_CESION, 'RN-021');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-019', SQLCODE);
  END PRC_VALIDAR_RETIRO_CESION;

  /*
   * Si el mes de expedicion de la poliza destino es el del periodo, el mes del
   * retiro tambien debe serlo.
   * RN-020: la cesion no puede ser anterior al mes de expedicion de la poliza nueva o del periodo.
   * Origen: APLICAR_CESION de la forma (Mantis 58027).
   * @param P_CTX Contexto de la operacion (usa EXPEDICION_DESTINO, FECHA_RETIRO y PERIODO).
   */
  PROCEDURE PRC_VALIDAR_MES_EXPEDICION(P_CTX IN OUT T_CONTEXTO) IS
    C_FORMATO_MES CONSTANT VARCHAR2(7) := 'YYYY/MM';
  BEGIN
    IF FUN_PRIMER_DIA_MES(P_CTX.EXPEDICION_DESTINO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO)
       AND FUN_PRIMER_DIA_MES(P_CTX.FECHA_RETIRO) <> FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      P_CTX.COMPLEMENTO := 'Mes Expedicion: ' || TO_CHAR(P_CTX.EXPEDICION_DESTINO, C_FORMATO_MES)
                        || ' Mes Retiro: ' || TO_CHAR(P_CTX.FECHA_RETIRO, C_FORMATO_MES)
                        || ' Mes Periodo: ' || TO_CHAR(P_CTX.PERIODO, C_FORMATO_MES);
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_ANTES_EXPEDICION, 'RN-020');
    END IF;
  END PRC_VALIDAR_MES_EXPEDICION;

  /*
   * Lee el IVA vigente y la tasa del amparo. Si el tipo de porcentaje es 'V' la
   * poliza destino debe tener asistencia. El cobro COBRO se omite (DA-09).
   * RN-NEW-81: IVA de PRMTROS y tasa de TRFA_AMPROS_PRDCTO (tipo de poliza 'C').
   * RN-NEW-83: COBRO no se ejecuta; no hay escrituras por ese concepto.
   * Origen: CESION_CON de la forma.
   * @param P_CTX Contexto de la operacion (carga IVA_VIGENTE, TASA_AMPARO y TIPO_PORCENTAJE).
   */
  PROCEDURE PRC_VALIDAR_TASA_IVA_CESION(P_CTX IN OUT T_CONTEXTO) IS
    C_PORCENTAJE_ASISTENCIA CONSTANT VARCHAR2(1) := 'V';
    C_SIN_ASISTENCIA        CONSTANT VARCHAR2(1) := 'N';
  BEGIN
    BEGIN
      SELECT TO_NUMBER(PAR_VLOR2)
        INTO P_CTX.IVA_VIGENTE
        FROM (SELECT PAR_VLOR2
                FROM PRMTROS
               WHERE PAR_CDGO = C_CNF_PARAM_IVA_CODIGO
                 AND PAR_MDLO = C_CNF_PARAM_IVA_MODULO
                 AND PAR_VLOR1 = C_CNF_PARAM_IVA_VALOR1
               ORDER BY PAR_FCHA_CREACION DESC)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_IVA_NO_ENCONTRADO, 'RN-NEW-81');
        RETURN;
    END;
    BEGIN
      SELECT TAP_TSA_BSCA, TAP_TPO_PRCNTJE_TSA
        INTO P_CTX.TASA_AMPARO, P_CTX.TIPO_PORCENTAJE
        FROM TRFA_AMPROS_PRDCTO
       WHERE TAP_CDGO_AMPRO = P_CTX.AMPARO
         AND TAP_RAM_CDGO = P_CTX.RAMO
         AND TAP_TPO_PLZA = C_CNF_TIPO_POLIZA_COLECTIVA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_TASA_AMPARO_NO_ENCONTRADA, 'RN-NEW-81');
        RETURN;
    END;
    IF P_CTX.TIPO_PORCENTAJE = C_PORCENTAJE_ASISTENCIA
       AND NVL(P_CTX.ASISTENCIA_DESTINO, C_SIN_ASISTENCIA) = C_SIN_ASISTENCIA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CESION_SIN_ASISTENCIA, 'RN-NEW-81');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-81', SQLCODE);
  END PRC_VALIDAR_TASA_IVA_CESION;

  /*
   * Obtiene con FECHA_INGRESO_SEG la fecha de ingreso del riesgo para la
   * cesion; si no la encuentra rechaza.
   * RN-NEW-80: fecha de ingreso del riesgo (la hora fija se aplica al persistir).
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_INGRESO_RIESGO).
   */
  PROCEDURE PRC_VALIDAR_FECHA_INGRESO_CESION(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    P_CTX.FECHA_INGRESO_RIESGO := ADMSISA.FECHA_INGRESO_SEG(P_CTX.SOLICITUD, P_CTX.POLIZA,
                                                            P_CTX.CLASE_POLIZA, P_CTX.RAMO,
                                                            P_CTX.AMPARO);
    IF P_CTX.FECHA_INGRESO_RIESGO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA, 'RN-NEW-80');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA, 'RN-NEW-80');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-80', SQLCODE);
  END PRC_VALIDAR_FECHA_INGRESO_CESION;

  /*
   * Determina si el siniestro tiene otra suspension no levantada distinta de la
   * del retiro y la ultima fecha de suspension.
   * RN-NEW-77: PRC_VALIDA_ORDEN; suspensiones con codigo distinto de '21' y sin levante (Mantis 56370).
   * Origen: PRC_VALIDA_ORDEN y CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa SINIESTRO; carga EXISTE_OTRA_SUSPENSION y FECHA_ULTIMA_SUSPENSION).
   */
  PROCEDURE PRC_VALIDAR_ORDEN_SUSPENSION(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
    V_FECHA    DATE;
  BEGIN
    -- PENDIENTE: la comparacion con VLQ_FCHA_MDFCCION de las liquidaciones de origen 'O' depende del
    --            codigo de PRC_VALIDA_ORDEN, que no esta en el brief; aqui solo se evaluan las suspensiones.
    -- PENDIENTE: nombres de columnas SSN_NMRO_SNSTRO y SSN_FCHA_SSPNSION no incluidos en el brief
    SELECT COUNT(*), MAX(SSN_FCHA_SSPNSION)
      INTO V_CANTIDAD, V_FECHA
      FROM SSPNSNES_SNSTROS
     WHERE SSN_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND SSN_CDGO_SSPNSION <> C_CNF_SUSPENSION_RETIRO
       AND SSN_FCHA_LVNTE_SSPNSION IS NULL;
    P_CTX.EXISTE_OTRA_SUSPENSION  := V_CANTIDAD > 0;
    P_CTX.FECHA_ULTIMA_SUSPENSION := V_FECHA;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-77', SQLCODE);
  END PRC_VALIDAR_ORDEN_SUSPENSION;

  /*
   * Sin otra suspension y con retiro del basico fuera del periodo, para
   * siniestros '01' o '02' con pago distinto de '03' calcula la fecha desde
   * (ultimo LQT_FCHA_HSTA en estado '03' mas un dia) y la fecha hasta con
   * PKG_SINIESTROS.FUN_FECHA_PAGO. Los periodos se comparan como fechas (DA-16).
   * RN-NEW-78: rango de la liquidacion por cesion. La instruccion break de la forma se omite.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (carga FECHA_DESDE_LIQUIDACION y FECHA_HASTA_LIQUIDACION).
   */
  PROCEDURE PRC_CALCULAR_RANGO_LIQUIDACION(P_CTX IN OUT T_CONTEXTO) IS
    C_SINIESTRO_ABIERTO_1 CONSTANT VARCHAR2(2) := '01';
    C_SINIESTRO_ABIERTO_2 CONSTANT VARCHAR2(2) := '02';
    C_PAGO_TERMINADO      CONSTANT VARCHAR2(2) := '03';
    C_LIQUIDACION_PAGADA  CONSTANT VARCHAR2(2) := '03';
    V_FECHA_MORA          DATE;
    V_PERIODO             VARCHAR2(6);
  BEGIN
    P_CTX.FECHA_DESDE_LIQUIDACION := NULL;
    P_CTX.FECHA_HASTA_LIQUIDACION := NULL;
    IF P_CTX.EXISTE_OTRA_SUSPENSION
       OR P_CTX.FECHA_RETIRO IS NULL
       OR FUN_PRIMER_DIA_MES(P_CTX.FECHA_RETIRO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO)
       OR P_CTX.ESTADO_SINIESTRO NOT IN (C_SINIESTRO_ABIERTO_1, C_SINIESTRO_ABIERTO_2)
       OR NVL(P_CTX.ESTADO_PAGO, ' ') = C_PAGO_TERMINADO THEN
      RETURN;
    END IF;
    SELECT MAX(LQT_FCHA_HSTA) + 1
      INTO P_CTX.FECHA_DESDE_LIQUIDACION
      FROM LQDCNES_DTLLE
     WHERE LQT_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND LQT_ESTDO_LQDCION = C_LIQUIDACION_PAGADA;
    SELECT SNA_FCHA_SNSTRO
      INTO V_FECHA_MORA
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD
       AND SNA_NMRO_SNSTRO = P_CTX.SINIESTRO;
    P_CTX.FECHA_HASTA_LIQUIDACION := PKG_SINIESTROS.FUN_FECHA_PAGO(P_CTX.SOLICITUD, V_FECHA_MORA, P_CTX.POLIZA,
                                                                   P_CTX.CLASE_POLIZA, P_CTX.RAMO, V_PERIODO);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-78', SQLCODE);
  END PRC_CALCULAR_RANGO_LIQUIDACION;

  /*
   * Por cada fecha de mora de las deudas a ceder, el limite de indemnizacion en
   * LMTES_IND_RSGOS debe existir y ser distinto de 0.
   * RN-NEW-79: sin limite de pagos para la fecha de mora se rechaza.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_LIMITES_DEUDAS(P_CTX IN OUT T_CONTEXTO) IS
    C_DEUDA_VIGENTE_1 CONSTANT VARCHAR2(2) := '01';
    C_DEUDA_VIGENTE_2 CONSTANT VARCHAR2(2) := '03';
    V_CANTIDAD        PLS_INTEGER;
  BEGIN
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM DDAS_VGNTES_ARRNDMNTOS D
     WHERE D.DVA_NMRO_SLCTUD = P_CTX.SOLICITUD
       AND D.DVA_ESTDO IN (C_DEUDA_VIGENTE_1, C_DEUDA_VIGENTE_2)
       AND NOT EXISTS (SELECT 1
                         FROM LMTES_IND_RSGOS L
                        WHERE L.LIR_NMRO_ITEM = D.DVA_NMRO_SLCTUD
                          AND L.LIR_FCHA_MRA = D.DVA_FCHA_MRA
                          AND NVL(L.LIR_LMTE_INDMNZCION, 0) <> 0);
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_LIMITE_PAGOS_NO_EXISTE, 'RN-NEW-79');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-79', SQLCODE);
  END PRC_VALIDAR_LIMITES_DEUDAS;

  /*
   * Devuelve el nuevo estado de pago del siniestro al ceder: siniestro '02' con
   * pago '04' pasa a '01'; '05' con '02' pasa a '04'; '01' con '02' pasa a '00';
   * en otro caso conserva el estado.
   * RN-NEW-76: nuevo estado de pago al actualizar los siniestros con la poliza destino.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ESTADO_SINIESTRO Estado del siniestro.
   * @param P_ESTADO_PAGO      Estado de pago actual.
   * @return Nuevo estado de pago.
   */
  FUNCTION FUN_NUEVO_ESTADO_PAGO(P_ESTADO_SINIESTRO IN VARCHAR2,
                                 P_ESTADO_PAGO      IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    IF P_ESTADO_SINIESTRO = '02' AND P_ESTADO_PAGO = '04' THEN
      RETURN '01';
    ELSIF P_ESTADO_SINIESTRO = '05' AND P_ESTADO_PAGO = '02' THEN
      RETURN '04';
    ELSIF P_ESTADO_SINIESTRO = '01' AND P_ESTADO_PAGO = '02' THEN
      RETURN '00';
    END IF;
    RETURN P_ESTADO_PAGO;
  END FUN_NUEVO_ESTADO_PAGO;

  /*
   * El amparo de clausula penal debe estar retirado: FECHA_RETIRO_SEG debe
   * devolver una fecha.
   * RN-031: amparo '13' retirado.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_RETIRADA(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_RETIRO DATE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    V_FECHA_RETIRO := ADMSISA.FECHA_RETIRO_SEG(P_CTX.SOLICITUD, P_CTX.POLIZA,
                                               P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.AMPARO);
    IF V_FECHA_RETIRO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_NO_RETIRADA, 'RN-031');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_NO_RETIRADA, 'RN-031');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-031', SQLCODE);
  END PRC_VALIDAR_CP_RETIRADA;

  /*
   * Valida el valor de la devolucion: con amparo '13' no menor a un peso y, en
   * general, no mayor a la prima neta de referencia salvo que la prima sea 0.
   * La prima sale de RSGOS_VGNTES_AVLOR o, si no existe, de RSGOS_RCBOS_NVDAD tipo '11'.
   * RN-027: devolucion minima del amparo '13'.
   * RN-028: la devolucion no supera la prima neta.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma (GD527-128).
   * @param P_CTX Contexto de la operacion (usa VALOR_NUEVO como valor de la devolucion; carga PRIMA_NETA).
   */
  PROCEDURE PRC_VALIDAR_CP_VALOR(P_CTX IN OUT T_CONTEXTO) IS
    V_PRIMA NUMBER;
  BEGIN
    IF P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL
       AND NVL(P_CTX.VALOR_NUEVO, 0) < C_CNF_DEVOLUCION_MINIMA_CP THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_MENOR_PESO, 'RN-027');
      RETURN;
    END IF;
    BEGIN
      SELECT RVL_PRIMA_NETA
        INTO V_PRIMA
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_CDGO_AMPRO = P_CTX.AMPARO
         AND RVL_CNCPTO_VLOR = P_CTX.CONCEPTO
         AND RVL_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVL_NMRO_PLZA = P_CTX.POLIZA
         AND RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVL_RAM_CDGO = P_CTX.RAMO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT REN_VLOR_DFRNCIA
            INTO V_PRIMA
            FROM (SELECT REN_VLOR_DFRNCIA
                    FROM RSGOS_RCBOS_NVDAD
                   WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
                     AND REN_NMRO_ITEM = P_CTX.SOLICITUD
                     AND REN_NMRO_PLZA = P_CTX.POLIZA
                     AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
                     AND REN_RAM_CDGO = P_CTX.RAMO
                     AND REN_TPO_NVDAD = C_CNF_TIPO_NVD_CUOTA
                   ORDER BY REN_FCHA_NVDAD DESC)
           WHERE ROWNUM = 1;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            V_PRIMA := 0;
        END;
    END;
    P_CTX.PRIMA_NETA := NVL(V_PRIMA, 0);
    IF P_CTX.PRIMA_NETA <> 0 AND P_CTX.VALOR_NUEVO > P_CTX.PRIMA_NETA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_SUPERA_PRIMA, 'RN-028');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-028', SQLCODE);
  END PRC_VALIDAR_CP_VALOR;

  /*
   * Con amparo '13', si pasaron doce meses o mas desde el ingreso no hay
   * devolucion. La fecha de ingreso sale de RSGOS_VGNTES_NVDDES o, si no
   * existe, de RSGOS_RCBOS_NVDAD.
   * RN-029: antiguedad maxima del amparo '13' para devolver.
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_ANTIGUEDAD(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_INGRESO DATE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    SELECT MIN(RIVN_FCHA_NVDAD)
      INTO V_FECHA_INGRESO
      FROM RSGOS_VGNTES_NVDDES
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD
       AND RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND RIVN_RAM_CDGO = P_CTX.RAMO
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO
       AND RIVN_TPO_NVDAD = C_NOV_INGRESO;
    IF V_FECHA_INGRESO IS NULL THEN
      SELECT MIN(REN_FCHA_NVDAD)
        INTO V_FECHA_INGRESO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
         AND REN_NMRO_ITEM = P_CTX.SOLICITUD
         AND REN_NMRO_PLZA = P_CTX.POLIZA
         AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND REN_RAM_CDGO = P_CTX.RAMO
         AND REN_TPO_NVDAD = C_NOV_INGRESO;
    END IF;
    IF V_FECHA_INGRESO IS NOT NULL
       AND TRUNC(SYSDATE) >= TRUNC(ADD_MONTHS(V_FECHA_INGRESO, C_CNF_MESES_DEV_CP)) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_MAS_DE_UN_ANIO, 'RN-029');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-029', SQLCODE);
  END PRC_VALIDAR_CP_ANTIGUEDAD;

  /*
   * Con amparo '13', si la solicitud tiene siniestros no hay devolucion.
   * RN-030: cuenta siniestros en AVSOS_SNSTROS y AMPROS_SNSTROS (misma poliza, ramo y clase).
   * Origen: UP_VLDAR_DVLCION_PRMAS de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CP_SINIESTROS(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_CLAUSULA_PENAL THEN
      RETURN;
    END IF;
    -- Columnas verificadas en ALL_TAB_COLUMNS: AMPROS_SNSTROS usa el prefijo AMS_.
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM AVSOS_SNSTROS S
     INNER JOIN AMPROS_SNSTROS A
        ON A.AMS_NMRO_SNSTRO = S.SNA_NMRO_SNSTRO
     WHERE S.SNA_NMRO_ITEM = P_CTX.SOLICITUD
       AND S.SNA_NMRO_PLZA = P_CTX.POLIZA
       AND S.SNA_RAM_CDGO = P_CTX.RAMO
       AND S.SNA_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND A.AMS_CDGO_AMPRO = P_CTX.AMPARO;
    IF V_CANTIDAD > 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CP_CON_SINIESTRO, 'RN-030');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-030', SQLCODE);
  END PRC_VALIDAR_CP_SINIESTROS;

  /*
   * Valida la tasa del riesgo para devolver: la vigente de RSGOS_VGNTES_AMPRO o,
   * si no hay, la ultima de RSGOS_RCBOS_AMPRO. Sin fila el riesgo no esta
   * asegurado por el amparo; tasa 0 o nula rechaza.
   * RN-047: tasa del riesgo distinta de cero para devolver (Mantis 27529).
   * Origen: DEV.APLICAR_DEV de la forma.
   * @param P_CTX Contexto de la operacion (carga TASA).
   */
  PROCEDURE PRC_VALIDAR_TASA_DEVOLUCION(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    BEGIN
      SELECT RVA_TSA_AMPRO
        INTO P_CTX.TASA
        FROM RSGOS_VGNTES_AMPRO
       WHERE RVA_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVA_CDGO_AMPRO = P_CTX.AMPARO;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        -- PENDIENTE: nombres de columnas de RSGOS_RCBOS_AMPRO (RRA_*) no incluidos en el brief
        SELECT RRA_TSA_AMPRO
          INTO P_CTX.TASA
          FROM (SELECT RRA_TSA_AMPRO
                  FROM RSGOS_RCBOS_AMPRO
                 WHERE RRA_NMRO_ITEM = P_CTX.SOLICITUD
                   AND RRA_CDGO_AMPRO = P_CTX.AMPARO
                 ORDER BY RRA_FCHA_MDFCCION DESC)
         WHERE ROWNUM = 1;
    END;
    IF NVL(P_CTX.TASA, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_TASA_RIESGO_CERO, 'RN-047');
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      P_CTX.COMPLEMENTO := 'Amparo ' || P_CTX.AMPARO || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_RIESGO_NO_ASEGURADO_AMPARO, 'RN-047');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-047', SQLCODE);
  END PRC_VALIDAR_TASA_DEVOLUCION;

  /*
   * Devolucion de primas: valor y razon obligatorios (antes de las demas
   * validaciones) y confirmacion si el valor supera el limite.
   * RN-048: valor de la devolucion obligatorio.
   * RN-NEW-88: razon de la devolucion obligatoria.
   * RN-NEW-87: valor mayor a C_CNF_LIMITE_DEVOLUCION exige P_CONFIRMA_DEVOLUCION_ALTA = 'S'.
   * Origen: DEV.APLICAR_DEV, DEVOLUCION_PRIMAS y VALIDAR_DEVOLUCION de la forma.
   * @param P_ENTRADA Datos de entrada (valor, razon y confirmacion).
   * @param P_CTX     Contexto de la operacion (carga VALOR_NUEVO con el valor de la devolucion).
   */
  PROCEDURE PRC_VALIDAR_DATOS_DEVOLUCION(P_ENTRADA IN     T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    C_CONFIRMADA CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    IF P_ENTRADA.P_VALOR_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_DEVOLUCION_NULO, 'RN-048');
      RETURN;
    END IF;
    P_CTX.VALOR_NUEVO := P_ENTRADA.P_VALOR_DEVOLUCION;
    IF P_ENTRADA.P_RAZON_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RAZON_DEVOLUCION_NULA, 'RN-NEW-88');
    ELSIF P_ENTRADA.P_VALOR_DEVOLUCION > C_CNF_LIMITE_DEVOLUCION
          AND NVL(P_ENTRADA.P_CONFIRMA_DEVOLUCION_ALTA, 'N') <> C_CONFIRMADA THEN
      P_CTX.COMPLEMENTO := 'Valor ' || P_ENTRADA.P_VALOR_DEVOLUCION || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA, 'RN-NEW-87');
    END IF;
  END PRC_VALIDAR_DATOS_DEVOLUCION;

  /*
   * Devolucion por poliza: la poliza es obligatoria y debe existir con la
   * compania y la sucursal de la solicitud.
   * RN-049: poliza obligatoria.
   * RN-046: la poliza debe existir para la compania y la sucursal (la forma solo informaba; aqui se rechaza).
   * Origen: DEVO.APLICAR_DEV_POL y DEVO.AGENCIA de la forma.
   * @param P_ENTRADA Datos de entrada (poliza de la devolucion).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_POLIZA_DEVOLUCION(P_ENTRADA IN     T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
    V_CANTIDAD PLS_INTEGER;
  BEGIN
    IF P_ENTRADA.P_POLIZA_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DEVOLUCION_NULA, 'RN-049');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM PLZAS
     WHERE POL_NMRO_PLZA = P_ENTRADA.P_POLIZA_DEVOLUCION
       AND POL_SUC_CIA_CDGO = P_CTX.COMPANIA
       AND POL_SUC_CDGO = P_CTX.SUCURSAL;
    IF V_CANTIDAD = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_POLIZA_DEVOLUCION_NO_EXISTE, 'RN-046');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-046', SQLCODE);
  END PRC_VALIDAR_POLIZA_DEVOLUCION;

  /*
   * Devolucion por poliza: valor y razon obligatorios y confirmacion si el valor
   * supera el limite.
   * RN-049: valor de la devolucion obligatorio.
   * RN-NEW-89: razon de la devolucion obligatoria.
   * RN-NEW-87: valor mayor a C_CNF_LIMITE_DEVOLUCION exige P_CONFIRMA_DEVOLUCION_ALTA = 'S'.
   * Origen: DEVO.APLICAR_DEV_POL, DEVOLUCION_PRIMAS_POLIZA y VALIDAR_DEVOLUCION de la forma.
   * @param P_ENTRADA Datos de entrada (valor, razon y confirmacion).
   * @param P_CTX     Contexto de la operacion (carga VALOR_NUEVO con el valor de la devolucion).
   */
  PROCEDURE PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA(P_ENTRADA IN     T_ENTRADA,
                                                P_CTX     IN OUT T_CONTEXTO) IS
    C_CONFIRMADA CONSTANT VARCHAR2(1) := 'S';
  BEGIN
    IF P_ENTRADA.P_VALOR_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_VALOR_DEVOLUCION_NULO, 'RN-049');
      RETURN;
    END IF;
    P_CTX.VALOR_NUEVO := P_ENTRADA.P_VALOR_DEVOLUCION;
    IF P_ENTRADA.P_RAZON_DEVOLUCION IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RAZON_DEVOLUCION_NULA, 'RN-NEW-89');
    ELSIF P_ENTRADA.P_VALOR_DEVOLUCION > C_CNF_LIMITE_DEVOLUCION
          AND NVL(P_ENTRADA.P_CONFIRMA_DEVOLUCION_ALTA, 'N') <> C_CONFIRMADA THEN
      P_CTX.COMPLEMENTO := 'Valor ' || P_ENTRADA.P_VALOR_DEVOLUCION || '.';
      PRC_SET_ERROR(P_CTX, C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA, 'RN-NEW-87');
    END IF;
  END PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA;

  /*
   * Valida el reingreso: debe haber un retiro del amparo con menos de 365 dias
   * y la solicitud no debe estar en RETIROS_SEGURO_COBERTURA. Sin retiro
   * registrado el amparo no estuvo asegurado (el amparo '13' lo exige de forma explicita).
   * RN-NEW-29: amparo '13' asegurado, retiro de menos de C_CNF_DIAS_REINGRESO dias y sin retiro automatico.
   * Origen: HACER_COMMIT, VALIDA_ESTUVO_ASEGURADA y REINGRESO_MENOR_DOCE_MESES de la forma.
   * @param P_CTX Contexto de la operacion (carga REINGRESO_RETIRO_AUTOMATICO).
   */
  PROCEDURE PRC_VALIDAR_REINGRESO(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA_RETIRO DATE;
    V_CANTIDAD     PLS_INTEGER;
  BEGIN
    SELECT MAX(REN_FCHA_MDFCCION)
      INTO V_FECHA_RETIRO
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO
       AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO
       AND REN_TPO_NVDAD = C_NOV_RETIRO;
    IF V_FECHA_RETIRO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_NO_ASEGURADA, 'RN-NEW-29');
      RETURN;
    END IF;
    IF SYSDATE - V_FECHA_RETIRO >= C_CNF_DIAS_REINGRESO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_MAS_DE_UN_ANIO, 'RN-NEW-29');
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_CANTIDAD
      FROM RETIROS_SEGURO_COBERTURA
     WHERE SOLICITUD = P_CTX.SOLICITUD;
    P_CTX.REINGRESO_RETIRO_AUTOMATICO := V_CANTIDAD > 0;
    IF P_CTX.REINGRESO_RETIRO_AUTOMATICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_RETIRO_AUTOMATICO, 'RN-NEW-29');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-29', SQLCODE);
  END PRC_VALIDAR_REINGRESO;

  /*
   * Reliquidacion de tasa: el amparo y la tasa son obligatorios.
   * RN-NEW-17: si faltan se rechaza con el mensaje del amparo y la tasa nulos.
   * Origen: TASAS.APLICAR de la forma.
   * @param P_ENTRADA Datos de entrada (amparo y tasa).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_DATOS_TASA(P_ENTRADA IN     T_ENTRADA,
                                   P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ENTRADA.P_AMPARO IS NULL OR P_ENTRADA.P_TASA IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_TASA_NULO, 'RN-NEW-17');
    END IF;
  END PRC_VALIDAR_DATOS_TASA;

  /*
   * El retiro con solicitud siniestrada exige P_CONTINUA_SINIESTRADA = 'S'.
   * RN-NEW-53: novedad juridica (siniestrada) sin confirmacion rechaza el retiro.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada (P_CONTINUA_SINIESTRADA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_SINIESTRADA_RETIRO(P_ENTRADA IN     T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_CONTINUA    CONSTANT VARCHAR2(1) := 'S';
    C_JURIDICO_SI CONSTANT PLS_INTEGER := 1;
  BEGIN
    IF NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI
       AND NVL(P_ENTRADA.P_CONTINUA_SINIESTRADA, 'N') <> C_CONTINUA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRADA_NO_CONFIRMADA, 'RN-NEW-53');
    END IF;
  END PRC_VALIDAR_SINIESTRADA_RETIRO;

  /*
   * Retiro de un amparo adicional: los amparos '02', '03' y '04' no se retiran
   * con el amparo '05' vigente; un amparo sin valor vigente (distinto de '01' y
   * '11') agrega un aviso.
   * RN-NEW-55: danos y faltantes se retira primero.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_RETIRO_ADICIONAL(P_CTX IN OUT T_CONTEXTO) IS
    C_AMPARO_ADICIONAL CONSTANT VARCHAR2(2) := '04';
    V_CANTIDAD         PLS_INTEGER;
    V_PRIMERO          PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_VALOR_VIGENTE    NUMBER;
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2, C_AMPARO_ADICIONAL) THEN
      SELECT COUNT(*)
        INTO V_CANTIDAD
        FROM RSGOS_VGNTES_AMPRO
       WHERE RVA_NMRO_ITEM = P_CTX.SOLICITUD
         AND RVA_CDGO_AMPRO = C_CNF_AMPARO_DANOS;
      IF V_CANTIDAD > 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_DANOS_FALTANTES, 'RN-NEW-55');
        RETURN;
      END IF;
    END IF;
    V_VALOR_VIGENTE := CASE WHEN V_PRIMERO IS NOT NULL
                            THEN P_CTX.VALORES(V_PRIMERO).VALOR_ACTUAL
                            ELSE P_CTX.VALOR_ASEGURADO END;
    IF NVL(V_VALOR_VIGENTE, 0) = 0
       AND P_CTX.AMPARO NOT IN (C_CNF_AMPARO_BASICO, C_CNF_AMPARO_METRAJE) THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AMPARO_NO_ASEGURADO, 'RN-NEW-55');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-55', SQLCODE);
  END PRC_VALIDAR_RETIRO_ADICIONAL;

  /*
   * Aumento: valida todos los conceptos enviados. El valor nuevo 0 solo se
   * acepta en el concepto '02'; solo se acepta aumento si el valor vigente es
   * distinto de 0 (o es el concepto '02'); marca ctx.HAY_AUMENTO si algun valor cambia.
   * RN-NEW-27: no bajar a 0 y solo aumentar solicitudes aseguradas (DA-12: todos los conceptos).
   * RN-NEW-64: el valor asegurado no puede ser cero.
   * Origen: HACER_COMMIT y AUMENTO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALORES_AUMENTO(P_CTX IN OUT T_CONTEXTO) IS
    V_I PLS_INTEGER;
  BEGIN
    P_CTX.HAY_AUMENTO := FALSE;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) = 0
         AND P_CTX.VALORES(V_I).CONCEPTO <> C_CNF_CONCEPTO_CUOTA THEN
        IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> 0 THEN
          PRC_SET_ERROR(P_CTX, C_ERR_AUMENTO_A_CERO, 'RN-NEW-27');
        ELSE
          PRC_SET_ERROR(P_CTX, C_ERR_VALOR_CERO, 'RN-NEW-64');
        END IF;
        RETURN;
      END IF;
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) = 0
         AND P_CTX.VALORES(V_I).CONCEPTO <> C_CNF_CONCEPTO_CUOTA THEN
        PRC_SET_ERROR(P_CTX, C_ERR_SOLICITUD_NO_ASEGURADA, 'RN-NEW-27');
        RETURN;
      END IF;
      IF NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) THEN
        P_CTX.HAY_AUMENTO := TRUE;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALORES_AUMENTO;

  /*
   * Cambio de inmueble: el valor nuevo no puede ser cero; con solicitud
   * siniestrada el canon no puede aumentar; sin siniestro, un canon mayor al
   * porcentaje permitido exige aceptar el reestudio (la auditoria se registra al persistir).
   * RN-024: el valor asegurado no puede ser cero.
   * RN-010: solicitud siniestrada con canon mayor rechaza.
   * RN-011: aumento mayor a C_CNF_PORC_AUMENTO_CANON exige P_ACEPTA_REESTUDIO = 'S'.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada (P_ACEPTA_REESTUDIO).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VALORES_CAMBIO(P_ENTRADA IN     T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    C_ACEPTA_REESTUDIO CONSTANT VARCHAR2(1) := 'S';
    C_JURIDICO_SI      CONSTANT PLS_INTEGER := 1;
    V_I                PLS_INTEGER;
    V_ES_CANON         BOOLEAN;
  BEGIN
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0) = 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_VALOR_CERO, 'RN-024');
        RETURN;
      END IF;
      V_ES_CANON := P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CANON
                    AND NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_I).NUEVO_VALOR, 0);
      IF V_ES_CANON AND NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI
         AND P_CTX.VALORES(V_I).NUEVO_VALOR > NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CANON_SINIESTRADA, 'RN-010');
        RETURN;
      END IF;
      IF V_ES_CANON AND NVL(P_CTX.JURIDICO, 0) <> C_JURIDICO_SI
         AND P_CTX.VALORES(V_I).NUEVO_VALOR
             > NVL(P_CTX.VALORES(V_I).VALOR_ACTUAL, 0) * (1 + C_CNF_PORC_AUMENTO_CANON / 100)
         AND NVL(P_ENTRADA.P_ACEPTA_REESTUDIO, 'N') <> C_ACEPTA_REESTUDIO THEN
        PRC_SET_ERROR(P_CTX, C_ERR_CANON_REESTUDIO, 'RN-011');
        RETURN;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
  END PRC_VALIDAR_VALORES_CAMBIO;

  /*
   * El cambio de inmueble solo aplica al amparo basico.
   * RN-023: amparo distinto de '01' rechaza.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_BASICO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CAMBIO_SOLO_BASICO, 'RN-023');
    END IF;
  END PRC_VALIDAR_AMPARO_BASICO;

  /*
   * El retiro de cuota solo aplica al amparo '01' y al concepto '02'; con la
   * solicitud siniestrada agrega un aviso y continua (D-15: el aviso usa el amparo '01').
   * RN-NEW-60: retiro de cuota de administracion.
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_RETIRO_CUOTA(P_CTX IN OUT T_CONTEXTO) IS
    C_JURIDICO_SI CONSTANT PLS_INTEGER := 1;
    V_I           PLS_INTEGER;
    V_HAY_CUOTA   BOOLEAN := FALSE;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO, 'RN-NEW-60');
      RETURN;
    END IF;
    V_I := P_CTX.VALORES.FIRST;
    WHILE V_I IS NOT NULL LOOP
      IF P_CTX.VALORES(V_I).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
        V_HAY_CUOTA := TRUE;
      END IF;
      V_I := P_CTX.VALORES.NEXT(V_I);
    END LOOP;
    IF NOT V_HAY_CUOTA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CONCEPTO_NO_EXISTE, 'RN-NEW-60');
    ELSIF NVL(P_CTX.JURIDICO, 0) = C_JURIDICO_SI THEN
      P_CTX.COMPLEMENTO := 'Amparo ' || C_CNF_AMPARO_BASICO || '.';
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SOLICITUD_SINIESTRADA, 'RN-NEW-60');
    END IF;
  END PRC_VALIDAR_RETIRO_CUOTA;

  /* ======================================================================
     SECCION 4: reglas que dependen de un discriminador (novedad, amparo,
     tipo de rechazo). Solo validan: no escriben ni hacen COMMIT.
     Las validaciones manuales toman la novedad de P_CTX.NOVEDAD_ENVIADA
     (la que se envia a PKG_OPERACION.PRC_VALIDA_MANUAL) y el amparo de
     P_CTX.AMPARO; cuando una regla valida otro amparo u otra novedad,
     cambia esos campos y los restaura al terminar.
     ====================================================================== */

  /*
   * Valida la ventana de fecha del ingreso: el amparo no puede ser '02' ni '03'
   * y la fecha de cada concepto no puede ser anterior a SYSDATE menos 12 meses.
   * El concepto '02' con nuevo valor 0 se omite (no genera novedad).
   * RN-NEW-36: ingreso solo con fecha >= SYSDATE - 12 meses y amparo distinto de '02' y '03'.
   * RN-NEW-37: el concepto '02' con nuevo valor 0 se omite.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_VENTANA_INGRESO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA  CONSTANT VARCHAR2(20) := 'RN-NEW-36';
    V_LIMITE DATE := ADD_MONTHS(SYSDATE, -C_CNF_MESES_VENTANA);
    V_INDICE PLS_INTEGER;
  BEGIN
    IF P_CTX.AMPARO IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_INGRESO_FUERA_VENTANA, C_REGLA);
      RETURN;
    END IF;
    V_INDICE := P_CTX.VALORES.FIRST;
    WHILE V_INDICE IS NOT NULL LOOP
      IF P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA
         AND NVL(P_CTX.VALORES(V_INDICE).NUEVO_VALOR, 0) = 0 THEN
        PRC_LOG('RN-NEW-37', 'concepto ' || C_CNF_CONCEPTO_CUOTA || ' en cero omitido');
      ELSIF P_CTX.VALORES(V_INDICE).FECHA_NOVEDAD < V_LIMITE THEN
        PRC_SET_ERROR(P_CTX, C_ERR_INGRESO_FUERA_VENTANA, C_REGLA);
        RETURN;
      END IF;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  END PRC_VALIDAR_VENTANA_INGRESO;

  /*
   * Valida el ingreso de una solicitud que ya tuvo retiro: solo desde el modulo
   * de Operacion; con retiro en la misma poliza y el mismo periodo rechaza; con
   * retiro en otro periodo exige P_CONFIRMA_REINGRESO_RETIRADA = 'S'.
   * Los periodos se comparan como fechas (primer dia del mes).
   * RN-NEW-25: ingreso de una solicitud retirada.
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada (P_CONFIRMA_REINGRESO_RETIRADA).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA          CONSTANT VARCHAR2(20) := 'RN-NEW-25';
    C_SI             CONSTANT VARCHAR2(1)  := 'S';
    V_FECHA_RETIRO   DATE;
    V_POLIZA_RETIRO  NUMBER;
  BEGIN
    IF NVL(P_CTX.MODULO, ' ') <> C_CNF_MODULO_OPERACION THEN
      PRC_SET_ERROR(P_CTX, C_ERR_MODULO_NO_PERMITIDO, C_REGLA);
      RETURN;
    END IF;
    SELECT N.REN_FCHA_NVDAD, N.REN_NMRO_PLZA
      INTO V_FECHA_RETIRO, V_POLIZA_RETIRO
      FROM (SELECT R.REN_FCHA_NVDAD, R.REN_NMRO_PLZA
              FROM RSGOS_RCBOS_NVDAD R
             WHERE R.REN_NMRO_ITEM  = P_CTX.SOLICITUD
               AND R.REN_RAM_CDGO   = P_CTX.RAMO
               AND R.REN_CLSE_PLZA  = P_CTX.CLASE_POLIZA
               AND R.REN_CDGO_AMPRO = P_CTX.AMPARO
               AND R.REN_TPO_NVDAD  = C_NOV_RETIRO
             ORDER BY R.REN_FCHA_NVDAD DESC) N
     WHERE ROWNUM = 1;
    IF V_POLIZA_RETIRO = P_CTX.POLIZA
       AND FUN_PRIMER_DIA_MES(V_FECHA_RETIRO) = FUN_PRIMER_DIA_MES(P_CTX.PERIODO) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_MISMO_PERIODO, C_REGLA);
    ELSIF NVL(P_ENTRADA.P_CONFIRMA_REINGRESO_RETIRADA, 'N') <> C_SI THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REINGRESO_NO_CONFIRMADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin retiro previo');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_REINGRESO_RETIRADA;

  /*
   * Rechaza el ingreso si la solicitud ya esta asegurada por el amparo. Solo
   * aplica cuando el primer concepto es distinto de '02'.
   * RN-015: la solicitud no puede estar asegurada por el amparo que ingresa.
   * Origen: VALIDAR_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA  CONSTANT VARCHAR2(20) := 'RN-015';
    V_INDICE PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_TOTAL  PLS_INTEGER;
  BEGIN
    IF V_INDICE IS NULL THEN
      RETURN;
    END IF;
    IF P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      RETURN;
    END IF;
    SELECT COUNT(*)
      INTO V_TOTAL
      FROM RSGOS_VGNTES_AMPRO
     WHERE RVA_NMRO_ITEM  = P_CTX.SOLICITUD
       AND RVA_CDGO_AMPRO = P_CTX.AMPARO
       AND ROWNUM = 1;
    IF V_TOTAL > 0 THEN
      P_CTX.COMPLEMENTO := 'Amparo: ' || P_CTX.AMPARO;
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_YA_ASEGURADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_AMPARO_YA_ASEGURADO;

  /*
   * Rechaza el ingreso de la cuota de administracion cuando la solicitud ya
   * tiene seguro, el amparo es '01', el concepto es '02' y la cuota ya esta
   * asegurada.
   * RN-007: la cuota de administracion ya esta asegurada (Mantis 55289).
   * Origen: PRC_VALIDA_FECHA de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE PLS_INTEGER := P_CTX.VALORES.FIRST;
  BEGIN
    IF V_INDICE IS NULL OR P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    IF P_CTX.TIENE_SEGURO
       AND P_CTX.TIENE_CUOTA
       AND P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
      PRC_SET_ERROR(P_CTX, C_ERR_CUOTA_YA_ASEGURADA, 'RN-007');
    END IF;
  END PRC_VALIDAR_CUOTA_ASEGURADA;

  /*
   * Modulo de Indemnizacion: busca el ultimo siniestro de la solicitud (obligatorio)
   * y rechaza el aumento si el estado de pago es '02' o '03' y el siniestro no
   * esta en estado '03'. No escribe: la correccion de la liquidacion va en la
   * persistencia.
   * RN-013: siniestro objetado o suspendido bloquea los aumentos.
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion (carga SINIESTRO, ESTADO_PAGO y ESTADO_SINIESTRO).
   */
  PROCEDURE PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA                CONSTANT VARCHAR2(20) := 'RN-013';
    C_PAGO_OBJETADO        CONSTANT VARCHAR2(2)  := '02';
    C_PAGO_SUSPENDIDO      CONSTANT VARCHAR2(2)  := '03';
    C_SINIESTRO_SUSPENDIDO CONSTANT VARCHAR2(2)  := '03';
  BEGIN
    IF NVL(P_CTX.MODULO, ' ') <> C_CNF_MODULO_INDEMNIZACION THEN
      RETURN;
    END IF;
    SELECT S.SNA_NMRO_SNSTRO, S.SNA_ESTDO_PGO, S.SNA_ESTDO_SNSTRO
      INTO P_CTX.SINIESTRO, P_CTX.ESTADO_PAGO, P_CTX.ESTADO_SINIESTRO
      FROM (SELECT A.SNA_NMRO_SNSTRO, A.SNA_ESTDO_PGO, A.SNA_ESTDO_SNSTRO
              FROM AVSOS_SNSTROS A
             WHERE A.SNA_NMRO_ITEM = P_CTX.SOLICITUD
               AND A.SNA_NMRO_PLZA = P_CTX.POLIZA
               AND A.SNA_CLSE_PLZA = P_CTX.CLASE_POLIZA
               AND A.SNA_RAM_CDGO  = P_CTX.RAMO
             ORDER BY A.SNA_NMRO_SNSTRO DESC) S
     WHERE ROWNUM = 1;
    IF P_CTX.ESTADO_PAGO IN (C_PAGO_OBJETADO, C_PAGO_SUSPENDIDO)
       AND NVL(P_CTX.ESTADO_SINIESTRO, ' ') <> C_SINIESTRO_SUSPENDIDO THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_OBJETADO, C_REGLA);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_NO_ENCONTRADO, C_REGLA);
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_SINIESTRO_INDEMNIZACION;

  /*
   * Valida estrato, area, ciudad y direccion de los datos enviados segun la
   * novedad: variante SES (ingreso), DRC (cambio de inmueble), DRC2
   * (modificacion de datos) y DIR (direccion de riesgo). En el ingreso la
   * direccion es opcional. La direccion estandarizada queda en DIRECCION_ESTANDAR.
   * Reglas: ninguna propia (cada validacion lleva su regla RN-040 a RN-043 con la variante).
   * Origen: INGRESO_SEGURO, CAMBIO_INMUEBLE, modificacion de datos e ingreso de direccion de la forma.
   * @param P_ENTRADA Datos de entrada (P_ESTRATO, P_AREA, P_CIUDAD, P_DIRECCION).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA IN T_ENTRADA,
                                         P_CTX     IN OUT T_CONTEXTO) IS
    V_VARIANTE  VARCHAR2(4);
    V_DIRECCION VARCHAR2(200) := P_ENTRADA.P_DIRECCION;
  BEGIN
    V_VARIANTE := CASE P_CTX.NOVEDAD
                    WHEN C_NOV_INGRESO         THEN 'SES'
                    WHEN C_NOV_CAMBIO_INMUEBLE THEN 'DRC'
                    WHEN C_NOV_MODIFICACION    THEN 'DRC2'
                    WHEN C_NOV_DIRECCION       THEN 'DIR'
                  END;
    IF V_VARIANTE IS NULL THEN
      RETURN;
    END IF;
    PRC_VALIDAR_ESTRATO(P_ENTRADA.P_ESTRATO, 'RN-040-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    PRC_VALIDAR_AREA(P_ENTRADA.P_AREA, 'RN-041-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    PRC_VALIDAR_CIUDAD(P_ENTRADA.P_CIUDAD, 'RN-042-' || V_VARIANTE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) OR (P_CTX.NOVEDAD = C_NOV_INGRESO AND V_DIRECCION IS NULL) THEN
      RETURN;
    END IF;
    PRC_ESTANDARIZAR_DIRECCION(V_DIRECCION, 'RN-043-' || V_VARIANTE, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.DIRECCION_ESTANDAR := V_DIRECCION;
    END IF;
  END PRC_VALIDAR_CAMPOS_DIRECCION;

  /*
   * Decide que hacer con el rechazo cargado en P_CTX.RECHAZO. Tipo 'E': rechaza
   * con la descripcion. Otro tipo: continua solo con P_CONFIRMA_CONTINUAR = 'S'
   * (ingreso con amparo 13 y rechazo 108 o 109 exige tambien P_CONFIRMA_CONTINUAR_2;
   * otros rechazos del amparo 13 en el ingreso son error). En el retiro solo el
   * amparo de tipo 'B' pregunta (rechazar la novedad); los demas continuan.
   * Con P_RECHAZAR_NOVEDAD = 'S' marca REGISTRAR_RECHAZO. El mensaje usa el
   * prefijo de la novedad enviada (P_CTX.NOVEDAD_ENVIADA).
   * RN-NEW-39, RN-NEW-65, RN-NEW-54, RN-NEW-69, RN-NEW-70: manejo del rechazo.
   * Origen: INGRESO_SEGURO, AUMENTO_SEGURO, RETIRO_SEGURO y CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada (confirmaciones y P_RECHAZAR_NOVEDAD).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DECIDIR_RECHAZO(P_ENTRADA IN T_ENTRADA,
                                P_CTX     IN OUT T_CONTEXTO) IS
    C_SI                 CONSTANT VARCHAR2(1) := 'S';
    C_NO                 CONSTANT VARCHAR2(1) := 'N';
    C_TIPO_ERROR         CONSTANT VARCHAR2(1) := 'E';
    C_TIPO_AMPARO_BASICO CONSTANT VARCHAR2(1) := 'B';
    V_REGLA              VARCHAR2(20);
    V_ES_CP              BOOLEAN;
    V_ES_CP_DOBLE        BOOLEAN;
  BEGIN
    IF P_CTX.RECHAZO IS NULL THEN
      RETURN;
    END IF;
    PRC_CONSULTAR_RECHAZO(P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    V_REGLA := CASE P_CTX.NOVEDAD_ENVIADA
                 WHEN C_NOV_INGRESO         THEN 'RN-NEW-39'
                 WHEN C_NOV_AUMENTO         THEN 'RN-NEW-65'
                 WHEN C_NOV_CAMBIO_INMUEBLE THEN 'RN-NEW-69'
                 ELSE 'RN-NEW-54'
               END;
    P_CTX.COMPLEMENTO := FUN_PREFIJO_RECHAZO(P_CTX.NOVEDAD_ENVIADA) || ' ' || P_CTX.RECHAZO_DESCRIPCION;
    V_ES_CP := CASE WHEN P_CTX.NOVEDAD = C_NOV_INGRESO
                     AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN TRUE ELSE FALSE END;
    V_ES_CP_DOBLE := CASE WHEN V_ES_CP
                           AND P_CTX.RECHAZO IN (TO_CHAR(C_CNF_RECHAZO_CP_1), TO_CHAR(C_CNF_RECHAZO_CP_2))
                          THEN TRUE ELSE FALSE END;
    IF P_CTX.RECHAZO_TIPO = C_TIPO_ERROR THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_VALIDACION, V_REGLA);
    ELSIF V_ES_CP AND NOT V_ES_CP_DOBLE THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_VALIDACION, V_REGLA);
    ELSIF P_CTX.NOVEDAD = C_NOV_RETIRO THEN
      IF P_CTX.AMPARO_TIPO = C_TIPO_AMPARO_BASICO
         AND NVL(P_ENTRADA.P_RECHAZAR_NOVEDAD, C_NO) = C_SI THEN
        P_CTX.REGISTRAR_RECHAZO := TRUE;
      END IF;
    ELSIF NVL(P_ENTRADA.P_RECHAZAR_NOVEDAD, C_NO) = C_SI THEN
      P_CTX.REGISTRAR_RECHAZO := TRUE;
    ELSIF NVL(P_ENTRADA.P_CONFIRMA_CONTINUAR, C_NO) <> C_SI
          OR (V_ES_CP_DOBLE AND NVL(P_ENTRADA.P_CONFIRMA_CONTINUAR_2, C_NO) <> C_SI) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RECHAZO_NO_CONFIRMADO, V_REGLA);
    END IF;
  END PRC_DECIDIR_RECHAZO;

  /*
   * Ingreso: ejecuta la validacion manual una sola vez con el primer concepto
   * que no se omite (el '02' en cero se omite) y decide sobre el rechazo. Para
   * amparos distintos de '01' con valor vigente distinto de cero fuerza el
   * rechazo 21 (ya asegurado).
   * RN-NEW-37: rechazo 21 forzado en amparos distintos de '01' ya asegurados.
   * RN-NEW-38: PRC_VALIDA_MANUAL una sola vez (primer registro).
   * RN-NEW-39: decision sobre el rechazo.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_FORZAR   BOOLEAN;
  BEGIN
    WHILE V_INDICE IS NOT NULL
          AND P_CTX.VALORES(V_INDICE).CONCEPTO = C_CNF_CONCEPTO_CUOTA
          AND NVL(P_CTX.VALORES(V_INDICE).NUEVO_VALOR, 0) = 0 LOOP
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    IF V_INDICE IS NULL THEN
      RETURN;
    END IF;
    V_CONCEPTO := P_CTX.VALORES(V_INDICE);
    V_FORZAR := CASE WHEN P_CTX.AMPARO <> C_CNF_AMPARO_BASICO
                      AND NVL(V_CONCEPTO.VALOR_ACTUAL, 0) <> 0 THEN TRUE ELSE FALSE END;
    P_CTX.RECHAZO := NULL;
    IF V_FORZAR THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    END IF;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    IF V_FORZAR AND P_CTX.RECHAZO IS NULL THEN
      P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_YA_ASEGURADO);
    END IF;
    PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-38', SQLCODE);
  END PRC_VALIDAR_MANUAL_INGRESO;

  /*
   * Aumento: por cada concepto enviado ejecuta la validacion manual con la
   * fecha con hora actual. Si la fecha de la novedad es menor a la fecha de
   * ingreso fuerza el rechazo 5. Luego decide sobre el rechazo y termina al
   * primer error o rechazo a registrar.
   * RN-NEW-65: validacion manual del aumento y decision sobre el rechazo.
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_FECHA    DATE;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      V_FECHA    := V_CONCEPTO.FECHA_NOVEDAD;
      V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(V_FECHA);
      P_CTX.RECHAZO := NULL;
      PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        IF V_FECHA < P_CTX.FECHA_INGRESO THEN
          P_CTX.RECHAZO := TO_CHAR(C_CNF_RECHAZO_FECHA_ANTERIOR);
        END IF;
        PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-65', SQLCODE);
  END PRC_VALIDAR_MANUAL_AUMENTO;

  /*
   * Cambio de inmueble con anexo de hogar: si el riesgo tiene un amparo con
   * tarificacion externa ejecuta la validacion manual con el concepto '26'
   * (novedad de ingreso). El rechazo devuelto se ignora porque el anexo de
   * hogar siempre se retira en el cambio de inmueble (GGM 26/08/2016).
   * RN-026-CI: validacion del anexo de hogar en el cambio de inmueble.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-026-CI';
    C_TARIFICACION_EXT   CONSTANT VARCHAR2(1)  := 'S';
    C_TIPO_ADICIONAL     CONSTANT VARCHAR2(1)  := 'A';
    V_VALOR              NUMBER;
    V_AMPARO_HOGAR       VARCHAR2(2);
    V_CONCEPTO           T_VALOR_CONCEPTO;
    V_AMPARO_ORIGINAL    VARCHAR2(2) := P_CTX.AMPARO;
    V_TIPO_ORIGINAL      VARCHAR2(1) := P_CTX.AMPARO_TIPO;
    V_ENVIADA_ORIGINAL   VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO
      INTO V_VALOR, V_AMPARO_HOGAR
      FROM RSGOS_VGNTES_AMPRO R
     INNER JOIN AMPROS_PRDCTO A ON A.APR_CDGO_AMPRO = R.RVA_CDGO_AMPRO
     WHERE R.RVA_NMRO_ITEM = P_CTX.SOLICITUD
       AND A.APR_RAM_CDGO = P_CTX.RAMO
       AND A.APR_TRFCION_EXTRNA = C_TARIFICACION_EXT;
    V_CONCEPTO.CONCEPTO     := C_CNF_CONCEPTO_ANEXO_HOGAR;
    V_CONCEPTO.VALOR_ACTUAL := V_VALOR;
    V_CONCEPTO.NUEVO_VALOR  := V_VALOR;
    V_CONCEPTO.FECHA_NOVEDAD := P_CTX.FECHA_NOVEDAD;
    IF P_CTX.VALORES.COUNT > 0 THEN
      V_CONCEPTO.FECHA_NOVEDAD := P_CTX.VALORES(P_CTX.VALORES.FIRST).FECHA_NOVEDAD;
    END IF;
    P_CTX.AMPARO          := V_AMPARO_HOGAR;
    P_CTX.AMPARO_TIPO     := C_TIPO_ADICIONAL;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
    P_CTX.RECHAZO         := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    P_CTX.AMPARO_TIPO     := V_TIPO_ORIGINAL;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
    P_CTX.RECHAZO         := NULL;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin anexo de hogar');
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_HOGAR, C_REGLA);
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.AMPARO_TIPO     := V_TIPO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_ANEXO_HOGAR_CAMBIO;

  /*
   * Cambio de inmueble: por cada concepto ejecuta la validacion manual con la
   * novedad de cambio (07) y decide sobre el rechazo (mensaje 'No se puede
   * realizar el cambio de inmueble.'). Termina al primer error o rechazo a registrar.
   * RN-NEW-69: validacion manual del cambio de inmueble y decision sobre el rechazo.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA IN T_ENTRADA,
                                      P_CTX     IN OUT T_CONTEXTO) IS
    V_INDICE           PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    P_CTX.NOVEDAD_ENVIADA := C_NOV_CAMBIO_INMUEBLE;
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      P_CTX.RECHAZO := NULL;
      PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-69', SQLCODE);
  END PRC_VALIDAR_MANUAL_CAMBIO;

  /*
   * Cambio de inmueble: por cada amparo adicional del ramo (tipo 'A', sin
   * tarificacion externa) ejecuta la validacion manual de retiro con su primer
   * concepto vigente y decide sobre el rechazo (mensaje 'No se puede realizar
   * el retiro al seguro.'). Termina al primer error o rechazo a registrar.
   * RN-NEW-70: validacion manual del retiro de los amparos adicionales.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA            CONSTANT VARCHAR2(20) := 'RN-NEW-70';
    C_TIPO_ADICIONAL   CONSTANT VARCHAR2(1)  := 'A';
    C_SIN_TARIFICACION CONSTANT VARCHAR2(1)  := 'N';
    CURSOR C_ADICIONALES(P_RAMO VARCHAR2) IS
      SELECT APR_CDGO_AMPRO
        FROM AMPROS_PRDCTO
       WHERE APR_RAM_CDGO = P_RAMO
         AND APR_TPO_AMPRO = C_TIPO_ADICIONAL
         AND NVL(APR_TRFCION_EXTRNA, C_SIN_TARIFICACION) = C_SIN_TARIFICACION
       ORDER BY APR_CDGO_AMPRO;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_AMPARO_ORIGINAL  VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    V_CONCEPTO.FECHA_NOVEDAD := P_CTX.FECHA_NOVEDAD;
    IF P_CTX.VALORES.COUNT > 0 THEN
      V_CONCEPTO.FECHA_NOVEDAD := P_CTX.VALORES(P_CTX.VALORES.FIRST).FECHA_NOVEDAD;
    END IF;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(V_CONCEPTO.FECHA_NOVEDAD);
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    FOR R_AMPARO IN C_ADICIONALES(P_CTX.RAMO) LOOP
      V_CONCEPTO.CONCEPTO := NULL;
      BEGIN
        SELECT V.RVL_CNCPTO_VLOR, V.RVL_VLOR
          INTO V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
          FROM (SELECT A.RVL_CNCPTO_VLOR, A.RVL_VLOR
                  FROM RSGOS_VGNTES_AVLOR A
                 INNER JOIN VLRES_PRDCTO P
                    ON P.VPR_RAM_CDGO = A.RVL_RAM_CDGO AND P.VPR_CDGO = A.RVL_CNCPTO_VLOR
                 WHERE A.RVL_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                   AND A.RVL_RAM_CDGO   = P_CTX.RAMO
                   AND A.RVL_NMRO_ITEM  = P_CTX.SOLICITUD
                   AND A.RVL_NMRO_PLZA  = P_CTX.POLIZA
                   AND A.RVL_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                 ORDER BY A.RVL_CNCPTO_VLOR) V
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_CONCEPTO.CONCEPTO := NULL;
      END;
      IF V_CONCEPTO.CONCEPTO IS NOT NULL THEN
        V_CONCEPTO.NUEVO_VALOR := V_CONCEPTO.VALOR_ACTUAL;
        P_CTX.AMPARO  := R_AMPARO.APR_CDGO_AMPRO;
        P_CTX.RECHAZO := NULL;
        PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
        IF NOT FUN_HAY_ERROR(P_CTX) THEN
          PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
        END IF;
        IF FUN_HAY_ERROR(P_CTX) AND P_CTX.RESULTADO.REGLA = 'RN-NEW-54' THEN
          P_CTX.RESULTADO.REGLA := C_REGLA;
        END IF;
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX) OR P_CTX.REGISTRAR_RECHAZO;
    END LOOP;
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_ADICIONALES;

  /*
   * Retiro del amparo basico: ejecuta la validacion manual una sola vez con
   * el primer amparo del ramo en orden descendente y su primer concepto
   * vigente, y decide sobre el rechazo. Solo el amparo de tipo 'B' pregunta
   * (rechazar la novedad); los demas continuan.
   * RN-NEW-54: validacion manual del retiro del basico.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA IN T_ENTRADA,
                                      P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA           CONSTANT VARCHAR2(20) := 'RN-NEW-54';
    V_CONCEPTO        T_VALOR_CONCEPTO;
    V_AMPARO_RETIRO   VARCHAR2(2);
    V_AMPARO_ORIGINAL VARCHAR2(2) := P_CTX.AMPARO;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    SELECT R.APR_CDGO_AMPRO, R.RVL_CNCPTO_VLOR, R.RVL_VLOR
      INTO V_AMPARO_RETIRO, V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
      FROM (SELECT A.APR_CDGO_AMPRO, V.RVL_CNCPTO_VLOR, V.RVL_VLOR
              FROM AMPROS_PRDCTO A
             INNER JOIN RSGOS_VGNTES_AVLOR V
                ON V.RVL_CDGO_AMPRO = A.APR_CDGO_AMPRO AND V.RVL_RAM_CDGO = A.APR_RAM_CDGO
             INNER JOIN VLRES_PRDCTO P
                ON P.VPR_RAM_CDGO = V.RVL_RAM_CDGO AND P.VPR_CDGO = V.RVL_CNCPTO_VLOR
             WHERE A.APR_RAM_CDGO  = P_CTX.RAMO
               AND V.RVL_NMRO_ITEM = P_CTX.SOLICITUD
               AND V.RVL_NMRO_PLZA = P_CTX.POLIZA
               AND V.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
             ORDER BY A.APR_CDGO_AMPRO DESC, V.RVL_CNCPTO_VLOR) R
     WHERE ROWNUM = 1;
    V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(NVL(P_CTX.FECHA_NOVEDAD, FUN_PRIMER_DIA_MES(P_CTX.PERIODO)));
    P_CTX.AMPARO  := V_AMPARO_RETIRO;
    P_CTX.RECHAZO := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO := V_AMPARO_ORIGINAL;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin conceptos vigentes');
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_RETIRO;

  /*
   * Retiro de cuota: ejecuta la validacion manual (novedad de retiro) sobre el
   * concepto '02' vigente del primer amparo del ramo en orden descendente y
   * decide sobre el rechazo (mensaje 'No se puede realizar el retiro al seguro.').
   * Con novedad juridica agrega el aviso de solicitud siniestrada.
   * RN-NEW-60: validacion manual del retiro de cuota.
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA IN T_ENTRADA,
                                     P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-NEW-60';
    C_JURIDICO_SINIESTRO CONSTANT PLS_INTEGER  := 1;
    V_CONCEPTO           T_VALOR_CONCEPTO;
    V_AMPARO_CUOTA       VARCHAR2(2);
    V_AMPARO_ORIGINAL    VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL   VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    IF P_CTX.JURIDICO = C_JURIDICO_SINIESTRO THEN
      P_CTX.COMPLEMENTO := NULL;
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SOLICITUD_SINIESTRADA, C_REGLA);
    END IF;
    SELECT R.APR_CDGO_AMPRO, R.RVL_CNCPTO_VLOR, R.RVL_VLOR
      INTO V_AMPARO_CUOTA, V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
      FROM (SELECT A.APR_CDGO_AMPRO, V.RVL_CNCPTO_VLOR, V.RVL_VLOR
              FROM AMPROS_PRDCTO A
             INNER JOIN RSGOS_VGNTES_AVLOR V
                ON V.RVL_CDGO_AMPRO = A.APR_CDGO_AMPRO AND V.RVL_RAM_CDGO = A.APR_RAM_CDGO
             WHERE A.APR_RAM_CDGO     = P_CTX.RAMO
               AND V.RVL_CNCPTO_VLOR  = C_CNF_CONCEPTO_CUOTA
               AND V.RVL_NMRO_ITEM    = P_CTX.SOLICITUD
               AND V.RVL_NMRO_PLZA    = P_CTX.POLIZA
               AND V.RVL_CLSE_PLZA    = P_CTX.CLASE_POLIZA
             ORDER BY A.APR_CDGO_AMPRO DESC) R
     WHERE ROWNUM = 1;
    V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
    V_CONCEPTO.FECHA_NOVEDAD := FUN_FECHA_CON_HORA_ACTUAL(NVL(P_CTX.FECHA_NOVEDAD, FUN_PRIMER_DIA_MES(P_CTX.PERIODO)));
    P_CTX.AMPARO          := V_AMPARO_CUOTA;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    P_CTX.RECHAZO         := NULL;
    PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
    P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_DECIDIR_RECHAZO(P_ENTRADA, P_CTX);
    END IF;
    P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
    IF FUN_HAY_ERROR(P_CTX) AND P_CTX.RESULTADO.REGLA = 'RN-NEW-54' THEN
      P_CTX.RESULTADO.REGLA := C_REGLA;
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_LOG(C_REGLA, 'sin concepto 02 vigente');
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_MANUAL_CUOTA;

  /*
   * Cesion: por cada amparo adicional vigente (tipo 'A', estado 'V') que la
   * solicitud tuvo, exige la fecha de ingreso original del amparo
   * (REN_TPO_NVDAD = '01'). En el anexo de hogar (tarificacion externa) no
   * exige esa fecha: con la solicitud siniestrada lo omite y si no lo valida con
   * la validacion manual de ingreso en la poliza destino sobre el primer dia
   * del periodo. El rechazo 73 se ignora (Mantis 43578) y cualquier otro rechazo
   * solo deja sin ingresar ese amparo.
   * RN-NEW-84: ingreso de los adicionales vigentes en la poliza destino.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada (P_POLIZA_DESTINO).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA IN T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO) IS
    C_REGLA              CONSTANT VARCHAR2(20) := 'RN-NEW-84';
    C_TIPO_ADICIONAL     CONSTANT VARCHAR2(1)  := 'A';
    C_TARIFICACION_EXT   CONSTANT VARCHAR2(1)  := 'S';
    C_JURIDICO_SINIESTRO CONSTANT PLS_INTEGER  := 1;
    CURSOR C_ADICIONALES(P_RAMO VARCHAR2) IS
      SELECT APR_CDGO_AMPRO, NVL(APR_TRFCION_EXTRNA, 'N') AS TARIFICACION
        FROM AMPROS_PRDCTO
       WHERE APR_RAM_CDGO = P_RAMO
         AND APR_TPO_AMPRO = C_TIPO_ADICIONAL
         AND APR_ESTDO_AMPRO = C_CNF_ESTADO_VIGENTE
       ORDER BY APR_CDGO_AMPRO;
    V_CONCEPTO         T_VALOR_CONCEPTO;
    V_FECHA_ORIGINAL   DATE;
    V_AMPARO_ORIGINAL  VARCHAR2(2) := P_CTX.AMPARO;
    V_ENVIADA_ORIGINAL VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_POLIZA_ORIGINAL  NUMBER      := P_CTX.POLIZA;
  BEGIN
    FOR R_AMPARO IN C_ADICIONALES(P_CTX.RAMO) LOOP
      V_CONCEPTO.CONCEPTO := NULL;
      BEGIN
        SELECT H.RAV_CNCPTO_VLOR, H.RAV_VLOR
          INTO V_CONCEPTO.CONCEPTO, V_CONCEPTO.VALOR_ACTUAL
          FROM (SELECT A.RAV_CNCPTO_VLOR, A.RAV_VLOR
                  FROM RSGOS_RCBOS_AVLOR A
                 INNER JOIN VLRES_PRDCTO P
                    ON P.VPR_RAM_CDGO = A.RAV_RAM_CDGO AND P.VPR_CDGO = A.RAV_CNCPTO_VLOR
                 WHERE A.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                   AND A.RAV_RAM_CDGO   = P_CTX.RAMO
                   AND A.RAV_NMRO_ITEM  = P_CTX.SOLICITUD
                   AND A.RAV_NMRO_PLZA  = P_CTX.POLIZA
                   AND A.RAV_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                   AND A.RAV_CNCPTO_VLOR NOT IN (C_CNF_CONCEPTO_CUOTA, C_CNF_CONCEPTO_RYR_ORIGEN)
                   AND A.RAV_FCHA_MDFCCION =
                       (SELECT MAX(M.RAV_FCHA_MDFCCION)
                          FROM RSGOS_RCBOS_AVLOR M
                         WHERE M.RAV_RAM_CDGO   = P_CTX.RAMO
                           AND M.RAV_NMRO_ITEM  = P_CTX.SOLICITUD
                           AND M.RAV_NMRO_PLZA  = P_CTX.POLIZA
                           AND M.RAV_CLSE_PLZA  = P_CTX.CLASE_POLIZA
                           AND M.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO)
                 ORDER BY A.RAV_CNCPTO_VLOR) H
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_CONCEPTO.CONCEPTO := NULL;
      END;
      IF V_CONCEPTO.CONCEPTO IS NOT NULL AND R_AMPARO.TARIFICACION = C_TARIFICACION_EXT THEN
        IF P_CTX.JURIDICO <> C_JURIDICO_SINIESTRO THEN
          V_CONCEPTO.NUEVO_VALOR   := V_CONCEPTO.VALOR_ACTUAL;
          V_CONCEPTO.FECHA_NOVEDAD := FUN_PRIMER_DIA_MES(P_CTX.PERIODO);
          P_CTX.AMPARO          := R_AMPARO.APR_CDGO_AMPRO;
          P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
          P_CTX.POLIZA          := NVL(NVL(P_CTX.POLIZA_DESTINO, P_ENTRADA.P_POLIZA_DESTINO), P_CTX.POLIZA);
          P_CTX.RECHAZO         := NULL;
          PRC_EJECUTAR_VALIDACION_MANUAL(V_CONCEPTO, P_CTX);
          P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
          P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
          P_CTX.POLIZA          := V_POLIZA_ORIGINAL;
          P_CTX.RECHAZO         := NULL;
        END IF;
      ELSIF V_CONCEPTO.CONCEPTO IS NOT NULL THEN
        SELECT MIN(N.REN_FCHA_NVDAD)
          INTO V_FECHA_ORIGINAL
          FROM RSGOS_RCBOS_NVDAD N
         WHERE N.REN_NMRO_ITEM  = P_CTX.SOLICITUD
           AND N.REN_RAM_CDGO   = P_CTX.RAMO
           AND N.REN_NMRO_PLZA  = P_CTX.POLIZA
           AND N.REN_CLSE_PLZA  = P_CTX.CLASE_POLIZA
           AND N.REN_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
           AND N.REN_TPO_NVDAD  = C_NOV_INGRESO;
        IF V_FECHA_ORIGINAL IS NULL THEN
          P_CTX.COMPLEMENTO := 'Amparo: ' || R_AMPARO.APR_CDGO_AMPRO;
          PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA, C_REGLA);
        END IF;
      END IF;
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO          := V_AMPARO_ORIGINAL;
      P_CTX.NOVEDAD_ENVIADA := V_ENVIADA_ORIGINAL;
      P_CTX.POLIZA          := V_POLIZA_ORIGINAL;
      PRC_TRATAR_EXCEPCION(P_CTX, C_REGLA, SQLCODE);
  END PRC_VALIDAR_ADICIONALES_CESION;

  /* ======================================================================
     SECCION 5: persistencia (certificados, rechazos, novedades, direcciones,
     vigentes, retiro, aumento, cambio de inmueble, devoluciones, reingreso,
     tasa y cesion). Ningun procedimiento de esta seccion hace COMMIT ni
     ROLLBACK propio: la confirmacion la decide la operacion publica (DA-20).
     ====================================================================== */

  /*
   * Obtiene el numero de extracto y el siguiente certificado (CER_SEQ).
   * RN-NEW-41: sin numeracion de extractos se rechaza.
   * Origen: INGRESO_SEGURO de la forma (patron de creacion del certificado).
   * @param P_CTX Contexto de la operacion (deja CERTIFICADO y NUMERO_EXTRACTO).
   */
  PROCEDURE PRC_OBTENER_NUMERACION_EXTRACTO(P_CTX IN OUT T_CONTEXTO) IS
    V_EXTRACTO NUMBER;
  BEGIN
    SELECT CSE_NMRO_EXTRCTO INTO V_EXTRACTO FROM CNSCTVOS_EXTRCTOS;
    SELECT CER_SEQ.NEXTVAL INTO P_CTX.CERTIFICADO FROM DUAL;
    P_CTX.NUMERO_EXTRACTO := V_EXTRACTO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_NUMERACION_EXTRACTOS, 'RN-NEW-41');
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, 'RN-NEW-41');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-41', SQLCODE);
  END PRC_OBTENER_NUMERACION_EXTRACTO;

  /*
   * Inserta el certificado del periodo copiando la poliza y actualiza PLZAS.POL_NMRO_CRTFCDO.
   * RN-NEW-41: valores fijos 30 dias, '1', 'I', '00', 100 y 100, primer a ultimo dia del periodo.
   * RN-NEW-16: la creacion ocurre en la fase de persistencia (D-02).
   * Origen: INGRESO_SEGURO de la forma (INSERT INTO CRTFCDOS ... FROM PLZAS).
   * @param P_CTX Contexto de la operacion (usa CERTIFICADO, POLIZA, PERIODO y USUARIO).
   */
  PROCEDURE PRC_INSERTAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO) IS
    V_DESDE DATE := TRUNC(P_CTX.PERIODO, 'MM');
    V_HASTA DATE := LAST_DAY(P_CTX.PERIODO);
  BEGIN
    BEGIN
      -- PENDIENTE: lista de columnas de CRTFCDOS (no esta en el brief); el INSERT conserva el orden de la forma.
      INSERT INTO CRTFCDOS
      SELECT P_CTX.CERTIFICADO, POL_NMRO_PLZA, POL_CDGO_CLSE, POL_RAM_CDGO, POL_CLSE_CRTFCDO,
             POL_CDGO_CIASGRO, POL_CDGO_MNDA, C_CERT_CONTROL, POL_PRS_NMRO_IDNTFCCION,
             POL_PRS_TPO_IDNTFCCION, C_CNF_CERT_DIAS, V_HASTA,
             SYSDATE, V_DESDE, POL_TPO_PRDCCION, C_CERT_CODIGO,
             POL_CMBIO, C_CNF_CERT_PORC, C_CNF_CERT_PORC, POL_PRCNTJE_IVA, POL_PRCNTJE_CMSION, C_CERT_TIPO,
             POL_GSTOS_EXPDCION, POL_VLOR_CMSION, POL_VLOR_PRMA_NTA,
             POL_VLOR_PRMA_TTAL, 0, POL_VLO_ASEGRBLE, POL_VLOR_IVA, P_CTX.USUARIO,
             0, 0, SYSDATE, 0, 0, NULL, V_DESDE, POL_VLOR_PRMA_TTAL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = P_CTX.POLIZA
         AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
         AND POL_RAM_CDGO  = P_CTX.RAMO;
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        PRC_LOG('RN-NEW-41', 'certificado ya existe, se conserva');
    END;
    UPDATE PLZAS
       SET POL_NMRO_CRTFCDO = P_CTX.CERTIFICADO
     WHERE POL_NMRO_PLZA = P_CTX.POLIZA
       AND POL_CDGO_CLSE = P_CTX.CLASE_POLIZA
       AND POL_RAM_CDGO  = P_CTX.RAMO;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-41', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-41', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_CREAR_CERTIFICADO, 'RN-NEW-41');
      END IF;
  END PRC_INSERTAR_CERTIFICADO;

  /*
   * Crea el certificado del periodo: numeracion mas insercion.
   * RN-NEW-41, RN-NEW-16.
   * Origen: INGRESO_SEGURO y TRAER_FECHA de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CREAR_CERTIFICADO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_OBTENER_NUMERACION_EXTRACTO(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_INSERTAR_CERTIFICADO(P_CTX);
    END IF;
  END PRC_CREAR_CERTIFICADO;

  /*
   * Busca el certificado de la poliza con ADMSISA.BUSCAR_CERTIFICADO. Si es nulo o 0 lo crea
   * (P_CREAR = TRUE) o rechaza (P_CREAR = FALSE).
   * RN-NEW-41, RN-NEW-54, RN-NEW-65.
   * Origen: INGRESO_SEGURO, RETIRO_SEGURO y AUMENTO_SEGURO de la forma.
   * @param P_CREAR TRUE crea el certificado cuando no existe.
   * @param P_CTX   Contexto de la operacion (deja CERTIFICADO).
   */
  PROCEDURE PRC_BUSCAR_CERTIFICADO(P_CREAR IN BOOLEAN, P_CTX IN OUT T_CONTEXTO) IS
    V_CERTIFICADO NUMBER;
  BEGIN
    ADMSISA.BUSCAR_CERTIFICADO(P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO, V_CERTIFICADO);
    IF V_CERTIFICADO IS NULL OR V_CERTIFICADO = 0 THEN
      IF P_CREAR THEN
        PRC_CREAR_CERTIFICADO(P_CTX);
      ELSE
        PRC_SET_ERROR(P_CTX, C_ERR_CERTIFICADO_NO_ENCONTRADO, 'RN-NEW-54');
      END IF;
    ELSE
      P_CTX.CERTIFICADO := V_CERTIFICADO;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-41', SQLCODE);
  END PRC_BUSCAR_CERTIFICADO;

  /*
   * Registra el rechazo de la novedad con ADMSISA.INSERTA_RECHAZO, creando el certificado si no
   * existe. Solo con fecha de novedad desde SYSDATE menos 12 meses. Resultado: notificacion.
   * RN-NEW-40.
   * Origen: INGRESO_SEGURO de la forma (respuesta Si a 'Desea Rechazar la novedad?').
   * @param P_CTX Contexto de la operacion (usa RECHAZO y FECHA_NOVEDAD).
   */
  PROCEDURE PRC_REGISTRAR_RECHAZO(P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
  BEGIN
    IF P_CTX.FECHA_NOVEDAD < ADD_MONTHS(SYSDATE, -C_CNF_MESES_VENTANA) THEN
      PRC_LOG('RN-NEW-40', 'fecha fuera de la ventana, el rechazo no se registra');
      RETURN;
    END IF;
    PRC_BUSCAR_CERTIFICADO(TRUE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    ADMSISA.INSERTA_RECHAZO(P_CTX.CERTIFICADO, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO,
                            P_CTX.RECHAZO, 0, '0', P_CTX.SOLICITUD, P_CTX.USUARIO, V_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      PRC_LOG('RN-NEW-40', V_MENSAJE);
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTRAR_RECHAZO, 'RN-NEW-40');
    ELSE
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_RECHAZO_REGISTRADO, 'RN-NEW-40');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-40', SQLCODE);
  END PRC_REGISTRAR_RECHAZO;

  /*
   * Registra la auditoria de la diferencia de valor con ADMSISA.INSERTAR_AUDITORIA, usando el tipo
   * de novedad real de la operacion (D-11).
   * RN-NEW-43, RN-NEW-68, RN-011, RN-NEW-69.
   * Origen: INGRESO_SEGURO, AUMENTO_SEGURO y CAMBIO_INMUEBLE de la forma (insertar_auditoria).
   * @param P_CONCEPTO Concepto con valor actual y nuevo valor.
   * @param P_MOTIVO   Motivo de la auditoria.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_AUDITAR_NOVEDAD(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                P_MOTIVO   IN VARCHAR2,
                                P_CTX      IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000) := P_CTX.MENSAJE_RUTINA;
  BEGIN
    ADMSISA.INSERTAR_AUDITORIA(C_TABLA_AUDITORIA, TO_CHAR(SYSDATE), P_CTX.AMPARO, P_CTX.RAMO,
                               TO_CHAR(P_CTX.SOLICITUD), TO_CHAR(P_CTX.POLIZA), P_CTX.NOVEDAD,
                               NULL, NULL, NULL, NULL, C_COLUMNA_AUDITORIA,
                               TO_CHAR(P_CONCEPTO.VALOR_ACTUAL), TO_CHAR(P_CONCEPTO.NUEVO_VALOR),
                               P_CTX.MODULO, P_CTX.USUARIO, SYSDATE, P_MOTIVO, V_MENSAJE);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-43', SQLCODE);
  END PRC_AUDITAR_NOVEDAD;

  /*
   * Llama PKG_OPERACION.PRC_NOVEDADES con los parametros del contexto (novedad enviada, fecha con
   * hora, valor anterior y nuevo, tasa especial, ENTRO) y evalua el mensaje. Una respuesta de error
   * es transaccion abortada: la rutina ya hizo ROLLBACK de la sesion (DA-20).
   * RN-NEW-42: con cuota sola (CONTADOR = 1) el ingreso se envia como aumento.
   * Origen: INGRESO_SEGURO de la forma (PKG_OPERACION.PRC_NOVEDADES).
   * @param P_CONCEPTO Concepto que se procesa.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_LLAMAR_PRC_NOVEDADES(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                     P_CTX      IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
  BEGIN
    IF P_CTX.NOVEDAD = C_NOV_INGRESO AND P_CTX.CONTADOR = 1 THEN
      P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    END IF;
    PKG_OPERACION.PRC_NOVEDADES(P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO,
                                P_CTX.SUCURSAL, P_CTX.COMPANIA, P_CTX.FECHA_NOVEDAD, P_CTX.AMPARO,
                                P_CONCEPTO.CONCEPTO, P_CTX.VALOR_ANTERIOR, P_CTX.CERTIFICADO,
                                P_CTX.VALOR_NUEVO, P_CTX.NOVEDAD_ENVIADA, P_CTX.ENTRO, P_CTX.MODULO,
                                V_MENSAJE, P_CTX.USUARIO, P_CTX.TASA_ESPECIAL, P_CTX.BANDERA_NVD_2,
                                TO_CHAR(P_CTX.PERIODO, C_FORMATO_PERIODO), NULL, NULL,
                                P_CTX.BANDERA_NVD_3);
    P_CTX.MENSAJE_RUTINA := V_MENSAJE;
    PRC_EVALUAR_MENSAJE_NOVEDADES(V_MENSAJE, 'RN-NEW-42', P_CTX);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-42', SQLCODE);
  END PRC_LLAMAR_PRC_NOVEDADES;

  /*
   * Guarda el rastro de la cuota de administracion (concepto '02') en NVDDES_CTA: borra el tipo '01'
   * de la misma fecha e inserta el rastro; ante DUP_VAL_ON_INDEX actualiza fecha y usuario.
   * RN-NEW-44.
   * Origen: INGRESO_SEGURO de la forma (Mantis 76421, MABO 03/01/2019).
   * @param P_CONCEPTO Concepto procesado.
   * @param P_CTX      Contexto de la operacion (tipo = NOVEDAD_ENVIADA, puede ser '04').
   */
  PROCEDURE PRC_GUARDAR_RASTRO_CUOTA_INGRESO(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                             P_CTX      IN OUT T_CONTEXTO) IS
    V_FECHA DATE := TRUNC(P_CONCEPTO.FECHA_NOVEDAD);
  BEGIN
    IF P_CONCEPTO.CONCEPTO <> C_CNF_CONCEPTO_CUOTA THEN
      RETURN;
    END IF;
    PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    DELETE FROM NVDDES_CTA
     WHERE NVC_CDGO_AMPRO = P_CTX.AMPARO AND NVC_NMRO_ITEM = P_CTX.SOLICITUD
       AND NVC_NMRO_PLZA = P_CTX.POLIZA AND NVC_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND NVC_RAM_CDGO = P_CTX.RAMO AND NVC_TPO_NVDAD = C_NOV_INGRESO
       AND NVC_FCHA_NVDAD = V_FECHA;
    BEGIN
      INSERT INTO NVDDES_CTA
        (NVC_CDGO_AMPRO, NVC_NMRO_ITEM, NVC_NMRO_PLZA, NVC_CLSE_PLZA, NVC_RAM_CDGO,
         NVC_TPO_NVDAD, NVC_FCHA_NVDAD, NVC_NMRO_CRTFCDO, NVC_USRIO, NVC_FCHA_ACTLZCION)
      VALUES
        (P_CTX.AMPARO, P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO,
         P_CTX.NOVEDAD_ENVIADA, V_FECHA, P_CTX.CERTIFICADO, P_CTX.USUARIO, SYSDATE);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        UPDATE NVDDES_CTA
           SET NVC_FCHA_ACTLZCION = SYSDATE, NVC_USRIO = P_CTX.USUARIO
         WHERE NVC_CDGO_AMPRO = P_CTX.AMPARO AND NVC_NMRO_ITEM = P_CTX.SOLICITUD
           AND NVC_NMRO_PLZA = P_CTX.POLIZA AND NVC_CLSE_PLZA = P_CTX.CLASE_POLIZA
           AND NVC_RAM_CDGO = P_CTX.RAMO AND NVC_TPO_NVDAD = P_CTX.NOVEDAD_ENVIADA
           AND NVC_FCHA_NVDAD = V_FECHA AND NVC_NMRO_CRTFCDO = P_CTX.CERTIFICADO;
    END;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-44', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-44', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-44');
      END IF;
  END PRC_GUARDAR_RASTRO_CUOTA_INGRESO;

  /*
   * Actualiza destino y tipo de inmueble en SLCTDES_ESTDIOS cuando difieren de los actuales.
   * Si no actualiza fila, rechaza.
   * RN-NEW-45.
   * Origen: INGRESO_SEGURO de la forma (GLOBAL.DESTINO y GLOBAL.TIPO).
   * @param P_ENTRADA Datos de entrada (P_DESTINO_INMUEBLE y P_TIPO_INMUEBLE).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_ACTUALIZAR_DESTINO_TIPO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_ENTRADA.P_DESTINO_INMUEBLE IS NOT NULL
       AND (P_CTX.DESTINO_INMUEBLE IS NULL OR P_ENTRADA.P_DESTINO_INMUEBLE <> P_CTX.DESTINO_INMUEBLE) THEN
      UPDATE SLCTDES_ESTDIOS SET SES_DSTNO_INMBLE = P_ENTRADA.P_DESTINO_INMUEBLE
       WHERE SES_NMRO = P_CTX.SOLICITUD;
      IF SQL%ROWCOUNT = 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-45');
        RETURN;
      END IF;
      P_CTX.DESTINO_INMUEBLE := P_ENTRADA.P_DESTINO_INMUEBLE;
    END IF;
    IF P_ENTRADA.P_TIPO_INMUEBLE IS NOT NULL
       AND (P_CTX.TIPO_INMUEBLE IS NULL OR P_ENTRADA.P_TIPO_INMUEBLE <> P_CTX.TIPO_INMUEBLE) THEN
      UPDATE SLCTDES_ESTDIOS SET SES_TPO_INMBLE = P_ENTRADA.P_TIPO_INMUEBLE
       WHERE SES_NMRO = P_CTX.SOLICITUD;
      IF SQL%ROWCOUNT = 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-45');
        RETURN;
      END IF;
      P_CTX.TIPO_INMUEBLE := P_ENTRADA.P_TIPO_INMUEBLE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-45', SQLCODE);
  END PRC_ACTUALIZAR_DESTINO_TIPO;

  /*
   * Actualiza la direccion de riesgo 'R' de la solicitud. Los datos no enviados se conservan.
   * RN-NEW-92, RN-NEW-46, RN-NEW-48, RN-NEW-49.
   * Origen: INGRESO_SEGURO de la forma (UPDATE DIRECCIONES con GLOBAL.UPD_DIR) y bloque DIR.
   * @param P_ENTRADA Datos de entrada de la direccion.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_ACTUALIZAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    UPDATE DIRECCIONES
       SET DI_DIVPOL_CODIGO = NVL(P_ENTRADA.P_CIUDAD, DI_DIVPOL_CODIGO),
           DI_DIRECCION     = NVL(NVL(P_CTX.DIRECCION_ESTANDAR, P_ENTRADA.P_DIRECCION), DI_DIRECCION),
           DI_TLFNO         = NVL(P_ENTRADA.P_TELEFONO, DI_TLFNO),
           DI_ESTRTO        = NVL(P_ENTRADA.P_ESTRATO, DI_ESTRTO),
           DI_AREA          = NVL(P_ENTRADA.P_AREA, DI_AREA),
           DI_EXTNSION      = NVL(P_ENTRADA.P_EXTENSION, DI_EXTNSION)
     WHERE DI_SOLICITUD = P_CTX.SOLICITUD
       AND DI_TPO_DRCCION = C_TIPO_DIRECCION_RIESGO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-92');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-92', SQLCODE);
  END PRC_ACTUALIZAR_DIRECCION_RIESGO;

  /*
   * Inserta la direccion de riesgo 'R' con usuario de la entrada y SYSDATE. Verifica el parametro de
   * ciudad principal de PRMTROS (D-23). DUP_VAL_ON_INDEX se propaga: lo trata el llamador.
   * RN-NEW-90, RN-NEW-91, RN-NEW-46, RN-NEW-48.
   * Origen: INGRESO_SEGURO de la forma y bloque DIR (PRE-INSERT).
   * @param P_ENTRADA Datos de entrada de la direccion.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_CIUDAD_PRINCIPAL VARCHAR2(30);
  BEGIN
    IF P_CTX.CIUDAD_PRINCIPAL IS NULL THEN
      BEGIN
        SELECT RTRIM(SUBSTR(PAR_RFRNCIA, 1, 6)) INTO V_CIUDAD_PRINCIPAL
          FROM PRMTROS
         WHERE PAR_MDLO = C_CNF_PARAM_CIUDAD_MODULO AND PAR_CDGO = C_CNF_PARAM_CIUDAD_CODIGO
           AND PAR_SUC_CDGO = P_CTX.SUCURSAL AND PAR_SUC_CIA_CDGO = P_CTX.COMPANIA;
        P_CTX.CIUDAD_PRINCIPAL := V_CIUDAD_PRINCIPAL;
      EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
          PRC_SET_ERROR(P_CTX, C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA, 'RN-NEW-46');
          RETURN;
      END;
    END IF;
    INSERT INTO DIRECCIONES
      (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCCION,
       DI_TLFNO, DI_EXTNSION, DI_ESTRTO, DI_AREA)
    VALUES
      (P_CTX.SOLICITUD, C_TIPO_DIRECCION_RIESGO, NVL(P_CTX.DIRECCION_ESTANDAR, P_ENTRADA.P_DIRECCION),
       P_ENTRADA.P_CIUDAD, P_CTX.USUARIO, SYSDATE, P_ENTRADA.P_TELEFONO, P_ENTRADA.P_EXTENSION,
       P_ENTRADA.P_ESTRATO, P_ENTRADA.P_AREA);
  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      RAISE;
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-91', SQLCODE);
  END PRC_INSERTAR_DIRECCION_RIESGO;

  /*
   * Ingreso con amparo '01' u '11': inserta la direccion 'R' si no existe; si existe y cambio la
   * actualiza; ante DUP_VAL_ON_INDEX actualiza solo si cambio.
   * RN-NEW-46, RN-NEW-48, RN-NEW-49.
   * Origen: INGRESO_SEGURO y WHEN-VALIDATE-ITEM (SES.SES_DRCCION) de la forma.
   * @param P_ENTRADA Datos de entrada de la direccion.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_UPSERT_DIRECCION_RIESGO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.AMPARO NOT IN (C_CNF_AMPARO_BASICO, C_CNF_AMPARO_METRAJE) THEN
      RETURN;
    END IF;
    IF NOT P_CTX.TIENE_DIRECCION_R THEN
      BEGIN
        PRC_INSERTAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX);
      EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
          IF P_CTX.DIRECCION_CAMBIO THEN
            PRC_ACTUALIZAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX);
          END IF;
      END;
    ELSIF P_CTX.DIRECCION_CAMBIO THEN
      PRC_ACTUALIZAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX);
    END IF;
  END PRC_UPSERT_DIRECCION_RIESGO;

  /*
   * Amparo '01' sin fila en DATOS_CONTRATOS: por cada concepto de RSGOS_VGNTES_AVLOR llama
   * PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO con los parametros comerciales. No hace COMMIT.
   * RN-NEW-47, RN-008: para destino 'C' usa tipo de aumento, porcentaje e IVA comercial; otro destino NULL.
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CREAR_DATOS_CONTRATO(P_CTX IN OUT T_CONTEXTO) IS
    V_EXISTE   NUMBER;
    V_COMERCIAL BOOLEAN := NVL(P_CTX.DESTINO_INMUEBLE, '*') = 'C';
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    SELECT COUNT(*) INTO V_EXISTE FROM DATOS_CONTRATOS WHERE SOLICITUD = P_CTX.SOLICITUD;
    IF V_EXISTE > 0 THEN
      RETURN;
    END IF;
    IF V_COMERCIAL AND P_CTX.TIPO_AUMENTO IS NULL AND P_CTX.PORCENTAJE IS NULL
       AND P_CTX.IVA_COMERCIAL IS NULL THEN
      PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX);
    END IF;
    FOR R_CONCEPTO IN (SELECT RVL_CNCPTO_VLOR FROM RSGOS_VGNTES_AVLOR
                        WHERE RVL_NMRO_ITEM = P_CTX.SOLICITUD
                          AND RVL_CDGO_AMPRO = C_CNF_AMPARO_BASICO
                        ORDER BY RVL_CNCPTO_VLOR) LOOP
      PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO(
        P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO, R_CONCEPTO.RVL_CNCPTO_VLOR,
        P_CTX.DESTINO_INMUEBLE, NULL,
        CASE WHEN V_COMERCIAL THEN P_CTX.TIPO_AUMENTO END,
        CASE WHEN V_COMERCIAL THEN P_CTX.PORCENTAJE END,
        CASE WHEN V_COMERCIAL THEN P_CTX.IVA_COMERCIAL END);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-47', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-47', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_CREAR_DATOS_CONTRATO, 'RN-NEW-47');
      END IF;
  END PRC_CREAR_DATOS_CONTRATO;

  /*
   * Amparo 13 sin error: guarda el IVA de la clausula penal con PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL.
   * RN-009.
   * Origen: INGRESO_SEGURO de la forma (SLC.CHK_IVA).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GUARDAR_IVA_CLAUSULA_PENAL(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL AND NOT FUN_HAY_ERROR(P_CTX) THEN
      -- PENDIENTE: P_CHK_IVA no esta en T_CONTEXTO; se toma de IVA_COMERCIAL, que la orquestacion debe cargar con P_CHK_IVA.
      PKG_OPERACION.PRC_GUARDA_IVA_CLSLA_PENL(P_CTX.SOLICITUD, P_CTX.AMPARO,
                                              NVL(P_CTX.IVA_COMERCIAL, C_BANDERA_N));
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-009', SQLCODE);
  END PRC_GUARDAR_IVA_CLAUSULA_PENAL;

  /*
   * Novedades 01 y 05: una fila en PD_NOVEDADES_SEGURO por concepto con NUEVO_VALOR mayor que cero.
   * RN-NEW-50.
   * Origen: PRC_GRABA_NOVEDAD de la forma (rama 01 y 05).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      IF NVL(V_CONCEPTO.NUEVO_VALOR, 0) > 0 THEN
        INSERT INTO PD_NOVEDADES_SEGURO
          (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD,
           FECHA_CREACION, USUARIO_CREACION, ESTADO)
        VALUES
          (SEQ_NVDDES_SEGURO.NEXTVAL, P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.NOVEDAD,
           V_CONCEPTO.CONCEPTO, V_CONCEPTO.NUEVO_VALOR,
           TRUNC(NVL(V_CONCEPTO.FECHA_NOVEDAD, P_CTX.FECHA_NOVEDAD)), SYSDATE, P_CTX.USUARIO,
           C_CNF_ESTADO_NOVEDAD);
      END IF;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-50', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-50', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_GRABAR_NOVEDAD, 'RN-NEW-50');
      END IF;
  END PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO;

  /*
   * Novedades 02, 04, 06 y 07: fila por concepto con valor actual distinto del nuevo (poliza actual) y,
   * en 06, 02 y 07, una fila adicional con la poliza destino (06) o la actual.
   * RN-NEW-51.
   * Origen: PRC_GRABA_NOVEDAD de la forma (rama 02, 04, 06 y 07).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GRABAR_NOVEDAD_CAMBIO_VALOR(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_CAMBIO   BOOLEAN;
    V_INSERTAR BOOLEAN;
    V_POLIZA   NUMBER;
    V_VALOR    NUMBER;
  BEGIN
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      V_CAMBIO := NVL(V_CONCEPTO.VALOR_ACTUAL, 0) <> NVL(V_CONCEPTO.NUEVO_VALOR, 0);
      -- Fila 1: poliza actual si el valor cambio. Fila 2: poliza destino (06) o actual en 06, 02 y 07.
      FOR V_FILA IN 1 .. 2 LOOP
        IF V_FILA = 1 THEN
          V_INSERTAR := V_CAMBIO;
          V_POLIZA   := P_CTX.POLIZA;
          V_VALOR    := V_CONCEPTO.NUEVO_VALOR;
        ELSE
          V_INSERTAR := P_CTX.NOVEDAD IN (C_NOV_CESION, C_NOV_RETIRO, C_NOV_CAMBIO_INMUEBLE);
          V_POLIZA   := CASE WHEN P_CTX.NOVEDAD = C_NOV_CESION THEN P_CTX.POLIZA_DESTINO
                             ELSE P_CTX.POLIZA END;
          V_VALOR    := CASE WHEN V_CAMBIO OR P_CTX.NOVEDAD = C_NOV_RETIRO
                             THEN V_CONCEPTO.NUEVO_VALOR ELSE 0 END;
        END IF;
        IF V_INSERTAR THEN
          INSERT INTO PD_NOVEDADES_SEGURO
            (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD,
             FECHA_CREACION, USUARIO_CREACION, ESTADO)
          VALUES
            (SEQ_NVDDES_SEGURO.NEXTVAL, P_CTX.SOLICITUD, V_POLIZA, P_CTX.NOVEDAD,
             V_CONCEPTO.CONCEPTO, V_VALOR,
             TRUNC(NVL(V_CONCEPTO.FECHA_NOVEDAD, P_CTX.FECHA_NOVEDAD)), SYSDATE, P_CTX.USUARIO,
             C_CNF_ESTADO_NOVEDAD);
        END IF;
      END LOOP;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-51', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-51', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_GRABAR_NOVEDAD, 'RN-NEW-51');
      END IF;
  END PRC_GRABAR_NOVEDAD_CAMBIO_VALOR;

  /*
   * Novedades 03, 09, 10, 15 y 17: una fila con concepto '01' y valor 0 (03, 15, 17) o el valor de la
   * devolucion (09, 10, tomado de VALOR_NUEVO). La novedad 15 tambien graba (DA-14).
   * RN-NEW-52.
   * Origen: PRC_GRABA_NOVEDAD de la forma (rama 03, 09, 10 y 17).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GRABAR_NOVEDAD_UNICA(P_CTX IN OUT T_CONTEXTO) IS
    V_VALOR NUMBER;
  BEGIN
    IF P_CTX.NOVEDAD NOT IN (C_NOV_MODIFICACION, C_NOV_DEVOLUCION, C_NOV_DEVOLUCION_POLIZA,
                             C_NOV_RETIRO_CUOTA, C_NOV_DIRECCION) THEN
      PRC_SET_ERROR(P_CTX, C_ERR_GRABAR_NOVEDAD, 'RN-NEW-52');
      RETURN;
    END IF;
    V_VALOR := CASE WHEN P_CTX.NOVEDAD IN (C_NOV_DEVOLUCION, C_NOV_DEVOLUCION_POLIZA)
                    THEN NVL(P_CTX.VALOR_NUEVO, 0) ELSE 0 END;
    INSERT INTO PD_NOVEDADES_SEGURO
      (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD,
       FECHA_CREACION, USUARIO_CREACION, ESTADO)
    VALUES
      (SEQ_NVDDES_SEGURO.NEXTVAL, P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.NOVEDAD,
       C_CNF_CONCEPTO_NOVEDAD_UNICA, V_VALOR, TRUNC(NVL(P_CTX.FECHA_NOVEDAD, P_CTX.PERIODO)),
       SYSDATE, P_CTX.USUARIO, C_CNF_ESTADO_NOVEDAD);
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-52', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-52', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_GRABAR_NOVEDAD, 'RN-NEW-52');
      END IF;
  END PRC_GRABAR_NOVEDAD_UNICA;

  /*
   * Graba la novedad de PD_NOVEDADES_SEGURO segun la novedad del contexto.
   * RN-NEW-50, RN-NEW-51, RN-NEW-52.
   * Origen: PRC_GRABA_NOVEDAD de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GRABAR_NOVEDAD(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.NOVEDAD IN (C_NOV_INGRESO, C_NOV_REINGRESO) THEN
      PRC_GRABAR_NOVEDAD_INGRESO_REINGRESO(P_CTX);
    ELSIF P_CTX.NOVEDAD IN (C_NOV_RETIRO, C_NOV_AUMENTO, C_NOV_CESION, C_NOV_CAMBIO_INMUEBLE) THEN
      PRC_GRABAR_NOVEDAD_CAMBIO_VALOR(P_CTX);
    ELSE
      PRC_GRABAR_NOVEDAD_UNICA(P_CTX);
    END IF;
  END PRC_GRABAR_NOVEDAD;

  /*
   * Borra de la solicitud RSGOS_VGNTES_NITS, RSGOS_VGNTES_NVLOR y RSGOS_VGNTES_NVDDES.
   * RN-NEW-59.
   * Origen: VALIDA_RETIRO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ELIMINAR_VIGENTES_DETALLE(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    DELETE FROM RSGOS_VGNTES_NITS WHERE RVN_NMRO_ITEM = P_CTX.SOLICITUD;
    DELETE FROM RSGOS_VGNTES_NVLOR WHERE RVNV_NMRO_ITEM = P_CTX.SOLICITUD;
    DELETE FROM RSGOS_VGNTES_NVDDES WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-59', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-59', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_BORRAR_VIGENTES, 'RN-NEW-59');
      END IF;
  END PRC_ELIMINAR_VIGENTES_DETALLE;

  /*
   * Borra de la solicitud RSGOS_VGNTES_VLRES, RSGOS_VGNTES_AVLOR y RSGOS_VGNTES_AMPRO.
   * RN-NEW-59.
   * Origen: VALIDA_RETIRO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ELIMINAR_VIGENTES_VALORES(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    DELETE FROM RSGOS_VGNTES_VLRES WHERE RVV_NMRO_ITEM = P_CTX.SOLICITUD;
    DELETE FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = P_CTX.SOLICITUD;
    DELETE FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = P_CTX.SOLICITUD;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-59', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-59', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_BORRAR_VIGENTES, 'RN-NEW-59');
      END IF;
  END PRC_ELIMINAR_VIGENTES_VALORES;

  /*
   * Borra SLCTDES_VGNTES y RSGOS_VGNTES de la solicitud.
   * RN-NEW-59.
   * Origen: VALIDA_RETIRO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ELIMINAR_VIGENTES_SOLICITUD(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    DELETE FROM SLCTDES_VGNTES WHERE SVI_NMRO_ITEM = P_CTX.SOLICITUD;
    DELETE FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-59', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-59', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_BORRAR_VIGENTES, 'RN-NEW-59');
      END IF;
  END PRC_ELIMINAR_VIGENTES_SOLICITUD;

  /*
   * Si tras el retiro la solicitud quedo sin amparo basico borra todos los vigentes, hijos primero.
   * Sin COMMIT interno (D-14).
   * RN-NEW-26, RN-NEW-59.
   * Origen: VALIDA_RETIRO y HACER_COMMIT de la forma (Mantis 66956).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ELIMINAR_VIGENTES(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VERIFICAR_SIN_BASICO(P_CTX);
    IF FUN_HAY_ERROR(P_CTX) OR NOT P_CTX.SIN_BASICO THEN
      RETURN;
    END IF;
    PRC_ELIMINAR_VIGENTES_DETALLE(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_ELIMINAR_VIGENTES_VALORES(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_ELIMINAR_VIGENTES_SOLICITUD(P_CTX);
    END IF;
  END PRC_ELIMINAR_VIGENTES;

  /*
   * Si hay devolucion '09' del periodo en RSGOS_RCBOS_NVDAD copia las filas de RSGOS_VGNTES_NVDDES
   * tipo '09' a NVDDES con el certificado y borra las de RSGOS_RCBOS_NVDAD.
   * RN-NEW-58.
   * Origen: DEVOLUCION de la forma (se invoca tras cada amparo del retiro).
   * @param P_CTX Contexto de la operacion (usa AMPARO, PERIODO y CERTIFICADO).
   */
  PROCEDURE PRC_TRASLADAR_DEVOLUCIONES(P_CTX IN OUT T_CONTEXTO) IS
    V_CANTIDAD NUMBER;
    V_PERIODO  DATE := TRUNC(P_CTX.PERIODO, 'MM');
  BEGIN
    SELECT COUNT(REN_NMRO_ITEM) INTO V_CANTIDAD
      FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO AND REN_TPO_NVDAD = C_NOV_DEVOLUCION
       AND TRUNC(REN_FCHA_NVDAD) = V_PERIODO;
    IF V_CANTIDAD = 0 THEN
      RETURN;
    END IF;
    -- PENDIENTE: lista de columnas de NVDDES (no esta en el brief); el INSERT conserva el orden de la forma.
    INSERT INTO NVDDES
    SELECT RIVN_FCHA_NVDAD, RIVN_CDGO_AMPRO, RIVN_RAM_CDGO, RIVN_NMRO_ITEM, RIVN_NMRO_PLZA,
           RIVN_CLSE_PLZA, RIVN_TPO_NVDAD, RIVN_VLOR_DFRNCIA, RIVN_FCHA_MDFCCION, RIVN_USRIO,
           P_CTX.CERTIFICADO
      FROM RSGOS_VGNTES_NVDDES
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD AND RIVN_NMRO_PLZA = P_CTX.POLIZA
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RIVN_TPO_NVDAD = C_NOV_DEVOLUCION
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO AND TRUNC(RIVN_FCHA_NVDAD) = V_PERIODO;
    DELETE FROM RSGOS_RCBOS_NVDAD
     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO AND REN_NMRO_ITEM = P_CTX.SOLICITUD
       AND REN_NMRO_PLZA = P_CTX.POLIZA AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND REN_RAM_CDGO = P_CTX.RAMO AND REN_TPO_NVDAD = C_NOV_DEVOLUCION
       AND TRUNC(REN_FCHA_NVDAD) = V_PERIODO;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-58', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-58', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-58');
      END IF;
  END PRC_TRASLADAR_DEVOLUCIONES;

  /*
   * Retiro del basico: recorre los amparos del ramo en orden descendente y sus conceptos vigentes con
   * PRC_NOVEDADES de retiro y nuevo valor 0 (PRC_VALIDA_MANUAL ya se ejecuto); tras cada amparo
   * traslada las devoluciones. ENTRO permanece en 0 como en la forma.
   * RN-NEW-54, RN-NEW-58.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada (fecha de respaldo en P_VALORES).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_PERSISTIR_RETIRO_BASICO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_AMPARO_ORIGEN  VARCHAR2(2) := P_CTX.AMPARO;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_FECHA          DATE := P_CTX.FECHA_NOVEDAD;
    V_CONCEPTO       T_VALOR_CONCEPTO;
  BEGIN
    IF V_FECHA IS NULL AND P_ENTRADA.P_VALORES.COUNT > 0 THEN
      V_FECHA := P_ENTRADA.P_VALORES(P_ENTRADA.P_VALORES.FIRST).FECHA_NOVEDAD;
    END IF;
    PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    P_CTX.FECHA_NOVEDAD   := FUN_FECHA_CON_HORA_ACTUAL(V_FECHA);
    P_CTX.VALOR_NUEVO     := 0;
    FOR R_AMPARO IN (SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO
                      WHERE APR_RAM_CDGO = P_CTX.RAMO ORDER BY APR_CDGO_AMPRO DESC) LOOP
      P_CTX.AMPARO := R_AMPARO.APR_CDGO_AMPRO;
      P_CTX.ENTRO  := 0;
      FOR R_VALOR IN (SELECT RVL.RVL_CNCPTO_VLOR, RVL.RVL_VLOR
                        FROM RSGOS_VGNTES_AVLOR RVL
                       INNER JOIN VLRES_PRDCTO VPR
                          ON VPR.VPR_CDGO = RVL.RVL_CNCPTO_VLOR AND VPR.VPR_RAM_CDGO = P_CTX.RAMO
                       WHERE RVL.RVL_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                         AND RVL.RVL_NMRO_ITEM = P_CTX.SOLICITUD AND RVL.RVL_NMRO_PLZA = P_CTX.POLIZA
                         AND RVL.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RVL.RVL_RAM_CDGO = P_CTX.RAMO
                       ORDER BY RVL.RVL_CNCPTO_VLOR) LOOP
        V_CONCEPTO.CONCEPTO := R_VALOR.RVL_CNCPTO_VLOR;
        P_CTX.VALOR_ANTERIOR := R_VALOR.RVL_VLOR;
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        EXIT WHEN FUN_HAY_ERROR(P_CTX);
      END LOOP;
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
      PRC_TRASLADAR_DEVOLUCIONES(P_CTX);
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
    P_CTX.AMPARO := V_AMPARO_ORIGEN;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGEN;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-54', SQLCODE);
  END PRC_PERSISTIR_RETIRO_BASICO;

  /*
   * Llama ADMSISA.SUSPENSION_PAGOS_RETIRO. Un mensaje que empieza por ' Ad' es advertencia (aviso, el
   * retiro se mantiene, D-13); otro mensaje rechaza. Sin COMMIT interno.
   * RN-NEW-57.
   * Origen: SUSPENSION de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_SUSPENDER_PAGOS(P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(1000);
  BEGIN
    ADMSISA.SUSPENSION_PAGOS_RETIRO(P_CTX.RAMO, P_CTX.SOLICITUD, P_CTX.AMPARO, V_MENSAJE,
                                    P_CTX.MODULO, P_CTX.USUARIO);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 300);
      IF SUBSTR(V_MENSAJE, 1, 3) = C_PREFIJO_ADVERTENCIA THEN
        PRC_AGREGAR_AVISO(P_CTX, C_NTF_SUSPENSION_ADVERTENCIA, 'RN-NEW-57');
      ELSE
        PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-57');
        P_CTX.COMPLEMENTO := NULL;
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-57', SQLCODE);
  END PRC_SUSPENDER_PAGOS;

  /*
   * Cierre del retiro: si no queda fila en RSGOS_VGNTES suspende pagos; graba la novedad 02 en el
   * retiro del basico, en el parcial y en el total de un adicional (DA-25).
   * RN-NEW-56.
   * Origen: RETIRO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CERRAR_RETIRO(P_CTX IN OUT T_CONTEXTO) IS
    V_RIESGOS NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_RIESGOS FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = P_CTX.SOLICITUD;
    IF V_RIESGOS = 0 THEN
      PRC_SUSPENDER_PAGOS(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.NOVEDAD := C_NOV_RETIRO;
      PRC_GRABAR_NOVEDAD(P_CTX);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-56', SQLCODE);
  END PRC_CERRAR_RETIRO;

  /*
   * Retiro de la cuota de administracion: por cada amparo con concepto '02' vigente llama PRC_NOVEDADES
   * con novedad '04' y nuevo valor 0 (aumento a 0, D-15).
   * RN-NEW-60.
   * Origen: RETIRO_SEGURO_CUOTA de la forma (GLOBAL.NOVEDAD_RETIRO := '04').
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_RETIRAR_CUOTA_ADMIN(P_CTX IN OUT T_CONTEXTO) IS
    V_AMPARO_ORIGEN  VARCHAR2(2) := P_CTX.AMPARO;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_CONCEPTO       T_VALOR_CONCEPTO;
  BEGIN
    IF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      RETURN;
    END IF;
    IF P_CTX.JURIDICO = 1 THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SOLICITUD_SINIESTRADA, 'RN-NEW-60');
    END IF;
    PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX);
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    P_CTX.FECHA_NOVEDAD   := FUN_FECHA_CON_HORA_ACTUAL(P_CTX.FECHA_NOVEDAD);
    P_CTX.VALOR_NUEVO     := 0;
    V_CONCEPTO.CONCEPTO   := C_CNF_CONCEPTO_CUOTA;
    FOR R_VALOR IN (SELECT APR.APR_CDGO_AMPRO, RVL.RVL_VLOR
                      FROM AMPROS_PRDCTO APR
                     INNER JOIN RSGOS_VGNTES_AVLOR RVL
                        ON RVL.RVL_CDGO_AMPRO = APR.APR_CDGO_AMPRO
                     WHERE APR.APR_RAM_CDGO = P_CTX.RAMO
                       AND RVL.RVL_NMRO_ITEM = P_CTX.SOLICITUD AND RVL.RVL_NMRO_PLZA = P_CTX.POLIZA
                       AND RVL.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RVL.RVL_RAM_CDGO = P_CTX.RAMO
                       AND RVL.RVL_CNCPTO_VLOR = C_CNF_CONCEPTO_CUOTA
                     ORDER BY APR.APR_CDGO_AMPRO) LOOP
      P_CTX.AMPARO := R_VALOR.APR_CDGO_AMPRO;
      P_CTX.ENTRO := 0;
      P_CTX.VALOR_ANTERIOR := R_VALOR.RVL_VLOR;
      PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
    P_CTX.AMPARO := V_AMPARO_ORIGEN;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGEN;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-60', SQLCODE);
  END PRC_RETIRAR_CUOTA_ADMIN;

  /*
   * Borra NVDDES_CTA tipo '01' de la fecha e inserta el rastro con tipo '04'; ante DUP_VAL_ON_INDEX
   * actualiza buscando el tipo insertado '04' (DA-15).
   * RN-NEW-61.
   * Origen: RETIRO_SEGURO_CUOTA de la forma (Mantis 76421).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GUARDAR_RASTRO_CUOTA_RETIRO(P_CTX IN OUT T_CONTEXTO) IS
    V_FECHA DATE := TRUNC(P_CTX.FECHA_NOVEDAD);
  BEGIN
    DELETE FROM NVDDES_CTA
     WHERE NVC_CDGO_AMPRO = P_CTX.AMPARO AND NVC_NMRO_ITEM = P_CTX.SOLICITUD
       AND NVC_NMRO_PLZA = P_CTX.POLIZA AND NVC_CLSE_PLZA = P_CTX.CLASE_POLIZA
       AND NVC_RAM_CDGO = P_CTX.RAMO AND NVC_TPO_NVDAD = C_NOV_INGRESO
       AND NVC_FCHA_NVDAD = V_FECHA;
    BEGIN
      INSERT INTO NVDDES_CTA
        (NVC_CDGO_AMPRO, NVC_NMRO_ITEM, NVC_NMRO_PLZA, NVC_CLSE_PLZA, NVC_RAM_CDGO,
         NVC_TPO_NVDAD, NVC_FCHA_NVDAD, NVC_NMRO_CRTFCDO, NVC_USRIO, NVC_FCHA_ACTLZCION)
      VALUES
        (P_CTX.AMPARO, P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO,
         C_NOV_AUMENTO, V_FECHA, P_CTX.CERTIFICADO, P_CTX.USUARIO, SYSDATE);
    EXCEPTION
      WHEN DUP_VAL_ON_INDEX THEN
        UPDATE NVDDES_CTA
           SET NVC_FCHA_ACTLZCION = SYSDATE, NVC_USRIO = P_CTX.USUARIO
         WHERE NVC_CDGO_AMPRO = P_CTX.AMPARO AND NVC_NMRO_ITEM = P_CTX.SOLICITUD
           AND NVC_NMRO_PLZA = P_CTX.POLIZA AND NVC_CLSE_PLZA = P_CTX.CLASE_POLIZA
           AND NVC_RAM_CDGO = P_CTX.RAMO AND NVC_TPO_NVDAD = C_NOV_AUMENTO
           AND NVC_FCHA_NVDAD = V_FECHA AND NVC_NMRO_CRTFCDO = P_CTX.CERTIFICADO;
    END;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE IN (C_SQLCODE_CONEXION_PERDIDA, C_SQLCODE_CONEXION_TERMINADA,
                     C_SQLCODE_PAQUETE_DESCARTADO, C_SQLCODE_UNIDAD_NO_ENCONTR) THEN
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-61', SQLCODE);
      ELSE
        PRC_LOG('RN-NEW-61', SQLERRM);
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-61');
      END IF;
  END PRC_GUARDAR_RASTRO_CUOTA_RETIRO;

  /*
   * Aumento: por concepto llama PRC_NOVEDADES de aumento (fecha con hora); con amparo '01' y concepto
   * '01' llama PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP; audita si hubo rechazo no bloqueante.
   * Marca HAY_AUMENTO cuando algun valor cambio.
   * RN-NEW-66, RN-NEW-68.
   * Origen: AUMENTO_SEGURO de la forma (GD527-263).
   * @param P_ENTRADA Datos de entrada.
   * @param P_CTX     Contexto de la operacion (usa VALORES).
   */
  PROCEDURE PRC_AUMENTAR_VALORES(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE         PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_CONCEPTO       T_VALOR_CONCEPTO;
    V_MENSAJE        VARCHAR2(2000);
    V_REALIZADO      VARCHAR2(5);
  BEGIN
    P_CTX.ENTRO := 0;
    P_CTX.HAY_AUMENTO := FALSE;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    WHILE V_INDICE IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      IF NVL(V_CONCEPTO.VALOR_ACTUAL, 0) <> NVL(V_CONCEPTO.NUEVO_VALOR, 0) THEN
        P_CTX.HAY_AUMENTO := TRUE;
      END IF;
      P_CTX.FECHA_NOVEDAD  := FUN_FECHA_CON_HORA_ACTUAL(NVL(V_CONCEPTO.FECHA_NOVEDAD, P_CTX.FECHA_NOVEDAD));
      P_CTX.VALOR_ANTERIOR := V_CONCEPTO.VALOR_ACTUAL;
      P_CTX.VALOR_NUEVO    := V_CONCEPTO.NUEVO_VALOR;
      PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO
         AND V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CANON THEN
        PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(
          P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.SUCURSAL,
          P_CTX.COMPANIA, P_CTX.FECHA_NOVEDAD, P_CTX.AMPARO, V_CONCEPTO.CONCEPTO,
          P_CTX.VALOR_ANTERIOR, P_CTX.CERTIFICADO, P_CTX.VALOR_NUEVO, P_CTX.NOVEDAD_ENVIADA,
          P_CTX.ENTRO, P_CTX.MODULO, V_MENSAJE, P_CTX.USUARIO, P_CTX.TASA_ESPECIAL,
          P_CTX.BANDERA_NVD_2, TO_CHAR(P_CTX.PERIODO, C_FORMATO_PERIODO), NULL, NULL,
          P_CTX.BANDERA_NVD_3, V_REALIZADO);
        PRC_EVALUAR_MENSAJE_NOVEDADES(V_MENSAJE, 'RN-NEW-66', P_CTX);
      END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.RECHAZO IS NOT NULL AND P_CTX.ENTRO = 0 THEN
        PRC_AUDITAR_NOVEDAD(V_CONCEPTO, C_MOTIVO_LIMITE, P_CTX);
      END IF;
      P_CTX.ENTRO := 1;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-66', SQLCODE);
  END PRC_AUMENTAR_VALORES;

  /*
   * Modulo '3': por concepto ejecuta PR_CORREGIR_LIQUIDACION y actualiza AJSTES_SNSTROS (por fecha, ramo
   * y siniestro); si no actualiza fila inserta con ajustador = usuario y honorarios 0. Cualquier error se
   * informa como aumento no permitido desde indemnizaciones; el detalle va al log (D-21).
   * RN-NEW-67, RN-013.
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_CTX Contexto de la operacion (usa SINIESTRO y VALORES).
   */
  PROCEDURE PRC_AJUSTAR_SINIESTRO(P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE   PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_CONCEPTO T_VALOR_CONCEPTO;
    V_MENSAJE  VARCHAR2(2000);
    V_FECHA    DATE := TRUNC(P_CTX.PERIODO, 'MM');
  BEGIN
    IF P_CTX.MODULO <> C_CNF_MODULO_INDEMNIZACION THEN
      RETURN;
    END IF;
    WHILE V_INDICE IS NOT NULL LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      V_MENSAJE := NULL;
      ADMSISA.PR_CORREGIR_LIQUIDACION(P_CTX.SOLICITUD, P_CTX.RAMO, P_CTX.POLIZA, P_CTX.CLASE_POLIZA,
                                      P_CTX.AMPARO, V_CONCEPTO.CONCEPTO, V_CONCEPTO.NUEVO_VALOR,
                                      P_CTX.FECHA_NOVEDAD, P_CTX.USUARIO, V_MENSAJE);
      IF V_MENSAJE IS NOT NULL THEN
        PRC_LOG('RN-NEW-67', V_MENSAJE);
        PRC_SET_ERROR(P_CTX, C_ERR_AUMENTO_INDEMNIZACION, 'RN-NEW-67');
        RETURN;
      END IF;
      UPDATE AJSTES_SNSTROS
         SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - NVL(V_CONCEPTO.VALOR_ACTUAL, 0) + NVL(V_CONCEPTO.NUEVO_VALOR, 0)
       WHERE AJS_FCHA_AJSTE = V_FECHA AND AJS_RAM_CDGO = P_CTX.RAMO
         AND AJS_NMRO_SNSTRO = P_CTX.SINIESTRO;
      IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO AJSTES_SNSTROS
          (AJS_FCHA_AJSTE, AJS_CDGO_AJSTDOR, AJS_RAM_CDGO, AJS_NMRO_SNSTRO, AJS_VLOR_AJSTE,
           AJS_VLOR_HNRRIOS, AJS_USRIO, AJS_FCHA_MDFCCION)
        VALUES
          (V_FECHA, P_CTX.USUARIO, P_CTX.RAMO, P_CTX.SINIESTRO,
           NVL(V_CONCEPTO.NUEVO_VALOR, 0) - NVL(V_CONCEPTO.VALOR_ACTUAL, 0), 0, P_CTX.USUARIO, SYSDATE);
      END IF;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_LOG('RN-NEW-67', SQLERRM);
      PRC_SET_ERROR(P_CTX, C_ERR_AUMENTO_INDEMNIZACION, 'RN-NEW-67');
  END PRC_AJUSTAR_SINIESTRO;

  /*
   * Tras el aumento, si el valor asegurado vigente del hogar cambio frente al cargado agrega aviso.
   * RN-012.
   * Origen: AUMENTO_SEGURO de la forma (Por aumento en el canon se efectua aumento en el amparo de Hogar).
   * @param P_CTX Contexto de la operacion (usa VALOR_HOGAR y AMPARO_HOGAR).
   */
  PROCEDURE PRC_NOTIFICAR_AUMENTO_HOGAR(P_CTX IN OUT T_CONTEXTO) IS
    V_VALOR NUMBER := 0;
  BEGIN
    IF NVL(P_CTX.VALOR_HOGAR, 0) <= 0 OR P_CTX.AMPARO_HOGAR IS NULL THEN
      RETURN;
    END IF;
    BEGIN
      SELECT NVL(RVL_VLOR, 0) INTO V_VALOR
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_CDGO_AMPRO = P_CTX.AMPARO_HOGAR AND RVL_RAM_CDGO = P_CTX.RAMO
         AND RVL_NMRO_ITEM = P_CTX.SOLICITUD AND RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
         AND RVL_VLOR > 0;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        V_VALOR := 0;
    END;
    P_CTX.VALOR_HOGAR_NUEVO := V_VALOR;
    IF P_CTX.VALOR_HOGAR <> V_VALOR THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AUMENTO_HOGAR, 'RN-012');
    END IF;
  EXCEPTION
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_AMPARO_HOGAR, 'RN-012');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-012', SQLCODE);
  END PRC_NOTIFICAR_AUMENTO_HOGAR;

  /*
   * Cierre del aumento: con cambios avisa del hogar y graba la novedad 04; sin cambios avisa que no se
   * realiza el aumento (la operacion publica deshace segun P_CONFIRMAR).
   * RN-012.
   * Origen: AUMENTO_SEGURO de la forma (V_AUMENTO).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_CERRAR_AUMENTO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.HAY_AUMENTO THEN
      PRC_NOTIFICAR_AUMENTO_HOGAR(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        P_CTX.NOVEDAD := C_NOV_AUMENTO;
        PRC_GRABAR_NOVEDAD(P_CTX);
      END IF;
    ELSE
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AUMENTO_SIN_CAMBIOS, 'RN-012');
    END IF;
  END PRC_CERRAR_AUMENTO;

  /*
   * Cambio de inmueble con siniestro y canon que disminuye: ADMSISA.PR_CORREGIR_LIQUIDACION con el
   * concepto, el nuevo valor y la fecha del contexto. Un mensaje rechaza.
   * RN-010.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion (usa CONCEPTO, VALOR_NUEVO y FECHA_NOVEDAD).
   */
  PROCEDURE PRC_CORREGIR_LIQUIDACION_CANON(P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
  BEGIN
    ADMSISA.PR_CORREGIR_LIQUIDACION(P_CTX.SOLICITUD, P_CTX.RAMO, P_CTX.POLIZA, P_CTX.CLASE_POLIZA,
                                    P_CTX.AMPARO, P_CTX.CONCEPTO, P_CTX.VALOR_NUEVO,
                                    P_CTX.FECHA_NOVEDAD, P_CTX.USUARIO, V_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 300);
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-010');
      P_CTX.COMPLEMENTO := NULL;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-010', SQLCODE);
  END PRC_CORREGIR_LIQUIDACION_CANON;

  /*
   * Cambio de inmueble: por concepto con valor actual distinto del nuevo ejecuta PRC_NOVEDADES con novedad
   * de aumento (D-12); corrige la liquidacion si hay siniestro y el canon baja; audita 'Pasa el porcentaje
   * permitido' si se acepto el reestudio. Acumula el asegurado en VALOR_ASEGURADO.
   * RN-NEW-69, RN-011.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada (P_ACEPTA_REESTUDIO).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_PERSISTIR_VALORES_CAMBIO(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_INDICE         PLS_INTEGER := P_CTX.VALORES.FIRST;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_CONCEPTO       T_VALOR_CONCEPTO;
    V_ACTUAL         NUMBER;
    V_NUEVO          NUMBER;
  BEGIN
    P_CTX.ENTRO := 0;
    P_CTX.VALOR_ASEGURADO := 0;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_AUMENTO;
    WHILE V_INDICE IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      V_ACTUAL := NVL(V_CONCEPTO.VALOR_ACTUAL, 0);
      V_NUEVO  := NVL(V_CONCEPTO.NUEVO_VALOR, 0);
      P_CTX.VALOR_ASEGURADO := P_CTX.VALOR_ASEGURADO + V_NUEVO - V_ACTUAL;
      IF V_ACTUAL <> V_NUEVO THEN
        IF V_CONCEPTO.FECHA_NOVEDAD IS NOT NULL THEN
          P_CTX.FECHA_NOVEDAD := V_CONCEPTO.FECHA_NOVEDAD;
        END IF;
        P_CTX.CONCEPTO       := V_CONCEPTO.CONCEPTO;
        P_CTX.VALOR_ANTERIOR := V_ACTUAL;
        P_CTX.VALOR_NUEVO    := V_NUEVO;
        IF P_CTX.JURIDICO = 1 THEN
          IF V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CANON AND V_NUEVO < V_ACTUAL THEN
            PRC_CORREGIR_LIQUIDACION_CANON(P_CTX);
          END IF;
        ELSIF V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CANON
              AND V_NUEVO > V_ACTUAL + V_ACTUAL * C_CNF_PORC_AUMENTO_CANON / 100 THEN
          IF P_ENTRADA.P_ACEPTA_REESTUDIO = C_MARCA_SI THEN
            PRC_AUDITAR_NOVEDAD(V_CONCEPTO, C_MOTIVO_PORCENTAJE, P_CTX);
          ELSE
            PRC_SET_ERROR(P_CTX, C_ERR_CANON_REESTUDIO, 'RN-011');
          END IF;
        END IF;
        IF NOT FUN_HAY_ERROR(P_CTX) THEN
          PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        END IF;
        IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.RECHAZO IS NOT NULL AND P_CTX.ENTRO = 0 THEN
          PRC_AUDITAR_NOVEDAD(V_CONCEPTO, C_MOTIVO_LIMITE, P_CTX);
        END IF;
      END IF;
      P_CTX.ENTRO := 1;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-69', SQLCODE);
  END PRC_PERSISTIR_VALORES_CAMBIO;

  /*
   * Cambio de inmueble: siempre retira el anexo de hogar con PRC_NOVEDADES de retiro por cada concepto
   * vigente (GGM 26/08/2016). El rechazo de PRC_VALIDA_MANUAL ya se ignoro en la validacion.
   * RN-026-CI.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion (usa AMPARO_HOGAR).
   */
  PROCEDURE PRC_RETIRAR_ANEXO_HOGAR(P_CTX IN OUT T_CONTEXTO) IS
    V_AMPARO_ORIGEN  VARCHAR2(2) := P_CTX.AMPARO;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_CONCEPTO       T_VALOR_CONCEPTO;
  BEGIN
    IF P_CTX.AMPARO_HOGAR IS NULL THEN
      RETURN;
    END IF;
    P_CTX.AMPARO := P_CTX.AMPARO_HOGAR;
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    P_CTX.VALOR_NUEVO := 0;
    P_CTX.ENTRO := 0;
    FOR R_VALOR IN (SELECT RVL.RVL_CNCPTO_VLOR, RVL.RVL_VLOR
                      FROM RSGOS_VGNTES_AVLOR RVL
                     INNER JOIN VLRES_PRDCTO VPR
                        ON VPR.VPR_CDGO = RVL.RVL_CNCPTO_VLOR AND VPR.VPR_RAM_CDGO = P_CTX.RAMO
                     WHERE RVL.RVL_CDGO_AMPRO = P_CTX.AMPARO_HOGAR AND RVL.RVL_RAM_CDGO = P_CTX.RAMO
                       AND RVL.RVL_NMRO_ITEM = P_CTX.SOLICITUD AND RVL.RVL_NMRO_PLZA = P_CTX.POLIZA
                       AND RVL.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
                     ORDER BY RVL.RVL_CNCPTO_VLOR) LOOP
      V_CONCEPTO.CONCEPTO := R_VALOR.RVL_CNCPTO_VLOR;
      P_CTX.VALOR_ANTERIOR := R_VALOR.RVL_VLOR;
      PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
    P_CTX.AMPARO := V_AMPARO_ORIGEN;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGEN;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-026-CI', SQLCODE);
  END PRC_RETIRAR_ANEXO_HOGAR;

  /*
   * Cambio de inmueble: retira los adicionales del ramo (tipo 'A', sin tarificacion externa) por concepto
   * vigente con PRC_NOVEDADES de retiro. ENTRO permanece en 0 como en la forma.
   * RN-NEW-70.
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_RETIRAR_ADICIONALES_CAMBIO(P_CTX IN OUT T_CONTEXTO) IS
    V_AMPARO_ORIGEN  VARCHAR2(2) := P_CTX.AMPARO;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_CONCEPTO       T_VALOR_CONCEPTO;
  BEGIN
    P_CTX.NOVEDAD_ENVIADA := C_NOV_RETIRO;
    P_CTX.VALOR_NUEVO := 0;
    FOR R_AMPARO IN (SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO
                      WHERE APR_RAM_CDGO = P_CTX.RAMO AND APR_TPO_AMPRO = C_TIPO_AMPARO_ADICIONAL
                        AND NVL(APR_TRFCION_EXTRNA, C_BANDERA_N) = C_BANDERA_N
                      ORDER BY APR_CDGO_AMPRO) LOOP
      P_CTX.AMPARO := R_AMPARO.APR_CDGO_AMPRO;
      P_CTX.ENTRO := 0;
      FOR R_VALOR IN (SELECT RVL.RVL_CNCPTO_VLOR, RVL.RVL_VLOR
                        FROM RSGOS_VGNTES_AVLOR RVL
                       INNER JOIN VLRES_PRDCTO VPR
                          ON VPR.VPR_CDGO = RVL.RVL_CNCPTO_VLOR AND VPR.VPR_RAM_CDGO = P_CTX.RAMO
                       WHERE RVL.RVL_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO AND RVL.RVL_RAM_CDGO = P_CTX.RAMO
                         AND RVL.RVL_NMRO_ITEM = P_CTX.SOLICITUD AND RVL.RVL_NMRO_PLZA = P_CTX.POLIZA
                         AND RVL.RVL_CLSE_PLZA = P_CTX.CLASE_POLIZA
                       ORDER BY RVL.RVL_CNCPTO_VLOR) LOOP
        V_CONCEPTO.CONCEPTO := R_VALOR.RVL_CNCPTO_VLOR;
        P_CTX.VALOR_ANTERIOR := R_VALOR.RVL_VLOR;
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        EXIT WHEN FUN_HAY_ERROR(P_CTX);
      END LOOP;
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
    END LOOP;
    P_CTX.AMPARO := V_AMPARO_ORIGEN;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.AMPARO := V_AMPARO_ORIGEN;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-70', SQLCODE);
  END PRC_RETIRAR_ADICIONALES_CAMBIO;

  /*
   * Llama ADMSISA.INMUEBLE con la fecha con hora, la ciudad, la direccion, el telefono, el estrato y el
   * area. Novedad 07 (cambio de inmueble, con el asegurado acumulado) o 03 (modificacion, asegurado 0).
   * Un mensaje es rechazo de la rutina.
   * RN-NEW-71, RN-NEW-63.
   * Origen: CAMBIO_INMUEBLE y CAMBIO_DIRECCION de la forma.
   * @param P_ENTRADA Datos de entrada del inmueble.
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_REGISTRAR_INMUEBLE(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE   VARCHAR2(2000);
    V_FECHA     DATE := FUN_FECHA_CON_HORA_ACTUAL(P_CTX.FECHA_NOVEDAD);
    V_DIRECCION VARCHAR2(200) := NVL(P_CTX.DIRECCION_ESTANDAR, P_ENTRADA.P_DIRECCION);
    V_NOVEDAD   VARCHAR2(2) := CASE WHEN P_CTX.NOVEDAD = C_NOV_CAMBIO_INMUEBLE
                                    THEN C_NOV_CAMBIO_INMUEBLE ELSE C_NOV_MODIFICACION END;
    V_ASEGURADO NUMBER := CASE WHEN P_CTX.NOVEDAD = C_NOV_CAMBIO_INMUEBLE
                               THEN NVL(P_CTX.VALOR_ASEGURADO, 0) ELSE 0 END;
  BEGIN
    ADMSISA.INMUEBLE(P_CTX.SOLICITUD, V_FECHA, P_ENTRADA.P_CIUDAD, V_DIRECCION,
                     P_ENTRADA.P_TELEFONO, P_ENTRADA.P_ESTRATO, V_MENSAJE, P_CTX.USUARIO,
                     P_CTX.AMPARO, P_CTX.RAMO, P_CTX.POLIZA, P_CTX.CLASE_POLIZA, V_NOVEDAD,
                     V_ASEGURADO, P_ENTRADA.P_AREA);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 300);
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-71');
      P_CTX.COMPLEMENTO := NULL;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-71', SQLCODE);
  END PRC_REGISTRAR_INMUEBLE;

  /*
   * Llama PKG_OPERACION.PRC_DEV_PRIMAS. Un mensaje es transaccion abortada: la rutina ya hizo ROLLBACK
   * de la sesion (DA-20.3). Deja el valor de la devolucion en VALOR_NUEVO para grabar la novedad.
   * RN-NEW-88.
   * Origen: DEVOLUCION_PRIMAS de la forma.
   * @param P_ENTRADA Datos de entrada (valor y razon de la devolucion).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
    V_VALOR   NUMBER := P_ENTRADA.P_VALOR_DEVOLUCION;
    V_FECHA   DATE := NVL(P_CTX.FECHA_NOVEDAD, P_CTX.PERIODO);
  BEGIN
    P_CTX.VALOR_NUEVO := V_VALOR;
    PKG_OPERACION.PRC_DEV_PRIMAS(P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.SUCURSAL, P_CTX.COMPANIA,
                                 V_FECHA, P_CTX.CLASE_POLIZA, P_CTX.RAMO, V_VALOR, V_MENSAJE,
                                 P_CTX.USUARIO, C_NOV_DEVOLUCION, P_CTX.AMPARO, P_CTX.MODULO,
                                 P_ENTRADA.P_RAZON_DEVOLUCION, P_CTX.AMPARO_TARIFICACION_EXTERNA);
    PRC_EVALUAR_MENSAJE_NOVEDADES(V_MENSAJE, 'RN-NEW-88', P_CTX);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-88', SQLCODE);
  END PRC_DEVOLVER_PRIMAS_RUTINA;

  /*
   * Llama PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA con la poliza de la devolucion. Un mensaje es transaccion
   * abortada (DA-20.3). Deja el valor de la devolucion en VALOR_NUEVO para grabar la novedad.
   * RN-NEW-89.
   * Origen: DEVOLUCION_PRIMAS_POLIZA de la forma.
   * @param P_ENTRADA Datos de entrada (poliza, valor y razon de la devolucion).
   * @param P_CTX     Contexto de la operacion.
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
    V_VALOR   NUMBER := P_ENTRADA.P_VALOR_DEVOLUCION;
    V_FECHA   DATE := NVL(P_CTX.FECHA_NOVEDAD, P_CTX.PERIODO);
  BEGIN
    P_CTX.VALOR_NUEVO := V_VALOR;
    PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(P_ENTRADA.P_POLIZA_DEVOLUCION, P_CTX.SUCURSAL, P_CTX.COMPANIA,
                                        V_FECHA, P_CTX.CLASE_POLIZA, P_CTX.RAMO, V_VALOR, V_MENSAJE,
                                        P_CTX.USUARIO, C_NOV_DEVOLUCION, C_CNF_AMPARO_BASICO,
                                        P_CTX.MODULO, P_ENTRADA.P_RAZON_DEVOLUCION);
    PRC_EVALUAR_MENSAJE_NOVEDADES(V_MENSAJE, 'RN-NEW-89', P_CTX);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-89', SQLCODE);
  END PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA;

  /*
   * Ultima escritura del reingreso: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO, que hace COMMIT interno
   * si no hay mensaje (DA-20). Sin el mensaje de depuracion 'ENTRA INVOKE'.
   * RN-NEW-30.
   * Origen: HACER_COMMIT de la forma (reingreso).
   * @param P_CTX Contexto de la operacion (queda OPERACION_CONFIRMADA en TRUE si la rutina termina bien).
   */
  PROCEDURE PRC_INVOCAR_REINGRESO_SEGURO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(P_CTX.AMPARO, P_CTX.SOLICITUD, P_CTX.POLIZA,
                                               P_CTX.CLASE_POLIZA, P_CTX.RAMO, P_CTX.COMPANIA,
                                               P_CTX.SUCURSAL, P_CTX.DESTINO_INMUEBLE, P_CTX.CIUDAD,
                                               C_NOV_REINGRESO, P_CTX.MODULO, P_CTX.USUARIO,
                                               TO_CHAR(P_CTX.PERIODO, C_FORMATO_PERIODO));
    P_CTX.OPERACION_CONFIRMADA := TRUE;
  EXCEPTION
    WHEN OTHERS THEN
      IF SQLCODE BETWEEN -20999 AND -20000 THEN
        P_CTX.COMPLEMENTO := SUBSTR(SQLERRM, 1, 300);
        PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-30');
        P_CTX.COMPLEMENTO := NULL;
      ELSE
        PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-30', SQLCODE);
      END IF;
  END PRC_INVOCAR_REINGRESO_SEGURO;

  /*
   * Llama ADMSISA.ACTUALIZAR_TASA, que hace COMMIT o ROLLBACK interno (DA-20). Con mensaje, rechazo de la
   * rutina.
   * RN-NEW-17.
   * Origen: WHEN-BUTTON-PRESSED (TASAS.APLICAR) de la forma.
   * @param P_ENTRADA Datos de entrada (P_TASA).
   * @param P_CTX     Contexto de la operacion (queda OPERACION_CONFIRMADA en TRUE si no hay mensaje).
   */
  PROCEDURE PRC_INVOCAR_ACTUALIZAR_TASA(P_ENTRADA IN T_ENTRADA, P_CTX IN OUT T_CONTEXTO) IS
    V_MENSAJE VARCHAR2(2000);
  BEGIN
    ADMSISA.ACTUALIZAR_TASA(P_CTX.AMPARO, P_CTX.RAMO, P_CTX.SUCURSAL, P_CTX.COMPANIA,
                            P_ENTRADA.P_TASA, P_CTX.SOLICITUD, P_CTX.CLASE_POLIZA, P_CTX.POLIZA,
                            P_CTX.USUARIO, V_MENSAJE);
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 300);
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-17');
      P_CTX.COMPLEMENTO := NULL;
    ELSE
      P_CTX.OPERACION_CONFIRMADA := TRUE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-17', SQLCODE);
  END PRC_INVOCAR_ACTUALIZAR_TASA;

  /*
   * Cesion: con exactamente un contrato actualiza RVC_NMRO_PLZA y DDS_NMRO_PLZA a la poliza destino;
   * con mas de uno rechaza; con cero no hace nada.
   * RN-NEW-74.
   * Origen: CESION_CONTRATO de la forma (Mantis 52546).
   * @param P_CTX Contexto de la operacion (usa POLIZA_DESTINO).
   */
  PROCEDURE PRC_ACTUALIZAR_CONTRATOS_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_CONTRATOS  NUMBER;
    V_DOCUMENTOS NUMBER;
  BEGIN
    SELECT COUNT(*) INTO V_CONTRATOS FROM RSGOS_VGNTES_CNTRTOS WHERE RVC_NMRO_ITEM = P_CTX.SOLICITUD;
    SELECT COUNT(*) INTO V_DOCUMENTOS FROM DTLLE_DCMNTOS_SNSTRO WHERE DDS_NMRO_ITEM = P_CTX.SOLICITUD;
    IF V_CONTRATOS > 1 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, 'RN-NEW-74');
    ELSIF V_CONTRATOS = 1 THEN
      UPDATE RSGOS_VGNTES_CNTRTOS SET RVC_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       WHERE RVC_NMRO_ITEM = P_CTX.SOLICITUD;
      IF V_DOCUMENTOS > 0 THEN
        UPDATE DTLLE_DCMNTOS_SNSTRO SET DDS_NMRO_PLZA = P_CTX.POLIZA_DESTINO
         WHERE DDS_NMRO_ITEM = P_CTX.SOLICITUD;
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-74', SQLCODE);
  END PRC_ACTUALIZAR_CONTRATOS_CESION;

  /*
   * Cesion: lee los ultimos limites de indemnizacion ('I') y cobertura ('C') de HIST_LIMITES_COB_INDEM
   * (0 si no hay) y los inserta con la poliza destino.
   * RN-NEW-75.
   * Origen: CESION_CONTRATO de la forma (GD-514).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_COPIAR_LIMITES_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_TIPO   VARCHAR2(1);
    V_LIMITE NUMBER;
  BEGIN
    FOR V_ORDEN IN 1 .. 2 LOOP
      V_TIPO := CASE V_ORDEN WHEN 1 THEN C_LIMITE_INDEMNIZACION ELSE C_LIMITE_COBERTURA END;
      BEGIN
        SELECT HST_LIMITE_MESES INTO V_LIMITE
          FROM (SELECT HST_LIMITE_MESES FROM HIST_LIMITES_COB_INDEM
                 WHERE HST_SOLICITUD = P_CTX.SOLICITUD AND HST_TIPO_LIMITE = V_TIPO
                 ORDER BY HST_FCHA_ACT DESC)
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          V_LIMITE := 0;
      END;
      INSERT INTO HIST_LIMITES_COB_INDEM
        (HST_SOLICITUD, HST_NMRO_PLZA, HST_TIPO_LIMITE, HST_LIMITE_MESES, HST_FCHA_ACT)
      VALUES
        (P_CTX.SOLICITUD, P_CTX.POLIZA_DESTINO, V_TIPO, V_LIMITE, SYSDATE);
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-75', SQLCODE);
  END PRC_COPIAR_LIMITES_CESION;

  /*
   * Cesion de solicitud siniestrada: por cada deuda en estado '01' o '03' registra la auditoria con
   * INSERTAR_REGISTRO, calcula el nuevo estado de pago y actualiza SNA_NMRO_PLZA y DAR_NMRO_PLZA.
   * Deja SINIESTRO, ESTADO_SINIESTRO y ESTADO_PAGO (nuevo) del ultimo siniestro en el contexto.
   * RN-NEW-76.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ACTUALIZAR_DEUDAS_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_ESTADO_PAGO     VARCHAR2(2);
    V_ESTADO_SINIESTRO VARCHAR2(2);
    V_SINIESTRO       NUMBER;
  BEGIN
    IF P_CTX.JURIDICO <> 1 THEN
      RETURN;
    END IF;
    FOR R_DEUDA IN (SELECT DVA_FCHA_MRA FROM DDAS_VGNTES_ARRNDMNTOS
                     WHERE DVA_NMRO_SLCTUD = P_CTX.SOLICITUD
                       AND DVA_ESTDO IN (C_DEUDA_ESTADO_1, C_DEUDA_ESTADO_2)) LOOP
      ADMSISA.INSERTAR_REGISTRO(P_CTX.SOLICITUD, R_DEUDA.DVA_FCHA_MRA, P_CTX.POLIZA_DESTINO,
                                P_CTX.POLIZA);
      SELECT SNA_ESTDO_PGO, SNA_ESTDO_SNSTRO, SNA_NMRO_SNSTRO
        INTO V_ESTADO_PAGO, V_ESTADO_SINIESTRO, V_SINIESTRO
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_FCHA_SNSTRO = R_DEUDA.DVA_FCHA_MRA;
      P_CTX.SINIESTRO := V_SINIESTRO;
      P_CTX.ESTADO_SINIESTRO := V_ESTADO_SINIESTRO;
      P_CTX.ESTADO_PAGO := FUN_NUEVO_ESTADO_PAGO(V_ESTADO_SINIESTRO, V_ESTADO_PAGO);
      UPDATE AVSOS_SNSTROS SET SNA_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_FCHA_SNSTRO = R_DEUDA.DVA_FCHA_MRA;
      UPDATE DDAS_ARRNDTRIOS SET DAR_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       WHERE DAR_NMRO_SLCTUD = P_CTX.SOLICITUD AND DAR_FCHA_MRA = R_DEUDA.DVA_FCHA_MRA;
    END LOOP;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_NO_ENCONTRADO, 'RN-NEW-76');
    WHEN TOO_MANY_ROWS THEN
      PRC_SET_ERROR(P_CTX, C_ERR_REGISTROS_DUPLICADOS, 'RN-NEW-76');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-76', SQLCODE);
  END PRC_ACTUALIZAR_DEUDAS_CESION;

  /*
   * Levanta la suspension '21' del siniestro (SSN_FCHA_LVNTE_SSPNSION = SYSDATE) en su ultima actualizacion.
   * RN-NEW-76.
   * Origen: CESION_CONTRATO de la forma (Mantis 11699).
   * @param P_CTX Contexto de la operacion (usa SINIESTRO).
   */
  PROCEDURE PRC_LEVANTAR_SUSPENSION_CESION(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    UPDATE SSPNSNES_SNSTROS SSN
       SET SSN.SSN_FCHA_LVNTE_SSPNSION = SYSDATE
     WHERE SSN.SSN_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND SSN.SSN_CDGO_SSPNSION = C_CNF_SUSPENSION_RETIRO
       AND SSN.SSN_FCHA_ACTLZCION = (SELECT MAX(SS.SSN_FCHA_ACTLZCION)
                                       FROM SSPNSNES_SNSTROS SS
                                      WHERE SS.SSN_NMRO_SNSTRO = SSN.SSN_NMRO_SNSTRO
                                        AND SS.SSN_CDGO_SSPNSION = SSN.SSN_CDGO_SSPNSION);
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-76', SQLCODE);
  END PRC_LEVANTAR_SUSPENSION_CESION;

  /*
   * Con otra suspension no levantada deja SNA_ESTDO_PGO = '02' y avisa que no se activan los pagos.
   * RN-NEW-77.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa EXISTE_OTRA_SUSPENSION y SINIESTRO).
   */
  PROCEDURE PRC_PAUSAR_PAGO_SUSPENDIDO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF NOT P_CTX.EXISTE_OTRA_SUSPENSION THEN
      RETURN;
    END IF;
    UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = C_PAGO_SUSPENDIDO
     WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_NMRO_SNSTRO = P_CTX.SINIESTRO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_NO_ENCONTRADO, 'RN-NEW-77');
    ELSE
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_SUSPENDIDO_OTRA_CAUSAL, 'RN-NEW-77');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-77', SQLCODE);
  END PRC_PAUSAR_PAGO_SUSPENDIDO;

  /*
   * Reimplementa PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO ('Se genera liquidacion por cesion de contrato
   * para reactivar el pago').
   * RN-NEW-78.
   * Origen: PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO citado en CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa FECHA_DESDE_LIQUIDACION y FECHA_HASTA_LIQUIDACION).
   */
  PROCEDURE PRC_ORDEN_PAGO(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    -- PENDIENTE: el codigo de PK_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO no esta en el brief ni en las fuentes
    -- de la forma, y el objeto no existe en la base. Hasta tener sus sentencias la generacion de la
    -- liquidacion se rechaza para no omitirla en silencio.
    PRC_LOG('RN-NEW-78', 'PRC_ORDEN_PAGO sin implementar, siniestro ' || P_CTX.SINIESTRO);
    PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_NO_DISPONIBLE, 'RN-NEW-78');
  END PRC_ORDEN_PAGO;

  /*
   * Con el rango de liquidacion calculado genera la liquidacion con PRC_ORDEN_PAGO y deja
   * SNA_ESTDO_PGO = '01'; sin rango deja el estado de pago calculado (ESTADO_PAGO).
   * RN-NEW-78.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_GENERAR_LIQUIDACION_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_GENERA BOOLEAN := P_CTX.FECHA_DESDE_LIQUIDACION IS NOT NULL
                        AND P_CTX.FECHA_HASTA_LIQUIDACION IS NOT NULL
                        AND P_CTX.FECHA_DESDE_LIQUIDACION <= P_CTX.FECHA_HASTA_LIQUIDACION;
    V_ESTADO  VARCHAR2(2) := P_CTX.ESTADO_PAGO;
  BEGIN
    IF V_GENERA THEN
      PRC_ORDEN_PAGO(P_CTX);
      IF FUN_HAY_ERROR(P_CTX) THEN
        RETURN;
      END IF;
      V_ESTADO := C_PAGO_VIGENTE;
    END IF;
    UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = V_ESTADO
     WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_NMRO_SNSTRO = P_CTX.SINIESTRO;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-78', SQLCODE);
  END PRC_GENERAR_LIQUIDACION_CESION;

  /*
   * Reactiva las liquidaciones de '02' a '01' con LQT_FCHA_MDFCCION mayor o igual a la fecha de suspension.
   * RN-NEW-78.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa FECHA_ULTIMA_SUSPENSION y SINIESTRO).
   */
  PROCEDURE PRC_REACTIVAR_LIQUIDACIONES(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION = C_LIQUIDACION_VIGENTE
     WHERE LQT_NMRO_SLCTUD = P_CTX.SOLICITUD AND LQT_NMRO_SNSTRO = P_CTX.SINIESTRO
       AND LQT_ESTDO_LQDCION = C_LIQUIDACION_SUSPENDIDA
       AND LQT_FCHA_MDFCCION >= P_CTX.FECHA_ULTIMA_SUSPENSION;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-78', SQLCODE);
  END PRC_REACTIVAR_LIQUIDACIONES;

  /*
   * Actualiza LIR_NMRO_PLZA a la poliza destino en LMTES_IND_RSGOS por la fecha de mora del siniestro.
   * Sin limite o con limite 0 rechaza.
   * RN-NEW-79.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa SINIESTRO y POLIZA_DESTINO).
   */
  PROCEDURE PRC_ACTUALIZAR_LIMITE_POLIZA(P_CTX IN OUT T_CONTEXTO) IS
    V_LIMITE NUMBER;
    V_FECHA_MORA DATE;
  BEGIN
    SELECT SNA_FCHA_SNSTRO INTO V_FECHA_MORA FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_NMRO_SNSTRO = P_CTX.SINIESTRO;
    SELECT LIR_LMTE_INDMNZCION INTO V_LIMITE FROM LMTES_IND_RSGOS
     WHERE LIR_NMRO_ITEM = P_CTX.SOLICITUD AND LIR_FCHA_MRA = V_FECHA_MORA;
    IF NVL(V_LIMITE, 0) = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_LIMITE_PAGOS_NO_EXISTE, 'RN-NEW-79');
      RETURN;
    END IF;
    UPDATE LMTES_IND_RSGOS SET LIR_NMRO_PLZA = P_CTX.POLIZA_DESTINO
     WHERE LIR_NMRO_ITEM = P_CTX.SOLICITUD AND LIR_FCHA_MRA = V_FECHA_MORA;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_LIMITE_PAGOS_NO_EXISTE, 'RN-NEW-79');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-79', SQLCODE);
  END PRC_ACTUALIZAR_LIMITE_POLIZA;

  /*
   * Si VERIFICAR_FACTURA_N devuelve 'S' llama BORRAR_LIQUIDACION_NEG para que la factura negativa no se
   * cobre a la poliza nueva.
   * RN-NEW-79.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa SINIESTRO y POLIZA_DESTINO).
   */
  PROCEDURE PRC_ELIMINAR_FACTURA_NEGATIVA(P_CTX IN OUT T_CONTEXTO) IS
    V_TIENE      VARCHAR2(1);
    V_FECHA_MORA DATE;
  BEGIN
    SELECT SNA_FCHA_SNSTRO INTO V_FECHA_MORA FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM = P_CTX.SOLICITUD AND SNA_NMRO_SNSTRO = P_CTX.SINIESTRO;
    ADMSISA.VERIFICAR_FACTURA_N(P_CTX.SOLICITUD, V_FECHA_MORA, P_CTX.POLIZA_DESTINO,
                                P_CTX.CLASE_POLIZA, P_CTX.RAMO, V_TIENE);
    IF V_TIENE = C_MARCA_SI THEN
      ADMSISA.BORRAR_LIQUIDACION_NEG(P_CTX.SOLICITUD, V_FECHA_MORA);
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      PRC_SET_ERROR(P_CTX, C_ERR_SINIESTRO_NO_ENCONTRADO, 'RN-NEW-79');
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-79', SQLCODE);
  END PRC_ELIMINAR_FACTURA_NEGATIVA;

  /*
   * CESION_CON: obtiene el IVA y la tarifa del amparo, llama PKG_OPERACION.PRC_LIQUIDACION y
   * PRC_CALCULAR_RETROACTIVIDAD con la fecha de retiro y deja RETRO_NETA y RETRO_NETA_ANT en el contexto
   * (los totales y el IVA quedan en variables privadas para PRC_REGISTRAR_RETROACTIVIDAD_CESION).
   * RN-NEW-81.
   * Origen: CESION_CON de la forma.
   * @param P_CONCEPTO Concepto con el nuevo valor.
   * @param P_CTX      Contexto de la operacion (usa FECHA_RETIRO, POLIZA_DESTINO y PERIODO).
   */
  PROCEDURE PRC_CALCULAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                               P_CTX      IN OUT T_CONTEXTO) IS
    V_IVA        NUMBER := P_CTX.IVA_VIGENTE;
    V_TASA       NUMBER;
    V_TIPO_TASA  VARCHAR2(2);
    V_DESCUENTO  NUMBER;
    V_CUOTAS     NUMBER;
    V_FECHA      DATE := P_CTX.FECHA_RETIRO;
    V_PERIODO    VARCHAR2(6) := TO_CHAR(P_CTX.PERIODO, C_FORMATO_PERIODO);
    V_VALOR      NUMBER := P_CONCEPTO.NUEVO_VALOR;
    V_MENSAJE    VARCHAR2(200);
    V_PRIMA_NETA NUMBER(18, 2) := 0;      V_PRIMA_NETA_ANT NUMBER(18, 2) := 0;
    V_PRIMA_TOTAL NUMBER(18, 2) := 0;     V_PRIMA_TOTAL_ANT NUMBER(18, 2) := 0;
    V_PRIMA_ANUAL NUMBER(18, 2) := 0;     V_PRIMA_ANUAL_ANT NUMBER(18, 2) := 0;
    V_IVA_PRIMA NUMBER(18, 2) := 0;       V_IVA_PRIMA_ANT NUMBER(18, 2) := 0;
    V_DESCUENTO_VALOR NUMBER(18, 2) := 0; V_DESCUENTO_VALOR_ANT NUMBER(18, 2) := 0;
    V_RETRO_NETA NUMBER(18, 2) := 0;      V_RETRO_NETA_ANT NUMBER(18, 2) := 0;
    V_RETRO_ANUAL NUMBER(18, 2) := 0;     V_RETRO_ANUAL_ANT NUMBER(18, 2) := 0;
    V_RETRO_TOTAL NUMBER(18, 2) := 0;     V_RETRO_TOTAL_ANT NUMBER(18, 2) := 0;
    V_IVA_RETRO NUMBER(18, 2) := 0;       V_IVA_RETRO_ANT NUMBER(18, 2) := 0;
  BEGIN
    IF V_FECHA IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_RETIRO_NO_REGISTRADO, 'RN-NEW-81');
      RETURN;
    END IF;
    IF V_IVA IS NULL THEN
      BEGIN
        SELECT PAR_VLOR2 INTO V_IVA FROM PRMTROS
         WHERE PAR_CDGO = C_CNF_PARAM_IVA_CODIGO AND PAR_MDLO = C_CNF_PARAM_IVA_MODULO
           AND PAR_VLOR1 = C_CNF_PARAM_IVA_VALOR1
           AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION) FROM PRMTROS
                                     WHERE PAR_VLOR1 = C_CNF_PARAM_IVA_VALOR1
                                       AND PAR_MDLO = C_CNF_PARAM_IVA_MODULO
                                       AND PAR_CDGO = C_CNF_PARAM_IVA_CODIGO);
      EXCEPTION
        WHEN NO_DATA_FOUND OR TOO_MANY_ROWS THEN
          PRC_SET_ERROR(P_CTX, C_ERR_IVA_NO_ENCONTRADO, 'RN-NEW-81');
          RETURN;
      END;
    END IF;
    BEGIN
      SELECT TAP_TSA_BSCA, TAP_TPO_TSA, TAP_DSCNTO_TMDOR, TAP_NMRO_CUOTAS
        INTO V_TASA, V_TIPO_TASA, V_DESCUENTO, V_CUOTAS
        FROM (SELECT TAP_TSA_BSCA, TAP_TPO_TSA, TAP_DSCNTO_TMDOR, TAP_NMRO_CUOTAS
                FROM TRFA_AMPROS_PRDCTO
               WHERE TAP_CDGO_AMPRO = P_CTX.AMPARO AND TAP_RAM_CDGO = P_CTX.RAMO
                 AND TAP_SUC_CDGO = P_CTX.SUCURSAL AND TAP_CIA_CDGO = P_CTX.COMPANIA
                 AND TAP_TPO_PLZA = C_CNF_TIPO_POLIZA_COLECTIVA)
       WHERE ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        PRC_SET_ERROR(P_CTX, C_ERR_TASA_AMPARO_NO_ENCONTRADA, 'RN-NEW-81');
        RETURN;
    END;
    PKG_OPERACION.PRC_LIQUIDACION(P_CTX.SOLICITUD, P_CTX.RAMO, P_CTX.POLIZA_DESTINO, V_FECHA,
                                  P_CTX.CLASE_POLIZA, P_CTX.AMPARO, P_CONCEPTO.CONCEPTO, 0, V_VALOR,
                                  V_IVA, V_PERIODO, P_CTX.USUARIO, V_PRIMA_NETA_ANT, V_PRIMA_NETA,
                                  V_PRIMA_TOTAL_ANT, V_PRIMA_TOTAL, V_PRIMA_ANUAL_ANT, V_PRIMA_ANUAL,
                                  V_IVA_PRIMA_ANT, V_IVA_PRIMA, V_DESCUENTO, V_CUOTAS, V_MENSAJE,
                                  V_TASA, V_TIPO_TASA, NULL, NULL, P_CTX.SUCURSAL, P_CTX.COMPANIA,
                                  P_CTX.NOVEDAD);
    IF V_MENSAJE IS NULL THEN
      PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD(V_FECHA, V_PERIODO, V_PRIMA_NETA, V_PRIMA_ANUAL,
                                                V_PRIMA_TOTAL, V_IVA_PRIMA, V_PRIMA_NETA_ANT,
                                                V_PRIMA_ANUAL_ANT, V_PRIMA_TOTAL_ANT, V_IVA_PRIMA_ANT,
                                                V_DESCUENTO_VALOR, V_DESCUENTO_VALOR_ANT, V_RETRO_NETA,
                                                V_RETRO_ANUAL, V_RETRO_TOTAL, V_IVA_RETRO,
                                                V_RETRO_NETA_ANT, V_RETRO_ANUAL_ANT, V_RETRO_TOTAL_ANT,
                                                V_IVA_RETRO_ANT, P_CTX.MODULO, C_BANDERA_NO,
                                                V_TIPO_TASA, V_MENSAJE);
    END IF;
    IF V_MENSAJE IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJE, 1, 300);
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-81');
      P_CTX.COMPLEMENTO := NULL;
      RETURN;
    END IF;
    P_CTX.RETRO_NETA := V_RETRO_NETA;
    P_CTX.RETRO_NETA_ANT := V_RETRO_NETA_ANT;
    G_RETRO_TOTAL := V_RETRO_TOTAL;
    G_RETRO_TOTAL_ANT := V_RETRO_TOTAL_ANT;
    G_IVA_RETRO := V_IVA_RETRO;
    G_IVA_RETRO_ANT := V_IVA_RETRO_ANT;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-81', SQLCODE);
  END PRC_CALCULAR_RETROACTIVIDAD_CESION;

  /*
   * Registra la novedad de cesion: UPDATE de RSGOS_VGNTES_NVDDES sumando RETRO_NETA (tipo cesion, fecha de
   * retiro, modificacion 01/periodo 05:01:00); si no actualiza fila, INSERT.
   * RN-NEW-82.
   * Origen: CESION_CON de la forma.
   * @param P_CONCEPTO Concepto procesado.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_REGISTRAR_NOVEDAD_CESION_VALOR(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                               P_CTX      IN OUT T_CONTEXTO) IS
    V_MODIFICACION DATE := TO_DATE(TO_CHAR(TRUNC(P_CTX.PERIODO, 'MM'), C_FORMATO_FECHA) || ' '
                                   || C_CNF_HORA_NOVEDAD_CESION, C_FORMATO_FECHA_HORA);
  BEGIN
    UPDATE RSGOS_VGNTES_NVDDES
       SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + NVL(P_CTX.RETRO_NETA, 0),
           RIVN_FCHA_MDFCCION = V_MODIFICACION, RIVN_USRIO = P_CTX.USUARIO
     WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD AND RIVN_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RIVN_RAM_CDGO = P_CTX.RAMO
       AND RIVN_CDGO_AMPRO = P_CTX.AMPARO AND RIVN_TPO_NVDAD = P_CTX.NOVEDAD
       AND RIVN_FCHA_NVDAD = P_CTX.FECHA_RETIRO;
    IF SQL%ROWCOUNT = 0 THEN
      INSERT INTO RSGOS_VGNTES_NVDDES
        (RIVN_FCHA_NVDAD, RIVN_CDGO_AMPRO, RIVN_RAM_CDGO, RIVN_NMRO_ITEM, RIVN_NMRO_PLZA,
         RIVN_CLSE_PLZA, RIVN_TPO_NVDAD, RIVN_VLOR_DFRNCIA, RIVN_FCHA_MDFCCION, RIVN_USRIO)
      VALUES
        (P_CTX.FECHA_RETIRO, P_CTX.AMPARO, P_CTX.RAMO, P_CTX.SOLICITUD, P_CTX.POLIZA_DESTINO,
         P_CTX.CLASE_POLIZA, P_CTX.NOVEDAD, NVL(P_CTX.RETRO_NETA, 0), V_MODIFICACION, P_CTX.USUARIO);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-82', SQLCODE);
  END PRC_REGISTRAR_NOVEDAD_CESION_VALOR;

  /*
   * Registra la retroactividad tipo '12' (01/periodo 02:01:00) por RETRO_NETA menos RETRO_NETA_ANT (omite
   * RETRO_NETA = 0 con concepto '01') y actualiza CRTFCDOS (prima neta, total e IVA).
   * RN-NEW-82.
   * Origen: CESION_CON de la forma.
   * @param P_CONCEPTO Concepto procesado.
   * @param P_CTX      Contexto de la operacion.
   */
  PROCEDURE PRC_REGISTRAR_RETROACTIVIDAD_CESION(P_CONCEPTO IN T_VALOR_CONCEPTO,
                                                P_CTX      IN OUT T_CONTEXTO) IS
    V_FECHA      DATE := TO_DATE(TO_CHAR(TRUNC(P_CTX.PERIODO, 'MM'), C_FORMATO_FECHA) || ' '
                                 || C_CNF_HORA_RETROACTIVIDAD, C_FORMATO_FECHA_HORA);
    V_NETA       NUMBER := NVL(P_CTX.RETRO_NETA, 0);
    V_NETA_ANT   NUMBER := NVL(P_CTX.RETRO_NETA_ANT, 0);
  BEGIN
    IF NOT (V_NETA = 0 AND P_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CANON) THEN
      UPDATE RSGOS_VGNTES_NVDDES
         SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA - V_NETA_ANT + V_NETA,
             RIVN_FCHA_MDFCCION = V_FECHA
       WHERE RIVN_NMRO_ITEM = P_CTX.SOLICITUD AND RIVN_NMRO_PLZA = P_CTX.POLIZA_DESTINO
         AND RIVN_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RIVN_RAM_CDGO = P_CTX.RAMO
         AND RIVN_CDGO_AMPRO = P_CTX.AMPARO AND RIVN_TPO_NVDAD = C_CNF_TIPO_NVD_RETRO
         AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(V_FECHA);
      IF SQL%ROWCOUNT = 0 THEN
        INSERT INTO RSGOS_VGNTES_NVDDES
          (RIVN_FCHA_NVDAD, RIVN_CDGO_AMPRO, RIVN_RAM_CDGO, RIVN_NMRO_ITEM, RIVN_NMRO_PLZA,
           RIVN_CLSE_PLZA, RIVN_TPO_NVDAD, RIVN_VLOR_DFRNCIA, RIVN_FCHA_MDFCCION, RIVN_USRIO)
        VALUES
          (V_FECHA, P_CTX.AMPARO, P_CTX.RAMO, P_CTX.SOLICITUD, P_CTX.POLIZA_DESTINO,
           P_CTX.CLASE_POLIZA, C_CNF_TIPO_NVD_RETRO, V_NETA - V_NETA_ANT, V_FECHA, P_CTX.USUARIO);
      END IF;
    END IF;
    UPDATE CRTFCDOS
       SET CER_VLOR_PRMA_NTA  = CER_VLOR_PRMA_NTA - V_NETA_ANT + V_NETA,
           CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - NVL(G_RETRO_TOTAL_ANT, 0) + NVL(G_RETRO_TOTAL, 0),
           CER_VLOR_IVA       = CER_VLOR_IVA - NVL(G_IVA_RETRO_ANT, 0) + NVL(G_IVA_RETRO, 0)
     WHERE CER_NMRO_CRTFCDO = P_CTX.CERTIFICADO AND CER_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       AND CER_CLSE_PLZA = P_CTX.CLASE_POLIZA AND CER_RAM_CDGO = P_CTX.RAMO;
    IF SQL%ROWCOUNT = 0 THEN
      PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-NEW-82');
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-82', SQLCODE);
  END PRC_REGISTRAR_RETROACTIVIDAD_CESION;

  /*
   * Ingreso del basico en la poliza destino: fecha de ingreso del riesgo con hora fija 01:09:00; prepara el
   * certificado del periodo con ADMSISA.CERTIFICADOS; por concepto PRC_NOVEDADES de ingreso (tasa especial
   * 'SI', valor anterior 0), calculo de retroactividad y registro de la novedad de cesion.
   * RN-NEW-80.
   * Origen: CESION_CONTRATO de la forma.
   * @param P_CTX Contexto de la operacion (usa VALORES, POLIZA_DESTINO y PERIODO).
   */
  PROCEDURE PRC_INGRESAR_BASICO_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_POLIZA_ORIGEN  NUMBER := P_CTX.POLIZA;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_INDICE         PLS_INTEGER;
    V_CONCEPTO       T_VALOR_CONCEPTO;
    V_FECHA_INGRESO  DATE;
    V_PRIMER_DIA     DATE := TRUNC(P_CTX.PERIODO, 'MM');
    V_ULTIMO_DIA     DATE := LAST_DAY(P_CTX.PERIODO);
    V_DIAS_MES       NUMBER(3) := TO_NUMBER(TO_CHAR(LAST_DAY(P_CTX.PERIODO), 'DD'));
    V_CERTIFICADO    NUMBER;
    V_MENSAJES       VARCHAR2(100);
  BEGIN
    BEGIN
      V_FECHA_INGRESO := ADMSISA.FECHA_INGRESO_SEG(P_CTX.SOLICITUD, P_CTX.POLIZA, P_CTX.CLASE_POLIZA,
                                                   P_CTX.RAMO, C_CNF_AMPARO_BASICO);
    EXCEPTION
      WHEN OTHERS THEN
        PRC_LOG('RN-NEW-80', SQLERRM);
        V_FECHA_INGRESO := NULL;
    END;
    IF V_FECHA_INGRESO IS NULL THEN
      PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA, 'RN-NEW-80');
      RETURN;
    END IF;
    P_CTX.FECHA_INGRESO_RIESGO := V_FECHA_INGRESO;
    ADMSISA.CERTIFICADOS(P_CTX.POLIZA_DESTINO, P_CTX.RAMO, P_CTX.CLASE_POLIZA, V_CERTIFICADO,
                         V_DIAS_MES, V_PRIMER_DIA, V_ULTIMO_DIA, V_MENSAJES, P_CTX.USUARIO);
    IF V_MENSAJES IS NOT NULL THEN
      P_CTX.COMPLEMENTO := SUBSTR(V_MENSAJES, 1, 100);
      PRC_SET_ERROR(P_CTX, C_ERR_RUTINA_RECHAZA, 'RN-NEW-80');
      P_CTX.COMPLEMENTO := NULL;
      RETURN;
    END IF;
    P_CTX.CERTIFICADO := V_CERTIFICADO;
    P_CTX.FECHA_NOVEDAD := TO_DATE(TO_CHAR(V_FECHA_INGRESO, C_FORMATO_FECHA) || ' '
                                   || C_CNF_HORA_INGRESO_CESION, C_FORMATO_FECHA_HORA);
    P_CTX.ENTRO := 0;
    V_INDICE := P_CTX.VALORES.FIRST;
    WHILE V_INDICE IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO := P_CTX.VALORES(V_INDICE);
      P_CTX.POLIZA := P_CTX.POLIZA_DESTINO;
      P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
      P_CTX.TASA_ESPECIAL := C_BANDERA_SI;
      P_CTX.VALOR_ANTERIOR := 0;
      P_CTX.VALOR_NUEVO := V_CONCEPTO.NUEVO_VALOR;
      PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
      P_CTX.POLIZA := V_POLIZA_ORIGEN;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_CALCULAR_RETROACTIVIDAD_CESION(V_CONCEPTO, P_CTX);
      END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_REGISTRAR_NOVEDAD_CESION_VALOR(V_CONCEPTO, P_CTX);
      END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN
        PRC_REGISTRAR_RETROACTIVIDAD_CESION(V_CONCEPTO, P_CTX);
      END IF;
      P_CTX.ENTRO := 1;
      V_INDICE := P_CTX.VALORES.NEXT(V_INDICE);
    END LOOP;
    P_CTX.TASA_ESPECIAL := C_BANDERA_NO;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.POLIZA := V_POLIZA_ORIGEN;
      P_CTX.TASA_ESPECIAL := C_BANDERA_NO;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-80', SQLCODE);
  END PRC_INGRESAR_BASICO_CESION;

  /*
   * Copia a la poliza destino las cuotas (tipo '11') de la poliza actual cuyo mes de cuota o de modificacion
   * es mayor o igual al periodo, comparando fechas (DA-16). Ignora duplicados y usa el usuario de la entrada.
   * RN-NEW-85.
   * Origen: INGRESA_CUOTAS_AMPARO de la forma.
   * @param P_CTX Contexto de la operacion (usa AMPARO).
   */
  PROCEDURE PRC_COPIAR_CUOTAS_AMPARO(P_CTX IN OUT T_CONTEXTO) IS
    V_PERIODO DATE := TRUNC(P_CTX.PERIODO, 'MM');
  BEGIN
    FOR R_CUOTA IN (SELECT REN_FCHA_NVDAD, REN_FCHA_MDFCCION, REN_VLOR_DFRNCIA
                      FROM RSGOS_RCBOS_NVDAD
                     WHERE REN_CDGO_AMPRO = P_CTX.AMPARO AND REN_NMRO_ITEM = P_CTX.SOLICITUD
                       AND REN_NMRO_PLZA = P_CTX.POLIZA AND REN_CLSE_PLZA = P_CTX.CLASE_POLIZA
                       AND REN_RAM_CDGO = P_CTX.RAMO AND REN_TPO_NVDAD = C_CNF_TIPO_NVD_CUOTA) LOOP
      IF TRUNC(R_CUOTA.REN_FCHA_NVDAD, 'MM') >= V_PERIODO
         OR TRUNC(R_CUOTA.REN_FCHA_MDFCCION, 'MM') >= V_PERIODO THEN
        BEGIN
          INSERT INTO RSGOS_VGNTES_NVDDES
            (RIVN_FCHA_NVDAD, RIVN_CDGO_AMPRO, RIVN_RAM_CDGO, RIVN_NMRO_ITEM, RIVN_NMRO_PLZA,
             RIVN_CLSE_PLZA, RIVN_TPO_NVDAD, RIVN_VLOR_DFRNCIA, RIVN_FCHA_MDFCCION, RIVN_USRIO)
          VALUES
            (R_CUOTA.REN_FCHA_NVDAD, P_CTX.AMPARO, P_CTX.RAMO, P_CTX.SOLICITUD, P_CTX.POLIZA_DESTINO,
             P_CTX.CLASE_POLIZA, C_CNF_TIPO_NVD_CUOTA, R_CUOTA.REN_VLOR_DFRNCIA,
             R_CUOTA.REN_FCHA_MDFCCION, P_CTX.USUARIO);
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            PRC_LOG('RN-NEW-85', 'cuota duplicada, se ignora');
        END;
      END IF;
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-85', SQLCODE);
  END PRC_COPIAR_CUOTAS_AMPARO;

  /*
   * Ingresa en la poliza destino los adicionales vigentes (excepto '02' y '03') con los ultimos valores
   * historicos y su fecha de ingreso original (hogar: fecha de ingreso del basico; no se ingresa si la
   * solicitud esta siniestrada); PRC_NOVEDADES por valor y copia de cuotas. ENTRO permanece en 0.
   * RN-NEW-84.
   * Origen: CESION_CONTRATO de la forma (Mantis 43578).
   * @param P_CTX Contexto de la operacion (usa POLIZA_DESTINO, CERTIFICADO nuevo y FECHA_INGRESO_RIESGO).
   */
  PROCEDURE PRC_INGRESAR_ADICIONALES_CESION(P_CTX IN OUT T_CONTEXTO) IS
    V_POLIZA_ORIGEN  NUMBER := P_CTX.POLIZA;
    V_AMPARO_ORIGEN  VARCHAR2(2) := P_CTX.AMPARO;
    V_NOVEDAD_ORIGEN VARCHAR2(2) := P_CTX.NOVEDAD_ENVIADA;
    V_FECHA_ORIGEN   DATE := P_CTX.FECHA_NOVEDAD;
    V_CONCEPTO       T_VALOR_CONCEPTO;
    V_FECHA          DATE;
    V_INGRESO        BOOLEAN;
    V_HOGAR          BOOLEAN;
  BEGIN
    FOR R_AMPARO IN (SELECT APR_CDGO_AMPRO, APR_TRFCION_EXTRNA FROM AMPROS_PRDCTO
                      WHERE APR_RAM_CDGO = P_CTX.RAMO AND APR_TPO_AMPRO = C_TIPO_AMPARO_ADICIONAL
                        AND APR_ESTDO_AMPRO = C_CNF_ESTADO_VIGENTE
                      ORDER BY APR_CDGO_AMPRO) LOOP
      EXIT WHEN FUN_HAY_ERROR(P_CTX);
      IF NOT (R_AMPARO.APR_TRFCION_EXTRNA = C_MARCA_SI AND P_CTX.JURIDICO = 1) THEN
        V_INGRESO := FALSE;
        V_HOGAR := R_AMPARO.APR_TRFCION_EXTRNA = C_MARCA_SI;
        FOR R_VALOR IN (SELECT RAV.RAV_CNCPTO_VLOR, RAV.RAV_VLOR
                          FROM RSGOS_RCBOS_AVLOR RAV
                         INNER JOIN VLRES_PRDCTO VPR
                            ON VPR.VPR_CDGO = RAV.RAV_CNCPTO_VLOR AND VPR.VPR_RAM_CDGO = P_CTX.RAMO
                         WHERE RAV.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                           AND RAV.RAV_CDGO_AMPRO NOT IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2)
                           AND RAV.RAV_NMRO_ITEM = P_CTX.SOLICITUD AND RAV.RAV_NMRO_PLZA = V_POLIZA_ORIGEN
                           AND RAV.RAV_CLSE_PLZA = P_CTX.CLASE_POLIZA AND RAV.RAV_RAM_CDGO = P_CTX.RAMO
                           AND TRUNC(RAV.RAV_FCHA_MDFCCION) =
                               (SELECT TRUNC(MAX(RAV2.RAV_FCHA_MDFCCION)) FROM RSGOS_RCBOS_AVLOR RAV2
                                 WHERE RAV2.RAV_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
                                   AND RAV2.RAV_CDGO_AMPRO NOT IN (C_CNF_AMPARO_SIN_NOVEDAD_1, C_CNF_AMPARO_SIN_NOVEDAD_2)
                                   AND RAV2.RAV_NMRO_ITEM = P_CTX.SOLICITUD
                                   AND RAV2.RAV_NMRO_PLZA = V_POLIZA_ORIGEN
                                   AND RAV2.RAV_CLSE_PLZA = P_CTX.CLASE_POLIZA
                                   AND RAV2.RAV_RAM_CDGO = P_CTX.RAMO)) LOOP
          BEGIN
            SELECT REN_FCHA_NVDAD INTO V_FECHA
              FROM RSGOS_RCBOS_NVDAD
             WHERE REN_NMRO_ITEM = P_CTX.SOLICITUD AND REN_CDGO_AMPRO = R_AMPARO.APR_CDGO_AMPRO
               AND REN_NMRO_PLZA = V_POLIZA_ORIGEN AND REN_TPO_NVDAD = C_NOV_INGRESO AND ROWNUM = 1;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              P_CTX.COMPLEMENTO := R_AMPARO.APR_CDGO_AMPRO;
              PRC_SET_ERROR(P_CTX, C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA, 'RN-NEW-84');
              P_CTX.COMPLEMENTO := NULL;
          END;
          EXIT WHEN FUN_HAY_ERROR(P_CTX);
          IF V_HOGAR THEN
            V_FECHA := P_CTX.FECHA_INGRESO_RIESGO;
          END IF;
          V_CONCEPTO.CONCEPTO := R_VALOR.RAV_CNCPTO_VLOR;
          P_CTX.POLIZA := P_CTX.POLIZA_DESTINO;
          P_CTX.AMPARO := R_AMPARO.APR_CDGO_AMPRO;
          P_CTX.NOVEDAD_ENVIADA := C_NOV_INGRESO;
          P_CTX.TASA_ESPECIAL := C_BANDERA_SI;
          P_CTX.FECHA_NOVEDAD := V_FECHA;
          P_CTX.VALOR_ANTERIOR := 0;
          P_CTX.VALOR_NUEVO := R_VALOR.RAV_VLOR;
          P_CTX.ENTRO := 0;
          PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
          P_CTX.POLIZA := V_POLIZA_ORIGEN;
          V_INGRESO := TRUE;
          EXIT WHEN FUN_HAY_ERROR(P_CTX);
        END LOOP;
        IF V_INGRESO AND NOT FUN_HAY_ERROR(P_CTX) THEN
          PRC_COPIAR_CUOTAS_AMPARO(P_CTX);
        END IF;
      END IF;
    END LOOP;
    P_CTX.POLIZA := V_POLIZA_ORIGEN;
    P_CTX.AMPARO := V_AMPARO_ORIGEN;
    P_CTX.NOVEDAD_ENVIADA := V_NOVEDAD_ORIGEN;
    P_CTX.FECHA_NOVEDAD := V_FECHA_ORIGEN;
    P_CTX.TASA_ESPECIAL := C_BANDERA_NO;
  EXCEPTION
    WHEN OTHERS THEN
      P_CTX.POLIZA := V_POLIZA_ORIGEN;
      P_CTX.AMPARO := V_AMPARO_ORIGEN;
      P_CTX.TASA_ESPECIAL := C_BANDERA_NO;
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-84', SQLCODE);
  END PRC_INGRESAR_ADICIONALES_CESION;

  /*
   * Con poliza actual tipo 'C' y estrategia '3' la pasa a '5' en SLCTDES_ESTDIOS (antes de cambiar la poliza).
   * RN-022.
   * Origen: CESION_CONTRATO de la forma (Req. 17094).
   * @param P_CTX Contexto de la operacion (usa TIPO_POLIZA y ESTRATEGIA).
   */
  PROCEDURE PRC_ACTUALIZAR_ESTRATEGIA(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.TIPO_POLIZA = C_CNF_TIPO_POLIZA_COLECTIVA AND P_CTX.ESTRATEGIA = C_ESTRATEGIA_ORIGEN THEN
      UPDATE SLCTDES_ESTDIOS SET SES_ESTRATEGIA = C_ESTRATEGIA_DESTINO
       WHERE SES_NMRO = P_CTX.SOLICITUD;
      IF SQL%ROWCOUNT = 0 THEN
        PRC_SET_ERROR(P_CTX, C_ERR_PERSISTENCIA, 'RN-022');
      ELSE
        P_CTX.ESTRATEGIA := C_ESTRATEGIA_DESTINO;
      END IF;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-022', SQLCODE);
  END PRC_ACTUALIZAR_ESTRATEGIA;

  /*
   * UPDATE de SLCTDES_ESTDIOS.SES_NMRO_PLZA a la poliza destino; si no hay fila por SES_NMRO la busca por
   * ARRNDTRIOS.ARR_SES_NMRO (ESTCORE-9216).
   * RN-NEW-86.
   * Origen: CESION_CONTRATO de la forma (Estcore-4126).
   * @param P_CTX Contexto de la operacion.
   */
  PROCEDURE PRC_ACTUALIZAR_POLIZA_SOLICITUD(P_CTX IN OUT T_CONTEXTO) IS
  BEGIN
    UPDATE SLCTDES_ESTDIOS SET SES_NMRO_PLZA = P_CTX.POLIZA_DESTINO
     WHERE SES_NMRO = P_CTX.SOLICITUD;
    IF SQL%ROWCOUNT = 0 THEN
      UPDATE SLCTDES_ESTDIOS SET SES_NMRO_PLZA = P_CTX.POLIZA_DESTINO
       WHERE SES_NMRO = (SELECT ARR_SES_NMRO FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = P_CTX.SOLICITUD);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'RN-NEW-86', SQLCODE);
  END PRC_ACTUALIZAR_POLIZA_SOLICITUD;

  /* ======================================================================
     SECCION 6: orquestacion por operacion.
     ====================================================================== */

  /*
   * Valida la entrada y el modulo y carga en orden: solicitud (estudio y asegurada), poliza, nombre,
   * direccion de riesgo y dominios, direccion requerida, arrendatario, banderas, convenio, periodo y
   * fechas de ingreso, aumento y retiro. Se detiene en el primer error.
   * Reglas: RN-NEW-02, RN-NEW-03, RN-NEW-04, RN-NEW-05, RN-NEW-06, RN-NEW-07, RN-NEW-08, RN-NEW-09,
   *         RN-NEW-10, RN-NEW-11
   * Origen: DESPLEGAR_DATOS y WHEN-VALIDATE-ITEM (SLC.SOLICITUD) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_ENTRADA_BASICA(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MODULO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_SOLICITUD_ESTUDIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_SOLICITUD_ASEGURADA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOMBRE_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_DIRECCION_RIESGO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_DOMINIOS_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_EXISTE(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_ARRENDATARIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_BANDERAS_SEGURO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_CONVENIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_PERIODO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHA_INGRESO_CANON(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHA_INGRESO_CUOTA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_FECHAS_AUMENTO_RETIRO(P_CTX); END IF;
  END PRC_CARGAR_CONTEXTO_SOLICITUD;

  /*
   * Carga el amparo y aplica las precondiciones de poliza, convenio, amparo y cliente restringido.
   * Reglas: ninguna (orquestacion comun).
   * Origen: estandar del equipo (precondiciones comunes de las novedades).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA IN T_ENTRADA,
                                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CONVENIO_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CLIENTE_RESTRINGIDO(P_CTX); END IF;
  END PRC_VALIDAR_PRECONDICIONES_COMUNES;

  /*
   * Valida los conceptos enviados: existencia, valor RYR, fechas, tipo de inmueble y metraje.
   * Reglas: ninguna (orquestacion comun).
   * Origen: estandar del equipo (validacion de valores de los conceptos).
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA IN T_ENTRADA,
                                        P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_CONCEPTOS(P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_VALOR_RYR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHAS_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_VALORES_COMUNES;

  /*
   * Cierra la transaccion de la operacion. Con P_CONFIRMAR hace COMMIT si el resultado no es error y
   * ROLLBACK si lo es. Sin P_CONFIRMAR no hace COMMIT ni ROLLBACK y el llamador decide. Un error de
   * transaccion abortada ya implica el ROLLBACK de la rutina invocada.
   * Reglas: ninguna (control de transaccion).
   * Origen: estandar del equipo (COMMIT y ROLLBACK solo en la operacion de ejecucion).
   * @param P_CTX       Contexto de la operacion (entrada y salida).
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   */
  PROCEDURE PRC_FINALIZAR_TRANSACCION(P_CTX       IN OUT T_CONTEXTO,
                                      P_CONFIRMAR IN     BOOLEAN) IS
  BEGIN
    IF NOT NVL(P_CONFIRMAR, TRUE) THEN
      PRC_LOG('PRC_FINALIZAR_TRANSACCION', 'sin COMMIT ni ROLLBACK por P_CONFIRMAR');
      RETURN;
    END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      ROLLBACK;
    ELSE
      COMMIT;
      P_CTX.OPERACION_CONFIRMADA := TRUE;
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      PRC_TRATAR_EXCEPCION(P_CTX, 'PRC_FINALIZAR_TRANSACCION', SQLCODE);
  END PRC_FINALIZAR_TRANSACCION;

  /*
   * Carga el contexto, valida la poliza y arma T_SOLICITUD_INFO. No escribe; el certificado del periodo
   * no se crea.
   * Reglas: RN-NEW-03
   * Origen: DESPLEGAR_DATOS de la forma.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CTX       Contexto de la operacion (entrada y salida).
   * @param P_SOLICITUD Datos de la solicitud (salida).
   */
  PROCEDURE PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA   IN     T_ENTRADA,
                                             P_CTX       IN OUT T_CONTEXTO,
                                             P_SOLICITUD OUT    T_SOLICITUD_INFO) IS
    V_VACIA T_SOLICITUD_INFO;
  BEGIN
    P_SOLICITUD := V_VACIA;
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_NOVEDAD(P_CTX); END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_SOLICITUD.SOLICITUD                          := P_CTX.SOLICITUD;
    P_SOLICITUD.POLIZA                             := P_CTX.POLIZA;
    P_SOLICITUD.NOMBRE_POLIZA                      := P_CTX.NOMBRE_POLIZA;
    P_SOLICITUD.ESTADO_POLIZA                      := P_CTX.ESTADO_POLIZA;
    P_SOLICITUD.DESTINO_INMUEBLE                   := P_CTX.DESTINO_INMUEBLE;
    -- T_SOLICITUD_INFO declara VARCHAR2(100) (contrato aprobado) y RV_MEANING mide 240: se corta para no fallar
    P_SOLICITUD.DESCRIPCION_DESTINO                := SUBSTR(P_CTX.DESCRIPCION_DESTINO, 1, 100);
    P_SOLICITUD.TIPO_INMUEBLE                      := P_CTX.TIPO_INMUEBLE;
    P_SOLICITUD.DESCRIPCION_TIPO                   := SUBSTR(P_CTX.DESCRIPCION_TIPO, 1, 100);
    P_SOLICITUD.TIPO_IDENTIFICACION_ARRENDATARIO   := P_CTX.TIPO_ID_ARRENDATARIO;
    P_SOLICITUD.NUMERO_IDENTIFICACION_ARRENDATARIO := P_CTX.NUMERO_ID_ARRENDATARIO;
    P_SOLICITUD.NOMBRE_ARRENDATARIO                := P_CTX.NOMBRE_ARRENDATARIO;
    P_SOLICITUD.CANON                              := P_CTX.CANON;
    P_SOLICITUD.CUOTA_ADMINISTRACION               := P_CTX.CUOTA;
    P_SOLICITUD.DIRECCION                          := P_CTX.DIRECCION;
    P_SOLICITUD.CIUDAD                             := P_CTX.CIUDAD;
    P_SOLICITUD.NOMBRE_CIUDAD                      := P_CTX.NOMBRE_CIUDAD;
    P_SOLICITUD.ESTRATO                            := P_CTX.ESTRATO;
    P_SOLICITUD.AREA                               := P_CTX.AREA;
    P_SOLICITUD.LIMITE_COBERTURA                   := P_CTX.LIMITE_COBERTURA;
    P_SOLICITUD.LIMITE_INDEMNIZACION               := P_CTX.LIMITE_INDEMNIZACION;
    P_SOLICITUD.ESTRATEGIA                         := P_CTX.ESTRATEGIA;
    P_SOLICITUD.TIENE_SEGURO                       := CASE WHEN P_CTX.TIENE_SEGURO THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.TIENE_CUOTA                        := CASE WHEN P_CTX.TIENE_CUOTA THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.INGRESO_POR_CONVENIO               := CASE WHEN P_CTX.INGRESO_POR_CONVENIO THEN C_MARCA_S ELSE C_MARCA_N END;
    P_SOLICITUD.FECHA_INGRESO                      := P_CTX.FECHA_INGRESO;
    P_SOLICITUD.FECHA_INGRESO_CUOTA                := P_CTX.FECHA_INGRESO_CUOTA;
    P_SOLICITUD.FECHA_AUMENTO                      := P_CTX.FECHA_AUMENTO;
    P_SOLICITUD.FECHA_RETIRO                       := P_CTX.FECHA_RETIRO;
    P_SOLICITUD.FECHA_RETIRO_CUOTA                 := P_CTX.FECHA_RETIRO_CUOTA;
    P_SOLICITUD.FECHA_PERIODO                      := P_CTX.PERIODO;
    P_SOLICITUD.AVISOS                             := P_CTX.AVISOS;
    PRC_SET_OK(P_CTX, 'Consulta de la solicitud realizada.');
  END PRC_ORQUESTAR_CONSULTA_SOLICITUD;

  /*
   * Carga el contexto y el amparo, los valores vigentes, el canon y la cuota por defecto, calcula el valor
   * (PRC_VALOR_PRIMA o clausula penal) para los amparos que no modifican valores y marca EDITABLE.
   * Reglas: RN-NEW-12, RN-NEW-13, RN-NEW-14, RN-NEW-01, RN-NEW-15
   * Origen: DESPLEGAR_DATOS y POST-QUERY (AMP) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   * @param P_VALORES Conceptos de valor del amparo (salida).
   */
  PROCEDURE PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA IN     T_ENTRADA,
                                           P_CTX     IN OUT T_CONTEXTO,
                                           P_VALORES OUT    T_LISTA_VALORES) IS
    V_VACIA    T_LISTA_VALORES;
    V_IDX      PLS_INTEGER;
    V_VALOR    NUMBER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    P_VALORES := V_VACIA;
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ASIGNAR_CANON_CUOTA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_CALCULAR_VALOR_CLAUSULA_PENAL(P_ENTRADA, P_CTX, V_VALOR);
    END IF;
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO          := P_CTX.VALORES(V_IDX);
      V_CONCEPTO.EDITABLE := CASE WHEN P_CTX.AMPARO_MODIFICA_VALORES = C_MARCA_S THEN C_MARCA_S ELSE C_MARCA_N END;
      IF P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
        V_CONCEPTO.NUEVO_VALOR := V_VALOR;
        V_CONCEPTO.EDITABLE    := C_MARCA_N;
      ELSIF P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
        IF V_CONCEPTO.EDITABLE = C_MARCA_S THEN
          V_CONCEPTO.NUEVO_VALOR := 0;
        ELSE
          PRC_CALCULAR_VALOR_PRIMA(V_CONCEPTO, P_CTX, V_VALOR);
          V_CONCEPTO.NUEVO_VALOR := V_VALOR;
        END IF;
      END IF;
      P_CTX.VALORES(V_IDX) := V_CONCEPTO;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_VALORES := P_CTX.VALORES;
      PRC_SET_OK(P_CTX, 'Consulta de valores realizada.');
    END IF;
  END PRC_ORQUESTAR_CONSULTA_VALORES;

  /*
   * Validaciones del ingreso sin escribir: contexto, precondiciones, valores, ventana, retiro previo, amparo
   * asegurado, cuota, fechas iguales, cuota sola, campos de direccion si vienen, parametros comerciales,
   * ciudad principal y validacion manual.
   * Reglas: RN-NEW-25, RN-NEW-36, RN-NEW-37
   * Origen: HACER_COMMIT e INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VENTANA_INGRESO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_REINGRESO_RETIRADA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_YA_ASEGURADO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CUOTA_ASEGURADA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHAS_IGUALES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DETERMINAR_CUOTA_SOLA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DETECTAR_CAMBIO_DIRECCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.DIRECCION_CAMBIO THEN
      PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA, P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_PARAMETROS_COMERCIALES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_CIUDAD_PRINCIPAL(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_INGRESO(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_INGRESO;

  /*
   * Escribe el ingreso. Con rechazo a registrar solo registra el rechazo. Si no, busca o crea el certificado
   * del periodo, ejecuta PRC_NOVEDADES por concepto (omite el concepto '02' con valor 0), audita con rechazo
   * no bloqueante, guarda el rastro de la cuota, el IVA de la clausula penal, destino y tipo, la direccion,
   * los datos del contrato y graba la novedad 01.
   * Reglas: RN-NEW-47, RN-NEW-43
   * Origen: INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_PERSISTIR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX      PLS_INTEGER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    IF P_CTX.REGISTRAR_RECHAZO THEN
      PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_RECHAZO(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de ingreso registrado.'); END IF;
      RETURN;
    END IF;
    PRC_BUSCAR_CERTIFICADO(TRUE, P_CTX);
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
      V_CONCEPTO := P_CTX.VALORES(V_IDX);
      IF NOT (V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA AND NVL(V_CONCEPTO.NUEVO_VALOR, 0) = 0) THEN
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.ENTRO = 0 AND P_CTX.RECHAZO IS NOT NULL
           AND NVL(P_CTX.RECHAZO_TIPO, C_TIPO_RECHAZO_ERROR) <> C_TIPO_RECHAZO_ERROR THEN
          PRC_AUDITAR_NOVEDAD(V_CONCEPTO, C_MOTIVO_LIMITE, P_CTX);
        END IF;
        IF NOT FUN_HAY_ERROR(P_CTX) AND V_CONCEPTO.CONCEPTO = C_CNF_CONCEPTO_CUOTA THEN
          PRC_GUARDAR_RASTRO_CUOTA_INGRESO(V_CONCEPTO, P_CTX);
        END IF;
        P_CTX.ENTRO   := 1;
        P_CTX.RECHAZO := NULL;
      END IF;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_GUARDAR_IVA_CLAUSULA_PENAL(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_DESTINO_TIPO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.DIRECCION_CAMBIO THEN PRC_UPSERT_DIRECCION_RIESGO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN PRC_CREAR_DATOS_CONTRATO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL
                             THEN 'La solicitud fue ingresada con exito'
                             ELSE 'Amparo ingresado al Seguro.' END);
    END IF;
  END PRC_PERSISTIR_INGRESO;

  /*
   * Orquesta el ingreso: valida todo y, si no hay error, persiste. Exito: 'Amparo ingresado al Seguro.' o
   * 'La solicitud fue ingresada con exito' (amparo 13).
   * Reglas: ninguna (orquestacion).
   * Origen: HACER_COMMIT e INGRESO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_INGRESO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_INGRESO(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_PERSISTIR_INGRESO(P_ENTRADA, P_CTX);
    END IF;
  END PRC_ORQUESTAR_INGRESO;

  /*
   * Orquesta el retiro. Valida contexto, precondiciones, siniestrada, retiro de adicional y validacion manual
   * del basico. Persiste el retiro (el basico recorre el ramo, el adicional un amparo), cierra el retiro con
   * suspension y novedad 02 y borra los vigentes si la solicitud quedo sin basico (P_CTX.SIN_BASICO).
   * Exito: 'Retiro del Seguro Realizado.' o 'Retiro del Amparo Realizado.'.
   * Reglas: RN-NEW-53, RN-NEW-55, RN-NEW-56, RN-NEW-26
   * Origen: RETIRO_SEGURO y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RETIRO(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX      PLS_INTEGER;
    V_CONCEPTO T_VALOR_CONCEPTO;
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_SINIESTRADA_RETIRO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO <> C_CNF_AMPARO_BASICO THEN
      PRC_VALIDAR_RETIRO_ADICIONAL(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.VALORES.COUNT > 0 THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      PRC_VALIDAR_MANUAL_RETIRO(P_ENTRADA, P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_BASICO THEN
      PRC_PERSISTIR_RETIRO_BASICO(P_ENTRADA, P_CTX);
    ELSIF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.VALORES.COUNT = 0 THEN
      -- PENDIENTE: el retiro de un adicional necesita los conceptos vigentes del amparo; no vienen en la entrada
      P_CTX.COMPLEMENTO := 'Debe enviar los conceptos del amparo a retirar.';
      PRC_SET_ERROR(P_CTX, C_ERR_ENTRADA_INVALIDA, 'RN-NEW-56');
    ELSIF NOT FUN_HAY_ERROR(P_CTX) THEN
      V_IDX := P_CTX.VALORES.FIRST;
      WHILE V_IDX IS NOT NULL AND NOT FUN_HAY_ERROR(P_CTX) LOOP
        V_CONCEPTO := P_CTX.VALORES(V_IDX);
        PRC_LLAMAR_PRC_NOVEDADES(V_CONCEPTO, P_CTX);
        V_IDX := P_CTX.VALORES.NEXT(V_IDX);
      END LOOP;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CERRAR_RETIRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.SIN_BASICO THEN PRC_ELIMINAR_VIGENTES(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, CASE WHEN P_CTX.AMPARO = C_CNF_AMPARO_BASICO OR P_CTX.SIN_BASICO
                             THEN 'Retiro del Seguro Realizado.'
                             ELSE 'Retiro del Amparo Realizado.' END);
    END IF;
  END PRC_ORQUESTAR_RETIRO;

  /*
   * Orquesta la modificacion de datos. Valida contexto, precondiciones, solicitud asegurada, direccion
   * requerida y campos (DRC2); persiste INMUEBLE con novedad 03 y graba la novedad 03. Sin amparo en la
   * entrada usa el amparo basico. Exito: 'La modificacion de datos ha sido realizada.'.
   * Reglas: RN-NEW-63, RN-NEW-31
   * Origen: CAMBIO_DIRECCION y HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_MODIFICACION(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_SOLICITUD_ASEGURADA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_INMUEBLE(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_SET_OK(P_CTX, 'La modificacion de datos ha sido realizada.');
    END IF;
  END PRC_ORQUESTAR_MODIFICACION;

  /*
   * Orquesta el aumento de valor asegurado. Valida contexto, precondiciones, valores, valor editable,
   * siniestro (modulo 3) y validacion manual por concepto. Con rechazo a registrar solo lo registra. Sin
   * cambios termina con aviso y sin escribir. Persiste: ajuste de siniestro (modulo 3), aumento por concepto
   * y cierre con novedad 04. Exito: 'Aumento de Valor Asegurado Realizado.'.
   * Reglas: RN-012, RN-NEW-67
   * Origen: AUMENTO_SEGURO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_AUMENTO(P_ENTRADA IN T_ENTRADA,
                                  P_CTX     IN OUT T_CONTEXTO) IS
    V_IDX PLS_INTEGER;
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_VALORES_VIGENTES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_AUMENTO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALOR_EDITABLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.MODULO = C_CNF_MODULO_INDEMNIZACION THEN
      PRC_VALIDAR_SINIESTRO_INDEMNIZACION(P_CTX);
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_AUMENTO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.REGISTRAR_RECHAZO THEN
      PRC_REGISTRAR_RECHAZO(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de aumento registrado.'); END IF;
      RETURN;
    END IF;
    IF FUN_HAY_ERROR(P_CTX) THEN
      RETURN;
    END IF;
    P_CTX.HAY_AUMENTO := FALSE;
    V_IDX := P_CTX.VALORES.FIRST;
    WHILE V_IDX IS NOT NULL LOOP
      IF NVL(P_CTX.VALORES(V_IDX).VALOR_ACTUAL, 0) <> NVL(P_CTX.VALORES(V_IDX).NUEVO_VALOR, 0) THEN
        P_CTX.HAY_AUMENTO := TRUE;
      END IF;
      V_IDX := P_CTX.VALORES.NEXT(V_IDX);
    END LOOP;
    IF NOT P_CTX.HAY_AUMENTO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_AUMENTO_SIN_CAMBIOS, 'RN-012');
      PRC_SET_OK(P_CTX, 'Aumento de Valor Asegurado no realizado.');
      RETURN;
    END IF;
    IF P_CTX.MODULO = C_CNF_MODULO_INDEMNIZACION THEN PRC_AJUSTAR_SINIESTRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_AUMENTAR_VALORES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CERRAR_AUMENTO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Aumento de Valor Asegurado Realizado.'); END IF;
  END PRC_ORQUESTAR_AUMENTO;

  /*
   * Orquesta el reingreso. Valida contexto, precondiciones, valores y reingreso (amparo 13, 365 dias, retiro
   * automatico). Persiste: primero graba la novedad 05; la ultima escritura es PRC_REINGRESO_SEGURO, que
   * confirma por su cuenta (DA-20). Exito: 'Reingreso al seguro realizado.'.
   * Reglas: RN-NEW-30, RN-NEW-29
   * Origen: HACER_COMMIT de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_REINGRESO(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_REINGRESO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INVOCAR_REINGRESO_SEGURO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.OPERACION_CONFIRMADA := TRUE;
      PRC_SET_OK(P_CTX, 'Reingreso al seguro realizado.');
    END IF;
  END PRC_ORQUESTAR_REINGRESO;

  /*
   * Validaciones de la cesion sin escribir: contexto, precondiciones, poliza destino, retiro, mes de
   * expedicion, tasa e IVA, fecha de ingreso, adicionales, orden de suspension, rango de liquidacion,
   * limites, tipo de inmueble y metraje. El cobro de la cesion no se ejecuta (DA-09, RN-NEW-83).
   * Reglas: RN-NEW-83
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_VALIDAR_CESION(P_ENTRADA IN T_ENTRADA,
                               P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_DESTINO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_RETIRO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MES_EXPEDICION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TASA_IVA_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_FECHA_INGRESO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ADICIONALES_CESION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ORDEN_SUSPENSION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CALCULAR_RANGO_LIQUIDACION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_LIMITES_DEUDAS(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TIPO_INMUEBLE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_METRAJE_AMPARO_11(P_ENTRADA, P_CTX); END IF;
  END PRC_VALIDAR_CESION;

  /*
   * Escribe la cesion: si la solicitud esta siniestrada, contratos, limites, deudas, levantamiento de la
   * suspension, pausa de pago o liquidacion y reactivacion; luego limite de la poliza, factura negativa,
   * ingreso del basico, adicionales, estrategia, poliza de la solicitud y novedad 06. Sin cobro (DA-09).
   * Reglas: RN-NEW-86
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion (sin uso directo; las rutinas toman el contexto).
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_PERSISTIR_CESION(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    IF P_CTX.INGRESO_POR_CONVENIO THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_CESION_SIN_TASAS_CONVENIO, 'RN-NEW-86');
    END IF;
    IF P_CTX.JURIDICO = 1 THEN
      PRC_AGREGAR_AVISO(P_CTX, C_NTF_ACTUALIZA_SINIESTROS, 'RN-NEW-86');
      PRC_ACTUALIZAR_CONTRATOS_CESION(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_COPIAR_LIMITES_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_DEUDAS_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_LEVANTAR_SUSPENSION_CESION(P_CTX); END IF;
      -- PENDIENTE: confirmar con la forma la condicion que separa la pausa de pago de la liquidacion
      IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.EXISTE_OTRA_SUSPENSION THEN PRC_PAUSAR_PAGO_SUSPENDIDO(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) AND NOT P_CTX.EXISTE_OTRA_SUSPENSION THEN PRC_GENERAR_LIQUIDACION_CESION(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REACTIVAR_LIQUIDACIONES(P_CTX); END IF;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_LIMITE_POLIZA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ELIMINAR_FACTURA_NEGATIVA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INGRESAR_BASICO_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INGRESAR_ADICIONALES_CESION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_ESTRATEGIA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_ACTUALIZAR_POLIZA_SOLICITUD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Cesion de Contrato Realizada.'); END IF;
  END PRC_PERSISTIR_CESION;

  /*
   * Orquesta la cesion: valida todo y, si no hay error, persiste. Exito: 'Cesion de Contrato Realizada.'.
   * Reglas: ninguna (orquestacion).
   * Origen: CESION_CONTRATO de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_CESION(P_ENTRADA IN T_ENTRADA,
                                 P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_VALIDAR_CESION(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      PRC_PERSISTIR_CESION(P_ENTRADA, P_CTX);
    END IF;
  END PRC_ORQUESTAR_CESION;

  /*
   * Orquesta el cambio de inmueble. Valida contexto, precondiciones, amparo basico, valores, direccion nueva
   * y campos (DRC), anexo de hogar, validacion manual y adicionales. Con rechazo a registrar solo lo
   * registra. Persiste: valores con PRC_NOVEDADES de aumento, retiro del anexo y de los adicionales, INMUEBLE
   * con novedad 07 y novedad 07. Exito: 'Cambio de Inmueble Realizado.'.
   * Reglas: RN-NEW-71
   * Origen: CAMBIO_INMUEBLE de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_AMPARO_BASICO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_VALORES_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ANEXO_HOGAR_CAMBIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_ADICIONALES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_BUSCAR_CERTIFICADO(FALSE, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.REGISTRAR_RECHAZO THEN
      PRC_REGISTRAR_RECHAZO(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Rechazo de la novedad de cambio de inmueble registrado.'); END IF;
      RETURN;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_PERSISTIR_VALORES_CAMBIO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_ANEXO_HOGAR(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_ADICIONALES_CAMBIO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_REGISTRAR_INMUEBLE(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Cambio de Inmueble Realizado.'); END IF;
  END PRC_ORQUESTAR_CAMBIO_INMUEBLE;

  /*
   * Orquesta la devolucion de primas de un amparo. Valida contexto, precondiciones, datos de la devolucion,
   * tasa y, con amparo 13, retirada, valor, antiguedad y siniestros. Persiste PRC_DEV_PRIMAS y graba la
   * novedad 09. Exito: 'Devolucion de Primas Realizada.'.
   * Reglas: RN-NEW-88
   * Origen: DEVOLUCION_PRIMAS de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA IN T_ENTRADA,
                                     P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_DEVOLUCION(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_TASA_DEVOLUCION(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) AND P_CTX.AMPARO = C_CNF_AMPARO_CLAUSULA_PENAL THEN
      PRC_VALIDAR_CP_RETIRADA(P_CTX);
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_VALOR(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_ANTIGUEDAD(P_CTX); END IF;
      IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CP_SINIESTROS(P_CTX); END IF;
    END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DEVOLVER_PRIMAS_RUTINA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Devolucion de Primas Realizada.'); END IF;
  END PRC_ORQUESTAR_DEVOLUCION;

  /*
   * Orquesta la devolucion de primas por poliza. Valida contexto, precondiciones, poliza y datos de la
   * devolucion; persiste PRC_DEV_PRIMAS_POLIZA y graba la novedad 10. Sin amparo en la entrada usa el amparo
   * basico. Exito: 'Devolucion de Primas Realizada.'.
   * Reglas: RN-NEW-89
   * Origen: DEVOLUCION_PRIMAS_POLIZA de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA IN T_ENTRADA,
                                            P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_POLIZA_DEVOLUCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_DEVOLUCION_POLIZA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_DEVOLVER_PRIMAS_POLIZA_RUTINA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Devolucion de Primas Realizada.'); END IF;
  END PRC_ORQUESTAR_DEVOLUCION_POLIZA;

  /*
   * Orquesta el retiro de la cuota de administracion. Valida contexto, precondiciones, amparo '01' con
   * concepto '02' y validacion manual. Persiste el retiro de la cuota, el rastro y la novedad 15 (DA-14).
   * Exito: 'Retiro del Seguro Realizado.'.
   * Reglas: RN-NEW-60, RN-NEW-61
   * Origen: RETIRO_SEGURO_CUOTA de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA IN T_ENTRADA,
                                       P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_NOVEDAD_JURIDICA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_RETIRO_CUOTA(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_MANUAL_CUOTA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_RETIRAR_CUOTA_ADMIN(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GUARDAR_RASTRO_CUOTA_RETIRO(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'Retiro del Seguro Realizado.'); END IF;
  END PRC_ORQUESTAR_RETIRO_CUOTA;

  /*
   * Orquesta el ingreso de la direccion de riesgo. Valida contexto, precondiciones, direccion requerida,
   * inexistencia de la direccion 'R', campos (DIR) y hogar sin asistencia; persiste la direccion y la
   * novedad 17. Sin amparo en la entrada usa el amparo basico.
   * Exito: 'El ingreso de la direccion fue realizada.'.
   * Reglas: RN-NEW-93, RN-NEW-91
   * Origen: DIR.SALIR_DIR y commit implicito del bloque DIR de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_DIRECCION(P_ENTRADA IN T_ENTRADA,
                                    P_CTX     IN OUT T_CONTEXTO) IS
    V_ENTRADA T_ENTRADA := P_ENTRADA;
  BEGIN
    V_ENTRADA.P_AMPARO := NVL(V_ENTRADA.P_AMPARO, C_CNF_AMPARO_BASICO);
    P_CTX.AMPARO       := NVL(P_CTX.AMPARO, C_CNF_AMPARO_BASICO);
    PRC_CARGAR_CONTEXTO_SOLICITUD(V_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_PRECONDICIONES_COMUNES(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_RIESGO_EXISTENTE(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DIRECCION_NUEVA_REQUERIDA(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_CAMPOS_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_ANEXO_HOGAR_DIRECCION(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INSERTAR_DIRECCION_RIESGO(V_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_GRABAR_NOVEDAD(P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_SET_OK(P_CTX, 'El ingreso de la direccion fue realizada.'); END IF;
  END PRC_ORQUESTAR_DIRECCION;

  /*
   * Orquesta la reliquidacion con nueva tasa. Valida contexto, amparo y datos; la llamada a ACTUALIZAR_TASA
   * es la unica y ultima escritura y confirma o deshace por su cuenta (DA-20).
   * Exito: 'El riesgo ha sido reliquidado con la nueva tasa.'.
   * Reglas: RN-NEW-17
   * Origen: WHEN-BUTTON-PRESSED (TASAS.APLICAR) de la forma.
   * @param P_ENTRADA Datos de entrada de la operacion.
   * @param P_CTX     Contexto de la operacion (entrada y salida).
   */
  PROCEDURE PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA IN T_ENTRADA,
                                          P_CTX     IN OUT T_CONTEXTO) IS
  BEGIN
    PRC_CARGAR_CONTEXTO_SOLICITUD(P_ENTRADA, P_CTX);
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_CARGAR_AMPARO(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_VALIDAR_DATOS_TASA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN PRC_INVOCAR_ACTUALIZAR_TASA(P_ENTRADA, P_CTX); END IF;
    IF NOT FUN_HAY_ERROR(P_CTX) THEN
      P_CTX.OPERACION_CONFIRMADA := TRUE;
      PRC_SET_OK(P_CTX, 'El riesgo ha sido reliquidado con la nueva tasa.');
    END IF;
  END PRC_ORQUESTAR_RELIQUIDAR_TASA;

  /* ======================================================================
     SECCION 7: API publica. Ninguna operacion propaga excepciones; todo
     resultado se informa en P_RESULTADO.
     ====================================================================== */

  /*
   * Consulta los datos de la solicitud. No escribe ni hace COMMIT.
   * Reglas: ninguna (operacion publica).
   * Origen: DESPLEGAR_DATOS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada (usuario, solicitud, modulo y novedad).
   * @param P_SOLICITUD Datos de la solicitud (salida).
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(P_ENTRADA   IN  T_ENTRADA,
                                    P_SOLICITUD OUT T_SOLICITUD_INFO,
                                    P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_CONSULTA_SOLICITUD(P_ENTRADA, V_CTX, P_SOLICITUD);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CONSULTAR_SOLICITUD', V_SQLCODE);
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CONSULTAR_SOLICITUD;

  /*
   * Consulta los valores de un amparo (bloque RAV). No escribe ni hace COMMIT.
   * Reglas: ninguna (operacion publica).
   * Origen: bloque RAV de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada (usuario, solicitud, modulo, novedad y amparo).
   * @param P_VALORES   Conceptos de valor del amparo (salida).
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA   IN  T_ENTRADA,
                                         P_VALORES   OUT T_LISTA_VALORES,
                                         P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    P_VALORES.DELETE;
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_CONSULTA_VALORES(P_ENTRADA, V_CTX, P_VALORES);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CONSULTAR_VALORES_AMPARO', V_SQLCODE);
      P_VALORES.DELETE;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CONSULTAR_VALORES_AMPARO;

  /*
   * Ingreso al seguro (novedad 01). COMMIT con P_CONFIRMAR, ROLLBACK ante error.
   * Reglas: ninguna (operacion publica).
   * Origen: INGRESO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_INGRESAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_INGRESO, V_CTX);
    PRC_ORQUESTAR_INGRESO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_INGRESAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_INGRESAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_INGRESAR_SEGURO;

  /*
   * Retiro del seguro o de un amparo adicional (novedad 02).
   * Reglas: ninguna (operacion publica).
   * Origen: RETIRO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RETIRAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_RETIRO, V_CTX);
    PRC_ORQUESTAR_RETIRO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RETIRAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RETIRAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RETIRAR_SEGURO;

  /*
   * Modificacion de datos del inmueble (novedad 03).
   * Reglas: ninguna (operacion publica).
   * Origen: MODIFICACION_DATOS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_MODIFICAR_DATOS(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_MODIFICACION, V_CTX);
    PRC_ORQUESTAR_MODIFICACION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_MODIFICAR_DATOS', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_MODIFICAR_DATOS', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_MODIFICAR_DATOS;

  /*
   * Aumento de valor asegurado (novedad 04).
   * Reglas: ninguna (operacion publica).
   * Origen: AUMENTO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_AUMENTAR_VALOR(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_AUMENTO, V_CTX);
    PRC_ORQUESTAR_AUMENTO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_AUMENTAR_VALOR', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_AUMENTAR_VALOR', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_AUMENTAR_VALOR;

  /*
   * Reingreso al seguro (novedad 05). PRC_REINGRESO_SEGURO confirma por su
   * cuenta (DA-20): P_CONFIRMAR se ignora y la operacion queda confirmada.
   * Reglas: ninguna (operacion publica).
   * Origen: REINGRESO_SEGURO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR Ignorado: la rutina invocada confirma internamente.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_REINGRESAR_SEGURO(P_ENTRADA   IN  T_ENTRADA,
                                  P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                  P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_REINGRESO, V_CTX);
    PRC_ORQUESTAR_REINGRESO(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_REINGRESAR_SEGURO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_REINGRESAR_SEGURO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_REINGRESAR_SEGURO;

  /*
   * Cesion de contrato a otra poliza (novedad 06).
   * Reglas: ninguna (operacion publica).
   * Origen: CEDER_CONTRATO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CEDER_CONTRATO(P_ENTRADA   IN  T_ENTRADA,
                               P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                               P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_CESION, V_CTX);
    PRC_ORQUESTAR_CESION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CEDER_CONTRATO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_CEDER_CONTRATO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CEDER_CONTRATO;

  /*
   * Cambio de inmueble (novedad 07).
   * Reglas: ninguna (operacion publica).
   * Origen: CAMBIO_INMUEBLE de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_CAMBIAR_INMUEBLE(P_ENTRADA   IN  T_ENTRADA,
                                 P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                 P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_CAMBIO_INMUEBLE, V_CTX);
    PRC_ORQUESTAR_CAMBIO_INMUEBLE(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_CAMBIAR_INMUEBLE', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_CAMBIAR_INMUEBLE', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_CAMBIAR_INMUEBLE;

  /*
   * Devolucion de primas de un amparo (novedad 09).
   * Reglas: ninguna (operacion publica).
   * Origen: DEVOLUCION_PRIMAS de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DEVOLUCION, V_CTX);
    PRC_ORQUESTAR_DEVOLUCION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_DEVOLVER_PRIMAS', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_DEVOLVER_PRIMAS', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_DEVOLVER_PRIMAS;

  /*
   * Devolucion de primas por poliza (novedad 10).
   * Reglas: ninguna (operacion publica).
   * Origen: DEVOLUCION_PRIMAS_POLIZA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA   IN  T_ENTRADA,
                                       P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                       P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DEVOLUCION_POLIZA, V_CTX);
    PRC_ORQUESTAR_DEVOLUCION_POLIZA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_DEVOLVER_PRIMAS_POLIZA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_DEVOLVER_PRIMAS_POLIZA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_DEVOLVER_PRIMAS_POLIZA;

  /*
   * Retiro de la cuota de administracion (novedad 15).
   * Reglas: ninguna (operacion publica).
   * Origen: RETIRO_CUOTA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RETIRAR_CUOTA(P_ENTRADA   IN  T_ENTRADA,
                              P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                              P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_RETIRO_CUOTA, V_CTX);
    PRC_ORQUESTAR_RETIRO_CUOTA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RETIRAR_CUOTA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RETIRAR_CUOTA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RETIRAR_CUOTA;

  /*
   * Ingreso de la direccion de riesgo (novedad 17).
   * Reglas: ninguna (operacion publica).
   * Origen: INGRESO_DIRECCION_RIESGO de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR TRUE confirma o deshace; FALSE deja la decision al llamador.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA   IN  T_ENTRADA,
                                          P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                          P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, C_NOV_DIRECCION, V_CTX);
    PRC_ORQUESTAR_DIRECCION(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_INGRESAR_DIRECCION_RIESGO', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, P_CONFIRMAR);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_INGRESAR_DIRECCION_RIESGO', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_INGRESAR_DIRECCION_RIESGO;

  /*
   * Reliquidacion con nueva tasa. ACTUALIZAR_TASA hace COMMIT o ROLLBACK por
   * su cuenta (DA-20): P_CONFIRMAR se ignora.
   * Reglas: ninguna (operacion publica).
   * Origen: RELIQUIDAR_TASA de la forma ORGSNVDDES.
   * @param P_ENTRADA   Datos de entrada de la operacion.
   * @param P_CONFIRMAR Ignorado: la rutina invocada confirma internamente.
   * @param P_RESULTADO Resultado de la operacion (salida).
   */
  PROCEDURE PRC_RELIQUIDAR_TASA(P_ENTRADA   IN  T_ENTRADA,
                                P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
                                P_RESULTADO OUT T_RESULTADO) IS
    V_CTX     T_CONTEXTO;
    V_SQLCODE PLS_INTEGER;
  BEGIN
    PRC_INICIAR_CONTEXTO(P_ENTRADA, P_ENTRADA.P_NOVEDAD, V_CTX);
    PRC_ORQUESTAR_RELIQUIDAR_TASA(P_ENTRADA, V_CTX);
    PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
    P_RESULTADO := V_CTX.RESULTADO;
  EXCEPTION
    WHEN OTHERS THEN
      V_SQLCODE := SQLCODE;
      PRC_TRATAR_EXCEPCION(V_CTX, 'PRC_RELIQUIDAR_TASA', V_SQLCODE);
      BEGIN
        PRC_FINALIZAR_TRANSACCION(V_CTX, TRUE);
      EXCEPTION
        WHEN OTHERS THEN
          PRC_LOG('PRC_RELIQUIDAR_TASA', 'fallo al finalizar ' || SQLCODE);
      END;
      P_RESULTADO := V_CTX.RESULTADO;
  END PRC_RELIQUIDAR_TASA;
END PKG_NVDDES_AMPRS;
/
