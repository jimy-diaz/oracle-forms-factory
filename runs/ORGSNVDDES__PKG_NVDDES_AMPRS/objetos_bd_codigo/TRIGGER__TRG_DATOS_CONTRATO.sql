-- Triggers/TRG_DATOS_CONTRATO.trg, líneas 1-65
     1| --
     2| -- TRG_DATOS_CONTRATO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DATOS_CONTRATOS (Table)
     6| --   DATOS_CONTRATOS_HISTORICO (Table)
     7| --   SEQ_HISTORICO_CONTRATO (Sequence)
     8| --   DUAL (Synonym)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DATOS_CONTRATO
    13|   before delete OR  update  ON ADMSISA.DATOS_CONTRATOS
    14|   for each row
    15| declare
    16| 
    17|   V_SECUENCIA   NUMBER;
    18|   V_OPERACION   VARCHAR2(1);
    19| 
    20| begin
    21| 
    22|    SELECT SEQ_HISTORICO_CONTRATO.NEXTVAL
    23|      INTO V_SECUENCIA
    24|      FROM DUAL;
    25| 
    26|    IF UPDATING THEN
    27|      V_OPERACION := 'A';
    28|    ELSE
    29|      V_OPERACION := 'B';
    30|    END IF;
    31| 
    32|    INSERT INTO DATOS_CONTRATOS_HISTORICO
    33|    VALUES(v_secuencia,
    34|           :old.secuencia_contrato,
    35|           :old.solicitud,
    36|           :old.poliza,
    37|           :old.clase,
    38|           :old.ramo,
    39|           :old.fecha_inicio_contrato,
    40|           :old.periodo_inicial,
    41|           :old.periodo_porroga,
    42|           :old.canon_inicial,
    43|           :old.tipo_aumento_canon,
    44|           :old.monto_aumento_canon,
    45|           :old.usuario_creacion,
    46|           :old.fecha_creacion,
    47|           :old.cuota_inicial,
    48|           :old.tipo_aumento_cuota,
    49|           :old.monto_aumento_cuota,
    50|           :old.fecha_inicio_cuota,
    51|           :old.usuario_modificacion,
    52|           :old.fecha_modificacion,
    53|           :old.incluye_iva_comercial,
    54|           :old.datos_reales,
    55|           v_operacion,
    56|           user,
    57|           sysdate);
    58| 
    59| EXCEPTION
    60|   WHEN OTHERS THEN
    61|     RAISE_APPLICATION_ERROR(-20501,SQLERRM);
    62| 
    63| end TRG_DATOS_CONTRATO;
    64| /
