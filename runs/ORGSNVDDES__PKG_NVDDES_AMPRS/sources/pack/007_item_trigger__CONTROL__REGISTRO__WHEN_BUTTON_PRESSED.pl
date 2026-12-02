-- fuente: ORGSNVDDES_CLEAN.fmt L549-L589 | WHEN-BUTTON-PRESSED (CONTROL.REGISTRO)
-- MABO 01/2019 9614 
-- valida que el concepto de cuota sea el registro a modificar, 
-- para tomarlo como aumento
-- cambiar :GLOBAL.NOVEDAD_INGRESO A '04'
--INICIO   MABO       
 
DECLARE
v_rvl VARCHAR2(3); 
v_contador number;
V_FNOV_01  date; -- JRIO 06/06/2019 VALIDA FECHAS NOVEDADES
BEGIN
  v_contador := 0;
  :GLOBAL.CONTADOR := 0;
   IF :CONTROL.NOVEDADES = '01' THEN
      GO_BLOCK('RAV'); 
      FIRST_RECORD;
      V_FNOV_01 := :RAV.FECHA_NVDAD; -- JRIO 06/06/2019 VALIDA FECHAS NOVEDADES
      LOOP
  	    v_contador := v_contador + 1; 
  	    v_rvl:= :rav.RVL_CNCPTO_VLOR; 
        IF v_rvl = 02 THEN
     	     :GLOBAL.CONTADOR := :GLOBAL.CONTADOR + 1;
        END IF;
        -- JRIO 06/06/2019 VALIDA FECHAS NOVEDADES
        IF V_FNOV_01 <> :RAV.FECHA_NVDAD AND :RAV.NUEVO_VALOR > 0 THEN
        	MOSTRAR_MENSAJE('Las Fechas de las Novedades No Pueden Ser Diferentes.','E',TRUE);
     	  END IF;
   	 	  V_FNOV_01 := :RAV.FECHA_NVDAD;
        -- FIN JRIO
        EXIT WHEN :System.Last_Record = 'TRUE'; 
        NEXT_RECORD; 
   END LOOP;
   IF 	v_contador <> 1 OR :GLOBAL.CONTADOR <> 1 THEN
       :GLOBAL.CONTADOR := 0; 
   END IF;
 END IF;
 END;
--FIN MABO
--MOSTRAR_MENSAJE('SALIR SIN PROCESAR','E',TRUE);
hacer_commit;
