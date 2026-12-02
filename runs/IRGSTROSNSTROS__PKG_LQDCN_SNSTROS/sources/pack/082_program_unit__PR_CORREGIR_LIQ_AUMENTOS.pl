-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13793-L13914 | PR_CORREGIR_LIQ_AUMENTOS
PROCEDURE PR_CORREGIR_LIQ_AUMENTOS(SOLICITUD   IN NUMBER,
                                   RAMO        IN VARCHAR2,
                                   POLIZA      IN NUMBER, 
                                   CLASE       IN VARCHAR2,
                                   AMPARO      IN VARCHAR2,
                                   CONCEPTO    IN VARCHAR2,
                                   NUEVO_VALOR IN NUMBER,
                                   FCHA_DSDE   IN DATE,
                                   USUARIO     IN VARCHAR2,
                                   MENSAJE     IN OUT VARCHAR2) IS
                                   
/* Vamos a hacer la correccion para canon, mientras lo trabajamos generico */
--   FCHA_DSDE    DATE;
   FCHA_AVSO    DATE; 
   FCHA_PGO     DATE; 
   FCHA_HSTA    DATE;
   VALOR_NUEVO  NUMBER(18,2);
   VALOR_ANTER  NUMBER(18,2);
   VLOR         NUMBER(18,2);
   DIAS         NUMBER(4);
   CNCPTO_VLOR  VARCHAR2(4);
   RAM_CDGO     VARCHAR2(2);
   CDGO_AMPRO   VARCHAR2(2);
   PRDO         VARCHAR2(6);
   PERIODO	NUMBER(5);
   MENSAJE2      VARCHAR2(50);
   
   CURSOR C_LQDCNES_DTLLE(P_FCHA_DSDE DATE)IS
     SELECT LQT_NMRO_SLCTUD,LQT_TPO_LQDCION,LQT_PRDO,LQT_SERIE,LQT_FCHA_DSDE,LQT_FCHA_HSTA,
            LQT_NMRO_DIAS,LQT_ESTDO_LQDCION,LQT_USER,LQT_FCHA_MDFCCION,LQT_FCHA_MRA,LQT_NMRO_SNSTRO,     
            LQT_RAM_CDGO,VLQ_NMRO_SLCTUD,VLQ_TPO_LQDCION,VLQ_PRDO,VLQ_SERIE,VLQ_RAM_CDGO,VLQ_CDGO_AMPRO, 
            VLQ_CNCPTO_VLOR,VLQ_USER,VLQ_VLOR,VLQ_VLOR_ORGNAL,VLQ_FCHA_MDFCCION,VLQ_ORGEN,VLQ_DSCRPCION              
     FROM LQDCNES_DTLLE,VLRES_LQDCION
    WHERE LQT_NMRO_SLCTUD = SOLICITUD
      AND LQT_FCHA_HSTA   >= P_FCHA_DSDE
      AND VLQ_NMRO_SLCTUD  = LQT_NMRO_SLCTUD
      AND VLQ_TPO_LQDCION  = LQT_TPO_LQDCION
      AND VLQ_PRDO         = LQT_PRDO
      AND VLQ_SERIE        = LQT_SERIE
      AND VLQ_RAM_CDGO     = LQT_RAM_CDGO
      AND VLQ_CDGO_AMPRO   = '01'
      AND VLQ_CNCPTO_VLOR  = '01'
      AND VLQ_ORGEN       <> 'A';

P_LQDCNES_DTLLE  C_LQDCNES_DTLLE%ROWTYPE;      
  
BEGIN
   SELECT SYSDATE INTO FCHA_AVSO FROM DUAL;
   FCHA_AVSO  := SYSDATE;
   CNCPTO_VLOR := CONCEPTO;
   CDGO_AMPRO  := AMPARO;
   RAM_CDGO    := RAMO;
   VALOR_NUEVO := NUEVO_VALOR/30;
   -- GGM. 13/03/2012 PAGOS ANTICIPADOS
   --FCHA_PGO := FU_BUSCAR_PROX_FECHA_PAGO(FCHA_AVSO,POLIZA,CLASE,RAM_CDGO,MENSAJE2,PRDO);
   BEGIN
     FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
   EXCEPTION
   	 WHEN OTHERS THEN
   	   MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
   END;
   IF FCHA_PGO IS NULL THEN 
   	 MOSTRAR_MENSAJE('No encontro fecha de pago.'||sqlerrm,'e',true);
   ELSE
      OPEN C_LQDCNES_DTLLE(FCHA_DSDE); 
      LOOP
          FETCH  C_LQDCNES_DTLLE INTO P_LQDCNES_DTLLE;
          IF C_LQDCNES_DTLLE%NOTFOUND THEN 
             EXIT;
          END IF;
          VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL;
          VLOR        := VALOR_NUEVO - VALOR_ANTER; 
          FCHA_HSTA := P_LQDCNES_DTLLE.LQT_FCHA_HSTA;
          IF VLOR <> 0 THEN 
            DIAS:= FU_RESTA_MES30(FCHA_HSTA,P_LQDCNES_DTLLE.LQT_FCHA_DSDE,MENSAJE); 
          	-- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
            -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
      	    IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE < P_LQDCNES_DTLLE.LQT_FCHA_MRA THEN
      		    MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..','E',TRUE);
      	    END IF;
      	    BEGIN
--mostrar_mensaje(' 5   '||P_LQDCNES_DTLLE.LQT_FCHA_DSDE||' '||P_LQDCNES_DTLLE.LQT_FCHA_HSTA||' '||DIAS,'i',false);          	    	
             INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,PRDO ,P_LQDCNES_DTLLE.LQT_NMRO_SNSTRO,
                  P_LQDCNES_DTLLE.LQT_FCHA_DSDE,P_LQDCNES_DTLLE.LQT_FCHA_HSTA,P_LQDCNES_DTLLE.LQT_TPO_LQDCION
                  ,USUARIO,DIAS,P_LQDCNES_DTLLE.LQT_FCHA_MRA,
                   RAM_CDGO,P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO,P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR,
                   VLOR,0,'A',FCHA_PGO,MENSAJE);
             IF MENSAJE IS NOT NULL THEN
                RETURN;
             END IF;
           EXCEPTION
              WHEN OTHERS THEN
                 MENSAJE:='Error cambiando la liquidacion actual.';
                 RETURN;
           END;
             IF SQL%NOTFOUND THEN
                MENSAJE:='No se pudo Insertar el Valor Adicional en la Liquidacion ';
             ELSE
                UPDATE  VLRES_LQDCION 
                   SET  VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR
                  WHERE VLQ_NMRO_SLCTUD = P_LQDCNES_DTLLE.VLQ_NMRO_SLCTUD      
                    AND VLQ_TPO_LQDCION = P_LQDCNES_DTLLE.VLQ_TPO_LQDCION       
                    AND VLQ_PRDO        = P_LQDCNES_DTLLE.VLQ_PRDO       
                    AND VLQ_SERIE       = P_LQDCNES_DTLLE.VLQ_SERIE        
                    AND VLQ_RAM_CDGO    = P_LQDCNES_DTLLE.VLQ_RAM_CDGO        
                    AND VLQ_CDGO_AMPRO  = P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO       
                    AND VLQ_CNCPTO_VLOR = P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR;
                IF SQL%NOTFOUND THEN
                    MENSAJE:='No se pudo Actualizar el Valor Original en la Liquidacion Anterior';
                END IF; 
             END IF;
--          ELSE
--             MENSAJE := 'El Valor Actual es igual al Anterior'; 
          END IF; 
          IF MENSAJE IS NOT NULL THEN 
             EXIT;
          END IF;
      END LOOP;
      CLOSE C_LQDCNES_DTLLE;
   END IF; 
END ; 
