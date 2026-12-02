-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4112-L4168 | KEY-DELREC (SNA)
/* CGRI$CHECK_ON_DELETE */
/* This checks that the user is allowed to delete the current row, */
/* prior to removing it,  according to any referential integrity   */
/* rules held in the database design.                              */
BEGIN
  BEGIN
    CGRI$CHK_AVSOS_SNSTROS(
      TRUE                    /* IN : Check FKs validated in BOTH (cli */
     ,:SNA.SNA_NMRO_SNSTRO    /* IN : Item value                       */
     ,:SNA.SNA_RAM_CDGO   );  /* IN : Item value                       */
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGSD$SAVE_SRC_ON_DELREC */
/* Initially this moves to the first enterable item in the block in  */
/* order to fire the POST-Item trigger on the item being summarized, */
/* if the cursor is currently on that item.  Then it saves the       */
/* current value of that item for use in recalculating the total.    */
BEGIN
  /* Ensure that WHEN-VALIDATE-ITEM trigger fires on items being
     summarized */
  go_item('SNA.SNA_NMRO_SNSTRO');
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  :DVA.SVE_SNA_VLOR_AVSDO := :SNA.SNA_VLOR_AVSDO;
  :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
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

/* CGSD$ADJ_SUM_ON_DELREC */
/* Recalculate total item by taking away value in row just deleted */
BEGIN
  :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
    nvl(:DVA.SVE_SNA_VLOR_AVSDO,0);
  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
    nvl(:DVA.SVE_SNA_VLOR_CNSTTDO,0);
END;
