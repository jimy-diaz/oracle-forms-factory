-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L2601-L2709 | GRABAR
PROCEDURE GRABAR IS

  MENSAJE    VARCHAR2(100);
  Fecha      DATE;
  PAGO       VARCHAR2(1);
  RESP       NUMBER;
  valor      number;
  
  BEGIN
	  break;
	  CONSULTAR_DEVUELTO;
	  IF :PARAMETER.P_CODIGO_MODULO = '5' THEN
       IF :ESTADO = '04' THEN
         MOSTRAR_MENSAJE('En el módulo jurídico no se pueden devolver contratos por este concepto.','E',TRUE);
       END IF;
	  END IF;
	
    IF :SNA.SNA_ESTDO_SNSTRO IN ('03','04','09') THEN
      MOSTRAR_MENSAJE('El contrato se encuentra desistido o terminado. No puede realizar la operación.','E',TRUE);
    ELSIF :SNA.SNA_ESTDO_SNSTRO != '01' AND:ESTADO = '04' THEN
      MOSTRAR_MENSAJE('El siniestro esta vigente no se puede desistir, se debe terminar el contrato.','E',TRUE);
    ELSIF :SNA.SNA_ESTDO_SNSTRO = '01' AND :ESTADO = '03' THEN
      PAGO := PKG_NVDDES_INDMNZCNES.FUN_VALIDA_PAGOS(:SNA_NMRO_ITEM,:SNA_FCHA_SNSTRO);
      IF PAGO = 'N' THEN
      	SELECT SUM(V.EST_VLOR_CIA)
        INTO VALOR
        FROM V_ABRESTDCUENTASTT V
       WHERE V.EST_SLCTUD = :SNA_NMRO_ITEM
         AND V.EST_FCHA_MRA = :SNA_FCHA_SNSTRO
         AND V.EST_CRTRIO_CNSLTA = 'S'
         AND V.EST_ESTADO LIKE 'PAGADO%';
       IF nvl(valor,0) = 0 then
        MOSTRAR_MENSAJE('El siniestro es nuevo no se puede devolver, se debe desistir el contrato.','E',TRUE);
       END IF;
      END IF;
    END IF;
  
    IF :DEUDA = 0 THEN
      IF :ESTADO = '04' AND :SNA_ESTDO_PGO = '00' THEN
        NULL;
      ELSE
        MOSTRAR_MENSAJE('No hay valores para descontar a la inmobiliaria. ','I',FALSE);
        SET_ALERT_PROPERTY('MSG_PREGUNTA',
                           ALERT_MESSAGE_TEXT,
                           ' Desea Continuar con la devolución ? ');
        RESP := SHOW_ALERT('MSG_PREGUNTA');
        IF RESP != ALERT_BUTTON1 THEN
          RAISE Form_Trigger_Failure;
        END IF;
      END IF;
    ELSIF :DEUDA < 0 THEN
      IF :ESTADO = '04' THEN
        IF :SNA_ESTDO_PGO = '00' THEN
          NULL;
        ELSE
          MOSTRAR_MENSAJE('El valor a girar a la inmobiliaria es: ' ||to_char(:deuda * -1),'I',FALSE);
          SET_ALERT_PROPERTY('MSG_PREGUNTA',
                               ALERT_MESSAGE_TEXT,
                             ' Desea Continuar con la devolución ? ');
          RESP := SHOW_ALERT('MSG_PREGUNTA');
          IF RESP != ALERT_BUTTON1 THEN
            RAISE Form_Trigger_Failure;
          END IF;
        END IF;
      ELSIF :ESTADO = '03' THEN
        MOSTRAR_MENSAJE('El valor a girar a la inmobiliaria es: ' ||to_char(:deuda * -1),'I',FALSE);
        SET_ALERT_PROPERTY('MSG_PREGUNTA',
                           ALERT_MESSAGE_TEXT,
                           ' Desea Continuar con la devolución ? ');
        RESP := SHOW_ALERT('MSG_PREGUNTA');
        IF RESP != ALERT_BUTTON1 THEN
          RAISE Form_Trigger_Failure;
        END IF;
      END IF;
    ELSIF :DEUDA > 0 THEN
      MOSTRAR_MENSAJE('El valor a descontar a la inmobiliaria es: ' ||to_char(:deuda),'I',FALSE);
      SET_ALERT_PROPERTY('MSG_PREGUNTA',
                         ALERT_MESSAGE_TEXT,
                         ' Desea Continuar con la devolución ? ');
      RESP := SHOW_ALERT('MSG_PREGUNTA');
      IF RESP != ALERT_BUTTON1 THEN
        RAISE Form_Trigger_Failure;
      END IF;
    END IF;
	
    BEGIN
      PKG_NVDDES_INDMNZCNES.PRC_DEVOLUCION(:SNA.SNA_NMRO_ITEM,
  	                                       :SNA_FCHA_SNSTRO,
  	                                       :CND_FCHA_DVLCION,
  	                                       :PARAMETER.P_CODIGO_USUARIO,
  	                                       :ESTADO,
  	                                       :PARAMETER.P_CODIGO_MODULO,
  	                                       :CND.CND_TXTO,
  	                                       :CND.CND_CDGO_DVLCION);
  	  COMMIT;
      MOSTRAR_MENSAJE('La Devolución fue Realizada. ','E',FALSE);
    EXCEPTION
  	  WHEN OTHERS THEN
  	    MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
     END;
  GO_BLOCK('SNA');
  GO_ITEM('SNA_NMRO_ITEM');
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE(SQLERRM,'I',FALSE);
    CLEAR_FORM(NO_VALIDATE,FULL_ROLLBACK);
    PRESENTACION;
END;
