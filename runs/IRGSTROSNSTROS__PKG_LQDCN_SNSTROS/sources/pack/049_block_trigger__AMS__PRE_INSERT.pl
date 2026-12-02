-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5643-L5666 | PRE-INSERT (AMS)
/* CGFK$CLR_FK_ON_INS */
/* Clear foreign key columns if any optional columns are null */

 :AMS_RAM_CDGO     := :SNA_RAM_CDGO;               
 :AMS_NMRO_ITEM    := :SNA_NMRO_ITEM;                
 :AMS_FCHA_MRA     := :SNA_FCHA_SNSTRO;              
 :AMS_NMRO_SNSTRO  := :SNA_NMRO_SNSTRO;               
 IF  :AMS_CDGO_CAUSA  IS NULL THEN
  :AMS_CDGO_CAUSA :=  :SNA_CAUSA_SNSTRO;  
 END IF;               
 :AMS_NMRO_CRTFCDO  := :SNA_NMRO_CRTFCDO;          
 :AMS_VLOR_PGDO     := 0;              
 :AMS_ESTDO         := '02';              
 :AMS_USRIO         := :parameter.p_codigo_usuario;             
 IF :AMS_FCHA_MDFCCION IS NULL THEN 
    :AMS_FCHA_MDFCCION := SYSDATE;             
 END IF;
 IF NOT :System.Form_Status = 'QUERY' THEN
   IF :SNSTRO_DOBLE = 'S' THEN
   	MOSTRAR_MENSAJE('El siniestro esta siendo doblemente reportado','E',TRUE);
   END IF;
 END IF;
