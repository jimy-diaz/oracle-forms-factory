-- fuente: IRGSTROSNSTROS_CLEAN.fmt L1351-L1403 | WHEN-BUTTON-PRESSED (TOOLBAR.DESOCUPA)
DECLARE

LISTA_PARAM ParamList;
AUX_FECHA   DATE; 
PERMISO     VARCHAR2(1);

BEGIN
	PERMISO := FUN_PERMISO_USUARIO(:PARAMETER.P_CODIGO_USUARIO,'IDSCPCION');
	IF PERMISO = 'N' THEN
		presentacion;	
	  GO_ITEM('DVA_NMRO_SLCTUD');
		MOSTRAR_MENSAJE('No existe permiso asignados para esta opción','E',TRUE);
	ELSE
    IF :DVA_FCHA_DSCPCION IS  NOT NULL THEN 
       MOSTRAR_MENSAJE('El Inmueble Ya Fue Desocupado ','I',FALSE);
    ELSE
      LISTA_PARAM:= Get_Parameter_List('LISTA'); 
      IF NOT Id_Null(LISTA_PARAM) THEN 
        Destroy_Parameter_List(LISTA_PARAM); 
      END IF; 
      LISTA_PARAM:= Create_Parameter_List('LISTA');
      Add_Parameter(LISTA_PARAM,'p_codigo_modulo',TEXT_PARAMETER,:PARAMETER.p_codigo_modulo);
      Add_Parameter(LISTA_PARAM,'p_codigo_usuario',TEXT_PARAMETER,:PARAMETER.p_codigo_usuario);
      Add_Parameter(LISTA_PARAM,'p_nombre_modulo',TEXT_PARAMETER,:PARAMETER.p_nombre_modulo);
      Add_Parameter(LISTA_PARAM,'p_codigo_compañia',TEXT_PARAMETER,:PARAMETER.p_codigo_compañia);
      Add_Parameter(LISTA_PARAM,'p_codigo_sucursal',TEXT_PARAMETER,:PARAMETER.p_codigo_sucursal);
      Add_Parameter(LISTA_PARAM,'p_nombre_compania',TEXT_PARAMETER,:PARAMETER.p_nombre_compania);
      Add_Parameter(LISTA_PARAM,'p_nombre_sucursal',TEXT_PARAMETER,:PARAMETER.p_nombre_sucursal);
      Add_Parameter(LISTA_PARAM,'p_permisos',TEXT_PARAMETER,PERMISO);
      IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN
        PR_COMMIT(0);
      END IF;  
      :GLOBAL.SOLICITUD:= :DVA_NMRO_SLCTUD;
      CALL_FORM('IDSCPCION',hide,no_replace,no_query_only,LISTA_PARAM);	
      PRESENTACION;
      GO_ITEM('DVA_NMRO_SLCTUD');
      IF :GLOBAL.FCHA_DSCPCION IS NOT NULL THEN
         AUX_FECHA := TO_DATE(:GLOBAL.FCHA_DSCPCION, 'DD/MM/YYYY');
         :SYSTEM.MESSAGE_LEVEL:= 20;
         :DVA_FCHA_DSCPCION :=AUX_FECHA;
         :SYSTEM.MESSAGE_LEVEL:= 0;
          GO_BLOCK('DVA');
         EXECUTE_QUERY;
       
      END IF;
    END IF;
  END IF;
END;


 
