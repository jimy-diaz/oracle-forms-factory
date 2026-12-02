-- Triggers/TRG_PLZAS_ANTCPDO.trg, líneas 1-48
     1| --
     2| -- TRG_PLZAS_ANTCPDO  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   PLZAS (Table)
     6| --   PKG_SINIESTROS (Package)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_PLZAS_ANTCPDO
    11|  BEFORE INSERT OR UPDATE ON ADMSISA.PLZAS for each row
    12| declare
    13|   -- local variables here
    14| begin
    15| 
    16|   IF INSERTING THEN
    17|     IF :NEW.POL_PAGO_ANTICIPADO = 'N' AND
    18|       PKG_SINIESTROS.FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'S' THEN
    19|         RAISE_APPLICATION_ERROR(-20500,'Debe actualizar la marca de pago anticipado porque la forma de giro es anticipada..');
    20|     END IF;
    21|     IF :NEW.POL_PAGO_ANTICIPADO = 'S' AND
    22|       PKG_SINIESTROS.FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'N' THEN
    23| 	  	RAISE_APPLICATION_ERROR(-20501,'Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada.. ');
    24| 	  END IF;
    25|   ELSE
    26|     IF :OLD.POL_PAGO_ANTICIPADO != :NEW.POL_PAGO_ANTICIPADO OR :OLD.POL_FRMA_GIRO != :NEW.POL_FRMA_GIRO THEN
    27|       IF :NEW.POL_PAGO_ANTICIPADO = 'N' AND
    28|         PKG_SINIESTROS.FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'S' THEN
    29|         RAISE_APPLICATION_ERROR(-20500,'Debe actualizar la marca de pago anticipado porque la forma de giro es anticipada..');
    30|       END IF;
    31|       IF :NEW.POL_PAGO_ANTICIPADO = 'S' AND
    32|         PKG_SINIESTROS.FUN_VALIDA_MARCA_ANTICIPADA(:NEW.POL_FRMA_GIRO) = 'N' THEN
    33| 	  	  RAISE_APPLICATION_ERROR(-20501,'Debe quitar la marca de pago anticipado porque la forma de giro no es anticipada.. ');
    34| 	    END IF;
    35| 	  END IF;
    36| 
    37|     IF :OLD.POL_FRMA_GIRO != :NEW.POL_FRMA_GIRO THEN
    38|        IF PKG_SINIESTROS.FUN_VALIDA_FECHA_CERRADA(:NEW.POL_FRMA_GIRO) = 'S' THEN
    39|  	  	  RAISE_APPLICATION_ERROR(-20502,'Esta intentando actualizar a una forma de giro que tiene fechas de pago pendientes de cerrar. ');
    40| 
    41|        END IF;
    42|     END IF;
    43|    END IF;
    44| 
    45| 
    46| end TRG_PLZAS_ANTCPDO;
    47| /
