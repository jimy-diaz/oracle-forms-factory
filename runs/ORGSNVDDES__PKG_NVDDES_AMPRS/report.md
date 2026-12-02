# Reporte de verificación: PKG_NVDDES_AMPRS

Procedimientos en el diseño: 202. Hallazgos: 1.

| Comprobación | Hallazgos | Estado |
|---|---|---|
| Estructura | 0 | OK |
| Dependencias | 0 | OK |
| Cobertura de escritura | 0 | OK |
| Campos de contexto y entrada | 0 | OK |
| Trazabilidad | 0 | OK |
| Granularidad | 0 | OK |
| Orden de definición | 0 | OK |
| Longitud de constantes | 0 | OK |
| Orden de declaración | 0 | OK |
| Tamaño de campos | 1 | FALLA |
| Transacción | 0 | OK |
| Estilo y seguridad | 0 | OK |
| Llamadas a paquetes hermanos | 0 | OK |
| Existencia en base de datos | 0 | OK |
| Compilación en Oracle | - | VALID (2026-11-25, host 10.1.2.76) |

## Advertencias (no bloquean)

- FUN_MENSAJE: 127 líneas (orientativo: máximo 60)
- PRC_CARGAR_DIRECCION_RIESGO: 65 líneas (orientativo: máximo 60)
- PRC_CARGAR_FECHAS_AUMENTO_RETIRO: 61 líneas (orientativo: máximo 60)
- PRC_CARGAR_VALORES_VIGENTES: 112 líneas (orientativo: máximo 60)
- PRC_CALCULAR_FECHA_PERIODO: 82 líneas (orientativo: máximo 60)
- PRC_VALIDAR_MANUAL_ADICIONALES: 64 líneas (orientativo: máximo 60)
- PRC_VALIDAR_ADICIONALES_CESION: 86 líneas (orientativo: máximo 60)
- PRC_CALCULAR_RETROACTIVIDAD_CESION: 87 líneas (orientativo: máximo 60)
- PRC_INGRESAR_BASICO_CESION: 67 líneas (orientativo: máximo 60)
- PRC_INGRESAR_ADICIONALES_CESION: 80 líneas (orientativo: máximo 60)
- AVISO INSERT CRTFCDOS: sin lista de columnas y sin VALUES (no verificable)
- AVISO INSERT NVDDES: sin lista de columnas y sin VALUES (no verificable)
- Sondeo de consultas en la base NO ejecutado (fases sondeo y resultados del MCP)
- OBJ-06 usa_user: ACTUALIZA_PGO (SLCTDES_ESTDIOS), AUT_ESTDOS (AVSOS_SNSTROS), TRG_ACTUALIZA_ESTADO (AVSOS_SNSTROS), TRG_CNTRTOS_DEUDAS (RSGOS_VGNTES_CNTRTOS), TRG_DATOS_CONTRATO (DATOS_CONTRATOS), TRG_DESTINO_TIPO (SLCTDES_ESTDIOS), TRG_DEUDOR_DEUDAS (DDAS_ARRNDTRIOS), TRG_DIRECCIONES (DIRECCIONES) y 6 más registran USER o SYS_CONTEXT('USERENV'); la auditoría llevará la cuenta de conexión
- OBJ-07 fuente_desactualizada: CLIENTE_RESTRINGIDO, NOVEDAD_JURIDICO, NOVEDAD_JURIDICO_AMPARO, PKG_DETALLE_OPERACION.CREAR_DATOS_CONTRATO, PKG_DETALLE_OPERACION.FUN_LEVANTA_SUSPENSION, PKG_DETALLE_OPERACION.FUN_TRAER_FECHA, PKG_DETALLE_OPERACION.FUN_VALOR_INGRESO, PKG_DETALLE_OPERACION.METODO_AUMENTOS_CONTRATO y 59 más tienen en la base una fecha DDL posterior al último commit de su archivo; pueden ser cambios reales o solo recompilaciones. Compara con oracle-sai::get_source antes de confiar en su análisis
- OBJ-08 escritura_remota: la transacción llega a otra base de datos por DB link (DEUDAS_CLIENTES -> ADMSISA.DEUDAS_CLIENTES@PSAI_PSAIJ.WORLD por TRG_ACTUALIZA_ESTADO, TRG_CNTRTOS_DEUDAS, TRG_DEUDOR_DEUDAS, DEUDORES -> ADMSISA.DEUDORES@PSAI_PSAIJ.WORLD por TRG_DEUDOR_DEUDAS); el COMMIT confirma en ambas y una falla del enlace puede hacer fallar la operación. Confirma el comportamiento con el DBA y nombra la tabla remota en la sección de transacción del diseño
- Tamaño de campos (aviso): PRC_VALIDAR_MANUAL_CUOTA: V_CONCEPTO.CONCEPTO VARCHAR2(2) recibe VARCHAR2(4) (RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR); la consulta fija la columna con '=', así que el valor cabe si el filtro cabe

## Tamaño de campos

- PRC_VALIDAR_MANUAL_RETIRO: V_CONCEPTO.CONCEPTO VARCHAR2(2) recibe VARCHAR2(4) (RSGOS_VGNTES_AVLOR.RVL_CNCPTO_VLOR)

