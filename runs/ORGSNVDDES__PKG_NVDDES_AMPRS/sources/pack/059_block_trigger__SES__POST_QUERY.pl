-- fuente: ORGSNVDDES_CLEAN.fmt L2367-L2414 | POST-QUERY (SES)
/* CGDV$POPULATE_MEANING */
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

/* DESPLEGAR EL NOMBRE DE LA INMOBILIARIA */

SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION)PRS_NMBRE 
  INTO :NOMBRE_POLIZA
  FROM PLZAS
 WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA;
:global.fecha_canon := to_char(:ses.ses_fcha_ingrso_cuota,'yyyymmdd');

 
