-- Triggers/TRG_RGOS_RBO_NVDAD_AUX_POL_IND.trg, líneas 1-259
     1| --
     2| -- TRG_RGOS_RBO_NVDAD_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_NVDAD (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_AUX_POL_IND (Table)
     8| --   RSGOS_RCBOS_NVDAD_AUX_POL_IND (Table)
     9| --   POLIZAS_SIMON (Table)
    10| --   POLIZAS_SIMON (Synonym)
    11| --   DBMS_STANDARD (Package)
    12| --   STANDARD (Package)
    13| --
    14| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBO_NVDAD_AUX_POL_IND
    15|   AFTER INSERT OR UPDATE ON ADMSISA.RSGOS_RCBOS_NVDAD
    16|   FOR EACH ROW
    17| DECLARE
    18|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    19|   V_TIP_EJE  RSGOS_RCBOS_NVDAD_AUX_POL_IND.REN_TIP_EJECUCION%TYPE;
    20|   V_FCHA_MOD RSGOS_RCBOS_NVDAD_AUX_POL_IND.REN_FCHA_MDFCCION%TYPE;
    21|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    22| 
    23| BEGIN
    24| 
    25|   BEGIN
    26|     SELECT POL_TPOPLZA
    27|       INTO V_TPO_PLZA
    28|       FROM PLZAS P
    29|      WHERE P.POL_NMRO_PLZA = :NEW.REN_NMRO_PLZA
    30|        AND P.POL_CDGO_CLSE = :NEW.REN_CLSE_PLZA
    31|        AND P.POL_RAM_CDGO = :NEW.REN_RAM_CDGO;
    32|   EXCEPTION
    33|     WHEN NO_DATA_FOUND THEN
    34|       RAISE_APPLICATION_ERROR(-20001,
    35|                               'No se encuentra Tipo de Plza' || SQLERRM);
    36|       RETURN;
    37|   END;
    38| 
    39|   IF V_TPO_PLZA = 'I' THEN
    40|   
    41|     BEGIN
    42|       SELECT TIPO_MOVIMIENTO
    43|         INTO V_TIP_MOV
    44|         FROM POLIZAS_SIMON P
    45|        WHERE P.COD_CIA = 3
    46|          AND P.COD_SECC = 37
    47|          AND P.COD_RAMO = 486
    48|          AND P.ESTADO_CARGUE_SIMON = 'C'
    49|          AND P.ESTADO_CARGUE_SAI IS NULL
    50|          AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    51| 		 AND P.SOLICITUD = :NEW.REN_NMRO_ITEM;/*
    52|          AND P.SECUENCIA =
    53|              (SELECT MAX(A.SECUENCIA)
    54|                 FROM POLIZAS_SIMON A
    55|                WHERE A.POLIZA_SIMON = P.POLIZA_SIMON);*/
    56|     EXCEPTION
    57|       WHEN TOO_MANY_ROWS THEN
    58|         SELECT TIPO_MOVIMIENTO
    59|           INTO V_TIP_MOV
    60|           FROM POLIZAS_SIMON P
    61|          WHERE P.COD_CIA = 3
    62|            AND P.COD_SECC = 37
    63|            AND P.COD_RAMO = 486
    64|            AND P.ESTADO_CARGUE_SIMON = 'C'
    65|            AND P.ESTADO_CARGUE_SAI IS NULL
    66|            AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    67| 		   AND P.SOLICITUD = :NEW.REN_NMRO_ITEM
    68|            AND P.SECUENCIA IN
    69|                (SELECT MIN(A.SECUENCIA)
    70|                   FROM POLIZAS_SIMON A
    71|                  WHERE A.COD_CIA = 3
    72|                    AND A.COD_SECC = 37
    73|                    AND A.COD_RAMO = 486
    74|                    AND A.ESTADO_CARGUE_SIMON = 'C'
    75|                    AND A.ESTADO_CARGUE_SAI IS NULL
    76|                    AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    77| 				   AND A.SOLICITUD = :NEW.REN_NMRO_ITEM);
    78|       
    79|       WHEN OTHERS THEN
    80|         RAISE_APPLICATION_ERROR(-20001,
    81|                                 'Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_IND - Solicitud: ' ||
    82|                                 :NEW.REN_NMRO_ITEM || '-' || SQLERRM);
    83|     END;
    84|   
    85|     IF V_TIP_MOV = 4 THEN
    86|       V_TIP_EJE := 'CAN';
    87|     ELSIF V_TIP_MOV = 2 THEN
    88|       V_TIP_EJE := 'MDE';
    89|     ELSIF V_TIP_MOV = 5 THEN
    90|       V_TIP_EJE := 'REH';
    91|     ELSIF V_TIP_MOV = 3 THEN
    92|       V_TIP_EJE := 'REN';
    93|     END IF;
    94|   
    95|     IF V_TIP_MOV != 5 THEN
    96|     
    97|       IF INSERTING THEN
    98|       
    99|         BEGIN
   100|           INSERT INTO RSGOS_RCBOS_NVDAD_AUX_POL_IND
   101|             (REN_TIP_MOVIMIENTO,
   102|              REN_TIP_EJECUCION,
   103|              REN_FCHA_NVDAD,
   104|              REN_CDGO_AMPRO,
   105|              REN_NMRO_ITEM,
   106|              REN_NMRO_CRTFCDO,
   107|              REN_NMRO_PLZA,
   108|              REN_CLSE_PLZA,
   109|              REN_RAM_CDGO,
   110|              REN_TPO_NVDAD,
   111|              REN_VLOR_DFRNCIA,
   112|              REN_FCHA_MDFCCION,
   113|              REN_USRIO)
   114|           VALUES
   115|             (V_TIP_MOV,
   116|              V_TIP_EJE,
   117|              :NEW.REN_FCHA_NVDAD,
   118|              :NEW.REN_CDGO_AMPRO,
   119|              :NEW.REN_NMRO_ITEM,
   120|              :NEW.REN_NMRO_CRTFCDO,
   121|              :NEW.REN_NMRO_PLZA,
   122|              :NEW.REN_CLSE_PLZA,
   123|              :NEW.REN_RAM_CDGO,
   124|              :NEW.REN_TPO_NVDAD,
   125|              :NEW.REN_VLOR_DFRNCIA,
   126|              :NEW.REN_FCHA_MDFCCION,
   127|              :NEW.REN_USRIO);
   128|         EXCEPTION
   129|           WHEN OTHERS THEN
   130|             RAISE_APPLICATION_ERROR(-20001,
   131|                                     'Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: ' ||
   132|                                     :NEW.REN_NMRO_ITEM || '-' || SQLERRM);
   133|         END;
   134|       
   135|         /*            BEGIN
   136|           SELECT :NEW.REN_CDGO_AMPRO,
   137|                  REN_VLOR_DFRNCIA,
   138|                  REN_TPO_NVDAD
   139|             INTO AMPARO,
   140|                  VALOR_NEW,
   141|                  TPO_NVDAD
   142|             FROM RSGOS_RCBOS_NVDAD_AUX_POL_IND
   143|            WHERE REN_NMRO_ITEM = :NEW.REN_NMRO_ITEM
   144|              AND REN_NMRO_PLZA = :NEW.REN_NMRO_PLZA
   145|              AND TRUNC(REN_FCHA_MDFCCION) =
   146|                  TRUNC(:NEW.REN_FCHA_MDFCCION)
   147|              AND REN_TPO_NVDAD = :NEW.REN_TPO_NVDAD
   148|              AND REN_TIP_EJECUCION = V_TIP_EJE
   149|              AND REN_CDGO_AMPRO = :NEW.REN_CDGO_AMPRO;
   150|         EXCEPTION
   151|           WHEN NO_DATA_FOUND THEN
   152|             NULL;
   153|           WHEN OTHERS THEN
   154|             MENSAJE := SQLERRM;
   155|         END; */
   156|       
   157|       ELSIF UPDATING THEN
   158|       
   159|         BEGIN
   160|           SELECT RR.RIR_FCHA_MDFCCION
   161|             INTO V_FCHA_MOD
   162|             FROM RSGOS_RCBOS_AUX_POL_IND RR
   163|            WHERE RR.RIR_NMRO_ITEM = :NEW.REN_NMRO_ITEM
   164|              AND RR.RIR_NMRO_PLZA = :NEW.REN_NMRO_PLZA
   165|              AND RR.RIR_TIP_EJECUCION = 'MDE'
   166|              AND RR.RIR_TIP_MOVIMIENTO = 2
   167|              AND TRUNC(RR.RIR_FCHA_MDFCCION) =
   168|                  (SELECT MAX(TRUNC(RC.RIR_FCHA_MDFCCION))
   169|                     FROM RSGOS_RCBOS_AUX_POL_IND RC
   170|                    WHERE RC.RIR_NMRO_ITEM = RR.RIR_NMRO_ITEM
   171|                      AND RC.RIR_NMRO_PLZA = RR.RIR_NMRO_PLZA);
   172|         EXCEPTION
   173|           WHEN OTHERS THEN
   174|             V_FCHA_MOD := NULL;
   175|         END;
   176|       
   177|         IF V_TIP_EJE = 'CAN' AND V_FCHA_MOD IS NULL THEN
   178|           UPDATE RSGOS_RCBOS_NVDAD_AUX_POL_IND
   179|              SET REN_VLOR_DFRNCIA = :NEW.REN_VLOR_DFRNCIA
   180|            WHERE REN_NMRO_ITEM = :NEW.REN_NMRO_ITEM
   181|              AND REN_NMRO_PLZA = :NEW.REN_NMRO_PLZA
   182|              AND TRUNC(REN_FCHA_MDFCCION) = TRUNC(:NEW.REN_FCHA_MDFCCION)
   183|              AND REN_TPO_NVDAD = :NEW.REN_TPO_NVDAD
   184|              AND REN_TIP_EJECUCION = V_TIP_EJE
   185|              AND REN_CDGO_AMPRO = :NEW.REN_CDGO_AMPRO;
   186|         
   187|         ELSIF (V_TIP_EJE = 'MDE') OR
   188|               (V_TIP_EJE = 'CAN' AND V_FCHA_MOD IS NOT NULL) THEN
   189|         
   190|           BEGIN
   191|             INSERT INTO RSGOS_RCBOS_NVDAD_AUX_POL_IND
   192|               (REN_TIP_MOVIMIENTO,
   193|                REN_TIP_EJECUCION,
   194|                REN_FCHA_NVDAD,
   195|                REN_CDGO_AMPRO,
   196|                REN_NMRO_ITEM,
   197|                REN_NMRO_CRTFCDO,
   198|                REN_NMRO_PLZA,
   199|                REN_CLSE_PLZA,
   200|                REN_RAM_CDGO,
   201|                REN_TPO_NVDAD,
   202|                REN_VLOR_DFRNCIA,
   203|                REN_FCHA_MDFCCION,
   204|                REN_USRIO)
   205|             VALUES
   206|               (V_TIP_MOV,
   207|                V_TIP_EJE,
   208|                :OLD.REN_FCHA_NVDAD,
   209|                :OLD.REN_CDGO_AMPRO,
   210|                :OLD.REN_NMRO_ITEM,
   211|                :OLD.REN_NMRO_CRTFCDO,
   212|                :OLD.REN_NMRO_PLZA,
   213|                :OLD.REN_CLSE_PLZA,
   214|                :OLD.REN_RAM_CDGO,
   215|                :OLD.REN_TPO_NVDAD,
   216|                :NEW.REN_VLOR_DFRNCIA - :OLD.REN_VLOR_DFRNCIA,
   217|                :NEW.REN_FCHA_MDFCCION,
   218|                :NEW.REN_USRIO);
   219|           
   220|           EXCEPTION
   221|             WHEN OTHERS THEN
   222|               RAISE_APPLICATION_ERROR(-20001,
   223|                                       'Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicitud: ' ||
   224|                                       :NEW.REN_NMRO_ITEM || '-' || SQLERRM);
   225|           END;
   226|         
   227|         END IF;
   228|       
   229|         /*             BEGIN
   230|           SELECT :NEW.REN_CDGO_AMPRO,
   231|                  :NEW.REN_VLOR_DFRNCIA,
   232|                  REN_TPO_NVDAD
   233|             INTO AMPARO,
   234|                  VALOR_NEW,
   235|                  TPO_NVDAD
   236|             FROM RSGOS_RCBOS_NVDAD_AUX_POL_IND
   237|            WHERE REN_NMRO_ITEM = :NEW.REN_NMRO_ITEM
   238|              AND REN_NMRO_PLZA = :NEW.REN_NMRO_PLZA
   239|              AND TRUNC(REN_FCHA_MDFCCION) =
   240|                  TRUNC(:NEW.REN_FCHA_MDFCCION)
   241|              AND REN_TPO_NVDAD = :NEW.REN_TPO_NVDAD
   242|              AND REN_TIP_EJECUCION = V_TIP_EJE
   243|              AND REN_CDGO_AMPRO = :NEW.REN_CDGO_AMPRO;
   244|         EXCEPTION
   245|           WHEN NO_DATA_FOUND THEN
   246|             NULL;
   247|           WHEN OTHERS THEN
   248|             MENSAJE := SQLERRM;
   249|         END; */
   250|       
   251|       END IF;
   252|     
   253|     END IF;
   254|   
   255|   END IF;
   256| 
   257| END TRG_RGOS_RBO_NVDAD_AUX_POL_IND;
   258| /
