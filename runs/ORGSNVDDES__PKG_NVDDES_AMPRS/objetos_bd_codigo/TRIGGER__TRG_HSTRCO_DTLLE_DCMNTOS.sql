-- Triggers/TRG_HSTRCO_DTLLE_DCMNTOS.trg, líneas 1-35
     1| --
     2| -- TRG_HSTRCO_DTLLE_DCMNTOS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DTLLE_DCMNTOS_SNSTRO (Table)
     6| --   HSTRCO_DTLLE_DCMNTOS (Table)
     7| --   SEQ_HSTRCO_DTLLE_DCMNTOS (Sequence)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_HSTRCO_DTLLE_DCMNTOS
    12|   BEFORE DELETE OR UPDATE ON ADMSISA.DTLLE_DCMNTOS_SNSTRO for each row
    13| DECLARE
    14|  OPERACION VARCHAR2(1);
    15| 
    16| BEGIN
    17| 
    18|  IF UPDATING THEN
    19|   OPERACION := 'A';
    20|  ELSE
    21|   OPERACION := 'D';
    22|  END IF;
    23| 
    24|  INSERT INTO HSTRCO_DTLLE_DCMNTOS
    25|     VALUES(SEQ_HSTRCO_DTLLE_DCMNTOS.NEXTVAL,
    26|            :OLD.DDS_NMRO_ITEM,                                
    27|            :OLD.DDS_CODIGO_DOCUMENTO,                                 
    28|            :OLD.DDS_NMRO_PLZA,                                
    29|            :OLD.USUARIO_MODIFICACION,                      
    30|            :OLD.FECHA_MODIFICACION,
    31|            USER,SYSDATE,OPERACION);
    32| 
    33| END TRG_HSTRCO_DTLLE_DCMNTOS;
    34| /
