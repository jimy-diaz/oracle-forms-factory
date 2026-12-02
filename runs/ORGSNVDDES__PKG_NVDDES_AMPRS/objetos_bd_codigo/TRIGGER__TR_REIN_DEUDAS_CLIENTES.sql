-- Triggers/TR_REIN_DEUDAS_CLIENTES.trg, líneas 1-72
     1| --
     2| -- TR_REIN_DEUDAS_CLIENTES  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_PLZAS (Table)
     6| --   DEUDAS_CLIENTES (Table)
     7| --   INCONSISTENCIAS_DEUDAS (Table)
     8| --   PRC_INSERTA_INCONSISTENCIAS_D (Procedure)
     9| --   PRDCTO_RCDO (Table)
    10| --   VLRES_PRDCTO (Table)
    11| --   DEUDAS_CLIENTES (Synonym)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --
    15| CREATE OR REPLACE TRIGGER ADMSISA.TR_REIN_DEUDAS_CLIENTES
    16| AFTER INSERT OR DELETE ON ADMSISA.DDAS_PLZAS FOR EACH ROW
    17| DECLARE
    18|   vEsSiniestro VARCHAR2(1);
    19|   vConcepto    ddas_plzas.ddp_cncpto%type;
    20|   vError       inconsistencias_deudas.observaciones%type;
    21|   CURSOR C_ES_SINIESTRO(pConcepto varchar2) IS
    22|     SELECT vpr_tpo_vlor
    23|       FROM prdcto_rcdo, vlres_prdcto
    24|      WHERE prc_ram_cdgo = vpr_ram_cdgo
    25|        AND prc_cncpto_vlor = vpr_cdgo
    26|        AND prc_cncpto_vlor = pConcepto;
    27|        --AND prc_cncpto_rcdo = pConcepto;  -- Este no es el concepto correcto por eso no tomaba los reintegros G.G.M. 14/06/2011
    28| BEGIN
    29|   IF INSERTING THEN
    30|     vConcepto := :NEW.DDP_CNCPTO;
    31|   ELSE
    32|     vConcepto := :OLD.DDP_CNCPTO;
    33|   END IF;
    34|   begin
    35|     open C_ES_SINIESTRO(vConcepto);
    36|     fetch C_ES_SINIESTRO
    37|       INTO vEsSiniestro;
    38|   exception
    39|     when others then
    40|         vError := 'Campo con Numero solicitud y fecha mora,  TR_REIN_DEUDAS_CLIENTES. Trayendo el tipo de concepto.'||SQLERRM;
    41|         prc_inserta_inconsistencias_d(:NEW.DDP_NMRO_SLCTUD, :NEW.DDP_FCHA_MRA, vError, user, sysdate);
    42|   end;
    43|   IF vEsSiniestro = 'S' then
    44|     IF INSERTING THEN
    45|       BEGIN
    46|         UPDATE DEUDAS_CLIENTES
    47|            SET VALOR_TOTAL_ABONOS = VALOR_TOTAL_ABONOS + :NEW.DDP_VLOR_DDA,
    48|                VALOR_ABONOS_SINI  = VALOR_ABONOS_SINI + :NEW.DDP_VLOR_DDA
    49|          where numero_obligacion = :NEW.DDP_NMRO_SLCTUD
    50|            and fecha_inicio_siniestro = :NEW.DDP_FCHA_MRA;
    51|       exception
    52|         when others then
    53|           vError := 'Campo con Numero solicitud y fecha mora,  TR_REIN_DEUDAS_CLIENTES.  No pudo actualizar en deudas clientes.'||SQLERRM;
    54|           prc_inserta_inconsistencias_d(:NEW.DDP_NMRO_SLCTUD, :NEW.DDP_FCHA_MRA, vError, user, sysdate);
    55|       END;
    56|     ELSE
    57|       BEGIN
    58|         UPDATE DEUDAS_CLIENTES
    59|            SET VALOR_TOTAL_ABONOS = VALOR_TOTAL_ABONOS - :OLD.DDP_VLOR_DDA,
    60|                VALOR_ABONOS_SINI  = VALOR_ABONOS_SINI - :OLD.DDP_VLOR_DDA
    61|          where numero_obligacion = :OLD.DDP_NMRO_SLCTUD
    62|            and fecha_inicio_siniestro = :OLD.DDP_FCHA_MRA;
    63|       exception
    64|         when others then
    65|           vError := 'Campo con Numero solicitud y fecha mora,  TR_REIN_DEUDAS_CLIENTES.  No pudo actualizar en deudas clientes.'||SQLERRM;
    66|           prc_inserta_inconsistencias_d(:OLD.DDP_NMRO_SLCTUD, :OLD.DDP_FCHA_MRA, vError, user, sysdate);
    67|       END;
    68|     END IF;
    69|   END IF;
    70| END TR_REIN_DEUDAS_CLIENTES;
    71| /
