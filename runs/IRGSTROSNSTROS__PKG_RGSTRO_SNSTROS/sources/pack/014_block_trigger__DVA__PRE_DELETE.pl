-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2154-L2170 | PRE-DELETE (DVA)
/* CGRI$CASCADE_DELETE */
/* This performs referential integrity checks/updates prior to the  */
/* deletion of a row.  It first performs any block deletion checks, */
/* and then any database updates required due to the delete.        */
BEGIN
  BEGIN
    CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(
      FALSE                   /* IN : Check FKs validated in BOTH (cli */
     ,:DVA.DVA_NMRO_SLCTUD    /* IN : Item value                       */
     ,:DVA.DVA_FCHA_MRA   );  /* IN : Item value                       */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
