-- fuente: ORGSNVDDES_CLEAN.fmt L3131-L3137 | WHEN-VALIDATE-ITEM (SES.DI_AREA)
IF :SES.DI_AREA IS NOT NULL THEN
  IF NVL(:SES.DI_AREA,0) < 1 or NVL(:SES.DI_AREA,0) > 400 THEN
    MOSTRAR_MENSAJE('El Valor Digitado Supera el Limite de Metraje. Max(400). Los valores validos son de 1 a 400','E',TRUE);
  END IF;
END IF;
