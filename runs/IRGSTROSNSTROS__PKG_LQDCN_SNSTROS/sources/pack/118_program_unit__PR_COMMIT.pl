-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10864-L10896 | PR_COMMIT
PROCEDURE PR_COMMIT(BORRA NUMBER) IS
alert_button number;
BEGIN
  IF :SYSTEM.FORM_STATUS = 'CHANGED' THEN 
    BEGIN
      alert_button := Show_Alert('CG$ASK_COMMIT'); 
      IF alert_button = ALERT_BUTTON1 THEN 
        COMMIT;
        IF FU_ACTUALIZA_DEUDA(:DVA_NMRO_SLCTUD,:DVA_FCHA_MRA) THEN
           COMMIT;
           NULL;
        ELSE
          MOSTRAR_MENSAJE ('La Deuda no se Genero, Intente Salvar Nuevamente','E',FALSE); 
          ROLLBACK;
        END IF;
        IF BORRA = 1 THEN
          Clear_Block(NO_VALIDATE);
        END IF;
      ELSE
        IF BORRA = 1 THEN
          IF alert_button =ALERT_BUTTON2 THEN 
            Clear_Block(NO_VALIDATE);
          END IF;
        END IF;
      END IF;
    END;
  ELSE
    IF BORRA = 1 THEN
      Clear_Block(NO_VALIDATE);
    END IF;
  END IF;
END;
