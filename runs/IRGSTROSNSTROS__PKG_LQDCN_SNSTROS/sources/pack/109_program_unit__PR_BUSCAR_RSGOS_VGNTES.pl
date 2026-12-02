-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9725-L10383 | PR_BUSCAR_RSGOS_VGNTES
/* Este procedimiento obtiene los valores asegurados para el amparo basico, cuando se digita
   la Solicitud */
PROCEDURE PR_BUSCAR_RSGOS_VGNTES IS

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
      CURSOR C_SRSGOS_RCBOS( FECHA_RECIBO DATE) IS 
        SELECT * FROM RSGOS_RCBOS 
         WHERE RIR_NMRO_ITEM          = :DVA.DVA_NMRO_SLCTUD
           AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= FECHA_RECIBO 
           AND RIR_FCHA_MDFCCION = (SELECT MAX(RIR_FCHA_MDFCCION) 
                                      FROM RSGOS_RCBOS
                                     WHERE RIR_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD
                                       AND TRUNC(RIR_FCHA_DSDE_ACTUAL) <= FECHA_RECIBO)
      ORDER BY RIR_FCHA_DSDE_ACTUAL DESC;
    
  P_RSGOS_VGNTES         C_SRSGOS_VGNTES%ROWTYPE;
  P_RSGOS_RCBOS          C_SRSGOS_RCBOS%ROWTYPE;
  VALOR_DESFASE          NUMBER(18,2); 
  PERIODOS               NUMBER(4);  
  REG_AMPARO             NUMBER(4);
  FCHA_SIGUIENTE         DATE; 
  DIAS                   NUMBER(4);  
  NUM_PERIODOS           NUMBER(4); 
  ENCONTRO               VARCHAR2(2):= 'SI';
  AMBOS                  VARCHAR2(1);
  fecha_retiro           DATE;
  MENSAJE                VARCHAR2(100);
  V_ENTRO                VARCHAR2(1):='N';
  VALOR_ANT              NUMBER;
  VALOR_1_01             NUMBER;
  VALOR_2_01             NUMBER;
  V_CANON                NUMBER;
  V_CUOTA                NUMBER;
  V_PRDO                 VARCHAR2(10); 

  /* El Proceso Obtiene los Valores de Riesgos Recibos */
  PROCEDURE RIESGO_PERIODO_ANTERIOR(P_PRDOS NUMBER,FCHA_DSDE DATE) IS
    CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO NUMBER,
                                P_RRA_NMRO_ITEM    NUMBER,
                                P_RRA_NMRO_PLZA    NUMBER,
                                P_RRA_CLSE_PLZA    VARCHAR2,
                                P_RRA_RAM_CDGO     VARCHAR2) IS 
      SELECT a.*,b.APR_DSCRPCION 
        FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
       WHERE b.APR_RAM_CDGO = a.RRA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO = a.RRA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RRA_NMRO_CRTFCDO  = P_RRA_NMRO_CRTFCDO      
         AND RRA_NMRO_ITEM     = P_RRA_NMRO_ITEM     
         AND RRA_NMRO_PLZA     = P_RRA_NMRO_PLZA       
         AND RRA_CLSE_PLZA     = P_RRA_CLSE_PLZA     
         AND RRA_RAM_CDGO      = P_RRA_RAM_CDGO;

    CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO   VARCHAR2,
                                P_RAV_NMRO_ITEM    NUMBER,
                                P_RAV_NMRO_CRTFCDO NUMBER,
                                P_RAV_NMRO_PLZA    NUMBER,
                                P_RAV_CLSE_PLZA    VARCHAR2,
                                P_RAV_RAM_CDGO     VARCHAR2 ) IS 
      SELECT * 
        FROM RSGOS_RCBOS_AVLOR
       WHERE RAV_CDGO_AMPRO     = P_RAV_CDGO_AMPRO             
         AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
         AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
         AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
         AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
         AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO ;           
                 
  P_RSGOS_RCBOS_AMPRO   C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
  P_RSGOS_RCBOS_AVLOR   C_SRSGOS_RCBOS_AVLOR%ROWTYPE;
  BEGIN
    IF :DVA_NMRO_PLZA IS NULL THEN
      :DVA_NMRO_PLZA        :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
    END IF;      
    OPEN  C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                               P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                               P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                               P_RSGOS_RCBOS.RIR_RAM_CDGO );     
    GO_BLOCK('AMS');  
    LOOP
      FETCH C_SRSGOS_RCBOS_AMPRO INTO P_RSGOS_RCBOS_AMPRO; 
      IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
        :SNA.SNA_VLOR_AVSDO           := :SNA.SNA_VLOR_AVSDO+
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS ;
        :SNA.SNA_VLOR_CNSTTDO         := :SNA.SNA_VLOR_CNSTTDO +
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :AMS_VLOR_AVSDO               := :AMS_VLOR_AVSDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE 
                                         * P_PRDOS;
        :AMS_VLOR_CNSTTDO             := :AMS_VLOR_CNSTTDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE
                                         * P_PRDOS;
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
        :DSP_APR_DSCRPCION            := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;  
      ELSE
        EXIT;     
      END IF;
    END LOOP;   
    :SNA.SVE_AMS_VLOR_AVSDO               := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO             := :AMS.AMS_VLOR_CNSTTDO;
    /* Trae todos los valores asegurados para los conceptos del amparo */
    OPEN  C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
    GO_BLOCK('VSN');
    LOOP
      FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
      IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        IF :VSN_CNCPTO_VLOR IS NULL THEN
          :VSN_PRDOS                 := P_PRDOS;            
          :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;
          :VSN.DRV_ASGRDO            := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;
          :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;
          :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO;
          :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;
          :VSN.DRV_DIAS2             := P_PRDOS *30;
          :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;
        ELSE       
          IF :VSN_CNCPTO_VLOR        =  P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR THEN             
            :VSN.DRV_VLOR_CNSTTDO    := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS);
            :VSN.DRV_VLOR_AVSDO      := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_AVSDO*:VSN_PRDOS);
            :VSN_PRDOS               := :VSN_PRDOS   + P_PRDOS; 
            :VSN.DRV_VLOR_AVSDO      := :VSN.DRV_VLOR_AVSDO /:VSN_PRDOS;
            :VSN.DRV_VLOR_CNSTTDO    := :VSN.DRV_VLOR_CNSTTDO/:VSN_PRDOS;
            :VSN.VSN_VLOR_AVSDO      := :VSN.VSN_VLOR_AVSDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
            :AMS.SVE_VSN_VLOR_AVSDO  := :VSN.VSN_VLOR_AVSDO;
            :VSN.VSN_VLOR_CNSTTDO    := :VSN.VSN_VLOR_CNSTTDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR* P_PRDOS);
            :AMS.SVE_VSN_VLOR_CNSTTDO:= :VSN.VSN_VLOR_CNSTTDO;
            :VSN.DRV_FCHA_DSDE2      := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2      := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;
            :VSN.DRV_DIAS2           := P_PRDOS *30;
            :VSN.DRV_VLOR2           := P_RSGOS_RCBOS_AVLOR.RAV_VLOR; 
          ELSE
            LOOP 
              NEXT_RECORD;
              IF :VSN_CNCPTO_VLOR  IS NULL THEN
                :VSN_PRDOS                 := P_PRDOS; 
                :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.RAV_CNCPTO_VLOR;  
                :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR; 
                :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
                :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
                :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO;   
                :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
                :VSN.DRV_DIAS2             := P_PRDOS *30;
                :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;  
                EXIT;
              END IF; 
            END LOOP;
          END IF;
        END IF;                                   
        NEXT_RECORD;               
      ELSE
        EXIT;
      END IF;
    END LOOP;    
    GO_RECORD(1);     
  END ;

/* El Proceso Obtiene los Valores de Riesgos Recibos y los convierte a conceptos de recuperacion */
  PROCEDURE RIESGO_PERIODO_ANTERIOR_R(P_PRDOS NUMBER,FCHA_DSDE DATE) IS
    CURSOR C_SRSGOS_RCBOS_AMPRO(P_RRA_NMRO_CRTFCDO  NUMBER,
                                P_RRA_NMRO_ITEM     NUMBER,
                                P_RRA_NMRO_PLZA     NUMBER,
                                P_RRA_CLSE_PLZA     VARCHAR2,
                                P_RRA_RAM_CDGO      VARCHAR2) IS 
      SELECT  a.*,b.APR_DSCRPCION 
        FROM RSGOS_RCBOS_AMPRO a, AMPROS_PRDCTO b
       WHERE  b.APR_RAM_CDGO = a.RRA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO =  a.RRA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RRA_NMRO_CRTFCDO  = P_RRA_NMRO_CRTFCDO      
         AND RRA_NMRO_ITEM     = P_RRA_NMRO_ITEM     
         AND RRA_NMRO_PLZA     = P_RRA_NMRO_PLZA       
         AND RRA_CLSE_PLZA     = P_RRA_CLSE_PLZA     
         AND RRA_RAM_CDGO      = P_RRA_RAM_CDGO;

    CURSOR C_SRSGOS_RCBOS_AVLOR(P_RAV_CDGO_AMPRO   VARCHAR2,
                                P_RAV_NMRO_ITEM    NUMBER,
                                P_RAV_NMRO_CRTFCDO NUMBER,
                                P_RAV_NMRO_PLZA    NUMBER,
                                P_RAV_CLSE_PLZA    VARCHAR2,
                                P_RAV_RAM_CDGO     VARCHAR2 ) IS 
      SELECT a.*, b.* 
        FROM RSGOS_RCBOS_AVLOR a,VLRES_PRDCTO b
       WHERE B.VPR_RAM_CDGO   = P_RAV_RAM_CDGO
         AND A.RAV_CNCPTO_VLOR   = B.VPR_CDGO
         AND RAV_CDGO_AMPRO     = P_RAV_CDGO_AMPRO             
         AND RAV_NMRO_ITEM      = P_RAV_NMRO_ITEM                  
         AND RAV_NMRO_CRTFCDO   = P_RAV_NMRO_CRTFCDO            
         AND RAV_NMRO_PLZA      = P_RAV_NMRO_PLZA             
         AND RAV_CLSE_PLZA      = P_RAV_CLSE_PLZA            
         AND RAV_RAM_CDGO       = P_RAV_RAM_CDGO;
             
  P_RSGOS_RCBOS_AMPRO   C_SRSGOS_RCBOS_AMPRO%ROWTYPE;
  P_RSGOS_RCBOS_AVLOR   C_SRSGOS_RCBOS_AVLOR%ROWTYPE;

  BEGIN
    IF :DVA_NMRO_PLZA IS NULL THEN
      :DVA_NMRO_PLZA        :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
      :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_RCBOS.RIR_NMRO_PLZA;
      :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_RCBOS.RIR_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_RSGOS_RCBOS.RIR_RAM_CDGO;
    END IF;      
    OPEN  C_SRSGOS_RCBOS_AMPRO(P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS.RIR_NMRO_ITEM,
                               P_RSGOS_RCBOS.RIR_NMRO_PLZA,
                               P_RSGOS_RCBOS.RIR_CLSE_PLZA,
                               P_RSGOS_RCBOS.RIR_RAM_CDGO);     
    GO_BLOCK('AMS');  
    LOOP
      FETCH C_SRSGOS_RCBOS_AMPRO INTO P_RSGOS_RCBOS_AMPRO; 
      IF C_SRSGOS_RCBOS_AMPRO%FOUND THEN
        :SNA.SNA_VLOR_AVSDO           := :SNA.SNA_VLOR_AVSDO+
                                         P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE *P_PRDOS ;
        :SNA.SNA_VLOR_CNSTTDO         := 0;
        :AMS_VLOR_AVSDO               := :AMS_VLOR_AVSDO  + P_RSGOS_RCBOS_AMPRO.RRA_VLOR_ASGRDO_FLTNTE 
                                         * P_PRDOS;
        :AMS_VLOR_CNSTTDO             := 0;  
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO;
        :DSP_APR_DSCRPCION            := P_RSGOS_RCBOS_AMPRO.APR_DSCRPCION;    
      ELSE
        EXIT;     
      END IF;
    END LOOP;     
    :SNA.SVE_AMS_VLOR_AVSDO           := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO         := :AMS.AMS_VLOR_CNSTTDO; 
      /* Trae todos los valores asegurados para los conceptos del amparo */  
    OPEN  C_SRSGOS_RCBOS_AVlOR(P_RSGOS_RCBOS_AMPRO.RRA_CDGO_AMPRO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_ITEM,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_CRTFCDO,
                               P_RSGOS_RCBOS_AMPRO.RRA_NMRO_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_CLSE_PLZA,
                               P_RSGOS_RCBOS_AMPRO.RRA_RAM_CDGO);
    GO_BLOCK('VSN');
    LOOP
      FETCH C_SRSGOS_RCBOS_AVLOR INTO P_RSGOS_RCBOS_AVLOR; 
      IF C_SRSGOS_RCBOS_AVLOR%FOUND THEN
        IF :VSN_CNCPTO_VLOR IS NULL THEN 
          :VSN_PRDOS                 := P_PRDOS; 
          :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION;  
          :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;   
          :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
          :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
          :VSN.DRV_VLOR_CNSTTDO      := 0;   
          :VSN.VSN_VLOR_CNSTTDO      := 0;
          :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;   
          :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
          :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
          :VSN.DRV_DIAS2             := P_PRDOS *30;
          :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO ;    
        ELSE
          IF :VSN_CNCPTO_VLOR  = P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION THEN
            :VSN.DRV_VLOR_CNSTTDO      := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_CNSTTDO*:VSN_PRDOS) ;
            :VSN.DRV_VLOR_AVSDO        := (P_RSGOS_RCBOS_AVLOR.RAV_VLOR*P_PRDOS)+(:VSN.DRV_VLOR_AVSDO*:VSN_PRDOS) ;               
            :VSN_PRDOS                 := :VSN_PRDOS   + P_PRDOS; 
            :VSN.DRV_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO /:VSN_PRDOS;            
            :VSN.DRV_VLOR_CNSTTDO      := 0; 
            :VSN.VSN_VLOR_AVSDO        := :VSN.VSN_VLOR_AVSDO +(P_RSGOS_RCBOS_AVLOR.RAV_VLOR * P_PRDOS);
            :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
            :VSN.VSN_VLOR_CNSTTDO      := 0;
            :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;
            :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
            :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
            :VSN.DRV_DIAS2             := P_PRDOS *30;
            :VSN.DRV_VLOR2             := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;  
          ELSE
            LOOP 
              NEXT_RECORD;
              IF :VSN_CNCPTO_VLOR  IS NULL THEN
                :VSN_PRDOS                 := P_PRDOS; 
                :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_RCBOS_AVLOR.VPR_VLOR_RCPRCION;  
                :VSN.DRV_VLOR_AVSDO        := P_RSGOS_RCBOS_AVLOR.RAV_VLOR;                    
                :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * P_PRDOS;
                :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
                :VSN.DRV_VLOR_CNSTTDO      := 0;   
                :VSN.VSN_VLOR_CNSTTDO      := 0;
                :AMS.SVE_VSN_VLOR_CNSTTDO  := 0;   
                :VSN.DRV_FCHA_DSDE2        := FCHA_DSDE;
                :VSN.DRV_FCHA_HSTA2        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
                :VSN.DRV_DIAS2             := P_PRDOS *30;
                :VSN.DRV_VLOR2             := :VSN.DRV_VLOR_CNSTTDO;  
                EXIT;
              END IF; 
            END LOOP;
          END IF;
        END IF;                                   
        NEXT_RECORD;
      ELSE
        EXIT;
      END IF;
    END LOOP;    
    GO_RECORD(1);     
  END ;

/* Se Busca si la Solicitud fue estudiada alguna Vez  */
  PROCEDURE BUSCA_ESTUDIO IS
    CURSOR C_SSLCTDES_ESTDIOS IS 
      SELECT a.*,b.ARR_NMRO_IDNTFCCION,b.ARR_TPO_IDNTFCCION    
        FROM SLCTDES_ESTDIOS a, ARRNDTRIOS b 
       WHERE SES_NMRO = ARR_NMRO_SLCTUD
         AND SES_NMRO = :DVA.DVA_NMRO_SLCTUD;
      P_SLCTDES_ESTDIOS      C_SSLCTDES_ESTDIOS%ROWTYPE;
 
  BEGIN
    OPEN C_SSLCTDES_ESTDIOS;    
    FETCH C_SSLCTDES_ESTDIOS INTO P_SLCTDES_ESTDIOS;
    IF C_SSLCTDES_ESTDIOS%NOTFOUND THEN
      MOSTRAR_MENSAJE ('La Solicitud nunca se ha estudiado','E',TRUE); 
    ELSE
      :GLOBAL.DIRECCION:='S';
      MOSTRAR_MENSAJE ('La Solicitud No esta en el Seguro, pero fue Estudiada','I',FALSE); 
      :DVA_NMRO_PLZA        :=  P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
      :DVA_CLSE_PLZA        :=  P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
      :DVA.DVA_RAM_CDGO     :=  P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      :SNA_NMRO_PLZA        :=  P_SLCTDES_ESTDIOS.SES_NMRO_PLZA;
      :SNA_CLSE_PLZA        :=  P_SLCTDES_ESTDIOS.SES_CLSE_PLZA;
      :SNA.SNA_RAM_CDGO     :=  P_SLCTDES_ESTDIOS.SES_RAM_CDGO;
      SHOW_window('PAGE_2');
      show_view('cg$page_5');
      go_block('DRC');
      GO_ITEM('DIRECCION');
    END IF;    
  END;

/* El Proceso Obtiene los Valores de Riesgos Vigentes */
  PROCEDURE RIESGO_PERIODO_ACTUAL(P_PRDOS NUMBER,FCHA_DSDE DATE,ENCONTRO IN OUT VARCHAR2) IS
    CURSOR C_SRSGOS_VGNTES_AMPRO(P_RVA_RAM_CDGO  VARCHAR2,
                                 P_RVA_NMRO_PLZA NUMBER,
                                 P_RVA_NMRO_ITEM NUMBER,
                                 P_RVA_CLSE_PLZA VARCHAR2) IS 
      SELECT a.*,b.APR_DSCRPCION 
        FROM RSGOS_VGNTES_AMPRO a, AMPROS_PRDCTO b
       WHERE b.APR_RAM_CDGO = a.RVA_RAM_CDGO 
         AND b.APR_CDGO_AMPRO =  a.RVA_CDGO_AMPRO 
         AND APR_TPO_AMPRO = 'B'
         AND RVA_RAM_CDGO  = P_RVA_RAM_CDGO
         AND RVA_NMRO_PLZA = P_RVA_NMRO_PLZA
         AND RVA_NMRO_ITEM = P_RVA_NMRO_ITEM 
         AND RVA_CLSE_PLZA = P_RVA_CLSE_PLZA 
          AND TRUNC(RVA_FCHA_DSDE_ACTUAL) <=TRUNC(FCHA_DSDE);

    CURSOR C_SRSGOS_VGNTES_AVLOR(P_RVL_RAM_CDGO VARCHAR2,
                                 P_RVL_NMRO_PLZA NUMBER,
                                 P_RVL_NMRO_ITEM NUMBER,
                                 P_RVL_CLSE_PLZA VARCHAR2,
                                 P_RVL_CDGO_AMPRO VARCHAR2) IS 
      SELECT *
        FROM RSGOS_VGNTES_AVLOR
       WHERE RVL_RAM_CDGO    =P_RVL_RAM_CDGO 
         AND RVL_NMRO_PLZA   =P_RVL_NMRO_PLZA 
         AND RVL_NMRO_ITEM   =P_RVL_NMRO_ITEM
         AND RVL_CLSE_PLZA   =P_RVL_CLSE_PLZA
         AND RVL_CDGO_AMPRO  =P_RVL_CDGO_AMPRO
       ORDER BY RVL_CNCPTO_VLOR;  -- MANTIS 25237 GGM. 14/04/2014
       
       
     P_RSGOS_VGNTES_AMPRO   C_SRSGOS_VGNTES_AMPRO%ROWTYPE;
     P_RSGOS_VGNTES_AVLOR   C_SRSGOS_VGNTES_AVLOR%ROWTYPE;

  BEGIN
    :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
    :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
    :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
    :SNA.SNA_NMRO_PLZA    :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
    :SNA.SNA_CLSE_PLZA    :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
    :SNA.SNA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
    ENCONTRO := 'NO';         
    OPEN  C_SRSGOS_VGNTES_AMPRO(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                                P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                P_RSGOS_VGNTES.RVI_CLSE_PLZA);
    GO_BLOCK('AMS');
    FIRST_RECORD;  
    LOOP
      FETCH C_SRSGOS_VGNTES_AMPRO INTO P_RSGOS_VGNTES_AMPRO; 
      IF C_SRSGOS_VGNTES_AMPRO%FOUND THEN        	
        :SNA.SNA_VLOR_AVSDO           := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :SNA.SNA_VLOR_CNSTTDO         := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE*P_PRDOS;
        :DVA.SVE_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SVE_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :DVA.SUM_SNA_VLOR_AVSDO       := :SNA.SNA_VLOR_AVSDO;
        :DVA.SUM_SNA_VLOR_CNSTTDO     := :SNA.SNA_VLOR_CNSTTDO;
        :SNA.SNA_CAUSA_SNSTRO         := '01';
        :SNA.SNA_FCHA_AVSO            := :DRV_FCHA_AVISO;
        :AMS_ESTDO                    := '02';
        :AMS_CDGO_AMPRO               := P_RSGOS_VGNTES_AMPRO.RVA_CDGO_AMPRO;
        :AMS_RAM_CDGO                 := P_RSGOS_VGNTES_AMPRO.RVA_RAM_CDGO;
        :AMS_VLOR_AVSDO               := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :AMS_VLOR_CNSTTDO             := P_RSGOS_VGNTES_AMPRO.RVA_VLOR_ASGRDO_FLTNTE *P_PRDOS;
        :DSP_APR_DSCRPCION            := P_RSGOS_VGNTES_AMPRO.APR_DSCRPCION; 
        ENCONTRO := 'SI';
        NEXT_RECORD;
      ELSE      	
        IF ENCONTRO = 'SI' THEN
          EXIT;
        ELSE
          ENCONTRO := 'NO';
          EXIT;     
        END IF;
      END IF;
    END LOOP;   
    GO_RECORD(1);

    :SNA.SVE_AMS_VLOR_AVSDO               := :AMS.AMS_VLOR_AVSDO;
    :SNA.SVE_AMS_VLOR_CNSTTDO             := :AMS.AMS_VLOR_CNSTTDO; 
    /* Trae todos los valores asegurados para los conceptos del amparo */         
    OPEN  C_SRSGOS_VGNTES_AVlOR(P_RSGOS_VGNTES.RVI_RAM_CDGO,
                                P_RSGOS_VGNTES.RVI_NMRO_PLZA,  
                                P_RSGOS_VGNTES.RVI_NMRO_ITEM,
                                P_RSGOS_VGNTES.RVI_CLSE_PLZA,
                                :AMS.AMS_CDGO_AMPRO);
    GO_BLOCK('VSN');
    FIRST_RECORD;
    LOOP
      FETCH C_SRSGOS_VGNTES_AVLOR INTO P_RSGOS_VGNTES_AVLOR; 
      IF C_SRSGOS_VGNTES_AVLOR%FOUND THEN
        :VSN_PRDOS                 := P_PRDOS; 
        :VSN.VSN_CNCPTO_VLOR       := P_RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR;  
        :VSN.DRV_ASGRDO            := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
        :VSN.DRV_VLOR_AVSDO        := P_RSGOS_VGNTES_AVLOR.RVL_VLOR; 
        :VSN.VSN_VLOR_AVSDO        := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
        :AMS.SVE_VSN_VLOR_AVSDO    := :VSN.VSN_VLOR_AVSDO;   
        :VSN.DRV_VLOR_CNSTTDO      := P_RSGOS_VGNTES_AVLOR.RVL_VLOR;   
        :VSN.VSN_VLOR_CNSTTDO      := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
        :AMS.SVE_VSN_VLOR_CNSTTDO  := :VSN.VSN_VLOR_CNSTTDO; 
        :VSN.DRV_FCHA_DSDE1        := FCHA_DSDE;
        :VSN.DRV_FCHA_HSTA1        := ADD_MONTHS(FCHA_DSDE,P_PRDOS)-1;    
        :VSN.DRV_DIAS1             := P_PRDOS *30;
        :VSN.DRV_VLOR1             := :VSN.DRV_VLOR_CNSTTDO ;           
        :VSN.DRV_FCHA_DSDE2        := null;
        :VSN.DRV_FCHA_HSTA2        := null;    
        :VSN.DRV_DIAS2             := 0;
        :VSN.DRV_VLOR2             := 0;  
        NEXT_RECORD;                
      ELSE
        EXIT;
      END IF;
    END LOOP;   
    GO_RECORD(1);    
  END; 

/* PROCESO PRINCIPAL */  
  BEGIN   
    :RETIRADA := 'S';
    :GLOBAL.GENERA   := 'S';
    :GLOBAL.YA_GENERO := 'S';
    AMBOS := 'N';
    :DVA.SUM_SNA_VLOR_AVSDO   := 0; 
    :DVA.SUM_SNA_VLOR_CNSTTDO := 0;
    IF :GLOBAL.ADICIONALES = 'N' THEN
      OPEN C_SRSGOS_VGNTES; 
      FETCH C_SRSGOS_VGNTES INTO P_RSGOS_VGNTES;  
      IF C_SRSGOS_VGNTES%FOUND THEN
        IF trunc(:DVA.DVA_FCHA_MRA)  >= trunc(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN    
          RIESGO_PERIODO_ACTUAL(:GLOBAL.PERIODOS,:DVA_FCHA_MRA,ENCONTRO);         
          IF ENCONTRO = 'NO' THEN
            :SNA.SNA_DSCRPCION_ESTDO := 'A';
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
            DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
            FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;   
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE  C_SRSGOS_RCBOS;
              NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
              ENCONTRO := 'SI';
              RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO); 
              GO_BLOCK('AMS');
              FIRST_RECORD;          
              RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA);            
              AMBOS := 'S';
            END IF;
          END IF;
        ELSE
          /* El Riesgo Vigente no corresponde a la fecha de Mora  pero revisamos si estaba
                        vigente en Riesgos Recibos */
          IF :DVA.DVA_FCHA_MRA  < P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL THEN 
            /* Revisa si el periodo siguiente a la fecha de mora esta en el riesgo vigente */
            FCHA_SIGUIENTE := :DVA.DVA_FCHA_MRA + 31;
            DIAS  :=  TO_NUMBER(TO_CHAR(FCHA_SIGUIENTE ,'dd'));
            FCHA_SIGUIENTE  := FCHA_SIGUIENTE -DIAS +1;
            OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
            FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
            IF C_SRSGOS_RCBOS%FOUND THEN
              CLOSE  C_SRSGOS_RCBOS;
              IF TRUNC(FCHA_SIGUIENTE)  >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO);                
                RIESGO_PERIODO_ANTERIOR(1,:DVA_FCHA_MRA);               
                AMBOS := 'S';
                :SNA.SNA_DSCRPCION_ESTDO := 'A';
              ELSE            	
                RIESGO_PERIODO_ANTERIOR(:GLOBAL.PERIODOS,:DVA_FCHA_MRA);               
              END IF;
            ELSE
              CLOSE  C_SRSGOS_RCBOS;
              IF TRUNC(FCHA_SIGUIENTE)  >= TRUNC(P_RSGOS_VGNTES.RVI_FCHA_DSDE_ACTUAL) THEN
                :GLOBAL.CAMBIO_FECHA := 'N';
                :GLOBAL.RETIRO   := 'S';
                NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;
                RIESGO_PERIODO_ACTUAL(NUM_PERIODOS,FCHA_SIGUIENTE,ENCONTRO);    
              ELSE
                OPEN C_SRSGOS_RCBOS(FCHA_SIGUIENTE); 
                FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
                IF C_SRSGOS_RCBOS%FOUND THEN
                  NUM_PERIODOS := TO_NUMBER(:GLOBAL.PERIODOS) - 1;                  
                  RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,FCHA_SIGUIENTE);                
                ELSE
                  :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
                  :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
                  :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
                  BUSCA_ESTUDIO;
                END IF;
              END IF; 
            END IF;
          ELSE
            :DVA_NMRO_PLZA        :=  P_RSGOS_VGNTES.RVI_NMRO_PLZA;
            :DVA_CLSE_PLZA        :=  P_RSGOS_VGNTES.RVI_CLSE_PLZA;
            :DVA.DVA_RAM_CDGO     :=  P_RSGOS_VGNTES.RVI_RAM_CDGO;
            BUSCA_ESTUDIO;
          END IF;
        END IF;
      ELSE
        /* Es Posible que este Retirado del Seguro. En ese caso revisamos si estaba en el seguro en la 
           Fecha de Mora */
        mostrar_mensaje('La solicitud se encuentra retirada.','I',FALSE);
        OPEN C_SRSGOS_RCBOS(:DVA.DVA_FCHA_MRA); 
        FETCH C_SRSGOS_RCBOS INTO P_RSGOS_RCBOS;
        IF C_SRSGOS_RCBOS%FOUND THEN
          BEGIN
            SELECT REN_FCHA_NVDAD 
              INTO FECHA_RETIRO
              FROM RSGOS_RCBOS_NVDAD
             WHERE REN_CDGO_AMPRO = '01'
               AND REN_NMRO_ITEM  = :DVA_NMRO_SLCTUD
               AND REN_NMRO_PLZA  = :DVA_NMRO_PLZA
               AND REN_CLSE_PLZA  = :DVA_CLSE_PLZA
               AND REN_RAM_CDGO   = :DVA_RAM_CDGO
               AND REN_TPO_NVDAD  = '02'
               AND REN_NMRO_CRTFCDO = P_RSGOS_RCBOS.RIR_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('No se encontro la fecha de retiro del riesgo','e',TRUE);
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al consultar la fecha de retiro del riesgo','e',TRUE);    
          END;
          NUM_PERIODOS := TRAER_PERIODOS(FECHA_RETIRO,MENSAJE,V_PRDO);
          

          :GLOBAL.CAMBIO_FECHA := 'N';
          :GLOBAL.RETIRO   := 'S';
          IF NUM_PERIODOS =  1 THEN         	
            RIESGO_PERIODO_ANTERIOR(NUM_PERIODOS,:DVA_FCHA_MRA);             
          ELSE
            :RETIRADA := 'R';
            PERIODOS := 2;
            RIESGO_PERIODO_ANTERIOR_R(PERIODOS,:DVA_FCHA_MRA); 
            go_block('vsn');
            LOOP
              :VSN_PRDOS := PERIODOS;
              VALOR_DESFASE := (:VSN.VSN_VLOR_CNSTTDO/NUM_PERIODOS) * (PERIODOS);
              IF :VSN_CNCPTO_VLOR = '01' THEN
                :DVA_VLOR_DSFSE := (:VSN.VSN_VLOR_CNSTTDO/PERIODOS) * (PERIODOS);
                :DVA_DIAS_DSFSE := (PERIODOS) * 30;
                :GLOBAL.INSERTAR_RECUPERACION:= 'S';  
              END IF;
              :AMS_VLOR_AVSDO := :AMS_VLOR_AVSDO + VALOR_DESFASE;
              :SNA_VLOR_AVSDO := :SNA_VLOR_AVSDO + VALOR_DESFASE;
              :SUM_SNA_VLOR_AVSDO := :SUM_SNA_VLOR_AVSDO + VALOR_DESFASE;
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                EXIT;
              ELSE
                NEXT_RECORD;
              END IF;
            END LOOP;
          END IF;
        ELSE
          /* Si no se Encuentra en Riesgos Vigentes ni en Riesgos Recibos se revisa si la Solicitud fue Estudiada 
             alguna vez, si es asi se recibe el siniestro */
          BUSCA_ESTUDIO;
        END IF;
      END IF; 
      IF :DVA_FCHA_MRA < :VSN.DRV_FCHA_DSDE1 AND AMBOS = 'N' THEN
        :DVA_FCHA_MRA  := :VSN.DRV_FCHA_DSDE1;
      END IF;
    END IF;
    
    IF V_RESUL THEN   
		    UP_VLDAR_RGSTRO_SNSTRO;
		END IF;
    
  END;   
  :GLOBAL.GENERA   := 'N';
  :GLOBAL.PRIMER   := 'S';
  GO_BLOCK('DVA');
  GO_ITEM('DVA_FCHA_MRA');
END;
