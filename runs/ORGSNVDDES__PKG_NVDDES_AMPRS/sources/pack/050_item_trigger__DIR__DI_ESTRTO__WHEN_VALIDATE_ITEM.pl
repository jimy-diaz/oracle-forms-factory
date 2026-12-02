-- fuente: ORGSNVDDES_CLEAN.fmt L2094-L2099 | WHEN-VALIDATE-ITEM (DIR.DI_ESTRTO)
IF :DIR.DI_ESTRTO IS NOT NULL THEN
  IF :DIR.DI_ESTRTO NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
