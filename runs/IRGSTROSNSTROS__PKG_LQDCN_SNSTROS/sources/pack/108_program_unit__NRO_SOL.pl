-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13574-L13617 | NRO_SOL
FUNCTION NRO_SOL (NIT NUMBER, TIP VARCHAR, SES NUMBER) RETURN NUMBER IS
NUMSOL NUMBER(10);
PRINCIPAL NUMBER(10);
BEGIN
   BEGIN
   SELECT  ARR_SES_NMRO
     INTO  PRINCIPAL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_SLCTUD = SES;	
EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario principal','I',FALSE);
   END;

  IF PRINCIPAL != SES THEN
   BEGIN
   SELECT  ARR_NMRO_SLCTUD
     INTO  NUMSOL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_IDNTFCCION = NIT
      AND  ARR_TPO_IDNTFCCION = TIP
      AND  ARR_SES_NMRO = PRINCIPAL
      AND  ARR_ESTDO = 'A';	
   EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario cuando son diferentes','I',FALSE);
   END;    
  ELSE
   BEGIN
   SELECT  ARR_NMRO_SLCTUD
     INTO  NUMSOL
     FROM  ARRNDTRIOS
    WHERE  ARR_NMRO_IDNTFCCION = NIT
      AND  ARR_TPO_IDNTFCCION = TIP
      AND  ARR_SES_NMRO = SES
      and  arr_estdo = 'V';
   EXCEPTION
     WHEN  NO_DATA_FOUND 
     THEN mostrar_mensaje('No encontro arrendatario cuando son iguales','I',FALSE);
   END;    
  END IF;     
   RETURN NUMSOL;
END;
