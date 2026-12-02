-- fuente: IRGSTROSNSTROS_CLEAN.fmt L13622-L13765 | VERIFICAR_SIN_ANTERIOR
PROCEDURE VERIFICAR_SIN_ANTERIOR (SOLICITUD NUMBER, FECHA_MORA DATE) IS
 SINIESTRO AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
 FECHA        DATE;
 CANT_MESES   NUMBER;
 EXISTE_SIN   NUMBER;
 EXISTE       NUMBER;
 EXISTE_RECUP NUMBER;
 EXISTE_DOBLE NUMBER;
 V_CONCEPTO   VARCHAR2(6);
 ultima_fecha_mora DATE;
 
BEGIN

	:snstro_doble := 'N';
	-- Se había quitado esta validación pero se tiene que dejar ambas tanto el siniestro anterior como verificar en las liquidaciones porque se dio
	-- el caso de la solicitud No. 4697620 Mnatis No.4263. 22/12/2011
	
 SELECT COUNT(8)
   INTO EXISTE_SIN
   FROM AVSOS_SNSTROS
  WHERE SNA_NMRO_ITEM = SOLICITUD
    AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA_MORA);
  
 SELECT COUNT(8)
   INTO EXISTE_RECUP
   FROM VLRES_PRDCTO
  WHERE VPR_CDGO = :VSN_CNCPTO_VLOR
    AND VPR_ESTDO_CNTA != 'S';
     
 IF NVL(EXISTE_SIN,0) > 0 THEN
 	 IF NVL(EXISTE_RECUP,0) = 0 AND :VSN_CNCPTO_VLOR IS NOT NULL THEN 
     MOSTRAR_MENSAJE('1.Existe un siniestro con la misma fecha de mora.','E',FALSE);
   END IF;
 END IF;
 
 IF :VSN_CNCPTO_VLOR IS NOT NULL AND NVL(EXISTE_RECUP,0) > 0 AND NVL(:DRV_VLOR_AVSDO,0) = 0 THEN
	  MOSTRAR_MENSAJE('No puede ingresar la recuperación en cero','E',TRUE);
 END IF;
 
 FECHA := ADD_MONTHS(FECHA_MORA,-1);
 SINIESTRO := NULL;
 BEGIN
   SELECT SNA_NMRO_SNSTRO 
     INTO SINIESTRO
     FROM AVSOS_SNSTROS
    WHERE SNA_NMRO_ITEM = SOLICITUD
      AND trunc(SNA_FCHA_SNSTRO) = trunc(FECHA)
      AND SNA_ESTDO_SNSTRO NOT IN ('04','06');
      IF SQL%FOUND OR SINIESTRO IS NOT NULL THEN 
         BEGIN 
      	   SELECT MAX(VSN_PRDOS)  INTO CANT_MESES
      	   FROM VLRES_SNSTROS,VLRES_PRDCTO
      	   WHERE VSN_NMRO_SNSTRO = SINIESTRO 
      	     AND VSN_CDGO_AMPRO = '01'
      	     AND VSN_CNCPTO_VLOR = VPR_CDGO
      	     AND VPR_TPO_VLOR = 'S';
         EXCEPTION
         	WHEN OTHERS THEN
            MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',FALSE);
            CLEAR_FORM(no_commit, full_rollback);
      	 END;
      	 IF CANT_MESES > 1 THEN
            MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',false);
            :snstro_doble := 'S';
            --CLEAR_FORM(no_commit, full_rollback);
      	 END IF;
     END IF;
 EXCEPTION
   WHEN NO_DATA_FOUND THEN
     NULL;
   WHEN OTHERS THEN
     MOSTRAR_MENSAJE('error consultando si el siniestro está reportado doblemente.'||SQLERRM,'E',false);
      CLEAR_FORM(no_commit, full_rollback);
      EXIT_FORM;
 END;  
 
   -- Se ingreso esta validación ya que el sistema estaba consultando solo un mes atras de la nueva fecha de mora 
   -- y si no encontraba no validaba en las liquidaciones si ya se había pagada meses del nuevo siniestro
   -- Caso de la solicitud # 4093604  G.G.M.  13/03/2009
     SELECT COUNT(8)
       INTO EXISTE
     	 FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS
     	WHERE LQT_NMRO_SLCTUD = SOLICITUD
     	  AND LQT_FCHA_MRA != FECHA_MORA
     	  AND LQT_ESTDO_LQDCION = '03'
     	  AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD
     	  AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
     	  AND VLQ_PRDO = LQT_PRDO
     	  AND VLQ_SERIE = LQT_SERIE
     	  AND VLQ_CNCPTO_VLOR = VPR_CDGO
      	AND VPR_TPO_VLOR = 'S'
      	AND VLQ_ORGEN NOT IN ('N','E')
      	AND LQT_NMRO_SNSTRO = AMS_NMRO_SNSTRO
      	AND AMS_CDGO_AMPRO = '01'
        AND AMS_RAM_CDGO = LQT_RAM_CDGO           
     	  AND FECHA_MORA BETWEEN LQT_FCHA_DSDE AND LQT_FCHA_HSTA;
     IF EXISTE > 0 THEN
     	 :snstro_doble := 'S';
       MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',FALSE);
       CLEAR_FORM(no_commit, full_rollback);
     END IF;


 -- validar si hay otro siniestro nuevo. Sadith. 31/08/2023
/*		SELECT COUNT(8)
     INTO EXISTE
   	 FROM LQDCNES_DTLLE,VLRES_LQDCION,VLRES_PRDCTO,AMPROS_SNSTROS
   	WHERE LQT_NMRO_SLCTUD = SOLICITUD
   	  AND LQT_FCHA_MRA != FECHA_MORA
   	  AND LQT_ESTDO_LQDCION = '01'
   	  AND VLQ_NMRO_SLCTUD = LQT_NMRO_SLCTUD
   	  AND VLQ_TPO_LQDCION = LQT_TPO_LQDCION
   	  AND VLQ_PRDO = LQT_PRDO
   	  AND VLQ_SERIE = LQT_SERIE
   	  AND VLQ_CNCPTO_VLOR = VPR_CDGO
    	AND VPR_TPO_VLOR = 'S'
    	AND VLQ_ORGEN NOT IN ('N','E')
    	AND LQT_NMRO_SNSTRO = AMS_NMRO_SNSTRO
    	AND AMS_CDGO_AMPRO = '01'
      AND AMS_RAM_CDGO = LQT_RAM_CDGO;

   IF EXISTE > 0 THEN
     	 :snstro_doble := 'S';
       MOSTRAR_MENSAJE('El siniestro está siendo doblemente reportado.','E',FALSE);
       CLEAR_FORM(no_commit, full_rollback);
     END IF;*/

 
 -- no dejar indemnizar siniestros con fechas de mora hacia atrás de un siniestro vigente.  Sadith. 31/08/2023
    select max(a.sna_fcha_snstro)
     into ultima_fecha_mora
      from avsos_snstros a, ampros_snstros m
     where a.sna_nmro_item = SOLICITUD
       and a.sna_nmro_snstro=m.ams_nmro_snstro
       and m.ams_cdgo_ampro='01';
       
    if fecha_mora<= ultima_fecha_mora then
    	  --:snstro_doble := 'S';
    		MOSTRAR_MENSAJE('Existe un siniestro con fecha de mora  mas reciente '||ultima_fecha_mora ||'. No se puede grabar este siniestro.','E',False);
    		--CLEAR_FORM(no_commit, full_rollback);
    		EXIT_FORM(NO_COMMIT,FULL_ROLLBACK);
    end if; 
END;
