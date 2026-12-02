-- fuente: ORGSNVDDES_CLEAN.fmt L13666-L13688 | REINGRESO_MENOR_DOCE_MESES
FUNCTION Reingreso_Menor_Doce_Meses (amparo varchar2) RETURN Number IS

  Fecha_Retiro    Date;
  Dias            Number;
BEGIN
  
  Select  Max(Rrn.Ren_Fcha_Mdfccion)
    Into  Fecha_Retiro
    From  Rsgos_Rcbos_Nvdad Rrn
   Where  Rrn.Ren_Cdgo_Ampro  = amparo
     And  Rrn.Ren_Nmro_Item   = :Slc.Solicitud     
     And  Rrn.Ren_Tpo_Nvdad   = '02'; -- Retiro   
    
    
  Dias := Sysdate - Fecha_Retiro;
  
  If Dias < 365
  	 Then Return (1);
     Else Return (0);
  End If;  	  
  
END;
