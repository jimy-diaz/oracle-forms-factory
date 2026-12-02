-- fuente: ORGSNVDDES_CLEAN.fmt L1979-L1985 | WHEN-BUTTON-PRESSED (DIR.L_CIUDAD)
declare
  dummy boolean;
begin
	:DSP_CIU_NMBRE := ' ';
  dummy := show_lov('L_CIUDAD');
end;
