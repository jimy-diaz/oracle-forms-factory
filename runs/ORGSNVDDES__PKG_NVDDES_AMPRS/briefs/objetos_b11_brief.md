# Brief de objetos de base de datos: lote 11

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b11.json.

## TRIGGER:TR_VLOR_RVA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_VLOR_RVA.sql
- Líneas del objeto: L14-L51
- Escribe: -
- Lee: RSGOS_VGNTES_VLRES
- Transacciones: -
- Errores que lanza: -20010 Error en el trigger. El valor de la tabla de valores no exis; -20011 Error en el trigger consultando el valor de la tabla de valo; -20012 Error en la transaccion. El valor del concepto en la tabla d; -20012 Error en la transaccion. El valor del concepto no puede ser 
- Trigger de RSGOS_VGNTES_AVLOR: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_VLOR_RVL

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_VLOR_RVL.sql
- Líneas del objeto: L17-L80
- Escribe: -
- Lee: RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_VLRES, VLRES_PRDCTO
- Transacciones: -
- Errores que lanza: -20501 No encontr� la parametrizaci�n del concepto ; -20502 Error obteniendo el valor base del concepto ; -20503 Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Amp; -20504 Error en el trigger TR_VLOR_RVL. Consultando el valor de la ; -20505 Error en el trigger.TR_VLOR_RVL. El valor de la tabla de Vlr; -20506 Error en el trigger TR_VLOR_RVL. Consultando el valor total ; -20507 Error en la trigger TR_VLOR_RVL. El valor asegurado no es ig
- Trigger de RSGOS_VGNTES_AVLOR: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_CNTRTOS_DEUDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_CNTRTOS_DEUDAS.sql
- Líneas del objeto: L15-L159
- Escribe: UPDATE DEUDAS_CLIENTES
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 ; -20500 ; -20500 ; -20500 ; -20500 ; -20500 ; -20500 ; -20500 
- Trigger de RSGOS_VGNTES_CNTRTOS: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RSGOS_VGNTES_CNTRTOS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RSGOS_VGNTES_CNTRTOS_CRM.sql
- Líneas del objeto: L15-L78
- Escribe: DELETE MIG_MOVIMIENTOS_CRM, DELETE MIG_RSGOS_VGNTES_CNTRTOS, INSERT MIG_MOVIMIENTOS_CRM, INSERT MIG_RSGOS_VGNTES_CNTRTOS
- Lee: MIG_RSGOS_VGNTES_CNTRTOS
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_VGNTES_CNTRTOS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RVC_FECHA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RVC_FECHA.sql
- Líneas del objeto: L12-L21
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 La fecha de iniciaci�n del contrato no puede ser mayor a la 
- Trigger de RSGOS_VGNTES_CNTRTOS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_NOV_CREAREGNOVEDAD

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_NOV_CREAREGNOVEDAD.sql
- Líneas del objeto: L12-L36
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_VGNTES_NVDDES: AFTER INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

