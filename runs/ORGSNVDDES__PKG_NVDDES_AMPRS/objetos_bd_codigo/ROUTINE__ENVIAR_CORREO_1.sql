-- Procedimientos/ENVIAR_CORREO.prc, líneas 1-81
     1| --
     2| -- ENVIAR_CORREO  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   DUAL (Synonym)
     6| --   UTL_ENCODE (Synonym)
     7| --   UTL_RAW (Synonym)
     8| --   UTL_SMTP (Synonym)
     9| --   UTL_TCP (Synonym)
    10| --   STANDARD (Package)
    11| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
    12| --   UTL_TCP (Package)
    13| --
    14| CREATE OR REPLACE PROCEDURE ADMSISA.ENVIAR_CORREO(PP_FUENTE  VARCHAR2,
    15|                                           PP_DESTINO VARCHAR2,
    16|                                           PP_TOPIC   VARCHAR2,
    17|                                           PP_TEXTO   VARCHAR2) IS
    18| 
    19|  C			   			UTL_SMTP.CONNECTION;
    20| -- HOST 					VARCHAR2(30) := '130.100.1.150' ;
    21| -- PORT 					NUMBER(2) := 25 ;
    22| -- SERVIDOR 			VARCHAR2(50) := 'CORREO.BOLNET.COM.CO' ;
    23|  HOST 					VARCHAR2(30) := 'correo.segurosbolivar.com'; --  '10.1.0.182'
    24|  PORT 					NUMBER(2) := 25 ;
    25|  SERVIDOR 			VARCHAR2(50) := 'correo.segurosbolivar.com';  --'MAIL.BOLIVAR.COM' ; MANTIS 65752
    26|  V_TO           VARCHAR2(50);
    27| 
    28|     PROCEDURE SEND_HEADER(NAME IN VARCHAR2 ,HEADER IN VARCHAR2 ) IS
    29| 
    30| 		BEGIN
    31| 
    32| 			UTL_SMTP.WRITE_DATA(C,NAME||': '||HEADER||UTL_TCP.CRLF);
    33| 
    34| 		END;
    35| 
    36| BEGIN
    37|   
    38|     /*
    39|     USUARIO MODIFICACI�N: DARWIN SERRANO
    40|     FECHA DE MODIFICACI�N: 28/07/2022
    41|     MODIFICACI�N: 
    42|                   1. SE INCLUYE LINEA UTL_SMTP.WRITE_DATA(C, 'CONTENT-TYPE: TEXT/HTML; CHARSET="ISO-8859-1"' || UTL_TCP.CRLF || UTL_TCP.CRLF), PARA
    43|                      QUE PUEDA ENVIAR TEXTO HTML Y LO PUEDA INTERPRETAR EL NAVEGADOR
    44|                   2. SE INLCUYE FRAGMENTO DE CODIGO PARA QUE PUEDA ENVIAR EL CORREO A MULTIPLES CORREOS   
    45|     */
    46| 
    47| 	C := UTL_SMTP.OPEN_CONNECTION(HOST,PORT);
    48| 	UTL_SMTP.HELO(C,SERVIDOR );
    49| 	UTL_SMTP.MAIL(C,PP_FUENTE );
    50| 
    51|   FOR A IN (SELECT X.* 
    52|               FROM (SELECT LEVEL AS ID, REGEXP_SUBSTR(PP_DESTINO, '[^;]+', 1, LEVEL) AS TO_EMAIL
    53|                       FROM DUAL
    54|                    CONNECT BY REGEXP_SUBSTR(PP_DESTINO, '[^;]+', 1, LEVEL) IS NOT NULL)X
    55|              WHERE X.ID = 1) LOOP
    56|       V_TO := A.TO_EMAIL;                 
    57|   END LOOP;
    58|   
    59|   FOR A IN (SELECT X.* 
    60|               FROM (SELECT LEVEL AS ID, REGEXP_SUBSTR(PP_DESTINO, '[^;]+', 1, LEVEL) AS TO_EMAIL
    61|                       FROM DUAL
    62|                    CONNECT BY REGEXP_SUBSTR(PP_DESTINO, '[^;]+', 1, LEVEL) IS NOT NULL)X) LOOP     
    63|       UTL_SMTP.RCPT(C, A.TO_EMAIL);
    64|   END LOOP;
    65|   UTL_SMTP.OPEN_DATA(C);
    66|   SEND_HEADER('From','<'||PP_FUENTE||'>' );
    67|   SEND_HEADER('To','<'||PP_DESTINO||'>' );
    68|   UTL_SMTP.WRITE_DATA(C, 'Subject: =?utf-8?B?' ||
    69|                             REPLACE(UTL_RAW.CAST_TO_VARCHAR2(UTL_ENCODE.BASE64_ENCODE(UTL_RAW.CAST_TO_RAW(PP_TOPIC))),CHR(13) || CHR(10),'?=' || CHR(13) || CHR(10)||' =?utf-8?B?')
    70|                             || '?=' || UTL_TCP.CRLF);        
    71|   UTL_SMTP.WRITE_DATA(C, 'MIME-version: 1.0' || UTL_TCP.CRLF);
    72|   UTL_SMTP.WRITE_DATA(C, 'Content-Type: text/html; charset=utf-8' || UTL_TCP.CRLF || UTL_TCP.CRLF);
    73|   UTL_SMTP.WRITE_DATA(C,  UTL_TCP.CRLF);
    74|   UTL_SMTP.WRITE_RAW_DATA(C, UTL_RAW.CAST_TO_RAW(UTL_TCP.CRLF || PP_TEXTO || UTL_TCP.CRLF)); 
    75|   UTL_SMTP.WRITE_DATA(C, UTL_TCP.CRLF);
    76| 	UTL_SMTP.CLOSE_DATA(C);
    77| 	UTL_SMTP.QUIT(C);
    78| 
    79| END ENVIAR_CORREO;
    80| /
