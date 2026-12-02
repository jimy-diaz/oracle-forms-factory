-- fuente: ORGSNVDDES_CLEAN.fmt L4814-L5521 | CAMBIO_INMUEBLE
PROCEDURE CAMBIO_INMUEBLE IS

  RECHAZO       VARCHAR2(3);
  MENSAJE       VARCHAR2(2000) := NULL;
  CERTIFICADO   NUMBER(10);
  N             NUMBER;
  ENTRO         NUMBER;
  ASEGURADO     NUMBER;
  TIPO          VARCHAR2(2);
  FECHA         VARCHAR2(30);
  JURIDICO      NUMBER(1);
  CORREGIR_LQ   NUMBER(1) := 0;
  PORCENTAJE    NUMBER(18, 2);
  FECHA_NOVEDAD DATE;
  DIA           VARCHAR2(2);
  MES           VARCHAR2(2);
  AÑO           VARCHAR2(4);
  CONCEPTO      VARCHAR2(4);
  DESCRIPCION   VARCHAR2(1000);
  VALOR         NUMBER(18, 2);
  FECHA_PERIODO DATE;
  AMPARO        VARCHAR2(2);
  MENSAJE_INF			 VARCHAR2(500);
  V_ASEGURADO	  NUMBER:=0;
  TARIFACION	  AMPROS_PRDCTO.APR_TRFCION_EXTRNA%TYPE;
  V_VALOR				NUMBER;
  V_AMPARO_HOGAR	AMPROS_PRDCTO.APR_CDGO_AMPRO%TYPE;

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO,APR_TRFCION_EXTRNA
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO 
       AND APR_TPO_AMPRO = 'A'
       AND NVL(APR_TRFCION_EXTRNA,'N') = 'N';
     --SPPC. 04/10/2012. DEBE RETIRAR LOS QUE TENGA EL RIESGO. SE PODRÍAN QUEDAR ASEGURADOS AMPAROS QUE SE LES CAMBIO 
     -- EL ESTADO Y ESTAN ASEGURADOS.
       --AND APR_ESTDO_AMPRO = 'V';

  CURSOR VALORES(AMPARO varchar2) IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
     WHERE RVL_CDGO_AMPRO = AMPARO AND
           RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_NMRO_ITEM = :SOLICITUD AND
           RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_CNCPTO_VLOR = VPR_CDGO
     ORDER BY RVL_CNCPTO_VLOR;

  CURSOR VALORES_ANTERIORES(AMPARO VARCHAR2) IS
    SELECT RAV_CNCPTO_VLOR, RAV_VLOR
      FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
     WHERE RAV_CDGO_AMPRO = AMPARO AND
           RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_NMRO_ITEM = :SOLICITUD AND
           RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RAV_CNCPTO_VLOR = VPR_CDGO AND
           RAV_FCHA_MDFCCION =
           (SELECT MAX(RAV_FCHA_MDFCCION)
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RAV_NMRO_ITEM = :SOLICITUD AND
                   RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RAV_CDGO_AMPRO = AMPARO);

BEGIN


  
  
  IF :AMP.APR_CDGO_AMPRO != '01' THEN
    MOSTRAR_MENSAJE('El Cambio de Inmueble sólo puede realizarse para el Amparo Básico.','E',TRUE);
  ELSE
  	
    -- verifica si el riesgo tiene anexo de hogar para ver si la nueva ciudad tiene asistencia. 07/12/2012 SPPC
    BEGIN
      SELECT R.RVA_VLOR_ASGRDO_TTAL, A.APR_CDGO_AMPRO
        INTO V_VALOR, V_AMPARO_HOGAR
        FROM RSGOS_VGNTES_AMPRO R, AMPROS_PRDCTO A
       WHERE R.RVA_NMRO_ITEM = :SOLICITUD
         AND R.RVA_CDGO_AMPRO = A.APR_CDGO_AMPRO
         AND A.APR_TRFCION_EXTRNA = 'S';
       
        BEGIN
          PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                              :GLOBAL.NOVEDAD_INGRESO,
                              :SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              V_AMPARO_HOGAR,
                              :FECHA_NVDAD,
                              CERTIFICADO,
                              '26',
                              V_VALOR,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              'A',
                              RECHAZO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_MODULO,
                              :PARAMETER.P_CODIGO_USUARIO,
                              MENSAJE_INF,
                              V_ASEGURADO,
                              'N',
                             :SES_DSTNO_INMBLE,
                             :DRC.DIV_PLTCA_INMBLE,'S',null,null);
       -- SEGUN OPTIMIACION SIEMPRE DEBE RETIRAR EL ANEXO DE HOGAR  PARA CAMBIO DE INMUEBLE  GGM 26/08/2016                          
       -- IF RECHAZO IN ( 70,71,69,73) THEN                     
       -- DEBE RETIRAR ANEXO DE HOGAR PORQUE EL NUEVO INMUEBLE NO CUMPLE CON LAS CONDICIONES.
       --	MOSTRAR_MENSAJE('Se debe retirar el anexo de hogar porque el nuevo inmueble no cumple con las condiciones.','I',FALSE);
          OPEN VALORES(V_AMPARO_HOGAR);
          ENTRO := 0;
          LOOP
            FETCH VALORES
              INTO CONCEPTO, VALOR;
            IF VALORES%NOTFOUND THEN
              EXIT;
            ELSE
                    PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :FECHA_NVDAD,
                              V_AMPARO_HOGAR,
                              CONCEPTO,
                              VALOR,
                              CERTIFICADO,
                              0,
                              :GLOBAL.NOVEDAD_RETIRO,
                              ENTRO,
                              :PARAMETER.P_CODIGO_MODULO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_USUARIO,
                              'NO',
                              'SI',
                              :GLOBAL.PERIODO,
                              NULL,
                              NULL,
                              'N');
                    IF MENSAJE LIKE '%restringido%' THEN
                   	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                    ELSE
                              
                     IF MENSAJE IS NOT NULL THEN
                     	 MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                     END IF;
                    END IF; 
                    --MOSTRAR_MENSAJE('despu DE nov 22','E',FALSE);
                    IF ENTRO = 0 THEN
                      insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                         to_char(sysdate),
                                         V_AMPARO_HOGAR,
                                         :PARAMETER.P_CODIGO_RAMO,
                                         TO_CHAR(:SOLICITUD),
                                         TO_CHAR(:SES.SES_NMRO_PLZA),
                                         :GLOBAL.NOVEDAD_INGRESO,
                                         NULL,
                                         NULL,
                                         NULL,
                                         NULL,
                                         'RIVN_VLOR_DFRNCIA',
                                         TO_CHAR(:RVL_VLOR),
                                         TO_CHAR(:NUEVO_VALOR),
                                         :PARAMETER.P_CODIGO_MODULO,
                                         :PARAMETER.P_CODIGO_USUARIO,
                                         SYSDATE,
                                         'Pasa el límite permitido',
                                         MENSAJE);
                         IF MENSAJE IS NOT NULL THEN
                        	 MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                         END IF;
                                         
                          END IF;
            END IF;
          END LOOP;
          CLOSE VALORES;


        --END IF;
      EXCEPTION
       	WHEN OTHERS THEN
    	     MOSTRAR_MENSAJE('Error consultando validaciones para el anexo de hogar. '||sqlerrm,'E',TRUE);
      END;  	
                             
    EXCEPTION
  	  WHEN NO_DATA_FOUND THEN
  	     NULL;
     	WHEN OTHERS THEN
  	     MOSTRAR_MENSAJE('Error consultando anexo de hogar '||sqlerrm,'E',TRUE);
    END;  	
  	--MOSTRAR_MENSAJE('SALE DE VALIDAR HOGAR','E',FALSE);
  	
    IF :NUEVO_VALOR = 0 THEN
      MOSTRAR_MENSAJE('El Valor Asegurado no puede ser cero.', 'E', TRUE);
    ELSE
      ASEGURADO := 0;
      ENTRO     := 0;
      GO_BLOCK('RAV');
      GO_RECORD('1');
      SYNCHRONIZE;
      LOOP
        IF ENTRO = 0 THEN
          --MOSTRAR_MENSAJE('ANTES DE VAL MANUAL','E',FALSE);
          PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                        :GLOBAL.NOVEDAD_CAMBIO,
                        :SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :AMP.APR_CDGO_AMPRO,
                        :FECHA_NVDAD,
                        CERTIFICADO,
                        :RVL_CNCPTO_VLOR,
                        :NUEVO_VALOR,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :AMP.APR_TPO_AMPRO,
                        RECHAZO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_MODULO,
                        :PARAMETER.P_CODIGO_USUARIO,
                        MENSAJE_INF,
                        V_ASEGURADO,
                        'N',
                        :SES_DSTNO_INMBLE,
                        :DIV_PLTCA,'S',null,null);
          --MOSTRAR_MENSAJE('DESPUES DE VAL MANUAL','E',FALSE);
        END IF;
        ASEGURADO := ASEGURADO + :NUEVO_VALOR - :RVL_VLOR;
        IF RECHAZO IS NOT NULL THEN
          BEGIN
            SELECT RCN_DSCRPCION
              INTO DESCRIPCION
              FROM RCHZOS_NVDDES
             WHERE RCN_CDGO = RECHAZO AND
                   RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
          END;
          MOSTRAR_MENSAJE('No se puede realizar el cambio de inmueble. ' ||DESCRIPCION,'E',FALSE);
          --MENSAJE := 'NO';
          SET_ALERT_PROPERTY('MSG_PREGUNTA',
                             ALERT_MESSAGE_TEXT,
                             'Desea Rechazar la novedad ? ');
          N := SHOW_ALERT('MSG_PREGUNTA');
          IF N = ALERT_BUTTON1 THEN
            MENSAJE := NULL;
            BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                               :PARAMETER.P_CODIGO_CLASE,
                               :PARAMETER.P_CODIGO_RAMO,
                               CERTIFICADO);
            IF CERTIFICADO IS NULL THEN
              MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
              MENSAJE := 'ERROR';
              EXIT;
            END IF;
            INSERTA_RECHAZO(CERTIFICADO,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            RECHAZO,
                            0,
                            '0',
                            :SOLICITUD,
                            :PARAMETER.P_CODIGO_USUARIO,
                            MENSAJE);
            IF MENSAJE IS NOT NULL THEN
              MENSAJE := 'ERROR';
              MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
              EXIT;
            ELSE
              MENSAJE := 'RECHAZO';
            END IF;
            EXIT;
          ELSE
            IF :RVL_VLOR != :NUEVO_VALOR THEN
              MENSAJE := NULL;
              --MOSTRAR_MENSAJE('ANTES DE noved','E',FALSE);
               PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                        :SES.SES_NMRO_PLZA,
                        :PARAMETER.P_CODIGO_CLASE,
                        :PARAMETER.P_CODIGO_RAMO,
                        :PARAMETER.P_CODIGO_SUCURSAL,
                        :PARAMETER.P_CODIGO_COMPAÑIA,
                        :FECHA_NVDAD,
                        :AMP.APR_CDGO_AMPRO,
                        :RVL_CNCPTO_VLOR,
                        :RVL_VLOR,
                        CERTIFICADO,
                        :NUEVO_VALOR,
                        :GLOBAL.NOVEDAD_AUMENTO,
                        ENTRO,
                        :PARAMETER.P_CODIGO_MODULO,
                        MENSAJE,
                        :PARAMETER.P_CODIGO_USUARIO,
                        'NO',
                        'SI',
                        :GLOBAL.PERIODO,
                        NULL,
                        NULL,
                        'N');
              IF MENSAJE LIKE '%restringido%' THEN
              	 MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
              END IF;
                        
              --MOSTRAR_MENSAJE('desp de nov','E',FALSE);
              IF ENTRO = 0 THEN
                insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                   to_char(sysdate),
                                   :AMP.APR_CDGO_AMPRO,
                                   :PARAMETER.P_CODIGO_RAMO,
                                   TO_CHAR(:SOLICITUD),
                                   TO_CHAR(:SES.SES_NMRO_PLZA),
                                   :GLOBAL.NOVEDAD_AUMENTO,
                                   NULL,
                                   NULL,
                                   NULL,
                                   NULL,
                                   'RIVN_VLOR_DFRNCIA',
                                   TO_CHAR(:RVL_VLOR),
                                   TO_CHAR(:NUEVO_VALOR),
                                   :PARAMETER.P_CODIGO_MODULO,
                                   :PARAMETER.P_CODIGO_USUARIO,
                                   SYSDATE,
                                   'Pasa el límite permitido',
                                   MENSAJE);
              END IF;
              ENTRO   := 1;
              RECHAZO := NULL;
            END IF;
          END IF;
        ELSE
          IF :RVL_VLOR != :NUEVO_VALOR THEN
            Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                                :PARAMETER.P_CODIGO_RAMO,
                                                :AMP.APR_CDGO_AMPRO);
            IF juridico = 1 then
              IF :RVL_CNCPTO_VLOR = '01' THEN
                IF :NUEVO_VALOR > :RVL_VLOR THEN
                  MOSTRAR_MENSAJE('La solicitud está siniestrada. El canon no puede ser mayor al actual.','E',TRUE);
                  RETURN;
                ELSE
                  PR_CORREGIR_LIQUIDACION(:SOLICITUD,
                                          :PARAMETER.P_CODIGO_RAMO,
                                          :SES.SES_NMRO_PLZA,
                                          :PARAMETER.P_CODIGO_CLASE,
                                          :AMP.APR_CDGO_AMPRO,
                                          :RVL_CNCPTO_VLOR,
                                          :NUEVO_VALOR,
                                          :FECHA_NVDAD,
                                          :PARAMETER.P_CODIGO_USUARIO,
                                          MENSAJE);
                  IF MENSAJE IS NOT NULL THEN
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;
                  END IF;
                END IF;
              END IF;
            ELSE
              IF :RVL_CNCPTO_VLOR = '01' THEN
                PORCENTAJE := :RVL_VLOR + (:RVL_VLOR * 40 / 100);
                IF :NUEVO_VALOR > PORCENTAJE THEN
                  SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                     ALERT_MESSAGE_TEXT,
                                     'El canon puede aumentar sólo un 40% más del actual. Para realizar este aumento la solicitud necesita Reestudio. Desea continuar? ');
                  N := SHOW_ALERT('MSG_PREGUNTA');
                  IF N = ALERT_BUTTON1 THEN
                    insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                       to_char(sysdate),
                                       :AMP.APR_CDGO_AMPRO,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       TO_CHAR(:SOLICITUD),
                                       TO_CHAR(:SES.SES_NMRO_PLZA),
                                       :GLOBAL.NOVEDAD_CAMBIO,
                                       NULL,
                                       NULL,
                                       NULL,
                                       NULL,
                                       'RIVN_VLOR_DFRNCIA',
                                       TO_CHAR(:RVL_VLOR),
                                       TO_CHAR(:NUEVO_VALOR),
                                       :PARAMETER.P_CODIGO_MODULO,
                                       :PARAMETER.P_CODIGO_USUARIO,
                                       SYSDATE,
                                       'Pasa el porcentaje permitido',
                                       MENSAJE);
                  ELSE
                    RETURN;
                  END IF;
                END IF;
              END IF;
            END IF;
            --MOSTRAR_MENSAJE('ANTES DE nov 11','E',FALSE);
             PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                      :SES.SES_NMRO_PLZA,
                      :PARAMETER.P_CODIGO_CLASE,
                      :PARAMETER.P_CODIGO_RAMO,
                      :PARAMETER.P_CODIGO_SUCURSAL,
                      :PARAMETER.P_CODIGO_COMPAÑIA,
                      :FECHA_NVDAD,
                      :AMP.APR_CDGO_AMPRO,
                      :RVL_CNCPTO_VLOR,
                      :RVL_VLOR,
                      CERTIFICADO,
                      :NUEVO_VALOR,
                      :GLOBAL.NOVEDAD_AUMENTO,
                      ENTRO,
                      :PARAMETER.P_CODIGO_MODULO,
                      MENSAJE,
                      :PARAMETER.P_CODIGO_USUARIO,
                      'NO',
                      'SI',
                      :GLOBAL.PERIODO,
                      NULL,
                      NULL,
                      'N');
            --MOSTRAR_MENSAJE('despues DE nov 11','E',FALSE);
            IF MENSAJE IS NOT NULL THEN
              MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
              EXIT;
            END IF;
          END IF;
        END IF;
        IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
          EXIT;
        ELSE
          ENTRO   := 1;
          RECHAZO := NULL;
          NEXT_RECORD;
        END IF;
      END LOOP;
    
   -- MOSTRAR_MENSAJE('RETIRA LOS ADICIONALES','E',FALSE);
      /*RETIRA LOS ADICIONALES*/
      :GLOBAL.SOLICITUD := :SOLICITUD;
      fecha_periodo     := TRAER_FECHA(:SES_NMRO_PLZA,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       :PARAMETER.P_CODIGO_CLASE,
                                       MENSAJE);
      :GLOBAL.PERIODO   := to_char(fecha_periodo, 'MMYYYY');
      OPEN AMPAROS;
      LOOP
        FETCH AMPAROS
          INTO AMPARO,TARIFACION;
        IF AMPAROS%NOTFOUND THEN
          EXIT;
        ELSE
          OPEN VALORES(AMPARO);
          ENTRO := 0;
          LOOP
            FETCH VALORES
              INTO CONCEPTO, VALOR;
            IF VALORES%NOTFOUND THEN
              EXIT;
            ELSE
              IF ENTRO = 0 THEN
               -- MOSTRAR_MENSAJE('ANTES DE VAL MANUAL 11','E',FALSE);
                PKG_OPERACION.PRC_VALIDA_MANUAL('N',
                              :GLOBAL.NOVEDAD_RETIRO,
                              :SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              AMPARO,
                              :FECHA_NVDAD,
                              CERTIFICADO,
                              CONCEPTO,
                              VALOR,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :AMP.APR_TPO_AMPRO,
                              RECHAZO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_MODULO,
                              :PARAMETER.P_CODIGO_USUARIO,
                              MENSAJE_INF,
                              V_ASEGURADO,
                              'N',
                             :SES_DSTNO_INMBLE,
                             :DRC.DIV_PLTCA_INMBLE,'S',null,null);
                --MOSTRAR_MENSAJE('desp DE VAL MANUAL 11','E',FALSE);
              END IF;
              -- SE INCLUYE ESTA VALIDACION PARA EL MANEJO DE HOGAR.
              -- EL ANEXO DE HOGAR NO SE DEBE RETIRAR SI HAY CAMBIO DE INMUEBLE.
              -- SI LA POLIZA NO TIENE CONVENIO DE ASISTENCIA, LA CIUDAD DE LA DIRECCION NO TIENE 
              -- SE RETIRA EL AMPARO DE HOGAR. SPPC. 03/10/2012
              /*IF RECHAZO IS NOT NULL AND TARIFACION = 'S' THEN
              	EXIT;
              END IF;*/
              IF RECHAZO IS NOT NULL THEN
                BEGIN
                  SELECT RCN_TPO_CDGO, RCN_DSCRPCION
                    INTO TIPO, DESCRIPCION
                    FROM RCHZOS_NVDDES
                   WHERE RCN_CDGO = RECHAZO AND
                         RCN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
                EXCEPTION
                  WHEN NO_DATA_FOUND THEN
                    MOSTRAR_MENSAJE('El código arrojado como error no existe. Consulte al administrador del sistema.','E',TRUE);
                END;
                IF TIPO = 'E' THEN
                  MOSTRAR_MENSAJE('No se puede realizar el retiro al seguro. ' ||DESCRIPCION,'E',FALSE);
                  MENSAJE := 'ERROR';
                ELSE
                  SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                     ALERT_MESSAGE_TEXT,
                                     'No se puede realizar el retiro al seguro. ' ||
                                     DESCRIPCION || ' Desea Continuar ?');
                  N := SHOW_ALERT('MSG_PREGUNTA');
                  IF N = ALERT_BUTTON2 THEN
                    MENSAJE := 'NO DESEA CONTINUAR';
                    EXIT;
                  END IF;
                END IF;
                MENSAJE := 'NO';
                SET_ALERT_PROPERTY('MSG_PREGUNTA',
                                   ALERT_MESSAGE_TEXT,
                                   'Desea Rechazar la novedad ? ');
                N := SHOW_ALERT('MSG_PREGUNTA');
                IF N = ALERT_BUTTON1 THEN
                  MENSAJE := NULL;
                  BUSCAR_CERTIFICADO(:SES.SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     :PARAMETER.P_CODIGO_RAMO,
                                     CERTIFICADO);
                  IF CERTIFICADO IS NULL THEN
                    MOSTRAR_MENSAJE('Error: No se pudo encontrar el certificado respectivo de la póliza. Consulte al administrador del sistema.','E',TRUE);
                    MENSAJE := 'ERROR';
                    EXIT;
                  END IF;
                  INSERTA_RECHAZO(CERTIFICADO,
                                  :SES.SES_NMRO_PLZA,
                                  :PARAMETER.P_CODIGO_CLASE,
                                  :PARAMETER.P_CODIGO_RAMO,
                                  RECHAZO,
                                  0,
                                  '0',
                                  :SOLICITUD,
                                  :PARAMETER.P_CODIGO_USUARIO,
                                  MENSAJE);
                  IF MENSAJE IS NOT NULL THEN
                    MENSAJE := 'ERROR';
                    MOSTRAR_MENSAJE('Error: No se pudo registrar el rechazo de la Novedad. Consulte al Administrador del Sistema.','E',TRUE);
                    EXIT;
                  ELSE
                    MENSAJE := 'RECHAZO';
                  END IF;
                  EXIT;
                ELSE
                  IF TIPO != 'E' THEN
                    MENSAJE := NULL;
                   -- MOSTRAR_MENSAJE('ANTES DE nov 22','E',FALSE);
                    PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                              :SES.SES_NMRO_PLZA,
                              :PARAMETER.P_CODIGO_CLASE,
                              :PARAMETER.P_CODIGO_RAMO,
                              :PARAMETER.P_CODIGO_SUCURSAL,
                              :PARAMETER.P_CODIGO_COMPAÑIA,
                              :FECHA_NVDAD,
                              AMPARO,
                              CONCEPTO,
                              VALOR,
                              CERTIFICADO,
                              0,
                              :GLOBAL.NOVEDAD_RETIRO,
                              ENTRO,
                              :PARAMETER.P_CODIGO_MODULO,
                              MENSAJE,
                              :PARAMETER.P_CODIGO_USUARIO,
                              'NO',
                              'SI',
                              :GLOBAL.PERIODO,
                              NULL,
                              NULL,
                              'N');
                   -- MOSTRAR_MENSAJE('despu DE nov 22','E',FALSE);
                    IF ENTRO = 0 THEN
                      insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                         to_char(sysdate),
                                         :AMP.APR_CDGO_AMPRO,
                                         :PARAMETER.P_CODIGO_RAMO,
                                         TO_CHAR(:SOLICITUD),
                                         TO_CHAR(:SES.SES_NMRO_PLZA),
                                         :GLOBAL.NOVEDAD_INGRESO,
                                         NULL,
                                         NULL,
                                         NULL,
                                         NULL,
                                         'RIVN_VLOR_DFRNCIA',
                                         TO_CHAR(:RVL_VLOR),
                                         TO_CHAR(:NUEVO_VALOR),
                                         :PARAMETER.P_CODIGO_MODULO,
                                         :PARAMETER.P_CODIGO_USUARIO,
                                         SYSDATE,
                                         'Pasa el límite permitido',
                                         MENSAJE);
                    END IF;
                    ENTRO   := 1;
                    RECHAZO := NULL;
                  ELSE
                    EXIT;
                  END IF;
                END IF;
              ELSE
                BEGIN
                  --MOSTRAR_MENSAJE('ANTES DE noved 33','E',FALSE);
                  PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            :FECHA_NVDAD,
                            AMPARO,
                            CONCEPTO,
                            VALOR,
                            CERTIFICADO,
                            0,
                            :GLOBAL.NOVEDAD_RETIRO,
                            ENTRO,
                            :PARAMETER.P_CODIGO_MODULO,
                            MENSAJE,
                            :PARAMETER.P_CODIGO_USUARIO,
                            'NO',
                            'SI',
                            :GLOBAL.PERIODO,
                            NULL,
                            NULL,
                            'N');
                  --MOSTRAR_MENSAJE('desp DE nov 33','E',FALSE);
                EXCEPTION
                  WHEN OTHERS THEN
                    MOSTRAR_MENSAJE(MENSAJE || SQLERRM, 'E', FALSE);
                END;
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
              END IF;
            END IF;
          END LOOP;
          CLOSE VALORES;
        END IF;
      END LOOP;
      CLOSE AMPAROS;
    --MOSTRAR_MENSAJE('SALE DE RETIRAR ADICIONALES ','E',FALSE);
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
      ELSE
        GO_BLOCK('AMP');
        GO_RECORD('1');
        FECHA_NOVEDAD := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE));
        /*FECHA_NOVEDAD := TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD')||'/'
               ||TO_CHAR(:FECHA_NVDAD,'MM')||'/'
               ||TO_CHAR(:FECHA_NVDAD,'YYYY')
        ||' 11:01:10','DD/MM/YYYY HH:MI:SS');*/
        INMUEBLE(:SOLICITUD,
                  FECHA_NOVEDAD,
                 :DRC.DIV_PLTCA_INMBLE,
                 :DRC.DIRECCION,
                 :DRC.TELEFONO,
                 :DRC.ESTRATO_INMBLE,
                  MENSAJE,
                 :PARAMETER.P_CODIGO_USUARIO,
                 :AMP.APR_CDGO_AMPRO,
                 :PARAMETER.P_CODIGO_RAMO,
                 :SES.SES_NMRO_PLZA,
                 :PARAMETER.P_CODIGO_CLASE,
                 :GLOBAL.NOVEDAD_CAMBIO,
                  ASEGURADO,
                 :DRC.DI_AREA);
        IF MENSAJE IS NULL THEN 
           BEGIN
        	   PRC_GRABA_NOVEDAD(:GLOBAL.NOVEDAD_CAMBIO);
             COMMIT;
           EXCEPTION
        	   WHEN OTHERS THEN
        	     MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
           END;
        ELSE
          MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
        END IF;
      END IF;
      IF MENSAJE IS NULL THEN
        MOSTRAR_MENSAJE('Cambio de Inmueble Realizado.', 'I', FALSE);
        HIDE_WINDOW('PAGE_2');
        GO_BLOCK('SLC');
      END IF;
    END IF;
  END IF;
  GO_BLOCK('SLC');
  :SOLICITUD := :GLOBAL.SOLICITUD;
  DO_KEY('NEXT_ITEM');
  :GLOBAL.SOLICITUD := NULL;
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
  :global.direccion := null;
END;
