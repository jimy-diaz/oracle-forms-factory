-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L8967-L8981 | RETDESCCONCPTO
FUNCTION RETDESCCONCPTO (Concepto VARCHAR2)RETURN VARCHAR2 IS
   Descripcion VARCHAR2(150);
BEGIN
   SELECT CNR.CNR_DSCRPCION
         INTO Descripcion
         FROM CNCPTOS_RCDOS CNR
         WHERE CNR.CNR_CDGO = Concepto;
   Return Descripcion;
RETURN NULL; EXCEPTION
WHEN OTHERS THEN
   Descripcion := SqlErrm; 
   Return Descripcion; 
   Raise Form_Trigger_failure;
END;
