-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9401-L9435 | CGRI$CHK_DDAS_VGNTES_ARRNDMNTO
/* CGRI$CHK_DDAS_VGNTES_ARRNDMNTO */
PROCEDURE CGRI$CHK_DDAS_VGNTES_ARRNDMNTO(
   P_CHECK_BOTH      IN BOOLEAN      /* Check FKs validated in BOTH (c */
  ,P_DVA_NMRO_SLCTUD IN NUMBER       /* Item value                     */
  ,P_DVA_FCHA_MRA    IN DATE   ) IS  /* Item value                     */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* (null) */
BEGIN
  IF (P_CHECK_BOTH) THEN
    /* Deletion of DDAS_VGNTES_ARRNDMNTOS prevented if AVSOS_SNSTROS r */
    /* Foreign key(s): SNA_DVA_FK                                      */
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    AVSOS_SNSTROS SNA
        WHERE   SNA.SNA_NMRO_ITEM = P_DVA_NMRO_SLCTUD
        AND     SNA.SNA_FCHA_SNSTRO = P_DVA_FCHA_MRA;
    BEGIN
      OPEN C;
      FETCH C
      INTO    CG$DUMMY;
      IF C%FOUND THEN
        MOSTRAR_MENSAJE('No puede Borrar Deudas Vigentes mientras existan Avisos Siniestros','E',TRUE);
       
      END IF;
      CLOSE C;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
