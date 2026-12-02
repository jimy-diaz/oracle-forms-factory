-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4652-L4664 | WHEN-VALIDATE-ITEM (SNA.SNA_CAUSA_SNSTRO)
/* CGFK$VALDIDATE_FK_OVF */
/* Check that foreign key value exists in referenced table */
BEGIN
  CGFK$CHK_SNA_SNA_CAS_FK(
    TRUE);  /* IN : Is the trigger item level?                       */
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('Esta Causa no Existe para el Ramo','I',FALSE);
  WHEN OTHERS THEN
    CGTE$OTHER_EXCEPTIONS;
END;
