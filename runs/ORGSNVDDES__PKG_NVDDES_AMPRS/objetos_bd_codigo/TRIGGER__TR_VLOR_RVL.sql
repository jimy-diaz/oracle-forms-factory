-- Triggers/TR_VLOR_RVL.trg, líneas 1-80
     1| --
     2| -- TR_VLOR_RVL  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AVLOR (Table)
     6| --   PKG_OPERACION (Package)
     7| --   RSGOS_VGNTES_AMPRO (Table)
     8| --   RSGOS_VGNTES_VLRES (Table)
     9| --   VLRES_AMPRO_PRDCTO (Table)
    10| --   VLRES_PRDCTO (Table)
    11| --   DBMS_STANDARD (Package)
    12| --   STANDARD (Package)
    13| --
    14| CREATE OR REPLACE TRIGGER ADMSISA.TR_VLOR_RVL
    15|   AFTER insert or update ON ADMSISA.RSGOS_VGNTES_AVLOR
    16|   for each row
    17| declare
    18|   VALOR_A     number;
    19|   VALOR_V     number;
    20|   VALOR_BASE  NUMBER;
    21| 
    22| BEGIN
    23|   IF PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND
    24|        PKG_OPERACION.N_RVL_NMRO_PLZA > 9999)  THEN
    25|     BEGIN
    26|       SELECT VPR_VLOR_BASE
    27|         INTO VALOR_BASE
    28|         FROM VLRES_PRDCTO
    29|        WHERE VPR_CDGO = PKG_OPERACION.N_RVL_CNCPTO_VLOR;
    30|     EXCEPTION
    31|       WHEN NO_DATA_FOUND THEN
    32|         RAISE_APPLICATION_ERROR(-20501,'No encontr� la parametrizaci�n del concepto ');
    33|       WHEN OTHERS THEN
    34|         RAISE_APPLICATION_ERROR(-20502,'Error obteniendo el valor base del concepto '||sqlerrm);
    35| 
    36|     END;
    37| 
    38|     BEGIN
    39|       SELECT RVA_VLOR_ASGRDO_TTAL
    40|         INTO VALOR_A
    41|         FROM RSGOS_VGNTES_AMPRO
    42|        WHERE RVA_CDGO_AMPRO  = PKG_OPERACION.N_RVL_CDGO_AMPRO
    43|          AND RVA_RAM_CDGO    = PKG_OPERACION.N_RVL_RAM_CDGO
    44|          AND RVA_NMRO_ITEM   = PKG_OPERACION.N_RVL_NMRO_ITEM
    45|          AND RVA_NMRO_PLZA   = PKG_OPERACION.N_RVL_NMRO_PLZA
    46|          AND RVA_CLSE_PLZA   = PKG_OPERACION.N_RVL_CLSE_PLZA;
    47|     EXCEPTION
    48|       WHEN NO_DATA_FOUND THEN
    49|         RAISE_APPLICATION_ERROR(-20503,'Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amparos no existe.');
    50|       WHEN OTHERS THEN
    51|         RAISE_APPLICATION_ERROR(-20504,'Error en el trigger TR_VLOR_RVL. Consultando el valor de la tabla de Amparos no existe.');
    52|     END;
    53| 
    54|     BEGIN
    55|       SELECT SUM(RVV_VLOR)
    56|         INTO VALOR_V
    57|         FROM RSGOS_VGNTES_VLRES,VLRES_AMPRO_PRDCTO
    58|        WHERE RVV_NMRO_ITEM   = PKG_OPERACION.N_RVL_NMRO_ITEM
    59|          AND RVV_NMRO_PLZA   = PKG_OPERACION.N_RVL_NMRO_PLZA
    60|          AND RVV_CLSE_PLZA   = PKG_OPERACION.N_RVL_CLSE_PLZA
    61|          AND RVV_RAM_CDGO    = PKG_OPERACION.N_RVL_RAM_CDGO
    62|          AND VAR_RAM_CDGO    = RVV_RAM_CDGO
    63|          AND VAR_CDGO_AMPRO  = PKG_OPERACION.N_RVL_CDGO_AMPRO
    64|          AND VAR_CNCPTO_VLOR = RVV_CNCPTO_VLOR
    65|          AND VAR_CNCPTO_VLOR != VALOR_BASE;
    66|     EXCEPTION
    67|       WHEN NO_DATA_FOUND THEN
    68|         RAISE_APPLICATION_ERROR(-20505,'Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlres no existe.');
    69|       WHEN OTHERS THEN
    70|         RAISE_APPLICATION_ERROR(-20506,'Error en el trigger TR_VLOR_RVL. Consultando el valor total de la tabla vlres no existe.'||TO_CHAR(VALOR_V));
    71|     END;
    72| 
    73|     IF NVL(VALOR_A,0) <> NVL(VALOR_V,0) THEN
    74|       RAISE_APPLICATION_ERROR(-20507,'Error en la trigger TR_VLOR_RVL. El valor asegurado no es igual a la suma de los conceptos');
    75|     END IF;
    76|   END IF;
    77| 
    78| end TR_VLOR_RVL;
    79| /
