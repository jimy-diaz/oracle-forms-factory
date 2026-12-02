-- Procedimientos/SUSPENSION_PAGOS_RETIRO.prc, líneas 1-86
     1| CREATE OR REPLACE PROCEDURE SUSPENSION_PAGOS_RETIRO(RAMO      IN VARCHAR2,
     2|                                                     SOLICITUD IN NUMBER,
     3|                                                     AMPARO    IN VARCHAR2,
     4|                                                     MENSAJE   IN OUT VARCHAR2,
     5|                                                     MODULO    VARCHAR2,
     6|                                                     USUARIO   VARCHAR2) IS
     7| 
     8|   CURSOR SINIESTROS IS
     9|     SELECT SNA_NMRO_SNSTRO, SNA_FCHA_SNSTRO, SNA_ESTDO_SNSTRO
    10|       FROM AVSOS_SNSTROS, AMPROS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS
    11|      WHERE SNA_NMRO_ITEM = SOLICITUD
    12|        AND SNA_ESTDO_SNSTRO IN ('01', '02', '05', '07', '08')
    13|        AND AMS_CDGO_AMPRO = AMPARO
    14|        AND AMS_RAM_CDGO = RAMO
    15|        AND AMS_NMRO_SNSTRO = SNA_NMRO_SNSTRO
    16|        AND AMS_FCHA_MRA = SNA_FCHA_SNSTRO
    17|        AND SNA_NMRO_ITEM = DVA_NMRO_SLCTUD
    18|        AND SNA_FCHA_SNSTRO = DVA_FCHA_MRA
    19|        AND DVA_ESTDO = '01';
    20| 
    21|   SINIESTRO      AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
    22|   FECHA_MORA     AVSOS_SNSTROS.SNA_FCHA_SNSTRO%TYPE;
    23|   ESTADO_SNSTRO  AVSOS_SNSTROS.SNA_ESTDO_SNSTRO%TYPE;
    24| 
    25| BEGIN
    26|   OPEN SINIESTROS;
    27|   LOOP
    28|     FETCH SINIESTROS
    29|       INTO SINIESTRO, FECHA_MORA, ESTADO_SNSTRO;
    30|     IF SINIESTROS%NOTFOUND THEN
    31|       EXIT;
    32|     ELSE
    33|       -- MANTIS 21349 GGM 10/12/2013. Cuando el siniestro es nuevo no se debe cambiar el estado de pago
    34|       IF ESTADO_SNSTRO != '01' THEN
    35|         BEGIN
    36|           UPDATE AVSOS_SNSTROS
    37|              SET SNA_ESTDO_PGO = '04'
    38|            WHERE SNA_RAM_CDGO = RAMO
    39|              AND SNA_NMRO_ITEM = SOLICITUD
    40|              AND SNA_FCHA_SNSTRO = FECHA_MORA;
    41|         EXCEPTION
    42|           WHEN OTHERS THEN
    43|             MENSAJE := 'ERROR ACTUALIZANDO SINIESTRO';
    44|         END;
    45|       END IF;
    46| 
    47|       BEGIN
    48|         INSERT INTO SSPNSNES_SNSTROS
    49|         VALUES
    50|           (SINIESTRO,
    51|            RAMO,
    52|            AMPARO,
    53|            '21',
    54|            SYSDATE,
    55|            'RETIRO DEL SEGURO',
    56|            USUARIO,
    57|            SYSDATE,
    58|            NULL,
    59|            '3');
    60|         IF SQL%NOTFOUND THEN
    61|           MENSAJE := 'No se pudo actualizar la tabla de suspension de siniestros';
    62|         END IF;
    63|       EXCEPTION
    64|         WHEN DUP_VAL_ON_INDEX THEN
    65|           BEGIN
    66|             UPDATE SSPNSNES_SNSTROS
    67|                SET SSN_USRIO          = USUARIO,
    68|                    SSN_FCHA_ACTLZCION = SYSDATE,
    69|                    SSN_FCHA_SSPNSION  = SYSDATE
    70|              WHERE SSN_NMRO_SNSTRO = SINIESTRO
    71|                AND SSN_RAM_CDGO = RAMO
    72|                AND SSN_CDGO_SSPNSION = '21'
    73|                AND SSN_CDGO_AMPRO = AMPARO;
    74|           EXCEPTION
    75|             WHEN OTHERS THEN
    76|               MENSAJE := 'ERROR ACTUALIZANO SSPNSNES_SNSTROS';
    77|           END;
    78|         WHEN OTHERS THEN
    79|           MENSAJE := 'ERROR EN SSPNSNES_SNSTROS ';
    80|       END;
    81|     END IF;
    82|   END LOOP;
    83|   CLOSE SINIESTROS;
    84| 
    85| END SUSPENSION_PAGOS_RETIRO;
    86| /
