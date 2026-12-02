-- fuente: ORGSNVDDES_CLEAN.fmt L3088-L3093 | WHEN-VALIDATE-ITEM (SES.ESTRTO)
IF :ESTRTO IS NOT NULL THEN
  IF :ESTRTO NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
