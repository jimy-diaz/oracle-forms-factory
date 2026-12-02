-- Triggers/TRG_PLZAS_FAC.trg, líneas 1-147
     1| --
     2| -- TRG_PLZAS_FAC  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   PLZAS (Table)
     6| --   ESTDOS_PLZAS (Table)
     7| --   HSTRCOS_PLZAS (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_PLZAS_FAC
    12|   After update ON ADMSISA.PLZAS for each row
    13| declare
    14|   -- local variables here
    15| 
    16| begin
    17| 
    18|   IF :OLD.POL_FCTRA_MNSUAL != :NEW.POL_FCTRA_MNSUAL OR :OLD.POL_ESTADO_PLZA != :NEW.POL_ESTADO_PLZA THEN
    19|     INSERT INTO ESTDOS_PLZAS
    20|     VALUES(:NEW.POL_NMRO_PLZA,:NEW.POL_CDGO_CLSE,:NEW.POL_RAM_CDGO,
    21|     NVL(:OLD.POL_FCTRA_MNSUAL,'N'),SYSDATE,USER,:NEW.POL_SUC_CDGO,
    22|     :NEW.POL_SUC_CIA_CDGO,'CAMBIO EN EL ESTADO DE FACTURACION MENSUAL');
    23|   END IF;
    24| 
    25|   /*IF :OLD.POL_LMTE_INDMNZCION != :NEW.POL_LMTE_INDMNZCION  OR
    26|     :OLD.IMPRIMIR != :NEW.IMPRIMIR  OR
    27|     :OLD.POL_EMBRGO != :NEW.POL_EMBRGO  OR
    28|     :OLD.POL_ASSTNCIA != :NEW.POL_ASSTNCIA OR
    29|     :OLD.POL_FCHAS_PGO != :NEW.POL_FCHAS_PGO OR
    30|     :OLD.POL_SUC_CDGO != :NEW.POL_SUC_CDGO OR
    31|     :OLD.POL_TPOPLZA != :NEW.POL_TPOPLZA OR
    32|     :OLD.POL_TPORSGO != :NEW.POL_TPORSGO OR
    33|     :OLD.POL_ESTADO_PLZA != :NEW.POL_ESTADO_PLZA  OR
    34|     :OLD.POL_FCHA_DSDE_INCIAL != :NEW.POL_FCHA_DSDE_INCIAL OR
    35|     :OLD.POL_FCHA_HSTA_INCIAL != :NEW.POL_FCHA_HSTA_INCIAL OR
    36|     :OLD.POL_FCHA_HSTA_ACTUAL != :NEW.POL_FCHA_HSTA_ACTUAL OR
    37|     :OLD.POL_FCHA_DSDE_ACTUAL != :NEW.POL_FCHA_DSDE_ACTUAL THEN
    38|     IF :OLD.POL_NMRO_CRTFCDO = 0 THEN
    39|       BEGIN
    40|         INSERT INTO CRTFCDOS
    41|           VALUES(0,:OLD.POL_NMRO_PLZA,:OLD.POL_CDGO_CLSE,:OLD.POL_RAM_CDGO,:OLD.POL_CLSE_CRTFCDO,
    42|                  :OLD.POL_CDGO_CIASGRO,:OLD.POL_CDGO_MNDA,'1',:OLD.POL_PRS_NMRO_IDNTFCCION,
    43|                  :OLD.POL_PRS_TPO_IDNTFCCION,:OLD.POL_DIAS_VGNCIA_ACTUAL,:OLD.POL_FCHA_HSTA_ACTUAL,
    44|                  :OLD.POL_FCHA_EXPDCION,:OLD.POL_FCHA_DSDE_ACTUAL,:OLD.POL_TPO_PRDCCION,'70',
    45|                  :OLD.POL_CMBIO,100,100,:OLD.POL_PRCNTJE_IVA,:OLD.POL_PRCNTJE_CMSION,'I',
    46|                  :OLD.POL_GSTOS_EXPDCION,:OLD.POL_VLOR_CMSION,:OLD.POL_VLOR_PRMA_NTA,
    47|                  :OLD.POL_VLOR_PRMA_TTAL,0,:OLD.POL_VLO_ASEGRBLE,:OLD.POL_VLOR_IVA, USER,
    48|                  0,0,SYSDATE,0,0,NULL,SYSDATE,:OLD.POL_VLOR_PRMA_TTAL);
    49|       EXCEPTION
    50|         WHEN DUP_VAL_ON_INDEX THEN
    51|            null;
    52|         WHEN OTHERS THEN
    53|           RAISE_APPLICATION_ERROR(-20500,'Error al insertar el certificado de la p�liza '||sqlerrm);
    54|       END;
    55|     END IF;*/
    56| 
    57|     BEGIN
    58|       INSERT INTO HSTRCOS_PLZAS
    59|         VALUES(:OLD.POL_RAM_CDGO,
    60|                :OLD.POL_NMRO_PLZA,
    61|                :OLD.POL_CDGO_CLSE,
    62|                :OLD.POL_NMRO_CRTFCDO,
    63|                :OLD.POL_DIAS_VGNCIA_ACTUAL,
    64|                :OLD.POL_ESTADO_PLZA,
    65|                :OLD.POL_NMRO_SLCTUD,
    66|                :OLD.POL_FCHA_ESTDO,
    67|                :OLD.POL_FCHA_DSDE_INCIAL,
    68|                :OLD.POL_FCHA_EXPDCION,
    69|                :OLD.POL_FCHA_HSTA_INCIAL,
    70|                :OLD.POL_DIAS_VGNCIA_INCIAL,
    71|                :OLD.POL_FCHA_DSDE_ACTUAL,
    72|                :OLD.POL_FCHA_HSTA_ACTUAL,
    73|                :OLD.POL_NMRO_CRTFCDO,
    74|                :OLD.POL_VLOR_ASGRDO_FLTNTE,
    75|                :OLD.POL_VLOR_ASGRDO_TTAL,
    76|                SYSDATE,
    77|                :OLD.POL_TPO_PRDCCION,
    78|                USER,
    79|                :OLD.POL_NMRO_RSGOS,
    80|                :OLD.POL_TPO_PLZO,
    81|                :OLD.POL_NMRO_RSGOS_VGNTES,
    82|                :OLD.POL_PRCNTJE_IVA,
    83|                :OLD.POL_VLOR_IVA,
    84|                :OLD.POL_PRCNTJE_CMSION,
    85|                :OLD.POL_VLOR_CMSION,
    86|                :OLD.POL_NMRO_APLCCION,
    87|                :OLD.POL_GSTOS_EXPDCION,
    88|                :OLD.POL_VLOR_PRMA_TTAL,
    89|                :OLD.POL_VLOR_PRMA_ANUAL,
    90|                :OLD.POL_VLOR_PRMA_NTA,
    91|                :OLD.POL_CMBIO,
    92|                :OLD.POL_PLZA_BSCA,
    93|                :OLD.POL_PRS_NMRO_IDNTFCCION,
    94|                :OLD.POL_PRS_TPO_IDNTFCCION,
    95|                :OLD.POL_TSA_PRMDIO_ANUAL,
    96|                :OLD.POL_TSA_PRMDIO_FNAL,
    97|                :OLD.POL_PRCNTJE_DSCNTO,
    98|                :OLD.POL_PRCNTJE_RCRGO,
    99|                :OLD.POL_PARTCPCION_AGNTE,
   100|                :OLD.POL_PRTCPCION_CMPNIA,
   101|                :OLD.POL_CLSE_CRTFCDO,
   102|                :OLD.POL_CLVE_AGNTE,
   103|                :OLD.POL_CDGO_CIASGRO,
   104|                :OLD.POL_CDGO_MNDA,
   105|                :OLD.POL_TPOPLZA,
   106|                :OLD.POL_SUC_CDGO,
   107|                :OLD.POL_SUC_CIA_CDGO,
   108|                :OLD.POL_VLO_ASEGRBLE,
   109|                :OLD.POL_PLZA_BSCA,
   110|                :OLD.POL_TPORSGO,
   111|                :OLD.POL_SSTMA_PLZA,
   112|                :OLD.POL_PRDO_PLZA,
   113|                :OLD.POL_CDGO_ZNARSLTDO,
   114|                :OLD.POL_CDGO_CRRSPNDNCIA,
   115|                :OLD.POL_FRMA_PGO,
   116|                :OLD.POL_PLZO_DIAS_PGO,
   117|                :OLD.POL_LMTE_INDMNZCION,
   118|                :OLD.POL_EMBRGO,
   119|                :OLD.POL_FCHAS_PGO,
   120|                :OLD.POL_FCTRA_MNSUAL,
   121|                :OLD.POL_DIV_CDGO,
   122|                :OLD.POL_SUC_TRCRO,
   123|                :OLD.POL_SUC_GIRO,
   124|                :OLD.IMPRIMIR,
   125|                :OLD.POL_ASSTNCIA,
   126|                :OLD.POL_FCHA_ASSTNCIA,
   127|                :OLD.POL_SRVCIOS_FCTRBLES,
   128|                :OLD.POL_PAGO_ANTICIPADO,
   129|                :OLD.POL_FRMA_GIRO);
   130|     EXCEPTION
   131|       WHEN OTHERS THEN
   132|         RAISE_APPLICATION_ERROR(-20501,'Error guardando auditor�a de la p�liza '||sqlerrm);
   133|     END;
   134| 
   135| 
   136|   /*IF NVL(:OLD.POL_FRMA_GIRO,0) != :NEW.POL_FRMA_GIRO THEN
   137|     BEGIN
   138|       PKG_SINIESTROS.PRC_CAMBIO_FECHAS_LQDCNES(:NEW.POL_NMRO_PLZA,:NEW.POL_FRMA_GIRO);
   139|     EXCEPTION
   140|       WHEN OTHERS THEN
   141|         RAISE_APPLICATION_ERROR(-20506,'Error en PKG_SINIESTROS.PRC_CAMBIO_FECHAS_LQDCNES EN TRIGGER '||sqlerrm);
   142|     END;
   143|   END IF;*/
   144| 
   145| end TRG_PLZAS_FAC;
   146| /
