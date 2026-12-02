-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L9577-L9739 | ACTIVAR_CONTROLES
PROCEDURE ACTIVAR_CONTROLES(TIPO VARCHAR2) IS
 block_id Block := find_block('ARR');
 def_where VARCHAR2(512);
BEGIN
	
IF :TMP_tpo_slctud = 'AV' THEN
  set_block_property('arr',update_allowed,property_true);
  set_item_property('ARR_ESTDO_CMBIO',updateable,property_true);
END IF;

IF TIPO = 'S' THEN  
   IF :TMP_tpo_slctud NOT IN ('MV','IC','GP') THEN
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_true);
      set_item_property('TMP_VLR_ESTDIOS',updateable,property_true);
      set_item_property('TMP_VLR_ESTDIOS',NAVIGABLE,property_true);
   END IF;

   IF :TMP_tpo_slctud <> 'GL' THEN
      :LIQ_NO := 0;
      set_item_property('LIQ_NO',updateable,property_false);
   END IF;

   If :TMP_tpo_slctud = 'AC' Then
      set_item_property('ses_tpo_inmble',updateable,property_false);
      set_item_property('ses_dstno_inmble',updateable,property_false);
      set_item_property('ses_nmro_plza',updateable,property_false);
      set_item_property('ses_clse_plza',updateable,property_false); 
      set_item_property('ses_cnon_arrndmnto',updateable,property_true);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('tmp_vlor_descto',updateable,property_true);
      set_item_property('ses_cta_admnstrcion',updateable,property_true);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
      :GLOBAL.TERMINA_BIEN := 'S';
   Elsif :TMP_tpo_slctud='TS'Then
      set_item_property('ses_tpo_inmble',updateable,property_false);
      set_item_property('ses_dstno_inmble',updateable,property_false);
      set_item_property('ses_nmro_plza',updateable,property_true); 
      set_item_property('ses_clse_plza',updateable,property_false); 
      set_item_property('ses_cnon_arrndmnto',updateable,property_true);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('tmp_vlor_descto',updateable,property_true);
      set_item_property('ses_cta_admnstrcion',updateable,property_true);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
      :GLOBAL.TERMINA_BIEN := 'S';
   Elsif :TMP_tpo_slctud='RE'Then
      set_item_property('ses_tpo_inmble',updateable,property_false);
      set_item_property('ses_dstno_inmble',updateable,property_false);
      set_item_property('ses_nmro_plza',updateable,property_false);
      set_item_property('ses_clse_plza',updateable,property_false); 
      set_item_property('ses_cnon_arrndmnto',updateable,property_false);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('tmp_vlor_descto',updateable,property_false);
      set_item_property('ses_cta_admnstrcion',updateable,property_false);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
      :GLOBAL.TERMINA_BIEN := 'S';
   Elsif :TMP_tpo_slctud='GL' Then
      set_item_property('tmp_vlor_descto',updateable,property_true);
      set_item_property('LIQ_NO',updateable,property_true);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   Elsif :TMP_tpo_slctud IN('MV','IC','GP') Then
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_true);
      set_item_property('TMP_VLR_ESTDIOS',updateable,property_true);
      set_item_property('TMP_VLR_ESTDIOS',NAVIGABLE,property_true);
      --set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   Elsif :TMP_tpo_slctud IN ('CTI') THEN
      set_item_property('ses_tpo_inmble',updateable,property_true);
      set_item_property('dir.dir_cdgo_dpto',ENABLED,property_false);
      set_item_property('dir.dir_cdgo_dpto',updateable,property_false); 
      set_item_property('dir.dir_cdgo_dpto',NAVIGABLE,property_false);
      set_item_property('dir.di_direccion',enabled,property_false);
      set_item_property('dir.di_direccion',navigable,property_false);
      set_item_property('dir.di_divpol_codigo',enabled,property_false);
      set_item_property('dir.di_divpol_codigo',navigable,property_false);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('TMP_VLR_ESTDIOS',updateable,property_false);
      set_item_property('TMP_VLR_ESTDIOS',NAVIGABLE,property_false);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   Elsif :TMP_tpo_slctud IN ('CDT') THEN
      set_item_property('ses_tpo_inmble',updateable,property_false);
      set_item_property('ses_tpo_inmble',navigable,property_false);
      set_item_property('dir.di_tlfno',navigable,property_true);
      set_item_property('dir.di_tlfno',updateable,property_true);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('TMP_VLR_ESTDIOS',updateable,property_false);
      set_item_property('TMP_VLR_ESTDIOS',NAVIGABLE,property_false);
	   -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   else
      set_item_property('ses_tpo_inmble',updateable,property_false);
      set_item_property('ses_dstno_inmble',updateable,property_false);
      set_item_property('ses_nmro_plza',updateable,property_false);
      set_item_property('ses_clse_plza',updateable,property_false); 
      set_item_property('ses_cnon_arrndmnto',updateable,property_false);
      set_item_property('TMP_VLR_ESTDIOS',ENABLED,property_false);
      set_item_property('tmp_vlor_descto',updateable,property_false);
      set_item_property('ses_cta_admnstrcion',updateable,property_false);
    --  set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   End If;
   set_item_property('TMP_TPO_SLCTUD',ENABLED,property_false);
ELSE
   set_item_property('ses_tpo_inmble',updateable,property_false);
   Set_item_property('ses_dstno_inmble',updateable,property_false);
   set_item_property('ses_nmro_plza',updateable,property_false);
   set_item_property('ses_clse_plza',updateable,property_false); 
   set_item_property('ses_cnon_arrndmnto',updateable,property_false);
   set_item_property('tmp_vlr_estdios',enabled,property_false);
   set_item_property('tmp_vlor_descto',updateable,property_false);
   set_item_property('ses_cta_admnstrcion',updateable,property_false);
  -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
END IF;


   If  :TMP_tpo_slctud not in ('AD','RC','RI') Then 
       set_block_property('arr',insert_allowed,property_false);
       set_item_property('ARR_TPO_IDNTFCCION',updateable,property_false);
       set_item_property('ARR_NMRO_IDNTFCCION',updateable,property_false);
      -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
   Else
       IF  :TMP_tpo_slctud = 'RC' THEN
          set_block_property('arr',insert_allowed,property_true);
          set_item_property('ARR_TPO_IDNTFCCION',updateable,property_true);
          set_item_property('ARR_NMRO_IDNTFCCION',updateable,property_true);
          set_item_property('ARR_ESTDO_CMBIO',updateable,property_true);
          set_item_property('ARR_TPO_ARRNDTRIO',updateable,property_true);
          set_item_property('ARR_TPO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_NMRO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_ESTDO_CMBIO',insert_allowed,property_true);
          set_item_property('ARR_TPO_ARRNDTRIO',insert_allowed,property_true); 
        --  set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);   
       ELSIF :TMP_tpo_slctud = 'RI' THEN
          set_block_property('arr',update_allowed,property_true);
          set_item_property('ARR_ESTDO_CMBIO',updateable,property_true);
          set_item_property('ARR_TPO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_NMRO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_TPO_ARRNDTRIO',insert_allowed,property_true);    
          set_item_property('ARR_ESTDO_CMBIO',insert_allowed,property_true);
        --  set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
      ELSIF :TMP_tpo_slctud = 'AV' THEN
          set_item_property('ARR_ESTDO_CMBIO',updateable,property_true);
         -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
       ELSE
          set_block_property('arr',insert_allowed,property_true);
          set_item_property('ARR_TPO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_NMRO_IDNTFCCION',insert_allowed,property_true);
          set_item_property('ARR_ESTDO_CMBIO',insert_allowed,property_true);
          set_item_property('ARR_TPO_ARRNDTRIO',insert_allowed,property_true);    
        --  set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
       END IF; 
    End If;

   If :TMP_tpo_slctud='RI' then
      def_where :='((ARR_TPO_ARRNDTRIO) IN '||'(''I'',''P'',''C''))';
      set_block_property(block_id, DEFAULT_WHERE, def_where);
      set_block_property(block_id,query_allowed,property_true);
     -- set_item_property('SES_PUNTO_ATENCION',insert_allowed,property_true);
    Elsif :TMP_tpo_slctud='RC' Then
       NULL;
    End If;
    set_block_property('arr',update_allowed,property_true);
    set_item_property('ARR.RETEN',update_allowed,property_true);
    set_item_property('ARR.GRAN',update_allowed,property_true);
    
END;
