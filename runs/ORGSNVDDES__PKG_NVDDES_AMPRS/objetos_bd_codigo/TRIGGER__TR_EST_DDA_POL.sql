-- Triggers/TR_EST_DDA_POL.trg, líneas 1-29
     1| --
     2| -- TR_EST_DDA_POL  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_PLZAS (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TR_EST_DDA_POL
    10|   before insert or update ON ADMSISA.DDAS_PLZAS  
    11|   for each row
    12| declare
    13|   DEUDA NUMBER;
    14| begin
    15| 
    16|   IF (:OLD.DDP_VLOR_DDA!=:NEW.DDP_VLOR_DDA) OR (:OLD.DDP_VLOR_PGDO != :NEW.DDP_VLOR_PGDO) THEN
    17|     IF :NEW.DDP_VLOR_DDA - :NEW.DDP_VLOR_PGDO > 0 THEN
    18|       :NEW.DDP_PGDO := 'N';
    19|     ELSE
    20|       :NEW.DDP_PGDO := 'S';
    21|     END IF;
    22|   END IF;
    23|   
    24|   exception
    25|    when others then
    26|     raise_application_error(-20501,sqlerrm);
    27| end TR_EST_DDA_POL;
    28| /
