-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L2485-L2500 | CONSULTAR_DEVUELTO
PROCEDURE CONSULTAR_DEVUELTO IS
ESTADO VARCHAR2(2);
BEGIN
  SELECT DVA_ESTDO
    INTO ESTADO
    FROM DDAS_VGNTES_ARRNDMNTOS
   WHERE DVA_NMRO_SLCTUD = :SNA_NMRO_ITEM
     AND DVA_FCHA_MRA    = :SNA_FCHA_SNSTRO;
  IF   ESTADO = '02' AND :SNA_ESTDO_PGO != '02' 
  THEN MOSTRAR_MENSAJE('El contrato ya ha sido devuelto.','E',TRUE);
  END IF;
  exception
   when others then
     mostrar_mensaje('problemas procedimiento consultar devuelto '||SQLERRM,'e',TRUE);
end;
