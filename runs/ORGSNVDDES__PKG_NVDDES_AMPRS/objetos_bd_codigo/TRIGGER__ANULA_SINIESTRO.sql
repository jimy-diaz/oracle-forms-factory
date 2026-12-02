-- Triggers/ANULA_SINIESTRO.trg, líneas 1-28
     1| --
     2| -- ANULA_SINIESTRO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.ANULA_SINIESTRO BEFORE UPDATE ON ADMSISA.AVSOS_SNSTROS
    10| FOR EACH ROW
    11| DECLARE
    12|  ESTADO_SINIESTRO VARCHAR2(2);
    13|  ESTADO_PAGO      VARCHAR2(2);
    14| 
    15| BEGIN
    16|   IF UPDATING THEN
    17|    IF :NEW.SNA_ESTDO_SNSTRO = '06' THEN
    18|       IF :NEW.SNA_ESTDO_PGO != '02' THEN
    19|         RAISE_APPLICATION_ERROR(-20501,'Error anulando el siniestro, el estado de pago es incorrecto');
    20|       END IF;
    21|    END IF;
    22|    IF :OLD.SNA_ESTDO_SNSTRO = '06' AND :NEW.SNA_ESTDO_SNSTRO != '06' THEN
    23|      RAISE_APPLICATION_ERROR(-20501,'Error en el estado del siniestro. Esta intentando activar un siniestro anulado');
    24|    END IF;
    25|   END IF;
    26| END;
    27| /
