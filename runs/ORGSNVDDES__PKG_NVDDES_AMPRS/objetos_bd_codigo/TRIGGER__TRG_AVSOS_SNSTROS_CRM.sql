-- Triggers/TRG_AVSOS_SNSTROS_CRM.trg, líneas 1-71
     1| --
     2| -- TRG_AVSOS_SNSTROS_CRM  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   MIG_AVSOS_SNSTROS (Table)
     7| --   MIG_MOVIMIENTOS_CRM (Table)
     8| --   SEQ_MIG_MCRM (Sequence)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_AVSOS_SNSTROS_CRM
    13|   BEFORE INSERT OR UPDATE OR DELETE ON ADMSISA.AVSOS_SNSTROS
    14|   FOR EACH ROW
    15| DECLARE
    16|   v_sec_mov      mig_movimientos_crm.id_mov%TYPE;
    17|   v_cod_rightnow mig_movimientos_crm.cod_rightnow%TYPE;
    18|   v_sec_mig      mig_movimientos_crm.id_mig%TYPE;
    19| BEGIN
    20|   v_sec_mov := seq_mig_mcrm.nextval;
    21|   IF INSERTING OR UPDATING THEN
    22|     BEGIN
    23|       --Se genera consulta para validar si existe codigo de crm para el avsos_snstros, si no existe se genera el registro en la tabla mig para envio al crm
    24|       SELECT m.cod_rightnow,m.secuencia
    25|         INTO v_cod_rightnow,v_sec_mig
    26|         FROM mig_avsos_snstros m
    27|        WHERE m.sna_nmro_snstro = :new.sna_nmro_snstro
    28|          AND m.sna_ram_cdgo = :new.sna_ram_cdgo;
    29|     EXCEPTION
    30|       WHEN NO_DATA_FOUND THEN
    31|         INSERT INTO mig_avsos_snstros (secuencia,sna_nmro_snstro,sna_ram_cdgo,fcrea)
    32|         VALUES (v_sec_mov,:new.sna_nmro_snstro,:new.sna_ram_cdgo,sysdate);
    33|     END;
    34|   ELSIF DELETING THEN
    35|     BEGIN
    36|       SELECT m.cod_rightnow,m.secuencia
    37|         INTO v_cod_rightnow,v_sec_mig
    38|         FROM mig_avsos_snstros m
    39|        WHERE m.sna_nmro_snstro = :old.sna_nmro_snstro
    40|          AND m.sna_ram_cdgo = :old.sna_ram_cdgo;
    41|     EXCEPTION
    42|       WHEN NO_DATA_FOUND THEN
    43|         v_cod_rightnow := NULL;
    44|     END;
    45|   END IF;
    46|   IF v_sec_mig IS NULL THEN
    47|     v_sec_mig := v_sec_mov;
    48|   END IF;
    49|   IF INSERTING THEN
    50|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    51|     VALUES (v_sec_mov,v_sec_mig,'AVSOS_SNSTROS','I','P',TRUNC(SYSDATE),SYSDATE);
    52|   ELSIF UPDATING THEN
    53|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    54|     VALUES (v_sec_mov,v_sec_mig,'AVSOS_SNSTROS','U','P',TRUNC(SYSDATE),SYSDATE);
    55|   ELSIF DELETING THEN
    56|     IF V_COD_RIGHTNOW IS NOT NULL THEN	
    57| 	   NULL;
    58| 	   /*INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    59|       VALUES (v_sec_mov,v_sec_mig,'AVSOS_SNSTROS','D','I',TRUNC(SYSDATE),SYSDATE);*/    
    60| 	ELSE
    61|       DELETE mig_avsos_snstros m
    62|        WHERE m.sna_nmro_snstro = :old.sna_nmro_snstro
    63|          AND m.sna_ram_cdgo = :old.sna_ram_cdgo;
    64|       DELETE mig_movimientos_crm m
    65|        WHERE m.id_mig = v_sec_mig
    66|          AND m.estado = 'I';
    67|     END IF;
    68|   END IF;
    69| END;
    70| /
