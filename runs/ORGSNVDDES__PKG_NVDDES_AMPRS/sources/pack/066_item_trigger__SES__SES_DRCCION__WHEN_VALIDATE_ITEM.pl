-- fuente: ORGSNVDDES_CLEAN.fmt L2953-L3037 | WHEN-VALIDATE-ITEM (SES.SES_DRCCION)
DECLARE
  DIREC VARCHAR2(100);
  COD_CODAZZI  NUMBER;
  
  V_DIRECCION_ESTANDAR     VARCHAR2(200);
  V_MENSAJE_SALIDA         VARCHAR2(200);
 	V_CODIGO_SALIDA         NUMBER(10);
 	V_VALIDA BOOLEAN := TRUE;

BEGIN

   V_DIRECCION_ESTANDAR := NULL;
   V_MENSAJE_SALIDA    := null;
 		V_CODIGO_SALIDA := null; 
   
  	IF :NOVEDADES IN ('01') AND :SES.SES_DRCCION IS NOT NULL THEN
  		V_DIRECCION_ESTANDAR := NULL;
      V_MENSAJE_SALIDA     := null;
 	    V_CODIGO_SALIDA      := null; 
  	  Pk_Terceros.PRC_VALIDAR_DIRECCION(:SES.SES_DRCCION, V_DIRECCION_ESTANDAR,V_MENSAJE_SALIDA,V_CODIGO_SALIDA);
	    :SES.SES_DRCCION := V_DIRECCION_ESTANDAR;
	 
      IF :SES.SES_DRCCION IS NULL OR V_MENSAJE_SALIDA IS NOT NULL THEN
    	  MOSTRAR_MENSAJE(V_MENSAJE_SALIDA,'E',TRUE);	
    	  V_VALIDA := FALSE;  	 
      END IF;
   END IF;
 
/*IF :SES_DRCCION IS NULL AND :SES_NMRO_PLZA IS NOT NULL THEN
	 MOSTRAR_MENSAJE('Debe registrar la dirección para realizar la novedad','E',TRUE);
END IF;*/

IF V_VALIDA THEN 
	IF :DIRECCION2 != :SES_DRCCION AND :AMP.APR_CDGO_AMPRO  IN ('01','11') THEN
		   BEGIN
			  SELECT SUC_DIV_CDGO 
			    INTO COD_CODAZZI
			    FROM SCRSL
		     WHERE SUC_CDGO       = :PARAMETER.P_CODIGO_SUCURSAL
		       AND SUC_CIA_CDGO   = :PARAMETER.P_CODIGO_COMPAñIA;
		   EXCEPTION WHEN OTHERS THEN
		       MOSTRAR_MENSAJE('No Se Encontro el Parametro de Ciudad Principal','E',TRUE);
		   END;
		      
			 BEGIN
			   SELECT DI_DIRECCION INTO DIREC
			     FROM DIRECCIONES
			    WHERE DI_SOLICITUD = :SOLICITUD
			      AND DI_TPO_DRCCION = 'R';
			   BEGIN
			  	UPDATE DIRECCIONES
  				   SET DI_DIRECCION = :SES_DRCCION,
			           DI_DIVPOL_CODIGO = :SES.DIV_PLTCA,
			           DI_ESTRTO  = :SES.ESTRTO,
			           DI_AREA = :SES.DI_AREA
			         WHERE DI_SOLICITUD = :SOLICITUD
			           AND DI_TPO_DRCCION = 'R';
			        IF SQL%NOTFOUND THEN
			          MOSTRAR_MENSAJE('No actualizó la dirección de riesgo','E',TRUE);
			        END IF;
			   EXCEPTION
			     WHEN OTHERS THEN
			        MOSTRAR_MENSAJE('No actualizó la dirección de riesgo','E',TRUE);
			   END;
			 EXCEPTION
			   WHEN NO_DATA_FOUND THEN
			    BEGIN
			     INSERT INTO DIRECCIONES
			     VALUES(:SOLICITUD,'R',:SES_DRCCION,:DIV_PLTCA,
			            :PARAMETER.P_CODIGO_USUARIO,SYSDATE,
			            NULL,NULL,:ESTRTO,:SES.DI_AREA);
			     IF SQL%NOTFOUND THEN
			        MOSTRAR_MENSAJE('No insertó la dirección de riesgo'||sqlerrm,'E',TRUE);
			     END IF;
			   EXCEPTION
			     WHEN OTHERS THEN
			       MOSTRAR_MENSAJE('No insertó la dirección de riesgo'||sqlerrm,'E',TRUE);
			    END;
			   when others then
			   mostrar_mensaje('error '||sqlerrm,'e',TRue);
			 END;
		END IF;
	END IF;			
END;
