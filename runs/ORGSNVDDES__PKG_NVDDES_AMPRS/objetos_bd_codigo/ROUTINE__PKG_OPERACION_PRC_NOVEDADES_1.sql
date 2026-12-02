-- Packages/PKG_OPERACION.pkb, líneas 11641-12307
 11641|   PROCEDURE PRC_NOVEDADES(SOLICITUD     IN NUMBER,
 11642|                           POLIZA        IN NUMBER,
 11643|                           CLASE_POLIZA  IN VARCHAR2,
 11644|                           RAMO          IN VARCHAR2,
 11645|                           SUCURSAL      IN VARCHAR2,
 11646|                           COMPANIA      IN VARCHAR2,
 11647|                           FECHA_NOVEDAD IN OUT DATE,
 11648|                           AMPARO        IN VARCHAR2,
 11649|                           CONCEPTO      IN VARCHAR2,
 11650|                           VALOR_ANT     IN NUMBER,
 11651|                           CERTIFICADO   IN NUMBER,
 11652|                           VALOR         IN NUMBER,
 11653|                           NOVEDAD       IN VARCHAR2,
 11654|                           ENTRO         IN OUT NUMBER,
 11655|                           MODULO        IN VARCHAR2,
 11656|                           MENSAJE       IN OUT VARCHAR2,
 11657|                           USUARIO       IN VARCHAR2,
 11658|                           CESION        IN VARCHAR2,
 11659|                           COBRAR        IN VARCHAR2,
 11660|                           PERIODO       IN VARCHAR2,
 11661|                           TIPO_TASA_P   IN VARCHAR2,
 11662|                           TASA_P        IN NUMBER,
 11663|                           P_NOVEDAD_WEB IN VARCHAR2) IS
 11664| 
 11665|     TIPO_RIESGO         VARCHAR2(1);
 11666|     FECHA_PERIODO       DATE;
 11667|     MENSAJE2            VARCHAR2(1000);
 11668|     TPO_IDEN            VARCHAR2(2);
 11669|     IVA                 PLZAS.POL_PRCNTJE_IVA%TYPE;
 11670|     NMRO_IDEN           PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE;
 11671|     TASA_GENERAL        RSGOS_VGNTES_AMPRO.RVA_TSA_AMPRO%TYPE;
 11672|     TASA                RSGOS_VGNTES_AMPRO.RVA_TSA_AMPRO%TYPE;
 11673|     VALOR_ASEGURADO     NUMBER(16, 2);
 11674|     TIPO_TASA           VARCHAR2(1);
 11675|     DESCUENTO           NUMBER(4, 2);
 11676|     TIPO_VALOR          VARCHAR2(1);
 11677|     VALOR_BASE          VARCHAR2(4);
 11678|     SUMA                VARCHAR2(1) := 'S';
 11679|     SMTRIA_RSGO         VARCHAR2(1) := 'N';
 11680|     SMTRIA_PLZA         VARCHAR2(1) := 'N';
 11681|     TIENE_DEDUCIBLE     VARCHAR2(1) := 'N';
 11682|     MENSAJEVB           VARCHAR2(500);
 11683|     PORC_DEDUCIBLE      NUMBER := 0;
 11684|     TPO_DEDUCIBLE       VARCHAR2(5);
 11685|     --FECHA               DATE;
 11686|     EXISTE              NUMBER;
 11687|     CUOTAS              NUMBER := 0;
 11688|     PRIMA_NETA          NUMBER := 0;
 11689|     MNMO_DEDUCIBLE      NUMBER := 0;
 11690|     PRIMA_NETA_ANUAL    NUMBER := 0;
 11691|     PRIMA_ANUAL         NUMBER := 0;
 11692|     PRIMA_ANUAL_ANT     NUMBER := 0;
 11693|     PRIMA_NETA_ANT      NUMBER := 0;
 11694|     PRIMA_TOTAL         NUMBER := 0;
 11695|     PRIMA_TOTAL_ANT     NUMBER := 0;
 11696|     IVA_PRIMA           NUMBER := 0;
 11697|     IVA_PRIMA_ANT       NUMBER := 0;
 11698|     RETRO_NETA          NUMBER := 0;
 11699|     RETRO_ANUAL         NUMBER := 0;
 11700|     RETRO_TOTAL         NUMBER := 0;
 11701|     IVA_RETRO           NUMBER := 0;
 11702|     RETRO_NETA_ANT      NUMBER := 0;
 11703|     RETRO_ANUAL_ANT     NUMBER := 0;
 11704|     RETRO_TOTAL_ANT     NUMBER := 0;
 11705|     IVA_RETRO_ANT       NUMBER := 0;
 11706|     VALOR_ASEGURADO_ANT NUMBER := 0;
 11707|     VALOR_DESCUENTO     NUMBER := 0;
 11708|     VALOR_DESCUENTO_ANT NUMBER := 0;
 11709|     SOL_INQ             NUMBER;
 11710|     PORC_DESCUENTO      NUMBER := 0;
 11711|     TARIFA_EXTERNA      AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
 11712|     --IVA_ANT             NUMBER;
 11713| 
 11714|     CURSOR TASAS(AMPARO VARCHAR2) IS
 11715|       SELECT TAP_TSA_BSCA, TAP_TPO_TSA, TAP_DSCNTO_TMDOR, TAP_NMRO_CUOTAS
 11716|         FROM TRFA_AMPROS_PRDCTO
 11717|        WHERE TAP_CDGO_AMPRO = AMPARO
 11718|          AND TAP_RAM_CDGO = RAMO
 11719|          AND TAP_SUC_CDGO = SUCURSAL
 11720|          AND TAP_CIA_CDGO = COMPANIA
 11721|          AND TAP_TPO_PLZA = 'C';
 11722|     CURSOR VALORES(VALOR VARCHAR2) IS
 11723|       SELECT VPR_TPO_VLOR,
 11724|              VPR_SMTORIA_RSGO_SN,
 11725|              VPR_SMTORIA_PLZA_SN,
 11726|              VPR_VLOR_BASE
 11727|         FROM VLRES_PRDCTO
 11728|        WHERE VPR_RAM_CDGO = RAMO
 11729|          AND VPR_CDGO = VALOR;
 11730| 
 11731|     CURSOR TASAS_RIESGO(AMPARO VARCHAR2) IS
 11732|       SELECT RVA_TPO_TSA
 11733|         FROM RSGOS_VGNTES_AMPRO
 11734|        WHERE RVA_CDGO_AMPRO = AMPARO
 11735|          AND RVA_RAM_CDGO = RAMO
 11736|          AND RVA_NMRO_ITEM = SOLICITUD
 11737|          AND RVA_NMRO_PLZA = POLIZA
 11738|          AND RVA_CLSE_PLZA = CLASE_POLIZA;
 11739| 
 11740|   BEGIN
 11741| 
 11742|     -- Trae numero identificacion inquilino principal
 11743|     BEGIN
 11744|       SELECT ARR_SES_NMRO
 11745|         INTO SOL_INQ
 11746|         FROM ARRNDTRIOS
 11747|        WHERE ARR_NMRO_SLCTUD = SOLICITUD;
 11748|     EXCEPTION
 11749|       WHEN NO_DATA_FOUND THEN
 11750|         MENSAJE := 'ERROR.NO SE PUEDE ENCONTRAR EL ARRENDATARIO DE LA SOLICITUD';
 11751|     END;
 11752| 
 11753|     BEGIN
 11754|       SELECT ARR_TPO_IDNTFCCION, ARR_NMRO_IDNTFCCION
 11755|         INTO TPO_IDEN, NMRO_IDEN
 11756|         FROM ARRNDTRIOS
 11757|        WHERE ARR_NMRO_SLCTUD = SOL_INQ
 11758|          AND ARR_SES_NMRO = ARR_NMRO_SLCTUD;
 11759|     EXCEPTION
 11760|       WHEN NO_DATA_FOUND THEN
 11761|         MENSAJE := 'NO SE PUEDE ENCONTRAR EL ARRENDATARIO DE LA SOLICITUD';
 11762|         RETURN;
 11763|     END;
 11764|     FECHA_PERIODO := TO_DATE('01' || PERIODO, 'DDMMYYYY');
 11765|     -- Trae el ultimo certificado abierto para la poliza de la solicitud
 11766|     -- Busqueda tasas para cada amparo
 11767| 
 11768|     OPEN TASAS(AMPARO);
 11769|     FETCH TASAS
 11770|       INTO TASA_GENERAL, TIPO_TASA, DESCUENTO, CUOTAS;
 11771|     IF TASAS%NOTFOUND THEN
 11772|       MENSAJE := 'ERROR EN LA TASA DEL AMPARO ' || AMPARO || sqlerrm;
 11773|       ROLLBACK;
 11774|       RETURN;
 11775|     END IF;
 11776|     CLOSE TASAS;
 11777| 
 11778|     -- Determinar que valores suman al riesgo y a la poliza
 11779|     OPEN VALORES(CONCEPTO);
 11780|     FETCH VALORES
 11781|       INTO TIPO_VALOR, SMTRIA_RSGO, SMTRIA_PLZA, VALOR_BASE;
 11782|     IF VALORES%NOTFOUND THEN
 11783|       MENSAJE := 'ERROR EN DATOS DEL VALOR ' || CONCEPTO;
 11784|       ROLLBACK;
 11785|       RETURN;
 11786|     END IF;
 11787|     CLOSE VALORES;
 11788|     VALOR_ASEGURADO     := VALOR;
 11789|     VALOR_ASEGURADO_ANT := VALOR_ANT;
 11790| 
 11791|     -- Trae deducibles del amparo y si se suman para el valor asegurado
 11792|     BEGIN
 11793|       SELECT APR_SMA_VLOR_ASGRDO_SN,
 11794|              APR_TNE_DDCBLE_SN,
 11795|              APR_PRCNTJE_DDCBLE,
 11796|              APR_TPO_DDCBLE,
 11797|              APR_VLOR_DDCBLE_MNMO,
 11798|              APR_TRFCION_EXTRNA
 11799|         INTO SUMA,
 11800|              TIENE_DEDUCIBLE,
 11801|              PORC_DEDUCIBLE,
 11802|              TPO_DEDUCIBLE,
 11803|              MNMO_DEDUCIBLE,
 11804|              TARIFA_EXTERNA
 11805|         FROM AMPROS_PRDCTO
 11806|        WHERE APR_CDGO_AMPRO = AMPARO;
 11807|     EXCEPTION
 11808|       WHEN NO_DATA_FOUND THEN
 11809|         MENSAJE := 'ERROR EN AMPARO ' || AMPARO;
 11810|         ROLLBACK;
 11811|         RETURN;
 11812|     END;
 11813| 
 11814|     OPEN TASAS_RIESGO(AMPARO);
 11815|     FETCH TASAS_RIESGO
 11816|       INTO TIPO_RIESGO;
 11817|     IF TASAS_RIESGO%NOTFOUND THEN
 11818|       NULL;
 11819|     END IF;
 11820|     CLOSE TASAS_RIESGO;
 11821| 
 11822|     -- Trae el porcentaje de IVA definido
 11823|     BEGIN
 11824|       SELECT PAR_VLOR2
 11825|         INTO IVA
 11826|         FROM PRMTROS
 11827|        WHERE PAR_CDGO = '4'
 11828|          AND PAR_MDLO = '6'
 11829|          AND PAR_VLOR1 = '01'
 11830|          AND PAR_FCHA_CREACION =
 11831|              (SELECT MAX(PAR_FCHA_CREACION)
 11832|                 FROM PRMTROS
 11833|                WHERE PAR_VLOR1 = '01'
 11834|                  AND PAR_MDLO = '6'
 11835|                  AND PAR_CDGO = '4');
 11836|     EXCEPTION
 11837|       WHEN NO_DATA_FOUND THEN
 11838|         MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
 11839|         ROLLBACK;
 11840|         RETURN;
 11841|       WHEN OTHERS THEN
 11842|         MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
 11843|         ROLLBACK;
 11844|         RETURN;
 11845|     END;
 11846| 
 11847|     /* VERIFICAR SI YA TIENE UNA NOVEDAD PARA EL PERIODO */
 11848|     IF ENTRO = 0 THEN
 11849|        -- SE ELIMINA PORQUE CON LA NUEVA CONDICION DE HACER VARIOS AUMENTOS EN UN MES
 11850|        -- SPPC. 03/03/2014
 11851|      /* Begin
 11852|         select rivn_fcha_nvdad
 11853|           into fecha
 11854|           from rsgos_vgntes_nvddes
 11855|          where rivn_nmro_item = SOLICITUD
 11856|            and rivn_nmro_plza = POLIZA
 11857|            and rivn_clse_plza = CLASE_POLIZA
 11858|            and rivn_ram_cdgo = RAMO
 11859|            and rivn_cdgo_ampro = AMPARO
 11860|            and TO_CHAR(rivn_fcha_nvdad, 'MM/YYYY') =
 11861|                TO_CHAR(FECHA_PERIODO, 'MM/YYYY');
 11862|         if fecha = FECHA_NOVEDAD then
 11863|           MENSAJE := 'SOLO SE PUEDE REGISTRAR UNA NOVEDAD POR PERIODO.';
 11864|           ROLLBACK;
 11865|           RETURN;
 11866|         End if;*/
 11867|         IF P_NOVEDAD_WEB = 'S' THEN
 11868|           -- G.G.M. 26/09/2011 Para validar que no se pueda realizar el ingreso y retiro o aumento en
 11869|           -- el mismo periodo
 11870|           SELECT COUNT(8)
 11871|             INTO EXISTE
 11872|             FROM RSGOS_VGNTES_NVDDES B
 11873|            WHERE B.RIVN_NMRO_ITEM = SOLICITUD
 11874|              AND TO_CHAR(B.RIVN_FCHA_MDFCCION, 'MMYYYY') =
 11875|                  TO_CHAR(FECHA_PERIODO, 'MMYYYY')
 11876|              AND B.RIVN_TPO_NVDAD = '01';
 11877|           IF EXISTE > 0 AND NOVEDAD IN ('04', '02') THEN
 11878|              /*
 11879|               Autor: Darwin Serrano
 11880|               Fecha de Modificaci�n: 10/10/2022
 11881|               Objetivo: Se incluye validaci�n para que no valide si existe mas de una novedad en un periodo para aumentos de 
 11882|                         clausula penal
 11883|             */
 11884|               
 11885|             IF NOVEDAD = '04' AND AMPARO = '13' AND CONCEPTO = '32' THEN
 11886|                NULL; 
 11887|             ELSE
 11888|                MENSAJE := ' SOLO SE PUEDE REGISTRAR UNA NOVEDAD POR PERIODO.';
 11889|                ROLLBACK;
 11890|                RETURN;
 11891|             END IF ;
 11892|           END IF;
 11893|         END IF;
 11894|       /*Exception
 11895|         When no_data_found then
 11896|           null;
 11897|         WHEN too_many_rows THEN
 11898|           NULL;
 11899|       End;*/
 11900|     END IF;
 11901| 
 11902|     -- Calculo de las primas para el amparo
 11903|     IF NOVEDAD = '02' AND TIPO_RIESGO NOT IN ('M', 'U') THEN
 11904|       PRC_LIQUIDACION_T(SOLICITUD,
 11905|                     NOVEDAD,
 11906|                     RAMO,
 11907|                     POLIZA,
 11908|                     FECHA_NOVEDAD,
 11909|                     CLASE_POLIZA,
 11910|                     AMPARO,
 11911|                     CONCEPTO,
 11912|                     VALOR_ANT,
 11913|                     VALOR,
 11914|                     IVA,
 11915|                     PERIODO,
 11916|                     USUARIO,
 11917|                     PRIMA_NETA_ANT,
 11918|                     PRIMA_NETA,
 11919|                     PRIMA_TOTAL_ANT,
 11920|                     PRIMA_TOTAL,
 11921|                     PRIMA_ANUAL_ANT,
 11922|                     PRIMA_ANUAL,
 11923|                     IVA_PRIMA_ANT,
 11924|                     IVA_PRIMA,
 11925|                     PORC_DESCUENTO,
 11926|                     CUOTAS,
 11927|                     MENSAJE2,
 11928|                     TASA,
 11929|                     TIPO_TASA,
 11930|                     TIPO_TASA_P,
 11931|                     TASA_P,
 11932|                     SUCURSAL,
 11933|                     COMPANIA);
 11934|     ELSE
 11935| 
 11936|       PRC_LIQUIDACION(SOLICITUD,
 11937|                   RAMO,
 11938|                   POLIZA,
 11939|                   FECHA_NOVEDAD,
 11940|                   CLASE_POLIZA,
 11941|                   AMPARO,
 11942|                   CONCEPTO,
 11943|                   VALOR_ANT,
 11944|                   VALOR,
 11945|                   IVA,
 11946|                   PERIODO,
 11947|                   USUARIO,
 11948|                   PRIMA_NETA_ANT,
 11949|                   PRIMA_NETA,
 11950|                   PRIMA_TOTAL_ANT,
 11951|                   PRIMA_TOTAL,
 11952|                   PRIMA_ANUAL_ANT,
 11953|                   PRIMA_ANUAL,
 11954|                   IVA_PRIMA_ANT,
 11955|                   IVA_PRIMA,
 11956|                   PORC_DESCUENTO,
 11957|                   CUOTAS,
 11958|                   MENSAJE2,
 11959|                   TASA,
 11960|                   TIPO_TASA,
 11961|                   TIPO_TASA_P,
 11962|                   TASA_P,
 11963|                   SUCURSAL,
 11964|                   COMPANIA,
 11965|                   NOVEDAD);
 11966| 
 11967|       IF MENSAJE2 IS NOT NULL THEN
 11968|         MENSAJE := MENSAJE2;
 11969|         ROLLBACK;
 11970|         RETURN;
 11971|       END IF;
 11972|     END IF;
 11973| 
 11974|     -- traer la fecha de retiro de la solicitud.
 11975|     TRAER_FECHA_RETIRO(FECHA_NOVEDAD,
 11976|                        PERIODO,
 11977|                        SOLICITUD,
 11978|                        RAMO,
 11979|                        POLIZA,
 11980|                        CLASE_POLIZA,
 11981|                        AMPARO,
 11982|                        NOVEDAD,
 11983|                        MENSAJE);
 11984| 
 11985|     -- verificar si la fecha de la novedad es anterior  a la del periodo actual, para calcular
 11986|     -- la prima retroactiva.
 11987|     PRC_CALCULAR_RETROACTIVIDAD(FECHA_NOVEDAD,
 11988|                             PERIODO,
 11989|                             PRIMA_NETA,
 11990|                             PRIMA_ANUAL,
 11991|                             PRIMA_TOTAL,
 11992|                             IVA_PRIMA,
 11993|                             PRIMA_NETA_ANT,
 11994|                             PRIMA_ANUAL_ANT,
 11995|                             PRIMA_TOTAL_ANT,
 11996|                             IVA_PRIMA_ANT,
 11997|                             VALOR_DESCUENTO,
 11998|                             VALOR_DESCUENTO_ANT,
 11999|                             RETRO_NETA,
 12000|                             RETRO_ANUAL,
 12001|                             RETRO_TOTAL,
 12002|                             IVA_RETRO,
 12003|                             RETRO_NETA_ANT,
 12004|                             RETRO_ANUAL_ANT,
 12005|                             RETRO_TOTAL_ANT,
 12006|                             IVA_RETRO_ANT,
 12007|                             MODULO,
 12008|                             CESION,
 12009|                             TIPO_TASA,
 12010|                             MENSAJE2);
 12011|     IF MENSAJE2 IS NOT NULL THEN
 12012|       MENSAJE := MENSAJE2;
 12013|       ROLLBACK;
 12014|       RETURN;
 12015|     END IF;
 12016| 
 12017|     -- Ingreso novedades segun el tipo
 12018|     PRC_INGRESOS(NOVEDAD,
 12019|              SOLICITUD,
 12020|              POLIZA,
 12021|              CLASE_POLIZA,
 12022|              RAMO,
 12023|              FECHA_NOVEDAD,
 12024|              CERTIFICADO,
 12025|              NMRO_IDEN,
 12026|              TPO_IDEN,
 12027|              VALOR_ASEGURADO,
 12028|              VALOR_ANT,
 12029|              VALOR,
 12030|              PRIMA_NETA_ANT,
 12031|              PRIMA_NETA,
 12032|              PRIMA_ANUAL_ANT,
 12033|              PRIMA_ANUAL,
 12034|              ENTRO,
 12035|              USUARIO,
 12036|              MENSAJE2);
 12037| 
 12038|     IF MENSAJE2 IS NOT NULL THEN
 12039|       MENSAJE := MENSAJE2;
 12040|       ROLLBACK;
 12041|       RETURN;
 12042|     END IF;
 12043| 
 12044|     -- Actualiza valores del riesgo
 12045|     PRC_ACTUALIZA_VALOR(NOVEDAD,
 12046|                     SOLICITUD,
 12047|                     POLIZA,
 12048|                     CLASE_POLIZA,
 12049|                     RAMO,
 12050|                     CERTIFICADO,
 12051|                     CONCEPTO,
 12052|                     AMPARO,
 12053|                     VALOR_ANT,
 12054|                     VALOR,
 12055|                     USUARIO,
 12056|                     MENSAJE2);
 12057|     IF MENSAJE2 IS NOT NULL THEN
 12058|       MENSAJE := MENSAJE2;
 12059|       ROLLBACK;
 12060|       RETURN;
 12061|     END IF;
 12062| 
 12063|     --   Actualiza el concepto que agrupa el valor
 12064|     PRC_ACTUALIZA_VALORES(NOVEDAD,
 12065|                       SOLICITUD,
 12066|                       POLIZA,
 12067|                       CLASE_POLIZA,
 12068|                       RAMO,
 12069|                       CERTIFICADO,
 12070|                       CONCEPTO,
 12071|                       AMPARO,
 12072|                       VALOR_ANT,
 12073|                       VALOR,
 12074|                       ENTRO,
 12075|                       USUARIO,
 12076|                       MENSAJE2);
 12077| 
 12078|     IF MENSAJE2 IS NOT NULL THEN
 12079|       MENSAJE := MENSAJE2;
 12080|       ROLLBACK;
 12081|       RETURN;
 12082|     END IF;
 12083| 
 12084|     -- Ingresa arrendatarios en el riesgo
 12085|     PRC_ARRENDATARIOS(NOVEDAD,
 12086|                   SOLICITUD,
 12087|                   POLIZA,
 12088|                   CLASE_POLIZA,
 12089|                   RAMO,
 12090|                   AMPARO,
 12091|                   CONCEPTO,
 12092|                   CERTIFICADO,
 12093|                   ENTRO,
 12094|                   USUARIO,
 12095|                   MENSAJE2);
 12096| 
 12097|     IF MENSAJE2 IS NOT NULL THEN
 12098|       IF MENSAJE2 LIKE '%restringido%' THEN
 12099|         NULL;
 12100|       ELSE
 12101|          MENSAJE := MENSAJE2;
 12102|         ROLLBACK;
 12103|         RETURN;
 12104|       END IF;
 12105|     END IF;
 12106| 
 12107|     -- Crea el valor para el amparo
 12108|     PRC_AMPAROS(NOVEDAD,
 12109|             SOLICITUD,
 12110|             POLIZA,
 12111|             CLASE_POLIZA,
 12112|             RAMO,
 12113|             AMPARO,
 12114|             CONCEPTO,
 12115|             CERTIFICADO,
 12116|             VALOR_ASEGURADO_ANT,
 12117|             VALOR_ASEGURADO,
 12118|             PRIMA_NETA_ANT,
 12119|             PRIMA_NETA,
 12120|             PRIMA_NETA_ANUAL,
 12121|             PRIMA_ANUAL_ANT,
 12122|             PRIMA_ANUAL,
 12123|             TIPO_TASA,
 12124|             TASA,
 12125|             TPO_DEDUCIBLE,
 12126|             PORC_DEDUCIBLE,
 12127|             MNMO_DEDUCIBLE,
 12128|             TPO_IDEN,
 12129|             NMRO_IDEN,
 12130|             PORC_DESCUENTO,
 12131|             IVA,
 12132|             ENTRO,
 12133|             USUARIO,
 12134|             FECHA_NOVEDAD,
 12135|             MENSAJE2);
 12136| 
 12137|     IF MENSAJE2 IS NOT NULL THEN
 12138|       IF MENSAJE2 LIKE '%restringido%' THEN
 12139|         NULL;
 12140|       ELSE
 12141|          MENSAJE := MENSAJE2;
 12142|         ROLLBACK;
 12143|         RETURN;
 12144|       END IF;
 12145|     END IF;
 12146| 
 12147|     -- Actualiza los valores para el amparo
 12148| 
 12149|     PRC_ACTUALIZA_AMPAROS(NOVEDAD,
 12150|                           SOLICITUD,
 12151|                           POLIZA,
 12152|                           CLASE_POLIZA,
 12153|                           RAMO,
 12154|                           CONCEPTO,
 12155|                           CERTIFICADO,
 12156|                           AMPARO,
 12157|                           VALOR_ANT,
 12158|                           VALOR,
 12159|                           PRIMA_NETA,
 12160|                           PRIMA_NETA_ANT,
 12161|                           IVA_PRIMA,
 12162|                           IVA_PRIMA_ANT,
 12163|                           TASA,
 12164|                           USUARIO,
 12165|                           MENSAJE2);
 12166|     IF MENSAJE2 IS NOT NULL THEN
 12167|       IF MENSAJE2 LIKE '%restringido%' THEN
 12168|         NULL;
 12169|       ELSE
 12170|          MENSAJE := MENSAJE2;
 12171|         ROLLBACK;
 12172|         RETURN;
 12173|       END IF;
 12174|     END IF;
 12175| 
 12176|     -- Inserta en la tabla de novedades
 12177|     PRC_INSERTA_NOVEDAD(NOVEDAD,
 12178|                     SOLICITUD,
 12179|                     POLIZA,
 12180|                     CLASE_POLIZA,
 12181|                     RAMO,
 12182|                     FECHA_NOVEDAD,
 12183|                     CONCEPTO,
 12184|                     AMPARO,
 12185|                     CERTIFICADO,
 12186|                     VALOR_ANT,
 12187|                     VALOR,
 12188|                     VALOR_ASEGURADO_ANT,
 12189|                     VALOR_ASEGURADO,
 12190|                     ENTRO,
 12191|                     USUARIO,
 12192|                     FECHA_PERIODO,
 12193|                     CESION,
 12194|                     MENSAJE2);
 12195|     IF MENSAJE2 IS NOT NULL THEN
 12196|       IF MENSAJE2 LIKE '%restringido%' THEN
 12197|         NULL;
 12198|       ELSE
 12199|          MENSAJE := MENSAJE2;
 12200|         ROLLBACK;
 12201|         RETURN;
 12202|       END IF;
 12203|     END IF;
 12204| 
 12205| 	IF NOVEDAD = '04' AND AMPARO = '13' THEN
 12206|         NULL;
 12207|     ELSE
 12208|     -- Actualizar valores asegurados y de primas para los ingresos al seguro
 12209|     PRC_VALORES_PRIMAS(NOVEDAD,
 12210|                    FECHA_NOVEDAD,
 12211|                    POLIZA,
 12212|                    CLASE_POLIZA,
 12213|                    RAMO,
 12214|                    AMPARO,
 12215|                    CERTIFICADO,
 12216|                    SOLICITUD,
 12217|                    PRIMA_NETA_ANT,
 12218|                    PRIMA_NETA,
 12219|                    PRIMA_TOTAL_ANT,
 12220|                    PRIMA_TOTAL,
 12221|                    PRIMA_ANUAL_ANT,
 12222|                    PRIMA_ANUAL,
 12223|                    VALOR_ASEGURADO_ANT,
 12224|                    VALOR_ASEGURADO,
 12225|                    IVA,
 12226|                    IVA_PRIMA_ANT,
 12227|                    IVA_PRIMA,
 12228|                    RETRO_NETA,
 12229|                    RETRO_ANUAL,
 12230|                    RETRO_TOTAL,
 12231|                    IVA_RETRO,
 12232|                    RETRO_NETA_ANT,
 12233|                    RETRO_ANUAL_ANT,
 12234|                    RETRO_TOTAL_ANT,
 12235|                    IVA_RETRO_ANT,
 12236|                    PERIODO,
 12237|                    CUOTAS,
 12238|                    ENTRO,
 12239|                    USUARIO,
 12240|                    MENSAJE2,
 12241|                    CESION,
 12242|                    COBRAR,
 12243|                    TIPO_TASA);
 12244|     IF MENSAJE2 IS NOT NULL THEN
 12245|       IF MENSAJE2 LIKE '%restringido%' THEN
 12246|         NULL;
 12247|       ELSE
 12248|          MENSAJE := MENSAJE2;
 12249|         ROLLBACK;
 12250|         RETURN;
 12251|       END IF;
 12252|     END IF;
 12253|    END IF;
 12254|     --  Borra los valores de la solicitud a retirar o las tablas de historicos si ha
 12255|     --   sido un reingreso
 12256|     PRC_BORRAR_REGISTROS(NOVEDAD,
 12257|                      SOLICITUD,
 12258|                      POLIZA,
 12259|                      CLASE_POLIZA,
 12260|                      RAMO,
 12261|                      CONCEPTO,
 12262|                      AMPARO);
 12263| 
 12264|     -- INCLUIR DATOS EN LA AUDITORIA
 12265|     IF ENTRO = 0 THEN
 12266|       insertar_auditoria('RSGOS_VGNTES_NVDDES',
 12267|                          to_char(sysdate),
 12268|                          AMPARO,
 12269|                          RAMO,
 12270|                          TO_CHAR(SOLICITUD),
 12271|                          TO_CHAR(POLIZA),
 12272|                          NOVEDAD,
 12273|                          NULL,
 12274|                          NULL,
 12275|                          NULL,
 12276|                          NULL,
 12277|                          'RIVN_VLOR_DFRNCIA',
 12278|                          TO_CHAR(VALOR_ANT),
 12279|                          TO_CHAR(VALOR),
 12280|                          MODULO,
 12281|                          USUARIO,
 12282|                          SYSDATE,
 12283|                          'control de datos de novedades.',
 12284|                          MENSAJE);
 12285| 
 12286|     END IF;
 12287| 
 12288|     -- VERIFICA QUE LOS CONCEPTOS TENGAN VALOR BASE
 12289|     -- MANTIS 58109 03/10/2017 GGM.
 12290|     IF NOVEDAD IN ('01','05') THEN
 12291|       MENSAJEVB  := NULL;
 12292|       PRC_VALOR_BASE(SOLICITUD,
 12293|                      CONCEPTO,
 12294|                      POLIZA,
 12295|                      CLASE_POLIZA,
 12296|                      RAMO,
 12297|                      AMPARO,
 12298|                      USUARIO,
 12299|                      MENSAJEVB);
 12300|       IF MENSAJEVB IS NOT NULL THEN
 12301|         MENSAJE := MENSAJEVB;
 12302|         ROLLBACK;
 12303|         RETURN;
 12304|       END IF;
 12305|     END IF;
 12306| 
 12307|   END PRC_NOVEDADES;
