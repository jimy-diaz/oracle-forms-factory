-- fuente: ORGSNVDDES_CLEAN.fmt L4014-L4041 | CG$WHEN_NEW_FORM_INSTANCE
/* CG$WHEN_NEW_FORM_INSTANCE */
PROCEDURE CG$WHEN_NEW_FORM_INSTANCE IS
BEGIN
/* CGPR$DEFAULT_CTX_GLOBAL */
/* Create globals for first block context, if they do not already */
/*   exist                                                        */
BEGIN
  copy('N','GLOBAL.CG$DO_AUTO_QUERY');
  default_value('','GLOBAL.CG$TNP_TNP_CDGO');
  default_value('','GLOBAL.CG$TNP_TNP_RAM_CDGO');
END;

/* CGBS$STARTUP_NO_BS */
/* Execute query with current context on startup */
BEGIN
  /* Auto query first block */
  IF :GLOBAL.CG$TNP_TNP_CDGO IS NOT NULL OR
     :GLOBAL.CG$TNP_TNP_RAM_CDGO IS NOT NULL THEN
    :GLOBAL.CG$DO_AUTO_QUERY := 'Y';
    execute_query;
    :GLOBAL.CG$DO_AUTO_QUERY := 'N';
  ELSE
    enter_query;
  END IF;
END;
END;
