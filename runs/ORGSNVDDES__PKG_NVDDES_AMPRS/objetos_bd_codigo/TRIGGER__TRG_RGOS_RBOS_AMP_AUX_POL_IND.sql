-- Triggers/TRG_RGOS_RBOS_AMP_AUX_POL_IND.trg, líneas 1-239
     1| --
     2| -- TRG_RGOS_RBOS_AMP_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_AMPRO (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_AMPRO_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBOS_AMP_AUX_POL_IND
    14|   AFTER INSERT OR UPDATE ON ADMSISA.RSGOS_RCBOS_AMPRO
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBOS_AMPRO_AUX_POL_IND.RRA_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| BEGIN
    21| 
    22|   BEGIN
    23|     SELECT POL_TPOPLZA
    24|       INTO V_TPO_PLZA
    25|       FROM PLZAS P
    26|      WHERE P.POL_NMRO_PLZA = :NEW.RRA_NMRO_PLZA
    27|        AND P.POL_CDGO_CLSE = :NEW.RRA_CLSE_PLZA
    28|        AND P.POL_RAM_CDGO = :NEW.RRA_RAM_CDGO;
    29|   EXCEPTION
    30|     WHEN NO_DATA_FOUND THEN
    31|       RAISE_APPLICATION_ERROR(-20001,
    32|                               'No se encuentra Tipo de Plza' || SQLERRM);
    33|       RETURN;
    34|   END;
    35| 
    36|   IF V_TPO_PLZA = 'I' THEN
    37|   
    38|     BEGIN
    39|       SELECT TIPO_MOVIMIENTO
    40|         INTO V_TIP_MOV
    41|         FROM POLIZAS_SIMON P
    42|        WHERE P.COD_CIA = 3
    43|          AND P.COD_SECC = 37
    44|          AND P.COD_RAMO = 486
    45|          AND P.ESTADO_CARGUE_SIMON = 'C'
    46|          AND P.ESTADO_CARGUE_SAI IS NULL
    47|          AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    48|          AND P.SOLICITUD = :NEW.RRA_NMRO_ITEM;
    49|         /* AND P.SECUENCIA =
    50|              (SELECT MAX(A.SECUENCIA)
    51|               FROM POLIZAS_SIMON A
    52|               WHERE A.POLIZA_SIMON = P.POLIZA_SIMON)*/
    53|    EXCEPTION
    54|        WHEN TOO_MANY_ROWS THEN
    55|         SELECT TIPO_MOVIMIENTO
    56|           INTO V_TIP_MOV
    57|           FROM POLIZAS_SIMON P
    58|          WHERE P.COD_CIA = 3
    59|            AND P.COD_SECC = 37
    60|            AND P.COD_RAMO = 486
    61|            AND P.ESTADO_CARGUE_SIMON = 'C'
    62|            AND P.ESTADO_CARGUE_SAI IS NULL
    63|            AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    64|            AND P.SOLICITUD = :NEW.RRA_NMRO_ITEM 
    65|            AND P.SECUENCIA IN
    66|                (SELECT MIN(A.SECUENCIA)
    67|                   FROM POLIZAS_SIMON A
    68|                  WHERE A.COD_CIA = 3
    69|                    AND A.COD_SECC = 37
    70|                    AND A.COD_RAMO = 486
    71|                    AND A.ESTADO_CARGUE_SIMON = 'C'
    72|                    AND A.ESTADO_CARGUE_SAI IS NULL
    73|                    AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    74|                    AND A.SOLICITUD = :NEW.RRA_NMRO_ITEM);
    75|       WHEN OTHERS THEN
    76|         RAISE_APPLICATION_ERROR(-20001,
    77|                                 'Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_IND - Solicitud: ' ||
    78|                                 :NEW.RRA_NMRO_ITEM || '-' || SQLERRM);
    79|     END;
    80|   
    81|     IF V_TIP_MOV = 4 THEN
    82|       V_TIP_EJE := 'CAN';
    83|     ELSIF V_TIP_MOV = 2 THEN
    84|       V_TIP_EJE := 'MDE';
    85|     ELSIF V_TIP_MOV = 5 THEN
    86|       V_TIP_EJE := 'REH';
    87|     ELSIF V_TIP_MOV = 3 THEN
    88|       V_TIP_EJE := 'REN';
    89|     END IF;
    90|   
    91|     IF V_TIP_MOV != 5 THEN
    92|     
    93|       IF INSERTING THEN
    94|       
    95|         BEGIN
    96|           INSERT INTO RSGOS_RCBOS_AMPRO_AUX_POL_IND
    97|             (RRA_TIP_MOVIMIENTO,
    98|              RRA_TIP_EJECUCION,
    99|              RRA_CDGO_AMPRO,
   100|              RRA_NMRO_CRTFCDO,
   101|              RRA_NMRO_ITEM,
   102|              RRA_NMRO_PLZA,
   103|              RRA_CLSE_PLZA,
   104|              RRA_RAM_CDGO,
   105|              RRA_NMRO_IDNTFCCION,
   106|              RRA_TPO_IDNTFCCION,
   107|              RRA_VLOR_ASGRDO_TTAL,
   108|              RRA_VLOR_ASGRDO_FLTNTE,
   109|              RRA_VLOR_PRMA_NTA,
   110|              RRA_VLOR_PRMA_ANUAL,
   111|              RRA_FCHA_DSDE_ACTUAL,
   112|              RRA_FCHA_HSTA_ACTUAL,
   113|              RRA_DIAS_VGNCIA_ACTUAL,
   114|              RRA_TPO_TSA,
   115|              RRA_TSA_AMPRO,
   116|              RRA_PRCNTJE_DDCBLE,
   117|              RRA_TPO_DDCBLE,
   118|              RRA_MNMO_DDCBLE,
   119|              RRA_PRCNTJE_INDCE,
   120|              RRA_VLOR_BSE_INDCE,
   121|              RRA_USRIO,
   122|              RRA_FCHA_MDFCCION,
   123|              RRA_PRCNTJE_DSCNTO,
   124|              RRA_PRCNTJE_RCRGO)
   125|           VALUES
   126|             (V_TIP_MOV,
   127|              V_TIP_EJE,
   128|              :NEW.RRA_CDGO_AMPRO,
   129|              :NEW.RRA_NMRO_CRTFCDO,
   130|              :NEW.RRA_NMRO_ITEM,
   131|              :NEW.RRA_NMRO_PLZA,
   132|              :NEW.RRA_CLSE_PLZA,
   133|              :NEW.RRA_RAM_CDGO,
   134|              :NEW.RRA_NMRO_IDNTFCCION,
   135|              :NEW.RRA_TPO_IDNTFCCION,
   136|              :NEW.RRA_VLOR_ASGRDO_TTAL,
   137|              :NEW.RRA_VLOR_ASGRDO_FLTNTE,
   138|              :NEW.RRA_VLOR_PRMA_NTA,
   139|              :NEW.RRA_VLOR_PRMA_ANUAL,
   140|              :NEW.RRA_FCHA_DSDE_ACTUAL,
   141|              :NEW.RRA_FCHA_HSTA_ACTUAL,
   142|              :NEW.RRA_DIAS_VGNCIA_ACTUAL,
   143|              :NEW.RRA_TPO_TSA,
   144|              :NEW.RRA_TSA_AMPRO,
   145|              :NEW.RRA_PRCNTJE_DDCBLE,
   146|              :NEW.RRA_TPO_DDCBLE,
   147|              :NEW.RRA_MNMO_DDCBLE,
   148|              :NEW.RRA_PRCNTJE_INDCE,
   149|              :NEW.RRA_VLOR_BSE_INDCE,
   150|              :NEW.RRA_USRIO,
   151|              :NEW.RRA_FCHA_MDFCCION,
   152|              :NEW.RRA_PRCNTJE_DSCNTO,
   153|              :NEW.RRA_PRCNTJE_RCRGO);
   154|         
   155|         EXCEPTION
   156|           WHEN OTHERS THEN
   157|             RAISE_APPLICATION_ERROR(-20001,
   158|                                     'Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: ' ||
   159|                                     :NEW.RRA_NMRO_ITEM || '-' || SQLERRM);
   160|         END;
   161|       
   162|       ELSIF UPDATING THEN
   163|       
   164|         BEGIN
   165|           INSERT INTO RSGOS_RCBOS_AMPRO_AUX_POL_IND
   166|             (RRA_TIP_MOVIMIENTO,
   167|              RRA_TIP_EJECUCION,
   168|              RRA_CDGO_AMPRO,
   169|              RRA_NMRO_CRTFCDO,
   170|              RRA_NMRO_ITEM,
   171|              RRA_NMRO_PLZA,
   172|              RRA_CLSE_PLZA,
   173|              RRA_RAM_CDGO,
   174|              RRA_NMRO_IDNTFCCION,
   175|              RRA_TPO_IDNTFCCION,
   176|              RRA_VLOR_ASGRDO_TTAL,
   177|              RRA_VLOR_ASGRDO_FLTNTE,
   178|              RRA_VLOR_PRMA_NTA,
   179|              RRA_VLOR_PRMA_ANUAL,
   180|              RRA_FCHA_DSDE_ACTUAL,
   181|              RRA_FCHA_HSTA_ACTUAL,
   182|              RRA_DIAS_VGNCIA_ACTUAL,
   183|              RRA_TPO_TSA,
   184|              RRA_TSA_AMPRO,
   185|              RRA_PRCNTJE_DDCBLE,
   186|              RRA_TPO_DDCBLE,
   187|              RRA_MNMO_DDCBLE,
   188|              RRA_PRCNTJE_INDCE,
   189|              RRA_VLOR_BSE_INDCE,
   190|              RRA_USRIO,
   191|              RRA_FCHA_MDFCCION,
   192|              RRA_PRCNTJE_DSCNTO,
   193|              RRA_PRCNTJE_RCRGO)
   194|           VALUES
   195|             (V_TIP_MOV,
   196|              V_TIP_EJE,
   197|              :OLD.RRA_CDGO_AMPRO,
   198|              :OLD.RRA_NMRO_CRTFCDO,
   199|              :OLD.RRA_NMRO_ITEM,
   200|              :OLD.RRA_NMRO_PLZA,
   201|              :OLD.RRA_CLSE_PLZA,
   202|              :OLD.RRA_RAM_CDGO,
   203|              :OLD.RRA_NMRO_IDNTFCCION,
   204|              :OLD.RRA_TPO_IDNTFCCION,
   205|              :NEW.RRA_VLOR_ASGRDO_TTAL - :OLD.RRA_VLOR_ASGRDO_TTAL,
   206|              :NEW.RRA_VLOR_ASGRDO_FLTNTE - :OLD.RRA_VLOR_ASGRDO_FLTNTE,
   207|              :NEW.RRA_VLOR_PRMA_NTA - :OLD.RRA_VLOR_PRMA_NTA,
   208|              :NEW.RRA_VLOR_PRMA_ANUAL - :OLD.RRA_VLOR_PRMA_ANUAL,
   209|              :OLD.RRA_FCHA_DSDE_ACTUAL,
   210|              :OLD.RRA_FCHA_HSTA_ACTUAL,
   211|              :OLD.RRA_DIAS_VGNCIA_ACTUAL,
   212|              :OLD.RRA_TPO_TSA,
   213|              :OLD.RRA_TSA_AMPRO,
   214|              :OLD.RRA_PRCNTJE_DDCBLE,
   215|              :OLD.RRA_TPO_DDCBLE,
   216|              :OLD.RRA_MNMO_DDCBLE,
   217|              :OLD.RRA_PRCNTJE_INDCE,
   218|              :OLD.RRA_VLOR_BSE_INDCE,
   219|              :NEW.RRA_USRIO,
   220|              :NEW.RRA_FCHA_MDFCCION,
   221|              :OLD.RRA_PRCNTJE_DSCNTO,
   222|              :OLD.RRA_PRCNTJE_RCRGO);
   223|         
   224|         EXCEPTION
   225|           WHEN OTHERS THEN
   226|             RAISE_APPLICATION_ERROR(-20001,
   227|                                     'Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicitud: ' ||
   228|                                     :NEW.RRA_NMRO_ITEM || '-' || SQLERRM);
   229|         END;
   230|       
   231|       END IF;
   232|     
   233|     END IF;
   234|   
   235|   END IF;
   236| 
   237| END TRG_RGOS_RBOS_AMP_AUX_POL_IND;
   238| /
