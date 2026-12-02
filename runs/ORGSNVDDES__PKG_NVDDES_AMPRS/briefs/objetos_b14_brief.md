# Brief de objetos de base de datos: lote 14

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b14.json.

## TRIGGER:TRI_DDCNES_ATMTCAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRI_DDCNES_ATMTCAS.sql
- Líneas del objeto: L13-L50
- Escribe: INSERT ADTRIAS
- Lee: LQDCNES_DTLLE
- Transacciones: -
- Errores que lanza: -20020 Error en la consulta de la liquidaci�n. TRI_DDCNES_ATMTCAS ; -20021 Error en el trigger TRI_DDCNES_ATMTCAS 
- Trigger de VLRES_LQDCION: AFTER UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_ACTUALIZACION

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_ACTUALIZACION.sql
- Líneas del objeto: L12-L22
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 Error en el trigger TR_ACTUALIZACION de liquidaciones 
- Trigger de VLRES_LQDCION_IMG: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## ROUTINE:ACTUALIZAR_TASA#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__ACTUALIZAR_TASA_1.sql
- Líneas del objeto: L1-L556
- Escribe: INSERT ADTRIAS, INSERT RSGOS_VGNTES_NVDDES, UPDATE ACMLDOS_AMPRO, UPDATE CRTFCDOS, UPDATE PLZAS, UPDATE RSGOS_VGNTES, UPDATE RSGOS_VGNTES_AMPRO, UPDATE RSGOS_VGNTES_NVDDES, UPDATE RSMEN_NVDDES_CRTFCDO
- Lee: CRTFCDOS, PLZAS, PRMTROS, RSGOS_VGNTES_AMPRO, RSGOS_VGNTES_NVDDES, SLCTDES_ESTDIOS
- Transacciones: COMMIT, ROLLBACK
- Errores que lanza: -
- Llama a: BUSCAR_PERIODO

## ROUTINE:BORRAR_LIQUIDACION_NEG#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__BORRAR_LIQUIDACION_NEG_1.sql
- Líneas del objeto: L1-L88
- Escribe: DELETE LQDCNES, DELETE LQDCNES_DTLLE, DELETE VLRES_LQDCION
- Lee: LQDCNES_DTLLE
- Transacciones: -
- Errores que lanza: -20501 No Borro valores liquidacion ; -20502 Borrando valores liquidacion ; -20503 Borrando lqdcnes dtlle ; -20504 Borrando lqdcnes ; -20505 No borro lqdcnes 
- Llama a: -

## ROUTINE:BUSCAR_CERTIFICADO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__BUSCAR_CERTIFICADO_1.sql
- Líneas del objeto: L1-L37
- Escribe: -
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -
- Llama a: BUSCAR_PERIODO

## ROUTINE:BUSCAR_PERIODO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__BUSCAR_PERIODO_1.sql
- Líneas del objeto: L1-L28
- Escribe: -
- Lee: PRMTROS
- Transacciones: -
- Errores que lanza: -
- Llama a: -

