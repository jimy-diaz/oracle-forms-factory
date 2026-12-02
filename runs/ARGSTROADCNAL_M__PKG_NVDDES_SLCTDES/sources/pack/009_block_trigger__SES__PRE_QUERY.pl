-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1615-L1635 | PRE-QUERY (SES)
/* CGPR$CPY_CTX_GLOBALS */
/* Copy into primary key item(s) value of last current row, if auto- */
/*   querying                                                        */
BEGIN
--  IF (:GLOBAL.CG$DO_AUTO_QUERY = 'Y') THEN
--    :SES.SES_NMRO := :GLOBAL.CG$SES_SES_NMRO;
--  END IF;

IF :SES_NMRO IS NULL OR :TMP_TPO_SLCTUD IS NULL THEN
	 MOSTRAR_MENSAJE('Para nueva consulta digite la solicitud','I',TRUE);
   --MOSTRAR_MENSAJE('Falta ingresar el numero de la Solicitud o el Tipo Solicitud.','I',TRUE);
ELSE
   :GLOBAL.TIPO_SOLICITUD := :TMP_TPO_SLCTUD;
END IF; 
:TMP_VLOR_DESCTO := 0;
:TMP_VLR_ESTDIOS := 0;
:VALOR_LIQUIDACION := 0;
:global.motivo := '';
END;
