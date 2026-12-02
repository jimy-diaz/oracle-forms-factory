-- fuente: ORGSNVDDES_CLEAN.fmt L2178-L2195 | WHEN-BUTTON-PRESSED (DIR.SALIR_DIR)
IF :DIR.DI_DIRECCION IS NOT NULL AND :DIR.DI_DIVPOL_CODIGO IS NOT NULL THEN
     BEGIN
	  PRC_GRABA_NOVEDAD(17);
    COMMIT;
    MOSTRAR_MENSAJE('El ingreso de la dirección fue realizada.','E',false);
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
  END;
  HIDE_WINDOW('PAGE_8');
  GO_BLOCK('SLC');
ELSE
  GO_BLOCK('DIR');
  GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
  MOSTRAR_MENSAJE('Debe digitar la dirección del riesgo.','E',true);
END IF;
