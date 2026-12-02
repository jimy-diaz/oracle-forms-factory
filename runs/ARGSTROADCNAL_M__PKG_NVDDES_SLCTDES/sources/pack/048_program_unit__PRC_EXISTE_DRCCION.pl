-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9951-L10015 | PRC_EXISTE_DRCCION
PROCEDURE PRC_EXISTE_DRCCION IS

EXISTE_SOL     NUMBER;
EXISTE         NUMBER;
SOLICITUD      NUMBER;

BEGIN	
--	mostrar_mensaje('en prc_existe direccion','i',false);
	
  GO_BLOCK('ARR');
  GO_RECORD('1');
  LOOP	 	
	  IF :ARR_ESTDO_CMBIO = 'A' AND :TMP_TPO_SLCTUD = 'RI' THEN   	
		  -- MANTIS #35758 SE PIERDE LA DIRECCION AL CAMBIO DEL INQUILINO
		  -- SE VALIDA NUEVAMENTE DESPUES DEL PROCESO SI EXISTE LA DIRECCION  GGM 28/04/2015		            
		  -- MANTIS #38279 - 42287 SE PIERDE LA DIRECCION AL CAMBIO DEL INQUILINO GGM 05/08/2015  - 01/03/2016 GGM 
		    SELECT COUNT(8)
			    INTO EXISTE_SOL
		      FROM DIRECCIONES
		     WHERE DI_SOLICITUD = :SES_NMRO
		       AND DI_TPO_DRCCION = 'E';
		       
			  SELECT COUNT(8)
			    INTO EXISTE
		      FROM DIRECCIONES
		     WHERE DI_SOLICITUD = :ARR_NMRO_SLCTUD
		       AND DI_TPO_DRCCION = 'E'; 
		       
		       
		      -- mostrar_mensaje('existe_sol y existe '||EXISTE_SOL||' '||EXISTE,'i',false);
        IF NVL(EXISTE,0) = 0 THEN		             
        	IF NVL(EXISTE_SOL,0) = 0 THEN
        	  BEGIN 
 	            INSERT INTO DIRECCIONES 
 	                 (DI_SOLICITUD,DI_TPO_DRCCION,DI_DIRECCION,DI_DIVPOL_CODIGO,DI_USRIO,
                    DI_FCHA_MDFCCION,DI_TLFNO,DI_EXTNSION)
                VALUES 
                 (:ARR_NMRO_SLCTUD,'E',:DIR.DI_DIRECCION,:DIR.DI_DIVPOL_CODIGO,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,
                  :DIR.DI_TLFNO,NULL);
            EXCEPTION
	            WHEN OTHERS THEN
		            MOSTRAR_MENSAJE('Error, en el insert de DIRECCIONES del Post Insert Arr ' || sqlerrm, 'W', TRUE);
            END;  
        	ELSE
			      UPDATE DIRECCIONES  
			         SET DI_SOLICITUD = :ARR_NMRO_SLCTUD
			       WHERE DI_SOLICITUD = :SES_NMRO
			         AND DI_TPO_DRCCION = 'E';
			      COMMIT;
			    END IF;
			  END IF;
    END IF;
  
		IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
		  EXIT;
		ELSE
		  NEXT_RECORD;
		END IF;
		
END LOOP;


	--mostrar_mensaje('sale de prc_existe direccion','i',false);
END;
