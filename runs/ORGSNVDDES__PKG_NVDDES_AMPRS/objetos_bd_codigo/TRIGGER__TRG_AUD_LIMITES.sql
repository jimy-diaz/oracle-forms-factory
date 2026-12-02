-- Triggers/TRG_AUD_LIMITES.trg, líneas 1-53
     1| --
     2| -- TRG_AUD_LIMITES  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LMTES_IND_RSGOS (Table)
     6| --   ADTRIA_CNTRLES (Table)
     7| --   DTLLE_CNTRLES (Table)
     8| --   SEQ_CNTRLES (Sequence)
     9| --   DUAL (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_AUD_LIMITES
    14|   before update or delete ON ADMSISA.LMTES_IND_RSGOS
    15|   for each row
    16| DECLARE
    17|   V_CDGO     NUMBER(10);
    18|   SECUENCIA  NUMBER;
    19|   OPERACION  VARCHAR2(1);
    20| 
    21| BEGIN
    22| 
    23|   IF UPDATING THEN
    24|     OPERACION := 'A';
    25|   ELSE
    26|     OPERACION := 'D';
    27|   END IF;
    28| 
    29|   V_CDGO := 13;  -- Control T�cnico de Auditoria de limite de Indemnizaciones
    30| 
    31|   SELECT SEQ_CNTRLES.NEXTVAL
    32|     INTO SECUENCIA FROM DUAL;
    33| 
    34|   BEGIN
    35|     INSERT INTO ADTRIA_CNTRLES
    36|         VALUES(SECUENCIA,:OLD.LIR_NMRO_ITEM,:OLD.LIR_FCHA_MRA,V_CDGO,USER,SYSDATE);
    37|   EXCEPTION
    38|     WHEN OTHERS THEN
    39|      RAISE_APPLICATION_ERROR(-20500,'Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites..'||sqlerrm);
    40|   END;
    41| 
    42|   BEGIN
    43|     INSERT INTO DTLLE_CNTRLES
    44|        VALUES(SECUENCIA,:OLD.LIR_NMRO_ITEM,:OLD.LIR_FCHA_MRA,V_CDGO,'LMTES_IND_RSGOS '||'- '||OPERACION,
    45|               'LIR_LMTE_INDMNZCION',' NUEVO - '||NVL(:NEW.LIR_LMTE_INDMNZCION,0),'ANT -'||:OLD.LIR_LMTE_INDMNZCION);
    46|   EXCEPTION
    47|     WHEN OTHERS THEN
    48|       RAISE_APPLICATION_ERROR(-20501,'Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites..'||sqlerrm);
    49|   END;
    50| 
    51| END TRG_AUD_LIMITES;
    52| /
