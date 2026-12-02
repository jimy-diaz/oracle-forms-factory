-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5670-L5706 | POST-QUERY (AMS)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :AMS.AMS_ESTDO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value             /* MOD: Value to be validated             */
     ,:AMS.MEAN_AMS_ESTDO    /* MOD: Domain meaning                    */
     ,'ESTADO_SINIESTRO' );  /* IN : Reference codes domain            */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :AMS.MEAN_AMS_ESTDO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  CGFK$CHK_AMS_AMS_APR_FK(
      TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('EL Codigo de Amparo no Existe','E', TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;

  
END;


PR_TIPO_DE_PRIMA;
