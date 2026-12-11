CREATE OR REPLACE PACKAGE ADMSISA.PKG_LQDCN_SNSTROS AS
  /*
    Paquete: ADMSISA.PKG_LQDCN_SNSTROS (nombre provisional, DA-01)
    Proposito: liquidacion de conceptos de siniestros de arrendamiento (conceptos 01 y 02),
               borrado de aumentos y liquidaciones, validacion de cuota, cambio de seguro por
               aumento del valor asegurado y validacion de edicion de un concepto registrado.
    Origen: forma de registro de siniestros (PR_ENVIA_LIQUIDACION, PR_CAMBIA_LIQUIDACION,
            FU_BORRA_LIQ, FU_BORRA_AMNTOS, PR_BORRA_VALOR, VALIDAR_CUOTA, PR_CAMBIO_SEGURO,
            PR_CORREGIR_LIQ_AUMENTOS).
    Contrato: ninguna operacion publica propaga excepciones; todas devuelven T_RESULTADO.
              Con P_CONFIRMAR TRUE la operacion hace COMMIT o ROLLBACK; con FALSE solo devuelve
              el resultado y el llamador (PKG_RGSTRO_SNSTROS) decide la transaccion.
  */

  ---------------------------------------------------------------------------
  -- Configuracion de negocio (CNF_*): unico lugar donde se escribe el valor
  ---------------------------------------------------------------------------
  C_CNF_CNCPTO_CANON           CONSTANT VARCHAR2(2)  := '01';        -- Concepto de canon. Solo este y la cuota se liquidan (RN-NEW-18, RN-NEW-19, RN-NEW-13, RN-211).
  C_CNF_CNCPTO_CUOTA           CONSTANT VARCHAR2(2)  := '02';        -- Concepto de cuota (aumento). RN-NEW-18, RN-NEW-19, RN-211.
  C_CNF_AMPARO_CANON           CONSTANT VARCHAR2(2)  := '01';        -- Amparo de canon para retiro del seguro y correccion de liquidaciones (RN-NEW-20, RN-NEW-13).
  C_CNF_TPO_LQDCION            CONSTANT VARCHAR2(2)  := '04';        -- Tipo de liquidacion fijo (RN-215, RN-227-C, RN-229-F).
  C_CNF_NOVEDAD_AUMENTO        CONSTANT VARCHAR2(2)  := '04';        -- Codigo de novedad de aumento de valor asegurado (RN-NEW-09).
  C_CNF_ESTDO_LQDCION_PNDTE    CONSTANT VARCHAR2(2)  := '01';        -- Estado de liquidacion pendiente (RN-227-A, RN-229-C, RN-229-E).
  C_CNF_ORGEN_GENERADA         CONSTANT VARCHAR2(1)  := 'G';         -- Origen de la liquidacion generada (RN-225).
  C_CNF_ORGEN_ADICIONAL        CONSTANT VARCHAR2(1)  := 'A';         -- Origen de la liquidacion adicional por aumento (RN-214-B, RN-NEW-13).
  C_CNF_LQDCION_BASE_RCPRCION  CONSTANT VARCHAR2(2)  := '02';        -- Valor de VSN_LQDCION del concepto base de recuperacion que borra RN-229-B.
  C_CNF_MODULO                 CONSTANT VARCHAR2(10) := 'SNSTROS';   -- Modulo para PKG_OPERACION.PRC_VALIDA_MANUAL, PRC_NOVEDADES e INSERTAR_AUDITORIA. Valor provisional, ver D-11.
  C_CNF_VM_AUTOMATICO          CONSTANT VARCHAR2(1)  := 'N';         -- Parametro AUTOMATICO de PRC_VALIDA_MANUAL (RN-NEW-08).
  C_CNF_VM_TTAL_ASGRADO        CONSTANT NUMBER       := 0;           -- Parametro TTAL_ASGRADO de PRC_VALIDA_MANUAL (RN-NEW-08).
  C_CNF_VM_NOVEDAD_WEB         CONSTANT VARCHAR2(1)  := 'N';         -- Parametro P_NOVEDAD_WEB de PRC_VALIDA_MANUAL (RN-NEW-08).
  C_CNF_VM_SIN_PRIMA           CONSTANT VARCHAR2(1)  := 'S';         -- Parametro P_SINPRIMA de PRC_VALIDA_MANUAL (RN-NEW-08).
  C_CNF_NV_CESION              CONSTANT VARCHAR2(2)  := 'NO';        -- Parametro CESION de PRC_NOVEDADES (RN-209).
  C_CNF_NV_COBRAR              CONSTANT VARCHAR2(2)  := 'SI';        -- Parametro COBRAR de PRC_NOVEDADES (RN-209).
  C_CNF_NV_NOVEDAD_WEB         CONSTANT VARCHAR2(1)  := 'N';         -- Parametro P_NOVEDAD_WEB de PRC_NOVEDADES (RN-209).

  ---------------------------------------------------------------------------
  -- Constantes de negocio
  ---------------------------------------------------------------------------
  C_DIAS_MES_COMERCIAL         CONSTANT NUMBER       := 30;          -- Base de mes de 30 dias (RN-214-A, RN-219-A, RN-227-D).
  C_MAX_DIAS_LIQUIDACION       CONSTANT NUMBER       := 60;          -- Maximo de dias en una liquidacion (RN-223).
  C_PRDOS_DOS                  CONSTANT NUMBER       := 2;           -- Numero de periodos que obliga a usar DSDE1 como desde (RN-220-A).
  C_TPO_TSA_MENSUAL            CONSTANT VARCHAR2(1)  := 'M';         -- Tarifa mensual (RN-219-A). Valor no confirmado en el diccionario (DA-22).
  C_TPO_TSA_UNICA              CONSTANT VARCHAR2(1)  := 'U';         -- Tarifa unica (RN-219-B). Valor no confirmado en el diccionario (DA-22).
  C_TPO_VLOR_SINIESTRO         CONSTANT VARCHAR2(1)  := 'S';         -- Tipo de concepto siniestro (RN-094, RN-098).
  C_TPO_VLOR_RECUPERACION      CONSTANT VARCHAR2(1)  := 'R';         -- Tipo de concepto recuperacion (RN-099, RN-NEW-17).
  C_RECHAZO_ERROR              CONSTANT VARCHAR2(1)  := 'E';         -- Tipo de rechazo que bloquea el aumento (RN-208-A).
  C_AVISO_CON_AUMENTO          CONSTANT VARCHAR2(1)  := 'A';         -- Valor de SNA_DSCRPCION_ESTDO para aviso con aumento (RN-NEW-04, RN-209, RN-NEW-17, RN-NEW-18).
  C_SI                         CONSTANT VARCHAR2(1)  := 'S';         -- Respuesta afirmativa de los indicadores de entrada.
  C_NO                         CONSTANT VARCHAR2(1)  := 'N';         -- Respuesta negativa de los indicadores de entrada.
  C_DIA_PRIMERO                CONSTANT VARCHAR2(2)  := '01';        -- Dia 01 de la fecha de mora (RN-NEW-20, RN-216-B, RN-217).
  C_DIA_29                     CONSTANT VARCHAR2(2)  := '29';        -- Dia 29 de la fecha de mora (RN-224).
  C_DIA_30                     CONSTANT VARCHAR2(2)  := '30';        -- Dia 30 de la fecha de mora (RN-224).
  C_MES_FEBRERO                CONSTANT VARCHAR2(2)  := '02';        -- Mes de febrero (RN-224).
  C_FORMATO_FECHA_NOVEDAD      CONSTANT VARCHAR2(30) := 'DD/MM/YYYY HH24:MI:SS'; -- Formato de la fecha de la novedad de aumento (RN-206).
  C_HORA_NOVEDAD               CONSTANT VARCHAR2(10) := ' 12:01:06'; -- Hora fija de la novedad de aumento (RN-206).
  C_MSG_PASA_LIMITE            CONSTANT VARCHAR2(40) := 'Pasa el limite permitido'; -- Razon de la auditoria de RN-208-B.
  C_ESTADO_OK                  CONSTANT VARCHAR2(10) := 'OK';        -- Valor de T_RESULTADO.ESTADO cuando la operacion termina bien (con o sin notificacion).
  C_ESTADO_ERROR               CONSTANT VARCHAR2(10) := 'ERROR';     -- Valor de T_RESULTADO.ESTADO cuando la operacion termina con error.

  C_OP_GENERAR_LIQUIDACION     CONSTANT VARCHAR2(30) := 'GENERAR_LIQUIDACION'; -- Identificador de la operacion 1 para PRC_VALIDAR_ENTRADA.
  C_OP_CAMBIAR_LIQUIDACION     CONSTANT VARCHAR2(30) := 'CAMBIAR_LIQUIDACION'; -- Identificador de la operacion 2.
  C_OP_BORRAR_LIQUIDACION      CONSTANT VARCHAR2(30) := 'BORRAR_LIQUIDACION';  -- Identificador de la operacion 3.
  C_OP_VALIDAR_CUOTA           CONSTANT VARCHAR2(30) := 'VALIDAR_CUOTA';       -- Identificador de la operacion 4.
  C_OP_CAMBIAR_SEGURO          CONSTANT VARCHAR2(30) := 'CAMBIAR_SEGURO';      -- Identificador de la operacion 5.
  C_OP_VALIDAR_EDICION         CONSTANT VARCHAR2(30) := 'VALIDAR_EDICION';     -- Identificador de la operacion 6.

  C_ORA_CONEXION               CONSTANT PLS_INTEGER  := -3114;       -- Excepcion de conexion perdida.
  C_ORA_TRIGGER_BRRDO          CONSTANT PLS_INTEGER  := -20500;      -- Error que lanza el trigger AUD_BRRDO al borrar detalles de liquidacion (D-22).

  ---------------------------------------------------------------------------
  -- Codigos de resultado
  ---------------------------------------------------------------------------
  C_OK                              CONSTANT PLS_INTEGER := 0;     -- OK, HTTP 200: Operacion exitosa.
  C_ERR_ENTRADA_INVALIDA            CONSTANT PLS_INTEGER := 1001;  -- VALIDACION, HTTP 400: Falta un dato obligatorio o un valor de la entrada es invalido.
  C_ERR_AVISO_NO_ENCONTRADO         CONSTANT PLS_INTEGER := 1002;  -- NO_ENCONTRADO, HTTP 404: No existe aviso para la solicitud, siniestro y ramo.
  C_ERR_RECUPERACION_EN_CERO        CONSTANT PLS_INTEGER := 1003;  -- VALIDACION, HTTP 422: No puede ingresar la recuperacion en cero.
  C_ERR_CAMBIO_VLOR_SINIESTRO       CONSTANT PLS_INTEGER := 1004;  -- CONFLICTO, HTTP 409: El valor de un concepto de siniestro ya registrado no se puede cambiar; debe hacerse por aumento de valor asegurado.
  C_ERR_EDICION_CONCEPTO_REGISTRADO CONSTANT PLS_INTEGER := 1005;  -- CONFLICTO, HTTP 409: El valor avisado de un concepto ya registrado no se puede modificar (RN-NEW-06, DA-16).
  C_ERR_SIN_CONCEPTO_RECUPERACION   CONSTANT PLS_INTEGER := 1006;  -- VALIDACION, HTTP 422: No existe el concepto de recuperacion mensual para el concepto de siniestro.
  C_ERR_AVISADO_CERO                CONSTANT PLS_INTEGER := 1007;  -- VALIDACION, HTTP 422: El valor avisado no puede ser cero para solicitar el aumento al seguro.
  C_ERR_AUMENTO_RECHAZADO           CONSTANT PLS_INTEGER := 1008;  -- VALIDACION, HTTP 422: Operacion rechazo el aumento al seguro (rechazo tipo E). El cambio de seguro termina con error y no se igualan constituido y asegurado (DA-05).
  C_ERR_NOVEDAD_AUMENTO             CONSTANT PLS_INTEGER := 1009;  -- VALIDACION, HTTP 422: PRC_NOVEDADES devolvio mensaje de error o lanzo excepcion al registrar la novedad de aumento.
  C_ERR_CORRECCION_LIQUIDACIONES    CONSTANT PLS_INTEGER := 1010;  -- VALIDACION, HTTP 422: Fallo la correccion de liquidaciones por aumento (insercion de la liquidacion adicional).
  C_ERR_FECHA_DESDE_MENOR_MORA      CONSTANT PLS_INTEGER := 1011;  -- VALIDACION, HTTP 422: La fecha desde de la liquidacion es menor a la fecha mora.
  C_ERR_CUOTA_AUMENTO               CONSTANT PLS_INTEGER := 1012;  -- VALIDACION, HTTP 422: Error creando el registro de cuota (aumento 02), incluye dos aumentos 02 el mismo dia.
  C_ERR_ACTUALIZAR_VALOR_ORIGINAL   CONSTANT PLS_INTEGER := 1013;  -- VALIDACION, HTTP 422: No se pudo actualizar el valor original en la liquidacion anterior.
  C_ERR_FECHA_RETIRO                CONSTANT PLS_INTEGER := 1014;  -- VALIDACION, HTTP 422: Error al consultar la fecha de retiro del riesgo.
  C_ERR_VALOR_LIQUIDAR_NO_POSITIVO  CONSTANT PLS_INTEGER := 1015;  -- VALIDACION, HTTP 422: El valor a liquidar es menor o igual a cero; no se genera liquidacion (solo al generar).
  C_ERR_MAXIMO_DIAS_LIQUIDACION     CONSTANT PLS_INTEGER := 1016;  -- VALIDACION, HTTP 422: La liquidacion paga mas de 60 dias.
  C_ERR_LIQUIDACION_NO_REALIZADA    CONSTANT PLS_INTEGER := 1017;  -- VALIDACION, HTTP 422: INSERTA_CONCEPTO_LIQUIDACION devolvio mensaje o error: no se realizo la liquidacion.
  C_ERR_CALCULO_DIAS                CONSTANT PLS_INTEGER := 1018;  -- VALIDACION, HTTP 422: FU_RESTA_MES30 devolvio mensaje al calcular los dias de la liquidacion.
  C_ERR_BORRAR_LIQUIDACION          CONSTANT PLS_INTEGER := 1019;  -- VALIDACION, HTTP 422: Error borrando los valores de la liquidacion del concepto.
  C_ERR_BORRAR_AUMENTOS             CONSTANT PLS_INTEGER := 1020;  -- VALIDACION, HTTP 422: Error al borrar la tabla de aumentos del concepto.
  C_ERR_FECHA_PAGO_NO_ENCONTRADA    CONSTANT PLS_INTEGER := 1021;  -- NO_ENCONTRADO, HTTP 404: No se encontro fecha de pago para la poliza.
  C_ERR_BORRAR_DETALLE_LIQUIDACION  CONSTANT PLS_INTEGER := 1022;  -- VALIDACION, HTTP 422: Error borrando detalle o cabecera de liquidacion distinto del que la forma ignoraba (D-22).
  C_NTF_VALOR_MAYOR_ASEGURADO       CONSTANT PLS_INTEGER := 1101;  -- NOTIFICACION, HTTP 200: El valor que esta ingresando es mayor al valor asegurado.
  C_NTF_RIESGO_NO_VIGENTE           CONSTANT PLS_INTEGER := 1102;  -- NOTIFICACION, HTTP 200: NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO: no hay riesgo vigente para calcular la fecha desde.
  C_NTF_ACTUALIZA_VALOR_MENOR       CONSTANT PLS_INTEGER := 1103;  -- NOTIFICACION, HTTP 200: Actualizara el valor asegurado a un menor valor del que estaba.
  C_ERR_CONEXION                    CONSTANT PLS_INTEGER := 2000;  -- DEPENDENCIA, HTTP 503: Conexion con la base de datos perdida (ORA-03114).
  C_ERR_PERIODO_NO_DISPONIBLE       CONSTANT PLS_INTEGER := 2001;  -- DEPENDENCIA, HTTP 503: Error en la consulta del periodo con PKG_SINIESTROS.FUN_CONSULTA_PERIODO.
  C_ERR_FECHA_PAGO_NO_DISPONIBLE    CONSTANT PLS_INTEGER := 2002;  -- DEPENDENCIA, HTTP 503: Error en la consulta de la fecha de pago con PKG_SINIESTROS.FUN_FCHA_PAGO.
  C_ERR_VALIDA_MANUAL_NO_DISPONIBLE CONSTANT PLS_INTEGER := 2003;  -- DEPENDENCIA, HTTP 503: PKG_OPERACION.PRC_VALIDA_MANUAL lanzo una excepcion.
  C_ERR_RECHAZO_NO_CATALOGADO       CONSTANT PLS_INTEGER := 3001;  -- INTERNO, HTTP 500: El codigo de rechazo devuelto no existe en RCHZOS_NVDDES para el ramo. Consulte al administrador.
  C_ERR_BORRAR_VALOR_BASE           CONSTANT PLS_INTEGER := 3002;  -- INTERNO, HTTP 500: Error borrando el concepto base de recuperacion (PR_BORRA_VALOR no manejaba excepciones).
  C_ERR_TRIGGER_BD                  CONSTANT PLS_INTEGER := 3003;  -- INTERNO, HTTP 500: Un trigger de la base rechazo la escritura (-20500 a -20506, -20020, -20021). El detalle va solo al log.
  C_ERR_INTERNO                     CONSTANT PLS_INTEGER := 9999;  -- INTERNO, HTTP 500: Error interno no esperado.

  ---------------------------------------------------------------------------
  -- Tipos publicos
  ---------------------------------------------------------------------------

  /* Resultado de toda operacion publica. */
  TYPE T_RESULTADO IS RECORD (
    CODIGO     PLS_INTEGER,       -- 0 = OK; mayor a 0 = resultado distinto de OK
    ESTADO     VARCHAR2(10),      -- OK o ERROR
    CATEGORIA  VARCHAR2(20),      -- OK, VALIDACION, NO_ENCONTRADO, CONFLICTO, NOTIFICACION, DEPENDENCIA, INTERNO
    MENSAJE    VARCHAR2(500),     -- Mensaje saneado para el consumidor
    REGLA      VARCHAR2(30)       -- Regla RN-xx que origina el resultado
  );

  /* Entrada unica de las operaciones. Cada operacion usa solo parte de los campos. */
  TYPE T_ENTRADA IS RECORD (
    P_USUARIO           VARCHAR2(30),        -- Usuario de auditoria (DA-08). Todas las operaciones, obligatorio.
    P_NMRO_SLCTUD       NUMBER,              -- Numero de solicitud (DVA_NMRO_SLCTUD); se cruza con AVSOS_SNSTROS.SNA_NMRO_ITEM (DA-23). Todas, obligatorio.
    P_NMRO_SNSTRO       NUMBER,              -- Numero de siniestro. Todas, obligatorio.
    P_RAM_CDGO          VARCHAR2(2),         -- Ramo del siniestro. Todas, obligatorio.
    P_FCHA_MRA          DATE,                -- Fecha de mora (DVA_FCHA_MRA). Todas, obligatorio.
    P_CDGO_AMPRO        VARCHAR2(2),         -- Codigo de amparo. Obligatorio en generar, cambiar, borrar, cambiar seguro y validar edicion. No se usa en validar cuota.
    P_CNCPTO_VLOR       VARCHAR2(4),         -- Concepto de valor (largo de VLRES_SNSTROS.VSN_CNCPTO_VLOR, DA-25). Obligatorio en generar, cambiar (solo 01 y 02; otro concepto termina OK sin hacer nada), borrar, cambiar seguro y validar edicion. No se usa en validar cuota.
    P_VLOR_AVSDO        NUMBER,              -- Valor avisado mensual digitado (DRV_VLOR_AVSDO). Obligatorio en generar, cambiar, cambiar seguro y validar edicion.
    P_VLOR_AVSDO_PREVIO NUMBER,              -- Valor avisado total previo del concepto (SVE_VSN_VLOR_AVSDO), lo envia registro (DA-19). Obligatorio en cambiar y cambiar seguro.
    P_GENERA            VARCHAR2(1) := 'N',  -- GLOBAL.GENERA: S si es carga automatica. Solo cambiar seguro: con S se omiten el cambio de seguro y los acumulados (RN-NEW-02).
    P_ADICIONALES       VARCHAR2(1),         -- GLOBAL.ADICIONALES. Solo cambiar seguro, obligatorio: con N y avisado menor al asegurado se ejecuta el cambio de seguro (RN-095).
    P_RETIRO            VARCHAR2(1) := 'N',  -- GLOBAL.RETIRO: S si la solicitud esta retirada. Generar (RN-NEW-20, RN-220-B, RN-220-C) y cambiar liquidacion.
    P_CAMBIO_FECHA      VARCHAR2(1) := 'N',  -- GLOBAL.CAMBIO_FECHA: N si no hubo cambio de fecha de mora. Generar y cambiar liquidacion (RN-220-B, RN-220-C).
    P_VLDO              VARCHAR2(1) := 'N',  -- GLOBAL.VLDO. Solo generar: con N se reubican las fechas tras unificar periodos (RN-216-B).
    P_FCHA_DSDE1        DATE,                -- DRV_FCHA_DSDE1, desde del periodo 1. Generar, y cambiar con aviso distinto de A (D-20, D-36). Nula: el periodo 1 no se liquida (RN-NEW-21).
    P_FCHA_HSTA1        DATE,                -- DRV_FCHA_HSTA1, hasta del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatoria si hay periodo 1.
    P_VLOR1             NUMBER,              -- DRV_VLOR1, valor del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
    P_DIAS1             NUMBER,              -- DRV_DIAS1, dias del periodo 1. Mismas operaciones que P_FCHA_DSDE1; obligatorio si hay periodo 1.
    P_FCHA_DSDE2        DATE,                -- DRV_FCHA_DSDE2, desde del periodo 2. Solo generar. Nula: no hay periodo 2 (RN-NEW-20, RN-NEW-21).
    P_FCHA_HSTA2        DATE,                -- DRV_FCHA_HSTA2, hasta del periodo 2. Generar; en cambiar solo la usa RN-216-A cuando el avisado es 0.
    P_VLOR2             NUMBER,              -- DRV_VLOR2, valor del periodo 2. Solo generar.
    P_DIAS2             NUMBER               -- DRV_DIAS2, dias del periodo 2. Solo generar.
  );

  ---------------------------------------------------------------------------
  -- Operaciones publicas (seccion 7)
  ---------------------------------------------------------------------------

  /*
    Operacion publica 1. Genera la liquidacion de un concepto 01 o 02.
    Origen: PR_ENVIA_LIQUIDACION (R-G1-040 a R-G1-054).
    @param P_ENTRADA   datos de la solicitud, el concepto y los periodos a liquidar
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
    @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado
  */
  PROCEDURE PRC_GENERAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Operacion publica 2. Cambia la liquidacion al cambiar el valor avisado.
    Origen: PR_CAMBIA_LIQUIDACION.
    @param P_ENTRADA   datos de la solicitud, el concepto, el avisado nuevo y el previo
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
    @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado
  */
  PROCEDURE PRC_CAMBIAR_LIQUIDACION(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Operacion publica 3. Borra aumentos y liquidaciones de un concepto. No lee la fila del
    concepto en VLRES_SNSTROS: registro la invoca despues de borrarla (DA-19).
    Origen: FU_BORRA_AMNTOS, FU_BORRA_LIQ, PR_BORRA_VALOR (R-G1-069 a R-G1-074).
    @param P_ENTRADA   datos de la solicitud, el amparo y el concepto a borrar
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
    @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado
  */
  PROCEDURE PRC_BORRAR_LIQUIDACION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Operacion publica 4. Asegura el aumento 02 de cada aumento 01 de la solicitud, siniestro y mora.
    Origen: VALIDAR_CUOTA (R-G1-034 y R-G1-036).
    @param P_ENTRADA   datos de la solicitud, siniestro, ramo y fecha de mora
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
    @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado
  */
  PROCEDURE PRC_VALIDAR_CUOTA(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Operacion publica 5. Cambio de seguro por aumento del valor asegurado. Devuelve exito o
    error (DA-05) y no aplica el rechazo de edicion de concepto registrado (DA-19).
    Origen: PR_CAMBIO_SEGURO y PR_CORREGIR_LIQ_AUMENTOS.
    @param P_ENTRADA   datos de la solicitud, el concepto, el avisado nuevo y el previo
    @param P_CONFIRMAR TRUE hace COMMIT o ROLLBACK; FALSE deja la transaccion al llamador
    @param P_RESULTADO codigo, estado, categoria, mensaje y regla del resultado
  */
  PROCEDURE PRC_CAMBIAR_SEGURO(
    P_ENTRADA   IN  T_ENTRADA,
    P_CONFIRMAR IN  BOOLEAN DEFAULT TRUE,
    P_RESULTADO OUT T_RESULTADO
  );

  /*
    Operacion publica 6, solo lectura (sin COMMIT ni ROLLBACK). Rechaza la edicion directa del
    valor avisado de un concepto ya registrado (RN-094 y RN-NEW-06, DA-16, DA-19).
    Origen: validacion de edicion de concepto de la forma de registro.
    @param P_ENTRADA   datos de la solicitud, el concepto y el valor avisado nuevo
    @param P_RESULTADO rechazo de RN-094 o RN-NEW-06, o OK
  */
  PROCEDURE PRC_VALIDAR_EDICION_CONCEPTO(
    P_ENTRADA   IN  T_ENTRADA,
    P_RESULTADO OUT T_RESULTADO
  );

END PKG_LQDCN_SNSTROS;
/
