-- Triggers/TR_AUD_ACTLZCION.trg, líneas 1-125
     1| --
     2| -- TR_AUD_ACTLZCION  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES_DTLLE (Table)
     6| --   ADTRIAS (Table)
     7| --   AVSOS_SNSTROS (Table)
     8| --   ENVIAR_CORREO (Procedure)
     9| --   LQDCNES_DTLLE_BK (Table)
    10| --   LQDCNES_DTLLE_IMG (Table)
    11| --   SEQ_LQDCNESDTLLEBK (Sequence)
    12| --   SSPNSNES_SNSTROS (Table)
    13| --   DUAL (Synonym)
    14| --   DBMS_STANDARD (Package)
    15| --   STANDARD (Package)
    16| --
    17| CREATE OR REPLACE TRIGGER ADMSISA.TR_AUD_ACTLZCION BEFORE UPDATE OR INSERT OR DELETE ON "ADMSISA"."LQDCNES_DTLLE" 
    18| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    19| DECLARE
    20|  OPERACION VARCHAR2(1);
    21|  FECHA     DATE;
    22|  EXISTE    NUMBER;
    23|  TEXTO     VARCHAR2(900);
    24| 
    25| 
    26| BEGIN
    27| 
    28|   SELECT LAST_DAY(ADD_MONTHS(SYSDATE,3)) INTO FECHA FROM DUAL;
    29| 
    30|   IF :NEW.LQT_FCHA_HSTA > FECHA THEN
    31|     RAISE_APPLICATION_ERROR(-20500,'Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a la fecha m�xima de programada ');
    32|   END IF;
    33| 
    34|   IF INSERTING THEN
    35|     OPERACION := 'I';
    36|   ELSIF UPDATING THEN
    37|     OPERACION := 'A';
    38|   ELSE
    39|     OPERACION := 'D';
    40|   END IF;
    41| 
    42|   -- PAGOS ANTICIPADOS GGM. 06/06/2012 SE QUITO DE VARIAS FORMAS Y SE DEJO EN EL TRIGGER
    43|   IF INSERTING THEN
    44|     BEGIN
    45|       INSERT INTO LQDCNES_DTLLE_BK
    46|         VALUES(SEQ_LQDCNESDTLLEBK.NEXTVAL,:NEW.LQT_NMRO_SLCTUD,:NEW.LQT_TPO_LQDCION,:NEW.LQT_PRDO,:NEW.LQT_SERIE,:NEW.LQT_FCHA_DSDE,
    47|                :NEW.LQT_FCHA_HSTA,:NEW.LQT_NMRO_DIAS,:NEW.LQT_ESTDO_LQDCION,:NEW.LQT_USER,
    48|                :NEW.LQT_FCHA_MDFCCION,:NEW.LQT_FCHA_MRA,:NEW.LQT_NMRO_SNSTRO,:NEW.LQT_RAM_CDGO);
    49|     EXCEPTION
    50|       WHEN OTHERS THEN
    51|         RAISE_APPLICATION_ERROR(-20501,'Error en trigger TR_AUD_ACTLZCION..'||sqlerrm);
    52|     END;
    53|   ELSE
    54|     BEGIN
    55|       INSERT INTO LQDCNES_DTLLE_BK
    56|         VALUES(SEQ_LQDCNESDTLLEBK.NEXTVAL,:OLD.LQT_NMRO_SLCTUD,:OLD.LQT_TPO_LQDCION,:OLD.LQT_PRDO,:OLD.LQT_SERIE,:OLD.LQT_FCHA_DSDE,
    57|                :OLD.LQT_FCHA_HSTA,:OLD.LQT_NMRO_DIAS,:OLD.LQT_ESTDO_LQDCION,:OLD.LQT_USER,
    58|                :OLD.LQT_FCHA_MDFCCION,:OLD.LQT_FCHA_MRA,:OLD.LQT_NMRO_SNSTRO,:OLD.LQT_RAM_CDGO);
    59|     EXCEPTION
    60|       WHEN OTHERS THEN
    61|         RAISE_APPLICATION_ERROR(-20501,'Error en trigger TR_AUD_ACTLZCION..'||sqlerrm);
    62|     END;
    63|   END IF;
    64|   IF OPERACION != 'I' THEN
    65|     BEGIN
    66|       INSERT INTO LQDCNES_DTLLE_IMG
    67|         VALUES(:OLD.LQT_NMRO_SLCTUD,:OLD.LQT_TPO_LQDCION,:OLD.LQT_PRDO,:OLD.LQT_SERIE,:OLD.LQT_FCHA_DSDE,
    68|                :OLD.LQT_FCHA_HSTA,:OLD.LQT_NMRO_DIAS,:OLD.LQT_ESTDO_LQDCION,:OLD.LQT_USER,
    69|                :OLD.LQT_FCHA_MDFCCION,:OLD.LQT_FCHA_MRA,:OLD.LQT_NMRO_SNSTRO,:OLD.LQT_RAM_CDGO,
    70|                USER,SYSDATE,OPERACION);
    71|     EXCEPTION
    72|       WHEN OTHERS THEN
    73|         RAISE_APPLICATION_ERROR(-20500,'Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_IMG ');
    74|     END;
    75| 
    76| -- Se adiciona esta validacion porque en los MANTIS Nos. 3382-5357 suspendieron las liquidaciones y no hay registro de suspensi�n
    77| -- no encontre el porque de estos casos por eso la validaci�n para saber que novedad esta suspendiendo la liquidaci�n
    78| -- Adicionalmente se creo tabla de historico de suspensiones para saber si la elimina alguna novedad. 02/03/2012 GGM.
    79| -- No se toma los siniestros nuevos porque cuando objetan se actualiza la liquidaci�n a '02' suspendido
    80|     IF UPDATING THEN
    81|       IF :OLD.LQT_ESTDO_LQDCION != :NEW.LQT_ESTDO_LQDCION THEN
    82|         IF :NEW.LQT_ESTDO_LQDCION = '02' THEN
    83|           SELECT COUNT(8)
    84|             INTO EXISTE
    85|             FROM AVSOS_SNSTROS
    86|            WHERE SNA_NMRO_SNSTRO = :OLD.LQT_NMRO_SNSTRO
    87|              AND SNA_ESTDO_SNSTRO NOT IN ('01','06','04');
    88|           IF NVL(EXISTE,0) > 0 THEN
    89|             SELECT COUNT(8)
    90|               INTO EXISTE
    91|               FROM SSPNSNES_SNSTROS
    92|              WHERE SSN_NMRO_SNSTRO = :OLD.LQT_NMRO_SNSTRO
    93|                AND TRUNC(SSN_FCHA_ACTLZCION) = TRUNC(SYSDATE);
    94|             IF NVL(EXISTE,0) = 0 THEN
    95|               INSERT INTO ADTRIAS
    96|                 VALUES('LQDCNES_DTLLE',
    97|                        :OLD.LQT_NMRO_SLCTUD,
    98|                        TO_CHAR(TRUNC(:OLD.LQT_FCHA_MRA),'DDMMYYYY'),
    99|                        :OLD.LQT_TPO_LQDCION,
   100|                        :OLD.LQT_PRDO,
   101|                        :OLD.LQT_SERIE,
   102|                        TO_CHAR(TRUNC(:OLD.LQT_FCHA_DSDE),'DDMMYYYY'),
   103|                        TO_CHAR(TRUNC(:OLD.LQT_FCHA_HSTA),'DDMMYYYY'),
   104|                        :OLD.LQT_NMRO_DIAS,
   105|                        NULL,NULL,
   106|                        'ESTDO_LQDCION',
   107|                        :OLD.LQT_ESTDO_LQDCION,
   108|                        :NEW.LQT_ESTDO_LQDCION,
   109|                        NULL,USER,
   110|                        SYSDATE,
   111|                        'SE ESTA ACTUALIZANDO LA LIQUIDACION A SUSPENDIDO SIN TENER REGISTRO DE SUSPENSION, MANTIS Nos. 3382-5357, SE COLOCA PARA ENCONTRAR EL ERROR');
   112|               TEXTO := 'La Solicitud '||:OLD.LQT_NMRO_SLCTUD||' - '||TRUNC(:OLD.LQT_FCHA_MRA)||' - '||:OLD.LQT_TPO_LQDCION||' - '||:OLD.LQT_PRDO||' - '||
   113|                        :OLD.LQT_SERIE||' - '||TRUNC(:OLD.LQT_FCHA_DSDE)||' - '||TRUNC(:OLD.LQT_FCHA_HSTA)||' - '||:OLD.LQT_NMRO_DIAS||' '||
   114|                        ' estan suspendiendo la liquidaci�n sin registro de suspensi�n.';
   115|               ENVIAR_CORREO('gloria.gantiva@segurosbolivar.com','gloria.gantiva@segurosbolivar.com','Error.Liquidaci�n Suspendida',Texto);
   116|             END IF;
   117|           END IF;
   118|         END IF;
   119|       END IF;
   120|     END IF;
   121|   END IF;
   122| 
   123| end TR_AUD_ACTLZCION;
   124| /
