-- Procedimientos/INSERTAR_AUDITORIA.prc, líneas 1-24
     1| --
     2| -- INSERTAR_AUDITORIA  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   ADTRIAS (Table)
     6| --   STANDARD (Package)
     7| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     8| --
     9| CREATE OR REPLACE PROCEDURE ADMSISA.insertar_auditoria (tabla in varchar2, llave1 in varchar2, llave2 in varchar2,
    10| llave3 in varchar2,llave4 in varchar2,llave5 in varchar2,llave6 in varchar2,llave7 in varchar2,
    11| llave8 in varchar2,llave9 in varchar2,llave10 in varchar2, campo in varchar2,valor_ant in varchar2,
    12| valor in varchar2,modulo in varchar2,usuario in varchar2,fecha in date,razon in varchar2,mensaje out varchar2)IS
    13| BEGIN
    14|   
    15|   insert into adtrias
    16|   values (tabla,llave1,llave2,llave3,llave4,llave5,llave6,llave7,llave8,llave9,llave10,
    17|   campo,valor_ant,valor,modulo,usuario,fecha,razon);
    18|   Exception
    19|     When others then
    20|       MENSAJE:='Error al actualizar la tabla de auditoria.'||sqlerrm;
    21|   
    22| END;
    23| /
