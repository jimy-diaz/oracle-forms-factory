-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1991-L2001 | WHEN-LIST-CHANGED (SES.TMP_TPO_SLCTUD)
if :TMP_tpo_slctud = 'RE' THEN
   :GLOBAL.TERMINA_BIEN := 'S';
ELSIF  :TMP_tpo_slctud = 'TS' THEN
   :GLOBAL.TERMINA_BIEN := 'S';
ELSIF :TMP_tpo_slctud = 'AC' THEN
   :GLOBAL.TERMINA_BIEN := 'S';
END IF;

--mostrar_mensaje(:tmp_tpo_slctud,'e',false);
ACTIVAR_CONTROLES('N');
