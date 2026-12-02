-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2122-L2150 | KEY-DELREC (DVA)
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(
      TRUE                    /* IN : Check FKs validated in BOTH (cli */
     ,:DVA.DVA_NMRO_SLCTUD    /* IN : Item value                       */
     ,:DVA.DVA_FCHA_MRA   );  /* IN : Item value                       */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGGN$KEY_DELREC */
/* Perform the key's standard functionality */
BEGIN
  delete_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
