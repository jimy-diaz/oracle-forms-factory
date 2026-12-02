-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L7412-L7448 | DAR_RESULTADO_PROVISIONAL
PROCEDURE DAR_RESULTADO_PROVISIONAL(Fecha Date) IS
BEGIN
	
	--mostrar_mensaje('en dar resultado provisional ' ||:GLOBAL.TERMINA_BIEN ,'i',false);
  GO_BLOCK('ARR');
  GO_RECORD('1');
  LOOP
  IF :ARR_TPO_ARRNDTRIO IS NULL THEN
    :GLOBAL.TERMINA_BIEN := 'N';
    EXIT;
  ELSE
   BEGIN
     
        Insert into Rsltdos_Arrndtrios(rea_nmro_slctud,rea_fcha_rsltdo,rea_tpo_estdio,rea_tpo_rsltdo,
                                   rea_fcha_entrga,rea_cdgo_anlsta,rea_usrio,rea_fcha_actlzcion,rea_punto_atencion)
        Values(:ARR_NMRO_SLCTUD,Fecha,:TMP_TPO_SLCTUD,'P',sysdate,:ses_cdgo_anlsta,:parameter.p_codigo_usuario,sysdate,
               :rea_punto_atencion);
   EXCEPTION WHEN OTHERS THEN
      MOSTRAR_MENSAJE(SQLERRM || 'ERROR INSERTANDO','E',FALSE);
   END;
      IF SQL%NOTFOUND THEN
         MOSTRAR_MENSAJE('La Solicitud no se Asigno para Reestudio, Intente de Nuevo','E',FALSE);
         EXIT_FORM(NO_COMMIT);
      END IF;
   
     IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
       EXIT;
     ELSE
       NEXT_RECORD;
     END IF;
   END IF;
  END LOOP;
  IF :GLOBAL.TERMINA_BIEN = 'S' THEN
    MOSTRAR_MENSAJE('La Solicitud fue Enviada a Reestudio','I',FALSE);
  END IF; 
END;
