-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2695-L2766 | WHEN-VALIDATE-ITEM (SES.TMP_VLOR_DESCTO)
DECLARE
   Autor Boolean;
   Valor NUMBER;
BEGIN
	
	--mostrar_mensaje('el valor de estudios '||:SES.TMP_VLR_ESTDIOS,'i',false);
	
--	IF :SES.TMP_VLR_ESTDIOS -  :SES.TMP_VLOR_DESCTO < 0 THEN
	--	MOSTRAR_MENSAJE('El valor de ajuste por este concepto no puede ser menor a cero.','I',TRUE);
--	END IF;
	
-- proyecto de facturación electrónica, se debe facturar por el ingreso del cliente. SPPC. 22/11/2020.
	
/*IF :TIPO IN('MPV','VPM') AND NVL(:SES.TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 AND
   (NVL(:SES.TMP_VLR_ESTDIOS,0) - NVL(:SES.TMP_VLOR_DESCTO,0)) = 0 THEN
   :SES.TMP_VLOR_DESCTO := 0;
   MOSTRAR_MENSAJE('El varlor de ajuste por este concepto no puede generar una liquidacion $0.' ||
                   'Si es el caso seleccione DESCUENTO. ','I',TRUE);

ELSIF :TIPO IN('MPV','VPM') AND :SES.TMP_VLOR_DESCTO  > 100  THEN
   MOSTRAR_MENSAJE('El varlor de ajuste por este concepto no puede ser mayo a 100.','I',TRUE);
ELS*/
--IF :TIPO = 'DES' AND :SES.TMP_VLOR_DESCTO BETWEEN 1 AND 100 AND NVL(:SES.TMP_VLR_ESTDIOS,0) > 100 THEN
  -- MOSTRAR_MENSAJE('El descuento debe ser superior a $100.','I',TRUE);

/*ELSIF :TIPO != 'DES' AND (:SES.SES_VLOR_DESCTO BETWEEN 1 AND 100) THEN
   SELECT (DECODE(:TIPO,'VPM',-1,1) * NVL(:SES.SES_VLOR_DESCTO,0)) + NVL(:SES.SES_VLR_ESTDIO,0)
      INTO :VALOR_LIQUIDA FROM DUAL;

--   MOSTRAR_MENSAJE('La liquidación sera generada por un  valor de ' || TO_CHAR(Valor,'L999G999G999G999'),'I',TRUE);
*/
IF ((:TIPO = 'DES' AND :SES.TMP_VLOR_DESCTO <= NVL(:SES.TMP_VLR_ESTDIOS,0)) OR
      (:TIPO = 'DES' AND :TMP_TPO_SLCTUD = 'GL'))
       AND :SES.TMP_VLOR_DESCTO > 1 THEN
      
   --IF :AUTORIZADO = 'FALSE' THEN
      --Autor := AUTORIZACION;
      autor := true;
      :SES_USRIO_DESC := NVL(:global.logon_user,:SES_USRIO);
      IF Autor THEN
      		--:SES.SES_VLOR_DESCTO := NVL(:SES.SES_VLOR_DESCTO,0) + :SES.TMP_VLOR_DESCTO ;
         :AUTORIZADO := 'TRUE';
         SELECT (DECODE(:TIPO,'DES',-1,1) * NVL(:SES.TMP_VLOR_DESCTO,0)) + NVL(:SES.TMP_VLR_ESTDIOS,0)
            INTO :VALOR_LIQUIDACION FROM DUAL;
--         MOSTRAR_MENSAJE('La liquidación sera generada por un  valor de. ' || TO_CHAR(Valor,'L999G999G999G999'),'I',TRUE);
      ELSE
         :AUTORIZADO := 'FALSE';
         :SES.TMP_VLOR_DESCTO := 0;
         MOSTRAR_MENSAJE('No se encuentra autorizado para realizar un descuento.','I',TRUE);
--      END IF;
   END IF;

--ELSIF :TMP_TPO_SLCTUD <> 'GL' AND :SES.TMP_VLOR_DESCTO > NVL(:SES.TMP_VLR_ESTDIOS,0) THEN
--   MOSTRAR_MENSAJE('El descuento no puede ser mayor al valor del estudio','I',TRUE);
ELSIF :TMP_TPO_SLCTUD <> 'GL' AND NVL(:SES.TMP_VLOR_DESCTO,0) <= 0 THEN
   :SES.TMP_VLOR_DESCTO := 0;
ELSIF :TMP_TPO_SLCTUD = 'GL' AND :SES.TMP_VLOR_DESCTO > NVL(:SES.SES_VLR_ESTDIO,0) THEN
   MOSTRAR_MENSAJE('El descuento no puede ser mayor al valor del estudio','I',TRUE);
ELSIF :TMP_TPO_SLCTUD = 'GL' AND ABS(NVL(:SES.TMP_VLOR_DESCTO,0)) > :SES.SES_VLOR_DESCTO THEN
   :SES.TMP_VLOR_DESCTO := 0;
ELSE
   	--:SES.SES_VLOR_DESCTO := NVL(:SES.SES_VLOR_DESCTO,0) + :SES.TMP_VLOR_DESCTO ;
   	null;
END IF;

SUMATOTAL;
END;
