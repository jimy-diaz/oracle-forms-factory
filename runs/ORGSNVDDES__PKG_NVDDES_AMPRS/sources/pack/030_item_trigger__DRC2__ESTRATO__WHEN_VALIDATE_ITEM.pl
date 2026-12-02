-- fuente: ORGSNVDDES_CLEAN.fmt L1315-L1320 | WHEN-VALIDATE-ITEM (DRC2.ESTRATO)
IF :DRC2.ESTRATO IS NOT NULL THEN
  IF :DRC2.ESTRATO NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
