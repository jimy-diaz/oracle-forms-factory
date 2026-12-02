# Brief de objetos de base de datos: lote 9

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b9.json.

## TRIGGER:TRG_NOV_CREAREGINOVEDAD

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_NOV_CREAREGINOVEDAD.sql
- Líneas del objeto: L12-L36
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_RCBOS_NVDAD: AFTER INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBO_NVDAD_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBO_NVDAD_AUX_POL_IND.sql
- Líneas del objeto: L17-L259
- Escribe: INSERT RSGOS_RCBOS_NVDAD_AUX_POL_IND, UPDATE RSGOS_RCBOS_NVDAD_AUX_POL_IND
- Lee: PLZAS, RSGOS_RCBOS_AUX_POL_IND
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_NVDAD_AUX_POL_I; -20001 Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicit; -20001 Error Insertando Tabla RSGOS_RCBOS_NVDAD_AUX_POL_IND Solicit
- Trigger de RSGOS_RCBOS_NVDAD: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBO_NVLOR_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBO_NVLOR_AUX_POL_IND.sql
- Líneas del objeto: L16-L141
- Escribe: INSERT RSGOS_RCBOS_NVLOR_AUX_POL_IND
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_NVLOR_AUX_POL_I; -20001 Error Insertando Tabla RSGOS_RCBOS_NVLOR_AUX_POL_IND Solicit
- Trigger de RSGOS_RCBOS_NVLOR: AFTER INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBO_VLOR_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBO_VLOR_AUX_POL_IND.sql
- Líneas del objeto: L16-L136
- Escribe: INSERT RSGOS_RCBO_VLOR_AUX_POL_IND
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBO_VLOR_AUX_POL_IND; -20001 Error Insertando Tabla RSGOS_RCBO_VLOR_AUX_POL_IND Solicitud
- Trigger de RSGOS_RCBO_VLOR: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:RVI_UK

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__RVI_UK.sql
- Líneas del objeto: L11-L30
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de RSGOS_VGNTES: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:ADT_TASAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__ADT_TASAS.sql
- Líneas del objeto: L13-L27
- Escribe: INSERT ADTRIA_CMBIO_TSA
- Lee: -
- Transacciones: -
- Errores que lanza: -20101 Error al insertar Auditoria de Cambio de Tasas
- Trigger de RSGOS_VGNTES_AMPRO: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

