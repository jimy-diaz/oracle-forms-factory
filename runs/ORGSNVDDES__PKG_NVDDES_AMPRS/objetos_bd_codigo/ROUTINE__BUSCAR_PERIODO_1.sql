-- Funciones/BUSCAR_PERIODO.fnc, líneas 1-28
     1| --
     2| -- BUSCAR_PERIODO  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   PRMTROS (Table)
     6| --   STANDARD (Package)
     7| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     8| --
     9| CREATE OR REPLACE function ADMSISA.BUSCAR_PERIODO(MENSAJE OUT VARCHAR2)  RETURN VARCHAR2 IS
    10| /* ENCONTRAR EL PERIODO ACTUAL DE TRABAJO */
    11| PERIODO VARCHAR2(6);
    12| BEGIN
    13|   SELECT PAR_RFRNCIA INTO PERIODO
    14|     FROM PRMTROS
    15|    WHERE PAR_CDGO  = '1'
    16|      AND PAR_MDLO  = '6'
    17|      AND PAR_VLOR1 = 1;
    18|   RETURN PERIODO;
    19|   EXCEPTION
    20|     WHEN NO_DATA_FOUND THEN
    21|       MENSAJE := 'Error: No se encuentra definido el periodo actual en
    22|  la Tabla de parametros.';
    23| 
    24|       RETURN NULL;
    25| END;
    26| 
    27| /
