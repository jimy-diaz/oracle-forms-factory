-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2253-L2376 | WHEN-VALIDATE-ITEM (DVA.DVA_NMRO_SLCTUD)
DECLARE
	EXISTE  NUMBER;
  l_paso  VARCHAR2(4000);
  l_prog  VARCHAR2(500);
  l_obsr  VARCHAR2(4000);
  l_linea NUMBER;
  l_vig   NUMBER;
  l_exc   EXCEPTION;
	
  -- uriel garcia 28042010. genera alerta cuando la solicitud tiene limite especial
--	v_ValorLimite number :=pkg_analisis.fun_ValorLmteSlctud (:dva.dva_nmro_slctud,'I');
  BEGIN
	:POLIZA_DESEMPLEO := NULL;
	:PRDO_CARENCIA    := NULL;	
	:MARCA_POLIZA     := NULL;
	
	----------------> MANTIS 50163 <----------------
	PR_CONSULTA_RSGOS_SGMNTO;
	-------------------------------------------------  	
  l_prog := 'DVA_NMRO_SLCTUD-WHENVALIDATE';  	
  IF NOT FU_VALIDA_SOLICITUD THEN
    MOSTRAR_MENSAJE('La Solicitud Es Invalida ','E',TRUE);
  END IF ;

  SELECT COUNT(8)
    INTO EXISTE
    FROM DTLLE_DCMNTOS_SNSTRO
   WHERE DDS_NMRO_ITEM = :DVA_NMRO_SLCTUD;
  IF NVL(EXISTE,0) > 0 THEN  
 	  MOSTRAR_MENSAJE('El contrato ya fue revisado y aprobado.. ','I',FALSE);
  END IF;
  
  -- POLIZA DE DESEMPLEO 29/01/2018  GGM
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_POLDES_VIGENTE(:DVA_NMRO_SLCTUD) = 'S' THEN
    :POLIZA_DESEMPLEO := 'SI';
    :MARCA_POLIZA := 'D';
  	MOSTRAR_MENSAJE('LA SOLICITUD PRESENTA POLIZA DE DESEMPLEO','I',FALSE);
  END IF;
  
  IF PKG_SINIESTRO_DESEMPLEO.FUN_TIENE_PERI_CARENCIA(:DVA_NMRO_SLCTUD) = 'S' THEN
    :PRDO_CARENCIA := 'SI';
  	MOSTRAR_MENSAJE('LA SOLICITUD SE ENCUENTRA EN PERIODO DE CARENCIA','I',FALSE);
  END IF;
  
  
-- uriel garcia 28042010. genera alerta cuando la solicitud tiene limite especial
/*if v_ValorLimite not in (0,-1) then
   MOSTRAR_MENSAJE
   ('La Solicitud Tiene Limite Especial de Indemnizacion de: '||rpad(v_valorlimite,3,' ')||'Meses','I',FALSE);
end if;*/
-- 23788_SAI_marca_desempleo MABO 21/03/2019
  --INICIO 
  -- 23788_SAI_marca_desempleo MABO 21/03/2019
  --INICIO
  DECLARE
  V_TPO_IDNTFCCION VARCHAR2(3); 
  V_NMRO_IDNTFCCION NUMBER; 
  V_MNRO_PLZA_SMON    NUMBER;
  V_FCHA_INCIO_VGNCIA DATE;
  V_FCHA_FNAL_VGNCIA  DATE;
  V_ESTDO_PLZA_SMON   VARCHAR2(50);
  V_ESTDO_CRNCIA      VARCHAR2(50);
  V_ESTDO_VGNTE       VARCHAR2(50);
  V_MNSJE             VARCHAR2(50);
 -- 23788_SAI_marca_desempleo MABO 21/03/2019
 -- FINAL
  BEGIN
  	BEGIN
  	  :DVA.POLDESEMPLEO := NULL;
  	  select arr.arr_tpo_idntfccion,arr.arr_nmro_idntfccion 
           into  V_TPO_IDNTFCCION,V_NMRO_IDNTFCCION  
      from arrndtrios arr
      where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
      and arr.arr_tpo_arrndtrio in ('P');
  	
  	EXCEPTION WHEN NO_DATA_FOUND THEN
  	  BEGIN
  		   select arr.arr_tpo_idntfccion,arr.arr_nmro_idntfccion 
           into  V_TPO_IDNTFCCION,V_NMRO_IDNTFCCION  
           from arrndtrios arr
          where arr.arr_nmro_slctud  = :DVA.DVA_nmro_SLCTUD
            and arr.arr_tpo_arrndtrio in ('I');
      EXCEPTION WHEN OTHERS THEN
  		  V_TPO_IDNTFCCION := NULL;
  		  V_NMRO_IDNTFCCION := NULL;
  	  END;
  	END;
  	
  	IF V_TPO_IDNTFCCION IS NOT NULL THEN
  		 
  	  BEGIN
  		   V_ESTDO_VGNTE := 'N';
  		   PKG_POLIZA_DESEMPLEO.prc_dat_plza_dsmpleo(3, ---P_CMPNIA            
                         33,-- P_SCCION
                         506,--P_RMO
                         V_TPO_IDNTFCCION ,
                         V_NMRO_IDNTFCCION,
                         :DVA.DVA_nmro_SLCTUD,
                         V_MNRO_PLZA_SMON,
                         V_FCHA_INCIO_VGNCIA,
                         V_FCHA_FNAL_VGNCIA,
                         V_ESTDO_PLZA_SMON,
                         V_ESTDO_CRNCIA,
                         V_ESTDO_VGNTE,
                         V_MNSJE);   

        :DVA.POLDESEMPLEO := V_ESTDO_VGNTE; 
         
      EXCEPTION WHEN OTHERS THEN
  		  :DVA.POLDESEMPLEO := 'N';
  	  END;
  	ELSE
  		:DVA.POLDESEMPLEO := 'N';
    END IF;
  END;
  -- 23788_SAI_marca_desempleo MABO 21/03/2019
  --FINAL

exception
  when others then
    mostrar_mensaje('Error en dva_nmro_slctud  '||sqlerrm,'e',true);  	
end;
