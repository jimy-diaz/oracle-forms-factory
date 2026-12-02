-- fuente: IRGSTROSNSTROS_CLEAN.fmt L3995-L4034 | KEY-DUPREC (SNA)
/* CGSD$SAVE_SCREEN_VALS_DR */
/* Save current value of item being summarized, prior to overwriting */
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

/* CGGN$KEY_DUPREC */
/* Perform the key's standard functionality */
BEGIN
  duplicate_record;
  BEGIN
    CG$CHK_PACKAGE_FAILURE;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;

/* CGSD$RECALC_SUM_DR */
/* After the duplicate record, we must adjust the summary, by taking */
/* away the old value, and adding in the new value (i.e. the value   */
/* from the row just copied).                                        */
BEGIN
  :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
    nvl(:DVA.SVE_SNA_VLOR_AVSDO,0);
  :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
    nvl(:DVA.SVE_SNA_VLOR_CNSTTDO,0);
END;
