-- Triggers/AUT_ESTDOS.trg, líneas 1-42
     1| --
     2| -- AUT_ESTDOS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   ESTDOS_SNSTROS (Table)
     7| --   EST_SEQ (Sequence)
     8| --   DUAL (Synonym)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.AUT_ESTDOS
    13|   before insert OR UPDATE ON ADMSISA.AVSOS_SNSTROS
    14|   for each row
    15| DECLARE
    16| 
    17|     SECUENCIA   NUMBER;
    18| 
    19| begin
    20| 
    21|   SELECT EST_SEQ.NEXTVAL INTO SECUENCIA FROM DUAL;
    22| 
    23|   IF :OLD.SNA_ESTDO_SNSTRO != :NEW.SNA_ESTDO_SNSTRO OR
    24|     :OLD.SNA_ESTDO_PGO != :NEW.SNA_ESTDO_PGO THEN
    25|     BEGIN
    26|       INSERT INTO ESTDOS_SNSTROS
    27|         VALUES(SECUENCIA,:OLD.SNA_NMRO_ITEM,:OLD.SNA_FCHA_SNSTRO,:OLD.SNA_ESTDO_SNSTRO,
    28|                :OLD.SNA_ESTDO_PGO,USER,SYSDATE);
    29|     EXCEPTION
    30|       WHEN OTHERS THEN
    31|         RAISE_APPLICATION_ERROR(-20001,'Error insertando auditoria de los estados de siniestros.'||sqlerrm);
    32|     END;
    33|   END IF;
    34| 
    35|   IF INSERTING THEN
    36|     :NEW.CLASIFICACION_CASO := 1;
    37|     :NEW.FECHA_CLASIFICACION := SYSDATE;
    38|   END IF;
    39| 
    40| end AUT_ESTDOS;
    41| /
