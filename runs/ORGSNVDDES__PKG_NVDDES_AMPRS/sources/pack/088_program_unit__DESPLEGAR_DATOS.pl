-- fuente: ORGSNVDDES_CLEAN.fmt L7667-L8820 | DESPLEGAR_DATOS
PROCEDURE desplegar_datos IS

  MENSAJE           VARCHAR2(100);
  EXISTE_SOL_VIG    NUMBER;
  TIPO_DIR          VARCHAR2(1);
  MARCA_EXISTE      VARCHAR2(1):= 'S';
  V_VALOR_ASEGURADO	NUMBER;
  V_PRIMA					  NUMBER;
  V_IDENTIFICACION	PLZAS.POL_PRS_NMRO_IDNTFCCION%TYPE;
  V_VLOR_ASGRADO_CLSULA_PENAL NUMBER; 
  V_MENSAJE           VARCHAR2(100);


BEGIN
 :SES_DRCCION := null;
  DECLARE
    CURSOR VALORES IS
      SELECT RVL_CNCPTO_VLOR, VPR_DSCRPCION, RVL_VLOR
        FROM RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
       WHERE RVL_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             RVL_NMRO_ITEM = :SOLICITUD AND
             RVL_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
             RVL_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
             RVL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             RVL_CNCPTO_VLOR = VPR_CDGO
       ORDER BY RVL_CNCPTO_VLOR;
  
    CURSOR CONCEPTOS IS
      SELECT VAR_CNCPTO_VLOR, VPR_DSCRPCION
        FROM VLRES_PRDCTO, VLRES_AMPRO_PRDCTO
       WHERE VAR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VAR_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_CDGO = VAR_CNCPTO_VLOR AND VPR_VLOR_BASE != VPR_CDGO AND
             VPR_TPO_VLOR = 'S'
       ORDER BY VPR_CDGO;
  
    CURSOR VALORES_ANTERIORES IS
      SELECT RAV_CNCPTO_VLOR, VPR_DSCRPCION, RAV_VLOR
        FROM RSGOS_RCBOS_AVLOR, VLRES_PRDCTO
       WHERE RAV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
             RAV_NMRO_ITEM = :SOLICITUD
            --    AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
             AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
             RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             VPR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
             RAV_CNCPTO_VLOR = VPR_CDGO AND
             RAV_FCHA_MDFCCION =
             (SELECT MAX(RAV_FCHA_MDFCCION)
                FROM RSGOS_RCBOS_AVLOR
               WHERE RAV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                     RAV_NMRO_ITEM = :SOLICITUD
                    --               AND RAV_NMRO_PLZA = :SES.SES_NMRO_PLZA
                     AND RAV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                     RAV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                     RAV_CNCPTO_VLOR = VPR_CDGO)
       ORDER BY RAV_CNCPTO_VLOR;
  
    ENTRO       NUMBER;
    CONCEPTO    VARCHAR2(4);
    VALOR       NUMBER(18, 2);
    DESCRIPCION VARCHAR2(50);
    REGISTRO    NUMBER;
    FECHA       DATE;
    SOL_I       NUMBER;
    existe      NUMBER(10);
    EXISTE_SOL  NUMBER(10);
    TIPO_POLIZA VARCHAR2(2);
    TIPO_RIESGO	PLZAS.POL_TPORSGO%TYPE;
    V_LMTE_CBRTRA     NUMBER(5);
    V_LMTE_INDMNZCON  NUMBER(5);
    Si_Convenios      Number := 0;
    EXISTE_POL        number;
    
  
  BEGIN


     Select Count (1)
      Into Si_Convenios
      From Cnv_Radicaciones R, Cnv_Convenio_Particular Cp
     Where R.Solicitud        = :Slc.Solicitud
       And R.Codigo_Convenio  = Cp.Codigo_Convenio
       And Trunc(Nvl(Cp.Vigencia_Fin, Sysdate)) >= Trunc(Sysdate)
       And Cp.Estado   = 'V';
  	 
  	 
  	If Si_Convenios >= 1
  		 Then
  		   Mostrar_Mensaje ('Solicitud Ingresó por Convenio.', 'I', FALSE);
    End If; 
  	 
    BEGIN
      GO_BLOCK('CLSE_PLZAS');
      EXECUTE_QUERY;
      GO_BLOCK('RAV');
      CLEAR_BLOCK;
      GO_BLOCK('SES');
      CLEAR_BLOCK;
      GO_ITEM('SOLICITUD');
      :SES_DRCCION      := NULL;
      :GLOBAL.DIRECCION := NULL;


   
    
      BEGIN
        SELECT SES_NMRO_PLZA,
               SES_DSTNO_INMBLE,
               SES_TPO_INMBLE,
               PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)ARR_NMBRE,
               SES_CNON_ARRNDMNTO,
               SES_CTA_ADMNSTRCION,
               ARR_NMRO_IDNTFCCION,
               ARR_TPO_IDNTFCCION,
               SES_LMTE_CBRTRA,    -- ACTUALIZACION LIMITES DE COBERTURA E INDEMNIZACION 
               SES_LMTE_INDMNZCON,  -- JRIO 16/11/2017		
               /* Req. 17094 */
               -- INICIO
               SES_ESTRATEGIA
               -- FIN
          INTO :SES_NMRO_PLZA,
               :SES_DSTNO_INMBLE,
               :SES_TPO_INMBLE,
               :GLOBAL.INQUILINO,
               :GLOBAL.CANON,
               :GLOBAL.CUOTA,
               :NMRO_IDEN,
               :TIPO_IDEN,
               :LMTE_CBRTRA,
               :LMTE_INDMNZCON,
               /* Req. 17094 */
               -- INICIO
               :SES_ESTRATEGIA
               -- FIN
          FROM SLCTDES_ESTDIOS, DIRECCIONES, ARRNDTRIOS
         WHERE SES_NMRO = ARR_SES_NMRO
           AND SES_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE 
           AND SES_TPO_SLCTUD != 'PR' 
           AND ARR_NMRO_SLCTUD = :SOLICITUD 
           AND DI_SOLICITUD = SES_NMRO 
           AND DI_TPO_DRCCION = 'E';
      
        :GLOBAL.TIPO      := :SES_TPO_INMBLE;
        :GLOBAL.DESTINO   := :SES_DSTNO_INMBLE;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          BEGIN
            SELECT 1
              INTO EXISTE_SOL
              FROM rsgos_vgntes
             WHERE rvi_nmro_item = :SOLICITUD;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT 1
                  INTO EXISTE_SOL
                  FROM rsgos_rcbos
                 WHERE rir_nmro_item = :SOLICITUD and rownum = 1;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  :GLOBAL.INQUILINO := NULL;
                  MARCA_EXISTE := 'N';
                  MOSTRAR_MENSAJE('La solicitud digitada no existe','I',FALSE);
              END;
          END;
        WHEN TOO_MANY_ROWS THEN
          MOSTRAR_MENSAJE('existe más de un registro para desplegar','e',true);
      END;
      
      -- MANTIS 75660 GGM 11/06/2019 SE VALIDA QUE LA POLIZA NO SEA DE LAS QUE TIENE NIT DE LA ASEGURADORA EL LIBERTADOR
      SELECT COUNT(8)
        INTO EXISTE_POL
        FROM PLZAS
       WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA
         AND POL_PRS_NMRO_IDNTFCCION = 860005412;
         
      IF NVL(EXISTE_POL,0) > 0 THEN
      	MOSTRAR_MENSAJE('No puede registrar ninguna novedad, la póliza '||:SES_NMRO_PLZA||'  no se puede utilizar, Verifique.','e',true);
      END IF;
      
      /* MAOR MANUEL ORJUELA ABRIL 13
         INCLUYE LIMITE DE COBERTURA Y LIMITE DE INDEMNIZACION 
      */
      

      
     -- Set_Item_Property('TXT_PRUEBA',VISIBLE,PROPERTY_TRUE);
      
      V_LMTE_CBRTRA     := 0;
      V_LMTE_INDMNZCON  := 0;
      
      /*BEGIN
        BEGIN
        pkg_operacion1.prc_retorna_limites(:SOLICITUD,
                                           V_LMTE_CBRTRA,
                                           V_LMTE_INDMNZCON);   
        EXCEPTION
      	WHEN OTHERS THEN
          V_LMTE_CBRTRA     := 0;
          V_LMTE_INDMNZCON  := 0;
        END; 
        IF NVL(V_LMTE_CBRTRA,0) != 0 THEN
        	 :LMTE_CBRTRA := 'LIMITE COBERTURA : ' || TO_CHAR(V_LMTE_CBRTRA) || ' MESES';
        	 Set_Item_Property('LMTE_CBRTRA',VISIBLE,PROPERTY_TRUE);
        END IF;
        IF NVL(V_LMTE_INDMNZCON,0) != 0 THEN
        	 Set_Item_Property('LMTE_INDMNZCON',VISIBLE,PROPERTY_TRUE);        	
        	 :LMTE_INDMNZCON := 'LIMITE INDEMNIZACION : ' || TO_CHAR(V_LMTE_INDMNZCON) || ' MESES';
        END IF; 
      END; */
      /* FIN MAOR */
      
      

      
      
       
    IF NVL(MARCA_EXISTE,'N') = 'S' THEN 
      BEGIN
      	
    	  SELECT DI_DIVPOL_CODIGO,
   	           DI_DIRECCION,                 
               DI_ESTRTO,                           
               NOM_CIU,
               DI_AREA                
     	    INTO :DIV_PLTCA,
     	         :SES_DRCCION,
     	         :ESTRTO,
               :NOM_CDAD,
               :SES.DI_AREA
          FROM DIRECCIONES,V_DIVISION_POLITICAS
         WHERE DI_SOLICITUD = :SOLICITUD
           AND DI_TPO_DRCCION = 'R'
           AND CODAZZI_CIU = DI_DIVPOL_CODIGO;           
      EXCEPTION
      	WHEN NO_DATA_FOUND THEN
          BEGIN
    	     SELECT DI_DIVPOL_CODIGO,
   	             DI_DIRECCION,                 
                 DI_ESTRTO,                           
                 NOM_CIU,
                 DI_AREA                
     	      INTO :DIV_PLTCA,
     	           :SES_DRCCION,
     	           :ESTRTO,
                 :NOM_CDAD,
                 :SES.DI_AREA
            FROM DIRECCIONES,V_DIVISION_POLITICAS
           WHERE DI_SOLICITUD = :SOLICITUD
             AND DI_TPO_DRCCION = 'E'
             AND CODAZZI_CIU = DI_DIVPOL_CODIGO;
        EXCEPTION
         WHEN NO_DATA_FOUND THEN
			          BEGIN 
			              SELECT D.DI_DIVPOL_CODIGO,D.DI_DIRECCION,D.DI_ESTRTO,C.NOM_CIU,D.DI_AREA
			      	      INTO :DIV_PLTCA,
			                   :SES_DRCCION,
			     	             :ESTRTO,
			                   :NOM_CDAD,
			                   :SES.DI_AREA
			              FROM  ARRNDTRIOS A, DIRECCIONES D, V_DIVISION_POLITICAS C
										WHERE A.ARR_NMRO_SLCTUD = :SOLICITUD
										AND   A.ARR_SES_NMRO    = D.DI_SOLICITUD
										AND   C.CODAZZI_CIU     = D.DI_DIVPOL_CODIGO
										AND   ROWNUM = 1
										ORDER BY D.DI_TPO_DRCCION DESC;
			         EXCEPTION
			         WHEN NO_DATA_FOUND THEN
					           IF :NOVEDADES = 17 AND :PARAMETER.P_CODIGO_MODULO = '2' THEN
						             SHOW_WINDOW('PAGE_8');
						             SHOW_VIEW('CG$PAGE_8');
						             GO_BLOCK('DIR');
						             GO_ITEM('DIR.DI_DIVPOL_CODIGO');
						             IF :DIR.DI_DIRECCION IS NULL AND :DIR.DI_DIVPOL_CODIGO IS NULL THEN
							             	 GO_BLOCK('DIR');
							               GO_ITEM('DIR.DI_DIVPOL_CODIGO');	
							               MOSTRAR_MENSAJE('Debe digitar la dirección del riesgo.','E',true);
						             END IF;
					           ELSE
					             MOSTRAR_MENSAJE('Debe hacer el ingreso de la dirección de riesgo.','E',TRUE);
					           END IF;
			 	        END;   
         WHEN OTHERS THEN
          MOSTRAR_MENSAJE('ERROR AL CONSULTAR LA DIRECCIÓN. '|| SQLERRM,'E',TRUE);
        END;
        	
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('ERROR AL CONSULTAR LA DIRECCIÓN. '|| SQLERRM,'E',TRUE);
      END;
    END IF;  
      
      :GLOBAL.DIRECCION := :SES_DRCCION;
      :DIRECCION2       := :SES_DRCCION;
      
      /* Populate non-base table field to display domain meaning */
      BEGIN
        DECLARE
          curr_value VARCHAR2(2) := :SES_TPO_INMBLE;
        BEGIN
          CGDV$CHK_CHAR_REF_CODES(curr_value /* MOD: Value to be validated              */,
                                  :MEAN_TPO_INMBLE /* MOD: Domain meaning                     */,
                                  'TIPO_INMUEBLE'); /* IN : Reference codes domain             */
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            :MEAN_TPO_INMBLE := NULL;
          WHEN OTHERS THEN
            CGTE$OTHER_EXCEPTIONS;
        END;
      END;
    
      /* CGDV$POPULATE_MEANING */
      /* Populate non-base table field to display domain meaning */
      BEGIN
        DECLARE
          curr_value VARCHAR2(2) := :SES_DSTNO_INMBLE;
        BEGIN
          CGDV$CHK_CHAR_REF_CODES(curr_value /* MOD: Value to be validated              */,
                                  :MEAN_DSTNO_INMBLE /* MOD: Domain meaning                     */,
                                  'DESTINO_INMUEBLE'); /* IN : Reference codes domain             */
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            :MEAN_DSTNO_INMBLE := NULL;
          WHEN OTHERS THEN
            CGTE$OTHER_EXCEPTIONS;
        END;
      END;
    
      /* TRAER EL INQUILINO VIGENTE*/
      BEGIN
        IF :NOVEDADES = '01' THEN
          :SES_INQUILINO := :global.inquilino;
        END IF;
        SELECT RVI_PRS_NMRO_IDNTFCCION,
               RVI_PRS_TPO_IDNTFCCION,
               PK_TERCEROS.F_NOMBRES(RVI_PRS_NMRO_IDNTFCCION,RVI_PRS_TPO_IDNTFCCION)PRS_NMBRE,
               RVI_NMRO_PLZA,
               RVI_FCHA_DSDE_ACTUAL
          INTO :NMRO_IDEN,
               :TIPO_IDEN,
               :SES_INQUILINO,
               :SES_NMRO_PLZA,
               :SES_FCHA_INGRSO
          FROM RSGOS_VGNTES
         WHERE RVI_NMRO_ITEM = :SOLICITUD
                AND RVI_NMRO_PLZA           = :SES_NMRO_PLZA
               AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        BEGIN
          SELECT DI_DIRECCION,
                 DI_AREA
            INTO :SES_DRCCION,
                 :SES.DI_AREA
            FROM DIRECCIONES
           WHERE DI_SOLICITUD = :SOLICITUD
             AND DI_TPO_DRCCION = 'R';
          :DIRECCION2 := :SES_DRCCION;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            null;
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('ERROR EN DIRECION' || SQLERRM, 'E', FALSE);
        END;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          IF :NOVEDADES != '01' THEN
            --     MOSTRAR_MENSAJE('entra a novedades <> 01'||SQLERRM,'E',FALSE);
            BEGIN
              SELECT RIR_NMRO_PLZA,
                     RIR_NMRO_IDNTFCCION,
                     RIR_TPO_IDNTFCCION,
                     PK_TERCEROS.F_NOMBRES(RIR_NMRO_IDNTFCCION,RIR_TPO_IDNTFCCION)PRS_NMBRE,
                     RIR_FCHA_DSDE_ACTUAL
                INTO :SES_NMRO_PLZA,
                     :NMRO_IDEN,
                     :TIPO_IDEN,
                     :SES_INQUILINO,
                     :SES_FCHA_INGRSO
                FROM RSGOS_RCBOS, PRSNAS
               WHERE RIR_NMRO_ITEM = :SOLICITUD AND
                     RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                     RIR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                     RIR_NMRO_IDNTFCCION = PRS_NMRO_IDNTFCCION AND
                     RIR_TPO_IDNTFCCION = PRS_TPO_IDNTFCCION AND
                     RIR_FCHA_MDFCCION =
                     (SELECT MAX(RIR_FCHA_MDFCCION)
                        FROM RSGOS_RCBOS
                       WHERE RIR_NMRO_ITEM = :SOLICITUD AND
                             RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                             RIR_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO);
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                :SES_INQUILINO := :GLOBAL.INQUILINO;
            END;
          ELSE
            :SES_INQUILINO := :global.inquilino;
          END IF;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('La solicitud se encuentra asegurada con dos pólizas diferentes ' ||SQLERRM,'E',TRUE);
      END;

      IF :SES_NMRO_PLZA IS NOT NULL THEN
        BEGIN
          SELECT POL_ESTADO_PLZA, POL_TPOPLZA,POL_TPORSGO,POL_ASSTNCIA
            INTO :ESTADO_POLIZA, TIPO_POLIZA,TIPO_RIESGO,:ASISTENCIA
            FROM PLZAS
           WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND
                 POL_SUC_CDGO = :PARAMETER.P_CODIGO_SUCURSAL AND
                 POL_SUC_CIA_CDGO = :PARAMETER.P_CODIGO_COMPAÑIA AND
                 POL_TPOPLZA = 'C';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            MOSTRAR_MENSAJE('La póliza de la solicitud pertenece a otra sucursal.','I',true);
        END;
      END IF;
      IF TIPO_POLIZA = 'I' THEN
        MOSTRAR_MENSAJE('La póliza de la solicitud dada es Individual no puede grabar la novedad.','E',TRUE);
      END IF;
      
      IF TIPO_RIESGO = 'CUM' THEN
      	MOSTRAR_MENSAJE('La póliza de la solicitud dada es de Garantía 820 no puede grabar la novedad.','E',TRUE);
      END IF;
    
     IF :AMP.APR_CDGO_AMPRO = '01' THEN
      /* TRAE LA FECHA DE INGRESO DEL AMPARO - CANON */
      BEGIN
        --     MOSTRAR_MENSAJE('entra al select de rsgos_vgntes'||SQLERRM,'E',FALSE);
        -- se quita de la consulta la tabla de RSGOS_VGNTES_NVLOR porque todos los registros no estan en esta tabla  G.G.M. 08/06/2011
        SELECT min(RIVN_FCHA_NVDAD)
          INTO :SES_FCHA_INGRSO
          FROM RSGOS_VGNTES_NVDDES  --, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD AND
               RIVN_NMRO_PLZA = :SES_NMRO_PLZA AND
               RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
              /* RVNV_NMRO_ITEM = :SOLICITUD AND
               RVNV_NMRO_PLZA = :SES_NMRO_PLZA AND
               RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RVNV_CNCPTO_VLOR = '01' AND
               RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;*/
      
        --EXCEPTION
        --   WHEN NO_DATA_FOUND THEN
        IF :SES_FCHA_INGRSO IS NULL THEN
          BEGIN
            --         MOSTRAR_MENSAJE('ENTRA AL SELECT DE RSGOS_RCBOS'||SQLERRM,'E',FALSE);
            SELECT MIN(REN_FCHA_NVDAD)
              INTO :SES_FCHA_INGRSO
              FROM RSGOS_RCBOS_NVDAD  --, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN_NMRO_ITEM = :SOLICITUD AND
                   REN_NMRO_PLZA = :SES_NMRO_PLZA AND
                   REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
                  /* RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   RNV_NMRO_ITEM = :SOLICITUD AND
                   RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   RNV_CNCPTO_VLOR = '01'
                  --  AND RNV_FCHA_NVDAD     = REN_FCHA_NVDAD
                   AND RNV_NMRO_CRTFCDO = REN_NMRO_CRTFCDO;*/
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT RVI_FCHA_DSDE_ACTUAL
                  INTO :SES_FCHA_INGRSO
                  FROM RSGOS_VGNTES
                 WHERE RVI_NMRO_ITEM = :SOLICITUD AND
                       RVI_NMRO_PLZA = :SES_NMRO_PLZA AND
                       RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('No ENCONTRO NADA' || SQLERRM,'E',FALSE);
                  :SES_FCHA_INGRSO := null;
              END;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon1. ' ||SQLERRM,'E',TRUE);
          END;
          --    WHEN OTHERS THEN
          --    MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon2. '||SQLERRM,'E',TRUE);
        end if;
      END;
    
      /* TRAE LA FECHA DE INGRESO DEL AMPARO - CUOTA */
      BEGIN
        SELECT max(RIVN_FCHA_NVDAD)
          INTO :SES_FCHA_INGRSO_CUOTA
          FROM RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD AND
               RIVN_NMRO_PLZA = :SES_NMRO_PLZA AND
               RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO AND
               RVNV_NMRO_ITEM = :SOLICITUD AND
               RVNV_NMRO_PLZA = :SES_NMRO_PLZA AND
               RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RVNV_CNCPTO_VLOR = '02' AND
               RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          BEGIN
            SELECT MAX(REN_FCHA_NVDAD)
              INTO :SES_FCHA_INGRSO_CUOTA
              FROM RSGOS_RCBOS_NVDAD
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN_NMRO_ITEM = :SOLICITUD AND
                   REN_NMRO_PLZA = :SES_NMRO_PLZA AND
                   REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO;
            --            AND RNV_CDGO_AMPRO     = :AMP.APR_CDGO_AMPRO        
            --            AND RNV_NMRO_ITEM      = :SOLICITUD
            --            AND RNV_NMRO_PLZA      = :SES.SES_NMRO_PLZA
            --            AND RNV_CLSE_PLZA      = ::PARAMETER.P_CODIGO_CLASE
            --            AND RNV_RAM_CDGO       = :PARAMETER.P_CODIGO_RAMO
            --            AND RNV_CNCPTO_VLOR    = '02'
            --            AND TRUNC(RNV_FCHA_NVDAD)     = TRUNC(REN_FCHA_NVDAD);
            --            AND RNV_NMRO_CRTFCDO   = REN_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              :SES_FCHA_INGRSO_CUOTA := null;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso cuota...... ','E',TRUE);
          END;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error1 al extraer la fecha de ingreso cuota. ' ||sqlerrm,'E',TRUE);
      END;
    
      -- Trae la fecha de Aumento
      BEGIN
        DECLARE
          CURSOR FECHAS IS
            SELECT REN_FCHA_NVDAD
              FROM RSGOS_RCBOS_NVDAD REN
             WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN.REN_NMRO_ITEM = :SOLICITUD AND
                   REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN.REN_FCHA_NVDAD =
                   (SELECT MAX(REN_FCHA_NVDAD)
                      FROM RSGOS_RCBOS_NVDAD
                     WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                           REN_NMRO_ITEM = :SOLICITUD AND
                           REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                           REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                           REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                           REN_TPO_NVDAD = '04') AND
                   REN.REN_TPO_NVDAD = '04';
        BEGIN
          OPEN FECHAS;
          FETCH FECHAS
            INTO :FCHA_AUMENTO;
          CLOSE FECHAS;
        END;
      END;
    
      -- fin de la fecha de Aumento
    
      -- Trae la fecha de retiro Canon
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION
          INTO :REN_FCHA_NVDAD, :POLIZA_RETIRO, :PERIODO_RETIRO
          FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
         WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND REN.REN_NMRO_ITEM = :SOLICITUD
           AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
           AND REN.REN_NMRO_PLZA > 0
           AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RNV_NMRO_ITEM = :SOLICITUD
           AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
           AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RNV_CNCPTO_VLOR = '01'
           AND TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD)
           AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
           AND REN.REN_FCHA_NVDAD =
               (SELECT MAX(REN_FCHA_NVDAD)
                  FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
                 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND REN_NMRO_ITEM = :SOLICITUD
                   AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND REN.REN_NMRO_PLZA > 0
                   AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND REN_TPO_NVDAD = '02'
                   AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
                   AND RNV_NMRO_ITEM = :SOLICITUD
                   AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
                   AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                   AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
                   AND RNV_CNCPTO_VLOR = '01'
                   AND TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD)
                   AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
           AND REN.REN_TPO_NVDAD = '02'
         GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          :REN_FCHA_NVDAD := NULL;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm,'E',TRUE);
      END;
      
    
    	  :GLOBAL.FECHA_RETIRO_BASICO :=  :REN_FCHA_NVDAD;
    	  
  
  -- Trae la fecha de retiro Cuota
  BEGIN
    --mostrar_mensaje(:AMP.APR_CDGO_AMPRO,'e',false);
    SELECT MIN(REN_FCHA_NVDAD)
      INTO :REN_FCHA_NVDAD_CUOTA
      FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
     WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND REN.REN_NMRO_ITEM = :SOLICITUD
       AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RNV_NMRO_ITEM = :SOLICITUD
       AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CNCPTO_VLOR = '02'
       AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
       AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
       AND REN.REN_FCHA_NVDAD =
           (SELECT MIN(REN_FCHA_NVDAD)
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND REN.REN_NMRO_PLZA > 0
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = '02'
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND RNV_CNCPTO_VLOR = '02'
               AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
       AND REN.REN_TPO_NVDAD = '02';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :REN_FCHA_NVDAD := NULL;
    WHEN OTHERS THEN
      MENSAJE := 'Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm;
      NULL;
  END;
   else
      --:SES_FCHA_INGRSO := NULL;
      /* TRAE LA FECHA DE INGRESO DEL AMPARO ADICIONAL */
      BEGIN
        --     MOSTRAR_MENSAJE('entra al select de rsgos_vgntes'||SQLERRM,'E',FALSE);
        SELECT MIN(RIVN_FCHA_NVDAD)
          INTO :FECHA_INGRESO_ADICIONAL
          FROM RSGOS_VGNTES_NVDDES, RSGOS_VGNTES_NVLOR
         WHERE RIVN_NMRO_ITEM = :SOLICITUD
           AND RIVN_NMRO_PLZA = :SES_NMRO_PLZA
           AND RIVN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RIVN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RIVN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           AND RIVN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO
           AND RVNV_NMRO_ITEM = :SOLICITUD
           AND RVNV_NMRO_PLZA = :SES_NMRO_PLZA
           AND RVNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
           AND RVNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
           AND RVNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
           --RVNV_CNCPTO_VLOR = '01' 
           AND RVNV_FCHA_NVDAD = RIVN_FCHA_NVDAD;
      
        --EXCEPTION
        --   WHEN NO_DATA_FOUND THEN
        IF :FECHA_INGRESO_ADICIONAL IS NULL THEN
          BEGIN
            --         MOSTRAR_MENSAJE('ENTRA AL SELECT DE RSGOS_RCBOS'||SQLERRM,'E',FALSE);
            SELECT MIN(REN_FCHA_NVDAD)
              INTO :FECHA_INGRESO_ADICIONAL
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES_NMRO_PLZA
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = :GLOBAL.NOVEDAD_INGRESO
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               -- AND RNV_CNCPTO_VLOR = '01'
               -- AND RNV_FCHA_NVDAD  = REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN_NMRO_CRTFCDO;
          EXCEPTION
            WHEN NO_DATA_FOUND THEN
              BEGIN
                SELECT RVI_FCHA_DSDE_ACTUAL
                  INTO :SES_FCHA_INGRSO
                  FROM RSGOS_VGNTES
                 WHERE RVI_NMRO_ITEM = :SOLICITUD 
                   AND RVI_NMRO_PLZA = :SES_NMRO_PLZA 
                   AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE 
                   AND RVI_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  MOSTRAR_MENSAJE('No ENCONTRO NADA' || SQLERRM,'E',FALSE);
                  :SES_FCHA_INGRSO := null;
              END;
            WHEN OTHERS THEN
              MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon1. ' ||SQLERRM,'E',TRUE);
          END;
          --    WHEN OTHERS THEN
          --    MOSTRAR_MENSAJE('Error al extraer la fecha de ingreso canon2. '||SQLERRM,'E',TRUE);
        end if;
      END;
    
      
      -- Trae la fecha de Aumento
      BEGIN
        DECLARE
          CURSOR FECHAS IS
            SELECT REN_FCHA_NVDAD
              FROM RSGOS_RCBOS_NVDAD REN
             WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                   REN.REN_NMRO_ITEM = :SOLICITUD AND
                   REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                   REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                   REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                   REN.REN_FCHA_NVDAD =
                   (SELECT MAX(REN_FCHA_NVDAD)
                      FROM RSGOS_RCBOS_NVDAD
                     WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                           REN_NMRO_ITEM = :SOLICITUD AND
                           REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                           REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                           REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                           REN_TPO_NVDAD = '04') AND
                   REN.REN_TPO_NVDAD = '04';
        BEGIN
          OPEN FECHAS;
          FETCH FECHAS
            INTO :FECHA_AUMENTO_ADICIONAL;
          CLOSE FECHAS;
        END;
      END;
    
      -- fin de la fecha de Aumento
    
      -- Trae la fecha de retiro AMPARO ADICIONAL
      BEGIN
        SELECT MAX(REN_FCHA_NVDAD), REN_NMRO_PLZA, REN_FCHA_MDFCCION
          INTO :FECHA_RETIRO_ADICIONAL, :POLIZA_RETIRO, :PERIODO_RETIRO
          FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
         WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               REN.REN_NMRO_ITEM = :SOLICITUD AND
               REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
               REN.REN_NMRO_PLZA > 0 AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
               RNV_NMRO_ITEM = :SOLICITUD AND
               RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
               RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
               RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
               --RNV_CNCPTO_VLOR = '01' AND
               TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD) AND
               RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO AND
               REN.REN_FCHA_NVDAD =
               (SELECT MAX(REN_FCHA_NVDAD)
                  FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
                 WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                       REN_NMRO_ITEM = :SOLICITUD AND
                       REN_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                       REN.REN_NMRO_PLZA > 0 AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                       REN_TPO_NVDAD = '02' AND
                       RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO AND
                       RNV_NMRO_ITEM = :SOLICITUD AND
                       RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA AND
                       RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE AND
                       RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO AND
                       --RNV_CNCPTO_VLOR = '01' AND
                       TRUNC(RNV_FCHA_NVDAD) = TRUNC(REN.REN_FCHA_NVDAD) AND
                       RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO) AND
               REN.REN_TPO_NVDAD = '02'
         GROUP BY REN_NMRO_PLZA, REN_FCHA_MDFCCION;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          :REN_FCHA_NVDAD := NULL;
        WHEN OTHERS THEN
          MOSTRAR_MENSAJE('Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm,'E',TRUE);
      END;   	
   end if;
         
      IF :SES_NMRO_PLZA IS NOT NULL THEN
        BEGIN
          SELECT POL_PRS_NMRO_IDNTFCCION,PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION)POL_PRS_NMBRE, POL_ESTADO_PLZA
            INTO V_IDENTIFICACION,:NOMBRE_POLIZA, :ESTADO_POLIZA
            FROM PLZAS
           WHERE POL_NMRO_PLZA = :SES_NMRO_PLZA AND
                 POL_CDGO_CLSE = :PARAMETER.P_CODIGO_CLASE AND
                 POL_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            MOSTRAR_MENSAJE('No encuentra el nombre de la póliza de la solicitud.','E',FALSE);
          WHEN OTHERS THEN
            MOSTRAR_MENSAJE('Error consultando el nombre de la póliza de la solicitud.' ||sqlerrm,'E',FALSE);
        END;
      END IF;
      FECHA           := TRAER_FECHA(:SES_NMRO_PLZA,
                                     :PARAMETER.P_CODIGO_RAMO,
                                     :PARAMETER.P_CODIGO_CLASE,
                                     MENSAJE);
      :GLOBAL.PERIODO := to_char(fecha, 'MMYYYY');
      --mostrar_mensaje(to_char(fecha),'e',false);
    
      IF MENSAJE IS NOT NULL THEN
        MOSTRAR_MENSAJE(MENSAJE, 'E', TRUE);
      END IF;
      IF :SES_NMRO_PLZA IS NOT NULL THEN
        OPEN VALORES;
        ENTRO := 0;
        LOOP
          FETCH VALORES
            INTO CONCEPTO, DESCRIPCION, VALOR;
          IF VALORES%NOTFOUND THEN
            IF ENTRO = 0 THEN
              GO_BLOCK('RAV');
              OPEN VALORES_ANTERIORES;
              LOOP
                FETCH VALORES_ANTERIORES
                  INTO CONCEPTO, DESCRIPCION, VALOR;
                IF VALORES_ANTERIORES%NOTFOUND THEN
                     CLEAR_RECORD;
                  IF ENTRO = 0 THEN
                    GO_BLOCK('RAV');
                    OPEN CONCEPTOS;
                    REGISTRO := 1;
                    LOOP
                      FETCH CONCEPTOS
                        INTO :RVL_CNCPTO_VLOR, :MEAN_DSP_CNCPTO;                       
                      IF CONCEPTOS%NOTFOUND THEN
                        CLEAR_RECORD;

                        IF ENTRO = 0 THEN
                          IF :AMP.APR_CDGO_AMPRO = '01' THEN
                            GO_BLOCK('RAV');
                            GO_RECORD('1');
                            :RVL_VLOR    := 0;
                            :NUEVO_VALOR := :GLOBAL.CANON;
                            :FECHA_NVDAD := FECHA;
                            NEXT_RECORD;
                            :RVL_VLOR    := 0;
                            :NUEVO_VALOR := :GLOBAL.CUOTA;
                            :FECHA_NVDAD := FECHA;
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                                 -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                           END IF;
                          ELSE

                          	:RVL_VLOR    := 0;
                          	-- SE VERIFICA SI EL AMPARO PERMITE O NO MODIFICAR VALORES. 
                          	-- SI EL AMPARO NO LO PERMITE DEBE TRAER LOS VALORES DE LAS FUNCIONES 
                          	-- DADAS. SPPC. 26/09/2012.
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                              :NUEVO_VALOR := 0;
                                 -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		
                          		
                          		BEGIN
                          		  PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA);                          		                          		  
                          		  :NUEVO_VALOR    := V_VALOR_ASEGURADO;
                          		  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
                          		EXCEPTION
                          			 WHEN OTHERS THEN
                          			   MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
                          		END;                        		                 		
                          		
                          	END IF;
                            :FECHA_NVDAD := FECHA;
                          END IF; -- AMPARO = 01                                            	
                      	
                        END IF;-- ENTRO := 0;
                        EXIT;
                      ELSE
                          	:RVL_VLOR    := 0;
                          	-- SE VERIFICA SI EL AMPARO PERMITE O NO MODIFICAR VALORES. 
                          	--- SI EL AMPARO NO LO PERMITE DEBE TRAER LOS VALORES DE LAS FUNCIONES 
                          	-- DADAS. SPPC. 26/09/2012.
                          	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                              :NUEVO_VALOR := 0;
                              SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                          	ELSE
                          		BEGIN
                          		  PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA(:PARAMETER.P_CODIGO_RAMO,:AMP.APR_CDGO_AMPRO,V_IDENTIFICACION,:SOLICITUD,:RVL_CNCPTO_VLOR,V_VALOR_ASEGURADO,V_PRIMA);                          		
                          		  :NUEVO_VALOR    := V_VALOR_ASEGURADO;
                          		  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
                          		EXCEPTION
                          			 WHEN OTHERS THEN
                          			   MOSTRAR_MENSAJE(SQLERRM,'E',TRUE);
                          		END;
                          	END IF;                      	
                        :FECHA_NVDAD := FECHA;
                        NEXT_RECORD;
                        REGISTRO := REGISTRO + 1;
                      END IF;
                	END LOOP;
                	--CLOSE CONCEPTOS;
                /*ELSE
                    EXIT;*/
              	END IF;
              	EXIT;
              ELSE
                  GO_BLOCK('RAV');
                  LOOP
                    IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                      :RVL_CNCPTO_VLOR := CONCEPTO;
                      :MEAN_DSP_CNCPTO := DESCRIPCION;
                      :RVL_VLOR        := 0;
                      :NUEVO_VALOR     := VALOR;
                      :FECHA_NVDAD     := FECHA;
                     	IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                         -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                         SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                     	ELSE
                      		SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                      END IF;                 
                      EXIT;
                    END IF;
                    :FECHA_NVDAD := FECHA;
                    NEXT_RECORD;
                  END LOOP;
                  ENTRO        := 1;
                  :FECHA_NVDAD := FECHA;
                  NEXT_RECORD;
                END IF;
              END LOOP;
              --CLOSE VALORES_ANTERIORES;
              GO_ITEM('SOLICITUD');
            --ELSE
              --EXIT;
            END IF;
            EXIT;
          ELSE
            GO_BLOCK('RAV');
            LOOP
              IF :SYSTEM.LAST_RECORD = 'TRUE' THEN
                :RVL_CNCPTO_VLOR := CONCEPTO;
                :MEAN_DSP_CNCPTO := DESCRIPCION;
                :RVL_VLOR        := VALOR;
                :FECHA_NVDAD     := FECHA;
                IF NVL(:AMP.APR_MDFCA_VLRES,'N') = 'S' THEN                              
                  -- SI EL AMPARO TIEN PARAMETRIZADO NO CAMBIAR VALORES ASEGURADOS EN LOS CONCEPTOS. SPPC. 28/09/2012.
                  SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                ELSE
                	SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_TRUE);
                END IF;                                 
                EXIT;
              END IF;
              :FECHA_NVDAD := FECHA;
              NEXT_RECORD;
            END LOOP;
            ENTRO        := 1;
            :FECHA_NVDAD := FECHA;
            NEXT_RECORD;
          END IF;
        END LOOP;
        CLOSE VALORES;
      END IF;
    END;
  END;
  --CLEAR_RECORD;
  GO_BLOCK('RAV');
  GO_RECORD('1');
  
      -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-2 - INGRESO DE CLAUSULA PENAL SAI
  -- %author Ing. Luis Felipe Santander - lsantander@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 09/09/2022 - Felipe Santander (Asesoftware) - 1.0   - Calculo del valor asegurado para el Amparo 13 - Clausula Penal
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
  GO_BLOCK('RAV');
  FIRST_RECORD;
	
	LOOP
			IF :AMP.APR_CDGO_AMPRO = '13' THEN
				V_VLOR_ASGRADO_CLSULA_PENAL := 0;
			
			  IF :SES_DSTNO_INMBLE = 'C' AND :AMP.APR_CDGO_AMPRO = 13 AND :NOVEDADES = '01' THEN
			   SET_ITEM_PROPERTY('SLC.CHK_IVA',VISIBLE,PROPERTY_TRUE);
			   SET_ITEM_PROPERTY('SLC.CHK_IVA',ENABLED,PROPERTY_TRUE);
				END IF; 
				
				PKG_OPERACION.PRC_CALC_VLOR_ASGDO_CLSLA_PENL(:AMP.APR_CDGO_AMPRO,
				                                             :SES_DSTNO_INMBLE,
				                                             :SLC.CHK_IVA,
				                                             :SOLICITUD,
				                                             :PARAMETER.P_CODIGO_RAMO,
				                                             V_VALOR_ASEGURADO,
				                                             V_MENSAJE);       
			                               
					
				  :NUEVO_VALOR := V_VALOR_ASEGURADO;
					V_VLOR_ASGRADO_CLSULA_PENAL := V_VALOR_ASEGURADO;
					SET_ITEM_PROPERTY('RAV.NUEVO_VALOR',ENABLED,PROPERTY_FALSE);
		
			END IF;
			
	EXIT WHEN :SYSTEM.LAST_RECORD = 'TRUE';
	  NEXT_RECORD;   		  			
	END LOOP;	
	
	GO_BLOCK('RAV');
	FIRST_RECORD;
    -- ================================================================================================================================================================
  -- ================================================================================================================================================================


  -- Trae la fecha de retiro Cuota
  BEGIN
    --mostrar_mensaje(:AMP.APR_CDGO_AMPRO,'e',false);
    SELECT MIN(REN_FCHA_NVDAD)
      INTO :REN_FCHA_NVDAD_CUOTA
      FROM RSGOS_RCBOS_NVDAD REN, RSGOS_RCBOS_NVLOR
     WHERE REN.REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND REN.REN_NMRO_ITEM = :SOLICITUD
       AND REN.REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND REN.REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND REN.REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
       AND RNV_NMRO_ITEM = :SOLICITUD
       AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
       AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
       AND RNV_CNCPTO_VLOR = '02'
       AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
       AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO
       AND REN.REN_FCHA_NVDAD =
           (SELECT MIN(REN_FCHA_NVDAD)
              FROM RSGOS_RCBOS_NVDAD, RSGOS_RCBOS_NVLOR
             WHERE REN_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND REN_NMRO_ITEM = :SOLICITUD
               AND REN_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND REN.REN_NMRO_PLZA > 0
               AND REN_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND REN_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND REN_TPO_NVDAD = '02'
               AND RNV_CDGO_AMPRO = :AMP.APR_CDGO_AMPRO
               AND RNV_NMRO_ITEM = :SOLICITUD
               AND RNV_NMRO_PLZA = :SES.SES_NMRO_PLZA
               AND RNV_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
               AND RNV_RAM_CDGO = :PARAMETER.P_CODIGO_RAMO
               AND RNV_CNCPTO_VLOR = '02'
               AND RNV_FCHA_NVDAD = REN.REN_FCHA_NVDAD
               AND RNV_NMRO_CRTFCDO = REN.REN_NMRO_CRTFCDO)
       AND REN.REN_TPO_NVDAD = '02';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :REN_FCHA_NVDAD := NULL;
    WHEN OTHERS THEN
      MENSAJE := 'Error al extraer la fecha de retiro de la solicitud.' ||sqlerrm;
      NULL;
  END;
   	 if :ses_drccion is null then 
 	 BEGIN
 	 	   SELECT DI_DIRECCION,
              DI_AREA
 	 	     INTO :SES_DRCCION,
              :SES.DI_AREA 
 	 	   FROM DIRECCIONES
 	 	   WHERE DI_SOLICITUD = :SES_NMRO
 	 	     AND DI_TPO_DRCCION = 'R';
 	 EXCEPTION WHEN OTHERS THEN 
 	 	:SES_DRCCION := NULL;
     END;
   END IF;
   
   -- VALOR ASEGURADO DE HOGAR
   BEGIN
     SELECT APR_CDGO_AMPRO
       INTO :AMPARO_HOGAR
       FROM AMPROS_PRDCTO
      WHERE APR_TRFCION_EXTRNA = 'S';
   EXCEPTION
     WHEN OTHERS THEN
       MOSTRAR_MENSAJE('Error en consulta del amparo..'||SQLERRM,'E', TRUE);
   END;
   
   BEGIN
     SELECT RVL_VLOR
       INTO :ASEGURADO_HOGAR_ANT
       FROM RSGOS_VGNTES_AVLOR
      WHERE RVL_CDGO_AMPRO  = :AMPARO_HOGAR
        AND RVL_RAM_CDGO    = :PARAMETER.P_CODIGO_RAMO
        AND RVL_NMRO_ITEM   = :SOLICITUD
        AND RVL_CLSE_PLZA   = :PARAMETER.P_CODIGO_CLASE
        AND RVL_VLOR > 0;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :ASEGURADO_HOGAR_ANT := 0;
    WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error al consultar el Valor Asegurado  ' ||SQLERRM,'E',TRUE);
  END;
  
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------  
  -- Proyecto GD527 - Clausula Penal
  -- Historia de Usuario GD527-263 - AUMENTOS SAI
  -- %author Ing. Darwin Serrano - dserrano@asesoftware.com
  --
  -- Fecha      - Autor                       - Rev.  - Cambios
  -- ---------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- 10/02/2023 - Darwin Serrano (Asesoftware) - 1.0   - Inhabilitar los campos Limite de cobertura y Limite de indemnización cuando la novedad sea AUMENTO DE VALOR ASEGURADO
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
 
  
  IF :GLOBAL.NOVEDAD_AUMENTO = '04' THEN
   SET_ITEM_PROPERTY('SES.LMTE_CBRTRA',ENABLED,PROPERTY_FALSE);
   SET_ITEM_PROPERTY('SES.LMTE_INDMNZCON',ENABLED,PROPERTY_FALSE);
  ELSE
   SET_ITEM_PROPERTY('SES.LMTE_CBRTRA',ENABLED,PROPERTY_TRUE);
   SET_ITEM_PROPERTY('SES.LMTE_INDMNZCON',ENABLED,PROPERTY_TRUE);
  END IF; 
  -- ================================================================================================================================================================
  -- ================================================================================================================================================================
 
END;
