-- Procedimientos/CLIENTE_RESTRINGIDO.prc, líneas 1-57
     1| --
     2| -- CLIENTE_RESTRINGIDO  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   PKG_API (Synonym)
     6| --   TIPOS_DOCUMENTO (Synonym)
     7| --   DBMS_STANDARD (Package)
     8| --   STANDARD (Package)
     9| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    10| --   PKG_API (Package)
    11| --   TIPOS_DOCUMENTO (Table)
    12| --
    13| CREATE OR REPLACE PROCEDURE ADMSISA.CLIENTE_RESTRINGIDO(TIPO_IDEN IN VARCHAR2
    14|                                                ,IDENT     IN NUMBER
    15|                                                ,ESTA      OUT VARCHAR2) IS
    16| 
    17|     R_CLIENTE_RES  PKG_API.T_CLIENTE_RESTRINGIDO;
    18|     TIPO           TIPOS_DOCUMENTO.CODIGO%TYPE;
    19|     IDENTIFICACION NUMBER(10);
    20| 
    21| BEGIN
    22| 
    23|     -- CONVIERTE EL TIPO DE IDENTIFICACION DEL TERCERO AL USADO POR LA APLICACION DE TERCEROS
    24|     BEGIN
    25|         SELECT CODIGO 
    26|           INTO TIPO 
    27|           FROM TIPOS_DOCUMENTO 
    28|          WHERE CODIGO = TIPO_IDEN;
    29|     EXCEPTION
    30|         WHEN NO_DATA_FOUND THEN
    31|             RAISE_APPLICATION_ERROR(-20501, TIPO_IDEN || ' No encontro la conversion del tipo de identificacion del tercero');
    32|         WHEN OTHERS THEN
    33|             RAISE_APPLICATION_ERROR(-20501, 'Error convirtiendo el tipo de identificacion del tercero');
    34|     END;
    35| 
    36|     ESTA                           := '0';
    37|     R_CLIENTE_RES.P_DOCUMENTO      := IDENT;
    38|     R_CLIENTE_RES.P_TIPO_DOCUMENTO := TIPO;
    39| 
    40|     BEGIN
    41|         PKG_API.PRC_CLIENTE_RESTRINGIDO(R_CLIENTE_RES);
    42|         --DBMS_OUTPUT.PUT_LINE(r_cliente_res.p_Si_No);
    43|         --DBMS_OUTPUT.PUT_LINE(r_cliente_res.p_fecha_baja);
    44|         IF R_CLIENTE_RES.P_SI_NO = 'S' AND R_CLIENTE_RES.P_FECHA_BAJA IS NULL THEN
    45|             ESTA := '1';
    46|         ELSE
    47|             ESTA := '0';
    48|         END IF;
    49|     
    50|     EXCEPTION
    51|         WHEN OTHERS THEN
    52|             RAISE_APPLICATION_ERROR(-20501, 'ERROR CONSULTANDO CLIENTE RESTRINGIDO');
    53|     END;
    54| 
    55| END CLIENTE_RESTRINGIDO;
    56| /
