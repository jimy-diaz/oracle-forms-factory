-- fuente: ORGSNVDDES_CLEAN.fmt L1333-L1344 | WHEN-VALIDATE-ITEM (DRC2.DI_AREA)
IF :DRC2.ESTRATO IS NOT NULL THEN
  IF :DRC2.ESTRATO NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
IF :DRC2.DI_AREA IS NOT NULL THEN
  IF NVL(:DRC2.DI_AREA,0) < 1 OR NVL(:DRC2.DI_AREA,0) > 400 THEN
    MOSTRAR_MENSAJE('El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400','E',TRUE);
  END IF;
END IF;
