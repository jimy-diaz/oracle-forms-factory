# Brief de objetos de base de datos: lote 8

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b8.json.

## TRIGGER:TRG_PLZAS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_PLZAS_CRM.sql
- Líneas del objeto: L15-L75
- Escribe: DELETE MIG_MOVIMIENTOS_CRM, DELETE MIG_PLZAS, INSERT MIG_MOVIMIENTOS_CRM, INSERT MIG_PLZAS
- Lee: MIG_PLZAS
- Transacciones: -
- Errores que lanza: -
- Trigger de PLZAS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_PLZAS_FAC

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_PLZAS_FAC.sql
- Líneas del objeto: L13-L147
- Escribe: INSERT ESTDOS_PLZAS, INSERT HSTRCOS_PLZAS
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 Error guardando auditor�a de la p�liza 
- Trigger de PLZAS: AFTER UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RCBOS_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RCBOS_AUX_POL_IND.sql
- Líneas del objeto: L16-L253
- Escribe: INSERT RSGOS_RCBOS_AUX_POL_IND, UPDATE RSGOS_RCBOS_AUX_POL_IND
- Lee: PLZAS
- Transacciones: ROLLBACK
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_AUX_POL_IND - S; -20001 Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20001 Error Insertando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: ; -20002 Error Actualizando Tabla RSGOS_RCBOS_AUX_POL_IND Solicitud: 
- Trigger de RSGOS_RCBOS: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBOS_AMP_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBOS_AMP_AUX_POL_IND.sql
- Líneas del objeto: L16-L239
- Escribe: INSERT RSGOS_RCBOS_AMPRO_AUX_POL_IND
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_AMPRO_AUX_POL_I; -20001 Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicit; -20001 Error Insertando Tabla RSGOS_RCBOS_AMPRO_AUX_POL_IND Solicit
- Trigger de RSGOS_RCBOS_AMPRO: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBOS_AVLR_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBOS_AVLR_AUX_POL_IND.sql
- Líneas del objeto: L16-L150
- Escribe: INSERT RSGOS_RCBOS_AVLOR_AUX_POL_IND
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_AVLOR_AUX_POL_I; -20001 Error Insertando Tabla RSGOS_RCBOS_AVLOR_AUX_POL_IND Solicit
- Trigger de RSGOS_RCBOS_AVLOR: AFTER INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_RGOS_RBOS_NITS_AUX_POL_IND

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_RGOS_RBOS_NITS_AUX_POL_IND.sql
- Líneas del objeto: L16-L178
- Escribe: INSERT RSGOS_RCBOS_NITS_AUX_POL_IND
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -20001 No se encuentra Tipo de Plza; -20001 Error Consultado Tipo Movimiento RSGOS_RCBOS_NITS_AUX_POL_IN; -20001 Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu; -20001 Error Insertando Tabla RSGOS_RCBOS_NITS_AUX_POL_IND Solicitu
- Trigger de RSGOS_RCBOS_NITS: AFTER INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

