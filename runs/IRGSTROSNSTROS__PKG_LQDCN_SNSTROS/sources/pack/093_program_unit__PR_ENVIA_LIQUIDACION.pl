-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10901-L11516 | PR_ENVIA_LIQUIDACION
PROCEDURE PR_ENVIA_LIQUIDACION IS

BEGIN
  DECLARE
    MENSAJE           VARCHAR2(100);
    MENOR_VLOR        NUMBER(18, 2);
    DEDUCIBLE         NUMBER(18, 2);
    TPO_LQDCION       VARCHAR2(4);
    DESDE             DATE;

  BEGIN
    TPO_LQDCION := '04';									 													 
    
    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      :VSN.DRV_VLOR1 := :VSN.DRV_VLOR1 + :VSN.DRV_VLOR2;
      :VSN.DRV_VLOR2 := 0;
      :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 + :VSN.DRV_DIAS2;
      IF :GLOBAL.VLDO = 'N' THEN 
	      IF TO_CHAR(:DVA_FCHA_MRA, 'DD') = '01' THEN
	        :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
	      ELSE
	        IF :VSN.DRV_FCHA_DSDE1 != :VSN.DRV_FCHA_DSDE2 THEN
	          IF :VSN.DRV_FCHA_HSTA2 < :VSN.DRV_FCHA_DSDE1 THEN
	            :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE2;
	          ELSE
	            :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA2;
	          END IF;
	        END IF;
	      END IF;
	    END IF;  
      :VSN.DRV_FCHA_HSTA2 := NULL;
      :VSN.DRV_FCHA_DSDE2 := NULL;
    END IF;
   
    -- Se incluye la validación para los fraccionados porque estaba tomado 59 dias. Pruebas pagos anticipados GGM. 04/02/2013
    -- Lo reportaron para los siniestros fraccionados
    IF :VSN.DRV_DIAS1 = 30 AND :VSN.DRV_DIAS2 = 0 AND
       :VSN.DRV_FCHA_HSTA1 - :VSN.DRV_FCHA_DSDE1 > 30 THEN
      IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '01' THEN
        :VSN.DRV_FCHA_HSTA1 := :VSN.DRV_FCHA_HSTA1 - 1;
      END IF;
    END IF;
    
    --UP_VLDAR_RGSTRO_SNSTRO;
    
 /*   IF :GLOBAL.VLDO = 'S' THEN
    	:DRV_FCHA_HSTA1    := TRUNC(LAST_DAY(:DVA_FCHA_MRA));
    	:VSN.DRV_DIAS1 		:= (:DRV_FCHA_HSTA1 - :DRV_FCHA_DSDE1) + 1;			
    END IF;	*/

    IF :VSN.DRV_VLOR1 = :VSN.DRV_VLOR2 THEN
      IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN
        IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR1;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                           :DRV_FCHA_DSDE1,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE1;
            ELSE
              IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE1;
              END IF;
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, DESDE, MENSAJE);
            END IF;
          ELSE
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            DESDE      := :DRV_FCHA_DSDE1;
          END IF;
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días','E', TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
         
          --Se espera respuesta para saber si se quita esta condición
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/


					--mostrar_mensaje(' 1  '||DESDE||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false);  
    	        
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA1,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
        
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        END IF;
      END IF;
      IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN
        IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN
          MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR2;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                           :DRV_FCHA_DSDE2,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE2;
            ELSE
              IF :DRV_FCHA_HSTA2 < ADD_MONTHS(:DRV_FCHA_DSDE2, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE2, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE2;
              END IF;
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          END IF;
        
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días','E',TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
         /* IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
--mostrar_mensaje('21  '||DESDE||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);              
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA2,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro', 'E', TRUE);
        END IF;
      END IF;
    ELSE
      IF :VSN.DRV_FCHA_DSDE1 IS NOT NULL AND :VSN.DRV_VLOR1 > 0 THEN
        IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
          IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
            MENOR_VLOR := :VSN.DRV_VLOR1;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          END IF;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR1;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA1 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA1 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                           :DRV_FCHA_DSDE1,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE1;
            ELSE
              IF :DRV_FCHA_HSTA1 < ADD_MONTHS(:DRV_FCHA_DSDE1, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE1, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE1;
              END IF;
            
              :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS1 := FU_RESTA_MES30(:DRV_FCHA_HSTA1,
                                         :DRV_FCHA_DSDE1,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE1;
          END IF;
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;
      
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días', 'E', TRUE);
          END IF;
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PEOR NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
          -- MANTIS 42975 GGM 26/02/2015
          IF TO_CHAR(:DRV_FCHA_HSTA1,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA1) = 'S' THEN
          	IF TO_CHAR(:DVA_FCHA_MRA,'DD') IN ('29') THEN
          		:DRV_FCHA_HSTA1 := :DRV_FCHA_HSTA1 + 1;
          	ELSIF TO_CHAR(:DVA_FCHA_MRA,'DD') = '30' THEN
          	   :DRV_DIAS1 := :DRV_DIAS1 + 1;
            END IF;
          END IF;
--mostrar_mensaje(' 3  '||DESDE||' '||:DRV_FCHA_HSTA1||' '||:DRV_DIAS1,'i',false); 
    	             
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA1,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS1,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
        
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        END IF;
      END IF;
    
      --RE OJO DAP. SOLO PARA LOS QUE SON RETIRADOS Y ADEMAS FGRACCIONADOS.
      IF :VSN.DRV_FCHA_DSDE2 IS NULL AND
         TO_CHAR(:DVA_FCHA_MRA, 'DD') <> '01' AND :GLOBAL.RETIRO = 'S' THEN
        :VSN.DRV_FCHA_DSDE2 := :DVA_FCHA_MRA;
        BEGIN
          :VSN.DRV_FCHA_HSTA2 := FECHA_RETIRO_SEG(:DVA_NMRO_SLCTUD,
                                                  :DVA_NMRO_PLZA,
                                                  :DVA_CLSE_PLZA,
                                                  :DVA_RAM_CDGO,
                                                  '01') - 1;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo ' || SQLERRM,'e',TRUE);
        END;
      END IF; --HASTA AQUI DAP. REOJO.
      
      -- SEGUN MANTIS 1982 - PARA LA SOLICITUD 4477859 CUMPLE LOS 3 IFS Y ASIGNA MENOR_VLOR := :VSN.DRV_VLOR1 QUE ES 398338
      -- PERO LO CORRECTO ES QUE ASIGNE MENOR_VLOR := :VSN.DRV_VLOR2 QUE SON 408718 QUE ES EL VALOR DE JUNIO
      -- Y DEJA AMBAS LIQUIDACIONES CON EL MISMO VALOR, SE VALIDA QUE SI :VSN.DRV_VLOR1 ES MENOR A :VSN.DRV_VLOR2 TOME EL VALOR DE :VSN.DRV_VLOR2 
      -- DE LO CONTRARIO QUE TOME EL VALOR :VSN.DRV_VLOR1     -- 11/11/2011  G.G.M.
  
      IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL AND :VSN.DRV_VLOR2 > 0 THEN
        IF :VSN.DRV_VLOR2 >= :VSN.DRV_VLOR_AVSDO THEN
          IF :VSN.DRV_VLOR1 != 0 AND :VSN.DRV_VLOR2 != 0 THEN
          	-- Cambio Mantis 1982
          	IF :VSN.DRV_VLOR1 < :VSN.DRV_VLOR2 THEN
              MENOR_VLOR := :VSN.DRV_VLOR2;
            ELSE
              MENOR_VLOR := :VSN.DRV_VLOR1;
            END IF; 
            --  MENOR_VLOR := :VSN.DRV_VLOR1;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          END IF;
        ELSE
          MENOR_VLOR := :VSN.DRV_VLOR2;
        END IF;
        IF :TAP_TPO_TSA = 'M' THEN
          MENOR_VLOR := MENOR_VLOR / 30;
          IF :DRV_FCHA_HSTA2 > :DVA_FCHA_DSCPCION THEN
            :DRV_FCHA_HSTA2 := :DVA_FCHA_DSCPCION;
          END IF;
          IF :VSN_PRDOS = 2 THEN
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          ELSIF :GLOBAL.CAMBIO_FECHA = 'N' THEN
            IF :GLOBAL.RETIRO = 'S' THEN
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                           :DRV_FCHA_DSDE2,
                                           MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
              DESDE := :DRV_FCHA_DSDE2;
            ELSE
              IF :DRV_FCHA_HSTA2 < ADD_MONTHS(:DRV_FCHA_DSDE2, 1) AND
                 :SNA_DSCRPCION_ESTDO != 'A' THEN
                DESDE := ADD_MONTHS(:DRV_FCHA_DSDE2, 1);
              ELSE
                DESDE := :DRV_FCHA_DSDE2;
              END IF;
              :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2, DESDE, MENSAJE);
              IF MENSAJE IS NOT NULL THEN
                MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
                CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
                PRESENTACION;
              END IF;
            END IF;
          ELSE
            :DRV_DIAS2 := FU_RESTA_MES30(:DRV_FCHA_HSTA2,
                                         :DRV_FCHA_DSDE2,
                                         MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', FALSE);
              CLEAR_FORM(NO_COMMIT, FULL_ROLLBACK);
              PRESENTACION;
            END IF;
            DESDE := :DRV_FCHA_DSDE2;
          END IF;
        
        ELSIF :TAP_TPO_TSA = 'U' THEN
          IF :VSN.DRV_VLOR1 >= :VSN.DRV_VLOR_AVSDO THEN
            MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          ELSE
            MENOR_VLOR := :VSN.DRV_VLOR1;
          END IF;
        
          --         MENOR_VLOR := :VSN.DRV_VLOR_AVSDO;
          :DRV_FCHA_HSTA1 := :DRV_FCHA_DSDE1;
        END IF;
        DEDUCIBLE := DEDUCIBLES(:SNA.SNA_NMRO_ITEM,
                                :SNA.SNA_NMRO_PLZA,
                                :AMS.AMS_CDGO_AMPRO,
                                :SNA.SNA_CLSE_PLZA,
                                MENOR_VLOR,
                                :PARAMETER.P_CODIGO_SUCURSAL,
                                :PARAMETER.P_CODIGO_COMPAÑIA,
                                :SNA.SNA_RAM_CDGO,
                                :SNA_FCHA_AVSO,
                                NULL,
                                MENSAJE);
        IF MENSAJE IS NOT NULL THEN
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;

        MENOR_VLOR := MENOR_VLOR - DEDUCIBLE;    
        IF MENOR_VLOR > 0 THEN
        
          IF :DRV_DIAS1 > 60 THEN
            MOSTRAR_MENSAJE('Error va una liquidación pagando más de 60 días', 'E', TRUE);
          END IF;
        
          -- G.G.M 17/08/2011 SE INGRESA EL IF PARA VALIDAR QUE SI CAMBIAN LA FECHA MORA Y NO DAN ENTER NO DEJE GRABAR EL SINIESTRO
          -- EL CASO DE LA SOLICITUD NRO. 4878494 CAMBIARON LA FECHA DE MORA PERO NO DIERON ENTER Y LA LIQUIDACION QUEDO PAGANDO JULIO Y AGOSTO.
          /*IF DESDE < :DVA_FCHA_MRA THEN
            MOSTRAR_MENSAJE('La fecha desde de la liquidación es menor a la fecha mora. Verifique si cambio la fecha mora dé enter en la fecha Mora..', 'E', TRUE);
          END IF;*/
          BEGIN   
            -- MANTIS 42975 GGM 26/02/2016
          IF TO_CHAR(:DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:DRV_FCHA_HSTA2) = 'S' THEN 
          	IF TO_CHAR(:DVA_FCHA_MRA,'DD') = '29' THEN     	
          	  :DRV_DIAS2 := :DRV_DIAS2 - 1;
          	END IF;
          END IF;
--mostrar_mensaje(' 4  '||DESDE||' '||:DRV_FCHA_HSTA2||' '||:DRV_DIAS2,'i',false);              
          INSERTA_CONCEPTO_LIQUIDACION(:SNA_NMRO_ITEM,
                                       :SNA_PRDO,
                                       :SNA_NMRO_SNSTRO,
                                       DESDE,
                                       :DRV_FCHA_HSTA2,
                                       TPO_LQDCION,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       :DRV_DIAS2,
                                       :DVA_FCHA_MRA,
                                       :SNA_RAM_CDGO,
                                       :AMS_CDGO_AMPRO,
                                       :VSN_CNCPTO_VLOR,
                                       MENOR_VLOR,
                                       MENOR_VLOR,
                                       'G',
                                       :SNA_FCHA_PGO,
                                       MENSAJE);
          IF MENSAJE IS NOT NULL THEN
            MOSTRAR_MENSAJE('No se Realizo la Liquidacion ', 'E', TRUE);
          END IF;
          EXCEPTION
          	WHEN OTHERS THEN
          	  MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
          END;
          INSERTA_CONCEPTO_DEDUCIBLE(:SNA_NMRO_ITEM,
                                     :DVA_FCHA_MRA,
                                     :SNA_RAM_CDGO,
                                     :SNA_NMRO_SNSTRO,
                                     :AMS_CDGO_AMPRO,
                                     :PARAMETER.P_CODIGO_USUARIO,
                                     :VSN_CNCPTO_VLOR,
                                     DEDUCIBLE);
        ELSE
          MOSTRAR_MENSAJE('El valor de la reclamación es menor que el valor del deducible mínimo, por tanto no se generará liquidación para este siniestro','E', TRUE);
        
        END IF;
      END IF;
    END IF;
  END;
END;
