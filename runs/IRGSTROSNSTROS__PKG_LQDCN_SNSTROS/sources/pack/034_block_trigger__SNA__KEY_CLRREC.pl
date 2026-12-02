-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4038-L4108 | KEY-CLRREC (SNA)
/* CGSD$SAVE_SCREEN_VALS */
/* Save current value of item being summarized, plus its ROWID */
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
  IF :SYSTEM.RECORD_STATUS = 'INSERT' THEN
    :DVA.SVE_ROWID_SNA := NULL;
  ELSE
    :DVA.SVE_ROWID_SNA := :SNA.ROWID;
  END IF;
  :DVA.SVE_SNA_VLOR_AVSDO := :SNA.SNA_VLOR_AVSDO;
  :DVA.SVE_SNA_VLOR_CNSTTDO := :SNA.SNA_VLOR_CNSTTDO;
END;

/* CGGN$KEY_CLRREC */
/* Perform the key's standard functionality */
BEGIN
  clear_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGSD$RECALC_SUM */
/* This adjusts the summary item by taking away the old value of the  */
/* item being summarized.  If the row that was cleared existed on the */
/* database, we must also add back in the current database value, so  */
/* that the summary reflects all database rows, not just the display. */
BEGIN
  IF :DVA.SVE_ROWID_SNA IS NULL THEN
    :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
      nvl(:DVA.SVE_SNA_VLOR_AVSDO,0);
    :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
      nvl(:DVA.SVE_SNA_VLOR_CNSTTDO,0);
  ELSE
    DECLARE
      CURSOR C IS
        SELECT  nvl(:DVA.SUM_SNA_VLOR_AVSDO,0)
              + nvl(SNA_VLOR_AVSDO,0)
               ,nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0)
              + nvl(SNA_VLOR_CNSTTDO,0)
        FROM    AVSOS_SNSTROS
        WHERE   ROWID = :DVA.SVE_ROWID_SNA;
    BEGIN
      OPEN C;
      FETCH C
      INTO    :DVA.SUM_SNA_VLOR_AVSDO
             ,:DVA.SUM_SNA_VLOR_CNSTTDO;
      IF C%NOTFOUND THEN
        message('Cleared row no longer exists; requery to display
current rows');
      END IF;
      CLOSE C;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
