-- Procedimientos/INSERTAR_REGISTRO.prc, líneas 1-20
     1| --
     2| -- INSERTAR_REGISTRO  (Procedure) 
     3| --
     4| --  Dependencies: 
     5| --   CSNES_PLZAS (Table)
     6| --   DBMS_STANDARD (Package)
     7| --   STANDARD (Package)
     8| --   SYS_STUB_FOR_PURITY_ANALYSIS (Package)
     9| --
    10| CREATE OR REPLACE procedure ADMSISA.INSERTAR_REGISTRO(P_SOLICITUD NUMBER, P_FECHA_MORA DATE, P_N_POLIZA NUMBER, P_O_POLIZA NUMBER) is
    11| begin
    12|    INSERT INTO CSNES_PLZAS
    13|    VALUES(P_SOLICITUD,P_FECHA_MORA,P_N_POLIZA,P_O_POLIZA,USER,SYSDATE);
    14| EXCEPTION
    15|   WHEN OTHERS THEN
    16|      RAISE_APPLICATION_ERROR(-20501,sqlerrm);  
    17| end INSERTAR_REGISTRO;
    18| 
    19| /
