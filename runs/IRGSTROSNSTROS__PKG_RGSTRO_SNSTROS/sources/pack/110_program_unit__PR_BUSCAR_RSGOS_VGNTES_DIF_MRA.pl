-- fuente: IRGSTROSNSTROS_CLEAN.fmt L12028-L12848 | PR_BUSCAR_RSGOS_VGNTES_DIF_MRA
/* Este procedimiento obtiene los valores asegurados para el amparo basico, cuando se digita
   la Solicitud */
PROCEDURE PR_BUSCAR_RSGOS_VGNTES_DIF_MRA IS

	V_TPO_IDNTFCCION  VARCHAR2(50);
  V_NMRO_IDNTFCCION NUMBER;
  V_NMBRE           VARCHAR2(250);
  V_RESUL           BOOLEAN;
  V_NMRO_PLZA       NUMBER;
  V_CLSE_PLZA       VARCHAR2(20);
  V_RAM_CDGO        VARCHAR2(20);
  V_POLIZA_SIMON    NUMBER;

BEGIN
	
	IBUSCA_POLIZA(:DVA_NMRO_SLCTUD
              , V_TPO_IDNTFCCION  
						  , V_NMRO_IDNTFCCION 
						  , V_NMBRE           
						  , V_RESUL           
						  , V_NMRO_PLZA       
						  , V_CLSE_PLZA       
						  , V_RAM_CDGO        
						  , V_POLIZA_SIMON);
	
  DECLARE
    CURSOR C_SRSGOS_VGNTES IS
      SELECT *
        FROM RSGOS_VGNTES
       WHERE RVI_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
  
    CURSOR C_SRSGOS_RCBOS(FECHA_RECIBO DATE) IS
      SELECT *
        FROM RSGOS_RCBOS
       WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD AND
             RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO AND
             RIR_FCHA_MDFCCION =
             (SELECT MAX(RIR_FCHA_MDFCCION)
                FROM RSGOS_RCBOS
               WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD AND
                     RIR_FCHA_DSDE_ACTUAL <= FECHA_RECIBO)
       ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
  
    P_RSGOS_VGNTES C_SRSGOS_VGNTES%ROWTYPE;
    P_RSGOS_RCBOS  C_SRSGOS_RCBOS%ROWTYPE;
  
    VALOR_DESFASE  NUMBER(18, 2);
    REG_AMPARO     NUMBER(4);
    FCHA_SIGUIENTE DATE;
    DIAS           NUMBER(4);
    NUM_PERIODOS   NUMBER(4);
    PERIODOS       NUMBER(4);
    MENSAJE        VARCHAR2(100);
    ENCONTRO       VARCHAR2(2) := 'SI';
    DESFASE        VARCHAR2(1);
    ACTUAL         DATE;
    MESES          NUMBER(10);
    RETIRADA       VARCHAR2(1);
    V_PRDO         VARCHAR2(10);
  
    /* El Proceso Obtiene los Valores de Riesgos Recibos */
    PROCEDURE RIESGO_PERIODO_ANTERIOR(P_PRDOS NUMBER, FCHA_DSDE DATE) IS
      CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO NUMBER, P_RRA_NMRO_ITEM NUMBER, P_RRA_NMRO_PLZA NUMBER, P_RRA_CLSE_PLZA VARCHAR2, P_RRA_RAM_CDGO VARCHAR2) IS
        SELECT a.*, b.APR_DSCRPCION
          FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
         WHERE b.APR_RAM_CDGO = a.RRA_RAM_CDGO AND
               b.APR_CDGO_AMPRO = a.RRA_CDGO_AMPRO AND APR_TPO_AMPRO = 'B' AND
               RRA_NMRO_CRTFCDO = P_RRA_NMRO_CRTFCDO AND
               RRA_NMRO_ITEM = P_RRA_NMRO_ITEM AND
               RRA_NMRO_PLZA = P_RRA_NMRO_PLZA AND
               RRA_CLSE_PLZA = P_RRA_CLSE_PLZA AND
               RRA_RAM_CDGO = P_RRA_RAM_CDGO;
    
      CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO VARCHAR2, P_RAV_NMRO_ITEM NUMBER, P_RAV_NMRO_CRTFCDO NUMBER, P_RAV_NMRO_PLZA NUMBER, P_RAV_CLSE_PLZA VARCHAR2, P_RAV_RAM_CDGO VARCHAR2) IS
        SELECT *
          FROM RSGOS_RCBOS_AVLOR
         WHERE RAV_CDGO_AMPRO = P_RAV_CDGO_AMPRO AND
               RAV_NMRO_ITEM = P_RAV_NMRO_ITEM AND
               RAV_NMRO_CRTFCDO = P_RAV_NMRO_CRTFCDO AND
               RAV_NMRO_PLZA = P_RAV_NMRO_PLZA AND
               RAV_CLSE_PLZA = P_RAV_CLSE_PLZA AND
               RAV_RAM_CDGO = P_RAV_RAM_CDGO
         ORDER BY RAV_CNCPTO_VLOR; -- MANTIS 75579 20/08/2019 GGM SE DEBE ORDENAR LOS CONCEPTOS PARA QUE NO DUPLIQUE LOS CONCEPTOS
      P_RSGOS_RCBOS_AMPRO C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
      P_RSGOS_RCBOS_AVLOR C_SRSGOS_RCBOS_AVLOR%ROWTYPE;
    
    BEGIN
      :DVA_NMRO_PLZA     := P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA     := P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO  := P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA := P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA := P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO  := P_RSGOS_RCBOS.RIR_RAM_CDGO;
    
      OPEN C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                                P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                                P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                                P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                                P_RSGOS_RCBOS.RIR_RAM_CDGO);
    
      GO_BLOCK('AMS');
      LOOP
        FETCH C_SRSGOS_RCBOS_AMPRO
          INTO P_RSGOS_RCBOS_AMPRO;
        IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
          IF RETIRADA = 'N' THEN
            IF :AMS_CDGO_AMPRO = P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO THEN
              :SNA.SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :SNA.SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_AVSDO       := :AMS_VLOR_AVSDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
            ELSE
              :SNA.SNA_VLOR_AVSDO   := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :SNA.SNA_VLOR_CNSTTDO := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_AVSDO       := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
              :AMS_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
            END IF;
          ELSE
            :SNA.SNA_VLOR_AVSDO   := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :SNA.SNA_VLOR_CNSTTDO := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :AMS_VLOR_AVSDO       := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
            :AMS_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE;
          END IF;
          :DVA.SVE_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :DVA.SUM_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SUM_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :SNA.SNA_CAUSA_SNSTRO     := '01';
          :SNA.SNA_FCHA_AVSO        := :DRV_FCHA_AVISO;
          :AMS_ESTDO                := '02';
          :AMS_CDGO_AMPRO           := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
          :AMS_RAM_CDGO             := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
          :DSP_APR_DSCRPCION        := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;
        
        ELSE
          EXIT;
        END IF;
      END LOOP;
    
      :SNA.SVE_AMS_VLOR_AVSDO   := :AMS.AMS_VLOR_AVSDO;
      :SNA.SVE_AMS_VLOR_CNSTTDO := :AMS.AMS_VLOR_CNSTTDO;
    
      /* Trae todos los valores asegurados para los conceptos del amparo */
      OPEN C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                                P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                                P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                                P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
      GO_BLOCK('VSN');
    
      LOOP
        FETCH C_SRSGOS_RCBOS_AVLOR
          INTO P_RSGOS_RCBOS_AVLOR;
        IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
          IF :VSN_CNCPTO_VLOR IS NULL THEN
            :VSN_PRDOS              := P_PRDOS;
            :VSN.VSN_CNCPTO_VLOR    := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
            :VSN.DRV_VLOR_AVSDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            :VSN.VSN_VLOR_AVSDO     := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
            :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO;
          
            :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
            :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
            :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
            :VSN.DRV_DIAS2            := P_PRDOS * 30;
            :VSN.DRV_VLOR2            := :VSN.DRV_VLOR_CNSTTDO;
          ELSE
            IF RETIRADA = 'N' THEN
              IF :VSN_CNCPTO_VLOR = P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR THEN
                :VSN.DRV_VLOR_CNSTTDO     := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS) + (:VSN.DRV_VLOR_CNSTTDO *
                                             :VSN_PRDOS);
                :VSN.DRV_VLOR_AVSDO       := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS) + (:VSN.DRV_VLOR_AVSDO *
                                             :VSN_PRDOS);
                :VSN_PRDOS                := :VSN_PRDOS + P_PRDOS;
                :VSN.DRV_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO /
                                             :VSN_PRDOS;
                :VSN.DRV_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO /
                                             :VSN_PRDOS;
                :VSN.VSN_VLOR_AVSDO       := :VSN.VSN_VLOR_AVSDO + (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS);
                :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
                :VSN.VSN_VLOR_CNSTTDO     := :VSN.VSN_VLOR_CNSTTDO +
                                             (P_RSGOS_RCBOS_AVLOR.RAV_VLOR *
                                             P_PRDOS);
                :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
                :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
                :VSN.DRV_DIAS2            := P_PRDOS * 30;
                :VSN.DRV_VLOR2            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              ELSE
                LOOP
                  NEXT_RECORD;
                  IF :VSN_CNCPTO_VLOR IS NULL THEN
                    :VSN_PRDOS              := P_PRDOS;
                    :VSN.VSN_CNCPTO_VLOR    := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
                    :VSN.DRV_VLOR_AVSDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
                    :VSN.VSN_VLOR_AVSDO     := :VSN.DRV_VLOR_AVSDO *
                                               P_PRDOS;
                    :AMS.SVE_VSN_VLOR_AVSDO := :VSN.VSN_VLOR_AVSDO;
                  
                    :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
                    :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO *
                                                 P_PRDOS;
                    :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
                    :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
                    :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE,
                                                            P_PRDOS) - 1;
                    :VSN.DRV_DIAS2            := P_PRDOS * 30;
                    :VSN.DRV_VLOR2            := :VSN.DRV_VLOR_CNSTTDO;
                    EXIT;
                  END IF;
                END LOOP;
              END IF;
            ELSE
              :VSN.DRV_VLOR_CNSTTDO     := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR);
              :VSN.DRV_VLOR_AVSDO       := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR);
              :VSN_PRDOS                := 1;
              PERIODOS                  := 1;
              :VSN.DRV_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO / :VSN_PRDOS;
              :VSN.DRV_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO /
                                           :VSN_PRDOS;
              :VSN.VSN_VLOR_AVSDO       := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
              :VSN.VSN_VLOR_CNSTTDO     := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
              :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
              :VSN.DRV_FCHA_DSDE2       := FCHA_DSDE;
              :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(FCHA_DSDE, 1) - 1;
              :VSN.DRV_DIAS2            := P_PRDOS * 30;
              :VSN.DRV_VLOR2            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
            END IF;
          END IF;
          NEXT_RECORD;
        ELSE
          EXIT;
        END IF;
      END LOOP;
      GO_RECORD(1);
    END;
  
    /* Se Busca si la Solicitud fue estudiada alguna Vez  */
    PROCEDURE BUSCA_ESTUDIO IS
      CURSOR C_SSLCTDES_ESTDIOS IS
        SELECT a.*, b.ARR_NMRO_IDNTFCCION, b.ARR_TPO_IDNTFCCION
          FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b
         WHERE SES_NMRO = ARR_NMRO_SLCTUD AND
               SES_NMRO = :DVA.DVA_NMRO_SLCTUD;
      P_SLCTDES_ESTDIOS C_SSLCTDES_ESTDIOS%ROWTYPE;
    
    BEGIN
      OPEN C_SSLCTDES_ESTDIOS;
      FETCH C_SSLCTDES_ESTDIOS
        INTO P_SLCTDES_ESTDIOS;
      IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
        MOSTRAR_MENSAJE('La Solicitud nunca se ha estudiado', 'E', TRUE);
      ELSE
        MOSTRAR_MENSAJE('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE);
        :DVA_NMRO_PLZA    := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
        :DVA_CLSE_PLZA    := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
        :DVA.DVA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
        :SNA_NMRO_PLZA    := P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
        :SNA_CLSE_PLZA    := P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
        :SNA.SNA_RAM_CDGO := P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      END IF;
    END;
  
    /* El Proceso Obtiene los Valores de Riesgos Vigentes */
    
    PROCEDURE RIESGO_PERIODO_ACTUAL(P_PRDOS   NUMBER,FCHA_DSDE DATE,ENCONTRO  OUT VARCHAR2) IS
      CURSOR C_SRSGOS_VGNTES_AMPRO(P_RVA_RAM_CDGO VARCHAR2, P_RVA_NMRO_PLZA NUMBER, P_RVA_NMRO_ITEM NUMBER, P_RVA_CLSE_PLZA VARCHAR2) IS
        SELECT a.*, b.APR_DSCRPCION
          FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b
         WHERE b.APR_RAM_CDGO = a.RVA_RAM_CDGO AND
               b.APR_CDGO_AMPRO = a.RVA_CDGO_AMPRO AND APR_TPO_AMPRO = 'B' AND
               RVA_RAM_CDGO = P_RVA_RAM_CDGO AND
               RVA_NMRO_PLZA = P_RVA_NMRO_PLZA AND
               RVA_NMRO_ITEM = P_RVA_NMRO_ITEM AND
               RVA_CLSE_PLZA = P_RVA_CLSE_PLZA AND
               trunc(RVA_FCHA_DSDE_ACTUAL) <= FCHA_DSDE;
    
      CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2, P_RVL_NMRO_PLZA NUMBER, P_RVL_NMRO_ITEM NUMBER, P_RVL_CLSE_PLZA VARCHAR2, P_RVL_CDGO_AMPRO VARCHAR2) IS
        SELECT *
          FROM RSGOS_VGNTES_AVLOR
         WHERE RVL_RAM_CDGO = P_RVL_RAM_CDGO AND
               RVL_NMRO_PLZA = P_RVL_NMRO_PLZA AND
               RVL_NMRO_ITEM = P_RVL_NMRO_ITEM AND
               RVL_CLSE_PLZA = P_RVL_CLSE_PLZA AND
               RVL_CDGO_AMPRO = P_RVL_CDGO_AMPRO
          ORDER BY RVL_CNCPTO_VLOR; -- MANTIS 75579 20/08/2019 GGM SE DEBE ORDENAR LOS CONCEPTOS PARA QUE NO DUPLIQUE LOS CONCEPTOS
          
      P_RSGOS_VGNTES_AMPRO C_SRSGOS_VGNTES_AMPRO%ROWTYPE;
      P_RSGOS_VGNTES_AVLOR C_SRSGOS_VGNTES_AVLOR%ROWTYPE;
    
    BEGIN
      ENCONTRO           := 'NO';
      :DVA_NMRO_PLZA     := P_RSGOS_VGNTES.RVI_NMRO_PLZA;
      :DVA_CLSE_PLZA     := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO  := P_RSGOS_VGNTES.RVI_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA := P_RSGOS_VGNTES.RVI_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA := P_RSGOS_VGNTES.RVI_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO  := P_RSGOS_VGNTES.RVI_RAM_CDGO;
    
      OPEN C_SRSGOS_VGNTES_AMPRO(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                 P_RSGOS_VGNTES.RVI_NMRO_PLZA,
                                 P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                 P_RSGOS_VGNTES.RVI_CLSE_PLZA);
      GO_BLOCK('AMS');
      FIRST_RECORD;
      LOOP
        FETCH C_SRSGOS_VGNTES_AMPRO
          INTO P_RSGOS_VGNTES_AMPRO;
        IF C_SRSGOS_VGNTES_AMPRO%FOUND THEN
          :SNA.SNA_VLOR_AVSDO       := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :SNA.SNA_VLOR_CNSTTDO     := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :DVA.SVE_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :DVA.SUM_SNA_VLOR_AVSDO   := :SNA.SNA_VLOR_AVSDO;
          :DVA.SUM_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
          :SNA.SNA_CAUSA_SNSTRO     := '01';
          :SNA.SNA_FCHA_AVSO        := :DRV_FCHA_AVISO;
          :AMS_ESTDO                := '02';
          :AMS_CDGO_AMPRO           := P_RSGOS_VGNTES_AMPRO.RVA_CDGO_AMPRO;
          :AMS_RAM_CDGO             := P_RSGOS_VGNTES_AMPRO.RVA_RAM_CDGO;
          :AMS_VLOR_AVSDO           := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :AMS_VLOR_CNSTTDO         := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *
                                       P_PRDOS;
          :DSP_APR_DSCRPCION        := P_RSGOS_VGNTES_AMPRO.APR_DSCRPCION;
          ENCONTRO                  := 'SI';
          --  NEXT_RECORD;
        ELSE
          IF ENCONTRO = 'SI' THEN
            EXIT;
          ELSE
            ENCONTRO := 'NO';
            EXIT;
          END IF;
        END IF;
      END LOOP;
      :SNA.SVE_AMS_VLOR_AVSDO   := :AMS.AMS_VLOR_AVSDO;
      :SNA.SVE_AMS_VLOR_CNSTTDO := :AMS.AMS_VLOR_CNSTTDO;
    
      /* Trae todos los valores asegurados para los conceptos del amparo */
      OPEN C_SRSGOS_VGNTES_AVlOR(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                 P_RSGOS_VGNTES.RVI_NMRO_PLZA,
                                 P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                 P_RSGOS_VGNTES.RVI_CLSE_PLZA,
                                 :AMS.AMS_CDGO_AMPRO);
    
      GO_BLOCK('VSN');
      FIRST_RECORD;
      LOOP
        FETCH C_SRSGOS_VGNTES_AVLOR
          INTO P_RSGOS_VGNTES_AVLOR;
        IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
          :VSN_PRDOS                := P_PRDOS;
          :VSN.VSN_CNCPTO_VLOR      := P_RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR;
          :VSN.DRV_VLOR_AVSDO       := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.DRV_ASGRDO           := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.VSN_VLOR_AVSDO       := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO   := :VSN.VSN_VLOR_AVSDO;
          :VSN.DRV_VLOR_CNSTTDO     := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;
          :VSN.VSN_VLOR_CNSTTDO     := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
          :AMS.SVE_VSN_VLOR_CNSTTDO := :VSN.VSN_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE1       := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(FCHA_DSDE, P_PRDOS) - 1;
          :VSN.DRV_DIAS1            := P_PRDOS * 30;
          :VSN.DRV_VLOR1            := :VSN.DRV_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE2       := null;
          :VSN.DRV_FCHA_HSTA2       := null;
          :VSN.DRV_DIAS2            := 0;
          :VSN.DRV_VLOR2            := 0;
          NEXT_RECORD;
        ELSE
          EXIT;
        END IF;
      END LOOP;
      GO_RECORD(1);
    END RIESGO_PERIODO_ACTUAL;
  
    /* PROCESO PRINCIPAL */
  BEGIN
    retirada                  := 'N';
    :GLOBAL.GENERA            := 'S';
    :GLOBAL.YA_GENERO         := 'S';
    :DVA.SUM_SNA_VLOR_AVSDO   := 0;
    :DVA.SUM_SNA_VLOR_CNSTTDO := 0;
    :AMS.AMS_VLOR_AVSDO       := 0;
    :AMS.AMS_VLOR_CNSTTDO     := 0;
    :sna_vlor_avsdo           := 0;
    :sna_vlor_cnsttdo         := 0;
    :drv_vlor_avsdo           := 0;
    :drv_vlor_cnsttdo         := 0;
  
    IF :GLOBAL.ADICIONALES = 'N' THEN
      PERIODOS := TRAER_PERIODOS(:DVA_FCHA_MRA, MENSAJE,V_PRDO);--mantis 67825
      OPEN C_SRSGOS_VGNTES;
      FETCH C_SRSGOS_VGNTES
        INTO P_RSGOS_VGNTES;
      IF C_SRSGOS_VGNTES%FOUND THEN
        IF :DVA.DVA_FCHA_MRA >= P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
          RIESGO_PERIODO_ACTUAL(PERIODOS, :DVA_FCHA_MRA, ENCONTRO);
          IF ENCONTRO = 'NO' THEN
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := ADD_MONTHS(:DVA.DVA_FCHA_MRA, 1);
            DIAS           := TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE, 'dd'));
            IF DIAS = 1 THEN
              FCHA_SIGUIENTE := FCHA_SIGUIENTE - DIAS + 1;
            END IF;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
            FETCH C_SRSGOS_RCBOS
              INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE C_SRSGOS_RCBOS;
              NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
              ENCONTRO     := 'SI';
              IF NUM_PERIODOS = 2 THEN
                FCHA_SIGUIENTE := ADD_MONTHS(FCHA_SIGUIENTE, 1);
                RIESGO_PERIODO_ACTUAL(1, FCHA_SIGUIENTE, ENCONTRO);
              ELSE
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,
                                      FCHA_SIGUIENTE,
                                      ENCONTRO);
              END IF;
              GO_BLOCK('AMS');
              FIRST_RECORD;
              RIESGO_PERIODO_ANTERIOR(1, :DVA_FCHA_MRA);
              DESFASE := 'N';
            END IF;
          END IF;
        ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
          vigente en Riesgos Recibos */
          IF :DVA.DVA_FCHA_MRA < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
            NUM_PERIODOS   := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
            RIESGO_PERIODO_ACTUAL(NUM_PERIODOS, FCHA_SIGUIENTE, ENCONTRO);
            IF ENCONTRO = 'NO' THEN
              /* Trae los valores desde cuando se aumento el valor asegurado del riesgo*/
              BEGIN
                SELECT RVA_FCHA_DSDE_ACTUAL
                  INTO FCHA_SIGUIENTE
                  FROM RSGOS_VGNTES_AMPRO
                 WHERE RVA_NMRO_PLZA = P_RSGOS_VGNTES.RVI_NMRO_PLZA AND
                       RVA_CLSE_PLZA = P_RSGOS_VGNTES.RVI_CLSE_PLZA AND
                       RVA_RAM_CDGO = P_RSGOS_VGNTES.RVI_RAM_CDGO AND
                       RVA_NMRO_ITEM = P_RSGOS_VGNTES.RVI_NMRO_ITEM AND
                       RVA_CDGO_AMPRO = '01';
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error buscando la fecha de aumento del riesgo','E',TRUE);
              END;
              OPEN C_SRSGOS_RCBOS(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
              FETCH C_SRSGOS_RCBOS
                INTO P_RSGOS_RCBOS;
              IF C_SRSGOS_RCBOS%FOUND THEN
                CLOSE C_SRSGOS_RCBOS;
                NUM_PERIODOS := TRAER_PERIODOS(FCHA_SIGUIENTE, MENSAJE,V_PRDO);
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                ENCONTRO     := 'SI';
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,
                                      FCHA_SIGUIENTE,
                                      ENCONTRO);
                GO_BLOCK('AMS');
                FIRST_RECORD;
                RIESGO_PERIODO_ANTERIOR(1,
                                        P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL);
                DESFASE        := 'N';
                :DVA_FCHA_MRA  := P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL;
              END IF;
            END IF;
          END IF;
        END IF;
      ELSE
        /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
        Fecha de Mora */
        OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA);
        FETCH C_SRSGOS_RCBOS
          INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          retirada := 'S';
          RIESGO_PERIODO_ANTERIOR(PERIODOS, :DVA_FCHA_MRA);
        ELSE
          /* Si no se Encuentra en Riesgos Vigentes ni en Riesgos Recibos se revisa si la Solicitud fue Estudiada 
          alguna vez, si es asi se recibe el siniestro */
          BUSCA_ESTUDIO;
        END IF;
      END IF;
    
      -- VERIFICAR SI SOBREPASA LOS DOS MESES ESTIPULADOS COMO MAXIMO PARA INDEMNIZAR
    
      IF PERIODOS >= 2 AND TO_NUMBER(TO_CHAR(:DVA_FCHA_MRA, 'DD')) != 1 THEN
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and
           :GLOBAL.ROL = '9' then
          null;
        else
          -- CASO PARA CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO FRACCIONADO
          if periodos >= 2 then
          
           if add_months(:dva_fcha_mra,2) >= to_date('15'||to_char(last_day(sysdate)+1,'mmyyyy'),'ddmmyyyy') then
            go_block('vsn');
            LOOP
            	IF PERIODOS = 2 THEN

            		:VSN_PRDOS := 1;
            		:VSN.DRV_DIAS1            := 30;
                :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                :VSN.DRV_DIAS2            := 0;
                :VSN.DRV_VLOR2            := 0;
                :VSN.DRV_FCHA_DSDE2       := null;
                :VSN.DRV_FCHA_HSTA2       := null;  		
            	ELSE
            		 -- MANTIS 67825 GGM 11/09/2018 CUANDO EL SNSTROS ES FRACCIONADO , LOS PERIODOS SON MAYORES A 2 Y LAS FECHAS DEL MES ESTAN CERRADAS
                	IF TO_NUMBER(SUBSTR(V_PRDO,3,6)||SUBSTR(V_PRDO,1,2)) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYYMM')) THEN
            		  :VSN_PRDOS                := 2;
            		  :VSN.DRV_DIAS1            := 60;
                  :VSN.DRV_FCHA_HSTA1       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                  :VSN.DRV_DIAS2            := 0;
                  :VSN.DRV_VLOR2            := 0;
                  :VSN.DRV_FCHA_DSDE2       := null;
                  :VSN.DRV_FCHA_HSTA2       := null; 
            		ELSE
                  MOSTRAR_MENSAJE('Consulte al administrador del sistema # Periodos: '||periodos||' '||:VSN.DRV_FCHA_DSDE1,'E',TRUE);                         
                END IF;                         
            	END IF;
            	
              IF :SNA_DSCRPCION_ESTDO != 'A' THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
              ELSE
                IF :VSN_CNCPTO_VLOR = '01' THEN
                  :AMS_VLOR_CNSTTDO     := 0;
                  :SNA_VLOR_CNSTTDO     := 0;
                  :SUM_SNA_VLOR_CNSTTDO := 0;
                END IF;
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' AND
                 :DVA_FCHA_MRA <
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                VALOR_DESFASE   := (:DRV_VLOR_AVSDO) *
                                   (PERIODOS - :VSN_PRDOS - 1);
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30;
              ELSIF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := 0;
                :DVA_DIAS_DSFSE := 0;
                VALOR_DESFASE   := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :DVA_FCHA_MRA <=
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                                               TO_CHAR(add_months(SYSDATE,
                                                                  -2),
                                                       'MM/YYYY'),
                                               'DD/MM/YYYY');
                IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1);
                  --:VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1);
                  :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                ELSE
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                END IF;
                /*            IF :DVA_FCHA_MRA BETWEEN TO_DATE('01'||TO_CHAR(ADD_MONTHS(SYSDATE,-2),'MMYYYY'),'DDMMYYYY') AND LAST_DAY(ADD_MONTHS(SYSDATE,-2)) THEN
                  IF ADD_MONTHS(:DVA_FCHA_MRA,1) > :SNA_FCHA_AVSO THEN
                   :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                   :VSN.DRV_FCHA_HSTA2 := NULL;
                   :VSN.DRV_FCHA_HSTA1 := NULL;
                  END IF;              
                END IF;              */
              END IF;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
           
         else
          
            go_block('vsn');
            
            LOOP
               :VSN_PRDOS := 2;
                IF :SNA_DSCRPCION_ESTDO IS NULL OR :SNA_DSCRPCION_ESTDO != 'A'  THEN
                  :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;                	
                  :VSN.DRV_DIAS1             := 60;
                  :VSN.DRV_DIAS2             := 0;
                  :VSN.DRV_VLOR2             := 0;
                  :VSN.DRV_FCHA_DSDE2        := NULL;
                  :VSN.DRV_FCHA_HSTA2        := NULL;  		                 
                ELSE
                  :VSN.DRV_FCHA_DSDE1        := :DVA_FCHA_MRA;
                  :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;                	
                  :VSN.DRV_DIAS1             := 30;
                  :VSN.DRV_DIAS2             := 30;                                 	
                END IF;
                IF :VSN.DRV_FCHA_DSDE2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2       := :VSN.DRV_FCHA_HSTA1 + 1;
                  :VSN.DRV_FCHA_HSTA2       := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;  
                  -- MANTIS 42975 GGM 26/02/2016
                  IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN
                  	:VSN.DRV_FCHA_HSTA2     := :VSN.DRV_FCHA_HSTA2 + 1; 
                  END IF;		
                END IF;
              IF :SNA_DSCRPCION_ESTDO != 'A' THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO -
                                         (:DRV_VLOR_CNSTTDO *
                                         (PERIODOS - 2));
              ELSE
                IF :VSN_CNCPTO_VLOR = '01' THEN
                  :AMS_VLOR_CNSTTDO     := 0;
                  :SNA_VLOR_CNSTTDO     := 0;
                  :SUM_SNA_VLOR_CNSTTDO := 0;
                END IF;
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' AND
                 :DVA_FCHA_MRA <
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                VALOR_DESFASE   := (:DRV_VLOR_AVSDO) *
                                   (PERIODOS - :VSN_PRDOS - 1);
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := ((PERIODOS - :VSN_PRDOS) * 30) - 30;
              ELSIF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := 0;
                :DVA_DIAS_DSFSE := 0;
                VALOR_DESFASE   := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :DVA_FCHA_MRA <=
                 TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                         TO_CHAR(add_months(SYSDATE, -2), 'MM/YYYY'),
                         'DD/MM/YYYY') THEN
                :VSN.DRV_FCHA_DSDE1 := TO_DATE(TO_CHAR(:DVA_FCHA_MRA, 'DD') ||
                                               TO_CHAR(add_months(SYSDATE,
                                                                  -2),
                                                       'MM/YYYY'),
                                               'DD/MM/YYYY');
                IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                  :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1);
                  --:VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1);
                  :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE2, 1) - 1;
                  -- MANTIS 42975 GGM 26/02/2016
                  IF TO_CHAR(:VSN.DRV_FCHA_HSTA2,'MM') = '02' AND F_ESBISIESTO(:VSN.DRV_FCHA_HSTA2) = 'S' THEN
                  	:VSN.DRV_FCHA_HSTA2 := :VSN.DRV_FCHA_HSTA2  + 1;
                  END IF;
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 1) - 1;
                ELSE
                  :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1, 2) - 1;
                END IF;
                /*            IF :DVA_FCHA_MRA BETWEEN TO_DATE('01'||TO_CHAR(ADD_MONTHS(SYSDATE,-2),'MMYYYY'),'DDMMYYYY') AND LAST_DAY(ADD_MONTHS(SYSDATE,-2)) THEN
                  IF ADD_MONTHS(:DVA_FCHA_MRA,1) > :SNA_FCHA_AVSO THEN
                   :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                   :VSN.DRV_FCHA_HSTA2 := NULL;
                   :VSN.DRV_FCHA_HSTA1 := NULL;
                  END IF;              
                END IF;              */
              END IF;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
           end if;
          end if; -- PERIODOS > 2 
        end if; -- DVA_NMRO_SLCTUD NO ESTA EN EL RANGO 
      ELSIF PERIODOS > 1 THEN
      	
        -- PERIODOS >= 2 AND DIAS = 1
        if (:dva_nmro_slctud >= 1900000 and :dva_nmro_slctud <= 1930000) and
           :GLOBAL.ROL = '9' then
          null;
        else
          -- CASO CUANDO SUPERA LOS DOS MESES LA FECHA DE MORA Y ES UN SINIESTRO NO FRACCIONADO
          IF PERIODOS > 2 THEN
        
            go_block('vsn');
            LOOP
              :VSN_PRDOS := 2;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :AMS_VLOR_CNSTTDO     := 0;
                :SNA_VLOR_CNSTTDO     := 0;
                :SUM_SNA_VLOR_CNSTTDO := 0;
              END IF;
              -- Se vuelve a dejar la asignacion del valor contituido porque no estaba tomado bien los valores en el registro de amntos_snstros.
              -- según pruebas pagos anticipados GGM. 04/02/2013              
              IF :SNA_DSCRPCION_ESTDO IS NULL THEN
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_ASGRDO * :VSN_PRDOS);
              ELSE
                :VSN.VSN_VLOR_CNSTTDO := :DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                :AMS_VLOR_CNSTTDO     := :AMS_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SNA_VLOR_CNSTTDO     := :SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
                :SUM_SNA_VLOR_CNSTTDO := :SUM_SNA_VLOR_CNSTTDO +
                                         (:DRV_VLOR_CNSTTDO * :VSN_PRDOS);
              
              END IF;
              VALOR_DESFASE := (:DRV_VLOR_AVSDO) * (PERIODOS - :VSN_PRDOS);
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :AMS_VLOR_AVSDO := 0;
              ELSE
                VALOR_DESFASE := 0;
              END IF;
              :AMS_VLOR_AVSDO     := :AMS_VLOR_CNSTTDO;
              :SNA_VLOR_AVSDO     := :SNA_VLOR_CNSTTDO;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_CNSTTDO;
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := VALOR_DESFASE;
                :DVA_DIAS_DSFSE := (PERIODOS - :VSN_PRDOS) * 30;
              END IF;
              :VSN.DRV_DIAS1 := :VSN.DRV_DIAS1 - :DVA_DIAS_DSFSE;
              IF :VSN.DRV_DIAS2 != 0 THEN
                :VSN.DRV_DIAS2 := :VSN.DRV_DIAS2 - 30;
              END IF;
              :VSN.DRV_FCHA_DSDE1 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1, -2);
              :VSN.DRV_FCHA_DSDE1 := :VSN.DRV_FCHA_DSDE1 + 1;
              IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA2, -1);
              END IF;
              /*            IF :VSN.DRV_FCHA_HSTA2 IS NOT NULL THEN
                :VSN.DRV_FCHA_DSDE2 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1);
                :VSN.DRV_FCHA_HSTA2 := ADD_MONTHS(:VSN.DRV_FCHA_HSTA1,1);
                :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,1)-1;
              ELSE
                :VSN.DRV_FCHA_HSTA1 := ADD_MONTHS(:VSN.DRV_FCHA_DSDE1,2)-1;
              END IF;*/
            
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
          END IF;
        end if;
      END IF;
    END IF;
    
    IF V_RESUL THEN   
		    UP_VLDAR_RGSTRO_SNSTRO;
		 END IF;
    
  END;
  :GLOBAL.GENERA := 'N';
  :GLOBAL.PRIMER := 'S';
  GO_ITEM('VSN_CNCPTO_VLOR');
  --  GO_ITEM('DVA_FCHA_MRA');
  :GLOBAL.CAMBIO_FECHA := 'S';
END;
