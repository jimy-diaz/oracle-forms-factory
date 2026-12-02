-- Triggers/TR_LIMITE_DEUDAS.trg, líneas 1-30
     1| --
     2| -- TR_LIMITE_DEUDAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LMTES_IND_RSGOS (Table)
     6| --   DEUDAS_CLIENTES (Table)
     7| --   INCONSISTENCIAS_DEUDAS (Table)
     8| --   PRC_INSERTA_INCONSISTENCIAS_D (Procedure)
     9| --   DEUDAS_CLIENTES (Synonym)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TR_LIMITE_DEUDAS
    13|   before update ON ADMSISA.LMTES_IND_RSGOS
    14|   for each row
    15| declare
    16|    vError Inconsistencias_deudas.Observaciones%type;
    17| 
    18| BEGIN
    19|   UPDATE DEUDAS_CLIENTES
    20|      SET NUMERO_PAGOS = :NEW.LIR_CNTDAD_PGOS
    21|    WHERE NUMERO_OBLIGACION = :NEW.LIR_NMRO_ITEM
    22|      AND FECHA_INICIO_SINIESTRO = :NEW.LIR_FCHA_MRA;
    23| EXCEPTION
    24|   WHEN OTHERS THEN
    25|        vError := 'Campo con Numero solicitud y fecha mora,  Error en trigger TR_LIMITE_DEUDAS. No pudo actualizar numero de pagos. '||SQLERRM;
    26|        prc_inserta_inconsistencias_d(:NEW.LIR_NMRO_ITEM, :NEW.LIR_FCHA_MRA, vError, user, sysdate);
    27| 
    28| END TR_LIMITE_DEUDAS;
    29| /
