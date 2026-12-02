-- Triggers/TRG_RVC_FECHA.trg, líneas 1-21
     1| --
     2| -- TRG_RVC_FECHA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_CNTRTOS (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RVC_FECHA
    10|   before insert or update ON ADMSISA.RSGOS_VGNTES_CNTRTOS  
    11|   for each row
    12| declare
    13|   -- local variables here
    14| begin
    15|    IF :NEW.RVC_FCHA_INCCION_CNTRTO > SYSDATE OR 
    16|       :NEW.RC_FCHA_INCIO_CTA > SYSDATE THEN
    17|       RAISE_APPLICATION_ERROR(-20501,'La fecha de iniciaci�n del contrato no puede ser mayor a la fecha actual');
    18|    end if;
    19| end TRG_RVC_FECHA;
    20| /
