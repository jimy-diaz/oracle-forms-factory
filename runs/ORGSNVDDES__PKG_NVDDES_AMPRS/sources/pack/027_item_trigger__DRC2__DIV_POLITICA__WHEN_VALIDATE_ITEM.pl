-- fuente: ORGSNVDDES_CLEAN.fmt L1206-L1235 | WHEN-VALIDATE-ITEM (DRC2.DIV_POLITICA)
DECLARE
	EXISTE VARCHAR2(1);

BEGIN
	IF :div_politica IS NOT NULL THEN
  BEGIN
    EXISTE := FUN_CIUDADES_AUTORIZADAS(:div_politica,:PARAMETER.P_CODIGO_SUCURSAL);
    IF EXISTE = 'N' THEN
  	  MOSTRAR_MENSAJE('Inmueble Ubicado fuera de las zonas de cobertura. Verifique la Ciudad en que esta ubicado el inmueble','E',TRUE);
    END IF;
  EXCEPTION
	  WHEN OTHERS THEN
	    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
  END;
  
  IF :DIV_POLITICA IS NOT NULL THEN
    BEGIN
      SELECT NOM_CIU
        INTO :NOM_CIUDAD
        FROM V_DIVISION_POLITICAS
       WHERE CODAZZI_CIU  = :DIV_POLITICA;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('No encontro la ciudad asociada a la dirección.','E',TRUE);
    END;
  END IF;
 END IF;
END;
