-- Triggers/TRG_DESTINO_TIPO.trg, líneas 1-41
     1| --
     2| -- TRG_DESTINO_TIPO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   SLCTDES_ESTDIOS (Table)
     6| --   AUDTRIAS_SLCTDES (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_DESTINO_TIPO
    11|    BEFORE UPDATE  ON ADMSISA.SLCTDES_ESTDIOS  FOR EACH ROW
    12| BEGIN
    13|   IF :OLD.SES_DSTNO_INMBLE != :NEW.SES_DSTNO_INMBLE THEN
    14|     BEGIN
    15|       INSERT INTO AUDTRIAS_SLCTDES
    16|          VALUES(:OLD.SES_NMRO,:OLD.SES_NMRO_PLZA, 'CD',:OLD.SES_CNON_ARRNDMNTO,
    17|                 :OLD.SES_VLR_ESTDIO, :OLD.SES_VLOR_DESCTO,USER,SYSDATE,:OLD.SES_USRIO_DESC,
    18|                 'Cambio en el Destino del Inmueble..'||:NEW.SES_DSTNO_INMBLE,NULL,
    19|                 :OLD.SES_CTA_ADMNSTRCION, :OLD.SES_UAR, :OLD.SES_ESTRATEGIA);
    20|     EXCEPTION
    21|       WHEN others THEN
    22|         raise_application_error(-20101, 'Error al insertar en auditoria Destino de Inmueble. TRG_DESTINO_TIPO ' || SQLERRM);
    23|     END;
    24|   END IF;
    25| 
    26|   IF :OLD.SES_TPO_INMBLE != :NEW.SES_TPO_INMBLE THEN
    27|     BEGIN
    28|       INSERT INTO AUDTRIAS_SLCTDES
    29|          VALUES(:OLD.SES_NMRO,:OLD.SES_NMRO_PLZA, 'CT',:OLD.SES_CNON_ARRNDMNTO,
    30|                 :OLD.SES_VLR_ESTDIO, :OLD.SES_VLOR_DESCTO,USER,SYSDATE,:OLD.SES_USRIO_DESC,
    31|                 'Cambio en el Tipo del Inmueble..'||:NEW.SES_TPO_INMBLE,NULL,:OLD.SES_CTA_ADMNSTRCION
    32|                 ,:OLD.SES_UAR, :OLD.SES_ESTRATEGIA);
    33|     EXCEPTION
    34|       WHEN others THEN
    35|         raise_application_error(-20102, 'Error al insertar en auditoria Tipo de Inmueble . TRG_DESTINO_TIPO ' || SQLERRM);
    36|     END;
    37|   END IF;
    38| 
    39| END TRG_DESTINO_TIPO;
    40| /
