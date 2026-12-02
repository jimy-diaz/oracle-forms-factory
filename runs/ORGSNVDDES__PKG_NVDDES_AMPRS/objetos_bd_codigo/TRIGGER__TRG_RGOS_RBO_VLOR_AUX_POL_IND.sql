-- Triggers/TRG_RGOS_RBO_VLOR_AUX_POL_IND.trg, líneas 1-136
     1| --
     2| -- TRG_RGOS_RBO_VLOR_AUX_POL_IND  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBO_VLOR (Table)
     6| --   PLZAS (Table)
     7| --   RSGOS_RCBO_VLOR_AUX_POL_IND (Table)
     8| --   POLIZAS_SIMON (Table)
     9| --   POLIZAS_SIMON (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RGOS_RBO_VLOR_AUX_POL_IND
    14|   AFTER INSERT OR UPDATE ON ADMSISA.RSGOS_RCBO_VLOR
    15|   FOR EACH ROW
    16| DECLARE
    17|   V_TIP_MOV  POLIZAS_SIMON.TIPO_MOVIMIENTO%TYPE;
    18|   V_TIP_EJE  RSGOS_RCBO_VLOR_AUX_POL_IND.RHV_TIP_EJECUCION%TYPE;
    19|   V_TPO_PLZA PLZAS.POL_TPOPLZA%TYPE;
    20| BEGIN
    21| 
    22|   BEGIN
    23|     SELECT POL_TPOPLZA
    24|       INTO V_TPO_PLZA
    25|       FROM PLZAS P
    26|      WHERE P.POL_NMRO_PLZA = :NEW.RHV_NMRO_PLZA
    27|        AND P.POL_CDGO_CLSE = :NEW.RHV_CLSE_PLZA
    28|        AND P.POL_RAM_CDGO = :NEW.RHV_RAM_CDGO;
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
    50| 		   AND P.SOLICITUD = :NEW.RHV_NMRO_ITEM;/*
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
    66| 			 AND P.SOLICITUD = :NEW.RHV_NMRO_ITEM
    67|              AND P.SECUENCIA IN
    68|                  (SELECT MIN(A.SECUENCIA)
    69|                     FROM POLIZAS_SIMON A
    70|                    WHERE A.COD_CIA = 3
    71|                      AND A.COD_SECC = 37
    72|                      AND A.COD_RAMO = 486
    73|                      AND A.ESTADO_CARGUE_SIMON = 'C'
    74|                      AND A.ESTADO_CARGUE_SAI IS NULL
    75|                      AND (A.FECHA_CARGUE = TRUNC(SYSDATE) OR A.FECHA_CARGUE IS NULL)
    76| 					 AND A.SOLICITUD = :NEW.RHV_NMRO_ITEM);
    77|         WHEN OTHERS THEN
    78|           RAISE_APPLICATION_ERROR(-20001,
    79|                                   'Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND - Solicitud: ' ||
    80|                                   :NEW.RHV_NMRO_ITEM || ' - ' || SQLERRM);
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
    94|         BEGIN
    95|           INSERT INTO RSGOS_RCBO_VLOR_AUX_POL_IND
    96|             (RHV_TIP_MOVIMIENTO,
    97|              RHV_TIP_EJECUCION,
    98|              RHV_NMRO_CRTFCDO,
    99|              RHV_NMRO_ITEM,
   100|              RHV_CNCPTO_VLOR,
   101|              RHV_RAM_CDGO,
   102|              RHV_CDGO_AMPRO,
   103|              RHV_NMRO_PLZA,
   104|              RHV_CLSE_PLZA,
   105|              RHV_VLOR,
   106|              RHV_FCHA_MDFCCION,
   107|              RHV_USRIO)
   108|           VALUES
   109|             (V_TIP_MOV,
   110|              V_TIP_EJE,
   111|              :NEW.RHV_NMRO_CRTFCDO,
   112|              :NEW.RHV_NMRO_ITEM,
   113|              :NEW.RHV_CNCPTO_VLOR,
   114|              :NEW.RHV_RAM_CDGO,
   115|              :NEW.RHV_CDGO_AMPRO,
   116|              :NEW.RHV_NMRO_PLZA,
   117|              :NEW.RHV_CLSE_PLZA,
   118|              :NEW.RHV_VLOR,
   119|              :NEW.RHV_FCHA_MDFCCION,
   120|              :NEW.RHV_USRIO);
   121|         
   122|         EXCEPTION
   123|           WHEN OTHERS THEN
   124|             RAISE_APPLICATION_ERROR(-20001,
   125|                                     'Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud: ' ||
   126|                                     :NEW.RHV_NMRO_ITEM || ' - ' || SQLERRM);
   127|         END;
   128|       
   129|       END IF;
   130|     END IF;
   131|   
   132|   END IF;
   133| 
   134| END RSGOS_RCBO_VLOR_AUX_POL_IND;
   135| /
