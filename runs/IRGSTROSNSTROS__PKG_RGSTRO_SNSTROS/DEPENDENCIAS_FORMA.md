# Dependencias de IRGSTROSNSTROS

Fuente: `IRGSTROSNSTROS_CLEAN.fmt` (15493 líneas). Análisis léxico, sin LLM.

## Formas que llama (13 distintas, 13 llamadas)

| Forma | Modo | Botón / item | Etiqueta | Trigger | Permiso | Parámetros | GLOBAL que fija | .fmt / doc en el repo | Línea |
|---|---|---|---|---|---|---|---|---|---|
| IDVLCIONCNTRTOS | CALL_FORM | DEVOLUCION | Devolución de Contratos | WHEN-BUTTON-PRESSED | IDVLCIONCNTRTOS | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | sí / sí | 1244 |
| ICNTRTOS | CALL_FORM | CONTRATOS | Contrato de Arrendamiento | WHEN-BUTTON-PRESSED | ICNTRTOS | p_codigo_modulo, p_nombre_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_nombre_compania, p_nombre_sucursal, p_permisos | SOLICITUD | sí / sí | 1289 |
| ILIQUIDACION_CNSLTA | CALL_FORM | LIQUIDACION | Liquidación | WHEN-BUTTON-PRESSED | - | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_codigo_sucursal, p_nombre_compania, p_nombre_sucursal, p_permisos | FECHA, SOLICITUD | sí / sí | 1331 |
| IDSCPCION | CALL_FORM | DESOCUPA | Desocupación | WHEN-BUTTON-PRESSED | IDSCPCION | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_codigo_sucursal, p_nombre_compania, p_nombre_sucursal, p_permisos | SOLICITUD | sí / sí | 1385 |
| IAMNTOSVLOR | CALL_FORM | AUMENTOS | Aumentos de Valor Asegurado | WHEN-BUTTON-PRESSED | IAMNTOSVLOR | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_nombre_compania, p_codigo_sucursal, p_nombre_sucursal, p_permisos | FECHA, SOLICITUD | sí / sí | 1446 |
| ARRENCED | CALL_FORM | CONSULTACEDULA | Consulta de Cédulas | WHEN-BUTTON-PRESSED | ARRENCED | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_nombre_compania, p_codigo_sucursal, p_nombre_sucursal, p_permisos | FECHA, SOLICITUD | sí / sí | 1496 |
| CESTDOCNCTA_JURIDICO | CALL_FORM | ESTADO_CUENTA | Estado de Cuenta | WHEN-BUTTON-PRESSED | - | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_codigo_sucursal, p_nombre_compania, p_nombre_sucursal | FECHA, SOLICITUD | sí / sí | 1536 |
| IRGSTROBJCNES | CALL_FORM | OBJECION | Registro de Objeciones | WHEN-BUTTON-PRESSED | IRGSTROBJCNES | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | no / no | 1581 |
| IORDNESPGO | CALL_FORM | ORDENES | Ordenas de Pago | WHEN-BUTTON-PRESSED | IORDNESPGO | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | no / no | 1623 |
| ISSPNSIONPGOS | CALL_FORM | SUSPENSION | Suspensiones | WHEN-BUTTON-PRESSED | ISSPNSIONPGOS | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | sí / sí | 1665 |
| IRGSTROCNDCNDOS | CALL_FORM | CONDICIONADOS | Pagos Condicionados | WHEN-BUTTON-PRESSED | IRGSTROCNDCNDOS | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | no / no | 1707 |
| ICMBIO_SNSTRO | CALL_FORM | CAMBIO_SNSTRO | Cambio Fecha de Mora | WHEN-BUTTON-PRESSED | ICMBIO_SNSTRO | p_codigo_modulo, p_codigo_usuario, p_codigo_compañia, p_codigo_sucursal, p_permisos | SOLICITUD | sí / sí | 1749 |
| ILIQUIDACION | CALL_FORM | CNSLTA_LQDCION | Cambio Fecha de Pago | WHEN-BUTTON-PRESSED | - | p_codigo_modulo, p_codigo_usuario, p_nombre_modulo, p_codigo_compañia, p_codigo_sucursal, p_nombre_compania, p_nombre_sucursal, p_permisos | FECHA, SOLICITUD | sí / sí | 1804 |

## Variables GLOBAL (canal compartido con otras formas)

Una GLOBAL que la forma lee pero solo inicializa en nulo (`DEFAULT_VALUE`) la llena otra forma. Se omiten las `CG$...` que genera Designer.

| GLOBAL | Usos | La escribe esta forma |
|---|---|---|
| SOLICITUD | 17 | sí |
| CAMBIO_FECHA | 14 | sí |
| PERIODOS | 13 | sí |
| VLDO | 11 | sí |
| GENERA | 11 | sí |
| RETIRO | 11 | sí |
| NOVEDAD_AUMENTO | 7 | sí |
| ADICIONALES | 7 | sí |
| YA_GENERO | 7 | sí |
| SUMAR | 5 | sí |
| FECHA | 5 | sí |
| DIRECCION | 5 | sí |
| PRIMER | 4 | sí |
| INSERTAR_RECUPERACION | 4 | sí |
| ROL | 4 | sí |
| FCHA_DSCPCION | 3 | **solo la inicializa en nulo: la llena otra forma** |
| PERIODO | 1 | sí |

## Segundo nivel: qué hacen las formas llamadas

| Forma llamada | Formas que a su vez llama | Llamadas a rutinas de novedades | Códigos de novedad que compara |
|---|---|---|---|
| ARRENCED | - | - | - |
| CESTDOCNCTA_JURIDICO | CDDCIONATMTCACON, CESTDOCNCTA_JURIDICO_TODAS, CESTDOCNCTA_PLZAS, CNSLTA_ATRZDOR_GIROS, CNSLTA_CNDCNDOS, CNSLTA_IORDNESPGO, CNSLTA_OBJCNES, CNSLTA_SRVCIOS, COBRVCNES, CONSULTA_BITACORA_JEFATURA, IAMNTOSVLOR, ICNSLTA_CMBIO_FCHA, ICNSLTA_SLCTUD_RVRSNES, ICNTRTOS_CNSLTA, IDSCPCION, IDVLCIONCNTRTOS, ILIQUIDACION_CNSLTA, ISSPNSIONPGOS_CNSLTA, JRGSTROPDRES, LOV_DDAS_ARRN, OCNSLTA_PLZAINDVDUAL, OPLZASARRNDMNTO, RCBOS_CJA_ANULA | - | - |
| IAMNTOSVLOR | - | PKG_OPERACION.PRC_NOVEDADES (6) | - |
| ICMBIO_SNSTRO | - | - | - |
| ICNTRTOS | IAMNTOSVLOR | - | - |
| IDSCPCION | JATRZCNES_RVRSNES | - | - |
| IDVLCIONCNTRTOS | ISSPNSIONPGOS_CNSLTA, JATRZCNES_RVRSNES | - | - |
| ILIQUIDACION | - | - | - |
| ILIQUIDACION_CNSLTA | - | - | - |
| IORDNESPGO | sin .fmt en el repositorio | - | - |
| IRGSTROBJCNES | sin .fmt en el repositorio | - | - |
| IRGSTROCNDCNDOS | sin .fmt en el repositorio | - | - |
| ISSPNSIONPGOS | - | - | - |

## Novedades

### Rutinas de novedades que invoca

| Rutina | Llamadas |
|---|---|
| PKG_OPERACION.PRC_NOVEDADES | 4 |

### Tablas y columnas de novedades que menciona

| Nombre | Menciones |
|---|---|
| RSGOS_RCBOS_NVDAD | 3 |
| REN_TPO_NVDAD | 3 |
| REN_FCHA_NVDAD | 2 |
| RCHZOS_NVDDES | 1 |
| RSGOS_VGNTES_NVDDES | 1 |

### Códigos de novedad comparados en el código

| Campo | Códigos |
|---|---|
| REN_TPO_NVDAD | 02, 04 |
