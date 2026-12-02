# Brief de objetos de base de datos: lote 3

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b3.json.

## TRIGGER:TRG_DATOS_CONTRATO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DATOS_CONTRATO.sql
- Líneas del objeto: L15-L65
- Escribe: INSERT DATOS_CONTRATOS_HISTORICO
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 
- Trigger de DATOS_CONTRATOS: BEFORE DELETE, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DDAS_ARRNDTRIOS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DDAS_ARRNDTRIOS_CRM.sql
- Líneas del objeto: L16-L40
- Escribe: INSERT MIG_DDAS_ARRNDTRIOS, INSERT MIG_MOVIMIENTOS_CRM
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de DDAS_ARRNDTRIOS: AFTER UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DEUDOR_DEUDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DEUDOR_DEUDAS.sql
- Líneas del objeto: L17-L137
- Escribe: UPDATE DEUDAS_CLIENTES, UPDATE DEUDORES
- Lee: DEUDAS_CLIENTES, TIPOS_DEUDORES
- Transacciones: -
- Errores que lanza: -20501 Error al actualizar la tabla de deudas_clientes en TRG_DEUDO; -20502 Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE; -20503 Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA; -20504 Error al actualizar la tabla de deudas_clientes en TRG_DEUDO; -20505 Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE; -20506 Error al actualizar la tabla de Deudores en TRG_DEUDOR_DEUDA; -20505 Error al consultar la secuencia de la deuda en TRG_DEUDOR_DE; -20506 Error al actualizar en la tabla de Deudores en TRG_DEUDOR_DE
- Trigger de DDAS_ARRNDTRIOS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_INDUCCIONES_DDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_INDUCCIONES_DDAS.sql
- Líneas del objeto: L15-L50
- Escribe: INSERT NVDDES_DTCRDTO
- Lee: SLCTDES_ESTDIOS
- Transacciones: -
- Errores que lanza: -20501 Error insertando la solicitud en novedades datacr�dito ; -20501 Error consultando la solicitud 
- Trigger de DDAS_ARRNDTRIOS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DDAS_PLZAS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DDAS_PLZAS_CRM.sql
- Líneas del objeto: L15-L79
- Escribe: DELETE MIG_DDAS_PLZAS, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_DDAS_PLZAS, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_DDAS_PLZAS
- Transacciones: -
- Errores que lanza: -
- Trigger de DDAS_PLZAS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_VALIDA_DDPLZAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VALIDA_DDPLZAS.sql
- Líneas del objeto: L11-L19
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 Error, la fecha de ingreso del reintegro es diferente a la d
- Trigger de DDAS_PLZAS: AFTER INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

