-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L7583-L7589 | CHECK_PACKAGE_FAILURE
Procedure Check_Package_Failure IS
BEGIN
  IF NOT ( Form_Success ) THEN
    RAISE Form_Trigger_Failure;
  END IF;
END;
