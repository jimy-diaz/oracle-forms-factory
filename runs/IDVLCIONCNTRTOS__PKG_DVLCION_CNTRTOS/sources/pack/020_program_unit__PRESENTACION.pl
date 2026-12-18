-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L2540-L2566 | PRESENTACION
PROCEDURE presentacion IS
BEGIN
  
/***************************************************************************************
*      Deja los datos que entran como parametro dentro de variables de trabajo         *
*      para que puedan ser presentados dentro de la forma                              *
*      Obtiene el codigo de la ciudad a la cual corresponde la sucursal cuyo codigo    *
*      esta entrando como parametro                                                    *
***************************************************************************************/
SET_MENU_ITEM_PROPERTY('AYUDA.SPR1',VISIBLE,PROPERTY_FALSE);
BOTON_BARRA('resends','AYUDA.OPCION1','Autorización',TRUE);
BOTON_BARRA('FNDCLEAR','AYUDA.OPCION2','Consulta Suspención',TRUE);
BOTON_BARRA('afsave','AYUDA.OPCION3','FORMA',FALSE);
BOTON_BARRA('afsave','AYUDA.OPCION4','FORMA',FALSE);
BOTON_BARRA('afsave','AYUDA.OPCION5','FORMA',FALSE);


:b_presentacion.presentacion_compania		  := :parameter.p_nombre_compania;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_forma    		:= :parameter.p_nombre_modulo;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_sucursal  		:= :parameter.p_nombre_sucursal;
:b_presentacion.presentacion_usuario   		:= user;
 SET_WINDOW_PROPERTY('ROOT_WINDOW',TITLE,:parameter.p_nombre_transaccion);
END;
