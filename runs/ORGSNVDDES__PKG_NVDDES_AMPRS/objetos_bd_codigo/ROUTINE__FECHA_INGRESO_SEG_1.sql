-- Funciones/FECHA_INGRESO_SEG.fnc, líneas 1-75
     1| --
     2| -- FECHA_INGRESO_SEG  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   CRTFCDOS (Table)
     6| --   RSGOS_RCBOS_NVDAD (Table)
     7| --   RSGOS_VGNTES_NVDDES (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    11| --
    12| CREATE OR REPLACE function ADMSISA.FECHA_INGRESO_SEG(P_SOLICITUD NUMBER,
    13|                                              P_POLIZA    NUMBER,
    14|                                              P_CLASE     VARCHAR2,
    15|                                              P_RAMO      VARCHAR2,
    16|                                              P_AMPARO    VARCHAR2)
    17|   return date is
    18| 
    19|   FECHA_INGRESO DATE;
    20| 
    21| begin
    22| 
    23|   BEGIN
    24|     SELECT MIN(RIVN_FCHA_NVDAD)
    25|       INTO FECHA_INGRESO
    26|       FROM RSGOS_VGNTES_NVDDES
    27|      WHERE RIVN_NMRO_ITEM = P_SOLICITUD AND
    28|            RIVN_NMRO_PLZA = P_POLIZA    AND
    29|            RIVN_CLSE_PLZA = P_CLASE     AND
    30|            RIVN_RAM_CDGO = P_RAMO       AND
    31|            RIVN_CDGO_AMPRO = P_AMPARO   AND
    32|            RIVN_TPO_NVDAD = '01';
    33| 
    34|     IF FECHA_INGRESO IS NULL THEN
    35|       BEGIN
    36|         SELECT MIN(REN_FCHA_NVDAD)
    37|           INTO FECHA_INGRESO
    38|           FROM RSGOS_RCBOS_NVDAD REN,
    39|                (SELECT CER_NMRO_CRTFCDO CER,
    40|                        MIN(CER_FCHA_DSDE_ACTUAL) FECHA_CER
    41|                   FROM RSGOS_RCBOS_NVDAD REN1, CRTFCDOS CER
    42|                  WHERE REN1.REN_CDGO_AMPRO = P_AMPARO           AND
    43|                        REN1.REN_NMRO_ITEM = P_SOLICITUD         AND
    44|                        REN1.REN_NMRO_PLZA = P_POLIZA            AND
    45|                        REN1.REN_CLSE_PLZA = P_CLASE             AND
    46|                        REN1.REN_RAM_CDGO = P_RAMO               AND
    47|                        REN1.REN_TPO_NVDAD = '01'                AND
    48|                        REN1.REN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO AND
    49|                        REN1.REN_NMRO_PLZA = CER_NMRO_PLZA       AND
    50|                        REN1.REN_CLSE_PLZA = CER_CLSE_PLZA       AND
    51|                        REN1.REN_RAM_CDGO = CER_RAM_CDGO
    52|                  GROUP BY CER_NMRO_CRTFCDO) FECHA
    53|          WHERE REN_CDGO_AMPRO = P_AMPARO   AND
    54|                REN_NMRO_ITEM = P_SOLICITUD AND
    55|                REN_NMRO_PLZA = P_POLIZA    AND
    56|                REN_CLSE_PLZA = P_CLASE     AND
    57|                REN_RAM_CDGO = P_RAMO       AND
    58|                REN_TPO_NVDAD = '01'        AND
    59|                REN_NMRO_CRTFCDO = FECHA.CER;
    60|       EXCEPTION
    61|          WHEN NO_DATA_FOUND THEN
    62|            FECHA_INGRESO := NULL;
    63|          WHEN OTHERS THEN
    64|            RAISE_APPLICATION_ERROR(-20501,'Error consultando la fecha de ingreso del riesgo retirado '||P_SOLICITUD||' '||sqlerrm);
    65|       END;
    66|     END IF;
    67|    EXCEPTION
    68|      WHEN OTHERS THEN
    69|       RAISE_APPLICATION_ERROR(-20501,'Error consultando la fecha de ingreso del riesgo '||P_SOLICITUD||' '||sqlerrm);
    70|    end;
    71|    return(FECHA_INGRESO);
    72| 
    73| end FECHA_INGRESO_SEG;
    74| /
