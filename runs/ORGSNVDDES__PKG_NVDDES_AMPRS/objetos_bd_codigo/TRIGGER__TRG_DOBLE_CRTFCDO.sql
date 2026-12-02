-- Triggers/TRG_DOBLE_CRTFCDO.trg, líneas 1-17
     1| --
     2| -- TRG_DOBLE_CRTFCDO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   CRTFCDOS (Table)
     6| --   PKG_CONSULTA_OPERACION (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DOBLE_CRTFCDO
    10|   Before insert ON ADMSISA.CRTFCDOS  for each row
    11| BEGIN
    12|     
    13|   PKG_CONSULTA_OPERACION.PRC_EXISTE_CRTFCDO(:NEW.CER_FCHA_PRDCCION);
    14| 
    15| END TRG_DOBLE_CRTFCDO;
    16| /
