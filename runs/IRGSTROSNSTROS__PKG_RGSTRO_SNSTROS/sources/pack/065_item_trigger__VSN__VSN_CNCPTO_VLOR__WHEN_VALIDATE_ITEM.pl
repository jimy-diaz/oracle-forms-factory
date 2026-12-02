-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7175-L7230 | WHEN-VALIDATE-ITEM (VSN.VSN_CNCPTO_VLOR)
DECLARE
	EXISTE        NUMBER;
	EXISTE_P      NUMBER;
	
BEGIN  
	-- POLIZA DE DESEMPLEO 29/01/2018  GGM
  SELECT COUNT(8)
    INTO EXISTE_P
    FROM PLZAS
   WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA
     AND NVL(POL_POLIZA_SIMON,0) = 0;
  IF NVL(EXISTE_P,0) = 0 THEN
    SELECT COUNT(8)
      INTO EXISTE
      FROM VLRES_PRDCTO
     WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
       AND VPR_ESTDO_CNTA = 'R';       
     
	  IF NVL(EXISTE,0) > 0 THEN 
	    MOSTRAR_MENSAJE('La póliza fue expedida en SIMON, no le puede ingresar conceptos de recuperación  ','E',TRUE);
	  END IF;
  END IF;

  IF :MARCA_POLIZA = 'D' THEN
    IF NVL(EXISTE,0) > 0 THEN 
	    MOSTRAR_MENSAJE('La Solicitud tiene póliza de Desempleo, no le puede ingresar conceptos de recuperación  ','E',TRUE);
	  END IF;
  END IF;  
  
   
  PR_DESCRIBE_CONCEPTO;
  IF :GLOBAL.GENERA   = 'N' THEN 
    PR_BUSCA_CONCEPTO_SNSTRO;
    PR_VALIDA_CONCEPTO;
    BEGIN

		  :AMS.SVE_VSN_VLOR_AVSDO :=0;
		  :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
		
		  :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
		   nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
		  :GLOBAL.PRIMER := 'N';
    END;
  END IF;
exception
  when others then
    mostrar_mensaje('Error en vsn_cncpto_vlor  '||sqlerrm,'e',true);  
END;
