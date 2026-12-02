-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14019-L14209 | FU_ACTUALIZA_DEUDA
FUNCTION FU_ACTUALIZA_DEUDA(NMRO_SLCTUD NUMBER, FCHA_MRA DATE)
  
  RETURN BOOLEAN IS
  RESUL             BOOLEAN;
  VALOR_PGDO_AFNZDO NUMBER(18, 2);
  TOTAL_PGDO_AFNZDO NUMBER(18, 2);
  RECUPERACION      NUMBER(18, 2);
  NUMERO            NUMBER;

BEGIN

  DECLARE
    VALOR     NUMBER(18, 2);
    DEDUCIBLE VARCHAR2(4);
    CURSOR C_AVSOS_SNSTROS IS
      SELECT SNA_NMRO_SNSTRO, SNA_NMRO_ITEM,SNA_FCHA_SNSTRO
        FROM AVSOS_SNSTROS
       WHERE SNA_NMRO_ITEM = NMRO_SLCTUD 
         AND SNA_FCHA_SNSTRO = FCHA_MRA;
  
    CURSOR C_VLRES_SNSTROS(P_NMRO_SNSTRO NUMBER,P_SOLICITUD NUMBER, P_FECHA DATE) IS
      SELECT VSN_NMRO_SNSTRO,
             VSN_CNCPTO_VLOR,
             VSN_CDGO_AMPRO,
             VSN_RAM_CDGO,
             VSN_VLOR_CNSTTDO,
             VSN_VLOR_AVSDO,
             VPR_VLOR_RCPRCION,
             VPR_TPO_VLOR,
             VSN_PRDOS
        FROM VLRES_SNSTROS, VLRES_PRDCTO
       WHERE VPR_RAM_CDGO = VSN_RAM_CDGO 
         AND VPR_CDGO = VSN_CNCPTO_VLOR
         AND VSN_NMRO_SNSTRO = P_NMRO_SNSTRO
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS,PRDCTO_RCDO 
                           WHERE EST_SLCTUD = P_SOLICITUD
                             AND EST_FCHA_MRA = P_FECHA
                             AND EST_CDGO_CNCPTO =  PRC_CNCPTO_RCDO
                             AND PRC_CNCPTO_VLOR = VSN_CNCPTO_VLOR)
       ORDER BY VPR_TPO_VLOR DESC, VSN_CNCPTO_VLOR;
  
    CURSOR C_VLRES_DDAS IS
      SELECT SUM(VLD_VLOR_PGDO_AFNZDO)
        FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD 
         AND VLD_FCHA_MRA = FCHA_MRA;
  
    P_VLRES_SNSTROS C_VLRES_SNSTROS%ROWTYPE;
    P_AVSOS_SNSTROS C_AVSOS_SNSTROS%ROWTYPE;
  
  BEGIN
    RESUL := TRUE;
    OPEN C_VLRES_DDAS;
    FETCH C_VLRES_DDAS
      INTO TOTAL_PGDO_AFNZDO;
    IF TOTAL_PGDO_AFNZDO IS NULL THEN
      TOTAL_PGDO_AFNZDO := 0;
    END IF;
    
    BEGIN
      DELETE FROM VLRES_DDAS
       WHERE VLD_NMRO_SLCTUD = NMRO_SLCTUD
         AND VLD_FCHA_MRA = FCHA_MRA
         AND VLD_CNCPTO_VLOR NOT IN (SELECT VPR_CDGO FROM VLRES_PRDCTO WHERE VPR_ESTDO_CNTA = 'D')
         AND NOT EXISTS (SELECT * FROM ESTADO_CTA_RCBOS,PRDCTO_RCDO 
                           WHERE EST_SLCTUD = VLD_NMRO_SLCTUD
                             AND EST_FCHA_MRA = VLD_FCHA_MRA
                             AND EST_CDGO_CNCPTO =  PRC_CNCPTO_RCDO
                             AND PRC_CNCPTO_VLOR = VLD_CNCPTO_VLOR);
    EXCEPTION
      WHEN OTHERS THEN
        RESUL := FALSE;
        MOSTRAR_MENSAJE('Error borrando la deuda ' || sqlerrm, 'E', FALSE);
    END;
  
    OPEN C_AVSOS_SNSTROS;
    LOOP
      FETCH C_AVSOS_SNSTROS
        INTO P_AVSOS_SNSTROS;
      IF C_AVSOS_SNSTROS%NOTFOUND THEN
        EXIT;
      END IF;
      OPEN C_VLRES_SNSTROS(P_AVSOS_SNSTROS.SNA_NMRO_SNSTRO,P_AVSOS_SNSTROS.SNA_NMRO_ITEM,P_AVSOS_SNSTROS.SNA_FCHA_SNSTRO);
      LOOP
        FETCH C_VLRES_SNSTROS
          INTO P_VLRES_SNSTROS;
        IF C_VLRES_SNSTROS%NOTFOUND THEN
          EXIT;
        ELSE
          IF P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO <> 0 THEN
            /*ESTO FUE LO QUE INGRESE */
            IF P_VLRES_SNSTROS.VSN_CDGO_AMPRO != '01' THEN
              IF P_VLRES_SNSTROS.VSN_VLOR_AVSDO >
                 P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              END IF;
            ELSE
              /*ESTE VALOR ESTABA UNICAMENTE*/
              IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
              ELSE
                VALOR := P_VLRES_SNSTROS.VSN_VLOR_CNSTTDO;
              END IF;
            END IF;
          ELSE
            IF P_VLRES_SNSTROS.VPR_TPO_VLOR = 'R' THEN
              VALOR := P_VLRES_SNSTROS.VSN_VLOR_AVSDO;
            ELSE
              VALOR := 0;
            END IF;
          END IF;
          VALOR_PGDO_AFNZDO := 0;
          IF TOTAL_PGDO_AFNZDO > 0 THEN
            IF TOTAL_PGDO_AFNZDO >= VALOR THEN
              VALOR_PGDO_AFNZDO := VALOR;
            ELSE
              VALOR_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO;
            END IF;
            TOTAL_PGDO_AFNZDO := TOTAL_PGDO_AFNZDO - VALOR_PGDO_AFNZDO;
          END IF;
          IF VALOR > 0 THEN
            BEGIN
              UPDATE VLRES_DDAS
                 SET VLD_VLOR_CNSTTDO     = VLD_VLOR_CNSTTDO + VALOR
                   --  VLD_VLOR_PGDO_AFNZDO = VLD_VLOR_PGDO_AFNZDO +
                                    --        VALOR_PGDO_AFNZDO
               WHERE VLD_RAM_CDGO = P_VLRES_SNSTROS.VSN_RAM_CDGO
                 AND VLD_CDGO_AMPRO = P_VLRES_SNSTROS.VSN_CDGO_AMPRO
                 AND VLD_NMRO_SNSTRO = P_VLRES_SNSTROS.VSN_NMRO_SNSTRO
                 AND VLD_NMRO_SLCTUD = NMRO_SLCTUD
                 AND VLD_CNCPTO_VLOR = P_VLRES_SNSTROS.VSN_CNCPTO_VLOR;
              IF SQL%NOTFOUND THEN
                BEGIN
                  INSERT INTO VLRES_DDAS
                  VALUES
                    (NMRO_SLCTUD,
                     FCHA_MRA,
                     P_VLRES_SNSTROS.VSN_RAM_CDGO,
                     P_VLRES_SNSTROS.VSN_CNCPTO_VLOR,
                     P_VLRES_SNSTROS.VSN_NMRO_SNSTRO,
                     P_VLRES_SNSTROS.VSN_CDGO_AMPRO,
                     0,
                     VALOR,
                     VALOR_PGDO_AFNZDO,
                     USER,
                     SYSDATE,
                     'G',
                     1);
                  IF SQL%NOTFOUND THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' ||
                                    P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                  END IF;
                EXCEPTION
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE('Error insertando la deuda para el concepto ' ||
                                    P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
                END;
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                RESUL := FALSE;
                MOSTRAR_MENSAJE('Error actualizando la deuda para el concepto ' ||
                                P_VLRES_SNSTROS.VSN_CNCPTO_VLOR || ' ' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END IF;
      END LOOP;
      CLOSE C_VLRES_SNSTROS;
    END LOOP;
    CLOSE C_AVSOS_SNSTROS;
    
    -- Mantis # 24735 No genero los registros en la tabla VLD  GGM. 25/03/2014 
    SELECT COUNT(9)
      INTO NUMERO
      FROM VLRES_DDAS
     WHERE VLD_NMRO_SLCTUD = :DVA_NMRO_SLCTUD 
       AND VLD_FCHA_MRA    = :DVA_FCHA_MRA;
    
    IF NVL(NUMERO,0) = 0 THEN
    	RESUL := FALSE;
      mostrar_mensaje('No se genero la deuda. Salga de la forma e ingrese nuevamente el siniestro '||sqlerrm,'E',TRUE);
    ELSE
      RETURN(RESUL);
    END IF;
    RETURN(RESUL);
  END;
  RETURN NULL;
END;
