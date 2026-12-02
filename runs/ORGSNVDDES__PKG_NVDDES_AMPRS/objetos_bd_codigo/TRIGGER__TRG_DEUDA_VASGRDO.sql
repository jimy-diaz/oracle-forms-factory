-- Triggers/TRG_DEUDA_VASGRDO.trg, líneas 1-120
     1| --
     2| -- TRG_DEUDA_VASGRDO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AVLOR (Table)
     6| --   DEUDAS_CLIENTES (Table)
     7| --   PKG_OPERACION (Package)
     8| --   DEUDAS_CLIENTES (Synonym)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DEUDA_VASGRDO
    13|   AFTER update OR DELETE ON ADMSISA.RSGOS_VGNTES_AVLOR  for each row
    14| DECLARE
    15| 
    16|   CURSOR C_DEUDAS IS
    17|    SELECT *
    18|       FROM DEUDAS_CLIENTES
    19|      WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    20|        AND ESTADO_SINIESTRO NOT IN ('03','04','06');
    21| 
    22| R_DEUDAS  DEUDAS_CLIENTES%ROWTYPE;
    23| 
    24| BEGIN
    25|   OPEN C_DEUDAS;
    26|   LOOP
    27|     FETCH C_DEUDAS INTO R_DEUDAS;
    28|     IF C_DEUDAS%NOTFOUND THEN
    29|       EXIT;
    30|     END IF;
    31| 
    32|     IF UPDATING THEN
    33|       IF R_DEUDAS.TIPO_AMPARO = 'B' THEN
    34|         IF PKG_OPERACION.V_RVL_CNCPTO_VLOR = '01' THEN
    35|           IF PKG_OPERACION.V_RVL_VLOR != PKG_OPERACION.N_RVL_VLOR THEN
    36|             BEGIN
    37|               UPDATE DEUDAS_CLIENTES
    38|                  SET Valor_Cuota_Asegurada = PKG_OPERACION.N_RVL_VLOR,
    39|                      Valor_Cuota_Actual  = PKG_OPERACION.N_RVL_VLOR
    40|                WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    41|                  AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
    42|             EXCEPTION
    43|               WHEN OTHERS THEN
    44|                 RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .'||SQLERRM);
    45|             END;
    46|           END IF;
    47|         ELSE
    48|           IF PKG_OPERACION.V_RVL_VLOR != PKG_OPERACION.N_RVL_VLOR THEN
    49|             BEGIN
    50|               UPDATE DEUDAS_CLIENTES
    51|                  SET Valor_Admon_Asegurado = PKG_OPERACION.N_RVL_VLOR,
    52|                      Valor_Admon_Actual  = PKG_OPERACION.N_RVL_VLOR
    53|                WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    54|                  AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
    55|             EXCEPTION
    56|               WHEN OTHERS THEN
    57|                 RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado admon en deudas clientes en TRG_DEUDA_VASGRDO  .'||SQLERRM);
    58|             END;
    59|           END IF;
    60|         END IF;
    61|       ELSE
    62|         IF PKG_OPERACION.V_RVL_CDGO_AMPRO = R_DEUDAS.APR_CDGO_AMPRO THEN
    63|           IF PKG_OPERACION.V_RVL_VLOR != PKG_OPERACION.N_RVL_VLOR THEN
    64|             BEGIN
    65|               UPDATE DEUDAS_CLIENTES
    66|                  SET Valor_Cuota_Asegurada = PKG_OPERACION.N_RVL_VLOR,
    67|                      Valor_Cuota_Actual  = PKG_OPERACION.N_RVL_VLOR
    68|                WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    69|                  AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
    70|             EXCEPTION
    71|               WHEN OTHERS THEN
    72|                 RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .'||SQLERRM);
    73|             END;
    74|           END IF;
    75|         END IF;
    76|       END IF;
    77|     ELSE
    78|       IF R_DEUDAS.TIPO_AMPARO = 'B' THEN
    79|         IF PKG_OPERACION.V_RVL_CNCPTO_VLOR = '01' THEN
    80|           BEGIN
    81|             UPDATE DEUDAS_CLIENTES
    82|                SET Valor_Cuota_Asegurada = 0
    83|              WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    84|                AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
    85|           EXCEPTION
    86|             WHEN OTHERS THEN
    87|               RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .'||SQLERRM);
    88|           END;
    89|         ELSE
    90|           BEGIN
    91|             UPDATE DEUDAS_CLIENTES
    92|                SET Valor_Admon_Asegurado = 0
    93|              WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
    94|                AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
    95|           EXCEPTION
    96|             WHEN OTHERS THEN
    97|               RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .'||SQLERRM);
    98|           END;
    99|         END IF;
   100|       ELSE
   101|         IF PKG_OPERACION.V_RVL_CDGO_AMPRO = R_DEUDAS.APR_CDGO_AMPRO THEN
   102|           BEGIN
   103|             UPDATE DEUDAS_CLIENTES
   104|                SET Valor_Cuota_Asegurada = 0
   105|              WHERE NUMERO_OBLIGACION = PKG_OPERACION.V_RVL_NMRO_ITEM
   106|                AND NUMERO_SINIESTRO = R_DEUDAS.NUMERO_SINIESTRO;
   107|           EXCEPTION
   108|             WHEN OTHERS THEN
   109|               RAISE_APPLICATION_ERROR(-20506,'Error actualizando valor asegurado en deudas clientes en TRG_DEUDA_VASGRDO .'||SQLERRM);
   110|           END;
   111|         END IF;
   112|       END IF;
   113|     END IF;
   114| 
   115|   END LOOP;
   116|   CLOSE C_DEUDAS;
   117| 
   118| end TRG_DEUDA_VASGRDO;
   119| /
