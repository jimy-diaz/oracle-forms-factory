CREATE OR REPLACE PACKAGE ADMSISA.PKG_NVDDES_SLCTDES AS
  /*
    Paquete: PKG_NVDDES_SLCTDES
    Proposito: novedades de solicitudes de estudio de arrendamiento (SLCTDES_ESTDIOS):
               ampliacion de canon (AC) y traslado de poliza (TS), mas consulta de inmobiliaria.
    Contrato: la capa publica nunca propaga excepciones; siempre retorna codigo, estado,
              categoria y mensaje saneado. El detalle tecnico solo va al log.
    Transaccion: se validan todas las reglas sin escribir; la persistencia es atomica
                 (COMMIT al final, ROLLBACK ante cualquier error).
  */

  ---------------------------------------------------------------------------
  -- Tipos publicos
  ---------------------------------------------------------------------------

  -- Lista de subcodigos de resultado (numericos)
  TYPE T_LISTA_SUBCODIGOS IS TABLE OF NUMBER;

  -- Lista de tipos o estados (alfanumericos)
  TYPE T_LISTA_TIPOS IS TABLE OF VARCHAR2(10);

  ---------------------------------------------------------------------------
  -- Constantes de negocio
  ---------------------------------------------------------------------------

  C_NOVEDAD_AC                  CONSTANT VARCHAR2(2) := 'AC';   -- Tipo de novedad ampliacion de canon
  C_NOVEDAD_TS                  CONSTANT VARCHAR2(2) := 'TS';   -- Tipo de novedad traslado
  C_SUCURSAL_DEFAULT            CONSTANT VARCHAR2(5) := '2501'; -- Sucursal por defecto (DA-11)
  C_PUNTO_ATENCION_DEFAULT      CONSTANT VARCHAR2(3) := '01';   -- Punto de atencion por defecto
  C_CIA_DEFAULT                 CONSTANT VARCHAR2(2) := '40';   -- Compania por defecto y de RLCION_RCBOS_CJA
  C_CIA_INVSA_DEFAULT           CONSTANT VARCHAR2(2) := '42';   -- Compania INVESA: recibo y tesoreria
  C_RAMO_DEFAULT                CONSTANT VARCHAR2(2) := '12';   -- Ramo por defecto; filtro de PLZAS (DA-09)
  C_CLASE_DEFAULT               CONSTANT VARCHAR2(2) := '00';   -- Clase por defecto; filtro de PLZAS (DA-09)
  C_ACTIVIDAD_DEFAULT           CONSTANT NUMBER      := 1;      -- Actividad por defecto del documento Tronador
  C_POLIZA_DEFAULT              CONSTANT NUMBER      := 999;    -- Poliza origen 999: conserva resultado y no cuenta como traslado
  C_POLIZA_INMOBILIARIA_483     CONSTANT NUMBER      := 483;    -- Poliza origen inmobiliaria que se notifica (1022)
  C_POLIZA_BROKER_1993          CONSTANT NUMBER      := 1993;   -- Poliza origen de broker (1023)
  C_POLIZA_BROKER_1994          CONSTANT NUMBER      := 1994;   -- Poliza origen de broker (1023)
  C_POLIZA_BROKER_1995          CONSTANT NUMBER      := 1995;   -- Poliza origen de broker (1023)
  C_DESCONTAR_LIQUIDACION       CONSTANT VARCHAR2(1) := 'S';    -- 'S' sin cobro (descuento = estudio, concepto DES); 'N' cobro
  C_CONCEPTO_DESCUENTO          CONSTANT VARCHAR2(3) := 'DES';  -- Concepto de descuento por defecto
  C_CONCEPTO_VPM                CONSTANT VARCHAR2(3) := 'VPM';  -- Menor valor pagado: liquidacion = estudio - descuento
  C_CONCEPTO_MPV                CONSTANT VARCHAR2(3) := 'MPV';  -- Mayor valor pagado: liquidacion = estudio + descuento
  C_CONCEPTO_ESTUDIO            CONSTANT VARCHAR2(3) := 'PSE';  -- Concepto de recaudo del estudio
  C_CONCEPTO_IVA_RECIBO         CONSTANT VARCHAR2(4) := 'IVAS'; -- Concepto de IVA del recibo
  C_IMPUESTO_IVA                CONSTANT VARCHAR2(3) := 'IVA';  -- Codigo del impuesto IVA en IMPSTOS
  C_REGION_NACIONAL             CONSTANT VARCHAR2(4) := '0000'; -- Region nacional de IMPSTOS
  C_PORC_MAX_INCREMENTO         CONSTANT NUMBER      := 20;     -- Incremento maximo canon+cuota sin aplazar (%)
  C_RELACION_CUOTA_CANON        CONSTANT NUMBER      := 0.5;    -- Si cuota/canon >= 0.5 la base es canon + cuota
  C_MESES_MAX_RADICACION        CONSTANT NUMBER      := 3;      -- Antiguedad maxima de la radicacion en meses
  C_MAX_TRASLADOS               CONSTANT NUMBER      := 2;      -- Maximo de traslados completados por solicitud
  C_TOLERANCIA_ESTUDIO          CONSTANT NUMBER      := 10;     -- Diferencias de estudio entre 1 y 10 se tratan como 0
  C_TIPO_RESULTADO_APROBADO     CONSTANT VARCHAR2(2) := '01';   -- Tipo de resultado aprobado
  C_TIPO_RESULTADO_APLAZADO     CONSTANT VARCHAR2(2) := '02';   -- Tipo de resultado aplazado
  C_SUBCDGO_TRASLADO_OK         CONSTANT NUMBER      := 189;    -- Subcodigo 02-189 del traslado ejecutado (1024)
  C_SUBCDGO_INCREMENTO          CONSTANT NUMBER      := 190;    -- Subcodigo 02-190 aplazamiento por incremento > 20%
  C_SUBCDGO_LMI                 CONSTANT NUMBER      := 191;    -- Subcodigo 02-191 aplazamiento por limite de indemnizacion
  C_SUBCDGS_APLAZ_TS            CONSTANT T_LISTA_SUBCODIGOS := T_LISTA_SUBCODIGOS(18, 59, 121, 122); -- Subcodigos 02 que permiten el traslado
  C_SUCURSAL_CODIGOS_RESULTADO  CONSTANT VARCHAR2(5) := '2501'; -- Sucursal del catalogo CDGOS_RSLTDS (CRE_SUC_CDGO)
  C_MARCA_DEFINITIVO            CONSTANT VARCHAR2(1) := 'D';    -- Marca de resultado definitivo
  C_MARCA_PROVISIONAL           CONSTANT VARCHAR2(1) := 'P';    -- Marca de resultado provisional del reestudio
  C_ANALISTA_DEFINITIVO         CONSTANT VARCHAR2(3) := '999';  -- Analista asignado al resultado definitivo
  C_TIPO_SOLICITUD_REESTUDIO    CONSTANT VARCHAR2(2) := 'RE';   -- SES_TPO_SLCTUD durante el reestudio
  C_TIPOS_SIN_ESTUDIO           CONSTANT T_LISTA_TIPOS := T_LISTA_TIPOS('IN', 'IP', 'PR', 'AJ'); -- Tipos con estudio 0
  C_TIPO_SOLICITUD_INDUCCION    CONSTANT VARCHAR2(2) := 'IN';   -- Con tipo IN no se genera recibo
  C_MODULO_PRMTROS              CONSTANT VARCHAR2(1) := '6';    -- Modulo de PRMTROS (PAR_MDLO)
  C_CODIGO_PRMTROS_OFICINA      CONSTANT VARCHAR2(1) := '2';    -- Codigo PRMTROS de oficina (valor en PAR_RFRNCIA)
  C_CODIGO_PRMTROS_CIUDAD       CONSTANT VARCHAR2(1) := '3';    -- Codigo PRMTROS de ciudad (valor en PAR_RFRNCIA)
  C_TIPO_CONVERSION_TRONADOR    CONSTANT VARCHAR2(3) := 'RAR';  -- Tipo de conversion en CNVRSION_TRNDOR
  C_DOMINIO_SECUENCIA           CONSTANT VARCHAR2(10) := 'SECUENCIA'; -- Dominio CG_REF_CODES de la secuencia (sucursal || compania)
  C_DOMINIO_CONCEP_TESORERIA    CONSTANT VARCHAR2(20) := 'CONCEP_TESORERIA'; -- Dominio CG_REF_CODES del concepto de tesoreria
  C_DOCUMENTO_RECIBO_CAJA       CONSTANT VARCHAR2(20) := 'Recibo Caja'; -- Documento para NUMERACIONR.TRAE_SECUENCIA
  C_CODIGO_COBRO_ESTUDIO        CONSTANT VARCHAR2(2) := '70';   -- Codigo de cobro del recibo de estudio
  C_TIPO_RECIBO                 CONSTANT VARCHAR2(1) := 'R';    -- Tipo de recibo de caja
  C_ESTADO_RECIBO_TRAMITADO     CONSTANT VARCHAR2(1) := 'T';    -- Estado inicial del recibo
  C_TIPO_DOCUMENTO_TRONADOR     CONSTANT VARCHAR2(1) := 'E';    -- Tipo de documento enviado a Tronador
  C_MAX_LONG_DESCRIPCION        CONSTANT NUMBER      := 200;    -- Longitud maxima de la descripcion del documento Tronador
  C_PARAM_FCTRCN_CIA            CONSTANT NUMBER      := 7;      -- COD_CIA de PRMTRS_FCTRCN para el umbral de nota credito
  C_PARAM_FCTRCN_CODIGO         CONSTANT NUMBER      := 1;      -- CODIGO de PRMTRS_FCTRCN para el umbral de nota credito
  C_TIPO_POLIZA_COLECTIVA       CONSTANT VARCHAR2(1) := 'C';    -- POL_TPOPLZA de polizas colectivas
  C_ESTADOS_POLIZA_ACTUAL       CONSTANT T_LISTA_TIPOS := T_LISTA_TIPOS('V', 'R', 'T'); -- Estados vigentes de la poliza actual
  C_ESTADOS_POLIZA_DESTINO      CONSTANT T_LISTA_TIPOS := T_LISTA_TIPOS('V', 'T');      -- Estados vigentes de la poliza destino

  ---------------------------------------------------------------------------
  -- Codigos de resultado
  ---------------------------------------------------------------------------

  C_OK                          CONSTANT PLS_INTEGER := 0;    -- OK, HTTP 200: operacion ejecutada correctamente
  C_ERR_SOLICITUD_NO_EXISTE     CONSTANT PLS_INTEGER := 1001; -- NO_ENCONTRADO, HTTP 404: solicitud nula o inexistente
  C_ERR_PUNTO_ATENCION_NULO     CONSTANT PLS_INTEGER := 1002; -- VALIDACION, HTTP 400: salvaguarda de punto de atencion nulo
  C_ERR_POLIZA_NO_VIGENTE       CONSTANT PLS_INTEGER := 1003; -- CONFLICTO, HTTP 409: poliza actual no vigente (V, R, T)
  C_ERR_AC_CAMBIO_POLIZA        CONSTANT PLS_INTEGER := 1004; -- VALIDACION, HTTP 400: AC no permite cambiar de poliza
  C_ERR_CANON_OBLIGATORIO       CONSTANT PLS_INTEGER := 1005; -- VALIDACION, HTTP 400: en AC el canon es obligatorio y mayor a cero
  C_ERR_POLIZA_DESTINO          CONSTANT PLS_INTEGER := 1007; -- VALIDACION, HTTP 400: poliza destino nula o inexistente (TS)
  C_ERR_POLIZA_DESTINO_NO_VIGENTE CONSTANT PLS_INTEGER := 1008; -- CONFLICTO, HTTP 409: poliza destino no vigente (V, T)
  C_ERR_LIQUIDACION_NEGATIVA    CONSTANT PLS_INTEGER := 1009; -- VALIDACION, HTTP 422: liquidacion negativa (solo con interruptor 'N')
  C_ERR_SIN_ARRENDATARIOS       CONSTANT PLS_INTEGER := 1010; -- CONFLICTO, HTTP 409: sin arrendatarios vigentes o sin tipo de arrendatario
  C_ERR_SIN_TARIFA_ESTUDIO      CONSTANT PLS_INTEGER := 1011; -- CONFLICTO, HTTP 409: sin valor estipulado de estudio (RN-39)
  C_ERR_PARAMETRO_INVALIDO      CONSTANT PLS_INTEGER := 1012; -- VALIDACION, HTTP 400: tipo de novedad, grupo, conversion Tronador o poliza invalida
  C_ERR_SIN_RESULTADO_PREVIO    CONSTANT PLS_INTEGER := 1013; -- CONFLICTO, HTTP 409: sin resultado de estudio previo
  C_ERR_DIRECCION_FORMATO       CONSTANT PLS_INTEGER := 1014; -- VALIDACION, HTTP 400: direccion urbana no cumple estandarizacion (TS)
  C_ERR_DIVPOL_INVALIDO         CONSTANT PLS_INTEGER := 1015; -- VALIDACION, HTTP 400: ciudad inexistente o ausente con DIRECCION (TS)
  C_ERR_TS_NO_APROBADA          CONSTANT PLS_INTEGER := 1017; -- CONFLICTO, HTTP 409: el resultado no permite el traslado (RN-APR)
  C_ERR_RADICACION_VENCIDA      CONSTANT PLS_INTEGER := 1018; -- CONFLICTO, HTTP 409: la radicacion supera 3 meses
  C_ERR_MAX_TRASLADOS           CONSTANT PLS_INTEGER := 1019; -- CONFLICTO, HTTP 409: ya tiene 2 traslados completados
  C_APLZ_INCREMENTO_20          CONSTANT PLS_INTEGER := 1020; -- CONFLICTO, HTTP 409: incremento > 20%, se aplaza 02-190
  C_APLZ_LMI                    CONSTANT PLS_INTEGER := 1021; -- CONFLICTO, HTTP 409: limite de indemnizacion > 0 en TS, se aplaza 02-191
  C_NTF_POLIZA_INMOBILIARIA     CONSTANT PLS_INTEGER := 1022; -- NOTIFICACION, HTTP 409: poliza origen 483, notificar a inmobiliaria
  C_NTF_POLIZA_BROKER           CONSTANT PLS_INTEGER := 1023; -- NOTIFICACION, HTTP 409: poliza origen de broker, notificar al broker
  C_APLZ_TRASLADO_EJECUTADO     CONSTANT PLS_INTEGER := 1024; -- OK, HTTP 200: traslado ejecutado con resultado 02-189
  C_APLZ_INCREMENTO_LMI         CONSTANT PLS_INTEGER := 1025; -- CONFLICTO, HTTP 409: incremento > 20% y LMI > 0, se aplaza 02-190 + 02-191
  C_ERR_AC_NO_APROBADA          CONSTANT PLS_INTEGER := 1026; -- CONFLICTO, HTTP 409: AC exige ultimo resultado aprobado tipo 01
  C_ERR_SOLICITUD_ASEGURADA     CONSTANT PLS_INTEGER := 1027; -- CONFLICTO, HTTP 409: solicitud ya asegurada como riesgo vigente
  C_ERR_POLIZA_CONSULTA_NO_EXISTE CONSTANT PLS_INTEGER := 1028; -- NO_ENCONTRADO, HTTP 404: consulta de inmobiliaria, poliza inexistente
  C_ERR_SIN_INMOBILIARIA        CONSTANT PLS_INTEGER := 1029; -- NO_ENCONTRADO, HTTP 404: poliza sin inmobiliaria con nombre registrado
  C_ERR_POLIZA_NO_COLECTIVA     CONSTANT PLS_INTEGER := 1030; -- VALIDACION, HTTP 400: consulta de inmobiliaria, poliza no colectiva
  C_OK_TRASLADO_CONSERVA        CONSTANT PLS_INTEGER := 1031; -- OK, HTTP 200: traslado ejecutado conservando el resultado vigente
  C_ERR_TRONADOR_NO_DISPONIBLE  CONSTANT PLS_INTEGER := 2001; -- DEPENDENCIA, HTTP 503: conexion con Tronador caida (ORA-03114) con cobro
  C_ERR_RECIBO_INCONSISTENTE    CONSTANT PLS_INTEGER := 3001; -- INTERNO, HTTP 500: fallo de numeracion, concepto IVA ausente o recibo sin detalle
  C_ERR_INTERNO                 CONSTANT PLS_INTEGER := 9999; -- INTERNO, HTTP 500: excepcion no controlada, IVA de estudio no configurado, fallo de insercion

  ---------------------------------------------------------------------------
  -- Tipos publicos de entrada y salida
  ---------------------------------------------------------------------------

  -- Resultado de toda operacion publica
  TYPE T_RESULTADO IS RECORD (
    CODIGO              PLS_INTEGER,
    ESTADO              VARCHAR2(20),
    CATEGORIA           VARCHAR2(20),
    MENSAJE             VARCHAR2(500),
    REGLA               VARCHAR2(30),
    NUMERO_LIQUIDACION  NUMBER,
    NUMERO_RECIBO       NUMBER,
    VALOR_LIQUIDACION   NUMBER,
    VALOR_ESTUDIO       NUMBER,
    VALOR_DESCUENTO     NUMBER,
    TIPO_CONCEPTO       VARCHAR2(3)
  );

  -- Entrada: un campo por dato que antes digitaba el usuario en la pantalla
  TYPE T_ENTRADA IS RECORD (
    SOLICITUD                NUMBER,          -- Numero de solicitud (SES_NMRO). Obligatorio
    TIPO_NOVEDAD             VARCHAR2(3),     -- AC o TS. Obligatorio
    USUARIO                  VARCHAR2(30),    -- Usuario autenticado. Obligatorio
    CANON                    NUMBER,          -- Canon completo; AC obligatorio y > 0; TS 0/NULL conserva el vigente
    CUOTA_ADMON              NUMBER,          -- Cuota de administracion; NULL => 0; negativa conserva la vigente
    POLIZA_DESTINO           NUMBER,          -- Obligatoria en TS; en AC si difiere de la actual => 1004
    MISMO_GRUPO_EMPRESARIAL  VARCHAR2(1),     -- Solo TS: 'S' o 'N'; NULL => 'N'
    SUCURSAL                 VARCHAR2(5),     -- Sucursal base de ambiente; NULL => C_SUCURSAL_DEFAULT
    PUNTO_ATENCION           VARCHAR2(3),     -- NULL => C_PUNTO_ATENCION_DEFAULT
    VALOR_DESCUENTO          NUMBER,          -- Descuento del consumidor; NULL => 0
    TIPO_CONCEPTO            VARCHAR2(3),     -- DES, VPM, MPV o NULL
    CORRELACION_ID           VARCHAR2(60),    -- Id de correlacion para trazabilidad
    DIRECCION                VARCHAR2(200),   -- Solo TS: direccion del inmueble
    DIVPOL_CODIGO            NUMBER,          -- Codigo Codazzi; obligatorio si llega DIRECCION
    TELEFONO                 NUMBER,          -- Solo TS: telefono del inmueble
    ACTIVIDAD                NUMBER,          -- NULL => C_ACTIVIDAD_DEFAULT
    CIA                      VARCHAR2(2),     -- NULL => C_CIA_DEFAULT
    CIA_INVSA                VARCHAR2(2),     -- NULL => C_CIA_INVSA_DEFAULT
    CIA_TRO                  NUMBER,          -- Compania Tronador; NULL se deriva de CNVRSION_TRNDOR
    AGENCIA_TRO              NUMBER,          -- Agencia Tronador; NULL se deriva de CNVRSION_TRNDOR
    RAMO                     VARCHAR2(2),     -- NULL => C_RAMO_DEFAULT
    CLASE                    VARCHAR2(2),     -- NULL => C_CLASE_DEFAULT
    CIUDAD                   NUMBER,          -- NULL se deriva de PRMTROS (modulo 6, codigo 3)
    OFICINA                  VARCHAR2(2),     -- NULL se deriva de PRMTROS (modulo 6, codigo 2)
    CON_TESO                 VARCHAR2(10)     -- NULL se deriva de CG_REF_CODES (CONCEP_TESORERIA)
  );

  ---------------------------------------------------------------------------
  -- API publica
  ---------------------------------------------------------------------------

  /*
    Ampliacion de canon (AC).
    Origen: requerimiento, secciones 2 y 11.
    @param P_ENTRADA   datos de la novedad; se fuerza TIPO_NOVEDAD = 'AC'
    @param P_RESULTADO resultado de la operacion; nunca se propagan excepciones
  */
  PROCEDURE PRC_AMPLIACION_CANON(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Traslado de poliza (TS).
    Origen: requerimiento, secciones 2 y 11.
    @param P_ENTRADA   datos de la novedad; se fuerza TIPO_NOVEDAD = 'TS'
    @param P_RESULTADO resultado de la operacion; nunca se propagan excepciones
  */
  PROCEDURE PRC_TRASLADO(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Ejecuta la novedad AC o TS segun P_ENTRADA.TIPO_NOVEDAD (otro valor => 1012) y
    entrega el resultado en parametros escalares OUT (contrato JSON de salida).
    Origen: requerimiento, secciones 2 y 11.
    @param P_ENTRADA            datos de la novedad
    @param P_CODIGO             codigo de resultado
    @param P_ESTADO             estado del resultado
    @param P_CATEGORIA          categoria del resultado
    @param P_MENSAJE            mensaje saneado para el consumidor
    @param P_REGLA              regla RN-xx que origina el resultado
    @param P_NUMERO_LIQUIDACION numero de liquidacion generada
    @param P_NUMERO_RECIBO      numero de recibo generado
    @param P_VALOR_LIQUIDACION  valor de la liquidacion
    @param P_VALOR_ESTUDIO      valor del estudio
    @param P_VALOR_DESCUENTO    valor del descuento aplicado
    @param P_TIPO_CONCEPTO      tipo de concepto aplicado (DES, VPM, MPV)
  */
  PROCEDURE PRC_EJECUTAR_NOVEDAD(
    P_ENTRADA            IN  T_ENTRADA,
    P_CODIGO             OUT PLS_INTEGER,
    P_ESTADO             OUT VARCHAR2,
    P_CATEGORIA          OUT VARCHAR2,
    P_MENSAJE            OUT VARCHAR2,
    P_REGLA              OUT VARCHAR2,
    P_NUMERO_LIQUIDACION OUT NUMBER,
    P_NUMERO_RECIBO      OUT NUMBER,
    P_VALOR_LIQUIDACION  OUT NUMBER,
    P_VALOR_ESTUDIO      OUT NUMBER,
    P_VALOR_DESCUENTO    OUT NUMBER,
    P_TIPO_CONCEPTO      OUT VARCHAR2
  );

  /*
    Consulta de solo lectura: valida la poliza y obtiene el nombre de la inmobiliaria
    (tomador de poliza colectiva). Sin COMMIT ni ROLLBACK.
    Origen: requerimiento, secciones 2 y 11.
    @param P_POLIZA       numero de poliza a consultar
    @param P_CODIGO       codigo de resultado
    @param P_ESTADO       estado del resultado
    @param P_CATEGORIA    categoria del resultado
    @param P_MENSAJE      mensaje saneado para el consumidor
    @param P_INMOBILIARIA nombre de la inmobiliaria
  */
  PROCEDURE PRC_CONSULTAR_INMOBILIARIA(
    P_POLIZA       IN  NUMBER,
    P_CODIGO       OUT NUMBER,
    P_ESTADO       OUT VARCHAR2,
    P_CATEGORIA    OUT VARCHAR2,
    P_MENSAJE      OUT VARCHAR2,
    P_INMOBILIARIA OUT VARCHAR2
  );

END PKG_NVDDES_SLCTDES;
/
