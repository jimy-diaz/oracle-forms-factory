-- Triggers/TRG_RGOS_RBOS_AVLR_AUX_POL_IND.trg, líneas 1-150
     1| --
     2| -- TRG_RGOS_RBOS_AVLR_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_AVLOR (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_AVLOR_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBOS_AVLR_AUX_POL_IND
    14|   AFTER INSERT ON ADMSISA.RSGOS_RCBOS_AVLOR
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBOS_AVLOR_AUX_POL_IND.RAV_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| 
    21| BEGIN
    22| 
    23|   BEGIN
    24|     SELECT POL_TPOPLZA
    25|       INTO V_TPO_PLZA
    26|       FROM PLZAS P
    27|      WHERE P.POL_NMRO_PLZA = :NEW.RAV_NMRO_PLZA
    28|        AND P.POL_CDGO_CLSE = :NEW.RAV_CLSE_PLZA
    29|        AND P.POL_RAM_CDGO = :NEW.RAV_RAM_CDGO;
    30|   EXCEPTION
    31|     WHEN NO_DATA_FOUND THEN
    32|       RAISE_APPLICATION_ERROR(-20001,
    33|                               'No se encuentra Tipo de Plza' || SQLERRM);
    34|       RETURN;
    35|   END;
    36| 
    37|   IF V_TPO_PLZA = 'I' THEN
    38|   
    39|     IF INSERTING THEN
    40|     
    41|       BEGIN
    42|         SELECT TIPO_MOVIMIENTO
    43|           INTO V_TIP_MOV
    44|           FROM POLIZAS_SIMON P
    45|          WHERE P.COD_CIA = 3
    46|            AND P.COD_SECC = 37
    47|            AND P.COD_RAMO = 486
    48|            AND P.ESTADO_CARGUE_SIMON = 'C'
    49|            AND P.ESTADO_CARGUE_SAI IS NULL
    50|            AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    51| 		   AND P.SOLICITUD = :NEW.RAV_NMRO_ITEM;/*
    52|            AND P.SECUENCIA =
    53|                (SELECT MAX(A.SECUENCIA)
    54|                   FROM POLIZAS_SIMON A
    55|                  WHERE A.POLIZA_SIMON = P.POLIZA_SIMON);*/
    56|       EXCEPTION
    57|         WHEN TOO_MANY_ROWS THEN
    58|           SELECT TIPO_MOVIMIENTO
    59|             INTO V_TIP_MOV
    60|             FROM POLIZAS_SIMON P
    61|            WHERE P.COD_CIA = 3
    62|              AND P.COD_SECC = 37
    63|              AND P.COD_RAMO = 486
    64|              AND P.ESTADO_CARGUE_SIMON = 'C'
    65|              AND P.ESTADO_CARGUE_SAI IS NULL
    66|              AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    67| 			 AND P.SOLICITUD = :NEW.RAV_NMRO_ITEM
    68|              AND P.SECUENCIA IN
    69|                  (SELECT MIN(A.SECUENCIA)
    70|                     FROM POLIZAS_SIMON A
    71|                    WHERE A.COD_CIA = 3
    72|                      AND A.COD_SECC = 37
    73|                      AND A.COD_RAMO = 486
    74|                      AND A.ESTADO_CARGUE_SIMON = 'C'
    75|                      AND A.ESTADO_CARGUE_SAI IS NULL
    76|                      AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    77| 					 AND A.SOLICITUD = :NEW.RAV_NMRO_ITEM);
    78|         WHEN OTHERS THEN
    79|           RAISE_APPLICATION_ERROR(-20001,
    80|                                   'Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_IND - Solicitud: ' ||
    81|                                   :NEW.RAV_NMRO_ITEM || '-' || SQLERRM);
    82|       END;
    83|     
    84|       IF V_TIP_MOV = 4 THEN
    85|         V_TIP_EJE := 'CAN';
    86|       ELSIF V_TIP_MOV = 2 THEN
    87|         V_TIP_EJE := 'MDE';
    88|       ELSIF V_TIP_MOV = 5 THEN
    89|         V_TIP_EJE := 'REH';
    90|       ELSIF V_TIP_MOV = 3 THEN
    91|         V_TIP_EJE := 'REN';
    92|       END IF;
    93|     
    94|       IF V_TIP_MOV != 5 THEN
    95|       
    96|         BEGIN
    97|           INSERT INTO RSGOS_RCBOS_AVLOR_AUX_POL_IND
    98|             (RAV_TIP_MOVIMIENTO,
    99|              RAV_TIP_EJECUCION,
   100|              RAV_CDGO_AMPRO,
   101|              RAV_NMRO_ITEM,
   102|              RAV_NMRO_CRTFCDO,
   103|              RAV_NMRO_PLZA,
   104|              RAV_CLSE_PLZA,
   105|              RAV_RAM_CDGO,
   106|              RAV_CNCPTO_VLOR,
   107|              RAV_VLOR,
   108|              RAV_FCHA_MDFCCION,
   109|              RAV_USRIO,
   110|              RAV_PRIMA_NETA,
   111|              RAV_PRIMA_NETA_ANT,
   112|              RAV_VALOR_IVA,
   113|              RAV_VALOR_IVA_ANT,
   114|              RAV_TASA)
   115|           
   116|           VALUES
   117|             (V_TIP_MOV,
   118|              V_TIP_EJE,
   119|              :NEW.RAV_CDGO_AMPRO,
   120|              :NEW.RAV_NMRO_ITEM,
   121|              :NEW.RAV_NMRO_CRTFCDO,
   122|              :NEW.RAV_NMRO_PLZA,
   123|              :NEW.RAV_CLSE_PLZA,
   124|              :NEW.RAV_RAM_CDGO,
   125|              :NEW.RAV_CNCPTO_VLOR,
   126|              :NEW.RAV_VLOR,
   127|              :NEW.RAV_FCHA_MDFCCION,
   128|              :NEW.RAV_USRIO,
   129|              :NEW.RAV_PRIMA_NETA,
   130|              :NEW.RAV_PRIMA_NETA_ANT,
   131|              :NEW.RAV_VALOR_IVA,
   132|              :NEW.RAV_VALOR_IVA_ANT,
   133|              :NEW.RAV_TASA);
   134|         
   135|         EXCEPTION
   136|           WHEN OTHERS THEN
   137|             RAISE_APPLICATION_ERROR(-20001,
   138|                                     'Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicitud: ' ||
   139|                                     :NEW.RAV_NMRO_ITEM || '-' || SQLERRM);
   140|         END;
   141|       
   142|       END IF;
   143|     
   144|     END IF;
   145|   
   146|   END IF;
   147| 
   148| END TRG_RGOS_RBOS_AVLR_AUX_POL_IND;
   149| /
