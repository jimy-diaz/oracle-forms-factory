-- fuente: IRGSTROSNSTROS_CLEAN.fmt L9440-L9474 | CGRI$CHK_AVSOS_SNSTROS
/* CGRI$CHK_AVSOS_SNSTROS */
PROCEDURE CGRI$CHK_AVSOS_SNSTROS(
   P_CHECK_BOTH      IN BOOLEAN       /* Check FKs validated in BOTH ( */
  ,P_SNA_NMRO_SNSTRO IN NUMBER        /* Item value                    */
  ,P_SNA_RAM_CDGO    IN VARCHAR2) IS  /* Item value                    */
/* Validate that the deletion of the record is permitted    */
/* by checking for the existence of rows in related tables. */
  CG$DUMMY VARCHAR2(1);  /* (null) */
BEGIN
  IF (P_CHECK_BOTH) THEN
    /* Deletion of AVSOS_SNSTROS prevented if AJSTES_SNSTROS records e */
    /* Foreign key(s): AJS_SNA_FK                                      */
    DECLARE
      CURSOR C IS
        SELECT  '1'
        FROM    AJSTES_SNSTROS AJS
        WHERE   AJS.AJS_RAM_CDGO = P_SNA_RAM_CDGO
        AND     AJS.AJS_NMRO_SNSTRO = P_SNA_NMRO_SNSTRO;
    BEGIN
      OPEN C;
      FETCH C
      INTO    CG$DUMMY;
      IF C%FOUND THEN
        MOSTRAR_MENSAJE('No puede Borrar Avisos Siniestros','E',TRUE);
       
      END IF;
      CLOSE C;
    EXCEPTION
      WHEN OTHERS THEN
        CGTE$OTHER_EXCEPTIONS;
    END;
  END IF;
END;
