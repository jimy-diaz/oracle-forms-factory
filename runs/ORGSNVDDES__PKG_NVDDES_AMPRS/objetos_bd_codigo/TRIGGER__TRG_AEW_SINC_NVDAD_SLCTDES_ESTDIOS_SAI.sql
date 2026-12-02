-- Triggers/TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.trg, líneas 1-91
     1| CREATE OR REPLACE TRIGGER trg_aew_sinc_nvdad_slctdes_estdios_sai
     2|   AFTER INSERT OR UPDATE ON slctdes_estdios  
     3|   FOR EACH ROW
     4| DECLARE
     5|   v_tipo_novedad VARCHAR2(2);
     6| BEGIN
     7|   
     8|   IF INSERTING THEN
     9|     -- Cambio de inquilino
    10|     IF :NEW.SES_TPO_SLCTUD = 'RI' THEN
    11|       INSERT INTO AEW_SINC_NVDDES_SAI (
    12|           NMRO_SOLICITUD,
    13|           TIPO_NOVEDAD,
    14|           ESTADO,
    15|           INTENTOS_PROCESAMIENTO,
    16|           FECHA_NOVEDAD
    17|       ) VALUES (
    18|           :NEW.SES_NMRO,
    19|           'RI',
    20|           '01',
    21|           0,
    22|           SYSDATE
    23|       );
    24|     END IF;
    25| 
    26|     --Ingreso de solicitudes que no corresponden a AD
    27|     IF :NEW.SES_USRIO <> 'ANALISIS_WEB' AND :NEW.SES_TPO_SLCTUD <> 'RI' THEN
    28|       INSERT INTO AEW_SINC_NVDDES_SAI (
    29|           NMRO_SOLICITUD,
    30|           TIPO_NOVEDAD,
    31|           ESTADO,
    32|           INTENTOS_PROCESAMIENTO,
    33|           FECHA_NOVEDAD
    34|       ) VALUES (
    35|           :NEW.SES_NMRO,
    36|           'GRL',
    37|           '01',
    38|           0,
    39|           SYSDATE
    40|       );
    41|     END IF;
    42|   END IF;
    43| 
    44|   -- Logica para UPDATE: cambios en SES_TPO_SLCTUD
    45|   IF UPDATING THEN
    46|     
    47|     -- Cambio tipo de inmueble
    48|     IF NVL(:OLD.SES_DSTNO_INMBLE, '0') <> NVL(:NEW.SES_DSTNO_INMBLE, '0') OR
    49|        NVL(:OLD.SES_TPO_INMBLE, '0') <> NVL(:NEW.SES_TPO_INMBLE, '0') THEN
    50|        
    51|       INSERT INTO AEW_SINC_NVDDES_SAI (
    52|           NMRO_SOLICITUD,
    53|           TIPO_NOVEDAD,
    54|           ESTADO,
    55|           INTENTOS_PROCESAMIENTO,
    56|           FECHA_NOVEDAD
    57|       ) VALUES (
    58|           :NEW.SES_NMRO,
    59|           'CTI',
    60|           '01',
    61|           0,
    62|           SYSDATE
    63|       );
    64| 
    65|     -- Cambios en demas campos de tipo de solicitud
    66|     ELSIF :NEW.SES_TPO_SLCTUD IN ('AC', 'AD', 'RC', 'RE', 'TS', 'AV') THEN
    67|       
    68|       v_tipo_novedad := :NEW.SES_TPO_SLCTUD;
    69|       
    70|       INSERT INTO AEW_SINC_NVDDES_SAI (
    71|           NMRO_SOLICITUD,
    72|           TIPO_NOVEDAD,
    73|           ESTADO,
    74|           INTENTOS_PROCESAMIENTO,
    75|           FECHA_NOVEDAD
    76|       ) VALUES (
    77|           :NEW.SES_NMRO,
    78|           v_tipo_novedad,
    79|           '01',
    80|           0,
    81|           SYSDATE
    82|       );  
    83|     END IF;    
    84|   END IF;
    85| EXCEPTION
    86|   WHEN OTHERS THEN
    87|     NULL;
    88| END trg_aew_sinc_nvdad_slctdes_estdios_sai;
    89| 
    90| /
