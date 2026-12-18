-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L487-L496 | PRE-DELETE (SNA)
BEGIN
   DELETE FROM CNTRTOS_DVLVER
   WHERE CND_NMRO_SNSTRO = :SNA.SNA_NMRO_SNSTRO
     and CND_RAM_CDGO = :SNA.SNA_RAM_CDGO;
 exception
    when others then
            MOSTRAR_MENSAJE('Error borrando contratos devolver'||SQLERRM,'E',false);
END;
