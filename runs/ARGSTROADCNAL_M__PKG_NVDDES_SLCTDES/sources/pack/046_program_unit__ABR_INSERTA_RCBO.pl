-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L8441-L8962 | ABR_INSERTA_RCBO
PROCEDURE ABR_INSERTA_RCBO(
    Ciudad NUMBER, Oficina VARCHAR2, Mensaje out varchar2) IS

    ConcepT        VARCHAR2(3) := 'T42';
    Fecha          DATE;
    Factura        NUMBER := 0;
    Numero         NUMBER := :Numero_recibo;
    Referencia     VARCHAR2(50);
    Valor          NUMBER;
    V_VLOR_ESTDIO  SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE;
    V_VLOR_IVA     SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE;
    VALOR_IVA      SLCTDES_ESTDIOS.SES_VLR_ESTDIO%TYPE:=0;
    vTpoActvidad   NUMBER:= NVL(:PARAMETER.ACTIVIDAD,1);
    POS_V          NUMBER := 1;
    POS_C          NUMBER := 1;
    TAMANO         NUMBER := 1;
    Concepto       VARCHAR2(4);
    ConceptoEts    VARCHAR2(4);
    DescConce      VARCHAR2(160);
    Estudio        NUMBER := NVL(:TMP_VLR_ESTDIOS,0);
    NumeroR        NUMBER := 0;
    vAgencia       NUMBER := :PARAMETER.P_AGCIA_TRON42;
    vDescripcion   VARCHAR2(200) := :DESCRIPCION;
    vTexto         VARCHAR2(300);
    vCobro         VARCHAR2(5);
    V_IVA          NUMBER;
    V_VALOR        NUMBER;
    V_MENSUAL      varchar2(1);
    v_valor_e			 NUMBER;
    v_valor_iva	   number;
    V_DIVISION_POL	NUMBER;
    V_VALOR_PAR	   NUMBER;
    
BEGIN
	
   V_IVA := PKG_OPERACION.FUN_VALOR_IVA;
   IF :TMP_TPO_SLCTUD = 'MV' THEN 
      vTexto := 'Pagos estudio por garantia.';
      vcobro := '73';

   ELSIF :TMP_TPO_SLCTUD = 'IC' THEN 
      vTexto := 'Pagos por visita de inspección.';
      vcobro := '74';

   ELSIF :TMP_TPO_SLCTUD = 'GP' THEN 
      vTexto := 'Pagos por estudio de asignacion de cupo.';
      vcobro := '72';

   ELSE

      vTexto := 'Pago estudio de solicitud No. '  || to_char(:SES_NMRO);
      vcobro := '70';
   END IF;

   Referencia := rpad(to_char(:SES_NMRO),10,' ')        || 
                 to_char(:SES_FCHA_INGRSO,'DD/MM/YYYY') || 
                 to_char(:SES_NMRO_PLZA);

   SELECT sysdate INTO Fecha FROM DUAL;

   POS_V  := 1;
   POS_V  := NVL(INSTR(:LISTINSR,',',POS_V),0);
   POS_C  := NVL(INSTR(:LISTINSR,'TOT',POS_V),0);
   TAMANO := NVL(INSTR(:LISTINSR,',',POS_C),0);
   Valor  := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4,Tamano - POS_C - 4)));

 /*  IF NVL(:TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 THEN
      IF :TIPO = 'VPM' THEN
         Valor  := Valor - NVL(:TMP_VLOR_DESCTO,0);
      ELSIF :TIPO = 'MPV' THEN
         Valor  := Valor + NVL(:TMP_VLOR_DESCTO,0);
      END IF;
      
    
   END IF;*/
   
   Valor := :valor_liquidacion;
  -- MOSTRAR_MENSAJE('VALOR DE LA LIQUIDACION '||:VALOR_LIQUIDACION,'I',FALSE);
   IF NVL(Valor,0) < 1 THEN
      /*Retorna si no hay que elborar una liquidacion*/
      RETURN;
   END IF;
   
   ---DAP. MNTIS 8836 Y 9031. se incluyen bloques begin end en las inserciones.
   BEGIN
--mostrar_mensaje('la división es '|| :DIR.DI_DIVPOL_CODIGO,'I',false);

-- SE INCLUYE EN ALGUNOS CASOS VIENE NULA. SPPC. 23/11/2020.
IF  :DIR.DI_DIVPOL_CODIGO IS NULL THEN
	BEGIN
	   SELECT D.DI_DIVPOL_CODIGO
	     INTO V_DIVISION_POL
	     FROM DIRECCIONES D
	    WHERE D.DI_SOLICITUD = :SES_NMRO
	      AND D.DI_TPO_DRCCION ='R';
	EXCEPTION
		  WHEN OTHERS THEN
      	BEGIN
		     SELECT D.DI_DIVPOL_CODIGO
	         INTO V_DIVISION_POL
	         FROM DIRECCIONES D
	        WHERE D.DI_SOLICITUD = :SES_NMRO
	          AND D.DI_TPO_DRCCION ='E';
      	EXCEPTION
      		 WHEN OTHERS THEN
      		   NULL;
	     END;
   END;
ELSE
	
	V_DIVISION_POL:= :DIR.DI_DIVPOL_CODIGO;
	 
END IF;
	    
      INSERT INTO RCBOS_CJA (RCC_NMRO_RCBO,RCC_CIA_CDGO,RCC_TPO_RCBO,RCC_OFI_CDGO,RCC_NMRO_IDNTFCCION,
          RCC_TPO_IDNTFCCION,RCC_ESTDO_RCBO,RCC_FCHA_RCBO,RCC_VLOR_RCBO,
          RCC_USRIO,RCC_FCHA_MDFCCION,RCC_TXTO,RCC_SUC_CDGO,
          RCC_CIA_CDGO_TES,RCC_DIV_CDGO)
          VALUES(Numero,'42','R',Oficina,:PARAMETER.NMR_IDENTIFICACION,
          :PARAMETER.TPO_IDENTIFICACION,
          'T',Fecha,Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,vTexto,
         :PARAMETER.P_CODIGO_SUCURSAL,'42',
         V_DIVISION_POL);

      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
         MENSAJE := 'Error al insertar recibo <<rcbos_cja>>. ' || SQLERRM;
         Return;
      END IF;
   EXCEPTION 
     WHEN OTHERS THEN 
       MENSAJE := 'Error al insertar recibo <<rcbos_cja>>. ' || SQLERRM;
       RETURN;
   END; 
   :global.recibo := Numero;   

   BEGIN
      ConcepT  :=  :PARAMETER.P_CON_TESO;
      vDescripcion := vDescripcion || CHR(10) || CHR(10) || 'DIRECCION INMUEBLE : ' || 
           :DIR.DI_DIRECCION || CHR(10) || CHR(10) || 'ADMINISTRADO POR : ' ||  :DSP_PLZA;
      vDescripcion := 	SUBSTR(vDescripcion,1,200);

      pk_inter_teso_sai_int.nuevo_docu(TO_CHAR(Numero),:PARAMETER.P_CIA_TRO42,'E',
          :PARAMETER.NMR_IDENTIFICACION,:PARAMETER.TPO_IDENTIFICACION, 
          vTpoActvidad,(:VALOR_LIQUIDACION), ConcepT,vAgencia, vDescripcion, vTexto, TO_CHAR(:SES_NMRO_PLZA), Lower(user));
          
         -- MOSTRAR_MENSAJE('SALIO DE NUEVO DOCU '||VALOR,'I',FALSE);

   EXCEPTION
   WHEN OTHERS THEN
      Mensaje := SQLERRM;
      Return;
   END;
    BEGIN
  	
     INSERT INTO DTLLES_RCBOS_CJA 
       (DRC_RFRNCIA,          
				DRC_NMRO_RCBO,        
				DRC_CDGO_CIA,         
				DRC_TPO_RCBO,         
				DRC_ORGEN_RCDO,       
				DRC_TPO_RFRNCIA,      
				DRC_CDGO_RCDO,        
				DRC_VLOR_PGDO,        
				DRC_USRIO,            
				DRC_FCHA_MDFCCION)
        VALUES(Referencia,Numero,'42','R','R','01',vCobro,Valor,
         :PARAMETER.P_CODIGO_USUARIO,sysdate);

       IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
          MENSAJE := 'Error al insertar <<DTLLE_RCBOS_CJA>> .' || SQLERRM;
          Return;
       END IF;
      EXCEPTION WHEN OTHERS THEN
      	 MENSAJE := 'Error al insertar <<DTLLE_RCBOS_CJA>> .' || SQLERRM;
      	 RETURN;
    END;


   POS_V       := POS_C;
   POS_V       := NVL(INSTR(:LISTINSR,',',POS_V),0);
   ConceptoETS := RTRIM(SUBSTR(:LISTINSR,POS_V + 1,4));
   POS_C       := NVL(INSTR(:LISTINSR,ConceptoETS,POS_V),0);
   TAMANO     := NVL(INSTR(:LISTINSR,',',POS_C),0);
   Valor       := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4, Tamano - POS_C - 4)));

   DescConce  := RETDESCCONCPTO (ConceptoEts);
   /*IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
     V_VALOR := VALOR + ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0);
   ELSE
  	 V_VALOR := VALOR;
   END IF;
  	*/
  v_valor_e := round(:valor_liquidacion  / (1 + (V_IVA/100)),0);
  	
   BEGIN
        INSERT INTO CNCPTOS_DTLLE_RCBOS 
           (CDR_RFRNCIA,           
						CDR_NMRO_RCBO,         
						CDR_CDGO_CIA,          
						CDR_TPO_RCBO,          
						CDR_ORGEN_RCDO,        
						CDR_CDGO_RCDO,         
						CDR_CDGO_CNCPTO,       
						CDR_TPO_RCDO,          
						CDR_VLOR,              
						CDR_USRIO,             
						CDR_FCHA_MDFCCION,     
						CDR_FCHA_DSDE,         
						CDR_FCHA_HSTA)
           VALUES(Referencia,Numero,'42','R','R',vCobro, ConceptoETS,
                                     'P',NVL(V_Valor_e,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
                                     
        IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
           MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
           Return;
        END IF;
   EXCEPTION WHEN OTHERS THEN
      	 MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
      	 RETURN;
   END;
   
   v_vlor_estdio := :valor_LIQUIDACION;
   
   pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, NVL(V_Valor_e,0));    

--MOSTRAR_MENSAJE('TOTAL CONCEPTO '||V_VALOR_E,'I',FALSE);
     -- LOOP
         POS_V       := POS_C;
         POS_V       := NVL(INSTR(:LISTINSR,',',POS_V),0);
         Concepto := RTRIM(SUBSTR(:LISTINSR,POS_V + 1,4));
         POS_C       := NVL(INSTR(:LISTINSR,Concepto,POS_V),0);    
         /*IF POS_C = 0 THEN
            Exit;   
         END IF;*/
         TAMANO     := NVL(INSTR(:LISTINSR,',',POS_C),0);
         Valor       := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4, Tamano - POS_C - 4)));
         DescConce  := RETDESCCONCPTO (Concepto);
         /*IF Concepto = 'IVAS' THEN
           IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
  	         V_VALOR := VALOR + (:TMP_VLOR_DESCTO - ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0));
           ELSE
  	         V_VALOR := VALOR;
           END IF;
         ELSE
           V_VALOR := VALOR;	
         END IF;  */
         
         v_valor := :VALOR_LIQUIDACION -  NVL(V_Valor_e,0);   
         
         IF NVL(v_Valor,0) <> 0 THEN           	
         	  BEGIN
               INSERT INTO CNCPTOS_DTLLE_RCBOS 
                 (CDR_RFRNCIA,           
									CDR_NMRO_RCBO,         
									CDR_CDGO_CIA,          
									CDR_TPO_RCBO,          
									CDR_ORGEN_RCDO,        
									CDR_CDGO_RCDO,         
									CDR_CDGO_CNCPTO,       
									CDR_TPO_RCDO,          
									CDR_VLOR,              
									CDR_USRIO,             
									CDR_FCHA_MDFCCION,     
									CDR_FCHA_DSDE,         
									CDR_FCHA_HSTA)
                  VALUES(Referencia,Numero,'42','R','R',vCobro,Concepto,
                   'P',NVL(V_Valor,0),:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
               IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
                  MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
                  Return;
               END IF;
               EXCEPTION WHEN OTHERS THEN
      	          MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
      	          RETURN;
            END;
            IF Concepto = 'IVAS' THEN
            	v_VALOR_IVA  := v_Valor;
            END IF;
          --	V_VLOR_IVA     := Valor;
            pk_inter_teso_sai_int.det_concepto(Numero, ConceptoEts, Concepto, DescConce, v_valor_iva);
           -- MOSTRAR_MENSAJE('DET CONCEPTO '||V_VALOR_IVA,'I',FALSE);
         ELSE
           MOSTRAR_MENSAJE('No hay concepto de IVA de estudios, no se puede generar la liquidación.','E',TRUE); 	
         END IF;
    --  END LOOP;

  /* IF NVL(:TMP_VLOR_DESCTO,0) BETWEEN 1 AND 100 THEN

      IF :TIPO = 'VPM' THEN
         Valor  := NVL(:TMP_VLOR_DESCTO,0) * -1;
         Concepto := 'VPM';
      ELSIF :TIPO = 'MPV' THEN
         Valor  := NVL(:TMP_VLOR_DESCTO,0);
         Concepto := 'MPV';
      END IF;
      IF NVL(Valor,0) <> 0 THEN
      	 BEGIN
           DescConce  := RETDESCCONCPTO (Concepto);            
           INSERT INTO CNCPTOS_DTLLE_RCBOS 
              (CDR_RFRNCIA,
							CDR_NMRO_RCBO,         
							CDR_CDGO_CIA,          
							CDR_TPO_RCBO,          
							CDR_ORGEN_RCDO,        
							CDR_CDGO_RCDO,         
							CDR_CDGO_CNCPTO,       
							CDR_TPO_RCDO,          
							CDR_VLOR,              
							CDR_USRIO,             
							CDR_FCHA_MDFCCION,     
							CDR_FCHA_DSDE,        
							CDR_FCHA_HSTA)
              VALUES(Referencia,Numero,'42','R','R',vCobro, Concepto,
              'P',Valor,:PARAMETER.P_CODIGO_USUARIO,sysdate,NULL,NULL);
           IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
              MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
              Return;
           END IF;
           pk_inter_teso_sai_int.total_concepto(Numero, ConceptoETS, DescConce, Valor);
         EXCEPTION WHEN OTHERS THEN
      	    MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>>.' || SQLERRM;
      	    RETURN;
         END;

      END IF;
   ELSE 
     IF :TIPO = 'DES' AND NVL(:TMP_VLOR_DESCTO,0) != 0 THEN
    	VALOR := ROUND(:TMP_VLOR_DESCTO / (1 + (V_IVA/100)),0);
    	INSERT INTO CNCPTOS_DTLLE_RCBOS
	   	 (CDR_RFRNCIA,          
				CDR_NMRO_RCBO,        
				CDR_CDGO_CIA,         
				CDR_TPO_RCBO,         
				CDR_ORGEN_RCDO,       
				CDR_CDGO_RCDO,        
				CDR_CDGO_CNCPTO,      
				CDR_TPO_RCDO,         
				CDR_VLOR,             
				CDR_USRIO,            
				CDR_FCHA_MDFCCION,    
				CDR_FCHA_DSDE,        
				CDR_FCHA_HSTA)
      VALUES
        (Referencia,
         Numero,
         '42',
         'R',
         'R',
         vCobro,
         'DES',
         'P',
         VALOR*(-1),
         :PARAMETER.P_CODIGO_USUARIO,
         sysdate,
         NULL,
         NULL);
    
      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
        MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
        Return;
      END IF; 	
     
     VALOR :=  ROUND(:TMP_VLOR_DESCTO - VALOR,0);
     INSERT INTO CNCPTOS_DTLLE_RCBOS
	     (CDR_RFRNCIA,          
				CDR_NMRO_RCBO,        
				CDR_CDGO_CIA,         
				CDR_TPO_RCBO,         
				CDR_ORGEN_RCDO,       
				CDR_CDGO_RCDO,        
				CDR_CDGO_CNCPTO,      
				CDR_TPO_RCDO,         
				CDR_VLOR,             
				CDR_USRIO,            
				CDR_FCHA_MDFCCION,    
				CDR_FCHA_DSDE,        
				CDR_FCHA_HSTA)
      VALUES
        (Referencia,
         Numero,
         '42',
         'R',
         'R',
         vCobro,
         'IVAD',
         'P',
         VALOR*(-1),
         :PARAMETER.P_CODIGO_USUARIO,
         sysdate,
         NULL,
         NULL);
    
      IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
        MENSAJE := 'Error al insertar <<CNCPTO_DTLLE_RCBOS>> .' || SQLERRM;
        Return;
      END IF; 	
    END IF;
   END IF;
*/
      POS_V  := 1;
      POS_V  := NVL(INSTR(:LISTINSR,',',POS_V),0);
      POS_C  := NVL(INSTR(:LISTINSR,'TOT',POS_V),0);
      TAMANO := NVL(INSTR(:LISTINSR,',',POS_C),0);
      Valor  := TO_NUMBER(RTRIM(SUBSTR(:LISTINSR,POS_C + 4,Tamano - POS_C - 4))) + Valor;
      BEGIN
         INSERT INTO RLCION_RCBOS_CJA VALUES('40',Numero,0,Fecha,0,:VALOR_LIQUIDACION,0,Factura,
            :PARAMETER.P_CODIGO_USUARIO,sysdate,'P', :PARAMETER.NMR_IDENTIFICACION,
           :PARAMETER.TPO_IDENTIFICACION);
    
          IF SQL%NOTFOUND OR NOT SQL%FOUND THEN
            MENSAJE := 'Error al insertar <<RLCION_RCBOS_CJA>> .' || SQLERRM;
            Return;
          END IF;
      EXCEPTION WHEN OTHERS THEN 
            MENSAJE := 'Error al insertar <<RLCION_RCBOS_CJA>> .' || SQLERRM;
            Return;             	 
      END;
      BEGIN
        pk_inter_teso_sai_int.cerrar_liquidacion(Numero, :PARAMETER.P_CIA_TRO42,'E',
            TO_CHAR(Fecha,'YYYYMMDD HH24:MI:SS'));
      EXCEPTION WHEN OTHERS THEN 
            MENSAJE := 'Error al llamar procedimiento cerrar_liquidacion.' || SQLERRM;   
            RETURN;       	       	  
      END;

      Message('Se creo la liquidacion No. ' || TO_CHAR(Numero));  
      MOSTRAR_MENSAJE('Se Creo la Liquidacion No. '||Numero, 'I', FALSE);
      -- MANTIS 58553 TRASLADO POLIZAS JRIO 
      -- MANTIS 76080 SE DEBE CONSULTAR NUEVAMENTE SI LA NUEVA POLIZA ES DE POLIZA MENSUAL GGM 04/07/2019   
      BEGIN
			  SELECT NVL(POL_FCTRA_MNSUAL,'N')
			    INTO V_MENSUAL
			    FROM PLZAS
			   WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
			     AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
			     and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO; 			
			  EXCEPTION 
			   WHEN NO_DATA_FOUND THEN
			      V_MENSUAL := :POLIZA_MENSUAL;					
			END;
			:POLIZA_MENSUAL := 	V_MENSUAL;		


      -- NOTAS CREDITO ESTUDIO INDIVIDUAL. SPPC. 23/03/2021.
      -- SE INSERTA EN LA TABLA DE NOTAS CREDITO A GENERAR SI ES UN MAYOR VALOR DE ESTUDIO
    --  IF :POLIZA_MENSUAL = 'N' THEN

        IF :TIPO = 'MPV' AND :TMP_VLOR_DESCTO > 0 THEN
    	
    	
	    	BEGIN
			     SELECT DAT_NUM
			       INTO V_VALOR_PAR
			       FROM PRMTRS_FCTRCN P
			       WHERE P.COD_CIA = 7
			         AND P.CODIGO  = 1;
			    EXCEPTION
			      WHEN OTHERS THEN
			        V_VALOR_PAR := 0;
			  END;
			    
			  -- SOLO DEBE DEJAR HACER NOTA CRÉDITO SI SOBREPASA EL VALOR DEL PARAMETRO DADO POR EL NEGOCIO.
			  -- SPPC. 11/06/2021.
			  IF :TMP_VLOR_DESCTO >=  V_VALOR_PAR THEN 
		    	  BEGIN
		          INSERT INTO NOTAS_CREDITO_CREAR
		          (SECUENCIA,SOLICITUD,LIQUIDACION,VALOR_ESTUDIO,MAYOR_VALOR_PAGADO,FECHA_RADICACION,USUARIO_CREACION,FECHA_CREACION,ESTADO,FACTURA_DIAN,FACTURA_SAI,
		           SUCURSAL,NOTA_CREDITO_CREADA,FECHA_CREACION_NOTA)
		           VALUES(SEQ_NC_IND.NEXTVAL,:SES_NMRO,Numero,:SES_VLR_ESTDIO,:TMP_VLOR_DESCTO,:SES_FCHA_INGRSO,USER,SYSDATE,'P',NULL,NULL,
		          :PARAMETER.P_CODIGO_SUCURSAL,NULL,NULL);
		     
		    	  EXCEPTION
		    	  	
		        WHEN OTHERS THEN
		            mensaje := 'Error al insertar en NOTAS_CREDITO_CREAR '|| SQLERRM;
		            RETURN;  
		    	  END;
		    	  
		   END IF;
    	  
    END IF;
    
 --END IF;

      IF :POLIZA_MENSUAL = 'S' THEN
        BEGIN
          INSERT INTO FCTRCION_SLCTDES 
            VALUES(:SES_NMRO,:SES_NMRO_PLZA,Numero,0,NULL,NVL(V_VALOR_E,0)+ NVL(v_VALOR_IVA,0),null,'N',0,NULL,0,
                   NVL(V_VALOR_E,0),NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,sysdate);     
                   
           -- Mantis # 49353 se inserta en la tabla para que al recaudar se pueda actualizar la factura mensual GGM 06/10/2016       
          BEGIN
            INSERT INTO RELACION_FACTURAS_RCBOS
            (RFR_SECUENCIA,
						 RFR_NRO_FACTURA,
						 RFR_CODIGO_CIA,
						 RFR_SUCURSAL,
						 RFR_NRO_RECIBO,
						 RFR_NRO_POLIZA,
						 RFR_FECHA_COBRO,
						 RFR_VALOR_FACTURA,
						 RFR_USUARIO,
						 RFR_FCHA_MODIFICACION)
			      VALUES(SEQ_REL_FCTRAS_RCBOS.NEXTVAL,0,'42',:PARAMETER.P_CODIGO_SUCURSAL,Numero,
			           :SES_NMRO_PLZA,SYSDATE,NVL(V_VALOR_E,0)+NVL(v_VALOR_IVA,0),:PARAMETER.P_CODIGO_USUARIO,SYSDATE);            
          EXCEPTION
            WHEN Others THEN
              mensaje := 'Error al insertar en RELACION_FACTURAS_RCBOS '|| SQLERRM; 
              RETURN;        
          END;              
        EXCEPTION
          WHEN Others THEN
            mensaje := 'Error al insertar en FCTRAS_SLCTDES '|| SQLERRM;
            RETURN;         
        END;
      END IF;
EXCEPTION
  WHEN others THEN
    Mensaje := SQLERRM;
    Mostrar_Mensaje(SQLERRM, 'I', TRUE);
END;              
