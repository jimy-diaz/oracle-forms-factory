-- fuente: IRGSTROSNSTROS_CLEAN.fmt L14996-L15023 | VALIDA_SEGURO_INDEMNIZA
PROCEDURE VALIDA_SEGURO_INDEMNIZA(SOLICITUD     NUMBER ,
                                  FECHA         DATE,
                                  CONCEPTO      VARCHAR2,
                                  VR_SEGURO     OUT NUMBER,
                                  VR_SINIESTRO  OUT NUMBER) IS
                                                        
-- Se consulta que el valor en el seguro y en indemnizaciones sean iguales

BEGIN
   SELECT SUM(AMN_VLOR) SINI, RVL_VLOR ASEG
     INTO VR_SINIESTRO, VR_SEGURO
     FROM AVSOS_SNSTROS, AMNTOS_SNSTROS, RSGOS_VGNTES_AVLOR
    WHERE SNA_NMRO_ITEM = SOLICITUD
      AND SNA_FCHA_SNSTRO = FECHA
      AND SNA_NMRO_SNSTRO = AMN_NMRO_SNSTRO
      AND RVL_NMRO_ITEM = SNA_NMRO_ITEM
      AND RVL_CNCPTO_VLOR = CONCEPTO
      AND AMN_CNCPTO = RVL_CNCPTO_VLOR
   GROUP BY RVL_VLOR;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    VR_SINIESTRO  := 0;
    VR_SEGURO     := 0;
  WHEN OTHERS THEN
    MOSTRAR_MENSAJE('Error en la consulta de los valores del seguro e indemnizaciones. '||SQLERRM,'E',TRUE);

END;
