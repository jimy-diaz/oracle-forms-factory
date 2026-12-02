-- Triggers/TRG_DIRECCIONES.trg, líneas 1-37
     1| --
     2| -- TRG_DIRECCIONES  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DIRECCIONES (Table)
     6| --   DIRECCIONES_HIS (Table)
     7| --   SEQ_DIRECCIONES_HIS (Sequence)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.trg_direcciones
    12|   before update or delete ON ADMSISA.DIRECCIONES
    13|   for each row
    14| DECLARE
    15| 
    16|   V_OPERACION  VARCHAR2(1);
    17| 
    18| BEGIN
    19|   IF UPDATING THEN
    20|     V_OPERACION := 'A';
    21|   ELSE
    22|     V_OPERACION := 'D';
    23|   END IF;
    24| 
    25|   BEGIN
    26|     INSERT INTO DIRECCIONES_HIS
    27|       VALUES(SEQ_DIRECCIONES_HIS.NEXTVAL,:OLD.DI_SOLICITUD,:OLD.DI_TPO_DRCCION,:OLD.DI_DIRECCION,
    28|              :OLD.DI_DIVPOL_CODIGO,:OLD.DI_USRIO,:OLD.DI_FCHA_MDFCCION,:OLD.DI_TLFNO,:OLD.DI_EXTNSION,
    29|              :OLD.DI_ESTRTO,:OLD.DI_AREA,USER,SYSDATE,V_OPERACION);
    30|   EXCEPTION
    31|     WHEN OTHERS THEN
    32|       RAISE_APPLICATION_ERROR(-20550,'Error en trigger trg_direcciones historico '||' '||SQLERRM);
    33|   END;
    34| 
    35| end trg_direcciones;
    36| /
