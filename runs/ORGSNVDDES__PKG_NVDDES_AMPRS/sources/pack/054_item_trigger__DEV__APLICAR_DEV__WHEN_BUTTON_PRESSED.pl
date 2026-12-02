-- fuente: ORGSNVDDES_CLEAN.fmt L2238-L2287 | WHEN-BUTTON-PRESSED (DEV.APLICAR_DEV)
DECLARE
	TASA    RSGOS_VGNTES_AMPRO.RVA_TSA_AMPRO%TYPE;
	
BEGIN
	UP_VLDAR_DVLCION_PRMAS;
  IF :DEV.DEVOLUCION IS NULL THEN
    MOSTRAR_MENSAJE('No se puede realizar la Devolución de primas. Debe digitar el valor de la devolución.','E',FALSE);
  ELSE
    -- Mantis # 27529 GGM1. 02/07/2014 
    BEGIN
      SELECT NVL(RVA_TSA_AMPRO,0)
	      INTO TASA
	      FROM RSGOS_VGNTES_AMPRO
	     WHERE RVA_NMRO_ITEM = :SOLICITUD
	       AND RVA_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO;
    EXCEPTION
    	WHEN NO_DATA_FOUND THEN
    	  BEGIN
    	    SELECT NVL(RRA.RRA_TSA_AMPRO,0)
	          INTO TASA
	          FROM RSGOS_RCBOS_AMPRO RRA
	         WHERE RRA.RRA_NMRO_ITEM = :SOLICITUD
	           AND RRA.RRA_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
	           AND RRA.RRA_NMRO_PLZA = :SES.SES_NMRO_PLZA
	           AND TRUNC(RRA.RRA_FCHA_MDFCCION) = (SELECT TRUNC(MAX(RRA1.RRA_FCHA_MDFCCION))
                                                   FROM RSGOS_RCBOS_AMPRO RRA1
                                                  WHERE RRA1.RRA_CDGO_AMPRO = RRA.RRA_CDGO_AMPRO
                                                    AND RRA1.RRA_NMRO_ITEM = RRA.RRA_NMRO_ITEM
                                                    AND RRA1.RRA_NMRO_PLZA = RRA.RRA_NMRO_PLZA);
    	  EXCEPTION
    	  	WHEN NO_DATA_FOUND THEN
    	      MOSTRAR_MENSAJE('No puede realizar la devolución, el riesgo no esta asegurado por este amparo,  '||:AMP.APR_CDGO_AMPRO,'E',TRUE);
    	    WHEN OTHERS THEN
    	      MOSTRAR_MENSAJE('1.Error en la consulta de la tasa  '||sqlerrm,'E',TRUE); 
    	  END;
    	WHEN OTHERS THEN
    	  MOSTRAR_MENSAJE('2.Error en la consulta de la tasa  '||sqlerrm,'E',TRUE); 
    END;
	   
	  IF NVL(TASA,0) = 0  THEN
	 	  MOSTRAR_MENSAJE('La tasa del riesgo es cero, No puede realizar devoluciones..','E',TRUE);
	  ELSE
      DEVOLUCION_PRIMAS(:SOLICITUD,:SES.SES_NMRO_PLZA,:PARAMETER.P_CODIGO_CLASE,:PARAMETER.P_CODIGO_RAMO,:DEV.DEVOLUCION);
      HIDE_WINDOW('PAGE_5');
      GO_BLOCK('SLC');
    END IF;
  END IF;
END;
