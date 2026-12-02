# Brief de objetos de base de datos: lote 19

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b19.json.

## ROUTINE:PKG_SINIESTROS.FUN_FCHA_PAGO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_SINIESTROS_FUN_FCHA_PAGO_1.sql
- Líneas del objeto: L749-L833
- Escribe: -
- Lee: FORMAS_GIRO, POLIZAS_CIERRES
- Transacciones: -
- Errores que lanza: -20910 Error en la consulta de la forma de giro de la poliza..; -20811 Error. La forma de pago de la poliza no esta parametrizada e; -20808 Error en la consulta de la fecha de pago..; -20807 Error en la consulta de la fecha de pago..
- Llama a: PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA, PKG_SINIESTROS.FUN_TPO_SNSTRO, PKG_SINIESTROS.FUN_VALIDA_ORDEN

## ROUTINE:PKG_SINIESTROS.FUN_FECHA_PAGO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_SINIESTROS_FUN_FECHA_PAGO_1.sql
- Líneas del objeto: L838-L938
- Escribe: -
- Lee: FORMAS_GIRO, POLIZAS_CIERRES
- Transacciones: -
- Errores que lanza: -20809 Error en la consulta de la forma de giro de la poliza..; -20808 Error en la consulta del tipo de siniestro..; -20811 Error. La forma de pago de la poliza no esta parametrizada l; -20811 Error. La forma de pago de la poliza no esta parametrizada e; -20808 Error en la consulta de la fecha de pago..; -20807 Error en la consulta de la fecha de pago..
- Llama a: PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA, PKG_SINIESTROS.FUN_TIPO_SINIESTRO, PKG_SINIESTROS.FUN_TPO_SNSTRO, PKG_SINIESTROS.FUN_VALIDA_ORDEN, PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO

## ROUTINE:PKG_SINIESTROS.FUN_FECHA_PAGO#2

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_SINIESTROS_FUN_FECHA_PAGO_2.sql
- Líneas del objeto: L943-L1044
- Escribe: -
- Lee: FORMAS_GIRO, POLIZAS_CIERRES
- Transacciones: -
- Errores que lanza: -20809 Error en la consulta de la forma de giro de la poliza..; -20808 Error en la consulta del tipo de siniestro..; -20811 Error. La forma de pago de la poliza no esta parametrizada l; -20811 Error. La forma de pago de la poliza no esta parametrizada e; -20807 Error en la consulta de la fecha de pago..; -20809 Error en la consulta de la fecha de pago..
- Llama a: PKG_SINIESTROS.FUN_FORMA_GIRO_PLZA, PKG_SINIESTROS.FUN_TIPO_SINIESTRO, PKG_SINIESTROS.FUN_TPO_SNSTRO, PKG_SINIESTROS.FUN_VALIDA_ORDEN, PKG_SINIESTROS.FUN_VALIDA_ORDEN_TIPO

## ROUTINE:PK_TERCEROS.CLIENTE_RESTRINGIDO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PK_TERCEROS_CLIENTE_RESTRINGIDO_1.sql
- Líneas del objeto: L818-L919
- Escribe: INSERT AUDITORIA_RESTRING
- Lee: -
- Transacciones: -
- Errores que lanza: -20503 Error insertando la auditor�a de restringidos ; -20507 Error insertando la auditor�a de restringidos ; -20503 Error insertando la auditor�a de restringidos ; -20507 Error insertando la auditor�a de restringidos ; -20502 Error consultando si el cliente es cliente restringido ; -20501 Error consultando si el cliente es cliente restringido 
- Llama a: -

## ROUTINE:PK_TERCEROS.F_NOMBRES#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PK_TERCEROS_F_NOMBRES_1.sql
- Líneas del objeto: L391-L415
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20700 error consultando los nombres del tercero 
- Llama a: -

## ROUTINE:PK_TERCEROS.PRC_VALIDAR_DIRECCION#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PK_TERCEROS_PRC_VALIDAR_DIRECCION_1.sql
- Líneas del objeto: L1200-L1335
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Llama a: PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES

