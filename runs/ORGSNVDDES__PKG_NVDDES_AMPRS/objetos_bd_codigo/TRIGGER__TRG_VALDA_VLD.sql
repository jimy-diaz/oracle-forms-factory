-- Triggers/TRG_VALDA_VLD.trg, líneas 1-39
     1| --
     2| -- TRG_VALDA_VLD  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   VLRES_DDAS (Table)
     7| --   VLRES_SNSTROS (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_VALDA_VLD 
    12| BEFORE UPDATE ON ADMSISA.AVSOS_SNSTROS FOR EACH ROW
    13| DECLARE
    14|  EXISTE           NUMBER;
    15|  
    16| BEGIN
    17|   IF UPDATING THEN
    18|     IF :NEW.SNA_ESTDO_SNSTRO = '04' THEN
    19|       SELECT COUNT(8)
    20|         INTO EXISTE 
    21|         FROM VLRES_DDAS
    22|        WHERE VLD_NMRO_SLCTUD = :NEW.SNA_NMRO_ITEM
    23|          AND VLD_FCHA_MRA = :NEW.SNA_FCHA_SNSTRO;
    24|       IF EXISTE = 0 THEN
    25|         INSERT INTO VLRES_DDAS
    26|           SELECT :NEW.SNA_NMRO_ITEM,:NEW.SNA_FCHA_SNSTRO,VSN_RAM_CDGO,VSN_CNCPTO_VLOR,
    27|                  VSN_NMRO_SNSTRO,VSN_CDGO_AMPRO,0,VSN_VLOR_CNSTTDO,0,USER,SYSDATE,
    28|                  'G',0 
    29|             FROM VLRES_SNSTROS
    30|            WHERE VSN_NMRO_SNSTRO = :NEW.SNA_NMRO_SNSTRO;
    31|         IF SQL%NOTFOUND THEN   
    32|           RAISE_APPLICATION_ERROR(-20501,'Error insertando los conceptos en vlres_ddas al desistir el siniestro');
    33|         END IF;
    34|       END IF;
    35|     END IF;
    36|   END IF;
    37| END;
    38| /
