-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5554-L5639 | ON-ERROR (AMS)
/* CGTE$BLK_LEVEL_ERROR_TRAP */
/* Trap errors returning from the server and report in a user */
/*   friendly manner                                          */
BEGIN
  DECLARE
    err_code        CONSTANT NUMBER         := ERROR_CODE;
    err_type        CONSTANT VARCHAR2(3)    := ERROR_TYPE;
    server_err               NUMBER         := abs(DBMS_ERROR_CODE);
    server_msg               VARCHAR2(2000) := DBMS_ERROR_TEXT;
    constraint_name          VARCHAR2(61);
  BEGIN
    MENSAJE_ERRORES;
    IF (err_type = 'FRM' AND    
        err_code IN (40506, 40508, 40509, 40510) ) THEN
 
      /* Remove recursive errors from the top of the stack */
      WHILE (server_err = 604) LOOP
        CGTE$POP_ERROR_STACK(server_err, server_msg);
      END LOOP;
 
      /* Check and report the generic constraint violations */
      IF ( CGTE$CHECK_CONSTRAINT_VIO(server_err, server_msg) ) THEN
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
 
      /* Check and report the constraint violations specific to this
         block */
      constraint_name := CGTE$STRIP_CONSTRAINT(server_msg);
 
      /* FK - Parent key not found */
      IF (server_err = 2291) THEN
        IF (constraint_name = 'AMS_APR_FK') THEN
          message('Error: Esta Descripcion no Existe');
        ELSE
          message(server_msg);
        END IF;
        RAISE FORM_TRIGGER_FAILURE;
      END IF;
 
      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'VSN_AMS_FK') THEN
            MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan
Valores Siniestros','E',TRUE);
          ELSIF (constraint_name = 'VPE_AMS_FK') THEN
             MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Pagos Efectuados ','E',TRUE);
          ELSIF (constraint_name = 'VLD_AMS_FK') THEN
             MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Deudas ','E',TRUE);
          ELSIF (constraint_name = 'VAJ_AMS_FK') THEN
              MOSTRAR_MENSAJE('No Puede borrar Amparos Siniestros mientras existan

Valores Ajustados ','E',TRUE);
          ELSE
            message(server_msg);
            RAISE FORM_TRIGGER_FAILURE;
          END IF;
        ELSIF (err_code = 40509) THEN
          message(server_msg);
         RAISE FORM_TRIGGER_FAILURE;
        END IF;
     END IF;
    END IF;
 
    IF (err_type = 'FRM' AND    
        err_code IN (41105, 41106) ) THEN
      IF (err_code = 41105) THEN
         MOSTRAR_MENSAJE('Error:Debe Tener un Registro de Avisos Siniestros para Buscar Amparos','E',TRUE);
      ELSIF (err_code = 41106) THEN
         MOSTRAR_MENSAJE('Error:Debe Tener un Registro en Avisos Siniestros para Insertar Amparos','E',TRUE);
      END IF;
    END IF;
 
    /* If error not found, issue default message */
    message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT);
    RAISE FORM_TRIGGER_FAILURE;
 
  END;
  MENSAJE_INFORMATIVOS;
END;
