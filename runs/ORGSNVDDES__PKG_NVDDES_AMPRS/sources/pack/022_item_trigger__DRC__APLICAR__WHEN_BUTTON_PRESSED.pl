-- fuente: ORGSNVDDES_CLEAN.fmt L978-L988 | WHEN-BUTTON-PRESSED (DRC.APLICAR)
 IF :DRC.DIRECCION IS NULL THEN
    MOSTRAR_MENSAJE('No se puede realizar el Cambio de Inmueble. Debe digitar la Dirección del Nuevo Inmueble.','E',FALSE);
 ELSE
    CAMBIO_INMUEBLE;
    HIDE_WINDOW('PAGE_3');
    GO_BLOCK('SLC');
 END IF;
