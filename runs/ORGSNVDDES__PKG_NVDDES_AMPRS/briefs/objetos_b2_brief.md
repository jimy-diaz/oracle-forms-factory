# Brief de objetos de base de datos: lote 2

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b2.json.

## TRIGGER:TRG_VALDA_VLD

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VALDA_VLD.sql
- Líneas del objeto: L13-L39
- Escribe: INSERT VLRES_DDAS
- Lee: VLRES_DDAS, VLRES_SNSTROS
- Transacciones: -
- Errores que lanza: -20501 Error insertando los conceptos en vlres_ddas al desistir el 
- Trigger de AVSOS_SNSTROS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_ESTDO_CMPRMSO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_ESTDO_CMPRMSO.sql
- Líneas del objeto: L15-L110
- Escribe: INSERT ADTRIA_CNTRLES, INSERT DTLLE_CNTRLES
- Lee: -
- Transacciones: -
- Errores que lanza: -20504 Error. Al Insertar en la tabla de ADTRIA_CNTRLES; -20505 Error. Al Insertar en la tabla de DTLLE_CNTRLES; -20500 
- Trigger de CMPRMSOS_RNTGROS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: CMR_ESTDO

## TRIGGER:TRG_DOBLE_CRTFCDO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DOBLE_CRTFCDO.sql
- Líneas del objeto: L11-L17
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de CRTFCDOS: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DOBLE_CRTFCDO_AFT

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DOBLE_CRTFCDO_AFT.sql
- Líneas del objeto: L12-L24
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20019 Existe un certificado con la misma fecha de producci�n. 
- Trigger de CRTFCDOS: AFTER INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_ACT_CER

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_ACT_CER.sql
- Líneas del objeto: L13-L37
- Escribe: -
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20019 Error en el trigger TR_ACT_CER. Con el numero de la poliza.; -20020 Error en el trigger TR_ACT_CER. El certificado ya esta cerra
- Trigger de CRTFCDOS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_CSNES_PLZAS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_CSNES_PLZAS_CRM.sql
- Líneas del objeto: L15-L78
- Escribe: DELETE MIG_CSNES_PLZAS, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_CSNES_PLZAS, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_CSNES_PLZAS
- Transacciones: -
- Errores que lanza: -
- Trigger de CSNES_PLZAS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

