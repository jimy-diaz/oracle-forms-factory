-- Triggers/TR_ACT_CER.trg, líneas 1-37
     1| --
     2| -- TR_ACT_CER  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   CRTFCDOS (Table)
     6| --   PLZAS (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TR_ACT_CER
    11|   before update ON ADMSISA.CRTFCDOS  
    12|   for each row
    13| declare
    14|   -- local variables here
    15|   tipo_pol  varchar2(2);
    16|   
    17| begin
    18|  BEGIN
    19|   SELECT POL_TPOPLZA INTO tipo_pol
    20|   FROM PLZAS 
    21|   WHERE POL_NMRO_PLZA = :NEW.CER_NMRO_PLZA 
    22|     AND POL_CDGO_CLSE = '00'
    23|     AND POL_RAM_CDGO  = '12';
    24|     EXCEPTION WHEN OTHERS THEN 
    25|     RAISE_APPLICATION_ERROR(-20019,'Error en el trigger TR_ACT_CER. Con el numero de la poliza.');
    26|  END;
    27|  IF tipo_pol = 'C' THEN
    28|   IF :OLD.CER_ESTDO_PRDCCION != '00' THEN
    29|     IF :OLD.CER_VLOR_PRMA_NTA != :NEW.CER_VLOR_PRMA_NTA OR
    30|        :OLD.CER_VLOR_IVA != :NEW.CER_VLOR_IVA THEN
    31|       RAISE_APPLICATION_ERROR(-20020,'Error en el trigger TR_ACT_CER. El certificado ya esta cerrado, no se puede realizar modificaciones.');
    32|     END IF;
    33|   END IF;
    34|  END IF;
    35| end TR_ACT_CER;
    36| /
