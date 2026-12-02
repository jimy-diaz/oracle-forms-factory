-- fuente: ORGSNVDDES_CLEAN.fmt L5526-L6528 | CESION_CONTRATO
PROCEDURE CESION_CONTRATO IS

  RECHAZO         VARCHAR2(3);
  TIPO            VARCHAR2(2);
  AMPARO          VARCHAR(2);
  FECHA_MORA      DATE;
  ENTRO           NUMBER;
  V_ENTRO         NUMBER:=0;
  MENSAJE         VARCHAR2(2000);
  CERTIFICADO     NUMBER;
  N               NUMBER;
  DIA             VARCHAR2(2);
  MES             VARCHAR2(2);
  AÑO             VARCHAR2(4);
  FECHA_NOVEDAD   DATE;
  POLIZA          NUMBER(10);
  FECHA           DATE;
  FECHA_INGRESO   DATE;
  PRIMER          VARCHAR2(8);
  EXISTE_ASEG     NUMBER;
  PRIMER_DIA      DATE;
  EXISTE_DCMNTOS  NUMBER;
  ULTIMO_DIA      DATE;
  DIAS_MES        NUMBER(3);
  MENSAJES        VARCHAR2(100);
  juridico        NUMBER(1);
  CONCEPTO        VARCHAR2(4);
  DESCRIPCION     VARCHAR2(100);
  VALOR           NUMBER(18, 2);
  CRTFCDO         NUMBER(10);
  FECHA_RETIRO    DATE;
  FECHA_DESOCUPACION DATE;
  TASA            NUMBER(5, 2);
  TIPO_TASA       VARCHAR2(1);
  VALOR_ASEGURADO NUMBER(18, 2);
  INCLUYE_IVA     VARCHAR2(1);
  ENTRO_H         VARCHAR2(1):= 'N'; 
  CUOTAS          NUMBER(4);
  PORC_DESCUENTO  NUMBER(5, 2);
  V_TIENE	 				VARCHAR2(1);
  V_ESTADO_SIN	  AVSOS_SNSTROS.SNA_ESTDO_SNSTRO%TYPE;
  V_ESTADO_PAGO   AVSOS_SNSTROS.SNA_ESTDO_PGO%TYPE;
  EXISTE_LIMITE   NUMBER;
  V_SNSTRO        NUMBER;
  EXISTE          VARCHAR2(1);
  FECHA_SUSPENSO  DATE;
  TARIFACION			AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
  TIPO_AMPARO 		AMPROS_PRDCTO.APR_TPO_AMPRO%TYPE;
  MENSAJE_INF			VARCHAR2(500);
  V_ASEGURADO			NUMBER;
  EXISTE_CNTRTO   NUMBER;
  FECHA_MAXIMA    DATE;
  FECHA_DESDE     DATE;
  EXISTE_LIQ      NUMBER;
  V_POLIZA        NUMBER;
  V_PERIODO       VARCHAR2(6);
  FECHA_PAGO      DATE;
  V_MENSAJE       VARCHAR2(1000);
  S_MENSAJE       VARCHAR2(1000);
  FECHA_HASTA     DATE;
  TIPO_LIQ        VARCHAR2(2);
  DIAS            NUMBER;
  V_FECHA_RETIRO    DATE;
  /* Req. 17094 */
  -- INICIO
  V_TPOPLZA				PLZAS.POL_TPOPLZA%TYPE;
  V_COBER					NUMBER;
  V_LIMITE			      NUMBER;
  
  -- FIN  

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO, APR_TRFCION_EXTRNA,APR_TPO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO 
       AND APR_TPO_AMPRO = 'A'
       AND APR_ESTDO_AMPRO = 'V';

  CURSOR VALORES IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
     WHERE RVL_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RVL_NMRO_ITEM = :SOLICITUD
       AND RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RVL_CNCPTO_VLOR = VPR_CDGO
     ORDER BY RVL_CNCPTO_VLOR;
     
   CURSOR C_VALORES(P_SNSTRO   NUMBER) IS
    SELECT AMN_CNCPTO, SUM(AMN_VLOR) VALOR 
      FROM AMNTOS_SNSTROS
     WHERE AMN_NMRO_SNSTRO = P_SNSTRO
       AND AMN_VLOR > 0
       GROUP BY AMN_CNCPTO;

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO
       AND RAV_CDGO_AMPRO NOT IN ('02', '03')
       AND RAV_NMRO_ITEM = :SOLICITUD
       AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RAV_CNCPTO_VLOR = VPR_CDGO
       AND TRUNC(RAV_FCHA_MDFCCION) =
           (SELECT TRUNC(MAX(RAV_FCHA_MDFCCION))
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_CDGO_AMPRO = AMPARO
               AND RAV_CDGO_AMPRO NOT IN ('02', '03')
               AND RAV_NMRO_ITEM = :SOLICITUD
               AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);

  CURSOR DEUDAS(P_SOLICITUD NUMBER) IS
    SELECT DVA_FCHA_MRA
      FROM DDAS_VGNTES_ARRNDMNTOS
     WHERE DVA_NMRO_SLCTUD = P_SOLICITUD AND
           (DVA_ESTDO = '01' OR DVA_ESTDO = '03');

 FECHA_ING_AMPARO DATE;
 R_VALORES        C_VALORES%ROWTYPE;
 
BEGIN
	
  IF :AMP.APR_CDGO_AMPRO != '01' THEN
    MOSTRAR_MENSAJE('La Cesión de Contrato sólo puede realizarse para el Amparo Básico.','E',TRUE);
  ELSE
    -- mantis 52546 GGM. 10/02/2017 se debe actualizar el registro si existe en la tabla de RSGOS_VGNTES_CNTRTOS Y DTLLE_DCMNTOS_SNSTRO así no este siniestrada actualmente, 
    -- porque si se ingresa el siniestro despues queda diferente el # de la póliza en este tabla y en avsos_snstros. Por eso las cartas toman la póliza anterior
    --
    SELECT COUNT(8)
      INTO EXISTE_CNTRTO
      FROM RSGOS_VGNTES_CNTRTOS
     WHERE RVC_NMRO_ITEM = :SOLICITUD;
     
     SELECT COUNT(8)
      INTO EXISTE_DCMNTOS
      FROM DTLLE_DCMNTOS_SNSTRO
     WHERE DDS_NMRO_ITEM = :SOLICITUD;
    	
    IF NVL(EXISTE_CNTRTO,0) = 0 THEN
    	NULL;
    ELSIF NVL(EXISTE_CNTRTO,0) = 1 THEN
      BEGIN
        UPDATE RSGOS_VGNTES_CNTRTOS
           SET RVC_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RVC_NMRO_ITEM = :SOLICITUD; 
            /* AND RVC_NMRO_PLZA = :SES.SES_NMRO_PLZA
             AND RVC_FCHA_MDFCCION = (SELECT MAX(RVC_FCHA_MDFCCION)  FROM RSGOS_VGNTES_CNTRTOS 
                                       WHERE  RVC_NMRO_ITEM = :SOLICITUD 
                                         AND RVC_NMRO_PLZA = :SES.SES_NMRO_PLZA );*/  ---DAP 14/10/2011 SE incluye para que no falle cuando tiene mas de un reg.
                                         
         IF NVL(EXISTE_DCMNTOS,0) > 0 THEN                                         
           UPDATE DTLLE_DCMNTOS_SNSTRO
              SET DDS_NMRO_PLZA = :NUEVA_AGENCIA
            WHERE DDS_NMRO_ITEM = :SOLICITUD;    
         END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al actualizar rsgos_vgntes_cntrtos para ' ||to_char(:solicitud),'e',true);
          RETURN;
      END;
    ELSIF NVL(EXISTE_CNTRTO,0) > 1 THEN
    	MOSTRAR_MENSAJE('Error. Existe más de un registro en la información del contrato.','e',true);
      RETURN;
    END IF;
    

         	 BEGIN
			          SELECT HL.HST_LIMITE_MESES
			            INTO V_LIMITE
			            FROM HIST_LIMITES_COB_INDEM HL
			           WHERE HL.HST_SOLICITUD   = :SOLICITUD
			             AND   HL.HST_TIPO_LIMITE = 'I'
			             AND     HL.HST_FCHA_ACT    =
			              (
			                  SELECT
			                          MAX(HL1.HST_FCHA_ACT)
			                  FROM
			                          HIST_LIMITES_COB_INDEM HL1
			                  WHERE   HL1.HST_TIPO_LIMITE = 'I'
			                  AND     HL1.HST_SOLICITUD   = :SOLICITUD
			                  AND     HL1.HST_SOLICITUD   = HL.HST_SOLICITUD
			                  AND     HL1.HST_NMRO_PLZA   = HL.HST_NMRO_PLZA);	
            EXCEPTION 
  	          WHEN OTHERS THEN
  	            V_LIMITE  := 0;
            END;   
--    
    --MOSTRAR_MENSAJE('LIMITE DE IND '||V_LIMITE||' '||:NUEVA_AGENCIA,'I',FALSE);


          -- SPPC. 23/09/2021 ajuste optimizacion límite de indemnización.GD-514
          BEGIN
          	 INSERT INTO HIST_LIMITES_COB_INDEM
          	 VALUES(:SOLICITUD,:NUEVA_AGENCIA,'I',V_LIMITE,NULL,NULL,SYSDATE);
           EXCEPTION
          WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza2.','E',TRUE);
           END;
          
          
          	 BEGIN
			          SELECT HL.HST_LIMITE_MESES
			            INTO V_COBER
			            FROM HIST_LIMITES_COB_INDEM HL
			           WHERE HL.HST_SOLICITUD   = :SOLICITUD
			             AND   HL.HST_TIPO_LIMITE = 'C'
			             AND     HL.HST_FCHA_ACT    =
			              (
			                  SELECT
			                          MAX(HL1.HST_FCHA_ACT)
			                  FROM
			                          HIST_LIMITES_COB_INDEM HL1
			                  WHERE   HL1.HST_TIPO_LIMITE = 'C'
			                  AND     HL1.HST_SOLICITUD   = :SOLICITUD
			                  AND     HL1.HST_SOLICITUD   = HL.HST_SOLICITUD
			                  AND     HL1.HST_NMRO_PLZA   = HL.HST_NMRO_PLZA);	
            EXCEPTION 
  	          WHEN OTHERS THEN
  	            V_COBER  := 0;
            END;   
--		  
--MOSTRAR_MENSAJE('LIMITE DE COB '||V_COBER||' '||:NUEVA_AGENCIA,'I',FALSE);

           BEGIN
          	 INSERT INTO HIST_LIMITES_COB_INDEM
          	 VALUES(:SOLICITUD,:NUEVA_AGENCIA,'C',V_COBER,NULL,NULL,SYSDATE);
           EXCEPTION
          WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza2.','E',TRUE);
           END;
           
          


  	
    /* VERIFICA SI LA SOLICITUD SE ENCUENTRA SINIESTRADA */
    Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                        :PARAMETER.P_CODIGO_RAMO,
                                        :AMP.APR_CDGO_AMPRO);
    If Juridico = 1 Then
      mostrar_mensaje('La solicitud se encuentra siniestrada. El sistema actualizará en siniestros con la póliza a la cual están haciendo la cesión.','I', FALSE);
    
      OPEN DEUDAS(:SOLICITUD);
      LOOP
        FETCH DEUDAS
          INTO FECHA_MORA;
        IF DEUDAS%NOTFOUND THEN
          EXIT;
        ELSE
        	
        
        BEGIN
           -- INSERTA EL REGISTRO DE AUDITORIA DE LA CESION QUE SE REALIZA SOBRE EL SINIESTRO
           INSERTAR_REGISTRO(:SOLICITUD,FECHA_MORA,:NUEVA_AGENCIA,:SES.SES_NMRO_PLZA);
          EXCEPTION
           WHEN OTHERS THEN
             MOSTRAR_MENSAJE('Error registrando factura negativa. '||sqlerrm,'E',TRUE);
          END;
          
        	-- VERIFICA SI EL SINIESTRO ESTA SUSPENDIDO POR EL RETIRO DE LA POLIZA
        	-- ANTERIOR PARA REACTIVAR EL PAGO CON LA NUEVA PÓLIZA.
          BEGIN
        	  SELECT SNA_ESTDO_PGO,SNA_ESTDO_SNSTRO, SNA_NMRO_SNSTRO,SNA_NMRO_PLZA
        	    INTO V_ESTADO_PAGO,V_ESTADO_SIN, V_SNSTRO, V_POLIZA
        	    FROM AVSOS_SNSTROS
        	   WHERE SNA_NMRO_ITEM = :SOLICITUD
        	     AND SNA_FCHA_SNSTRO = FECHA_MORA;
        	     
        	  IF V_ESTADO_SIN = '02' AND V_ESTADO_PAGO = '04' THEN
        	  	 V_ESTADO_PAGO := '01';
        	  ELSIF V_ESTADO_SIN = '05' AND V_ESTADO_PAGO = '02' THEN
        	  	 V_ESTADO_PAGO := '04';
        	  ELSIF V_ESTADO_SIN = '01' AND V_ESTADO_PAGO = '02' THEN
        	  	 V_ESTADO_PAGO := '00';
        	  END IF;	
        	  
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE('Error consultando el estado de pago del siniestro '||to_char(fecha_mora,'dd/mm/yyyy'),'E',TRUE);
          END;

          /*ACTUALIZAR EL NUMERO DE LA POLIZA EN LAS TABLAS DE SINIESTROS*/
          BEGIN
            UPDATE AVSOS_SNSTROS
               SET SNA_NMRO_PLZA = :NUEVA_AGENCIA
                --   SNA_ESTDO_PGO = V_ESTADO_PAGO
             WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                   SNA_FCHA_SNSTRO = FECHA_MORA;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
          END;
        
          BEGIN
            UPDATE DDAS_ARRNDTRIOS
               SET DAR_NMRO_PLZA = :NUEVA_AGENCIA
             WHERE DAR_NMRO_SLCTUD = :SOLICITUD AND
                   DAR_FCHA_MRA = FECHA_MORA;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando la póliza en ddas_arrndtrios.','E',TRUE);
          END;
          
          -- Mantis #11699 para el caso hubo cesión de contrato y no se levanto la suspensión por lo cual hay que adicionar el código. GGM. 26/11/2012
          BEGIN
            UPDATE SSPNSNES_SNSTROS SSN
               SET SSN.SSN_FCHA_LVNTE_SSPNSION = SYSDATE
             WHERE SSN.SSN_NMRO_SNSTRO =  V_SNSTRO
               AND SSN.SSN_CDGO_SSPNSION = '21'
               AND SSN.SSN_FCHA_ACTLZCION = (SELECT MAX(SS.SSN_FCHA_ACTLZCION)
                                               FROM SSPNSNES_SNSTROS SS
                                              WHERE SSN.SSN_NMRO_SNSTRO =  SS.SSN_NMRO_SNSTRO 
                                                AND SSN.SSN_CDGO_SSPNSION = SS.SSN_CDGO_SSPNSION); 
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE('Error actualizando el levante de la suspensión.','E',TRUE);
          END;
          
          -- SE VALIDA PRIMERO SI SE LEVANTO EL SUSPENSO PARA LA ULTIMA SUSPENSION SI LA HAY , SOLUCION DEL MANTIS No. 4210 GGM. 30/01/2012
          -- Y SABER SI SIGUE SUSPENDIDO O NO
          PRC_VALIDA_ORDEN(V_SNSTRO,EXISTE,FECHA_SUSPENSO); 
          IF EXISTE = 'S' THEN
          -- SI ENCUENTRA OTRA SUSPENSION DIFERENTE A LA DEL RETIRO QUE NO HAYA SIDO LEVANTADA ACTUALIZA EL ESTADO DE SNSTRO A SUSPENDIDO PORQUE EL SINIESTRO LA DEJA EN 04
          -- Y EL ESTADO DE LA LIQUIDACION A VIGENTE(01) PARA ACTIVAR EL PAGO .
          
            BEGIN
              UPDATE AVSOS_SNSTROS
                 SET SNA_ESTDO_PGO = '02'
               WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                     SNA_FCHA_SNSTRO = FECHA_MORA;
            EXCEPTION
              WHEN OTHERS THEN
               MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
            END; 
            MOSTRAR_MENSAJE('El siniestro se encuentra suspendido por otra causal que no es el retiro del seguro, no se activaran los pagos.','I',FALSE);
          ELSE 
  break;        	
          	
            -- validar si existe una liquidacion vigente para el periodo actual mantis 89335 GGM 23/09/2020
            -- Valida el valor de la liquidacion mayor a cero origen G
            V_ENTRO := 0;     
            FECHA_PAGO     := PKG_SINIESTROS.FUN_FECHA_PAGO(:SOLICITUD,FECHA_MORA,V_POLIZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,V_PERIODO);
            V_FECHA_RETIRO := FECHA_RETIRO_SEG(:SOLICITUD,V_POLIZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,'01'); 
            IF TO_CHAR(V_FECHA_RETIRO,'MMYYYY') != V_PERIODO THEN
              IF V_ESTADO_SIN IN ('01','02') THEN  
              	IF V_ESTADO_PAGO = '03' THEN  -- validar objetado y suspendido
              		NULL;
                ELSE
	                BEGIN
		                SELECT MAX(LQT_FCHA_HSTA)
		                  INTO FECHA_MAXIMA
		                  FROM LQDCNES_DTLLE, VLRES_LQDCION
		                 WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                   AND LQT_NMRO_SNSTRO = V_SNSTRO
		                   AND LQT_ESTDO_LQDCION = '03'
		                   AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                   AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                   AND LQT_PRDO = VLQ_PRDO
		                   AND LQT_SERIE = VLQ_SERIE
		                   AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                   AND VLQ_ORGEN IN ('G','O','C');

	                  FECHA_DESDE := FECHA_MAXIMA + 1;
		                IF TO_CHAR(SYSDATE,'MMYYYY') = TO_CHAR(FECHA_PAGO,'mmyyyy') THEN
	    	              IF TO_CHAR(FECHA_MORA,'DD') != '01' THEN 
	    		              IF TO_CHAR(SYSDATE,'MM') = '02' AND TO_NUMBER(TO_CHAR(FECHA_MORA,'DD')) > TO_NUMBER(TO_CHAR(LAST_DAY(SYSDATE),'DD')) THEN
	               			    FECHA_HASTA := TO_DATE(TO_CHAR(LAST_DAY(SYSDATE),'DD')||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY');
	    		              ELSE
	    		                IF TO_CHAR(FECHA_MORA,'DD') = 31 and to_char(FECHA_PAGO,'MM') in ('04','06','09') THEN  
	    			                FECHA_HASTA := TO_DATE('30'||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY');
	    		                ELSE
	    		                  FECHA_HASTA := TO_DATE(TO_CHAR(FECHA_MORA,'DD')||to_char(SYSDATE,'MMYYYY'),'DDMMYYYY')-1;	
	    		                END IF;
	               	      END IF;
	                    ELSE
	                      FECHA_HASTA  := LAST_DAY(sysdate);
	                    END IF;
	                  ELSE
	    	              IF TO_CHAR(FECHA_MORA,'DD') != '01' THEN 
	    		              IF TO_CHAR(FECHA_MORA,'DD') = 31 and to_char(FECHA_PAGO,'MM') in ('04','06','09') THEN  
	    	                  FECHA_HASTA := TO_DATE('30'||to_char(FECHA_PAGO,'MMYYYY'),'DDMMYYYY');
	    		              ELSE 
	    		                FECHA_HASTA := TO_DATE(TO_CHAR(FECHA_MORA,'DD')||to_char(FECHA_PAGO,'MMYYYY'),'DDMMYYYY')-1;
	    		              END IF;	
	                    ELSE
	    	                FECHA_HASTA  := LAST_DAY(FECHA_PAGO);
	    	              END IF;
	                  END IF;  

	                  SELECT NVL(COUNT(8),0)
		                  INTO EXISTE_LIQ
		                  FROM LQDCNES_DTLLE, VLRES_LQDCION
		                 WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                   AND LQT_NMRO_SNSTRO = V_SNSTRO
		                   AND LQT_ESTDO_LQDCION = '01'
		                   AND (LQT_FCHA_DSDE BETWEEN FECHA_DESDE AND FECHA_HASTA
		                    OR LQT_FCHA_HSTA BETWEEN FECHA_DESDE AND FECHA_HASTA)
		                   AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                   AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                   AND LQT_PRDO = VLQ_PRDO
		                   AND LQT_SERIE = VLQ_SERIE
		                   AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                   AND VLQ_ORGEN IN ('G','O','C');

		                IF NVL(EXISTE_LIQ,0) > 0 THEN
	                    SELECT LQT_FCHA_HSTA + 1
		                    INTO FECHA_DESDE
		                    FROM LQDCNES_DTLLE, VLRES_LQDCION
		                   WHERE LQT_NMRO_SLCTUD = :SOLICITUD
		                     AND LQT_NMRO_SNSTRO = V_SNSTRO
		                     AND LQT_ESTDO_LQDCION = '01'
		                     AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
		                     AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
		                     AND LQT_PRDO = VLQ_PRDO
		                     AND LQT_SERIE = VLQ_SERIE
		                     AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		                     AND VLQ_ORGEN IN ('G','O','C');

		                  UPDATE LQDCNES
		                     SET LQD_FCHA_PGO = FECHA_PAGO
		                   WHERE LQD_NMRO_SLCTUD = :SOLICITUD
		                    AND EXISTS (SELECT * FROM LQDCNES_DTLLE, VLRES_LQDCION
		                                 WHERE LQT_NMRO_SLCTUD = LQD_NMRO_SLCTUD
		                                   AND LQT_TPO_LQDCION = LQD_TPO_LQDCION
		                                   AND LQT_PRDO = LQD_PRDO
								                       AND LQT_NMRO_SNSTRO = V_SNSTRO
								                       AND LQT_ESTDO_LQDCION = '01'
								                       AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
								                       AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
								                       AND LQT_PRDO = VLQ_PRDO
								                       AND LQT_SERIE = VLQ_SERIE
								                       AND VLQ_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
								                       AND VLQ_ORGEN IN ('G','O','C'));
		                   	              	
		                END IF;
	              	
	              	  IF FECHA_DESDE <= FECHA_HASTA THEN
		              	  V_MENSAJE := NULL;
		              	  V_ENTRO := 1;
	              	  BEGIN
		                    PKG_LIQUIDACION_ORDEN_PAGO.PRC_ORDEN_PAGO(:SOLICITUD,
		                                                              FECHA_MORA,
		                                                              :PARAMETER.P_CODIGO_RAMO,
		                                                              V_SNSTRO,
		                                                              :PARAMETER.P_CODIGO_SUCURSAL,
		                                                              :PARAMETER.P_CODIGO_COMPAÑIA,
		                                                              :NUEVA_AGENCIA,
		                                                              :PARAMETER.P_CODIGO_CLASE,
		                                                              :PARAMETER.P_CODIGO_USUARIO,
		                                                              FECHA_DESDE,
		                                                              FECHA_HASTA,
		                                                              'Se genera liquidación por cesión de contrato para reactivar el pago');
		                    
	                      BEGIN
                          UPDATE AVSOS_SNSTROS
                             SET SNA_ESTDO_PGO = '01'
                           WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                                 SNA_FCHA_SNSTRO = FECHA_MORA;
                        EXCEPTION
                          WHEN OTHERS THEN
                            MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
                        END;                                       
		              	  EXCEPTION
		                    WHEN OTHERS THEN
		                      MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
		                  END;
		                END IF;
  		            EXCEPTION
	                  WHEN OTHERS THEN
	                    MOSTRAR_MENSAJE('Error consultando fecha de pago  ' || SQLERRM,'E',TRUE);
		              END;
	              END IF;
	            END IF;
	          END IF;
            
	          -- SI NO ENCUENTRA OTRA SUSPENSION ACTUALIZA EL ESTADO DE SNSTRO A VIGENTE 
            -- Y EL ESTADO DE LA LIQUIDACION A VIGENTE(01) PARA ACTIVAR EL PAGO .

            BEGIN
              UPDATE LQDCNES_DTLLE
                 SET LQT_ESTDO_LQDCION = '01'
               WHERE LQT_NMRO_SLCTUD = :SOLICITUD
                 AND LQT_NMRO_SNSTRO = V_SNSTRO
                 AND LQT_ESTDO_LQDCION = '02'
                 AND LQT_FCHA_MDFCCION >= FECHA_SUSPENSO;
            EXCEPTION
            	WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error actualizando el estado de la liquidación a vigente.'||sqlerrm,'E',TRUE);
            END;
    
            IF V_ENTRO = 0 THEN
            	BEGIN
              UPDATE AVSOS_SNSTROS
                 SET SNA_ESTDO_PGO = V_ESTADO_PAGO
               WHERE SNA_NMRO_ITEM = :SOLICITUD AND
                     SNA_FCHA_SNSTRO = FECHA_MORA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error actualizando la póliza en avsos_snstros.','E',TRUE);
              END; 
            END IF;
          END IF;
          
          SELECT L.LIR_LMTE_INDMNZCION
            INTO V_LIMITE
            FROM LMTES_IND_RSGOS L
           WHERE LIR_NMRO_ITEM = :SOLICITUD
             AND LIR_FCHA_MRA  = FECHA_MORA;
           
          IF V_LIMITE = 0 THEN
            MOSTRAR_MENSAJE('No existe límite de pagos para la solicitud y fecha de Mora','E',TRUE);
          ELSE
            BEGIN
              UPDATE LMTES_IND_RSGOS
                 SET LIR_NMRO_PLZA = :NUEVA_AGENCIA
               WHERE LIR_NMRO_ITEM = :SOLICITUD AND
                     LIR_FCHA_MRA  = FECHA_MORA;
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error actualizando el límite de la póliza.','E',TRUE);
            END;
          END IF;


          BEGIN
            -- VERIFICA SI EL SINIESTRO TIENE FACTURA NEGATIVA CON LA PÓLIZA ANTERIOR
            -- Y REGISTRA EN UNA TABLA DE DEUDAS POR POLIZA ESTE VALOR PARA QUE LE SEA COBRADO
            -- A LA POLIZA ANTERIOR
            VERIFICAR_FACTURA_N(:SOLICITUD,FECHA_MORA,:NUEVA_AGENCIA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,V_TIENE);

            IF V_TIENE = 'S' THEN
              -- BORRAR LA LIQUIDACION DE LA FACTURA NEGATIVA PARA QUE NO SEA COBRADA A 
              -- LA NUEVA POLIZA
              BORRAR_LIQUIDACION_NEG(:SOLICITUD,FECHA_MORA);
            END IF;

          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error registrando factura negativa. '||sqlerrm,'E',TRUE);
          END;
        
        END IF;
      END LOOP;
      CLOSE DEUDAS;
    End if;
    
    /* VERIFICA SI EL RETIRO DE LA POLIZA ACTUAL HA SIDO EFECTUADO */
    BEGIN
      SELECT REN_FCHA_NVDAD, REN_NMRO_CRTFCDO
        INTO FECHA_RETIRO, CRTFCDO
        FROM RSGOS_RCBOS_NVDAD
       WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
         AND REN_NMRO_ITEM = :SOLICITUD
         AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
         AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
         AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
         AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
         AND REN_FCHA_NVDAD =
             (SELECT MAX(REN_FCHA_NVDAD)
                FROM RSGOS_RCBOS_NVDAD REN
               WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                 AND REN_NMRO_ITEM = :SOLICITUD
                 AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
                 AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                 AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                 AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_RETIRO
                 AND REN_NMRO_ITEM = REN_NMRO_ITEM);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('El retiro de la solicitud para la póliza actual no se encuentra registrado. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END;
    
    -- VERIFICA QUE NO ESTE ASEGURADA MANTIS 42469 GGM. 27/01/2016 PORQUE ASI ENCUENTRE LE RETIRO CON LA ANTERIOR POLIZA DEBE CONSULTAR QUE NO ESTE ASEGURADA
    SELECT COUNT(8)
      INTO EXISTE_ASEG
      FROM RSGOS_VGNTES
     WHERE RVI_NMRO_ITEM = :SOLICITUD;
     
    IF NVL(EXISTE_ASEG,0) > 0 THEN
    	 MOSTRAR_MENSAJE('El retiro de la solicitud NO se encuentra registrado. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END IF;

    
    /*TRAE LA FECHA DE INGRESO DEL RIESGO */
    BEGIN
    	
    	FECHA_INGRESO := fecha_ingreso_seg(:SOLICITUD,:SES.SES_NMRO_PLZA,:PARAMETER.P_CODIGO_CLASE, :PARAMETER.P_CODIGO_RAMO,'01');
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('No se encuentra la fecha de ingreso de la solicitud al riesgo. No se puede realizar la Cesión de Contrato.','E',TRUE);
    END;

    	-- SE ELIMINA ESTE CASO YA QUE LUZ MARINA EN CORREO #28269283 DE 20/09/2006 CONFIRMA QUE LA CESION 
    	-- DEBE TOMAR LAS TASAS DE LA NUEVA POLIZA SI ESTA TIENE TASA ESPECIAL O LA DEL AMPARO ACTUAL.    
    /* TRAE LA TASA Y EL TIPO DE TASA DEL RIESGO RETIRADO */
    /*BUSCAR_TASA(TASA,
                TIPO_TASA,
                PORC_DESCUENTO,
                VALOR_ASEGURADO,
                CUOTAS,
                INCLUYE_IVA,
                :NUEVA_AGENCIA,
                MENSAJE);*/                
    ---             
    IF MENSAJE IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    
    /* REALIZA EL INGRESO DEL BASICO A LA NUEVA POLIZA */
    DIA           := TO_CHAR(FECHA_INGRESO, 'DD'); ---  01
    MES           := TO_CHAR(FECHA_INGRESO, 'MM'); ---  03
    AÑO           := TO_CHAR(FECHA_INGRESO, 'YYYY'); ---  2001
    FECHA_NOVEDAD := TO_DATE(DIA || '/' || MES || '/' || AÑO || ' ' ||
                             '01:09:00',
                             'DD/MM/YYYY HH:MI:SS'); --- 01/03/2001 01:09:00
    POLIZA        := :POL.NUEVA_AGENCIA; --- 557
    ENTRO         := 0;
    GO_BLOCK('RAV');
    GO_RECORD('1');
    SYNCHRONIZE;
   
    RECHAZO    := NULL;
    PRIMER     := '01' || :GLOBAL.PERIODO; ---  01032001
    PRIMER_DIA := TO_DATE(PRIMER, 'DDMMYYYY'); ---  01032001
    ULTIMO_DIA := LAST_DAY(PRIMER_DIA); ---  31032001
    DIAS_MES   := TO_NUMBER(TO_CHAR(ULTIMO_DIA, 'DD')); ---  31
    
--    MOSTRAR_MENSAJE('POL: '||POLIZA||' FECHA PD: '||PRIMER_DIA||' FECHA UD: '||ULTIMO_DIA, 'I', FALSE);
    
    certificados(POLIZA,
                 :PARAMETER.P_CODIGO_RAMO,
                 :PARAMETER.P_CODIGO_CLASE,
                 CERTIFICADO,
                 DIAS_MES,
                 PRIMER_DIA,
                 ULTIMO_DIA,
                 MENSAJES,
                 :PARAMETER.P_CODIGO_USUARIO);

    IF MENSAJES IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJES, 'E', TRUE);
    END IF;
    LOOP
      BEGIN	
        PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                  POLIZA,
                  :PARAMETER.P_CODIGO_CLASE,
                  :PARAMETER.P_CODIGO_RAMO,
                  :PARAMETER.P_CODIGO_SUCURSAL,
                  :PARAMETER.P_CODIGO_COMPAÑIA,
                  FECHA_NOVEDAD,
                  :AMP.APR_CDGO_AMPRO,
                  :RVL_CNCPTO_VLOR,
                  0,
                  CERTIFICADO,
                  :NUEVO_VALOR,
                  :GLOBAL.NOVEDAD_INGRESO,
                  ENTRO,
                  :PARAMETER.P_CODIGO_MODULO,
                  MENSAJE,
                  :PARAMETER.P_CODIGO_USUARIO,
                  'SI',
                  'SI',
                  :GLOBAL.PERIODO,
                  null,
                  null,
                  'N');
                  -- SE ELIMINA ESTE CASO YA QUE LUZ MARINA EN CORREO #28269283 DE 20/09/2006 CONFIRMA QUE LA CESION 
    	            -- DEBE TOMAR LAS TASAS DE LA NUEVA POLIZA SI ESTA TIENE TASA ESPECIAL O LA DEL AMPARO ACTUAL.
                  --TIPO_TASA,
                  --TASA);
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;

      EXCEPTION
        WHEN OTHERS THEN
          message('Sale de Novedades' || TO_CHAR(SQLCODE));
      END;
      BEGIN
        CESION_CON(:SOLICITUD,
                   POLIZA,
                   :PARAMETER.P_CODIGO_CLASE,
                   :PARAMETER.P_CODIGO_RAMO,
                   :PARAMETER.P_CODIGO_SUCURSAL,
                   :PARAMETER.P_CODIGO_COMPAÑIA,
                   FECHA_RETIRO,
                   :AMP.APR_CDGO_AMPRO,
                   :RVL_CNCPTO_VLOR,
                   0,
                   CERTIFICADO,
                   :NUEVO_VALOR,
                   :GLOBAL.NOVEDAD_CESION,
                   ENTRO,
                   MENSAJE,
                   :PARAMETER.P_CODIGO_USUARIO,
                   :GLOBAL.PERIODO,
                   :PARAMETER.P_CODIGO_MODULO);
      EXCEPTION
        WHEN OTHERS THEN
          message('Sali de Cesión' || sqlerrm);
      END;
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        EXIT;
      END IF;
      IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
        EXIT;
      ELSE
        ENTRO   := 1;
        RECHAZO := NULL;
        NEXT_RECORD;
      END IF;
    END LOOP;
    :GLOBAL.SOLICITUD := :SOLICITUD;
    /* COBRA LAS PRIMAS DESDE LA FECHA DE RETIRO HASTA EL MES ANTERIOR DEL SIGUIENTE COBRO.*/
    /* ESTE CASO SOLAMENTE PARA LOS RIESGOS CUYO TIPO DE TASA SEA DIFERENTE A LA MENSUAL   */
    COBRO(TIPO_TASA,
          TASA,
          VALOR_ASEGURADO,
          INCLUYE_IVA,
          PORC_DESCUENTO,
          FECHA_RETIRO,
          CERTIFICADO,
          :GLOBAL.PERIODO,
          MENSAJE);
    IF MENSAJE IS NOT NULL THEN
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    
    
    /* ingresar los amparos adicionales si los tiene */
    FECHA           := TRAER_FECHA(:SES_NMRO_PLZA,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   :PARAMETER.P_CODIGO_CLASE,
                                   MENSAJE);
                                   
--    MOSTRAR_MENSAJE('POL: '||:SES_NMRO_PLZA||' FECHA: '||FECHA, 'I', FALSE);
                                       
    :GLOBAL.PERIODO := to_char(fecha, 'MMYYYY');
    OPEN AMPAROS;
    LOOP
      FETCH AMPAROS
        INTO AMPARO, TARIFACION,TIPO_AMPARO;
      IF AMPAROS%NOTFOUND THEN
        EXIT;
      ELSE      
        OPEN VALORES_ANTERIORES(AMPARO);
        ENTRO := 0;
        LOOP
          FETCH VALORES_ANTERIORES
            INTO CONCEPTO, VALOR;
          IF VALORES_ANTERIORES%NOTFOUND THEN
            EXIT;
          ELSE
          	  	-- TOMA LA FECHA DE INGRESO DEL AMPARO
             BEGIN
      	      SELECT REN_FCHA_NVDAD
      	        INTO FECHA_ING_AMPARO
      	        FROM RSGOS_RCBOS_NVDAD
      	       WHERE REN_NMRO_ITEM  = :SOLICITUD
      	         AND REN_CDGO_AMPRO = AMPARO
      	         AND REN_NMRO_PLZA  = :SES_NMRO_PLZA
      	         AND ROWNUM   = 1       --DAP. 11-OCT-2007 Puede tener mas de un registro en historico.
      	         AND REN_TPO_NVDAD  = '01';
             EXCEPTION
        	    WHEN NO_DATA_FOUND THEN
                MOSTRAR_MENSAJE('NO se encontro fecha de ingreso del amparo '||amparo,'e',TRUE);
             END;
    
             IF TARIFACION = 'S' THEN
             	 -- LA FECHA DE INGRESO DEL ANEXO NO PUEDE SER RETROACTIVA
             	 FECHA_ING_AMPARO := PRIMER_DIA;             
             	 
             	 -- SI LA SOLICITUD ESTA SINIESTRADA NO DEBE PERMITIR EL INGRESO DEL ANEXO DE HOGAR. SPPC. 04/10/2012.
             	 If Juridico = 1 THEN
             	 	EXIT;
             	 END IF;
             	 
               IF ENTRO = 0 THEN
                 --MOSTRAR_MENSAJE('2','E',FALSE);
                 -- VALIDA SI LA POLIZA TIENE LA MARCA, SI LA CIUDAD TIENE ASISTENCIA O SI EL DESTINO 
                 -- ES EL VALIDO PARA HOGAR. SI LA VALIDACION SALE CON ERROR NO SE PUEDE INGRESAR
                 -- EL AMPARO DE HOGAR .SPPC. 04/10/2012.
                                 
                 PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                             :GLOBAL.NOVEDAD_INGRESO,
                             :SOLICITUD,
                             POLIZA,
                             :PARAMETER.P_CODIGO_CLASE,
                             :PARAMETER.P_CODIGO_RAMO,
                             AMPARO,
                             FECHA_ING_AMPARO,
                             CERTIFICADO,
                             CONCEPTO,
                             VALOR,
                             :PARAMETER.P_CODIGO_COMPAÑIA,
                             :PARAMETER.P_CODIGO_SUCURSAL,
                             TIPO_AMPARO,
                             RECHAZO,
                             MENSAJE,
                             :PARAMETER.P_CODIGO_MODULO,
                             :PARAMETER.P_CODIGO_USUARIO,
                             MENSAJE_INF,
                             V_ASEGURADO,
                             'N',
                             :SES_DSTNO_INMBLE,
                             :DIV_PLTCA,
                             'S',
                             null,null); 
                  -- MANTIS 43578  GGM 17/05/2016 SI ES EL CODIGO 73 DONDE LA FECHA DE INGRESO DE HOGAR ES DIFERENTE AL PERIOSO ACTUAL DEBE INFORMAR AL USUARIO PERO SE DEBE HACER LA CESIÓN
                  IF RECHAZO = 73 THEN
                  	RECHAZO := NULL;
                  END IF;                               
                  IF RECHAZO IS NOT NULL THEN
                  	EXIT;
                  END IF;
               END IF;
             	              	             
             END IF;
             -- MANTIS 43578 GGM 17/05/2016 CONFIRMA DIANA MALDONADO QUE EN LA CESION DEBE CONSERVAR LA FECHA DE INGRESO DEL AMPARO DE HOGAR Y SE DEBE INFORMAR AL USUARIO 
             IF TARIFACION = 'S' AND FECHA_INGRESO != FECHA_ING_AMPARO THEN  
             	 IF ENTRO_H = 'N' THEN  
             	   ENTRO_H := 'S'; 
    	           --MOSTRAR_MENSAJE('La fecha de Ingreso del amparo de Hogar es diferente a la fecha del periodo actual  '||FECHA_INGRESO||'  -  '||FECHA_ING_AMPARO,'I',FALSE);
    	           null;
    	           -- se quita el mensaje informativo, según nota del mantis 43578 25/07/2016 GGM. 
    	         END IF;
    	         FECHA_ING_AMPARO := FECHA_INGRESO;
             END IF;      
             
          	 BEGIN
              PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        POLIZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        FECHA_ING_AMPARO,
                        AMPARO,
                        CONCEPTO,
                        0,
                        CERTIFICADO,
                        VALOR,
                        :GLOBAL.NOVEDAD_INGRESO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'SI',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
            END;
            
            BEGIN
              INGRESA_CUOTAS_AMPARO(:SOLICITUD,
                                    :ANT_AGENCIA,
                                    POLIZA,
                                    AMPARO,
                                    :PARAMETER.P_CODIGO_CLASE,
                                    :PARAMETER.P_CODIGO_RAMO,
                                    :GLOBAL.PERIODO);
            EXCEPTION
              WHEN OTHERS THEN
                MENSAJE := SQLERRM;
            END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;

          END IF;
        
        END LOOP;
        CLOSE VALORES_ANTERIORES;
      END IF;
    END LOOP;
    CLOSE AMPAROS;
    /* 
        begin
          select rvi_nmro_plza 
            into poliza 
            from rsgos_vgntes
           where rvi_nmro_item=:solicitud;
                 --mostrar_mensaje(to_char(poliza),'e',false);
        exception
          when no_data_found then
               mostrar_mensaje('no encontro en vigentes s','e',false);
         end;
    */
    GO_BLOCK('AMP');
    GO_RECORD('1');
    GO_BLOCK('SLC');
    :SOLICITUD := :GLOBAL.SOLICITUD;
    DO_KEY('NEXT_ITEM');
    IF MENSAJE IS NULL THEN
      IF :GLOBAL.DESTINO != :SES_DSTNO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_DSTNO_INMBLE = :SES_DSTNO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del destino del inmueble.','E',TRUE);
        END IF;
      END IF;
      IF :GLOBAL.TIPO != :SES_TPO_INMBLE THEN
        UPDATE SLCTDES_ESTDIOS
           SET SES_TPO_INMBLE = :SES_TPO_INMBLE
         WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización del tipo del inmueble.','E',TRUE);
        END IF;
      END IF;
      IF :GLOBAL.DIRECCION != :SES_DRCCION THEN
        UPDATE DIRECCIONES
           SET DI_DIRECCION = :SES_DRCCION,
               DI_DIVPOL_CODIGO = :DIV_PLTCA,
               DI_ESTRTO  = :ESTRTO,
               DI_AREA    = :SES.DI_AREA
         WHERE DI_SOLICITUD = :SOLICITUD;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización de la dirección.','E',TRUE);
        END IF;
      END IF;

      /* Req. 17094 */
      -- INICIO
      SELECT POL_TPOPLZA
        INTO V_TPOPLZA
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SES.SES_NMRO_PLZA;
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('Error en la consulta del tipo de poliza.','E',TRUE);
      END IF;
      IF V_TPOPLZA = 'C' AND :SES_ESTRATEGIA = '3' THEN
      	UPDATE SLCTDES_ESTDIOS
      	   SET SES_ESTRATEGIA = '5'
      	 WHERE SES_NMRO = :SOLICITUD;
      	IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error en la actualización de la estrategia.','E',TRUE);
        END IF;
      END IF;
      -- FIN
      
        --15/10/2021 Luis Felipe Santander Rivero - lsantander@asesoftware.com  - Estcore-4126
		    --Se quintan comentarios debido a que la no actualización de la tabla SLCTDES_ESTDIOS genero errores en SIOS, luego de realizar una cesión de Póliza.
        --Se agrega el manejo de NOTFOUND para ESTCORE-9216
      BEGIN
      	UPDATE SLCTDES_ESTDIOS
          SET SES_NMRO_PLZA = POLIZA
        WHERE SES_NMRO = :SOLICITUD;
        IF SQL%NOTFOUND THEN
        	UPDATE SLCTDES_ESTDIOS
            SET SES_NMRO_PLZA = POLIZA
          WHERE SES_NMRO = (SELECT ARR_SES_NMRO
                            FROM ARRNDTRIOS
                            WHERE ARR_NMRO_SLCTUD = :SOLICITUD);
          END IF;
      EXCEPTION
        WHEN OTHERS THEN 
          MOSTRAR_MENSAJE('Error en la actualización de la póliza.','E',TRUE);
      END;
     

      BEGIN
        PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CESION);
        COMMIT;
        MOSTRAR_MENSAJE('Cesión de Contrato Realizada.', 'I', FALSE);
      EXCEPTION
      	WHEN OTHERS THEN
       	  MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
    ELSE
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
    ENTRO := 0;
  END IF;
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
END;
