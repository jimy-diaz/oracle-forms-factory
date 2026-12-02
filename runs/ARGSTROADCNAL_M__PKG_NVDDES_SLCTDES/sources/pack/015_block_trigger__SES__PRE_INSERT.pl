-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1928-L1936 | PRE-INSERT (SES)
/* Req. 17094 */
-- INICIO
BEGIN
  IF :ses.ses_uar IS NULL THEN
    :ses.ses_uar := 'N';
  END IF;
END;
-- FIN
