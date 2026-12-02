# Brief de objetos de base de datos: lote 5

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b5.json.

## TRIGGER:TRG_DIRECCIONES

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DIRECCIONES.sql
- Líneas del objeto: L14-L37
- Escribe: INSERT DIRECCIONES_HIS
- Lee: -
- Transacciones: -
- Errores que lanza: -20550 Error en trigger trg_direcciones historico 
- Trigger de DIRECCIONES: BEFORE UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DRCCNES_SNSTROS_RN

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DRCCNES_SNSTROS_RN.sql
- Líneas del objeto: L14-L39
- Escribe: INSERT MIG_MOVIMIENTOS_CRM
- Lee: AVSOS_SNSTROS
- Transacciones: -
- Errores que lanza: -
- Trigger de DIRECCIONES: AFTER UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DTLLE_DCMNTOS_SNSTRO_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DTLLE_DCMNTOS_SNSTRO_CRM.sql
- Líneas del objeto: L15-L71
- Escribe: DELETE MIG_DTLLE_DCMNTOS_SNSTRO, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_DTLLE_DCMNTOS_SNSTRO, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_DTLLE_DCMNTOS_SNSTRO
- Transacciones: -
- Errores que lanza: -
- Trigger de DTLLE_DCMNTOS_SNSTRO: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_HSTRCO_DTLLE_DCMNTOS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_HSTRCO_DTLLE_DCMNTOS.sql
- Líneas del objeto: L13-L35
- Escribe: INSERT HSTRCO_DTLLE_DCMNTOS
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de DTLLE_DCMNTOS_SNSTRO: BEFORE DELETE, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_SECUENCIA_INCONSISTENCIAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_SECUENCIA_INCONSISTENCIAS.sql
- Líneas del objeto: L14-L27
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de INCONSISTENCIAS_DEUDAS: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: FECHA_CREACION, USUARIO

## TRIGGER:TRG_VALIDA_ERROR_DEUDA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VALIDA_ERROR_DEUDA.sql
- Líneas del objeto: L11-L23
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de INCONSISTENCIAS_DEUDAS: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

