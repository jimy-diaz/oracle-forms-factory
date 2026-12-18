# Reporte de verificación: PKG_RGSTRO_SNSTROS

Procedimientos en el diseño: 170. Hallazgos: 5.

| Comprobación | Hallazgos | Estado |
|---|---|---|
| Estructura | 0 | OK |
| Dependencias | 0 | OK |
| Cobertura de escritura | 1 | FALLA |
| Campos de contexto y entrada | 0 | OK |
| Trazabilidad | 0 | OK |
| Granularidad | 4 | FALLA |
| Orden de definición | 0 | OK |
| Longitud de constantes | 0 | OK |
| Orden de declaración | 0 | OK |
| Tamaño de campos | 0 | OK |
| Transacción | 0 | OK |
| Estilo y seguridad | 0 | OK |
| Llamadas a paquetes hermanos | 0 | OK |
| Existencia en base de datos | 0 | OK |
| No verificable | 4 | NO VERIFICADO (ver sección al final) |
| Compilación en Oracle | - | VALID (2026-12-18, host 10.1.2.76) |

## Advertencias (no bloquean)

- PRC_CARGAR_MARCAS_DESEMPLEO: 80 líneas (orientativo: máximo 60)
- PRC_CARGAR_AVISOS_CONSULTA: 74 líneas (orientativo: máximo 60)
- PRC_CARGAR_ARRENDATARIOS_CONSULTA: 64 líneas (orientativo: máximo 60)
- PRC_VALIDAR_PAGOS_ANULACION: 69 líneas (orientativo: máximo 60)
- PRC_CALCULAR_AJUSTE_CANON_CUOTA: 62 líneas (orientativo: máximo 60)
- PRC_CARGAR_PERIODO_VIGENTE: 97 líneas (orientativo: máximo 60)
- PRC_CARGAR_PERIODO_RECIBOS: 147 líneas (orientativo: máximo 60)
- PRC_CARGAR_PERIODO_RECIBOS_RECUPERACION: 130 líneas (orientativo: máximo 60)
- PRC_RESOLVER_CARGA_VIGENTE: 63 líneas (orientativo: máximo 60)
- PRC_CALCULAR_PERIODOS_CONCEPTO_UNICO: 79 líneas (orientativo: máximo 60)
- PRC_RECARGAR_POR_CAMBIO_MORA: 116 líneas (orientativo: máximo 60)
- PRC_RECORTAR_FRACCIONADO_ANTERIOR: 62 líneas (orientativo: máximo 60)
- PRC_CARGAR_ARRENDATARIOS_FUENTES: 66 líneas (orientativo: máximo 60)
- PRC_RECONSTRUIR_DEUDA_VALORES: 78 líneas (orientativo: máximo 60)
- PRC_ORQ_VALIDAR_CONCEPTOS: 73 líneas (orientativo: máximo 60)
- PRC_ORQ_REGISTRAR: 68 líneas (orientativo: máximo 60)
- PRC_ARMAR_SALIDA_CONSULTA: 70 líneas (orientativo: máximo 60)
- AVISO CARPETA_UBICACION: tabla remota (ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD); no se pueden verificar sus columnas
- AVISO DEUDAS_CLIENTES: tabla remota (ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD); no se pueden verificar sus columnas
- AVISO OBLIGACIONES_ALISTAMIENTO: tabla remota (ADMSISA.OBLIGACIONES_ALISTAMIENTO@PSAI_PSAIJ.WORLD); no se pueden verificar sus columnas
- AVISO POLIZAS_SIMON: tabla remota (POLIZAS_SIMON@PSAI_PTRON_TRON.WORLD); no se pueden verificar sus columnas
- Sondeo de consultas en la base NO ejecutado (fases sondeo y resultados del MCP)
- OBJ-00 sin_analizar: el diseño llama a PKG_LQDCN_SNSTROS.PRC_BORRAR_LIQUIDACION_CONCEPTO, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_CAMBIAR_SEGURO, PKG_LQDCN_SNSTROS.PRC_GENERAR_LIQUIDACION, PKG_LQDCN_SNSTROS.PRC_VALIDAR_CUOTA, PKG_LQDCN_SNSTROS.PRC_VALIDAR_EDICION_CONCEPTO y objetos_bd.json no las incluye; vuelve a ejecutar --fase objetos_bd
- OBJ-01 duplica_trigger: el diseño escribe VLRES_DDAS (reglas R-G5-010, R-G5-050, R-G6-015, R-G6-035, R-G6-038) y el trigger TRG_VALDA_VLD de AVSOS_SNSTROS también la escribe; confirma que no se duplica el registro
- OBJ-06 usa_user: AUD_AMNTOS_SNSTROS (AMNTOS_SNSTROS), AUT_ESTDOS (AVSOS_SNSTROS), AUT_ESTDOS_DVA (DDAS_VGNTES_ARRNDMNTOS), B_VLRES_DDAS (VLRES_DDAS), TRG_ACTLZA_AVSOS (CASOS_CBRNZA), TRG_ACTUALIZA_ESTADO (AVSOS_SNSTROS), TRG_CLASIFICACION_SINIESTRO (AVSOS_SNSTROS), TRG_DEUDOR_DEUDAS (DDAS_ARRNDTRIOS) y 7 más registran USER o SYS_CONTEXT('USERENV'); la auditoría llevará la cuenta de conexión
- OBJ-08 escritura_remota: la transacción llega a otra base de datos por DB link (CARPETA_UBICACION -> ADMSISA.CARPETA_UBICACION@PSAI_PSAIJ.WORLD por el diseño, DEUDAS_CLIENTES -> ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD por TRG_ACTUALIZA_ESTADO, TRG_DEUDOR_DEUDAS, TR_DEUDAS_CLIENTES y 1 más, DEUDORES -> ADMSISA.DEUDORES@PSAI_PSAIJ.WORLD por TRG_DEUDOR_DEUDAS); el COMMIT confirma en ambas y una falla del enlace puede hacer fallar la operación. Confirma el comportamiento con el DBA y nombra la tabla remota en la sección de transacción del diseño

## Cobertura de escritura

- RN-NEW-61: la regla pide DELETE sobre AMPROS_SNSTROS y el cuerpo no la escribe

## Granularidad

- PRC_CARGAR_SIGNIFICADOS_ESTADO: hace 3 sentencias SQL y el diseño declara 1 (tolerancia 1); rediseñar con --fase design --forzar
- PRC_VALIDAR_SOLICITUD: hace 3 sentencias SQL y el diseño declara 1 (tolerancia 1); rediseñar con --fase design --forzar
- PRC_RECARGAR_POR_CAMBIO_MORA: hace 4 sentencias SQL y el diseño declara 2 (tolerancia 1); rediseñar con --fase design --forzar
- PRC_RECONSTRUIR_DEUDA_VALORES: hace 5 sentencias SQL y el diseño declara 3 (tolerancia 1); rediseñar con --fase design --forzar

## No verificable

El análisis no pudo comprobar esto; no cuenta como aprobado.

- Tamaño de campos: PRC_CARGAR_DEUDA_CONSULTA: FETCH C_DEUDA INTO; la cantidad de destinos difiere de la de columnas (un record o SELECT *)
- Tamaño de campos: PRC_CARGAR_ESTUDIO_SOLICITUD: FETCH C_ESTUDIO INTO; la cantidad de destinos difiere de la de columnas (un record o SELECT *)
- Tamaño de campos: PRC_CARGAR_RIESGO_VIGENTE: FETCH C_RECIBOS INTO; la cantidad de destinos difiere de la de columnas (un record o SELECT *)
- Tamaño de campos: PRC_CARGAR_RIESGO_VIGENTE: FETCH C_VIGENTES INTO; la cantidad de destinos difiere de la de columnas (un record o SELECT *)

