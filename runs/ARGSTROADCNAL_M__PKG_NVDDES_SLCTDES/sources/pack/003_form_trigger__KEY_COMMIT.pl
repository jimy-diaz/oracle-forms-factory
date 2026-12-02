-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L361-L829 | KEY-COMMIT
DECLARE
  Mensaje   VARCHAR2(450);
  Descuento NUMBER;
  Estudio   NUMBER;
  Numero    NUMBER;
  POL_M     VARCHAR2(1);
  RESUL     BOOLEAN;
  DEF_WHERE VARCHAR2(50);
  FECHA     DATE;
  EXISTE    NUMBER;
  NO_CONEXION Exception;
  PRAGMA Exception_init(NO_CONEXION, -3114);
  RECIBO      NUMBER(15);
  RECIBO_DET  NUMBER(15);
  RECIBO_CONC NUMBER(15);
  V_SOLICITUD NUMBER;
  EXISTE_FCTRA NUMBER;
  existe_recibo NUMBER;
  V_MENSUAL VARCHAR2(1);
   
BEGIN
BREAK;
--MOSTRAR_MENSAJE('ENTRO A COMMIT Y VALOR DE LA LIQUIDACION ES: '||:VALOR_LIQUIDACION,'I',FALSE);

   -- ACTUALIZACION CORREO ELECTRONICO FACT ELECT ENTREGABLE 40419 23/11/2020 JRIO
   --MOSTRAR_MENSAJE('ENTRA COMMIT '||:ARR.EMAIL||' | '||NVL(:ARR.EMAIL_ARRA,'0'),'I',FALSE);
   --se pasa de aquí al post insert del bloque de arrendatarios porque sólo actualizaría el correo del primer arrendatario.
   -- SPPC. 08/02/2021.
   /*IF :ARR.EMAIL <> NVL(:ARR.EMAIL_ARRA,'0') THEN
       DECLARE
        
         T_MODLOC       PKG_API1.T_MODIFICA_MEDIO;
         R_TERCEROS     PKG_API.T_GENERICO_TERCEROS;
         T_MEDIOS       PKG_API1.T_CREA_MEDIOS_COMUNICACION;
         
       BEGIN
         T_MODLOC.P_NUMERO_DOCUMENTO        := :ARR.ARR_NMRO_IDNTFCCION;
         T_MODLOC.P_TIPO_DOCUMENTO          := :ARR.ARR_TPO_IDNTFCCION;
         T_MODLOC.P_DESC_MEDIO_COMUNICACION := :ARR.EMAIL;
         T_MODLOC.P_TIPO_MEDIO              := 6;
         T_MODLOC.P_USUARIO_MODIFICACION    := :PARAMETER.P_CODIGO_USUARIO;
          
         PKG_API1.PRC_MODIFICA_MEDIO(T_MODLOC);
           
          R_TERCEROS.P_NUMERO_DOCUMENTO := :ARR.ARR_NMRO_IDNTFCCION;
          R_TERCEROS.P_TIPO_DOCUMENTO   := :ARR.ARR_TPO_IDNTFCCION;
  
         PKG_API.PRC_GENERICO_TERCEROS(R_TERCEROS);
      
				 --MOSTRAR_MENSAJE('ANTES GRABAR CORREO '||R_TERCEROS.P_EMAIL||' | '||R_TERCEROS.P_SECUENCIA_TERCERO,'I',FALSE);
				 --SE DEBE GRABAR EL CORREO SI VIENE NULO QUIERE DECIR QUE NO EXISTE.
				 IF R_TERCEROS.P_EMAIL IS NULL THEN
	          T_MEDIOS.P_SECUENCIA_TERCERO  := R_TERCEROS.P_SECUENCIA_TERCERO;
			   	  T_MEDIOS.P_NUMERO_DOCUMENTO   := R_TERCEROS.P_NUMERO_DOCUMENTO;
					  T_MEDIOS.P_TIPO_DOCUMENTO     := R_TERCEROS.P_TIPO_DOCUMENTO;
					  T_MEDIOS.P_TIPMEDCOM_CODIGO   := 6;
				    T_MEDIOS.P_JUR_SECUENCIA      := R_TERCEROS.P_SECUENCIA_TERCERO;
					  T_MEDIOS.P_USUARIO_CREACION   := :PARAMETER.P_CODIGO_USUARIO;
					  T_MEDIOS.P_MARCA_ACTIVO       := 'A';
					  T_MEDIOS.P_DESCRIPCION        := :ARR.EMAIL;

	          PKG_API1.PRC_CREA_MEDIOS(T_MEDIOS);
				   
				   IF t_medios.p_sqlerr <> 0 THEN
				 	    MOSTRAR_MENSAJE('HUBO PROBLEMAS GRABANDO EL CORREO '||t_medios.p_sqlerrm,'E',TRUE);
				 	    RETURN;
				   END IF;
				 END IF;
       EXCEPTION WHEN OTHERS THEN 
	        MOSTRAR_MENSAJE('HUBO PROBLEMAS GRABANDO EL CORREO EN JURIDICOS '||t_medios.p_sqlerrm,'E',TRUE);
	        RETURN;
       END;
        
    END IF;*/
    
  IF :TMP_TPO_SLCTUD NOT IN ('CTI', 'CDT') THEN
    BEGIN
      /*Valida la conneccion con tronador*/
      SALIDA;
      SELECT 'X' INTO Mensaje FROM DUAL;
      Mensaje := null;
      BEGIN
        VERRECBAN;
        GO_ITEM('SES.SES_NMRO');
      
        SELECT NVL(DECODE(:TIPO, 'DES', :SES.TMP_VLOR_DESCTO, 0), 0)
          INTO Descuento
          FROM DUAL;
      
        Estudio := NVL(:TMP_VLR_ESTDIOS, 0);
      
      EXCEPTION
        WHEN others THEN
          MOSTRAR_MENSAJE(Mensaje || SQLERRM, 'I', TRUE);
      END;
      
      IF :REA_PUNTO_ATENCION IS NULL THEN
        MOSTRAR_MENSAJE('debe digitar el punto de atención.','E',TRUE); 
      END IF;
    
      BEGIN
        IF :ESTADO IN ('V', 'R', 'T') THEN
          IF NVL(:TMP_TPO_SLCTUD, '999') NOT IN ('GP', 'MV', 'IC', 'GL') THEN
            IF :TMP_TPO_SLCTUD = 'RI' THEN
             -- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
             -- POST;
             commit;
              CAMBIO_INQUILINO;             
              PRC_EXISTE_DRCCION; 
                
              --mostrar_mensaje(' termina bien '||:GLOBAL.TERMINA_BIEN ,'I',false);    
              IF :GLOBAL.TERMINA_BIEN = 'N' OR
                 :GLOBAL.NO_HACER_COMMIT = 'N' THEN
                DO_KEY('EXIT');
              END IF;
              /* EJECUTA LA CONSULTA CON LOS NUEVOS CAMBIOS*/
              COMMIT;
              GO_BLOCK('SES');
              DEF_WHERE := 'SES_NMRO= ' || :GLOBAL.ARRENDATARIO;
              SET_BLOCK_PROPERTY('SES', DEFAULT_WHERE, DEF_WHERE);
              --EXECUTE_QUERY;
              SET_BLOCK_PROPERTY('SES', DEFAULT_WHERE, DEF_WHERE);
            END IF;
            
            -- MANTIS 44321 25/04/2016 GGM
            IF :ARR_TPO_ARRNDTRIO = 'C' THEN
              IF :TMP_TPO_SLCTUD = 'AD' THEN
               :GLOBAL.TERMINA_BIEN := 'S';
              END IF;
            END IF;
            
            IF :TMP_TPO_SLCTUD = 'AV' THEN
            	--mostrar_mensaje('entra a cambio estado','i',false);
              CAMBIO_ESTADO;
            END IF;
            
            IF :TMP_TPO_SLCTUD = 'AD' OR :TMP_TPO_SLCTUD = 'RC' THEN
              :SYSTEM.MESSAGE_LEVEL := '25';
              IF :SES.SES_TPO_SLCTUD != 'PR' THEN
                IF :SES.SES_TPO_SLCTUD != 'IN' THEN
                  IF :SES.SES_TPO_SLCTUD != 'IP' THEN
                    IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
                      :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
                    END IF;
                  END IF;
                END IF;
              END IF;
            END IF;
            IF :TMP_TPO_SLCTUD = 'RE' THEN
              IF :SES.SES_TPO_SLCTUD != 'PR' THEN
                IF :SES.SES_TPO_SLCTUD != 'IN' THEN
                  IF :SES.SES_TPO_SLCTUD != 'IP' THEN
                    IF :SES.SES_TPO_SLCTUD != 'AJ' THEN
                      :SES.SES_TPO_SLCTUD := :TMP_TPO_SLCTUD;
                    END IF;
                  END IF;
                END IF;
              END IF;
            END IF;
            
            IF NVL(:TMP_TPO_SLCTUD, '999') NOT IN ('GP', 'MV', 'IC', 'GL') AND
               :GLOBAL.SIN_RESULTADO = 'N' AND :GLOBAL.TERMINA_BIEN = 'S' THEN
             -- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
             -- POST;
             --mostrar_mensaje('antes de commit','i',false);
             commit;
              DAR_RESULTADO_PROVISIONAL(:FECHA);
            END IF;
            
            :GLOBAL.TERMINA_BIEN := 'S';
          END IF;
        ELSE
          MOSTRAR_MENSAJE('No puede efectuar ninguna modificación a la solicitud. La póliza no se encuentra vigente','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error - ' || SQLERRM, 'E', TRUE);
      END;

      IF :GLOBAL.SES_NMRO_PLZA = 0 THEN
        :GLOBAL.SES_NMRO_PLZA := :SES.SES_NMRO_PLZA;
      END IF;
      
      IF :REA_PUNTO_ATENCION IS NULL THEN
        MOSTRAR_MENSAJE('debe digitar el punto de atención.','E',TRUE); 
      END IF;

      BEGIN
      	-- Se cambia el post por el commit, por los bloqueos. SPPC. 09/02/2021
        --POST;
        commit;
        IF :VALOR_LIQUIDACION > 0  THEN
        --	MOSTRAR_MENSAJE('ANTES DE CALCPGOSOL '||:VALOR_LIQUIDACION,'I',FALSE);
          Impuestos.CalcPgoSol((Estudio - Descuento), 1);
          -- MANTIS 65705 GGM. 18/06/2018 NO DEBE GENERAR RECIBO PARA TIPO INDUCCION. 
          IF :SES.SES_TPO_SLCTUD != 'IN' THEN
          --	MOSTRAR_MENSAJE('INGRESO A HACER LIQUIDACION '||:VALOR_LIQUIDACION,'I',FALSE);
            ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad,
                             :PARAMETER.P_Oficina,
                             Mensaje);
          END IF;
          IF Mensaje IS NOT NULL THEN
            MOSTRAR_MENSAJE(Mensaje, 'E', TRUE);
          ELSE -- MANTIS 0058553 TRASLADO POLIZAS JRIO
            --MANTIS 76080 
            BEGIN
              SELECT NVL(POL_FCTRA_MNSUAL,'N')
                INTO V_MENSUAL
                FROM PLZAS
               WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;      
            EXCEPTION 
              WHEN NO_DATA_FOUND THEN
                V_MENSUAL := :POLIZA_MENSUAL;         
            END;
            :POLIZA_MENSUAL :=  V_MENSUAL;  
            IF :POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' THEN 
              IF :Numero_recibo IS NOT NULL THEN        
                SELECT COUNT(8)
                 INTO EXISTE_FCTRA
                 FROM FCTRCION_SLCTDES
                WHERE FCS_LQDCION = :Numero_recibo; 
              
                SELECT count(8)
                  INTO existe_recibo
                  FROM RELACION_FACTURAS_RCBOS
                 WHERE RFR_NRO_RECIBO = :Numero_recibo;
                IF nvl(existe_recibo,0) > 0 AND nvl(EXISTE_FCTRA,0) > 0 then 
                  COMMIT_FORM;
                ELSE
                  mostrar_mensaje('Error en la Radiciación. No insertó la solicitud en Factura mensual','e',true);
                END IF;
              END IF;
          END IF;
         END IF;
        --SE PONE EN COMENTARIO POR PROYECTO DE FACTURACION ELECTRONICA
        -- SE CONTROLA DESDE EL TIPO. SPPC. 28/11/2020.
      /*  ELSIF ((Estudio - Descuento) = 0) AND (Descuento <> 0) THEN
            -- MANTIS 65705 GGM. 18/06/2018 NO DEBE GENERAR RECIBO PARA TIPO INDUCCION. 
          --  IF :SES.SES_TPO_SLCTUD != 'IN' THEN
            	-- SE PONE EN COMENTARIO ESTA PARTE NO DEBE GENERAR LIQUIDACION Y FACCTURA
            	-- POR PROYECTO DE FACTURACION ELECTRONICA. SPPC. 24/11/2020
              --PRC_INSERTA_RCBO_DSCNTO(:PARAMETER.P_Ciudad,:PARAMETER.P_Oficina,Mensaje);
          --    NULL;
         --   END IF;
           -- IF Mensaje IS NOT NULL THEN
          --    MOSTRAR_MENSAJE(Mensaje, 'E', TRUE);
         --   ELSE
         --     COMMIT_FORM;
         --   END IF;
        ELSIF ((Estudio - Descuento) <> 0) OR (Descuento <> 0) THEN
          IF :TMP_TPO_SLCTUD = 'GL' THEN
            Estudio := RECUPERARESTDIO(Mensaje);
          END IF;
          Estudio := Estudio - Descuento;
        
          IF (Estudio BETWEEN 1 AND 100) THEN
            MOSTRAR_MENSAJE('ERROR El descuento intenta generar un liquidación por ' ||to_char(Estudio, 'L999G999'),'E',FALSE);
            CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
            PRESENTACION;
          ELSIF (Estudio > 100) THEN
            Impuestos.CalcPgoSol(Estudio, 1);
            IF :SES.SES_TPO_SLCTUD != 'IN' THEN
            --	MOSTRAR_MENSAJE('VOLVIO A INGRESAR A HACER LIQUIDACION','I',FALSE);
              ABR_INSERTA_RCBO(:PARAMETER.P_Ciudad,
                               :PARAMETER.P_Oficina,
                               Mensaje);
            END IF;
            IF Mensaje IS NOT NULL THEN
              MOSTRAR_MENSAJE(Mensaje, 'I', TRUE);
            ELSE -- MANTIS 0058553 TRASLADO POLIZAS JRIO
            --MANTIS 76080 
            BEGIN
              SELECT NVL(POL_FCTRA_MNSUAL,'N')
                INTO V_MENSUAL
                FROM PLZAS
               WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
                 AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
                 AND POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;      
            EXCEPTION 
              WHEN NO_DATA_FOUND THEN
                V_MENSUAL := :POLIZA_MENSUAL;         
            END;
            :POLIZA_MENSUAL :=  V_MENSUAL;  
              IF :POLIZA_MENSUAL = 'S' AND :POLIZA_MENSUAL_TS = 'S' THEN 
                IF :Numero_recibo IS NOT NULL THEN        
                  SELECT COUNT(8)
                   INTO EXISTE_FCTRA
                   FROM FCTRCION_SLCTDES
                  WHERE FCS_LQDCION = :Numero_recibo; 
                
                  SELECT count(8)
                    INTO existe_recibo
                    FROM RELACION_FACTURAS_RCBOS
                   WHERE RFR_NRO_RECIBO = :Numero_recibo;
                  IF nvl(existe_recibo,0) > 0 AND nvl(EXISTE_FCTRA,0) > 0 then 
                    COMMIT_FORM;
                  ELSE
                    mostrar_mensaje('Error en la Radiciación. No insertó la solicitud en Factura mensual','e',true);
                  END IF;
                ELSE
                  COMMIT_FORM;  
                END IF;
               COMMIT_FORM;
              END IF;                   
            END IF;
          ELSIF (Estudio = 0) THEN
               COMMIT_FORM;
          ELSIF Descuento <= 0 THEN
            MOSTRAR_MENSAJE('El descuento debe ser mayor al descuento anterior.','E',TRUE);
          ELSE
            MOSTRAR_MENSAJE('Esta solicitud no tiene una liquidación valida para generar este tipo de novedad.' ||SQLERRM, 'E',TRUE);
          END IF;
        ELSIF (Estudio = 0) THEN
               COMMIT_FORM;*/
               
        ELSE
        	-- ES CERO EL VALOR A LIQUIDAR, PERO SI ES FACTURA MENSUAL DEBE PONER EN LAS TABLAS.
        	-- PARA EL CIERRE MENSUAL. SPPC. 28/11/2020.
        	BEGIN
			       SELECT NVL(POL_FCTRA_MNSUAL,'N')
			         INTO V_MENSUAL
			         FROM PLZAS
			        WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
			          AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
			          and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO; 			
			     EXCEPTION 
			       WHEN NO_DATA_FOUND THEN
			           V_MENSUAL := :POLIZA_MENSUAL;					
			   END;
			   :POLIZA_MENSUAL := 	V_MENSUAL;		

         IF :POLIZA_MENSUAL = 'S' THEN
		        BEGIN
		          INSERT INTO FCTRCION_SLCTDES 
		            VALUES(:SES_NMRO,:SES_NMRO_PLZA,0,0,NULL,0,null,'S',0,null,0,
		                   0,0,:PARAMETER.P_CODIGO_USUARIO,sysdate);     
		                   
		           -- Mantis # 49353 se inserta en la tabla para que al recaudar se pueda actualizar la factura mensual GGM 06/10/2016       
		          BEGIN
		            INSERT INTO RELACION_FACTURAS_RCBOS
		            (RFR_SECUENCIA,
								 RFR_NRO_FACTURA,
								 RFR_CODIGO_CIA,
								 RFR_SUCURSAL,
								 RFR_NRO_RECIBO,
								 RFR_NRO_POLIZA,
								 RFR_FECHA_COBRO,
								 RFR_VALOR_FACTURA,
								 RFR_USUARIO,
								 RFR_FCHA_MODIFICACION)
					      VALUES(SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,0,
					           :SES_NMRO_PLZA,SYSDATE,0,:PARAMETER.P_CODIGO_USUARIO,SYSDATE);     
					      COMMIT_FORM;       
		          EXCEPTION
		            WHEN Others THEN
		              mensaje := 'Error al insertar en RELACION_FACTURAS_RCBOS '|| SQLERRM; 
		              RETURN;        
		          END;              
		        EXCEPTION
		          WHEN Others THEN
		            mensaje := 'Error al insertar en FCTRAS_SLCTDES '|| SQLERRM;
		            RETURN;         
		        END;
		      END IF;
        END IF;

        IF :System.Form_Status <> 'QUERY' THEN
          MOSTRAR_MENSAJE('Error - ' || SQLERRM, 'E', TRUE);
        ELSIF Mensaje IS NULL AND :TMP_TPO_SLCTUD <> 'GL' THEN
          COMMIT_FORM;
        END IF;

        ACTIVAR_CONTROLES('N');
      EXCEPTION
        WHEN others THEN
          MOSTRAR_MENSAJE(SQLERRM, 'E', TRUE);
      END;
    
      GO_ITEM('SES.SES_NMRO');
    EXCEPTION
      WHEN NO_CONEXION THEN
        MOSTRAR_MENSAJE('En el momento no hay conexión con Tronador. Por favor intente más tarde.','E',FALSE);
        EXIT_FORM(NO_VALIDATE, FULL_ROLLBACK);
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE(SQLERRM, 'E', FALSE);
    END;
  ELSE
    insert into AUDTRIAS_SLCTDES
     (SLC_NMRO_SLCTUD,    
      SLC_NMRO_PLZA,      
      SLC_NVDAD,          
      SLC_VLOR_CNON,      
      SLC_VLOR_ESTDIO,    
      SLC_VLOR_DESCTO,    
      SLC_USER,           
      SLC_FECHA,          
      SLC_USER_DESC,      
      SLC_MOTIVO,         
      SLC_SOLICITUD_P,    
      SLC_CTA_ADMNSTRCION)
    values
      (:ses_nmro,
       :ses_nmro_plza,
       :tmp_tpo_slctud,
       :ses_cnon_arrndmnto,
       0,
       0,
       user,
       sysdate,
       null,
       null,
       :arr_ses_nmro,
       :ses_cta_admnstrcion);
    COMMIT;
  END IF;

  --DAP. 10/09/2013. MANTIS INTERNO 18025
  IF :global.recibo <> '0' THEN
  
    BEGIN
      SELECT RCC_NMRO_RCBO
        INTO RECIBO
        FROM RCBOS_CJA
       WHERE RCC_NMRO_RCBO = TO_NUMBER(:global.recibo);
    EXCEPTION
      WHEN OTHERS THEN
        mostrar_mensaje('Error: no quedo grabada la liquidación.' ||sqlerrm,'E',TRUE);
        EXIT_FORM(NO_COMMIT, FULL_ROLLBACK);
      
    END;
    BEGIN
      SELECT max(DRC_NMRO_RCBO)
        INTO RECIBO_DET
        FROM DTLLES_RCBOS_CJA
       WHERE DRC_NMRO_RCBO = RECIBO;
    EXCEPTION
      WHEN OTHERS THEN
        BEGIN
          UPDATE RCBOS_CJA
             SET RCC_ESTDO_RCBO = 'V'
           WHERE RCC_NMRO_RCBO = RECIBO;
        END;
        COMMIT;
    END;
    BEGIN
      SELECT max(CDR_NMRO_RCBO)
        INTO RECIBO_CONC
        FROM CNCPTOS_DTLLE_RCBOS
       WHERE CDR_NMRO_RCBO = RECIBO;
    EXCEPTION
      WHEN OTHERS THEN
        BEGIN
          UPDATE RCBOS_CJA
             SET RCC_ESTDO_RCBO = 'V'
           WHERE RCC_NMRO_RCBO = RECIBO;
        END;
        COMMIT;
      
    END;
    :global.recibo := '0';
  ELSE
    :global.recibo := '0';
  END IF; 
      
  PRC_EXISTE_DRCCION;
END;
