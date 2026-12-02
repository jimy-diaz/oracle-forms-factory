-- Triggers/TRG_CNTRTOS_DEUDAS.trg, líneas 1-159
     1| --
     2| -- TRG_CNTRTOS_DEUDAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_CNTRTOS (Table)
     6| --   DEUDAS_CLIENTES (Table)
     7| --   INCONSISTENCIAS_DEUDAS (Table)
     8| --   PRC_INSERTA_INCONSISTENCIAS_D (Procedure)
     9| --   DEUDAS_CLIENTES (Synonym)
    10| --   DBMS_STANDARD (Package)
    11| --   STANDARD (Package)
    12| --
    13| CREATE OR REPLACE TRIGGER ADMSISA.TRG_CNTRTOS_DEUDAS
    14|   After insert or update  ON ADMSISA.RSGOS_VGNTES_CNTRTOS  for each row
    15| DECLARE
    16| 
    17| V_OBLIGACION  NUMBER;
    18| V_POLIZA      NUMBER;
    19| VERROR        INCONSISTENCIAS_DEUDAS.OBSERVACIONES%TYPE;
    20| 
    21| BEGIN
    22|   IF INSERTING THEN
    23|     V_OBLIGACION := :NEW.RVC_NMRO_ITEM;
    24|     V_POLIZA     := :NEW.RVC_NMRO_PLZA;
    25|   ELSE
    26|     V_OBLIGACION := :OLD.RVC_NMRO_ITEM;
    27|     V_POLIZA     := :OLD.RVC_NMRO_PLZA;
    28|   END IF;
    29| 
    30|   IF NVL(:OLD.RVC_FCHA_INCCION_CNTRTO, TO_DATE('01/01/1900', 'DD/MM/YYYY')) != :NEW.RVC_FCHA_INCCION_CNTRTO THEN
    31|     BEGIN
    32|       UPDATE DEUDAS_CLIENTES DE
    33|          SET DE.FECHA_INICIO_CONTRATO = :NEW.RVC_FCHA_INCCION_CNTRTO
    34|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
    35|          AND DE.NUMERO_POLIZA = V_POLIZA;
    36|     EXCEPTION
    37|       WHEN NO_DATA_FOUND THEN
    38|          NULL;
    39|       WHEN OTHERS THEN
    40|         vError := 'Error Actualizando la fecha de inicio del contrato. TRG_CNTRTOS_DEUDAS. ' || SQLERRM;
    41|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
    42|         raise_application_error(-20500,SQLERRM);
    43|     END;
    44|   END IF;
    45| 
    46|   IF NVL(:OLD.RVC_TPO_AMNTO,'0') != :NEW.RVC_TPO_AMNTO THEN
    47|     BEGIN
    48|       UPDATE DEUDAS_CLIENTES DE
    49|          SET DE.TIPO_INCREMENTO_PACTADO = :NEW.RVC_TPO_AMNTO
    50|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
    51|          AND DE.NUMERO_POLIZA = V_POLIZA;
    52|     EXCEPTION
    53|       WHEN NO_DATA_FOUND THEN
    54|         NULL;
    55|       WHEN OTHERS THEN
    56|         vError := 'Error Actualizando el tipo de incremento. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
    57|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
    58|         raise_application_error(-20500,SQLERRM);
    59|     END;
    60|   END IF;
    61| 
    62|   IF NVL(:OLD.RVC_MNTO_AMNTO,0) != :NEW.RVC_MNTO_AMNTO THEN
    63|     BEGIN
    64|       UPDATE DEUDAS_CLIENTES DE
    65|          SET DE.INCREMENTO_PACTADO_CUOTA = :NEW.RVC_MNTO_AMNTO
    66|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
    67|          AND DE.NUMERO_POLIZA = V_POLIZA;
    68|     EXCEPTION
    69|       WHEN NO_DATA_FOUND THEN
    70|         NULL;
    71|       WHEN OTHERS THEN
    72|         vError := 'Error Actualizando el incremento pactado. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
    73|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
    74|         raise_application_error(-20500,SQLERRM);
    75|     END;
    76|   END IF;
    77| 
    78|   IF NVL(:OLD.RVC_CNON_INCIAL,0) != :NEW.RVC_CNON_INCIAL THEN
    79|     BEGIN
    80|       UPDATE DEUDAS_CLIENTES DE
    81|          SET DE.VALOR_CUOTA_INICIAL = :NEW.RVC_CNON_INCIAL
    82|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
    83|          AND DE.NUMERO_POLIZA = V_POLIZA;
    84|     EXCEPTION
    85|       WHEN NO_DATA_FOUND THEN
    86|         NULL;
    87|       WHEN OTHERS THEN
    88|         vError := 'Error Actualizando el valor cuota inicial. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
    89|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
    90|         raise_application_error(-20500,SQLERRM);
    91|     END;
    92|   END IF;
    93| 
    94|   IF NVL(:OLD.RVC_CTA_ADMON_INICIAL,0) != :NEW.RVC_CTA_ADMON_INICIAL THEN
    95|     BEGIN
    96|       UPDATE DEUDAS_CLIENTES DE
    97|          SET DE.VALOR_ADMON_INICIAL = :NEW.RVC_CTA_ADMON_INICIAL
    98|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
    99|          AND DE.NUMERO_POLIZA = V_POLIZA;
   100|     EXCEPTION
   101|       WHEN NO_DATA_FOUND THEN
   102|         NULL;
   103|       WHEN OTHERS THEN
   104|         vError := 'Error Actualizando el valor admon inicial. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
   105|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
   106|         raise_application_error(-20500,SQLERRM);
   107|     END;
   108|   END IF;
   109| 
   110|   IF NVL(:OLD.RVC_PRDO_INCIAL,0) != :NEW.RVC_PRDO_INCIAL THEN
   111|     BEGIN
   112|       UPDATE DEUDAS_CLIENTES DE
   113|          SET DE.TERMINO_INICIAL_CONTRATO = :NEW.RVC_PRDO_INCIAL
   114|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
   115|          AND DE.NUMERO_POLIZA = V_POLIZA;
   116|     EXCEPTION
   117|       WHEN NO_DATA_FOUND THEN
   118|         NULL;
   119|       WHEN OTHERS THEN      vError := 'Error Actualizando el termino inicial. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
   120|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
   121|         raise_application_error(-20500,SQLERRM);
   122|     END;
   123|   END IF;
   124| 
   125|   IF NVL(:OLD.RVC_TPO_AMNTO_CTA,'0') != :NEW.RVC_TPO_AMNTO_CTA THEN
   126|     BEGIN
   127|       UPDATE DEUDAS_CLIENTES DE
   128|          SET DE.TIPO_INCREMENTO_ADMON = :NEW.RVC_TPO_AMNTO_CTA
   129|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
   130|          AND DE.NUMERO_POLIZA = V_POLIZA;
   131|     EXCEPTION
   132|       WHEN NO_DATA_FOUND THEN
   133|         NULL;
   134|     WHEN OTHERS THEN
   135|       vError := 'Error Actualizando el tipo de incremento de admon. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
   136|       prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
   137|       raise_application_error(-20500,SQLERRM);
   138|     END;
   139|   END IF;
   140| 
   141|   IF NVL(:OLD.RVC_PRCNTJE_AMNTO_CTA,0) != :NEW.RVC_PRCNTJE_AMNTO_CTA THEN
   142|     BEGIN
   143|       UPDATE DEUDAS_CLIENTES DE
   144|          SET DE.INCREMENTO_PACTADO_ADMON = :NEW.RVC_PRCNTJE_AMNTO_CTA
   145|        WHERE DE.NUMERO_OBLIGACION = V_OBLIGACION
   146|          AND DE.NUMERO_POLIZA = V_POLIZA;
   147|     EXCEPTION
   148|       WHEN NO_DATA_FOUND THEN
   149|         NULL;
   150|       WHEN OTHERS THEN
   151|         vError := 'Error Actualizando el incremento pactado admon. TRG_CNTRTOS_DEUDAS. ' ||SQLERRM;
   152|         prc_inserta_inconsistencias_d(:NEW.RVC_NMRO_ITEM, SYSDATE, vError, user, sysdate);
   153|         raise_application_error(-20500,SQLERRM);
   154|     END;
   155|   END IF;
   156| 
   157| END;
   158| /
