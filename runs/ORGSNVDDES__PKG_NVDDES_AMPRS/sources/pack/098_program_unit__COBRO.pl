-- fuente: ORGSNVDDES_CLEAN.fmt L10262-L10734 | COBRO
PROCEDURE COBRO(TIPO_TASA         VARCHAR2,
                TASA              NUMBER,
                VALOR_ASEGURADO   NUMBER,
                INCLUYE_IVA       VARCHAR2,
                PORC_DESCUENTO    NUMBER,
                FECHA_LIQUIDACION DATE,
                CERTIFICADO       NUMBER,
                PERIODO           VARCHAR2,
                MENSAJE           OUT VARCHAR2) IS
  PRORRATA              NUMBER := 1;
  PRIMA_RETRO_NETA      NUMBER(18, 2) := 0;
  PRIMA_RETRO_ANUAL     NUMBER(18, 2) := 0;
  PRIMA_RETRO_TOTAL     NUMBER(18, 2) := 0;
  IVA_RETRO             NUMBER(18, 2) := 0;
  PRIMA_RETRO_NETA_ANT  NUMBER(18, 2) := 0;
  PRIMA_RETRO_ANUAL_ANT NUMBER(18, 2) := 0;
  PRIMA_RETRO_TOTAL_ANT NUMBER(18, 2) := 0;
  IVA_RETRO_ANT         NUMBER(18, 2) := 0;
  DESCUENTO             NUMBER(18, 2) := 0;
  DESCUENTO_ANT         NUMBER(18, 2) := 0;
  IVA                   NUMBER(18, 2);
  FECHA_ACTUAL          DATE;
  FECHA_S               DATE;
  FECHA_N               DATE;
  CUOTAS                NUMBER(4, 2);
  PRIMA_NETA            NUMBER := 0;
  MNMO_DEDUCIBLE        NUMBER := 0;
  PRIMA_NETA_ANUAL      NUMBER := 0;
  PRIMA_ANUAL           NUMBER := 0;
  PRIMA_ANUAL_ANT       NUMBER := 0;
  PRIMA_NETA_ANT        NUMBER := 0;
  PRIMA_TOTAL           NUMBER := 0;
  PRIMA_TOTAL_ANT       NUMBER := 0;
  PRIMA_TTAL_ANT        NUMBER := 0;
  IVA_PRIMA             NUMBER := 0;
  IVA_PRIMA_ANT         NUMBER := 0;
  RETRO_NETA            NUMBER := 0;
  RETRO_ANUAL           NUMBER := 0;
  RETRO_TOTAL           NUMBER := 0;
  IVA_RETRO             NUMBER := 0;
  RETRO_NETA_ANT        NUMBER := 0;
  RETRO_ANUAL_ANT       NUMBER := 0;
  RETRO_TOTAL_ANT       NUMBER := 0;
  RETRO_DESCUENTO       NUMBER := 0;
  RETRO_DESCUENTO_ANT   NUMBER := 0;
  IVA_RETRO_ANT         NUMBER := 0;
  VALOR_ASEGURADO_ANT   NUMBER := 0;
  VALOR_DESCUENTO       NUMBER := 0;
  VALOR_DESCUENTO_ANT   NUMBER := 0;
  FECHA_COBRO           DATE;
  VALOR_COBRAR          NUMBER(18, 2);
  ANTICIPADO            NUMBER(1) := 0;

  CURSOR TASAS(AMPARO VARCHAR2) IS
    SELECT TAP_TSA_BSCA,
		       TAP_TPO_TSA,
		       TAP_DSCNTO_TMDOR,
		       TAP_NMRO_CUOTAS,
		       TAP_INCLYE_IVA
		  FROM TRFA_AMPROS_PRDCTO
		 WHERE TAP_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		   AND TAP_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		   AND TAP_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL
		   AND TAP_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA
		   AND TAP_TPO_PLZA = 'C';
		CURSOR TASAS_POLIZAS(AMPARO VARCHAR2) IS
		  SELECT RRA_TSA_AMPRO, RRA_TPO_TSA
		    FROM RSGOS_RCBOS_AMPRO
		   WHERE RRA_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
		     AND RRA_NMRO_ITEM = 0
		     AND RRA_NMRO_PLZA = :ANT_AGENCIA
		     AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		     AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		     AND RRA_FCHA_MDFCCION =
		         (SELECT TRUNC(MAX(RRA_FCHA_MDFCCION))
		            FROM RSGOS_RCBOS_AMPRO
		           WHERE RRA_CDGO_AMPRO = AMPARO
		             AND RRA_NMRO_ITEM = :SOLICITUD
		             AND RRA_NMRO_PLZA = :ANT_AGENCIA
		             AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		             AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
		CURSOR TASAS_RIESGO(AMPARO VARCHAR2) IS
		  SELECT RRA_TSA_AMPRO,
		         RRA_PRCNTJE_DDCBLE,
		         RRA_TPO_TSA,
		         RRA_VLOR_ASGRDO_FLTNTE
		    FROM RSGOS_RCBOS_AMPRO
		   WHERE RRA_CDGO_AMPRO = AMPARO
		     AND RRA_NMRO_ITEM = :SOLICITUD
		     AND RRA_NMRO_PLZA = :ANT_AGENCIA
		     AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		     AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
		     AND RRA_FCHA_MDFCCION =
		         (SELECT TRUNC(MAX(RRA_FCHA_MDFCCION))
		            FROM RSGOS_RCBOS_AMPRO
		           WHERE RRA_CDGO_AMPRO = AMPARO
		             AND RRA_NMRO_ITEM = :SOLICITUD
		             AND RRA_NMRO_PLZA = :ANT_AGENCIA
		             AND RRA_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
		             AND RRA_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
		

  CONTADOR      NUMBER := 1;
  PERIODOS      NUMBER(4) := 0;
  PERIODO_TASA  NUMBER(4);
  MESES         NUMBER(4);
  DIAS_VIGENCIA NUMBER := 1;
  DIAS_PERIODO  NUMBER := 1;
  DEDUCIBLE     NUMBER(4, 2) := 0;
  TASA_POLIZA   NUMBER(8, 5) := 0;
  TASA_RIESGO   NUMBER(8, 5) := 0;
  TIPO_POLIZA   VARCHAR2(1);
  TIPO_RIESGO   VARCHAR2(1);
  IVA_ANT       NUMBER(4, 2) := 0;
  FECHA         DATE;
  PRIMA         NUMBER;
  PRIMA_ANT     NUMBER;
BEGIN

  -- Trae el porcentaje de IVA definido
  BEGIN
    SELECT PAR_VLOR2
      INTO IVA
      FROM PRMTROS
     WHERE PAR_CDGO = '4' 
       AND PAR_MDLO = '6' 
       AND PAR_VLOR1 = '01' 
       AND PAR_FCHA_CREACION = (SELECT MAX(PAR_FCHA_CREACION)
									              FROM PRMTROS
									              WHERE PAR_VLOR1 = '01'
									                AND PAR_MDLO = '6' 
									                AND PAR_CDGO = '4');
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
      ROLLBACK;
      RETURN;
    WHEN OTHERS THEN
      MENSAJE := 'ERROR EN LA BUSQUEDA DEL IVA';
      ROLLBACK;
      RETURN;
  END;

  IF TIPO_TASA NOT IN ('M', 'U') THEN
    IF IVA_ANT = 0 THEN
      IVA_ANT := IVA;
    END IF;
  
    /*******************************************************************************
    **************/
    /* CALCULO DE LAS PRIMAS PARA CADA UNO DE LOS AMPAROS BASICOS        */
    /*******************************************************************************
    **************/
  
    IF TIPO_TASA = 'U' THEN
      PRIMA := (VALOR_ASEGURADO * TASA) / 100;
    ELSE
    
      PRIMA := ((VALOR_ASEGURADO * TASA) / 100) * PRORRATA;
    END IF;
    DESCUENTO     := (PRIMA * PORC_DESCUENTO) / 100;
    DESCUENTO_ANT := (PRIMA_ANT * PORC_DESCUENTO) / 100;
  
    /* VERIFICAR SI LA TARIFA DEL AMPARO INCLUYE IVA O NO */
  
    IF INCLUYE_IVA = 'N' THEN
      PRIMA           := PRIMA - DESCUENTO;
      PRIMA_NETA      := PRIMA;
      IVA_PRIMA       := (PRIMA * IVA) / 100;
      PRIMA_TOTAL     := PRIMA + IVA_PRIMA;
      PRIMA_ANUAL     := PRIMA * 12 * PRORRATA;
      PRIMA_ANT       := PRIMA_ANT - DESCUENTO_ANT;
      PRIMA_NETA_ANT  := PRIMA_ANT;
      IVA_PRIMA_ANT   := (PRIMA_ANT * IVA_ANT) / 100;
      PRIMA_TOTAL_ANT := PRIMA_ANT + IVA_PRIMA_ANT;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 12 * PRORRATA;
    ELSE
      PRIMA           := PRIMA - DESCUENTO;
      PRIMA_NETA      := PRIMA * (100 / (IVA + 100));
      IVA_PRIMA       := (PRIMA_NETA * (IVA / 100));
      PRIMA_TOTAL     := PRIMA;
      PRIMA_ANUAL     := PRIMA * 12 * PRORRATA;
      PRIMA_ANT       := PRIMA_ANT - DESCUENTO_ANT;
      PRIMA_NETA_ANT  := PRIMA_ANT * (100 / (IVA_ANT + 100));
      IVA_PRIMA_ANT   := (PRIMA_NETA_ANT * (IVA_ANT / 100));
      PRIMA_TOTAL_ANT := PRIMA_ANT;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 12 * PRORRATA;
    END IF;
  
    FECHA_N := TO_DATE(TO_CHAR(FECHA_LIQUIDACION, 'DD/MM/YYYY') || ' ' ||
                       '02:18:00',
                       'DD/MM/YYYY HH:MI:SS');
  
    IF TIPO_TASA = 'U' THEN
      PRIMA_ANUAL     := 0;
      PRIMA_ANUAL_ANT := 0;
      PERIODO_TASA    := 1;
    ELSIF TIPO_TASA = 'A' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 12);
      PRIMA_ANUAL     := PRIMA;
      PRIMA_ANUAL_ANT := PRIMA_ANT;
      PERIODO_TASA    := 12;
    ELSIF TIPO_TASA = 'S' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 6);
      PRIMA_ANUAL     := PRIMA * 2;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 2;
      PERIODO_TASA    := 6;
    ELSIF TIPO_TASA = 'T' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 3);
      PRIMA_ANUAL     := PRIMA * 4;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 4;
      PERIODO_TASA    := 3;
    ELSIF TIPO_TASA = 'B' THEN
      FECHA_S         := ADD_MONTHS(FECHA_N, 2);
      PRIMA_ANUAL     := PRIMA * 6;
      PRIMA_ANUAL_ANT := PRIMA_ANT * 6;
      PERIODO_TASA    := 2;
    END IF;
  
    IF :GLOBAL.CAMBIO_TIPO_TASA = '0' THEN
    
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_VLOR_DFRNCIA
          INTO FECHA_COBRO, VALOR_COBRAR
          FROM RSGOS_RCBOS_NVDAD
         WHERE REN_NMRO_ITEM = :SOLICITUD
           AND REN_NMRO_PLZA = :ANT_AGENCIA
           AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND REN_CDGO_AMPRO = '01'
           AND REN_TPO_NVDAD = '14'
         GROUP BY REN_VLOR_DFRNCIA;
        MESES           := MONTHS_BETWEEN(FECHA_COBRO, FECHA_LIQUIDACION);
        PRIMA_NETA_ANT  := PRIMA_NETA_ANT * MESES / PERIODO_TASA;
        PRIMA_NETA      := PRIMA_NETA * MESES / PERIODO_TASA;
        IVA_PRIMA_ANT   := IVA_PRIMA_ANT * MESES / PERIODO_TASA;
        IVA_PRIMA       := IVA_PRIMA * MESES / PERIODO_TASA;
        PRIMA_TOTAL_ANT := PRIMA_ANT;
        PRIMA_TOTAL     := PRIMA;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          ANTICIPADO := 1;
        WHEN OTHERS THEN
          MENSAJE := 'Error al encontrar el cobro anticipado de la prima.';
          ROLLBACK;
          RETURN;
        
      END;
    ELSE
      ANTICIPADO := 1;
    END IF;
  
    FECHA := TO_DATE('01' || '/' || SUBSTR(PERIODO, 1, 2) || '/' ||
                     SUBSTR(PERIODO, 3, 4) || ' ' || '01:07:00',
                     'DD/MM/YYYY HH:MI:SS');
  
    IF ANTICIPADO = 0 THEN
      /*COBRA LA DIFERENCIA ENTRE EL MES DE LA NOVEDAD Y EL MES ANTERIOR A LA SIGUIENTE FECHA DE COBRO DEL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + PRIMA_NETA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '13'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
      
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
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '13',
             PRIMA_NETA,
             FECHA,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    
      /* ACTUALIZA EL CERTFICADO CON LA DIFERENCIA POR COBRAR*/
      BEGIN
        UPDATE CRTFCDOS
           SET CER_VLOR_PRMA_NTA   = CER_VLOR_PRMA_NTA + PRIMA_NETA,
               CER_VLOR_PRMA_TTAL  = CER_VLOR_PRMA_TTAL + PRIMA_TOTAL,
               CER_VLOR_SMA_ASGRDA = CER_VLOR_SMA_ASGRDA + VALOR_ASEGURADO,
               CER_VLOR_IVA        = CER_VLOR_IVA + IVA_PRIMA
         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
           AND CER_NMRO_PLZA = :NUEVA_AGENCIA
           AND CER_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND CER_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        IF SQL%NOTFOUND THEN
          MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
          ROLLBACK;
          RETURN;
        END IF;
      END;
    
      /* REGISTRA EL SIGUIENTE COBRO QUE DEBE TENER EL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '14'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA_COBRO);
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
            (FECHA_COBRO,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '14',
             VALOR_COBRAR,
             FECHA_COBRO,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    ELSE
    
      /* REALIZA EL COBRO INICIAL PUES EL RIESGO VIENE DE UNA TASA DIFERENTE*/
    
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_VLOR_DFRNCIA = RIVN_VLOR_DFRNCIA + PRIMA_NETA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '13'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA);
      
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
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '13',
             PRIMA_NETA,
             FECHA,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    
      /* ACTUALIZA EL CERTFICADO CON EL COBRO INICIAL*/
      BEGIN
        UPDATE CRTFCDOS
           SET CER_VLOR_PRMA_NTA   = CER_VLOR_PRMA_NTA + PRIMA_NETA,
               CER_VLOR_PRMA_TTAL  = CER_VLOR_PRMA_TTAL + PRIMA_TOTAL,
               CER_VLOR_SMA_ASGRDA = CER_VLOR_SMA_ASGRDA + VALOR_ASEGURADO,
               CER_VLOR_IVA        = CER_VLOR_IVA + IVA_PRIMA
         WHERE CER_NMRO_CRTFCDO = CERTIFICADO
           AND CER_NMRO_PLZA = :NUEVA_AGENCIA
           AND CER_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND CER_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        IF SQL%NOTFOUND THEN
          MENSAJE := 'ERROR EN LA ACTUALIZACION DE CERTIFICADOS';
          ROLLBACK;
          RETURN;
        END IF;
      END;
    
      /* REGISTRA EL SIGUIENTE COBRO QUE DEBE TENER EL RIESGO*/
      BEGIN
        UPDATE RSGOS_VGNTES_NVDDES
           SET RIVN_NMRO_PLZA = :NUEVA_AGENCIA
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :NUEVA_AGENCIA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = '14'
           AND TRUNC(RIVN_FCHA_NVDAD) = TRUNC(FECHA_S);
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
            (FECHA_S,
             :AMP.APR_CDGO_AMPRO,
             :PARAMETER.P_CODIGO_RAMO,
             :SOLICITUD,
             :NUEVA_AGENCIA,
             :PARAMETER.P_CODIGO_CLASE,
             '14',
             PRIMA_NETA,
             FECHA_S,
             :PARAMETER.P_CODIGO_USUARIO);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MENSAJE := 'ERROR INSERTANDO COBRO SIGUIENTE PARA EL TIPO DE TASA.' ||
                     TIPO_TASA || ' ' || SQLERRM;
          ROLLBACK;
          RETURN;
      END;
    END IF;
  
  END IF;
END COBRO;
