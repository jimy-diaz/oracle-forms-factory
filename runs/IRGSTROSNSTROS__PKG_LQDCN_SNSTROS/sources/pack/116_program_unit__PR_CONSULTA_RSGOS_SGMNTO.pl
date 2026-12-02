-- fuente: IRGSTROSNSTROS_CLEAN.fmt L15268-L15288 | PR_CONSULTA_RSGOS_SGMNTO
PROCEDURE PR_CONSULTA_RSGOS_SGMNTO IS
l_existe NUMBER;

BEGIN
  
  SELECT 1
  INTO   l_existe
  FROM   RSGOS_SGMNTO rsm
  WHERE  rsm.rsg_slctd = :DVA.DVA_NMRO_SLCTUD
  AND    ROWNUM = 1;
  
  
  IF l_existe = 1 THEN
    MOSTRAR_MENSAJE('La solicitud ha tenido cambios en los arrendatarios en el módulo de operación. Verifique', 'I',FALSE);
  END IF;
  
EXCEPTION  
  WHEN NO_DATA_FOUND THEN
    NULL;
END PR_CONSULTA_RSGOS_SGMNTO;
