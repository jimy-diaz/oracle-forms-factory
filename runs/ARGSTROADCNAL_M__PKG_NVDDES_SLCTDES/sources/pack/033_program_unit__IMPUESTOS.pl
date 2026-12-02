-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L8996-L9236 | IMPUESTOS
PACKAGE BODY IMPUESTOS IS
   PROCEDURE CambAutom(Impuestos VARCHAR2,Cia VARCHAR2,SiNo VARCHAR2) IS
      Posc     NUMBER;
      Control  VARCHAR2(15);
      Impuesto VARCHAR2(5);
   BEGIN

       SELECT IMP_CDGO INTO Impuesto FROM IMPSTOS
          WHERE  IMP_REGION IN('0000',:PARAMETER.P_CODIGO_SUCURSAL)
          AND IMP_ABREV     = Impuestos;

       Control := '#' || RPAD(RTRIM(Impuesto),4,' ') || 
                    RPAD(RTRIM(Cia),2,' ');
       Posc := NVL(INSTR(:PARAMETER.P_IMPUESTOS,Control),0);
       
             IF :ARR_TPO_IDNTFCCION = 'NT' THEN
          	 BEGIN
          	  SELECT NVL(NAZ_CODIGO,3) INTO :NAZ_CODIGO_J
          	  FROM JURIDICOS
          	  WHERE NUMERO_DOCUMENTO = :ARR_NMRO_IDNTFCCION AND 
          	     TIPDOC_CODIGO  = :ARR_TPO_IDNTFCCION;
          	 EXCEPTION WHEN OTHERS THEN
          	 	 :NAZ_CODIGO_J  := 3;
          	 END;
            
            if Impuestos = 'RIVA' and nvl(:NAZ_CODIGO_J,3) <> 2 then
           	   null;
            elsif Impuestos = 'ICA' and nvl(:NAZ_CODIGO_J,3) <> 2 then
            	 null;
            else
              IF posc > 0 then
                 :PARAMETER.P_IMPUESTOS := SUBSTR(:PARAMETER.P_IMPUESTOS,1,Posc + 10) || SiNo ||
                        SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 12,NVL(LENGTH(:PARAMETER.P_IMPUESTOS), 0));
                 :PARAMETER.P_IMPUESTOS := SUBSTR(:PARAMETER.P_IMPUESTOS,1,Posc + 10) || SiNo ||
                        SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 12,NVL(LENGTH(:PARAMETER.P_IMPUESTOS), 0));
              END IF;

            end if;
          ELSE
            --IF Impuestos <> 'RIVA' AND substr(Impuestos,1,3) <> 'ICA'  THEN  --Dap- Ultimo ajuste 21/04/2008.
              IF Posc > 0 THEN
                 :PARAMETER.P_IMPUESTOS := SUBSTR(:PARAMETER.P_IMPUESTOS,1,Posc + 10) || SiNo ||
                         SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 12,NVL(LENGTH(:PARAMETER.P_IMPUESTOS), 0));
                 :PARAMETER.P_IMPUESTOS := SUBSTR(:PARAMETER.P_IMPUESTOS,1,Posc + 10) || SiNo ||
                         SUBSTR(:PARAMETER.P_IMPUESTOS,Posc + 12,NVL(LENGTH(:PARAMETER.P_IMPUESTOS), 0));
              END IF;
            --END IF;
          END IF;

   EXCEPTION
      WHEN others THEN
         mostrar_mensaje('CambAutom - ' || SQLERRM,'I',TRUE);
   END CambAutom;
   
   PROCEDURE GenControl(Concepto VARCHAR2, Cia VARCHAR2) IS
      CURSOR CurImpuestos IS 
         SELECT CNI_CDGO,CNI_CDGO_IMP,CNI_CDGO_CNP, CNR.CNR_CDGO_CIA,
                IMP_CAL_COBRO,CNI.CNR_RPO_SUMA,IMP_BASE_IMPN,
                IMP_COBR_MINM,  IMP_TASA/IMP_CADA Tasa,CHR(10)
         FROM IMPSTOS,CNCPTOS_IMPSTOS,CNCPTOS_RCDOS CNR,CNCPTOS_RCDOS CNI
         WHERE  IMP_CDGO     = CNI_CDGO_IMP
            AND CNR.CNR_CDGO = CNI_CDGO
            AND CNI.CNR_CDGO = CNI_CDGO_CNP
            AND CNI_CDGO     = Concepto
            AND IMP_REGION IN('0000',:PARAMETER.P_CODIGO_SUCURSAL)
            AND CNR.CNR_CDGO_CIA = Cia
            AND CNI.CNR_CDGO_CIA = Cia
         ORDER BY DECODE(IMP_CAL_COBRO,'S','A' || CNI_CDGO,CNI_CDGO);
      RowImpuestos   CurImpuestos%ROWTYPE;
      Contar NUMBER := 0;
  BEGIN 
      OPEN CurImpuestos;
      LOOP
         FETCH CurImpuestos INTO RowImpuestos;
         IF CurImpuestos%NOTFOUND THEN
            EXIT;
         END IF; 
         ---dap. grandes contribuyentes. 
         ---dap. grandes contribuyentes. 
         /* IF :ARR_TPO_IDNTFCCION = 'NT' THEN
          	 BEGIN
          	  SELECT NVL(NAZ_CODIGO,3) INTO :NAZ_CODIGO_J
          	  FROM JURIDICOS
          	  WHERE NUMERO_DOCUMENTO = :ARR_NMRO_IDNTFCCION AND
          	     TIPDOC_CODIGO  = :ARR_TPO_IDNTFCCION;
          	 EXCEPTION WHEN OTHERS THEN
          	 	 :NAZ_CODIGO_J  := 3;
          	 END;
            if (RowImpuestos.CNI_CDGO_IMP = 'RIVA' or substr(RowImpuestos.CNI_CDGO_IMP,1,3) =  'ICA') and nvl(:NAZ_CODIGO_J,3) <> 2 then
            	--dap. ultima modificacion segun pruebas 21/04/2008.
           	  RowImpuestos.tasa := 0;
            end if;
          ELSE
            	--dap. ultima modificacion segun pruebas 21/04/2008. Un natural no debe tener ningun impuesto.
            if (RowImpuestos.CNI_CDGO_IMP = 'RIVA' or substr(RowImpuestos.CNI_CDGO_IMP,1,3) =  'ICA') then
            	--dap. ultima modificacion segun pruebas 21/04/2008.
           	  RowImpuestos.tasa := 0;
            end if;
          END IF; */

         Contar := Contar + 1;
         :PARAMETER.P_IMPUESTOS := :PARAMETER.P_IMPUESTOS || '#' || RPAD(RTRIM(RowImpuestos.CNI_CDGO_IMP),4,' ') || 
                         RPAD(RTRIM(RowImpuestos.CNR_CDGO_CIA),2,' ') ||
                         RPAD(RTRIM(RowImpuestos.CNI_CDGO_CNP),4,' ') ||
                         RPAD(RTRIM(RowImpuestos.IMP_CAL_COBRO),1,' ') ||
                         RPAD(RTRIM(RowImpuestos.CNR_RPO_SUMA),1,' ') ||
                         LPAD(TO_CHAR(RowImpuestos.IMP_BASE_IMPN),18,' ') ||
                         LPAD(TO_CHAR(RowImpuestos.IMP_COBR_MINM),18,' ') ||
                         LPAD(TO_CHAR(RowImpuestos.Tasa),7,' ') || CHR(10);
      END LOOP;
      CLOSE CurImpuestos;
      IF Contar = 0 THEN
         mostrar_mensaje('No existe impuesto IVA para el concepto de Estudio de Solicitudes <<PSE>>','I',TRUE);
      END IF;

   EXCEPTION
      WHEN others THEN
         mostrar_mensaje('GenControl - ' || SQLERRM,'I',FALSE);
   END GenControl;


   PROCEDURE CalcPgoSol(vValorBase NUMBER, Sign NUMBER) IS
      vValorBases     NUMBER := vValorBase;
      Referencia     VARCHAR2(50);
      Posc           NUMBER := 1;
      PoscSum        NUMBER := 1;
      PoscLen        NUMBER := 1;
      Suma           Number := 0;
      Impuesto       VARCHAR2(4);
      ImpConcpto     VARCHAR2(4);
      Cia            VARCHAR2(2);
      SiNo           VARCHAR2(1);
      Tasa           NUMBER;
      vValorTmp      NUMBER(22);
      vValorMin      NUMBER(18);
      vValorCob      NUMBER(18);
      vValorImp      NUMBER(18);
      ConcepT        VARCHAR2(5);
      DescrpT        VARCHAR2(140);
      NoRecibos      NUMBER;
      Impuestos      VARCHAR2(2000) := :PARAMETER.P_IMPUESTOS;
      VImpCont       VARCHAR2(500)  := '';
      VpagoTot       NUMBER :=  0;
   BEGIN

      LOOP
         vValorImp  := 0;
         Posc := NVL(INSTR(Impuestos,'#',Posc),0);
         IF Posc = 0 THEN
            EXIT;
         END IF;
         SiNo       := SUBSTR(Impuestos,Posc + 11,1);
         Impuesto   := RTRIM(SUBSTR(Impuestos,Posc + 1,4));
         ImpConcpto := RTRIM(SUBSTR(Impuestos,Posc + 7,4));        
         Cia        := RTRIM(SUBSTR(Impuestos,Posc + 5,2));

            IF SiNo = 'S' THEN
               SiNo       := SUBSTR(Impuestos,Posc + 12,1);
               vValorMin  := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 13,18)));
               vValorCob  := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 31,18)));
               IF Impuesto = 'IVA' THEN
                    Tasa := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 49,7))) + 1; 
--                  Tasa := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 49,3)))/100 + 1;
                     IF SiNo = 'S' THEN
                        vValorImp  := vValorBases / Tasa;
                     ELSE
                        vValorImp  := (vValorBases / Tasa) * -1;
                     END IF;
                  vValorTmp  := ROUND(vValorImp,0);
                  vValorImp  := ROUND(vValorBases - vValorTmp,0);
                  vValorBases := vValorTmp;
               ELSE
--                  Tasa := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 49,3)))/100;
                  Tasa := TO_NUMBER(RTRIM(SUBSTR(Impuestos,Posc + 49,7))); 
                  IF vValorBases > vValorMin THEN
                     IF SiNo = 'S' THEN
                        vValorImp  := vValorBases * Tasa;
                     ELSE
                        vValorImp  := vValorBases * Tasa * -1;
                     END IF;
                  ELSIF NVL(vValorBases,0) > 0 THEN 
                     IF SiNo = 'S' THEN
                        vValorImp  := vValorCob;
                     ELSE
                        vValorImp  := vValorCob * -1;
                     END IF;
                  ELSE
                     vValorImp  := 0;
                  END IF;
               END IF;
               VImpCont := VImpCont || ',' ||rpad(ImpConcpto,4,' ') || TO_CHAR(vValorImp);
               IF :LISTINSR IS NOT NULL THEN
                  PoscSum := NVL(INSTR(:LISTINSR,ImpConcpto,1),0);
                  IF PoscSum = 0 THEN
                     :LISTINSR := VImpCont;
                  ELSE

                     PoscLen := NVL(INSTR(:LISTINSR,',',PoscSum),0);
                     Suma    := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,PoscSum + 4, PoscLen - PoscSum - 4))) + 
                                (ROUND(vValorImp,0) * Sign); 
                     :LISTINSR  := SUBSTR(:LISTINSR,1, PoscSum + 3) || to_char(Suma) ||
                                   SUBSTR(:LISTINSR, PoscLen, NVL(Length(:LISTINSR), 0) - PoscLen + 1);

                  END IF;
               ELSE
                  :LISTINSR := VImpCont;
               END IF;
            ELSE
              vValorImp := 0;
            END IF;
            VpagoTot   := VpagoTot + vValorImp;
            Posc := Posc + 6;
      END LOOP;
        PoscSum := NVL(INSTR(:LISTINSR,'PSE',1),0);
        IF PoscSum = 0 THEN
           Impuestos := :LISTINSR;
           :LISTINSR := ',' || 'TOT ' || TO_CHAR(VpagoTot + vValorBases) || ',';
           :LISTINSR := :LISTINSR || 'PSE ' || TO_CHAR(vValorBases) || Impuestos || ',';
        ELSE
           PoscLen := NVL(INSTR(:LISTINSR,',',PoscSum),0);
           Suma    := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,PoscSum + 4, PoscLen - PoscSum - 4))) + 
                      (vValorBases * Sign); 
           :LISTINSR  := SUBSTR(:LISTINSR,1, PoscSum + 3) || to_char(Suma) ||
                         SUBSTR(:LISTINSR, PoscLen, NVL(Length(:LISTINSR), 0) - PoscLen + 1);

           PoscSum := NVL(INSTR(:LISTINSR,'TOT',1),0);
           PoscLen := NVL(INSTR(:LISTINSR,',',PoscSum),0);
           Suma    := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,PoscSum + 4, PoscLen - PoscSum - 4))) + 
                      ((VpagoTot + vValorBases) * Sign); 
           :LISTINSR  := SUBSTR(:LISTINSR,1, PoscSum + 3) || to_char(Suma) ||
                         SUBSTR(:LISTINSR, PoscLen, NVL(Length(:LISTINSR), 0) - PoscLen + 1);
        END IF;
      Referencia := rpad(to_char(:SES_NMRO),10,' ')  || 
               to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY')     || 
               to_char(:SES_NMRO_PLZA);

      VpagoTot   := VpagoTot + NVL(vValorBases,0);
      --:VALOR_LIQUIDACION := VpagoTot;
   END;
END;
