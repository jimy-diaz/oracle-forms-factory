-- Procedimientos/INSERTA_RECHAZO.prc, líneas 1-34
     1| --
     2| -- INSERTA_RECHAZO  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   NVDDES_RCHZDAS (Table)
     6| --   STANDARD (Package)
     7| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     8| --
     9| CREATE OR REPLACE PROCEDURE ADMSISA.INSERTA_RECHAZO (CERTIFICADO NUMBER,
    10|                            POLIZA NUMBER,
    11|                            CLASE_POLIZA VARCHAR2,
    12|                            RAMO VARCHAR2,
    13|                            CODIGO_RECHAZO VARCHAR2,
    14|                            REGISTRO NUMBER,
    15|                            LINEA    VARCHAR2,
    16|                            SOLICITUD NUMBER,
    17|                            USUARIO VARCHAR2,
    18|                            MENSAJE OUT VARCHAR2) IS
    19|                            
    20| BEGIN
    21|    Insert into Nvddes_Rchzdas(nrz_nmro_crtfcdo,nrz_nmro_plza,nrz_clse_plza,
    22|                               nrz_ram_cdgo,nrz_cdgo_rchzo,nrz_nmro_rgstro,
    23|                               nrz_cntndo_rgstro,nrz_nmro_slctud,nrz_usrio,
    24|                               nrz_fcha_mdfccion)
    25|     Values(CERTIFICADO,POLIZA,CLASE_POLIZA,'12',CODIGO_RECHAZO,REGISTRO,LINEA,
    26|            SOLICITUD,USUARIO,sysdate);
    27|    Exception 
    28|      when dup_val_on_index then  -- mantis 68926
    29|        null;
    30|      when others then
    31|        MENSAJE:='Error insercion tabla de novedades'||sqlerrm;
    32| END;
    33| /
