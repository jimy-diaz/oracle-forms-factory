-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2097-L2118 | PRE-INSERT (DVA)
 :DVA_FCHA_DSCPCION  := null;              
 :DVA_RPRTDO_CBRNZA  := 'N';
 :DVA_USRIO          := :parameter.p_codigo_usuario;                   
 :DVA_FCHA_MDFCCION  := SYSDATE;             
 :DVA_FCHA_ULTMO_PGO := null;   
 :DVA_FCHA_CRTA1     := NULL;
 :DVA_FCHA_CRTA2     := NULL;   
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
   	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF; 

--GO_BLOCK('VSN');
--IF :VSN_CNCPTO_VLOR IS NULL THEN
--  MOSTRAR_MENSAJE('No se ha ingresado los conceptos para el siniestro.','E',TRUE);
--END IF;
--GO_BLOCK('DVA');
