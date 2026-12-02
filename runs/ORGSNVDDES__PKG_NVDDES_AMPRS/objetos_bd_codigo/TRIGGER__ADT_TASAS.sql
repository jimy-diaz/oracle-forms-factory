-- Triggers/ADT_TASAS.trg, líneas 1-27
     1| --
     2| -- ADT_TASAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AMPRO (Table)
     6| --   ADTRIA_CMBIO_TSA (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.ADT_TASAS
    11|   before update ON ADMSISA.RSGOS_VGNTES_AMPRO  
    12|   for each row
    13| declare
    14|   -- local variables here
    15| BEGIN
    16|   IF :OLD.RVA_TSA_AMPRO != :NEW.RVA_TSA_AMPRO THEN
    17|   INSERT INTO ADTRIA_CMBIO_TSA
    18|       VALUES(:OLD.RVA_CDGO_AMPRO,:OLD.RVA_NMRO_ITEM,:OLD.RVA_NMRO_PLZA,
    19|              :OLD.RVA_NMRO_CRTFCDO,:OLD.RVA_VLOR_PRMA_NTA,:OLD.RVA_VLOR_ASGRDO_TTAL,
    20|              :OLD.RVA_TSA_AMPRO,USER,SYSDATE);
    21|   END IF;             
    22| EXCEPTION
    23|   WHEN others THEN
    24|     raise_application_error(-20101, 'Error al insertar Auditoria de Cambio de Tasas' || SQLERRM);
    25| END ADT_TASAS;
    26| /
