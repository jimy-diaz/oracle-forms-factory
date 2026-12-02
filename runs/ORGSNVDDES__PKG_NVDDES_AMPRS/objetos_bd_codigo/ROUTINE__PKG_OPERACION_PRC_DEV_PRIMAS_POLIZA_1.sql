-- Packages/PKG_OPERACION.pkb, líneas 1961-2113
  1961|     Procedure PRC_DEV_PRIMAS_POLIZA(POLIZA        NUMBER,
  1962|                                     SUCURSAL      VARCHAR2,
  1963|                                     COMPANIA      VARCHAR2,
  1964|                                     FECHA_NOVEDAD DATE,
  1965|                                     CLASE_POLIZA  VARCHAR2,
  1966|                                     RAMO          VARCHAR2,
  1967|                                     DEVOLUCION    NUMBER,
  1968|                                     MENSAJE       IN OUT VARCHAR2,
  1969|                                     USUARIO       VARCHAR2,
  1970|                                     NOVEDAD       VARCHAR2,
  1971|                                     AMPARO        VARCHAR2,
  1972|                                     MODULO        VARCHAR2,
  1973|                                     RAZON         VARCHAR2) Is
  1974|       CERTIFICADO NUMBER;
  1975|       incluye     varchar2(1);
  1976|       PRIMA_NETA  NUMBER(18, 2);
  1977|       PRIMA_TOTAL NUMBER(18, 2);
  1978|       IVA_PRIMA   NUMBER(18, 2);
  1979|       IVA         NUMBER;
  1980|       --FECHA       DATE;
  1981|       MENSAJE2    VARCHAR2(100);
  1982|     Begin
  1983| 
  1984|       -- LIQUIDAR LA DEVOLUCION SEGUN SI INCLUYE IVA O NO LA TARIFA DEL AMPARO
  1985| 
  1986|       Begin
  1987|         Select TAP_INCLYE_IVA
  1988|           into incluye
  1989|           from TRFA_AMPROS_PRDCTO
  1990|          where TAP_CDGO_AMPRO = AMPARO
  1991|            and TAP_RAM_CDGO = RAMO
  1992|            and TAP_SUC_CDGO = SUCURSAL
  1993|            and TAP_CIA_CDGO = COMPANIA
  1994|            and TAP_TPO_PLZA = 'C';
  1995|       Exception
  1996|         When no_data_found then
  1997|           mensaje := 'No se puede conocer si la tarifa del amparo incluye iva o no.';
  1998|       End;
  1999| 
  2000|       -- Trae el porcentaje de IVA definido
  2001|       BEGIN
  2002|         SELECT PAR_VLOR2
  2003|           INTO IVA
  2004|           FROM PRMTROS
  2005|          WHERE PAR_CDGO = '4'
  2006|            AND PAR_MDLO = '6'
  2007|            AND PAR_VLOR1 = '01'
  2008|            AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION)
  2009|                                       FROM PRMTROS
  2010|                                      WHERE PAR_VLOR1 = '01'
  2011|                                        AND PAR_MDLO = '6'
  2012|                                        AND PAR_CDGO = '4');
  2013|       EXCEPTION
  2014|         WHEN NO_DATA_FOUND THEN
  2015|           MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
  2016|           ROLLBACK;
  2017|           RETURN;
  2018|         WHEN OTHERS THEN
  2019|           MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
  2020|           ROLLBACK;
  2021|           RETURN;
  2022|       END;
  2023| 
  2024|       IF INCLUYE = 'N' THEN
  2025|         PRIMA_NETA  := DEVOLUCION;
  2026|         IVA_PRIMA   := (DEVOLUCION * IVA) / 100;
  2027|         PRIMA_TOTAL := DEVOLUCION + IVA_PRIMA;
  2028|       ELSE
  2029|         PRIMA_NETA  := DEVOLUCION * (100 / (100 + IVA));
  2030|         IVA_PRIMA   := PRIMA_NETA * (IVA / 100);
  2031|         PRIMA_TOTAL := DEVOLUCION;
  2032|       END IF;
  2033| 
  2034|       BUSCAR_CERTIFICADO(POLIZA, CLASE_POLIZA, RAMO, CERTIFICADO);
  2035| 
  2036|       Update Crtfcdos
  2037|          set cer_vlor_prma_nta  = cer_vlor_prma_nta - PRIMA_NETA,
  2038|              cer_vlor_prma_ttal = cer_vlor_prma_ttal - PRIMA_TOTAL,
  2039|              cer_vlor_iva       = cer_vlor_iva - IVA_PRIMA
  2040|        where cer_nmro_crtfcdo = CERTIFICADO
  2041|          and cer_nmro_plza = POLIZA
  2042|          and cer_clse_plza = CLASE_POLIZA
  2043|          and cer_ram_cdgo = RAMO;
  2044|       If sql%notfound Then
  2045|         MENSAJE := 'ERROR ACTUALIZACION DE LA DEVOLUCION';
  2046|         return;
  2047|       End If;
  2048| 
  2049|       /* INSERTA LA NOVEDAD DE DEVOLUCION DE PRIMAS*/
  2050|       Begin
  2051|         insert into Nvddes
  2052|           (rivn_fcha_nvdad,
  2053|            rivn_cdgo_ampro,
  2054|            rivn_ram_cdgo,
  2055|            rivn_nmro_item,
  2056|            rivn_nmro_plza,
  2057|            rivn_clse_plza,
  2058|            rivn_tpo_nvdad,
  2059|            rivn_vlor_dfrncia,
  2060|            rivn_fcha_mdfccion,
  2061|            rivn_usrio,
  2062|            rivn_nmro_crtfcdo)
  2063|         values
  2064|           (FECHA_NOVEDAD,
  2065|            amparo,
  2066|            ramo,
  2067|            1,
  2068|            poliza,
  2069|            clase_poliza,
  2070|            NOVEDAD,
  2071|            PRIMA_NETA,
  2072|            FECHA_NOVEDAD,
  2073|            usuario,
  2074|            CERTIFICADO);
  2075|         If sql%notfound Then
  2076|           mensaje := 'ERROR INSERTANDO NOVEDADES';
  2077|           return;
  2078|         End If;
  2079|       EXCEPTION
  2080|         WHEN OTHERS THEN
  2081|           MENSAJE := 'ERROR NO INSERTO NOVEDADES';
  2082|           return;
  2083|       End;
  2084|       BEGIN
  2085|         INSERTAR_AUDITORIA('CRTFCDOS',
  2086|                            TO_CHAR(CERTIFICADO),
  2087|                            TO_CHAR(POLIZA),
  2088|                            CLASE_POLIZA,
  2089|                            RAMO,
  2090|                            NULL,
  2091|                            NULL,
  2092|                            NULL,
  2093|                            NULL,
  2094|                            NULL,
  2095|                            NULL,
  2096|                            'VLOR_PRMA_NTA',
  2097|                            TO_CHAR(0),
  2098|                            TO_CHAR(DEVOLUCION),
  2099|                            MODULO,
  2100|                            USUARIO,
  2101|                            SYSDATE,
  2102|                            'POR SOLICITUD: ' || TO_CHAR(1) || ' ' || RAZON,
  2103|                            MENSAJE2);
  2104|         if mensaje2 is not null then
  2105|           mensaje := mensaje2;
  2106|           return;
  2107|         end if;
  2108|       EXCEPTION
  2109|         WHEN OTHERS THEN
  2110|           mensaje := 'Error insertando en la tabla de auditoria.';
  2111|           return;
  2112|       END;
  2113|     End;
