# Brief de objetos de base de datos: lote 16

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b16.json.

## ROUTINE:FU_RESTA_MES30#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__FU_RESTA_MES30_1.sql
- Líneas del objeto: L1-L80
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Llama a: F_ESBISIESTO

## ROUTINE:INMUEBLE#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INMUEBLE_1.sql
- Líneas del objeto: L1-L166
- Escribe: INSERT RSGOS_VGNTES_NVDDES, UPDATE DIRECCIONES
- Lee: ARRNDTRIOS, RSGOS_VGNTES_AMPRO
- Transacciones: -
- Errores que lanza: -20501 No se puede realizar la novedad no cumple con pol�ticas de h
- Llama a: PKG_OPERACION.FUN_ANEXO_HOGAR, PKG_OPERACION.FUN_SERVICIO_ASISTENCIA

## ROUTINE:INSERTAR_AUDITORIA#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INSERTAR_AUDITORIA_1.sql
- Líneas del objeto: L1-L24
- Escribe: INSERT ADTRIAS
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Llama a: -

## ROUTINE:INSERTAR_CERTIFICADO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INSERTAR_CERTIFICADO_1.sql
- Líneas del objeto: L1-L140
- Escribe: INSERT CRTFCDOS, UPDATE CNSCTVOS_EXTRCTOS, UPDATE PLZAS
- Lee: CNSCTVOS_EXTRCTOS, PLZAS
- Transacciones: -
- Errores que lanza: -20501 NO EXISTE LA POLIZA; -20501 NO EXISTE NUMERACION PARA LOS EXTRACTOS; -20502 ERROR AL EXTRAER LA NUMERACION PARA LOS EXTRACTOS; -20503 NO EXISTE NUMERACION PARA LOS EXTRACTOS; -20504 ERROR AL ACTUALIZAR LA NUMERACION PARA LOS EXTRACTOS; -20505 NO PUDO INSERTAR EN CERTIFICADOS.; -20506 NO PUDO INSERTAR EN CERTIFICADOS.
- Llama a: -

## ROUTINE:INSERTAR_REGISTRO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INSERTAR_REGISTRO_1.sql
- Líneas del objeto: L1-L20
- Escribe: INSERT CSNES_PLZAS
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 
- Llama a: -

## ROUTINE:INSERTA_CONCEPTO_LIQUIDACION#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INSERTA_CONCEPTO_LIQUIDACION_1.sql
- Líneas del objeto: L1-L242
- Escribe: INSERT LQDCNES, INSERT LQDCNES_DTLLE, INSERT VLRES_LQDCION, UPDATE VLRES_LQDCION
- Lee: LQDCNES, LQDCNES_DTLLE, VLRES_PRDCTO
- Transacciones: -
- Errores que lanza: -20801 Error insertando los valores de la liquidacion. < CNCPTO_VLO; -20801 Error insertando los valores de la liquidacion.; -20800 Error actualizando los valores de la liquidacion.; -20803 No pudo Adicionar la Liquidacion ; -20804 Error al insertar la liquidacion; -20805 No pudo Adicionar la Liquidacion ; -20806 No adiciono la liquidacion, tipo ya existe; -20806 Error insertando el detalle de la liquidacion.
- Llama a: -

