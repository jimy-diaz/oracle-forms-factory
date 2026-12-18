-- fuente: IDVLCIONCNTRTOS_CLEAN.fmt L517-L838 | POST-QUERY (SNA)
DECLARE
	 VLOR_DEUDA    NUMBER;
	 V_USUARIO     NUMBER;
	 V_USRIO       VARCHAR2(30);
	 V_IDENTIFICACION NUMBER;
	 
	 
BEGIN
	BREAK;
 :SNA.DSP_NMBRE_PLZA := TRAER_NOMBRE_POLIZA(:SNA.SNA_NMRO_PLZA);

BEGIN
  SELECT POL_PRS_NMRO_IDNTFCCION
  INTO V_IDENTIFICACION 
  FROM PLZAS
 WHERE POL_NMRO_PLZA = :SNA_NMRO_PLZA;
EXCEPTION 
 	WHEN OTHERS THEN
		 V_IDENTIFICACION := NULL;
END;

BEGIN
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_SNSTRO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                 /* MOD: Value to be validated         */
     ,:SNA.MEAN_ESTDO_SNSTRO    /* MOD: Domain meaning                */
     ,'ESTADO_SINIESTRO'         );  /* IN : Reference codes domain        */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_ESTDO_SNSTRO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  DECLARE
    curr_value VARCHAR2(2) := :SNA.SNA_ESTDO_PGO;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                 /* MOD: Value to be validated         */
     ,:SNA.MEAN_ESTDO_PGO    /* MOD: Domain meaning                */
     ,'ESTADO_SINIESPAGO'         );  /* IN : Reference codes domain        */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SNA.MEAN_ESTDO_PGO := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;

END;


Begin
   Select rvv_vlor
    into :SES_CNON_ARRNDMNTO     
    from Rsgos_Vgntes_Vlres
    where rvv_nmro_item=:SNA_NMRO_ITEM
      and rvv_nmro_plza = :SNA_NMRO_PLZA
      and rvv_clse_plza = :PARAMETER.P_CODIGO_CLASE
      and rvv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
    and   rvv_cncpto_vlor='01';
  Exception when no_data_found Then
   begin
   Select rhv_vlor
    into :SES_CNON_ARRNDMNTO     
    from Rsgos_rcbo_Vlor
    where rhv_nmro_item=:SNA_NMRO_ITEM
      and rhv_nmro_plza = :SNA_NMRO_PLZA
      and rhv_clse_plza = :PARAMETER.P_CODIGO_CLASE
      and rhv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
      and rhv_cncpto_vlor='01'
      and rhv_fcha_mdfccion = (select max(rhv_fcha_mdfccion) from rsgos_rcbo_vlor
				    where rhv_nmro_item=:SNA_NMRO_ITEM
				      and rhv_nmro_plza = :SNA_NMRO_PLZA
				      and rhv_clse_plza = :PARAMETER.P_CODIGO_CLASE
				      and rhv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
				      and rhv_cncpto_vlor='01');
   exception
     when no_data_found then
       :SES_CNON_ARRNDMNTO := 0;
     when others then
            MOSTRAR_MENSAJE('Error seleccionando el canon '||SQLERRM,'E',false);
   end;
     
End;

Begin
   Select rvv_vlor
    into :SES_CTA_ADMNSTRCION      
    from Rsgos_Vgntes_Vlres
    where rvv_nmro_item=:SNA_NMRO_ITEM
      and rvv_nmro_plza = :SNA_NMRO_PLZA
      and rvv_clse_plza = :PARAMETER.P_CODIGO_CLASE
      and rvv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
    and   rvv_cncpto_vlor='02';
  Exception when no_data_found Then
   BEGIN
    Select rhv_vlor
      into :SES_CTA_ADMNSTRCION     
      from Rsgos_rcbo_Vlor
     where rhv_nmro_item=:SNA_NMRO_ITEM
       and rhv_nmro_plza = :SNA_NMRO_PLZA
       and rhv_clse_plza = :PARAMETER.P_CODIGO_CLASE
       and rhv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
       and   rhv_cncpto_vlor='02'
      and rhv_fcha_mdfccion = (select max(rhv_fcha_mdfccion) from rsgos_rcbo_vlor
				    where rhv_nmro_item=:SNA_NMRO_ITEM
				      and rhv_nmro_plza = :SNA_NMRO_PLZA
				      and rhv_clse_plza = :PARAMETER.P_CODIGO_CLASE
				      and rhv_ram_cdgo  = :PARAMETER.P_CODIGO_RAMO
				      and rhv_cncpto_vlor='02');
   EXCEPTION
     WHEN NO_DATA_FOUND THEN
      :SES_CTA_ADMNSTRCION     := 0;
     when others then
            MOSTRAR_MENSAJE('Error seleccionando cuota admon '||SQLERRM,'E',false);
   END;     
End;

DECLARE
V_ARR_NUMERO_SOL   NUMBER(10);

BEGIN

  SELECT SES_FCHA_INGRSO INTO :SES_FCHA_INGRSO
   FROM SLCTDES_ESTDIOS
   WHERE SES_NMRO=:SNA_NMRO_ITEM;
 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     BEGIN 
       SELECT ARR_SES_NMRO INTO V_ARR_NUMERO_SOL
         FROM ARRNDTRIOS
        WHERE ARR_NMRO_SLCTUD = :SNA_NMRO_ITEM;
       IF SQL%FOUND THEN
         SELECT SES_FCHA_INGRSO INTO :SES_FCHA_INGRSO
           FROM SLCTDES_ESTDIOS
          WHERE SES_NMRO=V_ARR_NUMERO_SOL;
       END IF;
     EXCEPTION
       WHEN NO_DATA_FOUND THEN 
          mostrar_mensaje('No se encuentra la solicitud','E',TRUE);
        when others then
            MOSTRAR_MENSAJE('Error en fecha de ingreso '||SQLERRM,'E',false);
     END;
END;

BEGIN
  SELECT RVI_PRS_NMRO_IDNTFCCION, RVI_PRS_TPO_IDNTFCCION, 
         PK_TERCEROS.F_NOMBRES(RVI_PRS_NMRO_IDNTFCCION,RVI_PRS_TPO_IDNTFCCION)PRS_NMBRE 
    INTO :ARR_NMRO_IDNTFCCION,:ARR_TPO_IDNTFCCION,:ARR_NMBRE
    FROM RSGOS_VGNTES
   WHERE RVI_NMRO_ITEM = :SNA_NMRO_ITEM
     AND RVI_NMRO_PLZA = :SNA_NMRO_PLZA
     AND RVI_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
     AND RVI_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO;
 EXCEPTION
   WHEN NO_DATA_FOUND THEN
   BEGIN
    SELECT RIR_NMRO_IDNTFCCION, RIR_TPO_IDNTFCCION, 
           PK_TERCEROS.F_NOMBRES(RIR_NMRO_IDNTFCCION,RIR_TPO_IDNTFCCION)PRS_NMBRE INTO :ARR_NMRO_IDNTFCCION,:ARR_TPO_IDNTFCCION,:ARR_NMBRE
      FROM RSGOS_RCBOS
     WHERE RIR_NMRO_ITEM = :SNA_NMRO_ITEM
       AND RIR_NMRO_PLZA = :SNA_NMRO_PLZA
       AND RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
       AND RIR_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO
       AND RIR_FCHA_MDFCCION = (SELECT MAX(RIR_FCHA_MDFCCION) FROM RSGOS_RCBOS
	 			  WHERE RIR_NMRO_ITEM = :SNA_NMRO_ITEM
				    AND RIR_NMRO_PLZA = :SNA_NMRO_PLZA
			            AND RIR_CLSE_PLZA = :PARAMETER.P_CODIGO_CLASE
                                    AND RIR_RAM_CDGO  = :PARAMETER.P_CODIGO_RAMO);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        BEGIN
          SELECT ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION,
                 PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)PRS_NMBRE 
            INTO :ARR_NMRO_IDNTFCCION,:ARR_TPO_IDNTFCCION,:ARR_NMBRE
            FROM ARRNDTRIOS
           WHERE ARR_SES_NMRO =:SNA_NMRO_ITEM
             AND ARR_TPO_ARRNDTRIO = 'P';
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            BEGIN
              SELECT ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION,PK_TERCEROS.F_NOMBRES(ARR_NMRO_IDNTFCCION,ARR_TPO_IDNTFCCION)PRS_NMBRE 
                INTO :ARR_NMRO_IDNTFCCION,:ARR_TPO_IDNTFCCION,:ARR_NMBRE
                FROM ARRNDTRIOS
               WHERE ARR_SES_NMRO =:SNA_NMRO_ITEM
                 AND ARR_TPO_ARRNDTRIO = 'I';
            EXCEPTION
              WHEN NO_DATA_FOUND THEN
                NULL;
            END;
        END;
      when others then
            MOSTRAR_MENSAJE('Error en personas '||SQLERRM,'E',false);
    END;
END;

BEGIN
  SELECT DI_DIRECCION INTO :DIR_DRCCION
    FROM DIRECCIONES
   WHERE DI_SOLICITUD = :SNA_NMRO_ITEM
     AND DI_TPO_DRCCION = 'R';
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('No tiene dirección de riesgo asociada','E',FALSE);
   when others then
            MOSTRAR_MENSAJE('Error en direcciones '||SQLERRM,'E',false);
END;

/*INFORMAR SI EL CONTRATO ESTA DEVUELTO O DESITIDO Y NO DEJAR HACER NADA*/
IF :SNA.SNA_ESTDO_SNSTRO IN ('03','09')  THEN
  MOSTRAR_MENSAJE('El contrato se encuentra terminado.','E',FALSE);
END IF;
IF :SNA.SNA_ESTDO_SNSTRO = '04'  THEN
  MOSTRAR_MENSAJE('El contrato se encuentra desistido.','E',FALSE);
END IF;

DECLARE
    CLASE_SNSTRO VARCHAR2(2);
BEGIN    
  CLASE_SNSTRO := VALIDA_SIN_RECUP(:SNA_NMRO_SNSTRO);

  BEGIN
    :DEUDA := ROUND(NVL(CONSULTAR_DEUDA_DEV(:SNA_NMRO_ITEM,
                                  :SNA_FCHA_SNSTRO,
                                  CLASE_SNSTRO),0),0);
                           
  EXCEPTION
	  WHEN OTHERS THEN
	    MOSTRAR_MENSAJE('Error en la consulta e la deuda del siniestro.','E',TRUE);
  END;
  IF :DEUDA = 0 THEN
    :TEXTO := 'No hay valores para descontar a la inmobiliaria. ';
  ELSIF :DEUDA < 0 THEN
  	VLOR_DEUDA := :DEUDA * -1;
    :TEXTO := 'El valor a girar a la inmobiliaria es :   ' ||TO_CHAR(VLOR_DEUDA,'999,999,999'); 
  ELSIF :DEUDA > 0 THEN
    :TEXTO := 'El valor a descontar a la inmobiliaria es :   ' ||TO_CHAR(:deuda,'999,999,999');
  END IF;
  

END; 	
BEGIN
  SELECT AMS_CDGO_AMPRO,APR_DSCRPCION, AMS_USRIO
    INTO :AMS_CDGO_AMPRO,:AMS_DSCRPCION, V_USRIO
    FROM AMPROS_SNSTROS,AMPROS_PRDCTO
   WHERE AMS_NMRO_SNSTRO = :SNA_NMRO_SNSTRO
     AND AMS_RAM_CDGO    = :SNA_RAM_CDGO
     AND APR_CDGO_AMPRO  = AMS_CDGO_AMPRO
     AND APR_RAM_CDGO    = :SNA_RAM_CDGO;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    MOSTRAR_MENSAJE('No encuentra registro del amparo de siniestros.','E',TRUE);
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error consultando el amparo.','E',TRUE);
END;

IF :SNA_ESTDO_SNSTRO IN ('01', '02') AND :SNA_ESTDO_PGO = '02' THEN
 MOSTRAR_MENSAJE('Advertencia: El siniestro se encuentra suspendido por:  ' ||F_SSPNDDOS,'I',FALSE);
END IF;

IF V_USRIO = TO_CHAR(V_IDENTIFICACION) THEN
	:USUARIO_INGRESO := 'SIOS';
ELSE
		:USUARIO_INGRESO := V_USRIO;
END IF;

:CND_FCHA_DVLCION := SYSDATE;

BEGIN
  SELECT CN.CND_CDGO_DVLCION,CN.CND_FCHA_DVLCION,CN.CND_TXTO,DVC.DVC_DSCRPCION,CND_USRIO, CND_FCHA_MDFCCION
    INTO :CND_CDGO_DVLCION,:CND_FCHA_DVLCION,:CND_TXTO,:DSP_CND_DSCRPCION,:CND_USRIO, :CND_FCHA_MDFCCION
    FROM DVLCION_CNTRTOS DVC, CNTRTOS_DVLVER CN
   WHERE DVC.DVC_CDGO = CN.CND_CDGO_DVLCION
     AND CN.CND_NMRO_SNSTRO = :SNA_NMRO_SNSTRO;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
		-- G.G.M. 23/04/2012 SE INCLUYE ESTAS ASIGNACIONES POR MANTIS # 6409
	  :CND_CDGO_DVLCION   := NULL;
	  :CND_TXTO           := NULL;
	  :DSP_CND_DSCRPCION  := NULL;
	  :CND_USRIO          := NULL;
	  :CND_FCHA_MDFCCION  := NULL;
	  :NMBRE_USRIO        := NULL;
	  :CND_FCHA_DVLCION := SYSDATE;
	WHEN OTHERS THEN
	  MOSTRAR_MENSAJE('Error consultando los datos de la devolución.  '||sqlerrm,'E',TRUE);
END;

IF :CND_USRIO IS NOT NULL THEN
  BEGIN
	  SELECT USR_NMBRE
	    INTO :NMBRE_USRIO
	    FROM USRIOS
	   WHERE UPPER(USR_CDGO_USRIO) = UPPER(:CND_USRIO)
	     AND ROWNUM = 1;
	  :ES_USRIO_SAI := 'SI'; 
  EXCEPTION
  	WHEN NO_DATA_FOUND THEN
  	  -- MANTIS 65961  GGM. 26/06/2018
  	  -- Se busca al usuario de la novedad en Terceros, antes estaba mostrando a la inmobiliaria. ESTCORE-10289 Holman Sanchez 15/05/2024
    BEGIN
  	 :ES_USRIO_SAI := 'NO';
  	 :NMBRE_USRIO := PK_TERCEROS.F_NOMBRES(:CND_USRIO,'CC');
  	 IF :NMBRE_USRIO IS NULL THEN
  	 	:NMBRE_USRIO := PK_TERCEROS.F_NOMBRES(:CND_USRIO,'NT');
  	 END IF;
 	  EXCEPTION 
		 WHEN OTHERS THEN
		 :NMBRE_USRIO  := NULL;
 	  END;
  END;	
ELSE
	:NMBRE_USRIO := NULL;
END IF;

EXCEPTION
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error en Post-Query. '||sqlerrm,'E',TRUE);
END;
