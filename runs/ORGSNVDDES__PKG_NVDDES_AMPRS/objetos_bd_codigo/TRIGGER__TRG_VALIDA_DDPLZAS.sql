-- Triggers/TRG_VALIDA_DDPLZAS.trg, líneas 1-19
     1| --
     2| -- TRG_VALIDA_DDPLZAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_PLZAS (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TRG_VALIDA_DDPLZAS
    10|   AFTER INSERT ON ADMSISA.DDAS_PLZAS for each row
    11| BEGIN
    12| 
    13|   IF TRUNC(:NEW.DDP_FCHA_MDFCCION) != TRUNC(SYSDATE) THEN
    14|     RAISE_APPLICATION_ERROR(-20501,'Error, la fecha de ingreso del reintegro es diferente a la del dma');
    15|   END IF;
    16| 
    17| END TRG_VALIDA_DDPLZAS;
    18| /
