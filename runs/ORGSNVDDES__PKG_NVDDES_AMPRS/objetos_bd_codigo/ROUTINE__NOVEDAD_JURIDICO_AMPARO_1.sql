-- Funciones/NOVEDAD_JURIDICO_AMPARO.fnc, líneas 1-76
     1| --
     2| -- NOVEDAD_JURIDICO_AMPARO  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   AMPROS_SNSTROS (Table)
     6| --   AVSOS_SNSTROS (Table)
     7| --   DDAS_VGNTES_ARRNDMNTOS (Table)
     8| --   PKG_GENERAL_PROCESOS (Package)
     9| --   PLZAS (Table)
    10| --   PKG_GENERAL_PROCESOS (Synonym)
    11| --   STANDARD (Package)
    12| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    13| --
    14| CREATE OR REPLACE FUNCTION ADMSISA.NOVEDAD_JURIDICO_AMPARO(NMRO_SOLICITUD NUMBER,
    15|                                                    RAMO           VARCHAR2,
    16|                                                    AMPARO         VARCHAR2) RETURN NUMBER IS
    17| 
    18| 
    19| 
    20|   CURSOR C_SNSTROS IS
    21|     SELECT DVA.DVA_FCHA_MRA
    22|       FROM DDAS_VGNTES_ARRNDMNTOS DVA, AMPROS_SNSTROS AMS
    23|      WHERE DVA.DVA_NMRO_SLCTUD = NMRO_SOLICITUD
    24|        AND DVA.DVA_NMRO_SLCTUD = AMS.AMS_NMRO_ITEM
    25|        AND DVA.DVA_FCHA_MRA = AMS.AMS_FCHA_MRA
    26|        AND AMS.AMS_CDGO_AMPRO = AMPARO
    27|        AND DVA.DVA_ESTDO = '01';
    28| 
    29| 
    30|   Solicitud      Number(1);
    31|   V_FECHA_MORA   DATE;
    32|   V_SUCURSAL     VARCHAR2(6);
    33|   V_SINIESTRO    NUMBER;
    34| 
    35|   BEGIN
    36|     OPEN C_SNSTROS;
    37|     LOOP
    38|       FETCH C_SNSTROS INTO V_FECHA_MORA;
    39|       IF C_SNSTROS%NOTFOUND THEN
    40|         IF C_SNSTROS%ROWCOUNT = 0 THEN
    41|           BEGIN
    42|             SELECT POL_SUC_CDGO,SNA_NMRO_SNSTRO
    43|               INTO V_SUCURSAL, V_SINIESTRO
    44|               FROM AVSOS_SNSTROS, PLZAS
    45|              WHERE SNA_NMRO_PLZA = POL_NMRO_PLZA
    46|                AND SNA_NMRO_ITEM = NMRO_SOLICITUD
    47|                AND SNA_FCHA_SNSTRO = V_FECHA_MORA;
    48|           EXCEPTION
    49|             WHEN OTHERS THEN
    50|               V_SUCURSAL := NULL;
    51|           END;
    52| 
    53|           IF PKG_GENERAL_PROCESOS.FUN_PROCESOS_SN(V_SUCURSAL,NMRO_SOLICITUD,V_FECHA_MORA,V_SINIESTRO) = 'N' THEN
    54|             SOLICITUD := 0;
    55|             Return(solicitud);
    56|             EXIT;
    57|           ELSE
    58|             SOLICITUD := 1;
    59|             Return(solicitud);
    60|             EXIT;
    61|           END IF;
    62|         ELSE
    63|           EXIT;
    64|         END IF;
    65|       END IF;
    66| 
    67|       solicitud := 1;
    68|       return(solicitud);
    69|       EXIT;
    70| 
    71|     END LOOP;
    72|     CLOSE C_SNSTROS;
    73| 
    74| END NOVEDAD_JURIDICO_AMPARO;
    75| /
