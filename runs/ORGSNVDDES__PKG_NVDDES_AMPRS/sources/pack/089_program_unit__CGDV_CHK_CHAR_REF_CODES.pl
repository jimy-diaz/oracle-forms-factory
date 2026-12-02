-- fuente: ORGSNVDDES_CLEAN.fmt L4046-L4068 | CGDV$CHK_CHAR_REF_CODES
/* CGDV$CHK_CHAR_REF_CODES */
PROCEDURE CGDV$CHK_CHAR_REF_CODES(
   P_VALUE   IN OUT VARCHAR2      /* Value to be validated  */
  ,P_MEANING IN OUT VARCHAR2      /* Domain meaning         */
  ,P_DOMAIN  IN     VARCHAR2) IS  /* Reference codes domain */
/* This trigger checks that the given value exists in the REF_CODES   */
/* table for the given domain.  It must be either one of the distinct */
/* values, or within one of the ranges (high value not null).         */
new_value VARCHAR2(240);
curr_value VARCHAR2(240);
BEGIN
  curr_value := P_VALUE;
  IF (curr_value IS NOT NULL) THEN
    SELECT  RV_MEANING
    INTO    P_MEANING
    FROM    CG_REF_CODES
    WHERE  RV_LOW_VALUE  =curr_value 
    AND     RV_DOMAIN = P_DOMAIN;
    P_VALUE := new_value;
  END IF;
END;
