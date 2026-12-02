-- Procedimientos/INMUEBLE.prc, líneas 1-166
     1| --
     2| -- INMUEBLE  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   AMPROS_PRDCTO (Table)
     6| --   ARRNDTRIOS (Table)
     7| --   DIRECCIONES (Table)
     8| --   PKG_OPERACION (Package)
     9| --   PRSNAS (Table)
    10| --   RSGOS_VGNTES_AMPRO (Table)
    11| --   RSGOS_VGNTES_NVDDES (Table)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    15| --
    16| CREATE OR REPLACE Procedure ADMSISA.INMUEBLE(SOLICITUD       NUMBER,
    17|                                      FECHA_NOVEDAD   DATE,
    18|                                      DIV_POLITICA    NUMBER,
    19|                                      DIRECCION       VARCHAR2,
    20|                                      TELEFONO        VARCHAR2,
    21|                                      ESTRATO         NUMBER,
    22|                                      MENSAJE         OUT VARCHAR2,
    23|                                      USUARIO         VARCHAR2,
    24|                                      AMPARO          VARCHAR2,
    25|                                      RAMO            VARCHAR2,
    26|                                      POLIZA          NUMBER,
    27|                                      CLASE_POLIZA    VARCHAR2,
    28|                                      NOVEDAD         VARCHAR2,
    29|                                      VALOR_ASEGURADO NUMBER,
    30|                                      P_METRAJE       NUMBER         ) Is
    31|   Tpo_id  prsnas.prs_tpo_idntfccion%type;
    32|   Nmro_id prsnas.prs_nmro_idntfccion%type;
    33|   V_HOGAR varchar2(1);
    34| 
    35| Begin
    36|   Begin
    37|     Select arr_tpo_idntfccion, arr_nmro_idntfccion
    38|       into tpo_id, nmro_id
    39|       from Arrndtrios
    40|      where arr_nmro_slctud = SOLICITUD;
    41|   Exception
    42|     when no_data_found Then
    43|       mensaje := 'ERROR NO EXISTE PERSONA RELACIONADA A ESTA SOLICITUD';
    44|       return;
    45|     When others then
    46|       mensaje := 'ERROR EN BUSCAR ARRENDATARIOS';
    47|       return;
    48|   End;
    49|   Begin
    50|     Update direcciones
    51|        set di_direccion     = DIRECCION,
    52|            di_divpol_codigo = div_politica,
    53|            di_usrio         = USUARIO,
    54|            di_fcha_mdfccion = SYSDATE
    55|      where di_solicitud = SOLICITUD
    56|        and di_tpo_drccion = 'R';
    57|   EXCEPTION
    58|     WHEN OTHERS THEN
    59|       mensaje := 'ERROR ACTUALIZACION DIRECCIONES ' || SQLERRM;
    60|       return;
    61|   End;
    62|   if TELEFONO is not null then
    63|     Begin
    64|       Update direcciones
    65|          set di_tlfno         = TELEFONO,
    66|              di_usrio         = USUARIO,
    67|              di_fcha_mdfccion = SYSDATE
    68|        where di_solicitud = SOLICITUD
    69|          and di_tpo_drccion = 'R';
    70|     EXCEPTION
    71|       WHEN OTHERS THEN
    72|         mensaje := 'ERROR ACTUALIZACION DIRECCIONES';
    73|         return;
    74|     END;
    75|   End if;
    76| 
    77|   if estrato is not null then
    78|     Begin
    79|       Update direcciones
    80|          set di_estrto        = ESTRATO,
    81|              di_usrio         = USUARIO,
    82|              di_fcha_mdfccion = SYSDATE
    83|        where di_solicitud = SOLICITUD
    84|          and di_tpo_drccion = 'R';
    85|     EXCEPTION
    86|       WHEN OTHERS THEN
    87|         mensaje := 'ERROR ACTUALIZACION DIRECCIONES';
    88|         return;
    89|     END;
    90|   End if;
    91| 
    92|   IF P_METRAJE IS NOT NULL THEN
    93|     BEGIN
    94|       UPDATE DIRECCIONES D
    95|          SET D.DI_AREA        = P_METRAJE,
    96|              DI_USRIO         = USUARIO,
    97|              DI_FCHA_MDFCCION = SYSDATE
    98|        WHERE DI_SOLICITUD = SOLICITUD
    99|          AND DI_TPO_DRCCION = 'R';
   100|     EXCEPTION
   101|       WHEN OTHERS THEN
   102|         mensaje := 'ERROR ACTUALIZACION DIRECCIONES - METRAJE';
   103|         return;
   104|     END;
   105|   END IF;
   106| 
   107|   Begin
   108|     insert into Rsgos_Vgntes_Nvddes
   109|       (rivn_fcha_nvdad,
   110|        rivn_cdgo_ampro,
   111|        rivn_ram_cdgo,
   112|        rivn_nmro_item,
   113|        rivn_nmro_plza,
   114|        rivn_clse_plza,
   115|        rivn_tpo_nvdad,
   116|        rivn_vlor_dfrncia,
   117|        rivn_fcha_mdfccion,
   118|        rivn_usrio)
   119|     values
   120|       (FECHA_NOVEDAD,
   121|        amparo,
   122|        ramo,
   123|        solicitud,
   124|        poliza,
   125|        clase_poliza,
   126|        NOVEDAD,
   127|        VALOR_ASEGURADO,
   128|        FECHA_NOVEDAD,
   129|        usuario);
   130|     If sql%notfound Then
   131|       mensaje := 'ERROR INSERTANDO NOVEDAD' || SQLERRM;
   132|       return;
   133|     end if;
   134|   Exception
   135|     when others Then
   136|       mensaje := 'Solo se puede insertar una novedad por periodo.';
   137|   End;
   138| 
   139|   IF NOVEDAD = '05' THEN
   140|     -- VERIFICA SI LA NOVEDAD ES MODIFICACION DE DATOS DEBE
   141|     -- VALIDAR SI TIENE ASEGURADO EL AMPARO DE HOGAR
   142|     -- PARA VERIFICAR QUE LA NUEVA CIUDAD DE LA DIRECCION
   143|     -- TENGA COBERTURA DE HOGAR . SPPC. 04/10/2012.
   144|     BEGIN
   145|       SELECT 'S'
   146|         INTO V_HOGAR
   147|         FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
   148|        WHERE R.RVA_NMRO_ITEM = SOLICITUD
   149|          AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
   150|          AND A.APR_TRFCION_EXTRNA = 'S';
   151|       IF V_HOGAR = 'S' THEN
   152|         IF PKG_OPERACION.FUN_ANEXO_HOGAR(POLIZA) = 'N' OR
   153|            PKG_OPERACION.FUN_SERVICIO_ASISTENCIA(div_politica) = 'N' THEN
   154|           RAISE_APPLICATION_ERROR(-20501,
   155|                                   'No se puede realizar la novedad no cumple con pol�ticas de hogar.');
   156|         END IF;
   157|       END IF;
   158| 
   159|     EXCEPTION
   160|       WHEN NO_DATA_FOUND THEN
   161|         NULL;
   162|     END;
   163|   END IF;
   164| End;
   165| /
