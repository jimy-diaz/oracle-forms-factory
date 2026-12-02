-- fuente: IRGSTROSNSTROS_CLEAN.fmt L2174-L2214 | POST-QUERY (DVA)
BEGIN
   DECLARE 
   P_TPO_IDNTFCCION  VARCHAR2(2);
   P_NMRO_IDNTFCCION NUMBER(12);
   P_NMBRE           VARCHAR(100);
   P_RESUL           BOOLEAN;
   P_NMRO_PLZA       NUMBER(10);
   P_CLSE_PLZA       VARCHAR2(2);
   P_RAM_CDGO        VARCHAR2(2);
   V_POLIZA_SIMON    NUMBER;
   
   BEGIN
   		----------------> MANTIS 50163 <----------------
   	PR_CONSULTA_RSGOS_SGMNTO;
	   -------------------------------------------------
      --TRAER_ULTIMO_AUMENTO;
      IBUSCA_ARRENDATARIO(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL);
      IF P_RESUL THEN 
         :PRS_TPO_IDNTFCCION1   :=  P_TPO_IDNTFCCION;
         :PRS_NMRO_IDNTFCCION1  :=  P_NMRO_IDNTFCCION;
         :PRS_NMBRE1            :=  P_NMBRE;
         IBUSCA_POLIZA(:DVA_NMRO_SLCTUD,P_TPO_IDNTFCCION,P_NMRO_IDNTFCCION,P_NMBRE,P_RESUL,P_NMRO_PLZA,P_CLSE_PLZA,P_RAM_CDGO,V_POLIZA_SIMON);
            IF P_RESUL THEN 
               :PRS_TPO_IDNTFCCION   :=  P_TPO_IDNTFCCION;
               :PRS_NMRO_IDNTFCCION  :=  P_NMRO_IDNTFCCION;
               :PRS_NMBRE            :=  P_NMBRE;
         
            ELSE
               :PRS_TPO_IDNTFCCION   :=  null;
               :PRS_NMRO_IDNTFCCION  :=  null;
               :PRS_NMBRE            :=  null;
         END IF;

      ELSE
         MOSTRAR_MENSAJE('La Solicitud no ha sido Estudiada ', 'E',TRUE); 
      END IF; 
   END;
END;   
