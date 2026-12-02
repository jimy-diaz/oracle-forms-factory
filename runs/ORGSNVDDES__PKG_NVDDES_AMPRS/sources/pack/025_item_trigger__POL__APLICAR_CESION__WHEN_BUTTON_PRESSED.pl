-- fuente: ORGSNVDDES_CLEAN.fmt L1089-L1170 | WHEN-BUTTON-PRESSED (POL.APLICAR_CESION)
 IF :POL.NUEVA_AGENCIA IS NULL THEN
    MOSTRAR_MENSAJE('No se puede realizar la Cesión del Contrato. Debe digitar la Póliza a la cual se desea pasar el Inmueble.','E',FALSE);
 ELSE
 	  DECLARE
 	  	
 	    /*         MANTIS 0058027
 	         A) Se requiere que el sistema no debe permitir hacer secciones a una póliza nueva, siempre 
 	            y cuando el retiro y expedición de la póliza sea dentro del mismo periodo (únicamente). 
 	         B) No se podrá realizar cesiones a un contrato con anterioridad a la fecha de expedición 
 	            de la póliza, en caso de presentarse riesgos para hacer sección con retroactividad 
 	            (a una póliza nueva) serán estudiados por vía de inducción.
 	         JRIO 19/10/2017          */
 	         
 	  FCHA_EXP_NVPOL   DATE;
 	  FECHA_RETIRO     DATE;
 	  FECHA_PERIODO    DATE;
 	  MENSAJE          VARCHAR2(300);

 	  BEGIN
 	  	
 	  	BEGIN
	      SELECT REN_FCHA_NVDAD
	        INTO FECHA_RETIRO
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
	        MOSTRAR_MENSAJE('El Retiro de la Solicitud para la Póliza '||:SES.SES_NMRO_PLZA||' No se encuentra registrado. No se puede realizar la Cesión de Contrato.','E',TRUE);
	    END;
	
		  BEGIN
		  	SELECT TO_DATE('01'||TO_CHAR(P.POL_FCHA_EXPDCION,'MMYYYY'),'DDMMYYYY')
		      INTO FCHA_EXP_NVPOL
		    FROM PLZAS P
		    WHERE P.POL_NMRO_PLZA = :POL.NUEVA_AGENCIA;
		  EXCEPTION WHEN OTHERS THEN
		  	 MOSTRAR_MENSAJE('ERROR CONSULTANDO FECHA EXPEDICION DE LA NUEVA POLIZA. '||SQLERRM,'E',TRUE);
		     RETURN;
		  END;

      FECHA_PERIODO  := TRAER_FECHA(:SES_NMRO_PLZA,
                                    :PARAMETER.P_CODIGO_RAMO,
                                    :PARAMETER.P_CODIGO_CLASE,
                                    MENSAJE);

  	  IF TO_CHAR(FCHA_EXP_NVPOL,'YYYYMM') = TO_CHAR(FECHA_PERIODO,'YYYYMM') THEN
  	  	
  	  	 IF	TO_CHAR(FECHA_RETIRO,'YYYYMM') = TO_CHAR(FECHA_PERIODO,'YYYYMM') THEN
            CESION_CONTRATO;
            HIDE_WINDOW('PAGE_4');
            GO_BLOCK('SLC');
	       ELSE
	          MOSTRAR_MENSAJE('No se puede realizar cesiones a un contrato con anterioridad al mes de expedición de la póliza nueva o del periodo. Mes Expedición: '||
	                        TO_CHAR(FCHA_EXP_NVPOL,'YYYY/MM')||' Mes Retiro: '||
	                        TO_CHAR(FECHA_RETIRO,'YYYY/MM')||' Mes Periodo: '||
	                        TO_CHAR(FECHA_PERIODO,'YYYY/MM'),'E',TRUE);
	       END IF;
  	  ELSE
  	  	 	CESION_CONTRATO;
          HIDE_WINDOW('PAGE_4');
          GO_BLOCK('SLC');
      END IF;
    END; 	
 	 	    
 END IF;
