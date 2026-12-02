-- fuente: ORGSNVDDES_CLEAN.fmt L956-L967 | WHEN-VALIDATE-ITEM (DRC.DI_AREA)
IF :DRC.ESTRATO_INMBLE IS NOT NULL THEN
  IF :DRC.ESTRATO_INMBLE NOT IN (1,2,3,4,5,6,7) THEN
	  MOSTRAR_MENSAJE('El código del estrato no está dentro de los valores definidos','E',TRUE);
  END IF;
END IF;
IF :DRC.DI_AREA IS NOT NULL THEN
  IF NVL(:DRC.DI_AREA,0) < 1 OR NVL(:DRC.DI_AREA,0) > 400 THEN
    MOSTRAR_MENSAJE('El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400','E',TRUE);
  END IF;
END IF;
