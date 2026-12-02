-- fuente: IRGSTROSNSTROS_CLEAN.fmt L15303-L15385 | UP_VLDAR_RGSTRO_SNSTRO
PROCEDURE UP_VLDAR_RGSTRO_SNSTRO IS
																 
	V_POL_NMRO_PLZA PLZAS.POL_NMRO_PLZA%TYPE;
	V_ESTDO				  PLZAS.POL_ESTADO_PLZA%TYPE;
	V_PLZA_SMON     PLZAS.POL_POLIZA_SIMON%TYPE;
	V_VLDO					VARCHAR2(1);

BEGIN
	:GLOBAL.VLDO := 'N'; 
  
	 IF :TIPO_POLIZA = 'I' THEN
  	--V_PLZA_SMON
	  V_PLZA_SMON := SIM_PCK_CONSULTA_SINIESTRO.FUN_POLIZA_VIG_LIBERTADOR(IP_NUM_POL1 => :SNA.SNA_POLIZA_SIMON,
		                                                                    IP_FECSINI  => :DVA.DVA_FCHA_MRA);
	  
	  	BEGIN
		     SELECT FECHA_INICIO_VIGENCIA, FECHA_FINAL_VIGENCIA 
				   INTO :DVA.VIGENCIA_INICIAL, :DVA.FCHA_HSTA_ACTUAL
				   FROM POLIZAS_SIMON A
  				WHERE A.POLIZA_SIMON = V_PLZA_SMON
			      AND A.SECUENCIA = (SELECT MAX(B.SECUENCIA)
			                           FROM POLIZAS_SIMON B
			                          WHERE B.POLIZA_SIMON = A.POLIZA_SIMON);
		  EXCEPTION
		    WHEN NO_DATA_FOUND THEN
		      MOSTRAR_MENSAJE('No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal','E',TRUE);     
		  END; 
		  
	  	IF V_PLZA_SMON IS NOT NULL THEN
	  	:SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;	
	  	--Para pagar el primer mes
	  	 IF :DVA_FCHA_MRA > :DVA.VIGENCIA_INICIAL AND :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN	 
				:GLOBAL.VLDO 				  := 'S';
				GO_BLOCK('VSN');
				FIRST_RECORD;
		   	LOOP
		   		
					:VSN.VSN_PRDOS := 1;
					:SNA.SNA_POLIZA_SIMON := V_PLZA_SMON;																				
				  :DRV_FCHA_DSDE1       := :DVA_FCHA_MRA;
				  :DRV_FCHA_HSTA1       := ADD_MONTHS(:DVA_FCHA_MRA,1) - 1;
				  :VSN.DRV_DIAS1 			  := (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;
		      :VSN.DRV_FCHA_DSDE2   := NULL;
		      :VSN.DRV_FCHA_HSTA2   := NULL;
		      :VSN.DRV_DIAS2 		    := 0; 
					
				EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
					NEXT_RECORD;
		   	END LOOP;	
				GO_BLOCK('VSN');
				FIRST_RECORD;
	  	 END IF;	
	  	 
		 /* IF :DRV_FCHA_HSTA1 > :DVA.VIGENCIA_FINAL THEN	 
				GO_BLOCK('VSN');
				FIRST_RECORD;
		   	LOOP
					:VSN.VSN_PRDOS := 1;
				EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
					NEXT_RECORD;
		   	END LOOP;	

				:DRV_FCHA_DSDE1       := TRUNC(:DVA_FCHA_MRA, 'MM');
	
				IF TO_CHAR(:DVA_FCHA_MRA, 'DD') = '01' THEN			
					:DRV_FCHA_HSTA1       := TRUNC(LAST_DAY(:DVA_FCHA_MRA));
				ELSE			
					:DRV_FCHA_HSTA1       := :DVA_FCHA_MRA;
				END IF;	
				:GLOBAL.VLDO 				:= 'S';
			--	:VSN.DRV_DIAS1 			:= (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;
		  /*  :VSN.DRV_FCHA_DSDE2 := NULL;
		    :VSN.DRV_FCHA_HSTA2 := NULL;
		    :VSN.DRV_DIAS2 := 0; 
		  END IF;*/
		--	MOSTRAR_MENSAJE('La póliza está vigente hasta ' || :DVA.VIGENCIA_INICIAL,'E',FALSE);
		END IF;		
  END IF;
  
  --:VSN.VLDO := V_VLDO;
  
END;
