-- fuente: ORGSNVDDES_CLEAN.fmt L2883-L2913 | WHEN-VALIDATE-ITEM (SES.DIV_PLTCA)
DECLARE
	EXISTE VARCHAR2(1);
  
BEGIN
	IF :div_pltca IS NOT NULL THEN
  BEGIN
    EXISTE := FUN_CIUDADES_AUTORIZADAS(:div_pltca,:PARAMETER.P_CODIGO_SUCURSAL);
    IF EXISTE = 'N' THEN
  	  MOSTRAR_MENSAJE('Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble','E',TRUE);
    END IF;
  EXCEPTION
	  WHEN OTHERS THEN
	    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
  END;
  
  IF :DIV_PLTCA IS NOT NULL THEN
    BEGIN
      SELECT NOM_CIU
        INTO :NOM_CDAD
        FROM V_DIVISION_POLITICAS
       WHERE CODAZZI_CIU  = :DIV_PLTCA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('No encontro la ciudad asociada a la dirección.','E',TRUE);
    END;
  END IF;
 END IF;
END;
