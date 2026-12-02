-- fuente: ORGSNVDDES_CLEAN.fmt L13964-L14085 | UP_VLDAR_DVLCION_PRMAS
PROCEDURE UP_VLDAR_DVLCION_PRMAS IS
  V_VLOR_PRMA 	   NUMBER (16, 2);
  V_FCHA_INGRSO_CP DATE;
  V_TNE_SNSTRO_CP  NUMBER;
  V_FCHA_RTRO_CP   DATE;
	N 						   NUMBER;
BEGIN
	-- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-128 - DEVOLUCIONES DE PRIMA
  -- %author Ing. Darwin Serrano - dserrano@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 07/02/2023 - Darwin Serrano (Asesoftware) - 1.0   - Se inlcuye logica para validar las DEVOLUCIONES DE PRIMAS
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
  
	IF :AMP.APR_CDGO_AMPRO = '13' THEN
		IF :DEV.DEVOLUCION < 1 THEN
  	  MOSTRAR_MENSAJE('No se puede registrar la devolución, el valor ingresado es menor a 1 peso.','E',TRUE); 
    END IF;	
		BEGIN
				SELECT RVL_PRIMA_NETA
				  INTO V_VLOR_PRMA
					FROM RSGOS_VGNTES_AVLOR
					WHERE rvl_cdgo_ampro = :AMP.APR_CDGO_AMPRO
					AND rvl_cncpto_vlor  = :RAV.RVL_CNCPTO_VLOR
					AND RVL_NMRO_ITEM    = :SLC.SOLICITUD
					AND RVL_NMRO_PLZA    = :SES.SES_NMRO_PLZA
					AND RVL_RAM_CDGO     = :PARAMETER.P_CODIGO_RAMO
					AND RVL_CLSE_PLZA    = :PARAMETER.P_CODIGO_CLASE;
		EXCEPTION
			WHEN NO_DATA_FOUND THEN
				BEGIN
					SELECT REN_VLOR_DFRNCIA 
					  INTO V_VLOR_PRMA        
						FROM RSGOS_RCBOS_NVDAD
					 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
						 AND REN_NMRO_ITEM  = :SLC.SOLICITUD
						 AND REN_NMRO_PLZA  = :SES.SES_NMRO_PLZA
						 AND REN_CLSE_PLZA  = :PARAMETER.P_CODIGO_CLASE
						 AND REN_RAM_CDGO   = :PARAMETER.P_CODIGO_RAMO
						 AND REN_TPO_NVDAD  = '11';--CUOTA DE LA PRIMA DEL AMPARO
				EXCEPTION
					WHEN NO_DATA_FOUND THEN
						V_VLOR_PRMA := 0;
				END;	  
		END;
		
		IF :DEV.DEVOLUCION > V_VLOR_PRMA AND V_VLOR_PRMA <> 0 THEN
			MOSTRAR_MENSAJE('No se puede registrar la devolución, el valor ingresado supera el valor de la prima.','E',TRUE); 
		ELSE
			BEGIN
				SELECT RIVN_FCHA_NVDAD
				  INTO V_FCHA_INGRSO_CP
					FROM RSGOS_VGNTES_NVDDES
					WHERE rivn_cdgo_ampro = :AMP.APR_CDGO_AMPRO
					AND rivn_nmro_item    = :SLC.SOLICITUD
					AND RIVN_NMRO_PLZA    = :SES.SES_NMRO_PLZA
					AND RIVN_RAM_CDGO     = :PARAMETER.P_CODIGO_RAMO
					AND RIVN_CLSE_PLZA    = :PARAMETER.P_CODIGO_CLASE
					AND rivn_tpo_nvdad    = '01';
			EXCEPTION		
				WHEN NO_DATA_FOUND THEN
					BEGIN
						SELECT REN_FCHA_NVDAD 
						  INTO V_FCHA_INGRSO_CP        
							FROM RSGOS_RCBOS_NVDAD
						 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
						   AND REN_NMRO_ITEM   = :SLC.SOLICITUD
							 AND REN_NMRO_PLZA   = :SES.SES_NMRO_PLZA
							 AND REN_CLSE_PLZA   = :PARAMETER.P_CODIGO_CLASE
							 AND REN_RAM_CDGO    = :PARAMETER.P_CODIGO_RAMO
							 AND REN_TPO_NVDAD   = '01';
					EXCEPTION
						WHEN NO_DATA_FOUND THEN
							V_FCHA_INGRSO_CP := NULL;
					END;
				
			END;
			IF (TRUNC(SYSDATE) >= TRUNC(ADD_MONTHS(V_FCHA_INGRSO_CP, 12))) AND V_FCHA_INGRSO_CP IS NOT NULL THEN
				MOSTRAR_MENSAJE('No se puede generar la devolución el amparo fue ingresado hace mas de un año.','E',TRUE); 
			ELSE
				BEGIN
					SELECT COUNT(1)
					  INTO V_TNE_SNSTRO_CP
					  FROM AVSOS_SNSTROS  B, AMPROS_SNSTROS C 
				   WHERE B.SNA_NMRO_SNSTRO  = C.AMS_NMRO_SNSTRO
             AND B.SNA_NMRO_ITEM    = C.AMS_NMRO_ITEM
             AND B.SNA_FCHA_SNSTRO  = C.AMS_FCHA_MRA
             AND C.AMS_CDGO_AMPRO   = :AMP.APR_CDGO_AMPRO --'13' Clausula penal
				  	 AND B.SNA_NMRO_ITEM    = :SLC.SOLICITUD
					   AND B.SNA_NMRO_PLZA    = :SES.SES_NMRO_PLZA
					   AND B.SNA_RAM_CDGO     = :PARAMETER.P_CODIGO_RAMO
					   AND B.SNA_CLSE_PLZA    = :PARAMETER.P_CODIGO_CLASE;
				EXCEPTION
					WHEN NO_DATA_FOUND THEN
						NULL;
				END;
				IF V_TNE_SNSTRO_CP > 0 THEN
					MOSTRAR_MENSAJE('No se puede registrar la devolución, la solicitud presenta siniestro.','E',TRUE); 
				ELSE
						V_FCHA_RTRO_CP := FECHA_RETIRO_SEG(P_SOLICITUD => :SLC.SOLICITUD,
		                                        	 P_POLIZA    => :SES.SES_NMRO_PLZA,
		                                        	 P_CLASE     => :PARAMETER.P_CODIGO_CLASE,
		                                        	 P_RAMO      => :PARAMETER.P_CODIGO_RAMO,
		                                        	 P_AMPARO    => :AMP.APR_CDGO_AMPRO);
						IF V_FCHA_RTRO_CP IS NULL THEN
							MOSTRAR_MENSAJE('El amparo de clausula penal no se encuentra retirado, no puede realizar la devolución.', 'E', TRUE);
						END IF;	
				END IF;	
			END IF;	
		END IF;	
	END IF;	
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
 
  
END;
