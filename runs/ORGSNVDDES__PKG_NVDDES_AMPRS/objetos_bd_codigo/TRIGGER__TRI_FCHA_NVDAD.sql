-- Triggers/TRI_FCHA_NVDAD.trg, líneas 1-35
     1| --
     2| -- TRI_FCHA_NVDAD  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_NVDDES (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TRI_FCHA_NVDAD
    10|   BEFORE UPDATE OR INSERT ON ADMSISA.RSGOS_VGNTES_NVDDES  FOR EACH ROW
    11| declare
    12|   -- local variables here
    13| begin
    14| 
    15|   IF TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'MM') = '01' THEN
    16|  /*   IF :NEW.RIVN_FCHA_NVDAD < (ADD_MONTHS(SYSDATE,-12)) THEN
    17|       RAISE_APPLICATION_ERROR(-20001,'1.La fecha de la novedad no puede ser menor a doce meses ');
    18|     END IF;*/
    19|     IF TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) 
    20|        > TO_NUMBER(TO_CHAR(SYSDATE,'YYYY'))+1  AND :NEW.RIVN_TPO_NVDAD != '11' THEN
    21|       raise_application_error(-20002, 'Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.'||TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) );
    22|     END IF; 
    23|   ELSE
    24|     IF :NEW.RIVN_TPO_NVDAD != '06' THEN
    25| /*      IF :NEW.RIVN_FCHA_NVDAD < (ADD_MONTHS(SYSDATE,-12)) THEN
    26|         RAISE_APPLICATION_ERROR(-20003,'2.La fecha de la novedad no puede ser menor a doce meses '||:NEW.RIVN_FCHA_NVDAD);
    27|       END IF;*/
    28|       IF TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) > TO_NUMBER(TO_CHAR(SYSDATE,'YYYY')) AND :NEW.RIVN_TPO_NVDAD != '11' THEN
    29|         raise_application_error(-20004, 'Error en trigger, la fecha de novedad no puede ser mayor a la de hoy.'||TO_NUMBER(TO_CHAR(:NEW.RIVN_FCHA_NVDAD,'YYYY')) );
    30|       END IF;  
    31|     END IF;  
    32|   END IF;   
    33| end TRI_FCHA_NVDAD;
    34| /
