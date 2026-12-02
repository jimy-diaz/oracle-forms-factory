-- fuente: ORGSNVDDES_CLEAN.fmt L12138-L12159 | VALIDAR_DEVOLUCION
FUNCTION validar_devolucion(p_valor number) RETURN VARCHAR2 IS
  V_VLOR_PRMA 	   NUMBER (16, 2);
	N 						   NUMBER;
BEGIN

  IF P_VALOR > 200000 THEN
    SET_ALERT_PROPERTY('MSG_PREGUNTA',ALERT_MESSAGE_TEXT,
                       'Está intentando hacer una devolución que supera el valor permitido. Está realizando una devolución por '||p_valor ||'. Desea continuar?');
    N := SHOW_ALERT('MSG_PREGUNTA');
    IF N =ALERT_BUTTON1 THEN
      RETURN('S');
    ELSE          
    	RETURN('N');
    END IF;
  ELSE
  	RETURN('S');
  END IF; 
EXCEPTION
 WHEN OTHERS THEN
   MOSTRAR_MENSAJE('Error validando la devolución '||sqlerrm,'E',TRUE); 	
END;
