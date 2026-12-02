-- fuente: ORGSNVDDES_CLEAN.fmt L13693-L13718 | PRC_VALIDA_FECHA
PROCEDURE PRC_VALIDA_FECHA  IS

BEGIN
	-- MANTIS 55289 GGM 13/06/2017 

  IF :TIENE_SEGURO = 'S' THEN
    GO_BLOCK('RAV'); 
    LOOP
      IF :AMP.APR_CDGO_AMPRO = '01' THEN
     	  IF :RVL_CNCPTO_VLOR = '02' THEN  
     	    IF :TIENE_CUOTA = 'S' THEN
     		    MOSTRAR_MENSAJE('La cuota de Admon esta asegurada en la Solicitud. Por favor verifique  ' ,'E',TRUE);
     	    ELSE
     	   	  EXIT;
     	    END IF;
          NEXT_RECORD;
        ELSE
         EXIT;
       END IF;
      ELSE
     	  EXIT;  	
      END IF;
    END LOOP;
  END IF;
END;
