-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L2651-L2660 | WHEN-VALIDATE-ITEM (SES.TIPO)
-- se borra por facturación electrónica, se
-- debe facturar por el valor pagado. SPPC. 22/11/2020.
/*IF :TIPO IN('MPV','VPM') AND :SES.TMP_VLOR_DESCTO > 100  THEN
   MOSTRAR_MENSAJE('El concepto no puede ser cambiado a "Descuento" o Borre el descuento y entonces cambie el concepto y actualize el descueto despues','I',TRUE);
ELSIF :TIPO = 'DES' AND :SES.TMP_VLOR_DESCTO BETWEEN 1 AND 100 THEN
   MOSTRAR_MENSAJE('El concepto no puede ser cambiado a otro o Borre el descuento y entonces cambie el concepto y actualize el descueto despues','I',TRUE);
END IF;*/
SUMATOTAL;
