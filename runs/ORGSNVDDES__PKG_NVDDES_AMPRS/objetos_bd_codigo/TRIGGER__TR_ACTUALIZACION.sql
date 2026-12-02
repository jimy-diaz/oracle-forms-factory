-- Triggers/TR_ACTUALIZACION.trg, líneas 1-22
     1| --
     2| -- TR_ACTUALIZACION  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   VLRES_LQDCION_IMG (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TR_ACTUALIZACION
    10|   before INSERT ON ADMSISA.VLRES_LQDCION_IMG for each row
    11| DISABLE
    12| declare
    13|   -- local variables here
    14| begin
    15| 
    16|   IF :NEW.OPERACION = 'A' AND :NEW.VLQ_ORGEN = 'E' THEN
    17|     RAISE_APPLICATION_ERROR(-20500,'Error en el trigger TR_ACTUALIZACION de liquidaciones ');        
    18|   END IF;
    19|   
    20| end TR_ACTUALIZACION;
    21| /
