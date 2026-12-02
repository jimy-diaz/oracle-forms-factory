-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13097-L13527 | GUARDAR_ARRENDATARIOS
PROCEDURE GUARDAR_ARRENDATARIOS IS

  CURSOR NITS IS
    SELECT RVN_PRS_NMRO_IDNTFCCION, RVN_PRS_TPO_IDNTFCCION, RVN_TPO_NIT
      FROM RSGOS_VGNTES_NITS
     WHERE RVN_NMRO_ITEM = :SNA_NMRO_ITEM 
       AND RVN_NMRO_PLZA = :SNA_NMRO_PLZA 
       AND RVN_CLSE_PLZA = :SNA_CLSE_PLZA
       AND RVN_RAM_CDGO = :SNA_RAM_CDGO;
  CURSOR NITS_RET IS
    SELECT RRN_NMRO_IDNTFCCION, RRN_TPO_IDNTFCCION, RRN_TPO_NIT
      FROM RSGOS_RCBOS_NITS, CRTFCDOS
     WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM
       AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
       AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA 
       AND RRN_RAM_CDGO = :SNA_RAM_CDGO
       AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO
       AND RRN_NMRO_PLZA = CER_NMRO_PLZA
       AND RRN_CLSE_PLZA = CER_CLSE_PLZA
       AND RRN_RAM_CDGO = CER_RAM_CDGO 
       AND CER_FCHA_DSDE_ACTUAL =
           (SELECT MAX(CER_FCHA_DSDE_ACTUAL)
              FROM RSGOS_RCBOS_NITS, CRTFCDOS
             WHERE RRN_NMRO_ITEM = :SNA_NMRO_ITEM
               AND RRN_NMRO_PLZA = :SNA_NMRO_PLZA
               AND RRN_CLSE_PLZA = :SNA_CLSE_PLZA
               AND RRN_RAM_CDGO = :SNA_RAM_CDGO
               AND RRN_NMRO_CRTFCDO = CER_NMRO_CRTFCDO
               AND RRN_NMRO_PLZA = CER_NMRO_PLZA
               AND RRN_CLSE_PLZA = CER_CLSE_PLZA
               AND RRN_RAM_CDGO = CER_RAM_CDGO);
  CURSOR ARRENDATARIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRENDATARIOS_APROBADOS
     WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;

  CURSOR C_ARRNDTRIOS IS
    SELECT ARR_NMRO_IDNTFCCION, ARR_TPO_IDNTFCCION, ARR_TPO_ARRNDTRIO
      FROM ARRNDTRIOS
     WHERE ARR_SES_NMRO = :SNA_NMRO_ITEM;

  NMRO_IDEN NUMBER(12);
  TPO_IDEN  VARCHAR2(2);
  TPO_NIT   VARCHAR2(1);
  INSERTO   NUMBER(1):= 0;
  PRINCIPAL VARCHAR2(1);
  COD_CODAZZI  NUMBER;
  NMRO_SOL  NUMBER(10);
  NUMERO    NUMBER;
  ESTA		  VARCHAR2(1);

BEGIN
  --mostrar_mensaje('entra a guardar arrendatarioss','e',false);
  OPEN NITS;
  LOOP
    FETCH NITS
      INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
    IF NITS%NOTFOUND THEN
      IF INSERTO = 0 THEN
        OPEN NITS_RET;
        LOOP
          FETCH NITS_RET
            INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
          IF NITS_RET%NOTFOUND THEN
            EXIT;
          ELSE
            /*buscar el numero de radicacion del siniestro*/
            /*buscar el último número radicado de la persona*/
            /*insertar el número en la tabla solicitudes a enviar a las areas*/
            BEGIN
              NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('11Error consultando el último número radicado...' ||sqlerrm,'E',TRUE);
            END;
            
            IF NMRO_SOL IS NOT NULL THEN     
              BEGIN
                INSERT INTO SLCTDES_ENVIAR_AREAS
                  (SEA_CDGO_AREA,
                   SEA_CIA_CDGO,
                   SEA_NMRO_SLCTUD,
                   SEA_USRIO_PIDE,
                   SEA_USRIO,
                   SEA_FCHA_ACTLZCION)
                VALUES
                  ('14',
                   :PARAMETER.P_CODIGO_COMPAÑIA,
                   NMRO_SOL,
                   :PARAMETER.P_CODIGO_USUARIO,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE);
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  --                MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
              END;
            END IF;
        
            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;
        	   

            BEGIN
              INSERT INTO DDAS_ARRNDTRIOS
              VALUES
                (:SNA_NMRO_ITEM,
                 :SNA_FCHA_SNSTRO,
                 TPO_NIT,
                 TPO_IDEN,
                 NMRO_IDEN,
                 :SNA_NMRO_PLZA,
                 :SNA_CLSE_PLZA,
                 :SNA_RAM_CDGO);
              INSERTO := 1;
              IF SQL%NOTFOUND THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios === a la deuda','E',TRUE);
              END IF;
            EXCEPTION
              WHEN OTHERS THEN
                MOSTRAR_MENSAJE('Error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
            END;
          END IF;
        END LOOP;
        CLOSE NITS_RET;
        EXIT;
      ELSE
        EXIT;
      END IF;
    ELSE
      /*buscar el numero de radicacion del siniestro*/
      /*buscar el último númrero radicado de la persona*/
      /*insertar el número en la tabla solicitudes a enviar a las areas*/
      BEGIN
        NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error consultando el último número radicado2' ||sqlerrm,'E',TRUE);
      END;
    
      IF NMRO_SOL IS NOT NULL THEN
        BEGIN
          INSERT INTO SLCTDES_ENVIAR_AREAS
            (SEA_CDGO_AREA,
             SEA_CIA_CDGO,
             SEA_NMRO_SLCTUD,
             SEA_USRIO_PIDE,
             SEA_USRIO,
             SEA_FCHA_ACTLZCION)
          VALUES
            ('14',
             :PARAMETER.P_CODIGO_COMPAÑIA,
             NMRO_SOL,
             :PARAMETER.P_CODIGO_USUARIO,
             :PARAMETER.P_CODIGO_USUARIO,
             SYSDATE);
        EXCEPTION
          WHEN DUP_VAL_ON_INDEX THEN
            --MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
            NULL;
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('1Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
        END;
      END IF;

            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;

      BEGIN
        INSERT INTO DDAS_ARRNDTRIOS
        VALUES
          (:SNA_NMRO_ITEM,
           :SNA_FCHA_SNSTRO,
           TPO_NIT,
           TPO_IDEN,
           NMRO_IDEN,
           :SNA_NMRO_PLZA,
           :SNA_CLSE_PLZA,
           :SNA_RAM_CDGO);
        INSERTO := 1;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('error asociando los arrendatarios a la deuda','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('error asociando los arrendatarios a la deuda' ||SQLERRM,'E',TRUE);
      END;
      --   null;
    END IF;
  END LOOP;
  CLOSE NITS;
  IF :GLOBAL.DIRECCION = 'S' THEN
    IF :DRC.DIRECCION IS NULL THEN
      MOSTRAR_MENSAJE('La dirección del inmueble no ha sido ingresada.','E',TRUE);
    ELSE
      PRINCIPAL := 'N';
      OPEN ARRENDATARIOS;
      LOOP
        FETCH ARRENDATARIOS
          INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
        IF ARRENDATARIOS%NOTFOUND THEN
          EXIT;
        ELSE
          /*buscar el último número radicado de la persona*/
          /*inserTar el número en la tabla solicitudes a enviar a las areas*/
            -- VERIFICAR SI ES CLIENTE RESTRINGIDO Y GUARDAR EL LOG DE REGISTRO
            BEGIN
        	   DECLARE
        	   	 ESTA VARCHAR2(1);
        	   	 TIPO_RES NUMBER;
        	   	 MENSAJE VARCHAR2(1000);
        	   BEGIN
              ESTA:='0';
              MENSAJE := NULL;
              PK_TERCEROS.CLIENTE_RESTRINGIDO(TPO_IDEN,NMRO_IDEN,ESTA,TIPO_RES,MENSAJE,:PARAMETER.P_CODIGO_MODULO,'AS','S');
              IF ESTA = '1' THEN   	  
   	            MOSTRAR_MENSAJE(MENSAJE,'E',FALSE);
              END IF;
              EXCEPTION
              	WHEN OTHERS THEN
              	  MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
              END;
        	  END;
          
          BEGIN
            NMRO_SOL := NRO_SOL(NMRO_IDEN, TPO_IDEN, :SNA_NMRO_ITEM);
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error consultando el último número radicado1' ||sqlerrm,'E',TRUE);
          END;
          BEGIN
            INSERT INTO SLCTDES_ENVIAR_AREAS
              (SEA_CDGO_AREA,
               SEA_CIA_CDGO,
               SEA_NMRO_SLCTUD,
               SEA_USRIO_PIDE,
               SEA_USRIO,
               SEA_FCHA_ACTLZCION)
            VALUES
              ('14',
               :PARAMETER.P_CODIGO_COMPAÑIA,
               NMRO_SOL,
               :PARAMETER.P_CODIGO_USUARIO,
               :PARAMETER.P_CODIGO_USUARIO,
               SYSDATE);
          EXCEPTION
            WHEN DUP_VAL_ON_INDEX THEN
              --              MOSTRAR_MENSAJE('Petición de la solicitud a archivo ya existe.','I',FALSE);
              NULL;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('2Error al hacer la petición de la solicitud a archivo.' ||SQLERRM,'E',TRUE);
          END;
          BEGIN
            IF TPO_NIT = 'P' AND PRINCIPAL = 'N' THEN
              BEGIN
                SELECT RTRIM(SUBSTR(PAR_RFRNCIA,1,6))
                  INTO COD_CODAZZI
                  FROM PRMTROS
                 WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND
                       PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                       PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
              END;
              BEGIN
                INSERT INTO DIRECCIONES
                  (DI_SOLICITUD,
                   DI_TPO_DRCCION,
                   DI_DIRECCION,
                   DI_DIVPOL_CODIGO,       
                   DI_USRIO,
                   DI_FCHA_MDFCCION,
                   DI_TLFNO,       
                   DI_EXTNSION,
                   DI_ESTRTO,
									 DI_AREA)
                VALUES
                  (:SNA_NMRO_ITEM,
                   'R',
                   :DRC.DIRECCION,
                   COD_CODAZZI,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE,NULL,NULL,null,null);
                IF SQL%NOTFOUND THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo','E',TRUE);
                END IF;
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
              END;
              PRINCIPAL := 'S';
            ELSIF TPO_NIT = 'I' AND PRINCIPAL = 'N' THEN
              BEGIN
                SELECT PAR_RFRNCIA
                  INTO COD_CODAZZI
                  FROM PRMTROS
                 WHERE PAR_MDLO = '6' AND PAR_CDGO = '3' AND
                       PAR_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                       PAR_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAñIA;
              EXCEPTION
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
                
              END;
              BEGIN
                INSERT INTO DIRECCIONES
                VALUES
                  (:SNA_NMRO_ITEM,
                   'R',
                   :DRC.DIRECCION,
                   COD_CODAZZI,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE,NULL,NULL,null,null);
                IF SQL%NOTFOUND THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo','E',TRUE);
                END IF;
              EXCEPTION
                WHEN DUP_VAL_ON_INDEX THEN
                  NULL;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('No insertó la dirección de riesgo ' ||sqlerrm,'E',TRUE);
              END;
              PRINCIPAL := 'S';
            END IF;
            INSERT INTO DDAS_ARRNDTRIOS
            VALUES
              (:SNA_NMRO_ITEM,
               :SNA_FCHA_SNSTRO,
               TPO_NIT,
               TPO_IDEN,
               NMRO_IDEN,
               :SNA_NMRO_PLZA,
               :SNA_CLSE_PLZA,
               :SNA_RAM_CDGO);
            INSERTO := 1;
            IF SQL%NOTFOUND THEN
              MOSTRAR_MENSAJE('error asociando los arrendatarios === a la deuda','E',TRUE);
            END IF;
          EXCEPTION
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('error asociando los arrendatarios +++ a la deuda' ||SQLERRM,'E',TRUE);
          END;
        END IF;
      END LOOP;
      CLOSE ARRENDATARIOS;
    END IF;
  END IF;
  -- VERIFICA SI ENCONTRO DATOS PARA PODER POBLAR LA TABLA DDAS_ARRNDTRIOS
  -- DE LO CONTRARIO NO DEJA GRABAR EL SINIESTRO.
  IF INSERTO = 0 THEN
    OPEN C_ARRNDTRIOS;
    LOOP
      FETCH C_ARRNDTRIOS
        INTO NMRO_IDEN, TPO_IDEN, TPO_NIT;
      IF C_ARRNDTRIOS%NOTFOUND THEN
        EXIT;
      END IF;
      BEGIN
        INSERT INTO DDAS_ARRNDTRIOS
        VALUES
          (:SNA_NMRO_ITEM,
           :SNA_FCHA_SNSTRO,
           TPO_NIT,
           TPO_IDEN,
           NMRO_IDEN,
           :SNA_NMRO_PLZA,
           :SNA_CLSE_PLZA,
           :SNA_RAM_CDGO);
        INSERTO := 1;
        IF SQL%NOTFOUND THEN
          MOSTRAR_MENSAJE('Error insertanto los arrendatarios a la deuda','E',TRUE);
        END IF;
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error1. Insertando los arrendatarios a la deuda' ||SQLERRM,'E',TRUE);
      END;
    END LOOP;
    CLOSE C_ARRNDTRIOS;
  END IF;
  BEGIN
    SELECT COUNT(8)
      INTO NUMERO
      FROM DDAS_ARRNDTRIOS
     WHERE DAR_NMRO_SLCTUD = :SNA_NMRO_ITEM AND
           DAR_FCHA_MRA = :SNA_FCHA_SNSTRO;
    IF NVL(NUMERO, 0) = 0 THEN
      MOSTRAR_MENSAJE('No insertó registros en la tabla deudas de arrendatarios. Verificar Cargue.','E',TRUE);
    END IF;
  EXCEPTION
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error consultando en la tabla deudas de arrendatarios. ' ||sqlerrm,'E',TRUE);
  END;
END;
