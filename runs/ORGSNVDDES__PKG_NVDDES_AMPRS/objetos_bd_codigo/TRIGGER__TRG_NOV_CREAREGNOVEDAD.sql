-- Triggers/TRG_NOV_CREAREGNOVEDAD.trg, líneas 1-36
     1| --
     2| -- TRG_NOV_CREAREGNOVEDAD  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_NVDDES (Table)
     6| --   PKG_INTERFAZ_JURIDICO (Package)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_NOV_CREAREGNOVEDAD
    11|   AFTER INSERT OR DELETE ON ADMSISA.RSGOS_VGNTES_NVDDES   FOR EACH ROW
    12| DECLARE
    13| BEGIN
    14|   IF INSERTING THEN
    15|     IF :NEW.RIVN_TPO_NVDAD = '06' THEN -- cesion de contrato..
    16|       BEGIN
    17|         PKG_INTERFAZ_JURIDICO.PRC_CESION_CONTRATO (:NEW.RIVN_NMRO_ITEM,
    18|                                                    :NEW.RIVN_FCHA_NVDAD,
    19|                                                    'I',
    20|                                                    :NEW.RIVN_USRIO);
    21|       END;
    22|     END IF;
    23| 
    24|   ELSIF DELETING THEN
    25|     IF :OLD.RIVN_TPO_NVDAD = '06' THEN -- cesion de contrato..
    26|       BEGIN
    27|         PKG_INTERFAZ_JURIDICO.PRC_CESION_CONTRATO (:OLD.RIVN_NMRO_ITEM,
    28|                                                    :OLD.RIVN_FCHA_NVDAD,
    29|                                                    'D',
    30|                                                    :OLD.RIVN_USRIO);
    31|       END;
    32|     END IF;
    33|   END IF;
    34| END TRG_NOV_CREAREGNOVEDAD;
    35| /
