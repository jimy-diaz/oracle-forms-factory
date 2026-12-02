-- Packages/PKG_OPERACION.pkb, líneas 1738-1958
  1738|   Procedure PRC_DEV_PRIMAS(SOLICITUD     NUMBER,
  1739|                                        POLIZA        NUMBER,
  1740|                                        SUCURSAL      VARCHAR2,
  1741|                                        COMPANIA      VARCHAR2,
  1742|                                        FECHA_NOVEDAD DATE,
  1743|                                        CLASE_POLIZA  VARCHAR2,
  1744|                                        RAMO          VARCHAR2,
  1745|                                        DEVOLUCION    NUMBER,
  1746|                                        MENSAJE       IN OUT VARCHAR2,
  1747|                                        USUARIO       VARCHAR2,
  1748|                                        NOVEDAD       VARCHAR2,
  1749|                                        AMPARO        VARCHAR2,
  1750|                                        MODULO        VARCHAR2,
  1751|                                        RAZON         VARCHAR2,
  1752|                                        TARIFACION    IN AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE) Is
  1753| 
  1754|   CERTIFICADO NUMBER;
  1755|   incluye     varchar2(1);
  1756|   PRIMA_NETA  NUMBER(18, 2);
  1757|   PRIMA_TOTAL NUMBER(18, 2);
  1758|   IVA_PRIMA   NUMBER(18, 2);
  1759|   IVA         NUMBER;
  1760|   --FECHA       DATE;
  1761|   MENSAJE2    VARCHAR2(100);
  1762|   V_AMPARO    AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;
  1763|   V_ASEGURADO VARCHAR2(1);
  1764|   V_FACTURADO NUMBER;
  1765| 
  1766| Begin
  1767| 
  1768|   -- VALIDA SI VAN A DEVOLVER PRIMAS DEL AMPARO DE HOGAR. SPPC. 04/10/2012.
  1769|     IF TARIFACION = 'S' THEN
  1770| 
  1771|       BEGIN
  1772|         SELECT 'S', A.APR_CDGO_AMPRO
  1773|           INTO V_ASEGURADO, V_AMPARO
  1774|           FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
  1775|          WHERE R.RVA_NMRO_ITEM = SOLICITUD
  1776|            AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
  1777|            AND A.APR_TRFCION_EXTRNA = 'S';
  1778|        mensaje:= 'El amparo de Hogar no se encuentra retirado. No se pueden devolver primas.';
  1779|        return;
  1780|       EXCEPTION
  1781|         WHEN NO_DATA_FOUND THEN
  1782|           V_ASEGURADO := 'N';
  1783|         WHEN OTHERS THEN
  1784|          RAISE_APPLICATION_ERROR(-20501,SQLERRM);
  1785|       END;
  1786| 
  1787|     END IF;
  1788| 
  1789|   -- LIQUIDAR LA DEVOLUCION SEGUN SI INCLUYE IVA O NO LA TARIFA DEL AMPARO
  1790| 
  1791|   Begin
  1792|     Select TAP_INCLYE_IVA
  1793|       into incluye
  1794|       from TRFA_AMPROS_PRDCTO
  1795|      where TAP_CDGO_AMPRO = AMPARO
  1796|        and TAP_RAM_CDGO = RAMO
  1797|        and TAP_SUC_CDGO = SUCURSAL
  1798|        and TAP_CIA_CDGO = COMPANIA
  1799|        and TAP_TPO_PLZA = 'C';
  1800|   Exception
  1801|     When no_data_found then
  1802|       mensaje := 'No se puede conocer si la tarifa del amparo incluye iva o no.';
  1803|       return;
  1804|   End;
  1805| 
  1806|   -- Trae el porcentaje de IVA definido
  1807|   BEGIN
  1808|     SELECT PAR_VLOR2
  1809|       INTO IVA
  1810|       FROM PRMTROS
  1811|      WHERE PAR_CDGO = '4'
  1812|        AND PAR_MDLO = '6'
  1813|        AND PAR_VLOR1 = '01'
  1814|        AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION)
  1815|                                   FROM PRMTROS
  1816|                                  WHERE PAR_VLOR1 = '01'
  1817|                                    AND PAR_MDLO = '6'
  1818|                                    AND PAR_CDGO = '4');
  1819|   EXCEPTION
  1820|     WHEN NO_DATA_FOUND THEN
  1821|       MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
  1822|       ROLLBACK;
  1823|       RETURN;
  1824|     WHEN OTHERS THEN
  1825|       MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
  1826|       ROLLBACK;
  1827|       RETURN;
  1828|   END;
  1829| 
  1830|   IF INCLUYE = 'N' THEN
  1831|     PRIMA_NETA  := DEVOLUCION;
  1832|     IVA_PRIMA   := (DEVOLUCION * IVA) / 100;
  1833|     PRIMA_TOTAL := DEVOLUCION + IVA_PRIMA;
  1834|   ELSE
  1835|     PRIMA_NETA  := DEVOLUCION * (100 / (100 + IVA));
  1836|     IVA_PRIMA   := PRIMA_NETA * (IVA / 100);
  1837|     PRIMA_TOTAL := DEVOLUCION;
  1838|   END IF;
  1839| 
  1840|   -- COMPARA SI LO DEVUELTO NO SEA MAYOR A LO FACTURADO. SPPC. 04/10/2012.
  1841|   IF TARIFACION = 'S' THEN
  1842|     IF V_ASEGURADO = 'N' THEN
  1843|       V_FACTURADO := PKG_OPERACION.FUN_FACTURADO_AMPARO(SOLICITUD,
  1844|                                                         POLIZA,
  1845|                                                         V_AMPARO);
  1846|       V_FACTURADO :=  V_FACTURADO * (100 / (100 + IVA));
  1847|       IF PRIMA_NETA > V_FACTURADO THEN
  1848|         mensaje:= 'El valor a devolver es mayor al valor facturado por el anexo.';
  1849|         return;
  1850|       END IF;
  1851|     END IF;
  1852|   END IF;
  1853| 
  1854|   BUSCAR_CERTIFICADO(POLIZA, CLASE_POLIZA, RAMO, CERTIFICADO);
  1855| 
  1856|   Update Crtfcdos
  1857|      set cer_vlor_prma_nta  = cer_vlor_prma_nta - PRIMA_NETA,
  1858|          cer_vlor_prma_ttal = cer_vlor_prma_ttal - PRIMA_TOTAL,
  1859|          cer_vlor_iva       = cer_vlor_iva - IVA_PRIMA
  1860|    where cer_nmro_crtfcdo = CERTIFICADO
  1861|      and cer_nmro_plza = POLIZA
  1862|      and cer_clse_plza = CLASE_POLIZA
  1863|      and cer_ram_cdgo = RAMO;
  1864|   If sql%notfound Then
  1865|     MENSAJE := 'ERROR ACTUALIZACION DE LA DEVOLUCION';
  1866|     return;
  1867|   End If;
  1868| 
  1869|   /* INSERTA LA NOVEDAD DE DEVOLUCION DE PRIMAS*/
  1870|   Begin
  1871|     insert into Rsgos_Vgntes_Nvddes
  1872|       (rivn_fcha_nvdad,
  1873|        rivn_cdgo_ampro,
  1874|        rivn_ram_cdgo,
  1875|        rivn_nmro_item,
  1876|        rivn_nmro_plza,
  1877|        rivn_clse_plza,
  1878|        rivn_tpo_nvdad,
  1879|        rivn_vlor_dfrncia,
  1880|        rivn_fcha_mdfccion,
  1881|        rivn_usrio)
  1882|     values
  1883|       (FECHA_NOVEDAD,
  1884|        amparo,
  1885|        ramo,
  1886|        solicitud,
  1887|        poliza,
  1888|        clase_poliza,
  1889|        NOVEDAD,
  1890|        PRIMA_NETA,
  1891|        FECHA_NOVEDAD,
  1892|        usuario);
  1893|     If sql%notfound Then
  1894|       mensaje := 'ERROR INSERTANDO NOVEDADES';
  1895|       return;
  1896|     End If;
  1897|   EXCEPTION
  1898|     WHEN OTHERS THEN
  1899|       insert into Nvddes
  1900|         (rivn_fcha_nvdad,
  1901|          rivn_cdgo_ampro,
  1902|          rivn_ram_cdgo,
  1903|          rivn_nmro_item,
  1904|          rivn_nmro_plza,
  1905|          rivn_clse_plza,
  1906|          rivn_tpo_nvdad,
  1907|          rivn_vlor_dfrncia,
  1908|          rivn_fcha_mdfccion,
  1909|          rivn_usrio,
  1910|          rivn_nmro_crtfcdo)
  1911|       values
  1912|         (FECHA_NOVEDAD,
  1913|          amparo,
  1914|          ramo,
  1915|          solicitud,
  1916|          poliza,
  1917|          clase_poliza,
  1918|          NOVEDAD,
  1919|          PRIMA_NETA,
  1920|          FECHA_NOVEDAD,
  1921|          usuario,
  1922|          CERTIFICADO);
  1923|       If sql%notfound Then
  1924|         mensaje := 'ERROR INSERTANDO NOVEDADES';
  1925|         return;
  1926|       End If;
  1927|   End;
  1928|   BEGIN
  1929|     INSERTAR_AUDITORIA('CRTFCDOS',
  1930|                        TO_CHAR(CERTIFICADO),
  1931|                        TO_CHAR(POLIZA),
  1932|                        CLASE_POLIZA,
  1933|                        RAMO,
  1934|                        TO_CHAR(SOLICITUD),
  1935|                        NULL,
  1936|                        NULL,
  1937|                        NULL,
  1938|                        NULL,
  1939|                        NULL,
  1940|                        'VLOR_PRMA_NTA',
  1941|                        TO_CHAR(0),
  1942|                        TO_CHAR(DEVOLUCION),
  1943|                        MODULO,
  1944|                        USUARIO,
  1945|                        SYSDATE,
  1946|                        'POR SOLICITUD: ' || TO_CHAR(SOLICITUD) || ' ' ||
  1947|                        RAZON,
  1948|                        MENSAJE2);
  1949|     if mensaje2 is not null then
  1950|       mensaje := mensaje2;
  1951|       return;
  1952|     end if;
  1953|   EXCEPTION
  1954|     WHEN OTHERS THEN
  1955|       mensaje := 'Error insertando en la tabla de auditoria.';
  1956|       return;
  1957|   END;
  1958| End;
