-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9479-L9524 | CGTE$CHECK_CONSTRAINT_VIO
/* CGTE$CHECK_CONSTRAINT_VIO */
FUNCTION CGTE$CHECK_CONSTRAINT_VIO(
   P_SERVER_ERR IN NUMBER        /* Server error message */
  ,P_SERVER_MSG IN VARCHAR2)     /* Server error number  */
RETURN BOOLEAN IS
/* Check and report Primary/Unique Key, Check Constraint and User */
/* Defined Constraint violations                                  */
  constraint_name VARCHAR2(61);  /* Violated constraint */
  
BEGIN
  /* Check if the error code is one we are interested in */
  IF ( NOT (P_SERVER_ERR IN  (1, 2290) OR
           (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) ) )
  THEN
    RETURN( FALSE );
  END IF;
 
  /* Deal with user defined errors */
  IF (P_SERVER_ERR >= 20000 AND P_SERVER_ERR <= 20999) THEN
    message('Error: '||CGTE$STRIP_FIRST_ERROR(P_SERVER_MSG));
    RETURN( TRUE );
  END IF;
  :V_ERROR := 'N';
 
  /* Deal with Primary/Unique Key and Check Constraint violations */
  constraint_name := CGTE$STRIP_CONSTRAINT(P_SERVER_MSG);
  IF (P_SERVER_ERR = 1) THEN
    IF (constraint_name = 'DVA_PK') THEN
      MOSTRAR_MENSAJE('Existe un Registro con la misma Solicitud y Fecha de Mora','E',FALSE);
    ELSIF (constraint_name = 'SNA_PK') THEN
      MOSTRAR_MENSAJE('Existe un Registro para el mismo Siniestro y Ramo','E',FALSE);
    ELSIF (constraint_name = 'AMS_PK') THEN
      MOSTRAR_MENSAJE('Existe un registro para el mismo Amparo,Concepto y Numero de Siniestro','E',FALSE);
    ELSIF (constraint_name = 'VSN_PK') THEN
    	:V_ERROR := 'S';
      MOSTRAR_MENSAJE('Existe un Registro para el mismo Amparo,Ramo,Nmro Siniestro y Concepto','E',FALSE);
    ELSE
      message(P_SERVER_MSG);
    END IF;
  ELSIF (P_SERVER_ERR = 2290) THEN
    message(P_SERVER_MSG);
  END IF;
  RETURN( TRUE );
END;
