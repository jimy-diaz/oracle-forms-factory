-- Procedimientos/PR_CORREGIR_LIQUIDACION.prc, líneas 1-177
     1| --
     2| -- PR_CORREGIR_LIQUIDACION  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   FU_RESTA_MES30 (Function)
     6| --   INSERTA_CONCEPTO_LIQUIDACION (Procedure)
     7| --   LQDCNES_DTLLE (Table)
     8| --   PKG_SINIESTROS (Package)
     9| --   VLRES_LQDCION (Table)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    13| --
    14| CREATE OR REPLACE PROCEDURE ADMSISA.PR_CORREGIR_LIQUIDACION(SOLICITUD   IN NUMBER,
    15|                                                     RAMO        VARCHAR2,
    16|                                                     POLIZA      IN NUMBER,
    17|                                                     CLASE       IN VARCHAR2,
    18|                                                     AMPARO      VARCHAR2,
    19|                                                     CONCEPTO    VARCHAR2,
    20|                                                     NUEVO_VALOR NUMBER,
    21|                                                     FCHA_DSDE   DATE,
    22|                                                     USUARIO     IN VARCHAR2,
    23|                                                     MENSAJE     IN OUT VARCHAR2) IS
    24|   /* Vamos a hacer la correccion para canon, mientras lo trabajamos generico */
    25|   FCHA_PGO    DATE;
    26|   FCHA_HSTA   DATE;
    27|   VALOR_NUEVO NUMBER(18, 2);
    28|   VALOR_ANTER NUMBER(18, 2);
    29|   VLOR        NUMBER(18, 2);
    30|   DIAS        NUMBER(4);
    31|   RAM_CDGO    VARCHAR2(2);
    32|   PRDO        VARCHAR2(6);
    33| 
    34| 
    35|   CURSOR C_LQDCNES_DTLLE(P_FCHA_DSDE DATE) IS
    36|     SELECT LQT_NMRO_SLCTUD,
    37|            LQT_TPO_LQDCION,
    38|            LQT_PRDO,
    39|            LQT_SERIE,
    40|            LQT_FCHA_DSDE,
    41|            LQT_FCHA_HSTA,
    42|            LQT_NMRO_DIAS,
    43|            LQT_ESTDO_LQDCION,
    44|            LQT_USER,
    45|            LQT_FCHA_MDFCCION,
    46|            LQT_FCHA_MRA,
    47|            LQT_NMRO_SNSTRO,
    48|            LQT_RAM_CDGO,
    49|            VLQ_NMRO_SLCTUD,
    50|            VLQ_TPO_LQDCION,
    51|            VLQ_PRDO,
    52|            VLQ_SERIE,
    53|            VLQ_RAM_CDGO,
    54|            VLQ_CDGO_AMPRO,
    55|            VLQ_CNCPTO_VLOR,
    56|            VLQ_USER,
    57|            VLQ_VLOR,
    58|            VLQ_VLOR_ORGNAL,
    59|            VLQ_FCHA_MDFCCION,
    60|            VLQ_ORGEN,
    61|            VLQ_DSCRPCION
    62|       FROM LQDCNES_DTLLE, VLRES_LQDCION
    63|      WHERE LQT_NMRO_SLCTUD = SOLICITUD
    64|        AND LQT_FCHA_HSTA >= P_FCHA_DSDE
    65|        AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD
    66|        AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
    67|        AND VLQ_PRDO = LQT_PRDO
    68|        AND VLQ_SERIE = LQT_SERIE
    69|        AND VLQ_RAM_CDGO = LQT_RAM_CDGO
    70|        AND VLQ_CDGO_AMPRO = '01'
    71|        AND VLQ_CNCPTO_VLOR = '01'
    72|        AND VLQ_ORGEN <> 'A';
    73| 
    74|   /*   SELECT *
    75|        FROM LQDCNES_DTLLE,VLRES_LQDCION
    76|       WHERE LQT_NMRO_SLCTUD = SOLICITUD
    77|         AND LQT_FCHA_HSTA   >= P_FCHA_DSDE
    78|         AND LQT_NMRO_SLCTUD = VLQ_NMRO_SLCTUD
    79|         AND LQT_TPO_LQDCION = VLQ_TPO_LQDCION
    80|         AND LQT_PRDO        = VLQ_PRDO
    81|         AND LQT_SERIE       = VLQ_SERIE
    82|         AND VLQ_RAM_CDGO    = RAM_CDGO
    83|         AND VLQ_CDGO_AMPRO  = CDGO_AMPRO
    84|         AND VLQ_CNCPTO_VLOR = CNCPTO_VLOR
    85|         AND VLQ_ORGEN       <> 'A';
    86|   */
    87|   P_LQDCNES_DTLLE C_LQDCNES_DTLLE%ROWTYPE;
    88| 
    89| BEGIN
    90|   RAM_CDGO    := RAMO;
    91|   VALOR_NUEVO := NUEVO_VALOR / 30;
    92|   -- FCHA_PGO := FU_BUSCAR_PROX_FECHA_PAGO(FCHA_AVSO,POLIZA,CLASE,RAM_CDGO,MENSAJE2,PRDO);
    93| 
    94|   OPEN C_LQDCNES_DTLLE(FCHA_DSDE);
    95|   LOOP
    96|       FETCH C_LQDCNES_DTLLE INTO P_LQDCNES_DTLLE;
    97|       IF C_LQDCNES_DTLLE%NOTFOUND THEN
    98|         EXIT;
    99|       END IF;
   100|       -- GGM. 13/03/2012 PAGOS ANTICIPADOS
   101|       BEGIN
   102|         FCHA_PGO := PKG_SINIESTROS.FUN_FECHA_PAGO(P_LQDCNES_DTLLE.LQT_NMRO_SLCTUD,
   103|                                                   P_LQDCNES_DTLLE.LQT_FCHA_MRA,
   104|                                                   POLIZA,CLASE,RAMO,PRDO);
   105|       EXCEPTION
   106| 	      WHEN OTHERS THEN
   107|  	        RAISE_APPLICATION_ERROR(-20501,'Error extrayendo la fecha de pago. '||SQLERRM);
   108|       END;
   109|       IF FCHA_PGO IS NULL THEN
   110|         RAISE_APPLICATION_ERROR(-20502,'No encontro fecha de pago. '||SQLERRM);
   111|       ELSE
   112|         VALOR_ANTER := P_LQDCNES_DTLLE.VLQ_VLOR_ORGNAL;
   113|         VLOR        := VALOR_NUEVO - VALOR_ANTER;
   114|         IF P_LQDCNES_DTLLE.LQT_FCHA_DSDE = FCHA_DSDE THEN
   115|           /* SE MULTIPLICA POR EL PERIODO PARA PODER AUMENTAR DE MANERA CORRECTA EL VALOR*/
   116|           --           PERIODO := P_LQDCNES_DTLLE.LQT_NMRO_DIAS /30;
   117|           --           VLOR        := VLOR * PERIODO;
   118|           null;
   119|         END IF;
   120|         FCHA_HSTA := P_LQDCNES_DTLLE.LQT_FCHA_HSTA;
   121|         IF VLOR <> 0 THEN
   122|           DIAS := FU_RESTA_MES30(FCHA_HSTA, FCHA_DSDE, MENSAJE);
   123|           BEGIN
   124|             INSERTA_CONCEPTO_LIQUIDACION(SOLICITUD,
   125|                                          PRDO,
   126|                                          P_LQDCNES_DTLLE.LQT_NMRO_SNSTRO,
   127|                                          FCHA_DSDE,
   128|                                          P_LQDCNES_DTLLE.LQT_FCHA_HSTA,
   129|                                          P_LQDCNES_DTLLE.LQT_TPO_LQDCION,
   130|                                          USUARIO,
   131|                                          DIAS,
   132|                                          P_LQDCNES_DTLLE.LQT_FCHA_MRA,
   133|                                          RAM_CDGO,
   134|                                          P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO,
   135|                                          P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR,
   136|                                          VLOR,
   137|                                          0,
   138|                                          'A',
   139|                                          FCHA_PGO,
   140|                                          MENSAJE);
   141|             IF MENSAJE IS NOT NULL THEN
   142|               RETURN;
   143|             END IF;
   144|           EXCEPTION
   145|             WHEN OTHERS THEN
   146|               MENSAJE := 'Error cambiando la liquidacion actual.';
   147|               RETURN;
   148|           END;
   149|           IF SQL%NOTFOUND THEN
   150|             MENSAJE := 'No se pudo Insertar el Valor Adicional en la Liquidacion ';
   151|           ELSE
   152|             UPDATE VLRES_LQDCION
   153|                SET VLQ_VLOR_ORGNAL = VLQ_VLOR_ORGNAL + VLOR
   154|              WHERE VLQ_NMRO_SLCTUD = P_LQDCNES_DTLLE.VLQ_NMRO_SLCTUD
   155|                AND VLQ_TPO_LQDCION = P_LQDCNES_DTLLE.VLQ_TPO_LQDCION
   156|                AND VLQ_PRDO = P_LQDCNES_DTLLE.VLQ_PRDO
   157|                AND VLQ_SERIE = P_LQDCNES_DTLLE.VLQ_SERIE
   158|                AND VLQ_RAM_CDGO = P_LQDCNES_DTLLE.VLQ_RAM_CDGO
   159|                AND VLQ_CDGO_AMPRO = P_LQDCNES_DTLLE.VLQ_CDGO_AMPRO
   160|                AND VLQ_CNCPTO_VLOR = P_LQDCNES_DTLLE.VLQ_CNCPTO_VLOR;
   161|             IF SQL%NOTFOUND THEN
   162|               MENSAJE := 'No se pudo Actualizar el Valor Original en la Liquidacion Anterior';
   163|             END IF;
   164|           END IF;
   165|           --          ELSE
   166|           --             MENSAJE := 'El Valor Actual es igual al Anterior';
   167|         END IF;
   168|         IF MENSAJE IS NULL THEN
   169|           EXIT;
   170|         END IF;
   171|       END IF;
   172|     END LOOP;
   173|     CLOSE C_LQDCNES_DTLLE;
   174| 
   175| END;
   176| /
