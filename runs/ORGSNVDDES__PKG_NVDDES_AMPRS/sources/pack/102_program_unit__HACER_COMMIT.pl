-- fuente: ORGSNVDDES_CLEAN.fmt L11121-L11540 | HACER_COMMIT
PROCEDURE hacer_commit IS
  
  N              NUMBER;
  ESTA           VARCHAR2(1);
  MENSAJE        VARCHAR2(1000);   ---Dap 08/06/2009 se amplia para evitar el error.
  TIPO_RES       NUMBER;
  V_DIRECCION	   DIRECCIONES.DI_DIRECCION%TYPE;
  Si_Convenios   Number := 0;
	V_VALTPINM     NUMBER;
	EXISTE         NUMBER;
	 V_RETIRO_AUTOMATICO  VARCHAR2(1);
  
BEGIN

   BEGIN
	-- MANTIS 70747 GGM SE CAMBIA LA CONSULTA DE LOS TIPOS DE INUEBLE POR DESTINO POR UNA VISTA QUE SE GENERO PARA ANALISIS  14/12/2018
		/*	SELECT COUNT(9)
			  INTO V_VALTPINM
			FROM CG_REF_CODES
		   WHERE RV_DOMAIN = 'TIPO_INMUEBLE'
		   AND NVL(RV_TYPE,0) = DECODE(:SES_DSTNO_INMBLE,'V','CG',NVL(RV_TYPE,0))
		   AND RV_HIGH_VALUE = :SES_DSTNO_INMBLE
		   AND RV_LOW_VALUE = :SES_TPO_INMBLE;*/
     
     	SELECT COUNT(9)
		    INTO V_VALTPINM
        FROM V_TIPO_INMUEBLE
       WHERE VALOR = :SES_DSTNO_INMBLE;
					
		   IF V_VALTPINM = 0 THEN
		   	  MOSTRAR_MENSAJE('Error: El Tipo de Inmueble No Pertenece al Destino del Inmueble.','E',TRUE);	
		   END IF;
		END;
		
		IF :AMP.APR_CDGO_AMPRO = '11' AND :SES.SES_DSTNO_INMBLE = 'C'  
			      AND NVL(:SES.DI_AREA,0) = 0 AND NVL(:DRC.DI_AREA,0) = 0 
			      AND NVL(:DRC2.DI_AREA,0) = 0 AND :NOVEDADES <> '02' THEN
			  MOSTRAR_MENSAJE('Error: El Ingreso de este Amparo debe contener un Metraje.','E',TRUE);
		END IF;	

     Select Count (1)
      Into Si_Convenios
      From Cnv_Radicaciones R, Cnv_Convenio_Particular Cp
     Where R.Solicitud        = :Slc.Solicitud
       And R.Codigo_Convenio  = Cp.Codigo_Convenio
       And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
       And Cp.Estado   = 'V';
  	 
  	 
  	If Si_Convenios >= 1 And :Amp.APR_CDGO_AMPRO = '08' And :Control.Novedades = '04'
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio y No Puede Realizar Aumentos de Amparo Integral.', 'E', TRUE);
    End If; 	
	
	
  	If Si_Convenios >= 1 And :Control.Novedades = '06'
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio.  La Cesión a una Nueva Póliza no tomará las Tasas del Convenio.', 'I', FALSE);
    End If; 	
	
	
  IF :ESTADO_POLIZA = 'V' THEN
/*VERIFICAR SI EL ARRENDATARIO ES CLIENTE RESTRINGIDO */
  
 BEGIN
   ESTA:='0';
   MENSAJE := NULL;
   IF :NOVEDADES != :GLOBAL.NOVEDAD_RETIRO THEN
      PK_TERCEROS.CLIENTE_RESTRINGIDO(:SES.TIPO_IDEN,:SES.NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,:NOVEDADES,'S');
   
     -- mabo 20/02/2019 se coloca en comentarios
              -- inicio
              /*IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF; */
              -- final
              -- MABO COI 15006 inicio 20/02/2019   
              -- Se adicionan lineas   
              IF ESTA = '1' THEN
   	             MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
   	          ELSIF ESTA = '2' THEN
    	           MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
   	          END IF;
              -- MABO COI 15006 fin
   END IF;
 EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
 END;  	
--break;
    
/*    MOSTRAR_MENSAJE('NOV: '||:NOVEDADES||
                    ' CDGO AMP: '||:AMP.APR_CDGO_AMPRO||
                    ' LIMITACION: '||:AMP.APR_LMTCION_TPO
                    ,'I',FALSE);*/

    IF :NOVEDADES = :GLOBAL.NOVEDAD_INGRESO THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          IF :REN_FCHA_NVDAD IS NOT NULL AND
             :POLIZA_RETIRO = :SES_NMRO_PLZA AND
             TO_CHAR(:PERIODO_RETIRO, 'MMYYYY') = :GLOBAL.PERIODO THEN
            MOSTRAR_MENSAJE('Esta ingresando de nuevo una solicitud ya retirada. Borre la novedad de retiro y proceda a ingresarla al seguro','E',TRUE);
          ELSIF :REN_FCHA_NVDAD IS NOT NULL THEN
            SET_ALERT_PROPERTY('MSG_PREGUNTA',
                               ALERT_MESSAGE_TEXT,
                               'Está intentando ingresar una solicitud ya retirada.' ||
                               ' Desea Continuar ?');
            N := SHOW_ALERT('MSG_PREGUNTA');
            IF N = ALERT_BUTTON1 THEN
            	-- verificar fecha de novedad mantis 55289 GGM. 13/06/2017 CUANDO INGRESAN CUOTA DE ADMON
                PRC_VALIDA_FECHA; 
                INGRESO_SEGURO;
            END IF;
          ELSE
            	-- verificar fecha de novedad mantis 55289 GGM. 13/06/2017 CUANDO INGRESAN CUOTA DE ADMON
              PRC_VALIDA_FECHA;
              INGRESO_SEGURO;
          END IF;
        ELSE
          MOSTRAR_MENSAJE('El ingreso al seguro debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_RETIRO THEN
    -- Se quita esta validación ya se solo se deben mirar los que entan siniestrados y 
    -- queda pendiente verificar si se presenta de nuevo el caso para hacer el ajuste en la función.
      IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        BEGIN
          /*IF PERTENECE_SEGUNDA_FECHA(:SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     :PARAMETER.P_CODIGO_RAMO) = 'N' THEN*/
            RETIRO_SEGURO;
            -- mantis 66956  29/08/2018 GGM. se valida si retiro todos los amparos si se retira el amparo básico.
            SELECT COUNT(8)
              INTO EXISTE
              FROM RSGOS_VGNTES
             WHERE RVI_NMRO_ITEM = :SOLICITUD
               AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES_AMPRO
                               WHERE RVA_NMRO_ITEM = RVI_NMRO_ITEM
                                 AND RVA_CDGO_AMPRO = '01');                                
            IF NVL(EXISTE,0) > 0 THEN
              VALIDA_RETIRO;
            END IF;
         /* ELSE
            MOSTRAR_MENSAJE('La póliza a la cual pertenece la solicitud está parametrizada para la segunda fecha de pago. No puede realizar el retiro hasta tanto no se haya generado el cierre de indemnizaciones de la segunda fecha de pago','E',TRUE);
          END IF;*/
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE(SQLERRM, 'E', TRUE);
        END;
      ELSE
        MOSTRAR_MENSAJE('El retiro del seguro debe hacerse desde el módulo de Operación.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_AUMENTO THEN
    	
    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;
    	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
      	 --DAP. 11/06/2009  se debe incluir la validacion para el valor del aumento. Esta dejando bajar a 0.
      	IF :RAV.NUEVO_VALOR = 0 AND :rav.rvl_cncpto_vlor <> '02' THEN 
      	   MOSTRAR_MENSAJE('No puede hacer Aumento Bajando el valor asegurado a 0.','E',TRUE);	
      	   RETURN;
       	END IF;
      	---Hasta Aqui DAP- 11/06/2009.
        IF :RAV.RVL_VLOR != 0 or
           (:RAV.RVL_VLOR = 0 and :rav.rvl_cncpto_vlor = '02') THEN
          AUMENTO_SEGURO;
        ELSE
        	MOSTRAR_MENSAJE('La solicitud no se encuentra asegurada11. No puede hacer Aumento de Valor Asegurado.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_CAMBIO THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          SHOW_WINDOW('PAGE_2');
          SHOW_VIEW('CG$PAGE_2');
          :DRC.DIV_PLTCA_INMBLE := :SES.DIV_PLTCA;
          :DRC.NOMBRE_CIUDAD := :SES.NOM_CDAD;
          :DRC.DIRECCION := :SES.SES_DRCCION;
          :DRC.ESTRATO_INMBLE := :SES.ESTRTO;
          :DRC.DI_AREA := :SES.DI_AREA;
          GO_ITEM('DRC.DIV_PLTCA_INMBLE');
        ELSE
          MOSTRAR_MENSAJE('El cambio de Inmueble debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
      ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_DEVOLUCION THEN
      	
 	    /*	IF :AMP.APR_LMTCION_TPO = 'S' THEN
      		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
      	END IF;*/

        IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
          SHOW_WINDOW('PAGE_5');
          SHOW_VIEW('CG$PAGE_5');
          GO_ITEM('DEV.DEVOLUCION');
        ELSE
          MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
        END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_CESION THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        	
        	-- inicia cambio 
        	
          SHOW_WINDOW('PAGE_4');
          SHOW_VIEW('CG$PAGE_4');
          :ANT_AGENCIA      := :SES_NMRO_PLZA;
          :DSP_AGNCIA_ANT   := :NOMBRE_POLIZA;
          :NUEVA_AGENCIA    := NULL;
          :DSP_AGNCIA_NUEVA := NULL;
          GO_ITEM('POL.NUEVA_AGENCIA');
        ELSE
          MOSTRAR_MENSAJE('La cesión de Contratos debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_REINGRESO THEN
    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;

      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        BEGIN
        	/*
        	
        	Se debe verificar que el reingreso no sea mayor de un año después del retiro del seguro.
        	F Rey R.  Enero 8 /2015.        	
        	
        	  */
        	  
        	  If VALIDA_ESTUVO_ASEGURADA = 0 and :AMP.APR_CDGO_AMPRO = '13' then
        	  	 Mostrar_Mensaje ('La solicitud no estuvo asegurada por este amparo.','E',TRUE);
        	  end if;	
        	   	
        	   If Reingreso_Menor_Doce_Meses (:AMP.APR_CDGO_AMPRO) = 1
        	   	  Then
        	   	   -- VERIFICA SI SE RETIRO AUTOMATICAMENTE POR CUMPLIR LIMITE DE COBERTURA. POR REGLA DE NEGOCIO NO SE PUEDE REINGRESAR.
        	   	    -- SPPC. 23/09/2021
        	        BEGIN
                     SELECT 'S'
                       INTO V_RETIRO_AUTOMATICO
                       FROM RETIROS_SEGURO_COBERTURA
                      WHERE SOLICITUD =  :SOLICITUD	;
                      
                      
                      MOSTRAR_MENSAJE('No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura','E',TRUE);
        	        EXCEPTION
        	        	 WHEN NO_DATA_FOUND THEN
        	        Begin
        	        				MOSTRAR_MENSAJE('ENTRA INVOKE PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO','E',FALSE);	
							             PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO(:AMP.APR_CDGO_AMPRO,:SOLICITUD,:SES_NMRO_PLZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,
							          																					 :PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL,:SES.SES_DSTNO_INMBLE, :DIV_PLTCA,
							          																					 :GLOBAL.NOVEDAD_REINGRESO,:PARAMETER.P_CODIGO_MODULO,:PARAMETER.P_CODIGO_USUARIO,:GLOBAL.PERIODO);
							               BEGIN 
			                         PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_REINGRESO);
			                         COMMIT;
							                 GO_BLOCK('AMP');
							                 GO_RECORD('1');
							                 GO_BLOCK('SLC');
							                 DO_KEY('NEXT_ITEM');
							                 GO_BLOCK('SLC');          																					 
							          	     mostrar_mensaje('Reingreso al seguro realizado.','I',false);
							          	   EXCEPTION
			                	       WHEN OTHERS THEN
			                  	       mostrar_mensaje('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
			                       END; 
							        	EXCEPTION
							        		WHEN OTHERS THEN
							        		  MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
							        	END;
							      WHEN OTHERS THEN
							           MOSTRAR_MENSAJE('No se puede realizar el reingreso al seguro, la solicitud fue retirada automáticamente por cumplir límite de cobertura','E',TRUE);
							    END;
        	   Else 
                Mostrar_Mensaje ('El Reingreso No Puede Ser Después de más de Un Año del Retiro.','E',TRUE);        	   	
        	   End If;
        END;   
        ELSE
          MOSTRAR_MENSAJE('El reingreso al seguro debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
    ELSIF :NOVEDADES = :GLOBAL.NOVEDAD_MODIFICACION THEN

      	IF :AMP.APR_LMTCION_TPO = 'S' THEN
      		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
      	END IF;
      	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :RAV.RVL_VLOR != 0 THEN
          IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          	 :DRC2.DIV_POLITICA := :SES.DIV_PLTCA;
          	 :DRC2.NOM_CIUDAD   := :SES.NOM_CDAD;
          	 :DRC2.DIRECCION    := :SES.SES_DRCCION;
          	 :DRC2.ESTRATO      := :SES.ESTRTO;
          	 :DRC2.DI_AREA      := :SES.DI_AREA;
          	 SHOW_WINDOW('PAGE_2');
             SHOW_VIEW('CG$PAGE_6');
             GO_ITEM('DRC2.DIV_POLITICA');
          ELSE
            MOSTRAR_MENSAJE('La Modificación de Datos debe hacerse desde el módulo de Operación.','E',TRUE);
          END IF;
        ELSE
          MOSTRAR_MENSAJE('La solicitud no se encuentra asegurada. No puede hacer modifcación de datos del seguro.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSIF :NOVEDADES = 10 THEN
      	
     	IF :AMP.APR_LMTCION_TPO = 'S' THEN
     		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;
   	
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        SHOW_WINDOW('PAGE_4');
        SHOW_VIEW('CG$PAGE_7');
        GO_ITEM('DEVO.AGENCIA');
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    
	    ELSIF :NOVEDADES = 15 THEN
	      	
	    	IF :AMP.APR_LMTCION_TPO = 'S' THEN
	    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
	    	END IF;
	
	      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
	        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
	          RETIRO_SEGURO_CUOTA;
	        ELSE
	          MOSTRAR_MENSAJE('El retiro del seguro de la cuota debe hacerse desde el módulo de Operación.','E',TRUE);
	        END IF;
	      ELSE
	        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
	      END IF;
    ELSIF :NOVEDADES = 17 THEN
     	IF :AMP.APR_LMTCION_TPO = 'S' THEN
    		MOSTRAR_MENSAJE('Este tipo de novedad no está permitido para el amparo .','E',TRUE);
    	END IF;

      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
        	 	 begin
          	 	   select di_direccion 
          	 	     into V_DIRECCION
 	 	               from direcciones
 	 	              where di_solicitud = :ses_nmro
 	 	                and di_tpo_drccion = 'R';
 	 	           mostrar_mensaje('La dirección de riesgo existe. Si requiere actualizarla ingrese por la novedad de modificación de datos.','E',FALSE);
 	           exception when no_data_found then 
                 SHOW_WINDOW('PAGE_8');
                 SHOW_VIEW('CG$PAGE_8');
                 GO_ITEM('DIR.DI_DIVPOL_CODIGO');
                 IF :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL THEN
      	           COMMIT;
      	           MOSTRAR_MENSAJE('El ingreso de la dirección fue realizada.','E',false);
                 ELSE
                   GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
                 END IF;
             end;

        ELSE
          MOSTRAR_MENSAJE('El ingreso de la dirección de riesgo debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSE
      MOSTRAR_MENSAJE('No ha escogido el tipo de novedad que desea realizar. ','E',TRUE);
    END IF;
  ELSE
    IF :NOVEDADES = :GLOBAL.NOVEDAD_CESION THEN
      IF :AMP.APR_CDGO_AMPRO NOT IN ('02', '03') THEN
        IF :PARAMETER.P_CODIGO_MODULO = '2' THEN
          SHOW_WINDOW('PAGE_4');
          SHOW_VIEW('CG$PAGE_4');
          :ANT_AGENCIA      := :SES_NMRO_PLZA;
          :DSP_AGNCIA_ANT   := :NOMBRE_POLIZA;
          :NUEVA_AGENCIA    := NULL;
          :DSP_AGNCIA_NUEVA := NULL;
          GO_ITEM('POL.NUEVA_AGENCIA');
        ELSE
          MOSTRAR_MENSAJE('La cesión de Contratos debe hacerse desde el módulo de Operación.','E',TRUE);
        END IF;
      ELSE
        MOSTRAR_MENSAJE('Opción no habilitada. Contactar para definición a Gerencia Técnica.','E',TRUE);
      END IF;
    ELSE
      MOSTRAR_MENSAJE('La póliza de la solicitud no está vigente, no se permite hacer ninguna novedad','E',TRUE);
    END IF;
  END IF;
  :GLOBAL.SOLICITUD := NULL;
  :GLOBAL.NOVEDAD_INGRESO      := '01';
  :GLOBAL.NOVEDAD_RETIRO       := '02';
  :GLOBAL.NOVEDAD_AUMENTO      := '04';
  :GLOBAL.NOVEDAD_REINGRESO    := '05';
  :GLOBAL.NOVEDAD_DEVOLUCION   := '09';
  :GLOBAL.NOVEDAD_CAMBIO       := '07';
  :GLOBAL.NOVEDAD_MODIFICACION := '03';
  :GLOBAL.NOVEDAD_CESION       := '06';
END;
