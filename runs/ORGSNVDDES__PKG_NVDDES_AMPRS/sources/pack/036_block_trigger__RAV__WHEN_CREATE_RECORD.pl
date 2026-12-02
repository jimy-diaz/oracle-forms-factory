-- fuente: ORGSNVDDES_CLEAN.fmt L1491-L1495 | WHEN-CREATE-RECORD (RAV)
If  :FECHA_NVDAD Is Null
	 Then :FECHA_NVDAD := :global.fecha;
End If;
