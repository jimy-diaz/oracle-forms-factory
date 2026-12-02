-- fuente: ORGSNVDDES_CLEAN.fmt L9384-L9470 | TRAER_FECHA
FUNCTION TRAER_FECHA(POLIZA IN NUMBER,
                     RAMO IN VARCHAR2,
                     CLASE IN VARCHAR2,
                     MENSAJE OUT VARCHAR2) 
  RETURN DATE IS
                     
 CERTIFICADO 	  NUMBER(10);
 FECHA 	    	  DATE;
 PERIODO 	      VARCHAR2(6);
 FECHA_PERIODO 	DATE;
 NUMERO		      NUMBER;
 ESTADO		      PLZAS.POL_ESTADO_PLZA%TYPE;
 Estado_Cierre  Varchar2(1); 

BEGIN
  BEGIN
    SELECT POL_NMRO_CRTFCDO,POL_ESTADO_PLZA
      INTO CERTIFICADO,ESTADO
      FROM PLZAS
     WHERE POL_NMRO_PLZA = POLIZA
       AND POL_CDGO_CLSE = CLASE
       AND POL_RAM_CDGO  = RAMO;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MENSAJE := 'No se encuentra la póliza';
    WHEN OTHERS THEN
      MENSAJE := 'Error al consultar la póliza.';  
  END;
--  MOSTRAR_MENSAJE('CERT: '||CERTIFICADO, 'I', FALSE);
  IF CERTIFICADO != 0 THEN
    BEGIN
      SELECT CER_FCHA_DSDE_ACTUAL 
        INTO FECHA
      FROM CRTFCDOS
      WHERE CER_NMRO_CRTFCDO = CERTIFICADO
        AND CER_NMRO_PLZA    = POLIZA
        AND CER_CLSE_PLZA    = CLASE
        AND CER_RAM_CDGO     = RAMO;

      PERIODO := BUSCAR_PERIODO(MENSAJE);
      FECHA_PERIODO := TO_DATE('01'||PERIODO,'DDMMYYYY');

    --- MOSTRAR_MENSAJE('PERIODO: '||PERIODO||' FECHA. '||FECHA||' ESTADO. '||ESTADO , 'I', TRUE);
    
     IF FECHA < FECHA_PERIODO THEN
        IF ESTADO = 'R' AND :NOVEDADES ='06' THEN
           NULL;
        ELSIF ESTADO = 'V' THEN -- SE INCLUYE PARA LAS POLIZAS QUE REVOCAN Y VUELVEN A DEJARLAS
        	-- VIGENTES. AL REVOCARLAS EL SISTEMA NO GENERA CERTIFICADO FUTURO Y CUANDO LAS VUELVEN
        	-- VIGENTES NO TIENE CERTIFICADO ACTUAL Y FALLA EL INGRESO DE LA NOVEDAD. 09/11/2006.SPPC.
		          BEGIN
		        	  INSERTAR_CERTIFICADO(POLIZA,CLASE,RAMO,PERIODO,FECHA);
		            ---   MOSTRAR_MENSAJE('POL: '||POLIZA||' PERIODO: '||PERIODO||' FECHA. '||FECHA, 'I', FALSE);
		          EXCEPTION
		          	WHEN OTHERS THEN
		          	     MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
		          END;
        ELSE
          MENSAJE := 'El certificado de la póliza es de un período atrás. Consulte al administrador del sistema.';
        END IF;
     END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        MENSAJE:= 'No encontro certificado.';
      WHEN OTHERS THEN
        MENSAJE := 'Error al consultar el certficado de la póliza.';
    END;
  ELSE
  	  	
        Select t.fpg_estdo
          Into Estado_Cierre
          From fchas_pgo t
         Where t.fpg_fcha_pgo between to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy')
                                  and last_day(sysdate)        
           And t.marca_cierre_oprcion = 'S';
				 
				IF Estado_Cierre = 'V' Then 
					 FECHA := to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy');					     
				Else 
					 FECHA := add_months(to_date('01'||to_char(sysdate, 'mmyyyy'), 'ddmmyyyy'), 1);					
				End If;      
    
  END IF;
  
  RETURN(FECHA);
END;
