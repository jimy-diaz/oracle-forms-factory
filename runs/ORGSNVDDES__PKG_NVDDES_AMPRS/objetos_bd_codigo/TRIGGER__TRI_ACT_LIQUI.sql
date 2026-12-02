-- Triggers/TRI_ACT_LIQUI.trg, líneas 1-114
     1| --
     2| -- TRI_ACT_LIQUI  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   VLRES_LQDCION (Table)
     6| --   SEQ_VLRESLQDCIONBK (Sequence)
     7| --   VLRES_LQDCION_BK (Table)
     8| --   VLRES_LQDCION_IMG (Table)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TRI_ACT_LIQUI BEFORE UPDATE OR INSERT OR DELETE ON "ADMSISA"."VLRES_LQDCION" 
    13| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    14| DECLARE
    15|  OPERACION VARCHAR2(1);
    16| 
    17| 
    18| BEGIN
    19| 
    20|   IF :NEW.VLQ_CNCPTO_VLOR IN ('07','08','09','13') AND (UPDATING OR INSERTING) THEN
    21|     RAISE_APPLICATION_ERROR(-20501,'El concepto para la liquidacion no es valido.');
    22|   ELSE
    23|     IF INSERTING THEN
    24|       OPERACION := 'I';
    25|     ELSIF UPDATING THEN
    26|       OPERACION := 'A';
    27|     ELSE
    28|       OPERACION := 'D';
    29|     END IF;
    30| 
    31|     -- PAGOS ANTICIPADOS GGM. 06/06/2012 ESTABA EL INSERT EN VARIAS FORMAS SE PASO AL TRIGGER
    32|     IF INSERTING THEN
    33|       BEGIN
    34|         INSERT INTO VLRES_LQDCION_BK
    35|           VALUES(SEQ_VLRESLQDCIONBK.NEXTVAL,:NEW.VLQ_NMRO_SLCTUD,:NEW.VLQ_TPO_LQDCION,:NEW.VLQ_PRDO,
    36|                  :NEW.VLQ_SERIE,:NEW.VLQ_RAM_CDGO,:NEW.VLQ_CDGO_AMPRO,:NEW.VLQ_CNCPTO_VLOR,
    37|                  :NEW.VLQ_USER,:NEW.VLQ_VLOR,:NEW.VLQ_VLOR_ORGNAL,:NEW.VLQ_FCHA_MDFCCION,
    38|                  :NEW.VLQ_ORGEN,:NEW.VLQ_DSCRPCION);
    39|       EXCEPTION
    40|         WHEN OTHERS THEN
    41|           RAISE_APPLICATION_ERROR(-20020,'Error en el trigger TRI_ACT_LIQUI '||SQLERRM);
    42|       END;
    43|     ELSE
    44|       BEGIN
    45|         INSERT INTO VLRES_LQDCION_BK
    46|           VALUES(SEQ_VLRESLQDCIONBK.NEXTVAL,:OLD.VLQ_NMRO_SLCTUD,:OLD.VLQ_TPO_LQDCION,:OLD.VLQ_PRDO,
    47|                  :OLD.VLQ_SERIE,:OLD.VLQ_RAM_CDGO,:OLD.VLQ_CDGO_AMPRO,:OLD.VLQ_CNCPTO_VLOR,
    48|                  :OLD.VLQ_USER,:OLD.VLQ_VLOR,:OLD.VLQ_VLOR_ORGNAL,:OLD.VLQ_FCHA_MDFCCION,
    49|                  :OLD.VLQ_ORGEN,:OLD.VLQ_DSCRPCION);
    50|       EXCEPTION
    51|         WHEN OTHERS THEN
    52|           RAISE_APPLICATION_ERROR(-20020,'Error en el trigger TRI_ACT_LIQUI '||SQLERRM);
    53|       END;
    54|     END IF;
    55| 
    56|     IF OPERACION != 'I' THEN
    57|       BEGIN
    58|         INSERT INTO VLRES_LQDCION_IMG
    59|           VALUES(:OLD.VLQ_NMRO_SLCTUD,:OLD.VLQ_TPO_LQDCION,:OLD.VLQ_PRDO,
    60|                  :OLD.VLQ_SERIE,:OLD.VLQ_RAM_CDGO,:OLD.VLQ_CDGO_AMPRO,:OLD.VLQ_CNCPTO_VLOR,
    61|                  :OLD.VLQ_USER,:OLD.VLQ_VLOR,:OLD.VLQ_VLOR_ORGNAL,:OLD.VLQ_FCHA_MDFCCION,
    62|                  :OLD.VLQ_ORGEN,:OLD.VLQ_DSCRPCION,USER,SYSDATE,OPERACION);
    63|       EXCEPTION
    64|         WHEN OTHERS THEN
    65|           RAISE_APPLICATION_ERROR(-20020,'Error en el trigger TR_ACT_LIQ.AL INSERTAR'||SQLERRM);
    66|       END;
    67|     END IF;
    68| 
    69|     /*
    70|     -- Se quita esta validaci�n por caso enviado por Mantis # 1603 Sol. 3343909 donde existe un reintegro
    71|     -- con el mismo valor. El sistema borra el registro de vlres_lqdcion del reintegro que se esta borrando
    72|     -- este activa el trigger y al hacer la consulta solo encuentra el anterior que ya tiene el valor pagado
    73|     -- mayor a 0, lo cual la variable deuda d� 1 y entra por el if del error.
    74|     -- Se creo trigger en ddas_plzas para validar que si el campo valor_pagado es mayor a cero no lo puede borrar.
    75| 
    76|     IF DELETING AND :OLD.VLQ_ORGEN = 'E' THEN
    77|     -- SE LE INCLUYE EL SELECT DEL MAX DE LA SERIE PARA QUE SOLO TOME UNA LIQUIDACION. SPPC. 28/02/2007.
    78| 
    79|       SELECT COUNT(d1.DDP_VLOR_PGDO)
    80|         INTO DEUDA
    81|         FROM LQDCNES_DTLLE l,DDAS_PLZAS d1
    82|        WHERE l.LQT_NMRO_SLCTUD = :OLD.VLQ_NMRO_SLCTUD
    83|          AND l.LQT_TPO_LQDCION = :OLD.VLQ_TPO_LQDCION
    84|          AND l.LQT_PRDO        = :OLD.VLQ_PRDO
    85|          AND l.LQT_SERIE       = :OLD.VLQ_SERIE
    86|          AND l.LQT_NMRO_SLCTUD = d1.DDP_NMRO_SLCTUD
    87|          AND l.LQT_FCHA_MRA    = d1.DDP_FCHA_MRA
    88|          AND d1.DDP_CNCPTO      = :OLD.VLQ_CNCPTO_VLOR
    89|          AND d1.DDP_VLOR_DDA    = ROUND(:OLD.VLQ_VLOR*LQT_NMRO_DIAS,0)*-1
    90|          AND d1.DDP_VLOR_PGDO  > 0
    91|          and d1.ddp_serie = (select max(d2.ddp_serie) from ddas_plzas d2
    92|                               where d2.DDP_NMRO_SLCTUD = d1.DDP_NMRO_SLCTUD
    93|                                 and d2.DDP_FCHA_MRA    = d1.DDP_FCHA_MRA
    94|                                 AND d2.DDP_CNCPTO      = :OLD.VLQ_CNCPTO_VLOR
    95|                                 AND d2.DDP_VLOR_DDA    = ROUND(:OLD.VLQ_VLOR*l.LQT_NMRO_DIAS,0)*-1);
    96|        IF NVL(DEUDA,0) > 0  THEN
    97|          RAISE_APPLICATION_ERROR(-20501,SERIE||'-'||SERIE1||'-'||DEUDA||'-'||
    98|                                         :OLD.VLQ_TPO_LQDCION||'-'||
    99|                                         :OLD.VLQ_PRDO||'-'||
   100|                                         :OLD.VLQ_SERIE||'-'||
   101|                                         :OLD.VLQ_CNCPTO_VLOR||'-'||
   102|                                         :OLD.VLQ_VLOR);
   103|          --'Error borrando la liquidaci�n del reintegro. Comuniquese con Innovaci�n Tecnol�gica. U');
   104|        END IF;
   105|     END IF;
   106|     */
   107| 
   108|   END IF;
   109| EXCEPTION
   110|    WHEN OTHERS THEN
   111|       RAISE_APPLICATION_ERROR(-20021,'Error en el trigger TRI_ACT_LIQUI.'||SQLERRM);
   112| END;
   113| /
