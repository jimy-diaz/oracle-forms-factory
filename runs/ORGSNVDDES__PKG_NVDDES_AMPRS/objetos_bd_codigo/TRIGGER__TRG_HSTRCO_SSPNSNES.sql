-- Triggers/TRG_HSTRCO_SSPNSNES.trg, líneas 1-35
     1| --
     2| -- TRG_HSTRCO_SSPNSNES  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   SSPNSNES_SNSTROS (Table)
     6| --   HSTRCO_SSPNSNES (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_HSTRCO_SSPNSNES
    11|   AFTER UPDATE OR DELETE ON ADMSISA.SSPNSNES_SNSTROS FOR EACH ROW
    12| DECLARE
    13|  OPERACION  VARCHAR2(1);
    14| 
    15| BEGIN
    16|   IF UPDATING THEN
    17|     OPERACION := 'A';
    18|   ELSE
    19|     OPERACION := 'D';
    20|   END IF;
    21| 
    22|   BEGIN
    23|     INSERT INTO HSTRCO_SSPNSNES
    24|        VALUES(:OLD.SSN_NMRO_SNSTRO,:OLD.SSN_RAM_CDGO,:OLD.SSN_CDGO_AMPRO,:OLD.SSN_CDGO_SSPNSION,
    25|               :OLD.SSN_FCHA_SSPNSION,:OLD.SSN_TXTO,:OLD.SSN_USRIO,:OLD.SSN_FCHA_ACTLZCION,
    26|               :OLD.SSN_FCHA_LVNTE_SSPNSION,:OLD.SSN_CDGO_MDLO,USER,SYSDATE,OPERACION);
    27| 
    28|   EXCEPTION
    29|     WHEN OTHERS THEN
    30|       raise_application_error(-20101, 'Error al insertar en Historico de Suspensiones.. TRG_HSTRCO_SSPNSNES ' || SQLERRM);
    31|   END;
    32| 
    33| END;
    34| /
