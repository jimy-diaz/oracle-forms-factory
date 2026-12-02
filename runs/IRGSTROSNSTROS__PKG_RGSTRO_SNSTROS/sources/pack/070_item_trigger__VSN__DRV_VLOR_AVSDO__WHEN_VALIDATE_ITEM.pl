-- fuente: IRGSTROSNSTROS_CLEAN.fmt L7379-L7533 | WHEN-VALIDATE-ITEM (VSN.DRV_VLOR_AVSDO)
DECLARE
N_ALERTA NUMBER;
MENSAJE VARCHAR2(1000);
BEGIN
BEGIN
 SELECT VPR_TPO_VLOR
   INTO :VPR_TPO_VLOR
   FROM VLRES_PRDCTO
  WHERE VPR_RAM_CDGO = :SNA_RAM_CDGO
    AND VPR_CDGO     = :VSN_CNCPTO_VLOR;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('Error consultando el tipo del concepto.','E', FALSE);
END;
--DRV_VLOR_AVSDO
IF :VPR_TPO_VLOR = 'S' AND :SYSTEM.RECORD_STATUS IN ('QUERY') AND (:ANT_VLOR_AVSDO !=:DRV_VLOR_AVSDO) AND :ANT_VLOR_AVSDO IS NOT NULL THEN 
  :DRV_VLOR_AVSDO := :ANT_VLOR_AVSDO;
  MOSTRAR_MENSAJE('El valor no se puede cambiar porque pertenece a un concepto de siniestro. Los cambios deben hacerse por aumento de valor asegurado','E',TRUE);
ELSE
 IF :GLOBAL.GENERA   = 'N' THEN  
  IF :VSN.DRV_VLOR_AVSDO *:VSN_PRDOS <> :AMS.SVE_VSN_VLOR_AVSDO  THEN
       BEGIN
--          IF :DRV_VLOR_AVSDO <  :DRV_VLOR_CNSTTDO THEN
          IF :DRV_VLOR_AVSDO <  :DRV_ASGRDO THEN
           IF :GLOBAL.ADICIONALES = 'N' THEN
/*POR DECISION DE LA COMPAÑIA DEBE ACTUALIZAR SIEMPRE EL SEGURO DE ARRENDAMIENTO*/
--             SET_ALERT_PROPERTY('MSG_PREGUNTA',ALERT_MESSAGE_TEXT,
--                         'Desea Actualizar el Valor Asegurado?');
--             N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');
               N_ALERTA := ALERT_BUTTON1;
             IF N_ALERTA = ALERT_BUTTON1 THEN                
               IF :DRV_VLOR_AVSDO < :DRV_ASGRDO THEN
                 SET_ALERT_PROPERTY('MSG_PRECAUCION',ALERT_MESSAGE_TEXT,
                           'Actualizará el valor asegurado a un menor valor del que estaba.');
                 N_ALERTA := SHOW_ALERT('MSG_PRECAUCION');
                 N_ALERTA := ALERT_BUTTON1;
                 IF N_ALERTA = ALERT_BUTTON2 THEN                
                   NULL;
                 ELSE
                    PR_CAMBIO_SEGURO(MENSAJE); 
                    IF MENSAJE IS NULL THEN  
                      :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :VSN_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :DRV_ASGRDO := :DRV_VLOR_AVSDO;
                      BEGIN
                        :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                        :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                      END;
--                    ELSE
--                      MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
                    END IF;
                 END IF;
             ELSE
                    PR_CAMBIO_SEGURO(MENSAJE); 
                    IF MENSAJE IS NOT NULL THEN  
                      :DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                      :DRV_ASGRDO :=:DRV_VLOR_AVSDO;
                      BEGIN
                        :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                        :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                        :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                        :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                        nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                      END;
                    END IF;
             END IF;
            ELSE
            /* SE ADICIONO ESTA PARTE DEL ELSE*/
		:DRV_VLOR_CNSTTDO := :DRV_VLOR_AVSDO;
                   BEGIN
                     :VSN.VSN_VLOR_CNSTTDO := :VSN.DRV_VLOR_CNSTTDO * :VSN_PRDOS;
                     :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
                      nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);

                     :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
                     nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
    
                     :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
                     nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
                   END;
               END IF; 
            END IF;
           ELSE
MOSTRAR_MENSAJE('El valor que esta ingresando es mayor al valor asegurado.','I',FALSE);
               IF :DRV_VLOR_AVSDO >  :DRV_VLOR_CNSTTDO THEN
                 IF :VPR_VLOR_BSE IS NULL AND  :VPR_TPO_VLOR = 'S' THEN
                    MOSTRAR_MENSAJE('No Existe el Concepto de Recuperacion Mensual para '||
                                     :DSP_DSCRPCION ,'E',TRUE);
                 END IF; 
               END IF;
           END IF; 
       END;
         /* Calcula las sumas a nivel de amparo, siniestro y deuda */
       BEGIN
          :VSN.VSN_VLOR_AVSDO := :VSN.DRV_VLOR_AVSDO * :VSN_PRDOS;
          :AMS.AMS_VLOR_AVSDO := nvl(:AMS.AMS_VLOR_AVSDO,0) -
          nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :SNA.SNA_VLOR_AVSDO := nvl(:SNA.SNA_VLOR_AVSDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          :DVA.SUM_SNA_VLOR_AVSDO := nvl(:DVA.SUM_SNA_VLOR_AVSDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_AVSDO,0) + nvl(:VSN.VSN_VLOR_AVSDO,0);
          IF :SNA.SNA_DSCRPCION_ESTDO = 'A' THEN
          :AMS.AMS_VLOR_CNSTTDO := nvl(:AMS.AMS_VLOR_CNSTTDO,0) -
          nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          :SNA.SNA_VLOR_CNSTTDO := nvl(:SNA.SNA_VLOR_CNSTTDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          :DVA.SUM_SNA_VLOR_CNSTTDO := nvl(:DVA.SUM_SNA_VLOR_CNSTTDO,0) -
           nvl(:AMS.SVE_VSN_VLOR_CNSTTDO,0) + nvl(:VSN.VSN_VLOR_CNSTTDO,0);
          END IF;
       END;
   END IF;

/* SI ESTAN ACTUALIZANDO EL VALOR AVISADO DEBE ACTUALIZAR DESDE LA FECHA DE INGRESO O DESDE LA FECHA DE MORA*/
  IF :SYSTEM.RECORD_STATUS = 'CHANGED' AND  :ANT_VLOR_AVSDO != :DRV_VLOR_AVSDO THEN
   BEGIN
     SELECT RVI_FCHA_DSDE_ACTUAL INTO :DRV_FCHA_DSDE1
       FROM RSGOS_VGNTES
      WHERE RVI_NMRO_ITEM = :SNA_NMRO_ITEM
        AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
        AND RVI_CLSE_PLZA = :SNA_CLSE_PLZA
        AND RVI_RAM_CDGO  = :SNA_RAM_CDGO;
   EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MOSTRAR_MENSAJE('NO ESTA VIGENTE DEBE BUSCAR EN HSTRCO','E',FALSE);
   END;
   IF :DRV_FCHA_DSDE1 < :DVA_FCHA_MRA THEN
     :DRV_FCHA_DSDE1 := :DVA_FCHA_MRA;
   END IF;
  -- IF :GLOBAL.VLDO = 'N' THEN
    :DRV_FCHA_HSTA1 := ADD_MONTHS(:DRV_FCHA_DSDE1,:VSN_PRDOS)-1;
     MOSTRAR_MENSAJE('cambio la fecha hasta','E',true);
    :DRV_VLOR1 := :VSN.DRV_VLOR_CNSTTDO;
  -- END IF; 
  END IF;
  END IF;   
END IF;

IF :VSN_CNCPTO_VLOR IS NOT NULL AND :VPR_TPO_VLOR = 'R' AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
	MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
END IF;
END;
