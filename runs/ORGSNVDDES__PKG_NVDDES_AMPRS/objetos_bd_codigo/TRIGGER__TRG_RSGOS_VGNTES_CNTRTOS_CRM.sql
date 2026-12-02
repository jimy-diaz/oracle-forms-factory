-- Triggers/TRG_RSGOS_VGNTES_CNTRTOS_CRM.trg, líneas 1-78
     1| --
     2| -- TRG_RSGOS_VGNTES_CNTRTOS_CRM  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_CNTRTOS (Table)
     6| --   MIG_MOVIMIENTOS_CRM (Table)
     7| --   MIG_RSGOS_VGNTES_CNTRTOS (Table)
     8| --   SEQ_MIG_MCRM (Sequence)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_RSGOS_VGNTES_CNTRTOS_CRM
    13|   BEFORE INSERT OR UPDATE OR DELETE ON ADMSISA.RSGOS_VGNTES_CNTRTOS
    14|   FOR EACH ROW
    15| DECLARE
    16|   v_sec_mov      mig_movimientos_crm.id_mov%TYPE;
    17|   v_cod_rightnow mig_movimientos_crm.cod_rightnow%TYPE;
    18|   v_sec_mig      mig_movimientos_crm.id_mig%TYPE;
    19| BEGIN
    20|   v_sec_mov := seq_mig_mcrm.nextval;
    21|   IF INSERTING OR UPDATING THEN
    22|     BEGIN
    23|       --Se genera consulta para validar si existe codigo de crm para el cobrador, si no existe se genera el registro en la tabla mig para envio al crm
    24|       SELECT mc.cod_rightnow,mc.secuencia
    25|         INTO v_cod_rightnow,v_sec_mig
    26|         FROM mig_rsgos_vgntes_cntrtos mc
    27|        WHERE mc.rvc_nmro_item = :new.rvc_nmro_item
    28|          AND mc.rvc_nmro_plza = :new.rvc_nmro_plza
    29|          AND mc.rvc_clse_plza = :new.rvc_clse_plza
    30|          AND mc.rvc_ram_cdgo  = :new.rvc_ram_cdgo;
    31|     EXCEPTION
    32|       WHEN NO_DATA_FOUND THEN
    33|         INSERT INTO mig_rsgos_vgntes_cntrtos (secuencia,rvc_nmro_item,rvc_nmro_plza,rvc_clse_plza,rvc_ram_cdgo,fcrea)
    34|         VALUES (v_sec_mov,:new.rvc_nmro_item,:new.rvc_nmro_plza,:new.rvc_clse_plza,:new.rvc_ram_cdgo,sysdate);
    35|     END;
    36|   ELSIF DELETING THEN
    37|     BEGIN
    38|       --Se genera consulta para validar si existe codigo de crm para el cobrador, si no existe se genera el registro en la tabla mig para envio al crm
    39|       SELECT mc.cod_rightnow,mc.secuencia
    40|         INTO v_cod_rightnow,v_sec_mig
    41|         FROM mig_rsgos_vgntes_cntrtos mc
    42|        WHERE mc.rvc_nmro_item = :old.rvc_nmro_item
    43|          AND mc.rvc_nmro_plza = :old.rvc_nmro_plza
    44|          AND mc.rvc_clse_plza = :old.rvc_clse_plza
    45|          AND mc.rvc_ram_cdgo  = :old.rvc_ram_cdgo;
    46|     EXCEPTION
    47|       WHEN NO_DATA_FOUND THEN
    48|         v_cod_rightnow := NULL;
    49|     END;
    50|   END IF;
    51|   IF v_sec_mig IS NULL THEN
    52|     v_sec_mig := v_sec_mov;
    53|   END IF;
    54|   IF INSERTING THEN
    55|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    56|     VALUES (v_sec_mov,v_sec_mig,'RSGOS_VGNTES_CNTRTOS','I','I',TRUNC(SYSDATE),SYSDATE);
    57|   ELSIF UPDATING THEN
    58|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    59|     VALUES (v_sec_mov,v_sec_mig,'RSGOS_VGNTES_CNTRTOS','U','I',TRUNC(SYSDATE),SYSDATE);
    60|   ELSIF DELETING THEN
    61|     IF V_COD_RIGHTNOW IS NOT NULL THEN	
    62| 	   NULL;
    63| 	   /*INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    64|       VALUES (v_sec_mov,v_sec_mig,'RSGOS_VGNTES_CNTRTOS','D','I',TRUNC(SYSDATE),SYSDATE);*/    
    65| 	ELSE
    66|       DELETE mig_rsgos_vgntes_cntrtos mc
    67|        WHERE mc.rvc_nmro_item = :old.rvc_nmro_item
    68|          AND mc.rvc_nmro_plza = :old.rvc_nmro_plza
    69|          AND mc.rvc_clse_plza = :old.rvc_clse_plza
    70|          AND mc.rvc_ram_cdgo  = :old.rvc_ram_cdgo;
    71|       DELETE mig_movimientos_crm m
    72|        WHERE m.id_mig = v_sec_mig
    73|          AND m.estado = 'I';
    74|     END IF;
    75|   END IF;
    76| END;
    77| /
