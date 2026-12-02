-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L6718-L6791 | MENSAJE_ERRORES
PROCEDURE MENSAJE_ERRORES IS
/*
NULL;
*/
N  NUMBER;

BEGIN

  IF (NOT FORM_SUCCESS) THEN
     IF (ERROR_CODE = 40100) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Se encuentra en el primer registro');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40102) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                          'El registro debe ser entrado o eliminado primero');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40103) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Esta funcion no puede ser ejecutada aqui');
         N := SHOW_ALERT('MSG_PRECAUCION');
         RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40200) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'El campo no se puede actualizar');
         N := SHOW_ALERT('MSG_PRECAUCION');
         RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40202) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'El campo debe ser digitado');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40209) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                          'El campo ha sido digitado en un formato no valido. Verifique la ayuda en linea del campo.');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 41000) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Esta funcion no esta actualmente disponible');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 41004) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Esta funcion no esta permitida en este modo');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 41045) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'No puede encontrar item : identificador invalido');
    	N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 41830) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'La lista de valores no obtuvo datos');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSIF (ERROR_CODE = 40209) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                          'El campo ha sido digitado en un formato no valido. Verifique la ayuda en linea del campo.');
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;
     ELSE
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           TO_CHAR(ERROR_CODE) || ' ' || ERROR_TEXT);
        N := SHOW_ALERT('MSG_PRECAUCION');
        RAISE FORM_TRIGGER_FAILURE;     	
     END IF;
  END IF;
END;
