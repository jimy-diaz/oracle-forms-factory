-- Packages/PKG_SINIESTROS.pkb, líneas 943-1044
   943|   FUNCTION FUN_FECHA_PAGO(P_SINIESTRO AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE,
   944|                           P_POLIZA    PLZAS.POL_NMRO_PLZA%TYPE,
   945|                           P_CLASE     PLZAS.POL_CDGO_CLSE%TYPE,
   946|                           P_RAMO      PLZAS.POL_RAM_CDGO%TYPE,
   947|                           P_PERIODO   OUT VARCHAR2) RETURN DATE IS
   948|   
   949|     V_FECHA_PAGO DATE;
   950|     V_FCHA_PAGO  DATE;
   951|     EXISTE       NUMBER;
   952|     V_TIPO_SIN   FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   953|     V_FORMA_GIRO PLZAS.POL_FRMA_GIRO%TYPE;
   954|     V_TIPO       FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   955|   
   956|   BEGIN
   957|   
   958|     -- SE CONSULTA EN LA POLIZA LA FORMA DE GIRO
   959|     BEGIN
   960|       V_FORMA_GIRO := FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO);
   961|     EXCEPTION
   962|       WHEN OTHERS THEN
   963|         RAISE_APPLICATION_ERROR(-20809,
   964|                                 'Error en la consulta de la forma de giro de la poliza..' ||
   965|                                 SQLERRM);
   966|     END;
   967|   
   968|     -- SE VERIFICA SI LA FORMA DE GIRO ES 'A' (AMBOS) PARA NO ENVIAR COMO PARAMETRO EL TIPO DE SINIESTRO
   969|     -- DE LA SOLICITUD
   970|     V_TIPO := FUN_TPO_SNSTRO(V_FORMA_GIRO);
   971|     IF V_TIPO = 'A' THEN
   972|       V_TIPO_SIN := V_TIPO;
   973|     ELSE
   974|       -- SE VERIFICA EL TIPO DE SINIESTRO
   975|       BEGIN
   976|         V_TIPO_SIN := FUN_TIPO_SINIESTRO(P_SINIESTRO);
   977|       EXCEPTION
   978|         WHEN OTHERS THEN
   979|           RAISE_APPLICATION_ERROR(-20808,
   980|                                   'Error en la consulta del tipo de siniestro..' ||
   981|                                   SQLERRM);
   982|       END;
   983|       -- SE VALIDA QUE LA FORMA DE GIRO TENGA PARAMETRIZADO FECHA PARA NUEVOS Y VIGENTES
   984|       IF PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO(V_FORMA_GIRO) = 'N' THEN
   985|         RAISE_APPLICATION_ERROR(-20811,
   986|                                 'Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo de siniestro..Verifique..');
   987|       END IF;
   988|     
   989|     END IF;
   990|   
   991|     IF PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N' THEN
   992|       RAISE_APPLICATION_ERROR(-20811,
   993|                               'Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique..');
   994|     END IF;
   995|   
   996|     -- SE CONSULTA LA FECHA DE PAGO CON LOS PARAMETROS ANTES CONSULTADOS
   997|     BEGIN
   998|       SELECT MIN(FPG_FCHA_PGO)
   999|         INTO V_FECHA_PAGO
  1000|         FROM FORMAS_GIRO, FCHAS_PGO
  1001|        WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
  1002|          AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
  1003|          AND FGR_TPO_SNSTRO = V_TIPO_SIN
  1004|          AND FPG_ESTDO = 'V';
  1005|     
  1006|       -- Se adiciona esta validacion para cuando la fecha esta vigente pero la poliza para
  1007|       -- esa fecha ya esta cerrada, se tiene que tomar la proxima fecha GGM. 22/01/2013
  1008|     
  1009|       SELECT COUNT(8)
  1010|         INTO EXISTE
  1011|         FROM POLIZAS_CIERRES
  1012|        WHERE TRUNC(FECHA_CIERRE) = V_FECHA_PAGO
  1013|          AND NUMERO_POLIZA = P_POLIZA
  1014|          AND ESTADO_CIERRE_POLIZA = 'C';
  1015|       IF NVL(EXISTE, 0) > 0 THEN
  1016|         BEGIN
  1017|           SELECT MIN(FPG_FCHA_PGO)
  1018|             INTO V_FCHA_PAGO
  1019|             FROM FORMAS_GIRO, FCHAS_PGO
  1020|            WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
  1021|              AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
  1022|              AND FGR_TPO_SNSTRO = V_TIPO_SIN
  1023|              AND FPG_ESTDO = 'V'
  1024|              AND TRUNC(FPG_FCHA_PGO) > V_FECHA_PAGO;
  1025|           P_PERIODO := TO_CHAR(V_FCHA_PAGO, 'MMYYYY');
  1026|           RETURN(V_FCHA_PAGO);
  1027|         EXCEPTION
  1028|           WHEN OTHERS THEN
  1029|             RAISE_APPLICATION_ERROR(-20807,
  1030|                                     'Error en la consulta de la fecha de pago..' ||
  1031|                                     SQLERRM);
  1032|         END;
  1033|       ELSE
  1034|         P_PERIODO := TO_CHAR(V_FECHA_PAGO, 'MMYYYY');
  1035|         RETURN(V_FECHA_PAGO);
  1036|       END IF;
  1037|     EXCEPTION
  1038|       WHEN OTHERS THEN
  1039|         RAISE_APPLICATION_ERROR(-20809,
  1040|                                 'Error en la consulta de la fecha de pago..' ||
  1041|                                 SQLERRM);
  1042|     END;
  1043|   
  1044|   END FUN_FECHA_PAGO;
