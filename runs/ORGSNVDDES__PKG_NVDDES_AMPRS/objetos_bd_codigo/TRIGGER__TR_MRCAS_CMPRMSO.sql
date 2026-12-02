-- Triggers/TR_MRCAS_CMPRMSO.trg, líneas 1-49
     1| --
     2| -- TR_MRCAS_CMPRMSO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_PLZAS (Table)
     6| --   CMPRMSOS_RNTGROS (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TR_MRCAS_CMPRMSO
    11|   AFTER INSERT OR UPDATE ON ADMSISA.DDAS_PLZAS for each row
    12| DECLARE
    13|   EXISTE   NUMBER;
    14| 
    15| BEGIN
    16|   IF INSERTING THEN
    17|     SELECT COUNT(8)
    18|       INTO EXISTE
    19|       FROM CMPRMSOS_RNTGROS
    20|      WHERE CMR_NMRO_SLCTUD = :NEW.DDP_NMRO_SLCTUD
    21|        AND CMR_FCHA_MRA = :NEW.DDP_FCHA_MRA
    22|        AND CMR_FCHA_DSDE = :NEW.DDP_FCHA_DSDE
    23|        AND CMR_FCHA_HSTA = :NEW.DDP_FCHA_HSTA;
    24| 
    25|     IF EXISTE > 0 THEN
    26|       UPDATE CMPRMSOS_RNTGROS
    27|          SET CMR_MRCA_RNTGRO = 'S'
    28|        WHERE CMR_NMRO_SLCTUD = :NEW.DDP_NMRO_SLCTUD
    29|        AND CMR_FCHA_MRA  = :NEW.DDP_FCHA_MRA
    30|        AND CMR_FCHA_DSDE = :NEW.DDP_FCHA_DSDE
    31|        AND CMR_FCHA_HSTA = :NEW.DDP_FCHA_HSTA;
    32|     END IF;
    33|   ELSE
    34|     IF :NEW.DDP_VLOR_DDA = :NEW.DDP_VLOR_PGDO THEN
    35|       UPDATE CMPRMSOS_RNTGROS
    36|          SET CMR_MRCA_RCDO = 'S'
    37|        WHERE CMR_NMRO_SLCTUD = :NEW.DDP_NMRO_SLCTUD
    38|        AND CMR_FCHA_MRA  = :NEW.DDP_FCHA_MRA
    39|        AND CMR_FCHA_DSDE = :NEW.DDP_FCHA_DSDE
    40|        AND CMR_FCHA_HSTA = :NEW.DDP_FCHA_HSTA;
    41|     END IF;
    42|   END IF;
    43| 
    44|  EXCEPTION
    45|    WHEN OTHERS THEN
    46|      raise_application_error(-20500,sqlerrm);
    47| END TR_MRCAS_CMPRMSO;
    48| /
