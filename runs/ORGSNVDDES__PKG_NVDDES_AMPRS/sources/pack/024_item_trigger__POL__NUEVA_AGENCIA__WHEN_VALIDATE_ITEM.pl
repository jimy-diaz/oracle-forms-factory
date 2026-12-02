-- fuente: ORGSNVDDES_CLEAN.fmt L1040-L1071 | WHEN-VALIDATE-ITEM (POL.NUEVA_AGENCIA)
DECLARE
	 ESTADO_POLIZA	PLZAS.POL_ESTADO_PLZA%TYPE;
	 
BEGIN
	
	
/* TRAER EL NOMBRE DE LA INMOBILIARIA A LA CUAL SE HACE CESION*/
 IF :POL.NUEVA_AGENCIA IS NOT NULL THEN

						IF :ANT_AGENCIA = :NUEVA_AGENCIA THEN
						 MOSTRAR_MENSAJE('No puede realizar la cesión de contratos a la misma agencia.','E',TRUE);
						ELSE
												BEGIN
												
												SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION)PRS_NMBRE, pol_estado_plza
												INTO :POL.DSP_AGNCIA_NUEVA, estado_poliza
												 FROM  PLZAS
												 WHERE POL_NMRO_PLZA = :POL.NUEVA_AGENCIA;
												
																 IF ESTADO_POLIZA != 'V' THEN
																   MOSTRAR_MENSAJE('La póliza a la cual va a a realizar la cesión no se encuentra vigente. No se puede realizar la novedad.','E',TRUE);
																 END IF;
												 
												EXCEPTION 
												  WHEN NO_DATA_FOUND THEN
												    MOSTRAR_MENSAJE('La Póliza digitada no existe.','E',TRUE);
												
												END; 
						END IF;
	END IF;
END;
