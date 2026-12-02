-- Procedimientos/BORRAR_LIQUIDACION_NEG.prc, líneas 1-88
     1| --
     2| -- BORRAR_LIQUIDACION_NEG  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES (Table)
     6| --   LQDCNES_DTLLE (Table)
     7| --   VLRES_LQDCION (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    11| --
    12| CREATE OR REPLACE procedure ADMSISA.BORRAR_LIQUIDACION_NEG(P_SOLICITUD NUMBER,P_FECHA_MORA DATE) is
    13|  CURSOR LIQUIDACIONES IS
    14|    SELECT VLQ_TPO_LQDCION,VLQ_PRDO,VLQ_SERIE      
    15|      FROM LQDCNES_DTLLE,VLRES_LQDCION
    16|     WHERE LQT_NMRO_SLCTUD   = P_SOLICITUD
    17|       AND LQT_FCHA_MRA      = P_FECHA_MORA
    18|       AND LQT_ESTDO_LQDCION = '01'
    19|       AND LQT_NMRO_SLCTUD   = VLQ_NMRO_SLCTUD
    20|       AND LQT_TPO_LQDCION   = VLQ_TPO_LQDCION
    21|       AND LQT_PRDO          = VLQ_PRDO
    22|       AND LQT_SERIE         = VLQ_SERIE
    23|       AND VLQ_ORGEN         = 'N';
    24|       
    25|       V_TIPO                LQDCNES_DTLLE.LQT_TPO_LQDCION%TYPE;
    26|       V_PERIODO             LQDCNES_DTLLE.LQT_PRDO%TYPE;
    27|       V_SERIE               LQDCNES_DTLLE.LQT_SERIE%TYPE;
    28|       V_BORRO               VARCHAR2(1);
    29| 
    30|       
    31| begin
    32|  V_BORRO := 'N';
    33|  OPEN LIQUIDACIONES;
    34|  LOOP
    35|   FETCH LIQUIDACIONES INTO V_TIPO,V_PERIODO,V_SERIE;
    36|   IF LIQUIDACIONES%NOTFOUND THEN
    37|    EXIT;
    38|   ELSE
    39|    BEGIN
    40|      DELETE VLRES_LQDCION
    41|       WHERE VLQ_NMRO_SLCTUD = P_SOLICITUD
    42|         AND VLQ_TPO_LQDCION = V_TIPO
    43|         AND VLQ_PRDO        = V_PERIODO
    44|         AND VLQ_SERIE       = V_SERIE
    45|         AND VLQ_ORGEN         = 'N';
    46|      IF SQL%NOTFOUND THEN
    47|        RAISE_APPLICATION_ERROR(-20501,'No Borro valores liquidacion '||sqlerrm);
    48|      ELSE
    49|        V_BORRO := 'S';
    50|      END IF;
    51|    EXCEPTION
    52|      WHEN OTHERS THEN
    53|         RAISE_APPLICATION_ERROR(-20502,'Borrando valores liquidacion '||sqlerrm);
    54|    END;
    55| 
    56|    BEGIN
    57|      DELETE LQDCNES_DTLLE
    58|       WHERE LQT_NMRO_SLCTUD = P_SOLICITUD
    59|         AND LQT_TPO_LQDCION = V_TIPO
    60|         AND LQT_PRDO        = V_PERIODO
    61|         AND LQT_SERIE       = V_SERIE
    62|         AND LQT_FCHA_MRA    = P_FECHA_MORA
    63|         AND LQT_ESTDO_LQDCION = '01';
    64|    EXCEPTION
    65|      WHEN OTHERS THEN
    66|         RAISE_APPLICATION_ERROR(-20503,'Borrando lqdcnes dtlle '||sqlerrm);
    67|    END;
    68|    
    69|    BEGIN
    70|      DELETE LQDCNES
    71|       WHERE LQD_NMRO_SLCTUD = P_SOLICITUD
    72|         AND LQD_TPO_LQDCION = V_TIPO
    73|         AND LQD_PRDO        = V_PERIODO;
    74|    EXCEPTION
    75|      WHEN OTHERS THEN
    76|         RAISE_APPLICATION_ERROR(-20504,'Borrando lqdcnes '||sqlerrm);
    77|    END;
    78| 
    79|   END IF;
    80|  END LOOP;
    81|  CLOSE LIQUIDACIONES;  
    82|  IF V_BORRO = 'N' THEN
    83|   RAISE_APPLICATION_ERROR(-20505,'No borro lqdcnes '||sqlerrm);
    84|  END IF;
    85| end BORRAR_LIQUIDACION_NEG;
    86| 
    87| /
