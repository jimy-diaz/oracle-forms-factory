-- fuente: ORGSNVDDES_CLEAN.fmt L632-L657 | POST-QUERY (AMP)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :APR_TPO_AMPRO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value            /* MOD: Value to be validated              */
     ,:MEAN_TPO_AMPRO    /* MOD: Domain meaning                     */
     ,'TIPO_AMPARO'         );  /* IN : Reference codes domain             */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :MEAN_TPO_AMPRO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

-- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
IF NVL(:AMP.APR_MDFCA_VLRES,'N')  = 'S' THEN
  SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_TRUE);
ELSE
	SET_ITEM_PROPERTY('RVL_VLOR',ENABLED,PROPERTY_FALSE);
END IF;
