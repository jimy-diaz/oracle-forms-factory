-- Procedimientos/INSERTA_CONCEPTO_LIQUIDACION.prc, líneas 1-242
     1| --
     2| -- INSERTA_CONCEPTO_LIQUIDACION  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES (Table)
     6| --   LQDCNES_DTLLE (Table)
     7| --   VLRES_LQDCION (Table)
     8| --   VLRES_PRDCTO (Table)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    12| --
    13| CREATE OR REPLACE PROCEDURE ADMSISA.INSERTA_CONCEPTO_LIQUIDACION(NMRO_SLCTUD NUMBER,
    14|                                                          PRDO        VARCHAR2,
    15|                                                          SNSTRO      NUMBER,
    16|                                                          dsde        DATE,
    17|                                                          hsta        DATE,
    18|                                                          tpo_lqdcion IN OUT VARCHAR2,
    19|                                                          USUARIO     VARCHAR2,
    20|                                                          DIAS        NUMBER,
    21|                                                          FCHA_MRA    DATE,
    22|                                                          RAM_CDGO    VARCHAR2,
    23|                                                          CDGO_AMPRO  VARCHAR2,
    24|                                                          CNCPTO_VLOR VARCHAR2,
    25|                                                          VLOR        NUMBER,
    26|                                                          VLOR_ORGNAL NUMBER,
    27|                                                          ORGEN       VARCHAR2,
    28|                                                          FCHA_PGO    DATE,
    29|                                                          MENSAJE     OUT VARCHAR2) IS
    30| BEGIN
    31|   DECLARE
    32|     cursor c_lqdcnes_dtlle(fcha_dsde date, fcha_hsta date) is
    33|       select *
    34|         from lqdcnes_dtlle
    35|        where lqt_nmro_slctud = NMRO_SLCTUD
    36|          and lqt_tpo_lqdcion = tpo_lqdcion
    37|          and lqt_prdo = PRDO
    38|          and lqt_nmro_snstro = SNSTRO
    39|          and lqt_fcha_dsde = fcha_dsde
    40|          and lqt_fcha_hsta = fcha_hsta
    41|          and lqt_estdo_lqdcion = '01';
    42|     cursor c_lqdcnes_dtlle1 is
    43|       select max(lqt_serie)
    44|         from lqdcnes_dtlle
    45|        where lqt_nmro_slctud = NMRO_SLCTUD
    46|          and lqt_tpo_lqdcion = tpo_lqdcion
    47|          and lqt_prdo = PRDO;
    48|     p_lqdcnes_dtlle c_lqdcnes_dtlle%ROWTYPE;
    49|     serie           number;
    50|     MENSAJE         VARCHAR2(50);
    51|     PROCEDURE PR_ADICIONA_VALOR(NMRO_SLCTUD NUMBER,
    52|                                 TPO_LQDCION VARCHAR2,
    53|                                 PRDO        VARCHAR2,
    54|                                 SERIE       NUMBER,
    55|                                 RAM_CDGO    VARCHAR2,
    56|                                 CDGO_AMPRO  VARCHAR2,
    57|                                 CNCPTO_VLOR VARCHAR2,
    58|                                 VALOR       NUMBER,
    59|                                 VLOR_ORGNAL NUMBER) IS
    60|     EXISTE    NUMBER;
    61| 
    62|     BEGIN
    63|       -- MANTIS #46015  27/06/2015 GGM. SIEMPRE DEBE INSERTAR CUANDO ES UNA RECUPERACION
    64|       SELECT COUNT(8)
    65|         INTO EXISTE
    66|         FROM VLRES_PRDCTO
    67|        WHERE VPR_CDGO = CNCPTO_VLOR
    68|          AND VPR_ESTDO_CNTA = 'R';
    69|       IF NVL(EXISTE, 0) > 0 THEN
    70|         BEGIN
    71|           INSERT INTO VLRES_LQDCION
    72|           VALUES
    73|             (NMRO_SLCTUD,
    74|              TPO_LQDCION,
    75|              PRDO,
    76|              SERIE,
    77|              RAM_CDGO,
    78|              CDGO_AMPRO,
    79|              CNCPTO_VLOR,
    80|              USUARIO,
    81|              valor,
    82|              vlor_orgnal,
    83|              sysdate,
    84|              ORGEN,
    85|              null);
    86|         EXCEPTION
    87|           WHEN OTHERS THEN
    88|             RAISE_APPLICATION_ERROR(-20801,'Error insertando los valores de la liquidacion. < CNCPTO_VLOR >' || sqlerrm);
    89|         END;
    90|       ELSE
    91|         BEGIN
    92|           UPDATE VLRES_LQDCION
    93|              SET VLQ_VLOR = valor
    94|            WHERE VLQ_NMRO_SLCTUD = NMRO_SLCTUD
    95|              AND VLQ_TPO_LQDCION = TPO_LQDCION
    96|              AND VLQ_PRDO = PRDO
    97|              AND VLQ_SERIE = SERIE
    98|              AND VLQ_RAM_CDGO = RAM_CDGO
    99|              AND VLQ_CDGO_AMPRO = CDGO_AMPRO
   100|              AND VLQ_CNCPTO_VLOR = CNCPTO_VLOR;
   101|           IF SQL%NOTFOUND THEN
   102|             BEGIN
   103|               INSERT INTO VLRES_LQDCION
   104|               VALUES
   105|                 (NMRO_SLCTUD,
   106|                  TPO_LQDCION,
   107|                  PRDO,
   108|                  SERIE,
   109|                  RAM_CDGO,
   110|                  CDGO_AMPRO,
   111|                  CNCPTO_VLOR,
   112|                  USUARIO,
   113|                  valor,
   114|                  vlor_orgnal,
   115|                  sysdate,
   116|                  ORGEN,
   117|                  null);
   118|             EXCEPTION
   119|               WHEN OTHERS THEN
   120|                 RAISE_APPLICATION_ERROR(-20801, 'Error insertando los valores de la liquidacion.' || sqlerrm);
   121|             END;
   122|           END IF;
   123|         EXCEPTION
   124|           WHEN OTHERS THEN
   125|             RAISE_APPLICATION_ERROR(-20800,'Error actualizando los valores de la liquidacion.' ||sqlerrm);
   126|         END;
   127|       END IF;
   128|     END;
   129| 
   130|     PROCEDURE PR_INSERT_LIQUIDACIONES(NMRO_SLCTUD NUMBER,
   131|                                       PRDO        VARCHAR2,
   132|                                       TPO_LQDCION IN OUT VARCHAR2,
   133|                                       FCHA_PGO    DATE,
   134|                                       USUARIO     VARCHAR2) IS
   135|     BEGIN
   136|       DECLARE
   137|         FCHA_PGO1 DATE;
   138|         CURSOR C_LQDCNES IS
   139|           SELECT LQD_FCHA_PGO
   140|             FROM LQDCNES
   141|            WHERE LQD_NMRO_SLCTUD = NMRO_SLCTUD
   142|              AND LQD_TPO_LQDCION = TPO_LQDCION
   143|              AND LQD_PRDO = PRDO;
   144| 
   145|       BEGIN
   146|         OPEN C_LQDCNES;
   147|         FETCH C_LQDCNES
   148|           INTO FCHA_PGO1;
   149|         IF C_LQDCNES%NOTFOUND THEN
   150|           BEGIN
   151|             INSERT INTO LQDCNES
   152|             VALUES
   153|               (NMRO_SLCTUD, TPO_LQDCION, PRDO, FCHA_PGO, USUARIO, sysdate);
   154|             IF SQL%NOTFOUND THEN
   155|               RAISE_APPLICATION_ERROR(-20803,'No pudo Adicionar la Liquidacion ');
   156|             END IF;
   157|           EXCEPTION
   158|             WHEN OTHERS THEN
   159|               RAISE_APPLICATION_ERROR(-20804, 'Error al insertar la liquidacion');
   160|           END;
   161|         ELSE
   162|           IF FCHA_PGO1 != FCHA_PGO THEN
   163|             BEGIN
   164|               INSERT INTO LQDCNES
   165|               VALUES
   166|                 (NMRO_SLCTUD, '03', PRDO, FCHA_PGO, USUARIO, sysdate);
   167|               TPO_LQDCION := '03';
   168|               IF SQL%NOTFOUND THEN
   169|                 RAISE_APPLICATION_ERROR(-20805, 'No pudo Adicionar la Liquidacion ');
   170|               END IF;
   171|             EXCEPTION
   172|               WHEN DUP_VAL_ON_INDEX THEN
   173|                 TPO_LQDCION := '03';
   174|               WHEN OTHERS THEN
   175|                 RAISE_APPLICATION_ERROR(-20806, 'No adiciono la liquidacion, tipo ya existe');
   176|             END;
   177|           END IF;
   178|         END IF;
   179|         CLOSE C_LQDCNES;
   180|       END;
   181|     END;
   182|     --PROCESO PRINCIPAL
   183|   BEGIN
   184|     MENSAJE := NULL;
   185|     PR_INSERT_LIQUIDACIONES(NMRO_SLCTUD,
   186|                             PRDO,
   187|                             TPO_LQDCION,
   188|                             FCHA_PGO,
   189|                             USUARIO);
   190|     --   Busca la Maxima Serie que existe en la tabla para la solicitud,liquidacion Y fecha de pago
   191|     IF MENSAJE IS NULL THEN
   192|       OPEN c_lqdcnes_dtlle1;
   193|       FETCH c_lqdcnes_dtlle1
   194|         INTO serie;
   195|       IF serie is not null THEN
   196|         serie := serie + 1;
   197|       ELSE
   198|         serie := 1;
   199|       END IF;
   200|       OPEN c_lqdcnes_dtlle(dsde, hsta);
   201|       FETCH c_lqdcnes_dtlle
   202|         INTO p_lqdcnes_dtlle;
   203|       -- Cuando se produce un cambio de valor asegurado para el concepto siempre se inserta una
   204|       -- serie nueva en liquidaciones detalle con el fin de evitar la actualizacion del valor y perder
   205|       -- de esta manera el valor anterior
   206|       IF c_lqdcnes_dtlle%NOTFOUND OR ORGEN = 'A' THEN
   207|         BEGIN
   208|           INSERT INTO lqdcnes_dtlle
   209|           VALUES
   210|             (NMRO_SLCTUD,
   211|              tpo_lqdcion,
   212|              PRDO,
   213|              serie,
   214|              dsde,
   215|              hsta,
   216|              DIAS,
   217|              '01',
   218|              USUARIO,
   219|              sysdate,
   220|              FCHA_MRA,
   221|              SNSTRO,
   222|              RAM_CDGO);
   223|           p_lqdcnes_dtlle.lqt_serie := serie;
   224|         EXCEPTION
   225|           WHEN OTHERS THEN
   226|             RAISE_APPLICATION_ERROR(-20806,'Error insertando el detalle de la liquidacion.');
   227|         END;
   228|       END IF;
   229|       PR_ADICIONA_VALOR(NMRO_SLCTUD,
   230|                         TPO_LQDCION,
   231|                         PRDO,
   232|                         p_lqdcnes_dtlle.lqt_serie,
   233|                         RAM_CDGO,
   234|                         CDGO_AMPRO,
   235|                         CNCPTO_VLOR,
   236|                         VLOR,
   237|                         VLOR_ORGNAL);
   238|     END IF;
   239|   END;
   240| END;
   241| /
