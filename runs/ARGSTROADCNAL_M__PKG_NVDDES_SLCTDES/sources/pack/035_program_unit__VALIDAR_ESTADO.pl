-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L10404-L10453 | VALIDAR_ESTADO
PROCEDURE VALIDAR_ESTADO(FchaMra DATE, Solicitud NUMBER, FchaRcbo DATE,CiaTron NUMBER) IS
   CURSOR CursorRcbo IS
      SELECT DISTINCT EST_NMRO_RCBO, EST_TPO_RCBO, EST_CIA_CDGO
         FROM ESTADO_CTA_RCBOS
         WHERE EST_SLCTUD      =  Solicitud
            AND EST_FCHA_MRA   =  FchaMra
            AND EST_FCHA_MVTO  >= TRUNC(FchaRcbo)
            AND EST_ESTDO_RCBO = 'T'
         ORDER BY TO_NUMBER(EST_CIA_CDGO);
   RegRcbo CursorRcbo%ROWTYPE;
   Estado     VARCHAR2(5);
   Pago       NUMBER;
   Documento  NUMBER;
   DocumentoM NUMBER;
BEGIN
   OPEN CursorRcbo;
   LOOP 
     FETCH CursorRcbo INTO RegRcbo;
     IF CursorRcbo%NOTFOUND THEN
        EXIT;
     END IF;
     PK_INTER_TESO_SAI_INT.verifica_estado(RegRcbo.EST_NMRO_RCBO, 
        CiaTron,'E',Estado,Pago,Documento,DocumentoM);
     --DAVID pk_cierre_itf.Recibos_liquidar_uno(RegRcbo.EST_NMRO_RCBO, RegRcbo.EST_TPO_RCBO, RegRcbo.EST_CIA_CDGO,User,
     --DAVID    Mensaje,Buffer,'R');
      
      IF Estado  = 'P' THEN
         NULL;
      ELSIF Estado = 'T' THEN
         UPDATE RCBOS_CJA SET RCC_ESTDO_RCBO = 'M'
            WHERE RCC_NMRO_RCBO = RegRcbo.EST_NMRO_RCBO
               AND RCC_CIA_CDGO = RegRcbo.EST_CIA_CDGO
               AND RCC_TPO_RCBO = RegRcbo.EST_TPO_RCBO;
         PK_INTER_TESO_SAI_INT.PROCESADO_SAI(RegRcbo.EST_NMRO_RCBO,CiaTron,'E');
      ELSIF Estado = 'V' THEN
         CLOSE CursorRcbo;
         MOSTRAR_MENSAJE('Existe la liquidación No. ' || TO_CHAR(RegRcbo.EST_NMRO_RCBO) || 
             ' sin recibo de caja.' ,'I',TRUE);
      ELSE --IF MENSAJE IS NOT NULL THEN
         CLOSE CursorRcbo;
         MOSTRAR_MENSAJE('Estado no valido ' || Estado, 'I', TRUE);
      END IF;
   END LOOP;
   CLOSE CursorRcbo;
EXCEPTION
WHEN OTHERS THEN
--   CLOSE CursorRcbo;
   MOSTRAR_MENSAJE(SQLERRM,'I',TRUE);
END;
