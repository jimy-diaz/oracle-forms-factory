-- fuente: IRGSTROSNSTROS_CLEAN.fmt L10624-L10816 | FU_VALIDA_SOLICITUD
FUNCTION FU_VALIDA_SOLICITUD RETURN BOOLEAN IS
BEGIN
  DECLARE
    P_TPO_IDNTFCCION   VARCHAR2(2);
    P                  PLZAS.POL_NMRO_PLZA%TYPE;
    P_NMRO_IDNTFCCION  NUMBER(12);
    P_NMBRE            VARCHAR(100);
    P_RESUL            BOOLEAN;
    P_TPO_IDNTFCCION1  VARCHAR2(2);
    P_NMRO_IDNTFCCION1 NUMBER(12);
    P_NMBRE1           VARCHAR(100);
    P_VALIDA           BOOLEAN;
    x                  DATE;
    Y                  NUMBER(10);
    P_NMRO_PLZA        NUMBER(10);
    P_CLSE_PLZA        VARCHAR2(2);
    P_RAM_CDGO         VARCHAR2(2);
   -- TIPO               PLZAS.POL_TPOPLZA%TYPE;
    ESTADO             PLZAS.POL_ESTADO_PLZA%TYPE;
    SALDO              CRTFCDOS.CER_VLOR_SLDO%TYPE;
    FECHA_MORA         DATE;
    SIN                NUMBER;
    V_PAGO             VARCHAR2(1);
    V_POLIZA_SIMON     NUMBER;
    V_POL_FCHA_HSTA_ACTUAL DATE;
  
    CURSOR C_DDAS_VGNTES IS
      SELECT DVA_FCHA_DSCPCION, DVA_FCHA_MRA
        FROM DDAS_VGNTES_ARRNDMNTOS, AMPROS_SNSTROS
       WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND DVA_ESTDO = '01' AND
             DVA_NMRO_SLCTUD = AMS_NMRO_ITEM(+) AND
             DVA_FCHA_MRA = AMS_FCHA_MRA(+) AND AMS_CDGO_AMPRO(+) = '01';
  BEGIN
    P_VALIDA := TRUE;
    BEGIN
      OPEN C_DDAS_VGNTES;
      FETCH C_DDAS_VGNTES
        INTO x, fecha_mora;
      IF C_DDAS_VGNTES%FOUND THEN
        BEGIN
          SELECT SNA_NMRO_SNSTRO
            INTO SIN
            FROM AVSOS_SNSTROS
           WHERE SNA_NMRO_ITEM = :DVA_NMRO_SLCTUD AND
                 SNA_FCHA_SNSTRO = FECHA_MORA;
          P_VALIDA := FALSE;
          MOSTRAR_MENSAJE('Ya existe un Siniestro Vigente para la Solicitud'||' FECHA MORA: '|| FECHA_MORA,
                          'E',
                          FALSE);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            DELETE DDAS_VGNTES_ARRNDMNTOS
             WHERE DVA_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND
                   DVA_FCHA_MRA = FECHA_MORA;
        END;
      ELSE
        --       message('No encontro siniestro');
        NULL;
      END IF;
      CLOSE C_DDAS_VGNTES;
    END;
    BEGIN
      IF P_VALIDA THEN
        IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD,
                            P_TPO_IDNTFCCION,
                            P_NMRO_IDNTFCCION,
                            P_NMBRE,
                            P_RESUL);
        IF P_RESUL THEN
          :PRS_TPO_IDNTFCCION1  := P_TPO_IDNTFCCION;
          :PRS_NMRO_IDNTFCCION1 := P_NMRO_IDNTFCCION;
          :PRS_NMBRE1           := P_NMBRE;
        ELSE
          :PRS_TPO_IDNTFCCION1  := null;
          :PRS_NMRO_IDNTFCCION1 := null;
          :PRS_NMBRE1           := null;
          P_VALIDA              := FALSE;
          --     :GLOBAL.DIRECCION:= 'S';
          MOSTRAR_MENSAJE('La Solicitud no ha sido Estudiada ', 'E', FALSE);
        END IF;
      END IF;
    END;
    BEGIN
      IF P_VALIDA THEN
        IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,
                      P_TPO_IDNTFCCION1,
                      P_NMRO_IDNTFCCION1,
                      P_NMBRE1,
                      P_RESUL,
                      P_NMRO_PLZA,
                      P_CLSE_PLZA,
                      P_RAM_CDGO,
                      V_POLIZA_SIMON);
        IF P_RESUL THEN
          BEGIN
            SELECT POL_NMRO_PLZA, POL_TPOPLZA,  POL_ESTADO_PLZA, POL_FCHA_HSTA_INCIAL, POL_FCHA_DSDE_ACTUAL,  POL_FCHA_HSTA_ACTUAL, POL_POLIZA_SIMON
              INTO P            , :TIPO_POLIZA, ESTADO         , :VIGENCIA_FINAL     , :DVA.VIGENCIA_INICIAL, V_POL_FCHA_HSTA_ACTUAL, :SNA.SNA_POLIZA_SIMON
              FROM PLZAS
             WHERE POL_NMRO_PLZA = P_NMRO_PLZA AND
                   POL_CDGO_CLSE = P_CLSE_PLZA AND
                   POL_RAM_CDGO = P_RAM_CDGO AND
                   POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                   POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA;
            IF :TIPO_POLIZA = 'I' THEN
              IF ESTADO NOT IN ('V','P') THEN
                --MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);
                null;
              ELSIF V_POL_FCHA_HSTA_ACTUAL <= :DVA.DVA_FCHA_MRA THEN
              	MOSTRAR_MENSAJE('La póliza Individual no se encuentra vigente. No se pueden registrar siniestros.','E',TRUE);
              
              END IF;
   
              -- VERIFICAR SALDO DE LA POLIZA INDIVIDUAL
              /*BEGIN
                SELECT SUM(CER_VLOR_SLDO)
                  INTO SALDO
                  FROM CRTFCDOS
                 WHERE CER_NMRO_PLZA = P_NMRO_PLZA AND
                       CER_CLSE_PLZA = P_CLSE_PLZA AND
                       CER_RAM_CDGO = P_RAM_CDGO;
                IF NVL(SALDO, 0) > 0 THEN
                  MOSTRAR_MENSAJE('No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. El saldo es ' ||to_char(saldo),'E',TRUE);
                END IF;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE);
              END;*/
              
              IF :SNA_POLIZA_SIMON IS NULL THEN
              	NULL;
              ELSE
	              BEGIN
	                V_PAGO := PKG_OPERACION.FUN_VALIDA_PAGO_PLZA(:SNA_POLIZA_SIMON);
	                IF V_PAGO = 'N' THEN
	              	  MOSTRAR_MENSAJE('No se puede registrar el siniestro, pertenece a una póliza individual que no ha cancelado la totalidad de las primas. ','E',TRUE);
	              	END IF;
	              EXCEPTION
	                WHEN OTHERS THEN  	
	              	  MOSTRAR_MENSAJE('Error consultando el saldo de la póliza Individual.','E',TRUE);
	              END;
              END IF;
              
              
            END IF;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('No puede ingresar el siniestro. La póliza de la solicitud pertenece a otra sucursal','E',TRUE);
          END;
        END IF;
        IF P_RESUL THEN
          :PRS_TPO_IDNTFCCION  := P_TPO_IDNTFCCION1;
          :PRS_NMRO_IDNTFCCION := P_NMRO_IDNTFCCION1;
          :PRS_NMBRE           := P_NMBRE1;
          :DVA_NMRO_PLZA       := P_NMRO_PLZA;
          :DVA_CLSE_PLZA       := P_CLSE_PLZA;
          :DVA.DVA_RAM_CDGO    := P_RAM_CDGO;
          :SNA_NMRO_PLZA       := P_NMRO_PLZA;
          :SNA_CLSE_PLZA       := P_CLSE_PLZA;
          :SNA_RAM_CDGO        := P_RAM_CDGO;
        ELSE
          BEGIN
            SELECT ARR_NMRO_IDNTFCCION,
                   ARR_TPO_IDNTFCCION,
                   PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)PRS_NMBRE,
                   SES_NMRO_PLZA,
                   '00',
                   '12'
              INTO :PRS_NMRO_IDNTFCCION,
                   :PRS_TPO_IDNTFCCION,
                   :PRS_NMBRE,
                   :DVA_NMRO_PLZA,
                   :DVA_CLSE_PLZA,
                   :DVA.DVA_RAM_CDGO
              FROM ARRNDTRIOS,SLCTDES_ESTDIOS
             WHERE ARR_NMRO_SLCTUD = :DVA_NMRO_SLCTUD AND
                   ARR_NMRO_SLCTUD = SES_NMRO;
            :SNA_NMRO_PLZA := :DVA_NMRO_PLZA;
            :SNA_CLSE_PLZA := :DVA.DVA_CLSE_PLZA;
            :SNA_RAM_CDGO  := :DVA.DVA_RAM_CDGO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('El arrendatario no existe.', 'E', TRUE);
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error obteniendo el arrendatario ' ||sqlerrm,'E',TRUE);
          END;
        END IF;
      END IF;
    END;
    RETURN(P_VALIDA);
  END;
  RETURN NULL;
END;
