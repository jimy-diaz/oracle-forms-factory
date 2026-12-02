-- fuente: ORGSNVDDES_CLEAN.fmt L1355-L1367 | WHEN-BUTTON-PRESSED (DRC2.APLICAR)
 IF :DRC2.DIRECCION IS NULL THEN
    MOSTRAR_MENSAJE('No se puede realizar la modificación de Datos. Debe digitar la Dirección del Nuevo Inmueble.','E',FALSE);
 ELSE
    CAMBIO_DIRECCION;
    HIDE_WINDOW('PAGE_2');
    GO_BLOCK('SLC');
    DO_KEY('NEXT_ITEM');
    GO_BLOCK('SLC');
 END IF;
