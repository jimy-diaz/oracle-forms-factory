-- Triggers/TRG_RGOS_RCBOS_AUX_POL_IND.trg, líneas 1-253
     1| --
     2| -- TRG_RGOS_RCBOS_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RCBOS_AUX_POL_IND
    14|   AFTER INSERT OR UPDATE ON ADMSISA.RSGOS_RCBOS
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBOS_AUX_POL_IND.RIR_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| BEGIN
    21| 
    22|   BEGIN
    23|     SELECT POL_TPOPLZA
    24|       INTO V_TPO_PLZA
    25|       FROM PLZAS P
    26|      WHERE P.POL_NMRO_PLZA = :NEW.RIR_NMRO_PLZA
    27|        AND P.POL_CDGO_CLSE = :NEW.RIR_CLSE_PLZA
    28|        AND P.POL_RAM_CDGO = :NEW.RIR_RAM_CDGO;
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
    46|           AND P.ESTADO_CARGUE_SAI IS NULL
    47|          AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    48|          AND P.SOLICITUD = :NEW.RIR_NMRO_ITEM;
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
    64|            AND P.SOLICITUD = :NEW.RIR_NMRO_ITEM 
    65|            AND P.SECUENCIA IN
    66|                (SELECT MIN(A.SECUENCIA)
    67|                   FROM POLIZAS_SIMON A
    68|                  WHERE A.COD_CIA = 3
    69|                    AND A.COD_SECC = 37
    70|                    AND A.COD_RAMO = 486
    71|                    AND A.ESTADO_CARGUE_SIMON = 'C'
    72|                    AND A.ESTADO_CARGUE_SAI IS NULL
    73|                    AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    74|                    AND A.SOLICITUD = :NEW.RIR_NMRO_ITEM);
    75|       WHEN OTHERS THEN
    76|         RAISE_APPLICATION_ERROR(-20001,
    77|                                 'Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - Solicitud: ' ||
    78|                                 :NEW.RIR_NMRO_ITEM || '-' || SQLERRM);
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
    91|     --IF V_TIP_MOV != 5 THEN
    92|   
    93|     IF INSERTING THEN
    94|     
    95|       BEGIN
    96|         INSERT INTO RSGOS_RCBOS_AUX_POL_IND
    97|           (RIR_TIP_MOVIMIENTO,
    98|            RIR_TIP_EJECUCION,
    99|            RIR_NMRO_CRTFCDO,
   100|            RIR_NMRO_PLZA,
   101|            RIR_NMRO_ITEM,
   102|            RIR_CLSE_PLZA,
   103|            RIR_RAM_CDGO,
   104|            RIR_NMRO_IDNTFCCION,
   105|            RIR_TPO_IDNTFCCION,
   106|            RIR_CDGO_RFRNCIA,
   107|            RIR_NMRO_BNES,
   108|            RIR_VLOR_ASGRDO_BIEN,
   109|            RIR_VLOR_ASGRDO_TTAL,
   110|            RIR_VLOR_ASGRDO_FLTNTE,
   111|            RIR_PRCNTJE_CSGRO,
   112|            RIR_VLOR_ASGRBLE,
   113|            RIR_VLOR_PRMA_NTA,
   114|            RIR_VLOR_PRMA_ANUAL,
   115|            RIR_FCHA_DSDE_ACTUAL,
   116|            RIR_FCHA_HSTA_ACTUAL,
   117|            RIR_DIAS_VGNCIA_ACTUAL,
   118|            RIR_USRIO,
   119|            RIR_FCHA_MDFCCION,
   120|            RIR_PRCNTJE_DSCNTO,
   121|            RIR_PRCNTJE_RCRGO)
   122|         VALUES
   123|           (V_TIP_MOV,
   124|            V_TIP_EJE,
   125|            :NEW.RIR_NMRO_CRTFCDO,
   126|            :NEW.RIR_NMRO_PLZA,
   127|            :NEW.RIR_NMRO_ITEM,
   128|            :NEW.RIR_CLSE_PLZA,
   129|            :NEW.RIR_RAM_CDGO,
   130|            :NEW.RIR_NMRO_IDNTFCCION,
   131|            :NEW.RIR_TPO_IDNTFCCION,
   132|            :NEW.RIR_CDGO_RFRNCIA,
   133|            :NEW.RIR_NMRO_BNES,
   134|            :NEW.RIR_VLOR_ASGRDO_BIEN,
   135|            :NEW.RIR_VLOR_ASGRDO_TTAL,
   136|            :NEW.RIR_VLOR_ASGRDO_FLTNTE,
   137|            :NEW.RIR_PRCNTJE_CSGRO,
   138|            :NEW.RIR_VLOR_ASGRBLE,
   139|            :NEW.RIR_VLOR_PRMA_NTA,
   140|            :NEW.RIR_VLOR_PRMA_ANUAL,
   141|            :NEW.RIR_FCHA_DSDE_ACTUAL,
   142|            :NEW.RIR_FCHA_HSTA_ACTUAL,
   143|            :NEW.RIR_DIAS_VGNCIA_ACTUAL,
   144|            :NEW.RIR_USRIO,
   145|            :NEW.RIR_FCHA_MDFCCION,
   146|            :NEW.RIR_PRCNTJE_DSCNTO,
   147|            :NEW.RIR_PRCNTJE_RCRGO);
   148|       EXCEPTION
   149|         WHEN OTHERS THEN
   150|           RAISE_APPLICATION_ERROR(-20001,
   151|                                   'Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ' ||
   152|                                   :NEW.RIR_NMRO_ITEM || '-' || SQLERRM);
   153|       END;
   154|     
   155|     ELSIF UPDATING THEN
   156|     
   157|       --- SE COMENTAREA PARA REVISAR PROXIMOS PASOS. CON ESTE AJUSTE SE CORRIGE LA ANULACION EN UNA SOLA LINEA
   158|     
   159|       IF V_TIP_EJE = 'CAN' THEN
   160|       
   161|         BEGIN
   162|           INSERT INTO RSGOS_RCBOS_AUX_POL_IND
   163|             (RIR_TIP_MOVIMIENTO,
   164|              RIR_TIP_EJECUCION,
   165|              RIR_NMRO_CRTFCDO,
   166|              RIR_NMRO_PLZA,
   167|              RIR_NMRO_ITEM,
   168|              RIR_CLSE_PLZA,
   169|              RIR_RAM_CDGO,
   170|              RIR_NMRO_IDNTFCCION,
   171|              RIR_TPO_IDNTFCCION,
   172|              RIR_CDGO_RFRNCIA,
   173|              RIR_NMRO_BNES,
   174|              RIR_VLOR_ASGRDO_BIEN,
   175|              RIR_VLOR_ASGRDO_TTAL,
   176|              RIR_VLOR_ASGRDO_FLTNTE,
   177|              RIR_PRCNTJE_CSGRO,
   178|              RIR_VLOR_ASGRBLE,
   179|              RIR_VLOR_PRMA_NTA,
   180|              RIR_VLOR_PRMA_ANUAL,
   181|              RIR_FCHA_DSDE_ACTUAL,
   182|              RIR_FCHA_HSTA_ACTUAL,
   183|              RIR_DIAS_VGNCIA_ACTUAL,
   184|              RIR_USRIO,
   185|              RIR_FCHA_MDFCCION,
   186|              RIR_PRCNTJE_DSCNTO,
   187|              RIR_PRCNTJE_RCRGO)
   188|           VALUES
   189|             (V_TIP_MOV,
   190|              V_TIP_EJE,
   191|              :OLD.RIR_NMRO_CRTFCDO,
   192|              :OLD.RIR_NMRO_PLZA,
   193|              :OLD.RIR_NMRO_ITEM,
   194|              :OLD.RIR_CLSE_PLZA,
   195|              :OLD.RIR_RAM_CDGO,
   196|              :OLD.RIR_NMRO_IDNTFCCION,
   197|              :OLD.RIR_TPO_IDNTFCCION,
   198|              :OLD.RIR_CDGO_RFRNCIA,
   199|              :OLD.RIR_NMRO_BNES,
   200|              :NEW.RIR_VLOR_ASGRDO_BIEN - :OLD.RIR_VLOR_ASGRDO_BIEN,
   201|              :NEW.RIR_VLOR_ASGRDO_TTAL - :OLD.RIR_VLOR_ASGRDO_TTAL,
   202|              :NEW.RIR_VLOR_ASGRDO_FLTNTE - :OLD.RIR_VLOR_ASGRDO_FLTNTE,
   203|              :NEW.RIR_PRCNTJE_CSGRO - :OLD.RIR_PRCNTJE_CSGRO,
   204|              :NEW.RIR_VLOR_ASGRBLE - :OLD.RIR_VLOR_ASGRBLE,
   205|              :NEW.RIR_VLOR_PRMA_NTA - :OLD.RIR_VLOR_PRMA_NTA,
   206|              :NEW.RIR_VLOR_PRMA_ANUAL - :OLD.RIR_VLOR_PRMA_ANUAL,
   207|              :OLD.RIR_FCHA_DSDE_ACTUAL,
   208|              :OLD.RIR_FCHA_HSTA_ACTUAL,
   209|              :OLD.RIR_DIAS_VGNCIA_ACTUAL,
   210|              :NEW.RIR_USRIO,
   211|              :NEW.RIR_FCHA_MDFCCION,
   212|              :OLD.RIR_PRCNTJE_DSCNTO,
   213|              :OLD.RIR_PRCNTJE_RCRGO);
   214|         EXCEPTION
   215|           WHEN OTHERS THEN
   216|             RAISE_APPLICATION_ERROR(-20001,
   217|                                     'Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ' ||
   218|                                     :NEW.RIR_NMRO_ITEM || '-' || SQLERRM);
   219|         END;
   220|       
   221|       ELSE
   222|       
   223|         BEGIN
   224|           UPDATE RSGOS_RCBOS_AUX_POL_IND R
   225|              SET R.RIR_VLOR_ASGRDO_BIEN   = :NEW.RIR_VLOR_ASGRDO_BIEN,
   226|                  R.RIR_VLOR_ASGRDO_TTAL   = :NEW.RIR_VLOR_ASGRDO_TTAL,
   227|                  R.RIR_VLOR_ASGRDO_FLTNTE = :NEW.RIR_VLOR_ASGRDO_FLTNTE,
   228|                  R.RIR_VLOR_ASGRBLE       = :NEW.RIR_VLOR_ASGRBLE,
   229|                  R.RIR_VLOR_PRMA_NTA      = :NEW.RIR_VLOR_PRMA_NTA,
   230|                  R.RIR_VLOR_PRMA_ANUAL    = :NEW.RIR_VLOR_PRMA_ANUAL
   231|            WHERE R.RIR_NMRO_ITEM = :NEW.RIR_NMRO_ITEM
   232|              AND R.RIR_NMRO_PLZA = :NEW.RIR_NMRO_PLZA
   233|              AND R.RIR_CLSE_PLZA = :NEW.RIR_CLSE_PLZA
   234|              AND R.RIR_RAM_CDGO = :NEW.RIR_RAM_CDGO;
   235|         
   236|         EXCEPTION
   237|           WHEN OTHERS THEN
   238|             RAISE_APPLICATION_ERROR(-20002,
   239|                                     'Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ' ||
   240|                                     :NEW.RIR_NMRO_ITEM || '-' || SQLERRM);
   241|             ROLLBACK;
   242|             RETURN;
   243|         END;
   244|       
   245|       END IF;
   246|     
   247|     END IF;
   248|   
   249|   END IF;
   250| 
   251| END TRG_RGOS_RCBOS_AUX_POL_IND;
   252| /
