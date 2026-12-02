# Brief de objetos de base de datos: lote 7

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b7.json.

## TRIGGER:AUD_BRRDO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__AUD_BRRDO.sql
- Líneas del objeto: L11-L19
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 Error en trigger AUD_BRRDO, la liquidacion esta terminada, n
- Trigger de LQDCNES_DTLLE: BEFORE DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_LQDCNES_DTLLE_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_LQDCNES_DTLLE_CRM.sql
- Líneas del objeto: L14-L77
- Escribe: DELETE MIG_LQDCNES_DTLLE, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_LQDCNES_DTLLE, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_LQDCNES_DTLLE
- Transacciones: -
- Errores que lanza: -
- Trigger de LQDCNES_DTLLE: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_LQDCNES_DTLLE_SNSTROS_RN

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_LQDCNES_DTLLE_SNSTROS_RN.sql
- Líneas del objeto: L16-L50
- Escribe: INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_AVSOS_SNSTROS, VLRES_LQDCION
- Transacciones: -
- Errores que lanza: -
- Trigger de LQDCNES_DTLLE: AFTER UPDATE por fila; WHEN: NEW.LQT_ESTDO_LQDCION = '03'
- Columnas que sobrescribe: -

## TRIGGER:TRG_VALIDA_FECHA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_VALIDA_FECHA.sql
- Líneas del objeto: L13-L72
- Escribe: -
- Lee: LQDCNES
- Transacciones: -
- Errores que lanza: -20500 Error en trigger TRG_VALIDA_FECHA, en la consulta del period; -20501 Error en trigger TRG_VALIDA_FECHA, en la consulta de la fech; -20502 Error en trigger TRG_VALIDA_FECHA, en la consulta de la fech; -20503 Error en trigger TRG_VALIDA_FECHA, La fecha hasta es mayor a
- Trigger de LQDCNES_DTLLE: BEFORE UPDATE, INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_AUD_ACTLZCION

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_AUD_ACTLZCION.sql
- Líneas del objeto: L19-L125
- Escribe: INSERT ADTRIAS, INSERT LQDCNES_DTLLE_BK, INSERT LQDCNES_DTLLE_IMG
- Lee: AVSOS_SNSTROS, SSPNSNES_SNSTROS
- Transacciones: -
- Errores que lanza: -20500 Error en trigger TR_AUD_ACTLZCION, La fecha hasta es mayor a; -20501 Error en trigger TR_AUD_ACTLZCION..; -20501 Error en trigger TR_AUD_ACTLZCION..; -20500 Error en trigger TR_AUD_ACTLZCION. AUDITORIA LQDCNES_DTLLE_I
- Trigger de LQDCNES_DTLLE: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_PLZAS_ANTCPDO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_PLZAS_ANTCPDO.sql
- Líneas del objeto: L12-L48
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20500 Debe actualizar la marca de pago anticipado porque la forma ; -20501 Debe quitar la marca de pago anticipado porque la forma de g; -20500 Debe actualizar la marca de pago anticipado porque la forma ; -20501 Debe quitar la marca de pago anticipado porque la forma de g; -20502 Esta intentando actualizar a una forma de giro que tiene fec
- Trigger de PLZAS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

