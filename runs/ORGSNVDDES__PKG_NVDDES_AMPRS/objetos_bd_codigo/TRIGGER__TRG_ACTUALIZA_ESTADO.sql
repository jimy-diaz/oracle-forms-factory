-- Triggers/TRG_ACTUALIZA_ESTADO.trg, líneas 1-356
     1| --
     2| -- TRG_ACTUALIZA_ESTADO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   DETALLE_CASOS_COBRAR (Table)
     7| --   DEUDAS_CLIENTES (Table)
     8| --   INCONSISTENCIAS_DEUDAS (Table)
     9| --   PKG_INTERFAZ_JURIDICO (Package)
    10| --   PLZAS (Table)
    11| --   PRC_INSERTA_INCONSISTENCIAS_D (Procedure)
    12| --   DEUDAS_CLIENTES (Synonym)
    13| --   DBMS_STANDARD (Package)
    14| --   STANDARD (Package)
    15| --
    16| CREATE OR REPLACE TRIGGER ADMSISA.TRG_ACTUALIZA_ESTADO
    17| BEFORE UPDATE ON ADMSISA.AVSOS_SNSTROS FOR EACH ROW
    18| DECLARE
    19| vError inconsistencias_deudas.observaciones%type;
    20| TPO_ID           PLZAS.POL_PRS_TPO_IDNTFCCION%TYPE;
    21| NMRO_ID          PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE;
    22| SUC_CDGO         PLZAS.POL_SUC_CDGO%TYPE;
    23| SUC_TERCERO      PLZAS.POL_SUC_TRCRO%TYPE;
    24| V_TIPO           VARCHAR2(1);
    25| EXISTE           NUMBER;
    26| V_FECHA          DATE;
    27| V_VALOR          NUMBER;
    28| V_COBRADOR       VARCHAR2(10);
    29| V_COMPANIA       VARCHAR2(2);
    30| 
    31| BEGIN
    32|   IF UPDATING THEN
    33|     IF :OLD.SNA_NMRO_PLZA != :NEW.SNA_NMRO_PLZA THEN
    34|       SELECT POL_PRS_TPO_IDNTFCCION,POL_PRS_NMRO_IDNTFCCION,POL_SUC_CDGO,POL_SUC_TRCRO
    35|         INTO TPO_ID,NMRO_ID,SUC_CDGO,SUC_TERCERO
    36|         FROM PLZAS
    37|        WHERE POL_NMRO_PLZA = :NEW.SNA_NMRO_PLZA;
    38|        
    39|       UPDATE DEUDAS_CLIENTES DE
    40|           SET DE.NUMERO_POLIZA = :NEW.SNA_NMRO_PLZA,
    41|               DE.TIPO_ID_AGENTE = TPO_ID,
    42|               DE.NUMERO_ID_AGENTE = NMRO_ID,
    43|               DE.CODIGO_SUCURSAL = SUC_CDGO,
    44|               DE.SECUENCIA_SUCURSAL_AGENTE = SUC_TERCERO,
    45|               DE.USUARIO_MODIFICACION = :NEW.SNA_USRIO
    46|         WHERE DE.NUMERO_OBLIGACION = :OLD.SNA_NMRO_ITEM
    47|           AND DE.FECHA_INICIO_SINIESTRO = :OLD.SNA_FCHA_SNSTRO;
    48|           
    49|       IF SQL%NOTFOUND THEN
    50|         vError := 'Error Actualizando la p�liza en deudas_clientes. TRG_ACTUALIZA_ESTADO. '||SQLERRM;
    51|         prc_inserta_inconsistencias_d(:NEW.SNA_NMRO_ITEM, :NEW.SNA_FCHA_SNSTRO, vError, user, sysdate);
    52|       END IF;    
    53|     END IF;
    54|     
    55|     IF :OLD.SNA_ESTDO_SNSTRO != :NEW.SNA_ESTDO_SNSTRO THEN      
    56|       UPDATE DEUDAS_CLIENTES DE
    57|          SET DE.ESTADO_SINIESTRO = :NEW.SNA_ESTDO_SNSTRO,
    58|              DE.USUARIO_MODIFICACION = :NEW.SNA_USRIO
    59|        WHERE DE.NUMERO_OBLIGACION = :OLD.SNA_NMRO_ITEM
    60|          AND DE.FECHA_INICIO_SINIESTRO = :OLD.SNA_FCHA_SNSTRO;
    61|       
    62|       IF SQL%NOTFOUND THEN
    63|         vError := 'Error Actualizando el estado del siniestro. TRG_ACTUALIZA_ESTADO. '||SQLERRM;
    64|         prc_inserta_inconsistencias_d(:NEW.SNA_NMRO_ITEM, :NEW.SNA_FCHA_SNSTRO, vError, user, sysdate);
    65|       END IF;    
    66|     END IF;
    67|     
    68|     IF :OLD.SNA_ESTDO_PGO != :NEW.SNA_ESTDO_PGO THEN      
    69|       UPDATE DEUDAS_CLIENTES DE
    70|          SET DE.ESTADO_PAGO = :NEW.SNA_ESTDO_PGO,
    71|              DE.USUARIO_MODIFICACION = :NEW.SNA_USRIO
    72|        WHERE DE.NUMERO_OBLIGACION = :OLD.SNA_NMRO_ITEM
    73|          AND DE.FECHA_INICIO_SINIESTRO = :OLD.SNA_FCHA_SNSTRO;
    74|       
    75|       IF SQL%NOTFOUND THEN
    76|         vError := 'Error Actualizando el estado del siniestro. TRG_ACTUALIZA_ESTADO. '||SQLERRM;
    77|         prc_inserta_inconsistencias_d(:OLD.SNA_NMRO_ITEM, :OLD.SNA_FCHA_SNSTRO, vError, user, sysdate);
    78|       END IF;
    79|     END IF;
    80|   END IF;
    81|   
    82|   -- se debe cerrar el alistamiento en PSAIJ cuando el estado de siniestro es anulado --
    83|   IF :OLD.SNA_ESTDO_SNSTRO = '01' AND :NEW.SNA_ESTDO_SNSTRO IN ('06') THEN
    84|     -- Modificado 30/08/2013 GCHL - GGM. se quita del trigger de deudas_clientes para que cierre
    85|     -- el alistamiento y no d� error de tabla mutante en jur�dico
    86|     BEGIN
    87|       PKG_INTERFAZ_JURIDICO.PRC_TERMINA_ANULADO (:OLD.SNA_NMRO_SNSTRO,
    88|                                                  'U',
    89| 		 	                                           'TRG_ACTUALIZA_ESTADO',
    90|                                                  :NEW.SNA_USRIO);
    91|       EXCEPTION WHEN OTHERS THEN
    92|           BEGIN
    93|             vError := SUBSTR('Error en trigger TRG_DEUDAS_CLIENTES. Actualizado el estado del alistamiento '||SQLERRM,0,240);
    94|             INSERT INTO INCONSISTENCIAS_DEUDAS (SOLICITUD, FECHA_MORA, OBSERVACIONES, USUARIO, FECHA_CREACION)
    95|                 VALUES  (:NEW.SNA_NMRO_SNSTRO, SYSDATE, vError, :NEW.SNA_USRIO, SYSDATE);
    96| 
    97|             EXCEPTION WHEN others THEN
    98|                         NULL;
    99|       END;
   100|     END;       
   101| 
   102|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...
   103|     /*IF :OLD.SNA_ESTDO_SNSTRO IN ('01') THEN
   104|       V_TIPO := 'N';
   105|     ELSE
   106|       V_TIPO := 'V';
   107|     END IF;
   108|     
   109|     BEGIN
   110|       PKG_CARTERA.PRC_ELIMINAR_CASO_CARTERA(:NEW.SNA_NMRO_SNSTRO, :NEW.SNA_RAM_CDGO,:NEW.SNA_ESTDO_SNSTRO,V_TIPO);
   111|     EXCEPTION WHEN others THEN
   112|                 RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   113|     END;*/
   114|     BEGIN -- se adiciona el update no mas...
   115|       UPDATE DETALLE_CASOS_COBRAR D
   116|          SET D.ESTADO_CASO  = 'R',
   117|              D.GESTION      = 'C'
   118|        WHERE D.NUMERO_SINIESTRO     = :NEW.SNA_NMRO_SNSTRO;
   119|          
   120|       EXCEPTION WHEN OTHERS THEN 
   121|                   NULL;
   122|     END;        
   123|   END IF;
   124|   
   125|   -- SI SE DESISTE EL SINIESTRO, SE DEBE DESCONTAR EL CASO DE LA CARTERA DISTRIBUIDA.SPPC.
   126|   IF :OLD.SNA_ESTDO_SNSTRO = '01' AND :NEW.SNA_ESTDO_SNSTRO = '04' THEN
   127|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...
   128|     /*BEGIN
   129|       PKG_CARTERA.PRC_ELIMINAR_CASO_CARTERA(:NEW.SNA_NMRO_SNSTRO, :NEW.SNA_RAM_CDGO,:NEW.SNA_ESTDO_SNSTRO ,'N');
   130|       EXCEPTION WHEN others THEN
   131|                   RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   132|     END;*/
   133|     BEGIN -- se adiciona el update no mas...
   134|       UPDATE DETALLE_CASOS_COBRAR D
   135|          SET D.ESTADO_CASO  = 'R',
   136|              D.GESTION      = 'C'
   137|        WHERE D.NUMERO_SINIESTRO     = :NEW.SNA_NMRO_SNSTRO;
   138|          
   139|       EXCEPTION WHEN OTHERS THEN 
   140|                   NULL;
   141|     END;        
   142|   ELSIF :NEW.SNA_ESTDO_SNSTRO = '03' THEN
   143|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...
   144|     /*BEGIN
   145|       PKG_CARTERA.PRC_ELIMINAR_CASO_CARTERA(:NEW.SNA_NMRO_SNSTRO, :NEW.SNA_RAM_CDGO,:NEW.SNA_ESTDO_SNSTRO ,'V');
   146|       EXCEPTION WHEN others THEN
   147|                   RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   148|     END;*/
   149|     BEGIN -- se adiciona el update no mas...
   150|       UPDATE DETALLE_CASOS_COBRAR D
   151|          SET D.ESTADO_CASO  = 'R',
   152|              D.GESTION      = 'C'
   153|        WHERE D.NUMERO_SINIESTRO     = :NEW.SNA_NMRO_SNSTRO;
   154|          
   155|       EXCEPTION WHEN OTHERS THEN 
   156|                   NULL;
   157|     END;        
   158|   END IF;
   159| 
   160|   -- SI SE TRASLADA EL CASO A JUR�DICO DEBE RETIRAR EL SINIESTRO DE LA LISTA DE CASOS A COBRAR DEL COBRADOR. SPPC. 11/03/2015
   161|   IF :OLD.SNA_TPO_CBRNZA = 'C' AND :NEW.SNA_TPO_CBRNZA = 'J' THEN
   162|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...
   163|     /*BEGIN
   164|       PKG_CARTERA.PRC_ELIMINAR_CASO_CARTERA(:NEW.SNA_NMRO_SNSTRO, :NEW.SNA_RAM_CDGO,'03' ,'V');
   165|       EXCEPTION WHEN others THEN
   166|                   RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   167|     END;*/
   168|     BEGIN -- se adiciona el update no mas...
   169|       UPDATE DETALLE_CASOS_COBRAR D
   170|          SET D.ESTADO_CASO  = 'R',
   171|              D.GESTION      = 'C'
   172|        WHERE D.NUMERO_SINIESTRO     = :NEW.SNA_NMRO_SNSTRO;
   173|          
   174|       EXCEPTION WHEN OTHERS THEN 
   175|                   NULL;
   176|     END;        
   177|   END IF;
   178| 
   179|   -- SI SE CAMBIA DE ESTADO A OBJETADO EL SINIESTRO NO SE DEBE CONTAR ESE VALOR EN SUS CASOS AL COBRAR DEL COBRADOR. DPO
   180|   IF :OLD.SNA_ESTDO_PGO != '03' AND :NEW.SNA_ESTDO_PGO = '03' THEN
   181|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...      
   182|     /*BEGIN
   183|       SELECT p.pol_suc_cdgo, p.pol_suc_cia_cdgo
   184|       INTO SUC_CDGO, V_COMPANIA
   185|       FROM PLZAS p
   186|       WHERE p.pol_nmro_plza = :NEW.SNA_NMRO_PLZA;
   187| 
   188|       BEGIN
   189|         SELECT d.VALOR_DEUDA_INICIAL, d.COBRADOR
   190|           INTO V_VALOR, V_COBRADOR
   191|           FROM DETALLE_CASOS_COBRAR d
   192|          WHERE d.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO;
   193| 
   194|          UPDATE DETALLE_CASOS_COBRAR D
   195|             SET D.VALOR_DEUDA_INICIAL = 0
   196|           WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO;
   197| 
   198|          UPDATE DISTRIBUCION_COBRADORES D
   199|             SET D.TOTAL_CARTERA = D.TOTAL_CARTERA - V_VALOR,
   200|                 D.TOTAL_CARTERA_NUEVA = D.TOTAL_CARTERA_NUEVA - V_VALOR
   201|           WHERE D.COBRADOR = V_COBRADOR;
   202| 
   203|          UPDATE DISTRIBUCION_CASOS_SUCURSAL S
   204|             SET S.TOTAL_CARTERA_NUEVA = S.TOTAL_CARTERA_NUEVA - V_VALOR,
   205|                 S.TOTAL_CARTERA = S.TOTAL_CARTERA - V_VALOR
   206|           WHERE S.SUCURSAL = SUC_CDGO
   207|             AND S.COMPANIA = V_COMPANIA;
   208| 
   209|          UPDATE DISTRIBUCION_CASOS C
   210|             SET C.TOTAL_CARTERA_NUEVA = C.TOTAL_CARTERA_NUEVA - V_VALOR,
   211|                 C.TOTAL_CARTERA = C.TOTAL_CARTERA - V_VALOR;
   212| 
   213|          EXCEPTION WHEN NO_DATA_FOUND THEN
   214|             NULL;
   215|       END;
   216|       EXCEPTION WHEN others THEN
   217|                   RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   218|     END;*/
   219|     NULL;
   220|   END IF;
   221| 
   222|   -- SI SE CAMBIA DE ESTADO CUANDO SE SUBSANA SE DEBE CONTAR ESE VALOR EN SUS CASOS AL COBRAR DEL COBRADOR. DPO
   223|   IF :OLD.SNA_ESTDO_PGO = '03' AND :NEW.SNA_ESTDO_PGO != '03' THEN
   224|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...      
   225|     /*BEGIN
   226|       SELECT p.pol_suc_cdgo, p.pol_suc_cia_cdgo
   227|       INTO SUC_CDGO, V_COMPANIA
   228|       FROM PLZAS p
   229|       WHERE p.pol_nmro_plza = :NEW.SNA_NMRO_PLZA;
   230| 
   231|       V_VALOR := PKG_CONSULTA_CARTERA.FUN_CONSULTA_DEUDA(:NEW.SNA_NMRO_ITEM, :NEW.SNA_FCHA_SNSTRO,:NEW.SNA_NMRO_SNSTRO);
   232| 
   233|       BEGIN
   234|         SELECT d.COBRADOR
   235|           INTO V_COBRADOR
   236|           FROM DETALLE_CASOS_COBRAR d
   237|          WHERE d.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO;
   238| 
   239|          UPDATE DETALLE_CASOS_COBRAR D
   240|             SET D.VALOR_DEUDA_INICIAL = V_VALOR
   241|           WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO;
   242| 
   243|          UPDATE DISTRIBUCION_COBRADORES D
   244|             SET D.TOTAL_CARTERA = D.TOTAL_CARTERA + V_VALOR,
   245|                 D.TOTAL_CARTERA_NUEVA = D.TOTAL_CARTERA_NUEVA + V_VALOR
   246|           WHERE D.COBRADOR = V_COBRADOR;
   247| 
   248|          UPDATE DISTRIBUCION_CASOS_SUCURSAL S
   249|             SET S.TOTAL_CARTERA_NUEVA = S.TOTAL_CARTERA_NUEVA + V_VALOR,
   250|                 S.TOTAL_CARTERA = S.TOTAL_CARTERA + V_VALOR
   251|           WHERE S.SUCURSAL = SUC_CDGO
   252|             AND S.COMPANIA = V_COMPANIA;
   253| 
   254|          UPDATE DISTRIBUCION_CASOS C
   255|             SET C.TOTAL_CARTERA_NUEVA = C.TOTAL_CARTERA_NUEVA + V_VALOR,
   256|                 C.TOTAL_CARTERA = C.TOTAL_CARTERA + V_VALOR;
   257|          EXCEPTION WHEN NO_DATA_FOUND THEN
   258|                      NULL;
   259|       END;
   260|       EXCEPTION WHEN others THEN
   261|                   RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   262|     END;*/
   263|     NULL;
   264|   END IF;
   265|     
   266|   IF :NEW.SNA_ESTDO_SNSTRO = '09' THEN
   267|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...      
   268|     /*SELECT COUNT(8)
   269|       INTO EXISTE
   270|       FROM DETALLE_CASOS_COBRAR D
   271|      WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO
   272|        AND D.RAMO             = :NEW.SNA_RAM_CDGO
   273|        AND ESTADO_CASO        = 'V';
   274|          
   275|     IF NVL(EXISTE,0) > 0 THEN
   276|       BEGIN      
   277|         SELECT p.pol_suc_cdgo, p.pol_suc_cia_cdgo
   278|           INTO SUC_CDGO, V_COMPANIA
   279|           FROM PLZAS p
   280|          WHERE p.pol_nmro_plza = :NEW.SNA_NMRO_PLZA;
   281|           
   282|         SELECT d.VALOR_DEUDA_INICIAL, d.COBRADOR
   283|           INTO V_VALOR, V_COBRADOR
   284|           FROM DETALLE_CASOS_COBRAR d
   285|          WHERE d.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO;
   286|            
   287|         UPDATE DETALLE_CASOS_COBRAR D
   288|            SET D.ESTADO_CASO = 'R',
   289|                D.VALOR_DEUDA_INICIAL = 0
   290|          WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO
   291|            AND D.RAMO             = :NEW.SNA_RAM_CDGO;
   292| 
   293|          UPDATE DISTRIBUCION_COBRADORES D
   294|             SET D.TOTAL_CARTERA = D.TOTAL_CARTERA - V_VALOR,
   295|                 D.TOTAL_CARTERA_NUEVA = D.TOTAL_CARTERA_NUEVA - V_VALOR
   296|           WHERE D.COBRADOR = V_COBRADOR;
   297| 
   298|          UPDATE DISTRIBUCION_CASOS_SUCURSAL S
   299|             SET S.TOTAL_CARTERA_NUEVA = S.TOTAL_CARTERA_NUEVA - V_VALOR,
   300|                 S.TOTAL_CARTERA = S.TOTAL_CARTERA - V_VALOR
   301|           WHERE S.SUCURSAL = SUC_CDGO
   302|             AND S.COMPANIA = V_COMPANIA;
   303| 
   304|          UPDATE DISTRIBUCION_CASOS C
   305|             SET C.TOTAL_CARTERA_NUEVA = C.TOTAL_CARTERA_NUEVA - V_VALOR,
   306|                 C.TOTAL_CARTERA = C.TOTAL_CARTERA - V_VALOR;
   307|          
   308|          EXCEPTION WHEN others THEN
   309|                      RAISE_APPLICATION_ERROR(-20501,SQLERRM);
   310|       END;                      
   311|     END IF;*/
   312|     NULL;
   313|   END IF;
   314| 
   315|   -- SI SE REVERSA EL TRASLADO DEL CASO A JUR�DICO DEBE ACTIVAR EL SINIESTRO DE LA LISTA DE CASOS A COBRAR DEL COBRADOR. SPPC. 11/03/2015
   316|   IF :OLD.SNA_TPO_CBRNZA = 'J' AND :NEW.SNA_TPO_CBRNZA = 'C' THEN
   317|     -- Mantis #37708 GGM. 24/07/2015
   318|     -- se quita la siguiente funcionalidad por salida proyecto c0532 distribuciones GCHL...      
   319|     /*SELECT COUNT(8)
   320|       INTO EXISTE
   321|       FROM DETALLE_CASOS_COBRAR D
   322|      WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO
   323|        AND D.RAMO             = :NEW.SNA_RAM_CDGO;
   324|     
   325|     IF NVL(EXISTE,0) > 0 THEN
   326|       UPDATE DETALLE_CASOS_COBRAR D
   327|         SET D.ESTADO_CASO = 'V'
   328|        WHERE D.NUMERO_SINIESTRO = :NEW.SNA_NMRO_SNSTRO
   329|          AND D.RAMO             = :NEW.SNA_RAM_CDGO;
   330|     ELSE
   331|       BEGIN
   332|         SELECT PERIODO_DISTRIBUCION
   333|           INTO V_FECHA
   334|           FROM DISTRIBUCION_CASOS
   335|          WHERE COMPANIA = V_COMPANIA;
   336| 
   337|         BEGIN
   338|           PKG_CARTERA.PRC_DISTRIBUCION_CASOS_SOL(:NEW.SNA_NMRO_ITEM,
   339|                                                  :NEW.SNA_FCHA_SNSTRO,
   340|                                                  V_COMPANIA,
   341|                                                  SUC_CDGO,
   342|                                                  V_FECHA);
   343|                                                  
   344|           EXCEPTION WHEN OTHERS THEN
   345|                       RAISE_APPLICATION_ERROR(-20510,'Error en la distribuci�n del caso..'||SQLERRM);
   346|         END;
   347|         
   348|         EXCEPTION WHEN OTHERS THEN
   349|                     RAISE_APPLICATION_ERROR(-20511,SQLERRM);
   350|       END;
   351|     END IF;*/
   352|     NULL;
   353|   END IF;
   354| END;
   355| /
