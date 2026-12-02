# Brief de objetos de base de datos: lote 13

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b13.json.

## TRIGGER:TRG_SSPNSNES_SNSTROS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_SSPNSNES_SNSTROS_CRM.sql
- Líneas del objeto: L15-L77
- Escribe: DELETE MIG_MOVIMIENTOS_CRM, DELETE MIG_SSPNSNES_SNSTROS, INSERT MIG_MOVIMIENTOS_CRM, INSERT MIG_SSPNSNES_SNSTROS
- Lee: MIG_SSPNSNES_SNSTROS
- Transacciones: -
- Errores que lanza: -
- Trigger de SSPNSNES_SNSTROS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:B_VLRES_DDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__B_VLRES_DDAS.sql
- Líneas del objeto: L11-L26
- Escribe: INSERT VLRES_DDAS_IMG
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de VLRES_DDAS: BEFORE DELETE, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_VLRES_DDAS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VLRES_DDAS_CRM.sql
- Líneas del objeto: L15-L94
- Escribe: DELETE MIG_MOVIMIENTOS_CRM, DELETE MIG_VLRES_DDAS, INSERT MIG_MOVIMIENTOS_CRM, INSERT MIG_VLRES_DDAS, UPDATE MIG_VLRES_DDAS
- Lee: MIG_VLRES_DDAS
- Transacciones: -
- Errores que lanza: -
- Trigger de VLRES_DDAS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_VLRES_LQDCION_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VLRES_LQDCION_CRM.sql
- Líneas del objeto: L14-L86
- Escribe: DELETE MIG_MOVIMIENTOS_CRM, DELETE MIG_VLRES_LQDCION, INSERT MIG_MOVIMIENTOS_CRM, INSERT MIG_VLRES_LQDCION
- Lee: MIG_VLRES_LQDCION
- Transacciones: -
- Errores que lanza: -
- Trigger de VLRES_LQDCION: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRI_ACT_DDAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRI_ACT_DDAS.sql
- Líneas del objeto: L17-L255
- Escribe: UPDATE DDAS_PLZAS, UPDATE VLRES_DDAS
- Lee: DDAS_PLZAS, LQDCNES_DTLLE, VLRES_PRDCTO
- Transacciones: -
- Errores que lanza: -20501 Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20506 Error consultando el tipo del concepto... ; -20502 Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz; -20502 Error en trigger TRI_ACT_DDA.Insertando la deuda de la poliz; -20503 Error en trigger TRI_ACT_DDA.No encontro registro en <LQT> ; -20504 No actualiz� deudas polizas de la desocupacion ; -20505 Error actualizando deudas polizas de la desocupacion ; -20506 No actualiz� la deuda del inquilino en la desocupacion ; -20507 Error actualizando la deuda del inquilino en la desocupacion; -20504 No actualiz� deudas polizas de la desocupacion ; -20505 Error actualizando deudas polizas de la desocupacion 
- Trigger de VLRES_LQDCION: AFTER UPDATE, INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRI_ACT_LIQUI

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRI_ACT_LIQUI.sql
- Líneas del objeto: L14-L114
- Escribe: INSERT VLRES_LQDCION_BK, INSERT VLRES_LQDCION_IMG
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 El concepto para la liquidacion no es valido.; -20020 Error en el trigger TRI_ACT_LIQUI ; -20020 Error en el trigger TRI_ACT_LIQUI ; -20020 Error en el trigger TR_ACT_LIQ.AL INSERTAR; -20021 Error en el trigger TRI_ACT_LIQUI.
- Trigger de VLRES_LQDCION: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

