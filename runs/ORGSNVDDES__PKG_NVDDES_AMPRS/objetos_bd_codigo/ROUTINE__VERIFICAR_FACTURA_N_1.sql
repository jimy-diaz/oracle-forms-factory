-- Procedimientos/VERIFICAR_FACTURA_N.prc, líneas 1-66
     1| --
     2| -- VERIFICAR_FACTURA_N  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   AMPROS_PRDCTO (Table)
     6| --   DDAS_PLZAS (Table)
     7| --   LQDCNES_DTLLE (Table)
     8| --   SEQ_SERIE (Sequence)
     9| --   VLRES_LQDCION (Table)
    10| --   VLRES_PRDCTO (Table)
    11| --   DUAL (Synonym)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    15| --
    16| CREATE OR REPLACE procedure ADMSISA.VERIFICAR_FACTURA_N(P_SOLICITUD NUMBER,P_FECHA_MORA DATE, P_NMRO_PLZA NUMBER,  P_CLASE VARCHAR2, P_RAMO VARCHAR2, P_TIENE OUT VARCHAR2) is
    17|  CURSOR LIQUIDACIONES IS
    18|    SELECT VLQ_CDGO_AMPRO,VLQ_CNCPTO_VLOR,VLQ_VLOR,LQT_FCHA_DSDE,
    19|           LQT_FCHA_HSTA,LQT_NMRO_DIAS
    20|      FROM LQDCNES_DTLLE,VLRES_LQDCION
    21|     WHERE LQT_NMRO_SLCTUD   = P_SOLICITUD
    22|       AND LQT_FCHA_MRA      = P_FECHA_MORA
    23|       AND LQT_ESTDO_LQDCION = '01'
    24|       AND LQT_NMRO_SLCTUD   = VLQ_NMRO_SLCTUD
    25|       AND LQT_TPO_LQDCION   = VLQ_TPO_LQDCION
    26|       AND LQT_PRDO          = VLQ_PRDO
    27|       AND LQT_SERIE         = VLQ_SERIE
    28|       AND VLQ_ORGEN         = 'N';
    29|       
    30|    V_AMPARO                 AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;
    31|    V_CONCEPTO               VLRES_PRDCTO.VPR_CDGO%TYPE;
    32|    V_VALOR                  NUMBER;
    33|    V_FECHA_DESDE            DATE;
    34|    V_FECHA_HASTA            DATE;
    35|    V_DIAS                   NUMBER;
    36|    V_SERIE                  NUMBER;
    37|                                                   
    38| begin
    39|   P_TIENE := 'N';
    40|   OPEN LIQUIDACIONES;
    41|   LOOP
    42|    FETCH LIQUIDACIONES INTO V_AMPARO,V_CONCEPTO,V_VALOR,V_FECHA_DESDE,V_FECHA_HASTA,V_DIAS;
    43|    IF LIQUIDACIONES%NOTFOUND THEN
    44|     EXIT;
    45|    ELSE
    46|     SELECT SEQ_SERIE.NEXTVAL
    47|       INTO V_SERIE
    48|       FROM DUAL;
    49|       
    50|     BEGIN
    51|       P_TIENE := 'S';
    52|       INSERT INTO DDAS_PLZAS
    53|       VALUES(P_NMRO_PLZA,P_CLASE,P_RAMO,V_SERIE,P_SOLICITUD,P_FECHA_MORA,V_FECHA_DESDE,
    54|       V_FECHA_HASTA,V_CONCEPTO,ROUND(V_VALOR*V_DIAS,0),0,'C',USER,SYSDATE,NULL,NULL,'CESION DE POLIZA ');
    55|     EXCEPTION
    56|       WHEN OTHERS THEN
    57|         RAISE_APPLICATION_ERROR(-20501,sqlerrm);
    58|     END;
    59|    END IF;
    60|   END LOOP;
    61|   CLOSE LIQUIDACIONES;
    62| end VERIFICAR_FACTURA_N;
    63| 
    64| 
    65| /
