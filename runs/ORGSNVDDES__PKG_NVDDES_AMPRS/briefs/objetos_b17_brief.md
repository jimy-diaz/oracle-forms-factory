# Brief de objetos de base de datos: lote 17

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b17.json.

## ROUTINE:INSERTA_RECHAZO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__INSERTA_RECHAZO_1.sql
- Líneas del objeto: L1-L34
- Escribe: INSERT NVDDES_RCHZDAS
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Llama a: -

## ROUTINE:NOVEDAD_JURIDICO_AMPARO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__NOVEDAD_JURIDICO_AMPARO_1.sql
- Líneas del objeto: L1-L76
- Escribe: -
- Lee: AVSOS_SNSTROS, DDAS_VGNTES_ARRNDMNTOS
- Transacciones: -
- Errores que lanza: -
- Llama a: -

## ROUTINE:PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_DETALLE_OPERACION_CREAR_DATOS_CONTRATO_1.sql
- Líneas del objeto: L5674-L5846
- Escribe: INSERT DATOS_CONTRATOS, UPDATE DATOS_CONTRATOS
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 Error en el ingreso de datos del contrato 
- Llama a: FECHA_INGRESO_SEG, PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO, PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO

## ROUTINE:PKG_DETALLE_OPERACION.PRC_REINGRESO_SEGURO#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_DETALLE_OPERACION_PRC_REINGRESO_SEGURO_1.sql
- Líneas del objeto: L1426-L1723
- Escribe: -
- Lee: AMPROS_PRDCTO, RCHZOS_NVDDES, RSGOS_RCBOS_AVLOR
- Transacciones: COMMIT
- Errores que lanza: -20501 ; -20501 ; -20503 El c�digo arrojado como error no existe. Consulte al adminis; -20504 No se puede realizar el reingreso al seguro. ; -20501 ; -20501 ; -20233 ; -20501 Error en ativar la cobertura ..
- Llama a: INSERTAR_AUDITORIA, PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION, PKG_DETALLE_OPERACION.FUN_TRAER_FECHA, PKG_DETALLE_OPERACION.PRC_BUSCAR_TASA_REINGRESO, PKG_DETALLE_OPERACION.PRC_COPIAR_NOVEDADES, PKG_DETALLE_OPERACION.PRC_REINGRESA_CONTRATO, PKG_DETALLE_OPERACION.PRC_VALIDAR_SEGURO, PKG_LIQUIDACION_ORDEN_PAGO.PRC_ACTIVA_COBERTURA, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.PRC_VALIDA_MANUAL

## ROUTINE:PKG_INTERFACE_TRONADOR.PRC_VALOR_PRIMA#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_INTERFACE_TRONADOR_PRC_VALOR_PRIMA_1.sql
- Líneas del objeto: L51-L186
- Escribe: -
- Lee: AMPROS_PRDCTO, DIRECCIONES, RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
- Transacciones: -
- Errores que lanza: -20501 El amparo no existe en la aplicaci�n.; -20501 El concepto no existe en la aplicaci�n.; -20501 Error obteniendo la prima de hogar.; -20501 Error obteniendo la prima de hogar.; -20501 Error en direcci�n ; -20502 Error en direcci�n ; -20502 Error en obtener prima de asistencia 
- Llama a: -

## ROUTINE:PKG_NOVEDADES_WEB_JAVA.PRC_RLZAR_AMNTO_CP#1

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\ROUTINE__PKG_NOVEDADES_WEB_JAVA_PRC_RLZAR_AMNTO_CP_1.sql
- Líneas del objeto: L2792-L2984
- Escribe: -
- Lee: RSGOS_VGNTES_AVLOR, VLRES_PRDCTO
- Transacciones: -
- Errores que lanza: -
- Llama a: PKG_OPERACION.PRC_CALC_VLR_NETO_SIN_IVA, PKG_OPERACION.PRC_NOVEDADES, PKG_OPERACION.VALIDA_IVA_CLAUSULA_PENAL

