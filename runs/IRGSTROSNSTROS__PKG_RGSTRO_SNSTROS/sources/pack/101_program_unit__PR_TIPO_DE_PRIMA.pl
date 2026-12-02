-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10569-L10589 | PR_TIPO_DE_PRIMA
PROCEDURE PR_TIPO_DE_PRIMA IS

BEGIN
   DECLARE CURSOR C_trfa_ampros_prdcto  IS SELECT  TAP_TPO_TSA 
           FROM  trfa_ampros_prdcto 
           WHERE TAP_CDGO_AMPRO  = :AMS_CDGO_AMPRO AND        
           TAP_RAM_CDGO          = :AMS_RAM_CDGO   AND       
           TAP_SUC_CDGO          = :parameter.p_codigo_sucursal AND       
           TAP_CIA_CDGO          = :parameter.p_codigo_compañia;
   BEGIN
  
     OPEN C_trfa_ampros_prdcto;  
     FETCH  C_trfa_ampros_prdcto    INTO :AMS.TAP_TPO_TSA;
     IF  C_trfa_ampros_prdcto%NOTFOUND THEN 
        MOSTRAR_MENSAJE('La Tarifa No Existe','I',FALSE);
         :AMS.TAP_TPO_TSA := 'U';
     END IF ;    
   END;

END;
