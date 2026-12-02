-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3793-L3888 | ON-ERROR (SNA)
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
        IF (constraint_name = 'SNA_RMO_FK') THEN
          MOSTRAR_MENSAJE('Este Ramo no Existe','E',TRUE);
        ELSIF (constraint_name = 'SNA_CAS_FK') THEN
          MOSTRAR_MENSAJE('La Combinacion Causa y Ramo no Existe','E',TRUE);
        ELSE
          message(server_msg);
          RAISE FORM_TRIGGER_FAILURE;
        END IF;
     END IF;
 
      /* FK - Child record found */
      IF (server_err = 2292) THEN
        IF (err_code = 40510) THEN
          IF (constraint_name = 'SAL_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Siniestros Altra ','E',TRUE);
          ELSIF (constraint_name = 'PES_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Pagos Efectuados Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'OBS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Objeciones Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'LQS_SNA_FK') THEN
           MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Liquidaciones Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'CND_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Contratos por Devolver ','E',TRUE);
          ELSIF (constraint_name = 'AMS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Amparos Siniestros ','E',TRUE);
          ELSIF (constraint_name = 'AJS_SNA_FK') THEN
            MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros mientras existan
Ajustes Siniestros ','E',TRUE);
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
      MOSTRAR_MENSAJE('Error: Debe Tener un Registro de Deuda para Buscar en Avisos Siniestros','E',TRUE);
      RAISE FORM_TRIGGER_FAILURE;
    ELSIF (err_code = 41106) THEN
      MOSTRAR_MENSAJE('Error:Debe Tener un Registro de Deuda para Insertar en Avisos Siniestros','E',TRUE);
      RAISE FORM_TRIGGER_FAILURE;
      END IF;
    END IF;
 
    /* If error not found, issue default message */
    message(err_type||'-'||to_char(err_code)||': '||ERROR_TEXT);
    RAISE FORM_TRIGGER_FAILURE;
 
  END;
  MENSAJE_INFORMATIVOS;
END;
