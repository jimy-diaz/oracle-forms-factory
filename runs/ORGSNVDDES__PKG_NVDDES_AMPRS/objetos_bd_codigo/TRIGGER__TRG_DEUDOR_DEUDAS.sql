-- Triggers/TRG_DEUDOR_DEUDAS.trg, líneas 1-137
     1| --
     2| -- TRG_DEUDOR_DEUDAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   DDAS_ARRNDTRIOS (Table)
     6| --   DEUDAS_CLIENTES (Table)
     7| --   DEUDORES (Table)
     8| --   TIPOS_DEUDORES (Table)
     9| --   DEUDAS_CLIENTES (Synonym)
    10| --   DEUDORES (Synonym)
    11| --   TIPOS_DEUDORES (Synonym)
    12| --   DBMS_STANDARD (Package)
    13| --   STANDARD (Package)
    14| --
    15| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DEUDOR_DEUDAS
    16|   before INSERT OR UPDATE ON ADMSISA.DDAS_ARRNDTRIOS for each row
    17| declare
    18|   ENTRO        NUMBER:= 0;
    19|   V_SECUENCIA  NUMBER;
    20| 
    21| 
    22| BEGIN
    23|   IF :OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'P' THEN
    24|     ENTRO := 1;
    25|     BEGIN
    26|       UPDATE DEUDAS_CLIENTES
    27|          SET NUMERO_ID_DEUDOR = :NEW.DAR_NMRO_IDNTFCCION,
    28|              TIPO_ID_DEUDOR   = :NEW.DAR_TPO_IDNTFCCION,
    29|              USUARIO_MODIFICACION = USER,
    30|              FECHA_MODIFICACION = SYSDATE
    31|        WHERE NUMERO_OBLIGACION = :OLD.DAR_NMRO_SLCTUD
    32|          AND FECHA_INICIO_SINIESTRO = :OLD.DAR_FCHA_MRA;
    33|     EXCEPTION
    34|       WHEN OTHERS THEN
    35|         RAISE_APPLICATION_ERROR(-20501, 'Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS '||SQLERRM);
    36|     END;
    37| 
    38|     BEGIN
    39|       SELECT SECUENCIA_DEUDA
    40|         INTO V_SECUENCIA
    41|         FROM DEUDAS_CLIENTES
    42|        WHERE NUMERO_OBLIGACION = :OLD.DAR_NMRO_SLCTUD
    43|          AND FECHA_INICIO_SINIESTRO = :OLD.DAR_FCHA_MRA;
    44|     EXCEPTION
    45|       WHEN OTHERS THEN
    46|         RAISE_APPLICATION_ERROR(-20502, 'Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS '||SQLERRM);
    47|     END;
    48| 
    49|     BEGIN
    50|       UPDATE DEUDORES D
    51|          SET D.NUMERO_ID_DEUDOR = :NEW.DAR_NMRO_IDNTFCCION,
    52|              D.TIPO_ID_DEUDOR   = :NEW.DAR_TPO_IDNTFCCION,
    53|              D.USUARIO_MODIFICACION = USER,
    54|              D.FECHA_MODIFICACION = SYSDATE
    55|        WHERE D.SECUENCIA_DEUDA = V_SECUENCIA
    56|          AND EXISTS (SELECT * FROM TIPOS_DEUDORES T
    57|                       WHERE D.TIPO_DEUDOR = T.TIPO_DEUDOR
    58|                         AND T.MARCA_PRINCIPAL = 'S');
    59|     EXCEPTION
    60|       WHEN OTHERS THEN
    61|         RAISE_APPLICATION_ERROR(-20503, 'Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS '||SQLERRM);
    62|     END;
    63|   END IF;
    64| 
    65|   IF ENTRO = 0 THEN
    66|     IF :OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'I' THEN
    67|       BEGIN
    68|         UPDATE DEUDAS_CLIENTES
    69|            SET NUMERO_ID_DEUDOR = :NEW.DAR_NMRO_IDNTFCCION,
    70|                TIPO_ID_DEUDOR   = :NEW.DAR_TPO_IDNTFCCION,
    71|                USUARIO_MODIFICACION = USER,
    72|                FECHA_MODIFICACION = SYSDATE
    73|          WHERE NUMERO_OBLIGACION = :OLD.DAR_NMRO_SLCTUD
    74|            AND FECHA_INICIO_SINIESTRO = :OLD.DAR_FCHA_MRA;
    75|       EXCEPTION
    76|         WHEN OTHERS THEN
    77|           RAISE_APPLICATION_ERROR(-20504, 'Error al actualizar la tabla de deudas_clientes en TRG_DEUDOR_DEUDAS '||SQLERRM);
    78|       END;
    79| 
    80|       BEGIN
    81|         SELECT SECUENCIA_DEUDA
    82|           INTO V_SECUENCIA
    83|           FROM DEUDAS_CLIENTES
    84|          WHERE NUMERO_OBLIGACION = :OLD.DAR_NMRO_SLCTUD
    85|            AND FECHA_INICIO_SINIESTRO = :OLD.DAR_FCHA_MRA;
    86|       EXCEPTION
    87|         WHEN OTHERS THEN
    88|           RAISE_APPLICATION_ERROR(-20505, 'Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS '||SQLERRM);
    89|       END;
    90| 
    91|       BEGIN
    92|         UPDATE DEUDORES D
    93|            SET D.NUMERO_ID_DEUDOR = :NEW.DAR_NMRO_IDNTFCCION,
    94|                D.TIPO_ID_DEUDOR   = :NEW.DAR_TPO_IDNTFCCION,
    95|                D.USUARIO_MODIFICACION = USER,
    96|                D.FECHA_MODIFICACION = SYSDATE
    97|          WHERE D.SECUENCIA_DEUDA = V_SECUENCIA
    98|            AND EXISTS (SELECT * FROM TIPOS_DEUDORES T
    99|                         WHERE D.TIPO_DEUDOR = T.TIPO_DEUDOR
   100|                           AND T.MARCA_PRINCIPAL = 'S');
   101|       EXCEPTION
   102|         WHEN OTHERS THEN
   103|           RAISE_APPLICATION_ERROR(-20506, 'Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDAS '||SQLERRM);
   104|       END;
   105|     END IF;
   106|   END IF;
   107| 
   108|   IF :OLD.DAR_NMRO_IDNTFCCION != :NEW.DAR_NMRO_IDNTFCCION AND :OLD.DAR_TPO_ARRNDTRIO = 'C' THEN
   109|     BEGIN
   110|       SELECT SECUENCIA_DEUDA
   111|         INTO V_SECUENCIA
   112|         FROM DEUDAS_CLIENTES
   113|        WHERE NUMERO_OBLIGACION = :OLD.DAR_NMRO_SLCTUD
   114|          AND FECHA_INICIO_SINIESTRO = :OLD.DAR_FCHA_MRA;
   115|     EXCEPTION
   116|       WHEN OTHERS THEN
   117|         RAISE_APPLICATION_ERROR(-20505, 'Error al consultar la secuencia de la deuda en TRG_DEUDOR_DEUDAS '||SQLERRM);
   118|     END;
   119| 
   120|     BEGIN
   121|       UPDATE DEUDORES D
   122|          SET D.NUMERO_ID_DEUDOR = :NEW.DAR_NMRO_IDNTFCCION,
   123|              D.TIPO_ID_DEUDOR   = :NEW.DAR_TPO_IDNTFCCION,
   124|              D.USUARIO_MODIFICACION = USER,
   125|              D.FECHA_MODIFICACION = SYSDATE
   126|        WHERE D.SECUENCIA_DEUDA = V_SECUENCIA
   127|          AND D.NUMERO_ID_DEUDOR = :OLD.DAR_NMRO_IDNTFCCION
   128|          AND D.TIPO_ID_DEUDOR  = :OLD.DAR_TPO_IDNTFCCION;
   129|     EXCEPTION
   130|       WHEN OTHERS THEN
   131|         RAISE_APPLICATION_ERROR(-20506, 'Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DEUDAS '||SQLERRM);
   132|     END;
   133|   END IF;
   134| 
   135| END TRG_DEUDOR_DEUDAS;
   136| /
