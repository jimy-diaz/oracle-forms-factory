-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3892-L3908 | PRE-DELETE (SNA)
/* CGRI$CASCADE_DELETE */
/* This performs referential integrity checks/updates prior to the  */
/* deletion of a row.  It first performs any block deletion checks, */
/* and then any database updates required due to the delete.        */
BEGIN
  BEGIN
    CGRI$CHK_AVSOS_SNSTROS(
      FALSE                   /* IN : Check FKs validated in BOTH (cli */
     ,:SNA.SNA_NMRO_SNSTRO    /* IN : Item value                       */
     ,:SNA.SNA_RAM_CDGO   );  /* IN : Item value                       */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
