-- Triggers/TRG_VALIDA_FECHA.trg, líneas 1-72
     1| --
     2| -- TRG_VALIDA_FECHA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES_DTLLE (Table)
     6| --   BUSCAR_PERIODO (Function)
     7| --   LQDCNES (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_VALIDA_FECHA BEFORE UPDATE OR INSERT ON "ADMSISA"."LQDCNES_DTLLE" 
    12| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    13| DECLARE
    14|  FECHA_MRA DATE;
    15|  PERIODO   VARCHAR2(6);
    16|  L_FECHA   DATE;
    17|  V_PERIODO VARCHAR2(6);
    18|  MENSAJE   VARCHAR2(200);
    19| 
    20|  BEGIN
    21|    PERIODO := buscar_periodo(MENSAJE);
    22|    IF MENSAJE IS NOT NULL THEN
    23|      RAISE_APPLICATION_ERROR(-20500,'Error en trigger TRG_VALIDA_FECHA, en la consulta del periodo.. '||mensaje);
    24|    END IF;
    25| 
    26| 
    27|   IF INSERTING THEN
    28|     FECHA_MRA := :NEW.LQT_FCHA_MRA;
    29|     V_PERIODO := :NEW.LQT_PRDO;
    30|   ELSE
    31|     FECHA_MRA := :OLD.LQT_FCHA_MRA;
    32|     V_PERIODO := :OLD.LQT_PRDO;
    33|   END IF;
    34|   
    35|   -- OPTIMIZACION SUBSANACIONES MANTIS 62630 20/11/2017
    36|   BEGIN
    37|     SELECT MIN(LQD_FCHA_PGO)
    38|       INTO L_FECHA  
    39|       FROM LQDCNES
    40|      WHERE LQD_NMRO_SLCTUD = :NEW.LQT_NMRO_SLCTUD
    41|        AND LQD_TPO_LQDCION = :NEW.LQT_TPO_LQDCION
    42|        AND LQD_PRDO = :NEW.LQT_PRDO;
    43|   EXCEPTION
    44|     WHEN NO_DATA_FOUND THEN
    45|       BEGIN
    46|         SELECT MIN(LQD_FCHA_PGO)
    47|           INTO L_FECHA  
    48|           FROM LQDCNES
    49|          WHERE LQD_NMRO_SLCTUD = :OLD.LQT_NMRO_SLCTUD
    50|            AND LQD_TPO_LQDCION = :OLD.LQT_TPO_LQDCION
    51|            AND LQD_PRDO = :OLD.LQT_PRDO;
    52|       EXCEPTION
    53|         WHEN OTHERS THEN
    54|           RAISE_APPLICATION_ERROR(-20501,'Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. '||sqlerrm);
    55|       END; 
    56|     WHEN OTHERS THEN
    57|       RAISE_APPLICATION_ERROR(-20502,'Error en trigger TRG_VALIDA_FECHA, en la consulta de la fecha.. '||sqlerrm);
    58|   END;   
    59|      
    60|     IF TO_CHAR(FECHA_MRA,'DD') = '01' THEN
    61|  --       SELECT LAST_DAY(SYSDATE) INTO FECHA FROM DUAL;
    62|         IF V_PERIODO = PERIODO THEN
    63|           IF TRUNC(:NEW.LQT_FCHA_HSTA) > LAST_DAY(L_FECHA) THEN
    64|       --    IF TRUNC(:NEW.LQT_FCHA_HSTA) > trunc(FECHA) THEN
    65|             RAISE_APPLICATION_ERROR(-20503,'Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor al �ltimo d�a del periodo actual.. ');
    66|           END IF;
    67|         END IF;
    68|     END IF;
    69|   
    70| end TRG_VALIDA_FECHA;
    71| /
