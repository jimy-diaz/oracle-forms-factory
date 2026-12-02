CREATE OR REPLACE PACKAGE BODY PKG_RGSTRO_SNSTROS_TEST AS

  FUNCTION f_entrada_base RETURN PKG_RGSTRO_SNSTROS.T_ENTRADA IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA;
  BEGIN
    l_entrada.P_USUARIO := 'UTPLSQL';
    l_entrada.P_NMRO_SLCTUD := 6341511;
    l_entrada.P_CDGO_SUCURSAL := 2501;
    l_entrada.P_CDGO_COMPANIA := 40;
    RETURN l_entrada;
  END;

  PROCEDURE t_0001 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0002 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0003 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0004 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Entrada válida y solicitud en estado que permite la operación.
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0005 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE DDAS_VGNTES_ARRNDMNTOS WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_FCHA_MRA = FECHA_MORA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0006 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_NMRO_PLZA, POL_TPOPLZA, POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL, POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON INTO ... FROM P
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_OTRA_SUCURSAL);
  END;

  PROCEDURE t_0007 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN :POLIZA_DESEMPLEO := 'SI'; :MARCA_POLIZA := 'D'; MOSTRAR_MENSAJE(...,
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_POLIZA_DESEMPLEO);
  END;

  PROCEDURE t_0008 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(:DVA_NMRO_SLCTUD) = 'S' THEN :PRDO_CARENCIA := 'SI'; MOSTRAR_MENSAJE(...,'I',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_PERIODO_CARENCIA);
  END;

  PROCEDURE t_0009 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT arr_tpo_idntfccion, arr_nmro_idntfccion INTO V_TPO_IDNTFCCION, V_NMRO_IDNTFCCION FROM arrndtrios WHERE arr_nmro_slctud = :DVA.DVA_nmro_SLCTUD A
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0010 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF V_TPO_IDNTFCCION IS NOT NULL THEN PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo(CNF_DESEMPLEO_COMPANIA,CNF_DESEMPLEO_SECCION,CNF_DESEMPLEO_RAMO,V_TPO_I
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0011 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: select lqt_fcha_dsde,lqt_fcha_hsta,vlq_vlor from lqdcnes_dtlle,vlres_lqdcion where lqt_nmro_slctud = solicitud and lqt_fcha_mra < fecha_snstro and lqt
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0012 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_FCHA_PGO IS NULL THEN :DRV_FCHA_AVISO := NULL; :DVA_FCHA_MRA := NULL; :SNA_FCHA_PGO := NULL; :SNA_PRDO := NULL; MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_PAGO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0013 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSECUTIVO_SINIESTRO);
  END;

  PROCEDURE t_0014 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_CAUSA_SNSTRO IS NULL -> :SNA_CAUSA_SNSTRO := '01'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0015 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_VLOR_PGDO := 0; :SNA_VLOR_GSTOS := 0; :SNA_VLOR_SLVMNTO_RCBRO := 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0016 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) -> :SNA.SNA_DSCRPCION_ESTDO := 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0017 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_MARCA_POLIZA := :MARCA_POLIZA; V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0018 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_MARCA_POLIZA = 'D' AND :PRDO_CARENCIA = 'SI' AND (V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6) -> 'S' ELSE 'N'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0019 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO = '06', SNA_ESTDO_PGO = '02' WHERE SNA_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0020 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Propiedad de bloque DVA: Delete Allowed = No
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0021 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Sin llamada a FUN_PERMISO_USUARIO en WHEN-BUTTON-PRESSED de TOOLBAR.ANULAR
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0022 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: Propiedades de bloque ARR_RET y ARR_VIG: Insert/Update/Delete Allowed = No
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0023 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PERMISO := FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO,'IDSCPCION'); PERMISO = 'N'
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_SIN_PERMISO_DESOCUPAR);
  END;

  PROCEDURE t_0024 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT 1 INTO l_existe FROM RSGOS_SGMNTO WHERE rsg_slctd = :DVA.DVA_NMRO_SLCTUD AND ROWNUM = 1; IF l_existe = 1 THEN MOSTRAR_MENSAJE(...,'I',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CAMBIO_ARRENDATARIOS);
  END;

  PROCEDURE t_0025 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_VLOR_DSFSE := (:DVA_DIAS_DSFSE/30) * (F_VALORES_ASEGURADOS(:DVA_NMRO_SLCTUD,:DVA_NMRO_PLZA,'01',:DVA_RAM_CDGO,'01',ASEG) + F_VALORES_ASEGURADOS(:
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0026 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :DVA_VLOR_DSFSE, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_DESFASE);
  END;

  PROCEDURE t_0027 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVL_CNCPTO_VLOR, RVL_VLOR, DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02') REC FROM RSGOS_VGNTES_AVLOR WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RV
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0028 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = V_VALOR, VSN_PRDOS = :DVA_DIAS_DSFSE/30, VSN_USRIO, VSN_FCHA_MDFCCION WHERE VSN_CNCPTO_VLOR = REC AND VSN_NM
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_DESFASE);
  END;

  PROCEDURE t_0029 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = V_VALOR, VLD_USRIO, VLD_FCHA_MDFCCION WHERE VLD_CNCPTO_VLOR = REC AND VLD_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_DESFASE);
  END;

  PROCEDURE t_0030 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_CNCPTO_VLOR != '01'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0031 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :GLOBAL.CAMBIO_FECHA = 'S' AND :VSN_PRDOS = 1 AND :GLOBAL.VLDO = 'N' AND :DVA_FCHA_MRA >= TO_DATE('15/'||TO_CHAR(add_months(SYSDATE,-1),'MM/YYYY'),'DD
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0032 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VPR_TPO_VLOR = 'R' AND SELECT VPR_VLOR_BSE INTO VALOR FROM VLRES_PRDCTO WHERE VPR_VLOR_BSE = :VSN_CNCPTO_VLOR => :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0033 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA.SNA_DSCRPCION_ESTDO = 'A' => :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN_PRDOS; :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN.VSN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0034 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS_CDGO_CAUSA IS NULL THEN :AMS_CDGO_CAUSA := :SNA_CAUSA_SNSTRO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0035 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.INSERTAR_RECUPERACION = 'S' THEN INSERTAR_RECUPERACION(:DVA_DIAS_DSFSE, :DVA_VLOR_DSFSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0036 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'VSN_AMS_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0037 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'VPE_AMS_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0038 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'VLD_AMS_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0039 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'VAJ_AMS_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0040 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF trunc(:DVA.DVA_FCHA_MRA) >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS, :DVA_FCHA_MRA, ENCONTRO)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0041 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF ENCONTRO = 'NO' THEN :SNA.SNA_DSCRPCION_ESTDO := 'A'; FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31; DIAS := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE,'dd')); FC
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0042 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ACTUAL(NUM
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0043 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE RIESGO_PERIODO_ANTERIOR(:GLOBAL.PERIODOS,:DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0044 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE CLOSE C_SRSGOS_RCBOS; IF TRUNC(FCHA_SIGUIENTE) >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN :GLOBAL.CAMBIO_FECHA := 'N'; :GLOBAL.RETIRO := 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0045 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NUM_PERIODOS := TRAER_PERIODOS(FECHA_RETIRO,MENSAJE,V_PRDO); :GLOBAL.CAMBIO_FECHA := 'N'; :GLOBAL.RETIRO := 'S'; IF NUM_PERIODOS = 1 THEN RIESGO_PERIO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0046 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE :RETIRADA := 'R'; PERIODOS := 2; RIESGO_PERIODO_ANTERIOR_R(PERIODOS,:DVA_FCHA_MRA); LOOP :VSN_PRDOS := PERIODOS; VALOR_DESFASE := (:VSN.VSN_VLOR_
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0047 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN :DVA_FCHA_MRA := :VSN.DRV_FCHA_DSDE1
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0048 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN.DRV_FCHA_DSDE1 := FCHA_DSDE; :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1; :VSN.DRV_DIAS1 := P_PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0049 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN.DRV_VLOR_CNSTTDO := (RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS); :VSN_PRDOS := :VSN_PRDOS + P_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.DRV_
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0050 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS1 := PRDOS *30; :VSN.DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO ELSE :VSN.DRV_DIAS1 := 1; :VSN.DRV_VLOR1 := :VSN.D
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0051 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS.TAP_TPO_TSA = 'M' THEN :VSN.DRV_DIAS2 := PRDOS *30 ELSE :VSN.DRV_DIAS2 := 1; :VSN.DRV_VLOR2 := P_RSGOS_RCBOS_AVLOR.RAV_VLOR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0052 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.ADICIONALES = 'N' THEN PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE, V_PRDO)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0053 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA,'DD')) != 1 THEN ... ELSIF PERIODOS > 1 THEN ... IF PERIODOS > 2 THEN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0054 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then LOOP IF PERIODOS = 2 THEN :VSN_PRDOS := 1; :VSN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0055 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_DSCRPCION_ESTDO != 'A' THEN :AMS_VLOR_CNSTTDO := :AMS_VLOR_CNSTTDO - (:DRV_VLOR_CNSTTDO * (PERIODOS - 2)) ELSE IF :VSN_CNCPTO_VLOR = '01' THEN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0056 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: else go_block('vsn'); LOOP :VSN_PRDOS := 2; IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A' THEN :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0057 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF PERIODOS > 2 THEN LOOP :VSN_PRDOS := 2; IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_CNSTTDO := 0; ... END IF; IF :SNA_DSCRPCION_ESTDO IS NULL THEN :A
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0058 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS); IF :VSN_CNCPTO_VLOR = '01' THEN :AMS_VLOR_AVSDO := 0 ELSE VALOR_DESFASE := 0 END IF; IF 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0059 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: (:dva_nmro_slctud >= CNF_SOLICITUD_EXCEPCION_DESDE and :dva_nmro_slctud <= CNF_SOLICITUD_EXCEPCION_HASTA) and ROL_USUARIO = CNF_ROL_EXCEPCION THEN nul
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0060 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN_CNCPTO_VLOR = '01' AND :DVA_FCHA_MRA < TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN VALOR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0061 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_FCHA_MRA <= TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD')||TO_CHAR(add_months(SYSDATE,-2),'MM/YYYY'),'DD/MM/YYYY') THEN :VSN.DRV_FCHA_DSDE1 := TO_DATE(T
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0062 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN :VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2 + 1
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0063 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO); IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN IF VR_SINIESTRO != VR_
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0064 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON THEN VR_DIF_CUOTA := VR_SEGURO_ADMON - VR_SINIADMON; INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNST
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0065 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN IF VALIDAR_DEUDA = 'N' ... ELSE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEUDA_NO_GENERADA);
  END;

  PROCEDURE t_0066 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF INSERTA_CANON = 'S' THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS) WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0067 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR,NUMERO_ALISTAMIENTO INTO V_ID_RESPONSABLE,V_TIPO_ID_RESPONSABLE,V_ALISTA FROM AVSOS_SNSTROS, OBLIGACIONES_AL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_RESPONSABLE_COBRO_ACTUALIZADO);
  END;

  PROCEDURE t_0068 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE CARPETA_UBICACION SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE, ID_RESPONSABLE = V_ID_RESPONSABLE, USUARIO_MODIFICACION = :PARAMETER.P_CODIG
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0069 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: COMMIT; GO_BLOCK('DVA'); GO_ITEM('DVA_NMRO_SLCTUD')
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0070 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),HL.HST_LIMITE_MESES)) INTO FCHA_VENC_LIM FROM HIST_LIMITES
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0071 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,:DVA_FCHA_MRA,'01',CNF_RAMO,:SNA.SNA_ESTDO_SNSTRO,0,'03','S',VMENSAJE); IF VMENSAJE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_OBJECION);
  END;

  PROCEDURE t_0072 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: LOOP IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN V_DRV_VLOR_CNSTTDO := NVL(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO; END IF; EXIT WHEN :SYSTEM.LAST_RECO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0073 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VMENSAJE IS NOT NULL THEN MOSTRAR_MENSAJE(...,'E',FALSE); CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK); PRESENTACION
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RESERVA);
  END;

  PROCEDURE t_0074 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VPR_TPO_VLOR = 'R' THEN :VSN_VLOR_CNSTTDO := :VSN_VLOR_AVSDO/:VSN_PRDOS
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0075 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = :VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO, VSN_VLOR_CNSTTDO = (:VSN_VLOR_AVSDO-:VSN_VLOR_CNSTTDO) WHERE VSN_NMRO_SNS
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0076 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_RPR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0077 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.VSN_CNCPTO_VLOR = '01' OR :VSN.VSN_CNCPTO_VLOR = '02' THEN INSERT INTO AMNTOS_SNSTROS (AMN_NMRO_SNSTRO, AMN_RAM_CDGO, AMN_CDGO_AMPRO, AMN_FCHA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0078 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.VSN_CNCPTO_VLOR IN ('01','02') THEN PR_ENVIA_LIQUIDACION
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_LIQUIDACION);
  END;

  PROCEDURE t_0079 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL) AND (:DRV_VLOR1<>:DRV_VLOR2) AND (:DRV_VLOR1<>0 AND :DRV_VLOR2<>0) => :SNA.SNA_DSCRPCION_ESTDO := 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0080 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND :SNA.SNA_DSCRPCION_ESTDO = 'A' => UPDATE AMNTOS_SNSTROS SET
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0081 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') AND NVL(:SNA.SNA_DSCRPCION_ESTDO,'x') != 'A' => UPDATE AMNTOS_S
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0082 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN.VSN_CNCPTO_VLOR = 'RM01' AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN UPDATE AMNTOS_SNSTROS SET AMN_VLOR_FRA = ... WHERE AMN_CNCPTO = '01' AND AM
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0083 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: cursor C_DEUDA sobre VLRES_SNSTROS por :SNA.SNA_NMRO_SNSTRO; SELECT COUNT(9) FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :SNA.SNA_NMRO_ITEM AND VLD_FCHA_M
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0084 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO SNSTROS_NUEVOS VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0085 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO TIPO_SNSTRO FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = '01'; IF NVL(TIPO_SNSTRO,0) = 0 THE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0086 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF FU_BORRA_CONCEPTO_DEUDA(:AMS_RAM_CDGO,:AMS_CDGO_AMPRO,:AMS_NMRO_SNSTRO,:DVA_NMRO_SLCTUD,:VSN_CNCPTO_VLOR) THEN FU_BORRA_AMNTOS(...); FU_BORRA_LIQ(.
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRAR_DEUDA_CONCEPTO);
  END;

  PROCEDURE t_0087 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_VALOR := (:DVA_DIAS_DSFSE/30) * (P_VLRES_SNSTRO.RVL_VLOR); VSN_PRDOS = :DVA_DIAS_DSFSE/30
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0088 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DECODE(RVL_CNCPTO_VLOR,'01','RE01','RE02')
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0089 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_VLOR_AVSDO = VALOR, VSN_PRDOS = ROUND(DIAS/30), VSN_USRIO, VSN_FCHA_MDFCCION = SYSDATE WHERE VSN_CNCPTO_VLOR = 'RE01' AND
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_DESFASE);
  END;

  PROCEDURE t_0090 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_NMRO_SNSTRO IS NULL THEN ACT_CONSEC; ACT_CONSEC: :SNA_NMRO_SNSTRO := f_nmrcion_snstros(:SNA_RAM_CDGO)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSECUTIVO_SINIESTRO);
  END;

  PROCEDURE t_0091 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = :VPR_VLOR_BSE AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_RAM_CDG
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_LIQUIDACION);
  END;

  PROCEDURE t_0092 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AVSOS_SNSTROS SET SNA_ESTDO_SNSTRO='06', SNA_ESTDO_PGO='02' WHERE SNA_NMRO_ITEM=SOLICITUD AND SNA_NMRO_SNSTRO=SINIESTRO AND SNA_NMRO_PLZA=POLIZ
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0093 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_ESTDO='04', DVA_USRIO=USUARIO, DVA_FCHA_MDFCCION=SYSDATE WHERE DVA_NMRO_SLCTUD=SOLICITUD AND DVA_FCHA_MRA=FECHA_
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0094 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE CASOS_CBRNZA SET CSC_ESTDO_CBRANZA='03', CSC_USRIO=USUARIO, CSC_FCHA_MDFCCION=SYSDATE WHERE CSC_NMRO_SLCTUD=SOLICITUD AND CSC_FCHA_MRA=FECHA_MO
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0095 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE LQDCNES_DTLLE SET LQT_ESTDO_LQDCION='02', LQT_USER=USUARIO, LQT_FCHA_MDFCCION=SYSDATE WHERE LQT_NMRO_SLCTUD=SOLICITUD AND LQT_FCHA_MRA=FECHA_MO
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0096 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CLIENTE_RESTRINGIDO);
  END;

  PROCEDURE t_0097 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CLIENTE_RESTRINGIDO);
  END;

  PROCEDURE t_0098 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S'); IF ESTA = '1'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CLIENTE_RESTRINGIDO);
  END;

  PROCEDURE t_0099 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6)) INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUC
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PARAMETRO_CIUDAD);
  END;

  PROCEDURE t_0100 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT PAR_RFRNCIA INTO COD_CODAZZI FROM PRMTROS WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND PAR_SUC_C
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PARAMETRO_CIUDAD);
  END;

  PROCEDURE t_0101 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TPO_NIT = 'P' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES (DI_SOLICITUD, DI_TPO_DRCCION, DI_DIRECCION, DI_DIVPOL_CODIGO, DI_USRIO, DI_FCHA_MDFCC
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0102 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' -> INSERT INTO DIRECCIONES VALUES (:SNA_NMRO_ITEM, 'R', :DRC.DIRECCION, COD_CODAZZI, :PARAMETER.P_CODIGO_USUAR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0103 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO SLCTDES_ENVIAR_AREAS (SEA_CDGO_AREA, SEA_CIA_CDGO, SEA_NMRO_SLCTUD, SEA_USRIO_PIDE, SEA_USRIO, SEA_FCHA_ACTLZCION) VALUES ('14', :PARAMETE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0104 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0105 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO SLCTDES_ENVIAR_AREAS ... VALUES ('14', ...); WHEN DUP_VAL_ON_INDEX THEN NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0106 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.SOLICITUD IS NOT NULL THEN :DVA_NMRO_SLCTUD := TO_NUMBER(:GLOBAL.SOLICITUD); :GLOBAL.SOLICITUD := null; END IF;
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0107 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF P_RESUL THEN :PRS_TPO_IDNTFCCION1 := P_TPO_IDNTFCCION; :PRS_NMRO_IDNTFCCION1 := P_NMRO_IDNTFCCION; :PRS_NMBRE1 := P_NMBRE;
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0108 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,...,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON); IF P_RESUL THEN :PRS_* := P_* ELSE :PRS_* := null
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0109 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_FCHA_AVISO IS NULL THEN :DRV_FCHA_AVISO := :SNA_FCHA_AVSO; ELSE :SNA_FCHA_AVSO := :DRV_FCHA_AVISO; END IF;
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0110 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_CLSE_PLZA := :SNA_CLSE_PLZA; :DVA_CLSE_PLZA := :SNA_CLSE_PLZA; :DVA_NMRO_PLZA := :SNA_NMRO_PLZA; :DVA_RAM_CDGO := :SNA_RAM_CDGO;
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0111 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; IF :SNA_FCHA_PGO IS NULL THEN MOST
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_PAGO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0112 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT TAP_TPO_TSA FROM trfa_ampros_prdcto WHERE TAP_CDGO_AMPRO=:AMS_CDGO_AMPRO AND TAP_RAM_CDGO=:AMS_RAM_CDGO AND TAP_SUC_CDGO=:parameter.p_codigo_su
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_TARIFA_NO_EXISTE);
  END;

  PROCEDURE t_0113 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN_PRDOS > 0 THEN :VSN.DRV_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO/:VSN_PRDOS; :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO/:VSN_PRDOS; END IF; :AMS.
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0114 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VPR_TPO_VLOR = 'R' THEN :VSN.DRV_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO; END IF;
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0115 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SUM(AMN_VLOR), RVL_VLOR INTO VR_SINIESTRO, VR_SEGURO FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR WHERE SNA_NMRO_ITEM = SOLICITUD AND
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSULTA_VALORES_SEGURO);
  END;

  PROCEDURE t_0116 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VALIDAR_CUOTA;
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_LIQUIDACION);
  END;

  PROCEDURE t_0117 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: BUSCAR_ASEGURADO; --PR_DESCRIBE_CONCEPTO;
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0118 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ARR_RET.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RRN_PRS_NMRO_IDNTFCCION,:RRN_PRS_TPO_IDNTFCCION); :ARR_VIG.ARR_NMBRE := PK_TERCEROS.F_NOMBRES(:RVN_PRS_NM
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0119 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT sum(SNA_VLOR_AVSDO), sum(SNA_VLOR_CNSTTDO) FROM AVSOS_SNSTROS WHERE SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA AND SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTU
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0120 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF P_VALIDA THEN IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION1,P_NMRO_IDNTFCCION1,P_NMBRE1,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0121 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEP_PAGO_POLIZA);
  END;

  PROCEDURE t_0122 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF P_RESUL THEN :PRS_TPO_IDNTFCCION := P_TPO_IDNTFCCION1; :PRS_NMRO_IDNTFCCION := P_NMRO_IDNTFCCION1; :PRS_NMBRE := P_NMBRE1; :DVA_NMRO_PLZA := P_NMRO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0123 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, PK_TERCEROS.F_NOMBRES(...), SES_NMRO_PLZA, CNF_CLASE_POLIZA, CNF_RAMO INTO ... FROM ARRNDTRIOS, SLCTDE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ARRENDATARIO_NO_EXISTE);
  END;

  PROCEDURE t_0124 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO EXISTE FROM DTLLE_DCMNTOS_SNSTRO WHERE DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD; IF NVL(EXISTE,0) > 0 THEN MOSTRAR_MENSAJE(...,'I',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CONTRATO_REVISADO);
  END;

  PROCEDURE t_0125 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF NOT :System.Form_Status = 'QUERY' THEN VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); END IF;
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0126 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO); :SNA_PRDO := PRDO; EXCEPTION WHEN OTHERS THEN MOSTRAR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_PAGO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0127 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.ADICIONALES = 'N' THEN :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO); :DVA_FCHA_DSDE := :DVA_FCHA_HSTA - 31; FECHA := :DVA_FCHA_DSDE; DIAS :=
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0128 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE :DVA_FCHA_MRA := :DRV_FCHA_AVISO; GO_BLOCK('SNA'); FIRST_RECORD; :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO; GO_BLOCK('AMS'); GO_ITEM('AMS_CDGO_AMPRO'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0129 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_NMRO_PLZA IS NULL THEN SELECT SES_NMRO_PLZA, SES_CLSE_PLZA, SES_RAM_CDGO INTO :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO FROM SLCTDES_ESTDI
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_SOLICITUD_SIN_ESTUDIO);
  END;

  PROCEDURE t_0130 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN PR_BUSCAR_RSGOS_VGNTES; ... NEXT_ITEM; ELSE NEXT_ITEM;
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0131 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVI_NMRO_PLZA INTO V_POLIZA FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD; IF V_POLIZA != :DVA_NMRO_PLZA THEN :DVA_NMRO_PLZA := V_PO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0132 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_POLIZA_SIMON INTO :SNA_POLIZA_SIMON FROM PLZAS WHERE POL_NMRO_PLZA = V_POLIZA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0133 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error consultando si la póliza es Provisoria','E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEP_POLIZA_PROVISORIA);
  END;

  PROCEDURE t_0134 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :ANT_FCHA_MRA := :DVA_FCHA_MRA;
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0135 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN :GLOBAL.SUMAR := 'N'; PR_BUSCAR_RSGOS_VGNTES; :GLOBAL.SUMAR := 'S'; :GLOBAL.CAMBI
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0136 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN :GLOBAL.SUMAR := 'N'; :GLOBAL.CAMBIO_FECHA := 'S'; PR_BUSCAR_RSGOS_VGNTES_DIF_MRA; :GLOBAL.SUMAR := 'S'; E
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0137 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO DDAS_VGNTES_ARRNDMNTOS (DVA_NMRO_SLCTUD, DVA_FCHA_MRA, DVA_ESTDO, DVA_DIAS_DSFSE, DVA_VLOR_DSFSE, DVA_FCHA_DSCPCION, DVA_RPRTDO_CBRNZA, DV
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0138 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_FCHA_MRA WHERE DVA_NMRO_SLCTUD = <solicitud>
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0139 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_NMRO_ITEM := :DVA_NMRO_SLCTUD; :SNA_FCHA_SNSTRO := :DVA_FCHA_MRA; :SNA_FCHA_ESTDO := :SNA_FCHA_AVSO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0140 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_NMRO_PLZA IS NOT NULL -> :SNA_NMRO_PLZA := :DVA_NMRO_PLZA; :SNA_CLSE_PLZA := :DVA_CLSE_PLZA; :SNA_RAM_CDGO := :DVA_RAM_CDGO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0141 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO); :SNA_NMRO_CRTFCDO := CERTIFICADO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0142 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_TPOID_CBRDOR := NULL; :SNA_NMROID_CBRDOR := NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0143 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ANULAR_SINIESTRO(:DVA_RAM_CDGO,:DVA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_NMRO_SNSTRO,:DVA_FCHA_MRA,:SNA_FCHA_PGO,:PARAMETER.P_CODIGO_USUARIO,MENSAJE); COMM
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0144 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: BEGIN GUARDAR_ARRENDATARIOS; EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('ERROR GUARDANDO ARRENDATARIO '||SQLERRM,'e',true)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0145 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO AVSOS_SNSTROS (SNA_NMRO_SNSTRO, SNA_RAM_CDGO, SNA_CLSE_PLZA, SNA_NMRO_PLZA, SNA_NMRO_ITEM, SNA_FCHA_SNSTRO, SNA_FCHA_AVSO, SNA_CAUSA_SNSTR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0146 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AVSOS_SNSTROS SET SNA_FCHA_AVSO, SNA_CAUSA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_SLVMNTO_RCBRO, SNA_POLIZA_SIMON, SNA_FCHA_MDFCCIO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CAMPOS_NO_MODIFICABLES);
  END;

  PROCEDURE t_0147 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT DI_DIRECCION INTO :DRC.DIRECCION FROM DIRECCIONES WHERE DI_SOLICITUD = :DVA_NMRO_SLCTUD AND DI_TPO_DRCCION = 'E'; WHEN NO_DATA_FOUND
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_DIRECCION_ESTUDIO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0148 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMRO_PLZA, :SNA_CLSE_PLZA, :SNA_RAM_CDGO); IN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0149 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT ARR_SES_NMRO INTO PRINCIPAL FROM ARRNDTRIOS WHERE ARR_NMRO_SLCTUD = SES; IF PRINCIPAL != SES ... ARR_ESTDO = 'A' ELSE ... arr_estdo = 'V'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0150 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO AMPROS_SNSTROS (AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_NMRO_CRTFCDO, AMS_CDGO_CAUSA, AMS_NMRO_ITEM, AMS_USRIO, AMS_FCHA_MDFCCION, AMS_FCHA_MRA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0151 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE AMPROS_SNSTROS SET AMS_VLOR_AVSDO, AMS_VLOR_CNSTTDO, AMS_ESTDO WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0152 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE FROM AMPROS_SNSTROS WHERE AMS_NMRO_SNSTRO, AMS_RAM_CDGO, AMS_CDGO_AMPRO
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0153 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; RIESGO_PERIODO_ANTE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0154 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF V_RESUL THEN UP_VLDAR_RGSTRO_SNSTRO; END IF
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0155 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT a.*,b.APR_DSCRPCION FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <= TRUNC(FCHA_DSDE); :
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0156 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA.SNA_CAUSA_SNSTRO := '01'; :SNA.SNA_FCHA_AVSO := :DRV_FCHA_AVISO; :AMS_ESTDO := '02'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0157 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT * FROM RSGOS_VGNTES_AVLOR WHERE RVL_RAM_CDGO = ... AND RVL_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO ORDER BY RVL_CNCPTO_VLOR; :VSN.VSN_VLOR_AVSDO := :V
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0158 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT a.*,b.APR_DSCRPCION FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b WHERE APR_TPO_AMPRO = 'B' AND RRA_NMRO_CRTFCDO = ...; SELECT * FROM RSGOS_RCBOS_A
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0159 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT a.*,b.* FROM RSGOS_RCBOS_AVLOR a, VLRES_PRDCTO b WHERE B.VPR_RAM_CDGO = P_RAV_RAM_CDGO AND A.RAV_CNCPTO_VLOR = B.VPR_CDGO ...; :VSN_CNCPTO_VLOR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0160 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0161 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN IF :AMS.TAP_TPO_TSA = 'M' THEN NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1; CONCEPTO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0162 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE CLOSE C_SRSGOS_RCBOS; IF FCHA_SIGUIENTE >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN (M: CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS) / ot
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0163 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0164 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF ENCONTRO = 'NO' THEN FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1); ... IF C_SRSGOS_RCBOS%FOUND THEN NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUI
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0165 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL; ... IF ENCONTRO = 'NO' THEN ...
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0166 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); FETCH ...; IF C_SRSGOS_RCBOS%FOUND THEN retirada := 'S'; RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0167 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: retirada = 'S' → VSN_PRDOS := 1; PERIODOS := 1; ORDER BY RAV_CNCPTO_VLOR / ORDER BY RVL_CNCPTO_VLOR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0168 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PERIODO_ACTUAL := PKG_SINIESTROS.FUN_CONSULTA_PERIODO(:SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO); V_PRDO := PERIODO_ACTUAL; FECHA_FINAL := LAST_DAY(
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0169 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :TIPO_POLIZA = 'I' THEN V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON, IP_FECSINI => :DV
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_OTRA_SUCURSAL);
  END;

  PROCEDURE t_0170 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN :GLOBAL.VLDO := 'S'; LOOP :VSN.VSN_PRDOS := 1; :DRV_FCHA_DSDE1
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0171 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :ANT_DIAS_DSFSE = 0 THEN acum := acum + :DVA_VLOR_DSFSE ELSIF :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE THEN acum := acum - ((:ANT_DIAS_DSFSE/30) * :ANT_V
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0172 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + V_VALOR; :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + V_VALOR; :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + V_VALOR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0173 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_VLOR_DSFSE != 0 THEN CALCULAR_DESFASE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0174 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE DDAS_VGNTES_ARRNDMNTOS SET DVA_DIAS_DSFSE, DVA_VLOR_DSFSE WHERE clave (DVA_NMRO_SLCTUD, DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0175 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: PR_DESCRIBE_CONCEPTO; IF :GLOBAL.GENERA = 'N' THEN PR_BUSCA_CONCEPTO_SNSTRO; PR_VALIDA_CONCEPTO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0176 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.GENERA = 'N' THEN :AMS.SVE_VSN_VLOR_AVSDO := 0; AMS_VLOR_CNSTTDO := nvl(AMS_VLOR_CNSTTDO,0) - nvl(SVE_VSN_VLOR_CNSTTDO,0) + nvl(VSN_VLOR_CN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0177 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.SVE_VSN_VLOR_AVSDO != :VSN.VSN_VLOR_AVSDO AND :VSN.VSN_CNCPTO_VLOR IN ('01','02') => IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN PR_CAMBIA_LIQUIDACION
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_LIQUIDACION);
  END;

  PROCEDURE t_0178 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_CDGO_AMPRO := :AMS_CDGO_AMPRO; :VSN_RAM_CDGO := :AMS_RAM_CDGO; :VSN_NMRO_SNSTRO := :AMS_NMRO_SNSTRO; :VSN_LQDCION := '02'; :VSN_FCHA_RPRTE := :SN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0179 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: INSERT INTO VLRES_SNSTROS (VSN_CNCPTO_VLOR, VSN_NMRO_SNSTRO, VSN_CDGO_AMPRO, VSN_RAM_CDGO, VSN_LQDCION, VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, V
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0180 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: UPDATE VLRES_SNSTROS SET VSN_PRDOS, VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO, VSN_FCHA_MDFCCION WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_C
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0181 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE FROM VLRES_SNSTROS WHERE VSN_RAM_CDGO = :VSN_RAM_CDGO AND VSN_CDGO_AMPRO = :VSN_CDGO_AMPRO AND VSN_NMRO_SNSTRO = :VSN_NMRO_SNSTRO AND VSN_CNCPT
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0182 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DELETE FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD AND VLD_FCHA_MRA = FCHA_MRA AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO W
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0183 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VSN_VLOR_CNSTTDO <> 0 THEN IF VSN_CDGO_AMPRO != '01' THEN VALOR := LEAST(VSN_VLOR_AVSDO, VSN_VLOR_CNSTTDO) ELSE IF VPR_TPO_VLOR = 'R' THEN VALOR :=
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0184 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TOTAL_PGDO_AFNZDO > 0 THEN IF TOTAL_PGDO_AFNZDO >= VALOR THEN VALOR_PGDO_AFNZDO := VALOR ELSE VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO; TOTAL_PGDO_AF
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0185 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VALOR > 0 THEN UPDATE VLRES_DDAS SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + VALOR WHERE VLD_RAM_CDGO = VSN_RAM_CDGO AND VLD_CDGO_AMPRO = VSN_CDGO_AM
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_VALORES);
  END;

  PROCEDURE t_0186 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF NOT FU_VALIDA_SOLICITUD THEN MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SOLICITUD_INVALIDA);
  END;

  PROCEDURE t_0187 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SNA_NMRO_SNSTRO INTO SIN FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = FECHA_MORA (fila encontrada) -> P_VALI
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_YA_EXISTE);
  END;

  PROCEDURE t_0188 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IBUSCA_ARRENDATARIO(...,P_RESUL); IF NOT P_RESUL THEN :PRS_*1 := null; P_VALIDA := FALSE; MOSTRAR_MENSAJE(...,'E',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SOLICITUD_NO_ESTUDIADA);
  END;

  PROCEDURE t_0189 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :TIPO_POLIZA = 'I' THEN IF ESTADO NOT IN ('V','P') THEN null; ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_INDIVIDUAL_NO_VIGENTE);
  END;

  PROCEDURE t_0190 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_POLIZA_SIMON IS NOT NULL THEN V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON); IF V_PAGO = 'N' THEN MOSTRAR_MENSAJE(...,'E',TR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_INDIVIDUAL_SIN_PAGO);
  END;

  PROCEDURE t_0191 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_FCHA_AVISO > SYSDATE THEN MOSTRAR_MENSAJE(...,'E',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_AVISO_FUTURA);
  END;

  PROCEDURE t_0192 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_MORA_MUY_ANTIGUA);
  END;

  PROCEDURE t_0193 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DVA_FCHA_MRA > :DRV_FCHA_AVISO THEN MOSTRAR_MENSAJE(...,'E',TRUE) ELSE VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); EXCEPTION WHEN 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_MORA_MAYOR_AVISO);
  END;

  PROCEDURE t_0194 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01')); IF TRUNC(:DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_MORA_ANTERIOR_INGRESO);
  END;

  PROCEDURE t_0195 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT 'S' INTO EXISTE FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA (fila encontrada)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_YA_EXISTE);
  END;

  PROCEDURE t_0196 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT MAX(a.sna_fcha_snstro) INTO ultima_fecha_mora FROM avsos_snstros a, ampros_snstros m WHERE a.sna_nmro_item = :DVA_NMRO_SLCTUD AND a.sna_nmro_sn
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_MORA_MAS_RECIENTE);
  END;

  PROCEDURE t_0197 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); IF ESTA = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE); CLEAR_FORM(no_commit, full_roll
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RANGO_YA_PAGADO);
  END;

  PROCEDURE t_0198 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON,V_TERMOK,V_ANUPOL); IF V_PROVISORIA = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_PROVISORIA);
  END;

  PROCEDURE t_0199 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF V_ANUPOL = 'S' THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_POLIZA_ANULADA);
  END;

  PROCEDURE t_0200 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_VIGENCIA_INDIVIDUAL);
  END;

  PROCEDURE t_0201 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :TIPO_POLIZA = 'I' AND TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') != TO_CHAR(:VIGENCIA_FINAL,'MMYYYY') AND TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL) THE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_VIGENCIA_INDIVIDUAL);
  END;

  PROCEDURE t_0202 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: NOT :System.Form_Status = 'QUERY' AND :SNSTRO_DOBLE = 'S'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_DOBLE);
  END;

  PROCEDURE t_0203 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO = 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_VALORES_EN_CERO);
  END;

  PROCEDURE t_0204 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SUM(EST_VLOR_AFNZDO) INTO VALOR FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_ESTDO_RC
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ABONOS_INQUILINO);
  END;

  PROCEDURE t_0205 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT NVL(SUM(EST_VLOR_CIA),0) INTO PAGOS_AGENCIA FROM V_ABRESTDCUENTASTT WHERE EST_SLCTUD = SOLICITUD AND EST_FCHA_MRA = FECHA_MORA AND EST_CRTRIO_C
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PAGOS_INMOBILIARIA);
  END;

  PROCEDURE t_0206 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ESTADO_SINIESTRO = '02'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PAGOS_EFECTUADOS);
  END;

  PROCEDURE t_0207 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_NMRO_SLCTUD IS NOT NULL AND :DVA_FCHA_MRA IS NOT NULL
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ENTRADA_INVALIDA);
  END;

  PROCEDURE t_0208 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF ESTADO_SINIESTRO = '02' ... ELSE UPDATE AVSOS_SNSTROS; UPDATE DDAS_VGNTES_ARRNDMNTOS; IF SQL%NOTFOUND ... ELSE UPDATE CASOS_CBRNZA; IF SQL%NOTFOUND
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ANULACION_FALLIDA);
  END;

  PROCEDURE t_0209 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_FCHA_DSCPCION IS NOT NULL
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_INMUEBLE_DESOCUPADO);
  END;

  PROCEDURE t_0210 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_INMUEBLE_NO_DESOCUPADO);
  END;

  PROCEDURE t_0211 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_CDGO_AMPRO IN ('02','03','04','05') AND :DVA_FCHA_DSCPCION IS NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_AVISO_SIN_AMPARO_BASICO);
  END;

  PROCEDURE t_0212 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD, ..., P_RESUL); IF NOT P_RESUL THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SOLICITUD_NO_ESTUDIADA);
  END;

  PROCEDURE t_0213 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_DSFSE != :DVA_VLOR_DSFSE; cursor C_VLRES_SNSTRO (RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVL_CNCPTO_VLOR 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SIN_VALOR_AVISADO_BASICO);
  END;

  PROCEDURE t_0214 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS.DSP_APR_DSCRPCION IS NULL THEN CGFK$CHK_AMS_AMS_APR_FK(TRUE); EXCEPTION WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_AMPARO_NO_EXISTE);
  END;

  PROCEDURE t_0215 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO EXISTE_P FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA AND NVL(POL_POLIZA_SIMON,0) = 0; IF NVL(EXISTE_P,0) = 0 THEN SELECT COUN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RECUPERACION_POLIZA_NO_SIMON);
  END;

  PROCEDURE t_0216 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :MARCA_POLIZA = 'D' AND NVL(EXISTE,0) > 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RECUPERACION_DESEMPLEO);
  END;

  PROCEDURE t_0217 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_CNCPTO_VLOR = '01' AND :VSN_PRDOS != 2 AND :VSN_PRDOS != 0 AND :GLOBAL.CAMBIO_FECHA = 'N' AND :GLOBAL.RETIRO = 'S' AND :SNA_DSCRPCION_ESTDO IS NU
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CAMBIO_PERIODOS_RETIRO);
  END;

  PROCEDURE t_0218 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_FCHA_DSDE IS NOT NULL AND EXISTE > 0 (SELECT COUNT(8) FROM VLRES_PRDCTO WHERE VPR_CDGO = :VSN_CNCPTO_VLOR AND VPR_ESTDO_CNTA = 'S') AND :VSN_FCHA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_DESDE_CONCEPTO);
  END;

  PROCEDURE t_0219 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_FCHA_DSDE IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_DSDE > trunc(SYSDATE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_DESDE_CONCEPTO);
  END;

  PROCEDURE t_0220 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_FCHA_HSTA IS NOT NULL AND EXISTE > 0 AND :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_HASTA_CONCEPTO);
  END;

  PROCEDURE t_0221 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_FCHA_HSTA IS NOT NULL AND NVL(EXISTE,0) = 0 AND :VSN_FCHA_HSTA > TRUNC(SYSDATE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_HASTA_CONCEPTO);
  END;

  PROCEDURE t_0222 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN_FCHA_HSTA IS NOT NULL AND :VSN_FCHA_HSTA < :VSN_FCHA_DSDE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_HASTA_CONCEPTO);
  END;

  PROCEDURE t_0223 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(' 2 '||SQLERRM,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_GENERICA);
  END;

  PROCEDURE t_0224 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF C_SRSGOS_VGNTES%FOUND THEN ... ELSE mostrar_mensaje('La solicitud se encuentra retirada.','I',FALSE); OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_SOLICITUD_RETIRADA);
  END;

  PROCEDURE t_0225 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT REN_FCHA_NVDAD INTO FECHA_RETIRO FROM RSGOS_RCBOS_NVDAD WHERE REN_CDGO_AMPRO = '01' AND REN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND REN_NMRO_PLZA = :D
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_RETIRO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0226 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo','e',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_RETIRO_NO_ENCONTRADA);
  END;

  PROCEDURE t_0227 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b WHERE SES_NMRO = ARR_NMRO_SLCTUD AND SES_NMRO = :DVA.DVA_NM
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SOLICITUD_NO_ESTUDIADA);
  END;

  PROCEDURE t_0228 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT VPR_DSCRPCION,VPR_VLOR_BSE,VPR_TPO_VLOR INTO :VSN.DSP_DSCRPCION,:VPR_VLOR_BSE,:VPR_TPO_VLOR FROM VLRES_PRDCTO WHERE VPR_RAM_CDGO = :VSN_RAM_CDG
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONCEPTO_NO_EXISTE);
  END;

  PROCEDURE t_0229 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SNA_NMRO_SNSTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA AND SNA_ESTDO_SNSTRO NOT IN ('03'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONCEPTO_YA_REGISTRADO);
  END;

  PROCEDURE t_0230 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE MOSTRAR_MENSAJE('El seguro no esta Vigente en la Fecha de Mora','I',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_SEGURO_NO_VIGENTE_MORA);
  END;

  PROCEDURE t_0231 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN ... ELSE MOSTRAR_MENSAJE('Consulte al administrador d
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERIODOS_FRACCIONADO);
  END;

  PROCEDURE t_0232 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVA_FCHA_DSDE_ACTUAL INTO FCHA_SIGUIENTE FROM RSGOS_VGNTES_AMPRO WHERE RVA_NMRO_PLZA = ... AND RVA_CDGO_AMPRO = '01'; EXCEPTION WHEN OTHERS
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_AUMENTO_RIESGO);
  END;

  PROCEDURE t_0233 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA_POLIZA_SIMON IS NOT NULL THEN SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL FROM PLZAS WHERE POL_NMRO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DIA_MORA_DIFERENTE_VIGENCIA);
  END;

  PROCEDURE t_0234 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSULTA_POLIZA);
  END;

  PROCEDURE t_0235 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_AVISO_DIFERENTE);
  END;

  PROCEDURE t_0236 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM VLRES_SNSTROS, VLRES_PRDCTO WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO AND VSN_CNCPTO_VLOR = VPR_CDGO AND VPR_ESTDO_CNTA = 'S'; IF 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_FECHA_DESDE_LIQUIDACION);
  END;

  PROCEDURE t_0237 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF VALIDAR_DVA = 'N' THEN ... ELSE MOSTRAR_MENSAJE(...)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEUDA_NO_GENERADA);
  END;

  PROCEDURE t_0238 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEUDA_NO_GENERADA);
  END;

  PROCEDURE t_0239 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN MOSTRAR_MENSAJE(...,'I',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_OBJETACION_COBERTURA);
  END;

  PROCEDURE t_0240 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :DRV_VLOR_AVSDO > :DRV_VLOR_CNSTTDO AND :SNA.SNA_DSCRPCION_ESTDO IS NULL THEN IF :VPR_VLOR_BSE IS NULL AND :VPR_TPO_VLOR = 'S'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SIN_RECUPERACION_MENSUAL);
  END;

  PROCEDURE t_0241 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(9) INTO OBJETADO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :SNA_NMRO_ITEM AND SNA_FCHA_SNSTRO = :SNA_FCHA_SNSTRO AND SNA_ESTDO_PGO = '03';
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_OBJETADO);
  END;

  PROCEDURE t_0242 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO EXISTE FROM ESTADO_CTA_RCBOS, PRDCTO_RCDO, VLRES_PRDCTO WHERE EST_SLCTUD = :SNA_NMRO_ITEM AND EST_FCHA_MRA = :SNA_FCHA_SNSTRO AND
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONCEPTO_EN_RECIBO);
  END;

  PROCEDURE t_0243 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND SNA_NMRO_SNSTRO = SINIESTRO AND SNA_NMRO_PLZA = P
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_NO_EXISTE);
  END;

  PROCEDURE t_0244 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :GLOBAL.DIRECCION = 'S' AND :DRC.DIRECCION IS NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DIRECCION_INMUEBLE);
  END;

  PROCEDURE t_0245 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF INSERTO = 0 THEN OPEN C_ARRNDTRIOS ... INSERT INTO DDAS_ARRNDTRIOS VALUES (:SNA_NMRO_ITEM, :SNA_FCHA_SNSTRO, TPO_NIT, TPO_IDEN, NMRO_IDEN, :SNA_NMR
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0246 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO NUMERO FROM DDAS_ARRNDTRIOS WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND DAR_FCHA_MRA = :SNA_FCHA_SNSTRO; IF NVL(NUMERO,0) = 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SIN_ARRENDATARIOS_DEUDA);
  END;

  PROCEDURE t_0247 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2291 AND constraint_name = 'SNA_RMO_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RAMO_NO_EXISTE);
  END;

  PROCEDURE t_0248 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'SAL_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0249 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'PES_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0250 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'OBS_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0251 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'LQS_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0252 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'CND_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0253 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'AMS_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0254 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: server_err = 2292 AND err_code = 40510 AND constraint_name = 'AJS_SNA_FK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_BORRADO_CON_HIJOS);
  END;

  PROCEDURE t_0255 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_SERVER_ERR = 1 AND constraint_name = 'SNA_PK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_REGISTRO_DUPLICADO);
  END;

  PROCEDURE t_0256 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_SERVER_ERR = 1 AND constraint_name = 'AMS_PK'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_REGISTRO_DUPLICADO);
  END;

  PROCEDURE t_0257 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_SERVER_ERR = 1 AND constraint_name = 'VSN_PK' -> :V_ERROR := 'S'
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_REGISTRO_DUPLICADO);
  END;

  PROCEDURE t_0258 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_SERVER_ERR = 1 AND constraint_name NOT IN ('DVA_PK','SNA_PK','AMS_PK','VSN_PK') OR P_SERVER_ERR = 2290
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_REGISTRO_DUPLICADO);
  END;

  PROCEDURE t_0259 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_ERROR_BD_USUARIO);
  END;

  PROCEDURE t_0260 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: WHEN NO_DATA_FOUND en CGFK$CHK_SNA_SNA_CAS_FK(TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CAUSA_NO_EXISTE);
  END;

  PROCEDURE t_0261 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT CAS_DSCRPCION FROM CAUSAS_SNSTRO WHERE CAS_CDGO_CAUSA = :SNA.SNA_CAUSA_SNSTRO AND CAS_RAM_CDGO = :SNA.SNA_RAM_CDGO; C%NOTFOUND
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CAUSA_NO_EXISTE);
  END;

  PROCEDURE t_0262 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS.AMS_CDGO_AMPRO IN ('02','03') THEN MOSTRAR_MENSAJE('Este amparo no se encuentra vigente para generar siniestro','E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_AMPARO_NO_VIGENTE);
  END;

  PROCEDURE t_0263 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT APR_TPO_AMPRO, APR_DSCRPCION, APR_TPO_AMPRO FROM AMPROS_PRDCTO WHERE APR_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO AND APR_RAM_CDGO = :AMS.AMS_RAM_CDGO 
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_AMPARO_NO_EXISTE);
  END;

  PROCEDURE t_0264 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN MOSTRAR_MENSAJE('VA A ACTUALIZAR LA FECHA DE MORA','E',FALSE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_ACTUALIZA_MORA);
  END;

  PROCEDURE t_0265 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGFK$CHK_SNA_SNA_CAS_FK(TRUE); WHEN NO_DATA_FOUND THEN message('Error: This Causa,Ramo does not exist')
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_CAUSA_NO_EXISTE);
  END;

  PROCEDURE t_0266 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGFK$CHK_AMS_AMS_APR_FK(TRUE); WHEN NO_DATA_FOUND THEN MOSTRAR_MENSAJE(...,'E',TRUE); RAISE FORM_TRIGGER_FAILURE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_AMPARO_NO_EXISTE);
  END;

  PROCEDURE t_0267 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(9) INTO NUMERO FROM VLRES_DDAS WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND VLD_FCHA_MRA = :DVA_FCHA_MRA; IF NVL(NUMERO,0) = 0 THEN RESUL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_DEUDA_NO_GENERADA);
  END;

  PROCEDURE t_0268 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: VSN_PRDOS > 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERIODOS_INVALIDOS);
  END;

  PROCEDURE t_0269 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) FROM VLRES_SNSTROS WHERE VSN_NMRO_SNSTRO = <siniestro>; si NVL(conteo,0) = 0 => rechazo
    PKG_RGSTRO_SNSTROS.PRC_BORRAR_CONCEPTO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SIN_CONCEPTOS);
  END;

  PROCEDURE t_0270 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: exception when others then mostrar_mensaje('Error en dva_nmro_slctud  '||sqlerrm,'e',true)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_GENERICA);
  END;

  PROCEDURE t_0271 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT MAX(SNA_FCHA_AVSO) INTO FECHA FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND SNA_ESTDO_SNSTRO = '09' AND SNA_ESTDO_PGO = '03'; I
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_OBJETADO_EXISTENTE);
  END;

  PROCEDURE t_0272 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :snstro_doble := 'N'; SELECT COUNT(8) INTO EXISTE_SIN FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA_MORA
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_MISMA_MORA);
  END;

  PROCEDURE t_0273 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN MOSTRAR_MENSAJE(...,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_RECUPERACION_EN_CERO);
  END;

  PROCEDURE t_0274 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT SNA_NMRO_SNSTRO INTO SINIESTRO FROM AVSOS_SNSTROS WHERE SNA_NMRO_ITEM = SOLICITUD AND trunc(SNA_FCHA_SNSTRO) = trunc(ADD_MONTHS(FECHA_MORA,-1))
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_DOBLE);
  END;

  PROCEDURE t_0275 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT COUNT(8) INTO EXISTE FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS WHERE LQT_NMRO_SLCTUD = SOLICITUD AND LQT_FCHA_MRA != FECHA_M
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_SINIESTRO_DOBLE);
  END;

  PROCEDURE t_0276 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN mostrar_mensaje('Error en pre-insert SNA  '||sqlerrm,'e',true)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_GENERICA);
  END;

  PROCEDURE t_0277 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS (consulta de abonos)
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSULTA_PAGOS_INQUILINO);
  END;

  PROCEDURE t_0278 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS (consulta a inmobiliaria)
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSULTA_PAGOS_INMOBILIARIA);
  END;

  PROCEDURE t_0279 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS en NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_PERSISTENCIA_ARRENDATARIOS);
  END;

  PROCEDURE t_0280 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE :GLOBAL.DIRECCION := 'S'; MOSTRAR_MENSAJE('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE); :DVA_NMRO_PLZA := SES_NMRO_PLZA; :D
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_NTF_SOLICITUD_NO_EN_SEGURO);
  END;

  PROCEDURE t_0281 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN PERIODO_ACTUAL := NULL; MOSTRAR_MENSAJE('Error en la consulta del periodo..'||sqlerrm,'E',TRUE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONSULTA_PERIODO);
  END;

  PROCEDURE t_0282 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: var.var_ram_cdgo = :vsn_ram_cdgo AND var.var_cdgo_ampro = :vsn_cdgo_ampro AND vpr_cdgo <> vpr_vlor_base AND vpr.vpr_estdo_cnta LIKE DECODE(:retirada,'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_ERR_CONCEPTO_NO_EXISTE);
  END;

  PROCEDURE t_0283 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_ESTDO_SNSTRO := '01'; :SNA_ESTDO_PGO := '00'; :SNA_TPO_CBRNZA := 'C'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0284 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS.AMS_CDGO_AMPRO IS NOT NULL
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0285 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :VSN.VSN_CNCPTO_VLOR IS NOT NULL
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0286 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA.SNA_CAUSA_SNSTRO IS NOT NULL
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0287 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGRI$CHK_AVSOS_SNSTROS(TRUE,:SNA.SNA_NMRO_SNSTRO,:SNA.SNA_RAM_CDGO)
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0288 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(TRUE,:DVA.DVA_NMRO_SLCTUD,:DVA.DVA_FCHA_MRA)
    PKG_RGSTRO_SNSTROS.PRC_ANULAR_SINIESTRO(P_ENTRADA => l_entrada, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0289 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT RVI_NMRO_ITEM INTO ITEM FROM RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA AND RVI_CLSE_PLZA = :SNA_CL
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0290 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN NO_DATA_FOUND -> SHOW_WINDOW('WINDOW2'); GO_BLOCK('ARR_RET'); EXECUTE_QUERY
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0291 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: RRN_FCHA_MDFCCION = (SELECT MAX(RRN_FCHA_MDFCCION) FROM RSGOS_RCBOS_NITS WHERE RRN_NMRO_ITEM = :DVA_NMRO_SLCTUD AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA AND
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0292 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: DDAS_VGNTES_ARRNDMNTOS WHERE DVA_ESTDO = '01'
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0293 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: AVSOS_SNSTROS WHERE SNA_ESTDO_PGO IN ('00','03') ORDER BY SNA_RAM_CDGO, SNA_NMRO_SNSTRO
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0294 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_SNSTRO, :SNA.MEAN_SNA_ESTDO_SNSTRO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_SNSTRO := 
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0295 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGDV$CHK_CHAR_REF_CODES(:SNA.SNA_ESTDO_PGO, :SNA.MEAN_SNA_ESTDO_PGO, 'ESTADO_SINIESPAGO'); WHEN NO_DATA_FOUND THEN :SNA.MEAN_SNA_ESTDO_PGO := NULL
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0296 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_consulta PKG_RGSTRO_SNSTROS.T_CONSULTA_SOLICITUD;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: CGDV$CHK_CHAR_REF_CODES(:AMS.AMS_ESTDO, :AMS.MEAN_AMS_ESTDO, 'ESTADO_SINIESTRO'); WHEN NO_DATA_FOUND THEN :AMS.MEAN_AMS_ESTDO := NULL
    PKG_RGSTRO_SNSTROS.PRC_CONSULTAR_SOLICITUD(P_ENTRADA => l_entrada, P_CONSULTA => l_consulta, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0297 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_DIAS_DSFSE != :DVA_DIAS_DSFSE THEN CALCULAR_DESFASE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0298 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :AMS_CDGO_AMPRO IN ('02','03','04','05') THEN :GLOBAL.ADICIONALES := 'S'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0299 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_RAM_CDGO := :SNA_RAM_CDGO; :AMS_NMRO_ITEM := :SNA_NMRO_ITEM; :AMS_FCHA_MRA := :SNA_FCHA_SNSTRO; :AMS_NMRO_SNSTRO := :SNA_NMRO_SNSTRO; :AMS_NMRO_C
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0300 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_VLOR_PGDO := 0; :AMS_ESTDO := '02'
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0301 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :AMS_USRIO := :parameter.p_codigo_usuario; IF :AMS_FCHA_MDFCCION IS NULL THEN :AMS_FCHA_MDFCCION := SYSDATE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0302 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :GLOBAL.ADICIONALES = 'N' THEN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0303 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF :VPR_TPO_VLOR = 'S' THEN Set_Item_Property('DRV_VLOR_AVSDO'/'DRV_VLOR_CNSTTDO', NAVIGABLE/ENABLED/UPDATEABLE, PROPERTY_FALSE) ELSE ... PROPERTY_TRU
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0304 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: EXCEPTION WHEN OTHERS THEN FCHA_VENC_LIM := NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0305 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: SELECT POL_TPOPLZA INTO V_TIPO FROM PLZAS WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA; IF V_TIPO = 'C' THEN
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0306 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: IF NVL(V_DRV_VLOR_CNSTTDO,0) <> 0 THEN pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO, :SNA.SNA_RAM_CDGO, V_DRV_VLOR_CNSTTDO, VMENSAJE)
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0307 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_FCHA_DSCPCION := null; :DVA_RPRTDO_CBRNZA := 'N'; :DVA_FCHA_ULTMO_PGO := null; :DVA_FCHA_CRTA1 := NULL; :DVA_FCHA_CRTA2 := NULL
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0308 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :DVA_USRIO := :parameter.p_codigo_usuario; :DVA_FCHA_MDFCCION := SYSDATE
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0309 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :SNA_USRIO := :parameter.p_codigo_usuario; :SNA_FCHA_MDFCCION := SYSDATE; :SNA_FCHA_ULTMO_PGO := null
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0310 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: OPEN NITS; IF NITS%NOTFOUND AND INSERTO = 0 THEN OPEN NITS_RET; IF :GLOBAL.DIRECCION = 'S' ... OPEN ARRENDATARIOS; IF INSERTO = 0 ... OPEN C_ARRNDTRIO
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0311 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: :RETIRADA := 'S'; :GLOBAL.GENERA := 'S'; :GLOBAL.YA_GENERO := 'S'; AMBOS := 'N'; :DVA.SUM_SNA_VLOR_AVSDO := 0; :DVA.SUM_SNA_VLOR_CNSTTDO := 0
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

  PROCEDURE t_0312 IS
    l_entrada PKG_RGSTRO_SNSTROS.T_ENTRADA := f_entrada_base;
    l_salida PKG_RGSTRO_SNSTROS.T_SALIDA_REGISTRO;
    l_resultado PKG_RGSTRO_SNSTROS.T_RESULTADO;
  BEGIN
    -- PENDIENTE: preparar datos que cumplan: ELSE :DVA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA; :DVA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA; :DVA.DVA_RAM_CDGO := P_RSGOS_VGNTES.RVI_RAM_CDGO;
    PKG_RGSTRO_SNSTROS.PRC_REGISTRAR_SINIESTRO(P_ENTRADA => l_entrada, P_SALIDA => l_salida, P_RESULTADO => l_resultado);
    ut.expect(l_resultado.codigo).to_equal(PKG_RGSTRO_SNSTROS.C_OK);
  END;

END PKG_RGSTRO_SNSTROS_TEST;
/
