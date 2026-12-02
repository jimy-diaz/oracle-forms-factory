-- fuente: IRGSTROSNSTROS_CLEAN.fmt L188-L666 | KEY-COMMIT
DECLARE
  CURSOR C_DEUDA IS
	  SELECT *
      FROM VLRES_SNSTROS
     WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
       
                	    
R_DEUDA         	    C_DEUDA%ROWTYPE;
EXISTE_S              NUMBER;			
NUMERO		            NUMBER;
V_PERMITIDO	          VARCHAR2(1):= 'N';
ESTA                  VARCHAR2(1);
EXISTE                NUMBER;
EXISTE_CASO           NUMBER;
V_ID_RESPONSABLE      NUMBER;
V_TIPO_ID_RESPONSABLE VARCHAR2(4);
V_ALISTA              NUMBER;
VR_SINIESTRO          NUMBER;
VR_SEGURO             NUMBER;
VR_DIF_CANON          NUMBER;
VR_DIF_CUOTA          NUMBER;
FECHA                 DATE;
VR_SEGURO_ADMON       NUMBER;
VR_SINIADMON          NUMBER;
TIPO_SNSTRO           NUMBER;
VALOR_C               NUMBER;
V_TIPO                PLZAS.POL_TPOPLZA%TYPE;
SUCURSAL              PLZAS.POL_SUC_CDGO%TYPE;
INSERTA_CANON         VARCHAR2(1):='N';
INSERTA_CUOTA         VARCHAR2(1):='N';
V_FECHA               DATE;
l_obsr                VARCHAR2(4000);
EXISTE_SNSTRO         NUMBER;
V_FECHA_DESDE         DATE;
FCHA_VENC_LIM         DATE;
VMENSAJE							VARCHAR2(500);
V_DRV_VLOR_CNSTTDO NUMBER; --MABO
V_POL_FCHA_HSTA_ACTUAL	DATE;

BEGIN
	IF :SNA_POLIZA_SIMON IS NOT NULL THEN
	  BEGIN
      SELECT POL_FCHA_DSDE_INCIAL, POL_FCHA_HSTA_ACTUAL
        INTO V_FECHA, V_POL_FCHA_HSTA_ACTUAL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') != TO_CHAR(V_FECHA,'DD') THEN
      	MOSTRAR_MENSAJE('El día de la fecha mora es diferente al día de la fecha de vigencia de la póliza. '||V_FECHA||'  Verifique y cambie la fecha mora','E',TRUE);
        CLEAR_FORM(no_commit, full_rollback);
      END IF;
    EXCEPTION
  	  WHEN OTHERS THEN
  	    MOSTRAR_MENSAJE('Error en la consulta de la Póliza','E',TRUE);
    END;
  END IF;
    IF :TIPO_POLIZA = 'I' THEN
        IF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN
          MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);     
        END IF;
    END IF;	
  VERIFICAR_SIN_ANTERIOR(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA);
  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;

  IF (:ANT_FCHA_MRA != :DVA_FCHA_MRA) AND :GLOBAL.CAMBIO_FECHA = 'N' AND :ANT_FCHA_MRA IS NOT NULL THEN
    MOSTRAR_MENSAJE('Ha cambiado la fecha de mora. Por favor después de cambiar la fecha digite enter.','E',TRUE);
  ELSE
    IF :SNA.SNA_FCHA_AVSO != :DVA.DRV_FCHA_AVISO THEN
      MOSTRAR_MENSAJE('La fecha de aviso siniestro es diferente a la fecha de aviso','E',TRUE);
    ELSE
 	    post;
 	    
 	    -- mantis 68851 GGM. 19/10/2018 se valida que la fecha desde de la liquidacion y la fecha de mora sean iguales
 	    SELECT COUNT(8)
 	      INTO EXISTE_SNSTRO
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
         AND VSN_CNCPTO_VLOR = VPR_CDGO
         AND VPR_ESTDO_CNTA = 'S';
 	    IF NVL(EXISTE_SNSTRO,0) > 0 THEN 
 	    	IF :GLOBAL.VLDO = 'N' AND :TIPO_POLIZA = 'I' THEN
		      BEGIN
		        SELECT MIN(LQT_FCHA_DSDE)
		          INTO V_FECHA_DESDE
		          FROM LQDCNES_DTLLE
		         WHERE LQT_NMRO_SLCTUD = :DVA_NMRO_SLCTUD
		           AND LQT_FCHA_MRA = :DVA_FCHA_MRA;
		        IF V_FECHA_DESDE != :DVA_FCHA_MRA THEN
		      	  MOSTRAR_MENSAJE('La fecha desde de la liquidacion es : '||V_FECHA_DESDE||' y es diferente a la fecha de mora..Si cambió la fecha de mora dé enter para confirmarla','E',TRUE);
		        END IF; 
		      EXCEPTION
		      	WHEN NO_DATA_FOUND THEN
		      	  V_FECHA_DESDE := NULL;
		      END;
	      END IF;
    END IF; 	    
      -- Se valida que el valor del canon en el seguro y en indemnizaciones queden iguales
      BEGIN
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'01',VR_SEGURO,VR_SINIESTRO);
        VALIDA_SEGURO_INDEMNIZA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,'02',VR_SEGURO_ADMON,VR_SINIADMON);
                
        FECHA  := TO_DATE(TO_CHAR(:DVA_FCHA_MRA,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
             
        IF VR_SINIESTRO > 0 AND VR_SEGURO > 0 THEN        
          IF VR_SINIESTRO != VR_SEGURO THEN            
            VR_DIF_CANON  := VR_SEGURO - VR_SINIESTRO;

            BEGIN
     	        INSERT INTO AMNTOS_SNSTROS
                 VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'01',VR_DIF_CANON,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
                        'Se inserta este registro para que el valor indemnizado por canon quede igual al asegurado.'); 
              INSERTA_CANON := 'S';
            EXCEPTION
              WHEN OTHERS THEN
         	      MOSTRAR_MENSAJE('Error insertando el registro en amntos_snstros .'||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;  
          END IF;
        END IF;
   
        -- Se valida que el valor de la admon en el seguro y en indemnizaciones queden iguales
     
        IF VR_SINIADMON > 0 AND VR_SINIADMON != VR_SEGURO_ADMON THEN            
          VR_DIF_CUOTA  := VR_SEGURO_ADMON - VR_SINIADMON;
            
          BEGIN
     	      INSERT INTO AMNTOS_SNSTROS
               VALUES(:SNA_NMRO_SNSTRO,'12','01',FECHA,'02',VR_DIF_CUOTA,0,:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA,:PARAMETER.P_CODIGO_USUARIO,FECHA,
                      'Se inserta este registro para que el valor indemnizado de la cuota quede igual a la asegurada.'); 
               INSERTA_CUOTA := 'S';
          EXCEPTION
            WHEN OTHERS THEN
         	    MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
              CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
              PRESENTACION;
          END;  
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando los valores del seguro e indemnizaciones .'||sqlerrm,'E',FALSE);
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
      END;  
   
      /* el desarrollo se deshabilita a petición de Gloria Rodriguez. Hasta nueva orden o
         ajustes a la definición.Correo #27189136 del 1 de junio de 2006. SPPC.
    
      BEGIN
 	
 	      -- VERIFICA SI EL SUARIO TIENE DELEGACION PARA INGRESAR EL SINIESTRO POR EL VALOR 
 	      -- RECLAMADO
        VALIDAR_INGRESO_SINIESTRO(:SNA_NMRO_SNSTRO,USER,V_PERMITIDO);
        IF V_PERMITIDO = 'N' THEN
     	    MOSTRAR_MENSAJE('El siniestro ha quedado pendiente de autorización. El usuario no tiene la delegación para este valor de siniestro','E',FALSE);
     	    ENVIAR_CORREO_ELEC(:sna_nmro_snstro);
     	    :SNA_ESTDO_SNSTRO := '09';
     	    :SNA_ESTDO_PGO    := '02';
        END IF;     
      EXCEPTION
   	    WHEN OTHERS THEN
   	      MOSTRAR_MENSAJE(SQLERRM,'E',FALSE);
   	      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
      END;	   
      */
      --mostrar_mensaje('validar dva '||validar_dva,'e',false);
      
      IF VALIDAR_DVA = 'N' THEN
        VALIDAR_CUOTA;
        VALIDA_CNCPTO_SIN;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
          -- VERIFICA SI LA DEUDA FUE CREADA
          ---mostrar_mensaje('despues validar dva '||validar_dva,'e',false);
          IF VALIDAR_DEUDA = 'N' THEN
       	    BEGIN
              SELECT COUNT(9)
                INTO NUMERO
                FROM VLRES_DDAS
               WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                 AND VLD_FCHA_MRA    = :DVA_FCHA_MRA;
              IF NVL(NUMERO,0) = 0 THEN
                MOSTRAR_MENSAJE('No se creó la deuda del siniestro. Consulte al administrador del sistema. '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
              ELSE
              	-- PAGOS ANTICIPADOS
              	-- SE CREO LA TABLA DE SNSTROS_NUEVOS PARA EL MANEJO DE TELEGRAMAS Y CARTAS GGM. 03/08/2012
              	BEGIN
          	      INSERT INTO SNSTROS_NUEVOS
          	        VALUES(:SNA_FCHA_PGO,:SNA_NMRO_PLZA,:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO,:SNA_NMRO_SNSTRO,:SNA_RAM_CDGO,'01','S',:PARAMETER.P_CODIGO_USUARIO, SYSDATE);
          	        --COMMIT;  JRIO 26/06/2019
              	EXCEPTION 
              	 WHEN DUP_VAL_ON_INDEX THEN
              	   NULL;	
                 WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error insertando en snstros nuevos.'||sqlerrm,'E',FALSE);
                   CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                   PRESENTACION;
              	END;
              	
              	-- JRIO INICIO
                /* PROYECTO LIMITES DE COBERTURA E INDEMNIZACION 11/12/2017 JRIO */
                	  --validar los meses del limite
                	   BEGIN
                  	   SELECT TRUNC(ADD_MONTHS(FECHA_INGRESO_SEG(HL.HST_SOLICITUD,HL.HST_NMRO_PLZA,'00','12','01'),
                  	          HL.HST_LIMITE_MESES)) FCHA_VENC
									       INTO FCHA_VENC_LIM
									       FROM HIST_LIMITES_COB_INDEM HL
									      WHERE HL.HST_TIPO_LIMITE = 'C'
									       AND HL.HST_FCHA_ACT = (SELECT MAX(HL1.HST_FCHA_ACT)
									                              FROM HIST_LIMITES_COB_INDEM HL1
									                              WHERE HL1.HST_TIPO_LIMITE = 'C'
									                                AND NVL(HL1.HST_LIMITE_MESES,0) <> 0
									                                AND HL1.HST_SOLICITUD = HL.HST_SOLICITUD
									                                AND HL1.HST_NMRO_PLZA = HL.HST_NMRO_PLZA
									                                AND HL1.HST_SOLICITUD = :DVA_NMRO_SLCTUD);
                	   EXCEPTION WHEN OTHERS THEN
                	   	  FCHA_VENC_LIM := NULL;
                	   END;
                	   IF TRUNC(FCHA_VENC_LIM) <= TRUNC(:DVA_FCHA_MRA) THEN
                	   	MOSTRAR_MENSAJE('El siniestro quedara Objetado por Cobertura de Indemnización..  '||FCHA_VENC_LIM,'I',FALSE);
                  	  -- llamar paquete pkg_objetar_subsanar.prc_objetar.
                	   	PKG_OBJETAR_SUBSANAR.PRC_OBJETAR(
                	   	                     :DVA_NMRO_SLCTUD,
										                       :SNA_NMRO_SNSTRO,
										                       :DVA_FCHA_MRA,
										                       '01',
										                       '12',
										                       :SNA.SNA_ESTDO_SNSTRO,
										                       0, --DEDUCCION
										                       '03',
										                       'S',
										                       VMENSAJE);
                	   IF VMENSAJE IS NOT NULL THEN
                	   	  MOSTRAR_MENSAJE('Error al Objetar el Siniestro. '||sqlerrm,'E',FALSE);
                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                        PRESENTACION;
                	   END IF;
                	 END IF;
                --- JRIO FIN 	

              
                -- SE SUMA A LA DEUDA EL VALOR DE LA DIFERENCIA SI LA HUBO CUANDO ES FRACCIONADO, PORQUE ESTABA QUEDANDO LOS DOS MESES CON EL PRIMER VALOR  
            	  IF INSERTA_CANON = 'S' THEN
                  BEGIN
            	      UPDATE VLRES_DDAS
            	         SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CANON * :VSN_PRDOS)
            	       WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
            	         AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
            	         AND VLD_CNCPTO_VLOR = '01';
            	    EXCEPTION
                    WHEN OTHERS THEN
         	            MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
            	    END;   
            	  END IF;
              
                IF INSERTA_CUOTA = 'S' THEN
                  BEGIN
            	      UPDATE VLRES_DDAS
            	         SET VLD_VLOR_CNSTTDO = VLD_VLOR_CNSTTDO + (VR_DIF_CUOTA * :VSN_PRDOS)
            	       WHERE VLD_NMRO_SLCTUD = :SNA_NMRO_ITEM
            	         AND VLD_FCHA_MRA = :SNA_FCHA_SNSTRO
            	         AND VLD_CNCPTO_VLOR = '02';
            	    EXCEPTION
                    WHEN OTHERS THEN
         	            MOSTRAR_MENSAJE('Error actualizando la deuda .'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;                    	           
                END IF;
            	
              --  COMMIT;
                -- Se incluye esta actualización para que actualice el responsable del caso en ubicación G.G.M. 23/06/2011
                -- Porque si se deja en el paquete de ubicación exige un rollback requerido
            
                BEGIN
                  SELECT SNA_NMROID_CBRDOR,SNA_TPOID_CBRDOR, NUMERO_ALISTAMIENTO
                    INTO V_ID_RESPONSABLE, V_TIPO_ID_RESPONSABLE, V_ALISTA
                    FROM AVSOS_SNSTROS, OBLIGACIONES_ALISTAMIENTO OA, DEUDAS_CLIENTES DE
                   WHERE SNA_NMRO_ITEM   = :DVA_NMRO_SLCTUD 
                     AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA
                     AND DE.NUMERO_OBLIGACION = SNA_NMRO_ITEM
                     AND DE.FECHA_INICIO_SINIESTRO = SNA_FCHA_SNSTRO
                     AND DE.SECUENCIA_DEUDA = OA.SECUENCIA_DEUDA;
                EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                    MOSTRAR_MENSAJE('No existe el siniestro ','E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error Trayendo los datos del cobrador en SAI.'||sqlerrm,'E',FALSE);
                    CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                    PRESENTACION;
                END;
            
                BEGIN
          	      UPDATE CARPETA_UBICACION
          	         SET TIPO_ID_RESPONSABLE = V_TIPO_ID_RESPONSABLE,
                         ID_RESPONSABLE = V_ID_RESPONSABLE,
                         USUARIO_MODIFICACION = :PARAMETER.P_CODIGO_USUARIO,
                         FECHA_MODIFICACION	= SYSDATE
                   WHERE NUMERO_ALISTAMIENTO = V_ALISTA;
                  --COMMIT; JRIO 26/06/2019
                  IF :V_ERROR = 'N' THEN
                    mostrar_mensaje('INFORMACION ACTUALIZADA','I',FALSE);
                  END IF;
                EXCEPTION 
                 WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error actualizando la ubicación del siniestro.'||sqlerrm,'E',FALSE);
                   CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                   PRESENTACION;
                END;
                
                -- Mantis # 11626 donde no genero los registros en vlres_ddas GGM. 26/11/2012
                -- MANTIS 55286 GGM 13/06/2017 SI NO INSERTA LOS CONCEPTOS SE VALIDA Y SE INSERTAN
                OPEN C_DEUDA;
                LOOP
                	FETCH C_DEUDA INTO R_DEUDA;
                	IF C_DEUDA%NOTFOUND THEN
                		EXIT;
                	END IF;
                 	
                  SELECT COUNT(9)
                    INTO NUMERO
                    FROM VLRES_DDAS
                   WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
                     AND VLD_FCHA_MRA    = :DVA_FCHA_MRA
                     AND VLD_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
                  IF NVL(NUMERO,0) = 0 THEN
                  	SELECT COUNT(8)
                  	  INTO EXISTE_S
                  	  FROM VLRES_PRDCTO
                  	 WHERE VPR_CDGO = R_DEUDA.VSN_CNCPTO_VLOR
                  	   AND VPR_ESTDO_CNTA = 'S';
                  	   
                  	IF NVL(EXISTE_S,0) > 0 THEN 
                  		BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_CNSTTDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
	                	  EXCEPTION
	                		  WHEN OTHERS THEN
	                        MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	                        PRESENTACION;
	                    END;
                  	ELSE
	                	  BEGIN
	                	    INSERT INTO VLRES_DDAS
	                	      SELECT :DVA_NMRO_SLCTUD,
	                	             :DVA_FCHA_MRA,
	                	             VSN_RAM_CDGO,
	                	             VSN_CNCPTO_VLOR,
	                	             VSN_NMRO_SNSTRO,
	                	             VSN_CDGO_AMPRO,
	                	             0,
	                	             VSN_VLOR_AVSDO,
	                	             0,
	                	             VSN_USRIO,
	                	             VSN_FCHA_MDFCCION,
	                	             'G',2
	                	        FROM VLRES_SNSTROS
	                	       WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
	                	         AND VSN_CNCPTO_VLOR = R_DEUDA.VSN_CNCPTO_VLOR;
	                	    --COMMIT;  JRIO 26/06/2019
	                	  EXCEPTION
	                		  WHEN OTHERS THEN
	                        MOSTRAR_MENSAJE('Error insertando en vlres_ddas.   '||R_DEUDA.VSN_CNCPTO_VLOR||' '||sqlerrm,'E',FALSE);
	                        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
	                        PRESENTACION;
	                	  END;
	                	END IF;
                  END IF;
                END LOOP;
                CLOSE C_DEUDA;
                                
                SELECT COUNT(8)
                  INTO TIPO_SNSTRO
                  FROM VLRES_SNSTROS
                 WHERE VSN_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
                   AND VSN_CNCPTO_VLOR = '01';
                IF NVL(TIPO_SNSTRO,0) = 0 THEN
                	BEGIN
                	  UPDATE SNSTROS_NUEVOS
                	     SET SNV_TIPO_SNSTRO = 'R'
                	   WHERE SNV_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
                	  --COMMIT;  JRIO 26/06/2019
                  EXCEPTION 
                    WHEN OTHERS THEN
                      MOSTRAR_MENSAJE('Error actualizando el tipo de siniestro.'||sqlerrm,'E',FALSE);
                      CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                      PRESENTACION;
                  END;
               END IF;

              END IF;    
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('error consultando valores deudas de la solicitud '||sqlerrm,'E',FALSE);
                CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
                PRESENTACION;
            END;
          ELSE
            MOSTRAR_MENSAJE('Error creando deuda.'||SQLERRM,'E',FALSE);
            CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
            PRESENTACION;
          END IF;
        ELSE
          MOSTRAR_MENSAJE ('La Deuda no se Genero, Intente Salvar Nuevamente','E',FALSE); 
          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
          PRESENTACION;
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Error creando el aviso del siniestro.'||SQLERRM,'E',FALSE);
        CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
        PRESENTACION;
      END IF;
    END IF;
  END IF;
  --MABO RESERVAS INICIO
    GO_BLOCK('VSN');
    FIRST_RECORD;  
    BEGIN
    	SELECT POL_TPOPLZA
    	  INTO V_TIPO
    	  FROM PLZAS
    	 WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
      IF V_TIPO = 'C' THEN
		    LOOP
		      IF :VSN.VSN_CNCPTO_VLOR IN('01','02') THEN	
			      V_DRV_VLOR_CNSTTDO := nvl(V_DRV_VLOR_CNSTTDO,0) + :VSN.DRV_ASGRDO;
			    END IF;
			    EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
		      NEXT_RECORD;
		    END LOOP;
		    IF NVL(V_DRV_VLOR_CNSTTDO,0 ) <> 0 THEN
		       pkg_cntrol_reserva.prc_ingreso_reserva(:SNA.SNA_NMRO_SNSTRO,
		                          :SNA.SNA_RAM_CDGO,V_DRV_VLOR_CNSTTDO,VMENSAJE);
		                          --commit;
		       IF VMENSAJE IS NOT NULL THEN --  JRIO 26/06/2019 Manejo de Errores
		    	 	  MOSTRAR_MENSAJE('Error al Ingresar Reserva del Siniestro. '||VMENSAJE||' No se Crea Siniestro.','E',FALSE);
		          CLEAR_FORM(NO_COMMIT,FULL_ROLLBACK);
		          PRESENTACION;
		    	 END IF;
		
		    END IF;
	    END IF;
    END; 
     --MABO RESERVAS FINAL
  
  COMMIT;
  
  GO_BLOCK('DVA');
  GO_ITEM('DVA_NMRO_SLCTUD');
  
  
END;
