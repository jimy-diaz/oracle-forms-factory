-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L7494-L7527 | CAMBIO_ESTADO
PROCEDURE CAMBIO_ESTADO IS
 MARCADOS NUMBER :=0;
BEGIN
 GO_BLOCK('ARR');
 GO_RECORD('1');
 :GLOBAL.TERMINA_BIEN := 'S';
 LOOP 
    IF :ARR.ARR_ESTDO_CMBIO = 'A' THEN
     IF :ARR.ARR_ESTDO = 'A' THEN
       MARCADOS := MARCADOS + 1;
       :ARR.ARR_ESTDO := 'V';
       IF MARCADOS >= 2 THEN
         :GLOBAL.TERMINA_BIEN := 'N';
         MOSTRAR_MENSAJE('Sólo puede activar un arrendatario.','E',FALSE);
         EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
       END IF;
     ELSE
       :GLOBAL.TERMINA_BIEN := 'N';
       MOSTRAR_MENSAJE('No puede activar un arrendatario vigente','E',TRUE);
     END IF;
    END IF;
    IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
      EXIT;
    ELSE
      NEXT_RECORD;     
    END IF;
 END LOOP;
 IF MARCADOS = 0 THEN
   :GLOBAL.TERMINA_BIEN := 'N';
   MOSTRAR_MENSAJE('No escogio un arrendatario para reactivarlo.','E',TRUE);
 END IF;
 
END;
