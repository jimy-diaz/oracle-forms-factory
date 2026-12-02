-- Packages/PKG_SINIESTROS.pkb, líneas 838-938
   838|   FUNCTION FUN_FECHA_PAGO(P_SOLICITUD  AVSOS_SNSTROS.SNA_NMRO_ITEM%TYPE,
   839|                           P_FECHA_MORA AVSOS_SNSTROS.SNA_FCHA_SNSTRO%TYPE,
   840|                           P_POLIZA     PLZAS.POL_NMRO_PLZA%TYPE,
   841|                           P_CLASE      PLZAS.POL_CDGO_CLSE%TYPE,
   842|                           P_RAMO       PLZAS.POL_RAM_CDGO%TYPE,
   843|                           P_PERIODO    OUT VARCHAR2) RETURN DATE IS
   844|   
   845|     V_FECHA_PAGO DATE;
   846|     V_FCHA_PAGO  DATE;
   847|     EXISTE       NUMBER;
   848|     V_TIPO_SIN   FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   849|     V_FORMA_GIRO PLZAS.POL_FRMA_GIRO%TYPE;
   850|     V_TIPO       FORMAS_GIRO.FGR_TPO_SNSTRO%TYPE;
   851|   
   852|   BEGIN
   853|   
   854|     -- SE CONSULTA EN LA POLIZA LA FORMA DE GIRO
   855|     BEGIN
   856|       V_FORMA_GIRO := FUN_FORMA_GIRO_PLZA(P_POLIZA, P_CLASE, P_RAMO);
   857|     EXCEPTION
   858|       WHEN OTHERS THEN
   859|         RAISE_APPLICATION_ERROR(-20809,
   860|                                 'Error en la consulta de la forma de giro de la poliza..' ||
   861|                                 SQLERRM);
   862|     END;
   863|   
   864|     -- SE VERIFICA SI LA FORMA DE GIRO ES 'A' (AMBOS) PARA NO ENVIAR COMO PARAMETRO EL TIPO DE SINIESTRO
   865|     -- DE LA SOLICITUD
   866|     V_TIPO := FUN_TPO_SNSTRO(V_FORMA_GIRO);
   867|     IF V_TIPO = 'A' THEN
   868|       V_TIPO_SIN := V_TIPO;
   869|     ELSE
   870|       -- SE VERIFICA EL TIPO DE SINIESTRO
   871|       BEGIN
   872|         V_TIPO_SIN := FUN_TIPO_SINIESTRO(P_SOLICITUD, P_FECHA_MORA);
   873|       EXCEPTION
   874|         WHEN OTHERS THEN
   875|           RAISE_APPLICATION_ERROR(-20808,
   876|                                   'Error en la consulta del tipo de siniestro..' ||
   877|                                   SQLERRM);
   878|       END;
   879|       IF PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO(V_FORMA_GIRO) = 'N' THEN
   880|         RAISE_APPLICATION_ERROR(-20811,
   881|                                 'Error. La forma de pago de la poliza no esta parametrizada la fecha para el tipo de siniestro..Verifique..');
   882|       END IF;
   883|     END IF;
   884|   
   885|     IF PKG_SINIESTROS.FUN_VALIDA_ORDEN(V_FORMA_GIRO) = 'N' THEN
   886|       RAISE_APPLICATION_ERROR(-20811,
   887|                               'Error. La forma de pago de la poliza no esta parametrizada en ninguna fecha de pago..Verifique..');
   888|     END IF;
   889|   
   890|     -- SE CONSULTA LA FECHA DE PAGO CON LOS PARAMETROS ANTES CONSULTADOS
   891|     BEGIN
   892|       SELECT MIN(FPG_FCHA_PGO)
   893|         INTO V_FECHA_PAGO
   894|         FROM FORMAS_GIRO, FCHAS_PGO
   895|        WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
   896|          AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
   897|          AND FGR_TPO_SNSTRO = V_TIPO_SIN
   898|          AND FPG_ESTDO = 'V';
   899|     
   900|       -- Se adiciona esta validacion para cuando la fecha esta vigente pero la poliza para
   901|       -- esa fecha ya esta cerrada, se tiene que tomar la proxima fecha GGM. 22/01/2013
   902|     
   903|       SELECT COUNT(8)
   904|         INTO EXISTE
   905|         FROM POLIZAS_CIERRES
   906|        WHERE TRUNC(FECHA_CIERRE) = V_FECHA_PAGO
   907|          AND NUMERO_POLIZA = P_POLIZA
   908|          AND ESTADO_CIERRE_POLIZA = 'C';
   909|       IF NVL(EXISTE, 0) > 0 THEN
   910|         BEGIN
   911|           SELECT MIN(FPG_FCHA_PGO)
   912|             INTO V_FCHA_PAGO
   913|             FROM FORMAS_GIRO, FCHAS_PGO
   914|            WHERE FGR_FRMA_GIRO = V_FORMA_GIRO
   915|              AND FGR_ORDEN_FCHA = FPG_ORDEN_FCHA
   916|              AND FGR_TPO_SNSTRO = V_TIPO_SIN
   917|              AND FPG_ESTDO = 'V'
   918|              AND TRUNC(FPG_FCHA_PGO) > V_FECHA_PAGO;
   919|           P_PERIODO := TO_CHAR(V_FCHA_PAGO, 'MMYYYY');
   920|           RETURN(V_FCHA_PAGO);
   921|         EXCEPTION
   922|           WHEN OTHERS THEN
   923|             RAISE_APPLICATION_ERROR(-20808,
   924|                                     'Error en la consulta de la fecha de pago..' ||
   925|                                     SQLERRM);
   926|         END;
   927|       ELSE
   928|         P_PERIODO := TO_CHAR(V_FECHA_PAGO, 'MMYYYY');
   929|         RETURN(V_FECHA_PAGO);
   930|       END IF;
   931|     EXCEPTION
   932|       WHEN OTHERS THEN
   933|         RAISE_APPLICATION_ERROR(-20807,
   934|                                 'Error en la consulta de la fecha de pago..' ||
   935|                                 SQLERRM);
   936|     END;
   937|   
   938|   END FUN_FECHA_PAGO;
