-- Triggers/TRG_VALIDA_ERROR_DEUDA.trg, líneas 1-23
     1| --
     2| -- TRG_VALIDA_ERROR_DEUDA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   INCONSISTENCIAS_DEUDAS (Table)
     6| --   ENVIAR_CORREO (Procedure)
     7| --   STANDARD (Package)
     8| --
     9| CREATE OR REPLACE TRIGGER ADMSISA.TRG_VALIDA_ERROR_DEUDA
    10|   before INSERT ON ADMSISA.INCONSISTENCIAS_DEUDAS   for each row
    11| declare
    12| texto   varchar2(2000);
    13| 
    14| begin
    15|    IF :NEW.OBSERVACIONES LIKE '%object no longer exists%' THEN
    16|      TEXTO := 'SE ESTA PRESENTANDO ERROR EN LA TABLA DE DEUDAS CLIENTES.. VERIFICAR.. '||:NEW.SOLICITUD||' '||:NEW.FECHA_MORA||' '||:NEW.OBSERVACIONES;
    17|      ENVIAR_CORREO('gloria.gantiva@segurosbolivar.com','gloria.gantiva@segurosbolivar.com','Error en deuas Clientes',Texto);
    18|      ENVIAR_CORREO('gonzalo.chaparro@segurosbolivar.com','gonzalo.chaparro@segurosbolivar.com','Error en deuas Clientes',Texto);
    19|    END IF;
    20| 
    21| end TRG_VALIDA_ERROR_DEUDA;
    22| /
