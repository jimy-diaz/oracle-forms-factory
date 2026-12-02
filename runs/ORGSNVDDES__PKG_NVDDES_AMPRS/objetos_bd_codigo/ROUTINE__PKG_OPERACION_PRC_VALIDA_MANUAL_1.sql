-- Packages/PKG_OPERACION.pkb, líneas 2799-5106
  2799|   PROCEDURE PRC_VALIDA_MANUAL(AUTOMATICO         VARCHAR2,
  2800|                               TIPO_NOVEDAD       VARCHAR2,
  2801|                               NMRO_SLCTUD        NUMBER,
  2802|                               NMRO_POLIZA        NUMBER,
  2803|                               CLASE_POLIZA       VARCHAR2,
  2804|                               RAMO               VARCHAR2,
  2805|                               AMPARO             VARCHAR2,
  2806|                               FECHA_NOVEDAD      DATE,
  2807|                               CERTIFICADO        IN OUT NUMBER,
  2808|                               CONCEPTO           VARCHAR2,
  2809|                               VALOR              NUMBER,
  2810|                               COMPANIA           VARCHAR2,
  2811|                               SUCURSAL           VARCHAR2,
  2812|                               TIPO_AMPARO        VARCHAR2,
  2813|                               RESULTADO          OUT NUMBER,
  2814|                               MENSAJE            IN OUT VARCHAR2,
  2815|                               MODULO             IN VARCHAR2,
  2816|                               USUARIO            IN VARCHAR2,
  2817|                               MENSAJE_INF        IN OUT VARCHAR2,
  2818|                               TTAL_ASGRADO       NUMBER,
  2819|                               P_NOVEDAD_WEB      VARCHAR2,
  2820|                               P_DESTINO_INMUEBLE VARCHAR2,
  2821|                               P_DVSION_POLITICA  NUMBER,
  2822|                               P_SINPRIMA         VARCHAR2,
  2823|                               P_IVA              VARCHAR2 ,
  2824|                               P_TA_EXCEPCIONES   IN TA_EXCEPCIONES) IS
  2825| 
  2826| 
  2827| 
  2828|     Solicitud         slctdes_estdios.ses_nmro%type;
  2829|     Aprobacion        Number(6) := 0;
  2830|     Fechnvdad         date;
  2831|     fecha             date;
  2832|     FECHA_INGRESO     DATE;
  2833|     canon_mnmo        Number(18, 2);
  2834|     minimo            Number(18, 2);
  2835|     Juridico          Number(1);
  2836|     Retiro            Number(1);
  2837|     dias_maximo       NUMBER(6);
  2838|     Aumento           Number(18, 2) := 0;
  2839|     Parametro         Number(18, 2);
  2840|     Porcentaje        Number(18, 2);
  2841|     Varia_Canon       Number(6, 2);
  2842|     Varia_Cuota       Number(6, 2);
  2843|     EXISTE            NUMBER;
  2844|     Canon             rsgos_vgntes_avlor.rvl_vlor%type;
  2845|     Cuota             rsgos_vgntes_avlor.rvl_vlor%type;
  2846|     Canon_Anterior    rsgos_vgntes_avlor.rvl_vlor%type;
  2847|     Ingreso           Number(6);
  2848|     Meses             Number(6);
  2849|     Retirado          Number(10);
  2850|     Dias              Number(6);
  2851|     mensajes          VARCHAR2(1000);
  2852|     nov               VARCHAR2(2);
  2853|     NIT               NUMBER;
  2854|     fecha_nov         DATE;
  2855|     FCHA_PAGO_TOTAL   DATE;
  2856|     cod_amparo        varchar2(2);
  2857|     FECHA_ACTUAL      DATE;
  2858|     vlor              number(18, 2);
  2859|     PERIODO           VARCHAR2(6);
  2860|     FECHA_VIGENCIA    DATE;
  2861|     TIPO_SOLICITUD    SLCTDES_ESTDIOS.SES_TPO_SLCTUD%TYPE;
  2862|     N_SOLICITUD       NUMBER;
  2863|     PRIMER            VARCHAR2(10);
  2864|     FECHA_RES         DATE;
  2865|     PRIMER_DIA        DATE;
  2866|     V_FECHA_TEMP      DATE;
  2867|     ULTIMO_DIA        DATE;
  2868|     V_SOLICITUD       NUMBER;
  2869|     VALOR_ANT         NUMBER;
  2870|     fech              DATE;
  2871|     reg               NUMBER(1);
  2872|     permiso           varchar2(1);
  2873|         existe_siniestro_ab_reingreso  number;
  2874|     FECHA_BASICO      DATE;
  2875|     V_VALOR           PRMTROS.PAR_VLOR1%TYPE;
  2876|     V_AMPARO          AMPROS_PRDCTO.APR_REQUIERE_AMPARO%TYPE;
  2877|     PERIODO_CERTIFICADO VARCHAR2(6);
  2878|     MAX_RESULTADO       NUMBER;
  2879|     EXTRACTO            NUMBER;
  2880|     V_EXISTE_RETIRO     VARCHAR2(2) := NULL;
  2881|     V_TOTAL_ANTERIOR    NUMBER;
  2882|     IVA_COMERCIAL       NUMBER;
  2883|     v_max_asegurado     NUMBER;
  2884|     V_VALOR_HASTA       NUMBER;
  2885|     TEMP                NUMBER;
  2886|     VALOR_MAXIMO_INGRESO NUMBER;
  2887|     valor_max_cambios    NUMBER;
  2888|     cuota_ingreso        NUMBER;
  2889|     V_MAX_CUOTA          NUMBER;
  2890|     V_FECHA_INGRESO      DATE;
  2891|     Estado_Cierre        varchar2(1);
  2892|     CONTADOR_CERTIFICADOS NUMBER;
  2893|     flag_omitir_excepcion NUMBER(1) :=0;
  2894|     destinacion_sol      VARCHAR2(10);
  2895|     V_TPO_INM            VARCHAR2(2);
  2896|     V_POLIZA_SIMON       NUMBER;
  2897|     V_FECHA_INI          DATE;
  2898|     PI_TA_EXCEPCIONES TA_EXCEPCIONES;
  2899|     V_TPO_PLZA        PLZAS.POL_TPOPLZA%TYPE;
  2900|     V_VALOR_CANON RSGOS_VGNTES_AVLOR.RVL_VLOR%TYPE;
  2901|     FCHA_ING_AMP_BASICO    RSGOS_VGNTES_NVDDES.RIVN_FCHA_NVDAD%TYPE;
  2902|     V_MESES                PRMTROS.PAR_VLOR2%TYPE;
  2903| 
  2904|   BEGIN
  2905|     V_EXISTE_RETIRO := 'N'; -- para validar solicitud de ingreso si retiro ya hecho. GCHL 24/09/2013.
  2906| 
  2907|     -- Revisa si existen excepciones a saltar
  2908|     IF(P_TA_EXCEPCIONES IS NULL) THEN
  2909|       PI_TA_EXCEPCIONES := TA_EXCEPCIONES();
  2910|     ELSE
  2911|       PI_TA_EXCEPCIONES := P_TA_EXCEPCIONES;
  2912|     END IF;
  2913|     
  2914|     
  2915| -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  2916| -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  2917| -- Proyecto Optimizacion Poliza Invidual - SAI
  2918| -- %author Ing. Luis Felipe Santander - lsantander@asesoftware.com
  2919| -- Solucion del siguiente Error: Historia de Usuario 48
  2920| -- "No se puede realizar el retiro al seguro. LA FECHA DE INGRESO DEL RIESGO ES ANTERIOR A LA FECHA DE VIGENCIA DE LA POLIZA ORA-0000: normal, successful completion"
  2921| 
  2922| -- Fecha      - Autor                       - Rev.  - Cambios
  2923| -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  2924| -- 07/04/2022 - Felipe Santander (Asesoftware) - 1.0   - Se crea variable V_TPO_PLZA y condicion IF TIPO_NOVEDAD != '02' AND  V_TPO_PLZA != 'I' THEN, ya que para el producto SAI no aplica la condici�n que la fecha de novedad sea menor a la fecha inicial o fecha_vigencia .
  2925| 
  2926|     
  2927|     
  2928| 
  2929|     BEGIN
  2930|       SELECT POL_FCHA_DSDE_ACTUAL, POL_POLIZA_SIMON, POL_FCHA_DSDE_INCIAL, POL_TPOPLZA
  2931|         INTO FECHA_VIGENCIA, V_POLIZA_SIMON,V_FECHA_INI, V_TPO_PLZA
  2932|         FROM PLZAS
  2933|        WHERE POL_NMRO_PLZA = NMRO_POLIZA
  2934|          AND POL_CDGO_CLSE = CLASE_POLIZA
  2935|          AND POL_RAM_CDGO = RAMO;
  2936|          
  2937|       
  2938|       
  2939|      IF TIPO_NOVEDAD != '02' OR  V_TPO_PLZA != 'I' THEN
  2940|             IF NVL(V_POLIZA_SIMON,0) = 0 THEN        
  2941|               IF FECHA_NOVEDAD < FECHA_VIGENCIA THEN
  2942|                 RESULTADO := 60;
  2943|                 RETURN;
  2944|               END IF;
  2945|             ELSE
  2946|               IF FECHA_NOVEDAD < V_FECHA_INI THEN
  2947|                 RESULTADO := 60;
  2948|                 RETURN;
  2949|               END IF;
  2950|             END IF;
  2951|       END IF;
  2952|       
  2953|       
  2954|     EXCEPTION
  2955|       WHEN NO_DATA_FOUND THEN
  2956|         MENSAJE :=  'NO ENCONTRO POLIZA PARA VIGENCIA INICIAL';
  2957|         RETURN;
  2958|     END;
  2959| 
  2960|     PERIODO := BUSCAR_PERIODO(MENSAJES);
  2961|     IF MENSAJES IS NOT NULL THEN
  2962|       MENSAJE := MENSAJES;
  2963|       RETURN;
  2964|     END IF;
  2965|     PRIMER     := '01' || PERIODO;
  2966|     PRIMER_DIA := TO_DATE(PRIMER, 'DDMMYYYY');
  2967|     ULTIMO_DIA := LAST_DAY(PRIMER_DIA);
  2968|     --DIAS_MES   := TO_NUMBER(TO_CHAR(ULTIMO_DIA, 'DD'));
  2969| 
  2970|     BEGIN
  2971|       BUSCAR_CERTIFICADO(NMRO_POLIZA,CLASE_POLIZA,RAMO,CERTIFICADO);
  2972| 
  2973|       IF CERTIFICADO IS NULL OR CERTIFICADO = 0 THEN
  2974| 
  2975|          BEGIN
  2976|            SELECT CER_SEQ.NEXTVAL INTO CERTIFICADO
  2977|              FROM DUAL;
  2978|            /*TRAE EL NUMERO QUE DEBE SALIR EN EL EXTRACTO DE CUENTA*/
  2979|            BEGIN
  2980|              SELECT CSE_NMRO_EXTRCTO INTO EXTRACTO
  2981|               FROM CNSCTVOS_EXTRCTOS;
  2982|            EXCEPTION
  2983|              WHEN NO_DATA_FOUND THEN
  2984|                 MENSAJE := 'NO EXISTE NUMERACION PARA LOS EXTRACTOS';
  2985|                 RETURN;
  2986|              WHEN OTHERS THEN
  2987|                 MENSAJE := 'ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS';
  2988|                 RETURN;
  2989|             END;
  2990|           END;
  2991|           BEGIN
  2992| --  BICC - 27/11/2015 -- MAN-39134 -- Para tener en cta que si ya se cerro el mes del sysdate, genere el certif. en el siguiente mes
  2993|              begin
  2994|                Select t.fpg_estdo
  2995|                  Into Estado_Cierre
  2996|                  From fchas_pgo t
  2997|                 Where t.fpg_fcha_pgo between to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy')
  2998|                                          and last_day(sysdate)
  2999|                   And t.marca_cierre_oprcion = 'S';
  3000|              exception
  3001|            when others then
  3002|                  estado_cierre := 'X';
  3003|              end;
  3004|        If Estado_Cierre = 'V' Then
  3005|           periodo := to_char(sysdate, 'mmyyyy');
  3006|              Else
  3007|           periodo := TO_CHAR(add_months(to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy'), 1),'MMYYYY');
  3008|              End If;
  3009| --  BICC
  3010|   --  Mantis 44368.  Evitar generar doble certificado en casos en que la p�iza es nueva
  3011| --  FERR.
  3012| --  Junio 2/2016
  3013| 
  3014|            SELECT COUNT (1)
  3015|              INTO CONTADOR_CERTIFICADOS
  3016|              FROM CRTFCDOS C
  3017|             WHERE C.CER_NMRO_PLZA         = NMRO_POLIZA
  3018|               AND C.CER_CLSE_PLZA         = CLASE_POLIZA
  3019|               AND C.CER_RAM_CDGO          = RAMO
  3020|               AND C.CER_FCHA_DSDE_ACTUAL  = TO_DATE('01'||PERIODO,'DDMMYYYY');
  3021| 
  3022| --  Mantis 44368.  Evitar generar doble certificado en casos en que la p�iza es nueva.
  3023| --  FERR.
  3024| --  Junio 2/2016
  3025|               IF CONTADOR_CERTIFICADOS = 0  THEN
  3026| 
  3027|                  INSERT INTO CRTFCDOS
  3028|                  SELECT CERTIFICADO, POL_NMRO_PLZA,POL_CDGO_CLSE,POL_RAM_CDGO,POL_CLSE_CRTFCDO,
  3029|                         POL_CDGO_CIASGRO,POL_CDGO_MNDA,'1',POL_PRS_NMRO_IDNTFCCION,
  3030|                         POL_PRS_TPO_IDNTFCCION,30,LAST_DAY(TO_DATE('01'||PERIODO,'DDMMYYYY')),
  3031|                         SYSDATE,TO_DATE('01'||PERIODO,'DDMMYYYY'),POL_TPO_PRDCCION,'00',
  3032|                         POL_CMBIO,100,100,POL_PRCNTJE_IVA,POL_PRCNTJE_CMSION,'I',
  3033|                         POL_GSTOS_EXPDCION,POL_VLOR_CMSION,POL_VLOR_PRMA_NTA,
  3034|                         POL_VLOR_PRMA_TTAL,0,POL_VLO_ASEGRBLE,POL_VLOR_IVA,USUARIO,
  3035|                         0,0,SYSDATE,0,0,NULL,TO_DATE('01'||PERIODO,'DDMMYYYY'),POL_VLOR_PRMA_TTAL
  3036|                         FROM PLZAS
  3037|                   WHERE POL_NMRO_PLZA = NMRO_POLIZA
  3038|                     AND POL_CDGO_CLSE =  CLASE_POLIZA
  3039|                     AND POL_RAM_CDGO  = RAMO;
  3040|               END IF;
  3041|            EXCEPTION
  3042|              WHEN DUP_VAL_ON_INDEX THEN
  3043|                null;
  3044|              WHEN OTHERS THEN
  3045|                RAISE_APPLICATION_ERROR(-20501,'Error al insertar el certificado de la p�liza '||sqlerrm);
  3046|             END;
  3047| 
  3048|        END IF;
  3049|     EXCEPTION
  3050|       WHEN OTHERS THEN
  3051|         MENSAJE := 'ERROR BUSCANDO EL CERTIFICADO';
  3052|     END;
  3053| 
  3054|     IF CERTIFICADO IS NULL THEN
  3055|       RAISE_APPLICATION_ERROR(-20501,'ERROR BUSCANDO EL CERTIFICADO');
  3056| 
  3057|     END IF;
  3058| 
  3059|     BEGIN
  3060|         SELECT TO_CHAR(C.CER_FCHA_DSDE_ACTUAL,'MMYYYY')
  3061|           INTO PERIODO_CERTIFICADO
  3062|           FROM CRTFCDOS C
  3063|          WHERE C.CER_NMRO_CRTFCDO= CERTIFICADO;
  3064|    EXCEPTION
  3065|       WHEN OTHERS THEN
  3066|        PERIODO_CERTIFICADO := PERIODO;
  3067| --        RAISE_APPLICATION_ERROR(-20501,'ERROR BUSCANDO EL CERTIFICADO');
  3068|     END;
  3069| 
  3070|     Begin
  3071|       Select par_vlor2
  3072|         into ingreso
  3073|         from Prmtros
  3074|        where par_cdgo = '2'
  3075|          and par_mdlo = '2'
  3076|          and par_vlor1 = 2
  3077|          and par_suc_cdgo = SUCURSAL
  3078|          and par_suc_cia_cdgo = COMPANIA;
  3079|     Exception
  3080|       when no_data_found Then
  3081|         IF P_NOVEDAD_WEB = 'N' THEN
  3082|           RESULTADO := 87;
  3083|           RETURN;
  3084|         ELSE
  3085|           RESULTADO := 79;
  3086|           RETURN;
  3087|         END IF;
  3088|         return;
  3089|     End;
  3090| 
  3091|    -- se inlcuye para cumplir con las validaciones que se hablaron en la reuni�n
  3092|    -- con el libertador del 01/03/2013. sppc.
  3093|     Begin
  3094|       Select par_vlor2
  3095|         into MAX_RESULTADO
  3096|         from Prmtros
  3097|        where par_cdgo = '2'
  3098|          and par_mdlo = '2'
  3099|          and par_vlor1 = 12
  3100|          and par_suc_cdgo = SUCURSAL
  3101|          and par_suc_cia_cdgo = COMPANIA;
  3102|     Exception
  3103|       when no_data_found Then
  3104|         IF P_NOVEDAD_WEB = 'N' THEN
  3105|           RESULTADO := 87;
  3106|           RETURN;
  3107|         ELSE
  3108|           RESULTADO := 79;
  3109|           RETURN;
  3110|         END IF;
  3111|         return;
  3112|     End;
  3113| 
  3114| 
  3115|     -- Ingreso
  3116| 
  3117|     If TIPO_NOVEDAD = '01' Then
  3118|       -- GGM. 10/09/2013 - Mantis # 19369 validaci�n opara que no se puede ingresar un riesgo cuando ya no han retirado
  3119|       IF P_NOVEDAD_WEB = 'S' THEN
  3120|         BEGIN -- GCHL. 24/09/2013. se pasa la funcionalidad de Gloria a una funci�n para ser llamada tambien en la web.
  3121|           V_EXISTE_RETIRO := PKG_OPERACION.FUN_TIENE_RETIRO(NMRO_SLCTUD, '02', AMPARO);
  3122| 
  3123|           EXCEPTION WHEN OTHERS THEN
  3124|                            V_EXISTE_RETIRO := 'S'; -- si falla, es mejor que detenga al usuario.
  3125|         END;
  3126| 
  3127|         --raise_application_error(-20520,'V_EXISTE_RETIRO: '||V_EXISTE_RETIRO||' - '||NMRO_SLCTUD||' - '||AMPARO);
  3128|         IF UPPER(V_EXISTE_RETIRO) = UPPER('S') THEN -- si tiene retiro la solictud/amparo a ingresar.
  3129|           RESULTADO := 41;
  3130|           RETURN; -- sale del procedimiento y no deja hacer nada.
  3131|         END IF;
  3132| 
  3133|         /*SELECT COUNT(8)
  3134|           INTO EXISTE_RETIRO
  3135|           FROM RSGOS_RCBOS_NVDAD
  3136|          WHERE REN_NMRO_ITEM = NMRO_SLCTUD
  3137|          -- Mantis 19369 no se tiene en cuenta el per�odo
  3138|          -- AND TO_CHAR(REN_FCHA_MDFCCION,'MMYYYY') = PERIODO
  3139|            AND REN_TPO_NVDAD = '02'
  3140|            AND REN_CDGO_AMPRO = AMPARO
  3141|            AND NOT EXISTS (SELECT * FROM RSGOS_VGNTES
  3142|                             WHERE RVI_NMRO_ITEM = REN_NMRO_ITEM);
  3143|         IF NVL(EXISTE_RETIRO,0) > 0 THEN
  3144|           RESULTADO := 45;
  3145|           RETURN;
  3146|         END IF;*/
  3147|       END IF;
  3148| 
  3149|       IF CONCEPTO IN ( '01') THEN
  3150|         IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  3151|           Resultado := 29;
  3152|           Return;
  3153|         END IF;
  3154|       END IF;
  3155| 
  3156|       Juridico := NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO);
  3157|       If Juridico = 1 Then
  3158|         IF P_NOVEDAD_WEB = 'N' THEN
  3159|           IF CONCEPTO = 32 THEN
  3160|                 RESULTADO := 108;
  3161|                 RETURN;
  3162|           ELSE
  3163|                 RESULTADO := 6;
  3164|                 RETURN;
  3165|           END IF;
  3166|         ELSE
  3167|         IF P_NOVEDAD_WEB = 'N' THEN 
  3168|               RESULTADO := 74;
  3169|               RETURN;
  3170|         END IF;  
  3171|           
  3172|         END IF;
  3173|       END IF;
  3174| 
  3175|       -- Debe validar primero si las reglas de hogar para que no permita seguir la novedad
  3176|       IF TIPO_AMPARO = 'A' Then
  3177|         IF FUN_TRFCION_EXTERNA(AMPARO,RAMO) = 'S' THEN
  3178|           IF FUN_ANEXO_HOGAR(NMRO_POLIZA) = 'N'THEN
  3179|             RESULTADO := 70;
  3180|             RETURN;
  3181|           END IF;
  3182| 
  3183|           IF FUN_SERVICIO_ASISTENCIA(P_DVSION_POLITICA) = 'N'THEN
  3184|             RESULTADO := 71;
  3185|             RETURN;
  3186|           END IF;
  3187| 
  3188|           -- MANTIS 65257  GGM. 14/06/2018 POR CAMBIO DE INQUILINO HAY QUE CONSULTAR LA SOLICITUD DE ANALISIS
  3189|           BEGIN
  3190|             SELECT ARR_SES_NMRO 
  3191|               INTO V_SOLICITUD
  3192|               FROM ARRNDTRIOS
  3193|              WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  3194|           EXCEPTION 
  3195|             WHEN OTHERS THEN
  3196|               V_SOLICITUD := NMRO_SLCTUD;
  3197|           END;
  3198|           
  3199|           BEGIN
  3200|             SELECT SE.SES_TPO_INMBLE
  3201|               INTO V_TPO_INM
  3202|               FROM SLCTDES_ESTDIOS SE
  3203|              WHERE SES_NMRO = V_SOLICITUD;
  3204|           EXCEPTION 
  3205|             WHEN OTHERS THEN
  3206|             V_TPO_INM := 'X';
  3207|           END;
  3208|           
  3209|           IF P_DESTINO_INMUEBLE != 'V' THEN
  3210|             IF P_DESTINO_INMUEBLE = 'C' AND V_TPO_INM IN ('L','O')  THEN
  3211|               RESULTADO := NULL;
  3212|             ELSE
  3213|               RESULTADO := 69;
  3214|               RETURN;
  3215|             END IF;
  3216|           END IF;
  3217| 
  3218|           IF TO_CHAR(FECHA_NOVEDAD,'MMYYYY') != PERIODO_CERTIFICADO THEN
  3219|             RESULTADO := 73;
  3220|             RETURN;
  3221|           END IF;
  3222| 
  3223| 
  3224|           --
  3225|           BEGIN
  3226|             SELECT SES_TPO_SLCTUD
  3227|               INTO TIPO_SOLICITUD
  3228|               FROM SLCTDES_ESTDIOS
  3229|              WHERE SES_NMRO = NMRO_SLCTUD;
  3230|           EXCEPTION
  3231|             WHEN NO_DATA_FOUND THEN
  3232|               BEGIN
  3233|                 SELECT ARR_SES_NMRO
  3234|                   INTO N_SOLICITUD
  3235|                   FROM ARRNDTRIOS
  3236|                  WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  3237| 
  3238|                 BEGIN
  3239|                   SELECT SES_TPO_SLCTUD
  3240|                     INTO TIPO_SOLICITUD
  3241|                     FROM SLCTDES_ESTDIOS
  3242|                    WHERE SES_NMRO = N_SOLICITUD;
  3243|                 EXCEPTION
  3244|                   WHEN NO_DATA_FOUND THEN
  3245|                     RESULTADO := 75;
  3246|                     RETURN;
  3247|                 END;
  3248|               EXCEPTION
  3249|                 WHEN NO_DATA_FOUND THEN
  3250|                   RESULTADO := 75;
  3251|                   RETURN;
  3252|               END;
  3253|           END;
  3254| 
  3255|           IF TIPO_SOLICITUD IN ('IN','IP') THEN
  3256|             V_VALOR := 11;
  3257|           ELSE
  3258|             V_VALOR := 10;
  3259|           END IF;
  3260| 
  3261|           IF FUN_MESES_HOGAR(MODULO,SUCURSAL,COMPANIA,V_VALOR) IS NOT NULL THEN
  3262|             FECHA_INGRESO := FECHA_INGRESO_SEG(NMRO_SLCTUD,NMRO_POLIZA,CLASE_POLIZA,RAMO,'01');
  3263|             IF FECHA_INGRESO IS NOT NULL THEN
  3264|               V_FECHA_TEMP := ADD_MONTHS(FECHA_INGRESO,FUN_MESES_HOGAR(MODULO,SUCURSAL,COMPANIA,V_VALOR));
  3265|               IF TRUNC(FECHA_NOVEDAD) < TRUNC(V_FECHA_TEMP) THEN
  3266|                 RESULTADO := 72;
  3267|                 RETURN;
  3268|               END IF;
  3269|             ELSE
  3270|               RESULTADO := 76;
  3271|               RETURN;
  3272|             END IF;
  3273|           ELSE
  3274|             IF P_NOVEDAD_WEB = 'N' THEN
  3275|               RESULTADO := 77;
  3276|               RETURN;
  3277|             ELSE
  3278|               RESULTADO := 88;
  3279|               RETURN;
  3280|             END IF;
  3281|           END IF;
  3282|         END IF;
  3283|       END IF;
  3284| 
  3285|       -- VERIFICA SI LA SOLICITUD SE ENCUENTRA APROBADA
  3286|       Begin
  3287|         select max(rea_fcha_rsltdo)
  3288|           into fech
  3289|           from rsltdos_arrndtrios
  3290|          where rea_nmro_slctud = NMRO_SLCTUD;
  3291|         If fech is not null then
  3292|           begin
  3293|             select 1
  3294|               into aprobacion
  3295|               from rsltdos_arrndtrios, rsltdo_estdio
  3296|              where rea_nmro_slctud = nmro_slctud
  3297|                and rea_fcha_rsltdo = fech
  3298|                and rea_tpo_rsltdo = 'D'
  3299|                and ret_nmro_slctud = nmro_slctud
  3300|                and ret_fcha_rsltdo = fech
  3301|                and ret_cdgo_rsltdo IN ('01', '70', '71');
  3302|           exception
  3303|             when no_data_found then
  3304|               prc_validar_anulado(nmro_slctud,
  3305|                                   tipo_amparo,
  3306|                                   amparo,
  3307|                                   aprobacion,
  3308|                                   resultado);
  3309|               if aprobacion = 1 or resultado > 0 then
  3310|                 return;
  3311|               End if;
  3312|             when too_many_rows then
  3313|               if tipo_amparo = 'B' then
  3314|                 aprobacion := 1;
  3315|               else
  3316|                 IF P_NOVEDAD_WEB = 'S' THEN
  3317|                   IF AMPARO = '04' THEN
  3318|                     RESULTADO := 48;
  3319|                     RETURN;
  3320|                   ELSE
  3321|                     APROBACION := 1;
  3322|                   END IF;
  3323|                 ELSE
  3324|                   APROBACION := 1;
  3325|                 END IF;
  3326|               end if;
  3327|           end;
  3328|         else
  3329|           resultado := 8;
  3330|           return;
  3331|         End if;
  3332|       Exception
  3333|         when no_data_found then
  3334|           aprobacion := 0;
  3335|           resultado  := 8;
  3336|           return;
  3337|       End;
  3338| 
  3339|       IF TIPO_AMPARO = 'B' THEN
  3340|         -- Verifica si sobrepasa el tiempo para el ingreso
  3341|         IF CONCEPTO = '01' THEN
  3342|           BEGIN
  3343|             SELECT MAX(RET_FCHA_RSLTDO)
  3344|               INTO FECHA_RES
  3345|               FROM RSLTDO_ESTDIO
  3346|              WHERE RET_NMRO_SLCTUD = NMRO_SLCTUD;
  3347|           EXCEPTION
  3348|             WHEN NO_DATA_FOUND THEN
  3349|               RAISE_APPLICATION_ERROR(-20505,'ERROR CONSULTANDO EL RESULTADO DE LA SOLICITUD ');
  3350|           END;
  3351| 
  3352|           -- GCHL 15102014. Mantis 30279,
  3353|           -- se quita el round para que tome exactamente los d�as entre el dia de ingreso y la fecha de resultado.
  3354|           /*IF ROUND(MONTHS_BETWEEN(SYSDATE, FECHA_RES), 0) > INGRESO / 30 THEN
  3355|             RESULTADO := 68;
  3356|             RETURN;
  3357|           END IF;*/
  3358|           --IF MONTHS_BETWEEN(SYSDATE, FECHA_RES) > (INGRESO / 30) THEN -- meses exacto del 17/07 al 17/09...
  3359|           IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3360|               FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3361|                 IF(PI_TA_EXCEPCIONES(i) = '68') THEN
  3362|                   flag_omitir_excepcion := 1;
  3363|                 END IF;
  3364|               END LOOP;
  3365|           END IF;
  3366|           IF (TRUNC(FECHA_RES + INGRESO) < TRUNC(SYSDATE)) AND flag_omitir_excepcion = 0 THEN
  3367|             RESULTADO := 68;
  3368|             RETURN;
  3369|           END IF;
  3370|           flag_omitir_excepcion := 0;
  3371|         END IF;
  3372| 
  3373|        -- se habilita nuevamente pues se hab�a tomado una validaci�n
  3374|        -- incorrecta 04/03/2013. sppc.
  3375|         IF P_NOVEDAD_WEB != 'S' THEN  ---DAP. Mantis 14838
  3376|           IF FECHA_NOVEDAD < FECHA_RES THEN
  3377|             RESULTADO := 92;
  3378|             RETURN;
  3379|           END IF;
  3380|         ELSE  --DAP. Validaci�n Mantis 14838 basado en los datos del sistema.
  3381|            IF TO_NUMBER(TO_CHAR(FECHA_NOVEDAD,'YYYYMM')) <
  3382|               TO_NUMBER(TO_CHAR(FECHA_RES,'YYYYMM')) THEN
  3383|               RESULTADO := 92;
  3384|               RETURN;
  3385|            END IF;
  3386|         END IF;
  3387| 
  3388|       -- se inlcuye para cumplir con las validaciones que se hablaron en la reuni�n
  3389|        -- con el libertador del 01/03/2013. sppc.
  3390|         IF ADD_MONTHS(SYSDATE,MAX_RESULTADO*-1) > FECHA_RES  THEN
  3391|           RESULTADO := 93;
  3392|           RETURN;
  3393|         END IF;
  3394| 
  3395|         IF CONCEPTO = '02' THEN
  3396|           Begin
  3397|             Select RVL_CDGO_AMPRO, RVL_VLOR
  3398|               into cod_amparo, vlor
  3399|               from rsgos_vgntes_avlor
  3400|              where RVL_CDGO_AMPRO = amparo
  3401|                and RVL_NMRO_ITEM = nmro_slctud
  3402|                and RVL_NMRO_PLZA = nmro_poliza
  3403|                and RVL_CLSE_PLZA = clase_poliza
  3404|                and RVL_RAM_CDGO = ramo
  3405|                and RVL_CNCPTO_VLOR = '01';
  3406|           Exception
  3407|             When no_data_found then
  3408|               resultado := 27;
  3409|               return;
  3410|             when too_many_rows then
  3411|              RAISE_APPLICATION_ERROR(-20507,SQLERRM);
  3412|             when others then
  3413|               RAISE_APPLICATION_ERROR(-20508,SQLERRM);
  3414|           end;
  3415|         ELSE
  3416|           IF CONCEPTO != '31' THEN
  3417|             Begin
  3418|               Select rivn_tpo_nvdad, rivn_fcha_nvdad
  3419|                 into nov, fecha_nov
  3420|                 from rsgos_vgntes_nvddes
  3421|                where rivn_nmro_item = NMRO_SLCTUD
  3422|                  and rivn_clse_plza = CLASE_POLIZA
  3423|                  and rivn_ram_cdgo = RAMO
  3424|                  and rivn_cdgo_ampro = AMPARO
  3425|                  and rivn_tpo_nvdad = TIPO_NOVEDAD;
  3426|               If nov = TIPO_NOVEDAD then
  3427|                 resultado := 21;
  3428|                 return;
  3429|               End if;
  3430|             Exception
  3431|               When no_data_found then
  3432|                 begin
  3433|                  select 1
  3434|                     into reg
  3435|                     from rsgos_vgntes_ampro
  3436|                    where rva_cdgo_ampro = amparo
  3437|                      and rva_ram_cdgo = ramo
  3438|                      and rva_nmro_item = NMRO_SLCTUD
  3439|                      and rva_clse_plza = clase_POLIZA;
  3440|                   if reg = 1 then
  3441|                     resultado := 21;
  3442|                     return;
  3443|                   end if;
  3444|                 exception
  3445|                   when no_data_found then
  3446|                     null;
  3447|                 end;
  3448|             End;
  3449|           END IF;
  3450|         END IF;
  3451|         If aprobacion = 0 Then
  3452|           Resultado := 8;
  3453|           Return;
  3454|         Else
  3455|           BEGIN
  3456|             SELECT ARR_SES_NMRO
  3457|               INTO solicitud
  3458|               FROM ARRNDTRIOS
  3459|              WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  3460|           EXCEPTION
  3461|             WHEN NO_DATA_FOUND THEN
  3462|               RESULTADO := 75;
  3463|               RETURN;
  3464|           END;
  3465| 
  3466|           Begin
  3467|             Select ses_cnon_arrndmnto, ses_cta_admnstrcion
  3468|               into canon, cuota
  3469|               from Slctdes_Estdios
  3470|              where ses_nmro = SOLICITUD
  3471|                and ses_clse_plza = CLASE_POLIZA
  3472|                and ses_ram_cdgo = RAMO;
  3473|           Exception
  3474|             when no_data_found Then
  3475|                 RESULTADO := 75;
  3476|               return;
  3477|           End;
  3478| 
  3479| 
  3480|           Begin
  3481|             Select par_vlor2
  3482|               into varia_canon
  3483|               from Prmtros
  3484|              where par_cdgo = '2'
  3485|                and par_mdlo = '2'
  3486|                and par_vlor1 = 8
  3487|                and par_suc_cdgo = SUCURSAL
  3488|                and par_suc_cia_cdgo = COMPANIA;
  3489|           Exception
  3490|             when no_data_found Then
  3491|               IF P_NOVEDAD_WEB = 'N' THEN
  3492|                 RESULTADO := 95;
  3493|                 RETURN;
  3494|               ELSE
  3495|                 RESULTADO := 95;
  3496|                 RETURN;
  3497|               END IF;
  3498|               return;
  3499|           End;
  3500| 
  3501|           -- SPPC. MANTIS 22568
  3502|           IF P_NOVEDAD_WEB = 'S' THEN
  3503| 
  3504|             Begin
  3505|               Select par_vlor2
  3506|                 into valor_max_cambios
  3507|                 from Prmtros
  3508|                where par_cdgo = '2'
  3509|                  and par_mdlo = '2'
  3510|                  and par_vlor1 = 16
  3511|                  and par_suc_cdgo = SUCURSAL
  3512|                  and par_suc_cia_cdgo = COMPANIA;
  3513|             Exception
  3514|               when no_data_found Then
  3515|                 RESULTADO := 95;
  3516|                 RETURN;
  3517|             End;
  3518| 
  3519|             -- VERIFICA QUE EL VALOR ASEGURADO ES MAYOR AL PARAMETRO DADO
  3520|             -- CON EL FIN DE NO DEJAR HACER CAMBIOS AL VALOR APROBADO.
  3521|             IF TTAL_ASGRADO >  valor_max_cambios THEN
  3522|               IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3523|                 FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3524|                   IF(PI_TA_EXCEPCIONES(i) = '19') THEN
  3525|                     flag_omitir_excepcion := 1;
  3526|                   END IF;
  3527|                 END LOOP;
  3528|               END IF;
  3529|               IF CANON + NVL(CUOTA,0) > TTAL_ASGRADO AND flag_omitir_excepcion = 0 THEN
  3530|                  Resultado := 19;
  3531|                  Return;
  3532|               END IF;
  3533|               flag_omitir_excepcion :=0;
  3534|             END IF;
  3535| 
  3536| 
  3537| 
  3538|           END IF;
  3539| 
  3540|           -- se incluye par�metro del iva comercial. SPPC. 12/03/2014. MANTIS 22568.
  3541|           IF P_DESTINO_INMUEBLE = 'C' AND CONCEPTO = '01' THEN
  3542| 
  3543|             Begin
  3544|               Select par_vlor2
  3545|                 into iva_comercial
  3546|                 from Prmtros
  3547|                where par_cdgo = '2'
  3548|                  and par_mdlo = '2'
  3549|                  and par_vlor1 = 15
  3550|                  and par_suc_cdgo = SUCURSAL
  3551|                  and par_suc_cia_cdgo = COMPANIA;
  3552|             Exception
  3553|               when no_data_found Then
  3554|                 IF P_NOVEDAD_WEB = 'N' THEN
  3555|                   RESULTADO := 97;
  3556|                   RETURN;
  3557|                 ELSE
  3558|                   RESULTADO := 97;
  3559|                   RETURN;
  3560|                 END IF;
  3561|                 return;
  3562|             End;
  3563| 
  3564| 
  3565|         /*    if nvl(P_IVA,'N') = 'S' then
  3566|                varia_canon := varia_canon + NVL(iva_comercial,0);
  3567|             end if;*/
  3568| 
  3569| 
  3570|           END IF;
  3571| 
  3572|           -- se incluye nuevo par�metro para validar el incremento de la cuota.
  3573|           -- SPPC. MANTIS 22568. 03/03/2014
  3574|           Begin
  3575|             Select par_vlor2
  3576|               into varia_cuota
  3577|               from Prmtros
  3578|              where par_cdgo = '2'
  3579|                and par_mdlo = '2'
  3580|                and par_vlor1 = 13
  3581|                and par_suc_cdgo = SUCURSAL
  3582|                and par_suc_cia_cdgo = COMPANIA;
  3583|           Exception
  3584|             when no_data_found Then
  3585|               IF P_NOVEDAD_WEB = 'N' THEN
  3586|                 RESULTADO := 96;
  3587|                 RETURN;
  3588|               ELSE
  3589|                 RESULTADO := 96;
  3590|                 RETURN;
  3591|               END IF;
  3592|               return;
  3593|           End;
  3594| 
  3595|           Begin
  3596|             Select trunc(ses_fcha_ultmo_rsltdo)
  3597|               into fechnvdad
  3598|               from Slctdes_Estdios
  3599|              where ses_nmro = solicitud
  3600|                and ses_clse_plza = CLASE_POLIZA
  3601|                and ses_ram_cdgo = RAMO;
  3602|           Exception
  3603|             when no_data_found Then
  3604|              RAISE_APPLICATION_ERROR(-20506, 'Error en fecha de resultado solicitud');
  3605|           End;
  3606| 
  3607|           Begin
  3608|             Select par_vlor2
  3609|               into dias_maximo
  3610|               from Prmtros
  3611|              where par_cdgo = '2'
  3612|                and par_mdlo = '2'
  3613|                and par_vlor1 = 2
  3614|                and par_suc_cdgo = SUCURSAL
  3615|                and par_suc_cia_cdgo = COMPANIA;
  3616|           Exception
  3617|             when no_data_found Then
  3618|               IF P_NOVEDAD_WEB = 'N' THEN
  3619|                 RESULTADO := 90;
  3620|                 RETURN;
  3621|               ELSE
  3622|                 RESULTADO := 79;
  3623|                 RETURN;
  3624|               END IF;
  3625|               return;
  3626|           End;
  3627|           
  3628| 
  3629|           IF P_NOVEDAD_WEB = 'N' THEN
  3630|             If (primer_dia - fechnvdad) > dias_maximo Then
  3631|               Resultado := 7;
  3632|               Return;
  3633|             End If;
  3634|           ELSE
  3635|             IF ((ULTIMO_DIA - 1) - FECHA_NOVEDAD) > DIAS_MAXIMO THEN
  3636|               RESULTADO := 7;
  3637|               RETURN;
  3638|             END IF;
  3639|           END IF;
  3640|         End If;
  3641| 
  3642|         -- SPPC. MANTIS 22568
  3643|         -- GCHL. MANTIS 33420, se suprime porque se valida arriba en la linea 2034, esto esta duplicado....
  3644|        /* IF P_NOVEDAD_WEB = 'S' THEN
  3645| 
  3646|           SELECT T.TAP_ASEGURADO_HASTAWEB
  3647|             INTO V_VALOR_MAX
  3648|             FROM TRFA_AMPROS_PRDCTO T
  3649|           WHERE T.TAP_CDGO_AMPRO =  AMPARO
  3650|             AND T.TAP_RAM_CDGO   = RAMO
  3651|             AND T.TAP_SUC_CDGO   = SUCURSAL
  3652|             AND T.TAP_CIA_CDGO   = COMPANIA
  3653|             AND T.TAP_TPO_PLZA   = 'C';
  3654| 
  3655|           IF TTAL_ASGRADO > V_VALOR_MAX THEN
  3656|              Resultado := 19;
  3657|              Return;
  3658|           END IF;
  3659| 
  3660|         END IF;*/
  3661| 
  3662|         IF VALOR < FUN_VALOR_CONCEPTO(RAMO, CONCEPTO) THEN
  3663|           Resultado := 11;
  3664|           Return;
  3665|         END IF;
  3666| 
  3667|         IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3668|           FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3669|             IF(PI_TA_EXCEPCIONES(i) = '19') THEN
  3670|               flag_omitir_excepcion := 1;
  3671|             END IF;
  3672|           END LOOP;
  3673|         END IF;
  3674| 
  3675|         IF CONCEPTO = '01' and VALOR != 0 Then
  3676|           IF VALOR > CANON THEN
  3677|             porcentaje := (ABS(VALOR - CANON) * 100) / CANON;
  3678|             if nvl(P_IVA,'N') = 'S' then
  3679|                TEMP := (CANON + ((CANON * VARIA_CANON)/100));
  3680|                VALOR_MAXIMO_INGRESO := TEMP + ((TEMP * IVA_COMERCIAL)/100);
  3681|                IF (VALOR > VALOR_MAXIMO_INGRESO) AND flag_omitir_excepcion = 0 THEN
  3682|                 Resultado := 19;
  3683|                 Return;
  3684|                End If;
  3685|             else
  3686|               If (porcentaje > varia_canon) AND flag_omitir_excepcion = 0  Then
  3687|                 Resultado := 19;
  3688|                 Return;
  3689|               End If;
  3690|             End if;
  3691|           END IF;
  3692|         End If;
  3693|         
  3694|                   
  3695| 
  3696|         
  3697|         
  3698|         --flag_omitir_excepcion := 0;
  3699|         IF CONCEPTO = '02' and VALOR != 0 AND flag_omitir_excepcion = 0 Then
  3700|           IF CUOTA != 0 THEN
  3701|             -- MANTIS 67665 GGM. QUITAR VALIDACION DEL PORCENTAJE DE LA CUOTA EN SIOS
  3702|             IF P_NOVEDAD_WEB = 'N' THEN
  3703|               IF VALOR > CUOTA THEN
  3704|                 porcentaje := (ABS(VALOR - CUOTA) * 100) / CUOTA;
  3705|                 If porcentaje > varia_canon Then
  3706|                   Resultado := 94;
  3707|                   Return;
  3708|                 END IF;
  3709|               End If;
  3710|             END IF;
  3711|           ELSE
  3712|             IF P_NOVEDAD_WEB = 'N' AND flag_omitir_excepcion = 0 THEN
  3713|               IF VALOR > CUOTA THEN
  3714|                 If VALOR > (varia_cuota * 1000) Then
  3715|                   Resultado := 94;
  3716|                   Return;
  3717|                 End If;
  3718|               END IF;
  3719|             ELSE
  3720|             -- VALIDACION 50% DE LA CUOTA
  3721|              Begin
  3722|                Select par_vlor2
  3723|                  into cuota_ingreso
  3724|                  from Prmtros
  3725|                 where par_cdgo = '2'
  3726|                   and par_mdlo = '2'
  3727|                   and par_vlor1 = 17
  3728|                   and par_suc_cdgo = SUCURSAL
  3729|                   and par_suc_cia_cdgo = COMPANIA;
  3730|               Exception
  3731|                  when no_data_found Then
  3732|                    RESULTADO := 95;
  3733|                    RETURN;
  3734|               End;
  3735|                  V_MAX_CUOTA :=  ((CANON * CUOTA_INGRESO)/100);
  3736| 
  3737|                  IF VALOR > V_MAX_CUOTA AND flag_omitir_excepcion = 0 THEN
  3738|                    Resultado := 94;
  3739|                    Return;
  3740|                  END IF;
  3741| 
  3742|             END IF;
  3743|           END IF;
  3744|         End If;
  3745|         flag_omitir_excepcion := 0;
  3746|         IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3747|           FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3748|             IF(PI_TA_EXCEPCIONES(i) = '19') THEN
  3749|               flag_omitir_excepcion := 1;
  3750|             END IF;
  3751|           END LOOP;
  3752|         END IF;
  3753| 
  3754|         IF P_NOVEDAD_WEB ='S' THEN
  3755|           -- se DEBE VALIDAR QUE EL TOTAL ASEGURADO
  3756|           -- NO SUPERE TAMPOCO EL PORCENTAJE. SPPC. 03/03/2014
  3757| 
  3758|          IF NVL(P_IVA,'N') = 'N' THEN
  3759| 
  3760|           IF TTAL_ASGRADO != 0 THEN
  3761|             IF  TTAL_ASGRADO > (CANON+CUOTA)   THEN
  3762|                porcentaje := (ABS(TTAL_ASGRADO - (CANON+CUOTA)) * 100) / (CANON+CUOTA);
  3763|                If (porcentaje > varia_canon) AND flag_omitir_excepcion = 0  Then
  3764|                  Resultado := 19;
  3765|                  Return;
  3766|                End If;
  3767|             END IF;
  3768|           END IF;
  3769| 
  3770|          END IF;
  3771| 
  3772|         END IF;
  3773| 
  3774|       END IF;
  3775|       flag_omitir_excepcion := 0;
  3776|       Juridico := NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO);
  3777|       If Juridico = 1 AND P_NOVEDAD_WEB = 'N' Then
  3778|         BEGIN
  3779|           SELECT 'S'
  3780|             INTO PERMISO
  3781|             FROM ROLES_USRIOS
  3782|            WHERE RUS_CDGO_ROL = '111'
  3783|              AND RUS_CDGO_USRIO = USUARIO;
  3784|           IF P_NOVEDAD_WEB = 'S' THEN
  3785|             RESULTADO := 74;
  3786|             RETURN;
  3787|           ELSE
  3788|             RESULTADO := 74;
  3789|             RETURN;
  3790|           END IF;
  3791|           RETURN;
  3792|           BEGIN
  3793|             INSERT INTO RSGOS_CON_SNSTROS
  3794|             VALUES
  3795|               (NMRO_SLCTUD,
  3796|                NMRO_POLIZA,
  3797|                CLASE_POLIZA,
  3798|                RAMO,
  3799|                AMPARO,
  3800|                USER,
  3801|                SYSDATE);
  3802|           EXCEPTION
  3803|             WHEN DUP_VAL_ON_INDEX THEN
  3804|               NULL;
  3805|           END;
  3806|         EXCEPTION
  3807|           WHEN NO_DATA_FOUND THEN
  3808|             RESULTADO := 6;
  3809|             RETURN;
  3810|         END;
  3811|       End if;
  3812| 
  3813|       IF TIPO_AMPARO = 'A' Then
  3814|         V_AMPARO := NULL;
  3815|         -- se incluye pues solo validaba para novedades web. sppc. 05/03/2013.
  3816|         FECHA_INGRESO := FECHA_INGRESO_SEG(NMRO_SLCTUD,NMRO_POLIZA,CLASE_POLIZA,RAMO,'01');
  3817|         IF FECHA_INGRESO IS NOT NULL THEN
  3818|            IF TRUNC(FECHA_INGRESO) > TRUNC(FECHA_NOVEDAD) THEN
  3819|              RESULTADO := 65;
  3820|              RETURN;
  3821|             END IF;
  3822|          ELSE
  3823|              IF CONCEPTO != 32 THEN  
  3824|                 RESULTADO := 76;
  3825|                 RETURN;
  3826|              ELSIF CONCEPTO = 32 AND P_NOVEDAD_WEB = 'N' THEN
  3827|                 RESULTADO := 107;
  3828|                 RETURN;
  3829|              END IF;
  3830|          END IF;
  3831| 
  3832|         IF FUN_REQUIERE_BASICO(AMPARO) = 'S' THEN
  3833|           IF FUN_VALIDA_SEGURO(NMRO_SLCTUD,
  3834|                                '01',
  3835|                                RAMO,
  3836|                                CLASE_POLIZA,
  3837|                                NMRO_POLIZA) = 'N' THEN
  3838|             Resultado := 17;
  3839|             Return;
  3840|           END IF;
  3841|         END IF;
  3842|         V_AMPARO := FUN_REQUIERE_AMPARO(AMPARO);
  3843|         IF V_AMPARO IS NOT NULL THEN
  3844|           IF FUN_VALIDA_SEGURO(NMRO_SLCTUD,
  3845|                                V_AMPARO,
  3846|                                RAMO,
  3847|                                CLASE_POLIZA,
  3848|                                NMRO_POLIZA) = 'N' THEN
  3849|             Resultado := 26;
  3850|             Return;
  3851|           END IF;
  3852|         END IF;
  3853| 
  3854|         Begin
  3855|           Select rvl_vlor
  3856|             into canon_mnmo
  3857|             from Rsgos_Vgntes_Avlor
  3858|            where rvl_cdgo_ampro = '01'
  3859|              and rvl_nmro_item = NMRO_SLCTUD
  3860|              and rvl_nmro_plza = NMRO_POLIZA
  3861|              and rvl_clse_plza = CLASE_POLIZA
  3862|              and rvl_ram_cdgo = RAMO
  3863|              and rvl_cncpto_vlor = '01';
  3864|         Exception
  3865|           when no_data_found Then
  3866|             Resultado := 17;
  3867|             Return;
  3868|         End;
  3869| 
  3870|         -- verifica que el amparo ya ha sido ingresado
  3871|         -- El parametro P_SINPRIMA se utiliza porque en la forma Ingreso de Adicionales sin cobro de prima
  3872|         -- no debe validar si ya ha sido ingresado el amparo
  3873|         IF P_SINPRIMA = 'S' THEN
  3874|           IF CONCEPTO != '31' THEN
  3875|             IF FUN_VALIDA_SEGURO(NMRO_SLCTUD,
  3876|                                  AMPARO,
  3877|                                  RAMO,
  3878|                                  CLASE_POLIZA,
  3879|                                  NMRO_POLIZA) = 'S' THEN
  3880|               Resultado := 21;
  3881|               Return;
  3882|             END IF;
  3883|           END IF;
  3884|         END IF;
  3885| 
  3886|         BEGIN
  3887|           select vaa_vlor_mnmo
  3888|             into minimo
  3889|             from asgrdos_ampros
  3890|            where vaa_ram_cdgo = RAMO
  3891|              and vaa_cdgo_ampro = AMPARO
  3892|              and vaa_cncpto = '01'
  3893|              and vaa_rngo_dsde >= canon
  3894|              and vaa_rngo_hsta <= canon;
  3895|           If VALOR < minimo then
  3896|             Resultado := 10;
  3897|             Return;
  3898|           End if;
  3899|         Exception
  3900|           when no_data_found then
  3901|             null;
  3902|         End;
  3903| 
  3904|         If CONCEPTO = '03' AND VALOR != 0 Then
  3905|           IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  3906|             Resultado := 9;
  3907|             Return;
  3908|           END IF;
  3909|         End If;
  3910| 
  3911|         If CONCEPTO = '05' AND VALOR != 0 Then
  3912|           IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  3913|             Resultado := 10;
  3914|             Return;
  3915|           END IF;
  3916|         End If;
  3917|         
  3918|         IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3919|           FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3920|             IF(PI_TA_EXCEPCIONES(i) = '19') THEN
  3921|               flag_omitir_excepcion := 1;
  3922|             END IF;
  3923|           END LOOP;
  3924|         END IF;
  3925| 
  3926|         If CONCEPTO = '14' AND VALOR != 0 AND flag_omitir_excepcion = 0 Then
  3927|           IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  3928|             Resultado := 28;
  3929|             Return;
  3930|           END IF;
  3931|         END IF;
  3932| 
  3933| 
  3934|        -- se incluye esta validaci�n por mantis #23440.SPPC.13/02/2014.
  3935|        -- No validaba amparo integral.
  3936| 
  3937|         IF P_NOVEDAD_WEB = 'S' AND flag_omitir_excepcion = 0 THEN
  3938|           If CONCEPTO = '16' AND VALOR != 0 Then
  3939|             IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  3940|               Resultado := 28;
  3941|               Return;
  3942|             END IF;
  3943|           END IF;
  3944|         END IF;
  3945| 
  3946| 
  3947|         -- SPPC. 13/03/2014. MANTIS 22568.
  3948|         IF P_NOVEDAD_WEB = 'S' AND flag_omitir_excepcion = 0 THEN
  3949|             BEGIN
  3950|               SELECT T.TAP_ASEGURADO_HASTAWEB
  3951|                 INTO V_VALOR_HASTA
  3952|                 FROM TRFA_AMPROS_PRDCTO T
  3953|                WHERE T.TAP_CDGO_AMPRO = AMPARO
  3954|                  AND T.TAP_RAM_CDGO   = RAMO
  3955|                  AND T.TAP_SUC_CDGO   = SUCURSAL
  3956|                  AND T.TAP_CIA_CDGO   = COMPANIA
  3957|                  AND T.TAP_TPO_PLZA   = 'C';
  3958| 
  3959|             EXCEPTION
  3960|               WHEN NO_DATA_FOUND THEN
  3961|                 Resultado := 28;
  3962|                 Return;
  3963|             END;
  3964|           -- VERIFICA QUE NO SUPERE EL MAXIMO PERMITIDO A INGRESAR SIEMPRES Y CUANDO
  3965|           -- NO SEA EL VALOR APROBADO. SPPC. 13/03/2014. MANTIS 22568.
  3966|           IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  3967|             FOR i IN 1..PI_TA_EXCEPCIONES.COUNT LOOP
  3968|               IF(PI_TA_EXCEPCIONES(i) = '19') THEN
  3969|                 flag_omitir_excepcion := 1;
  3970|               END IF;
  3971|             END LOOP;
  3972|           END IF;
  3973| 
  3974|           IF CONCEPTO = '01' THEN
  3975| 
  3976|               IF VALOR > V_VALOR_HASTA THEN
  3977|                 IF VALOR != CANON AND flag_omitir_excepcion = 0 THEN
  3978|                   Resultado := 19;
  3979|                   Return;
  3980|                 END IF;
  3981|               END IF;
  3982|           ELSIF CONCEPTO = '02' THEN
  3983|               IF VALOR > V_VALOR_HASTA THEN
  3984|                 IF VALOR != CUOTA THEN
  3985|                   Resultado := 94;
  3986|                   Return;
  3987|                 END IF;
  3988|               END IF;
  3989| 
  3990|           END IF;
  3991| 
  3992|           -- VALIDA SI EL VALOR TOTAL ASEGURADO SUPERA EL LIMITE PERMITIDO. SPPC. 13/03/2014. MANTIS 22568.
  3993|           IF CONCEPTO IN ('01','02') THEN
  3994| 
  3995|              IF (CANON+ NVL(CUOTA,0)) != TTAL_ASGRADO AND flag_omitir_excepcion = 0 THEN
  3996|                 Resultado := 19;
  3997|                 Return;
  3998|               END IF;
  3999|             END IF;
  4000| 
  4001|         END IF;
  4002|         flag_omitir_excepcion := 0;
  4003| 
  4004|         IF VALOR < FUN_VALOR_CONCEPTO(RAMO, CONCEPTO) THEN
  4005|           Resultado := 11;
  4006|           Return;
  4007|         END IF;
  4008| 
  4009|         IF FUN_TRFCION_EXTERNA(AMPARO,RAMO) = 'S' THEN
  4010|           IF FUN_ANEXO_HOGAR(NMRO_POLIZA) = 'N'THEN
  4011|             RESULTADO := 70;
  4012|             RETURN;
  4013|           END IF;
  4014| 
  4015|           IF FUN_SERVICIO_ASISTENCIA(P_DVSION_POLITICA) = 'N'THEN
  4016|             RESULTADO := 71;
  4017|             RETURN;
  4018|           END IF;
  4019| 
  4020|          -- VALIDACION TIPO INMUEBLE JRIO
  4021|          -- MANTIS 65257  GGM. 14/06/2018 POR CAMBIO DE INQUILINO HAY QUE CONSULTAR LA SOLICITUD DE ANALISIS
  4022|           BEGIN
  4023|             SELECT ARR_SES_NMRO 
  4024|               INTO V_SOLICITUD
  4025|               FROM ARRNDTRIOS
  4026|              WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  4027|           EXCEPTION 
  4028|             WHEN OTHERS THEN
  4029|               V_SOLICITUD := NMRO_SLCTUD;
  4030|           END;
  4031|           
  4032|           BEGIN
  4033|             SELECT SE.SES_TPO_INMBLE
  4034|               INTO V_TPO_INM
  4035|               FROM SLCTDES_ESTDIOS SE
  4036|               WHERE SES_NMRO = V_SOLICITUD;
  4037|           EXCEPTION WHEN OTHERS THEN
  4038|             V_TPO_INM := 'X';
  4039|           END;
  4040|           
  4041|           IF P_DESTINO_INMUEBLE != 'V' THEN
  4042|             IF P_DESTINO_INMUEBLE = 'C' AND V_TPO_INM IN ('L','O')  THEN
  4043|               RESULTADO := NULL;
  4044|             ELSE
  4045|               RESULTADO := 69;
  4046|               RETURN;
  4047|             END IF;
  4048|           END IF;
  4049| 
  4050|           IF TO_CHAR(FECHA_NOVEDAD,'MMYYYY') != PERIODO_CERTIFICADO THEN
  4051|             RESULTADO := 73;
  4052|             RETURN;
  4053|           END IF;
  4054|           -- NO SE DEBE TENER EN CUENTA ESTA REGLA PARA CONTRATOS POR INDUCCION SEGUN MANTIS # 11812
  4055|           BEGIN
  4056|             SELECT SES_TPO_SLCTUD
  4057|               INTO TIPO_SOLICITUD
  4058|               FROM SLCTDES_ESTDIOS
  4059|              WHERE SES_NMRO = NMRO_SLCTUD;
  4060|           EXCEPTION
  4061|             WHEN NO_DATA_FOUND THEN
  4062|               BEGIN
  4063|                 SELECT ARR_SES_NMRO
  4064|                   INTO N_SOLICITUD
  4065|                   FROM ARRNDTRIOS
  4066|                  WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  4067| 
  4068|                 BEGIN
  4069|                   SELECT SES_TPO_SLCTUD
  4070|                     INTO TIPO_SOLICITUD
  4071|                     FROM SLCTDES_ESTDIOS
  4072|                    WHERE SES_NMRO = N_SOLICITUD;
  4073|                 EXCEPTION
  4074|                   WHEN NO_DATA_FOUND THEN
  4075|                     RESULTADO := 75;
  4076|                     RETURN;
  4077|                 END;
  4078|               EXCEPTION
  4079|                 WHEN NO_DATA_FOUND THEN
  4080|                   RESULTADO := 75;
  4081|                   RETURN;
  4082|               END;
  4083|           END;
  4084|            -- NO SE DEBE TENER EN CUENTA ESTA REGLA PARA CONTRATOS POR INDUCCION SEGUN MANTIS # 11812
  4085|           BEGIN
  4086|             SELECT SES_TPO_SLCTUD
  4087|               INTO TIPO_SOLICITUD
  4088|               FROM SLCTDES_ESTDIOS
  4089|              WHERE SES_NMRO = NMRO_SLCTUD;
  4090|           EXCEPTION
  4091|             WHEN NO_DATA_FOUND THEN
  4092|               BEGIN
  4093|                 SELECT ARR_SES_NMRO
  4094|                   INTO N_SOLICITUD
  4095|                   FROM ARRNDTRIOS
  4096|                  WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  4097| 
  4098|                 BEGIN
  4099|                   SELECT SES_TPO_SLCTUD
  4100|                     INTO TIPO_SOLICITUD
  4101|                     FROM SLCTDES_ESTDIOS
  4102|                    WHERE SES_NMRO = N_SOLICITUD;
  4103|                 EXCEPTION
  4104|                   WHEN NO_DATA_FOUND THEN
  4105|                     RESULTADO := 75;
  4106|                     RETURN;
  4107|                 END;
  4108|               EXCEPTION
  4109|                 WHEN NO_DATA_FOUND THEN
  4110|                   RESULTADO := 75;
  4111|                   RETURN;
  4112|               END;
  4113|           END;
  4114| 
  4115|           IF TIPO_SOLICITUD IN ('IN','IP') THEN
  4116|             V_VALOR := 11;
  4117|           ELSE
  4118|             V_VALOR := 10;
  4119|           END IF;
  4120|           IF TIPO_SOLICITUD NOT IN ('IN','IP') THEN
  4121|             IF FUN_MESES_HOGAR(MODULO,SUCURSAL,COMPANIA,V_VALOR) IS NOT NULL THEN
  4122|               FECHA_INGRESO := FECHA_INGRESO_SEG(NMRO_SLCTUD,NMRO_POLIZA,CLASE_POLIZA,RAMO,'01');
  4123|               IF FECHA_INGRESO IS NOT NULL THEN
  4124|                 V_FECHA_TEMP := ADD_MONTHS(FECHA_INGRESO,FUN_MESES_HOGAR(MODULO,SUCURSAL,COMPANIA,V_VALOR));
  4125|                 IF TRUNC(FECHA_NOVEDAD) < TRUNC(V_FECHA_TEMP) THEN
  4126|                   RESULTADO := 72;
  4127|                   RETURN;
  4128|                 END IF;
  4129|               ELSE
  4130|                 RESULTADO := 76;
  4131|                 RETURN;
  4132|               END IF;
  4133|             ELSE
  4134|               IF P_NOVEDAD_WEB = 'N' THEN
  4135|                 RESULTADO := 91;
  4136|                 RETURN;
  4137|               ELSE
  4138|                 RESULTADO := 77;
  4139|                 RETURN;
  4140|               END IF;
  4141|             END IF;
  4142|           END IF;
  4143|           --
  4144|         ELSE
  4145|           IF P_NOVEDAD_WEB = 'S' THEN
  4146|             Select MIN(rivn_fcha_nvdad)
  4147|               into fecha_basico
  4148|               from rsgos_vgntes_nvddes
  4149|              where rivn_nmro_item = NMRO_SLCTUD
  4150|                and rivn_clse_plza = CLASE_POLIZA
  4151|                and rivn_ram_cdgo = RAMO
  4152|                and rivn_cdgo_ampro = '01'
  4153|                and rivn_tpo_nvdad = '01';
  4154| 
  4155|             Select MIN(rivn_fcha_mdfccion)
  4156|               into fecha_nov
  4157|               from rsgos_vgntes_nvddes
  4158|              where rivn_nmro_item = NMRO_SLCTUD
  4159|                and rivn_clse_plza = CLASE_POLIZA
  4160|                and rivn_ram_cdgo = RAMO
  4161|                and rivn_cdgo_ampro = '01'
  4162|                and rivn_tpo_nvdad = '01';
  4163|             if fecha_nov is null then
  4164|               Select MIN(ren_fcha_nvdad)
  4165|                 into fecha_nov
  4166|                 from rsgos_rcbos_nvdad
  4167|                where ren_nmro_item = NMRO_SLCTUD
  4168|                  and ren_clse_plza = CLASE_POLIZA
  4169|                  and ren_ram_cdgo = RAMO
  4170|                  and ren_cdgo_ampro = '01'
  4171|                  and ren_tpo_nvdad = '01';
  4172|             end if;
  4173|             -- Verifica que el amparo adicional no se grabe antes de la fecha de ingreso del
  4174|             -- amparo b�sico.
  4175|             BEGIN
  4176|               SELECT POL_PRS_NMRO_IDNTFCCION
  4177|                 INTO NIT
  4178|                 FROM PLZAS
  4179|                WHERE POL_NMRO_PLZA = NMRO_POLIZA
  4180|                  AND POL_CDGO_CLSE = CLASE_POLIZA
  4181|                  AND POL_RAM_CDGO = RAMO;
  4182|             EXCEPTION
  4183|               WHEN OTHERS THEN
  4184|                 RAISE_APPLICATION_ERROR(-20515,'ERROR EN LA CONSULTA DE LA IDENTIFICACION DE LA POLIZA');
  4185|             END;
  4186|             -- Seg�n pruebas con los usuarios el 28/09/2011 se definio que:
  4187|             -- Si es el mismo periodo en que se ingresa el amparo b�sico el amparo adicional
  4188|             -- debe ingresarse con la misma fecha del b�sico
  4189|             -- Se d� el siguiente periodo para ingresar el amparo adicional pero solo con fecha
  4190|             -- del periodo actual  G.G.M.
  4191|             fecha_actual := pkg_novedades_web_java.FUN_FECHA_NOV_DATE(NIT);
  4192|             -- En la reuni�n del 16/07/2007 se defini� que para las novedades por web se
  4193|             -- va a permitir el ingreso de los amparos adicionales s�lo al momento del ingreso
  4194|             -- del amparo b�sico. sppc
  4195| 
  4196|             IF fecha_nov is not null then
  4197|               IF TRUNC(fecha_nov) = trunc(fecha_actual) then
  4198|                 IF trunc(fecha_novedad) != trunc(fecha_basico) then
  4199|                   RESULTADO := 65;
  4200|                   RETURN;
  4201|                 END IF;
  4202| 
  4203|                 IF trunc(fecha_novedad) != trunc(fecha_basico) then
  4204|                   RESULTADO := 64;
  4205|                   return;
  4206|                 END IF;
  4207|               ELSIF trunc(fecha_actual) = trunc(add_months(fecha_nov, 1)) then
  4208|                 IF trunc(fecha_novedad) != trunc(fecha_actual) then
  4209|                   RESULTADO := 65;
  4210|                   RETURN;
  4211|                 END IF;
  4212|                 IF trunc(fecha_novedad) != trunc(fecha_actual) then
  4213|                   RESULTADO := 64;
  4214|                   RETURN;
  4215|                 END IF;
  4216|               ELSE
  4217|                 RESULTADO := 65;
  4218|                 RETURN;
  4219|               END IF;
  4220|             END IF;
  4221|           END IF;
  4222|         END IF;
  4223| 
  4224|         -- El parametro P_SINPRIMA se utiliza porque en la forma Ingreso de Adicionales sin cobro de prima
  4225|         -- no debe validar si ya ha sido ingresado el amparo
  4226|         IF P_SINPRIMA = 'S' THEN
  4227|           IF CONCEPTO != '31' THEN
  4228|             IF FUN_VALIDA_SEGURO(NMRO_SLCTUD, AMPARO, RAMO, CLASE_POLIZA) = 'S' THEN
  4229|               Resultado := 21;
  4230|               Return;
  4231|             END IF;
  4232|           END IF;
  4233|         END IF;
  4234| 
  4235| 
  4236| 
  4237|       -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4238|       -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4239|       -- Proyecto GD527 - Clausula Penal
  4240|       -- Historia de Usuario GD527-2 - INGRESO DE CLAUSULA PENAL SAI
  4241|       -- %author Ing. Luis Felipe Santander - lsantander@asesoftware.com
  4242|       --
  4243|       -- Fecha      - Autor                       - Rev.  - Cambios
  4244|       -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4245|       -- 15/09/2022 - Felipe Santander (Asesoftware) - 1.0   - Reglas del negocio para el Amparo - Clausula Penal
  4246| 
  4247|       -- ================================================================================================================================================================
  4248|       -- ================================================================================================================================================================
  4249| 
  4250| 
  4251| 
  4252|         IF CONCEPTO = 32 THEN
  4253| 
  4254|              IF FUN_TRFCION_EXTERNA(AMPARO,RAMO) = 'N' THEN
  4255|                     IF FUN_REQUIERE_BASICO(AMPARO) = 'S' THEN
  4256| 
  4257|                                       BEGIN
  4258|                                         -- EXTRAE EL VALOR DEL CANON COMO REFERENCIA.
  4259|                                         SELECT SUM(R.RVL_VLOR)
  4260|                                           INTO V_VALOR_CANON
  4261|                                           FROM RSGOS_VGNTES_AVLOR R
  4262|                                          WHERE R.RVL_NMRO_ITEM = NMRO_SLCTUD
  4263|                                            AND R.RVL_CDGO_AMPRO = '01'
  4264|                                            AND R.RVL_RAM_CDGO = RAMO
  4265|                                            AND R.RVL_CNCPTO_VLOR = '01';
  4266|                                       EXCEPTION
  4267|                                         WHEN NO_DATA_FOUND THEN
  4268|                                           RESULTADO := 103;---Error no existe asociado el canon de arrendamiento
  4269|                                           RETURN;
  4270|                                       END;
  4271| 
  4272| 
  4273|                             --- CAPTURA LA FECHA DE INGRESO DEL AMPARO BASICO
  4274|                                     FCHA_ING_AMP_BASICO :=    FECHA_INGRESO_SEG(P_SOLICITUD => NMRO_SLCTUD,
  4275|                                                                                 P_POLIZA    => NMRO_POLIZA,
  4276|                                                                                 P_CLASE     => CLASE_POLIZA,
  4277|                                                                                 P_RAMO      => RAMO,
  4278|                                                                                 P_AMPARO    => '01');
  4279|                                                                                 
  4280|                                            -- VALIDA DESTINO VIVIENDA - COMERCIO Y CANON MENOR A 500.000 here
  4281|                                           /* IF P_DESTINO_INMUEBLE IN ('C','V') AND  V_VALOR_CANON < 500000 AND P_NOVEDAD_WEB = 'N' THEN
  4282|                                                        RESULTADO := 109;
  4283|                                                        RETURN;
  4284|                                            END IF;*/
  4285| 
  4286|                                            --- VALIDA QUE EL TIEMPO DE AMPARO BASICO NO SUPERE LOS 2 MESES
  4287|                                            IF FCHA_ING_AMP_BASICO IS NOT NULL THEN
  4288|                                               V_MESES :=  MONTHS_BETWEEN(FECHA_NOVEDAD,FCHA_ING_AMP_BASICO);
  4289|                                               IF V_MESES > FUN_MESES_CLAUSULA_PENAL AND P_NOVEDAD_WEB = 'S' THEN
  4290|                                                 RESULTADO := 104; --- Supera los dos meses de asegurado el amparo Basico
  4291|                                                 RETURN;
  4292|                                               END IF;
  4293|                                            ELSE
  4294|                                              RESULTADO := 76;
  4295|                                              RETURN;
  4296|                                            END IF;
  4297|                      ELSE
  4298|                        RESULTADO := 106;  -- El concepto esta parametrizado como "NO requiere Amparo Basico" en la tabla AMPROS_PRDCTO
  4299|                      END IF;
  4300| 
  4301| 
  4302| 
  4303|               END IF;
  4304|          END IF;
  4305| 
  4306| 
  4307| 
  4308|       -- ================================================================================================================================================================
  4309|       -- ================================================================================================================================================================
  4310| 
  4311| 
  4312|       End if;
  4313| 
  4314|       -- Retiro
  4315|     Elsif TIPO_NOVEDAD = '02' Then
  4316| 
  4317|       IF TIPO_AMPARO = 'B' THEN
  4318| 
  4319|         Juridico := NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO);
  4320|         If Juridico = 1 Then
  4321|           IF P_NOVEDAD_WEB = 'N' THEN
  4322|             RESULTADO := 74;
  4323|             RETURN;
  4324|           ELSE
  4325|             RESULTADO := 6;
  4326|             RETURN;
  4327|           END IF;
  4328|         End if;
  4329| 
  4330|         IF CONCEPTO = '02' THEN
  4331|           Begin
  4332|             Select 1
  4333|               into retiro
  4334|               from Rsgos_Rcbos_Nvdad, rsgos_vgntes_avlor
  4335|              where ren_cdgo_ampro = AMPARO
  4336|                and ren_nmro_item = NMRO_SLCTUD
  4337|                and ren_nmro_plza = NMRO_POLIZA
  4338|                and ren_clse_plza = CLASE_POLIZA
  4339|                and ren_ram_cdgo = RAMO
  4340|                and ren_nmro_crtfcdo = CERTIFICADO
  4341|                and ren_tpo_nvdad = TIPO_NOVEDAD
  4342|                and ren_cdgo_ampro = rvl_cdgo_ampro
  4343|                and ren_nmro_item = rvl_nmro_item
  4344|                and ren_nmro_plza = rvl_nmro_plza
  4345|                and ren_clse_plza = rvl_clse_plza
  4346|                and ren_ram_cdgo = rvl_ram_cdgo
  4347|                and rvl_cncpto_vlor = CONCEPTO;
  4348| 
  4349|             resultado := 12;
  4350|             return;
  4351|           Exception
  4352|             When no_data_found then
  4353|               null;
  4354|           End;
  4355| 
  4356|         else
  4357|           Begin
  4358|             select 1
  4359|               into retiro
  4360|               from Rsgos_Vgntes
  4361|              where rvi_nmro_item = NMRO_SLCTUD
  4362|                and rvi_nmro_plza = NMRO_POLIZA
  4363|                and rvi_clse_plza = CLASE_POLIZA
  4364|                and rvi_ram_cdgo = RAMO;
  4365|           Exception
  4366|             when no_data_found then
  4367|               resultado := 12;
  4368|               return;
  4369|           End;
  4370|         End if;
  4371| 
  4372|         If AUTOMATICO = 'S' Then
  4373|           Begin
  4374|             Select 1
  4375|               into canon_anterior
  4376|               from Rsgos_Vgntes_Avlor
  4377|              where rvl_cdgo_ampro = AMPARO
  4378|                and rvl_nmro_item = NMRO_SLCTUD
  4379|                and rvl_nmro_plza = NMRO_POLIZA
  4380|                and rvl_clse_plza = CLASE_POLIZA
  4381|                and rvl_ram_cdgo = RAMO
  4382|                and rvl_cncpto_vlor = CONCEPTO
  4383|                and rvl_vlor = VALOR;
  4384|           Exception
  4385|             when no_data_found Then
  4386|               Resultado := 5;
  4387|               return;
  4388|           End;
  4389|         END IF;
  4390| 
  4391|       else 
  4392|         
  4393|        -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4394|       -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4395|       -- Proyecto GD527 - Clausula Penal
  4396|       -- Historia de Usuario GD527-5 -RETIRO DE CLAUSULA PENAL SAI
  4397|       -- %author Holman Sanchez Fuentes - holman.sanchez@segurosbolivar.com
  4398|       --
  4399|       -- Fecha      - Autor                       - Rev.  - Cambios
  4400|       -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  4401|       -- 29/09/2022 - Holman Sanchez (SB) - 1.0   - Validacion para el Retiro de Clausula Penal. - Clausula Penal
  4402|       -- ================================================================================================================================================================
  4403|         
  4404|         IF AMPARO = '13' AND P_NOVEDAD_WEB = 'S' THEN
  4405|           begin
  4406|             select max (rnv.rivn_fcha_mdfccion)
  4407|             into FCHA_PAGO_TOTAL
  4408|             from rsgos_vgntes_nvddes rnv
  4409|             where rnv.rivn_cdgo_ampro = AMPARO
  4410|             and      rnv.rivn_nmro_item = NMRO_SLCTUD
  4411|             and      rnv.rivn_nmro_plza = NMRO_POLIZA
  4412|             and      rnv.rivn_ram_cdgo = RAMO
  4413|             and      rnv.rivn_tpo_nvdad = '11';
  4414|                      
  4415|             IF (FECHA_NOVEDAD < last_day(FCHA_PAGO_TOTAL) ) THEN
  4416|               Resultado := 105;
  4417|               return;
  4418|             END IF;          
  4419|           Exception
  4420|             When no_data_found then
  4421|             null;
  4422|           End;
  4423|         END IF;
  4424|      -- ================================================================================================================================================================
  4425|         begin
  4426|           Select 1
  4427|             into retiro
  4428|             from Rsgos_Rcbos_Nvdad
  4429|            where ren_cdgo_ampro = AMPARO
  4430|              and ren_nmro_item = NMRO_SLCTUD
  4431|              and ren_nmro_plza = NMRO_POLIZA
  4432|              and ren_clse_plza = CLASE_POLIZA
  4433|              and ren_ram_cdgo = RAMO
  4434|              and ren_nmro_crtfcdo = CERTIFICADO
  4435|              and ren_tpo_nvdad = TIPO_NOVEDAD;
  4436| 
  4437|           resultado := 12;
  4438|           return;
  4439|         Exception
  4440|           When no_data_found then
  4441|             null;
  4442|         End;
  4443| 
  4444|       end if;
  4445| 
  4446|       --  Aumento Valor Asegurado
  4447|     Elsif TIPO_NOVEDAD = '04' Then
  4448|       BEGIN
  4449|         SELECT RVL_VLOR
  4450|           INTO VALOR_ANT
  4451|           FROM RSGOS_VGNTES_AVLOR
  4452|          WHERE RVL_NMRO_ITEM = NMRO_SLCTUD
  4453|            AND RVL_CNCPTO_VLOR = CONCEPTO;
  4454|       EXCEPTION
  4455|         WHEN NO_DATA_FOUND THEN
  4456|           VALOR_ANT := 0;
  4457|       END;
  4458|       
  4459|       --OBTIENE EL VALOR ASEGURADO ANTERIOR.
  4460|       Begin
  4461|         Select rvl_vlor
  4462|           into aumento
  4463|           from rsgos_vgntes_avlor
  4464|          where rvl_cdgo_ampro = AMPARO
  4465|            and rvl_nmro_item = NMRO_SLCTUD
  4466|            and rvl_nmro_plza = NMRO_POLIZA
  4467|            and rvl_clse_plza = CLASE_POLIZA
  4468|            and rvl_ram_cdgo = RAMO
  4469|            and rvl_cncpto_vlor = CONCEPTO;
  4470|       Exception
  4471|         when no_data_found Then
  4472|           aumento := 0;
  4473|       End;
  4474|       
  4475|       -- 08/06/2020 Wrike: 39110, Aumento debe poderse hacer a partir del siguiente mes, contado desde la fecha de ingreso.
  4476|       -- Se aplica validacion desde aplicacion de Java de SIOS
  4477|       /*
  4478|       IF CONCEPTO != '02' THEN
  4479|         IF P_NOVEDAD_WEB = 'S' THEN
  4480|           destinacion_sol := FUN_DESTINO_SOLICITUD(NMRO_SLCTUD);
  4481|           V_FECHA_INGRESO := FECHA_INGRESO_SEG(NMRO_SLCTUD, NMRO_POLIZA,CLASE_POLIZA, RAMO,AMPARO);
  4482|           -- GCHL 27102014. Mantis 31013, se trunca la fecha de ingreso para que quede bien..
  4483|           -- GGM 31/07/2018 MANTIS 66218 PUEDEN INGRESAR EL AUMENTO 1 MES ANTES DEL A?O
  4484|           IF destinacion_sol <> 'C' THEN
  4485|             --OPTIMIZACION 363 - AUMENTOS DE CUOTA PRIMER A�O
  4486|             IF TRUNC(FECHA_NOVEDAD) < ADD_MONTHS(TRUNC(V_FECHA_INGRESO),11) THEN
  4487|               Resultado := 99;
  4488|               Return;
  4489|             END IF;
  4490|           END IF;
  4491|         END IF;
  4492|       END IF;
  4493|       */
  4494| 
  4495|       IF P_NOVEDAD_WEB = 'S' THEN -- MANTIS 70688
  4496|         IF CONCEPTO = '02' THEN
  4497|           IF VALOR = 0  AND AUMENTO != 0 THEN
  4498|             Resultado := 100;
  4499|             Return;
  4500|           END IF;
  4501|         END IF;
  4502|       END IF;
  4503| 
  4504|       IF CONCEPTO IN ( '01') THEN
  4505|         IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  4506|           Resultado := 29;
  4507|           Return;
  4508|         END IF;
  4509|       END IF;
  4510| 
  4511| 
  4512|       IF MODULO = '2' THEN
  4513|         Juridico := NOVEDAD_JURIDICO_AMPARO(NMRO_SLCTUD, RAMO, AMPARO);
  4514|         If Juridico = 1 Then
  4515|           IF P_NOVEDAD_WEB = 'N' THEN
  4516|             RESULTADO := 6;
  4517|             RETURN;
  4518|           ELSE
  4519|             RESULTADO := 6;
  4520|             RETURN;
  4521|           END IF;
  4522|         End if;
  4523|       END IF;
  4524|       If AUTOMATICO = 'S' Then
  4525|         Begin
  4526|           Select 1
  4527|             into canon_anterior
  4528|             from Rsgos_Vgntes_Avlor
  4529|            where rvl_cdgo_ampro = AMPARO
  4530|              and rvl_nmro_item = NMRO_SLCTUD
  4531|              and rvl_nmro_plza = NMRO_POLIZA
  4532|              and rvl_clse_plza = CLASE_POLIZA
  4533|              and rvl_ram_cdgo = RAMO
  4534|              and rvl_cncpto_vlor = CONCEPTO
  4535|              and rvl_vlor = VALOR;
  4536|         Exception
  4537|           when no_data_found Then
  4538|             Resultado := 5;
  4539|             return;
  4540|         End;
  4541|       End If;
  4542| 
  4543|       IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  4544|         IF(PI_TA_EXCEPCIONES(1) = '14') THEN
  4545|           flag_omitir_excepcion := 1;
  4546|         END IF;
  4547|       END IF;
  4548| 
  4549|       IF P_NOVEDAD_WEB = 'N' THEN
  4550|         Begin
  4551|           Select par_vlor2
  4552|             into parametro
  4553|             from Prmtros
  4554|            where par_cdgo = '2'
  4555|              and par_mdlo = '2'
  4556|              and par_vlor1 = 3
  4557|              and par_suc_cdgo = SUCURSAL
  4558|              and par_suc_cia_cdgo = COMPANIA;
  4559|              dbms_output.put_line('aumento: ' || aumento || ' parametro: ' || parametro);
  4560|           aumento := aumento + (aumento * parametro / 100);
  4561|           dbms_output.put_line('aumentoF: ' || aumento || ' valor: ' || VALOR);
  4562|           If (VALOR > aumento) AND flag_omitir_excepcion = 0 Then
  4563|             resultado := 14;
  4564|             return;
  4565|           End If;
  4566|           flag_omitir_excepcion := 0;
  4567|         Exception
  4568|           when no_data_found Then
  4569|             RESULTADO := '81';
  4570|             return;
  4571|         End;
  4572|       ELSE
  4573| 
  4574|         -- SE MODIFICO EL PAR_VLOR1 DE 3 POR 9 POR EL PORCENTAJE ES DIFERENTE EN LAS NOVEDADES WEB
  4575|         -- ESTO VERIFICA QUE NO SUPERE EL PORCENTAJE PERMITIDO PARA AUMENTOS.SPPC.24/07/2007.
  4576|         BEGIN
  4577|           SELECT PAR_VLOR2
  4578|             INTO PARAMETRO
  4579|             FROM PRMTROS
  4580|            WHERE PAR_CDGO = '2'
  4581|              AND PAR_MDLO = '2'
  4582|              AND PAR_VLOR1 = 9
  4583|              AND PAR_SUC_CDGO = SUCURSAL
  4584|              AND PAR_SUC_CIA_CDGO = COMPANIA;
  4585| 
  4586|           SELECT PAR_VLOR2
  4587|             INTO v_max_asegurado
  4588|             FROM PRMTROS
  4589|            WHERE PAR_CDGO = '2'
  4590|              AND PAR_MDLO = '2'
  4591|              AND PAR_VLOR1 = 14
  4592|              AND PAR_SUC_CDGO = SUCURSAL
  4593|              AND PAR_SUC_CIA_CDGO = COMPANIA;
  4594| 
  4595| 
  4596|       -- SE DEBE VALIDAR EL VALOR CONTRA LA TABLA DE AUMENTOS DE CADA RIESGO. SSPC. MANTIS 22658. 02/04/2014.
  4597|         BEGIN
  4598|           IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  4599|             IF(PI_TA_EXCEPCIONES(1) = '14') THEN
  4600|               flag_omitir_excepcion := 1;
  4601|             END IF;
  4602|           END IF;
  4603|           /* 1/10/2020 MANTIS 89304
  4604|           IF  NVL(P_DESTINO_INMUEBLE,'S') = 'V' THEN
  4605|             IF CONCEPTO != '02' THEN  -- MANTIS 67655
  4606|               V_VALOR := PKG_DETALLE_OPERACION.FUN_OBTENER_AUMENTO(NMRO_SLCTUD,CONCEPTO,FECHA_NOVEDAD);
  4607|               IF VALOR > V_VALOR THEN
  4608|                 --SE DEBE PERMITIR AUMENTAR HASTA 100.000 M�S DEL VALOR DE LA TABLA. SPPC. 03/09/2014
  4609|                 IF VALOR > (V_VALOR + 100000) AND flag_omitir_excepcion = 0 THEN
  4610|                   SELECT COUNT(8)
  4611|                     INTO EXISTE
  4612|                     FROM AUMENTOS_CONTRATOS A
  4613|                    WHERE A.SOLICITUD = NMRO_SLCTUD;
  4614|                   IF NVL(EXISTE,0) = 0 THEN
  4615|                     Resultado := 102;
  4616|                     Return;
  4617|                   ELSE
  4618|                     Resultado := 14;
  4619|                     Return;
  4620|                   END IF;
  4621|                 END IF;
  4622|               END IF;
  4623|             END IF;
  4624|           END IF;*/
  4625| 
  4626| 
  4627|            /* aumento := aumento + (aumento * parametro / 100);
  4628|            If VALOR > aumento Then
  4629|               resultado := 14;
  4630|               return;
  4631|             End If;*/
  4632| 
  4633|             If VALOR > v_max_asegurado AND flag_omitir_excepcion = 0 Then
  4634|               resultado := 14;
  4635|               return;
  4636|             End If;
  4637|       /* 1/10/2020 MANTIS 89304
  4638|             -- Verifica que no haya pasado el porcentaje de par�metro en un a�o.   SSPC. MANTIS 22658. 02/04/2014.
  4639|             V_VALOR := PKG_DETALLE_OPERACION.FUN_AUMENTO_ANUAL(NMRO_SLCTUD,AMPARO,FECHA_NOVEDAD);
  4640| 
  4641|              Begin
  4642|                Select SUM(rvl_vlor)
  4643|                  into aumento
  4644|                  from rsgos_vgntes_avlor
  4645|                 where rvl_cdgo_ampro = AMPARO
  4646|                   and rvl_nmro_item = NMRO_SLCTUD
  4647|                   and rvl_nmro_plza = NMRO_POLIZA
  4648|                   and rvl_clse_plza = CLASE_POLIZA
  4649|                   and rvl_ram_cdgo = RAMO;
  4650|              Exception
  4651|               when no_data_found Then
  4652|                 aumento := 0;
  4653|              End;
  4654| 
  4655|             aumento := NVL(aumento,0) -  V_VALOR;
  4656|             aumento := aumento + (aumento * parametro / 100);
  4657| 
  4658|             IF TTAL_ASGRADO > AUMENTO AND flag_omitir_excepcion = 0 THEN
  4659|               IF V_VALOR > 0 THEN
  4660|                 Resultado := 14;
  4661|               ELSE
  4662|                 Resultado := 14;
  4663|               END IF;
  4664|               Return;
  4665|             END IF;*/
  4666|             
  4667|             -- nuevo de novedades Web
  4668|             -- DESDE AQUI MANTIS 67655
  4669|             -- SE QUITA VALIDACION PARA LA CUOTA QUE NO VALIDE EL 20%
  4670|           /*  IF NVL(P_DESTINO_INMUEBLE, 'S') = 'V' THEN
  4671|               IF TRUNC(FECHA_NOVEDAD) < ADD_MONTHS(TRUNC(V_FECHA_INGRESO), 12) THEN
  4672|                 IF CONCEPTO = '02' THEN
  4673|                   Begin
  4674|                     Select SUM(rvl_vlor)
  4675|                       into aumento
  4676|                       from rsgos_vgntes_avlor
  4677|                      where rvl_cdgo_ampro = AMPARO
  4678|                        and rvl_nmro_item = NMRO_SLCTUD
  4679|                        and rvl_nmro_plza = NMRO_POLIZA
  4680|                        and rvl_clse_plza = CLASE_POLIZA
  4681|                        and rvl_ram_cdgo = RAMO
  4682|                        AND rvl_cncpto_vlor = concepto;
  4683|                   Exception
  4684|                    when no_data_found Then
  4685|                     aumento := 0;
  4686|                   End;
  4687|                   aumento := aumento + (aumento * parametro / 100);
  4688|                   aumento_menos := aumento - (aumento * parametro / 100);
  4689|                   IF VALOR > AUMENTO THEN
  4690|                     Resultado := 14; 
  4691|                   END IF;
  4692| 
  4693|                   IF VALOR != VALOR_ANT THEN  -- MANTIS 66218 NO DEBE VALIDAR SI NO CAMBIA EL VALOR  GGM 09/08/2018
  4694|                     IF VALOR > aumento_menos THEN
  4695|                       Resultado := 14; 
  4696|                     END IF;
  4697|                   END IF; 
  4698|                 END IF;
  4699|               END IF;
  4700|             END IF;*/
  4701|            --- HASTA AQUI MANTIS 67655
  4702|            flag_omitir_excepcion := 0;
  4703|          EXCEPTION
  4704|            WHEN OTHERS THEN
  4705|               RAISE_APPLICATION_ERROR(-20501,SQLERRM);
  4706|          END;
  4707| 
  4708|         Exception
  4709|           when no_data_found Then
  4710|             RESULTADO := '81';
  4711|             return;
  4712|         End;
  4713| 
  4714| 
  4715|         -- se DEBE VALIDAR QUE EL TOTAL ASEGURADO
  4716|         -- NO SUPERE TAMPOCO EL PORCENTAJE. SPPC. 03/03/2014
  4717|         IF TTAL_ASGRADO != 0 THEN
  4718|           BEGIN
  4719|             SELECT (R.CANON+ NVL(R.ADMON,0))
  4720|               INTO V_TOTAL_ANTERIOR
  4721|               FROM RASEGURADOS R
  4722|              WHERE R.PERIODO = TO_CHAR(ADD_MONTHS(FECHA_NOVEDAD,-1),'MMYYYY')
  4723|                AND R.SOLICITUD = NMRO_SLCTUD
  4724|                AND R.POLIZA    =  NMRO_POLIZA;
  4725|           EXCEPTION
  4726|             WHEN NO_DATA_FOUND THEN
  4727|               V_TOTAL_ANTERIOR := 1;
  4728|           END;
  4729| 
  4730|           IF(PI_TA_EXCEPCIONES.COUNT > 0) THEN
  4731|             IF(PI_TA_EXCEPCIONES(1) = '14') THEN
  4732|               flag_omitir_excepcion := 1;
  4733|             END IF;
  4734|           END IF;
  4735|           /* 1/10/2020 MANTIS 89304
  4736|           porcentaje := round((ABS(TTAL_ASGRADO - (V_TOTAL_ANTERIOR)) * 100) / (V_TOTAL_ANTERIOR),0);
  4737|           If porcentaje > PARAMETRO AND flag_omitir_excepcion = 0  Then
  4738|             Resultado := 14;
  4739|             Return;
  4740|           END IF;*/
  4741| 
  4742|          If TTAL_ASGRADO > v_max_asegurado AND flag_omitir_excepcion = 0 Then
  4743|             resultado := 14;
  4744|             return;
  4745|           End If;
  4746|           flag_omitir_excepcion := 0;
  4747|         END IF;
  4748|       END IF;
  4749| 
  4750|       IF P_NOVEDAD_WEB = 'N' THEN
  4751|         Begin
  4752|           Select abs(trunc(months_between(FECHA_NOVEDAD, SYSDATE)))
  4753|             into meses
  4754|             from Dual;
  4755|         End;
  4756|         Begin
  4757|           Select par_vlor2
  4758|             into parametro
  4759|             from Prmtros
  4760|            where par_cdgo = '2'
  4761|              and par_mdlo = '2'
  4762|              and par_vlor1 = 5
  4763|              and par_suc_cdgo = SUCURSAL
  4764|              and par_suc_cia_cdgo = COMPANIA;
  4765|           If meses > parametro Then
  4766|             resultado := 20;
  4767|             return;
  4768|           End If;
  4769|         Exception
  4770|           when no_data_found Then
  4771|            RESULTADO := 82;
  4772|             return;
  4773|         End;
  4774| 
  4775| -- ESTO SE REEMPLZA POR LA DEFINICI�N DE NOVEDADES WEB. MANTIS # 22658. SPPC.
  4776| 
  4777| --      ELSE
  4778|         -- SEGUN REUNION DEL 16/07/2007. SOLO SE DEBE PERMITIR UN AUMENTO POR A�O.
  4779|         -- SPPC. 24/07/2007.
  4780|         -- Seg�n las �ltimas pruebas de novedades se definio que el aumento se permita anual
  4781|         -- y sea validado desde la fecha de ingreso y durante 3 meses despu�s. G.G. 29/09/2011.
  4782| 
  4783|         -- SE PONE EN CONMENTARIO PORQUE SEGUN MANTIS # 22568, SE PUEDE PERMITIR MAS DE UN AUMENTO
  4784|         -- POR A�O. SPPC. 03/03/2014
  4785| 
  4786|        /*IF TIPO_AMPARO = 'B' THEN
  4787|           FECHA_ING := FECHA_INGRESO_SEG(NMRO_SLCTUD,
  4788|                                          NMRO_POLIZA,
  4789|                                          CLASE_POLIZA,
  4790|                                          RAMO,
  4791|                                          '01');
  4792|           IF FECHA_ING IS NULL THEN
  4793|             RESULTADO := 76;
  4794|             RETURN;
  4795|           END IF;
  4796| 
  4797|           IF TO_CHAR(FECHA_ING, 'YYYY') = TO_CHAR(FECHA_NOVEDAD, 'YYYY') THEN
  4798|             RESULTADO := 67;
  4799|             RETURN;
  4800|           ELSE
  4801|             FECHA := TO_DATE(TO_CHAR(FECHA_ING, 'DD/MM/') ||
  4802|                              TO_CHAR(SYSDATE, 'YYYY  '),
  4803|                              'DD/MM/YYYY');
  4804|             IF TRUNC(FECHA) > TRUNC(FECHA_NOVEDAD) THEN
  4805|               RESULTADO := 67;
  4806|               RETURN;
  4807|             ELSE
  4808|               FECHA_TEMP := ADD_MONTHS(FECHA, 3);
  4809|               IF TRUNC(FECHA_NOVEDAD) != TRUNC(FECHA) THEN
  4810|                 IF TRUNC(FECHA_NOVEDAD) > FECHA_TEMP THEN
  4811|                   RESULTADO := 67;
  4812|                   RETURN;
  4813|                 ELSE
  4814|                   SELECT COUNT(9)
  4815|                     INTO CANTIDAD_AUMENTOS
  4816|                     FROM RSGOS_VGNTES_NVDDES
  4817|                    WHERE RIVN_NMRO_ITEM = NMRO_SLCTUD
  4818|                      AND RIVN_NMRO_PLZA = NMRO_POLIZA
  4819|                      AND RIVN_CLSE_PLZA = CLASE_POLIZA
  4820|                      AND RIVN_RAM_CDGO = RAMO
  4821|                      AND RIVN_CDGO_AMPRO = AMPARO
  4822|                      AND RIVN_TPO_NVDAD = '04'
  4823|                      AND TRUNC(RIVN_FCHA_NVDAD) >= TRUNC(FECHA)
  4824|                      AND TRUNC(RIVN_FCHA_NVDAD) <= TRUNC(FECHA_TEMP)
  4825|                      AND RIVN_USRIO = USUARIO;
  4826|                   IF NVL(CANTIDAD_AUMENTOS, 0) > 0 THEN
  4827|                     RESULTADO := 67;
  4828|                     RETURN;
  4829|                   END IF;
  4830|                 END IF;
  4831|               END IF;
  4832|             END IF;
  4833|           END IF;
  4834|         END IF;*/
  4835| 
  4836|       END IF;
  4837| 
  4838|       -- NO PUEDEN ASEGURAR MENOS DEL MINIMO Y MAS DEL MAXIMO. SPPC. 24/07/2007.
  4839|       IF CONCEPTO = '01' THEN
  4840|         IF FUN_VALIDA_VALOR(AMPARO, RAMO, SUCURSAL, COMPANIA, VALOR) = 'N' THEN
  4841|           Resultado := 29;
  4842|           Return;
  4843|         END IF;
  4844|       END IF;
  4845|       -- Cambio de Inmbueble
  4846|     Elsif TIPO_NOVEDAD = '07' Then
  4847|       Begin
  4848|         Select min(rivn_fcha_nvdad)
  4849|           into fecha
  4850|           from rsgos_vgntes_nvddes
  4851|          where rivn_nmro_item = NMRO_SLCTUD
  4852|            and rivn_nmro_plza = NMRO_POLIZA
  4853|            and rivn_clse_plza = CLASE_POLIZA
  4854|            and rivn_ram_cdgo = RAMO
  4855|            and rivn_cdgo_ampro = AMPARO
  4856|            and rivn_tpo_nvdad = '01';
  4857|       Exception
  4858|         when no_data_found Then
  4859|           begin
  4860|             Select ren_fcha_nvdad
  4861|               into fecha
  4862|               from rsgos_rcbos_nvdad
  4863|              where ren_cdgo_ampro = AMPARO
  4864|                and ren_nmro_item = NMRO_SLCTUD
  4865|                and ren_nmro_plza = NMRO_POLIZA
  4866|                and ren_clse_plza = CLASE_POLIZA
  4867|                and ren_ram_cdgo = RAMO
  4868|                and ren_tpo_nvdad = '01';
  4869|           Exception
  4870|             When no_data_found then
  4871|               BEGIN
  4872|                 SELECT rvi_fcha_dsde_actual
  4873|                   into fecha
  4874|                   from rsgos_vgntes
  4875|                  where rvi_nmro_item = NMRO_SLCTUD
  4876|                    and rvi_nmro_plza = NMRO_POLIZA
  4877|                    and rvi_clse_plza = CLASE_POLIZA
  4878|                    and rvi_ram_cdgo = RAMO;
  4879|               EXCEPTION
  4880|                 WHEN NO_DATA_FOUND THEN
  4881|                   RAISE_APPLICATION_ERROR(-20505, 'No ha sido reportado el ingreso de la solicitud');
  4882|                   return;
  4883|               END;
  4884|           End;
  4885|       End;
  4886|       Begin
  4887|         Select par_vlor2
  4888|           into parametro
  4889|           from Prmtros
  4890|          where par_cdgo = '2'
  4891|            and par_mdlo = '2'
  4892|            and par_vlor1 = 6
  4893|            and par_suc_cdgo = SUCURSAL
  4894|            and par_suc_cia_cdgo = COMPANIA;
  4895|       Exception
  4896|         when no_data_found Then
  4897|           RESULTADO := 83;
  4898|           return;
  4899|       End;
  4900|       dias := fu_resta_mes30(fecha_novedad, fecha, mensaje);
  4901|       If mensaje is not null then
  4902|         return;
  4903|       else
  4904|         If dias > parametro Then
  4905|           resultado := 15;
  4906|           return;
  4907|         End If;
  4908|       End if;
  4909| 
  4910|       -- Cesion
  4911|     Elsif TIPO_NOVEDAD = '06' Then
  4912|       Juridico := NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO);
  4913|       If Juridico = 1 Then
  4914|         resultado := 74;
  4915|         return;
  4916|       End if;
  4917|       Begin
  4918|         Select 1
  4919|           into retirado
  4920|           from Rsgos_Rcbos
  4921|          where rir_nmro_item = NMRO_SLCTUD
  4922|            AND rir_nmro_plza = NMRO_POLIZA
  4923|            and rir_clse_plza = CLASE_POLIZA
  4924|            and rir_ram_cdgo = RAMO;
  4925|       Exception
  4926|         when no_data_found Then
  4927|           resultado := 13;
  4928|           return;
  4929|       End;
  4930|       Begin
  4931|         Select abs(trunc(months_between(FECHA_NOVEDAD, SYSDATE)))
  4932|           into meses
  4933|           from Dual;
  4934|       End;
  4935|       Begin
  4936|         Select par_vlor2
  4937|           into parametro
  4938|           from Prmtros
  4939|          where par_cdgo = '2'
  4940|            and par_mdlo = '2'
  4941|            and par_vlor1 = 7
  4942|            and par_suc_cdgo = SUCURSAL
  4943|            and par_suc_cia_cdgo = COMPANIA;
  4944|         If meses > parametro Then
  4945|           RESULTADO := 84;
  4946|           return;
  4947|         End If;
  4948|       Exception
  4949|         when no_data_found Then
  4950|           RESULTADO := 85;
  4951|           return;
  4952|       End;
  4953|       -- Reingreso
  4954|     Elsif TIPO_NOVEDAD = '05' Then
  4955|       Juridico := NOVEDAD_JURIDICO(NMRO_SLCTUD, RAMO);
  4956|       If Juridico = 1 Then
  4957|         BEGIN
  4958|           SELECT 'S'
  4959|             INTO PERMISO
  4960|             FROM ROLES_USRIOS
  4961|            WHERE RUS_CDGO_ROL = '111'
  4962|              AND RUS_CDGO_USRIO = USUARIO;
  4963|           IF P_NOVEDAD_WEB = 'N' THEN
  4964|             RESULTADO := 74;
  4965|             RETURN;
  4966|           ELSE
  4967|             RESULTADO := 74;
  4968|             RETURN;
  4969|           END IF;
  4970|           
  4971|         existe_siniestro_ab_reingreso := 0;
  4972|            select count(*) 
  4973|             into existe_siniestro_ab_reingreso
  4974|             from avsos_snstros 
  4975|            where sna_nmro_item = NMRO_SLCTUD 
  4976|             and SNA_ESTDO_SNSTRO in ('01','02');
  4977|           IF existe_siniestro_ab_reingreso > 0 AND P_NOVEDAD_WEB = 'N' THEN
  4978|             RESULTADO := 6;
  4979|             RETURN;
  4980|           END IF;  
  4981| 
  4982|           BEGIN
  4983|             INSERT INTO RSGOS_CON_SNSTROS
  4984|             VALUES
  4985|               (NMRO_SLCTUD,
  4986|                NMRO_POLIZA,
  4987|                CLASE_POLIZA,
  4988|                RAMO,
  4989|                AMPARO,
  4990|                USER,
  4991|                SYSDATE);
  4992|           EXCEPTION
  4993|             WHEN DUP_VAL_ON_INDEX THEN
  4994|               NULL;
  4995|           END;
  4996| 
  4997|         EXCEPTION
  4998|           WHEN NO_DATA_FOUND THEN
  4999|             resultado := 6;
  5000|             return;
  5001|           WHEN OTHERS THEN
  5002|             MENSAJE := 'ERROR VALIDANDO JURIDICO ' || SQLERRM;
  5003|             RETURN;
  5004|         END;
  5005|       End if;
  5006| 
  5007|       Begin
  5008|         Select rvl_nmro_item
  5009|           into retirado
  5010|           from Rsgos_vgntes_avlor
  5011|          where rvl_cdgo_ampro = AMPARO
  5012|            and rvl_nmro_item = NMRO_SLCTUD
  5013|            AND rvl_nmro_plza = NMRO_POLIZA
  5014|            and rvl_clse_plza = CLASE_POLIZA
  5015|            and rvl_ram_cdgo = RAMO;
  5016|         resultado := 13;
  5017|         return;
  5018|       Exception
  5019|         when no_data_found Then
  5020|           null;
  5021|       End;
  5022|       Begin
  5023|         Select par_vlor2
  5024|           into parametro
  5025|           from Prmtros
  5026|          where par_cdgo = '2'
  5027|            and par_mdlo = '2'
  5028|            and par_vlor1 = 4
  5029|            and par_suc_cdgo = SUCURSAL
  5030|            and par_suc_cia_cdgo = COMPANIA;
  5031|       Exception
  5032|         when no_data_found Then
  5033|           RESULTADO := 86;
  5034|           return;
  5035|       End;
  5036|       Begin
  5037|         Select max(ren_fcha_nvdad)
  5038|           into fecha
  5039|           from Rsgos_Rcbos_Nvdad
  5040|          where ren_cdgo_ampro = AMPARO
  5041|            and ren_nmro_item = NMRO_SLCTUD
  5042|            and ren_nmro_plza = NMRO_POLIZA
  5043|            and ren_clse_plza = CLASE_POLIZA
  5044|            and ren_ram_cdgo = RAMO
  5045|            and ren_tpo_nvdad = '02';
  5046|         dias := abs(trunc(fecha - fecha_novedad));
  5047|       Exception
  5048|         when no_data_found Then
  5049|           resultado := 13;
  5050|           return;
  5051|       End;
  5052|       If dias > parametro Then
  5053|         resultado := 18;
  5054|         return;
  5055|       End If;
  5056|       -- SE ELIMINA PORQUE NO DEJA HACER LOS REINGRESOS DE AMPAROS. SPPC. 19/03/2014.
  5057|       /*If fecha = FECHA_NOVEDAD then
  5058|         resultado := 23;
  5059|         return;
  5060|       End if;*/
  5061| 
  5062|       -- SE INCLUYE PARA QUE VALIDE QUE CUANDO REINGRESEN NO INCLUYA HOGAR
  5063|       -- SI LA POLIZA NO ESTA MARCADA CON EL CONVENIO DE HOGAR O QUE
  5064|       -- EL DESTINO DEL INMUEBLE HAYA CAMBIADO. SPPC. 31/10/2012
  5065|       IF TIPO_AMPARO = 'A' Then
  5066|          V_AMPARO := NULL;
  5067|          IF FUN_TRFCION_EXTERNA(AMPARO,RAMO) = 'S' THEN
  5068|            IF FUN_ANEXO_HOGAR(NMRO_POLIZA) = 'N'THEN
  5069|              RESULTADO := 70;
  5070|              RETURN;
  5071|            END IF;
  5072| 
  5073|            -- VALIDACION TIPO INMUEBLE JRIO
  5074|            -- MANTIS 65257  GGM. 14/06/2018 POR CAMBIO DE INQUILINO HAY QUE CONSULTAR LA SOLICITUD DE ANALISIS
  5075|            BEGIN
  5076|              SELECT ARR_SES_NMRO 
  5077|                INTO V_SOLICITUD
  5078|                FROM ARRNDTRIOS
  5079|               WHERE ARR_NMRO_SLCTUD = NMRO_SLCTUD;
  5080|            EXCEPTION 
  5081|              WHEN OTHERS THEN
  5082|                V_SOLICITUD := NMRO_SLCTUD;
  5083|            END;
  5084| 
  5085|            BEGIN
  5086|              SELECT SE.SES_TPO_INMBLE
  5087|                INTO V_TPO_INM
  5088|                FROM SLCTDES_ESTDIOS SE
  5089|               WHERE SES_NMRO = V_SOLICITUD;
  5090|           EXCEPTION WHEN OTHERS THEN
  5091|             V_TPO_INM := 'X';
  5092|           END;
  5093|           
  5094|           IF P_DESTINO_INMUEBLE != 'V' THEN
  5095|             IF P_DESTINO_INMUEBLE = 'C' AND V_TPO_INM IN ('L','O')  THEN
  5096|               RESULTADO := NULL;
  5097|             ELSE
  5098|               RESULTADO := 69;
  5099|               RETURN;
  5100|             END IF;
  5101|           END IF;           
  5102|         END IF;
  5103|       END IF;
  5104|     End If;
  5105| 
  5106|   END PRC_VALIDA_MANUAL;
