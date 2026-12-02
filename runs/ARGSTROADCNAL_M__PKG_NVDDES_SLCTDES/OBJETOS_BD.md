# Objetos de base de datos: ARGSTROADCNAL_M

**Generado por la fábrica de reglas:** 2026-11-24  
**Origen:** repositorio de la base (`C:\Proyectos\Bolivar-SAI-apis\psai-admsisa-oracle-db\Base Datos`), análisis léxico sin LLM. Profundidad de la cascada: 2.

| Medida | Valor |
|---|---|
| Triggers analizados | 18 |
| Triggers deshabilitados (no analizados) | 10 |
| Rutinas analizadas (paquete y sueltas) | 28 |
| Objetos sin fuente disponible | 0 |
| Objetos cortados por la profundidad | 0 |
| Objetos INVALID | 0 |
| Tablas que la forma escribe | 19 |

## 1. Triggers de base de datos por tabla

`DESCONOCIDO`: el diccionario de la base no tiene datos de esa tabla; `NO_CONFIRMADO`: el trigger está en el repositorio pero no en `ALL_TRIGGERS`.

### `ARRNDTRIOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ADTRIA_BRRDO_SLCTDES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | ADTRIA_CMBIO_CDLAS | - | -20104: Error en Trigger ADTRIA_BRRDO_SLCTDES. , -20105: Error en Trigger ADTRIA_BRRDO_SLCTDES.  | Sí | 0 |
| `TR_NUEVA` | AFTER | INSERT | Sí | - | ENABLED | ARCHVO_ARRNDTRIOS | - | - | No | 0 |
### `CNCPTOS_DTLLE_RCBOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `CP_ESTADOCTARCBOS` | BEFORE | INSERT, DELETE, UPDATE | Sí | - | ENABLED | - | - | - | No | 0 |
| `TRG_CNCPTOS_DTLLE_RCBOS_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_CNCPTOS_DTLLE_RCBOS, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
### `DIRECCIONES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_DIRECCIONES` | BEFORE | UPDATE, DELETE | Sí | - | ENABLED | DIRECCIONES_HIS | - | -20550: Error en trigger trg_direcciones historico  | Sí | 0 |
| `TRG_DRCCNES_SNSTROS_RN` | AFTER | UPDATE (UPDATE OF DI_DIRECCION, DI_DIVPOL_CODIGO) | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
### `DTLLES_RCBOS_CJA`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_ACTUALIZA_SCRSL` | AFTER | INSERT | Sí | - | ENABLED | RCBOS_CJA | - | -20550: Error actualizando la sucursal......  | No | 0 |
| `TRG_DTLLES_RCBOS_CJA_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_DTLLES_RCBOS_CJA, MIG_MOVIMIENTOS_CRM | - | - | No | 0 |
### `FCTRCION_SLCTDES`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRI_ESTDO_PGO` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | FCS_PGDO | - | No | 0 |
### `PRSNAS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PRSNAS_CRM` | BEFORE | INSERT | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_PRSNAS | - | - | No | 0 |
### `RCBOS_CJA`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `TRG_PGOS_CNCRSO` | BEFORE | UPDATE | Sí | - | ENABLED | - | - | -20100: Error en trigger TRG_PGOS_CNCRSO. En el procedimiento PR_VAL | No | 0 |
| `TRG_RCBOS_CJA_CRM` | BEFORE | INSERT, UPDATE, DELETE | Sí | - | ENABLED | MIG_MOVIMIENTOS_CRM, MIG_RCBOS_CJA | - | - | No | 0 |
| `TRG_RECUADO_EMP` | BEFORE | UPDATE | Sí | - | ENABLED | OBLIGACIONES_PAGAR | - | -20507: , -20507: , -20507: , -20507:  | No | 0 |
| `UPD_ESTADOCTARCBOS` | BEFORE | INSERT, UPDATE | Sí | - | ENABLED | - | RCC_USRIO | -20501: No se puden usar este numero de recibo de Caja | No | 0 |
### `SLCTDES_ESTDIOS`

| Trigger | Momento | Eventos | Por fila | WHEN | Estado | Escribe | Sobrescribe | Lanza error | Usa USER | Nivel |
|---|---|---|---|---|---|---|---|---|---|---|
| `ACTUALIZA_PGO` | BEFORE | UPDATE, INSERT, DELETE | Sí | - | ENABLED | AUDTRIAS_SLCTDES | SES_DEUDA | -20101: Error al insertar PRMTROS  | Sí | 0 |
| `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | AFTER | INSERT, UPDATE | Sí | - | ENABLED | AEW_SINC_NVDDES_SAI | - | - | No | 0 |
| `TRG_DESTINO_TIPO` | BEFORE | UPDATE | Sí | - | ENABLED | AUDTRIAS_SLCTDES | - | -20101: Error al insertar en auditoria Destino de Inmueble. TRG_DEST, -20102: Error al insertar en auditoria Tipo de Inmueble . TRG_DESTIN | Sí | 0 |
| `TR_CNV_SOLICITUDES` | AFTER | INSERT | Sí | - | ENABLED | CNV_RADICACIONES | - | -20102: Error al insertar en Cnv_Radicaciones . TR_CNV_SOLICITUDES  | No | 0 |

## 2. Cascada de escrituras

Cada fila es una escritura (de la forma o de un objeto analizado) que dispara triggers.

| Origen | Tabla | Operaciones | Triggers que se disparan |
|---|---|---|---|
| `TRG_ACTUALIZA_SCRSL` | `RCBOS_CJA` | UPDATE | `TRG_PGOS_CNCRSO`, `TRG_RCBOS_CJA_CRM`, `TRG_RECUADO_EMP`, `UPD_ESTADOCTARCBOS` |
| forma | `ARRNDTRIOS` | DELETE, INSERT, UPDATE | `ADTRIA_BRRDO_SLCTDES`, `TR_NUEVA` |
| forma | `CNCPTOS_DTLLE_RCBOS` | INSERT | `CP_ESTADOCTARCBOS`, `TRG_CNCPTOS_DTLLE_RCBOS_CRM` |
| forma | `DIRECCIONES` | INSERT, UPDATE | `TRG_DIRECCIONES`, `TRG_DRCCNES_SNSTROS_RN` |
| forma | `DTLLES_RCBOS_CJA` | INSERT, UPDATE | `TRG_ACTUALIZA_SCRSL`, `TRG_DTLLES_RCBOS_CJA_CRM` |
| forma | `FCTRCION_SLCTDES` | INSERT, UPDATE | `TRI_ESTDO_PGO` |
| forma | `PRSNAS` | INSERT | `TRG_PRSNAS_CRM` |
| forma | `RCBOS_CJA` | INSERT, UPDATE | `TRG_PGOS_CNCRSO`, `TRG_RCBOS_CJA_CRM`, `TRG_RECUADO_EMP`, `UPD_ESTADOCTARCBOS` |
| forma | `SLCTDES_ESTDIOS` | DELETE, INSERT, UPDATE | `ACTUALIZA_PGO`, `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI`, `TRG_DESTINO_TIPO`, `TR_CNV_SOLICITUDES` |

## 3. Rutinas de paquetes y rutinas sueltas

Incluye las rutinas del mismo paquete que alcanza la rutina invocada.

| Rutina | Args | Estado | Visibilidad | Límites | Lee | Escribe | Llama a (otros objetos) | Transacción | Nivel |
|---|---|---|---|---|---|---|---|---|---|
| `ASIGNAR_ANALISTA_UNIDAD` | 5 | DESCONOCIDO | publica | verificados | SLCTDES_ESTDIOS | - | - | - | 0 |
| `BUSCAR_ANTERIOR` | 2 | DESCONOCIDO | publica | verificados | ARRNDTRIOS | - | - | - | 0 |
| `DIGITO_CHEQUEO` | 1 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `INSERTA_LOG_AUDITORIA` | 9 | DESCONOCIDO | publica | verificados | - | INSERT LOG_AUDITORIA | - | COMMIT, (autónoma) | 0 |
| `JURIDICO_ANALISIS` | 4 | DESCONOCIDO | publica | verificados | ARRNDTRIOS, AVSOS_SNSTROS | - | - | - | 0 |
| `NUMERACIONR.BORRAR_RELACION` | 1 | DESCONOCIDO | privada | verificados | - | DELETE RLCION_RCBOS_CJA | - | - | 0 |
| `NUMERACIONR.INSERTA_NUMERO` | 4 | DESCONOCIDO | privada | verificados | - | - | - | - | 0 |
| `NUMERACIONR.TRAE_NUMERO` | 5 | DESCONOCIDO | privada | verificados | - | - | - | - | 0 |
| `NUMERACIONR.TRAE_SECUENCIA` | 5 | DESCONOCIDO | publica | verificados | CG_REF_CODES | - | - | COMMIT, (autónoma) | 0 |
| `NUMERACIONR.TRAE_SECUENCIA` | 6 | DESCONOCIDO | publica | verificados | CG_REF_CODES | - | - | COMMIT, (autónoma) | 0 |
| `PKG_OPERACION.FUN_VALOR_IVA` | 0 | DESCONOCIDO | publica | verificados | PRMTROS | - | - | - | 0 |
| `PKG_TERCEROS_WRAPPER.CREA_TERCERO_JURIDICO` | 4 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PKG_TERCEROS_WRAPPER.CREA_TERCERO_NATURAL` | 4 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | 4 | DESCONOCIDO | publica | verificados | A5021113, A5021115, A5021122 | UPDATE A5021113 | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | 5 | DESCONOCIDO | publica | verificados | A5021115, A5021122 | INSERT A5021122, UPDATE A5021122 | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | 13 | DESCONOCIDO | publica | verificados | A1000702, A1000900, A5021100, A5021109, A5021113 | INSERT A5021113 | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | 3 | DESCONOCIDO | publica | verificados | A5021113, A5021115 | UPDATE A5021113 | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | 4 | DESCONOCIDO | publica | verificados | A5021113, A5021115 | INSERT A5021115, UPDATE A5021115 | - | - | 0 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | 7 | DESCONOCIDO | publica | verificados | A5021113 | - | - | - | 0 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | 8 | DESCONOCIDO | publica | verificados | - | INSERT AUDITORIA_RESTRING | - | - | 0 |
| `PK_TERCEROS.F_DIRECCION_D` | 2 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PK_TERCEROS.F_DIRECCION_TERCERO` | 3 | DESCONOCIDO | publica | verificados | V_DIVISION_POLITICAS | - | - | - | 0 |
| `PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES` | 2 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PK_TERCEROS.F_NOMBRES` | 2 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `PK_TERCEROS.PRC_DIRECCIONES` | 1 | DESCONOCIDO | publica | verificados | V_DIRECCIONES | - | - | - | 0 |
| `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | 4 | DESCONOCIDO | publica | verificados | - | - | - | - | 0 |
| `VERIFICAR_ASEGURABILIDAD` | 2 | DESCONOCIDO | publica | verificados | RSGOS_VGNTES_NITS | - | - | - | 0 |
| `VERIFICAR_ESPECIAL` | 3 | DESCONOCIDO | publica | verificados | ARCHVO_ESPCIAL | - | - | - | 0 |

## 4. Control transaccional de la base

COMMIT y ROLLBACK (no autónomos) alcanzables desde cada rutina que invoca la forma. Son la fuente de la sección de transacción del diseño.

| Rutina invocada | Sentencia | Dónde | Ruta de llamadas |
|---|---|---|---|

## 5. Errores que lanza la base (`RAISE_APPLICATION_ERROR`)

El paquete debe traducirlos a sus códigos de resultado.

| Objeto | Código | Mensaje | Línea |
|---|---|---|---|
| `ACTUALIZA_PGO` | -20101 | Error al insertar PRMTROS  | 60 |
| `ADTRIA_BRRDO_SLCTDES` | -20104 | Error en Trigger ADTRIA_BRRDO_SLCTDES.  | 25 |
| `ADTRIA_BRRDO_SLCTDES` | -20105 | Error en Trigger ADTRIA_BRRDO_SLCTDES.  | 35 |
| `NUMERACIONR.BORRAR_RELACION` | -20010 | Error en TRAE_SECUENCIA.  | 22 |
| `NUMERACIONR.TRAE_NUMERO` | -20010 | Error en TRAENUMERO  | 78 |
| `NUMERACIONR.TRAE_SECUENCIA` | -20015 | Error en traer el nombre de secuencia TRAE_SECUENCIA.  | 153 |
| `NUMERACIONR.TRAE_SECUENCIA` | -20010 | Error en TRAE_SECUENCIA.  | 173 |
| `NUMERACIONR.TRAE_SECUENCIA` | -20015 | Error en traer el nombre de secuencia TRAE_SECUENCIA.  | 239 |
| `NUMERACIONR.TRAE_SECUENCIA` | -20010 | Error en TRAE_SECUENCIA.  | 257 |
| `PKG_OPERACION.FUN_VALOR_IVA` | -20501 | No Se Encontro el Valor del I.V.A. | 182 |
| `PKG_OPERACION.FUN_VALOR_IVA` | -20501 | No Se Encontro el Valor del I.V.A. | 184 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20023 | Datos invalidos para el Procedimiento Cerrar_liq | 353 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20024 | error dato 1122-oracle: | 378 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20062 | no se encontro liquidacion para cerrar: | 402 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20026 | errro 1113-oracle: | 405 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20027 | valor concepto desc.  | 412 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20028 | errror 1113-oracle: | 429 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | -20058 | no hay datos para cerrar-: | 435 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | -20017 | Datos invalidos para el Procedimiento det_concepto | 277 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | -20019 | datos sin encabezado, o esta cerrado | 287 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | -20033 | error oracle update datos 1122- oracle:   | 311 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | -20022 | error oracle insert datos 1122- oracle:   | 331 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20001 | Datos invalidos para el procedimiento 			Nuevo Documento | 49 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20003 | Tercero no existe en la 				Tabla de Terceros  | 68 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20005 | Compania no existe a1000900 | 79 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20007 | subtipo no definido tabla a5021109 | 89 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20057 | concepto de cobro no existe a5021100 | 100 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20059 | Oficina no existe a1000702 | 110 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20008 | Registro ya existe, datos 1113 | 121 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20009 | error insertar datos, 1113-oracle: | 171 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20010 | error datos, 1113-oracle:  | 176 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | -20011 | este es otro error: | 188 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | -20029 | Datos invalidos para el Procedimiento procesa sai | 452 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | -20031 | Informacion no se puede procesar | 464 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | -20033 | Informacion no se puede procesar-1115 | 475 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | -20035 | error update estado-oracle | 487 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | -20011 | Datos invalidos para el Procedimiento Detalle_Documento | 201 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | -20013 | datos sin encabezado, o esta cerrado | 211 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | -20014 | error datos 1115-oracle: | 222 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | -20028 | error actualizando datos 1115-oracle: | 237 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | -20016 | error oracle insert datos 1115- oracle:   | 255 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | -20045 | Datos invalidos para el Procedimiento verifica estado | 582 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | -20046 | no encontro liquidacion  | 593 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | -20047 | duplicada liquidacion  | 597 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | -20048 | error oracle:  | 601 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 869 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 873 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20503 | Error insertando la auditor�a de restringidos  | 895 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20507 | Error insertando la auditor�a de restringidos  | 899 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20502 | Error consultando si el cliente es cliente restringido  | 915 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | -20501 | Error consultando si el cliente es cliente restringido  | 917 |
| `PK_TERCEROS.F_DIRECCION_D` | -20700 | error consultando los nombres del tercero  | 476 |
| `PK_TERCEROS.F_NOMBRES` | -20700 | error consultando los nombres del tercero  | 414 |
| `TRG_ACTUALIZA_SCRSL` | -20550 | Error actualizando la sucursal......  | 37 |
| `TRG_DESTINO_TIPO` | -20101 | Error al insertar en auditoria Destino de Inmueble. TRG_DESTINO_TIPO  | 22 |
| `TRG_DESTINO_TIPO` | -20102 | Error al insertar en auditoria Tipo de Inmueble . TRG_DESTINO_TIPO  | 35 |
| `TRG_DIRECCIONES` | -20550 | Error en trigger trg_direcciones historico  | 32 |
| `TRG_PGOS_CNCRSO` | -20100 | Error en trigger TRG_PGOS_CNCRSO. En el procedimiento PR_VALORES_LIQUIDADOS  | 33 |
| `TRG_RECUADO_EMP` | -20507 | - | 51 |
| `TRG_RECUADO_EMP` | -20507 | - | 79 |
| `TRG_RECUADO_EMP` | -20507 | - | 103 |
| `TRG_RECUADO_EMP` | -20507 | - | 113 |
| `TR_CNV_SOLICITUDES` | -20102 | Error al insertar en Cnv_Radicaciones . TR_CNV_SOLICITUDES  | 69 |
| `UPD_ESTADOCTARCBOS` | -20501 | No se puden usar este numero de recibo de Caja | 15 |

## 6. Objetos no analizados

`DISABLED`: no se dispara; `sin_fuente`: falta en el repositorio (ver `objetos_bd_consultas.json`); `profundidad`: usa `--profundidad` mayor para seguir la cascada.

| Objeto | Tipo | Motivo | Origen |
|---|---|---|---|
| `TRDELSA_ADMSISAARRNDTRIOS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE ARRNDTRIOS |
| `TRINSSA_ADMSISARCBOS_CJA` | trigger | DISABLED | forma -> INSERT,UPDATE RCBOS_CJA |
| `TRUPDSA_ADMSISAARRNDTRIOS` | trigger | DISABLED | forma -> DELETE,INSERT,UPDATE ARRNDTRIOS |
| `TRUPDSA_ADMSISACNCPTOS_DTLLE_` | trigger | DISABLED | forma -> INSERT CNCPTOS_DTLLE_RCBOS |
| `TRUPDSA_ADMSISADIRECCIONES` | trigger | DISABLED | forma -> INSERT,UPDATE DIRECCIONES |
| `TRUPDSA_ADMSISADTLLES_RCBOS_C` | trigger | DISABLED | forma -> INSERT,UPDATE DTLLES_RCBOS_CJA |
| `TRUPDSA_ADMSISAOBLIGACIONES_P` | trigger | DISABLED | trigger TRG_RECUADO_EMP -> UPDATE OBLIGACIONES_PAGAR |
| `TRUPDSA_ADMSISARCBOS_CJA` | trigger | DISABLED | forma -> INSERT,UPDATE RCBOS_CJA |
| `TRUPDSA_ADMSISARLCION_RCBOS_C` | trigger | DISABLED | forma -> INSERT RLCION_RCBOS_CJA |
| `TRUPDSA_ADMSISARSLTDOS_ARRNDT` | trigger | DISABLED | forma -> INSERT RSLTDOS_ARRNDTRIOS |

## 7. Anexo: fuentes

| Objeto | Archivo | Líneas | Origen | Modificado |
|---|---|---|---|---|
| `ASIGNAR_ANALISTA_UNIDAD` | `Funciones/ASIGNAR_ANALISTA_UNIDAD.fnc` | 1-40 | local | 2025-03-21T13:13:31-05:00 |
| `BUSCAR_ANTERIOR` | `Funciones/BUSCAR_ANTERIOR.fnc` | 1-44 | local | 2025-03-21T13:13:31-05:00 |
| `DIGITO_CHEQUEO` | `Funciones/DIGITO_CHEQUEO.fnc` | 1-39 | local | 2025-03-21T13:13:31-05:00 |
| `INSERTA_LOG_AUDITORIA` | `Procedimientos/INSERTA_LOG_AUDITORIA.prc` | 1-53 | local | 2025-03-21T13:13:31-05:00 |
| `JURIDICO_ANALISIS` | `Procedimientos/JURIDICO_ANALISIS.prc` | 1-71 | local | 2025-03-21T13:13:31-05:00 |
| `NUMERACIONR.BORRAR_RELACION` | `Packages/NUMERACIONR.pkb` | 14-24 | local | 2025-03-21T13:13:31-05:00 |
| `NUMERACIONR.INSERTA_NUMERO` | `Packages/NUMERACIONR.pkb` | 81-97 | local | 2025-03-21T13:13:31-05:00 |
| `NUMERACIONR.TRAE_NUMERO` | `Packages/NUMERACIONR.pkb` | 46-79 | local | 2025-03-21T13:13:31-05:00 |
| `NUMERACIONR.TRAE_SECUENCIA` | `Packages/NUMERACIONR.pkb` | 99-182 | local | 2025-03-21T13:13:31-05:00 |
| `NUMERACIONR.TRAE_SECUENCIA` | `Packages/NUMERACIONR.pkb` | 184-266 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_OPERACION.FUN_VALOR_IVA` | `Packages/PKG_OPERACION.pkb` | 163-187 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_TERCEROS_WRAPPER.CREA_TERCERO_JURIDICO` | `Packages/PKG_TERCEROS_WRAPPER.pkb` | 26-37 | local | 2025-03-21T13:13:31-05:00 |
| `PKG_TERCEROS_WRAPPER.CREA_TERCERO_NATURAL` | `Packages/PKG_TERCEROS_WRAPPER.pkb` | 12-23 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.CERRAR_LIQUIDACION` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 340-440 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.DET_CONCEPTO` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 264-339 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.NUEVO_DOCU` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 22-189 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.PROCESADO_SAI` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 441-495 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.TOTAL_CONCEPTO` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 190-263 | local | 2025-03-21T13:13:31-05:00 |
| `PK_INTER_TESO_SAI_INT.VERIFICA_ESTADO` | `Packages/PK_INTER_TESO_SAI_INT.pkb` | 572-605 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.CLIENTE_RESTRINGIDO` | `Packages/PK_TERCEROS.pkb` | 818-919 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_DIRECCION_D` | `Packages/PK_TERCEROS.pkb` | 467-477 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_DIRECCION_TERCERO` | `Packages/PK_TERCEROS.pkb` | 507-532 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_ESTANDARIZACION_DIRECCIONES` | `Packages/PK_TERCEROS.pkb` | 1039-1196 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.F_NOMBRES` | `Packages/PK_TERCEROS.pkb` | 391-415 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.PRC_DIRECCIONES` | `Packages/PK_TERCEROS.pkb` | 154-165 | local | 2025-03-21T13:13:31-05:00 |
| `PK_TERCEROS.PRC_VALIDAR_DIRECCION` | `Packages/PK_TERCEROS.pkb` | 1200-1335 | local | 2025-03-21T13:13:31-05:00 |
| `VERIFICAR_ASEGURABILIDAD` | `Funciones/VERIFICAR_ASEGURABILIDAD.fnc` | 1-36 | local | 2025-03-21T13:13:31-05:00 |
| `VERIFICAR_ESPECIAL` | `Procedimientos/VERIFICAR_ESPECIAL.prc` | 1-33 | local | 2025-03-21T13:13:31-05:00 |
| `ACTUALIZA_PGO` | `Triggers/ACTUALIZA_PGO.trg` | 12-63 | local | 2025-03-21T13:13:31-05:00 |
| `ADTRIA_BRRDO_SLCTDES` | `Triggers/ADTRIA_BRRDO_SLCTDES.trg` | 13-40 | local | 2025-03-21T13:13:31-05:00 |
| `CP_ESTADOCTARCBOS` | `Triggers/CP_ESTADOCTARCBOS.trg` | 11-37 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_ACTUALIZA_SCRSL` | `Triggers/TRG_ACTUALIZA_SCRSL.trg` | 14-42 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI` | `Triggers/TRG_AEW_SINC_NVDAD_SLCTDES_ESTDIOS_SAI.trg` | 4-91 | local | 2026-03-12T08:50:56-05:00 |
| `TRG_CNCPTOS_DTLLE_RCBOS_CRM` | `Triggers/TRG_CNCPTOS_DTLLE_RCBOS_CRM.trg` | 15-89 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DESTINO_TIPO` | `Triggers/TRG_DESTINO_TIPO.trg` | 12-41 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DIRECCIONES` | `Triggers/TRG_DIRECCIONES.trg` | 14-37 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DRCCNES_SNSTROS_RN` | `Triggers/TRG_DRCCNES_SNSTROS_RN.trg` | 14-39 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_DTLLES_RCBOS_CJA_CRM` | `Triggers/TRG_DTLLES_RCBOS_CJA_CRM.trg` | 15-78 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PGOS_CNCRSO` | `Triggers/TRG_PGOS_CNCRSO.trg` | 13-40 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_PRSNAS_CRM` | `Triggers/TRG_PRSNAS_CRM.trg` | 15-69 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RCBOS_CJA_CRM` | `Triggers/TRG_RCBOS_CJA_CRM.trg` | 15-75 | local | 2025-03-21T13:13:31-05:00 |
| `TRG_RECUADO_EMP` | `Triggers/TRG_RECUADO_EMP.trg` | 15-121 | local | 2025-03-21T13:13:31-05:00 |
| `TRI_ESTDO_PGO` | `Triggers/TRI_ESTDO_PGO.trg` | 11-22 | local | 2025-03-21T13:13:31-05:00 |
| `TR_CNV_SOLICITUDES` | `Triggers/TR_CNV_SOLICITUDES.trg` | 14-75 | local | 2025-03-21T13:13:31-05:00 |
| `TR_NUEVA` | `Triggers/TR_NUEVA.trg` | 13-36 | local | 2025-03-21T13:13:31-05:00 |
| `UPD_ESTADOCTARCBOS` | `Triggers/UPD_ESTADOCTARCBOS.trg` | 11-25 | local | 2025-03-21T13:13:31-05:00 |

## 8. Limitaciones

- El análisis es léxico: no resuelve alcance de variables ni evalúa condiciones. Una escritura dentro de un `IF` aparece igual que una incondicional.
- Un trigger `UPDATE OF <columnas>` se considera disparado por cualquier `UPDATE`; no se compara contra las columnas del `SET`.
- El SQL dinámico se lista, pero sus tablas no se pueden resolver.
- Las llamadas a rutinas sueltas se detectan por nombre; un nombre usado como variable puede dar un falso enlace.
- El repositorio local es un volcado: confirma las fechas de modificación contra `ALL_OBJECTS` si importa.
