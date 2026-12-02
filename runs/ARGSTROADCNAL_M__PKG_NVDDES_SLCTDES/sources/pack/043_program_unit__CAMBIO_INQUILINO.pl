-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L7107-L7407 | CAMBIO_INQUILINO
PROCEDURE CAMBIO_INQUILINO IS

 MARCADOS   NUMBER:=0;
 TIPO       VARCHAR2(2);
 --TEL_R    DRCCIONES.DIR_CDGO%TYPE;
 DIR_R      DIRECCIONES.DI_SOLICITUD%TYPE;
 NMRO_INQ   SLCTDES_ESTDIOS.SES_NMRO%TYPE;
 CEDULA_INQ PRSNAS.PRS_NMRO_IDNTFCCION%TYPE;
 EXISTE     NUMBER;
 
 -- Variables para actualización en tablas AEW
 v_liquidacion      AEW_ESTUDIOS.NMRO_LIQUIDACION%TYPE;
 v_filas_insertadas NUMBER := 0;
 
 
BEGIN 
 GO_BLOCK('ARR');
 GO_RECORD('1');
 :GLOBAL.TERMINA_BIEN := 'S';
  LOOP 
    IF :ARR.ARR_ESTDO_CMBIO = 'A' THEN
      IF :ARR_NMRO_SLCTUD = :SES_NMRO THEN
        :GLOBAL.TERMINA_BIEN := 'N';
        MOSTRAR_MENSAJE('Error: Esta realizando el cambio de Inquilino por el mismo. ' || SQLERRM,'E',TRUE);
      END IF;
      MARCADOS := MARCADOS + 1;
      IF MARCADOS >= 2 THEN
        :GLOBAL.TERMINA_BIEN := 'N';
        MOSTRAR_MENSAJE('Sólo puede marcar un arrendatario por el cual va a hacer cambio del Inquilino principal. ' || SQLERRM,'E',FALSE);
        EXIT_FORM(NO_COMMIT, FULL_ROLLBACK);
      ELSE
        BEGIN
          SELECT ARR_TPO_ARRNDTRIO INTO TIPO
            FROM ARRNDTRIOS
           WHERE ARR_NMRO_SLCTUD = :SES_NMRO;
        EXCEPTION 
        	WHEN NO_DATA_FOUND THEN
             :GLOBAL.TERMINA_BIEN := 'N';
             MOSTRAR_MENSAJE('Error: No se pudo realizar el cambio de Inquilino Principal. Consulte al administrador del sistema. '  || SQLERRM,'E',TRUE);
        END;
        
        :ARR.ARR_ESTDO := 'V';
        /* CREA LA SOLICITUD QUE ES AHORA PRINCIPAL CON LOS MISMOS DATOS DE LA ANTERIOR PRINCIPAL Y LA BORRA*/
          BEGIN
            INSERT INTO SLCTDES_ESTDIOS
             (SES_NMRO,SES_NMRO_PLZA,SES_CLSE_PLZA,SES_RAM_CDGO,SES_FCHA_INGRSO,SES_TPO_SLCTUD,SES_DSTNO_INMBLE,SES_TPO_INMBLE,SES_CNON_ARRNDMNTO,SES_CTA_ADMNSTRCION,SES_CDGO_ANLSTA,     
              SES_VLR_ESTDIO,SES_NMRO_ESTDIOS_RLZDOS,SES_FCHA_LMTE_RSLTDO,SES_FCHA_ULTMO_RSLTDO,SES_USRIO,SES_FCHA_ACTLZCION,SES_CLFCACCION_GLBAL,SES_VLOR_DESCTO,SES_PGO_PGDO,SES_USRIO_DESC,      
              SES_VLOR_FCTRA,SES_DEUDA,SES_SUC_CDGO,SES_TPO_IDNTFCCION,SES_NMRO_IDNTFCCION,SES_LMTE_CBRTRA,SES_LMTE_INDMNZCON, SES_PUNTO_ATENCION,
              /* Req. 17094 */
              -- INICIO
              SES_UAR,SES_ESTRATEGIA)
              -- FIN 
               SELECT :ARR_NMRO_SLCTUD, SES_NMRO_PLZA, SES_CLSE_PLZA,SES_RAM_CDGO,
                      SES_FCHA_INGRSO,decode(ses_tpo_slctud, 'IN','IN','PR','PR','AJ','AJ',:TMP_TPO_SLCTUD),
                      SES_DSTNO_INMBLE,SES_TPO_INMBLE,SES_CNON_ARRNDMNTO,SES_CTA_ADMNSTRCION,
	                    SES_CDGO_ANLSTA,SES_VLR_ESTDIO,SES_NMRO_ESTDIOS_RLZDOS,SES_FCHA_LMTE_RSLTDO,
	                    SES_FCHA_ULTMO_RSLTDO,:PARAMETER.P_CODIGO_USUARIO,SYSDATE,SES_CLFCACCION_GLBAL,
                      SES_VLOR_DESCTO,SES_PGO_PGDO, SES_USRIO_DESC,SES_VLOR_FCTRA, 'CI',SES_SUC_CDGO,
                      SES_TPO_IDNTFCCION,SES_NMRO_IDNTFCCION,SES_LMTE_CBRTRA,SES_LMTE_INDMNZCON,SES_PUNTO_ATENCION,
                      /* Req. 17094 */
                      -- INICIO
                      SES_UAR,SES_ESTRATEGIA
                      -- FIN
                 FROM SLCTDES_ESTDIOS
                WHERE SES_NMRO = :SES_NMRO;
          EXCEPTION
            WHEN OTHERS THEN
              :GLOBAL.TERMINA_BIEN := 'N';
              MOSTRAR_MENSAJE('No pudo insertar la nueva solicitud. Consulte al administrador del sistema. ' || SQLERRM,'E',TRUE);
          END;

         -- ACTUALIZA LA SOLICITUD ASOCIADA AL PROMOTOR
         BEGIN
           UPDATE SLCTDES_PRMTOR
              SET SLP_SES_NMRO  = :ARR_NMRO_SLCTUD
            WHERE SLP_SES_NMRO  = :SES_NMRO;
         EXCEPTION
           WHEN NO_DATA_FOUND THEN
             NULL;
           WHEN OTHERS THEN
             MOSTRAR_MENSAJE('Error actualizando la solicitud asociada al promotor. ' || SQLERRM,'E',TRUE);
         END;
         
          -- ACTUALIZA LA SOLICITUD DEL NUEVO INQUILINO A LA LIQUIDACION DE HONORARIOS MANTIS # 24271 GGM. 12/03/2014
         BEGIN
           UPDATE LQD_HNRRIOS
              SET LQD_NMRO_SLCTUD  = :ARR_NMRO_SLCTUD
            WHERE LQD_NMRO_SLCTUD  = :SES_NMRO;
         EXCEPTION
           WHEN NO_DATA_FOUND THEN
             NULL;
           WHEN OTHERS THEN
             MOSTRAR_MENSAJE('Error actualizando la solicitud asociada al promotor. ' || SQLERRM,'E',TRUE);
         END;
        

        /*ACTUALIZAR LA DIRECCION PARA EL NUEVO INQUILINO */
        NMRO_INQ   := :ARR_NMRO_SLCTUD;
        CEDULA_INQ := :ARR_NMRO_IDNTFCCION;
       
       --mostrar_mensaje('por aca','i',false);
       
       IF :ARR_ESTDO_CMBIO = 'A' AND :TMP_TPO_SLCTUD = 'RI' THEN        	
          BEGIN
	          UPDATE DIRECCIONES  
	             SET DI_SOLICITUD = :ARR_NMRO_SLCTUD
	           WHERE DI_SOLICITUD = :SES_NMRO 
	             AND DI_TPO_DRCCION = 'E';

             IF SQL%NOTFOUND THEN
             --	mostrar_mensaje('mo actualizo','i',false);
             
                 
                 BEGIN
             	     INSERT INTO DIRECCIONES 
             	     SELECT :ARR_NMRO_SLCTUD,'E',DI_DIRECCION,DI_DIVPOL_CODIGO,DI_USRIO,DI_FCHA_MDFCCION,DI_TLFNO, DI_EXTNSION,DI_ESTRTO,DI_AREA
             	       FROM DIRECCIONES D
             	      WHERE D.DI_SOLICITUD = :SES_NMRO 
	                    AND DI_TPO_DRCCION = 'R';
	                    
	                    
	                      UPDATE DIRECCIONES  
	                         SET DI_SOLICITUD = :ARR_NMRO_SLCTUD
	                       WHERE DI_SOLICITUD = :SES_NMRO 
	                         AND DI_TPO_DRCCION = 'R';
	                         
	                         
                 EXCEPTION
     	            WHEN  dup_val_on_index THEN
                    NULL;
                  WHEN OTHERS THEN  
                    :GLOBAL.TERMINA_BIEN := 'N';               
                    MOSTRAR_MENSAJE('Error.  No pudo insertar el cambio de Inquilino Principal en direcciones. ' || SQLERRM,'E',TRUE);
                 END;
                 
             END IF;
          EXCEPTION
            WHEN  dup_val_on_index THEN
              NULL;
            WHEN OTHERS THEN
              :GLOBAL.TERMINA_BIEN := 'N';
              MOSTRAR_MENSAJE('Error2.  No pudo Realizar el cambio de Inquilino Principal en direcciones. ' || SQLERRM,'E',TRUE);
          END;
        END IF;
        /*REVISA SI ES DE POLIZA MENSUAL Y ACTUALIZA EN FCTRCION_SLCTDES */
       -- mostrar_mensaje('antes de facturacion solicitudes','i',false);
          SELECT COUNT(8)
            INTO EXISTE
            FROM FCTRCION_SLCTDES
           WHERE FCS_SLCTUD = :SES_NMRO;
           IF EXISTE > 0 THEN
 	            BEGIN
	             UPDATE FCTRCION_SLCTDES
	            --SET FCS_SLCTUD = :ARR_NMRO_SLCTUD   DAP.11/09/2006 ESTO ES UN ERROR SE DEBE CAMBIAR POR EL PRINCIPAL.
	             SET FCS_SLCTUD = :ARR.ARR_NMRO_SLCTUD
	             WHERE FCS_SLCTUD = :SES_NMRO;
               EXCEPTION
              WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error actualizando la solicitud en fctrcion_slctdes','E',TRUE);
             END;
           END IF;

        
        /*ACTUALIZA LA SOLICITUD QUE ERA DEL INQUILINO PRINCIPAL */

        UPDATE ARRNDTRIOS
           SET ARR_SES_NMRO = :ARR.ARR_NMRO_SLCTUD,
               ARR_USRIO    = :PARAMETER.P_CODIGO_USUARIO,
               ARR_FCHA_ACTLZCION = SYSDATE
         WHERE ARR_SES_NMRO = :SES_NMRO;
         
         :GLOBAL.ARRENDATARIO := :ARR.ARR_NMRO_SLCTUD;
         :ARR.ARR_SES_NMRO := :ARR_NMRO_SLCTUD;
        IF SQL%NOTFOUND THEN
          :GLOBAL.TERMINA_BIEN := 'N';
          MOSTRAR_MENSAJE('Error: No se pudo realizar el cambio de Inquilino Principal. Consulte al administrador del sistema. ' || SQLERRM,'E',TRUE);
        ELSE
        /* ACTUALIZA LOS TIPOS DE ARRENDATARIOS*/
               UPDATE ARRNDTRIOS
               SET ARR_TPO_ARRNDTRIO  = 'C',
                   ARR_USRIO          = :PARAMETER.P_CODIGO_USUARIO,
                   ARR_FCHA_ACTLZCION = SYSDATE
             WHERE ARR_NMRO_SLCTUD    = :SES_NMRO;
            IF SQL%NOTFOUND THEN
               :GLOBAL.TERMINA_BIEN := 'N';
               MOSTRAR_MENSAJE('Error: No pudo Realizar el cambio de Inquilino Principal. Consulte al administrador del sistema. ' || SQLERRM,'E',TRUE);
            END IF;
          :ARR_TPO_ARRNDTRIO := 'I';
          
        
        END IF;
        
        --mostrar_mensaje('va a actualizar notas crédito','i',false);
        
        -- SE INCLUYE PORQUE NO DEJABA CAMBIAR INQUILINO PRINCIPAL CUANDO LA SOLICITUD ANTERIOR TENIA NOTA CRÉDITO PARA LA SOLICITUD DEL INQUILINO ANTERIOR
        -- SPPC. 03/05/2024
        BEGIN
        	 UPDATE NOTAS_CREDITO_CREAR
        	    SET SOLICITUD = :ARR.ARR_NMRO_SLCTUD,
        	        DESCRIPCION_ESTADO ='SE CAMBIO SOLICITUD POR CAMBIO INQ. PPAL'
        	 WHERE SOLICITUD = :SES_NMRO;
         EXCEPTION
              WHEN OTHERS THEN
                   MOSTRAR_MENSAJE('Error actualizando la tabla de notas crédito de facturas ','E',TRUE);
        	 
        END;
         
        -- Logica de cambio de consecutivo de solicitud en AEW_ESTUDIOS y AEW_DEUDORES
         
        BEGIN
				    BEGIN
				        SELECT NMRO_LIQUIDACION INTO v_liquidacion 
				        FROM AEW_ESTUDIOS 
				        WHERE SOLICITUD = :SES_NMRO;
				    EXCEPTION
				        WHEN OTHERS THEN
				            NULL; 
				    END;
				
				    BEGIN
				        INSERT INTO AEW_ESTUDIOS 
				            (SOLICITUD,COD_INMOBILIARIA,TIPO,DESTINO,CIUDAD,DIRECCION,VLR_ADMIN,VLR_CANON,EST_SOLICITUD,SUBEST_SOLICITUD,FEC_DILIGENCIA,FEC_MODIFICA,PASO_AGENCIA,
				            VALOR_ESTUDIO,IVA_ESTUDIO,PASO_RECAUDO,FEC_RADICACION,USU_RADICA,CIUDAD_INMOBILIARIA,TIP_DOC_INMOBILIARIA,NUM_DOC_INMOBILIARIA,MENSAJE_CLIENTE,FECHA_MENSAJE,
				            DEUDORES,EMISOR_MENSAJE,INFO_ADICIONAL,USO_INMUEBLE,ES_JURIDICA,EXPERIMENTOS,NMRO_LIQUIDACION,FECHA_LIQUIDACION,FECHA_PAGO,CODIGO_PROMOCION,CDGO_TRANSACC_PSE,
				            CICLO_TRANSACCION_PSE,PROMOTOR,NOMBRE_ASESOR,CORREO_ASESOR,METODO_PAGO,NMRO_RCBO_CAJA_TESO,FECHA_RCBO_CAJA_TESO,TIPO_ORIGEN_SOLICITUD)
				        SELECT 
				            :ARR_NMRO_SLCTUD,COD_INMOBILIARIA,TIPO,DESTINO,CIUDAD,DIRECCION,VLR_ADMIN,VLR_CANON,EST_SOLICITUD,SUBEST_SOLICITUD,FEC_DILIGENCIA,FEC_MODIFICA,PASO_AGENCIA,
				            VALOR_ESTUDIO,IVA_ESTUDIO,PASO_RECAUDO,FEC_RADICACION,USU_RADICA,CIUDAD_INMOBILIARIA,TIP_DOC_INMOBILIARIA,NUM_DOC_INMOBILIARIA,MENSAJE_CLIENTE,FECHA_MENSAJE,
				            DEUDORES,EMISOR_MENSAJE,INFO_ADICIONAL,USO_INMUEBLE,ES_JURIDICA,EXPERIMENTOS,
				            NULL,
				            FECHA_LIQUIDACION,FECHA_PAGO,CODIGO_PROMOCION,CDGO_TRANSACC_PSE,
				            CICLO_TRANSACCION_PSE,PROMOTOR,NOMBRE_ASESOR,CORREO_ASESOR,METODO_PAGO,NMRO_RCBO_CAJA_TESO,FECHA_RCBO_CAJA_TESO,TIPO_ORIGEN_SOLICITUD
				        FROM AEW_ESTUDIOS
				        WHERE SOLICITUD = :SES_NMRO;
				        
				        v_filas_insertadas := SQL%ROWCOUNT;
				    EXCEPTION
				        WHEN OTHERS THEN
				            v_filas_insertadas := 0;
				    END;
				
				    IF v_filas_insertadas > 0 THEN 
				
				        BEGIN
			            UPDATE AEW_DEUDORES 
			            SET SOLICITUD = :ARR_NMRO_SLCTUD 
			            WHERE SOLICITUD = :SES_NMRO;
				        EXCEPTION
				            WHEN OTHERS THEN
				                NULL; 
				        END;
				
				        BEGIN
			            DELETE FROM AEW_ESTUDIOS 
			            WHERE SOLICITUD = :SES_NMRO;
				        EXCEPTION
				            WHEN OTHERS THEN
				                NULL; 
				        END;
				
								BEGIN
					        UPDATE AEW_ESTUDIOS 
					        SET NMRO_LIQUIDACION = v_liquidacion 
					        WHERE SOLICITUD = :ARR_NMRO_SLCTUD;
					      EXCEPTION
				            WHEN OTHERS THEN
				                NULL; 
				        END;
				
				    END IF;
				
				EXCEPTION
				    WHEN OTHERS THEN
				        NULL;
				END;
        
      END IF;
    END IF;
    IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
      EXIT;
    ELSE
     NEXT_RECORD;
    END IF;
  END LOOP;

/* BORRA LA SOLICITUD QUE ERA CABEZA JUNTO CON LA DIRECCION Y EL TELEFONO ASOCIADO A ELLAS*/
BEGIN
	--mostrar_mensaje('antes de borrar slicitud','i',false);
   DELETE SLCTDES_ESTDIOS 
      WHERE SES_NMRO = :SES_NMRO; 
   IF SQL%NOTFOUND THEN
     :GLOBAL.TERMINA_BIEN := 'N';
     MOSTRAR_MENSAJE('Error Eliminando Solicitud Anterior. No pudo Realizar el cambio de Inquilino Principal. Consulte al administrador del sistema. ' || SQLERRM,'E',TRUE);
  END IF;
EXCEPTION
  WHEN OTHERS THEN
     MOSTRAR_MENSAJE('Error Eliminando Solicitud Anterior. No pudo Realizar el cambio de Inquilino Principal. Consulte al administrador del sistema. ' || SQLERRM,'E',TRUE);
END;
:GLOBAL.CG$SES_SES_NMRO := :ARR_NMRO_SLCTUD;
END;
