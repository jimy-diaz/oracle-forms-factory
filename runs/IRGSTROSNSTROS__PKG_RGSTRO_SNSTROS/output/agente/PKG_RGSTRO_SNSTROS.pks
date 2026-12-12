CREATE OR REPLACE PACKAGE ADMSISA.PKG_RGSTRO_SNSTROS AS
  /*
    Paquete de registro de siniestros de arrendamientos (forma IRGSTROSNSTROS).
    Expone cuatro operaciones publicas: consultar solicitud, registrar siniestro,
    anular siniestro y borrar concepto. Ninguna propaga excepciones: todas devuelven
    T_RESULTADO por parametro OUT. Las que escriben validan todo antes de persistir,
    hacen un unico COMMIT al final y ROLLBACK ante error (si P_CONFIRMAR es TRUE).
    La logica de liquidacion y aumentos pertenece a PKG_LQDCN_SNSTROS (DA-01).
  */

  -- Configuracion (DA-14)
  C_CNF_RAMO                       CONSTANT VARCHAR2(2) := '12';   -- Ramo arrendamientos.
  C_CNF_CLASE_POLIZA               CONSTANT VARCHAR2(2) := '00';   -- Clase de poliza.
  C_CNF_DESEMPLEO_COMPANIA         CONSTANT NUMBER := 3;           -- Compania de desempleo.
  C_CNF_DESEMPLEO_SECCION          CONSTANT NUMBER := 33;          -- Seccion de desempleo.
  C_CNF_DESEMPLEO_RAMO             CONSTANT NUMBER := 506;         -- Ramo de desempleo.
  C_CNF_ROL_EXCEPCION              CONSTANT VARCHAR2(2) := '9';    -- Rol exceptuado del recorte de periodos.
  C_CNF_SOLICITUD_EXCEPCION_DESDE  CONSTANT NUMBER := 1900000;     -- Inicio del rango exceptuado.
  C_CNF_SOLICITUD_EXCEPCION_HASTA  CONSTANT NUMBER := 1930000;     -- Fin del rango exceptuado.

  -- Constantes de negocio
  C_AMPARO_BASICO                  CONSTANT VARCHAR2(2) := '01';   -- Amparo basico.
  C_AMPARO_ADICIONAL_04            CONSTANT VARCHAR2(2) := '04';   -- Amparo adicional vigente.
  C_AMPARO_ADICIONAL_05            CONSTANT VARCHAR2(2) := '05';   -- Amparo adicional vigente.
  C_AMPARO_NO_VIGENTE_02           CONSTANT VARCHAR2(2) := '02';   -- Amparo no vigente para siniestro.
  C_AMPARO_NO_VIGENTE_03           CONSTANT VARCHAR2(2) := '03';   -- Amparo no vigente para siniestro.
  C_TPO_AMPARO_BASICO              CONSTANT VARCHAR2(1) := 'B';    -- APR_TPO_AMPARO del basico.
  C_ESTDO_AMPARO_PRODUCTO_VIGENTE  CONSTANT VARCHAR2(1) := 'V';    -- APR_ESTDO_AMPARO vigente.
  C_CONCEPTO_CANON                 CONSTANT VARCHAR2(4) := '01';   -- Concepto canon.
  C_CONCEPTO_CUOTA                 CONSTANT VARCHAR2(4) := '02';   -- Concepto cuota.
  C_CONCEPTO_RECUP_CANON           CONSTANT VARCHAR2(4) := 'RE01'; -- Recuperacion por desfase del canon.
  C_CONCEPTO_RECUP_CUOTA           CONSTANT VARCHAR2(4) := 'RE02'; -- Recuperacion por desfase de la cuota.
  C_CONCEPTO_RECUP_MENSUAL_CANON   CONSTANT VARCHAR2(4) := 'RM01'; -- Recuperacion mensual del canon.
  C_CONCEPTO_RECUP_MENSUAL_CUOTA   CONSTANT VARCHAR2(4) := 'RM02'; -- Recuperacion mensual de la cuota.
  C_TPO_VLOR_SINIESTRO             CONSTANT VARCHAR2(1) := 'S';    -- VPR_TPO_VLOR siniestro.
  C_TPO_VLOR_RECUPERACION          CONSTANT VARCHAR2(1) := 'R';    -- VPR_TPO_VLOR recuperacion.
  C_ESTDO_DEUDA_VIGENTE            CONSTANT VARCHAR2(2) := '01';   -- DVA_ESTDO inicial.
  C_ESTDO_DEUDA_ANULADA            CONSTANT VARCHAR2(2) := '04';   -- DVA_ESTDO anulada.
  C_ESTDO_SNSTRO_INICIAL           CONSTANT VARCHAR2(2) := '01';   -- Estado inicial del aviso.
  C_ESTDO_SNSTRO_PAGOS_EFECTUADOS  CONSTANT VARCHAR2(2) := '02';   -- Estado que impide anular.
  C_ESTDO_SNSTRO_ANULADO           CONSTANT VARCHAR2(2) := '06';   -- Estado de aviso anulado.
  C_ESTDO_PGO_INICIAL              CONSTANT VARCHAR2(2) := '00';   -- Estado de pago inicial.
  C_ESTDO_PGO_ANULADO              CONSTANT VARCHAR2(2) := '02';   -- Estado de pago anulado.
  C_ESTDO_PGO_OBJETADO             CONSTANT VARCHAR2(2) := '03';   -- Estado de pago objetado.
  C_ESTDO_SNSTRO_OBJETADO          CONSTANT VARCHAR2(2) := '09';   -- Estado de siniestro objetado.
  C_TPO_CBRNZA_INICIAL             CONSTANT VARCHAR2(1) := 'C';    -- Tipo de cobranza inicial.
  C_CAUSA_DEFECTO                  CONSTANT VARCHAR2(2) := '01';   -- Causa por defecto.
  C_ESTDO_AMPARO_INICIAL           CONSTANT VARCHAR2(2) := '02';   -- AMS_ESTDO inicial.
  C_ESTDO_VALOR_INICIAL            CONSTANT VARCHAR2(2) := '02';   -- VSN_ESTDO inicial.
  C_LQDCION_VALOR                  CONSTANT VARCHAR2(2) := '02';   -- VSN_LQDCION por defecto.
  C_ESTDO_LQDCION_PAGADA           CONSTANT VARCHAR2(2) := '03';   -- LQT_ESTDO_LQDCION pagada.
  C_ESTDO_LQDCION_ANULADA          CONSTANT VARCHAR2(2) := '02';   -- LQT_ESTDO_LQDCION anulada.
  C_ESTDO_COBRANZA_ANULADA         CONSTANT VARCHAR2(2) := '03';   -- CSC_ESTDO_CBRANZA anulado.
  C_DSCRPCION_AUMENTO              CONSTANT VARCHAR2(1) := 'A';    -- Marca de aviso con aumento.
  C_MARCA_DESEMPLEO                CONSTANT VARCHAR2(1) := 'D';    -- Marca de poliza de desempleo.
  C_TPO_POLIZA_INDIVIDUAL          CONSTANT VARCHAR2(1) := 'I';    -- POL_TPOPLZA individual.
  C_TPO_POLIZA_RESERVA             CONSTANT VARCHAR2(1) := 'C';    -- POL_TPOPLZA que genera reserva.
  C_TPO_TARIFA_MENSUAL             CONSTANT VARCHAR2(1) := 'M';    -- TAP_TPO_TSA mensual.
  C_TPO_TARIFA_DEFECTO             CONSTANT VARCHAR2(1) := 'U';    -- Tarifa asumida si no existe.
  C_TPO_NIT_PRINCIPAL              CONSTANT VARCHAR2(1) := 'P';    -- Arrendatario principal.
  C_TPO_NIT_INQUILINO              CONSTANT VARCHAR2(1) := 'I';    -- Inquilino.
  C_TPO_DIRECCION_ESTUDIO          CONSTANT VARCHAR2(1) := 'E';    -- DI_TPO_DRCCION estudio.
  C_TPO_DIRECCION_RIESGO           CONSTANT VARCHAR2(1) := 'R';    -- DI_TPO_DRCCION riesgo.
  C_AREA_ARCHIVO                   CONSTANT VARCHAR2(2) := '14';   -- Area de archivo en SLCTDES_ENVIAR_AREAS.
  C_PARAM_MODULO_CIUDAD            CONSTANT VARCHAR2(2) := '6';    -- PAR_MDLO de la ciudad principal.
  C_PARAM_CODIGO_CIUDAD            CONSTANT VARCHAR2(2) := '3';    -- PAR_CDGO de la ciudad principal.
  C_FORMA_DESOCUPACION             CONSTANT VARCHAR2(10) := 'IDSCPCION'; -- Forma para FUN_PERMISO_USUARIO.
  C_ORIGEN_DEUDA_GENERADA          CONSTANT VARCHAR2(1) := 'G';    -- VLD_ORGEN generado.
  C_NMRO_PGOS_RECUPERACION         CONSTANT NUMBER := 0;           -- VLD_NMRO_PGOS de RE01/RE02 (RN-080).
  C_NMRO_PGOS_CONCEPTO             CONSTANT NUMBER := 1;           -- VLD_NMRO_PGOS de FU_ACTUALIZA_DEUDA (RN-NEW-99).
  C_NMRO_PGOS_FALTANTE             CONSTANT NUMBER := 2;           -- VLD_NMRO_PGOS de conceptos faltantes (RN-178).
  C_DIAS_MORA_MAXIMOS              CONSTANT NUMBER := 180;         -- Antiguedad maxima de la mora (RN-022).
  C_DIAS_MES_COMERCIAL             CONSTANT NUMBER := 30;          -- Dias de un periodo.
  C_MAX_PERIODOS_INDEMNIZABLES     CONSTANT NUMBER := 2;           -- Maximo de periodos indemnizables (RN-128).
  C_PERIODOS_DEFECTO               CONSTANT NUMBER := 2;           -- GLOBAL.PERIODOS por defecto (RN-111).
  C_MESES_MINIMOS_ENTRE_SINIESTROS_DESEMPLEO CONSTANT NUMBER := 6; -- RN-037-B.
  C_DIA_CORTE_FRACCIONADO          CONSTANT NUMBER := 15;          -- Dia de corte del siniestro fraccionado (RN-128-B).
  C_PARAM_OBJECION_TIPO            CONSTANT VARCHAR2(2) := '03';   -- Parametro de PKG_OBJETAR_SUBSANAR (RN-163).
  C_PARAM_OBJECION_OBJETA          CONSTANT VARCHAR2(1) := 'S';    -- Parametro OBJETA (RN-163).

  -- Codigos de resultado
  C_OK                                CONSTANT PLS_INTEGER := 0;    -- OK, HTTP 200.
  C_ERR_ENTRADA_INVALIDA              CONSTANT PLS_INTEGER := 1001; -- VALIDACION, 400: campo obligatorio ausente o fuera de rango.
  C_ERR_SOLICITUD_INVALIDA            CONSTANT PLS_INTEGER := 1002; -- VALIDACION, 400: solicitud invalida.
  C_ERR_SOLICITUD_NO_ESTUDIADA        CONSTANT PLS_INTEGER := 1003; -- VALIDACION, 400: sin arrendatario o nunca estudiada.
  C_ERR_POLIZA_OTRA_SUCURSAL          CONSTANT PLS_INTEGER := 1004; -- VALIDACION, 400: poliza de otra sucursal o sin vigencia en SIMON.
  C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE  CONSTANT PLS_INTEGER := 1005; -- VALIDACION, 400: poliza individual no vigente.
  C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO    CONSTANT PLS_INTEGER := 1006; -- VALIDACION, 400: poliza individual sin primas canceladas.
  C_ERR_ARRENDATARIO_NO_EXISTE        CONSTANT PLS_INTEGER := 1007; -- NO_ENCONTRADO, 404: el arrendatario no existe.
  C_ERR_POLIZA_PROVISORIA             CONSTANT PLS_INTEGER := 1008; -- VALIDACION, 400: poliza provisoria.
  C_ERR_POLIZA_ANULADA                CONSTANT PLS_INTEGER := 1009; -- VALIDACION, 400: poliza anulada.
  C_ERR_FECHA_AVISO_FUTURA            CONSTANT PLS_INTEGER := 1010; -- VALIDACION, 400: fecha de aviso mayor a la actual.
  C_ERR_FECHA_VIGENCIA_INDIVIDUAL     CONSTANT PLS_INTEGER := 1011; -- VALIDACION, 400: rango de cobro incompatible con fin de vigencia.
  C_ERR_MORA_MUY_ANTIGUA              CONSTANT PLS_INTEGER := 1012; -- VALIDACION, 400: mora anterior a 180 dias.
  C_ERR_MORA_MAYOR_AVISO              CONSTANT PLS_INTEGER := 1013; -- VALIDACION, 400: mora posterior a la fecha de aviso.
  C_ERR_MORA_ANTERIOR_INGRESO         CONSTANT PLS_INTEGER := 1014; -- VALIDACION, 400: mora anterior al ingreso al seguro.
  C_ERR_FECHA_PAGO_NO_ENCONTRADA      CONSTANT PLS_INTEGER := 1015; -- VALIDACION, 400: fecha de pago no encontrada.
  C_ERR_DIA_MORA_DIFERENTE_VIGENCIA   CONSTANT PLS_INTEGER := 1016; -- VALIDACION, 400: dia de mora distinto al de vigencia SIMON.
  C_ERR_FECHA_AVISO_DIFERENTE         CONSTANT PLS_INTEGER := 1017; -- VALIDACION, 400: fecha de aviso distinta a la digitada.
  C_ERR_FECHA_DESDE_LIQUIDACION       CONSTANT PLS_INTEGER := 1018; -- VALIDACION, 400: fecha desde de liquidacion distinta a la mora.
  C_ERR_AMPARO_NO_VIGENTE             CONSTANT PLS_INTEGER := 1019; -- VALIDACION, 400: amparo 02 o 03 no vigente para siniestro.
  C_ERR_AMPARO_NO_EXISTE              CONSTANT PLS_INTEGER := 1020; -- NO_ENCONTRADO, 404: amparo inexistente o no vigente en producto.
  C_ERR_INMUEBLE_NO_DESOCUPADO        CONSTANT PLS_INTEGER := 1021; -- VALIDACION, 400: amparo adicional exige inmueble desocupado.
  C_ERR_CONCEPTO_NO_EXISTE            CONSTANT PLS_INTEGER := 1022; -- NO_ENCONTRADO, 404: concepto inexistente o no permitido.
  C_ERR_CONCEPTO_YA_REGISTRADO        CONSTANT PLS_INTEGER := 1023; -- CONFLICTO, 409: concepto registrado en otro aviso de la misma mora.
  C_ERR_RECUPERACION_POLIZA_NO_SIMON  CONSTANT PLS_INTEGER := 1024; -- VALIDACION, 400: poliza no SIMON no admite recuperacion.
  C_ERR_RECUPERACION_DESEMPLEO        CONSTANT PLS_INTEGER := 1025; -- VALIDACION, 400: poliza de desempleo no admite recuperacion.
  C_ERR_RECUPERACION_EN_CERO          CONSTANT PLS_INTEGER := 1026; -- VALIDACION, 400: recuperacion con avisado en cero.
  C_ERR_FECHA_DESDE_CONCEPTO          CONSTANT PLS_INTEGER := 1027; -- VALIDACION, 400: fecha desde del concepto invalida.
  C_ERR_FECHA_HASTA_CONCEPTO          CONSTANT PLS_INTEGER := 1028; -- VALIDACION, 400: fecha hasta del concepto invalida.
  C_ERR_SIN_RECUPERACION_MENSUAL      CONSTANT PLS_INTEGER := 1029; -- VALIDACION, 400: concepto sin recuperacion mensual base.
  C_ERR_PERIODOS_INVALIDOS            CONSTANT PLS_INTEGER := 1030; -- VALIDACION, 400: periodos deben ser mayores que cero (RN-NEW-103).
  C_ERR_VALORES_EN_CERO               CONSTANT PLS_INTEGER := 1031; -- VALIDACION, 400: avisado y constituido en cero.
  C_ERR_CAUSA_NO_EXISTE               CONSTANT PLS_INTEGER := 1032; -- NO_ENCONTRADO, 404: causa inexistente para el ramo.
  C_ERR_DIRECCION_INMUEBLE            CONSTANT PLS_INTEGER := 1033; -- VALIDACION, 400: direccion del inmueble requerida (RN-236).
  C_ERR_PERIODOS_FRACCIONADO          CONSTANT PLS_INTEGER := 1034; -- VALIDACION, 422: periodos no recortables en siniestro fraccionado.
  C_ERR_FECHA_RETIRO_NO_ENCONTRADA    CONSTANT PLS_INTEGER := 1035; -- NO_ENCONTRADO, 404: sin fecha de retiro del riesgo.
  C_ERR_SIN_CONCEPTOS                 CONSTANT PLS_INTEGER := 1036; -- VALIDACION, 400: el siniestro no puede quedar sin conceptos (RN-NEW-104).
  C_ERR_SIN_VALOR_AVISADO_BASICO      CONSTANT PLS_INTEGER := 1037; -- VALIDACION, 400: sin valor avisado del amparo basico.
  C_ERR_AVISO_SIN_AMPARO_BASICO       CONSTANT PLS_INTEGER := 1038; -- VALIDACION, 400: aviso sin amparo 01 o deuda sin fecha de desocupacion.
  C_ERR_CAMPOS_NO_MODIFICABLES        CONSTANT PLS_INTEGER := 1039; -- VALIDACION, 400: poliza o ramo de un aviso no se modifican.
  C_ERR_SINIESTRO_DOBLE               CONSTANT PLS_INTEGER := 1101; -- CONFLICTO, 409: siniestro doblemente reportado.
  C_ERR_SINIESTRO_YA_EXISTE           CONSTANT PLS_INTEGER := 1102; -- CONFLICTO, 409: ya existe siniestro con la solicitud y mora.
  C_ERR_MORA_MAS_RECIENTE             CONSTANT PLS_INTEGER := 1103; -- CONFLICTO, 409: existe siniestro con mora mas reciente.
  C_ERR_RANGO_YA_PAGADO               CONSTANT PLS_INTEGER := 1104; -- CONFLICTO, 409: rango de mora pagado en otro siniestro.
  C_ERR_ABONOS_INQUILINO              CONSTANT PLS_INTEGER := 1105; -- CONFLICTO, 409: inquilino con abonos, no se anula.
  C_ERR_PAGOS_INMOBILIARIA            CONSTANT PLS_INTEGER := 1106; -- CONFLICTO, 409: pagos a la inmobiliaria, no se anula.
  C_ERR_PAGOS_EFECTUADOS              CONSTANT PLS_INTEGER := 1107; -- CONFLICTO, 409: siniestro con pagos efectuados.
  C_ERR_SINIESTRO_OBJETADO            CONSTANT PLS_INTEGER := 1108; -- CONFLICTO, 409: siniestro objetado, no se borra el concepto.
  C_ERR_CONCEPTO_EN_RECIBO            CONSTANT PLS_INTEGER := 1109; -- CONFLICTO, 409: concepto en recibo de caja.
  C_ERR_SIN_ARRENDATARIOS_DEUDA       CONSTANT PLS_INTEGER := 1110; -- CONFLICTO, 409: sin arrendatarios asociados a la deuda.
  C_ERR_REGISTRO_DUPLICADO            CONSTANT PLS_INTEGER := 1111; -- CONFLICTO, 409: violacion de llave primaria.
  C_ERR_BORRADO_CON_HIJOS             CONSTANT PLS_INTEGER := 1112; -- CONFLICTO, 409: registro con dependientes.
  C_ERR_RAMO_NO_EXISTE                CONSTANT PLS_INTEGER := 1113; -- NO_ENCONTRADO, 404: el ramo no existe.
  C_ERR_ERROR_BD_USUARIO              CONSTANT PLS_INTEGER := 1114; -- CONFLICTO, 409: error de negocio de un trigger o rutina (ORA-20000 a 20999).
  C_ERR_SINIESTRO_NO_EXISTE           CONSTANT PLS_INTEGER := 1201; -- NO_ENCONTRADO, 404: el siniestro no existe.
  C_ERR_FECHA_AUMENTO_RIESGO          CONSTANT PLS_INTEGER := 1202; -- NO_ENCONTRADO, 404: sin fecha de aumento del riesgo.
  C_ERR_PARAMETRO_CIUDAD              CONSTANT PLS_INTEGER := 1203; -- NO_ENCONTRADO, 404: sin parametro de ciudad principal.
  C_ERR_DEUDA_NO_GENERADA             CONSTANT PLS_INTEGER := 1204; -- NO_ENCONTRADO, 404: la deuda no se genero.
  C_ERR_CONSULTA_PERIODO              CONSTANT PLS_INTEGER := 1205; -- NO_ENCONTRADO, 404: error consultando el periodo contable.
  C_ERR_ANULACION_FALLIDA             CONSTANT PLS_INTEGER := 1301; -- VALIDACION, 422: fallo un paso de la anulacion.
  C_ERR_CONSECUTIVO_SINIESTRO         CONSTANT PLS_INTEGER := 1302; -- VALIDACION, 422: error en el consecutivo del siniestro.
  C_ERR_RESERVA                       CONSTANT PLS_INTEGER := 1303; -- VALIDACION, 422: error al ingresar la reserva.
  C_ERR_OBJECION                      CONSTANT PLS_INTEGER := 1304; -- VALIDACION, 422: error al objetar el siniestro.
  C_ERR_LIQUIDACION                   CONSTANT PLS_INTEGER := 1305; -- VALIDACION, 422: rechazo del paquete de liquidacion.
  C_ERR_BORRAR_DEUDA_CONCEPTO         CONSTANT PLS_INTEGER := 1306; -- VALIDACION, 422: no se pudo borrar la deuda del concepto.
  C_ERR_PERSISTENCIA_DESFASE          CONSTANT PLS_INTEGER := 1307; -- VALIDACION, 422: error guardando recuperacion por desfase.
  C_ERR_PERSISTENCIA_ARRENDATARIOS    CONSTANT PLS_INTEGER := 1308; -- VALIDACION, 422: error asociando arrendatarios o direccion.
  C_ERR_PERSISTENCIA_VALORES          CONSTANT PLS_INTEGER := 1309; -- VALIDACION, 422: error guardando valores, aumentos o deuda.
  C_ERR_DEP_PAGO_POLIZA               CONSTANT PLS_INTEGER := 2001; -- DEPENDENCIA, 503: error consultando el pago de la poliza individual.
  C_ERR_DEP_POLIZA_PROVISORIA         CONSTANT PLS_INTEGER := 2002; -- DEPENDENCIA, 503: error consultando si la poliza es provisoria.
  C_ERR_DEP_CONEXION                  CONSTANT PLS_INTEGER := 2003; -- DEPENDENCIA, 503: conexion perdida (ORA-03114).
  C_ERR_CONSULTA_PAGOS_INQUILINO      CONSTANT PLS_INTEGER := 3001; -- INTERNO, 500: error consultando pagos del inquilino.
  C_ERR_CONSULTA_PAGOS_INMOBILIARIA   CONSTANT PLS_INTEGER := 3002; -- INTERNO, 500: error consultando pagos a la inmobiliaria.
  C_ERR_CONSULTA_POLIZA               CONSTANT PLS_INTEGER := 3003; -- INTERNO, 500: error en la consulta de la poliza.
  C_ERR_CONSULTA_VALORES_SEGURO       CONSTANT PLS_INTEGER := 3004; -- INTERNO, 500: error consultando valores del seguro e indemnizaciones.
  C_ERR_PERSISTENCIA_GENERICA         CONSTANT PLS_INTEGER := 3005; -- INTERNO, 500: error no esperado al validar o guardar.
  C_ERR_INTERNO                       CONSTANT PLS_INTEGER := 9999; -- INTERNO, 500: error interno no clasificado.
  C_NTF_SOLICITUD_RETIRADA            CONSTANT PLS_INTEGER := 5001; -- NOTIFICACION, 200: la solicitud se encuentra retirada.
  C_NTF_CAMBIO_ARRENDATARIOS          CONSTANT PLS_INTEGER := 5002; -- NOTIFICACION, 200: cambios de arrendatarios en operacion.
  C_NTF_CONTRATO_REVISADO             CONSTANT PLS_INTEGER := 5003; -- NOTIFICACION, 200: contrato ya revisado y aprobado.
  C_NTF_POLIZA_DESEMPLEO              CONSTANT PLS_INTEGER := 5004; -- NOTIFICACION, 200: solicitud con poliza de desempleo.
  C_NTF_PERIODO_CARENCIA              CONSTANT PLS_INTEGER := 5005; -- NOTIFICACION, 200: solicitud en periodo de carencia.
  C_NTF_OBJETADO_EXISTENTE            CONSTANT PLS_INTEGER := 5006; -- NOTIFICACION, 200: existe siniestro objetado.
  C_NTF_MISMA_MORA                    CONSTANT PLS_INTEGER := 5007; -- NOTIFICACION, 200: existe siniestro con la misma mora.
  C_NTF_ACTUALIZA_MORA                CONSTANT PLS_INTEGER := 5008; -- NOTIFICACION, 200: se actualizara la fecha de mora.
  C_NTF_TARIFA_NO_EXISTE              CONSTANT PLS_INTEGER := 5009; -- NOTIFICACION, 200: la tarifa no existe; se asume U.
  C_NTF_CAUSA_NO_EXISTE               CONSTANT PLS_INTEGER := 5010; -- NOTIFICACION, 200: causa sin descripcion para el ramo.
  C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA CONSTANT PLS_INTEGER := 5011; -- NOTIFICACION, 200: sin direccion de estudio.
  C_NTF_SOLICITUD_NO_EN_SEGURO        CONSTANT PLS_INTEGER := 5012; -- NOTIFICACION, 200: solicitud estudiada, no esta en el seguro.
  C_NTF_SEGURO_NO_VIGENTE_MORA        CONSTANT PLS_INTEGER := 5013; -- NOTIFICACION, 200: seguro no vigente en la mora.
  C_NTF_CAMBIO_PERIODOS_RETIRO        CONSTANT PLS_INTEGER := 5014; -- NOTIFICACION, 200: no puede cambiar periodos por retiro.
  C_NTF_CLIENTE_RESTRINGIDO           CONSTANT PLS_INTEGER := 5015; -- NOTIFICACION, 200: arrendatario restringido.
  C_NTF_OBJETACION_COBERTURA          CONSTANT PLS_INTEGER := 5016; -- NOTIFICACION, 200: siniestro objetado por cobertura de indemnizacion.
  C_NTF_INMUEBLE_DESOCUPADO           CONSTANT PLS_INTEGER := 5017; -- NOTIFICACION, 200: el inmueble ya fue desocupado.
  C_NTF_SIN_PERMISO_DESOCUPAR         CONSTANT PLS_INTEGER := 5018; -- NOTIFICACION, 200: sin permiso para desocupar.
  C_NTF_SOLICITUD_SIN_ESTUDIO         CONSTANT PLS_INTEGER := 5019; -- NOTIFICACION, 200: la solicitud digitada no existe en estudios.
  C_NTF_RESPONSABLE_COBRO_ACTUALIZADO CONSTANT PLS_INTEGER := 5020; -- NOTIFICACION, 200: informacion de ubicacion actualizada.

  -- Tipos publicos
  TYPE T_RESULTADO IS RECORD (
    CODIGO     PLS_INTEGER,
    ESTADO     VARCHAR2(20),
    CATEGORIA  VARCHAR2(20),
    MENSAJE    VARCHAR2(500),
    REGLA      VARCHAR2(20)
  );

  TYPE T_ADVERTENCIA IS RECORD (
    CODIGO   PLS_INTEGER,
    MENSAJE  VARCHAR2(500),
    REGLA    VARCHAR2(20)
  );

  TYPE T_LISTA_ADVERTENCIAS IS TABLE OF T_ADVERTENCIA INDEX BY PLS_INTEGER;

  TYPE T_CONCEPTO IS RECORD (
    CNCPTO_VLOR   VARCHAR2(4),
    PRDOS         NUMBER,
    VLOR_AVSDO    NUMBER,
    VLOR_CNSTTDO  NUMBER,
    FCHA_DSDE     DATE,
    FCHA_HSTA     DATE
  );

  TYPE T_LISTA_CONCEPTOS IS TABLE OF T_CONCEPTO INDEX BY PLS_INTEGER;

  TYPE T_AVISO_CONSULTA IS RECORD (
    NMRO_SNSTRO               NUMBER,
    RAM_CDGO                  VARCHAR2(2),
    NMRO_PLZA                 NUMBER,
    CLSE_PLZA                 VARCHAR2(2),
    FCHA_SNSTRO               DATE,
    FCHA_AVSO                 DATE,
    FCHA_PGO                  DATE,
    PRDO                      VARCHAR2(6),
    CAUSA                     VARCHAR2(2),
    DSCRPCION_CAUSA           VARCHAR2(100),
    ESTDO_SNSTRO              VARCHAR2(2),
    SIGNIFICADO_ESTDO_SNSTRO  VARCHAR2(100),
    ESTDO_PGO                 VARCHAR2(2),
    SIGNIFICADO_ESTDO_PGO     VARCHAR2(100),
    VLOR_AVSDO                NUMBER,
    VLOR_CNSTTDO              NUMBER
  );

  TYPE T_LISTA_AVISOS IS TABLE OF T_AVISO_CONSULTA INDEX BY PLS_INTEGER;

  TYPE T_ARRENDATARIO_CONSULTA IS RECORD (
    TPO_IDNTFCCION   VARCHAR2(2),
    NMRO_IDNTFCCION  NUMBER,
    NMBRE            VARCHAR2(200),
    TPO_NIT          VARCHAR2(1),
    ORIGEN           VARCHAR2(1)
  );

  TYPE T_LISTA_ARRENDATARIOS IS TABLE OF T_ARRENDATARIO_CONSULTA INDEX BY PLS_INTEGER;

  TYPE T_RIESGO_CONSULTA IS RECORD (
    NMRO_PLZA           NUMBER,
    CLSE_PLZA           VARCHAR2(2),
    RAM_CDGO            VARCHAR2(2),
    CDGO_AMPRO          VARCHAR2(2),
    VLOR_ASGRDO_FLTNTE  NUMBER,
    FCHA_DSDE_ACTUAL    DATE,
    FCHA_HSTA_ACTUAL    DATE,
    ORIGEN              VARCHAR2(1)
  );

  TYPE T_LISTA_RIESGOS IS TABLE OF T_RIESGO_CONSULTA INDEX BY PLS_INTEGER;

  TYPE T_CONCEPTO_CONSULTA IS RECORD (
    CNCPTO_VLOR           VARCHAR2(4),
    DSCRPCION             VARCHAR2(100),
    TPO_VLOR              VARCHAR2(1),
    CDGO_AMPRO            VARCHAR2(2),
    PRDOS                 NUMBER,
    VLOR_AVSDO            NUMBER,
    VLOR_CNSTTDO          NUMBER,
    VLOR_AVSDO_MENSUAL    NUMBER,
    VLOR_CNSTTDO_MENSUAL  NUMBER,
    ASGRDO                NUMBER,
    FCHA_DSDE1            DATE,
    FCHA_HSTA1            DATE,
    DIAS1                 NUMBER,
    VLOR1                 NUMBER,
    FCHA_DSDE2            DATE,
    FCHA_HSTA2            DATE,
    DIAS2                 NUMBER,
    VLOR2                 NUMBER,
    ORIGEN                VARCHAR2(1)
  );

  TYPE T_LISTA_CONCEPTOS_CONSULTA IS TABLE OF T_CONCEPTO_CONSULTA INDEX BY PLS_INTEGER;

  TYPE T_CONSULTA_SOLICITUD IS RECORD (
    PRS_TPO_IDNTFCCION  VARCHAR2(2),
    PRS_NMRO_IDNTFCCION NUMBER,
    PRS_NMBRE           VARCHAR2(200),
    NMRO_PLZA           NUMBER,
    CLSE_PLZA           VARCHAR2(2),
    RAM_CDGO            VARCHAR2(2),
    POLIZA_SIMON        NUMBER,
    TIPO_POLIZA         VARCHAR2(1),
    MARCA_POLIZA        VARCHAR2(1),
    PRDO_CARENCIA       VARCHAR2(2),
    FCHA_AVISO          DATE,
    FCHA_MRA            DATE,
    FCHA_DSDE_COBRO     DATE,
    FCHA_HSTA_COBRO     DATE,
    FCHA_PGO            DATE,
    PRDO_PGO            VARCHAR2(6),
    PERIODOS            NUMBER,
    FCHA_DSCPCION       DATE,
    PUEDE_DESOCUPAR     VARCHAR2(1),
    REQUIERE_DIRECCION  VARCHAR2(1),
    SUM_VLOR_AVSDO      NUMBER,
    SUM_VLOR_CNSTTDO    NUMBER,
    AVISOS              T_LISTA_AVISOS,
    RIESGOS             T_LISTA_RIESGOS,
    CONCEPTOS           T_LISTA_CONCEPTOS_CONSULTA,
    ARRENDATARIOS       T_LISTA_ARRENDATARIOS,
    ADVERTENCIAS        T_LISTA_ADVERTENCIAS
  );

  TYPE T_SALIDA_REGISTRO IS RECORD (
    NMRO_SNSTRO   NUMBER,
    RAM_CDGO      VARCHAR2(2),
    FCHA_MRA      DATE,
    ADVERTENCIAS  T_LISTA_ADVERTENCIAS
  );

  TYPE T_ENTRADA IS RECORD (
    P_USUARIO              VARCHAR2(30),   -- Todas. Obligatorio. Usuario de auditoria (DA-08).
    P_NMRO_SLCTUD          NUMBER,         -- Todas. Obligatorio. Numero de solicitud.
    P_CDGO_SUCURSAL        NUMBER,         -- Consultar y registrar. Obligatorio. Sucursal del consumidor.
    P_CDGO_COMPANIA        NUMBER,         -- Consultar y registrar. Obligatorio. Compania del consumidor.
    P_ROL_USUARIO          VARCHAR2(2),    -- Registrar. Rol para la excepcion de recorte de periodos (RN-129).
    P_FCHA_AVISO           DATE,           -- Consultar (opcional) y registrar alta (obligatoria).
    P_FCHA_MRA             DATE,           -- Registrar, anular y borrar concepto: obligatoria. Consultar: opcional.
    P_NMRO_SNSTRO          NUMBER,         -- Nulo en alta. Obligatorio en modificacion, amparo adicional, anular y borrar concepto.
    P_RAM_CDGO             VARCHAR2(2),    -- Obligatorio en modificacion, amparo adicional, anular y borrar concepto.
    P_CDGO_AMPRO           VARCHAR2(2),    -- Registrar: nulo o 01 basico; 04 o 05 adicional. Borrar concepto: obligatorio.
    P_CDGO_CAUSA           VARCHAR2(2),    -- Registrar. Nulo = 01 (RN-034).
    P_VLOR_SLVMNTO_RCBRO   NUMBER,         -- Registrar. Salvamento o recobro; nulo = 0 en el alta.
    P_DIRECCION_INMUEBLE   VARCHAR2(200),  -- Registrar alta. Obligatoria si no esta en el seguro y fue estudiada (RN-236).
    P_CNCPTO_VLOR          VARCHAR2(4),    -- Borrar concepto. Obligatorio.
    P_DIAS_DSFSE           NUMBER,         -- Registrar. Dias de desfase digitados (RN-076, RN-077).
    P_VLOR_DSFSE           NUMBER,         -- Registrar. Valor de desfase digitado (RN-078-A).
    P_CONCEPTOS            T_LISTA_CONCEPTOS -- Registrar. Conceptos del amparo; basico vacio = carga automatica.
  );

  /*
    Consulta de solo lectura (RN-xx de F2, F3, F4, F10).
    Valida solicitud y poliza, calcula fechas y periodos, devuelve riesgos,
    conceptos sugeridos, avisos y arrendatarios.
    Origen: forma IRGSTROSNSTROS.
    @param P_ENTRADA   datos de entrada
    @param P_CONSULTA  datos de la solicitud consultada
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_CONSULTAR_SOLICITUD(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONSULTA  OUT T_CONSULTA_SOLICITUD,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Alta o modificacion del aviso, o alta de un amparo adicional, en una transaccion.
    Valida todo, persiste y hace un unico COMMIT al final (RN-158); ROLLBACK ante error.
    Origen: forma IRGSTROSNSTROS.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT/ROLLBACK; FALSE deja la decision al llamador
    @param P_SALIDA    siniestro registrado y advertencias
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_REGISTRAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_SALIDA    OUT T_SALIDA_REGISTRO,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Anula el aviso (estado 06, pago 02) y la deuda (RN-NEW-49).
    Origen: forma IRGSTROSNSTROS.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT/ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado; exito: El siniestro ha sido anulado
  */
  PROCEDURE PRC_ANULAR_SINIESTRO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Borra un concepto de valor y deja que liquidacion limpie aumentos y liquidaciones (RN-NEW-104).
    Origen: forma IRGSTROSNSTROS.
    @param P_ENTRADA   datos de entrada
    @param P_CONFIRMAR TRUE hace COMMIT/ROLLBACK; FALSE deja la decision al llamador
    @param P_RESULTADO resultado de la operacion
  */
  PROCEDURE PRC_BORRAR_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

END PKG_RGSTRO_SNSTROS;
/
