-- fuente: ARGSTROADCNAL_M_CLEAN.fmt L1704-L1833 | POST-QUERY (SES)
DECLARE
   Numero  NUMBER;

BEGIN
   IF NVL(:Numero_recibo,0) <= 0   THEN
   	   begin
   	    delete from rcbos_cja_nrcion 
   	    where  RCN_SUC_CDGO   = :PARAMETER.P_CODIGO_SUCURSAL 
   	      and  RCN_USRIO      = user;
   	      if sql%notfound then
   	      	 null;
   	      end if;
   	      exception when others then 
   	      	    null;
   	    end;
        NUMERACIONR.TRAE_SECUENCIA(:PARAMETER.P_CODIGO_COMPAÑIA, :PARAMETER.P_CODIGO_SUCURSAL,
                                  'Recibo Caja', :GLOBAL.SEQ_INVESA, Numero);

        :Numero_recibo := numero;
   END IF;
EXCEPTION
WHEN OTHERS THEN
   Mostrar_mensaje('ERROR TOMANDO NUMERACION ASEGURADORA. ' || SQLERRM,'I',TRUE);
END;


SELECT SYSDATE INTO :FECHA FROM DUAL;
/* Populate non-base table field to display domain meaning */

BEGIN
  DECLARE
    curr_value VARCHAR2(1) := :SES.SES_DSTNO_INMBLE;
  BEGIN
    CGDV$CHK_CHAR_REF_CODES(
      curr_value                    /* MOD: Value to be validated      */
     ,:SES.MEAN_SES_DSTNO_INMBLE    /* MOD: Domain meaning             */
     ,'DESTINO_INMUEBLE'        );  /* IN : Reference codes domain     */
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      :SES.MEAN_SES_DSTNO_INMBLE := NULL;
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
  
END;

BEGIN
	SELECT DESCRIPCION
	  INTO :MEAN_SES_TPO_INMBLE
    FROM V_TIPO_INMUEBLE
   WHERE VALOR = :SES_DSTNO_INMBLE
     AND CODIGO = :SES_TPO_INMBLE;
EXCEPTION 
   WHEN OTHERS THEN
      MOSTRAR_MENSAJE('Error en la consulta del tipo de inmuble ....','E',TRUE);
END;


BEGIN
  SELECT PK_TERCEROS.F_NOMBRES(POL_PRS_NMRO_IDNTFCCION,POL_PRS_TPO_IDNTFCCION),POL_ESTADO_PLZA ,NVL(POL_FCTRA_MNSUAL,'N')
    INTO :DSP_PLZA,:ESTADO,:POLIZA_MENSUAL
    FROM PLZAS
   WHERE POL_NMRO_PLZA=:SES.SES_NMRO_PLZA
     AND POL_CDGO_CLSE= :PARAMETER.P_CODIGO_CLASE
     and POL_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO; 

  EXCEPTION 
   WHEN NO_DATA_FOUND THEN
      MOSTRAR_MENSAJE('La póliza digitada no existe.','E',TRUE);
	
END;

DECLARE 
   C NUMBER(4):= 0;
   REFERENCIA VARCHAR2(60);
BEGIN
    BEGIN
       SELECT COUNT(8) INTO C 
         FROM RSGOS_VGNTES
        WHERE RVI_NMRO_ITEM  = :SES_NMRO
          AND RVI_CLSE_PLZA= :PARAMETER.P_CODIGO_CLASE
          and RVI_RAM_CDGO= :PARAMETER.P_CODIGO_RAMO;
       EXCEPTION 
          WHEN OTHERS THEN
          C:= 0;
    END; 
    IF C > 0 THEN
       MOSTRAR_MENSAJE('La solicitud ya se encuentra asegurada. Cualquier cambio en la solicitud debe ser reportado a las areas de seguro de arrendamiento e indemnizaciones.','I',FALSE);  
    END IF;          
    
    BEGIN
       SELECT SUBSTR(PK_TERCEROS.F_NOMBRES(PRS_NMRO_IDNTFCCION,PRS_TPO_IDNTFCCION),1,100)
          INTO :DSP_ANALISTA
          FROM ANLSTAS,PRSNAS
          WHERE ana_cdgo            = :ses_cdgo_anlsta
             AND ANA_NMRO_IDNTFCCION = PRS_NMRO_IDNTFCCION
             AND ANA_TPO_IDNTFCCION  = PRS_TPO_IDNTFCCION;
    EXCEPTION  
    WHEN others THEN
       :prs_nmbre  :=  'SIN NOMBRE';
    END;
END;

:TIPO := 'DES';
:TMP_VLR_ESTDIOS  := 0;
:TMP_VLOR_DESCTO := 0; --ROUND(NVL(:SES_VLOR_DESCTO,0),0);
:TMP_VLR_CNON    := ROUND(NVL(:SES_CNON_ARRNDMNTO,0),0);
:TMP_VLR_CUOTA   := ROUND(NVL(:SES_CTA_ADMNSTRCION,0),0);
:AUTORIZADO      := 'FALSE';  
:GLOBAL.SES_NMRO_PLZA := :SES_NMRO_PLZA;
:DESCRIPCION := 'Solicitud : ' || TO_CHAR(:SES.SES_NMRO);
:TMP_TPO_SLCTUD := :GLOBAL.TIPO_SOLICITUD;
ACTIVAR_CONTROLES('S');

/* Req. 17094 */
-- INICIO
BEGIN
  SELECT substr(rv_meaning,1,30)
    INTO :ses.destrategia
    FROM CG_REF_CODES
   WHERE rv_domain = 'ESTRATEGIA'
     AND rv_low_value = :ses.ses_estrategia;
EXCEPTION
	WHEN NO_DATA_FOUND THEN
	  :ses.ses_estrategia := NULL;
	  :ses.destrategia := NULL;
END;
--mostrar_mensaje('en post query '||:TMP_TPO_SLCTUD,'i',false);
-- FIN
