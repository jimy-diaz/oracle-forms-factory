-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1472-L1489 | PRE-DELETE (SES)
--
-- Begin default relation program section
--
BEGIN
  --
  -- Begin ARR detail program section
  --
   DELETE FROM ARRNDTRIOS
   WHERE ARR_SES_NMRO = :SES.SES_NMRO;
  --
  -- End ARR detail program section
  --
END;
--
-- End default relation program section
--
