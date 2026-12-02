-- Triggers/TR_LQD_FCHA.trg, líneas 1-63
     1| --
     2| -- TR_LQD_FCHA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   LQDCNES (Table)
     6| --   FCHAS_PGO (Table)
     7| --   LQDCNES_BK (Table)
     8| --   SEQ_LQDCNESBK (Sequence)
     9| --   DBMS_STANDARD (Package)
    10| --   STANDARD (Package)
    11| --
    12| CREATE OR REPLACE TRIGGER ADMSISA.TR_LQD_FCHA BEFORE UPDATE OR INSERT OR DELETE ON "ADMSISA"."LQDCNES" 
    13| REFERENCING OLD AS OLD NEW AS NEW FOR EACH ROW
    14| declare
    15|   ESTADO       FCHAS_PGO.FPG_ESTDO%TYPE;
    16| 
    17| 
    18| begin
    19|    BEGIN
    20|      SELECT FPG_ESTDO
    21|        INTO ESTADO
    22|        FROM FCHAS_PGO
    23|       WHERE FPG_FCHA_PGO = :NEW.LQD_FCHA_PGO;
    24| 
    25|      IF ESTADO != 'V'  THEN
    26|        RAISE_APPLICATION_ERROR(-20501,'La fecha de pago no se encuentra vigente ');
    27|      END IF;
    28|    EXCEPTION
    29|      WHEN NO_DATA_FOUND THEN
    30|        NULL;
    31|      WHEN OTHERS THEN
    32|         RAISE_APPLICATION_ERROR(-20502,'Error en estado de la fecha '||:new.lqd_fcha_pgo||' '||sqlerrm);
    33|    END;
    34| 
    35| 
    36|    IF INSERTING THEN
    37|      BEGIN
    38|        INSERT INTO LQDCNES_BK
    39|          VALUES(SEQ_LQDCNESBK.NEXTVAL,:NEW.LQD_NMRO_SLCTUD,:NEW.LQD_TPO_LQDCION,:NEW.LQD_PRDO,:NEW.LQD_FCHA_PGO,USER,SYSDATE);
    40|      EXCEPTION
    41|        WHEN OTHERS THEN
    42|          RAISE_APPLICATION_ERROR(-20503,'Error insertando auditoria en lqdcnes_bk '||sqlerrm);
    43|      END;
    44|    ELSE
    45|      BEGIN
    46|        INSERT INTO LQDCNES_BK
    47|          VALUES(SEQ_LQDCNESBK.NEXTVAL,:OLD.LQD_NMRO_SLCTUD,:OLD.LQD_TPO_LQDCION,:OLD.LQD_PRDO,:OLD.LQD_FCHA_PGO,USER,SYSDATE);
    48|      EXCEPTION
    49|        WHEN OTHERS THEN
    50|          RAISE_APPLICATION_ERROR(-20504,'Error insertando auditoria en lqdcnes_bk '||sqlerrm);
    51|      END;
    52|    END IF;
    53| 
    54| -- Se quita el if ya que si el periodo anterior menos el nuevo es menor a cero no lo inserta
    55| -- siempre lo debe insertar.  G.G.M. 21/06/2011
    56| --IF (TO_NUMBER(:OLD.LQD_PRDO) - TO_NUMBER(TO_CHAR(:NEW.LQD_FCHA_PGO,'MMYYYY'))) < 0  THEN
    57| -- Se desabilit� por el cambio de fecha de un siniestro
    58| --   RAISE_APPLICATION_ERROR(-20500,'Error en trigger TR_LQD_FCHA, no puede cambiar la fecha de pago el periodo es diferente');
    59| --null;
    60| 
    61| END TR_LQD_FCHA;
    62| /
