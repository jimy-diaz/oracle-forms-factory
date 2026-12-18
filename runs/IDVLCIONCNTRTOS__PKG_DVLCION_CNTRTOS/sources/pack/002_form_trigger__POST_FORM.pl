-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L196-L208 | POST-FORM
/* CGPR$SAVE_CTX_ON_EXIT */
/* This saves primary keys of current rows into globals upon leaving */
/*   form                                                            */
BEGIN
  :GLOBAL.CG$SNA_SNA_NMRO_SNSTRO := :SNA.SNA_NMRO_SNSTRO;
  :GLOBAL.CG$SNA_SNA_RAM_CDGO := :SNA.SNA_RAM_CDGO;
  :GLOBAL.CG$CND_CND_CDGO_DVLCION := :CND.CND_CDGO_DVLCION;
  :GLOBAL.CG$CND_CND_NMRO_SNSTRO := :CND.CND_NMRO_SNSTRO;
  :GLOBAL.CG$CND_CND_RAM_CDGO := :CND.CND_RAM_CDGO;
  :GLOBAL.SOLICITUD := NULL;
END;
