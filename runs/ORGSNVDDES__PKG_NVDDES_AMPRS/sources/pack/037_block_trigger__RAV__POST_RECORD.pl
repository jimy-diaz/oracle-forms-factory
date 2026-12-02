-- fuente: ORGSNVDDES_CLEAN.fmt L1499-L1508 | POST-RECORD (RAV)
IF :RAV.RVL_CNCPTO_VLOR = '03' THEN
  :GLOBAL.VALOR_RYR := :RAV.NUEVO_VALOR;
END IF;
IF :rav.rvl_cncpto_vlor = '01' THEN
	 :global.fecha_canon := to_char(:RAV.FECHA_NVDAD,'yyyymmdd');
END IF;
