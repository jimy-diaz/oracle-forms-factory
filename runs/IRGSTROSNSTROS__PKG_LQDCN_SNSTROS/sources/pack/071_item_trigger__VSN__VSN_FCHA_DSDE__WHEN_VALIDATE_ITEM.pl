-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7678-L7699 | WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_DSDE)
DECLARE
	EXISTE  NUMBER;
	
BEGIN
	IF :VSN_FCHA_DSDE IS NOT NULL THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_DSDE != :DVA_FCHA_MRA THEN
	      MOSTRAR_MENSAJE('La fecha desde no puede ser diferente a la fecha mora','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_DSDE > trunc(SYSDATE) THEN
  	    MOSTRAR_MENSAJE('La fecha desde no puede ser mayor a la fecha actual','E',TRUE);
      END IF;  	
    END IF;
  END IF;
END;
