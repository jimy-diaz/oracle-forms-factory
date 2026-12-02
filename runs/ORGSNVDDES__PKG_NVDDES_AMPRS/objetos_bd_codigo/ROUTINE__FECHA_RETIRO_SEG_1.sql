-- Funciones/FECHA_RETIRO_SEG.fnc, líneas 1-70
     1| --
     2| -- FECHA_RETIRO_SEG  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   CRTFCDOS (Table)
     6| --   RSGOS_RCBOS_NVDAD (Table)
     7| --   RSGOS_VGNTES_AMPRO (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    11| --
    12| CREATE OR REPLACE function ADMSISA.FECHA_RETIRO_SEG(P_SOLICITUD NUMBER,
    13|                                              P_POLIZA    NUMBER,
    14|                                              P_CLASE     VARCHAR2,
    15|                                              P_RAMO      VARCHAR2,
    16|                                              P_AMPARO    VARCHAR2)
    17|   return date is
    18| 
    19|   FECHA_RETIRO DATE;
    20|   EXISTE       NUMBER;
    21| 
    22| 
    23| BEGIN
    24|   SELECT COUNT(8)
    25|     INTO EXISTE
    26|     FROM RSGOS_VGNTES_AMPRO
    27|    WHERE RVA_NMRO_ITEM = P_SOLICITUD
    28|      AND RVA_CDGO_AMPRO = P_AMPARO;
    29| 
    30|   IF NVL(EXISTE,0) = 0 THEN
    31|       BEGIN
    32|         SELECT MAX(REN_FCHA_NVDAD)
    33|           INTO FECHA_RETIRO
    34|           FROM RSGOS_RCBOS_NVDAD REN,
    35|                (SELECT CER_NMRO_CRTFCDO CER,
    36|                        MAX(CER_FCHA_DSDE_ACTUAL) FECHA_CER
    37|                   FROM RSGOS_RCBOS_NVDAD REN1, CRTFCDOS CER
    38|                  WHERE REN1.REN_CDGO_AMPRO = P_AMPARO           AND
    39|                        REN1.REN_NMRO_ITEM = P_SOLICITUD         AND
    40|                        REN1.REN_NMRO_PLZA = P_POLIZA            AND
    41|                        REN1.REN_CLSE_PLZA = P_CLASE             AND
    42|                        REN1.REN_RAM_CDGO = P_RAMO               AND
    43|                        REN1.REN_TPO_NVDAD = '02'                AND
    44|                        REN1.REN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO AND
    45|                        REN1.REN_NMRO_PLZA = CER_NMRO_PLZA       AND
    46|                        REN1.REN_CLSE_PLZA = CER_CLSE_PLZA       AND
    47|                        REN1.REN_RAM_CDGO = CER_RAM_CDGO
    48|                  GROUP BY CER_NMRO_CRTFCDO) FECHA
    49|          WHERE REN_CDGO_AMPRO = P_AMPARO   AND
    50|                REN_NMRO_ITEM = P_SOLICITUD AND
    51|                REN_NMRO_PLZA = P_POLIZA    AND
    52|                REN_CLSE_PLZA = P_CLASE     AND
    53|                REN_RAM_CDGO = P_RAMO       AND
    54|                REN_TPO_NVDAD = '02'        AND
    55|                REN_NMRO_CRTFCDO = FECHA.CER;
    56|       EXCEPTION
    57|          WHEN NO_DATA_FOUND THEN
    58|            FECHA_RETIRO := NULL;
    59|          WHEN OTHERS THEN
    60|            RAISE_APPLICATION_ERROR(-20501,'Error consultando la fecha de ingreso del riesgo retirado '||P_SOLICITUD||' '||sqlerrm);
    61|       END;
    62|   ELSE
    63|     FECHA_RETIRO := NULL;
    64|   END IF;
    65| 
    66|    return(FECHA_RETIRO);
    67| 
    68| end FECHA_RETIRO_SEG;
    69| /
