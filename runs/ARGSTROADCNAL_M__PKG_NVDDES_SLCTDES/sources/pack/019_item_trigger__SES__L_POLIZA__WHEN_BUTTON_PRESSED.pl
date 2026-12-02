-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2137-L2147 | WHEN-BUTTON-PRESSED (SES.L_POLIZA)
DECLARE 
   dummy	 BOOLEAN; 
BEGIN 
 If :TMP_tpo_slctud='TS' Then
    dummy := Show_LOV('CGFK$SES_SES_NMRO_PLZA'); 
 Else
   MOSTRAR_MENSAJE('El campo no se puede actualizar','I',FALSE);
 End If;
END;
