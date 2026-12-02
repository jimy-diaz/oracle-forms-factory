-- Procedimientos/ACTUALIZAR_TASA.prc, líneas 1-556
     1| --
     2| -- ACTUALIZAR_TASA  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   ACMLDOS_AMPRO (Table)
     6| --   ADTRIAS (Table)
     7| --   BUSCAR_PERIODO (Function)
     8| --   CRTFCDOS (Table)
     9| --   PLZAS (Table)
    10| --   PRMTROS (Table)
    11| --   RSGOS_VGNTES (Table)
    12| --   RSGOS_VGNTES_AMPRO (Table)
    13| --   RSGOS_VGNTES_NVDDES (Table)
    14| --   RSMEN_NVDDES_CRTFCDO (Table)
    15| --   SLCTDES_ESTDIOS (Table)
    16| --   STANDARD (Package)
    17| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    18| --
    19| CREATE OR REPLACE PROCEDURE ADMSISA.ACTUALIZAR_TASA(CDGO_AMPRO VARCHAR2,CODIGO_RAMO VARCHAR2,CODIGO_SUCURSAL VARCHAR2,
    20|                             CODIGO_COMPANIA VARCHAR2,TASA NUMBER,SLCTUD NUMBER,
    21|                             CLASE VARCHAR2, POLIZA NUMBER,CODIGO_USUARIO VARCHAR2,
    22|                             MENSAJE IN OUT VARCHAR2) IS
    23|   
    24| 
    25| TPO_TSA             VARCHAR2(1);
    26| TSA_AMPRO           NUMBER(8,5);
    27| SOLICITUD           NUMBER(10);
    28| PERIODO             VARCHAR2(6);
    29| VLOR_PRMA_NTA       NUMBER(18,2);
    30| VLOR_PRMA_ANUAL     NUMBER(18,2);
    31| ANT_VLOR_PRMA_NTA   NUMBER(18,2);
    32| ANT_VLOR_PRMA_ANUAL NUMBER(18,2);
    33| CUOTAS 		    NUMBER(3);
    34| MENSAJE1            VARCHAR2(1000);
    35| VLOR_ASGRDO_TTAL    NUMBER(18,2);
    36| PRIMA_TOTAL_ANT     NUMBER(18,2);
    37| PRIMA_TOTAL         NUMBER(18,2);
    38| IVA_PRIMA_ANT       NUMBER(18,2);
    39| PRIMA 		    NUMBER(18,2);
    40| PRIMA_NETA          NUMBER(18,2);
    41| PRIMA_ANUAL         NUMBER(18,2);
    42| VALOR_RETRO	    NUMBER(18,2);
    43| VALOR_CUOTA	    NUMBER(18,2);
    44| MESES		    NUMBER(3);
    45| DESCUENTO	    NUMBER(18,2);
    46| PORC_DESCUENTO      NUMBER(4,2);
    47| IVA_PRIMA           NUMBER(18,2);
    48| IVA                 NUMBER (6,3);
    49| MENSAJE2            VARCHAR2(1000);
    50| MENSAJE3            VARCHAR2(1000);
    51| CERTIFICADO         NUMBER(10);
    52| 
    53| CURSOR C_SLCTDES_ESTDIOS IS
    54|    SELECT SES_NMRO 
    55|      FROM SLCTDES_ESTDIOS
    56|     WHERE SES_RAM_CDGO  = CODIGO_RAMO
    57|       AND SES_CLSE_PLZA = CLASE
    58|       AND SES_NMRO_PLZA = POLIZA;    
    59| 
    60| 
    61| 
    62| BEGIN
    63|   DECLARE
    64|    PROCEDURE ACTUALIZA_TASA_SOLICITUD IS 
    65|    BEGIN
    66|       BEGIN
    67|          MENSAJE := NULL;  
    68|          SELECT  RVA_VLOR_ASGRDO_TTAL, RVA_VLOR_PRMA_NTA, RVA_VLOR_PRMA_ANUAL, RVA_TPO_TSA, RVA_TSA_AMPRO,RVA_PRCNTJE_DSCNTO
    69|            INTO  VLOR_ASGRDO_TTAL, ANT_VLOR_PRMA_NTA, ANT_VLOR_PRMA_ANUAL,TPO_TSA,TSA_AMPRO,PORC_DESCUENTO  
    70|            FROM  RSGOS_VGNTES_AMPRO
    71|           WHERE  RVA_CDGO_AMPRO = CDGO_AMPRO
    72|             AND  RVA_RAM_CDGO   = CODIGO_RAMO
    73|             AND  RVA_NMRO_ITEM  = SOLICITUD 
    74|             AND  RVA_NMRO_PLZA  = POLIZA
    75|             AND  RVA_CLSE_PLZA  = CLASE;
    76|          EXCEPTION 
    77|             WHEN NO_DATA_FOUND THEN
    78|                MENSAJE := 'El Amparo no esta  Asegurado'||CDGO_AMPRO||' RAMO '||' SOL '|| TO_CHAR(SOLICITUD)||
    79|                           ' POL '||TO_CHAR(POLIZA) ||' CLASE '||CLASE ;
    80|             WHEN OTHERS THEN 
    81|                MENSAJE := 'Error al Recuperar el Amparo Vigente '||SQLERRM;
    82|       END;
    83| 
    84| /* BUSCAR LA CUOTA QUE TIENEN LIQUIDADOS LOS AMPAROS ADICIONALES*/
    85| 
    86|       IF CDGO_AMPRO != '01' THEN
    87|        BEGIN
    88|         SELECT RIVN_VLOR_DFRNCIA INTO VALOR_CUOTA
    89|           FROM RSGOS_VGNTES_NVDDES
    90|          WHERE RIVN_CDGO_AMPRO = CDGO_AMPRO
    91|            AND RIVN_RAM_CDGO = CODIGO_RAMO
    92| 	   AND RIVN_NMRO_ITEM = SOLICITUD
    93| 	   AND RIVN_NMRO_PLZA = POLIZA
    94| 	   AND RIVN_CLSE_PLZA = CLASE
    95| 	   AND RIVN_TPO_NVDAD = '11'
    96| 	   AND TO_CHAR(RIVN_FCHA_NVDAD,'MMYYYY') = PERIODO;
    97|         EXCEPTION
    98| 	   WHEN NO_DATA_FOUND THEN
    99|               NULL;
   100| 	   WHEN OTHERS THEN	
   101| 	     MENSAJE := 'Error al consultar la retroactividad';
   102|        END;
   103|       END IF;     
   104| 
   105| /*    SI EL TIPO DE TASA Y LA TASA SON IGUALES A LA EXISTENTES EN RIESGOS_VIGENTES_AMPARO NO 
   106|       REALIZA EL PROCESO */ 
   107|       IF TSA_AMPRO <> TASA THEN
   108|          IF MENSAJE IS NULL THEN
   109|             IF TPO_TSA = 'M' THEN 
   110|               PRIMA := ((VLOR_ASGRDO_TTAL * TASA)/100);
   111|               DESCUENTO := (PRIMA * PORC_DESCUENTO ) / 100;
   112|               PRIMA := PRIMA - DESCUENTO;
   113|               PRIMA_NETA  := PRIMA * (100/( IVA + 100));
   114|               IVA_PRIMA   := (PRIMA_NETA * (IVA/100));
   115|               PRIMA_TOTAL := PRIMA;
   116|               PRIMA_ANUAL := PRIMA * 12;
   117|             ELSIF TPO_TSA = 'U' THEN
   118|               PRIMA:=(VLOR_ASGRDO_TTAL* TASA)/100;
   119|               DESCUENTO := (PRIMA * PORC_DESCUENTO ) / 100;
   120|               PRIMA := PRIMA - DESCUENTO;
   121|               PRIMA_NETA  := PRIMA * (100/( IVA + 100));
   122|               IVA_PRIMA   := (PRIMA_NETA * (IVA/100));
   123|               PRIMA_TOTAL := PRIMA;
   124|               PRIMA_ANUAL := 0;
   125|             ELSIF  TPO_TSA = 'A' THEN
   126|               PRIMA := ((VLOR_ASGRDO_TTAL * TASA)/100);
   127|               DESCUENTO := (PRIMA * PORC_DESCUENTO ) / 100;
   128|               PRIMA := PRIMA - DESCUENTO;
   129|               PRIMA_NETA  := PRIMA * (100/( IVA + 100))*12;
   130|               IVA_PRIMA   := (PRIMA_NETA * (IVA/100))*12;
   131|               PRIMA_TOTAL := PRIMA*12;
   132|               PRIMA_ANUAL := PRIMA * 12;
   133|             ELSE
   134|                MENSAJE := 'El Tipo de Tasa no se esta Manejando ';
   135|             END IF;
   136|        ELSE
   137|          MENSAJE := 'La tasa es igual, por lo tanto no se reliquidara el riesgo.';
   138|        END IF; 
   139|          IF MENSAJE IS NULL THEN 
   140|            BEGIN
   141|             UPDATE RSGOS_VGNTES_AMPRO
   142|                SET RVA_TSA_AMPRO        = TASA,
   143|                    RVA_VLOR_PRMA_NTA    = PRIMA_NETA,
   144|                    RVA_VLOR_PRMA_ANUAL  = PRIMA_ANUAL  
   145|              WHERE  RVA_CDGO_AMPRO = CDGO_AMPRO
   146|                AND  RVA_RAM_CDGO   = CODIGO_RAMO
   147|                AND  RVA_NMRO_ITEM  = SOLICITUD 
   148|                AND  RVA_NMRO_PLZA  = POLIZA
   149|                AND  RVA_CLSE_PLZA  = CLASE;
   150|           EXCEPTION
   151|               WHEN OTHERS THEN
   152|                 MENSAJE := 'Error al actualizar el amparo';
   153|           END;
   154|              IF SQL%NOTFOUND THEN
   155|                 MENSAJE := 'No Se pudo Actualizar la Prima en el Amparo Vigente';
   156|              ELSE
   157|                 INSERT INTO ADTRIAS 
   158|                 VALUES ('RSGOS_VGNTES_AMPROS',CDGO_AMPRO,CODIGO_RAMO,TO_CHAR( SOLICITUD),TO_CHAR( POLIZA), CLASE,null,
   159|                         null,null,null,null,'TASA',TO_CHAR(TSA_AMPRO),TO_CHAR(TASA),'2',CODIGO_USUARIO,SYSDATE,'Cambio de Tasa');
   160|              BEGIN
   161|                 UPDATE RSGOS_VGNTES
   162|                    SET RVI_VLOR_PRMA_NTA     =  RVI_VLOR_PRMA_NTA-ANT_VLOR_PRMA_NTA+PRIMA_NETA,         
   163|                        RVI_VLOR_PRMA_ANUAL  =  RVI_VLOR_PRMA_ANUAL-ANT_VLOR_PRMA_ANUAL  + PRIMA_ANUAL    
   164|                  WHERE  RVI_RAM_CDGO   = CODIGO_RAMO
   165|                    AND  RVI_NMRO_ITEM  = SOLICITUD 
   166|                    AND  RVI_NMRO_PLZA  = POLIZA
   167|                    AND  RVI_CLSE_PLZA  = CLASE;  
   168|              EXCEPTION
   169|                 WHEN OTHERS THEN
   170|                   MENSAJE := 'Error al actualizar rsgos vgntes';
   171|              END;
   172|                  IF SQL%NOTFOUND THEN
   173|                     MENSAJE := 'No Se pudo Actualizar la Prima en el Riesgo Vigente';    
   174|                  ELSE
   175|                    IF CDGO_AMPRO != '01'THEN
   176|                     IF VALOR_CUOTA !=0 THEN
   177| 		     CUOTAS := ANT_VLOR_PRMA_NTA / VALOR_CUOTA;
   178|                      IVA_PRIMA_ANT   := (VALOR_CUOTA*IVA)/100; 
   179|                      PRIMA_TOTAL_ANT := VALOR_CUOTA+IVA_PRIMA_ANT;
   180|                      PRIMA_NETA := PRIMA_NETA / CUOTAS;
   181|                      PRIMA_TOTAL := PRIMA_TOTAL/CUOTAS;
   182|                      IVA_PRIMA  := IVA_PRIMA /CUOTAS;
   183|                      BEGIN
   184|                        UPDATE CRTFCDOS
   185|                           SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - VALOR_CUOTA+PRIMA_NETA,  
   186|                               CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - PRIMA_TOTAL_ANT + PRIMA_TOTAL,
   187|                               CER_VLOR_IVA = CER_VLOR_IVA - IVA_PRIMA_ANT + IVA_PRIMA
   188|                         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
   189|                           AND CER_NMRO_PLZA = POLIZA
   190|                           AND CER_CLSE_PLZA = CLASE
   191|                           AND CER_RAM_CDGO = CODIGO_RAMO;
   192|                      EXCEPTION
   193|                        WHEN OTHERS THEN
   194|                         MENSAJE := 'Error al actualizar crtfcdos';
   195|                      END;
   196|                      IF SQL%NOTFOUND THEN
   197|                        MENSAJE:='ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
   198|                      ELSE
   199|                        BEGIN
   200|                         UPDATE ACMLDOS_AMPRO
   201|                            SET ACA_PRMA_NTA = ACA_PRMA_NTA- VALOR_CUOTA+PRIMA_NETA
   202|                          WHERE ACA_NMRO_CRTFCDO = CERTIFICADO
   203|                            AND ACA_NMRO_PLZA  = POLIZA
   204|     	  		   AND ACA_CLSE_PLZA = CLASE
   205| 			   AND ACA_RAM_CDGO  = CODIGO_RAMO
   206| 			   AND ACA_CDGO_AMPRO = CDGO_AMPRO;
   207|                         EXCEPTION
   208|                           WHEN OTHERS THEN
   209|                              MENSAJE := 'Error al actualizar acumulados amparo';
   210|                         END;
   211|                         IF SQL%NOTFOUND THEN
   212|                           MENSAJE := 'Error al actualizar acumulados amparo';
   213|                         ELSE
   214|                           BEGIN
   215|                            UPDATE RSMEN_NVDDES_CRTFCDO
   216|                               SET RNC_VLOR_PRMA = RNC_VLOR_PRMA - (VALOR_CUOTA* CUOTAS)+ (PRIMA_NETA*CUOTAS)
   217|                             WHERE RNC_NMRO_CRTFCDO = CERTIFICADO
   218|                               AND RNC_NMRO_PLZA  = POLIZA
   219|        			      AND RNC_CLSE_PLZA = CLASE
   220| 			      AND RNC_RAM_CDGO  = CODIGO_RAMO
   221| 			      AND RNC_CDGO_AMPRO = CDGO_AMPRO;
   222|                           EXCEPTION
   223| 			    WHEN OTHERS THEN
   224|  			      MENSAJE := 'Error al actualizar resumen novedades certificado.'||SQLERRM||'1';
   225|  			  END;
   226|                           IF SQL%NOTFOUND THEN
   227|    			     MENSAJE := 'Error al actualizar resumen novedades certificado.'||SQLERRM||'2';
   228|                   	   ELSE                      
   229|                               UPDATE RSGOS_VGNTES_NVDDES
   230|   		       		 SET RIVN_VLOR_DFRNCIA = PRIMA_NETA
   231|                                WHERE RIVN_CDGO_AMPRO = CDGO_AMPRO
   232|    	    	  	     	 AND RIVN_RAM_CDGO = CODIGO_RAMO
   233| 				 AND RIVN_NMRO_ITEM = SOLICITUD
   234| 				 AND RIVN_NMRO_PLZA = POLIZA
   235| 				 AND RIVN_CLSE_PLZA = CLASE
   236| 				 AND RIVN_TPO_NVDAD = '11';
   237| 			      IF SQL%NOTFOUND THEN
   238| 				MENSAJE:= 'Error al actualizar la retroactividad';
   239| 			      END IF;
   240|                           END IF;
   241|                         END IF;
   242|                      END IF;
   243| 		    ELSE  
   244| 			
   245| 		     /* YA SE COBRARON LAS CUOTAS DE LOS AMPAROS ADICIONALES EN PERIODOS ANTERIORES*/
   246|                      IVA_PRIMA_ANT   := (ANT_VLOR_PRMA_NTA*IVA)/100; 
   247|                      PRIMA_TOTAL_ANT := ANT_VLOR_PRMA_NTA+IVA_PRIMA_ANT;
   248|                      BEGIN
   249|                        UPDATE CRTFCDOS
   250|                           SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - ANT_VLOR_PRMA_NTA + PRIMA_NETA,  
   251|                               CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - PRIMA_TOTAL_ANT + PRIMA_TOTAL,
   252|                               CER_VLOR_IVA = CER_VLOR_IVA - IVA_PRIMA_ANT + IVA_PRIMA
   253|                         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
   254|                           AND CER_NMRO_PLZA = POLIZA
   255|                           AND CER_CLSE_PLZA = CLASE
   256|                           AND CER_RAM_CDGO = CODIGO_RAMO;
   257|                      EXCEPTION
   258|                        WHEN OTHERS THEN
   259|                         MENSAJE := 'Error al actualizar crtfcdos';
   260|                      END;
   261|                      IF SQL%NOTFOUND THEN
   262|                        MENSAJE:='ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
   263|                      ELSE
   264|                        BEGIN
   265|                          UPDATE ACMLDOS_AMPRO
   266|                            SET ACA_PRMA_NTA = ACA_PRMA_NTA- ANT_VLOR_PRMA_NTA + PRIMA_NETA
   267|                          WHERE ACA_NMRO_CRTFCDO = CERTIFICADO
   268|                            AND ACA_NMRO_PLZA  = POLIZA
   269|     	  		   AND ACA_CLSE_PLZA = CLASE
   270| 			   AND ACA_RAM_CDGO  = CODIGO_RAMO
   271| 			   AND ACA_CDGO_AMPRO = CDGO_AMPRO;
   272|                         EXCEPTION
   273|                           WHEN OTHERS THEN
   274|                              MENSAJE := 'Error al actualizar acumulados amparo';
   275|                         END;
   276|                         IF SQL%NOTFOUND THEN
   277|                           MENSAJE := 'Error al actualizar acumulados amparo';
   278| 			  RETURN;
   279|                         ELSE
   280|                           BEGIN
   281|                            UPDATE RSMEN_NVDDES_CRTFCDO
   282|                               SET RNC_VLOR_PRMA = RNC_VLOR_PRMA - ANT_VLOR_PRMA_NTA+ PRIMA_NETA
   283|                             WHERE RNC_NMRO_CRTFCDO = CERTIFICADO
   284|                               AND RNC_NMRO_PLZA  = POLIZA
   285|        			      AND RNC_CLSE_PLZA = CLASE
   286| 			      AND RNC_RAM_CDGO  = CODIGO_RAMO
   287| 			      AND RNC_CDGO_AMPRO = CDGO_AMPRO;
   288|                           EXCEPTION
   289| 			    WHEN OTHERS THEN
   290|  			      null;
   291|  			  END;
   292|                           IF SQL%NOTFOUND THEN
   293|    			    null;
   294|                   	   ELSE                      
   295|                               INSERT INTO RSGOS_VGNTES_NVDDES
   296|                               (RIVN_FCHA_NVDAD,RIVN_CDGO_AMPRO,RIVN_RAM_CDGO,RIVN_NMRO_ITEM,
   297| 			       RIVN_NMRO_PLZA,RIVN_CLSE_PLZA,RIVN_TPO_NVDAD,RIVN_VLOR_DFRNCIA,
   298| 			       RIVN_FCHA_MDFCCION,RIVN_USRIO)
   299|                               VALUES(TO_DATE('01'||PERIODO,'DDMMYYYY'),CDGO_AMPRO,CODIGO_RAMO,SOLICITUD,
   300| 			       POLIZA,CLASE,'11',PRIMA_NETA-ANT_VLOR_PRMA_NTA,
   301|  			       SYSDATE,USER);
   302| 			      IF SQL%NOTFOUND THEN
   303| 				MENSAJE:= 'Error al insertar la diferencia de valor';
   304| 			      END IF;
   305|                           END IF;
   306|                         END IF;
   307|                      END IF;
   308| 
   309| 
   310|                       
   311|                     END IF;
   312|                    ELSE
   313|                     BEGIN
   314|                        IVA_PRIMA_ANT   := (ANT_VLOR_PRMA_NTA*IVA)/100; 
   315|                        PRIMA_TOTAL_ANT := ANT_VLOR_PRMA_NTA+IVA_PRIMA_ANT;
   316|                      BEGIN
   317|                        UPDATE CRTFCDOS
   318|                           SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - ANT_VLOR_PRMA_NTA+PRIMA_NETA,  
   319|                               CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - PRIMA_TOTAL_ANT + PRIMA_TOTAL,
   320|                               CER_VLOR_IVA = CER_VLOR_IVA - IVA_PRIMA_ANT + IVA_PRIMA
   321|                         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
   322|                           AND CER_NMRO_PLZA = POLIZA
   323|                           AND CER_CLSE_PLZA = CLASE
   324|                           AND CER_RAM_CDGO = CODIGO_RAMO;
   325|                     EXCEPTION
   326|                       WHEN OTHERS THEN
   327|                         MENSAJE := 'Error al actualizar crtfcdos';
   328|                     END;
   329|                         IF SQL%NOTFOUND THEN
   330|                            MENSAJE:='ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
   331|                         ELSE
   332|                           IF CDGO_AMPRO = '01' THEN
   333|                           BEGIN
   334|                            UPDATE PLZAS
   335|                               SET POL_VLOR_PRMA_NTA = POL_VLOR_PRMA_NTA - ANT_VLOR_PRMA_NTA+PRIMA_NETA,  
   336|                                   POL_VLOR_PRMA_TTAL = POL_VLOR_PRMA_TTAL - PRIMA_TOTAL_ANT + PRIMA_TOTAL,
   337|                                   POL_VLOR_PRMA_ANUAL = POL_VLOR_PRMA_ANUAL - ANT_VLOR_PRMA_ANUAL+ PRIMA_ANUAL,
   338| 				  POL_VLOR_IVA        = POL_VLOR_IVA - IVA_PRIMA_ANT + IVA_PRIMA
   339|                             WHERE POL_NMRO_PLZA = POLIZA
   340|                               AND POL_CDGO_CLSE = CLASE
   341|                               AND POL_RAM_CDGO = CODIGO_RAMO;
   342|                           EXCEPTION
   343|                             WHEN OTHERS THEN
   344|                              MENSAJE := 'Error al actualizar crtfcdos';
   345|                           END;
   346|                             IF SQL%NOTFOUND THEN
   347|                                MENSAJE:='ERROR EN LA ACTUALIZACION DE LA POLIZA';
   348|                             ELSE
   349|                              BEGIN
   350|                                UPDATE ACMLDOS_AMPRO
   351|                                   SET ACA_PRMA_NTA = ACA_PRMA_NTA- ANT_VLOR_PRMA_NTA+PRIMA_NETA
   352|                                 WHERE ACA_NMRO_CRTFCDO = CERTIFICADO
   353|                                   AND ACA_NMRO_PLZA  = POLIZA
   354|        				  AND ACA_CLSE_PLZA = CLASE
   355| 				  AND ACA_RAM_CDGO  = CODIGO_RAMO
   356| 				  AND ACA_CDGO_AMPRO = CDGO_AMPRO;
   357|                              EXCEPTION
   358|                                 WHEN OTHERS THEN
   359|                                   MENSAJE := 'Error al actualizar acumulados amparo';
   360|                              END;
   361|                               IF SQL%NOTFOUND THEN
   362|                                  MENSAJE := 'Error al actualizar acumulados amparo';
   363|                                ELSE
   364|                                  BEGIN
   365| 			          SELECT RIVN_VLOR_DFRNCIA INTO VALOR_RETRO
   366|                                     FROM RSGOS_VGNTES_NVDDES
   367|                                    WHERE RIVN_CDGO_AMPRO = CDGO_AMPRO
   368| 				     AND RIVN_RAM_CDGO = CODIGO_RAMO
   369| 				     AND RIVN_NMRO_ITEM = SOLICITUD
   370| 				     AND RIVN_NMRO_PLZA = POLIZA
   371| 				     AND RIVN_CLSE_PLZA = CLASE
   372| 				     AND RIVN_TPO_NVDAD = '12'
   373| 		 		     AND TO_CHAR(RIVN_FCHA_NVDAD,'MMYYYY') = PERIODO;
   374| 				 EXCEPTION
   375| 				    WHEN NO_DATA_FOUND THEN
   376| 					NULL;
   377| 				    WHEN OTHERS THEN	
   378| 					MENSAJE := 'Error al consultar la retroactividad';
   379| 				 END;
   380|                                  IF VALOR_RETRO != 0 THEN
   381| 				    MESES := VALOR_RETRO / ANT_VLOR_PRMA_NTA;
   382|                                     BEGIN
   383|                                     UPDATE RSGOS_VGNTES_NVDDES
   384| 				       SET RIVN_VLOR_DFRNCIA = MESES * PRIMA_NETA
   385|                                    WHERE RIVN_CDGO_AMPRO = CDGO_AMPRO
   386| 				     AND RIVN_RAM_CDGO = CODIGO_RAMO
   387| 				     AND RIVN_NMRO_ITEM = SOLICITUD
   388| 				     AND RIVN_NMRO_PLZA = POLIZA
   389| 				     AND RIVN_CLSE_PLZA = CLASE
   390| 				     AND RIVN_TPO_NVDAD = '12'
   391| 		 		     AND TO_CHAR(RIVN_FCHA_NVDAD,'MMYYYY') = PERIODO;					
   392| 				   IF SQL%NOTFOUND THEN
   393| 					MENSAJE:= 'Error al actualizar la retroactividad';
   394| 				   ELSE
   395|                     		     BEGIN
   396| 		                       UPDATE CRTFCDOS
   397|                 		          SET CER_VLOR_PRMA_NTA = CER_VLOR_PRMA_NTA - (ANT_VLOR_PRMA_NTA*MESES)+(PRIMA_NETA*MESES),  
   398| 		                              CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - (PRIMA_TOTAL_ANT*MESES) + (PRIMA_TOTAL*MESES),
   399| 		                              CER_VLOR_IVA = CER_VLOR_IVA - (IVA_PRIMA_ANT*MESES) + (IVA_PRIMA*MESES)
   400| 		                        WHERE CER_NMRO_CRTFCDO = CERTIFICADO
   401| 		                          AND CER_NMRO_PLZA = POLIZA
   402| 		                          AND CER_CLSE_PLZA = CLASE
   403| 		                          AND CER_RAM_CDGO = CODIGO_RAMO;
   404| 		                    EXCEPTION
   405| 		                      WHEN OTHERS THEN
   406| 		                        MENSAJE := 'Error al actualizar crtfcdos';
   407| 		                    END;
   408| 		                    IF SQL%NOTFOUND THEN
   409| 		                           MENSAJE:='ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
   410|                 		    END IF;
   411| 				   END IF;
   412|                                    EXCEPTION
   413| 				     WHEN OTHERS THEN
   414| 					MENSAJE:= 'Error al actualizar la retroactividad';
   415| 				   END;
   416|                                  END IF;           
   417| 				END IF;
   418| --                               END IF;
   419|                             END IF;
   420|                           END IF;
   421| 			 END IF;
   422|                     END;
   423|                         END IF;
   424|                  END IF;   
   425|              END IF;
   426|          END IF;
   427| 
   428|          IF MENSAJE IS NULL THEN 
   429|           BEGIN
   430|            UPDATE RSGOS_VGNTES_AMPRO
   431|               SET  RVA_TSA_AMPRO   	= TASA,
   432|          	   RVA_FCHA_MDFCCION	= SYSDATE
   433| 	    WHERE RVA_CDGO_AMPRO	= CDGO_AMPRO
   434| 	      AND RVA_RAM_CDGO 		= CODIGO_RAMO
   435| 	      AND RVA_NMRO_ITEM		= SOLICITUD
   436| 	      AND RVA_NMRO_PLZA		= POLIZA
   437| 	      AND RVA_CLSE_PLZA		= CLASE;
   438|          EXCEPTION
   439| 	   WHEN OTHERS THEN
   440|              BEGIN
   441|   	       MENSAJE3 := MENSAJE3||TO_CHAR(SOLICITUD)|| ',';
   442|                ROLLBACK;  
   443|              END;
   444|           END;
   445|           COMMIT;
   446|          ELSE
   447|             IF MENSAJE3 IS NULL THEN 
   448|                 MENSAJE3 := 'FALLA EN LAS SOLICITUDES ';
   449|             END IF; 
   450|             MENSAJE3 := MENSAJE3||TO_CHAR(SOLICITUD)|| ',';
   451|             ROLLBACK;
   452|          END IF;
   453|     END IF;
   454| END;
   455| 
   456| 
   457| 
   458| 
   459| /* PROCESO PRINCIPAL */
   460| BEGIN
   461|    MENSAJE3 := NULL;
   462|    BEGIN
   463|     SELECT POL_NMRO_CRTFCDO
   464|       INTO CERTIFICADO
   465|       FROM PLZAS
   466|      WHERE POL_NMRO_PLZA =  POLIZA
   467|        AND POL_CDGO_CLSE = CLASE
   468|        AND POL_RAM_CDGO = CODIGO_RAMO;
   469|    EXCEPTION
   470|      WHEN NO_DATA_FOUND THEN
   471|        MENSAJE := 'Error consultando el certificado de la poliza';
   472|        RETURN;       
   473|    END; 
   474|   
   475|    IF CERTIFICADO = 0 THEN
   476|     BEGIN
   477|       PERIODO := BUSCAR_PERIODO(MENSAJE2);
   478|       IF MENSAJE2 IS NOT NULL THEN
   479|         MENSAJE := MENSAJE2;
   480|         RETURN;
   481|       END IF;
   482|       /*  TRAE EL CERTIFICADO VIGENTE */
   483|        BEGIN
   484|         SELECT CER_NMRO_CRTFCDO INTO CERTIFICADO
   485|           FROM CRTFCDOS
   486|          WHERE CER_NMRO_PLZA= POLIZA
   487|            AND CER_RAM_CDGO = CODIGO_RAMO 
   488|            AND TO_CHAR(CER_FCHA_DSDE_ACTUAL,'MMYYYY')=PERIODO;
   489|        EXCEPTION 
   490|          WHEN NO_DATA_FOUND THEN
   491|             MENSAJE := 'No se Encontro el Certificado';
   492|             RETURN;
   493|          WHEN OTHERS THEN 
   494|             MENSAJE := 'Error al Recuperar el Certificado '||SQLERRM; 
   495|             RETURN;
   496| 
   497|        END; 
   498|     END;
   499|    END IF;
   500| 
   501| 
   502| /* TRAE EL VALOR DEL IVA */
   503|    BEGIN
   504|       SELECT PAR_VLOR2 INTO IVA
   505|         FROM PRMTROS
   506|        WHERE PAR_CDGO = '4'
   507|          AND PAR_MDLO = '6'
   508|          AND PAR_VLOR1= '01'
   509|          AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION) FROM PRMTROS
   510|        		                   WHERE PAR_VLOR1='01' 	
   511|                                      AND PAR_MDLO='6'
   512| 			 	     AND PAR_CDGO='4');
   513|       EXCEPTION WHEN NO_DATA_FOUND THEN
   514|         MENSAJE:='ERROR EN LA BUSQUEDA DEL IVA'; 
   515|         RETURN;
   516|       WHEN OTHERS THEN
   517|         MENSAJE:='ERROR EN LA BUSQUEDA DEL IVA'; 
   518|         RETURN;
   519|    END;
   520| 
   521|    IF SLCTUD IS NOT NULL THEN
   522|       SOLICITUD := SLCTUD; 
   523|       PERIODO   := BUSCAR_PERIODO(MENSAJE1);
   524|       IF MENSAJE IS NOT NULL THEN
   525|         MENSAJE := MENSAJE1;
   526|       END IF;
   527|       ACTUALIZA_TASA_SOLICITUD;
   528|    ELSE
   529|       OPEN C_SLCTDES_ESTDIOS;
   530|       LOOP
   531|          FETCH C_SLCTDES_ESTDIOS INTO SOLICITUD;
   532|          IF C_SLCTDES_ESTDIOS%NOTFOUND THEN
   533|             EXIT;
   534|          ELSE
   535|             ACTUALIZA_TASA_SOLICITUD;
   536|          END IF; 
   537|       END LOOP; 
   538|       CLOSE C_SLCTDES_ESTDIOS;
   539|       IF MENSAJE3 IS NOT NULL THEN
   540|          MENSAJE := MENSAJE3;
   541|       END IF;
   542|    END IF; 
   543|  END;
   544| END;
   545| 
   546| 
   547| 
   548| 
   549| 
   550|  
   551| 
   552| 
   553| 
   554| 
   555| /
