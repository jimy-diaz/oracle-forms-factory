-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2432-L2626 | KEY-NEXT-ITEM (DVA.DRV_FCHA_AVISO)
		  	
	DECLARE
		V_POLIZA	        NUMBER;
		FECHA             DATE;
		V_PROVISORIA      VARCHAR2(1);
	  V_TERMOK          VARCHAR2(1);
	  V_ANUPOL          VARCHAR2(1);
		
	BEGIN
		BEGIN
	
	   IF :DRV_FCHA_AVISO IS NOT NULL THEN 
	     BEGIN
	        DECLARE 
	        DIAS NUMBER(2);
	        FECHA   DATE;
	        MENSAJE VARCHAR2(50); 
	        PRDO    VARCHAR2(6);  
	    
	        BEGIN
	        	  BEGIN
	        	    SELECT MAX(SNA_FCHA_AVSO)
	        	      INTO FECHA
	        	      FROM AVSOS_SNSTROS
	        	     WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
	        	       AND SNA_ESTDO_SNSTRO = '09'
	        	       AND SNA_ESTDO_PGO = '03';
	        	    IF FECHA IS NOT NULL THEN
	        	  	  MOSTRAR_MENSAJE('Existe un siniestro con estado de siniestro Objetado y estado de pago Objetado con fecha de Aviso  '||fecha,'I',FALSE);
	        	    END IF; 	   
	        	  EXCEPTION
	        	    WHEN NO_DATA_FOUND THEN
	        	      NULL;
	        	  END;
	            -- GGM. 13/03/2012 PAGOS ANTICIPADOS
	            --:SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:DRV_FCHA_AVISO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO ,MENSAJE,PRDO );
	            BEGIN
	              :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
	            EXCEPTION
	   	          WHEN OTHERS THEN
	   	            MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
	            END;
	            :SNA_PRDO := PRDO;
	
	           IF :GLOBAL.ADICIONALES = 'N' THEN
	            :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);  --:SNA_FCHA_PGO);  -- PARA SUBSANACIONES 11/03/2014  GGM.
	            :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
	            FECHA := :DVA_FCHA_DSDE ;
	            DIAS  :=  TO_NUMBER(TO_CHAR(FECHA,'dd'));
	            :DVA_FCHA_DSDE := FECHA-DIAS+1;
	            IF :DVA_FCHA_MRA IS NULL THEN 
	              :DVA_FCHA_MRA  := :DVA_FCHA_DSDE; 
	            END IF;
	           ELSE
	              :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
	              GO_BLOCK('SNA');
		            FIRST_RECORD;
	              :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
	  	          GO_BLOCK('AMS');
	              GO_ITEM('AMS_CDGO_AMPRO');
	           END IF;
	           IF :SNA_FCHA_PGO IS NULL THEN
	               :DRV_FCHA_AVISO := NULL;
	               :DVA_FCHA_MRA := NULL;
	               :SNA_FCHA_PGO := NULL;
		             :SNA_PRDO := NULL;
	               MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
	            END IF;
	         END;
	   END;
	END IF;
	   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N'  THEN
	
	      PR_BUSCAR_RSGOS_VGNTES;
	
	      --TRAER_ULTIMO_AUMENTO;
	
	      -- se debe incluir validación para la cesión porque cuando se presentaba y la fecha de mora era menor a la fecha de la
	      -- novedad se iba la histórico y traía todos los valores incluyendo la póliza que estaba antes de la cesión. SPPC. 19/01/2008.
	      BEGIN
	   	    SELECT RVI_NMRO_PLZA 
	   	      INTO V_POLIZA
	   	      FROM RSGOS_VGNTES
	   	     WHERE RVI_NMRO_ITEM = :DVA_NMRO_SLCTUD;
	   	     IF V_POLIZA != :DVA_NMRO_PLZA THEN
	   	     	  :DVA_NMRO_PLZA := V_POLIZA;
	   	     	  :SNA_NMRO_PLZA := V_POLIZA;
	   	     END IF;
	      EXCEPTION
	      	WHEN NO_DATA_FOUND THEN
	      	  NULL;
	      END;
	      
	      BEGIN
	   	    SELECT POL_POLIZA_SIMON 
	   	      INTO :SNA_POLIZA_SIMON
	   	      FROM PLZAS
	   	     WHERE POL_NMRO_PLZA = V_POLIZA;
	   	    
	   	    IF :SNA_POLIZA_SIMON IS NOT NULL THEN
	       	  V_PROVISORIA := F_POLIZA_PROVISORIA(3,37,486,:SNA_POLIZA_SIMON ,V_TERMOK,V_ANUPOL);
	       	  IF V_PROVISORIA = 'S' THEN
	       	    MOSTRAR_MENSAJE('La Póliza esta provisoria no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
	       	  END IF;
	       	  IF V_ANUPOL = 'S' THEN
	       	  	MOSTRAR_MENSAJE('La Póliza esta Anulada no puede ingresar el siniestro. Verifique con Emisión ','E',TRUE);
	       	  END IF;
	       	END IF;
	      EXCEPTION
	      	WHEN NO_DATA_FOUND THEN
	      	  NULL;
	   	  END;
	
	      NEXT_ITEM;
	     ELSE
	       NEXT_ITEM;
	     END IF;
	  END;
	  
	  IF :TIPO_POLIZA = 'I' THEN
	  --	MOSTRAR_MENSAJE('DATOS  '||:VIGENCIA_FINAL||' '||:DVA_FCHA_DSDE||' '||:DVA_FCHA_HSTA||' '||:DRV_FCHA_AVISO||' '||:SNA_PRDO,'I',FALSE);
	  	-- Se ingresa validación de la fecha hasta de la póliza individual según ajuste de pagos anticipados GGM. 05/12/2012
	    IF TO_CHAR(:DVA_FCHA_HSTA,'MMYYYY') = TO_CHAR(:VIGENCIA_FINAL,'MMYYYY')  THEN
	       MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
	    ELSE
	    	IF TRUNC(:DVA_FCHA_HSTA) < TRUNC(:VIGENCIA_FINAL)  THEN
	    		MOSTRAR_MENSAJE('La fecha de terminación de la vigencia de la póliza es : '||:VIGENCIA_FINAL,'E',TRUE);
	      END IF;
	    END IF;  
	  END IF;							
	END;
	
	BEGIN
	   IF :DRV_FCHA_AVISO IS NOT NULL THEN 
	   BEGIN
	        DECLARE 
	        DIAS NUMBER(2);
	        FECHA   DATE;
	        MENSAJE VARCHAR2(50); 
	        PRDO    VARCHAR2(6);
	    
	         BEGIN
	           IF :GLOBAL.ADICIONALES = 'N' THEN
	            :DVA_FCHA_HSTA := LAST_DAY(:DRV_FCHA_AVISO);
	            :DVA_FCHA_DSDE := :DVA_FCHA_HSTA -31;
	            FECHA := :DVA_FCHA_DSDE ;
	            DIAS  :=  TO_NUMBER(TO_CHAR(FECHA,'dd'));
	            :DVA_FCHA_DSDE := FECHA-DIAS+1;
	            IF :DVA_FCHA_MRA IS NULL THEN 
	               :DVA_FCHA_MRA  := :DVA_FCHA_DSDE; 
	            END IF;
	           ELSE
	              :DVA_FCHA_MRA := :DRV_FCHA_AVISO;
	              GO_BLOCK('SNA');
		            FIRST_RECORD;
	              :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
	  	          GO_BLOCK('AMS');
	              GO_ITEM('AMS_CDGO_AMPRO');
	           END IF;
	           -- GGM. 13/03/2012 PAGOS ANTICIPADOS
	            --:SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:DRV_FCHA_AVISO,:DVA_NMRO_PLZA,:DVA_CLSE_PLZA,:DVA_RAM_CDGO ,MENSAJE,PRDO );
	            BEGIN
	              :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
	            EXCEPTION
	   	          WHEN OTHERS THEN
	   	            MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
	            END;
	            :SNA_PRDO := PRDO;
	            IF :SNA_FCHA_PGO IS NULL THEN
	               :DRV_FCHA_AVISO := NULL;
	               :DVA_FCHA_MRA := NULL;
	               :SNA_FCHA_PGO := NULL;
		             :SNA_PRDO := NULL;
	               MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'E',TRUE);
	            END IF;
	         END;
	   END;
	END IF;
	   IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N'  THEN
	  
	      PR_BUSCAR_RSGOS_VGNTES; 
	      
	  -- se quita provisional porque esta la consulta demorada GGM. 09/10/2014
	    --  TRAER_ULTIMO_AUMENTO;
	     
	      NEXT_ITEM;
	   ELSE
	      NEXT_ITEM;
	   END IF;
	END;	
		 	
