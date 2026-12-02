-- Triggers/RVI_UK.trg, líneas 1-30
     1| --
     2| -- RVI_UK  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES (Table)
     6| --   STANDARD (Package)
     7| --
     8| CREATE OR REPLACE TRIGGER ADMSISA.RVI_UK
     9|   before insert ON ADMSISA.RSGOS_VGNTES  
    10|   for each row
    11| declare
    12|   V_SOLICITUD   NUMBER;
    13| begin
    14| -- SE ELIMINA EL RIGGER PORQUE FALLAN LAS CESIONES POR LA FORMA DE OPERAR
    15| -- TODAVIA NO CONOZCO PARA QUE SE IMPLEMENTO. SPPC. 12/09/2007.
    16|  /* SELECT RVI_NMRO_ITEM
    17|     INTO V_SOLICITUD
    18|     FROM RSGOS_VGNTES
    19|    WHERE RVI_NMRO_ITEM = :NEW.RVI_NMRO_ITEM
    20|      AND RVI_NMRO_ITEM > 0;
    21|     
    22|      RAISE_APPLICATION_ERROR(-20501,'Ya existe un riesgo asegurado ');*/
    23|      NULL;
    24| 
    25|    EXCEPTION
    26|      WHEN NO_DATA_FOUND THEN
    27|        NULL;
    28| end RVI_UK;
    29| /
