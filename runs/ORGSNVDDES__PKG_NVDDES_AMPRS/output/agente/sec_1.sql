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
    TIPO_RIESGO                 VARCHAR2(3),
    ASISTENCIA                  VARCHAR2(1),
    NIT_POLIZA                  NUMBER,
    CERTIFICADO                 NUMBER,
    -- Solicitud, inmueble y arrendatario
    DESTINO_INMUEBLE            VARCHAR2(1),
    DESCRIPCION_DESTINO         VARCHAR2(100),
    TIPO_INMUEBLE               VARCHAR2(2),
    DESCRIPCION_TIPO            VARCHAR2(100),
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
    AMPARO_DESCRIPCION          VARCHAR2(100),
    AMPARO_MODIFICA_VALORES     VARCHAR2(1),
    AMPARO_LIMITACION           VARCHAR2(1),
    AMPARO_TIPO                 VARCHAR2(1),
    AMPARO_TARIFICACION_EXTERNA VARCHAR2(1),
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
