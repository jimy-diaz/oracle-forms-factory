-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1837-L1900 | ON-CHECK-DELETE-MASTER (SES)
--
-- Begin default relation declare section
--
DECLARE
  Dummy_Define CHAR(1);
  --
  -- Begin DIR detail declare section
  --
  CURSOR DIR_cur IS      
    SELECT 1 FROM DIRECCIONES D     
    WHERE D.DI_SOLICITUD = :SES.SES_NMRO;
  --
  -- End DIR detail declare section
  --
  --
  -- Begin HIST_LIM_COB_INDEM detail declare section
  --
  CURSOR HIST_LIM_COB_INDEM_cur IS      
    SELECT 1 FROM HIST_LIMITES_COB_INDEM H     
    WHERE H.HST_SOLICITUD = :SES.SES_NMRO;
  --
  -- End HIST_LIM_COB_INDEM detail declare section
  --
--
-- End default relation declare section
--
--
-- Begin default relation program section
--
BEGIN
  --
  -- Begin DIR detail program section
  --
  OPEN DIR_cur;     
  FETCH DIR_cur INTO Dummy_Define;     
  IF ( DIR_cur%found ) THEN     
    Message('Cannot delete master record when matching detail records exist.');     
    CLOSE DIR_cur;     
    RAISE Form_Trigger_Failure;     
  END IF;
  CLOSE DIR_cur;
  --
  -- End DIR detail program section
  --
  --
  -- Begin HIST_LIM_COB_INDEM detail program section
  --
  OPEN HIST_LIM_COB_INDEM_cur;     
  FETCH HIST_LIM_COB_INDEM_cur INTO Dummy_Define;     
  IF ( HIST_LIM_COB_INDEM_cur%found ) THEN     
    Message('Cannot delete master record when matching detail records exist.');     
    CLOSE HIST_LIM_COB_INDEM_cur;     
    RAISE Form_Trigger_Failure;     
  END IF;
  CLOSE HIST_LIM_COB_INDEM_cur;
  --
  -- End HIST_LIM_COB_INDEM detail program section
  --
END;
--
-- End default relation program section
--
