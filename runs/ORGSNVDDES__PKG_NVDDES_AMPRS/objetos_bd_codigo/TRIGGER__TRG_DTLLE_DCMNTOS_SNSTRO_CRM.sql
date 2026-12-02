-- Triggers/TRG_DTLLE_DCMNTOS_SNSTRO_CRM.trg, líneas 1-71
     1| --
     2| -- TRG_DTLLE_DCMNTOS_SNSTRO_CRM  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DTLLE_DCMNTOS_SNSTRO (Table)
     6| --   MIG_DTLLE_DCMNTOS_SNSTRO (Table)
     7| --   MIG_MOVIMIENTOS_CRM (Table)
     8| --   SEQ_MIG_MCRM (Sequence)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DTLLE_DCMNTOS_SNSTRO_CRM 
    13|   BEFORE INSERT OR UPDATE OR DELETE ON ADMSISA.DTLLE_DCMNTOS_SNSTRO
    14|   FOR EACH ROW
    15| DECLARE
    16|   v_sec_mov      mig_movimientos_crm.id_mov%TYPE;
    17|   v_cod_rightnow mig_movimientos_crm.cod_rightnow%TYPE;
    18|   v_sec_mig      mig_movimientos_crm.id_mig%TYPE;
    19| BEGIN
    20|   v_sec_mov := seq_mig_mcrm.nextval;
    21|   IF INSERTING OR UPDATING THEN
    22|     BEGIN
    23|       --Se genera consulta para validar si existe codigo de crm para el dtlle_dcmntos_snstro, si no existe se genera el registro en la tabla mig para envio al crm
    24|       SELECT m.cod_rightnow,m.secuencia
    25|         INTO v_cod_rightnow,v_sec_mig
    26|         FROM mig_dtlle_dcmntos_snstro m
    27|        WHERE m.dds_nmro_item = :new.dds_nmro_item
    28|          AND m.dds_codigo_documento = :new.dds_codigo_documento;
    29|     EXCEPTION
    30|       WHEN NO_DATA_FOUND THEN
    31|         INSERT INTO mig_dtlle_dcmntos_snstro (secuencia,dds_nmro_item,dds_codigo_documento,fcrea)
    32|         VALUES (v_sec_mov,:new.dds_nmro_item,:new.dds_codigo_documento,sysdate);
    33|     END;
    34|   ELSIF DELETING THEN
    35|     BEGIN
    36|       SELECT m.cod_rightnow,m.secuencia
    37|         INTO v_cod_rightnow,v_sec_mig
    38|         FROM mig_dtlle_dcmntos_snstro m
    39|        WHERE m.dds_nmro_item = :old.dds_nmro_item
    40|          AND m.dds_codigo_documento = :old.dds_codigo_documento;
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
    51|     VALUES (v_sec_mov,v_sec_mig,'DTLLE_DCMNTOS_SNSTRO','I','I',TRUNC(SYSDATE),SYSDATE);
    52|   ELSIF UPDATING THEN
    53|     INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    54|     VALUES (v_sec_mov,v_sec_mig,'DTLLE_DCMNTOS_SNSTRO','U','I',TRUNC(SYSDATE),SYSDATE);
    55|   ELSIF DELETING THEN
    56|     IF V_COD_RIGHTNOW IS NOT NULL THEN	
    57| 	   NULL;
    58| 	   /*INSERT INTO mig_movimientos_crm (id_mov,id_mig,nombre_tabla,operacion,estado,fecha,fecha_insert)
    59|       VALUES (v_sec_mov,v_sec_mig,'DTLLE_DCMNTOS_SNSTRO','D','I',TRUNC(SYSDATE),SYSDATE);*/    
    60| 	ELSE
    61|       DELETE mig_dtlle_dcmntos_snstro m
    62|        WHERE m.dds_nmro_item = :old.dds_nmro_item
    63|          AND m.dds_codigo_documento = :old.dds_codigo_documento;
    64|       DELETE mig_movimientos_crm m
    65|        WHERE m.id_mig = v_sec_mig
    66|          AND m.estado = 'I';
    67|     END IF;
    68|   END IF;
    69| END;
    70| /
