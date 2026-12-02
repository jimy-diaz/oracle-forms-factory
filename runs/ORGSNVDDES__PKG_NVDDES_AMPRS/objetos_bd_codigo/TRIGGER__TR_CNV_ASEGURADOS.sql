-- Triggers/TR_CNV_ASEGURADOS.trg, líneas 1-253
     1| --
     2| -- TR_CNV_ASEGURADOS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AMPRO (Table)
     6| --   CNV_ASEGURADOS (Table)
     7| --   CNV_CONVENIO_PARTICULAR (Table)
     8| --   CNV_RADICACIONES (Table)
     9| --   CNV_TIPO_CONVENIO (Table)
    10| --   PLZAS (Table)
    11| --   PRMTROS (Table)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --
    15| CREATE OR REPLACE TRIGGER ADMSISA.TR_CNV_ASEGURADOS
    16|    BEFORE INSERT  ON ADMSISA.RSGOS_VGNTES_AMPRO  FOR EACH ROW
    17| DECLARE
    18| 
    19|    Contador                      Number(5);
    20|    Tasa_Basica                   Number(8,5);
    21|    Tasa_Integral                 Number(8,5);
    22|    v_Poliza                      Number(10);
    23|    v_Clase                       Varchar2(2);
    24|    v_Ramo                        Varchar2(2);
    25|    v_Tipo_Solicitud              Varchar2(2);
    26|    v_Solicitud                   Number(10);
    27|    v_Tasa_Induccion              Number(5,2);
    28|    v_Tasa_Nueva                  Number(5,2);
    29|    v_Tasa_Integral               Number(5,2);
    30|    Iva                           Number(5,2);
    31|    v_Amparo_Integral             Varchar2(1);
    32|    v_Vigencia_Desde              Date;
    33|    v_Vigencia_Hasta              Date;
    34|    v_Web                         Varchar2(1);
    35|    v_Codigo_Convenio             Number(12);
    36|    Nit_Poliza                    Number(12);
    37| 
    38| BEGIN
    39| 
    40|    Begin
    41|       Select (Par_Vlor2/100) + 1
    42|         Into Iva
    43|         From Prmtros
    44|        Where Par_Cdgo  = '4'
    45|          And Par_Mdlo  = '6'
    46|          And Par_Vlor1 = '01'
    47|          And PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION)
    48|                                     FROM PRMTROS
    49|                                    WHERE PAR_VLOR1='01'
    50|                                      AND PAR_MDLO='6'
    51|                                      AND PAR_CDGO='4');
    52|    Exception When NO_DATA_FOUND Then
    53|        Raise_Application_Error (-25002, 'Error en la B�squeda del Iva.' || Sqlerrm);
    54|    End;
    55| 
    56| 
    57|     BEGIN
    58| 
    59|       Begin
    60|         Contador := 1;
    61|         Select Cr.Poliza, Cr.Clase, Cr.Ramo, Cr.Solicitud, Cr.Tipo_Solicitud, Tc.Amparo_Integral,
    62|                Cp.Tasa_Induccion, Cp.Tasa_Nueva, Cp.Tasa_Integral, Cp.Vigencia_Inicio, Cp.Vigencia_Fin,
    63|                Cp.Novedad_Web, Cp.Codigo_Convenio
    64|           Into v_Poliza, v_Clase, v_Ramo, v_Solicitud, v_Tipo_Solicitud, v_Amparo_Integral,
    65|                v_Tasa_Induccion, V_Tasa_nueva, v_Tasa_Integral, v_Vigencia_Desde, v_Vigencia_Hasta,
    66|                v_Web, v_Codigo_Convenio
    67|           From Cnv_Radicaciones Cr, Cnv_Convenio_Particular Cp, Cnv_Tipo_Convenio Tc
    68|          Where Cr.Solicitud         = :New.Rva_Nmro_Item
    69|            And Cr.Codigo_Convenio   = Cp.Codigo_Convenio
    70|            And Cp.Codigo_Convenio   = Tc.Codigo_Convenio
    71|            And Cp.Pol_Nmro_Plza     = :New.Rva_Nmro_Plza
    72|            And Cp.Pol_Cdgo_Clse     = :New.Rva_Clse_Plza
    73|            And Cp.Pol_Ram_Cdgo      = :New.Rva_Ram_Cdgo
    74|            And Trunc(Cp.Vigencia_Inicio)            <= Trunc(Sysdate)
    75|            And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
    76|            And Tc.Estado                   = 'A'
    77|            And Cp.Autorizado_Tec           = 'S'
    78|            And Cp.Autorizado_Com           = 'S'
    79|            And Cp.Estado                   = 'V';
    80|       Exception When No_Data_Found Then
    81|          Contador := 0;
    82|       End;
    83| 
    84| 
    85|       If Contador >= 1
    86|          Then
    87| 
    88|            Select P.Pol_Prs_Nmro_Idntfccion
    89|              Into Nit_poliza
    90|              From Plzas P
    91|             Where P.Pol_Nmro_Plza  = v_Poliza
    92|               And P.Pol_Cdgo_Clse  = '00'
    93|               And P.Pol_Ram_Cdgo   = '12';
    94| 
    95|            If :New.Rva_Usrio = Nit_Poliza And v_Web = 'N'
    96|               Then
    97|                   Null;
    98|               Else
    99|                   If Trunc(:New.Rva_Fcha_Dsde_Actual) < v_Vigencia_Desde
   100|                      Then Raise_Application_Error(-20101, 'Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ' || SQLERRM);
   101|                   End If;
   102| 
   103|                   If :New.Rva_Cdgo_Ampro = '01'
   104|                      Then If v_Tipo_Solicitud in ('IN', 'IP')
   105|                              Then :New.Rva_Tsa_Ampro := v_Tasa_Induccion;
   106|                              Else :New.Rva_Tsa_Ampro := v_Tasa_Nueva;
   107|                           End If;
   108| 
   109|                           :New.Rva_Vlor_Prma_Nta   :=  Round((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) / Iva, 2);
   110|                           :New.Rva_vlor_Prma_Anual :=  Round(((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) / Iva)*12*Iva, 2);
   111| 
   112|                       Else If :New.Rva_Cdgo_Ampro = '08' And v_Amparo_Integral = 'S'
   113|                               Then :New.Rva_Tsa_Ampro := v_tasa_Integral;
   114|                                    :New.Rva_Vlor_Prma_Nta   :=  Round((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) * (1 - (:New.Rva_Prcntje_Dscnto * 0.01))/ Iva ,2);
   115|                            End If;
   116|                   End If;
   117| 
   118|                   If :New.Rva_Usrio = Nit_Poliza And v_Web = 'S' And :New.Rva_Cdgo_Ampro = '01'
   119|                      Then
   120|                        Begin
   121|                         Insert Into Cnv_Radicaciones Values
   122|                                                   (v_Poliza,
   123|                                                    '00',
   124|                                                    '12',
   125|                                                    :New.Rva_Nmro_Item,
   126|                                                    Sysdate,
   127|                                                    'IN',
   128|                                                    v_Codigo_Convenio
   129|                                                    );
   130|                        Exception When Dup_Val_On_Index Then
   131|                          Null;
   132|                        End;
   133|                   End If;
   134| 
   135|                   Begin
   136|                      Insert Into Cnv_Asegurados Values
   137|                                                   (v_Poliza,
   138|                                                    v_Clase,
   139|                                                    v_Ramo,
   140|                                                    v_Solicitud,
   141|                                                    Sysdate,
   142|                                                    v_Tipo_Solicitud,
   143|                                                    :New.Rva_Cdgo_Ampro);
   144|                     Exception When Dup_Val_On_Index Then
   145|                       Null;
   146|                     End;
   147| 
   148|           End If;
   149| 
   150| 
   151|          Else -- Chequear si entr� por Web y No Tiene radicaci�n en Convenios.  Si es as� ser�a Inducci�n.
   152| 
   153| 
   154|               Begin
   155|                 Contador := 1;
   156|                 Select Cp.Pol_Nmro_Plza, Cp.Pol_Cdgo_Clse, Cp.Pol_Ram_Cdgo, :New.Rva_Nmro_Item, 'IN', Tc.Amparo_Integral,
   157|                        Cp.Tasa_Induccion, Cp.Tasa_Nueva, Cp.Tasa_Integral, Cp.Vigencia_Inicio, Cp.Vigencia_Fin,
   158|                        Cp.Novedad_Web, Cp.Codigo_Convenio
   159|                   Into v_Poliza, v_Clase, v_Ramo, v_Solicitud, v_Tipo_Solicitud, v_Amparo_Integral,
   160|                        v_Tasa_Induccion, V_Tasa_nueva, v_Tasa_Integral, v_Vigencia_Desde, v_Vigencia_Hasta,
   161|                        v_Web, v_Codigo_Convenio
   162|                   From Cnv_Convenio_Particular Cp, Cnv_Tipo_Convenio Tc
   163|                  Where Cp.Codigo_Convenio   = Tc.Codigo_Convenio
   164|                    And Cp.Pol_Nmro_Plza     = :New.Rva_Nmro_Plza
   165|                    And Cp.Pol_Cdgo_Clse     = :New.Rva_Clse_Plza
   166|                    And Cp.Pol_Ram_Cdgo      = :New.Rva_Ram_Cdgo
   167|                    And Trunc(Cp.Vigencia_Inicio)            <= Trunc(Sysdate)
   168|                    And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
   169|                    And Tc.Estado                   = 'A'
   170|                    And Cp.Autorizado_Tec           = 'S'
   171|                    And Cp.Autorizado_Com           = 'S'
   172|                    And Cp.Estado                   = 'V';
   173|               Exception When No_Data_Found Then
   174|                  Contador := 0;
   175|               End;
   176| 
   177|               If Contador >= 1
   178|                  Then
   179|                    Select P.Pol_Prs_Nmro_Idntfccion
   180|                      Into Nit_poliza
   181|                      From Plzas P
   182|                     Where P.Pol_Nmro_Plza  = v_Poliza
   183|                       And P.Pol_Cdgo_Clse  = '00'
   184|                       And P.Pol_Ram_Cdgo   = '12';
   185| 
   186|                    If :New.Rva_Usrio = Nit_Poliza And v_Web = 'S'
   187|                       Then
   188| 
   189|                         If Trunc(:New.Rva_Fcha_Dsde_Actual) < v_Vigencia_Desde
   190|                            Then Raise_Application_Error(-20101, 'Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES ' || SQLERRM);
   191|                         End If;
   192| 
   193|                         If :New.Rva_Cdgo_Ampro = '01'
   194|                            Then If v_Tipo_Solicitud in ('IN', 'IP')
   195|                                    Then :New.Rva_Tsa_Ampro := v_Tasa_Induccion;
   196|                                    Else :New.Rva_Tsa_Ampro := v_Tasa_Nueva;
   197|                                 End If;
   198| 
   199|                                 :New.Rva_Vlor_Prma_Nta   :=  Round((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) / Iva, 2);
   200|                                 :New.Rva_vlor_Prma_Anual :=  Round(((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) / Iva)*12*Iva, 2);
   201| 
   202|                             Else If :New.Rva_Cdgo_Ampro = '08' And v_Amparo_Integral = 'S'
   203|                                     Then :New.Rva_Tsa_Ampro := v_tasa_Integral;
   204|                                          :New.Rva_Vlor_Prma_Nta   :=  Round((:New.Rva_Vlor_Asgrdo_Ttal * (:New.Rva_Tsa_Ampro/100)) * (1 - (:New.Rva_Prcntje_Dscnto * 0.01))/ Iva ,2);
   205|                                  End If;
   206|                         End If;
   207| 
   208|                         If :New.Rva_Usrio = Nit_Poliza And v_Web = 'S' And :New.Rva_Cdgo_Ampro = '01'
   209|                            Then
   210|                              Begin
   211|                               Insert Into Cnv_Radicaciones Values
   212|                                                         (v_Poliza,
   213|                                                          '00',
   214|                                                          '12',
   215|                                                          :New.Rva_Nmro_Item,
   216|                                                          Sysdate,
   217|                                                          'IN',
   218|                                                          v_Codigo_Convenio
   219|                                                          );
   220|                              Exception When Dup_Val_On_Index Then
   221|                                Null;
   222|                              End;
   223|                         End If;
   224| 
   225|                         Begin
   226|                            Insert Into Cnv_Asegurados Values
   227|                                                         (v_Poliza,
   228|                                                          v_Clase,
   229|                                                          v_Ramo,
   230|                                                          v_Solicitud,
   231|                                                          Sysdate,
   232|                                                          v_Tipo_Solicitud,
   233|                                                          :New.Rva_Cdgo_Ampro);
   234|                           Exception When Dup_Val_On_Index Then
   235|                             Null;
   236|                           End;
   237| 
   238| 
   239|                    End If;
   240| 
   241|               End If;
   242| 
   243|      End If;
   244| 
   245|     EXCEPTION
   246|       WHEN others THEN
   247|         raise_application_error(-20102, 'Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES ' || SQLERRM);
   248|     END;
   249| 
   250| 
   251| END TR_CNV_ASEGURADOS;
   252| /
