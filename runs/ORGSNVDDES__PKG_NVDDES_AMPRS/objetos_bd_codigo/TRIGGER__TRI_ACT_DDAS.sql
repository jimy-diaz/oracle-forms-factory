-- Triggers/TRI_ACT_DDAS.trg, líneas 1-255
     1| --
     2| -- TRI_ACT_DDAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   VLRES_LQDCION (Table)
     6| --   AVSOS_SNSTROS (Table)
     7| --   DDAS_PLZAS (Table)
     8| --   DEUDA_CARGO_POLIZA (Procedure)
     9| --   LQDCNES_DTLLE (Table)
    10| --   VLRES_DDAS (Table)
    11| --   VLRES_PRDCTO (Table)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --
    15| CREATE OR REPLACE TRIGGER ADMSISA.TRI_ACT_DDAS AFTER UPDATE OR INSERT ON "ADMSISA"."VLRES_LQDCION" 
    16| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    17| DECLARE
    18|   FCHA_MRA DATE;
    19|   FECHA_D  DATE;
    20|   FECHA_H  DATE;
    21|   POLIZA   NUMBER;
    22|   DIAS     NUMBER;
    23|   DEUDA    NUMBER;
    24|   DEUDA1   NUMBER;
    25|   V_VLQ_VLOR NUMBER;
    26|   V_FECHA_D  DATE;
    27|   V_FECHA_H  DATE;
    28|   V_FECHA_DESDE  DATE;
    29|   V_FECHA_HASTA DATE;
    30|   V_TIPO   VLRES_PRDCTO.VPR_TPO_VLOR%TYPE;
    31| 
    32| BEGIN
    33|   IF INSERTING THEN
    34|     IF (:NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN NOT IN ('E', 'N', 'A')) OR
    35|        (:NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'E' AND
    36|        :NEW.VLQ_CNCPTO_VLOR = 'RET') THEN
    37|       BEGIN
    38|         SELECT LQT_FCHA_MRA,
    39|                LQT_FCHA_DSDE,
    40|                LQT_FCHA_HSTA,
    41|                LQT_NMRO_DIAS,
    42|                SNA_NMRO_PLZA
    43|           INTO FCHA_MRA, FECHA_D, FECHA_H, DIAS, POLIZA
    44|           FROM LQDCNES_DTLLE, AVSOS_SNSTROS
    45|          WHERE LQT_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
    46|            AND LQT_TPO_LQDCION = :NEW.VLQ_TPO_LQDCION
    47|            AND LQT_PRDO = :NEW.VLQ_PRDO
    48|            AND LQT_SERIE = :NEW.VLQ_SERIE
    49|            AND SNA_NMRO_ITEM = LQT_NMRO_SLCTUD
    50|            AND SNA_FCHA_SNSTRO = LQT_FCHA_MRA;
    51|       EXCEPTION
    52|         WHEN NO_DATA_FOUND THEN
    53|           RAISE_APPLICATION_ERROR(-20501,'Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ' ||SQLERRM);
    54|       END;
    55|     
    56|       BEGIN
    57|         SELECT VPR_TPO_VLOR
    58|           INTO V_TIPO
    59|           FROM VLRES_PRDCTO
    60|          WHERE VPR_CDGO = :NEW.VLQ_CNCPTO_VLOR;
    61|       EXCEPTION
    62|         WHEN OTHERS THEN
    63|           RAISE_APPLICATION_ERROR(-20506,'Error consultando el tipo del concepto... ' || sqlerrm);
    64|       END;
    65|     
    66|       IF V_TIPO = 'S' THEN
    67|         BEGIN
    68|           DEUDA := ROUND(:NEW.VLQ_VLOR * DIAS * (-1), 0);
    69| 
    70|           DEUDA_CARGO_POLIZA(POLIZA,
    71|                              '00',
    72|                              '12',
    73|                              :NEW.VLQ_NMRO_SLCTUD,
    74|                              FCHA_MRA,
    75|                              :NEW.VLQ_CNCPTO_VLOR,
    76|                              DEUDA,
    77|                              FECHA_D,
    78|                              FECHA_H,
    79|                              :NEW.VLQ_ORGEN);
    80|         EXCEPTION
    81|           WHEN OTHERS THEN
    82|             RAISE_APPLICATION_ERROR(-20502,'Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ' ||SQLERRM);
    83|         END;
    84|       ELSE
    85|         IF :NEW.VLQ_CNCPTO_VLOR = 'RET' THEN
    86|           BEGIN
    87|             DEUDA := ROUND(:NEW.VLQ_VLOR * DIAS * (-1), 0);
    88|             DEUDA_CARGO_POLIZA(POLIZA,
    89|                                '00',
    90|                                '12',
    91|                                :NEW.VLQ_NMRO_SLCTUD,
    92|                                FCHA_MRA,
    93|                                :NEW.VLQ_CNCPTO_VLOR,
    94|                                DEUDA,
    95|                                FECHA_D,
    96|                                FECHA_H,
    97|                                :NEW.VLQ_ORGEN);
    98|           EXCEPTION
    99|             WHEN OTHERS THEN
   100|               RAISE_APPLICATION_ERROR(-20502,'Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliza ' ||SQLERRM);
   101|           END;
   102|         END IF;
   103|       END IF;
   104|     END IF;
   105|   
   106|   ELSIF UPDATING THEN
   107|     IF :NEW.VLQ_VLOR < 0 AND :NEW.VLQ_ORGEN = 'D' THEN 
   108|       BEGIN
   109|         SELECT LQT_FCHA_MRA,
   110|                LQT_FCHA_DSDE,
   111|                LQT_FCHA_HSTA,
   112|                LQT_NMRO_DIAS,
   113|                SNA_NMRO_PLZA
   114|           INTO FCHA_MRA, FECHA_D, FECHA_H, DIAS, POLIZA
   115|           FROM LQDCNES_DTLLE, AVSOS_SNSTROS
   116|          WHERE LQT_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   117|            AND LQT_TPO_LQDCION = :NEW.VLQ_TPO_LQDCION
   118|            AND LQT_PRDO = :NEW.VLQ_PRDO
   119|            AND LQT_SERIE = :NEW.VLQ_SERIE
   120|            AND SNA_NMRO_ITEM = LQT_NMRO_SLCTUD
   121|            AND SNA_FCHA_SNSTRO = LQT_FCHA_MRA;
   122|       EXCEPTION
   123|         WHEN NO_DATA_FOUND THEN
   124|           RAISE_APPLICATION_ERROR(-20503,'Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ' || SQLERRM);
   125|       END;
   126|       -- MANTIS 59898 GGM 06/12/2017
   127|       IF :OLD.VLQ_VLOR < 0 THEN
   128|         IF :OLD.VLQ_ORGEN = 'A' THEN    
   129|           V_VLQ_VLOR := :OLD.VLQ_VLOR * (-1);
   130|         ELSE
   131|           V_VLQ_VLOR := :OLD.VLQ_VLOR;
   132|         END IF;
   133|       END IF;
   134|       
   135|       DEUDA := ROUND((:NEW.VLQ_VLOR - V_VLQ_VLOR) * DIAS * (-1), 0);
   136|       
   137|       BEGIN
   138|         SELECT DDP_VLOR_DDA, DDP_FCHA_DSDE,DDP_FCHA_HSTA
   139|           INTO DEUDA1  , V_FECHA_D, V_FECHA_H
   140|           FROM DDAS_PLZAS
   141|          WHERE DDP_NMRO_PLZA = POLIZA
   142|            AND DDP_CLSE_PLZA = '00'
   143|            AND DDP_RAM_CDGO = '12'
   144|            AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   145|            AND DDP_FCHA_MRA = FCHA_MRA
   146|            AND DDP_ORGEN = 'D'
   147|            AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   148|            AND DDP_SERIE = (SELECT MAX(DDP_SERIE)
   149|                               FROM DDAS_PLZAS
   150|                              WHERE DDP_NMRO_PLZA = POLIZA
   151|                                AND DDP_CLSE_PLZA = '00'
   152|                                AND DDP_RAM_CDGO = '12'
   153|                                AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   154|                                AND DDP_FCHA_MRA = FCHA_MRA
   155|                                AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   156|                                AND DDP_ORGEN = 'D');                               
   157| 
   158|       EXCEPTION
   159|         WHEN OTHERS THEN
   160|           DEUDA1 := 0;
   161|       END;  
   162|                           
   163|      -- MANTIS 59898 GGM 06/12/2017   
   164|      -- SE CAMBIA EL IF YA QUE SE TIENE QUE CALCULAR LA DEUDA TOTAL PARA UTILIZAR ESE IF Y SOLO ES CON LA MISMA TABLA  
   165|      IF TRUNC(FECHA_D) = TRUNC(V_FECHA_D) AND TRUNC(FECHA_H) = TRUNC(V_FECHA_H) THEN
   166|         BEGIN
   167|           UPDATE DDAS_PLZAS
   168|              SET DDP_VLOR_DDA = DDP_VLOR_DDA + DEUDA
   169|            WHERE DDP_NMRO_PLZA = POLIZA
   170|              AND DDP_CLSE_PLZA = '00'
   171|              AND DDP_RAM_CDGO = '12'
   172|              AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   173|              AND DDP_FCHA_MRA = FCHA_MRA
   174|              AND DDP_ORGEN = 'D'
   175|              AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   176|              AND DDP_SERIE = (SELECT MAX(DDP_SERIE)
   177|                                 FROM DDAS_PLZAS
   178|                                WHERE DDP_NMRO_PLZA = POLIZA
   179|                                  AND DDP_CLSE_PLZA = '00'
   180|                                  AND DDP_RAM_CDGO = '12'
   181|                                  AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   182|                                  AND DDP_FCHA_MRA = FCHA_MRA
   183|                                  AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   184|                                  AND DDP_ORGEN = 'D');
   185|           IF SQL%NOTFOUND THEN
   186|             RAISE_APPLICATION_ERROR(-20504,'No actualiz� deudas polizas de la desocupacion ' || SQLERRM);
   187|           END IF;
   188|         EXCEPTION
   189|           WHEN OTHERS THEN
   190|             RAISE_APPLICATION_ERROR(-20505,'Error actualizando deudas polizas de la desocupacion ' ||sqlerrm);
   191|         END;
   192|       
   193|         BEGIN
   194|           UPDATE VLRES_DDAS
   195|              SET VLD_VLOR_PGDO_AFNZDO = VLD_VLOR_PGDO_AFNZDO + DEUDA,
   196|                  VLD_VLOR_CNSTTDO     = VLD_VLOR_CNSTTDO + DEUDA
   197|            WHERE VLD_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   198|              AND VLD_FCHA_MRA = FCHA_MRA
   199|              AND VLD_CNCPTO_VLOR = :NEW.VLQ_CNCPTO_VLOR;
   200|           IF SQL%NOTFOUND THEN
   201|             RAISE_APPLICATION_ERROR(-20506,'No actualiz� la deuda del inquilino en la desocupacion ' ||SQLERRM);
   202|           END IF;
   203|         EXCEPTION
   204|           WHEN OTHERS THEN
   205|             RAISE_APPLICATION_ERROR(-20507,'Error actualizando la deuda del inquilino en la desocupacion ' ||sqlerrm);
   206|         END;
   207|       ELSE
   208|         DEUDA := ROUND(:NEW.VLQ_VLOR * DIAS * (-1), 0);
   209|         IF FECHA_D < V_FECHA_D THEN
   210|           V_FECHA_DESDE := FECHA_D;
   211|         ELSE
   212|           V_FECHA_DESDE := V_FECHA_D;
   213|         END IF;
   214|         
   215|         IF FECHA_H > V_FECHA_H THEN
   216|           V_FECHA_HASTA :=FECHA_H;
   217|         ELSE
   218|           V_FECHA_HASTA := V_FECHA_H;
   219|         END IF;
   220|         
   221|         BEGIN
   222|           UPDATE DDAS_PLZAS
   223|              SET DDP_VLOR_DDA = DDP_VLOR_DDA + DEUDA,
   224|                  DDP_FCHA_DSDE = V_FECHA_DESDE,
   225|                  DDP_FCHA_HSTA = V_FECHA_HASTA
   226|            WHERE DDP_NMRO_PLZA = POLIZA
   227|              AND DDP_CLSE_PLZA = '00'
   228|              AND DDP_RAM_CDGO = '12'
   229|              AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   230|              AND DDP_FCHA_MRA = FCHA_MRA
   231|              AND DDP_ORGEN = 'D'
   232|              AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   233|              AND DDP_SERIE = (SELECT MAX(DDP_SERIE)
   234|                                 FROM DDAS_PLZAS
   235|                                WHERE DDP_NMRO_PLZA = POLIZA
   236|                                  AND DDP_CLSE_PLZA = '00'
   237|                                  AND DDP_RAM_CDGO = '12'
   238|                                  AND DDP_NMRO_SLCTUD = :NEW.VLQ_NMRO_SLCTUD
   239|                                  AND DDP_FCHA_MRA = FCHA_MRA
   240|                                  AND DDP_CNCPTO = :NEW.VLQ_CNCPTO_VLOR
   241|                                  AND DDP_ORGEN = 'D');
   242|           IF SQL%NOTFOUND THEN
   243|             RAISE_APPLICATION_ERROR(-20504,'No actualiz� deudas polizas de la desocupacion ' || SQLERRM);
   244|           END IF;
   245|         EXCEPTION
   246|           WHEN OTHERS THEN
   247|             RAISE_APPLICATION_ERROR(-20505,'Error actualizando deudas polizas de la desocupacion ' ||sqlerrm);
   248|         END;
   249|       END IF;
   250|     END IF;
   251|   END IF;
   252| 
   253| END TRI_ACT_DDAS;
   254| /
