-- Triggers/TR_BRRDO_DDAS_PLZAS.trg, líneas 1-28
     1| --
     2| -- TR_BRRDO_DDAS_PLZAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_PLZAS (Table)
     6| --   DDAS_PLZAS_IMG (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TR_BRRDO_DDAS_PLZAS 
    11|   BEFORE DELETE OR UPDATE ON ADMSISA.DDAS_PLZAS for each row
    12| DECLARE
    13|  OPERACION VARCHAR2(1);
    14| BEGIN
    15|  IF UPDATING THEN
    16|   OPERACION := 'A';
    17|  ELSE
    18|   OPERACION := 'D';
    19|  END IF;
    20|  INSERT INTO DDAS_PLZAS_IMG
    21|   VALUES(:OLD.DDP_NMRO_PLZA,:OLD.DDP_CLSE_PLZA,:OLD.DDP_RAM_CDGO,:OLD.DDP_SERIE,                      
    22|          :OLD.DDP_NMRO_SLCTUD,:OLD.DDP_FCHA_MRA,:OLD.DDP_FCHA_DSDE,:OLD.DDP_FCHA_HSTA,                  
    23|          :OLD.DDP_CNCPTO,:OLD.DDP_VLOR_DDA,:OLD.DDP_VLOR_PGDO,:OLD.DDP_ORGEN,                      
    24|          :OLD.DDP_USRIO,:OLD.DDP_FCHA_MDFCCION,:OLD.DDP_PGDO,:OLD.DDP_CAUSAL,                     
    25|          :OLD.DDP_DSCRPCION,SYSDATE,USER,OPERACION);
    26| end TR_BRRDO_DDAS_PLZAS;
    27| /
