-- Triggers/TRG_NVDES_MVNTOS_RESERVA.trg, líneas 1-41
     1| --
     2| -- TRG_NVDES_MVNTOS_RESERVA  (Trigger) 
     3| --
     4| --  Dependencies: 
     5| --   AVSOS_SNSTROS (Table)
     6| --   PKG_CNTROL_RESERVA (Package)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --
    10| CREATE OR REPLACE TRIGGER ADMSISA.TRG_NVDES_MVNTOS_RESERVA
    11|   FOR UPDATE OF SNA_ESTDO_SNSTRO, SNA_ESTDO_PGO ON "ADMSISA"."AVSOS_SNSTROS"
    12| COMPOUND TRIGGER
    13| 
    14| --variables globales
    15|   V_SNA_NMRO_SNSTRO  AVSOS_SNSTROS.SNA_NMRO_SNSTRO%TYPE;
    16|   V_SNA_RAM_CDGO     AVSOS_SNSTROS.SNA_RAM_CDGO%TYPE;
    17|   V_SNA_ESTDO_SNSTRO AVSOS_SNSTROS.SNA_ESTDO_SNSTRO%TYPE;
    18|   V_SNA_ESTDO_PGO    AVSOS_SNSTROS.SNA_ESTDO_PGO%TYPE;
    19|   AFTER EACH ROW IS
    20|   BEGIN
    21|     V_SNA_NMRO_SNSTRO  := :NEW.SNA_NMRO_SNSTRO;
    22|     V_SNA_RAM_CDGO     := :NEW.SNA_RAM_CDGO;
    23|     V_SNA_ESTDO_SNSTRO := :NEW.SNA_ESTDO_SNSTRO;
    24|     V_SNA_ESTDO_PGO    := :NEW.SNA_ESTDO_PGO;
    25|   END AFTER EACH ROW;
    26|   AFTER STATEMENT IS
    27|   BEGIN
    28|     IF V_SNA_ESTDO_SNSTRO IN ('06', '04', '03') OR
    29|        (V_SNA_ESTDO_SNSTRO = '02' AND V_SNA_ESTDO_PGO = '02') OR
    30|        (V_SNA_ESTDO_SNSTRO = '09' AND V_SNA_ESTDO_PGO = '03') THEN
    31|       BEGIN
    32|         PKG_CNTROL_RESERVA.PRC_CNTROL_NVDS_RESERVA(V_SNA_NMRO_SNSTRO,
    33|                                                    V_SNA_RAM_CDGO,
    34|                                                    V_SNA_ESTDO_SNSTRO,
    35|                                                    V_SNA_ESTDO_PGO);
    36|       END;
    37|     END IF;
    38|   END AFTER STATEMENT;
    39| END;
    40| /
