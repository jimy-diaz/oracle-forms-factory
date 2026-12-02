-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1904-L1924 | PRE-BLOCK (SES)
/* Req. 17094 */
-- INICIO
DECLARE
vl_rolusr NUMBER;
BEGIN
	BEGIN
    SELECT count(1)
      INTO vl_rolusr
      FROM roles_usrios
     WHERE rus_cdgo_usrio = :parameter.p_codigo_usuario
       AND rus_cdgo_rol = '5';
	EXCEPTION
		WHEN NO_DATA_FOUND THEN
			vl_rolusr := 0;
	END;
  IF vl_rolusr = 0 THEN
    SET_ITEM_PROPERTY('ses.ses_uar',UPDATE_ALLOWED,PROPERTY_FALSE);
  END IF;
END;
-- FIN
