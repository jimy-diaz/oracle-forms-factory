-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10388-L10564 | PR_VALIDA_CONCEPTO
PROCEDURE PR_VALIDA_CONCEPTO IS
BEGIN
DECLARE
   CURSOR C_SRSGOS_VGNTES IS SELECT * FROM 
          RSGOS_VGNTES WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
    
   CURSOR C_SRSGOS_RCBOS(FECHA_RECIBO DATE) IS SELECT * FROM 
          RSGOS_RCBOS WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
          AND  RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO ;
      

   CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2,P_RVL_NMRO_PLZA NUMBER,
                 P_RVL_NMRO_ITEM NUMBER,P_RVL_CLSE_PLZA VARCHAR2,P_RVL_CDGO_AMPRO VARCHAR2,
                 P_RVL_CNCPTO_VLOR VARCHAR2 ) IS 
                 SELECT  * FROM RSGOS_VGNTES_AVLOR
                  WHERE RVL_RAM_CDGO    =P_RVL_RAM_CDGO   AND
                        RVL_NMRO_PLZA   =P_RVL_NMRO_PLZA  AND 
                        RVL_NMRO_ITEM   =P_RVL_NMRO_ITEM  AND
                        RVL_CLSE_PLZA   =P_RVL_CLSE_PLZA  AND
                        RVL_CDGO_AMPRO  =P_RVL_CDGO_AMPRO AND 
                        RVL_CNCPTO_VLOR =P_RVL_CNCPTO_VLOR ;

   CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2,P_RAV_NMRO_ITEM  NUMBER,
                 P_RAV_NMRO_CRTFCDO  NUMBER,P_RAV_NMRO_PLZA NUMBER,P_RAV_CLSE_PLZA VARCHAR2,
                 P_RAV_RAM_CDGO VARCHAR2,P_RAV_CNCPTO_VLOR VARCHAR2 ) IS 
                 SELECT * FROM RSGOS_RCBOS_AVLOR
                  WHERE RAV_CDGO_AMPRO   = P_RAV_CDGO_AMPRO             
                  AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
                  AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
                  AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
                  AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
                  AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO 
                  AND RAV_CNCPTO_VLOR    = P_RAV_CNCPTO_VLOR;           
   
   P_RSGOS_VGNTES_AVLOR C_SRSGOS_VGNTES_AVLOR%ROWTYPE;  
   P_RSGOS_VGNTES       C_SRSGOS_VGNTES%ROWTYPE;  
   P_RSGOS_RCBOS        C_SRSGOS_RCBOS%ROWTYPE; 
   P_RSGOS_RCBOS_AVLOR  C_SRSGOS_RCBOS_AVLOR%ROWTYPE; 
   FCHA_SIGUIENTE       DATE;
   DIAS                 NUMBER(4);
   NUM_PERIODOS         NUMBER(4);

PROCEDURE  CONCEPTO_PERIODO_ACTUAL(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN

  OPEN  C_SRSGOS_VGNTES_AVlOR(:SNA_RAM_CDGO,:SNA_NMRO_PLZA,:DVA_NMRO_SLCTUD,:SNA_CLSE_PLZA,
                                    :AMS.AMS_CDGO_AMPRO,:VSN_CNCPTO_VLOR);
  FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
  IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
     :VSN_PRDOS                 := PRDOS;
     :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.DRV_ASGRDO            := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
     :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO*PRDOS;
     :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
     :VSN.DRV_FCHA_DSDE1        := FCHA_DSDE;
     :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;

     IF :AMS.TAP_TPO_TSA = 'M' THEN
        :VSN.DRV_DIAS1             := PRDOS *30;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO ; 
     ELSE
        :VSN.DRV_DIAS1             := 1;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO;  
     END IF; 
  END IF;
  CLOSE  C_SRSGOS_VGNTES_AVLOR;
END;


PROCEDURE  CONCEPTO_PERIODO_ANTERIOR(FCHA_DSDE DATE,PRDOS NUMBER) IS
BEGIN
    OPEN  C_SRSGOS_RCBOS_AVlOR(:AMS_CDGO_AMPRO ,P_RSGOS_RCBOS.RIR_NMRO_ITEM ,
                 P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO ,P_RSGOS_RCBOS.RIR_NMRO_PLZA ,
                 P_RSGOS_RCBOS.RIR_CLSE_PLZA ,
                 P_RSGOS_RCBOS.RIR_RAM_CDGO,:VSN_CNCPTO_VLOR);
     FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
     IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        :VSN.DRV_VLOR_CNSTTDO      := (:VSN.DRV_VLOR_CNSTTDO *:VSN_PRDOS)+(P_RSGOS_RCBOS_AVLOR.RAV_VLOR*PRDOS); 
        :VSN_PRDOS  := :VSN_PRDOS   + PRDOS;   
        :VSN.DRV_VLOR_CNSTTDO  := :VSN.DRV_VLOR_CNSTTDO /:VSN_PRDOS;
        :VSN.VSN_VLOR_CNSTTDO      := :VSN.VSN_VLOR_CNSTTDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR* PRDOS);
        :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
        :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
        :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,PRDOS)-1;  
        IF :AMS.TAP_TPO_TSA = 'M' THEN  
           :VSN.DRV_DIAS2             := PRDOS *30;
           :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;  
        ELSE
           :VSN.DRV_DIAS2             := 1;
           :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
        END IF;
     END IF;
     CLOSE  C_SRSGOS_RCBOS_AVLOR;
END;



/* PROCESO PRINCIPAL  */
    BEGIN
         :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
         OPEN C_SRSGOS_VGNTES; 
         FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;
         IF C_SRSGOS_VGNTES%FOUND THEN 
             IF :DVA.DVA_FCHA_MRA  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                IF :AMS.TAP_TPO_TSA = 'M'THEN
--mostrar_mensaje('en concepto ','e',false);
                   CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,:GLOBAL.PERIODOS); 
                ELSE
                   CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1);  
                END IF;
             ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
             vigente en Riesgos Recibos */
                IF :DVA.DVA_FCHA_MRA  < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
                /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
                   FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
                   DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
                   FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
                   OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
                   FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                   IF C_SRSGOS_RCBOS%FOUND THEN
                      CLOSE  C_SRSGOS_RCBOS;
                      IF FCHA_SIGUIENTE  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                         IF :AMS.TAP_TPO_TSA = 'M'THEN
                            NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                            CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);     
                            CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1);    
                         ELSE
                            CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
                         END IF; 
                      ELSE
                          IF :AMS.TAP_TPO_TSA = 'M'THEN
                             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:GLOBAL.PERIODOS);
                          ELSE
                             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,1);
                          END IF;
                      END IF;
                    ELSE
                        CLOSE  C_SRSGOS_RCBOS;
                        IF FCHA_SIGUIENTE  >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
                           IF :AMS.TAP_TPO_TSA = 'M'THEN
                              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                              CONCEPTO_PERIODO_ACTUAL(FCHA_SIGUIENTE,NUM_PERIODOS);
                           ELSE
                               CONCEPTO_PERIODO_ACTUAL(:DVA_FCHA_MRA,1); 
                           END IF;    
                        ELSE
                           OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); 
                           FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                           IF C_SRSGOS_RCBOS%FOUND THEN
                              IF :AMS.TAP_TPO_TSA = 'M'THEN
                                 NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                                 CONCEPTO_PERIODO_ANTERIOR(FCHA_SIGUIENTE,NUM_PERIODOS);
                              END IF;
                           ELSE 
                              MOSTRAR_MENSAJE ('El seguro no esta Vigente en la Fecha de Mora','I',FALSE);
                           END IF;  
                           CLOSE  C_SRSGOS_RCBOS; 
                        END IF;
                     END IF; 
                  ELSE
                    MOSTRAR_MENSAJE ('La Fecha de Mora es Mayor que el Riesgo Vigente','I',FALSE); 
                  END IF;
              END IF;
        ELSE
 /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
          Fecha de Mora */
          OPEN C_SRSGOS_RCBOS(:DVA_FCHA_MRA); 
          FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
          IF C_SRSGOS_RCBOS%FOUND THEN
             CONCEPTO_PERIODO_ANTERIOR(:DVA_FCHA_MRA,:VSN_PRDOS);    
          END IF;
        END IF;
     
      END;
END;
