# Brief de objetos de base de datos: lote 10

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b10.json.

## TRIGGER:TRG_RVA_ASIS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RVA_ASIS.sql
- Líneas del objeto: L13-L38
- Escribe: -
- Lee: TRFA_AMPROS_PRDCTO
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_VGNTES_AMPRO: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: RVA_VLOR_BSE_INDCE

## TRIGGER:TR_CNV_ASEGURADOS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_CNV_ASEGURADOS.sql
- Líneas del objeto: L17-L253
- Escribe: INSERT CNV_ASEGURADOS, INSERT CNV_RADICACIONES
- Lee: CNV_CONVENIO_PARTICULAR, CNV_RADICACIONES, PLZAS, PRMTROS
- Transacciones: -
- Errores que lanza: -25002 Error en la B�squeda del Iva.; -20101 Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES; -20101 Error. Convenio No Puede ser Retroactivo. TR_CNV_SOLICITUDES; -20102 Error al insertar en Cnv_Asegurados . TR_CNV_SOLICITUDES 
- Trigger de RSGOS_VGNTES_AMPRO: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: RVA_TSA_AMPRO, RVA_VLOR_PRMA_ANUAL, RVA_VLOR_PRMA_NTA

## TRIGGER:TRG_AUMENTO_HOGAR

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_AUMENTO_HOGAR.sql
- Líneas del objeto: L18-L119
- Escribe: -
- Lee: AMPROS_PRDCTO, PLZAS
- Transacciones: -
- Errores que lanza: -20501 Error en consulta del amparo..; -20501 ; -20501 Erorr en prc_aumento_hogar..; -20502 Error en el valor asegurado..; -20503 La fecha de ingreso al seguro es nula..; -20504 Error en la fecha de ingreso al seguro..; -20505 Error consultando la fecha de pago de la p�liza..; -20506 Error en la consulta de la p�liza..
- Trigger de RSGOS_VGNTES_AVLOR: AFTER UPDATE; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_AUMNTO_HOGAR

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_AUMNTO_HOGAR.sql
- Líneas del objeto: L11-L45
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_VGNTES_AVLOR: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_BIU_RSGOS_VGNTES_AVLOR_RVA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_BIU_RSGOS_VGNTES_AVLOR_RVA.sql
- Líneas del objeto: L13-L34
- Escribe: -
- Lee: CG_REF_CODES
- Transacciones: -
- Errores que lanza: -20010 No se permite registrar valores negativos para las solicitud
- Trigger de RSGOS_VGNTES_AVLOR: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DEUDA_VASGRDO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DEUDA_VASGRDO.sql
- Líneas del objeto: L14-L120
- Escribe: UPDATE DEUDAS_CLIENTES
- Lee: DEUDAS_CLIENTES
- Transacciones: -
- Errores que lanza: -20506 Error actualizando valor asegurado en deudas clientes en TRG; -20506 Error actualizando valor asegurado admon en deudas clientes ; -20506 Error actualizando valor asegurado en deudas clientes en TRG; -20506 Error actualizando valor asegurado en deudas clientes en TRG; -20506 Error actualizando valor asegurado en deudas clientes en TRG; -20506 Error actualizando valor asegurado en deudas clientes en TRG
- Trigger de RSGOS_VGNTES_AVLOR: AFTER UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

