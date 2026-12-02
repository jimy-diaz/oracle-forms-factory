-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2412-L2428 | WHEN-VALIDATE-ITEM (DVA.DRV_FCHA_AVISO)
DECLARE
	V_FECHA DATE;
	l_fecha DATE;
	l_obsr  VARCHAR2(4000);
	
BEGIN
  IF :DRV_FCHA_AVISO > SYSDATE THEN 
    MOSTRAR_MENSAJE('La Fecha de Aviso no Puede ser  Mayor a la Fecha Actual','E',FALSE);
  END IF;
  IF NOT :System.Form_Status = 'QUERY' THEN
    VERIFICAR_SIN_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  END IF;
 
END;	                                       
	                                       
