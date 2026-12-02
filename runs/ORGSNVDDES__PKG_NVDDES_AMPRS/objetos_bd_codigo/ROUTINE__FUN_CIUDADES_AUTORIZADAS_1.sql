-- Funciones/FUN_CIUDADES_AUTORIZADAS.fnc, líneas 1-41
     1| --
     2| -- FUN_CIUDADES_AUTORIZADAS  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   CDDES_ATRZDAS (Table)
     6| --   SCRSL (Table)
     7| --   STANDARD (Package)
     8| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     9| --
    10| CREATE OR REPLACE function ADMSISA.FUN_CIUDADES_AUTORIZADAS(P_CODIGO   CDDES_ATRZDAS.CAU_DIV_CDGO%TYPE,
    11|                                                     P_SUCURSAL SCRSL.SUC_CDGO%TYPE) RETURN VARCHAR2 IS
    12|   CODIGO   CDDES_ATRZDAS.CAU_DIV_CDGO%TYPE;
    13|   RESULT   VARCHAR2(1);
    14| 
    15|   BEGIN
    16|     SELECT CAU_DIV_CDGO
    17|       INTO CODIGO
    18|       FROM CDDES_ATRZDAS
    19|      WHERE CAU_DIV_CDGO = P_CODIGO
    20|        AND CAU_SUC_CDGO = P_SUCURSAL;
    21|     RESULT := 'S';
    22|     RETURN(RESULT);
    23|   EXCEPTION
    24| 	  WHEN NO_DATA_FOUND THEN
    25| 	    BEGIN
    26|   	    SELECT DISTINCT SUC_DIV_CDGO
    27| 	        INTO CODIGO
    28| 	        FROM SCRSL
    29| 	       WHERE SUC_DIV_CDGO = P_CODIGO
    30| 	         AND SUC_CIA_CDGO = '40';
    31|   	    RESULT := 'S';
    32|       EXCEPTION
    33| 	      WHEN NO_DATA_FOUND THEN	 
    34| 	        RESULT := 'N';
    35|   	  END; 
    36|      RETURN(RESULT);
    37| 
    38| end FUN_CIUDADES_AUTORIZADAS;
    39| 
    40| /
