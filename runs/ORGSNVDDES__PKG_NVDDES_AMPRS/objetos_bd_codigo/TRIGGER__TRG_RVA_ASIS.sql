-- Triggers/TRG_RVA_ASIS.trg, líneas 1-38
     1| --
     2| -- TRG_RVA_ASIS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AMPRO (Table)
     6| --   PLZAS (Table)
     7| --   TRFA_AMPROS_PRDCTO (Table)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RVA_ASIS
    11|   before insert ON ADMSISA.RSGOS_VGNTES_AMPRO  
    12|   for each row
    13| declare
    14|   V_VALOR_FIJO  NUMBER;
    15|   
    16| begin
    17| 
    18|   SELECT TAP_VLOR_FJO
    19|     INTO V_VALOR_FIJO
    20|     FROM TRFA_AMPROS_PRDCTO,PLZAS
    21|    WHERE TAP_CDGO_AMPRO = :NEW.RVA_CDGO_AMPRO
    22|      AND POL_NMRO_PLZA  = :NEW.RVA_NMRO_PLZA
    23|      AND POL_CDGO_CLSE  = :NEW.RVA_CLSE_PLZA
    24|      AND POL_RAM_CDGO   = :NEW.RVA_RAM_CDGO
    25|      AND TAP_RAM_CDGO   = POL_RAM_CDGO
    26|      AND TAP_SUC_CDGO   = POL_SUC_CDGO
    27|      AND TAP_CIA_CDGO   = POL_SUC_CIA_CDGO
    28|      AND TAP_TPO_PLZA   = POL_TPOPLZA
    29|      AND TAP_TPO_PRCNTJE_TSA    ='V';
    30|      
    31|      :NEW.RVA_VLOR_BSE_INDCE := V_VALOR_FIJO;
    32|      
    33| EXCEPTION
    34|  WHEN NO_DATA_FOUND THEN
    35|    NULL;
    36| end TRG_RVA_ASIS;
    37| /
