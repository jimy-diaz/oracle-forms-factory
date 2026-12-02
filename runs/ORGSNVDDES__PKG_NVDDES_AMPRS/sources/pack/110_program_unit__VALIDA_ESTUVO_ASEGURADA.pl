-- fuente: ORGSNVDDES_CLEAN.fmt L13936-L13959 | VALIDA_ESTUVO_ASEGURADA
FUNCTION VALIDA_ESTUVO_ASEGURADA RETURN number IS

existe number;

BEGIN
	
		select count(*)
		into existe
		from Rsgos_Rcbos_Nvdad
		where REN_NMRO_ITEM = :Slc.Solicitud 
		and REN_TPO_NVDAD = '02' -- retiro
		and REN_CDGO_AMPRO = '13'; -- amparo CP
	
	If existe > 0
  	 Then Return (1);
     Else Return (0);
     End If;
     
	exception when others then
		
   Mostrar_Mensaje ('Error en funcion VALIDA_ESTUVO_ASEGURADA, por favor validar','E',TRUE);
  
END;
