# Brief de objetos de base de datos: lote 12

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b12.json.

## TRIGGER:TRI_FCHA_NVDAD

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRI_FCHA_NVDAD.sql
- Líneas del objeto: L11-L35
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20002 Error en trigger, la fecha de novedad no puede ser mayor a l; -20004 Error en trigger, la fecha de novedad no puede ser mayor a l
- Trigger de RSGOS_VGNTES_NVDDES: BEFORE UPDATE, INSERT por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TR_CNV_INTEGRAL

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TR_CNV_INTEGRAL.sql
- Líneas del objeto: L15-L55
- Escribe: -
- Lee: CNV_RADICACIONES
- Transacciones: -
- Errores que lanza: -20107 Error trigger TR_cnv_integral tabla rsgos_vgntes_nvddes.
- Trigger de RSGOS_VGNTES_NVDDES: BEFORE INSERT por fila; WHEN: -
- Columnas que sobrescribe: RIVN_VLOR_DFRNCIA

## TRIGGER:ACTUALIZA_PGO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__ACTUALIZA_PGO.sql
- Líneas del objeto: L12-L63
- Escribe: INSERT AUDTRIAS_SLCTDES
- Lee: -
- Transacciones: -
- Errores que lanza: -20101 Error al insertar PRMTROS 
- Trigger de SLCTDES_ESTDIOS: BEFORE UPDATE, INSERT, DELETE por fila; WHEN: -
- Columnas que sobrescribe: SES_DEUDA

## TRIGGER:TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.sql
- Líneas del objeto: L4-L91
- Escribe: INSERT AEW_SINC_NVDDES_SAI
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de SLCTDES_ESTDIOS: AFTER INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_DESTINO_TIPO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_DESTINO_TIPO.sql
- Líneas del objeto: L12-L41
- Escribe: INSERT AUDTRIAS_SLCTDES
- Lee: -
- Transacciones: -
- Errores que lanza: -20101 Error al insertar en auditoria Destino de Inmueble. TRG_DEST; -20102 Error al insertar en auditoria Tipo de Inmueble . TRG_DESTIN
- Trigger de SLCTDES_ESTDIOS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_HSTRCO_SSPNSNES

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_HSTRCO_SSPNSNES.sql
- Líneas del objeto: L12-L35
- Escribe: INSERT HSTRCO_SSPNSNES
- Lee: -
- Transacciones: -
- Errores que lanza: -20101 Error al insertar en Historico de Suspensiones.. TRG_HSTRCO_
- Trigger de SSPNSNES_SNSTROS: AFTER UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

