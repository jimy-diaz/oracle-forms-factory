# Campaña altas_aumento: verificación

Fecha: 2026-12-17T10:39:34. Reportes de newman: reporte_newman_20261217T103006.json. Ensayo: 2026-12-17T10:20:46.

Hallazgos: 0 posibles defectos y 0 para revisar. Un posible defecto no se corrige aquí: se abre una propuesta `PROPUESTA_Dnn_*.md` y sigue el procedimiento DA-xx.

## Casos

| Caso | Rama | Operación | Esperado | Ensayo | COMMIT | Advertencias (COMMIT) |
|---|---|---|---|---|---|---|
| A1 | mixto_abierto | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| B1 | mixto_abierto | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| C1 | mixto_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| C2 | mixto_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| D1 | mixto_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| D2 | mixto_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| E1 | vigente_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| E2 | vigente_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |
| F1 | vigente_anulacion | PRC_REGISTRAR_SINIESTRO_API | 0 | 0 | 0 | 5020\|INFORMACION ACTUALIZADA\| |
| F2 | vigente_anulacion | PRC_ANULAR_SINIESTRO_API | 0 | 1301 | 0 |  |

## Hallazgos

Ninguno: el COMMIT escribió lo mismo que el ensayo y se cumplen las invariantes.

## Bitácoras autónomas

No se comparan; las de ensayos van a la limpieza del DBA.

- CO532_AUD_DIST: 60 filas desde la línea base
- CO532_AUD_INTEGR_SINIESTRO_SAI: 4 filas desde la línea base
