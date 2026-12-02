-- Triggers/TRG_NOV_CREAREGINOVEDAD.trg, líneas 1-36
     1| --
     2| -- TRG_NOV_CREAREGINOVEDAD  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_RCBOS_NVDAD (Table)
     6| --   PKG_INTERFAZ_JURIDICO (Package)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_NOV_CREAREGINOVEDAD
    11|   AFTER INSERT OR DELETE ON ADMSISA.RSGOS_RCBOS_NVDAD FOR EACH ROW
    12| DECLARE
    13| BEGIN
    14|   IF INSERTING THEN
    15|     IF :NEW.REN_TPO_NVDAD = '02' THEN -- novedad de retiro...
    16|       BEGIN
    17|         PKG_INTERFAZ_JURIDICO.PRC_RETIRO_SEGURO (:NEW.REN_NMRO_ITEM,
    18|                                                  :NEW.REN_FCHA_NVDAD,
    19|                                                  'I',
    20|                                                  :NEW.REN_USRIO);
    21|       END;
    22|     END IF;
    23| 
    24|   ELSIF DELETING THEN
    25|     IF :OLD.REN_TPO_NVDAD = '02' THEN -- novedad de retiro...
    26|       BEGIN
    27|         PKG_INTERFAZ_JURIDICO.PRC_RETIRO_SEGURO (:OLD.REN_NMRO_ITEM,
    28|                                                  :OLD.REN_FCHA_NVDAD,
    29|                                                  'D',
    30|                                                  :OLD.REN_USRIO);
    31|       END;
    32|     END IF;
    33|   END IF;
    34| END TRG_NOV_CREAREGINOVEDAD;
    35| /
