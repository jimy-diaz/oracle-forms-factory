-- Triggers/TRG_SSPNSNES_SNSTROS_CRM.trg, líneas 1-77
     1| --
     2| -- TRG_SSPNSNES_SNSTROS_CRM  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   SSPNSNES_SNSTROS (Table)
     6| --   MIG_MOVIMIENTOS_CRM (Table)
     7| --   MIG_SSPNSNES_SNSTROS (Table)
     8| --   SEQ_MIG_MCRM (Sequence)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_SSPNSNES_SNSTROS_CRM
    13|   BEFORE INSERT OR UPDATE OR DELETE ON ADMSISA.SSPNSNES_SNSTROS
    14|   FOR EACH ROW
    15| DECLARE
    16|   v_sec_mov      mig_movimientos_crm.id_mov%TYPE;
    17|   v_cod_rightnow mig_movimientos_crm.cod_rightnow%TYPE;
    18|   v_sec_mig      mig_movimientos_crm.id_mig%TYPE;
    19| BEGIN
    20|   v_sec_mov := seq_mig_mcrm.nextval;
    21|   IF INSERTING OR UPDATING THEN
    22|     BEGIN
    23|       --Se genera consulta para validar si existe codigo de crm para el sspnsnes_snstros, si no existe se genera el registro en la tabla mig para envio al crm
    24|       SELECT m.cod_rightnow,m.secuencia
    25|         INTO v_cod_rightnow,v_sec_mig
    26|         FROM mig_sspnsnes_snstros m
    27|        WHERE m.ssn_nmro_snstro   = :new.ssn_nmro_snstro
    28|          AND m.ssn_ram_cdgo      = :new.ssn_ram_cdgo
    29|          AND m.ssn_cdgo_ampro    = :new.ssn_cdgo_ampro
    30|          AND m.ssn_cdgo_sspnsion = :new.ssn_cdgo_sspnsion;
    31|     EXCEPTION
    32|       WHEN NO_DATA_FOUND THEN
    33|         INSERT INTO mig_sspnsnes_snstros (secuencia,ssn_nmro_snstro,ssn_ram_cdgo,ssn_cdgo_ampro,ssn_cdgo_sspnsion,fcrea)
    34|         VALUES (v_sec_mov,:new.ssn_nmro_snstro,:new.ssn_ram_cdgo,:new.ssn_cdgo_ampro,:new.ssn_cdgo_sspnsion,sysdate);
    35|     END;
    36|   ELSIF DELETING THEN
    37|     BEGIN
    38|       SELECT m.cod_rightnow,m.secuencia
    39|         INTO v_cod_rightnow,v_sec_mig
    40|         FROM mig_sspnsnes_snstros m
    41|        WHERE m.ssn_nmro_snstro   = :old.ssn_nmro_snstro
    42|          AND m.ssn_ram_cdgo      = :old.ssn_ram_cdgo
    43|          AND m.ssn_cdgo_ampro    = :old.ssn_cdgo_ampro
    44|          AND m.ssn_cdgo_sspnsion = :old.ssn_cdgo_sspnsion;
    45|     EXCEPTION
    46|       WHEN NO_DATA_FOUND THEN
    47|         v_cod_rightnow := NULL;
    48|     END;
    49|   END IF;
    50|   IF v_sec_mig IS NULL THEN
    51|     v_sec_mig := v_sec_mov;
    52|   END IF;
    53|   IF INSERTING THEN
    54|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    55|     VALUES (v_sec_mov,v_sec_mig,'SSPNSNES_SNSTROS','I','P',TRUNC(SYSDATE),SYSDATE);
    56|   ELSIF UPDATING THEN
    57|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    58|     VALUES (v_sec_mov,v_sec_mig,'SSPNSNES_SNSTROS','U','P',TRUNC(SYSDATE),SYSDATE);
    59|   ELSIF DELETING THEN
    60|     IF V_COD_RIGHTNOW IS NOT NULL THEN	
    61| 	   NULL;
    62| 	   /*INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    63|       VALUES (v_sec_mov,v_sec_mig,'SSPNSNES_SNSTROS','D','I',TRUNC(SYSDATE),SYSDATE);*/    
    64| 	ELSE
    65|       DELETE mig_sspnsnes_snstros m
    66|        WHERE m.ssn_nmro_snstro   = :old.ssn_nmro_snstro
    67|          AND m.ssn_ram_cdgo      = :old.ssn_ram_cdgo
    68|          AND m.ssn_cdgo_ampro    = :old.ssn_cdgo_ampro
    69|          AND m.ssn_cdgo_sspnsion = :old.ssn_cdgo_sspnsion;
    70|       DELETE mig_movimientos_crm m
    71|        WHERE m.id_mig = v_sec_mig
    72|          AND m.estado = 'I';
    73|     END IF;
    74|   END IF;
    75| END;
    76| /
