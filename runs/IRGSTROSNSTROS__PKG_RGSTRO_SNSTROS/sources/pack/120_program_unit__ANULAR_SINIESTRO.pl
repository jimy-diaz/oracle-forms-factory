-- fuente: IRGSTROSNSTROS_CLEAN.fmt L12895-L13028 | ANULAR_SINIESTRO
PROCEDURE ANULAR_SINIESTRO(RAMO       VARCHAR2, 
                           POLIZA     IN NUMBER, 
                           SOLICITUD  IN NUMBER,
                           SINIESTRO  IN NUMBER,
                           FECHA_MORA DATE,
                           FECHA_PAGO IN DATE,
                           USUARIO    VARCHAR2,
                           MENSAJE    OUT VARCHAR2)IS
  ESTADO_SINIESTRO VARCHAR2(2);
  RECIBO           NUMBER(1);
  VALOR            NUMBER(18,2);
  PAGOS_AGENCIA    NUMBER;
  
BEGIN
  BEGIN
    SELECT SUM(EST_VLOR_AFNZDO)
      INTO VALOR
      FROM ESTADO_CTA_RCBOS, VLRES_PRDCTO
     WHERE EST_SLCTUD = SOLICITUD
       AND EST_FCHA_MRA = FECHA_MORA
       AND EST_ESTDO_RCBO != 'A'
       AND EST_CDGO_CNCPTO = VPR_CDGO
       AND VPR_ESTDO_CNTA IN ('S','R');  -- mantis 49429 GGM. 12/10/2016
    IF VALOR  >0 THEN
      mostrar_mensaje('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      NULL;
    WHEN TOO_MANY_ROWS THEN
      MOSTRAR_MENSAJE('El inquilino ha efectuado el pago a abonos al siniestro. Por lo tanto no se puede anular.','E',TRUE);      
    WHEN OTHERS THEN
	    MOSTRAR_MENSAJE( 'Error consultando los pagos efectuados '||sqlerrm,'E',TRUE);
  END;
  
  -- Mantis 87936 10/08/2020 GGM.
  BEGIN
    SELECT NVL(SUM(EST_VLOR_CIA),0)
      INTO PAGOS_AGENCIA
      FROM V_ABRESTDCUENTASTT
     WHERE EST_SLCTUD = SOLICITUD
       AND EST_FCHA_MRA = FECHA_MORA
       AND EST_CRTRIO_CNSLTA = 'S'
       AND EST_ESTADO LIKE 'PAGADO%';
     IF NVL(PAGOS_AGENCIA,0)  > 0 THEN
      mostrar_mensaje('Ya se han efectuado pagos a la inmobiliaria. Por lo tanto no se puede anular el siniestro.','E',TRUE);      
    END IF;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      null;
    WHEN OTHERS THEN
      mostrar_mensaje('Error consultando los pagos a la inmobiliaria.','E',TRUE);
  END;



  BEGIN
    SELECT SNA_ESTDO_SNSTRO INTO ESTADO_SINIESTRO
      FROM AVSOS_SNSTROS
     WHERE SNA_NMRO_ITEM   = SOLICITUD
       AND SNA_NMRO_SNSTRO = SINIESTRO
       AND SNA_NMRO_PLZA   = POLIZA
       AND SNA_RAM_CDGO    = RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('El siniestro no existe.','E',TRUE);
  END;
  IF ESTADO_SINIESTRO = '02' THEN
    MOSTRAR_MENSAJE('Ya se efectuaron pagos para el siniestro. El siniestro no se puede anular.','E',TRUE);
  ELSE
    BEGIN
      UPDATE AVSOS_SNSTROS
         SET SNA_ESTDO_SNSTRO = '06',
             SNA_ESTDO_PGO    = '02'
       WHERE SNA_NMRO_ITEM = SOLICITUD
         AND SNA_NMRO_SNSTRO = SINIESTRO
         AND SNA_NMRO_PLZA   = POLIZA
         AND SNA_RAM_CDGO    = RAMO;
     IF SQL%NOTFOUND THEN
       MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE);
     END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MOSTRAR_MENSAJE('Error al anular el siniestro','E',TRUE);
    END;
    
      BEGIN
        UPDATE DDAS_VGNTES_ARRNDMNTOS
           SET DVA_ESTDO = '04',
               DVA_USRIO = USUARIO,
               DVA_FCHA_MDFCCION = SYSDATE
         WHERE DVA_NMRO_SLCTUD   = SOLICITUD
           AND DVA_FCHA_MRA  = FECHA_MORA;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
      END;
      IF SQL%NOTFOUND THEN
        MOSTRAR_MENSAJE('Error al anular la deuda','E',TRUE);
      ELSE
        BEGIN 
          UPDATE CASOS_CBRNZA
             SET CSC_ESTDO_CBRANZA = '03',
                 CSC_USRIO = USUARIO,
                 CSC_FCHA_MDFCCION = SYSDATE
           WHERE CSC_NMRO_SLCTUD  = SOLICITUD
             AND CSC_FCHA_MRA     = FECHA_MORA;
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error al anular el caso en cobranza','E',TRUE);
        END;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE( 'Error al anular el caso en cobranza','E',TRUE);
        ELSE
          --TERMINAR LAS LIQUIDACIONES
          BEGIN 
            UPDATE LQDCNES_DTLLE
               SET LQT_ESTDO_LQDCION = '02',
                   LQT_USER          = USUARIO,
                   LQT_FCHA_MDFCCION = SYSDATE
             WHERE LQT_NMRO_SLCTUD  = SOLICITUD
               AND LQT_FCHA_MRA     = FECHA_MORA
               AND LQT_NMRO_SNSTRO  = SINIESTRO
               AND LQT_RAM_CDGO     = RAMO;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al anular las liquidaciones','E',TRUE);           
          END;
        END IF;          
      END IF;
  
  END IF;
END;
