# Campaña altas_vigentes: verificación

Fecha: 2026-12-16T11:57:05. Reportes de newman: reporte_newman_20261216T114534.json. Ensayo: 2026-12-16T11:38:14.

Hallazgos: 7 posibles defectos y 0 para revisar. Un posible defecto no se corrige aquí: se abre una propuesta `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx.

## Casos

| Caso | Rama | Operación | Esperado | Ensayo | COMMIT | Advertencias (COMMIT) |
|---|---|---|---|---|---|---|
| A1 | vigente_base | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| B1 | vigente_base | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| C1 | vigente_base | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5020\|INFORMACION ACTUALIZADA\| |
| D1 | vigente_desfase | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5020\|INFORMACION ACTUALIZADA\| |
| D2 | vigente_desfase | PRC_BORRAR_CONCEPTO_API | 0 | 0 | 0 |  |
| D3 | vigente_desfase | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| E1 | vigente_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5020\|INFORMACION ACTUALIZADA\| |
| E2 | vigente_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| F1 | vigente_desfase | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5020\|INFORMACION ACTUALIZADA\| |
| F2 | vigente_desfase | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |

## Hallazgos

- **defecto** · escritura: cadena D1 hasta D2: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [2, 0]
- **defecto** · escritura: cadena E1 hasta E1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [2, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [2, 0]
- **defecto** · escritura: cadena E1 hasta E1: LQDCNES_DTLLE_IMG ensayo (nuevas, borradas) [0, 0] y COMMIT [1, 0]
- **defecto** · escritura: cadena F1 hasta F1: DTLLE_MVNTOS_RSRVA ensayo (nuevas, borradas) [1, 0] y COMMIT [2, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES_DTLLE_BK ensayo (nuevas, borradas) [1, 0] y COMMIT [2, 0]
- **defecto** · escritura: cadena F1 hasta F1: LQDCNES_DTLLE_IMG ensayo (nuevas, borradas) [0, 0] y COMMIT [1, 0]

## Bitácoras autónomas

No se comparan; las de ensayos van a la limpieza del DBA.

- CO532_AUD_DIST: 60 filas desde la línea base
- CO532_AUD_INTEGR_SINIESTRO_SAI: 4 filas desde la línea base
