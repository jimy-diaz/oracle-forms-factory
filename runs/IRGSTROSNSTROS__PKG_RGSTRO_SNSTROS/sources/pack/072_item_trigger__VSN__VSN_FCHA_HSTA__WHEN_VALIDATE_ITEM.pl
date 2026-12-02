-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7711-L7735 | WHEN-VALIDATE-ITEM (VSN.VSN_FCHA_HSTA)
DECLARE
	EXISTE  NUMBER;
	
BEGIN
	IF :VSN_FCHA_HSTA IS NOT NULL THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'S';
    IF NVL(EXISTE,0) > 0 THEN
      IF :VSN_FCHA_HSTA > ADD_MONTHS(:DVA_FCHA_MRA,:VSN_PRDOS)-1 THEN
	      MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la mora mas los periodos','E',TRUE);
      END IF;
    ELSE
      IF :VSN_FCHA_HSTA > TRUNC(SYSDATE) THEN
	      MOSTRAR_MENSAJE('La fecha hasta no puede ser mayor a la fecha actual','E',TRUE);
      END IF;  	
    END IF;
    IF :VSN_FCHA_HSTA < :VSN_FCHA_DSDE THEN
	    MOSTRAR_MENSAJE('La fecha hasta no puede ser menor a la fecha desde','E',TRUE);
    END IF;
  END IF;
END;
