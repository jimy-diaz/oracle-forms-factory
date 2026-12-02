-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1544-L1611 | WHEN9NEW9BLOCK9INSTANCE (SES)
 IF :TMP_tpo_slctud NOT IN ('MV','IC','GP') THEN
    set_item_property('SES_VLR_ESTDIO',NAVIGABLE,property_FALSE);
    set_item_property('SES_VLR_ESTDIO',ENABLED,property_FALSE);
    set_item_property('SES_VLR_ESTDIO',updateable,property_true);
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
    ----set_item_property('ses_vlr_estdio',updateable,property_true);
    set_item_property('ses_vlor_descto',updateable,property_true);
    set_item_property('ses_cta_admnstrcion',updateable,property_true);
    :GLOBAL.TERMINA_BIEN := 'S';
 Elsif :TMP_tpo_slctud='TS'Then
    set_item_property('ses_tpo_inmble',updateable,property_false);
    set_item_property('ses_dstno_inmble',updateable,property_false);
    set_item_property('ses_nmro_plza',updateable,property_true); 
    set_item_property('ses_clse_plza',updateable,property_false); 
    set_item_property('ses_cnon_arrndmnto',updateable,property_true);
    ----set_item_property('ses_vlr_estdio',updateable,property_true);
    set_item_property('ses_vlor_descto',updateable,property_true);
    set_item_property('ses_cta_admnstrcion',updateable,property_true);
    :GLOBAL.TERMINA_BIEN := 'S';
 Elsif :TMP_tpo_slctud='RE'Then
    set_item_property('ses_tpo_inmble',updateable,property_false);
    set_item_property('ses_dstno_inmble',updateable,property_false);
    set_item_property('ses_nmro_plza',updateable,property_false);
    set_item_property('ses_clse_plza',updateable,property_false); 
    set_item_property('ses_cnon_arrndmnto',updateable,property_false);
    ----set_item_property('ses_vlr_estdio',updateable,property_false);
    set_item_property('ses_vlor_descto',updateable,property_false);
    set_item_property('ses_cta_admnstrcion',updateable,property_false);
    :GLOBAL.TERMINA_BIEN := 'S';
 Elsif :TMP_tpo_slctud='GL' Then

    set_item_property('ses_vlor_descto',updateable,property_true);
    set_item_property('LIQ_NO',updateable,property_true);

 Elsif :TMP_tpo_slctud IN('MV','IC','GP') Then
    set_item_property('SES_VLR_ESTDIO',ENABLED,property_true);
    set_item_property('SES_VLR_ESTDIO',updateable,property_true);
    set_item_property('SES_VLR_ESTDIO',NAVIGABLE,property_true);

 else
    set_item_property('ses_tpo_inmble',updateable,property_false);
    set_item_property('ses_dstno_inmble',updateable,property_false);
    set_item_property('ses_nmro_plza',updateable,property_false);
    set_item_property('ses_clse_plza',updateable,property_false); 
    set_item_property('ses_cnon_arrndmnto',updateable,property_false);
    ----set_item_property('ses_vlr_estdio',updateable,property_false);
    set_item_property('ses_vlor_descto',updateable,property_false);
    set_item_property('ses_cta_admnstrcion',updateable,property_false);
 End If;

IF :SES_NMRO IS NULL THEN
   enter_query;
END IF; 
