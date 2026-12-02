-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4292-L4372 | POST-QUERY (SNA)
/* CGDV$POPULATE_MEANING */
/* Populate non-base table field to display domain meaning */
BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_SNSTRO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                    /* MOD: Value to be validated      */
     ,:SNA.MEAN_SNA_ESTDO_SNSTRO    /* MOD: Domain meaning             */
     ,'ESTADO_SINIESTRO'        );  /* IN : Reference codes domain     */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_SNA_ESTDO_SNSTRO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_PGO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                    /* MOD: Value to be validated      */
     ,:SNA.MEAN_SNA_ESTDO_PGO    /* MOD: Domain meaning             */
     ,'ESTADO_SINIESPAGO'        );  /* IN : Reference codes domain     */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_SNA_ESTDO_PGO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
/* CGFK$QRY_LOOKUP_DATA */
/* Query lookup data for the foreign key(s) */
BEGIN
  BEGIN
    CGFK$CHK_SNA_SNA_CAS_FK(
      TRUE);  /* IN : Is the trigger item level?                       */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      message('Error: This Causa,Ramo does not exist');
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
IF :DRV_FCHA_AVISO IS NULL THEN
   :DRV_FCHA_AVISO := :SNA_FCHA_AVSO;
ELSE
   :SNA_FCHA_AVSO :=   :DRV_FCHA_AVISO; 
END IF;
:DVA_CLSE_PLZA  := :SNA_CLSE_PLZA;
:DVA_CLSE_PLZA  := :SNA_CLSE_PLZA;
:DVA_NMRO_PLZA  := :SNA_NMRO_PLZA;
:DVA_RAM_CDGO   := :SNA_RAM_CDGO;

BEGIN
  DECLARE
   MENSAJE VARCHAR2(50); 
   PRDO    VARCHAR2(6);
   BEGIN
	  -- GGM. 13/03/2012 PAGOS ANTICIPADOS
    -- :SNA_FCHA_PGO :=  FU_BUSCAR_FCHA_PGO(:SNA_FCHA_AVSO,:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO ,MENSAJE,PRDO );
     BEGIN
       :SNA_FCHA_PGO := PKG_SINIESTROS.FUN_FCHA_PAGO(:SNA_NMRO_PLZA,:SNA_CLSE_PLZA,:SNA_RAM_CDGO,PRDO);
     EXCEPTION
   	   WHEN OTHERS THEN
   	     MOSTRAR_MENSAJE('Error en la  consulta de la fecha de pago.'||sqlerrm,'e',true);
     END;
     :SNA_PRDO := PRDO;
     IF :SNA_FCHA_PGO IS NULL THEN
        MOSTRAR_MENSAJE('No encontro fecha de pago.'||sqlerrm,'e',true);
     END IF;
   END;
END;
