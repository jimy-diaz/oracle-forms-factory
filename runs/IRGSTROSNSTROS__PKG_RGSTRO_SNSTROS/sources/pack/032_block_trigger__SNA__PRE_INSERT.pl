-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3912-L3991 | PRE-INSERT (SNA)
DECLARE
	
	V_FECHA     DATE;
	CERTIFICADO NUMBER(10);
	
BEGIN
  IF NOT :System.Form_Status = 'QUERY' THEN
    IF :SNSTRO_DOBLE = 'S' THEN
  	  MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
    END IF;
  END IF;

  IF :SNA_VLOR_AVSDO = 0 AND :SNA_VLOR_CNSTTDO= 0 THEN 
    MOSTRAR_MENSAJE('No Puede Crear un Siniestro con Valores en Cero','E',TRUE); 
  END IF;   

  IF :SNA_NMRO_SNSTRO IS NULL THEN
   	BEGIN
     ACT_CONSEC;
   	EXCEPTION
   		WHEN OTHERS THEN
   		 MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
   	END;

   END IF;

   :SNA_NMRO_ITEM        := :DVA_NMRO_SLCTUD;              
   IF :SNA_CAUSA_SNSTRO IS NULL THEN
      :SNA_CAUSA_SNSTRO  := '01';
   END IF ;                
   
  IF :DVA_NMRO_PLZA IS NOT NULL THEN
    :SNA_NMRO_PLZA        := :DVA_NMRO_PLZA;          
    :SNA_CLSE_PLZA        := :DVA_CLSE_PLZA;               
    :SNA_RAM_CDGO         := :DVA_RAM_CDGO;           
  END IF; 
  :SNA_FCHA_ESTDO       := :SNA_FCHA_AVSO;          
  :SNA_FCHA_SNSTRO      := :DVA_FCHA_MRA;           
  :SNA_VLOR_PGDO        := 0;             
  :SNA_ESTDO_SNSTRO     := '01';   
  :SNA_ESTDO_PGO        := '00';           
  :SNA_VLOR_GSTOS       := 0;          
  :SNA_VLOR_SLVMNTO_RCBRO := 0;        
  :SNA_NMRO_ITEM        := :DVA_NMRO_SLCTUD;   

   BUSCAR_CERTIFICADO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,CERTIFICADO);        
   :SNA_NMRO_CRTFCDO     := CERTIFICADO ;      
   :SNA_USRIO            := :parameter.p_codigo_usuario;         
   :SNA_FCHA_MDFCCION    := SYSDATE;           
   :SNA_FCHA_ULTMO_PGO   := null;          
   :SNA_DSCRPCION_ESTDO  := null;       
   IF (:DRV_VLOR1 IS NOT NULL AND :DRV_VLOR2 IS NOT NULL ) AND (:DRV_VLOR1<>:DRV_VLOR2)
    and (:DRV_VLOR1<>0 and :DRV_VLOR2<>0) THEN
    /*SI ENTRA POR ACA QUIERE DECIR QUE HUBO AUMENTO DE VALOR ASEGURADO Y PRIMERO INSERTA EL*/
    /*VALOR DEL PRIMER MES*/
     :SNA.SNA_DSCRPCION_ESTDO := 'A';
   END IF;
   :SNA_TPO_CBRNZA    := 'C';
   :SNA_TPOID_CBRDOR  := NULL;
   :SNA_NMROID_CBRDOR := NULL;

   -- POLIZA DE DESEMPLEO 29/01/2018  GGM
   :SNA_MARCA_POLIZA := :MARCA_POLIZA;
   V_FECHA := PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_FECHA_SINIDES(:DVA_NMRO_SLCTUD);
  
   IF :SNA_MARCA_POLIZA = 'D' AND  :PRDO_CARENCIA = 'SI' THEN
     IF V_FECHA IS NULL OR ROUND(MONTHS_BETWEEN(:DRV_FCHA_AVISO,V_FECHA),0) > 6 THEN
   	   :SNA_MARCA_OPERA_SNSTRO := 'S'; -- SI OPERA PARA SINIESTRO DE DESEMPLEO
   	 ELSE
   	   :SNA_MARCA_OPERA_SNSTRO := 'N';
   	 END IF;
   ELSE
  	 :SNA_MARCA_OPERA_SNSTRO := 'N'; 
   END IF;
   
exception
  when others then
    mostrar_mensaje('Error en pre-insert SNA  '||sqlerrm,'e',true);  
END;
