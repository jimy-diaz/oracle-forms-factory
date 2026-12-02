-- Triggers/TR_CNV_INTEGRAL.trg, líneas 1-55
     1| --
     2| -- TR_CNV_INTEGRAL  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_NVDDES (Table)
     6| --   CNV_CONVENIO_PARTICULAR (Table)
     7| --   CNV_RADICACIONES (Table)
     8| --   CNV_TIPO_CONVENIO (Table)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TR_cnv_integral
    13|   Before insert ON ADMSISA.RSGOS_VGNTES_NVDDES
    14|   for each row
    15| DECLARE
    16| 
    17|  Si_Hay  Number;
    18| 
    19| BEGIN
    20| 
    21|   If :New.Rivn_Cdgo_Ampro = '08' And :New.Rivn_Tpo_Nvdad = '11'
    22|      Then
    23|             Select Count (1)
    24|               Into Si_Hay
    25|               From Cnv_Radicaciones Rad, Cnv_Convenio_Particular Cp, Cnv_Tipo_Convenio Tc
    26|               Where Rad.Solicitud = :New.Rivn_Nmro_Item
    27|                 And Rad.Poliza                           = :New.Rivn_Nmro_Plza
    28|                 And Rad.Clase                            = :New.Rivn_Clse_Plza
    29|                 And Rad.Ramo                             = :New.Rivn_Ram_Cdgo
    30|                 And Rad.Poliza                           = Cp.Pol_Nmro_Plza
    31|                 And Rad.Clase                            = Cp.Pol_Cdgo_Clse
    32|                 And Rad.Ramo                             = Cp.Pol_Ram_Cdgo
    33|                 And Rad.Codigo_Convenio                  = Cp.Codigo_Convenio
    34|                 And Trunc(Cp.Vigencia_Inicio)            <= Trunc(Sysdate)
    35|                 And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
    36|                 And Cp.Codigo_Convenio                    = Tc.Codigo_Convenio
    37|                 And Tc.Estado                             = 'A'
    38|                 And Cp.Autorizado_Tec                     = 'S'
    39|                 And Cp.Autorizado_Com                     = 'S'
    40|                 And Cp.Estado                             = 'V'
    41|                 And Tc.Amparo_Integral                    = 'S'
    42|                 And Cp.Tasa_Integral                      = 0;
    43| 
    44|             If Si_Hay >= 1
    45|               Then  :New.Rivn_Vlor_Dfrncia := 0;
    46|             End If;
    47|   End If;
    48| 
    49| EXCEPTION
    50|   WHEN OTHERS THEN
    51|     raise_application_error(-20107, 'Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes.' ||SQLERRM);
    52| 
    53| END TR_cnv_integral;
    54| /
