-- Triggers/TRG_INDUCCIONES_DDAS.trg, líneas 1-50
     1| --
     2| -- TRG_INDUCCIONES_DDAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_ARRNDTRIOS (Table)
     6| --   ARRNDTRIOS (Table)
     7| --   NVDDES_DTCRDTO (Table)
     8| --   SLCTDES_ESTDIOS (Table)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_INDUCCIONES_DDAS
    13|   before INSERT OR UPDATE ON ADMSISA.DDAS_ARRNDTRIOS
    14|   for each row
    15| declare
    16|   V_TIPO   SLCTDES_ESTDIOS.SES_TPO_SLCTUD%TYPE;
    17|   V_POLIZA SLCTDES_ESTDIOS.SES_NMRO_PLZA%TYPE;
    18| 
    19| begin
    20|   BEGIN
    21|     SELECT S.SES_TPO_SLCTUD,S.SES_NMRO_PLZA
    22|       INTO V_TIPO,V_POLIZA
    23|       FROM SLCTDES_ESTDIOS S,ARRNDTRIOS A
    24|      WHERE A.ARR_NMRO_SLCTUD = :NEW.DAR_NMRO_SLCTUD
    25|        AND S.SES_NMRO = A.ARR_SES_NMRO;
    26| 
    27|     BEGIN
    28|       INSERT INTO NVDDES_DTCRDTO
    29|       (NVD_NMRO_SLCTUD,NVD_FCHA_MRA,NVD_TPO_IDNTFCCION,NVD_NMRO_IDNTFCCION,NVD_NMRO_PLZA,
    30|        NVD_CLSE_PLZA,NVD_CDGO_RMO,NVD_TPO_NVDAD,NVD_USRIO,NVD_FCHA_ACTLZCION,NVD_ESTDO_RPRTE,
    31|        NVD_OBSRVCION)
    32|       VALUES(:NEW.DAR_NMRO_SLCTUD,:NEW.DAR_FCHA_MRA,:NEW.DAR_TPO_IDNTFCCION,:NEW.DAR_NMRO_IDNTFCCION,
    33|       V_POLIZA,'00','12','04',USER,SYSDATE,'R','SOLICITUD DE INDUCCION');
    34|     EXCEPTION
    35|       WHEN DUP_VAL_ON_INDEX THEN
    36|         NULL;
    37|       WHEN OTHERS THEN
    38|         RAISE_APPLICATION_ERROR(-20501,'Error insertando la solicitud en novedades datacr�dito '||sqlerrm);
    39|     END;
    40| 
    41|   EXCEPTION
    42|     WHEN NO_DATA_FOUND THEN
    43|        NULL;
    44|     WHEN OTHERS THEN
    45|       RAISE_APPLICATION_ERROR(-20501,'Error consultando la solicitud '||sqlerrm);
    46|   END;
    47| 
    48| end TRG_INDUCCIONES;
    49| /
