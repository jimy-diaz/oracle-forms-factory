CREATE OR REPLACE PACKAGE BODY PKG_LQDCN_SNSTROS_TEST AS

  FUNCTION f_entrada_base RETURN PKG_LQDCN_SNSTROS.T_ENTRADA IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA;
  BEGIN
    l_entrada.P_USUARIO := 'UTPLSQL';
    l_entrada.P_NMRO_SLCTUD := 6341511;
    l_entrada.P_NMRO_SNSTRO := 2026101484;
    l_entrada.P_RAM_CDGO := '12';
    l_entrada.P_FCHA_MRA := TO_DATE('2026-10-01', 'YYYY-MM-DD');
    l_entrada.P_CDGO_AMPRO := '01';
    l_entrada.P_CNCPTO_VLOR := '03';
    l_entrada.P_VLOR_AVSDO := 100000;
    l_entrada.P_VLOR_AVSDO_PREVIO := 100000;
    l_entrada.P_ADICIONALES := 'N';
    RETURN l_entrada;
  END;

  PROCEDURE t_0001 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0002 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0003 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0004 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0005 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0006 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0007 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRV_VLOR_AVSDO < :DRV_ASGRDO AND :GLOBAL.ADICIONALES = 'N' -> PR_CAMBIO_SEGURO(MENSAJE)
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_NTF_ACTUALIZA_VALOR_MENOR);
  END;

  PROCEDURE t_0008 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF MENSAJE IS NULL THEN :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO; :DRV_ASGRDO := :DRV_VLOR_AVSDO; :VSN.VSN_VLOR_CNST
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0009 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FECHA := TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 12:01:06'; FECHA_AUMENTO := TO_DATE(FECHA,'DD/MM/YYYY H24:MI:SS')
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0010 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PRC_NOVEDADES(... :DRV_ASGRDO, CERTIFICADO, :DRV_VLOR_AVSDO, :GLOBAL.NOVEDAD_AUMENTO, ENTRO, ..., MENSAJE, ...,
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0011 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(MENSAJE||SQLERRM,'E',FALSE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',TRUE)
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_NOVEDAD_AUMENTO);
  END;

  PROCEDURE t_0012 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF MENSAJE IS NULL AND :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CORREGIR_LIQ_AUMENTOS(:DVA_NMRO_SLCTUD,:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:AMS.
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CORRECCION_LIQUIDACIONES);
  END;

  PROCEDURE t_0013 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT AMN_VLOR INTO VALOR FROM AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND AMN_SLCTUD = :DVA_NMRO_SLCTUD AND AMN_FCHA_MRA = :DVA_FCHA
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CUOTA_AUMENTO);
  END;

  PROCEDURE t_0014 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALOR_NUEVO := NUEVO_VALOR/30; VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL; VLOR := VALOR_NUEVO - VALOR_ANTER; IF VLOR <> 0 THEN DIAS := FU_RESTA_M
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0015 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO,LQT_NMRO_SNSTRO,LQT_FCHA_DSDE,LQT_FCHA_HSTA,LQT_TPO_LQDCION,USUARIO,DIAS,LQT_FCHA_MRA,RAM_CDGO,VLQ_CDGO_AM
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CORRECCION_LIQUIDACIONES);
  END;

  PROCEDURE t_0016 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_LQDCION SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR WHERE VLQ_NMRO_SLCTUD = P.VLQ_NMRO_SLCTUD AND VLQ_TPO_LQDCION = P.VLQ_TPO_LQDCION AN
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_ACTUALIZAR_VALOR_ORIGINAL);
  END;

  PROCEDURE t_0017 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: TPO_LQDCION := '04'
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0018 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VS
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0019 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.VLDO = 'N' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2 ELSIF :VSN.DRV_FCHA_DSDE1 != :VSN.DRV
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0020 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN :VSN.
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0021 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE ME
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0022 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN MENOR_VLOR := :VSN.DRV_VLOR1 ELSE MENOR_VLOR := :VSN
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0023 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :TAP_TPO_TSA = 'M' THEN MENOR_VLOR := MENOR_VLOR/30; IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0024 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSIF :TAP_TPO_TSA = 'U' THEN IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN MENOR_VLOR := :VSN.DRV_VLOR_AVSDO ELSE MENOR_VLOR := :VSN.DRV_VLOR1; :DRV_
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0025 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN_PRDOS = 2 THEN :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE); IF MENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(MENSAJE,'E',
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CALCULO_DIAS);
  END;

  PROCEDURE t_0026 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN IF :GLOBAL.RETIRO = 'S' THEN :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,:DRV_FCHA_DSDE1,MENSAJE); DESDE := :DR
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CALCULO_DIAS);
  END;

  PROCEDURE t_0027 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1,1) AND :SNA_DSCRPCION_ESTDO != 'A' THEN DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1,1) ELSE DESDE := :DRV_FCHA
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0028 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN :DRV_FCHA_HSTA1 := 
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0029 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,:SNA_PRDO,:SNA_NMRO_SNSTRO,DESDE,:DRV_FCHA_HSTA1,TPO_LQDCION,:PARAMETER.P_CODIGO_USUARIO,:DRV_DIAS1,:DVA_F
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_LIQUIDACION_NO_REALIZADA);
  END;

  PROCEDURE t_0030 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :SNA.SNA_RAM_CDGO AND VLQ_CDGO_AMPRO = :AM
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_LIQUIDACION);
  END;

  PROCEDURE t_0031 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO; EXCEPTION WHEN OT
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_DETALLE_LIQUIDACION);
  END;

  PROCEDURE t_0032 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE LQDCNES WHERE LQD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND LQD_TPO_LQDCION = '04' AND LQD_PRDO = :SNA_PRDO; EXCEPTION WHEN OTHERS THEN NULL
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_DETALLE_LIQUIDACION);
  END;

  PROCEDURE t_0033 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_AVSDO*:VSN_PRDOS; :VSN.DRV_VLOR2 := 0; :VSN.DRV_DIAS1 := :VSN_PRDOS*30
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0034 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDG
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_VALOR_BASE);
  END;

  PROCEDURE t_0035 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE FROM VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = :SNA_NMRO_ITEM AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = :VSN_RAM_CDGO AND VLQ_CDGO_AMPRO = :VSN_C
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_LIQUIDACION);
  END;

  PROCEDURE t_0036 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE AMNTOS_SNSTROS WHERE AMN_NMRO_SNSTRO = SINIESTRO AND AMN_RAM_CDGO = RAMO AND AMN_SLCTUD = SOLICITUD AND AMN_CNCPTO = CONCEPTO
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_AUMENTOS);
  END;

  PROCEDURE t_0037 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE VLRES_LQDCION WHERE VLQ_NMRO_SLCTUD = SOLICITUD AND VLQ_PRDO = :SNA_PRDO AND VLQ_RAM_CDGO = RAMO AND VLQ_CDGO_AMPRO = AMPARO AND VLQ_CNCPTO_VLO
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_LIQUIDACION);
  END;

  PROCEDURE t_0038 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE LQDCNES_DTLLE WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_TPO_LQDCION = '04' AND LQT_PRDO = :SNA_PRDO AND LQT_NMRO_SNSTRO = SINIESTRO AND LQT_RAM
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_BORRAR_DETALLE_LIQUIDACION);
  END;

  PROCEDURE t_0039 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS; AMS_VLOR_AVSDO, SNA_VLOR_AVSDO, DVA.SUM_SNA_VLOR_AVSDO := NVL(acum,0) - NVL(:AMS.SVE_VSN_VLOR
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0040 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN recalcula AMS_VLOR_CNSTTDO, SNA_VLOR_CNSTTDO, SUM_SNA_VLOR_CNSTTDO
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0041 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO -> SELECT RVI_FCHA_DSDE_ACTUAL INTO :DRV_FCHA_DSDE1 FROM RSGOS_VGNTES WHERE R
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_NTF_RIESGO_NO_VIGENTE);
  END;

  PROCEDURE t_0042 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_PERIODO := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); EXCEPTION WHEN OTHERS
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_PERIODO_NO_DISPONIBLE);
  END;

  PROCEDURE t_0043 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OPERACION.PRC_VALIDA_MANUAL('N', :GLOBAL.NOVEDAD_AUMENTO, :DVA_NMRO_SLCTUD, :DVA_NMRO_PLZA, :DVA_CLSE_PLZA, :DVA_RAM_CDGO, :AMS.AMS_CDGO_AMPRO, FE
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_VALIDA_MANUAL_NO_DISPONIBLE);
  END;

  PROCEDURE t_0044 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PROCEDURE PR_CAMBIO_SEGURO(MENSAJE1 OUT VARCHAR2): MENSAJE1 sin asignación; el llamador usa PR_CAMBIO_SEGURO(MENSAJE) con su propia variable local
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_AUMENTO_RECHAZADO);
  END;

  PROCEDURE t_0045 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); EXCEPTION WHEN OTHERS; IF FCHA_PGO IS NULL
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_PAGO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0046 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); EXCEPTION WHEN OTHERS; IF FCHA_PGO IS NULL
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_PAGO_NO_DISPONIBLE);
  END;

  PROCEDURE t_0047 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVL_VLOR INTO :VSN.DRV_ASGRDO FROM RSGOS_VGNTES_AVLOR WHERE RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND RVL_NMRO_ITEM = :SNA.SNA_NMRO_ITEM AND RVL
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0048 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO WHERE <clave: VSN_NMRO_SNSTRO, VSN_RAM_CDGO, VSN_CDGO_AMPRO, VSN_CNCPTO_VLOR>; PRE-UPDATE: I
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0049 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') -> IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CAMBIA_LIQUIDACION
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0050 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN PR_ENVIA_LIQUIDACION
    PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0051 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_FCHA_DSDE2 IS NULL AND TO_CHAR(:DVA_FCHA_MRA,'DD') <> '01' AND :GLOBAL.RETIRO = 'S' THEN :VSN.DRV_FCHA_DSDE2 := :DVA_FCHA_MRA; :VSN.DRV_FC
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_RETIRO);
  END;

  PROCEDURE t_0052 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO AND :ANT_VLOR_AVSDO IS NOT NULL -> :DRV_VLOR_AVSDO :
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_CAMBIO_VLOR_SINIESTRO);
  END;

  PROCEDURE t_0053 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE de IF :DRV_VLOR_AVSDO < :DRV_ASGRDO
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_NTF_VALOR_MAYOR_ASEGURADO);
  END;

  PROCEDURE t_0054 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_SIN_CONCEPTO_RECUPERACION);
  END;

  PROCEDURE t_0055 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_RECUPERACION_EN_CERO);
  END;

  PROCEDURE t_0056 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_VLOR_AVSDO = 0
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_AVISADO_CERO);
  END;

  PROCEDURE t_0057 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF RECHAZO IS NOT NULL THEN SELECT RCN_TPO_CDGO, RCN_DSCRPCION INTO TIPO, DESCRIPCION FROM RCHZOS_NVDDES WHERE RCN_CDGO = RECHAZO AND RCN_RAM_CDGO = :
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_RECHAZO_NO_CATALOGADO);
  END;

  PROCEDURE t_0058 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TIPO = 'E' THEN MOSTRAR_MENSAJE(...,'E',FALSE); MENSAJE := 'ERROR'
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_AUMENTO_RECHAZADO);
  END;

  PROCEDURE t_0059 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_DESDE_MENOR_MORA);
  END;

  PROCEDURE t_0060 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF MENOR_VLOR > 0 THEN ... ELSE MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liqui
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_VALOR_LIQUIDAR_NO_POSITIVO);
  END;

  PROCEDURE t_0061 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_DIAS1 > 60 THEN
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_MAXIMO_DIAS_LIQUIDACION);
  END;

  PROCEDURE t_0062 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_DESDE_MENOR_MORA);
  END;

  PROCEDURE t_0063 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_FCHA_DSDE2 < :DVA_FCHA_MRA THEN
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_FECHA_DESDE_MENOR_MORA);
  END;

  PROCEDURE t_0064 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: concepto ya registrado (existe en VLRES_SNSTROS) AND DRV_VLOR_AVSDO distinto del valor guardado => rechazo
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_EDICION_CONCEPTO_REGISTRADO);
  END;

  PROCEDURE t_0065 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE (TIPO <> 'E'): MENSAJE := NULL; PRC_NOVEDADES(... MENSAJE ...); sin IF MENSAJE IS NOT NULL posterior
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_ERR_NOVEDAD_AUMENTO);
  END;

  PROCEDURE t_0066 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT VPR_TPO_VLOR INTO :VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO AND VPR_CDGO = :VSN_CNCPTO_VLOR; EXCEPTION WHEN NO_DATA_FO
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0067 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF ENTRO = 0 THEN insertar_auditoria('RSGOS_VGNTES_NVDDES', TO_CHAR(SYSDATE), :AMS.AMS_CDGO_AMPRO, :DVA_RAM_CDGO, TO_CHAR(:DVA_NMRO_SLCTUD), TO_CHAR(:
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0068 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(.
    PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0069 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO; :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; :ANT_VLOR_AVSDO := :DRV_VLOR_AVSDO
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0070 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :GLOBAL.GENERA = 'N' AND :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS <> :AMS.SVE_VSN_VLOR_AVSDO
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0071 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :GLOBAL.NOVEDAD_AUMENTO := '04'
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0072 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FROM LQDCNES_DTLLE, VLRES_LQDCION WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_HSTA >= P_FCHA_DSDE AND VLQ_* = LQT_* AND VLQ_CDGO_AMPRO = '01' AND V
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0073 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VALIDAR_DVA = 'N' THEN VALIDAR_CUOTA; IF FU_ACTUALIZA_DEUDA(...)
    PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

  PROCEDURE t_0074 IS
    l_entrada PKG_LQDCN_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_LQDCN_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 ... IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0
    PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_LQDCN_SNSTROS.C_OK);
  END;

END PKG_LQDCN_SNSTROS_TEST;
/
