-- fuente: ORGSNVDDES_CLEAN.fmt L2112-L2123 | WHEN-VALIDATE-ITEM (DIR.DI_AREA)
IF :DIR.DI_ESTRTO IS NOT NULL THEN
  IF :DIR.DI_ESTRTO NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
IF :DIR.DI_AREA IS NOT NULL THEN
  IF NVL(:DIR.DI_AREA,0) < 1 OR NVL(:DIR.DI_AREA,0) > 400 THEN
	  MOSTRAR_MENSAJE('El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400','E',TRUE);
  END IF;
END IF;
