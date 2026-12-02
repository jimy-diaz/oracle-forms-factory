-- fuente: IRGSTROSNSTROS_CLEAN.fmt L4205-L4288 | PRE-QUERY (SNA)
/* CGFK$DEFAULT_WHERE */
/* Add restrictive query on FK items if value(s) entered in non-table */
/*   items                                                            */
/* and/or if there are items which may contain nulls as valid values. */
/*    Code to                                                         */
/* restrict the query is added to the default where clause of the     */
/*   block.                                                           */
BEGIN
  DECLARE
    block_id Block := find_block('SNA');
    sub_where VARCHAR2(512);
    def_where VARCHAR2(512);
 
    FUNCTION add_and(
      P_WHERE IN VARCHAR2
    ) RETURN VARCHAR2 IS
    BEGIN
      IF (nvl( NVL(length(P_WHERE), 0), 0) != 0) THEN
        RETURN( P_WHERE || ' AND ');
      ELSE
        RETURN( P_WHERE );
      END IF;
    RETURN NULL; END;
 
  BEGIN
 
    sub_where := NULL;
    IF (:SNA.DSP_CAS_DSCRPCION IS NOT NULL) THEN
      sub_where := add_and( sub_where ) || '(CAS_DSCRPCION LIKE '''||
          :SNA.DSP_CAS_DSCRPCION || ''')';
    END IF;
    IF (sub_where IS NOT NULL) THEN
      def_where := add_and( def_where ) || '((SNA_CAUSA_SNSTRO,
          SNA_RAM_CDGO) IN '||'(SELECT CAS_CDGO_CAUSA, CAS_RAM_CDGO
          '||'FROM CAUSAS_SNSTRO WHERE '|| sub_where || '))';
    END IF;
 
    set_block_property(block_id, DEFAULT_WHERE, def_where);
 
  END;
END;

/* CGSD$GET_SUM_ON_QUERY */
/* This first checks if any of the items contain values, and warns    */
/* the user that the calculated summary will not be accurate. Then it */
/* actually calculates the summary.                                   */
BEGIN
  /* Warn the use if a restrictive query is being executed */
  IF (    :SNA.SNA_NMRO_SNSTRO IS NOT NULL
      OR :SNA.SNA_RAM_CDGO IS NOT NULL
      OR :SNA.SNA_CLSE_PLZA IS NOT NULL
      OR :SNA.SNA_NMRO_PLZA IS NOT NULL
      OR :SNA.SNA_CAUSA_SNSTRO IS NOT NULL
      OR :SNA.DSP_CAS_DSCRPCION IS NOT NULL
      OR :SNA.SNA_FCHA_AVSO IS NOT NULL
      OR :SNA.SNA_VLOR_AVSDO IS NOT NULL
      OR :SNA.SNA_VLOR_CNSTTDO IS NOT NULL
      OR :SNA.SNA_VLOR_SLVMNTO_RCBRO IS NOT NULL) THEN
    message('Warning: Summary data not accurate on restricted queries');
  END IF;

  DECLARE
    CURSOR C IS
      SELECT  sum(SNA_VLOR_AVSDO)
             ,sum(SNA_VLOR_CNSTTDO)
      FROM    AVSOS_SNSTROS
      WHERE   SNA_FCHA_SNSTRO = :DVA.DVA_FCHA_MRA
      AND     SNA_NMRO_ITEM = :DVA.DVA_NMRO_SLCTUD;
  BEGIN
    OPEN C;
    FETCH C
    INTO    :DVA.SUM_SNA_VLOR_AVSDO
           ,:DVA.SUM_SNA_VLOR_CNSTTDO;
    IF C%NOTFOUND THEN
      RAISE NO_DATA_FOUND;
    END IF;
    CLOSE C;
  EXCEPTION
    WHEN OTHERS THEN
      CGTE$OTHER_EXCEPTIONS;
  END;
END;
