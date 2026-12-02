-- fuente: IRGSTROSNSTROS_CLEAN.fmt L805-L835 | POST-FORM
/* CGPR$SAVE_CTX_ON_EXIT */
/* This saves primary keys of current rows into globals upon leaving */
/*   form                                                            */
BEGIN

  :GLOBAL.CG$DVA_DVA_NMRO_SLCTUD := :DVA.DVA_NMRO_SLCTUD;
  :GLOBAL.CG$DVA_DVA_FCHA_MRA := :DVA.DVA_FCHA_MRA;
  :GLOBAL.CG$SNA_SNA_NMRO_SNSTRO := :SNA.SNA_NMRO_SNSTRO;
  :GLOBAL.CG$SNA_SNA_RAM_CDGO := :SNA.SNA_RAM_CDGO;
  :GLOBAL.CG$AMS_AMS_CDGO_AMPRO := :AMS.AMS_CDGO_AMPRO;
  :GLOBAL.CG$AMS_AMS_RAM_CDGO := :AMS.AMS_RAM_CDGO;
  :GLOBAL.CG$AMS_AMS_NMRO_SNSTRO := :AMS.AMS_NMRO_SNSTRO;
  :GLOBAL.CG$VSN_VSN_CDGO_AMPRO := :VSN.VSN_CDGO_AMPRO;
  :GLOBAL.CG$VSN_VSN_RAM_CDGO := :VSN.VSN_RAM_CDGO;
  :GLOBAL.CG$VSN_VSN_NMRO_SNSTRO := :VSN.VSN_NMRO_SNSTRO;
  :GLOBAL.CG$VSN_VSN_CNCPTO_VLOR := :VSN.VSN_CNCPTO_VLOR;
  
  IF VALIDAR_DVA = 'S' THEN
     BORRAR_DVA;
     --COMMIT;
     --exit_form(no_commit,full_rollback);
  ELSE
    IF VALIDAR_DEUDA = 'S' THEN
      mostrar_mensaje('Error la deuda del siniestro no fue creada ','E',FALSE);
      exit_form(no_commit,full_rollback);
    END IF;
  END IF;
  NULL;
END;
