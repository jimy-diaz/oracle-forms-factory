-- Triggers/TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.trg, líneas 1-34
     1| --
     2| -- TRG_BIU_RSGOS_VGNTES_AVLOR_RVA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   RSGOS_VGNTES_AVLOR (Table)
     6| --   CG_REF_CODES (Table)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_BIU_RSGOS_VGNTES_AVLOR_RVA
    11| BEFORE INSERT OR UPDATE ON ADMSISA.RSGOS_VGNTES_AVLOR
    12| FOR EACH ROW
    13| DECLARE
    14| 	VNU_FUNC_ACTIVA     NUMBER(2) := 0;
    15| BEGIN
    16| 	
    17| 	SELECT COUNT(1) 
    18| 	INTO VNU_FUNC_ACTIVA
    19| 	FROM CG_REF_CODES
    20| 	WHERE RV_DOMAIN = 'REGISTRO_NOVEDADES'
    21| 	AND RV_LOW_VALUE = 'A'; 
    22| 	
    23| 	--Validamos si esta activa la funcionalidad
    24| 	IF ( VNU_FUNC_ACTIVA > 0 ) THEN
    25| 		
    26| 		IF ( :NEW.RVL_VLOR < 0 ) THEN
    27| 			RAISE_APPLICATION_ERROR(-20010,'No se permite registrar valores negativos para las solicitudes.');
    28| 		END IF;
    29| 		
    30| 	END IF;
    31| 
    32| END TRG_BIU_RSGOS_VGNTES_AVLOR_RVA;
    33| /
