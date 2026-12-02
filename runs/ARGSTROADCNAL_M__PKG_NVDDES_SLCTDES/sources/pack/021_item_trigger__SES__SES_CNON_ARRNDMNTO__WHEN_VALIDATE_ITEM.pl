-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2471-L2502 | WHEN-VALIDATE-ITEM (SES.SES_CNON_ARRNDMNTO)
DECLARE
   codigo_analista   varchar2(3);
BEGIN
--	mostrar_mensaje('en validate '||:TMP_TPO_SLCTUD,'i',false);
	
   IF :SES.SES_CNON_ARRNDMNTO BETWEEN 1 AND 20000 THEN
      :SES_CNON_ARRNDMNTO :=NVL(:SES_CNON_ARRNDMNTO,0)*1000;
   ELSIF :SES.SES_CNON_ARRNDMNTO < 1 THEN
      :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON,0); 
   END IF;
   
--mostrar_mensaje('1 '||:global.codigo_unidad,'e',false);
   CODIGO_ANALISTA := ASIGNAR_ANALISTA_UNIDAD(:SES.SES_NMRO,:global.codigo_unidad,:ses_cnon_arrndmnto,
                     :PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA);

   if :ses.ses_cdgo_anlsta  <> codigo_analista  then
      :ses.ses_cdgo_anlsta  := codigo_analista; 
   end if;
--mostrar_mensaje('2','e',false);
/*   IF (NVL(:SES.SES_CNON_ARRNDMNTO,0) - NVL(:TMP_VLR_CNON,0)) < 101 THEN
      :SES.SES_CNON_ARRNDMNTO := NVL(:TMP_VLR_CNON,0); 
   END IF;*/
   --mostrar_mensaje('3','e',false);
   CALCULAR_ESTUDIOS('S');
   
--   mostrar_mensaje('4','e',false);
   SUMATOTAL;
--   mostrar_mensaje('5','e',false);
END;
