-- fuente: ORGSNVDDES_CLEAN.fmt L11586-L11929 | RETIRO_SEGURO_CUOTA
PROCEDURE RETIRO_SEGURO_CUOTA IS

  RECHAZO     VARCHAR2(3);
  RECHAZO2    VARCHAR2(3);
  DESCRIPCION VARCHAR2(1000);
  MENSAJE     VARCHAR2(2000) := NULL;
  FECHA       DATE;
  CERTIFICADO NUMBER(10);
  N           NUMBER := 0;
  ENTRO       NUMBER;
  PRIMERA     NUMBER;
  TIPO        VARCHAR2(1);
  AMPARO      VARCHAR2(2);
  AMPARO_ANT  VARCHAR2(2);
  CONCEPTO    VARCHAR2(4);
  VALOR       NUMBER(18, 2);
  JURIDICO    NUMBER(2);
  MENSAJE_INF			 VARCHAR2(500);
  V_ASEGURADO	NUMBER:=0;

  CURSOR AMPAROS IS
    SELECT APR_CDGO_AMPRO
      FROM AMPROS_PRDCTO
     WHERE APR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;

  CURSOR VALORES(AMPARO VARCHAR2) IS
    SELECT RVL_CNCPTO_VLOR, RVL_VLOR
      FROM RSGOS_VGNTES_AVLOR
     WHERE RVL_CDGO_AMPRO = AMPARO AND RVL_NMRO_ITEM = :SOLICITUD AND
           RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
           RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
           RVL_CNCPTO_VLOR IN ('02')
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
           trunc(RAV_FCHA_MDFCCION) =
           (SELECT trunc(MAX(RAV_FCHA_MDFCCION))
              FROM RSGOS_RCBOS_AVLOR
             WHERE RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RAV_NMRO_ITEM = :SOLICITUD AND
                   RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND RAV_CDGO_AMPRO = AMPARO);

BEGIN
  Juridico := NOVEDAD_JURIDICO_AMPARO(:SOLICITUD,
                                      :PARAMETER.P_CODIGO_RAMO,
                                      AMPARO);
  If Juridico = 1 Then
    mostrar_mensaje('La solicitud se encuentra siniestrada.', 'e', false);
  End if;

  :GLOBAL.SOLICITUD := :SOLICITUD;
  IF :AMP.APR_CDGO_AMPRO = '01' THEN
    OPEN AMPAROS;
    LOOP
      FETCH AMPAROS
        INTO AMPARO;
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
                            :DIV_PLTCA,'S',null,null);
            END IF;
            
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
                                   'No se puede realizar el retiro al seguro. ' ||DESCRIPCION || ' Desea Continuar ?');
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
                  FECHA   := TRUNC(:FECHA_NVDAD) +
                             (SYSDATE - TRUNC(SYSDATE));
                  --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS');
                  
                  :GLOBAL.NOVEDAD_RETIRO := '04'; --MABO
                  
                  PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                            :SES.SES_NMRO_PLZA,
                            :PARAMETER.P_CODIGO_CLASE,
                            :PARAMETER.P_CODIGO_RAMO,
                            :PARAMETER.P_CODIGO_SUCURSAL,
                            :PARAMETER.P_CODIGO_COMPAÑIA,
                            FECHA,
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
                IF MENSAJE IS NOT NULL THEN
                  IF MENSAJE LIKE '%restringido%' THEN
              	   MOSTRAR_MENSAJE(MENSAJE,'I',FALSE);
                  ELSE
                    MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
                    EXIT;              	
                  END IF;
                END IF;
                            
                  IF ENTRO = 0 THEN
                    insertar_auditoria('RSGOS_VGNTES_NVDDES',
                                       to_char(sysdate),
                                       :AMP.APR_CDGO_AMPRO,
                                       :PARAMETER.P_CODIGO_RAMO,
                                       TO_CHAR(:SOLICITUD),
                                       TO_CHAR(:SES.SES_NMRO_PLZA),
                                       :GLOBAL.NOVEDAD_RETIRO,
                                       NULL,
                                       NULL,
                                       NULL,
                                       NULL,
                                       'RIVN_VLOR_DFRNCIA',
                                       TO_CHAR(VALOR),
                                       TO_CHAR(0),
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
                FECHA := TRUNC(:FECHA_NVDAD) + (SYSDATE - TRUNC(SYSDATE)); -- MABO NOVEDADES
                --FECHA:= TO_DATE(TO_CHAR(:FECHA_NVDAD,'DD/MM/YYYY')||' 09:08:06','DD/MM/YYYY HH:MI:SS'); -- MABO NOVEDADES
                --MOSTRAR_MENSAJE('novedad_retiro :' || :CONTROL.NOVEDADES,'E',FALSE); --MABO NOVEDADES
                :GLOBAL.NOVEDAD_RETIRO := '04'; --MABO 
                PKG_OPERACION.PRC_NOVEDADES(:SOLICITUD,
                          :SES.SES_NMRO_PLZA,
                          :PARAMETER.P_CODIGO_CLASE,
                          :PARAMETER.P_CODIGO_RAMO,
                          :PARAMETER.P_CODIGO_SUCURSAL,
                          :PARAMETER.P_CODIGO_COMPAÑIA,
                          FECHA,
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

              -- MANTIS 76421 GGM 20/08/2019 
                DELETE NVDDES_CTA
                 WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND NVC_NMRO_ITEM = :SOLICITUD
                   AND NVC_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND NVC_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND NVC_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND NVC_TPO_NVDAD  = '01'
                   AND NVC_FCHA_NVDAD = :FECHA_NVDAD;
                   
              BEGIN
                INSERT INTO NVDDES_CTA
                  (NVC_CDGO_AMPRO,
                   NVC_NMRO_ITEM,
                   NVC_NMRO_PLZA,
                   NVC_CLSE_PLZA,
                   NVC_RAM_CDGO,
                   NVC_TPO_NVDAD,
                   NVC_FCHA_NVDAD,
                   NVC_NMRO_CRTFCDO,
                   NVC_USRIO,
                   NVC_FCHA_ACTLZCION)
                VALUES
                  (:AMP.APR_CDGO_AMPRO,
                   :SOLICITUD,
                   :SES.SES_NMRO_PLZA,
                   :PARAMETER.P_CODIGO_CLASE,
                   :PARAMETER.P_CODIGO_RAMO,
                   :GLOBAL.NOVEDAD_RETIRO,
                   :FECHA_NVDAD,
                   CERTIFICADO,
                   :PARAMETER.P_CODIGO_USUARIO,
                   SYSDATE);
              EXCEPTION
            	  WHEN DUP_VAL_ON_INDEX THEN
            	    UPDATE NVDDES_CTA 
			          	   SET  NVC_FCHA_ACTLZCION = SYSDATE,
			          	        NVC_USRIO = :PARAMETER.P_CODIGO_USUARIO 
			          	  WHERE NVC_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
			                    NVC_NMRO_ITEM =:SOLICITUD AND
			                    NVC_NMRO_PLZA =:SES.SES_NMRO_PLZA AND
			                    NVC_CLSE_PLZA =:PARAMETER.P_CODIGO_CLASE AND
			                    NVC_RAM_CDGO =:PARAMETER.P_CODIGO_RAMO AND
			                    NVC_TPO_NVDAD =:GLOBAL.NOVEDAD_INGRESO AND
			                    NVC_FCHA_NVDAD =:FECHA_NVDAD AND
			                    NVC_NMRO_CRTFCDO =CERTIFICADO;
                WHEN OTHERS THEN
                  MOSTRAR_MENSAJE('Error guardando rastro del retiro de la cuota de administración. ' ||SQLERRM,'E',TRUE);
              END;
            END IF;
          END IF;
        END LOOP;
        CLOSE VALORES;
      END IF;
    END LOOP;
    CLOSE AMPAROS;
    IF MENSAJE IS NULL THEN
      BEGIN
        PRC_GRABA_NOVEDAD('15');
        COMMIT;
        MOSTRAR_MENSAJE('Retiro del Seguro Realizado.', 'I', FALSE);
      EXCEPTION
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
      END;
    END IF;
  END IF;
  GO_BLOCK('AMP');
  GO_RECORD('1');
  GO_BLOCK('SLC');
  DO_KEY('NEXT_ITEM');
  GO_BLOCK('SLC');
END;
