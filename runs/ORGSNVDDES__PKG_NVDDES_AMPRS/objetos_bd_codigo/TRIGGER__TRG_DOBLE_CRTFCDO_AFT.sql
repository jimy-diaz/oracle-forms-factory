-- Triggers/TRG_DOBLE_CRTFCDO_AFT.trg, líneas 1-24
     1| --
     2| -- TRG_DOBLE_CRTFCDO_AFT  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   CRTFCDOS (Table)
     6| --   PKG_CONSULTA_OPERACION (Package)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DOBLE_CRTFCDO_AFT
    11|   After insert ON ADMSISA.CRTFCDOS  for each row
    12| DECLARE
    13|   PRAGMA AUTONOMOUS_TRANSACTION; 
    14|   V_EXISTE   NUMBER;
    15|   
    16| BEGIN
    17|    
    18|   IF PKG_CONSULTA_OPERACION.FUN_EXISTE_CRTFCDO(:NEW.CER_NMRO_PLZA, V_EXISTE) = 'S' THEN 
    19|     RAISE_APPLICATION_ERROR(-20019,'Existe un certificado con la misma fecha de producci�n. ' ||' '||:NEW.CER_FCHA_PRDCCION);
    20|   END IF;
    21| 
    22| END TRG_DOBLE_CRTFCDO_AFT;
    23| /
