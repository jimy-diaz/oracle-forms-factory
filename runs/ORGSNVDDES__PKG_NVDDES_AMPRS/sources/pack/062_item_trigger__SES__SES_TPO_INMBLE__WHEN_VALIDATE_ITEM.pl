-- fuente: ORGSNVDDES_CLEAN.fmt L2838-L2856 | WHEN-VALIDATE-ITEM (SES.SES_TPO_INMBLE)
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SES_TPO_INMBLE;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_TPO_INMBLE    /* MOD: Domain meaning                     */
     ,'TIPO_INMUEBLE'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_TPO_INMBLE := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
