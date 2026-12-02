-- Triggers/TRG_AUMENTO_HOGAR.trg, líneas 1-119
     1| --
     2| -- TRG_AUMENTO_HOGAR  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AVLOR (Table)
     6| --   AMPROS_PRDCTO (Table)
     7| --   FECHA_INGRESO_SEG (Function)
     8| --   PKG_OPERACION (Package)
     9| --   PKG_SINIESTROS (Package)
    10| --   PLZAS (Table)
    11| --   DBMS_STANDARD (Package)
    12| --   STANDARD (Package)
    13| --
    14| CREATE OR REPLACE TRIGGER ADMSISA.TRG_AUMENTO_HOGAR
    15| After update on ADMSISA.RSGOS_VGNTES_AVLOR
    16| --for each row  --> ESTA INSTRUCCI�N NO VA EN EL TRIGER DE AFTER PARA MANEJAR LA MUTACI�N DE TABLAS
    17| 
    18| DECLARE
    19|   V_MENSAJE        VARCHAR2(1000):= NULL;
    20|   V_SUCURSAL       PLZAS.POL_SUC_CDGO%TYPE;
    21|   V_COMPANIA       PLZAS.POL_SUC_CIA_CDGO%TYPE;
    22|   V_FECHA_INGRESO  DATE;
    23|   V_FECHA          DATE;
    24|   V_PERIODO        VARCHAR2(6);
    25|   V_AMPARO         AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;
    26|   VALOR_ASEGURADO  NUMBER;
    27|   ENTRO            BOOLEAN:=TRUE;
    28|   V_CONCEPTO       RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR%TYPE;
    29| 
    30| 
    31| BEGIN
    32|   IF ENTRO = TRUE THEN
    33|     IF PKG_OPERACION.V_RVL_CNCPTO_VLOR = '01' THEN
    34|      BEGIN
    35|       SELECT APR_CDGO_AMPRO
    36|         INTO V_AMPARO
    37|         FROM AMPROS_PRDCTO
    38|        WHERE APR_TRFCION_EXTRNA = 'S';
    39|      EXCEPTION
    40|        WHEN OTHERS THEN
    41|          RAISE_APPLICATION_ERROR(-20501,'Error en consulta del amparo..'||SQLERRM);
    42|      END;
    43|     IF V_AMPARO IS NOT NULL THEN
    44|       IF PKG_OPERACION.FUN_VALIDA_SEGURO(PKG_OPERACION.V_RVL_NMRO_ITEM,V_AMPARO,PKG_OPERACION.V_RVL_RAM_CDGO,
    45|                                          PKG_OPERACION.V_RVL_CLSE_PLZA,PKG_OPERACION.V_RVL_NMRO_PLZA) = 'S' THEN
    46| 
    47|         IF PKG_OPERACION.V_RVL_VLOR != PKG_OPERACION.N_RVL_VLOR THEN
    48|           BEGIN
    49|             SELECT POL_SUC_CDGO,P.POL_SUC_CIA_CDGO
    50|               INTO V_SUCURSAL,V_COMPANIA
    51|               FROM PLZAS P
    52|              WHERE POL_NMRO_PLZA = PKG_OPERACION.V_RVL_NMRO_PLZA;
    53|             BEGIN
    54|               V_FECHA := PKG_SINIESTROS.FUN_FCHA_PAGO(PKG_OPERACION.V_RVL_NMRO_PLZA,PKG_OPERACION.V_RVL_CLSE_PLZA,
    55|                                                       PKG_OPERACION.V_RVL_RAM_CDGO,V_PERIODO);
    56|               BEGIN
    57|                 V_FECHA_INGRESO := FECHA_INGRESO_SEG(PKG_OPERACION.V_RVL_NMRO_ITEM,PKG_OPERACION.V_RVL_NMRO_PLZA,
    58|                                                      PKG_OPERACION.V_RVL_CLSE_PLZA,PKG_OPERACION.V_RVL_RAM_CDGO,'01');
    59|                 IF V_FECHA_INGRESO IS NOT NULL THEN
    60|                   BEGIN
    61|                     VALOR_ASEGURADO := PKG_OPERACION.FUN_VALOR_ASGRDO_HOGAR(PKG_OPERACION.V_RVL_NMRO_ITEM,
    62|                                                                             V_AMPARO,
    63|                                                                             PKG_OPERACION.V_RVL_RAM_CDGO,
    64|                                                                             PKG_OPERACION.V_RVL_CLSE_PLZA,
    65|                                                                             V_CONCEPTO);
    66|                       BEGIN
    67|                         PKG_OPERACION.PRC_AUMENTO_HOGAR(V_AMPARO,
    68|                                                         PKG_OPERACION.V_RVL_RAM_CDGO,
    69|                                                         PKG_OPERACION.V_RVL_CLSE_PLZA,
    70|                                                         V_COMPANIA,
    71|                                                         V_SUCURSAL,
    72|                                                         TO_DATE('01'||V_PERIODO,'DD/MM/YYYY'),
    73|                                                         V_FECHA_INGRESO,
    74|                                                         PKG_OPERACION.V_RVL_NMRO_ITEM,
    75|                                                         PKG_OPERACION.V_RVL_NMRO_PLZA,
    76|                                                         V_CONCEPTO,
    77|                                                         VALOR_ASEGURADO,
    78|                                                         VALOR_ASEGURADO,
    79|                                                         PKG_OPERACION.N_RVL_USRIO,  --USER,
    80|                                                         'N',
    81|                                                         V_MENSAJE,
    82|                                                         PKG_OPERACION.FUN_DESTINO_SOLICITUD(PKG_OPERACION.V_RVL_NMRO_ITEM),
    83|                                                         PKG_OPERACION.FUN_DIVISION_DIRECCION(PKG_OPERACION.V_RVL_NMRO_ITEM));
    84|                         IF V_MENSAJE IS NOT NULL THEN
    85|                           RAISE_APPLICATION_ERROR(-20501,V_MENSAJE||SQLERRM);
    86|                         END IF;
    87|                       EXCEPTION
    88|                         WHEN OTHERS THEN
    89|                           RAISE_APPLICATION_ERROR(-20501,'Erorr en prc_aumento_hogar..'||SQLERRM);
    90|                       END;
    91|                   EXCEPTION
    92|                     WHEN OTHERS THEN
    93|                       RAISE_APPLICATION_ERROR(-20502,'Error en el valor asegurado..'||SQLERRM);
    94|                   END;
    95|                 ELSE
    96|                   RAISE_APPLICATION_ERROR(-20503,'La fecha de ingreso al seguro es nula..'||SQLERRM);
    97|                 END IF;
    98|               EXCEPTION
    99|                 WHEN OTHERS THEN
   100|                  RAISE_APPLICATION_ERROR(-20504,'Error en la fecha de ingreso al seguro..'||SQLERRM);
   101|               END;
   102|             EXCEPTION
   103|               WHEN OTHERS THEN
   104|                 RAISE_APPLICATION_ERROR(-20505,'Error consultando la fecha de pago de la p�liza..'||SQLERRM);
   105|             END;
   106|           EXCEPTION
   107|             WHEN OTHERS THEN
   108|               RAISE_APPLICATION_ERROR(-20506,'Error en la consulta de la p�liza..'||SQLERRM);
   109|           END;
   110|         END IF;
   111|       END IF;
   112|     END IF;
   113|   END IF;
   114|     ENTRO := FALSE;
   115|   END IF;
   116| 
   117| end TRG_AUMENTO_HOGAR;
   118| /
