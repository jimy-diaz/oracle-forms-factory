-- Packages/PKG_INTERFACE_TRONADOR.pkb, líneas 51-186
    51|   PROCEDURE PRC_VALOR_PRIMA(P_RAMO            RAMOS.RAM_CDGO%TYPE,
    52|                             P_AMPARO          AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE,
    53|                             P_IDENTIFICACION  PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE,                                                        
    54|                             P_SOLICITUD       RSGOS_VGNTES_AMPRO.RVA_NMRO_ITEM%TYPE,
    55|                             P_CONCEPTO        VLRES_PRDCTO.VPR_CDGO%TYPE,
    56|                             P_VALOR_ASEGURADO OUT NUMBER,
    57|                             P_VALOR_PRIMA     OUT NUMBER) IS
    58| 
    59|     V_TARIFACION            AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
    60|     V_RAMO_TRON             AMPROS_PRDCTO.APR_RAMO%TYPE;
    61|     V_SECCION               AMPROS_PRDCTO.APR_SECCION%TYPE;
    62|     V_COBERTURA             VLRES_PRDCTO.VPR_CODIGO_COBERTURA%TYPE;
    63|     V_SUBPRODUCTO           AMPROS_PRDCTO.APR_SUBPRODUCTO%TYPE;
    64|     V_VALOR_CONCEPTO        NUMBER;
    65|     V_CODIGO_TRONADOR       DIVISION_POLITICAS.CODIGO_TRONADOR%TYPE;
    66|     V_ESPECIAL              VARCHAR2(1);
    67|     V_IDENTIFICACION        PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE;      
    68|     
    69| 
    70|   BEGIN
    71| 
    72|     -- OBTIENE LOS PARAMETROS DEL RAMO Y SECCION EN TRONADOR DEL AMPARO.
    73|     BEGIN
    74|        SELECT A.APR_TRFCION_EXTRNA, A.APR_RAMO, A.APR_SECCION, A.APR_SUBPRODUCTO
    75|          INTO V_TARIFACION,V_RAMO_TRON,V_SECCION,V_SUBPRODUCTO
    76|          FROM AMPROS_PRDCTO A
    77|         WHERE A.APR_CDGO_AMPRO = P_AMPARO
    78|           AND A.APR_RAM_CDGO   = P_RAMO;
    79|     EXCEPTION
    80|       WHEN OTHERS THEN
    81|          RAISE_APPLICATION_ERROR(-20501,'El amparo no existe en la aplicaci�n.');
    82|     END;
    83| 
    84|     -- OBTIENE LOS PARAMETROS DE LA COBERTURA.
    85|     BEGIN
    86|        SELECT V.VPR_CODIGO_COBERTURA
    87|          INTO V_COBERTURA
    88|          FROM VLRES_PRDCTO V
    89|         WHERE V.VPR_RAM_CDGO =  P_RAMO
    90|           AND V.VPR_CDGO     =  P_CONCEPTO;
    91|     EXCEPTION
    92|       WHEN OTHERS THEN
    93|          RAISE_APPLICATION_ERROR(-20501,'El concepto no existe en la aplicaci�n.'||p_concepto);
    94|     END;
    95| 
    96|     -- POR AHORA SE DEJA AS� MIENTRAS PODEMOS ACCESAR AL PROCEDIMIENTO
    97|     -- P223HGLIB_PCC127 DE TRONADOR.
    98| 
    99|     IF V_TARIFACION ='S' THEN
   100|       BEGIN
   101|         -- EXTRAE EL VALOR DEL CANON COMO REFERENCIA. SPPC. 27/09/2012
   102|          SELECT SUM(R.RVL_VLOR)
   103|           INTO V_VALOR_CONCEPTO
   104|           FROM RSGOS_VGNTES_AVLOR R
   105|           WHERE R.RVL_NMRO_ITEM    = P_SOLICITUD
   106|             AND R.RVL_CDGO_AMPRO   = '01'
   107|             AND R.RVL_RAM_CDGO     = P_RAMO
   108|             AND R.RVL_CNCPTO_VLOR  = '01';
   109|       EXCEPTION
   110|         WHEN NO_DATA_FOUND THEN
   111|            V_VALOR_CONCEPTO := 0;
   112|       END;
   113| 
   114| 
   115|       IF P_CONCEPTO = '26' THEN
   116|          IF V_VALOR_CONCEPTO >0 THEN
   117|            
   118|             BEGIN
   119|               V_ESPECIAL := F223HGLIB_EXISTENIT('HGLIBERTADOR',V_RAMO_TRON,3,V_COBERTURA,SYSDATE,P_IDENTIFICACION,V_VALOR_CONCEPTO);             
   120|             EXCEPTION
   121|               WHEN OTHERS THEN
   122|                  RAISE_APPLICATION_ERROR(-20501,'Error obteniendo la prima de hogar.'||p_concepto);
   123|             END;
   124|               
   125|            
   126|             BEGIN
   127|               IF NVL(V_ESPECIAL,'N') = 'N' THEN
   128|                 V_IDENTIFICACION := 99999999;
   129|               ELSE
   130|                 V_IDENTIFICACION := P_IDENTIFICACION;
   131|               END IF;
   132|               
   133|               P223HGLIB_PCC127('HGLIBERTADOR',V_RAMO_TRON,3,V_COBERTURA,SYSDATE,V_IDENTIFICACION,V_VALOR_CONCEPTO,P_VALOR_PRIMA,P_VALOR_ASEGURADO);
   134|             EXCEPTION
   135|               WHEN OTHERS THEN
   136|                  RAISE_APPLICATION_ERROR(-20501,'Error obteniendo la prima de hogar.'||p_concepto);
   137|             END;
   138|          ELSE
   139|            P_VALOR_ASEGURADO :=0;
   140|            P_VALOR_PRIMA     := 0;
   141|          END IF;
   142|       END IF;
   143| 
   144|       IF P_CONCEPTO = '31' THEN
   145|            -- OBTIENE EL CODIGO TRONADOR DE LA DIRECCION DE RIESGO PARA ENVIAR A LA FUNCION
   146|          BEGIN
   147|         	  SELECT P.CODIGO_TRONADOR
   148|         	    INTO V_CODIGO_TRONADOR
   149|               FROM DIRECCIONES D, V_DIVISION_POLITICAS V, DIVISION_POLITICAS P
   150|              WHERE D.DI_SOLICITUD = P_SOLICITUD
   151|                AND D.DI_TPO_DRCCION = 'R'
   152|                AND V.CODAZZI_CIU (+)= D.DI_DIVPOL_CODIGO
   153|                AND V.CODAZZI_CIU  = P.CODIGO_CODAZZI;
   154|          EXCEPTION
   155|       	   WHEN NO_DATA_FOUND THEN
   156|       	     BEGIN
   157|        	       SELECT P.CODIGO_TRONADOR
   158|        	         INTO V_CODIGO_TRONADOR
   159|                  FROM DIRECCIONES D, V_DIVISION_POLITICAS V, DIVISION_POLITICAS P
   160|                 WHERE D.DI_SOLICITUD = P_SOLICITUD
   161|                   AND D.DI_TPO_DRCCION = 'E'
   162|                   AND V.CODAZZI_CIU (+) = D.DI_DIVPOL_CODIGO
   163|                   AND V.CODAZZI_CIU  = P.CODIGO_CODAZZI;
   164|              EXCEPTION
   165|       	       WHEN OTHERS THEN
   166|                   RAISE_APPLICATION_ERROR(-20501,'Error en direcci�n '||sqlerrm);
   167|              END;
   168|  	         WHEN OTHERS THEN
   169|               RAISE_APPLICATION_ERROR(-20502,'Error en direcci�n '||sqlerrm);
   170|          END;
   171| 
   172|            P_VALOR_ASEGURADO := 0;
   173|            BEGIN
   174|               P_VALOR_PRIMA := F223_PCC127(3,V_RAMO_TRON,V_CODIGO_TRONADOR,V_COBERTURA,V_SUBPRODUCTO,TO_CHAR(SYSDATE,'DD-MON-YYYY'));
   175|            EXCEPTION
   176|              WHEN NO_DATA_FOUND THEN
   177|                P_VALOR_PRIMA := 0;
   178|              WHEN OTHERS THEN
   179|                RAISE_APPLICATION_ERROR(-20502,'Error en obtener prima de asistencia '||sqlerrm);
   180|          END;
   181| 
   182|       END IF;
   183| 
   184|     END IF;
   185| 
   186| END;
