-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9393-L9528 | CALCULAR_ESTUDIOS
PROCEDURE CALCULAR_ESTUDIOS(liquida Varchar2) IS
   INDICADOR  VARCHAR2(1);
   VALOR      NUMBER;
   IVA        NUMBER(5,2);
   Posc       NUMBER := 1;
   EstudioOld NUMBER;
   Base       NUMBER; --para el calculo del estudio
   Estudio    NUMBER;
BEGIN

   IF :SES.SES_TPO_SLCTUD NOT IN ('IN','IP','PR','AJ') AND 
      :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
    -- mostrar_mensaje('entro en calculo de estudios','I',false);
      IF NVL(:SES.SES_CTA_ADMNSTRCION,0)/NVL(:SES.SES_CNON_ARRNDMNTO,0) >= (50/100) THEN
         Base := NVL(:SES.SES_CTA_ADMNSTRCION,0) + NVL(:SES.SES_CNON_ARRNDMNTO,0);
      ELSE
         Base := :SES.SES_CNON_ARRNDMNTO;
      END IF;
   BEGIN
      SELECT VEI_INDCDOR_VLOR_PRCNTJE,VEI_VLOR_PRCNTJE_ESTDIO /*,VEI_PRCNTJE_IVA*/
         INTO INDICADOR, VALOR
         FROM VLRES_ESTDIO_INVSA
         WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
           AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
           AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA;
/*           AND VEI_RNGO_DSDE <= Base
           AND VEI_RNGO_HSTA >= Base;*/
   EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.','E',FALSE);
   END;

--MOSTRAR_MENSAJE('VALOR '||VALOR||' '||INDICADOR ,'I',FALSE);

      Posc := NVL(INSTR(:PARAMETER.P_IMPUESTOS,'IVA',Posc),0);
      IVA :=  TO_NUMBER(RTRIM(SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 48,7)));

      IF IVA IS NULL THEN
         mostrar_mensaje('No existe impuesto IVA para el concepto de Estudio de Solicitudes <<PSE>>','I',TRUE);
      END IF;
      IF INDICADOR = 'S' THEN
         Estudio := ROUND((Base * (VALOR / 100)),0) + ROUND(((Base * (VALOR / 100))*IVA),0);
      ELSE
         Estudio := VALOR;         
      END IF;

/*      IF NVL(:SES.TMP_VLR_CUOTA,0)/NVL(:SES.TMP_VLR_CNON,0) >= (50/100) THEN
         Base := NVL(:SES.TMP_VLR_CUOTA,0) + NVL(:SES.TMP_VLR_CNON,0);
      ELSE
         Base := NVL(:SES.TMP_VLR_CNON,0);
      END IF;

   BEGIN
      SELECT VEI_INDCDOR_VLOR_PRCNTJE,VEI_VLOR_PRCNTJE_ESTDIO ,VEI_PRCNTJE_IVA
         INTO INDICADOR, VALOR
         FROM VLRES_ESTDIO_INVSA
         WHERE VEI_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
           AND VEI_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
           AND Base BETWEEN VEI_RNGO_DSDE AND VEI_RNGO_HSTA;

           AND VEI_RNGO_DSDE <= Base
           AND VEI_RNGO_HSTA >= Base;
   EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No existe un valor estipulado para el estudio de las solicitudes. El valor asignado en la solicitud como valor de estudio será 0.','E',FALSE);
   END;


      IF INDICADOR = 'S' THEN
         EstudioOld := ROUND((Base * (VALOR / 100)),0) + ROUND(((Base * (VALOR / 100))*IVA),0);
      ELSE
         EstudioOld := VALOR;         
      END IF;
*/

      EstudioOld := :SES.SES_VLR_ESTDIO;

    -- mostrar_mensaje('en poner valor '||estudio,'I',false);
      IF  (Estudio - EstudioOld) > (NVL(:SES.TMP_VLR_ESTDIOS,0)) AND 
          NVL(:SES.SES_VLR_ESTDIO,0) < Estudio THEN
         -- mostrar_mensaje('entro a primer if '||estudio,'I',false);
            IF (Estudio - EstudioOld) BETWEEN 1 AND 10 THEN
               :SES.TMP_VLR_ESTDIOS := 0;
              --  mostrar_mensaje('1 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            ELSE
            --	MOSTRAR_MENSAJE('REVISANDO TIPO','I',FALSE);
            	 IF :TIPO = 'VPM' THEN
            	 	  :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO ;
            	 ELSIF :TIPO = 'MVP' THEN
            	 	  :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld ;
            	 ELSIF :TIPO = 'DES' THEN
            	  	:SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld - :TMP_VLOR_DESCTO ;
            	 END IF;
            	 	
               --:SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld ;
              --  mostrar_mensaje('2 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            END IF;
      ELSIF  ((NVL(:SES.TMP_VLR_ESTDIOS,0)) < (Estudio - EstudioOld) OR Liquida = 'S')  THEN
--         AND NVL(:SES.SES_VLR_ESTDIO,0) < Estudio THEN
 --mostrar_mensaje('3 '||:SES.TMP_VLR_ESTDIOS,'I',false);
         IF NVL(:SES.SES_VLR_ESTDIO,0) < NVL(Estudio,0) AND 
            :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
            IF (Estudio - EstudioOld) BETWEEN 1 AND 10 THEN
            	-- mostrar_mensaje('4 '||:SES.TMP_VLR_ESTDIOS,'I',false);
               :SES.TMP_VLR_ESTDIOS := 0;
            ELSE
               :SES.TMP_VLR_ESTDIOS := Estudio - EstudioOld;
           --     mostrar_mensaje('5 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            END IF;
            ELSIF  NVL(:SES.SES_VLR_ESTDIO,0) >= (Estudio) AND Liquida = 'S' THEN
            --	 mostrar_mensaje('6 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            :SES.TMP_VLR_ESTDIOS := 0;
            ELSIF  :SES.TMP_VLR_ESTDIOS < 0 THEN
            	-- mostrar_mensaje('7 '||:SES.TMP_VLR_ESTDIOS,'I',false);
            :SES.TMP_VLR_ESTDIOS := 0;
         END IF;
         :GLOBAL.VALOR_ESTUDIO := :SES.TMP_VLR_ESTDIOS;
      END IF;
   ELSIF :TMP_TPO_SLCTUD NOT IN('GP','IC','MV','GL') THEN
      :SES.TMP_VLR_ESTDIOS := 0;
      :GLOBAL.VALOR_ESTUDIO := :SES.TMP_VLR_ESTDIOS;
      -- mostrar_mensaje('8 '||:SES.TMP_VLR_ESTDIOS,'I',false);
   END IF;

--   :SES_VLR_ESTDIO := :SES_VLR_ESTDIO + :SES.TMP_VLR_ESTDIOS;
   

/*   IF (NVL(:SES.SES_VLR_ESTDIO,0) < :TMP_VLR_ESTDIO)  THEN
      :SES.SES_VLR_ESTDIO := :TMP_VLR_ESTDIO;
   END IF;
   :diferencias := (NVL(:SES.SES_VLR_ESTDIO,0) - NVL(:TMP_VLR_ESTDIO,0));  */


END;  
