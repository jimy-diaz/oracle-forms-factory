-- Procedimientos/TASAS.prc, líneas 1-72
     1| --
     2| -- TASAS  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES (Table)
     6| --   RSGOS_VGNTES_AMPRO (Table)
     7| --   DBMS_OUTPUT (Synonym)
     8| --   STANDARD (Package)
     9| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    10| --
    11| CREATE OR REPLACE procedure ADMSISA.TASAS is
    12| CURSOR RIESGOS IS
    13|   SELECT RVA_VLOR_PRMA_NTA,RVA_TSA_AMPRO,RVA_NMRO_PLZA,RVA_NMRO_ITEM,RVA_VLOR_ASGRDO_FLTNTE,RVI_FCHA_DSDE_ACTUAL
    14|     FROM RSGOS_VGNTES_AMPRO,RSGOS_VGNTES
    15|    WHERE RVA_CDGO_AMPRO='01'
    16|      AND RVA_RAM_CDGO = '12'
    17| --     AND RVA_NMRO_PLZA = 626
    18|      AND RVA_CLSE_PLZA = '00'
    19|      AND RVA_TSA_AMPRO = 3.3
    20|      AND RVA_NMRO_ITEM = RVI_NMRO_ITEM
    21|      AND RVA_NMRO_PLZA = RVI_NMRO_PLZA
    22|      AND RVA_CLSE_PLZA = RVI_CLSE_PLZA
    23|      AND RVA_RAM_CDGO = RVI_RAM_CDGO
    24| ;
    25| FECHA DATE;
    26| DIFERENCIA NUMBER(18,2);
    27| POLIZA NUMBER(10);
    28| PRIMA_NETA NUMBER(18,2);
    29| NETA NUMBER(18,2);
    30| ASEGURADO NUMBER(18,2);
    31| TASA NUMBER(8,2);
    32| SOLICITUD NUMBER(10);
    33| PRIMA_ANUAL NUMBER(18,2);
    34| PRIMA_ACT NUMBER(18,2);
    35| begin
    36|  OPEN RIESGOS;
    37|   LOOP
    38|    FETCH RIESGOS INTO NETA,TASA,POLIZA,SOLICITUD,ASEGURADO,FECHA;
    39|    IF RIESGOS%NOTFOUND THEN
    40|      EXIT;
    41|    ELSE
    42| --     DBMS_OUTPUT.PUT_LINE('FECHA  : '||TO_CHAR(FECHA));
    43|      IF TRUNC(FECHA) < TO_DATE('01/09/2000','dd/mm/yyyy') OR TRUNC(FECHA) > TO_DATE('30/06/2001','dd/mm/yyyy') THEN
    44| --     DBMS_OUTPUT.PUT_LINE('SOLICITUD  : '||TO_CHAR(SOLICITUD));
    45|       PRIMA_NETA := ((ASEGURADO*3.5/100)/1.16);
    46|       PRIMA_ANUAL := (ASEGURADO*3.5/100)*12;
    47|       BEGIN
    48|        UPDATE RSGOS_VGNTES_AMPRO
    49|           SET RVA_TSA_AMPRO = 3.5,
    50|               RVA_VLOR_PRMA_NTA = PRIMA_NETA,
    51|               RVA_VLOR_PRMA_ANUAL = PRIMA_ANUAL
    52|         WHERE RVA_CDGO_AMPRO ='01'
    53|           AND RVA_RAM_CDGO   = '12'
    54|           AND RVA_NMRO_ITEM  = SOLICITUD
    55|           AND RVA_NMRO_PLZA  = POLIZA
    56|           AND RVA_CLSE_PLZA  = '00';
    57|        IF SQL%NOTFOUND THEN
    58|           DBMS_OUTPUT.PUT_LINE('NO ACTUALIZO '||TO_CHAR(SOLICITUD));
    59|        END IF;
    60|        COMMIT;
    61|       EXCEPTION
    62|         WHEN OTHERS THEN
    63|           DBMS_OUTPUT.PUT_LINE('ERROR ACTUALIZANDO EN '||TO_CHAR(SOLICITUD));
    64|       END;
    65|     END IF;
    66|    END IF;
    67|   END LOOP;
    68|  CLOSE RIESGOS;
    69| end;
    70| 
    71| /
