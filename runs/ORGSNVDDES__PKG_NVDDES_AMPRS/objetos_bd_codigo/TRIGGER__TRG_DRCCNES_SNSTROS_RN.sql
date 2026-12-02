-- Triggers/TRG_DRCCNES_SNSTROS_RN.trg, líneas 1-39
     1| --
     2| -- TRG_DRCCNES_SNSTROS_RN  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DIRECCIONES (Table)
     6| --   AVSOS_SNSTROS (Table)
     7| --   MIG_AVSOS_SNSTROS (Table)
     8| --   MIG_MOVIMIENTOS_CRM (Table)
     9| --   SEQ_MIG_MCRM (Sequence)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DRCCNES_SNSTROS_RN
    13|    AFTER UPDATE OF DI_DIRECCION, DI_DIVPOL_CODIGO ON ADMSISA.DIRECCIONES FOR EACH ROW
    14| DECLARE
    15|   
    16|   CURSOR SEC IS
    17|         SELECT MA.SECUENCIA SEC_MIG
    18|         FROM AVSOS_SNSTROS A,
    19|              MIG_AVSOS_SNSTROS MA
    20|        WHERE A.SNA_NMRO_SNSTRO = MA.SNA_NMRO_SNSTRO
    21|          AND A.SNA_RAM_CDGO    = MA.SNA_RAM_CDGO
    22|          AND A.SNA_NMRO_ITEM   = :OLD.DI_SOLICITUD;
    23| 
    24|   V_SEC_MOV      MIG_MOVIMIENTOS_CRM.ID_MOV%TYPE;
    25| 
    26| BEGIN
    27|    IF :NEW.DI_TPO_DRCCION = 'R' THEN
    28|       FOR S IN SEC LOOP
    29|          V_SEC_MOV := SEQ_MIG_MCRM.NEXTVAL;
    30|          INSERT INTO MIG_MOVIMIENTOS_CRM (ID_MOV,ID_MIG,NOMBRE_TABLA,OPERACION,ESTADO,FECHA,FECHA_INSERT)
    31|          VALUES (V_SEC_MOV,S.SEC_MIG,'AVSOS_SNSTROS','U','I',TRUNC(SYSDATE),SYSDATE);
    32|       END LOOP;
    33|    END IF;
    34| EXCEPTION
    35|    WHEN OTHERS THEN
    36|      NULL;
    37| END;
    38| /
