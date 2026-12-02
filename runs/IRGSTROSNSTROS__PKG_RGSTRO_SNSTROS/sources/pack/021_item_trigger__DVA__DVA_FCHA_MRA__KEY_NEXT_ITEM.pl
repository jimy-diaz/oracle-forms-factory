-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2685-L2755 | KEY-NEXT-ITEM (DVA.DVA_FCHA_MRA)
DECLARE
	EXISTE          VARCHAR2(1);
	ESTA            VARCHAR2(1);
	FECHA_INGRESO   DATE;
	ultima_fecha_mora DATE;
	

BEGIN
	-- Se ingresa validación para dar solución al mantis Nol 5151 para que la fecha de mora no sea menor a la fecha de ingreso GGM. 20/02/2012
	FECHA_INGRESO := TRUNC(FUN_FCHA_INGRSO(:DVA.DVA_NMRO_SLCTUD,:SNA.SNA_NMRO_PLZA,:DVA_CLSE_PLZA,:PARAMETER.P_CODIGO_RAMO,'01'));
	IF TRUNC(:DVA_FCHA_MRA) < FECHA_INGRESO THEN
	  MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a la fecha de Ingreso al seguro','E',TRUE);
	END IF;
	
	IF :DVA_FCHA_MRA < (SYSDATE - 180) THEN
    MOSTRAR_MENSAJE('La Fecha de Mora no Puede ser menor a 6 meses','E',TRUE);
  END IF;
  
  BEGIN
  	 SELECT 'S'
  	   INTO EXISTE
  	  FROM AVSOS_SNSTROS
  	  WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD
  	    AND SNA_FCHA_SNSTRO = :DVA_FCHA_MRA;
  	 MOSTRAR_MENSAJE('El siniestro ya ha sido ingresado. Existe el número de la solicitud y la fecha de mora creados.' ,'E',TRUE);
  EXCEPTION
  	 WHEN NO_DATA_FOUND THEN
  	   null;   
  END;
  
  -- SE DEBE VALIDAR QUE NO PUEDAN INSERTAR UN SINIESTRO CON FECHA DE MORA ANTERIOR. SPPC. 31/10/2023
    select max(a.sna_fcha_snstro)
     into ultima_fecha_mora
      from avsos_snstros a, ampros_snstros m
     where a.sna_nmro_item = :DVA_NMRO_SLCTUD
       and a.sna_nmro_snstro=m.ams_nmro_snstro
       and m.ams_cdgo_ampro='01';
       
    if :DVA_FCHA_MRA <= ultima_fecha_mora then
    	  --:snstro_doble := 'S';
    		MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    		--CLEAR_FORM(no_commit, full_rollback);
    		EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
    end if; 
    
  
  ESTA := PR_VALIDA_PAGO_ANTERIOR(:DVA.DVA_NMRO_SLCTUD,:DVA_FCHA_MRA); 
  IF ESTA = 'S' THEN
    MOSTRAR_MENSAJE('El rango de la fecha ya ha sido pagado en otro siniestro','E',TRUE);
    CLEAR_FORM(no_commit, full_rollback);
  END IF;		
  	
  IF :SYSTEM.RECORD_STATUS = 'INSERT' AND :GLOBAL.YA_GENERO = 'N' THEN
    :GLOBAL.SUMAR := 'N';
    PR_BUSCAR_RSGOS_VGNTES; 
    :GLOBAL.SUMAR := 'S';
    :GLOBAL.CAMBIO_FECHA := 'N';
    NEXT_ITEM;
  ELSE
    IF :ANT_FCHA_MRA != :DVA_FCHA_MRA THEN
      :GLOBAL.SUMAR := 'N';
      :GLOBAL.CAMBIO_FECHA := 'S';
      
      PR_BUSCAR_RSGOS_VGNTES_DIF_MRA; 
      :GLOBAL.SUMAR := 'S';
      END IF;
      NEXT_ITEM;
   END IF;
END;
