-- fuente: IRGSTROSNSTROS_CLEAN.fmt L5370-L5443 | WHEN-VALIDATE-ITEM (SNA.SNA_POLIZA_SIMON)
IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND :ANT_VLOR_DSFSE!=:DVA_VLOR_DSFSE  THEN

   DECLARE CURSOR C_VLRES_SNSTRO IS
           SELECT RVL_VLOR 
             FROM RSGOS_VGNTES_AVLOR 
            WHERE RVL_NMRO_ITEM = :DVA_NMRO_SLCTUD 
              AND RVL_CNCPTO_VLOR = '01' 
              AND RVL_CDGO_AMPRO  = '01'
              AND RVL_RAM_CDGO    = :SNA_RAM_CDGO;

   P_VLRES_SNSTRO   C_VLRES_SNSTRO%ROWTYPE;
   BEGIN
      OPEN C_VLRES_SNSTRO;
      FETCH C_VLRES_SNSTRO INTO P_VLRES_SNSTRO;
      IF C_VLRES_SNSTRO%FOUND THEN     
        BEGIN
        UPDATE VLRES_SNSTROS
           SET VSN_VLOR_AVSDO    = :DVA_VLOR_DSFSE,
               VSN_PRDOS         = :DVA_DIAS_DSFSE/30,
               VSN_USRIO         = :PARAMETER.P_CODIGO_USUARIO,
               VSN_FCHA_MDFCCION = SYSDATE
         WHERE VSN_CNCPTO_VLOR   = 'RE01'
           AND VSN_NMRO_SNSTRO   = :SNA_NMRO_SNSTRO
           AND VSN_CDGO_AMPRO    = '01'
           AND VSN_RAM_CDGO      = :SNA_RAM_CDGO;
        EXCEPTION
          WHEN OTHERS THEN 
            MOSTRAR_MENSAJE('No se pudo actualizar el valor por recuperación.','E',TRUE); 
        END;
        IF SQL%NOTFOUND THEN
          BEGIN 
           INSERT INTO VLRES_SNSTROS
           (VSN_CNCPTO_VLOR,VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,VSN_RAM_CDGO,VSN_LQDCION,
            VSN_VLOR_AVSDO,VSN_VLOR_CNSTTDO,VSN_FCHA_RPRTE,VSN_ESTDO,VSN_USRIO,
            VSN_FCHA_MDFCCION,VSN_PRDOS)
           VALUES('RE01',:SNA_NMRO_SNSTRO,'01',:SNA_RAM_CDGO,'02',
           :DVA_VLOR_DSFSE,0,SYSDATE,'02',:PARAMETER.P_CODIGO_USUARIO,
           SYSDATE,(:DVA_DIAS_DSFSE/30));
           IF SQL%NOTFOUND THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
           ELSE
            IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE;
	     :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
            ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE)+ :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE )+ :DVA_VLOR_DSFSE;
            END IF;
           END IF;
          EXCEPTION
            WHEN OTHERS THEN
             MOSTRAR_MENSAJE('No se pudo ingresar el valor por recuperación.','E',TRUE);
          END;
        ELSE
          IF :ANT_DIAS_DSFSE = 0 THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + :DVA_VLOR_DSFSE;
	     :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + :DVA_VLOR_DSFSE;
          ELSIF :ANT_DIAS_DSFSE != :DVA_VLOR_DSFSE THEN
             :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
             :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO - ((:ANT_DIAS_DSFSE/30) *  :ANT_VLOR_DSFSE) + :DVA_VLOR_DSFSE;
          END IF;
        END IF;
      ELSE
         MOSTRAR_MENSAJE('El Siniestro No Tiene el Valor Avisado para el 
                          Amparo Basico ', 'I',FALSE);
         :DVA_DIAS_DSFSE := :ANT_DIAS_DSFSE; 
      END IF;
   END;
END IF;
