# Campaña ciclo_siniestro: verificación

Fecha: 2026-12-16T09:56:49. Reportes de newman: reporte_newman_20261216T093837.json. Ensayo: 2026-12-16T09:31:30.

Hallazgos: 0 posibles defectos y 0 para revisar. Un posible defecto no se corrige aquí: se abre una propuesta `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx.

## Casos

| Caso | Rama | Operación | Esperado | Ensayo | COMMIT | Advertencias (COMMIT) |
|---|---|---|---|---|---|---|
| A1 | retirada_ciclo | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5001\|La solicitud se encuentra retirada.\|;5020\|INFORMACION ACTUALIZADA\| |
| A2 | retirada_ciclo | PRC_BORRAR_CONCEPTO_API | 0 | 0 | 0 |  |
| A3 | retirada_ciclo | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| B1 | retirada_ciclo | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5001\|La solicitud se encuentra retirada.\|;5020\|INFORMACION ACTUALIZADA\| |
| B2 | retirada_ciclo | PRC_BORRAR_CONCEPTO_API | 0 | 0 | 0 |  |
| B3 | retirada_ciclo | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| C1 | retirada_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5001\|La solicitud se encuentra retirada.\|;5020\|INFORMACION ACTUALIZADA\| |
| C2 | retirada_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| D1 | retirada_digitada_avisos | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5019\|La solicitud digitada no existe.\|;5001\|La solicitud se encuentra retirada.\|;5014\|No puede cambiar los periodos. El sistema ha detectado un retiro del seguro.\|;5020\|INFORMACION ACTUALIZADA\| |
| D2 | retirada_digitada_avisos | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| E1 | estudiada_digitada | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5001\|La solicitud se encuentra retirada.\|;5020\|INFORMACION ACTUALIZADA\| |
| E2 | estudiada_digitada | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |

## Hallazgos

Ninguno: el COMMIT escribió lo mismo que el ensayo y se cumplen las invariantes.

## Bitácoras autónomas

No se comparan; las de ensayos van a la limpieza del DBA.

- CO532_AUD_DIST: 60 filas desde la línea base
- CO532_AUD_INTEGR_SINIESTRO_SAI: 7 filas desde la línea base
