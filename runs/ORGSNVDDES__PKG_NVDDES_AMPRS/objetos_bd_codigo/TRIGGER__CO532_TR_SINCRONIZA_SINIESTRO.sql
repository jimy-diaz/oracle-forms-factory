-- Triggers/CO532_TR_SINCRONIZA_SINIESTRO.trg, líneas 1-95
     1| --
     2| -- CO532_TR_SINCRONIZA_SINIESTRO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   CO532_AUD_DIST (Table)
     7| --   CO532_PK_INTEGRACION_SAI (Package)
     8| --   CO532_SEC_AUD_DIST (Sequence)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.CO532_TR_SINCRONIZA_SINIESTRO
    12|   AFTER UPDATE OF SNA_FCHA_AVSO, SNA_FCHA_SNSTRO, SNA_VLOR_AVSDO, SNA_VLOR_CNSTTDO, SNA_VLOR_PGDO, SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO, SNA_VLOR_GSTOS, SNA_FCHA_ESTDO, SNA_FCHA_MDFCCION ON ADMSISA.AVSOS_SNSTROS
    13|   FOR EACH ROW
    14|   WHEN ((new. SNA_FCHA_AVSO <> old.
    15|         SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or
    16|         new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or
    17|         new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or
    18|         new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or
    19|         new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or
    20|         new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or
    21|         new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or
    22|         new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO)
    23|  -- ogomez 19102018
    24|  --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION)
    25|  )
    26| DECLARE
    27|   v_avsos_snstros admsisa.avsos_snstros%ROWTYPE;
    28|   v_sqlerrm       varchar2(1024);
    29| BEGIN
    30|   --> Mantis 66635: se controla la nulidad de los datos :new.*. Si no se actualiza el campo, se deja el valor :old
    31|   v_avsos_snstros.sna_nmro_snstro  := nvl(:new.sna_nmro_snstro,
    32|                                           :old.sna_nmro_snstro);
    33|   v_avsos_snstros.sna_nmro_plza    := nvl(:new.sna_nmro_plza,
    34|                                           :old.sna_nmro_plza);
    35|   v_avsos_snstros.sna_causa_snstro := nvl(:new.sna_causa_snstro,
    36|                                           :old.sna_causa_snstro);
    37|   v_avsos_snstros.sna_ram_cdgo     := nvl(:new.sna_ram_cdgo,
    38|                                           :old.sna_ram_cdgo);
    39|   v_avsos_snstros.sna_clse_plza    := nvl(:new.sna_clse_plza,
    40|                                           :old.sna_clse_plza);
    41|   v_avsos_snstros.sna_estdo_snstro := nvl(:new.sna_estdo_snstro,
    42|                                           :old.sna_estdo_snstro);
    43|   v_avsos_snstros.sna_estdo_pgo    := nvl(:new.sna_estdo_pgo,
    44|                                           :old.sna_estdo_pgo);
    45|   v_avsos_snstros.sna_vlor_avsdo   := nvl(:new.sna_vlor_avsdo,
    46|                                           :old.sna_vlor_avsdo);
    47|   v_avsos_snstros.sna_vlor_cnsttdo := nvl(:new.sna_vlor_cnsttdo,
    48|                                           :old.sna_vlor_cnsttdo);
    49|   v_avsos_snstros.sna_fcha_snstro  := nvl(:new.sna_fcha_snstro,
    50|                                           :old.sna_fcha_snstro);
    51|   v_avsos_snstros.SNA_NMRO_ITEM    := nvl(:new.SNA_NMRO_ITEM,
    52|                                           :old.SNA_NMRO_ITEM);
    53|   --Cuando el estado nuevo de siniestro sea 02 vigente, no haga nada.
    54|   if :new.sna_estdo_snstro <> '02' then
    55|     admsisa.co532_pk_integracion_Sai.pr_actualizar_siniestros(v_avsos_snstros);
    56|     INSERT INTO co532_aud_dist
    57|       (hist_distr_cod_his_dis,
    58|        siniestro_cod_sin,
    59|        cod_aud,
    60|        paso,
    61|        fecha,
    62|        funcion,
    63|        observacion)
    64|     VALUES
    65|       (93,
    66|        v_avsos_snstros.sna_nmro_snstro,
    67|        co532_sec_aud_dist.NEXTVAL,
    68|        -1,
    69|        SYSDATE,
    70|        'CO532_TR_SINCRONIZA_SINIESTRO',
    71|        'ok');
    72|   end if;
    73|   --ASANCHEZ 15/10/2018
    74| EXCEPTION
    75|   WHEN OTHERS THEN
    76|     v_sqlerrm := SQLERRM;
    77|     INSERT INTO co532_aud_dist
    78|       (hist_distr_cod_his_dis,
    79|        siniestro_cod_sin,
    80|        cod_aud,
    81|        paso,
    82|        fecha,
    83|        funcion,
    84|        observacion)
    85|     VALUES
    86|       (-1,
    87|        v_avsos_snstros.sna_nmro_snstro,
    88|        co532_sec_aud_dist.NEXTVAL,
    89|        -1,
    90|        SYSDATE,
    91|        'CO532_TR_SINCRONIZA_SINIESTRO',
    92|        v_sqlerrm);
    93| END;
    94| /
