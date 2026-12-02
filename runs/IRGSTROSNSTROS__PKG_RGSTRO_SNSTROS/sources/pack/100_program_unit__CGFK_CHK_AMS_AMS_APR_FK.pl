-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9360-L9396 | CGFK$CHK_AMS_AMS_APR_FK
/* CGFK$CHK_AMS_AMS_APR_FK */
PROCEDURE CGFK$CHK_AMS_AMS_APR_FK(
   P_FIELD_LEVEL IN BOOLEAN) IS  /* Is the trigger item level? */
/* Validate foreign key value/query lookup data. */
BEGIN
  DECLARE
    CURSOR C IS
      SELECT APR.APR_TPO_AMPRO
            ,APR.APR_DSCRPCION,
             APR.APR_TPO_AMPRO
      FROM   AMPROS_PRDCTO APR
      WHERE  APR.APR_CDGO_AMPRO = :AMS.AMS_CDGO_AMPRO
      AND    APR.APR_RAM_CDGO = :AMS.AMS_RAM_CDGO
      AND    APR.APR_ESTDO_AMPRO = 'V';
  BEGIN
    IF :AMS.AMS_CDGO_AMPRO IN ('02','03') THEN
      MOSTRAR_MENSAJE('Este amparo no se encuentra vigente para generar siniestro','E',TRUE);
    ELSE
      OPEN C;
      FETCH C
      INTO   :AMS.DSP_APR_TPO_AMPRO
            ,:AMS.DSP_APR_DSCRPCION
            ,:AMS.TPO_AMPRO;
      IF C%NOTFOUND THEN
         :AMS.AMS_CDGO_AMPRO := NULL;
         MOSTRAR_MENSAJE('El Amparo no Existe','E',TRUE); 
      END IF;
      CLOSE C;
    END IF;
  EXCEPTION
  
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
