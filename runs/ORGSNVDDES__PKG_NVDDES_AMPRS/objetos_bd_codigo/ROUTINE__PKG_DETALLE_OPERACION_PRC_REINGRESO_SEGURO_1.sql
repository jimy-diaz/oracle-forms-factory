-- Packages/PKG_DETALLE_OPERACION.pkb, líneas 1426-1723
  1426|   PROCEDURE PRC_REINGRESO_SEGURO(P_AMPARO            IN AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE,
  1427|                                  P_SOLICITUD         IN SLCTDES_ESTDIOS.SES_NMRO%TYPE,
  1428|                                  P_POLIZA            IN PLZAS.POL_NMRO_PLZA%TYPE,
  1429|                                  P_CLASE             IN PLZAS.POL_CDGO_CLSE%TYPE,
  1430|                                  P_RAMO              IN PLZAS.POL_RAM_CDGO%TYPE,
  1431|                                  P_COMPANIA          IN PLZAS.POL_SUC_CIA_CDGO%TYPE,
  1432|                                  P_SUCURSAL          IN PLZAS.POL_SUC_CDGO%TYPE,
  1433|                                  P_DESTINO           IN SLCTDES_ESTDIOS.SES_DSTNO_INMBLE%TYPE,
  1434|                                  P_CIUDAD            IN DIRECCIONES.DI_DIVPOL_CODIGO%TYPE,
  1435|                                  P_NOVEDAD_REINGRESO IN VARCHAR2,
  1436|                                  P_MODULO            IN MODULOS.MDL_CDGO%TYPE,
  1437|                                  P_USUARIO           IN USRIOS.USR_CDGO_USRIO%TYPE,
  1438|                                  P_PERIODO           IN VARCHAR2) IS
  1439| 
  1440|     CURSOR C_AMPAROS(AMPARO_REING VARCHAR2) IS
  1441|       SELECT A.APR_CDGO_AMPRO, A.APR_TPO_AMPRO
  1442|         FROM AMPROS_PRDCTO A
  1443|        WHERE A.APR_RAM_CDGO = P_RAMO
  1444|          AND A.APR_CDGO_AMPRO LIKE AMPARO_REING
  1445|        ORDER BY 1;
  1446| 
  1447|     CURSOR VALORES_ANTERIORES(AMPARO_CURSOR VARCHAR2) IS
  1448|       SELECT RAV_CNCPTO_VLOR, RAV_VLOR
  1449|         FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
  1450|        WHERE RAV_CDGO_AMPRO = AMPARO_CURSOR
  1451|          AND RAV_CDGO_AMPRO NOT IN ('02', '03')
  1452|          AND RAV_NMRO_ITEM = P_SOLICITUD
  1453|          AND RAV_NMRO_PLZA = P_POLIZA
  1454|          AND RAV_CLSE_PLZA = P_CLASE
  1455|          AND RAV_RAM_CDGO = P_RAMO
  1456|          AND VPR_RAM_CDGO = P_RAMO
  1457|          AND RAV_CNCPTO_VLOR = VPR_CDGO
  1458|          AND trunc(RAV_FCHA_MDFCCION) =
  1459|              (SELECT trunc(MAX(RAV_FCHA_MDFCCION))
  1460|                 FROM RSGOS_RCBOS_AVLOR
  1461|                WHERE RAV_CDGO_AMPRO = AMPARO_CURSOR
  1462|                  AND RAV_CDGO_AMPRO NOT IN ('02', '03')
  1463|                  AND RAV_NMRO_ITEM = P_SOLICITUD
  1464|                  AND RAV_NMRO_PLZA = P_POLIZA
  1465|                  AND RAV_CLSE_PLZA = P_CLASE
  1466|                  AND RAV_RAM_CDGO = P_RAMO);
  1467| 
  1468|     RECHAZO         VARCHAR2(3);
  1469|     DESCRIPCION     VARCHAR2(1000);
  1470|     MENSAJE         VARCHAR2(2000) := NULL;
  1471|     CERTIFICADO     NUMBER(10);
  1472|     ENTRO           NUMBER;
  1473|     TIPO            VARCHAR2(1);
  1474|     TASA            NUMBER(5, 2);
  1475|     TIPO_TASA       VARCHAR2(1);
  1476|     VALOR_ASEGURADO NUMBER(18, 2);
  1477|     INCLUYE_IVA     VARCHAR2(1);
  1478|     CUOTAS          NUMBER(4);
  1479|     PORC_DESCUENTO  NUMBER(5, 2);
  1480|     V_MENSAJE_INF   VARCHAR2(500);
  1481|     V_ASEGURADO     NUMBER;
  1482|     R_AMP           C_AMPAROS%ROWTYPE;
  1483|     V_FECHA_NOVEDAD DATE;
  1484|     CONCEPTO        RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR%TYPE;
  1485|     VALOR           NUMBER;
  1486|     AMPARO_REING    VARCHAR2(10);
  1487| 
  1488|   BEGIN
  1489| 
  1490|     V_FECHA_NOVEDAD := FUN_TRAER_FECHA(P_POLIZA,
  1491|                                        P_RAMO,
  1492|                                        P_CLASE,
  1493|                                        P_NOVEDAD_REINGRESO,
  1494|                                        MENSAJE);
  1495|     IF MENSAJE IS NOT NULL THEN
  1496|       RAISE_APPLICATION_ERROR(-20501, MENSAJE);
  1497|     END IF;
  1498| 
  1499|     IF P_AMPARO = '01' THEN
  1500|       AMPARO_REING := '%';
  1501|     ELSE
  1502|       AMPARO_REING := P_AMPARO;
  1503|     END IF;
  1504| 
  1505|     open C_AMPAROS(AMPARO_REING);
  1506| 
  1507|     LOOP
  1508|       fetch C_AMPAROS
  1509|         into R_AMP;
  1510|       exit when C_AMPAROS%notfound;
  1511| 
  1512|       OPEN VALORES_ANTERIORES(R_AMP.APR_CDGO_AMPRO);
  1513|       ENTRO := 0;
  1514|       LOOP
  1515|         FETCH VALORES_ANTERIORES
  1516|           INTO CONCEPTO, VALOR;
  1517|         IF VALORES_ANTERIORES%NOTFOUND THEN
  1518|           EXIT;
  1519|         ELSE
  1520|           /* TRAE LA TASA Y EL TIPO DE TASA DEL RIESGO RETIRADO */
  1521|           PRC_BUSCAR_TASA_REINGRESO(R_AMP.APR_CDGO_AMPRO,
  1522|                                     P_RAMO,
  1523|                                     P_CLASE,
  1524|                                     P_SUCURSAL,
  1525|                                     P_COMPANIA,
  1526|                                     P_POLIZA,
  1527|                                     P_SOLICITUD,
  1528|                                     TASA,
  1529|                                     TIPO_TASA,
  1530|                                     PORC_DESCUENTO,
  1531|                                     VALOR_ASEGURADO,
  1532|                                     CUOTAS,
  1533|                                     INCLUYE_IVA,
  1534|                                     MENSAJE);
  1535| 
  1536|           IF MENSAJE IS NOT NULL THEN
  1537|             RAISE_APPLICATION_ERROR(-20501, MENSAJE);
  1538|           END IF;
  1539| 
  1540|           --IF CONCEPTO <> '02' THEN   MANTIS 14280 13/03/2013. FALLA CUANDO LOS AMPAROS TIENEN MAS DE UN CONCEPTO NO SOLO BASICO.
  1541|           IF ENTRO = 0 THEN
  1542|             --PRC_VALIDAR_SEGURO(P_SOLICITUD, CONCEPTO);  MANTIS 14280 DAP-SPP 13/03/2013 SE COMPARA EL AMPARO NO EL CONCEPTO.
  1543|             PRC_VALIDAR_SEGURO(P_SOLICITUD, R_AMP.APR_CDGO_AMPRO);
  1544|           END IF;
  1545| 
  1546|           IF ENTRO = 0 THEN
  1547|             PKG_OPERACION.PRC_VALIDA_MANUAL('N',
  1548|                                             P_NOVEDAD_REINGRESO,
  1549|                                             P_SOLICITUD,
  1550|                                             P_POLIZA,
  1551|                                             P_CLASE,
  1552|                                             P_RAMO,
  1553|                                             R_AMP.APR_CDGO_AMPRO,
  1554|                                             V_FECHA_NOVEDAD,
  1555|                                             CERTIFICADO,
  1556|                                             CONCEPTO,
  1557|                                             VALOR,
  1558|                                             P_COMPANIA,
  1559|                                             P_SUCURSAL,
  1560|                                             R_AMP.APR_TPO_AMPRO,
  1561|                                             RECHAZO,
  1562|                                             MENSAJE,
  1563|                                             P_MODULO,
  1564|                                             P_USUARIO,
  1565|                                             V_MENSAJE_INF,
  1566|                                             V_ASEGURADO,
  1567|                                             'N',
  1568|                                             P_DESTINO,
  1569|                                             P_CIUDAD,
  1570|                                             'S',
  1571|                                             NULL,null);
  1572|           END IF;
  1573| 
  1574|           IF RECHAZO IS NOT NULL THEN
  1575|             BEGIN
  1576|               SELECT RCN_TPO_CDGO, RCN_DSCRPCION
  1577|                 INTO TIPO, DESCRIPCION
  1578|                 FROM RCHZOS_NVDDES
  1579|                WHERE RCN_CDGO = RECHAZO
  1580|                  AND RCN_RAM_CDGO = P_RAMO;
  1581|             EXCEPTION
  1582|               WHEN NO_DATA_FOUND THEN
  1583|                 RAISE_APPLICATION_ERROR(-20503,
  1584|                                         'El c�digo arrojado como error no existe. Consulte al administrador del sistema.');
  1585|             END;
  1586| 
  1587|             IF TIPO = 'E' THEN
  1588|               RAISE_APPLICATION_ERROR(-20504,
  1589|                                       'No se puede realizar el reingreso al seguro. ' ||
  1590|                                       DESCRIPCION);
  1591|               MENSAJE := 'ERROR';
  1592|             END IF;
  1593| 
  1594|           END IF;
  1595| 
  1596|           PKG_OPERACION.PRC_NOVEDADES(P_SOLICITUD,
  1597|                                       P_POLIZA,
  1598|                                       P_CLASE,
  1599|                                       P_RAMO,
  1600|                                       P_SUCURSAL,
  1601|                                       P_COMPANIA,
  1602|                                       V_FECHA_NOVEDAD,
  1603|                                       R_AMP.APR_CDGO_AMPRO,
  1604|                                       CONCEPTO,
  1605|                                       0,
  1606|                                       CERTIFICADO,
  1607|                                       VALOR,
  1608|                                       --P_NOVEDAD_INGRESO,
  1609|                                       P_NOVEDAD_REINGRESO,
  1610|                                       ENTRO,
  1611|                                       P_MODULO,
  1612|                                       MENSAJE,
  1613|                                       P_USUARIO,
  1614|                                       'NO',
  1615|                                       'SI',
  1616|                                       P_PERIODO,
  1617|                                       TIPO_TASA,
  1618|                                       TASA,
  1619|                                       'N');
  1620|           IF MENSAJE IS NOT NULL THEN
  1621|             RAISE_APPLICATION_ERROR(-20501, MENSAJE);
  1622|             EXIT;
  1623|           END IF;
  1624| 
  1625|           PRC_COPIAR_NOVEDADES(P_SOLICITUD,
  1626|                                P_POLIZA,
  1627|                                P_CLASE,
  1628|                                P_RAMO,
  1629|                                R_AMP.APR_CDGO_AMPRO,
  1630|                                CERTIFICADO,
  1631|                                MENSAJE);
  1632| 
  1633|           IF MENSAJE IS NOT NULL THEN
  1634|             RAISE_APPLICATION_ERROR(-20501, MENSAJE);
  1635|             EXIT;
  1636|           END IF;
  1637| 
  1638|           IF ENTRO = 0 THEN
  1639|             insertar_auditoria('RSGOS_VGNTES_NVDDES',
  1640|                                to_char(sysdate),
  1641|                                R_AMP.APR_CDGO_AMPRO,
  1642|                                P_RAMO,
  1643|                                TO_CHAR(P_SOLICITUD),
  1644|                                TO_CHAR(P_POLIZA),
  1645|                                P_NOVEDAD_REINGRESO,
  1646|                                NULL,
  1647|                                NULL,
  1648|                                NULL,
  1649|                                NULL,
  1650|                                'RIVN_VLOR_DFRNCIA',
  1651|                                TO_CHAR(0),
  1652|                                TO_CHAR(VALOR),
  1653|                                P_MODULO,
  1654|                                P_USUARIO,
  1655|                                SYSDATE,
  1656|                                'Reingreso al seguro',
  1657|                                MENSAJE);
  1658|           END IF;
  1659|           ENTRO   := 1;
  1660|           RECHAZO := NULL;
  1661|         END IF;
  1662|       END LOOP;
  1663|       CLOSE VALORES_ANTERIORES;
  1664| 
  1665|       IF R_AMP.APR_CDGO_AMPRO = '01' THEN
  1666|         PRC_REINGRESA_CONTRATO(P_SOLICITUD);
  1667|       END IF;
  1668| 
  1669|       /* COBRA LAS PRIMAS DESDE LA FECHA DE RETIRO HASTA EL MES ANTERIOR DEL SIGUIENTE COBRO.*/
  1670|       /* ESTE CASO SOLAMENTE PARA LOS RIESGOS CUYO TIPO DE TASA SEA DIFERENTE A LA MENSUAL   */
  1671| 
  1672|       /*    COBRO_REINGRESO(R_AMP.APR_CDGO_AMPRO,
  1673|                         P_SOLICITUD,
  1674|                         P_POLIZA,
  1675|                         P_CLASE,
  1676|                         P_RAMO,
  1677|                         P_COMPANIA,
  1678|                         P_SUCURSAL,
  1679|                         TIPO_TASA,
  1680|                         TASA,
  1681|                         VALOR_ASEGURADO,
  1682|                         INCLUYE_IVA,
  1683|                         PORC_DESCUENTO,
  1684|                         V_FECHA_NOVEDAD,
  1685|                         CERTIFICADO,
  1686|                         P_PERIODO,
  1687|                         MENSAJE,
  1688|                         P_USUARIO);
  1689|         IF MENSAJE IS NOT NULL THEN
  1690|           RAISE_APPLICATION_ERROR(-20501,MENSAJE);
  1691|         END IF;
  1692|       */
  1693|     END LOOP;
  1694|     CLOSE C_AMPAROS;
  1695| 
  1696|     /*Se debe incluir el procedimiento que reactiva los pagos de siniestros de los vigentes. */
  1697|     BEGIN
  1698|       --mantis # 25000 para activar el pago
  1699|       PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA(P_SOLICITUD,
  1700|                                                       P_COMPANIA,
  1701|                                                       P_SUCURSAL,
  1702|                                                       P_USUARIO);
  1703|     EXCEPTION
  1704|       WHEN OTHERS THEN
  1705|         --DBMS_OUTPUT.PUT_LINE('CODIGO:  '||SQLCODE);
  1706|         IF SQLCODE = -20233 THEN
  1707|            RAISE_APPLICATION_ERROR(-20233,sqlerrm);
  1708|         ELSE
  1709|           RAISE_APPLICATION_ERROR(-20501,
  1710|                                   'Error en ativar la cobertura ..' ||
  1711|                                   sqlerrm);
  1712|         END IF;
  1713|     END;
  1714| 
  1715|     -- Mantis #12778 para el caso hubo Reingreso al seguro y no se levanto la suspensi�n . GGM. 17/01/2013
  1716| 
  1717|     FUN_LEVANTA_SUSPENSION(P_SOLICITUD);
  1718| 
  1719|     IF MENSAJE IS NULL THEN
  1720|       COMMIT;
  1721|     END IF;
  1722| 
  1723|   END;
