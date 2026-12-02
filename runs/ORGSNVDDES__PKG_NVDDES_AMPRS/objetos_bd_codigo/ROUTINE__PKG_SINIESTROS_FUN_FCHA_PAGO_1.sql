-- Packages/PKG_SINIESTROS.pkb, líneas 749-833
   749|   FUNCTION FUN_FCHA_PAGO(P_POLIZA  PLZAS.POL_NMRO_PLZA%TYPE,
   750|                          P_CLASE   PLZAS.POL_CDGO_CLSE%TYPE,
   751|                          P_RAMO    PLZAS.POL_RAM_CDGO%TYPE,
   752|                          P_PERIODO OUT VARCHAR2) RETURN DATE IS
   753|   
   754|     V_FORMA_GIRO PLZAS.POL_FRMA_GIRO%TYPE;
   755|     V_TIPO       FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   756|     V_TIPO_SIN   FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   757|     V_FECHA_PAGO DATE;
   758|     V_FCHA_PAGO  DATE;
   759|     EXISTE       NUMBER;
   760|   
   761|   BEGIN
   762|     -- SE CONSULTA EN LA POLIZA LA FORMA DE GIRO
   763|     BEGIN
   764|       V_FORMA_GIRO := FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO);
   765|     EXCEPTION
   766|       WHEN OTHERS THEN
   767|         RAISE_APPLICATION_ERROR(-20910,
   768|                                 'Error en la consulta de la forma de giro de la poliza..' ||
   769|                                 SQLERRM);
   770|     END;
   771|   
   772|     -- SE VERIFICA SI LA FORMA DE GIRO ES 'A' (AMBOS) PARA NO ENVIAR COMO PARAMETRO EL TIPO DE SINIESTRO
   773|     -- DE LA SOLICITUD
   774|     V_TIPO := FUN_TPO_SNSTRO(V_FORMA_GIRO);
   775|     IF V_TIPO = 'A' THEN
   776|       V_TIPO_SIN := V_TIPO;
   777|     ELSE
   778|       V_TIPO_SIN := 'N';
   779|     END IF;
   780|   
   781|     IF PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N' THEN
   782|       RAISE_APPLICATION_ERROR(-20811,
   783|                               'Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique..');
   784|     END IF;
   785|   
   786|     BEGIN
   787|       SELECT MIN(FPG_FCHA_PGO)
   788|         INTO V_FECHA_PAGO
   789|         FROM FORMAS_GIRO, FCHAS_PGO
   790|        WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
   791|          AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
   792|          AND FGR_TPO_SNSTRO = V_TIPO_SIN
   793|          AND FPG_ESTDO = 'V';
   794|     
   795|       -- Se adiciona esta validacion para cuando la fecha esta vigente pero la poliza para
   796|       -- esa fecha ya esta cerrada, se tiene que tomar la proxima fecha GGM. 22/01/2013
   797|     
   798|       SELECT COUNT(8)
   799|         INTO EXISTE
   800|         FROM POLIZAS_CIERRES
   801|        WHERE TRUNC(FECHA_CIERRE) = V_FECHA_PAGO
   802|          AND NUMERO_POLIZA = P_POLIZA
   803|          AND ESTADO_CIERRE_POLIZA = 'C';
   804|       IF NVL(EXISTE, 0) > 0 THEN
   805|         BEGIN
   806|           SELECT MIN(FPG_FCHA_PGO)
   807|             INTO V_FCHA_PAGO
   808|             FROM FORMAS_GIRO, FCHAS_PGO
   809|            WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
   810|              AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
   811|              AND FGR_TPO_SNSTRO = V_TIPO_SIN
   812|              AND FPG_ESTDO = 'V'
   813|              AND TRUNC(FPG_FCHA_PGO) > V_FECHA_PAGO;
   814|           P_PERIODO := TO_CHAR(V_FCHA_PAGO, 'MMYYYY');
   815|           RETURN(V_FCHA_PAGO);
   816|         EXCEPTION
   817|           WHEN OTHERS THEN
   818|             RAISE_APPLICATION_ERROR(-20808,
   819|                                     'Error en la consulta de la fecha de pago..' ||
   820|                                     SQLERRM);
   821|         END;
   822|       ELSE
   823|         P_PERIODO := TO_CHAR(V_FECHA_PAGO, 'MMYYYY');
   824|         RETURN(V_FECHA_PAGO);
   825|       END IF;
   826|     EXCEPTION
   827|       WHEN OTHERS THEN
   828|         RAISE_APPLICATION_ERROR(-20807,
   829|                                 'Error en la consulta de la fecha de pago..' ||
   830|                                 SQLERRM);
   831|     END;
   832|   
   833|   END FUN_FCHA_PAGO;
