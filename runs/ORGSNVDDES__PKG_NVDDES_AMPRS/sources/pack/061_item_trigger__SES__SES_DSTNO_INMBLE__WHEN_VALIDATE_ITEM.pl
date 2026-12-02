-- fuente: ORGSNVDDES_CLEAN.fmt L2768-L2785 | WHEN-VALIDATE-ITEM (SES.SES_DSTNO_INMBLE)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SES_DSTNO_INMBLE;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_DSTNO_INMBLE    /* MOD: Domain meaning                     */
     ,'DESTINO_INMUEBLE'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_DSTNO_INMBLE := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
