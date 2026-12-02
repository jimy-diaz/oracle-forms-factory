-- Triggers/TRG_RGOS_RBO_NVLOR_AUX_POL_IND.trg, líneas 1-141
     1| --
     2| -- TRG_RGOS_RBO_NVLOR_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_NVLOR (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_NVLOR_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBO_NVLOR_AUX_POL_IND
    14|   AFTER INSERT ON ADMSISA.RSGOS_RCBOS_NVLOR
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBOS_NVLOR_AUX_POL_IND.RNV_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| BEGIN
    21| 
    22|   BEGIN
    23|     SELECT POL_TPOPLZA
    24|       INTO V_TPO_PLZA
    25|       FROM PLZAS P
    26|      WHERE P.POL_NMRO_PLZA = :NEW.RNV_NMRO_PLZA
    27|        AND P.POL_CDGO_CLSE = :NEW.RNV_CLSE_PLZA
    28|        AND P.POL_RAM_CDGO = :NEW.RNV_RAM_CDGO;
    29|   EXCEPTION
    30|     WHEN NO_DATA_FOUND THEN
    31|       RAISE_APPLICATION_ERROR(-20001,
    32|                               'No se encuentra Tipo de Plza' || SQLERRM);
    33|       RETURN;
    34|   END;
    35| 
    36|   IF V_TPO_PLZA = 'I' THEN
    37|   
    38|     IF INSERTING THEN
    39|     
    40|       BEGIN
    41|         SELECT TIPO_MOVIMIENTO
    42|           INTO V_TIP_MOV
    43|           FROM POLIZAS_SIMON P
    44|          WHERE P.COD_CIA = 3
    45|            AND P.COD_SECC = 37
    46|            AND P.COD_RAMO = 486
    47|            AND P.ESTADO_CARGUE_SIMON = 'C'
    48|            AND P.ESTADO_CARGUE_SAI IS NULL
    49|            AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    50| 		   AND P.SOLICITUD = :NEW.RNV_NMRO_ITEM;/*
    51|            AND P.SECUENCIA =
    52|                (SELECT MAX(A.SECUENCIA)
    53|                   FROM POLIZAS_SIMON A
    54|                  WHERE A.POLIZA_SIMON = P.POLIZA_SIMON);*/
    55|       EXCEPTION
    56|         WHEN TOO_MANY_ROWS THEN
    57|           SELECT TIPO_MOVIMIENTO
    58|             INTO V_TIP_MOV
    59|             FROM POLIZAS_SIMON P
    60|            WHERE P.COD_CIA = 3
    61|              AND P.COD_SECC = 37
    62|              AND P.COD_RAMO = 486
    63|              AND P.ESTADO_CARGUE_SIMON = 'C'
    64|              AND P.ESTADO_CARGUE_SAI IS NULL
    65|              AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    66| 			 AND P.SOLICITUD = :NEW.RNV_NMRO_ITEM
    67|              AND P.SECUENCIA IN
    68|                  (SELECT MIN(A.SECUENCIA)
    69|                     FROM POLIZAS_SIMON A
    70|                    WHERE A.COD_CIA = 3
    71|                      AND A.COD_SECC = 37
    72|                      AND A.COD_RAMO = 486
    73|                      AND A.ESTADO_CARGUE_SIMON = 'C'
    74|                      AND A.ESTADO_CARGUE_SAI IS NULL
    75|                      AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    76| 					 AND A.SOLICITUD = :NEW.RNV_NMRO_ITEM);
    77|         WHEN OTHERS THEN
    78|           RAISE_APPLICATION_ERROR(-20001,
    79|                                   'Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_IND - Solicitud: ' ||
    80|                                   :NEW.RNV_NMRO_ITEM || ' - ' || SQLERRM);
    81|       END;
    82|     
    83|       IF V_TIP_MOV = 4 THEN
    84|         V_TIP_EJE := 'CAN';
    85|       ELSIF V_TIP_MOV = 2 THEN
    86|         V_TIP_EJE := 'MDE';
    87|       ELSIF V_TIP_MOV = 5 THEN
    88|         V_TIP_EJE := 'REH';
    89|       ELSIF V_TIP_MOV = 3 THEN
    90|         V_TIP_EJE := 'REN';
    91|       END IF;
    92|     
    93|       IF V_TIP_MOV != 5 THEN
    94|       
    95|         BEGIN
    96|           INSERT INTO RSGOS_RCBOS_NVLOR_AUX_POL_IND
    97|             (RNV_TIP_MOVIMIENTO,
    98|              RNV_TIP_EJECUCION,
    99|              RNV_FCHA_NVDAD,
   100|              RNV_CDGO_AMPRO,
   101|              RNV_NMRO_ITEM,
   102|              RNV_NMRO_CRTFCDO,
   103|              RNV_NMRO_PLZA,
   104|              RNV_CLSE_PLZA,
   105|              RNV_RAM_CDGO,
   106|              RNV_CNCPTO_VLOR,
   107|              RNV_VLOR,
   108|              RNV_USRIO,
   109|              RNV_FCHA_MDFCCION)
   110|           
   111|           VALUES
   112|             (V_TIP_MOV,
   113|              V_TIP_EJE,
   114|              :NEW.RNV_FCHA_NVDAD,
   115|              :NEW.RNV_CDGO_AMPRO,
   116|              :NEW.RNV_NMRO_ITEM,
   117|              :NEW.RNV_NMRO_CRTFCDO,
   118|              :NEW.RNV_NMRO_PLZA,
   119|              :NEW.RNV_CLSE_PLZA,
   120|              :NEW.RNV_RAM_CDGO,
   121|              :NEW.RNV_CNCPTO_VLOR,
   122|              :NEW.RNV_VLOR,
   123|              :NEW.RNV_USRIO,
   124|              :NEW.RNV_FCHA_MDFCCION);
   125|         
   126|         EXCEPTION
   127|           WHEN OTHERS THEN
   128|             RAISE_APPLICATION_ERROR(-20001,
   129|                                     'Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicitud: ' ||
   130|                                     :NEW.RNV_NMRO_ITEM || ' - ' || SQLERRM);
   131|         END;
   132|       
   133|       END IF;
   134|     
   135|     END IF;
   136|   
   137|   END IF;
   138| 
   139| END TRG_RGOS_RBO_NVLOR_AUX_POL_IND;
   140| /
