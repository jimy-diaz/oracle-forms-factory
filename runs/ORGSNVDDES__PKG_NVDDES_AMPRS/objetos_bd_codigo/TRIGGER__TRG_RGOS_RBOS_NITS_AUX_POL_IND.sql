-- Triggers/TRG_RGOS_RBOS_NITS_AUX_POL_IND.trg, líneas 1-178
     1| --
     2| -- TRG_RGOS_RBOS_NITS_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_NITS (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBOS_NITS_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBOS_NITS_AUX_POL_IND
    14|   AFTER INSERT ON ADMSISA.RSGOS_RCBOS_NITS
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBOS_NITS_AUX_POL_IND.RRN_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| 
    21| BEGIN
    22| 
    23|   BEGIN
    24|     SELECT POL_TPOPLZA
    25|       INTO V_TPO_PLZA
    26|       FROM PLZAS P
    27|      WHERE P.POL_NMRO_PLZA = :NEW.RRN_NMRO_PLZA
    28|        AND P.POL_CDGO_CLSE = :NEW.RRN_CLSE_PLZA
    29|        AND P.POL_RAM_CDGO = :NEW.RRN_RAM_CDGO;
    30|   EXCEPTION
    31|     WHEN NO_DATA_FOUND THEN
    32|       RAISE_APPLICATION_ERROR(-20001,
    33|                               'No se encuentra Tipo de Plza' || SQLERRM);
    34|       RETURN;
    35|   END;
    36| 
    37|   IF V_TPO_PLZA = 'I' THEN
    38|   
    39|     BEGIN
    40|       SELECT TIPO_MOVIMIENTO
    41|         INTO V_TIP_MOV
    42|         FROM POLIZAS_SIMON P
    43|        WHERE P.COD_CIA = 3
    44|          AND P.COD_SECC = 37
    45|          AND P.COD_RAMO = 486
    46|          AND P.ESTADO_CARGUE_SIMON = 'C'
    47|           AND P.ESTADO_CARGUE_SAI IS NULL
    48|          AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    49| 		 AND P.SOLICITUD = :NEW.RRN_NMRO_ITEM;/*
    50|          AND P.SECUENCIA =
    51|              (SELECT MAX(A.SECUENCIA)
    52|                 FROM POLIZAS_SIMON A
    53|                WHERE A.POLIZA_SIMON = P.POLIZA_SIMON);*/
    54|     EXCEPTION
    55|       WHEN TOO_MANY_ROWS THEN
    56|         SELECT TIPO_MOVIMIENTO
    57|           INTO V_TIP_MOV
    58|           FROM POLIZAS_SIMON P
    59|          WHERE P.COD_CIA = 3
    60|            AND P.COD_SECC = 37
    61|            AND P.COD_RAMO = 486
    62|            AND P.ESTADO_CARGUE_SIMON = 'C'
    63|            AND P.ESTADO_CARGUE_SAI IS NULL
    64|            AND (P.FECHA_CARGUE = TRUNC(SYSDATE) OR P.FECHA_CARGUE IS NULL)
    65| 		   AND P.SOLICITUD = :NEW.RRN_NMRO_ITEM
    66|            AND P.SECUENCIA IN
    67|                (SELECT MIN(A.SECUENCIA)
    68|                   FROM POLIZAS_SIMON A
    69|                  WHERE A.COD_CIA = 3
    70|                    AND A.COD_SECC = 37
    71|                    AND A.COD_RAMO = 486
    72|                    AND A.ESTADO_CARGUE_SIMON = 'C'
    73|                    AND A.ESTADO_CARGUE_SAI IS NULL
    74|                    AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    75| 				   AND A.SOLICITUD = :NEW.RRN_NMRO_ITEM);
    76|       WHEN OTHERS THEN
    77|         RAISE_APPLICATION_ERROR(-20001,
    78|                                 'Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IND - Solicitud: ' ||
    79|                                 :NEW.RRN_NMRO_ITEM || '-' || SQLERRM);
    80|     END;
    81|   
    82|     IF V_TIP_MOV = 4 THEN
    83|       V_TIP_EJE := 'CAN';
    84|     ELSIF V_TIP_MOV = 2 THEN
    85|       V_TIP_EJE := 'MDE';
    86|     ELSIF V_TIP_MOV = 5 THEN
    87|       V_TIP_EJE := 'REH';
    88|     ELSIF V_TIP_MOV = 3 THEN
    89|       V_TIP_EJE := 'REN';
    90|     END IF;
    91|   
    92|     IF V_TIP_MOV != 5 THEN
    93|     
    94|       IF INSERTING THEN
    95|       
    96|         BEGIN
    97|           INSERT INTO RSGOS_RCBOS_NITS_AUX_POL_IND
    98|             (RRN_TIP_MOVIMIENTO,
    99|              RRN_TIP_EJECUCION,
   100|              RRN_NMRO_IDNTFCCION,
   101|              RRN_TPO_IDNTFCCION,
   102|              RRN_NMRO_ITEM,
   103|              RRN_NMRO_CRTFCDO,
   104|              RRN_NMRO_PLZA,
   105|              RRN_CLSE_PLZA,
   106|              RRN_RAM_CDGO,
   107|              RRN_TPO_NIT,
   108|              RRN_USRIO,
   109|              RRN_FCHA_MDFCCION)
   110|           
   111|           VALUES
   112|             (V_TIP_MOV,
   113|              V_TIP_EJE,
   114|              :NEW.RRN_NMRO_IDNTFCCION,
   115|              :NEW.RRN_TPO_IDNTFCCION,
   116|              :NEW.RRN_NMRO_ITEM,
   117|              :NEW.RRN_NMRO_CRTFCDO,
   118|              :NEW.RRN_NMRO_PLZA,
   119|              :NEW.RRN_CLSE_PLZA,
   120|              :NEW.RRN_RAM_CDGO,
   121|              :NEW.RRN_TPO_NIT,
   122|              :NEW.RRN_USRIO,
   123|              :NEW.RRN_FCHA_MDFCCION);
   124|         
   125|         EXCEPTION
   126|           WHEN OTHERS THEN
   127|             RAISE_APPLICATION_ERROR(-20001,
   128|                                     'Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: ' ||
   129|                                     :NEW.RRN_NMRO_ITEM || '-' || SQLERRM);
   130|         END;
   131|       
   132|       ELSIF UPDATING THEN
   133|       
   134|         BEGIN
   135|           INSERT INTO RSGOS_RCBOS_NITS_AUX_POL_IND
   136|             (RRN_TIP_MOVIMIENTO,
   137|              RRN_TIP_EJECUCION,
   138|              RRN_NMRO_IDNTFCCION,
   139|              RRN_TPO_IDNTFCCION,
   140|              RRN_NMRO_ITEM,
   141|              RRN_NMRO_CRTFCDO,
   142|              RRN_NMRO_PLZA,
   143|              RRN_CLSE_PLZA,
   144|              RRN_RAM_CDGO,
   145|              RRN_TPO_NIT,
   146|              RRN_USRIO,
   147|              RRN_FCHA_MDFCCION)
   148|           
   149|           VALUES
   150|             (V_TIP_MOV,
   151|              V_TIP_EJE,
   152|              :OLD.RRN_NMRO_IDNTFCCION,
   153|              :OLD.RRN_TPO_IDNTFCCION,
   154|              :OLD.RRN_NMRO_ITEM,
   155|              :OLD.RRN_NMRO_CRTFCDO,
   156|              :OLD.RRN_NMRO_PLZA,
   157|              :OLD.RRN_CLSE_PLZA,
   158|              :OLD.RRN_RAM_CDGO,
   159|              :OLD.RRN_TPO_NIT,
   160|              :OLD.RRN_USRIO,
   161|              :OLD.RRN_FCHA_MDFCCION);
   162|         
   163|         EXCEPTION
   164|           WHEN OTHERS THEN
   165|             RAISE_APPLICATION_ERROR(-20001,
   166|                                     'Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitud: ' ||
   167|                                     :NEW.RRN_NMRO_ITEM || '-' || SQLERRM);
   168|         END;
   169|       
   170|       END IF;
   171|     
   172|     END IF;
   173|   
   174|   END IF;
   175| 
   176| END TRG_RGOS_RBOS_NITS_AUX_POL_IND;
   177| /
