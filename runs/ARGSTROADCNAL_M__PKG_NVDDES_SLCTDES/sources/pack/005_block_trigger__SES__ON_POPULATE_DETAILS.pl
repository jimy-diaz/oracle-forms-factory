-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1411-L1468 | ON-POPULATE-DETAILS (SES)
--
-- Begin default relation declare section
--
DECLARE
  recstat     VARCHAR2(20) := :System.record_status;   
  startitm    VARCHAR2(61) := :System.cursor_item;   
  rel_id      Relation;
--
-- End default relation declare section
--
--
-- Begin default relation program section
--
BEGIN
  IF ( recstat = 'NEW' or recstat = 'INSERT' ) THEN   
    RETURN;
  END IF;
  --
  -- Begin ARR detail program section
  --
  IF ( (:SES.SES_NMRO is not null) ) THEN   
    rel_id := Find_Relation('SES.REL_ARR');   
    Query_Master_Details(rel_id, 'ARR');   
  END IF;
  --
  -- End ARR detail program section
  --
  --
  -- Begin DIR detail program section
  --
  IF ( (:SES.SES_NMRO is not null) ) THEN   
    rel_id := Find_Relation('SES.SES_DIR');   
    Query_Master_Details(rel_id, 'DIR');   
  END IF;
  --
  -- End DIR detail program section
  --
  --
  -- Begin HIST_LIM_COB_INDEM detail program section
  --
  IF ( (:SES.SES_NMRO is not null) ) THEN   
    rel_id := Find_Relation('SES.SES_HIST_LIM_COB_INDEM');   
    Query_Master_Details(rel_id, 'HIST_LIM_COB_INDEM');   
  END IF;
  --
  -- End HIST_LIM_COB_INDEM detail program section
  --

  IF ( :System.cursor_item <> startitm ) THEN     
     Go_Item(startitm);     
     Check_Package_Failure;     
  END IF;
END;
--
-- End default relation program section
--
