-- fuente: ORGSNVDDES_CLEAN.fmt L204-L263 | WHEN-NEW-FORM-INSTANCE
	/*
FORMA             : ORGSNVDDES
RESPONSABLE       : Ing. Javier A. Paez Cruz - Asesoftware
FECHA MODIFICACION: 19/01/2018
DESCRIPCION       : Se agrega el procedimiento PRC_GRABA_NOVEDAD, y a su vez se agrega
                    el llamado a dicho procedimiento desde las principales novedades
                    a aplicar.

*/


DECLARE
  MENSAJE VARCHAR2(1000);
BEGIN
 :GLOBAL.SOLICITUD := NULL;
 :GLOBAL.NOVEDAD_INGRESO      := '01';
 :GLOBAL.NOVEDAD_RETIRO       := '02';
 :GLOBAL.NOVEDAD_AUMENTO      := '04';
 :GLOBAL.NOVEDAD_REINGRESO    := '05';
 :GLOBAL.NOVEDAD_DEVOLUCION   := '09';
 :GLOBAL.NOVEDAD_CAMBIO       := '07';
 :GLOBAL.NOVEDAD_MODIFICACION := '03';
 :GLOBAL.NOVEDAD_CESION       := '06';
 :GLOBAL.VALOR_RYR            := 0;
 :global.fecha_canon          := null;
 :GLOBAL.UPD_DIR              := 0;
:GLOBAL.FECHA := NULL;
 DEFAULT_VALUE('0','GLOBAL.SOLICITUD');
   SET_WINDOW_PROPERTY(FORMS_MDI_WINDOW,TITLE,'BOLIVAR SOFT');
   SET_WINDOW_PROPERTY(FORMS_MDI_WINDOW,WINDOW_STATE,MAXIMIZE);
   SET_WINDOW_PROPERTY('ROOT_WINDOW',WINDOW_STATE,MAXIMIZE);
   PRESENTACION;
   GO_BLOCK('CPL');
   EXECUTE_QUERY;
   GO_BLOCK('AMP');
   EXECUTE_QUERY;
   GO_ITEM('NOVEDADES');
   :SLC.CHK_IVA:='N';
   SET_ITEM_PROPERTY('SLC.CHK_IVA',VISIBLE,PROPERTY_FALSE);


END;

/* CGGN$CALL_GENERATOR_CODE */
/* Execute the WHEN-NEW-FORM-INSTANCE code that was created by Forms */
/*   Generator                                                       */
BEGIN
  BEGIN
    CG$WHEN_NEW_FORM_INSTANCE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
