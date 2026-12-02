-- fuente: ORGSNVDDES_CLEAN.fmt L8885-L9217 | CESION_CON
PROCEDURE CESION_CON(SOLICITUD     IN NUMBER,
                     POLIZA        IN NUMBER,
                     CLASE_POLIZA  IN VARCHAR2,
                     RAMO          IN VARCHAR2,
                     SUCURSAL      IN VARCHAR2,
                     COMPANIA      IN VARCHAR2,
                     FECHA_NOVEDAD IN OUT DATE,
                     AMPARO        IN VARCHAR2,
                     CONCEPTO      IN VARCHAR2,
                     VALOR_ANT     IN NUMBER,
                     CERTIFICADO   IN NUMBER,
                     VALOR         IN NUMBER,
                     NOVEDAD       IN VARCHAR2,
                     ENTRO         IN NUMBER,
                     MENSAJE       IN OUT VARCHAR2,
                     USUARIO       IN VARCHAR2,
                     PERIODO       IN VARCHAR2,
                     MODULO        IN VARCHAR2) IS

  TASA                NUMBER := 0;
  DESCUENTO           NUMBER := 0;
  VALOR_DESCUENTO     NUMBER(18, 2) := 0;
  VALOR_DESCUENTO_ANT NUMBER(18, 2) := 0;
  FECHA_HORAS         VARCHAR2(1);
  FECHA               DATE;
  TIPO_TASA           VARCHAR2(2);
  CUOTAS              NUMBER := 0;
  MENSAJE2            VARCHAR2(200);
  PRIMA_NETA          NUMBER(18, 2) := 0;
  PRIMA_NETA_ANT      NUMBER(18, 2) := 0;
  PRIMA_TOTAL_ANT     NUMBER(18, 2) := 0;
  PRIMA_TOTAL         NUMBER(18, 2) := 0;
  PRIMA_ANUAL         NUMBER(18, 2) := 0;
  PRIMA_ANUAL_ANT     NUMBER(18, 2) := 0;
  IVA_PRIMA_ANT       NUMBER(18, 2) := 0;
  IVA_PRIMA           NUMBER(18, 2) := 0;
  RETRO_NETA          NUMBER(18, 2) := 0;
  RETRO_ANUAL         NUMBER(18, 2) := 0;
  RETRO_TOTAL         NUMBER(18, 2) := 0;
  IVA_RETRO           NUMBER(18, 2) := 0;
  RETRO_NETA_ANT      NUMBER(18, 2) := 0;
  RETRO_ANUAL_ANT     NUMBER(18, 2) := 0;
  RETRO_TOTAL_ANT     NUMBER(18, 2) := 0;
  IVA_RETRO_ANT       NUMBER(18, 2) := 0;
  IVA                 NUMBER := 0;
  V_TIPO_PORC					VARCHAR2(1);
  V_ASISTENCIA				PLZAS.POL_ASSTNCIA%TYPE;

  
  
  CURSOR TASAS(AMPARO VARCHAR2) IS
    SELECT TAP_TSA_BSCA, TAP_TPO_TSA, TAP_DSCNTO_TMDOR, TAP_NMRO_CUOTAS,TAP_TPO_PRCNTJE_TSA
      FROM TRFA_AMPROS_PRDCTO
     WHERE TAP_CDGO_AMPRO = AMPARO AND TAP_RAM_CDGO = RAMO AND
           TAP_SUC_CDGO = SUCURSAL AND TAP_CIA_CDGO = COMPANIA AND
           TAP_TPO_PLZA = 'C';
BEGIN
  BEGIN
    SELECT PAR_VLOR2
      INTO IVA
      FROM PRMTROS
     WHERE PAR_CDGO = '4' AND PAR_MDLO = '6' AND PAR_VLOR1 = '01' AND
           PAR_FCHA_CREACION =
           (SELECT MAX(PAR_FCHA_CREACION)
              FROM PRMTROS
             WHERE PAR_VLOR1 = '01' AND PAR_MDLO = '6' AND PAR_CDGO = '4');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA -1';
      ROLLBACK;
      RETURN;
    WHEN OTHERS THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA -2';
      ROLLBACK;
      RETURN;
  END;
  OPEN TASAS(AMPARO);
  FETCH TASAS
    INTO TASA, TIPO_TASA, DESCUENTO, CUOTAS,V_TIPO_PORC;
  IF TASAS%NOTFOUND THEN
    MENSAJE := 'ERROR EN LA TASA DEL AMPARO ' || AMPARO || sqlerrm;
    ROLLBACK;
    RETURN;
  END IF;
  CLOSE TASAS;
  
  -- VERIFICA SI EL AMPARO ES DE ASISTENCIA Y SI LA POLIZA NUEVA TIENE CONVENIO
  IF V_TIPO_PORC = 'V' THEN
  	
    BEGIN
  	  SELECT POL_ASSTNCIA
  	    INTO V_ASISTENCIA
  	    FROM PLZAS
  	   WHERE POL_NMRO_PLZA = :NUEVA_AGENCIA;
  	  IF V_ASISTENCIA IS NULL OR V_ASISTENCIA = 'N' THEN
    	   MENSAJE := 'Debe retirar el amparo de asistencia. La póliza a la cual va a cesionar no tiene convenio de asistencia para emergencias domiciliarias.';
    	   ROLLBACK;
    	   RETURN;  	  	
  	  END IF;   
    EXCEPTION
    	 WHEN NO_DATA_FOUND THEN
    	   NULL;
    	 WHEN OTHERS THEN
    	   MENSAJE := 'ERROR CONSULTANDO SI LA POLIZA TIENE ASISTENCIA ';
    	   ROLLBACK;
    	   RETURN;
    END;
  END IF;
  /* EFECTUA LA LIQUIDACION*/
  PKG_OPERACION.PRC_LIQUIDACION(SOLICITUD,
              RAMO,
              POLIZA,
              FECHA_NOVEDAD,
              CLASE_POLIZA,
              AMPARO,
              CONCEPTO,
              0,
              VALOR,
              IVA,
              PERIODO,
              USUARIO,
              PRIMA_NETA_ANT,
              PRIMA_NETA,
              PRIMA_TOTAL_ANT,
              PRIMA_TOTAL,
              PRIMA_ANUAL_ANT,
              PRIMA_ANUAL,
              IVA_PRIMA_ANT,
              IVA_PRIMA,
              DESCUENTO,
              CUOTAS,
              MENSAJE2,
              TASA,
              TIPO_TASA,
              NULL,
              NULL,
              SUCURSAL,
              COMPANIA,
              NOVEDAD);
  IF MENSAJE2 IS NOT NULL THEN
    MENSAJE := MENSAJE2;
    ROLLBACK;
    RETURN;
  END IF;
  --MOSTRAR_MENSAJE('SALE DE LIQUIDACION ','E',FALSE);
  --MOSTRAR_MENSAJE('PRIMA NETA ANT '||TO_CHAR(PRIMA_NETA_ANT),'E',FALSE);
  --MOSTRAR_MENSAJE('PRIMA NETA '||TO_CHAR(PRIMA_NETA),'E',FALSE);
  -- verificar si la fecha de la novedad es anterior  a la del periodo actual, para calcular
  -- la prima retroactiva.
  
  -- MANTIS 60827 COMO SE ADICIONO LA VALIDACION DE NO CEDER UN RIESGO A UNA POLIZA NUEVA SIEMPRES Y CUANDO SE RETIRE EN EL MISMO MES DE LA CESION
  -- NO HAY NECESIDAD DE CAMBIAR LA FECHA QUE SE ENVIA EN EL CALCULO DE LA RETROACTIVIDAD SIEMPRES E EENVIA LA FECHA DE RETIRO.
  -- GGM 04/01/2018	
  
  PKG_OPERACION.PRC_CALCULAR_RETROACTIVIDAD(FECHA_NOVEDAD,
                          PERIODO,
                          PRIMA_NETA,
                          PRIMA_ANUAL,
                          PRIMA_TOTAL,
                          IVA_PRIMA,
                          PRIMA_NETA_ANT,
                          PRIMA_ANUAL_ANT,
                          PRIMA_TOTAL_ANT,
                          IVA_PRIMA_ANT,
                          VALOR_DESCUENTO,
                          VALOR_DESCUENTO_ANT,
                          RETRO_NETA,
                          RETRO_ANUAL,
                          RETRO_TOTAL,
                          IVA_RETRO,
                          RETRO_NETA_ANT,
                          RETRO_ANUAL_ANT,
                          RETRO_TOTAL_ANT,
                          IVA_RETRO_ANT,
                          MODULO,
                          'NO',
                          TIPO_TASA,
                          MENSAJE2);
  IF MENSAJE2 IS NOT NULL THEN
    MENSAJE := MENSAJE2;
    ROLLBACK;
    RETURN;
  END IF;
  --MOSTRAR_MENSAJE('SALE DE CALCULAR RETRO ','E',FALSE);
  --MOSTRAR_MENSAJE('RETRO NETA ANT '||TO_CHAR(RETRO_NETA_ANT),'E',FALSE);
  --MOSTRAR_MENSAJE('RETRO NETA '||TO_CHAR(RETRO_NETA),'E',FALSE);

  /* INSERTA LA NOVEDAD DE CESION*/
  BEGIN
    FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                     SUBSTR(PERIODO, 3, 4) || ' ' || '05:01:00',
                     'DD/MM/YYYY HH:MI:SS');
    UPDATE RSGOS_VGNTES_NVDDES
       SET RIVN_VLOR_DFRNCIA  = RIVN_VLOR_DFRNCIA + RETRO_NETA,
           RIVN_FCHA_MDFCCION = FECHA,
           RIVN_USRIO         = USUARIO
     WHERE RIVN_NMRO_ITEM = SOLICITUD AND RIVN_NMRO_PLZA = POLIZA AND
           RIVN_CLSE_PLZA = CLASE_POLIZA AND RIVN_RAM_CDGO = RAMO AND
           RIVN_CDGO_AMPRO = AMPARO AND RIVN_TPO_NVDAD = NOVEDAD AND
           RIVN_FCHA_NVDAD = FECHA_NOVEDAD;
  EXCEPTION
    WHEN OTHERS THEN
      MENSAJE := 'ERROR ACTUALIZANDO RSGOS VGNTES NVDDES ' || SQLERRM;
      ROLLBACK;
      RETURN;
  END;
  IF SQL%NOTFOUND THEN
    BEGIN
      INSERT INTO RSGOS_VGNTES_NVDDES
        (RIVN_FCHA_NVDAD,
         RIVN_CDGO_AMPRO,
         RIVN_RAM_CDGO,
         RIVN_NMRO_ITEM,
         RIVN_NMRO_PLZA,
         RIVN_CLSE_PLZA,
         RIVN_TPO_NVDAD,
         RIVN_VLOR_DFRNCIA,
         RIVN_FCHA_MDFCCION,
         RIVN_USRIO)
      VALUES
        (FECHA_NOVEDAD,
         AMPARO,
         RAMO,
         SOLICITUD,
         POLIZA,
         CLASE_POLIZA,
         NOVEDAD,
         RETRO_NETA,
         FECHA,
         USUARIO);
      IF SQL%NOTFOUND THEN
        MENSAJE := 'NO INSERTO';
      END IF;
    EXCEPTION
      WHEN no_data_found THEN
        MENSAJE := 'No datos';
        ROLLBACK;
        RETURN;
      WHEN TOO_MANY_ROWS THEN
        MENSAJE := 'Error varias filas';
        ROLLBACK;
        RETURN;
      WHEN value_error THEN
        MENSAJE := 'Error en datos';
        ROLLBACK;
        RETURN;
        --      WHEN dup_val_on_index THEN
      --           MENSAJE:='Error Valor Duplicado.';
      --           ROLLBACK;
      --           RETURN;
      WHEN cursor_already_open THEN
        MENSAJE := 'Error cursor ya existe';
        ROLLBACK;
        RETURN;
        --      WHEN OTHERS THEN
      --           MENSAJE:='Solamente se puede ingresar una novedad por periodo1';
      --           ROLLBACK;
      --           RETURN;
    END;
  END IF;
  /*                   GUARDA LA PRIMA RETROACTIVA                    */
  IF RETRO_NETA = 0 AND CONCEPTO = '01' THEN
    NULL;
  ELSE
    BEGIN
      FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                       SUBSTR(PERIODO, 3, 4) || ' ' || '02:01:00',
                       'DD/MM/YYYY HH:MI:SS');
      UPDATE RSGOS_VGNTES_NVDDES
         SET RIVN_VLOR_DFRNCIA  = RIVN_VLOR_DFRNCIA - RETRO_NETA_ANT +
                                  RETRO_NETA,
             RIVN_FCHA_MDFCCION = FECHA
       WHERE RIVN_NMRO_ITEM = SOLICITUD AND RIVN_NMRO_PLZA = POLIZA AND
             RIVN_CLSE_PLZA = CLASE_POLIZA AND RIVN_RAM_CDGO = RAMO AND
             RIVN_CDGO_AMPRO = AMPARO AND RIVN_TPO_NVDAD = '12' AND
             TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
      IF SQL%NOTFOUND THEN
        INSERT INTO RSGOS_VGNTES_NVDDES
          (RIVN_FCHA_NVDAD,
           RIVN_CDGO_AMPRO,
           RIVN_RAM_CDGO,
           RIVN_NMRO_ITEM,
           RIVN_NMRO_PLZA,
           RIVN_CLSE_PLZA,
           RIVN_TPO_NVDAD,
           RIVN_VLOR_DFRNCIA,
           RIVN_FCHA_MDFCCION,
           RIVN_USRIO)
        VALUES
          (FECHA,
           AMPARO,
           RAMO,
           SOLICITUD,
           POLIZA,
           CLASE_POLIZA,
           '12',
           RETRO_NETA - RETRO_NETA_ANT,
           FECHA,
           USUARIO);
      END IF;
    EXCEPTION
      WHEN OTHERS THEN
        MENSAJE := 'ERROR INSERTANDO RETROACTIVIDAD DEL AMPARO.' || ' ' ||SQLERRM;
        ROLLBACK;
        RETURN;
    END;
  END IF;
  /*          SUMA EN CERTIFICADO LA PRIMA RETROACTIVA               */
  BEGIN
    UPDATE CRTFCDOS
       SET CER_VLOR_PRMA_NTA  = CER_VLOR_PRMA_NTA - RETRO_NETA_ANT +
                                RETRO_NETA,
           CER_VLOR_PRMA_TTAL = CER_VLOR_PRMA_TTAL - RETRO_TOTAL_ANT +
                                RETRO_TOTAL,
           CER_VLOR_IVA       = CER_VLOR_IVA - IVA_RETRO_ANT + IVA_RETRO
     WHERE CER_NMRO_CRTFCDO = CERTIFICADO AND CER_NMRO_PLZA = POLIZA AND
           CER_CLSE_PLZA = CLASE_POLIZA AND CER_RAM_CDGO = RAMO;
    IF SQL%NOTFOUND THEN
      MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      MENSAJE := 'ERROR INSERTANDO CUOTAS DEL AMPARO.' || ' ' || SQLERRM;
      MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
  END;
exception
  WHEN OTHERS THEN
    MENSAJE := 'ERROR cesion con .' || ' ' || SQLERRM;
    ROLLBACK;
    RETURN;
END;
