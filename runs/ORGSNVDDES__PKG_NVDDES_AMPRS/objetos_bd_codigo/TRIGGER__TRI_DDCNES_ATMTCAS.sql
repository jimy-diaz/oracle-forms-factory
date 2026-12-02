-- Triggers/TRI_DDCNES_ATMTCAS.trg, líneas 1-50
     1| --
     2| -- TRI_DDCNES_ATMTCAS  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   VLRES_LQDCION (Table)
     6| --   ADTRIAS (Table)
     7| --   LQDCNES_DTLLE (Table)
     8| --   DBMS_STANDARD (Package)
     9| --   STANDARD (Package)
    10| --
    11| CREATE OR REPLACE TRIGGER ADMSISA.TRI_DDCNES_ATMTCAS AFTER UPDATE ON "ADMSISA"."VLRES_LQDCION" 
    12| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    13| DECLARE
    14|  FECHA_MORA   DATE;
    15|  F_DESDE      DATE;
    16|  F_HASTA      DATE;
    17|  VALOR        NUMBER;
    18|  SINIESTRO    NUMBER;
    19| 
    20| BEGIN
    21| 
    22|   IF :NEW.VLQ_DSCRPCION LIKE 'Se suspende la liquidaci�n por anulaci�n de la Deduc%' THEN
    23|     BEGIN
    24|       SELECT LQT_NMRO_SNSTRO,LQT_FCHA_MRA, LQT_FCHA_DSDE,LQT_FCHA_HSTA,ROUND(:OLD.VLQ_VLOR * LQT_NMRO_DIAS,0)
    25|         INTO SINIESTRO,FECHA_MORA,F_DESDE,F_HASTA,VALOR
    26|         FROM LQDCNES_DTLLE
    27|        WHERE LQT_NMRO_SLCTUD = :OLD.VLQ_NMRO_SLCTUD
    28|          AND LQT_TPO_LQDCION = :OLD.VLQ_TPO_LQDCION
    29|          AND LQT_PRDO = :OLD.VLQ_PRDO
    30|          AND LQT_SERIE = :OLD.VLQ_SERIE;
    31|     EXCEPTION
    32|       WHEN OTHERS THEN
    33|           RAISE_APPLICATION_ERROR(-20020,'Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS '||SQLERRM);
    34|     END;
    35| 
    36|     BEGIN
    37|       INSERT INTO ADTRIAS
    38|         VALUES('DDCCNES_AUTMTCAS','SOLICITUD',:OLD.VLQ_NMRO_SLCTUD,'F. MORA',TO_CHAR(FECHA_MORA,'DD/MM/YYYY'),
    39|                'F.DESDE',TO_CHAR(F_DESDE,'DD/MM/YYYY'),'F.HASTA',TO_CHAR(F_HASTA,'DD/MM/YYYY'),
    40|                'VR DEDUCC.',TO_CHAR(VALOR),'CONCEPTO',:OLD.VLQ_CNCPTO_VLOR,SINIESTRO,
    41|                '3',USER,SYSDATE,'ANULACION DE LA DEDUCCION AUTOMATICA');
    42|     EXCEPTION
    43|         WHEN OTHERS THEN
    44|           RAISE_APPLICATION_ERROR(-20021,'Error en el trigger TRI_DDCNES_ATMTCAS '||SQLERRM);
    45|       END;
    46|   END IF;
    47| 
    48| END;
    49| /
