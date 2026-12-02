CREATE OR REPLACE PACKAGE BODY PKG_NVDDES_AMPRS_TEST AS

  FUNCTION f_entrada_base RETURN PKG_NVDDES_AMPRS.T_ENTRADA IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA;
  BEGIN
    l_entrada.P_USUARIO := 'UTPLSQL';
    l_entrada.P_CODIGO_MODULO := '2';
    l_entrada.P_SOLICITUD := 78824973;
    l_entrada.P_NOVEDAD := '01';
    l_entrada.P_AMPARO := '01';
    RETURN l_entrada;
  END;

  PROCEDURE t_0001 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0002 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0003 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0004 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_solicitud PKG_NVDDES_AMPRS.T_SOLICITUD_INFO;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    PKG_NVDDES_AMPRS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_SOLICITUD => l_solicitud, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0005 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_valores PKG_NVDDES_AMPRS.T_LISTA_VALORES;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    PKG_NVDDES_AMPRS.PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA => l_entrada, P_VALORES => l_valores, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0006 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0007 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0008 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0009 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0010 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_MODIFICAR_DATOS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0011 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_REINGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0012 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_RELIQUIDAR_TASA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0013 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0014 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0015 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '3' -> Set_Radio_Button_Property(INGRESO|RETIRO|CAMBIO_INMUEBLE|DEVOLUCION_PRIMAS|CESION_CONTRATOS|REINGRESO, ENABLED, PR
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_MODULO_NO_PERMITIDO);
  END;

  PROCEDURE t_0016 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SES_DSTNO_INMBLE = 'C' -> V_TIPO_AUMENTO := PAR_VLOR2 (PAR_VLOR1='21') o 7; V_PORCENTAJE := PAR_VLOR2 (PAR_VLOR1='22') o 20; V_IVA_COMERCIAL := PAR_R
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0017 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3' -> UPDATE SLCTDES_ESTDIOS SET SES_ESTRATEGIA = '5' WHERE SES_NMRO = :SOLICITUD
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0018 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :SOLICITUD AND A.APR_TRFCION_EXTRNA
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0019 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :SOLICITUD AND A.APR_TRFCION_EXTRNA
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0020 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> :SES_FCHA_INGRSO := MIN(RIVN_FCHA_NVDAD) ... RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO; :SES_FCHA_INGRSO_CUOTA := MAX(RIV
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_SIN_FECHA_INGRESO);
  END;

  PROCEDURE t_0021 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR WHERE ... REN_TPO_NVDAD = '02' ... RNV_CNCP
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0022 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: cursores VALORES / VALORES_ANTERIORES / CONCEPTOS; :RVL_VLOR := 0; :NUEVO_VALOR := :GLOBAL.CANON (1.er registro), :GLOBAL.CUOTA (2.º) cuando :AMP.APR_
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0023 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> :NUEVO_VALOR := 0 ELSE PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_ID
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_PRIMA_NO_DISPONIBLE);
  END;

  PROCEDURE t_0024 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_valores PKG_NVDDES_AMPRS.T_LISTA_VALORES;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '13' -> PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(...); :NUEVO_VALOR := V_VALOR_ASEGURADO; SET_ITEM_PROPERTY('RAV.NUEVO_VALOR
    PKG_NVDDES_AMPRS.PRC_CONSULTAR_VALORES_AMPARO(P_ENTRADA => l_entrada, P_VALORES => l_valores, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_PRIMA_NO_DISPONIBLE);
  END;

  PROCEDURE t_0025 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO != 0: FECHA < FECHA_PERIODO AND (ESTADO='R' AND :NOVEDADES='06' -> NULL | ESTADO='V' -> INSERTAR_CERTIFICADO | ELSE MENSAJE); CERTIFICADO 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_NO_ENCONTRADA);
  END;

  PROCEDURE t_0026 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO != 0: FECHA < FECHA_PERIODO AND (ESTADO='R' AND :NOVEDADES='06' -> NULL | ESTADO='V' -> INSERTAR_CERTIFICADO | ELSE MENSAJE); CERTIFICADO 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CERTIFICADO_NO_ENCONTRADO);
  END;

  PROCEDURE t_0027 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO != 0: FECHA < FECHA_PERIODO AND (ESTADO='R' AND :NOVEDADES='06' -> NULL | ESTADO='V' -> INSERTAR_CERTIFICADO | ELSE MENSAJE); CERTIFICADO 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CERTIFICADO_PERIODO_ANTERIOR);
  END;

  PROCEDURE t_0028 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO != 0: FECHA < FECHA_PERIODO AND (ESTADO='R' AND :NOVEDADES='06' -> NULL | ESTADO='V' -> INSERTAR_CERTIFICADO | ELSE MENSAJE); CERTIFICADO 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0029 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :TASAS.CDGO_AMPRO IS NOT NULL AND :TASAS.DSCRPCION_AMPRO IS NOT NULL -> ACTUALIZAR_TASA(...)
    PKG_NVDDES_AMPRS.PRC_RELIQUIDAR_TASA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_TASA_NULO);
  END;

  PROCEDURE t_0030 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :TASAS.CDGO_AMPRO IS NOT NULL AND :TASAS.DSCRPCION_AMPRO IS NOT NULL -> ACTUALIZAR_TASA(...)
    PKG_NVDDES_AMPRS.PRC_RELIQUIDAR_TASA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_NO_EXISTE);
  END;

  PROCEDURE t_0031 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :TASAS.CDGO_AMPRO IS NOT NULL AND :TASAS.DSCRPCION_AMPRO IS NOT NULL -> ACTUALIZAR_TASA(...)
    PKG_NVDDES_AMPRS.PRC_RELIQUIDAR_TASA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0032 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: v_contador <> 1 OR :GLOBAL.CONTADOR <> 1 -> :GLOBAL.CONTADOR := 0; (v_rvl = 02 incrementa GLOBAL.CONTADOR)
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0033 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ESTADO_POLIZA = 'V' AND :NOVEDADES != :GLOBAL.NOVEDAD_RETIRO -> PK_TERCEROS.CLIENTE_RESTRINGIDO(:SES.TIPO_IDEN,:SES.NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CLIENTE_RESTRINGIDO);
  END;

  PROCEDURE t_0034 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(...); PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO); COMMIT
    PKG_NVDDES_AMPRS.PRC_REINGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0035 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.RVL_CNCPTO_VLOR = '03' -> :GLOBAL.VALOR_RYR := :RAV.NUEVO_VALOR; = '01' -> :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd'); :RAV.RVL_
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0036 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :rav.rvl_cncpto_vlor = '01' -> :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd')
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_MENOR_ANCLA_CANON);
  END;

  PROCEDURE t_0037 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ENTRO = 0 -> PKG_OPERACION.PRC_VALIDA_MANUAL(...); RECHAZO IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0038 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: N = ALERT_BUTTON1 -> BUSCAR_CERTIFICADO; INSERTA_RECHAZO(...); MENSAJE := 'RECHAZO'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_RECHAZO_REGISTRADO);
  END;

  PROCEDURE t_0039 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: N = ALERT_BUTTON1 -> BUSCAR_CERTIFICADO; INSERTA_RECHAZO(...); MENSAJE := 'RECHAZO'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REGISTRAR_RECHAZO);
  END;

  PROCEDURE t_0040 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO IS NULL OR CERTIFICADO = 0 -> CER_SEQ.NEXTVAL; SELECT CSE_NMRO_EXTRCTO FROM CNSCTVOS_EXTRCTOS; INSERT INTO CRTFCDOS SELECT ... FROM PLZAS;
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_NUMERACION_EXTRACTOS);
  END;

  PROCEDURE t_0041 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CERTIFICADO IS NULL OR CERTIFICADO = 0 -> CER_SEQ.NEXTVAL; SELECT CSE_NMRO_EXTRCTO FROM CNSCTVOS_EXTRCTOS; INSERT INTO CRTFCDOS SELECT ... FROM PLZAS;
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CREAR_CERTIFICADO);
  END;

  PROCEDURE t_0042 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_NOVEDADES(...); IF :GLOBAL.CONTADOR = 1 THEN :GLOBAL.NOVEDAD_INGRESO := '04'; MENSAJE LIKE '%restringido%' -> informativo
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0043 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_NOVEDADES(...); IF :GLOBAL.CONTADOR = 1 THEN :GLOBAL.NOVEDAD_INGRESO := '04'; MENSAJE LIKE '%restringido%' -> informativo
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0044 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD ...; INSERT INTO NVDDES_CTA (NVC_CDGO_AMPRO, NVC_NMRO_ITEM, NVC_NMRO_PL
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0045 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE SLCTDES_ESTDIOS SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE WHERE SES_NMRO = :SOLICITUD (si :GLOBAL.DESTINO != :SES_DSTNO_INMBLE); UPDATE SLCTDES_
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0046 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA); DUP_VAL_ON
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA);
  END;

  PROCEDURE t_0047 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO DIRECCIONES VALUES (:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,NULL,NULL,:ESTRTO,:SES.DI_AREA); DUP_VAL_ON
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0048 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_INGRESO); :AMP.APR_CDGO_AMPRO = '01' AND (SELECT COUNT(8) FROM DATOS_CONTRATOS WHERE SOLICITUD = :SOLICITUD) = 0 -> 
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CREAR_DATOS_CONTRATO);
  END;

  PROCEDURE t_0049 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIRECCION2 != :SES_DRCCION AND :AMP.APR_CDGO_AMPRO IN ('01','11') -> UPDATE DIRECCIONES ... WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R' 
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_PRINCIPAL_NO_ENCONTRADA);
  END;

  PROCEDURE t_0050 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIRECCION2 != :SES_DRCCION AND :AMP.APR_CDGO_AMPRO IN ('01','11') -> UPDATE DIRECCIONES ... WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_DRCCION = 'R' 
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0051 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO PD_NOVEDADES_SEGURO (SECUENCIA, SOLICITUD, POLIZA, NOVEDAD, CONCEPTO, VALOR_NUEVO, FECHA_NOVEDAD, FECHA_CREACION, USUARIO_CREACION, ESTADO
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_GRABAR_NOVEDAD);
  END;

  PROCEDURE t_0052 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_NOVEDAD IN ('02','04','06','07'): :RVL_VLOR != :NUEVO_VALOR -> INSERT ... :NUEVO_VALOR; P_NOVEDAD IN ('06','02','07') -> V_POLIZA := :NUEVA_AGENCIA 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_GRABAR_NOVEDAD);
  END;

  PROCEDURE t_0053 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_NOVEDAD IN ('03','17') -> V_VALOR := 0; '09' -> :DEVOLUCION; '10' -> :DEVOLUCION_POL; INSERT INTO PD_NOVEDADES_SEGURO (...) VALUES (SEQ_NVDDES_SEGUR
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_GRABAR_NOVEDAD);
  END;

  PROCEDURE t_0054 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CODIGO_RECHAZO_NO_EXISTE);
  END;

  PROCEDURE t_0055 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CERTIFICADO_NO_ENCONTRADO);
  END;

  PROCEDURE t_0056 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0057 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0058 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0059 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' -> FOR cada AMPARO del ramo DESC, cada concepto de RSGOS_VGNTES_AVLOR: PKG_OPERACION.PRC_VALIDA_MANUAL('N',NOVEDAD_RETIRO,.
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0060 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SUBSTR(MENSAJE,1,3) = ' Ad' -> MOSTRAR_MENSAJE(...,'E',TRUE) y COMMIT; MENSAJE IS NULL -> COMMIT
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0061 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SUBSTR(MENSAJE,1,3) = ' Ad' -> MOSTRAR_MENSAJE(...,'E',TRUE) y COMMIT; MENSAJE IS NULL -> COMMIT
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_SUSPENSION_ADVERTENCIA);
  END;

  PROCEDURE t_0062 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(REN_NMRO_ITEM) FROM RSGOS_RCBOS_NVDAD WHERE REN_CLSE_PLZA = '00' AND REN_RAM_CDGO = '12' AND REN_TPO_NVDAD = '09' AND TRUNC(REN_FCHA_NVDA
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0063 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE de RSGOS_VGNTES_NITS (RVN_NMRO_ITEM), RSGOS_VGNTES_NVLOR (RVNV_NMRO_ITEM), RSGOS_VGNTES_NVDDES (RIVN_NMRO_ITEM), RSGOS_VGNTES_VLRES (RVV_NMRO_I
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_BORRAR_VIGENTES);
  END;

  PROCEDURE t_0064 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE NVDDES_CTA WHERE NVC_TPO_NVDAD = '01' AND NVC_FCHA_NVDAD = :FECHA_NVDAD; INSERT INTO NVDDES_CTA (...) VALUES (..., :GLOBAL.NOVEDAD_RETIRO, :FEC
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0065 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INMUEBLE(:SOLICITUD,FECHA,:DRC2.DIV_POLITICA,:DRC2.DIRECCION,:DRC2.TELEFONO,:DRC2.ESTRATO,MENSAJE,...,:GLOBAL.NOVEDAD_MODIFICACION,0,:DRC2.DI_AREA); M
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0066 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CODIGO_RECHAZO_NO_EXISTE);
  END;

  PROCEDURE t_0067 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CERTIFICADO_NO_ENCONTRADO);
  END;

  PROCEDURE t_0068 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0069 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0070 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL(..., NOVEDAD_AUMENTO, ...); :FECHA_NVDAD < :SES_FCHA_INGRSO -> RECHAZO := 5; TIPO = 'E'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_RECHAZO_REGISTRADO);
  END;

  PROCEDURE t_0071 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' -> PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0072 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '01' -> PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP(...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0073 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR + :NUEVO_VALOR WHERE AJS_FCHA_AJSTE = FECHA AND AJS_RAM_CDGO = :PARAMETER.P_CODI
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AUMENTO_INDEMNIZACION);
  END;

  PROCEDURE t_0074 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AJSTES_SNSTROS SET AJS_VLOR_AJSTE = AJS_VLOR_AJSTE - :RVL_VLOR + :NUEVO_VALOR WHERE AJS_FCHA_AJSTE = FECHA AND AJS_RAM_CDGO = :PARAMETER.P_CODI
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0075 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDA
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0076 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDA
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0077 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDA
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0078 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDA
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_RECHAZO_REGISTRADO);
  END;

  PROCEDURE t_0079 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N',:GLOBAL.NOVEDAD_CAMBIO,...); PKG_OPERACION.PRC_NOVEDADES(..., :RVL_VLOR, CERTIFICADO, :NUEVO_VALOR, :GLOBAL.NOVEDA
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0080 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND NVL(APR_TRFCION_EXTRNA,'N') = 'N' -> PKG_OPERACION.PRC_NOVEDADES(..., :GLOBAL.NOVEDAD_RETIRO, ...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0081 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND NVL(APR_TRFCION_EXTRNA,'N') = 'N' -> PKG_OPERACION.PRC_NOVEDADES(..., :GLOBAL.NOVEDAD_RETIRO, ...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0082 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND NVL(APR_TRFCION_EXTRNA,'N') = 'N' -> PKG_OPERACION.PRC_NOVEDADES(..., :GLOBAL.NOVEDAD_RETIRO, ...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0083 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND NVL(APR_TRFCION_EXTRNA,'N') = 'N' -> PKG_OPERACION.PRC_NOVEDADES(..., :GLOBAL.NOVEDAD_RETIRO, ...)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0084 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INMUEBLE(:SOLICITUD,FECHA_NOVEDAD,:DRC.DIV_PLTCA_INMBLE,:DRC.DIRECCION,:DRC.TELEFONO,:DRC.ESTRATO_INMBLE,MENSAJE,...,:GLOBAL.NOVEDAD_CAMBIO,ASEGURADO,
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0085 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXISTE_CNTRTO = 1 -> UPDATE RSGOS_VGNTES_CNTRTOS SET RVC_NMRO_PLZA = :NUEVA_AGENCIA WHERE RVC_NMRO_ITEM = :SOLICITUD; UPDATE DTLLE_DCMNTOS_SNSTRO SET 
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REGISTROS_DUPLICADOS);
  END;

  PROCEDURE t_0086 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXISTE_CNTRTO = 1 -> UPDATE RSGOS_VGNTES_CNTRTOS SET RVC_NMRO_PLZA = :NUEVA_AGENCIA WHERE RVC_NMRO_ITEM = :SOLICITUD; UPDATE DTLLE_DCMNTOS_SNSTRO SET 
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0087 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO HIST_LIMITES_COB_INDEM VALUES (:SOLICITUD, :NUEVA_AGENCIA, 'I', V_LIMITE, NULL, NULL, SYSDATE); ... 'C', V_COBER ...
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0088 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); EXISTE = 'S' -> UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = '02'
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_SUSPENDIDO_OTRA_CAUSAL);
  END;

  PROCEDURE t_0089 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); EXISTE = 'S' -> UPDATE AVSOS_SNSTROS SET SNA_ESTDO_PGO = '02'
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0090 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXISTE != 'S' AND TO_CHAR(V_FECHA_RETIRO,'MMYYYY') != V_PERIODO AND V_ESTADO_SIN IN ('01','02') AND V_ESTADO_PAGO != '03' AND FECHA_DESDE <= FECHA_HAS
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0091 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FECHA_NOVEDAD := TO_DATE(DIA||'/'||MES||'/'||AÑO||' 01:09:00','DD/MM/YYYY HH:MI:SS'); PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD, POLIZA, ..., FECHA_NOVED
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_INGRESO_RIESGO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0092 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FECHA_NOVEDAD := TO_DATE(DIA||'/'||MES||'/'||AÑO||' 01:09:00','DD/MM/YYYY HH:MI:SS'); PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD, POLIZA, ..., FECHA_NOVED
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0093 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FECHA_NOVEDAD := TO_DATE(DIA||'/'||MES||'/'||AÑO||' 01:09:00','DD/MM/YYYY HH:MI:SS'); PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD, POLIZA, ..., FECHA_NOVED
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0094 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_TIPO_PORC = 'V' AND (V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N') | TASAS%NOTFOUND | NO_DATA_FOUND IVA
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_IVA_NO_ENCONTRADO);
  END;

  PROCEDURE t_0095 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_TIPO_PORC = 'V' AND (V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N') | TASAS%NOTFOUND | NO_DATA_FOUND IVA
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TASA_AMPARO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0096 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_TIPO_PORC = 'V' AND (V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N') | TASAS%NOTFOUND | NO_DATA_FOUND IVA
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CESION_SIN_ASISTENCIA);
  END;

  PROCEDURE t_0097 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE RSGOS_VGNTES_NVDDES SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + RETRO_NETA ... RIVN_TPO_NVDAD = NOVEDAD AND RIVN_FCHA_NVDAD = FECHA_NOVEDAD; SQ
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0098 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TIPO_TASA NOT IN ('M','U') (parámetros sin inicializar en la llamada de CESION_CONTRATO)
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0099 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_INGRESO_AMPARO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0100 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0101 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0102 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CURSOR AMPAROS: APR_TPO_AMPRO = 'A' AND APR_ESTDO_AMPRO = 'V'; TARIFACION = 'S' AND Juridico = 1 -> EXIT; RECHAZO = 73 -> RECHAZO := NULL
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RUTINA_RECHAZA);
  END;

  PROCEDURE t_0103 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TO_CHAR(PRIMERA_CUOTA,'MMYYYY') >= P_PERIODO OR TO_CHAR(SEGUNDA_CUOTA,'MMYYYY') >= P_PERIODO -> INSERT INTO RSGOS_VGNTES_NVDDES VALUES (PRIMERA_CUOTA,
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0104 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE SLCTDES_ESTDIOS SET SES_NMRO_PLZA = POLIZA WHERE SES_NMRO = :SOLICITUD; SQL%NOTFOUND -> ... WHERE SES_NMRO = (SELECT ARR_SES_NMRO FROM ARRNDTRI
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0105 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAZON IS NULL | PKG_OPERACION.PRC_DEV_PRIMAS(...) MENSAJE IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RAZON_DEVOLUCION_NULA);
  END;

  PROCEDURE t_0106 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAZON IS NULL | PKG_OPERACION.PRC_DEV_PRIMAS(...) MENSAJE IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0107 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAZON_POL IS NULL | MENSAJE IS NOT NULL tras PRC_DEV_PRIMAS_POLIZA
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RAZON_DEVOLUCION_NULA);
  END;

  PROCEDURE t_0108 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAZON_POL IS NULL | MENSAJE IS NOT NULL tras PRC_DEV_PRIMAS_POLIZA
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0109 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO DIRECCIONES (DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_USRIO, DI_SOLICITUD, DI_TPO_DRCCION, DI_FCHA_MDFCCION, DI_EX
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0110 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE DIRECCIONES SET DI_DIVPOL_CODIGO, DI_DIRECCION, DI_TLFNO, DI_ESTRTO, DI_AREA, DI_EXTNSION WHERE DI_SOLICITUD = :DIR.DI_SOLICITUD AND DI_TPO_DRC
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0111 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TIPO_POLIZA = 'I'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_INDIVIDUAL);
  END;

  PROCEDURE t_0112 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TIPO_RIESGO = 'CUM' (PLZAS.POL_TPORSGO)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_GARANTIA_820);
  END;

  PROCEDURE t_0113 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_PRS_NMRO_IDNTFCCION = 860005412; NVL(EXISTE_POL,0) > 0
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_NIT_BLOQUEADO);
  END;

  PROCEDURE t_0114 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NO_DATA_FOUND en DIRECCIONES tipo 'R', 'E' y por ARRNDTRIOS (ORDER BY DI_TPO_DRCCION DESC, ROWNUM = 1): IF :NOVEDADES = 17 AND :PARAMETER.P_CODIGO_MOD
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_RIESGO_REQUERIDA);
  END;

  PROCEDURE t_0115 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHAS_DIFERENTES);
  END;

  PROCEDURE t_0116 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :TIENE_SEGURO = 'S' AND :AMP.APR_CDGO_AMPRO = '01' AND :RVL_CNCPTO_VLOR = '02' AND :TIENE_CUOTA = 'S'
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CUOTA_YA_ASEGURADA);
  END;

  PROCEDURE t_0117 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Juridico := NOVEDAD_JURIDICO_AMPARO(...) = 1 AND :RVL_CNCPTO_VLOR = '01' AND :NUEVO_VALOR > :RVL_VLOR
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CANON_SINIESTRADA);
  END;

  PROCEDURE t_0118 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PORCENTAJE := :RVL_VLOR + (:RVL_VLOR * 40 / 100); :NUEVO_VALOR > PORCENTAJE
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CANON_REESTUDIO);
  END;

  PROCEDURE t_0119 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_AUMENTO = 'N' -> ROLLBACK
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_AUMENTO_SIN_CAMBIOS);
  END;

  PROCEDURE t_0120 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_AUMENTO = 'N' -> ROLLBACK
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_AUMENTO_HOGAR);
  END;

  PROCEDURE t_0121 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '3' AND ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SINIESTRO_NO_ENCONTRADO);
  END;

  PROCEDURE t_0122 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '3' AND ESTADO IN ('02','03') AND ESTADO_SINIESTRO != '03'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SINIESTRO_OBJETADO);
  END;

  PROCEDURE t_0123 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO NOT IN ('02','03') (no se compara con '01' en la forma)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_SIN_NOVEDADES);
  END;

  PROCEDURE t_0124 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVA_NMRO_ITEM FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_ITEM = SOLICITUD AND RVA_CDGO_AMPRO = CONCEPTO -> encontrado
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_YA_ASEGURADO);
  END;

  PROCEDURE t_0125 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ANT_AGENCIA = :NUEVA_AGENCIA
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DESTINO_IGUAL);
  END;

  PROCEDURE t_0126 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT PK_TERCEROS.F_NOMBRES(...), pol_estado_plza FROM PLZAS WHERE POL_NMRO_PLZA = :POL.NUEVA_AGENCIA; ESTADO_POLIZA != 'V' | NO_DATA_FOUND
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DESTINO_NO_EXISTE);
  END;

  PROCEDURE t_0127 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT PK_TERCEROS.F_NOMBRES(...), pol_estado_plza FROM PLZAS WHERE POL_NMRO_PLZA = :POL.NUEVA_AGENCIA; ESTADO_POLIZA != 'V' | NO_DATA_FOUND
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DESTINO_NO_VIGENTE);
  END;

  PROCEDURE t_0128 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NO_DATA_FOUND en RSGOS_RCBOS_NVDAD con REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RETIRO_NO_REGISTRADO);
  END;

  PROCEDURE t_0129 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TO_CHAR(FCHA_EXP_NVPOL,'YYYYMM') = TO_CHAR(FECHA_PERIODO,'YYYYMM') AND TO_CHAR(FECHA_RETIRO,'YYYYMM') != TO_CHAR(FECHA_PERIODO,'YYYYMM')
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CESION_ANTES_EXPEDICION);
  END;

  PROCEDURE t_0130 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD; NVL(EXISTE_ASEG,0) > 0
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SOLICITUD_VIGENTE_CESION);
  END;

  PROCEDURE t_0131 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO != '01'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CAMBIO_SOLO_BASICO);
  END;

  PROCEDURE t_0132 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :NUEVO_VALOR = 0
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_CERO);
  END;

  PROCEDURE t_0133 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC.DIRECCION IS NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_NUEVA_NULA);
  END;

  PROCEDURE t_0134 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT 1 FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A WHERE R.RVA_NMRO_ITEM = :DIR.DI_SOLICITUD AND A.APR_TRFCION_EXTRNA = 'S' encontrado AND PKG_OPERAC
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_HOGAR_SIN_ASISTENCIA);
  END;

  PROCEDURE t_0135 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '13' AND :DEV.DEVOLUCION < 1
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DEVOLUCION_MENOR_PESO);
  END;

  PROCEDURE t_0136 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DEV.DEVOLUCION > V_VLOR_PRMA AND V_VLOR_PRMA <> 0
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DEVOLUCION_SUPERA_PRIMA);
  END;

  PROCEDURE t_0137 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_FCHA_INGRSO_CP IS NOT NULL AND TRUNC(SYSDATE) >= TRUNC(ADD_MONTHS(V_FCHA_INGRSO_CP,12))
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CP_MAS_DE_UN_ANIO);
  END;

  PROCEDURE t_0138 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_TNE_SNSTRO_CP > 0
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CP_CON_SINIESTRO);
  END;

  PROCEDURE t_0139 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_FCHA_RTRO_CP IS NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CP_NO_RETIRADA);
  END;

  PROCEDURE t_0140 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :FECHA_NVDAD IS NULL
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_NOVEDAD_NULA);
  END;

  PROCEDURE t_0141 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SES.SES_FCHA_INGRSO IS NOT NULL AND :FECHA_NVDAD < :SES.SES_FCHA_INGRSO
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_MENOR_INGRESO_CANON);
  END;

  PROCEDURE t_0142 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SES.SES_FCHA_INGRSO IS NULL AND :rav.rvl_cncpto_vlor != '01' AND (trunc(:rav.FECHA_NVDAD) < to_date(:global.fecha_canon,'yyyymmdd') | :FECHA_NVDAD < 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_MENOR_ANCLA_CANON);
  END;

  PROCEDURE t_0143 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SUBSTR(TO_CHAR(:FECHA_NVDAD),1,2) != '01'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIA_FECHA_NOVEDAD);
  END;

  PROCEDURE t_0144 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYY')) < (TO_NUMBER(TO_CHAR(SYSDATE,'YYYY')) - 1)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_ANIO_FECHA_MENOR);
  END;

  PROCEDURE t_0145 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYYMM')) > TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE,1),'YYYYMM'))
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERIODO_FECHA_MAYOR);
  END;

  PROCEDURE t_0146 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :FECHA_NVDAD < ADD_MONTHS(SYSDATE,-12)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_MENOR_12_MESES);
  END;

  PROCEDURE t_0147 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(9) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD > 0 AND :CONTROL.NOVEDADES = '01' AND :RAV.RVL_CNCPTO_VLOR = '02' AND TO_CHAR(:FECH
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_FECHA_DIFERENTE_PERIODO);
  END;

  PROCEDURE t_0148 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIR.DI_ESTRTO IS NOT NULL AND :DIR.DI_ESTRTO NOT IN (1,2,3,4,5,6,7)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_ESTRATO_INVALIDO);
  END;

  PROCEDURE t_0149 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC.ESTRATO_INMBLE IS NOT NULL AND :DRC.ESTRATO_INMBLE NOT IN (1,2,3,4,5,6,7)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_ESTRATO_INVALIDO);
  END;

  PROCEDURE t_0150 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC2.ESTRATO IS NOT NULL AND :DRC2.ESTRATO NOT IN (1,2,3,4,5,6,7)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_ESTRATO_INVALIDO);
  END;

  PROCEDURE t_0151 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ESTRTO IS NOT NULL AND :ESTRTO NOT IN (1,2,3,4,5,6,7)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_ESTRATO_INVALIDO);
  END;

  PROCEDURE t_0152 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIR.DI_AREA IS NOT NULL AND (NVL(:DIR.DI_AREA,0) < 1 OR NVL(:DIR.DI_AREA,0) > 400)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AREA_INVALIDA);
  END;

  PROCEDURE t_0153 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC.DI_AREA IS NOT NULL AND (NVL(:DRC.DI_AREA,0) < 1 OR NVL(:DRC.DI_AREA,0) > 400)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AREA_INVALIDA);
  END;

  PROCEDURE t_0154 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC2.DI_AREA IS NOT NULL AND (NVL(:DRC2.DI_AREA,0) < 1 OR NVL(:DRC2.DI_AREA,0) > 400)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AREA_INVALIDA);
  END;

  PROCEDURE t_0155 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SES.DI_AREA IS NOT NULL AND (NVL(:SES.DI_AREA,0) < 1 OR NVL(:SES.DI_AREA,0) > 400)
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AREA_INVALIDA);
  END;

  PROCEDURE t_0156 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:DIR.DI_DIVPOL_CODIGO,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_SIN_COBERTURA);
  END;

  PROCEDURE t_0157 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:DIR.DI_DIVPOL_CODIGO,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_NO_ENCONTRADA);
  END;

  PROCEDURE t_0158 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:DIV_PLTCA_INMBLE,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_SIN_COBERTURA);
  END;

  PROCEDURE t_0159 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:DIV_PLTCA_INMBLE,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_NO_ENCONTRADA);
  END;

  PROCEDURE t_0160 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:div_politica,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_SIN_COBERTURA);
  END;

  PROCEDURE t_0161 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:div_politica,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_NO_ENCONTRADA);
  END;

  PROCEDURE t_0162 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:div_pltca,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_SIN_COBERTURA);
  END;

  PROCEDURE t_0163 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FUN_CIUDADES_AUTORIZADAS(:div_pltca,:PARAMETER.P_CODIGO_SUCURSAL) = 'N'
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CIUDAD_NO_ENCONTRADA);
  END;

  PROCEDURE t_0164 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIR.DI_DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_ESTANDAR);
  END;

  PROCEDURE t_0165 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC.DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_ESTANDAR);
  END;

  PROCEDURE t_0166 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC2.DIRECCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_ESTANDAR);
  END;

  PROCEDURE t_0167 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :NOVEDADES IN ('01') AND :SES.SES_DRCCION IS NOT NULL -> PRC_VALIDAR_DIRECCION; :SES.SES_DRCCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_ESTANDAR);
  END;

  PROCEDURE t_0168 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :NOVEDADES IS NULL
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_NOVEDAD_NULA);
  END;

  PROCEDURE t_0169 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SOLICITUD IS NULL
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SOLICITUD_NULA);
  END;

  PROCEDURE t_0170 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NO_DATA_FOUND en PLZAS WHERE POL_NMRO_PLZA = :DEVO.AGENCIA AND POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DEVOLUCION_NO_EXISTE);
  END;

  PROCEDURE t_0171 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NVL(TASA,0) = 0
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RIESGO_NO_ASEGURADO_AMPARO);
  END;

  PROCEDURE t_0172 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NVL(TASA,0) = 0
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TASA_RIESGO_CERO);
  END;

  PROCEDURE t_0173 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DEV.DEVOLUCION IS NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_DEVOLUCION_NULO);
  END;

  PROCEDURE t_0174 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DEVO.AGENCIA IS NULL | :DEVO.DEVOLUCION_POL IS NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DEVOLUCION_NULA);
  END;

  PROCEDURE t_0175 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DEVO.AGENCIA IS NULL | :DEVO.DEVOLUCION_POL IS NULL
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS_POLIZA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_DEVOLUCION_NULO);
  END;

  PROCEDURE t_0176 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_TRUE) ELSE PROPERTY_FALSE
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_NO_MODIFICABLE);
  END;

  PROCEDURE t_0177 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' -> SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_TRUE) ELSE PROPERTY_FALSE
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_NO_EXISTE);
  END;

  PROCEDURE t_0178 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(1) FROM Cnv_Radicaciones R, Cnv_Convenio_Particular Cp WHERE R.Solicitud = :Slc.Solicitud AND R.Codigo_Convenio = Cp.Codigo_Convenio AND 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_CONVENIO);
  END;

  PROCEDURE t_0179 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SES_NMRO_PLZA, SES_DSTNO_INMBLE, SES_TPO_INMBLE, PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION), SES_CNON_ARRNDMNTO, SES_CTA_ADM
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0180 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NO_DATA_FOUND en SLCTDES_ESTDIOS y NO_DATA_FOUND en RSGOS_VGNTES (rvi_nmro_item = :SOLICITUD) y en RSGOS_RCBOS (rir_nmro_item = :SOLICITUD AND rownum 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SOLICITUD_NO_EXISTE);
  END;

  PROCEDURE t_0181 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NO_DATA_FOUND en SLCTDES_ESTDIOS y NO_DATA_FOUND en RSGOS_VGNTES (rvi_nmro_item = :SOLICITUD) y en RSGOS_RCBOS (rir_nmro_item = :SOLICITUD AND rownum 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REGISTROS_DUPLICADOS);
  END;

  PROCEDURE t_0182 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT DI_DIVPOL_CODIGO, DI_DIRECCION, DI_ESTRTO, NOM_CIU, DI_AREA FROM DIRECCIONES, V_DIVISION_POLITICAS WHERE DI_SOLICITUD = :SOLICITUD AND DI_TPO_D
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0183 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), RVI_NMRO_PLZA, RVI_FCHA_DSDE_ACTUAL FROM RSGOS_VGNTES WHERE RVI_NM
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DOS_POLIZAS);
  END;

  PROCEDURE t_0184 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), RVI_NMRO_PLZA, RVI_FCHA_DSDE_ACTUAL FROM RSGOS_VGNTES WHERE RVI_NM
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0185 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_ESTADO_PLZA, POL_TPOPLZA, POL_TPORSGO, POL_ASSTNCIA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_SUC_CDGO = :PARAMETER.P_CODIGO_
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_NO_ENCONTRADA);
  END;

  PROCEDURE t_0186 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_PRS_NMRO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), POL_ESTADO_PLZA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAM
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_NOMBRE_POLIZA_NO_ENCONTRADO);
  END;

  PROCEDURE t_0187 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_PRS_NMRO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), POL_ESTADO_PLZA FROM PLZAS WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND POL_CDGO_CLSE = :PARAM
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0188 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO WHERE APR_TRFCION_EXTRNA = 'S'; SELECT RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMPARO_HOGAR 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONSULTA);
  END;

  PROCEDURE t_0189 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT APR_CDGO_AMPRO FROM AMPROS_PRDCTO WHERE APR_TRFCION_EXTRNA = 'S'; SELECT RVL_VLOR FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMPARO_HOGAR 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_HOGAR);
  END;

  PROCEDURE t_0190 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(9) FROM V_TIPO_INMUEBLE WHERE VALOR = :SES_DSTNO_INMBLE; V_VALTPINM = 0
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TIPO_INMUEBLE_DESTINO);
  END;

  PROCEDURE t_0191 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '11' AND :SES.SES_DSTNO_INMBLE = 'C' AND NVL(:SES.DI_AREA,0) = 0 AND NVL(:DRC.DI_AREA,0) = 0 AND NVL(:DRC2.DI_AREA,0) = 0 AND :N
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_METRAJE_REQUERIDO);
  END;

  PROCEDURE t_0192 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Si_Convenios >= 1 AND :Amp.APR_CDGO_AMPRO = '08' AND :Control.Novedades = '04' | Si_Convenios >= 1 AND :Control.Novedades = '06'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONVENIO_AUMENTO_INTEGRAL);
  END;

  PROCEDURE t_0193 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Si_Convenios >= 1 AND :Amp.APR_CDGO_AMPRO = '08' AND :Control.Novedades = '04' | Si_Convenios >= 1 AND :Control.Novedades = '06'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_CESION_SIN_TASAS_CONVENIO);
  END;

  PROCEDURE t_0194 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ESTADO_POLIZA != 'V' AND :NOVEDADES != :GLOBAL.NOVEDAD_CESION
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_NO_VIGENTE);
  END;

  PROCEDURE t_0195 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO IN ('02','03') | :AMP.APR_LMTCION_TPO = 'S' (novedades 04,05,03,10,15,17)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_SIN_NOVEDADES);
  END;

  PROCEDURE t_0196 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO IN ('02','03') | :AMP.APR_LMTCION_TPO = 'S' (novedades 04,05,03,10,15,17)
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_NOVEDAD_NO_PERMITIDA_AMPARO);
  END;

  PROCEDURE t_0197 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '2' | :REN_FCHA_NVDAD IS NOT NULL AND :POLIZA_RETIRO = :SES_NMRO_PLZA AND TO_CHAR(:PERIODO_RETIRO,'MMYYYY') = :GLOBAL.PER
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_MODULO_NO_PERMITIDO);
  END;

  PROCEDURE t_0198 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '2' | :REN_FCHA_NVDAD IS NOT NULL AND :POLIZA_RETIRO = :SES_NMRO_PLZA AND TO_CHAR(:PERIODO_RETIRO,'MMYYYY') = :GLOBAL.PER
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REINGRESO_MISMO_PERIODO);
  END;

  PROCEDURE t_0199 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '2' | :REN_FCHA_NVDAD IS NOT NULL AND :POLIZA_RETIRO = :SES_NMRO_PLZA AND TO_CHAR(:PERIODO_RETIRO,'MMYYYY') = :GLOBAL.PER
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REINGRESO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0200 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO = '2'; SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :SOLICITUD AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO 
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_MODULO_NO_PERMITIDO);
  END;

  PROCEDURE t_0201 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' | NOT (:RAV.RVL_VLOR != 0 OR (:RAV.RVL_VLOR = 0 AND :rav.rvl_cncpto_vlor = '02'))
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_CERO);
  END;

  PROCEDURE t_0202 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' | NOT (:RAV.RVL_VLOR != 0 OR (:RAV.RVL_VLOR = 0 AND :rav.rvl_cncpto_vlor = '02'))
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AUMENTO_A_CERO);
  END;

  PROCEDURE t_0203 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' | NOT (:RAV.RVL_VLOR != 0 OR (:RAV.RVL_VLOR = 0 AND :rav.rvl_cncpto_vlor = '02'))
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SOLICITUD_NO_ASEGURADA);
  END;

  PROCEDURE t_0204 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO != '2' para 07, 06, 03, 15, 17, 05, 02, 01
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_NOVEDAD_DESCONOCIDA);
  END;

  PROCEDURE t_0205 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :PARAMETER.P_CODIGO_MODULO != '2' para 07, 06, 03, 15, 17, 05, 02, 01
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_MODULO_NO_PERMITIDO);
  END;

  PROCEDURE t_0206 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALIDA_ESTUVO_ASEGURADA = 0 AND :AMP.APR_CDGO_AMPRO = '13' | Reingreso_Menor_Doce_Meses(:AMP.APR_CDGO_AMPRO) <> 1 | SELECT 'S' FROM RETIROS_SEGURO_COB
    PKG_NVDDES_AMPRS.PRC_REINGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REINGRESO_NO_ASEGURADA);
  END;

  PROCEDURE t_0207 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALIDA_ESTUVO_ASEGURADA = 0 AND :AMP.APR_CDGO_AMPRO = '13' | Reingreso_Menor_Doce_Meses(:AMP.APR_CDGO_AMPRO) <> 1 | SELECT 'S' FROM RETIROS_SEGURO_COB
    PKG_NVDDES_AMPRS.PRC_REINGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REINGRESO_MAS_DE_UN_ANIO);
  END;

  PROCEDURE t_0208 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALIDA_ESTUVO_ASEGURADA = 0 AND :AMP.APR_CDGO_AMPRO = '13' | Reingreso_Menor_Doce_Meses(:AMP.APR_CDGO_AMPRO) <> 1 | SELECT 'S' FROM RETIROS_SEGURO_COB
    PKG_NVDDES_AMPRS.PRC_REINGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_REINGRESO_RETIRO_AUTOMATICO);
  END;

  PROCEDURE t_0209 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.RVL_VLOR != 0 AND :PARAMETER.P_CODIGO_MODULO = '2'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_MODULO_NO_PERMITIDO);
  END;

  PROCEDURE t_0210 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RAV.RVL_VLOR != 0 AND :PARAMETER.P_CODIGO_MODULO = '2'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SOLICITUD_NO_ASEGURADA);
  END;

  PROCEDURE t_0211 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT di_direccion FROM direcciones WHERE di_solicitud = :ses_nmro AND di_tpo_drccion = 'R' -> encontrado
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_RIESGO_EXISTE);
  END;

  PROCEDURE t_0212 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT VPR_DSCRPCION FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND VPR_CDGO = :RVL_CNCPTO_VLOR -> NO_DATA_FOUND | :RAV.RVL_CNCPT
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CONCEPTO_NO_EXISTE);
  END;

  PROCEDURE t_0213 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :FECHA_NVDAD >= ADD_MONTHS(SYSDATE,-12) AND :AMP.APR_CDGO_AMPRO NOT IN ('02','03')
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_INGRESO_FUERA_VENTANA);
  END;

  PROCEDURE t_0214 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RCN_TPO_CDGO, RCN_DSCRPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; TIPO = 'E' | :AMP.APR_CDGO
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CODIGO_RECHAZO_NO_EXISTE);
  END;

  PROCEDURE t_0215 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RCN_TPO_CDGO, RCN_DSCRPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; TIPO = 'E' | :AMP.APR_CDGO
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0216 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RCN_TPO_CDGO, RCN_DSCRPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO; TIPO = 'E' | :AMP.APR_CDGO
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0217 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO) = 1 AND respuesta = ALERT_BUTTON1 -> RETURN
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_SINIESTRADA_NO_CONFIRMADA);
  END;

  PROCEDURE t_0218 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO IN ('02','03','04') AND EXISTE RSGOS_VGNTES_AMPRO RVA_CDGO_AMPRO = '05' | :RAV.RVL_VLOR = 0 AND :AMP.APR_CDGO_AMPRO not in ('01','
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_AMPARO_DANOS_FALTANTES);
  END;

  PROCEDURE t_0219 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO IN ('02','03','04') AND EXISTE RSGOS_VGNTES_AMPRO RVA_CDGO_AMPRO = '05' | :RAV.RVL_VLOR = 0 AND :AMP.APR_CDGO_AMPRO not in ('01','
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_AMPARO_NO_ASEGURADO);
  END;

  PROCEDURE t_0220 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :G
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_VALIDACION);
  END;

  PROCEDURE t_0221 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :G
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_RECHAZO_NO_CONFIRMADO);
  END;

  PROCEDURE t_0222 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :G
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_TRANSACCION_ABORTADA);
  END;

  PROCEDURE t_0223 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :G
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_SOLICITUD_SINIESTRADA);
  END;

  PROCEDURE t_0224 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO = '01' AND RVL_CNCPTO_VLOR IN ('02') -> :GLOBAL.NOVEDAD_RETIRO := '04'; PKG_OPERACION.PRC_NOVEDADES(..., VALOR, CERTIFICADO, 0, :G
    PKG_NVDDES_AMPRS.PRC_RETIRAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_MENSAJE_RESTRINGIDO);
  END;

  PROCEDURE t_0225 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRC2.DIRECCION IS NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_NUEVA_NULA);
  END;

  PROCEDURE t_0226 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :NUEVO_VALOR = 0 AND :RVL_CNCPTO_VLOR != '02' | :RVL_VLOR != :NUEVO_VALOR -> V_AUMENTO := 'S'
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_VALOR_CERO);
  END;

  PROCEDURE t_0227 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :POL.NUEVA_AGENCIA IS NULL
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_POLIZA_DESTINO_NULA);
  END;

  PROCEDURE t_0228 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMP.APR_CDGO_AMPRO != '01'
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_CESION_SOLO_BASICO);
  END;

  PROCEDURE t_0229 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Juridico = 1 -> FOR cada DVA_FCHA_MRA de DDAS_VGNTES_ARRNDMNTOS con DVA_ESTDO IN ('01','03'): UPDATE AVSOS_SNSTROS SET SNA_NMRO_PLZA = :NUEVA_AGENCIA;
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_NTF_ACTUALIZA_SINIESTROS);
  END;

  PROCEDURE t_0230 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Juridico = 1 -> FOR cada DVA_FCHA_MRA de DDAS_VGNTES_ARRNDMNTOS con DVA_ESTDO IN ('01','03'): UPDATE AVSOS_SNSTROS SET SNA_NMRO_PLZA = :NUEVA_AGENCIA;
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0231 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT L.LIR_LMTE_INDMNZCION INTO V_LIMITE FROM LMTES_IND_RSGOS L WHERE LIR_NMRO_ITEM = :SOLICITUD AND LIR_FCHA_MRA = FECHA_MORA; V_LIMITE = 0 | V_TIE
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_LIMITE_PAGOS_NO_EXISTE);
  END;

  PROCEDURE t_0232 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT L.LIR_LMTE_INDMNZCION INTO V_LIMITE FROM LMTES_IND_RSGOS L WHERE LIR_NMRO_ITEM = :SOLICITUD AND LIR_FCHA_MRA = FECHA_MORA; V_LIMITE = 0 | V_TIE
    PKG_NVDDES_AMPRS.PRC_CEDER_CONTRATO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_PERSISTENCIA);
  END;

  PROCEDURE t_0233 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_VALOR > 200000 -> SHOW_ALERT('MSG_PREGUNTA') = ALERT_BUTTON1 -> 'S' ELSE 'N'
    PKG_NVDDES_AMPRS.PRC_DEVOLVER_PRIMAS(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DEVOLUCION_ALTA_NO_CONFIRMADA);
  END;

  PROCEDURE t_0234 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL
    PKG_NVDDES_AMPRS.PRC_CAMBIAR_INMUEBLE(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_ERR_DIRECCION_RIESGO_NULA);
  END;

  PROCEDURE t_0235 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: MENSAJE IS NULL AND :AMP.APR_CDGO_AMPRO = 13
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0236 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM=:SOLICITUD > 0 -> TIENE_SEGURO='S'; SELECT COUNT(8) FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM=
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0237 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RVL_CNCPTO_VLOR = '02' AND :NUEVO_VALOR = 0 -> NULL | :AMP.APR_CDGO_AMPRO != '01' AND :RVL_VLOR != 0 -> rechazo := 21
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0238 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ENTRO = 0 AND (rama con RECHAZO tipo distinto de 'E')
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0239 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :GLOBAL.UPD_DIR := '1'; :DIRECCION2 := :SES_DRCCION
    PKG_NVDDES_AMPRS.PRC_INGRESAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0240 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM rsgos_vgntes R WHERE R.RVI_NMRO_ITEM = :SOLICITUD = 0 -> SUSPENSION(:PARAMETER.P_CODIGO_RAMO,:SOLICITUD,:AMP.APR_CDGO_AMPRO)
    PKG_NVDDES_AMPRS.PRC_RETIRAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0241 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ENTRO = 0 -> insertar_auditoria('RSGOS_VGNTES_NVDDES', to_char(sysdate), :AMP.APR_CDGO_AMPRO, ..., :GLOBAL.NOVEDAD_INGRESO, ..., 'Pasa el límite permi
    PKG_NVDDES_AMPRS.PRC_AUMENTAR_VALOR(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

  PROCEDURE t_0242 IS
    l_entrada PKG_NVDDES_AMPRS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_NVDDES_AMPRS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DIR.DI_USRIO := :PARAMETER.P_CODIGO_USUARIO; :DIR.DI_FCHA_MDFCCION := SYSDATE
    PKG_NVDDES_AMPRS.PRC_INGRESAR_DIRECCION_RIESGO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_NVDDES_AMPRS.C_OK);
  END;

END PKG_NVDDES_AMPRS_TEST;
/
