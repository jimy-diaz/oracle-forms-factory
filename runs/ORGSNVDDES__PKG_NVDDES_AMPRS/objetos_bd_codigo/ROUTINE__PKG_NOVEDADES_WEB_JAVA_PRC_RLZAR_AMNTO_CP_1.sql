-- Packages/PKG_NOVEDADES_WEB_JAVA.pkb, líneas 2792-2984
  2792|   PROCEDURE PRC_RLZAR_AMNTO_CP (P_SOLICITUD     IN NUMBER,
  2793|                                 P_POLIZA        IN NUMBER,
  2794|                                 P_CLASE_POLIZA  IN VARCHAR2,
  2795|                                 P_RAMO          IN VARCHAR2,
  2796|                                 P_SUCURSAL      IN VARCHAR2,
  2797|                                 P_COMPANIA      IN VARCHAR2,
  2798|                                 P_FECHA_NOVEDAD IN OUT DATE,
  2799|                                 P_AMPARO        IN VARCHAR2,
  2800|                                 P_CONCEPTO      IN VARCHAR2,
  2801|                                 P_VALOR_ANT     IN NUMBER,
  2802|                                 P_CERTIFICADO   IN NUMBER,
  2803|                                 P_VALOR         IN NUMBER,
  2804|                                 P_NOVEDAD       IN VARCHAR2,
  2805|                                 P_ENTRO         IN OUT NUMBER,
  2806|                                 P_MODULO        IN VARCHAR2,
  2807|                                 P_MENSAJE       IN OUT VARCHAR2,
  2808|                                 P_USUARIO       IN VARCHAR2,
  2809|                                 P_CESION        IN VARCHAR2,
  2810|                                 P_COBRAR        IN VARCHAR2,
  2811|                                 P_PERIODO       IN VARCHAR2,
  2812|                                 P_TIPO_TASA_P   IN VARCHAR2,
  2813|                                 P_TASA_P        IN NUMBER,
  2814|                                 P_NOVEDAD_WEB   IN VARCHAR2,
  2815|                                 P_RLZO_AMNTO_CP OUT VARCHAR2) IS
  2816|                                 
  2817|     V_TNE_CNCPTO_CP      VARCHAR2(2);
  2818|     V_TNE_CNCPTO_CNON    VARCHAR2(2);
  2819|     V_ENTRO              NUMBER;
  2820|     V_MNSJE              VARCHAR2(1000);
  2821|     V_FECHA_NOVEDAD      DATE;
  2822|     V_CERTIFICADO        NUMBER;
  2823|     V_PRDO               VARCHAR2(6);
  2824|     V_CODIGO_MODULO      VARCHAR2(2);
  2825|     V_CODIGO_SUCURSAL    VARCHAR2(5); -- := '2502';  DAP. 26/11/2012 MANTIS 11747
  2826|     V_CODIGO_COMPA�IA    VARCHAR2(2);
  2827|     V_SESION             VARCHAR2(5); 
  2828|     V_COBRAR             VARCHAR2(5); 
  2829|     V_CDGO_AMPRO_CP      VARCHAR2(5);
  2830|     V_CNCPTO_VLOR_CP     VARCHAR2(5);
  2831|     V_CDGO_AMPRO_CNON    VARCHAR2(5);
  2832|     V_CNCPTO_VLOR_CNON   VARCHAR2(5);
  2833|     V_SOLICITUD          VARCHAR2(20);
  2834|     V_POLIZA             NUMBER;
  2835|     V_CLASE_POLIZA       VARCHAR2(5);
  2836|     V_RAMO               VARCHAR2(5);
  2837|     V_VLOR_ANT           NUMBER(18,2);
  2838|     V_VLOR               NUMBER(18,2);
  2839|     V_NVO_VLOR_CP        NUMBER(18,2);
  2840|     V_NOVEDAD            VARCHAR2(5);
  2841|     V_RVL_CDGO_AMPRO     VARCHAR2(5);
  2842|     V_RVL_CNCPTO_VLOR    VARCHAR2(5);
  2843|     V_RVL_USRIO          VARCHAR2(100);
  2844|     V_TIPO_TASA_P        VARCHAR2(50);
  2845|     V_TASA_P             VARCHAR2(50);
  2846|     V_NOVEDAD_WEB        VARCHAR2(5);
  2847|     VLOR_ASGRDO_CP       NUMBER(18, 2);
  2848|     V_TIENE_IVA          VARCHAR2(5);
  2849|     V_VALOR_NETO         NUMBER(18, 2);
  2850|    
  2851| BEGIN
  2852|     /*
  2853|         Autor: Darwin Serrano
  2854|         Fecha de Creaci�n: 10/10/2022
  2855|         Objetivo: Aumentar automaticamente el valor del amparo de clausula penal cuando se haga un aumento del concepto de Canon de
  2856|                   Arrendamiento, el nuevo valor del amparo de clausula penal es el (nuevo valor del canon X 2).
  2857|     */
  2858|     IF P_NOVEDAD = '04' THEN -- Novedad de Aumentos
  2859|         V_SOLICITUD        := P_SOLICITUD;
  2860|         V_POLIZA           := P_POLIZA;
  2861|         V_CLASE_POLIZA     := P_CLASE_POLIZA;
  2862|         V_RAMO             := P_RAMO;
  2863|         V_CODIGO_SUCURSAL  := P_SUCURSAL;
  2864|         V_CODIGO_COMPA�IA  := P_COMPANIA;
  2865|         V_FECHA_NOVEDAD    := P_FECHA_NOVEDAD;
  2866|         V_CDGO_AMPRO_CP    := '13';--Amparo de Clausula Penal
  2867|         V_CNCPTO_VLOR_CP   := '32';--Concepto de Clausula Penal    
  2868|         V_CDGO_AMPRO_CNON  := '01';--Amparo de Canon de arrendamiento  
  2869|         V_CNCPTO_VLOR_CNON := '01';--Concepto de Canon de arrendamiento    
  2870|         V_VLOR_ANT         := P_VALOR_ANT;
  2871|         V_RVL_CDGO_AMPRO   := P_AMPARO;
  2872|         V_RVL_CNCPTO_VLOR  := P_CONCEPTO;
  2873|         V_CERTIFICADO      := P_CERTIFICADO;
  2874|         V_VLOR             := P_VALOR;--Valor nuevo del amparo de clausula penal (Valor del canon * 2)
  2875|         V_NOVEDAD          := P_NOVEDAD;--'04';--Codigo Novedad de Aumentos
  2876|         V_ENTRO            := 0;  
  2877|         V_CODIGO_MODULO    := P_MODULO;    
  2878|         V_MNSJE            := P_MENSAJE;
  2879|         V_RVL_USRIO        := P_USUARIO;    
  2880|         V_SESION           := P_CESION; 
  2881|         V_COBRAR           := P_COBRAR;
  2882|         V_PRDO             := P_PERIODO;
  2883|         V_TIPO_TASA_P      := P_TIPO_TASA_P;
  2884|         V_TASA_P           := P_TASA_P;
  2885|         V_NOVEDAD_WEB      := P_NOVEDAD_WEB;
  2886| 
  2887|         BEGIN
  2888|             SELECT 'S'
  2889|               INTO V_TNE_CNCPTO_CP
  2890|               FROM RSGOS_VGNTES_AVLOR
  2891|              WHERE RVL_NMRO_ITEM   = V_SOLICITUD
  2892|                AND RVL_CDGO_AMPRO  = V_CDGO_AMPRO_CP
  2893|                AND RVL_CNCPTO_VLOR = V_CNCPTO_VLOR_CP;
  2894|         EXCEPTION
  2895|             WHEN NO_DATA_FOUND THEN
  2896|                 V_TNE_CNCPTO_CP := 'N';
  2897|         END;
  2898|         
  2899|         IF V_TNE_CNCPTO_CP = 'S' THEN
  2900|         
  2901|             BEGIN
  2902|                 SELECT RVL_VLOR -- Valor asegurado del amaparo de clausula penal
  2903|                   INTO VLOR_ASGRDO_CP
  2904|                   FROM RSGOS_VGNTES_AVLOR
  2905|                   JOIN VLRES_PRDCTO ON VPR_RAM_CDGO    = RVL_RAM_CDGO 
  2906|                                    AND RVL_CNCPTO_VLOR = VPR_CDGO
  2907|                  WHERE RVL_NMRO_ITEM   = V_SOLICITUD
  2908|                    AND RVL_CDGO_AMPRO  = V_CDGO_AMPRO_CP 
  2909|                    AND RVL_CNCPTO_VLOR = V_CNCPTO_VLOR_CP
  2910|                    AND RVL_RAM_CDGO    = V_RAMO 
  2911|                    AND RVL_NMRO_PLZA   = V_POLIZA 
  2912|                    AND RVL_CLSE_PLZA   = V_CLASE_POLIZA; 
  2913|             EXCEPTION
  2914|                 WHEN OTHERS THEN
  2915|                     P_MENSAJE  := ' ERROR AL CONSULTAR VALOR ASEGURADO DEL AMPARO CLAUSULA PENAL. ';
  2916|                     RETURN;
  2917|             END;
  2918|             
  2919|             BEGIN
  2920|                 SELECT 'S' 
  2921|                   INTO V_TNE_CNCPTO_CNON 
  2922|                   FROM RSGOS_VGNTES_AVLOR
  2923|                  WHERE RVL_NMRO_ITEM   = V_SOLICITUD
  2924|                    AND RVL_CDGO_AMPRO  = V_CDGO_AMPRO_CNON
  2925|                    AND RVL_CNCPTO_VLOR = V_CNCPTO_VLOR_CNON;
  2926|             EXCEPTION
  2927|                 WHEN NO_DATA_FOUND THEN
  2928|                     V_TNE_CNCPTO_CNON := 'N';       
  2929|             END;
  2930|             
  2931|             IF V_TNE_CNCPTO_CNON = 'S' THEN
  2932|                 IF V_RVL_CDGO_AMPRO = V_CDGO_AMPRO_CNON AND V_RVL_CNCPTO_VLOR = V_CNCPTO_VLOR_CNON THEN
  2933|                     IF V_VLOR != V_VLOR_ANT THEN 
  2934|                         V_TIENE_IVA := PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL (L_SOLICITUD => V_SOLICITUD,
  2935|                                                                                 L_AMPARO    => V_CDGO_AMPRO_CP);
  2936|                         IF V_TIENE_IVA = 'S' THEN
  2937|                             -- Calcula y Retorna el valor sin iva
  2938|                             PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA(L_IVA       => PKG_OPERACION.FUN_VALOR_IVA,
  2939|                                                                     L_VALOR     => V_VLOR,
  2940|                                                                     L_RESULTADO => V_VALOR_NETO);   
  2941| 
  2942|                             -- Valor asegurado para destino Comercio SI incluye IVA: Valor calculado en pesos: ((valor del canon asegurado / 1.(valor del IVA actual) X2)
  2943|                             V_NVO_VLOR_CP := (V_VALOR_NETO) * 2;
  2944|                          ELSE
  2945|                             -- Valor asegurado para destino Comercio si NO incluye IVA: Valor calculado en pesos: (valor del canon asegurado x 2)
  2946|                             V_NVO_VLOR_CP := V_VLOR * 2;
  2947|                          END IF;
  2948|       
  2949|                         BEGIN
  2950|                           PKG_OPERACION.PRC_NOVEDADES(SOLICITUD     => V_SOLICITUD,
  2951|                                                       POLIZA        => V_POLIZA,
  2952|                                                       CLASE_POLIZA  => V_CLASE_POLIZA,
  2953|                                                       RAMO          => V_RAMO,
  2954|                                                       SUCURSAL      => V_CODIGO_SUCURSAL,
  2955|                                                       COMPANIA      => V_CODIGO_COMPA�IA,
  2956|                                                       FECHA_NOVEDAD => V_FECHA_NOVEDAD,
  2957|                                                       AMPARO        => V_CDGO_AMPRO_CP,
  2958|                                                       CONCEPTO      => V_CNCPTO_VLOR_CP,
  2959|                                                       VALOR_ANT     => VLOR_ASGRDO_CP,
  2960|                                                       CERTIFICADO   => V_CERTIFICADO,
  2961|                                                       VALOR         => ROUND(V_NVO_VLOR_CP),
  2962|                                                       NOVEDAD       => V_NOVEDAD,
  2963|                                                       ENTRO         => V_ENTRO,
  2964|                                                       MODULO        => V_CODIGO_MODULO,
  2965|                                                       MENSAJE       => V_MNSJE,
  2966|                                                       USUARIO       => V_RVL_USRIO,
  2967|                                                       CESION        => V_SESION,
  2968|                                                       COBRAR        => V_COBRAR,
  2969|                                                       PERIODO       => V_PRDO,
  2970|                                                       TIPO_TASA_P   => V_TIPO_TASA_P,
  2971|                                                       TASA_P        => V_TASA_P,
  2972|                                                       P_NOVEDAD_WEB => V_NOVEDAD_WEB);
  2973|                                                           
  2974|                             IF V_MNSJE IS NOT NULL THEN
  2975|                                 P_MENSAJE := V_MNSJE;
  2976|                             END IF; 
  2977|                             P_RLZO_AMNTO_CP := 'S';
  2978|                         END; 
  2979|                     END IF;
  2980|                 END IF;
  2981|             END IF;
  2982|         END IF;
  2983|     END IF;       
  2984| END PRC_RLZAR_AMNTO_CP;  
