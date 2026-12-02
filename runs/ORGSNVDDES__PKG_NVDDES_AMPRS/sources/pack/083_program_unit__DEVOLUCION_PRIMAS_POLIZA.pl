-- fuente: ORGSNVDDES_CLEAN.fmt L11545-L11581 | DEVOLUCION_PRIMAS_POLIZA
PROCEDURE DEVOLUCION_PRIMAS_POLIZA(POLIZA       IN NUMBER,
                                   CLASE_POLIZA IN VARCHAR2,
                                   RAMO         IN VARCHAR2,
                                   DEVOLUCION   IN NUMBER) IS

MENSAJE     VARCHAR2(2000);
CERTIFICADO NUMBER:=0;
FECHA       DATE;

BEGIN
	IF VALIDAR_DEVOLUCION(:DEVOLUCION_POL)= 'S' THEN
		IF :RAZON_POL IS NULL THEN
			 MOSTRAR_MENSAJE('No ha incluido la razón por la cual hace la devolución de la prima','E',TRUE);
		ELSE					
      FECHA := TRAER_FECHA(POLIZA,:PARAMETER.P_CODIGO_RAMO,:PARAMETER.P_CODIGO_CLASE,MENSAJE);  
      PKG_OPERACION.PRC_DEV_PRIMAS_POLIZA(POLIZA,:PARAMETER.P_CODIGO_SUCURSAL,:PARAMETER.P_CODIGO_COMPAÑIA,
                        FECHA,CLASE_POLIZA,RAMO,DEVOLUCION,MENSAJE,:PARAMETER.P_CODIGO_USUARIO,
                        :GLOBAL.NOVEDAD_DEVOLUCION,'01',:PARAMETER.P_CODIGO_MODULO,:RAZON_POL);
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE,'E',TRUE);
      ELSE
        BEGIN
      	  PRC_GRABA_NOVEDAD(10);
          COMMIT;
          MOSTRAR_MENSAJE('Devolución de Primas Realizada.','I',FALSE);
        EXCEPTION
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error grabando la novedad.  '||sqlerrm, 'E', TRUE);
        END;
      END IF;
    END IF;
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('No se pudo realizar la devolución de primas. Consulte al administrador del sistema. '||sqlerrm,'E',TRUE); 
END;
