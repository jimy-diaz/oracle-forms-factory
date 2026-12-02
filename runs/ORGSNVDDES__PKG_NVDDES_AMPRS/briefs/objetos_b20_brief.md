# Brief de objetos de base de datos: lote 20

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b20.json.

## ROUTINE:PR_CORREGIR_LIQUIDACION#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PR_CORREGIR_LIQUIDACION_1.sql
- Líneas del objeto: L1-L177
- Escribe: UPDATE VLRES_LQDCION
- Lee: LQDCNES_DTLLE
- Transacciones: -
- Errores que lanza: -20501 Error extrayendo la fecha de pago. ; -20502 No encontro fecha de pago. 
- Llama a: FU_RESTA_MES30, INSERTA_CONCEPTO_LIQUIDACION, PKG_SINIESTROS.FUN_FECHA_PAGO

## ROUTINE:SUSPENSION_PAGOS_RETIRO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__SUSPENSION_PAGOS_RETIRO_1.sql
- Líneas del objeto: L1-L86
- Escribe: INSERT SSPNSNES_SNSTROS, UPDATE AVSOS_SNSTROS, UPDATE SSPNSNES_SNSTROS
- Lee: AVSOS_SNSTROS
- Transacciones: -
- Errores que lanza: -
- Llama a: -

## ROUTINE:TASAS#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__TASAS_1.sql
- Líneas del objeto: L1-L72
- Escribe: UPDATE RSGOS_VGNTES_AMPRO
- Lee: RSGOS_VGNTES_AMPRO
- Transacciones: COMMIT
- Errores que lanza: -
- Llama a: -

## ROUTINE:VERIFICAR_FACTURA_N#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__VERIFICAR_FACTURA_N_1.sql
- Líneas del objeto: L1-L66
- Escribe: INSERT DDAS_PLZAS
- Lee: LQDCNES_DTLLE
- Transacciones: -
- Errores que lanza: -20501 
- Llama a: -

