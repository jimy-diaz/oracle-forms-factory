-- Triggers/TR_VLOR_RVA.trg, líneas 1-51
     1| --
     2| -- TR_VLOR_RVA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AVLOR (Table)
     6| --   PKG_OPERACION (Package)
     7| --   RSGOS_VGNTES_VLRES (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TR_VLOR_RVA
    12|   before insert or update ON ADMSISA.RSGOS_VGNTES_AVLOR
    13|   for each row
    14| declare
    15|   VALOR       number;
    16| 
    17| BEGIN
    18|   IF PKG_OPERACION.N_RVL_NMRO_PLZA < 100000 AND (PKG_OPERACION.N_RVL_NMRO_PLZA < 9000 AND
    19|          PKG_OPERACION.N_RVL_NMRO_PLZA > 9999) THEN
    20|     BEGIN
    21|       SELECT RVV_VLOR
    22|         INTO VALOR
    23|         FROM RSGOS_VGNTES_VLRES
    24|        WHERE RVV_NMRO_ITEM  = PKG_OPERACION.N_RVL_NMRO_ITEM
    25|          AND RVV_NMRO_PLZA  = PKG_OPERACION.N_RVL_NMRO_PLZA
    26|          AND RVV_CLSE_PLZA  = PKG_OPERACION.N_RVL_CLSE_PLZA
    27|          AND RVV_RAM_CDGO   = PKG_OPERACION.N_RVL_RAM_CDGO
    28|          AND RVV_CNCPTO_VLOR = PKG_OPERACION.N_RVL_CNCPTO_VLOR;
    29|     EXCEPTION
    30|       WHEN NO_DATA_FOUND THEN
    31|         RAISE_APPLICATION_ERROR(-20010,'Error en el trigger. El valor de la tabla de valores no existe.');
    32|       WHEN OTHERS THEN
    33|         RAISE_APPLICATION_ERROR(-20011,'Error en el trigger consultando el valor de la tabla de valores no existe.');
    34|     END;
    35| 
    36|     IF (PKG_OPERACION.V_RVL_VLOR <> PKG_OPERACION.N_RVL_VLOR) THEN
    37|       IF VALOR <> PKG_OPERACION.N_RVL_VLOR THEN
    38|         RAISE_APPLICATION_ERROR(-20012,'Error en la transaccion. El valor del concepto en la tabla de valores no es igual');
    39|       END IF;
    40|     END IF;
    41|   END IF;
    42| 
    43| 
    44|    IF PKG_OPERACION.N_RVL_CNCPTO_VLOR = '01' AND PKG_OPERACION.N_RVL_VLOR = 0 THEN
    45|      RAISE_APPLICATION_ERROR(-20012,'Error en la transaccion. El valor del concepto no puede ser cero.');
    46|    END IF;
    47| 
    48| 
    49| END TR_VLOR_RVA;
    50| /
