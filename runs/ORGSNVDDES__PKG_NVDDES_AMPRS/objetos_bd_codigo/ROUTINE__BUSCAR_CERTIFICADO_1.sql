-- Procedimientos/BUSCAR_CERTIFICADO.prc, líneas 1-37
     1| --
     2| -- BUSCAR_CERTIFICADO  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   BUSCAR_PERIODO (Function)
     6| --   PLZAS (Table)
     7| --   STANDARD (Package)
     8| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     9| --
    10| CREATE OR REPLACE PROCEDURE ADMSISA.BUSCAR_CERTIFICADO (POLIZA IN NUMBER, CLASE_POLIZA IN NUMBER, RAMO IN NUMBER, CERTIFICADO IN OUT NUMBER ) IS
    11| 
    12| PERIODO VARCHAR2(6);
    13| MENSAJE VARCHAR2(1000);
    14| BEGIN
    15| -- TRAER EL PERIODO ACTUAL
    16|   PERIODO := BUSCAR_PERIODO(MENSAJE);
    17|   IF MENSAJE IS NOT NULL THEN
    18|     RETURN;
    19|   END IF;
    20| 
    21| -- TRAER EL ULTIMO CERTIFICADO ABIERTO PARA LA POLIZA DE LA SOLICITUD
    22|   BEGIN
    23|     SELECT   POL_NMRO_CRTFCDO
    24|     INTO     CERTIFICADO
    25|     FROM     PLZAS
    26|     WHERE    POL_NMRO_PLZA   = POLIZA
    27|     AND      POL_RAM_CDGO    = RAMO
    28|     AND      POL_CDGO_CLSE   = CLASE_POLIZA;
    29|    EXCEPTION
    30|   WHEN NO_DATA_FOUND THEN
    31|    MENSAJE := 'No se encontro el certificado correspondiente.';  
    32|    RETURN;
    33|   END;
    34| END;
    35| 
    36| /
