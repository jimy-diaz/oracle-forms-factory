# Brief de objetos de base de datos: lote 6

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b6.json.

## TRIGGER:TRG_AUD_LIMITES

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_AUD_LIMITES.sql
- Líneas del objeto: L16-L53
- Escribe: INSERT ADTRIA_CNTRLES, INSERT DTLLE_CNTRLES
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 Error. Al Insertar en la tabla de ADTRIA_CNTRLES de limites.; -20501 Error. Al Insertar en la tabla de DTLLE_CNTRLES de limites..
- Trigger de LMTES_IND_RSGOS: BEFORE UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_HSTRCO_LIMITES

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_HSTRCO_LIMITES.sql
- Líneas del objeto: L15-L47
- Escribe: INSERT HSTRCO_LMTES_IND
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 Error. Al Insertar en la tabla de HSTRCO_LMTES_ de limites..
- Trigger de LMTES_IND_RSGOS: BEFORE UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_LMTES_IND_RSGOS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_LMTES_IND_RSGOS_CRM.sql
- Líneas del objeto: L15-L81
- Escribe: DELETE MIG_LMTES_IND_RSGOS, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_LMTES_IND_RSGOS, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_LMTES_IND_RSGOS
- Transacciones: -
- Errores que lanza: -
- Trigger de LMTES_IND_RSGOS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_LIMITE_DEUDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_LIMITE_DEUDAS.sql
- Líneas del objeto: L15-L30
- Escribe: UPDATE DEUDAS_CLIENTES
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de LMTES_IND_RSGOS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_LQDCNES_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_LQDCNES_CRM.sql
- Líneas del objeto: L15-L91
- Escribe: DELETE MIG_LQDCNES, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_LQDCNES, INSERT MIG_MOVIMIENTOS_CRM
- Lee: AVSOS_SNSTROS, MIG_LQDCNES
- Transacciones: -
- Errores que lanza: -
- Trigger de LQDCNES: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_LQD_FCHA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_LQD_FCHA.sql
- Líneas del objeto: L14-L63
- Escribe: INSERT LQDCNES_BK
- Lee: FCHAS_PGO
- Transacciones: -
- Errores que lanza: -20501 La fecha de pago no se encuentra vigente ; -20502 Error en estado de la fecha ; -20503 Error insertando auditoria en lqdcnes_bk ; -20504 Error insertando auditoria en lqdcnes_bk 
- Trigger de LQDCNES: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

