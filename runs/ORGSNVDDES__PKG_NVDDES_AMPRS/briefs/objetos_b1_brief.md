# Brief de objetos de base de datos: lote 1

Explica cada objeto según tu prompt. Escribe el resultado en C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\resumen_b1.json.

## TRIGGER:ANULA_SINIESTRO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__ANULA_SINIESTRO.sql
- Líneas del objeto: L11-L28
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -20501 Error anulando el siniestro, el estado de pago es incorrecto; -20501 Error en el estado del siniestro. Esta intentando activar un
- Trigger de AVSOS_SNSTROS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:AUT_ESTDOS

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__AUT_ESTDOS.sql
- Líneas del objeto: L15-L42
- Escribe: INSERT ESTDOS_SNSTROS
- Lee: -
- Transacciones: -
- Errores que lanza: -20001 Error insertando auditoria de los estados de siniestros.
- Trigger de AVSOS_SNSTROS: BEFORE INSERT, UPDATE por fila; WHEN: -
- Columnas que sobrescribe: CLASIFICACION_CASO, FECHA_CLASIFICACION

## TRIGGER:CO532_TR_SINCRONIZA_SINIESTRO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__CO532_TR_SINCRONIZA_SINIESTRO.sql
- Líneas del objeto: L26-L95
- Escribe: INSERT CO532_AUD_DIST
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de AVSOS_SNSTROS: AFTER UPDATE por fila; WHEN: (new. SNA_FCHA_AVSO <> old. SNA_FCHA_AVSO or new.SNA_FCHA_SNSTRO <> old.SNA_FCHA_SNSTRO or new.SNA_VLOR_AVSDO <> old.SNA_VLOR_AVSDO or new.SNA_VLOR_CNSTTDO <> old.SNA_VLOR_CNSTTDO or new.SNA_VLOR_PGDO <> old.SNA_VLOR_PGDO or new.SNA_ESTDO_SNSTRO <> old.SNA_ESTDO_SNSTRO or new.SNA_ESTDO_PGO <> old.SNA_ESTDO_PGO or new.SNA_VLOR_GSTOS <> old.SNA_VLOR_GSTOS or new.SNA_FCHA_ESTDO <> old.SNA_FCHA_ESTDO) -- ogomez 19102018 --or new.SNA_FCHA_MDFCCION<>old.SNA_FCHA_MDFCCION)
- Columnas que sobrescribe: -

## TRIGGER:TRG_ACTUALIZA_ESTADO

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_ACTUALIZA_ESTADO.sql
- Líneas del objeto: L18-L356
- Escribe: INSERT INCONSISTENCIAS_DEUDAS, UPDATE DETALLE_CASOS_COBRAR, UPDATE DEUDAS_CLIENTES
- Lee: PLZAS
- Transacciones: -
- Errores que lanza: -
- Trigger de AVSOS_SNSTROS: BEFORE UPDATE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_AVSOS_SNSTROS_CRM

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_AVSOS_SNSTROS_CRM.sql
- Líneas del objeto: L15-L71
- Escribe: DELETE MIG_AVSOS_SNSTROS, DELETE MIG_MOVIMIENTOS_CRM, INSERT MIG_AVSOS_SNSTROS, INSERT MIG_MOVIMIENTOS_CRM
- Lee: MIG_AVSOS_SNSTROS
- Transacciones: -
- Errores que lanza: -
- Trigger de AVSOS_SNSTROS: BEFORE INSERT, UPDATE, DELETE por fila; WHEN: -
- Columnas que sobrescribe: -

## TRIGGER:TRG_NVDES_MVNTOS_RESERVA

- Código (con números de línea): C:\Proyectos\Bolivar-SAI-apis\PoC_Factory\runs\ORGSNVDDES__PKG_NVDDES_AMPRS\objetos_bd_codigo\TRIGGER__TRG_NVDES_MVNTOS_RESERVA.sql
- Líneas del objeto: L12-L41
- Escribe: -
- Lee: -
- Transacciones: -
- Errores que lanza: -
- Trigger de AVSOS_SNSTROS: COMPOUND UPDATE; WHEN: -
- Columnas que sobrescribe: -

