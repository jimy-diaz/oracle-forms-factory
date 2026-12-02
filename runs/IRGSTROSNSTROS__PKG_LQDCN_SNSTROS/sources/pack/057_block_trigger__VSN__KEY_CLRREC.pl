-- fuente: IRGSTROSNSTROS_CLEAN.fmt L6844-L6927 | KEY-CLRREC (VSN)
/* Recalcula las los valores avisados y constituidos de los niveles anteriores */

BEGIN
  IF :SYSTEM.RECORD_STATUS = 'INSERT' THEN
    :AMS.SVE_ROWID_VSN := NULL;
  ELSE
    :AMS.SVE_ROWID_VSN := :VSN.ROWID;
  END IF;
  :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
  :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
END;

/* Ejecuta la Funcionalidad estandar */
BEGIN
  clear_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

BEGIN
  IF :AMS.SVE_ROWID_VSN IS NULL THEN
     :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
 
     :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);

     :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
 
     :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);

     :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
 
     :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);

  ELSE
    DECLARE
      CURSOR C IS
        SELECT  nvl(:AMS.AMS_VLOR_AVSDO,0)
              + nvl(VSN_VLOR_AVSDO,0)
          
               ,nvl(:AMS.AMS_VLOR_CNSTTDO,0)
              + nvl(VSN_VLOR_CNSTTDO,0)
        FROM    VLRES_SNSTROS
        WHERE   ROWID = :AMS.SVE_ROWID_VSN;
    BEGIN
      OPEN C;
      FETCH C
      INTO    :AMS.AMS_VLOR_AVSDO
             ,:AMS.AMS_VLOR_CNSTTDO;
      IF C%NOTFOUND THEN
        MOSTRAR_MENSAJE('Ejecute busqueda para desplegar las filas existentes','I', FALSE) ; 
      ELSE
         

        :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
         nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
 
        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
         nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);

        :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
         nvl(:AMS.SVE_VSN_VLOR_AVSDO,0);
 
        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
         nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0);
      END IF;
      CLOSE C;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
