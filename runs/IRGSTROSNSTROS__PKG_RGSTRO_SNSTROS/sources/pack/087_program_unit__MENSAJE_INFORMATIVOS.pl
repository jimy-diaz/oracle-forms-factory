-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9195-L9233 | MENSAJE_INFORMATIVOS
PROCEDURE MENSAJE_INFORMATIVOS IS

N  NUMBER;

BEGIN
   IF (MESSAGE_CODE = 40100) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Se encuentra en el primer registro');
   ELSIF (MESSAGE_CODE = 40301) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'No se obtuvieron registros en la consulta, Reintente');
   ELSIF (MESSAGE_CODE = 40350) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Registro no localizado en la consulta');
   ELSIF (MESSAGE_CODE = 40352) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Se encuentra en el ultimo registro');   
   ELSIF (MESSAGE_CODE = 40353) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Consulta cancelada');
   ELSIF (MESSAGE_CODE = 40400) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Informacion Actualizada');
   ELSIF (MESSAGE_CODE = 41800) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'Campo no contiene lista de valores');
   ELSIF (MESSAGE_CODE = 42100) THEN
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         'No hay errores encontrados recientemente');
   ELSE
      SET_ALERT_PROPERTY('MSG_INFORMATIVO',ALERT_MESSAGE_TEXT,
                         MESSAGE_TYPE||' - '||TO_CHAR(MESSAGE_CODE)||' - '||
                         MESSAGE_TEXT);
   END IF;

   N := SHOW_ALERT('MSG_INFORMATIVO');
END;
