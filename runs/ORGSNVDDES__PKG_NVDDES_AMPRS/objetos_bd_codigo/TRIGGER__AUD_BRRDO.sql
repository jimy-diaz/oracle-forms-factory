-- Triggers/AUD_BRRDO.trg, líneas 1-19
     1| --
     2| -- AUD_BRRDO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES_DTLLE (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.AUD_BRRDO BEFORE DELETE ON "ADMSISA"."LQDCNES_DTLLE" 
    10| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    11| declare
    12|   -- local variables here
    13| begin
    14|    IF :OLD.LQT_ESTDO_LQDCION = '03' THEN
    15|      RAISE_APPLICATION_ERROR(-20500,'Error en trigger AUD_BRRDO, la liquidacion esta terminada, no la puede borrar.');
    16|    END IF;
    17| end AUD_BRRDO;
    18| /
