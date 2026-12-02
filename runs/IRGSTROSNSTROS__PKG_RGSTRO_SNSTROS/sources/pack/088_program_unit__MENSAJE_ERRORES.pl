-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9238-L9291 | MENSAJE_ERRORES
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
     ELSIF (ERROR_CODE = 40202) THEN
        SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'El campo debe ser digitado');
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
     END IF;
  END IF;
END;
