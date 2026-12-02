-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5821-L5845 | WHEN-VALIDATE-ITEM (AMS.AMS_CDGO_AMPRO)
/* CGFK$VALDIDATE_FK */
/* Check that foreign key value exists in referenced table */
BEGIN
  IF (:AMS.DSP_APR_DSCRPCION IS NULL) THEN
  BEGIN
    
CGFK$CHK_AMS_AMS_APR_FK(TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  END IF;
END;
IF :AMS_CDGO_AMPRO IN ('02','03','04','05') THEN
   :GLOBAL.ADICIONALES := 'S';
   IF :DVA_FCHA_DSCPCION IS NULL THEN
      MOSTRAR_MENSAJE('El Inmueble debe estar Desocupado para Recibir este Amparo','E', TRUE);
   END IF; 
END IF;
PR_TIPO_DE_PRIMA;
