-- fuente: ORGSNVDDES_CLEAN.fmt L1653-L1730 | WHEN-VALIDATE-ITEM (RAV.FECHA_NVDAD)
IF :FECHA_NVDAD IS NULL THEN
   MOSTRAR_MENSAJE('Ingrese la fecha de la Novedad.','E',TRUE);
END IF;
DECLARE
 DIA VARCHAR2(2);
 MES_N  NUMBER;
 MES_N1  NUMBER;
 V_FECHA DATE;
 MENSAJE           VARCHAR2(100);
 V_EXIST_RG        NUMBER;
BEGIN
	--BREAK;
-- BICC - 12/02/2016 -- Adicione esta validación que no permite ingresar novedades anteriores a la del canon
  IF :rav.rvl_cncpto_vlor = '01' THEN
  	 :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd');
  END IF;
--  message('global.fecha_canon=' || :global.fecha_canon);
	IF :SES.SES_FCHA_INGRSO IS NOT NULL THEN
		IF :FECHA_NVDAD < :SES.SES_FCHA_INGRSO THEN
       MOSTRAR_MENSAJE('La fecha de la novedad no puede ser menor a la del canón '||to_char(:SES.SES_FCHA_INGRSO,'dd/mm/yyyy'),'E',TRUE);
       RETURN;		
		END IF;
	ELSE
	  IF :rav.rvl_cncpto_vlor != '01' THEN		-- BICC -- Si el concepto no es el canon, valida que la fecha no sea retroactiva al mismo
       IF :global.fecha_canon is not null THEN
       	  IF trunc(:rav.FECHA_NVDAD) < to_date(:global.fecha_canon,'yyyymmdd') THEN
             MOSTRAR_MENSAJE('La fecha de la novedad no debe ser menor a la del canón '||to_char(v_fecha,'dd/mm/yyyy'),'E',TRUE);
             RETURN;
          END IF;
       ELSE 
          V_FECHA := TRAER_FECHA(:SES_NMRO_PLZA,
                                 :PARAMETER.P_CODIGO_RAMO,
                                 :PARAMETER.P_CODIGO_CLASE,
                                 MENSAJE);
		      IF :FECHA_NVDAD < V_FECHA THEN
             MOSTRAR_MENSAJE('La fecha de la novedad no debe ser menor a la del canón '||to_char(v_fecha,'dd/mm/yyyy'),'E',TRUE);
             RETURN;		
		      END IF;
		   END IF;
    END IF;
  END IF;
-- BICC - 12/02/2016
  DIA := SUBSTR(TO_CHAR(:FECHA_NVDAD),1,2);
  IF DIA != '01' THEN
     MOSTRAR_MENSAJE('El día de la fecha de la novedad debe ser 01.','E',TRUE);
     RETURN;
  END IF;
  IF TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYY')) < (TO_NUMBER(TO_CHAR(SYSDATE,'YYYY'))-1) THEN
    MOSTRAR_MENSAJE('La fecha de la novedad es menor a la permitida para el período.','E',TRUE);
  END IF;
  
  MES_N  := TO_NUMBER(TO_CHAR(:FECHA_NVDAD,'YYYYMM'));
  MES_N1 := TO_NUMBER(TO_CHAR(ADD_MONTHS(SYSDATE,1),'YYYYMM')); 
  IF MES_N > MES_N1 THEN 
  	 MOSTRAR_MENSAJE('La fecha de la novedad es mayor a la permitida para el período.','E',TRUE);
  	 RETURN;
  END IF;	
  
  IF :FECHA_NVDAD < (ADD_MONTHS(SYSDATE,-12)) THEN
    MOSTRAR_MENSAJE('V.La fecha de la novedad no puede ser menor a doce meses '||:APR_CDGO_AMPRO||' '||:RVL_CNCPTO_VLOR,'E',TRUE);
  END IF;

-- JRIO 06/06/2019 VALIDA FECHA DE NOVEDAD PARA INGRESO CUOTA DE ADMIN
-- PARA QUE NO SEA DIFERENTE DEL MES DEL PERIODO
  SELECT COUNT(9)
    INTO V_EXIST_RG
  FROM RSGOS_VGNTES RG
  WHERE RG.RVI_NMRO_ITEM = :SOLICITUD;
  IF V_EXIST_RG > 0 THEN
	  IF :CONTROL.NOVEDADES = '01' AND :RAV.RVL_CNCPTO_VLOR = '02' 
			 AND TO_CHAR(:FECHA_NVDAD,'YYYYMMDD') <> :GLOBAL.FECHA_PERIODO THEN
			    MOSTRAR_MENSAJE('La Fecha de Novedad No Puede Ser Diferente a la Fecha del Periodo.','E',TRUE);
	  END IF;
	END IF;
-- FIN JRIO
END;
