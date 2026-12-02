-- fuente: ORGSNVDDES_CLEAN.fmt L449-L471 | WHEN-NEW-BLOCK-INSTANCE (CONTROL)
BEGIN
   DECLARE id_radio  ITEM;
   BEGIN
      id_radio := FIND_ITEM('CONTROL.NOVEDADES');
     
      IF :PARAMETER.P_CODIGO_MODULO = '3' THEN
        Set_Radio_Button_Property(id_radio,'INGRESO',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'RETIRO',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'CAMBIO_INMUEBLE',ENABLED,PROPERTY_FALSE); 
        Set_Radio_Button_Property(id_radio,'DEVOLUCION_PRIMAS',ENABLED,PROPERTY_FALSE);
        Set_Radio_Button_Property(id_radio,'CESION_CONTRATOS',ENABLED,PROPERTY_FALSE);  
        Set_Radio_Button_Property(id_radio,'REINGRESO',ENABLED,PROPERTY_FALSE); 
      ELSE
       Set_Radio_Button_Property(id_radio,'INGRESO',ENABLED,PROPERTY_TRUE);  
       Set_Radio_Button_Property(id_radio,'RETIRO',ENABLED,PROPERTY_TRUE); 
       Set_Radio_Button_Property(id_radio,'CAMBIO_INMUEBLE',ENABLED,PROPERTY_TRUE); 
       Set_Radio_Button_Property(id_radio,'DEVOLUCION_PRIMAS',ENABLED,PROPERTY_TRUE);
       Set_Radio_Button_Property(id_radio,'CESION_CONTRATOS',ENABLED,PROPERTY_TRUE);  
       Set_Radio_Button_Property(id_radio,'REINGRESO',ENABLED,PROPERTY_TRUE); 
      END IF;
   END;
END; 
