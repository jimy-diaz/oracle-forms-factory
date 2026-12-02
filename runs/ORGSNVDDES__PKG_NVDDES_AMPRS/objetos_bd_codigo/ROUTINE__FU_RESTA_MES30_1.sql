-- Funciones/FU_RESTA_MES30.fnc, líneas 1-80
     1| --
     2| -- FU_RESTA_MES30  (Function) 
     3| --
     4| --  Dependencies: 
     5| --   F_ESBISIESTO (Function)
     6| --   STANDARD (Package)
     7| --
     8| CREATE OR REPLACE FUNCTION ADMSISA.FU_RESTA_MES30 (Fechaff DATE,Fechaii DATE,mensaje out varchar2) RETURN NUMBER IS
     9|   Ndias  Number := 0;
    10|   Meses  Number;
    11|   Fechai Date;
    12|   Fechaf Date;
    13| 
    14| begin
    15|   Fechai := trunc(Fechaii);
    16|   Fechaf := trunc(Fechaff);
    17| 
    18|   IF fechaf < fechai THEN
    19|       MENSAJE := 'La Fecha Mayor es Menor ';
    20|   ELSE
    21|      Meses  := TRUNC(MONTHS_BETWEEN((Fechaf+1),fechai));
    22|      IF Meses > 0 THEN
    23|         IF (Fechaf+1) > ADD_MONTHS(fechai,Meses) THEN
    24|             Ndias := (Fechaf+1) - ADD_MONTHS(fechai,Meses);
    25|             IF TO_CHAR(Fechaf,'DD') = '31' OR
    26|                (TO_CHAR(LAST_DAY(ADD_MONTHS(fechai,Meses)),'DD') = '31' AND Fechaf >= LAST_DAY(ADD_MONTHS(fechai,Meses))) THEN
    27|                Ndias := Ndias - 1;
    28|             END IF;
    29|         END IF;
    30|         Ndias := Ndias + Meses*30;
    31|         -- Se adiciona esta validaci�n seg�n mantis No. 3553 enviado por Gloria Rodriguez. 11/11/11 GGM.
    32|         IF (Meses = 1 AND Ndias = 31) OR (Meses = 2 AND Ndias = 61) OR (Meses = 3 AND Ndias = 91) THEN
    33|           IF TO_CHAR(Fechai,'DD') = '31' AND TO_CHAR(Fechaf,'DD') = '30' AND Fechaf =  LAST_DAY(fechaF) THEN
    34|             Ndias := Ndias - 1;
    35|           END IF;
    36|         END IF;
    37|      ELSE
    38|         Ndias := (Fechaf+1) - fechai;
    39|         IF TO_CHAR(Fechaf,'DD') = '31' OR
    40|            (TO_CHAR(LAST_DAY(fechai),'DD') = '31' AND Fechaf >= LAST_DAY(fechai)) THEN
    41|            IF Ndias > 0 THEN
    42|               Ndias := Ndias - 1;
    43|            END IF;
    44|         END IF;
    45|      END IF;
    46| 
    47|      ---tener en cuenta los dias de febrero. dap. feb 26 2009
    48|      IF (to_char(fechai,'MM') = '02') AND (to_char(fechaf,'MM') = '02') THEN
    49|         IF (to_char(fechai,'DD') <> '01') and
    50|            (to_char(fechaf,'DDMM') = '2802' ) and F_ESBISIESTO(fechaf) = 'N' THEN
    51|             Ndias := Ndias + 2;
    52|         ELSIF (to_char(fechai,'DD') <> '01') and
    53|            (to_char(fechaf,'DDMM') = '2902' )  THEN
    54|            Ndias := Ndias + 1;
    55|         END IF;
    56|      ELSIF (to_char(fechai,'DDMM') = '3012') AND (to_char(fechaf,'MM') = '02') THEN--
    57|         IF (to_char(fechai,'DD') <> '01') and
    58|            (to_char(fechaf,'DDMM') = '2702' ) and F_ESBISIESTO(fechaf) = 'N' THEN
    59|             Ndias := Ndias + 2;
    60|         ELSIF (to_char(fechai,'DD') <> '01') and
    61|            (to_char(fechaf,'DDMM') = '2902' )  THEN
    62|            Ndias := Ndias - 1;
    63|         END IF;
    64|      ELSIF (to_char(fechai,'DDMM') = '3012') AND (to_char(fechaf,'MM') = '02') THEN
    65|         IF (to_char(fechai,'DD') <> '01') and
    66|            (to_char(fechaf,'DDMM') = '2802' ) and F_ESBISIESTO(fechaf) = 'S' THEN
    67|             Ndias := Ndias + 1;
    68|         END IF;
    69|      ELSIF (to_char(fechai,'DDMM') = '2912') AND (to_char(fechaf,'MM') = '02') THEN
    70|         IF (to_char(fechai,'DD') <> '01') and
    71|            (to_char(fechaf,'DDMM') = '2702' ) and F_ESBISIESTO(fechaf) = 'N' THEN
    72|             Ndias := Ndias + 1;
    73|         END IF;
    74|      END IF;
    75|   END IF;
    76| 
    77|   RETURN(Ndias);
    78| END;
    79| /
