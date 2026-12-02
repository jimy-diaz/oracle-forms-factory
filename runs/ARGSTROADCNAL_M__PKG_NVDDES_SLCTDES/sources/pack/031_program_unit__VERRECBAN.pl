-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9533-L9572 | VERRECBAN
PROCEDURE VERRECBAN IS
   DUMMY NUMBER;
   fecha DATE;
   Descuento NUMBER;
BEGIN
   IF (NVL(:TMP_VLOR_DESCTO,0) = 0 OR  NVL(:LIQ_NO,0) = 0) AND :TMP_TPO_SLCTUD = 'GL' THEN  
      MOSTRAR_MENSAJE('Falta información para esta novedad.','I',TRUE); 
   ELSIF :TMP_TPO_SLCTUD <> 'GL' THEN
      RETURN;
   END IF;
   Descuento := NVL(:SES.TMP_VLOR_DESCTO,0);

/* Ver si el recibo anulado corresponde a la solicitud y si es valido
crear el descuento por la novedad descuento de estudio*/

   SELECT TRUNC(SYSDATE) INTO fecha FROM DUAL;

   IF NVL(:LIQ_NO,0) > 0 OR :TMP_tpo_slctud = 'GL' THEN
      SELECT NVL(sum(EST_VLOR_AFNZDO),0) INTO DUMMY FROM ESTADO_CTA_RCBOS
         WHERE  EST_NMRO_RCBO  = :LIQ_NO   
            AND EST_CIA_CDGO   = '42'
            AND EST_TPO_RCBO   = 'R'
            AND EST_ESTDO_RCBO = 'A'
            AND EST_SLCTUD     = :SES_NMRO
            AND TRUNC(EST_FCHA_MVTO)  = TRUNC(fecha)
            AND EST_CDGO_CNCPTO IN('IVAS','PSE');    
   END IF;
   IF Descuento > NVL(DUMMY,0) AND NVL(DUMMY,0) > 0 THEN
      MOSTRAR_MENSAJE('El descuento no puede superar la liquidacion anterior por valor de: '
            || TO_CHAR(DUMMY,'FML999G999G999'),'I',TRUE);   
   ELSIF NVL(DUMMY,0) = 0 THEN
      MOSTRAR_MENSAJE('La liquidación no existe.','I',TRUE); 
   END IF;
EXCEPTION
WHEN others THEN
   MOSTRAR_MENSAJE('Liquidacion no existe o no esta anulada','I',TRUE);
END;
