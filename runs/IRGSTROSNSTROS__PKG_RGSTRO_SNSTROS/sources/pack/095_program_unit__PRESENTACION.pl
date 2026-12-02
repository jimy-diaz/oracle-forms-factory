-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14876-L14901 | PRESENTACION
PROCEDURE presentacion IS
BEGIN
  
/***************************************************************************************
*      Deja los datos que entran como parametro dentro de variables de trabajo         *
*      para que puedan ser presentados dentro de la forma                              *
*      Obtiene el codigo de la ciudad a la cual corresponde la sucursal cuyo codigo    *
*      esta entrando como parametro                                                    *
***************************************************************************************/
BOTON_BARRA('resends','AYUDA.OPCION1','Devolución',FALSE);
BOTON_BARRA('assallib','AYUDA.OPCION2','Contrato de Arrendamiento',FALSE);
BOTON_BARRA('money','AYUDA.OPCION3','Liquidación',FALSE);
BOTON_BARRA('hrdatrak','AYUDA.OPCION4','Desocupación',FALSE);
BOTON_BARRA('afsumdtl','AYUDA.OPCION5','Aumentos de Valor Asegurado',FALSE);
BOTON_BARRA('assign','AYUDA.OPCION6','Consulta de cédulas',FALSE);

:b_presentacion.presentacion_compania		  := :parameter.p_nombre_compania;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_forma    		:= :parameter.p_nombre_modulo;
:b_presentacion.presentacion_fecha      	:= TO_CHAR(SYSDATE,'DD-MM-YYYY    HH:MI PM');
:b_presentacion.presentacion_sucursal  		:= :parameter.p_nombre_sucursal;
:b_presentacion.presentacion_usuario   		:= user;
 SET_WINDOW_PROPERTY('ROOT_WINDOW',TITLE,:parameter.p_nombre_transaccion);
END;
