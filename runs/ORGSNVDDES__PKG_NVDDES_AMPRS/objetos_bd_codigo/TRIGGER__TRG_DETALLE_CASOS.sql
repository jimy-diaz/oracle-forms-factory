-- Triggers/TRG_DETALLE_CASOS.trg, líneas 1-44
     1| --
     2| -- TRG_DETALLE_CASOS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DETALLE_CASOS_COBRAR (Table)
     6| --   HSTRCO_DETALLE_CASOS (Table)
     7| --   SEQ_HTR_DCASOS (Sequence)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DETALLE_CASOS
    12|   BEFORE DELETE OR UPDATE ON ADMSISA.DETALLE_CASOS_COBRAR for each row
    13| DECLARE
    14|  OPERACION VARCHAR2(1);
    15| 
    16| BEGIN
    17|  IF UPDATING THEN
    18|   OPERACION := 'A';
    19|  ELSE
    20|   OPERACION := 'D';
    21|  END IF;
    22| 
    23|  INSERT INTO HSTRCO_DETALLE_CASOS
    24|   VALUES(SEQ_HTR_DCASOS.NEXTVAL,
    25|          :OLD.SECUENCIA,
    26|          :OLD.SECUENCIA_COBRADOR,
    27|          :OLD.PERIODO_DISTRIBUCION,
    28|          :OLD.COBRADOR,
    29|          :OLD.NUMERO_SINIESTRO,
    30|          :OLD.RAMO,
    31|          :OLD.GESTION,
    32|          :OLD.TIPO_CARTERA,
    33|          :OLD.ESTADO_CASO,
    34|          :OLD.FECHA_ASIGNACION,
    35|          :OLD.VALOR_DEUDA_INICIAL,
    36|          :OLD.USUARIO_CREACION,
    37|          :OLD.FECHA_CREACION,
    38|          :OLD.USUARIO_MODIFICACION,
    39|          :OLD.FECHA_MODIFICACION,
    40|          USER,SYSDATE,OPERACION);
    41| 
    42| end TRG_DETALLE_CASOS;
    43| /
