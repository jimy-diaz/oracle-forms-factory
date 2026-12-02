# Brief de objetos de base de datos: lote 4

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b4.json.

## TRIGGER:TR_BRRDO_DDAS_PLZAS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_BRRDO_DDAS_PLZAS.sql
- Líneas del objeto: L12-L28
- Escribe: INSERT DDAS_PLZAS_IMG
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de DDAS_PLZAS: BEFORE DELETE, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_EST_DDA_POL

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_EST_DDA_POL.sql
- Líneas del objeto: L12-L29
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 
- Trigger de DDAS_PLZAS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: DDP_PGDO

## TRIGGER:TR_MRCAS_CMPRMSO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_MRCAS_CMPRMSO.sql
- Líneas del objeto: L12-L49
- Escribe: UPDATE CMPRMSOS_RNTGROS
- Lee: CMPRMSOS_RNTGROS
- Transacciones: -
- Errores que lanza: -20500 
- Trigger de DDAS_PLZAS: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_REIN_DEUDAS_CLIENTES

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_REIN_DEUDAS_CLIENTES.sql
- Líneas del objeto: L17-L72
- Escribe: UPDATE DEUDAS_CLIENTES
- Lee: PRDCTO_RCDO
- Transacciones: -
- Errores que lanza: -
- Trigger de DDAS_PLZAS: AFTER INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DETALLE_CASOS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DETALLE_CASOS.sql
- Líneas del objeto: L13-L44
- Escribe: INSERT HSTRCO_DETALLE_CASOS
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de DETALLE_CASOS_COBRAR: BEFORE DELETE, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DT_CSOS_CBRAR_SNSTROS_RN

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DT_CSOS_CBRAR_SNSTROS_RN.sql
- Líneas del objeto: L15-L35
- Escribe: INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_AVSOS_SNSTROS
- Transacciones: -
- Errores que lanza: -
- Trigger de DETALLE_CASOS_COBRAR: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

