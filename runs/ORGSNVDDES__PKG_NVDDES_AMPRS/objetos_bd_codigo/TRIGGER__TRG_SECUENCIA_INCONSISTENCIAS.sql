-- Triggers/TRG_SECUENCIA_INCONSISTENCIAS.trg, líneas 1-27
     1| --
     2| -- TRG_SECUENCIA_INCONSISTENCIAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   INCONSISTENCIAS_DEUDAS (Table)
     6| --   SEQ_INCONSIS_DEUDAS (Sequence)
     7| --   DUAL (Synonym)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_SECUENCIA_INCONSISTENCIAS
    12|   before INSERT ON ADMSISA.INCONSISTENCIAS_DEUDAS
    13|   for each row
    14| declare
    15| begin
    16|    IF inserting THEN
    17|         SELECT SEQ_INCONSIS_DEUDAS.NEXTVAL
    18|          INTO :NEW.SECUENCIA
    19|          FROM DUAL;
    20| 
    21|       :NEW.USUARIO := USER;
    22|       :NEW.FECHA_CREACION := SYSDATE;
    23|    END IF;
    24| 
    25| end TRG_SECUENCIA_ABOGADO;
    26| /
